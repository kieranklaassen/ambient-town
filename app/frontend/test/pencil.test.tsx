// @vitest-environment jsdom
//
// The pen and the hand on the paint field: a pen paints whatever tool is
// picked, a finger selects, a palm is not heard, a scratch rubs paint out,
// pressure draws the stroke's level, and the eraser end of a pen erases. And
// the Pencil cell of the paint toolbar, with the tool a finger lends the pen.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useState, type ComponentProps } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { NO_VIBE } from '@/audio/vibes'
import PaintToolbar from '@/pages/live/paint-toolbar'
import { PENCIL_HINT, TOOL_HINTS, toolHint, type PaintTool } from '@/pages/live/paint-tools'
import { PALM_AFTER_PEN_MS, penWatch, pressureLevel } from '@/pages/live/pen-input'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import Timeline, { fieldInfo } from '@/pages/live/timeline'
import { eraseSpan } from '@/pages/live/timeline-clips'
import { ROW_PX, createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'

import { undescribedControls } from './info-coverage'

// The field is 800 px wide for a loop of 32 s (sixteen bars at 120): 25 px a
// second, a beat every 12.5 px, and 24 rows of 20 px.
const FIELD = { width: 800, height: 24 * ROW_PX }
const PX_PER_SEC = 25

/** The clock the field reads: taps, palms and scratches are all a matter of when. */
let clock = 0
/** The strokes on the field, for the rectangles jsdom does not lay out. */
let onField: readonly SampleRegion[] = []

beforeEach(() => {
  clock = 10_000
  onField = []
  penWatch.reset()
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
      this.dataset.testid === 'timeline-surface'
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

function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4, row: 3 }),
    durationSec: 8,
    sourceDurationSec: 8,
    ...overrides,
  }
}

interface Spies {
  onSeek: ReturnType<typeof vi.fn>
  onSelect: ReturnType<typeof vi.fn>
  onClipAdd: ReturnType<typeof vi.fn>
  onClipRemove: ReturnType<typeof vi.fn>
  onErase: ReturnType<typeof vi.fn>
  onGestureStart: ReturnType<typeof vi.fn>
  onGestureEnd: ReturnType<typeof vi.fn>
  onPaintStart: ReturnType<typeof vi.fn>
  onPaintEnd: ReturnType<typeof vi.fn>
}

/** The field with strokes that change as the page would change them. */
function Field({
  initial,
  tool,
  pencil,
  spies,
}: {
  initial: readonly SampleRegion[]
  tool: PaintTool
  pencil: boolean
  spies: Spies
}) {
  const [regions, setRegions] = useState(initial)
  const [selectedId, setSelectedId] = useState<string | null>(null)
  onField = regions
  return (
    <>
      <Timeline
        regions={regions}
        clipFades={new Map()}
        sampleInfo={new Map([[1, { peaks: null, analysis: null, durationSec: 8 }]])}
        brushColours={new Map()}
        tool={tool}
        pencil={pencil}
        brush={{ sampleId: 1, name: 'pad', url: '/u', rows: 2 }}
        selectedId={selectedId}
        depth={1}
        playhead={createPlayheadStore()}
        startSec={0}
        zoom={1}
        onZoomChange={() => {}}
        follow={false}
        playing={false}
        onFollowHold={() => {}}
        onDropSample={() => {}}
        onSeek={spies.onSeek}
        onSelect={(id) => {
          spies.onSelect(id)
          setSelectedId(id)
        }}
        onClipAdd={(clip) => {
          spies.onClipAdd(clip)
          setRegions((list) => [...list, clip])
        }}
        onClipChange={(clip) => setRegions((list) => list.map((item) => (item.id === clip.id ? clip : item)))}
        onClipRemove={(id) => {
          spies.onClipRemove(id)
          setRegions((list) => list.filter((item) => item.id !== id))
        }}
        onErase={(id, fromSec, toSec) => {
          spies.onErase(id, fromSec, toSec)
          setRegions((list) => list.flatMap((item) => (item.id === id ? eraseSpan(item, fromSec, toSec) : [item])))
        }}
        onGestureStart={spies.onGestureStart}
        onGestureEnd={spies.onGestureEnd}
        onPaintStart={spies.onPaintStart}
        onPaintEnd={spies.onPaintEnd}
      />
      <output data-testid="selected">{selectedId ?? ''}</output>
    </>
  )
}

