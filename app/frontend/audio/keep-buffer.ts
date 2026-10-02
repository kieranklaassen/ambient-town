// Keeps what was just played. A channel runs into a capture that only ever
// holds the last pass of the loop, with nothing armed; after something good
// has been played, `keep()` cuts it out and says where on the timeline it
// belongs, so it can be laid on the field as a stroke.
//
//   channel ──→ rolling capture (one loop long) ──→ keep() ──→ a phrase:
//                 │                                              its audio, and
//                 └→ how loud each stretch got,                  one layer per
//                    what the transport was doing                pass it crosses
//
// What counts as the phrase is decided in `keep-plan.ts`. This class owns the
// capture and the timing: it trims the capture as it rolls, follows the
// transport, and when Keep is pressed while the sound still rings it waits
// for the ring to die away (or for the next note, or for a limit) before it
// cuts.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import type { PlanarAudio, WaveformPeaks } from '@kieranklaassen/live-mix'

import {
  KEEP_SILENCE_PEAK,
  captureFrame,
  phraseLayers,
  planPhrase,
  type KeepPhrase,
  type KeepSegment,
  type LevelBlock,
} from './keep-plan'
import type { TakeChunk, TakeRecorder } from './take-recorder'
import type { TakeClock, TakeLayer } from './take-session'

/** How far back the buffer reaches when the timeline has no end to measure a pass by. */
export const KEEP_DEFAULT_WINDOW_SEC = 32
/** The longest pass the buffer holds, whatever the loop is set to. */
export const KEEP_MAX_WINDOW_SEC = 120
/** How long Keep waits for a sound that is still ringing to die away. */
export const KEEP_RING_MAX_SEC = 8
/** A phrase cut in the middle of a sound is faded over this at the cut, so it does not click. */
export const KEEP_DECLICK_SEC = 0.005
/** The fade a stroke is given where its phrase begins in the middle of a sound. */
export const KEEP_CUT_IN_FADE_SEC = 0.05
/** The fade a stroke is given where its phrase ends in the middle of a sound. */
export const KEEP_CUT_OUT_FADE_SEC = 0.5
/** A fade takes no more of a stroke than this share of its length. */
export const KEEP_FADE_SHARE = 0.25
/** How often, in captured time, the ghost of what Keep would keep is redrawn. */
export const KEEP_GHOST_EVERY_SEC = 0.12

/** The parts of the library's transport this reads. */
export interface KeepTransport {
  readonly state: 'stopped' | 'playing' | 'paused'
  readonly anchor: Readonly<{ contextTime: number; positionSec: number }> | null
  readonly loop: Readonly<{ enabled: boolean; lengthSec: number }>
  position(): { positionSec: number }
  onChange(listener: (change: { reason: string }) => void): () => void
}

/** One stroke's worth of a kept phrase. */
export interface KeptLayer {
  /** Where on the timeline it starts. */
  startSec: number
  durationSec: number
  /** How far into the phrase's audio it begins. */
  offsetSec: number
  /** Fades for its stroke where the phrase was cut in the middle of a sound; 0 where it was not. */
  fadeInSec: number
  fadeOutSec: number
}

/** A phrase cut out of the buffer: its audio in one piece, and where each pass of it goes. */
export interface KeptPhrase {
  audio: PlanarAudio
  durationSec: number
  layers: KeptLayer[]
}

/** What Keep would lay down right now, as far as the field needs to draw it. */
export interface KeepGhost {
  startSec: number
  durationSec: number
  peaks: WaveformPeaks
}

export interface KeepBufferOptions {
  context: BaseAudioContext
  transport: KeepTransport
  recorder: TakeRecorder
  /** The round trip the capture is moved earlier by: 0 for sound made in the graph. */
  latencySec?: () => number
  /**
   * Called as what Keep would keep changes: one ghost per stroke it would
   * lay, none when the buffer is silent. `keeping` while a Keep is waiting
   * for the ring to die away.
   */
  onGhost?: (ghosts: readonly KeepGhost[], keeping: boolean) => void
  /** Test seam: wait for the audio a round trip behind, or for the ring. */
  wait?: (ms: number) => Promise<void>
}

interface HeardBlock extends LevelBlock {
  min: number
  max: number
}

interface Keeping {
  windowFrom: number
  pressFrame: number
  /** A note was struck, or the playhead moved: the phrase ends here. */
  cutFrame: number
  /** Called with each chunk that arrives. */
  heard: (() => void) | null
}

