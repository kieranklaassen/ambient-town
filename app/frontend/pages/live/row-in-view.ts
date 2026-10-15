// A list in the bottom bar that is longer than the bar is tall shows a few of
// its rows. The row that is on is one of them: where a press takes room from
// the list (the settings of a way come to stand over it), the list scrolls as
// far as it takes for that row to be whole in what is left, and no further.
// Only the list scrolls, never the bar or the page around it.

import { useLayoutEffect, type RefObject } from 'react'

/** Where a room or a row begins and ends, down the page. */
interface Span {
  top: number
  bottom: number
}

/**
 * How far a list scrolls for `row` to be whole in `room`: nothing where it
 * is, up to its top where it begins over the room, down to its end where it
 * ends under it, and never so far down that its top is cut.
 */
export function scrollToShow(room: Span, row: Span): number {
  if (row.top < room.top) return row.top - room.top
  if (row.bottom > room.bottom) return Math.min(row.bottom - room.bottom, row.top - room.top)
  return 0
}

/**
 * Brings the row of `list` that is on (`aria-pressed`) into its room each
 * time `on` changes: `on` names what is on, null where nothing is. A list
 * scrolled by hand afterwards is left where it was put.
 */
export function useRowInView(list: RefObject<HTMLElement | null>, on: string | null): void {
  useLayoutEffect(() => {
    const element = list.current
    const row = on === null ? null : element?.querySelector<HTMLElement>('[aria-pressed="true"]')
    if (!element || !row) return
    const by = scrollToShow(element.getBoundingClientRect(), row.getBoundingClientRect())
    if (by !== 0) element.scrollTop += by
  }, [list, on])
}
