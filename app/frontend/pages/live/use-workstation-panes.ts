import { useCallback, useEffect, useLayoutEffect, useRef, useState, type PointerEvent, type RefObject } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import {
  BAR_SIDE_ROWS,
  BAR_STORAGE_KEY,
  BROWSER_STORAGE_KEY,
  DEFAULT_AGENT_COLS,
  DEFAULT_BROWSER_COLS,
  DEFAULT_STRIP_VIEW,
  defaultViewRows,
  HEADER_ROWS,
  MIN_DEVICE_ROWS,
  NARROW_INFO_STORAGE_KEY,
  RANDOMIZE_STORAGE_KEY,
  SHORT_BAR_STORAGE_KEY,
  STATUS_ROWS,
  WORKSTATION_CELL,
  agentPaneFits,
  barHeightOf,
  layoutWorkstation,
  readStoredAgentPane,
  readStoredInfoView,
  readStoredStripView,
  readStoredSwitch,
  snapCount,
  storeAgentPane,
  storeInfoView,
  storeStripView,
  storeSwitch,
  workstationForm,
  type AgentPane,
  type BarHeight,
  type BarView,
  type StripView,
  type WorkstationLayout,
} from './workstation-layout'

interface DragState {
  pane: 'browser' | 'devices' | 'agent'
  pointerId: number
  /** The divider that was pressed. */
  handle: HTMLElement
}

export interface WorkstationPanes {
  shellRef: RefObject<HTMLElement | null>
  /**
   * Goes on the element that holds the top bar's cells: where the window is
   * too narrow for them in one row they wrap, and the bar takes that many rows.
   */
  barRef: RefObject<HTMLDivElement | null>
  layout: WorkstationLayout
  /** What the shell has left under its last whole row, in px: the panes over the bottom bar take it. 0 in focus mode. */
  footSparePx: number
  /** What the bottom bar shows. The chain and the mix share one height, the perform deck keeps its own. */
  stripView: StripView
  /** The chain or the mix: the one that shows, or under the perform deck the one that showed last. */
  barView: BarView
  /** Shows the other view, at the height that view was last given. */
  setStripView: (view: StripView) => void
  /**
   * Sets a pane's size in cells, as a drag of its divider does; the layout
   * keeps it within what fits. `deviceRows` is the height of the view that shows.
   */
  setPanes: (panes: { browserCols?: number; deviceRows?: number; agentCols?: number }) => void
  /** Where the agent was last put: docked at the right of the field, or floating. */
  agentPane: AgentPane
  /** The docked agent pane's width in cells: what it has now, or what it comes back to. */
  agentCols: number
  setAgentPane: (pane: AgentPane) => void
  /** The shell is wide enough for the agent pane beside the browser and the field. */
  agentFits: boolean
  /**
   * Whether the info view shows: in the bottom left corner, or in a narrow
   * shell as a strip above the bottom bar. Each kind of screen keeps its own choice.
   */
  infoView: boolean
  setInfoView: (shown: boolean) => void
  /**
   * Whether the browser shows: a pane beside the field, or in a narrow shell
   * a drawer over it. The choice is kept between visits; on a small screen
   * (narrow or short) it is not, and the browser starts put away.
   */
  browserShown: boolean
  setBrowserShown: (shown: boolean) => void
  /**
   * Whether the bottom bar is open; folded, it is one row. A small screen (narrow or short) keeps its own choice and starts folded.
   * In focus mode the bar is put away and this is false, until the mixer is brought up (`focusMixer`).
   */
  barOpen: boolean
  setBarOpen: (open: boolean) => void
  /**
   * Whether Randomize, the first block of a painted sound's chain, is open; folded, it is a spine at the head of
   * the chain and the effects have its room. The choice is kept between visits, and is no part of a piece.
   */
  randomizeOpen: boolean
  setRandomizeOpen: (open: boolean) => void
  /**
   * In focus mode: whether the mixer is brought up under the field (M). The
   * bottom bar then has its rows there, on the chain or the mix (`barView`).
   * It is for the visit, not kept: focus mode starts as the field alone.
   */
  focusMixer: boolean
  setFocusMixer: (shown: boolean) => void
  /** Whether the rest of a one-row top bar is open under it as a menu. */
  menuOpen: boolean
  setMenuOpen: (open: boolean) => void
  dragging: boolean
  startBrowserDrag: (event: PointerEvent<HTMLButtonElement>) => void
  moveBrowserDrag: (event: PointerEvent<HTMLButtonElement>) => void
  startDeviceDrag: (event: PointerEvent<HTMLButtonElement>) => void
  moveDeviceDrag: (event: PointerEvent<HTMLButtonElement>) => void
  startAgentDrag: (event: PointerEvent<HTMLButtonElement>) => void
  moveAgentDrag: (event: PointerEvent<HTMLButtonElement>) => void
  endDrag: (event: PointerEvent<HTMLButtonElement>) => void
}

