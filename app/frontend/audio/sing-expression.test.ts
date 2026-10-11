import { describe, expect, it } from 'vitest'

import {
  DYNAMICS_RANGE_DB,
  LOUD_RANGE_DB,
  LOUD_TOP_MIN_DB,
  LoudnessFollower,
  VowelFollower,
  dynamicsShare,
} from './sing-expression'
import { VOWELS } from './vowel'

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
