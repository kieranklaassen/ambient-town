// The Samples list with every pack in it: what scrolling it and searching it cost.
//
//   PERF_DIST=<build> node script/perf/samples.mjs
//   PERF_SECONDS=5  how long each wheel is watched
//   PERF_SCALE=2    a high-density screen
//
// A new piece, stopped, so the figures are the list's own. The list opens
// with its first rows and draws the rest as the view nears them: the wheel is
// turned down it by the clock, then to its end, where every row is in the
// page, and back up; then a search is typed and emptied a letter at a time
// with every row drawn, which is the most a letter has to take away. Prints
// one JSON object.
import { open, sleep } from './rig.mjs'
import { COUNT_COMMITS, soundsReady, watch } from './watch.mjs'

const SECONDS = Number(process.env.PERF_SECONDS ?? 5)
const KEPT = ['frames_per_s', 'frame_work_p50_ms', 'frame_work_p95_ms', 'frame_work_max_ms', 'frame_gap_p95_ms', 'frame_gap_worst_ms', 'frames_over_33ms', 'main_script_ms_per_s', 'main_layout_ms_per_s', 'main_paint_ms_per_s', 'react_commits_per_s']
const figures = (seen) => Object.fromEntries(KEPT.filter((key) => key in seen.figures).map((key) => [key, seen.figures[key]]))

const app = await open({ init: COUNT_COMMITS, scale: Number(process.env.PERF_SCALE ?? 1) })
const { page, call } = app
await app.start()
await page.getByTestId('sample-row').first().waitFor()
// A first visit makes the factory sounds ready in the background: not the list's work.
await soundsReady(call)
const out = {}
out.packs = await page.getByTestId('sound-pack').locator('option').first().textContent()

// The rows are in a pane that scrolls: the nearest thing around them that does.
await page.evaluate(() => {
  let at = document.querySelector('[data-testid="sample-row"]')
  while (at && !(at.scrollHeight > at.clientHeight + 4 && /auto|scroll/.test(getComputedStyle(at).overflowY))) at = at.parentElement
  if (!at) throw new Error('Nothing around the rows of the Samples list scrolls.')
  window.__list = at
})
const list = () =>
  page.evaluate(() => {
    const pane = window.__list
    return { rows: pane.querySelectorAll('[data-testid="sample-row"]').length, elements: pane.querySelectorAll('*').length, scrolled_px: Math.round(pane.scrollTop), tall_px: pane.scrollHeight }
  })
out.as_opened = await list()

const box = await page.evaluate(() => {
  const { x, y, width, height } = window.__list.getBoundingClientRect()
  return { x, y, width, height }
})
const at = { x: Math.round(box.x + box.width / 2), y: Math.round(box.y + box.height / 2) }
await page.mouse.move(at.x, at.y)
const session = await page.context().newCDPSession(page)
const wheel = (deltaY) => session.send('Input.dispatchMouseEvent', { type: 'mouseWheel', x: at.x, y: at.y, deltaX: 0, deltaY })
/** The wheel turned over the list, a step every sixtieth of a second by the clock, whether or not the page has answered. */
async function wheelFor(seconds, deltaY) {
  const from = Date.now()
  const sent = []
  for (let step = 0; Date.now() < from + seconds * 1000; step += 1) {
    sent.push(wheel(deltaY))
    await sleep(Math.max(1, from + ((step + 1) * 1000) / 60 - Date.now()))
  }
  await Promise.all(sent)
}

/** The wheel turned down the list, a pane's worth at a time and a frame between, until it goes no further: every row drawn. */
async function toTheEnd() {
  const from = Date.now()
  let steps = 0
  for (let still = 0; still < 20 && steps < 6000; steps += 1) {
    const before = await page.evaluate(() => window.__list.scrollTop)
    await wheel(800)
    await page.evaluate(() => new Promise((done) => requestAnimationFrame(() => requestAnimationFrame(done))))
    still = (await page.evaluate(() => window.__list.scrollTop)) === before ? still + 1 : 0
  }
  return { steps: steps - 20, ms: Date.now() - from }
}

// Down the list, 40 px a step: rows are drawn ahead of the view as it goes.
out.wheel_down = { ...figures(await watch(app, SECONDS, { during: () => wheelFor(SECONDS, 40) })), ...(await list()) }

out.to_the_end = { ...(await toTheEnd()), ...(await list()) }

// Every row is in the page now: the wheel back up, and the page left alone.
out.wheel_up_every_row_drawn = figures(await watch(app, SECONDS, { during: () => wheelFor(SECONDS, -40) }))
out.at_rest_every_row_drawn = figures(await watch(app, SECONDS, {}))

/**
 * A word typed into the search a letter every 200 ms, then taken out again:
 * for each letter, how long from the key to the paint that shows what it
 * found (the browser's own count, to 8 ms).
 */
async function search(word) {
  await page.evaluate(() => {
    window.__keys = []
    window.__keyWatch?.disconnect()
    window.__keyWatch = new PerformanceObserver((entries) => {
      for (const entry of entries.getEntries()) if (entry.name === 'keydown') window.__keys.push(Math.round(entry.duration))
    })
    window.__keyWatch.observe({ type: 'event', durationThreshold: 16 })
  })
  await page.locator('input[data-testid="sample-filter"], [data-testid="sample-filter"] input').first().click()
  for (const letter of word) {
    await page.keyboard.type(letter)
    await sleep(200)
  }
  await sleep(600)
  const typed = await page.evaluate(() => window.__keys.splice(0))
  const found = await page.getByTestId('sample-count').textContent()
  for (let index = 0; index < word.length; index += 1) {
    await page.keyboard.press('Backspace')
    await sleep(200)
  }
  await sleep(600)
  const emptied = await page.evaluate(() => window.__keys.splice(0))
  return { found, key_to_paint_ms: typed, emptied_key_to_paint_ms: emptied }
}
out.search_drone = await search('drone')
// The list starts from its first rows after a search; to the end again for the next.
await toTheEnd()
out.rows_before_second_search = (await list()).rows
out.search_pad = await search('pad')
out.page_errors = app.errors.slice(0, 3)

console.log(JSON.stringify(out, null, 1))
await session.detach()
await app.close()
