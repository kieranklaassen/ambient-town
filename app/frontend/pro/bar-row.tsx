// A bar that keeps to one row. What does not fit goes behind More, the last
// cell of the row, in an order of its own: a cell is written with a rank
// (`data-rank="1"` goes first), and one with none never goes. Opened, the
// same cells stand in a row that hangs under the bar, over what is below it.
// Each control is drawn once, so its test id, its key and its mapping are
// where they were.
//
// Which ranks are away is written on the row (`data-away="1 2"`) and drawn by
// `look/base.css`. It is worked out from what the row needs and has, and is
// no state of React's: a window drawn narrower renders nothing again. What
// must stand still whatever the row holds goes by the row's width alone, and
// is written beside it (`data-shows="names keys"`).

import { infoProps } from '@kieranklaassen/live-mix/react'
import { useCallback, useEffect, useLayoutEffect, useRef, useState, type RefObject } from 'react'

import { inHand } from './inner'
import { onlyShuts } from './only-shuts'

const OPENED = '[aria-haspopup][aria-expanded="true"]:not([data-more])'
const PANEL = '[role="dialog"], [role="menu"], [role="listbox"]'
const TYPED = 'input:is([type="text"], [type="number"], :not([type]))'

/** What the row needs to be told of itself: how wide it is, how wide what stands in it is, and what is away. */
export interface FoldableRow {
  /** The ranks that cells of the row have, the first to go first. */
  ranks(): readonly number[]
  has(): number
  /** What the row needs with those ranks away. */
  needs(away: readonly number[]): number
}

/**
 * The ranks to put away: as few as leave room for the rest. `last` is the last that is away as the row stands, and the
 * asking begins there: no cell that stays is taken out of the row to ask, which would shut a list that is open in it.
 */
export function ranksAway(row: FoldableRow, last = 0): readonly number[] {
  const ranks = row.ranks()
  const room = row.has()
  if (room <= 0) return []
  const asked: boolean[] = []
  const fits = (count: number) => (asked[count] ??= count >= ranks.length || row.needs(ranks.slice(0, count)) <= room)
  // More is not there with none away, and not with the first alone in the tools' row.
  for (const count of [0, 1]) if (fits(count)) return ranks.slice(0, count)
  let count = Math.max(2, ranks.filter((rank) => rank <= last).length)
  while (!fits(count)) count += 1
  // Each rank that goes leaves more room but Follow's: once it is away the short name of a brush has 84 px to itself. So one count that does not fit is looked past.
  while (count > 2 && (fits(count - 1) || (count > 3 && fits(count - 2)))) count -= 1
  return ranks.slice(0, count)
}

/** What a row shows by its width alone: a name, and the width in px from which it is there. */
export type ShownFrom = Readonly<Record<string, number>>

