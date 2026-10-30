// @vitest-environment jsdom
//
// The pedals on the picture, drawn (`pages/live/visual-pedal-layer.tsx`): each of them the effect's own plate,
// placed and sized by shares of the layer, shown and never played; moved by a drag and picked by a press where the
// page hands it the edits; and drawn into another window's page with that window's own sizes and frames.
//
// The engine is the real one over stand-in devices (`agent/testing-engine.ts`), so a plate here reads an effect
// that is in the graph, as it does on the page.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as a page.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { createPortal } from 'react-dom'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo, type FrameScheduler } from '@kieranklaassen/live-mix/react'
import { emptyVisualSet, layPedal, type PedalPlace, type VisualSet } from '@kieranklaassen/live-mix/visuals'

import { runTool } from '@/agent/run'
import { createAudioTestHost, standIn } from '@/agent/testing-engine'
import type { LiveEngine } from '@/audio/live-engine'
import { UPRIGHT_PLATE_PX } from '@/pages/live/upright-plates'
import VisualPedalLayer, { type PedalMoves } from '@/pages/live/visual-pedal-layer'
import { laidPedals, pedalDevices, type LaidPedal } from '@/pages/live/visual-pedals'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

const engines: LiveEngine[] = []
const restores: (() => void)[] = []

afterEach(async () => {
  cleanup()
  for (const restore of restores.splice(0)) restore()
  for (const engine of engines.splice(0)) await engine.close()
})

/** How tall and wide every element says it is: jsdom lays nothing out. */
function sized(width: number, height: number, view: Window & typeof globalThis = window) {
  const proto = view.HTMLElement.prototype
  const was = Object.getOwnPropertyDescriptor(proto, 'clientHeight')
  Object.defineProperty(proto, 'clientHeight', { configurable: true, get: () => height })
  const box = vi.spyOn(view.Element.prototype, 'getBoundingClientRect').mockReturnValue({ x: 0, y: 0, left: 0, top: 0, right: width, bottom: height, width, height, toJSON: () => ({}) })
  restores.push(() => {
    if (was) Object.defineProperty(proto, 'clientHeight', was)
    else delete (proto as { clientHeight?: number }).clientHeight
    box.mockRestore()
  })
}

/** An engine whose master has an echo and a plate on it, and the pedals of a set that lays these effects by place in the chain. */
async function table(lay: (PedalPlace | null)[] = [{}]) {
  const { host, engine, context } = await createAudioTestHost({ bareMaster: true })
  engines.push(engine)
  for (const deviceId of ['tape-echo', 'plate-reverb']) standIn(engine, context, deviceId)
  for (const deviceId of ['tape-echo', 'plate-reverb']) {
    const outcome = await runTool(host, 'add_effect', { channel: 'master', deviceId }, 'script')
    if (!outcome.ok) throw new Error(outcome.error)
  }
  const effects = pedalDevices(engine, [])
  let set: VisualSet = emptyVisualSet()
  lay.forEach((place, index) => {
    if (place) set = layPedal(set, effects[index].id, place).set
  })
  return { engine, effects, set, pedals: laidPedals(set, effects) }
}

/** The edits the page hands the layer, written down as they are called. */
function movesOf() {
  const calls: unknown[][] = []
  const moves: PedalMoves = {
    begin: () => void calls.push(['begin']),
    move: (device, place) => void calls.push(['move', device, place]),
    end: () => void calls.push(['end']),
    pick: (device) => void calls.push(['pick', device]),
  }
  return { calls, moves }
}

const wrappers = (container: ParentNode = document) => [...container.querySelectorAll<HTMLElement>('[data-pedal]')]
const plates = (container: ParentNode = document) => [...container.querySelectorAll<HTMLElement>('[data-testid="visual-pedal"]')]

