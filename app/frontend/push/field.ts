// The paint field on the 64 pads. The whole piece lies across the eight
// columns and the room's rows down the eight pad rows, three rows of the room
// to a pad, the front of the room at the top as on screen. A pad is lit in
// the colour of the stroke under it, so what is painted, recorded and kept
// can be read off the device, and a press picks that stroke or paints one.
// Pure: strokes and seconds in, cells and strokes out.

import { clipEndSec } from '@/pages/live/timeline-clips'
import { ROOM_ROWS, type SampleRegion } from '@/pages/live/timeline-model'

export const FIELD_COLUMNS = 8
export const FIELD_PAD_ROWS = 8
/** How many rows of the room one pad stands for. */
export const FIELD_ROWS_PER_PAD = ROOM_ROWS / FIELD_PAD_ROWS

/** The stretch of the piece and the rows of the room under one pad. */
export interface FieldCell {
  startSec: number
  endSec: number
  /** The first of its rows: 0 is the front of the room. */
  row: number
  rows: number
}

/** What is under a pad. Pad row 0 is the bottom row of the device: the back of the room. */
export function fieldCell(padRow: number, column: number, loopSec: number): FieldCell {
  const columnSec = loopSec / FIELD_COLUMNS
  return {
    startSec: column * columnSec,
    endSec: (column + 1) * columnSec,
    row: (FIELD_PAD_ROWS - 1 - padRow) * FIELD_ROWS_PER_PAD,
    rows: FIELD_ROWS_PER_PAD,
  }
}

/** The column the playhead is in. */
export function fieldColumnAt(sec: number, loopSec: number): number {
  if (loopSec <= 0) return 0
  return Math.max(0, Math.min(FIELD_COLUMNS - 1, Math.floor((sec / loopSec) * FIELD_COLUMNS)))
}

/** The pad row a row of the room is under. */
export function fieldPadRow(row: number): number {
  const band = Math.max(0, Math.min(FIELD_PAD_ROWS - 1, Math.floor(row / FIELD_ROWS_PER_PAD)))
  return FIELD_PAD_ROWS - 1 - band
}

// A sliver of a stroke under a pad's edge does not make the pad the stroke's.
const EDGE_SEC = 1e-6

function covered(stroke: SampleRegion, cell: FieldCell): number {
  const seconds = Math.min(clipEndSec(stroke), cell.endSec) - Math.max(stroke.startSec, cell.startSec)
  const rows = Math.min(stroke.row + stroke.rows, cell.row + cell.rows) - Math.max(stroke.row, cell.row)
  return seconds > EDGE_SEC && rows > 0 ? seconds * rows : 0
}

/** The strokes under a pad, the one that fills most of it first. */
export function strokesUnder(strokes: readonly SampleRegion[], cell: FieldCell): SampleRegion[] {
  return strokes
    .map((stroke) => ({ stroke, share: covered(stroke, cell) }))
    .filter((entry) => entry.share > 0)
    .sort((a, b) => b.share - a.share || a.stroke.startSec - b.stroke.startSec)
    .map((entry) => entry.stroke)
}

/** Whether a stretch of time reaches under a column. */
export function spanInColumn(startSec: number, durationSec: number, cell: FieldCell): boolean {
  return Math.min(startSec + durationSec, cell.endSec) - Math.max(startSec, cell.startSec) > EDGE_SEC
}

/** The strokes of the field from the left, and from the front where two start together: the order Up and Down walk. */
export function strokesInOrder(strokes: readonly SampleRegion[]): SampleRegion[] {
  return [...strokes].sort((a, b) => a.startSec - b.startSec || a.row - b.row || a.id.localeCompare(b.id))
}

/**
 * The stroke `by` places on from the selected one, round the ends. With none
 * selected, the first that sounds at or after the playhead (forwards) or the
 * last before it (backwards).
 */
export function strokeStep(
  strokes: readonly SampleRegion[],
  selectedId: string | null,
  by: 1 | -1,
  playheadSec: number,
): SampleRegion | null {
  const ordered = strokesInOrder(strokes)
  if (ordered.length === 0) return null
  const at = ordered.findIndex((stroke) => stroke.id === selectedId)
  if (at >= 0) return ordered[(at + by + ordered.length) % ordered.length]
  if (by > 0) return ordered.find((stroke) => clipEndSec(stroke) > playheadSec) ?? ordered[0]
  return [...ordered].reverse().find((stroke) => stroke.startSec <= playheadSec) ?? ordered[ordered.length - 1]
}

/** The strokes that sound where the playhead is, from the front of the room. */
export function strokesAtPlayhead(strokes: readonly SampleRegion[], playheadSec: number): SampleRegion[] {
  return strokes
    .filter((stroke) => stroke.startSec <= playheadSec + EDGE_SEC && clipEndSec(stroke) > playheadSec + EDGE_SEC)
    .sort((a, b) => a.row - b.row || a.startSec - b.startSec)
}
