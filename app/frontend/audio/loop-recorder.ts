// Records the live input in time with the loop, the way a looper does: what
// is played goes down on the timeline where it was played, and each pass of
// the loop becomes a layer the next pass is played over.
//
//   record ──→ layer 0 ──┬─ the loop comes round ─→ layer 1 ──┬─→ … ──→ stop
//                        └→ handed over, plays from here on    └→ handed over
//
// Record is a switch that stays on until it is pressed again or the transport
// stops. Moving the playhead under a recording (a jump to a marker, a change
// of the loop or the tempo, a nudge that keeps the field in step with a Link
// session) ends the layer in hand where the playhead left, and the recording
// carries on from where the playhead is now. The capture runs on underneath,
// so the two layers are cut on one frame and nothing that came in is lost
// between them. A layer cut by a change of tempo lands on the beat it was
// played on, which by then is another second.
//
// This class owns the timing. It watches the transport and the scheduler's
// clock, cuts the capture where a pass ends (`take-session.ts`), and hands
// each layer over as audio with its place on the timeline. Keeping the take,
// giving it a sound and laying its stroke on the field is the page's work.
//
// A layer that starts at the top of the loop has to sound again the moment
// the loop comes round, before its last notes have even reached the main
// thread, and a stroke laid on the field after its start has passed stays
// silent until the loop next brings it round. So just before the pass ends,
// the head of the layer is scheduled as a stand-in (a `TakeBridge`) at exactly
// the time its stroke would have started. When the whole layer has arrived,
// `TakeBridge.continueWith` schedules the rest of it behind the head, and the
// stand-in plays the layer's first repetition. The stroke plays every one
// after that.
//
// The stand-in plays through whatever its `StandInOutput` starts it in. The
// engine starts it as a voice of a track, with the level and place its
// stroke's clip will have, so on a field with depth the first repetition
// sounds where every later one does.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import type { PlanarAudio, VoicePlace, WaveformPeaks } from '@kieranklaassen/live-mix'

import type { TakeChunk, TakeRecorder } from './take-recorder'
import { compactTake } from './take-store'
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
/** The most of a layer a stand-in's head holds: the rest has this long to arrive and take over. */
export const BRIDGE_MAX_SEC = 8
/** A stand-in that has to start late fades in over this, so it does not click. */
export const BRIDGE_FADE_IN_SEC = 0.003
/** How far ahead a late stand-in is set to join, so its fade is in place before its first frame. */
export const BRIDGE_LATE_LEAD_SEC = 0.01
/** The crossfade from a stand-in's head to the rest of its layer: `setTargetAtTime`'s time constant. */
export const HANDOVER_TIME_CONSTANT_SEC = 0.004
/** How far ahead of the audio clock that crossfade is set, so both sides are scheduled, not late. */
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

/** The level and place of a stroke's clip, as far as the clip names them. */
export type StandInPlace = Partial<VoicePlace>

/** One half of a stand-in as it plays: what it is faded on and stopped by. A track's voice is one. */
export interface StandInVoice {
  readonly source: Pick<AudioScheduledSourceNode, 'stop'>
  readonly gain: Pick<GainNode, 'gain'>
  /** Moves it to another place while it sounds, when it plays somewhere that has places. */
  place?(to: StandInPlace): void
}

/**
 * Where a stand-in plays. Starts `buffer` at `when` on the audio clock (now
 * or later), `offsetSec` in, for `durationSec`, at full level; null when
 * nothing could be started.
 */
export type StandInOutput = (
  buffer: AudioBuffer,
  when: number,
  offsetSec: number,
  durationSec: number,
) => StandInVoice | null

/** A stand-in played straight into `destination`, with nothing in between. */
export function plainStandIn(context: BaseAudioContext, destination: AudioNode): StandInOutput {
  return (buffer, when, offsetSec, durationSec) => {
    const source = context.createBufferSource()
    const gain = context.createGain()
    source.buffer = buffer
    source.connect(gain)
    gain.connect(destination)
    source.onended = () => gain.disconnect()
    source.start(when, offsetSec, durationSec)
    return { source, gain }
  }
}

/**
 * A layer playing in place of the stroke that cannot yet: first its head,
 * from audio that was in hand before the loop came round, then the rest of
 * it. It starts on the frame the stroke would have, so what is heard is the
 * layer exactly where it was played.
 */
