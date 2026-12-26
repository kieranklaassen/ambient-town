// The factory bank on the app's side: the sine core's presets, the factory
// sounds as samples, and the renders behind preview and painting. Renders run
// the real committed modules (engine.wasm and the library's devices), so what
// is asserted here is what a browser would play.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it, vi } from 'vitest'

import { DeviceRegistry, validatePatch, type PlanarAudio } from '@kieranklaassen/live-mix'
import {
  CHAIN_PREVIEW_INPUT_SECONDS,
  FACTORY_PEAK_DB,
  FACTORY_PRESETS,
  FACTORY_SOUNDS,
  PREVIEW_SECONDS,
  canRenderPatch,
  peakOf,
  registerStockWasmDevices,
  renderPatch,
  type RenderPatchOptions,
} from '@kieranklaassen/live-mix/dsp'
import { MockAudioBuffer } from '@kieranklaassen/live-mix/testing'

import {
  CHAINS,
  PRESETS,
  PreviewCache,
  SINE_DESCRIPTOR,
  SINE_PRESETS,
  chainById,
  describeFactoryDevice,
  instrumentName,
  planarFromSample,
  presetById,
  renderChain,
  renderPreset,
  renderSound,
} from './factory'
import {
  FACTORY_SAMPLES,
  FACTORY_SAMPLE_ID_BASE,
  factorySample,
  factorySampleId,
  factorySoundFromUrl,
  factorySoundUrl,
  isFactoryUrl,
} from './factory-sounds'
import { SINE_GAIN } from './key-gain'
import { BUILT_IN_INSTRUMENT, SINE_KEY_GAIN } from './live-engine'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))

const here = dirname(fileURLToPath(import.meta.url))
const libraryWasm = join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm')

/** Node cannot fetch the modules' urls, so they are read from where they are committed. */
const compile: NonNullable<RenderPatchOptions['compile']> = async (_source, descriptor) =>
  WebAssembly.compile(
    await readFile(
      descriptor.id === BUILT_IN_INSTRUMENT
        ? join(here, 'engine.wasm')
        : join(libraryWasm, `${descriptor.id}.wasm`),
    ),
  )

const context = { sampleRate: 48000, compile }
const toDb = (value: number) => 20 * Math.log10(value)

function rms(audio: PlanarAudio, fromSec: number, toSec: number): number {
  const from = Math.round(fromSec * audio.sampleRate)
  const to = Math.min(audio.channels[0].length, Math.round(toSec * audio.sampleRate))
  let sum = 0
  for (const channel of audio.channels) {
    for (let i = from; i < to; i += 1) sum += channel[i] * channel[i]
  }
  return Math.sqrt(sum / ((to - from) * audio.channels.length))
}

describe('factory sounds as samples', () => {
  it('gives every sound an id above the server’s and a url that names it', () => {
    expect(FACTORY_SAMPLES).toHaveLength(FACTORY_SOUNDS.length)
    expect(new Set(FACTORY_SAMPLES.map((sample) => sample.id)).size).toBe(FACTORY_SAMPLES.length)
    for (const sample of FACTORY_SAMPLES) {
      expect(sample.id).toBe(FACTORY_SAMPLE_ID_BASE + sample.sound.number)
      expect(sample.id).toBe(factorySampleId(sample.sound))
      expect(sample.name).toBe(sample.sound.name)
      expect(sample.url).toBe(`factory:${sample.sound.id}`)
      expect(factorySoundFromUrl(sample.url)).toBe(sample.sound)
      expect(factorySample(sample.id)).toBe(sample)
      // The id survives the float32 a clip's source id never is: it is an exact integer.
      expect(Number.isSafeInteger(sample.id)).toBe(true)
    }
  })

  it('tells a factory url from the others and knows only the sounds the bank has', () => {
    const [first] = FACTORY_SOUNDS
    expect(isFactoryUrl(factorySoundUrl(first))).toBe(true)
    expect(isFactoryUrl('/rails/active_storage/blobs/1/pad.wav')).toBe(false)
    expect(isFactoryUrl('blob:http://localhost/abc')).toBe(false)
    expect(factorySoundFromUrl('factory:no-such-sound')).toBeUndefined()
    expect(factorySoundFromUrl('factory:')).toBeUndefined()
    expect(factorySoundFromUrl(`/factory:${first.id}`)).toBeUndefined()
    expect(factorySample(7)).toBeUndefined()
  })
})

