// Checking a patch against the devices the app has, and rendering a made
// sound. The renders run the real committed modules (engine.wasm and the
// library's devices), read from disk, so what is asserted here is what a
// browser would keep as the sound.

import { describe, expect, it } from 'vitest'

import type { DeviceDescriptor, Patch, PatchDevice, PlanarAudio } from '@kieranklaassen/live-mix'
import {
  FACTORY_PEAK_DB,
  SAMPLE_DEVICE_IDS,
  generateSound,
  peakOf,
  renderGeneratedSound,
} from '@kieranklaassen/live-mix/dsp'

import { compileFromDisk } from '@/agent/testing'

import { describeFactoryDevice } from './factory'
import { generatedRecipe, recipeInKey } from './generated-sounds'
import { BUILT_IN_INSTRUMENT } from './live-engine'
import {
  MADE_DEFAULT_PEAK_DB,
  checkPatch,
  generatedChordRoot,
  measureLevel,
  playsSample,
  renderMadeSound,
} from './made-render'
import { MADE_SAMPLE_ID_BASE, type MadeSound } from './made-sounds'

const RATE = 48_000
const context = { sampleRate: RATE, compile: compileFromDisk }
const toDb = (value: number) => 20 * Math.log10(value)

function patch(instrument: PatchDevice | undefined, effects: PatchDevice[] = []): Patch {
  return {
    id: 'sound',
    name: 'Test sound',
    category: 'made',
    description: '',
    ...(instrument ? { instrument } : {}),
    effects,
  }
}

/** Two notes on the sine for two seconds, unless a test says otherwise. */
function sound(over: Partial<MadeSound> = {}): MadeSound {
  return {
    sampleId: MADE_SAMPLE_ID_BASE,
    name: 'Test sound',
    kind: 'pad',
    description: '',
    patch: patch({ deviceId: BUILT_IN_INSTRUMENT }),
    notes: [
      { note: 60, atSec: 0, durSec: 1 },
      { note: 67, atSec: 0.5, durSec: 1 },
    ],
    source: null,
    durationSec: 2,
    skipSec: 0,
    loopCrossfadeSec: 0,
    fadeOutSec: 0.05,
    peakDb: MADE_DEFAULT_PEAK_DB,
    ...over,
  }
}

function tone(seconds: number, hz = 440, level = 0.5): PlanarAudio {
  const channel = Float32Array.from({ length: Math.round(seconds * RATE) }, (_, i) =>
    level * Math.sin((2 * Math.PI * hz * i) / RATE),
  )
  return { sampleRate: RATE, channels: [channel] }
}

function rms(audio: PlanarAudio, fromSec: number, toSec: number): number {
  const from = Math.round(fromSec * audio.sampleRate)
  const to = Math.min(audio.channels[0].length, Math.round(toSec * audio.sampleRate))
  let sum = 0
  for (const channel of audio.channels) {
    for (let i = from; i < to; i += 1) sum += channel[i] * channel[i]
  }
  return Math.sqrt(sum / ((to - from) * audio.channels.length))
}

/** The largest jump between two neighbouring frames of a channel. */
function largestStep(channel: Float32Array): number {
  let largest = 0
  for (let i = 1; i < channel.length; i += 1) {
    largest = Math.max(largest, Math.abs(channel[i] - channel[i - 1]))
  }
  return largest
}

