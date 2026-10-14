// A pass of a way of playing, as a sample. A stroke may play its sound a way
// (live-mix's `playSound`): a named rule that writes a few passes of notes
// from the sound's own, to be taken in turn (pages/live/stroke-ways.ts). Each
// pass is audio of its own, rendered from a recipe as a variant is, so it
// needs what a variant has: a url that says what it is, a sample id, and the
// recipe itself.
//
// The url is the url of the audio the stroke plays without the way (its
// sound, or its variant, on its chord), then the way, its seed, how far and
// which pass: `factory:<sound>~<seed>~<amounts>@<way>@<seed>@<far>@<pass>`.
// It says everything, so a pass is the same pass wherever the piece is
// opened. Too much for a number to hold, so the sample id is worked out from
// the url (`urlNumber`, written out below and never changed: two builds must
// give one url one number) and kept here beside it.
//
// The recipe is the audio's own, played the way. Under a variant the way is
// asked of the variant without its touch and the touch is put on afterwards:
// touch tunes each note a few cents off, and a way that read those would not
// find the note the sound stands on, and would count passes that differ by
// cents alone.
//
// One of a way's passes may be the notes as they are written. It has an id
// and a url like the others, so nothing about an id depends on the notes, and
// its recipe is the audio's own: the same render, read back under another id.
//
// Code calls a pass of a way a way take, since a "take" alone is a recording
// here (takes.ts). This module is data only, so anything may import it.

import { playSound, varySound, type FactorySound, type WayPlaying } from '@kieranklaassen/live-mix/dsp'

import {
  FACTORY_URL_SCHEME,
  VARIANT_SAMPLE_ID_BASE,
  factoryAudioFromUrl,
  factoryAudioIdFromUrl,
  factorySample,
  isFactoryUrl,
  readWayTakesWith,
  variantOf,
  variantUrl,
  type FactorySample,
} from './factory-sounds'
import { TAKE_SAMPLE_ID_END } from './takes'

/**
 * Sample ids from here up to where the variants begin are passes of ways:
 * above the recordings (takes.ts), under the variants (factory-sounds.ts).
 */
export const WAY_TAKE_SAMPLE_ID_BASE = TAKE_SAMPLE_ID_END
const WAY_TAKE_SAMPLE_ID_END = VARIANT_SAMPLE_ID_BASE
const WAY_TAKE_SPAN = WAY_TAKE_SAMPLE_ID_END - WAY_TAKE_SAMPLE_ID_BASE

/** True for an id a pass of a way may have. */
export function isWayTakeSampleId(sampleId: number): boolean {
  return Number.isSafeInteger(sampleId) && sampleId >= WAY_TAKE_SAMPLE_ID_BASE && sampleId < WAY_TAKE_SAMPLE_ID_END
}

/** Which pass of which way: what a pass's url says after the url of the audio that is played. */
export interface WayTake {
  /** The way, by its id in the library's table. */
  way: string
  /** Any whole number: with the way and `far` it decides every pass. */
  seed: number
  /** How far the way goes, in whole per cent, 0 to 100. */
  far: number
  /** Which pass, from 0. */
  take: number
}

const WAY_MARK = '@'
/** The most a pass may be numbered: the library gives eight passes at the most, and counts one past the last as the first. */
const MOST_TAKE = 63

/** A pass's url, from the url of the audio it plays another way. */
export function wayTakeUrl(baseUrl: string, take: WayTake): string {
  return [baseUrl, take.way, take.seed, take.far, take.take].join(WAY_MARK)
}

/** A pass's url taken apart: the url of the audio it plays, and which pass of which way. Null for any other url. */
export function readWayTakeUrl(url: string): ({ baseUrl: string } & WayTake) | null {
  const [baseUrl, way, seed, far, take, ...more] = url.split(WAY_MARK)
  if (take === undefined || more.length > 0 || !isFactoryUrl(baseUrl)) return null
  if (!/^[a-z][a-z0-9-]*$/.test(way) || !/^(0|-?[1-9]\d*)$/.test(seed) || !Number.isSafeInteger(Number(seed))) return null
  if (!/^(0|[1-9]\d?|100)$/.test(far) || !/^(0|[1-9]\d?)$/.test(take) || Number(take) > MOST_TAKE) return null
  return { baseUrl, way, seed: Number(seed), far: Number(far), take: Number(take) }
}

