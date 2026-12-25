// The app's synth as a live-mix WasmDevice: engine.wasm hosted by the
// app-local processor (sine voices, sample audition voice). Boundary rule
// (plan KTD-8 / R16): this module imports nothing from Inertia, pages, or
// server-derived state.
//
// The core is a device like the library's: it is in the engine's registry as
// the instrument `sine`, which is what an arrangement names when the keys play
// it, and the renderer makes one whenever a document asks for it.

import {
  WasmDevice,
  defineWasmDevice,
  wasmDeviceDescriptor,
  type ParamSpec,
  type WasmDeviceDescriptor,
  type WasmDeviceOptions,
} from '@kieranklaassen/live-mix/dsp'

import { BUILT_IN_INSTRUMENT } from './arrangement-score'
import processorUrl from './instrument-processor?worker&url'
import wasmUrl from './engine.wasm?url'
import { INSTRUMENT_PROCESSOR_NAME, PARAM, type InstrumentMessage } from './messages'

export const INSTRUMENT_PARAMS = {
  gain: { id: PARAM.gain, name: 'Gain', min: 0, max: 2, default: 1, taper: 'linear', unit: '' },
} as const satisfies Record<string, ParamSpec>

export const INSTRUMENT_DEVICE = defineWasmDevice({
  id: BUILT_IN_INSTRUMENT,
  wasm: () => wasmUrl,
  params: INSTRUMENT_PARAMS,
  processor: { name: INSTRUMENT_PROCESSOR_NAME, url: () => processorUrl },
})

export type InstrumentParams = typeof INSTRUMENT_PARAMS
export type InstrumentDevice = WasmDevice<InstrumentParams>

/**
 * Frames the core's audition voice holds (`SampleVoice::kMaxFrames`,
 * engine/src/sample_voice.h): about 43 seconds at 48 kHz. It plays no more of
 * a sound than this, so no more is sent to it.
 */
export const AUDITION_MAX_FRAMES = 1 << 21

/**
 * How long the audition voice sounds for: the length of the sound, or as much
 * of it as the voice holds. The voice does not say when it is done, so
 * whatever waits for its end counts this long.
 */
export function auditionSeconds(audioBuffer: AudioBuffer): number {
  return Math.min(audioBuffer.duration, AUDITION_MAX_FRAMES / audioBuffer.sampleRate)
}

/**
 * Ships decoded PCM to the core's single audition voice (codec-free core,
 * plan KTD-6 / R17): as much of the sound as the voice holds. A long file is
 * not gone through to its end on the calling thread, nor handed to the audio
 * thread whole, for a voice that plays its first 43 seconds.
 */
export function loadSampleIntoInstrument(device: InstrumentDevice, audioBuffer: AudioBuffer): void {
  const frames = Math.min(audioBuffer.length, AUDITION_MAX_FRAMES)
  const channels: 1 | 2 = audioBuffer.numberOfChannels >= 2 ? 2 : 1

  let pcm: Float32Array
  if (channels === 2) {
    const left = audioBuffer.getChannelData(0)
    const right = audioBuffer.getChannelData(1)
    pcm = new Float32Array(frames * 2)
    for (let i = 0; i < frames; i++) {
      pcm[i * 2] = left[i]
      pcm[i * 2 + 1] = right[i]
    }
  } else {
    pcm = audioBuffer.getChannelData(0).slice(0, frames)
  }

  device.postMessage(
    { type: 'load-sample', frames, channels, pcm } satisfies InstrumentMessage,
    [pcm.buffer],
  )
}

/** Plays the loaded sample from its start, at `level` (a gain; 1 is the sound as it is) from its first frame. */
export function playInstrumentSample(device: InstrumentDevice, level = 1): void {
  device.postMessage((level === 1 ? { type: 'play-sample' } : { type: 'play-sample', level }) satisfies InstrumentMessage)
}

/** Takes the sample that is playing to `level`, quickly and without a step. With none playing it does nothing. */
export function setInstrumentSampleLevel(device: InstrumentDevice, level: number): void {
  device.postMessage({ type: 'sample-level', level } satisfies InstrumentMessage)
}

export function stopInstrumentSample(device: InstrumentDevice): void {
  device.postMessage({ type: 'stop-sample' } satisfies InstrumentMessage)
}

export function createInstrument(
  context: BaseAudioContext,
  options: WasmDeviceOptions<InstrumentParams> = {},
): Promise<InstrumentDevice> {
  return WasmDevice.create(context, INSTRUMENT_DEVICE, options)
}

// How the cores on one context are loaded. A registry is shared by the engine
// that plays and the one a bounce renders with, each on a context of its own,
// so the overrides are kept by context and not in the descriptor.
const loading = new WeakMap<BaseAudioContext, WasmDeviceOptions<InstrumentParams>>()

/** Device-loading overrides for every sine core made on `context` (tests hand in a compiled module). */
export function loadInstrumentsWith(
  context: BaseAudioContext,
  options: WasmDeviceOptions<InstrumentParams> | undefined,
): void {
  if (options) loading.set(context, options)
  else loading.delete(context)
}

/** The sine core as the registry lists it: the instrument a new arrangement plays. */
export const SINE_DESCRIPTOR: WasmDeviceDescriptor<InstrumentParams> = {
  ...wasmDeviceDescriptor(INSTRUMENT_DEVICE, {
    name: 'Sine',
    category: 'instrument',
    description: 'Pure tones: the built-in sine voices.',
  }),
  // Its bend is the pitch, its press swells the voice, its slide colours it (engine/src/sine_voice.h).
  fingers: true,
  create: (context, options) =>
    createInstrument(context, {
      ...loading.get(context),
      ...(options as WasmDeviceOptions<InstrumentParams>),
    }),
}
