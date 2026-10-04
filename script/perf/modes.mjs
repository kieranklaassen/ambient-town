// The page's main thread and its frames while the piece plays, in each way
// the app can be laid out and under each thing a hand does to it:
//
//   node script/perf/modes.mjs               every layout and every gesture
//   PERF_ONLY=mix,paint node script/perf/modes.mjs
//
// One page, the piece of piece.mjs, each part watched for PERF_SECONDS (8).
// The figures are bench.mjs's `play_` ones; see README.md for what they are
// and are not.
import { playPiece } from './piece.mjs'
import { open, sleep } from './rig.mjs'
import { COUNT_COMMITS, soundsReady, watch } from './watch.mjs'

const SECONDS = Number(process.env.PERF_SECONDS ?? 8)
// A folder for a picture of each layout as it was watched.
const SHOTS = process.env.PERF_SHOTS
const ONLY = process.env.PERF_ONLY ? new Set(process.env.PERF_ONLY.split(',')) : null
const wanted = (name) => !ONLY || ONLY.has(name)

const app = await open({ init: COUNT_COMMITS })
const { page, call } = app
await app.start()
const sounds = await playPiece(call)
await soundsReady(call)

// The page as it opens: the mixer along the bottom.
const AS_OPENED = { focus: false, barOpen: true, stripView: 'mix' }
/** What the person sees, by set_layout: each is watched with the piece playing. */
const LAYOUTS = {
  mix: AS_OPENED,
  folded: { barOpen: false },
  chain: { barOpen: true, stripView: 'chain' },
  perform: { stripView: 'perform' },
  focus_hand: { focus: true, focusBar: 'hand' },
  focus_perform: { focus: true, focusBar: 'perform' },
  focus_mixer: { focus: true, focusBar: 'hand', mixer: true },
}

const box = async (testId) => {
  const found = await page.getByTestId(testId).first().boundingBox()
  if (!found) throw new Error(`Nothing on the page is called ${testId}.`)
  return found
}
/** A drag from one point to another over `ms`, a move a frame. */
async function drag(from, to, ms) {
  const steps = Math.max(2, Math.round(ms / 16))
  await page.mouse.move(from.x, from.y)
  await page.mouse.down()
  for (let step = 1; step <= steps; step += 1) {
    await page.mouse.move(from.x + ((to.x - from.x) * step) / steps, from.y + ((to.y - from.y) * step) / steps)
    await sleep(16)
  }
  await page.mouse.up()
}
/** Drags across the field, one under the other, until the watch is over. */
async function strokesOnTheField(count) {
  const field = await box('timeline-surface')
  for (let index = 0; index < count; index += 1) {
    const y = field.y + field.height * (0.15 + (0.7 * index) / count)
    await drag({ x: field.x + field.width * 0.1, y }, { x: field.x + field.width * 0.6, y: y + 12 }, 1100)
    await sleep(200)
  }
}

