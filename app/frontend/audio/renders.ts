// Rendered audio, however it is come by: read back from where an earlier
// visit kept it (render-store.ts), or rendered now by a worker
// (render-pool.ts) and then kept. Who goes first is the warmer's to say
// (warmer.ts): a render somebody waits for, one that is likely wanted next,
// or one made in the background because its row is on screen. Boundary rule
// (plan KTD-8 / R16): this module imports nothing from Inertia, pages, or
// server state.

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { renderJobKey, type RenderJob } from './render-jobs'
import type { RenderRunner } from './render-pool'
import type { RenderStore } from './render-store'
import { copyForReading, knownLook, withLook, worthReadingElsewhere, type SoundLook } from './sound-look'
import { Warmer, type Urgency } from './warmer'

export interface RendersOptions {
  runner: RenderRunner
  /** Resolves to where renders are kept between visits; until it has, nothing is read back. */
  store: Promise<RenderStore>
  warmer: Warmer
  /** The engine's rate: what is rendered plays and paints without resampling. */
  sampleRate: number
}

export interface RenderCounts {
  /** Renders made by a worker or the page since the page opened. */
  rendered: number
  /** Renders read back from an earlier visit. */
  read: number
}

/** A render that was only background work was not made: here it would have run on the page's own thread. */
export class NotInBackground extends Error {
  constructor() {
    super('Not rendered in the background where rendering takes the page\u2019s own thread.')
    this.name = 'NotInBackground'
  }
}

/** Who wants a render: those who may leave (they asked with a signal) and whether anybody asked who will not. */
interface Interest {
  leavers: number
  stays: boolean
  /** Somebody asked for it and waits: the warmer may order it behind a newer ask, but it is no background work. */
  awaited: boolean
  /** Stops the render once it runs; null while it waits its turn. */
  stop: AbortController | null
}

function wanted(interest: Interest): boolean {
  return interest.stays || interest.leavers > 0
}

function leftBy(signal: AbortSignal): unknown {
  return signal.reason ?? new DOMException('Stopped waiting for this render.', 'AbortError')
}

export class Renders {
  readonly sampleRate: number
  readonly warmer: Warmer
  private readonly runner: RenderRunner
  private readonly opening: Promise<RenderStore>
  private store: RenderStore | null = null
  private readonly tally: RenderCounts = { rendered: 0, read: 0 }
  /** Who still wants each render that waits or is under way. */
  private readonly interest = new Map<string, Interest>()
  private unnamed = 0
  /** The name each job was last asked for under: its render is raised by it, and never asked for again to be raised. */
  private readonly names = new WeakMap<RenderJob, string>()
  /** The name each read under way goes by, by the audio being read: asked for again, it is raised, not made twice. */
  private readonly reads = new WeakMap<PlanarAudio, string>()

  constructor({ runner, store, warmer, sampleRate }: RendersOptions) {
    this.runner = runner
    this.warmer = warmer
    this.sampleRate = sampleRate
    this.opening = store.then((opened) => {
      this.store = opened
      return opened
    })
  }

  /** Resolves once what earlier visits kept can be read. */
  ready(): Promise<RenderStore> {
    return this.opening
  }

  get counts(): RenderCounts {
    return { ...this.tally }
  }

  /** How many renders run side by side. */
  get lanes(): number {
    return this.runner.lanes
  }

  /**
   * True where a render costs the page nothing: workers make it. Where they
   * cannot be had, a render takes the page's own thread, so only what is
   * asked for or about to be is rendered, never what is merely on screen.
   */
  get background(): boolean {
    return this.runner.offThread
  }

  /** Bytes of audio kept between visits; 0 until the store has opened. */
  get keptBytes(): number {
    return this.store?.bytes ?? 0
  }

  /** True when the job's audio is kept from an earlier render and only has to be read. */
  kept(job: RenderJob): boolean {
    // With nothing kept, as at a first visit, no job has to be named to say so.
    if (this.keptBytes === 0) return false
    const key = renderJobKey(job)
    return key !== null && (this.store?.has(key) ?? false)
  }

  /** What is known of the job's audio without reading it, from an earlier visit. */
  look(job: RenderJob): SoundLook | undefined {
    if (this.keptBytes === 0) return undefined
    const key = renderJobKey(job)
    return key === null ? undefined : this.store?.look(key)
  }

  /** Keeps what a list row and the field draw of the job's audio, beside the audio. */
  setLook(job: RenderJob, look: SoundLook): void {
    const key = renderJobKey(job)
    if (key !== null) void this.store?.setLook(key, look).catch(() => {})
  }