export class KeepBuffer {
  private readonly options: KeepBufferOptions
  private readonly sampleRate: number
  private blocks: HeardBlock[] = []
  private segments: KeepSegment[] = []
  private keeping: Keeping | null = null
  private ghostAt = -Infinity
  private ghostShown = false
  private readonly unsubscribe: (() => void)[]

  constructor(options: KeepBufferOptions) {
    this.options = options
    this.sampleRate = options.context.sampleRate
    this.segments = [this.segmentNow()]
    this.unsubscribe = [
      options.recorder.onChunk((chunk) => this.heard(chunk)),
      options.transport.onChange((change) => this.moved(change.reason)),
    ]
    options.recorder.start()
  }

  /** True while a Keep is waiting for the ring to die away. */
  get busy(): boolean {
    return this.keeping !== null
  }

  /** How far back the buffer reaches: one pass of the loop. */
  get windowSec(): number {
    const { lengthSec } = this.options.transport.loop
    const pass = Number.isFinite(lengthSec) && lengthSec > 0 ? lengthSec : KEEP_DEFAULT_WINDOW_SEC
    return Math.min(KEEP_MAX_WINDOW_SEC, pass)
  }

  /** Seconds of what Keep would keep right now; 0 when the buffer is silent. */
  get heldSec(): number {
    const phrase = this.plan(this.windowFrom(this.endFrame), this.endFrame)
    return phrase ? (phrase.toFrame - phrase.fromFrame) / this.sampleRate : 0
  }

  /** The buffer listens to another channel now: what it held is not that channel's. */
  reset(): void {
    this.blocks = []
    this.segments = [this.segmentNow()]
    this.ghostAt = -Infinity
    this.options.recorder.start()
    this.showGhost(true)
  }

  /**
   * A note was struck. A Keep that is waiting for the ring to die away ends
   * its phrase here: what is played from now on is the next one.
   */
  struck(): void {
    const keeping = this.keeping
    if (!keeping) return
    keeping.cutFrame = Math.min(keeping.cutFrame, Math.max(keeping.pressFrame, this.frameNow()))
    keeping.heard?.()
  }

  /**
   * Cuts out what was just played: the newest phrase in the last pass of the
   * loop, up to now. Sound that is still ringing is waited for, until it has
   * died away, a note is struck, or the wait or the pass runs out. Resolves
   * null when nothing was played, or while another Keep is waiting.
   */
  async keep(): Promise<KeptPhrase | null> {
    if (this.keeping) return null
    const { recorder } = this.options
    const pressFrame = this.frameNow()
    const keeping: Keeping = {
      windowFrom: this.windowFrom(pressFrame),
      pressFrame,
      cutFrame: Infinity,
      heard: null,
    }
    this.keeping = keeping
    try {
      await this.arrived(pressFrame)
      const reach = () => Math.min(recorder.endFrame, keeping.cutFrame)
      let phrase = this.plan(keeping.windowFrom, Math.min(pressFrame, reach()), true)
      if (!phrase) return null
      let cut = phrase.cutOut
      if (phrase.ringing) {
        // No phrase is longer than a pass, and no ring is waited for for ever.
        const limit = Math.min(
          phrase.fromFrame + Math.round(this.windowSec * this.sampleRate),
          pressFrame + Math.round(KEEP_RING_MAX_SEC * this.sampleRate),
        )
        const deadline = Date.now() + KEEP_RING_MAX_SEC * 1000 + 1000
        for (;;) {
          const to = Math.min(reach(), limit)
          const next = this.plan(keeping.windowFrom, Math.max(to, pressFrame), true)
          if (!next) break
          phrase = next
          cut = phrase.cutOut || phrase.ringing
          this.showGhost(true)
          if (!phrase.ringing || to >= limit || to >= keeping.cutFrame) break
          // A context that has stopped running sends nothing more.
          if (Date.now() >= deadline) break
          await this.nextChunk(keeping)
        }
      }
      return this.excise(phrase, cut)
    } finally {
      keeping.heard = null
      if (this.keeping === keeping) this.keeping = null
      this.trim()
      this.showGhost(true)
    }
  }

  dispose(): void {
    for (const unsubscribe of this.unsubscribe) unsubscribe()
    const keeping = this.keeping
    this.keeping = null
    keeping?.heard?.()
    this.blocks = []
    this.segments = []
  }

