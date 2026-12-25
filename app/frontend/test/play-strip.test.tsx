// @vitest-environment jsdom
//
// The glass and the bar it stands on in focus mode: every finger is a note of its own through the app's
// one way for notes, none is left behind, nothing of the page behind hears a touch, and every control
// says what it is.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as a page.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { FingerEvent } from '@kieranklaassen/live-mix'
import { findInfo } from '@kieranklaassen/live-mix/react'

import { FingerHands } from '@/audio/finger-hands'
import { DEFAULT_SCALE_LOCK, NoteRouter } from '@/audio/play-tools'
import { GlassPrefsStore } from '@/pages/live/glass/glass-prefs'
import PlayStrip, { type PlayStripProps } from '@/pages/live/glass/play-strip'
import { FocusBarTab } from '@/pages/live/perform-strip'

import { undescribedControls } from './info-coverage'

const SIZE = { width: 1000, height: 400 }

beforeEach(() => {
  // jsdom lays nothing out and draws nothing: the glass is given its size, and draws on no canvas.
  vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(SIZE.width)
  vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(SIZE.height)
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
})
afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

const PIECE = { scale: DEFAULT_SCALE_LOCK, locked: false, kit: false }
const NONE: readonly number[] = []

function strip(over: Partial<PlayStripProps> = {}) {
  const props: PlayStripProps = {
    hands: { play: vi.fn(), cut: vi.fn() },
    prefs: new GlassPrefsStore(null),
    piece: PIECE,
    skin: null,
    latched: NONE,
    name: 'Sine',
    fingers: true,
    instrument: { live: null, instrumentId: 'ambient-instrument', loadingId: null, onInstrumentChange: vi.fn() },
    quiet: null,
    playing: false,
    onPlay: vi.fn(),
    latch: false,
    onLatchChange: vi.fn(),
    onLeave: vi.fn(),
    tab: <FocusBarTab bar="play" onChange={() => {}} />,
    ...over,
  }
  const view = render(<PlayStrip {...props} />)
  return { ...view, props, glass: screen.getByTestId('glass'), again: (next: Partial<PlayStripProps>) => view.rerender(<PlayStrip {...props} {...next} />) }
}

/** The glass on a real router, with what it sounds written down. */
function played() {
  const heard: string[] = []
  const router = new NoteRouter({
    noteOn: (note) => void heard.push(`on ${note}`),
    noteOff: (note) => void heard.push(`off ${note}`),
    noteFinger: (note, axis) => void heard.push(`${axis} ${note}`),
  })
  return { heard, router, hands: new FingerHands(() => router, 'glass') }
}

const touch = (pointerId: number, clientX: number, clientY: number, more = {}) => ({ pointerId, clientX, clientY, pointerType: 'touch', button: 0, bubbles: true, cancelable: true, ...more })
const events = (play: PlayStripProps['hands']['play']): FingerEvent[] => vi.mocked(play).mock.calls.flatMap(([given]) => [...given])

describe('the glass', () => {
  it('gives each finger a note of its own, and moves that note alone', () => {
    const { glass, props } = strip()
    fireEvent.pointerDown(glass, touch(1, 40, 300))
    fireEvent.pointerDown(glass, touch(2, 640, 300))
    fireEvent.pointerMove(glass, touch(2, 720, 300))
    const all = events(props.hands.play)
    const downs = all.filter((event) => event.type === 'down')
    expect(downs).toHaveLength(2)
    expect(all.filter((event) => event.type === 'move' && event.axis === 'bend').every(({ finger }) => finger === downs[1].finger)).toBe(true)
    fireEvent.pointerUp(glass, touch(1, 40, 300))
    expect(events(props.hands.play).filter((event) => event.type === 'up').map(({ finger }) => finger)).toEqual([downs[0].finger])
  })

  it('keeps the note of a finger that slides off it until that finger lifts', () => {
    const { heard, hands } = played()
    const { glass } = strip({ hands })
    fireEvent.pointerDown(glass, touch(1, 40, 300))
    fireEvent.pointerMove(glass, touch(1, 40, -200))
    fireEvent.pointerLeave(glass, touch(1, 40, -200))
    expect(heard.some((line) => line.startsWith('off'))).toBe(false)
    fireEvent.pointerUp(glass, touch(1, 40, -200))
    expect(heard.filter((line) => line.startsWith('off'))).toHaveLength(1)
  })

  it.each([
    ['the system takes the finger', (glass: HTMLElement) => fireEvent.pointerCancel(glass, touch(1, 0, 0))],
    ['another window takes the page\'s place', () => fireEvent.blur(window)],
    [
      'the page is hidden',
      () => {
        vi.spyOn(document, 'visibilityState', 'get').mockReturnValue('hidden')
        fireEvent(document, new Event('visibilitychange'))
      },
    ],
  ])('leaves no note where %s', (_when, go) => {
    const { heard, hands } = played()
    const { glass } = strip({ hands })
    fireEvent.pointerDown(glass, touch(1, 40, 300))
    expect(heard.filter((line) => line.startsWith('on'))).toHaveLength(1)
    go(glass)
    expect(heard.filter((line) => line.startsWith('off'))).toHaveLength(1)
  })

  it('leaves no note where the glass is closed or its keys are laid anew under the fingers', () => {
    const { heard, hands } = played()
    const { glass, unmount } = strip({ hands })
    fireEvent.pointerDown(glass, touch(1, 40, 300))
    fireEvent.click(screen.getByTestId('glass-octave-up'))
    expect(heard.filter((line) => line.startsWith('off'))).toHaveLength(1)
    fireEvent.pointerDown(glass, touch(2, 40, 300))
    unmount()
    expect(heard.filter((line) => line.startsWith('on'))).toHaveLength(2)
    expect(heard.filter((line) => line.startsWith('off'))).toHaveLength(2)
  })

  it('keeps every touch to itself: the field\'s tap of two fingers and the browser\'s own gestures hear none', () => {
    const heard = vi.fn()
    const { glass } = strip()
    for (const type of ['pointerdown', 'touchstart', 'touchend', 'contextmenu', 'dblclick']) document.body.addEventListener(type, heard)
    fireEvent.pointerDown(glass, touch(1, 40, 300))
    for (const type of ['touchstart', 'touchmove', 'touchend', 'contextmenu', 'dblclick', 'selectstart', 'gesturestart']) {
      const event = new Event(type, { bubbles: true, cancelable: true })
      fireEvent(glass, event)
      expect(event.defaultPrevented, type).toBe(true)
    }
    expect(heard).not.toHaveBeenCalled()
  })

  it('is told what the screen feels, and from then on moving up is no press', () => {
    const { glass, props } = strip()
    expect(screen.getByTestId('glass-by-moving').getAttribute('aria-pressed')).toBe('true')
    fireEvent.pointerDown(glass, touch(1, 40, 300, { width: 22, height: 20 }))
    expect(props.prefs.get().felt).toBe(true)
    expect(screen.getByTestId('glass-by-moving').getAttribute('aria-pressed')).toBe('false')
  })
})

