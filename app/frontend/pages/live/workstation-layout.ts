import type { CSSProperties } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

/**
 * The shell's cell: one row of the design's 40 × 20 px module. Columns are
 * counted in the same cell, so a pane edge lands on every half column.
 */
export const WORKSTATION_CELL = 20

export const MIN_BROWSER_COLS = 6
export const MIN_TIMELINE_COLS = 12
export const MIN_AGENT_COLS = 12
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
  /** The width asked for the agent pane while it is docked and open; absent or 0 when it is not. */
  agentCols?: number
  /** Whether the info view shows in the bottom left corner; absent means it does not. */
  infoView?: boolean
  /** The rows the top bar's cells wrap onto at this width; absent means one. */
  headerRows?: number
}

export interface WorkstationLayout {
  headerRows: number
  browserCols: number
  timelineCol: number
  /** The field's width; the agent pane, when it is docked, starts right after it. */
  timelineCols: number
  /** 0 when the agent pane is not docked: it is closed, it floats, or the shell is too narrow for it. */
  agentCols: number
  contentStart: number
  contentRows: number
  deviceStart: number
  deviceRows: number
  /**
   * The info view's width: it sits under the browser, at the left of the
   * bottom bar, which starts right after it. 0 while it is hidden.
   */
  infoCols: number
  colCount: number
  rowCount: number
}

/** Fallback used before the shell is measured (SSR / first layout). */
export const FALLBACK_LAYOUT: WorkstationLayout = {
  headerRows: 1,
  browserCols: 12,
  timelineCol: 13,
  timelineCols: 36,
  agentCols: 0,
  contentStart: 2,
  contentRows: 22,
  deviceStart: 24,
  deviceRows: 7,
  infoCols: 0,
  colCount: 48,
  rowCount: 30,
}

/** The header is one row of the module. */
export const HEADER_ROWS = 1
/** The most rows the top bar takes from the field, however narrow the window. */
export const MAX_HEADER_ROWS = 4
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

export const DEFAULT_STRIP_VIEW: StripView = 'mix'
/** Seven one-row lines of a mixer strip around a fader six rows long. */
export const DEFAULT_MIX_ROWS = 13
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

/**
 * The info view is as wide as the browser above it, so the browser's edge
 * runs on down to the foot of the page, up to this: a browser dragged wide
 * does not take the bottom bar with it. 280px is a line of about fifty
 * characters.
 */
export const MAX_INFO_COLS = 14

export const INFO_VIEW_STORAGE_KEY = 'ambient-live.info-view'

/** The info view shows until it is hidden: `'off'` is the only value that hides it. */
export function readStoredInfoView(storage: StorageLike | null): boolean {
  try {
    return storage?.getItem(INFO_VIEW_STORAGE_KEY) !== 'off'
  } catch {
    return true
  }
}

export function storeInfoView(storage: StorageLike | null, shown: boolean): void {
  try {
    storage?.setItem(INFO_VIEW_STORAGE_KEY, shown ? 'on' : 'off')
  } catch {
    // Storage full or blocked: the choice holds for this visit only.
  }
}

/** 380px: a suggestion fits on one row of the agent pane. */
export const DEFAULT_AGENT_COLS = 19

/**
 * Where the agent sits while it is open: a pane at the right of the field,
 * or a window over the page that is moved by its title bar.
 */
export const AGENT_PANES = ['docked', 'floating'] as const
export type AgentPane = (typeof AGENT_PANES)[number]

export const DEFAULT_AGENT_PANE: AgentPane = 'docked'
export const AGENT_PANE_STORAGE_KEY = 'ambient-live.agent-pane'

export function isAgentPane(value: unknown): value is AgentPane {
  return AGENT_PANES.some((pane) => pane === value)
}

export function readStoredAgentPane(storage: StorageLike | null): AgentPane {
  try {
    const stored = storage?.getItem(AGENT_PANE_STORAGE_KEY)
    return isAgentPane(stored) ? stored : DEFAULT_AGENT_PANE
  } catch {
    return DEFAULT_AGENT_PANE
  }
}

