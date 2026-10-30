// @vitest-environment jsdom
// The highest peak each channel of the mix has reached: kept outside React,
// followed by the one number that shows it, let go by a press or with the piece.
import { act, cleanup, render, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { LiveMixProvider, type FrameScheduler, type MeterSource } from '@kieranklaassen/live-mix/react'
import { Meter } from '@kieranklaassen/live-mix'
import { createMockContext, type MockAnalyserNode } from '@kieranklaassen/live-mix/testing'

import {
  PeakWatch,
  heldPeakDb,
  notePeak,
  resetPeaks,
  soundPeakKey,
  useHeldPeak,
  usePeakResets,
  usePeaksOfPiece,
} from '@/pages/live/peak-holds'

class ManualFrames implements FrameScheduler {
  private readonly pending = new Map<number, (timeMs: number) => void>()
  private next = 1

  request(callback: (timeMs: number) => void): unknown {
    this.pending.set(this.next, callback)
    return this.next++
  }

  cancel(handle: unknown): void {
    this.pending.delete(handle as number)
  }

  flush(timeMs: number): void {
    const callbacks = [...this.pending.values()]
    this.pending.clear()
    for (const callback of callbacks) callback(timeMs)
  }
}

afterEach(() => {
  cleanup()
  resetPeaks()
})

describe('the held peaks', () => {
  it('keep the highest reading of a channel, each channel its own', () => {
    expect(heldPeakDb('instrument')).toBe(-Infinity)
    notePeak('instrument', -12)
    notePeak('instrument', -20)
    notePeak('input', -3)
    expect([heldPeakDb('instrument'), heldPeakDb('input'), heldPeakDb('master')]).toEqual([-12, -3, -Infinity])
    notePeak('instrument', -6)
    expect(heldPeakDb('instrument')).toBe(-6)
    // A sound's channel is named by the sample it is of.
    expect(soundPeakKey(-3)).toBe('sound:-3')
    notePeak(soundPeakKey(7), -1)
    expect(heldPeakDb('sound:7')).toBe(-1)
  })

  it('hold nothing for silence: a tail dying away under the floor is not a peak', () => {
    notePeak('master', -151.4)
    notePeak('master', -90)
    notePeak('master', NaN)
    expect(heldPeakDb('master')).toBe(-Infinity)
    notePeak('master', -89.9)
    expect(heldPeakDb('master')).toBe(-89.9)
  })

  it('let go of one channel, or of all of them', () => {
    notePeak('instrument', -6)
    notePeak('input', -3)
    resetPeaks('instrument')
    expect([heldPeakDb('instrument'), heldPeakDb('input')]).toEqual([-Infinity, -3])
    resetPeaks()
    expect(heldPeakDb('input')).toBe(-Infinity)
  })

  it('tell the number that shows a channel when its peak rises and when it is let go, and no other', () => {
    let keysRenders = 0
    let micRenders = 0
    const keys = renderHook(() => ((keysRenders += 1), useHeldPeak('instrument')))
    const mic = renderHook(() => ((micRenders += 1), useHeldPeak('input')))
    expect(keys.result.current).toBe(-Infinity)
    act(() => notePeak('instrument', -9))
    expect(keys.result.current).toBe(-9)
    // A reading that is no higher changes nothing.
    act(() => notePeak('instrument', -9))
    act(() => notePeak('instrument', -30))
    expect([keysRenders, micRenders]).toEqual([2, 1])
    act(() => resetPeaks('instrument'))
    expect(keys.result.current).toBe(-Infinity)
    expect(mic.result.current).toBe(-Infinity)
    expect(micRenders).toBe(1)
  })

  it('count how often a channel was let go, for what starts again with it', () => {
    const resets = renderHook(() => usePeakResets('master'))
    const before = resets.result.current
    act(() => resetPeaks('master'))
    expect(resets.result.current).toBe(before + 1)
    // Every channel that is watched counts a reset of them all.
    act(() => resetPeaks())
    expect(resets.result.current).toBe(before + 2)
  })

  it('start from nothing when another piece comes onto the field', () => {
    const piece = renderHook(({ piece }) => usePeaksOfPiece(piece), { initialProps: { piece: 0 } })
    act(() => notePeak('master', -2))
    // The same piece rendered again keeps what is held.
    piece.rerender({ piece: 0 })
    expect(heldPeakDb('master')).toBe(-2)
    piece.rerender({ piece: 1 })
    expect(heldPeakDb('master')).toBe(-Infinity)
  })
})

describe('PeakWatch', () => {
  /** A meter the test sets the level of. */
  function metered() {
    const ctx = createMockContext({ sampleRate: 48000 })
    const meter = new Meter(ctx as unknown as BaseAudioContext)
    return { source: meter as MeterSource, node: meter.node as unknown as MockAnalyserNode }
  }

  it('reads each channel on frames and holds its highest, drawing nothing', () => {
    const frames = new ManualFrames()
    const keys = metered()
    const master = metered()
    const { container, rerender, unmount } = render(
      <LiveMixProvider frame={frames}>
        <PeakWatch sounds={[]} keys={keys.source} mic={null} master={master.source} />
      </LiveMixProvider>,
    )
    expect(container.innerHTML).toBe('')
    keys.node.level = 0.5
    master.node.level = 0.25
    act(() => frames.flush(1000))
    expect(heldPeakDb('instrument')).toBeCloseTo(-6.02, 1)
    expect(heldPeakDb('master')).toBeCloseTo(-12.04, 1)
    // A channel with no meter yet holds nothing.
    expect(heldPeakDb('input')).toBe(-Infinity)
    keys.node.level = 0
    act(() => frames.flush(1100))
    expect(heldPeakDb('instrument')).toBeCloseTo(-6.02, 1)
    // The mic's meter comes later: it is read from then on.
    const mic = metered()
    mic.node.level = 1
    rerender(
      <LiveMixProvider frame={frames}>
        <PeakWatch sounds={[]} keys={keys.source} mic={mic.source} master={master.source} />
      </LiveMixProvider>,
    )
    act(() => frames.flush(1200))
    expect(heldPeakDb('input')).toBe(0)
    // Gone with the page, the channels hold nothing.
    unmount()
    expect([heldPeakDb('instrument'), heldPeakDb('input'), heldPeakDb('master')]).toEqual([-Infinity, -Infinity, -Infinity])
  })
})
