// Records the live input in time with the loop, the way a looper does: what
// is played goes down on the timeline where it was played, and each pass of
// the loop becomes a layer the next pass is played over.
//
//   record ──→ layer 0 ──┬─ the loop comes round ─→ layer 1 ──┬─→ … ──→ stop
//                        └→ handed over, plays from here on    └→ handed over
//
// This class owns the timing. It watches the transport and the scheduler's
// clock, cuts the capture where a pass ends (`take-session.ts`), and hands
// each layer over as audio with its place on the timeline. Keeping the take,
// giving it a sound and laying its stroke on the field is the page's work.
//
// A layer that starts at the top of the loop has to sound again the moment
// the loop comes round, before its last notes have even reached the main
// thread. So just before the pass ends, the head of the layer is scheduled as
// a stand-in (a `TakeBridge`) at exactly the time its stroke would have
// started. The stroke arrives a little later, joins in step but silent, and
// `TakeBridge.handOver` crossfades from one to the other.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import type { PlanarAudio, WaveformPeaks } from '@kieranklaassen/live-mix'

import type { TakeChunk, TakeRecorder } from './take-recorder'
import {
  firstTakeFrame,
  passEndFrame,
  passOf,
  performedSec,
  takeLayers,
  type TakeClock,
  type TakeLayer,
} from './take-session'

/** How long before a pass ends the stand-in for its layer is scheduled. */
export const BRIDGE_LEAD_SEC = 0.4
/** A layer whose stroke comes round sooner than this after it was cut gets a stand-in. */
export const BRIDGE_NEEDED_SEC = 1
/** The most of a layer a stand-in plays: the stroke has this long to take over. */
export const BRIDGE_MAX_SEC = 8
/** A stand-in that has to start late fades in over this, so it does not click. */
export const BRIDGE_FADE_IN_SEC = 0.003
/** The crossfade from a stand-in to its stroke: `setTargetAtTime`'s time constant. */
export const HANDOVER_TIME_CONSTANT_SEC = 0.004
/** How far ahead of the audio clock a handover is set, so both ramps start together. */
export const HANDOVER_LEAD_SEC = 0.1
/** Waveform detail of the stroke being recorded. */
export const LIVE_PEAKS_PER_SEC = 50

/** The parts of the library's transport this reads. */
export interface LoopTransport {
  readonly state: 'stopped' | 'playing' | 'paused'
  readonly anchor: Readonly<{ contextTime: number; positionSec: number }> | null
  readonly loop: Readonly<{ enabled: boolean; lengthSec: number }>
  onChange(listener: (change: { reason: string }) => void): () => void
}

/** The scheduler's clock: called after each of its passes while the transport plays. */
export interface LoopTicker {
  onTick(listener: () => void): () => void
}

/**
 * A layer's head, playing in place of the stroke that is not there yet. It
 * starts on the frame the stroke would have, so the two are the same signal
 * and a crossfade between them is inaudible.
 */
export class TakeBridge {
  /** Audio-clock time the head's first frame belongs at. */
  readonly startsAt: number
  /** Audio-clock time the head runs out. */
  readonly endsAt: number
  private readonly context: BaseAudioContext
  private readonly source: AudioBufferSourceNode | null
  private readonly gain: GainNode | null

  constructor(context: BaseAudioContext, output: AudioNode, head: PlanarAudio, startsAt: number) {
    this.context = context
    this.startsAt = startsAt
    const frames = head.channels[0]?.length ?? 0
    const durationSec = frames / head.sampleRate
    this.endsAt = startsAt + durationSec
    const when = Math.max(startsAt, context.currentTime)
    const late = when - startsAt
    if (frames === 0 || late >= durationSec) {
      this.source = null
      this.gain = null
      return
    }
    const buffer = context.createBuffer(head.channels.length, frames, head.sampleRate)
    head.channels.forEach((channel, index) => buffer.getChannelData(index).set(channel))
    const source = context.createBufferSource()
    const gain = context.createGain()
    source.buffer = buffer
    source.connect(gain)
    gain.connect(output)
    if (late > 0) {
      gain.gain.setValueAtTime(0, when)
      gain.gain.linearRampToValueAtTime(1, when + BRIDGE_FADE_IN_SEC)
    }
    source.onended = () => gain.disconnect()
    source.start(when, late)
    this.source = source
    this.gain = gain
  }

  /** True while the head has sound left at `at`. */
  playingAt(at: number): boolean {
    return this.source !== null && at < this.endsAt
  }

