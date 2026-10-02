// What a list row and a stroke on the field draw of a sound without playing
// it: its waveform, what kind of sound it is, how long it is. Working it out
// reads every frame, 30 to 60 ms for a long pad, so it is worked out where
// the sound is rendered (a worker, render-worker.ts), kept beside the audio
// (render-store.ts), and handed to the engine with the audio so the page's
// own thread never reads the sound for it. Boundary rule (plan KTD-8 / R16):
// this module imports nothing from Inertia, pages, or server state.

import {
  DEFAULT_PEAK_BUCKETS,
  analyzeSound,
  computePeaks,
  type KnownSample,
  type PlanarAudio,
  type SoundAnalysis,
  type WaveformPeaks,
} from '@kieranklaassen/live-mix'

/** What a list row and a stroke on the field show of a sound, without its audio. */
export interface SoundLook {
  peaks: WaveformPeaks | null
  analysis: SoundAnalysis | null
  durationSec: number
}

/** The look of this audio, worked out the way the engine's sample store does when it is given none. */
export function describeAudio(audio: PlanarAudio): SoundLook {
  const frames = audio.channels[0]?.length ?? 0
  return {
    peaks: computePeaks(audio.channels, frames, DEFAULT_PEAK_BUCKETS),
    analysis: analyzeSound(audio.channels, audio.sampleRate),
    durationSec: audio.sampleRate > 0 ? frames / audio.sampleRate : 0,
  }
}

// A look belongs to the audio it was worked out from and to no other. It is
// kept beside that very object, not on it and not by a name: audio that was
// copied, cut or changed is another object and has no look, so a look can
// never be shown for audio it does not describe.
const looks = new WeakMap<PlanarAudio, SoundLook>()

/** Says what this audio looks like. Only for a look worked out from exactly this audio. */
export function withLook<Audio extends PlanarAudio>(audio: Audio, look: SoundLook | undefined): Audio {
  if (look) looks.set(audio, look)
  return audio
}

/** What this audio looks like, where whoever made it said. */
export function knownLook(audio: PlanarAudio): SoundLook | undefined {
  return looks.get(audio)
}

/** A look as the engine's sample store takes it: only the parts that are there, the rest it works out. */
export function knownSample(look: SoundLook | undefined): KnownSample | undefined {
  if (!look || (look.peaks === null && look.analysis === null)) return undefined
  return {
    ...(look.peaks ? { peaks: look.peaks } : {}),
    ...(look.analysis ? { analysis: look.analysis } : {}),
  }
}

/** The buffers of a look that can be given to another thread instead of copied. */
export function lookTransfers(look: SoundLook): ArrayBuffer[] {
  const buffers = new Set<ArrayBuffer>()
  for (const peaks of look.peaks ? [look.peaks.min, look.peaks.max] : []) {
    if (peaks.buffer instanceof ArrayBuffer && peaks.byteLength === peaks.buffer.byteLength) buffers.add(peaks.buffer)
  }
  return [...buffers]
}
