// @vitest-environment jsdom
//
// A sample dragged out of the browser is drawn as the stroke it will be: the
// browser's rows say when one is pressed and when its drag starts and ends,
// and the field follows the drag, on the grid where it shows and hanging from
// the pointer elsewhere.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useRef, type ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import SampleBrowser, { type FactorySampleItem } from '@/pages/live/sample-browser'
import { DROP_REACH_PX, type DraggedSample, type DropPlace } from '@/pages/live/sample-drag'
import { DraggedStroke, FloatingStroke, useSampleDragGhost } from '@/pages/live/sample-drag-ghost'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

const DRONE: FactorySampleItem = {
  id: 1_000_000_000,
  name: 'Shipped drone',
  url: '/shipped-drone',
  kind: 'drone',
  durationSec: 16,
  description: 'Ships with the app.',
}
const UPLOAD = { id: 12, name: 'Upload', url: '/rails/active_storage/blobs/upload' }

type Props = ComponentProps<typeof SampleBrowser>

function showBrowser(overrides: Partial<Props> = {}) {
  const props = {
    samples: [],
    factorySamples: [DRONE],
    localSamples: [],
    localFolderName: null,
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<Props['onPlay']>(),
    onStop: vi.fn<Props['onStop']>(),
    onLocalSamplesChange: vi.fn<Props['onLocalSamplesChange']>(),
    brushSampleId: null,
    onPickBrush: vi.fn<Props['onPickBrush']>(),
    onGrab: vi.fn<NonNullable<Props['onGrab']>>(),
    onDragChange: vi.fn<NonNullable<Props['onDragChange']>>(),
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
    ...overrides,
  } satisfies Props
  render(<SampleBrowser {...props} />)
  return props
}

const row = (name: string) =>
  screen.getAllByTestId('sample-row').find((item) => item.textContent.includes(name))!

function transfer() {
  const carried = new Map<string, string>()
  return {
    setData: (type: string, value: string) => void carried.set(type, value),
    getData: (type: string) => carried.get(type) ?? '',
    setDragImage: vi.fn<(image: Element, x: number, y: number) => void>(),
    effectAllowed: 'none',
  }
}

describe('a sample row being taken', () => {
  it('says so at the press, before any drag: its sound can be read early', () => {
    const props = showBrowser()
    fireEvent.pointerDown(row('Shipped drone'), { button: 0 })
    expect(props.onGrab).toHaveBeenCalledExactlyOnceWith(expect.objectContaining({ id: DRONE.id, url: DRONE.url }))
    // Neither the brush nor the preview is touched by a press alone.
    expect(props.onPickBrush).not.toHaveBeenCalled()
    expect(props.onPlay).not.toHaveBeenCalled()
  })

  it('does not for a press on one of the row’s buttons, nor for another mouse button', () => {
    const props = showBrowser()
    fireEvent.pointerDown(within(row('Shipped drone')).getAllByRole('button')[0], { button: 0 })
    fireEvent.pointerDown(row('Shipped drone'), { button: 2 })
    expect(props.onGrab).not.toHaveBeenCalled()
  })

  it('hands the page the sample and its known length when the drag starts, and hides the row’s picture', () => {
    const props = showBrowser()
    const dataTransfer = transfer()
    fireEvent.dragStart(row('Shipped drone'), { dataTransfer })
    expect(props.onDragChange).toHaveBeenCalledExactlyOnceWith({
      sample: expect.objectContaining({ id: DRONE.id, name: 'Shipped drone', url: DRONE.url }),
      durationSec: 16,
    })
    expect(dataTransfer.setDragImage).toHaveBeenCalledExactlyOnceWith(expect.any(HTMLImageElement), 0, 0)
  })

  it('gives no length for a sample whose length is not known until it is read', () => {
    const props = showBrowser({ samples: [UPLOAD] })
    fireEvent.click(screen.getByTestId('browser-tab-library'))
    fireEvent.dragStart(row('Upload'), { dataTransfer: transfer() })
    expect(props.onDragChange).toHaveBeenCalledExactlyOnceWith({
      sample: expect.objectContaining({ id: UPLOAD.id }),
      durationSec: null,
    })
  })

  it('says when the drag is over, dropped or not', () => {
    const props = showBrowser()
    fireEvent.dragStart(row('Shipped drone'), { dataTransfer: transfer() })
    fireEvent.dragEnd(row('Shipped drone'))
    expect(props.onDragChange).toHaveBeenLastCalledWith(null)
  })

  it('keeps the browser’s own picture of the row where the page draws no stroke', () => {
    showBrowser({ onDragChange: undefined })
    const dataTransfer = transfer()
    fireEvent.dragStart(row('Shipped drone'), { dataTransfer })
    expect(dataTransfer.setDragImage).not.toHaveBeenCalled()
    expect(dataTransfer.getData('text/plain')).toContain('Shipped drone')
  })
})