function field({
  initial = [],
  tool = 'select',
  pencil = true,
}: { initial?: readonly SampleRegion[]; tool?: PaintTool; pencil?: boolean } = {}) {
  const spies: Spies = {
    onSeek: vi.fn(),
    onSelect: vi.fn(),
    onClipAdd: vi.fn(),
    onClipRemove: vi.fn(),
    onErase: vi.fn(),
    onGestureStart: vi.fn(),
    onGestureEnd: vi.fn(),
    onPaintStart: vi.fn(),
    onPaintEnd: vi.fn(),
  }
  const view = render(<Field initial={initial} tool={tool} pencil={pencil} spies={spies} />)
  return { spies, view, surface: screen.getByTestId('timeline-surface') }
}

const PEN = { pointerType: 'pen', pointerId: 7, button: 0, buttons: 1 }
const FINGER = { pointerType: 'touch', pointerId: 21, button: 0, buttons: 1 }
const PALM = { pointerType: 'touch', pointerId: 22, button: 0, buttons: 1 }

/** The stroke drawn for a region, or the field itself where there is none. */
function drawn(id: string): HTMLElement {
  const element = screen.getAllByTestId('timeline-clip').find((clip) => clip.dataset.region === id)
  if (!element) throw new Error(`no stroke ${id} on the field`)
  return element
}

/** A pen drawn across the field at one height: down, through each x, and up, with the pressure each x names. */
function draw(
  surface: HTMLElement,
  xs: readonly number[],
  y: number,
  { pressure = () => 0.3, everyMs = 16, lift = true }: { pressure?: (x: number) => number; everyMs?: number; lift?: boolean } = {},
) {
  fireEvent.pointerDown(surface, { ...PEN, clientX: xs[0], clientY: y, pressure: pressure(xs[0]) })
  for (const x of xs.slice(1)) {
    clock += everyMs
    fireEvent.pointerMove(surface, { ...PEN, clientX: x, clientY: y, pressure: pressure(x) })
  }
  if (lift) fireEvent.pointerUp(surface, { ...PEN, clientX: xs[xs.length - 1], clientY: y, pressure: 0, buttons: 0 })
}

describe('Before a pen has been seen', () => {
  it('has a finger do what the tool that is picked does, as on a phone', () => {
    const { spies, surface } = field({ tool: 'paint' })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 100, clientY: 50 })
    expect(spies.onClipAdd).toHaveBeenCalledTimes(1)
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 200, clientY: 50 })
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 200, clientY: 50 })
    expect(onField).toHaveLength(1)
    expect(onField[0]).toMatchObject({ startSec: 4, durationSec: 4, automation: [] })
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('puts the playhead where a finger lands with the select tool, at once', () => {
    const { spies, surface } = field({ tool: 'select' })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 200, clientY: 50 })
    expect(spies.onSeek).toHaveBeenCalledWith(8)
  })

  it('shows no sign of the pencil on the field', () => {
    field()
    expect(resolveInfo(screen.getByTestId('timeline-surface'), document.body)).toEqual(
      fieldInfo('select', { hasBrush: true, depth: 1 }),
    )
  })
})

describe('The pen paints', () => {
  it('lays a stroke with Select picked, and selects it', () => {
    const { spies, surface } = field({ tool: 'select' })
    draw(surface, [100, 150, 200], 50)
    expect(spies.onClipAdd).toHaveBeenCalledTimes(1)
    expect(onField).toHaveLength(1)
    // From the beat it came down in to the beat it lifted in, on the row under it.
    expect(onField[0]).toMatchObject({ startSec: 4, durationSec: 4, row: 2, rows: 2 })
    expect(screen.getByTestId('selected').textContent).toBe(onField[0].id)
    expect(spies.onGestureStart).toHaveBeenCalledTimes(1)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
    expect(spies.onSeek).not.toHaveBeenCalled()
  })

  it('paints over a stroke that is there, and does not take hold of it', () => {
    const clip = stroke()
    const { spies } = field({ tool: 'select', initial: [clip] })
    draw(drawn(clip.id), [150, 200, 250], 70)
    expect(onField).toHaveLength(2)
    expect(onField[0]).toEqual(clip)
    expect(spies.onSelect).toHaveBeenLastCalledWith(onField[1].id)
  })

  it('lays the whole sound from where it taps', () => {
    const { surface } = field({ tool: 'paint' })
    draw(surface, [100], 50)
    expect(onField[0]).toMatchObject({ startSec: 4, durationSec: 8 })
    expect(onField[0].automation).toEqual([])
  })

  it('keeps Erase and Automate when one of them is picked', () => {
    const clip = stroke()
    const { spies } = field({ tool: 'erase', initial: [clip] })
    draw(drawn(clip.id), [150], 70)
    expect(spies.onClipAdd).not.toHaveBeenCalled()
    expect(spies.onClipRemove).toHaveBeenCalledWith(clip.id)
  })

  it('does what the tool says while the pencil is off', () => {
    const clip = stroke()
    const { spies } = field({ tool: 'select', pencil: false, initial: [clip] })
    const element = drawn(clip.id)
    fireEvent.pointerDown(element, { ...PEN, clientX: 200, clientY: 70, pressure: 0.3 })
    fireEvent.pointerMove(element, { ...PEN, clientX: 250, clientY: 70, pressure: 0.3 })
    fireEvent.pointerUp(element, { ...PEN, clientX: 250, clientY: 70, pressure: 0 })
    expect(spies.onClipAdd).not.toHaveBeenCalled()
    // The select tool moved it two seconds along.
    expect(onField).toHaveLength(1)
    expect(onField[0].startSec).toBe(6)
  })
})

