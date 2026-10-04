// The perform deck's blocks stand in one row, and a bar too narrow for all of
// them shows what fits: the rest is a scroll to the side. Nothing said so (a
// touch screen draws no scrollbar, and a row that happens to end between two
// blocks looks whole), so while the row is longer than the bar is wide it has
// a cell with an arrow at each end, and a press on one turns the page that
// way. This is where that press goes to.

/** A block of the row, measured from the row's own start, in px. */
export type AsideSpan = { start: number; end: number }

/** What of the row shows: how far it is scrolled, how wide the view is, how wide the whole row. */
export type AsideView = { at: number; size: number; full: number }

/** A pixel of rounding is not more to see. */
const SLACK = 1

/** A page that would stop this short of the row's end goes to the end: the gap between two blocks is no page. */
const NEAR = 8

/** Whether the row goes on before the view and after it. */
export function moreAside({ at, size, full }: AsideView): { before: boolean; after: boolean } {
  return { before: at > SLACK, after: full - size - at > SLACK }
}

/**
 * The next page towards the row's end: it starts with the first block that
 * is cut by the view's end or out of sight past it. A block wider than the
 * view that already stands at the view's start goes on a view at a time.
 */
function towardsEnd(spans: readonly AsideSpan[], view: AsideView): number {
  const last = Math.max(0, view.full - view.size)
  const next = spans.find((span) => span.end > view.at + view.size + SLACK)
  if (!next) return last
  const to = next.start > view.at + SLACK ? next.start : view.at + view.size
  return last - to < NEAR ? last : to
}

/**
 * Where a press on an arrow scrolls the row to: `way` 1 for the one at the
 * row's end, -1 for the one at its start, which is the same move seen from
 * the other side (the page before ends with the last block that is cut by
 * the view's start).
 */
export function asideTarget(spans: readonly AsideSpan[], view: AsideView, way: 1 | -1): number {
  if (way === 1) return towardsEnd(spans, view)
  const last = Math.max(0, view.full - view.size)
  const turned = spans.map((span) => ({ start: view.full - span.end, end: view.full - span.start })).reverse()
  return last - towardsEnd(turned, { ...view, at: last - view.at })
}
