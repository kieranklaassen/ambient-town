// How long the page takes to open, what it loads to do so, and what it holds
// in memory: when it first answers, with audio on, with the piece playing and
// every sound ready, after two more minutes of playing, and stopped.
//
//   node script/perf/load.mjs              PERF_LOADS (5) cold opens, then one long visit
//   PERF_PLAY_SECONDS=120                  how long the piece plays before memory is read again
//
// Every open is a first visit in a new browser: nothing cached, nothing kept.
import fs from 'node:fs'
import path from 'node:path'
import zlib from 'node:zlib'

import { playPiece, restPiece } from './piece.mjs'
import { open, sleep } from './rig.mjs'
import { soundsReady } from './watch.mjs'

const LOADS = Number(process.env.PERF_LOADS ?? 5)
const PLAY_SECONDS = Number(process.env.PERF_PLAY_SECONDS ?? 120)

const median = (list) => [...list].sort((a, b) => a - b)[Math.floor(list.length / 2)]
const mb = (bytes) => Number((bytes / 1024 / 1024).toFixed(1))

/** What the browser's processes hold, from /proc: the page's renderer is the largest renderer. Linux only. */
function processes() {
  let renderer = 0
  let all = 0
  try {
    for (const pid of fs.readdirSync('/proc').filter((name) => /^\d+$/.test(name))) {
      let command
      try {
        command = fs.readFileSync(`/proc/${pid}/cmdline`, 'utf8')
      } catch {
        continue
      }
      if (!/chrom/i.test(command.split('\0')[0] ?? '')) continue
      const rollup = fs.readFileSync(`/proc/${pid}/smaps_rollup`, 'utf8')
      const pss = Number(/^Pss:\s+(\d+) kB/m.exec(rollup)?.[1] ?? 0) * 1024
      all += pss
      if (command.includes('--type=renderer')) renderer = Math.max(renderer, pss)
    }
  } catch {
    return { renderer_mb: null, browser_mb: null }
  }
  return { renderer_mb: mb(renderer), browser_mb: mb(all) }
}

/** The page's memory after a collection: the script heap, the DOM, and the processes. */
async function memory(app, session) {
  await session.send('HeapProfiler.collectGarbage')
  await sleep(300)
  const { metrics } = await session.send('Performance.getMetrics')
  const of = (name) => metrics.find((metric) => metric.name === name)?.value ?? 0
  let shown = null
  try {
    shown = (await app.call('get_performance')).memory
  } catch {
    // Before the app answers there is nothing to ask.
  }
  return {
    heap_mb: mb(of('JSHeapUsedSize')),
    dom_nodes: of('Nodes'),
    listeners: of('JSEventListeners'),
    ...processes(),
    ...(shown ? { sounds_mb: shown.soundsMb, devices_mb: shown.devicesMb, sounds_held: shown.sounds } : {}),
  }
}

/** One cold open: the timings the page itself kept, and what it did to get there. */
async function coldOpen() {
  const app = await open()
  // The browser counts the main thread's time from when it is asked to, so it
  // is asked before the page is: the empty page it counts until then is nothing.
  const session = await app.page.context().newCDPSession(app.page)
  await session.send('Performance.enable')
  let opened = {}
  const timing = await app.start({
    ready: async (page) => {
      const { metrics } = await session.send('Performance.getMetrics')
      const of = (name) => metrics.find((metric) => metric.name === name)?.value ?? 0
      opened = await page.evaluate(() => {
        const paint = performance.getEntriesByName('first-contentful-paint')[0]
        const navigation = performance.getEntriesByType('navigation')[0]
        return {
          first_paint_ms: paint ? Math.round(paint.startTime) : null,
          dom_ready_ms: Math.round(navigation.domContentLoadedEventEnd),
          answers_ms: Math.round(performance.now()),
        }
      })
      // The main thread from asking for the page to the app answering: in
      // script, in style and layout, and in any task at all (the two and the
      // rest: parsing, painting, collecting). Clock time, as `answers_ms` is.
      opened.script_ms = Math.round(of('ScriptDuration') * 1000)
      opened.layout_ms = Math.round((of('LayoutDuration') + of('RecalcStyleDuration')) * 1000)
      opened.main_busy_ms = Math.round(of('TaskDuration') * 1000)
    },
  })
  return { app, session, figures: { ready_ms: timing.readyMs, audio_start_ms: timing.audioMs, ...opened } }
}

const opens = []
let transfers = null
for (let index = 0; index < LOADS; index += 1) {
  const { app, figures } = await coldOpen()
  opens.push(figures)
  if (!transfers) {
    // What the page asked for before it answered, as it is on disk and as a server would gzip it.
    const files = app.responses
      .map((response) => path.join(app.root, decodeURIComponent(new URL(response.url()).pathname)))
      .map((file) => (fs.existsSync(file) && fs.statSync(file).isDirectory() ? path.join(file, 'index.html') : file))
      .filter((file) => fs.existsSync(file))
    const bytes = (file) => fs.statSync(file).size
    const zipped = (file) => (/\.(js|css|html|json|svg|wasm)$/.test(file) ? zlib.gzipSync(fs.readFileSync(file)).length : bytes(file))
    const sum = (list, size) => Math.round(list.reduce((total, file) => total + size(file), 0) / 1024)
    const scripts = files.filter((file) => file.endsWith('.js'))
    transfers = {
      open_requests: files.length,
      open_kb: sum(files, bytes),
      open_gzip_kb: sum(files, zipped),
      open_script_kb: sum(scripts, bytes),
      open_script_gzip_kb: sum(scripts, zipped),
      open_wasm_kb: sum(files.filter((file) => file.endsWith('.wasm')), bytes),
    }
  }
  await app.close()
}

// One long visit for the memory.
const { app, session } = await coldOpen()
const stages = {}
stages.audio_on = await memory(app, session)
await playPiece(app.call)
await soundsReady(app.call)
stages.playing = await memory(app, session)
await sleep(PLAY_SECONDS * 1000)
stages.playing_later = await memory(app, session)
await restPiece(app.call)
await sleep(12_000)
stages.stopped = await memory(app, session)
const errors = app.errors.length
await app.close()

const keys = Object.keys(opens[0])
console.log(
  JSON.stringify(
    {
      ...Object.fromEntries(keys.map((key) => [key, median(opens.map((one) => one[key]))])),
      ...transfers,
      loads: LOADS,
      ready_ms_runs: opens.map((one) => one.ready_ms),
      memory: stages,
      // The script heap's growth over the minutes played, a megabyte a minute: a leak shows here.
      heap_growth_mb_per_min: Number((((stages.playing_later.heap_mb - stages.playing.heap_mb) * 60) / PLAY_SECONDS).toFixed(2)),
      renderer_growth_mb_per_min:
        stages.playing.renderer_mb === null ? null : Number((((stages.playing_later.renderer_mb - stages.playing.renderer_mb) * 60) / PLAY_SECONDS).toFixed(2)),
      page_errors: errors,
    },
    null,
    1,
  ),
)