describe('A pointer the system takes back', () => {
  it('takes the stroke it was painting with it', () => {
    const { spies, surface } = field()
    draw(surface, [100, 150, 200], 50, { lift: false })
    expect(onField).toHaveLength(1)
    fireEvent.pointerCancel(surface, { ...PEN, clientX: 200, clientY: 50 })
    expect(onField).toEqual([])
    expect(spies.onPaintEnd).toHaveBeenCalledTimes(1)
    expect(spies.onGestureStart).toHaveBeenCalledTimes(1)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('erases nothing, a click or a drag', () => {
    const clip = stroke()
    const { spies } = field({ tool: 'erase', pencil: false, initial: [clip] })
    const element = drawn(clip.id)
    fireEvent.pointerDown(element, { pointerType: 'mouse', pointerId: 1, button: 0, clientX: 150, clientY: 70 })
    fireEvent.pointerCancel(element, { pointerType: 'mouse', pointerId: 1, clientX: 150, clientY: 70 })
    fireEvent.pointerDown(element, { pointerType: 'mouse', pointerId: 1, button: 0, clientX: 150, clientY: 70 })
    fireEvent.pointerMove(element, { pointerType: 'mouse', pointerId: 1, clientX: 220, clientY: 70 })
    fireEvent.pointerCancel(element, { pointerType: 'mouse', pointerId: 1, clientX: 220, clientY: 70 })
    expect(spies.onClipRemove).not.toHaveBeenCalled()
    expect(spies.onErase).not.toHaveBeenCalled()
    expect(screen.queryByTestId('erase-span')).toBeNull()
    expect(onField).toEqual([clip])
  })

  it('puts a stroke a mouse was dragging back where it stood', () => {
    const clip = stroke()
    const { spies } = field({ tool: 'select', pencil: false, initial: [clip] })
    const element = drawn(clip.id)
    fireEvent.pointerDown(element, { pointerType: 'mouse', pointerId: 1, button: 0, clientX: 200, clientY: 70 })
    fireEvent.pointerMove(element, { pointerType: 'mouse', pointerId: 1, clientX: 260, clientY: 70 })
    expect(onField[0].startSec).not.toBe(4)
    fireEvent.pointerCancel(element, { pointerType: 'mouse', pointerId: 1, clientX: 260, clientY: 70 })
    expect(onField[0]).toEqual(clip)
    // It stays selected: only a hand's selection is given back.
    expect(screen.getByTestId('selected').textContent).toBe(clip.id)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })
})

describe('Pressure', () => {
  it('draws the level of the stroke as it is painted: harder is louder', () => {
    const { surface } = field()
    // Light at the start, pressed harder all the way to the end.
    const xs = Array.from({ length: 21 }, (_, index) => 100 + index * 10)
    draw(surface, xs, 50, { pressure: (x) => 0.05 + ((x - 100) / 200) * 0.45 })
    const [painted] = onField
    expect(painted).toMatchObject({ startSec: 4, durationSec: 8 })
    const levels = painted.automation
    expect(levels.length).toBeGreaterThanOrEqual(2)
    // From where the pen came down to where it lifted, to within the step its pressure is kept at.
    expect(levels[0][0]).toBeLessThan(0.05)
    expect(levels[0][1]).toBeCloseTo(pressureLevel(0.05), 1)
    expect(levels[levels.length - 1][0]).toBeGreaterThan(0.95)
    expect(levels[levels.length - 1][1]).toBe(1)
    for (let index = 1; index < levels.length; index += 1) {
      expect(levels[index][1]).toBeGreaterThanOrEqual(levels[index - 1][1])
    }
  })

  it('shows the level on the stroke before the pen has lifted', () => {
    const { surface } = field()
    const xs = Array.from({ length: 21 }, (_, index) => 100 + index * 10)
    draw(surface, xs, 50, { pressure: (x) => 0.05 + ((x - 100) / 200) * 0.45, lift: false })
    expect(onField[0].automation.length).toBeGreaterThanOrEqual(2)
  })

  it('leaves the stroke flat for a pen that presses the same throughout, and for a finger', () => {
    const { surface } = field()
    draw(surface, [100, 150, 200, 250, 300], 50, { pressure: () => 0.5 })
    expect(onField[0].automation).toEqual([])
  })
})

describe('The hand selects', () => {
  /** The pen has been on the screen, and is long gone. */
  function penSeen() {
    penWatch.note({ type: 'pointerdown', ...PEN }, clock - 5000)
    penWatch.note({ type: 'pointerup', ...PEN }, clock - 4900)
  }

  it('takes hold of a stroke with Paint picked, and moves it', () => {
    const clip = stroke()
    const { spies } = field({ tool: 'paint', initial: [clip] })
    act(penSeen)
    const element = drawn(clip.id)
    fireEvent.pointerDown(element, { ...FINGER, clientX: 200, clientY: 70 })
    expect(spies.onSelect).toHaveBeenLastCalledWith(clip.id)
    fireEvent.pointerMove(element, { ...FINGER, clientX: 250, clientY: 110 })
    fireEvent.pointerUp(element, { ...FINGER, clientX: 250, clientY: 110 })
    expect(spies.onClipAdd).not.toHaveBeenCalled()
    expect(onField[0]).toMatchObject({ startSec: 6, row: 5 })
    expect(spies.onGestureStart).toHaveBeenCalledTimes(1)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('shows the handles of the selected stroke under any tool', () => {
    const clip = stroke()
    field({ tool: 'paint', initial: [clip] })
    expect(screen.queryByTestId('fade-handle-in')).toBeNull()
    act(penSeen)
    const element = drawn(clip.id)
    fireEvent.pointerDown(element, { ...FINGER, clientX: 200, clientY: 70 })
    fireEvent.pointerUp(element, { ...FINGER, clientX: 200, clientY: 70 })
    expect(screen.getByTestId('fade-handle-in')).toBeTruthy()
  })

  it('puts the playhead where a finger taps the open field, when it lifts', () => {
    const { spies, surface } = field({ tool: 'paint' })
    act(penSeen)
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 200, clientY: 50 })
    expect(spies.onSeek).not.toHaveBeenCalled()
    clock += 120
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 203, clientY: 52 })
    expect(spies.onSeek).toHaveBeenCalledWith(8)
    expect(spies.onSelect).toHaveBeenLastCalledWith(null)
    expect(spies.onClipAdd).not.toHaveBeenCalled()
  })

  it('takes a hand that rests on the open field, or slides across it, for no tap', () => {
    const { spies, surface } = field()
    act(penSeen)
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 200, clientY: 50 })
    clock += 2000
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 200, clientY: 50 })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 200, clientY: 50 })
    clock += 100
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 260, clientY: 50 })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 200, clientY: 50 })
    fireEvent.pointerCancel(surface, { ...FINGER, clientX: 200, clientY: 50 })
    expect(spies.onSeek).not.toHaveBeenCalled()
    expect(spies.onSelect).not.toHaveBeenCalled()
  })

  it('hears a finger on a stroke while a hand rests on the open field', () => {
    const clip = stroke()
    const { spies, surface } = field({ initial: [clip] })
    act(penSeen)
    fireEvent.pointerDown(surface, { ...PALM, clientX: 600, clientY: 400 })
    clock += 1500
    const element = drawn(clip.id)
    fireEvent.pointerDown(element, { ...FINGER, clientX: 200, clientY: 70 })
    fireEvent.pointerMove(element, { ...FINGER, clientX: 250, clientY: 70 })
    fireEvent.pointerUp(element, { ...FINGER, clientX: 250, clientY: 70 })
    expect(onField[0].startSec).toBe(6)
    // And the hand lifting off the field is still no tap.
    fireEvent.pointerUp(surface, { ...PALM, clientX: 600, clientY: 400 })
    expect(spies.onSeek).not.toHaveBeenCalled()
  })

  it('says on the field that the pencil is on', () => {
    field()
    act(penSeen)
    const entry = resolveInfo(screen.getByTestId('timeline-surface'), document.body)
    expect(entry).toEqual(fieldInfo('select', { hasBrush: true, depth: 1, pencil: true }))
    expect(entry?.text).toMatch(/The pencil is on: a pen paints here whatever tool is picked/)
  })
})

