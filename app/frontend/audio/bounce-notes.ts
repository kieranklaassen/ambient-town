// The instrument's part of a bounce: the notes it would be sent over the
// passes of the timeline that are rendered, worked out ahead of time. Two things play the instrument
// without a hand on it: the latch, which holds notes, and the generated
// chords, which follow the timeline. Both go through a `NoteRouter` here as
// they do live, so a chord note and a latched note of one pitch share a
// voice, and each note takes the level the page would give it. Pure.

import type { KeyTuning } from '@kieranklaassen/live-mix/dsp'

import { createChordEngine, roundOf } from './chord-player'
import type { ChordParameters } from './chord-engine'
import { CHORD_BEAT_SEC, chordShare } from './chords'
import { EQUAL_TUNING, NoteRouter, type LatchedNote } from './play-tools'

/**
 * The generated chords, round by round of the four from the piece's start
 * (round 0 is the first time through): chords that drift are another set
 * each round.
 */
export type ChordPlan = (round: number) => ChordParameters

/** What plays the instrument by itself when the timeline runs. */
export interface BounceNotes {
  /** The notes the latch holds: they sound from the start to the end of the render. */
  held: readonly LatchedNote[]
  /**
   * The generated chords while they play: one set of parameters for every
   * round, or a plan that gives each round its own. Null when they do not play.
   */
  chords: ChordParameters | ChordPlan | null
  /**
   * The piece's tuning on its root, as the keys play in it: under By ear each
   * chord note is tuned against the chord it starts in. Left out, Equal.
   */
  tuning?: KeyTuning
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
 * The note-ons and note-offs of the first `lengthSec` of the piece, in order.
 * Everything still sounding is let go at the end, so it releases into the
 * tail. `keyGain` is the level the instrument wants for a key without
 * velocity.
 *
 * With `leadSec`, the render is of a loop: the last `leadSec` of the piece
 * come first, as they would be heard before the piece comes round again, and
 * the piece starts `leadSec` in. The latched notes are held through the join;
 * the chords do there what they do whenever the timeline jumps: what sounds
 * is let go, and the first chord starts.
 */
export function planNotes(
  notes: BounceNotes,
  lengthSec: number,
  keyGain: number,
  leadSec = 0,
): NoteEvent[] {
  const events: NoteEvent[] = []
  let clock = 0
  const router = new NoteRouter({
    noteOn: (noteId, frequency, gain, share) =>
      events.push({ timeSec: clock, on: true, noteId, frequency, gain: gain ?? keyGain * share }),
    noteOff: (noteId) => events.push({ timeSec: clock, on: false, noteId, frequency: 0, gain: 0 }),
  })
  const tuning = notes.tuning ?? EQUAL_TUNING
  // The chord the generated chords play while a note starts, for By ear; none for the latched notes.
  let chordRoot: number | null = null
  router.tuning = () => ({ ...tuning, chordRoot: chordRoot ?? undefined })
  router.latch = true
  for (const { note, gain } of notes.held) router.press('latch', note, gain)

  const lead = Math.min(Math.max(0, leadSec), lengthSec)
  const endSec = lead + lengthSec
  if (notes.chords) {
    const engine = createChordEngine()
    // Where the piece's time zero is on the render's clock.
    let pieceAt = 0
    const emit = (beat: number, note: number, velocity: number, on: boolean, again = false): void => {
      clock = Math.max(0, pieceAt + beat * CHORD_BEAT_SEC)
      chordRoot = engine.chordRoot
      if (on) router.start(note, chordShare(velocity), note, 'app', again)
      else router.stop(note)
    }
    const chords = notes.chords
    const plan: ChordPlan = typeof chords === 'function' ? chords : () => chords
    const beats = lengthSec / CHORD_BEAT_SEC
    const loop = engine.loopBeats(plan(0))
    // Round by round, as the player does: each has the chords the drift gives it.
    const play = (start: number): void => {
      for (let from = start; from < beats; ) {
        const round = roundOf(from, loop)
        const to = Math.min(beats, (round + 1) * loop)
        engine.process(plan(round), from, to, emit)
        from = to
      }
    }
    if (lead > 0) {
      pieceAt = lead - lengthSec
      play((lengthSec - lead) / CHORD_BEAT_SEC)
      pieceAt = lead
    }
    play(0)
    engine.stop(emit, beats)
  }

  clock = endSec
  router.releaseLatched()
  return events
}