  /**
   * Fade out from `at`, approaching silence with `timeConstant`. Whatever
   * takes over approaches unity from silence at the same moment with the same
   * constant, and the two always sum to one.
   */
  handOver(at: number, timeConstant: number = HANDOVER_TIME_CONSTANT_SEC): void {
    if (!this.source || !this.gain) return
    this.gain.gain.setTargetAtTime(0, at, timeConstant)
    this.source.stop(at + timeConstant * 12)
  }

  /** Stop now, without a click: nothing is taking over. */
  stop(): void {
    this.handOver(this.context.currentTime)
  }
}

/** A finished layer: its audio, and where it goes. */
export interface RecordedLayer {
  layer: TakeLayer
  audio: PlanarAudio
  /** Playing this layer already, because its stroke would have been late; hand over once the stroke is in. */
  bridge: TakeBridge | null
  /** Nothing follows: the recording has ended. */
  last: boolean
}

/** The layer being recorded, as far as it has got. */
export interface RecordingProgress {
  pass: number
  startSec: number
  durationSec: number
  peaks: WaveformPeaks
}

export interface LoopRecorderOptions {
  context: BaseAudioContext
  transport: LoopTransport
  ticker: LoopTicker
  recorder: TakeRecorder
  /** The round trip takes are moved earlier by, read when a recording starts. */
  latencySec: () => number
  /** Where a stand-in plays: beside the strokes, ahead of the master. */
  bridgeOutput: AudioNode
  onLayer: (layer: RecordedLayer) => void
  onProgress?: (progress: RecordingProgress | null) => void
  /** The recording ended; `error` when it ended because something failed. */
  onEnd?: (error: Error | null) => void
  /** Test seam: wait for the tail of a recording to arrive. */
  wait?: (ms: number) => Promise<void>
}

export type LoopRecorderState = 'idle' | 'recording' | 'finishing'

/** Min and max of what has been recorded so far, a few dozen buckets a second. */
class LivePeaks {
  private min = new Float32Array(1024)
  private max = new Float32Array(1024)
  private buckets = 0
  private frames = 0
  private readonly bucketFrames: number

  constructor(sampleRate: number) {
    this.bucketFrames = Math.max(1, Math.round(sampleRate / LIVE_PEAKS_PER_SEC))
  }

  add(channels: readonly Float32Array[], from: number, to: number): void {
    for (let frame = from; frame < to; frame += 1) {
      const bucket = Math.floor(this.frames / this.bucketFrames)
      if (bucket >= this.min.length) this.grow()
      if (bucket >= this.buckets) {
        this.min[bucket] = 0
        this.max[bucket] = 0
        this.buckets = bucket + 1
      }
      for (const channel of channels) {
        const value = channel[frame]!
        if (value < this.min[bucket]!) this.min[bucket] = value
        if (value > this.max[bucket]!) this.max[bucket] = value
      }
      this.frames += 1
    }
  }

  get recordedFrames(): number {
    return this.frames
  }

  snapshot(): WaveformPeaks {
    return { min: this.min.slice(0, this.buckets), max: this.max.slice(0, this.buckets) }
  }

  private grow(): void {
    const min = new Float32Array(this.min.length * 2)
    const max = new Float32Array(this.max.length * 2)
    min.set(this.min)
    max.set(this.max)
    this.min = min
    this.max = max
  }
}

interface Session {
  clock: TakeClock
  latencySec: number
  /** Where the layer being recorded starts. */
  cutFrame: number
  pass: number
  peaks: LivePeaks
  bridge: TakeBridge | null
  /** The pass a stand-in was last looked at for, so it is decided once per pass. */
  bridgedPass: number
  cutting: boolean
}

export class LoopRecorder {
  private readonly options: LoopRecorderOptions
  private readonly sampleRate: number
  private session: Session | null = null
  private stateValue: LoopRecorderState = 'idle'
  // Stand-ins handed over with their layers, until they have run out.
  private readonly bridges = new Set<TakeBridge>()
  private readonly unsubscribe: (() => void)[]

  constructor(options: LoopRecorderOptions) {
    this.options = options
    this.sampleRate = options.context.sampleRate
    this.unsubscribe = [
      options.ticker.onTick(() => this.tick()),
      options.recorder.onChunk((chunk) => this.heard(chunk)),
      // A recording follows one run of the transport. Anything that moves the
      // playhead or changes the loop ends it where the transport was, and a
      // stand-in set for a time the playhead will no longer reach is stopped.
      options.transport.onChange((change) => {
        if (change.reason === 'start') return
        for (const bridge of this.bridges) bridge.stop()
        this.bridges.clear()
        if (this.stateValue === 'recording') void this.finish(false)
      }),
    ]
  }