describe('A palm', () => {
  it('is not heard while the pen is on the screen', () => {
    const clip = stroke()
    const { spies, surface } = field({ initial: [clip] })
    fireEvent.pointerDown(surface, { ...PEN, clientX: 500, clientY: 300, pressure: 0.3 })
    const painted = spies.onSelect.mock.calls.length
    // The side of the hand comes down on a stroke, and on the open field.
    fireEvent.pointerDown(drawn(clip.id), { ...PALM, clientX: 200, clientY: 70 })
    fireEvent.pointerMove(drawn(clip.id), { ...PALM, clientX: 260, clientY: 90 })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 600, clientY: 400 })
    fireEvent.pointerMove(surface, { ...PEN, clientX: 560, clientY: 300, pressure: 0.3 })
    fireEvent.pointerUp(surface, { ...PEN, clientX: 560, clientY: 300, pressure: 0 })
    fireEvent.pointerUp(drawn(clip.id), { ...PALM, clientX: 260, clientY: 90 })
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 600, clientY: 400 })
    expect(spies.onSelect).toHaveBeenCalledTimes(painted)
    expect(spies.onSeek).not.toHaveBeenCalled()
    expect(onField[0]).toEqual(clip)
    // The pen's own stroke is whole: one edit, begun and ended once.
    expect(onField).toHaveLength(2)
    expect(spies.onGestureStart).toHaveBeenCalledTimes(1)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('is not heard in the moment after the pen has lifted, and a finger is once that has passed', () => {
    const { spies, surface } = field()
    draw(surface, [100, 150], 50)
    clock += PALM_AFTER_PEN_MS - 50
    fireEvent.pointerDown(surface, { ...PALM, clientX: 600, clientY: 400 })
    clock += 60
    fireEvent.pointerUp(surface, { ...PALM, clientX: 600, clientY: 400 })
    expect(spies.onSeek).not.toHaveBeenCalled()
    clock += PALM_AFTER_PEN_MS
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 600, clientY: 400 })
    clock += 60
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 600, clientY: 400 })
    expect(spies.onSeek).toHaveBeenCalledWith(24)
  })

  it('that came down first and took hold of a stroke lets go of it when the pen comes down', () => {
    const clip = stroke()
    const other = stroke({ id: 'other', startSec: 20, row: 10 })
    const { spies, surface } = field({ initial: [clip, other] })
    act(() => {
      penWatch.note({ type: 'pointerdown', ...PEN }, clock - 5000)
      penWatch.note({ type: 'pointerup', ...PEN }, clock - 4900)
    })
    // A stroke is picked, by a finger that means it.
    fireEvent.pointerDown(drawn('other'), { ...FINGER, clientX: 550, clientY: 210 })
    fireEvent.pointerUp(drawn('other'), { ...FINGER, clientX: 550, clientY: 210 })
    expect(screen.getByTestId('selected').textContent).toBe('other')
    clock += 1000
    // The hand settles on another stroke and drags it a little as it does.
    fireEvent.pointerDown(drawn(clip.id), { ...PALM, clientX: 200, clientY: 70 })
    fireEvent.pointerMove(drawn(clip.id), { ...PALM, clientX: 230, clientY: 95 })
    expect(onField[0].startSec).not.toBe(4)
    expect(screen.getByTestId('selected').textContent).toBe(clip.id)
    const begun = spies.onGestureStart.mock.calls.length
    // Then the pen comes down: the stroke goes back, and so does the selection.
    fireEvent.pointerDown(surface, { ...PEN, clientX: 500, clientY: 300, pressure: 0.3 })
    expect(onField[0]).toEqual(clip)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(begun)
    // The hand moving on under the pen moves nothing.
    fireEvent.pointerMove(drawn(clip.id), { ...PALM, clientX: 300, clientY: 150 })
    fireEvent.pointerUp(drawn(clip.id), { ...PALM, clientX: 300, clientY: 150 })
    expect(onField[0]).toEqual(clip)
    fireEvent.pointerUp(surface, { ...PEN, clientX: 500, clientY: 300, pressure: 0 })
    // The pen laid its stroke, which is the selection now.
    expect(onField).toHaveLength(3)
    expect(screen.getByTestId('selected').textContent).toBe(onField[2].id)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(begun + 1)
  })

  it('that the tablet itself takes back, on seeing the pen, leaves the stroke it held where it stood', () => {
    const clip = stroke()
    const { spies } = field({ initial: [clip] })
    act(() => {
      penWatch.note({ type: 'pointerdown', ...PEN }, clock - 5000)
      penWatch.note({ type: 'pointerup', ...PEN }, clock - 4900)
    })
    fireEvent.pointerDown(drawn(clip.id), { ...PALM, clientX: 200, clientY: 70 })
    fireEvent.pointerMove(drawn(clip.id), { ...PALM, clientX: 260, clientY: 110 })
    expect(onField[0].startSec).not.toBe(4)
    fireEvent.pointerCancel(drawn(clip.id), { ...PALM, clientX: 260, clientY: 110 })
    expect(onField[0]).toEqual(clip)
    expect(screen.getByTestId('selected').textContent).toBe('')
    expect(spies.onGestureStart).toHaveBeenCalledTimes(1)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('that rested on the open field is no tap once the pen has come down', () => {
    const { spies, surface } = field()
    act(() => {
      penWatch.note({ type: 'pointerdown', ...PEN }, clock - 5000)
      penWatch.note({ type: 'pointerup', ...PEN }, clock - 4900)
    })
    fireEvent.pointerDown(surface, { ...PALM, clientX: 600, clientY: 400 })
    clock += 50
    draw(surface, [100, 150], 50)
    fireEvent.pointerUp(surface, { ...PALM, clientX: 600, clientY: 400 })
    expect(spies.onSeek).not.toHaveBeenCalled()
  })

  it('or a second finger does not take over what the first finger holds', () => {
    const clip = stroke()
    const { spies } = field({ tool: 'select', pencil: false, initial: [clip, stroke({ id: 'other', startSec: 20, row: 10 })] })
    fireEvent.pointerDown(drawn(clip.id), { ...FINGER, clientX: 200, clientY: 70 })
    fireEvent.pointerDown(drawn('other'), { ...PALM, clientX: 550, clientY: 210 })
    fireEvent.pointerMove(drawn('other'), { ...PALM, clientX: 600, clientY: 210 })
    fireEvent.pointerUp(drawn('other'), { ...PALM, clientX: 600, clientY: 210 })
    fireEvent.pointerMove(drawn(clip.id), { ...FINGER, clientX: 250, clientY: 70 })
    fireEvent.pointerUp(drawn(clip.id), { ...FINGER, clientX: 250, clientY: 70 })
    expect(onField.map((region) => region.startSec)).toEqual([6, 20])
    expect(spies.onSelect).toHaveBeenCalledTimes(1)
    expect(spies.onGestureStart).toHaveBeenCalledTimes(1)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })
})

