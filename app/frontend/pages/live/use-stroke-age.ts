import { useEffect, type RefObject } from 'react'

import type { LiveEngine } from '@/audio/live-engine'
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
 * moves before there is sound wears nothing down. The engine's run pass goes
 * along, so a pass that comes round under a hand on the tape still counts.
 */
export function useStrokeAge({ engineRef, started, arrangement, playing }: UseStrokeAgeOptions) {
  useEffect(() => {
    if (!started || !playing) return
    const engine = engineRef.current
    if (!engine) return
    const transport = engine.engine.transport
    const counter = new PassCounter()
    counter.read(transport, engine.runPass)
    const timer = setInterval(() => {
      const passes = counter.read(transport, engine.runPass)
      if (passes > 0) arrangement.age(passes)
    }, AGE_TICK_MS)
    return () => clearInterval(timer)
  }, [engineRef, started, arrangement, playing])
}