describe('the bar of the glass', () => {
  it('has the few choices, each with an entry in the info view', () => {
    const { props, container } = strip()
    expect(undescribedControls(container)).toEqual([])
    fireEvent.click(screen.getByTestId('glass-layout-ribbon'))
    fireEvent.click(screen.getByTestId('glass-settle'))
    fireEvent.click(screen.getByTestId('glass-by-moving'))
    fireEvent.click(screen.getByTestId('glass-octave-down'))
    expect(props.prefs.get()).toMatchObject({ layout: 'ribbon', settle: false, byMoving: false, octave: -1 })
    expect(screen.getByTestId('glass-rows-up').hasAttribute('disabled')).toBe(true)
    expect(undescribedControls(container)).toEqual([])
  })

  it('counts the rows that lie there, and lays no more than there is room for', () => {
    const { props } = strip()
    expect(screen.getByTestId('glass-rows').textContent).toContain('4')
    for (let press = 0; press < 9; press += 1) fireEvent.click(screen.getByTestId('glass-rows-up'))
    expect(props.prefs.get().rows).toBe(6)
    expect(screen.getByTestId('glass-rows-up').hasAttribute('disabled')).toBe(true)
  })

  it('says quietly what an instrument that hears no fingers does', () => {
    const { container, glass } = strip({ fingers: false, quiet: 'Bells plays each note as it is struck: no bend, press or slide', name: 'Bells' })
    expect(screen.getByTestId('glass-quiet').textContent).toContain('as it is struck')
    expect(findInfo(glass)!.entry.text).toContain('It hears no bend, press or slide')
    expect(undescribedControls(container)).toEqual([])
  })

  it('lays drums by every note, for they have no scale', () => {
    const { container } = strip({ piece: { ...PIECE, kit: true } })
    expect(screen.getByTestId('glass-layout-scale').hasAttribute('disabled')).toBe(true)
    expect(screen.getByTestId('glass-layout-semitones').getAttribute('aria-checked')).toBe('true')
    expect(undescribedControls(container)).toEqual([])
  })

  it('plays the piece, holds with the latch and leaves', () => {
    const { props, again, container } = strip()
    fireEvent.click(screen.getByTestId('play-strip-play'))
    fireEvent.click(screen.getByTestId('glass-latch'))
    fireEvent.click(screen.getByTestId('play-strip-leave'))
    expect(props.onPlay).toHaveBeenCalledOnce()
    expect(props.onLatchChange).toHaveBeenCalledExactlyOnceWith(true)
    expect(props.onLeave).toHaveBeenCalledOnce()
    again({ playing: true, latch: true })
    expect(screen.getByTestId('play-strip-play').getAttribute('aria-label')).toBe('Stop')
    expect(undescribedControls(container)).toEqual([])
  })

  it('stands as tall as its edge is moved to, and by itself again at two presses', () => {
    const { props } = strip()
    const handle = screen.getByTestId('glass-height')
    fireEvent.keyDown(handle, { key: 'ArrowUp' })
    expect(props.prefs.get().height).toBe(144 - 24)
    fireEvent.doubleClick(handle)
    expect(props.prefs.get().height).toBeNull()
  })
})
