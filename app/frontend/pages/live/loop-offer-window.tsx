import { useEffect, useRef } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine, keysLine } from './info-keys'
import {
  EXTEND_LOOP,
  KEEP_LOOP,
  LOOP_OFFER_HEADING,
  extendLoopInfo,
  keepLoopInfo,
  loopOfferInfo,
  loopOfferQuestion,
  loopOfferText,
  type LoopOffer,
} from './loop-offer'

interface LoopOfferWindowProps {
  /** The offer as it stands; nothing is drawn for none. */
  offer: LoopOffer | null
  /** The piece is read by tempo: the window says bars, where it otherwise says seconds. */
  byTempo: boolean
  /** The piece's tempo: what its bars come to in seconds. */
  bpm: number
  /** Extend the loop (true) or Keep the loop (false). */
  onAnswer: (extend: boolean) => void
}

/**
 * A sound was dropped on a loop it is longer than, and its stroke is cut at
 * the loop's end: a window in the middle of the page that asks. Extend the
 * loop makes the loop long enough for the whole sound and is the lit answer,
 * the one Enter gives; Keep the loop leaves it, as Esc and a press on the
 * dimmed page do. It stays until it is answered, or until the stroke is
 * moved, trimmed or gone (`loop-offer.ts`).
 *
 * The keyboard is on the window when it opens and not on an answer: an
 * agent's stroke can open it while a person is typing, and a space meant for
 * a sentence is not to press Extend the loop. Enter is the one key that
 * answers from there.
 *
 * It is a window over the page as Clean and the list of shortcuts are, on
 * every screen and in focus mode alike. Its answers are two rows tall, so
 * they are as easy under a finger as under a pointer.
 */
export function LoopOfferWindow({ offer, ...rest }: LoopOfferWindowProps) {
  return offer ? <Asking offer={offer} {...rest} /> : null
}

function Asking({ offer, byTempo, bpm, onAnswer }: Omit<LoopOfferWindowProps, 'offer'> & { offer: LoopOffer }) {
  // Only a press that came down on the dimmed page closes it: the click that follows the tap or the drop
  // that laid the sound lands here too, on a page that was not dimmed when it began.
  const pressed = useRef(false)
  const windowRef = useRef<HTMLDivElement>(null)
  // The keyboard is on the window when it opens, and the focus goes back where it was when it closes:
  // a sound laid with Return in the browser leaves the arrows on the browser's rows.
  useEffect(() => {
    const before = document.activeElement
    const asking = windowRef.current
    asking?.focus()
    return () => {
      const active = document.activeElement
      if ((!active || active === document.body || asking?.contains(active)) && before instanceof HTMLElement && before.isConnected) before.focus()
    }
  }, [])
  const answer = 'al-cell flex-1'
  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-al-chrome/70 sg-p-2"
      role="presentation"
      data-testid="loop-offer-backdrop"
      onPointerDown={(event) => {
        pressed.current = event.target === event.currentTarget
      }}
      onClick={(event) => {
        const here = pressed.current && event.target === event.currentTarget
        pressed.current = false
        if (here) onAnswer(false)
      }}
      {...infoProps(
        'Dimmed page',
        infoText(`The page is dimmed while it asks about the loop. A press here is ${KEEP_LOOP}: the piece and the stroke stay as they are.`, keyLine('overlay.dismiss')),
      )}
    >
      <div
        ref={windowRef}
        role="dialog"
        aria-modal="true"
        aria-labelledby="loop-offer-title"
        aria-describedby="loop-offer-says"
        tabIndex={-1}
        className="flex w-full max-w-[420px] flex-col border border-al-border bg-al-panel text-[11px] outline-none"
        data-testid="loop-offer"
        data-stroke={offer.strokeId}
        onKeyDown={(event) => {
          // A key held down since before the window opened (Return in the browser lays the sound) answers nothing.
          if (event.repeat) {
            event.preventDefault()
            return
          }
          // Enter with the keyboard on the window is the lit answer; on an answer it is that answer's own press.
          if (event.key === 'Enter' && event.target === event.currentTarget) {
            event.preventDefault()
            onAnswer(true)
          }
        }}
        {...infoProps(LOOP_OFFER_HEADING, loopOfferInfo(offer, byTempo, bpm))}
      >
        <div className="al-bar flex h-5 shrink-0 items-stretch border-b border-al-border bg-al-raised">
          <h2 id="loop-offer-title" className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-text" title={loopOfferText(offer)}>
            {loopOfferText(offer)}
          </h2>
        </div>
        <p id="loop-offer-says" className="border-b border-al-border px-1.5 leading-5 text-al-text" data-testid="loop-offer-says">
          {loopOfferQuestion(offer, byTempo, bpm)}
        </p>
        <div className="al-bar flex h-10 shrink-0 items-stretch">
          <button
            type="button"
            onClick={() => onAnswer(true)}
            className={`${answer} al-cell--on`}
            data-testid="loop-offer-extend"
            data-bars={offer.toBars}
            {...infoProps(EXTEND_LOOP, infoText(extendLoopInfo(offer, byTempo, bpm), keysLine('Enter')))}
          >
            {EXTEND_LOOP}
          </button>
          <button
            type="button"
            onClick={() => onAnswer(false)}
            className={`${answer} border-r-0`}
            data-testid="loop-offer-keep"
            {...infoProps(KEEP_LOOP, infoText(keepLoopInfo(offer, byTempo, bpm), keyLine('overlay.dismiss')))}
          >
            {KEEP_LOOP}
          </button>
        </div>
      </div>
    </div>
  )
}
