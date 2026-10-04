// Which variant of its sound a new stroke plays. A factory sound is a recipe,
// so it can be played again a little differently (audio/factory-sounds.ts);
// with Vary above 0 every stroke laid with one gets a variant of its own,
// kept with the stroke so the piece plays back the same.
//
// A variant is rendered audio, as long as the sound, held in memory while a
// stroke plays it. So a piece has a pool of them and not one for every
// stroke without end: up to `MAX_VARIANTS_PER_SOUND` of one sound at one
// amount and `MAX_VARIANTS_PER_PIECE` in all, after which a new stroke takes
// the variant of its sound that the fewest strokes play, one at the amount
// Vary is at now where there is one.
//
// Rendering one takes a moment, and a stroke is heard as it is laid. So the
// next variant of the brush's sound is made ready ahead (`nextVariant`), and
// a stroke takes it only if it is there (`variantForStroke`): laid sooner, it
// takes one the piece already has, or the sound as it is listed. Nothing waits.
//
// Pure, so the choice is tested without audio; `index.tsx` holds what is
// being made ready and asks the loader for it.

import type { FactorySound } from '@kieranklaassen/live-mix/dsp'

import {
  VARIANT_SEEDS,
  clampVaryAmount,
  factorySample,
  factorySampleId,
  isVariantSampleId,
  variantOf,
  variantSampleId,
} from '@/audio/factory-sounds'

import type { SampleRegion } from './timeline-model'

/** Where the Vary amount is kept from one visit to the next: whole per cent, 0 to 100. */
export const VARY_STORAGE_KEY = 'ambient-live.vary'
/** How far a new stroke is from its sound until somebody says otherwise, per cent. */
export const DEFAULT_VARY = 25
/** How many variants of one sound, at one amount, a piece holds before new strokes share them. */
export const MAX_VARIANTS_PER_SOUND = 8
/** How many variants a piece holds in all. */
export const MAX_VARIANTS_PER_PIECE = 48

type StoredVary = Pick<Storage, 'getItem' | 'setItem'>

/** The Vary amount as it was left, or the default where none was kept or it cannot be read. */
export function storedVary(storage: StoredVary | null): number {
  try {
    const kept = storage?.getItem(VARY_STORAGE_KEY)
    if (kept === null || kept === undefined || kept.trim() === '') return DEFAULT_VARY
    const amount = Number(kept)
    return Number.isFinite(amount) ? clampVaryAmount(amount) : DEFAULT_VARY
  } catch {
    return DEFAULT_VARY
  }
}

export function keepVary(storage: StoredVary | null, amount: number): void {
  try {
    storage?.setItem(VARY_STORAGE_KEY, String(clampVaryAmount(amount)))
  } catch {
    // A browser that keeps nothing: the amount holds until the page is left.
  }
}

/**
 * The seed of the `n`th variant of a sound in a piece, from 0: drawn from the
 * piece's seed and the sound, so the same piece gives the same variants in
 * the same order, and another seed gives others.
 */
export function variantSeed(pieceSeed: number, soundNumber: number, n: number): number {
  let hash = (pieceSeed | 0) ^ 0x9e3779b9
  for (const part of [soundNumber, n]) {
    hash = Math.imul(hash ^ (part | 0), 0x85ebca6b)
    hash ^= hash >>> 13
    hash = Math.imul(hash, 0xc2b2ae35)
    hash ^= hash >>> 16
  }
  return 1 + ((hash >>> 0) % VARIANT_SEEDS)
}

/** The variants the strokes play, each once, in the order they first come; of one sound when `sampleId` is given. */
export function variantsInUse(strokes: readonly SampleRegion[], sampleId?: number): number[] {
  const seen = new Set<number>()
  for (const stroke of strokes) {
    if (stroke.variant === undefined) continue
    if (sampleId !== undefined && stroke.sampleId !== sampleId) continue
    seen.add(stroke.variant)
  }
  return [...seen]
}

/**
 * The variant to make ready for the next stroke of `sound`: one the piece
 * does not have yet, at this amount. Null at an amount of 0, and when the
 * piece holds as many variants as it may (of this sound at this amount, or
 * in all): the next stroke then takes one it has.
 */
export function nextVariant(
  strokes: readonly SampleRegion[],
  sound: FactorySound,
  pieceSeed: number,
  amount: number,
): number | null {
  const percent = clampVaryAmount(amount)
  if (percent === 0) return null
  const used = variantsInUse(strokes, factorySampleId(sound)).filter(
    (variant) => variantOf(variant)?.amount === percent,
  )
  if (used.length >= MAX_VARIANTS_PER_SOUND) return null
  if (variantsInUse(strokes).length >= MAX_VARIANTS_PER_PIECE) return null
  // A seed the sound already has a variant of (a stroke was taken off and the count fell back) is passed over.
  for (let n = used.length; n < used.length + VARIANT_SEEDS; n += 1) {
    const id = variantSampleId(sound, variantSeed(pieceSeed, sound.number, n), percent)
    if (!used.includes(id)) return id
  }
  return null
}

/**
 * The variant a stroke of `sampleId` laid now plays, or undefined for the
 * sound as it is listed (always, at an amount of 0). `prepared` is the
 * variant that was made ready for it, taken when its audio is there
 * (`ready`). Otherwise one the piece already has of that sound and whose
 * audio is there: one at this amount before any other, the one the fewest
 * strokes play, the earliest of those.
 */
export function variantForStroke(
  strokes: readonly SampleRegion[],
  sampleId: number,
  prepared: number | undefined,
  ready: (variant: number) => boolean,
  amount: number,
): number | undefined {
  const percent = clampVaryAmount(amount)
  if (percent === 0) return undefined
  if (prepared !== undefined && ready(prepared)) return prepared
  const plays = new Map<number, number>()
  for (const stroke of strokes) {
    if (stroke.sampleId !== sampleId || stroke.variant === undefined) continue
    plays.set(stroke.variant, (plays.get(stroke.variant) ?? 0) + 1)
  }
  let least: { variant: number; count: number; atAmount: boolean } | undefined
  for (const [variant, count] of plays) {
    if (!ready(variant)) continue
    const atAmount = variantOf(variant)?.amount === percent
    if (
      least === undefined ||
      (atAmount && !least.atAmount) ||
      (atAmount === least.atAmount && count < least.count)
    ) {
      least = { variant, count, atAmount }
    }
  }
  return least?.variant
}

/**
 * The variant a stroke plays that is laid with no hand on it (an agent's):
 * the next one of its sound while the piece may hold more, then one it has.
 * Its audio may still have to be rendered; whoever lays the stroke can wait
 * for that. Undefined at an amount of 0 and for a sound that is not a
 * factory sound.
 */
export function variantToLay(
  strokes: readonly SampleRegion[],
  sampleId: number,
  pieceSeed: number,
  amount: number,
): number | undefined {
  if (clampVaryAmount(amount) === 0 || isVariantSampleId(sampleId)) return undefined
  const sound = factorySample(sampleId)?.sound
  if (!sound) return undefined
  return (
    nextVariant(strokes, sound, pieceSeed, amount) ??
    variantForStroke(strokes, sampleId, undefined, () => true, amount)
  )
}
