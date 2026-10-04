// Which variant of its sound a new stroke plays. A factory sound is a recipe,
// so it can be played again differently (audio/factory-sounds.ts): on another
// chord of the key, at another speed, with another pattern of notes, with
// another touch. Vary says how much of each, and with any of them above 0
// every stroke laid with a factory sound gets a variant of its own, kept with
// the stroke so the piece plays back the same.
//
// A variant is rendered audio, as long as the sound, held in memory while a
// stroke plays it. So a piece has a pool of them and not one for every
// stroke without end: up to `MAX_VARIANTS_PER_SOUND` of one sound at one
// setting of Vary and `MAX_VARIANTS_PER_PIECE` in all, after which a new
// stroke takes the variant of its sound that the fewest strokes play, one at
// the setting Vary is at now where there is one.
//
// A stroke plays the next variant of its sound, at the amounts Vary is at as
// it is laid (`variantToLay`). Rendering one takes a moment, so the next of
// the brush's sound is made ready ahead (`nextVariant`) and is there when the
// stroke comes. A stroke laid sooner (at once after the amounts changed or the
// brush was picked, or faster than variants render) takes its variant all the
// same and has its audio a moment later, as a stroke of a sound still being
// read does: it is never given the amounts Vary was at before, or a variant
// that was laid a moment ago, for being quick.
//
// Pure, so the choice is tested without audio; `index.tsx` holds what is
// being made ready and asks the loader for it.

import type { FactorySound } from '@kieranklaassen/live-mix/dsp'

import {
  NO_VARY,
  VARIANT_SEEDS,
  VARY_KINDS,
  clampVaryAmounts,
  factorySample,
  factorySampleId,
  isVariantSampleId,
  sameVary,
  variantOf,
  variantSampleId,
  variesAtAll,
  type VaryAmounts,
} from '@/audio/factory-sounds'

import type { SampleRegion } from './timeline-model'

/** Where Vary is kept from one visit to the next: an amount for each kind, whole per cent. */
export const VARY_STORAGE_KEY = 'ambient-live.vary'
/**
 * How far a new stroke is from its sound until somebody says otherwise: its
 * touch a quarter of the way, so no two strokes are quite the same, and a
 * little of each other kind, so now and then one comes on another chord, a
 * shade faster or slower, or with a note resting.
 */
export const DEFAULT_VARY: VaryAmounts = { chords: 10, speed: 10, pattern: 10, touch: 25 }
/** How many variants of one sound, at one setting of Vary, a piece holds before new strokes share them. */
export const MAX_VARIANTS_PER_SOUND = 8
/** How many variants a piece holds in all. */
export const MAX_VARIANTS_PER_PIECE = 48

type StoredVary = Pick<Storage, 'getItem' | 'setItem'>

/**
 * Vary as it was left, or the default where none was kept or it cannot be
 * read. A single number, as "0" turns it all off, is that much of every kind.
 */
export function storedVary(storage: StoredVary | null): VaryAmounts {
  try {
    const kept = storage?.getItem(VARY_STORAGE_KEY)
    if (kept === null || kept === undefined || kept.trim() === '') return DEFAULT_VARY
    const read: unknown = JSON.parse(kept)
    if (typeof read === 'number' && Number.isFinite(read)) {
      return clampVaryAmounts(Object.fromEntries(VARY_KINDS.map((kind) => [kind, read])))
    }
    if (typeof read !== 'object' || read === null || Array.isArray(read)) return DEFAULT_VARY
    const amounts = read as Record<string, unknown>
    // A kind the note does not have (it was kept before the kind was there) is at its default.
    return clampVaryAmounts(
      Object.fromEntries(
        VARY_KINDS.map((kind) => {
          const amount = amounts[kind]
          return [kind, typeof amount === 'number' && Number.isFinite(amount) ? amount : DEFAULT_VARY[kind]]
        }),
      ),
    )
  } catch {
    return DEFAULT_VARY
  }
}

export function keepVary(storage: StoredVary | null, amounts: VaryAmounts): void {
  try {
    storage?.setItem(VARY_STORAGE_KEY, JSON.stringify(clampVaryAmounts(amounts)))
  } catch {
    // A browser that keeps nothing: the amounts hold until the page is left.
  }
}

