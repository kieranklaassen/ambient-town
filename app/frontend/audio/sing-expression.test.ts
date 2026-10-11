import { describe, expect, it } from 'vitest'

import {
  DYNAMICS_RANGE_DB,
  LOUD_RANGE_DB,
  LEARN_HOLD_SEC,
  LEARN_WAIT_SEC,
  LOUD_TOP_MIN_DB,
  LoudnessFollower,
  VowelFollower,
  VowelLearner,
  dynamicsShare,
} from './sing-expression'
import { VOWELS, vowelDistance, type Formants } from './vowel'

const STEP = 256 / 22050
const GATE = 0.005
const level = (db: number) => 10 ** (db / 20)

/** A follower that has heard `db` for `sec`. */
function heard(follower: LoudnessFollower, db: number, sec: number): number {
  let value = 0
  for (let at = 0; at < sec; at += STEP) value = follower.push(level(db))
  return value
}

describe('LoudnessFollower', () => {
  it('is 0 with no voice and under the gate', () => {
    const follower = new LoudnessFollower(STEP, GATE)
    expect(follower.value).toBe(0)
    expect(heard(follower, -60, 0.5)).toBe(0)
  })

  it('takes the first voice it hears for a loud one, whatever the microphone', () => {
    for (const db of [-34, -24, -12]) {
      const follower = new LoudnessFollower(STEP, GATE)
      expect(heard(follower, db, 1.5), `${db} dB`).toBeGreaterThan(0.95)
    }
  })

  it('places a softer voice under the loudest it has been: a third of the way down for 10 dB', () => {
    const follower = new LoudnessFollower(STEP, GATE)
    heard(follower, -12, 1.5)
    const soft = heard(follower, -22, 0.6)
    expect(soft).toBeGreaterThan(1 - 10 / LOUD_RANGE_DB - 0.05)
    expect(soft).toBeLessThan(1 - 10 / LOUD_RANGE_DB + 0.05)
  })

  it('is the same for a microphone 8 dB quieter', () => {
    const near = new LoudnessFollower(STEP, GATE)
    const far = new LoudnessFollower(STEP, GATE)
    heard(near, -6, 1.5)
    heard(far, -14, 1.5)
    expect(Math.abs(heard(near, -16, 0.6) - heard(far, -24, 0.6))).toBeLessThan(0.02)
  })

  it('takes a window that is no number for silence, and is a number again after it', () => {
    const follower = new LoudnessFollower(STEP, GATE)
    heard(follower, -12, 1.5)
    for (const broken of [Number.NaN, Number.POSITIVE_INFINITY, -1]) expect(Number.isFinite(follower.push(broken))).toBe(true)
    expect(heard(follower, -12, 0.5)).toBeGreaterThan(0.9)
  })

  it('goes up fast and comes down slower', () => {
    const follower = new LoudnessFollower(STEP, GATE)
    heard(follower, -12, 1.5)
    heard(follower, -30, 1)
    const before = follower.value
    const up = heard(follower, -12, 0.04)
    expect(up - before).toBeGreaterThan(0.5)
    const down = heard(follower, -30, 0.04)
    expect(up - down).toBeLessThan(0.3)
  })

  it('lets the top come down slowly while the voice stays softer, and never under its lowest', () => {
    const follower = new LoudnessFollower(STEP, GATE)
    heard(follower, -10, 1.5)
    const top = follower.top
    heard(follower, -30, 10)
    expect(follower.top).toBeLessThan(top - 2)
    expect(follower.top).toBeGreaterThan(top - 4)
    heard(follower, -44, 200)
    expect(follower.top).toBeGreaterThanOrEqual(LOUD_TOP_MIN_DB)
  })

  it('gives a quiet microphone the range it has over its gate', () => {
    const follower = new LoudnessFollower(STEP, GATE)
    // The gate is at −46 dB: a voice that peaks at −36 has ten dB over it, and uses all of them.
    heard(follower, -36, 1.5)
    expect(heard(follower, -45.5, 0.8)).toBeLessThan(0.1)
    expect(heard(follower, -36, 0.5)).toBeGreaterThan(0.95)
  })

  it('falls to nothing when the listening stops, and keeps what it took for loud', () => {
    const follower = new LoudnessFollower(STEP, GATE)
    heard(follower, -12, 1.5)
    const top = follower.top
    follower.silence()
    expect(follower.value).toBe(0)
    expect(follower.top).toBe(top)
  })
})

