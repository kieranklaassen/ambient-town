import {
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type KeyboardEvent as ReactKeyboardEvent,
  type MouseEvent as ReactMouseEvent,
  type ReactNode,
  type RefObject,
} from 'react'
import { createPortal } from 'react-dom'

import { Tick, infoProps, infoText, type DeviceSkin, type InfoProps } from '@kieranklaassen/live-mix/react'

import { keysLine } from './info-keys'

// What the pickers of the bottom bar share: the panel that opens upward from
// a cell of the bar, its search row, the chips under it with the tick that
// sorts at their end, the column of kinds beside the list, a row's coloured
// square and its star, the name at the head of the pane beside the list, and
// at its foot the one action with the key that keeps the panel open. The
// effect, the chain and the instrument picker fill it with their own rows.

/** Where a panel sits in the window, in pixels. */
export interface PickerPlace {
  left: number
  top: number
  width: number
  height: number
}

interface PickerPlaceInput {
  /** The cell the panel hangs off. */
  anchor: { left: number; right: number }
  /** The top edge of the bar the cell is in: the panel's foot rests on it. */
  barTop: number
  size: { width: number; height: number }
  viewport: { width: number; height: number }
  /** Which edge of the cell the panel lines up with. */
  align: 'start' | 'end'
  /** The foot of a cell the panel hangs under, for one in a bar at the top of the window; `barTop` is not read then. */
  under?: number
}

/** How large a picker with a column of kinds, a list and a pane beside it is: the effects', the chains' and the instruments' are one size. */
export const PICKER_SIZE = { width: 680, height: 488 } as const

/** How long a panel waits for a cell that left the page before it closes. */
const CELL_GONE_MS = 300

/** A window narrower than this is a phone's: a panel fills its width, and the panel's own columns give way under the same width. */
export const PICKER_PHONE_WIDTH = 480

/** What is left of the page between a panel and the window's edge, in px: its round corners stand clear of it. */
export const PICKER_EDGE = 8

/** Between a cell and the panel that hangs under it, in px. */
const UNDER_GAP = 4

/**
 * The panel's place above the bar: lined up with its cell and kept whole
 * inside the window. Where the bar leaves less room above it than the panel
 * is tall, the panel starts at the window's top and covers part of the bar.
 */
export function pickerPlace({ anchor, barTop, size, viewport, align, under }: PickerPlaceInput): PickerPlace {
  // On a phone every panel is as wide as the window, the narrow ones too: none hangs off its cell with a strip of the page beside it.
  const phone = viewport.width < PICKER_PHONE_WIDTH
  const edge = phone ? 0 : PICKER_EDGE
  const width = phone ? viewport.width : Math.min(size.width, viewport.width - 2 * edge)
  const height = Math.min(size.height, viewport.height - 2 * edge)
  const wanted = align === 'end' ? anchor.right - width : anchor.left
  return {
    left: Math.round(Math.max(edge, Math.min(wanted, viewport.width - edge - width))),
    top: Math.round(Math.max(edge, Math.min(under === undefined ? barTop - height : under + UNDER_GAP, viewport.height - edge - height))),
    width,
    height,
  }
}

/** The row after `delta` steps from `at` among `count` rows, stopping at both ends; -1 while there are none. */
export function cursorStep(at: number, delta: number, count: number): number {
  if (count <= 0) return -1
  if (at < 0) return delta > 0 ? 0 : count - 1
  return Math.max(0, Math.min(count - 1, at + delta))
}

/**
 * What Tab stops on inside a panel, in the order it goes: the controls that
 * can be pressed and are not put away.
 */
export function tabStops(panel: HTMLElement): HTMLElement[] {
  return [
    ...panel.querySelectorAll<HTMLElement>(
      // One selector, not a list of them: jsdom gives a list's finds kind by kind, and the stops are wanted in the order of the page.
      ':is(button:not(:disabled), input:not(:disabled), select:not(:disabled), textarea:not(:disabled), a[href], [tabindex])',
    ),
  ].filter(
    (control) =>
      control.tabIndex >= 0 &&
      control.closest('[hidden], [inert]') === null &&
      // jsdom lays nothing out and has no checkVisibility: there every control counts.
      (control.checkVisibility?.() ?? true),
  )
}

/** Hands the focus back to what had it as a panel opened, or to the panel's cell where that is gone or cannot take it. */
function focusBack(cameFrom: HTMLElement | null, anchor: HTMLElement | null) {
  if (cameFrom?.isConnected) cameFrom.focus()
  if (!cameFrom || document.activeElement !== cameFrom) focusCell(anchor)
}

