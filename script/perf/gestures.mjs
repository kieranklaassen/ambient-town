// What a hand does to the page while the piece plays, as scripted pointer and
// key input: modes.mjs watches each, profile.mjs profiles one. Each has a
// `during` that takes about `seconds`, and may have a `before` (whose answer
// `during` and `after` are given) and an `after` that puts back what it
// changed and may answer with figures of its own.
import { sleep } from './rig.mjs'

/** The gestures made with fingers: their page is opened for touch (`open({ touch: true })`), the others' is not. */
export const TOUCH_GESTURES = new Set(['pinch'])
/** The gestures that zoom: their watch counts the steps of the zoom as well as the frames (`watch({ zoom: true })`). */
export const ZOOM_GESTURES = new Set(['zoom_wheel', 'pinch', 'zoom_cells'])

// Two fingers land this far apart, about as two fingertips side by side are,
// and spread until the loop is this many times as wide (the most the app
// zooms a piece of sixteen bars), where the field has the room.
const PINCH_GAP_PX = 48
const PINCH_MOST = 16
/** From the fingers together to the fingers apart, and as long back. */
const PINCH_MS = 750
// What one step of the wheel turns while zooming: 45 of them take a piece of
// sixteen bars from 1 to about its limit of 16.
const WHEEL_ZOOM_STEP = 13

