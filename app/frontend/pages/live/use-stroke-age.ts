import { useEffect, type RefObject } from 'react'

import type { LiveEngine } from '@/audio/live-engine'
import { playedLoop } from '@/audio/loop-brace'
import type { Arrangement } from './arrangement'
import { PassCounter } from './stroke-age'

/**
 * How often the loop is looked at for having come round. A timer and not a
 * frame: a tab that is put away draws no frames and goes on playing, and its
 * strokes go on ageing. A browser that slows the timer down there only makes
 * a pass of age land a little late, or two at once.
 */
export const AGE_TICK_MS = 50

interface UseStrokeAgeOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Flips when the engine exists; refs do not re-render, this does. */
  started: boolean
  arrangement: Arrangement
  /** The transport is running. */
  playing: boolean
}

/**
 * Ages the strokes as the loop plays: each time it comes round, the
 * arrangement is told (`Arrangement.age`), which does nothing to a piece
 * that keeps its strokes but forget what was touched during the pass. Only
 * the engine's own transport counts, on the audio clock: a playhead that
 * moves before there is sound wears nothing down. While the loop is around a
 * part of the piece (a loop brace, `audio/loop-brace.ts`) nothing ages.
 */
export function useStrokeAge({ engineRef, started, arrangement, playing }: UseStrokeAgeOptions) {
  useEffect(() => {
    if (!started || !playing) return
    const transport = engineRef.current?.engine.transport
    if (!transport) return
    const counter = new PassCounter()
    counter.read(transport)
    const timer = setInterval(() => {
      const passes = counter.read(transport)
      // Under a loop brace nothing ages: a short brace comes round many times in the time the piece would once,
      // and what lies outside it is not heard at all. The count is read all the same, so it starts afresh after.
      if (passes > 0 && !playedLoop()) arrangement.age(passes)
    }, AGE_TICK_MS)
    return () => clearInterval(timer)
  }, [engineRef, started, arrangement, playing])
}
