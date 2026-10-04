// Does a zoom keep the place it is made at? Turning Ctrl and the wheel keeps
// what is under the pointer there, and two fingers keep what is between them.
//
//   PERF_DIST=<build> node script/perf/zoom-place.mjs
//
// A piece of 128 s, stopped, so the zoom runs from 1 to 64. The wheel is
// turned in from the whole loop to the most zoom with the pointer at three
// places in the pane, a step a frame and then sixty steps a second by the
// clock whether or not the page has answered, and once with the pointer moved
// to another place halfway; two fingers are spread about a spot, and spread
// while both move along. After every frame the place that was pointed at is
// looked up again: how far along the loop it was, at the width the loop has
// now, less how far the pane is scrolled. (Fingers that move along are looked
// up once each move has been drawn: the frames before that still show the
// place where the fingers were.) It ends with an error if that is ever more
// than PERF_PLACE_PX (2) from where it was.
//
// Last, two fingers are spread on a spot while the piece plays and the view
// follows it, on the open field and then with a stroke under each: the
// playhead must be in the pane on every frame and following still on, as
// under the wheel.
//
// A zoom out is not held to it: the loop's start or end comes to the edge of
// the pane, and the place cannot stay.
import { open, sleep } from './rig.mjs'

const MOST_PX = Number(process.env.PERF_PLACE_PX ?? 2)
const SCALE = Number(process.env.PERF_SCALE ?? 1)
// A step of the wheel as modes.mjs turns it: 64 of them go from 1 to 64.
const WHEEL_STEP = 13
const WHEEL_STEPS = 66
const out = {}
let worst = 0
// Two fingers on a spot made following wait, or lost the playhead.
let lost = false

/** The pane and the loop in it, as they are laid out now. */
const laidOut = (page) =>
  page.evaluate(() => {
    const view = document.querySelector('[data-testid="timeline-view"]')
    const room = document.querySelector('[data-testid="timeline-room"]')
    const pane = view.getBoundingClientRect()
    return { left: pane.left, width: pane.width, top: pane.top, height: pane.height, scroll: view.scrollLeft, loopPx: room.getBoundingClientRect().width, zoom: Number(view.dataset.zoom) }
  })

/**
 * Notes, on every frame from now, where the place at `x` px into the pane has
 * gone. The place is read off the page as it lies, or is `from` a place
 * followed before, counted on from there: read off a scroll of whole pixels
 * it is up to half a pixel out, and a zoom makes that as many times more.
 */
async function follow(page, x, from = null) {
  return page.evaluate(([px, before]) => {
    const view = document.querySelector('[data-testid="timeline-view"]')
    const room = document.querySelector('[data-testid="timeline-room"]')
    const loopPx = room.getBoundingClientRect().width
    const along = before ? before.along + (px - before.x) / loopPx : (view.scrollLeft + px) / loopPx
    const probe = (window.__place = { on: true, along, most: 0, last: 0, frames: 0, at: px })
    const tick = () => {
      if (!probe.on) return
      const off = along * room.getBoundingClientRect().width - view.scrollLeft - probe.at
      probe.last = off
      if (Math.abs(off) > Math.abs(probe.most)) probe.most = off
      probe.frames += 1
      requestAnimationFrame(tick)
    }
    requestAnimationFrame(tick)
    return { along, x: px }
  }, [x, from])
}
/** How far the place followed is from `x` px into the pane, now. */
const offNow = (page, x) =>
  page.evaluate((px) => {
    const view = document.querySelector('[data-testid="timeline-view"]')
    const room = document.querySelector('[data-testid="timeline-room"]')
    return window.__place.along * room.getBoundingClientRect().width - view.scrollLeft - px
  }, x)
const followed = (page) =>
  page.evaluate(() => {
    const probe = window.__place
    probe.on = false
    return { most_px: Number(probe.most.toFixed(2)), end_px: Number(probe.last.toFixed(2)), frames: probe.frames }
  })
const frames = (page, count = 2) =>
  page.evaluate((n) => new Promise((done) => {
    const next = (left) => (left <= 0 ? done() : requestAnimationFrame(() => next(left - 1)))
    next(n)
  }), count)

function note(name, seen) {
  out[name] = seen
  worst = Math.max(worst, Math.abs(seen.most_px))
}

