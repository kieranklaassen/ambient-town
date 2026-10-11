// The tempo of the field, and how many bars it is.
//
// The timeline is bars of four beats: sixteen of them until the piece is made
// longer or shorter (1 to 256). At 120 bpm sixteen bars are the 32 seconds
// the field always was, with a beat every half second; at another tempo the
// same bars take more or fewer seconds. Strokes keep their bar and beat when
// the tempo moves (their sound plays at its own speed and pitch, so only
// where they start changes), which is what lets the field stay in step with
// an Ableton Link session.
//
// A piece is read one of two ways (`TimeBase`). By time, which every piece is
// until it is told otherwise, the page says seconds and nothing of the bars
// underneath. By tempo, the page says bars and beats: the piece has a time
// signature, so a bar can be three beats or seven eighths, and what is placed
// lands on a grid that is drawn (`FieldGrid`). A beat is a quarter note
// either way, as the tempo counts it; a bar is as many of those as its
// signature comes to (`barBeatsOf`).
//
// The arrangement's document holds the tempo and the length
// (`arrangement-score.ts`). This module is the two as the rest of the app
// reads them: the bars, the loop length, the beat and the grid in seconds,
// right now. They are live bindings, so an `import { LOOP_LENGTH_SEC }`
// anywhere reads the current value each time it is used. What must not be
// done with them is keep one: a value captured when a module loads, or in a
// memo that names neither the tempo nor the length, goes stale.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

/** The tempo of a new arrangement, and of every arrangement saved before there was one. */
export const DEFAULT_BPM = 120
/** How slow and how fast the field goes: 96 seconds to 16 seconds of loop. */
export const MIN_BPM = 40
export const MAX_BPM = 240
/** How far apart two clicks of an encoder on the tempo may be and still be the one turn: an undo step for the whole of it. */
export const TEMPO_TURN_MS = 500
/** The beats in a bar of four four: what a bar is until a piece says another signature. */
export const DEFAULT_BAR_BEATS = 4
/** How many bars a new piece is, and every piece saved before it could be made longer. */
export const DEFAULT_BARS = 16
/** How short and how long a piece of four four can be made: one bar, and sixteen times the sixteen it starts at. */
export const MIN_BARS = 1
export const MAX_BARS = 256
/** The most beats a piece holds, whatever its bars are: what 256 bars of four come to. */
export const MAX_FIELD_BEATS = MAX_BARS * DEFAULT_BAR_BEATS

/** Seconds in the longest field at the slowest tempo: no time on the timeline is ever past this. */
export const MAX_LOOP_LENGTH_SEC = (MAX_FIELD_BEATS * 60) / MIN_BPM

/** How a piece is read: by `time`, in seconds, or by `bpm`, in bars and beats on a grid. */
export type TimeBase = 'time' | 'bpm'
export const TIME_BASES: readonly TimeBase[] = ['time', 'bpm']
export const DEFAULT_TIME_BASE: TimeBase = 'time'

/** A time signature: `beats` to the bar, each a `unit`th of a whole note. Three four is `{ beats: 3, unit: 4 }`. */
export interface TimeSignature {
  beats: number
  unit: number
}

export const DEFAULT_SIGNATURE: TimeSignature = { beats: 4, unit: 4 }
/** The notes a signature can count in: halves, quarters, eighths, sixteenths. */
export const SIGNATURE_UNITS: readonly number[] = [2, 4, 8, 16]
/** The most a signature counts to the bar. */
export const MAX_SIGNATURE_BEATS = 32
/** How short and how long a bar can be, in beats: one quarter note to four bars of four. */
export const MIN_BAR_BEATS = 1
export const MAX_BAR_BEATS = 16
/** The signatures a list offers; any other that `signatureFrom` takes can be typed. */
export const COMMON_SIGNATURES: readonly TimeSignature[] = [
  { beats: 2, unit: 4 },
  { beats: 3, unit: 4 },
  { beats: 4, unit: 4 },
  { beats: 5, unit: 4 },
  { beats: 6, unit: 4 },
  { beats: 7, unit: 4 },
  { beats: 6, unit: 8 },
  { beats: 7, unit: 8 },
  { beats: 9, unit: 8 },
  { beats: 12, unit: 8 },
]