// A field 640 px wide (20 px a second) and 24 rows of 20 px, in a pane that shows all of it.
const FIELD = { left: 100, right: 740, top: 50, bottom: 530, width: 640, height: 480, x: 100, y: 50, toJSON: () => ({}) }
const ROW_PX = 20
const PX_PER_SEC = 20

const DRAGGED: DraggedSample = {
  sampleId: DRONE.id,
  name: 'Shipped drone',
  url: DRONE.url,
  durationSec: 16,
  rows: 2,
  colour: 3,
}

const PEAKS = { min: new Float32Array([-0.5, -0.25, -0.5, -0.25]), max: new Float32Array([0.5, 0.25, 0.5, 0.25]) }

function Field({
  dragged,
  decodedSec = null,
  onDropBeside,
  onPointerDrop,
}: {
  dragged: DraggedSample | null
  decodedSec?: number | null
  onDropBeside?: (event: DragEvent, place: DropPlace) => void
  onPointerDrop?: (place: DropPlace | null) => void
}) {
  const laneRef = useRef<HTMLDivElement>(null)
  const viewRef = useRef<HTMLDivElement>(null)
  const carried = useSampleDragGhost({ dragged, decodedSec, laneRef, viewRef, rowPx: ROW_PX, onDropBeside, onPointerDrop })
  const stroke = carried.stroke
  return (
    <div className="workstation-shell" data-testid="shell">
      <div ref={viewRef}>
        <div
          ref={(element) => {
            laneRef.current = element
            if (element) element.getBoundingClientRect = () => FIELD
          }}
          data-testid="lane"
        >
          {stroke && carried.place ? (
            <DraggedStroke stroke={stroke} peaks={decodedSec == null ? null : PEAKS} analysis={null} brush={3} pxPerSec={PX_PER_SEC} rowPx={ROW_PX} />
          ) : null}
        </div>
      </div>
      {stroke && !carried.place ? (
        <FloatingStroke host={carried.host}>
          <DraggedStroke stroke={stroke} peaks={decodedSec == null ? null : PEAKS} analysis={null} brush={3} pxPerSec={PX_PER_SEC} rowPx={ROW_PX} floating strokeRef={carried.floatRef} />
        </FloatingStroke>
      ) : null}
    </div>
  )
}

function showField(props: ComponentProps<typeof Field>) {
  const view = render(<Field {...props} />)
  // The pane shows the whole field.
  const pane = screen.getByTestId('lane').parentElement!
  pane.getBoundingClientRect = () => FIELD
  return view
}

// jsdom has no DragEvent, and the event made in its place carries no pointer: a mouse event of the same name does.
const dragTo = (clientX: number, clientY: number) =>
  act(() => void document.body.dispatchEvent(new MouseEvent('dragover', { bubbles: true, clientX, clientY })))
const dragOut = (relatedTarget: Element | null) =>
  act(() => void document.body.dispatchEvent(new MouseEvent('dragleave', { bubbles: true, relatedTarget })))
/** A dragover or a drop sent from an element, as the browser sends one: whether the page said it takes it is what comes back. */
function send(type: 'dragover' | 'drop', from: Element, clientX: number, clientY: number) {
  const event = new MouseEvent(type, { bubbles: true, cancelable: true, clientX, clientY })
  Object.defineProperty(event, 'dataTransfer', { value: { dropEffect: 'none' } })
  act(() => void from.dispatchEvent(event))
  return event
}
const onField = () => screen.queryByTestId('dragged-stroke')
const hanging = () => screen.queryByTestId('dragged-stroke-floating')

