import { useEffect, useReducer, useRef } from 'react'

import { loopFromSec } from '@/audio/loop-brace'

// Where the playhead is, kept outside React.
//
// While the transport plays the playhead moves on every frame. Held in the
// page's state, each of those frames rendered the whole page again. Held
// here, only what shows the moving position listens for it, and everything
// else reads it at the moment it needs it: a key, a click, an agent's tool.

export interface PlayheadStore {
  /** Where the playhead is in the loop, in seconds. */
  get(): number
  /** How far the timeline had run when the pass the playhead is in began. */
  passStart(): number
  /**
   * How long the timeline has run since Stop, every pass counted in. Under a
   * loop brace that is the transport's count, from the brace's start, while
   * the playhead is a place on the piece's timeline.
   */
  elapsed(): number
  /**
   * Puts the playhead somewhere, and with `passStartSec` says where its pass
   * began: said together, nothing hears the one without the other when the
   * loop comes round. Listeners only hear of a change.
   */
  set(sec: number, passStartSec?: number): void
  /** Calls `listener` after every change, until what it returns is called. */
  subscribe(listener: () => void): () => void
}

export function createPlayheadStore(sec = 0, passStartSec = 0): PlayheadStore {
  let position = sec
  let passStart = passStartSec
  const listeners = new Set<() => void>()
  return {
    get: () => position,
    passStart: () => passStart,
    elapsed: () => Math.max(0, passStart + position - loopFromSec()),
    set(nextSec, nextPassStartSec = passStart) {
      if (nextSec === position && nextPassStartSec === passStart) return
      position = nextSec
      passStart = nextPassStartSec
      // A listener that leaves while the others are told is not told after it has left.
      for (const listener of [...listeners]) if (listeners.has(listener)) listener()
    },
    subscribe(listener) {
      listeners.add(listener)
      return () => {
        listeners.delete(listener)
      }
    },
  }
}

/**
 * Something worked out from where the playhead is and how long the timeline
 * has run: renders again only when that changes. What `select` answers has to
 * be the same value for as long as it means the same: a number, a text, or
 * one of a list's own items, not a list or an object made on each call.
 *
 * A move is told to React as a state change of the component's own, and not
 * through `useSyncExternalStore`, which renders at once and alone. The
 * playhead seldom changes alone: Stop puts it back as the transport stops, a
 * click puts it somewhere as the place it was put is set, the loop comes round
 * as the pass is counted on. Told this way, the move is rendered in the same
 * turn as what changed with it, as it was when the position was the page's
 * own state, and the page never shows the one without the other.
 */
export function usePlayheadSelector<T>(
  playhead: PlayheadStore,
  select: (sec: number, elapsedSec: number) => T,
): T {
  const value = select(playhead.get(), playhead.elapsed())
  // What this render shows and how it was worked out: what a move is held against.
  const shown = useRef({ value, select })
  shown.current = { value, select }
  const [, renderAgain] = useReducer((renders: number) => renders + 1, 0)
  useEffect(() => {
    const moved = () => {
      const { value, select } = shown.current
      if (!Object.is(select(playhead.get(), playhead.elapsed()), value)) renderAgain()
    }
    // It may have moved between the render and here.
    moved()
    return playhead.subscribe(moved)
  }, [playhead])
  return value
}

const secOf = (sec: number) => sec

/** Where the playhead is, in seconds: renders again every time it moves. Only for what draws the moving position. */
export function usePlayheadSec(playhead: PlayheadStore): number {
  return usePlayheadSelector(playhead, secOf)
}
