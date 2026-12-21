import type { CSSProperties } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

/**
 * The shell's cell: one row of the design's 40 × 20 px module. Columns are
 * counted in the same cell, so a pane edge lands on every half column.
 */
export const WORKSTATION_CELL = 20

export const MIN_BROWSER_COLS = 6
/** As a pane beside the field the browser is no narrower than this: under it the words of its tabs lie over each other. */
export const MIN_BROWSER_PANE_COLS = 11
export const MIN_TIMELINE_COLS = 12
export const MIN_AGENT_COLS = 12
export const MIN_DEVICE_ROWS = 2
/** The least rows of the field's pane: two for its tools, one for the ruler, one for the markers, and three to paint on. */
export const MIN_TIMELINE_ROWS = 7
/**
 * On a small screen the field has more than its least over an open bar, and the bar gives way first: upright its
 * tools take up to six rows there and leave seven to paint on, on its side they take four.
 */
export const NARROW_FIELD_ROWS = 15
export const SHORT_FIELD_ROWS = 9
/** The bar gives way to that down to a view of this many rows, which hold a strip's name, its switches, its level and the way to its chain. */
export const LOW_VIEW_LEAST_ROWS = 3
/**
 * Under this many rows of view a fader of the mixer has no height to be moved in, and lies flat. Beside a chain a strip
 * has no name at its foot, and its fader stands a row longer.
 */
export const FLAT_UNDER_ROWS = 9
export const FLAT_UNDER_ROWS_BESIDE = 8
/** Under this many rows of view a strip's pan has no room for its figure, and stands in one line with mute and solo as a smaller dial. */
export const LOW_UNDER_ROWS = 11
/**
 * In focus mode the field's pane holds the bar on its foot as well (the hand
 * or the perform bar, up to two rows of two cells): the mixer brought up
 * under it leaves the pane this many rows.
 */
export const MIN_FOCUS_ROWS = 10

/**
 * A shell fewer cells across than this is narrow (a phone held upright, an
 * iPad sharing its screen): the browser is a drawer over the field, the info
 * view a strip above the bottom bar, the top bar one row with a menu, and
 * the bottom bar starts folded to its tabs.
 */
export const NARROW_COLS = 36
/**
 * A shell fewer rows down than this is short (a phone on its side): the top
 * bar is one row with a menu, and the bottom bar starts folded to its tabs.
 */
export const SHORT_ROWS = 28
/**
 * The bottom bar opens with a row of tabs over the view, 40 px as the other
 * bars are. The bar is those two rows taller than the view it was given, so
 * a view keeps its rows whatever stands over it.
 */
export const BAR_TABS_ROWS = 2
/** Folded away the bar is its tabs alone: they say what it holds, and a press on one opens it. */
export const FOLDED_BAR_ROWS = BAR_TABS_ROWS
/** The perform deck has a head of its own and no tabs over it: one row across a narrow shell, and one row folded. */
export const NARROW_DECK_ROWS = 1
export const FOLDED_DECK_ROWS = 1
/** The info view as a strip: its title row and three lines of text. */
export const INFO_STRIP_ROWS = 4
/** The browser as a drawer is at most this wide, */
export const MAX_DRAWER_COLS = 16
/** and leaves this much of the field showing beside it, as wide as a finger: a press there closes it. */
export const DRAWER_MARGIN_COLS = 2

export interface WorkstationSize {
  widthPx: number
  heightPx: number
  cellPx: number
}

export interface WorkstationPaneIntent {
  browserCols: number
  /** The rows asked for the bottom bar's view; its tabs' rows come on top of them. */
  deviceRows: number
  /** The perform deck stands in the bottom bar's place, with a head of its own and no tabs. Absent means it does not. */
  deck?: boolean
  /** The width asked for the agent pane while it is docked and open; absent or 0 when it is not. */
  agentCols?: number
  /** Whether the info view shows in the bottom left corner; absent means it does not. */
  infoView?: boolean
  /** Whether the browser shows: a pane beside the field, or a drawer over it in a narrow shell. Absent means it does. */
  browser?: boolean
  /** Whether the bottom bar is open; folded, it is its tabs. Absent means it is open. */
  barOpen?: boolean
  /** Focus mode: the field has the whole shell, and every bar and pane round it is put away. Absent means it is off. */
  focus?: boolean
  /**
   * In focus mode, the mixer is brought up (M): the bottom bar has its rows
   * under the field, `deviceRows` of them, until it is put away again.
   * Absent means it is away. Out of focus mode it says nothing.
   */
  focusMixer?: boolean
}

