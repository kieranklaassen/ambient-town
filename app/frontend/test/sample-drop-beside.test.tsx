// @vitest-environment jsdom
//
// A sample dragged out of the browser and let go just beside the paint field
// lands on it, at the nearest place: left of the start of the loop is the
// start. Only a drop further off than the reach is a drag called off.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, render, screen } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { createPlayheadStore } from '@/pages/live/playhead-store'
import {
  DROP_REACH_PX,
  SAMPLE_DRAG_MIME,
  serializeSampleDrag,
  type DraggedSample,
  type SampleDragPayload,
} from '@/pages/live/sample-drag'
import Timeline from '@/pages/live/timeline'
import { ROW_PX } from '@/pages/live/timeline-model'

// The field is 800 px wide for a loop of 32 s and 24 rows of 20 px, and it
// starts 300 px along and 100 px down: there is a browser to its left and a
// ruler above it.
const FIELD = { left: 300, top: 100, width: 800, height: 24 * ROW_PX }

const PAD: SampleDragPayload = { sampleId: 7, name: 'pad', url: '/pad' }
const DRAGGED: DraggedSample = { ...PAD, durationSec: 8, rows: 2, colour: 1 }

beforeEach(() => {
  vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(FIELD.width)
  vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(FIELD.height)
  vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
    const box =
      this.dataset.testid === 'timeline-view' || this.dataset.testid === 'timeline-surface'
        ? FIELD
        : { left: 0, top: 0, width: 0, height: 0 }
    return { ...box, right: box.left + box.width, bottom: box.top + box.height } as DOMRect
  })
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

function field(dragged: DraggedSample | null = DRAGGED) {
  const onDropSample = vi.fn<(sample: SampleDragPayload, startSec: number, row: number) => void>()
  render(
    <Timeline
      regions={[]}
      clipFades={new Map()}
      sampleInfo={new Map()}
      brushColours={new Map()}
      tool="select"
      brush={null}
      selectedId={null}
      depth={1}
      playhead={createPlayheadStore(0)}
      startSec={0}
      zoom={1}
      onZoomChange={() => {}}
      follow={false}
      playing={false}
      onFollowHold={() => {}}
      dragged={dragged}
      onDropSample={onDropSample}
      onSeek={() => {}}
      onSelect={() => {}}
      onClipAdd={() => {}}
      onClipChange={() => {}}
      onClipRemove={() => {}}
      onErase={() => {}}
      onGestureStart={() => {}}
      onGestureEnd={() => {}}
      onPaintStart={() => {}}
      onPaintEnd={() => {}}
    />,
  )
  return onDropSample
}

/** A dragover and then a drop at one point, as the browser sends them: the drop only where the dragover was taken. */
function letGoAt(from: Element, clientX: number, clientY: number, payload: SampleDragPayload = PAD) {
  const dataTransfer = {
    dropEffect: 'none',
    getData: (type: string) => (type === SAMPLE_DRAG_MIME ? serializeSampleDrag(payload) : ''),
  }
  const send = (type: 'dragover' | 'drop') => {
    // jsdom has no DragEvent with a pointer: a mouse event of the same name carries one.
    const event = new MouseEvent(type, { bubbles: true, cancelable: true, clientX, clientY })
    Object.defineProperty(event, 'dataTransfer', { value: dataTransfer })
    act(() => void from.dispatchEvent(event))
    return event
  }
  const taken = send('dragover').defaultPrevented
  if (taken) send('drop')
  return taken
}

describe('A sample let go beside the paint field', () => {
  it('lands at the start of the loop when it is let go just left of the field', () => {
    const onDropSample = field()
    // 30 px left of the field, 150 px down it: row 7 under the pointer, a stroke two rows tall starting there.
    expect(letGoAt(document.body, FIELD.left - 30, FIELD.top + 150)).toBe(true)
    expect(onDropSample).toHaveBeenCalledExactlyOnceWith(PAD, 0, 7)
  })

  it('shows the stroke at the start while it is held there', () => {
    field()
    const event = new MouseEvent('dragover', { bubbles: true, cancelable: true, clientX: FIELD.left - 30, clientY: FIELD.top + 150 })
    act(() => void document.body.dispatchEvent(event))
    const shown = screen.getByTestId('dragged-stroke')
    expect(shown.dataset.start).toBe('0')
    expect(shown.dataset.row).toBe('7')
  })

  it('lands in the top row at the beat under the pointer when it is let go on the ruler above', () => {
    const onDropSample = field()
    // 200 px along is 8 s.
    expect(letGoAt(document.body, FIELD.left + 200, FIELD.top - 20)).toBe(true)
    expect(onDropSample).toHaveBeenCalledExactlyOnceWith(PAD, 8, 0)
  })

  it('lands once, through the field, when it is let go on the field itself', () => {
    const onDropSample = field()
    expect(letGoAt(screen.getByTestId('timeline-surface'), FIELD.left + 200, FIELD.top + 150)).toBe(true)
    expect(onDropSample).toHaveBeenCalledExactlyOnceWith(PAD, 8, 7)
  })

  it('does not land further off than the reach: the drag is called off', () => {
    const onDropSample = field()
    expect(letGoAt(document.body, FIELD.left - DROP_REACH_PX - 1, FIELD.top + 150)).toBe(false)
    expect(onDropSample).not.toHaveBeenCalled()
  })

  it('takes nothing beside the field when no sample of the browser is being dragged', () => {
    const onDropSample = field(null)
    expect(letGoAt(document.body, FIELD.left - 30, FIELD.top + 150)).toBe(false)
    expect(onDropSample).not.toHaveBeenCalled()
  })

  it('lays nothing for a drop that carries no sample of this page', () => {
    const onDropSample = field()
    letGoAt(document.body, FIELD.left - 30, FIELD.top + 150, { sampleId: 7, name: 'pad', url: 'https://elsewhere.example/pad' })
    expect(onDropSample).not.toHaveBeenCalled()
  })
})
