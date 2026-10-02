// Times the built app in headless Chromium on one fixed, dense piece
// (piece.mjs) and prints one JSON object:
//
//   - how long the page takes to open and the audio to start, and what it loads;
//   - while the piece plays: what the audio thread spends on each block (the
//     whole graph), what the page's main thread spends, how often React
//     commits, and the frames;
//   - the same with the piece stopped: the page at rest with everything loaded.
//
//   npm run standalone && node script/perf/bench.mjs
//   node script/perf/bench.mjs --nodes     adds the audio thread's time by node type
//
// Headless Chromium paints in software and its audio thread has no real-time
// priority, so the figures compare two builds on one machine: they are not
// what a laptop would read. See script/perf/README.md.
import fs from 'node:fs'
import path from 'node:path'

import { PIECE, playPiece, restPiece } from './piece.mjs'
import { open, sleep } from './rig.mjs'
import { CATEGORIES, NODE_CATEGORY, readTrace } from './trace.mjs'

const NODES = process.argv.includes('--nodes')
const SECONDS = Number(process.env.PERF_SECONDS ?? 10)
// The piece's sounds are made when it is painted; give that and the first pass of the loop time.
const SETTLE_MS = Number(process.env.PERF_SETTLE_MS ?? 12_000)

// Counts React's commits: React tells a devtools hook of each, also in a production build.
const COUNT_COMMITS = () => {
  window.__commits = 0
  window.__REACT_DEVTOOLS_GLOBAL_HOOK__ = {
    supportsFiber: true,
    inject: () => 1,
    onCommitFiberRoot: () => {
      window.__commits += 1
    },
    onCommitFiberUnmount: () => {},
    onPostCommitFiberRoot: () => {},
    checkDCE: () => {},
  }
}

// The buffer the app asks its output for, as Settings, Audio keeps it: "min" (what the app starts with), 256, 512, 1024 or 2048.
const BUFFER = process.env.PERF_BUFFER
const KEEP_BUFFER = BUFFER
  ? `localStorage.setItem('ambient-live.output', ${JSON.stringify(JSON.stringify({ deviceId: null, buffer: BUFFER === 'min' ? 'min' : Number(BUFFER) }))})`
  : ''

const app = await open({ init: `(${COUNT_COMMITS})(); ${KEEP_BUFFER}` })
const { browser, page, call } = app
const opened = await app.start()
const loaded = app.responses.map((response) => Number(response.headers()['content-length'] ?? 0))

/** Traces the page for a while: the trace's figures, React's commits and the frames. */
async function watch(seconds, categories) {
  await browser.startTracing(page, { categories })
  await page.evaluate(() => {
    const probe = (window.__frames = { on: true, gaps: [], last: performance.now(), commits: window.__commits })
    const tick = (now) => {
      if (!probe.on) return
      probe.gaps.push(now - probe.last)
      probe.last = now
      requestAnimationFrame(tick)
    }
    requestAnimationFrame(tick)
  })
  const from = Date.now()
  await sleep(seconds * 1000)
  const seen = await page.evaluate(() => {
    const probe = window.__frames
    probe.on = false
    const gaps = probe.gaps.slice(1).sort((a, b) => a - b)
    return {
      frames: gaps.length,
      p95: gaps[Math.floor(gaps.length * 0.95)] ?? 0,
      slow: gaps.filter((gap) => gap > 33.4).length,
      commits: window.__commits - probe.commits,
    }
  })
  const wallMs = Date.now() - from
  const trace = readTrace(await browser.stopTracing(), wallMs)
  return {
    ...trace,
    figures: {
      ...trace.figures,
      react_commits_per_s: Number((seen.commits / (wallMs / 1000)).toFixed(1)),
      frames_per_s: Number((seen.frames / (wallMs / 1000)).toFixed(1)),
      frame_gap_p95_ms: Number(seen.p95.toFixed(1)),
      frames_over_33ms: seen.slow,
    },
  }
}

await playPiece(call)
await sleep(SETTLE_MS)
const play = await watch(SECONDS, CATEGORIES)
const nodes = NODES ? (await watch(SECONDS, ['webaudio', NODE_CATEGORY])).nodes : null
const performanceNow = await call('get_performance')
const output = await call('get_audio_output')
const state = await call('get_state')

await restPiece(call)
// Tails ring out and the devices fall asleep.
await sleep(SETTLE_MS)
const rest = await watch(SECONDS, CATEGORIES)

await app.close()

const assets = path.join(app.root, 'assets')
const entry = fs.readdirSync(assets).filter((name) => /^index-.*\.js$/.test(name))
const named = (prefix, figures) => Object.fromEntries(Object.entries(figures).map(([key, value]) => [`${prefix}_${key}`, value]))
console.log(
  JSON.stringify(
    {
      ready_ms: opened.readyMs,
      audio_start_ms: opened.audioMs,
      open_requests: loaded.length,
      open_transfer_kb: Math.round(loaded.reduce((total, bytes) => total + bytes, 0) / 1024),
      entry_script_kb: Math.round(entry.reduce((total, name) => total + fs.statSync(path.join(assets, name)).size, 0) / 1024),
      ...named('play', play.figures),
      ...named('rest', rest.figures),
      // The engine's own figure: the WASM devices alone.
      engine_load_percent: performanceNow.audio.loadPercent,
      // The buffer the output device gave, and what the output lost while the piece played (null where the browser does not count).
      output_buffer_frames: output.runningOn?.bufferFrames ?? null,
      output_ms: output.runningOn?.outMs ?? null,
      dropouts: performanceNow.audio.dropouts,
      devices: performanceNow.devices.reduce((total, device) => total + device.count, 0),
      // What a run must show to be a run of the piece at all.
      strokes: state.timeline.strokes,
      sounding: state.transport.state === 'playing' && play.blocks > 0 ? 1 : 0,
      page_errors: app.errors.length,
      sample_rate: opened.sampleRate,
      piece: PIECE,
      play_main_by_event_ms_per_s: play.mainByEvent,
      rest_main_by_event_ms_per_s: rest.mainByEvent,
      ...(nodes ? { play_audio_by_node_type: nodes } : {}),
      errors: app.errors.slice(0, 5),
    },
    null,
    1,
  ),
)
