// Times the built app in headless Chromium on one fixed, dense piece
// (piece.mjs) and prints one JSON object:
//
//   - how long the page takes to open and the audio to start, and what it loads;
//   - while the piece plays: what the audio thread spends on each block (the
//     whole graph), what the page's main thread spends, how often React
//     commits, and the frames. Twice: on a first visit, while every factory
//     sound is being rendered in the background (`first_`), and once they are
//     ready (`play_`);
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
import { NODE_CATEGORY } from './trace.mjs'
import { COUNT_COMMITS, loopStart, soundsReady, watch } from './watch.mjs'

const NODES = process.argv.includes('--nodes')
const SECONDS = Number(process.env.PERF_SECONDS ?? 10)
// The piece's sounds are made when it is painted; give that and the first pass of the loop time.
const SETTLE_MS = Number(process.env.PERF_SETTLE_MS ?? 12_000)

// The buffer the app asks its output for, as Settings, Audio keeps it: "min" (what the app starts with), 256, 512, 1024 or 2048.
const BUFFER = process.env.PERF_BUFFER
const KEEP_BUFFER = BUFFER
  ? `localStorage.setItem('ambient-live.output', ${JSON.stringify(JSON.stringify({ deviceId: null, buffer: BUFFER === 'min' ? 'min' : Number(BUFFER) }))})`
  : ''

const app = await open({ init: `${COUNT_COMMITS}; ${KEEP_BUFFER}` })
const { browser, page, call } = app
const opened = await app.start()
const loaded = app.responses.map((response) => Number(response.headers()['content-length'] ?? 0))

await playPiece(call)
await sleep(SETTLE_MS)
// A first visit: every factory sound is being rendered in the background while the piece plays.
const first = await watch(app, SECONDS)
const readyMs = await soundsReady(call)
// The same stretch of the loop every run.
await loopStart(call)
const play = await watch(app, SECONDS)
const nodes = NODES ? (await watch(app, SECONDS, { categories: ['webaudio', NODE_CATEGORY] })).nodes : null
const performanceNow = await call('get_performance')
const output = await call('get_audio_output')
const state = await call('get_state')

await restPiece(call)
// Tails ring out and the devices fall asleep.
await sleep(SETTLE_MS)
const rest = await watch(app, SECONDS)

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
      sounds_ready_s: Math.round(readyMs / 1000),
      ...named('first', first.figures),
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
      first_main_by_event_ms_per_s: first.mainByEvent,
      play_main_by_event_ms_per_s: play.mainByEvent,
      rest_main_by_event_ms_per_s: rest.mainByEvent,
      ...(nodes ? { play_audio_by_node_type: nodes } : {}),
      errors: app.errors.slice(0, 5),
    },
    null,
    1,
  ),
)
