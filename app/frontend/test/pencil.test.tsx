// @vitest-environment jsdom
//
// The pen and the hand on the paint field: a pen paints whatever tool is
// picked, a finger selects, a palm is not heard, a scratch rubs paint out,
// pressure draws the stroke's level, and the eraser end of a pen erases. Two
// fingers pinch the loop in and out and carry it along, and one reaches
// further than a mouse for the handles of the selected stroke. And the Pencil
// cell of the paint toolbar, with the tool a finger lends the pen. Two fingers
// tapped together undo and three redo, and so that such a tap leaves nothing
// behind, a finger's own press waits a moment before it changes anything.
//
// The field here scrolls and zooms as the page's does, so this is also where
// a stroke, or a point of its line, is held while the wheel or a zoom moves
// the loop under it: it stays under the pointer.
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
import Timeline, { STROKE_HOLD_MS, fieldInfo } from '@/pages/live/timeline'
import { eraseSpan } from '@/pages/live/timeline-clips'
import { ROW_PX, createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import type { KeepGhostStroke } from '@/pages/live/use-keep'
import { createValueStore } from '@/pages/live/value-store'

import { undescribedControls } from './info-coverage'

// The field is 800 px wide for a loop of 32 s (sixteen bars at 120): 25 px a
// second, a beat every 12.5 px, and 24 rows of 20 px.
const FIELD = { width: 800, height: 24 * ROW_PX }
const PX_PER_SEC = 25
/** Where on the timeline a menu was asked for (`StrokeMenuPlace`): what Split here goes by, pinned in stroke-copy-and-chain.test.tsx. */
const SOMEWHERE = expect.objectContaining({ sec: expect.any(Number), stepSec: expect.any(Number) })

/** The clock the field reads: taps, palms and scratches are all a matter of when. */
let clock = 0
/** The strokes on the field, for the rectangles jsdom does not lay out. */
let onField: readonly SampleRegion[] = []
/** How far in the field is zoomed: the loop is that many panes wide. */
let zoomNow = 1
/** Every zoom the field has been drawn at, in order. */
let zoomsDrawn: number[] = []

/** What has been asked of the next frame: the zoom two fingers ask for is drawn in it. */
let asked: (FrameRequestCallback | null)[] = []

/** A frame comes, as one does before anything a move changed is seen. */
function frame() {
  const due = asked
  asked = []
  act(() => {
    for (const run of due) run?.(clock)
  })
}

/** How far along the loop the pane has been moved, in px. */
function scrolled(): number {
  return document.querySelector<HTMLElement>('[data-testid="timeline-view"]')?.scrollLeft ?? 0
}

beforeEach(() => {
  clock = 10_000
  onField = []
  zoomNow = 1
  zoomsDrawn = []
  penWatch.reset()
  vi.spyOn(performance, 'now').mockImplementation(() => clock)
  // Frames come when a test says so (`frame`), not by jsdom's own clock.
  asked = []
  vi.stubGlobal('requestAnimationFrame', (run: FrameRequestCallback) => asked.push(run))
  vi.stubGlobal('cancelAnimationFrame', (handle: number) => {
    if (handle > 0) asked[handle - 1] = null
  })
  // jsdom holds no pointers: nothing is ever captured.
  Object.assign(HTMLElement.prototype, {
    setPointerCapture: () => {},
    releasePointerCapture: () => {},
    hasPointerCapture: () => false,
  })
  // The pane stays as wide as it is; the loop inside it is as many times that as the zoom.
  vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockImplementation(function (this: HTMLElement) {
    return this.dataset.testid === 'timeline-view' ? FIELD.width : FIELD.width * zoomNow
  })
  vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(FIELD.height)
  vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
    const stroke = onField.find((region) => region.id === this.dataset.region)
    const box =
      this.dataset.testid === 'timeline-view'
        ? { left: 0, top: 0, ...FIELD }
        : this.dataset.testid === 'timeline-surface'
          ? { left: -scrolled(), top: 0, width: FIELD.width * zoomNow, height: FIELD.height }
          : stroke
            ? {
                left: stroke.startSec * PX_PER_SEC * zoomNow - scrolled(),
                top: stroke.row * ROW_PX,
                width: stroke.durationSec * PX_PER_SEC * zoomNow,
                height: stroke.rows * ROW_PX,
              }
            : { left: 0, top: 0, width: 0, height: 0 }
    return { ...box, right: box.left + box.width, bottom: box.top + box.height } as DOMRect
  })
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
  vi.unstubAllGlobals()
  vi.useRealTimers()
})

function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4, row: 3 }),
    durationSec: 8,
    sourceDurationSec: 8,
    ...overrides,
  }
}

/** A section just played and not kept yet, drawn from 8 s to 12 s on row 3. */
function playedSection(): KeepGhostStroke {
  return {
    key: '3-0',
    section: 3,
    from: 'keys',
    colour: 1,
    row: 3,
    rows: 2,
    startSec: 8,
    durationSec: 4,
    peaks: { min: new Float32Array(4), max: new Float32Array(4) } as KeepGhostStroke['peaks'],
    notes: [],
    pitches: null,
    newest: true,
    landing: false,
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
  onLaidWhole: ReturnType<typeof vi.fn>
  onFollowHold: ReturnType<typeof vi.fn>
  onFollowResume: ReturnType<typeof vi.fn>
  onKeepPlayed: ReturnType<typeof vi.fn>
  onFingerTap: ReturnType<typeof vi.fn>
  onStrokeMenu: ReturnType<typeof vi.fn>
  onStrokeMenuTakeBack: ReturnType<typeof vi.fn>
}

/** The field with strokes that change as the page would change them. */
function Field({
  initial,
  tool,
  pencil,
  zoom: initialZoom,
  played,
  follow,
  playing,
  playheadSec,
  menu,
  spies,
}: {
  initial: readonly SampleRegion[]
  tool: PaintTool
  pencil: boolean
  zoom: number
  played: readonly KeepGhostStroke[]
  follow: boolean
  playing: boolean
  playheadSec: number
  /** The page has a menu for a stroke, as the live page has: a finger that rests on one asks for it. */
  menu: boolean
  spies: Spies
}) {
  const [regions, setRegions] = useState(initial)
  const [selectedId, setSelectedId] = useState<string | null>(null)
  const [zoom, setZoom] = useState(initialZoom)
  // Following waits once the field asks it to, as the page has it.
  const [held, setHeld] = useState(false)
  // Where the page has the playhead: in its store, as the page hands it over.
  const [playhead] = useState(() => createPlayheadStore(playheadSec))
  // And what was played: read and listened for where it is drawn.
  const [playedNow] = useState(() => createValueStore(played))
  onField = regions
  zoomNow = zoom
  if (zoomsDrawn.at(-1) !== zoom) zoomsDrawn.push(zoom)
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
        playhead={playhead}
        startSec={0}
        zoom={zoom}
        onZoomChange={setZoom}
        follow={follow && !held}
        playing={playing}
        onFollowHold={(why) => {
          spies.onFollowHold(why)
          setHeld(true)
        }}
        onFollowResume={() => {
          spies.onFollowResume()
          setHeld(false)
        }}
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
        onClipCopy={(copy) => setRegions((list) => [...list, copy])}
        onErase={(id, fromSec, toSec) => {
          spies.onErase(id, fromSec, toSec)
          setRegions((list) => list.flatMap((item) => (item.id === id ? eraseSpan(item, fromSec, toSec) : [item])))
        }}
        onGestureStart={spies.onGestureStart}
        onGestureEnd={spies.onGestureEnd}
        onPaintStart={spies.onPaintStart}
        onPaintEnd={spies.onPaintEnd}
        onLaidWhole={spies.onLaidWhole}
        onFingerTap={spies.onFingerTap}
        onStrokeMenu={menu ? spies.onStrokeMenu : undefined}
        onStrokeMenuTakeBack={menu ? spies.onStrokeMenuTakeBack : undefined}
        played={playedNow}
        onKeepPlayed={spies.onKeepPlayed}
        // Sketches are taken only where the Sketch tool is tried: the key that sketches is not these tests'.
        onSketchDraw={tool === 'sketch' ? () => {} : undefined}
      />
      <output data-testid="selected">{selectedId ?? ''}</output>
    </>
  )
}

