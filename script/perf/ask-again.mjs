// A sound pressed a second time: how long until it is there.
//
//   PERF_DIST=<build> node script/perf/ask-again.mjs
//   PERF_NEAR=6   how many rows the pointer passes before the second press
//
// Every render lane is taken by three sounds that were asked for. A fourth is
// asked for and waits; a fifth is asked for after it, which makes the fourth
// a prediction; the pointer then goes down some rows of the Samples list,
// each a newer prediction. Then the fourth is asked for again, as a second
// press of its row would. The figure is how long it takes from that second
// ask until its audio is in the engine, and how many other sounds got there
// first. The second ask has to come while the first three still render, about
// a second: a run where it came later says so and is not a figure. All of them are sounds of the packs that nothing has rendered yet:
// a new browser every run, so no render is kept from an earlier one.
//
// The asks are the agent's `audition_sound`, which waits for the sound as a
// press does; the predictions are the pointer's own, over the rows. Prints
// one JSON object.
import { open, sleep } from './rig.mjs'
import { soundsReady } from './watch.mjs'

const NEAR = Number(process.env.PERF_NEAR ?? 6)

const app = await open({})
const { page, call } = app
await app.start()
await page.getByTestId('sample-row').first().waitFor()
// A first visit makes the factory sounds ready in the background: the lanes are free once that is done.
await soundsReady(call)

// The packs' rows that are in the pane, to point at, and some further down the list, to ask for.
const rows = await page.evaluate(() => {
  let pane = document.querySelector('[data-testid="sample-row"]')
  while (pane && !(pane.scrollHeight > pane.clientHeight + 4 && /auto|scroll/.test(getComputedStyle(pane).overflowY))) pane = pane.parentElement
  if (!pane) throw new Error('Nothing around the rows of the Samples list scrolls.')
  const within = pane.getBoundingClientRect()
  const packs = [...pane.querySelectorAll('[data-testid="sample-row"]')].filter((row) => Number(row.dataset.rowKey) >= 1_000_001_000)
  // The pane starts at the first of them.
  pane.scrollTop += packs[0].getBoundingClientRect().top - within.top
  const seen = []
  const below = []
  for (const row of packs) {
    const box = row.getBoundingClientRect()
    const entry = { id: Number(row.dataset.rowKey), x: Math.round(box.left + box.width / 2), y: Math.round(box.top + box.height / 2) }
    if (box.top >= within.top && box.bottom <= within.bottom) seen.push(entry)
    else if (box.top > within.bottom) below.push(entry)
  }
  return { seen, below }
})
if (rows.seen.length < NEAR || rows.below.length < 5) throw new Error(`Too few rows of the packs: ${rows.seen.length} in the pane, ${rows.below.length} below it.`)
const [first, second, third, again, newer] = rows.below.slice(-5).map((row) => row.id)
const before = (await call('get_performance')).memory.sounds

// Each ask says when its sound was there, by the page's own clock.
await page.evaluate(([taking, waiting, after]) => {
  const landed = (window.__landed = {})
  window.__asked = performance.now()
  window.__ask = (soundId) => {
    const done = () => (landed[soundId] ??= performance.now())
    return window.ambientLive.call('audition_sound', { soundId }).then(done, done)
  }
  for (const soundId of taking) void window.__ask(soundId)
  void window.__ask(waiting)
  void window.__ask(after)
}, [[first, second, third], again, newer])

// The pointer goes down the rows in the pane, quickly: the three renders that have the lanes take about a second.
for (const row of rows.seen.slice(0, NEAR)) {
  await page.mouse.move(row.x, row.y, { steps: 2 })
  await sleep(15)
}

const seen = await page.evaluate(async (soundId) => {
  const from = performance.now()
  // Already there: the lanes were not taken for long enough, and there is nothing to read.
  const early = window.__landed[soundId] !== undefined
  await window.__ask(soundId)
  const at = window.__landed[soundId]
  return {
    early,
    second_ask_ms: Math.round(from - window.__asked),
    wait_ms: Math.round(at - from),
  }
}, again)
const after = (await call('get_performance')).memory.sounds

console.log(
  JSON.stringify(
    {
      rows_pointed_at: NEAR,
      asked_again_ms_after_the_first_ask: seen.second_ask_ms,
      there_ms_after_it_was_asked_again: seen.wait_ms,
      there_before_it_was_asked_again: seen.early,
      // Three of them had the lanes; the newer ask is often a fourth, where its sound renders in less time.
      sounds_there_before_it: after - before - 1,
      page_errors: app.errors.slice(0, 3),
    },
    null,
    1,
  ),
)
await app.close()
