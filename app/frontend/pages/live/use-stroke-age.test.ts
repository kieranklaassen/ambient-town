// @vitest-environment jsdom
//
// The hook that ages the strokes as the loop comes round (`use-stroke-age.ts`),
// on a transport that says what the test tells it to and a clock the test
// moves. How a stroke ages, and how the passes are counted, are in
// stroke-age.test.ts.

import { cleanup, renderHook } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import { setPlayedLoop } from '@/audio/loop-brace'
import type { Arrangement } from './arrangement'
import type { PassTransport } from './stroke-age'
import { AGE_TICK_MS, useStrokeAge } from './use-stroke-age'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

beforeEach(() => {
  vi.useFakeTimers()
})

afterEach(() => {
  cleanup()
  vi.useRealTimers()
  // The loop that plays is the module's own: the next test starts on the whole piece.
  setPlayedLoop(null)
})

/** The engine's transport as the count reads it: playing round a loop, on the pass the test says. */
function transport() {
  const state = { state: 'playing', loop: { enabled: true }, anchor: {} as object | null, iteration: 0, finished: false }
  const read: PassTransport = {
    get state() {
      return state.state
    },
    get loop() {
      return state.loop
    },
    get anchor() {
      return state.anchor
    },
    position: () => ({ iteration: state.iteration, finished: state.finished }),
  }
  return { state, read }
}

/** The hook on an engine with that transport, and an arrangement that lists what it is told. */
function ageing({ started = true, playing = true } = {}) {
  const { state, read } = transport()
  const age = vi.fn()
  const engineRef = { current: { engine: { transport: read } } as unknown as LiveEngine | null }
  const hook = renderHook(
    (props: { started: boolean; playing: boolean }) => useStrokeAge({ engineRef, arrangement: { age } as unknown as Arrangement, ...props }),
    { initialProps: { started, playing } },
  )
  /** The loop comes round `passes` times, and the hook looks. */
  const round = (passes: number) => {
    state.iteration += passes
    vi.advanceTimersByTime(AGE_TICK_MS)
  }
  return { state, age, hook, round }
}

describe('useStrokeAge', () => {
  it('tells the arrangement each time the loop comes round while it plays', () => {
    const { age, round } = ageing()
    round(0)
    expect(age).not.toHaveBeenCalled()
    round(1)
    expect(age).toHaveBeenCalledExactlyOnceWith(1)
    // A page that slept through three passes hears of all three, once.
    round(3)
    expect(age).toHaveBeenLastCalledWith(3)
    expect(age).toHaveBeenCalledTimes(2)
  })

  it('counts nothing before audio has started, or while the transport stands', () => {
    const waiting = ageing({ started: false })
    waiting.round(2)
    expect(waiting.age).not.toHaveBeenCalled()
    const stopped = ageing({ playing: false })
    stopped.round(2)
    expect(stopped.age).not.toHaveBeenCalled()
    // Set playing, it counts from where the loop then is: the two passes before are not its own.
    stopped.hook.rerender({ started: true, playing: true })
    stopped.round(0)
    expect(stopped.age).not.toHaveBeenCalled()
    stopped.round(1)
    expect(stopped.age).toHaveBeenCalledExactlyOnceWith(1)
  })

  it('ages nothing while a loop brace plays, however often the brace comes round', () => {
    const { age, round } = ageing()
    setPlayedLoop({ startSec: 8, endSec: 12 })
    round(1)
    round(5)
    round(1)
    expect(age).not.toHaveBeenCalled()
  })

  it('goes on ageing once the brace is gone, with the count afresh: the passes of the brace are not owed', () => {
    const { age, round } = ageing()
    round(1)
    expect(age).toHaveBeenCalledTimes(1)

    // A brace around four seconds comes round eight times in the time the piece would once.
    setPlayedLoop({ startSec: 8, endSec: 12 })
    round(8)
    expect(age).toHaveBeenCalledTimes(1)

    // The loop is the whole piece again. Nothing has come round since the hook last looked: nothing ages yet.
    setPlayedLoop(null)
    round(0)
    expect(age).toHaveBeenCalledTimes(1)
    // And the next time round is one pass, not the nine since the last that aged a stroke.
    round(1)
    expect(age).toHaveBeenCalledTimes(2)
    expect(age).toHaveBeenLastCalledWith(1)
  })

  it('stops looking when it is gone', () => {
    const { age, round, hook } = ageing()
    hook.unmount()
    round(4)
    expect(age).not.toHaveBeenCalled()
  })
})