/** Where the browser is: a pane beside the field, a drawer over it, or put away. */
export type BrowserPlace = 'pane' | 'drawer' | 'hidden'

/** What kind of screen the shell has to fit. */
export interface WorkstationForm {
  /** Too few cells across for the browser beside the field. */
  narrow: boolean
  /** Too few rows down for the bottom bar under a field worth painting on. */
  short: boolean
}

export interface WorkstationLayout {
  headerRows: number
  /**
   * The status bar's row at the foot of the shell: the panes' switches, the
   * hint for the tool in hand and the readouts. 0 where the top bar is a menu
   * (a small screen), which holds them there.
   */
  statusRows: number
  /** The row the status bar is on; the row after the last one while there is none. */
  statusStart: number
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
   * The rows of the open bar that its tabs take: the view under them has
   * `deviceRows - barTabsRows`. 0 under the perform deck on a wide shell, and
   * while the bar is folded.
   */
  barTabsRows: number
  /**
   * The info view's width: it sits under the browser, at the left of the
   * bottom bar, which starts right after it. 0 while it is hidden.
   */
  infoCols: number
  /**
   * The info view's rows in its corner, counted up from the bar's foot. Under
   * a browser of its own width it has what a text needs and no more
   * (`INFO_CORNER_ROWS`), and the browser comes down beside the bar to meet
   * it; otherwise it is as tall as the bar. 0 while it is hidden.
   */
  infoCornerRows: number
  /** The browser pane's rows: the field's, and the rows of the bar that the info view under it leaves. */
  browserRows: number
  colCount: number
  rowCount: number
  narrow: boolean
  short: boolean
  /**
   * The top bar is one row whatever its cells need: the first of them show,
   * and the rest open under it as a menu, over the field.
   */
  menuBar: boolean
  /** As a drawer the browser takes no columns from the field: `browserCols` is the drawer's width. */
  browser: BrowserPlace
  /** The bottom bar is open; folded, `deviceRows` is its tabs' rows. */
  barOpen: boolean
  /**
   * The info view as a strip across a narrow shell, right above the bottom
   * bar: its rows, taken from the field. 0 while it is hidden or in its corner.
   */
  infoRows: number
  /**
   * Focus mode: the field is the whole shell. The top bar, the browser, the
   * bottom bar, the info view, the status bar and a docked agent have no
   * rows or columns, and stay as they were for when the mode is left. The
   * one thing that can be brought up beside the field is the mixer: the
   * bottom bar then has rows (`deviceRows`) and `barOpen` is true.
   */
  focus: boolean
}

/** Fallback used before the shell is measured (SSR / first layout). */
export const FALLBACK_LAYOUT: WorkstationLayout = {
  headerRows: 2,
  statusRows: 1,
  statusStart: 30,
  browserCols: 14,
  timelineCol: 15,
  timelineCols: 34,
  agentCols: 0,
  contentStart: 3,
  contentRows: 20,
  deviceStart: 23,
  deviceRows: 7,
  barTabsRows: 2,
  infoCols: 0,
  infoCornerRows: 0,
  browserRows: 20,
  colCount: 48,
  rowCount: 30,
  narrow: false,
  short: false,
  menuBar: false,
  browser: 'pane',
  barOpen: true,
  infoRows: 0,
  focus: false,
}

export const HEADER_ROWS = 2
export const MENU_BAR_ROWS = 1
export const STATUS_ROWS = 1

/** The rows the status bar takes on this kind of screen: none on a small one, where the top bar's menu holds its cells. */
export function statusRowsFor(form: WorkstationForm): number {
  return form.narrow || form.short ? 0 : STATUS_ROWS
}
/** Seven columns of the module: room for a sample's glyph, its name in the size of what is read, and its length. */
export const DEFAULT_BROWSER_COLS = 14
/**
 * Fifteen rows: the least a chain's effects stand upright in, as pedals on a board, each 300 px high as the kit
 * draws it (`upright-plates.ts`). It is the least a taller view gives way to in a low window, not what a chain
 * starts with: a chain is as tall as the mix (`DEFAULT_VIEW_ROWS`), and its plates grow to that.
 */
