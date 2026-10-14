// The piece as the engine plays it under a loop brace.
//
// The engine's transport has one loop, and it starts at 0. A piece whose loop
// is the whole of it is played as it stands: the engine follows the
// arrangement's document. A piece with a brace around a part of it
// (`audio/loop-brace.ts`) is played from a copy made here: every stroke cut at
// the brace's two ends, as Split cuts a stroke and as a shorter piece cuts one
// off, what is left laid from 0, and a loop as long as the brace. It is the
// piece the brace would leave if everything outside it were taken off, so it
// sounds as a piece that long always did, and nothing in the engine has to
// know of a loop that starts somewhere else.
//
// The copy is derived, never kept: it is made again from the document each
// time that changes, is in no undo step and in no saved file, and the piece's
// own document holds every stroke whole all the while. What is exported,
// published or saved is the piece, not this.
//
// A stroke keeps its id through the cut, so a stroke that sounds goes on
// sounding when another is edited: the engine knows its clips by their ids.
// A cut leaves one piece after it: a stroke that repeats its sound goes on
// from the cut, partway into its repeat (`phaseSec`). Were a cut ever to
// leave more, the later ones take ids made from the stroke's (`pieceId`),
// the same every time.

import { ScoreDocument, apply as applyOperation, type Operation, type Score } from '@kieranklaassen/live-mix'

import { brushTracksOf } from '@/audio/arrangement-score'
import { braceLengthSec, playedBraceOf, type LoopBrace } from '@/audio/loop-brace'

import { arrangementOps, settledStrokes, type Arrangement } from './arrangement'
import { TOUCH_SLACK_SEC, clipEndSec, cropStrokes, eraseSpan, splitClip } from './timeline-clips'
import type { SampleRegion } from './timeline-model'

/** The id of the piece of a stroke a cut at the brace's start leaves after its first: the same for the same stroke every time. */
export function pieceId(strokeId: string, index: number): string {
  return index === 0 ? strokeId : `${strokeId}~${index}`
}

/**
 * What of a stroke lies at `atSec` and after it, each piece playing the part
 * of the sound it had (`splitClip`). Where the stroke cannot be split there
 * (its sound is not decoded, or the place is a hair from one of its ends) it
 * is what an erase up to there leaves, which is nothing of a stroke that ends
 * within the shortest stroke's length of it.
 */
function fromSecOn(stroke: SampleRegion, atSec: number): SampleRegion[] {
  if (stroke.startSec >= atSec - TOUCH_SLACK_SEC) return [stroke]
  const pieces = splitClip(stroke, atSec)
  const after = pieces.length > 1 ? pieces.slice(1) : eraseSpan(stroke, stroke.startSec, atSec)
  // An erase that only touched the stroke gives it back whole, start and all: it has nothing after the place.
  return after.filter((piece) => piece.startSec >= atSec - TOUCH_SLACK_SEC).map((piece, index) => ({ ...piece, id: pieceId(stroke.id, index) }))
}

/**
 * The strokes as a brace has them: only what lies inside it, cut at its two
 * ends, in seconds from the brace's start. A stroke wholly inside it is the
 * stroke itself, moved; one wholly outside it is left out.
 */
export function strokesUnderBrace(strokes: readonly SampleRegion[], brace: LoopBrace): SampleRegion[] {
  const inside: SampleRegion[] = []
  for (const stroke of strokes) {
    if (clipEndSec(stroke) <= brace.startSec + TOUCH_SLACK_SEC || stroke.startSec >= brace.endSec - TOUCH_SLACK_SEC) continue
    inside.push(...fromSecOn(stroke, brace.startSec))
  }
  return cropStrokes(inside, brace.endSec).map((stroke) => ({ ...stroke, startSec: Math.max(0, stroke.startSec - brace.startSec) }))
}

/** What makes `score` the piece its brace leaves: the strokes inside it from 0, the loop as long as the brace, and every lane on that loop. */
function bracedOps(score: Score, brace: LoopBrace): Operation[] {
  const ops = arrangementOps(score, strokesUnderBrace(settledStrokes(score), brace))
  ops.push({ type: 'transport.loop', lengthSec: braceLengthSec(brace) })
  // A lane of its own length (a realign) is a length of the whole piece: under a brace every sound comes round with the loop.
  for (const { track } of brushTracksOf(score)) {
    if ((track.loopLengthSec ?? null) !== null) ops.push({ type: 'track.loop', id: track.id, lengthSec: null })
  }
  return ops
}

const made = new WeakMap<Score, Score>()

/**
 * The score the engine plays for a piece: the piece itself, the same object,
 * while its loop is the whole of it or is switched off, and the piece its
 * brace leaves while the loop is on around a part. The same score in gives
 * the same score out, so asking twice costs nothing.
 */
export function playedScore(score: Score): Score {
  const brace = playedBraceOf(score)
  if (!brace) return score
  const before = made.get(score)
  if (before) return before
  let played = score
  try {
    played = applyOperation(score, { type: 'batch', ops: bracedOps(score, brace), label: 'Loop brace' })
  } catch (error) {
    // The piece whole is better heard than nothing: the loop is then the wrong one, and this says why.
    console.error('Ambient Town: the piece could not be laid out under its loop brace', error)
  }
  made.set(score, played)
  return played
}

/**
 * The document the engine follows: the arrangement's, seen through its loop
 * brace (`playedScore`). It changes when the arrangement's does and holds
 * nothing of its own, so there is nothing in it to edit or to undo: whatever
 * changes the piece changes the arrangement's document.
 */
class PlayedDocument extends ScoreDocument {
  private readonly piece: ScoreDocument

  constructor(piece: ScoreDocument) {
    super(piece.score)
    this.piece = piece
  }

  override get score(): Score {
    return playedScore(this.piece.score)
  }

  override onChange(listener: Parameters<ScoreDocument['onChange']>[0]): () => void {
    return this.piece.onChange(listener)
  }
}

/**
 * The document an engine follows to play `arrangement`: its own, seen through
 * its loop brace, where the arrangement is one whose brace plays (the page's),
 * and its own as it stands where the piece is heard whole. The one way an
 * engine comes by the played piece, so the transport and what the page counts
 * its seconds from are never of two minds.
 */
export function playedDocumentOf(arrangement: Arrangement): ScoreDocument {
  return arrangement.bracePlays ? new PlayedDocument(arrangement.document) : arrangement.document
}
