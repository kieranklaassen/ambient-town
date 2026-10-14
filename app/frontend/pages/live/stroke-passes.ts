// What a stroke plays on each pass, and the pass it stays on.
//
// A stroke can move from pass to pass: it takes chords in turn
// (`stroke-chords.ts`), it is played a way that has it play different
// passes in an order (`stroke-ways.ts`), and it is left to chance
// (`audio/passes.ts`). All are read from the counted pass of the stroke's
// lane and the piece's seed, so what pass 9 plays is known before it sounds.
// This says it: for one
// pass (`strokeOnPass`), and for the passes the stroke is coming to as the
// cells its menu shows (`passCells`), where passes in a row that play the
// same are one cell and a stroke that never moves has a single cell that is
// every pass.
//
// Stay keeps a stroke on one of those passes: `stay` is that counted pass,
// and the stroke then plays what the pass plays on every pass, and sounds
// on every pass. It is one number in the stroke's paint (`arrangement.ts`).
// The clip the engine plays is written out for it, with the one audio and
// no chance, so the engine, an export and the player need no word of it.
// Only a pass the stroke sounds on can be kept, and only a stroke that
// moves has a pass to keep: a stroke that stops moving (its chords and its
// way taken off, its chance set to every pass) no longer stays (`stayOf`).
//
// Pure: `index.tsx` and the agent's tools render the audio and write the
// strokes.

import { strokeSounds } from '@/audio/passes'

import {
  type ChordsRefused,
  chordNameOf,
  chordSoundsRefusal,
  chordStepOnPass,
  chordStepWords,
  sameChords,
  strokeAudioOnPass,
  takesTurns,
} from './stroke-chords'
import { sameWay, wayMoves, wayPassOnPass, wayPassWord, wayTurns } from './stroke-ways'
import type { SampleRegion } from './timeline-model'

/** How many cells the passes of a stroke are shown as at the most. */
export const MAX_PASS_CELLS = 8
/** How many passes ahead the cells look at the most. */
export const PASSES_AHEAD = 64

type Passing = Pick<SampleRegion, 'id' | 'sampleId' | 'variant' | 'chords' | 'chance' | 'stay' | 'way'> & { url?: string }

/** A pass to stay on, from whatever was given: a whole number from 0, or none. */
export function cleanStay(given: unknown): number | undefined {
  return typeof given === 'number' && Number.isSafeInteger(given) && given >= 0 ? given : undefined
}

/** Whether a stroke plays differently from pass to pass: it takes chords in turn, its way has it play different passes, or it is left to chance. */
export function strokeMoves(stroke: Pick<SampleRegion, 'chance' | 'chords' | 'way'>): boolean {
  return stroke.chance < 1 || takesTurns(stroke) || wayMoves(stroke)
}

/** The pass a stroke stays on: what it says, where it has anything that moves. */
export function stayOf(stroke: Pick<SampleRegion, 'chance' | 'chords' | 'stay' | 'way'>): number | undefined {
  return stroke.stay !== undefined && strokeMoves(stroke) ? cleanStay(stroke.stay) : undefined
}

/**
 * The list a stroke takes in turn: how many turns it has, and how many
 * passes of the lane each lasts. Its chords, or the places of its way's
 * order. Null for a stroke that has no list.
 */
function turnsOf(stroke: Pick<SampleRegion, 'chords' | 'way'>): { turns: number; every: number } | null {
  if (stroke.chords && takesTurns(stroke)) return { turns: stroke.chords.steps.length, every: stroke.chords.every }
  const places = wayTurns(stroke)
  return places && stroke.way ? { turns: places.length, every: stroke.way.holds } : null
}

/** The stroke as it moves: without the pass it stays on. */
export function moving<Stroke extends { stay?: number }>(stroke: Stroke): Stroke {
  if (stroke.stay === undefined) return stroke
  const { stay: _kept, ...free } = stroke
  return free as Stroke
}

/**
 * A pass as a stroke keeps it: inside one round of its chords, or of the
 * list its way is played in, so two passes on the same turn of the same
 * round are one number, whatever pass the piece was on when it was kept. 0
 * for a stroke with no list to take in turn, which plays the same audio
 * whenever it sounds.
 */