export const DEFAULT_DEVICE_ROWS = 15

/**
 * What the bottom bar shows: one channel drawn as a signal chain, every
 * channel side by side as an upright mixer strip, or the perform deck
 * (scenes, the sounds that are in, dials and cues).
 */
export const STRIP_VIEWS = ['chain', 'mix', 'perform'] as const
export type StripView = (typeof STRIP_VIEWS)[number]
/** The two views the device strip draws itself. Perform is a deck of its own in the same cells. */
export type BarView = Exclude<StripView, 'perform'>

export const DEFAULT_STRIP_VIEW: BarView = 'mix'
/** Eighteen rows of view under the tabs: the lines of a mixer strip around a long fader. */
export const DEFAULT_MIX_ROWS = 18
/** A head row, a row of labels, and eighteen for the blocks: four rows of scene pads four cells tall, six of sounds and cues (`perform-size.ts`). */
export const DEFAULT_PERFORM_ROWS = 20
/**
 * The bar's height in rows for each view, until its divider is dragged. A chain has the mix's: going from the mix
 * to a sound's chain or the Keys' and back, the bar stays as it is.
 */
export const DEFAULT_VIEW_ROWS: Readonly<Record<StripView, number>> = {
  chain: DEFAULT_MIX_ROWS,
  mix: DEFAULT_MIX_ROWS,
  perform: DEFAULT_PERFORM_ROWS,
}
/**
 * A view gives way in a low window. Until its divider is dragged the bar, its
 * tabs with it, has at most two fifths of the shell's rows: the view has its
 * eighteen from a window 1000 px high and sixteen at 900. The perform deck, which has
 * no tabs over it, has at most 44% (all twenty of its rows from 900 px,
 * eighteen at 800). Neither goes under the fifteen a chain's effects stand upright
 * in, so the field and the browser's lists keep the rest. A shell not
 * measured yet (no rows) gives the view its own.
 */
export const DEFAULT_BAR_SHARE = 0.4
export const DEFAULT_DECK_SHARE = 0.44
/** Whose height a view has: the chain and the mix share the bar's, the perform deck keeps its own. */
export type BarHeight = 'bar' | 'perform'
export function barHeightOf(view: StripView): BarHeight {
  return view === 'perform' ? 'perform' : 'bar'
}
export function defaultViewRows(view: StripView, rowCount: number): number {
  const own = DEFAULT_VIEW_ROWS[view]
  if (rowCount <= 0) return own
  const room =
    view === 'perform'
      ? Math.round(rowCount * DEFAULT_DECK_SHARE)
      : Math.round(rowCount * DEFAULT_BAR_SHARE) - BAR_TABS_ROWS
  return Math.min(own, Math.max(DEFAULT_DEVICE_ROWS, room))
}
/** A browser pane of fewer rows than this is low: what stands around its list gives way to the list (`al-browser--low`). */
export const LOW_BROWSER_ROWS = 25
/** A drawer is low sooner, since it is there to pick from and then to be put away: every phone's is, and a tablet's held upright is not. */
export const LOW_DRAWER_ROWS = 36
/**
 * A browser of fewer rows than this folds the head of its lists (`al-browser--folds`): the groups stand closer, the
 * kinds are one line that scrolls, and Make a new sound gives up its sentence and, under Factory, waits behind a
 * press. It is every pane but a very tall one: unfolded, the head leaves a pane of 53 rows about as many rows of
 * sounds as a window 1080 high has with it folded.
 */
export const FOLDED_HEAD_ROWS = 53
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
 * runs on down to the foot of the page and the browser keeps its rows beside
 * the bar. It goes along with a browser of this many columns in any shell,
 */
export const MAX_INFO_COLS = 18
/**
 * and with a wider one while the bottom bar beside it keeps this many. Past
 * both the browser ends where the field does, and the bar has the room.
 */
export const MIN_BAR_COLS = NARROW_COLS
/**
 * The info view in its corner: a row and a half of title and six rows of
 * text, which is what four texts of five take at the browser's width. It has
 * these rows whatever it says, and a longer text scrolls. The bar's rows over
 * them are the browser's, so its lists run on down beside the bar.
 */
