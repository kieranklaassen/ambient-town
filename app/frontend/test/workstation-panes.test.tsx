// @vitest-environment jsdom
//
// The shell's panes as the page keeps them: the bottom bar shows a chain, the
// mix or the perform deck, the chain and the mix at one height between them
// and the deck at its own, and the picked view is remembered in the
// browser's storage; the agent docks at the right of the field or floats,
// and that is remembered too. The hook measures the shell it is given, so
// the test hands it one of a known size.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import type { RefObject } from 'react'
import { afterAll, afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import PaneSplitter from '@/pages/live/pane-splitter'
import { useWorkstationPanes, type WorkstationPanes } from '@/pages/live/use-workstation-panes'
import {
  AGENT_PANE_STORAGE_KEY,
  BAR_TABS_ROWS,
  DEFAULT_AGENT_COLS,
  DEFAULT_BROWSER_COLS,
  DEFAULT_DEVICE_ROWS,
  DEFAULT_MIX_ROWS,
  DEFAULT_PERFORM_ROWS,
  INFO_VIEW_STORAGE_KEY,
  MIN_AGENT_COLS,
  MIN_BAR_COLS,
  RANDOMIZE_STORAGE_KEY,
  STATUS_ROWS,
  STRIP_VIEW_STORAGE_KEY,
  defaultViewRows,
} from '@/pages/live/workstation-layout'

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

/** A shell with the hook on it, and the divider of the bottom bar as the page wires it. */
function mount(storage: ReturnType<typeof memoryStorage> | null = null, agentOpen = false) {
  const seen: { panes: WorkstationPanes | null } = { panes: null }
  function Shell() {
    const panes = useWorkstationPanes(storage, agentOpen)
    seen.panes = panes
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
        <PaneSplitter
          orientation="vertical"
          edge="left"
          label="Resize agent"
          testId="pane-splitter-agent"
          onPointerDown={panes.startAgentDrag}
          onPointerMove={panes.moveAgentDrag}
          onPointerUp={panes.endDrag}
        />
        {panes.layout.infoCols > 0 && (
          // The info view's corner is on the page only while the layout gives it columns, and its divider with it.
          <PaneSplitter
            orientation="horizontal"
            label="Resize devices"
            testId="pane-splitter-info"
            onPointerDown={panes.startDeviceDrag}
            onPointerMove={panes.moveDeviceDrag}
            onPointerUp={panes.endDrag}
          />
        )}
      </main>
    )
  }
  render(<Shell />)
  return {
    get panes() {
      return seen.panes!
    },
    get rows() {
      return seen.panes!.layout.deviceRows
    },
    /** Drags the bar's divider until the bar is this many rows tall. */
    dragTo(rows: number) {
      const divider = screen.getByTestId('pane-splitter-devices')
      // The status bar lies under the bar: its top is that one row higher.
      const at = { pointerId: 1, clientY: SHELL.height - (rows + STATUS_ROWS) * 20 }
      fireEvent.pointerDown(divider, { pointerId: 1, clientY: 0 })
      fireEvent.pointerMove(divider, at)
      fireEvent.pointerUp(divider, at)
    },
    /** Drags the agent pane's divider until the pane is this many cells wide. */
    dragAgentTo(cols: number) {
      const divider = screen.getByTestId('pane-splitter-agent')
      const at = { pointerId: 1, clientX: SHELL.width - cols * 20 }
      fireEvent.pointerDown(divider, { pointerId: 1, clientX: 0 })
      fireEvent.pointerMove(divider, at)
      fireEvent.pointerUp(divider, at)
    },
  }
}

