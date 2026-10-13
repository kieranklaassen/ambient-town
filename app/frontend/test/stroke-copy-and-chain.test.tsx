// @vitest-environment jsdom
//
// Two things a stroke on the paint field does as a clip does in Ableton Live.
// Dragged with the copy key held (Option on a Mac, Ctrl elsewhere) the stroke
// stays where it stood and the drag carries a copy, which lands on the beat
// and is one undo step. Double-clicked, it asks for the effects of its sound,
// with the select tool and with the brush, which lays nothing then.
//
// And one thing it does that a clip does not: while the piece is performed a
// press on it is handed to the performance, and no tool does anything to it.
//
// A right-click on it selects it and asks the page for the stroke's menu
// (stroke-menu.test.tsx) where the pointer is; and a stroke that takes chords
// in turn says on itself which chord it is on.
//
// Then a stroke an undo takes off the field while it is held: the drag ends
// with it, since no stroke is left for the pointer to be let go of.
//
// Last, a stroke that changes while it is held (its sound is decoded, a key
// mutes it): the drag sets only the part of the stroke it has hold of, and
// what changed under it stays.
//
// The field here stands on a real arrangement, wired as the page wires it, so
// what a drag leaves on the undo history is what the page would have.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useEffect, useRef, useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { Arrangement } from '@/pages/live/arrangement'
import type { PaintTool } from '@/pages/live/paint-tools'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import Timeline, { STROKE_HOLD_MS } from '@/pages/live/timeline'
import { ROW_PX, SNAP_SEC, createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'

import { undescribedControls } from './info-coverage'

// The field is 800 px wide for a loop of 32 s (sixteen bars at 120): 25 px a
// second, and 24 rows of 20 px.
const FIELD = { width: 800, height: 24 * ROW_PX }
const PX_PER_SEC = 25
/** Where on the timeline a menu was asked for (`StrokeMenuPlace`): what Split here goes by, pinned in stroke-copy-and-chain.test.tsx. */
const SOMEWHERE = expect.objectContaining({ sec: expect.any(Number), stepSec: expect.any(Number) })
const MAC = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15'

/** The clock the field reads: a double-click is a matter of when. */
let clock = 0
/** The strokes on the field, for the rectangles jsdom does not lay out. */
let onField: readonly SampleRegion[] = []

beforeEach(() => {
  clock = 10_000
  onField = []
  vi.spyOn(performance, 'now').mockImplementation(() => clock)
  // jsdom holds no pointers: nothing is ever captured.
  Object.assign(HTMLElement.prototype, {
    setPointerCapture: () => {},
    releasePointerCapture: () => {},
    hasPointerCapture: () => false,
  })
  vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(FIELD.width)
  vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(FIELD.height)
  vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
    const stroke = onField.find((region) => region.id === this.dataset.region)
    const box =
      this.dataset.testid === 'timeline-view' || this.dataset.testid === 'timeline-surface'
        ? { left: 0, top: 0, ...FIELD }
        : stroke
          ? {
              left: stroke.startSec * PX_PER_SEC,
              top: stroke.row * ROW_PX,
              width: stroke.durationSec * PX_PER_SEC,
              height: stroke.rows * ROW_PX,
            }
          : { left: 0, top: 0, width: 0, height: 0 }
    return { ...box, right: box.left + box.width, bottom: box.top + box.height } as DOMRect
  })
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

/** A stroke from 4 s to 12 s on rows 3 and 4: 100 to 300 px along, 60 to 100 px down. */
function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4, row: 3 }),
    id: 'a',
    durationSec: 8,
    sourceDurationSec: 8,
    ...overrides,
  }
}

interface Spies {
  onOpenChain: ReturnType<typeof vi.fn>
  onSeek: ReturnType<typeof vi.fn>
  onErase: ReturnType<typeof vi.fn>
  onPerformPress: ReturnType<typeof vi.fn<(clip: SampleRegion) => void>>
  onStrokeMenu: ReturnType<typeof vi.fn<(clipId: string, at: { x: number; y: number }, on?: { sec: number; stepSec: number }) => void>>
}

/** The field on an arrangement, with the page's own wiring between them. */
function Field({
  arrangement,
  tool,
  brush,
  performed,
  menu,
  chordTags,
  spies,
}: {
  arrangement: Arrangement
  tool: PaintTool
  brush: boolean
  /** The piece is being performed: a press on a stroke is the performance's. */
  performed: boolean
  /** The page has a menu for a stroke, as the live page has: a right-click on one asks for it. */
  menu: boolean
  /** The chord each stroke that takes chords in turn is on in the playing pass, by the stroke's id. */
  chordTags?: ReadonlyMap<string, string>
  spies: Spies
}) {
  const [regions, setRegions] = useState(arrangement.strokes)
  const [selectedId, setSelectedId] = useState<string | null>(null)
  const [playhead] = useState(() => createPlayheadStore(0))
  useEffect(() => arrangement.onChange(() => setRegions(arrangement.strokes)), [arrangement])
  const lastPaint = useRef<{ clipId: string; before: readonly number[] } | null>(null)
  onField = regions
  const remove = (id: string) =>
    arrangement.commit(
      arrangement.strokes.filter((item) => item.id !== id),
      'Delete stroke',
    )
  return (
    <>
      <Timeline
        regions={regions}
        clipFades={new Map()}
        sampleInfo={new Map([[1, { peaks: null, analysis: null, durationSec: 8 }]])}
        brushColours={new Map()}
        tool={tool}
        brush={brush ? { sampleId: 1, name: 'pad', url: '/u', rows: 2 } : null}
        selectedId={selectedId}
        depth={1}
        playhead={playhead}
        startSec={0}
        zoom={1}
        onZoomChange={() => {}}
        follow={false}
        playing={false}
        onFollowHold={() => {}}
        onDropSample={() => {}}
        onSeek={spies.onSeek}
        onSelect={setSelectedId}
        onClipAdd={(clip) => {
          lastPaint.current = { clipId: clip.id, before: arrangement.undoSteps }
          arrangement.commit([...arrangement.strokes, clip], 'Paint stroke')
        }}
        onClipChange={(clip) =>
          arrangement.commit(
            arrangement.strokes.map((item) => (item.id === clip.id ? clip : item)),
            'Edit stroke',
          )
        }
        onClipRemove={remove}
        onClipCopy={(copy, of) => {
          arrangement.commit([...arrangement.strokes, copy], 'Duplicate stroke')
          arrangement.hold(of.id)
        }}
        onOpenChain={spies.onOpenChain}
        onPerformPress={performed ? spies.onPerformPress : undefined}
        onStrokeMenu={menu ? spies.onStrokeMenu : undefined}
        chordTags={chordTags}
        onPaintTakeBack={(id) => {
          if (lastPaint.current?.clipId === id) arrangement.undoSince(lastPaint.current.before)
          if (arrangement.strokes.some((item) => item.id === id)) remove(id)
        }}
        onErase={spies.onErase}
        onGestureStart={() => arrangement.beginGesture()}
        onGestureEnd={() => arrangement.endGesture()}
        onPaintStart={() => {}}
        onPaintEnd={() => {}}
      />
      <output data-testid="selected">{selectedId ?? ''}</output>
    </>
  )
}

function field({
  strokes = [stroke()],
  tool = 'select',
  brush = true,
  performed = false,
  menu = true,
  chordTags,
}: {
  strokes?: readonly SampleRegion[]
  tool?: PaintTool
  brush?: boolean
  performed?: boolean
  menu?: boolean
  chordTags?: ReadonlyMap<string, string>
} = {}) {
  const arrangement = new Arrangement()
  arrangement.commit(strokes, 'Paint')
  const spies: Spies = {
    onOpenChain: vi.fn(),
    onSeek: vi.fn(),
    onErase: vi.fn(),
    onPerformPress: vi.fn(),
    onStrokeMenu: vi.fn(),
  }
  const view = render(
    <Field
      arrangement={arrangement}
      tool={tool}
      brush={brush}
      performed={performed}
      menu={menu}
      chordTags={chordTags}
      spies={spies}
    />,
  )
  return { arrangement, spies, view }
}

const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }
/** A place on the body of the stroke at 4 s: clear of its ends, its fade handles and its level grip. */
const BODY = { clientX: 180, clientY: 85 }
const CTRL = { ctrlKey: true }
const ALT = { altKey: true }
const CMD = { metaKey: true }

function drawn(id: string): HTMLElement {
  const element = screen.getAllByTestId('timeline-clip').find((clip) => clip.dataset.region === id)
  if (!element) throw new Error(`no stroke ${id} on the field`)
  return element
}

