import { useCallback, useLayoutEffect, useRef, useState, type PointerEvent, type RefObject } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import {
  DEFAULT_BROWSER_COLS,
  DEFAULT_VIEW_ROWS,
  WORKSTATION_CELL,
  layoutWorkstation,
  readStoredStripView,
  snapCount,
  storeStripView,
  type StripView,
  type WorkstationLayout,
} from './workstation-layout'

interface DragState {
  axis: 'x' | 'y'
  pointerId: number
}

export interface WorkstationPanes {
  shellRef: RefObject<HTMLElement | null>
  layout: WorkstationLayout
  /** What the bottom bar shows. Each view keeps its own height. */
  stripView: StripView
  /** Shows the other view, at the height that view was last given. */
  setStripView: (view: StripView) => void
  /**
   * Sets a pane's size in cells, as a drag of its divider does; the layout
   * keeps it within what fits. `deviceRows` is the height of the view that shows.
   */
  setPanes: (panes: { browserCols?: number; deviceRows?: number }) => void
  dragging: boolean
  startBrowserDrag: (event: PointerEvent<HTMLButtonElement>) => void
  moveBrowserDrag: (event: PointerEvent<HTMLButtonElement>) => void
  startDeviceDrag: (event: PointerEvent<HTMLButtonElement>) => void
  moveDeviceDrag: (event: PointerEvent<HTMLButtonElement>) => void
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

/** `storage` is where the picked view is kept between visits; null keeps it for this one. */
export function useWorkstationPanes(storage: StorageLike | null = null): WorkstationPanes {
  const shellRef = useRef<HTMLElement | null>(null)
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

  const layout = layoutWorkstation(
    { widthPx: shellSize.widthPx, heightPx: shellSize.heightPx, cellPx },
    { browserCols, deviceRows },
  )

  const beginDrag = useCallback((event: PointerEvent<HTMLButtonElement>, axis: 'x' | 'y') => {
    event.preventDefault()
    event.currentTarget.setPointerCapture(event.pointerId)
    dragRef.current = { axis, pointerId: event.pointerId }
    setDragging(true)
  }, [])

  const startBrowserDrag = useCallback(
    (event: PointerEvent<HTMLButtonElement>) => beginDrag(event, 'x'),
    [beginDrag],
  )

  const startDeviceDrag = useCallback(
    (event: PointerEvent<HTMLButtonElement>) => beginDrag(event, 'y'),
    [beginDrag],
  )

  const moveBrowserDrag = useCallback(
    (event: PointerEvent<HTMLButtonElement>) => {
      const drag = dragRef.current
      const shell = shellRef.current
      if (!drag || drag.axis !== 'x' || drag.pointerId !== event.pointerId || !shell) return
      const next = snapCount(event.clientX - shell.getBoundingClientRect().left, cellPx)
      setBrowserCols((current) => (current === next ? current : next))
    },
    [cellPx],
  )

  const moveDeviceDrag = useCallback(
    (event: PointerEvent<HTMLButtonElement>) => {
      const drag = dragRef.current
      const shell = shellRef.current
      if (!drag || drag.axis !== 'y' || drag.pointerId !== event.pointerId || !shell) return
      setDeviceRows(snapCount(shell.getBoundingClientRect().bottom - event.clientY, cellPx))
    },
    [cellPx, setDeviceRows],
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
    (panes: { browserCols?: number; deviceRows?: number }) => {
      if (panes.browserCols !== undefined) setBrowserCols(Math.round(panes.browserCols))
      if (panes.deviceRows !== undefined) setDeviceRows(Math.round(panes.deviceRows))
    },
    [setDeviceRows],
  )

  return {
    shellRef,
    layout,
    stripView: strip.view,
    setStripView,
    setPanes,
    dragging,
    startBrowserDrag,
    moveBrowserDrag,
    startDeviceDrag,
    moveDeviceDrag,
    endDrag,
  }
}
