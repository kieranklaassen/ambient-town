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
// The live input can be recorded in time with the loop (`loop-recorder.ts`):
// a tap after its effects and level, or before them, feeds a capture worklet,
// and each pass of the loop comes back as a take for the field to lay down as
// a stroke. Its channels are shaped first (`input-format.ts`): a stereo pair
// as it is, or one input played from both sides.
//
// The synth track plays the app's sine core or any instrument in the device
// registry, and every channel (synth, each brush track, the input, the
// master) takes a chain of registry effects after the inserts listed above.
// In the desktop app the registry also holds the VST3 and Audio Unit plug-ins
// its plug-in host found: they are devices like the rest. An arrangement that
// uses a plug-in this machine cannot load keeps it as a stand-in that passes
// the sound through and holds on to its settings.
//
// The painted half of that graph is not built here. The clips group, the
// brush tracks, their clips, level lanes and effects, and the effects added
// to the master are declared in the arrangement's score document
// (`arrangement-score.ts`); the library's renderer keeps the graph in step
// with it, so an edit, an undo and a reload all reach the audio the same way.
// The synth, the plate and the live input are made by hand and stay outside
// the document.
//
// A preset is an instrument with its chain, loaded onto the synth track in
// one go, and a chain replaces a channel's effects: on a sound or the master
// that is an edit of the document, elsewhere it is done to the graph. A
// preview of either is rendered elsewhere and played straight into the
// master, beside the session.

import {
  Arbiter,
  AudioTrack,
  ScoreDocument,
  createEngine,
  MASTER_OWNER,
  createPatchEffects,
  findTrack,
  isNoteDevice,
  loadScore,
  patchDeviceParams,
  patchEffectOps,
  replaceInserts,
  serializeScore,
  validatePatch,
  type Device,
  type DeviceRegistry,
  type Engine,
  type EngineOptions,
  type GroupTrack,
  type InstrumentTrack,
  type LiveInputTrack,
  type LoadedSample,
  type NoteDevice,
  type ParamLane,
  type Patch,
  type PatchDevice,
  type PatchInsertHost,
  type PlanarAudio,
  type ScoreRenderer,
} from '@kieranklaassen/live-mix'
import { followNativeEdits, registerMissingNativeDevices } from '@kieranklaassen/live-mix/native'
import {
  SAMPLE_DEVICE_IDS,
  createDattorroReverb,
  registerStockWasmDevices,
  type DattorroReverb,
  type WasmDeviceOptions,
} from '@kieranklaassen/live-mix/dsp'

import {
  CLIPS_GROUP,
  LOOP_LENGTH_SEC,
  SCHEDULE_LOOKAHEAD_SEC,
  brushLaneId,
  brushTrackName,
  brushTracksOf,
  createArrangementScore,
  isArrangementScore,
  isRenderable,
  repairOps,
} from './arrangement-score'
import {
  createInstrument,
  loadSampleIntoInstrument,
  playInstrumentSample,
  stopInstrumentSample,
  type InstrumentDevice,
  type InstrumentParams,
} from './instrument'
import { InputFormat, type InputMode } from './input-format'
import { describeContextLatency, type ContextLatency } from './latency'
import {
  measureRoundTrip,
  type MeasureRoundTripOptions,
  type RoundTripMeasurement,
} from './latency-probe'
import {
  LoopRecorder,
  type LoopRecorderOptions,
  type StandInOutput,
  type StandInPlace,
  type TakeBridge,
} from './loop-recorder'
import type { InstrumentMessage, InstrumentReply } from './messages'
import { StrokeEdits } from './stroke-edits'
import { TakeRecorder, type TakeRecorderOptions } from './take-recorder'

export type { LoadedSample }
export { LOOP_LENGTH_SEC, SCHEDULE_LOOKAHEAD_SEC, brushTrackName }

export const SCHEDULE_TICK_MS = 40
/**
 * How long edits have to rest before the strokes they changed are entered
 * afresh under the playhead. A drag in flight changes a stroke many times a
 * second; it is heard where it comes to rest, not at every step on the way.
 */
export const REJOIN_SETTLE_MS = 60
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

/** How long the audio thread gets to answer `notesDelivered` before it counts as gone. */
export const SYNC_TIMEOUT_MS = 5_000

/** How fast a preview fades when it is stopped, so stopping does not click. */
export const PREVIEW_STOP_FADE_SEC = 0.03

/** The channels that take a chain of effects, as the device strip names them. */
export type EffectChannel = 'instrument' | 'sound' | 'input' | 'master'

/** Where a channel's effects live in the graph, and how many leading inserts the app keeps for itself. */
export interface EffectHost {
  host: PatchInsertHost & { onChange(listener: () => void): () => void }
  pinned: number
}

/**
 * How a preset landed: on a new instrument, on the one already playing, or
 * not at all because a later pick took over while it loaded.
 */
export type PresetLoad = 'swapped' | 'updated' | 'superseded'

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
 * The same capture from one named device, asking for a stereo pair: an audio
 * interface then hands over its first two inputs as left and right. A device
 * with one channel still opens; `InputFormat` plays it from both sides.
 */