export class TakeBridge {
  /** Audio-clock time the layer's first frame belongs at, on a whole frame. */
  readonly startsAt: number
  private readonly context: BaseAudioContext
  private readonly head: StandInVoice | null
  private readonly headSec: number
  private tail: StandInVoice | null = null
  private endsAtValue: number
  private stopped = false

  constructor(context: BaseAudioContext, output: StandInOutput, head: PlanarAudio, startsAt: number) {
    this.context = context
    // Both halves of the stand-in start on whole frames, so they stay in step to the sample.
    this.startsAt = onFrame(startsAt, context.sampleRate)
    const frames = head.channels[0]?.length ?? 0
    this.headSec = frames / head.sampleRate
    this.endsAtValue = this.startsAt + this.headSec
    const now = context.currentTime
    // On time it starts on its own frame. Late, it joins a moment from now, so
    // the fade below is in place before the first frame it plays.
    const when =
      this.startsAt >= now ? this.startsAt : onFrame(now + BRIDGE_LATE_LEAD_SEC, context.sampleRate)
    const late = when - this.startsAt
    if (frames === 0 || late >= this.headSec) {
      this.head = null
      return
    }
    const buffer = context.createBuffer(head.channels.length, frames, head.sampleRate)
    head.channels.forEach((channel, index) => buffer.getChannelData(index).set(channel))
    const voice = output(buffer, when, late, this.headSec - late)
    if (voice && late > 0) {
      const level = voice.gain.gain
      level.cancelScheduledValues(0)
      level.value = 0
      level.setValueAtTime(0, when)
      level.linearRampToValueAtTime(1, when + BRIDGE_FADE_IN_SEC)
    }
    this.head = voice
  }

  /** Audio-clock time the stand-in runs out. */
  get endsAt(): number {
    return this.endsAtValue
  }

  /** True while the stand-in has sound left at `at`. */
  playingAt(at: number): boolean {
    return (this.head !== null || this.tail !== null) && at < this.endsAtValue
  }

  /**
   * Plays the rest of the layer behind the head: `buffer` is the whole layer,
   * `durationSec` how much of it there is. The rest comes in a little ahead
   * of now, already in step, and the head falls away under it at the same
   * moment and rate, so the two always sum to the layer itself. A head that
   * has not started is left out and the layer plays from its top. Nothing
   * happens when the head already holds the whole layer, or once the stand-in
   * has been stopped: the playhead has left, and the rest has nowhere to play.
   */
  continueWith(buffer: AudioBuffer, output: StandInOutput, durationSec: number): void {
    if (this.stopped || this.tail) return
    if (durationSec <= this.headSec + 1 / this.context.sampleRate) return
    const { context } = this
    const at = onFrame(
      Math.max(context.currentTime + HANDOVER_LEAD_SEC, this.startsAt),
      context.sampleRate,
    )
    const into = at - this.startsAt
    if (into >= durationSec) return
    const rest = output(buffer, at, into, durationSec - into)
    if (!rest) return
    const head = this.head
    if (head && into > 0 && at < this.startsAt + this.headSec) {
      // Silent from the outset, not from an event at `at`: that can take hold
      // a frame after the source starts, and one frame at full level is a click.
      const level = rest.gain.gain
      level.cancelScheduledValues(0)
      level.value = 0
      level.setTargetAtTime(1, at, HANDOVER_TIME_CONSTANT_SEC)
      this.fadeOut(head, at)
    } else if (head) {
      // Not begun, or already run out: the rest plays alone.
      this.fadeOut(head, context.currentTime)
    }
    this.tail = rest
    this.endsAtValue = this.startsAt + durationSec
  }

  /** Moves what is sounding to where its stroke now sits: the stroke was dragged, or the depth changed. */
  place(to: StandInPlace): void {
    this.head?.place?.(to)
    this.tail?.place?.(to)
  }

  /** Stop now, without a click: the stroke is gone, or the playhead has left. */
  stop(): void {
    this.stopped = true
    const now = this.context.currentTime
    if (this.head) this.fadeOut(this.head, now)
    if (this.tail) this.fadeOut(this.tail, now)
    this.endsAtValue = Math.min(this.endsAtValue, now)
  }

