// @vitest-environment jsdom
//
// Several strokes selected on the paint field, as several clips are in
// Ableton Live: Shift and a press on a stroke with the select tool puts it in
// the selection or takes it out, and takes hold of nothing. A press without
// Shift is about the one stroke again. A right-click on one of the strokes
// selected keeps them all, since the menu it asks for is then about them all
// (stroke-menu-merge.test.tsx); on a stroke outside them it selects that one.
//
// The field here holds the selection as the page does (`stroke-selection.ts`).
// What one stroke does under a press is in stroke-copy-and-chain.test.tsx.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useEffect, useMemo, useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { Arrangement } from '@/pages/live/arrangement'
import type { PaintTool } from '@/pages/live/paint-tools'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import { NO_SELECTION, selectOnly, selectedIds, toggleSelected } from '@/pages/live/stroke-selection'
import Timeline from '@/pages/live/timeline'
import { ROW_PX, createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'

// The field is 800 px wide for a loop of 32 s (sixteen bars at 120): 25 px a
// second, and 24 rows of 20 px.
const FIELD = { width: 800, height: 24 * ROW_PX }
const PX_PER_SEC = 25
/** Where on the timeline a menu was asked for (`StrokeMenuPlace`): what Split here goes by, pinned in stroke-copy-and-chain.test.tsx. */
const SOMEWHERE = expect.objectContaining({ sec: expect.any(Number), stepSec: expect.any(Number) })

/** The strokes on the field, for the rectangles jsdom does not lay out. */
let onField: readonly SampleRegion[] = []

beforeEach(() => {
  onField = []
  vi.spyOn(performance, 'now').mockImplementation(() => 10_000)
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

/** A stroke of 4 s on two rows. */
function stroke(id: string, startSec: number, row: number): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec, row }),
    id,
    durationSec: 4,
    sourceDurationSec: 8,
  }
}

/** Three strokes clear of each other: `a` at 2 s on row 2, `b` at 10 s on row 6, `c` at 20 s on row 10. */
const THREE = [stroke('a', 2, 2), stroke('b', 10, 6), stroke('c', 20, 10)]

interface Spies {
  onSeek: ReturnType<typeof vi.fn>
  onOpenChain: ReturnType<typeof vi.fn>
  onStrokeMenu: ReturnType<typeof vi.fn<(clipId: string, at: { x: number; y: number }, on?: { sec: number; stepSec: number }) => void>>
}

/** The field on an arrangement, holding the strokes selected as the page holds them. */
function Field({
  arrangement,
  tool,
  several,
  spies,
}: {
  arrangement: Arrangement
  tool: PaintTool
  /** The page takes several strokes: left out, the field is told of no way to add to a selection. */
  several: boolean
  spies: Spies
}) {
  const [regions, setRegions] = useState(arrangement.strokes)
  const [selection, setSelection] = useState(NO_SELECTION)
  const [playhead] = useState(() => createPlayheadStore(0))
  useEffect(() => arrangement.onChange(() => setRegions(arrangement.strokes)), [arrangement])
  const also = useMemo(() => new Set(selection.also), [selection])
  onField = regions
  return (
    <>
      <Timeline
        regions={regions}
        clipFades={new Map()}
        sampleInfo={new Map([[1, { peaks: null, analysis: null, durationSec: 8 }]])}
        brushColours={new Map()}
        tool={tool}
        brush={{ sampleId: 1, name: 'pad', url: '/u', rows: 2 }}
        selectedId={selection.id}
        alsoSelected={also}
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
        onSelect={(id) => setSelection(selectOnly(id))}
        onSelectToggle={several ? (id) => setSelection((now) => toggleSelected(now, id)) : undefined}
        onClipAdd={(clip) => arrangement.commit([...arrangement.strokes, clip], 'Paint stroke')}
        onClipChange={(clip) =>
          arrangement.commit(
            arrangement.strokes.map((item) => (item.id === clip.id ? clip : item)),
            'Edit stroke',
          )
        }
        onClipRemove={() => {}}
        onClipCopy={() => {}}
        onOpenChain={spies.onOpenChain}
        onStrokeMenu={spies.onStrokeMenu}
        onPaintTakeBack={() => {}}
        onErase={() => {}}
        onGestureStart={() => arrangement.beginGesture()}
        onGestureEnd={() => arrangement.endGesture()}
        onPaintStart={() => {}}
        onPaintEnd={() => {}}
      />
      <output data-testid="picked">{selectedIds(selection).join(' ')}</output>
    </>
  )
}

