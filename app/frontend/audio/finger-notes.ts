// What a finger did on a note, beside the notes the app keeps (docs/fingers.md): the lines of a note
// that sounds, written as they come; a stretch of them, for a note that is cut; and lines read back from
// where they were saved. The lines themselves are the engine's (`NoteFingers`).

import {
  FINGER_AXES,
  FINGER_BEND_MAX,
  type FingerAxis,
  type FingerPoint,
  type NoteFingers,
  fingersAtTempo,
  thinFingers,
} from '@kieranklaassen/live-mix'

/** After a pause longer than this the old value is written once more, or the line would drift all through it. */
const STILL_SEC = 0.03
const JUST_BEFORE_SEC = 0.005
/** A line is thinned in place each time it gets this long: a hand sends some hundreds of points a second. */
const THIN_AT = 512
/** The most points a saved line may have on one axis: more were never thinned, or are not from here. */
export const FINGER_POINTS_MAX = 2000

/** The lines of one note while it sounds. */
export class FingerLines {
  private lines: Partial<Record<FingerAxis, FingerPoint[]>> = {}
  private readonly thinAt: Partial<Record<FingerAxis, number>> = {}
  private thinned: NoteFingers | null = null

  add(axis: FingerAxis, value: number, atSec: number): void {
    this.thinned = null
    const line = (this.lines[axis] ??= [])
    const last = line[line.length - 1]
    if (last && atSec - last[0] > STILL_SEC) line.push([atSec - JUST_BEFORE_SEC, last[1]])
    line.push([Math.max(0, atSec), value])
    if (line.length < (this.thinAt[axis] ?? THIN_AT)) return
    const kept = [...(thinFingers({ [axis]: line })[axis] ?? [])]
    this.lines[axis] = kept
    this.thinAt[axis] = kept.length + THIN_AT
  }

  /** The lines so far, thinned to the points that say them; undefined where the finger only struck. */
  get(): NoteFingers | undefined {
    this.thinned ??= thinFingers(this.lines)
    return kept(this.thinned)
  }
}

const kept = (fingers: NoteFingers): NoteFingers | undefined => (Object.keys(fingers).length > 0 ? fingers : undefined)

/** The value of a line at a moment; undefined before its first point, where the axis is at rest. */
export function fingerAt(points: readonly FingerPoint[] | undefined, atSec: number): number | undefined {
  if (!points || points.length === 0 || atSec < points[0]![0]) return undefined
  const after = points.findIndex(([at]) => at > atSec)
  if (after === -1) return points[points.length - 1]![1]
  const [from, value] = points[after - 1]!
  const [to, next] = points[after]!
  return value + ((next - value) * (atSec - from)) / (to - from)
}

/** The lines of a note from `fromSec` up to `toSec` of it, timed from there: what is left of a note that is cut. */
export function cutFingers(fingers: NoteFingers | undefined, fromSec: number, toSec = Infinity): NoteFingers | undefined {
  if (!fingers) return undefined
  if (fromSec <= 0 && toSec === Infinity) return fingers
  const cut: Partial<Record<FingerAxis, FingerPoint[]>> = {}
  for (const axis of FINGER_AXES) {
    const points = fingers[axis]
    const begin = fingerAt(points, fromSec)
    const inside = (points ?? []).filter(([at]) => at > fromSec && at < toSec).map(([at, value]): FingerPoint => [at - fromSec, value])
    if (begin !== undefined) inside.unshift([0, begin])
    const last = points?.[points.length - 1]
    if (last && last[0] >= toSec && inside.length > 0) inside.push([toSec - fromSec, fingerAt(points, toSec)!])
    if (inside.length > 0) cut[axis] = inside
  }
  return kept(cut)
}

/** The lines of a note drawn over `ratio` times as long. */
export const stretchedFingers = (fingers: NoteFingers | undefined, ratio: number): NoteFingers | undefined =>
  fingers && ratio !== 1 ? fingersAtTempo(fingers, ratio) : fingers

const LIMITS: Readonly<Record<FingerAxis, readonly [number, number]>> = {
  bend: [-FINGER_BEND_MAX, FINGER_BEND_MAX],
  press: [0, 1],
  slide: [0, 1],
}

/**
 * The lines of a note as they were saved, or as a tool was handed them: what is no line is left out, a
 * value past its axis is brought to the end of it, and every line is in the order of time.
 */
export function fingersFrom(value: unknown): NoteFingers | undefined {
  if (typeof value !== 'object' || value === null) return undefined
  const lines: Partial<Record<FingerAxis, FingerPoint[]>> = {}
  for (const axis of FINGER_AXES) {
    const points = (value as Record<string, unknown>)[axis]
    if (!Array.isArray(points)) continue
    const [least, most] = LIMITS[axis]
    const read = points
      .slice(0, FINGER_POINTS_MAX)
      .filter(
        (point): point is [number, number] =>
          Array.isArray(point) && point.length === 2 && point.every((part) => typeof part === 'number' && Number.isFinite(part)) && point[0] >= 0,
      )
      .map(([atSec, at]): FingerPoint => [atSec, Math.min(most, Math.max(least, at))])
      .sort((a, b) => a[0] - b[0])
    if (read.length > 0) lines[axis] = read
  }
  return kept(lines)
}

/** Whether what a stored note has for its fingers is lines at all: a sound with anything else in it is not one of ours. */
export function areFingers(value: unknown): value is NoteFingers {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) return false
  return Object.values(value).every(
    (points) =>
      Array.isArray(points) &&
      points.length <= FINGER_POINTS_MAX &&
      points.every((point) => Array.isArray(point) && point.length === 2 && point.every((part) => typeof part === 'number' && Number.isFinite(part))),
  )
}

/** Two notes' lines that are the same. */
export const sameFingers = (a: NoteFingers | undefined, b: NoteFingers | undefined): boolean =>
  a === b || JSON.stringify(inAxes(a)) === JSON.stringify(inAxes(b))

const inAxes = (fingers: NoteFingers | undefined) => (fingers ? FINGER_AXES.map((axis) => fingers[axis] ?? null) : null)