/**
 * A number for a url: 53 bits mixed from every character. Written out and
 * fixed: every build must give one url the same number, since a piece that
 * is held names a pass's audio by it.
 */
function urlNumber(url: string): number {
  let high = 0xdeadbeef
  let low = 0x41c6ce57
  for (let index = 0; index < url.length; index += 1) {
    const code = url.charCodeAt(index)
    high = Math.imul(high ^ code, 2654435761)
    low = Math.imul(low ^ code, 1597334677)
  }
  high = Math.imul(high ^ (high >>> 16), 2246822507) ^ Math.imul(low ^ (low >>> 13), 3266489909)
  low = Math.imul(low ^ (low >>> 16), 2246822507) ^ Math.imul(high ^ (high >>> 13), 3266489909)
  return 4294967296 * (2097151 & low) + (high >>> 0)
}

/** A pass that has been worked out: the sample, and what it is a pass of. */
interface KnownTake {
  sample: FactorySample
  /** The sample id of the listed sound. */
  of: number
  /** The sample id of the audio it plays another way: that sound, or a variant of it. */
  base: number
}

// Every pass known so far, by sample id: its url, and what it is once that has been worked out.
const urlsById = new Map<number, string>()
const takesById = new Map<number, KnownTake>()

/**
 * Notes that a sample id is the pass a url names, as a held piece says it of
 * a source. False where the url is no pass's, the id is none a pass may
 * have, or the id is another pass's already: two urls never share a number.
 */
export function knowWayTake(sampleId: number, url: string): boolean {
  if (!isWayTakeSampleId(sampleId) || readWayTakeUrl(url) === null) return false
  const known = urlsById.get(sampleId)
  if (known !== undefined) return known === url
  urlsById.set(sampleId, url)
  return true
}

/**
 * The sample id of the pass a url names: the same for the same url, on every
 * build. Null for a url that is no pass's, and where the number it comes to
 * is another pass's already, which then keeps it.
 */
export function wayTakeSampleId(url: string): number | null {
  if (readWayTakeUrl(url) === null) return null
  const sampleId = WAY_TAKE_SAMPLE_ID_BASE + (urlNumber(url) % WAY_TAKE_SPAN)
  return knowWayTake(sampleId, url) ? sampleId : null
}

/** The url of a pass, by its sample id; undefined for an id no pass known here has. */
export function wayTakeUrlOf(sampleId: number): string | undefined {
  return urlsById.get(sampleId)
}

/** A pass as the library is asked for it. */
function playing(take: WayTake): WayPlaying {
  return { way: take.way, seed: take.seed, far: take.far / 100, take: take.take }
}

/**
 * The pass a url names, under `sampleId`: its recipe is the audio's own, the
 * same object, where the pass is its notes as they are written or the way
 * has nothing to play there. Its name is its sound's. Undefined while the
 * sound is not known.
 */
function workedOut(sampleId: number, url: string): KnownTake | undefined {
  const read = readWayTakeUrl(url)
  const base = read ? factoryAudioFromUrl(read.baseUrl) : undefined
  const own = base ? factorySample(base.sampleId) : undefined
  if (!read || !base || !own) return undefined
  return {
    sample: { id: sampleId, name: own.name, url, sound: recipe(url, read, base, own.sound) },
    of: base.of.id,
    base: base.sampleId,
  }
}

/** The same, worked out once for each sample id. */
function takeAt(sampleId: number, url: string): KnownTake | undefined {
  const known = takesById.get(sampleId)
  if (known) return known
  const take = workedOut(sampleId, url)
  if (take) takesById.set(sampleId, take)
  return take
}

type FactoryAudio = NonNullable<ReturnType<typeof factoryAudioFromUrl>>

// The notes a way is asked of, by the url of the audio: worked out once for each.
const askedByUrl = new Map<string, FactorySound>()

/** The notes a way is asked of: the listed sound's, or under a variant the variant's without its touch. */
function asked(baseUrl: string, base: FactoryAudio): FactorySound {
  if (!base.variation) return base.of.sound
  const known = askedByUrl.get(baseUrl)
  if (known) return known
  const plain = varySound(base.of.sound, { ...base.variation, touch: 0 })
  askedByUrl.set(baseUrl, plain)
  return plain
}