export const INFO_CORNER_ROWS = 8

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

/**
 * A choice the person makes with a switch and finds again on the next visit:
 * `'on'` or `'off'`, and nothing until it is made, so each kind of screen
 * can start the way that suits it.
 */
export function readStoredSwitch(storage: StorageLike | null, key: string): boolean | null {
  try {
    const stored = storage?.getItem(key)
    return stored === 'on' ? true : stored === 'off' ? false : null
  } catch {
    return null
  }
}

export function storeSwitch(storage: StorageLike | null, key: string, on: boolean): void {
  try {
    storage?.setItem(key, on ? 'on' : 'off')
  } catch {
    // Storage full or blocked: the choice holds for this visit only.
  }
}

/** Whether the browser pane shows beside the field. On a small screen it is not kept: there the browser starts put away. */
export const BROWSER_STORAGE_KEY = 'ambient-live.browser'
/** Whether the bottom bar is open: on a screen with the room for it, and on a small one (narrow or short), where it starts folded and the field has the rows. */
export const BAR_STORAGE_KEY = 'ambient-live.bottom-bar'
export const SHORT_BAR_STORAGE_KEY = 'ambient-live.bottom-bar.short'
/** Whether Randomize, the first block of a painted sound's chain, is open; folded, it is a spine and the effects have its room. */
export const RANDOMIZE_STORAGE_KEY = 'ambient-live.randomize'
/** Whether the info view shows as a strip in a narrow shell, where it starts hidden. */
export const NARROW_INFO_STORAGE_KEY = 'ambient-live.info-view.narrow'
/**
 * Whether focus mode is on. Until it is switched by hand it is on where the
 * screen is touched (a phone, an iPad) and off where it is pointed at.
 */
export const FOCUS_STORAGE_KEY = 'ambient-live.focus'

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
  if (intent.focus) {
    return focusLayout(FALLBACK_LAYOUT.colCount, FALLBACK_LAYOUT.rowCount, { narrow: false, short: false }, mixerRows(intent))
  }
  // The fallback's bar is lower than the corner's most, so the info view in it is as tall as the bar.
  const fallback: WorkstationLayout = {
    ...FALLBACK_LAYOUT,
    infoCols: intent.infoView ? Math.min(FALLBACK_LAYOUT.browserCols, MAX_INFO_COLS) : 0,
    infoCornerRows: intent.infoView ? Math.min(FALLBACK_LAYOUT.deviceRows, INFO_CORNER_ROWS) : 0,
  }
  // A browser that is put away gives the field its columns from the first render too.
  if (intent.browser === false) {
    fallback.browser = 'hidden'
    fallback.timelineCol = 1
    fallback.timelineCols = fallback.colCount
  }
  if ((intent.agentCols ?? 0) <= 0) return fallback
  const agentCols = clamp(intent.agentCols ?? 0, MIN_AGENT_COLS, fallback.timelineCols - MIN_TIMELINE_COLS)
  return { ...fallback, agentCols, timelineCols: fallback.timelineCols - agentCols }
}

/** The rows that stand over the bar's view while it is open: its tabs, or, for the perform deck, the row its head takes across a narrow shell. */
export function rowsOverView(deck: boolean, narrow: boolean): number {
  if (!deck) return BAR_TABS_ROWS
  return narrow ? NARROW_DECK_ROWS : 0
}

/** The rows asked for the mixer in focus mode: none while it is away. */
function mixerRows(intent: WorkstationPaneIntent): number {
  return intent.focusMixer ? intent.deviceRows : 0
}

/**
 * The shell in focus mode: the field from the first cell to the last, and
 * nothing else with a row or a column. What kind of screen it is stays known,
 * so what the field itself shows can still fit a phone.
 *
 * `barRows` is the mixer brought up under the field (M): the bottom bar from
 * the shell's left edge to its right, as tall as asked where the field and
 * the bar on its foot keep their least over it, and not there at all where
 * they would not.
 */