function field({ tool = 'select', several = true }: { tool?: PaintTool; several?: boolean } = {}) {
  const arrangement = new Arrangement()
  arrangement.commit(THREE, 'Paint')
  const spies: Spies = { onSeek: vi.fn(), onOpenChain: vi.fn(), onStrokeMenu: vi.fn() }
  render(<Field arrangement={arrangement} tool={tool} several={several} spies={spies} />)
  return { arrangement, spies }
}

const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }
const SHIFT = { shiftKey: true }
/** A place on the open field, clear of every stroke: 28 s along, on row 18. */
const OPEN = { clientX: 700, clientY: 370 }

function drawn(id: string): HTMLElement {
  const element = screen.getAllByTestId('timeline-clip').find((clip) => clip.dataset.region === id)
  if (!element) throw new Error(`no stroke ${id} on the field`)
  return element
}

/** The middle of a stroke's body: clear of its ends, its fade handles and its level grip. */
function bodyOf(id: string) {
  const of = THREE.find((item) => item.id === id)!
  return { clientX: (of.startSec + of.durationSec / 2) * PX_PER_SEC, clientY: of.row * ROW_PX + 25 }
}

/** A press on the body of a stroke, let go where it came down. False when the press was kept from the browser. */
function click(id: string, keys: object = {}): boolean {
  const kept = fireEvent.pointerDown(drawn(id), { ...MOUSE, ...bodyOf(id), ...keys })
  fireEvent.pointerUp(drawn(id), { ...MOUSE, buttons: 0, ...bodyOf(id), ...keys })
  return kept
}

function rightClick(id: string): boolean {
  return fireEvent(
    drawn(id),
    new PointerEvent('contextmenu', { bubbles: true, cancelable: true, button: 2, pointerId: 1, pointerType: 'mouse', ...bodyOf(id) }),
  )
}

/** The strokes selected, in the order they were picked. */
const picked = () => screen.getByTestId('picked').textContent
/** The strokes the field draws as selected, in the order they lie on it. */
const lit = () =>
  screen
    .getAllByTestId('timeline-clip')
    .filter((clip) => clip.classList.contains('lm-stroke--selected'))
    .map((clip) => clip.dataset.region)
const places = (arrangement: Arrangement) => arrangement.strokes.map((item) => ({ id: item.id, startSec: item.startSec, row: item.row }))