function field({
  initial = [],
  tool = 'select',
  pencil = true,
  zoom = 1,
  played = [],
  follow = false,
  playing = false,
  playheadSec = 0,
  menu = false,
}: {
  initial?: readonly SampleRegion[]
  tool?: PaintTool
  pencil?: boolean
  zoom?: number
  played?: readonly KeepGhostStroke[]
  follow?: boolean
  playing?: boolean
  playheadSec?: number
  menu?: boolean
} = {}) {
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
    onLaidWhole: vi.fn(),
    onFollowHold: vi.fn(),
    onFollowResume: vi.fn(),
    onKeepPlayed: vi.fn(),
    onFingerTap: vi.fn(),
    onStrokeMenu: vi.fn(),
    onStrokeMenuTakeBack: vi.fn(),
  }
  const view = render(
    <Field
      initial={initial}
      tool={tool}
      pencil={pencil}
      zoom={zoom}
      played={played}
      follow={follow}
      playing={playing}
      playheadSec={playheadSec}
      menu={menu}
      spies={spies}
    />,
  )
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

/** The pen has been on the screen, and is long gone. */
function penSeen() {
  penWatch.note({ type: 'pointerdown', ...PEN }, clock - 5000)
  penWatch.note({ type: 'pointerup', ...PEN }, clock - 4900)
}

describe('Before a pen has been seen', () => {
  it('has a finger do what the tool that is picked does, as on a phone', () => {
    const { spies, surface } = field({ tool: 'paint' })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 100, clientY: 50 })
    // Not yet: it may be the first of two fingers that pinch, or tap to undo.
    expect(spies.onClipAdd).not.toHaveBeenCalled()
    // On its way somewhere, it paints from where it landed.
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 150, clientY: 50 })
    expect(spies.onClipAdd).toHaveBeenCalledTimes(1)
    expect(spies.onPaintStart).toHaveBeenCalledTimes(1)
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 200, clientY: 50 })
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 200, clientY: 50 })
    expect(onField).toHaveLength(1)
    expect(onField[0]).toMatchObject({ startSec: 4, durationSec: 4, automation: [] })
    // As long as it was drawn: it is not said to be laid whole, and the loop is not asked about.
    expect(spies.onLaidWhole).not.toHaveBeenCalled()
    expect(spies.onGestureStart).toHaveBeenCalledTimes(1)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('lays the whole sound where a finger taps with the brush, when it lifts, without sounding it', () => {
    const { spies, surface } = field({ tool: 'paint' })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 100, clientY: 50 })
    // It wanders as far as a finger does without meaning to.
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 106, clientY: 54 })
    expect(onField).toHaveLength(0)
    clock += 90
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 106, clientY: 54 })
    expect(onField).toHaveLength(1)
    // The sound is 8 s long, and is laid whole from the beat the finger landed on.
    expect(onField[0]).toMatchObject({ startSec: 4, durationSec: 8 })
    // Said to be laid whole: the page asks about the loop where the sound runs past its end.
    expect(spies.onLaidWhole.mock.calls).toEqual([[onField[0].id]])
    expect(spies.onPaintStart).not.toHaveBeenCalled()
    expect(spies.onPaintEnd).toHaveBeenCalledTimes(1)
    expect(spies.onGestureStart).toHaveBeenCalledTimes(1)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('lays the stroke under a finger that stays down, once no second finger has come, and sounds the brush', () => {
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
    const { spies, surface } = field({ tool: 'paint' })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 100, clientY: 50 })
    act(() => void vi.advanceTimersByTime(249))
    expect(onField).toHaveLength(0)
    act(() => void vi.advanceTimersByTime(1))
    expect(onField).toHaveLength(1)
    expect(spies.onPaintStart).toHaveBeenCalledTimes(1)
    // From there it is the stroke a mouse would have begun at once.
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 300, clientY: 50 })
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 300, clientY: 50 })
    expect(onField[0]).toMatchObject({ startSec: 4, durationSec: 8 })
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('lays nothing for a finger the system takes back while it waits', () => {
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
    const { spies, surface } = field({ tool: 'paint' })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 100, clientY: 50 })
    fireEvent.pointerCancel(surface, { ...FINGER, clientX: 100, clientY: 50 })
    act(() => void vi.advanceTimersByTime(1000))
    expect(onField).toHaveLength(0)
    expect(spies.onGestureStart).not.toHaveBeenCalled()
  })

  it('puts the playhead where a finger taps with the select tool, when it lifts', () => {
    const { spies, surface } = field({ tool: 'select', pencil: false })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 200, clientY: 50 })
    // Not yet: it may be the first of two fingers that pinch.
    expect(spies.onSeek).not.toHaveBeenCalled()
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 200, clientY: 50 })
    expect(spies.onSeek).toHaveBeenCalledWith(8)
    // A mouse still puts it there as it presses.
    fireEvent.pointerDown(surface, { pointerType: 'mouse', pointerId: 1, button: 0, clientX: 400, clientY: 50 })
    expect(spies.onSeek).toHaveBeenLastCalledWith(16)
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
    const { spies, surface } = field({ tool: 'paint' })
    draw(surface, [100], 50)
    expect(onField[0]).toMatchObject({ startSec: 4, durationSec: 8 })
    expect(spies.onLaidWhole.mock.calls).toEqual([[onField[0].id]])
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

  it('puts back a stroke the press pulled onto the grid though the pointer went nowhere along the loop', () => {
    // Off the grid at both ends: it starts at 4.2 s and ends at 7.5 s plus a little.
    const clip = stroke({ startSec: 4.2, durationSec: 3.4 })
    field({ tool: 'select', pencil: false, initial: [clip] })
    const element = drawn(clip.id)
    // A press on its middle that slips two px down: the start goes to the beat.
    fireEvent.pointerDown(element, { pointerType: 'mouse', pointerId: 1, button: 0, clientX: 150, clientY: 70 })
    fireEvent.pointerMove(element, { pointerType: 'mouse', pointerId: 1, clientX: 150, clientY: 72 })
    expect(onField[0].startSec).toBe(4)
    fireEvent.pointerCancel(element, { pointerType: 'mouse', pointerId: 1, clientX: 150, clientY: 72 })
    expect(onField[0]).toEqual(clip)
    // The same on its end, which goes to the beat and takes the length with it.
    fireEvent.pointerDown(element, { pointerType: 'mouse', pointerId: 1, button: 0, clientX: 188, clientY: 75 })
    fireEvent.pointerMove(element, { pointerType: 'mouse', pointerId: 1, clientX: 188, clientY: 77 })
    expect(onField[0].durationSec).not.toBe(3.4)
    fireEvent.pointerCancel(element, { pointerType: 'mouse', pointerId: 1, clientX: 188, clientY: 77 })
    expect(onField[0]).toEqual(clip)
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

  it('keeps a section that was played where a finger taps it, with Paint picked', () => {
    const { spies, surface } = field({ tool: 'paint', played: [playedSection()] })
    act(penSeen)
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 220, clientY: 70 })
    clock += 120
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 220, clientY: 70 })
    expect(spies.onKeepPlayed).toHaveBeenCalledWith(3, 'keys')
    expect(spies.onSeek).not.toHaveBeenCalled()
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
    // Well after the first: landing with it, the two would be a pinch.
    clock += 400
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

