import { useCallback, useLayoutEffect, useRef, useState, type PointerEvent, type RefObject } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import {
  DEFAULT_AGENT_COLS,
  DEFAULT_BROWSER_COLS,
  DEFAULT_VIEW_ROWS,
  HEADER_ROWS,
  WORKSTATION_CELL,
  agentPaneFits,
  layoutWorkstation,
  readStoredAgentPane,
  readStoredInfoView,
  readStoredStripView,
  snapCount,
  storeAgentPane,
  storeInfoView,
  storeStripView,
  type AgentPane,
  type StripView,
  type WorkstationLayout,
} from './workstation-layout'

interface DragState {
  pane: 'browser' | 'devices' | 'agent'
  pointerId: number
}

export interface WorkstationPanes {
  shellRef: RefObject<HTMLElement | null>
  /**
   * Goes on the element that holds the top bar's cells: where the window is
   * too narrow for them in one row they wrap, and the bar takes that many rows.
   */
  barRef: RefObject<HTMLDivElement | null>
  layout: WorkstationLayout
  /** What the bottom bar shows. Each view keeps its own height. */
  stripView: StripView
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
  /** Whether the info view shows in the bottom left corner. */
  infoView: boolean
  setInfoView: (shown: boolean) => void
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

/** The bottom bar: which view shows, and the height each view was last given. */
interface StripPane {
  view: StripView
  rows: Readonly<Record<StripView, number>>
}

/**
 * `storage` is where the picked view and the agent's place are kept between
 * visits; null keeps them for this one. `agentOpen` is whether the agent
 * shows at all: only an open, docked agent takes columns from the field.
 */
export function useWorkstationPanes(storage: StorageLike | null = null, agentOpen = false): WorkstationPanes {
  const shellRef = useRef<HTMLElement | null>(null)
  const barRef = useRef<HTMLDivElement | null>(null)
  const [headerRows, setHeaderRows] = useState(HEADER_ROWS)
  const dragRef = useRef<DragState | null>(null)
  const [cellPx, setCellPx] = useState(WORKSTATION_CELL)
  const [shellSize, setShellSize] = useState({ widthPx: 0, heightPx: 0 })
  const [browserCols, setBrowserCols] = useState(DEFAULT_BROWSER_COLS)
  const [strip, setStrip] = useState<StripPane>(() => ({
    view: readStoredStripView(storage),
    rows: DEFAULT_VIEW_ROWS,
  }))
  const deviceRows = strip.rows[strip.view]
  /** The height of the view that shows; the other view keeps its own. */
  const setDeviceRows = useCallback((rows: number) => {
    setStrip((current) =>
      current.rows[current.view] === rows
        ? current
        : { ...current, rows: { ...current.rows, [current.view]: rows } },
    )
  }, [])
  const setStripView = useCallback(
    (view: StripView) => {
      setStrip((current) => (current.view === view ? current : { ...current, view }))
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
  const [infoView, setInfoViewState] = useState(() => readStoredInfoView(storage))
  const setInfoView = useCallback(
    (shown: boolean) => {
      setInfoViewState(shown)
      storeInfoView(storage, shown)
    },
    [storage],
  )
  const [dragging, setDragging] = useState(false)

  const measure = useCallback(() => {
    const el = shellRef.current
    if (!el) return
    const nextCell = readCellPx(el)
    setCellPx(nextCell)
    setShellSize({ widthPx: el.clientWidth, heightPx: el.clientHeight })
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

  const layout = layoutWorkstation(
    { widthPx: shellSize.widthPx, heightPx: shellSize.heightPx, cellPx },
    {
      browserCols,
      deviceRows,
      agentCols: agentOpen && agentPane === 'docked' ? agentCols : 0,
      infoView,
      headerRows,
    },
  )

  const beginDrag = useCallback((event: PointerEvent<HTMLButtonElement>, pane: DragState['pane']) => {
    event.preventDefault()
    event.currentTarget.setPointerCapture(event.pointerId)
    dragRef.current = { pane, pointerId: event.pointerId }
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
      const next = snapCount(event.clientX - shell.getBoundingClientRect().left, cellPx)
      setBrowserCols((current) => (current === next ? current : next))
    },
    [cellPx],
  )

  const moveDeviceDrag = useCallback(
    (event: PointerEvent<HTMLButtonElement>) => {
      const drag = dragRef.current
      const shell = shellRef.current
      if (!drag || drag.pane !== 'devices' || drag.pointerId !== event.pointerId || !shell) return
      setDeviceRows(snapCount(shell.getBoundingClientRect().bottom - event.clientY, cellPx))
    },
    [cellPx, setDeviceRows],
  )

  // The agent pane's divider is its left edge: its width is measured from the shell's right.
  const moveAgentDrag = useCallback(
    (event: PointerEvent<HTMLButtonElement>) => {
      const drag = dragRef.current
      const shell = shellRef.current
      if (!drag || drag.pane !== 'agent' || drag.pointerId !== event.pointerId || !shell) return
      const next = snapCount(shell.getBoundingClientRect().right - event.clientX, cellPx)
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

  const setPanes = useCallback(
    (panes: { browserCols?: number; deviceRows?: number; agentCols?: number }) => {
      if (panes.browserCols !== undefined) setBrowserCols(Math.round(panes.browserCols))
      if (panes.deviceRows !== undefined) setDeviceRows(Math.round(panes.deviceRows))
      if (panes.agentCols !== undefined) setAgentCols(Math.round(panes.agentCols))
    },
    [setDeviceRows],
  )

  return {
    shellRef,
    barRef,
    layout,
    stripView: strip.view,
    setStripView,
    setPanes,
    agentPane,
    agentCols: layout.agentCols || agentCols,
    setAgentPane,
    agentFits: agentPaneFits(layout.colCount),
    infoView,
    setInfoView,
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