describe('Several strokes selected on the field', () => {
  it('adds a stroke with Shift and a press, and draws each of them selected', () => {
    field()
    click('a')
    expect(picked()).toBe('a')
    expect(lit()).toEqual(['a'])
    // The browser's own Shift and click, which stretches a selection of text, is kept out.
    expect(click('c', SHIFT)).toBe(false)
    expect(picked()).toBe('a c')
    expect(lit()).toEqual(['a', 'c'])
    click('b', SHIFT)
    // The one added last is the one picked last.
    expect(picked()).toBe('a c b')
    expect(lit()).toEqual(['a', 'b', 'c'])
  })

  it('starts a selection with Shift where nothing was selected', () => {
    field()
    click('b', SHIFT)
    expect(picked()).toBe('b')
    expect(lit()).toEqual(['b'])
  })

  it('takes a stroke out again with Shift and a press on it', () => {
    field()
    click('a')
    click('b', SHIFT)
    click('c', SHIFT)
    click('b', SHIFT)
    expect(picked()).toBe('a c')
    expect(lit()).toEqual(['a', 'c'])
    click('c', SHIFT)
    click('a', SHIFT)
    expect(picked()).toBe('')
    expect(lit()).toEqual([])
  })

  it('takes hold of nothing under Shift: a drag that starts with it moves no stroke and leaves no step for undo', () => {
    const { arrangement } = field()
    click('a')
    const before = arrangement.undoSteps
    const at = bodyOf('b')
    fireEvent.pointerDown(drawn('b'), { ...MOUSE, ...at, ...SHIFT })
    fireEvent.pointerMove(drawn('b'), { ...MOUSE, clientX: at.clientX + 110, clientY: at.clientY + 40, ...SHIFT })
    fireEvent.pointerUp(drawn('b'), { ...MOUSE, buttons: 0, clientX: at.clientX + 110, clientY: at.clientY + 40, ...SHIFT })
    expect(picked()).toBe('a b')
    expect(places(arrangement)).toEqual(THREE.map(({ id, startSec, row }) => ({ id, startSec, row })))
    expect(arrangement.undoSteps).toEqual(before)
  })

  it('is one stroke again after a press without Shift, on one of them or on another', () => {
    field()
    click('a')
    click('b', SHIFT)
    click('c')
    expect(picked()).toBe('c')
    expect(lit()).toEqual(['c'])
    click('a', SHIFT)
    click('a')
    expect(picked()).toBe('a')
    expect(lit()).toEqual(['a'])
  })

  it('stays as it is under Shift and a press on the open field, which without Shift lets go of it and moves the playhead', () => {
    const { spies } = field()
    click('a')
    click('b', SHIFT)
    const surface = screen.getByTestId('timeline-surface')
    fireEvent.pointerDown(surface, { ...MOUSE, ...OPEN, ...SHIFT })
    fireEvent.pointerUp(surface, { ...MOUSE, buttons: 0, ...OPEN, ...SHIFT })
    expect(picked()).toBe('a b')
    expect(spies.onSeek).not.toHaveBeenCalled()
    fireEvent.pointerDown(surface, { ...MOUSE, ...OPEN })
    fireEvent.pointerUp(surface, { ...MOUSE, buttons: 0, ...OPEN })
    expect(picked()).toBe('')
    expect(spies.onSeek).toHaveBeenCalledTimes(1)
  })

  it('keeps them all under a right-click on one of them, whichever, and asks for that stroke\'s menu', () => {
    const { spies } = field()
    click('a')
    click('b', SHIFT)
    click('c', SHIFT)
    // One of the others, not the one picked last.
    expect(rightClick('a')).toBe(false)
    expect(spies.onStrokeMenu).toHaveBeenLastCalledWith('a', { x: bodyOf('a').clientX, y: bodyOf('a').clientY }, SOMEWHERE)
    expect(picked()).toBe('a b c')
    // And the one picked last.
    rightClick('c')
    expect(spies.onStrokeMenu).toHaveBeenLastCalledWith('c', { x: bodyOf('c').clientX, y: bodyOf('c').clientY }, SOMEWHERE)
    expect(picked()).toBe('a b c')
    expect(lit()).toEqual(['a', 'b', 'c'])
  })

  it('selects the one stroke under a right-click on a stroke outside them', () => {
    const { spies } = field()
    click('a')
    click('b', SHIFT)
    rightClick('c')
    expect(spies.onStrokeMenu).toHaveBeenLastCalledWith('c', { x: bodyOf('c').clientX, y: bodyOf('c').clientY }, SOMEWHERE)
    expect(picked()).toBe('c')
    expect(lit()).toEqual(['c'])
  })

  it('opens nothing under two quick presses with Shift: the stroke went in and came out again', () => {
    const { spies } = field()
    click('a')
    click('b', SHIFT)
    click('b', SHIFT)
    fireEvent.doubleClick(drawn('b'), { ...bodyOf('b'), ...SHIFT })
    expect(spies.onOpenChain).not.toHaveBeenCalled()
    expect(picked()).toBe('a')
    // Without Shift a double-click opens the effects of the stroke's sound, as it did.
    click('b')
    click('b')
    fireEvent.doubleClick(drawn('b'), bodyOf('b'))
    expect(spies.onOpenChain).toHaveBeenCalledTimes(1)
  })

  it('is the select tool\'s: with the brush in hand Shift and a press add nothing to the selection', () => {
    field({ tool: 'paint' })
    click('a', SHIFT)
    click('b', SHIFT)
    // The brush paints, and what it lays is what is selected: one stroke, and neither of the two pressed.
    expect(picked().split(' ').filter(Boolean).length).toBeLessThanOrEqual(1)
    expect(lit()).not.toContain('a')
    expect(lit()).not.toContain('b')
  })

  it('takes a press with Shift as any press where the page takes one stroke only', () => {
    field({ several: false })
    click('a')
    click('b', SHIFT)
    expect(picked()).toBe('b')
    expect(lit()).toEqual(['b'])
  })

  it('has no Shift under a finger: a touch with it held is a touch', () => {
    field()
    click('a')
    const touch = { pointerType: 'touch', pointerId: 2, button: 0, buttons: 1, isPrimary: true }
    fireEvent.pointerDown(drawn('b'), { ...touch, ...bodyOf('b'), ...SHIFT })
    fireEvent.pointerUp(drawn('b'), { ...touch, buttons: 0, ...bodyOf('b'), ...SHIFT })
    // The touch selects the stroke it came down on, as a touch does, and `a` is let go.
    expect(picked()).toBe('b')
    expect(lit()).toEqual(['b'])
  })
})
