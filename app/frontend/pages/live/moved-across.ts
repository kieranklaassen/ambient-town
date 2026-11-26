/** How far to either side a mark can be put, in pixels. */
const REACH = 2 ** 20

/** Something on the page that is put so many pixels along, as often as once a frame. */
export interface MovedAcross {
  put(px: number): void
  /** Nothing holds it where it was put any more. */
  end(): void
}

/**
 * Moves an element sideways by an animation that stands still, a pixel for
 * each of its milliseconds, put at the millisecond asked for. The browser
 * takes such a move as it is: the layer is in its new place. A transform
 * written to the element's style does the same to the eye, and has the
 * browser put every layer of the page together again: with a piece on the
 * page that is three milliseconds of a frame's sixteen, the playhead's alone.
 *
 * The reach is a power of two, so that a whole pixel is a whole pixel with
 * nothing lost on the way. Where an element cannot be animated (jsdom) the
 * transform is written.
 */
export function movedAcross(element: HTMLElement): MovedAcross {
  if (typeof element.animate !== 'function') {
    return {
      put: (px) => {
        element.style.transform = `translateX(${px}px)`
      },
      end: () => {},
    }
  }
  const move = element.animate(
    [{ transform: `translateX(${-REACH}px)` }, { transform: `translateX(${REACH}px)` }],
    { duration: 2 * REACH, fill: 'both' },
  )
  move.pause()
  return {
    put: (px) => {
      move.currentTime = REACH + px
    },
    end: () => move.cancel(),
  }
}
