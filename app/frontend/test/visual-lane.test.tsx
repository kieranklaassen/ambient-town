// @vitest-environment jsdom
//
// The Visuals section of the timeline as a person meets it: a block for each
// visual that is not linked to a stroke, in up to four rows. A click picks a
// block, a drag moves it along the grid and from row to row as one undo step,
// its ends make it longer or shorter, a double click draws it for the whole
// piece or for a stretch again, the keys work on the block that has them, and
// a style dragged in from the browser lands where it is let go.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useState, type KeyboardEvent as ReactKeyboardEvent } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { findMapSpots } from '@/pages/live/map-targets'
import { VISUAL_DRAG_MIME, type VisualDragPayload } from '@/pages/live/visual-drag'
import VisualLane, { VISUAL_ROW_PX, visualLaneRows } from '@/pages/live/visual-lane'
import { visualEdits, type VisualEdits, type VisualsControl, type VisualsStore } from '@/pages/live/visuals-control'
import { emptyVisualSet, firstKnobs, type Visual, type VisualSet } from '@kieranklaassen/live-mix/visuals'
import { undescribedControls } from './info-coverage'

// The piece is sixteen bars of four at 120: 64 beats. The lane is 640 px wide,
// so a beat is ten pixels of it, and it starts 100 px along and 40 px down:
// there is a browser to its left and a ruler above it.
const LANE = { left: 100, top: 40, width: 640, height: 80 }
const x = (beat: number) => LANE.left + beat * 10
/** The middle of a row. */
const y = (lane: number) => LANE.top + lane * 20 + 10

function visual(id: string, over: Partial<Visual> = {}): Visual {
  const kind = over.kind ?? 'dot-screen'
  return { id, kind, variation: 0, stroke: null, lane: 0, beat: 8, beats: 16, knobs: firstKnobs(kind), ...over }
}

/** What a test sees of the piece and of what the lane did to it. */
interface Probe {
  set: VisualSet
  /** The name of every edit that was written, in order. */
  labels: string[]
  begun: number
  ended: number
  selectedId: string | null
  selected: (string | null)[]
  edits: VisualEdits
  heard: ReturnType<typeof vi.fn<(event: ReactKeyboardEvent) => void>>
}

function probeOf(list: Visual[], selectedId: string | null = null): Probe {
  const probe: Probe = {
    set: { ...emptyVisualSet(), list },
    labels: [],
    begun: 0,
    ended: 0,
    selectedId,
    selected: [],
    edits: null as unknown as VisualEdits,
    heard: vi.fn(),
  }
  return probe
}

interface HarnessProps {
  probe: Probe
  snapBeat?: (beat: number) => number
}

/** The lane on a store kept in memory, drawn again after each edit as the page draws it. */
function Harness({ probe, snapBeat = Math.round }: HarnessProps) {
  const [set, setSet] = useState(probe.set)
  const [selectedId, setSelectedId] = useState(probe.selectedId)
  const store: VisualsStore = {
    get visuals() {
      return probe.set
    },
    setVisuals(next, label) {
      probe.set = next
      probe.labels.push(label)
      setSet(next)
    },
    beginGesture: () => void probe.begun++,
    endGesture: () => void probe.ended++,
  }
  const edits = visualEdits(store)
  probe.edits = edits
  const control: VisualsControl = {
    ...edits,
    set,
    selectedId,
    select(id) {
      probe.selectedId = id
      probe.selected.push(id)
      setSelectedId(id)
    },
    tried: null,
    setTried: () => {},
    sectionShown: true,
    setSectionShown: () => {},
    full: false,
    setFull: () => {},
    screen: false,
    screenRefused: false,
    openScreen: () => true,
    closeScreen: () => {},
    drawn: true,
  }
  return (
    <div onKeyDown={probe.heard}>
      <VisualLane control={control} snapBeat={snapBeat} />
    </div>
  )
}

function lane(list: Visual[], options: { selectedId?: string | null; snapBeat?: (beat: number) => number } = {}) {
  const probe = probeOf(list, options.selectedId ?? null)
  const view = render(<Harness probe={probe} snapBeat={options.snapBeat} />)
  return { probe, view }
}

