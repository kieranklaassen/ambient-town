import { BEATS_PER_BAR, BEAT_SEC, LOOP_LENGTH_SEC, SNAP_ON, SNAP_SEC, TIME_BASE } from '@/audio/tempo'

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
export const MIN_ROW_PX = 5
/** The brush size a new stroke gets: two rows plays the sample at its own level. */
export const DEFAULT_STROKE_ROWS = 2
export const MAX_STROKE_ROWS = 4
/** How far a stroke's own level goes, in dB: down to nearly gone, and a little over the sample's level. */
export const STROKE_GAIN_MIN_DB = -36
export const STROKE_GAIN_MAX_DB = 6

/** One level-automation breakpoint: how far along the stroke (0..1) and how loud (0..1). */
export type AutomationPoint = readonly [t: number, value: number]

/**
 * A slice of a decoded sample placed on the timeline: a clip.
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
  /**
   * How far into its first repeat the stroke begins, in seconds of the sound
   * as it plays: the piece after a cut that fell inside a repeat, which goes
   * on from the cut and comes round to `offsetSec`, the top of what the
   * stroke repeats. Only a stroke that repeats its sound has one
   * (`settledPhase`); absent on a stroke that begins at the top.
   */
  phaseSec?: number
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
  /**
   * The counted pass of its lane the stroke stays on, 0 the first
   * (`stroke-passes.ts`): it plays what that pass plays on every pass, and
   * sounds on every pass. Absent on a stroke that moves from pass to pass,
   * and on one that has nothing to move: no chords to take in turn, no way
   * that has it play different passes, and no chance.
   */
  stay?: number
  /**
   * The way its sound is played (`stroke-ways.ts`): a few different passes
   * of notes, taken in an order. Absent on a stroke that plays the same
   * notes on every pass.
   */
  way?: StrokeWay
}

/** The orders a way's different passes are played in, by the library's ids (`stroke-ways.ts`). */
export type WayOrder = 'in-turn' | 'dealt' | 'mostly-stays' | 'grows'

/** The way a stroke plays its sound, as it keeps it (`stroke-ways.ts`). */
export interface StrokeWay {
  /** The way, by its id in the library's table. */
  id: string
  /** What the way draws from: the piece's seed when the way was set, kept from then on. */
  seed: number
  /** How far the way goes, in whole per cent, 0 to 100: what that changes is the way's to say. */
  far: number
  /** The order its different passes come in. */
  order: WayOrder
  /** How many passes of the stroke's lane each place of the order lasts: a whole number from 1. */
  holds: number
  /** How many different passes the way gave when it was set: 2 to 8. */
  takes: number
  /** The order the way itself plays them in, as pass numbers from 0, as it was given then. */
  round: readonly number[]
}

/** The chords of a stroke, as it keeps them (`stroke-chords.ts`). */
export interface StrokeChords {
  /** Each chord in turn, as steps along the key from the sound's own: −3 to 3, one or more. */
  steps: readonly number[]
  /** How many passes of the stroke's lane a chord lasts: a whole number from 1. */
  every: number
}