describe('the bottom bar’s view and its height', () => {
  it('starts on the mix at the mix’s height', () => {
    const shell = mount()
    expect(shell.panes.stripView).toBe('mix')
    expect(shell.rows).toBe(DEFAULT_MIX_ROWS)
  })

  it('gives the chain the mix’s height, so the bar does not jump from one to the other, dragged or not', () => {
    const shell = mount()
    act(() => shell.panes.setStripView('chain'))
    expect(shell.panes.stripView).toBe('chain')
    // More than the least its effects stand upright in: they grow to fill it.
    expect(shell.rows).toBe(DEFAULT_MIX_ROWS)
    expect(shell.rows).toBeGreaterThan(DEFAULT_DEVICE_ROWS)
    act(() => shell.panes.setStripView('mix'))
    expect(shell.rows).toBe(DEFAULT_MIX_ROWS)
    // A height dragged on the mix is the chain's too,
    shell.dragTo(16)
    expect(shell.rows).toBe(16)
    act(() => shell.panes.setStripView('chain'))
    expect(shell.rows).toBe(16)
    // and one dragged on the chain is the mix's.
    shell.dragTo(21)
    expect(shell.rows).toBe(21)
    act(() => shell.panes.setStripView('mix'))
    expect(shell.rows).toBe(21)
  })

  it('remembers one height for the chain and the mix between them, and the perform deck’s own', () => {
    const shell = mount()
    act(() => shell.panes.setStripView('chain'))
    shell.dragTo(9)
    expect(shell.rows).toBe(9)
    act(() => shell.panes.setStripView('mix'))
    expect(shell.rows).toBe(9)
    // The deck was not dragged: it has its own height still, and a drag of it leaves the other two theirs.
    act(() => shell.panes.setStripView('perform'))
    expect(shell.rows).toBe(DEFAULT_PERFORM_ROWS)
    shell.dragTo(12)
    expect(shell.rows).toBe(12)
    act(() => shell.panes.setStripView('mix'))
    expect(shell.rows).toBe(9)
    shell.dragTo(16)
    expect(shell.rows).toBe(16)
    act(() => shell.panes.setStripView('perform'))
    expect(shell.rows).toBe(12)
    act(() => shell.panes.setStripView('chain'))
    expect(shell.rows).toBe(16)
    act(() => shell.panes.setStripView('mix'))
    expect(shell.rows).toBe(16)
  })

  it('sets the bar’s height when asked in rows, as an agent does: the chain’s and the mix’s as one, the perform deck’s alone', () => {
    const shell = mount()
    act(() => {
      shell.panes.setStripView('mix')
      shell.panes.setPanes({ deviceRows: 14 })
    })
    expect(shell.rows).toBe(14 + BAR_TABS_ROWS)
    act(() => shell.panes.setStripView('chain'))
    expect(shell.rows).toBe(14 + BAR_TABS_ROWS)
    act(() => shell.panes.setPanes({ deviceRows: 5, browserCols: 20 }))
    expect(shell.rows).toBe(5 + BAR_TABS_ROWS)
    expect(shell.panes.layout.browserCols).toBe(20)
    act(() => shell.panes.setStripView('mix'))
    expect(shell.rows).toBe(5 + BAR_TABS_ROWS)
    // Asked for on the perform deck, the rows are the deck's and the other two keep theirs.
    act(() => {
      shell.panes.setStripView('perform')
      shell.panes.setPanes({ deviceRows: 11 })
    })
    expect(shell.rows).toBe(11)
    act(() => shell.panes.setStripView('chain'))
    expect(shell.rows).toBe(5 + BAR_TABS_ROWS)
    act(() => shell.panes.setStripView('perform'))
    expect(shell.rows).toBe(11)
  })

  it('keeps a view’s height within what the window leaves the timeline', () => {
    const shell = mount()
    act(() => shell.panes.setStripView('mix'))
    act(() => shell.panes.setPanes({ deviceRows: 400 }))
    // 45 rows of window, less the header, the status bar and the least the timeline keeps.
    expect(shell.rows).toBe(35)
  })

  it('keeps the picked view in storage and comes back to it', () => {
    const storage = memoryStorage()
    const first = mount(storage)
    expect(storage.items.has(STRIP_VIEW_STORAGE_KEY)).toBe(false)
    act(() => first.panes.setStripView('chain'))
    expect(storage.items.get(STRIP_VIEW_STORAGE_KEY)).toBe('chain')
    cleanup()

    const next = mount(storage)
    expect(next.panes.stripView).toBe('chain')
    // The chain it comes back to is as tall as the mix.
    expect(next.rows).toBe(DEFAULT_MIX_ROWS)
    act(() => next.panes.setStripView('mix'))
    expect(storage.items.get(STRIP_VIEW_STORAGE_KEY)).toBe('mix')
  })

  it('gives the perform deck a height of its own, and knows what showed under it', () => {
    const shell = mount()
    expect(shell.panes.barView).toBe('mix')
    act(() => shell.panes.setStripView('perform'))
    expect(shell.panes.stripView).toBe('perform')
    expect(shell.rows).toBe(DEFAULT_PERFORM_ROWS)
    // The device strip under the deck stays on the mix it was on.
    expect(shell.panes.barView).toBe('mix')
    shell.dragTo(12)
    expect(shell.rows).toBe(12)
    act(() => shell.panes.setStripView('chain'))
    expect(shell.panes.barView).toBe('chain')
    // The deck's drag was the deck's alone: the chain has the height it shares with the mix.
    expect(shell.rows).toBe(DEFAULT_MIX_ROWS)
    act(() => shell.panes.setStripView('perform'))
    // From the chain, the chain is what the deck gives back.
    expect(shell.panes.barView).toBe('chain')
    expect(shell.rows).toBe(12)
    act(() => shell.panes.setStripView(shell.panes.barView))
    expect(shell.panes.stripView).toBe('chain')
  })

  it('comes back on the perform deck when the visit before left it there, over the mix', () => {
    const storage = memoryStorage()
    const first = mount(storage)
    act(() => first.panes.setStripView('chain'))
    act(() => first.panes.setStripView('perform'))
    expect(storage.items.get(STRIP_VIEW_STORAGE_KEY)).toBe('perform')
    cleanup()

    const next = mount(storage)
    expect(next.panes.stripView).toBe('perform')
    expect(next.rows).toBe(DEFAULT_PERFORM_ROWS)
    // Which of the two showed before is not kept: the deck is over the mix.
    expect(next.panes.barView).toBe('mix')
  })
})

