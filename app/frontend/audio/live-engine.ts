// Main-thread wrapper around the live-mix engine for the workstation page.
//
// Boundary rule (plan KTD-8 / R16): this module owns the whole audio stack
// and imports nothing from Inertia, pages, or server-derived state. The UI
// calls methods; nothing here reads props.
//
// Signal flow:
//   synth (InstrumentTrack) ──────────────────────┐
//   brush tracks (one AudioTrack per sample,      │
//     each with a level-automation insert)        │
//     → clips (GroupTrack) ───────────────────────┼→ master fader (0.8) → Dattorro plate → meter → destination
//   live input (LiveInputTrack) ──────────────────┘  (getUserMedia, monitoring through the same mix)

import {
  ParamLane,
  createEngine,
  createUtility,
  nodeDeviceParam,
  type AudioTrack,
  type Breakpoint,
  type Clip,
  type Engine,
  type GroupTrack,
  type InstrumentTrack,
  type LaneWriter,
  type LiveInputTrack,
  type LoadedSample,
  type Utility,
} from '@kieranklaassen/live-mix'
import {
  createDattorroReverb,
  type DattorroReverb,
  type WasmDeviceOptions,
} from '@kieranklaassen/live-mix/dsp'

import {
  createInstrument,
  loadSampleIntoInstrument,
  playInstrumentSample,
  stopInstrumentSample,
  type InstrumentDevice,
  type InstrumentParams,
} from './instrument'
import { describeContextLatency, type ContextLatency } from './latency'
import {
  measureRoundTrip,
  type MeasureRoundTripOptions,
  type RoundTripMeasurement,
} from './latency-probe'

export type { LoadedSample }

/** The loop the timeline paints onto, in seconds. */
export const LOOP_LENGTH_SEC = 32
/** How far ahead of the audio clock clip starts are handed to the graph. */
export const SCHEDULE_LOOKAHEAD_SEC = 0.2
export const SCHEDULE_TICK_MS = 40
export const DEFAULT_MASTER_GAIN = 0.8

/**
 * Microphone/instrument capture for monitoring: the browser's voice processing
 * would colour and delay an instrument, so it is off; the context's
 * `interactive` hint asks for the smallest output buffer the device allows.
 */
export const LIVE_INPUT_CONSTRAINTS: MediaStreamConstraints = {
  audio: { echoCancellation: false, noiseSuppression: false, autoGainControl: false },
  video: false,
}

/**
 * What one sample's strokes play through: its own track, so it can be muted,
 * soloed and levelled on its own, with a gain insert the strokes' level
 * automation writes to (the track fader stays the mixer's).
 */
export interface BrushTrack {
  sampleId: number
  track: AudioTrack
  automation: ParamLane
}

interface BrushChannel extends BrushTrack {
  trim: Utility
  writer: LaneWriter
}

/** One sample's part of the arrangement: its clips and its level lane in dB. */
export interface BrushArrangement {
  sampleId: number
  clips: readonly Clip[]
  automation: readonly Breakpoint[]
}

export function brushTrackName(sampleId: number): string {
  return `brush-${sampleId}`
}

export type ReverbParam = 'mix' | 'decay' | 'damping' | 'predelayMs'

/** Device-loading overrides (tests pass compiled modules and a mock node factory). */
export interface LiveEngineDeviceOptions {
  instrument?: WasmDeviceOptions<InstrumentParams>
  plate?: Parameters<typeof createDattorroReverb>[1]
}

export class LiveEngine {
  readonly context: AudioContext
  readonly engine: Engine
  readonly synth: InstrumentTrack
  /** The bus every brush track feeds: one level and pan for all painted sound. */
  readonly clips: GroupTrack
  /** Live input (mic/instrument); node-free until a stream is attached. */
  readonly input: LiveInputTrack
  readonly plate: DattorroReverb
  private readonly instrument: InstrumentDevice
  // Which sample currently occupies the core's single audition voice.
  private voiceSampleId: number | null = null
  private inputStream: MediaStream | null = null
  private readonly brushes = new Map<number, BrushChannel>()

  private constructor(
    context: AudioContext,
    engine: Engine,
    synth: InstrumentTrack,
    clips: GroupTrack,
    input: LiveInputTrack,
    plate: DattorroReverb,
    instrument: InstrumentDevice,
  ) {
    this.context = context
    this.engine = engine
    this.synth = synth
    this.clips = clips
    this.input = input
    this.plate = plate
    this.instrument = instrument
  }

  // Must be called from a user gesture so the AudioContext can start.
  static async start(): Promise<LiveEngine> {
    const context = new AudioContext({ latencyHint: 'interactive' })
    await context.resume()
    return LiveEngine.create(context)
  }

  /** Builds the graph on an existing context (what `start` does after creating one). */
  static async create(
    context: AudioContext,
    devices: LiveEngineDeviceOptions = {},
  ): Promise<LiveEngine> {
    const engine = createEngine({
      context,
      master: { gain: DEFAULT_MASTER_GAIN, meter: true },
      samples: { peaks: true, analysis: true },
      loop: { enabled: true, lengthSec: LOOP_LENGTH_SEC },
      tickMs: SCHEDULE_TICK_MS,
    })
    const [instrument, plate] = await Promise.all([
      createInstrument(context, devices.instrument),
      createDattorroReverb(context, devices.plate),
    ])
    const synth = engine.addInstrumentTrack('synth', { device: instrument })
    engine.master.addInsert(plate)
    const clips = engine.addGroup('clips')
    const input = engine.addLiveInputTrack('input')

    return new LiveEngine(context, engine, synth, clips, input, plate, instrument)
  }