export function shownAt(width: number, from: ShownFrom): string {
  return Object.keys(from)
    .filter((name) => width >= from[name])
    .join(' ')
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

function tell(el: HTMLElement, what: 'away' | 'shows', text: string): void {
  if ((el.dataset[what] ?? '') === text) return
  if (text) el.dataset[what] = text
  else delete el.dataset[what]
}

const write = (el: HTMLElement, away: readonly number[]) => tell(el, 'away', away.join(' '))

const lastAway = (el: HTMLElement) => Math.max(...(el.dataset.away ?? '').split(' ').map(Number))

/** The cells of the row as they are laid out: what is only grouped for a reader is the row's own. */
function laidIn(el: Element): Element[] {
  return [...el.children].flatMap((cell) => (getComputedStyle(cell).display === 'contents' ? laidIn(cell) : [cell]))
}

/** What the panel of More has round the cells it holds, in px. */
const SHEET_PAD_PX = 12

/**
 * The panel under the cells that More has let down: from the bar's foot, its
 * right edge that of the three dots, and as wide as those cells and no wider.
 */
function placeSheet(el: HTMLElement): void {
  const sheet = el.querySelector<HTMLElement>(':scope > [data-more-sheet]')
  const more = el.querySelector<HTMLElement>(':scope > [data-more]')
  if (!sheet || !more) return
  const row = el.getBoundingClientRect()
  const foot = row.top + (el.parentElement?.clientHeight ?? 0)
  const under = laidIn(el)
    .filter((cell) => cell !== sheet)
    .map((cell) => cell.getBoundingClientRect())
    .filter((cell) => cell.width > 0 && cell.height > 0 && cell.top >= foot)
  sheet.hidden = under.length === 0
  if (under.length === 0) return
  const left = Math.min(...under.map((cell) => cell.left)) - SHEET_PAD_PX
  const low = Math.max(...under.map((cell) => cell.bottom))
  Object.assign(sheet.style, {
    left: `${Math.max(0, left - row.left)}px`,
    top: `${foot - row.top}px`,
    width: `${more.getBoundingClientRect().right - Math.max(row.left, left)}px`,
    height: `${low + 8 - foot}px`,
  })
}

/**
 * Lets down what is away. A row that wraps breaks its lines by what each cell would like, so a cell that has given way
 * is held to the width it has: the first line then holds what it held.
 */
function letDown(el: HTMLElement): void {
  const given = laidIn(el)
    .filter((cell): cell is HTMLElement => cell instanceof HTMLElement)
    .map((cell) => ({ cell, width: cell.getBoundingClientRect().width, style: getComputedStyle(cell) }))
    .filter(({ width, style }) => width > 0 && style.flexShrink === '1' && style.flexGrow === '0')
    .map(({ cell, width }) => ({ cell, width }))
  for (const { cell, width } of given) {
    cell.style.flexBasis = `${width}px`
    cell.dataset.heldWide = ''
  }
  el.toggleAttribute('data-open', true)
  placeSheet(el)
}

/** Whether More is drawn: not with every cell in the row, nor in a bar that is put away whole. */
const showsMore = (el: HTMLElement): boolean => {
  const more = el.querySelector(':scope > [data-more]')
  return more !== null && getComputedStyle(more).display !== 'none'
}

function putUp(el: HTMLElement): void {
  el.removeAttribute('data-open')
  for (const cell of el.querySelectorAll<HTMLElement>('[data-held-wide]')) {
    cell.style.flexBasis = ''
    delete cell.dataset.heldWide
  }
}

/**
 * What of the row decides how wide it is: its words, and how many things are in it. Figures are of one width, so
 * one that counts on changes nothing. To fit the row is to lay it out several times, which is some
 * milliseconds; the page renders many times for each time this changes.
 */
const heldBy = (el: HTMLElement): string => `${el.querySelectorAll('*').length} ${el.textContent?.replace(/\d/g, '0') ?? ''}`

/** In place of what a row holds, while the bar has a way of its own and nothing is put away. */
const LET_BE = 'let be'

export interface BarFold {
  open: boolean
  setOpen: (open: boolean) => void
}

const NOTHING_FROM: ShownFrom = {}

/**
 * Keeps the bar in `ref` to one row. `on` is false where the bar has a way of
 * its own (a small screen's menu): nothing is then put away. `from` is what
 * the row shows by its width alone, one object for as long as the bar stands.
 */
export function useBarFold(ref: RefObject<HTMLElement | null>, on = true, from = NOTHING_FROM): BarFold {
  const [asked, setOpen] = useState(false)
  const open = asked && on
  // It does not come back open by itself once the bar has its row again.
  if (asked && !on) setOpen(false)
  const opened = useRef(false)
  const widthWhenFitted = useRef(0)
  const heldWhenFitted = useRef<string | null>(null)

  const fit = useCallback(() => {
    const el = ref.current
    heldWhenFitted.current = null
    if (!el) return
    // Open, only another width asks again what the row has room for: no cell leaves the panel under the hand that works it.
    if (opened.current && el.clientWidth === widthWhenFitted.current) placeSheet(el)
    else {
      putUp(el)
      widthWhenFitted.current = el.clientWidth
      tell(el, 'shows', on ? shownAt(el.clientWidth, from) : '')
      write(el, on ? ranksAway(rowOf(el), lastAway(el)) : [])
      if (opened.current) {
        if (showsMore(el)) letDown(el)
        // Open with nothing to show for it, it would take the next press on the field, and the next Escape.
        else setOpen(false)
      }
    }
    heldWhenFitted.current = on ? heldBy(el) : LET_BE
  }, [ref, on, from])

  // Before it is painted: a cell that comes or goes with the piece never shows for a frame where it has no room.
  useLayoutEffect(() => {
    const el = ref.current
    if (el && opened.current !== open) {
      if (open) letDown(el)
      else putUp(el)
      heldWhenFitted.current = null
    }
    opened.current = open
    if (!el || heldWhenFitted.current === null || heldWhenFitted.current !== (on ? heldBy(el) : LET_BE)) fit()
  })

  useEffect(() => {
    const el = ref.current
    if (!el || typeof ResizeObserver === 'undefined') return
    // It tells of a row it begins to watch and of one that is only higher too: shut, such a row stands as it was fitted.
    const watch = new ResizeObserver(() => {
      if (opened.current || heldWhenFitted.current === null || el.clientWidth !== widthWhenFitted.current) fit()
    })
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
    // So is one that no cell of the row says is its own: it was opened by a key, or stands for the whole page. The
    // agent's window is none of them: it stays open beside what is done on the page, and Escape does not shut it.
    const inFront = () =>
      [...document.querySelectorAll(PANEL)].some((el) => !inside(el) && !el.closest('.al-agent') && (el.checkVisibility?.() ?? true))
    const press = (event: PointerEvent) => {
      if (inside(event.target)) return
      if (hasPanel() && event.target instanceof Element && event.target.closest(PANEL)) return
      onlyShuts(event)
      setOpen(false)
    }
    const key = (event: KeyboardEvent) => {
      if (event.key !== 'Escape' || event.defaultPrevented || hasPanel() || inFront()) return
      // In a figure being typed it is the figure's: it puts back what was there, and the row stays.
      const typed = inHand(document.activeElement)
      if (typed instanceof Element && inside(document.activeElement) && typed.matches(TYPED)) return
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

/** The row's last cell, there only while something is behind it, and the ground of the panel it opens. */
export function MoreCell({ fold, of, testId }: MoreCellProps) {
  return (
    <>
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
      {fold.open && <span className="al-more-sheet" aria-hidden="true" data-more-sheet="" />}
    </>
  )
}
