// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { useLayoutEffect } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { createValueStore, useValue, useValueSelector } from './value-store'

afterEach(cleanup)

describe('a value store', () => {
  it('holds the value it was last given', () => {
    const scroll = createValueStore(0)
    expect(scroll.get()).toBe(0)
    scroll.set(240)
    expect(scroll.get()).toBe(240)
  })

  it('tells its listeners of a change, and of nothing else', () => {
    const held = createValueStore<readonly number[]>([])
    const listener = vi.fn()
    const leave = held.subscribe(listener)

    const first = [1]
    held.set(first)
    expect(listener).toHaveBeenCalledTimes(1)
    // The same list again is no change; another list of the same things is one.
    held.set(first)
    expect(listener).toHaveBeenCalledTimes(1)
    held.set([1])
    expect(listener).toHaveBeenCalledTimes(2)

    leave()
    held.set([2])
    expect(listener).toHaveBeenCalledTimes(2)
  })

  it('has the new value to read by the time a listener hears of it', () => {
    const scroll = createValueStore(0)
    const heard: number[] = []
    scroll.subscribe(() => heard.push(scroll.get()))
    scroll.set(10)
    scroll.set(25)
    expect(heard).toEqual([10, 25])
  })

  it('does not tell a listener that left while the others were told', () => {
    const scroll = createValueStore(0)
    const second = vi.fn()
    let leaveSecond = () => {}
    scroll.subscribe(() => leaveSecond())
    leaveSecond = scroll.subscribe(second)
    scroll.set(1)
    expect(second).not.toHaveBeenCalled()
  })
})

describe('reading a value store in a component', () => {
  it('renders again every time the value changes, and not when it is set to what it is', () => {
    const scroll = createValueStore(40)
    let renders = 0
    const hook = renderHook(() => {
      renders += 1
      return useValue(scroll)
    })
    expect(hook.result.current).toBe(40)
    expect(renders).toBe(1)

    act(() => scroll.set(41))
    expect(hook.result.current).toBe(41)
    expect(renders).toBe(2)
    act(() => scroll.set(41))
    expect(renders).toBe(2)
  })

  it('renders again only when what was worked out from it changes', () => {
    const held = createValueStore({ seconds: [1.5, 2] })
    let renders = 0
    const hook = renderHook(() => {
      renders += 1
      return useValueSelector(held, (value) => value.seconds.reduce((total, sec) => total + sec, 0))
    })
    expect(hook.result.current).toBe(3.5)

    // Another object that comes to the same.
    act(() => held.set({ seconds: [3.5] }))
    expect(renders).toBe(1)
    act(() => held.set({ seconds: [3.5, 1] }))
    expect(hook.result.current).toBe(4.5)
    expect(renders).toBe(2)
  })

  it('shows a value set while the component above was laid out, before anything else happens', () => {
    const scroll = createValueStore(0)
    const seen: number[] = []
    renderHook(() => {
      const value = useValue(scroll)
      seen.push(value)
      // As the timeline does: it scrolls its pane in its own layout effect, after what is in it has begun to listen.
      useLayoutEffect(() => scroll.set(300), [])
      return value
    })
    expect(seen).toEqual([0, 300])
  })

  it('stops listening when the component goes', () => {
    const scroll = createValueStore(0)
    let renders = 0
    const hook = renderHook(() => {
      renders += 1
      return useValue(scroll)
    })
    hook.unmount()
    scroll.set(9)
    expect(renders).toBe(1)
  })

  it('listens to another store when it is given one', () => {
    const one = createValueStore(1)
    const two = createValueStore(2)
    const hook = renderHook(({ store }) => useValue(store), { initialProps: { store: one } })
    hook.rerender({ store: two })
    expect(hook.result.current).toBe(2)
    act(() => one.set(10))
    expect(hook.result.current).toBe(2)
    act(() => two.set(20))
    expect(hook.result.current).toBe(20)
  })
})
