// A way of playing, drawn: each of its different passes as a small roll of
// the notes it plays, time left to right and pitch upward, with what differs
// from the notes as written marked. The picture is the rule itself, run: on
// the notes a stroke plays, for the way the stroke has, and on a few notes
// written here for the list of every way, so that a way is seen for what it
// does also where it has nothing to play on the sound in hand.
//
// Pure: `way-picture.tsx` draws what this gives.

import { WAYS, playSound, wayTakes, type VariedPlaying } from '@kieranklaassen/live-mix/dsp'

import { wayPassesPlayed, wayRow, waysPlayedHere } from './stroke-ways'

/** A note of a pass as it is drawn: where it starts and how long it lasts as shares of the pass, how high it is as a share of the picture. */
export interface PassMark {
  x: number
  w: number
  y: number
  /** `same`: a note as written. `new`: a note the way wrote, or moved here. `rest`: a written note this pass does not play. */
  kind: 'same' | 'new' | 'rest'
}

/** One pass of a way, drawn. */
export interface PassPicture {
  marks: PassMark[]
}

/** How many notes of a pass are drawn: a beat of more reads as a band, and says no more for it. */
const MOST_MARKS = 64
/** How many passes the picture of a way in the list shows. */
export const LISTED_PASSES = 4

interface Note {
  atSec: number
  durSec: number
  note: number
}

/** The notes of the first pass of a playing, earliest first: a sound played round is written for several. */
function firstPass(playing: VariedPlaying): Note[] {
  const from = playing.skipSec ?? 0
  const to = from + playing.durationSec
  return playing.phrase.notes
    .filter((note) => note.atSec < to - 1e-6 && note.atSec + note.durSec > from + 1e-6)
    .slice()
    .sort((a, b) => a.atSec - b.atSec || a.note - b.note)
    .slice(0, MOST_MARKS)
}

/** A note as two notes are told apart: its start to a ten-thousandth of a second, its pitch to a cent. */
const noteKey = (note: Note): string => `${Math.round(note.atSec * 1e4)} ${Math.round(note.note * 100)}`

/**
 * The passes of a way drawn against the notes as written: every pass on the
 * same span of time and of pitch, so that they are read side by side.
 */
export function passPictures(written: VariedPlaying, passes: readonly VariedPlaying[]): PassPicture[] {
  const from = written.skipSec ?? 0
  const span = written.durationSec > 0 ? written.durationSec : 1
  const base = firstPass(written)
  const played = passes.map(firstPass)
  const pitches = [base, ...played].flat().map((note) => note.note)
  const low = Math.min(...pitches)
  const high = Math.max(...pitches)
  const share = (sec: number): number => Math.min(1, Math.max(0, (sec - from) / span))
  const mark = (note: Note, kind: PassMark['kind']): PassMark => {
    const x = share(note.atSec)
    return { x, w: share(note.atSec + note.durSec) - x, y: high > low ? (note.note - low) / (high - low) : 0.5, kind }
  }
  const writtenKeys = new Set(base.map(noteKey))
  return played.map((notes) => {
    const keys = new Set(notes.map(noteKey))
    return {
      marks: [
        // The rests lie under the notes that sound.
        ...base.filter((note) => !keys.has(noteKey(note))).map((note) => mark(note, 'rest')),
        ...notes.map((note) => mark(note, writtenKeys.has(noteKey(note)) ? 'same' : 'new')),
      ],
    }
  })
}

/** Whether no pass has a note of the way's own: the way only leaves notes out, and what sounds is as written. */
export function noneNew(passes: readonly PassPicture[]): boolean {
  return !passes.some((pass) => pass.marks.some((mark) => mark.kind === 'new'))
}

/**
 * The notes as written, drawn: any pass of a way has them among its marks,
 * the ones it plays as they are and the ones it leaves out.
 */
export function writtenPicture(pass: PassPicture): PassPicture {
  return { marks: pass.marks.filter((mark) => mark.kind !== 'new').map((mark) => ({ ...mark, kind: 'same' })) }
}

type Named = Parameters<typeof wayPassesPlayed>[0]
type NoteSounds = Parameters<typeof wayPassesPlayed>[1]

