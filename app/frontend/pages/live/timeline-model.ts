import { LOOP_LENGTH_SEC, SNAP_SEC } from '@/audio/tempo'

/**
 * The loop's length and the grid's step, in seconds at the field's tempo:
 * the piece's bars, and one beat. Live values (`audio/tempo.ts`): read them where
 * they are used, never keep one.
 */
export { LOOP_LENGTH_SEC, SNAP_SEC }
export const PLACEHOLDER_DURATION_SEC = 2

/**
 * The field is a room of this many rows, front to back, whatever the height
 * of the pane it is shown in: the rows are drawn as tall as fits them all.
 * A stroke is a whole number of rows tall.
 */
export const ROOM_ROWS = 24
/** Height of one row before the pane has been measured, and in a pane 480 px tall. */
export const ROW_PX = 20
/** A row is never drawn thinner than this: a stroke one row tall can still be taken hold of. */
export const MIN_ROW_PX = 6
/** The brush size a new stroke gets: two rows plays the sample at its own level. */
export const DEFAULT_STROKE_ROWS = 2
export const MAX_STROKE_ROWS = 4
/** How far a stroke's own level goes, in dB: down to nearly gone, and a little over the sample's level. */
export const STROKE_GAIN_MIN_DB = -36
export const STROKE_GAIN_MAX_DB = 6

/** One level-automation breakpoint: how far along the stroke (0..1) and how loud (0..1). */
export type AutomationPoint = readonly [t: number, value: number]

/**
 * A slice of a decoded sample placed on the timeline — an Ableton-style clip.
 *
 * `startSec` is where it sits on the timeline, `offsetSec` is where playback
 * enters the source, and `durationSec` is the audible length (not the source
 * length). `sourceDurationSec` stays null until the sample has been decoded,
 * which is what tells the edit helpers whether the source bounds are known.
 * A stroke longer than what is left of its source repeats it.
 *
 * A `reversed` stroke plays the sound backwards, and its `offsetSec` counts
 * into the sound as it plays, from the source's end: every edit (trim, erase,
 * repeat) then means on a reversed stroke what it means on a forward one.
 *
 * `row` and `rows` place it on the paint field: the top row and the brush
 * size, which is also how loud it plays (`strokeGainDb`). `gainDb` is the
 * stroke's own level on top of that, set by the line across it.
 */
export interface SampleRegion {
  id: string
  sampleId: number
  name: string
  url: string
  startSec: number
  durationSec: number
  offsetSec: number
  sourceDurationSec: number | null
  fadeInSec: number
  fadeOutSec: number
  row: number
  rows: number
  /** The stroke's own level in dB, added to what its size and its place give; 0 leaves them as they are. */
  gainDb: number
  /** A muted stroke stays on the field and is left out of playback. */
  muted: boolean
  /** Plays the sound backwards. */
  reversed: boolean
  /**
   * How likely the stroke is to sound on a pass of the loop, 0 to 1; 1 is
   * every pass. Which passes they are is drawn from the piece's seed
   * (`audio/passes.ts`), so they are the same every time.
   */
  chance: number
  /** Level automation across the stroke, ordered by position; empty plays it flat. */
  automation: readonly AutomationPoint[]
  /** Painted to a length: decoding the sample later keeps it instead of taking the whole source. */
  fixedLength: boolean
  /**
   * The variant of its sound the stroke plays, by the variant's own sample id
   * (`audio/factory-sounds.ts`): the same recipe played a little differently,
   * decided when the stroke was laid and kept with it. Absent on a stroke
   * that plays the sound as it is listed.
   */
  variant?: number
  /**
   * The chords it takes in turn, pass after pass (`stroke-chords.ts`). Absent
   * on a stroke that stays on the chord its sound, or its variant, is on.
   */
  chords?: StrokeChords
}

/** The chords of a stroke, as it keeps them (`stroke-chords.ts`). */
export interface StrokeChords {
  /** Each chord in turn, as steps along the key from the sound's own: −3 to 3, one or more. */
  steps: readonly number[]
  /** How many passes of the stroke's lane a chord lasts: a whole number from 1. */
  every: number
}

