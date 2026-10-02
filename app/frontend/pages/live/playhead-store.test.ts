// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { createPlayheadStore, usePlayheadSec, usePlayheadSelector } from './playhead-store'

afterEach(cleanup)

describe('the playhead store', () => {
  it('holds where the playhead is and how long the timeline has run', () => {
    const playhead = createPlayheadStore()
    expect(playhead.get()).toBe(0)
    expect(playhead.elapsed()).toBe(0)

    playhead.set(4.5)
    expect(playhead.get()).toBe(4.5)
    expect(playhead.elapsed()).toBe(4.5)

    // The loop came round: the place in the pass and where the pass began are said together.
    playhead.set(0.25, 32)
    expect(playhead.get()).toBe(0.25)
    expect(playhead.passStart()).toBe(32)
    expect(playhead.elapsed()).toBe(32.25)

    // A place said alone stays in the pass.
    playhead.set(8)
    expect(playhead.elapsed()).toBe(40)
    expect(createPlayheadStore(3, 64).elapsed()).toBe(67)
  })

  it('tells its listeners of a change, and of nothing else', () => {
    const playhead = createPlayheadStore()
    const listener = vi.fn()
    const leave = playhead.subscribe(listener)

    playhead.set(1)
    expect(listener).toHaveBeenCalledTimes(1)
    // The same place again, as a frame that lands on the same millisecond says it.
    playhead.set(1)
    playhead.set(1, 0)
    expect(listener).toHaveBeenCalledTimes(1)
    // The pass alone moving on is a change: the run is another.
    playhead.set(1, 32)
    expect(listener).toHaveBeenCalledTimes(2)

    leave()
    playhead.set(2)
    expect(listener).toHaveBeenCalledTimes(2)
  })

  it('has the new place to read by the time a listener hears of it', () => {
    const playhead = createPlayheadStore()
    const heard: number[] = []
    playhead.subscribe(() => heard.push(playhead.elapsed()))
    playhead.set(31.9)
    playhead.set(0.1, 32)
    expect(heard).toEqual([31.9, 32.1])
  })

  it('does not tell a listener that left while the others were told', () => {
    const playhead = createPlayheadStore()
    const second = vi.fn()
    let leaveSecond = () => {}
    playhead.subscribe(() => leaveSecond())
    leaveSecond = playhead.subscribe(second)
    playhead.set(1)
    expect(second).not.toHaveBeenCalled()
  })
})

describe('usePlayheadSec', () => {
  it('renders again each time the playhead moves', () => {
    const playhead = createPlayheadStore(2)
    let renders = 0
    const hook = renderHook(() => {
      renders += 1
      return usePlayheadSec(playhead)
    })
    expect(hook.result.current).toBe(2)
    act(() => playhead.set(2.016))
    expect(hook.result.current).toBe(2.016)
    act(() => playhead.set(2.033))
    expect(hook.result.current).toBe(2.033)
    expect(renders).toBe(3)
  })

  it('stops listening when it is gone', () => {
    const inner = createPlayheadStore()
    let listening = 0
    const playhead = {
      ...inner,
      subscribe: (listener: () => void) => {
        listening += 1
        const leave = inner.subscribe(listener)
        return () => {
          listening -= 1
          leave()
        }
      },
    }
    const hook = renderHook(() => usePlayheadSec(playhead))
    expect(listening).toBe(1)
    hook.unmount()
    expect(listening).toBe(0)
  })
})

describe('usePlayheadSelector', () => {
  it('renders again only when what it works out changes', () => {
    const playhead = createPlayheadStore()
    let renders = 0
    const hook = renderHook(() => {
      renders += 1
      return usePlayheadSelector(playhead, (sec) => sec.toFixed(2))
    })
    expect(hook.result.current).toBe('0.00')
    expect(renders).toBe(1)

    // Frames inside one hundredth: the store is told of each, the hook renders for none.
    act(() => playhead.set(0.001))
    act(() => playhead.set(0.004))
    expect(renders).toBe(1)

    act(() => playhead.set(0.012))
    expect(hook.result.current).toBe('0.01')
    expect(renders).toBe(2)
  })

  it('is handed how long the timeline has run, and one of a list’s own items stays the same item', () => {
    const playhead = createPlayheadStore(1, 32)
    const marks = [{ sec: 0 }, { sec: 40 }]
    let renders = 0
    const hook = renderHook(() => {
      renders += 1
      return usePlayheadSelector(playhead, (_sec, elapsedSec) => marks.findLast((mark) => mark.sec <= elapsedSec) ?? null)
    })
    expect(hook.result.current).toBe(marks[0])
    act(() => playhead.set(6))
    expect(renders).toBe(1)
    act(() => playhead.set(9))
    expect(hook.result.current).toBe(marks[1])
    expect(renders).toBe(2)
  })

  it('works out from what the last render gave it', () => {
    const playhead = createPlayheadStore(10)
    const hook = renderHook(({ from }: { from: number }) => usePlayheadSelector(playhead, (sec) => sec > from), {
      initialProps: { from: 5 },
    })
    expect(hook.result.current).toBe(true)
    hook.rerender({ from: 20 })
    expect(hook.result.current).toBe(false)
    act(() => playhead.set(25))
    expect(hook.result.current).toBe(true)
  })
})