  /**
   * The job's audio: read back when an earlier visit kept it, else rendered
   * and kept. Asked for twice while it is on its way, it is made once.
   * Rejects with `NotInBackground` for background work that would have to
   * be rendered on the page's own thread.
   *
   * `signal` is how whoever asks stops waiting: their ask is rejected at
   * once, and the render goes on for whoever else wants it. With nobody
   * left, a render that has not started is not made; one a worker is on
   * runs to its end and is kept, so asking again joins it or reads it back;
   * one on the page's own thread is stopped, to give the thread back.
   */
  audio(job: RenderJob, urgency: Urgency, signal?: AbortSignal): Promise<PlanarAudio> {
    if (signal?.aborted) return Promise.reject(leftBy(signal))
    const key = renderJobKey(job)
    // A job with no name is nobody else's: it is rendered for this ask alone.
    const named = `render:${key ?? `unnamed:${++this.unnamed}`}`
    // The render under way was stopped when the last who wanted it left: this ask makes its own rather than joining one that will not land.
    const ask = this.interest.get(named)?.stop?.signal.aborted ? `${named}:again:${++this.unnamed}` : named
    const interest = this.interest.get(ask) ?? { leavers: 0, stays: false, awaited: false, stop: null }
    this.interest.set(ask, interest)
    this.names.set(job, ask)
    if (signal) interest.leavers += 1
    else interest.stays = true
    if (urgency === 'now') interest.awaited = true

    const shared = this.warmer.ask(ask, urgency, async () => {
      // Everybody who asked left while it waited its turn.
      if (!wanted(interest)) throw new DOMException('Nobody waits for this render any more.', 'AbortError')
      const stop = new AbortController()
      interest.stop = stop
      const store = await this.opening
      if (key !== null) {
        const kept = await store.audio(key).catch(() => null)
        if (kept && kept.sampleRate === this.sampleRate) {
          this.tally.read += 1
          // Its look was kept beside it: whoever takes this audio in does not read it again for that.
          return withLook(kept, store.look(key))
        }
      }
      // Still nobody waiting for it and nobody about to: not worth the page's own thread.
      if (!this.runner.offThread && !interest.awaited && this.warmer.urgencyOf(ask) === 'idle') {
        throw new NotInBackground()
      }
      const audio = await this.runner.run(job, this.sampleRate, stop.signal)
      this.tally.rendered += 1
      // Kept in the background: whoever waits has the audio now. A store that is full or gone loses nothing but next visit's time.
      if (key !== null) void store.put(key, audio, knownLook(audio)).catch(() => {})
      return audio
    })
    const settled = () => {
      if (this.interest.get(ask) === interest) this.interest.delete(ask)
    }
    shared.then(settled, settled)
    if (!signal) return shared

    return new Promise<PlanarAudio>((resolve, reject) => {
      const leave = () => {
        interest.leavers -= 1
        if (!wanted(interest) && !this.runner.offThread) interest.stop?.abort(leftBy(signal))
        reject(leftBy(signal))
      }
      signal.addEventListener('abort', leave, { once: true })
      const landed = () => signal.removeEventListener('abort', leave)
      shared.then(resolve, reject).then(landed, landed)
    })
  }

  /**
   * The render `audio` was asked for with this very job is wanted this badly:
   * where a newer ask or prediction has put it behind since, it is put back
   * (`Warmer.raise`). Only a render that waits or is under way is raised.
   * Nothing is rendered for it, so a job with no name, which every ask
   * renders for itself, is not made a second time.
   */
  raise(job: RenderJob, urgency: Urgency): void {
    const name = this.names.get(job)
    if (name === undefined || !this.warmer.raise(name, urgency)) return
    const interest = this.interest.get(name)
    if (interest && urgency === 'now') interest.awaited = true
  }

  /** The read of `audio` under way is wanted this badly. No read is started for it. */
  raiseRead(audio: PlanarAudio, urgency: Urgency): void {
    const name = this.reads.get(audio)
    if (name !== undefined) this.warmer.raise(name, urgency)
  }

  /**
   * What audio that was not rendered here looks like (a file that was
   * decoded, a take), read by a worker so the page is not held while every
   * frame of it is gone through; the look is then known of this very audio
   * (`knownLook`). Asked for again while under way, the read is raised to the
   * higher urgency.
   *
   * Resolves with nothing where a worker would spare the page nothing: there
   * are none, the audio is short enough to read in a frame, it is too long
   * to copy, or the read failed. Whoever takes the audio in reads it itself
   * then, as it always did. Never rejects.
   */
  read(audio: PlanarAudio, urgency: Urgency): Promise<SoundLook | undefined> {
    const known = knownLook(audio)
    if (known) return Promise.resolve(known)
    if (!this.runner.offThread || !worthReadingElsewhere(audio)) return Promise.resolve(undefined)
    const name = this.reads.get(audio) ?? `read:${++this.unnamed}`
    this.reads.set(audio, name)
    return this.warmer
      .ask(name, urgency, async () => {
        // The worker is given a copy: the audio itself stays here, for the engine to take in.
        const look = await this.runner.read(await copyForReading(audio))
        withLook(audio, look)
        return look
      })
      .catch(() => undefined)
  }

  /** Makes sure the job's audio is kept for later, without holding it in memory here. */
  async keep(job: RenderJob, urgency: Urgency): Promise<void> {
    await this.opening
    if (this.kept(job)) return
    if (urgency === 'idle' && !this.background) return
    await this.audio(job, urgency)
  }
}