/** Whether a stroke takes chords in turn: it has more than one, so what it plays moves from pass to pass. */
export function takesTurns(stroke: Pick<SampleRegion, 'chords'>): boolean {
  return (stroke.chords?.steps.length ?? 0) > 1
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
 * (under a row's worth for every row) stays empty under the field. Where rows
 * are thin a pane one pixel short of their height is taken as tall enough: a
 * pixel off every row would be a sixth of every stroke.
 */
export function rowPxFor(heightPx: number): number {
  if (!(heightPx > 0)) return ROW_PX
  const thin = heightPx < ROOM_ROWS * (ROW_PX / 2)
  return Math.max(MIN_ROW_PX, Math.floor((heightPx + (thin ? 1 : 0)) / ROOM_ROWS))
}

/** A stroke's own level kept inside its range, to a tenth of a dB; anything that is not a number is 0. */
export function clampStrokeGainDb(gainDb: number): number {
  if (!Number.isFinite(gainDb)) return 0
  const kept = Math.min(STROKE_GAIN_MAX_DB, Math.max(STROKE_GAIN_MIN_DB, gainDb))
  // No float dust, and no negative zero.
  return Math.round(kept * 10) / 10 || 0
}

/**
 * The step what is placed lands on, or 0 where it lands nowhere: a piece read
 * by tempo can have its snap switched off (`audio/tempo.ts`). `SNAP_SEC` is
 * still a step then, for whoever moves by one.
 */
export function gridSec(): number {
  return SNAP_ON ? SNAP_SEC : 0
}

/**
 * The grid step of a drag: Alt lets go of the grid for the length of the
 * press, and so does Cmd, the usual key for it on a Mac.
 */
export function dragSnapSec(event: { altKey: boolean; metaKey?: boolean }): number {
  return event.altKey || event.metaKey ? 0 : gridSec()
}

/**
 * The bar the lines of a step start over at, in seconds, or 0 where they are
 * counted from the start of the piece. A step that goes into the bar a whole
 * number of times has a line on every bar line by itself, which is every step
 * in four four, and a step of bars is bars. One that does not (a half note in
 * three four, a quarter in seven eight) starts over at each bar, so a bar
 * line is always a line and the last step of a bar is the shorter one. Only
 * in a piece read by tempo: read by time it shows no bars, and lands on beats
 * counted from the start whatever signature it keeps underneath.
 */
export function gridBarSec(stepSec: number): number {
  if (TIME_BASE !== 'bpm') return 0
  const barSec = BEATS_PER_BAR * BEAT_SEC
  if (!(stepSec > 0) || !(stepSec < barSec)) return 0
  const fits = barSec / stepSec
  return Math.abs(fits - Math.round(fits)) < 1e-6 ? 0 : barSec
}

/** The lines either side of `sec` on a grid that starts over at each bar of `barSec`. */
function linesAround(sec: number, stepSec: number, barSec: number): { before: number; after: number } {
  const bar = Math.floor(sec / barSec + 1e-9) * barSec
  const within = Math.max(0, sec - bar)
  const before = Math.floor(within / stepSec + 1e-9) * stepSec
  return { before: bar + before, after: bar + Math.min(before + stepSec, barSec) }
}

/** Rounds to the snap grid; `stepSec` of 0 leaves the time free. */
export function snapSec(sec: number, stepSec: number = gridSec()): number {
  if (stepSec <= 0) return sec
  const barSec = gridBarSec(stepSec)
  if (barSec === 0) return Math.round(sec / stepSec) * stepSec
  const { before, after } = linesAround(sec, stepSec, barSec)
  return sec - before < after - sec ? before : after
}

/** How near a line a time counts as on it, in steps: a hair in a piece read by tempo, where a grid may be thirds; nothing read by time. */
function lineHairOf(): number {
  return TIME_BASE === 'bpm' ? 1e-9 : 0
}

/** The line of the snap grid at or before `sec`; `stepSec` of 0 leaves the time free. */
export function snapDownSec(sec: number, stepSec: number = gridSec()): number {
  if (stepSec <= 0) return sec
  const barSec = gridBarSec(stepSec)
  // A time a hair under a line is on it: a third of a beat is not a float. Read by time the sum is the one it was.
  if (barSec === 0) return Math.floor(sec / stepSec + lineHairOf()) * stepSec
  return linesAround(sec, stepSec, barSec).before
}

/** The line of the snap grid at or after `sec`; `stepSec` of 0 leaves the time free. */
export function snapUpSec(sec: number, stepSec: number = gridSec()): number {
  if (stepSec <= 0) return sec
  const barSec = gridBarSec(stepSec)
  if (barSec === 0) return Math.ceil(sec / stepSec - lineHairOf()) * stepSec
  const { before, after } = linesAround(sec, stepSec, barSec)
  return sec - before < 1e-9 ? before : after
}

/**
 * Whether a piece `loopLengthSec` long is whole steps of a grid counted from
 * its start: a beat always is, and so is every step of a bar or less in four
 * four. A step of several bars in a piece that is no multiple of them is not,
 * nor one that starts over at each bar: there the last line stands nearer the
 * end than a step, or the step is wider than the piece.
 */
export function gridFitsPiece(stepSec: number = gridSec(), loopLengthSec: number = LOOP_LENGTH_SEC): boolean {
  if (!(stepSec > 0) || gridBarSec(stepSec) !== 0) return false
  const steps = loopLengthSec / stepSec
  return steps >= 1 - 1e-6 && Math.abs(steps - Math.round(steps)) < 1e-6
}

/**
 * The last line of the grid inside a piece, which is the last place a thing
 * can start: a step before the end where the piece is whole steps, the start
 * of the piece where the step is wider than it.
 */
export function lastLineSec(stepSec: number = gridSec(), loopLengthSec: number = LOOP_LENGTH_SEC): number {
  if (stepSec <= 0) return loopLengthSec
  if (gridFitsPiece(stepSec, loopLengthSec)) return Math.max(0, loopLengthSec - stepSec)
  return Math.max(0, snapDownSec(loopLengthSec - 1e-6, stepSec))
}

/** The nearest line that is inside the piece: where a thing put or dropped starts. `stepSec` of 0 leaves the time free. */
export function snapInsideSec(sec: number, stepSec: number = gridSec(), loopLengthSec: number = LOOP_LENGTH_SEC): number {
  if (stepSec <= 0) return sec
  return Math.min(Math.max(0, snapSec(sec, stepSec)), lastLineSec(stepSec, loopLengthSec))
}

/**
 * Where a thing dropped starts. In a piece read by time it is the nearest
 * beat as it always was, the end of the piece being one (a caller that has
 * no room there says so, or pulls it back). On a grid it is the nearest line
 * inside the piece: a sound let go near the end of a wide grid would lie
 * wholly past it otherwise.
 */
export function snapDropSec(sec: number, stepSec: number = gridSec(), loopLengthSec: number = LOOP_LENGTH_SEC): number {
  if (stepSec <= 0) return sec
  // Read by time the piece is whole beats, unless it keeps a signature underneath that makes it otherwise.
  if (TIME_BASE !== 'bpm' && gridFitsPiece(stepSec, loopLengthSec)) return snapSec(sec, stepSec)
  return snapInsideSec(sec, stepSec, loopLengthSec)
}

/** The nearest line to where a thing ends, the end of the piece being one whatever the grid. `stepSec` of 0 leaves the time free. */
export function snapEndSec(sec: number, stepSec: number = gridSec(), loopLengthSec: number = LOOP_LENGTH_SEC): number {
  if (stepSec <= 0) return sec
  if (gridFitsPiece(stepSec, loopLengthSec)) return Math.min(snapSec(sec, stepSec), loopLengthSec)
  const before = Math.min(snapDownSec(sec, stepSec), loopLengthSec)
  const after = Math.min(snapUpSec(sec, stepSec), loopLengthSec)
  return sec - before < after - sec ? before : after
}

/** The shortest a thing laid on a grid is: the shortest stroke there is (`MIN_CLIP_SEC`). */
const SHORTEST_ON_GRID_SEC = 0.05

/**
 * How long a thing put at `startSec` for `durationSec` is on the grid: whole
 * steps, one at least. Where the grid starts over at each bar a length is no
 * whole number of steps: there its end is the nearest line, the next one at
 * least. The end of the piece cuts it either way, which is the caller's.
 */
export function snapLengthSec(startSec: number, durationSec: number, stepSec: number = gridSec()): number {
  if (stepSec <= 0) return durationSec
  if (gridBarSec(stepSec) === 0) return Math.max(stepSec, snapSec(durationSec, stepSec))
  // A start that is off the grid a hair before a line would make a sliver of it: the next line beyond that.
  const next = snapUpSec(startSec + SHORTEST_ON_GRID_SEC, stepSec)
  return Math.max(next, snapSec(startSec + durationSec, stepSec)) - startSec
}

/**
 * How far it is from the line at `lineSec` to the next: the step, or what is
 * left of the bar where the grid starts over there.
 */
export function stepAfterSec(lineSec: number, stepSec: number = gridSec()): number {
  if (stepSec <= 0) return 0
  const barSec = gridBarSec(stepSec)
  if (barSec === 0) return stepSec
  return linesAround(lineSec, stepSec, barSec).after - lineSec
}

/**
 * Where `sec` is one step on (`1`) or back (`-1`), for whoever moves by one:
 * the arrow keys. On the grid where there is one to land on, a step free of
 * it where the snap is off.
 */
export function steppedSec(sec: number, direction: 1 | -1): number {
  const stepSec = gridSec()
  const barSec = gridBarSec(stepSec)
  if (barSec === 0) return snapSec(sec + direction * SNAP_SEC)
  const { before, after } = linesAround(sec, stepSec, barSec)
  if (direction > 0) return after
  // From a line, the line before it; from between two, the one it has passed.
  return sec - before > 1e-9 ? before : linesAround(before - 1e-6, stepSec, barSec).before
}

/**
 * Where the playhead goes one step on or back: `steppedSec`, kept to the
 * lines a piece has, from its start to the last before its end.
 */
export function steppedInsideSec(sec: number, direction: 1 | -1, loopLengthSec: number = LOOP_LENGTH_SEC): number {
  const last = gridSec() > 0 ? lastLineSec(gridSec(), loopLengthSec) : loopLengthSec - SNAP_SEC
  return Math.min(Math.max(0, last), Math.max(0, steppedSec(sec, direction)))
}

export function advancePlayhead(
  playheadSec: number,
  deltaSec: number,
  loopLengthSec: number = LOOP_LENGTH_SEC,
): number {
  return clampTime(playheadSec + deltaSec, loopLengthSec)
}