describe('checkPatch', () => {
  it('finds nothing wrong with a patch made of devices, presets and values the app has', () => {
    expect(
      checkPatch(
        patch({ deviceId: BUILT_IN_INSTRUMENT, params: { gain: 0.2 } }, [
          { deviceId: 'tape-echo', preset: 'Three heads', params: { mix: 0.35, time: 2000 } },
          { deviceId: 'plate-reverb', preset: 'Small plate', bypass: true },
          { deviceId: 'stereo-widener' },
        ]),
      ),
    ).toEqual([])
    expect(checkPatch({ effects: [] })).toEqual([])
    expect(checkPatch(patch({ deviceId: 'string-machine' }))).toEqual([])
  })

  it('names a device the app does not have, where it is in the patch', () => {
    expect(
      checkPatch(patch({ deviceId: 'theremin' }, [{ deviceId: 'tape-echo' }, { deviceId: 'no-such-echo' }])),
    ).toEqual([
      { path: 'instrument.deviceId', message: 'there is no device "theremin"' },
      { path: 'effects[1].deviceId', message: 'there is no device "no-such-echo"' },
    ])
  })

  it('refuses an effect where the instrument goes and an instrument among the effects', () => {
    expect(checkPatch(patch({ deviceId: 'tape-echo' }, [{ deviceId: BUILT_IN_INSTRUMENT }]))).toEqual([
      { path: 'instrument.deviceId', message: '"tape-echo" is an effect, not an instrument' },
      { path: 'effects[0].deviceId', message: '"sine" is an instrument, not an effect' },
    ])
    // In the wrong slot, its preset and values are not looked at.
    expect(
      checkPatch({ effects: [{ deviceId: 'string-machine', preset: 'Nope', params: { nope: 1 } }] }),
    ).toEqual([
      { path: 'effects[0].deviceId', message: '"string-machine" is an instrument, not an effect' },
    ])
  })

  it('takes a name every object answers to for no parameter of the device', () => {
    const problems = checkPatch({ effects: [{ deviceId: 'tape-echo', params: { constructor: 1, toString: 0, mix: 0.3 } }] })
    expect(problems.map((problem) => problem.path)).toEqual(['effects[0].params.constructor', 'effects[0].params.toString'])
    expect(problems[0].message).toMatch(/^"tape-echo" has no parameter "constructor"; it has /)
  })

  it('takes the name a preset had before it was renamed', () => {
    expect(checkPatch({ effects: [{ deviceId: 'tape-echo', preset: 'Space echo' }] })).toEqual([])
    expect(checkPatch({ effects: [{ deviceId: 'tape-echo', preset: 'Warm repeats' }] })).toEqual([])
  })

  it('names a preset the device does not have, and the ones it has', () => {
    expect(checkPatch({ effects: [{ deviceId: 'stereo-widener', preset: 'Wider' }] })).toEqual([
      {
        path: 'effects[0].preset',
        message: '"stereo-widener" has no preset "Wider"; it has "Mono", "Normal", "Wide", "Ultra wide", "Narrow", "Gently wide"',
      },
    ])
    // The sine core has none.
    expect(checkPatch(patch({ deviceId: BUILT_IN_INSTRUMENT, preset: 'Soft' }))).toEqual([
      { path: 'instrument.preset', message: '"sine" has no presets' },
    ])
  })

  it('names a parameter the device does not have, and the ones it has', () => {
    expect(checkPatch({ effects: [{ deviceId: 'stereo-widener', params: { mix: 0.5 } }] })).toEqual([
      {
        path: 'effects[0].params.mix',
        message: '"stereo-widener" has no parameter "mix"; it has width',
      },
    ])
  })

  it('refuses a value outside the parameter’s range, with the range and its unit', () => {
    const time = describeFactoryDevice('tape-echo')!.params.time
    expect([time.min, time.max, time.unit]).toEqual([30, 2000, 'ms'])
    expect(
      checkPatch({
        effects: [
          {
            deviceId: 'tape-echo',
            params: { mix: 1.5, feedback: -0.1, time: 2000.5, drive: Number.NaN, wow: Infinity },
          },
        ],
      }),
    ).toEqual([
      { path: 'effects[0].params.mix', message: '1.5 is outside 0..1' },
      { path: 'effects[0].params.feedback', message: '-0.1 is outside 0..1.1' },
      { path: 'effects[0].params.time', message: '2000.5 is outside 30..2000 ms' },
      { path: 'effects[0].params.drive', message: 'NaN is outside 0..1' },
      { path: 'effects[0].params.wow', message: 'Infinity is outside 0..1' },
    ])
    // The ends of the range are inside it.
    expect(
      checkPatch({ effects: [{ deviceId: 'tape-echo', params: { time: 30, feedback: 1.1, mix: 0 } }] }),
    ).toEqual([])
    expect(checkPatch(patch({ deviceId: BUILT_IN_INSTRUMENT, params: { gain: 2.01 } }))).toEqual([
      { path: 'instrument.params.gain', message: '2.01 is outside 0..2' },
    ])
  })

  it('reports every problem of a patch at once, in signal order', () => {
    const problems = checkPatch(
      patch({ deviceId: BUILT_IN_INSTRUMENT, params: { gain: 9 } }, [
        { deviceId: 'tape-echo', preset: 'Four heads', params: { mix: 2, shine: 1 } },
        { deviceId: 'gone' },
      ]),
    )
    expect(problems.map((problem) => problem.path)).toEqual([
      'instrument.params.gain',
      'effects[0].preset',
      'effects[0].params.mix',
      'effects[0].params.shine',
      'effects[1].deviceId',
    ])
  })

  it('looks devices up where it is told to: a caller with more devices has them checked too', () => {
    const hosted: DeviceDescriptor = {
      id: 'native:hosted-verb',
      name: 'Hosted Verb',
      kind: 'native',
      category: 'plugin',
      version: 1,
      params: { size: { id: 0, name: 'Size', min: 0, max: 10, default: 5, taper: 'linear', unit: 'm' } },
      create: () => Promise.reject(new Error('not in a test')),
    }
    const describe = (deviceId: string) =>
      deviceId === hosted.id ? hosted : describeFactoryDevice(deviceId)
    const effects = [{ deviceId: hosted.id, params: { size: 12 } }, { deviceId: 'tape-echo' }]
    expect(checkPatch({ effects })).toEqual([
      { path: 'effects[0].deviceId', message: 'there is no device "native:hosted-verb"' },
    ])
    expect(checkPatch({ effects }, describe)).toEqual([
      { path: 'effects[0].params.size', message: '12 is outside 0..10 m' },
    ])
  })
})

