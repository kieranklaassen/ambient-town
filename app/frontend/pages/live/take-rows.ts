// Where a take goes on the paint field.
//
// Each pass of the loop is recorded as a layer of its own, and strokes that
// share rows crossfade where they overlap. So a new layer lands on the first
// band of rows that is free for its stretch of time: layers stack down the
// field, one under the other, and each stays whole.

import { DEFAULT_STROKE_ROWS, LOOP_LENGTH_SEC, type SampleRegion } from './timeline-model'

/** The rows a take is laid on: two plays it at the level it was recorded at. */
export const TAKE_ROWS = DEFAULT_STROKE_ROWS
/** What the field is taken to hold before it has been measured. */
export const DEFAULT_FIELD_ROWS = 12

type Placed = Pick<SampleRegion, 'startSec' | 'durationSec' | 'row' | 'rows'>

/** Seconds of the strokes on rows `row` … `row + rows` that fall inside the stretch. */
function overlapSec(
  strokes: readonly Placed[],
  row: number,
  rows: number,
  startSec: number,
  endSec: number,
): number {
  let total = 0
  for (const stroke of strokes) {
    if (stroke.row >= row + rows || stroke.row + stroke.rows <= row) continue
    const from = Math.max(startSec, stroke.startSec)
    const to = Math.min(endSec, stroke.startSec + stroke.durationSec)
    if (to > from) total += to - from
  }
  return total
}

/** A stretch of the loop a stroke would cover. */
export interface RowSpan {
  startSec: number
  durationSec: number
}

/**
 * The top row for a phrase that lands as several strokes (it ran past the end
 * of the loop): the first band free for all of them, so the phrase stays on
 * one line; on a full field the band with the least in the way. A stroke
 * that only meets one by `meetSec` or less is not in the way: the two
 * crossfade there, as sections of one playing are cut to.
 */
export function phraseRow(
  strokes: readonly Placed[],
  spans: readonly RowSpan[],
  fieldRows: number = DEFAULT_FIELD_ROWS,
  rows: number = TAKE_ROWS,
  meetSec = 0,
): number {
  const bands = Math.max(1, Math.floor(Math.max(rows, fieldRows) / rows))
  let best = 0
  let least = Infinity
  for (let band = 0; band < bands; band += 1) {
    const row = band * rows
    let inTheWay = 0
    for (const { startSec, durationSec } of spans) {
      const endSec = Math.min(LOOP_LENGTH_SEC, startSec + Math.max(0, durationSec))
      const met = overlapSec(strokes, row, rows, startSec, endSec)
      if (met > meetSec) inTheWay += met
    }
    if (inTheWay === 0) return row
    if (inTheWay < least) {
      least = inTheWay
      best = row
    }
  }
  return best
}

/**
 * The top row for a take that runs from `startSec` for `durationSec`: the
 * first band with nothing in the way, counted in bands of `rows` from the
 * top. A full field puts it on the band with the least in the way.
 */
export function takeRow(
  strokes: readonly Placed[],
  startSec: number,
  durationSec: number,
  fieldRows: number = DEFAULT_FIELD_ROWS,
  rows: number = TAKE_ROWS,
): number {
  const endSec = Math.min(LOOP_LENGTH_SEC, startSec + Math.max(0, durationSec))
  const bands = Math.max(1, Math.floor(Math.max(rows, fieldRows) / rows))
  let best = 0
  let least = Infinity
  for (let band = 0; band < bands; band += 1) {
    const row = band * rows
    const inTheWay = overlapSec(strokes, row, rows, startSec, endSec)
    if (inTheWay === 0) return row
    if (inTheWay < least) {
      least = inTheWay
      best = row
    }
  }
  return best
}
