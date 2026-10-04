// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { useLayoutEffect, useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { createValueStore, useValue, useValueSelector, useValueSelectorAtOnce } from './value-store'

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

describe('what must be on the page in the frame of the change', () => {
  // A frame of the playhead and a scroll change the store with no React turn around them.
  const outsideReact = async (change: () => void) => {
    const react = globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }
    react.IS_REACT_ACT_ENVIRONMENT = false
    try {
      change()
      // The rest of the turn: what a frame runs before it paints.
      await Promise.resolve()
    } finally {
      react.IS_REACT_ACT_ENVIRONMENT = true
    }
  }
  const pageOf = (scrollPx: number) => Math.floor(scrollPx / 100)

  it('is rendered before the turn is over, where the plain selector waits for React to get one', async () => {
    const scroll = createValueStore(0)
    const atOnce = renderHook(() => useValueSelectorAtOnce(scroll, pageOf))
    const later = renderHook(() => useValueSelector(scroll, pageOf))

    await outsideReact(() => scroll.set(4250))
    expect(atOnce.result.current).toBe(42)
    expect(later.result.current).toBe(0)

    await act(async () => {})
    expect(later.result.current).toBe(42)
  })

  it('renders again only when what was worked out changes, and by the way it is worked out now', async () => {
    const scroll = createValueStore(0)
    let renders = 0
    const hook = renderHook(
      ({ pagePx }) => {
        renders += 1
        return useValueSelectorAtOnce(scroll, (scrollPx) => Math.floor(scrollPx / pagePx))
      },
      { initialProps: { pagePx: 100 } },
    )
    await act(async () => scroll.set(99))
    expect(renders).toBe(1)
    await act(async () => scroll.set(100))
    expect(hook.result.current).toBe(1)
    expect(renders).toBe(2)

    hook.rerender({ pagePx: 50 })
    expect(hook.result.current).toBe(2)
    await act(async () => scroll.set(149))
    expect(hook.result.current).toBe(2)
    await act(async () => scroll.set(150))
    expect(hook.result.current).toBe(3)
  })

  it('renders once for a turn that changes the value more than once', async () => {
    const scroll = createValueStore(0)
    let renders = 0
    const hook = renderHook(() => {
      renders += 1
      return useValueSelectorAtOnce(scroll, pageOf)
    })
    await act(async () => {
      scroll.set(450)
      scroll.set(1230)
    })
    expect(hook.result.current).toBe(12)
    expect(renders).toBe(2)
  })

  it('leaves it to a render that came meanwhile, as a zoom step that scrolls as it lays itself out is one', async () => {
    const scroll = createValueStore(0)
    let renders = 0
    const hook = renderHook(
      ({ pagePx, scrollTo }) => {
        renders += 1
        const page = useValueSelectorAtOnce(scroll, (scrollPx) => Math.floor(scrollPx / pagePx))
        const [, laidOut] = useState(0)
        // As the timeline does on a zoom step: it scrolls its pane as it lays itself out, and measures itself again.
        useLayoutEffect(() => {
          scroll.set(scrollTo)
          laidOut(scrollTo)
        }, [scrollTo])
        return page
      },
      { initialProps: { pagePx: 100, scrollTo: 0 } },
    )
    expect(renders).toBe(1)
    await act(async () => hook.rerender({ pagePx: 50, scrollTo: 700 }))
    expect(hook.result.current).toBe(14)
    // The step and the render its own layout asked for: none for the page alone.
    expect(renders).toBe(3)
  })

  it('stops listening when the component goes', async () => {
    const scroll = createValueStore(0)
    let renders = 0
    const hook = renderHook(() => {
      renders += 1
      return useValueSelectorAtOnce(scroll, pageOf)
    })
    hook.unmount()
    await act(async () => scroll.set(900))
    expect(renders).toBe(1)
  })

  it('does not render a component that went before the turn was over', async () => {
    const scroll = createValueStore(0)
    let renders = 0
    const hook = renderHook(() => {
      renders += 1
      return useValueSelectorAtOnce(scroll, pageOf)
    })
    await act(async () => {
      scroll.set(900)
      hook.unmount()
    })
    expect(renders).toBe(1)
  })
})
