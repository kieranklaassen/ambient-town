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

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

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
  vi.unstubAllGlobals()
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
/** Where the playhead is: it is moved by a transform, on the page and with no render. */
const playheadAt = (mark: HTMLElement = screen.getByTestId('playhead')) => mark.style.transform

describe('The playhead on the timeline', () => {
  it('moves as the store is told, on a whole pixel, and the strokes are not rendered again', () => {
    const { playhead } = timeline({ playing: true })
    expect(playheadAt()).toBe('translateX(0px)')

    // It has run on from where it was put: the start marker shows, which is the timeline's to draw, once.
    act(() => playhead.set(4))
    expect(playheadAt()).toBe('translateX(100px)')
    expect(leftOf('start-marker')).toBe('0px')

    const before = strokes.renders
    expect(before).toBeGreaterThan(0)
    // 4.016 s is 100.4 px, 4.033 s is 100.8 px, 5 s is 125 px.
    act(() => playhead.set(4.016))
    expect(playheadAt()).toBe('translateX(100px)')
    act(() => playhead.set(4.033))
    expect(playheadAt()).toBe('translateX(101px)')
    act(() => playhead.set(5))
    expect(playheadAt()).toBe('translateX(125px)')
    expect(strokes.renders).toBe(before)
  })

  it('moves with no render at all: the store tells the line itself, outside React', () => {
    const { playhead } = timeline({ playing: true })
    // No `act`: nothing waits to be rendered.
    playhead.set(5)
    expect(playheadAt()).toBe('translateX(125px)')
  })

  it('draws it as a line down the field and its round head on the ruler, each with what it is', () => {
    const { playhead } = timeline({ playhead: createPlayheadStore(8) })
    const line = screen.getByTestId('playhead')
    // From the left edge, a layer of its own (`al-playhead`), moved to its place, a pixel wide and in no hand's way.
    expect(line.className).toBe('al-playhead al-playhead--line')
    const css = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/tools.css'), 'utf8')
    const rule = (selector: string) => css.slice(css.indexOf(`\n.workstation-shell.sg-grid ${selector} {`)).match(/\{([^}]*)\}/)![1]
    for (const said of ['inset-block: 0;', 'inset-inline-start: 0;', 'inline-size: 1px;', 'background: var(--pro-playhead);', 'pointer-events: none;']) {
      expect(rule('.al-playhead--line'), said).toContain(said)
    }
    expect(line.getAttribute('aria-hidden')).toBe('true')
    expect(line.parentElement).toBe(screen.getByTestId('timeline-surface'))
    // The last thing on the field, over the strokes.
    expect(line.nextElementSibling).toBeNull()

    // On the ruler it stands just before the loop brace, at the same place.
    const head = screen.getByTestId('loop-brace').previousElementSibling!.lastElementChild as HTMLElement
    expect(head.className).toBe('al-playhead al-ruler__head')
    // The middle of the dot is over the line: nine px wide, it begins four to its left.
    expect(rule('.al-playhead.al-ruler__head')).toContain('inset-inline-start: 0;')
    expect(rule(':is(.al-ruler__head, .al-ruler__start)')).toMatch(/inline-size: 9px;[^}]*margin-inline-start: -4px;/)
    expect(playheadAt(head)).toBe('translateX(200px)')
    expect(playheadAt(line)).toBe('translateX(200px)')
    expect(head.parentElement!.className).toBe('pointer-events-none absolute inset-0 overflow-clip')
    expect(head.parentElement!.parentElement).toBe(screen.getByTestId('timeline-ruler'))
    act(() => playhead.set(16))
    expect(playheadAt(head)).toBe('translateX(400px)')
    expect(playheadAt(line)).toBe('translateX(400px)')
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
    expect(playheadAt()).toBe('translateX(50px)')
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

  it('goes to a playhead put out of sight while it is stopped, and puts it in the middle', () => {
    // At a zoom of 4 the loop is 3200 px, 100 px a second.
    const { playhead } = timeline({ zoom: 4, follow: true })
    // 24 s is 2400 px: off the right of the pane. It is put in the middle, where playing would hold it.
    act(() => playhead.set(24))
    expect(view().scrollLeft).toBe(2000)
    // Still in sight: the view stays.
    act(() => playhead.set(27))
    expect(view().scrollLeft).toBe(2000)
    // Off the left.
    act(() => playhead.set(10))
    expect(view().scrollLeft).toBe(600)
  })

  it('is in place at once on Play, with nothing eased: the playhead is in the middle on that same turn', () => {
    const { playhead, again } = timeline({ zoom: 4, follow: true })
    // Put somewhere in sight while stopped: the view stays where it is.
    act(() => playhead.set(7))
    expect(view().scrollLeft).toBe(0)
    // Play: 700 px in, the view holds it in the middle from the first frame.
    act(() => again({ playing: true }))
    expect(view().scrollLeft).toBe(300)
    // And the frames after move the view by what the playhead moved, told by the store with no render.
    playhead.set(7.5)
    expect(view().scrollLeft).toBe(350)
  })

  it('goes on Stop to where Play will hold the playhead, so that the next Play moves nothing', () => {
    const { playhead, again } = timeline({ zoom: 4, follow: true, playing: true })
    act(() => playhead.set(12))
    expect(view().scrollLeft).toBe(800)
    // Stop: the playhead is back where it was put, still in sight, in the same turn as the transport stops.
    act(() => {
      playhead.set(10)
      again({ playing: false })
    })
    expect(view().scrollLeft).toBe(600)
    // Out of sight is no different.
    act(() => again({ playing: true }))
    act(() => playhead.set(26))
    act(() => {
      playhead.set(4)
      again({ playing: false })
    })
    expect(view().scrollLeft).toBe(0)
    act(() => again({ playing: true }))
    expect(view().scrollLeft).toBe(0)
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
    // The frames after: the view and the line move as the store tells them, with no render (so no `act`).
    playhead.set(20.016)
    expect(view().scrollLeft).toBe(3603)
    playhead.set(20.5)
    expect(view().scrollLeft).toBe(3700)
    expect(inView().style.left).toBe('57.8125%')
    expect(inView().style.width).toBe('12.5%')
    act(() => {})
    expect(strokes.renders).toBe(before)

    // Near the end of the loop the view stops at its last pane.
    act(() => playhead.set(31))
    expect(view().scrollLeft).toBe(5600)
    expect(inView().style.left).toBe('87.5%')
    expect(inView().style.width).toBe('12.5%')
  })

  it('draws only the strokes near the pane when it is zoomed far in, and the others as the view comes to them', async () => {
    const regions = [0, 8, 16, 24].map((startSec, index) =>
      createSampleRegion({ id: `s${index}`, sampleId: 1, name: 'pad', startSec, durationSec: 4, row: index }),
    )
    // At a zoom of 16 the loop is 12800 px, 400 px a second, in a pane of 800: sixteen panes.
    const { playhead } = timeline({ zoom: 16, follow: true, playing: true, regions })
    const strokesOnField = () => screen.getAllByTestId('timeline-clip')
    const drawn = () => strokesOnField().filter((stroke) => stroke.dataset.outOfView === undefined).map((stroke) => stroke.dataset.region)
    // Every stroke has its place on the field, drawn or not.
    expect(strokesOnField().map((stroke) => stroke.dataset.region)).toEqual(['s0', 's1', 's2', 's3'])
    const place = strokesOnField()[3]
    expect(place.style.left).toBe('9600px')
    expect(place.style.width).toBe('1600px')
    // At the start: the stroke in the pane and nothing far off.
    expect(drawn()).toEqual(['s0'])

    // 15 s is 6000 px in, the view 5600: the stroke from 16 s (6400 px) is a pane ahead, and drawn.
    // The start of the loop stays drawn: the view lands there when the loop comes round.
    // (The strokes of a new pane are drawn at the end of the turn the view moved in, before a frame is painted.)
    await act(async () => playhead.set(15))
    expect(view().scrollLeft).toBe(5600)
    expect(drawn()).toEqual(['s0', 's2'])

    // The loop came round: what is at the start is there already.
    await act(async () => playhead.set(0.5, 32))
    expect(view().scrollLeft).toBe(0)
    expect(drawn()).toEqual(['s0'])
  })

  it('has the strokes of the pane a jump lands in drawn before the turn is over, with no turn of React between', async () => {
    const regions = [0, 20].map((startSec, index) =>
      createSampleRegion({ id: `s${index}`, sampleId: 1, name: 'pad', startSec, durationSec: 4, row: index }),
    )
    const { playhead } = timeline({ zoom: 16, follow: true, playing: true, regions })
    const drawn = () =>
      screen.getAllByTestId('timeline-clip').filter((stroke) => stroke.dataset.outOfView === undefined).map((stroke) => stroke.dataset.region)
    expect(drawn()).toEqual(['s0'])

    // As a frame of the playhead or a jump to a marker moves it: outside any render, and nothing waits for React.
    const react = globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }
    react.IS_REACT_ACT_ENVIRONMENT = false
    try {
      playhead.set(21)
      expect(view().scrollLeft).toBe(8000)
      // The rest of the turn, which a frame runs before it paints.
      await Promise.resolve()
      expect(drawn()).toEqual(['s0', 's1'])
    } finally {
      react.IS_REACT_ACT_ENVIRONMENT = true
    }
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

  it('moves that line and the hint on an empty field with a scroll by hand, which following still waits for', async () => {
    const { onFollowHold } = timeline({ zoom: 4, follow: true, regions: [] })
    const hint = screen.getByTestId('timeline-empty')
    expect(hint.parentElement).toBe(screen.getByTestId('timeline-surface'))
    expect(hint.className).toBe('al-empty pointer-events-none absolute inset-y-0 flex items-center justify-center text-center text-[11px] text-al-dim')
    expect(hint.textContent).toBe('Pick a sample as your brush, or drag one here')
    // Over the part of the loop that is in the pane: a pane's width of a loop of four.
    expect(hint.style.left).toBe('0px')
    expect(hint.style.width).toBe('800px')

    // (To the end of the turn: the field draws for the pane the scroll came to before a frame is painted.)
    await act(async () => {
      view().scrollLeft = 1200
      fireEvent.scroll(view())
    })
    expect(screen.getByTestId('timeline-empty')).toBe(hint)
    expect(hint.style.left).toBe('1200px')
    expect(hint.style.width).toBe('800px')
    expect((screen.getByTestId('timeline-window').firstElementChild as HTMLElement).style.left).toBe('37.5%')
    expect(onFollowHold).toHaveBeenCalledExactlyOnceWith('scroll')
  })

  it('takes a pane that stops at its own end for its own move, and a hand on the pane for a hand', async () => {
    // The loop is 3200 px to the timeline, and the pane lets it scroll ten short of that.
    vi.spyOn(HTMLElement.prototype, 'scrollWidth', 'get').mockReturnValue(3190)
    const { playhead, onFollowHold } = timeline({ zoom: 4, follow: true, playing: true })
    // Near the end the view is asked to the loop's last pane.
    await act(async () => playhead.set(31))
    expect(view().scrollLeft).toBe(2400)
    // The browser stops it at what the pane has, and says so.
    await act(async () => {
      view().scrollLeft = 2390
      fireEvent.scroll(view())
    })
    expect(onFollowHold).not.toHaveBeenCalled()
    // A hand that moves it from there is still a hand.
    await act(async () => {
      view().scrollLeft = 1000
      fireEvent.scroll(view())
    })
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

describe('Ctrl and the wheel', () => {
  it('zooms once for a frame, by all the turns that came before it, and tells of it in that frame', () => {
    // Frames come when the test says so.
    const asked: FrameRequestCallback[] = []
    vi.stubGlobal('requestAnimationFrame', (run: FrameRequestCallback) => asked.push(run))
    const { onZoomChange } = timeline()
    const view = screen.getByTestId('timeline-view')
    fireEvent.wheel(view, { ctrlKey: true, deltaY: -100, clientX: 400 })
    fireEvent.wheel(view, { ctrlKey: true, deltaY: -100, clientX: 400 })
    // Heard, and not yet told: the frame has not come, and one frame is asked for the two turns.
    expect(onZoomChange).not.toHaveBeenCalled()
    expect(asked).toHaveLength(1)
    act(() => asked.splice(0).forEach((run) => run(0)))
    // Each turn built on the one before: to 1.649 and from there to 2.719.
    expect(onZoomChange).toHaveBeenCalledTimes(1)
    expect(onZoomChange).toHaveBeenLastCalledWith(2.719)
    // The frame after it has nothing to tell.
    expect(asked).toHaveLength(0)
  })

  it('tells of nothing when the turns of a frame end where the loop is drawn', () => {
    const asked: FrameRequestCallback[] = []
    vi.stubGlobal('requestAnimationFrame', (run: FrameRequestCallback) => asked.push(run))
    const { onZoomChange } = timeline({ zoom: 2 })
    const view = screen.getByTestId('timeline-view')
    fireEvent.wheel(view, { ctrlKey: true, deltaY: -100, clientX: 400 })
    fireEvent.wheel(view, { ctrlKey: true, deltaY: 100, clientX: 400 })
    act(() => asked.splice(0).forEach((run) => run(0)))
    expect(onZoomChange).not.toHaveBeenCalled()
  })

  it('keeps the place under the pointer there through a run of turns, with the scroll on whole pixels', () => {
    const asked: FrameRequestCallback[] = []
    vi.stubGlobal('requestAnimationFrame', (run: FrameRequestCallback) => asked.push(run))
    const onZoomChange = vi.fn()
    const { again } = timeline({ onZoomChange })
    const view = screen.getByTestId('timeline-view')
    // As a browser has it: the pane is somewhere on the page, and it scrolls by whole pixels.
    vi.spyOn(view, 'getBoundingClientRect').mockReturnValue({ left: 40, width: PANE_PX } as DOMRect)
    let scrolled = 0
    Object.defineProperty(view, 'scrollLeft', { configurable: true, get: () => scrolled, set: (px: number) => (scrolled = Math.round(px)) })
    // 317 px into the pane at a zoom of 1: 12.68 s into the loop.
    const pointedPx = 317
    const pointedSec = pointedPx / 25
    let most = 0
    for (let turn = 0; turn < 40; turn += 1) {
      fireEvent.wheel(view, { ctrlKey: true, deltaY: -13, clientX: 40 + pointedPx })
      act(() => asked.splice(0).forEach((run) => run(0)))
      zoomed = onZoomChange.mock.lastCall?.[0]
      again({ zoom: zoomed, onZoomChange })
      most = Math.max(most, Math.abs(pointedSec * 25 * zoomed - scrolled - pointedPx))
    }
    expect(onZoomChange).toHaveBeenCalledTimes(40)
    expect(zoomed).toBeGreaterThan(13)
    // Never more than the half pixel the scroll is rounded by: no turn adds its own to the last.
    expect(most).toBeLessThanOrEqual(0.5)

    // The pointer goes elsewhere: the place under it there is counted on from the one kept, and stays as well.
    const movedPx = 600
    const movedSec = pointedSec + (movedPx - pointedPx) / (25 * zoomed)
    let mostMoved = 0
    for (let turn = 0; turn < 20; turn += 1) {
      fireEvent.wheel(view, { ctrlKey: true, deltaY: 13, clientX: 40 + movedPx })
      act(() => asked.splice(0).forEach((run) => run(0)))
      zoomed = onZoomChange.mock.lastCall?.[0]
      again({ zoom: zoomed, onZoomChange })
      mostMoved = Math.max(mostMoved, Math.abs(movedSec * 25 * zoomed - scrolled - movedPx))
    }
    expect(mostMoved).toBeLessThanOrEqual(0.5)
  })

  it('reads the place off the pane again once the loop has been scrolled by hand', () => {
    const asked: FrameRequestCallback[] = []
    vi.stubGlobal('requestAnimationFrame', (run: FrameRequestCallback) => asked.push(run))
    const onZoomChange = vi.fn()
    const { again } = timeline({ zoom: 4, onZoomChange })
    const view = screen.getByTestId('timeline-view')
    vi.spyOn(view, 'getBoundingClientRect').mockReturnValue({ left: 0, width: PANE_PX } as DOMRect)
    const turn = () => {
      fireEvent.wheel(view, { ctrlKey: true, deltaY: -100, clientX: 400 })
      act(() => asked.splice(0).forEach((run) => run(0)))
      zoomed = onZoomChange.mock.lastCall?.[0]
      again({ zoom: zoomed, onZoomChange })
    }
    act(() => {
      view.scrollLeft = 1000
      fireEvent.scroll(view)
    })
    // 1400 px along a loop of 3200: 14 s, kept in the middle of the pane.
    turn()
    expect(view.scrollLeft).toBeCloseTo(14 * 25 * zoomed - 400, 6)
    act(() => {
      view.scrollLeft = 200
      fireEvent.scroll(view)
    })
    // Scrolled since: what is under the pointer now is 600 px along at this zoom, not the place kept.
    const sec = 600 / (25 * zoomed)
    turn()
    expect(view.scrollLeft).toBeCloseTo(sec * 25 * zoomed - 400, 6)
  })
})

describe('The readouts that count with the playhead', () => {
  it('shows the playhead to the hundredth in the transport bar as the store is told', () => {
    const playhead = createPlayheadStore(3.5)
    render(<Transport transport="playing" playhead={playhead} loopEnabled onTransportChange={vi.fn()} onLoopEnabledChange={vi.fn()} />)
    const readout = screen.getByTestId('playhead-readout')
    const seconds = readout.firstElementChild as HTMLElement
    // A cell as wide as its figures (`al-ticking`), written to as the playhead moves: no render, so no `act`.
    expect([...seconds.classList]).toContain('al-ticking')
    expect(seconds.textContent).toBe('0:03.50')
    // The hundredths and their point are a part of their own, which is drawn quieter.
    expect(seconds.querySelector('.al-time__rest')?.textContent).toBe('.50')
    expect(seconds.dataset.figures).toBe('0:00.00')
    playhead.set(3.516)
    expect(seconds.textContent).toBe('0:03.52')
    playhead.set(12.004)
    expect(seconds.textContent).toBe('0:12.00')
    expect(readout.firstElementChild).toBe(seconds)
    playhead.set(75.5)
    expect(seconds.textContent).toBe('1:15.50')
    // Just short of a minute it is the minute, and never sixty seconds.
    playhead.set(59.998)
    expect(seconds.textContent).toBe('1:00.00')
    // A long piece runs past ten minutes: the cell is a figure wider.
    playhead.set(600.5)
    expect(seconds.textContent).toBe('10:00.50')
    expect(seconds.dataset.figures).toBe('00:00.00')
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