  // Following the channel and the transport ----------------------------------------

  private get endFrame(): number {
    const last = this.blocks[this.blocks.length - 1]
    return last ? last.startFrame + last.frames : 0
  }

  private latency(): number {
    return Math.max(0, this.options.latencySec?.() ?? 0)
  }

  /** The capture frame that holds what is played right now. */
  private frameNow(): number {
    return captureFrame(this.options.context.currentTime, this.sampleRate, this.latency())
  }

  private windowFrom(endFrame: number): number {
    return endFrame - Math.round(this.windowSec * this.sampleRate)
  }

  private heard(chunk: TakeChunk): void {
    const frames = chunk.channels[0]?.length ?? 0
    if (frames === 0) return
    let min = 0
    let max = 0
    for (const channel of chunk.channels) {
      for (let index = 0; index < frames; index += 1) {
        const value = channel[index]!
        if (value < min) min = value
        else if (value > max) max = value
      }
    }
    this.blocks.push({ startFrame: chunk.startFrame, frames, peak: Math.max(max, -min), min, max })
    this.trim()
    this.keeping?.heard?.()
    this.showGhost(false)
  }

  /** Lets go of what has rolled out of the window; a Keep in hand holds its window still. */
  private trim(): void {
    const horizon = this.keeping?.windowFrom ?? this.windowFrom(this.endFrame)
    let drop = 0
    while (drop < this.blocks.length && this.blocks[drop]!.startFrame + this.blocks[drop]!.frames <= horizon) {
      drop += 1
    }
    if (drop > 0) this.blocks.splice(0, drop)
    this.options.recorder.release(horizon)
    // The stretch the window begins in stays; the ones before it have rolled out.
    while (this.segments.length > 1 && this.segments[1]!.fromFrame <= horizon) this.segments.shift()
  }

  private segmentNow(): KeepSegment {
    const { transport, context } = this.options
    const loop = { enabled: transport.loop.enabled, lengthSec: transport.loop.lengthSec }
    const anchor = transport.anchor
    if (transport.state === 'playing' && anchor) {
      const clock: TakeClock = { contextTime: anchor.contextTime, positionSec: anchor.positionSec, loop }
      const from = Math.max(context.currentTime, anchor.contextTime)
      return { fromFrame: captureFrame(from, this.sampleRate, this.latency()), running: true, clock }
    }
    return {
      fromFrame: this.frameNow(),
      running: false,
      clock: { contextTime: 0, positionSec: transport.position().positionSec, loop },
    }
  }

  private moved(reason: string): void {
    const next = this.segmentNow()
    const last = this.segments[this.segments.length - 1]
    if (last && !last.running && !next.running) {
      // The playhead was put somewhere else while stopped: that is where a phrase lands.
      last.clock = next.clock
    } else {
      if (last && last.fromFrame >= next.fromFrame) this.segments.pop()
      this.segments.push(next)
      // A start or a jump while a Keep waits: the playhead has left its phrase.
      const keeping = this.keeping
      if (keeping && next.running) {
        keeping.cutFrame = Math.min(keeping.cutFrame, Math.max(keeping.pressFrame, next.fromFrame))
        keeping.heard?.()
      }
    }
    if (reason !== 'loop') this.showGhost(true)
  }

  // Cutting --------------------------------------------------------------------------

  /**
   * The phrase in a window of the buffer. `exact` reads its first sound off
   * the audio, to the frame: what is cut wants that, the ghost does not.
   */
  private plan(fromFrame: number, toFrame: number, exact = false): KeepPhrase | null {
    if (toFrame <= fromFrame) return null
    return planPhrase(this.blocks, this.segments, fromFrame, toFrame, {
      sampleRate: this.sampleRate,
      latencySec: this.latency(),
      ...(exact ? { onset: (from: number, to: number) => this.onset(from, to) } : {}),
    })
  }

  /** The first frame in `from`…`to` that is not silence, or null. */
  private onset(from: number, to: number): number | null {
    const channels = this.options.recorder.slice(from, to)
    const frames = channels[0]?.length ?? 0
    for (let index = 0; index < frames; index += 1) {
      for (const channel of channels) {
        if (Math.abs(channel[index]!) >= KEEP_SILENCE_PEAK) return from + index
      }
    }
    return null
  }