/**
 * Puts the focus on a cell, also on one among a plate's tools. A plate draws
 * its tools only while it is pointed at, holds the focus or has a panel open,
 * and a panel that closed on a pick leaves it none of the three: what is not
 * drawn takes no focus, so the plate shows them for this (the kit's own mark).
 */
export function focusCell(cell: HTMLElement | null | undefined) {
  if (!cell) return
  const plate = cell.closest('.lm-plate')
  plate?.setAttribute('data-lm-refocus', '')
  cell.focus()
  plate?.removeAttribute('data-lm-refocus')
}

/** Scrolls a row of a list into sight, as little as that takes. */
function rowIntoView(id: string | null | undefined) {
  // jsdom has no layout and no scrollIntoView.
  if (id) document.getElementById(id)?.scrollIntoView?.({ block: 'nearest' })
}

/**
 * How many rows Page Up and Page Down move the cursor: what its list shows at
 * once, less the one a pinned group head lies over, and one row at least in a
 * list too short for two. Ten where that cannot be measured: no cursor yet,
 * or nothing laid out. A list under many heads shows fewer rows than its
 * height holds, a head standing where a row would: where the rows are laid
 * out the page ends at the last row that is in sight together with the
 * cursor's, so none is passed unseen.
 */
function pageRows(search: HTMLElement | null, down: boolean): number {
  const row = document.getElementById(search?.getAttribute('aria-activedescendant') ?? '')
  const list = row?.closest<HTMLElement>('[role="listbox"]')
  const fit = row && list && row.offsetHeight > 0 ? Math.floor(list.clientHeight / row.offsetHeight) : 0
  if (!row || !list || fit <= 0) return 10
  const page = Math.max(fit - 1, 1)
  const rows = [...list.querySelectorAll<HTMLElement>('[role="option"]')]
  const at = rows.indexOf(row)
  const from = row.getBoundingClientRect()
  if (at < 0 || from.height <= 0) return page
  // From the cursor's row to another, both whole, is as many rows as the list holds, or less: heads on
  // the way are in that height too. A pixel is let by for heights that are not whole.
  const room = fit * from.height + 1
  let step = 0
  for (let next = at + (down ? 1 : -1); next >= 0 && next < rows.length && step < page; next += down ? 1 : -1) {
    const there = rows[next].getBoundingClientRect()
    if ((down ? there.bottom - from.top : from.bottom - there.top) > room) break
    step += 1
  }
  return Math.max(step, 1)
}

/** A tooltip as a paragraph of the info view: with its full stop. */
const sentence = (text: string) => (/[.!?…]$/.test(text) ? text : `${text}.`)

interface PickerPanelProps {
  open: boolean
  /** The cell that opened it: the panel hangs off it, and focus goes back to it. */
  anchorRef: RefObject<HTMLElement | null>
  /** Cells side by side that open one list or another in the panel: it stands by them all, so that it stays where it is from the one to the other. */
  besideRef?: RefObject<HTMLElement | null>
  onClose: () => void
  /** The dialog's name. */
  label: string
  id: string
  width: number
  height: number
  align?: 'start' | 'end'
  /** What it stands on: the bar its cell is in, or the cell itself, for a cell of a pane as high as the window. `under` hangs it below its cell, for one in the top bar. */
  over?: 'bar' | 'cell' | 'under'
  /** The search field: focused on open, and where typing anywhere in the panel lands. */
  searchRef: RefObject<HTMLInputElement | null>
  /** A character typed with the focus elsewhere in the panel: it goes on the end of the query. */
  onType: (char: string) => void
  /** Up and down, by one row; Page Up and Page Down, by as many as a page of the list holds. */
  onMove: (delta: number) => void
  /** Return; with shift held the panel is meant to stay open. */
  onEnter: (keepOpen: boolean) => void
  /** Left and right, for a picker with two columns; true when the key was used. */
  onSide?: (side: 'left' | 'right') => boolean
  testId: string
  /** The panel's entry in the info view, for its empty space and plain text; left out, it says how a picker is worked. */
  info?: InfoProps
  children: ReactNode
}

/**
 * The panel: a dialog rendered into the themed shell (the bar clips what
 * hangs out of it), fixed above the bar. Escape and a press outside close
 * it; the arrows, the page keys and return are the picker's, wherever in the
 * panel the focus is (a chip or a star keeps its own return, a play cell does not),
 * and a letter typed anywhere goes to the search field. Tab stays in the
 * panel while it is open: past its last control it goes to its first, and
 * back from the first to the last, so the keys never go to the page under it.
 * So does the focus: left on nothing, it goes to the search field.
 */
