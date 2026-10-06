import { describe, expect, it } from 'vitest'

import {
  SHADOW_AFTER,
  SHADOW_AFTER_DEFAULT,
  SHADOW_EDGE_SEC,
  SHADOW_GAIN,
  SHADOW_LAG_SEC,
  clampShadowAfter,
  renderShadow,
  shadowFrames,
  shadowOf,
  shadowTiming,
  soundingSpan,
  sounds,
} from './shadow'

const RATE = 8000
const tone = (frames: number, hz: number) => Float32Array.from({ length: frames }, (_, index) => Math.sin((2 * Math.PI * hz * index) / RATE))

/** How many times a stretch of sound crosses nought going up, a second: its pitch, near enough. */
function crossings(samples: Float32Array): number {
  let count = 0
  for (let index = 1; index < samples.length; index += 1) if (samples[index - 1]! < 0 && samples[index]! >= 0) count += 1
  return (count * RATE) / samples.length
}

describe('a shadow', () => {
  it('holds After to its range and its steps', () => {
    expect(clampShadowAfter(4)).toBe(4)
    expect(clampShadowAfter(0)).toBe(SHADOW_AFTER.min)
    expect(clampShadowAfter(99)).toBe(SHADOW_AFTER.max)
    expect(clampShadowAfter(2.3)).toBe(2.5)
    expect(clampShadowAfter('x')).toBe(SHADOW_AFTER_DEFAULT)
  })

  it('at half speed is twice as long and an octave down', () => {
    const [made] = shadowOf([tone(RATE, 400)], 'half', RATE)
    expect(made).toHaveLength(shadowFrames(RATE, 'half'))
    expect(made).toHaveLength(RATE * 2)
    expect(crossings(made!.subarray(RATE / 2, RATE))).toBeCloseTo(200, -1)
  })

  it('backwards is the stretch reversed, at its level', () => {
    const ramp = Float32Array.from({ length: RATE }, (_, index) => index / RATE)
    const [made] = shadowOf([ramp], 'back', RATE)
    expect(made).toHaveLength(RATE)
    expect(made![RATE / 2]).toBeCloseTo(SHADOW_GAIN * ramp[RATE / 2 - 1]!, 5)
  })

  it('an octave down keeps its own time', () => {
    const [made] = shadowOf([tone(RATE, 400)], 'octave', RATE)
    expect(made).toHaveLength(RATE)
    expect(crossings(made!.subarray(RATE / 4, (RATE * 3) / 4))).toBeCloseTo(200, -1)
    // No louder than the stretch at the shadow's level.
    expect(Math.max(...made!)).toBeLessThanOrEqual(SHADOW_GAIN * 1.05)
  })

  it('is faded at both ends', () => {
    const [made] = shadowOf([new Float32Array(RATE).fill(1)], 'back', RATE)
    const fade = Math.round(SHADOW_EDGE_SEC * RATE)
    expect(made![0]).toBe(0)
    expect(made![RATE - 1]).toBe(0)
    expect(made![fade]).toBeCloseTo(SHADOW_GAIN)
  })

  it('lays the shadow of each stretch that is over, After and a moment behind it', () => {
    const { stretch, lag } = shadowTiming(1, RATE)
    expect(stretch).toBe(RATE)
    expect(lag).toBe(Math.round(SHADOW_LAG_SEC * RATE))
    // Two and a half stretches: the first sounds, the second is silent, the third is not over yet.
    const line = new Float32Array(RATE * 2.5)
    line.set(tone(RATE, 400), 0)
    line.fill(0.5, RATE * 2)
    const made = renderShadow([line], RATE, 1, 'back')!
    expect(made.offset).toBe(stretch + lag)
    expect(made.channels[0]).toHaveLength(RATE * 2)
    expect(sounds([made.channels[0]!.subarray(0, RATE)])).toBe(true)
    expect(sounds([made.channels[0]!.subarray(RATE)])).toBe(false)
    // At half speed the shadows are twice as long, and overlap.
    expect(renderShadow([line], RATE, 1, 'half')!.channels[0]).toHaveLength(RATE * 3)
  })

  it('has none of a line that is silent, or shorter than a stretch', () => {
    expect(renderShadow([new Float32Array(RATE * 3)], RATE, 1, 'half')).toBeNull()
    expect(renderShadow([tone(RATE / 2, 400)], RATE, 1, 'half')).toBeNull()
  })

  it('finds the stretch that sounds', () => {
    const quiet = new Float32Array(100)
    expect(soundingSpan([quiet])).toBeNull()
    quiet[10] = 0.5
    quiet[40] = -0.5
    const other = new Float32Array(100)
    other[5] = 0.2
    expect(soundingSpan([quiet])).toEqual({ from: 10, to: 41 })
    expect(soundingSpan([quiet, other])).toEqual({ from: 5, to: 41 })
  })
})
