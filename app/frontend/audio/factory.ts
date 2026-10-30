// The factory bank as the workstation uses it: the library's instrument
// presets and effect chains, presets for the app's own sine core, and the
// renders behind "hear it before you load it". Everything is rendered offline
// from the same device modules the engine plays, so a preview needs no track,
// instrument or effect of the session. The sounds to paint with are listed in
// factory-sounds.ts. Boundary rule (plan KTD-8 / R16): this module imports
// nothing from Inertia, pages, or server state.

import type { DeviceDescriptor, Patch, PatchDevice, PlanarAudio } from '@kieranklaassen/live-mix'
import {
  FACTORY_CHAINS,
  FACTORY_PEAK_DB,
  FACTORY_PRESETS,
  FACTORY_PRESET_CATEGORIES,
  PREVIEW_SECONDS,
  STOCK_WASM_DEVICES,
  previewPhrase,
  renderChainPreview,
  renderFactorySound,
  renderPatch,
  renderPresetPreview,
  type FactoryChain,
  type FactoryPreset,
  type FactoryPresetCategory,
  type FactorySound,
  type KeyTuning,
  type Phrase,
  type RenderPatchOptions,
} from '@kieranklaassen/live-mix/dsp'

import { BUILT_IN_INSTRUMENT } from './arrangement-score'
import { currentDeviceId } from './device-ids'
import { packChainById, packPresetById } from './factory-packs'
import { SINE_DESCRIPTOR } from './instrument'
import { INSTRUMENT_KEY_GAIN, SINE_KEY_GAIN } from './key-gain'

// The sine core ---------------------------------------------------------------

export { SINE_DESCRIPTOR }

const descriptors = new Map<string, DeviceDescriptor>([
  ...STOCK_WASM_DEVICES.map((descriptor): [string, DeviceDescriptor] => [
    descriptor.id,
    descriptor,
  ]),
  [BUILT_IN_INSTRUMENT, SINE_DESCRIPTOR],
])

/**
 * Every device a factory patch can name: the library's, and the sine core. A
 * device that was renamed is found under the id it had too (`device-ids.ts`),
 * and what comes back carries the id of today.
 */
export function describeFactoryDevice(deviceId: string): DeviceDescriptor | undefined {
  return descriptors.get(deviceId) ?? descriptors.get(currentDeviceId(deviceId))
}

/** What the preset list calls an instrument. */
export function instrumentName(deviceId: string): string {
  return describeFactoryDevice(deviceId)?.name ?? deviceId
}

/**
 * The sine core's level in a preset. At its default a held chord sums past
 * full scale; here five keys peak near -8 dBFS, about where the library's
 * presets sit, so a preset is as loud as the one before it in the list.
 */
export const SINE_PRESET_GAIN = 0.2

const SINE: FactoryPreset['instrument'] = {
  deviceId: BUILT_IN_INSTRUMENT,
  params: { gain: SINE_PRESET_GAIN },
}

/**
 * The sine has no tone settings of its own, so its presets are what it is
 * played through. Only clean stages follow it: its level rises with every
 * held note, and a drive stage would hear a chord as a different sound.
 */
export const SINE_PRESETS: readonly FactoryPreset[] = [
  {
    id: 'sine-concert-hall',
    name: 'Sine in a hall',
    category: 'keys',
    description: 'Plain sine tones, widened a little and set in a concert hall.',
    instrument: SINE,
    effects: [
      { deviceId: 'chorus', preset: 'Subtle widener' },
      { deviceId: 'hall-reverb', preset: 'Hall', params: { mix: 0.4 } },
    ],
  },
  {
    id: 'sine-three-heads',
    name: 'Sine tape echoes',
    category: 'keys',
    description: 'Each note repeats off three tape heads and falls into a small plate.',
    instrument: SINE,
    effects: [
      { deviceId: 'tape-echo', preset: 'Three heads', params: { drive: 0.1, mix: 0.35 } },
      { deviceId: 'plate-reverb', preset: 'Small plate', params: { mix: 0.3 } },
    ],
  },
  {
    id: 'sine-halo',
    name: 'Sine halo',
    category: 'pad',
    description: 'Held sines under a reverb that climbs an octave with every pass.',
    instrument: SINE,
    effects: [
      { deviceId: 'shimmer', preset: 'Rising choir', params: { mix: 0.45, decay: 10 } },
      { deviceId: 'stereo-widener', preset: 'Wide' },
    ],
  },
  {
    id: 'sine-slow-drift',
    name: 'Drifting sines',
    category: 'pad',
    description: 'Sines that detune slowly against themselves and pan across a large space.',
    instrument: SINE,
    effects: [
      { deviceId: 'chorus', preset: 'Slow drift', params: { mix: 0.5 } },
      { deviceId: 'tremolo', preset: 'Slow pan', params: { depth: 0.5 } },
      { deviceId: 'expanse', preset: 'Open space', params: { mix: 0.45, decay: 14 } },
    ],
  },
]