const laneOf = () => screen.getByTestId('visual-lane')
const blocks = () => screen.queryAllByTestId('visual-block')
function block(id: string): HTMLButtonElement {
  const found = blocks().find((one) => one.getAttribute('data-visual') === id)
  if (!found) throw new Error(`no block for ${id}`)
  return found as HTMLButtonElement
}
const handle = (id: string, end: 'start' | 'end') => block(id).querySelector(`[data-handle="${end}"]`) as HTMLElement
const kept = (probe: Probe, id: string) => probe.set.list.find((one) => one.id === id)

const down = (at: Element, clientX: number, clientY: number) =>
  fireEvent.pointerDown(at, { pointerId: 1, button: 0, clientX, clientY })
const move = (at: Element, clientX: number, clientY: number) => fireEvent.pointerMove(at, { pointerId: 1, clientX, clientY })
const up = (at: Element, clientX: number, clientY: number) => fireEvent.pointerUp(at, { pointerId: 1, clientX, clientY })

/** A drag event at a point, as the browser sends it: its data can be read on a drop, its types at any time. */
function dragEvent(
  type: 'dragover' | 'dragleave' | 'drop',
  at: Element,
  clientX: number,
  clientY: number,
  payload: VisualDragPayload | null,
  relatedTarget: Element | null = null,
) {
  const dataTransfer = {
    dropEffect: 'none',
    types: payload ? [VISUAL_DRAG_MIME, 'text/plain'] : ['text/plain'],
    getData: (kind: string) => (payload && kind === VISUAL_DRAG_MIME ? JSON.stringify(payload) : ''),
  }
  // jsdom has no DragEvent with a pointer: a mouse event of the same name carries one.
  const event = new MouseEvent(type, { bubbles: true, cancelable: true, clientX, clientY, relatedTarget })
  Object.defineProperty(event, 'dataTransfer', { value: dataTransfer })
  act(() => void at.dispatchEvent(event))
  return { event, dataTransfer }
}

const TRAILS: VisualDragPayload = { kind: 'trails', variation: 0, name: 'Trails' }

