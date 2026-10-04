// What a hand does to the page while the piece plays, as scripted pointer and
// key input: modes.mjs watches each, profile.mjs profiles one. Each has a
// `during` that takes about `seconds`, and may have a `before` (whose answer
// `during` and `after` are given) and an `after` that puts back what it
// changed and may answer with figures of its own.
import { sleep } from './rig.mjs'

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
  const zoomBack = async () => {
    await call('set_timeline_view', { zoom: 1 })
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
    // A number dragged up and down: the tempo, there and back.
    number_drag: {
      before: async () => {
        const tempo = await box('tempo')
        const at = { x: tempo.x + tempo.width / 2, y: tempo.y + tempo.height / 2 }
        const bpm = (await call('get_state')).transport.bpm
        await page.mouse.move(at.x, at.y)
        await page.mouse.down()
        return { at, bpm }
      },
      during: until(async (step, { at }) => {
        await page.mouse.move(at.x, at.y - 30 * Math.sin((step / 60) * Math.PI))
        await sleep(16)
      }),
      after: async ({ at, bpm }) => {
        await page.mouse.move(at.x, at.y)
        await page.mouse.up()
        await call('set_tempo', { bpm })
      },
    },
    // Ctrl and the wheel, zooming the field in and out around the pointer: a step a frame.
    zoom_wheel: {
      before: async () => {
        await overTheField()
        await page.keyboard.down('Control')
      },
      during: until(async (step) => {
        await page.mouse.wheel(0, Math.floor(step / 45) % 2 === 0 ? -30 : 30)
        await sleep(16)
      }),
      after: async () => {
        await page.keyboard.up('Control')
        await zoomBack()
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
    // Zoomed in to 8, the wheel alone moves along the loop: there and back.
    scroll: {
      before: async () => {
        await call('set_timeline_view', { zoom: 8, follow: false })
        await overTheField()
      },
      during: until(async (step) => {
        await page.mouse.wheel(0, Math.floor(step / 90) % 2 === 0 ? 60 : -60)
        await sleep(16)
      }),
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