describe('the preset and chain lists', () => {
  const registry = new DeviceRegistry()
  registerStockWasmDevices(registry)
  registry.register(SINE_DESCRIPTOR)

  it('lists the sine’s presets first, then the library’s, with no id or name twice', () => {
    expect(PRESETS.slice(0, SINE_PRESETS.length)).toEqual(SINE_PRESETS)
    expect(PRESETS).toHaveLength(SINE_PRESETS.length + FACTORY_PRESETS.length)
    const ids = [...PRESETS, ...CHAINS].map((patch) => patch.id)
    expect(new Set(ids).size).toBe(ids.length)
    const names = PRESETS.map((preset) => preset.name.toLowerCase())
    expect(new Set(names).size).toBe(names.length)
    expect(presetById(SINE_PRESETS[0].id)).toBe(SINE_PRESETS[0])
    expect(chainById(CHAINS[0].id)).toBe(CHAINS[0])
    expect(presetById('no-such-preset')).toBeUndefined()
  })

  it('describes the sine core beside the library’s devices', () => {
    expect(describeFactoryDevice(BUILT_IN_INSTRUMENT)).toBe(SINE_DESCRIPTOR)
    expect(SINE_DESCRIPTOR.id).toBe(BUILT_IN_INSTRUMENT)
    expect(SINE_DESCRIPTOR.category).toBe('instrument')
    expect(instrumentName(BUILT_IN_INSTRUMENT)).toBe('Sine')
    expect(instrumentName('string-machine')).toBe('String Machine')
    expect(describeFactoryDevice('no-such-device')).toBeUndefined()
  })

  it.each(SINE_PRESETS.map((preset) => [preset.id, preset] as const))(
    'holds the sine preset %s to the bank’s rules',
    (_id, preset) => {
      expect(preset.id).toMatch(/^[a-z0-9]+(-[a-z0-9]+)*$/)
      expect(preset.name.length).toBeLessThanOrEqual(24)
      expect(preset.description).toMatch(/^[A-Z].{24,}\.$/)
      expect(preset.instrument.deviceId).toBe(BUILT_IN_INSTRUMENT)
      expect(preset.instrument.params).toEqual({ gain: SINE_GAIN })
      expect(preset.effects.length).toBeGreaterThanOrEqual(1)
      expect(preset.effects.length).toBeLessThanOrEqual(4)
      expect(validatePatch(preset, registry)).toEqual([])
      expect(canRenderPatch(preset, describeFactoryDevice)).toBe(true)
    },
  )
})