export function storeAgentPane(storage: StorageLike | null, pane: AgentPane): void {
  try {
    storage?.setItem(AGENT_PANE_STORAGE_KEY, pane)
  } catch {
    // Storage full or blocked: the choice holds for this visit only.
  }
}

/** A shell this many cells wide has room for the agent pane beside the browser and the field. */
export function agentPaneFits(colCount: number): boolean {
  return colCount >= MIN_BROWSER_COLS + MIN_TIMELINE_COLS + MIN_AGENT_COLS
}

export function snapCount(px: number, cellPx: number): number {
  if (cellPx <= 0) return 1
  return Math.max(1, Math.round(px / cellPx))
}

function clamp(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, value))
}

/**
 * The fallback, with the agent pane in it when one is asked for: an agent
 * that is open and docked when the page loads is a pane from the first
 * render, not a window that turns into one.
 */
function fallbackLayout(intent: WorkstationPaneIntent): WorkstationLayout {
  const fallback = {
    ...FALLBACK_LAYOUT,
    infoCols: intent.infoView ? Math.min(FALLBACK_LAYOUT.browserCols, MAX_INFO_COLS) : 0,
  }
  if ((intent.agentCols ?? 0) <= 0) return fallback
  const agentCols = clamp(intent.agentCols ?? 0, MIN_AGENT_COLS, fallback.timelineCols - MIN_TIMELINE_COLS)
  return { ...fallback, agentCols, timelineCols: fallback.timelineCols - agentCols }
}

/**
 * Integer-cell placement for the shell: header, browser, field and bottom
 * bar, and the agent pane at the right of the field while it is docked.
 * Header + content + devices always consume every complete row in the viewport.
 */
export function layoutWorkstation(
  size: WorkstationSize,
  intent: WorkstationPaneIntent,
): WorkstationLayout {
  const cellPx = size.cellPx
  if (cellPx <= 0 || size.widthPx <= 0 || size.heightPx <= 0) return fallbackLayout(intent)

  const colCount = Math.max(MIN_BROWSER_COLS + MIN_TIMELINE_COLS, Math.floor(size.widthPx / cellPx))
  const rowCount = Math.floor(size.heightPx / cellPx)
  // The top bar is as many rows as its cells wrap onto, while the field keeps its least under it.
  const headerRows = clamp(
    Math.round(intent.headerRows ?? HEADER_ROWS),
    HEADER_ROWS,
    Math.max(HEADER_ROWS, Math.min(MAX_HEADER_ROWS, rowCount - MIN_TIMELINE_ROWS - MIN_DEVICE_ROWS)),
  )
  const minBodyRows = MIN_TIMELINE_ROWS + MIN_DEVICE_ROWS
  if (rowCount < headerRows + minBodyRows) return fallbackLayout(intent)

  // The agent pane docks only where the browser and the field keep their least beside it.
  const docked = (intent.agentCols ?? 0) > 0 && agentPaneFits(colCount)
  const maxBrowserCols = colCount - MIN_TIMELINE_COLS - (docked ? MIN_AGENT_COLS : 0)
  const browserCols = clamp(intent.browserCols, MIN_BROWSER_COLS, maxBrowserCols)
  const agentCols = docked
    ? clamp(intent.agentCols ?? 0, MIN_AGENT_COLS, colCount - MIN_TIMELINE_COLS - browserCols)
    : 0

  const maxDeviceRows = rowCount - headerRows - MIN_TIMELINE_ROWS
  const deviceRows = clamp(intent.deviceRows, MIN_DEVICE_ROWS, maxDeviceRows)

  const contentStart = headerRows + 1
  const contentRows = rowCount - headerRows - deviceRows
  const deviceStart = contentStart + contentRows

  return {
    headerRows,
    browserCols,
    timelineCol: browserCols + 1,
    timelineCols: colCount - browserCols - agentCols,
    agentCols,
    contentStart,
    contentRows,
    deviceStart,
    deviceRows,
    infoCols: intent.infoView ? Math.min(browserCols, MAX_INFO_COLS) : 0,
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
