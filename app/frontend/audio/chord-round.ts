// The piece's chords as notes: what the Chords device plays once round its
// four chords, written down, so an instrument can be rendered playing it and
// the render laid on the field as a stroke that repeats without a seam.

import type { PhraseNote } from '@kieranklaassen/live-mix/dsp'

import { ChordEngine, type ChordParameters } from './chord-engine'
import { chordShare } from './chords'
import { BEATS_PER_BAR, beatSecAt } from './tempo'

/** How much of the chord before the first is played ahead of it, at most: enough for its tail to ring into the start. */
export const CHORD_LEAD_MAX_SEC = 8

export interface ChordRound {
  /** The lead-in and then the chords, in seconds from the start of the lead-in. */
  notes: PhraseNote[]
  /** Seconds of lead-in: rendered and dropped, so the sound starts with the last chord still ringing, as it does when it comes round. */
  leadSec: number
  /** Seconds of the chords themselves: what is kept. */
  durationSec: number
  /** How many of the four chords are in it, from the first. */
  chords: number
}

export interface ChordRoundLimits {
  bpm: number
  /** The chords stop at the last whole one that ends inside this many seconds. */
  maxSec: number
  /** And at the last whole one that keeps the notes, lead-in included, to this many. */
  maxNotes: number
}

interface BeatNote {
  note: number
  velocity: number
  /** Beats from the start of the round. */
  start: number
  end: number
}

/** Every note of one round, from the engine that plays the chords live. */
function roundNotes(p: ChordParameters, bpm: number): { notes: BeatNote[]; chordBeats: number } {
  const engine = new ChordEngine({ beatsPerMinute: bpm, beatsPerBar: BEATS_PER_BAR })
  const roundBeats = engine.loopBeats(p)
  const notes: BeatNote[] = []
  const sounding = new Map<number, BeatNote>()
  const emit = (beat: number, note: number, velocity: number, on: boolean) => {
    const held = sounding.get(note)
    if (held) {
      held.end = beat
      sounding.delete(note)
    }
    if (!on) return
    const next = { note, velocity, start: beat, end: roundBeats }
    sounding.set(note, next)
    notes.push(next)
  }
  engine.process({ ...p, enabled: 1 }, 0, roundBeats, emit)
  // What still sounds at the end of the round ends there: the next round's first hit would end it.
  engine.stop(emit, roundBeats)
  return { notes: notes.filter((note) => note.end > note.start), chordBeats: roundBeats / 4 }
}

/**
 * One round of the four chords as the Chords device plays them with these
 * parameters: its feel, its rhythm, how long each chord is. Cut to the whole
 * chords that fit the limits (always at least the first), with the last of
 * them played ahead as a lead-in, so that a render which drops the lead-in
 * and repeats starts exactly as it goes on.
 */
export function chordRound(p: ChordParameters, { bpm, maxSec, maxNotes }: ChordRoundLimits): ChordRound {
  const beatSec = beatSecAt(bpm)
  const { notes, chordBeats } = roundNotes(p, bpm)
  const chordSec = chordBeats * beatSec
  const leadBeats = Math.min(chordBeats, CHORD_LEAD_MAX_SEC / beatSec)
  const chordOf = (note: BeatNote) => Math.min(3, Math.floor((note.start + 1e-8) / chordBeats))
  /** The end of chord `last` as a lead-in: its notes moved to just before beat 0, cut where they would start before the lead-in. */
  const leadIn = (last: number): BeatNote[] =>
    notes
      .filter((note) => chordOf(note) === last)
      .map((note) => ({
        ...note,
        start: Math.max(-leadBeats, note.start - (last + 1) * chordBeats),
        end: Math.min(0, note.end - (last + 1) * chordBeats),
      }))
      .filter((note) => note.end > note.start)
  let chords = 4
  while (chords > 1) {
    const fits = chords * chordSec <= maxSec + 1e-6
    const count = notes.filter((note) => chordOf(note) < chords).length + leadIn(chords - 1).length
    if (fits && count <= maxNotes) break
    chords -= 1
  }
  const kept = [...leadIn(chords - 1), ...notes.filter((note) => chordOf(note) < chords)]
  return {
    notes: kept.map((note) => ({
      note: note.note,
      atSec: (note.start + leadBeats) * beatSec,
      durSec: (note.end - note.start) * beatSec,
      gain: chordShare(note.velocity),
    })),
    leadSec: leadBeats * beatSec,
    durationSec: chords * chordSec,
    chords,
  }
}
