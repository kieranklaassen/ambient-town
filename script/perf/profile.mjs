// Where the page's script time goes while the piece plays: a CPU profile of
// the main thread, summed by function. Run it on a build that is not minified
// so the names are the source's:
//
//   npx vite build -c vite.standalone.config.ts --minify false --outDir /tmp/dist-named
//   PERF_DIST=/tmp/dist-named node script/perf/profile.mjs
//
// PERF_LAYOUT is a JSON object for set_layout before the watch (the mixer,
// focus mode, the perform deck); PERF_GESTURE names one of gestures.mjs to
// do meanwhile (zoom_wheel, pinch, scroll, paint); PERF_REST=1 profiles the page at
// rest; PERF_BARS a longer piece.
import { playPiece, restPiece } from './piece.mjs'
import { TOUCH_GESTURES, gestures } from './gestures.mjs'
import { open, sleep } from './rig.mjs'
import { soundsReady } from './watch.mjs'

const SECONDS = Number(process.env.PERF_SECONDS ?? 8)
const TOP = Number(process.env.PERF_TOP ?? 45)
const LAYOUT = process.env.PERF_LAYOUT ? JSON.parse(process.env.PERF_LAYOUT) : null

// A gesture made with fingers has a page opened for touch.
const app = await open({ touch: TOUCH_GESTURES.has(process.env.PERF_GESTURE), scale: Number(process.env.PERF_SCALE ?? 1) })
const { page, call } = app
await app.start()
const sounds = await playPiece(call)
await soundsReady(call)
if (process.env.PERF_BARS) await call('set_length', { bars: Number(process.env.PERF_BARS) })
if (LAYOUT) await call('set_layout', LAYOUT)
if (process.env.PERF_REST) await restPiece(call)
const gesture = process.env.PERF_GESTURE
  ? gestures(app, { sounds, seconds: SECONDS, asOpened: { focus: false, barOpen: true, stripView: 'mix' } })[process.env.PERF_GESTURE]
  : null
if (process.env.PERF_GESTURE && !gesture) throw new Error(`No gesture is called ${process.env.PERF_GESTURE}.`)
await sleep(1500)
const given = await gesture?.before?.()

const session = await page.context().newCDPSession(page)
await session.send('Profiler.enable')
await session.send('Profiler.setSamplingInterval', { interval: 200 })
await session.send('Profiler.start')
if (gesture) await gesture.during(given)
else await sleep(SECONDS * 1000)
const { profile } = await session.send('Profiler.stop')
await app.close()

const byId = new Map(profile.nodes.map((node) => [node.id, node]))
const parent = new Map()
for (const node of profile.nodes) for (const child of node.children ?? []) parent.set(child, node.id)
const self = new Map()
const total = new Map()
const deltas = profile.timeDeltas
const label = (node) => {
  const frame = node.callFrame
  const file = frame.url.split('/').pop()?.replace(/-[A-Za-z0-9_]{8}\.js$/, '.js') ?? ''
  return `${frame.functionName || '(anonymous)'} ${file}:${frame.lineNumber + 1}`
}
profile.samples.forEach((id, index) => {
  const micros = deltas[index] ?? 0
  const node = byId.get(id)
  self.set(label(node), (self.get(label(node)) ?? 0) + micros)
  const seen = new Set()
  for (let at = id; at !== undefined; at = parent.get(at)) {
    const name = label(byId.get(at))
    if (seen.has(name)) continue
    seen.add(name)
    total.set(name, (total.get(name) ?? 0) + micros)
  }
})
const perSecond = (micros) => Number((micros / 1000 / SECONDS).toFixed(2))
const top = (map) =>
  [...map.entries()]
    .sort((a, b) => b[1] - a[1])
    .slice(0, TOP)
    .map(([name, micros]) => `${String(perSecond(micros)).padStart(8)}  ${name}`)
console.log(`ms per second of ${process.env.PERF_REST ? 'rest' : 'play'}${gesture ? `, ${process.env.PERF_GESTURE}` : ''}${LAYOUT ? `, layout ${JSON.stringify(LAYOUT)}` : ''}\n\nself\n${top(self).join('\n')}\n\nwith what it calls\n${top(total).join('\n')}`)