export { NO_VARY }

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
 * does not have yet, at these amounts. Null with every kind at 0, and when
 * the piece holds as many variants as it may (of this sound at these amounts,
 * or in all): the next stroke then takes one it has.
 */
export function nextVariant(
  strokes: readonly SampleRegion[],
  sound: FactorySound,
  pieceSeed: number,
  amounts: VaryAmounts,
): number | null {
  const kept = clampVaryAmounts(amounts)
  if (!variesAtAll(kept)) return null
  const used = variantsInUse(strokes, factorySampleId(sound)).filter((variant) => {
    const of = variantOf(variant)
    return of !== null && sameVary(of.amounts, kept)
  })
  if (used.length >= MAX_VARIANTS_PER_SOUND) return null
  if (variantsInUse(strokes).length >= MAX_VARIANTS_PER_PIECE) return null
  // A seed the sound already has a variant of (a stroke was taken off and the count fell back) is passed over.
  for (let n = used.length; n < used.length + VARIANT_SEEDS; n += 1) {
    const id = variantSampleId(sound, variantSeed(pieceSeed, sound.number, n), kept)
    if (!used.includes(id)) return id
  }
  return null
}

/**
 * The variant of `sampleId` a new stroke shares once the piece may hold no
 * more of them, or undefined where it has none of that sound (and always
 * with every kind at 0): one at these amounts before any other, the one the
 * fewest strokes play, the earliest of those. `usable` leaves out a variant
 * whose audio cannot be had.
 */
export function variantToShare(
  strokes: readonly SampleRegion[],
  sampleId: number,
  amounts: VaryAmounts,
  usable: (variant: number) => boolean = () => true,
): number | undefined {
  const kept = clampVaryAmounts(amounts)
  if (!variesAtAll(kept)) return undefined
  const plays = new Map<number, number>()
  for (const stroke of strokes) {
    if (stroke.sampleId !== sampleId || stroke.variant === undefined) continue
    plays.set(stroke.variant, (plays.get(stroke.variant) ?? 0) + 1)
  }
  let least: { variant: number; count: number; asSet: boolean } | undefined
  for (const [variant, count] of plays) {
    if (!usable(variant)) continue
    const of = variantOf(variant)
    const asSet = of !== null && sameVary(of.amounts, kept)
    if (least === undefined || (asSet && !least.asSet) || (asSet === least.asSet && count < least.count)) {
      least = { variant, count, asSet }
    }
  }
  return least?.variant
}

/**
 * The sounds whose next variant is made ready before any stroke of them is
 * laid: the brush first, then the rest of the hand where there is one (focus
 * mode throws all of it at once, and Any takes its sounds in turn). Each
 * once, and only the sounds that vary: a made sound, a file or a take is
 * laid as it is.
 */
export function soundsAhead(brush: number | null, hand: readonly number[] = []): number[] {
  const ahead: number[] = []
  for (const sampleId of brush === null ? hand : [brush, ...hand]) {
    if (ahead.includes(sampleId) || isVariantSampleId(sampleId) || !factorySample(sampleId)) continue
    ahead.push(sampleId)
  }
  return ahead
}

/**
 * The variant a new stroke of `sampleId` plays: the next one of its sound at
 * these amounts while the piece may hold more, then one it has. Its audio may
 * still have to be rendered: a stroke laid by hand has it a moment later, and
 * an agent that lays one can wait for it. Undefined, for the sound as it is
 * listed, with every kind at 0 and for a sound that is not a factory sound.
 * `lost` names a variant whose audio could not be had: none such is taken.
 */
export function variantToLay(
  strokes: readonly SampleRegion[],
  sampleId: number,
  pieceSeed: number,
  amounts: VaryAmounts,
  lost: (variant: number) => boolean = () => false,
): number | undefined {
  if (!variesAtAll(clampVaryAmounts(amounts)) || isVariantSampleId(sampleId)) return undefined
  const sound = factorySample(sampleId)?.sound
  if (!sound) return undefined
  const next = nextVariant(strokes, sound, pieceSeed, amounts)
  if (next !== null && !lost(next)) return next
  return variantToShare(strokes, sampleId, amounts, (variant) => !lost(variant))
}