export function PickerPanel({
  open,
  anchorRef,
  besideRef,
  onClose,
  label,
  id,
  width,
  height,
  align = 'start',
  over = 'bar',
  searchRef,
  onType,
  onMove,
  onEnter,
  onSide,
  testId,
  info,
  children,
}: PickerPanelProps) {
  const panelRef = useRef<HTMLDivElement>(null)
  const [place, setPlace] = useState<(PickerPlace & { host: HTMLElement }) | null>(null)
  const closeRef = useRef(onClose)
  closeRef.current = onClose
  // A swap aimed at another effect puts another cell under an open panel: the
  // place is taken again when the cell is another one, not only when the panel opens.
  const aimedAt = anchorRef.current

  useLayoutEffect(() => {
    if (!open) {
      setPlace(null)
      return
    }
    // Whether the cell has stood in the page since the panel opened on it.
    let stood = false
    // The wait to see whether a cell that left the page comes back.
    let gone: number | null = null
    const wide = () => (document.documentElement.clientWidth || width) >= PICKER_PHONE_WIDTH
    const measure = () => {
      // Read here, not above: a cell drawn in the same pass as the panel is in the ref by now.
      const anchor = anchorRef.current
      if (!anchor) return
      const drawn = anchor.getClientRects().length > 0
      // A cell that stood in the page and no longer does (the bar folded, or its plate taken away, by
      // another author while the panel is open) leaves the panel nothing to hang off: it closes, as it
      // does when the bar turns to the Mix. Placed by a cell that is not there it would go to the
      // window's edge, so it stays where it is for the moment a window made wide again takes to lay
      // its bar out. On a phone the bar folds by itself and the panel fills the window: it stays.
      if (stood && !drawn && wide()) {
        gone ??= window.setTimeout(() => {
          gone = null
          const cell = anchorRef.current
          if (cell && cell.getClientRects().length === 0 && wide()) closeRef.current()
          else measure()
        }, CELL_GONE_MS)
        return
      }
      if (drawn && gone !== null) {
        window.clearTimeout(gone)
        gone = null
      }
      stood ||= drawn
      // Outside the shell (a test renders the strip alone) the page itself hosts the panel.
      const host = anchor.closest<HTMLElement>('[data-lm-theme]') ?? document.body
      const bar = (over === 'bar' ? anchor.closest<HTMLElement>('.workstation-region') : null) ?? anchor
      const cell = (besideRef?.current ?? anchor).getBoundingClientRect()
      const next = pickerPlace({
        anchor: { left: cell.left, right: cell.right },
        barTop: bar.getBoundingClientRect().top,
        size: { width, height },
        viewport: {
          width: document.documentElement.clientWidth || width,
          height: document.documentElement.clientHeight || height,
        },
        align,
        under: over === 'under' ? cell.bottom : undefined,
      })
      // Measured more often than it moves: the panel is drawn again only when its place is another.
      setPlace((was) =>
        was?.host === host && was.left === next.left && was.top === next.top && was.width === next.width && was.height === next.height
          ? was
          : { host, ...next },
      )
    }
    measure()
    // The chain scrolls sideways under the panel: it follows its cell.
    window.addEventListener('resize', measure)
    window.addEventListener('scroll', measure, true)
    // A window that changes size has its panes laid out again a moment later, and the bar moves then without
    // changing size itself: the panes beside it do, so the place is taken again when any of them does.
    const region = anchorRef.current?.closest('.workstation-region')
    const panes = typeof ResizeObserver === 'undefined' || !region ? null : new ResizeObserver(measure)
    for (const pane of region?.parentElement?.children ?? []) panes?.observe(pane)
    // The cell itself is watched too: folded away with its bar it has no size, and nothing else says so.
    if (anchorRef.current) panes?.observe(anchorRef.current)
    // Another author's move, or an undo, puts the cell's plate at another place in the chain with no
    // scroll and no change of size: the plates are put in the page in another order, and that is seen.
    const order = typeof MutationObserver === 'undefined' || !region ? null : new MutationObserver(measure)
    if (region) order?.observe(region, { childList: true, subtree: true })
    return () => {
      window.removeEventListener('resize', measure)
      window.removeEventListener('scroll', measure, true)
      panes?.disconnect()
      order?.disconnect()
      if (gone !== null) window.clearTimeout(gone)
    }
  }, [open, anchorRef, besideRef, aimedAt, width, height, align, over])

  const shown = place !== null

  // What had the focus as the panel opened. A key can open it from elsewhere (a list of the browser, a knob
  // of a plate), and the keys go back there when it closes.
  const cameFromRef = useRef<HTMLElement | null>(null)

  // Focus goes to the search field when the panel opens, and back to where it was when it closes.
  useEffect(() => {
    if (!shown) return
    const anchor = anchorRef.current
    const panel = panelRef.current
    const active = document.activeElement as HTMLElement | null
    // Pressed, or with the focus on it, the cell is where the keys were: they go to the cell the panel hangs off then.
    const cameFrom = active === document.body || active === anchor ? null : active
    cameFromRef.current = cameFrom
    searchRef.current?.focus()
    // The list opens on the row of what is loaded, which can be far down it. The rows are in the page only now.
    rowIntoView(searchRef.current?.getAttribute('aria-activedescendant'))
    return () => {
      // The field left with the panel; a press elsewhere keeps the focus it took.
      const active = document.activeElement
      if (!active || active === document.body || panel?.contains(active)) focusBack(cameFrom, anchor)
    }
  }, [shown, anchorRef, searchRef])

  // The keys are the panel's for as long as it is open: focus left on nothing goes to the search field.
  const keepFocus = () => {
    const active = document.activeElement
    if (panelRef.current && (!active || active === document.body)) searchRef.current?.focus()
  }

  // A row taken out with the focus on it (by its cross, or by its star under Starred) leaves the focus on
  // nothing, and no blur tells of it: it is looked for each time the panel is drawn.
  useEffect(() => {
    if (open && shown) keepFocus()
  })

  useEffect(() => {
    if (!open) return
    const onPointerDown = (event: PointerEvent) => {
      const target = event.target as Node | null
      if (panelRef.current?.contains(target) || anchorRef.current?.contains(target)) return
      onClose()
    }
    document.addEventListener('pointerdown', onPointerDown, true)
    return () => document.removeEventListener('pointerdown', onPointerDown, true)
  }, [open, onClose, anchorRef])

  function handleKeyDown(event: ReactKeyboardEvent<HTMLDivElement>) {
    // The page's own keys (space, delete, the note keys) are not for a panel that is open.
    event.stopPropagation()
    // Nor is a key the panel's while an input method puts a word together in the search: Return takes the word, Escape calls it off.
    if (event.nativeEvent.isComposing) return
    const target = event.target as HTMLElement
    const button = target.closest('button') !== null
    // A play cell is a button whose Return is the picker's: Space plays and stops, Return loads what is heard.
    const onButton = button && target.closest('[data-row-play]') === null
    // With a modifier an arrow or a page key is the search field's: Shift selects what was typed, Alt and Mod go by the word or to the end.
    const held = event.shiftKey || event.altKey || event.ctrlKey || event.metaKey
    switch (event.key) {
      case 'Escape':
        event.preventDefault()
        onClose()
        focusBack(cameFromRef.current, anchorRef.current)
        return
      case 'ArrowDown':
      case 'ArrowUp':
        if (held) return
        event.preventDefault()
        onMove(event.key === 'ArrowDown' ? 1 : -1)
        return
      case 'PageDown':
      case 'PageUp': {
        if (held) return
        event.preventDefault()
        const down = event.key === 'PageDown'
        const page = pageRows(searchRef.current, down)
        onMove(down ? page : -page)
        return
      }
      case 'ArrowLeft':
      case 'ArrowRight':
        if (held) return
        if (onSide?.(event.key === 'ArrowLeft' ? 'left' : 'right')) event.preventDefault()
        return
      case 'Enter':
        // A key held down is one Return, on a row and on a chip or a star alike, and none while it is still
        // down from the press that opened the list: held on the cell, it picked the first row, the cell under
        // it opened the list again, and the next one picked again. With Shift a row is added once.
        if (event.repeat) {
          event.preventDefault()
          return
        }
        // On a chip or a star, return presses that.
        if (onButton) return
        event.preventDefault()
        onEnter(event.shiftKey)
        return
      case 'Tab': {
        const stops = panelRef.current ? tabStops(panelRef.current) : []
        const at = stops.indexOf(target)
        // Between two controls of the panel Tab goes on as it does.
        if (stops.length === 0 || (at >= 0 && at !== (event.shiftKey ? 0 : stops.length - 1))) return
        event.preventDefault()
        // From what is no stop (a row pressed, a list that scrolls and took the key itself) it goes on to the
        // control after that, with Shift to the one before; past either end it comes round to the other.
        const found = stops.findIndex((stop) => target.compareDocumentPosition(stop) & Node.DOCUMENT_POSITION_FOLLOWING)
        const after = found >= 0 ? found : stops.length
        const next = event.shiftKey ? (at >= 0 ? at : after) - 1 : after
        stops[(next + stops.length) % stops.length].focus()
        return
      }
    }
    // A letter typed with the focus on a chip still lands in the search field:
    // the chip took the press, so the letter is held back here and handed to
    // the query along with the focus. Space is every button's own, a play cell's too.
    const typed = event.key.length === 1 && !event.metaKey && !event.ctrlKey && !event.altKey
    if (typed && target !== searchRef.current && !(button && event.key === ' ')) {
      event.preventDefault()
      searchRef.current?.focus()
      onType(event.key)
    }
  }

  // A row or a star clicked with the mouse hands the focus back, so the next key is the picker's.
  function handleClick(event: ReactMouseEvent<HTMLDivElement>) {
    if (event.detail > 0 && document.activeElement !== searchRef.current) searchRef.current?.focus()
  }

  if (!place) return null
  return createPortal(
    <div
      ref={panelRef}
      id={id}
      role="dialog"
      aria-label={label}
      // A container: on a phone the panel is as wide as the screen, and its columns give way by its own width.
      className="al-pick @container"
      style={{ left: place.left, top: place.top, width: place.width, height: place.height }}
      onKeyDown={handleKeyDown}
      onKeyUp={(event) => event.stopPropagation()}
      onClick={handleClick}
      // A press on what cannot take the focus, and whose click never comes here, leaves it on nothing too:
      // looked at once the press is over, when a panel closed by a press outside is gone.
      onBlur={(event) => {
        if (event.relatedTarget === null) requestAnimationFrame(keepFocus)
      }}
      data-testid={testId}
      {...(info ??
        infoProps(
          label,
          'A list to search and pick from, open above the bottom bar. A letter typed anywhere in it goes to the search, Up and Down move the cursor, Page Up and Page Down a page of rows at a time, and Return does what the cell at its foot says. Tab goes round its controls, and Escape or a press outside closes it.',
        ))}
    >
      {children}
    </div>,
    place.host,
  )
}

