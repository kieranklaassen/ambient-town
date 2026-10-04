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

import { infoProps, infoText, type InfoProps } from '@kieranklaassen/live-mix/react'

import { keysLine } from './info-keys'
import { matchRanges } from './pick-search'

// What the bottom bar's two pickers share: the panel that opens upward from
// a cell of the bar, its search row, the chips under it, the star that leads
// a row, a name with the letters a search found drawn in the accent, and the
// one action at the foot. The effect picker and the instrument and preset
// picker fill it with their own rows.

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
}

/** A window narrower than this is a phone's: a panel fills its width, and the panel's own columns give way under the same width. */
export const PICKER_PHONE_WIDTH = 480

/**
 * The panel's place above the bar: lined up with its cell and kept whole
 * inside the window. Where the bar leaves less room above it than the panel
 * is tall, the panel starts at the window's top and covers part of the bar.
 */
export function pickerPlace({ anchor, barTop, size, viewport, align }: PickerPlaceInput): PickerPlace {
  // On a phone every panel is as wide as the window, the narrow ones too: none hangs off its cell with a strip of the page beside it.
  const width = viewport.width < PICKER_PHONE_WIDTH ? viewport.width : Math.min(size.width, viewport.width)
  const height = Math.min(size.height, viewport.height)
  const wanted = align === 'end' ? anchor.right - width : anchor.left
  return {
    left: Math.round(Math.max(0, Math.min(wanted, viewport.width - width))),
    top: Math.round(Math.max(0, Math.min(barTop - height, viewport.height - height))),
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
      'button:not(:disabled), input:not(:disabled), select:not(:disabled), textarea:not(:disabled), a[href], [tabindex]',
    ),
  ].filter(
    (control) =>
      control.tabIndex >= 0 &&
      control.closest('[hidden], [inert]') === null &&
      // jsdom lays nothing out and has no checkVisibility: there every control counts.
      (control.checkVisibility?.() ?? true),
  )
}

/** A tooltip as a paragraph of the info view: with its full stop. */
const sentence = (text: string) => (/[.!?…]$/.test(text) ? text : `${text}.`)

