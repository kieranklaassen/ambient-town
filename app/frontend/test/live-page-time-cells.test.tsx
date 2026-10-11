// @vitest-environment jsdom
//
// Where the whole page has the tempo, the time signature, the grid and the
// click of a piece read by BPM (`TimeCells`). On a screen with a status bar
// they are one group of it, before undo. A screen too small for one (a phone)
// has no status bar: there the group is in the top bar's menu, after Link,
// as undo and Settings are in the top bar there. A piece read by time has the
// group nowhere, on either screen.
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

  const one = (testId: string) => document.querySelector<HTMLElement>(`[data-testid="${testId}"]`)
  const all = (testId: string) => [...document.querySelectorAll<HTMLElement>(`[data-testid="${testId}"]`)]
  /** What the info view says of the top bar itself. */
  const topBarSays = () => resolveInfo(one('top-bar')!, document.body)?.text ?? ''
  const comesBefore = (first: Element, second: Element) => Boolean(first.compareDocumentPosition(second) & Node.DOCUMENT_POSITION_FOLLOWING)

  /** The page on a screen of this size, over a piece the browser kept: read by BPM, or by time. */
  async function open(screen: { width: number; height: number }, by: 'bpm' | 'time') {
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

  /** The line under the Time rows of the settings, with the settings opened on Time. */
  async function timeNote(): Promise<string | null> {
    await act(async () => void fireEvent.click(one('settings-toggle')!))
    await until(() => expect(one('settings-section-time')).not.toBeNull())
    await act(async () => void fireEvent.click(one('settings-section-time')!))
    await until(() => expect(one('time-note')).not.toBeNull())
    return one('time-note')!.textContent
  }

  it('on a small screen: in the top bar, after Link and before the key, with no status bar on the page', async () => {
    await open(SMALL, 'bpm')
    expect(one('status-bar')).toBeNull()
    expect(one('top-bar')!.dataset.menu).toBe('closed')
    // Once on the page, and in the top bar's cells.
    expect(all('time-cells')).toHaveLength(1)
    const group = one('time-cells')!
    expect(document.getElementById('top-bar-cells')!.contains(group)).toBe(true)
    // Not one of the cells that lead the row that always shows: it is folded away with Link until Menu opens the rest.
    expect(group.closest('[data-lead]')).toBeNull()
    expect(comesBefore(one('playhead-bars')!, group)).toBe(true)
    expect(comesBefore(group, one('master-key')!)).toBe(true)
    // The same five parts as at the foot of a wider page.
    for (const id of ['tempo-tap', 'tempo-field', 'signature-select', 'grid-cell', 'click-cell']) {
      expect(group.querySelector(`[data-testid="${id}"]`), id).not.toBeNull()
    }

    // The bar says what its menu holds: the tempo is in it, so it does not say there is none.
    expect(topBarSays()).toContain('saving, Link, the tempo, the time signature and the grid, the key,')
    expect(topBarSays()).not.toContain('The tempo has no cell')

    // It is the piece's own: the signature picked here is the one the page then reads the piece in.
    await act(async () => void fireEvent.change(one('signature-select')!, { target: { value: '3/4' } }))
    await until(() => expect(one<HTMLSelectElement>('signature-select')!.value).toBe('3/4'))

    expect(await timeNote()).toBe(
      'The tempo, the signature, the grid and the click are in the menu at the top of the page too, under Link. Length is typed in bars.',
    )
  }, 60_000)

  it('on a small screen, a piece read by time has no group, in the top bar or anywhere', async () => {
    await open(SMALL, 'time')
    expect(one('status-bar')).toBeNull()
    expect(all('time-cells')).toHaveLength(0)
    expect(one('tempo-tap')).toBeNull()
    // Its top bar says what it said before there was a piece read by BPM.
    expect(topBarSays()).toContain('saving, Link, the key,')
    expect(topBarSays()).toContain('The tempo has no cell: Find sets it')
    expect(await timeNote()).toContain('The page says seconds and draws no grid.')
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
    expect(topBarSays()).toContain('The tempo, the time signature and the grid are at the foot of the page, beside undo.')
    expect(topBarSays()).not.toContain('The tempo has no cell')
    expect(await timeNote()).toBe(
      'The tempo, the signature, the grid and the click are at the foot of the page too, beside undo. Length is typed in bars.',
    )
  }, 60_000)
})