// Glyphs -----------------------------------------------------------------------

function Glyph({ size = 10, weight = 1.1, children }: { size?: number; weight?: number; children: ReactNode }) {
  return (
    <svg
      viewBox="0 0 10 10"
      width={size}
      height={size}
      aria-hidden="true"
      fill="none"
      stroke="currentColor"
      strokeWidth={weight}
      strokeLinecap="round"
      strokeLinejoin="round"
      className="block shrink-0"
    >
      {children}
    </svg>
  )
}

// The page's small arrow: two arms, each 3 px across and 3 down, 1.2 px thick
// with round ends. `.lm-dropdown` in `pro/look/base.css` draws the same one
// for a list.
const chevron = (d: string) => () => (
  <Glyph size={8} weight={1.5}>
    <path d={d} />
  </Glyph>
)

export const ChevronDown = chevron('M1.25 3.1L5 6.9L8.75 3.1')
export const ChevronUp = chevron('M1.25 6.9L5 3.1L8.75 6.9')
export const ChevronLeft = chevron('M6.9 1.25L3.1 5L6.9 8.75')
export const ChevronRight = chevron('M3.1 1.25L6.9 5L3.1 8.75')

export const PlusGlyph = () => (
  <Glyph size={8} weight={1.3}>
    <path d="M5 1.5V8.5M1.5 5H8.5" />
  </Glyph>
)