const selected = () => screen.getByTestId('selected').textContent
const places = (arrangement: Arrangement) =>
  arrangement.strokes.map((item) => ({ id: item.id, startSec: item.startSec, row: item.row }))
/** The stroke on the field that is not `a`. */
const copyOf = (arrangement: Arrangement) => arrangement.strokes.find((item) => item.id !== 'a')!

/** A press on the body of `a`, held: 110 px along is 4.4 s, 40 px down two rows. */
function press(keys: object = {}) {
  fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...BODY, ...keys })
}
function moveBy(dx: number, dy: number, keys: object = {}) {
  fireEvent.pointerMove(drawn('a'), { ...MOUSE, clientX: BODY.clientX + dx, clientY: BODY.clientY + dy, ...keys })
}
function letGo(dx: number, dy: number, keys: object = {}) {
  fireEvent.pointerUp(drawn('a'), {
    ...MOUSE,
    buttons: 0,
    clientX: BODY.clientX + dx,
    clientY: BODY.clientY + dy,
    ...keys,
  })
}

describe('A stroke dragged with the copy key held', () => {
  it('stays where it stood while the drag carries a copy, which lands on the beat and is selected', () => {
    const { arrangement } = field({
      strokes: [stroke({ fadeOutSec: 1, gainDb: -6, reversed: true, automation: [[0.5, 0.4]] })],
    })
    press(CTRL)
    expect(selected()).toBe('a')
    moveBy(110, 40, CTRL)
    expect(arrangement.strokes).toHaveLength(2)
    const copy = copyOf(arrangement)
    // 4 s and 4.4 s on is 8.4 s: the nearest beat is 8.5 s.
    expect(SNAP_SEC).toBe(0.5)
    expect(copy).toMatchObject({ startSec: 8.5, row: 5 })
    // Everything else of it is the stroke's: its sound, so its effects, and what was set on the stroke itself.
    expect({ ...copy, id: 'a', startSec: 4, row: 3 }).toEqual(arrangement.strokes.find((item) => item.id === 'a'))
    expect(places(arrangement)).toContainEqual({ id: 'a', startSec: 4, row: 3 })
    expect(selected()).toBe(copy.id)
    // The stroke that holds the pointer and the copy under it both say what is going on.
    expect(drawn('a').style.cursor).toBe('copy')
    expect(drawn(copy.id).style.cursor).toBe('copy')

    // It follows the pointer on, the same copy.
    moveBy(210, -20, CTRL)
    expect(arrangement.strokes).toHaveLength(2)
    expect(copyOf(arrangement)).toMatchObject({ id: copy.id, startSec: 12.5, row: 2 })
    letGo(210, -20, CTRL)
    expect(places(arrangement)).toEqual([
      { id: 'a', startSec: 4, row: 3 },
      { id: copy.id, startSec: 12.5, row: 2 },
    ])
    expect(selected()).toBe(copy.id)
    expect(drawn('a').style.cursor).toBe('grab')
  })

  it('is one undo step, however far the copy was carried', () => {
    const { arrangement } = field()
    const before = arrangement.undoSteps
    press(CTRL)
    moveBy(60, 0, CTRL)
    moveBy(110, 40, CTRL)
    moveBy(210, 60, CTRL)
    letGo(210, 60, CTRL)
    expect(arrangement.strokes).toHaveLength(2)
    expect(arrangement.undoSteps).toHaveLength(before.length + 1)
    arrangement.undo()
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 4, row: 3 }])
    expect(arrangement.undoSteps).toEqual(before)
    arrangement.redo()
    expect(arrangement.strokes).toHaveLength(2)
    expect(copyOf(arrangement)).toMatchObject({ startSec: 12.5, row: 6 })
  })

  it('carries the stroke itself again once the key is let go mid-drag, and a copy again when it is pressed', () => {
    const { arrangement } = field()
    press()
    moveBy(110, 0)
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 8.5, row: 3 }])
    // The key comes down on the way: the stroke goes back, and a copy is where it had got to.
    moveBy(112, 0, CTRL)
    const copy = copyOf(arrangement)
    expect(places(arrangement)).toEqual([
      { id: 'a', startSec: 4, row: 3 },
      { id: copy.id, startSec: 8.5, row: 3 },
    ])
    expect(selected()).toBe(copy.id)
    // And is let go again: the copy is gone, and the stroke is the one carried.
    moveBy(160, 20)
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 10.5, row: 4 }])
    expect(selected()).toBe('a')
    // Pressed once more, it is the same copy that comes back.
    moveBy(160, 20, CTRL)
    expect(copyOf(arrangement).id).toBe(copy.id)
    letGo(160, 20, CTRL)
    expect(arrangement.strokes).toHaveLength(2)
  })

  it('goes by the key as it is held on letting go', () => {
    // Let go of before the button: it was a move after all.
    const moved = field()
    const before = moved.arrangement.undoSteps
    press(CTRL)
    moveBy(110, 40, CTRL)
    expect(moved.arrangement.strokes).toHaveLength(2)
    letGo(110, 40)
    expect(places(moved.arrangement)).toEqual([{ id: 'a', startSec: 8.5, row: 5 }])
    expect(selected()).toBe('a')
    expect(moved.arrangement.undoSteps).toHaveLength(before.length + 1)
    moved.view.unmount()

    // Pressed only at the end: the stroke is back where it stood, and a copy is where it was dropped.
    const copied = field()
    press()
    moveBy(110, 40)
    expect(copied.arrangement.strokes).toHaveLength(1)
    letGo(110, 40, CTRL)
    expect(copied.arrangement.strokes).toHaveLength(2)
    expect(places(copied.arrangement)).toContainEqual({ id: 'a', startSec: 4, row: 3 })
    expect(copyOf(copied.arrangement)).toMatchObject({ startSec: 8.5, row: 5 })
    expect(selected()).toBe(copyOf(copied.arrangement).id)
  })

  it('lays no copy right over the stroke: a drag that goes nowhere changes nothing', () => {
    const { arrangement } = field()
    const before = arrangement.undoSteps
    press(CTRL)
    // Less than half a beat along and half a row down: still where it stood.
    moveBy(5, 6, CTRL)
    expect(arrangement.strokes).toHaveLength(1)
    // Out, and back onto itself: the copy it had goes again.
    moveBy(110, 0, CTRL)
    expect(arrangement.strokes).toHaveLength(2)
    moveBy(3, 0, CTRL)
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 4, row: 3 }])
    letGo(3, 0, CTRL)
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 4, row: 3 }])
    expect(selected()).toBe('a')
    // What it leaves on the history is what a stroke moved out and back leaves: a step that changes nothing.
    expect(arrangement.undoSteps.length - before.length).toBe(1)
    arrangement.undo()
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 4, row: 3 }])
  })

  it('leaves the history as a plain move out and back does', () => {
    const { arrangement } = field()
    const before = arrangement.undoSteps
    press()
    moveBy(110, 0)
    moveBy(3, 0)
    letGo(3, 0)
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 4, row: 3 }])
    expect(arrangement.undoSteps.length - before.length).toBe(1)
  })

  it('takes the copy back with the drag when the system takes the pointer', () => {
    const { arrangement } = field()
    const before = arrangement.undoSteps
    press(CTRL)
    moveBy(110, 40, CTRL)
    expect(arrangement.strokes).toHaveLength(2)
    fireEvent.pointerCancel(drawn('a'), { ...MOUSE })
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 4, row: 3 }])
    expect(selected()).toBe('a')
    // One step at most, and it holds no copy.
    expect(arrangement.undoSteps.length - before.length).toBeLessThanOrEqual(1)
    arrangement.undo()
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 4, row: 3 }])
  })

  it('copies nothing from a handle: an end is trimmed as it always was', () => {
    const { arrangement } = field()
    // The strip at the stroke's start.
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, clientX: 103, clientY: 85, ...CTRL })
    fireEvent.pointerMove(drawn('a'), { ...MOUSE, clientX: 153, clientY: 85, ...CTRL })
    fireEvent.pointerUp(drawn('a'), { ...MOUSE, clientX: 153, clientY: 85, ...CTRL })
    expect(arrangement.strokes).toHaveLength(1)
    expect(arrangement.strokes[0]).toMatchObject({ id: 'a', startSec: 6, durationSec: 6 })
  })

  it('still moves a stroke off the grid with Alt off a Mac, where Alt is not the copy', () => {
    const { arrangement } = field()
    press(ALT)
    moveBy(110, 0, ALT)
    letGo(110, 0, ALT)
    expect(arrangement.strokes).toHaveLength(1)
    expect(arrangement.strokes[0].startSec).toBeCloseTo(8.4, 5)
  })

  it('carries the copy off the grid with the key that lets go of it held as well', () => {
    const { arrangement } = field()
    press({ ...CTRL, ...ALT })
    moveBy(110, 0, { ...CTRL, ...ALT })
    letGo(110, 0, { ...CTRL, ...ALT })
    expect(arrangement.strokes).toHaveLength(2)
    expect(copyOf(arrangement).startSec).toBeCloseTo(8.4, 5)
  })
})

