// @vitest-environment jsdom
//
// The first Freeze of a visit. Its voice is made by the press that asks for
// it, and Sustain catches a moment from the last tenth of a second it heard:
// told to hold before it has heard that much, it catches a sliver, near
// silent. So a hold waits until the voice has listened long enough.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import type { RecordVoice } from '@/audio/record-voice'

import { FREEZE_LISTEN_LOOKS, FREEZE_LISTEN_SEC, useFreeze } from './use-freeze'

beforeEach(() => {
  vi.useFakeTimers()
})

afterEach(() => {
  cleanup()
  vi.useRealTimers()
})

/** An engine with a Freeze voice whose listening is counted here: `heard` is what the voice has heard, in seconds. */
function rig({ heard = 0, rate = 1 } = {}) {
  const clock = { heard, rate }
  const holds: number[] = []
  const voice = {
    feed: vi.fn(),
    get heardSec() {
      return clock.heard
    },
    device: { setParam: vi.fn((name: string, value: number) => void (name === 'hold' && holds.push(value))) },
    capture: { drive: vi.fn(), rest: vi.fn(), heldSec: 0 },
    spectrum: vi.fn(),
  }
  const engine = {
    context: { currentTime: 0 },
    recordVoice: vi.fn(async () => voice as unknown as RecordVoice),
    freezeSources: () => [],
    placeAt: () => ({ positionSec: 0, loopSec: null }),
  } as unknown as LiveEngine
  const engineRef = { current: engine }
  const hook = renderHook(() => useFreeze({ engineRef, started: true, storage: null, keep: { keep: vi.fn() } }))
  /** The wall's clock moves on, and the voice hears `rate` of it. */
  const pass = async (ms: number) => {
    await act(async () => {
      clock.heard += (ms / 1000) * clock.rate
      await vi.advanceTimersByTimeAsync(ms)
    })
  }
  return { hook, voice, holds, clock, pass }
}

describe('the first Freeze of a visit', () => {
  it('lets the voice hear a whole moment before it is told to hold', async () => {
    const { hook, voice, holds, pass } = rig()
    let answer: Promise<boolean> | null = null
    await act(async () => {
      answer = hook.result.current.hold(true)
      await vi.advanceTimersByTimeAsync(0)
    })
    expect(voice.feed).toHaveBeenCalledTimes(1)
    expect(holds).toEqual([])
    expect(hook.result.current.held).toBe(false)
    await pass(FREEZE_LISTEN_SEC * 1000 - 20)
    expect(holds).toEqual([])
    await pass(20)
    expect(holds).toEqual([1])
    expect(await answer).toBe(true)
    expect(hook.result.current.held).toBe(true)
    expect(voice.capture.drive).toHaveBeenCalledTimes(1)
  })

  it('holds at once when the voice has been listening', async () => {
    const { hook, holds } = rig({ heard: 5 })
    await act(async () => {
      await hook.result.current.hold(true)
    })
    expect(holds).toEqual([1])
  })

  it('holds nothing when it is let go while the voice still listens', async () => {
    const { hook, voice, holds, pass } = rig()
    await act(async () => {
      void hook.result.current.hold(true)
      await vi.advanceTimersByTimeAsync(0)
    })
    await pass(50)
    act(() => hook.result.current.press(false))
    await pass(500)
    expect(holds).toEqual([])
    expect(voice.capture.drive).not.toHaveBeenCalled()
    expect(hook.result.current.held).toBe(false)
  })

  it('looks again while the audio clock runs behind the wall’s', async () => {
    const { hook, holds, pass } = rig({ rate: 0.5 })
    await act(async () => {
      void hook.result.current.hold(true)
      await vi.advanceTimersByTimeAsync(0)
    })
    await pass(FREEZE_LISTEN_SEC * 1000)
    // Half of it heard: not yet.
    expect(holds).toEqual([])
    await pass(FREEZE_LISTEN_SEC * 1000)
    expect(holds).toEqual([1])
  })

  it('does not wait for ever on a clock that stands still', async () => {
    const { hook, holds, pass } = rig({ rate: 0 })
    await act(async () => {
      void hook.result.current.hold(true)
      await vi.advanceTimersByTimeAsync(0)
    })
    await pass(FREEZE_LISTEN_SEC * 1000 * FREEZE_LISTEN_LOOKS)
    expect(holds).toEqual([1])
  })
})