/** How many beats (quarter notes) a bar of `signature` is: 4 for four four, 3 for three four and for six eight, 3.5 for seven eight. */
export function barBeatsOf(signature: TimeSignature): number {
  return (signature.beats * 4) / signature.unit
}

/** How many beats (quarter notes) one count of `signature` is: 1 in any time over four, a half over eight. */
export function unitBeatsOf(signature: TimeSignature): number {
  return 4 / signature.unit
}

/** Whether the field can be in `signature`: whole counts of a note it knows, and a bar neither too short nor too long. */
export function isSignature(signature: { beats: unknown; unit: unknown }): signature is TimeSignature {
  const { beats, unit } = signature
  if (typeof beats !== 'number' || typeof unit !== 'number') return false
  if (!Number.isInteger(beats) || beats < 1 || beats > MAX_SIGNATURE_BEATS || !SIGNATURE_UNITS.includes(unit)) return false
  const bar = (beats * 4) / unit
  return bar >= MIN_BAR_BEATS && bar <= MAX_BAR_BEATS
}

/** How a signature reads: "4/4", "6/8". */
export function signatureLabel(signature: TimeSignature): string {
  return `${signature.beats}/${signature.unit}`
}

/** The signature typed as "3/4" or "6 8"; null for anything the field cannot be in. */
export function signatureFrom(text: string): TimeSignature | null {
  const typed = /^\s*(\d{1,2})\s*(?:\/|\s)\s*(\d{1,2})\s*$/.exec(text)
  if (!typed) return null
  const signature = { beats: Number(typed[1]), unit: Number(typed[2]) }
  return isSignature(signature) ? signature : null
}

export function sameSignature(a: TimeSignature, b: TimeSignature): boolean {
  return a.beats === b.beats && a.unit === b.unit
}

/** Seconds in one beat at `bpm`. */
export function beatSecAt(bpm: number): number {
  return 60 / bpm
}

/** Seconds in a field of `bars` bars at `bpm`, each `barBeats` beats: the field's own bars where that is left out. */
export function loopLengthAt(bpm: number, bars: number, barBeats: number = BEATS_PER_BAR): number {
  return (bars * barBeats * 60) / bpm
}

/** The most bars of `barBeats` beats a piece can be: 256 of four, 341 of three. */
export function maxBars(barBeats: number = BEATS_PER_BAR): number {
  return Math.max(MIN_BARS, Math.floor(MAX_FIELD_BEATS / barBeats + 1e-9))
}

/** A length the field can take: whole bars, inside its range. */
export function clampBars(bars: number, barBeats: number = BEATS_PER_BAR): number {
  if (!Number.isFinite(bars)) return DEFAULT_BARS
  return Math.min(maxBars(barBeats), Math.max(MIN_BARS, Math.round(bars)))
}

/** How a length reads: "1 bar", "16 bars". */
export function barsLabel(bars: number): string {
  return bars === 1 ? '1 bar' : `${bars} bars`
}

/** How far apart two taps may be and still be of one tempo: a slower one starts over. */
export const TAP_GAP_MS = 2000
/** How many taps a tapped tempo is worked out from: the last few, so it follows a hand that changes its mind. */
const TAPS_KEPT = 5

/**
 * A tempo tapped in: the taps kept once one more comes at `nowMs`, and the
 * tempo they come to, a whole number of beats a minute inside the field's
 * range. Null for the first tap, which says nothing yet.
 */
export function tappedTempo(taps: readonly number[], nowMs: number): { taps: number[]; bpm: number | null } {
  const last = taps[taps.length - 1]
  const run = last !== undefined && nowMs - last <= TAP_GAP_MS && nowMs > last ? taps : []
  const kept = [...run, nowMs].slice(-TAPS_KEPT)
  if (kept.length < 2) return { taps: kept, bpm: null }
  const beatMs = (kept[kept.length - 1] - kept[0]) / (kept.length - 1)
  return { taps: kept, bpm: Math.min(MAX_BPM, Math.max(MIN_BPM, Math.round(60000 / beatMs))) }
}

/** A tempo the field can take: inside its range, to a hundredth of a beat a minute. */
export function clampBpm(bpm: number): number {
  if (!Number.isFinite(bpm)) return DEFAULT_BPM
  return Math.round(Math.min(MAX_BPM, Math.max(MIN_BPM, bpm)) * 100) / 100
}