  get state(): LoopRecorderState {
    return this.stateValue
  }

  /** Begin recording from now. The transport has to be playing; false when it is not, or one is running. */
  start(): boolean {
    const { context, transport, recorder } = this.options
    const anchor = transport.anchor
    if (this.stateValue !== 'idle' || transport.state !== 'playing' || !anchor) return false
    const clock: TakeClock = {
      contextTime: anchor.contextTime,
      positionSec: anchor.positionSec,
      loop: { enabled: transport.loop.enabled, lengthSec: transport.loop.lengthSec },
    }
    const latencySec = Math.max(0, this.options.latencySec())
    const cutFrame = firstTakeFrame(
      Math.ceil(context.currentTime * this.sampleRate),
      this.sampleRate,
      clock,
      latencySec,
    )
    this.session = {
      clock,
      latencySec,
      cutFrame,
      pass: passOf(cutFrame, this.sampleRate, clock, latencySec),
      peaks: new LivePeaks(this.sampleRate),
      bridge: null,
      bridgedPass: -1,
      cutting: false,
    }
    this.stateValue = 'recording'
    recorder.start()
    this.progress()
    return true
  }

  /** End the recording here; what was played up to now is its last layer. The transport plays on. */
  stop(): Promise<void> {
    return this.finish(true)
  }

  dispose(): void {
    for (const unsubscribe of this.unsubscribe) unsubscribe()
    this.session?.bridge?.stop()
    for (const bridge of this.bridges) bridge.stop()
    this.bridges.clear()
    this.session = null
    this.stateValue = 'idle'
    if (this.options.recorder.recording) void this.options.recorder.stop().catch(() => {})
  }

  // While recording ----------------------------------------------------------------

  private heard(chunk: TakeChunk): void {
    const session = this.session
    if (!session) return
    const length = chunk.channels[0]?.length ?? 0
    const from = Math.max(0, session.cutFrame - chunk.startFrame)
    if (from < length) session.peaks.add(chunk.channels, from, length)
  }

  private tick(): void {
    const session = this.session
    if (!session || this.stateValue !== 'recording') return
    const { context, recorder } = this.options
    const { clock, latencySec } = session
    const passEnd = passEndFrame(session.pass, this.sampleRate, clock, latencySec)
    if (Number.isFinite(passEnd)) {
      // The loop comes round at this audio-clock time; what is played then is captured a round trip later.
      const wrapAt = passEnd / this.sampleRate - latencySec
      if (session.bridgedPass !== session.pass && context.currentTime >= wrapAt - BRIDGE_LEAD_SEC) {
        session.bridgedPass = session.pass
        const startSec = this.layerStartSec(session)
        if (startSec < BRIDGE_NEEDED_SEC) session.bridge = this.bridge(session, wrapAt + startSec)
      }
      if (!session.cutting && context.currentTime * this.sampleRate >= passEnd) {
        session.cutting = true
        recorder
          .flush()
          .then(() => this.cut(session))
          .catch((error: unknown) => this.fail(error))
      }
    }
    this.progress()
  }

  /** Where the layer being recorded starts on the timeline. */
  private layerStartSec(session: Session): number {
    const { clock, latencySec } = session
    const lengthSec = clock.loop.enabled ? clock.loop.lengthSec : 0
    return Math.max(
      0,
      performedSec(session.cutFrame, this.sampleRate, clock, latencySec) - session.pass * lengthSec,
    )
  }

  /** The head of the layer being recorded, set to play from `startsAt` on the audio clock. */
  private bridge(session: Session, startsAt: number): TakeBridge | null {
    const { context, recorder, bridgeOutput } = this.options
    const to = Math.min(
      recorder.endFrame,
      session.cutFrame + Math.round(BRIDGE_MAX_SEC * this.sampleRate),
    )
    if (to <= session.cutFrame) return null
    const head = { sampleRate: this.sampleRate, channels: recorder.slice(session.cutFrame, to) }
    return new TakeBridge(context, bridgeOutput, head, startsAt)
  }

