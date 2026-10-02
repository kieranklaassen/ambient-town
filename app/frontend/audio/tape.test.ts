import { describe, expect, it } from 'vitest'

import {
  TAPE_MAX_DRIFT,
  TAPE_PULL_SEC,
  TAPE_SETTLED,
  TAPE_THROW_PX,
  clampTapeSpeed,
  glideTape,
  tapeCents,
  tapeLabel,
  tapeReach,
  tapeSpeedFor,
} from './tape'

describe('tapeSpeedFor', () => {
  it('leaves the tape at its own speed where the hand went down', () => {
    expect(tapeSpeedFor(0)).toBe(1)
    expect(tapeSpeedFor(Number.NaN)).toBe(1)
  })

  it('speeds up to the right and slows down to the left by the same amount', () => {
    expect(tapeSpeedFor(60)).toBeGreaterThan(1)
    expect(tapeSpeedFor(-60)).toBeLessThan(1)
    expect(tapeSpeedFor(60) - 1).toBeCloseTo(1 - tapeSpeedFor(-60), 12)
  })

  it('keeps small movements small: a third of the throw is about one in a hundred', () => {
    expect(tapeSpeedFor(TAPE_THROW_PX / 3) - 1).toBeCloseTo(0.0103, 3)
    expect(tapeSpeedFor(10) - 1).toBeLessThan(0.001)
  })

  it('reaches the most a hand can do at the throw and goes no further', () => {
    expect(tapeSpeedFor(TAPE_THROW_PX)).toBeCloseTo(1 + TAPE_MAX_DRIFT, 12)
    expect(tapeSpeedFor(TAPE_THROW_PX * 4)).toBeCloseTo(1 + TAPE_MAX_DRIFT, 12)
    expect(tapeSpeedFor(-TAPE_THROW_PX * 4)).toBeCloseTo(1 - TAPE_MAX_DRIFT, 12)
  })
})

describe('glideTape', () => {
  it('goes most of the way in one time constant and never past', () => {
    const next = glideTape(1, 1.06, TAPE_PULL_SEC, TAPE_PULL_SEC)
    expect(next).toBeCloseTo(1 + 0.06 * (1 - Math.exp(-1)), 12)
    expect(glideTape(1, 1.06, 10, TAPE_PULL_SEC)).toBe(1.06)
  })

  it('lands exactly on the speed once it is too close to tell apart', () => {
    expect(glideTape(1 + TAPE_SETTLED / 2, 1, 0.001, 0.2)).toBe(1)
    let speed = 0.94
    let steps = 0
    while (speed !== 1 && steps < 1000) {
      speed = glideTape(speed, 1, 1 / 60, 0.22)
      steps += 1
    }
    // Back up to speed in about a second and a half of frames, and then at rest.
    expect(speed).toBe(1)
    expect(steps).toBeLessThan(100)
  })

  it('gets there in one step whatever the frames were: two halves are one whole', () => {
    const whole = glideTape(1, 1.06, 0.04, 0.09)
    const halves = glideTape(glideTape(1, 1.06, 0.02, 0.09), 1.06, 0.02, 0.09)
    expect(halves).toBeCloseTo(whole, 12)
  })

  it('jumps when there is no time constant', () => {
    expect(glideTape(1, 0.97, 0.01, 0)).toBe(0.97)
  })
})

describe('clampTapeSpeed', () => {
  it('holds a speed to what a hand can do', () => {
    expect(clampTapeSpeed(2)).toBe(1 + TAPE_MAX_DRIFT)
    expect(clampTapeSpeed(0.1)).toBe(1 - TAPE_MAX_DRIFT)
    expect(clampTapeSpeed(1.02)).toBe(1.02)
    expect(clampTapeSpeed(Number.NaN)).toBe(1)
  })
})

describe('reading the drift out', () => {
  it('says how far off speed in tenths of a percent, signed', () => {
    expect(tapeLabel(1)).toBe('0.0%')
    expect(tapeLabel(1.012)).toBe('+1.2%')
    expect(tapeLabel(0.996)).toBe('−0.4%')
    expect(tapeLabel(1.00004)).toBe('0.0%')
    expect(tapeLabel(0.94)).toBe('−6.0%')
  })

  it('is about a semitone at the most', () => {
    expect(tapeCents(1)).toBe(0)
    expect(tapeCents(1 + TAPE_MAX_DRIFT)).toBeCloseTo(100.9, 1)
    expect(tapeCents(1 - TAPE_MAX_DRIFT)).toBeCloseTo(-107.1, 1)
  })

  it('places the mark along the throw', () => {
    expect(tapeReach(1)).toBe(0)
    expect(tapeReach(1 + TAPE_MAX_DRIFT)).toBe(1)
    expect(tapeReach(1 - TAPE_MAX_DRIFT / 2)).toBeCloseTo(-0.5, 12)
    expect(tapeReach(3)).toBe(1)
  })
})
