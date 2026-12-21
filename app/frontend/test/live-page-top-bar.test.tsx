// @vitest-environment jsdom
//
// The top bar and the status bar on the whole page: what stands in each and in
// which order, what goes behind More where the window has no room for it, and
// how the page says that the audio did not start.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import Live from '@/pages/live/index'
import { TOP_BAR_RANKS } from '@/pages/live/top-bar-ranks'
import { FOCUS_STORAGE_KEY, storeSwitch } from '@/pages/live/workstation-layout'
import { undescribedControls } from '@/test/info-coverage'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/take-recorder-processor?worker&url', () => ({ default: '/take-recorder-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

const until = (holds: () => void, timeout = 8000) => waitFor(holds, { timeout, interval: 20 })

describe('the bars of the live page', () => {
  beforeEach(() => {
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
  })

  const one = <T extends HTMLElement = HTMLElement>(testId: string) => document.querySelector<T>(`[data-testid="${testId}"]`)
  /** The controls of a bar as Tab and the eye meet them, by their ids. */
  const inOrder = (bar: HTMLElement, ids: readonly string[]) =>
    [...bar.querySelectorAll<HTMLElement>('[data-testid]')].map((el) => el.dataset.testid!).filter((id) => ids.includes(id))

  const says = (el: HTMLElement) => resolveInfo(el, document.body)?.text ?? ''

  /** The page over an empty piece, on a laptop's screen or in a window `width` px wide; the top bar's row needs `needs(away)` px of it. */
  async function open(needs: (away: number) => number = () => 0, width = 1440) {
    // Said either way: where nothing is kept, a screen that is touched starts in focus mode.
    storeSwitch(window.localStorage, FOCUS_STORAGE_KEY, false)
    // jsdom lays nothing out: every element says the screen's size, and the shell counts its cells from it.
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(width)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(900)
    vi.spyOn(HTMLElement.prototype, 'scrollWidth', 'get').mockImplementation(function (this: HTMLElement) {
      return this.id === 'top-bar-cells' ? needs((this.dataset.away ?? '').split(' ').filter(Boolean).length) : width
    })
    render(<Live samples={[]} />)
    await until(() => expect(one('settings-toggle')).not.toBeNull())
    await until(() => expect(window.ambientLive).toBeDefined())
  }

  it('has what is played with at the left of the top bar and what leaves the page at its right, More last', async () => {
    await open()
    const ids = [
      'browser-toggle', 'session-menu', 'save-state',
      'transport-play-pause', 'transport-stop', 'transport-loop', 'transport-record',
      'playhead-readout', 'transport-keep', 'transport-keep-source', 'open-window',
      'marker-previous', 'pass-readout', 'transport-link', 'master-key-root', 'master-key-scale', 'master-key-tuning',
      'agent-toggle', 'export', 'top-bar-more',
    ]
    expect(inOrder(one('top-bar')!, ids)).toEqual(ids)
    expect(document.getElementById('top-bar-cells')!.dataset.away).toBeUndefined()
    expect(undescribedControls(one('top-bar')!)).toEqual([])
  }, 60_000)

  it('has the page’s own switches in the status bar, and none of them in the top bar', async () => {
    await open()
    const ids = [
      'info-toggle', 'find-toggle', 'tool-hint',
      // What is done to the piece, what plays it, the app itself, and what shows.
      'undo', 'redo',
      'computer-keys-toggle', 'key-map-toggle', 'midi-map-toggle',
      'performance-meter', 'settings-toggle',
      'focus-toggle', 'perform-toggle', 'mixer-toggle',
    ]
    expect(inOrder(one('status-bar')!, ids)).toEqual(ids)
    expect(inOrder(one('top-bar')!, ids)).toEqual([])
    expect(one('key-map-toggle')!.textContent).toBe('Key Map')
    expect(one('midi-map-toggle')!.textContent).toBe('MIDI Map')
    expect(undescribedControls(one('status-bar')!)).toEqual([])
  }, 60_000)

  // Beside the tempo and the grid the status bar needs up to 940 px with these in it, and what has no room there is cut off:
  // Perform and Mix, its last cells, could be neither seen nor pressed, and the agent's Undo lay under Tap.
  it('has the computer keyboard, the mapping modes and the load behind More in a narrow window of a piece read by BPM', async () => {
    const moved = ['computer-keys-toggle', 'key-map-toggle', 'midi-map-toggle', 'performance-meter']
    await open((away) => 980 - 100 * away, 940)
    const [status, row] = [one('status-bar')!, document.getElementById('top-bar-cells')!]
    // Read by time there is room for them.
    expect(inOrder(status, moved)).toEqual(moved)
    expect(inOrder(row, moved)).toEqual([])

    await act(async () => void (await window.ambientLive!.call('set_time', { by: 'bpm' })))
    await until(() => expect(inOrder(row, moved)).toEqual(moved))
    expect(inOrder(status, ['time-cells', 'settings-toggle', 'perform-toggle', 'mixer-toggle', ...moved])).toEqual(['time-cells', 'settings-toggle', 'perform-toggle', 'mixer-toggle'])
    for (const id of moved) expect(one(id)!.closest<HTMLElement>('[data-rank]')?.dataset.rank, id).toBe(String(TOP_BAR_RANKS.maps))
    expect(row.dataset.away).toBe(String(TOP_BAR_RANKS.maps))
    // The load is drawn as it is in the status bar, and each bar says which of the two has them.
    expect(one('performance-meter')!.textContent).not.toContain('RAM')
    expect(says(status)).not.toContain('Key Map')
    expect(says(one('top-bar')!)).toContain('Key Map')
    expect(undescribedControls(one('top-bar')!)).toEqual([])
    expect(undescribedControls(status)).toEqual([])

    await act(async () => void (await window.ambientLive!.call('set_time', { by: 'time' })))
    await until(() => expect(inOrder(status, moved)).toEqual(moved))
    expect(says(status)).toContain('Key Map')
    expect(says(one('top-bar')!)).not.toContain('Key Map')
  }, 60_000)

  it('has them in the status bar from the width at which they stand beside the tempo and the grid', async () => {
    await open(undefined, 960)
    await act(async () => void (await window.ambientLive!.call('set_time', { by: 'bpm' })))
    const ids = ['time-cells', 'computer-keys-toggle', 'key-map-toggle', 'midi-map-toggle', 'performance-meter', 'perform-toggle', 'mixer-toggle']
    await until(() => expect(inOrder(one('status-bar')!, ids)).toEqual(ids))
    expect(inOrder(one('top-bar')!, ids)).toEqual([])
  }, 60_000)

  it('puts what has no room behind More, shows it under the row at a press, and puts it away at a press on the field', async () => {
    await open((away) => 1640 - 100 * away)
    const row = document.getElementById('top-bar-cells')!
    expect(row.dataset.away).toBe(`${TOP_BAR_RANKS.markers} ${TOP_BAR_RANKS.longListen}`)
    const more = one('top-bar-more')!
    expect(more.getAttribute('aria-expanded')).toBe('false')
    await act(async () => void fireEvent.click(more))
    expect(row.hasAttribute('data-open')).toBe(true)
    expect(more.getAttribute('aria-expanded')).toBe('true')
    // The bar itself says so too: it is over the notes under it while its second line shows.
    expect(one('top-bar')!.hasAttribute('data-open')).toBe(true)
    // Opened: the cells are the row's own, in the same place of the page, and each does what it does in the row.
    await act(async () => void fireEvent.click(one('open-window')!))
    await until(() => expect(one('open-window-panel')).not.toBeNull())
    expect(row.hasAttribute('data-open')).toBe(true)
    await act(async () => void fireEvent.keyDown(document.activeElement ?? document.body, { key: 'Escape' }))
    await until(() => expect(one('open-window-panel')).toBeNull())
    // The panel's Escape was the panel's: More's line is still there.
    expect(row.hasAttribute('data-open')).toBe(true)
    await act(async () => void fireEvent.pointerDown(one('timeline-view')!, { pointerId: 1, button: 0, buttons: 1 }))
    expect(row.hasAttribute('data-open')).toBe(false)
  }, 60_000)

  it('says under the bar that the audio did not start, with Retry beside the reason', async () => {
    // jsdom has no audio: the page tries to start it as it opens, and fails.
    await open()
    await until(() => expect(one('audio-error')).not.toBeNull())
    expect(one('audio-started')).toBeNull()
    const note = one('audio-error')!
    expect(note.textContent).toMatch(/^Audio did not start: ./)
    expect(note.closest('.al-toasts')).not.toBeNull()
    expect(document.getElementById('top-bar-cells')!.contains(note)).toBe(false)
    expect(note.nextElementSibling).toBe(one('audio-retry'))
    expect(undescribedControls(one('top-bar')!)).toEqual([])
    await act(async () => void fireEvent.click(one('audio-retry')!))
    await until(() => expect(one('audio-retry')).not.toBeNull())
  }, 60_000)
})
