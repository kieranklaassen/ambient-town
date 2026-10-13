// The upright plates of a chain are drawn as large as the bar is tall
// (`plateZoom`); where the chain is then wider than the bar, they are drawn
// that much smaller, so the whole chain stands in the bar with nothing to
// scroll to. A chain too long for that even at the least size a plate can be
// read at keeps its plates large and scrolls, with no scroll bar drawn. The
// fit is written straight onto the bar
// (`--al-plate-fit`): it follows the window's width, which React need not hear of.

import { useLayoutEffect, type RefObject } from 'react'

/** The least an upright plate is drawn at, against the kit's own size: under it its words cannot be read. */
export const LEAST_PLATE_ZOOM = 0.75

/** A larger fit is written only when it grew by more than this: a measure off by a part of a pixel writes nothing. */
const FIT_STEP = 0.004

/** What a chain measures as it stands, in the bar's pixels. */
export interface ChainMeasure {
  /** The width of the bar the chain stands in. */
  room: number
  /** The width the chain takes: the room where it fits, more where it scrolls. */
  needs: number
  /** The widths of its upright plates, added up, as they are drawn now. */
  plates: number
  /** What its blocks that stretch (the place for a next effect) have over their least width. */
  spare: number
  /** The fit the plates are drawn with now. */
  fit: number
  /** How much larger than the kit draws it a plate stands in a bar this tall. */
  zoom: number
}

/**
 * The share of its height-given size a chain's plates are drawn at so that the chain is as wide as its bar:
 * 1 where it fits as it is. A chain that would need its plates under `LEAST_PLATE_ZOOM` of the kit's size
 * is not fitted: it scrolls either way, so its plates stay as large as the bar is tall.
 */
export function plateFit({ room, needs, plates, spare, fit, zoom }: ChainMeasure): number {
  if (plates <= 0 || fit <= 0) return 1
  // All that is not a plate, at its least: it keeps its width whatever the plates do.
  const rest = needs - plates - spare
  const whole = Math.floor((((room - rest) * fit) / plates) * 1000) / 1000
  if (whole >= 1) return 1
  // It stands in the bar as it is: a measure a part of a pixel short neither shrinks it further nor lets go of it.
  if (needs <= room && whole <= fit) return fit
  return whole * zoom < LEAST_PLATE_ZOOM ? 1 : whole
}

function measure(bar: HTMLElement): ChainMeasure {
  const width = (element: Element) => element.getBoundingClientRect().width
  let plates = 0
  for (const plate of bar.querySelectorAll('.lm-plate')) plates += width(plate)
  let spare = 0
  for (const add of bar.querySelectorAll('.al-add')) {
    spare += Math.max(0, width(add) - (parseFloat(getComputedStyle(add).minInlineSize) || 0))
  }
  const style = getComputedStyle(bar)
  return {
    room: bar.clientWidth,
    needs: bar.scrollWidth,
    plates,
    spare,
    fit: parseFloat(style.getPropertyValue('--al-plate-fit')) || 1,
    zoom: parseFloat(style.getPropertyValue('--al-plate-zoom')) || 1,
  }
}

/**
 * Keeps the plates of the chain in `bar` fitted to its width while `on`: when the bar's width changes, and
 * when a block comes, goes or folds.
 */
export function useChainFit(bar: RefObject<HTMLElement | null>, on: boolean): void {
  useLayoutEffect(() => {
    const element = bar.current
    if (!element) return
    if (!on) {
      element.style.removeProperty('--al-plate-fit')
      return
    }
    const fit = () => {
      const now = measure(element)
      const next = plateFit(now)
      // A smaller one is always written: it is asked for only by a chain wider than its bar.
      if (next < now.fit || next - now.fit > FIT_STEP || (next === 1 && now.fit !== 1)) {
        element.style.setProperty('--al-plate-fit', String(next))
      }
    }
    fit()
    // Where nothing reports a width (a test's page), the fit is as it was first measured.
    if (typeof ResizeObserver === 'undefined') return
    const resized = new ResizeObserver(fit)
    resized.observe(element)
    const changed = new MutationObserver(fit)
    changed.observe(element, { childList: true, subtree: true })
    return () => {
      resized.disconnect()
      changed.disconnect()
    }
  }, [bar, on])
}