/**
 * The way a stroke is played, drawn on the notes the stroke plays: a picture
 * for each of its different passes, as its pips stand. Null for a stroke with
 * no way, and where its notes are not here to be read.
 */
export function strokeWayPictures(stroke: Named, sounds?: NoteSounds): PassPicture[] | null {
  const played = wayPassesPlayed(stroke, sounds)
  return played ? passPictures(played.written, played.passes) : null
}

type ListSounds = Parameters<typeof waysPlayedHere>[1]

/**
 * Every way a stroke can be given, drawn on the notes the stroke plays: its
 * first passes side by side, by the way's id. A way that has nothing to play
 * on the stroke is not in it: the list draws that one on the notes written
 * below (`wayExamplePictures`).
 */
export function strokeListPictures(stroke: Named, sounds: ListSounds): Map<string, PassPicture[]> {
  const drawn = new Map<string, PassPicture[]>()
  for (const [id, played] of waysPlayedHere(stroke, sounds, LISTED_PASSES)) drawn.set(id, passPictures(played.written, played.passes))
  return drawn
}

// The notes the list's pictures are drawn on ---------------------------------------------------------------------

const eighths = (pitches: readonly (number | null)[]): Note[] =>
  pitches.flatMap((note, place) => (note === null ? [] : [{ atSec: place * 0.5, durSec: 0.4, note }]))

/** A chord of four notes held through a loop. */
const HELD: VariedPlaying = { phrase: { notes: [48, 55, 60, 64].map((note) => ({ atSec: 0, durSec: 12, note })) }, durationSec: 8, skipSec: 1, loopCrossfadeSec: 2 }
/** A phrase of six notes with two rests in it, played round. */
const PHRASE: VariedPlaying = { phrase: { notes: eighths([60, 64, 67, null, 72, 67, 64, null]) }, durationSec: 4, loopCrossfadeSec: 0.2, loopFold: 'linear', bpm: 120 }
/** A phrase of eight notes with no rest, played round. */
const RUN: VariedPlaying = { phrase: { notes: eighths([60, 62, 64, 67, 69, 67, 64, 62]) }, durationSec: 4, loopCrossfadeSec: 0.2, loopFold: 'linear', bpm: 120 }
/** One note struck once, which ends. */
const HIT: VariedPlaying = { phrase: { notes: [{ atSec: 0, durSec: 0.3, note: 60 }] }, durationSec: 4 }

/** The notes a way of each family is drawn on first: a chord for the ways that deal a chord out, a phrase for the rest. */
const EXAMPLES: Record<string, readonly VariedPlaying[]> = {
  'one-at-a-time': [HELD, PHRASE, RUN, HIT],
  held: [HELD, PHRASE, RUN, HIT],
}
const OTHERS: readonly VariedPlaying[] = [PHRASE, RUN, HELD, HIT]
/** The seed the list's pictures are drawn from: any one, the same every time. */
const EXAMPLE_SEED = 1

const examples = new Map<string, PassPicture[]>()

/**
 * A way drawn on a few notes written here, its first passes side by side:
 * what the way does, whatever sound is in hand. Empty for a way this build's
 * table does not have, and for one that plays none of the examples.
 */
export function wayExamplePictures(id: string): PassPicture[] {
  const known = examples.get(id)
  if (known) return known
  const row = wayRow(id)
  let drawn: PassPicture[] = []
  for (const sound of row ? (EXAMPLES[row.family] ?? OTHERS) : []) {
    const playing = { way: id, seed: EXAMPLE_SEED, far: row?.far.default }
    const { takes } = wayTakes(sound, playing)
    if (takes < 2) continue
    drawn = passPictures(sound, Array.from({ length: Math.min(takes, LISTED_PASSES) }, (_, take) => playSound(sound, { ...playing, take })))
    break
  }
  examples.set(id, drawn)
  return drawn
}

/** The ways of the table that no example here can be drawn for: none, which a test holds. */
export function waysWithoutExample(): string[] {
  return WAYS.filter((way) => wayExamplePictures(way.id).length < 2).map((way) => way.id)
}
