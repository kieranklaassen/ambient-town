// @vitest-environment jsdom
//
// The moving playhead on the page. While the transport plays, where the
// playhead is changes on every frame, in a store of its own
// (`pages/live/playhead-store`): the playhead lines, the readout and the
// scroll that follows it listen to that store, and the timeline and the
// strokes on it are not rendered again as it moves.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { createPlayheadStore } from '@/pages/live/playhead-store'
import RealignField from '@/pages/live/realign-field'
import Timeline from '@/pages/live/timeline'
import { ROW_PX, createSampleRegion } from '@/pages/live/timeline-model'
import Transport from '@/pages/live/transport'

// How many times a stroke has been rendered: as many times as the timeline has, for each stroke on it.
const strokes = vi.hoisted(() => ({ renders: 0 }))
vi.mock('@/pages/live/timeline-clip', async (importOriginal) => {
  const actual = await importOriginal<typeof import('@/pages/live/timeline-clip')>()
  const TimelineClip = actual.default
  return {
    ...actual,
    default: (props: ComponentProps<typeof TimelineClip>) => {
      strokes.renders += 1
      return <TimelineClip {...props} />
    },
  }
})

// The pane is 800 px wide for a loop of 32 s: 25 px a second at a zoom of 1,
// and at a zoom of 2 a loop of 1600 px in it, 50 px a second.
const PANE_PX = 800
let zoomed = 1

