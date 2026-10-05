// An MP3 of a render, for passing a piece on: a tenth of the WAV's size.
//
// The encoder is LAME, compiled to WebAssembly (wasm-media-encoders). It is
// fetched the first time an MP3 is asked for, so a page that never exports
// one never loads it. It takes the render's float samples as they are, so
// nothing is rounded to 16 bits on the way in.
//
// Constant bit rate at 320 kbps, the highest MP3 has: the file is for
// listening, and a listener cannot ask for the bits back. An MP3 holds 32,
// 44.1 or 48 kHz at that rate, so a render at a higher rate is brought down
// by the encoder's own resampler, to 44.1 kHz when that divides it and to 48
// otherwise.
//
// What an MP3 cannot do is start and stop on the sample: the format puts
// about 23 ms of silence in front and pads the end to a whole frame. A loop
// that has to close exactly is a WAV.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import type { PlanarAudio } from '@kieranklaassen/live-mix'

export const MP3_BITRATE_KBPS = 320

/** The rates an MP3 holds at full bit rate (MPEG-1). */
const MP3_RATES = [32000, 44100, 48000] as const

/** How much is handed to the encoder at a time: a second at 48 kHz. */
const CHUNK_FRAMES = 48000
/** How long the encoder runs before the page gets a turn to draw. */
const SLICE_MS = 24

/** The encoder as this module uses it; a test hands in its own. */
export interface Mp3EncoderLike {
  configure(params: {
    sampleRate: number
    channels: 1 | 2
    bitrate: number
    outputSampleRate?: number
  }): void
  /** The bytes so far. They sit in the encoder's own memory until the next call. */
  encode(samples: readonly Float32Array[]): Uint8Array
  finalize(): Uint8Array
}

export interface Mp3Options {
  /** Called with how much is encoded, 0 to 1. */
  onProgress?: (fraction: number) => void
  createEncoder?: () => Promise<Mp3EncoderLike>
  /** Lets the page draw between slices. Default: a turn of the event loop. */
  pause?: () => Promise<void>
  now?: () => number
}

/** The rate the MP3 is written at for a render at `sampleRate`. */
export function mp3SampleRate(sampleRate: number): number {
  if ((MP3_RATES as readonly number[]).includes(sampleRate)) return sampleRate
  // Below the lowest full rate the encoder picks: nothing here renders that low.
  if (sampleRate < MP3_RATES[0]) return sampleRate
  return sampleRate % 44100 === 0 ? 44100 : 48000
}

/**
 * The bit rate the MP3 of a render at `sampleRate` is written at, in kbps.
 * Only the full rates hold 320: under 32 kHz (an output device in call mode
 * runs at 16 or 24 kHz) the format's half rates stop at 160, and its quarter
 * rates, under 16 kHz, at 64. The encoder is asked for 320 all the same and
 * writes the most the rate holds.
 */
export function mp3BitrateKbps(sampleRate: number): number {
  const written = mp3SampleRate(sampleRate)
  if (written >= MP3_RATES[0]) return MP3_BITRATE_KBPS
  return written >= MP3_RATES[0] / 2 ? 160 : 64
}

async function loadEncoder(): Promise<Mp3EncoderLike> {
  const { createMp3Encoder } = await import('wasm-media-encoders')
  return (await createMp3Encoder()) as Mp3EncoderLike
}

const turn = (): Promise<void> => new Promise((resolve) => setTimeout(resolve, 0))

/**
 * Encodes `audio` as an MP3: its first two channels, or the one it has. The
 * work is cut into slices with a pause between them, so the page goes on
 * drawing and can show how far it is.
 */
export async function encodeMp3(audio: PlanarAudio, options: Mp3Options = {}): Promise<ArrayBuffer> {
  const channels = audio.channels.slice(0, 2)
  const frames = channels[0]?.length ?? 0
  if (frames === 0) throw new Error('There is no sound to write to an MP3.')
  const now = options.now ?? (() => performance.now())
  const pause = options.pause ?? turn
  const encoder = await (options.createEncoder ?? loadEncoder)()
  const outputSampleRate = mp3SampleRate(audio.sampleRate)
  encoder.configure({
    sampleRate: audio.sampleRate,
    channels: channels.length === 1 ? 1 : 2,
    bitrate: MP3_BITRATE_KBPS,
    ...(outputSampleRate === audio.sampleRate ? {} : { outputSampleRate }),
  })

  const parts: Uint8Array[] = []
  let bytes = 0
  const keep = (part: Uint8Array): void => {
    if (part.length === 0) return
    // A copy: the encoder writes its next bytes over these.
    parts.push(part.slice())
    bytes += part.length
  }

  options.onProgress?.(0)
  let sliceStart = now()
  for (let at = 0; at < frames; at += CHUNK_FRAMES) {
    const end = Math.min(frames, at + CHUNK_FRAMES)
    keep(encoder.encode(channels.map((channel) => channel.subarray(at, end))))
    if (now() - sliceStart >= SLICE_MS) {
      options.onProgress?.(end / frames)
      await pause()
      sliceStart = now()
    }
  }
  keep(encoder.finalize())
  options.onProgress?.(1)

  const file = new Uint8Array(bytes)
  let offset = 0
  for (const part of parts) {
    file.set(part, offset)
    offset += part.length
  }
  return file.buffer
}