export function clampTime(sec: number, loopLengthSec: number): number {
  if (loopLengthSec <= 0) return 0
  const wrapped = sec % loopLengthSec
  return wrapped < 0 ? wrapped + loopLengthSec : wrapped
}

export function xToTime(x: number, width: number, loopLengthSec: number): number {
  if (width <= 0) return 0
  const ratio = Math.min(Math.max(x / width, 0), 1)
  return ratio * loopLengthSec
}

export function timeToX(timeSec: number, width: number, loopLengthSec: number): number {
  if (loopLengthSec <= 0 || width <= 0) return 0
  return (clampTime(timeSec, loopLengthSec) / loopLengthSec) * width
}

export function createRegionId(): string {
  if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') {
    return `region-${crypto.randomUUID()}`
  }
  return `region-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 10)}`
}

export function createSampleRegion(input: {
  sampleId: number
  name: string
  url: string
  startSec: number
  durationSec?: number
  sourceDurationSec?: number
  id?: string
  row?: number
  rows?: number
  fixedLength?: boolean
}): SampleRegion {
  const sourceDurationSec = input.sourceDurationSec ?? null
  return {
    id: input.id ?? createRegionId(),
    sampleId: input.sampleId,
    name: input.name,
    url: input.url,
    startSec: Math.max(0, input.startSec),
    durationSec: input.durationSec ?? sourceDurationSec ?? PLACEHOLDER_DURATION_SEC,
    offsetSec: 0,
    sourceDurationSec,
    fadeInSec: 0,
    fadeOutSec: 0,
    row: clampRow(input.row ?? 0, input.rows ?? DEFAULT_STROKE_ROWS),
    rows: clampRows(input.rows ?? DEFAULT_STROKE_ROWS),
    gainDb: 0,
    muted: false,
    reversed: false,
    chance: 1,
    automation: [],
    fixedLength: input.fixedLength ?? false,
  }
}

export function clampRows(rows: number): number {
  return Math.min(MAX_STROKE_ROWS, Math.max(1, Math.round(rows)))
}

/** The top row of a stroke `rows` tall, kept whole inside the room. */
export function clampRow(row: number, rows: number): number {
  if (!Number.isFinite(row)) return 0
  return Math.min(ROOM_ROWS - clampRows(rows), Math.max(0, Math.round(row)))
}

/**
 * How tall a row is drawn when the room is fitted into a pane `heightPx`
 * tall: whole pixels, so the grid's lines stay sharp. What is left over
 * (under a row's worth for every row) stays empty under the field.
 */
export function rowPxFor(heightPx: number): number {
  if (!(heightPx > 0)) return ROW_PX
  return Math.max(MIN_ROW_PX, Math.floor(heightPx / ROOM_ROWS))
}

/** A stroke's own level kept inside its range, to a tenth of a dB; anything that is not a number is 0. */
export function clampStrokeGainDb(gainDb: number): number {
  if (!Number.isFinite(gainDb)) return 0
  const kept = Math.min(STROKE_GAIN_MAX_DB, Math.max(STROKE_GAIN_MIN_DB, gainDb))
  // No float dust, and no negative zero.
  return Math.round(kept * 10) / 10 || 0
}

/**
 * The grid step of a drag: Alt lets go of the grid for the length of the
 * press, and so does Cmd, which is the key for it on a Mac in Ableton Live.
 */
export function dragSnapSec(event: { altKey: boolean; metaKey?: boolean }): number {
  return event.altKey || event.metaKey ? 0 : SNAP_SEC
}

/** Rounds to the snap grid; `stepSec` of 0 leaves the time free. */
export function snapSec(sec: number, stepSec: number = SNAP_SEC): number {
  if (stepSec <= 0) return sec
  return Math.round(sec / stepSec) * stepSec
}

export function advancePlayhead(
  playheadSec: number,
  deltaSec: number,
  loopLengthSec: number = LOOP_LENGTH_SEC,
): number {
  return clampTime(playheadSec + deltaSec, loopLengthSec)
}
