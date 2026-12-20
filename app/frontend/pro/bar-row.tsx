// A bar that keeps to one row. What does not fit goes behind More, the last
// cell of the row, in an order of its own: a cell is written with a rank
// (`data-rank="1"` goes first), and one with none never goes. Opened, the
// same cells stand in a row that hangs under the bar, over what is below it.
// Each control is drawn once, so its test id, its key and its mapping are
// where they were.
//
// Which ranks are away is written on the row (`data-away="1 2"`) and drawn by
// `look/base.css`. It is worked out from what the row needs and has, and is
// no state of React's: a window drawn narrower renders nothing again.

import { infoProps } from '@kieranklaassen/live-mix/react'
import { useCallback, useEffect, useLayoutEffect, useRef, useState, type RefObject } from 'react'

/** The highest rank there is: `look/base.css` has a rule for each. */
export const MOST_RANKS = 14

/** A cell of the row whose own panel or menu is open. */
const OPENED = '[aria-haspopup][aria-expanded="true"]:not([data-more])'

/** What the row needs to be told of itself: how wide it is, how wide what stands in it is, and what is away. */
export interface FoldableRow {
  /** The ranks that cells of the row have, the first to go first. */
  ranks(): readonly number[]
  has(): number
  /** What the row needs with those ranks away. */
  needs(away: readonly number[]): number
}

/** The ranks to put away: as few as leave room for the rest. */
export function ranksAway(row: FoldableRow): readonly number[] {
  const ranks = row.ranks()
  const room = row.has()
  if (room <= 0) return []
  for (let count = 0; count < ranks.length; count++) {
    const away = ranks.slice(0, count)
    if (row.needs(away) <= room) return away
  }
  return ranks
}

function rowOf(el: HTMLElement): FoldableRow {
  return {
    ranks: () =>
      [...new Set([...el.querySelectorAll<HTMLElement>('[data-rank]')].map((cell) => Number(cell.dataset.rank)))].sort((a, b) => a - b),
    has: () => el.clientWidth,
    needs: (away) => {
      write(el, away)
      return el.scrollWidth
    },
  }
}

function write(el: HTMLElement, away: readonly number[]): void {
  const text = away.join(' ')
  if ((el.dataset.away ?? '') === text) return
  if (text) el.dataset.away = text
  else delete el.dataset.away
}

/**
 * What of the row decides how wide it is: its words, and how many things are in it. Figures are of one width, so
 * one that counts on changes nothing. To fit the row is to lay it out once for each rank, which is some
 * milliseconds; the page renders many times for each time this changes.
 */
const heldBy = (el: HTMLElement): string => `${el.querySelectorAll('*').length} ${el.textContent?.replace(/\d/g, '0') ?? ''}`

export interface BarFold {
  open: boolean
  setOpen: (open: boolean) => void
}

/**
 * Keeps the bar in `ref` to one row. `on` is false where the bar has a way of
 * its own (a small screen's menu): nothing is then put away.
 */
export function useBarFold(ref: RefObject<HTMLElement | null>, on = true): BarFold {
  const [asked, setOpen] = useState(false)
  const open = asked && on
  const opened = useRef(open)
  /** What the row held when it was last fitted; null where it has to be fitted again whatever it holds. */
  const fitted = useRef<string | null>(null)

  const fit = useCallback(() => {
    const el = ref.current
    fitted.current = null
    // Open, the cells that were away are in the second row: what the first needs is asked again as it shuts.
    if (!el || opened.current) return
    if (!on) return write(el, [])
    write(el, ranksAway(rowOf(el)))
    fitted.current = heldBy(el)
  }, [ref, on])

  // Before it is painted: a cell that comes or goes with the piece never shows for a frame where it has no room.
  useLayoutEffect(() => {
    opened.current = open
    const el = ref.current
    el?.toggleAttribute('data-open', open)
    if (!el || fitted.current === null || fitted.current !== heldBy(el)) fit()
  })

  useEffect(() => {
    const el = ref.current
    if (!el || typeof ResizeObserver === 'undefined') return
    const watch = new ResizeObserver(fit)
    watch.observe(el)
    // The words are a little wider once the page's own letters are there.
    void document.fonts?.ready.then(fit)
    return () => watch.disconnect()
  }, [ref, fit])

  // It is a menu: a press anywhere else shuts it, and so does Escape.
  useEffect(() => {
    if (!open) return
    const inside = (target: EventTarget | null) => target instanceof Node && ref.current?.contains(target)
    // What a cell of the row opened hangs beside the row and not in it: it is worked, and shut, before the row is.
    const hasPanel = () => ref.current?.querySelector(OPENED) != null
    const press = (event: PointerEvent) => {
      if (inside(event.target)) return
      if (hasPanel() && event.target instanceof Element && event.target.closest('[role="dialog"], [role="menu"], [role="listbox"]')) return
      setOpen(false)
    }
    const key = (event: KeyboardEvent) => {
      if (event.key !== 'Escape' || event.defaultPrevented || hasPanel()) return
      event.preventDefault()
      event.stopPropagation()
      setOpen(false)
      ref.current?.querySelector<HTMLElement>('[data-more]')?.focus()
    }
    document.addEventListener('pointerdown', press, true)
    window.addEventListener('keydown', key, true)
    return () => {
      document.removeEventListener('pointerdown', press, true)
      window.removeEventListener('keydown', key, true)
    }
  }, [open, ref])

  return { open, setOpen }
}

interface MoreCellProps {
  fold: BarFold
  /** What the bar is, for the words of the cell: "top bar", "tools". */
  of: string
  testId: string
}

/** The row's last cell, there only while something is behind it. */
export function MoreCell({ fold, of, testId }: MoreCellProps) {
  return (
    <button
      type="button"
      onClick={() => fold.setOpen(!fold.open)}
      aria-expanded={fold.open}
      aria-label={`More of the ${of}`}
      title={fold.open ? 'Close' : 'More'}
      className="al-cell al-more"
      data-more=""
      // It works in the mapping modes too: what is behind it can be given a key or a knob.
      data-map-skip=""
      data-testid={testId}
      {...infoProps(
        'More',
        fold.open
          ? `Puts the rest of the ${of} away again. So does Escape, or a press anywhere else.`
          : `Opens the rest of the ${of} under this row: what has no room in it as it stands. A wider window shows it in the row.`,
      )}
    >
      <svg viewBox="0 0 14 4" className="h-1 w-3.5" aria-hidden="true" fill="currentColor">
        <circle cx="2" cy="2" r="1.4" />
        <circle cx="7" cy="2" r="1.4" />
        <circle cx="12" cy="2" r="1.4" />
      </svg>
    </button>
  )
}
