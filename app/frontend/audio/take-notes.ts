// The notes a take was played with, kept beside its audio: the take itself is what sounded, with every
// bend in it, and these are what the hands did, so the phrase can be read, and made again as a sound of
// its own on any instrument (create_sound). In the form an instrument is sent a phrase in (docs/fingers.md).

import type { NoteFingers } from '@kieranklaassen/live-mix'
import { type KeyTuning, type PhraseNote, tuneKey } from '@kieranklaassen/live-mix/dsp'

import { fingersFrom } from './finger-notes'
import type { KeptNote } from './keep-buffer'
import { MADE_SOUND_MAX_NOTES } from './made-sounds'

export interface TakeNote extends PhraseNote {
  /** 0..1. */
  gain: number
  fingers?: NoteFingers
}

/** To a tenth of a millisecond, and a thousandth of a key. */
const at = (sec: number) => Math.round(sec * 1e4) / 1e4
const near = (value: number) => Math.round(value * 1e3) / 1e3

const written = (fingers: NoteFingers): NoteFingers =>
  Object.fromEntries(Object.entries(fingers).map(([axis, line]) => [axis, line.map(([sec, value]) => [at(sec), near(value)])]))

/** Two pitches nearer than this, in keys, are one: what is written of a note is to a thousandth. */
const SAME_PITCH = 0.0015

/**
 * The key a pitch is in a tuning, or the pitch itself where no key sounds there (a sung note, or one struck
 * before the tuning was changed). Written as its key, a phrase made again is tuned once and sounds as it was
 * played; written as its pitch, a tuning would be laid over a tuning. Under By ear any chord may have been
 * the one that sounded.
 */
function keyAt(pitch: number, tuning: KeyTuning | undefined): number {
  if (!tuning || tuning.tuning === 'equal') return pitch
  const chords = tuning.tuning === 'by-ear' ? Array.from({ length: 12 }, (_, chordRoot) => ({ ...tuning, chordRoot })) : [tuning]
  const near = Math.round(pitch)
  // No tuning puts a key further from its place than this.
  for (const key of [near, near - 1, near + 1, near - 2, near + 2]) {
    if (key >= 0 && key <= 127 && chords.some((context) => Math.abs(tuneKey(key, context) - pitch) < SAME_PITCH)) return key
  }
  return pitch
}

/**
 * The notes of a kept section as its take keeps them, played in `tuning`; undefined where none was struck, or
 * more than a sound is made of.
 */
export function takeNotes(notes: readonly KeptNote[], tuning?: KeyTuning): readonly TakeNote[] | undefined {
  if (notes.length === 0 || notes.length > MADE_SOUND_MAX_NOTES) return undefined
  return notes.map(({ pitch, startSec, durationSec, gain, fingers }) => ({
    note: near(keyAt(pitch, tuning)),
    atSec: at(startSec),
    durSec: Math.max(0.001, at(durationSec)),
    gain: near(Math.min(1, Math.max(0, gain))),
    ...(fingers ? { fingers: written(fingers) } : {}),
  }))
}

const isNumber = (value: unknown): value is number => typeof value === 'number' && Number.isFinite(value)

/** The notes of a take as they come from a saved session: none where any of them is no note. */
export function takeNotesFrom(value: unknown): readonly TakeNote[] | undefined {
  if (!Array.isArray(value) || value.length === 0 || value.length > MADE_SOUND_MAX_NOTES) return undefined
  const read: TakeNote[] = []
  for (const each of value) {
    if (typeof each !== 'object' || each === null) return undefined
    const { note, atSec, durSec, gain, fingers } = each as Record<string, unknown>
    if (!isNumber(note) || !isNumber(atSec) || !isNumber(durSec) || !isNumber(gain)) return undefined
    if (note < 0 || note > 127 || atSec < 0 || durSec <= 0 || gain < 0 || gain > 1) return undefined
    const lines = fingersFrom(fingers)
    read.push({ note, atSec, durSec, gain, ...(lines ? { fingers: lines } : {}) })
  }
  return read
}
