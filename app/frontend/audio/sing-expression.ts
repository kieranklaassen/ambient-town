// What a voice does besides its notes: how loud it is and which vowel it
// shapes, each as a value from 0 to 1 that follows the voice smoothly. They
// are what Sing moves a knob by, the way a hand moves a mod wheel, and how
// loud a sung note plays.
//
// Loudness is measured against the voice itself, not against the full scale
// of the input: a microphone on a desk and one at the lips are 20 dB apart,
// and both should reach from soft to loud. The loudest the voice has been
// lately is the top, and what is sung is placed in the 30 dB under it.
//
// Pure: no Web Audio, no clock. Windows are counted, and the caller says how
// long one is.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import { hzToBark, vowelPosition, type Formants } from './vowel'

/** How far under the loudest the voice has been the softest still counts, in dB. */
export const LOUD_RANGE_DB = 30
/**
 * The lowest the top is ever taken to be, in dB of full scale (RMS), and
 * where it stands before anything has been sung: the first notes of a voice
 * count as loud, and the range opens under them as it is heard.
 */
export const LOUD_TOP_MIN_DB = -36
/** How fast the top comes up to a louder voice, and how slowly it comes down again while the voice is softer. */
export const LOUD_TOP_RISE_SEC = 0.25
export const LOUD_TOP_FALL_DB_PER_SEC = 0.3
/** How fast the loudness follows the voice up, and down. */
export const LOUD_ATTACK_SEC = 0.01
export const LOUD_RELEASE_SEC = 0.15
/** How much softer than a full note the softest sung note plays with the dynamics all the way up, in dB. */
export const DYNAMICS_RANGE_DB = 24

/** How many of the last readings of the vowel the middle is taken of: one reading may sit badly on its harmonics. */
export const VOWEL_MIDDLE_OF = 5
/** How fast the vowel's place follows the mouth. */
export const VOWEL_SMOOTH_SEC = 0.07

const decibels = (level: number) => 20 * Math.log10(Math.max(level, 1e-9))
/** How far a value goes towards what it follows in one step, for a time it should take. */
const share = (stepSec: number, overSec: number) => 1 - Math.exp(-stepSec / Math.max(1e-6, overSec))

/** Follows how loud a voice is, a window at a time. */
export class LoudnessFollower {
  private level = 0
  private topDb = LOUD_TOP_MIN_DB
  private valueNow = 0

  /**
   * `stepSec` is how far apart the windows are; `gate` the level (RMS) under
   * which there is no voice at all.
   */
  constructor(
    private readonly stepSec: number,
    private readonly gate: number,
  ) {}

  /** The loudness now, 0 for no voice to 1 for as loud as it has been. */
  get value(): number {
    return this.valueNow
  }

  /** The level the voice counts as loudest, in dB of full scale. */
  get top(): number {
    return this.topDb
  }

  /** The next window's level (RMS, 0..1): answers the loudness now. */
  push(rms: number): number {
    const { stepSec } = this
    // A window that is no number (a device that hands over a broken block) is silence: taken as it came it
    // would make the level no number for good, and the loudness with it.
    const heard = Number.isFinite(rms) ? Math.max(0, rms) : 0
    this.level += (heard - this.level) * share(stepSec, heard > this.level ? LOUD_ATTACK_SEC : LOUD_RELEASE_SEC)
    if (this.level < this.gate) {
      this.valueNow = 0
      return 0
    }
    const db = decibels(this.level)
    if (db > this.topDb) this.topDb += (db - this.topDb) * share(stepSec, LOUD_TOP_RISE_SEC)
    else this.topDb = Math.max(LOUD_TOP_MIN_DB, db, this.topDb - LOUD_TOP_FALL_DB_PER_SEC * stepSec)
    // A quiet microphone has less than the whole range over its gate: what it has is the range.
    const bottom = Math.max(this.topDb - LOUD_RANGE_DB, decibels(this.gate))
    this.valueNow = this.topDb - bottom > 1e-6 ? Math.max(0, Math.min(1, (db - bottom) / (this.topDb - bottom))) : 1
    return this.valueNow
  }

  /** The voice is no longer listened to: the loudness falls to nothing, and the top is kept. */
  silence(): void {
    this.level = 0
    this.valueNow = 0
  }
}

/**
 * The level a sung note plays at, as a share of a key press's: 1 for a note
 * as loud as the voice gets, less for a softer one. `amount` is how much the
 * loudness counts, 0 (every note the same) to 1 (the softest 24 dB down).
 * The curve is the one a key's velocity is turned into level by: the square
 * of a line from the softest to 1.
 */
export function dynamicsShare(loudness: number, amount: number): number {
  const depth = Math.max(0, Math.min(1, amount))
  if (depth === 0) return 1
  const floor = Math.pow(10, (-DYNAMICS_RANGE_DB * depth) / 40)
  const at = floor + (1 - floor) * Math.max(0, Math.min(1, loudness))
  return at * at
}

