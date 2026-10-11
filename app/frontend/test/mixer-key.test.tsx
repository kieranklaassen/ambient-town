// @vitest-environment jsdom
//
// The mixer on one key (M), as the page wires it over the shell's panes: out
// of focus mode it opens the bottom bar on the mix and puts the bar back as
// it was; in focus mode it brings the bar up under the field and puts it
// away, and the mode and the bar are left as they were.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import type { RefObject } from 'react'
import { afterAll, afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import PaneSplitter from '@/pages/live/pane-splitter'
import { useMixerKey, type MixerKey } from '@/pages/live/use-mixer-key'
import { useWorkstationPanes, type WorkstationPanes } from '@/pages/live/use-workstation-panes'
import {
  BAR_STORAGE_KEY,
  DEFAULT_DEVICE_ROWS,
  DEFAULT_MIX_ROWS,
  STATUS_ROWS,
  STRIP_VIEW_STORAGE_KEY,
} from '@/pages/live/workstation-layout'

const SHELL = { width: 1440, height: 900 }
const ROWS = SHELL.height / 20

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
  // The shell fills the window: its bottom edge is what a drag of the divider measures from.
  vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockReturnValue({
    x: 0,
    y: 0,
    left: 0,
    top: 0,
    right: SHELL.width,
    bottom: SHELL.height,
    width: SHELL.width,
    height: SHELL.height,
    toJSON: () => ({}),
  })
  // jsdom has no pointer capture; the divider asks for it.
  HTMLElement.prototype.setPointerCapture = () => {}
  HTMLElement.prototype.releasePointerCapture = () => {}
  HTMLElement.prototype.hasPointerCapture = () => false
})

afterAll(() => {
  vi.unstubAllGlobals()
  vi.restoreAllMocks()
})

afterEach(cleanup)

