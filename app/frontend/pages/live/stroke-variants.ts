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
// A stroke that is on the field can be given another variant: Again
// (`variantAgain`). It is the next of its sound after the one it plays, and
// one whose notes are not the same where the sound has one near, so a press
// is heard and not only a touch that is a shade different.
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
  variantChanges,
  variantNotes,
  variantOf,
  variantSampleId,
  variesAtAll,
  type VaryAmounts,
} from '@/audio/factory-sounds'

import type { SampleRegion } from './timeline-model'

/** Where Vary is kept from one visit to the next: an amount for each kind, whole per cent. */
export const VARY_STORAGE_KEY = 'ambient-live.vary'
/**
 * How far a new stroke is from its sound until somebody says otherwise: far
 * enough to hear. Nearly every stroke of a phrase has notes resting or
 * changing places, about one stroke in three is on another chord of the key,
 * one in eight of a phrase that comes round is at double or half time, and
 * the touch is half of the way. (At 10, 10, 10 and 25, where this stood
 * first, nine strokes in ten of a held sound and four in ten of a phrase
 * played the very notes of the sound as listed.)
 */
export const DEFAULT_VARY: VaryAmounts = { chords: 40, speed: 25, pattern: 50, touch: 50 }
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

/** How many variants on from the one a stroke plays Vary again looks for one with other notes, before it takes the next whatever it plays. */
const AGAIN_LOOKS = 24

/**
 * The amounts Again varies a stroke by: the ones Vary is at. With every kind
 * at 0 new strokes are laid as listed, but Again is asked for by name: it
 * takes the amounts the stroke's own variant has, and for a stroke that
 * plays its sound as listed the ones Vary opens at.
 */
export function amountsAgain(stroke: Pick<SampleRegion, 'variant'>, amounts: VaryAmounts): VaryAmounts {
  const kept = clampVaryAmounts(amounts)
  if (variesAtAll(kept)) return kept
  return (stroke.variant === undefined ? null : variantOf(stroke.variant))?.amounts ?? DEFAULT_VARY
}

/**
 * Another variant for a stroke that is on the field: the next of its sound
 * after the one it plays, in the order the piece's seed gives them, at the
 * amounts of `amountsAgain`. One whose notes differ from what the stroke
 * plays now is taken before one that differs by its touch alone, so a press
 * can be heard; a sound that has no other notes near takes the next all the
 * same. Never the one it plays, and none another stroke of the piece plays
 * while the piece may hold more: once it is full, the stroke shares the one
 * the fewest others play. Undefined where there is nothing to give: a sound
 * that is not a factory sound, or a full piece with no other variant of it.
 * `strokes` are the piece's, with the stroke or without it; `lost` names a
 * variant whose audio could not be had.
 */
export function variantAgain(
  strokes: readonly SampleRegion[],
  stroke: SampleRegion,
  pieceSeed: number,
  amounts: VaryAmounts,
  lost: (variant: number) => boolean = () => false,
): number | undefined {
  if (isVariantSampleId(stroke.sampleId)) return undefined
  const sound = factorySample(stroke.sampleId)?.sound
  if (!sound) return undefined
  const kept = amountsAgain(stroke, amounts)
  const others = strokes.filter((other) => other.id !== stroke.id)
  const taken = variantsInUse(others, stroke.sampleId)
  const full =
    taken.filter((variant) => {
      const of = variantOf(variant)
      return of !== null && sameVary(of.amounts, kept)
    }).length >= MAX_VARIANTS_PER_SOUND || variantsInUse(others).length >= MAX_VARIANTS_PER_PIECE
  if (full) return variantToShare(others, stroke.sampleId, kept, (variant) => variant !== stroke.variant && !lost(variant))
  // Where the one it plays stands among its sound's variants: the next ones come after it, so a press never gives back the one before.
  const playing = stroke.variant === undefined ? null : variantOf(stroke.variant)
  let from = -1
  for (let n = 0; playing && n < VARIANT_SEEDS; n += 1) {
    if (variantSeed(pieceSeed, sound.number, n) !== playing.seed) continue
    from = n
    break
  }
  const notes = variantNotes(stroke.variant ?? stroke.sampleId)
  let next: number | undefined
  let looked = 0
  for (let n = from + 1; n <= from + VARIANT_SEEDS && looked < AGAIN_LOOKS; n += 1) {
    const id = variantSampleId(sound, variantSeed(pieceSeed, sound.number, n), kept)
    if (id === stroke.variant || taken.includes(id) || lost(id)) continue
    looked += 1
    next ??= id
    if (variantNotes(id) !== notes) return id
  }
  return next
}