describe('playsSample', () => {
  it('is true for the instruments that play a loaded sound, and only for them', () => {
    expect([...SAMPLE_DEVICE_IDS].sort()).toEqual(['grain-synth', 'sampler', 'zone-sampler'])
    for (const deviceId of SAMPLE_DEVICE_IDS) expect(playsSample({ instrument: { deviceId } })).toBe(true)
    expect(playsSample({ instrument: { deviceId: BUILT_IN_INSTRUMENT } })).toBe(false)
    expect(playsSample({ instrument: { deviceId: 'string-machine' } })).toBe(false)
    expect(playsSample({})).toBe(false)
  })
})

describe('measureLevel', () => {
  it('gives the peak and the level over the whole length, in dBFS', () => {
    const square: PlanarAudio = {
      sampleRate: RATE,
      channels: [new Float32Array(100).fill(0.5), new Float32Array(100).fill(-0.25)],
    }
    const level = measureLevel(square)
    expect(level.peakDb).toBeCloseTo(toDb(0.5), 6)
    expect(level.rmsDb).toBeCloseTo(toDb(Math.sqrt((0.25 + 0.0625) / 2)), 6)
    // A full-scale sine is 3 dB under its peak.
    const sine = measureLevel(tone(1, 480, 1))
    expect(sine.peakDb).toBeCloseTo(0, 3)
    expect(sine.rmsDb).toBeCloseTo(-3.01, 2)
  })

  it('calls silence, and no audio at all, minus infinity', () => {
    expect(measureLevel({ sampleRate: RATE, channels: [new Float32Array(64)] })).toEqual({
      peakDb: -Infinity,
      rmsDb: -Infinity,
    })
    expect(measureLevel({ sampleRate: RATE, channels: [] })).toEqual({
      peakDb: -Infinity,
      rmsDb: -Infinity,
    })
  })
})