  /** Hands over every layer whose pass has ended and whose audio is all in hand. */
  private cut(session: Session): void {
    if (this.session !== session || this.stateValue !== 'recording') return
    const { recorder } = this.options
    const { clock, latencySec } = session
    session.cutting = false
    for (;;) {
      const passEnd = passEndFrame(session.pass, this.sampleRate, clock, latencySec)
      if (!Number.isFinite(passEnd) || recorder.endFrame < passEnd) break
      const [layer] = takeLayers(session.cutFrame, passEnd, this.sampleRate, clock, latencySec)
      if (layer) this.emit(session, layer, false)
      session.cutFrame = passEnd
      session.pass += 1
      session.peaks = new LivePeaks(this.sampleRate)
      // What has already arrived of the next pass belongs to the next layer's drawing.
      const tail = recorder.slice(passEnd, recorder.endFrame)
      session.peaks.add(tail, 0, tail[0]?.length ?? 0)
      recorder.release(passEnd)
    }
    this.progress()
  }

  private emit(session: Session, layer: TakeLayer, last: boolean): void {
    const audio = {
      sampleRate: this.sampleRate,
      channels: this.options.recorder.slice(layer.fromFrame, layer.toFrame),
    }
    const bridge = session.bridge
    session.bridge = null
    if (bridge) this.keep(bridge)
    this.options.onLayer({ layer, audio, bridge, last })
  }

  /** Remembers a stand-in for as long as it can sound, so a stop of the transport can silence it. */
  private keep(bridge: TakeBridge): void {
    const now = this.options.context.currentTime
    for (const known of this.bridges) if (!known.playingAt(now)) this.bridges.delete(known)
    this.bridges.add(bridge)
  }

  private progress(): void {
    const session = this.session
    if (!session || this.stateValue !== 'recording') return
    const startSec = this.layerStartSec(session)
    const { loop } = session.clock
    // Frames of the next pass can arrive before this layer is cut; it still ends where the loop does.
    const room = loop.enabled ? Math.max(0, loop.lengthSec - startSec) : Infinity
    this.options.onProgress?.({
      pass: session.pass,
      startSec,
      durationSec: Math.min(room, session.peaks.recordedFrames / this.sampleRate),
      peaks: session.peaks.snapshot(),
    })
  }

  // Ending -------------------------------------------------------------------------

  /**
   * Ends the recording at this moment on the audio clock. `playingOn` says the
   * transport keeps running as it was, so the last layer may come round soon
   * enough to need a stand-in.
   */
  private async finish(playingOn: boolean): Promise<void> {
    const session = this.session
    if (!session || this.stateValue !== 'recording') return
    this.stateValue = 'finishing'
    const { context, recorder } = this.options
    const { clock, latencySec } = session
    const endedAt = context.currentTime
    const wanted = Math.round((endedAt + latencySec) * this.sampleRate)
    if (!playingOn) {
      // The playhead will not come round to it.
      session.bridge?.stop()
      session.bridge = null
    }
    try {
      // What was played up to now is still on its way in.
      await (this.options.wait ?? wait)(latencySec * 1000)
      await recorder.stop()
      const to = Math.min(wanted, recorder.endFrame)
      const layers = takeLayers(session.cutFrame, to, this.sampleRate, clock, latencySec)
      layers.forEach((layer, index) => {
        const last = index === layers.length - 1
        if (last && playingOn && !layer.wrapped && !session.bridge) {
          session.bridge = this.lastBridge(session, layer)
        }
        this.emit(session, layer, last)
      })
      this.end(null)
    } catch (error) {
      this.fail(error)
    }
  }

  /** A stand-in for the last layer when the loop brings its start round before a stroke could be there. */
  private lastBridge(session: Session, layer: TakeLayer): TakeBridge | null {
    const { clock } = session
    const { context, transport, bridgeOutput } = this.options
    if (!clock.loop.enabled || transport.state !== 'playing') return null
    const nextStart =
      clock.contextTime + (layer.pass + 1) * clock.loop.lengthSec + layer.startSec - clock.positionSec
    if (nextStart - context.currentTime >= BRIDGE_NEEDED_SEC) return null
    const to = Math.min(layer.toFrame, layer.fromFrame + Math.round(BRIDGE_MAX_SEC * this.sampleRate))
    const head = {
      sampleRate: this.sampleRate,
      channels: this.options.recorder.slice(layer.fromFrame, to),
    }
    return new TakeBridge(context, bridgeOutput, head, nextStart)
  }

  private fail(error: unknown): void {
    if (this.options.recorder.recording) void this.options.recorder.stop().catch(() => {})
    this.end(error instanceof Error ? error : new Error(String(error)))
  }

  private end(error: Error | null): void {
    this.session?.bridge?.stop()
    this.session = null
    this.stateValue = 'idle'
    this.options.onProgress?.(null)
    this.options.onEnd?.(error)
  }
}

function wait(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, Math.max(0, ms)))
}