describe('On a Mac', () => {
  beforeEach(() => {
    vi.spyOn(window.navigator, 'userAgent', 'get').mockReturnValue(MAC)
  })

  it('copies with Option, on the beat, and leaves Ctrl a plain move', () => {
    const { arrangement, view } = field()
    press(ALT)
    moveBy(110, 40, ALT)
    letGo(110, 40, ALT)
    expect(arrangement.strokes).toHaveLength(2)
    expect(places(arrangement)).toContainEqual({ id: 'a', startSec: 4, row: 3 })
    // Option no longer lets go of the grid on a move: the copy lands on the beat.
    expect(copyOf(arrangement)).toMatchObject({ startSec: 8.5, row: 5 })
    view.unmount()

    const plain = field()
    press(CTRL)
    moveBy(110, 0, CTRL)
    letGo(110, 0, CTRL)
    expect(places(plain.arrangement)).toEqual([{ id: 'a', startSec: 8.5, row: 3 }])
  })

  it('lets go of the grid with Cmd, for a move and for a copy', () => {
    const { arrangement, view } = field()
    press(CMD)
    moveBy(110, 0, CMD)
    letGo(110, 0, CMD)
    expect(arrangement.strokes).toHaveLength(1)
    expect(arrangement.strokes[0].startSec).toBeCloseTo(8.4, 5)
    view.unmount()

    const both = field()
    press({ ...ALT, ...CMD })
    moveBy(110, 0, { ...ALT, ...CMD })
    letGo(110, 0, { ...ALT, ...CMD })
    expect(both.arrangement.strokes).toHaveLength(2)
    expect(copyOf(both.arrangement).startSec).toBeCloseTo(8.4, 5)
  })

  it('still trims off the grid with Option, which copies only what is dragged by its body', () => {
    const { arrangement } = field()
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, clientX: 103, clientY: 85, ...ALT })
    fireEvent.pointerMove(drawn('a'), { ...MOUSE, clientX: 113, clientY: 85, ...ALT })
    fireEvent.pointerUp(drawn('a'), { ...MOUSE, clientX: 113, clientY: 85, ...ALT })
    expect(arrangement.strokes).toHaveLength(1)
    expect(arrangement.strokes[0].startSec).toBeCloseTo(4.4, 5)
  })
})

describe('A stroke double-clicked', () => {
  /** Two presses in the same place, and the double-click the browser makes of them. */
  function doubleClick(id: string, at: { clientX: number; clientY: number } = BODY) {
    for (let press = 0; press < 2; press += 1) {
      fireEvent.pointerDown(drawn(id), { ...MOUSE, ...at })
      fireEvent.pointerUp(drawn(id), { ...MOUSE, buttons: 0, ...at })
      clock += 120
    }
    fireEvent.doubleClick(drawn(id), at)
  }

  it('asks for the effects of its sound with the select tool, and is the stroke selected', () => {
    const other = stroke({ id: 'b', startSec: 16, row: 8 })
    const { arrangement, spies, view } = field({ strokes: [stroke(), other] })
    const before = arrangement.undoSteps
    doubleClick('b', { clientX: 480, clientY: 185 })
    expect(spies.onOpenChain).toHaveBeenCalledTimes(1)
    expect(spies.onOpenChain).toHaveBeenCalledWith('b')
    expect(selected()).toBe('b')
    // Nothing was edited, and the playhead stays where it was.
    expect(arrangement.undoSteps).toEqual(before)
    expect(spies.onSeek).not.toHaveBeenCalled()
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('does so from its ends as well, where a double-click had nothing to do', () => {
    const { spies } = field()
    doubleClick('a', { clientX: 103, clientY: 85 })
    expect(spies.onOpenChain).toHaveBeenCalledWith('a')
  })

  it('still resets a fade from its handle and the level from its grip, and opens nothing there', () => {
    const { arrangement, spies } = field({ strokes: [stroke({ fadeInSec: 2, gainDb: -6 })] })
    // The fade-in handle, 2 s in on the top edge.
    doubleClick('a', { clientX: 150, clientY: 62 })
    expect(arrangement.strokes[0].fadeInSec).toBe(0)
    expect(spies.onOpenChain).not.toHaveBeenCalled()
  })

  it('opens them with the brush too: what the first click laid goes again, and leaves no undo step', () => {
    const { arrangement, spies } = field({ tool: 'paint' })
    const before = arrangement.undoSteps
    // The first click paints over the stroke, as the brush does.
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...BODY })
    fireEvent.pointerUp(drawn('a'), { ...MOUSE, buttons: 0, ...BODY })
    expect(arrangement.strokes).toHaveLength(2)
    const laid = copyOf(arrangement)
    expect(selected()).toBe(laid.id)
    expect(spies.onOpenChain).not.toHaveBeenCalled()
    // The second, straight after and in the same place, lands on what the first laid.
    clock += 180
    fireEvent.pointerDown(drawn(laid.id), { ...MOUSE, clientX: BODY.clientX + 1, clientY: BODY.clientY })
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 4, row: 3 }])
    expect(spies.onOpenChain).toHaveBeenCalledTimes(1)
    expect(spies.onOpenChain).toHaveBeenCalledWith('a')
    expect(selected()).toBe('a')
    expect(arrangement.undoSteps).toEqual(before)
    // Letting go lays nothing either, and the browser's own double-click is not heard twice.
    fireEvent.pointerUp(drawn('a'), { ...MOUSE, buttons: 0, ...BODY })
    fireEvent.doubleClick(drawn('a'), BODY)
    expect(arrangement.strokes).toHaveLength(1)
    expect(spies.onOpenChain).toHaveBeenCalledTimes(1)
    // Nor is there anything to redo: the stroke does not come back.
    expect(arrangement.snapshot.canRedo).toBe(false)
    expect(arrangement.redo()).toBe(false)
    expect(arrangement.strokes).toHaveLength(1)
  })

  it('is two clicks of the brush when the second comes late, or somewhere else', () => {
    const late = field({ tool: 'paint' })
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...BODY })
    fireEvent.pointerUp(drawn('a'), { ...MOUSE, buttons: 0, ...BODY })
    clock += 900
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...BODY })
    fireEvent.pointerUp(drawn('a'), { ...MOUSE, buttons: 0, ...BODY })
    expect(late.arrangement.strokes).toHaveLength(3)
    expect(late.spies.onOpenChain).not.toHaveBeenCalled()
    late.view.unmount()

    const apart = field({ tool: 'paint' })
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...BODY })
    fireEvent.pointerUp(drawn('a'), { ...MOUSE, buttons: 0, ...BODY })
    clock += 150
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, clientX: BODY.clientX + 40, clientY: BODY.clientY })
    fireEvent.pointerUp(drawn('a'), { ...MOUSE, buttons: 0, clientX: BODY.clientX + 40, clientY: BODY.clientY })
    expect(apart.arrangement.strokes).toHaveLength(3)
    expect(apart.spies.onOpenChain).not.toHaveBeenCalled()
  })

  it('is no double-click on a stroke when the brush was dragged, or clicked the open field', () => {
    const dragged = field({ tool: 'paint' })
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...BODY })
    fireEvent.pointerMove(drawn('a'), { ...MOUSE, clientX: BODY.clientX + 50, clientY: BODY.clientY })
    fireEvent.pointerUp(drawn('a'), { ...MOUSE, buttons: 0, clientX: BODY.clientX + 50, clientY: BODY.clientY })
    clock += 150
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...BODY })
    fireEvent.pointerUp(drawn('a'), { ...MOUSE, buttons: 0, ...BODY })
    expect(dragged.arrangement.strokes).toHaveLength(3)
    expect(dragged.spies.onOpenChain).not.toHaveBeenCalled()
    dragged.view.unmount()

    const open = field({ tool: 'paint' })
    const surface = screen.getByTestId('timeline-surface')
    for (let click = 0; click < 2; click += 1) {
      fireEvent.pointerDown(surface, { ...MOUSE, clientX: 600, clientY: 300 })
      fireEvent.pointerUp(surface, { ...MOUSE, buttons: 0, clientX: 600, clientY: 300 })
      clock += 150
    }
    expect(open.arrangement.strokes).toHaveLength(3)
    expect(open.spies.onOpenChain).not.toHaveBeenCalled()
  })

  it('opens them with the paint tool and no brush, which lays nothing to take back', () => {
    const { arrangement, spies } = field({ tool: 'paint', brush: false })
    const before = arrangement.undoSteps
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...BODY })
    fireEvent.pointerUp(drawn('a'), { ...MOUSE, buttons: 0, ...BODY })
    clock += 150
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...BODY })
    expect(spies.onOpenChain).toHaveBeenCalledWith('a')
    expect(selected()).toBe('a')
    expect(arrangement.strokes).toHaveLength(1)
    expect(arrangement.undoSteps).toEqual(before)
  })
})