export function stayPass(stroke: Pick<SampleRegion, 'chords' | 'way'>, pass: number): number {
  const list = turnsOf(stroke)
  return list ? Math.max(0, Math.floor(pass)) % (list.turns * list.every) : 0
}

/** The stroke kept on a counted pass of its lane, or with `undefined` let move again. */
export function withStay<Stroke extends Pick<SampleRegion, 'chords' | 'stay' | 'way'>>(stroke: Stroke, pass: number | undefined): Stroke {
  const free = moving(stroke)
  return pass === undefined ? free : { ...free, stay: stayPass(stroke, pass) }
}

/** What a stroke plays on a pass. */
export interface PassPlays {
  /** The audio, as a sample id: its sound, its variant, that on the chord of the pass, or the pass of its way. */
  audio: number
  /** Whether it sounds: false on a pass a stroke left to chance sits out. */
  sounds: boolean
  /** The chord, as steps along the key from its sound's own; null for a stroke that has no chords of its own. */
  step: number | null
  /** Which of its way's different passes, from 0 as its pips stand (the order its list first comes to them): only on a stroke that is played a way. */
  which?: number
}

/** The pass of its way a stroke is on at a counted pass of its lane, as the word a `PassPlays` carries it in, or nothing. */
function whichOn(stroke: Pick<SampleRegion, 'chords' | 'way'>, pass: number): { which?: number } {
  const which = wayPassOnPass(stroke, pass)
  return which === null ? {} : { which }
}

/**
 * What a stroke plays on a counted pass of its lane as it moves: the pass
 * it stays on is not read, so this is also what Stay would keep.
 */
export function strokeOnPass(stroke: Passing, pass: number, seed: number): PassPlays {
  const free = moving(stroke)
  return {
    audio: strokeAudioOnPass(free, pass),
    sounds: free.chance >= 1 || strokeSounds(free, pass, seed),
    step: free.chords ? chordStepOnPass(free, pass) : null,
    ...whichOn(free, pass),
  }
}

/** What a stroke that stays plays, on every pass, and then it always sounds: null for a stroke that does not stay. */
export function keptPlays(stroke: Omit<Passing, 'id'>): PassPlays | null {
  const kept = stayOf(stroke)
  if (kept === undefined) return null
  const free = moving(stroke)
  return { audio: strokeAudioOnPass(free, kept), sounds: true, step: free.chords ? chordStepOnPass(free, kept) : null, ...whichOn(free, kept) }
}

/** Whether a stroke sounds now, on a counted pass of its lane: always while it stays, else as the seed has it. */
export function strokeSoundsNow(stroke: Pick<SampleRegion, 'id' | 'chance' | 'chords' | 'stay' | 'way'>, pass: number, seed: number): boolean {
  return stroke.chance >= 1 || stayOf(stroke) !== undefined || strokeSounds(stroke, pass, seed)
}

/** Passes in a row on which a stroke plays the same. */
export interface PassCell extends PassPlays {
  /** The first of them, as the library counts passes: 0 is the first since Stop. */
  pass: number
  /** How many there are. */
  count: number
  /** The stroke plays this on every pass: nothing about it moves. */
  every: boolean
  /** It is what the stroke stays on. */
  kept: boolean
}

const same = (a: PassPlays, b: PassPlays): boolean => a.sounds === b.sounds && (!a.sounds || a.audio === b.audio)

/**
 * The passes a stroke is coming to, from counted pass `from` of its lane, as
 * cells in the order they sound: passes in a row that play the same are one
 * cell, `MAX_PASS_CELLS` of them at the most. A stroke that only takes
 * chords in turn shows each turn once, the one it is in from where it is,
 * and so does one played a way, whose list is the places of its order; one
 * left to chance is looked at `PASSES_AHEAD` passes on at the most. A
 * stroke that plays the same on every pass has one cell that says so.
 *
 * The cells are the stroke's as it moves, also while it stays: the ones
 * that play what it stays on are marked, so another can be kept instead.
 */