// A finger that rests on a stroke asks for its menu (stroke-copy-and-chain.test.tsx). With the pencil on, a hand
// that rests there may be the one that holds the pen: once the pen comes down on the field, or the tablet takes
// the touch back, the menu it asked for is taken back and the selection is as it was.
describe('A hand that rested on a stroke until its menu was asked for', () => {
  const selected = () => screen.getByTestId('selected').textContent
  const rest = () => act(() => void vi.advanceTimersByTime(STROKE_HOLD_MS))

  /** Two strokes, `other` picked by a finger that meant it, and a hand at rest on the first for half a second. */
  function rested(tool: PaintTool = 'select', picked = true) {
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
    const clip = stroke()
    const other = stroke({ id: 'other', startSec: 20, row: 10 })
    const made = field({ initial: [clip, other], tool, menu: true, follow: true, playing: true, playheadSec: 12 })
    act(() => penSeen())
    if (picked) {
      fireEvent.pointerDown(drawn('other'), { ...FINGER, clientX: 550, clientY: 210 })
      fireEvent.pointerUp(drawn('other'), { ...FINGER, clientX: 550, clientY: 210 })
      expect(selected()).toBe('other')
      clock += 1000
    }
    fireEvent.pointerDown(drawn(clip.id), { ...PALM, clientX: 200, clientY: 70 })
    rest()
    return { ...made, clip }
  }

  it('is asked for the menu like any finger, with the stroke selected, whatever tool the pen has', () => {
    for (const tool of ['select', 'paint'] as const) {
      const { spies, clip, view } = rested(tool)
      expect(spies.onStrokeMenu, tool).toHaveBeenCalledExactlyOnceWith(clip.id, { x: 200, y: 70 }, SOMEWHERE)
      expect(selected(), tool).toBe(clip.id)
      expect(spies.onStrokeMenuTakeBack, tool).not.toHaveBeenCalled()
      view.unmount()
      vi.useRealTimers()
    }
  })

  it('has the menu taken back when the pen comes down on the field: the selection is as it was', () => {
    const { spies, surface, clip } = rested()
    fireEvent.pointerDown(surface, { ...PEN, clientX: 500, clientY: 300, pressure: 0.3 })
    expect(spies.onStrokeMenuTakeBack).toHaveBeenCalledExactlyOnceWith(clip.id)
    // The finger's pick, the hand's, the pick given back, and then the pen's own work on the field.
    expect(spies.onSelect.mock.calls.slice(0, 3)).toEqual([['other'], [clip.id], ['other']])
    expect(onField[0]).toEqual(clip)
    // The hand moving on and lifting under the pen does nothing more.
    fireEvent.pointerMove(drawn(clip.id), { ...PALM, clientX: 300, clientY: 150 })
    fireEvent.pointerUp(drawn(clip.id), { ...PALM, clientX: 300, clientY: 150 })
    expect(onField[0]).toEqual(clip)
    expect(spies.onStrokeMenuTakeBack).toHaveBeenCalledTimes(1)
    expect(spies.onStrokeMenu).toHaveBeenCalledTimes(1)
  })

  it('gives following back with the menu, when the hand\'s press was what made a followed view wait', () => {
    const { spies, surface, clip } = rested('select', false)
    expect(spies.onFollowHold).toHaveBeenCalledWith('edit')
    expect(spies.onFollowResume).not.toHaveBeenCalled()
    fireEvent.pointerDown(surface, { ...PEN, clientX: 500, clientY: 300, pressure: 0.3 })
    expect(spies.onStrokeMenuTakeBack).toHaveBeenCalledExactlyOnceWith(clip.id)
    expect(spies.onFollowResume).toHaveBeenCalledTimes(1)
    // Nothing was selected before the hand came down, and that is what was given back before the pen's own work.
    expect(spies.onSelect.mock.calls.slice(0, 2)).toEqual([[clip.id], [null]])
  })

  it('has it taken back when the tablet takes the touch back, wherever the touch is by then', () => {
    const { spies, clip } = rested()
    // Over the menu by now, which is no part of the field: the page itself hears it.
    fireEvent.pointerCancel(document.body, { ...PALM, clientX: 210, clientY: 80 })
    expect(spies.onStrokeMenuTakeBack).toHaveBeenCalledExactlyOnceWith(clip.id)
    expect(selected()).toBe('other')
    expect(onField[0]).toEqual(clip)
  })

  it('is taken back once: the tablet taking the touch back after the pen has come down does nothing more', () => {
    const { spies, surface, clip } = rested()
    fireEvent.pointerDown(surface, { ...PEN, clientX: 500, clientY: 300, pressure: 0.3 })
    const picks = spies.onSelect.mock.calls.length
    fireEvent.pointerCancel(document.body, { ...PALM, clientX: 210, clientY: 80 })
    expect(spies.onStrokeMenuTakeBack).toHaveBeenCalledExactlyOnceWith(clip.id)
    expect(spies.onSelect.mock.calls.length).toBe(picks)
  })

  it('asks for no menu while the pen is at work anywhere on the screen: a rest beside a pen on the toolbar is its hand', () => {
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
    const clip = stroke()
    const { spies } = field({ initial: [clip], tool: 'select', menu: true })
    act(() => penSeen())
    // The hand settles on a stroke while the pen hovers, and then the pen presses a cell of the toolbar.
    fireEvent.pointerDown(drawn(clip.id), { ...PALM, clientX: 200, clientY: 70 })
    act(() => void vi.advanceTimersByTime(200))
    act(() => penWatch.note({ type: 'pointerdown', ...PEN }, clock))
    rest()
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
    expect(spies.onStrokeMenuTakeBack).not.toHaveBeenCalled()
    // It holds the stroke as it did before there was a long press: a pen on the field takes that back.
    expect(selected()).toBe(clip.id)
  })

  it('with two touches of one hand, the first with the menu and the second on another stroke, gives back what was there before the first', () => {
    const SECOND = { ...PALM, pointerId: 23 }
    for (const how of ['pen', 'cancel'] as const) {
      const { spies, surface, clip, view } = rested('select', false)
      clock += 1000
      fireEvent.pointerDown(drawn('other'), { ...SECOND, clientX: 550, clientY: 210 })
      expect(selected(), how).toBe('other')
      if (how === 'pen') {
        fireEvent.pointerDown(surface, { ...PEN, clientX: 500, clientY: 300, pressure: 0.3 })
      } else {
        fireEvent.pointerCancel(document.body, { ...PALM, clientX: 210, clientY: 80 })
        fireEvent.pointerCancel(drawn('other'), { ...SECOND, clientX: 550, clientY: 210 })
      }
      expect(spies.onStrokeMenuTakeBack, how).toHaveBeenCalledExactlyOnceWith(clip.id)
      // The first's pick, the second's, and then nothing selected, as before either; following goes on once.
      expect(spies.onSelect.mock.calls.slice(0, 3), how).toEqual([[clip.id], ['other'], [null]])
      expect(spies.onFollowResume, how).toHaveBeenCalledTimes(1)
      view.unmount()
      vi.useRealTimers()
    }
  })

  it('gives back only its own selection: a stroke a finger has picked since stays picked', () => {
    const { spies, clip } = rested()
    clock += 1000
    fireEvent.pointerDown(drawn('other'), { ...FINGER, clientX: 550, clientY: 210 })
    fireEvent.pointerUp(drawn('other'), { ...FINGER, clientX: 550, clientY: 210 })
    expect(selected()).toBe('other')
    const picks = spies.onSelect.mock.calls.length
    fireEvent.pointerCancel(document.body, { ...PALM, clientX: 210, clientY: 80 })
    expect(spies.onStrokeMenuTakeBack).toHaveBeenCalledExactlyOnceWith(clip.id)
    expect(spies.onSelect.mock.calls.length).toBe(picks)
    expect(selected()).toBe('other')
  })

  it('keeps its menu once it has lifted: it was a finger, and a pen that comes down later takes nothing back', () => {
    const { spies, surface, clip } = rested()
    fireEvent.pointerUp(document.body, { ...PALM, clientX: 210, clientY: 80 })
    expect(selected()).toBe(clip.id)
    clock += 2000
    fireEvent.pointerDown(surface, { ...PEN, clientX: 500, clientY: 300, pressure: 0.3 })
    fireEvent.pointerUp(surface, { ...PEN, clientX: 500, clientY: 300, pressure: 0 })
    expect(spies.onStrokeMenuTakeBack).not.toHaveBeenCalled()
    expect(spies.onSelect).not.toHaveBeenCalledWith('other', expect.anything())
    expect(spies.onSelect.mock.calls.filter(([id]) => id === 'other')).toHaveLength(1)
  })

  it('takes nothing back for a hand that only held the stroke: that one goes back as it always did', () => {
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
    const clip = stroke()
    const { spies, surface } = field({ initial: [clip], menu: true })
    act(() => penSeen())
    fireEvent.pointerDown(drawn(clip.id), { ...PALM, clientX: 200, clientY: 70 })
    act(() => void vi.advanceTimersByTime(STROKE_HOLD_MS - 1))
    fireEvent.pointerDown(surface, { ...PEN, clientX: 500, clientY: 300, pressure: 0.3 })
    rest()
    expect(spies.onStrokeMenu).not.toHaveBeenCalled()
    expect(spies.onStrokeMenuTakeBack).not.toHaveBeenCalled()
    expect(selected()).not.toBe(clip.id)
  })
})