describe('the stroke a dragged sample is drawn as', () => {
  it('is nowhere while nothing is dragged', () => {
    showField({ dragged: null })
    dragTo(300, 200)
    expect(onField()).toBeNull()
    expect(hanging()).toBeNull()
  })

  it('hangs from the pointer off the field, at the length known for it, out of sight until the pointer is known', () => {
    showField({ dragged: DRAGGED })
    const stroke = hanging()!
    expect(stroke.style.visibility).toBe('hidden')
    // 16 s at 20 px a second, two rows tall.
    expect(stroke.style.width).toBe('320px')
    expect(stroke.style.height).toBe('40px')

    dragTo(20, 300)
    // Its start is at the pointer and the pointer is in its top row, as it lands.
    expect(stroke.style.transform).toBe('translate(20px, 290px)')
    expect(stroke.style.visibility).toBe('visible')
    expect(onField()).toBeNull()
  })

  it('is drawn over every pane, in the shell that carries the theme', () => {
    // As on the page: the field is there before anything is dragged.
    const view = showField({ dragged: null })
    view.rerender(<Field dragged={DRAGGED} />)
    dragTo(20, 300)
    expect(hanging()!.parentElement).toBe(screen.getByTestId('shell'))
  })

  it('stands on the grid where it would land once the pointer is over the field', () => {
    showField({ dragged: DRAGGED })
    dragTo(20, 300)
    // 166 px into the field is 8.3 s: the half second after 8. 205 px down is row 10.
    dragTo(266, 255)
    expect(hanging()).toBeNull()
    const stroke = onField()!
    expect(stroke.dataset.start).toBe('8.5')
    expect(stroke.dataset.row).toBe('10')
    expect(stroke.style.left).toBe('170px')
    expect(stroke.style.top).toBe('200px')
    expect(stroke.style.width).toBe('320px')

    // It follows the pointer from cell to cell, and hangs again once the pointer leaves the field.
    dragTo(306, 95)
    expect(onField()!.dataset.start).toBe('10.5')
    expect(onField()!.dataset.row).toBe('2')
    dragTo(20, 95)
    expect(onField()).toBeNull()
    expect(hanging()!.style.transform).toBe('translate(20px, 85px)')
  })

  it('stays on the field just beside it, at the nearest place: left of the start is the start', () => {
    showField({ dragged: DRAGGED })
    // 30 px left of the field, in what lies between the browser and it.
    dragTo(70, 255)
    expect(hanging()).toBeNull()
    expect(onField()!.dataset.start).toBe('0')
    expect(onField()!.dataset.row).toBe('10')
    // Above it, on the ruler: the top row, at the beat under the pointer.
    dragTo(306, 20)
    expect(onField()!.dataset.start).toBe('10.5')
    expect(onField()!.dataset.row).toBe('0')
    // As far out as the reach goes and no further.
    dragTo(100 - DROP_REACH_PX, 255)
    expect(onField()!.dataset.start).toBe('0')
    dragTo(100 - DROP_REACH_PX - 1, 255)
    expect(onField()).toBeNull()
    expect(hanging()).not.toBeNull()
  })

  it('says it is being read until its sound has been, and then shows it', () => {
    const view = showField({ dragged: DRAGGED })
    dragTo(266, 255)
    expect(onField()!.dataset.reading).toBe('true')
    expect(onField()!.textContent).toContain('reading')

    view.rerender(<Field dragged={DRAGGED} decodedSec={12} />)
    const read = onField()!
    expect(read.dataset.reading).toBeUndefined()
    expect(read.textContent).not.toContain('reading')
    // Its real length, where it stood.
    expect(read.style.width).toBe('240px')
    expect(read.dataset.start).toBe('8.5')
  })

  it('is out of sight while the pointer is outside the window', () => {
    showField({ dragged: DRAGGED })
    dragTo(266, 255)
    dragOut(null)
    expect(onField()).toBeNull()
    expect(hanging()!.style.visibility).toBe('hidden')
    // Passing from one element to the next inside the window is not leaving it.
    dragTo(20, 300)
    dragOut(screen.getByTestId('lane'))
    expect(hanging()!.style.visibility).toBe('visible')
  })

  it('is gone when the drag ends, and a later drag starts afresh', () => {
    const view = showField({ dragged: DRAGGED })
    dragTo(266, 255)
    view.rerender(<Field dragged={null} />)
    expect(onField()).toBeNull()
    expect(hanging()).toBeNull()
    dragTo(266, 255)
    expect(onField()).toBeNull()

    view.rerender(<Field dragged={{ ...DRAGGED, rows: 4 }} />)
    // No place is carried over from the last drag: it hangs until the pointer moves.
    expect(onField()).toBeNull()
    expect(hanging()!.style.height).toBe('80px')
  })

  it('takes no pointer and is not read out', () => {
    showField({ dragged: DRAGGED })
    dragTo(266, 255)
    const stroke = onField()!
    expect(stroke.getAttribute('aria-hidden')).toBe('true')
    expect(stroke.classList.contains('al-dragged-stroke')).toBe(true)
  })
})