async function piece(app) {
  await app.start()
  await app.call('set_length', { bars: 64 })
  await app.call('set_timeline_view', { zoom: 1, follow: false })
  await sleep(300)
}

// The wheel, with a mouse.
{
  const app = await open({ scale: SCALE })
  const { page, call } = app
  await piece(app)
  const session = await page.context().newCDPSession(page)
  const wheel = (x, y, deltaY) => session.send('Input.dispatchMouseEvent', { type: 'mouseWheel', x, y, deltaX: 0, deltaY, modifiers: 2 })
  for (const part of [0.4, 0.9, 0.03]) {
    for (const pace of ['frame', 'clock']) {
      await call('set_timeline_view', { zoom: 1 })
      await frames(page, 3)
      const pane = await laidOut(page)
      const x = Math.round(pane.width * part)
      const at = { x: Math.round(pane.left + x), y: Math.round(pane.top + pane.height / 2) }
      await page.mouse.move(at.x, at.y)
      await follow(page, at.x - pane.left)
      if (pace === 'frame') {
        for (let step = 0; step < WHEEL_STEPS; step += 1) {
          await wheel(at.x, at.y, -WHEEL_STEP)
          await frames(page, 2)
        }
      } else {
        const from = Date.now()
        const sent = []
        for (let step = 0; step < WHEEL_STEPS; step += 1) {
          sent.push(wheel(at.x, at.y, -WHEEL_STEP))
          await sleep(Math.max(1, from + ((step + 1) * 1000) / 60 - Date.now()))
        }
        await Promise.all(sent)
        await frames(page, 4)
      }
      const seen = await followed(page)
      note(`wheel_in_at_${Math.round(part * 100)}_percent_a_step_a_${pace === 'frame' ? 'frame' : 'sixtieth'}`, { ...seen, zoom: (await laidOut(page)).zoom })
    }
  }
  // Halfway in the pointer goes somewhere else: from there on the place under it there is the one that stays.
  {
    await call('set_timeline_view', { zoom: 1 })
    await frames(page, 3)
    const pane = await laidOut(page)
    const y = Math.round(pane.top + pane.height / 2)
    const seen = []
    let place = null
    for (const part of [0.4, 0.75]) {
      const x = Math.round(pane.left + pane.width * part)
      await page.mouse.move(x, y)
      await frames(page, 2)
      place = await follow(page, x - pane.left, place)
      for (let step = 0; step < WHEEL_STEPS / 2; step += 1) {
        await wheel(x, y, -WHEEL_STEP)
        await frames(page, 2)
      }
      seen.push(await followed(page))
    }
    const most = seen.reduce((a, b) => (Math.abs(b.most_px) > Math.abs(a.most_px) ? b : a))
    note('wheel_in_with_the_pointer_moved_halfway', { most_px: most.most_px, end_px: seen[1].end_px, frames: seen[0].frames + seen[1].frames, zoom: (await laidOut(page)).zoom })
  }
  out.page_errors = app.errors.slice(0, 3)
  await session.detach()
  await app.close()
}