describe('dynamicsShare', () => {
  it('is 1 for every note with the dynamics off', () => {
    expect(dynamicsShare(0, 0)).toBe(1)
    expect(dynamicsShare(0.3, 0)).toBe(1)
  })

  it('plays the loudest note at the full level and the softest the whole range down', () => {
    expect(dynamicsShare(1, 1)).toBe(1)
    expect(20 * Math.log10(dynamicsShare(0, 1))).toBeCloseTo(-DYNAMICS_RANGE_DB, 5)
    expect(20 * Math.log10(dynamicsShare(0, 0.5))).toBeCloseTo(-DYNAMICS_RANGE_DB / 2, 5)
  })

  it('rises with the loudness, and stays inside what it is given', () => {
    const shares = [0, 0.25, 0.5, 0.75, 1].map((loudness) => dynamicsShare(loudness, 1))
    for (let index = 1; index < shares.length; index += 1) expect(shares[index]!).toBeGreaterThan(shares[index - 1]!)
    expect(dynamicsShare(4, 1)).toBe(1)
    expect(dynamicsShare(-1, 1)).toBe(dynamicsShare(0, 1))
    expect(dynamicsShare(0, 7)).toBe(dynamicsShare(0, 1))
  })
})

describe('VowelFollower', () => {
  it('knows nothing before a vowel was read', () => {
    const follower = new VowelFollower(STEP)
    expect(follower.formants).toBeNull()
    expect(follower.between(VOWELS.oh, VOWELS.ah)).toBeNull()
    expect(follower.position).toBeNull()
  })

  it('stands at the first vowel it reads, and follows the mouth over a moment', () => {
    const follower = new VowelFollower(STEP)
    follower.push(VOWELS.oh)
    expect(follower.between(VOWELS.oh, VOWELS.ah)).toBe(0)
    let place = 0
    // 30 ms of A: on the way; 300 ms: there.
    for (let at = 0; at < 0.03; at += STEP) {
      follower.push(VOWELS.ah)
      place = follower.between(VOWELS.oh, VOWELS.ah)!
    }
    expect(place).toBeGreaterThan(0)
    expect(place).toBeLessThan(0.5)
    for (let at = 0; at < 0.3; at += STEP) {
      follower.push(VOWELS.ah)
      place = follower.between(VOWELS.oh, VOWELS.ah)!
    }
    expect(place).toBeGreaterThan(0.97)
  })

  it('is not moved by one reading that sits badly', () => {
    const follower = new VowelFollower(STEP)
    for (let index = 0; index < 6; index += 1) {
      follower.push(VOWELS.oh)
      follower.between(VOWELS.oh, VOWELS.ah)
    }
    follower.push({ f1: 900, f2: 2400 })
    expect(follower.between(VOWELS.oh, VOWELS.ah)).toBe(0)
    expect(follower.formants!.f1).toBeCloseTo(VOWELS.oh.f1, 0)
  })

  it('holds its place through a breath, and reads the next vowel afresh', () => {
    const follower = new VowelFollower(STEP)
    for (let index = 0; index < 40; index += 1) {
      follower.push(VOWELS.ah)
      follower.between(VOWELS.oh, VOWELS.ah)
    }
    const place = follower.position!
    follower.breath()
    expect(follower.formants).toBeNull()
    expect(follower.between(VOWELS.oh, VOWELS.ah)).toBe(place)
    follower.push(VOWELS.oh)
    expect(follower.formants!.f1).toBeCloseTo(VOWELS.oh.f1, 0)
    expect(follower.between(VOWELS.oh, VOWELS.ah)!).toBeLessThan(place)
  })

  it('forgets its place when the listening is over', () => {
    const follower = new VowelFollower(STEP)
    follower.push(VOWELS.ah)
    follower.between(VOWELS.oh, VOWELS.ah)
    follower.silence()
    expect(follower.position).toBeNull()
    expect(follower.formants).toBeNull()
  })
})

