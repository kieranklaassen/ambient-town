// @vitest-environment jsdom
//
// The channel the device strip shows, as the page wires it over the shell's
// panes: a chain asked for from anywhere else on the page comes up in the
// bottom bar, which opens if it was folded, and so does the Input tab that
// the record note's Show Input asks for.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, render } from '@testing-library/react'
import type { RefObject } from 'react'
import { afterAll, afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import { useShownChannel, type ShownChannel } from '@/pages/live/use-shown-channel'
import { useWorkstationPanes, type WorkstationPanes } from '@/pages/live/use-workstation-panes'
import { BAR_STORAGE_KEY, STRIP_VIEW_STORAGE_KEY } from '@/pages/live/workstation-layout'

const SHELL = { width: 1440, height: 900 }

beforeAll(() => {
  vi.stubGlobal(
    'ResizeObserver',
    class {
      observe() {}
      disconnect() {}
    },
  )
  vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(SHELL.width)
  vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(SHELL.height)
})

afterAll(() => {
  vi.unstubAllGlobals()
  vi.restoreAllMocks()
})

afterEach(cleanup)

function memoryStorage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  return {
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

/** A shell with the panes and the shown channel on it, as the page has them. */
function mount(stored: Record<string, string> = {}) {
  const seen: { panes: WorkstationPanes | null; shown: ShownChannel | null } = { panes: null, shown: null }
  const storage = memoryStorage(stored)
  function Shell() {
    const panes = useWorkstationPanes(storage, false, false)
    seen.panes = panes
    seen.shown = useShownChannel(panes)
    return <main ref={panes.shellRef as RefObject<HTMLElement>} />
  }
  render(<Shell />)
  return {
    get panes() {
      return seen.panes!
    },
    get shown() {
      return seen.shown!
    },
  }
}

describe('the channel the device strip shows', () => {
  it('starts on the keys, and follows the strip’s own tabs', () => {
    const shell = mount()
    expect(shell.shown.channel).toBe('instrument')
    expect(shell.shown.asked).toBe(0)
    act(() => shell.shown.setChannel('master'))
    expect(shell.shown.channel).toBe('master')
    // A tab pressed in the strip is not the page asking.
    expect(shell.shown.asked).toBe(0)
  })

  it('brings a chain up in a bar that was folded on the mix', () => {
    const shell = mount({ [STRIP_VIEW_STORAGE_KEY]: 'mix', [BAR_STORAGE_KEY]: 'off' })
    expect(shell.panes.barOpen).toBe(false)
    act(() => shell.shown.showChain('sound'))
    expect(shell.shown.channel).toBe('sound')
    expect(shell.panes.stripView).toBe('chain')
    expect(shell.panes.barOpen).toBe(true)
    expect(shell.shown.asked).toBe(1)
  })

  it('brings the Input tab forward in a bar that was folded, as Show Input says it does', () => {
    const shell = mount({ [STRIP_VIEW_STORAGE_KEY]: 'mix', [BAR_STORAGE_KEY]: 'off' })
    act(() => shell.shown.showInput())
    expect(shell.shown.channel).toBe('input')
    expect(shell.panes.stripView).toBe('chain')
    expect(shell.panes.barOpen).toBe(true)
  })

  it('counts Show Input as the page asking, so the strip’s Plug-ins tab gives way to the Input tab', () => {
    const shell = mount({ [STRIP_VIEW_STORAGE_KEY]: 'chain' })
    act(() => shell.shown.showInput())
    expect(shell.shown.asked).toBe(1)
    act(() => shell.shown.showInput())
    expect(shell.shown.asked).toBe(2)
  })
})
