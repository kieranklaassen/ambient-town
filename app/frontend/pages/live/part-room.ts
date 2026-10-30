// A part of the bottom bar that draws something as wide as it has the room
// for measures that room itself. The bar's height and the block's width both
// move under it, with the bar dragged and with the chain's room, and the
// stylesheet is where that is settled, so nothing above tells the part how
// wide it ended up: it reads its own width.
//
// That width comes back as a value and not as `data-` or a custom property,
// as the bar's other readings do (`list-fade.ts`, `chain-fit.ts`), because
// what is drawn at it is drawn from the number itself, a picture's own
// geometry, which no stylesheet can work out. So a part drawn this way is
// rendered again at each width it is measured at; it is for a part whose
// render is small.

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