export function liveInputConstraints(deviceId: string | null = null): MediaStreamConstraints {
  return {
    audio: {
      echoCancellation: false,
      noiseSuppression: false,
      autoGainControl: false,
      channelCount: { ideal: 2 },
      ...(deviceId ? { deviceId: { exact: deviceId } } : {}),
    },
    video: false,
  }
}

/** A stroke whose start is at least this far ahead is played by the scheduler without help. */
export const STROKE_LEAD_SEC = 0.25
/** How long after a stroke's start it can be added without being started this time round. */
export const STROKE_PASSED_SEC = 0.03
/** How long past its last sound, and the room that rang in, a stand-in's track is kept. */
const STAND_IN_TRACK_GRACE_SEC = 1

/** What a recording of the live input reports back; the engine supplies the rest of `LoopRecorderOptions`. */
export type LoopRecordingHandlers = Pick<
  LoopRecorderOptions,
  'latencySec' | 'onLayer' | 'onProgress' | 'onEnd'
> & {
  /**
   * The level and place the stroke of the layer a pass records will have, as
   * its clip will say them, so its stand-in sounds where the stroke will.
   * `startSec` is where the layer starts on the timeline. Left out, a
   * stand-in plays as a clip that names none.
   */
  placeOf?: (pass: number, startSec: number) => StandInPlace
}

