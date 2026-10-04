// The factory sounds as samples: each gets a sample id and a `factory:` url,
// so the browser lists it, the field paints with it and saved work can name
// it like any other sample. Nothing is fetched for one: the sound is rendered
// in the page the first time it is needed (see factory.ts). This module is
// data only, so anything may import it.
//
// There are two lots. The bank's own hundred come with the page and are known
// from the first line that runs. The packs' sounds, a hundred to a pack, are
// thousands of recipes the page does not need to start: they are a script of
// their own, fetched once the page is up (`loadSoundPacks`) and known from
// then on. A piece may name one before it has arrived, so whoever must tell a
// sound that is not there from one that is not there yet asks
// `factorySoundKnown`, which waits.

import {
  FACTORY_PACKS,
  FACTORY_SOUNDS,
  loadFactoryPackSounds,
  type FactoryPack,
  type FactorySound,
} from '@kieranklaassen/live-mix/dsp'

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

const asSample = (sound: FactorySound): FactorySample => ({
  id: factorySampleId(sound),
  name: sound.name,
  url: factorySoundUrl(sound),
  sound,
})

/** The bank's own sounds: the ones that are made ready when the page starts. */
export const FACTORY_SAMPLES: readonly FactorySample[] = FACTORY_SOUNDS.map(asSample)

// Every factory sound known so far: the bank's, and the packs' once they have arrived.
const samplesById = new Map(FACTORY_SAMPLES.map((sample) => [sample.id, sample]))
const soundsById = new Map(FACTORY_SOUNDS.map((sound) => [sound.id, sound]))

/** The sound a `factory:` url names, if the bank has it or a pack that has arrived does. */
export function factorySoundFromUrl(url: string): FactorySound | undefined {
  if (!isFactoryUrl(url)) return undefined
  return soundsById.get(url.slice(FACTORY_URL_SCHEME.length))
}

export function factorySample(sampleId: number): FactorySample | undefined {
  return samplesById.get(sampleId)
}

/** The packs that have sounds, in the library's order: known before any of their sounds are. */
export const SOUND_PACKS: readonly FactoryPack[] = FACTORY_PACKS.filter((pack) => pack.sounds > 0)

/** How many sounds the packs hold between them, known before they are fetched. */
export const PACK_SOUND_COUNT = SOUND_PACKS.reduce((sum, pack) => sum + pack.sounds, 0)

const soundPacksById = new Map(SOUND_PACKS.map((pack) => [pack.id, pack]))

/** A pack that has sounds, by its id. */
export function soundPackById(id: string): FactoryPack | undefined {
  return soundPacksById.get(id)
}

const NONE: readonly FactorySample[] = []

let packs: readonly FactorySample[] = NONE
// With no pack that has sounds there is nothing to fetch: they have arrived, all none of them.
let arrived = SOUND_PACKS.length === 0
let asked: Promise<readonly FactorySample[]> | null = null
const listeners = new Set<() => void>()

/** Every pack sound that has arrived: none until `loadSoundPacks` has finished, all of them after. */
export function packSamples(): readonly FactorySample[] {
  return packs
}

/** True once the packs' sounds are known: a `factory:` url nothing knows by then names no sound. */
export function soundPacksArrived(): boolean {
  return arrived
}

/**
 * Fetches the packs' sounds, once: every call shares the one fetch. A fetch
 * that failed (the page went offline as it opened) is tried again by the next
 * call. Where no pack has sounds nothing is fetched.
 */
export function loadSoundPacks(): Promise<readonly FactorySample[]> {
  if (SOUND_PACKS.length === 0) return Promise.resolve(NONE)
  return (asked ??= loadFactoryPackSounds().then(
    (loaded) => {
      packs = loaded.map(asSample)
      for (const sample of packs) {
        samplesById.set(sample.id, sample)
        soundsById.set(sample.sound.id, sample.sound)
      }
      arrived = true
      for (const listener of listeners) listener()
      return packs
    },
    (failure: unknown) => {
      asked = null
      throw failure
    },
  ))
}

/** Tells `listener` when the packs' sounds have arrived. */
export function subscribeSoundPacks(listener: () => void): () => void {
  listeners.add(listener)
  return () => listeners.delete(listener)
}

/**
 * The sound a `factory:` url names, once that can be said: at once for a
 * sound of the bank, and for any other after the packs' sounds have arrived,
 * which this asks for. Undefined when no sound goes by that name, or the
 * packs could not be fetched now (the next ask tries again).
 */
export async function factorySoundKnown(url: string): Promise<FactorySound | undefined> {
  const known = factorySoundFromUrl(url)
  if (known || arrived || !isFactoryUrl(url)) return known
  try {
    await loadSoundPacks()
  } catch {
    return undefined
  }
  return factorySoundFromUrl(url)
}