// While the piece is performed the field is played, not drawn on: the page
// hands the field `onPerformPress`, and a press on a stroke is the
// performance's (it brings the stroke's sound in or takes it out).
describe('A stroke pressed while the piece is performed', () => {
  const TOOLS: readonly PaintTool[] = ['select', 'paint', 'erase', 'automate', 'sketch']
  const TOUCH = { pointerType: 'touch', pointerId: 7, button: 0, buttons: 1 }
  /** A place on the open field, clear of the stroke: 24 s along, on row 15. */
  const OPEN = { clientX: 600, clientY: 300 }

  it('is handed over, whatever tool is in hand, and the tool does nothing to it', () => {
    for (const tool of TOOLS) {
      const { arrangement, spies, view } = field({ tool, performed: true })
      const before = arrangement.undoSteps
      // Pressed, dragged two rows down and 4.4 s along, and let go: still one press.
      press()
      moveBy(110, 40)
      letGo(110, 40)
      expect(spies.onPerformPress, tool).toHaveBeenCalledExactlyOnceWith(arrangement.strokes[0])
      // Not selected, not moved, not painted over, not rubbed out, no point set on it.
      expect(selected(), tool).toBe('')
      expect(arrangement.strokes, tool).toEqual([stroke()])
      expect(spies.onErase, tool).not.toHaveBeenCalled()
      expect(arrangement.undoSteps, tool).toEqual(before)
      expect(spies.onSeek, tool).not.toHaveBeenCalled()
      expect(undescribedControls(view.container)).toEqual([])
      view.unmount()
    }
  })

  it('is handed over from its ends and its handles too, which trim and fade nothing', () => {
    const { arrangement, spies } = field({ strokes: [stroke({ fadeInSec: 2, gainDb: -6 })], performed: true })
    const before = arrangement.undoSteps
    // Its start, and the fade-in handle 2 s in on the top edge: each dragged a good way.
    for (const at of [
      { clientX: 103, clientY: 85 },
      { clientX: 150, clientY: 62 },
    ]) {
      fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...at })
      fireEvent.pointerMove(drawn('a'), { ...MOUSE, clientX: at.clientX + 60, clientY: at.clientY })
      fireEvent.pointerUp(drawn('a'), { ...MOUSE, buttons: 0, clientX: at.clientX + 60, clientY: at.clientY })
    }
    expect(spies.onPerformPress).toHaveBeenCalledTimes(2)
    expect(arrangement.strokes).toEqual([stroke({ fadeInSec: 2, gainDb: -6 })])
    expect(arrangement.undoSteps).toEqual(before)
    expect(selected()).toBe('')
  })

  it('is handed over under a finger as under the mouse', () => {
    for (const tool of TOOLS) {
      const { arrangement, spies, view } = field({ tool, performed: true })
      fireEvent.pointerDown(drawn('a'), { ...TOUCH, ...BODY })
      fireEvent.pointerUp(drawn('a'), { ...TOUCH, buttons: 0, ...BODY })
      expect(spies.onPerformPress, tool).toHaveBeenCalledExactlyOnceWith(arrangement.strokes[0])
      expect(selected(), tool).toBe('')
      expect(arrangement.strokes, tool).toHaveLength(1)
      view.unmount()
    }
  })

  it('hands over the one that was pressed, of several, and each press of its own', () => {
    const other = stroke({ id: 'b', sampleId: 2, name: 'wind', startSec: 16, row: 8 })
    const { spies } = field({ strokes: [stroke(), other], performed: true })
    fireEvent.pointerDown(drawn('b'), { ...MOUSE, clientX: 480, clientY: 185 })
    fireEvent.pointerUp(drawn('b'), { ...MOUSE, buttons: 0, clientX: 480, clientY: 185 })
    expect(spies.onPerformPress).toHaveBeenCalledExactlyOnceWith(other)
    press()
    letGo(0, 0)
    expect(spies.onPerformPress).toHaveBeenCalledTimes(2)
    expect(spies.onPerformPress).toHaveBeenLastCalledWith(stroke())
    // The other button is no press.
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...BODY, button: 2, buttons: 2 })
    expect(spies.onPerformPress).toHaveBeenCalledTimes(2)
  })

  it('leaves the open field alone: nothing is laid, rubbed out or let go of, and the playhead stays', () => {
    for (const tool of TOOLS) {
      const { arrangement, spies, view } = field({ tool, performed: true })
      const before = arrangement.undoSteps
      const surface = screen.getByTestId('timeline-surface')
      for (const pointer of [MOUSE, TOUCH]) {
        fireEvent.pointerDown(surface, { ...pointer, ...OPEN })
        fireEvent.pointerMove(surface, { ...pointer, clientX: OPEN.clientX + 80, clientY: OPEN.clientY })
        fireEvent.pointerUp(surface, { ...pointer, buttons: 0, clientX: OPEN.clientX + 80, clientY: OPEN.clientY })
      }
      expect(spies.onPerformPress, tool).not.toHaveBeenCalled()
      expect(arrangement.strokes, tool).toEqual([stroke()])
      expect(arrangement.undoSteps, tool).toEqual(before)
      expect(spies.onErase, tool).not.toHaveBeenCalled()
      expect(spies.onSeek, tool).not.toHaveBeenCalled()
      expect(selected(), tool).toBe('')
      view.unmount()
    }
  })

  /** Two quick presses of the mouse on the stroke, and the double-click a browser makes of them. */
  function twice(at: { clientX: number; clientY: number }) {
    for (let count = 0; count < 2; count += 1) {
      fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...at })
      fireEvent.pointerUp(drawn('a'), { ...MOUSE, buttons: 0, ...at })
      clock += 120
    }
    fireEvent.doubleClick(drawn('a'), at)
  }

  // Two quick presses are two presses for the performance, and that is all:
  // the browser's double-click after them does not reach the select tool.
  it('pressed twice quickly with the select tool, is two presses and opens nothing', () => {
    const { spies } = field({ performed: true })
    twice(BODY)
    expect(spies.onPerformPress).toHaveBeenCalledTimes(2)
    expect(spies.onOpenChain).not.toHaveBeenCalled()
    expect(selected()).toBe('')
  })

  // Nor does it take a fade away: playing a piece never changes it.
  it('pressed twice quickly on a fade handle, keeps its fade', () => {
    const { arrangement, spies } = field({ strokes: [stroke({ fadeInSec: 2 })], performed: true })
    const before = arrangement.undoSteps
    twice({ clientX: 150, clientY: 62 })
    expect(spies.onPerformPress).toHaveBeenCalledTimes(2)
    expect(arrangement.strokes[0].fadeInSec).toBe(2)
    expect(arrangement.undoSteps).toEqual(before)
  })

  it('pressed twice quickly with the brush, is two presses and nothing more', () => {
    for (const brush of [true, false]) {
      const strokes = [stroke({ fadeInSec: 2 })]
      const { arrangement, spies, view } = field({ tool: 'paint', brush, strokes, performed: true })
      const before = arrangement.undoSteps
      twice(BODY)
      twice({ clientX: 150, clientY: 62 })
      expect(spies.onPerformPress).toHaveBeenCalledTimes(4)
      expect(spies.onOpenChain).not.toHaveBeenCalled()
      expect(selected()).toBe('')
      expect(arrangement.strokes).toEqual(strokes)
      expect(arrangement.undoSteps).toEqual(before)
      view.unmount()
    }
  })

  it('is the tools\' again where the piece is not performed', () => {
    // Select: the stroke is selected and carried.
    const picked = field({ tool: 'select' })
    press()
    moveBy(100, 40)
    letGo(100, 40)
    expect(selected()).toBe('a')
    expect(places(picked.arrangement)).toEqual([{ id: 'a', startSec: 8, row: 5 }])
    // And the open field lets go of it and moves the playhead.
    fireEvent.pointerDown(screen.getByTestId('timeline-surface'), { ...MOUSE, ...OPEN })
    expect(selected()).toBe('')
    expect(picked.spies.onSeek).toHaveBeenCalledTimes(1)
    expect(picked.spies.onPerformPress).not.toHaveBeenCalled()
    picked.view.unmount()

    // Paint: the brush lays a stroke over the one pressed, and one on the open field.
    const painted = field({ tool: 'paint' })
    press()
    letGo(0, 0)
    const surface = screen.getByTestId('timeline-surface')
    fireEvent.pointerDown(surface, { ...MOUSE, ...OPEN })
    fireEvent.pointerUp(surface, { ...MOUSE, buttons: 0, ...OPEN })
    expect(painted.arrangement.strokes).toHaveLength(3)
    expect(painted.spies.onPerformPress).not.toHaveBeenCalled()
    painted.view.unmount()

    // Erase: what the eraser is dragged over is rubbed out.
    const erased = field({ tool: 'erase' })
    press()
    moveBy(40, 0)
    letGo(40, 0)
    expect(erased.spies.onErase).toHaveBeenCalledTimes(1)
    expect(erased.spies.onErase.mock.calls[0][0]).toBe('a')
    expect(erased.spies.onPerformPress).not.toHaveBeenCalled()
  })
})