describe('renderMadeSound', () => {
  it('renders an instrument playing its notes: the asked length in stereo, at the asked peak', async () => {
    const audio = await renderMadeSound(sound(), context)
    expect(audio.sampleRate).toBe(RATE)
    expect(audio.channels).toHaveLength(2)
    expect(audio.channels[0]).toHaveLength(2 * RATE)
    expect(audio.channels[1]).toHaveLength(2 * RATE)
    expect(MADE_DEFAULT_PEAK_DB).toBe(FACTORY_PEAK_DB)
    const { peakDb, rmsDb } = measureLevel(audio)
    // The peak is brought to the asked level and never over it.
    expect(peakDb).toBeCloseTo(-6, 3)
    expect(peakDb).toBeLessThanOrEqual(-6 + 1e-6)
    expect(toDb(peakOf(audio.channels))).toBeCloseTo(peakDb, 6)
    expect(rmsDb).toBeGreaterThan(-30)
    // Both notes sound: the first alone, then the two together.
    expect(toDb(rms(audio, 0.1, 0.4))).toBeGreaterThan(-30)
    expect(rms(audio, 0.6, 0.9)).toBeGreaterThan(rms(audio, 0.1, 0.4))
    // It ends on its fade, at nothing.
    expect(Math.abs(audio.channels[0].at(-1)!)).toBeLessThan(1e-6)
    expect(toDb(rms(audio, 1.99, 2))).toBeLessThan(-60)
  })

  it('renders at the rate it is given and at the peak the recipe asks for', async () => {
    const audio = await renderMadeSound(sound({ durationSec: 0.5, peakDb: -20 }), {
      ...context,
      sampleRate: 44_100,
    })
    expect(audio.sampleRate).toBe(44_100)
    expect(audio.channels[0]).toHaveLength(22_050)
    const { peakDb } = measureLevel(audio)
    expect(peakDb).toBeCloseTo(-20, 3)
    expect(peakDb).toBeLessThanOrEqual(-20 + 1e-6)
  })

  it('leaves silence silent instead of bringing it up to the peak', async () => {
    const audio = await renderMadeSound(
      sound({ durationSec: 0.5, notes: [{ note: 60, atSec: 0, durSec: 0.4, gain: 0 }] }),
      context,
    )
    expect(audio.channels[0]).toHaveLength(RATE / 2)
    expect(measureLevel(audio).peakDb).toBe(-Infinity)
  })

  it('drops skipSec from the front, so the sound starts with its notes already sounding', async () => {
    const held = sound({ notes: [{ note: 60, atSec: 0, durSec: 4 }], durationSec: 1, fadeOutSec: 0 })
    const fromStart = await renderMadeSound(held, context)
    const skipped = await renderMadeSound({ ...held, skipSec: 1 }, context)
    expect(skipped.channels[0]).toHaveLength(RATE)
    // The attack is in the first render's opening and gone from the second's.
    expect(rms(fromStart, 0, 0.002)).toBeLessThan(rms(fromStart, 0.5, 0.502) / 4)
    expect(rms(skipped, 0, 0.002)).toBeGreaterThan(rms(skipped, 0.5, 0.502) / 2)
  })

  it('loops without a seam when the recipe has a crossfade: same length, no fade, the end runs into the start', async () => {
    const held = sound({
      notes: [
        { note: 60, atSec: 0, durSec: 10 },
        { note: 67, atSec: 0, durSec: 10 },
      ],
      skipSec: 1,
    })
    const ending = await renderMadeSound(held, context)
    const looping = await renderMadeSound({ ...held, loopCrossfadeSec: 0.5 }, context)
    // The crossfade is folded over the start: the loop is as long as asked, not longer.
    expect(looping.channels[0]).toHaveLength(2 * RATE)
    expect(measureLevel(looping).peakDb).toBeCloseTo(-6, 3)

    const seam = (audio: PlanarAudio) => Math.abs(audio.channels[0][0] - audio.channels[0].at(-1)!)
    // A sound that ends fades to nothing, so repeating it would jump back in.
    expect(Math.abs(ending.channels[0].at(-1)!)).toBeLessThan(1e-6)
    expect(seam(ending)).toBeGreaterThan(4 * largestStep(ending.channels[0]))
    // A loop is not faded (the recipe's fadeOutSec is ignored), and going from
    // its last frame to its first is a step like any other inside it.
    expect(rms(looping, 1.95, 2)).toBeGreaterThan(rms(looping, 1, 1.05) / 2)
    expect(seam(looping)).toBeLessThanOrEqual(largestStep(looping.channels[0]))
  })

  it('runs the instrument through the patch’s effects', async () => {
    const brief = (effects: PatchDevice[] = []) =>
      sound({
        patch: patch({ deviceId: BUILT_IN_INSTRUMENT }, effects),
        notes: [{ note: 60, atSec: 0, durSec: 0.3 }],
      })
    const echo: PatchDevice = { deviceId: 'tape-echo', preset: 'Three heads', params: { mix: 0.5 } }
    const dry = await renderMadeSound(brief(), context)
    const again = await renderMadeSound(brief(), context)
    const echoed = await renderMadeSound(brief([echo]), context)
    // A render is repeatable, so a difference is the effect's doing.
    expect(again.channels[0]).toEqual(dry.channels[0])
    expect(echoed.channels[0]).toHaveLength(dry.channels[0].length)
    expect(echoed.channels[0]).not.toEqual(dry.channels[0])
    expect(measureLevel(echoed).peakDb).toBeCloseTo(-6, 3)
    // The note lets go at 0.3 s: a second later the dry sine is gone and the echoes are not.
    expect(toDb(rms(dry, 1.3, 1.9))).toBeLessThan(-80)
    expect(toDb(rms(echoed, 1.3, 1.9))).toBeGreaterThan(-40)
    // A bypassed effect is not heard.
    const bypassed = await renderMadeSound(brief([{ ...echo, bypass: true }]), context)
    expect(toDb(rms(bypassed, 1.3, 1.9))).toBeLessThan(-80)
  })

  it('runs a source through an effect chain when the patch has no instrument', async () => {
    const recipe = sound({
      patch: patch(undefined, [{ deviceId: 'tape-echo', preset: 'Three heads', params: { mix: 0.5 } }]),
      notes: [],
      source: 7,
    })
    const audio = await renderMadeSound(recipe, { ...context, source: tone(1) })
    expect(audio.channels).toHaveLength(2)
    expect(audio.channels[0]).toHaveLength(2 * RATE)
    expect(measureLevel(audio).peakDb).toBeCloseTo(-6, 3)
    // The source is a second long; what sounds after it is the chain ringing out.
    expect(toDb(rms(audio, 0.2, 0.8))).toBeGreaterThan(-20)
    expect(toDb(rms(audio, 1.3, 1.8))).toBeGreaterThan(-50)
    expect(rms(audio, 1.3, 1.8)).toBeLessThan(rms(audio, 0.2, 0.8))
  })

  it('plays the source on a sample instrument', async () => {
    const recipe = sound({ patch: patch({ deviceId: 'sampler' }), source: 7 })
    const high = await renderMadeSound(recipe, { ...context, source: tone(1, 880) })
    const low = await renderMadeSound(recipe, { ...context, source: tone(1, 220) })
    expect(high.channels[0]).toHaveLength(2 * RATE)
    expect(measureLevel(high).peakDb).toBeCloseTo(-6, 3)
    // What it is given is what it plays.
    expect(high.channels[0]).not.toEqual(low.channels[0])
  })

  it('refuses effects alone with no sound to run through them', async () => {
    const recipe = sound({ patch: patch(undefined, [{ deviceId: 'tape-echo' }]), notes: [], source: 7 })
    await expect((async () => renderMadeSound(recipe, context))()).rejects.toThrow(
      '"Test sound" has no sound to run through its effects',
    )
  })

  it('refuses a sample instrument with no sound to play', async () => {
    for (const deviceId of SAMPLE_DEVICE_IDS) {
      const recipe = sound({ patch: patch({ deviceId }), source: 7 })
      await expect((async () => renderMadeSound(recipe, context))()).rejects.toThrow(
        `"Test sound" has no sound for its ${deviceId} to play`,
      )
    }
  })

  it('fails on a device it cannot render instead of leaving it out', async () => {
    const recipe = sound({ patch: patch({ deviceId: BUILT_IN_INSTRUMENT }, [{ deviceId: 'no-such-echo' }]) })
    await expect((async () => renderMadeSound(recipe, context))()).rejects.toThrow()
  })

  it('stops when its signal aborts', async () => {
    const controller = new AbortController()
    const pending = renderMadeSound(sound({ durationSec: 30 }), { ...context, signal: controller.signal })
    controller.abort()
    await expect(pending).rejects.toThrow()
  })
})