const ReturnGlyph = () => (
  <Glyph>
    <path d="M8.5 1.5V5.5H2M4 3.5L2 5.5L4 7.5" />
  </Glyph>
)

// Rows of the panel ----------------------------------------------------------------

/** A key's name in a small box, as a hint beside what it does. */
export function Keycap({ children, info }: { children: string; info?: InfoProps }) {
  return <kbd className="al-keycap" {...info}>{children}</kbd>
}

interface PickerSearchProps {
  inputRef: RefObject<HTMLInputElement | null>
  value: string
  onChange: (value: string) => void
  placeholder: string
  /** What the field searches, for a reader that cannot see the placeholder. */
  label: string
  /** The field's tooltip: what can be typed and what the keys do. */
  hint: string
  /** How many rows are shown, and out of how many when that is fewer. */
  shown: number
  total: number
  /** The lists the field drives, and the row of them the cursor is on. */
  controls: string
  activeId?: string
  testId: string
  /** The field's entry in the info view; left out, it is made of `hint`. */
  info?: InfoProps
  /** The count's entry in the info view; left out, it says what the numbers count. */
  countInfo?: InfoProps
}

/** The panel's first row: the search field, how many rows it leaves, and the key that closes the panel. */
export function PickerSearch({
  inputRef,
  value,
  onChange,
  placeholder,
  label,
  hint,
  shown,
  total,
  controls,
  activeId,
  testId,
  info,
  countInfo,
}: PickerSearchProps) {
  const fieldInfo =
    info ?? infoProps('Search', `Finds rows by what is typed and draws the letters it found heavier. ${sentence(hint)}`)
  return (
    <div className="al-pick__search" data-typed={value ? '' : undefined}>
      <span
        aria-hidden="true"
        className="al-pick__glass"
        {...fieldInfo}
      >
        <Glyph>
          <circle cx="4.2" cy="4.2" r="2.9" />
          <path d="M6.4 6.4L9 9" />
        </Glyph>
      </span>
      <input
        ref={inputRef}
        type="text"
        role="combobox"
        aria-expanded="true"
        aria-autocomplete="list"
        aria-controls={controls}
        aria-activedescendant={activeId}
        aria-label={label}
        title={hint}
        autoComplete="off"
        spellCheck={false}
        value={value}
        onChange={(event) => onChange(event.target.value)}
        placeholder={placeholder}
        className="al-field al-pick__field"
        data-testid={testId}
        {...fieldInfo}
      />
      <span className="al-pick__after">
        <span
          className="al-pick__count"
          title={shown === total ? `${total} in all` : `${shown} shown of ${total}`}
          data-testid={`${testId}-count`}
          {...(countInfo ??
            infoProps(
              'Count',
              shown === total
                ? `How many rows the panel has to pick from: ${total} in all. With a search typed or a chip lit it counts what they leave, out of this number.`
                : `How many rows the search and the chips leave: ${shown} of the ${total} there are in all.`,
            ))}
        >
          {shown === total ? total : `${shown} of ${total}`}
        </span>
        <Keycap
          info={infoProps(
            'Escape',
            infoText(
              'Closes the panel and puts the focus back where it was: on the cell that opened it, or on what had the keys when a key opened it. A press outside the panel closes it too.',
              keysLine('Escape'),
            ),
          )}
        >
          esc
        </Keycap>
      </span>
    </div>
  )
}

