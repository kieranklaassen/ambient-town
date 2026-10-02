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
import { type DraggedSample } from '@/pages/live/sample-drag'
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

function Field({ dragged, decodedSec = null }: { dragged: DraggedSample | null; decodedSec?: number | null }) {
  const laneRef = useRef<HTMLDivElement>(null)
  const viewRef = useRef<HTMLDivElement>(null)
  const carried = useSampleDragGhost({ dragged, decodedSec, laneRef, viewRef, rowPx: ROW_PX })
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

    dragTo(40, 300)
    // Its start is at the pointer and the pointer is in its top row, as it lands.
    expect(stroke.style.transform).toBe('translate(40px, 290px)')
    expect(stroke.style.visibility).toBe('visible')
    expect(onField()).toBeNull()
  })

  it('is drawn over every pane, in the shell that carries the theme', () => {
    // As on the page: the field is there before anything is dragged.
    const view = showField({ dragged: null })
    view.rerender(<Field dragged={DRAGGED} />)
    dragTo(40, 300)
    expect(hanging()!.parentElement).toBe(screen.getByTestId('shell'))
  })

  it('stands on the grid where it would land once the pointer is over the field', () => {
    showField({ dragged: DRAGGED })
    dragTo(40, 300)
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
    dragTo(60, 95)
    expect(onField()).toBeNull()
    expect(hanging()!.style.transform).toBe('translate(60px, 85px)')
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
    dragTo(40, 300)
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