describe('Two fingers', () => {
  const view = () => screen.getByTestId('timeline-view')
  const zoomed = () => Number(view().dataset.zoom)

  /** Two fingers down together on the open field, at one height. */
  function land(surface: HTMLElement, a: number, b: number, y = 100) {
    fireEvent.pointerDown(surface, { ...FINGER, clientX: a, clientY: y })
    clock += 40
    fireEvent.pointerDown(surface, { ...PALM, clientX: b, clientY: y })
  }

  /** Both moved, one after the other as a tablet reports them, and the frame that shows it. */
  function spread(surface: HTMLElement, a: number, b: number, y = 100) {
    clock += 16
    fireEvent.pointerMove(surface, { ...FINGER, clientX: a, clientY: y })
    fireEvent.pointerMove(surface, { ...PALM, clientX: b, clientY: y })
    frame()
  }

  function lift(surface: HTMLElement, a: number, b: number, y = 100) {
    fireEvent.pointerUp(surface, { ...FINGER, clientX: a, clientY: y })
    fireEvent.pointerUp(surface, { ...PALM, clientX: b, clientY: y })
  }

  it('pinch the loop in around the place between them, and out again', () => {
    const { spies, surface } = field({ pencil: false })
    // Second 16 of the loop is between them.
    land(surface, 300, 500)
    spread(surface, 200, 600)
    expect(zoomed()).toBe(2)
    // It still is: the loop is 1600 px wide now, and second 16 is in the middle of the pane.
    expect(scrolled()).toBe(400)
    spread(surface, 350, 450)
    expect(zoomed()).toBe(1)
    expect(scrolled()).toBe(0)
    lift(surface, 350, 450)
    expect(spies.onSeek).not.toHaveBeenCalled()
    expect(spies.onSelect).not.toHaveBeenCalled()
    expect(spies.onGestureStart).not.toHaveBeenCalled()
  })

  it('are drawn once for a frame, at the place the last of its moves left them', () => {
    const { surface } = field({ pencil: false })
    land(surface, 300, 500)
    clock += 8
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 250, clientY: 100 })
    fireEvent.pointerMove(surface, { ...PALM, clientX: 550, clientY: 100 })
    // Heard, and nothing drawn of it: the frame has not come.
    expect(zoomed()).toBe(1)
    clock += 8
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 200, clientY: 100 })
    fireEvent.pointerMove(surface, { ...PALM, clientX: 600, clientY: 100 })
    expect(zoomed()).toBe(1)
    frame()
    // One step, from where the loop was to where the fingers are now, and none on the way.
    expect(zoomsDrawn).toEqual([1, 2])
    expect(scrolled()).toBe(400)
    // A frame with nothing new from them draws nothing again.
    frame()
    expect(zoomsDrawn).toEqual([1, 2])
  })

  it('keep the place between them when the pinch leaves the playhead at the very edge of the pane', () => {
    // Following is on, and pinched in the playhead stands a fraction of a pixel short of the pane's right edge.
    const { spies, surface } = field({ pencil: false, follow: true, playheadSec: 23.992 })
    land(surface, 300, 500)
    // Opened a little at a time, so the place between them never moves: this is a pinch on the spot.
    for (let step = 10; step <= 100; step += 10) spread(surface, 300 - step, 500 + step)
    expect(zoomed()).toBe(2)
    // Following draws that playhead on the pixel past the edge, and would go to it: it waits instead.
    expect(scrolled()).toBe(400)
    expect(spies.onFollowHold).toHaveBeenCalledWith('scroll')
    lift(surface, 200, 600)
    expect(scrolled()).toBe(400)
  })

  it('spread wide on the spot in one frame while the piece plays and is followed: following goes on, about the playhead', () => {
    // The playhead is at second 12; the fingers are about second 16.
    const { spies, surface } = field({ pencil: false, follow: true, playing: true, playheadSec: 12 })
    land(surface, 300, 500)
    // Each tells of its move in turn. After the first alone the place between them is 50 px to the left:
    // read then, they were a hand moving along. Read at the frame, they are where they were, twice as far apart.
    spread(surface, 200, 600)
    expect(zoomed()).toBe(2)
    expect(spies.onFollowHold).not.toHaveBeenCalled()
    // The view is still the playhead's, which following holds in the middle of the pane (600 px along, less 400):
    // held by the fingers, second 16 would be there (400).
    expect(scrolled()).toBe(200)
    lift(surface, 200, 600)
    expect(spies.onFollowHold).not.toHaveBeenCalled()
  })

  it('that land on a stroke while the piece plays and is followed give following back with the stroke', () => {
    const clip = stroke()
    const { spies, surface } = field({ pencil: false, follow: true, playing: true, playheadSec: 12, initial: [clip] })
    // The first comes down on the stroke and takes hold of it: following waits, as for any edit while it plays.
    fireEvent.pointerDown(drawn(clip.id), { ...FINGER, clientX: 300, clientY: 100 })
    expect(spies.onFollowHold).toHaveBeenCalledWith('edit')
    expect(screen.getByTestId('selected').textContent).toBe(clip.id)
    // The second makes the two a pinch: the stroke is let go as it was, and following is as it was.
    clock += 40
    fireEvent.pointerDown(drawn(clip.id), { ...PALM, clientX: 500, clientY: 100 })
    expect(screen.getByTestId('selected').textContent).toBe('')
    expect(spies.onFollowResume).toHaveBeenCalledTimes(1)
    // So the spread is about the playhead, as on the open field, and nothing makes following wait again.
    spread(surface, 200, 600)
    expect(zoomed()).toBe(2)
    expect(scrolled()).toBe(200)
    lift(surface, 200, 600)
    expect(spies.onFollowHold).toHaveBeenCalledTimes(1)
    expect(onField[0]).toEqual(clip)
  })

  it('that land on a stroke give no following back that the first of them did not take', () => {
    const clip = stroke()
    // Stopped, a press on a stroke makes nothing wait; and following that already waits is not this press's to give back.
    for (const playing of [false, true]) {
      const { spies, view: page } = field({ pencil: false, follow: !playing, playing, initial: [clip] })
      fireEvent.pointerDown(drawn(clip.id), { ...FINGER, clientX: 300, clientY: 100 })
      clock += 40
      fireEvent.pointerDown(drawn(clip.id), { ...PALM, clientX: 500, clientY: 100 })
      expect(screen.getByTestId('selected').textContent).toBe('')
      expect(spies.onFollowResume).not.toHaveBeenCalled()
      page.unmount()
    }
  })

  it('that land with the eraser or the Sketch tool picked give following back with what the first had begun', () => {
    // Neither tool waits to see whether a finger is alone: its press makes following wait at once.
    for (const tool of ['erase', 'sketch'] as const) {
      const { spies, surface, view: page } = field({ tool, pencil: false, follow: true, playing: true, playheadSec: 12 })
      fireEvent.pointerDown(surface, { ...FINGER, clientX: 300, clientY: 100 })
      expect(spies.onFollowHold).toHaveBeenCalledWith('edit')
      // The second makes the two a pinch: what the first began is taken back, and following is as it was.
      clock += 40
      fireEvent.pointerDown(surface, { ...PALM, clientX: 500, clientY: 100 })
      expect(spies.onFollowResume).toHaveBeenCalledTimes(1)
      // So the spread is about the playhead, as it is with the brush, and nothing makes following wait again.
      spread(surface, 200, 600)
      expect(zoomed()).toBe(2)
      expect(scrolled()).toBe(200)
      lift(surface, 200, 600)
      expect(spies.onFollowHold).toHaveBeenCalledTimes(1)
      expect(spies.onErase).not.toHaveBeenCalled()
      page.unmount()
    }
  })

  it('give following back with the paint of a finger that was on its way before the second landed', () => {
    const { spies, surface } = field({ tool: 'paint', pencil: false, follow: true, playing: true, playheadSec: 12 })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 300, clientY: 100 })
    // Waiting to see whether it is alone, it has made nothing wait yet.
    expect(spies.onFollowHold).not.toHaveBeenCalled()
    // It moves off before the second lands: its stroke is laid, and following waits for the edit.
    clock += 20
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 330, clientY: 100 })
    expect(spies.onClipAdd).toHaveBeenCalledTimes(1)
    expect(spies.onFollowHold).toHaveBeenCalledWith('edit')
    clock += 20
    fireEvent.pointerDown(surface, { ...PALM, clientX: 500, clientY: 100 })
    // The stroke goes as if it had not been painted, and following is as it was.
    expect(onField).toEqual([])
    expect(spies.onFollowResume).toHaveBeenCalledTimes(1)
  })

  it('that land with the eraser picked give no following back that the first of them did not take', () => {
    // Stopped, an edit makes nothing wait; and following that already waits is not this press's to give back.
    for (const playing of [false, true]) {
      const { spies, surface, view: page } = field({ tool: 'erase', pencil: false, follow: !playing, playing })
      land(surface, 300, 500)
      expect(spies.onFollowResume).not.toHaveBeenCalled()
      page.unmount()
    }
  })

  it('are read as they lift, when no frame came since they moved', () => {
    const { surface } = field({ pencil: false })
    land(surface, 300, 500)
    clock += 16
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 200, clientY: 100 })
    fireEvent.pointerMove(surface, { ...PALM, clientX: 600, clientY: 100 })
    lift(surface, 200, 600)
    expect(zoomed()).toBe(1)
    // Where they were when they lifted is what the next frame draws.
    frame()
    expect(zoomed()).toBe(2)
    expect(scrolled()).toBe(400)
  })

  it('carry the loop along when they move together, and following waits', () => {
    const { spies, surface } = field({ zoom: 2 })
    act(penSeen)
    // Second 8 of the loop is between them, 400 px into a loop of 1600.
    land(surface, 300, 500)
    spread(surface, 200, 400)
    expect(zoomed()).toBe(2)
    expect(scrolled()).toBe(100)
    expect(spies.onFollowHold).toHaveBeenCalledWith('scroll')
    spread(surface, 100, 300)
    expect(scrolled()).toBe(200)
    lift(surface, 100, 300)
    expect(spies.onSeek).not.toHaveBeenCalled()
  })

  it('take back the stroke the first of them had begun to paint', () => {
    const { spies, surface } = field({ tool: 'paint', pencil: false })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 300, clientY: 100 })
    clock += 60
    // It had gone far enough to begin its stroke before the second came down.
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 320, clientY: 100 })
    expect(onField).toHaveLength(1)
    fireEvent.pointerDown(surface, { ...PALM, clientX: 520, clientY: 100 })
    expect(onField).toHaveLength(0)
    expect(spies.onPaintEnd).toHaveBeenCalledTimes(1)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
    spread(surface, 220, 620)
    expect(zoomed()).toBe(2)
    lift(surface, 220, 620)
    expect(onField).toHaveLength(0)
    expect(spies.onClipAdd).toHaveBeenCalledTimes(1)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('let go of the stroke the first of them had taken hold of, with what was selected before', () => {
    const clip = stroke()
    const other = stroke({ id: 'other', startSec: 20, row: 10 })
    const { spies, surface } = field({ pencil: false, initial: [clip, other] })
    fireEvent.pointerDown(drawn('other'), { ...FINGER, clientX: 550, clientY: 210 })
    fireEvent.pointerUp(drawn('other'), { ...FINGER, clientX: 550, clientY: 210 })
    expect(screen.getByTestId('selected').textContent).toBe('other')
    clock += 1000
    fireEvent.pointerDown(drawn(clip.id), { ...FINGER, clientX: 200, clientY: 90 })
    clock += 30
    fireEvent.pointerMove(drawn(clip.id), { ...FINGER, clientX: 230, clientY: 90 })
    expect(onField[0].startSec).not.toBe(4)
    fireEvent.pointerDown(surface, { ...PALM, clientX: 430, clientY: 300 })
    expect(onField[0]).toEqual(clip)
    expect(screen.getByTestId('selected').textContent).toBe('other')
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(spies.onGestureStart.mock.calls.length)
    // The stroke stays where it is while the two of them move.
    fireEvent.pointerMove(drawn(clip.id), { ...FINGER, clientX: 130, clientY: 90 })
    fireEvent.pointerMove(surface, { ...PALM, clientX: 530, clientY: 300 })
    frame()
    expect(onField[0]).toEqual(clip)
    expect(zoomed()).toBeGreaterThan(1)
  })

  it('are no pinch for a hand that is laid on the field and does not move', () => {
    const { spies, surface } = field()
    act(penSeen)
    land(surface, 300, 500)
    spread(surface, 303, 497)
    spread(surface, 298, 503)
    expect(zoomed()).toBe(1)
    lift(surface, 298, 503)
    expect(spies.onSeek).not.toHaveBeenCalled()
    expect(spies.onSelect).not.toHaveBeenCalled()
  })

  it('are no pinch when the second lands well after the first: that one keeps what it is doing', () => {
    const { surface } = field({ tool: 'paint', pencil: false })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 300, clientY: 100 })
    clock += 400
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 350, clientY: 100 })
    fireEvent.pointerDown(surface, { ...PALM, clientX: 550, clientY: 100 })
    fireEvent.pointerMove(surface, { ...PALM, clientX: 700, clientY: 100 })
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 400, clientY: 100 })
    fireEvent.pointerUp(surface, { ...PALM, clientX: 700, clientY: 100 })
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 400, clientY: 100 })
    expect(zoomed()).toBe(1)
    expect(onField).toHaveLength(1)
    expect(onField[0]).toMatchObject({ startSec: 12, durationSec: 4 })
  })

  it('leave the one that stays down with nothing to do until it lifts, and a third none at all', () => {
    const { spies, surface } = field({ tool: 'paint', pencil: false })
    land(surface, 300, 500)
    spread(surface, 200, 600)
    // A third finger joins: it is not heard.
    fireEvent.pointerDown(surface, { pointerType: 'touch', pointerId: 23, button: 0, clientX: 700, clientY: 300 })
    fireEvent.pointerMove(surface, { pointerType: 'touch', pointerId: 23, button: 0, clientX: 760, clientY: 300 })
    fireEvent.pointerUp(surface, { pointerType: 'touch', pointerId: 23, button: 0, clientX: 760, clientY: 300 })
    expect(zoomed()).toBe(2)
    fireEvent.pointerUp(surface, { ...PALM, clientX: 600, clientY: 100 })
    // The other moves on alone: no zoom, and no paint.
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 100, clientY: 100 })
    expect(zoomed()).toBe(2)
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 100, clientY: 100 })
    // The first finger had laid nothing when the second joined it, and neither lays anything after.
    expect(spies.onClipAdd).not.toHaveBeenCalled()
    expect(spies.onGestureStart).not.toHaveBeenCalled()
    expect(onField).toHaveLength(0)
    // They moved: it was no tap.
    expect(spies.onFingerTap).not.toHaveBeenCalled()
    // The next finger paints as it always did.
    clock += 1000
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 100, clientY: 100 })
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 150, clientY: 100 })
    expect(spies.onClipAdd).toHaveBeenCalledTimes(1)
    expect(onField).toHaveLength(1)
  })

  it('pinch again when a finger comes back beside the one that stayed down', () => {
    const { surface } = field({ pencil: false })
    land(surface, 300, 500)
    spread(surface, 200, 600)
    expect(zoomed()).toBe(2)
    fireEvent.pointerUp(surface, { ...PALM, clientX: 600, clientY: 100 })
    clock += 2000
    fireEvent.pointerDown(surface, { ...PALM, clientX: 600, clientY: 100 })
    spread(surface, 300, 500)
    expect(zoomed()).toBe(1)
  })

  it('give the view back when the pen comes down: they were the hand that holds it', () => {
    const { surface } = field({ tool: 'select' })
    act(penSeen)
    land(surface, 500, 700, 400)
    spread(surface, 400, 800, 400)
    expect(zoomed()).toBe(2)
    draw(surface, [100, 150, 200], 50)
    expect(zoomed()).toBe(1)
    expect(scrolled()).toBe(0)
    // The pen painted on the loop as it was before the hand came down.
    expect(onField).toHaveLength(1)
    expect(onField[0]).toMatchObject({ startSec: 4, durationSec: 4 })
    // And the hand, still down, moves nothing.
    spread(surface, 300, 900, 400)
    expect(zoomed()).toBe(1)
  })

  it('give the view back to a pen that comes down before the frame of their last move: that step is never drawn', () => {
    const { surface } = field({ tool: 'select' })
    act(penSeen)
    land(surface, 500, 700, 400)
    spread(surface, 400, 800, 400)
    expect(zoomed()).toBe(2)
    // Further apart, and the pen is down before a frame has shown it.
    clock += 8
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 300, clientY: 400 })
    fireEvent.pointerMove(surface, { ...PALM, clientX: 900, clientY: 400 })
    draw(surface, [100, 150, 200], 50)
    expect(zoomed()).toBe(1)
    expect(scrolled()).toBe(0)
    frame()
    expect(zoomsDrawn).toEqual([1, 2, 1])
    expect(scrolled()).toBe(0)
    expect(onField[0]).toMatchObject({ startSec: 4, durationSec: 4 })
  })

  it('are still the palm once the pen has lifted: the one left down makes no pinch with the next finger', () => {
    const clip = stroke()
    const { spies, surface } = field({ tool: 'select', initial: [clip] })
    act(penSeen)
    land(surface, 500, 700, 400)
    spread(surface, 400, 800, 400)
    expect(zoomed()).toBe(2)
    draw(surface, [500, 550, 600], 300)
    expect(zoomed()).toBe(1)
    // One part of the hand lifts, the other stays where it rests.
    fireEvent.pointerUp(surface, { ...PALM, clientX: 800, clientY: 400 })
    clock += PALM_AFTER_PEN_MS + 500
    // The other hand taps a stroke: it is selected, and not swallowed as half of a pinch.
    const tap = { pointerType: 'touch', pointerId: 31, button: 0, buttons: 1 }
    fireEvent.pointerDown(drawn(clip.id), { ...tap, clientX: 200, clientY: 90 })
    fireEvent.pointerUp(drawn(clip.id), { ...tap, clientX: 200, clientY: 90 })
    expect(spies.onSelect).toHaveBeenLastCalledWith(clip.id)
    // And the palm, moving where it rests, still moves nothing.
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 300, clientY: 400 })
    expect(zoomed()).toBe(1)
    expect(scrolled()).toBe(0)
  })

  it('are the palm, and no pinch, while the pen is on the screen', () => {
    const { surface } = field({ tool: 'select' })
    act(penSeen)
    draw(surface, [100, 150], 50, { lift: false })
    land(surface, 500, 700, 400)
    spread(surface, 400, 800, 400)
    expect(zoomed()).toBe(1)
    lift(surface, 400, 800, 400)
    fireEvent.pointerUp(surface, { ...PEN, clientX: 150, clientY: 50, pressure: 0 })
    expect(onField).toHaveLength(1)
  })
})

