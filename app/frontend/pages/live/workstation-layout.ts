import type { CSSProperties } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

/**
 * The shell's cell: one row of the design's 40 × 20 px module. Columns are
 * counted in the same cell, so a pane edge lands on every half column.
 */
export const WORKSTATION_CELL = 20

export const MIN_BROWSER_COLS = 6
export const MIN_TIMELINE_COLS = 12
export const MIN_DEVICE_ROWS = 2
export const MIN_TIMELINE_ROWS = 6

export interface WorkstationSize {
  widthPx: number
  heightPx: number
  cellPx: number
}

export interface WorkstationPaneIntent {
  browserCols: number
  deviceRows: number
}

export interface WorkstationLayout {
  headerRows: number
  browserCols: number
  timelineCol: number
  contentStart: number
  contentRows: number
  deviceStart: number
  deviceRows: number
  colCount: number
  rowCount: number
}

/** Fallback used before the shell is measured (SSR / first layout). */
export const FALLBACK_LAYOUT: WorkstationLayout = {
  headerRows: 1,
  browserCols: 12,
  timelineCol: 13,
  contentStart: 2,
  contentRows: 22,
  deviceStart: 24,
  deviceRows: 7,
  colCount: 48,
  rowCount: 30,
}

/** The header is one row of the module. */
export const HEADER_ROWS = 1
/** Six columns of the module: room for a sample's swatch, icon, name and length. */
export const DEFAULT_BROWSER_COLS = 12
/** A one-row title bar over six rows of controls: two rows of knobs, three cells each. */
export const DEFAULT_DEVICE_ROWS = 7

/**
 * What the bottom bar shows: one channel drawn as a signal chain, or every
 * channel side by side as an upright mixer strip.
 */
export const STRIP_VIEWS = ['chain', 'mix'] as const
export type StripView = (typeof STRIP_VIEWS)[number]

export const DEFAULT_STRIP_VIEW: StripView = 'chain'
/** Six one-row lines of a mixer strip around a fader six rows long. */
export const DEFAULT_MIX_ROWS = 12
/** The bar's height in rows for each view, until its divider is dragged. */
export const DEFAULT_VIEW_ROWS: Readonly<Record<StripView, number>> = {
  chain: DEFAULT_DEVICE_ROWS,
  mix: DEFAULT_MIX_ROWS,
}
export const STRIP_VIEW_STORAGE_KEY = 'ambient-live.strip-view'

export function isStripView(value: unknown): value is StripView {
  return STRIP_VIEWS.some((view) => view === value)
}

export function readStoredStripView(storage: StorageLike | null): StripView {
  try {
    const stored = storage?.getItem(STRIP_VIEW_STORAGE_KEY)
    return isStripView(stored) ? stored : DEFAULT_STRIP_VIEW
  } catch {
    return DEFAULT_STRIP_VIEW
  }
}

export function storeStripView(storage: StorageLike | null, view: StripView): void {
  try {
    storage?.setItem(STRIP_VIEW_STORAGE_KEY, view)
  } catch {
    // Storage full or blocked: the view holds for this visit only.
  }
}

export function snapCount(px: number, cellPx: number): number {
  if (cellPx <= 0) return 1
  return Math.max(1, Math.round(px / cellPx))
}

function clamp(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, value))
}

/**
 * Integer-cell placement for the three-region shell.
 * Header + content + devices always consume every complete row in the viewport.
 */
export function layoutWorkstation(
  size: WorkstationSize,
  intent: WorkstationPaneIntent,
): WorkstationLayout {
  const cellPx = size.cellPx
  if (cellPx <= 0 || size.widthPx <= 0 || size.heightPx <= 0) return FALLBACK_LAYOUT

  const colCount = Math.max(MIN_BROWSER_COLS + MIN_TIMELINE_COLS, Math.floor(size.widthPx / cellPx))
  const rowCount = Math.floor(size.heightPx / cellPx)
  const headerRows = HEADER_ROWS
  const minBodyRows = MIN_TIMELINE_ROWS + MIN_DEVICE_ROWS
  if (rowCount < headerRows + minBodyRows) return FALLBACK_LAYOUT

  const maxBrowserCols = colCount - MIN_TIMELINE_COLS
  const browserCols = clamp(intent.browserCols, MIN_BROWSER_COLS, maxBrowserCols)

  const maxDeviceRows = rowCount - headerRows - MIN_TIMELINE_ROWS
  const deviceRows = clamp(intent.deviceRows, MIN_DEVICE_ROWS, maxDeviceRows)

  const contentStart = headerRows + 1
  const contentRows = rowCount - headerRows - deviceRows
  const deviceStart = contentStart + contentRows

  return {
    headerRows,
    browserCols,
    timelineCol: browserCols + 1,
    contentStart,
    contentRows,
    deviceStart,
    deviceRows,
    colCount,
    rowCount,
  }
}

export function paneVars(placement: {
  col?: number
  span?: number
  row: number
  rows: number
}): CSSProperties {
  const vars: CSSProperties & Record<string, number> = {
    '--sg-row': placement.row,
    '--sg-row-span': placement.rows,
  }
  if (placement.col != null) vars['--sg-col'] = placement.col
  if (placement.span != null) vars['--sg-span'] = placement.span
  return vars
}
