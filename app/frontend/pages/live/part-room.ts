// A part of the bottom bar that draws something as wide as it has the room
// for measures that room itself. The bar's height and the block's width both
// move under it, with the bar dragged and with the chain's room, and neither
// is anything React is told of, so the part reads its own width and says what
// it is drawn at.

import { useLayoutEffect, useState, type RefObject } from 'react'

/**
 * How wide `part` is within its border, in pixels, as it stands and as it is
 * resized: its padding is in that width, so a part with any subtracts its
 * own. Null before it is measured and where nothing reports a width (a test's
 * page), so that what is drawn in it has a width to fall back on. The part is
 * read once as it is laid out: it is the one a component renders every time,
 * not one that comes and goes, which the read would not hear of.
 */
export function useRoom(part: RefObject<HTMLElement | null>): number | null {
  const [room, setRoom] = useState<number | null>(null)
  useLayoutEffect(() => {
    const element = part.current
    if (!element) return
    // A width of nothing is a part not laid out yet, not a part with no room.
    const measure = () => setRoom((was) => (element.clientWidth > 0 ? element.clientWidth : was))
    measure()
    if (typeof ResizeObserver === 'undefined') return
    const resized = new ResizeObserver(measure)
    resized.observe(element)
    return () => resized.disconnect()
  }, [part])
  return room
}