describe('the pedals on a picture', () => {
  it('draws each pedal as its effect\'s own plate, where the piece says it lies', async () => {
    sized(640, 360)
    const { engine, pedals, effects } = await table([{ x: 0.25, y: 0.5, size: 0.5, turn: 10 }, { x: 0.75, y: 0.4, size: 0.25, turn: 0 }])

    render(<VisualPedalLayer live={engine} pedals={pedals} />)

    const [echo, hall] = wrappers()
    expect(echo.getAttribute('data-pedal')).toBe(effects[0].id)
    expect(echo.style.left).toBe('25%')
    expect(echo.style.top).toBe('50%')
    expect(echo.style.transform).toBe('translate(-50%, -50%) rotate(10deg)')
    expect(hall.style.left).toBe('75%')
    expect(hall.style.transform).toBe('translate(-50%, -50%) rotate(0deg)')
    // A plate is an upright one, as tall as its share of the picture: half of 360 px over a plate of 300.
    const [first, second] = plates()
    expect(first.style.zoom).toBe(String((0.5 * 360) / UPRIGHT_PLATE_PX))
    expect(second.style.zoom).toBe(String((0.25 * 360) / UPRIGHT_PLATE_PX))
    expect(first.textContent).toContain('Tape Echo')
  })

  it('shows the effect as it stands: a knob that is turned moves on the pedal', async () => {
    sized(640, 360)
    const { engine, pedals, effects } = await table()
    render(<VisualPedalLayer live={engine} pedals={pedals} />)
    const before = plates()[0].innerHTML

    act(() => effects[0].device.setParam('feedback', 0.9))

    expect(plates()[0].innerHTML).not.toBe(before)
  })

  it('is shown, never played: nothing on a plate takes a press or the focus', async () => {
    sized(640, 360)
    const { engine, pedals } = await table()
    render(<VisualPedalLayer live={engine} pedals={pedals} />)

    expect(plates()[0].closest('[inert]')).not.toBeNull()
    // Left out where pedals cannot be moved: the layer then takes no press at all.
    expect(screen.getByTestId('visual-pedals').hasAttribute('data-moves')).toBe(false)
    expect(wrappers()[0].getAttribute('role')).toBeNull()
  })

  it('draws nothing until the picture has a height, and nothing with no engine', async () => {
    const { engine, pedals } = await table()
    sized(640, 0)
    const { unmount } = render(<VisualPedalLayer live={engine} pedals={pedals} />)
    expect(plates()).toEqual([])
    unmount()

    sized(640, 360)
    render(<VisualPedalLayer live={null} pedals={pedals} />)
    expect(plates()).toEqual([])
  })

  it('keeps a pedal\'s plate when another comes to lie over it', async () => {
    sized(640, 360)
    const { engine, effects, set } = await table([{}, {}])
    const view = render(<VisualPedalLayer live={engine} pedals={laidPedals(set, effects)} />)
    const [echo] = wrappers()

    // The echo is moved, and so drawn last.
    const moved = layPedal(set, effects[0].id, { x: 0.9 }).set
    view.rerender(<VisualPedalLayer live={engine} pedals={laidPedals(moved, effects)} />)

    expect(wrappers().map((each) => each.getAttribute('data-pedal'))).toEqual([effects[1].id, effects[0].id])
    expect(wrappers()[1]).toBe(echo)
  })
})

describe('moving a pedal on the picture', () => {
  async function drawn(picked: string | null = null) {
    sized(640, 360)
    const made = await table([{ x: 0.25, y: 0.5 }, { x: 0.75, y: 0.5 }])
    const edits = movesOf()
    const under = vi.fn()
    render(
      <div onClick={under} onPointerDown={under}>
        <VisualPedalLayer live={made.engine} pedals={made.pedals} moves={edits.moves} picked={picked ?? made.effects[1].id} />
      </div>,
    )
    return { ...made, ...edits, under }
  }

  it('is one step from press to release, in shares of the picture', async () => {
    const { calls, effects, under } = await drawn()
    const [echo] = wrappers()

    fireEvent.pointerDown(echo, { pointerId: 1, button: 0, clientX: 100, clientY: 100 })
    // Not yet a drag: the pointer has hardly moved.
    fireEvent.pointerMove(echo, { pointerId: 1, clientX: 101, clientY: 101 })
    expect(calls).toEqual([])
    fireEvent.pointerMove(echo, { pointerId: 1, clientX: 164, clientY: 136 })
    fireEvent.pointerMove(echo, { pointerId: 1, clientX: 228, clientY: 100 })
    fireEvent.pointerUp(echo, { pointerId: 1, clientX: 228, clientY: 100 })

    expect(calls).toEqual([
      ['begin'],
      ['move', effects[0].id, { x: 0.25 + 64 / 640, y: 0.5 + 36 / 360 }],
      ['move', effects[0].id, { x: 0.25 + 128 / 640, y: 0.5 }],
      ['end'],
    ])
    // The picture under it took none of it for a press on itself.
    expect(under).not.toHaveBeenCalled()
  })

  it('picks the pedal at a press that is no drag', async () => {
    const { calls, effects, under } = await drawn()
    const [echo] = wrappers()

    fireEvent.pointerDown(echo, { pointerId: 1, button: 0, clientX: 100, clientY: 100 })
    fireEvent.pointerUp(echo, { pointerId: 1, clientX: 100, clientY: 100 })
    fireEvent.click(echo)

    expect(calls).toEqual([['pick', effects[0].id]])
    expect(under).not.toHaveBeenCalled()
  })

  it('ends the step when the drag is taken from it, and picks nothing', async () => {
    const { calls } = await drawn()
    const [echo] = wrappers()

    fireEvent.pointerDown(echo, { pointerId: 1, button: 0, clientX: 100, clientY: 100 })
    fireEvent.pointerMove(echo, { pointerId: 1, clientX: 140, clientY: 100 })
    fireEvent.pointerCancel(echo, { pointerId: 1 })

    expect(calls.map(([name]) => name)).toEqual(['begin', 'move', 'end'])
  })

  it('ends the step when the picture goes mid-drag', async () => {
    const { calls } = await drawn()
    const [echo] = wrappers()
    fireEvent.pointerDown(echo, { pointerId: 1, button: 0, clientX: 100, clientY: 100 })
    fireEvent.pointerMove(echo, { pointerId: 1, clientX: 140, clientY: 100 })

    cleanup()

    expect(calls.at(-1)).toEqual(['end'])
  })

  it('leaves the other buttons and a second pointer alone', async () => {
    const { calls } = await drawn()
    const [echo] = wrappers()

    fireEvent.pointerDown(echo, { pointerId: 1, button: 2, clientX: 100, clientY: 100 })
    fireEvent.pointerMove(echo, { pointerId: 1, clientX: 180, clientY: 100 })
    fireEvent.pointerUp(echo, { pointerId: 1, clientX: 180, clientY: 100 })
    fireEvent.pointerDown(echo, { pointerId: 1, button: 0, clientX: 100, clientY: 100 })
    fireEvent.pointerMove(echo, { pointerId: 2, clientX: 180, clientY: 100 })

    expect(calls).toEqual([])
  })

  it('marks the picked pedal, and says in the Info view what a pedal is', async () => {
    const { effects } = await drawn()
    const [echo, hall] = wrappers()

    expect(echo.hasAttribute('data-picked')).toBe(false)
    expect(hall.hasAttribute('data-picked')).toBe(true)
    expect(screen.getByTestId('visual-pedals').hasAttribute('data-moves')).toBe(true)
    expect(echo.getAttribute('aria-label')).toBe(`${effects[0].name}, Master, on the picture`)
    expect(resolveInfo(echo)?.title).toBe(`${effects[0].name}, Master`)
    expect(resolveInfo(echo)?.text).toContain('Drag it to move it')
  })
})

