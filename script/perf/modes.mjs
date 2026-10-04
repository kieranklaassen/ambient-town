// The page's main thread and its frames while the piece plays, in each way
// the app can be laid out and under each thing a hand does to it:
//
//   node script/perf/modes.mjs               every layout and every gesture
//   PERF_ONLY=mix,paint node script/perf/modes.mjs
//   PERF_BARS=256 a long piece; PERF_REST=1 the piece stopped;
//   PERF_SCALE=2 a high-density screen
//   PERF_DISPLAYS=ambient-comp,parametric-eq,tremolo the effects of the `displays` part
//
// One page, the piece of piece.mjs, each part watched for PERF_SECONDS (8).
// The gestures made with fingers (`pinch`) have a second page of their own,
// opened for touch once the first is done, with the same piece on it.
// The figures are bench.mjs's `play_` ones; see README.md for what they are
// and are not.
import { playPiece, restPiece } from './piece.mjs'
import { open, sleep } from './rig.mjs'
import { TOUCH_GESTURES, ZOOM_GESTURES, gestures } from './gestures.mjs'
import { COUNT_COMMITS, soundsReady, watch } from './watch.mjs'

const SECONDS = Number(process.env.PERF_SECONDS ?? 8)
// A folder for a picture of each layout as it was watched.
const SHOTS = process.env.PERF_SHOTS
// Device pixels to a CSS pixel: 2 is a high-density screen, which the browser layers differently.
const SCALE = Number(process.env.PERF_SCALE ?? 1)
const ONLY = process.env.PERF_ONLY ? new Set(process.env.PERF_ONLY.split(',')) : null
const wanted = (name) => !ONLY || ONLY.has(name)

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

// The `displays` part: the instrument's chain open with these effects added
// to it, each with a display that draws on every frame while the piece plays.
// Read it against `chain`, the same chain without them. They are taken off
// again before the gestures.
const DISPLAYS = (process.env.PERF_DISPLAYS ?? 'ambient-comp,parametric-eq,tremolo').split(',').filter(Boolean)

const KEPT = [
  'main_percent',
  'main_script_ms_per_s',
  'main_layout_ms_per_s',
  'main_paint_ms_per_s',
  'main_long_tasks',
  'main_longest_task_ms',
  'frame_work_mean_ms',
  'frame_work_p50_ms',
  'frame_work_p95_ms',
  'frame_work_max_ms',
  'frames_over_8ms_percent',
  'frames_over_16ms_percent',
  'react_commits_per_s',
  'frames_per_s',
  'frame_gap_p95_ms',
  'frame_gap_worst_ms',
  'frames_over_33ms',
  'zoom_steps_per_s',
  'zoom_step_gap_p50_ms',
  'zoom_step_gap_p95_ms',
  'audio_percent',
  'audio_block_p99_us',
  'strokes_painted',
]
const figures = (seen) => Object.fromEntries(KEPT.filter((key) => key in seen.figures).map((key) => [key, seen.figures[key]]))

const out = {}

/**
 * One page with the piece on it: the layouts and the gestures of a mouse and
 * keys, or, opened for touch, the gestures of fingers. Answers with what the
 * page says of itself once they are done.
 */
async function visit({ touch }) {
  const app = await open({ init: COUNT_COMMITS, touch, scale: SCALE })
  const { page, call } = app
  await app.start()
  const sounds = await playPiece(call)
  await soundsReady(call)
  // A long piece: the same strokes at the start of as many bars as PERF_BARS says (to 256).
  if (process.env.PERF_BARS) await call('set_length', { bars: Number(process.env.PERF_BARS) })
  // At rest: everything loaded and nothing playing.
  if (process.env.PERF_REST) await restPiece(call)

  for (const [name, layout] of Object.entries(touch ? {} : LAYOUTS)) {
    if (!wanted(name)) continue
    await call('set_layout', layout)
    await sleep(1500)
    out[name] = figures(await watch(app, SECONDS))
    if (SHOTS) await page.screenshot({ path: `${SHOTS}/${name}.png` })
  }
  if (!touch && wanted('displays')) {
    for (const deviceId of DISPLAYS) await call('add_effect', { channel: 'instrument', deviceId })
    await call('set_layout', LAYOUTS.chain)
    await sleep(500)
    // The chain is longer than the bar is wide: along to its end, where the added effects stand. A display only draws in sight.
    const inSight = await page.evaluate(() => {
      const displays = [...document.querySelectorAll('canvas')]
      displays.at(-1)?.scrollIntoView({ inline: 'end', block: 'nearest' })
      return displays.filter((display) => {
        const box = display.getBoundingClientRect()
        return box.width > 0 && box.right > 0 && box.left < window.innerWidth && box.bottom > 0 && box.top < window.innerHeight
      }).length
    })
    await sleep(1000)
    out.displays = { ...figures(await watch(app, SECONDS)), displays_in_sight: inSight }
    if (SHOTS) await page.screenshot({ path: `${SHOTS}/displays.png` })
    const { effects } = await call('get_channel', { channel: 'instrument' })
    for (let index = effects.length - 1; index >= effects.length - DISPLAYS.length; index -= 1) {
      await call('remove_effect', { channel: 'instrument', index })
    }
  }
  await call('set_layout', AS_OPENED)
  await sleep(1000)
  for (const [name, gesture] of Object.entries(gestures(app, { sounds, seconds: SECONDS, asOpened: AS_OPENED }))) {
    if (!wanted(name) || TOUCH_GESTURES.has(name) !== touch) continue
    const given = await gesture.before?.()
    const seen = await watch(app, SECONDS, { during: () => gesture.during(given), zoom: ZOOM_GESTURES.has(name) })
    const after = (await gesture.after?.(given)) ?? {}
    out[name] = figures({ ...seen, figures: { ...seen.figures, ...after } })
    await sleep(1000)
  }
  const state = await call('get_state')
  await app.close()
  // What a run must show to be a run of the piece at all: the gestures put back what they changed.
  return {
    strokes: state.timeline.strokes,
    bpm: state.transport.bpm,
    sounding: state.transport.state === 'playing' ? 1 : 0,
    bars: state.transport.bars,
    page_errors: app.errors.length,
    errors: app.errors.slice(0, 5),
  }
}

const withFingers = [...TOUCH_GESTURES].some(wanted)
// The first page is not opened for fingers alone.
const first = !ONLY || [...ONLY].some((name) => !TOUCH_GESTURES.has(name)) ? await visit({ touch: false }) : null
const fingers = withFingers ? await visit({ touch: true }) : null
const said = first ?? fingers
console.log(
  JSON.stringify(
    {
      ...out,
      ...said,
      // The fingers' page says the same of itself, where there were two.
      ...(first && fingers ? Object.fromEntries(Object.entries(fingers).map(([key, value]) => [`touch_${key}`, value])) : {}),
    },
    null,
    1,
  ),
)
