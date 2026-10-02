// The loudness and true peak of a finished render, against signals whose
// figures are known.

import { describe, expect, it } from 'vitest'

import { levelDb, measureLoudness } from './loudness'

const SAMPLE_RATE = 48000

function sine(seconds: number, hz: number, level: number, phase = 0): Float32Array {
  return Float32Array.from({ length: seconds * SAMPLE_RATE }, (_, frame) =>
    level * Math.sin((2 * Math.PI * hz * frame) / SAMPLE_RATE + phase),
  )
}

describe('levelDb', () => {
  it('is 0 at full scale, about -6 at half, and has no number for silence', () => {
    expect(levelDb(1)).toBe(0)
    expect(levelDb(0.5)).toBeCloseTo(-6.02, 2)
    expect(levelDb(0)).toBe(-Infinity)
  })
})

describe('measureLoudness', () => {
  it('reads a 997 Hz tone on both sides at its level', async () => {
    // The reference tone of BS.1770: its loudness in LUFS is its peak level in dBFS.
    const tone = sine(5, 997, 0.1)
    const { integratedLufs, truePeak } = await measureLoudness({ channels: [tone, tone], sampleRate: SAMPLE_RATE })
    expect(integratedLufs).toBeCloseTo(-20, 0)
    expect(Math.abs(integratedLufs - -20)).toBeLessThan(0.2)
    expect(truePeak).toBeCloseTo(0.1, 2)
  })

  it('counts one channel as the same sound on both sides', async () => {
    const tone = sine(5, 997, 0.1)
    const stereo = await measureLoudness({ channels: [tone, tone], sampleRate: SAMPLE_RATE })
    const mono = await measureLoudness({ channels: [tone], sampleRate: SAMPLE_RATE })
    expect(mono.integratedLufs).toBeCloseTo(stereo.integratedLufs, 6)
  })

  it('finds the peak between the samples', async () => {
    // A quarter of the rate, sampled 45° off its crests: every sample is 0.707 of a wave that reaches 1.
    const tone = sine(1, SAMPLE_RATE / 4, 1, Math.PI / 4)
    const highest = tone.reduce((peak, sample) => Math.max(peak, Math.abs(sample)), 0)
    expect(highest).toBeCloseTo(Math.SQRT1_2, 3)
    const { truePeak } = await measureLoudness({ channels: [tone, tone], sampleRate: SAMPLE_RATE })
    expect(truePeak).toBeGreaterThan(0.95)
    expect(truePeak).toBeLessThan(1.05)
  })

  it('has no loudness for silence or for nothing', async () => {
    const silence = new Float32Array(2 * SAMPLE_RATE)
    expect(await measureLoudness({ channels: [silence, silence], sampleRate: SAMPLE_RATE })).toEqual({
      integratedLufs: -Infinity,
      truePeak: 0,
    })
    expect(await measureLoudness({ channels: [], sampleRate: SAMPLE_RATE })).toEqual({
      integratedLufs: -Infinity,
      truePeak: 0,
    })
  })

  it('says how far it is and lets the page draw in between', async () => {
    const tone = sine(3, 440, 0.2)
    const told: number[] = []
    let pauses = 0
    let clock = 0
    await measureLoudness(
      { channels: [tone, tone], sampleRate: SAMPLE_RATE },
      {
        onProgress: (fraction) => told.push(fraction),
        now: () => (clock += 30),
        pause: async () => {
          pauses += 1
        },
      },
    )
    expect(told[0]).toBe(0)
    expect(told[told.length - 1]).toBe(1)
    expect(told).toEqual([...told].sort((a, b) => a - b))
    expect(pauses).toBe(3)
  })
})