  /** Approaches silence from `at`, then stops the source. */
  private fadeOut({ source, gain }: StandInVoice, at: number): void {
    gain.gain.cancelScheduledValues(at)
    gain.gain.setTargetAtTime(0, at, HANDOVER_TIME_CONSTANT_SEC)
    try {
      source.stop(at + HANDOVER_TIME_CONSTANT_SEC * 12)
    } catch {
      // A head is stopped twice when the stand-in is stopped after the
      // handover. The standard lets the later call win; a source that
      // refuses it is silent by then anyway, and what is left to stop after
      // it must still be stopped.
    }
  }
}

/** The whole frame nearest `time` on the audio clock. */
function onFrame(time: number, sampleRate: number): number {
  return Math.round(time * sampleRate) / sampleRate
}

/** A finished layer: its audio, and where it goes. */
export interface RecordedLayer {
  layer: TakeLayer
  audio: PlanarAudio
  /** Playing this layer's head already, because its stroke would be late; `continueWith` gives it the rest. */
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
  /**
   * Where the stand-in for the layer a pass records plays: beside the
   * strokes, as that layer's stroke will sound. `startSec` is where the layer
   * starts on the timeline.
   */
  bridgeOutput: (pass: number, startSec: number) => StandInOutput
  /**
   * Called as a recording begins, before it reads where the transport is: a
   * recording counts the timeline off the audio clock, so a transport that
   * can run at another speed is put back to the clock's here.
   */
  steady?: () => void
  /**
   * How long a beat is on the timeline right now. A layer is handed over where
   * its beat is when it is handed over: the tempo can have changed since it
   * was played. Left out, the timeline's seconds are taken to stay as they are.
   */
  beatSec?: () => number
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
  /** How long a beat was when the recording began: the tempo `clock` counts in. */
  beatSec: number | null
  /** Where the layer being recorded starts. */
  cutFrame: number
  pass: number
  peaks: LivePeaks
  bridge: TakeBridge | null
  /** The pass a stand-in was last looked at for, so it is decided once per pass. */
  bridgedPass: number
  cutting: boolean
  /** The playhead was moved or stopped while the recording was ending: its last layer gets no stand-in. */
  left: boolean
}

export class LoopRecorder {
  private readonly options: LoopRecorderOptions
  private readonly sampleRate: number
  private session: Session | null = null
  private stateValue: LoopRecorderState = 'idle'
  // Record is on: a recording the playhead was moved under starts again where the playhead is.
  private wanted = false
  // A pass is told of by a number no earlier pass had, through every such start.
  private passBase = 0
  private passHigh = -1
  // Stand-ins handed over with their layers, until they have run out.
  private readonly bridges = new Set<TakeBridge>()
  private readonly unsubscribe: (() => void)[]

  constructor(options: LoopRecorderOptions) {
    this.options = options
    this.sampleRate = options.context.sampleRate
    this.unsubscribe = [
      options.ticker.onTick(() => this.tick()),
      options.recorder.onChunk((chunk) => this.heard(chunk)),
      // A layer follows one run of the transport. Anything that moves the
      // playhead or changes the loop ends it where the transport was, and a
      // stand-in set for a time the playhead will no longer reach is stopped.
      // The recording itself goes on while the transport still plays (`end`).
      options.transport.onChange((change) => {
        // A change of speed moves nothing; `steady` keeps one from happening under a recording.
        if (change.reason === 'start' || change.reason === 'rate') return
        for (const bridge of this.bridges) bridge.stop()
        this.bridges.clear()
        // Including the one this pass set, which has not been handed over yet.
        const session = this.session
        if (session) {
          session.bridge?.stop()
          session.bridge = null
          // A recording already ending was told the transport plays on: it has not.
          session.left = true
        }
        // A stop ends the recording for good, as a press on Record does: only a move under a
        // transport that plays on is carried on from. Started again while the layer in hand is
        // still arriving, the transport would otherwise look as if it had never stopped.
        if (options.transport.state !== 'playing') this.wanted = false
        if (this.stateValue === 'recording') void this.finish(false)
      }),
    ]
  }

  get state(): LoopRecorderState {
    return this.stateValue
  }

  /** Begin recording from now. The transport has to be playing; false when it is not, or one is running. */
  start(): boolean {
    if (!this.begin()) return false
    this.wanted = true
    return true
  }