/** The instrument presets that come with the page: the sine's, then the library's bank. The packs' follow them (factory-packs.ts). */
export const PRESETS: readonly FactoryPreset[] = [...SINE_PRESETS, ...FACTORY_PRESETS]
/** The effect chains that come with the page: the library's bank. The packs' follow them (factory-packs.ts). */
export const CHAINS: readonly FactoryChain[] = FACTORY_CHAINS

const presetsById = new Map(PRESETS.map((preset) => [preset.id, preset]))
const chainsById = new Map(CHAINS.map((chain) => [chain.id, chain]))

/** A preset of the bank, or of a pack once the packs have arrived (factory-packs.ts). */
export function presetById(id: string): FactoryPreset | undefined {
  return presetsById.get(id) ?? packPresetById(id)
}

/** A chain of the bank, or of a pack once the packs' chains have arrived (factory-packs.ts). */
export function chainById(id: string): FactoryChain | undefined {
  return chainsById.get(id) ?? packChainById(id)
}

// Rendering -------------------------------------------------------------------

export interface FactoryRenderContext {
  /** The engine's rate, so what is rendered plays and paints without resampling. */
  sampleRate: number
  signal?: AbortSignal
  /** How a device module is compiled; tests read the modules from disk. */
  compile?: RenderPatchOptions['compile']
  /** Milliseconds rendered before the thread is handed back (the library's default on a page); 0 in a worker, which renders in one go. */
  sliceMs?: number
}

/** The sine takes a note's gain as amplitude, so its phrase is played as softly as the keys play it. */
export function sinePhrase(phrase: Phrase): Phrase {
  const scale = SINE_KEY_GAIN / INSTRUMENT_KEY_GAIN
  return {
    notes: phrase.notes.map((note) => ({
      ...note,
      gain: (note.gain ?? INSTRUMENT_KEY_GAIN) * scale,
    })),
  }
}

/** An instrument with its effects: a factory preset, or one made in the app (made-library.ts). */
export type PresetPatch = Patch & { instrument: PatchDevice }
/** Effects alone: a factory chain, or one made in the app. */
export type ChainPatch = Patch & { instrument?: undefined }

const PRESET_CATEGORIES = new Set<string>(FACTORY_PRESET_CATEGORIES.map((category) => category.id))

/** The phrase a preset is heard on goes by its category; one the bank does not name plays the pad's. */
function previewCategory(preset: PresetPatch): FactoryPreset {
  const category = PRESET_CATEGORIES.has(preset.category)
    ? (preset.category as FactoryPresetCategory)
    : 'pad'
  return { ...preset, category }
}

/** The phrase a preset is heard on: its category's, as softly as the keys play it where the instrument is the sine. */
export function presetPhrase(patch: PresetPatch): Phrase {
  const phrase = previewPhrase(previewCategory(patch))
  return patch.instrument.deviceId === BUILT_IN_INSTRUMENT ? sinePhrase(phrase) : phrase
}

/**
 * Tells a patch from an edited one of the same id, for the preview cache: a
 * made preset saved again must not play what it sounded like before.
 */