describe('a sample let go beside the field', () => {
  it('lands at the nearest place on it, where the stroke was shown', () => {
    const onDropBeside = vi.fn<(event: DragEvent, place: DropPlace) => void>()
    showField({ dragged: DRAGGED, onDropBeside })
    // Beside the field nothing else takes a drop, so the page says here that it does: without that no drop is made.
    const over = send('dragover', document.body, 70, 255)
    expect(over.defaultPrevented).toBe(true)
    expect((over as unknown as DragEvent).dataTransfer!.dropEffect).toBe('copy')
    const drop = send('drop', document.body, 70, 255)
    expect(drop.defaultPrevented).toBe(true)
    expect(onDropBeside).toHaveBeenCalledExactlyOnceWith(drop, { startSec: 0, row: 10 })
  })

  it('lands nowhere further off: that is a drag called off', () => {
    const onDropBeside = vi.fn<(event: DragEvent, place: DropPlace) => void>()
    showField({ dragged: DRAGGED, onDropBeside })
    const over = send('dragover', document.body, 100 - DROP_REACH_PX - 1, 255)
    expect(over.defaultPrevented).toBe(false)
    const drop = send('drop', document.body, 100 - DROP_REACH_PX - 1, 255)
    expect(drop.defaultPrevented).toBe(false)
    expect(onDropBeside).not.toHaveBeenCalled()
  })

  it('is left to the field when the field took it', () => {
    const onDropBeside = vi.fn<(event: DragEvent, place: DropPlace) => void>()
    showField({ dragged: DRAGGED, onDropBeside })
    const lane = screen.getByTestId('lane')
    lane.addEventListener('drop', (event) => event.preventDefault())
    send('drop', lane, 266, 255)
    expect(onDropBeside).not.toHaveBeenCalled()
  })

  it('is left to anything else there that takes drops, and the stroke does not stand on the field over it', () => {
    const onDropBeside = vi.fn<(event: DragEvent, place: DropPlace) => void>()
    showField({ dragged: DRAGGED, onDropBeside })
    const other = document.createElement('div')
    other.addEventListener('dragover', (event) => event.preventDefault())
    other.addEventListener('drop', (event) => event.preventDefault())
    document.body.append(other)
    send('dragover', other, 70, 255)
    expect(onField()).toBeNull()
    send('drop', other, 70, 255)
    expect(onDropBeside).not.toHaveBeenCalled()
    other.remove()
  })

  it('is nothing once the drag is over', () => {
    const onDropBeside = vi.fn<(event: DragEvent, place: DropPlace) => void>()
    const view = showField({ dragged: DRAGGED, onDropBeside })
    view.rerender(<Field dragged={null} onDropBeside={onDropBeside} />)
    expect(send('dragover', document.body, 70, 255).defaultPrevented).toBe(false)
    send('drop', document.body, 70, 255)
    expect(onDropBeside).not.toHaveBeenCalled()
  })
})

// A sound carried off the hand of focus mode: no drag of the browser's, but a pointer held down and moved.
const CARRIED: DraggedSample = { ...DRAGGED, byPointer: true }
const point = (type: 'pointermove' | 'pointerup' | 'pointercancel', clientX: number, clientY: number) =>
  act(() => void document.body.dispatchEvent(new MouseEvent(type, { bubbles: true, clientX, clientY })))

