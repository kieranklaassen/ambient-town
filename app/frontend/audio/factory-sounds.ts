// The factory sounds as samples: each gets a sample id and a `factory:` url,
// so the browser lists it, the field paints with it and saved work can name
// it like any other sample. Nothing is fetched for one: the sound is rendered
// in the page the first time it is needed (see factory.ts). This module is
// data only, so anything may import it.

import { FACTORY_SOUNDS, type FactorySound } from '@kieranklaassen/live-mix/dsp'

/**
 * Sample ids at and above this are factory sounds: the base plus the sound's
 * catalogue number, which never changes. Server samples count up from one and
 * local files count down from minus one, so the three never meet.
 */
export const FACTORY_SAMPLE_ID_BASE = 1_000_000_000

/** A factory sound's url: nothing is fetched, the sound is rendered when first needed. */
export const FACTORY_URL_SCHEME = 'factory:'

/** A factory sound in the shape the browser lists samples in. */
export interface FactorySample {
  id: number
  name: string
  url: string
  sound: FactorySound
}

export function factorySampleId(sound: FactorySound): number {
  return FACTORY_SAMPLE_ID_BASE + sound.number
}

export function factorySoundUrl(sound: FactorySound): string {
  return `${FACTORY_URL_SCHEME}${sound.id}`
}

export function isFactoryUrl(url: string): boolean {
  return url.startsWith(FACTORY_URL_SCHEME)
}

/** The sound a `factory:` url names, if the bank still has it. */
export function factorySoundFromUrl(url: string): FactorySound | undefined {
  if (!isFactoryUrl(url)) return undefined
  const id = url.slice(FACTORY_URL_SCHEME.length)
  return FACTORY_SOUNDS.find((sound) => sound.id === id)
}

export const FACTORY_SAMPLES: readonly FactorySample[] = FACTORY_SOUNDS.map((sound) => ({
  id: factorySampleId(sound),
  name: sound.name,
  url: factorySoundUrl(sound),
  sound,
}))

const samplesById = new Map(FACTORY_SAMPLES.map((sample) => [sample.id, sample]))

export function factorySample(sampleId: number): FactorySample | undefined {
  return samplesById.get(sampleId)
}
