// @vitest-environment jsdom
//
// Focus mode and the full screen as the page holds them (`use-focus-mode.ts`):
// on by itself where the screen is touched, kept once it has been switched by
// hand, and the one key that is full screen pressed once and focus mode
// pressed twice.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { DOUBLE_PRESS_MS } from '@/pages/live/focus-keys'
import type { FullScreen } from '@/pages/live/full-screen'
import { useFocusMode } from '@/pages/live/use-focus-mode'
import { FOCUS_STORAGE_KEY } from '@/pages/live/workstation-layout'

afterEach(() => {
  cleanup()
  vi.useRealTimers()
  vi.unstubAllGlobals()
})

function memoryStorage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  return {
    items,
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

/** A screen that does as it is asked, at once, unless it cannot or will not. */
function fakeScreen({ supported = true, refuses = false } = {}) {
  let on = false
  const listeners = new Set<() => void>()
  const screen: FullScreen & { asked: boolean[] } = {
    asked: [],
    supported: () => supported,
    on: () => on,
    set: async (next) => {
      screen.asked.push(next)
      if (!supported || refuses) return false
      on = next
      for (const listener of listeners) listener()
      return true
    },
    watch: (listener) => {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
  }
  return screen
}

/** A screen that takes `ms` to be entered, as a Mac animates it, and will not be left until it has been. */
function slowScreen(ms: number) {
  let on = false
  const listeners = new Set<() => void>()
  const screen: FullScreen & { asked: boolean[] } = {
    asked: [],
    supported: () => true,
    on: () => on,
    set: async (next) => {
      screen.asked.push(next)
      if (next) {
        if (on) return true
        await new Promise((done) => setTimeout(done, ms))
      } else if (!on) {
        // Nothing to leave yet: a browser answers so while it is still entering.
        return false
      }
      on = next
      for (const listener of listeners) listener()
      return true
    },
    watch: (listener) => {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
  }
  return screen
}

/** The screen is worked with a finger, or with a pointer. */
function pointer(coarse: boolean) {
  vi.stubGlobal('matchMedia', (query: string) => ({ matches: coarse && query === '(pointer: coarse)' }))
}

/** Everything a press set going has happened: the browser's answer, and the page drawn again. */
const settle = () => act(async () => void (await Promise.resolve()))

describe('where focus mode starts', () => {
  it('is on where the screen is touched and off where it is pointed at', () => {
    pointer(true)
    expect(renderHook(() => useFocusMode(memoryStorage(), fakeScreen())).result.current.on).toBe(true)
    cleanup()
    pointer(false)
    expect(renderHook(() => useFocusMode(memoryStorage(), fakeScreen())).result.current.on).toBe(false)
  })

  it('is what it was last switched to by hand, whatever the screen', () => {
    pointer(true)
    const left = memoryStorage({ [FOCUS_STORAGE_KEY]: 'off' })
    expect(renderHook(() => useFocusMode(left, fakeScreen())).result.current.on).toBe(false)
    cleanup()
    pointer(false)
    const entered = memoryStorage({ [FOCUS_STORAGE_KEY]: 'on' })
    expect(renderHook(() => useFocusMode(entered, fakeScreen())).result.current.on).toBe(true)
  })

  it('keeps nothing until it is switched: a phone that was never left opens in it again', () => {
    pointer(true)
    const storage = memoryStorage()
    const { result } = renderHook(() => useFocusMode(storage, fakeScreen()))
    expect(storage.items.has(FOCUS_STORAGE_KEY)).toBe(false)
    act(() => result.current.set(false))
    expect(result.current.on).toBe(false)
    expect(storage.items.get(FOCUS_STORAGE_KEY)).toBe('off')
    act(() => result.current.set(true))
    expect(storage.items.get(FOCUS_STORAGE_KEY)).toBe('on')
  })

  it('works with no storage and where no query can be asked', () => {
    vi.stubGlobal('matchMedia', undefined)
    const { result } = renderHook(() => useFocusMode(null, fakeScreen()))
    expect(result.current.on).toBe(false)
    act(() => result.current.set(true))
    expect(result.current.on).toBe(true)
  })
})

describe('the key', () => {
  it('pressed once is full screen, and once more, later, the window again', async () => {
    vi.useFakeTimers()
    pointer(false)
    const screen = fakeScreen()
    const { result } = renderHook(() => useFocusMode(memoryStorage(), screen))
    expect(result.current.canFullScreen).toBe(true)

    act(() => result.current.pressKey())
    await settle()
    expect(result.current.fullScreen).toBe(true)
    expect(result.current.on).toBe(false)

    act(() => void vi.advanceTimersByTime(DOUBLE_PRESS_MS + 50))
    act(() => result.current.pressKey())
    // Leaving waits out the time a second press could come in.
    expect(screen.on()).toBe(true)
    act(() => void vi.advanceTimersByTime(DOUBLE_PRESS_MS))
    await settle()
    expect(result.current.fullScreen).toBe(false)
    expect(result.current.on).toBe(false)
  })

  it('pressed twice quickly is focus mode on the whole screen, and twice again gives both back', async () => {
    vi.useFakeTimers()
    pointer(false)
    const screen = fakeScreen()
    const storage = memoryStorage()
    const { result } = renderHook(() => useFocusMode(storage, screen))

    act(() => result.current.pressKey())
    act(() => void vi.advanceTimersByTime(120))
    act(() => result.current.pressKey())
    await settle()
    expect(result.current.on).toBe(true)
    expect(result.current.fullScreen).toBe(true)
    expect(storage.items.get(FOCUS_STORAGE_KEY)).toBe('on')
    // The screen was asked for once: the second press did not take it back.
    expect(screen.asked).toEqual([true])

    act(() => void vi.advanceTimersByTime(2000))
    act(() => result.current.pressKey())
    act(() => void vi.advanceTimersByTime(120))
    act(() => result.current.pressKey())
    act(() => void vi.advanceTimersByTime(DOUBLE_PRESS_MS))
    await settle()
    expect(result.current.on).toBe(false)
    expect(result.current.fullScreen).toBe(false)
    expect(storage.items.get(FOCUS_STORAGE_KEY)).toBe('off')
  })

  it('left by its own cell, a mode the key entered gives the window back too', async () => {
    vi.useFakeTimers()
    pointer(false)
    const screen = fakeScreen()
    const { result } = renderHook(() => useFocusMode(memoryStorage(), screen))
    act(() => result.current.pressKey())
    act(() => void vi.advanceTimersByTime(100))
    act(() => result.current.pressKey())
    await settle()
    expect(result.current.on && result.current.fullScreen).toBe(true)

    act(() => void vi.advanceTimersByTime(5000))
    act(() => result.current.set(false))
    await settle()
    expect(result.current.on).toBe(false)
    expect(result.current.fullScreen).toBe(false)
  })

  it('calls off a press still waiting when the mode is entered another way', async () => {
    vi.useFakeTimers()
    pointer(false)
    const screen = fakeScreen()
    const { result } = renderHook(() => useFocusMode(memoryStorage(), screen))
    await act(async () => void (await result.current.setFullScreen(true)))

    act(() => void vi.advanceTimersByTime(5000))
    act(() => result.current.pressKey())
    act(() => result.current.set(true))
    act(() => void vi.advanceTimersByTime(DOUBLE_PRESS_MS))
    await settle()
    expect(result.current.on).toBe(true)
    // The press was waiting to give the window back: the Focus cell took the mode first.
    expect(result.current.fullScreen).toBe(true)
    expect(screen.asked).toEqual([true])
  })

  it('leaves a screen that was full before the key was pressed twice as it was', async () => {
    vi.useFakeTimers()
    pointer(false)
    const screen = fakeScreen()
    const { result } = renderHook(() => useFocusMode(memoryStorage(), screen))
    await act(async () => void (await result.current.setFullScreen(true)))
    expect(result.current.fullScreen).toBe(true)

    act(() => void vi.advanceTimersByTime(5000))
    act(() => result.current.pressKey())
    act(() => void vi.advanceTimersByTime(100))
    act(() => result.current.pressKey())
    act(() => void vi.advanceTimersByTime(DOUBLE_PRESS_MS))
    await settle()
    expect(result.current.on).toBe(true)
    expect(result.current.fullScreen).toBe(true)

    act(() => result.current.set(false))
    await settle()
    expect(result.current.on).toBe(false)
    expect(result.current.fullScreen).toBe(true)
  })

  it('gives the screen back though it is asked to while the browser is still taking it', async () => {
    vi.useFakeTimers()
    pointer(false)
    const run = async (ms: number) => void (await act(async () => void (await vi.advanceTimersByTimeAsync(ms))))

    // Twice into focus mode, and Leave 200 ms later, with the screen 800 ms on its way.
    let screen = slowScreen(800)
    let hook = renderHook(() => useFocusMode(memoryStorage(), screen))
    act(() => hook.result.current.pressKey())
    await run(100)
    act(() => hook.result.current.pressKey())
    await run(200)
    act(() => hook.result.current.set(false))
    await run(2000)
    expect(hook.result.current.on).toBe(false)
    expect(screen.on()).toBe(false)
    expect(hook.result.current.fullScreen).toBe(false)
    cleanup()

    // Twice in, and twice out again before it has arrived.
    screen = slowScreen(800)
    hook = renderHook(() => useFocusMode(memoryStorage(), screen))
    act(() => hook.result.current.pressKey())
    await run(100)
    act(() => hook.result.current.pressKey())
    await run(400)
    act(() => hook.result.current.pressKey())
    await run(100)
    act(() => hook.result.current.pressKey())
    await run(2000)
    expect(hook.result.current.on).toBe(false)
    expect(screen.on()).toBe(false)
    cleanup()

    // Once in, and once more 420 ms later: out again.
    screen = slowScreen(800)
    hook = renderHook(() => useFocusMode(memoryStorage(), screen))
    act(() => hook.result.current.pressKey())
    await run(420)
    act(() => hook.result.current.pressKey())
    await run(2000)
    expect(screen.on()).toBe(false)
    // And whoever waits for the screen to settle is told when it has.
    act(() => hook.result.current.pressKey())
    let settled = false
    void hook.result.current.settled().then(() => (settled = true))
    await run(300)
    expect(settled).toBe(false)
    await run(600)
    expect(settled).toBe(true)
    expect(screen.on()).toBe(true)
  })

  it('where the page cannot have the screen, one press is focus mode and a quick second one is nothing more', async () => {
    vi.useFakeTimers()
    pointer(false)
    const screen = fakeScreen({ supported: false })
    const { result } = renderHook(() => useFocusMode(memoryStorage(), screen))
    expect(result.current.canFullScreen).toBe(false)

    act(() => result.current.pressKey())
    expect(result.current.on).toBe(true)
    act(() => void vi.advanceTimersByTime(100))
    act(() => result.current.pressKey())
    act(() => void vi.advanceTimersByTime(DOUBLE_PRESS_MS))
    await settle()
    expect(result.current.on).toBe(true)
    expect(screen.asked).toEqual([])

    act(() => void vi.advanceTimersByTime(2000))
    act(() => result.current.pressKey())
    expect(result.current.on).toBe(false)
  })

  it('says so when the browser refuses the screen to whoever asks without a press', async () => {
    pointer(false)
    const { result } = renderHook(() => useFocusMode(memoryStorage(), fakeScreen({ refuses: true })))
    let given = true
    await act(async () => void (given = await result.current.setFullScreen(true)))
    expect(given).toBe(false)
    expect(result.current.fullScreen).toBe(false)
  })
})
