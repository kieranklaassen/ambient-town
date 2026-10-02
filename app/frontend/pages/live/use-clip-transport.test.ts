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
        seek: (positionSec: number) => calls.push(`seek ${positionSec.toFixed(2)}`),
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
