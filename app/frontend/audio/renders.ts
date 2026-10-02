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
import type { RenderStore, SoundLook } from './render-store'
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

export class Renders {
  readonly sampleRate: number
  readonly warmer: Warmer
  private readonly runner: RenderRunner
  private readonly opening: Promise<RenderStore>
  private store: RenderStore | null = null
  private readonly tally: RenderCounts = { rendered: 0, read: 0 }
  /** The signal each render under way is for, where it has one: a render given up on is not joined. */
  private readonly waiting = new Map<string, AbortSignal>()
  private unnamed = 0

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
    const key = renderJobKey(job)
    return key !== null && (this.store?.has(key) ?? false)
  }

  /** What is known of the job's audio without reading it, from an earlier visit. */
  look(job: RenderJob): SoundLook | undefined {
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
   */
  audio(job: RenderJob, urgency: Urgency, signal?: AbortSignal): Promise<PlanarAudio> {
    const key = renderJobKey(job)
    // A job with no name is nobody else's: it is rendered for this ask alone.
    const named = `render:${key ?? `unnamed:${++this.unnamed}`}`
    // The render under way was given up on by whoever it was for: this ask makes its own rather than joining one that will not land.
    const ask = this.waiting.get(named)?.aborted ? `${named}:again:${++this.unnamed}` : named
    return this.warmer.ask(ask, urgency, async () => {
      if (signal) this.waiting.set(ask, signal)
      try {
        const store = await this.opening
        if (key !== null) {
          const kept = await store.audio(key).catch(() => null)
          if (kept && kept.sampleRate === this.sampleRate) {
            this.tally.read += 1
            return kept
          }
        }
        // Still nobody waiting for it and nobody about to: not worth the page's own thread.
        if (!this.runner.offThread && this.warmer.urgencyOf(ask) === 'idle') throw new NotInBackground()
        const audio = await this.runner.run(job, this.sampleRate, signal)
        this.tally.rendered += 1
        // Kept in the background: whoever waits has the audio now. A store that is full or gone loses nothing but next visit's time.
        if (key !== null) void store.put(key, audio).catch(() => {})
        return audio
      } finally {
        if (signal) this.waiting.delete(ask)
      }
    })
  }

  /** Makes sure the job's audio is kept for later, without holding it in memory here. */
  async keep(job: RenderJob, urgency: Urgency): Promise<void> {
    await this.opening
    if (this.kept(job)) return
    if (urgency === 'idle' && !this.background) return
    await this.audio(job, urgency)
  }
}
