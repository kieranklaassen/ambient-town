import { infoProps } from '@kieranklaassen/live-mix/react'

import {
  EXTEND_LOOP,
  KEEP_LOOP,
  LOOP_OFFER_HEADING,
  extendLoopInfo,
  keepLoopInfo,
  loopOfferInfo,
  loopOfferText,
  type LoopOffer,
} from './loop-offer'

interface LoopOfferNoteProps {
  /** The offer as it stands; nothing is drawn for none. */
  offer: LoopOffer | null
  /** The piece is read by tempo: the info view says bars, where it otherwise says seconds. */
  byTempo: boolean
  /** The piece's tempo: what its bars come to in seconds. */
  bpm: number
  /** Extend the loop (true) or Keep the loop (false). */
  onAnswer: (extend: boolean) => void
}

/**
 * A sound was dropped on a loop it is longer than, and its stroke is cut at
 * the loop's end: a note that asks. One press makes the loop long enough for
 * the whole sound; the other leaves it. It stays until one of the two is
 * pressed, or until the stroke is moved, trimmed or gone (`loop-offer.ts`).
 *
 * It stands over the field: on the field's foot, and in focus mode among the
 * notes of the bar under the field. Under a finger it is 40px tall there,
 * with its words on two lines, as the stations' offer is over the field.
 */
export function LoopOfferNote({ offer, byTempo, bpm, onAnswer }: LoopOfferNoteProps) {
  if (!offer) return null
  const text = loopOfferText(offer)
  const cell = 'al-cell border-l border-r-0 pointer-coarse:min-w-16'
  return (
    <div
      className="al-note-cells gap-1 pl-1.5 text-[10px] text-al-text pointer-coarse:h-10!"
      role="status"
      data-testid="loop-offer"
      data-stroke={offer.strokeId}
      {...infoProps(LOOP_OFFER_HEADING, loopOfferInfo(offer, byTempo, bpm))}
    >
      <span
        className="min-w-0 truncate pointer-coarse:line-clamp-2 pointer-coarse:leading-[13px] pointer-coarse:whitespace-normal"
        title={text}
      >
        {text}
      </span>
      <button
        type="button"
        onClick={() => onAnswer(true)}
        className={`${cell} text-al-accent`}
        data-testid="loop-offer-extend"
        data-bars={offer.toBars}
        {...infoProps(EXTEND_LOOP, extendLoopInfo(offer, byTempo, bpm))}
      >
        {EXTEND_LOOP}
      </button>
      <button
        type="button"
        onClick={() => onAnswer(false)}
        className={cell}
        data-testid="loop-offer-keep"
        {...infoProps(KEEP_LOOP, keepLoopInfo(offer, byTempo, bpm))}
      >
        {KEEP_LOOP}
      </button>
    </div>
  )
}
