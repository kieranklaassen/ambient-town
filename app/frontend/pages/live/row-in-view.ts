// A list in the bottom bar that is longer than the bar is tall shows a few of
// its rows. The row that is on is one of them: where a press takes room from
// the list (the settings of a way come to stand over it), the list scrolls as
// far as it takes for that row to be whole in what is left, and no further.
// A list of another stroke's rows begins at its top instead, since the row
// that was brought into view is not there any more. Only the list scrolls,
// never the bar or the page around it.
//
// What the list fades at an end it cuts (`list-fade.ts`) stands over the rows
// there, so a row brought no further than that end is whole and drawn half
// out. The room a row is brought into is the list's less what it fades: how
// much comes from the list's own scroll padding, which is what the keys stop
// short of, and which of its ends from the list itself (`data-cut`). The two
// are not the same thing: the padding is set at both ends whichever end is
// cut, so that a focus ring is drawn whole wherever the keys land, and taking
// it off an end that fades nothing would cost the room for a row.
//
// A list cut after the room was read keeps the room it was read at: the list
// of ways holds every way of the library, which is longer than any bar is
// tall, so it is cut from its first paint and there is no press that first
// cuts it.

import { useLayoutEffect, useRef, type RefObject } from 'react'

/** Where a room or a row begins and ends, down the page. */
interface Span {
  top: number
  bottom: number
}

/** What a list keeps clear of its ends, in pixels, as its scroll padding says. */
interface Ends {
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
 * The room a row `tall` pixels tall is brought into: `room` less the ends the
 * list keeps clear, and the whole of `room` where that would leave less than
 * the row itself needs. A row whole in the room comes before a row clear of
 * what the list fades.
 */
export function roomInside(room: Span, ends: Ends, tall: number): Span {
  const inside = { top: room.top + ends.top, bottom: room.bottom - ends.bottom }
  return inside.bottom - inside.top >= tall ? inside : room
}

/** A length as the page reports it, in pixels; nothing where it reports no length ("auto", or a page that lays nothing out). */
const pixels = (value: string): number => {
  const read = Number.parseFloat(value)
  return Number.isFinite(read) ? read : 0
}

/** What `list` keeps clear of an end it fades: its scroll padding at the ends it says it cuts, and nothing at an end it does not. */
function endsOf(list: HTMLElement): Ends {
  if (typeof getComputedStyle !== 'function') return { top: 0, bottom: 0 }
  const look = getComputedStyle(list)
  const cut = list.dataset.cut
  return {
    top: cut === 'start' || cut === 'both' ? pixels(look.scrollPaddingBlockStart) : 0,
    bottom: cut === 'end' || cut === 'both' ? pixels(look.scrollPaddingBlockEnd) : 0,
  }
}

/**
 * Keeps the row of `list` that is on (`aria-pressed`) in view: `on` names what
 * is on, null where nothing is, and `of` what the list is a list of. Each time
 * what is on changes, that row is brought whole into the room, clear of what
 * the list fades; each time the list becomes another `of`'s with nothing on,
 * it shows its top. A list scrolled by hand afterwards is left where it was
 * put.
 */
export function useRowInView(list: RefObject<HTMLElement | null>, { of, on }: { of: string; on: string | null }): void {
  const was = useRef(of)
  useLayoutEffect(() => {
    const element = list.current
    const another = was.current !== of
    was.current = of
    if (!element) return
    if (on === null) {
      // The rows are another stroke's: the top of them is where the ways a press sets stand.
      if (another) element.scrollTop = 0
      return
    }
    const row = element.querySelector<HTMLElement>('[aria-pressed="true"]')
    if (!row) return
    const seen = row.getBoundingClientRect()
    const by = scrollToShow(roomInside(element.getBoundingClientRect(), endsOf(element), seen.height), seen)
    if (by !== 0) element.scrollTop += by
  }, [list, of, on])
}
