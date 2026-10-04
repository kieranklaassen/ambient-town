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
//
// A stroke may play a variant of a factory sound: the same recipe played a
// little differently (live-mix's `varySound`), decided by a seed and an
// amount. A variant is a sample of its own, with an id and a url that say
// which sound, which seed and how much, so everything that loads, renders,
// keeps and follows the key for a factory sound does the same for a variant
// without knowing there are such things. It is in no list.

import {
  FACTORY_PACKS,
  FACTORY_SOUNDS,
  loadFactoryPackSounds,
  varySound,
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

/**
 * Sample ids from here up are variants of factory sounds: the base, plus the
 * sound's catalogue number times `VARIANT_SPAN`, plus the seed and the amount
 * packed into one number under that span. Far above every other kind of
 * sample id (takes.ts lists them), and well inside what a number holds exactly.
 */
export const VARIANT_SAMPLE_ID_BASE = 1_000_000_000_000_000
const VARIANT_SPAN = 10_000_000
/** A variant's seed is a whole number from 1 to this. */
export const VARIANT_SEEDS = 9999
/** How many steps the amount has: it is kept in whole per cent. */
const AMOUNT_STEPS = 100

/** Which variant of a factory sound: the sound by its catalogue number, the seed, and the amount in per cent. */
export interface SoundVariant {
  number: number
  seed: number
  /** 1 to 100. */
  amount: number
}

/** The amount as a variant keeps it: whole per cent, 0 to 100. */
export function clampVaryAmount(amount: number): number {
  return Number.isFinite(amount) ? Math.min(AMOUNT_STEPS, Math.max(0, Math.round(amount))) : 0
}

/** The seed as a variant keeps it: a whole number from 1 to `VARIANT_SEEDS`. */
export function clampVariantSeed(seed: number): number {
  if (!Number.isFinite(seed)) return 1
  return ((((Math.round(seed) - 1) % VARIANT_SEEDS) + VARIANT_SEEDS) % VARIANT_SEEDS) + 1
}

/** The sample id of a variant of `sound`, or of the sound itself at an amount of 0. */
export function variantSampleId(sound: FactorySound, seed: number, amount: number): number {
  const percent = clampVaryAmount(amount)
  if (percent === 0) return factorySampleId(sound)
  const packed = clampVariantSeed(seed) * (AMOUNT_STEPS + 1) + percent
  return VARIANT_SAMPLE_ID_BASE + sound.number * VARIANT_SPAN + packed
}

/** What a variant's sample id says, or null for any other sample. */
export function variantOf(sampleId: number): SoundVariant | null {
  if (!Number.isSafeInteger(sampleId) || sampleId < VARIANT_SAMPLE_ID_BASE) return null
  const rest = sampleId - VARIANT_SAMPLE_ID_BASE
  const packed = rest % VARIANT_SPAN
  const seed = Math.floor(packed / (AMOUNT_STEPS + 1))
  const amount = packed % (AMOUNT_STEPS + 1)
  if (seed < 1 || seed > VARIANT_SEEDS || amount < 1) return null
  return { number: Math.floor(rest / VARIANT_SPAN), seed, amount }
}

export function isVariantSampleId(sampleId: number): boolean {
  return variantOf(sampleId) !== null
}

/** The sample id of the sound a variant is a variant of, or null for any other sample. */
export function variantSoundSampleId(sampleId: number): number | null {
  const variant = variantOf(sampleId)
  return variant ? FACTORY_SAMPLE_ID_BASE + variant.number : null
}

const VARIANT_MARK = '~'

/** A variant's url, from its sound's: `factory:<sound>~<seed>~<amount>`. Nothing is fetched for it either. */
export function variantUrl(soundUrl: string, variant: Pick<SoundVariant, 'seed' | 'amount'>): string {
  return `${soundUrl}${VARIANT_MARK}${variant.seed}${VARIANT_MARK}${variant.amount}`
}

/** A `factory:` url taken apart: the sound's id, and the seed and amount when it names a variant. */
function readFactoryUrl(url: string): { soundId: string; seed?: number; amount?: number } | null {
  if (!isFactoryUrl(url)) return null
  const [soundId, seed, amount, ...more] = url.slice(FACTORY_URL_SCHEME.length).split(VARIANT_MARK)
  if (seed === undefined) return { soundId }
  if (amount === undefined || more.length > 0 || !/^[1-9]\d*$/.test(seed) || !/^[1-9]\d*$/.test(amount)) return null
  if (Number(seed) > VARIANT_SEEDS || Number(amount) > AMOUNT_STEPS) return null
  return { soundId, seed: Number(seed), amount: Number(amount) }
}

// The variants asked for so far, by sample id: each is worked out once.
const variantsById = new Map<number, FactorySample>()

/**
 * A variant as a sample: the sound's recipe played the variant's way, under
 * an id of its own (`<sound>~<seed>~<amount>`) so its render is told from the
 * sound's wherever a render goes by the sound's id. Its name is the sound's.
 */
function variantSample(of: FactorySample, seed: number, amount: number): FactorySample {
  const id = variantSampleId(of.sound, seed, amount)
  const known = variantsById.get(id)
  if (known) return known
  const url = variantUrl(of.url, { seed, amount })
  const sound: FactorySound = {
    ...varySound(of.sound, { seed, amount: amount / AMOUNT_STEPS }),
    id: url.slice(FACTORY_URL_SCHEME.length),
  }
  const sample: FactorySample = { id, name: of.name, url, sound }
  variantsById.set(id, sample)
  return sample
}

/**
 * The sound a `factory:` url names, if the bank has it or a pack that has
 * arrived does. For a variant's url that is the sound as the variant plays it.
 */
export function factorySoundFromUrl(url: string): FactorySound | undefined {
  const named = readFactoryUrl(url)
  if (!named) return undefined
  const sound = soundsById.get(named.soundId)
  if (!sound || named.seed === undefined || named.amount === undefined) return sound
  const of = samplesById.get(factorySampleId(sound))
  return of ? variantSample(of, named.seed, named.amount).sound : undefined
}

/** A factory sound as a sample, by its sample id; for a variant's id, the variant. */
export function factorySample(sampleId: number): FactorySample | undefined {
  const sample = samplesById.get(sampleId)
  if (sample) return sample
  const variant = variantOf(sampleId)
  const of = variant ? samplesById.get(FACTORY_SAMPLE_ID_BASE + variant.number) : undefined
  return variant && of ? variantSample(of, variant.seed, variant.amount) : undefined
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
