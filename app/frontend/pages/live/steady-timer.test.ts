// A pace a covered page keeps (`steady-timer.ts`): turns taken from the worker's clock, and from the page's own
// timers where no worker can be started.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

const clocks = vi.hoisted(() => ({ made: 0, none: false, started: [] as { turn: () => void; ms: number; stopped: boolean }[] }))

vi.mock('@/player/worker-clock', () => ({
  workerClock: () => {
    clocks.made += 1
    if (clocks.none) return null
    return {
      setIntervalFn: (turn: () => void, ms: number) => clocks.started.push({ turn, ms, stopped: false }) - 1,
      clearIntervalFn: (id: number) => {
        clocks.started[id].stopped = true
      },
      dispose: () => {},
    }
  },
}))

beforeEach(() => {
  vi.resetModules()
  vi.useFakeTimers()
  clocks.made = 0
  clocks.none = false
  clocks.started.length = 0
})
afterEach(() => {
  vi.useRealTimers()
})

describe('a steady pace', () => {
  it('takes its turns from one worker clock, however many paces are kept', async () => {
    const { steadily } = await import('./steady-timer')
    const first = vi.fn()
    const second = vi.fn()
    const stopFirst = steadily(first, 33)
    const stopSecond = steadily(second, 50)
    expect(clocks.made).toBe(1)
    expect(clocks.started.map(({ ms }) => ms)).toEqual([33, 50])
    clocks.started[0].turn()
    clocks.started[0].turn()
    clocks.started[1].turn()
    expect(first).toHaveBeenCalledTimes(2)
    expect(second).toHaveBeenCalledTimes(1)

    stopFirst()
    expect(clocks.started.map(({ stopped }) => stopped)).toEqual([true, false])
    stopSecond()
    expect(clocks.started.map(({ stopped }) => stopped)).toEqual([true, true])
    // The page's own timers were never used.
    vi.advanceTimersByTime(1000)
    expect(first).toHaveBeenCalledTimes(2)
  })

  it('keeps the pace on the page where no worker can be started, and does not ask for one again', async () => {
    clocks.none = true
    const { steadily } = await import('./steady-timer')
    const turn = vi.fn()
    const stop = steadily(turn, 50)
    vi.advanceTimersByTime(200)
    expect(turn).toHaveBeenCalledTimes(4)
    stop()
    vi.advanceTimersByTime(200)
    expect(turn).toHaveBeenCalledTimes(4)
    steadily(vi.fn(), 50)()
    expect(clocks.made).toBe(1)
  })
})