export function passCells(stroke: Passing, from: number, seed: number): PassCell[] {
  const start = Math.max(0, Math.floor(from))
  const free = moving(stroke)
  if (!strokeMoves(free)) return [{ ...strokeOnPass(free, start, seed), pass: start, count: 1, every: true, kept: false }]
  const kept = keptPlays(stroke)
  const list = turnsOf(free)
  // With no chance the stroke has come round once every turn has been shown: the turn it is in, then the others.
  const end = free.chance >= 1 && list ? (Math.floor(start / list.every) + list.turns) * list.every : start + PASSES_AHEAD
  const cells: PassCell[] = []
  for (let pass = start; pass < Math.min(end, start + PASSES_AHEAD); pass += 1) {
    const plays = strokeOnPass(free, pass, seed)
    const last = cells[cells.length - 1]
    if (last && same(last, plays)) {
      last.count += 1
      continue
    }
    if (cells.length === MAX_PASS_CELLS) break
    cells.push({ ...plays, pass, count: 1, every: false, kept: kept !== null && plays.sounds && plays.audio === kept.audio })
  }
  return cells
}

/** The passes of a cell as the screen numbers them, from 1: "3", "5–8". */
export function cellPasses(cell: Pick<PassCell, 'pass' | 'count'>): string {
  return cell.count === 1 ? String(cell.pass + 1) : `${cell.pass + 1}–${cell.pass + cell.count}`
}

/**
 * What a cell plays, in a word or two: the chord's name in the key the
 * piece plays it in ("Am"), which of its different passes for a stroke
 * played a way ("third"), "plays" for a stroke with neither, "sits out" for
 * passes a stroke left to chance sits out.
 */
export function cellPlays(cell: PassPlays, sampleId: number, shift: number): string {
  if (!cell.sounds) return 'sits out'
  if (cell.which !== undefined) return wayPassWord(cell.which)
  if (cell.step === null) return 'plays'
  return chordNameOf(sampleId, cell.step, shift) ?? chordStepWords(cell.step)
}

/** The passes of a cell in words, as the head of its Info text: "Every pass", "Pass 3", "Passes 5 to 8". */
export function cellTitle(cell: Pick<PassCell, 'pass' | 'count' | 'every'>): string {
  if (cell.every) return 'Every pass'
  return cell.count === 1 ? `Pass ${cell.pass + 1}` : `Passes ${cell.pass + 1} to ${cell.pass + cell.count}`
}

/** A cell as its label says it: its passes and what it plays, or "every pass". */
export function cellLabel(cell: PassCell, sampleId: number, shift: number): string {
  return cell.every ? 'every pass' : `${cellPasses(cell)} ${cellPlays(cell, sampleId, shift)}`
}

/**
 * A cell in a sentence, for the Info view and for an agent: which passes,
 * and what the stroke plays on them, the chord also as steps from its
 * sound's own ("a third up").
 */
export function cellLine(cell: PassCell, sampleId: number, shift: number): string {
  const title = cellTitle(cell)
  const on = `On ${title[0].toLowerCase()}${title.slice(1)}`
  if (!cell.sounds) return `${on} the stroke sits out: it is left to chance, and the seed leaves it silent there.`
  if (cell.which !== undefined) return `${on} the stroke plays the ${wayPassWord(cell.which)} of the different passes its way gives it.`
  if (cell.step === null) return `${on} the stroke plays${cell.every ? ' the same' : ''}.`
  const name = chordNameOf(sampleId, cell.step, shift)
  const steps = cell.step === 0 ? 'the chord its sound is written on' : `${chordStepWords(cell.step)} from the chord its sound is written on`
  return `${on} the stroke plays ${name ? `${name}, ${steps}` : steps}.`
}

/** Why a stroke cannot be kept on a counted pass of its lane, in a line, or null where it can. */
export function stayRefusal(stroke: Passing & Pick<SampleRegion, 'name'>, pass: number, seed: number): string | null {
  if (!strokeMoves(stroke)) return `"${stroke.name}" plays the same on every pass: it has no pass to stay on.`
  if (!strokeOnPass(stroke, pass, seed).sounds) return `"${stroke.name}" sits pass ${Math.max(0, Math.floor(pass)) + 1} out: Stay keeps a pass it sounds on.`
  return null
}

/** What a staying stroke plays, in a line that passes: "stays on Am", or that it now sounds on every pass. */
export function stayLine(stroke: Omit<Passing, 'id'>, shift: number): string {
  const plays = keptPlays(stroke)
  if (!plays) return 'moves again from pass to pass'
  if (plays.which !== undefined) return `stays on the ${wayPassWord(plays.which)} of its different passes, on every pass`
  return plays.step === null ? 'stays: it sounds on every pass' : `stays on ${cellPlays(plays, stroke.sampleId, shift)}, on every pass`
}