describe('A scratch', () => {
  // Back and forth over 7 s to 13 s of the stroke, across its two rows.
  const SCRATCH = [175, 325, 180, 320, 185, 315, 190]

  it('rubs out the paint it goes back and forth over, and lays none', () => {
    const clip = stroke({ startSec: 4, durationSec: 16, sourceDurationSec: 16, row: 3 })
    const { spies } = field({ initial: [clip] })
    draw(drawn(clip.id), SCRATCH, 75, { everyMs: 60, lift: false })
    // What it had begun to paint is gone, and what it will take is marked.
    expect(spies.onClipAdd).toHaveBeenCalledTimes(1)
    expect(spies.onClipRemove).toHaveBeenCalledWith(spies.onClipAdd.mock.calls[0][0].id)
    expect(spies.onPaintEnd).toHaveBeenCalledTimes(1)
    expect(onField).toEqual([clip])
    const mark = screen.getByTestId('erase-span')
    expect(mark.style.left).toBe('175px')
    expect(mark.style.width).toBe('150px')
    expect(mark.dataset.rows).toBe('1')
    expect(resolveInfo(mark, document.body)?.text).toContain('What the scratch takes when the pen lifts')
    fireEvent.pointerUp(drawn(clip.id), { ...PEN, clientX: 190, clientY: 75, pressure: 0, buttons: 0 })
    expect(screen.queryByTestId('erase-span')).toBeNull()
    expect(spies.onErase).toHaveBeenCalledWith(clip.id, 7, 13)
    expect(onField.map((region) => [region.startSec, region.durationSec])).toEqual([
      [4, 3],
      [13, 7],
    ])
    // One edit: what was laid and taken back, and what was rubbed out.
    expect(spies.onGestureStart).toHaveBeenCalledTimes(1)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('takes a short stroke whole, and every stroke on the rows it covered', () => {
    const short = stroke({ id: 'short', startSec: 8, durationSec: 2, sourceDurationSec: 2, row: 3 })
    const below = stroke({ id: 'below', startSec: 6, durationSec: 10, sourceDurationSec: 10, row: 5 })
    const far = stroke({ id: 'far', startSec: 6, durationSec: 10, sourceDurationSec: 10, row: 12 })
    const { surface } = field({ initial: [short, below, far] })
    // Down the field as it goes: from row 3 to row 6.
    fireEvent.pointerDown(surface, { ...PEN, clientX: 175, clientY: 70, pressure: 0.3 })
    SCRATCH.slice(1).forEach((x, index) => {
      clock += 60
      fireEvent.pointerMove(surface, { ...PEN, clientX: x, clientY: 80 + index * 8, pressure: 0.3 })
    })
    expect(screen.getByTestId('erase-span').dataset.rows).toBe('4')
    fireEvent.pointerUp(surface, { ...PEN, clientX: 190, clientY: 128, pressure: 0, buttons: 0 })
    expect(onField.map((region) => [region.id === 'far' ? 'far' : region.row, region.startSec, region.durationSec])).toEqual([
      [5, 6, 1],
      [5, 13, 3],
      ['far', 6, 10],
    ])
  })

  it('is not a stroke drawn out and brought back to the length that is wanted', () => {
    const { spies, surface } = field()
    draw(surface, [100, 300, 260, 280, 250], 50, { everyMs: 300 })
    expect(spies.onClipRemove).not.toHaveBeenCalled()
    expect(onField).toHaveLength(1)
    expect(onField[0]).toMatchObject({ startSec: 4, durationSec: 6 })
  })

  it('takes nothing when the system takes the pen back', () => {
    const clip = stroke({ startSec: 4, durationSec: 16, sourceDurationSec: 16, row: 3 })
    const { spies } = field({ initial: [clip] })
    draw(drawn(clip.id), SCRATCH, 75, { everyMs: 60, lift: false })
    fireEvent.pointerCancel(drawn(clip.id), { ...PEN, clientX: 190, clientY: 75 })
    expect(spies.onErase).not.toHaveBeenCalled()
    expect(onField).toEqual([clip])
    expect(screen.queryByTestId('erase-span')).toBeNull()
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('is a pen’s alone: a finger going back and forth with the Paint tool paints', () => {
    const { spies, surface } = field({ tool: 'paint', pencil: false })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: SCRATCH[0], clientY: 75 })
    for (const x of SCRATCH.slice(1)) {
      clock += 60
      fireEvent.pointerMove(surface, { ...FINGER, clientX: x, clientY: 75 })
    }
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 190, clientY: 75 })
    expect(spies.onClipRemove).not.toHaveBeenCalled()
    expect(onField).toHaveLength(1)
  })
})