export function patchStamp(patch: Patch): string {
  const text = JSON.stringify(patch)
  let hash = 5381
  for (let index = 0; index < text.length; index += 1) {
    hash = ((hash << 5) + hash + text.charCodeAt(index)) | 0
  }
  return `${patch.id}:${(hash >>> 0).toString(36)}`
}

/**
 * Eight seconds of a preset playing its phrase: what Play in the preset list
 * sounds. A sample instrument (granular synth, sampler) plays `sample`, the
 * way it plays the brush once loaded.
 */
export function renderPreset(
  patch: PresetPatch,
  context: FactoryRenderContext,
  sample?: PlanarAudio,
): Promise<PlanarAudio> {
  const preset = previewCategory(patch)
  const options = { ...context, describe: describeFactoryDevice }
  if (preset.instrument.deviceId !== BUILT_IN_INSTRUMENT) {
    return renderPresetPreview(preset, { ...options, sample })
  }
  return renderPatch(preset, {
    ...options,
    phrase: sinePhrase(previewPhrase(preset)),
    durationSec: PREVIEW_SECONDS,
    fadeOutSec: 0.25,
    normalizePeakDb: FACTORY_PEAK_DB,
  })
}

/**
 * Eight seconds of a chain at work: on `input` when the session has a sound
 * to run through it, else on the library's dry electric piano.
 */
export function renderChain(
  chain: ChainPatch,
  context: FactoryRenderContext,
  input?: PlanarAudio,
): Promise<PlanarAudio> {
  // A chain's category only says where a list puts it; the render does not read it.
  return renderChainPreview(chain as FactoryChain, {
    ...context,
    describe: describeFactoryDevice,
    input,
  })
}

/**
 * A factory sound in full, ready to be kept as a sample: in the bank's own
 * key, or `transpose` semitones from it (the key of the piece, see
 * generated-sounds.ts). One that keeps time (a drum loop, a pulse) is played
 * at `bpm`, the tempo of the piece, in place of the tempo it is written at:
 * its notes come closer together or further apart, and nothing is stretched.
 * In `keyTuning` (the piece's tuning, see render-jobs.ts) its notes are tuned
 * once they are in the key; absent or Equal, it renders as it always did.
 */
export function renderSound(
  sound: FactorySound,
  context: FactoryRenderContext,
  transpose = 0,
  bpm?: number,
  keyTuning?: KeyTuning,
): Promise<PlanarAudio> {
  const tuned = keyTuning && keyTuning.tuning !== 'equal' ? { keyTuning } : {}
  return renderFactorySound(sound, { ...context, describe: describeFactoryDevice, transpose, bpm, ...tuned })
}

/** The start of a decoded sample (all of it without `seconds`) as planar audio; the buffer is not copied. */
export function planarFromSample(buffer: AudioBuffer, seconds = Infinity): PlanarAudio {
  const frames = Math.min(buffer.length, Math.round(seconds * buffer.sampleRate))
  const channels = Array.from({ length: Math.min(2, buffer.numberOfChannels) }, (_, index) =>
    buffer.getChannelData(index).subarray(0, frames),
  )
  return { channels, sampleRate: buffer.sampleRate }
}

/**
 * Rendered previews, kept so a second Play is instant, and so one readied
 * while the pointer was on its row is there when Play is pressed. Only the
 * newest `limit` stay: eight seconds of stereo is three megabytes.
 */
export class PreviewCache {
  private readonly entries = new Map<string, PlanarAudio>()

  constructor(private readonly limit = 24) {}

  /** True when the preview is held, without counting as a use of it. */
  has(key: string): boolean {
    return this.entries.has(key)
  }

  get(key: string): PlanarAudio | undefined {
    const audio = this.entries.get(key)
    if (!audio) return undefined
    // Re-insert so the entry counts as the newest.
    this.entries.delete(key)
    this.entries.set(key, audio)
    return audio
  }

  set(key: string, audio: PlanarAudio): void {
    this.entries.delete(key)
    this.entries.set(key, audio)
    for (const oldest of this.entries.keys()) {
      if (this.entries.size <= this.limit) break
      this.entries.delete(oldest)
    }
  }

  get size(): number {
    return this.entries.size
  }
}