  /**
   * Begins a layer where the playhead is. `from` is the frame the layer before
   * it was cut on, when the capture ran on from that one into this.
   */
  private begin(from: number | null = null): boolean {
    const { context, transport, recorder } = this.options
    if (this.stateValue !== 'idle' || transport.state !== 'playing') return false
    // Before the anchor is read: a change of speed pins a new one.
    this.options.steady?.()
    const anchor = transport.anchor
    if (!anchor) return false
    const clock: TakeClock = {
      contextTime: anchor.contextTime,
      positionSec: anchor.positionSec,
      loop: { enabled: transport.loop.enabled, lengthSec: transport.loop.lengthSec },
    }
    const latencySec = Math.max(0, this.options.latencySec())
    const cutFrame = firstTakeFrame(
      from ?? Math.ceil(context.currentTime * this.sampleRate),
      this.sampleRate,
      clock,
      latencySec,
    )
    const peaks = new LivePeaks(this.sampleRate)
    if (from === null) {
      recorder.start()
    } else {
      // What has arrived since the cut is the start of this layer's drawing.
      const tail = recorder.slice(cutFrame, Math.max(cutFrame, recorder.endFrame))
      peaks.add(tail, 0, tail[0]?.length ?? 0)
      recorder.release(Math.min(cutFrame, recorder.endFrame))
    }
    this.session = {
      clock,
      latencySec,
      beatSec: this.beatSec(),
      cutFrame,
      pass: passOf(cutFrame, this.sampleRate, clock, latencySec),
      peaks,
      bridge: null,
      bridgedPass: -1,
      cutting: false,
      left: false,
    }
    this.stateValue = 'recording'
    this.progress()
    return true
  }

  /** How long a beat is now, when the timeline was told of. */
  private beatSec(): number | null {
    const beat = this.options.beatSec?.()
    return beat !== undefined && Number.isFinite(beat) && beat > 0 ? beat : null
  }

  /** Where a layer starts on the timeline as it is now: on the beat it was played on. */
  private placed(session: Session, layer: TakeLayer): TakeLayer {
    const now = this.beatSec()
    if (now === null || session.beatSec === null || now === session.beatSec) return layer
    return { ...layer, startSec: layer.startSec * (now / session.beatSec) }
  }

  /**
   * End the recording here; what was played up to now is its last layer. The
   * transport plays on. Pressed while a layer the playhead was moved under is
   * still being handed over, the recording ends with that layer.
   */
  stop(): Promise<void> {
    this.wanted = false
    return this.finish(true)
  }

  /**
   * What the recorder listens to has changed under a recording: the layer in
   * hand ends on this frame and the recording carries on with the next, as it
   * does when the playhead is moved, so each layer holds one thing and is
   * placed by that thing's own delay (`latencySec` is read again). Nothing
   * that arrives from here on is the first thing's, so its round trip is not
   * waited out. The layer that ends has no stand-in: it sounds from when the
   * loop next brings it round.
   */
  retake(): void {
    if (this.stateValue === 'recording') void this.finish(false, true)
  }

