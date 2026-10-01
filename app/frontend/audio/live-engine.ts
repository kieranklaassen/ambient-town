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
//
// The synth track plays the app's sine core or any instrument in the device
// registry, and every channel (synth, each brush track, the input, the
// master) takes a chain of registry effects after the inserts listed above.

import {
  ParamLane,
  createEngine,
  createUtility,
  isNoteDevice,
  nodeDeviceParam,
  type AudioTrack,
  type Breakpoint,
  type Clip,
  type Engine,
  type EngineOptions,
  type GroupTrack,
  type InstrumentTrack,
  type LaneWriter,
  type LiveInputTrack,
  type LoadedSample,
  type NoteDevice,
  type Utility,
} from '@kieranklaassen/live-mix'
import {
  SAMPLE_DEVICE_IDS,
  createDattorroReverb,
  registerStockWasmDevices,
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
/** The app's own sine core: what the keys play until another instrument is picked. */
export const BUILT_IN_INSTRUMENT = 'sine'

/**
 * What a key press plays at when it carries no velocity (computer keys, the
 * on-screen keyboard). The sine core takes the gain as amplitude; a library
 * instrument takes it as velocity and leaves headroom for chords.
 */
export const SINE_KEY_GAIN = 0.4
export const INSTRUMENT_KEY_GAIN = 0.8

/**
 * How long a swapped-out instrument stays in the graph, so the release of the
 * notes it was holding is heard instead of cut.
 */
export const INSTRUMENT_TAIL_MS = 10_000
/** The sine core's release is 0.4 s; after this it leaves the instrument strip for the master. */
export const SINE_TAIL_MS = 1_000
/** A brush track's first insert is its level-automation trim; device chains start after it. */
export const BRUSH_PINNED_INSERTS = 1
/** The master's first insert is the plate the Reverb panel and the MIDI map drive. */
export const MASTER_PINNED_INSERTS = 1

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

/**
 * What the library's engine is made with. A bounce makes a second engine with
 * the same options on an offline context, so the file is the mix that plays.
 */
export const LIVE_ENGINE_OPTIONS = {
  master: { gain: DEFAULT_MASTER_GAIN, meter: true },
  samples: { peaks: true, analysis: true },
  loop: { enabled: true, lengthSec: LOOP_LENGTH_SEC },
  tickMs: SCHEDULE_TICK_MS,
} as const satisfies Omit<EngineOptions, 'context'>

export function brushTrackName(sampleId: number): string {
  return `brush-${sampleId}`
}

export type ReverbParam = 'mix' | 'decay' | 'damping' | 'predelayMs'

/** Device-loading overrides (tests pass compiled modules and a mock node factory). */
export interface LiveEngineDeviceOptions {
  instrument?: WasmDeviceOptions<InstrumentParams>
  plate?: Parameters<typeof createDattorroReverb>[1]
  /** Registry ids of the instruments that play the brush (default: the library's sample devices). */
  sampleInstruments?: ReadonlySet<string>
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
  private instrumentIdValue = BUILT_IN_INSTRUMENT
  // Bumped by every instrument pick so a slower, older pick cannot land last.
  private instrumentPick = 0
  private instrumentSampleId: number | null = null
  // Swapped-out instruments still ringing through the strip, each with the timer that retires it.
  private readonly retiring = new Map<NoteDevice, ReturnType<typeof setTimeout>>()
  // Whether the sine core feeds the master directly, as it does while off the track.
  private sineOnMaster = false
  private sampleInstruments: ReadonlySet<string> = SAMPLE_DEVICE_IDS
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
    return LiveEngine.build(createEngine({ context, ...LIVE_ENGINE_OPTIONS }), devices)
  }

  /**
   * Builds the graph on an engine that already exists. A bounce hands in one
   * the library made on an offline context, which has no `close`; the caller
   * disposes that engine itself.
   */
  static async build(engine: Engine, devices: LiveEngineDeviceOptions = {}): Promise<LiveEngine> {
    const context = engine.context as AudioContext
    const [instrument, plate] = await Promise.all([
      createInstrument(context, devices.instrument),
      createDattorroReverb(context, devices.plate),
    ])
    registerStockWasmDevices(engine.devices)
    const synth = engine.addInstrumentTrack('synth', { device: instrument })
    engine.master.addInsert(plate)
    const clips = engine.addGroup('clips')
    const input = engine.addLiveInputTrack('input')

    const live = new LiveEngine(context, engine, synth, clips, input, plate, instrument)
    if (devices.sampleInstruments) live.sampleInstruments = devices.sampleInstruments
    return live
  }

  noteOn(noteId: number, frequency: number, gain = 0.5): void {
    this.synth.noteOn(noteId, frequency, gain)
  }

  noteOff(noteId: number): void {
    this.synth.noteOff(noteId)
  }

  // Instrument ---------------------------------------------------------------

  /** What the keys play: `BUILT_IN_INSTRUMENT` or a registry device id. */
  get instrumentId(): string {
    return this.instrumentIdValue
  }

  /** The gain for a key press without velocity, for the current instrument. */
  get keyGain(): number {
    return this.instrumentIdValue === BUILT_IN_INSTRUMENT ? SINE_KEY_GAIN : INSTRUMENT_KEY_GAIN
  }

  /**
   * Put another instrument on the synth track; its level, pan and effects
   * stay. The sine core is never disposed: off the track it feeds the master
   * directly so sample audition, which runs through it, keeps sounding.
   * Resolves true when this call swapped the instrument, false when it was
   * the one already playing or a later pick took over.
   */
  async setInstrument(id: string): Promise<boolean> {
    const pick = ++this.instrumentPick
    if (id === this.instrumentIdValue) return false
    const builtIn = id === BUILT_IN_INSTRUMENT
    const next = builtIn ? this.instrument : await this.engine.devices.create(id, this.context)
    // A later pick was made while this one loaded: that one decides.
    if (pick !== this.instrumentPick) {
      if (!builtIn) next.dispose()
      return false
    }
    if (!isNoteDevice(next)) {
      next.dispose()
      throw new Error(`"${id}" is not an instrument`)
    }
    if (builtIn) this.reclaimSine()
    this.retire(this.synth.setDevice(next))
    this.instrumentIdValue = id
    this.feedInstrument()
    return true
  }

  /**
   * The track leaves a swapped-out instrument wired so its release rings out.
   * Once the tail has gone a registry instrument is disposed; the sine core,
   * which also plays sample audition, moves to the master instead.
   */
  private retire(device: NoteDevice): void {
    const sine = device === this.instrument
    const timer = setTimeout(
      () => {
        this.retiring.delete(device)
        if (!sine) {
          device.dispose()
          return
        }
        device.output.disconnect()
        device.output.connect(this.engine.master.input)
        this.sineOnMaster = true
      },
      sine ? SINE_TAIL_MS : INSTRUMENT_TAIL_MS,
    )
    this.retiring.set(device, timer)
  }

  /** The sine core is going back on the track: stop its move to the master, or undo it. */
  private reclaimSine(): void {
    clearTimeout(this.retiring.get(this.instrument))
    this.retiring.delete(this.instrument)
    if (!this.sineOnMaster) return
    this.instrument.output.disconnect(this.engine.master.input)
    this.sineOnMaster = false
  }

  /** The sound a sample instrument (granular synth, sampler) plays: the app points it at the brush. */
  setInstrumentSample(sampleId: number | null): void {
    if (sampleId === this.instrumentSampleId) return
    this.instrumentSampleId = sampleId
    this.feedInstrument()
  }

  /** Call when a sample finishes decoding: the instrument may have been waiting for it. */
  private feedInstrument(): void {
    if (this.instrumentSampleId === null || !this.sampleInstruments.has(this.instrumentIdValue)) return
    const loaded = this.sample(this.instrumentSampleId)
    const device = this.synth.device as NoteDevice & {
      loadSample?: (channels: readonly Float32Array[], sampleRate: number) => void
    }
    if (!loaded || !device.loadSample) return
    const buffer = loaded.buffer
    const channels = Array.from({ length: Math.min(2, buffer.numberOfChannels) }, (_, index) =>
      buffer.getChannelData(index),
    )
    device.loadSample(channels, buffer.sampleRate)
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
    // The effects added to the sound in the device strip go with its track.
    const effects = channel.track.strip.inserts.filter((device) => device !== channel.trim)
    this.clips.remove(channel.track)
    this.engine.removeTrack(channel.track.name)
    channel.trim.dispose()
    for (const device of effects) device.dispose()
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
  async loadSample(sampleId: number, encoded: ArrayBuffer): Promise<LoadedSample> {
    const loaded = await this.engine.samples.load(String(sampleId), encoded)
    if (sampleId === this.instrumentSampleId) this.feedInstrument()
    return loaded
  }

  sample(sampleId: number): LoadedSample | undefined {
    return this.engine.samples.get(String(sampleId))
  }

  forgetSample(sampleId: number): void {
    this.removeBrushTrack(sampleId)
    this.engine.samples.forget(String(sampleId))
    if (this.voiceSampleId === sampleId) this.voiceSampleId = null
    if (this.instrumentSampleId === sampleId) this.instrumentSampleId = null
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
    for (const [device, timer] of this.retiring) {
      clearTimeout(timer)
      if (device !== this.instrument) device.dispose()
    }
    this.retiring.clear()
    this.engine.dispose()
    await this.context.close()
  }
}

