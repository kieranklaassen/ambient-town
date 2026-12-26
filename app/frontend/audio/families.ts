// Where an instrument and a factory sound belong, in the words the lists
// share. The Presets list has had its groups from the bank (Pads, Keys, Bass
// and on to Drums); the instrument picker had none, and the Samples list
// went by the kind of sound alone, where every drum loop, glitch loop and
// bass line was a "Beat loop" among a hundred. Both are worked out here from
// what the bank already says, so a new instrument or sound is filed with no
// list to keep: an instrument goes where most of its presets are, but for the
// few in `FILED_BY_HAND`, and a sound played on a kit or on a bass goes with
// the drums, the glitches or the basses before it goes by its kind.

import type { SoundKind } from '@kieranklaassen/live-mix'
import { FACTORY_PRESET_CATEGORIES, type FactoryPreset, type FactorySound } from '@kieranklaassen/live-mix/dsp'

import { PRESETS } from './factory'
import { factorySample, listedSampleId } from './factory-sounds'

/** A family of instruments: a group of the bank's presets, by its id and the name the lists give it. */
export interface InstrumentFamily {
  /** The id of the preset category: "drum", "keys". */
  id: string
  /** What the lists call it: "Drums", "Keys". */
  label: string
  /**
   * The words it is found by in a search, lower case: its name, and what
   * else a person types when they mean it ("beat" and "percussion" for the
   * drums). A typed word of three letters or more finds the family when one
   * of these starts with it.
   */
  words: readonly string[]
}

/** What else a family is asked for by, beside the name its group has. */
const FAMILY_WORDS: Readonly<Record<string, readonly string[]>> = {
  pad: ['synth', 'synths'],
  keys: ['piano', 'pianos', 'keyboard', 'keyboards'],
  bass: ['basses'],
  bell: ['mallets', 'chimes'],
  string: ['bowed'],
  plucked: ['plucks'],
  wind: ['winds', 'brass', 'woodwind', 'woodwinds'],
  voice: ['vocal', 'vocals'],
  organ: [],
  drone: [],
  texture: ['noise', 'weather'],
  drum: ['beat', 'beats', 'percussion', 'rhythm', 'kit', 'kits'],
}

/** The families in the order the bank names its groups: the order the picker lists them in. */
export const INSTRUMENT_FAMILIES: readonly InstrumentFamily[] = FACTORY_PRESET_CATEGORIES.map(({ id, label }) => ({
  id,
  label,
  words: [...new Set([label.toLowerCase(), id, ...(FAMILY_WORDS[id] ?? [])])],
}))

const familiesById = new Map(INSTRUMENT_FAMILIES.map((family) => [family.id, family]))

/** The family most of an instrument's presets are in; of two that hold as many, the one the bank names first. */
function familiesOf(presets: readonly FactoryPreset[]): Map<string, InstrumentFamily> {
  const counts = new Map<string, Map<string, number>>()
  for (const { instrument, category } of presets) {
    const own = counts.get(instrument.deviceId) ?? new Map<string, number>()
    own.set(category, (own.get(category) ?? 0) + 1)
    counts.set(instrument.deviceId, own)
  }
  const families = new Map<string, InstrumentFamily>()
  for (const [deviceId, own] of counts) {
    let most: InstrumentFamily | undefined
    for (const family of INSTRUMENT_FAMILIES) {
      if ((own.get(family.id) ?? 0) > (most ? own.get(most.id)! : 0)) most = family
    }
    if (most) families.set(deviceId, most)
  }
  return families
}

/**
 * The instruments a count of their presets files where nobody looks for them.
 * A synthesizer that can be anything has presets everywhere, and one more of
 * a brass line than of a bass is no reason to list it with the winds. Each is
 * filed by what it is.
 */
export const FILED_BY_HAND: Readonly<Record<string, string>> = {
  // One voice of three oscillators, for basses and leads.
  'three-waves': 'bass',
  // Struck through gates that close like the skin of a hand drum.
  'two-gates': 'plucked',
  // The bowed strings, whatever the bank has of them.
  'solo-cello': 'string',
  'solo-viola': 'string',
  'solo-violin': 'string',
  'string-section': 'string',
  // Bowed as well, and the lowest there is.
  'double-bass': 'bass',
}

const familyByInstrument = familiesOf(PRESETS)
for (const [deviceId, family] of Object.entries(FILED_BY_HAND)) familyByInstrument.set(deviceId, familiesById.get(family)!)

/**
 * The family an instrument is listed under: where most of its presets in the
 * bank are, which is where the Presets list has most of them too, or where
 * `FILED_BY_HAND` has it. Undefined for an instrument the bank has no preset
 * of and nobody filed: a plug-in, or one this build does not know.
 */
export function instrumentFamily(deviceId: string): InstrumentFamily | undefined {
  return familyByInstrument.get(deviceId)
}

/** A family by the id of its preset category. */
export function instrumentFamilyById(id: string): InstrumentFamily | undefined {
  return familiesById.get(id)
}

/** What a family is asked for by: its id as the bank writes it ("drum"), and what its group is called ("drums"). */
function namesOf(family: InstrumentFamily): string[] {
  return [...new Set([family.id, family.label.toLowerCase()])]
}

/** Every name an instrument family is asked for by, a family's id ahead of its group's name: what a tool offers for its family. */
export const INSTRUMENT_FAMILY_NAMES: readonly string[] = [...new Set(INSTRUMENT_FAMILIES.flatMap(namesOf))]