function focusLayout(colCount: number, rowCount: number, form: WorkstationForm, barRows = 0): WorkstationLayout {
  const maxDeviceRows = rowCount - MIN_FOCUS_ROWS
  const barOpen = barRows > 0 && maxDeviceRows >= MIN_DEVICE_ROWS + BAR_TABS_ROWS
  const barTabsRows = barOpen ? BAR_TABS_ROWS : 0
  const deviceRows = barOpen ? clamp(barRows + barTabsRows, MIN_DEVICE_ROWS + BAR_TABS_ROWS, maxDeviceRows) : 0
  const contentRows = rowCount - deviceRows
  return {
    headerRows: 0,
    statusRows: 0,
    statusStart: rowCount + 1,
    browserCols: MIN_BROWSER_COLS,
    timelineCol: 1,
    timelineCols: colCount,
    agentCols: 0,
    contentStart: 1,
    contentRows,
    deviceStart: contentRows + 1,
    deviceRows,
    barTabsRows,
    infoCols: 0,
    infoCornerRows: 0,
    browserRows: contentRows,
    colCount,
    rowCount,
    narrow: form.narrow,
    short: form.short,
    menuBar: form.narrow || form.short,
    browser: 'hidden',
    barOpen,
    infoRows: 0,
    focus: true,
  }
}

/** The shell's size in whole cells. A drawer needs no room beside the field, so the field's least is the least. */
function countCells(size: WorkstationSize): { colCount: number; rowCount: number } {
  return {
    colCount: Math.max(MIN_TIMELINE_COLS, Math.floor(size.widthPx / size.cellPx)),
    rowCount: Math.floor(size.heightPx / size.cellPx),
  }
}

/** What kind of screen a shell of this size is. Before it is measured: neither narrow nor short. */
export function workstationForm(size: WorkstationSize): WorkstationForm {
  if (size.cellPx <= 0 || size.widthPx <= 0 || size.heightPx <= 0) return { narrow: false, short: false }
  const { colCount, rowCount } = countCells(size)
  return { narrow: colCount < NARROW_COLS, short: rowCount < SHORT_ROWS }
}

/**
 * Integer-cell placement for the shell: header, browser, field and bottom
 * bar, and the agent pane at the right of the field while it is docked.
 * Header + content + devices + status bar always consume every complete row in the viewport.
 *
 * A narrow or a short shell (a phone, an iPad sharing its screen) keeps the
 * field in the middle and gives it the room: the top bar is one cell high with a
 * menu, the browser is a drawer over the field, the info view a strip, and
 * the bottom bar folds to its tabs.
 *
 * In focus mode the field is the whole shell, on any screen, bar the mixer
 * while it is brought up under it.
 */
