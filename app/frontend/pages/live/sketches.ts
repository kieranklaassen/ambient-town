// Sketches: a sound drawn before it exists. With the Sketch tool, or with
// the sketch key held under Paint or Select, a drag across the field draws
// where a sound should be: from where it starts to where it ends, and up and
// down for how loud it is along the way. The sketch then asks what it should
// sound like. The words go to the agent, which makes that sound and puts it
// in the sketch: the sketch becomes a stroke of the new sound, with the line
// that was drawn as its level.
//
// A sketch is held beside the arrangement and not in it, as a proposal is: it
// does not sound, it is not saved and it is no undo step. Filled, it is a
// stroke like any other, under the id the sketch had, and that is one step.
//
// The rules are pure, so the gesture is testable without a DOM.

import type { GeneratedKind } from '@kieranklaassen/live-mix/dsp'

import { BEATS_PER_BAR, beatSecAt, roundBeat } from '@/audio/tempo'

import type { PaintedSpan } from './paint-tools'
import { thinned } from './pen-input'
import {
  MAX_STROKE_ROWS,
  ROOM_ROWS,
  ROW_PX,
  clampRow,
  createRegionId,
  createSampleRegion,
  type AutomationPoint,
  type SampleRegion,
} from './timeline-model'

/** A sketch is never drawn thinner than this: there is a line to see in it. */
export const SKETCH_MIN_ROWS = 2
/** A drag that stays within this many px of one height is a level line: its hand was not drawing one. */
export const SKETCH_FLAT_PX = 6
/** How many level points a sketch keeps at most. */
export const SKETCH_LEVEL_POINTS = 16
/** How many sketches an agent can have the field hold at once. What the person draws is never turned away. */
export const MAX_SKETCHES = 16
/** What a sketch may be told in words, in characters. */
export const SKETCH_WORDS_MAX = 200
/** How long a sketch is when it is clicked and not dragged, in beats: one bar. */
export const SKETCH_CLICK_BEATS = BEATS_PER_BAR
/** Who drew a sketch that came from the pointer. */
export const SKETCH_BY_PERSON = 'You'

/**
 * Where a sketch stands. `asking`: its question is open. `waiting`: it has
 * its words and is in line. `making`: its sound is being made. `failed`:
 * nothing came of it, and it asks again with the words kept.
 */
export type SketchState = 'asking' | 'waiting' | 'making' | 'failed'

/** What a drag draws: a span of the loop, the rows it takes, and its level along the way. */
export interface DrawnSketch {
  startSec: number
  durationSec: number
  row: number
  rows: number
  /** The line that was drawn, as a stroke's level line: empty is level throughout. */
  levels: readonly AutomationPoint[]
}

export interface Sketch extends DrawnSketch {
  /** The id the stroke has once the sketch is filled. */
  id: string
  /** What it should sound like, as far as anyone has said. */
  words: string
  state: SketchState
  /** While it is made, how far that is; failed, why. */
  note: string | null
  /** Who drew it, as the person knows them: "You", "Claude Code". */
  by: string
  at: number
}

/** What the page draws from; a new object on every change. */
export interface SketchesSnapshot {
  open: readonly Sketch[]
}

const EMPTY: SketchesSnapshot = { open: [] }

export class Sketches {
  private current: SketchesSnapshot = EMPTY
  private readonly listeners = new Set<() => void>()

  get snapshot(): SketchesSnapshot {
    return this.current
  }