/** A stand-in's place is its stroke's clip's: only these four fields are read. */
function standInPlace(place: StandInPlace): StandInPlace {
  const { gainDb, pan, lowpassHz, spaceDb } = place
  return {
    ...(gainDb !== undefined ? { gainDb } : {}),
    ...(pan !== undefined ? { pan } : {}),
    ...(lowpassHz !== undefined ? { lowpassHz } : {}),
    ...(spaceDb !== undefined ? { spaceDb } : {}),
  }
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

export type ReverbParam = 'mix' | 'decay' | 'damping' | 'predelayMs'

/** Device-loading overrides (tests pass compiled modules and a mock node factory). */
export interface LiveEngineDeviceOptions {
  instrument?: WasmDeviceOptions<InstrumentParams>
  plate?: Parameters<typeof createDattorroReverb>[1]
  /** Registry ids of the instruments that play the brush (default: the library's sample devices). */
  sampleInstruments?: ReadonlySet<string>
  /**
   * More devices for the engine's registry, added before the arrangement is
   * checked against it: the desktop app's hosted plug-ins (`plugin-host.ts`).
   */
  register?: (devices: DeviceRegistry) => void
}

export class LiveEngine {
  readonly context: AudioContext
  readonly engine: Engine
  /** The arrangement the engine follows: what is painted, saved and undone. */
  readonly document: ScoreDocument
  /** Keeps the graph in step with the document. */
  readonly renderer: ScoreRenderer
  /** In front of the document for the kit's faders, mutes and device chains, so they save and undo too. */
  readonly arbiter: Arbiter
  readonly synth: InstrumentTrack
  /** The bus every brush track feeds: one level and pan for all painted sound. */
  readonly clips: GroupTrack
  /**
   * The saved arrangement as text, when the engine could not render it and
   * started from an empty one instead. Null when what was handed in plays.
   */
  readonly unplayable: string | null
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
  // `notesDelivered` calls waiting for the sine core's answer, by the id each sent.
  private readonly syncs = new Map<
    number,
    { done: () => void; timer: ReturnType<typeof setTimeout> }
  >()
  private nextSync = 0
  // Whether the sine core feeds the master directly, as it does while off the track.
  private sineOnMaster = false
  private sampleInstruments: ReadonlySet<string> = SAMPLE_DEVICE_IDS
  private inputStream: MediaStream | null = null
  private inputFormat: InputFormat | null = null
  private inputModeValue: InputMode = 'stereo'
  private inputMeter: AnalyserNode | null = null
  private takeRecorder: TakeRecorder | null = null
  private loopRecorderValue: LoopRecorder | null = null
  // Takes are recorded after the input's effects and level unless asked for dry.
  private recordWetValue = true
  // Layers playing their first repetition in place of their strokes, by take;
  // `strokeId` once the stroke is on the field.
  private readonly standIns = new Map<number, { bridge: TakeBridge; strokeId: string | null }>()
  // Where stand-ins play: tracks of the engine's own, so a stand-in goes
  // through the nodes a clip does. One for layers whose take has no track yet,
  // and one in front of each take's track while its stand-in sounds.
  private standInHeads: AudioTrack | null = null
  private readonly standInTails = new Map<number, { track: AudioTrack; into: AudioNode; endsAt: number }>()
  private standInVoices = 0
  private readonly brushes = new Map<number, BrushTrack>()
  // Strokes an edit changed where a sounding voice cannot follow, by clip id
  // with the sound each plays, until they have been entered afresh.
  private readonly strokeEdits: StrokeEdits
  private readonly rejoinDue = new Map<string, number>()
  private rejoinTimer: ReturnType<typeof setTimeout> | null = null
  private readonly renderListeners = new Set<() => void>()
  private renderCountValue = 0
  private readonly stopFollowing: () => void
  // Bumped by every preset load so a slower, older load cannot land last.
  private presetLoad = 0
  // The same per channel, for chains put straight on the graph.
  private readonly chainLoads = new WeakMap<PatchInsertHost, number>()
  private preview: { source: AudioBufferSourceNode; gain: GainNode } | null = null
  private readonly stopFollowingPlugins: () => void
  private readonly stopFollowingTransport: () => void

  private constructor(
    context: AudioContext,
    engine: Engine,
    document: ScoreDocument,
    renderer: ScoreRenderer,
    unplayable: string | null,
    synth: InstrumentTrack,
    input: LiveInputTrack,
    plate: DattorroReverb,
    instrument: InstrumentDevice,
  ) {
    this.context = context
    this.engine = engine
    this.document = document
    this.renderer = renderer
    this.arbiter = new Arbiter(document, { renderer })
    this.unplayable = unplayable
    this.synth = synth
    this.clips = renderer.group(CLIPS_GROUP)
    this.input = input
    this.plate = plate
    this.instrument = instrument
    this.strokeEdits = new StrokeEdits(document.score)
    // Registered after the renderer's own listener, so by the time this one
    // asks, the render the change caused is already queued.
    this.stopFollowing = document.onChange(() => {
      this.noteStrokeEdits()
      void this.announceRender()
    })
    // Play and a jump both enter everything under the playhead as it now is:
    // edits from before them have nothing left to be entered for.
    this.stopFollowingTransport = engine.transport.onChange((change) => {
      if (change.reason === 'start' || change.reason === 'seek') this.forgetStrokeEdits()
    })
    // A knob turned in a plug-in's own window is an edit like any other: it
    // goes into the arrangement, so it is saved and can be undone.
    this.stopFollowingPlugins = followNativeEdits(document, renderer, {
      label: (plugin, param) => `${plugin}: ${param}`,
    })
    // Nothing else listens to the sine core's port.
    instrument.node.port.onmessage = (event: MessageEvent<InstrumentReply>) => {
      if (event.data.type !== 'synced') return
      this.syncs.get(event.data.id)?.done()
    }
  }

  /**
   * Opens the context the engine runs on and asks it to run. A browser that
   * holds audio until the page has been used leaves it suspended, and may
   * never settle that first `resume`: nothing waits on it. The graph is built
   * on a suspended context all the same, and a `resume` from a click or a key
   * press lets it sound.
   */
  static openContext(): AudioContext {
    const context = new AudioContext({ latencyHint: 'interactive' })
    void context.resume().catch(() => {
      // Refused or closed before it ran; a later gesture asks again.
    })
    return context
  }

  /** Builds the engine on a context of its own, or on one `openContext` made earlier. */
  static async start(
    document?: ScoreDocument,
    devices: LiveEngineDeviceOptions = {},
    context: AudioContext = LiveEngine.openContext(),
  ): Promise<LiveEngine> {
    return LiveEngine.create(context, devices, document)
  }

  /**
   * Builds the graph on an existing context (what `start` does after creating
   * one) and makes it follow `document`; without one the engine starts on an
   * empty arrangement of its own.
   */
  static async create(
    context: AudioContext,
    devices: LiveEngineDeviceOptions = {},
    document: ScoreDocument = new ScoreDocument(createArrangementScore()),
  ): Promise<LiveEngine> {
    return LiveEngine.build(createEngine({ context, ...LIVE_ENGINE_OPTIONS }), devices, document)
  }

  /**
   * Builds the graph on an engine that already exists and makes it follow
   * `document`. A bounce hands in an engine the library made on an offline
   * context, which has no `close`: it ends with `dispose`.
   */
  static async build(
    engine: Engine,
    devices: LiveEngineDeviceOptions = {},
    document: ScoreDocument = new ScoreDocument(createArrangementScore()),
  ): Promise<LiveEngine> {
    const context = engine.context as AudioContext
    const [instrument, plate] = await Promise.all([
      createInstrument(context, devices.instrument),
      createDattorroReverb(context, devices.plate),
    ])
    registerStockWasmDevices(engine.devices)
    devices.register?.(engine.devices)
    // Whatever plug-in the arrangement names and nothing above brought: a
    // stand-in, so the arrangement plays and keeps the plug-in's settings.
    registerMissingNativeDevices(document.score, engine.devices)
    const synth = engine.addInstrumentTrack('synth', { device: instrument })
    engine.master.addInsert(plate)
    const input = engine.addLiveInputTrack('input')

    const unplayable = makePlayable(document, engine)
    // The app fetches and decodes samples itself (it wants their peaks and
    // kind for the field), so the renderer is told not to.
    const renderer = loadScore(engine, document, {
      resolveSource: () => undefined,
      onError: (error) => console.error('Ambient Live: the arrangement did not render', error),
    })
    await renderer.whenIdle()

    const live = new LiveEngine(
      context,
      engine,
      document,
      renderer,
      unplayable,
      synth,
      input,
      plate,
      instrument,
    )
    if (devices.sampleInstruments) live.sampleInstruments = devices.sampleInstruments
    return live
  }

  // Following the document -----------------------------------------------------

  /** Resolves once the graph reflects every change made to the document so far. */
  async whenRendered(): Promise<void> {
    await Promise.resolve()
    await this.renderer.whenIdle()
  }

  /** Goes up each time the graph has caught up with the document; a change to it means tracks may have come or gone. */
  get renderCount(): number {
    return this.renderCountValue
  }

  /** Called each time the graph has caught up with the document. */
  onRendered(listener: () => void): () => void {
    this.renderListeners.add(listener)
    return () => {
      this.renderListeners.delete(listener)
    }
  }

  private async announceRender(): Promise<void> {
    await this.whenRendered()
    this.settleStandIns()
    this.renderCountValue += 1
    for (const listener of [...this.renderListeners]) listener()
  }

  /**
   * The document changed. Strokes that are new, or changed in a way a
   * sounding voice cannot follow (moved, lengthened, trimmed, refaded,
   * reversed, unmuted), are kept until the edits rest, then entered afresh:
   * one the playhead is inside is heard at once, as it now is, instead of
   * when its start next comes round.
   */
  private noteStrokeEdits(): void {
    const edited = this.strokeEdits.changed(this.document.score)
    if (edited.length === 0) return
    for (const { clipId, sampleId } of edited) this.rejoinDue.set(clipId, sampleId)
    if (this.rejoinTimer !== null) clearTimeout(this.rejoinTimer)
    this.rejoinTimer = setTimeout(() => {
      this.rejoinTimer = null
      void this.rejoinEdited()
    }, REJOIN_SETTLE_MS)
  }

  private forgetStrokeEdits(): void {
    if (this.rejoinTimer !== null) clearTimeout(this.rejoinTimer)
    this.rejoinTimer = null
    this.rejoinDue.clear()
  }

  private async rejoinEdited(): Promise<void> {
    await this.whenRendered()
    // More edits came in meanwhile: their timer takes these along.
    if (this.rejoinTimer !== null) return
    const now = this.context.currentTime
    const clipIds: string[] = []
    for (const [clipId, sampleId] of this.rejoinDue) {
      // A layer just recorded has its stand-in playing this pass of its stroke.
      if (this.standIns.get(sampleId)?.bridge.playingAt(now)) continue
      clipIds.push(clipId)
    }
    this.rejoinDue.clear()
    this.engine.scheduler.rejoin(clipIds)
  }

  noteOn(noteId: number, frequency: number, gain = 0.5): void {
    this.synth.noteOn(noteId, frequency, gain)
  }

  noteOff(noteId: number): void {
    this.synth.noteOff(noteId)
  }

  /**
   * Resolves once the audio thread has taken in the notes sent so far. A
   * running context gets there by itself; a bounce needs to know, since a
   * render that is let go on before a note has arrived plays it late or never.
   *
   * The sine core answers on its own port, where notes sent to it are ahead
   * in the queue. Notes to a library instrument travel on another port: there
   * one answer was enough in Chrome every time it was measured, and a second
   * gives them one more turn of the audio thread.
   */
  async notesDelivered(): Promise<void> {
    await this.syncSine()
    if (this.synth.device === this.instrument) return
    await this.syncSine()
    // A hosted plug-in's notes go to another process; it says when they have left.
    await this.synth.device.notesDelivered?.()
  }

  private syncSine(): Promise<void> {
    const id = this.nextSync++
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        this.syncs.delete(id)
        reject(new Error('The audio engine stopped answering.'))
      }, SYNC_TIMEOUT_MS)
      const done = (): void => {
        clearTimeout(timer)
        this.syncs.delete(id)
        resolve()
      }
      this.syncs.set(id, { done, timer })
      this.instrument.postMessage({ type: 'sync', id } satisfies InstrumentMessage)
    })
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
   * the one already playing or a later pick took over. `params` are what the
   * instrument starts on (a preset's settings, or the live one's in a
   * bounce); without them it starts on its defaults.
   */
  async setInstrument(
    id: string,
    params?: Readonly<Record<string, number>>,
    /** A hosted plug-in's own state to start on (a bounce hands over the playing one's). */
    state?: string,
  ): Promise<boolean> {
    const pick = ++this.instrumentPick
    if (id === this.instrumentIdValue) return false
    const builtIn = id === BUILT_IN_INSTRUMENT
    const next = builtIn
      ? this.instrument
      : await this.engine.devices.create(id, this.context, {
          params,
          ...(state === undefined ? {} : { state }),
        })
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
    // The sine core is never made anew, so coming back to it sets it as a new
    // one would be: on its defaults, or on the settings handed in.
    if (builtIn) this.applyInstrumentParams(params ?? this.instrumentParams({ deviceId: id }))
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

  /** The sound a sample instrument is pointed at, whether or not the current instrument plays one. */
  get instrumentSample(): number | null {
    return this.instrumentSampleId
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

  // Presets, chains and previews ------------------------------------------------

  /**
   * Load an instrument preset: its instrument with its settings on the synth
   * track, and its effects in place of the track's. The effects are made
   * first, so a preset that fails to load changes nothing.
   */
  async loadPreset(preset: Patch): Promise<PresetLoad> {
    const settings = preset.instrument
    if (!settings) throw new Error(`"${preset.name}" has no instrument`)
    const load = ++this.presetLoad
    const effects = await createPatchEffects(this.engine.devices, this.context, preset)
    const drop = (): PresetLoad => {
      for (const device of effects) device.dispose()
      return 'superseded'
    }
    if (load !== this.presetLoad) return drop()
    const params = this.instrumentParams(settings)
    let swapped: boolean
    try {
      swapped = await this.setInstrument(settings.deviceId, params)
    } catch (error) {
      drop()
      throw error
    }
    // Another preset, or a pick in the instrument list, landed meanwhile.
    if (load !== this.presetLoad || this.instrumentIdValue !== settings.deviceId) return drop()
    // An instrument already playing stays and takes the preset's settings as it is.
    if (!swapped) this.applyInstrumentParams(params)
    for (const device of replaceInserts(this.synth.strip, effects)) device.dispose()
    return swapped ? 'swapped' : 'updated'
  }

  /** Every parameter of an instrument as a preset leaves it: its defaults, the named preset, then the preset's own values. */
  private instrumentParams(settings: PatchDevice): Record<string, number> {
    const descriptor = this.engine.devices.get(settings.deviceId)
    if (descriptor) return patchDeviceParams(descriptor, settings)
    // The sine core is not in the registry and has no presets of its own.
    const params: Record<string, number> = {}
    for (const [name, spec] of Object.entries(this.instrument.params)) params[name] = spec.default
    return { ...params, ...settings.params }
  }

  private applyInstrumentParams(params: Readonly<Record<string, number>>): void {
    const device = this.synth.device
    for (const [name, value] of Object.entries(params)) {
      if (name in device.params) device.setParam(name, value)
    }
  }

  /**
   * Where a channel's effects are in the graph. The Sound channel needs the
   * sample whose strokes it is, and has no place until that sound has a track.
   */
  effectHost(channel: EffectChannel, sampleId: number | null = null): EffectHost | null {
    switch (channel) {
      case 'instrument':
        return { host: this.synth.strip, pinned: 0 }
      case 'sound': {
        const brush = sampleId === null ? null : this.brushTrack(sampleId)
        return brush ? { host: brush.track.strip, pinned: BRUSH_PINNED_INSERTS } : null
      }
      case 'input':
        return { host: this.input.strip, pinned: 0 }
      case 'master':
        return { host: this.engine.master, pinned: MASTER_PINNED_INSERTS }
    }
  }

  /** The registry ids of a channel's effects in signal order, after what the app pins there. */
  effectIds(channel: EffectChannel, sampleId: number | null = null): string[] {
    const target = this.effectHost(channel, sampleId)
    return target ? target.host.inserts.slice(target.pinned).map((device) => device.id) : []
  }

  /**
   * Put a chain on a channel in place of the effects it has; the inserts the
   * app pins (a sound's level trim, the master's plate) stay. A sound's and
   * the master's effects belong to the arrangement, so there the load is one
   * edit of the document: saved with it, and one undo step. Resolves false
   * when the sound has no track yet or a later load onto the channel took over.
   */
  async loadChain(
    channel: EffectChannel,
    chain: Patch,
    sampleId: number | null = null,
  ): Promise<boolean> {
    // The plate is not in the document, so nothing of the master's is pinned there.
    if (channel === 'master') return this.loadScoredChain(MASTER_OWNER, 0, chain)
    if (channel === 'sound') {
      const owner = sampleId === null ? null : brushTrackName(sampleId)
      if (owner === null || !findTrack(this.document.score, owner)) return false
      // The trim is the track's first insert in the document too.
      return this.loadScoredChain(owner, BRUSH_PINNED_INSERTS, chain)
    }
    const target = this.effectHost(channel)
    if (!target) return false
    const load = (this.chainLoads.get(target.host) ?? 0) + 1
    this.chainLoads.set(target.host, load)
    const effects = await createPatchEffects(this.engine.devices, this.context, chain)
    if (this.chainLoads.get(target.host) !== load) {
      for (const device of effects) device.dispose()
      return false
    }
    const removed: Device[] = replaceInserts(target.host, effects, { pinned: target.pinned })
    for (const device of removed) device.dispose()
    return true
  }

  private async loadScoredChain(owner: string, pinned: number, chain: Patch): Promise<boolean> {
    // The renderer refuses a document that names a device it cannot make.
    const [issue] = validatePatch(chain, this.engine.devices)
    if (issue) throw new Error(`"${chain.name}" cannot be loaded: ${issue.path} ${issue.message}`)
    const label = `Load ${chain.name}`
    const ops = patchEffectOps(this.document.score, owner, chain, { pinned })
    const { outcome } = this.arbiter.apply({ type: 'batch', ops, label }, { label })
    // The next edit is its own undo step.
    this.arbiter.endGesture()
    await this.whenRendered()
    return outcome === 'applied'
  }

  /**
   * Play rendered audio into the master, beside whatever is sounding: no
   * track, instrument or effect of the session is touched. One preview at a
   * time; `onEnded` is called when it has played out, not when it is stopped.
   */
  playPreview(audio: PlanarAudio, onEnded?: () => void): void {
    this.stopPreview()
    if ((audio.channels[0]?.length ?? 0) === 0) return
    const source = this.context.createBufferSource()
    const gain = this.context.createGain()
    source.buffer = this.audioBuffer(audio)
    source.connect(gain)
    gain.connect(this.engine.master.input)
    const playing = { source, gain }
    source.onended = () => {
      if (this.preview !== playing) return
      this.preview = null
      gain.disconnect()
      onEnded?.()
    }
    this.preview = playing
    source.start()
  }

  stopPreview(): void {
    const playing = this.preview
    if (!playing) return
    this.preview = null
    const { source, gain } = playing
    const now = this.context.currentTime
    source.onended = () => gain.disconnect()
    gain.gain.setValueAtTime(1, now)
    gain.gain.linearRampToValueAtTime(0, now + PREVIEW_STOP_FADE_SEC)
    source.stop(now + PREVIEW_STOP_FADE_SEC)
  }

  get previewing(): boolean {
    return this.preview !== null
  }

  private audioBuffer(audio: PlanarAudio): AudioBuffer {
    const frames = audio.channels[0].length
    const buffer = this.context.createBuffer(audio.channels.length, frames, audio.sampleRate)
    audio.channels.forEach((channel, index) => buffer.getChannelData(index).set(channel))
    return buffer
  }

  setReverbParam(param: ReverbParam, value: number): void {
    this.plate.setParam(param, value)
  }

  setMasterGain(value: number): void {
    this.engine.master.setLevel(value)
  }

  // Brush tracks -------------------------------------------------------------

  /**
   * The track a sample's strokes play through, once the document has given
   * the sound one (`soundOps`) and the graph has caught up; null until then.
   */
  brushTrack(sampleId: number): BrushTrack | null {
    const name = brushTrackName(sampleId)
    const rendered = this.renderer.rendered
    if (!rendered || findTrack(rendered, name)?.kind !== 'audio') {
      this.brushes.delete(sampleId)
      return null
    }
    try {
      const track = this.renderer.audioTrack(name)
      const automation = this.renderer.lane(brushLaneId(sampleId))
      const known = this.brushes.get(sampleId)
      if (known && known.track === track && known.automation === automation) return known
      const brush: BrushTrack = { sampleId, track, automation }
      this.brushes.set(sampleId, brush)
      return brush
    } catch {
      // Declared but not in the graph yet: the next render brings it.
      return null
    }
  }

  /** Every brush track in the graph, in the order the sounds were first used. */
  brushTracks(): BrushTrack[] {
    const rendered = this.renderer.rendered
    if (!rendered) return []
    return brushTracksOf(rendered)
      .map(({ sampleId }) => this.brushTrack(sampleId))
      .filter((brush): brush is BrushTrack => brush !== null)
  }

  // Live input ---------------------------------------------------------------

  /**
   * Route a captured stream into the mix; a second call replaces the first.
   * The stream's channels reach the track through the input format, in the
   * mode last set.
   */
  enableLiveInput(stream: MediaStream, mode: InputMode = this.inputModeValue): void {
    this.dropInput()
    this.inputStream = stream
    this.inputModeValue = mode
    const source = this.context.createMediaStreamSource(stream)
    this.inputFormat = new InputFormat(this.context, source, mode)
    this.input.attach(this.inputFormat.output)
    this.tapInput()
  }

  /** Unwire the live input and release the capture device. */
  disableLiveInput(): void {
    this.dropInput()
    this.tapInput()
  }

  get liveInputEnabled(): boolean {
    return this.input.source !== null
  }

  /** The stream being captured, or null: tells a device that went away from one that was replaced. */
  get liveInputStream(): MediaStream | null {
    return this.inputStream
  }

  /** Which of the device's channels the input plays: the pair, their sum, or one of them from both sides. */
  get liveInputMode(): InputMode {
    return this.inputModeValue
  }

  setLiveInputMode(mode: InputMode): void {
    this.inputModeValue = mode
    this.inputFormat?.setMode(mode)
  }

  /** Hear the input or not; the strip's gate ramps, so no clicks. */
  setLiveInputMonitor(enabled: boolean): void {
    this.input.strip.setMute(!enabled)
  }

  get liveInputMonitor(): boolean {
    return !this.input.strip.mute
  }

  /**
   * The highest sample coming in right now, 0..1, after the input format and
   * before the effects, level and monitor switch: what the device is sending.
   * 0 while there is no input.
   */
  liveInputLevel(): number {
    const format = this.inputFormat
    if (!format) return 0
    if (!this.inputMeter) {
      this.inputMeter = this.context.createAnalyser()
      this.inputMeter.fftSize = 1024
      format.output.connect(this.inputMeter)
    }
    const window = new Float32Array(this.inputMeter.fftSize)
    this.inputMeter.getFloatTimeDomainData(window)
    let peak = 0
    for (const sample of window) peak = Math.max(peak, Math.abs(sample))
    return Math.min(1, peak)
  }

  // Recording the live input ---------------------------------------------------

  /**
   * The recorder that lays the live input down in time with the loop. Made on
   * first use (its capture worklet has to load) and kept; a second call hands
   * back the same one with the new handlers ignored.
   */
  async loopRecorder(
    handlers: LoopRecordingHandlers,
    devices: TakeRecorderOptions = {},
  ): Promise<LoopRecorder> {
    if (this.loopRecorderValue) return this.loopRecorderValue
    const recorder = await TakeRecorder.create(this.context, devices)
    // Another call got there while the worklet loaded.
    if (this.loopRecorderValue) {
      recorder.dispose()
      return this.loopRecorderValue
    }
    this.takeRecorder = recorder
    this.loopRecorderValue = new LoopRecorder({
      context: this.context,
      transport: this.engine.transport,
      ticker: this.engine.scheduler,
      recorder,
      ...handlers,
      // Beside the strokes, so a stand-in takes the Clips level and pan as its
      // stroke will, and placed as that stroke's clip will be.
      bridgeOutput: (pass, startSec) =>
        this.standInOutput(this.standInHeadTrack(), handlers.placeOf?.(pass, startSec) ?? {}),
    })
    this.tapInput()
    return this.loopRecorderValue
  }

  /** Whether takes are recorded after the input's effects and level (the default) or as the input comes in. */
  get recordWet(): boolean {
    return this.recordWetValue
  }

  setRecordWet(wet: boolean): void {
    this.recordWetValue = wet
    this.tapInput()
  }

  /**
   * A take's stroke is about to be laid on the field while its layer has a
   * stand-in playing. A stroke whose start is still comfortably ahead will be
   * played by the scheduler itself, so the stand-in is dropped. Otherwise the
   * stand-in is given the rest of the layer, through the take's own track so
   * its mixer row and effects apply, and plays this repetition; the stroke
   * plays from the next one. `place` is the level and place the stroke's clip
   * will have, so the two sound alike. Resolves once the stroke can be added
   * without the scheduler also starting it this time round.
   */
  async standInFor(
    sampleId: number,
    bridge: TakeBridge,
    durationSec: number,
    place: StandInPlace = {},
  ): Promise<void> {
    if (bridge.startsAt - this.context.currentTime > STROKE_LEAD_SEC) {
      bridge.stop()
      return
    }
    const loaded = this.sample(sampleId)
    if (loaded) {
      const track = this.standInTailTrack(sampleId, bridge.startsAt + durationSec)
      bridge.continueWith(loaded.buffer, this.standInOutput(track, place), durationSec)
    }
    this.standIns.set(sampleId, { bridge, strokeId: null })
    while (this.context.currentTime < bridge.startsAt + STROKE_PASSED_SEC) {
      const waitSec = bridge.startsAt + STROKE_PASSED_SEC - this.context.currentTime
      await new Promise<void>((resolve) => setTimeout(resolve, Math.max(10, waitSec * 1000)))
      if (this.standIns.get(sampleId)?.bridge !== bridge) return
    }
  }

  /**
   * The stroke a stand-in is playing for has been written to the document.
   * Once the graph has caught up with that, the stand-in follows the stroke:
   * moved down the field it moves back with it, and taken off again (deleted,
   * undone, muted) it stops, whatever other strokes the take has by then.
   * Until the graph has caught up, the stroke not being there means nothing.
   */
  takeLaid(sampleId: number, strokeId: string): void {
    const standIn = this.standIns.get(sampleId)
    if (!standIn) return
    void this.whenRendered().then(() => {
      if (this.standIns.get(sampleId) !== standIn) return
      standIn.strokeId = strokeId
      this.settleStandIns()
    })
  }

  /**
   * Stops stand-ins whose strokes have left the field, moves the others to
   * where their strokes now sit, and forgets the ones that have played out.
   */
  private settleStandIns(): void {
    const now = this.context.currentTime
    for (const [sampleId, { bridge, strokeId }] of this.standIns) {
      if (!bridge.playingAt(now)) {
        this.standIns.delete(sampleId)
        continue
      }
      if (strokeId === null) continue
      const stroke = this.brushTrack(sampleId)
        ?.track.clips.audible()
        .find((clip) => clip.id === strokeId)
      if (stroke) {
        bridge.place(standInPlace(stroke))
      } else {
        bridge.stop()
        this.standIns.delete(sampleId)
      }
    }
    this.sweepStandInTracks()
  }

  /**
   * Starts a stand-in as a voice of `track` with the level and place of its
   * stroke's clip: through the same nodes the clip will play through, so
   * nothing tells the first repetition from the ones after it.
   */
  private standInOutput(track: AudioTrack, place: StandInPlace): StandInOutput {
    const placed = standInPlace(place)
    return (buffer, when, offsetSec, durationSec) => {
      const key = `stand-in-${(this.standInVoices += 1)}`
      const voice = track.play(
        key,
        { buffer, offsetSec, durationSec, fadeInSec: 0, fadeOutSec: 0, fadeCurve: 'linear', ...placed },
        when,
      )
      if (!voice) return null
      return { source: voice.source, gain: voice.gain, place: (to) => void track.place(key, { gainDb: 0, ...to }) }
    }
  }

  /**
   * A track of the engine's own, outside the document and the scheduler: an
   * edit elsewhere cannot cancel what it has set to play, and it sends into
   * the room every track shares.
   */
  private standInTrack(name: string, destination: AudioNode): AudioTrack {
    return new AudioTrack(this.context, {
      name,
      destination,
      samples: this.engine.samples,
      now: () => this.context.currentTime,
      spaceImpulse: () => this.engine.spaceImpulse(),
    })
  }

  /** Where a stand-in plays before its take has a track: beside the strokes. */
  private standInHeadTrack(): AudioTrack {
    this.standInHeads ??= this.standInTrack('take-stand-in', this.clips.input)
    return this.standInHeads
  }

  /**
   * Where the rest of a stand-in plays: in front of its take's own track, so
   * that track's mixer row and effects apply. Kept until the stand-in has
   * ended (`endsAt`) and its room has died away.
   */
  private standInTailTrack(sampleId: number, endsAt: number): AudioTrack {
    this.sweepStandInTracks()
    const into = this.brushTrack(sampleId)?.track.strip.input
    if (!into) return this.standInHeadTrack()
    const known = this.standInTails.get(sampleId)
    if (known && known.into === into) {
      known.endsAt = Math.max(known.endsAt, endsAt)
      return known.track
    }
    known?.track.dispose()
    const track = this.standInTrack(`take-stand-in-${sampleId}`, into)
    this.standInTails.set(sampleId, { track, into, endsAt })
    return track
  }

  /** Takes down the stand-in tracks whose sound, and the room it rang in, have gone. */
  private sweepStandInTracks(): void {
    const now = this.context.currentTime
    for (const [sampleId, { track, endsAt }] of this.standInTails) {
      // A track that sent nothing into the room has none to wait for.
      const roomSec = track.space?.buffer?.duration ?? 0
      if (now < endsAt + roomSec + STAND_IN_TRACK_GRACE_SEC) continue
      track.dispose()
      this.standInTails.delete(sampleId)
    }
  }

  /** Points the take recorder at the live input: after its effects and level, or straight off the input format. */
  private tapInput(): void {
    const recorder = this.takeRecorder
    if (!recorder) return
    const format = this.inputFormat
    if (!format) recorder.disconnect()
    else recorder.connect(this.recordWetValue ? this.input.strip.fader : format.output)
  }

  private dropInput(): void {
    this.input.detach()
    this.inputMeter?.disconnect()
    this.inputMeter = null
    this.inputFormat?.dispose()
    this.inputFormat = null
    this.stopInputStream()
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

  /** Keep rendered audio (a factory sound) as a sample, as if it had been decoded from a file. */
  async adoptSample(sampleId: number, audio: PlanarAudio): Promise<LoadedSample> {
    const loaded = await this.engine.samples.load(String(sampleId), this.audioBuffer(audio))
    if (sampleId === this.instrumentSampleId) this.feedInstrument()
    return loaded
  }

  sample(sampleId: number): LoadedSample | undefined {
    return this.engine.samples.get(String(sampleId))
  }

  /**
   * Drops a sample's decoded audio. Its strokes stay in the arrangement and
   * fall silent until the sound is loaded again.
   */
  forgetSample(sampleId: number): void {
    this.brushTrack(sampleId)?.track.stopAll()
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

  /** Takes the graph down and leaves the context open: all a bounce's engine needs, on a context with no `close`. */
  dispose(): void {
    this.forgetStrokeEdits()
    this.loopRecorderValue?.dispose()
    this.takeRecorder?.dispose()
    for (const { bridge } of this.standIns.values()) bridge.stop()
    this.standIns.clear()
    this.standInHeads?.dispose()
    this.standInHeads = null
    for (const { track } of this.standInTails.values()) track.dispose()
    this.standInTails.clear()
    this.dropInput()
    this.stopPreview()
    for (const [device, timer] of this.retiring) {
      clearTimeout(timer)
      if (device !== this.instrument) device.dispose()
    }
    this.retiring.clear()
    for (const { timer } of this.syncs.values()) clearTimeout(timer)
    this.syncs.clear()
    this.stopFollowing()
    this.stopFollowingPlugins()
    this.stopFollowingTransport()
    this.renderListeners.clear()
    this.arbiter.dispose()
    // Off the track the sine core is not the engine's to take down.
    if (this.synth.device !== this.instrument) this.instrument.dispose()
    this.engine.dispose()
  }

  async close(): Promise<void> {
    this.dispose()
    await this.context.close()
  }
}

/**
 * Leaves `document` in a state the engine can render. Effects this build no
 * longer has are taken out; a document that still cannot be rendered, or that
 * this app did not write, is replaced by an empty arrangement and returned as
 * text so the caller can keep it.
 */
function makePlayable(document: ScoreDocument, engine: Engine): string | null {
  if (isArrangementScore(document.score)) {
    const repairs = repairOps(document.score, engine.devices)
    if (repairs.length > 0) {
      document.apply(
        { type: 'batch', ops: repairs, label: 'Drop effects this build lacks' },
        { history: false },
      )
    }
    if (isRenderable(document.score, engine.devices)) return null
  }
  const unplayable = serializeScore(document.score)
  document.load(createArrangementScore())
  return unplayable
}
