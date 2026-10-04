// Watching a page for a while: Chromium's trace of it, React's commits and the
// frames. bench.mjs and modes.mjs both read the page this way.
import { sleep } from './rig.mjs'
import { CATEGORIES, readTrace } from './trace.mjs'

/** Counts React's commits: React tells a devtools hook of each, also in a production build. Goes in `open({ init })`. */
export const COUNT_COMMITS = `(${() => {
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
}})()`

/**
 * Traces the page for `seconds`, or for as long as `during` takes: the
 * trace's figures, React's commits and the frames.
 *
 * With `zoom`, the steps of the zoom too: a frame that is about to paint the
 * loop at another zoom than the frame before it. Under a wheel or two fingers
 * the page paints frames between two steps that move only the playhead, so
 * its frames a second say little of how the zoom runs; the steps a second and
 * the time from one to the next say it.
 */
export async function watch(app, seconds, { categories = CATEGORIES, during, zoom = false } = {}) {
  const { browser, page } = app
  await browser.startTracing(page, { categories })
  await page.evaluate(() => {
    const view = document.querySelector('[data-testid="timeline-view"]')
    const probe = (window.__frames = {
      on: true,
      gaps: [],
      last: performance.now(),
      commits: window.__commits ?? 0,
      zoom: view?.dataset.zoom,
      steps: [],
    })
    const tick = (now) => {
      if (!probe.on) return
      probe.gaps.push(now - probe.last)
      probe.last = now
      // Read off the element, which costs no layout.
      if (view && view.dataset.zoom !== probe.zoom) {
        probe.zoom = view.dataset.zoom
        probe.steps.push(now)
      }
      requestAnimationFrame(tick)
    }
    requestAnimationFrame(tick)
  })
  const from = Date.now()
  if (during) await during()
  else await sleep(seconds * 1000)
  const seen = await page.evaluate(() => {
    const probe = window.__frames
    probe.on = false
    const gaps = probe.gaps.slice(1).sort((a, b) => a - b)
    const between = probe.steps.slice(1).map((at, index) => at - probe.steps[index]).sort((a, b) => a - b)
    return {
      frames: gaps.length,
      p95: gaps[Math.floor(gaps.length * 0.95)] ?? 0,
      worst: gaps[gaps.length - 1] ?? 0,
      slow: gaps.filter((gap) => gap > 33.4).length,
      commits: (window.__commits ?? 0) - probe.commits,
      steps: probe.steps.length,
      stepP50: between[Math.floor(between.length * 0.5)] ?? 0,
      stepP95: between[Math.floor(between.length * 0.95)] ?? 0,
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
      frame_gap_worst_ms: Number(seen.worst.toFixed(1)),
      frames_over_33ms: seen.slow,
      ...(zoom
        ? {
            zoom_steps_per_s: Number((seen.steps / (wallMs / 1000)).toFixed(1)),
            zoom_step_gap_p50_ms: Number(seen.stepP50.toFixed(1)),
            zoom_step_gap_p95_ms: Number(seen.stepP95.toFixed(1)),
          }
        : {}),
    },
  }
}

/**
 * Waits until the app has made its sounds ready in the background. On a first
 * visit every factory sound is rendered once audio runs (docs/preloading.md),
 * which takes most of a minute here and is not what a piece costs to play.
 * Ready is when the sounds held in memory have stopped growing for `quietMs`,
 * and then `afterMs` more for the ones that are only kept in the store.
 */
export async function soundsReady(call, { quietMs = 10_000, afterMs = 10_000, atMostMs = 120_000 } = {}) {
  const from = Date.now()
  let held = -1
  let since = Date.now()
  while (Date.now() - from < atMostMs) {
    const now = (await call('get_performance')).memory.soundsMb
    if (now !== held) {
      held = now
      since = Date.now()
    } else if (Date.now() - since >= quietMs) {
      break
    }
    await sleep(2000)
  }
  await sleep(afterMs)
  return Date.now() - from
}

/** Waits for the loop to come round, so that every run watches the same stretch of it. */
export async function loopStart(call, { withinSec = 1, atMostMs = 150_000 } = {}) {
  const from = Date.now()
  while (Date.now() - from < atMostMs) {
    const { transport } = await call('get_state')
    if (transport.state !== 'playing' || transport.positionSec < withinSec) return
    await sleep(Math.min(1000, Math.max(50, (transport.loopLengthSec - transport.positionSec) * 500)))
  }
}
