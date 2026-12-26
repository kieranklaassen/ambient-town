// What the router knows of the fingers on its notes (docs/fingers.md): the key a finger's own voice
// was struck at, and how far each sounding note is bent, pressed and slid. Pure: no React, no
// AudioContext.

import type { FingerAxis } from '@kieranklaassen/live-mix'
import { type KeyTuning, tuneKey } from '@kieranklaassen/live-mix/dsp'

/**
 * The first name of a note a finger plays as its own: past every key, every sung note and every note a
 * maker writes. The engine counts its fingers up from 1, and base and finger together are still a whole
 * number of 32 bits.
 */
export const FINGER_NOTE_BASE = 1_000_000_000

/** How a finger lies on a note: only the axes it has moved. */
export type Hand = Partial<Record<FingerAxis, number>>

/** A key bent this far, in semitones, is no longer the note of its key. */
const STILL_ITS_KEY = 0.5

const KEY_MAX = 127

/** Where a place between two keys sounds: on the line between what the tuning makes of either. */
function tunedPlace(place: number, tuning: KeyTuning): number {
  const at = Math.min(KEY_MAX, Math.max(0, place))
  const below = Math.floor(at)
  const low = tuneKey(below, tuning)
  return below === at ? low : low + (tuneKey(Math.min(KEY_MAX, below + 1), tuning) - low) * (at - below)
}

/**
 * How far a bend of so many keys moves the pitch: a finger that slides to the next key lands on that
 * key's note in the tuning, not on an equal step beside it. In equal temperament it is as it came.
 *
 * `struck` is the pitch the note sounds at unbent, where that is not what the tuning makes of its key now:
 * under By ear the chord has changed since, or the tuning was. The bend sets out from there and is on the
 * tuning's own line a key further on, so a note never jumps as a finger begins to move, and one that
 * settles is in tune.
 */
export function tunedBend(key: number, bend: number, tuning: KeyTuning, struck?: number): number {
  if (bend === 0) return 0
  const to = key + bend
  // Past the last key there is no tuning to follow: the rest of the way is as it came.
  const over = to - Math.min(KEY_MAX, Math.max(0, to))
  const from = tunedPlace(key, tuning)
  const off = struck === undefined ? 0 : struck - from
  return (tuning.tuning === 'equal' ? bend : tunedPlace(to, tuning) - from + over) - off * Math.min(1, Math.abs(bend))
}

export class FingerVoices {
  /** The key each finger's own voice was struck at. */
  private readonly keys = new Map<number, number>()
  private readonly hands = new Map<number, Hand>()

  begin(voice: number, key: number): void {
    this.keys.set(voice, key)
  }

  /** The key a finger's own voice was struck at; null for a note that is no finger's. */
  keyOf(voice: number): number | null {
    return this.keys.get(voice) ?? null
  }

  moved(note: number, axis: FingerAxis, value: number): void {
    this.hands.set(note, { ...this.hands.get(note), [axis]: value })
  }

  /** How the finger lies on a note, or lay on it last; undefined for one that was only struck. */
  handOf(note: number): Hand | undefined {
    return this.hands.get(note)
  }

  /** The fingers' own voices that still sound the note of this key. */
  on(key: number): number[] {
    return [...this.keys].filter(([voice, at]) => at === key && Math.abs(this.hands.get(voice)?.bend ?? 0) < STILL_ITS_KEY).map(([voice]) => voice)
  }

  /** The note has ended. True for a finger's own voice. */
  end(note: number): boolean {
    this.hands.delete(note)
    return this.keys.delete(note)
  }
}
