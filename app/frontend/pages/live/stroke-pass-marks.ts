// What a stroke shows of its passes: whether it is a recording, a sound that
// plays the same every pass, or one whose passes differ, and for that last
// kind which of its different passes sounds on a counted pass and which comes
// next. The field draws it (pips on the stroke, the wave of the sounding pass,
// the next behind it as a line), the info text says it, and an agent reads
// it, all from here, so the three cannot tell it differently.
//
// It is worked out from what differs and never from a setting. A stroke's
// turns are the ones its clip takes (`strokeTurns`, regions-to-clips.ts),
// which the engine plays by the counted pass of the stroke's lane: its
// chords in turn, or the places of its way's order (`stroke-ways.ts`). Two
// turns are the same pass when their audio plays the same notes, the touch
// left out (`variantNotes`): a chord the library cannot put the sound on is
// the sound's own chord under another id, and counts once. Where the notes
// of an audio are not known yet (its pack has not arrived), turns are the
// same when they are the same audio. A pass of a way is audio of its own,
// and a way's passes differ in their notes by the way's own rule: each is a
// pass, however many places of the order name it.
//
// A stroke that stays on a pass (`stroke-passes.ts`) takes no turns: its clip
// has the one audio of that pass, so it shows one pass, as it plays. A pass a
// stroke left to chance sits out is no pass of its own: the stroke shows the
// pass it would play, and is drawn faint as it is.
//
// A recording has nothing to play another way: a file, a take, a sound made
// in the app. A factory sound, or a variant of one, is played from notes; its
// id says so before its pack is here. A sound generated in the app has notes
// a way reads: a stroke of it shows its passes while it is played a way, and
// is a recording to the field without one.
//
// Nothing here is kept in a piece. Pure but for the notes it remembers.

import { nextOtherTurn, turnOnPass, turnsRound, type ClipTurns } from '@kieranklaassen/live-mix'
import { waysFor } from '@kieranklaassen/live-mix/dsp'

import { sampleIdOf } from '@/audio/arrangement-score'
import { factorySample, isFactoryOrVariantSampleId, variantNotes } from '@/audio/factory-sounds'

import { strokeTurns } from './regions-to-clips'
import { chordChoices, strokeAudioId, type Sounding } from './stroke-chords'
import { wayAudioIds } from './stroke-ways'


/** Whether a sound is played from notes, so that a stroke of it could be played another way: a factory sound or a variant of one. */
export function playedFromNotes(sampleId: number): boolean {
  return isFactoryOrVariantSampleId(sampleId)
}

// The notes of an audio, by its source id, once they are known. They never
// change after that; an answer of "not known" is never kept, so a pack that
// arrives later is read then.
const notesKnown = new Map<string, string>()

/**
 * What tells one pass from another: the notes a source's audio plays, or the
 * source itself where its notes are not known. Two sources with the same key
 * sound the same but for their touch.
 */
export function passKey(sourceId: string): string {
  const known = notesKnown.get(sourceId)
  if (known !== undefined) return known
  const sampleId = sampleIdOf(sourceId)
  const notes = sampleId === null ? null : variantNotes(sampleId)
  if (notes === null) return `audio ${sourceId}`
  const key = `notes ${notes}`
  notesKnown.set(sourceId, key)
  return key
}

/** The round of a stroke that is played from notes: its different passes. */
export interface StrokeRound {
  /** How many different passes it has: 1 for a stroke that plays the same every pass. */
  count: number
  /** The turns its clip takes, or null for a stroke that takes none. */
  turns: ClipTurns | null
  /** For each turn, which of the different passes it is, from 0 in the order they first come. */
  each: readonly number[]
}

/**
 * A stroke's round, or null for a stroke of a recording. A stroke played a
 * way has one whatever its sound: its way plays it from notes. Made again
 * when the stroke changes or the packs' sounds arrive, never as the piece
 * plays.
 */
