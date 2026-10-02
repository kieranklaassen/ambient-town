import { describe, expect, it } from 'vitest'

import { DEFAULT_PEAK_BUCKETS, analyzeSound, computePeaks, type PlanarAudio } from '@kieranklaassen/live-mix'

import { describeAudio, knownLook, knownSample, lookTransfers, withLook, type SoundLook } from './sound-look'

/** A second of a 220 Hz tone that fades out, in stereo. */
function tone(): PlanarAudio {
  const frames = 48000
  const left = new Float32Array(frames)
  for (let frame = 0; frame < frames; frame += 1) {
    left[frame] = Math.sin((2 * Math.PI * 220 * frame) / 48000) * (1 - frame / frames) * 0.5
  }
  return { sampleRate: 48000, channels: [left, left.map((value) => value * 0.5)] }
}

describe('describeAudio', () => {
  it('works out what the engine’s sample store would: the same peaks, the same kind, the length', () => {
    const audio = tone()
    const look = describeAudio(audio)
    expect(look.peaks).toEqual(computePeaks(audio.channels, 48000, DEFAULT_PEAK_BUCKETS))
    expect(look.peaks!.min).toHaveLength(DEFAULT_PEAK_BUCKETS)
    expect(look.analysis).toEqual(analyzeSound(audio.channels, 48000))
    expect(look.durationSec).toBe(1)
  })

  it('describes audio with nothing in it without failing', () => {
    expect(describeAudio({ sampleRate: 48000, channels: [] }).durationSec).toBe(0)
  })
})

describe('a look beside its audio', () => {
  const look: SoundLook = describeAudio(tone())

  it('is known of the audio it was said of, and of no copy of it', () => {
    const audio = tone()
    expect(knownLook(audio)).toBeUndefined()
    expect(withLook(audio, look)).toBe(audio)
    expect(knownLook(audio)).toBe(look)
    // A copy, a cut or a changed version is other audio: nothing is known of it.
    expect(knownLook({ ...audio })).toBeUndefined()
    expect(knownLook({ sampleRate: audio.sampleRate, channels: audio.channels.map((channel) => channel.slice(0, 10)) })).toBeUndefined()
  })

  it('says nothing where there is no look to say', () => {
    const audio = tone()
    withLook(audio, undefined)
    expect(knownLook(audio)).toBeUndefined()
  })
})

describe('knownSample', () => {
  it('hands the sample store only the parts that are there', () => {
    const look = describeAudio(tone())
    expect(knownSample(look)).toEqual({ peaks: look.peaks, analysis: look.analysis })
    expect(knownSample({ ...look, analysis: null })).toEqual({ peaks: look.peaks })
    expect(knownSample({ peaks: null, analysis: null, durationSec: 1 })).toBeUndefined()
    expect(knownSample(undefined)).toBeUndefined()
  })
})

describe('lookTransfers', () => {
  it('gives the buffers of the peaks away, and nothing of a look without peaks', () => {
    const look = describeAudio(tone())
    expect(lookTransfers(look)).toEqual([look.peaks!.min.buffer, look.peaks!.max.buffer])
    expect(lookTransfers({ peaks: null, analysis: null, durationSec: 1 })).toEqual([])
  })
})
