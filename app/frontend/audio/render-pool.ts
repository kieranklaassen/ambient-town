// Who renders a job (render-jobs.ts): a few workers side by side, so a sound
// is rendered off the page's thread and several at once, or the page itself
// where a worker cannot be had (a sandboxed frame, a test). Boundary rule
// (plan KTD-8 / R16): this module imports nothing from Inertia, pages, or
// server state.

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { audioTransfers, compactJob, runRenderJob, type RenderJob } from './render-jobs'
import type { RenderAnswer, RenderAsk } from './render-worker'
import { describeAudio, withLook, type SoundLook } from './sound-look'

export interface RenderRunner {
  /** How many jobs render side by side. */
  readonly lanes: number
  /** True while jobs render off the calling thread: only then is rendering in the background free for the page. */
  readonly offThread: boolean
  run(job: RenderJob, sampleRate: number, signal?: AbortSignal): Promise<PlanarAudio>
  /**
   * What audio that was not rendered here (a file, a take) looks like
   * (sound-look.ts). The audio is handed over: where workers read, its
   * buffers go to one and are no longer the caller's, so the caller gives a
   * copy it has no other use for.
   */
  read(audio: PlanarAudio): Promise<SoundLook>
  dispose(): void
}

/** Renders on the calling thread, a slice at a time, the way the page did before it had workers. */
export class InlineRenderRunner implements RenderRunner {
  readonly lanes = 1
  readonly offThread = false

  run(job: RenderJob, sampleRate: number, signal?: AbortSignal): Promise<PlanarAudio> {
    return runRenderJob(job, { sampleRate, signal })
  }

  read(audio: PlanarAudio): Promise<SoundLook> {
    return Promise.resolve().then(() => describeAudio(audio))
  }

  dispose(): void {}
}

/** The part of a Worker the pool uses. */
export interface RenderWorker {
  postMessage(message: RenderAsk, transfer?: Transferable[]): void
  terminate(): void
  onmessage: ((event: { data: RenderAnswer }) => void) | null
  onerror: ((event: unknown) => void) | null
}

type Waiting =
  | {
      kind: 'render'
      ask: Extract<RenderAsk, { job: RenderJob }>
      resolve: (audio: PlanarAudio) => void
      reject: (failure: unknown) => void
    }
  | {
      kind: 'read'
      ask: Extract<RenderAsk, { read: PlanarAudio }>
      resolve: (look: SoundLook) => void
      reject: (failure: unknown) => void
    }

interface Lane {
  worker: RenderWorker
  /** What it is rendering or reading now. */
  busy: Waiting | null
  /** It has answered at least once: it loaded and can render. */
  proven: boolean
}

/** How long the workers sit with nothing to render before all but one are let go, in milliseconds. */
export const WORKERS_REST_AFTER_MS = 30_000