function middleOf(values: readonly number[]): number {
  const sorted = [...values].sort((a, b) => a - b)
  const middle = sorted.length >> 1
  return sorted.length % 2 === 1 ? sorted[middle]! : (sorted[middle - 1]! + sorted[middle]!) / 2
}

const barkToHz = (bark: number) => (1960 * (bark + 0.53)) / (26.28 - bark)

/** Follows which vowel a voice shapes, a reading at a time. */
export class VowelFollower {
  private readonly first: number[] = []
  private readonly second: number[] = []
  private steady: Formants | null = null
  private place: number | null = null

  /** `stepSec` is how far apart the readings are. */
  constructor(private readonly stepSec: number) {}

  /** The sound of the mouth now: the middle of its last readings. Null before any, and after `silence`. */
  get formants(): Formants | null {
    return this.steady
  }

  /** The next reading of the formants. A window with none is not pushed: the vowel holds where it was. */
  push(formants: Formants): void {
    this.first.push(hzToBark(formants.f1))
    this.second.push(hzToBark(formants.f2))
    if (this.first.length > VOWEL_MIDDLE_OF) {
      this.first.shift()
      this.second.shift()
    }
    this.steady = { f1: barkToHz(middleOf(this.first)), f2: barkToHz(middleOf(this.second)) }
  }

  /**
   * Where the mouth stands between two vowels, 0 to 1, following it over a
   * moment; null before anything was read. Called once for each reading.
   */
  between(from: Formants, to: Formants): number | null {
    if (!this.steady) return this.place
    const at = vowelPosition(this.steady, from, to)
    this.place = this.place === null ? at : this.place + (at - this.place) * share(this.stepSec, VOWEL_SMOOTH_SEC)
    return this.place
  }

  /** The place it was last said to have, without moving it. */
  get position(): number | null {
    return this.place
  }

  /** A breath: the next vowel is read afresh, and the place holds until it is. */
  breath(): void {
    this.first.length = 0
    this.second.length = 0
    this.steady = null
  }

  /** Nothing is listened to any more: what was read is forgotten. */
  silence(): void {
    this.breath()
    this.place = null
  }
}

/** How long a vowel has to be held, steady, before Learn takes it for an end. */
export const LEARN_HOLD_SEC = 0.4
/** How close together its readings have to stay over that time, in Bark. */
export const LEARN_STEADY_BARK = 0.6
/** How far the second vowel has to be from the first, in Bark: two ends that are the same sound move nothing. */
export const LEARN_APART_BARK = 1
/** How long Learn waits for each vowel before it gives up. */
export const LEARN_WAIT_SEC = 10

/** What Learn is waiting for, and what it has. */
export type LearnStep = 'from' | 'to' | 'done' | 'gave-up'

/**
 * Learns the two ends of the vowel from the voice itself: sing one and hold
 * it, then the other. Handed the sound of the mouth as it is read, a moment
 * at a time, it says when each end is known. Hands-free: nothing is pressed
 * between the two.
 */
export class VowelLearner {
  private stepNow: LearnStep = 'from'
  private readonly lately: Formants[] = []
  private waited = 0
  private fromEnd: Formants | null = null
  private toEnd: Formants | null = null

  /** `stepSec` is how far apart the readings it is handed are. */
  constructor(private readonly stepSec: number) {}

  get step(): LearnStep {
    return this.stepNow
  }

  /** The two ends, as far as they are known. */
  get ends(): { from: Formants | null; to: Formants | null } {
    return { from: this.fromEnd, to: this.toEnd }
  }

  /** The sound of the mouth now, or null while no vowel is sung. Answers the step it is at after it. */
  push(formants: Formants | null): LearnStep {
    if (this.stepNow === 'done' || this.stepNow === 'gave-up') return this.stepNow
    this.waited += this.stepSec
    if (this.waited > LEARN_WAIT_SEC) {
      this.stepNow = 'gave-up'
      return this.stepNow
    }
    const { lately } = this
    if (!formants) {
      lately.length = 0
      return this.stepNow
    }
    lately.push(formants)
    const needed = Math.max(2, Math.round(LEARN_HOLD_SEC / this.stepSec))
    if (lately.length > needed) lately.shift()
    if (lately.length < needed) return this.stepNow
    const middle: Formants = {
      f1: barkToHz(middleOf(lately.map((one) => hzToBark(one.f1)))),
      f2: barkToHz(middleOf(lately.map((one) => hzToBark(one.f2)))),
    }
    const apart = (a: Formants, b: Formants) => Math.hypot(hzToBark(a.f1) - hzToBark(b.f1), hzToBark(a.f2) - hzToBark(b.f2))
    if (lately.some((one) => apart(one, middle) > LEARN_STEADY_BARK)) return this.stepNow
    if (this.stepNow === 'from') {
      this.fromEnd = middle
      this.stepNow = 'to'
      this.waited = 0
      lately.length = 0
      return this.stepNow
    }
    // The same vowel still: the other one has not been sung yet.
    if (apart(middle, this.fromEnd!) < LEARN_APART_BARK) return this.stepNow
    this.toEnd = middle
    this.stepNow = 'done'
    return this.stepNow
  }
}
