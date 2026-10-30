// A pace that a covered page keeps.
//
// A browser slows the timers of a page that is covered or behind another to one a second. What must not wait for
// that (the picture sent to a second screen, the sound read for the sync view) takes its turns from a worker's
// timer, which is left alone (`player/worker-clock.ts`). Where no worker can be started, from the page's own.

import { workerClock, type WorkerClock } from '@/player/worker-clock'

// Undefined until one was first asked for; null where none can be made.
let clock: WorkerClock | null | undefined

/** Calls `turn` every `ms` milliseconds until what it hands back is called. */
export function steadily(turn: () => void, ms: number): () => void {
  if (clock === undefined) clock = workerClock()
  if (!clock) {
    const timer = setInterval(turn, ms)
    return () => clearInterval(timer)
  }
  const kept = clock
  const id = kept.setIntervalFn(turn, ms)
  return () => kept.clearIntervalFn(id)
}