describe('The eraser end of a pen that has one', () => {
  const ERASER = { ...PEN, button: 5, buttons: 32 }

  it('removes the stroke it taps, whatever tool is picked and with the pencil off', () => {
    for (const pencil of [true, false]) {
      const clip = stroke()
      const { spies } = field({ tool: 'select', pencil, initial: [clip] })
      const element = drawn(clip.id)
      fireEvent.pointerDown(element, { ...ERASER, clientX: 200, clientY: 70 })
      fireEvent.pointerUp(element, { ...ERASER, clientX: 200, clientY: 70, buttons: 0 })
      expect(spies.onClipRemove).toHaveBeenCalledWith(clip.id)
      expect(spies.onClipAdd).not.toHaveBeenCalled()
      cleanup()
    }
  })

  it('cuts a gap where it is dragged, as the Erase tool does', () => {
    const clip = stroke()
    const { spies } = field({ tool: 'paint', initial: [clip] })
    const element = drawn(clip.id)
    fireEvent.pointerDown(element, { ...ERASER, clientX: 150, clientY: 70 })
    fireEvent.pointerMove(element, { ...ERASER, button: -1, clientX: 200, clientY: 70 })
    expect(screen.getByTestId('erase-span')).toBeTruthy()
    fireEvent.pointerUp(element, { ...ERASER, clientX: 200, clientY: 70, buttons: 0 })
    expect(spies.onErase).toHaveBeenCalledWith(clip.id, 6, 8)
    expect(spies.onClipAdd).not.toHaveBeenCalled()
  })
})

