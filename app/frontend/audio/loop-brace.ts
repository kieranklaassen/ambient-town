// The loop brace: the stretch of the piece the loop comes round on.
//
// A piece loops whole until it is told otherwise, and the brace along the top
// of the ruler then runs from its start to its end. Loop Selection (Mod+L, as
// in Ableton Live) puts the brace around what is selected, and from then on
// the loop is that stretch of the timeline. Nothing of the piece changes for
// it: what lies outside the brace stays where it is, is not heard while the
// loop is on, and is heard again once the brace is the whole piece or the
// loop is switched off, when the timeline plays through from end to end.
//
// The brace is kept in the arrangement's document (`meta.brace`), in beats, so
// it is saved and undone with the piece, goes to every station with it, and
// stays on its beats when the tempo moves. A piece with no entry loops whole,
// which is every piece saved before there was a brace to move; a build from
// before reads such a piece as it always did and plays the whole of it.
//
// The engine's transport has one loop, and it starts at 0. So while a brace
// is on, the engine is not handed the piece but the piece as the brace has
// it: the strokes cut at the brace's two ends and laid from 0, with a loop as
// long as the brace (`pages/live/played-piece.ts`). What the engine counts in
// seconds is then seconds of that loop, and the timeline's own are the brace's
// start further on. This module holds the loop that plays, as `audio/tempo.ts`
// holds the tempo and the length, and is the way across between the two
// (`pieceSecOf`, `loopSecOf`): whatever takes a time off the transport and
// puts it on the field, or the other way round, goes through here.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import type { JsonObject, JsonValue, Score } from '@kieranklaassen/live-mix'

import { barBeatsIn, barsOf, tempoOf } from './arrangement-score'
import { LOOP_LENGTH_SEC, beatSecAt, loopLengthAt, roundBeat } from './tempo'

/** The entry that holds the loop brace: `{ from, to }`, in beats from the start of the piece. Missing, the loop is the whole piece. */
export const BRACE_META = 'brace'

/** A stretch of the timeline the loop comes round on, in seconds at the piece's tempo. */
export interface LoopBrace {
  startSec: number
  endSec: number
}

/** The shortest loop a brace makes: around less than this, it is this long. */
export const BRACE_SHORTEST_SEC = 0.25

/** An end of the brace this close to an end of the piece is on it: beats in seconds leave float dust. */
const PIECE_END_SLACK_SEC = 1e-6

/** How long a brace is. */
export function braceLengthSec(brace: LoopBrace): number {
  return brace.endSec - brace.startSec
}

export function sameBrace(a: LoopBrace | null, b: LoopBrace | null): boolean {
  if (a === null || b === null) return a === b
  return Math.abs(a.startSec - b.startSec) <= PIECE_END_SLACK_SEC && Math.abs(a.endSec - b.endSec) <= PIECE_END_SLACK_SEC
}

/**
 * The brace a stretch of a piece `pieceSec` long comes to: held inside the
 * piece, and no shorter than the shortest loop (it then runs on past where it
 * was asked to end, or back from the piece's end where there is no room).
 * Null when that is the whole piece, which needs no brace, and for a stretch
 * that is none.
 */
export function fitBrace(startSec: number, endSec: number, pieceSec: number): LoopBrace | null {
  if (!Number.isFinite(startSec) || !Number.isFinite(endSec) || !(pieceSec > 0)) return null
  let from = Math.max(0, Math.min(startSec, endSec))
  let to = Math.min(pieceSec, Math.max(startSec, endSec))
  // Wholly past the end of the piece: there is nothing there to come round on.
  if (from >= pieceSec - PIECE_END_SLACK_SEC) return null
  if (to - from < BRACE_SHORTEST_SEC) {
    to = Math.min(pieceSec, from + BRACE_SHORTEST_SEC)
    from = Math.max(0, Math.min(from, to - BRACE_SHORTEST_SEC))
  }
  if (from <= PIECE_END_SLACK_SEC && to >= pieceSec - PIECE_END_SLACK_SEC) return null
  return { startSec: from <= PIECE_END_SLACK_SEC ? 0 : from, endSec: to >= pieceSec - PIECE_END_SLACK_SEC ? pieceSec : to }
}

/** The brace as the document keeps it: its two ends in beats, so a change of tempo leaves it where it is in the music. */
export function braceToJson(brace: LoopBrace, bpm: number): JsonObject {
  const beatSec = beatSecAt(bpm)
  return { from: roundBeat(brace.startSec / beatSec), to: roundBeat(brace.endSec / beatSec) }
}