describe('A stroke taken off the field while it is held', () => {
  /** The button comes up over the open field, where the stroke was: no stroke is there to hear it. */
  function letGoOfNothing() {
    expect(screen.queryAllByTestId('timeline-clip')).toHaveLength(0)
    fireEvent.pointerUp(screen.getByTestId('timeline-surface'), { ...MOUSE, buttons: 0, ...BODY })
  }
  /** A paste, a nudge and the loop switched off, all from the keys: how many undo steps they left. */
  function stepsOfThreeEdits(arrangement: Arrangement): number {
    const before = arrangement.undoSteps.length
    act(() => arrangement.commit([stroke({ id: 'b', startSec: 2 })], 'Paste stroke'))
    act(() => arrangement.commit([stroke({ id: 'b', startSec: 2.5 })], 'Edit stroke'))
    act(() => arrangement.setLoopEnabled(false))
    return arrangement.undoSteps.length - before
  }

  it('ends the edit the press began: what is done after it is not all one undo step', () => {
    const { arrangement } = field()
    // The select tool takes hold of the stroke, and an undo takes back its paint with the button still down.
    press()
    act(() => void arrangement.undo())
    expect(arrangement.strokes).toHaveLength(0)
    letGoOfNothing()
    expect(stepsOfThreeEdits(arrangement)).toBe(3)
  })

  it('ends a drag that had moved it, and does not put it back on the field', () => {
    const { arrangement } = field()
    press()
    moveBy(110, 0)
    // The first undo takes back the move, and the stroke is still in hand; the second takes back its paint.
    act(() => void arrangement.undo())
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 4, row: 3 }])
    act(() => void arrangement.undo())
    expect(arrangement.strokes).toHaveLength(0)
    letGoOfNothing()
    expect(arrangement.strokes).toHaveLength(0)
    expect(stepsOfThreeEdits(arrangement)).toBe(3)
  })
})

describe('A stroke that changes while it is held', () => {
  /** The key that mutes the stroke, as the page does it: one change of the stroke as it is now. */
  function mute(arrangement: Arrangement, id: string) {
    act(() =>
      arrangement.commit(
        arrangement.strokes.map((item) => (item.id === id ? { ...item, muted: true } : item)),
        'Edit stroke',
      ),
    )
  }
  const one = (arrangement: Arrangement, id: string) => arrangement.strokes.find((item) => item.id === id)!

  it('takes the length of its sound when that is decoded under a move, and keeps it', () => {
    // Laid before its sound was decoded: 8 s long until the sound says otherwise.
    const { arrangement } = field({ strokes: [stroke({ sourceDurationSec: null })] })
    press()
    moveBy(50, 0)
    expect(one(arrangement, 'a')).toMatchObject({ startSec: 6, durationSec: 8, sourceDurationSec: null })
    act(() => arrangement.sourceLoaded(1, 12))
    expect(one(arrangement, 'a')).toMatchObject({ startSec: 6, durationSec: 12, sourceDurationSec: 12 })
    moveBy(100, 0)
    letGo(100, 0)
    // It is where the hand put it, as long as its sound, and no longer waiting for it.
    expect(one(arrangement, 'a')).toMatchObject({ startSec: 8, durationSec: 12, sourceDurationSec: 12 })
  })

  it('stays muted when it is muted under a move', () => {
    const { arrangement } = field()
    press()
    moveBy(50, 0)
    mute(arrangement, 'a')
    moveBy(100, 0)
    expect(one(arrangement, 'a')).toMatchObject({ startSec: 8, muted: true })
    letGo(100, 0)
    expect(one(arrangement, 'a')).toMatchObject({ startSec: 8, muted: true })
  })

  it('stays muted when it is muted under a trim, a fade and the level grip', () => {
    // The strip at its end, the fade handle at its start, and the grip on its level line.
    const handles = [
      { at: { clientX: 297, clientY: 85 }, to: { clientX: 247, clientY: 85 }, part: 'durationSec', left: 6 },
      { at: { clientX: 110, clientY: 63 }, to: { clientX: 150, clientY: 63 }, part: 'fadeInSec', left: 1.6 },
      { at: { clientX: 200, clientY: 75 }, to: { clientX: 200, clientY: 85 }, part: 'gainDb', left: -5 },
    ] as const
    for (const { at, to, part, left } of handles) {
      const { arrangement, view } = field()
      fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...at })
      fireEvent.pointerMove(drawn('a'), { ...MOUSE, ...at, clientX: at.clientX + 1, clientY: at.clientY + 1 })
      mute(arrangement, 'a')
      fireEvent.pointerMove(drawn('a'), { ...MOUSE, ...to })
      fireEvent.pointerUp(drawn('a'), { ...MOUSE, buttons: 0, ...to })
      // The drag went on to where the hand took it.
      expect(one(arrangement, 'a')[part]).toBeCloseTo(left, 5)
      expect(one(arrangement, 'a').muted).toBe(true)
      view.unmount()
    }
  })

  it('goes back where it stood, and stays muted, when the system takes the pointer', () => {
    const { arrangement } = field()
    press()
    moveBy(100, 40)
    mute(arrangement, 'a')
    fireEvent.pointerCancel(drawn('a'), { ...MOUSE })
    expect(one(arrangement, 'a')).toMatchObject({ startSec: 4, row: 3, muted: true })
  })

  it('stays muted, and loses only the point, when a point of its line is taken back', () => {
    const { arrangement } = field({ tool: 'automate' })
    // The automate tool adds a point where it presses the stroke, and drags it.
    fireEvent.pointerDown(drawn('a'), { ...MOUSE, ...BODY })
    fireEvent.pointerMove(drawn('a'), { ...MOUSE, clientX: BODY.clientX + 40, clientY: BODY.clientY })
    expect(one(arrangement, 'a').automation).toHaveLength(1)
    mute(arrangement, 'a')
    fireEvent.pointerCancel(drawn('a'), { ...MOUSE })
    expect(one(arrangement, 'a')).toMatchObject({ automation: [], muted: true })
  })

  it('stays muted where it stood when the drag then carries a copy, which is muted as it is', () => {
    const { arrangement } = field()
    press()
    moveBy(50, 0)
    mute(arrangement, 'a')
    moveBy(100, 0, CTRL)
    letGo(100, 0, CTRL)
    expect(arrangement.strokes).toHaveLength(2)
    expect(one(arrangement, 'a')).toMatchObject({ startSec: 4, muted: true })
    expect(copyOf(arrangement)).toMatchObject({ startSec: 8, muted: true })
  })

  it('leaves a copy muted that is muted while the drag carries it', () => {
    const { arrangement } = field()
    press(CTRL)
    moveBy(50, 0, CTRL)
    // The copy is the stroke selected from here, so it is the one the key mutes.
    const copy = copyOf(arrangement)
    expect(selected()).toBe(copy.id)
    mute(arrangement, copy.id)
    moveBy(100, 0, CTRL)
    letGo(100, 0, CTRL)
    expect(one(arrangement, copy.id)).toMatchObject({ startSec: 8, muted: true })
    expect(one(arrangement, 'a')).toMatchObject({ startSec: 4, muted: false })
  })
})