export function gestures(app, { sounds, seconds, asOpened }) {
  const { page, call } = app
  const box = async (testId) => {
    const found = await page.getByTestId(testId).first().boundingBox()
    if (!found) throw new Error(`Nothing on the page is called ${testId}.`)
    return found
  }
  const until = (work) => async (given) => {
    const end = Date.now() + seconds * 1000
    for (let step = 0; Date.now() < end; step += 1) await work(step, given)
  }
  /** A drag from one point to another over `ms`, a move a frame. */
  async function drag(from, to, ms) {
    const steps = Math.max(2, Math.round(ms / 16))
    await page.mouse.move(from.x, from.y)
    await page.mouse.down()
    for (let step = 1; step <= steps; step += 1) {
      await page.mouse.move(from.x + ((to.x - from.x) * step) / steps, from.y + ((to.y - from.y) * step) / steps)
      await sleep(16)
    }
    await page.mouse.up()
  }
  /** Drags across the field, one under the other. */
  async function strokesOnTheField() {
    const field = await box('timeline-view')
    const count = Math.round(seconds / 1.3)
    for (let index = 0; index < count; index += 1) {
      const y = field.y + field.height * (0.2 + (0.6 * index) / count)
      await drag({ x: field.x + field.width * 0.15, y }, { x: field.x + field.width * 0.6, y: y + 12 }, 1100)
      await sleep(200)
    }
  }
  const overTheField = async () => {
    const field = await box('timeline-view')
    await page.mouse.move(field.x + field.width / 2, field.y + field.height / 2)
  }
  /**
   * The wheel turned over the middle of the field, a step every sixtieth of a
   * second by the clock for the watched time. A step is not waited for: a
   * page that is slow hears of several at its next frame, and two builds are
   * given the same turns in the same time.
   */
  async function wheelByTheClock(deltaOf, { ctrl = false } = {}) {
    const field = await box('timeline-view')
    const at = { x: Math.round(field.x + field.width / 2), y: Math.round(field.y + field.height / 2) }
    const session = await page.context().newCDPSession(page)
    const from = Date.now()
    const sent = []
    let failed = null
    await until(async (step) => {
      const turn = session.send('Input.dispatchMouseEvent', { type: 'mouseWheel', x: at.x, y: at.y, deltaX: 0, deltaY: deltaOf(step), modifiers: ctrl ? 2 : 0 })
      sent.push(turn.catch((error) => (failed ??= error)))
      await sleep(Math.max(1, from + ((step + 1) * 1000) / 60 - Date.now()))
    })()
    await Promise.all(sent)
    await session.detach()
    if (failed) throw failed
  }
  const zoomBack = async () => {
    await call('set_timeline_view', { zoom: 1 })
  }
  /**
   * Where two fingers can land on the open field, `PINCH_GAP_PX` apart, with
   * room to spread: a quarter of the way to the left and three to the right.
   * No stroke is under either: a finger that lands on a stroke takes hold of
   * it, and on a slow machine the second finger then comes too late to make
   * the two a pinch.
   */
  async function placeToPinch() {
    const field = await box('timeline-view')
    const reach = Math.min(PINCH_GAP_PX * PINCH_MOST, field.width * 0.8) - PINCH_GAP_PX
    const found = await page.evaluate(
      ([bounds, gap, spread]) => {
        const open = (x, y) => document.elementFromPoint(x, y)?.closest('[data-testid]')?.dataset.testid === 'timeline-surface'
        for (const part of [0.55, 0.45, 0.65, 0.35, 0.75, 0.25, 0.85, 0.15]) {
          const y = Math.round(bounds.y + bounds.height * part)
          const from = Math.ceil(bounds.x + 16 + spread * 0.25)
          const to = bounds.x + bounds.width - 16 - gap - spread * 0.75
          for (let x = from; x <= to; x += 8) if (open(x, y) && open(x + gap, y)) return { x, y }
        }
        return null
      },
      [field, PINCH_GAP_PX, reach],
    )
    if (!found) throw new Error('No open place on the field for two fingers to land.')
    return { ...found, reach }
  }

  return {
    // Paint: strokes of a sound drawn across the field.
    paint: {
      before: async () => {
        await call('set_brush', { soundId: sounds[0].soundId })
        await call('set_paint_tool', { tool: 'paint' })
        return (await call('get_state')).timeline.strokes
      },
      during: strokesOnTheField,
      after: async (strokesBefore) => {
        const painted = (await call('get_state')).timeline.strokes - strokesBefore
        if (painted > 0) await call('undo', { steps: painted })
        return { strokes_painted: painted }
      },
    },
    // Sketch: the same drags with the Sketch tool, which draws a line and asks for words.
    sketch: {
      before: () => call('set_paint_tool', { tool: 'sketch' }),
      during: strokesOnTheField,
      after: async () => {
        await page.keyboard.press('Escape')
        const { sketches } = await call('list_sketches', {})
        if (sketches?.length) await call('drop_sketches', {})
      },
    },
    // The pointer going over the field and the mixer: the info view and the hover states follow it.
    hover: {
      before: () => call('set_paint_tool', { tool: 'select' }),
      during: until(async (step) => {
        await page.mouse.move(60 + ((step * 23) % 1320), 120 + ((step * 37) % 740))
        await sleep(16)
      }),
    },
    // A number dragged up and down: Length, which shows the number moving and
    // takes it only where the hand lets go. Esc puts it back before it does.
    number_drag: {
      before: async () => {
        const field = await box('length-field')
        const at = { x: field.x + field.width / 2, y: field.y + field.height / 2 }
        await page.mouse.move(at.x, at.y)
        await page.mouse.down()
        return { at }
      },
      during: until(async (step, { at }) => {
        await page.mouse.move(at.x, at.y - 30 * Math.sin((step / 60) * Math.PI))
        await sleep(16)
      }),
      after: async ({ at }) => {
        await page.keyboard.press('Escape')
        await page.mouse.move(at.x, at.y)
        await page.mouse.up()
      },
    },
    // Ctrl and the wheel, zooming the field in and out around the pointer:
    // sixty steps a second by the clock, in for 45 and out for 45, as a
    // wheel turns whether or not the page has answered.
    zoom_wheel: {
      before: overTheField,
      during: () => wheelByTheClock((step) => (Math.floor(step / 45) % 2 === 0 ? -WHEEL_ZOOM_STEP : WHEEL_ZOOM_STEP), { ctrl: true }),
      after: zoomBack,
    },
    // Two fingers on the open field, spread and closed again without lifting:
    // in to 16 and back out every second and a half, at an even rate of zoom.
    // The fingers are where the clock says, as a hand's are, and the browser
    // is told sixty times a second whether or not the page has answered, as a
    // screen tells it: a page that is slow hears of the newest place at each
    // of its frames, and the zoom covers the same ground in the same time.
    // Both fingers move, the right one three times as far as the left, so the
    // place between them moves along too: the view is theirs from the first
    // moves, and following waits, as it does under any pinch that is not made
    // exactly on the spot.
    pinch: {
      before: async () => {
        if (!app.touch) throw new Error('pinch is made on a page opened for touch: open({ touch: true }).')
        await call('set_paint_tool', { tool: 'select' })
        return { at: await placeToPinch(), session: await page.context().newCDPSession(page) }
      },
      during: async ({ at, session }) => {
        const fingers = (spread) => [
          { x: at.x - spread * 0.25, y: at.y, id: 0 },
          { x: at.x + PINCH_GAP_PX + spread * 0.75, y: at.y, id: 1 },
        ]
        const most = (at.reach + PINCH_GAP_PX) / PINCH_GAP_PX
        await session.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: fingers(0) })
        const from = Date.now()
        const sent = []
        let failed = null
        await until(async (step) => {
          const turn = ((Date.now() - from) / PINCH_MS) % 2
          const apart = turn <= 1 ? turn : 2 - turn
          // Not waited for: a screen goes on saying where the fingers are while the page is busy.
          const move = session.send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: fingers(PINCH_GAP_PX * (most ** apart - 1)) })
          sent.push(move.catch((error) => (failed ??= error)))
          // The next sixtieth of a second by the clock, however long this one took.
          await sleep(Math.max(1, from + ((step + 1) * 1000) / 60 - Date.now()))
        })()
        // The page has heard of every move before the watch is over.
        await Promise.all(sent)
        if (failed) throw failed
      },
      after: async ({ session }) => {
        await session.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] })
        await session.detach()
        await call('set_timeline_view', { zoom: 1, follow: true })
      },
    },
    // The + and − cells of the transport bar: in four times, out four times, a press every 400 ms.
    zoom_cells: {
      during: until(async (step) => {
        await page.getByTestId(Math.floor(step / 4) % 2 === 0 ? 'zoom-in' : 'zoom-out').click()
        await sleep(400)
      }),
      after: zoomBack,
    },
    // Zoomed in to 8, the wheel alone moves along the loop: there and back, sixty steps a second by the clock.
    scroll: {
      before: async () => {
        await call('set_timeline_view', { zoom: 8, follow: false })
        await overTheField()
      },
      during: () => wheelByTheClock((step) => (Math.floor(step / 90) % 2 === 0 ? 60 : -60)),
      after: async () => {
        await call('set_timeline_view', { zoom: 1, follow: true })
      },
    },
    // Zoomed in to 8 with Follow on: the loop runs past under a playhead held in the middle.
    follow: {
      before: () => call('set_timeline_view', { zoom: 8, follow: true }),
      during: () => sleep(seconds * 1000),
      after: zoomBack,
    },
    // M, the mixer along the bottom, shown and put away.
    mixer_key: {
      // The key goes to the page, not to a field that has the caret.
      before: () => page.evaluate(() => document.activeElement?.blur?.()),
      during: until(async () => {
        await page.keyboard.press('m')
        await sleep(480)
      }),
      after: () => call('set_layout', asOpened),
    },
  }
}
