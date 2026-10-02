// @vitest-environment jsdom
//
// The page's size where something else draws it larger: a display host, which
// the static build is to itself inside another page.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  DISPLAY_HOST_KEY,
  DISPLAY_SIZE_STORAGE_KEY,
  useDisplaySize,
  viewportContent,
  type DisplayHost,
} from '@/pages/live/display-size'

function storage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  return {
    items,
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

const realTop = Object.getOwnPropertyDescriptor(window, 'top')!
const realScreen = Object.getOwnPropertyDescriptor(window, 'screen')!
const realMatchMedia = window.matchMedia

/** A phone, with the page as the whole tab or inside another page. */
function phone({ embedded }: { embedded: boolean }): void {
  window.matchMedia = ((query: string) => ({ matches: query === '(pointer: coarse)' })) as typeof window.matchMedia
  Object.defineProperty(window, 'top', { configurable: true, get: () => (embedded ? {} : window) })
  Object.defineProperty(window, 'screen', { configurable: true, value: { width: 393, height: 852 } })
}

function hostedBy(host: DisplayHost): void {
  ;(window as unknown as Record<string, DisplayHost>)[DISPLAY_HOST_KEY] = host
}

afterEach(() => {
  cleanup()
  window.matchMedia = realMatchMedia
  Object.defineProperty(window, 'top', realTop)
  Object.defineProperty(window, 'screen', realScreen)
  delete (window as unknown as Record<string, unknown>)[DISPLAY_HOST_KEY]
  document.head.innerHTML = ''
})

describe('useDisplaySize', () => {
  it('cannot be changed inside another page that has no host', () => {
    phone({ embedded: true })
    const { result } = renderHook(() => useDisplaySize(storage({ [DISPLAY_SIZE_STORAGE_KEY]: '150' })))
    expect(result.current).toMatchObject({ size: 100, applies: false, restarts: false })
  })

  it('starts a hosted page at its own size and gives every size to the host, not the viewport', () => {
    phone({ embedded: true })
    document.head.innerHTML = '<meta name="viewport" content="width=device-width">'
    const setSize = vi.fn()
    hostedBy({ setSize, restarts: true })
    const kept = storage()

    const { result } = renderHook(() => useDisplaySize(kept))
    // A phone in a whole tab starts at 125: here the larger size is for the person to ask for.
    expect(result.current).toMatchObject({ size: 100, applies: true, restarts: true })
    expect(setSize).toHaveBeenLastCalledWith(100)

    act(() => result.current.setSize(125))
    expect(result.current.size).toBe(125)
    expect(setSize).toHaveBeenLastCalledWith(125)
    expect(kept.items.get(DISPLAY_SIZE_STORAGE_KEY)).toBe('125')
    expect(document.querySelector('meta[name="viewport"]')?.getAttribute('content')).toBe('width=device-width')
  })

  it('opens at the size chosen before, in the frame its host scales', () => {
    phone({ embedded: true })
    const setSize = vi.fn()
    // In the frame the host only scales: no size starts the page again.
    hostedBy({ setSize })
    const { result } = renderHook(() => useDisplaySize(storage({ [DISPLAY_SIZE_STORAGE_KEY]: '150' })))
    expect(result.current).toMatchObject({ size: 150, applies: true, restarts: false })
    expect(setSize).toHaveBeenLastCalledWith(150)
  })

  it('starts from the size its host draws at already, where no storage holds the choice', () => {
    phone({ embedded: true })
    hostedBy({ setSize: vi.fn(), size: 125 })
    expect(renderHook(() => useDisplaySize(null)).result.current.size).toBe(125)
    // A kept choice is the later word.
    expect(renderHook(() => useDisplaySize(storage({ [DISPLAY_SIZE_STORAGE_KEY]: '150' }))).result.current.size).toBe(150)
  })

  it('tells the viewport in a whole tab, where there is no host', () => {
    phone({ embedded: false })
    document.head.innerHTML = '<meta name="viewport" content="width=device-width">'
    const { result } = renderHook(() => useDisplaySize(storage()))
    expect(result.current).toMatchObject({ size: 125, applies: true, restarts: false })
    expect(document.querySelector('meta[name="viewport"]')?.getAttribute('content')).toBe(viewportContent(125))
  })
})
