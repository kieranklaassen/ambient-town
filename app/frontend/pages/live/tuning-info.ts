import { KEY_TUNINGS, KEY_TUNING_LABELS, KEY_TUNING_NOTES, KEY_TUNING_SCALES, tuneKey, type KeyTuningId } from '@kieranklaassen/live-mix/dsp'

import type { Tunes } from '@/audio/own-tuning'
import { NOTE_NAMES, SCALES } from '@/audio/play-tools'
import { tuningLaidOn } from '@/audio/tuning-phrase'

/** The name of the scale a tuning is laid on, where picking it for the piece sets one. */
export function tuningScaleName(tuning: KeyTuningId): string | null {
  const scale = KEY_TUNING_SCALES[tuning]
  return SCALES.find(({ id }) => id === scale)?.label ?? null
}

/** A kind of tuning, as a musician looks for one. */
export interface TuningKind {
  id: string
  label: string
  /** The name in the narrow column beside the list, where the whole one does not fit. */
  short?: string
  /** What the tunings of it have in common, for the info view. */
  about: string
  tunings: readonly KeyTuningId[]
}

const KINDS: readonly TuningKind[] = [
  {
    id: 'everyday',
    label: 'Everyday',
    about: 'the ones that suit any piece: twelve even steps, and pure chords that move',
    tunings: ['equal', 'by-ear'],
  },
  {
    id: 'pure',
    label: 'Pure',
    about: 'built of pure fifths, thirds and sevenths above one root, which stand still where Equal beats',
    tunings: ['just', 'pythagorean', 'long-piano', 'sevens', 'neutral'],
  },
  {
    id: 'overtones',
    label: 'From the overtones',
    short: 'Overtones',
    about: 'read off the overtones of one tone, or bent towards them',
    tunings: ['overtones', 'undertones', 'blue'],
  },
  {
    id: 'keyboards',
    label: 'Old keyboards',
    about: 'what organs and plucked keyboards were tuned in before Equal: sweet near the root, sharper far from it',
    tunings: ['meantone', 'well', 'sixth-comma', 'third-comma'],
  },
  {
    id: 'steps',
    label: 'Other steps',
    about: 'five or seven steps to the octave in place of twelve, even ones and those of the gamelan',
    tunings: ['five-equal', 'seven-equal', 'slendro', 'pelog'],
  },
  {
    id: 'quarter-tones',
    label: 'Maqam and dastgah',
    short: 'Maqam',
    about: 'melodic scales of the east with their quarter tones, to be played as a line over a drone',
    tunings: ['rast', 'bayati', 'hijaz', 'saba', 'sikah', 'shur'],
  },
]

const kinded = new Set(KINDS.flatMap(({ tunings }) => tunings))
const others = KEY_TUNINGS.filter((id) => !kinded.has(id))

/** Every tuning the engine has, under its kind. One that came with a newer engine and is in no kind here is listed all the same. */
export const TUNING_KINDS: readonly TuningKind[] =
  others.length > 0 ? [...KINDS, { id: 'more', label: 'More', about: 'the ones that are of no kind above', tunings: others }] : KINDS

export function tuningKind(tuning: KeyTuningId): TuningKind {
  return TUNING_KINDS.find(({ tunings }) => tunings.includes(tuning)) ?? TUNING_KINDS[0]
}

/** One of the twelve keys above the root as a tuning has it. */
export interface TunedStep {
  /** Keys above the root, 0 to 11. */
  step: number
  name: string
  /** How far it lies from Equal, in cents. */
  cents: number
  /** Its place above the root as the tuning is written: "5/4", or "386 c". */
  written: string
  /** The tuning is made for it. The keys a set is not laid on are false: they sound the nearest of its tones, or lie as in Equal. */
  laid: boolean
}

/** The twelve keys from the root up, each where the tuning puts it. */
export function tunedSteps(tuning: KeyTuningId, root: number): TunedStep[] {
  const laid = tuningLaidOn(tuning)
  return Array.from({ length: 12 }, (_, step) => {
    const key = 60 + step
    return {
      step,
      name: NOTE_NAMES[(root + step) % 12],
      cents: (tuneKey(key, { tuning, root: 0 }) - key) * 100,
      written: KEY_TUNING_NOTES[tuning].keys[step],
      laid: laid === null || laid.includes(step),
    }
  })
}

/** Cents as they are read beside a note: signed, whole, and nothing for less than half of one. */
export function centsText(cents: number): string {
  const whole = Math.round(cents)
  return whole === 0 ? '0' : whole > 0 ? `+${whole}` : `−${-whole}`
}

/** A tuning and its root as one reads them: "Just on D". Equal has no root, and the piece's own is not said. */
export function tuningName(tuning: KeyTuningId, root?: number | null): string {
  const label = KEY_TUNING_LABELS[tuning]
  return tuning === 'equal' || root === null || root === undefined ? label : `${label} on ${NOTE_NAMES[root]}`
}

/** What is said, quietly, where something plays that a tuning does not reach in full; null where it does. */
export function tunesNote(tunes: Tunes, name: string): string | null {
  switch (tunes) {
    case 'whole-keys':
      return `${name} plays whole keys: each note goes to the key nearest its pitch.`
    case 'drums':
      return `The keys of ${name} are drums, which no tuning moves.`
    case 'none':
      return `${name} has no notes a tuning could move.`
    case 'notes':
      return null
  }
}