describe('VowelLearner', () => {
  const EVERY = 0.05
  /** Hands the learner a sound of the mouth for a while; answers the step it is at after it. */
  const held = (learner: VowelLearner, sound: Formants | null, sec: number, wobble = 0) => {
    let step = learner.step
    for (let at = 0, index = 0; at < sec; at += EVERY, index += 1) {
      const off = wobble * (index % 2 === 0 ? 1 : -1)
      step = learner.push(sound ? { f1: sound.f1 + off, f2: sound.f2 + off * 2 } : null)
    }
    return step
  }

  it('takes the first vowel once it has been held, and the second once another is', () => {
    const learner = new VowelLearner(EVERY)
    expect(learner.step).toBe('from')
    // Not yet held long enough.
    expect(held(learner, VOWELS.oh, LEARN_HOLD_SEC - 2 * EVERY)).toBe('from')
    expect(held(learner, VOWELS.oh, 3 * EVERY)).toBe('to')
    expect(vowelDistance(learner.ends.from!, VOWELS.oh)).toBeLessThan(0.1)
    expect(learner.ends.to).toBeNull()
    // The same vowel held on is not the other one, however long.
    expect(held(learner, VOWELS.oh, 2)).toBe('to')
    expect(held(learner, VOWELS.ah, LEARN_HOLD_SEC + EVERY)).toBe('done')
    expect(vowelDistance(learner.ends.to!, VOWELS.ah)).toBeLessThan(0.1)
    // Done is done: nothing heard after it changes the two.
    const { from, to } = learner.ends
    expect(held(learner, VOWELS.ee, 1)).toBe('done')
    expect(learner.ends).toEqual({ from, to })
  })

  it('wants a vowel held steady: a mouth that moves, or a breath, starts the hold again', () => {
    const learner = new VowelLearner(EVERY)
    // A glide from one vowel to another over a second is never one sound for long enough.
    for (let index = 0; index < 20; index += 1) {
      const along = index / 20
      learner.push({ f1: VOWELS.oo.f1 + (VOWELS.ah.f1 - VOWELS.oo.f1) * along, f2: VOWELS.oo.f2 + (VOWELS.ee.f2 - VOWELS.oo.f2) * along })
    }
    expect(learner.step).toBe('from')
    // Nearly long enough, a breath, and nearly long enough again: not held.
    held(learner, VOWELS.oh, LEARN_HOLD_SEC - 2 * EVERY)
    held(learner, null, 2 * EVERY)
    expect(held(learner, VOWELS.oh, LEARN_HOLD_SEC - 2 * EVERY)).toBe('from')
    // A little wobble, as a voice has, is one vowel still.
    expect(held(learner, VOWELS.oh, LEARN_HOLD_SEC + EVERY, 15)).toBe('to')
  })

  it('gives up on a vowel it has waited too long for, the first or the second', () => {
    const none = new VowelLearner(EVERY)
    expect(held(none, null, LEARN_WAIT_SEC + 2 * EVERY)).toBe('gave-up')
    expect(held(none, VOWELS.oh, 1)).toBe('gave-up')

    const one = new VowelLearner(EVERY)
    held(one, VOWELS.oh, LEARN_HOLD_SEC + EVERY)
    expect(one.step).toBe('to')
    // The wait starts over for the second.
    expect(held(one, VOWELS.oh, LEARN_WAIT_SEC - 1)).toBe('to')
    expect(held(one, VOWELS.oh, 1 + 2 * EVERY)).toBe('gave-up')
    expect(one.ends.to).toBeNull()
  })
})