/** A stroke Again gave another variant, with the one it played before. */
export interface VariedAgain {
  id: string
  /** The variant it played, or undefined for its sound as listed. */
  was: number | undefined
  variant: number
}

/**
 * Again for several strokes at once, in the order they are named: each takes
 * its own, with the ones before it counted as they now stand, so two strokes
 * of one sound are not given the same one. A stroke that is not on the field
 * or has nothing to take is left out. `offered` are the ghosts that wait,
 * which count as strokes do wherever a variant is chosen.
 */
export function strokesVariedAgain(
  strokes: readonly SampleRegion[],
  ids: readonly string[],
  pieceSeed: number,
  amounts: VaryAmounts,
  offered: readonly SampleRegion[] = [],
  lost: (variant: number) => boolean = () => false,
): VariedAgain[] {
  let now = [...strokes]
  const varied: VariedAgain[] = []
  for (const id of new Set(ids)) {
    const stroke = now.find((each) => each.id === id)
    if (!stroke) continue
    const variant = variantAgain([...now, ...offered], stroke, pieceSeed, amounts, lost)
    if (variant === undefined) continue
    varied.push({ id, was: stroke.variant, variant })
    now = now.map((each) => (each.id === id ? { ...each, variant } : each))
  }
  return varied
}

const CHORD_MOVES: Readonly<Record<number, string>> = {
  [-3]: 'a fourth down',
  [-2]: 'a third down',
  [-1]: 'a step down',
  1: 'a step up',
  2: 'a third up',
  3: 'a fourth up',
}

const count = (n: number, one: string, many: string): string => `${n} ${n === 1 ? one : many}`

/** What a variant does to its sound, in a few words for a line that passes: the chord, the speed, the rests. Empty for one that differs by its touch alone. */
export function variantWords(variant: number): string[] {
  const does = variantChanges(variant)
  if (!does) return []
  return [
    ...(does.chordSteps !== 0 ? [`on a chord ${CHORD_MOVES[does.chordSteps] ?? `${Math.abs(does.chordSteps)} steps ${does.chordSteps > 0 ? 'up' : 'down'}`}`] : []),
    ...(does.rate === 2 ? ['at double time'] : does.rate === 0.5 ? ['at half time'] : does.rate !== 1 ? [`at ${Math.round(does.rate * 100)} % of its speed`] : []),
    ...(does.rests > 0 ? [count(does.rests, 'note resting', 'notes resting')] : []),
    ...(does.swaps > 0 ? [count(does.swaps, 'pair of notes changed places', 'pairs of notes changed places')] : []),
    ...(does.octaves > 0 ? [count(does.octaves, 'note an octave away', 'notes an octave away')] : []),
    ...(does.laterSec > 0 ? [`taken up ${Math.round(does.laterSec * 10) / 10} s later`] : []),
  ]
}

/**
 * What Again says of a press, in one line: what the one stroke it varied now
 * plays, or how many it varied, and why it varied none. `asked` are the
 * strokes it was asked for, `varied` the ones that took another variant.
 */
export function againLine(asked: readonly Pick<SampleRegion, 'name' | 'sampleId'>[], varied: readonly VariedAgain[]): string {
  if (asked.length === 0) return 'Vary again has no stroke to vary: select one, or draw one first.'
  if (varied.length === 0) {
    const varies = asked.some((stroke) => factorySample(stroke.sampleId) !== undefined)
    if (varies) return 'Vary again found no other variant: the piece holds as many as it may.'
    return asked.length === 1
      ? `"${asked[0].name}" plays as it is: only factory sounds vary.`
      : 'These strokes play as they are: only factory sounds vary.'
  }
  if (asked.length === 1) {
    const words = variantWords(varied[0].variant)
    return `Vary again: "${asked[0].name}" ${words.length > 0 ? words.join(', ') : 'with another touch'}.`
  }
  const rest = asked.length - varied.length
  return `Vary again: ${count(varied.length, 'stroke', 'strokes')} varied${rest > 0 ? `, ${count(rest, 'plays', 'play')} as ${rest === 1 ? 'it is' : 'they are'}` : ''}.`
}
