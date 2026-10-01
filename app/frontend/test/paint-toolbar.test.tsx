// @vitest-environment jsdom
//
// The paint toolbar's hint line, what it offers for a selected stroke and its
// depth field, the handles and automation guides laid over a stroke on the
// field, and the depth ruler beside it.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import DepthRuler, { depthMarks, depthWeavePath, panX } from '@/pages/live/depth-ruler'
import { DEPTH_ROWS, placeAt, strokePlace } from '@/pages/live/paint-depth'
import PaintToolbar from '@/pages/live/paint-toolbar'
import { TOOL_HINTS, toolHint } from '@/pages/live/paint-tools'
import StrokeHandles, { AutomationGuide, FADE_KNOB_PX } from '@/pages/live/stroke-handles'
import { ROW_PX, createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { clipHandles, clipShape } from '@/pages/live/use-clip-drag'

afterEach(cleanup)

function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4, row: 3 }),
    durationSec: 8,
    sourceDurationSec: 8,
    ...overrides,
  }
}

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
    onAutomateSelected: vi.fn(),
    depth: 1,
    onDepthChange: vi.fn(),
    mixShown: false,
    onMixShownChange: vi.fn(),
    ...overrides,
  }
  render(<PaintToolbar {...props} />)
  return props
}

describe('PaintToolbar Mix cell', () => {
  it('asks for the mix in the bottom bar, and is not lit while the chain shows', () => {
    const props = toolbar()
    const cell = screen.getByTestId('mixer-toggle')
    expect(cell.textContent).toBe('Mix')
    expect(cell.getAttribute('aria-pressed')).toBe('false')
    expect(cell.className).not.toContain('al-cell--on')
    fireEvent.click(cell)
    expect(props.onMixShownChange).toHaveBeenCalledWith(true)
  })

  it('is lit while the mix shows, and a click brings the chain back', () => {
    const props = toolbar({ mixShown: true })
    const cell = screen.getByTestId('mixer-toggle')
    expect(cell.getAttribute('aria-pressed')).toBe('true')
    expect(cell.className).toContain('al-cell--on')
    fireEvent.click(cell)
    expect(props.onMixShownChange).toHaveBeenCalledWith(false)
  })
})

describe('PaintToolbar hint', () => {
  it('shows what the tool does and reads it out when it changes', () => {
    toolbar()
    const hint = screen.getByTestId('tool-hint')
    expect(hint.textContent).toBe(TOOL_HINTS.select)
    expect(hint.getAttribute('aria-live')).toBe('polite')
    // Cut short by a narrow bar, the whole line is still there to read.
    expect(hint.getAttribute('title')).toBe(TOOL_HINTS.select)
    expect(hint.className).toContain('truncate')
  })

  it('shows what is under the pointer without reading every move out', () => {
    toolbar({ hint: toolHint('select', 'fade-in'), hintIsHover: true })
    const hint = screen.getByTestId('tool-hint')
    expect(hint.textContent).toBe('Drag to fade in. Double-click resets.')
    expect(hint.getAttribute('aria-live')).toBe('off')
  })
})

