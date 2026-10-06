import { SCALES, type ScaleLock } from './play-tools'

// Answer the piece: a short call sounds, then the same length of silence is
// left for an answer. This is the call made by rule from the key and the
// chord that sounds, and the sums of the rounds. Pure: no Web Audio.

/** A note of a call or of an answer: its pitch, and where it lies in the phrase in seconds. */
export interface PhraseNote {
  note: number
  atSec: number
  durationSec: number
}

/** How many beats a call may be, and the one it is at first. */
export const ANSWER_BEATS = [2, 4, 8] as const
export type AnswerBeats = (typeof ANSWER_BEATS)[number]
export const DEFAULT_ANSWER_BEATS: AnswerBeats = 4

/**
 * The shapes a call takes, one a round, in turn: each a walk over the notes
 * of the chord (0 its root, 1 its third, 2 its fifth, 3 the root above), with
 * how many of the phrase's equal steps each note takes. The steps of a shape
 * always come to eight.
 */
export const CALL_SHAPES: readonly (readonly (readonly [tone: number, steps: number])[])[] = [
  [[0, 2], [1, 2], [2, 4]],
  [[2, 2], [1, 2], [0, 4]],
  [[0, 1], [2, 1], [1, 2], [3, 4]],
  [[3, 3], [2, 1], [0, 4]],
  [[1, 2], [2, 2], [3, 1], [2, 3]],
  [[0, 3], [2, 3], [1, 2]],
]
const SHAPE_STEPS = 8
/** How much of its steps a note sounds for: the rest is air before the next. */
const NOTE_FILL = 0.9
/** The lowest note a call's chord may stand on: G3. A call sits in the middle of the keys. */
const CALL_FLOOR = 55

const stepsOf = (lock: ScaleLock): readonly number[] => SCALES.find((entry) => entry.id === lock.scale)?.steps ?? SCALES[0].steps

/** The note `degree` scale steps above the key's root at or over `CALL_FLOOR`; past the scale's end it goes on an octave up. */
export function scaleNote(lock: ScaleLock, degree: number): number {
  const steps = stepsOf(lock)
  let base = lock.root
  while (base < CALL_FLOOR) base += 12
  const octave = Math.floor(degree / steps.length)
  const index = ((degree % steps.length) + steps.length) % steps.length
  return base + 12 * octave + steps[index]!
}

/** The four notes a call walks over: the chord on `degree` of the key, as every other note of the scale from there. */
export function chordTones(lock: ScaleLock, degree: number): [number, number, number, number] {
  const size = stepsOf(lock).length
  // A chord on a high degree comes down so that the call stays in the middle.
  const from = degree >= 4 ? degree - size : degree
  return [scaleNote(lock, from), scaleNote(lock, from + 2), scaleNote(lock, from + 4), scaleNote(lock, from + size)]
}

/**
 * The call of a round, made by rule: the notes of the chord on `degree` of
 * the key (0 is the key's own chord), walked in the round's shape over
 * `lengthSec`. The same key, chord and round always give the same call.
 */
export function callFromKey(lock: ScaleLock, degree: number, round: number, lengthSec: number): PhraseNote[] {
  const tones = chordTones(lock, degree)
  const shape = CALL_SHAPES[((round % CALL_SHAPES.length) + CALL_SHAPES.length) % CALL_SHAPES.length]!
  const stepSec = lengthSec / SHAPE_STEPS
  let at = 0
  return shape.map(([tone, steps]) => {
    const note = { note: tones[tone]!, atSec: at * stepSec, durationSec: steps * stepSec * NOTE_FILL }
    at += steps
    return note
  })
}

/**
 * An answer made ready to be the next call: the notes that began within
 * `lengthSec`, from the first of them, none running past the end. Empty when
 * nothing was played, and then the call stays as it was.
 */
export function answerAsCall(heard: readonly PhraseNote[], lengthSec: number): PhraseNote[] {
  const within = heard.filter((note) => note.atSec >= 0 && note.atSec < lengthSec).sort((a, b) => a.atSec - b.atSec)
  const first = within[0]?.atSec ?? 0
  return within.map((note) => {
    const atSec = note.atSec - first
    return { note: note.note, atSec, durationSec: Math.max(0.05, Math.min(note.durationSec, lengthSec - atSec)) }
  })
}

/** A stretch of the timeline. */
export interface Stretch {
  startSec: number
  durationSec: number
}

/** A stretch as it lies in a loop: one piece, or two where it runs past the end and comes round. */
export function inLoop(stretch: Stretch, loopSec: number | null): Stretch[] {
  if (loopSec === null || !(loopSec > 0)) return [stretch]
  const startSec = ((stretch.startSec % loopSec) + loopSec) % loopSec
  const durationSec = Math.min(stretch.durationSec, loopSec)
  if (startSec + durationSec <= loopSec + 1e-9) return [{ startSec, durationSec }]
  return [
    { startSec, durationSec: loopSec - startSec },
    { startSec: 0, durationSec: startSec + durationSec - loopSec },
  ]
}

/** Whether a stretch meets any of the others. */
export function meets(stretch: Stretch, others: readonly Stretch[]): boolean {
  const end = stretch.startSec + stretch.durationSec
  return others.some((other) => stretch.startSec < other.startSec + other.durationSec && other.startSec < end)
}