/** An instrument family by its id or by what its group is called, so "drum" and "drums" are one family. An id wins where the two would name different families. */
export function instrumentFamilyNamed(name: string): InstrumentFamily | undefined {
  const asked = name.trim().toLowerCase()
  return familiesById.get(asked) ?? INSTRUMENT_FAMILIES.find((family) => namesOf(family).includes(asked))
}

/** A typed word is taken for a family's from this many letters: "p" and "pa" are the start of a name, "pad" and "pia" may be a family. */
const FAMILY_WORD_LETTERS = 3

/** Whether a search finds a family: every word typed is three letters or more and starts one of the words it goes by. */
export function familyAnswers(family: InstrumentFamily | undefined, words: readonly string[]): boolean {
  return (
    family !== undefined &&
    words.length > 0 &&
    words.every((word) => word.length >= FAMILY_WORD_LETTERS && family.words.some((own) => own.startsWith(word)))
  )
}

/**
 * The families of factory sounds that have a group of their own in the
 * Samples list, ahead of the kind of sound: a sound of one is listed there
 * and nowhere else.
 */
export type SoundFamily = 'bass' | 'drums' | 'glitch'

/** What a group of the Samples list goes by: a family where the sound has one, else its kind. */
export type SoundGroup = SoundKind | SoundFamily

export const SOUND_FAMILIES: readonly SoundFamily[] = ['bass', 'drums', 'glitch']

/** What a family of sounds is asked for by: its own name, and the names of the instrument family that goes by it, so "drum" is the drum loops as it is the kits. */
function soundFamilyNames(family: SoundFamily): string[] {
  const instruments = instrumentFamilyNamed(family)
  return [...new Set([family, ...(instruments ? namesOf(instruments) : [])])]
}

/** Every name a family of sounds is asked for by, its own name first. */
export const SOUND_FAMILY_NAMES: readonly string[] = [...new Set(SOUND_FAMILIES.flatMap(soundFamilyNames))]

/** A family of sounds by any name it is asked for by. */
export function soundFamilyNamed(name: string): SoundFamily | undefined {
  const asked = name.trim().toLowerCase()
  return SOUND_FAMILIES.find((family) => family === asked) ?? SOUND_FAMILIES.find((family) => soundFamilyNames(family).includes(asked))
}

export const SOUND_FAMILY_LABELS: Readonly<Record<SoundFamily, string>> = {
  bass: 'Bass',
  drums: 'Drums',
  glitch: 'Glitch',
}

/** What the info view says a family's group holds. */
export const SOUND_FAMILY_INFO: Readonly<Record<SoundFamily, string>> = {
  bass: 'The factory sounds played on a bass, all of them low: single notes, held tones and bass lines. A line keeps time with the piece.',
  drums: 'The factory sounds played on the Drum Kit and the Club Kit: loops of kick, snare, hats, toms, brushes and hand drums, fills, and single hits. A loop or a fill keeps time with the piece; a fill ends, and a single hit is played as it is.',
  glitch: 'The factory sounds played on the Glitch Kit: loops of clicks, pops, static and small digital faults. Each keeps time with the piece.',
}

/** The instrument whose keys are small digital faults: a sound played on it is a glitch, on any other kit a drum. */
const GLITCH_KIT = 'glitch-kit'

/** The highest note of a sound that is all bass: E3 in the key the bank is written in (as `isBassSound`). */
const BASS_TOP_NOTE = 52

const presetsById = new Map(PRESETS.map((preset) => [preset.id, preset]))

/** The instrument a factory sound is played on, by device id, where its recipe says. */
function instrumentOfSound(sound: FactorySound): string | undefined {
  const patch = typeof sound.patch === 'string' ? presetsById.get(sound.patch) : sound.patch
  return patch?.instrument?.deviceId
}

/**
 * The family of a factory sound, from its recipe: one played on a kit is a
 * drum sound (a loop, a fill, a single hit) or, on the Glitch Kit, a glitch;
 * one played on an instrument of the Bass family and written wholly in the
 * bass is a bass. Every other sound has none and goes by its kind. A low
 * drone on a cello is a drone: a bass is what a bass plays.
 */
export function familyOfSound(sound: FactorySound): SoundFamily | undefined {
  if (sound.kit) return instrumentOfSound(sound) === GLITCH_KIT ? 'glitch' : 'drums'
  if (sound.source !== undefined || sound.phrase.notes.length === 0) return undefined
  const instrument = instrumentOfSound(sound)
  if (instrument === undefined || instrumentFamily(instrument)?.id !== 'bass') return undefined
  return sound.phrase.notes.every((note) => note.note <= BASS_TOP_NOTE) ? 'bass' : undefined
}

// A sound's family never changes, and a list of thousands asks for it on every draw.
const familyBySample = new Map<number, SoundFamily | undefined>()

/**
 * The family of a factory sound by its sample id, by a variant's, or by that of a pass of a way: bass,
 * drums or glitch, and undefined for every other sound, for a sample that is
 * no factory sound, and for one of a pack that has not arrived.
 */
export function soundFamily(sampleId: number): SoundFamily | undefined {
  const of = listedSampleId(sampleId)
  if (familyBySample.has(of)) return familyBySample.get(of)
  const sound = factorySample(of)?.sound
  if (!sound) return undefined
  const family = familyOfSound(sound)
  familyBySample.set(of, family)
  return family
}

/** An instrument of the Bass family: the keys of the computer and the glass are offered an octave lower for it. */
export function playsLow(instrumentId: string): boolean {
  return instrumentFamily(instrumentId)?.id === 'bass'
}