interface PickerPanelProps {
  open: boolean
  /** The cell that opened it: the panel hangs off it, and focus goes back to it. */
  anchorRef: RefObject<HTMLElement | null>
  onClose: () => void
  /** The dialog's name. */
  label: string
  id: string
  width: number
  height: number
  align?: 'start' | 'end'
  /** The search field: focused on open, and where typing anywhere in the panel lands. */
  searchRef: RefObject<HTMLInputElement | null>
  /** A character typed with the focus elsewhere in the panel: it goes on the end of the query. */
  onType: (char: string) => void
  /** Up and down. */
  onMove: (delta: 1 | -1) => void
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
 * it; the arrows and return are the picker's, wherever in the panel the
 * focus is (a chip or a star keeps its own return, a play cell does not),
 * and a letter typed anywhere goes to the search field. Tab stays in the
 * panel while it is open: past its last control it goes to its first, and
 * back from the first to the last, so the keys never go to the page under it.
 */
export function PickerPanel({
  open,
  anchorRef,
  onClose,
  label,
  id,
  width,
  height,
  align = 'start',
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
  // A swap aimed at another effect puts another cell under an open panel: the
  // place is taken again when the cell is another one, not only when the panel opens.
  const aimedAt = anchorRef.current

  useLayoutEffect(() => {
    if (!open) {
      setPlace(null)
      return
    }
    const measure = () => {
      // Read here, not above: a cell drawn in the same pass as the panel is in the ref by now.
      const anchor = anchorRef.current
      if (!anchor) return
      // Outside the shell (a test renders the strip alone) the page itself hosts the panel.
      const host = anchor.closest<HTMLElement>('[data-lm-theme]') ?? document.body
      const bar = anchor.closest<HTMLElement>('.workstation-region') ?? anchor
      const cell = anchor.getBoundingClientRect()
      setPlace({
        host,
        ...pickerPlace({
          anchor: { left: cell.left, right: cell.right },
          barTop: bar.getBoundingClientRect().top,
          size: { width, height },
          viewport: {
            width: document.documentElement.clientWidth || width,
            height: document.documentElement.clientHeight || height,
          },
          align,
        }),
      })
    }
    measure()
    // The chain scrolls sideways under the panel: it follows its cell.
    window.addEventListener('resize', measure)
    window.addEventListener('scroll', measure, true)
    return () => {
      window.removeEventListener('resize', measure)
      window.removeEventListener('scroll', measure, true)
    }
  }, [open, anchorRef, aimedAt, width, height, align])

  const shown = place !== null

  // Focus goes to the search field when the panel opens and back to the cell when it closes.
  useEffect(() => {
    if (!shown) return
    const anchor = anchorRef.current
    const panel = panelRef.current
    searchRef.current?.focus()
    return () => {
      // The field left with the panel; a press elsewhere keeps the focus it took.
      const active = document.activeElement
      if (!active || active === document.body || panel?.contains(active)) anchor?.focus()
    }
  }, [shown, anchorRef, searchRef])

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
    switch (event.key) {
      case 'Escape':
        event.preventDefault()
        onClose()
        anchorRef.current?.focus()
        return
      case 'ArrowDown':
      case 'ArrowUp':
        event.preventDefault()
        onMove(event.key === 'ArrowDown' ? 1 : -1)
        return
      case 'ArrowLeft':
      case 'ArrowRight':
        if (onSide?.(event.key === 'ArrowLeft' ? 'left' : 'right')) event.preventDefault()
        return
      case 'Enter':
        // On a chip or a star, return presses that.
        if (onButton) return
        event.preventDefault()
        onEnter(event.shiftKey)
        return
      case 'Tab': {
        const stops = panelRef.current ? tabStops(panelRef.current) : []
        const first = stops[0]
        const last = stops[stops.length - 1]
        const edge = event.shiftKey ? first : last
        // Anywhere else in the panel Tab goes on as it does; from what is no stop (a row pressed) it starts over.
        if (!first || !last || (target !== edge && stops.includes(target))) return
        event.preventDefault()
        const next = event.shiftKey ? last : first
        next.focus()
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
      data-testid={testId}
      {...(info ??
        infoProps(
          label,
          'A list to search and pick from, open above the bottom bar. A letter typed anywhere in it goes to the search, Up and Down move the cursor and Return does what the cell at its foot says. Tab goes round its controls, and Escape or a press outside closes it.',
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

export const ChevronDown = () => (
  <Glyph size={8} weight={1.3}>
    <path d="M2.5 3.5L5 6.5L7.5 3.5" />
  </Glyph>
)

export const ChevronLeft = () => (
  <Glyph size={8} weight={1.3}>
    <path d="M6.5 2L3.5 5L6.5 8" />
  </Glyph>
)

export const ChevronRight = () => (
  <Glyph size={8} weight={1.3}>
    <path d="M3.5 2L6.5 5L3.5 8" />
  </Glyph>
)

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
    info ?? infoProps('Search', `Finds rows by what is typed and draws the letters it found in the accent colour. ${sentence(hint)}`)
  return (
    <div className="flex h-5 shrink-0 items-stretch border-b border-al-border bg-al-sunken">
      <span
        aria-hidden="true"
        className={`flex w-5 shrink-0 items-center justify-center ${value ? 'text-al-accent' : 'text-al-muted'}`}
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
        className="al-field al-pick__field min-w-0 flex-1 pl-0"
        data-testid={testId}
        {...fieldInfo}
      />
      <span className="flex shrink-0 items-center gap-1.5 px-1.5">
        <span
          className="font-mono text-[10px] text-al-muted"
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
              'Closes the panel and puts the focus back on the cell that opened it. A press outside the panel closes it too.',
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
  onClick: () => void
  title: string
  testId: string
  className?: string
  /** The chip's entry in the info view; left out, it is made of `title` and of whether the chip is on. */
  info?: InfoProps
}

/** A chip of a chip row: a pressed button, with how many rows it stands for. */
export function Chip({ label, count, on, disabled = false, onClick, title, testId, className = '', info }: ChipProps) {
  return (
    <button
      type="button"
      aria-pressed={on}
      disabled={disabled}
      onClick={onClick}
      title={title}
      className={`al-pick-chip ${on ? 'al-pick-chip--on' : ''} ${className}`}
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

/** One row of chips; `end` is set against the right edge. `wrap` lets a row too full break into a second. */
export function ChipRow({
  children,
  end,
  label,
  wrap = false,
  info,
}: {
  children: ReactNode
  end?: ReactNode
  label: string
  wrap?: boolean
  /** The row's entry in the info view, for the space its chips leave; left out, it says what chips are. */
  info?: InfoProps
}) {
  const rowInfo =
    info ??
    infoProps(
      label,
      'Chips that choose what the panel lists. A lit chip is on, and a number on a chip counts the rows it stands for.',
    )
  if (wrap) {
    return (
      <div role="group" aria-label={label} className="al-pick-chips--kinds" {...rowInfo}>
        {children}
      </div>
    )
  }
  return (
    <div role="group" aria-label={label} className="flex h-5 shrink-0 overflow-hidden border-b border-al-border" {...rowInfo}>
      {children}
      {end && <span className="ml-auto flex border-l border-al-border">{end}</span>}
    </div>
  )
}

/** A group's head in a list of results: its name and how many rows are under it. */
export function PickGroup({
  label,
  count,
  testId,
  info,
}: {
  label: string
  count: number
  testId?: string
  /** The head's entry in the info view; left out, it says what a head and its number are. */
  info?: InfoProps
}) {
  return (
    <div
      role="presentation"
      className="sticky top-0 z-10 flex h-5 shrink-0 items-center justify-between gap-1.5 border-b border-al-border bg-al-panel px-1.5 text-[10px] uppercase tracking-wide text-al-muted"
      data-testid={testId}
      {...(info ??
        infoProps(label, 'Heads a group of rows in the list. The number at its right counts the rows under it.'))}
    >
      <span className="min-w-0 truncate">{label}</span>
      <span className="shrink-0 font-mono text-[9px] text-al-dim">{count}</span>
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

/** The star of a row: it keeps the row under Starred, and does not pick it. */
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
      <svg viewBox="0 0 10 10" width="9" height="9" aria-hidden="true" fill={on ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth="0.9" strokeLinejoin="round">
        <path d="M5 1L6.2 3.8L9.2 4L6.9 6L7.6 9L5 7.4L2.4 9L3.1 6L0.8 4L3.8 3.8Z" />
      </svg>
    </button>
  )
}

/** A name with the letters the search found in the accent colour. */
export function Highlight({ text, query }: { text: string; query: string }) {
  const ranges = matchRanges(text, query)
  if (ranges.length === 0) return <>{text}</>
  const parts: ReactNode[] = []
  let at = 0
  for (const [start, end] of ranges) {
    if (start > at) parts.push(text.slice(at, start))
    parts.push(
      <mark key={start} className="al-match">
        {text.slice(start, end)}
      </mark>,
    )
    at = end
  }
  if (at < text.length) parts.push(text.slice(at))
  return <>{parts}</>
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

/** Brings the cursor's row into view when the arrows move it past the edge of its list. */
export function useRowInView(activeId: string | undefined, open: boolean) {
  useEffect(() => {
    if (!open || !activeId) return
    // jsdom has no layout and no scrollIntoView.
    document.getElementById(activeId)?.scrollIntoView?.({ block: 'nearest' })
  }, [activeId, open])
}