beforeEach(() => {
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
  // jsdom lays nothing out: the lane is given its place and its width, and has no pointer capture.
  vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockReturnValue({
    ...LANE,
    right: LANE.left + LANE.width,
    bottom: LANE.top + LANE.height,
    x: LANE.left,
    y: LANE.top,
    toJSON: () => ({}),
  })
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('the Visuals section', () => {
  it('draws the visuals that are not linked to a stroke, and leaves the linked ones to their strokes', () => {
    lane([visual('a'), visual('linked', { stroke: 'stroke-1' }), visual('b', { lane: 1, kind: 'trails' })])
    expect(blocks().map((one) => one.getAttribute('data-visual'))).toEqual(['a', 'b'])
    expect(laneOf().getAttribute('data-visuals')).toBe('2')
  })

  it('says what it is for while it is empty, in one row', () => {
    lane([visual('linked', { stroke: 'stroke-1' })])
    expect(blocks()).toEqual([])
    expect(laneOf().textContent).toBe('Drag a visual here from the Visuals tab')
    expect(laneOf().getAttribute('data-rows')).toBe('1')
    expect(laneOf().style.height).toBe('20px')
  })

  it('has one free row under the lowest one used, up to four', () => {
    const rowsFor = (lanes: number[]) => {
      // A linked visual has a row of its own nowhere: it counts for none.
      const { probe, view } = lane([
        ...lanes.map((row, index) => visual(`v${index}`, { lane: row })),
        visual('linked', { stroke: 'stroke-1', lane: 3 }),
      ])
      const rows = laneOf().getAttribute('data-rows')
      const height = laneOf().style.height
      // What stands beside the lane is told the same.
      expect(String(visualLaneRows(probe.set))).toBe(rows)
      expect(`${visualLaneRows(probe.set) * VISUAL_ROW_PX}px`).toBe(height)
      view.unmount()
      return [rows, height]
    }
    expect(rowsFor([])).toEqual(['1', '20px'])
    expect(rowsFor([0])).toEqual(['2', '40px'])
    expect(rowsFor([0, 1])).toEqual(['3', '60px'])
    expect(rowsFor([2])).toEqual(['4', '80px'])
    expect(rowsFor([0, 3])).toEqual(['4', '80px'])
  })

  it('lays a stretch out by its beats and its row, and a whole-piece visual over the whole row', () => {
    lane([visual('a', { beat: 8, beats: 16, lane: 1 }), visual('whole', { beats: null, lane: 2 })])
    const stretch = block('a')
    expect(stretch.style.left).toBe('12.5%')
    expect(stretch.style.width).toBe('25%')
    expect(stretch.style.top).toBe('20px')
    expect(stretch.style.height).toBe('20px')
    expect(stretch.querySelectorAll('[data-handle]')).toHaveLength(2)
    const whole = block('whole')
    expect(whole.style.left).toBe('0%')
    expect(whole.style.width).toBe('100%')
    expect(whole.style.top).toBe('40px')
    expect(whole.getAttribute('data-whole')).toBe('true')
    // The whole piece has no ends to drag.
    expect(whole.querySelectorAll('[data-handle]')).toHaveLength(0)
  })

  it('draws a block that runs past the end of the piece to the end, and none that starts past it', () => {
    lane([visual('over', { beat: 56, beats: 16 }), visual('past', { beat: 64, beats: 4, lane: 1 })])
    expect(blocks().map((one) => one.getAttribute('data-visual'))).toEqual(['over'])
    expect(block('over').style.left).toBe('87.5%')
    expect(block('over').style.width).toBe('12.5%')
    // The row of the one that is not drawn is still counted: it comes back when the piece is made longer.
    expect(laneOf().getAttribute('data-rows')).toBe('3')
  })

  it('follows the length of the piece: the same beats are another share of a shorter piece', () => {
    const { probe, view } = lane([visual('a', { beat: 8, beats: 16 })])
    act(() => setFieldBars(8))
    view.rerender(<Harness probe={probe} />)
    expect(block('a').style.left).toBe('25%')
    expect(block('a').style.width).toBe('50%')
  })

  it('names a block by its kind and variation, and gives a bend a dashed edge', () => {
    lane([visual('a'), visual('b', { variation: 1, lane: 1 }), visual('bend', { kind: 'trails', lane: 2 })], { selectedId: 'b' })
    expect(block('a').textContent).toBe('Dot screen')
    expect(block('b').textContent).toBe('Dot screen b')
    expect(block('bend').textContent).toBe('Trails')
    expect(block('bend').className).toContain('border-dashed')
    expect(block('a').className).not.toContain('border-dashed')
    expect(block('a').getAttribute('type')).toBe('button')
    expect(block('b').getAttribute('aria-pressed')).toBe('true')
    expect(block('b').className).toContain('bg-al-accent-soft')
    expect(block('a').getAttribute('aria-pressed')).toBe('false')
    expect(block('a').className).toContain('bg-al-raised')
  })
})

describe('picking a visual', () => {
  it('picks the block that is clicked, as no undo step and no edit', () => {
    const { probe } = lane([visual('a'), visual('b', { lane: 1 })])
    down(block('b'), x(10), y(1))
    // A hand that only trembles is still a click.
    move(block('b'), x(10) + 2, y(1) + 2)
    up(block('b'), x(10) + 2, y(1) + 2)
    expect(probe.selected).toEqual(['b'])
    expect(block('b').getAttribute('aria-pressed')).toBe('true')
    expect(probe.begun).toBe(0)
    expect(probe.ended).toBe(0)
    expect(probe.labels).toEqual([])
  })

  it('gives the pressed block the keys', () => {
    lane([visual('a')])
    down(block('a'), x(10), y(0))
    expect(document.activeElement).toBe(block('a'))
  })

  it('picks on a press that came from no pointer: Enter, Space, a screen reader', () => {
    const { probe } = lane([visual('a')])
    block('a').click()
    expect(probe.selected).toEqual(['a'])
  })

  it('picks nothing on a press that was called off, or with another button', () => {
    const { probe } = lane([visual('a')])
    down(block('a'), x(10), y(0))
    fireEvent.pointerCancel(block('a'), { pointerId: 1 })
    fireEvent.pointerDown(block('a'), { pointerId: 2, button: 2, clientX: x(10), clientY: y(0) })
    fireEvent.pointerUp(block('a'), { pointerId: 2, clientX: x(10), clientY: y(0) })
    expect(probe.selected).toEqual([])
  })

  it('lets go of the picked visual on a click on the open lane, and not on a click on a block', () => {
    const { probe } = lane([visual('a')], { selectedId: 'a' })
    fireEvent.click(block('a'), { detail: 1 })
    expect(probe.selected).toEqual([])
    fireEvent.click(laneOf(), { detail: 1 })
    expect(probe.selected).toEqual([null])
    expect(block('a').getAttribute('aria-pressed')).toBe('false')
  })
})

describe('dragging a block', () => {
  it('moves it along the grid and to the row under the pointer, as one undo step, and picks it', () => {
    const { probe } = lane([visual('a', { beat: 8, beats: 16, lane: 0 })])
    const held = block('a')
    down(held, x(10), y(0))
    move(held, x(10) + 2, y(0))
    expect(probe.begun).toBe(0)
    // 4.4 beats on and a row down: the grid takes it to beat 12.
    move(held, x(14.4), y(1))
    expect(probe.begun).toBe(1)
    expect(probe.selected).toEqual(['a'])
    expect(kept(probe, 'a')).toMatchObject({ beat: 12, lane: 1, beats: 16 })
    expect(block('a').style.left).toBe('18.75%')
    expect(block('a').style.top).toBe('20px')
    // A move that lands on the same line and row writes nothing.
    move(held, x(14.3), y(1) + 3)
    expect(probe.labels).toEqual(['Move Dot screen'])
    move(held, x(13), y(1))
    expect(kept(probe, 'a')).toMatchObject({ beat: 11, lane: 1 })
    expect(probe.ended).toBe(0)
    up(held, x(13), y(1))
    expect(probe.begun).toBe(1)
    expect(probe.ended).toBe(1)
    expect(probe.labels).toHaveLength(2)
    // The drag picked it once, and letting go picks nothing more.
    expect(probe.selected).toEqual(['a'])
  })

  it('keeps the start of a dragged block inside the piece and its row among the four', () => {
    const { probe } = lane([visual('a', { beat: 8, beats: 16, lane: 1 })])
    const held = block('a')
    down(held, x(10), y(1))
    move(held, x(-40), LANE.top - 200)
    expect(kept(probe, 'a')).toMatchObject({ beat: 0, lane: 0 })
    move(held, x(300), LANE.top + 900)
    expect(kept(probe, 'a')).toMatchObject({ beat: 63.75, lane: 3, beats: 16 })
    up(held, x(300), LANE.top + 900)
    expect(probe.ended).toBe(1)
  })

  it('ends the undo step of a drag that was called off', () => {
    const { probe } = lane([visual('a')])
    down(block('a'), x(10), y(0))
    move(block('a'), x(20), y(0))
    fireEvent.pointerCancel(block('a'), { pointerId: 1 })
    expect([probe.begun, probe.ended]).toEqual([1, 1])
    // And is over: a pointer that moves on moves nothing.
    move(block('a'), x(30), y(0))
    expect(kept(probe, 'a')?.beat).toBe(18)
  })

  it('makes a block longer or shorter by its end, no shorter than the shortest and no further than the piece', () => {
    const { probe } = lane([visual('a', { beat: 8, beats: 16 })])
    const end = handle('a', 'end')
    expect(end.getAttribute('aria-hidden')).toBe('true')
    down(end, x(24), y(0))
    move(end, x(30.2), y(0))
    expect(kept(probe, 'a')).toMatchObject({ beat: 8, beats: 22, lane: 0 })
    expect(block('a').style.width).toBe('34.375%')
    // The pointer a row lower moves nothing to another row: an end is held, not the block.
    move(end, x(30.2), y(2))
    expect(kept(probe, 'a')?.lane).toBe(0)
    move(end, x(200), y(0))
    expect(kept(probe, 'a')).toMatchObject({ beat: 8, beats: 56 })
    move(end, x(0), y(0))
    expect(kept(probe, 'a')).toMatchObject({ beat: 8, beats: 0.25 })
    up(end, x(0), y(0))
    expect([probe.begun, probe.ended]).toEqual([1, 1])
    expect(probe.selected).toEqual(['a'])
  })

  it('moves the start of a block by its other end, and the end stays where it is', () => {
    const { probe } = lane([visual('a', { beat: 8, beats: 16 })])
    const start = handle('a', 'start')
    down(start, x(8), y(0))
    move(start, x(12.4), y(0))
    expect(kept(probe, 'a')).toMatchObject({ beat: 12, beats: 12 })
    move(start, x(40), y(0))
    expect(kept(probe, 'a')).toMatchObject({ beat: 23.75, beats: 0.25 })
    move(start, x(-30), y(0))
    expect(kept(probe, 'a')).toMatchObject({ beat: 0, beats: 24 })
    up(start, x(-30), y(0))
    expect([probe.begun, probe.ended]).toEqual([1, 1])
  })

  it('moves a whole-piece visual to another row and nowhere along the piece', () => {
    const { probe } = lane([visual('whole', { beat: 0, beats: null, lane: 0 })])
    const held = block('whole')
    down(held, x(10), y(0))
    move(held, x(30), y(0))
    // Along its own row there is nowhere to go: the drag is open and nothing is written.
    expect(probe.labels).toEqual([])
    move(held, x(30), y(2))
    expect(kept(probe, 'whole')).toMatchObject({ beat: 0, beats: null, lane: 2 })
    up(held, x(30), y(2))
    expect([probe.begun, probe.ended]).toEqual([1, 1])
    expect(probe.labels).toHaveLength(1)
  })

  it('ends the undo step when the lane is taken away under a held block, as focus mode takes it', () => {
    const { probe, view } = lane([visual('a')])
    down(block('a'), x(10), y(0))
    move(block('a'), x(20), y(0))
    expect([probe.begun, probe.ended]).toEqual([1, 0])
    view.unmount()
    expect([probe.begun, probe.ended]).toEqual([1, 1])

    const pressed = lane([visual('a')])
    down(block('a'), x(10), y(0))
    pressed.view.unmount()
    expect([pressed.probe.begun, pressed.probe.ended]).toEqual([0, 0])
  })

  it('ends the undo step once when the held visual is taken away', () => {
    const { probe } = lane([visual('a'), visual('b', { lane: 1 })])
    down(block('a'), x(10), y(0))
    move(block('a'), x(20), y(0))
    act(() => probe.edits.remove('a'))
    expect([probe.begun, probe.ended]).toEqual([1, 1])
    // The button comes up over the open lane: no block is there to hear it, and nothing more ends.
    up(laneOf(), x(20), y(0))
    act(() => probe.edits.remove('b'))
    expect(probe.ended).toBe(1)
  })
})

describe('a double click on a block', () => {
  it('draws a stretch for the whole piece', () => {
    const { probe } = lane([visual('a', { beat: 8, beats: 16, lane: 1 })])
    fireEvent.doubleClick(block('a'), { clientX: x(10), clientY: y(1) })
    expect(kept(probe, 'a')).toMatchObject({ beat: 0, beats: null, lane: 1 })
    expect(block('a').style.width).toBe('100%')
  })

  it('draws a whole-piece visual for a stretch from where it was clicked, inside the piece', () => {
    const { probe } = lane([visual('whole', { beat: 0, beats: null }), visual('late', { beat: 0, beats: null, lane: 1 })])
    fireEvent.doubleClick(block('whole'), { clientX: x(20.3), clientY: y(0) })
    expect(kept(probe, 'whole')).toMatchObject({ beat: 20, beats: 16 })
    // Four beats before the end there are four beats left.
    fireEvent.doubleClick(block('late'), { clientX: x(60), clientY: y(1) })
    expect(kept(probe, 'late')).toMatchObject({ beat: 60, beats: 4 })
    expect(probe.selected).toEqual([])
  })
})

describe('the keys on a block', () => {
  function keys(list: Visual[], options: { snapBeat?: (beat: number) => number } = {}) {
    const made = lane(list, options)
    const beyond = vi.fn()
    window.addEventListener('keydown', beyond)
    const press = (id: string, key: string, more: KeyboardEventInit = {}) => {
      block(id).focus()
      // False when the key was kept from the browser.
      return fireEvent.keyDown(block(id), { key, ...more })
    }
    return { ...made, beyond, press, done: () => window.removeEventListener('keydown', beyond) }
  }

  it('removes the visual on Delete and on Backspace, and the page hears neither', () => {
    const { probe, beyond, press, done } = keys([visual('a'), visual('b', { lane: 1 })])
    expect(press('a', 'Delete')).toBe(false)
    expect(probe.set.list.map((one) => one.id)).toEqual(['b'])
    expect(press('b', 'Backspace')).toBe(false)
    expect(probe.set.list).toEqual([])
    expect(probe.heard).not.toHaveBeenCalled()
    expect(beyond).not.toHaveBeenCalled()
    done()
  })

  it('moves the block a beat with the arrows, and from row to row', () => {
    const { probe, beyond, press, done } = keys([visual('a', { beat: 1, beats: 16, lane: 0 })])
    expect(press('a', 'ArrowRight')).toBe(false)
    expect(kept(probe, 'a')?.beat).toBe(2)
    press('a', 'ArrowLeft')
    press('a', 'ArrowLeft')
    expect(kept(probe, 'a')?.beat).toBe(0)
    // At the start there is nowhere further left, and nothing is written.
    press('a', 'ArrowLeft')
    expect(probe.labels).toHaveLength(3)
    expect(press('a', 'ArrowDown')).toBe(false)
    expect(kept(probe, 'a')?.lane).toBe(1)
    press('a', 'ArrowUp')
    press('a', 'ArrowUp')
    expect(kept(probe, 'a')?.lane).toBe(0)
    expect(probe.labels).toHaveLength(5)
    for (let row = 0; row < 6; row++) press('a', 'ArrowDown')
    expect(kept(probe, 'a')?.lane).toBe(3)
    expect(kept(probe, 'a')?.beats).toBe(16)
    // Each key is an edit of its own, outside any drag.
    expect([probe.begun, probe.ended]).toEqual([0, 0])
    expect(probe.heard).not.toHaveBeenCalled()
    expect(beyond).not.toHaveBeenCalled()
    done()
  })

  it('makes the block a beat shorter or longer with Shift and an arrow, inside its limits', () => {
    const { probe, beyond, press, done } = keys([visual('a', { beat: 60, beats: 2 })])
    expect(press('a', 'ArrowRight', { shiftKey: true })).toBe(false)
    expect(kept(probe, 'a')).toMatchObject({ beat: 60, beats: 3 })
    press('a', 'ArrowRight', { shiftKey: true })
    press('a', 'ArrowRight', { shiftKey: true })
    // The piece ends at beat 64.
    expect(kept(probe, 'a')?.beats).toBe(4)
    expect(probe.labels).toHaveLength(2)
    for (let step = 0; step < 6; step++) press('a', 'ArrowLeft', { shiftKey: true })
    expect(kept(probe, 'a')).toMatchObject({ beat: 60, beats: 0.25 })
    expect(probe.heard).not.toHaveBeenCalled()
    expect(beyond).not.toHaveBeenCalled()
    done()
  })

  it('keeps the start of a block moved by the keys inside the piece', () => {
    const { probe, press, done } = keys([visual('a', { beat: 63, beats: 4 })])
    press('a', 'ArrowRight')
    expect(kept(probe, 'a')?.beat).toBe(63.75)
    press('a', 'ArrowRight')
    expect(probe.labels).toHaveLength(1)
    done()
  })

  it('steps by a beat where the grid is wider than a beat', () => {
    const bars = (beat: number) => Math.round(beat / 4) * 4
    const { probe, press, done } = keys([visual('a', { beat: 8, beats: 16 })], { snapBeat: bars })
    press('a', 'ArrowRight')
    expect(kept(probe, 'a')?.beat).toBe(9)
    press('a', 'ArrowLeft', { shiftKey: true })
    expect(kept(probe, 'a')?.beats).toBe(15)
    done()
  })

  it('keeps the sideways arrows of a whole-piece visual from the page, and moves it between rows', () => {
    const { probe, beyond, press, done } = keys([visual('whole', { beat: 0, beats: null })])
    expect(press('whole', 'ArrowRight')).toBe(false)
    expect(press('whole', 'ArrowLeft', { shiftKey: true })).toBe(false)
    expect(probe.labels).toEqual([])
    press('whole', 'ArrowDown')
    expect(kept(probe, 'whole')).toMatchObject({ lane: 1, beats: null })
    expect(beyond).not.toHaveBeenCalled()
    done()
  })

  it('leaves every other key, and a shortcut held with one of its own, to the page', () => {
    const { probe, beyond, press, done } = keys([visual('a')])
    expect(press('a', 'z', { metaKey: true })).toBe(true)
    expect(press('a', 'ArrowRight', { ctrlKey: true })).toBe(true)
    expect(press('a', 'Escape')).toBe(true)
    expect(probe.labels).toEqual([])
    expect(probe.heard).toHaveBeenCalledTimes(3)
    expect(beyond).toHaveBeenCalledTimes(3)
    done()
  })
})

describe('a visual dragged onto the section', () => {
  it('shows where it would land while it is held over the lane, and no more once it leaves', () => {
    lane([visual('a')])
    const over = dragEvent('dragover', laneOf(), x(20.4), y(1), TRAILS)
    expect(over.event.defaultPrevented).toBe(true)
    expect(over.dataTransfer.dropEffect).toBe('copy')
    const marker = screen.getByTestId('visual-drop')
    expect(marker.style.left).toBe('31.25%')
    expect(marker.style.top).toBe('20px')
    expect(marker.style.height).toBe('20px')
    // Onto a block of the lane is not out of it.
    dragEvent('dragleave', laneOf(), x(10), y(0), TRAILS, block('a'))
    expect(screen.queryByTestId('visual-drop')).not.toBeNull()
    dragEvent('dragover', block('a'), x(10), y(0), TRAILS)
    expect(screen.getByTestId('visual-drop').style.left).toBe('15.625%')
    expect(screen.getByTestId('visual-drop').style.top).toBe('0px')
    dragEvent('dragleave', laneOf(), x(10), LANE.top - 5, TRAILS, document.body)
    expect(screen.queryByTestId('visual-drop')).toBeNull()
  })

  it('adds a new one of the kind at the row and the beat it is let go at, and picks it', () => {
    const { probe } = lane([visual('a')])
    const beyond = vi.fn()
    document.addEventListener('drop', beyond)
    dragEvent('dragover', laneOf(), x(20.4), y(1), TRAILS)
    const letGo = dragEvent('drop', laneOf(), x(20.4), y(1), TRAILS)
    document.removeEventListener('drop', beyond)
    expect(letGo.event.defaultPrevented).toBe(true)
    // The lane took it: nothing around the lane lays it anywhere else.
    expect(beyond).not.toHaveBeenCalled()
    expect(probe.set.list).toHaveLength(2)
    const made = probe.set.list[1]
    expect(made).toMatchObject({ kind: 'trails', variation: 0, stroke: null, lane: 1, beat: 20, beats: 16 })
    expect(probe.selected).toEqual([made.id])
    expect(block(made.id).getAttribute('aria-pressed')).toBe('true')
    expect(probe.labels).toEqual(['Add Trails'])
    expect(screen.queryByTestId('visual-drop')).toBeNull()
    // With two rows used there is a third to drop on.
    expect(laneOf().getAttribute('data-rows')).toBe('3')
  })

  it('adds the variation that was dragged, no longer than what is left of the piece', () => {
    const { probe } = lane([])
    dragEvent('drop', laneOf(), x(60.2), y(0), { kind: 'dot-screen', variation: 1, name: 'Dot screen b' })
    expect(probe.set.list[0]).toMatchObject({ kind: 'dot-screen', variation: 1, lane: 0, beat: 60, beats: 4 })
    expect(blocks()).toHaveLength(1)
    expect(screen.queryByTestId('visual-lane-hint')).toBeNull()
  })

  it('moves one the piece already has to where it is let go: a linked one lets go of its stroke', () => {
    const { probe } = lane([visual('a', { beat: 8, beats: 8 }), visual('linked', { stroke: 'stroke-1', beat: 0, beats: null })])
    dragEvent('drop', laneOf(), x(4), y(1), { visualId: 'linked', name: 'Dot screen' })
    expect(kept(probe, 'linked')).toMatchObject({ stroke: null, lane: 1, beat: 4, beats: 16 })
    expect(probe.selected).toEqual(['linked'])
    // One drawn for a stretch already stays as long as it was.
    dragEvent('drop', laneOf(), x(30), y(2), { visualId: 'a', name: 'Dot screen' })
    expect(kept(probe, 'a')).toMatchObject({ lane: 2, beat: 30, beats: 8 })
    expect(probe.selected).toEqual(['linked', 'a'])
    expect(probe.set.list).toHaveLength(2)
    // One the piece no longer has is nothing to move.
    dragEvent('drop', laneOf(), x(30), y(0), { visualId: 'gone', name: 'Dot screen' })
    expect(probe.labels).toHaveLength(2)
    expect(probe.selected).toHaveLength(2)
  })

  it('leaves a drag that carries no visual alone: a sample on its way to the field is not the lane’s', () => {
    const { probe } = lane([visual('a')])
    const beyond = vi.fn()
    document.addEventListener('drop', beyond)
    const over = dragEvent('dragover', laneOf(), x(20), y(1), null)
    expect(over.event.defaultPrevented).toBe(false)
    expect(over.dataTransfer.dropEffect).toBe('none')
    expect(screen.queryByTestId('visual-drop')).toBeNull()
    const letGo = dragEvent('drop', laneOf(), x(20), y(1), null)
    document.removeEventListener('drop', beyond)
    expect(letGo.event.defaultPrevented).toBe(false)
    expect(beyond).toHaveBeenCalledTimes(1)
    expect(probe.labels).toEqual([])
    expect(probe.selected).toEqual([])
  })
})

describe('the Visuals section in the info view and in map mode', () => {
  const entry = (element: Element) => ({
    title: element.getAttribute('data-lm-info-title') ?? '',
    text: element.getAttribute('data-lm-info') ?? '',
  })

  it('says what the empty lane is', () => {
    const { view } = lane([])
    expect(undescribedControls(view.container)).toEqual([])
    expect(entry(laneOf()).title).toBe('Visuals')
    expect(entry(laneOf()).text).toContain('Visuals tab')
  })

  it('says what every block is and does, in a text that fits the box', () => {
    const { view } = lane(
      [visual('a'), visual('whole', { beats: null, lane: 1 }), visual('bend', { kind: 'trails', lane: 2 })],
      { selectedId: 'a' },
    )
    expect(undescribedControls(view.container)).toEqual([])
    expect(entry(block('a')).title).toBe('Dot screen')
    expect(entry(block('bend')).title).toBe('Trails')
    expect(entry(block('a')).text).toContain('whole piece')
    expect(entry(block('whole')).text).toContain('Drawn for the whole piece')
    for (const one of [laneOf(), ...blocks()]) expect(entry(one).text.length).toBeLessThanOrEqual(300)
    dragEvent('dragover', laneOf(), x(20), y(0), TRAILS)
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('offers no block to a key or a pad', () => {
    const { view } = lane([visual('a'), visual('whole', { beats: null, lane: 1 })])
    expect(laneOf().hasAttribute('data-map-skip')).toBe(true)
    expect(findMapSpots(view.container, null)).toEqual([])
  })
})