// Two fingers, on a page opened for touch.
{
  const app = await open({ scale: SCALE, touch: true })
  const { page, call } = app
  await piece(app)
  await call('set_paint_tool', { tool: 'select' })
  const session = await page.context().newCDPSession(page)
  const touch = (type, points) => session.send('Input.dispatchTouchEvent', { type, touchPoints: points })
  const pane = await laidOut(page)
  const y = Math.round(pane.top + pane.height * 0.55)
  const mid = Math.round(pane.left + pane.width * 0.4)
  // Spread about a spot, then spread while both move along: the left finger stays, the right one goes.
  for (const [name, fingers, along] of [
    ['pinch_on_the_spot', (gap) => [{ x: mid - gap / 2, y, id: 0 }, { x: mid + gap / 2, y, id: 1 }], false],
    ['pinch_moving_along', (gap) => [{ x: mid - 30, y, id: 0 }, { x: mid - 30 + gap, y, id: 1 }], true],
  ]) {
    await call('set_timeline_view', { zoom: 1, follow: false })
    await frames(page, 3)
    const between = (gap) => {
      const [a, b] = fingers(gap)
      return (a.x + b.x) / 2 - pane.left
    }
    await touch('touchStart', fingers(60))
    await frames(page, 2)
    await follow(page, between(60))
    const drawn = { most: 0, last: 0, moves: 0 }
    // The first move is past what a hand at rest may shake by: from it on the fingers hold the view.
    for (let gap = 72; gap <= 60 * 16; gap += 12) {
      await touch('touchMove', fingers(gap))
      await frames(page, 2)
      drawn.last = await offNow(page, between(gap))
      if (Math.abs(drawn.last) > Math.abs(drawn.most)) drawn.most = drawn.last
      drawn.moves += 1
    }
    const seen = await followed(page)
    note(
      name,
      along
        ? { most_px: Number(drawn.most.toFixed(2)), end_px: Number(drawn.last.toFixed(2)), moves: drawn.moves, zoom: (await laidOut(page)).zoom }
        : { ...seen, zoom: (await laidOut(page)).zoom },
    )
    await touch('touchEnd', [])
    await frames(page, 2)
  }
  // The same spread on a spot while the piece plays and the view follows it: as
  // under the wheel, that is a zoom about the playhead, and following goes on.
  // The fingers go 40 px further apart a move, each telling of its own half in
  // turn: read after the first alone they would be a hand that moved along,
  // which makes following wait. Once on the open field, and once with strokes
  // under the fingers: the first to land takes hold of a stroke, which makes
  // following wait, and the second makes the two a pinch, which gives it back.
  const spot = (gap) => [{ x: mid - gap / 2, y, id: 0 }, { x: mid + gap / 2, y, id: 1 }]
  for (const where of ['open_field', 'stroke']) {
    await call('set_timeline_view', { zoom: 1, follow: true })
    if (where === 'stroke') {
      // Strokes all down the field where the fingers land, 40% of the way along the loop.
      const { soundId } = (await call('list_sounds', {})).sounds[0]
      const strokes = []
      for (let row = 0; row < 22; row += 2) strokes.push({ soundId, startSec: 44, durationSec: 7, row, rows: 2 }, { soundId, startSec: 51, durationSec: 7, row, rows: 2 })
      await call('add_strokes', { strokes })
      await frames(page, 3)
      const under = await page.evaluate(([points]) => points.map(({ x, y }) => !!document.elementFromPoint(x, y)?.closest('[data-testid="timeline-clip"]')), [spot(60)])
      if (!under.every(Boolean)) throw new Error('No stroke under the fingers: the field is laid out otherwise than this check takes it to be.')
    }
    await call('set_transport', { state: 'playing', from: 'start' })
    await sleep(1500)
    await page.evaluate(() => {
      const view = document.querySelector('[data-testid="timeline-view"]')
      const line = document.querySelector('[data-testid="playhead"]')
      const probe = (window.__inPane = { on: true, frames: 0, out: 0 })
      const tick = () => {
        if (!probe.on) return
        const pane = view.getBoundingClientRect()
        const at = line.getBoundingClientRect().left
        probe.frames += 1
        if (at < pane.left - 1 || at > pane.right + 1) probe.out += 1
        requestAnimationFrame(tick)
      }
      requestAnimationFrame(tick)
    })
    await touch('touchStart', spot(60))
    await frames(page, 2)
    for (let gap = 100; gap <= 260; gap += 40) {
      await touch('touchMove', spot(gap))
      await frames(page, 6)
    }
    await touch('touchEnd', [])
    await sleep(1000)
    const seen = await page.evaluate(() => {
      window.__inPane.on = false
      return { frames: window.__inPane.frames, frames_with_the_playhead_out_of_the_pane: window.__inPane.out }
    })
    const view = await call('set_timeline_view', {})
    out[where === 'stroke' ? 'pinch_on_a_stroke_while_followed' : 'pinch_on_the_spot_while_followed'] = { ...seen, follow: view.follow, zoom: view.zoom }
    if (view.follow !== 'on' || seen.frames_with_the_playhead_out_of_the_pane > 0) lost = true
    await call('set_transport', { state: 'stopped' })
  }
  out.touch_page_errors = app.errors.slice(0, 3)
  await session.detach()
  await app.close()
}

console.log(JSON.stringify({ ...out, worst_px: Number(worst.toFixed(2)), most_px: MOST_PX }, null, 1))
if (worst > MOST_PX) console.error(`A zoom moved the place it was made at by ${worst.toFixed(1)} px, more than ${MOST_PX}.`)
if (lost) console.error('Two fingers spread on a spot while the view followed the playhead made following wait, or took the playhead out of the pane.')
if (worst > MOST_PX || lost) process.exit(1)
