// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import { useClipTransport } from './use-clip-transport'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

// A hook left mounted and playing keeps drawing its playhead after the test has gone.
afterEach(cleanup)

describe('useClipTransport', () => {
  afterEach(() => {
    vi.useRealTimers()
  })

  it('draws the playhead from where it was put, however near that is to where it was', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
    const frame = () => act(() => vi.advanceTimersToNextFrame())

    act(() => hook.result.current.changeTransport('playing'))
    for (let i = 0; i < 60; i += 1) frame()
    const before = hook.result.current.playheadSec
    expect(before).toBeGreaterThan(0.9)

    // 30 ms on from the playhead: nearer than the audio clock's grain is told from a jump.
    act(() => hook.result.current.locate(before + 0.03))
    expect(hook.result.current.playheadSec).toBeCloseTo(before + 0.03, 2)
    frame()
    // Not back beside where it was, creeping over: on from where it was put.
    expect(hook.result.current.playheadSec).toBeGreaterThan(before + 0.03)
    expect(hook.result.current.playheadSec).toBeLessThan(before + 0.03 + 0.04)
  })

  it('counts how long the timeline has run since Stop: through the loop, a pause and a click', () => {
    vi.useFakeTimers({ toFake: ['performance', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
    const run = (ms: number) => {
      act(() => void vi.advanceTimersByTime(ms))
      act(() => vi.advanceTimersToNextFrame())
    }
    expect(hook.result.current.elapsedSec).toBe(0)

    act(() => hook.result.current.changeTransport('playing'))
    run(40_000)
    // Once round the 32 s loop and 8 s on.
    expect(hook.result.current.playheadSec).toBeCloseTo(8, 0)
    expect(hook.result.current.elapsedSec).toBeCloseTo(40, 0)
    expect(hook.result.current.elapsedSec - hook.result.current.playheadSec).toBe(32)

    // A pause keeps the count, and so does putting the playhead elsewhere in the pass.
    act(() => hook.result.current.changeTransport('paused'))
    run(5_000)
    expect(hook.result.current.elapsedSec).toBeCloseTo(40, 0)
    act(() => hook.result.current.locate(20))
    expect(hook.result.current.playheadSec).toBe(20)
    expect(hook.result.current.elapsedSec).toBe(52)

    // Stop starts the count again, from where the playhead was put.
    act(() => hook.result.current.changeTransport('stopped'))
    expect(hook.result.current.elapsedSec).toBe(20)
    act(() => hook.result.current.changeTransport('stopped'))
    expect(hook.result.current.elapsedSec).toBe(0)
  })

  it('says when the transport is set playing, so an audition from the browser can stop', () => {
    const onPlay = vi.fn()
    const engineRef = { current: null as LiveEngine | null }
    const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true, onPlay }))

    act(() => hook.result.current.changeTransport('playing'))
    expect(hook.result.current.transport).toBe('playing')
    expect(onPlay).toHaveBeenCalledTimes(1)

    // Pausing and stopping leave an audition alone: only the loop starting does not.
    act(() => hook.result.current.changeTransport('paused'))
    act(() => hook.result.current.changeTransport('stopped'))
    expect(onPlay).toHaveBeenCalledTimes(1)

    act(() => hook.result.current.changeTransport('playing'))
    expect(onPlay).toHaveBeenCalledTimes(2)
  })

  it('pushes the drawn playhead before audio has started, and hands the push to the engine when it has', () => {
    vi.useFakeTimers({ toFake: ['performance', 'Date', 'requestAnimationFrame', 'cancelAnimationFrame'] })
    try {
      const engineRef = { current: null as LiveEngine | null }
      const hook = renderHook(() => useClipTransport({ engineRef, started: false, loopEnabled: true }))
      act(() => hook.result.current.changeTransport('playing'))
      act(() => void vi.advanceTimersByTime(1000))
      expect(hook.result.current.setTapeSpeed(1.06)).toBe(true)
      act(() => void vi.advanceTimersByTime(1000))
      // A second at its own speed and a second pushed.
      expect(hook.result.current.playheadSec).toBeCloseTo(2.06, 1)

      // Audio starts under the hand: the engine's timeline takes the place and the speed.
      const calls: string[] = []
      const speed = vi.fn((source: string, factor: number) => {
        calls.push(`speed ${source} ${factor}`)
        return true
      })
      const transport = {
        setLoop: () => calls.push('loop'),
        // The whole run is handed over, not only the place in the pass: lanes of their own length keep their drift.
        seekElapsed: (elapsedSec: number) => calls.push(`seek ${elapsedSec.toFixed(2)}`),
        start: () => calls.push('start'),
        pause: () => calls.push('pause'),
      }
      const engine = { setSpeed: speed, engine: { transport } } as unknown as LiveEngine
      act(() => hook.result.current.adoptEngine(engine))
      expect(calls).toEqual(['loop', 'speed tape 1.06', 'seek 2.06', 'start'])

      // From here the engine is what a hand pushes, and it may refuse.
      engineRef.current = engine
      expect(hook.result.current.setTapeSpeed(0.97)).toBe(true)
      expect(speed).toHaveBeenLastCalledWith('tape', 0.97)
      speed.mockReturnValueOnce(false)
      expect(hook.result.current.setTapeSpeed(0.96)).toBe(false)
      hook.unmount()
    } finally {
      vi.useRealTimers()
    }
  })
})