  noteOn(noteId: number, frequency: number, gain = 0.5): void {
    this.synth.noteOn(noteId, frequency, gain)
  }

  noteOff(noteId: number): void {
    this.synth.noteOff(noteId)
  }

  setReverbParam(param: ReverbParam, value: number): void {
    this.plate.setParam(param, value)
  }

  setMasterGain(value: number): void {
    this.engine.master.setLevel(value)
  }

  // Brush tracks -------------------------------------------------------------

  /** The track a sample's strokes play through, made the first time it is asked for. */
  brushTrack(sampleId: number): BrushTrack {
    const existing = this.brushes.get(sampleId)
    if (existing) return existing
    const track = this.engine.addAudioTrack(brushTrackName(sampleId), {
      lookaheadSec: SCHEDULE_LOOKAHEAD_SEC,
    })
    this.clips.add(track)
    const trim = createUtility(this.context)
    track.strip.addInsert(trim)
    const automation = new ParamLane({ min: -60, max: 12, defaultValue: 0 })
    const writer = this.engine.automation.add(automation, nodeDeviceParam(trim, 'gainDb'))
    const channel: BrushChannel = { sampleId, track, automation, trim, writer }
    this.brushes.set(sampleId, channel)
    return channel
  }

  /** Every brush track, in the order the samples were first painted. */
  brushTracks(): BrushTrack[] {
    return [...this.brushes.values()]
  }

  removeBrushTrack(sampleId: number): void {
    const channel = this.brushes.get(sampleId)
    if (!channel) return
    this.brushes.delete(sampleId)
    this.engine.automation.remove(channel.writer)
    this.clips.remove(channel.track)
    this.engine.removeTrack(channel.track.name)
    channel.trim.dispose()
  }

  /**
   * Hand the engine the whole arrangement. Samples in it get a track if they
   * have none; tracks of samples no longer in it play nothing but stay, so a
   * mixer setting survives taking the last stroke off and painting again.
   */
  setArrangement(arrangement: readonly BrushArrangement[]): void {
    const present = new Set<number>()
    for (const part of arrangement) {
      present.add(part.sampleId)
      const channel = this.brushTrack(part.sampleId)
      channel.track.clips.set([...part.clips])
      channel.automation.replace(part.automation)
    }
    for (const channel of this.brushes.values()) {
      if (present.has(channel.sampleId)) continue
      channel.track.clips.set([])
      channel.automation.clear()
    }
  }

  // Live input ---------------------------------------------------------------

  /** Route a captured stream into the mix; a second call replaces the first. */
  enableLiveInput(stream: MediaStream): void {
    this.stopInputStream()
    this.inputStream = stream
    this.input.attach(stream)
  }

  /** Unwire the live input and release the capture device. */
  disableLiveInput(): void {
    this.input.detach()
    this.stopInputStream()
  }

  get liveInputEnabled(): boolean {
    return this.input.source !== null
  }

  /** Hear the input or not; the strip's gate ramps, so no clicks. */
  setLiveInputMonitor(enabled: boolean): void {
    this.input.strip.setMute(!enabled)
  }

  get liveInputMonitor(): boolean {
    return !this.input.strip.mute
  }

  /** What the context reports about its own buffering. */
  latency(): ContextLatency {
    return describeContextLatency(this.context)
  }

  /**
   * Play a chirp and time its return through the live input (speakers → mic
   * or a loopback cable). Requires an enabled input.
   */
  measureRoundTripLatency(
    options: Omit<MeasureRoundTripOptions, 'context' | 'input'> = {},
  ): Promise<RoundTripMeasurement> {
    const source = this.input.source
    if (!source) return Promise.reject(new Error('Enable the live input before measuring'))
    return measureRoundTrip({ context: this.context, input: source, ...options })
  }

  private stopInputStream(): void {
    const stream = this.inputStream
    if (!stream) return
    this.inputStream = null
    for (const track of stream.getTracks()) track.stop()
  }

  // Decodes an audio file with the browser's decoder and keeps the result:
  // the peaks draw the clip, the buffer feeds clip playback, and the raw PCM
  // is what the codec-free core receives when auditioned. Decoding runs on
  // the engine's context so the PCM is already at the core's sample rate.
  loadSample(sampleId: number, encoded: ArrayBuffer): Promise<LoadedSample> {
    return this.engine.samples.load(String(sampleId), encoded)
  }

  sample(sampleId: number): LoadedSample | undefined {
    return this.engine.samples.get(String(sampleId))
  }

  forgetSample(sampleId: number): void {
    this.removeBrushTrack(sampleId)
    this.engine.samples.forget(String(sampleId))
    if (this.voiceSampleId === sampleId) this.voiceSampleId = null
  }

  /** Auditions a loaded sample through the core's single sample voice. */
  playSample(sampleId: number): void {
    const loaded = this.sample(sampleId)
    if (!loaded) return
    if (this.voiceSampleId !== sampleId) {
      loadSampleIntoInstrument(this.instrument, loaded.buffer)
      this.voiceSampleId = sampleId
    }
    playInstrumentSample(this.instrument)
  }

  stopSample(): void {
    stopInstrumentSample(this.instrument)
  }

  /** Clock the timeline schedules against. */
  get currentTime(): number {
    return this.context.currentTime
  }

  /** Peak level of the current output window, 0..1 — the UI meter's signal. */
  outputLevel(): number {
    return this.engine.master.level()
  }

  async close(): Promise<void> {
    this.stopInputStream()
    this.engine.dispose()
    await this.context.close()
  }
}

