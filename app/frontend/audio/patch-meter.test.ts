// Trying a preset or a chain and reading it. The renders run the real
// committed modules (engine.wasm and the library's devices), read from disk,
// so the numbers here are the ones a browser would hand the agent.

import { describe, expect, it } from 'vitest'

import type { Patch, PatchDevice, PlanarAudio } from '@kieranklaassen/live-mix'
import { CHAIN_PREVIEW_INPUT_SECONDS } from '@kieranklaassen/live-mix/dsp'

import { compileFromDisk } from '@/agent/testing'

import { CHAINS, PRESETS } from './factory'
import { BUILT_IN_INSTRUMENT } from './live-engine'
import {
  CHAIN_LIMITS,
  DRY_CHAIN,
  PRESET_LIMITS,
  TRIAL_SECONDS,
  TRIAL_SILENCE_DB,
  chainEffect,
  chainProblems,
  presetProblems,
  readTrial,
  renderTrial,
  trialReleaseSec,
  type ChainEffect,
  type PatchReading,
} from './patch-meter'

const RATE = 48_000
const context = { sampleRate: RATE, compile: compileFromDisk }

function preset(instrument: PatchDevice, effects: PatchDevice[] = [], category = 'pad'): Patch {
  return { id: 'trial', name: 'Trial', category, description: '', instrument, effects }
}

function chain(...effects: PatchDevice[]): Patch {
  return { id: 'trial', name: 'Trial', category: 'space', description: '', effects }
}

const factoryPreset = (id: string) => PRESETS.find((patch) => patch.id === id)!
const factoryChain = (deviceId: string) => CHAINS.find((patch) => patch.effects.some((effect) => effect.deviceId === deviceId))!

/** A sound of one's own making: `seconds` of a sine at `level`, the same on both sides unless `right` says otherwise. */
function tone(seconds: number, level: number, hz = 440, right: number | null = null): PlanarAudio {
  const frames = Math.round(seconds * RATE)
  const left = Float32Array.from({ length: frames }, (_, i) => level * Math.sin((2 * Math.PI * hz * i) / RATE))
  return { sampleRate: RATE, channels: [left, right === null ? left : left.map((value) => value * right)] }
}

/** `sound`, and then silence up to `seconds`. */
function thenSilence(sound: PlanarAudio, seconds: number): PlanarAudio {
  return {
    sampleRate: sound.sampleRate,
    channels: sound.channels.map((channel) => {
      const out = new Float32Array(Math.round(seconds * sound.sampleRate))
      out.set(channel)
      return out
    }),
  }
}

const reading = (over: Partial<PatchReading> = {}): PatchReading => ({
  peakDb: -12,
  loudestDb: -20,
  attackSec: 0.1,
  ringSec: 1,
  brightnessHz: 500,
  widthDb: -12,
  dc: 0,
  ...over,
})

const effect = (over: Partial<ChainEffect> = {}): ChainEffect => ({
  levelChangeDb: 0,
  dryBrightnessHz: 340,
  dryWidthDb: -18,
  difference: 0.2,
  ...over,
})

