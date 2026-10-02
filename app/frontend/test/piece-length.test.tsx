// @vitest-environment jsdom

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, renderHook, screen } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { MAX_BARS } from '@/audio/tempo'
import LengthField, { barsTitle, doubleTitle } from '@/pages/live/length-field'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import Timeline from '@/pages/live/timeline'
import Transport from '@/pages/live/transport'
import { LENGTH_SHIFT_STEP, useLengthDrag } from '@/pages/live/use-length-drag'

import { undescribedControls } from './info-coverage'

afterEach(() => {
  cleanup()
  vi.useRealTimers()
})

function infoOf(testId: string) {
  return resolveInfo(screen.getByTestId(testId), document.body)
}

describe('Bars, above the ruler', () => {
  function field(bars = 16) {
    const onChange = vi.fn()
    const onDuplicate = vi.fn()
    const view = render(<LengthField bars={bars} onChange={onChange} onDuplicate={onDuplicate} />)
    return { onChange, onDuplicate, view, input: screen.getByTestId('length-bars') as HTMLInputElement }
  }

  it('shows the length and says what it is', () => {
    const { input, view } = field()
    expect(input.value).toBe('16')
    expect(input.closest('label')?.getAttribute('title')).toBe(barsTitle(16))
    expect(infoOf('length-bars')).toMatchObject({ title: 'Bars', text: expect.stringContaining('16 bars now, 1 to 256') })
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('sets a length only when it is finished: on Return, or when the field is left', () => {
    const { input, onChange } = field()
    fireEvent.change(input, { target: { value: '3' } })
    fireEvent.change(input, { target: { value: '32' } })
    // "3" on the way to "32" cut nothing off.
    expect(onChange).not.toHaveBeenCalled()
    expect(input.value).toBe('32')
    input.focus()
    fireEvent.keyDown(input, { key: 'Enter' })
    expect(onChange).toHaveBeenCalledTimes(1)
    expect(onChange).toHaveBeenCalledWith(32)

    fireEvent.change(input, { target: { value: '8' } })
    fireEvent.blur(input)
    expect(onChange).toHaveBeenLastCalledWith(8)
  })

  it('takes figures only, keeps a length inside 1 to 256, and leaves the piece alone when nothing changed', () => {
    const { input, onChange } = field()
    fireEvent.change(input, { target: { value: '9x9bars' } })
    expect(input.value).toBe('99')
    fireEvent.change(input, { target: { value: '999' } })
    fireEvent.blur(input)
    expect(onChange).toHaveBeenLastCalledWith(MAX_BARS)
    fireEvent.change(input, { target: { value: '0' } })
    fireEvent.blur(input)
    expect(onChange).toHaveBeenLastCalledWith(1)

    onChange.mockClear()
    fireEvent.change(input, { target: { value: '' } })
    fireEvent.blur(input)
    fireEvent.change(input, { target: { value: '16' } })
    fireEvent.blur(input)
    fireEvent.focus(input)
    fireEvent.blur(input)
    expect(onChange).not.toHaveBeenCalled()
    expect(input.value).toBe('16')
  })

  it('drops what was typed on Escape', async () => {
    const { input, onChange } = field()
    input.focus()
    fireEvent.change(input, { target: { value: '4' } })
    fireEvent.keyDown(input, { key: 'Escape' })
    await act(async () => {})
    expect(input.value).toBe('16')
    expect(document.activeElement).not.toBe(input)
    expect(onChange).not.toHaveBeenCalled()
  })

  it('steps with the arrow keys, at once: a bar, or four with Shift', () => {
    const { input, onChange } = field()
    fireEvent.keyDown(input, { key: 'ArrowUp' })
    expect(onChange).toHaveBeenLastCalledWith(17)
    fireEvent.keyDown(input, { key: 'ArrowDown', shiftKey: true })
    expect(onChange).toHaveBeenLastCalledWith(16 - LENGTH_SHIFT_STEP)
    cleanup()
    const top = field(MAX_BARS)
    fireEvent.keyDown(top.input, { key: 'ArrowUp' })
    expect(top.onChange).not.toHaveBeenCalled()
  })

  it('duplicates the loop on ×2, and holds it where twice the length is past the longest piece', () => {
    const { onDuplicate } = field(16)
    const double = screen.getByTestId('length-double') as HTMLButtonElement
    expect(double.title).toBe(doubleTitle(16))
    expect(double.title).toContain('32 bars')
    fireEvent.click(double)
    expect(onDuplicate).toHaveBeenCalledTimes(1)
    expect(infoOf('length-double')).toMatchObject({ title: 'Duplicate the loop', text: expect.stringContaining('32 bars') })
    cleanup()

    const long = field(129)
    const held = screen.getByTestId('length-double') as HTMLButtonElement
    expect(held.disabled).toBe(true)
    expect(held.title).toContain('past the 256')
    expect(infoOf('length-double')?.text).toContain('Held now')
    expect(undescribedControls(long.view.container)).toEqual([])
    cleanup()
    field(128)
    expect((screen.getByTestId('length-double') as HTMLButtonElement).disabled).toBe(false)
  })
})

describe('The loop brace on the ruler', () => {
  function timeline(overrides: Partial<ComponentProps<typeof Timeline>> = {}) {
    const props: ComponentProps<typeof Timeline> = {
      regions: [],
      clipFades: new Map(),
      sampleInfo: new Map(),
      brushColours: new Map(),
      tool: 'select',
      brush: { sampleId: 1, name: 'pad', url: '/u', rows: 2 },
      selectedId: null,
      depth: 1,
      playhead: createPlayheadStore(),
      startSec: 0,
      onSeek: vi.fn(),
      zoom: 1,
      onZoomChange: vi.fn(),
      follow: false,
      onFollowHold: vi.fn(),
      onDropSample: vi.fn(),
      onClipAdd: vi.fn(),
      onClipChange: vi.fn(),
      onClipRemove: vi.fn(),
      onErase: vi.fn(),
      onGestureStart: vi.fn(),
      onGestureEnd: vi.fn(),
      onSelect: vi.fn(),
      onPaintStart: vi.fn(),
      onPaintEnd: vi.fn(),
      onBarsChange: vi.fn(),
      ...overrides,
    }
    return { props, view: render(<Timeline {...props} />) }
  }

  it('is as long as the piece, and lit while the loop is on', () => {
    const { props, view } = timeline({ bars: 24 })
    const brace = screen.getByTestId('loop-brace')
    expect(brace.dataset.bars).toBe('24')
    expect(brace.dataset.lit).toBe('true')
    expect(brace.className).toContain('border-al-accent')
    view.rerender(<Timeline {...props} loopEnabled={false} />)
    expect(screen.getByTestId('loop-brace').dataset.lit).toBe('false')
    expect(screen.getByTestId('loop-brace').className).not.toContain('border-al-accent')
  })

  it('counts the ruler to the last bar of a piece that is not sixteen', () => {
    timeline({ bars: 8 })
    const marks = [...screen.getByTestId('timeline-loop').querySelectorAll('[data-beat]')]
    expect(Math.max(...marks.map((mark) => Number((mark as HTMLElement).dataset.beat)))).toBeLessThan(8 * 4)
    expect(marks.length).toBeGreaterThan(0)
  })

  it('has an end that says its length and steps with the arrow keys', () => {
    const { props, view } = timeline({ bars: 16 })
    const end = screen.getByTestId('loop-brace-end')
    expect(end.getAttribute('role')).toBe('slider')
    expect(end.getAttribute('aria-valuenow')).toBe('16')
    expect(end.getAttribute('aria-valuetext')).toBe('16 bars')
    expect(infoOf('loop-brace-end')).toMatchObject({ title: 'Loop brace', text: expect.stringContaining('16 bars') })
    fireEvent.keyDown(end, { key: 'ArrowRight' })
    expect(props.onBarsChange).toHaveBeenLastCalledWith(17)
    fireEvent.keyDown(end, { key: 'ArrowLeft', shiftKey: true })
    expect(props.onBarsChange).toHaveBeenLastCalledWith(12)
    // A shortcut that happens to hold an arrow is not a step.
    fireEvent.keyDown(end, { key: 'ArrowRight', metaKey: true })
    expect(props.onBarsChange).toHaveBeenCalledTimes(2)
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('brings the zoom back to what a piece made shorter allows', () => {
    const { props, view } = timeline({ bars: 64, zoom: 64 })
    expect(props.onZoomChange).not.toHaveBeenCalled()
    view.rerender(<Timeline {...props} bars={20} />)
    expect(props.onZoomChange).toHaveBeenLastCalledWith(20)
  })

  it('leaves the zoom alone while the end is held, and brings it back when the end is let go', () => {
    const width = vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(800)
    try {
      const { props, view } = timeline({ bars: 64, zoom: 64 })
      const end = screen.getByTestId('loop-brace-end')
      fireEvent.pointerDown(end, { button: 0, pointerId: 1, clientX: 800 })
      fireEvent.pointerMove(end, { pointerId: 1, clientX: 700 })
      expect(props.onGestureStart).toHaveBeenCalledTimes(1)
      // The piece gets shorter under the pointer, bar by bar: the scale stands still.
      view.rerender(<Timeline {...props} bars={40} />)
      view.rerender(<Timeline {...props} bars={20} />)
      expect(props.onZoomChange).not.toHaveBeenCalled()
      fireEvent.pointerUp(end, { pointerId: 1, clientX: 700 })
      expect(props.onGestureEnd).toHaveBeenCalledTimes(1)
      expect(props.onZoomChange).toHaveBeenCalledTimes(1)
      expect(props.onZoomChange).toHaveBeenLastCalledWith(20)
    } finally {
      width.mockRestore()
    }
  })

  it('makes following wait where the end is let go, zoomed in, as after a scroll', () => {
    const width = vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(800)
    try {
      const drag = (zoom: number) => {
        const { props, view } = timeline({ bars: 16, zoom })
        const end = screen.getByTestId('loop-brace-end')
        fireEvent.pointerDown(end, { button: 0, pointerId: 1, clientX: 800 })
        fireEvent.pointerMove(end, { pointerId: 1, clientX: 700 })
        // Stopped, taking hold of the end is an edit, which the page lets following run through.
        expect(props.onFollowHold).toHaveBeenLastCalledWith('edit')
        fireEvent.pointerUp(end, { pointerId: 1, clientX: 700 })
        expect(props.onGestureEnd).toHaveBeenCalledTimes(1)
        view.unmount()
        return props.onFollowHold
      }
      expect(drag(4)).toHaveBeenLastCalledWith('scroll')
      // With the whole piece in the pane following has nowhere to go: nothing to wait for.
      expect(drag(1)).not.toHaveBeenCalledWith('scroll')
    } finally {
      width.mockRestore()
    }
  })

  it('brings an end let go past the pane\'s right edge to that edge', () => {
    // The pane is 800 px across and, four times in, the loop 3,200: a bar is 200 px.
    const width = vi
      .spyOn(HTMLElement.prototype, 'clientWidth', 'get')
      .mockImplementation(function (this: HTMLElement) {
        return this.dataset.testid === 'timeline-view' ? 800 : 3200
      })
    try {
      const { props, view } = timeline({ bars: 16, zoom: 4 })
      const pane = screen.getByTestId('timeline-view')
      const end = screen.getByTestId('loop-brace-end')
      fireEvent.pointerDown(end, { button: 0, pointerId: 1, clientX: 790 })
      fireEvent.pointerMove(end, { pointerId: 1, clientX: 770 })
      // A bar longer under the pointer, and its end 27 px past the pane's right edge.
      view.rerender(<Timeline {...props} bars={17} />)
      pane.scrollLeft = 3400 - 827
      fireEvent.pointerUp(end, { pointerId: 1, clientX: 770 })
      expect(props.onGestureEnd).toHaveBeenCalledTimes(1)
      // Fitted again, the end of the loop is at the pane's right edge, not 27 px past it.
      expect(pane.scrollLeft).toBe(3200 - 800)
    } finally {
      width.mockRestore()
    }
  })

  it('has no end to take hold of where the length cannot be changed', () => {
    timeline({ onBarsChange: undefined })
    expect(screen.getByTestId('loop-brace')).toBeTruthy()
    expect(screen.queryByTestId('loop-brace-end')).toBeNull()
  })
})

describe('The zoom buttons in a piece of another length', () => {
  function bar(bars: number, zoom: number) {
    const onZoomChange = vi.fn()
    render(
      <Transport
        transport="stopped"
        playhead={createPlayheadStore()}
        loopEnabled
        onTransportChange={vi.fn()}
        onLoopEnabledChange={vi.fn()}
        bars={bars}
        zoom={zoom}
        onZoomChange={onZoomChange}
      />,
    )
    return { onZoomChange, zoomIn: screen.getByTestId('zoom-in') as HTMLButtonElement }
  }

  it('zoom in as far as one bar of a long piece, and say how far that is', () => {
    const { onZoomChange, zoomIn } = bar(64, 16)
    // Sixteen times is where sixteen bars stop; sixty four bars go on.
    expect(zoomIn.disabled).toBe(false)
    expect(infoOf('zoom-in')?.text).toContain('up to 64×')
    expect(infoOf('zoom-readout')?.text).toContain('up to 64×')
    fireEvent.click(zoomIn)
    expect(onZoomChange).toHaveBeenLastCalledWith(32)
    cleanup()
    const most = bar(64, 64)
    expect(most.zoomIn.disabled).toBe(true)
    expect(infoOf('zoom-in')?.text).toContain('as far as it goes, 64×')
  })

  it('stop at sixteen times in a piece of sixteen bars or fewer', () => {
    expect(bar(16, 16).zoomIn.disabled).toBe(true)
    cleanup()
    expect(bar(4, 16).zoomIn.disabled).toBe(true)
    cleanup()
    expect(bar(4, 8).zoomIn.disabled).toBe(false)
  })
})

describe('Dragging the end of the brace', () => {
  const PANE_PX = 800
  // Sixteen bars across the pane: 12.5 px a beat, 50 px a bar.
  const PX_PER_BEAT = PANE_PX / 64

  function setup(bars = 16) {
    const pane = {
      scrollLeft: 0,
      scrollWidth: PANE_PX,
      clientWidth: PANE_PX,
      getBoundingClientRect: () => ({ left: 0, right: PANE_PX, width: PANE_PX }),
    }
    const extent = { style: { width: '' } }
    const calls = {
      onBarsChange: vi.fn(),
      onGestureStart: vi.fn(),
      onGestureEnd: vi.fn(),
      onHold: vi.fn(),
      onScroll: vi.fn(),
    }
    const hook = renderHook(
      (props: { bars: number }) =>
        useLengthDrag({
          viewRef: { current: pane as unknown as HTMLDivElement },
          extentRef: { current: extent as unknown as HTMLDivElement },
          bars: props.bars,
          pxPerBeat: PX_PER_BEAT,
          ...calls,
        }),
      { initialProps: { bars } },
    )
    // The page sets the length it is handed, as the arrangement does.
    calls.onBarsChange.mockImplementation((next: number) => hook.rerender({ bars: next }))
    const target = { setPointerCapture: vi.fn(), hasPointerCapture: () => true, releasePointerCapture: vi.fn() }
    const pointer = (clientX: number, more: object = {}) =>
      ({ button: 0, pointerId: 1, clientX, preventDefault: vi.fn(), currentTarget: target, ...more }) as never
    const handle = () => hook.result.current.handleProps
    return { pane, extent, calls, hook, target, pointer, handle }
  }

  it('is no drag until the pointer has moved: a press on the end changes nothing', () => {
    const { calls, hook, pointer, handle } = setup()
    act(() => handle().onPointerDown(pointer(798)))
    act(() => handle().onPointerMove(pointer(800)))
    act(() => handle().onPointerUp(pointer(800)))
    expect(calls.onGestureStart).not.toHaveBeenCalled()
    expect(calls.onGestureEnd).not.toHaveBeenCalled()
    expect(calls.onBarsChange).not.toHaveBeenCalled()
    expect(hook.result.current.view).toBeNull()
  })

  it('puts the end on the bar under the pointer, as one edit, with the scale standing still', () => {
    const { calls, hook, target, pointer, handle } = setup()
    act(() => handle().onPointerDown(pointer(798)))
    expect(target.setPointerCapture).toHaveBeenCalledWith(1)
    act(() => handle().onPointerMove(pointer(600)))
    expect(calls.onHold).toHaveBeenCalledTimes(1)
    expect(calls.onGestureStart).toHaveBeenCalledTimes(1)
    expect(calls.onBarsChange).toHaveBeenLastCalledWith(12)
    // A beat is as wide as it was when the drag began, however long the piece now is.
    expect(hook.result.current.view).toEqual({ pxPerBeat: PX_PER_BEAT, extentPx: PANE_PX })
    act(() => handle().onPointerMove(pointer(149)))
    expect(calls.onBarsChange).toHaveBeenLastCalledWith(3)
    // Between two bars nothing is set again.
    act(() => handle().onPointerMove(pointer(155)))
    expect(calls.onBarsChange).toHaveBeenCalledTimes(2)
    // Never shorter than a bar.
    act(() => handle().onPointerMove(pointer(-40)))
    expect(calls.onBarsChange).toHaveBeenLastCalledWith(1)
    act(() => handle().onPointerUp(pointer(-40)))
    expect(calls.onGestureStart).toHaveBeenCalledTimes(1)
    expect(calls.onGestureEnd).toHaveBeenCalledTimes(1)
    expect(target.releasePointerCapture).toHaveBeenCalledWith(1)
    expect(hook.result.current.view).toBeNull()
  })

  it('scrolls on while the pointer is held at the edge of the pane, so the piece can be made longer than what is in view', () => {
    vi.useFakeTimers()
    const { pane, extent, calls, hook, pointer, handle } = setup()
    act(() => handle().onPointerDown(pointer(798)))
    // Past the pane's right edge the pointer counts as on it: sixteen bars still.
    act(() => handle().onPointerMove(pointer(900)))
    expect(calls.onBarsChange).not.toHaveBeenCalled()
    act(() => vi.advanceTimersByTime(50))
    // The pane has somewhere to scroll before it is scrolled.
    expect(extent.style.width).toBe('864px')
    expect(pane.scrollLeft).toBe(64)
    expect(calls.onScroll).toHaveBeenLastCalledWith(64)
    expect(calls.onBarsChange).toHaveBeenLastCalledWith(17)
    act(() => vi.advanceTimersByTime(200))
    expect(pane.scrollLeft).toBe(64 * 5)
    expect(calls.onBarsChange).toHaveBeenLastCalledWith(22)
    expect(hook.result.current.view?.extentPx).toBe(PANE_PX + 64 * 5)

    // Back inside the pane it stops scrolling, and the end follows the pointer where the pane now is.
    act(() => handle().onPointerMove(pointer(400)))
    expect(calls.onBarsChange).toHaveBeenLastCalledWith(14)
    act(() => vi.advanceTimersByTime(200))
    expect(pane.scrollLeft).toBe(64 * 5)
    // Held at the left edge it scrolls back, and the reach of the pane does not shrink under the pointer.
    act(() => handle().onPointerMove(pointer(10)))
    act(() => vi.advanceTimersByTime(50))
    expect(pane.scrollLeft).toBe(64 * 5 - 24)
    expect(hook.result.current.view?.extentPx).toBe(PANE_PX + 64 * 5)

    act(() => handle().onPointerUp(pointer(10)))
    const scrolled = pane.scrollLeft
    act(() => vi.advanceTimersByTime(500))
    expect(pane.scrollLeft).toBe(scrolled)
    expect(calls.onGestureEnd).toHaveBeenCalledTimes(1)
  })

  it('stops at the longest a piece can be', () => {
    vi.useFakeTimers()
    const { pane, calls, pointer, handle } = setup(250)
    // 250 bars at this scale are 12,500 px: the pane is scrolled to their end.
    pane.scrollWidth = 12500
    pane.scrollLeft = 12500 - PANE_PX
    act(() => handle().onPointerDown(pointer(798)))
    act(() => handle().onPointerMove(pointer(2000)))
    act(() => vi.advanceTimersByTime(2000))
    expect(calls.onBarsChange).toHaveBeenLastCalledWith(MAX_BARS)
    expect(pane.scrollLeft).toBeGreaterThan(12500 - PANE_PX)
    act(() => handle().onPointerUp(pointer(2000)))
  })

  it('takes only the pointer that pressed it, and only the main button', () => {
    const { calls, pointer, handle } = setup()
    act(() => handle().onPointerDown(pointer(798, { button: 2 })))
    act(() => handle().onPointerMove(pointer(600)))
    expect(calls.onBarsChange).not.toHaveBeenCalled()
    act(() => handle().onPointerDown(pointer(798)))
    act(() => handle().onPointerMove(pointer(600, { pointerId: 2 })))
    expect(calls.onBarsChange).not.toHaveBeenCalled()
    act(() => handle().onPointerUp(pointer(600, { pointerId: 2 })))
    act(() => handle().onPointerMove(pointer(600)))
    expect(calls.onBarsChange).toHaveBeenLastCalledWith(12)
    act(() => handle().onPointerCancel(pointer(600)))
    expect(calls.onGestureEnd).toHaveBeenCalledTimes(1)
  })
})
