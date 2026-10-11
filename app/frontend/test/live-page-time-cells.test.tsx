// @vitest-environment jsdom
//
// Where the whole page has the tempo, the time signature, the grid and the
// click of a piece read by BPM (`TimeCells`). On a screen with a status bar
// they are one group of it, before undo. A screen too small for one (a phone)
// has no status bar: there the group is in the top bar's menu, after Link
// and the zoom and before Key, as undo and Settings are in the top bar there.
// A piece read by time has the group nowhere, on either screen, and its page
// says what it said before there was one, but for one text, of the BPM
// choice in the settings, that named the foot of the page where there is
// none: on a small screen and in focus mode. Focus mode puts both bars away,
// and the group is not drawn at all.
//
// The group itself is in time-controls.test.tsx. What is read here is where
// it stands, and that the settings name the same place.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { DEFAULT_SIGNATURE, setFieldTime } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { storeArrangement } from '@/pages/live/arrangement-storage'
import Live from '@/pages/live/index'
import { timeBaseInfo } from '@/pages/live/time-controls'
import { FOCUS_STORAGE_KEY, storeSwitch } from '@/pages/live/workstation-layout'
import { testStroke } from '@/station/piece-testing'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/take-recorder-processor?worker&url', () => ({ default: '/take-recorder-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

/** What the page reads of its surroundings that jsdom does not have. */
class NothingToObserve {
  observe() {}
  unobserve() {}
  disconnect() {}
}

const until = (holds: () => void, timeout = 8000) => waitFor(holds, { timeout, interval: 20 })

/** A screen too small for a status bar: 24 rows of 20 px is under the rows a shell needs for one. */
const SMALL = { width: 800, height: 480 }
/** A screen with room for one. */
const WIDE = { width: 1440, height: 900 }

/** What the top bar said of itself on a small screen and on a wide one before a piece could be read by BPM, to the letter. */
const TOP_BAR_SMALL =
  'Playing, recording, undo and redo, in one row on a screen this small. Menu, at its left, opens the rest under it: saving, Link, the key, the seed, export and publish, the computer keyboard, the mapping modes, the info view, the agent and the settings. Notes about the audio show under the row. The tempo has no cell: Find sets it, typed as "tempo 96", and so does the agent.'
const TOP_BAR_WIDE =
  'From the left: the browser switch, the session and its file, then playing and recording, where the playhead is, Link and the key. On the right: the output level, export with publish and the agent, and at the end, as in Ableton Live, the computer keyboard, the Key and MIDI mapping modes and the load of the audio engine. Notes about the audio, exports and uploads show in between. In a window too narrow for one row the right half goes onto a second row, so nothing is cut off. The tempo has no cell: Find sets it, typed as "tempo 96", and so does the agent.'
/** What the Time choice says of itself in the settings, then and now, and what the BPM choice said then, on every screen. */
const TIME_CHOICE =
  'The piece is read in seconds: the ruler counts time, lengths are seconds, and the field is open, with no bars or grid drawn. What is placed still lands on the beats of the tempo underneath, which Find sets. It is how every piece starts.'
const BPM_CHOICE_AT_THE_FOOT =
  'The piece is read in bars and beats: the ruler counts bars, the tempo, the time signature and the grid are at the foot of the page, and the field has a grid that is drawn and that everything placed lands on. Nothing that sounds changes with the choice.'

