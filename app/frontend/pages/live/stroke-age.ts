// Strokes age. Each time the loop comes round, a stroke nobody has touched
// since the last time moves a step back through the room: down the field,
// so quieter, duller, off to a side and further into the room, as the depth
// has it (`paint-depth.ts`). At the back wall it has nowhere left to go and
// fades instead, until it is gone. Painting goes on at the front, and a
// piece left alone thins itself out, like a tape loop wearing down.
//
// How fast is the piece's own setting: rows a pass, 0 keeps every stroke
// where it was put. Every number is here; `arrangement.ts` writes a pass of
// age into the document, where no undo step is made of it.

import {
  ROOM_ROWS,
  STROKE_GAIN_MIN_DB,
  clampRows,
  clampStrokeGainDb,
  type SampleRegion,
} from './timeline-model'

/** How many rows a stroke sinks each time the loop comes round; 0 keeps it where it is. */
export const AGE_ROWS = [0, 1, 2, 4] as const
export type AgeRows = (typeof AGE_ROWS)[number]
/** A piece keeps its strokes until it is told to age them. */
export const DEFAULT_AGE_ROWS: AgeRows = 0
/**
 * What a stroke loses of its own level for every row the back wall keeps it
 * from sinking. Under the bottom of a stroke's level it is gone.
 */
export const AGE_FADE_DB_PER_ROW = 3

export function isAgeRows(value: unknown): value is AgeRows {
  return AGE_ROWS.includes(value as AgeRows)
}

/** The setting nearest to a number of rows: anything that is not one keeps the strokes. */
export function clampAgeRows(rows: number): AgeRows {
  if (!Number.isFinite(rows) || rows <= 0) return 0
  let nearest: AgeRows = AGE_ROWS[AGE_ROWS.length - 1]
  for (const step of AGE_ROWS) {
    if (Math.abs(step - rows) < Math.abs(nearest - rows)) nearest = step
  }
  return nearest
}

/** The lowest top row a stroke can have: resting on the back wall. */
export function wallRow(stroke: Pick<SampleRegion, 'rows'>): number {
  return ROOM_ROWS - clampRows(stroke.rows)
}

/**
 * A stroke one pass older at `rows` rows a pass: sunk as far as the room
 * lets it, and faded for the rows it could not sink. Null when it has aged
 * away.
 */
export function ageStroke(stroke: SampleRegion, rows: number): SampleRegion | null {
  if (!(rows > 0)) return stroke
  const sunk = Math.min(rows, Math.max(0, wallRow(stroke) - stroke.row))
  const held = rows - sunk
  if (held === 0) return { ...stroke, row: stroke.row + sunk }
  const gainDb = stroke.gainDb - held * AGE_FADE_DB_PER_ROW
  if (gainDb < STROKE_GAIN_MIN_DB) return null
  return { ...stroke, row: stroke.row + sunk, gainDb: clampStrokeGainDb(gainDb) }
}

export interface AgedStrokes {
  /** The strokes that are still on the field, in the order they were given. */
  strokes: SampleRegion[]
  /** The ids of the ones that aged away. */
  gone: string[]
}

/**
 * The strokes after each has grown `passesOf` passes older at `rows` rows a
 * pass, and the ones that aged away on the way.
 */
export function ageStrokesBy(
  strokes: readonly SampleRegion[],
  rows: number,
  passesOf: (stroke: SampleRegion) => number,
): AgedStrokes {
  const aged: AgedStrokes = { strokes: [], gone: [] }
  for (const stroke of strokes) {
    let next: SampleRegion | null = stroke
    for (let left = passesOf(stroke); left > 0 && next; left -= 1) {
      next = ageStroke(next, rows)
    }
    if (next) aged.strokes.push(next)
    else aged.gone.push(stroke.id)
  }
  return aged
}

/**
 * The strokes after the loop has come round `passes` times at `rows` rows a
 * pass. The ones in `touched` were painted or changed during the first of
 * those passes and sit that one out: what was just worked on stays in front.
 */
export function ageStrokes(
  strokes: readonly SampleRegion[],
  rows: number,
  touched: ReadonlySet<string> = new Set(),
  passes = 1,
): AgedStrokes {
  return ageStrokesBy(strokes, rows, (stroke) => passes - (touched.has(stroke.id) ? 1 : 0))
}

/** How many passes of the loop a stroke has left at `rows` rows a pass, or Infinity when strokes are kept. */
export function passesLeft(stroke: SampleRegion, rows: number): number {
  if (!(rows > 0)) return Infinity
  let next: SampleRegion | null = stroke
  let passes = 0
  while (next) {
    next = ageStroke(next, rows)
    passes += 1
  }
  return passes
}

// Counting the passes ---------------------------------------------------------------

/** The part of the library's transport the count reads. */
export interface PassTransport {
  readonly state: string
  readonly loop: { readonly enabled: boolean }
  readonly anchor: object | null
  position(): { iteration: number; finished: boolean }
}

/**
 * Counts the times the loop comes round while it plays on. A stop, a pause
 * or a move of the playhead starts the count again from where the timeline
 * then is: only the loop's own end coming round to its start is a pass.
 */
export class PassCounter {
  private run: object | number | null = null
  private iteration = 0

  /**
   * How many times the loop has come round since this was last read.
   *
   * `runPass` is the pass the timeline started or was moved on
   * (`LiveEngine.runPass`), which holds through a change of speed: that pins
   * the transport anew where it is, and a pass under a hand on the tape is a
   * pass all the same. Left out, the anchor stands for it and a change of
   * speed reads as a move.
   */
  read(transport: PassTransport, runPass?: number | null): number {
    const anchor = transport.anchor
    if (transport.state !== 'playing' || anchor === null || !transport.loop.enabled) {
      this.run = null
      return 0
    }
    const { iteration, finished } = transport.position()
    const run = runPass ?? anchor
    if (run !== this.run || finished) {
      // A run of its own: started, or put somewhere else.
      this.run = run
      this.iteration = iteration
      return 0
    }
    const passes = Math.max(0, iteration - this.iteration)
    this.iteration = iteration
    return passes
  }
}