/** How a tempo reads: "120", "98.5", "132.25". */
export function bpmLabel(bpm: number): string {
  return String(Math.round(bpm * 100) / 100)
}

/**
 * The grid of a piece read by tempo: how far apart its lines are, and whether
 * what is placed lands on them. A view of the piece, not part of it: it is
 * kept beside the zoom (`pages/live/field-grid.ts`), and a piece read by time
 * has none.
 */
export interface FieldGrid {
  step: GridStep
  /** Three lines in the room of two: an eighth's grid becomes eighth triplets. Bars are left whole. */
  triplet: boolean
  /** Off, the lines stay and nothing lands on them. */
  snap: boolean
}

/** The steps a grid can have, widest first, as Ableton Live's fixed grid has them. */
export const GRID_STEPS = ['8 bars', '4 bars', '2 bars', '1 bar', '1/2', '1/4', '1/8', '1/16', '1/32'] as const
export type GridStep = (typeof GRID_STEPS)[number]

/** The grid a piece has before it is given one: a line on every count of its signature. */
export function defaultGrid(signature: TimeSignature = DEFAULT_SIGNATURE): FieldGrid {
  const step = `1/${signature.unit}` as GridStep
  return { step: GRID_STEPS.includes(step) ? step : '1/4', triplet: false, snap: true }
}

/** How many beats (quarter notes) apart the lines of `grid` are, in bars of `barBeats`. */
export function gridBeatsOf(grid: FieldGrid, barBeats: number = BEATS_PER_BAR): number {
  const bars = /^(\d+) bars?$/.exec(grid.step)
  if (bars) return Number(bars[1]) * barBeats
  const note = 4 / Number(grid.step.slice(2))
  return grid.triplet ? (note * 2) / 3 : note
}

/** How a grid reads: "1/16", "1/8T", "2 bars". */
export function gridLabel(grid: FieldGrid): string {
  return grid.triplet && grid.step.startsWith('1/') ? `${grid.step}T` : grid.step
}

/** The next step of `grid`, narrower (`1`) or wider (`-1`); the grid itself at either end. */
export function gridStepped(grid: FieldGrid, direction: 1 | -1): FieldGrid {
  const at = GRID_STEPS.indexOf(grid.step) + direction
  return at < 0 || at >= GRID_STEPS.length ? grid : { ...grid, step: GRID_STEPS[at] }
}

/** The field's tempo, in beats a minute. */
export let TEMPO_BPM = DEFAULT_BPM
/** How the field is read: in seconds, or in bars and beats. */
export let TIME_BASE: TimeBase = DEFAULT_TIME_BASE
/** The field's time signature. */
export let SIGNATURE: TimeSignature = DEFAULT_SIGNATURE
/** How many beats (quarter notes) a bar of the field is: four, until the piece says another signature. */
export let BEATS_PER_BAR = DEFAULT_BAR_BEATS
/** How many bars the field is. */
export let FIELD_BARS = DEFAULT_BARS
export let FIELD_BEATS = FIELD_BARS * BEATS_PER_BAR
/** One beat, in seconds. */
export let BEAT_SEC = beatSecAt(DEFAULT_BPM)
/** The loop the timeline paints onto, in seconds: the field's bars at its tempo. */
export let LOOP_LENGTH_SEC = loopLengthAt(DEFAULT_BPM, DEFAULT_BARS)
/** The grid of a field read by tempo. Read by time the field has none, and strokes land on beats. */
export let FIELD_GRID: FieldGrid = defaultGrid()
/**
 * The step strokes land on: a beat while the field is read by time, the
 * grid's step while it is read by tempo. It is a step even while the snap is
 * off (`SNAP_ON`), for whoever moves by one.
 */
export let SNAP_SEC = BEAT_SEC
/** Whether what is placed lands on the step at all: always, read by time; as the grid says, read by tempo. */
export let SNAP_ON = true

const listeners = new Set<(bpm: number) => void>()
const timeListeners = new Set<() => void>()

/** The step in seconds, from what the field is now. */
function settleSnap(): void {
  const byTempo = TIME_BASE === 'bpm'
  SNAP_SEC = byTempo ? gridBeatsOf(FIELD_GRID, BEATS_PER_BAR) * BEAT_SEC : BEAT_SEC
  SNAP_ON = byTempo ? FIELD_GRID.snap : true
}