describe('where the page has the tempo and the grid of a piece read by BPM', () => {
  beforeEach(() => {
    vi.stubGlobal('ResizeObserver', NothingToObserve)
    vi.stubGlobal('CompressionStream', undefined)
    Object.assign(HTMLElement.prototype, {
      setPointerCapture: () => {},
      releasePointerCapture: () => {},
      hasPointerCapture: () => false,
    })
  })

  afterEach(() => {
    cleanup()
    window.localStorage.clear()
    window.sessionStorage.clear()
    vi.unstubAllGlobals()
    vi.restoreAllMocks()
    // How a piece is read is the field's own, outside any one page: the next test's piece is read by time.
    setFieldTime('time', DEFAULT_SIGNATURE)
  })

  const one = <T extends HTMLElement = HTMLElement>(testId: string) => document.querySelector<T>(`[data-testid="${testId}"]`)
  const all = (testId: string) => [...document.querySelectorAll<HTMLElement>(`[data-testid="${testId}"]`)]
  /** What the info view says of the top bar itself, and of the element with this test id. */
  const topBarSays = () => resolveInfo(one('top-bar')!, document.body)?.text ?? ''
  const says = (testId: string) => resolveInfo(one(testId)!, document.body)?.text ?? ''
  const comesBefore = (first: Element, second: Element) => Boolean(first.compareDocumentPosition(second) & Node.DOCUMENT_POSITION_FOLLOWING)

  /** The page on a screen of this size, over a piece the browser kept: read by BPM, or by time. */
  async function open(screen: { width: number; height: number }, by: 'bpm' | 'time', focus = false) {
    // Said either way: where nothing is kept, a screen that is touched starts in focus mode.
    storeSwitch(window.localStorage, FOCUS_STORAGE_KEY, focus)
    // jsdom lays nothing out: every element says the screen's size, and the shell counts its cells from it.
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(screen.width)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(screen.height)
    const piece = new Arrangement()
    piece.ensureSound({ sampleId: 7, name: 'Rain', url: '/rain.wav', colour: 1 })
    piece.commit([testStroke('a', 2)], 'Paint')
    if (by === 'bpm') piece.setTimeBase('bpm')
    storeArrangement(window.localStorage, piece.serialize())
    render(<Live samples={[]} />)
    await until(() => expect(all('timeline-clip')).toHaveLength(1))
  }

  /** The line under the Time rows of the settings, with the settings opened on Time. They stay open. */
  async function timeNote(): Promise<string | null> {
    await act(async () => void fireEvent.click(one('settings-toggle')!))
    await until(() => expect(one('settings-section-time')).not.toBeNull())
    await act(async () => void fireEvent.click(one('settings-section-time')!))
    await until(() => expect(one('time-note')).not.toBeNull())
    return one('time-note')!.textContent
  }

  it('on a small screen: in the top bar, after Link and the zoom and before the key, with no status bar on the page', async () => {
    await open(SMALL, 'bpm')
    expect(one('status-bar')).toBeNull()
    expect(one('top-bar')!.dataset.menu).toBe('closed')
    // Once on the page, and in the top bar's cells.
    expect(all('time-cells')).toHaveLength(1)
    const group = one('time-cells')!
    expect(document.getElementById('top-bar-cells')!.contains(group)).toBe(true)
    // Not one of the cells that lead the row that always shows: it is folded away with Link until Menu opens the rest.
    expect(group.closest('[data-lead]')).toBeNull()
    // The transport ends on Link and, on a screen this small, the zoom: the group follows them, and Key follows it.
    expect(comesBefore(one('transport-link')!, group)).toBe(true)
    expect(comesBefore(one('zoom-in')!, group)).toBe(true)
    expect(comesBefore(group, one('master-key')!)).toBe(true)
    // The same five parts as at the foot of a wider page.
    for (const id of ['tempo-tap', 'tempo-field', 'signature-select', 'grid-cell', 'click-cell']) {
      expect(group.querySelector(`[data-testid="${id}"]`), id).not.toBeNull()
    }
    // The bar says what its menu holds: the tempo is in it, so it does not say there is none.
    expect(topBarSays()).toBe(
      TOP_BAR_SMALL.replace('saving, Link, the key,', 'saving, Link, the tempo, the time signature and the grid, the key,').replace(
        ' The tempo has no cell: Find sets it, typed as "tempo 96", and so does the agent.',
        '',
      ),
    )
    expect(topBarSays()).not.toBe(TOP_BAR_SMALL)

    // It is the piece's own: the signature picked here is the one the page then reads the piece in.
    await act(async () => void fireEvent.change(one('signature-select')!, { target: { value: '3/4' } }))
    await until(() => expect(one<HTMLSelectElement>('signature-select')!.value).toBe('3/4'))

    expect(await timeNote()).toBe(
      'The tempo, the signature, the grid and the click are in the menu at the top of the page too, before Key. Length is typed in bars.',
    )
    expect(says('time-base-bpm')).toBe(timeBaseInfo('bpm', 'menu'))
    expect(says('time-base-bpm')).toContain('are in the menu at the top of the page,')
  }, 60_000)

  it('on a small screen, a press in the grid\'s menu leaves the top bar\'s menu open, and a press on the field shuts it', async () => {
    await open(SMALL, 'bpm')
    const menu = () => one('top-bar')!.dataset.menu
    await act(async () => void fireEvent.click(one('menu-toggle')!))
    expect(menu()).toBe('open')
    // Grid opens its own menu, which is drawn over the page and not inside the bar.
    await act(async () => void fireEvent.click(one('grid-cell')!))
    await until(() => expect(one('grid-menu')).not.toBeNull())
    expect(one('top-bar')!.contains(one('grid-menu'))).toBe(false)
    expect(one('grid-cell')!.dataset.grid).toBe('1/4')
    const step = one('grid-step-1-8')!
    await act(async () => {
      fireEvent.pointerDown(step, { pointerId: 1, pointerType: 'touch', button: 0, buttons: 1 })
      fireEvent.pointerUp(step, { pointerId: 1, pointerType: 'touch', button: 0, buttons: 0 })
      fireEvent.click(step)
    })
    // The step is taken, and Tap and Click are still under the finger.
    await until(() => expect(one('grid-cell')!.dataset.grid).toBe('1/8'))
    expect(menu()).toBe('open')
    // A press anywhere else on the page still puts the bar's menu away.
    await act(async () => void fireEvent.pointerDown(one('timeline-view')!, { pointerId: 2, pointerType: 'touch', button: 0, buttons: 1 }))
    expect(menu()).toBe('closed')
    await until(() => expect(one('grid-menu')).toBeNull())
  }, 60_000)

  it('on a small screen, a piece read by time has no group, and its top bar says what it said', async () => {
    await open(SMALL, 'time')
    expect(one('status-bar')).toBeNull()
    expect(all('time-cells')).toHaveLength(0)
    expect(one('tempo-tap')).toBeNull()
    expect(topBarSays()).toBe(TOP_BAR_SMALL)
    expect(await timeNote()).toContain('The page says seconds and draws no grid.')
    // The one text of a time based piece that is not what it was: the BPM choice named the foot of a page that has none.
    expect(says('time-base-bpm')).toBe(timeBaseInfo('bpm', 'menu'))
    expect(says('time-base-bpm')).not.toContain('foot')
    expect(says('time-base-time')).toBe(TIME_CHOICE)
  }, 60_000)

  it('on a screen with a status bar, a piece read by time says of the tempo and of BPM what it said, to the letter', async () => {
    await open(WIDE, 'time')
    expect(one('status-bar')).not.toBeNull()
    expect(all('time-cells')).toHaveLength(0)
    expect(topBarSays()).toBe(TOP_BAR_WIDE)
    expect(await timeNote()).toContain('The page says seconds and draws no grid.')
    expect(says('time-base-bpm')).toBe(BPM_CHOICE_AT_THE_FOOT)
    expect(says('time-base-time')).toBe(TIME_CHOICE)
  }, 60_000)

  it('on a screen with a status bar: in it, before undo, and not in the top bar', async () => {
    await open(WIDE, 'bpm')
    const bar = one('status-bar')!
    expect(bar).not.toBeNull()
    expect(all('time-cells')).toHaveLength(1)
    const group = one('time-cells')!
    expect(bar.contains(group)).toBe(true)
    expect(document.getElementById('top-bar-cells')!.contains(group)).toBe(false)
    expect(comesBefore(group, bar.querySelector('[data-testid="undo"]')!)).toBe(true)
    expect(topBarSays()).toBe(
      TOP_BAR_WIDE.replace(
        ' The tempo has no cell: Find sets it, typed as "tempo 96", and so does the agent.',
        ' The tempo, the time signature and the grid are at the foot of the page, beside undo.',
      ),
    )
    expect(topBarSays()).not.toBe(TOP_BAR_WIDE)
    expect(await timeNote()).toBe(
      'The tempo, the signature, the grid and the click are at the foot of the page too, beside undo. Length is typed in bars.',
    )
    expect(says('time-base-bpm')).toBe(BPM_CHOICE_AT_THE_FOOT)
  }, 60_000)

  it('in focus mode both bars are put away and the group is not drawn, and the settings name their own rows', async () => {
    await open(WIDE, 'bpm', true)
    expect(one('status-bar')).toBeNull()
    // The top bar keeps its cells while it is away, undo among them; the group is not one of them.
    expect(one('top-bar')!.classList.contains('hidden')).toBe(true)
    expect(one('top-bar')!.contains(one('undo'))).toBe(true)
    expect(all('time-cells')).toHaveLength(0)
    expect(one('grid-cell')).toBeNull()
    // The settings still open, and say of no bar that the tempo is in it.
    expect(await timeNote()).toBe('Length is typed in bars.')
    expect(says('time-base-bpm')).toBe(timeBaseInfo('bpm'))
    expect(says('time-base-bpm')).toContain('are here in the settings,')
    expect(says('time-base-bpm')).not.toContain('foot')
  }, 60_000)

  it('in focus mode on a small screen the group is not drawn either, and comes back with the bar', async () => {
    await open(SMALL, 'bpm', true)
    expect(one('top-bar')!.classList.contains('hidden')).toBe(true)
    expect(all('time-cells')).toHaveLength(0)
  }, 60_000)
})