describe('Fingers tapped together', () => {
  const view = () => screen.getByTestId('timeline-view')
  const THIRD = { pointerType: 'touch', pointerId: 23, button: 0, buttons: 1 }

  /** Two fingers down on the open field, one a moment after the other. */
  function land(surface: HTMLElement, a = 300, b = 380, y = 100) {
    fireEvent.pointerDown(surface, { ...FINGER, clientX: a, clientY: y })
    clock += 30
    fireEvent.pointerDown(surface, { ...PALM, clientX: b, clientY: y })
  }

  /** Both up again, a moment later and one after the other. */
  function lift(surface: HTMLElement, a = 300, b = 380, y = 100, afterMs = 80) {
    clock += afterMs
    fireEvent.pointerUp(surface, { ...FINGER, clientX: a, clientY: y })
    clock += 10
    fireEvent.pointerUp(surface, { ...PALM, clientX: b, clientY: y })
  }

  it('undo with two, and leave the field as it was', () => {
    for (const tool of ['paint', 'select', 'erase', 'sketch'] as const) {
      const { spies, surface } = field({ tool, pencil: false })
      land(surface)
      expect(spies.onFingerTap).not.toHaveBeenCalled()
      lift(surface)
      expect(spies.onFingerTap, tool).toHaveBeenCalledTimes(1)
      expect(spies.onFingerTap, tool).toHaveBeenLastCalledWith('undo')
      // Neither finger painted, erased, selected or put the playhead anywhere, and the view is where it was.
      expect(spies.onClipAdd, tool).not.toHaveBeenCalled()
      expect(spies.onGestureStart, tool).not.toHaveBeenCalled()
      expect(spies.onErase, tool).not.toHaveBeenCalled()
      expect(spies.onSeek, tool).not.toHaveBeenCalled()
      expect(spies.onSelect, tool).not.toHaveBeenCalled()
      expect(spies.onPaintStart, tool).not.toHaveBeenCalled()
      expect(Number(view().dataset.zoom)).toBe(1)
      cleanup()
    }
  })

  it('redo with three', () => {
    const { spies, surface } = field({ tool: 'paint', pencil: false })
    land(surface)
    clock += 30
    fireEvent.pointerDown(surface, { ...THIRD, clientX: 460, clientY: 100 })
    clock += 80
    fireEvent.pointerUp(surface, { ...THIRD, clientX: 460, clientY: 100 })
    expect(spies.onFingerTap).not.toHaveBeenCalled()
    lift(surface, 300, 380, 100, 0)
    expect(spies.onFingerTap).toHaveBeenCalledTimes(1)
    expect(spies.onFingerTap).toHaveBeenLastCalledWith('redo')
    expect(spies.onClipAdd).not.toHaveBeenCalled()
  })

  it('undo each time they tap, and paint again with one finger straight after', () => {
    const { spies, surface } = field({ tool: 'paint', pencil: false })
    land(surface)
    lift(surface)
    clock += 200
    land(surface)
    lift(surface)
    expect(spies.onFingerTap).toHaveBeenCalledTimes(2)
    clock += 200
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 100, clientY: 50 })
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 100, clientY: 50 })
    expect(onField).toHaveLength(1)
    expect(spies.onFingerTap).toHaveBeenCalledTimes(2)
  })

  it('on a stroke, with the select tool: it stays where it is, and what was selected stays selected', () => {
    const clip = stroke()
    const { spies, surface } = field({ pencil: false, initial: [clip] })
    fireEvent.pointerDown(drawn(clip.id), { ...FINGER, clientX: 200, clientY: 90 })
    clock += 30
    fireEvent.pointerDown(surface, { ...PALM, clientX: 500, clientY: 300 })
    clock += 80
    fireEvent.pointerUp(drawn(clip.id), { ...FINGER, clientX: 200, clientY: 90 })
    fireEvent.pointerUp(surface, { ...PALM, clientX: 500, clientY: 300 })
    expect(spies.onFingerTap).toHaveBeenLastCalledWith('undo')
    expect(onField[0]).toEqual(clip)
    expect(screen.getByTestId('selected').textContent).toBe('')
  })

  it('on a stroke, with the automate tool: no point is added to its line', () => {
    const clip = stroke()
    const { spies, surface } = field({ tool: 'automate', pencil: false, initial: [clip] })
    fireEvent.pointerDown(drawn(clip.id), { ...FINGER, clientX: 200, clientY: 90 })
    clock += 30
    fireEvent.pointerDown(surface, { ...PALM, clientX: 500, clientY: 300 })
    clock += 80
    fireEvent.pointerUp(drawn(clip.id), { ...FINGER, clientX: 200, clientY: 90 })
    fireEvent.pointerUp(surface, { ...PALM, clientX: 500, clientY: 300 })
    expect(spies.onFingerTap).toHaveBeenLastCalledWith('undo')
    expect(onField[0]).toEqual(clip)
    expect(spies.onGestureStart).not.toHaveBeenCalled()
    // One finger alone adds the point when it lifts, as a mouse does when it presses.
    clock += 500
    fireEvent.pointerDown(drawn(clip.id), { ...FINGER, clientX: 200, clientY: 90 })
    fireEvent.pointerUp(drawn(clip.id), { ...FINGER, clientX: 200, clientY: 90 })
    expect(onField[0].automation).toHaveLength(1)
    expect(spies.onGestureStart).toHaveBeenCalledTimes(1)
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('are no tap when they move: that is a pinch, or a hand going somewhere', () => {
    const { spies, surface } = field({ tool: 'paint', pencil: false })
    // Apart: the loop is zoomed, and nothing is undone.
    land(surface, 300, 500)
    clock += 16
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 200, clientY: 100 })
    fireEvent.pointerMove(surface, { ...PALM, clientX: 600, clientY: 100 })
    frame()
    lift(surface, 200, 600)
    expect(Number(view().dataset.zoom)).toBe(2)
    // Down the field together, which moves nothing: no tap either.
    clock += 500
    land(surface)
    clock += 16
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 300, clientY: 160 })
    fireEvent.pointerMove(surface, { ...PALM, clientX: 380, clientY: 160 })
    lift(surface, 300, 380, 160)
    expect(spies.onFingerTap).not.toHaveBeenCalled()
    expect(onField).toHaveLength(0)
  })

  it('are no tap when they stay: a hand laid on the field', () => {
    const { spies, surface } = field({ tool: 'paint', pencil: false })
    land(surface)
    lift(surface, 300, 380, 100, 500)
    expect(spies.onFingerTap).not.toHaveBeenCalled()
  })

  it('are no tap when the second lands well after the first', () => {
    const { spies, surface } = field({ tool: 'select', pencil: false })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 300, clientY: 100 })
    clock += 300
    fireEvent.pointerDown(surface, { ...PALM, clientX: 380, clientY: 100 })
    clock += 40
    fireEvent.pointerUp(surface, { ...PALM, clientX: 380, clientY: 100 })
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 300, clientY: 100 })
    expect(spies.onFingerTap).not.toHaveBeenCalled()
  })

  it('are no tap with four, or when one is taken back by the system', () => {
    const { spies, surface } = field({ tool: 'paint', pencil: false })
    land(surface)
    fireEvent.pointerDown(surface, { ...THIRD, clientX: 460, clientY: 100 })
    fireEvent.pointerDown(surface, { ...THIRD, pointerId: 24, clientX: 540, clientY: 100 })
    clock += 60
    fireEvent.pointerUp(surface, { ...THIRD, pointerId: 24, clientX: 540, clientY: 100 })
    fireEvent.pointerUp(surface, { ...THIRD, clientX: 460, clientY: 100 })
    lift(surface, 300, 380, 100, 0)
    expect(spies.onFingerTap).not.toHaveBeenCalled()
    clock += 500
    land(surface)
    clock += 60
    fireEvent.pointerCancel(surface, { ...FINGER, clientX: 300, clientY: 100 })
    fireEvent.pointerUp(surface, { ...PALM, clientX: 380, clientY: 100 })
    expect(spies.onFingerTap).not.toHaveBeenCalled()
  })

  it('are the hand that holds the pen, and no tap, while the pen is at work or just was', () => {
    const { spies, surface } = field({ tool: 'select' })
    act(penSeen)
    draw(surface, [100, 150], 50, { lift: false })
    land(surface, 500, 580, 400)
    lift(surface, 500, 580, 400)
    fireEvent.pointerUp(surface, { ...PEN, clientX: 150, clientY: 50, pressure: 0 })
    // Straight after the pen has lifted, too.
    clock += PALM_AFTER_PEN_MS - 100
    land(surface, 500, 580, 400)
    lift(surface, 500, 580, 400, 20)
    expect(spies.onFingerTap).not.toHaveBeenCalled()
    // With the pen away, the other hand taps and it is heard.
    clock += PALM_AFTER_PEN_MS + 500
    land(surface, 500, 580, 400)
    lift(surface, 500, 580, 400)
    expect(spies.onFingerTap).toHaveBeenCalledTimes(1)
  })

  it('are no tap when the pen comes down between them landing and lifting', () => {
    const { spies, surface } = field({ tool: 'select' })
    act(penSeen)
    land(surface, 500, 580, 400)
    clock += 20
    fireEvent.pointerDown(surface, { ...PEN, clientX: 100, clientY: 50, pressure: 0.3 })
    lift(surface, 500, 580, 400, 20)
    fireEvent.pointerUp(surface, { ...PEN, clientX: 100, clientY: 50, pressure: 0 })
    expect(spies.onFingerTap).not.toHaveBeenCalled()
  })
})

