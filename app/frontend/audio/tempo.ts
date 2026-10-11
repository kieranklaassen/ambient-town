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
export const BEATS_PER_BAR = 4
/** How many bars a new piece is, and every piece saved before it could be made longer. */
export const DEFAULT_BARS = 16
/** How short and how long a piece can be made: one bar, and sixteen times the sixteen it starts at. */
export const MIN_BARS = 1
export const MAX_BARS = 256

/** Seconds in the longest field at the slowest tempo: no time on the timeline is ever past this. */
export const MAX_LOOP_LENGTH_SEC = (MAX_BARS * BEATS_PER_BAR * 60) / MIN_BPM

/** Seconds in one beat at `bpm`. */
export function beatSecAt(bpm: number): number {
  return 60 / bpm
}

/** Seconds in a field of `bars` bars at `bpm`. */
export function loopLengthAt(bpm: number, bars: number): number {
  return (bars * BEATS_PER_BAR * 60) / bpm
}

/** A length the field can take: whole bars, inside its range. */
export function clampBars(bars: number): number {
  if (!Number.isFinite(bars)) return DEFAULT_BARS
  return Math.min(MAX_BARS, Math.max(MIN_BARS, Math.round(bars)))
}

/** How a length reads: "1 bar", "16 bars". */
export function barsLabel(bars: number): string {
  return bars === 1 ? '1 bar' : `${bars} bars`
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

/** The field's tempo, in beats a minute. */
export let TEMPO_BPM = DEFAULT_BPM
/** How many bars the field is. */
export let FIELD_BARS = DEFAULT_BARS
export let FIELD_BEATS = FIELD_BARS * BEATS_PER_BAR
/** One beat, in seconds. */
export let BEAT_SEC = beatSecAt(DEFAULT_BPM)
/** The loop the timeline paints onto, in seconds: the field's bars at its tempo. */
export let LOOP_LENGTH_SEC = loopLengthAt(DEFAULT_BPM, DEFAULT_BARS)
/** Strokes land on beats unless the snap is held off. */
export let SNAP_SEC = BEAT_SEC

const listeners = new Set<(bpm: number) => void>()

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
  SNAP_SEC = BEAT_SEC
  for (const listener of [...listeners]) listener(next)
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