describe('a sound carried by a pointer held down', () => {
  it('hangs from the pointer off the field and stands on the grid over it', () => {
    showField({ dragged: CARRIED })
    expect(hanging()!.style.visibility).toBe('hidden')
    point('pointermove', 20, 300)
    expect(hanging()!.style.transform).toBe('translate(20px, 290px)')
    expect(hanging()!.style.visibility).toBe('visible')
    point('pointermove', 266, 255)
    expect(hanging()).toBeNull()
    expect(onField()!.dataset.start).toBe('8.5')
    expect(onField()!.dataset.row).toBe('10')
  })

  it('lands only on the field itself: the hand it came from lies right under the field\'s edge', () => {
    showField({ dragged: CARRIED })
    // Just under the field, where the bar is: a drag of the browser's would still land here.
    point('pointermove', 266, 531)
    expect(onField()).toBeNull()
    expect(hanging()).not.toBeNull()
    point('pointermove', 99, 255)
    expect(onField()).toBeNull()
    point('pointermove', 100, 529)
    expect(onField()!.dataset.row).toBe('22')
  })

  it('is let go on the field at the place it stood, and off it nowhere', () => {
    const onPointerDrop = vi.fn<(place: DropPlace | null) => void>()
    showField({ dragged: CARRIED, onPointerDrop })
    point('pointermove', 266, 255)
    point('pointerup', 266, 255)
    expect(onPointerDrop).toHaveBeenCalledExactlyOnceWith({ startSec: 8.5, row: 10 })
    point('pointerup', 266, 560)
    expect(onPointerDrop).toHaveBeenLastCalledWith(null)
    // A touch the browser took away lands nowhere either.
    point('pointercancel', 266, 255)
    expect(onPointerDrop).toHaveBeenLastCalledWith(null)
    expect(onPointerDrop).toHaveBeenCalledTimes(3)
  })

  it('follows no drag of the browser\'s meanwhile, and a drag of the browser\'s follows no pointer', () => {
    const onPointerDrop = vi.fn<(place: DropPlace | null) => void>()
    const view = showField({ dragged: CARRIED, onPointerDrop })
    dragTo(266, 255)
    expect(onField()).toBeNull()
    view.rerender(<Field dragged={DRAGGED} onPointerDrop={onPointerDrop} />)
    point('pointermove', 266, 255)
    expect(onField()).toBeNull()
    point('pointerup', 266, 255)
    expect(onPointerDrop).not.toHaveBeenCalled()
  })

  it('is moved and let go only by the pointer that carries it', () => {
    const onPointerDrop = vi.fn<(place: DropPlace | null) => void>()
    showField({ dragged: { ...CARRIED, pointerId: 7 }, onPointerDrop })
    const pointOf = (pointerId: number, type: 'pointermove' | 'pointerup' | 'pointercancel', clientX: number, clientY: number) =>
      act(() => {
        const event = new MouseEvent(type, { bubbles: true, clientX, clientY })
        Object.defineProperty(event, 'pointerId', { value: pointerId })
        document.body.dispatchEvent(event)
      })
    pointOf(7, 'pointermove', 266, 255)
    expect(onField()!.dataset.start).toBe('8.5')
    // A second finger, or the palm beside the pen: it moves nothing, and its lift lets nothing go.
    pointOf(3, 'pointermove', 100, 529)
    expect(onField()!.dataset.row).toBe('10')
    pointOf(3, 'pointerup', 100, 529)
    pointOf(3, 'pointercancel', 100, 529)
    expect(onPointerDrop).not.toHaveBeenCalled()
    pointOf(7, 'pointerup', 266, 255)
    expect(onPointerDrop).toHaveBeenCalledExactlyOnceWith({ startSec: 8.5, row: 10 })
  })

  it('is gone when the carry ends', () => {
    const view = showField({ dragged: CARRIED })
    point('pointermove', 266, 255)
    view.rerender(<Field dragged={null} />)
    expect(onField()).toBeNull()
    expect(hanging()).toBeNull()
    point('pointermove', 266, 255)
    expect(onField()).toBeNull()
  })
})
