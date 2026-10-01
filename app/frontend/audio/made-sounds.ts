// Sounds made in the app instead of shipped with it: by the agent, or by
// anything else that calls the same tools. A made sound is a recipe, like a
// factory sound: a patch with the notes it plays (or the sound it runs
// through its effects), rendered in the page when first needed (see
// made-render.ts), so what is saved is a few hundred bytes and no audio. This
// module is data only, so anything may import it.

import type { Patch, SoundKind } from '@kieranklaassen/live-mix'
import type { PhraseNote } from '@kieranklaassen/live-mix/dsp'

/**
 * Sample ids from here are made sounds, counting up as they are made. Server
 * samples count up from one, local files down from minus one, factory sounds
 * up from a thousand million and recorded takes up from three (takes.ts), so
 * the five never meet.
 */
export const MADE_SAMPLE_ID_BASE = 2_000_000_000
/** One past the last id a made sound can have: recorded takes start here. */
export const MADE_SAMPLE_ID_END = 3_000_000_000

/** A made sound's url: nothing is fetched, the sound is rendered when first needed. */
export const MADE_URL_SCHEME = 'made:'

export const MADE_SOUND_MAX_SEC = 60
export const MADE_SOUND_MAX_NOTES = 256

/** How a made sound is rendered. Every field is data: nothing here is decided for whoever made it. */
export interface MadeSound {
  sampleId: number
  name: string
  /** What the library's analysis called the render when the sound was made. */
  kind: SoundKind
  description: string
  /** An instrument with its effects, playing `notes`; or effects only, run over `source`. */
  patch: Patch
  notes: readonly PhraseNote[]
  /** The sample an effect chain processes, or a sample instrument (granular synth, sampler) plays. */
  source: number | null
  durationSec: number
  /** Rendered and dropped before the sound starts, so it begins with the attack over. */
  skipSec: number
  /** Seconds of crossfade that make the sound loop without a seam; 0 for a sound that ends. */
  loopCrossfadeSec: number
  /** Fade at the end of a sound that does not loop. */
  fadeOutSec: number
  /** Peak level the render is brought to, in dBFS. */
  peakDb: number
}

export function isMadeSampleId(sampleId: number): boolean {
  return sampleId >= MADE_SAMPLE_ID_BASE && sampleId < MADE_SAMPLE_ID_END
}

export function madeSoundUrl(sampleId: number): string {
  return `${MADE_URL_SCHEME}${sampleId}`
}

export function isMadeUrl(url: string): boolean {
  return url.startsWith(MADE_URL_SCHEME)
}

/** The sample id a `made:` url names, or null when it is not one. */
export function madeSampleIdFromUrl(url: string): number | null {
  if (!isMadeUrl(url)) return null
  const id = Number(url.slice(MADE_URL_SCHEME.length))
  return Number.isSafeInteger(id) && isMadeSampleId(id) ? id : null
}
