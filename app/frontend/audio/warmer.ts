// Who gets ready first. Everything the app prepares ahead of being asked for
// (a sound rendered, a file fetched and decoded, a preview) goes through
// here with how badly it is wanted:
//
//   now    somebody asked for it and is waiting
//   near   it is likely to be asked for next: the pointer is on it or
//          heading for it, the arrow keys are walking towards it
//   idle   it may be wanted at some point: it is on screen
//
// What is asked for is always started before what is only predicted, the
// newest prediction before an older one, and background work only while
// the machine is calm, and never in the last two lanes: one is for what is
// asked for and one for what is about to be, so neither queues behind a
// guess that may never be wanted. A thing asked for twice is prepared once,
// at the higher of the two urgencies. Boundary rule (plan KTD-8 / R16): this
// module imports nothing from Inertia, pages, or
// server state.

export const URGENCIES = ['idle', 'near', 'now'] as const
export type Urgency = (typeof URGENCIES)[number]

const RANK: Record<Urgency, number> = { idle: 0, near: 1, now: 2 }

/** Lanes background work leaves free wherever there are more: one for what is asked for, one for what is about to be. */
export const RESERVED_LANES = 2

export function moreUrgent(a: Urgency, b: Urgency): Urgency {
  return RANK[a] >= RANK[b] ? a : b
}

interface Entry {
  key: string
  urgency: Urgency
  run: () => Promise<unknown>
  promise: Promise<unknown>
  resolve: (value: unknown) => void
  reject: (failure: unknown) => void
  running: boolean
  /** Counts up with every ask and every raise: the newest is the highest. */
  stamp: number
  /** Somebody has asked for it: asked for again after a newer ask made it a prediction, it is an ask where it stood. */
  asked: boolean
}

export interface WarmerOptions {
  /** How many things are prepared side by side (the render workers); asked each time when it can change. */
  lanes: number | (() => number)
  /** False while the machine is busy: background work waits. Default: always calm. */
  calm?: () => boolean
  /** Milliseconds before a busy machine is asked again (default 750). */
  retryMs?: number
  /** How many predictions wait at most: an older one beyond this falls back to background work. Default 8. */
  maxNear?: number
}

export class Warmer {
  private readonly width: () => number
  private readonly calm: () => boolean
  private readonly retryMs: number
  private readonly maxNear: number
  private readonly entries = new Map<string, Entry>()
  private stamp = 0
  private retry: ReturnType<typeof setTimeout> | null = null
  private drained: (() => void)[] = []

  constructor(options: WarmerOptions) {
    const { lanes } = options
    this.width = typeof lanes === 'function' ? lanes : () => lanes
    this.calm = options.calm ?? (() => true)
    this.retryMs = options.retryMs ?? 750
    this.maxNear = options.maxNear ?? 8
  }

  /**
   * Prepares `key` with `run`, or joins the preparation already under way or
   * waiting for it, raising how badly it is wanted when this ask wants it
   * more. Resolves with what `run` resolved with.
   */
  ask<T>(key: string, urgency: Urgency, run: () => Promise<T>): Promise<T> {
    const known = this.entries.get(key)
    if (known) {
      this.raise(key, urgency)
      return known.promise as Promise<T>
    }
    let resolve: (value: unknown) => void = () => {}
    let reject: (failure: unknown) => void = () => {}
    const promise = new Promise<unknown>((res, rej) => {
      resolve = res
      reject = rej
    })
    const entry: Entry = {
      key,
      urgency,
      run,
      promise,
      resolve,
      reject,
      running: false,
      stamp: ++this.stamp,
      asked: urgency === 'now',
    }
    this.entries.set(key, entry)
    if (urgency === 'now') this.yieldOlderAsks(entry)
    if (urgency === 'near') this.trimPredictions()
    this.pump()
    return promise as Promise<T>
  }

  /**
   * `key` is wanted this badly, where it is still on its way, and is put
   * back where a newer ask or prediction has moved it from since. A
   * prediction that became background work, or anything wanted more than it
   * ever was, is the newest of its kind. An ask that a newer ask made a
   * prediction is an ask again in the place it had among the asks, behind the
   * newer one: whoever asks for a whole piece asks for all of it again and
   * again while it loads, and that is not to go ahead of what was asked for
   * since. Starts nothing: false when nothing is being prepared under `key`.
   */
  raise(key: string, urgency: Urgency): boolean {
    const known = this.entries.get(key)
    if (!known) return false
    if (RANK[urgency] > RANK[known.urgency]) {
      const askedBefore = urgency === 'now' && known.asked
      known.urgency = urgency
      if (!askedBefore) known.stamp = ++this.stamp
      if (urgency === 'now') known.asked = true
      if (!known.running) this.pump()
    }
    return true
  }