/** What a hand does while the piece plays. Each leaves the piece as it found it. */
const GESTURES = {
  // Paint: strokes of a sound drawn across the field.
  paint: async () => {
    await call('set_brush', { soundId: sounds[0].soundId })
    await call('set_paint_tool', { tool: 'paint' })
    const before = (await call('get_state')).timeline.strokes
    const seen = await watch(app, SECONDS, { during: () => strokesOnTheField(Math.round(SECONDS / 1.3)) })
    const painted = (await call('get_state')).timeline.strokes - before
    if (painted > 0) await call('undo', { steps: painted })
    return { ...seen, figures: { ...seen.figures, strokes_painted: painted } }
  },
  // Sketch: the same drags with the Sketch tool, which draws a line and asks for words.
  sketch: async () => {
    await call('set_paint_tool', { tool: 'sketch' })
    const seen = await watch(app, SECONDS, { during: () => strokesOnTheField(Math.round(SECONDS / 1.3)) })
    await page.keyboard.press('Escape')
    const { sketches } = await call('list_sketches', {})
    if (sketches?.length) await call('drop_sketches', {})
    return seen
  },
  // The pointer going over the field and the mixer: the info view and the hover states follow it.
  hover: async () => {
    await call('set_paint_tool', { tool: 'select' })
    return watch(app, SECONDS, {
      during: async () => {
        const until = Date.now() + SECONDS * 1000
        for (let step = 0; Date.now() < until; step += 1) {
          await page.mouse.move(60 + ((step * 23) % 1320), 120 + ((step * 37) % 740))
          await sleep(16)
        }
      },
    })
  },
  // A number dragged up and down: the tempo, there and back.
  number_drag: async () => {
    const tempo = await box('tempo')
    const at = { x: tempo.x + tempo.width / 2, y: tempo.y + tempo.height / 2 }
    const before = (await call('get_state')).transport.bpm
    const seen = await watch(app, SECONDS, {
      during: async () => {
        const until = Date.now() + SECONDS * 1000
        await page.mouse.move(at.x, at.y)
        await page.mouse.down()
        for (let step = 0; Date.now() < until; step += 1) {
          await page.mouse.move(at.x, at.y - 30 * Math.sin((step / 60) * Math.PI))
          await sleep(16)
        }
        await page.mouse.move(at.x, at.y)
        await page.mouse.up()
      },
    })
    await call('set_tempo', { bpm: before })
    return seen
  },
  // The wheel zooming the field in and out again.
  zoom: async () => {
    const field = await box('timeline-surface')
    await page.mouse.move(field.x + field.width / 2, field.y + field.height / 2)
    const seen = await watch(app, SECONDS, {
      during: async () => {
        const until = Date.now() + SECONDS * 1000
        await page.keyboard.down('Control')
        for (let step = 0; Date.now() < until; step += 1) {
          await page.mouse.wheel(0, Math.floor(step / 30) % 2 === 0 ? -40 : 40)
          await sleep(33)
        }
        await page.keyboard.up('Control')
      },
    })
    await call('set_timeline_view', { zoom: 1 })
    return seen
  },
  // M, the mixer along the bottom, shown and put away.
  mixer_key: async () => {
    const field = await box('timeline-surface')
    await page.mouse.click(field.x + 4, field.y + field.height - 4)
    const seen = await watch(app, SECONDS, {
      during: async () => {
        const until = Date.now() + SECONDS * 1000
        while (Date.now() < until) {
          await page.keyboard.press('m')
          await sleep(480)
        }
      },
    })
    await call('set_layout', AS_OPENED)
    return seen
  },
}

const KEPT = [
  'main_percent',
  'main_script_ms_per_s',
  'main_layout_ms_per_s',
  'main_paint_ms_per_s',
  'main_long_tasks',
  'main_longest_task_ms',
  'react_commits_per_s',
  'frames_per_s',
  'frame_gap_p95_ms',
  'frame_gap_worst_ms',
  'frames_over_33ms',
  'audio_percent',
  'audio_block_p99_us',
  'strokes_painted',
]
const figures = (seen) => Object.fromEntries(KEPT.filter((key) => key in seen.figures).map((key) => [key, seen.figures[key]]))

const out = {}
for (const [name, layout] of Object.entries(LAYOUTS)) {
  if (!wanted(name)) continue
  await call('set_layout', layout)
  await sleep(1500)
  out[name] = figures(await watch(app, SECONDS))
  if (SHOTS) await page.screenshot({ path: `${SHOTS}/${name}.png` })
}
await call('set_layout', AS_OPENED)
await sleep(1000)
for (const [name, gesture] of Object.entries(GESTURES)) {
  if (!wanted(name)) continue
  out[name] = figures(await gesture())
  await sleep(1000)
}
const state = await call('get_state')
await app.close()
console.log(
  JSON.stringify(
    {
      ...out,
      // What a run must show to be a run of the piece at all: the gestures put back what they changed.
      strokes: state.timeline.strokes,
      bpm: state.transport.bpm,
      sounding: state.transport.state === 'playing' ? 1 : 0,
      page_errors: app.errors.length,
      errors: app.errors.slice(0, 5),
    },
    null,
    1,
  ),
)
