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
// A stroke may play a variant of a factory sound: the same recipe played
// differently (live-mix's `varySound`), decided by a seed and an amount for
// each kind of difference: its chords, its speed, its pattern, its touch. A
// variant is a sample of its own, with an id and a url that say which sound,
// which seed and how much of each kind, so everything that loads, renders,
// keeps and follows the key for a factory sound does the same for a variant
// without knowing there are such things. It is in no list.
//
// A stroke may also play its sound, or its variant, a way: a few passes with
// other notes, taken in turn. Each pass is a sample of its own as well, but
// its id and its url are not written here (way-takes.ts). That module says
// how they are read (`readWayTakesWith`), and from then on a pass is found
// by its id and by its url wherever a variant is.

import {
  FACTORY_PACKS,
  FACTORY_SOUNDS,
  VARIATION_KINDS,
  describeVariant,
  keyChord,
  loadFactoryPackSounds,
  soundAtTempo,
  soundDegree,
  varySound,
  type FactoryPack,
  type FactorySound,
  type SoundVariation,
  type VariantChanges,
  type VariationKind,
} from '@kieranklaassen/live-mix/dsp'

import { MADE_SAMPLE_ID_BASE } from './made-sounds'

/**
 * Sample ids at and above this are factory sounds: the base plus the sound's
 * catalogue number, which never changes. Server samples count up from one and
 * local files count down from minus one, so the three never meet.
 */
export const FACTORY_SAMPLE_ID_BASE = 1_000_000_000

/** True for an id a factory sound has or may have, of the bank or of a pack that is still to arrive: up to where the made sounds begin. A variant's is not one. */
export function isFactorySampleId(sampleId: number): boolean {
  return sampleId >= FACTORY_SAMPLE_ID_BASE && sampleId < MADE_SAMPLE_ID_BASE
}

/** A factory sound's url: nothing is fetched, the sound is rendered when first needed. */
export const FACTORY_URL_SCHEME = 'factory:'

/** A factory sound in the shape the browser lists samples in. */
export interface FactorySample {
  id: number
  name: string
  url: string
  sound: FactorySound
}

