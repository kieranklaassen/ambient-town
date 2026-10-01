// Generative chords for the selected instrument: the chord generator of
// kkfonie's Lilt, as this app sets it up. The three files under ./lilt are
// Lilt's own TypeScript, copied unchanged (lilt/README.md says from where);
// this module maps the app's few choices onto Lilt's parameter record. Pure:
// no React, no AudioContext. ChordPlayer (chord-player.ts) does the playing.

import type { ChordParameters } from './chord-engine'
import { modes } from './lilt/modes'
import {
  chordLabel,
  colorOptions,
  defaults,
  generateDegrees,
  noteName,
  partColors,
  scales,
  voiceChords,
} from './lilt/music'
import { NOTE_NAMES, type ScaleId, type ScaleLock } from './play-tools'

/** The timeline has no tempo; its grid does: strokes snap to half seconds, and that is one beat. */
export const CHORD_BEAT_SEC = 0.5
export const CHORD_BEATS_PER_BAR = 4

/** Lilt's feel that composes from one moving note and the tonic triad; it has its own colours. */
const PART_FEEL = 2

export const CHORD_FEELS = modes.map(({ id, label, description }) => ({ id, label, description }))

export const CHORD_RHYTHMS = [
  { value: 0, label: 'Held' },
  { value: 1, label: 'Halves' },
  { value: 2, label: 'Quarters' },
  { value: 3, label: 'Eighths' },
  { value: 4, label: 'Offbeats' },
] as const

/** How long a chord lasts. `value` is Lilt's bars choice: 1, 2, 4 or 8 bars of four beats. */
export const CHORD_LENGTHS = [0, 1, 2, 3].map((value) => ({
  value,
  seconds: (1 << value) * CHORD_BEATS_PER_BAR * CHORD_BEAT_SEC,
}))

export const CHORD_OCTAVES = [2, 3, 4, 5] as const

/** The colours a feel offers; `value` is Lilt's colour id. */
export function chordColours(feel: number): readonly { value: number; label: string }[] {
  return feel === PART_FEEL ? partColors : colorOptions
}

/** What the Chords panel edits. Everything else a feel brings with it. */
export interface ChordSetup {
  /** A Lilt feel id. */
  feel: number
  /** One of `chordColours(feel)`, on all four chords. */
  colour: number
  /** One of `CHORD_RHYTHMS`; choosing a feel sets it to the feel's own. */
  rhythm: number
  /** One of `CHORD_LENGTHS`. */
  length: number
  octave: number
  /** The four chords, as scale degrees 0 to 6. */
  degrees: readonly number[]
}

/**
 * Open, held triads, eight seconds each: four chords fill the timeline's
 * 32-second loop once. I, iii, vi, IV in the major key the scale bar starts in.
 */
export const DEFAULT_CHORDS: ChordSetup = {
  feel: 1,
  colour: 0,
  rhythm: 0,
  length: 2,
  octave: 3,
  degrees: [0, 2, 5, 3],
}

function feelOf(id: number) {
  return modes.find((mode) => mode.id === id) ?? modes[1]
}

/** Another feel: its rhythm comes with it, and the colour moves to one the feel has. */
export function withFeel(setup: ChordSetup, feel: number): ChordSetup {
  const colours = chordColours(feel)
  return {
    ...setup,
    feel,
    rhythm: feelOf(feel).parameters.rhythm,
    colour: colours.some(({ value }) => value === setup.colour) ? setup.colour : colours[0].value,
  }
}

// Lilt ships natural minor, major and Dorian as rows 0 to 2. Its generator
// and voicing read any seven-note row, so the scale lock's other modes are
// appended (Lilt's own rule for such tables: append, never reorder).
function scaleRow(steps: number[]): number {
  const found = scales.findIndex(
    (row) => row.length === steps.length && row.every((step, i) => step === steps[i]),
  )
  return found >= 0 ? found : scales.push(steps) - 1
}

const MINOR = { row: 0, name: 'minor' }
const MAJOR = { row: 1, name: 'major' }
const DORIAN = { row: 2, name: 'Dorian' }
const LYDIAN = { row: scaleRow([0, 2, 4, 6, 7, 9, 11]), name: 'Lydian' }
const MIXOLYDIAN = { row: scaleRow([0, 2, 4, 5, 7, 9, 10]), name: 'Mixolydian' }
const PHRYGIAN = { row: scaleRow([0, 1, 3, 5, 7, 8, 10]), name: 'Phrygian' }

/**
 * The seven-note scale chords are built from for each scale of the lock. The
 * five-note scales take the mode they are cut from, so locked keys always
 * fit the chords; whole tone has no such mode and takes the nearest, Lydian.
 */
const CHORD_SCALES: Record<ScaleId, { row: number; name: string }> = {
  major: MAJOR,
  minor: MINOR,
  dorian: DORIAN,
  lydian: LYDIAN,
  mixolydian: MIXOLYDIAN,
  'major-pentatonic': MAJOR,
  'minor-pentatonic': MINOR,
  hirajoshi: MINOR,
  'in-sen': PHRYGIAN,
  'whole-tone': LYDIAN,
}

/** The key the chords are in, as the panel names it: "D minor". */
export function chordKeyName(lock: ScaleLock): string {
  return `${NOTE_NAMES[lock.root]} ${CHORD_SCALES[lock.scale].name}`
}

/** Lilt's full parameter record for a setup in the scale bar's key. */
export function chordParameters(setup: ChordSetup, lock: ScaleLock): ChordParameters {
  const feel = feelOf(setup.feel)
  const [degree1, degree2, degree3, degree4] = setup.degrees
  return {
    ...defaults,
    ...feel.parameters,
    enabled: 1,
    root: lock.root,
    scale: CHORD_SCALES[lock.scale].row,
    style: feel.id,
    color: setup.colour,
    chordColor1: setup.colour,
    chordColor2: setup.colour,
    chordColor3: setup.colour,
    chordColor4: setup.colour,
    octave: setup.octave,
    rhythm: setup.rhythm,
    bars: setup.length,
    degree1,
    degree2,
    degree3,
    degree4,
  }
}

/**
 * The level of a chord note, as a share of what a key press gets on the
 * instrument that is playing: all of it at full velocity, so a feel's
 * quieter chords sit under what the keys play.
 */
export function chordShare(velocity: number): number {
  return velocity / 127
}

/** Four new chords, or with `replace` (0 to 3) a new one in that place only. */
export function generateChords(
  setup: ChordSetup,
  lock: ScaleLock,
  replace: number | null = null,
  random: () => number = Math.random,
): number[] {
  return generateDegrees(chordParameters(setup, lock), replace, random)
}

export interface ChordName {
  /** "Am", "Fmaj7"; for the Pärt feel its two notes, "E · D". */
  label: string
  /** The label with its bass when inverted, and the notes that sound. */
  detail: string
}

export function chordNames(setup: ChordSetup, lock: ScaleLock): ChordName[] {
  const p = chordParameters(setup, lock)
  return voiceChords(p).map((notes, step) => {
    const degree = setup.degrees[step]
    const voiced = chordLabel(p, degree, step, notes[0])
    return {
      label: chordLabel(p, degree, step),
      detail: `${voiced}: ${notes.map(noteName).join(' ')}`,
    }
  })
}