/**
 * What a staying stroke stays on, in a word or two for a tag and a
 * heading: the chord's name, which of its way's different passes ("the
 * third"), or null for a stroke left to chance alone, which only stays.
 */
export function keptOn(plays: PassPlays, sampleId: number, shift: number): string | null {
  if (plays.which !== undefined) return `the ${wayPassWord(plays.which)}`
  return plays.step === null ? null : cellPlays(plays, sampleId, shift)
}

/** A stroke that was not kept on the pass asked for it, or not let move, and why. */
export type StayRefused = ChordsRefused

/**
 * Whether a stroke still names the audio it named when something was asked
 * of it that takes a render (a way, a pass to stay on): the audio is made
 * between the asking and the taking, and a stroke given another sound,
 * variant, chords, way or pass to stay on meanwhile is left as it then is.
 */
export function soundsAsWhenAsked(
  stroke: Pick<SampleRegion, 'sampleId' | 'variant' | 'chords' | 'stay' | 'way'>,
  was: Pick<SampleRegion, 'sampleId' | 'variant' | 'chords' | 'stay' | 'way'>,
): boolean {
  return (
    stroke.sampleId === was.sampleId &&
    stroke.variant === was.variant &&
    sameChords(stroke.chords, was.chords) &&
    sameWay(stroke.way, was.way) &&
    stroke.stay === was.stay
  )
}

/**
 * Whether a stroke still plays what it played when Stay was asked for it:
 * the same audio (`soundsAsWhenAsked`), on the same chance.
 */
export function playsAsWhenAsked(
  stroke: Pick<SampleRegion, 'sampleId' | 'variant' | 'chords' | 'chance' | 'stay' | 'way'>,
  was: Pick<SampleRegion, 'sampleId' | 'variant' | 'chords' | 'chance' | 'stay' | 'way'>,
): boolean {
  return soundsAsWhenAsked(stroke, was) && stroke.chance === was.chance
}

/**
 * Stay for strokes of the piece, each on a counted pass of its own lane, or
 * with null let move again: which strokes take it, as they then are, and
 * which do not and why. A stroke is not kept on a pass it sits out, and one
 * that plays the same on every pass has none to be kept on. A stroke that
 * stays holds the audio of one chord and one that moves holds each of its
 * chords', so letting one move is asked of the piece's limit of chords of
 * sounds (`MAX_CHORD_SOUNDS`), as giving it chords is. The passes of a way
 * are counted from the stroke's word whether it stays or moves
 * (`wayPassesInUse`), so Stay asks nothing of that limit. `strokes` are the
 * piece's.
 */
export function strokesGivenStay(
  strokes: readonly SampleRegion[],
  asked: readonly { id: string; pass: number | null }[],
  seed: number,
): { given: SampleRegion[]; refused: StayRefused[] } {
  let now = [...strokes]
  const given: SampleRegion[] = []
  const refused: StayRefused[] = []
  for (const { id, pass } of asked) {
    const stroke = now.find((each) => each.id === id)
    if (!stroke) continue
    const refuse = (why: string) => refused.push({ strokeId: id, name: stroke.name, why })
    const stays = stayOf(stroke)
    if (pass === null) {
      if (stays === undefined) {
        refuse(`"${stroke.name}" does not stay on a pass: it moves as it is.`)
        continue
      }
    } else {
      const why = stayRefusal(stroke, pass, seed)
      if (why) {
        refuse(why)
        continue
      }
      // Kept already on the audio that pass plays: a stroke left to chance alone has only the one.
      if (stays !== undefined && strokeOnPass(stroke, stays, seed).audio === strokeOnPass(stroke, pass, seed).audio) {
        refuse(`"${stroke.name}" stays on what that pass plays already.`)
        continue
      }
    }
    const next = withStay(stroke, pass ?? undefined)
    const after = now.map((each) => (each.id === id ? next : each))
    const full = chordSoundsRefusal(now, after)
    if (full) {
      refuse(full)
      continue
    }
    now = after
    given.push(next)
  }
  return { given, refused }
}
