// The wave drawn beside a published piece: so many heights from a render,
// the loudest at 100, whatever the render's length or level.

import { describe, expect, it } from 'vitest'

import { envelope, envelopeInTurns } from './envelope'

const SAMPLE_RATE = 48000

const whole = (values: readonly number[]): boolean =>
  values.every((value) => Number.isInteger(value) && value >= 0 && value <= 100)

describe('envelope', () => {
  it('rises with a sound that rises, from nothing to 100', () => {
    const frames = 2 * SAMPLE_RATE
    const ramp = Float32Array.from({ length: frames }, (_, frame) => (0.5 * frame) / (frames - 1))

    const wave = envelope([ramp])

    expect(wave).toHaveLength(120)
    expect(whole(wave)).toBe(true)
    for (let point = 1; point < wave.length; point += 1) expect(wave[point]).toBeGreaterThanOrEqual(wave[point - 1])
    expect(wave[0]).toBeLessThanOrEqual(1)
    // Half way through, the ramp is at half of where it ends.
    expect(wave[59]).toBe(50)
    // The loudest part is 100, however quiet the render: this one ends at half of full scale.
    expect(wave[119]).toBe(100)
  })

  it('is all zeros for silence', () => {
    const silence = new Float32Array(SAMPLE_RATE)
    expect(envelope([silence, silence])).toEqual(new Array(120).fill(0))
  })

  it('is 120 values with no NaN for a sound shorter than 120 samples', () => {
    const wave = envelope([Float32Array.from([0.1, -0.4, 0.2])])

    expect(wave).toHaveLength(120)
    expect(whole(wave)).toBe(true)
    // Each third of the wave is one of the three samples, the loudest at 100.
    expect([wave[0], wave[40], wave[80]]).toEqual([25, 100, 50])

    expect(envelope([new Float32Array(0)])).toEqual(new Array(120).fill(0))
    expect(envelope([])).toEqual(new Array(120).fill(0))
  })

  it('takes the louder of the channels, either side of zero', () => {
    const left = new Float32Array(240).fill(0.25)
    const right = new Float32Array(240).fill(0.25)
    // The right channel alone is loud in the last quarter, and below zero.
    right.fill(-1, 180)

    const wave = envelope([left, right])

    expect(wave[0]).toBe(25)
    expect(wave[89]).toBe(25)
    expect(wave[90]).toBe(100)
    expect(wave[119]).toBe(100)
  })

  it('measured in turns is the same wave, and lets the page draw once a slice has run its time', async () => {
    const frames = 2 * SAMPLE_RATE
    const left = Float32Array.from({ length: frames }, (_, frame) => Math.sin(frame / 500) * (frame / frames))
    const right = Float32Array.from({ length: frames }, (_, frame) => -0.3 * Math.cos(frame / 300))
    // A clock that says 10 ms have gone by each time it is read: every third part ends a slice of 24.
    let at = 0
    let pauses = 0

    const wave = await envelopeInTurns([left, right], {
      now: () => (at += 10),
      pause: async () => {
        pauses += 1
      },
    })

    expect(wave).toEqual(envelope([left, right]))
    expect(pauses).toBeGreaterThan(0)
    expect(pauses).toBeLessThan(120)

    // A sound that is measured within one slice is never held up.
    let waited = false
    const short = await envelopeInTurns([left], {
      now: () => 0,
      pause: async () => {
        waited = true
      },
    })
    expect(short).toEqual(envelope([left]))
    expect(waited).toBe(false)
    expect(await envelopeInTurns([])).toEqual(new Array(120).fill(0))
  })
})