describe('readTrial', () => {
  it('reads the level, where the energy sits, and that one side like the other is mono', () => {
    const read = readTrial(tone(2, 0.5, 1000), 2)
    expect(read.peakDb).toBeCloseTo(-6.02, 1)
    // A sine's level is 3 dB under its peak.
    expect(read.loudestDb).toBeCloseTo(-9.03, 1)
    expect(read.brightnessHz).toBeGreaterThan(980)
    expect(read.brightnessHz).toBeLessThan(1020)
    expect(read.widthDb).toBeNull()
    expect(Math.abs(read.dc)).toBeLessThan(0.001)
    expect(read.attackSec).toBe(0)
  })

  it('reads a sound with the sides apart as wide, and one with a side turned over as wider than it is loud', () => {
    // Left alone: mid and side are each half of it.
    expect(readTrial(tone(1, 0.5, 440, 0), 1).widthDb).toBeCloseTo(0, 1)
    expect(readTrial(tone(1, 0.5, 440, 0.5), 1).widthDb).toBeCloseTo(-9.54, 1)
    // No mid at all: as wide as the reading goes, and never mistaken for mono.
    expect(readTrial(tone(1, 0.5, 440, -1), 1).widthDb).toBe(60)
  })

  it('counts what sounds on after the release as the ring, and says so when the trial ends before it does', () => {
    // Two seconds of sound in a four-second trial, with the note let go at one: it rang a second.
    const rang = readTrial(thenSilence(tone(2, 0.5), 4), 1)
    expect(rang.ringSec).toBeCloseTo(1, 1)
    expect(rang.ringsPastSec).toBeUndefined()

    const stillRinging = readTrial(tone(4, 0.5), 1)
    expect(stillRinging.ringSec).toBeNull()
    expect(stillRinging.ringsPastSec).toBeCloseTo(3, 5)

    // Over before the release: no ring, never a negative one.
    expect(readTrial(thenSilence(tone(1, 0.5), 4), 2).ringSec).toBe(0)
  })

  it('reads how long a sound takes to come up', () => {
    const frames = 2 * RATE
    const swell = tone(2, 0.5)
    const left = swell.channels[0].map((value, i) => value * (i / frames))
    const read = readTrial({ sampleRate: RATE, channels: [left, left] }, 2)
    // Within 6 dB of its loudest at half way up the ramp.
    expect(read.attackSec).toBeGreaterThan(0.9)
    expect(read.attackSec).toBeLessThan(1.1)
  })

  it('reads silence as silence, with nothing to divide by', () => {
    const read = readTrial({ sampleRate: RATE, channels: [new Float32Array(RATE)] }, 0.5)
    expect(read).toEqual({
      peakDb: -Infinity,
      loudestDb: -Infinity,
      attackSec: 0,
      ringSec: 0,
      brightnessHz: 0,
      widthDb: null,
      dc: 0,
    })
    expect(read.peakDb).toBeLessThan(TRIAL_SILENCE_DB)
  })
})

describe('presetProblems', () => {
  it('finds none in a preset the bank would keep', () => {
    expect(presetProblems(reading())).toEqual([])
    expect(
      presetProblems(reading({ peakDb: PRESET_LIMITS.maxPeakDb, loudestDb: PRESET_LIMITS.maxLoudestDb })),
    ).toEqual([])
  })

  it('says too loud once, by the peak before the level', () => {
    expect(presetProblems(reading({ peakDb: -1.5, loudestDb: -8 }))).toEqual([
      "Too loud: it peaks at -1.5 dBFS on a held chord, and the factory presets stay under -3. Turn the instrument's level or the last effect's output down.",
    ])
    expect(presetProblems(reading({ peakDb: -4, loudestDb: -9.2 }))).toEqual([
      "Too loud: its loudest stretch is at -9.2 dBFS, and the factory presets stay under -12. Turn the instrument's level down.",
    ])
  })

  it('says too quiet, a DC offset, and silence alone', () => {
    expect(presetProblems(reading({ peakDb: -30, loudestDb: -41.26 }))).toEqual([
      "Too quiet: its loudest stretch is at -41.3 dBFS, and the factory presets are above -36. Turn the instrument's level up, or an effect's mix down if it swallows the sound.",
    ])
    expect(presetProblems(reading({ dc: -0.0312 }))).toEqual([
      'It leaves a DC offset of -0.031: an effect is pushing the wave off centre (a drive or shaper with no filter after it).',
    ])
    const silent = presetProblems(reading({ peakDb: -Infinity, loudestDb: -Infinity, dc: 0.5 }))
    expect(silent).toHaveLength(1)
    expect(silent[0]).toMatch(/^Silent on its phrase/)
  })
})

