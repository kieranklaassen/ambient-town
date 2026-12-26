// The instrument's part of a bounce: the notes it would be sent over the
// passes of the timeline that are rendered, worked out ahead of time. Two things play the instrument
// without a hand on it: the latch, which holds notes, and the generated
// chords, which follow the timeline. Both go through a `NoteRouter` here as
// they do live, so a chord note and a latched note of one pitch share a
// voice, and each note takes the level the page would give it. Pure.

import { FINGER_AXES, type MakerKey, type PatchMaker } from '@kieranklaassen/live-mix'
import type { KeyTuning } from '@kieranklaassen/live-mix/dsp'

import { createChordEngine, roundOf } from './chord-player'
import type { ChordParameters } from './chord-engine'
import { CHORD_BEAT_SEC, chordShare } from './chords'
import type { Hand } from './finger-voices'
import { madeKeyNotes, makerLevelScale, type PlayedKeyNote } from './note-maker'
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
  /** How a finger lay on a note the latch holds: it is held so. */
  hand?: Hand
  /** The voice of the note maker that plays it, where that has an instrument of its own. */
  part?: string
}

/** The note maker in front of the instrument, as the render's own engine plays it. */
export interface PlannedMaker {
  maker: PatchMaker
  /** The piece's key. */
  key: MakerKey
  /** The voices that play an instrument of their own. */
  parts: readonly string[]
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
 *
 * With `made`, the notes go through the piece's note maker, over the whole
 * render at once: one that walks on by itself is where it has got to when
 * the piece starts, behind a lead-in as after one.
 */
export function planNotes(
  notes: BounceNotes,
  lengthSec: number,
  keyGain: number,
  leadSec = 0,
  made: PlannedMaker | null = null,
): NoteEvent[] {
  const events: NoteEvent[] = []
  /** What each key that sounds was tuned against, for the notes a maker writes. */
  const tunings = new Map<NoteEvent, KeyTuning>()
  let clock = 0
  const router = new NoteRouter({
    noteOn: (noteId, frequency, gain, share) => {
      const event: NoteEvent = { timeSec: clock, on: true, noteId, frequency, gain: gain ?? keyGain * share }
      events.push(event)
      if (made) tunings.set(event, router.tuning())
    },
    noteFinger: (noteId, axis, value) => {
      const struck = events.find((event) => event.on && event.noteId === noteId)
      if (struck) struck.hand = { ...struck.hand, [axis]: value }
    },
    noteOff: (noteId) => events.push({ timeSec: clock, on: false, noteId, frequency: 0, gain: 0 }),
  })
  const tuning = notes.tuning ?? EQUAL_TUNING
  // The chord the generated chords play while a note starts, for By ear; none for the latched notes.
  let chordRoot: number | null = null
  router.tuning = () => ({ ...tuning, chordRoot: chordRoot ?? undefined })
  router.latch = true
  for (const { note, gain, hand } of notes.held) {
    router.press('latch', note, gain)
    for (const axis of FINGER_AXES) if (hand?.[axis] !== undefined) router.finger(note, axis, hand[axis])
  }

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
  return made ? madeEvents(events, tunings, made, makerLevelScale(keyGain), endSec) : events
}

/** The same notes as the maker writes them. */
function madeEvents(
  events: readonly NoteEvent[],
  tunings: ReadonlyMap<NoteEvent, KeyTuning>,
  { maker, key, parts }: PlannedMaker,
  scale: number,
  endSec: number,
): NoteEvent[] {
  const notes: PlayedKeyNote[] = []
  const open = new Map<number, PlayedKeyNote>()
  for (const event of events) {
    const { timeSec, noteId } = event
    if (event.on) {
      const note: PlayedKeyNote = {
        atSec: timeSec,
        durSec: endSec - timeSec,
        noteId,
        frequency: event.frequency,
        gain: event.gain,
        tuning: tunings.get(event) ?? EQUAL_TUNING,
      }
      open.set(noteId, note)
      notes.push(note)
      continue
    }
    const note = open.get(noteId)
    if (!note) continue
    open.delete(noteId)
    note.durSec = timeSec - note.atSec
  }
  return madeKeyNotes(notes, maker, key, parts, scale, endSec)
    .flatMap(({ atSec, durSec, part, ...note }): NoteEvent[] => {
      const own = part === undefined ? {} : { part }
      return [
        { timeSec: atSec, on: true, ...note, ...own },
        { timeSec: Math.min(endSec, atSec + durSec), on: false, noteId: note.noteId, frequency: 0, gain: 0, ...own },
      ]
    })
    .sort((a, b) => a.timeSec - b.timeSec || Number(a.on) - Number(b.on))
}