describe('a window that is not a whole number of rows tall', () => {
  afterEach(() => {
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(SHELL.height)
  })

  it('says what is left under the last row, for the panes over the bottom bar to take', () => {
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(913)
    const seen = mount()
    expect(seen.panes!.layout.rowCount).toBe(45)
    expect(seen.panes!.footSparePx).toBe(13)
  })

  it('has nothing left over at a whole number of rows', () => {
    const seen = mount()
    expect(seen.panes!.footSparePx).toBe(0)
  })
})

describe('the bottom bar in a narrow shell', () => {
  const PHONE = { width: 393, height: 740 }

  /** A phone held upright, for one test: the shell and the window's foot are the phone's. */
  function onAPhone(): void {
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(PHONE.width)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(PHONE.height)
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockReturnValue({
      x: 0,
      y: 0,
      left: 0,
      top: 0,
      right: PHONE.width,
      bottom: PHONE.height,
      width: PHONE.width,
      height: PHONE.height,
      toJSON: () => ({}),
    })
  }

  afterEach(() => {
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(SHELL.width)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(SHELL.height)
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
  })

  it('is its tabs taller than its view, and keeps the view’s rows when its divider is dragged', () => {
    onAPhone()
    const shell = mount()
    expect(shell.panes.layout.narrow).toBe(true)
    // A phone starts with the bar folded: opened, the chain has the rows the mix has in a window 37 rows high, fifteen, under the tabs.
    act(() => {
      shell.panes.setBarOpen(true)
      shell.panes.setStripView('chain')
    })
    expect(shell.rows).toBe(15 + BAR_TABS_ROWS)
    expect(defaultViewRows('chain', 37)).toBe(15)
    expect(defaultViewRows('mix', 37)).toBe(15)

    // Dragged to ten rows the bar is ten rows, eight of them the view's.
    const dragTo = (rows: number) => {
      const divider = screen.getByTestId('pane-splitter-devices')
      const at = { pointerId: 1, clientY: PHONE.height - rows * 20 }
      fireEvent.pointerDown(divider, { pointerId: 1, clientY: 0 })
      fireEvent.pointerMove(divider, at)
      fireEvent.pointerUp(divider, at)
    }
    dragTo(10)
    expect(shell.rows).toBe(10)
    expect(shell.rows - shell.panes.layout.barTabsRows).toBe(8)

    // Asked for in rows, as an agent does, it is the view that gets them.
    act(() => shell.panes.setPanes({ deviceRows: 7 }))
    expect(shell.rows).toBe(7 + BAR_TABS_ROWS)
  })
})

