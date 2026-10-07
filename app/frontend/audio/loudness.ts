// How loud a finished render is, measured the way a streaming service or a
// mastering meter does it (ITU-R BS.1770): the loudness of the whole file in
// LUFS, and its true peak, which is where the wave between two samples goes
// and so what a converter or an MP3 encoder has to reproduce. The library's
// analyser does the measuring; this walks a file through it.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import { LoudnessAnalyzer, type PlanarAudio } from '@kieranklaassen/live-mix'

export interface Loudness {
  /** Loudness of the whole file, LUFS; -Infinity when nothing in it passes the gate. */
  integratedLufs: number
  /** The highest the wave goes between samples, linear: 1 is full scale. */
  truePeak: number
}

/** What a file that will be turned into an MP3 or streamed keeps under, in dB: encoding lifts peaks. */
export const LOSSY_PEAK_CEILING_DB = -1

/**
 * How far over that ceiling a peak may read before it is called over. The
 * master's limiter holds a loud piece at this same ceiling, and two meters do
 * not agree to the hundredth of a dB: a piece resting on its limiter is as
 * it should be, not a warning.
 */
export const LOSSY_PEAK_TOLERANCE_DB = 0.1

/** A true peak, linear, is high enough that an MP3 of the file may clip. */
export function overLossyCeiling(truePeak: number): boolean {
  return levelDb(truePeak) > LOSSY_PEAK_CEILING_DB + LOSSY_PEAK_TOLERANCE_DB
}

/** How much is handed to the analyser at a time: a second at 48 kHz. */
const CHUNK_FRAMES = 48000
/** How long the analyser runs before the page gets a turn to draw. */
export const SLICE_MS = 24

export interface LoudnessOptions {
  /** Called with how much is measured, 0 to 1. */
  onProgress?: (fraction: number) => void
  /** Lets the page draw between slices. Default: a turn of the event loop. */
  pause?: () => Promise<void>
  now?: () => number
}

/** A turn of the event loop, in which the page draws. */
export const turn = (): Promise<void> => new Promise((resolve) => setTimeout(resolve, 0))

/** A linear level in dB; -Infinity for none. */
export function levelDb(level: number): number {
  return level > 0 ? 20 * Math.log10(level) : -Infinity
}

/** Measures `audio`: its first two channels, or the one it has on both sides. */
export async function measureLoudness(
  audio: PlanarAudio,
  options: LoudnessOptions = {},
): Promise<Loudness> {
  const left = audio.channels[0]
  const right = audio.channels[1] ?? left
  const frames = left?.length ?? 0
  if (!left || frames === 0) return { integratedLufs: -Infinity, truePeak: 0 }
  const now = options.now ?? (() => performance.now())
  const pause = options.pause ?? turn
  const analyzer = new LoudnessAnalyzer(audio.sampleRate)
  options.onProgress?.(0)
  let sliceStart = now()
  for (let at = 0; at < frames; at += CHUNK_FRAMES) {
    const end = Math.min(frames, at + CHUNK_FRAMES)
    analyzer.process(left.subarray(at, end), right.subarray(at, end))
    if (now() - sliceStart >= SLICE_MS) {
      options.onProgress?.(end / frames)
      await pause()
      sliceStart = now()
    }
  }
  options.onProgress?.(1)
  return { integratedLufs: analyzer.integrated, truePeak: analyzer.read().maxTruePeak }
}