describe('PaintToolbar selection', () => {
  it('has nothing to offer without a selected stroke', () => {
    toolbar()
    expect(screen.queryByTestId('selection-actions')).toBeNull()
    expect(screen.queryByTestId('fade-in-field')).toBeNull()
  })

  it('shows the selected stroke’s fades in seconds, stepped by half a second up to the room it has', () => {
    toolbar({ selected: stroke({ fadeInSec: 1.5, fadeOutSec: 0.25 }) })
    const fadeIn = screen.getByTestId('fade-in-field') as HTMLInputElement
    const fadeOut = screen.getByTestId('fade-out-field') as HTMLInputElement
    expect(fadeIn.value).toBe('1.5')
    expect(fadeOut.value).toBe('0.25')
    for (const field of [fadeIn, fadeOut]) {
      expect(field.type).toBe('number')
      expect(field.min).toBe('0')
      expect(field.step).toBe('0.5')
    }
    // Each fade has the stroke's length less the other fade to grow into.
    expect(fadeIn.max).toBe('7.75')
    expect(fadeOut.max).toBe('6.5')
    expect(screen.getByLabelText('Fade in')).toBe(fadeIn)
    expect(screen.getByLabelText('Fade out')).toBe(fadeOut)
  })

  it('hands a typed fade on in seconds and waits out a number half typed', () => {
    const props = toolbar({ selected: stroke() })
    const fadeIn = screen.getByTestId('fade-in-field') as HTMLInputElement
    fireEvent.change(fadeIn, { target: { value: '2' } })
    expect(props.onFadeInSelected).toHaveBeenLastCalledWith(2)
    fireEvent.change(fadeIn, { target: { value: '' } })
    expect(props.onFadeInSelected).toHaveBeenCalledTimes(1)
    // The stroke still has no fade; the field shows that again once it is left.
    fireEvent.blur(fadeIn)
    expect(fadeIn.value).toBe('0')

    fireEvent.change(screen.getByTestId('fade-out-field'), { target: { value: '0.5' } })
    expect(props.onFadeOutSelected).toHaveBeenLastCalledWith(0.5)
    expect(props.onFadeInSelected).toHaveBeenCalledTimes(1)
  })

  it('takes a fade typed past the room left by the other one as far as it goes', () => {
    const props = toolbar({ selected: stroke({ fadeOutSec: 3 }) })
    const fadeIn = screen.getByTestId('fade-in-field') as HTMLInputElement
    fireEvent.change(fadeIn, { target: { value: '7' } })
    expect(props.onFadeInSelected).toHaveBeenLastCalledWith(5)
    // The field goes back to what the stroke holds, not the number typed.
    expect(fadeIn.value).toBe('0')
  })

  it('switches to the automate tool for the selected stroke', () => {
    const props = toolbar({ selected: stroke() })
    const automate = screen.getByTestId('automate-stroke')
    expect(automate.getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(automate)
    expect(props.onAutomateSelected).toHaveBeenCalledTimes(1)
  })

  it('keeps mute, reverse, duplicate and delete, and clear auto once there is automation', () => {
    const props = toolbar({ selected: stroke({ automation: [[0.5, 0.5]] }) })
    for (const [name, handler] of [
      ['Mute', props.onMuteSelected],
      ['Reverse', props.onReverseSelected],
      ['Duplicate', props.onDuplicateSelected],
      ['Clear auto', props.onClearAutomation],
      ['Delete', props.onDeleteSelected],
    ] as const) {
      fireEvent.click(screen.getByRole('button', { name }))
      expect(handler, name).toHaveBeenCalledTimes(1)
    }
    cleanup()
    toolbar({ selected: stroke() })
    expect(screen.queryByRole('button', { name: 'Clear auto' })).toBeNull()
  })
})

describe('StrokeHandles', () => {
  const pxPerSec = 25
  const left = (testId: string) => parseFloat(screen.getByTestId(testId).style.left)

  it('lies over the stroke and takes no pointer events from it', () => {
    const clip = stroke()
    render(<StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot={null} dragging={null} />)
    const overlay = screen.getByTestId('stroke-handles')
    expect(overlay.style.left).toBe('100px')
    expect(overlay.style.top).toBe(`${3 * ROW_PX}px`)
    expect(overlay.style.width).toBe('200px')
    expect(overlay.style.height).toBe(`${2 * ROW_PX}px`)
    expect(overlay.className).toContain('pointer-events-none')
    expect(overlay.getAttribute('aria-hidden')).toBe('true')
  })

  it('centres each fade knob where that fade is grabbed', () => {
    for (const fades of [
      { fadeInSec: 0, fadeOutSec: 0 },
      { fadeInSec: 2, fadeOutSec: 3 },
    ]) {
      const clip = stroke(fades)
      render(<StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot={null} dragging={null} />)
      const { fadeInX, fadeOutX } = clipHandles(clipShape(clip, clip, 200, 2 * ROW_PX, 1 / pxPerSec))
      expect(Math.abs(left('fade-handle-in') + FADE_KNOB_PX / 2 - fadeInX)).toBeLessThanOrEqual(0.5)
      expect(Math.abs(left('fade-handle-out') + FADE_KNOB_PX / 2 - fadeOutX)).toBeLessThanOrEqual(0.5)
      expect(screen.getAllByTestId('trim-grip-start')).toHaveLength(2)
      expect(screen.getAllByTestId('trim-grip-end')).toHaveLength(2)
      cleanup()
    }
  })

  it('follows the fade the stroke draws when a crossfade made it longer', () => {
    const clip = stroke()
    render(
      <StrokeHandles
        clip={clip}
        fades={{ fadeInSec: 4, fadeOutSec: 0 }}
        pxPerSec={pxPerSec}
        hot={null}
        dragging={null}
      />,
    )
    expect(Math.abs(left('fade-handle-in') + FADE_KNOB_PX / 2 - 100)).toBeLessThanOrEqual(0.5)
  })

  it('reads the length out beside the fade being dragged, and no other time', () => {
    const clip = stroke({ fadeInSec: 1.5, fadeOutSec: 0.5 })
    const view = render(
      <StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot="fade-in" dragging={null} />,
    )
    expect(screen.queryByTestId('fade-readout')).toBeNull()
    view.rerender(
      <StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot="fade-in" dragging="fade-in" />,
    )
    expect(screen.getByTestId('fade-readout').textContent).toBe('1.5 s')
    view.rerender(
      <StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot="fade-out" dragging="fade-out" />,
    )
    expect(screen.getByTestId('fade-readout').textContent).toBe('0.5 s')
    view.rerender(
      <StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot="move" dragging="move" />,
    )
    expect(screen.queryByTestId('fade-readout')).toBeNull()
  })

  it('draws nothing on a stroke that can only be moved, and no grips on a short one', () => {
    const waiting = stroke({ sourceDurationSec: null })
    render(
      <StrokeHandles clip={waiting} fades={waiting} pxPerSec={pxPerSec} hot={null} dragging={null} />,
    )
    expect(screen.queryByTestId('stroke-handles')).toBeNull()
    cleanup()

    const short = stroke({ durationSec: 1 })
    render(<StrokeHandles clip={short} fades={short} pxPerSec={pxPerSec} hot={null} dragging={null} />)
    expect(screen.getByTestId('fade-handle-in')).toBeTruthy()
    expect(screen.queryByTestId('trim-grip-start')).toBeNull()
  })
})

describe('AutomationGuide', () => {
  it('draws the rest line only while the stroke has no points', () => {
    const view = render(<AutomationGuide clip={stroke()} pxPerSec={25} ghost={null} hotNode={-1} />)
    expect(screen.getByTestId('automation-rest-line').getAttribute('stroke-dasharray')).toBe('3 3')
    view.rerender(
      <AutomationGuide
        clip={stroke({ automation: [[0.5, 0.5]] })}
        pxPerSec={25}
        ghost={null}
        hotNode={-1}
      />,
    )
    expect(screen.queryByTestId('automation-rest-line')).toBeNull()
  })

  it('shows a ghost where a click would add a point and marks the point under the pointer', () => {
    const clip = stroke({ automation: [[0.5, 0.5]] })
    const view = render(<AutomationGuide clip={clip} pxPerSec={25} ghost={[60, 12]} hotNode={-1} />)
    const ghost = screen.getByTestId('automation-ghost')
    expect(Number(ghost.getAttribute('x')) + Number(ghost.getAttribute('width')) / 2).toBe(60)
    expect(Number(ghost.getAttribute('y')) + Number(ghost.getAttribute('height')) / 2).toBe(12)
    expect(screen.queryByTestId('automation-hot-point')).toBeNull()

    view.rerender(<AutomationGuide clip={clip} pxPerSec={25} ghost={null} hotNode={0} />)
    expect(screen.queryByTestId('automation-ghost')).toBeNull()
    const hot = screen.getByTestId('automation-hot-point')
    // The one point sits half way along a 200 px stroke, at half level.
    expect(Number(hot.getAttribute('x')) + Number(hot.getAttribute('width')) / 2).toBe(100)
    expect(Number(hot.getAttribute('y')) + Number(hot.getAttribute('height')) / 2).toBe(20)
  })
})

describe('PaintToolbar depth', () => {
  it('shows the depth in percent whatever is selected, stepped by ten', () => {
    toolbar({ depth: 0.5 })
    const field = screen.getByTestId<HTMLInputElement>('depth-field')
    expect(field.value).toBe('50')
    expect(field.min).toBe('0')
    expect(field.max).toBe('100')
    expect(field.step).toBe('10')
    cleanup()
    toolbar({ depth: 1, selected: stroke() })
    expect(screen.getByTestId<HTMLInputElement>('depth-field').value).toBe('100')
  })

  it('hands a typed depth on as a part of one and waits out a field cleared to type', () => {
    const props = toolbar({ depth: 1 })
    const field = screen.getByTestId<HTMLInputElement>('depth-field')
    fireEvent.change(field, { target: { value: '' } })
    expect(props.onDepthChange).not.toHaveBeenCalled()
    expect(field.value).toBe('')
    fireEvent.change(field, { target: { value: '40' } })
    expect(props.onDepthChange).toHaveBeenLastCalledWith(0.4)
    // Past its ends it is taken as far as it goes, and shown as what was taken.
    fireEvent.change(field, { target: { value: '250' } })
    expect(props.onDepthChange).toHaveBeenLastCalledWith(1)
    expect(field.value).toBe('100')
  })
})

describe('DepthRuler', () => {
  const fieldPx = 30 * ROW_PX

  it('marks the level every six rows from where a top stroke has its middle, down to the back', () => {
    expect(depthMarks(fieldPx, 1)).toEqual([
      { y: 1 * ROW_PX, label: '0' },
      { y: 7 * ROW_PX, label: '-3' },
      { y: 13 * ROW_PX, label: '-6' },
      { y: 19 * ROW_PX, label: '-9' },
      { y: 25 * ROW_PX, label: '-12' },
    ])
    // Half the depth is half the fall; a short field has the marks that fit it.
    expect(depthMarks(fieldPx, 0.5).map((mark) => mark.label)).toEqual(['0', '-1.5', '-3', '-4.5', '-6'])
    expect(depthMarks(10 * ROW_PX, 1).map((mark) => mark.label)).toEqual(['0', '-3'])
    // On a flat field every row plays the same.
    expect(depthMarks(fieldPx, 0)).toEqual([{ y: ROW_PX, label: '0' }])
  })

  it('draws the line the pan follows down the field, straight on a flat one', () => {
    const points = (path: string) =>
      path.split(/[ML]/).filter(Boolean).map((point) => point.trim().split(' ').map(Number))
    const weave = points(depthWeavePath(fieldPx, 1))
    expect(weave[0]).toEqual([panX(0), 0])
    expect(weave.at(-1)?.[1]).toBe(fieldPx)
    for (const [x, y] of weave) {
      // Written to a tenth of a px.
      expect(Math.abs(x - panX(placeAt(y / ROW_PX).pan))).toBeLessThanOrEqual(0.051)
    }
    // It reaches both sides, further at the back than near the front.
    const xs = weave.map(([x]) => x)
    expect(Math.max(...xs)).toBeGreaterThan(panX(0.6))
    expect(Math.min(...xs)).toBeLessThan(panX(-0.6))
    expect(points(depthWeavePath(fieldPx, 0)).every(([x]) => x === panX(0))).toBe(true)
  })

  it('points out where the selected stroke sits, and nothing without one', () => {
    const low = { row: DEPTH_ROWS - 4, rows: 2 }
    const place = strokePlace(low)
    render(<DepthRuler amount={1} heightPx={fieldPx} marked={low} />)
    const marker = screen.getByTestId('depth-marker')
    expect(Number(marker.getAttribute('cy'))).toBe((low.row + 1) * ROW_PX)
    expect(Number(marker.getAttribute('cx'))).toBeCloseTo(panX(place.pan), 6)
    expect(marker.getAttribute('data-level')).toBe(String(place.levelDb))
    expect(screen.getAllByTestId('depth-mark')).toHaveLength(5)
    cleanup()
    render(<DepthRuler amount={1} heightPx={fieldPx} marked={null} />)
    expect(screen.queryByTestId('depth-marker')).toBeNull()
  })
})