export function factorySampleId(sound: Pick<FactorySound, 'number'>): number {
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

/** The kinds of difference between a variant and its sound, as the library names them: chords, speed, pattern, touch. */
export const VARY_KINDS: readonly VariationKind[] = VARIATION_KINDS

/** How far a variant is from its sound, kind by kind: whole per cent, 0 to 100, in steps of `VARY_STEP`. */
export type VaryAmounts = Readonly<Record<VariationKind, number>>

/** An amount is kept to this many per cent: fine enough to hear, and few enough that a variant's id holds one for every kind. */
export const VARY_STEP = 5

/** No difference in any kind: the sound as it is listed. */
export const NO_VARY: VaryAmounts = { chords: 0, speed: 0, pattern: 0, touch: 0 }

/**
 * Sample ids from here up are variants of factory sounds: the base, plus the
 * sound's catalogue number times `VARIANT_SPAN`, plus the seed and the amounts
 * packed into one number under that span. Far above every other kind of
 * sample id (takes.ts lists them), and inside what a number holds exactly for
 * catalogue numbers up to ninety thousand.
 */
export const VARIANT_SAMPLE_ID_BASE = 1_000_000_000_000_000
/** How many values an amount has: 0 to 100 in steps of `VARY_STEP`. */
const AMOUNT_LEVELS = 100 / VARY_STEP + 1
/**
 * Where each kind's amount sits in a variant's id. A kind keeps its place for
 * good, since saved pieces carry these ids; a new kind takes the next one,
 * and there is room for two more.
 */
const KIND_PLACE: Readonly<Record<VariationKind, number>> = { chords: 0, speed: 1, pattern: 2, touch: 3 }
const KIND_PLACES = 6
/**
 * The place after the kinds' says which chord of the key the variant is put
 * on, where that was said and not drawn (pages/live/stroke-chords.ts): 0 for
 * a chord left to the seed, as every variant was before a chord could be
 * said, and `step + CHORD_LEVEL_OWN` for one that was. A build from before
 * reads an id with a level here as no variant at all, so no such id is ever
 * written into a saved piece (pages/live/saved-variants.ts).
 */
const CHORD_PLACE = 4
const CHORD_LEVEL_OWN = 4
/** How far a said chord is from the sound's own, in steps along the key: this many either way. */
export const CHORD_STEP_REACH = 3
const AMOUNTS_SPAN = AMOUNT_LEVELS ** KIND_PLACES
/** A variant's seed is a whole number from 1 to this. */
export const VARIANT_SEEDS = 999
const VARIANT_SPAN = VARIANT_SEEDS * AMOUNTS_SPAN

/** Which variant of a factory sound: the sound by its catalogue number, the seed, and the amount of each kind in per cent. */
export interface SoundVariant {
  number: number
  seed: number
  /** Not all 0, unless a chord is said. */
  amounts: VaryAmounts
  /**
   * The chord of the key it is put on, as steps from the sound's own, where
   * that was said: 0 is the sound's own chord and not the one the seed would
   * draw. Absent, the chord is the seed's to draw, by the amount of chords.
   */
  chord?: number
}

/** A chord as a variant keeps it: whole steps from the sound's own, `CHORD_STEP_REACH` either way; anything else is the sound's own. */
export function clampChordStep(step: number): number {
  if (!Number.isFinite(step)) return 0
  return Math.min(CHORD_STEP_REACH, Math.max(-CHORD_STEP_REACH, Math.round(step))) || 0
}

/** An amount as a variant keeps it: 0 to 100 per cent, on a step of `VARY_STEP`. */
export function clampVaryAmount(amount: number): number {
  return Number.isFinite(amount) ? Math.min(100, Math.max(0, Math.round(amount / VARY_STEP) * VARY_STEP)) : 0
}

/** The amounts as a variant keeps them: a kind that is not given is 0. */
export function clampVaryAmounts(amounts: Partial<Record<VariationKind, number>>): VaryAmounts {
  return { chords: clampVaryAmount(amounts.chords ?? 0), speed: clampVaryAmount(amounts.speed ?? 0), pattern: clampVaryAmount(amounts.pattern ?? 0), touch: clampVaryAmount(amounts.touch ?? 0) }
}

/** Whether any kind is above 0: at none, a stroke plays its sound as it is listed. */
export function variesAtAll(amounts: VaryAmounts): boolean {
  return VARY_KINDS.some((kind) => amounts[kind] > 0)
}

export function sameVary(a: VaryAmounts, b: VaryAmounts): boolean {
  return VARY_KINDS.every((kind) => a[kind] === b[kind])
}

/** The seed as a variant keeps it: a whole number from 1 to `VARIANT_SEEDS`. */
export function clampVariantSeed(seed: number): number {
  if (!Number.isFinite(seed)) return 1
  return ((((Math.round(seed) - 1) % VARIANT_SEEDS) + VARIANT_SEEDS) % VARIANT_SEEDS) + 1
}

/**
 * The sample id of a variant of `sound`, or of the sound itself at 0 in every
 * kind. With a `chord` said the variant is on that chord of the key: at 0 in
 * every kind that is the sound itself moved there (its own chord is the sound
 * itself), under one seed, since no seed has anything left to draw.
 */
export function variantSampleId(sound: Pick<FactorySound, 'number'>, seed: number, amounts: Partial<Record<VariationKind, number>>, chord?: number): number {
  const kept = clampVaryAmounts(amounts)
  const said = chord === undefined ? undefined : clampChordStep(chord)
  if (!variesAtAll(kept) && !said) return factorySampleId(sound)
  const packed =
    VARY_KINDS.reduce((sum, kind) => sum + (kept[kind] / VARY_STEP) * AMOUNT_LEVELS ** KIND_PLACE[kind], 0) +
    (said === undefined ? 0 : (said + CHORD_LEVEL_OWN) * AMOUNT_LEVELS ** CHORD_PLACE)
  const kind = variesAtAll(kept) ? clampVariantSeed(seed) : 1
  return VARIANT_SAMPLE_ID_BASE + sound.number * VARIANT_SPAN + (kind - 1) * AMOUNTS_SPAN + packed
}

/** What a variant's sample id says, or null for any other sample: also for one with an amount in a place this build has no kind for. */
export function variantOf(sampleId: number): SoundVariant | null {
  if (!Number.isSafeInteger(sampleId) || sampleId < VARIANT_SAMPLE_ID_BASE) return null
  const rest = sampleId - VARIANT_SAMPLE_ID_BASE
  const within = rest % VARIANT_SPAN
  const packed = within % AMOUNTS_SPAN
  const levels = Array.from({ length: KIND_PLACES }, (_, place) => Math.floor(packed / AMOUNT_LEVELS ** place) % AMOUNT_LEVELS)
  const amounts = clampVaryAmounts(Object.fromEntries(VARY_KINDS.map((kind) => [kind, levels[KIND_PLACE[kind]] * VARY_STEP])))
  const known = new Set([...VARY_KINDS.map((kind) => KIND_PLACE[kind]), CHORD_PLACE])
  if (levels.some((level, place) => level > 0 && !known.has(place))) return null
  // The chord's place: nothing there is a chord left to the seed; a level past the reach was written by nothing here.
  const level = levels[CHORD_PLACE]
  if (level > CHORD_LEVEL_OWN + CHORD_STEP_REACH) return null
  const chord = level === 0 ? undefined : level - CHORD_LEVEL_OWN
  const seed = Math.floor(within / AMOUNTS_SPAN) + 1
  // At 0 in every kind only a chord that moves the sound is a variant, and it is written under the one seed.
  if (!variesAtAll(amounts) && (!chord || seed !== 1)) return null
  return { number: Math.floor(rest / VARIANT_SPAN), seed, amounts, ...(chord === undefined ? {} : { chord }) }
}

/**
 * The variant a stroke varies by, where `sampleId` is that variant put on a
 * said chord: the same seed and amounts with the chord left to the seed, as
 * a sample id, or undefined where that is the sound as it is listed. Any
 * other variant's id is its own; null for a sample that is no variant.
 */
export function variantWithoutChord(sampleId: number): number | undefined | null {
  const variant = variantOf(sampleId)
  if (!variant) return null
  if (variant.chord === undefined) return sampleId
  if (!variesAtAll(variant.amounts)) return undefined
  return sampleId - (variant.chord + CHORD_LEVEL_OWN) * AMOUNT_LEVELS ** CHORD_PLACE
}

export function isVariantSampleId(sampleId: number): boolean {
  return variantOf(sampleId) !== null
}

/** True for an id a factory sound or a variant of one has or may have: what the packs' arrival may yet put a sound to. */
export function isFactoryOrVariantSampleId(sampleId: number): boolean {
  return isFactorySampleId(sampleId) || isVariantSampleId(sampleId)
}

/** The sample id of the sound a variant is a variant of, or null for any other sample. */
export function variantSoundSampleId(sampleId: number): number | null {
  const variant = variantOf(sampleId)
  return variant ? FACTORY_SAMPLE_ID_BASE + variant.number : null
}

/**
 * The audio of a stroke of the factory sound `sampleId` put on a said chord,
 * as a sample id: `variant` is what the stroke varies by (a variant with its
 * chord left to the seed), or undefined for the sound as listed, and `step`
 * the chord, in steps from the sound's own. The sound's own chord of the
 * sound as listed is the sound. Worked out from the numbers alone, so a
 * piece can name the chord of a pack's sound before the pack has arrived.
 * Null for a sample that is no factory sound, or a `variant` of another one.
 */
export function variantOnChord(sampleId: number, variant: number | undefined, step: number): number | null {
  if (!isFactorySampleId(sampleId)) return null
  const said = clampChordStep(step)
  const level = (said + CHORD_LEVEL_OWN) * AMOUNT_LEVELS ** CHORD_PLACE
  if (variant === undefined) {
    return said === 0 ? sampleId : VARIANT_SAMPLE_ID_BASE + (sampleId - FACTORY_SAMPLE_ID_BASE) * VARIANT_SPAN + level
  }
  const of = variantOf(variant)
  if (!of || of.chord !== undefined || FACTORY_SAMPLE_ID_BASE + of.number !== sampleId) return null
  return variant + level
}

/**
 * How the passes of ways are read (way-takes.ts): they are samples of
 * factory sounds too, under ids and urls of their own. A pass of a made
 * sound is known there as well and is no factory sample: it has no sample
 * and no recipe here, and what is listed for it is the made sound.
 */
export interface WayTakeReader {
  /** Whether a sample id is a pass of a factory sound. */
  has(sampleId: number): boolean
  /** A pass as a sample, by its id: undefined for any other id, and while the sound it plays is not known. */
  sample(sampleId: number): FactorySample | undefined
  /** The sample id of the listed sound a pass plays, or null for any other id. */
  listed(sampleId: number): number | null
  /** The recipe a pass's url names, undefined while its sound is not known; null for a url that is no pass of a factory sound. */
  sound(url: string): FactorySound | undefined | null
}

let wayTakes: WayTakeReader | null = null

/** Says how the passes of ways are read. Called once, by the module that writes them. */
export function readWayTakesWith(reader: WayTakeReader): void {
  wayTakes = reader
}

/** The sample id of the listed sound an audio is of: a variant's sound, a pass's sound, or the id itself. */
export function listedSampleId(sampleId: number): number {
  return variantSoundSampleId(sampleId) ?? wayTakes?.listed(sampleId) ?? sampleId
}

const VARIANT_MARK = '~'
const AMOUNT_MARK = '-'

/**
 * A variant's url, from its sound's: `factory:<sound>~<seed>~<chords>-<speed>-<pattern>-<touch>`,
 * the amounts in per cent, in the order of their places, and `~<steps>` after
 * them where its chord was said (`~2`, `~-3`, `~0` for the sound's own).
 * Nothing is fetched for it either.
 */
export function variantUrl(soundUrl: string, variant: Pick<SoundVariant, 'seed' | 'amounts' | 'chord'>): string {
  const amounts = [...VARY_KINDS].sort((a, b) => KIND_PLACE[a] - KIND_PLACE[b]).map((kind) => variant.amounts[kind])
  const chord = variant.chord === undefined ? '' : `${VARIANT_MARK}${clampChordStep(variant.chord)}`
  return `${soundUrl}${VARIANT_MARK}${variant.seed}${VARIANT_MARK}${amounts.join(AMOUNT_MARK)}${chord}`
}

/** A `factory:` url taken apart: the sound's id, and the seed, the amounts and a said chord when it names a variant. */
function readFactoryUrl(url: string): { soundId: string; seed?: number; amounts?: VaryAmounts; chord?: number } | null {
  if (!isFactoryUrl(url)) return null
  const [soundId, seed, packed, said, ...more] = url.slice(FACTORY_URL_SCHEME.length).split(VARIANT_MARK)
  if (seed === undefined) return { soundId }
  if (packed === undefined || more.length > 0 || !/^[1-9]\d*$/.test(seed) || Number(seed) > VARIANT_SEEDS) return null
  const given = packed.split(AMOUNT_MARK)
  // An amount for every kind this build has, each on a step: anything else was not written by `variantUrl`.
  if (given.length !== VARY_KINDS.length || given.some((amount) => !/^(0|[1-9]\d*)$/.test(amount) || Number(amount) > 100 || Number(amount) % VARY_STEP !== 0)) return null
  // A said chord as `variantUrl` writes it: whole steps inside the reach.
  if (said !== undefined && !(/^(0|-?[1-9])$/.test(said) && Math.abs(Number(said)) <= CHORD_STEP_REACH)) return null
  const chord = said === undefined ? undefined : Number(said)
  const amounts = clampVaryAmounts(Object.fromEntries(VARY_KINDS.map((kind) => [kind, Number(given[KIND_PLACE[kind]])])))
  if (!variesAtAll(amounts) && (!chord || Number(seed) !== 1)) return null
  return { soundId, seed: Number(seed), amounts, ...(chord === undefined ? {} : { chord }) }
}

// The variants asked for so far, by sample id: each is worked out once.
const variantsById = new Map<number, FactorySample>()

/**
 * A variant as a sample: the sound's recipe played the variant's way, under
 * an id of its own (what follows `factory:` in its url) so its render is told
 * from the sound's wherever a render goes by the sound's id. Its name is the
 * sound's. The recipe is varied as it is written and moved into the piece's
 * key when it is rendered, like the sound's own.
 */
function variantSample(of: FactorySample, seed: number, amounts: VaryAmounts, chord?: number): FactorySample {
  const id = variantSampleId(of.sound, seed, amounts, chord)
  const known = variantsById.get(id)
  if (known) return known
  const url = variantUrl(of.url, { seed, amounts, chord })
  const sound: FactorySound = {
    ...varySound(of.sound, variation(seed, amounts, chord)),
    id: url.slice(FACTORY_URL_SCHEME.length),
  }
  const sample: FactorySample = { id, name: of.name, url, sound }
  variantsById.set(id, sample)
  return sample
}

/** A seed and amounts in per cent as the library takes them: each amount 0 to 1, and the chord where one was said. */
function variation(seed: number, amounts: VaryAmounts, chord?: number): SoundVariation {
  return {
    seed,
    chords: amounts.chords / 100,
    speed: amounts.speed / 100,
    pattern: amounts.pattern / 100,
    touch: amounts.touch / 100,
    ...(chord === undefined ? {} : { chord }),
  }
}

/** What a variant does to its sound, in numbers (which chord, how fast, how many rests), or null for a sample that is no variant of a sound that is known. */
export function variantChanges(sampleId: number): VariantChanges | null {
  const variant = variantOf(sampleId)
  const of = variant ? samplesById.get(FACTORY_SAMPLE_ID_BASE + variant.number) : undefined
  return variant && of ? describeVariant(of.sound, variation(variant.seed, variant.amounts, variant.chord)) : null
}

/**
 * The root of the chord a factory sound or a variant of one stands on in the
 * piece, as a pitch class: the chord the sound is written on (`soundDegree`),
 * moved along the key as far as the variant moves it, in the key the bank is
 * moved into by `shift`, as `chordNameOf` (pages/live/stroke-chords.ts) names
 * it. What By ear tunes its notes against. Null for a sound with no chord (a
 * kit, one made of another sound's audio, one with no notes), and for one
 * that is not known.
 */
export function soundChordRoot(sampleId: number, shift: number): number | null {
  const variant = variantOf(sampleId)
  const of = samplesById.get(variant ? FACTORY_SAMPLE_ID_BASE + variant.number : sampleId)
  const degree = of ? soundDegree(of.sound) : null
  if (degree === null) return null
  const steps = variant ? (variantChanges(sampleId)?.chordSteps ?? 0) : 0
  const root = ((Math.round(shift) % 12) + 12) % 12
  return keyChord({ root, mode: 'major' }, degree + steps).root
}

/** The notes a sound plays and when, as one string: two sounds with the same one play the same notes. */
export function soundNotesKey(sound: Pick<FactorySound, 'phrase'>): string {
  return JSON.stringify(sound.phrase.notes.map((note) => [note.atSec, note.durSec, note.note, note.gain ?? null]))
}

/**
 * Which notes a factory sound or a variant of one plays and when, the touch
 * left out, as one string: two variants with the same one differ by their
 * touch alone, which is the least there is to hear. Null for a sample that is
 * neither, or whose sound is not known.
 */
export function variantNotes(sampleId: number): string | null {
  const variant = variantOf(sampleId)
  const of = samplesById.get(variant ? FACTORY_SAMPLE_ID_BASE + variant.number : sampleId)
  if (!of) return null
  const played = variant ? varySound(of.sound, { ...variation(variant.seed, variant.amounts, variant.chord), touch: 0 }) : of.sound
  return soundNotesKey(played)
}

/**
 * A `factory:` url as the audio it names: the listed sound as a sample, the
 * sample id of the audio, and the variation where it names a variant. For
 * whoever plays those notes another way (way-takes.ts). Undefined for a url
 * that names no sound that is known, and for a pass's.
 */
export function factoryAudioFromUrl(url: string): { of: FactorySample; sampleId: number; variation?: SoundVariation } | undefined {
  const named = readFactoryUrl(url)
  const sound = named ? soundsById.get(named.soundId) : undefined
  const of = sound ? samplesById.get(factorySampleId(sound)) : undefined
  if (!named || !of) return undefined
  if (named.seed === undefined || named.amounts === undefined) return { of, sampleId: of.id }
  return {
    of,
    sampleId: variantSampleId(of.sound, named.seed, named.amounts, named.chord),
    variation: variation(named.seed, named.amounts, named.chord),
  }
}

/**
 * The sample id of the audio a `factory:` url names, from the url and the
 * sample id of its listed sound alone: nothing of the sound is read, so a
 * piece can say which audio of a pack's sound a url is before the pack has
 * arrived. Null for a url that names no factory sound or variant, and for a
 * sample that is no factory sound.
 */
export function factoryAudioIdFromUrl(sampleId: number, url: string): number | null {
  const named = isFactorySampleId(sampleId) ? readFactoryUrl(url) : null
  if (!named) return null
  if (named.seed === undefined || named.amounts === undefined) return sampleId
  return variantSampleId({ number: sampleId - FACTORY_SAMPLE_ID_BASE }, named.seed, named.amounts, named.chord)
}

/**
 * The sound a `factory:` url names, if the bank has it or a pack that has
 * arrived does. For a variant's url that is the sound as the variant plays
 * it, and for a pass's the sound as that pass plays it.
 */
export function factorySoundFromUrl(url: string): FactorySound | undefined {
  const pass = wayTakes ? wayTakes.sound(url) : null
  if (pass !== null) return pass
  const named = readFactoryUrl(url)
  if (!named) return undefined
  const sound = soundsById.get(named.soundId)
  if (!sound || named.seed === undefined || named.amounts === undefined) return sound
  const of = samplesById.get(factorySampleId(sound))
  return of ? variantSample(of, named.seed, named.amounts, named.chord).sound : undefined
}

/**
 * True for a factory sound that keeps time (a drum loop, a pulse, a fill, a
 * rise: one with a `bpm` of its own), by its sample id or by a variant's.
 * Such a sound is rendered at the tempo of the piece, so its length goes with
 * the tempo, and a stroke of it is as many beats long at any tempo
 * (arrangement.ts). Most of them come round; `endsInTime` tells the ones
 * that do not.
 */
export function keepsTime(sampleId: number): boolean {
  const of = listedSampleId(sampleId)
  return samplesById.get(of)?.sound.bpm !== undefined
}

/**
 * True for a factory sound that keeps time and ends (a fill, a rise, a sweep:
 * a `bpm` of its own and no `loopCrossfadeSec`), by its sample id or by a
 * variant's. It is whole bars played once from a bar line, with nothing
 * folded over its start: played again from its end it would start over where
 * it was written to stop. So a stroke of it ends with the sound
 * (`mostLengthSec` in pages/live/timeline-clips.ts), where a stroke of any
 * other sound that is longer than the sound repeats it.
 */
export function endsInTime(sampleId: number): boolean {
  const of = listedSampleId(sampleId)
  const sound = samplesById.get(of)?.sound
  return sound !== undefined && sound.bpm !== undefined && sound.loopCrossfadeSec === undefined
}

/**
 * What is shown of a factory sound that keeps time, with the kind its recipe
 * names in place of the one read from its render. The bank's word is the
 * right one there: read alone, swung hats, a roll in thirty-seconds or one
 * crash in four bars are taken for a texture or a single hit, and a loop
 * that reads as a beat at 120 can read as something else at another tempo
 * (live-mix, `docs/factory.md`). So a row, a strip, a stroke and the agent's
 * list call it what the Samples list files it as, at every tempo. Any other
 * sound, and a look with nothing read, is given back as it is.
 */
export function lookAsListed<Look extends { analysis: { kind: FactorySound['kind'] } | null }>(sampleId: number, look: Look): Look {
  if (look.analysis === null) return look
  const of = listedSampleId(sampleId)
  const sound = samplesById.get(of)?.sound
  if (sound === undefined || sound.bpm === undefined || sound.kind === look.analysis.kind) return look
  return { ...look, analysis: { ...look.analysis, kind: sound.kind } }
}

/** The highest note of a sound that is all bass: E3, 165 Hz in the key the bank is written in. */
const BASS_TOP_NOTE = 52
/** A bass reaches under this note: C3, 131 Hz in the key the bank is written in. */
const BASS_REACH_NOTE = 48

/**
 * True for a factory sound written wholly in the bass (a bass note, a bass
 * line), by its sample id or by a variant's: every note it plays is E3 or
 * lower, and it reaches under C3. A sound that stays between the two is low
 * and no bass: nothing it plays comes near where a bass has its weight, in
 * any key. Not one played on a kit, whose notes say which drum, nor one made
 * of another sound's audio, whose notes say how far that audio is moved.
 */
export function isBassSound(sampleId: number): boolean {
  const sound = samplesById.get(listedSampleId(sampleId))?.sound
  if (!sound || sound.kit || sound.source !== undefined || sound.phrase.notes.length === 0) return false
  const { notes } = sound.phrase
  return notes.every((note) => note.note <= BASS_TOP_NOTE) && notes.some((note) => note.note < BASS_REACH_NOTE)
}

/**
 * The tempo a row or a stroke says for a sound: the one found in its audio,
 * to the whole beat, and nothing where none was found. Nothing for a sound
 * that keeps time either: it is at the tempo of the piece whatever that is,
 * and nothing on the page says the piece's tempo (time-text.ts).
 */
export function shownBpm(sampleId: number, tempo: { bpm: number } | null | undefined): number | null {
  if (!tempo || keepsTime(sampleId)) return null
  return Math.round(tempo.bpm)
}

/**
 * How long a sound that keeps time is with the piece at `bpm`, by its sample
 * id or by a variant's (a variant is as long as its sound); undefined for
 * every other sound. This is the length the piece holds for it, whatever
 * audio is loaded: for a moment after the tempo moves that is still the
 * render of the tempo before, and its length is not the sound's any more.
 */
export function timedDurationSec(sampleId: number, bpm: number): number | undefined {
  const of = listedSampleId(sampleId)
  const sound = samplesById.get(of)?.sound
  if (!sound || sound.bpm === undefined || !Number.isFinite(bpm) || bpm <= 0) return undefined
  return soundAtTempo(sound, bpm).durationSec
}

/**
 * The length the piece holds for a sound whose loaded audio is `loadedSec`
 * long, with the piece at `bpm`: the audio's, and nothing while none is
 * loaded. For a sound that keeps time it is its length at that tempo
 * (`timedDurationSec`), so the piece is never told the length of a render
 * that is about to be replaced.
 */
export function heldDurationSec(bpm: number, sampleId: number, loadedSec: number | undefined): number | null {
  if (loadedSec === undefined) return null
  return timedDurationSec(sampleId, bpm) ?? loadedSec
}

/**
 * How long one pass of a sound is, from what is known of it: the length of
 * the audio that is loaded, else the length it is listed with. For a sound
 * that keeps time the listed length comes first: it is the sound's length at
 * the tempo the piece has now, and the audio that is loaded may for a moment
 * still be the one rendered for the tempo before.
 */
export function knownDurationSec(
  sampleId: number,
  loadedSec: number | undefined,
  listedSec: number | null | undefined,
): number | undefined {
  const listed = listedSec ?? undefined
  return keepsTime(sampleId) ? (listed ?? loadedSec) : (loadedSec ?? listed)
}

/**
 * How long the audio of a sound is, for a stroke that is laid by it: the
 * loaded audio's length, and nothing while it is not loaded. For a sound that
 * keeps time it is the length the sound is listed with: its length at the
 * tempo the piece has now, where the audio that is loaded may for a moment
 * still be the tempo before's, and a stroke laid by that would keep it.
 */
export function laidDurationSec(
  sampleId: number,
  loadedSec: number | undefined,
  listedSec: number | null | undefined,
): number | null {
  if (!keepsTime(sampleId)) return loadedSec ?? null
  return listedSec ?? loadedSec ?? null
}

/** A factory sound as a sample, by its sample id; for a variant's id, the variant, and for a pass's, the pass. */
export function factorySample(sampleId: number): FactorySample | undefined {
  const sample = samplesById.get(sampleId)
  if (sample) return sample
  const variant = variantOf(sampleId)
  const of = variant ? samplesById.get(FACTORY_SAMPLE_ID_BASE + variant.number) : undefined
  return variant && of ? variantSample(of, variant.seed, variant.amounts, variant.chord) : wayTakes?.sample(sampleId)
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

/**
 * A factory sound as a sample, by its sample id, once that can be said: for
 * whoever names a sound by its id alone (the recipe of a sound made from it,
 * a cue), where a pack's sound has no url until the packs' sounds have
 * arrived. They are asked for here, for a variant of a pack's sound and for
 * a pass of one as well as for the sound itself. Undefined when no factory sound has that id, or
 * the packs could not be fetched now (the next ask tries again).
 */
export async function factorySampleKnown(sampleId: number): Promise<FactorySample | undefined> {
  const known = factorySample(sampleId)
  if (known || arrived || !(isFactoryOrVariantSampleId(sampleId) || wayTakes?.has(sampleId))) return known
  try {
    await loadSoundPacks()
  } catch {
    return undefined
  }
  return factorySample(sampleId)
}
