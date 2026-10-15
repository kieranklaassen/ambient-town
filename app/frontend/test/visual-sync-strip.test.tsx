// @vitest-environment jsdom
//
// The Sync view's strip (`pages/live/visual-sync-strip.tsx`): three lines drawn, and under them in words how far
// the strokes and the picture are from the sound. Here it is drawn from a measure the test fills; the lines
// themselves need a canvas, which this page has none of.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as a page.

import { act, cleanup, render, screen } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo, type FrameScheduler } from '@kieranklaassen/live-mix/react'

import VisualSyncStrip, { syncStripWords } from '@/pages/live/visual-sync-strip'
import { VisualSync, type SyncLine, type SyncPictureLine, type SyncReport } from '@/pages/live/visual-sync'

import { undescribedControls } from './info-coverage'

const NO_LINE: SyncLine = { behindMs: null, sure: false }
const sure = (behindMs: number): SyncLine => ({ behindMs, sure: true })

const report = (more: Partial<SyncReport> = {}): SyncReport => ({ on: true, hearing: true, speakersMs: 26, screenMs: 25, spanSec: 8, piece: NO_LINE, pictures: [], ...more })
const picture = (more: Partial<SyncPictureLine> = {}): SyncPictureLine => ({ where: 'tab', ...NO_LINE, afterPiece: NO_LINE, seen: NO_LINE, paintedPerSecond: 60, longestMs: 17, ...more })

/** A measure that says what the test hands it. */
function measure(said: SyncReport): VisualSync {
  const sync = new VisualSync(() => 10)
  vi.spyOn(sync, 'report').mockImplementation(() => said)
  return sync
}

/** A window's frames, run when the test says so. */
function frames() {
  const waiting = new Map<number, (timeMs: number) => void>()
  let next = 1
  let now = 0
  const scheduler: FrameScheduler = {
    request: (callback) => {
      waiting.set(next, callback)
      return next++
    },
    cancel: (handle) => void waiting.delete(handle as number),
  }
  const run = (count = 1) => {
    for (let frame = 0; frame < count; frame++) {
      now += 17
      const due = [...waiting.values()]
      waiting.clear()
      for (const callback of due) callback(now)
    }
  }
  return { scheduler, run, waiting }
}

const rows = (testId = 'visual-sync-strip') => ['sound', 'piece', 'picture', 'seen'].map((row) => screen.getByTestId(`${testId}-${row}`).textContent)

beforeEach(() => {
  vi.useFakeTimers()
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
})
afterEach(() => {
  cleanup()
  vi.useRealTimers()
  vi.restoreAllMocks()
})

describe('what the strip says', () => {
  it('says what is missing before anything is measured', () => {
    expect(syncStripWords(report({ hearing: false }), 'tab')).toEqual({
      sound: 'Sound: start audio and play the piece',
      piece: 'Strokes: not measured',
      picture: 'Picture: not painted now',
      seen: 'Seen: not measured',
    })
    expect(syncStripWords(report({ pictures: [picture()] }), 'tab')).toEqual({
      sound: 'Sound (the speakers take 26 ms)',
      piece: 'Strokes: nothing came in yet',
      picture: 'Picture: nothing came in yet, painted 60 times a second, 17 ms apart at most',
      seen: 'Seen: nothing came in yet',
    })
  })

  it('says how far the strokes are from the sound, the picture from the strokes, and when it is seen', () => {
    const tab = picture({ ...sure(-28), afterPiece: sure(2), seen: sure(-1) })
    expect(syncStripWords(report({ piece: sure(-30), pictures: [tab] }), 'tab')).toEqual({
      sound: 'Sound (the speakers take 26 ms)',
      piece: 'Strokes: 30 ms before the sound',
      picture: 'Picture: with the strokes, painted 60 times a second, 17 ms apart at most',
      seen: 'Seen: with the sound',
    })
    const late = picture({ where: 'screen', ...sure(700), afterPiece: { behindMs: 640, sure: false }, seen: { behindMs: 705, sure: false }, paintedPerSecond: 4, longestMs: 900 })
    expect(syncStripWords(report({ piece: sure(40), pictures: [tab, late] }), 'screen')).toEqual({
      sound: 'Sound (the speakers take 26 ms)',
      piece: 'Strokes: 40 ms after the sound',
      picture: 'Picture: 640 ms after the strokes, not sure, painted 4 times a second, 900 ms apart at most',
      seen: 'Seen: 705 ms after the sound, not sure',
    })
    // A picture that is not painted now has no line of its own.
    expect(syncStripWords(report({ piece: sure(40), pictures: [tab] }), 'full').picture).toBe('Picture: not painted now')
  })
})