function readCellPx(el: HTMLElement): number {
  const raw = getComputedStyle(el).getPropertyValue('--sg-cell')
  const cellPx = Number.parseFloat(raw)
  return Number.isFinite(cellPx) && cellPx > 0 ? cellPx : WORKSTATION_CELL
}

/** The bottom bar: which view shows, and the height it was last given. */
interface StripPane {
  view: StripView
  /** The chain or the mix, whichever showed last: what the device strip is on under the perform deck. */
  bar: BarView
  /**
   * The height the bar was dragged or set to: one for the chain and the mix between them, so the bar does not
   * jump from one to the other, and one for the perform deck. Without one it is the default for this window
   * (`defaultViewRows`).
   */
  rows: Readonly<Partial<Record<BarHeight, number>>>
}

function stripPaneOn(view: StripView, bar: BarView): Pick<StripPane, 'view' | 'bar'> {
  return { view, bar: view === 'perform' ? bar : view }
}

/**
 * `storage` is where the picked view and the agent's place are kept between
 * visits; null keeps them for this one. `agentOpen` is whether the agent
 * shows at all: only an open, docked agent takes columns from the field.
 * `focus` is focus mode: the field has the whole shell, and each pane keeps
 * what it was set to for when the mode is left.
 */
export function useWorkstationPanes(
  storage: StorageLike | null = null,
  agentOpen = false,
  focus = false,
): WorkstationPanes {
  const shellRef = useRef<HTMLElement | null>(null)
  const barRef = useRef<HTMLDivElement | null>(null)
  const [headerRows, setHeaderRows] = useState(HEADER_ROWS)
  const dragRef = useRef<DragState | null>(null)
  const [cellPx, setCellPx] = useState(WORKSTATION_CELL)
  const [shellSize, setShellSize] = useState({ widthPx: 0, heightPx: 0 })
  const [browserCols, setBrowserCols] = useState(DEFAULT_BROWSER_COLS)
  const [strip, setStrip] = useState<StripPane>(() => ({
    ...stripPaneOn(readStoredStripView(storage), DEFAULT_STRIP_VIEW),
    rows: {},
  }))
  // In focus mode the bar is the device strip's alone (the perform deck is the bar on the field's foot there).
  const shownView = focus ? strip.bar : strip.view
  const shellRows = cellPx > 0 ? Math.floor(shellSize.heightPx / cellPx) : 0
  const deviceRows = strip.rows[barHeightOf(shownView)] ?? defaultViewRows(shownView, shellRows)
  /** The height of the view that shows: the chain's is the mix's too, the perform deck keeps its own. */
  const setDeviceRows = useCallback(
    (rows: number) => {
      setStrip((current) => {
        const height = barHeightOf(focus ? current.bar : current.view)
        return current.rows[height] === rows ? current : { ...current, rows: { ...current.rows, [height]: rows } }
      })
    },
    [focus],
  )
  const setStripView = useCallback(
    (view: StripView) => {
      setStrip((current) => (current.view === view ? current : { ...current, ...stripPaneOn(view, current.bar) }))
      storeStripView(storage, view)
    },
    [storage],
  )
  const [agentCols, setAgentCols] = useState(DEFAULT_AGENT_COLS)
  const [agentPane, setAgentPaneState] = useState<AgentPane>(() => readStoredAgentPane(storage))
  const setAgentPane = useCallback(
    (pane: AgentPane) => {
      setAgentPaneState(pane)
      storeAgentPane(storage, pane)
    },
    [storage],
  )
  // What kind of screen this is decides how the panes start, and which of the person's choices applies.
  const form = workstationForm({ ...shellSize, cellPx })
  const [cornerInfo, setCornerInfo] = useState(() => readStoredInfoView(storage))
  const [stripInfo, setStripInfo] = useState(() => readStoredSwitch(storage, NARROW_INFO_STORAGE_KEY) ?? false)
  const infoView = form.narrow ? stripInfo : cornerInfo
  const setInfoView = useCallback(
    (shown: boolean) => {
      if (form.narrow) {
        setStripInfo(shown)
        storeSwitch(storage, NARROW_INFO_STORAGE_KEY, shown)
      } else {
        setCornerInfo(shown)
        storeInfoView(storage, shown)
      }
    },
    [storage, form.narrow],
  )
  // On a small screen the browser starts put away, each visit, and the field has the room.
  const small = form.narrow || form.short
  const [browserPane, setBrowserPane] = useState(() => readStoredSwitch(storage, BROWSER_STORAGE_KEY) ?? true)
  const [smallBrowser, setSmallBrowser] = useState(false)
  const browserShown = small ? smallBrowser : browserPane
  const setBrowserShown = useCallback(
    (shown: boolean) => {
      if (small) setSmallBrowser(shown)
      else {
        setBrowserPane(shown)
        storeSwitch(storage, BROWSER_STORAGE_KEY, shown)
      }
    },
    [storage, small],
  )
  const [tallBar, setTallBar] = useState(() => readStoredSwitch(storage, BAR_STORAGE_KEY) ?? true)
  const [shortBar, setShortBar] = useState(() => readStoredSwitch(storage, SHORT_BAR_STORAGE_KEY) ?? false)
  const barWanted = small ? shortBar : tallBar
  const setBarOpen = useCallback(
    (open: boolean) => {
      if (small) setShortBar(open)
      else setTallBar(open)
      storeSwitch(storage, small ? SHORT_BAR_STORAGE_KEY : BAR_STORAGE_KEY, open)
    },
    [storage, small],
  )
  const [randomizeOpen, setRandomizeShown] = useState(() => readStoredSwitch(storage, RANDOMIZE_STORAGE_KEY) ?? true)
  const setRandomizeOpen = useCallback(
    (open: boolean) => {
      setRandomizeShown(open)
      storeSwitch(storage, RANDOMIZE_STORAGE_KEY, open)
    },
    [storage],
  )
  const [focusMixer, setFocusMixer] = useState(false)
  // It belongs to the mode: left with the mixer up, focus mode is the field alone the next time.
  useEffect(() => {
    if (!focus) setFocusMixer(false)
  }, [focus])
  const [menuOpen, setMenuOpen] = useState(false)
  const [dragging, setDragging] = useState(false)

  const measure = useCallback(() => {
    const el = shellRef.current
    if (!el) return
    const nextCell = readCellPx(el)
    setCellPx(nextCell)
    // The shell is padded by the screen's safe areas (a notch, the home bar): the cells are counted inside them.
    const style = getComputedStyle(el)
    const pad = (side: string) => Number.parseFloat(style.getPropertyValue(`padding-${side}`)) || 0
    setShellSize({
      widthPx: el.clientWidth - pad('left') - pad('right'),
      heightPx: el.clientHeight - pad('top') - pad('bottom'),
    })
  }, [])

  useLayoutEffect(() => {
    const el = shellRef.current
    if (!el) return
    measure()
    const observer = new ResizeObserver(measure)
    observer.observe(el)
    return () => observer.disconnect()
  }, [measure])

  // The top bar's cells wrap where they do not fit; the bar is as many rows as they take.
  useLayoutEffect(() => {
    const el = barRef.current
    if (!el) return
    const count = () => {
      // A bar not laid out has no height to read: the row count stays.
      if (el.offsetHeight > 0 && cellPx > 0) setHeaderRows(Math.max(HEADER_ROWS, Math.round(el.offsetHeight / cellPx)))
    }
    count()
    const observer = new ResizeObserver(count)
    observer.observe(el)
    return () => observer.disconnect()
  }, [cellPx])

  // As a menu the top bar is one row whatever was counted: its height is then the open menu's.
  const layout = layoutWorkstation(
    { widthPx: shellSize.widthPx, heightPx: shellSize.heightPx, cellPx },
    {
      browserCols,
      deviceRows,
      agentCols: agentOpen && agentPane === 'docked' ? agentCols : 0,
      infoView,
      headerRows,
      browser: browserShown,
      barOpen: barWanted,
      focus,
      focusMixer,
    },
  )

  const beginDrag = useCallback((event: PointerEvent<HTMLButtonElement>, pane: DragState['pane']) => {
    event.preventDefault()
    event.currentTarget.setPointerCapture(event.pointerId)
    dragRef.current = { pane, pointerId: event.pointerId, handle: event.currentTarget }
    setDragging(true)
  }, [])

  const startBrowserDrag = useCallback(
    (event: PointerEvent<HTMLButtonElement>) => beginDrag(event, 'browser'),
    [beginDrag],
  )

  const startDeviceDrag = useCallback(
    (event: PointerEvent<HTMLButtonElement>) => beginDrag(event, 'devices'),
    [beginDrag],
  )

  const startAgentDrag = useCallback(
    (event: PointerEvent<HTMLButtonElement>) => beginDrag(event, 'agent'),
    [beginDrag],
  )

  const moveBrowserDrag = useCallback(
    (event: PointerEvent<HTMLButtonElement>) => {
      const drag = dragRef.current
      const shell = shellRef.current
      if (!drag || drag.pane !== 'browser' || drag.pointerId !== event.pointerId || !shell) return
      const edge = shell.getBoundingClientRect().left + (Number.parseFloat(getComputedStyle(shell).paddingLeft) || 0)
      const next = snapCount(event.clientX - edge, cellPx)
      setBrowserCols((current) => (current === next ? current : next))
    },
    [cellPx],
  )

  // Dragged down to its last row the bar folds; dragged up from there it opens at that height.
  const moveDeviceDrag = useCallback(
    (event: PointerEvent<HTMLButtonElement>) => {
      const drag = dragRef.current
      const shell = shellRef.current
      if (!drag || drag.pane !== 'devices' || drag.pointerId !== event.pointerId || !shell) return
      const style = getComputedStyle(shell)
      const foot = shell.getBoundingClientRect().bottom - (Number.parseFloat(style.paddingBottom) || 0)
      // The status bar lies under the bottom bar: the bar's rows are counted from its top.
      const rows = snapCount(foot - event.clientY, cellPx) - (small || focus ? 0 : STATUS_ROWS)
      if (focus) {
        // The mixer under the field in focus mode: dragged down to nothing, it is put away.
        if (rows < MIN_DEVICE_ROWS) setFocusMixer(false)
        else setDeviceRows(Math.max(MIN_DEVICE_ROWS, rows - (form.narrow ? BAR_SIDE_ROWS : 0)))
        return
      }
      if (rows < MIN_DEVICE_ROWS) {
        if (barWanted) setBarOpen(false)
        return
      }
      if (!barWanted) setBarOpen(true)
      // What is kept is the view's rows: across a narrow shell the bar's side has a row of its own over them.
      setDeviceRows(Math.max(MIN_DEVICE_ROWS, rows - (form.narrow ? BAR_SIDE_ROWS : 0)))
    },
    [cellPx, setDeviceRows, barWanted, setBarOpen, form.narrow, small, focus],
  )

  // The agent pane's divider is its left edge: its width is measured from the shell's right.
  const moveAgentDrag = useCallback(
    (event: PointerEvent<HTMLButtonElement>) => {
      const drag = dragRef.current
      const shell = shellRef.current
      if (!drag || drag.pane !== 'agent' || drag.pointerId !== event.pointerId || !shell) return
      const edge = shell.getBoundingClientRect().right - (Number.parseFloat(getComputedStyle(shell).paddingRight) || 0)
      const next = snapCount(edge - event.clientX, cellPx)
      setAgentCols((current) => (current === next ? current : next))
    },
    [cellPx],
  )

  const endDrag = useCallback((event: PointerEvent<HTMLButtonElement>) => {
    const drag = dragRef.current
    if (!drag || drag.pointerId !== event.pointerId) return
    dragRef.current = null
    if (event.currentTarget.hasPointerCapture(event.pointerId)) {
      event.currentTarget.releasePointerCapture(event.pointerId)
    }
    setDragging(false)
  }, [])

  // A divider taken off the page mid-drag gets no pointer up: the info view's goes with the bar it folds. The drag ends there.
  useEffect(() => {
    const drag = dragRef.current
    if (!drag || drag.handle.isConnected) return
    dragRef.current = null
    setDragging(false)
  })

  const setPanes = useCallback(
    (panes: { browserCols?: number; deviceRows?: number; agentCols?: number }) => {
      if (panes.browserCols !== undefined) setBrowserCols(Math.round(panes.browserCols))
      if (panes.deviceRows !== undefined) setDeviceRows(Math.round(panes.deviceRows))
      if (panes.agentCols !== undefined) setAgentCols(Math.round(panes.agentCols))
    },
    [setDeviceRows],
  )

  // What the shell has left under its last whole row, under one row's height. It lay over the status bar as
  // an empty band between that and the bottom bar; the panes over the bottom bar are that much taller instead.
  // In focus mode there is no status bar, and the field's own bar takes what is left (`--al-foot-spare`).
  const spareRows = !layout.focus && layout.statusRows > 0 && layout.rowCount === shellRows
  const footSparePx = spareRows ? Math.max(0, Math.round(shellSize.heightPx - shellRows * cellPx)) : 0

  return {
    shellRef,
    barRef,
    layout,
    footSparePx,
    stripView: strip.view,
    barView: strip.bar,
    setStripView,
    setPanes,
    agentPane,
    agentCols: layout.agentCols || agentCols,
    setAgentPane,
    agentFits: agentPaneFits(layout.colCount),
    infoView,
    setInfoView,
    browserShown,
    setBrowserShown,
    barOpen: layout.barOpen,
    setBarOpen,
    randomizeOpen,
    setRandomizeOpen,
    focusMixer: focus && focusMixer,
    setFocusMixer,
    menuOpen: layout.menuBar && menuOpen,
    setMenuOpen,
    dragging,
    startBrowserDrag,
    moveBrowserDrag,
    startDeviceDrag,
    moveDeviceDrag,
    startAgentDrag,
    moveAgentDrag,
    endDrag,
  }
}