/**
 * Sets the tempo everything above is read at. The arrangement calls this as
 * its document's tempo changes; nothing else should, or the field and the
 * document disagree.
 */
export function setFieldTempo(bpm: number): void {
  const next = clampBpm(bpm)
  if (next === TEMPO_BPM) return
  TEMPO_BPM = next
  BEAT_SEC = beatSecAt(next)
  LOOP_LENGTH_SEC = loopLengthAt(next, FIELD_BARS)
  settleSnap()
  for (const listener of [...listeners]) listener(next)
}

/**
 * Sets how the field is read and what its bars are. The arrangement calls
 * this as its document's says so, ahead of the bars (`setFieldBars`), which
 * are counted in bars of this signature; nothing else should.
 */
export function setFieldTime(base: TimeBase, signature: TimeSignature): void {
  if (base === TIME_BASE && sameSignature(signature, SIGNATURE)) return
  TIME_BASE = base
  SIGNATURE = signature
  BEATS_PER_BAR = barBeatsOf(signature)
  FIELD_BEATS = FIELD_BARS * BEATS_PER_BAR
  LOOP_LENGTH_SEC = loopLengthAt(TEMPO_BPM, FIELD_BARS)
  settleSnap()
  for (const listener of [...timeListeners]) listener()
}

/** Sets the grid of a field read by tempo. The page calls this as the grid it keeps changes; nothing else should. */
export function setFieldGrid(grid: FieldGrid): void {
  if (grid.step === FIELD_GRID.step && grid.triplet === FIELD_GRID.triplet && grid.snap === FIELD_GRID.snap) return
  FIELD_GRID = grid
  settleSnap()
  for (const listener of [...timeListeners]) listener()
}

/** Called after the way the field is read, its signature or its grid changed. Returns the unsubscribe. */
export function onFieldTime(listener: () => void): () => void {
  timeListeners.add(listener)
  return () => {
    timeListeners.delete(listener)
  }
}

/**
 * Sets how many bars the field is read as. The arrangement calls this as its
 * document's length changes, an undo that brings another length back
 * included; nothing else should.
 */
export function setFieldBars(bars: number): void {
  const next = clampBars(bars)
  if (next === FIELD_BARS) return
  FIELD_BARS = next
  FIELD_BEATS = next * BEATS_PER_BAR
  LOOP_LENGTH_SEC = loopLengthAt(TEMPO_BPM, next)
}

/** A place on the field in bars and beats: the bar from 1, the count of the signature within it from 1, and what is left of that count as a part of it, 0 to 1. */
export interface BarPlace {
  bar: number
  beat: number
  part: number
}

/** Where a beat (a quarter note from the start) is, in bars of `signature`. */
export function barPlaceOf(beat: number, signature: TimeSignature = SIGNATURE): BarPlace {
  const barBeats = barBeatsOf(signature)
  const unit = unitBeatsOf(signature)
  // A hair under a line is on it: a place that came by way of seconds is not counted into the bar before.
  const at = Math.max(0, beat) + 1e-7
  const bar = Math.floor(at / barBeats)
  const within = (at - bar * barBeats) / unit
  const count = Math.floor(within)
  return { bar: bar + 1, beat: count + 1, part: Math.max(0, within - count - 1e-7 / unit) }
}

/** A place as a bar ruler writes it, sixteenths of a count last: "3.2.1". */
export function barPlaceLabel(beat: number, signature: TimeSignature = SIGNATURE): string {
  const place = barPlaceOf(beat, signature)
  return `${place.bar}.${place.beat}.${Math.min(3, Math.floor(place.part * 4 + 1e-6)) + 1}`
}

/** Called after the field's tempo changed. Returns the unsubscribe. */
export function onFieldTempo(listener: (bpm: number) => void): () => void {
  listeners.add(listener)
  return () => {
    listeners.delete(listener)
  }
}

/** The beat a time on the timeline is, at the field's tempo. */
export function beatOf(sec: number): number {
  return sec / BEAT_SEC
}

/** The time on the timeline a beat is, at the field's tempo. */
export function secOfBeat(beat: number): number {
  return beat * BEAT_SEC
}

/** Beats to nine places: a stroke's place survives the trip to seconds and back without dust. */
export function roundBeat(beat: number): number {
  return Math.round(beat * 1e9) / 1e9
}
