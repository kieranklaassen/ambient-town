// How a length or a place on the loop reads to a person: in seconds. The
// piece is whole bars at a tempo underneath (`audio/tempo.ts`), and nothing
// on screen says so: a length is `32 s`, a place on the ruler `0:32`.
//
// Nothing here keeps a length: each is worked out from the tempo and the bars
// it is handed, or from the field's live ones where it is handed none.

import { BEATS_PER_BAR, FIELD_BARS, MIN_BARS, TEMPO_BPM, barsLabel, beatSecAt, clampBars, loopLengthAt, maxBars } from '@/audio/tempo'

/** Seconds as a figure: whole when they are, to a tenth otherwise. "32", "49", "2.4". */
export function secondsFigure(sec: number): string {
  return String(Math.round(sec * 10) / 10)
}

/** Seconds beside a control: "32 s", "8.5 s". */
export function secondsShort(sec: number): string {
  return `${secondsFigure(sec)} s`
}

/** Seconds in a sentence: "32 seconds", "1 second", "8.5 seconds". */
export function secondsWords(sec: number): string {
  const figure = secondsFigure(sec)
  return figure === '1' ? '1 second' : `${figure} seconds`
}

/**
 * A place on the loop as a clock: "0:32", "12:05". With `decimals` the
 * seconds keep that many places ("0:02.5"), for marks nearer each other than
 * a second.
 */
export function clockText(sec: number, decimals = 0): string {
  const unit = 10 ** decimals
  const units = Math.max(0, Math.round(sec * unit))
  const minutes = Math.floor(units / (60 * unit))
  const rest = (units - minutes * 60 * unit) / unit
  return `${minutes}:${rest < 10 ? '0' : ''}${rest.toFixed(decimals)}`
}

/** One bar at `bpm`, in seconds: the step a piece's length moves by. */
export function barSecAt(bpm: number = TEMPO_BPM): number {
  return beatSecAt(bpm) * BEATS_PER_BAR
}

/** How long a piece of `bars` bars is at `bpm`, in seconds; the field's own where they are left out. */
export function pieceSec(bars: number = FIELD_BARS, bpm: number = TEMPO_BPM): number {
  return loopLengthAt(bpm, bars)
}

/** How long a piece of `bars` bars is, as a person reads it: in bars where the piece is read by tempo, in seconds otherwise. */
export function pieceWords(bars: number = FIELD_BARS, byTempo = false, bpm: number = TEMPO_BPM): string {
  return byTempo ? barsLabel(bars) : secondsWords(pieceSec(bars, bpm))
}

/** The step a piece's length moves by, as a person reads it: a bar, or what a bar comes to in seconds. */
export function barWords(byTempo = false, bpm: number = TEMPO_BPM): string {
  return byTempo ? barsLabel(1) : secondsShort(barSecAt(bpm))
}

/** The shortest and the longest a piece can be at `bpm`, in seconds. */
export function pieceSecRange(bpm: number = TEMPO_BPM): { min: number; max: number } {
  return { min: loopLengthAt(bpm, MIN_BARS), max: loopLengthAt(bpm, maxBars()) }
}

/**
 * A figure typed on a keyboard whose decimal key is a comma: "45,5" is 45.5.
 * A comma is read as the point only where the text has no point and one
 * comma; anything else is left as it was typed.
 */
export function commaAsPoint(text: string): string {
  return !text.includes('.') && text.split(',').length === 2 ? text.replace(',', '.') : text
}

/**
 * What the Length field keeps of what is typed into it: figures, a point, a
 * colon, and one comma where there is no point, which is then the decimal
 * mark. Commas beside a point, or several of them, go as any other sign does.
 */
export function lengthTyped(text: string): string {
  const kept = text.replace(/[^0-9.,:]/g, '')
  return kept.includes('.') || kept.split(',').length > 2 ? kept.replace(/,/g, '') : kept
}

/**
 * The seconds a typed length means: a number of seconds ("45", "48.9", or
 * "48,9" with a comma for the point) or a clock ("1:30"). NaN for anything
 * else, an empty field among them.
 */
export function typedSeconds(text: string): number {
  const typed = commaAsPoint(text.trim())
  const clock = /^(\d+):(\d{1,2}(?:\.\d*)?)$/.exec(typed)
  if (clock) return Number(clock[1]) * 60 + Number(clock[2])
  return /^(\d+\.?\d*|\.\d+)$/.test(typed) ? Number(typed) : Number.NaN
}

/** The whole bars nearest a length in seconds at `bpm`: what a piece takes when that length is asked of it. */
export function barsForSeconds(sec: number, bpm: number = TEMPO_BPM): number {
  return clampBars(sec / barSecAt(bpm))
}
