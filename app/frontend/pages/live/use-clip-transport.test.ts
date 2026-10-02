// @vitest-environment jsdom

import { act, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import { useClipTransport } from './use-clip-transport'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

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
})