  onChange(listener: () => void): () => void {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  /** How many more sketches the field takes from an agent. */
  get room(): number {
    return Math.max(0, MAX_SKETCHES - this.current.open.length)
  }

  find(id: string): Sketch | null {
    return this.current.open.find((sketch) => sketch.id === id) ?? null
  }

  /**
   * Puts a sketch on the field with its question open; null when the field
   * holds as many as it takes from an agent. The person's own is always taken:
   * a drawing that vanished on letting go would say nothing of why.
   */
  add(drawn: DrawnSketch, by: string = SKETCH_BY_PERSON, words = ''): Sketch | null {
    if (by !== SKETCH_BY_PERSON && this.room <= 0) return null
    const sketch: Sketch = {
      ...drawn,
      id: createRegionId(),
      words: words.trim().slice(0, SKETCH_WORDS_MAX),
      state: 'asking',
      note: null,
      by,
      at: Date.now(),
    }
    this.set({ open: [...this.current.open, sketch] })
    return sketch
  }

  /** The question was answered: the sketch has its words and is in line. False when it is not asking. */
  ask(id: string, words: string): boolean {
    const sketch = this.find(id)
    if (!sketch || (sketch.state !== 'asking' && sketch.state !== 'failed')) return false
    this.change(id, { words: words.trim().slice(0, SKETCH_WORDS_MAX), state: 'waiting', note: null })
    return true
  }

  /** Its sound is being made; `note` is how far that is, in a few words. */
  making(id: string, note: string): void {
    const sketch = this.find(id)
    if (!sketch || (sketch.state === 'making' && sketch.note === note)) return
    this.change(id, { state: 'making', note })
  }

  /** Nothing came of it: it asks again, with the words it had. */
  failed(id: string, why: string): void {
    if (this.find(id)) this.change(id, { state: 'failed', note: why })
  }

  /** Stopped before anything was made: its question is open again, the words kept. */
  back(id: string): void {
    const sketch = this.find(id)
    if (sketch && sketch.state !== 'asking') this.change(id, { state: 'asking', note: null })
  }

  /** Takes sketches off the field and hands them back: filled, or let go. */
  take(ids: Iterable<string>): Sketch[] {
    const named = new Set(ids)
    const taken = this.current.open.filter((sketch) => named.has(sketch.id))
    if (taken.length > 0) this.set({ open: this.current.open.filter((sketch) => !named.has(sketch.id)) })
    return taken
  }

  /** The field's tempo changed: a sketch keeps its beats, start and length, as it was drawn on them. */
  tempoChanged(fromBpm: number, toBpm: number): void {
    if (fromBpm === toBpm || this.current.open.length === 0) return
    const from = beatSecAt(fromBpm)
    const to = beatSecAt(toBpm)
    this.set({
      open: this.current.open.map((sketch) => ({
        ...sketch,
        startSec: roundBeat(sketch.startSec / from) * to,
        durationSec: roundBeat(sketch.durationSec / from) * to,
      })),
    })
  }

  private change(id: string, change: Partial<Sketch>): void {
    this.set({ open: this.current.open.map((sketch) => (sketch.id === id ? { ...sketch, ...change } : sketch)) })
  }

  private set(next: SketchesSnapshot): void {
    this.current = next
    for (const listener of [...this.listeners]) listener()
  }
}

// The drawing ------------------------------------------------------------------

/** Where the pointer was along a sketch as it was drawn: its height on the field at each step along the loop. */
export interface SketchTrace {
  stepSec: number
  samples: Map<number, number>
  /** The step the pointer was at last. */
  last?: number
  /** The step the drag began at. */
  first?: number
}

export function createSketchTrace(stepSec: number): SketchTrace {
  return { stepSec: stepSec > 0 ? stepSec : 0.01, samples: new Map() }
}

/** The pointer was at `sec`, `yPx` down the field; going back over a place draws it again. */
export function traceSketch(trace: SketchTrace, sec: number, yPx: number): void {
  if (!Number.isFinite(sec) || !Number.isFinite(yPx)) return
  const step = Math.round(sec / trace.stepSec)
  // A fast pointer is seen at a few places only: what it passed over between them is drawn again too,
  // so nothing of an earlier pass is left standing among what this one draws.
  const from = trace.last ?? step
  for (let passed = Math.min(from, step) + 1; passed < Math.max(from, step); passed += 1) trace.samples.delete(passed)
  // The sketch runs from where the drag began to where the pointer is. Further out is where it had
  // been and came back from: left standing, the place it turned at would end the line and top the box.
  const first = (trace.first ??= step)
  const low = Math.min(first, step)
  const high = Math.max(first, step)
  if (from < low || from > high) {
    for (const drawn of trace.samples.keys()) if (drawn < low || drawn > high) trace.samples.delete(drawn)
  }
  trace.samples.set(step, yPx)
  trace.last = step
}

const unit = (value: number) => Math.min(1, Math.max(0, value))
/** How far a drawn point may lie off the line between its neighbours and be dropped, as a share of full level; and the most, when there are too many. */
const LEVEL_SLACK = 0.03
const LEVEL_SLACK_MOST = 0.12

/**
 * The sketch a drag draws over `span`. The line that was drawn is its level
 * line: the box fits itself around the line, two to four rows tall, the
 * highest point of the line is the sound at its full level and the foot of
 * the box is silence. A drag that keeps to one height is a sound that keeps
 * to one level, on the rows the paint tool would have put it.
 */
export function drawnSketch(trace: SketchTrace, span: PaintedSpan, rowPx: number = ROW_PX): DrawnSketch {
  const endSec = span.startSec + span.durationSec
  const traced = [...trace.samples.entries()]
    .map(([step, y]) => ({ sec: step * trace.stepSec, y }))
    .sort((a, b) => a.sec - b.sec)
  // Of what lies outside the span only where the pointer is now counts: the span was snapped around it,
  // and anywhere further out is where the pointer had been and came back from, however fast, which is not
  // in the sketch. What was drawn inside it has the last word at its ends.
  const lastSec = trace.last === undefined ? null : trace.last * trace.stepSec
  const inside = ({ sec }: { sec: number }) => sec >= span.startSec && sec <= endSec
  const along = [...traced.filter((point) => !inside(point) && point.sec === lastSec), ...traced.filter(inside)]
  // What lies outside the span was drawn before it was snapped: it counts at the span's nearer end.
  const points = along.map(({ sec, y }) => ({
    t: span.durationSec > 0 ? unit((Math.min(endSec, Math.max(span.startSec, sec)) - span.startSec) / span.durationSec) : 0,
    y,
  }))
  const heights = points.map((point) => point.y)
  const top = heights.length > 0 ? Math.min(...heights) : 0
  const foot = heights.length > 0 ? Math.max(...heights) : 0
  if (points.length < 2 || foot - top < SKETCH_FLAT_PX) {
    // Around the pointer, as the brush is: the middle of what was drawn is the middle of the box.
    const middle = Math.floor((top + foot) / 2 / rowPx)
    return { ...span, row: clampRow(middle - Math.floor((SKETCH_MIN_ROWS - 1) / 2), SKETCH_MIN_ROWS), rows: SKETCH_MIN_ROWS, levels: [] }
  }
  const topRow = Math.min(ROOM_ROWS - 1, Math.max(0, Math.floor(top / rowPx)))
  const footRow = Math.min(ROOM_ROWS - 1, Math.max(0, Math.floor(foot / rowPx)))
  const rows = Math.min(MAX_STROKE_ROWS, Math.max(SKETCH_MIN_ROWS, footRow - topRow + 1))
  const row = clampRow(topRow, rows)
  const silentPx = (row + rows) * rowPx
  const range = Math.max(1, silentPx - top)
  const levelOf = (y: number) => Math.round(unit(1 - (y - top) / range) * 100) / 100
  // One point for each place along the loop, the last one drawn there.
  const byPlace = new Map<number, number>()
  for (const point of points) byPlace.set(Math.round(point.t * 1000) / 1000, levelOf(point.y))
  const line = [...byPlace.entries()].sort((a, b) => a[0] - b[0]).map(([t, value]): AutomationPoint => [t, value])
  if (line.length < 2) return { ...span, row, rows, levels: [] }
  // The line runs from the sketch's start to its end, however the ends were snapped.
  line[0] = [0, line[0][1]]
  line[line.length - 1] = [1, line[line.length - 1][1]]
  // What a straight line between its neighbours already draws is dropped, a little more freely while there are too many.
  let levels = thinned(line, LEVEL_SLACK)
  for (let slack = LEVEL_SLACK * 1.5; levels.length > SKETCH_LEVEL_POINTS && slack <= LEVEL_SLACK_MOST; slack *= 1.5) {
    levels = thinned(line, slack)
  }
  // A line with more turns than it may keep points is read at even steps: it still wavers, a little more coarsely.
  if (levels.length > SKETCH_LEVEL_POINTS) {
    levels = Array.from({ length: SKETCH_LEVEL_POINTS }, (_, index): AutomationPoint => {
      const t = Math.round((index / (SKETCH_LEVEL_POINTS - 1)) * 1000) / 1000
      return [t, Math.round(levelAt(line, t) * 100) / 100]
    })
  }
  return { ...span, row, rows, levels }
}

/** The level of a line at a place along it, 0 to 1: straight between its points, and level past its ends. */
export function levelAt(levels: readonly AutomationPoint[], t: number): number {
  if (levels.length === 0) return 1
  if (t <= levels[0][0]) return levels[0][1]
  for (let index = 1; index < levels.length; index += 1) {
    const [t1, v1] = levels[index]
    if (t > t1) continue
    const [t0, v0] = levels[index - 1]
    return t1 === t0 ? v1 : v0 + ((v1 - v0) * (t - t0)) / (t1 - t0)
  }
  return levels[levels.length - 1][1]
}

/** The first `share` of a level line, drawn over the whole of a shorter stroke. */
export function levelsCut(levels: readonly AutomationPoint[], share: number): AutomationPoint[] {
  if (levels.length === 0 || share >= 1) return [...levels]
  if (share <= 0) return []
  const kept = levels.filter(([t]) => t < share).map(([t, value]): AutomationPoint => [Math.round((t / share) * 1000) / 1000, value])
  return [...kept, [1, Math.round(levelAt(levels, share) * 100) / 100]]
}

/**
 * A sketch as it stands on the field while the piece is `loopSec` long: cut
 * at the end of the piece, with the part of its line that was drawn before
 * it, or null when it starts at the end or past it. As with a stroke, a
 * shorter piece loses nothing of it: made longer again, the piece has the
 * sketch as it was drawn.
 */
export function sketchOnField<T extends DrawnSketch>(sketch: T, loopSec: number): T | null {
  const room = loopSec - sketch.startSec
  if (room <= 1e-6) return null
  if (sketch.durationSec <= room + 1e-6) return sketch
  return { ...sketch, durationSec: room, levels: levelsCut(sketch.levels, room / sketch.durationSec) }
}

/** How far a level has to move for a line to be said to move: a quarter of the way. */
const SHAPE_STEP = 0.25

/**
 * A level line in a word or two, as the question reads it back and the agent
 * is told it: "steady", "swells", "fades", "swells and fades", "dips", "wavers".
 */
export function sketchShape(levels: readonly AutomationPoint[]): string {
  if (levels.length < 2) return 'steady'
  const values = levels.map(([, value]) => value)
  const first = values[0]
  const last = values[values.length - 1]
  const high = Math.max(...values)
  const low = Math.min(...values)
  if (high - low < SHAPE_STEP) return 'steady'
  // Turns: how often the line changes direction by more than a step.
  let turns = 0
  let direction = 0
  let from = first
  for (const value of values.slice(1)) {
    const moved = value - from
    if (Math.abs(moved) < SHAPE_STEP) continue
    const next = Math.sign(moved)
    if (direction !== 0 && next !== direction) turns += 1
    direction = next
    from = value
  }
  if (turns >= 2) return 'wavers'
  const rises = high - first >= SHAPE_STEP
  const falls = high - last >= SHAPE_STEP
  if (rises && falls) return 'swells and fades'
  if (first - low >= SHAPE_STEP && last - low >= SHAPE_STEP) return 'dips'
  if (rises) return 'swells'
  return falls ? 'fades' : 'wavers'
}

/**
 * A length in bars and beats, as the agent is told it: "2 bars", "1 bar 2
 * beats", "3 beats", "half a beat". A person reads the same length in
 * seconds (`secondsShort`).
 */
export function sketchLength(durationSec: number, bpm: number): string {
  const beats = Math.round((durationSec / beatSecAt(bpm)) * 100) / 100
  if (beats < 1) return beats === 0.5 ? 'half a beat' : `${beats} of a beat`
  const whole = Math.floor(beats + 1e-6)
  const bars = Math.floor(whole / BEATS_PER_BAR)
  const rest = Math.round((beats - bars * BEATS_PER_BAR) * 100) / 100
  const barWords = bars === 0 ? '' : bars === 1 ? '1 bar' : `${bars} bars`
  const beatWords = rest === 0 ? '' : rest === 1 ? '1 beat' : `${rest} beats`
  return [barWords, beatWords].filter(Boolean).join(' ')
}

/** Where a time on the loop is, in bars and beats, as the agent is told it: "bar 3", "bar 3 beat 2". */
export function sketchPlace(startSec: number, bpm: number): string {
  const beat = Math.round((startSec / beatSecAt(bpm)) * 100) / 100
  const bar = Math.floor(beat / BEATS_PER_BAR) + 1
  const within = Math.round((beat - (bar - 1) * BEATS_PER_BAR) * 100) / 100
  return within === 0 ? `bar ${bar}` : `bar ${bar} beat ${within + 1}`
}

// What the words ask for, where no model reads them ------------------------------------

/** The words each kind of generated sound is asked for by, where there is no model to read them. */
const KIND_WORDS: readonly (readonly [GeneratedKind, readonly string[]])[] = [
  ['oneshot', ['hit', 'bell', 'bowl', 'pluck', 'piano', 'note', 'chime', 'ping', 'strike', 'gong', 'drop', 'knock', 'click', 'stab']],
  ['melodic', ['phrase', 'melody', 'melodic', 'line', 'tune', 'motif', 'arp', 'notes', 'sequence', 'figure', 'riff']],
  ['texture', ['texture', 'wind', 'rain', 'noise', 'air', 'grain', 'grains', 'cloud', 'water', 'sea', 'ocean', 'hiss', 'crackle', 'weather', 'breath', 'storm', 'static', 'dust', 'shimmer']],
  ['drone', ['drone', 'hum', 'bass', 'low', 'sub', 'deep', 'tone', 'rumble', 'organ']],
  ['pad', ['pad', 'warm', 'soft', 'strings', 'string', 'choir', 'swell', 'chord', 'lush', 'wash', 'glow', 'haze']],
]

/** The first kind one of these words names, in the order above. */
function kindNamed(said: readonly string[]): GeneratedKind | undefined {
  return KIND_WORDS.find(([, names]) => said.some((word) => names.includes(word)))?.[0]
}

/**
 * The kind of generated sound a sketch gets where no model reads its words:
 * the first kind one of the words names, or else what its shape suggests. A
 * short one that starts at its loudest is a hit, a line that wavers a phrase,
 * a long level one a drone, and anything else a pad.
 */
export function sketchKind(words: string, sketch: DrawnSketch, bpm: number): GeneratedKind {
  // Whole words in any script: a part of one names nothing.
  const said = words.toLowerCase().match(/[\p{L}\p{M}]+/gu) ?? []
  // Where no word names a kind as it stands, one in the plural names what it does in the singular: "bells".
  const named = kindNamed(said) ?? kindNamed(said.filter((word) => word.endsWith('s')).map((word) => word.slice(0, -1)))
  if (named) return named
  const beats = sketch.durationSec / beatSecAt(bpm)
  const shape = sketchShape(sketch.levels)
  if (shape === 'wavers') return 'melodic'
  if (beats <= 2 && (shape === 'steady' || shape === 'fades')) return 'oneshot'
  if (beats >= 4 * BEATS_PER_BAR && shape === 'steady') return 'drone'
  return 'pad'
}

// Filling ------------------------------------------------------------------------

/** The sound a sketch is filled with, as far as the stroke needs it. */
export interface SketchSound {
  id: number
  name: string
  url: string
  /** One pass of it, when that is known. */
  durationSec?: number
  /** It ends, and does not come round: a stroke longer than it would play it again from the start. */
  ends?: boolean
}

/**
 * The stroke a sketch is once `sound` fills it: where it was drawn, as long
 * as it was drawn, with the line that was drawn as its level. A sound that
 * ends before the sketch does is not played twice: the stroke ends with it,
 * and keeps the part of the line that was drawn over it.
 */
export function sketchStroke(sketch: Sketch, sound: SketchSound): SampleRegion {
  const short = sound.ends === true && sound.durationSec !== undefined && sound.durationSec < sketch.durationSec
  const durationSec = short ? (sound.durationSec as number) : sketch.durationSec
  return {
    ...createSampleRegion({
      id: sketch.id,
      sampleId: sound.id,
      name: sound.name,
      url: sound.url,
      startSec: sketch.startSec,
      durationSec,
      sourceDurationSec: sound.durationSec,
      row: sketch.row,
      rows: sketch.rows,
      fixedLength: true,
    }),
    automation: short ? levelsCut(sketch.levels, durationSec / sketch.durationSec) : [...sketch.levels],
  }
}