interface ChipProps {
  label: string
  /** Left out, the chip shows no number. */
  count?: number
  on: boolean
  /** Nothing to narrow to: dimmed and not clickable. */
  disabled?: boolean
  /** It stands for nothing narrowed (All): on, it is lifted and not filled. */
  neutral?: boolean
  /** The row in hand is one of its rows, while no chip of its row is on: it is marked, and is not on. */
  here?: boolean
  onClick: () => void
  title: string
  testId: string
  className?: string
  /** The chip's entry in the info view; left out, it is made of `title` and of whether the chip is on. */
  info?: InfoProps
}

/** A chip of a chip row: a pressed button, with how many rows it stands for. */
export function Chip({ label, count, on, disabled = false, neutral = false, here = false, onClick, title, testId, className = '', info }: ChipProps) {
  return (
    <button
      type="button"
      aria-pressed={on}
      disabled={disabled}
      onClick={onClick}
      title={title}
      className={`al-pick-chip ${on ? 'al-pick-chip--on' : ''} ${className}`}
      data-neutral={neutral ? '' : undefined}
      data-here={here ? '' : undefined}
      data-testid={testId}
      {...(info ??
        infoProps(
          label,
          infoText(
            sentence(title),
            disabled
              ? 'Nothing is behind it now, so it cannot be pressed.'
              : `It is ${on ? 'on' : 'off'} now.${count !== undefined ? ' The number counts the rows it stands for.' : ''}`,
          ),
        ))}
    >
      {label}
      {count !== undefined && <span className="al-pick-chip__count">{count}</span>}
    </button>
  )
}

/**
 * One row of chips; `end` is set against the right edge. `upright` stands them
 * under each other at the side of the list, each name with its number at the
 * far end, where the names are many and are read down; a panel as narrow as a
 * phone lays them in a row again.
 */