describe('One finger on the open field', () => {
  const view = () => screen.getByTestId('timeline-view')

  it('carries the loop along when it is zoomed in, and is no tap', () => {
    const { spies, surface } = field({ zoom: 2 })
    act(penSeen)
    act(() => {
      view().scrollLeft = 300
    })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 400, clientY: 300 })
    clock += 30
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 380, clientY: 300 })
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 300, clientY: 300 })
    // From where it began to carry it: 80 px to the left, so the loop is 80 px further along.
    expect(scrolled()).toBe(380)
    expect(spies.onFollowHold).toHaveBeenCalledWith('scroll')
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 340, clientY: 300 })
    expect(scrolled()).toBe(340)
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 340, clientY: 300 })
    expect(spies.onSeek).not.toHaveBeenCalled()
    expect(spies.onSelect).not.toHaveBeenCalled()
  })

  it('does the same with the select tool where no pen has been seen', () => {
    const { surface } = field({ zoom: 4, pencil: false })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 400, clientY: 300 })
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 380, clientY: 300 })
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 180, clientY: 300 })
    expect(scrolled()).toBe(200)
  })

  it('has nowhere to carry a loop that is all in the pane', () => {
    const { spies, surface } = field({ pencil: false })
    fireEvent.pointerDown(surface, { ...FINGER, clientX: 400, clientY: 300 })
    fireEvent.pointerMove(surface, { ...FINGER, clientX: 200, clientY: 300 })
    fireEvent.pointerUp(surface, { ...FINGER, clientX: 200, clientY: 300 })
    expect(scrolled()).toBe(0)
    expect(spies.onFollowHold).not.toHaveBeenCalled()
    expect(spies.onSeek).not.toHaveBeenCalled()
  })

  it('stops carrying it when the pen comes down', () => {
    const { surface } = field({ zoom: 2 })
    act(penSeen)
    fireEvent.pointerDown(surface, { ...PALM, clientX: 600, clientY: 400 })
    fireEvent.pointerMove(surface, { ...PALM, clientX: 580, clientY: 400 })
    fireEvent.pointerMove(surface, { ...PALM, clientX: 500, clientY: 400 })
    expect(scrolled()).toBe(80)
    draw(surface, [100, 150], 50, { lift: false })
    fireEvent.pointerMove(surface, { ...PALM, clientX: 300, clientY: 400 })
    expect(scrolled()).toBe(80)
  })
})