describe('the agent pane', () => {
  it('takes no columns while the agent is closed', () => {
    const shell = mount()
    expect(shell.panes.agentPane).toBe('docked')
    expect(shell.panes.agentFits).toBe(true)
    expect(shell.panes.layout.agentCols).toBe(0)
    expect(shell.panes.layout.timelineCols).toBe(58)
    // The width it comes back to.
    expect(shell.panes.agentCols).toBe(DEFAULT_AGENT_COLS)
  })

  it('docks at the right of the field once the agent is open, and gives the columns back when floated', () => {
    const shell = mount(null, true)
    expect(shell.panes.layout.agentCols).toBe(DEFAULT_AGENT_COLS)
    expect(shell.panes.layout.timelineCols).toBe(58 - DEFAULT_AGENT_COLS)
    act(() => shell.panes.setAgentPane('floating'))
    expect(shell.panes.agentPane).toBe('floating')
    expect(shell.panes.layout.agentCols).toBe(0)
    expect(shell.panes.layout.timelineCols).toBe(58)
    act(() => shell.panes.setAgentPane('docked'))
    expect(shell.panes.layout.agentCols).toBe(DEFAULT_AGENT_COLS)
  })

  it('is sized by its divider, measured from the shell’s right edge, within what fits', () => {
    const shell = mount(null, true)
    shell.dragAgentTo(25)
    expect(shell.panes.layout.agentCols).toBe(25)
    expect(shell.panes.agentCols).toBe(25)
    // The bottom bar's divider is another drag: it does not move this one.
    shell.dragTo(9)
    expect(shell.panes.layout.agentCols).toBe(25)
    shell.dragAgentTo(2)
    expect(shell.panes.layout.agentCols).toBe(MIN_AGENT_COLS)
    shell.dragAgentTo(70)
    // 72 cells of shell, less the browser and the least the field keeps.
    expect(shell.panes.layout.agentCols).toBe(46)
    expect(shell.panes.layout.timelineCols).toBe(12)
  })

  it('takes a width in cells when asked, as an agent does, and keeps it while it floats', () => {
    const shell = mount(null, true)
    act(() => shell.panes.setPanes({ agentCols: 30 }))
    expect(shell.panes.layout.agentCols).toBe(30)
    expect(shell.panes.layout.browserCols).toBe(DEFAULT_BROWSER_COLS)
    act(() => shell.panes.setAgentPane('floating'))
    expect(shell.panes.agentCols).toBe(30)
    act(() => shell.panes.setAgentPane('docked'))
    expect(shell.panes.layout.agentCols).toBe(30)
  })

  it('keeps where the agent was put in storage and comes back to it', () => {
    const storage = memoryStorage()
    const first = mount(storage, true)
    expect(storage.items.has(AGENT_PANE_STORAGE_KEY)).toBe(false)
    act(() => first.panes.setAgentPane('floating'))
    expect(storage.items.get(AGENT_PANE_STORAGE_KEY)).toBe('floating')
    cleanup()

    const next = mount(storage, true)
    expect(next.panes.agentPane).toBe('floating')
    expect(next.panes.layout.agentCols).toBe(0)
  })
})