  private layers(phrase: KeepPhrase): TakeLayer[] {
    return phraseLayers(phrase, { sampleRate: this.sampleRate, latencySec: this.latency() })
  }

  /** Resolves once every frame up to `frame` is in hand, or the audio thread has stopped sending. */
  private async arrived(frame: number): Promise<void> {
    const { recorder } = this.options
    const pause = this.options.wait ?? wait
    for (let attempt = 0; attempt < 4; attempt += 1) {
      try {
        await recorder.flush()
      } catch {
        // A context that is not running does not answer: what is in hand is all there is.
        return
      }
      if (recorder.endFrame >= frame) return
      // What was played up to now is still on its way in.
      await pause(((frame - recorder.endFrame) / this.sampleRate) * 1000 + 5)
    }
  }

  private nextChunk(keeping: Keeping): Promise<void> {
    const pause = this.options.wait ?? wait
    return new Promise((resolve) => {
      let done = false
      const finish = () => {
        if (done) return
        done = true
        keeping.heard = null
        resolve()
      }
      keeping.heard = finish
      // A context that has stopped sends no chunk to wake this.
      void pause(250).then(finish)
    })
  }

  /** The phrase's audio in one piece, and where each pass of it goes; `cut` when it ends in the middle of a sound. */
  private excise(phrase: KeepPhrase, cut: boolean): KeptPhrase | null {
    const layers = this.layers(phrase)
    const first = layers[0]
    const last = layers[layers.length - 1]
    if (!first || !last) return null
    const from = first.fromFrame
    const channels = this.options.recorder.slice(from, last.toFrame)
    const frames = channels[0]?.length ?? 0
    const declick = Math.min(Math.round(KEEP_DECLICK_SEC * this.sampleRate), Math.floor(frames / 2))
    for (const channel of channels) {
      for (let index = 0; index < declick; index += 1) {
        const gain = index / declick
        if (phrase.cutIn) channel[index]! *= gain
        if (cut) channel[frames - 1 - index]! *= gain
      }
    }
    return {
      audio: { sampleRate: this.sampleRate, channels },
      durationSec: frames / this.sampleRate,
      layers: layers.map((layer, index) => ({
        startSec: layer.startSec,
        durationSec: layer.durationSec,
        offsetSec: (layer.fromFrame - from) / this.sampleRate,
        fadeInSec:
          index === 0 && phrase.cutIn
            ? Math.min(KEEP_CUT_IN_FADE_SEC, layer.durationSec * KEEP_FADE_SHARE)
            : 0,
        fadeOutSec:
          index === layers.length - 1 && cut
            ? Math.min(KEEP_CUT_OUT_FADE_SEC, layer.durationSec * KEEP_FADE_SHARE)
            : 0,
      })),
    }
  }

  // Drawing --------------------------------------------------------------------------

  /** Tells the field what Keep would lay down now; `now` skips the wait between redraws. */
  private showGhost(now: boolean): void {
    const onGhost = this.options.onGhost
    if (!onGhost) return
    const end = this.endFrame
    if (!now && (end - this.ghostAt) / this.sampleRate < KEEP_GHOST_EVERY_SEC) return
    this.ghostAt = end
    const keeping = this.keeping
    const phrase = keeping
      ? this.plan(keeping.windowFrom, Math.max(keeping.pressFrame, Math.min(end, keeping.cutFrame)))
      : this.plan(this.windowFrom(end), end)
    if (!phrase) {
      // Silence is said once.
      if (this.ghostShown) onGhost([], keeping !== null)
      this.ghostShown = false
      return
    }
    this.ghostShown = true
    onGhost(
      this.layers(phrase).map((layer) => ({
        startSec: layer.startSec,
        durationSec: layer.durationSec,
        peaks: this.peaks(layer.fromFrame, layer.toFrame),
      })),
      keeping !== null,
    )
  }

  /** The outline of frames `from` up to `to`, one bucket per captured chunk. */
  private peaks(from: number, to: number): WaveformPeaks {
    const inside = this.blocks.filter(
      (block) => block.startFrame < to && block.startFrame + block.frames > from,
    )
    const min = new Float32Array(inside.length)
    const max = new Float32Array(inside.length)
    inside.forEach((block, index) => {
      min[index] = block.min
      max[index] = block.max
    })
    return { min, max }
  }
}

function wait(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, Math.max(0, ms)))
}