describe('rendering', () => {
  it.each(SINE_PRESETS.map((preset) => [preset.id, preset] as const))(
    'renders the sine preset %s: eight seconds at the bank’s level, ringing after the notes',
    async (_id, preset) => {
      const audio = await renderPreset(preset, context)
      expect(audio.sampleRate).toBe(48000)
      expect(audio.channels).toHaveLength(2)
      expect(audio.channels[0]).toHaveLength(PREVIEW_SECONDS * 48000)
      expect(toDb(peakOf(audio.channels))).toBeCloseTo(FACTORY_PEAK_DB, 1)
      // The phrases let go by 5.5 s: what sounds after that is the preset's space.
      expect(toDb(rms(audio, 6, 7))).toBeGreaterThan(-60)

      // Five keys held, as the keys play them and with nothing made up afterwards:
      // inside the level the library holds its own presets to.
      const raw = await renderPatch(preset, {
        ...context,
        describe: describeFactoryDevice,
        durationSec: 4,
        phrase: {
          notes: [0, 4, 7, 11, 14].map((step) => ({
            atSec: 0,
            durSec: 4,
            note: 60 + step,
            gain: SINE_KEY_GAIN,
          })),
        },
      })
      expect(toDb(peakOf(raw.channels))).toBeLessThan(-3)
      expect(toDb(rms(raw, 2, 4))).toBeGreaterThan(-36)
      expect(toDb(rms(raw, 2, 4))).toBeLessThan(-12)
    },
    30_000,
  )

  it('renders a library preset, and a sample instrument on the sample it is given', async () => {
    const strings = FACTORY_PRESETS.find((preset) => preset.instrument.deviceId === 'string-machine')!
    const audio = await renderPreset(strings, context)
    expect(audio.channels[0]).toHaveLength(PREVIEW_SECONDS * 48000)
    expect(toDb(peakOf(audio.channels))).toBeCloseTo(FACTORY_PEAK_DB, 1)

    const sampler = FACTORY_PRESETS.find((preset) => preset.instrument.deviceId === 'sampler')
    if (!sampler) return
    const tone = Float32Array.from({ length: 48000 }, (_, i) => 0.5 * Math.sin((2 * Math.PI * 440 * i) / 48000))
    const builtIn = await renderPreset(sampler, context)
    const given = await renderPreset(sampler, context, { sampleRate: 48000, channels: [tone] })
    expect(given.channels[0]).not.toEqual(builtIn.channels[0])
  }, 30_000)

  it('renders a chain on the dry piano, or on the start of a sound it is given', async () => {
    const [chain] = CHAINS
    const onPiano = await renderChain(chain, context)
    expect(onPiano.channels[0]).toHaveLength(PREVIEW_SECONDS * 48000)
    expect(toDb(peakOf(onPiano.channels))).toBeCloseTo(FACTORY_PEAK_DB, 1)

    // Twenty seconds of tone: only the first six go in, and the chain rings out after them.
    const tone = Float32Array.from({ length: 20 * 48000 }, (_, i) => 0.5 * Math.sin((2 * Math.PI * 220 * i) / 48000))
    const onTone = await renderChain(chain, context, { sampleRate: 48000, channels: [tone] })
    expect(onTone.channels[0]).toHaveLength(PREVIEW_SECONDS * 48000)
    expect(onTone.channels[0]).not.toEqual(onPiano.channels[0])
    const during = rms(onTone, 1, CHAIN_PREVIEW_INPUT_SECONDS - 1)
    const after = rms(onTone, CHAIN_PREVIEW_INPUT_SECONDS + 1, PREVIEW_SECONDS - 0.5)
    expect(after).toBeLessThan(during)
  }, 30_000)

  it('renders a factory sound at its length, ready to be a sample', async () => {
    const sound = FACTORY_SOUNDS.find((entry) => entry.source === undefined)!
    const audio = await renderSound(sound, context)
    expect(audio.channels[0]).toHaveLength(Math.round(sound.durationSec * 48000))
    expect(toDb(peakOf(audio.channels))).toBeCloseTo(FACTORY_PEAK_DB, 1)
  }, 30_000)

  it('stops a render when its signal aborts', async () => {
    const controller = new AbortController()
    const pending = renderPreset(SINE_PRESETS[0], { ...context, signal: controller.signal })
    controller.abort()
    await expect(pending).rejects.toThrow()
  })
})

describe('planarFromSample', () => {
  it('views the start of a decoded sample without copying it', () => {
    const buffer = new MockAudioBuffer(3, 48000, 48000) as unknown as AudioBuffer
    buffer.getChannelData(0)[10] = 0.5
    const start = planarFromSample(buffer, 0.5)
    expect(start.sampleRate).toBe(48000)
    // A third channel has nowhere to go in a stereo device.
    expect(start.channels).toHaveLength(2)
    expect(start.channels[0]).toHaveLength(24000)
    expect(start.channels[0][10]).toBe(0.5)
    expect(start.channels[0].buffer).toBe(buffer.getChannelData(0).buffer)

    expect(planarFromSample(buffer).channels[0]).toHaveLength(48000)
    expect(planarFromSample(buffer, 5).channels[0]).toHaveLength(48000)
  })
})

describe('PreviewCache', () => {
  const audio = (value: number): PlanarAudio => ({
    sampleRate: 48000,
    channels: [new Float32Array([value])],
  })

  it('keeps the newest renders and drops the one unused longest', () => {
    const cache = new PreviewCache(2)
    const [a, b, c] = [audio(1), audio(2), audio(3)]
    cache.set('a', a)
    cache.set('b', b)
    // Reading a makes b the oldest.
    expect(cache.get('a')).toBe(a)
    cache.set('c', c)
    expect(cache.size).toBe(2)
    expect(cache.get('b')).toBeUndefined()
    expect(cache.get('a')).toBe(a)
    expect(cache.get('c')).toBe(c)
    // Setting a key again replaces it without growing.
    cache.set('c', a)
    expect(cache.size).toBe(2)
    expect(cache.get('c')).toBe(a)
  })
})
