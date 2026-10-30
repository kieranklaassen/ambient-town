// A list of thousands drawn a part at a time: its first rows at once, and
// the rest as the end of what is drawn nears the view. The preset and chain
// lists do this themselves (patch-browser.tsx); this is the same for a list
// that draws its own rows, with the same numbers.

import { useCallback, useEffect, useState, type RefObject } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

import { ROWS_AT_A_TIME, ROWS_A_STEP, ROWS_FOUND_AT_FIRST } from './patch-browser'

/** How far below the view the end of what is drawn is when more rows are drawn: sixty rows ahead. */
const DRAW_AHEAD_PX = 1200

/**
 * How many rows of a list are drawn now, and how to draw more. `of` is what
 * the list shows (its rows, the search, the chip, the kind), always as many
 * things in the same order: when any of it changes the list starts from its
 * first rows again; a list that is the answer to a search (`searching`)
 * starts with fewer. `drawMore` stays the same one until `of` or the count
 * changes, so a new one says the rows under the rest row are other rows.
 */
export function useDrawnRows(of: readonly unknown[], searching = false): { drawn: number; drawMore: (by: number) => void } {
  const [more, setMore] = useState<{ of: readonly unknown[]; count: number } | null>(null)
  const same = more !== null && more.of.length === of.length && more.of.every((each, at) => Object.is(each, of[at]))
  const drawn = same ? more.count : searching ? ROWS_FOUND_AT_FIRST : ROWS_AT_A_TIME
  const drawMore = useCallback((by: number) => setMore({ of, count: drawn + by }), [...of, drawn])
  return { drawn, drawMore }
}

/**
 * Draws a few more rows each time the end of what is drawn nears the view, a
 * frame's worth at a time and well ahead, so scrolling never meets it or
 * waits on it. `rest` is the row that stands for what is not drawn yet, and
 * `drawMore` the one `useDrawnRows` gives.
 *
 * The browser says once that the rest row is near, and not again while it
 * stays there. So the row is watched anew whenever the rows over it change:
 * more of them drawn, or another list (`drawMore` is then a new one). Rows
 * asked for under one search word and thrown away by the next leave the
 * count as it was, with the rest row still in the view: without a new watch
 * nothing would ask again, and the list would stay at its first rows.
 */
export function useDrawAhead(
  list: RefObject<HTMLElement | null>,
  rest: RefObject<HTMLElement | null>,
  waiting: boolean,
  drawn: number,
  drawMore: (by: number) => void,
): void {
  useEffect(() => {
    const row = rest.current
    if (!row || typeof IntersectionObserver === 'undefined') return
    const observer = new IntersectionObserver(
      (seen) => {
        const near = seen.find((entry) => entry.isIntersecting)
        if (!near) return
        // The end is in the view itself: a fling or the scrollbar outran the steps, so a whole lot is drawn at once.
        const reached = near.rootBounds !== null && near.boundingClientRect.top < near.rootBounds.bottom - DRAW_AHEAD_PX
        drawMore(reached ? ROWS_AT_A_TIME : ROWS_A_STEP)
      },
      { root: list.current, rootMargin: `${DRAW_AHEAD_PX}px 0px` },
    )
    observer.observe(row)
    return () => observer.disconnect()
  }, [list, rest, waiting, drawn, drawMore])
}

interface RestRowProps {
  /** How many rows are not drawn yet. */
  waiting: number
  /** What the list holds, in the plural: "samples". */
  plural: string
  onDrawMore: () => void
  testId: string
  ref: RefObject<HTMLButtonElement | null>
}

/** The last row of a list that is not all drawn: how many wait below, and a press draws the next lot. */
export function RestRow({ waiting, plural, onDrawMore, testId, ref }: RestRowProps) {
  return (
    <button
      ref={ref}
      type="button"
      onClick={onDrawMore}
      title="Draws the next rows; scrolling toward here does the same"
      className="flex h-5 w-full items-center justify-between gap-1.5 border-b border-al-line pl-[26px] pr-1.5 text-left text-[10px] text-al-dim hover:bg-al-raised hover:text-al-text"
      data-testid={testId}
      {...infoProps(
        'More rows',
        `The list draws its first rows at once and the rest as you scroll toward them; ${waiting} are still waiting below. A press draws the next ${ROWS_AT_A_TIME} at once. The search and the counts always go by every one of the ${plural}.`,
      )}
    >
      <span className="min-w-0 truncate">{waiting} more below</span>
      <span className="al-list__aside shrink-0 text-al-muted">show more</span>
    </button>
  )
}
