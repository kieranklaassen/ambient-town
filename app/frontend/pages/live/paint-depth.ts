// The paint field has depth: where a stroke sits between the top and the
// bottom of the field is how near it sounds. At the top it is in front: loud,
// bright, dry and in the middle. Further down it moves back: quieter, duller,
// further into the room, and off to one side or the other, wider the further
// back it is. So the same sound painted in two places sounds like two places.
//
// Every number is here, so the ruler beside the field draws what the engine
// plays. `regions-to-clips.ts` writes them onto the stroke's clip.

import { DEFAULT_STROKE_ROWS, ROOM_ROWS, clampRows } from './timeline-model'

/**
 * How far down the field the depth runs: a stroke centred this many rows
 * under the top one is fully back. A stroke of the brush's own size against
 * the room's last row is centred exactly that far down, so the back wall is
 * where the depth runs out.
 */
export const DEPTH_ROWS = ROOM_ROWS - DEFAULT_STROKE_ROWS
/** How much quieter a stroke at the back plays than one in front. */
export const DEPTH_LEVEL_DB = -12
/** The room a stroke at the back sounds in, against a stroke in front. Louder than its own dry sound by then. */
export const DEPTH_SPACE_DB = -6
/** The room comes in late: halfway back a stroke is still mostly itself. */
export const DEPTH_SPACE_CURVE = 1.5
/** Where the top end of a stroke in front sits, and of one at the back. */
export const DEPTH_NEAR_HZ = 24_000
export const DEPTH_FAR_HZ = 2400
/** How far to a side a stroke at the back can sit (1 is hard left or right). */
export const DEPTH_PAN = 0.7
/** The sides alternate down the field: right, middle, left, middle, every this many rows. */
export const PAN_WEAVE_ROWS = 8
/** Depth as the field has it until the user turns it down. */
export const DEFAULT_DEPTH_AMOUNT = 1

/** Under this a stroke sends nothing into the room; the engine's own floor. */
const SPACE_FLOOR_DB = -60

/** Where a stroke sits on the field: its top row and how many rows tall it is. */
export interface StrokeRows {
  row: number
  rows: number
}

/** What its place on the field does to a stroke's sound. */
export interface StrokePlace {
  /** 0 in front, 1 at the back. */
  depth: number
  /** Added to the stroke's level, in dB: 0 in front. */
  levelDb: number
  /** −1 left … 1 right. */
  pan: number
  /** The stroke's top end, in Hz; null in front, where nothing is taken off. */
  lowpassHz: number | null
  /** What it sends into the room against its own level, in dB; null when it sends nothing. */
  spaceDb: number | null
}

export function clampDepthAmount(amount: number): number {
  if (!Number.isFinite(amount)) return DEFAULT_DEPTH_AMOUNT
  return Math.min(1, Math.max(0, amount))
}

/** A value without the float dust, and without a negative zero. */
function rounded(value: number, step: number): number {
  const out = Math.round(value / step) * step
  return out === 0 ? 0 : Number(out.toFixed(4))
}

/** How many rows under the top a height on the field is, counted from where the top stroke's middle sits. */
function rowsDown(centreRow: number): number {
  return Math.max(0, centreRow - 1)
}

/**
 * The sound of a height on the field, for a stroke whose middle is
 * `centreRow` rows from the top. `amount` scales the whole effect: 0 is a
 * flat field, where every row sounds the same.
 */
export function placeAt(centreRow: number, amount: number = DEFAULT_DEPTH_AMOUNT): StrokePlace {
  const down = rowsDown(centreRow)
  const depth = Math.min(1, down / DEPTH_ROWS) * clampDepthAmount(amount)
  if (depth <= 0) return { depth: 0, levelDb: 0, pan: 0, lowpassHz: null, spaceDb: null }

  const levelDb = DEPTH_LEVEL_DB * depth
  // The room is set against a stroke in front, so it grows down the field
  // while the stroke itself falls away; the send is against the stroke's own
  // level, so the fall is given back.
  const spaceDb = DEPTH_SPACE_DB + 20 * DEPTH_SPACE_CURVE * Math.log10(depth) - levelDb
  const weave = Math.sin((2 * Math.PI * down) / PAN_WEAVE_ROWS)
  return {
    depth: rounded(depth, 0.0001),
    levelDb: rounded(levelDb, 0.01),
    pan: rounded(DEPTH_PAN * Math.sqrt(depth) * weave, 0.001),
    lowpassHz: Math.round(DEPTH_NEAR_HZ * (DEPTH_FAR_HZ / DEPTH_NEAR_HZ) ** depth),
    spaceDb: spaceDb > SPACE_FLOOR_DB ? rounded(spaceDb, 0.01) : null,
  }
}

/** The middle of a stroke, in rows from the top of the field. */
export function strokeCentreRow(stroke: StrokeRows): number {
  return Math.max(0, stroke.row) + clampRows(stroke.rows) / 2
}

/** What its place on the field does to a stroke's sound. */
export function strokePlace(stroke: StrokeRows, amount: number = DEFAULT_DEPTH_AMOUNT): StrokePlace {
  return placeAt(strokeCentreRow(stroke), amount)
}