describe('the strip', () => {
  it('shows its four lines of words, and reads them anew twice a second', () => {
    let said = report({ pictures: [picture()] })
    const sync = new VisualSync(() => 10)
    vi.spyOn(sync, 'report').mockImplementation(() => said)
    const { container } = render(<VisualSyncStrip sync={sync} where="tab" />)
    expect(rows()[1]).toBe('Strokes: nothing came in yet')

    said = report({ piece: sure(-30), pictures: [picture({ ...sure(-28), afterPiece: sure(2), seen: sure(-1) })] })
    act(() => void vi.advanceTimersByTime(500))
    expect(rows()).toEqual([
      'Sound (the speakers take 26 ms)',
      'Strokes: 30 ms before the sound',
      'Picture: with the strokes, painted 60 times a second, 17 ms apart at most',
      'Seen: with the sound',
    ])
    expect(undescribedControls(container)).toEqual([])
  })

  it('says of itself what its lines are, in the info view', () => {
    render(<VisualSyncStrip sync={measure(report())} where="tab" />)
    const info = resolveInfo(screen.getByTestId('visual-sync-strip'))
    expect(info?.title).toBe('Sync')
    expect(info?.text).toContain('the sound at the speakers')
    expect(info?.text).toContain('25 ms for the screen, which is not measured')
    expect(info!.text.length).toBeLessThanOrEqual(300)
  })

  it('lies under the picture in the tab, and over its foot where the picture fills a window', () => {
    const { container, rerender } = render(<VisualSyncStrip sync={measure(report())} where="tab" />)
    expect(screen.getByTestId('visual-sync-strip').style.position).toBe('')
    rerender(<VisualSyncStrip sync={measure(report())} where="full" over testId="visual-full-sync" />)
    const over = screen.getByTestId('visual-full-sync')
    expect(over.style.position).toBe('absolute')
    expect(over.style.bottom).toBe('0px')
    // Its own canvas says its place in full: the window on a second screen stretches every canvas over itself.
    const lines = over.querySelector('canvas')!
    expect(lines.style.position).toBe('relative')
    expect(lines.style.height).toBe('42px')
    expect(undescribedControls(container)).toEqual([])
  })

  it('reads a picture it is handed on the frames of that picture\'s window, and stops when it goes', () => {
    const sync = measure(report())
    const painted = vi.spyOn(sync, 'painted').mockImplementation(() => {})
    const theirs = frames()
    const canvas = document.createElement('canvas')
    let there: HTMLCanvasElement | null = null
    const { unmount } = render(<VisualSyncStrip sync={sync} where="screen" over frame={theirs.scheduler} picture={() => there} testId="visual-screen-sync" />)
    // The window is still loading: there is no picture to read yet.
    act(() => theirs.run(3))
    expect(painted).not.toHaveBeenCalled()
    there = canvas
    act(() => theirs.run(3))
    expect(painted).toHaveBeenCalledTimes(3)
    expect(painted).toHaveBeenLastCalledWith('screen', canvas)

    unmount()
    act(() => theirs.run(3))
    expect(painted).toHaveBeenCalledTimes(3)
    expect(theirs.waiting.size).toBe(0)
  })

  it('reads no picture where the page paints it and says so itself', () => {
    const sync = measure(report())
    const painted = vi.spyOn(sync, 'painted').mockImplementation(() => {})
    const own = frames()
    render(<VisualSyncStrip sync={sync} where="tab" frame={own.scheduler} />)
    act(() => own.run(5))
    expect(painted).not.toHaveBeenCalled()
  })
})