/**
 * A few render workers. Each renders one job at a time, or reads one sound
 * for its look; a job with no free worker waits its turn, first come first
 * served (who goes first is decided above, in warmer.ts). A worker that fails
 * before it ever answered could not be loaded here at all: the pool then
 * renders on the calling thread instead, for that job and every one after.
 * A read that a worker was lost on fails: its audio went with the worker, and
 * whoever asked still has the audio it was copied from. Workers that have had
 * nothing to render
 * for a while are let go, all but one: each holds the device modules it
 * compiled, and one is enough to answer the next ask at once.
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
  private readonly restAfterMs: number
  private rest: ReturnType<typeof setTimeout> | null = null

  constructor(
    spawn: () => RenderWorker,
    lanes: number,
    fallback: RenderRunner = new InlineRenderRunner(),
    restAfterMs = WORKERS_REST_AFTER_MS,
  ) {
    this.spawn = spawn
    this.width = Math.max(1, Math.floor(lanes))
    this.fallback = fallback
    this.restAfterMs = restAfterMs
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
      // What the job plays is copied to the worker: only the part it plays.
      this.queue.push({
        kind: 'render',
        ask: { id: this.nextId++, job: compactJob(job), sampleRate },
        resolve,
        reject,
      })
      this.pump()
    })
  }

  read(audio: PlanarAudio): Promise<SoundLook> {
    if (this.disposed) return Promise.reject(new Error('The renderer was closed.'))
    if (this.broken) return this.fallback.read(audio)
    return new Promise<SoundLook>((resolve, reject) => {
      this.queue.push({ kind: 'read', ask: { id: this.nextId++, read: audio }, resolve, reject })
      this.pump()
    })
  }

  dispose(): void {
    this.disposed = true
    if (this.rest !== null) clearTimeout(this.rest)
    this.rest = null
    for (const lane of this.pool) lane.worker.terminate()
    const closed = new Error('The renderer was closed.')
    for (const lane of this.pool) lane.busy?.reject(closed)
    for (const waiting of this.queue.splice(0)) waiting.reject(closed)
    this.pool.length = 0
  }

  private pump(): void {
    while (this.queue.length > 0) {
      const lane = this.freeLane()
      if (!lane) break
      const waiting = this.queue.shift()!
      lane.busy = waiting
      try {
        // Audio to be read is given to the worker, not copied to it: it is a copy already.
        if (waiting.kind === 'read') lane.worker.postMessage(waiting.ask, audioTransfers(waiting.ask.read))
        else lane.worker.postMessage(waiting.ask)
      } catch (failure) {
        // What the job carries could not be sent: that is this job's failure, not the worker's.
        lane.busy = null
        waiting.reject(failure)
      }
    }
    this.restLater()
  }

  /** Starts the wait after which idle workers are let go, or ends it when there is work again. */
  private restLater(): void {
    const idle = this.queue.length === 0 && this.pool.every((lane) => lane.busy === null)
    if (!idle || this.pool.length <= 1) {
      if (this.rest !== null) clearTimeout(this.rest)
      this.rest = null
      return
    }
    if (this.rest !== null) return
    this.rest = setTimeout(() => {
      this.rest = null
      // One stays, one that has rendered before if there is one: its modules are compiled.
      const keep = this.pool.find((lane) => lane.proven) ?? this.pool[0]
      for (const lane of this.pool) if (lane !== keep) lane.worker.terminate()
      this.pool.splice(0, this.pool.length, keep)
    }, this.restAfterMs)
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
    if (!answer.ok) waiting.reject(new Error(answer.error))
    else if (waiting.kind === 'read') {
      if ('read' in answer) waiting.resolve(answer.read)
      else waiting.reject(new Error('The worker answered a read with a render.'))
    } else if ('read' in answer) waiting.reject(new Error('The worker answered a render with a read.'))
    // The worker read the sound for its look as well: it travels with this audio from here on.
    else waiting.resolve(withLook({ sampleRate: answer.sampleRate, channels: answer.channels }, answer.look))
    this.pump()
  }

  /** What a worker was lost on, or never got to, is done on the calling thread; a read is given up (see the class). */
  private here(waiting: Waiting): void {
    if (waiting.kind === 'read') waiting.reject(new Error('The worker that was to read this sound was lost.'))
    else this.fallback.run(waiting.ask.job, waiting.ask.sampleRate).then(waiting.resolve, waiting.reject)
  }

  private failed(lane: Lane): void {
    const at = this.pool.indexOf(lane)
    // A worker the pool has let go of already (it was closed, or gave its workers up): what it was on was settled then.
    if (at < 0) return
    const waiting = lane.busy
    lane.busy = null
    lane.worker.terminate()
    this.pool.splice(at, 1)
    if (!lane.proven && !this.pool.some((other) => other.proven)) {
      // No worker has rendered anything yet and this one could not: workers do not load here.
      if (waiting) this.queue.unshift(waiting)
      this.giveUp()
      return
    }
    // A worker died on this job while others render: the job is rendered here, and another worker takes its place when one is needed.
    if (waiting) this.here(waiting)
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
    for (const waiting of stranded) this.here(waiting)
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