// A right-click on a stroke is the stroke's menu, whatever tool is in hand:
// the field selects the stroke and tells the page where the pointer was, and
// the page opens the menu there (stroke-menu.tsx).
describe('A stroke right-clicked', () => {
  const TOOLS: readonly PaintTool[] = ['select', 'paint', 'erase', 'automate', 'sketch']
  /** A place on the open field, clear of the stroke: 24 s along, on row 15. */
  const OPEN = { clientX: 600, clientY: 300 }

  /**
   * A right-click as a browser sends it: a pointer event of its own, which
   * says what kind of pointer asked. False when the field kept the browser's
   * own menu from opening.
   */
  function rightClick(on: Element, at: { clientX: number; clientY: number }, pointerType = 'mouse'): boolean {
    return fireEvent(
      on,
      new PointerEvent('contextmenu', { bubbles: true, cancelable: true, button: 2, pointerId: 1, pointerType, ...at }),
    )
  }

  it('is selected and asks for its menu where the pointer is, whatever tool is in hand, in place of the browser\'s menu', () => {
    for (const tool of TOOLS) {
      const { arrangement, spies, view } = field({ tool })
      const before = arrangement.undoSteps
      expect(selected(), tool).toBe('')
      expect(rightClick(drawn('a'), BODY), tool).toBe(false)
      expect(spies.onStrokeMenu, tool).toHaveBeenCalledExactlyOnceWith('a', { x: BODY.clientX, y: BODY.clientY }, SOMEWHERE)
      expect(selected(), tool).toBe('a')
      // The tool does nothing to it: not moved, not painted over, not rubbed out, and no step for undo.
      expect(arrangement.strokes, tool).toEqual([stroke()])
      expect(arrangement.undoSteps, tool).toEqual(before)
      expect(spies.onErase, tool).not.toHaveBeenCalled()
      expect(spies.onSeek, tool).not.toHaveBeenCalled()
      expect(spies.onOpenChain, tool).not.toHaveBeenCalled()
      expect(undescribedControls(view.container)).toEqual([])
      view.unmount()
    }
  })

  it('asks for the menu of the one under the pointer, of several, and selects it in place of the one that was', () => {
    const { spies } = field({ strokes: [stroke(), stroke({ id: 'b', startSec: 16, row: 10 })] })
    press()
    letGo(0, 0)
    expect(selected()).toBe('a')
    // `b` runs from 400 px to 600 px along, 200 px to 240 px down.
    expect(rightClick(drawn('b'), { clientX: 480, clientY: 225 })).toBe(false)
    expect(spies.onStrokeMenu).toHaveBeenCalledExactlyOnceWith('b', { x: 480, y: 225 }, SOMEWHERE)
    expect(selected()).toBe('b')
    // Asked again somewhere else on it, it is asked for there.
    rightClick(drawn('b'), { clientX: 520, clientY: 210 })
    expect(spies.onStrokeMenu).toHaveBeenLastCalledWith('b', { x: 520, y: 210 }, SOMEWHERE)
    expect(spies.onStrokeMenu).toHaveBeenCalledTimes(2)
  })

  // What Split here goes by (`stroke-split.ts`): the second under the pointer, and the step a cut lands on.
  it('says where on the timeline it was asked for, and the step of the grid, which Alt or Cmd lets go of as for a drag', () => {
    const { spies } = field({ strokes: [stroke(), stroke({ id: 'b', startSec: 16, row: 10 })] })
    // 480 px along is 19.2 s, at 25 px a second.
    const at = { clientX: 480, clientY: 225 }
    rightClick(drawn('b'), at)
    expect(spies.onStrokeMenu).toHaveBeenLastCalledWith('b', { x: 480, y: 225 }, { sec: expect.closeTo(19.2, 9), stepSec: SNAP_SEC })
    for (const free of [{ altKey: true }, { metaKey: true }]) {
      const held = { ...at, ...free }
      rightClick(drawn('b'), held)
      expect(spies.onStrokeMenu, Object.keys(free)[0]).toHaveBeenLastCalledWith('b', { x: 480, y: 225 }, { sec: expect.closeTo(19.2, 9), stepSec: 0 })
    }
  })

  it('is the stroke\'s from whatever is drawn on it: its name, its wave', () => {
    const { spies } = field()
    const inside = drawn('a').querySelector('.lm-stroke__name')
    expect(inside).not.toBeNull()
    expect(rightClick(inside!, BODY)).toBe(false)
    expect(spies.onStrokeMenu).toHaveBeenCalledExactlyOnceWith('a', { x: BODY.clientX, y: BODY.clientY }, SOMEWHERE)
    expect(selected()).toBe('a')
  })

  it('opens in a browser whose right-click says nothing of the pointer that asked', () => {
    const { spies } = field()
    // A plain mouse event, as some browsers still send.
    expect(fireEvent.contextMenu(drawn('a'), BODY)).toBe(false)
    expect(spies.onStrokeMenu).toHaveBeenCalledExactlyOnceWith('a', { x: BODY.clientX, y: BODY.clientY }, SOMEWHERE)
    expect(selected()).toBe('a')
  })

  it('opens under a pen as under the mouse', () => {
    const { spies } = field()
    expect(rightClick(drawn('a'), BODY, 'pen')).toBe(false)
    expect(spies.onStrokeMenu).toHaveBeenCalledExactlyOnceWith('a', { x: BODY.clientX, y: BODY.clientY }, SOMEWHERE)
  })

  it('opens under a Ctrl-click on a Mac, which is the right-click there, and leaves the stroke where it stood', () => {
    vi.spyOn(window.navigator, 'userAgent', 'get').mockReturnValue(MAC)
    const { arrangement, spies } = field()
    const before = arrangement.undoSteps
    // The main button with Ctrl held: the press takes hold of the stroke, and the menu is asked for before it is let go.
    press(CTRL)
    expect(
      fireEvent(
        drawn('a'),
        new PointerEvent('contextmenu', { bubbles: true, cancelable: true, button: 0, pointerId: 1, pointerType: 'mouse', ctrlKey: true, ...BODY }),
      ),
    ).toBe(false)
    letGo(0, 0, CTRL)
    expect(spies.onStrokeMenu).toHaveBeenCalledExactlyOnceWith('a', { x: BODY.clientX, y: BODY.clientY }, SOMEWHERE)
    expect(selected()).toBe('a')
    expect(arrangement.strokes).toEqual([stroke()])
    expect(arrangement.undoSteps).toEqual(before)
  })

  it('is the browser\'s on the open field: nothing is asked for, and the stroke that was selected stays', () => {
    for (const tool of TOOLS) {
      const { arrangement, spies, view } = field({ tool })
      rightClick(drawn('a'), BODY)
      expect(selected(), tool).toBe('a')
      const before = arrangement.undoSteps
      // True: the right-click is left to the browser.
      expect(rightClick(screen.getByTestId('timeline-surface'), OPEN), tool).toBe(true)
      expect(spies.onStrokeMenu, tool).toHaveBeenCalledTimes(1)
      expect(selected(), tool).toBe('a')
      expect(arrangement.strokes, tool).toEqual([stroke()])
      expect(arrangement.undoSteps, tool).toEqual(before)
      expect(spies.onSeek, tool).not.toHaveBeenCalled()
      view.unmount()
    }
  })

  it('is the browser\'s while the piece is performed: the field is played then, and no stroke is selected', () => {
    for (const tool of TOOLS) {
      const { arrangement, spies, view } = field({ tool, performed: true })
      expect(rightClick(drawn('a'), BODY), tool).toBe(true)
      expect(spies.onStrokeMenu, tool).not.toHaveBeenCalled()
      expect(selected(), tool).toBe('')
      // It is no press of the performance either.
      expect(spies.onPerformPress, tool).not.toHaveBeenCalled()
      expect(arrangement.strokes, tool).toEqual([stroke()])
      view.unmount()
    }
  })

  it('is the browser\'s under a finger that has not taken hold of the stroke: its long press is asked for by resting', () => {
    const { arrangement, spies } = field()
    expect(rightClick(drawn('a'), BODY, 'touch')).toBe(true)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
    expect(selected()).toBe('')
    expect(arrangement.strokes).toEqual([stroke()])
    // The same place under the mouse is the menu.
    expect(rightClick(drawn('a'), BODY)).toBe(false)
    expect(spies.onStrokeMenu).toHaveBeenCalledTimes(1)
  })

  it('is the browser\'s where the page has no menu for a stroke, and selects nothing', () => {
    const { spies } = field({ menu: false })
    expect(rightClick(drawn('a'), BODY)).toBe(true)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
    expect(selected()).toBe('')
  })
})