  /** How badly `key` is wanted right now, or null when nothing is being prepared under it. */
  urgencyOf(key: string): Urgency | null {
    return this.entries.get(key)?.urgency ?? null
  }

  /** How many things are being prepared or wait to be. */
  get size(): number {
    return this.entries.size
  }

  /** Resolves once nothing is being prepared or waiting. */
  settled(): Promise<void> {
    if (this.entries.size === 0) return Promise.resolve()
    return new Promise((resolve) => this.drained.push(resolve))
  }

  dispose(): void {
    if (this.retry !== null) clearTimeout(this.retry)
    this.retry = null
    for (const entry of this.entries.values()) {
      if (!entry.running) {
        this.entries.delete(entry.key)
        // Whoever waits is told; a prediction nobody waits for must not surface as an unhandled failure.
        entry.promise.catch(() => {})
        entry.reject(new Error('Closed before it was prepared.'))
      }
    }
    // With nothing running there is no end of work left to say it: whoever waits for `settled` is told here.
    if (this.entries.size === 0) for (const resolve of this.drained.splice(0)) resolve()
  }

  /**
   * Somebody asked for something else: what they asked for before and is
   * still waiting is no longer what they wait for. It stays likely, so it
   * becomes a prediction, behind the new ask.
   */
  private yieldOlderAsks(latest: Entry): void {
    for (const entry of this.entries.values()) {
      if (entry !== latest && !entry.running && entry.urgency === 'now') entry.urgency = 'near'
    }
  }

  /** Only the newest predictions stay predictions; older ones wait with the background work. */
  private trimPredictions(): void {
    const waiting = [...this.entries.values()]
      .filter((entry) => !entry.running && entry.urgency === 'near')
      .sort((a, b) => b.stamp - a.stamp)
    for (const entry of waiting.slice(this.maxNear)) entry.urgency = 'idle'
  }

  private running(): Entry[] {
    return [...this.entries.values()].filter((entry) => entry.running)
  }

  private next(): Entry | null {
    const lanes = Math.max(1, Math.floor(this.width()))
    const running = this.running()
    if (running.length >= lanes) return null
    const waiting = [...this.entries.values()].filter((entry) => !entry.running)
    if (waiting.length === 0) return null
    // An ask goes first, the newest first; then the newest prediction; then background work, oldest first.
    waiting.sort((a, b) => {
      if (a.urgency !== b.urgency) return RANK[b.urgency] - RANK[a.urgency]
      return a.urgency === 'idle' ? a.stamp - b.stamp : b.stamp - a.stamp
    })
    const first = waiting[0]
    // An ask takes any lane that is free.
    if (first.urgency === 'now') return first
    // A guess never takes the last lane, wherever there is more than one: that one is for an ask.
    const guesses = running.filter((entry) => entry.urgency !== 'now').length
    if (guesses >= Math.max(1, lanes - 1)) return null
    if (first.urgency === 'near') return first
    // Background work keeps out of the lane before it too, and waits for a calm machine.
    const background = running.filter((entry) => entry.urgency === 'idle').length
    if (background >= Math.max(1, lanes - RESERVED_LANES)) return null
    if (!this.calm()) {
      this.retryLater()
      return null
    }
    return first
  }

  private retryLater(): void {
    if (this.retry !== null) return
    this.retry = setTimeout(() => {
      this.retry = null
      this.pump()
    }, this.retryMs)
  }

  private pump(): void {
    for (let entry = this.next(); entry; entry = this.next()) this.start(entry)
  }

  private start(entry: Entry): void {
    entry.running = true
    let work: Promise<unknown>
    try {
      work = entry.run()
    } catch (failure) {
      work = Promise.reject(failure)
    }
    const done = () => {
      this.entries.delete(entry.key)
      this.pump()
      if (this.entries.size === 0) for (const resolve of this.drained.splice(0)) resolve()
    }
    work.then(
      (value) => {
        done()
        entry.resolve(value)
      },
      (failure: unknown) => {
        done()
        entry.reject(failure)
      },
    )
  }
}