beforeEach(() => {
  strokes.renders = 0
  zoomed = 1
  vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockImplementation(function (this: HTMLElement) {
    return this.dataset.testid === 'timeline-room' ? PANE_PX * zoomed : PANE_PX
  })
  vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(24 * ROW_PX)
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

function timeline(overrides: Partial<ComponentProps<typeof Timeline>> = {}) {
  const props: ComponentProps<typeof Timeline> = {
    regions: [createSampleRegion({ id: 'a', sampleId: 1, name: 'pad', startSec: 2, durationSec: 4, row: 3 })],
    clipFades: new Map(),
    sampleInfo: new Map([[1, { peaks: null, analysis: null, durationSec: 8 }]]),
    brushColours: new Map(),
    tool: 'select',
    brush: null,
    selectedId: null,
    depth: 1,
    playhead: createPlayheadStore(),
    startSec: 0,
    onSeek: vi.fn(),
    zoom: 1,
    onZoomChange: vi.fn(),
    follow: false,
    playing: false,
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
    ...overrides,
  }
  zoomed = props.zoom
  const view = render(<Timeline {...props} />)
  return { ...props, again: (next: Partial<ComponentProps<typeof Timeline>>) => view.rerender(<Timeline {...props} {...next} />) }
}

const leftOf = (testId: string) => screen.getByTestId(testId).style.left

describe('The playhead on the timeline', () => {
  it('moves as the store is told, on a whole pixel, and the strokes are not rendered again', () => {
    const { playhead } = timeline({ playing: true })
    expect(leftOf('playhead')).toBe('0px')

    // It has run on from where it was put: the start marker shows, which is the timeline's to draw, once.
    act(() => playhead.set(4))
    expect(leftOf('playhead')).toBe('100px')
    expect(leftOf('start-marker')).toBe('0px')

    const before = strokes.renders
    expect(before).toBeGreaterThan(0)
    // 4.016 s is 100.4 px, 4.033 s is 100.8 px, 5 s is 125 px.
    act(() => playhead.set(4.016))
    expect(leftOf('playhead')).toBe('100px')
    act(() => playhead.set(4.033))
    expect(leftOf('playhead')).toBe('101px')
    act(() => playhead.set(5))
    expect(leftOf('playhead')).toBe('125px')
    expect(strokes.renders).toBe(before)
  })

  it('draws it as before: a line down the field and a triangle on the ruler, each with what it is', () => {
    const { playhead } = timeline({ playhead: createPlayheadStore(8) })
    const line = screen.getByTestId('playhead')
    expect(line.className).toBe('pointer-events-none absolute inset-y-0 z-10 w-px bg-al-playhead')
    expect(line.getAttribute('aria-hidden')).toBe('true')
    expect(line.parentElement).toBe(screen.getByTestId('timeline-surface'))
    // The last thing on the field, over the strokes.
    expect(line.nextElementSibling).toBeNull()

    // On the ruler it stands just before the loop brace, at the same place.
    const triangle = screen.getByTestId('loop-brace').previousElementSibling as HTMLElement
    expect(triangle.className).toContain('border-t-al-playhead')
    expect(triangle.style.left).toBe('200px')
    expect(triangle.parentElement).toBe(screen.getByTestId('timeline-ruler'))
    act(() => playhead.set(16))
    expect(triangle.style.left).toBe('400px')
    expect(line.style.left).toBe('400px')
  })

  it('moves the playhead of each sound on a loop of its own with how long the timeline has run', () => {
    // One lane of 40 s: where it is in it, once the timeline has run this long.
    const lanePlayheads = (elapsedSec: number) => [{ sampleId: 7, colour: 3, positionSec: elapsedSec % 40 }]
    const { playhead } = timeline({ lanePlayheads, playing: true })
    const lane = () => screen.getByTestId('lane-playhead')
    expect(lane().style.left).toBe('0px')
    expect(lane().dataset.sampleId).toBe('7')
    expect(lane().style.background).toBe('var(--lm-brush-3)')
    // Just before the playhead itself, on the field and on the ruler.
    expect(lane().nextElementSibling).toBe(screen.getByTestId('playhead'))

    act(() => playhead.set(10))
    expect(lane().style.left).toBe('250px')
    const before = strokes.renders
    // The loop of 32 s came round: the playhead is back at 2 s, and the lane is 34 s into its 40.
    act(() => playhead.set(2, 32))
    expect(leftOf('playhead')).toBe('50px')
    expect(lane().style.left).toBe('850px')
    // The same place in the next pass again: only the lane moves.
    act(() => playhead.set(2, 64))
    expect(lane().style.left).toBe('650px')
    expect(strokes.renders).toBe(before)
  })
})

describe('Following the playhead', () => {
  const view = () => screen.getByTestId('timeline-view')

  it('holds a playing playhead in the middle of a pane zoomed in, as the store is told', () => {
    const { playhead } = timeline({ zoom: 2, follow: true, playing: true })
    expect(view().scrollLeft).toBe(0)
    // 20 s is 1000 px into a loop of 1600: out of the pane, so the view goes there at once, playhead in the middle.
    act(() => playhead.set(20))
    expect(view().scrollLeft).toBe(600)
    // Near the end of the loop the view stops and the playhead runs on to the edge.
    act(() => playhead.set(31))
    expect(view().scrollLeft).toBe(800)
  })

  it('turns the page to a playhead put out of sight while it is stopped', () => {
    // At a zoom of 4 the loop is 3200 px, 100 px a second.
    const { playhead } = timeline({ zoom: 4, follow: true })
    // 24 s is 2400 px: off the right of the pane. It is put a tenth of the pane in from the left.
    act(() => playhead.set(24))
    expect(view().scrollLeft).toBe(2320)
    // Still in sight: the view stays.
    act(() => playhead.set(30))
    expect(view().scrollLeft).toBe(2320)
    // Off the left.
    act(() => playhead.set(10))
    expect(view().scrollLeft).toBe(920)
  })

  it('goes by the playhead and the transport as they are together: Stop turns the page to where it comes back to', () => {
    const { playhead, again } = timeline({ zoom: 4, follow: true, playing: true })
    act(() => playhead.set(4))
    expect(view().scrollLeft).toBe(0)
    // Stop: the playhead is back where it was put, out of sight, in the same turn as the transport stops.
    // The stopped view turns the page to it; it is not brought to the middle as a playing one would be.
    act(() => {
      playhead.set(24)
      again({ playing: false })
    })
    expect(view().scrollLeft).toBe(2320)
  })

  it('scrolls a pane zoomed far in on every frame without rendering the timeline again: only the line that says what is in view moves', () => {
    // At a zoom of 8 the loop is 6400 px, 200 px a second.
    const { playhead } = timeline({ zoom: 8, follow: true, playing: true })
    const inView = () => screen.getByTestId('timeline-window').firstElementChild as HTMLElement
    expect(inView().className).toBe('absolute inset-y-0 bg-al-muted')
    expect(inView().style.left).toBe('0%')
    expect(inView().style.width).toBe('12.5%')

    // 20 s is 4000 px in: the view goes there, playhead in the middle, and the line with it.
    act(() => playhead.set(20))
    expect(view().scrollLeft).toBe(3600)
    expect(inView().style.left).toBe('56.25%')

    const before = strokes.renders
    // Near the end of the loop the view stops at its last pane.
    act(() => playhead.set(31))
    expect(view().scrollLeft).toBe(5600)
    expect(inView().style.left).toBe('87.5%')
    expect(inView().style.width).toBe('12.5%')
    expect(strokes.renders).toBe(before)
  })

  it('shows a note it is given under the hint on an empty field, and neither once there is a stroke', () => {
    const emptyNote = <span data-testid="note">Starts in E minor</span>
    const { again } = timeline({ regions: [], emptyNote })
    const hint = screen.getByTestId('timeline-empty')
    expect(hint.parentElement).toBe(screen.getByTestId('timeline-surface'))
    expect(hint.contains(screen.getByTestId('note'))).toBe(true)
    // The line first, the note under it.
    expect(hint.textContent).toBe('Pick a sample as your brush, or drag one hereStarts in E minor')
    expect(hint.firstElementChild?.className).toContain('flex-col')

    again({ regions: [createSampleRegion({ id: 'a', sampleId: 1, name: 'pad', startSec: 2, durationSec: 4, row: 3 })], emptyNote })
    expect(screen.queryByTestId('timeline-empty')).toBeNull()
    expect(screen.queryByTestId('note')).toBeNull()
  })

  it('moves that line and the hint on an empty field with a scroll by hand, which following still waits for', () => {
    const { onFollowHold } = timeline({ zoom: 4, follow: true, regions: [] })
    const hint = screen.getByTestId('timeline-empty')
    expect(hint.parentElement).toBe(screen.getByTestId('timeline-surface'))
    expect(hint.className).toBe('pointer-events-none absolute inset-y-0 flex items-center justify-center text-center text-[11px] text-al-dim')
    expect(hint.textContent).toBe('Pick a sample as your brush, or drag one here')
    // Over the part of the loop that is in the pane: a pane's width of a loop of four.
    expect(hint.style.left).toBe('0px')
    expect(hint.style.width).toBe('800px')

    view().scrollLeft = 1200
    fireEvent.scroll(view())
    expect(screen.getByTestId('timeline-empty')).toBe(hint)
    expect(hint.style.left).toBe('1200px')
    expect(hint.style.width).toBe('800px')
    expect((screen.getByTestId('timeline-window').firstElementChild as HTMLElement).style.left).toBe('37.5%')
    expect(onFollowHold).toHaveBeenCalledExactlyOnceWith('scroll')
  })

  it('leaves the pane alone when following is off, and measures nothing while the whole loop is in it', () => {
    const off = timeline({ zoom: 2 })
    act(() => off.playhead.set(24))
    expect(view().scrollLeft).toBe(0)
    cleanup()

    const width = vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get')
    const whole = timeline({ follow: true, playing: true })
    act(() => whole.playhead.set(24))
    const measured = width.mock.calls.length
    // Frame after frame, with nowhere to scroll to: the pane is not asked how wide it is.
    act(() => whole.playhead.set(24.016))
    act(() => whole.playhead.set(24.033))
    expect(width.mock.calls.length).toBe(measured)
    expect(view().scrollLeft).toBe(0)
  })
})

describe('The readouts that count with the playhead', () => {
  it('shows the playhead to the hundredth in the transport bar as the store is told', () => {
    const playhead = createPlayheadStore(3.5)
    render(<Transport transport="playing" playhead={playhead} loopEnabled onTransportChange={vi.fn()} onLoopEnabledChange={vi.fn()} />)
    const readout = screen.getByTestId('playhead-readout')
    const seconds = readout.firstElementChild as HTMLElement
    expect(seconds.className).toBe('text-al-control-value')
    expect(seconds.textContent).toBe('03.50')
    act(() => playhead.set(3.516))
    expect(seconds.textContent).toBe('03.52')
    act(() => playhead.set(12.004))
    expect(seconds.textContent).toBe('12.00')
    expect(readout.firstElementChild).toBe(seconds)
  })

  it('counts down to when the sounds next meet with how long the timeline has run', () => {
    const playhead = createPlayheadStore(18.6)
    render(<RealignField realign="10m" onChange={vi.fn()} loopEnabled playhead={playhead} meetsEverySec={600} />)
    const meets = screen.getByTestId('realign-meets')
    expect(meets.textContent).toBe('meets in9:41')
    act(() => playhead.set(19.7))
    expect(meets.textContent).toBe('meets in9:40')
    // The loop came round: the run is a pass on, wherever the playhead is in it.
    act(() => playhead.set(1, 32))
    expect(meets.textContent).toBe('meets in9:27')
  })
})