// A touch screen has no right-click: a finger that rests on a stroke it has
// taken hold of, half a second without straying, asks for the stroke's menu.
// The press is then no drag: the stroke is as it stood and stays selected.
describe('A finger that rests on a stroke', () => {
  const TOUCH = { pointerType: 'touch', pointerId: 7, button: 0, buttons: 1 }
  const TOOLS: readonly PaintTool[] = ['paint', 'erase', 'automate', 'sketch']

  beforeEach(() => {
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
  })
  afterEach(() => {
    vi.useRealTimers()
  })

  const land = (at: { clientX: number; clientY: number } = BODY, id = 'a') =>
    fireEvent.pointerDown(drawn(id), { ...TOUCH, ...at })
  const slide = (dx: number, dy: number) =>
    fireEvent.pointerMove(drawn('a'), { ...TOUCH, clientX: BODY.clientX + dx, clientY: BODY.clientY + dy })
  const lift = (dx = 0, dy = 0) =>
    fireEvent.pointerUp(drawn('a'), { ...TOUCH, buttons: 0, clientX: BODY.clientX + dx, clientY: BODY.clientY + dy })
  const wait = (ms: number) => act(() => void vi.advanceTimersByTime(ms))
  /** The browser's own word of a long press, as some send it. False when the field took it for the menu. */
  const longPress = () =>
    fireEvent(
      drawn('a'),
      new PointerEvent('contextmenu', { bubbles: true, cancelable: true, pointerId: 7, pointerType: 'touch', ...BODY }),
    )

  it('asks for the stroke\'s menu where it landed, once it has rested the whole time, and not a moment sooner', () => {
    const { arrangement, spies } = field()
    const before = arrangement.undoSteps
    land()
    expect(selected()).toBe('a')
    wait(STROKE_HOLD_MS - 1)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
    wait(1)
    expect(spies.onStrokeMenu).toHaveBeenCalledExactlyOnceWith('a', { x: BODY.clientX, y: BODY.clientY }, SOMEWHERE)
    // Selected, as a right-click selects; as it stood, and nothing for undo.
    expect(selected()).toBe('a')
    expect(arrangement.strokes).toEqual([stroke()])
    expect(arrangement.undoSteps).toEqual(before)
    // It asks once, however long the finger stays.
    wait(5000)
    lift()
    expect(spies.onStrokeMenu).toHaveBeenCalledTimes(1)
    expect(spies.onSeek).not.toHaveBeenCalled()
    expect(spies.onOpenChain).not.toHaveBeenCalled()
  })

  it('lets go of the stroke: the finger that slides on with the menu open moves nothing', () => {
    const { arrangement, spies } = field()
    const before = arrangement.undoSteps
    land()
    wait(STROKE_HOLD_MS)
    expect(spies.onStrokeMenu).toHaveBeenCalledTimes(1)
    slide(110, 40)
    lift(110, 40)
    expect(arrangement.strokes).toEqual([stroke()])
    expect(arrangement.undoSteps).toEqual(before)
    expect(selected()).toBe('a')
  })

  it('may wander as far as a tap does, and the stroke stays where it is under it: no step for undo', () => {
    const { arrangement, spies } = field()
    const before = arrangement.undoSteps
    land()
    // 8 px along and 6 down: 10 px from where it landed, and 8 px is more than half a step of the grid.
    slide(8, 6)
    expect(arrangement.strokes).toEqual([stroke()])
    slide(-8, -6)
    wait(STROKE_HOLD_MS)
    expect(spies.onStrokeMenu).toHaveBeenCalledExactlyOnceWith('a', { x: BODY.clientX, y: BODY.clientY }, SOMEWHERE)
    expect(arrangement.strokes).toEqual([stroke()])
    expect(arrangement.undoSteps).toEqual(before)
  })

  it('leaves a tap that wobbles a tap: the stroke is selected, not nudged', () => {
    const { arrangement } = field()
    const before = arrangement.undoSteps
    land()
    slide(8, 0)
    lift(8, 0)
    expect(selected()).toBe('a')
    expect(arrangement.strokes).toEqual([stroke()])
    expect(arrangement.undoSteps).toEqual(before)
  })

  it('still nudges under a mouse, which has no long press to wait for', () => {
    const { arrangement } = field()
    press()
    moveBy(8, 0)
    letGo(8, 0)
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 4.5, row: 3 }])
  })

  it('is a drag once it strays further, however long it then rests: the stroke moves and no menu is asked for', () => {
    const { arrangement, spies } = field()
    land()
    slide(9, 6)
    wait(STROKE_HOLD_MS * 4)
    // Back where it landed is still a drag.
    slide(0, 0)
    wait(STROKE_HOLD_MS * 4)
    slide(110, 40)
    wait(STROKE_HOLD_MS * 4)
    lift(110, 40)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 8.5, row: 5 }])
    expect(arrangement.undoSteps).toHaveLength(2)
  })

  it('is a tap when it lifts sooner: the stroke is selected and nothing is asked for afterwards', () => {
    const { arrangement, spies } = field()
    land()
    wait(STROKE_HOLD_MS - 1)
    lift()
    wait(STROKE_HOLD_MS * 4)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
    expect(selected()).toBe('a')
    expect(arrangement.strokes).toEqual([stroke()])
  })

  it('times each press by itself: a tap and then a rest is one long press, from the second landing', () => {
    const { spies } = field()
    land()
    wait(300)
    lift()
    land({ clientX: 200, clientY: 90 })
    wait(300)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
    wait(200)
    expect(spies.onStrokeMenu).toHaveBeenCalledExactlyOnceWith('a', { x: 200, y: 90 }, SOMEWHERE)
  })

  it('says where on the timeline the finger rests, with the grid as it stands: a finger holds no key', () => {
    const { spies } = field()
    // 200 px along is 8 s.
    land({ clientX: 200, clientY: 90 })
    wait(STROKE_HOLD_MS)
    expect(spies.onStrokeMenu).toHaveBeenCalledExactlyOnceWith('a', { x: 200, y: 90 }, { sec: expect.closeTo(8, 9), stepSec: SNAP_SEC })
  })

  // A selected stroke shows its handles, and under a finger they reach far: on a phone they leave a short stroke
  // almost nothing else to rest on. So a rest asks from a handle too.
  // Each with where a drag from it goes and what that leaves: the end 2 s sooner, the start 2 s later with the
  // end where it was, a fade in, a lower level; and the stroke where it stood in every case.
  const HANDLES = [
    { part: 'its end', at: { clientX: 297, clientY: 85 }, to: { clientX: 247, clientY: 85 }, leaves: { startSec: 4, durationSec: 6 } },
    { part: 'its start', at: { clientX: 103, clientY: 85 }, to: { clientX: 153, clientY: 85 }, leaves: { startSec: 6, durationSec: 6 } },
    { part: 'its fade handle', at: { clientX: 110, clientY: 63 }, to: { clientX: 150, clientY: 63 }, leaves: { startSec: 4, durationSec: 8, fadeInSec: 1.6 } },
    { part: 'its level grip', at: { clientX: 200, clientY: 75 }, to: { clientX: 200, clientY: 95 }, leaves: { startSec: 4, durationSec: 8, fadeInSec: 0 } },
  ] as const

  it('asks from a handle of the selected stroke as from its body: a second rest on the same stroke opens the menu again', () => {
    for (const { part, at } of HANDLES) {
      const { arrangement, spies, view } = field()
      const before = arrangement.undoSteps
      // The first rest selects it and asks; the finger lifts.
      land()
      wait(STROKE_HOLD_MS)
      lift()
      expect(spies.onStrokeMenu, part).toHaveBeenCalledTimes(1)
      // The second lands on a handle, wobbles a little, and rests.
      fireEvent.pointerDown(drawn('a'), { ...TOUCH, ...at })
      fireEvent.pointerMove(drawn('a'), { ...TOUCH, clientX: at.clientX + 5, clientY: at.clientY + 4 })
      wait(STROKE_HOLD_MS - 1)
      expect(spies.onStrokeMenu, part).toHaveBeenCalledTimes(1)
      wait(1)
      expect(spies.onStrokeMenu, part).toHaveBeenLastCalledWith('a', { x: at.clientX, y: at.clientY }, SOMEWHERE)
      expect(spies.onStrokeMenu, part).toHaveBeenCalledTimes(2)
      // Nothing was trimmed or faded, and nothing is there for undo; sliding on with the menu open does nothing.
      fireEvent.pointerMove(drawn('a'), { ...TOUCH, clientX: at.clientX - 60, clientY: at.clientY })
      fireEvent.pointerUp(drawn('a'), { ...TOUCH, buttons: 0, clientX: at.clientX - 60, clientY: at.clientY })
      expect(arrangement.strokes, part).toEqual([stroke()])
      expect(arrangement.undoSteps, part).toEqual(before)
      view.unmount()
    }
  })

  it('has hold of that handle all the same: dragged past a tap\'s reach, the finger trims, fades or levels', () => {
    for (const { part, at, to, leaves } of HANDLES) {
      const { arrangement, spies, view } = field()
      land()
      lift()
      fireEvent.pointerDown(drawn('a'), { ...TOUCH, ...at })
      fireEvent.pointerMove(drawn('a'), { ...TOUCH, ...to })
      wait(STROKE_HOLD_MS * 4)
      fireEvent.pointerUp(drawn('a'), { ...TOUCH, buttons: 0, ...to })
      const now = arrangement.strokes[0]
      expect(now, part).toMatchObject({ ...leaves, row: 3 })
      expect(now, part).not.toEqual(stroke())
      expect(spies.onStrokeMenu, part).not.toHaveBeenCalled()
      view.unmount()
    }
  })

  it('still trims from the end of the selected stroke once the finger has strayed past a tap, measured from where it landed', () => {
    const { arrangement, spies } = field()
    land()
    lift()
    fireEvent.pointerDown(drawn('a'), { ...TOUCH, clientX: 297, clientY: 85 })
    // Inside the slop nothing is trimmed yet.
    fireEvent.pointerMove(drawn('a'), { ...TOUCH, clientX: 290, clientY: 85 })
    expect(arrangement.strokes[0].durationSec).toBe(8)
    // Past it the end follows the finger, from where the finger landed; resting there afterwards asks for nothing.
    fireEvent.pointerMove(drawn('a'), { ...TOUCH, clientX: 247, clientY: 85 })
    wait(STROKE_HOLD_MS * 4)
    fireEvent.pointerUp(drawn('a'), { ...TOUCH, buttons: 0, clientX: 247, clientY: 85 })
    expect(arrangement.strokes[0].durationSec).toBe(6)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
  })

  it('trims nothing under a tap that wobbles on the end of the selected stroke', () => {
    const { arrangement, spies } = field()
    const before = arrangement.undoSteps
    land()
    lift()
    fireEvent.pointerDown(drawn('a'), { ...TOUCH, clientX: 297, clientY: 85 })
    fireEvent.pointerMove(drawn('a'), { ...TOUCH, clientX: 288, clientY: 88 })
    fireEvent.pointerUp(drawn('a'), { ...TOUCH, buttons: 0, clientX: 288, clientY: 88 })
    wait(STROKE_HOLD_MS * 4)
    expect(arrangement.strokes).toEqual([stroke()])
    expect(arrangement.undoSteps).toEqual(before)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
  })

  it('asks from the body of the selected stroke as from one that was not', () => {
    const { spies } = field()
    land()
    lift()
    land()
    wait(STROKE_HOLD_MS)
    expect(spies.onStrokeMenu).toHaveBeenCalledExactlyOnceWith('a', { x: BODY.clientX, y: BODY.clientY }, SOMEWHERE)
  })

  it('is the tool\'s with any tool but Select in hand: a finger there paints, rubs out or draws, and asks for no menu', () => {
    for (const tool of TOOLS) {
      const { spies, view } = field({ tool })
      land()
      wait(STROKE_HOLD_MS * 4)
      lift()
      expect(spies.onStrokeMenu, tool).not.toHaveBeenCalled()
      view.unmount()
    }
  })

  it('asks nothing while the piece is performed: the press is the performance\'s', () => {
    const { spies } = field({ performed: true })
    land()
    wait(STROKE_HOLD_MS * 4)
    lift()
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
    expect(spies.onPerformPress).toHaveBeenCalledTimes(1)
  })

  it('is only a hold where the page has no menu for a stroke: the drag goes on after it', () => {
    const { arrangement } = field({ menu: false })
    land()
    wait(STROKE_HOLD_MS * 4)
    slide(110, 40)
    lift(110, 40)
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 8.5, row: 5 }])
  })

  it('asks nothing under a mouse or a pen that rests on a stroke: they have a right-click', () => {
    for (const pointerType of ['mouse', 'pen']) {
      const { spies, view } = field()
      fireEvent.pointerDown(drawn('a'), { ...TOUCH, pointerType, ...BODY })
      wait(STROKE_HOLD_MS * 4)
      expect(spies.onStrokeMenu, pointerType).not.toHaveBeenCalled()
      view.unmount()
    }
  })

  it('takes the browser\'s own word of the long press for it, where one is sent sooner, and asks once', () => {
    const { arrangement, spies } = field()
    const before = arrangement.undoSteps
    land()
    wait(400)
    // False: the browser's own long press is kept off the stroke.
    expect(longPress()).toBe(false)
    expect(spies.onStrokeMenu).toHaveBeenCalledExactlyOnceWith('a', { x: BODY.clientX, y: BODY.clientY }, SOMEWHERE)
    expect(selected()).toBe('a')
    wait(STROKE_HOLD_MS * 4)
    lift()
    expect(spies.onStrokeMenu).toHaveBeenCalledTimes(1)
    expect(arrangement.strokes).toEqual([stroke()])
    expect(arrangement.undoSteps).toEqual(before)
  })

  it('leaves the browser\'s word alone once the finger drags: the stroke is still in hand and moves', () => {
    const { arrangement, spies } = field()
    land()
    slide(60, 0)
    // True: left to the browser.
    expect(longPress()).toBe(true)
    slide(110, 40)
    lift(110, 40)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
    expect(places(arrangement)).toEqual([{ id: 'a', startSec: 8.5, row: 5 }])
  })

  it('asks nothing when the press is taken back by a second finger that lands with it: the two hold the view', () => {
    const { spies } = field()
    land()
    expect(selected()).toBe('a')
    wait(100)
    fireEvent.pointerDown(screen.getByTestId('timeline-surface'), { ...TOUCH, pointerId: 8, clientX: 600, clientY: 300 })
    // The press is taken back, and the selection with it.
    expect(selected()).toBe('')
    wait(STROKE_HOLD_MS * 4)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
  })

  it('asks nothing for a stroke an undo took off the field under the finger', () => {
    const { arrangement, spies } = field()
    land()
    wait(100)
    act(() => arrangement.undo())
    expect(arrangement.strokes).toEqual([])
    wait(STROKE_HOLD_MS * 4)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
  })

  it('asks nothing once the field is gone', () => {
    const { spies, view } = field()
    land()
    view.unmount()
    wait(STROKE_HOLD_MS * 4)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
  })

  it('asks nothing when the system takes the finger back', () => {
    const { spies } = field()
    land()
    wait(100)
    fireEvent.pointerCancel(drawn('a'), { ...TOUCH, buttons: 0, ...BODY })
    wait(STROKE_HOLD_MS * 4)
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
    expect(selected()).toBe('')
  })
})