/**
 * The notes a way is asked of for the audio at `baseUrl`, a factory sound's
 * or a variant's: what the library's `waysFor` and `wayTakes` are given, so
 * that what is listed and counted is what `factorySoundFromUrl` then plays.
 * Undefined for any other url, and while the sound is not known.
 */
export function wayTakeNotes(baseUrl: string): FactorySound | undefined {
  const base = factoryAudioFromUrl(baseUrl)
  return base ? asked(baseUrl, base) : undefined
}

function recipe(url: string, read: { baseUrl: string } & WayTake, base: FactoryAudio, own: FactorySound): FactorySound {
  const plain = asked(read.baseUrl, base)
  const played = playSound(plain, playing(read))
  if (played === plain) return own
  const named = (sound: FactorySound): FactorySound => ({ ...sound, id: url.slice(FACTORY_URL_SCHEME.length) })
  if (!base.variation) return named(played)
  // Under a variant the touch is put on what the way wrote.
  const { seed, touch } = base.variation
  return named(varySound(played, { seed, chords: 0, speed: 0, pattern: 0, touch }))
}

/** A pass that is known here, by its sample id. */
function takeOf(sampleId: number): KnownTake | undefined {
  const url = urlsById.get(sampleId)
  return url === undefined ? undefined : takeAt(sampleId, url)
}

/**
 * The sample id of the audio a pass plays another way: its sound's, or its
 * variant's. Null for an id no pass known here has, and while its sound is
 * not known.
 */
export function wayTakeBase(sampleId: number): number | null {
  return takeOf(sampleId)?.base ?? null
}

/**
 * The sample id of the audio a pass's url says it plays another way, from
 * the url alone. Null for any other url, and while its sound is not known.
 */
export function wayTakeBaseFromUrl(url: string): number | null {
  const read = readWayTakeUrl(url)
  return (read ? factoryAudioFromUrl(read.baseUrl)?.sampleId : undefined) ?? null
}

/**
 * The same from the url and the sample id of the pass's listed sound alone,
 * so a held piece can say which audio a pass of a pack's sound plays before
 * the pack has arrived. Null for any other url.
 */
export function wayTakeBaseOf(sampleId: number, url: string): number | null {
  const read = readWayTakeUrl(url)
  return read ? factoryAudioIdFromUrl(sampleId, read.baseUrl) : null
}

/**
 * Whether a pass is the audio it plays, note for note: its recipe is that
 * audio's own, so it is one render under two ids.
 */
export function wayTakeIsItsAudio(sampleId: number): boolean {
  const take = takeOf(sampleId)
  return take !== undefined && take.sample.sound === factorySample(take.base)?.sound
}

readWayTakesWith({
  has: (sampleId) => urlsById.has(sampleId),
  sample: (sampleId) => takeOf(sampleId)?.sample,
  listed: (sampleId) => takeOf(sampleId)?.of ?? null,
  sound: (url) => {
    if (readWayTakeUrl(url) === null) return null
    const sampleId = wayTakeSampleId(url)
    // A url whose number another pass has is still its own pass: it is worked out and not kept.
    return (sampleId === null ? workedOut(WAY_TAKE_SAMPLE_ID_BASE, url) : takeAt(sampleId, url))?.sample.sound
  },
})

/** What a stroke names its sound by: enough to say where each audio it plays comes from. */
export interface AudioOwner {
  /** The stroke's sound. */
  sampleId: number
  /** Where that sound's audio comes from. */
  url: string
}

/**
 * What an audio a stroke plays is: where it comes from, and the recipe it is
 * rendered from where it has one. The stroke's sound is at the stroke's url;
 * a variant of it and a pass of a way are at urls that say what they are.
 * Null for an id that is none of these: nothing falls back to the sound as
 * listed, which would play with no word that it is the wrong audio.
 */
export function strokeAudio(owner: AudioOwner, audioId: number): { url: string; recipe: FactorySound | undefined } | null {
  if (audioId === owner.sampleId) return { url: owner.url, recipe: factorySample(audioId)?.sound }
  const variant = variantOf(audioId)
  if (variant) return { url: variantUrl(owner.url, variant), recipe: factorySample(audioId)?.sound }
  const url = urlsById.get(audioId)
  return url === undefined ? null : { url, recipe: takeAt(audioId, url)?.sample.sound }
}