describe('chainProblems', () => {
  it('finds none in a chain the bank would keep', () => {
    expect(chainProblems(reading(), effect())).toEqual([])
  })

  it('says a chain that changes nothing, one that is too loud, and one that moves the level', () => {
    expect(chainProblems(reading(), effect({ difference: CHAIN_LIMITS.minDifference }))).toEqual([
      'It changes nothing that can be heard: what comes out is what went in. Raise a mix, or check that its effects are not bypassed.',
    ])
    expect(chainProblems(reading({ peakDb: -0.4 }), effect({ levelChangeDb: 11.2 }))).toEqual([
      'Too loud: it peaks at -0.4 dBFS, and the factory chains stay under -1. Turn an output or a drive down.',
      'It makes the sound 11.2 dB louder: a chain should leave the level within 9 dB of what went in, so loading it does not jump.',
    ])
    expect(chainProblems(reading(), effect({ levelChangeDb: -14 }))).toEqual([
      'It makes the sound 14.0 dB quieter: a chain should leave the level within 9 dB of what went in, so loading it does not jump.',
    ])
  })

  it('says nothing comes out of it, and only that', () => {
    expect(chainProblems(reading({ peakDb: -90, loudestDb: -99 }), effect({ levelChangeDb: -80 }))).toEqual([
      'Nothing comes out of it: an effect at full mix lets nothing through, or a level is at 0.',
    ])
  })
})

describe('chainEffect', () => {
  it('is the level a chain added and the most it moved a sample', () => {
    const dry = tone(1, 0.25)
    const wet = tone(1, 0.5)
    const result = chainEffect(wet, dry, readTrial(wet, 1), readTrial(dry, 1))
    expect(result.levelChangeDb).toBeCloseTo(6.02, 1)
    expect(result.difference).toBeCloseTo(0.25, 2)
    expect(result.dryWidthDb).toBeNull()
    expect(chainEffect(dry, dry, readTrial(dry, 1), readTrial(dry, 1)).difference).toBe(0)
  })
})

describe('trialReleaseSec', () => {
  it('is where the last note of a preset is let go, and where a chain stops being fed', () => {
    const release = trialReleaseSec(factoryPreset('sine-halo'))
    expect(release).toBeGreaterThan(1)
    expect(release).toBeLessThan(TRIAL_SECONDS)
    expect(trialReleaseSec(chain())).toBe(CHAIN_PREVIEW_INPUT_SECONDS)
    // A sound shorter than six seconds feeds a chain for as long as it is.
    expect(trialReleaseSec(chain(), { input: tone(2.5, 0.2) })).toBeCloseTo(2.5, 5)
    expect(trialReleaseSec(chain(), { input: tone(9, 0.2) })).toBe(CHAIN_PREVIEW_INPUT_SECONDS)
  })
})

