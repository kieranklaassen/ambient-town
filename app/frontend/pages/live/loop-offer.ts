// A sound longer than the loop, and the offer to make the loop as long.
//
// A sound dropped on the field lands cut at the end of the loop where it runs
// over it. Where the sound is longer than the whole loop, the page asks once,
// in a window in the middle of the page: Extend the loop, or Keep the loop.
// Extended, the piece is the first whole bar that holds the sound from where
// its stroke starts, and the stroke is as long as the sound. The piece still
// comes round: it is a longer loop, not a sound played once.
//
// This module is the reckoning, the words, and the one stroke the offer is up
// for; `loop-offer-window.tsx` draws it. Nothing here is React. What a person
// sees of it is in `docs/loop-offer.md`.
//
// - The offer is about one stroke: the last sound dropped whole (dragged out
//   of the browser, a sound of the hand carried onto the field, a click of
//   the brush, Return on a row of the browser, an agent's stroke laid without
//   a length). A newer one takes its place. A stroke the brush was dragged
//   over is as long as it was drawn, and is not asked about.
// - It stands only while that stroke is as it was dropped: read, entered at
//   the sound's start, played forwards, and cut at the end of a loop the
//   sound is longer than (`loopOfferFor`). A stroke that was moved or trimmed
//   has been given its length by hand, and a piece made longer has room for
//   it: there is nothing left to ask.
// - A piece can be 256 bars of four at most. A sound longer than that from
//   where its stroke starts is offered the longest piece there is, and the
//   words say that it is still cut there.

import { BEATS_PER_BAR, FIELD_BARS, TEMPO_BPM, loopLengthAt, maxBars } from '@/audio/tempo'

import { pieceWords, secondsWords } from './time-text'
import { MIN_CLIP_SEC, TOUCH_SLACK_SEC, clipEndSec } from './timeline-clips'
import type { SampleRegion } from './timeline-model'

/** The piece as the offer reckons with it: its bars, its tempo and how many beats one of its bars is. */
export interface PieceSpan {
  bars: number
  bpm: number
  barBeats: number
}

/** The offer to make the loop as long as a sound, as it stands for one stroke. */
export interface LoopOffer {
  strokeId: string
  soundId: number
  name: string
  /** How long the sound is, whole, in seconds. */
  soundSec: number
  /** How many bars the piece is now. */
  bars: number
  /** How many bars it would be: the first whole bar that holds the sound from where the stroke starts, and no more than a piece can be. */
  toBars: number
  /** The sound runs past the longest piece there is: extended, its stroke is still cut at the end. */
  cut: boolean
}

/** A sound that ends this close to a bar line ends on it: a loop of whole bars is not given one more for float dust. */
const BAR_SLACK = 1e-6

/** The field as it is now (`audio/tempo.ts`). */
function fieldSpan(): PieceSpan {
  return { bars: FIELD_BARS, bpm: TEMPO_BPM, barBeats: BEATS_PER_BAR }
}

/**
 * The offer a stroke is up for in a piece, or null when there is none to
 * make: its sound is not read yet or is no longer than the loop, the stroke
 * is not as a drop leaves it (it enters its sound later, plays backwards, or
 * does not end at the loop's end), or the piece is as long as one can be.
 */
export function loopOfferFor(stroke: SampleRegion, piece: PieceSpan = fieldSpan()): LoopOffer | null {
  const soundSec = stroke.sourceDurationSec
  if (soundSec == null || stroke.offsetSec !== 0 || stroke.phaseSec !== undefined || stroke.reversed) return null
  const loopSec = loopLengthAt(piece.bpm, piece.bars, piece.barBeats)
  if (soundSec <= loopSec + TOUCH_SLACK_SEC) return null
  if (Math.abs(clipEndSec(stroke) - loopSec) > TOUCH_SLACK_SEC) return null
  const barSec = loopLengthAt(piece.bpm, 1, piece.barBeats)
  const most = maxBars(piece.barBeats)
  const holds = Math.ceil((stroke.startSec + soundSec) / barSec - BAR_SLACK)
  const toBars = Math.min(most, holds)
  if (toBars <= piece.bars) return null
  return {
    strokeId: stroke.id,
    soundId: stroke.sampleId,
    name: stroke.name,
    soundSec,
    bars: piece.bars,
    toBars,
    cut: holds > most,
  }
}

/**
 * The stroke as long as its sound, in a piece `loopSec` long: the whole of
 * the sound from where the stroke enters it, cut only where the piece ends
 * first. One whose sound is not read yet is left as it is.
 */
export function strokeToSound(stroke: SampleRegion, loopSec: number): SampleRegion {
  if (stroke.sourceDurationSec == null) return stroke
  const room = Math.max(MIN_CLIP_SEC, loopSec - stroke.startSec)
  const durationSec = Math.max(MIN_CLIP_SEC, Math.min(stroke.sourceDurationSec - stroke.offsetSec, room))
  return durationSec === stroke.durationSec ? stroke : { ...stroke, durationSec }
}

/**
 * The stroke the offer is up for: one at a time, held beside the arrangement
 * and not in it, so it is neither saved nor an undo step. The page draws the
 * window from it and an agent's tools read and answer the same one.
 */
export class LoopOffers {
  private asked: string | null = null
  private readonly listeners = new Set<() => void>()