describe('A finger on a stroke', () => {
  it('moves a stroke that is not selected by its end, where a mouse would trim it', () => {
    const clip = stroke()
    field({ pencil: false, initial: [clip] })
    // 4 px inside the stroke's right end.
    fireEvent.pointerDown(drawn(clip.id), { ...FINGER, clientX: 296, clientY: 90 })
    fireEvent.pointerMove(drawn(clip.id), { ...FINGER, clientX: 346, clientY: 90 })
    fireEvent.pointerUp(drawn(clip.id), { ...FINGER, clientX: 346, clientY: 90 })
    expect(onField[0]).toMatchObject({ startSec: 6, durationSec: 8 })
  })

  it('trims the selected stroke from further inside its end than a mouse reaches', () => {
    const clip = stroke()
    field({ pencil: false, initial: [clip] })
    const element = drawn(clip.id)
    // A tap selects it.
    fireEvent.pointerDown(element, { ...FINGER, clientX: 200, clientY: 90 })
    fireEvent.pointerUp(element, { ...FINGER, clientX: 200, clientY: 90 })
    expect(screen.getByTestId('selected').textContent).toBe(clip.id)
    clock += 1000
    // 15 px inside the right end: past the 10 px a mouse has, within a finger's 18.
    fireEvent.pointerDown(element, { ...FINGER, clientX: 285, clientY: 90 })
    fireEvent.pointerMove(element, { ...FINGER, clientX: 235, clientY: 90 })
    fireEvent.pointerUp(element, { ...FINGER, clientX: 235, clientY: 90 })
    expect(onField[0]).toMatchObject({ startSec: 4, durationSec: 6 })
    // A mouse there moves the stroke.
    const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }
    const at = onField[0].startSec * PX_PER_SEC + onField[0].durationSec * PX_PER_SEC - 15
    fireEvent.pointerDown(element, { ...MOUSE, clientX: at, clientY: 90 })
    fireEvent.pointerMove(element, { ...MOUSE, clientX: at + 50, clientY: 90 })
    fireEvent.pointerUp(element, { ...MOUSE, clientX: at + 50, clientY: 90 })
    expect(onField[0]).toMatchObject({ startSec: 6, durationSec: 6 })
  })
})

describe('A stroke held while the loop moves under it', () => {
  const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }
  const view = () => screen.getByTestId('timeline-view')
  /** The second of the loop that is under a place on the screen, as the field is drawn now. */
  const secondAt = (clientX: number) => (clientX + scrolled()) / (PX_PER_SEC * zoomNow)
  /** Ctrl and the wheel, and the frame that draws the zoom they asked for. */
  function zoomWithWheel(at: { deltaY: number; clientX: number; clientY: number }) {
    fireEvent.wheel(view(), { ...at, ctrlKey: true })
    frame()
  }

  it('stays under the pointer when the wheel carries the loop along', () => {
    const clip = stroke()
    // Zoomed in twice the stroke is drawn from 200 to 600 px: it is taken hold of 2 s in.
    field({ pencil: false, initial: [clip], zoom: 2 })
    fireEvent.pointerDown(drawn(clip.id), { ...MOUSE, clientX: 300, clientY: 90 })
    fireEvent.pointerMove(drawn(clip.id), { ...MOUSE, clientX: 400, clientY: 90 })
    expect(onField[0].startSec).toBe(6)
    // The wheel moves the loop 200 px along, 4 s of it, with the button still down.
    fireEvent.wheel(view(), { deltaY: 200 })
    expect(scrolled()).toBe(200)
    expect(secondAt(400)).toBe(12)
    // The hand moves a hair, and the stroke is under it: 2 s of it before the pointer.
    fireEvent.pointerMove(drawn(clip.id), { ...MOUSE, clientX: 401, clientY: 90 })
    expect(onField[0].startSec).toBe(10)
    fireEvent.pointerUp(drawn(clip.id), { ...MOUSE, buttons: 0, clientX: 401, clientY: 90 })
    expect(onField[0]).toMatchObject({ startSec: 10, durationSec: 8, row: 3 })
  })

  it('goes as far as the pointer does after a zoom, not as far as it would have gone before', () => {
    const clip = stroke()
    field({ pencil: false, initial: [clip] })
    // Taken hold of 2 s in, and moved 2 s on.
    fireEvent.pointerDown(drawn(clip.id), { ...MOUSE, clientX: 150, clientY: 90 })
    fireEvent.pointerMove(drawn(clip.id), { ...MOUSE, clientX: 200, clientY: 90 })
    expect(onField[0].startSec).toBe(6)
    // Ctrl and the wheel zoom in about twice on the place pointed at, with the button still down.
    zoomWithWheel({ deltaY: -139, clientX: 200, clientY: 90 })
    expect(zoomNow).toBeCloseTo(2, 1)
    expect(secondAt(200)).toBeCloseTo(8, 5)
    // 100 px on is 2 s on at this zoom, and the stroke goes that far.
    fireEvent.pointerMove(drawn(clip.id), { ...MOUSE, clientX: 300, clientY: 90 })
    expect(secondAt(300)).toBeCloseTo(10, 1)
    expect(onField[0].startSec).toBe(8)
    fireEvent.pointerUp(drawn(clip.id), { ...MOUSE, buttons: 0, clientX: 300, clientY: 90 })
    expect(onField[0]).toMatchObject({ startSec: 8, durationSec: 8, row: 3 })
  })

  it('has its end where the pointer is when it is trimmed across a zoom', () => {
    const clip = stroke()
    field({ pencil: false, initial: [clip] })
    // The strip at its end, at 12 s, drawn in to 11 s.
    fireEvent.pointerDown(drawn(clip.id), { ...MOUSE, clientX: 297, clientY: 90 })
    fireEvent.pointerMove(drawn(clip.id), { ...MOUSE, clientX: 272, clientY: 90 })
    expect(onField[0].durationSec).toBe(7)
    zoomWithWheel({ deltaY: -139, clientX: 272, clientY: 90 })
    expect(zoomNow).toBeCloseTo(2, 1)
    // 100 px back is 2 s back at this zoom: the end is at 9 s.
    fireEvent.pointerMove(drawn(clip.id), { ...MOUSE, clientX: 172, clientY: 90 })
    expect(secondAt(172)).toBeCloseTo(8.9, 1)
    expect(onField[0]).toMatchObject({ startSec: 4, durationSec: 5 })
    fireEvent.pointerUp(drawn(clip.id), { ...MOUSE, buttons: 0, clientX: 172, clientY: 90 })
  })
})