/**
 * The brace an entry of the document says, in seconds at `bpm`, in a piece
 * `pieceSec` long. Null for no entry, for one that is no brace, and for one
 * that comes to the whole piece: a piece made shorter than its brace reached
 * keeps the entry and reads it as far as the piece now goes.
 */
export function braceFromJson(json: JsonValue | undefined, bpm: number, pieceSec: number): LoopBrace | null {
  if (typeof json !== 'object' || json === null || Array.isArray(json)) return null
  const { from, to } = json
  if (typeof from !== 'number' || typeof to !== 'number' || !(to > from) || from < 0) return null
  const beatSec = beatSecAt(bpm)
  return fitBrace(from * beatSec, to * beatSec, pieceSec)
}

/** The brace of a piece; null where its loop is the whole of it. */
export function braceOf(score: Score): LoopBrace | null {
  const bpm = tempoOf(score)
  return braceFromJson(score.meta?.[BRACE_META], bpm, loopLengthAt(bpm, barsOf(score), barBeatsIn(score)))
}

/**
 * The brace a piece plays on right now: its brace while its loop is on. With
 * the loop off the timeline plays through once, end to end, and the brace
 * waits for the loop to be switched on again.
 */
export function playedBraceOf(score: Score): LoopBrace | null {
  return score.transport.loop.enabled ? braceOf(score) : null
}

/**
 * A text that is the same for as long as the loop a piece plays on is the same
 * stretch of the music: the brace's two ends in beats while the loop is on
 * around a part, and `whole` otherwise. A change of tempo leaves it as it is,
 * where the brace's seconds all change.
 */
export function playedKeyOf(score: Score): string {
  const brace = playedBraceOf(score)
  if (!brace) return 'whole'
  const { from, to } = braceToJson(brace, tempoOf(score))
  return `${from}:${to}`
}

/**
 * A time on the piece's timeline, counted from the start of the loop that
 * plays: itself where that is the whole piece (`brace` null). Under a brace a
 * time outside it has no place in the loop: one before the brace is its
 * start, and one at its end or past it is its start too, as a loop comes
 * round.
 */
export function secInLoop(brace: LoopBrace | null, pieceSec: number): number {
  if (!brace) return pieceSec
  const into = pieceSec - brace.startSec
  return into > 0 && into < braceLengthSec(brace) - PIECE_END_SLACK_SEC ? into : 0
}

// The loop that plays ---------------------------------------------------------------

let played: LoopBrace | null = null

/**
 * Says which stretch of the piece the transport runs over: a brace, or null
 * for the whole piece. The page's arrangement calls this as its document
 * changes, an undo that brings another brace back included (`Arrangement`,
 * `playBrace`); nothing else should. A piece that is only played, as the
 * player plays a published one, never says it and is heard whole.
 */
export function setPlayedLoop(brace: LoopBrace | null): void {
  played = brace
}

/** The brace the transport runs over; null while that is the whole piece. */
export function playedLoop(): LoopBrace | null {
  return played
}

/** Where on the piece's timeline the loop that plays starts: 0 unless a brace is on around a part of it. */
export function loopFromSec(): number {
  return played?.startSec ?? 0
}

/** How long the loop that plays is: the piece, unless a brace is on around a part of it. */
export function loopSpanSec(): number {
  return played ? braceLengthSec(played) : LOOP_LENGTH_SEC
}

/** Where the loop that plays ends on the piece's timeline. */
export function loopToSec(): number {
  return played?.endSec ?? LOOP_LENGTH_SEC
}

/** A time the transport says, as a time on the piece's timeline. */
export function pieceSecOf(loopSec: number): number {
  return played ? played.startSec + loopSec : loopSec
}

/** A time on the piece's timeline, as the transport is told it: where it is in the loop that plays (`secInLoop`). */
export function loopSecOf(pieceSec: number): number {
  return secInLoop(played, pieceSec)
}

/** Whether a time on the piece's timeline is inside the loop that plays: every time is, while that is the whole piece. */
export function inPlayedLoop(pieceSec: number): boolean {
  return !played || (pieceSec >= played.startSec - PIECE_END_SLACK_SEC && pieceSec < played.endSec - PIECE_END_SLACK_SEC)
}