describe('a generated sound in a tuning', () => {
  const C_MAJOR = { root: 0, mode: 'major' } as const
  const JUST = { tuning: 'just', root: 0 } as const

  it('renders a drone of steady tones as the generator does, tuned and a whole number of cycles in its loop again', async () => {
    // A drone of steady tones, found by its seed: the third of the first seeds is one.
    const asked = { seed: 3, kind: 'drone' as const, key: C_MAJOR }
    const drone = generateSound(asked)
    expect(drone.steady).toBe(true)
    const recipe = generatedRecipe(MADE_SAMPLE_ID_BASE + 40, asked, C_MAJOR)
    const [made, generated, equal, plain] = await Promise.all([
      renderMadeSound(recipe, { ...context, keyTuning: JUST }),
      renderGeneratedSound(drone, { ...context, describe: describeFactoryDevice, keyTuning: JUST }),
      renderMadeSound(recipe, { ...context, keyTuning: { tuning: 'equal', root: 0 } }),
      renderMadeSound(recipe, context),
    ])
    expect(made.channels[0]).toEqual(generated.channels[0])
    expect(made.channels[0]).not.toEqual(plain.channels[0])
    // Under Equal it is the render it always was.
    expect(equal.channels[0]).toEqual(plain.channels[0])
  })

  it('names the root of the chord it is played on, also where a change of key moved it off the diminished chord', () => {
    const onIi = generatedRecipe(MADE_SAMPLE_ID_BASE + 41, { seed: 5, kind: 'pad', degree: 1 }, C_MAJOR)
    expect(generatedChordRoot(onIi)).toBe(2)
    // In A minor the chord numbered 1 is B diminished: the pad is made again on the D minor chord a third above.
    const inAMinor = recipeInKey(onIi, { root: 9, mode: 'minor' })!
    expect(inAMinor.generated).toMatchObject({ degree: 1, key: { root: 9, mode: 'minor' } })
    expect(generatedChordRoot(inAMinor)).toBe(2)
    // One asked for on the diminished chord stands on it.
    const onB = generatedRecipe(MADE_SAMPLE_ID_BASE + 42, { seed: 5, kind: 'pad', degree: 6 }, C_MAJOR)
    expect(generatedChordRoot(onB)).toBe(11)
    expect(generatedChordRoot({ ...onIi, generated: undefined })).toBeNull()
  })
})