describe('A stroke a copy is carried from, far out of the pane', () => {
  const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }
  const CTRL = { ctrlKey: true }
  const view = () => screen.getByTestId('timeline-view')
  /** The pane is moved to `px` along the loop, and the field hears of it. */
  function scrollTo(px: number) {
    act(() => {
      view().scrollLeft = px
      fireEvent.scroll(view())
    })
  }

  it('is still drawn, since it holds the pointer: the button coming up ends the drag', () => {
    // Eight times in, the pane is 4 s of the loop, and a stroke two panes behind it is only a place on the field.
    const clip = stroke({ startSec: 16, durationSec: 2, sourceDurationSec: 2 })
    const { spies } = field({ pencil: false, initial: [clip], zoom: 8 })
    scrollTo(3200)
    const held = drawn(clip.id)
    expect(held.dataset.outOfView).toBeUndefined()
    // Taken hold of 1 s in, with the copy key: the copy is the stroke selected from here.
    fireEvent.pointerDown(held, { ...MOUSE, ...CTRL, clientX: 200, clientY: 90 })
    fireEvent.pointerMove(held, { ...MOUSE, ...CTRL, clientX: 300, clientY: 90 })
    expect(onField).toHaveLength(2)
    expect(screen.getByTestId('selected').textContent).toBe(onField[1].id)
    // The loop is carried three panes along under the drag, and the copy with it.
    scrollTo(5600)
    fireEvent.pointerMove(held, { ...MOUSE, ...CTRL, clientX: 301, clientY: 90 })
    expect(drawn(clip.id)).toBe(held)
    expect(held.dataset.outOfView).toBeUndefined()
    fireEvent.pointerUp(held, { ...MOUSE, ...CTRL, buttons: 0, clientX: 301, clientY: 90 })
    expect(spies.onGestureEnd).toHaveBeenCalledTimes(1)
    // The copy is under the pointer, 1 s of it before it, and the stroke where it stood.
    expect(onField[0]).toMatchObject({ id: clip.id, startSec: 16 })
    expect(onField[1]).toMatchObject({ startSec: 28.5, durationSec: 2 })
  })
})

describe('A point of a stroke held while the loop moves under it', () => {
  const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }

  it('stays under the pointer when the wheel carries the loop along', () => {
    const clip = stroke()
    // Zoomed in twice the stroke is 400 px wide, from 200 px: its line runs over the 388 px between its rounded ends.
    field({ tool: 'automate', pencil: false, initial: [clip], zoom: 2 })
    const along = (clientX: number) => (clientX + scrolled() - 200 - 6) / 388
    fireEvent.pointerDown(drawn(clip.id), { ...MOUSE, clientX: 300, clientY: 80 })
    fireEvent.pointerMove(drawn(clip.id), { ...MOUSE, clientX: 400, clientY: 80 })
    expect(onField[0].automation).toHaveLength(1)
    expect(onField[0].automation[0][0]).toBeCloseTo(along(400), 5)
    expect(along(400)).toBeCloseTo(0.5, 5)
    // The wheel moves the loop 100 px along with the button still down: the pointer is further along the stroke.
    fireEvent.wheel(screen.getByTestId('timeline-view'), { deltaY: 100 })
    expect(scrolled()).toBe(100)
    fireEvent.pointerMove(drawn(clip.id), { ...MOUSE, clientX: 401, clientY: 80 })
    expect(along(401)).toBeCloseTo(0.76, 2)
    expect(onField[0].automation[0][0]).toBeCloseTo(along(401), 5)
    fireEvent.pointerUp(drawn(clip.id), { ...MOUSE, buttons: 0, clientX: 401, clientY: 80 })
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

describe('What the eraser marks', () => {
  it('is the paint it takes: the span drawn while it is dragged is the one cut on letting go', () => {
    const clip = stroke()
    const { spies } = field({ tool: 'erase', pencil: false, initial: [clip] })
    const element = drawn(clip.id)
    const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }
    /** The span that is marked, in seconds. */
    const marked = () => {
      const mark = screen.getByTestId('erase-span')
      const from = parseFloat(mark.style.left) / PX_PER_SEC
      return [from, from + parseFloat(mark.style.width) / PX_PER_SEC]
    }
    // From 6.1 s to 7.6 s: the eraser takes paint on the grid, from 6 s to 7.5 s.
    fireEvent.pointerDown(element, { ...MOUSE, clientX: 152.5, clientY: 70 })
    fireEvent.pointerMove(element, { ...MOUSE, clientX: 190, clientY: 70 })
    expect(marked()).toEqual([6, 7.5])
    // With Alt it lets go of the grid, and so does what is marked.
    fireEvent.pointerMove(element, { ...MOUSE, clientX: 190, clientY: 70, altKey: true })
    expect(marked()[0]).toBeCloseTo(6.1, 5)
    expect(marked()[1]).toBeCloseTo(7.6, 5)
    // Not as far as half a step either way: nothing is marked wide, and nothing is cut.
    fireEvent.pointerMove(element, { ...MOUSE, clientX: 156, clientY: 70 })
    expect(marked()).toEqual([6, 6])
    fireEvent.pointerMove(element, { ...MOUSE, clientX: 190, clientY: 70 })
    fireEvent.pointerUp(element, { ...MOUSE, buttons: 0, clientX: 190, clientY: 70 })
    expect(spies.onErase).toHaveBeenCalledWith(clip.id, 6, 7.5)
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
    const capture = vi.spyOn(HTMLElement.prototype, 'setPointerCapture')
    fireEvent.pointerDown(erase, { ...FINGER })
    expect(onToolChange).toHaveBeenLastCalledWith('erase')
    // The cell keeps the finger, so a slip off it still gives the tool back.
    expect(capture).toHaveBeenCalledWith(FINGER.pointerId)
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

  it('gives back the tool that was picked when a second finger takes another cell before the first lets go', () => {
    // Whichever of the two lifts first.
    for (const order of [
      ['tool-erase', 'tool-automate'],
      ['tool-automate', 'tool-erase'],
    ] as const) {
      const onToolChange = vi.fn()
      const pencil = { seen: true, on: true, onChange: vi.fn() }
      const { props, view } = toolbar({ onToolChange, pencil })
      const fingers = { 'tool-erase': FINGER, 'tool-automate': PALM }
      // One finger holds Erase, and another comes down on Automate: the pen has that tool now.
      fireEvent.pointerDown(screen.getByTestId('tool-erase'), { ...FINGER })
      expect(onToolChange).toHaveBeenLastCalledWith('erase')
      view.rerender(<PaintToolbar {...props} tool="erase" />)
      fireEvent.pointerDown(screen.getByTestId('tool-automate'), { ...PALM })
      expect(onToolChange).toHaveBeenLastCalledWith('automate')
      view.rerender(<PaintToolbar {...props} tool="automate" />)
      penWatch.note({ type: 'pointerdown', ...PEN }, clock)
      penWatch.note({ type: 'pointerup', ...PEN }, clock + 400)
      clock += 500
      // Each lifts, a while apart, and the browser makes a click of each lift.
      for (const cell of order) {
        fireEvent.pointerUp(screen.getByTestId(cell), { ...fingers[cell] })
        fireEvent.click(screen.getByTestId(cell))
        clock += 2000
      }
      // The tool is the one that was picked before either came down, not one that was lent.
      expect(onToolChange.mock.calls.map(([picked]) => picked), order.join()).toEqual(['erase', 'automate', 'select'])
      view.unmount()
    }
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
