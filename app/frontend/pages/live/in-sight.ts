// A list of scenes can hold more than it shows, and the scene the music is
// in, the one that waits for its line, or in Edit the one that is picked, is
// not always reached by a press on its own pad: a mapped key, a follow rule,
// the Push or the agent go to a scene too. The list then scrolls, by itself
// and as little as it takes, so that scene is in sight.

/** A stretch along one axis, in px: a cell's from the list's own start, or the part of the list that shows. */
export type Stretch = { start: number; size: number }

/**
 * Where the list has to stand so the cell is whole in it, moved as little as
 * that takes: not at all when the cell shows already. A cell larger than the
 * list shows from its start.
 */
export function sightScroll(cell: Stretch, view: Stretch): number {
  if (cell.start < view.start || cell.size > view.size) return cell.start
  const over = cell.start + cell.size - (view.start + view.size)
  return over > 0 ? view.start + over : view.start
}

/**
 * Scrolls `list`, and nothing around it, so `cell` is whole in it. The row
 * the list stands in and the page stay where they are: someone at the far
 * end of the bar is not pulled back because the music moved on. With `along`
 * at `down` the list moves up and down only, and stays where it is sideways.
 */
export function bringIntoSight(list: HTMLElement, cell: HTMLElement, along: 'both' | 'down' = 'both'): void {
  const outer = list.getBoundingClientRect()
  const inner = cell.getBoundingClientRect()
  const top = sightScroll(
    { start: inner.top - outer.top - list.clientTop + list.scrollTop, size: inner.height },
    { start: list.scrollTop, size: list.clientHeight },
  )
  const left =
    along === 'down'
      ? list.scrollLeft
      : sightScroll(
          { start: inner.left - outer.left - list.clientLeft + list.scrollLeft, size: inner.width },
          { start: list.scrollLeft, size: list.clientWidth },
        )
  if (Math.abs(top - list.scrollTop) < 1 && Math.abs(left - list.scrollLeft) < 1) return
  const calm = typeof matchMedia === 'function' && matchMedia('(prefers-reduced-motion: reduce)').matches
  if (typeof list.scrollTo === 'function') list.scrollTo({ top, left, behavior: calm ? 'auto' : 'smooth' })
  else {
    list.scrollTop = top
    list.scrollLeft = left
  }
}

/** Whether any of `cell` shows inside `box` just now. */
export function showsSomeOf(box: HTMLElement, cell: HTMLElement): boolean {
  const outer = box.getBoundingClientRect()
  const inner = cell.getBoundingClientRect()
  return inner.bottom > outer.top && inner.top < outer.bottom && inner.right > outer.left && inner.left < outer.right
}