describe('renderTrial', () => {
  it('plays a factory preset for twelve seconds at the level it leaves the patch, which the bank\'s limits pass', async () => {
    const patch = factoryPreset('sine-halo')
    const audio = await renderTrial(patch, context)
    expect(audio.sampleRate).toBe(RATE)
    expect(audio.channels).toHaveLength(2)
    expect(audio.channels[0].length).toBe(TRIAL_SECONDS * RATE)
    const read = readTrial(audio, trialReleaseSec(patch))
    expect(presetProblems(read)).toEqual([])
    // A sine in a reverb: dark, wide, and it rings on.
    expect(read.brightnessHz).toBeLessThan(1000)
    expect(read.widthDb).not.toBeNull()
    expect(read.ringSec === null || read.ringSec > 0.5).toBe(true)
  })

  it('reads the bare sine as mono with next to no ring, and a reverb after it as wider and longer', async () => {
    const bare = preset({ deviceId: BUILT_IN_INSTRUMENT })
    const release = trialReleaseSec(bare)
    const dry = readTrial(await renderTrial(bare, context), release)
    const wet = readTrial(
      await renderTrial(preset({ deviceId: BUILT_IN_INSTRUMENT }, [{ deviceId: 'plate-reverb', params: { mix: 0.5 } }]), context),
      release,
    )
    expect(dry.widthDb).toBeNull()
    expect(wet.widthDb).not.toBeNull()
    const ring = (read: PatchReading) => read.ringSec ?? Infinity
    expect(ring(wet)).toBeGreaterThan(ring(dry) + 0.5)
  })

  it('finds a preset with its level at nothing silent', async () => {
    const mute = preset({ deviceId: BUILT_IN_INSTRUMENT, params: { gain: 0 } })
    const read = readTrial(await renderTrial(mute, context), trialReleaseSec(mute))
    expect(read.peakDb).toBeLessThan(TRIAL_SILENCE_DB)
    expect(presetProblems(read)[0]).toMatch(/^Silent/)
  })

  it('feeds a chain the dry piano and reads what it did to it', async () => {
    const patch = factoryChain('plate-reverb')
    const [wet, dry] = await Promise.all([renderTrial(patch, context), renderTrial(DRY_CHAIN, context)])
    expect(wet.channels[0].length).toBe(TRIAL_SECONDS * dry.sampleRate)
    const release = trialReleaseSec(patch)
    const wetRead = readTrial(wet, release)
    const dryRead = readTrial(dry, release)
    // The dry sound ends where it stops being fed; the chain rings past that.
    expect(dryRead.ringSec).not.toBeNull()
    expect(dryRead.ringSec!).toBeLessThan(0.2)
    expect(wetRead.ringSec === null || wetRead.ringSec > 0.5).toBe(true)
    expect(chainProblems(wetRead, chainEffect(wet, dry, wetRead, dryRead))).toEqual([])
  })

  it('finds a chain of bypassed effects to change nothing', async () => {
    const idle = chain({ deviceId: 'plate-reverb', bypass: true })
    const [wet, dry] = await Promise.all([renderTrial(idle, context), renderTrial(DRY_CHAIN, context)])
    const release = trialReleaseSec(idle)
    const wetRead = readTrial(wet, release)
    const dryRead = readTrial(dry, release)
    expect(chainProblems(wetRead, chainEffect(wet, dry, wetRead, dryRead))).toEqual([
      'It changes nothing that can be heard: what comes out is what went in. Raise a mix, or check that its effects are not bypassed.',
    ])
  })

  it('feeds a chain the first six seconds of a sound given to it, faded at the cut', async () => {
    const given = tone(9, 0.25)
    const dry = await renderTrial(DRY_CHAIN, context, { input: given })
    expect(dry.channels[0].length).toBe(TRIAL_SECONDS * RATE)
    const at = (seconds: number) => Math.abs(dry.channels[0][Math.round(seconds * RATE) + 27])
    expect(at(3)).toBeGreaterThan(0)
    expect(dry.channels[0].subarray(6 * RATE).every((value) => value === 0)).toBe(true)
    // The sound given is not cut or faded itself.
    expect(given.channels[0].length).toBe(9 * RATE)
    expect(Math.abs(given.channels[0][6 * RATE - 3])).toBeGreaterThan(0.01)
  })
})

describe('a chain fed a sound that was cut before it got here', () => {
  it('fades the sound where it ends, whoever cut it', async () => {
    // The agent's tool hands over six seconds of a longer sound, already cut: the cut is softened all the same.
    const cut = tone(CHAIN_PREVIEW_INPUT_SECONDS, 0.25)
    const dry = await renderTrial(DRY_CHAIN, context, { input: cut })
    const end = CHAIN_PREVIEW_INPUT_SECONDS * RATE
    const loudest = (from: number, to: number) => dry.channels[0].subarray(from, to).reduce((most, value) => Math.max(most, Math.abs(value)), 0)
    expect(loudest(end - RATE, end - RATE / 2)).toBeCloseTo(0.25, 2)
    // The last few milliseconds are all but gone, and nothing jumps to silence from full level.
    expect(loudest(end - 48, end)).toBeLessThan(0.01)
    expect(loudest(end, end + RATE)).toBe(0)
    // The sound handed over is left as it was.
    expect(Math.abs(cut.channels[0][end - 30])).toBeGreaterThan(0.01)
  })

  it('fades a sound shorter than six seconds where it ends, too', async () => {
    const short = tone(2, 0.25)
    const dry = await renderTrial(DRY_CHAIN, context, { input: short })
    const end = 2 * RATE
    const loudest = (from: number, to: number) => dry.channels[0].subarray(from, to).reduce((most, value) => Math.max(most, Math.abs(value)), 0)
    expect(loudest(end - RATE, end - RATE / 2)).toBeCloseTo(0.25, 2)
    expect(loudest(end - 48, end)).toBeLessThan(0.01)
  })
})