export function layoutWorkstation(
  size: WorkstationSize,
  intent: WorkstationPaneIntent,
): WorkstationLayout {
  const cellPx = size.cellPx
  if (cellPx <= 0 || size.widthPx <= 0 || size.heightPx <= 0) return fallbackLayout(intent)

  const { colCount, rowCount } = countCells(size)
  const { narrow, short } = workstationForm(size)
  // The field alone fits any shell with a row to it.
  if (intent.focus) {
    return rowCount >= 1 ? focusLayout(colCount, rowCount, { narrow, short }, mixerRows(intent)) : fallbackLayout(intent)
  }
  const menuBar = narrow || short
  // What has no room in a wide shell's bar is behind More (`pro/bar-row.tsx`): it is one row of its own whatever it holds.
  const headerRows = menuBar ? MENU_BAR_ROWS : HEADER_ROWS
  const statusRows = statusRowsFor({ narrow, short })
  const deck = intent.deck ?? false
  const foldedRows = deck ? FOLDED_DECK_ROWS : FOLDED_BAR_ROWS
  if (rowCount < headerRows + MIN_TIMELINE_ROWS + foldedRows + statusRows) return fallbackLayout(intent)

  const shown = intent.browser ?? true
  const browser: BrowserPlace = !shown ? 'hidden' : narrow ? 'drawer' : 'pane'
  const pane = browser === 'pane'

  // The agent pane docks only where the browser and the field keep their least beside it.
  const docked = (intent.agentCols ?? 0) > 0 && agentPaneFits(colCount)
  const maxBrowserCols = narrow
    ? Math.max(MIN_BROWSER_COLS, Math.min(MAX_DRAWER_COLS, colCount - DRAWER_MARGIN_COLS))
    : colCount - MIN_TIMELINE_COLS - (docked ? MIN_AGENT_COLS : 0)
  const browserCols = clamp(intent.browserCols, narrow ? MIN_BROWSER_COLS : MIN_BROWSER_PANE_COLS, maxBrowserCols)
  const paneCols = pane ? browserCols : 0
  const agentCols = docked
    ? clamp(intent.agentCols ?? 0, MIN_AGENT_COLS, colCount - MIN_TIMELINE_COLS - paneCols)
    : 0

  // In a narrow shell the info view is a strip above the bottom bar, where there are rows for it.
  const stripFits = rowCount - headerRows - statusRows - foldedRows - MIN_TIMELINE_ROWS >= INFO_STRIP_ROWS
  const infoRows = intent.infoView && narrow && stripFits ? INFO_STRIP_ROWS : 0

  // The bar is open only where the field keeps its least over it, and on a small screen it leaves the field more.
  const spareRows = rowCount - headerRows - statusRows - infoRows
  const overView = rowsOverView(deck, narrow)
  const barOpen = (intent.barOpen ?? true) && spareRows - MIN_TIMELINE_ROWS >= MIN_DEVICE_ROWS + overView
  const fieldRows = fieldRowsOver({ narrow, short }, deck, spareRows - overView)
  const maxDeviceRows = Math.max(MIN_DEVICE_ROWS + overView, spareRows - fieldRows)
  const barTabsRows = barOpen ? overView : 0
  const deviceRows = barOpen
    ? clamp(intent.deviceRows + overView, MIN_DEVICE_ROWS + overView, maxDeviceRows)
    : foldedRows

  const contentStart = headerRows + 1
  const contentRows = rowCount - headerRows - statusRows - infoRows - deviceRows
  const deviceStart = contentStart + contentRows + infoRows

  // The corner needs the bar's rows: beside a folded bar there is no room to say anything.
  const most = Math.max(MAX_INFO_COLS, colCount - MIN_BAR_COLS)
  const infoCols = intent.infoView && !narrow && barOpen ? Math.min(pane ? browserCols : DEFAULT_BROWSER_COLS, most) : 0
  // Under a browser of its own width the info view is as tall as a text needs, and the browser has the rest of the bar's rows.
  const meets = infoCols > 0 && pane && infoCols === browserCols
  const infoCornerRows = infoCols === 0 ? 0 : meets ? Math.min(deviceRows, INFO_CORNER_ROWS) : deviceRows
  const browserRows = contentRows + (meets ? deviceRows - infoCornerRows : 0)

  return {
    headerRows,
    statusRows,
    statusStart: deviceStart + deviceRows,
    browserCols,
    timelineCol: paneCols + 1,
    timelineCols: colCount - paneCols - agentCols,
    agentCols,
    contentStart,
    contentRows,
    deviceStart,
    deviceRows,
    barTabsRows,
    infoCols,
    infoCornerRows,
    browserRows,
    colCount,
    rowCount,
    narrow,
    short,
    menuBar,
    browser,
    barOpen,
    infoRows,
    focus: false,
  }
}

export function browserIsLow({ browser, browserRows }: Pick<WorkstationLayout, 'browser' | 'browserRows'>): boolean {
  return browser !== 'hidden' && browserRows < (browser === 'drawer' ? LOW_DRAWER_ROWS : LOW_BROWSER_ROWS)
}

/**
 * The rows the field keeps over the open bar, of the `roomRows` it shares with the bar's view. The perform deck is
 * what is played while it stands there, so over it the field has its least on every screen.
 */
function fieldRowsOver({ narrow, short }: WorkstationForm, deck: boolean, roomRows: number): number {
  if (deck || (!narrow && !short)) return MIN_TIMELINE_ROWS
  return Math.max(MIN_TIMELINE_ROWS, Math.min(narrow ? NARROW_FIELD_ROWS : SHORT_FIELD_ROWS, roomRows - LOW_VIEW_LEAST_ROWS))
}

/**
 * Whether the bottom bar itself is under the narrow width: in a narrow shell,
 * and in one a little wider where the info view stands beside the bar. The
 * perform deck's blocks no longer fit side by side there.
 */
export function barIsNarrow(layout: Pick<WorkstationLayout, 'colCount' | 'infoCols'>): boolean {
  return layout.colCount - layout.infoCols < NARROW_COLS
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
