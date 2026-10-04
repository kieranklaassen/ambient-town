// Reads a Chromium trace: what the audio thread spent on each block, and what
// the page's main thread spent.
//
// The audio thread's figure is the whole graph, the browser's own nodes
// (sample playback, gains, filters, convolvers) included: the engine's load
// meter (docs/performance-meter.md) only sees the WASM devices.

const RENDER = 'RealtimeAudioDestinationHandler::Render'
const NODE = 'AudioHandler::ProcessIfNecessary'
// The page's thread starting on a frame: what it does until the next one is
// that frame's work. Chromium marks each start with an instant event, a few
// microseconds into the task that makes the frame, in a category that is off
// unless asked for.
const FRAME = 'BeginMainThreadFrame'
const FRAME_CATEGORY = 'disabled-by-default-devtools.timeline.frame'
// A trace taken without that category still has the span Chromium keeps of
// each frame it animates (`devtools.timeline`, phase b): it begins a few
// milliseconds earlier, with the first task that led to the frame, and there
// are as many of them.
const ANIMATION_FRAME = 'AnimationFrame'
const TASK = 'ThreadControllerImpl::RunTask'

export const CATEGORIES = ['webaudio', 'toplevel', 'devtools.timeline', 'v8', FRAME_CATEGORY]
/** One event per node per block: costs about a microsecond each, so only for a breakdown. */
export const NODE_CATEGORY = 'disabled-by-default-webaudio.audionode'

const sum = (list) => list.reduce((total, value) => total + value, 0)
const round = (value, digits = 2) => Number(value.toFixed(digits))

export function readTrace(buffer, wallMs) {
  const parsed = JSON.parse(buffer.toString())
  const frameStart = (event) => event.name === FRAME || (event.name === ANIMATION_FRAME && event.ph === 'b')
  const events = (parsed.traceEvents ?? parsed).filter((event) => event.ph === 'X' || event.ph === 'M' || frameStart(event))
  const threads = new Map()
  for (const event of events) {
    if (event.ph === 'M' && event.name === 'thread_name') threads.set(`${event.pid}:${event.tid}`, event.args.name)
  }
  // The renderer with the audio in it is the page's own.
  const pid = events.find((event) => event.name === RENDER)?.pid ?? null
  const blocks = []
  const tasks = []
  const main = {}
  const nodes = []
  let first = Infinity
  let last = 0
  const frames = []
  const animationFrames = []
  const timed = []
  const onMain = (event) => threads.get(`${event.pid}:${event.tid}`) === 'CrRendererMain' && (pid === null || event.pid === pid)
  for (const event of events) {
    if (frameStart(event)) {
      if (onMain(event)) (event.name === FRAME ? frames : animationFrames).push(event.ts)
      continue
    }
    if (event.ph !== 'X') continue
    const duration = event.dur ?? 0
    if (event.name === RENDER) {
      blocks.push(duration)
      first = Math.min(first, event.ts)
      last = Math.max(last, event.ts + duration)
    } else if (event.name === NODE) {
      nodes.push(event)
    } else if (onMain(event)) {
      if (event.name === TASK) {
        tasks.push(duration)
        timed.push(event)
      } else if (event.cat.includes('devtools.timeline')) main[event.name] = (main[event.name] ?? 0) + duration
    }
  }
  const spanMs = blocks.length > 1 ? (last - first) / 1000 : wallMs
  const sorted = [...blocks].sort((a, b) => a - b)
  const at = (share) => sorted[Math.min(sorted.length - 1, Math.floor(share * sorted.length))] ?? 0
  const perSecond = (micros) => round(micros / 1000 / (wallMs / 1000))
  const work = frameWork(frames.length > 1 ? frames : animationFrames, timed)
  return {
    figures: {
      audio_percent: round((100 * sum(blocks)) / 1000 / spanMs, 3),
      audio_block_mean_us: round(sum(blocks) / Math.max(1, blocks.length), 1),
      audio_block_p99_us: at(0.99),
      audio_block_max_us: sorted[sorted.length - 1] ?? 0,
      main_percent: round((100 * sum(tasks)) / 1000 / wallMs),
      main_long_tasks: tasks.filter((duration) => duration > 50_000).length,
      main_longest_task_ms: round(Math.max(0, ...tasks) / 1000, 1),
      // What the page's thread does from one frame's start to the next: at 120 Hz a frame has 8.3 ms, at 60 Hz 16.7.
      frame_work_mean_ms: work.mean(),
      frame_work_p50_ms: work.at(0.5),
      frame_work_p95_ms: work.at(0.95),
      frame_work_max_ms: work.at(1),
      frames_over_8ms_percent: work.over(8333),
      frames_over_16ms_percent: work.over(16667),
      main_script_ms_per_s: perSecond((main.FunctionCall ?? 0) + (main.EvaluateScript ?? 0) + (main.TimerFire ?? 0) + (main.FireAnimationFrame ?? 0) + (main.FireIdleCallback ?? 0)),
      main_layout_ms_per_s: perSecond((main.Layout ?? 0) + (main.UpdateLayoutTree ?? 0)),
      main_paint_ms_per_s: perSecond((main.Paint ?? 0) + (main.PrePaint ?? 0) + (main.Layerize ?? 0)),
    },
    blocks: blocks.length,
    mainByEvent: Object.fromEntries(
      Object.entries(main)
        .sort((a, b) => b[1] - a[1])
        .slice(0, 12)
        .map(([name, micros]) => [name, perSecond(micros)]),
    ),
    nodes: nodes.length > 0 ? nodeBreakdown(nodes, blocks.length) : null,
  }
}

