// Who renders a job (render-jobs.ts): a few workers side by side, so a sound
// is rendered off the page's thread and several at once, or the page itself
// where a worker cannot be had (a sandboxed frame, a test). Boundary rule
// (plan KTD-8 / R16): this module imports nothing from Inertia, pages, or
// server state.

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { runRenderJob, type RenderJob } from './render-jobs'
import type { RenderAnswer, RenderAsk } from './render-worker'

export interface RenderRunner {
  /** How many jobs render side by side. */
  readonly lanes: number
  /** True while jobs render off the calling thread: only then is rendering in the background free for the page. */
  readonly offThread: boolean
  run(job: RenderJob, sampleRate: number, signal?: AbortSignal): Promise<PlanarAudio>
  dispose(): void
}

/** Renders on the calling thread, a slice at a time, the way the page did before it had workers. */
export class InlineRenderRunner implements RenderRunner {
  readonly lanes = 1
  readonly offThread = false

  run(job: RenderJob, sampleRate: number, signal?: AbortSignal): Promise<PlanarAudio> {
    return runRenderJob(job, { sampleRate, signal })
  }

  dispose(): void {}
}

/** The part of a Worker the pool uses. */
export interface RenderWorker {
  postMessage(message: RenderAsk): void
  terminate(): void
  onmessage: ((event: { data: RenderAnswer }) => void) | null
  onerror: ((event: unknown) => void) | null
}

interface Waiting {
  ask: RenderAsk
  resolve: (audio: PlanarAudio) => void
  reject: (failure: unknown) => void
}

interface Lane {
  worker: RenderWorker
  /** The job it is rendering now. */
  busy: Waiting | null
  /** It has answered at least once: it loaded and can render. */
  proven: boolean
}

/**
 * A few render workers. Each renders one job at a time; a job with no free
 * worker waits its turn, first come first served (who goes first is decided
 * above, in warmer.ts). A worker that fails before it ever answered could not
 * be loaded here at all: the pool then renders on the calling thread instead,
 * for that job and every one after.
 */
export class WorkerRenderPool implements RenderRunner {
  private readonly width: number
  private readonly spawn: () => RenderWorker
  private readonly fallback: RenderRunner
  private readonly pool: Lane[] = []
  private readonly queue: Waiting[] = []
  private nextId = 1
  private broken = false
  private disposed = false

  constructor(spawn: () => RenderWorker, lanes: number, fallback: RenderRunner = new InlineRenderRunner()) {
    this.spawn = spawn
    this.width = Math.max(1, Math.floor(lanes))
    this.fallback = fallback
  }

  /** One worker each; one at a time once the workers were given up on. */
  get lanes(): number {
    return this.broken ? this.fallback.lanes : this.width
  }

  get offThread(): boolean {
    return this.broken ? this.fallback.offThread : true
  }

  /** True once the workers were given up on and jobs render on the calling thread. */
  get inline(): boolean {
    return this.broken
  }

  run(job: RenderJob, sampleRate: number, signal?: AbortSignal): Promise<PlanarAudio> {
    if (this.disposed) return Promise.reject(new Error('The renderer was closed.'))
    if (this.broken) return this.fallback.run(job, sampleRate, signal)
    return new Promise<PlanarAudio>((resolve, reject) => {
      this.queue.push({ ask: { id: this.nextId++, job, sampleRate }, resolve, reject })
      this.pump()
    })
  }

  dispose(): void {
    this.disposed = true
    for (const lane of this.pool) lane.worker.terminate()
    const closed = new Error('The renderer was closed.')
    for (const lane of this.pool) lane.busy?.reject(closed)
    for (const waiting of this.queue.splice(0)) waiting.reject(closed)
    this.pool.length = 0
  }

  private pump(): void {
    while (this.queue.length > 0) {
      const lane = this.freeLane()
      if (!lane) return
      const waiting = this.queue.shift()!
      lane.busy = waiting
      try {
        lane.worker.postMessage(waiting.ask)
      } catch (failure) {
        // What the job carries could not be sent: that is this job's failure, not the worker's.
        lane.busy = null
        waiting.reject(failure)
      }
    }
  }

  private freeLane(): Lane | null {
    const free = this.pool.find((lane) => lane.busy === null)
    if (free) return free
    if (this.pool.length >= this.width) return null
    let worker: RenderWorker
    try {
      worker = this.spawn()
    } catch {
      this.giveUp()
      return null
    }
    const lane: Lane = { worker, busy: null, proven: false }
    worker.onmessage = (event) => this.answered(lane, event.data)
    worker.onerror = () => this.failed(lane)
    this.pool.push(lane)
    return lane
  }

  private answered(lane: Lane, answer: RenderAnswer): void {
    const waiting = lane.busy
    if (!waiting || waiting.ask.id !== answer.id) return
    lane.busy = null
    lane.proven = true
    if (answer.ok) waiting.resolve({ sampleRate: answer.sampleRate, channels: answer.channels })
    else waiting.reject(new Error(answer.error))
    this.pump()
  }

  private failed(lane: Lane): void {
    const waiting = lane.busy
    lane.busy = null
    lane.worker.terminate()
    const at = this.pool.indexOf(lane)
    if (at >= 0) this.pool.splice(at, 1)
    if (!lane.proven && !this.pool.some((other) => other.proven)) {
      // No worker has rendered anything yet and this one could not: workers do not load here.
      if (waiting) this.queue.unshift(waiting)
      this.giveUp()
      return
    }
    // A worker died on this job while others render: the job is rendered here, and another worker takes its place when one is needed.
    if (waiting) {
      this.fallback.run(waiting.ask.job, waiting.ask.sampleRate).then(waiting.resolve, waiting.reject)
    }
    this.pump()
  }

  /** No more workers: what waits and what was being rendered is rendered on the calling thread. */
  private giveUp(): void {
    if (this.broken) return
    this.broken = true
    const stranded = [
      ...this.pool.flatMap((lane) => (lane.busy ? [lane.busy] : [])),
      ...this.queue.splice(0),
    ]
    for (const lane of this.pool) lane.worker.terminate()
    this.pool.length = 0
    for (const waiting of stranded) {
      this.fallback.run(waiting.ask.job, waiting.ask.sampleRate).then(waiting.resolve, waiting.reject)
    }
  }
}

/**
 * How many workers render side by side on this machine: one fewer than its
 * cores, six at most. Background work fills all but two of them (warmer.ts),
 * so the page and the audio keep cores of their own except in the moment
 * something asked for renders beside something predicted.
 */
export function renderLanes(cores: number | undefined): number {
  const known = typeof cores === 'number' && cores > 0 ? cores : 4
  return Math.min(6, Math.max(1, known - 1))
}

/** The renderer for this page: workers where the browser gives them, else the page's own thread. */
export function createRenderRunner(): RenderRunner {
  if (typeof Worker === 'undefined') return new InlineRenderRunner()
  const cores = typeof navigator === 'undefined' ? undefined : navigator.hardwareConcurrency
  return new WorkerRenderPool(
    () =>
      new Worker(new URL('./render-worker.ts', import.meta.url), {
        type: 'module',
        name: 'ambient-live-render',
      }) as unknown as RenderWorker,
    renderLanes(cores),
  )
}
