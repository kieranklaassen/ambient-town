import { useEffect, useState } from 'react'

import { PLUGIN_CHANCE, hostedStart, type StartPlugin } from '@/audio/piece-start'
import { startChance } from '@/audio/start-chance'

import type { Arrangement } from './arrangement'

/**
 * How long after the host has answered a hosted reverb may still turn up for
 * the opening piece: time for the app to look at the ones it has not seen
 * (`use-start-plugins.ts`), not so long that a piece changes under someone.
 */
export const OPENING_WAIT_MS = 15_000

interface OpeningStart {
  arrangement: Arrangement
  /** The piece the app opened on was drawn then, not kept from before. */
  drawnAtOpen: boolean
  /** The plug-in host has said which plug-ins are here. */
  hostListIn: boolean
  /** The hosted reverbs a start can land on (`use-start-plugins.ts`). */
  startPlugins: readonly StartPlugin[]
  now?: () => number
}

/** What is left of the opening piece's chance at a hosted reverb. */
interface Waiting {
  /** The start the piece was drawn on, as text: any other start is someone's. */
  start: string
  /** Until when a reverb may turn up; null until the host has answered and the draw is made. */
  until: number | null
}

/**
 * The piece the app opened on was drawn before the host had said which
 * plug-ins are here. Once it has, the draw gets the chance it would have had:
 * a hosted reverb now and then. Drawn once; where it lands on one, the piece
 * moves there as soon as there is one to move to, with no undo step.
 *
 * Only the piece as it opened moves. Another, Plain, an undo, a new piece or
 * anything painted before the host answered is someone's choice, and stays.
 */
export function useOpeningStart({
  arrangement,
  drawnAtOpen,
  hostListIn,
  startPlugins,
  now = Date.now,
}: OpeningStart): void {
  const [chance] = useState<{ waiting: Waiting | null }>(() => ({
    waiting: drawnAtOpen ? { start: JSON.stringify(arrangement.snapshot.start), until: null } : null,
  }))
  useEffect(() => {
    const { waiting } = chance
    if (!waiting || !hostListIn) return
    const random = startChance()
    if (waiting.until === null && random && random() < PLUGIN_CHANCE) waiting.until = now() + OPENING_WAIT_MS
    const { start, canUndo, canRedo } = arrangement.snapshot
    const asOpened = !canUndo && !canRedo && start !== null && JSON.stringify(start) === waiting.start
    if (!random || waiting.until === null || now() > waiting.until || !asOpened) {
      chance.waiting = null
      return
    }
    // None yet: the app may still be looking at the ones the host has.
    const hosted = hostedStart(start, startPlugins, random)
    if (!hosted) return
    chance.waiting = null
    arrangement.redrawStart(hosted)
  }, [chance, hostListIn, startPlugins, arrangement, now])
}