  dispose(): void {
    this.wanted = false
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
        if (startSec < BRIDGE_NEEDED_SEC) session.bridge = this.bridge(session, startSec, wrapAt + startSec)
      }
      if (!session.cutting && context.currentTime * this.sampleRate >= passEnd) {
        session.cutting = true
        recorder
          .flush()
          .then(() => this.cut(session))
          // A flush that gives up after its recording has ended is not the next one's failure.
          .catch((error: unknown) => {
            if (this.session === session) this.fail(error)
          })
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

  /** The head of the layer being recorded, which starts `startSec` into the loop, set to play from `startsAt` on the audio clock. */
  private bridge(session: Session, startSec: number, startsAt: number): TakeBridge | null {
    const { context, recorder, bridgeOutput } = this.options
    const to = Math.min(
      recorder.endFrame,
      session.cutFrame + Math.round(BRIDGE_MAX_SEC * this.sampleRate),
    )
    if (to <= session.cutFrame) return null
    // The head is set as its take will be held: on one channel when both sides are the same.
    const head = compactTake({ sampleRate: this.sampleRate, channels: recorder.slice(session.cutFrame, to) })
    return new TakeBridge(context, bridgeOutput(this.told(session.pass), startSec), head, startsAt)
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
    this.options.onLayer({
      layer: { ...this.placed(session, layer), pass: this.told(layer.pass) },
      audio,
      bridge,
      last,
    })
  }

  /**
   * The number a pass is told of by. A layer counts its passes from the pin
   * it was recorded under, so two layers either side of a move of the
   * playhead would both be pass 0: told of, each has a number of its own.
   */
  private told(pass: number): number {
    this.passHigh = Math.max(this.passHigh, pass)
    return this.passBase + pass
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
      pass: this.told(session.pass),
      startSec,
      durationSec: Math.min(room, session.peaks.recordedFrames / this.sampleRate),
      peaks: session.peaks.snapshot(),
    })
  }

  // Ending -------------------------------------------------------------------------

  /**
   * Ends the recording at this moment on the audio clock. `playingOn` says the
   * transport keeps running as it was, so the last layer may come round soon
   * enough to need a stand-in. `cut` ends it on the frame that arrives now, in
   * place of on what was played up to now: what is captured from here on is
   * something else (`retake`).
   */
  private async finish(playingOn: boolean, cut = false): Promise<void> {
    const session = this.session
    if (!session || this.stateValue !== 'recording') return
    this.stateValue = 'finishing'
    const { context, recorder } = this.options
    const { clock, latencySec } = session
    const endedAt = context.currentTime
    const wanted = Math.round((endedAt + (cut ? 0 : latencySec)) * this.sampleRate)
    if (!playingOn) {
      // The playhead will not come round to it.
      session.bridge?.stop()
      session.bridge = null
    }
    // The recording was ended while this waited: by a flush that failed, which has told of the
    // end, or by `dispose`. Nothing more is handed over for it and its end is not told again.
    const over = () => this.session !== session
    try {
      // What was played up to now is still on its way in.
      await (this.options.wait ?? wait)(cut ? 0 : latencySec * 1000)
      if (over()) return
      // Moved under a recording that is still on, the capture runs on: the
      // next layer begins on the frame this one ends on.
      let carries = this.carriesOn(!playingOn)
      if (carries) {
        await recorder.flush()
        if (over()) return
        // Record can have been pressed off while that was awaited.
        carries = this.carriesOn(true)
      }
      if (!carries) await recorder.stop()
      if (over()) return
      const to = Math.min(wanted, recorder.endFrame)
      const layers = takeLayers(session.cutFrame, to, this.sampleRate, clock, latencySec)
      layers.forEach((layer, index) => {
        const last = index === layers.length - 1
        if (last && playingOn && !session.left && !layer.wrapped && !session.bridge) {
          session.bridge = this.lastBridge(session, layer)
        }
        // With more to follow from where the playhead is, the layer is not the last.
        this.emit(session, layer, last && !carries)
      })
      this.end(null, carries ? Math.max(session.cutFrame, to) : null)
    } catch (error) {
      if (!over()) this.fail(error)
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
    const head = compactTake({
      sampleRate: this.sampleRate,
      channels: this.options.recorder.slice(layer.fromFrame, to),
    })
    return new TakeBridge(context, bridgeOutput(this.told(layer.pass), layer.startSec), head, nextStart)
  }

  private fail(error: unknown): void {
    if (this.options.recorder.recording) void this.options.recorder.stop().catch(() => {})
    this.end(error instanceof Error ? error : new Error(String(error)))
  }

  /** Whether a recording that was ended by a move of the playhead starts again: Record is still on, and the transport still plays. */
  private carriesOn(moved: boolean): boolean {
    return moved && this.wanted && this.options.transport.state === 'playing'
  }

  /** Ends the layer in hand. `carryFrom` is the frame it was cut on when the recording goes on from there. */
  private end(error: Error | null, carryFrom: number | null = null): void {
    this.session?.bridge?.stop()
    this.session = null
    this.stateValue = 'idle'
    // The passes told of so far keep their numbers.
    this.passBase += this.passHigh + 1
    this.passHigh = -1
    // Nothing is in hand any more: what was drawn of it has landed or was dropped.
    this.options.onProgress?.(null)
    // The playhead was moved and the transport plays on: so does the recording, from where the playhead is now.
    if (!error && carryFrom !== null && this.begin(carryFrom)) return
    // It did not: the capture that was left running for it stops here.
    if (this.options.recorder.recording) void this.options.recorder.stop().catch(() => {})
    this.wanted = false
    this.options.onEnd?.(error)
  }
}

function wait(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, Math.max(0, ms)))
}