// The page says which chord each stroke with chords is on in the pass that
// plays (`chordTags`): the stroke shows it beside its name.
describe('A stroke that takes chords in turn', () => {
  const TWO = [stroke(), stroke({ id: 'b', startSec: 16, row: 10 })]
  const metas = (id: string) => [...drawn(id).querySelectorAll('.lm-stroke__meta')].map((each) => each.textContent)

  it('says the chord it is on, on itself and in its title, and a stroke with none says nothing', () => {
    const { view } = field({ strokes: TWO, chordTags: new Map([['a', 'F 2/4']]) })
    expect(drawn('a').dataset.chord).toBe('F 2/4')
    expect(metas('a')).toContain('F 2/4')
    expect(drawn('a').title).toMatch(/ · on F 2\/4$/)
    expect(drawn('b').hasAttribute('data-chord')).toBe(false)
    expect(metas('b')).not.toContain('F 2/4')
    expect(drawn('b').title).not.toContain(' on ')
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('says nothing of chords where the page hands the field none, or none for that stroke', () => {
    field({ strokes: TWO })
    expect(drawn('a').hasAttribute('data-chord')).toBe(false)
    expect(drawn('a').title).not.toContain(' on ')
    cleanup()
    field({ strokes: TWO, chordTags: new Map([['gone', 'G']]) })
    expect(drawn('a').hasAttribute('data-chord')).toBe(false)
    expect(drawn('b').hasAttribute('data-chord')).toBe(false)
  })

  it('says each stroke\'s own chord, and still opens its menu under a right-click', () => {
    // One on the first of two chords, and one held on a chord, which has no turn to say.
    const { spies } = field({ strokes: TWO, chordTags: new Map([['a', 'Dm 1/2'], ['b', 'G']]) })
    expect(drawn('a').dataset.chord).toBe('Dm 1/2')
    expect(metas('a')).toContain('Dm 1/2')
    expect(drawn('b').dataset.chord).toBe('G')
    expect(metas('b')).toContain('G')
    expect(drawn('b').title).toMatch(/ · on G$/)
    fireEvent.contextMenu(drawn('b'), { clientX: 480, clientY: 225 })
    expect(spies.onStrokeMenu).toHaveBeenCalledExactlyOnceWith('b', { x: 480, y: 225 }, SOMEWHERE)
  })
})
