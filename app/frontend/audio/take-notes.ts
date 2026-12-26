// The notes a take was played with, kept beside its audio: the take itself is what sounded, with every
// bend in it, and these are what the hands did, so the phrase can be read, and made again as a sound of
// its own on any instrument (create_sound). In the form an instrument is sent a phrase in (docs/fingers.md).

import type { NoteFingers } from '@kieranklaassen/live-mix'
import type { PhraseNote } from '@kieranklaassen/live-mix/dsp'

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

/** The notes of a kept section as its take keeps them; undefined where none was struck, or more than a sound is made of. */
export function takeNotes(notes: readonly KeptNote[]): readonly TakeNote[] | undefined {
  if (notes.length === 0 || notes.length > MADE_SOUND_MAX_NOTES) return undefined
  return notes.map(({ pitch, startSec, durationSec, gain, fingers }) => ({
    note: near(pitch),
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