export function strokeRound(stroke: Sounding): StrokeRound | null {
  if (!playedFromNotes(stroke.sampleId) && wayAudioIds(stroke) === null) return null
  const turns = strokeTurns(stroke) ?? null
  if (!turns) return { count: 1, turns: null, each: [0] }
  const { each, count } = turnsRound(turns, passKey)
  return { count, turns, each }
}

/** What a stroke that is played from notes shows on a counted pass of its lane. */
export interface StrokePass {
  /** How many different passes it has. */
  count: number
  /** Which of them sounds, from 0. */
  on: number
  /** Which comes next, from 0, or null where every pass is the same. */
  next: number | null
  /** The audio that sounds, as a sample id. */
  audio: number
  /** The audio of the next different pass, or null where there is none. */
  nextAudio: number | null
}

/**
 * What a stroke shows on counted pass `pass` of its lane (0 is the first),
 * read off the round kept for it.
 * The turn is the one the engine plays on that pass (`turnOnPass`). The
 * stroke's tag and the agent's `chords.onThisPass` name the chord of the same
 * turn through `chordTurnOnPass` (stroke-chords.ts). What each of a stroke's
 * coming passes plays, sitting out among them, is `passCells`
 * (stroke-passes.ts): the cells of its menu, not the pips.
 */
export function roundOnPass(stroke: Sounding, round: StrokeRound, pass: number): StrokePass {
  const { turns } = round
  if (!turns) return { count: round.count, on: 0, next: null, audio: strokeAudioId(stroke), nextAudio: null }
  const turn = turnOnPass(turns, pass)
  const after = nextOtherTurn(turns, pass, passKey)
  const audioOf = (index: number): number => sampleIdOf(turns.sourceIds[index]) ?? strokeAudioId(stroke)
  return {
    count: round.count,
    on: round.each[turn],
    next: after === null ? null : round.each[after],
    audio: audioOf(turn),
    nextAudio: after === null ? null : audioOf(after),
  }
}

/** The same in one call, for a reader that keeps no round: null for a stroke of a recording. */
export function marksOnPass(stroke: Sounding, pass: number): StrokePass | null {
  const round = strokeRound(stroke)
  return round ? roundOnPass(stroke, round, pass) : null
}

// Whether a sound can move, and whether it takes chords, by its id, once its sound is known.
const moves = new Map<number, boolean>()
const takesChords = new Map<number, boolean>()

/**
 * Whether a stroke of this sound can be played a way (`stroke-ways.ts`):
 * whether one way of the library's table or more has two different passes
 * on the sound as it is written. It is the pip on a sound's row, so a sound
 * with the pip has a way to pick in Randomize once a stroke of it is laid.
 * A held note has one too, on the notes it is lent. Not a sound no way has
 * anything to play on (a kit's keys that leave nothing to rest, a sound
 * made of another's audio), nor anything that is not a factory sound: a
 * file, a take, a sound made in the app, whose ways are asked of a stroke.
 * A sound that is still arriving cannot yet, and is asked again. Read from
 * the sound as written: a stroke that varies it is asked for itself.
 */
export function soundCanMove(sampleId: number): boolean {
  const known = moves.get(sampleId)
  if (known !== undefined) return known
  const sample = factorySample(sampleId)
  if (!sample) return false
  const can = waysFor(sample.sound).length > 0
  moves.set(sampleId, can)
  return can
}

/**
 * Whether a stroke of this sound can take chords in turn: whether it has two
 * or more chords to stand on. Not a kit, whose keys are drums, nor a sound
 * made of another's audio, nor anything that is not a factory sound. A
 * sound that is still arriving cannot yet, and is asked again.
 */
export function soundTakesChords(sampleId: number): boolean {
  const known = takesChords.get(sampleId)
  if (known !== undefined) return known
  if (!factorySample(sampleId)) return false
  const can = chordChoices(sampleId).length >= 2
  takesChords.set(sampleId, can)
  return can
}