function memoryStorage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  return {
    items,
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

/** A shell with the panes and the mixer's key on it, in focus mode or out of it. */
function mount({ focus = false, stored = {} }: { focus?: boolean; stored?: Record<string, string> } = {}) {
  const storage = memoryStorage(stored)
  const seen: { panes: WorkstationPanes | null; mixer: MixerKey | null } = { panes: null, mixer: null }
  function Shell({ focused }: { focused: boolean }) {
    const panes = useWorkstationPanes(storage, false, focused)
    seen.panes = panes
    seen.mixer = useMixerKey(panes)
    return (
      <main ref={panes.shellRef as RefObject<HTMLElement>}>
        <PaneSplitter
          orientation="horizontal"
          label="Resize devices"
          testId="pane-splitter-devices"
          onPointerDown={panes.startDeviceDrag}
          onPointerMove={panes.moveDeviceDrag}
          onPointerUp={panes.endDrag}
        />
      </main>
    )
  }
  const view = render(<Shell focused={focus} />)
  return {
    storage,
    get panes() {
      return seen.panes!
    },
    get mixer() {
      return seen.mixer!
    },
    /** What M does: the mixer if it is not on screen, and away with it if it is. */
    press() {
      act(() => seen.mixer!.show(!seen.mixer!.shown))
    },
    setFocus(focused: boolean) {
      view.rerender(<Shell focused={focused} />)
    },
    /** Drags the bar's top edge until the bar would be this many rows tall, counted from the shell's foot. */
    dragTo(rows: number) {
      const divider = screen.getByTestId('pane-splitter-devices')
      const at = { pointerId: 1, clientY: SHELL.height - rows * 20 }
      fireEvent.pointerDown(divider, { pointerId: 1, clientY: 0 })
      fireEvent.pointerMove(divider, at)
      fireEvent.pointerUp(divider, at)
    },
  }
}

describe('M out of focus mode', () => {
  it('jumps from a chain to the mixer, and back to the chain, and the bar is as tall all the way', () => {
    const shell = mount({ stored: { [STRIP_VIEW_STORAGE_KEY]: 'chain' } })
    expect(shell.mixer.shown).toBe(false)
    // The chain has the mix's height, more than the least its effects stand upright in.
    expect(shell.panes.layout.deviceRows).toBe(DEFAULT_MIX_ROWS)
    expect(DEFAULT_MIX_ROWS).toBeGreaterThan(DEFAULT_DEVICE_ROWS)
    shell.press()
    expect(shell.mixer.shown).toBe(true)
    expect(shell.panes.stripView).toBe('mix')
    expect(shell.panes.layout.deviceRows).toBe(DEFAULT_MIX_ROWS)
    shell.press()
    expect(shell.mixer.shown).toBe(false)
    expect(shell.panes.stripView).toBe('chain')
    expect(shell.panes.barOpen).toBe(true)
    expect(shell.panes.layout.deviceRows).toBe(DEFAULT_MIX_ROWS)
    // Dragged on the chain, the height is the mixer's too, and the chain's again after it. Out of focus mode the
    // status bar lies under the bar: its top edge is that one row higher.
    shell.dragTo(16 + STATUS_ROWS)
    expect(shell.panes.layout.deviceRows).toBe(16)
    shell.press()
    expect(shell.panes.stripView).toBe('mix')
    expect(shell.panes.layout.deviceRows).toBe(16)
    shell.press()
    expect(shell.panes.stripView).toBe('chain')
    expect(shell.panes.layout.deviceRows).toBe(16)
  })

  it('opens a folded bar on the mixer, and folds it again', () => {
    const shell = mount({ stored: { [STRIP_VIEW_STORAGE_KEY]: 'chain', [BAR_STORAGE_KEY]: 'off' } })
    expect(shell.panes.barOpen).toBe(false)
    shell.press()
    expect(shell.mixer.shown).toBe(true)
    expect(shell.panes.barOpen).toBe(true)
    shell.press()
    expect(shell.panes.barOpen).toBe(false)
    expect(shell.panes.stripView).toBe('chain')
  })

  it('comes from the perform deck and goes back to it', () => {
    const shell = mount()
    act(() => shell.panes.setStripView('perform'))
    shell.press()
    expect(shell.panes.stripView).toBe('mix')
    shell.press()
    expect(shell.panes.stripView).toBe('perform')
  })

  it('folds away a mixer that was there all along, and brings it back', () => {
    const shell = mount()
    // The page opens on the mix.
    expect(shell.mixer.shown).toBe(true)
    shell.press()
    expect(shell.mixer.shown).toBe(false)
    expect(shell.panes.stripView).toBe('mix')
    expect(shell.panes.barOpen).toBe(false)
    shell.press()
    expect(shell.mixer.shown).toBe(true)
    expect(shell.panes.barOpen).toBe(true)
    shell.press()
    expect(shell.panes.barOpen).toBe(false)
  })

  it('forgets where it came from once the bar is taken somewhere else by hand', () => {
    const shell = mount({ stored: { [STRIP_VIEW_STORAGE_KEY]: 'perform' } })
    shell.press()
    expect(shell.panes.stripView).toBe('mix')
    // Into a chain by a strip's door and back by Mix at its head: the deck is no longer where the mixer came from.
    act(() => shell.panes.setStripView('chain'))
    act(() => shell.panes.setStripView('mix'))
    shell.press()
    expect(shell.panes.stripView).toBe('mix')
    expect(shell.panes.barOpen).toBe(false)
  })

  it('does nothing when asked for what already is', () => {
    const shell = mount({ stored: { [STRIP_VIEW_STORAGE_KEY]: 'chain' } })
    act(() => shell.mixer.show(false))
    expect(shell.panes.stripView).toBe('chain')
    expect(shell.panes.barOpen).toBe(true)
    act(() => shell.mixer.show(true))
    act(() => shell.mixer.show(true))
    shell.press()
    expect(shell.panes.stripView).toBe('chain')
  })
})

describe('M in focus mode', () => {
  it('brings the mixer up under the field and puts it away, and leaves the bar as it was', () => {
    const shell = mount({ focus: true, stored: { [STRIP_VIEW_STORAGE_KEY]: 'chain' } })
    expect(shell.panes.layout).toMatchObject({ focus: true, deviceRows: 0, contentRows: ROWS, barOpen: false })
    shell.press()
    expect(shell.mixer.shown).toBe(true)
    expect(shell.panes.focusMixer).toBe(true)
    // Still focus mode: no top bar, no status bar, and the mixer along the last rows.
    expect(shell.panes.layout).toMatchObject({
      focus: true,
      headerRows: 0,
      statusRows: 0,
      barOpen: true,
      deviceRows: DEFAULT_MIX_ROWS,
      contentRows: ROWS - DEFAULT_MIX_ROWS,
    })
    shell.press()
    expect(shell.mixer.shown).toBe(false)
    expect(shell.panes.layout).toMatchObject({ focus: true, deviceRows: 0, contentRows: ROWS })
    // The bar is on its chain again for when the mode is left, and was never folded or opened behind the mode's back.
    expect(shell.panes.stripView).toBe('chain')
    expect(shell.storage.items.get(BAR_STORAGE_KEY)).toBeUndefined()
    shell.setFocus(false)
    // Its chain is as tall as the mixer was.
    expect(shell.panes.layout).toMatchObject({ focus: false, barOpen: true, deviceRows: DEFAULT_MIX_ROWS })
  })

  it('goes back to the mixer from a chain gone into there, and M after that puts the bar away', () => {
    const shell = mount({ focus: true, stored: { [STRIP_VIEW_STORAGE_KEY]: 'chain' } })
    shell.press()
    // The Chain door at the foot of a strip.
    act(() => shell.panes.setStripView('chain'))
    expect(shell.mixer.shown).toBe(false)
    // The chain is as tall as the mixer it was gone into from: the bar under the field does not jump.
    expect(shell.panes.layout.deviceRows).toBe(DEFAULT_MIX_ROWS)
    shell.press()
    expect(shell.mixer.shown).toBe(true)
    shell.press()
    expect(shell.panes.focusMixer).toBe(false)
    expect(shell.panes.stripView).toBe('chain')
  })

  it('shows the mixer over a bar that was on the perform deck, and gives the deck back', () => {
    const shell = mount({ focus: true, stored: { [STRIP_VIEW_STORAGE_KEY]: 'perform' } })
    shell.press()
    expect(shell.panes.stripView).toBe('mix')
    expect(shell.panes.layout.deviceRows).toBe(DEFAULT_MIX_ROWS)
    shell.press()
    expect(shell.panes.stripView).toBe('perform')
  })

  it('goes with the mode: left with the mixer up, the bar is as it was and the next focus mode is the field alone', () => {
    const shell = mount({ focus: true, stored: { [STRIP_VIEW_STORAGE_KEY]: 'chain' } })
    shell.press()
    shell.setFocus(false)
    expect(shell.panes.focusMixer).toBe(false)
    expect(shell.panes.stripView).toBe('chain')
    expect(shell.panes.layout).toMatchObject({ focus: false, deviceRows: DEFAULT_MIX_ROWS })
    shell.setFocus(true)
    expect(shell.panes.layout).toMatchObject({ focus: true, deviceRows: 0 })
    expect(shell.mixer.shown).toBe(false)
  })

  it('is put away by its fold cell and by Esc, which only say so to the panes', () => {
    const shell = mount({ focus: true, stored: { [STRIP_VIEW_STORAGE_KEY]: 'chain' } })
    shell.press()
    act(() => shell.panes.setFocusMixer(false))
    expect(shell.mixer.shown).toBe(false)
    expect(shell.panes.stripView).toBe('chain')
    expect(shell.panes.layout.deviceRows).toBe(0)
  })

  it('is as tall as its edge is dragged, with no status bar under it, and dragged down to nothing it is put away', () => {
    const shell = mount({ focus: true, stored: { [STRIP_VIEW_STORAGE_KEY]: 'chain' } })
    shell.press()
    shell.dragTo(18)
    expect(shell.panes.layout.deviceRows).toBe(18)
    expect(shell.panes.layout.contentRows).toBe(ROWS - 18)
    shell.dragTo(1)
    expect(shell.panes.focusMixer).toBe(false)
    expect(shell.panes.stripView).toBe('chain')
    // Neither the fold nor its choice was touched: out of focus mode the bar is open as before.
    expect(shell.storage.items.get(BAR_STORAGE_KEY)).toBeUndefined()
    // The mix keeps the height it was dragged to for the next time.
    shell.press()
    expect(shell.panes.layout.deviceRows).toBe(18)
    // Dragged again, to another height, it is the chain's too once the mode is left.
    shell.dragTo(14)
    expect(shell.panes.layout.deviceRows).toBe(14)
    shell.press()
    shell.setFocus(false)
    expect(shell.panes.layout).toMatchObject({ focus: false, barOpen: true, deviceRows: 14 })
    expect(shell.panes.stripView).toBe('chain')
  })
})