export function ChipRow({
  children,
  end,
  label,
  upright = false,
  info,
}: {
  children: ReactNode
  end?: ReactNode
  label: string
  upright?: boolean
  /** The row's entry in the info view, for the space its chips leave; left out, it says what chips are. */
  info?: InfoProps
}) {
  const rowInfo =
    info ??
    infoProps(
      label,
      'Chips that choose what the panel lists. A lit chip is on, and a number on a chip counts the rows it stands for.',
    )
  if (upright) {
    return (
      <div role="group" aria-label={label} className="al-pick__rail" {...rowInfo}>
        {children}
      </div>
    )
  }
  return (
    <div role="group" aria-label={label} className="al-pick__chips" {...rowInfo}>
      {children}
      {end && <span className="al-pick__chips-end">{end}</span>}
    </div>
  )
}

interface SortTickProps {
  label: string
  on: boolean
  onClick: () => void
  title: string
  testId: string
  info: InfoProps
}

/**
 * The switch of a chip row: a tick with its word, at the row's end. It sets
 * how the list is laid out and hides nothing, so it has another form than the
 * chips, which choose what is listed, and stands away from them.
 */
export function SortTick({ label, on, onClick, title, testId, info }: SortTickProps) {
  return (
    <Tick on={on} onChange={onClick} title={title} className="al-pick-tick" data-testid={testId} {...info}>
      {label}
    </Tick>
  )
}

interface KindRailProps {
  /** The column's name: Kind of effect, Family of instruments. */
  label: string
  /** What one of its chips stands for and what the list has rows of, for their words: kind and effects, family and instruments. */
  one: string
  many: string
  /** The kinds in the order the list has them, so the one is found where the other is. `short` is a name that fits the column. */
  kinds: readonly { id: string; label: string; short?: string; testId: string }[]
  /** How many rows of each the search and the chips above leave. */
  counts: ReadonlyMap<string, number>
  /** The one the list is narrowed to. */
  on: string | null
  /** The kind of the row in hand. */
  here?: string
  onChange: (id: string | null) => void
}

/** The column beside a list: a chip for each kind it has rows of, each with how many, one of which narrows the list to itself. */
export function KindRail({ label, one, many, kinds, counts, on, here, onChange }: KindRailProps) {
  return (
    <ChipRow
      label={label}
      upright
      info={infoProps(
        label,
        `A chip for each ${one} of ${many}. One that is on narrows the list to its ${one}, and a second press lists every ${one} again. The numbers count what the search and the chips above leave of each.`,
      )}
    >
      {kinds.map(({ id, label: name, short, testId }) => {
        const count = counts.get(id) ?? 0
        const lit = on === id
        return (
          <Chip
            key={id}
            label={short ?? name}
            count={count}
            on={lit}
            disabled={count === 0 && !lit}
            here={on === null && here === id}
            onClick={() => onChange(lit ? null : id)}
            title={lit ? `Only ${name} is listed. Click to list every ${one}.` : `Only ${name}`}
            testId={testId}
            info={infoProps(
              name,
              lit
                ? `Only ${name} is listed now. A second press lists every ${one} again. The number counts the ${many} of this ${one} the search and the chips above leave.`
                : count === 0
                  ? `The search and the chips that are on leave none of the ${many} of this ${one}, so there is nothing to narrow the list to.`
                  : `Narrows the list to ${name} alone. The number counts the ${many} of this ${one} the search and the chips above leave.`,
            )}
          />
        )
      })}
    </ChipRow>
  )
}

/** The coloured square at the head of a row: the colour of the plate the device has in the chain. One without a look of its own has a plain ground. */
export function PlateSquare({ skin, testId }: { skin?: DeviceSkin; testId: string }) {
  return (
    <i
      aria-hidden="true"
      className="al-pick__plate"
      style={skin ? { background: skin.plate } : undefined}
      data-testid={testId}
    />
  )
}

/** The head of the pane beside a list: the name of what the cursor is on, on the colour of its plate and in the plate's ink, and its star. */
export function PlateTitle({
  name,
  skin,
  testId,
  info,
  star,
}: {
  name: string
  /** Left out, the name stands on no plate. */
  skin?: DeviceSkin
  testId: string
  info: InfoProps
  star: ReactNode
}) {
  return (
    <div className="al-pick__title">
      <span
        className={`min-w-0 truncate ${skin ? 'al-pick__on-plate' : ''}`}
        style={skin ? { background: skin.plate, color: skin.ink } : undefined}
        data-testid={testId}
        {...info}
      >
        {name}
      </span>
      {star}
    </div>
  )
}

