// Is there a frame with the pane bare after a far jump? Only the strokes and
// the ruler marks near the pane are made, so a jump has to bring its own.
//
//   PERF_DIST=<build> node script/perf/bare-frames.mjs
//
// A piece of 128 s with strokes all along it, zoom 16, Follow on, playing. On
// every frame, after its layout and before its paint (a ResizeObserver's turn),
// the page notes what of the ruler, the time lines and the strokes meets the
// pane. A frame is bare when the ruler has no mark in the pane, or a stroke
// that meets the pane stands there undrawn. It ends with an error if any is.
import { open, sleep } from './rig.mjs'
import { soundsReady } from './watch.mjs'

const app = await open({ scale: Number(process.env.PERF_SCALE ?? 1) })
const { page, call } = app
await app.start()
const listed = (await call('list_sounds', {})).sounds
await call('set_length', { bars: 64 })
const strokes = []
for (let index = 0; index < 48; index += 1) {
  strokes.push({ soundId: listed[index % 8].soundId, startSec: index * 2.6, durationSec: 6, row: (index * 5) % 20, rows: 2 })
}
await call('add_strokes', { strokes })
await soundsReady(call)
for (const positionSec of [20, 60, 100]) await call('set_marker', { positionSec })
await call('set_timeline_view', { zoom: 16, follow: true })
await call('set_transport', { state: 'playing', from: 'start' })
await sleep(800)

await page.evaluate(() => {
  const view = document.querySelector('[data-testid="timeline-view"]')
  const ruler = document.querySelector('[data-testid="timeline-ruler"]')
  const probe = document.createElement('div')
  probe.style.cssText = 'position:fixed;left:-9px;top:0;width:1px;height:1px'
  document.body.append(probe)
  const frames = []
  window.__frames = frames
  window.__label = ''
  const meets = (box, pane) => box.right > pane.left + 1 && box.left < pane.right - 1
  new ResizeObserver(() => {
    const pane = view.getBoundingClientRect()
    let marks = 0
    for (const mark of ruler.querySelectorAll('[data-sec]')) if (meets(mark.getBoundingClientRect(), pane)) marks += 1
    let lines = 0
    for (const line of document.querySelectorAll('[data-testid="field-time-lines"] [data-sec]')) {
      const box = line.getBoundingClientRect()
      if (box.left >= pane.left && box.left <= pane.right) lines += 1
    }
    let drawn = 0
    let empty = 0
    for (const stroke of view.querySelectorAll('[data-testid="timeline-clip"]')) {
      if (!meets(stroke.getBoundingClientRect(), pane)) continue
      if (stroke.hasAttribute('data-out-of-view')) empty += 1
      else drawn += 1
    }
    frames.push({ label: window.__label, scroll: Math.round(view.scrollLeft), marks, lines, drawn, empty })
  }).observe(probe)
  let wide = false
  const tick = () => {
    wide = !wide
    probe.style.width = wide ? '2px' : '1px'
    requestAnimationFrame(tick)
  }
  requestAnimationFrame(tick)
})

const label = (text) => page.evaluate((value) => (window.__label = value), text)
const jumps = [2, 3, 1, 3, 2, 1]
for (const [index, marker] of jumps.entries()) {
  await label(`jump ${index + 1} to marker ${marker}`)
  await call('go_to_marker', { marker })
  await sleep(500)
}
// The pane set far away by hand, Follow waiting: as a drag of the view line or a flung scroll lands.
await call('set_timeline_view', { follow: false })
for (let stop = 0; stop < 12; stop += 1) {
  await label(`scroll ${stop + 1}`)
  await page.evaluate((at) => (document.querySelector('[data-testid="timeline-view"]').scrollLeft = at), 900 + ((stop * 7919) % 16000))
  await sleep(250)
}
// The loop coming round with Follow on: from just before the end to the start.
await call('set_timeline_view', { follow: true })
await label('wrap')
await call('seek', { positionSec: 127.3 })
await sleep(1600)
await label('')

const frames = await page.evaluate(() => window.__frames)
const out = {}
for (const frame of frames) {
  if (!frame.label) continue
  const kind = frame.label.split(' ')[0]
  const of = (out[kind] ??= { frames: 0, bare_ruler: 0, empty_strokes: 0, gestures_with_a_bare_frame: new Set() })
  of.frames += 1
  const bare = frame.marks === 0 || frame.empty > 0
  if (frame.marks === 0) of.bare_ruler += 1
  if (frame.empty > 0) of.empty_strokes += 1
  if (bare) of.gestures_with_a_bare_frame.add(frame.label)
}
for (const of of Object.values(out)) of.gestures_with_a_bare_frame = of.gestures_with_a_bare_frame.size
console.log(JSON.stringify({ ...out, page_errors: app.errors.slice(0, 3) }, null, 1))
await app.close()
if (Object.values(out).some((of) => of.gestures_with_a_bare_frame > 0)) process.exit(1)