describe('the pedals in a window the page opened', () => {
  /** Another window's page, with the place that is kept for the pedals. */
  function otherWindow() {
    const frame = document.createElement('iframe')
    document.body.append(frame)
    restores.push(() => frame.remove())
    const view = frame.contentWindow as Window & typeof globalThis
    const place = view.document.createElement('div')
    view.document.body.append(place)
    return { view, place }
  }

  function Portal({ live, pedals, place, frame }: { live: LiveEngine; pedals: readonly LaidPedal[]; place: HTMLElement; frame?: FrameScheduler }) {
    return createPortal(<VisualPedalLayer live={live} pedals={pedals} frame={frame} theme="dark" testId="visual-screen-pedals" />, place)
  }

  it('draws the plates there, sized by that window\'s picture and lettered in the theme it is told', async () => {
    const { view, place } = otherWindow()
    // This page's own elements say nothing of that window's size.
    sized(100, 0)
    sized(1280, 720, view)
    const { engine, pedals } = await table([{ size: 0.5 }])

    render(<Portal live={engine} pedals={pedals} place={place} />)

    const layer = place.querySelector<HTMLElement>('[data-testid="visual-screen-pedals"]')!
    expect(layer.ownerDocument).toBe(view.document)
    expect(layer.getAttribute('data-lm-theme')).toBe('dark')
    expect(plates(place)).toHaveLength(1)
    expect(plates(place)[0].style.zoom).toBe(String((0.5 * 720) / UPRIGHT_PLATE_PX))
    expect(plates()).toEqual([])
  })

  it('follows that window\'s size with that window\'s own watcher', async () => {
    const { view, place } = otherWindow()
    const watched: Element[] = []
    const here = vi.fn()
    class Watcher {
      observe(element: Element) {
        watched.push(element)
      }
      disconnect() {}
      unobserve() {}
    }
    const was = { there: view.ResizeObserver, here: window.ResizeObserver }
    view.ResizeObserver = Watcher as unknown as typeof ResizeObserver
    window.ResizeObserver = class extends Watcher {
      observe(element: Element) {
        here(element)
      }
    } as unknown as typeof ResizeObserver
    restores.push(() => {
      view.ResizeObserver = was.there
      window.ResizeObserver = was.here
    })
    sized(1280, 720, view)
    const { engine, pedals } = await table()

    render(<Portal live={engine} pedals={pedals} place={place} />)

    const layer = place.querySelector('[data-testid="visual-screen-pedals"]')
    expect(watched).toContain(layer)
    expect(here).not.toHaveBeenCalledWith(layer)
  })

  it('takes its plates out of that window when the page stops drawing them', async () => {
    const { view, place } = otherWindow()
    sized(1280, 720, view)
    const { engine, pedals } = await table()
    const drawn = render(<Portal live={engine} pedals={pedals} place={place} />)
    expect(plates(place)).toHaveLength(1)

    drawn.unmount()

    expect(place.childElementCount).toBe(0)
  })
})
