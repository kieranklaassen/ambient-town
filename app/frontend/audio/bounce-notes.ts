// The instrument's part of a bounce: the notes it would be sent over one pass
// of the timeline, worked out ahead of time. Two things play the instrument
// without a hand on it: the latch, which holds notes, and the generated
// chords, which follow the timeline. Both go through a `NoteRouter` here as
// they do live, so a chord note and a latched note of one pitch share a
// voice, and each note takes the level the page would give it. Pure.

import { createChordEngine } from './chord-player'
import type { ChordParameters } from './chord-engine'
import { CHORD_BEAT_SEC, chordShare } from './chords'
import { NoteRouter, type LatchedNote } from './play-tools'

/** What plays the instrument by itself when the timeline runs. */
export interface BounceNotes {
  /** The notes the latch holds: they sound from the start to the end of the pass. */
  held: readonly LatchedNote[]
  /** The generated chords' parameters while they play; null when they do not. */
  chords: ChordParameters | null
}

export const NO_NOTES: BounceNotes = { held: [], chords: null }

export function hasNotes(notes: BounceNotes): boolean {
  return notes.held.length > 0 || notes.chords !== null
}

/** One message to the instrument, at a time on the render's clock. */
export interface NoteEvent {
  timeSec: number
  on: boolean
  noteId: number
  /** Hz and level of a note-on; unused on a note-off. */
  frequency: number
  gain: number
}

/**
 * The note-ons and note-offs of one pass, in order. Everything still
 * sounding is let go at `lengthSec`, so it releases into the tail.
 * `keyGain` is the level the instrument wants for a key without velocity.
 */
export function planNotes(notes: BounceNotes, lengthSec: number, keyGain: number): NoteEvent[] {
  const events: NoteEvent[] = []
  let clock = 0
  const router = new NoteRouter({
    noteOn: (noteId, frequency, gain, share) =>
      events.push({ timeSec: clock, on: true, noteId, frequency, gain: gain ?? keyGain * share }),
    noteOff: (noteId) => events.push({ timeSec: clock, on: false, noteId, frequency: 0, gain: 0 }),
  })
  router.latch = true
  for (const { note, gain } of notes.held) router.press('latch', note, gain)

  if (notes.chords) {
    const engine = createChordEngine()
    const emit = (beat: number, note: number, velocity: number, on: boolean): void => {
      clock = Math.max(0, beat * CHORD_BEAT_SEC)
      if (on) router.start(note, chordShare(velocity))
      else router.stop(note)
    }
    const beats = lengthSec / CHORD_BEAT_SEC
    engine.process(notes.chords, 0, beats, emit)
    engine.stop(emit, beats)
  }

  clock = lengthSec
  router.releaseLatched()
  return events
}