describe('The Pencil cell and the tools a finger lends the pen', () => {
  function toolbar(overrides: Partial<ComponentProps<typeof PaintToolbar>> = {}) {
    const props: ComponentProps<typeof PaintToolbar> = {
      tool: 'select',
      onToolChange: vi.fn(),
      hint: TOOL_HINTS.select,
      hintIsHover: false,
      brushName: 'pad',
      brushColour: 1,
      brushKind: null,
      brushRows: 2,
      onBrushRowsChange: vi.fn(),
      selected: null,
      onMuteSelected: vi.fn(),
      onReverseSelected: vi.fn(),
      onDuplicateSelected: vi.fn(),
      onDeleteSelected: vi.fn(),
      onClearAutomation: vi.fn(),
      onFadeInSelected: vi.fn(),
      onFadeOutSelected: vi.fn(),
      onChanceSelected: vi.fn(),
      onLevelSelected: vi.fn(),
      onAutomateSelected: vi.fn(),
      depth: 1,
      onDepthChange: vi.fn(),
      age: 0,
      onAgeChange: vi.fn(),
      vibe: NO_VIBE,
      onVibeChange: vi.fn(),
      mixShown: false,
      onMixShownChange: vi.fn(),
      proposed: 0,
      onKeepProposed: vi.fn(),
      onDropProposed: vi.fn(),
      ...overrides,
    }
    return { props, view: render(<PaintToolbar {...props} />) }
  }

  it('has no Pencil cell until a pen has been seen', () => {
    const onChange = vi.fn()
    const { props, view } = toolbar({ pencil: { seen: false, on: true, onChange } })
    expect(screen.queryByTestId('pencil-toggle')).toBeNull()
    view.rerender(<PaintToolbar {...props} pencil={{ seen: true, on: true, onChange }} />)
    const cell = screen.getByTestId('pencil-toggle')
    expect(cell.getAttribute('aria-pressed')).toBe('true')
    expect(resolveInfo(cell, document.body)).toMatchObject({
      title: 'Pencil',
      text: expect.stringMatching(/^The pencil paints, whatever tool is picked.*A finger moves, trims and fades strokes/),
    })
    fireEvent.click(cell)
    expect(onChange).toHaveBeenCalledWith(false)
    view.rerender(<PaintToolbar {...props} pencil={{ seen: true, on: false, onChange }} />)
    expect(screen.getByTestId('pencil-toggle').getAttribute('aria-pressed')).toBe('false')
    expect(resolveInfo(screen.getByTestId('pencil-toggle'), document.body)?.text).toMatch(
      /^The pencil and a finger both use the tool that is picked/,
    )
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('says in the hint what the pen and the hand do, under Select and Paint', () => {
    expect(toolHint('select', null, { pencil: true })).toBe(PENCIL_HINT)
    expect(toolHint('paint', null, { pencil: true })).toBe(PENCIL_HINT)
    expect(toolHint('erase', null, { pencil: true })).toBe(TOOL_HINTS.erase)
    expect(toolHint('automate', null, { pencil: true })).toBe(TOOL_HINTS.automate)
    // Without a brush the pen has nothing to paint with, and says how to get one.
    expect(toolHint('select', null, { pencil: true, hasBrush: false })).toBe(
      toolHint('paint', null, { hasBrush: false }),
    )
    // A mouse over a part of a stroke still reads what a press there would do.
    expect(toolHint('select', 'trim-end', { pencil: true })).toBe(toolHint('select', 'trim-end'))
    expect(toolHint('select', null, { pencil: false })).toBe(TOOL_HINTS.select)
  })

  it('lends the pen a tool for as long as a finger holds its cell', () => {
    const onToolChange = vi.fn()
    toolbar({ onToolChange, pencil: { seen: true, on: true, onChange: vi.fn() } })
    const erase = screen.getByTestId('tool-erase')
    expect(resolveInfo(erase, document.body)?.text).toContain('Held down with a finger, the pencil has this tool')
    fireEvent.pointerDown(erase, { ...FINGER })
    expect(onToolChange).toHaveBeenLastCalledWith('erase')
    // The pen works on the field while the finger holds on.
    penWatch.note({ type: 'pointerdown', ...PEN }, clock)
    penWatch.note({ type: 'pointerup', ...PEN }, clock + 400)
    clock += 500
    fireEvent.pointerUp(erase, { ...FINGER })
    expect(onToolChange).toHaveBeenLastCalledWith('select')
    // The click that follows the lift picks nothing.
    fireEvent.click(erase)
    expect(onToolChange).toHaveBeenCalledTimes(2)
    // Later, a plain tap picks the tool as it always did.
    clock += 2000
    fireEvent.pointerDown(erase, { ...FINGER })
    fireEvent.pointerUp(erase, { ...FINGER })
    fireEvent.click(erase)
    expect(onToolChange).toHaveBeenLastCalledWith('erase')
    expect(onToolChange).toHaveBeenCalledTimes(4)
  })

  it('lends nothing while the pencil is off or to a mouse', () => {
    const onToolChange = vi.fn()
    const { props, view } = toolbar({ onToolChange, pencil: { seen: true, on: false, onChange: vi.fn() } })
    fireEvent.pointerDown(screen.getByTestId('tool-erase'), { ...FINGER })
    expect(onToolChange).not.toHaveBeenCalled()
    expect(resolveInfo(screen.getByTestId('tool-erase'), document.body)?.text).not.toContain('Held down')
    view.rerender(<PaintToolbar {...props} pencil={{ seen: true, on: true, onChange: vi.fn() }} />)
    fireEvent.pointerDown(screen.getByTestId('tool-erase'), { pointerType: 'mouse', pointerId: 1 })
    expect(onToolChange).not.toHaveBeenCalled()
    fireEvent.click(screen.getByTestId('tool-erase'))
    expect(onToolChange).toHaveBeenCalledWith('erase')
  })
})