describe('Randomize at the head of a sound’s chain', () => {
  it('starts open, and keeps whether it is folded in storage and comes back to it', () => {
    const storage = memoryStorage()
    const first = mount(storage)
    expect(first.panes.randomizeOpen).toBe(true)
    expect(storage.items.has(RANDOMIZE_STORAGE_KEY)).toBe(false)
    act(() => first.panes.setRandomizeOpen(false))
    expect(first.panes.randomizeOpen).toBe(false)
    expect(storage.items.get(RANDOMIZE_STORAGE_KEY)).toBe('off')
    cleanup()

    const next = mount(storage)
    expect(next.panes.randomizeOpen).toBe(false)
    act(() => next.panes.setRandomizeOpen(true))
    expect(storage.items.get(RANDOMIZE_STORAGE_KEY)).toBe('on')
  })

  it('is the browser’s alone: folding it changes nothing of the bar or the panes', () => {
    const shell = mount()
    const before = shell.panes.layout
    act(() => shell.panes.setRandomizeOpen(false))
    expect(shell.panes.layout).toEqual(before)
    expect(shell.panes.barOpen).toBe(true)
  })
})

describe('the info view', () => {
  it('has the corner under the browser until it is hidden, and the bottom bar takes the corner then', () => {
    const shell = mount()
    expect(shell.panes.infoView).toBe(true)
    expect(shell.panes.layout.infoCols).toBe(shell.panes.layout.browserCols)
    act(() => shell.panes.setInfoView(false))
    expect(shell.panes.infoView).toBe(false)
    expect(shell.panes.layout.infoCols).toBe(0)
  })

  it('is as wide as the browser, while the bottom bar beside it keeps its least', () => {
    const shell = mount()
    act(() => shell.panes.setPanes({ browserCols: 11 }))
    expect(shell.panes.layout.infoCols).toBe(11)
    act(() => shell.panes.setPanes({ browserCols: 30 }))
    expect(shell.panes.layout.infoCols).toBe(30)
    act(() => shell.panes.setPanes({ browserCols: 50 }))
    expect(shell.panes.layout.infoCols).toBe(shell.panes.layout.colCount - MIN_BAR_COLS)
  })

  it('stays hidden on the next visit once it was hidden', () => {
    const storage = memoryStorage()
    const first = mount(storage)
    act(() => first.panes.setInfoView(false))
    expect(storage.items.get(INFO_VIEW_STORAGE_KEY)).toBe('off')
    cleanup()
    expect(mount(storage).panes.infoView).toBe(false)
  })

  it('ends the drag of its divider when the bar folds under it and the corner goes', () => {
    const shell = mount()
    const corner = screen.getByTestId('pane-splitter-info')
    fireEvent.pointerDown(corner, { pointerId: 1, clientY: 0 })
    expect(shell.panes.dragging).toBe(true)
    // Down to the bar's last row: the bar folds, and beside a folded bar there is no corner.
    fireEvent.pointerMove(corner, { pointerId: 1, clientY: SHELL.height - (1 + STATUS_ROWS) * 20 })
    expect(shell.panes.barOpen).toBe(false)
    expect(screen.queryByTestId('pane-splitter-info')).toBeNull()
    // No pointer up reaches a divider that is off the page: the drag is over where the divider went.
    expect(shell.panes.dragging).toBe(false)
    // The same pointer over the bar's own divider, nothing pressed, opens and sizes nothing.
    fireEvent.pointerMove(screen.getByTestId('pane-splitter-devices'), {
      pointerId: 1,
      clientY: SHELL.height - (9 + STATUS_ROWS) * 20,
    })
    expect(shell.panes.barOpen).toBe(false)
  })

  it('leaves a drag of the bar’s own divider on while the bar is folded, to be dragged open again', () => {
    const shell = mount()
    const divider = screen.getByTestId('pane-splitter-devices')
    fireEvent.pointerDown(divider, { pointerId: 1, clientY: 0 })
    fireEvent.pointerMove(divider, { pointerId: 1, clientY: SHELL.height - (1 + STATUS_ROWS) * 20 })
    expect(shell.panes.barOpen).toBe(false)
    expect(shell.panes.dragging).toBe(true)
    fireEvent.pointerMove(divider, { pointerId: 1, clientY: SHELL.height - (9 + STATUS_ROWS) * 20 })
    expect(shell.panes.barOpen).toBe(true)
    expect(shell.rows).toBe(9)
    fireEvent.pointerUp(divider, { pointerId: 1 })
    expect(shell.panes.dragging).toBe(false)
  })
})