  /** The stroke that was asked about and not answered; null when none is. */
  get strokeId(): string | null {
    return this.asked
  }

  onChange(listener: () => void): () => void {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  /** A sound was laid whole as this stroke: the offer is up for it for as long as it stands. */
  ask(strokeId: string): void {
    this.set(strokeId)
  }

  /** The offer was answered, or there is nothing left to ask: the window goes. */
  clear(): void {
    this.set(null)
  }

  /** The offer as it stands among `strokes`; null with none asked, and while the stroke asked about is up for none. */
  standing(strokes: readonly SampleRegion[], piece: PieceSpan = fieldSpan()): LoopOffer | null {
    const stroke = this.asked === null ? undefined : strokes.find((each) => each.id === this.asked)
    return stroke ? loopOfferFor(stroke, piece) : null
  }

  /**
   * Lets go of a stroke there is nothing left to ask about: one that is read
   * and up for no offer, because it was moved or trimmed or the piece was
   * made longer. It is not asked about again should it come to end at the
   * loop's end later. A stroke that is not on the field, or whose sound is
   * not read yet, is kept: an undo brings the first back and the second is
   * still to be measured.
   */
  settle(strokes: readonly SampleRegion[], piece: PieceSpan = fieldSpan()): void {
    const stroke = this.asked === null ? undefined : strokes.find((each) => each.id === this.asked)
    if (stroke && stroke.sourceDurationSec != null && loopOfferFor(stroke, piece) === null) this.clear()
  }

  private set(next: string | null): void {
    if (next === this.asked) return
    this.asked = next
    for (const listener of [...this.listeners]) listener()
  }
}

/** The piece as the answer needs it: its strokes, and the step that extends it (`Arrangement.extendToHold`). */
export interface ExtendablePiece {
  readonly strokes: readonly SampleRegion[]
  extendToHold(strokeId: string): number | null
}

/**
 * Answers the offer, as a press in the window does: extended, the piece takes
 * the bars the offer names and the stroke its sound's length, in one undo
 * step; kept, nothing changes. Either way the window goes. Returns the offer
 * that was answered, with the bars the piece now has where it was extended;
 * null when no offer stood.
 */
export function answerLoopOffer(
  offers: LoopOffers,
  piece: ExtendablePiece,
  extend: boolean,
): { offer: LoopOffer; bars: number | null } | null {
  const offer = offers.standing(piece.strokes)
  offers.clear()
  if (!offer) return null
  return { offer, bars: extend ? piece.extendToHold(offer.strokeId) : null }
}

// The words --------------------------------------------------------------------

/** The two answers, in exactly these words wherever they are said. */
export const EXTEND_LOOP = 'Extend the loop'
export const KEEP_LOOP = 'Keep the loop'

/** The heading of the window in the info view. */
export const LOOP_OFFER_HEADING = 'Longer than the loop'

/** The window's title: which sound it is about. */
export function loopOfferText(offer: LoopOffer): string {
  return `${offer.name} is longer than the loop`
}

/** What the window says under its title, which names the sound: why it asks, and what extending comes to. A piece read by tempo says its bars. */
export function loopOfferQuestion(offer: LoopOffer, byTempo = false, bpm: number = TEMPO_BPM): string {
  const to = pieceWords(offer.toBars, byTempo, bpm)
  const extended = offer.cut
    ? `${EXTEND_LOOP} makes the piece ${to}, the longest a piece can be: the sound is still cut at the end.`
    : `${EXTEND_LOOP} makes the piece ${to}: room for the whole sound, and it still comes round as a loop.`
  return `It is ${secondsWords(offer.soundSec)} long and the piece is ${pieceWords(offer.bars, byTempo, bpm)}, so its stroke is cut at the end of the loop. ${extended}`
}

/** What the info view says of the window. A piece read by tempo says its bars, as the rest of the page does. */
export function loopOfferInfo(offer: LoopOffer, byTempo = false, bpm: number = TEMPO_BPM): string {
  return `${offer.name} is ${secondsWords(offer.soundSec)} long and the piece ${pieceWords(offer.bars, byTempo, bpm)}, so its stroke is cut at the end of the loop. ${EXTEND_LOOP} makes the piece long enough for all of it. ${KEEP_LOOP} leaves the piece and the stroke as they are.`
}

/** What the info view says of the press that extends. */
export function extendLoopInfo(offer: LoopOffer, byTempo = false, bpm: number = TEMPO_BPM): string {
  const to = pieceWords(offer.toBars, byTempo, bpm)
  const what = offer.cut
    ? `Makes the piece ${to} long, the longest a piece can be, and the stroke as long as that has room for: ${offer.name} is still cut at the end.`
    : `Makes the piece ${to} long, which holds the whole of ${offer.name} from where its stroke starts, and the stroke as long as the sound.`
  return `${what} It still comes round as a loop, and nothing else moves. One undo step.`
}

/** What the info view says of the press that keeps. */
export function keepLoopInfo(offer: LoopOffer, byTempo = false, bpm: number = TEMPO_BPM): string {
  return `Leaves the piece ${pieceWords(offer.bars, byTempo, bpm)} long, with the stroke cut at its end, and shuts this window. ${byTempo ? 'Bars' : 'Length'}, in the row over the field, makes the piece longer at any time.`
}