// The work of each frame: how long the thread was in a task between one
// frame's start and the next. A task that runs across a start is cut there,
// and a task inside another (a nested loop) is counted once. The stretch
// before the first start and the one after the last belong to no whole frame.
function frameWork(frames, tasks) {
  const starts = [...frames].sort((a, b) => a - b)
  const busy = []
  for (const task of [...tasks].sort((a, b) => a.ts - b.ts)) {
    const end = task.ts + (task.dur ?? 0)
    const open = busy[busy.length - 1]
    if (open && task.ts < open.end) open.end = Math.max(open.end, end)
    else busy.push({ start: task.ts, end })
  }
  const sums = []
  let index = 0
  for (let frame = 0; frame + 1 < starts.length; frame += 1) {
    const from = starts[frame]
    const to = starts[frame + 1]
    while (index < busy.length && busy[index].end <= from) index += 1
    let total = 0
    for (let at = index; at < busy.length && busy[at].start < to; at += 1) total += Math.min(to, busy[at].end) - Math.max(from, busy[at].start)
    sums.push(total)
  }
  const none = sums.length === 0 || busy.length === 0
  const total = sum(sums)
  sums.sort((a, b) => a - b)
  return {
    mean: () => (none ? null : round(total / sums.length / 1000, 1)),
    at: (share) => (none ? null : round(sums[Math.min(sums.length - 1, Math.floor(share * sums.length))] / 1000, 1)),
    over: (micros) => (none ? null : round((100 * sums.filter((sum) => sum > micros).length) / sums.length, 1)),
  }
}

// Self time by node type: a node's event less the events nested in it (a node
// pulls its inputs from inside its own).
function nodeBreakdown(events, blocks) {
  const ordered = [...events].sort((a, b) => a.ts - b.ts || b.dur - a.dur)
  const stack = []
  const types = new Map()
  for (const event of ordered) {
    while (stack.length > 0 && stack[stack.length - 1].end <= event.ts) stack.pop()
    const type = event.args?.['node type'] ?? '?'
    const entry = types.get(type) ?? { calls: 0, micros: 0 }
    types.set(type, entry)
    entry.calls += 1
    entry.micros += event.dur
    if (stack.length > 0) stack[stack.length - 1].entry.micros -= event.dur
    stack.push({ end: event.ts + event.dur, entry })
  }
  return [...types.entries()]
    .sort((a, b) => b[1].micros - a[1].micros)
    .map(([type, { calls, micros }]) => ({
      type,
      per_block: round(calls / blocks, 1),
      us_per_block: round(micros / blocks, 1),
      us_per_call: round(micros / calls, 2),
    }))
}
