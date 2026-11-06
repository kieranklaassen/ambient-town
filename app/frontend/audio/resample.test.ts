import { describe, expect, it } from 'vitest'

import { resample, resampleInTurns } from './resample'

function sine(hz: number, rate: number, seconds: number): Float32Array {
  const out = new Float32Array(Math.round(rate * seconds))
  for (let i = 0; i < out.length; i += 1) out[i] = 0.5 * Math.sin((2 * Math.PI * hz * i) / rate)
  return out
}

/** The level of the middle of a channel, away from its two ends, in dB. */
function middleDb(channel: Float32Array): number {
  const from = Math.floor(channel.length / 4)
  const to = Math.floor((channel.length * 3) / 4)
  let sum = 0
  for (let i = from; i < to; i += 1) sum += channel[i] * channel[i]
  return 10 * Math.log10(sum / (to - from))
}

describe('resample', () => {
  it('leaves audio that is already at the rate as it is', () => {
    const audio = { sampleRate: 48000, channels: [sine(440, 48000, 0.1)] }
    expect(resample(audio, 48000)).toBe(audio)
  })

  it('keeps a tone at its level and the audio at its length going up from 44.1 kHz', () => {
    const input = sine(1000, 44100, 1)
    const out = resample({ sampleRate: 44100, channels: [input, input] }, 48000)
    expect(out.sampleRate).toBe(48000)
    expect(out.channels).toHaveLength(2)
    expect(out.channels[0].length).toBe(48000)
    expect(Math.abs(middleDb(out.channels[0]) - middleDb(input))).toBeLessThan(0.1)
  })

  it('keeps a tone where it was: the samples out follow the same sine at the new rate', () => {
    const out = resample({ sampleRate: 44100, channels: [sine(1000, 44100, 0.5)] }, 48000)
    const expected = sine(1000, 48000, 0.5)
    let worst = 0
    for (let i = 2000; i < 20000; i += 1) worst = Math.max(worst, Math.abs(out.channels[0][i] - expected[i]))
    expect(worst).toBeLessThan(0.005)
  })

  it('takes out what the lower rate cannot hold going down from 96 kHz', () => {
    const high = resample({ sampleRate: 96000, channels: [sine(30000, 96000, 0.5)] }, 48000)
    const kept = resample({ sampleRate: 96000, channels: [sine(1000, 96000, 0.5)] }, 48000)
    expect(high.channels[0].length).toBe(24000)
    expect(middleDb(kept.channels[0]) - middleDb(high.channels[0])).toBeGreaterThan(40)
  })

  it('makes the same samples a stretch at a time, giving the page turns between them', async () => {
    const input = sine(1000, 44100, 2)
    const audio = { sampleRate: 44100, channels: [input, input.map((sample) => -sample)] }
    let turns = 0
    const counting = setInterval(() => (turns += 1), 0)
    const inTurns = await resampleInTurns(audio, 48000)
    clearInterval(counting)
    const whole = resample(audio, 48000)
    expect(inTurns.channels).toEqual(whole.channels)
    expect(turns).toBeGreaterThan(0)
  })
})