/** The line under the action: the key that does the same and leaves the panel open. */
export function StaysOpen({ children, info }: { children: ReactNode; info: InfoProps }) {
  return (
    <p className="al-pick__hint" {...info}>
      <Keycap>shift return</Keycap>
      {children}
    </p>
  )
}

/**
 * A group's head in a list of results: its name, and how many rows are under
 * it where nothing beside the list says so. It stays at the top of the list while its rows scroll under it, and
 * says so (`data-pinned-head`): a list that holds one brings a row into view
 * the head's height short of its top (`.al-pick__list` in the stylesheet), so
 * a row the cursor lands on going up shows below the head, not under it.
 */
export function PickGroup({
  label,
  count,
  testId,
  info,
}: {
  label: string
  count?: number
  testId?: string
  /** The head's entry in the info view; left out, it says what a head and its number are. */
  info?: InfoProps
}) {
  return (
    <div
      role="presentation"
      className="al-pick__head"
      data-pinned-head=""
      data-testid={testId}
      {...(info ??
        infoProps(
          label,
          `Heads a group of rows in the list.${count === undefined ? '' : ' The number at its right counts the rows under it.'}`,
        ))}
    >
      <span className="min-w-0 truncate">{label}</span>
      {count !== undefined && <span className="al-pick__tally">{count}</span>}
    </div>
  )
}

interface StarCellProps {
  on: boolean
  onToggle: () => void
  /** What is starred, for the cell's name and tooltip. */
  name: string
  testId: string
  className?: string
  /** The star's entry in the info view; left out, it says what the star does to `name` now. */
  info?: InfoProps
}

/** The star at a row's end: it keeps the row under Starred, and does not pick it. */
export function StarCell({ on, onToggle, name, testId, className = '', info }: StarCellProps) {
  return (
    <button
      type="button"
      // The arrows walk the rows; the stars stay out of the tab order.
      tabIndex={-1}
      aria-pressed={on}
      aria-label={`Star ${name}`}
      title={on ? `${name} is starred: it shows under Starred. Click to take the star off.` : `Star ${name}, to find it under Starred`}
      onClick={(event) => {
        event.stopPropagation()
        onToggle()
      }}
      onDoubleClick={(event) => event.stopPropagation()}
      className={`al-pick-star ${on ? 'al-pick-star--on' : ''} ${className}`}
      data-testid={testId}
      {...(info ??
        infoProps(
          on ? 'Starred' : 'Star',
          infoText(
            on
              ? `${name} is starred: it is listed under the Starred chip. A press takes the star off.`
              : `Stars ${name}, to find it again under the Starred chip.`,
            'The star marks it and changes nothing in the piece. Stars are remembered in this browser.',
          ),
        ))}
    >
      <svg viewBox="0 0 10 10" width="12" height="12" aria-hidden="true" fill={on ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth="0.9" strokeLinejoin="round">
        <path d="M5 1L6.2 3.8L9.2 4L6.9 6L7.6 9L5 7.4L2.4 9L3.1 6L0.8 4L3.8 3.8Z" />
      </svg>
    </button>
  )
}

interface ActionCellProps {
  children: ReactNode
  onClick: () => void
  disabled?: boolean
  title: string
  testId: string
  className?: string
  /** The cell's entry in the info view; left out, it is made of `title`, with the key that does the same. */
  info?: InfoProps
}

/** The picker's one action: what return does, spelled out. */
export function ActionCell({ children, onClick, disabled = false, title, testId, className = '', info }: ActionCellProps) {
  return (
    <button
      type="button"
      disabled={disabled}
      onClick={onClick}
      title={title}
      className={`al-pick__action ${className}`}
      data-testid={testId}
      {...(info ??
        infoProps(
          'Action',
          infoText(
            sentence(title),
            disabled
              ? 'Held for now: there is nothing for it to do.'
              : `${keysLine('Enter')} With Shift held the panel stays open.`,
          ),
        ))}
    >
      <span className="min-w-0 truncate">{children}</span>
      <ReturnGlyph />
    </button>
  )
}

/**
 * Brings the cursor's row into view when the arrows move it past the edge of
 * its list. As the list opens its rows are not in the page yet: the panel
 * brings the row into view then.
 */
export function useRowInView(activeId: string | undefined, open: boolean) {
  useEffect(() => {
    if (open) rowIntoView(activeId)
  }, [activeId, open])
}
