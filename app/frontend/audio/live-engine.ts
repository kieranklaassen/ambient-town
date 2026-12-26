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
//     → clips (GroupTrack) ───────────────────────┼→ master fader (0.8) → plate reverb → vibe stage → effects, limiter last → meter → destination
//   live input (LiveInputTrack) ──────────────────┤  (getUserMedia, monitoring through the same mix)
//   sample audition (a sine core of its own) ─────┘
//
// The live input can be recorded in time with the loop (`loop-recorder.ts`):
// a tap after its effects and level, or before them, feeds a capture worklet,
// and each pass of the loop comes back as a take for the field to lay down as
// a stroke. Its channels are shaped first (`input-format.ts`): a stereo pair
// as it is, or one input played from both sides.
//
// A second capture is always on (`keep-buffer.ts`): one channel (the synth by
// default, or the input, the clips group, or the whole mix after the master's effects)
// runs into a buffer that holds the last pass of the loop, so what was just
// played can be kept as a stroke after the fact, with nothing armed.
//
// The synth track plays the app's sine core or any instrument in the device
// registry, and every channel (synth, each brush track, the input, the
// master) takes a chain of registry effects after the inserts listed above.
// In the desktop app the registry also holds the VST3 and Audio Unit plug-ins
// its plug-in host found: they are devices like the rest. An arrangement that
// uses a plug-in this machine cannot load keeps it as a stand-in that passes
// the sound through and holds on to its settings.
//
// Most of that graph is not built here. The synth track with its instrument
// and effects, the clips group, the brush tracks, their clips, level lanes
// and effects, and the effects added to the master are declared in the
// arrangement's score document (`arrangement-score.ts`); the library's
// renderer keeps the graph in step with it, so an edit, an undo and a reload
// all reach the audio the same way. The live input and the core that
// auditions samples are made by hand and stay outside the document.
//
// The plate every channel runs into is one of the master's effects in the
// document too, the first of them (`MASTER_REVERB` in `arrangement-score.ts`):
// it can be turned, switched off, moved and taken away like any other. It
// used to be built into this engine. The two stages the engine does put on
// the master itself (the vibe's medium, the Tone filter of a performance)
// stand right behind it, where they always were (`master-stages.ts`).
//
// The limiter is one of the master's effects in the document: every piece
// starts with it there, on, turning a quiet mix up to its ceiling, and it stays last when an effect or
// a chain is added to the master (`arrangement-score.ts`).
//
// So what the keys play is the document's: picking an instrument replaces the
// synth track's device there, a preset is that plus its chain in one step,
// and a hosted plug-in's own state (the sample it loaded, the program it is
// on) is kept beside its parameters as the plug-in changes it. A chain
// replaces a channel's effects: on the instrument, a sound or the master that
// is an edit of the document, on the live input it is done to the graph. A
// preview of a preset or a chain is rendered elsewhere and played straight
// into the master, beside the session.
//
// The piece has a vibe (`vibes.ts`), kept in the document: the room strokes
// further back are sent into, and a medium (tape, a record, a radio) the
// whole mix is put on after the master's plate (`vibe-stage.ts`). The engine follows
// the document's choice, so picking a vibe, undoing it and opening a saved
// session all sound the same way, and a bounce built on the same document
// has it too.
//
// The timeline can run a little fast or slow against the clock (`setSpeed`):
// a hand on the tape (`tape.ts`). The strokes are what is on the tape, so
// they sound higher or lower with it and their level lanes keep their place;
// the chords change where the playhead is; keys, the live input and the
// reverb are not on the tape. A take is recorded at the clock's own speed.

import {
  Arbiter,
  AudioTrack,
  DEFAULT_HOLD_MS,
  MORPH_TIME_CONSTANTS,
  ScoreDocument,
  createEngine,
  MASTER_OWNER,
  createPatchDevice,
  findDevice,
  findTrack,
  loadScore,
  patchInstrumentOps,
  resolvePreset,
  scoreDeviceFromPatch,
  serializeScore,
  validatePatch,
  isMeteredDevice,
  isNoteDevice,
  type Author,
  type ChannelStrip,
  type Device,
  type DeviceRegistry,
  type Engine,
  type FingerAxis,
  type EngineOptions,
  type GroupTrack,
  type InstrumentTrack,
  type LiveInputTrack,
  type LoadedSample,
  type MakerKey,
  type NoteDevice,
  type Operation,
  type ParamLane,
  type Patch,
  type PatchDevice,
  type PatchInsertHost,
  type PatchMaker,
  type PlanarAudio,
  type Score,
  type ScoreRenderer,
} from '@kieranklaassen/live-mix'
import {
  captureNativeState,
  followNativeEdits,
  isMissingNativeDevice,
  isNativeDeviceId,
  registerMissingNativeDevices,
} from '@kieranklaassen/live-mix/native'
import {
  PLATE_REVERB_DESCRIPTOR,
  SAMPLE_DEVICE_IDS,
  createPlateReverb,
  isKitInstrument,
  registerStockWasmDevices,
  type KeyTuning,
  type KeyTuningId,
  WasmDevice,
  type WasmDeviceOptions,
  type ZoneMap,
  type ZonePlan,
  type ZonePlanOptions,
  type ZoneSample,
} from '@kieranklaassen/live-mix/dsp'

import {
  BRUSH_PINNED_INSERTS,
  BUILT_IN_INSTRUMENT,
  CLIPS_GROUP,
  DEFAULT_MASTER_GAIN,
  INPUT_TRACK,
  LIMITER_AUTO_GAIN,
  LOOP_LENGTH_SEC,
  MASTER_LIMITER,
  SCHEDULE_LOOKAHEAD_SEC,
  INSTRUMENT_META,
  KEY_META,
  MAKER_META,
  TUNINGS_META,
  SYNTH_TRACK,
  addedEffectIndex,
  brushLaneId,
  brushTrackName,
  brushTracksOf,
  chainAddOps,
  chainOps,
  createArrangementScore,
  freshDeviceId,
  instrumentOf,
  channelGroupName,
  isArrangementScore,
  madeInstrumentEntry,
  madeInstrumentOf,
  isRenderable,
  masterChainPinned,
  masterReverbOf,
  repairOps,
  restoreOps,
  soundStrip,
  upgradeOps,
  withFreeDeviceIds,
} from './arrangement-score'
import { ZONE_INSTRUMENT, type MadeInstrumentRef } from './made-instruments'
import {
  SINE_DESCRIPTOR,
  auditionSeconds,
  createInstrument,
  loadInstrumentsWith,
  loadSampleIntoInstrument,
  playInstrumentSample,
  stopInstrumentSample,
  type InstrumentDevice,
  type InstrumentParams,
} from './instrument'
import {
  DEFAULT_OUTPUT,
  openOutputContext,
  sinkOf,
  type OutputOptions,
  type SinkContext,
} from './audio-output'
import { decodeAudioFile } from './audio-file'
import { DeskChanges } from './desk-seam'
import { isLaidDesk } from './desk-strip'
import { FoundLevel, type ListeningLimiter } from './found-level'
import { closeMicrophone, preferPlaybackSession } from './audio-session'
import { INPUT_MODE_RAMP_SEC, InputFormat, type InputMode } from './input-format'
import { KEEP_SECTION_GAP_SEC } from './keep-plan'
import { KeepBuffer, type KeepBufferOptions } from './keep-buffer'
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
import { INSTRUMENT_KEY_GAIN, SINE_GAIN, SINE_KEY_GAIN } from './key-gain'
import { reverbOf, type ReverbParam } from './live-controls'
import { placeInserts, stagedOrder, withMaster, withoutStages } from './master-stages'
import { PERFORM_SPACE_REST, PERFORM_SPACE_WET, isSpaced, performedMix, withSpace } from './space-dial'
import type { InstrumentMessage, InstrumentReply } from './messages'
import { Metronome } from './metronome'
import { KeysMaker, makerEntry, makerFrom, makerKeyOf, makerLevelScale, sameMaker } from './note-maker'
import { paramsWithClock } from './own-clock'
import { KEYS_TUNED, ownTuningsFrom, sameOwnTuning, withOwnTuning } from './own-tuning'
import { EQUAL_TUNING, scaleLockFrom } from './play-tools'
import { knownLook, knownSample, type SoundLook, type SoundReader } from './sound-look'
import { LIMITER_LIFT_METER } from './strip-tools'
import { StrokeEdits } from './stroke-edits'
import { RecordVoice } from './record-voice'
import { ReelPlayer, type ReelPlayerOptions } from './reel-player'
import { TakeRecorder, type TakeRecorderOptions } from './take-recorder'
import { braceLengthSec, playedBraceOf, playedKeyOf, secInLoop } from './loop-brace'
import { BEAT_SEC } from './tempo'
import { ToneStage } from './tone-stage'
import { standInForUnknown, unknownInPatch } from './unknown-devices'
import { VibeStage } from './vibe-stage'
import {
  MEDIUM_DEVICE,
  NO_VIBE,
  sameVibe,
  vibeMedium,
  vibeRoom,
  vibeSettingOf,
  type VibeSetting,
} from './vibes'

/** The voices the record modes have of their own, by the device each is made of. */
export const RECORD_VOICES = {
  /** Freeze: holds the sound of a moment for as long as it is asked to. */
  freeze: 'sustainer',
  /** Grains: plays grains of a sound from one spot in it. */
  grains: 'grain-synth',
} as const
export type RecordVoiceKind = keyof typeof RECORD_VOICES

/**
 * A made instrument as the Zone Sampler is handed it (`audio/made-instruments.ts`).
 * `load` is null where the piece names an instrument that cannot be had here:
 * the device then keeps the tones it starts with, and the brush is not put
 * in the instrument's place.
 */
export interface ZoneInstrument {
  id: string
  load: { map: ZoneMap; samples: Readonly<Record<string, ZoneSample | undefined>> } | null
}

/** A device that takes zones: the library's `WasmDevice.loadZones`. */
type ZoneDevice = NoteDevice & {
  loadZones?: (map: ZoneMap, samples: Readonly<Record<string, ZoneSample | undefined>>, options?: ZonePlanOptions) => ZonePlan
}

/** What a record mode's own ear may listen to: the live input as takes hear it, the keys as they are heard, or the piece's own output. */
export type ModeSource = 'input' | 'keys' | 'piece'
/** The ears the record modes have of their own: Tape's reel, the shadow of what is played, the open window, and the one that samples an instrument. */
export type ModeEar = 'reel' | 'shadow' | 'window' | 'instrument'
/** The heads that play a reel: Tape's, the one a hand scrubs with, and the one that returns a shadow. */
export type ReelHead = 'tape' | 'scrub'

/** Frames in a chunk of the sing capture: about a hundredth of a second, so a sung note is known soon after it settles. */
export const SING_CHUNK_FRAMES = 512
/** The level a call's own voice has under the piece, and the share of a key press its notes are struck at. */
export const CALL_VOICE_GAIN = 0.7
export const CALL_NOTE_SHARE = 0.8

export type { LoadedSample }
export { BUILT_IN_INSTRUMENT, LOOP_LENGTH_SEC, SCHEDULE_LOOKAHEAD_SEC, brushTrackName }

export const SCHEDULE_TICK_MS = 40
/**
 * How long edits have to rest before the strokes they changed are entered
 * afresh under the playhead. A drag in flight changes a stroke many times a
 * second; it is heard where it comes to rest, not at every step on the way.
 */
export const REJOIN_SETTLE_MS = 60
export { DEFAULT_MASTER_GAIN }

export { INSTRUMENT_KEY_GAIN, SINE_KEY_GAIN }

/**
 * How long a swapped-out instrument stays in the graph, so the release of the
 * notes it was holding is heard instead of cut.
 */
export const INSTRUMENT_TAIL_MS = 10_000

/** Whether an instrument can play a voice of a note maker: one that makes its own sound and takes keys as pitches. */
export function playsMakerPart(deviceId: string): boolean {
  return !isNativeDeviceId(deviceId) && !SAMPLE_DEVICE_IDS.has(deviceId) && deviceId !== ZONE_INSTRUMENT && !isKitInstrument(deviceId)
}

async function createMakerPart(registry: DeviceRegistry, context: BaseAudioContext, device: PatchDevice): Promise<NoteDevice> {
  if (!playsMakerPart(device.deviceId)) throw new Error(`${device.deviceId} cannot play a voice of a note maker`)
  const made = await createPatchDevice(registry, context, device)
  if (isNoteDevice(made)) return made
  made.dispose()
  throw new Error(`${device.deviceId} takes no notes`)
}
/**
 * What another author (an agent) is told when its edit would change what is the
 * person's: a control stays theirs from a touch until the engine's hold has run
 * out after they let go, so the refusal also comes when nobody has a hand on it.
 */
export const HELD_NOTICE = `The person is working that control, or let go of it in the last ${DEFAULT_HOLD_MS / 1000} seconds, so the change was not made. Try again in a few seconds.`
export { BRUSH_PINNED_INSERTS }
export { PERFORM_SPACE_REST, PERFORM_SPACE_WET, performedMix }
/**
 * How often the mix is written while the Space dial travels over a morph, in
 * ms. The plate's mix is no `AudioParam` to ramp: the travel is stepped from
 * the main thread, and these steps are far finer than the ear hears a room
 * come in over bars.
 */
const PERFORM_SPACE_STEP_MS = 25
/**
 * A glide this short is written at once: a hand on the dial and the piece
 * being given back are not worth stepping, and nothing is heard of it.
 */
const PERFORM_SPACE_GLIDE_MIN_SEC = 0.1
/**
 * How long the vibe has to rest before the room is made again for it. Each
 * room is a new impulse and a convolver on every track that sounds, so an
 * amount stepped through ten values makes one room, where it comes to rest.
 */
export const VIBE_ROOM_SETTLE_MS = 150

/** How long the audio thread gets to answer `notesDelivered` before it counts as gone. */
export const SYNC_TIMEOUT_MS = 5_000

/** How fast a preview fades when it is stopped, so stopping does not click. */
export const PREVIEW_STOP_FADE_SEC = 0.03

/** How fast what is being previewed follows the preview volume as it is moved: quick enough to be heard at once, slow enough not to click. */
export const PREVIEW_LEVEL_GLIDE_SEC = 0.01

/**
 * A preview's level as the engine reckons it: on its way from `from` to `to`
 * since `at`, in the context's seconds. Kept here so stopping a preview never
 * asks the node for it: a browser's `AudioParam.value` may give back the value
 * last assigned and not where a glide has got to.
 */
interface PreviewGlide {
  from: number
  to: number
  at: number
}

const glideLevel = ({ from, to, at }: PreviewGlide, now: number): number =>
  to + (from - to) * Math.exp(-Math.max(0, now - at) / PREVIEW_LEVEL_GLIDE_SEC)

/**
 * A row of the browser being heard. It plays from a source of its own and not
 * from the audition voice, which holds the first 43 seconds of a sound and
 * starts only at its first frame: a long sound is heard to its end, from
 * wherever in it the play was put.
 */
interface HeardSample {
  sampleId: number
  source: AudioBufferSourceNode
  gain: GainNode
  glide: PreviewGlide
  /** Where in the sound the source started, in seconds, and when by the context's clock. */
  fromSec: number
  at: number
  durationSec: number
}

/** Where the play of a row being heard stands. */
export interface HeardPosition {
  sampleId: number
  /** How far into the sound it is, in seconds. */
  atSec: number
  /** How long the sound is, in seconds. */
  durationSec: number
}

/** The channels that take a chain of effects, as the device strip names them. */
export type EffectChannel = 'instrument' | 'sound' | 'input' | 'master'

/** Where a channel's effects live in the graph, and how many leading inserts the app keeps for itself. */
/** The strip a sound has in the mix: whose it is (`channel`), its owner in the document, and its effects' start. */
export interface ChannelStripInMix {
  channel: number
  owner: string
  strip: ChannelStrip
  pinned: number
  /** The strip is a merged channel's bus, which more sounds than this one play through. */
  shared: boolean
}

export interface EffectHost {
  host: PatchInsertHost & { onChange(listener: () => void): () => void }
  pinned: number
}

/**
 * How a preset landed: on a new instrument, on the one already playing, or
 * not at all because something else holds the instrument (an agent's lock).
 */
export type PresetLoad = 'swapped' | 'updated' | 'superseded'

/**
 * `latency` on an audio capture: the buffer the device is read in, in seconds.
 * Chrome takes it (and reports what it gave as the track's `latency` setting);
 * the DOM typings do not know it yet.
 */
type CaptureConstraints = MediaTrackConstraints & { latency?: ConstrainDouble }

/**
 * Microphone/instrument capture for monitoring: the browser's voice processing
 * would colour and delay an instrument, so it is off, and the device is asked
 * for the shortest capture buffer it has (a browser reads it in 10 ms blocks
 * otherwise). `ideal`, so a device or a browser that cannot simply does not.
 */
const RAW_CAPTURE: CaptureConstraints = {
  echoCancellation: false,
  noiseSuppression: false,
  autoGainControl: false,
  latency: { ideal: 0 },
}

export const LIVE_INPUT_CONSTRAINTS: MediaStreamConstraints = {
  audio: RAW_CAPTURE,
  video: false,
}

/**
 * The same capture from one named device, asking for a stereo pair: an audio
 * interface then hands over its first two inputs as left and right. A device
 * with one channel still opens; `InputFormat` plays it from both sides.
 *
 * `echoCancellation` is for a device whose speaker stands beside its
 * microphone (a phone, a tablet): what the app plays would come straight
 * back in, and Sing would hear the instrument it plays and sing it on. The
 * browser's echo cancelling takes most of that out; the rest of its voice
 * processing stays off.
 */
export function liveInputConstraints(deviceId: string | null = null, echoCancellation = false): MediaStreamConstraints {
  const audio: CaptureConstraints = {
    ...RAW_CAPTURE,
    ...(echoCancellation ? { echoCancellation: true } : {}),
    channelCount: { ideal: 2 },
    ...(deviceId ? { deviceId: { exact: deviceId } } : {}),
  }
  return { audio, video: false }
}

/** The most a second input device is turned up by, as a ratio: twice, about 6 dB. */
export const SECOND_INPUT_GAIN_MAX = 2

/** A second device's own level, held to what its knob can ask for; anything that is no number is 1, as it comes in. */
export function secondInputGain(gain: number): number {
  return Number.isFinite(gain) ? Math.min(SECOND_INPUT_GAIN_MAX, Math.max(0, gain)) : 1
}

/** An analyser a side of a pair. */
interface InputMeter {
  splitter: ChannelSplitterNode
  sides: AnalyserNode[]
}

/** A second device playing in beside the first. */
interface SecondInput {
  stream: MediaStream
  format: InputFormat
  /** Its own level, after its channels and before it goes either way. */
  trim: GainNode
  /** The way to where it meets the first device: open unless it is a voice over. */
  toChannel: GainNode
  /** The way past the channel and everything on the master but its limiter: open while it is a voice over. */
  toLimiter: GainNode
  /** Where `toLimiter` goes in now: the master's limiter as it stands, or with none the master's way out. */
  limiterIn: AudioNode | null
  /** It is a voice over: it goes the way past the channel. */
  voiceOver: boolean
  /** Whether its way to the channel was last set open. */
  inChannel: boolean
  meter: InputMeter | null
}

/** The highest sample in the window either side holds now, 0..1. */
function peakOf(sides: readonly AnalyserNode[]): number {
  let peak = 0
  for (const side of sides) {
    const window = new Float32Array(side.fftSize)
    side.getFloatTimeDomainData(window)
    for (let index = 0; index < window.length; index += 1) peak = Math.max(peak, Math.abs(window[index]!))
  }
  return Math.min(1, peak)
}

/** A stroke whose start is at least this far ahead is played by the scheduler without help. */
export const STROKE_LEAD_SEC = 0.25
/** How long after a stroke's start it can be added without being started this time round. */
export const STROKE_PASSED_SEC = 0.03
/** How long past its last sound, and the room that rang in, a stand-in's track is kept. */
const STAND_IN_TRACK_GRACE_SEC = 1

/** The timeline's speed is kept inside these, whoever asks: a quarter to four times the clock. */
export const MIN_SPEED = 0.25
export const MAX_SPEED = 4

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

/**
 * What Keep listens to: everything that is played by hand (the keys and the
 * live input, each in a buffer of its own), or one channel alone: what the
 * keys play (after the instrument's effects and level), the live input (as
 * takes are recorded), all painted sound (the clips group, with every
 * stroke's effects and room), or the whole mix as it leaves the master
 * (before the limiter's Auto gain turns it up, where that is on).
 */
export type KeepSource = 'played' | 'keys' | 'input' | 'strokes' | 'mix'
export const KEEP_SOURCES: readonly KeepSource[] = ['played', 'keys', 'input', 'strokes', 'mix']
/** One channel a keep buffer listens to. */
export type KeepChannel = Exclude<KeepSource, 'played'>

/** What a take is recorded from: the live input, or what a voice at the input plays on the Keys. */
export type TakeSource = 'input' | 'keys'

/** What the page hands the keep buffer; the engine supplies the rest of `KeepBufferOptions`. */
export type KeepHandlers = Pick<KeepBufferOptions, 'onGhost'> & {
  /** The round trip the live input's capture is moved earlier by, as takes are. */
  inputLatencySec?: () => number
}

/** A stand-in's place is its stroke's clip's: only these four fields are read. */
/** What `read` says of the audio; a read that fails says nothing, and the audio is read here. */
function lookFrom(read: SoundReader, audio: PlanarAudio): Promise<SoundLook | undefined> {
  return read(audio).catch(() => undefined)
}

/** A decoded buffer as planar audio, every channel of it; the buffer is not copied. */
function wholeBuffer(buffer: AudioBuffer): PlanarAudio {
  return {
    sampleRate: buffer.sampleRate,
    channels: Array.from({ length: buffer.numberOfChannels }, (_, index) => buffer.getChannelData(index)),
  }
}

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
  // Read when an engine is made: the field's bars at its tempo then.
  // The arrangement the engine follows sets it from there on.
  get loop() {
    return { enabled: true, lengthSec: LOOP_LENGTH_SEC }
  },
  tickMs: SCHEDULE_TICK_MS,
  // Every sound has a room of its own, ahead of its mixer row: a fader, a
  // mute or a solo turns the room down with the sound, and a stroke whose
  // level is pulled down takes what it has ringing with it. One room shared
  // between the sounds costs a quarter less of the audio thread in a piece
  // of many sounds, but can turn nothing in it down: a sound that was faded
  // or muted went on ringing for seconds, and was not heard to follow the hand.
  sharedSpace: false,
  // And each of them is convolved in the engine's own kernel, which takes a
  // tenth of what the browser's node does for a room this long and sounds the
  // same. A bounce, and a page that is not cross-origin isolated, has the node.
  spaceKernel: true,
  // Strokes of one sound that lie end to end, the second playing on from
  // where the first stops, are let in and out as each other's mirror, so a
  // stroke cut in two (Split) sounds as it did whole. Left to itself every
  // stroke is let out over 5 ms past its end and let in at full level, which
  // made a bump of those 5 ms at a cut (`docs/split.md`).
  joinClips: true,
} satisfies Omit<EngineOptions, 'context'>

export type { ReverbParam }

/** Device-loading overrides (tests pass compiled modules and a mock node factory). */
export interface LiveEngineDeviceOptions {
  instrument?: WasmDeviceOptions<InstrumentParams>
  /** How the registry's plate is made here: the master's plate is one, and so is any other in the piece. */
  plate?: Parameters<typeof createPlateReverb>[1]
  /** Registry ids of the instruments that play the brush (default: the library's sample devices). */
  sampleInstruments?: ReadonlySet<string>
  /**
   * More devices for the engine's registry, added before the arrangement is
   * checked against it: the desktop app's hosted plug-ins (`plugin-host.ts`).
   */
  register?: (devices: DeviceRegistry) => void
  /**
   * The document the graph is made from, where that is not the arrangement's
   * own: the piece as its loop brace has it, which changes whenever the
   * arrangement's does (`pages/live/played-piece.ts`). Everything else the
   * engine does with the piece it does with the arrangement's document. Left
   * out, the graph follows that one.
   */
  played?: ScoreDocument
  /** How the ears of `openEars` are made. */
  ears?: TakeRecorderOptions
}

/**
 * Ears on a channel (`LiveEngine.openEars`): captures that hear it and are
 * never in the path that is heard. Each hears nothing until it is started.
 */
export interface ChannelEars {
  /** What the channel sends on, after its effects, pan, fader and mute; on the master, what goes out. */
  out: TakeRecorder
  /** What goes into the first of its effects; null where the chain was not asked for. */
  into: TakeRecorder | null
  /**
   * What comes out of each of its effects, in signal order. `before` is what
   * goes into that effect where it is not what the effect in front of it puts
   * out: on the master the vibe's medium and the Tone filter stand among the
   * effects (`master-stages.ts`), and the effect behind them is handed what
   * they made of the sound.
   */
  after: readonly { device: Device; ear: TakeRecorder; before?: TakeRecorder }[]
  /** Takes every ear off the channel and ends it. */
  close(): void
}

/** Frames in a chunk an ear hands over: the level over time is read in tenths of a second, so nothing finer is needed. */
const EAR_CHUNK_FRAMES = 4096
/** How often the ears of a channel are made anew when its chain changed while they were being made. */
const EAR_TRIES = 3

export class LiveEngine {
  readonly context: AudioContext
  readonly engine: Engine
  /** The arrangement the engine follows: what is painted, saved and undone. */
  readonly document: ScoreDocument
  /** What the graph is made from: the arrangement's document, or the piece as its loop brace has it (`LiveEngineDeviceOptions.played`). */
  private readonly played: ScoreDocument
  /** Keeps the graph in step with the document. */
  readonly renderer: ScoreRenderer
  /** In front of the document for the kit's faders, mutes and device chains, so they save and undo too. */
  readonly arbiter: Arbiter
  /** The bus every brush track feeds: one level and pan for all painted sound. */
  readonly clips: GroupTrack
  /**
   * The saved arrangement as text, when the engine could not render it and
   * started from an empty one instead. Null when what was handed in plays.
   */
  get unplayable(): string | null {
    return this.setAside
  }
  // Written by the build alone, which may set a second piece aside after the engine is made.
  private setAside: string | null
  /** Where a vibe's medium sits on the master, right behind its plate. */
  readonly vibeStage: VibeStage
  /** The filter the Tone dial of a performance moves, after the vibe's stage. At rest the mix goes straight across. */
  readonly toneStage: ToneStage
  /**
   * The master as its effects alone: the bus itself in every other respect,
   * with the vibe's stage and the Tone filter left out of `inserts`
   * (`master-stages.ts`). Whatever reads, counts or places the master's
   * effects goes by this one.
   */
  readonly masterEffects: Engine['master']
  /**
   * The library's engine with `masterEffects` as its master, for the kit
   * where it draws the master's chain: it tells the master by being handed
   * the engine's own.
   */
  readonly effectsEngine: Engine
  // A sine core of the engine's own, straight into the master: its sample
  // voice auditions a sound whatever instrument the keys play.
  private readonly audition: InstrumentDevice
  // The level the browser's previews are heard at: its Preview volume, as a gain.
  private previewLevelValue = 1
  // The row of the browser being heard, at the preview level and following it. The brush heard
  // while painting is the audition voice's: it is as loud as the stroke will be.
  private heard: HeardSample | null = null
  // Which sample currently occupies the audition voice.
  private voiceSampleId: number | null = null
  // Bumped by every instrument pick so a slower, older pick cannot land last.
  private instrumentPick = 0
  // Built-in devices that have been made once, and whether each plays notes: none is tried twice.
  private readonly tried = new Map<string, boolean>([[BUILT_IN_INSTRUMENT, true]])
  private instrumentSampleId: number | null = null
  // The instrument that was last handed the brush's sound, so a new one gets it too.
  private fedInstrument: NoteDevice | null = null
  // The made instrument the Zone Sampler plays, the device that was last handed it, and how that load went.
  private zoneInstrumentValue: ZoneInstrument | null = null
  /** Counts each made instrument handed over: one whose sounds were edited is another load of the same id. */
  private zoneInstrumentLoad = 0
  private zonesFed: { device: NoteDevice; zones: ZoneInstrument } | null = null
  private zonePlanValue: ZonePlan | null = null
  // `notesDelivered` calls waiting for a sine core's answer, by the id each sent.
  private readonly syncs = new Map<
    number,
    { done: () => void; timer: ReturnType<typeof setTimeout> }
  >()
  private nextSync = 0
  // The sine cores whose port already hands their answers to `syncs`.
  private readonly answering = new WeakSet<InstrumentDevice>()
  private sampleInstruments: ReadonlySet<string> = SAMPLE_DEVICE_IDS
  private earDevices: TakeRecorderOptions = {}
  private inputStream: MediaStream | null = null
  // The node played in as the live input in place of a stream; it is its owner's to end.
  private inputNode: AudioNode | null = null
  private inputFormat: InputFormat | null = null
  private inputModeValue: InputMode = 'stereo'
  // Where the devices of the live input meet, each after its own channels: the input as it comes in.
  private inputJoin: GainNode | null = null
  // A second device playing in beside the first: its capture, its channels, its own level and its meter.
  private second: SecondInput | null = null
  private inputMeter: InputMeter | null = null
  private takeRecorder: TakeRecorder | null = null
  private loopRecorderValue: LoopRecorder | null = null
  // Takes are recorded after the input's effects and level unless asked for dry.
  private recordWetValue = true
  // The capture that is always on, the buffer it rolls into, and what they listen to.
  private keepRecorder: TakeRecorder | null = null
  private keepBufferValue: KeepBuffer | null = null
  private keepSourceValue: KeepSource = 'played'
  // The second capture: the live input, while Keep listens to everything that is played.
  private keepInputRecorder: TakeRecorder | null = null
  private keepInputBufferValue: KeepBuffer | null = null
  // A take is being recorded: the buffer that listens to what it is recorded from hears nothing.
  private taking = false
  // The voice at the live input only plays the Keys (Sing): its microphone is in no take.
  private voiceOnlyValue = false
  // What the take recorder was last pointed at: a recording under way goes over when it changes.
  private takenFrom: TakeSource = 'input'
  // Listens to the input for what is sung into it: a capture of its own, in small chunks.
  private singRecorderValue: TakeRecorder | null = null
  // The record modes' own voices, made on first use: none of them is in the arrangement.
  private readonly recordVoices = new Map<RecordVoiceKind, Promise<RecordVoice>>()
  // The record modes' own ears, made on first use, and what each listens to now.
  private readonly modeEars = new Map<ModeEar, { recorder: TakeRecorder; source: ModeSource | null; tapped: boolean }>()
  private readonly modeEarsMaking = new Map<ModeEar, Promise<TakeRecorder>>()
  // The heads that play a reel, made on first use.
  private readonly reelHeads = new Map<ReelHead, Promise<ReelPlayer>>()
  // The voice a call is played on, by the instrument it is a copy of.
  private callVoiceValue: { key: string; voice: Promise<NoteDevice | null> } | null = null
  // True while the keep capture is one of the master's taps: the master hands out copies of its output itself.
  private keepTapped = false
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
  // True while a tempo change is being written: every stroke moves, and none of them is an edit.
  private retiming = false
  // The loop the transport was last put for: a text that is another's for another stretch of the piece
  // (`playedKeyOf`), where it starts on the timeline, and where the playhead was on the timeline when it
  // became another, until the transport has been put back there.
  private loopKey: string
  private loopFromSec: number
  private loopMove: { pieceSec: number } | null = null
  private readonly rejoinDue = new Map<string, number>()
  // What each hand on the timeline's speed asks of it; the product is the transport's rate.
  private readonly speeds = new Map<string, number>()
  private runPassValue: number | null = null
  private rejoinTimer: ReturnType<typeof setTimeout> | null = null
  private readonly renderListeners = new Set<() => void>()
  private renderCountValue = 0
  private readonly stopFollowing: () => void
  private preview: { source: AudioBufferSourceNode; gain: GainNode; follows: boolean; glide: PreviewGlide } | null = null
  // Set while the audition voice plays a sample: when the sound will have run its length.
  private sampleEnd: ReturnType<typeof setTimeout> | null = null
  // Keeps the level the master limiter's Auto gain found the piece's own (`found-level.ts`).
  private readonly foundLevel: FoundLevel
  private readonly stopFollowingPlugins: () => void
  private readonly stopFollowingTransport: () => void
  /** The click, made the first time it is switched on. */
  private metronome: Metronome | null = null
  private readonly stopFollowingMaster: () => void
  // The vibe the graph was last told to be, and the room waiting for it to rest.
  private vibeValue: VibeSetting = NO_VIBE
  private vibeRoomTimer: ReturnType<typeof setTimeout> | null = null
  private vibeRoomWaiting: (() => void) | null = null
  private vibeSettled: Promise<void> = Promise.resolve()
  // A device the stages are put behind by hand, where the master's effects are not the document's (a render).
  private stagesBehind: Device | null = null
  // Where the Space dial of a performance stands: the reverb's mix follows the arrangement through it.
  private performSpaceValue = PERFORM_SPACE_REST
  // Where the graph has it, which is behind the dial while a morph takes it there, and that travel.
  private spaceOnGraph = PERFORM_SPACE_REST
  private spaceTravel: ReturnType<typeof setInterval> | null = null
  /** What the keys are tuned against now, for the notes a note maker writes: the page says. */
  keysTuning: () => KeyTuning = () => EQUAL_TUNING
  // What stands in front of the instrument: with no note maker the keys go straight through.
  private readonly keysMaker = new KeysMaker({
    now: () => this.context.currentTime,
    tuning: () => this.keysTuning(),
    scale: () => makerLevelScale(this.keyGain),
    out: {
      noteOn: (noteId, frequency, gain, part) => this.instrumentNoteOn(noteId, frequency, gain, part),
      noteOff: (noteId, part) => this.instrumentNoteOff(noteId, part),
      noteFinger: (noteId, axis, value) => this.instrumentNoteFinger(noteId, axis, value),
    },
  })
  // The instruments of the maker's voices that have one of their own, and the strip they play into.
  private readonly makerParts = new Map<string, { device: NoteDevice; asked: string }>()
  private makerPartsStrip: ChannelStrip | null = null
  private makerPartsPick = 0
  private makerPartsAsked = '{}'
  private makerPartsSettled: Promise<void> = Promise.resolve()
  private readonly makerTails = new Set<{ device: NoteDevice; timer: ReturnType<typeof setTimeout> }>()
  /** The instrument that was last asked whether it hears fingers, and what it said. */
  private fingersOf: { device: Device | null; hears: boolean } = { device: null, hears: false }
  /** The instrument the keys were on when they were last followed: another one has let go of what it held. */
  private makerInstrument: NoteDevice | null = null

  /** What a change of desks goes through; null on an engine that renders to a file. */
  private readonly desks: DeskChanges | null

  private constructor(
    context: AudioContext,
    engine: Engine,
    document: ScoreDocument,
    played: ScoreDocument,
    renderer: ScoreRenderer,
    unplayable: string | null,
    vibeStage: VibeStage,
    toneStage: ToneStage,
    audition: InstrumentDevice,
    desks: DeskChanges | null = null,
  ) {
    this.desks = desks
    this.context = context
    this.engine = engine
    this.document = document
    this.played = played
    this.renderer = renderer
    this.setAside = unplayable
    this.clips = renderer.group(CLIPS_GROUP)
    this.vibeStage = vibeStage
    this.toneStage = toneStage
    this.masterEffects = withoutStages(engine.master, (device) => device === vibeStage || device === toneStage)
    this.effectsEngine = withMaster(engine, this.masterEffects)
    this.audition = audition
    this.fedInstrument = this.synth.device
    this.foundLevel = new FoundLevel({
      limiters: () => this.listeningLimiters(),
      outputLevel: () => this.outputLevel(),
      playing: () => engine.transport.state === 'playing',
    })
    // Made once the group and the instrument above were found: an arrangement that did not render
    // has neither, and nothing may be left listening to the document when this throws for it.
    this.arbiter = new Arbiter(document, { renderer })
    // The clips the graph has are the played document's: under a loop brace a stroke is cut and laid elsewhere.
    this.strokeEdits = new StrokeEdits(played.score)
    this.loopKey = playedKeyOf(document.score)
    this.loopFromSec = playedBraceOf(document.score)?.startSec ?? 0
    // Registered after the renderer's own listener, so by the time this one
    // asks, the render the change caused is already queued.
    this.stopFollowing = document.onChange((change) => {
      // Another piece took the field: an instrument or a preset still being tried was picked
      // for the one that left, and is not an edit of this one.
      if (change.kind === 'load') {
        this.instrumentPick += 1
        // And the level the master limiter found was the level of the one that left.
        this.foundLevel.anotherPiece()
      }
      this.followPlayedLoop(change.kind === 'load')
      this.noteStrokeEdits()
      this.followVibe()
      this.followMaker()
      void this.announceRender()
    })
    // Play and a jump both enter everything under the playhead as it now is:
    // edits from before them have nothing left to be entered for.
    this.runPassValue = engine.transport.anchor?.iteration ?? null
    // A voice over goes in at the master's limiter, which is another device once the chain is edited or a piece is loaded.
    this.stopFollowingMaster = engine.master.onChange((change) => {
      if (change.kind === 'inserts') this.placeVoiceOver()
    })
    this.stopFollowingTransport = engine.transport.onChange((change) => {
      if (change.reason === 'start' || change.reason === 'seek') this.forgetStrokeEdits()
      if (change.reason === 'start') this.foundLevel.played()
      else if (change.reason === 'stop' || change.reason === 'pause' || change.reason === 'end') {
        this.foundLevel.stopped()
        // A sound auditioned beside the piece is heard alone from here: what it does to the level now is its own doing.
        if (this.preview !== null || this.sampleEnd !== null || this.heard !== null) this.foundLevel.auditionBegan()
      }
      // A change of speed pins the transport again where it is: nothing started or moved.
      if (change.reason !== 'rate') this.runPassValue = engine.transport.anchor?.iteration ?? null
    })
    // A knob turned in a plug-in's own window is an edit like any other: it
    // goes into the arrangement, so it is saved and can be undone. What the
    // plug-in holds besides its knobs is kept there too, as it changes.
    this.stopFollowingPlugins = followNativeEdits(document, renderer, {
      label: (plugin, param) => `${plugin}: ${param}`,
      onStateError: (error) =>
        console.warn('Ambient Town: a plug-in did not hand over its state', error),
    })
  }

  /**
   * Opens the context the engine runs on and asks it to run. A browser that
   * holds audio until the page has been used leaves it suspended, and may
   * never settle that first `resume`: nothing waits on it. The graph is built
   * on a suspended context all the same, and a `resume` from a click or a key
   * press lets it sound.
   *
   * `output` names the device to play to and the buffer to ask it for; left
   * out, it is the system's output with the smallest buffer it gives.
   */
  static openContext(output: OutputOptions = DEFAULT_OUTPUT): AudioContext {
    // On an iPhone or an iPad: sound whatever the ring switch says, as a music app does.
    preferPlaybackSession()
    // The smallest buffer the device gives unless a larger one was asked for, on the device chosen.
    const context = openOutputContext(output)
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
    // What the graph is made from: the arrangement's own document unless the page hands in the piece as its loop brace has it.
    const played = devices.played ?? document
    loadInstrumentsWith(context, devices.instrument)
    const audition = await createInstrument(context, devices.instrument)
    registerStockWasmDevices(engine.devices)
    // The plate as this caller makes it, wherever a piece has one, and with the Space dial of a
    // performance under its Mix (`space-dial.ts`): the master's is the one the dial turns.
    const { plate } = devices
    engine.devices.register(
      {
        ...PLATE_REVERB_DESCRIPTOR,
        create: async (context, options) =>
          withSpace(await createPlateReverb(context, { ...plate, ...(options as Parameters<typeof createPlateReverb>[1]) })),
      },
      { replace: true },
    )
    // The sine core is an instrument like the library's: an arrangement names it.
    if (!engine.devices.has(BUILT_IN_INSTRUMENT)) engine.devices.register(SINE_DESCRIPTOR)
    devices.register?.(engine.devices)
    // A change of desks is not heard as one: the mix dips for it, and a strip that comes by itself crosses over from the sound as it was (`desk-seam.ts`).
    const desks = DeskChanges.of(context, engine.master)
    desks?.register(engine.devices)
    // Whatever plug-in the arrangement names and nothing above brought: a
    // stand-in, so the arrangement plays and keeps the plug-in's settings.
    registerMissingNativeDevices(document.score, engine.devices)
    audition.output.connect(engine.master.input)
    const vibeStage = new VibeStage(context, (params) =>
      engine.devices.create(MEDIUM_DEVICE, context, { params: { ...params } }),
    )
    engine.master.addInsert(vibeStage)
    const toneStage = new ToneStage(context)
    engine.master.addInsert(toneStage)

    let unplayable = makePlayable(document, engine)
    // The page is up while the rest of this waits, with no engine yet to ask whether another piece
    // can be played here (`playable`): a session opened now, or the account's newer save coming by
    // itself, is loaded as it is. Each one is brought up to this build as the first was.
    let loaded = false
    const stopNoting = document.onChange((change) => {
      if (change.kind === 'load') loaded = true
    })
    const didNotRender = (error: unknown): void =>
      console.error('Ambient Town: the arrangement did not render', error)
    const bringUpLoaded = async (renderer: ScoreRenderer): Promise<void> => {
      // Setting a piece aside loads the empty arrangement, which goes round once more and needs nothing.
      while (loaded) {
        loaded = false
        registerMissingNativeDevices(document.score, engine.devices)
        // The first piece set aside is the one a copy is kept of: it was the browser's own and is
        // nowhere else, where a session opened since is still in its file or its account.
        const aside = makePlayable(document, engine)
        unplayable = unplayable ?? aside
      }
      // Asked for outright: where a stand-in was all it lacked the document has not changed, and
      // the renderer, which could not make it as it came, has nothing new to follow.
      await renderer.render(played.score).catch(didNotRender)
      await renderer.whenIdle()
    }
    let live: LiveEngine | null = null
    try {
      // The app fetches and decodes samples itself (it wants their peaks and
      // kind for the field), so the renderer is told not to.
      const follows: ScoreRenderer[] = []
      const shown = desks?.follow(played, async () => {
        // The renderer takes a change up in the turn after it is told of it.
        await Promise.resolve()
        await follows[0]?.whenIdle()
        // The rest of what a render brings that touches the master's chain, while nothing of it is heard.
        live?.putMasterInOrder()
      })
      const renderer = loadScore(engine, shown ?? played, {
        instrumentTailSec: INSTRUMENT_TAIL_MS / 1000,
        resolveSource: () => undefined,
        onError: didNotRender,
      })
      follows.push(renderer)
      await renderer.whenIdle()
      while (loaded) await bringUpLoaded(renderer)

      live = new LiveEngine(
        context,
        engine,
        document,
        played,
        renderer,
        unplayable,
        vibeStage,
        toneStage,
        audition,
        desks,
      )
      if (devices.sampleInstruments) live.sampleInstruments = devices.sampleInstruments
      if (devices.ears) live.earDevices = devices.ears
      // The master's plate was made after the stages: they go behind it before the first sound.
      live.placeStages()
      // The vibe the arrangement was saved with is there before the first sound.
      live.followVibe({ settle: false })
      live.followMaker()
      await live.whenVibeSettled()
      await live.whenMakerSettled()
      // And one that came while the vibe was made: from here the page has the engine to ask.
      while (loaded) {
        await bringUpLoaded(renderer)
        live.setAside = unplayable
      }
      live.placeStages()
      return live
    } catch (error) {
      // Nobody is handed an engine that was not built (an arrangement with a device that does not
      // load renders nothing to build on), so what was made of it is taken down here. Left
      // standing, its renderer goes on following the arrangement on a graph nobody hears: every
      // edit of the piece is tried on it again, and each Retry adds another.
      if (live) live.dispose()
      else {
        audition.dispose()
        desks?.dispose()
        vibeStage.dispose()
        toneStage.dispose()
        engine.dispose()
      }
      throw error
    } finally {
      stopNoting()
    }
  }

  // Following the document -----------------------------------------------------

  /**
   * Another arrangement as this engine can play it, for the document to take
   * in place of its own (a saved session being opened): brought up to this
   * build like one read when the page opens, with a stand-in for any plug-in
   * it names that is not here. Null when it cannot be played, and then
   * nothing has changed. The graph follows once the document loads it.
   */
  playable(score: Score): Score | null {
    registerMissingNativeDevices(score, this.engine.devices)
    const scratch = new ScoreDocument(score)
    return bringUpToDate(scratch, this.engine.devices) ? scratch.score : null
  }

  /** Resolves once the graph reflects every change made to the document so far. */
  async whenRendered(): Promise<void> {
    await Promise.resolve()
    // A change of desks waits for the way out to close before the graph is told of it.
    await this.desks?.whenChanged()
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

  /** What a render leaves to do on the master. */
  private putMasterInOrder(): void {
    // A plate, or the sum of a desk, that came or went leaves the stages out of place.
    this.placeStages()
    // A plate that was made anew has the Space dial at rest: it is put where the performance has it.
    this.writeSpace(this.spaceOnGraph)
  }

  private async announceRender(): Promise<void> {
    await this.whenRendered()
    // Closed while the graph caught up: there is nothing left to tell of.
    if (this.renderer.isDisposed) return
    // Ahead of whoever taps the master's chain below.
    this.putMasterInOrder()
    this.settleStandIns()
    // A track that was rebuilt has a strip the keep buffer is not listening to yet.
    this.tapKeep()
    this.tapTake()
    this.tapModeEars()
    // An instrument that was not there a moment ago (picked, undone back to) has not heard of the brush.
    const instrument = this.synth.device
    if (instrument !== this.fedInstrument) {
      this.fedInstrument = instrument
      this.feedInstrument()
    }
    // A kit takes the keys as they are, and a track that was made anew has another strip.
    this.followInstrument()
    this.placeMakerParts()
    this.applyMaker()
    this.renderCountValue += 1
    for (const listener of [...this.renderListeners]) listener()
  }

  /**
   * The document changed, and with it perhaps the stretch of the piece the
   * loop comes round on: a brace put around a part, moved, taken off, or the
   * loop switched off (`audio/loop-brace.ts`). The transport counts its
   * seconds from the start of the loop that plays, so the same number is
   * another place on the timeline now. Where it stood on the timeline is read
   * here, while it still counts in the loop before, and it is put back there
   * once the graph has the piece as the new loop has it (`placeInPlayedLoop`):
   * at the same place if that is inside the loop, and at the loop's start if
   * not. A change of tempo moves the brace's seconds and not its beats, and
   * is none of this: the renderer stretches the transport with the strokes.
   * Another piece taking the field (`loaded`) has no place to keep: it starts
   * at the start of its own loop.
   *
   * The transport is moved only once the graph has the strokes where the new
   * loop has them, and not when the renderer tells the transport the loop's
   * new length just before: a seek then would enter what is under the
   * playhead from the strokes as they were, and forget the ones about to be
   * moved, so a stroke under the playhead would fall silent until the loop
   * next came round.
   */
  private followPlayedLoop(loaded: boolean): void {
    // An engine handed the arrangement itself plays the piece whole, whatever its brace.
    if (this.played === this.document) return
    const score = this.document.score
    const key = playedKeyOf(score)
    const fromSec = playedBraceOf(score)?.startSec ?? 0
    if (key === this.loopKey) {
      this.loopFromSec = fromSec
      // Another piece with the very loop a move still waits for: the place kept was the piece before's.
      if (loaded && this.loopMove) this.loopMove = { pieceSec: fromSec }
      return
    }
    // A second change before the graph took the first: the transport still counts in the loop it had.
    if (loaded) this.loopMove = { pieceSec: fromSec }
    else this.loopMove ??= { pieceSec: this.loopFromSec + this.engine.transport.position().positionSec }
    this.loopKey = key
    this.loopFromSec = fromSec
    void this.whenRendered().then(() => this.placeInPlayedLoop())
  }

  /**
   * Whether the piece plays on another loop than the transport yet counts in:
   * a loop brace came, went or moved, and the graph has not taken it. For
   * those few moments the transport's seconds cannot be read as a place on
   * the timeline, and whoever draws the playhead leaves it where it is.
   */
  get betweenLoops(): boolean {
    return this.loopMove !== null
  }

  /**
   * Puts the transport where the playhead was on the timeline before the loop
   * that plays became another (`followPlayedLoop`), once the graph has the
   * piece as that loop has it: the seek enters what is under the playhead
   * there, from the strokes as they now lie.
   */
  private placeInPlayedLoop(): void {
    const move = this.loopMove
    if (!move || this.renderer.isDisposed) return
    this.loopMove = null
    this.engine.transport.seek(secInLoop(playedBraceOf(this.document.score), move.pieceSec))
    // What Keep holds was played against the loop that was: it cannot be laid where it sounded on this one.
    this.keepBufferValue?.anotherLoop()
    this.keepInputBufferValue?.anotherLoop()
  }

  /**
   * The document changed. Strokes that are new, or changed in a way a
   * sounding voice cannot follow (moved, lengthened, trimmed, refaded,
   * reversed, unmuted), are kept until the edits rest, then entered afresh:
   * one the playhead is inside is heard at once, as it now is, instead of
   * when its start next comes round.
   */
  private noteStrokeEdits(): void {
    const edited = this.strokeEdits.changed(this.played.score)
    // A tempo change moves every stroke with the timeline under it: what
    // sounds goes on sounding (`retime`), so there is nothing to enter afresh.
    if (edited.length === 0 || this.retiming) return
    for (const { clipId, sampleId } of edited) this.rejoinDue.set(clipId, sampleId)
    if (this.rejoinTimer !== null) clearTimeout(this.rejoinTimer)
    this.rejoinTimer = setTimeout(() => {
      this.rejoinTimer = null
      void this.rejoinEdited()
    }, REJOIN_SETTLE_MS)
  }

  /**
   * The field's tempo is changing. `change` writes it to the document, with
   * every stroke moved to where its beat now is; `ratio` is the old tempo
   * over the new one, which is what every time on the timeline is multiplied
   * by. The engine takes the two as one thing: the playhead stays on its
   * beat, strokes that sound go on sounding, and starts still to come fall on
   * their beats at the new tempo.
   */
  retime(ratio: number, change: () => void): void {
    if (this.renderer.isDisposed) {
      change()
      return
    }
    const before = this.document.score
    this.retiming = true
    try {
      change()
    } finally {
      this.retiming = false
    }
    // Told only once the document did change: the stretch is for the render that change causes.
    if (this.document.score !== before) this.renderer.stretchTimeline(ratio)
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

  // The timeline's speed --------------------------------------------------------

  /** How fast the timeline runs against the clock: 1 unless something has a hand on it. */
  /**
   * The loop pass the timeline was on when it last started or was moved; null
   * while it does not play. The transport's anchor says the same until the
   * speed changes, which pins it again on the pass the timeline is in. The
   * chords do not count from this any more: they follow the transport's own
   * counted pass, which holds through a change of speed as well.
   */
  get runPass(): number | null {
    return this.runPassValue
  }

  get speed(): number {
    return this.engine.transport.rate
  }

  /**
   * True while the timeline has to run at the clock's own speed: a take is
   * being recorded, or a layer just recorded is still playing its first time
   * round in place of its stroke. Both are placed by the clock.
   */
  get speedHeld(): boolean {
    if (this.loopRecorderValue && this.loopRecorderValue.state !== 'idle') return true
    const now = this.context.currentTime
    for (const { bridge } of this.standIns.values()) if (bridge.playingAt(now)) return true
    return false
  }

  /**
   * Runs the timeline `factor` times as fast for `source` (a hand on the tape
   * is "tape"; anything else that moves the speed takes a name of its own),
   * from now on and without a jump. Each source has its own factor and the
   * timeline runs at their product, so two of them do not undo each other; 1
   * takes a source's hand off. The strokes play as tape does, higher and
   * sooner or lower and later. False, and nothing changes, while the speed is
   * held (`speedHeld`) or when `factor` is not a positive number.
   */
  setSpeed(source: string, factor: number): boolean {
    if (!Number.isFinite(factor) || factor <= 0) return false
    if (factor !== 1 && this.speedHeld) return false
    if (factor === 1) this.speeds.delete(source)
    else this.speeds.set(source, factor)
    this.applySpeed()
    return true
  }

  /** What `source` last asked of the speed; 1 when it has no hand on it. */
  speedOf(source: string): number {
    return this.speeds.get(source) ?? 1
  }

  /** Takes every hand off: the timeline runs at the clock's speed. */
  private steadySpeed(): void {
    this.speeds.clear()
    this.applySpeed()
  }

  private applySpeed(): void {
    let rate = 1
    for (const factor of this.speeds.values()) rate *= factor
    this.engine.transport.setRate(Math.min(MAX_SPEED, Math.max(MIN_SPEED, rate)))
  }

  /**
   * A key of the keys: into the piece's note maker where it has one, and else straight to the instrument.
   * `key` is which key it is where the id does not say it: a finger's own voice (`finger-voices.ts`).
   */
  noteOn(noteId: number, frequency: number, gain = 0.5, key?: number): void {
    this.followInstrument()
    this.keysMaker.noteOn(noteId, frequency, gain, key)
  }

  /** A finger bends, presses or slides one note of the keys. Nothing where a note maker plays, or the instrument has no fingers. */
  noteFinger(noteId: number, axis: FingerAxis, value: number): void {
    this.followInstrument()
    this.keysMaker.noteFinger(noteId, axis, value)
  }

  noteOff(noteId: number): void {
    this.followInstrument()
    this.keysMaker.noteOff(noteId)
  }

  /**
   * A note as the instrument is sent it, past the note maker: what the maker
   * wrote, and the notes of a bounce, which were written ahead of time. `part`
   * is a voice of the maker that may have an instrument of its own.
   */
  instrumentNoteOn(noteId: number, frequency: number, gain = 0.5, part?: string): void {
    // What is played is remembered with its sound, so the field can show the
    // notes; a Keep waiting for the keys to ring out ends at the next one.
    if (this.keepChannel === 'keys') {
      this.keepBufferValue?.noteOn(noteId, 69 + 12 * Math.log2(frequency / 440), gain)
    }
    const own = part === undefined ? undefined : this.makerParts.get(part)
    if (own) own.device.noteOn(noteId, frequency, gain)
    else this.synth.noteOn(noteId, frequency, gain)
  }

  /** Whether a finger on a key bends, presses and slides its note now: the instrument hears fingers, and no note maker writes the notes. */
  get fingers(): boolean {
    return !this.makerPlays && this.instrumentFingers
  }

  /** Whether what the keys are on hears fingers. A stock instrument takes the call whether it does or not, so its descriptor is asked. */
  private get instrumentFingers(): boolean {
    const { device } = this.synth
    if (device !== this.fingersOf.device) {
      const hears = device instanceof WasmDevice ? this.engine.devices.get(device.id)?.fingers === true : device.noteFinger !== undefined
      this.fingersOf = { device, hears }
    }
    return this.fingersOf.hears
  }

  /** A finger on a note, past the note maker as `instrumentNoteOn` is. */
  instrumentNoteFinger(noteId: number, axis: FingerAxis, value: number): void {
    // An instrument that does not hear the finger did not bend: what is kept is what sounded.
    if (!this.instrumentFingers) return
    if (this.keepChannel === 'keys') this.keepBufferValue?.noteFinger(noteId, axis, value)
    this.synth.noteFinger(noteId, axis, value)
  }

  instrumentNoteOff(noteId: number, part?: string): void {
    if (this.keepChannel === 'keys') this.keepBufferValue?.noteOff(noteId)
    const own = part === undefined ? undefined : this.makerParts.get(part)
    if (own) own.device.noteOff(noteId)
    else this.synth.noteOff(noteId)
  }

  // Note maker ---------------------------------------------------------------

  /** The note maker the piece keeps in front of its instrument; null for none. */
  get maker(): PatchMaker | null {
    return makerFrom(this.document.score.meta?.[MAKER_META])
  }

  /** The key a note maker of the piece counts its steps in. */
  get makerKey(): MakerKey {
    return makerKeyOf(scaleLockFrom(this.document.score.meta?.[KEY_META]))
  }

  /** Whether the piece's note maker writes the notes: there is one, it is on and known here, and the instrument is no kit. */
  get makerPlays(): boolean {
    return this.keysMaker.playing !== null
  }

  /** The voices of the maker that play an instrument of their own, as it is loaded. */
  get makerPartsLoaded(): readonly string[] {
    return [...this.makerParts.keys()]
  }

  /** Resolves once every instrument the maker's voices ask for is loaded, or known not to load. */
  whenMakerSettled(): Promise<void> {
    return this.makerPartsSettled
  }

  /**
   * Sets the note maker, or takes it out with null, as one edit of the
   * arrangement and one undo step. False when it is set so already, or the
   * arbiter did not let it in.
   */
  setMaker(maker: PatchMaker | null, label: string, author?: Author): boolean {
    if (sameMaker(maker, this.maker)) return false
    return this.write({ type: 'score.setMeta', patch: { [MAKER_META]: makerEntry(maker) } }, label, author)
  }

  /**
   * The document changed, and with it perhaps the maker: its controls and
   * its key are told at once, and the instruments of its voices are made.
   */
  private followMaker(): void {
    // Asked for again only when they change: one that does not load is told of once, and a knob of the maker in hand stops no load.
    const asked = JSON.stringify(this.maker?.parts ?? {})
    if (asked !== this.makerPartsAsked) {
      this.makerPartsAsked = asked
      this.makerPartsSettled = this.followMakerParts()
    }
    this.applyMaker()
  }

  private applyMaker(): void {
    const maker = this.maker
    // A part that is being loaded plays the main instrument meanwhile.
    this.keysMaker.set(maker, this.makerKey, this.makerPartsLoaded, isKitInstrument(this.instrumentId))
  }

  /** The instrument was swapped since the last note: it let go of what it held, so the keys are forgotten here too. */
  private followInstrument(): void {
    const instrument = this.synth.device
    if (instrument === this.makerInstrument) return
    const before = this.makerInstrument
    this.makerInstrument = instrument
    if (before !== null) this.keysMaker.forget()
  }

  private async followMakerParts(): Promise<void> {
    const maker = this.maker
    const asked = new Map(Object.entries(maker?.parts ?? {}).map(([part, device]) => [part, { device, asked: JSON.stringify(device) }]))
    const pick = ++this.makerPartsPick
    for (const [part, there] of [...this.makerParts]) {
      if (asked.get(part)?.asked === there.asked) continue
      this.makerParts.delete(part)
      this.applyMaker()
      this.releaseMakerPart(there.device)
    }
    await Promise.all(
      [...asked].map(async ([part, { device, asked: key }]) => {
        if (this.makerParts.has(part)) return
        try {
          const made = await createMakerPart(this.engine.devices, this.context, device)
          // Another maker was set meanwhile, or the engine is gone.
          if (pick !== this.makerPartsPick || this.renderer.isDisposed) {
            made.dispose()
            return
          }
          this.makerParts.set(part, { device: made, asked: key })
          this.placeMakerParts(made)
          this.applyMaker()
        } catch (error) {
          console.warn(`Ambient Town: the ${part} voice of the note maker could not be given ${device.deviceId}`, error)
        }
      }),
    )
  }

  /** The parts' instruments play into the Keys' own strip, before its effects; a strip that was made anew is connected again. */
  private placeMakerParts(only?: NoteDevice): void {
    const strip = this.synth.strip
    const all = strip !== this.makerPartsStrip
    this.makerPartsStrip = strip
    for (const { device } of this.makerParts.values()) if (all || device === only) strip.connectSource(device.output)
  }

  /** A part's instrument rings out behind what takes over, and is then taken down. */
  private releaseMakerPart(device: NoteDevice): void {
    this.makerPartsStrip?.forgetSource(device.output)
    const tail = {
      device,
      timer: setTimeout(() => {
        this.makerTails.delete(tail)
        device.dispose()
      }, INSTRUMENT_TAIL_MS),
    }
    this.makerTails.add(tail)
  }

  /**
   * Resolves once the audio thread has taken in the notes sent so far. A
   * running context gets there by itself; a bounce needs to know, since a
   * render that is let go on before a note has arrived plays it late or never.
   *
   * A sine core answers on its own port, where notes sent to it are ahead in
   * the queue. Notes to a library instrument travel on another port: there
   * one answer from the audition core was enough in Chrome every time it was
   * measured, and a second gives them one more turn of the audio thread.
   */
  async notesDelivered(): Promise<void> {
    const device = this.synth.device
    if (this.instrumentId === BUILT_IN_INSTRUMENT) {
      await this.sync(device as InstrumentDevice)
      // The voices of a note maker may play library instruments beside it.
      if (this.makerParts.size === 0) return
    }
    await this.sync(this.audition)
    await this.sync(this.audition)
    // A hosted plug-in's notes go to another process; it says when they have left.
    await device.notesDelivered?.()
  }

  private sync(core: InstrumentDevice): Promise<void> {
    if (!this.answering.has(core)) {
      this.answering.add(core)
      // Nothing else listens to a sine core's port.
      core.node.port.onmessage = (event: MessageEvent<InstrumentReply>) => {
        if (event.data.type !== 'synced') return
        this.syncs.get(event.data.id)?.done()
      }
    }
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
      core.postMessage({ type: 'sync', id } satisfies InstrumentMessage)
    })
  }

  /**
   * The live input (a mic, an instrument): its strip and effects are the
   * arrangement's, and its audio the device's, attached while the input is on.
   */
  get input(): LiveInputTrack {
    return this.renderer.liveInput(INPUT_TRACK)
  }

  // Instrument ---------------------------------------------------------------

  /** The track the keys play: its instrument, strip and effects are the arrangement's. */
  get synth(): InstrumentTrack {
    return this.renderer.instrument(SYNTH_TRACK)
  }

  /** What the keys play: `BUILT_IN_INSTRUMENT` or a registry device id. */
  get instrumentId(): string {
    const playing = instrumentOf(this.renderer.rendered ?? this.document.score)
    return playing?.deviceId ?? BUILT_IN_INSTRUMENT
  }

  /** The gain for a key press without velocity, for the current instrument. */
  get keyGain(): number {
    return this.instrumentId === BUILT_IN_INSTRUMENT ? SINE_KEY_GAIN : INSTRUMENT_KEY_GAIN
  }

  /**
   * Put another instrument on the synth track; its level, pan and effects
   * stay. The pick is an edit of the arrangement, so it is saved with it and
   * is one undo step, and the instrument that left rings out behind the new
   * one. Resolves true when this call swapped the instrument, false when it
   * was the one already playing and nothing comes with it, a later pick took
   * over, or something else holds the instrument. `params` are what the
   * instrument starts on, and `state` a hosted plug-in's own state; without
   * them it starts on its defaults. `author` is who picked it when that is
   * not the person at the screen (an agent): the edit is theirs in the
   * arrangement's history.
   */
  async setInstrument(
    id: string,
    params?: Readonly<Record<string, number>>,
    state?: string,
    author?: Author,
  ): Promise<boolean> {
    // The instrument already playing is a no-op when the pick is the id
    // alone; with params or state it still has to land, as a preset of the
    // instrument coming in is picked while the track holds the one before it
    // and the pick before it has already put that instrument on the score.
    const idAlone = params === undefined && state === undefined
    const pick = ++this.instrumentPick
    if (idAlone && id === instrumentOf(this.document.score)?.deviceId) return false
    await this.proveInstrument(id)
    // A later pick was made while this one was tried: that one decides.
    if (pick !== this.instrumentPick) return false
    const playing = instrumentOf(this.document.score)
    if (!playing || (idAlone && playing.deviceId === id)) return false
    const descriptor = this.engine.devices.describe(id)
    const label = `Play ${descriptor.name}`
    const starts = { ...(id === BUILT_IN_INSTRUMENT ? { gain: SINE_GAIN } : {}), ...params }
    const replace: Operation = {
      type: 'device.replace',
      id: playing.id,
      device: {
        id: freshDeviceId(this.document.score, id),
        deviceId: id,
        // One with a clock of its own starts with the piece's.
        params: paramsWithClock(this.document.score, descriptor, starts),
        bypass: false,
        ...(state === undefined ? {} : { state }),
      },
    }
    const tuning = this.presetTuningOps()
    const applied = this.write(tuning.length > 0 ? { type: 'batch', label, ops: [replace, ...tuning] } : replace, label, author)
    if (!applied) return false
    await this.instrumentLoaded()
    return true
  }

  /**
   * Call right after an edit that put an instrument on the synth track. A
   * hosted plug-in is only known to load once it is rendered: one that did
   * not is a stand-in that plays nothing, so the keys go back to what they
   * played, unless the arrangement has moved on since, and the caller hears
   * why.
   */
  private async instrumentLoaded(): Promise<void> {
    const edited = this.document.score
    await this.whenRendered()
    const standIn = this.synth.device
    if (!isMissingNativeDevice(standIn)) return
    if (this.document.score === edited) {
      this.arbiter.undo()
      await this.whenRendered()
    }
    throw new Error(standIn.notice)
  }

  /**
   * Refuses what cannot play the keys before the arrangement is told to use
   * it: the renderer would stop at a device that makes no notes or does not
   * load, and leave a document it cannot render.
   */
  private async proveInstrument(id: string): Promise<void> {
    const descriptor = this.engine.devices.describe(id)
    if (descriptor.unavailable) throw new Error(`${descriptor.name} is not available here`)
    if (!(await this.tryDevice(id))) throw new Error(`"${id}" is not an instrument`)
  }

  /**
   * Whether a device plays notes. A built-in one is made once and taken down
   * again to find out, which also finds one that does not load. A hosted
   * plug-in is not loaded twice for it: the host said what it is, and one
   * that fails to load comes back as a stand-in.
   */
  private async tryDevice(id: string): Promise<boolean> {
    const known = this.tried.get(id)
    if (known !== undefined) return known
    const descriptor = this.engine.devices.describe(id)
    if (descriptor.kind === 'native') return descriptor.category === 'instrument'
    const trial = await this.engine.devices.create(id, this.context)
    const plays = isNoteDevice(trial)
    trial.dispose()
    this.tried.set(id, plays)
    return plays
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

  /** The made instrument the Zone Sampler is to play, or null for none. */
  get zoneInstrument(): ZoneInstrument | null {
    return this.zoneInstrumentValue
  }

  /**
   * How the last load of a made instrument went: whether it fits the
   * device's sample memory, how much of it is used, and what was left out to
   * make it fit. Null while no made instrument is loaded.
   */
  get zonePlan(): ZonePlan | null {
    return this.zonePlanValue
  }

  /**
   * The made instrument the Zone Sampler plays: its zones and sounds are
   * handed to the device now if it is under the keys, and again to any Zone
   * Sampler that comes onto the synth track later. One too large for the
   * device's memory loads thinned (stereo to mono, one take of a round robin,
   * one velocity layer, every other key), and the plan says what was left
   * out. Null lets go of it: the brush is the sample instrument's sound again.
   */
  setZoneInstrument(zones: ZoneInstrument | null): ZonePlan | null {
    // Another instrument, or none: how the one before loaded says nothing of it.
    if (zones !== this.zoneInstrumentValue) {
      this.zonePlanValue = null
      this.zoneInstrumentLoad += 1
    }
    this.zoneInstrumentValue = zones
    this.feedInstrument()
    return this.zonePlanValue
  }

  /**
   * Puts a made instrument under the keys: a Zone Sampler of its own on the
   * synth track, and the piece's word of which instrument it plays, as one
   * edit of the arrangement and one undo step. The device is always a new
   * one, so an undo back to another instrument, or to none, never leaves this
   * one's sounds in it. The audio follows through `setZoneInstrument`.
   */
  async playMadeInstrument(
    instrument: MadeInstrumentRef,
    params: Readonly<Record<string, number>> = {},
    author?: Author,
  ): Promise<boolean> {
    const pick = ++this.instrumentPick
    await this.proveInstrument(ZONE_INSTRUMENT)
    if (pick !== this.instrumentPick) return false
    const playing = instrumentOf(this.document.score)
    if (!playing) return false
    const label = `Play ${instrument.name}`
    const applied = this.write(
      {
        type: 'batch',
        label,
        ops: [
          {
            type: 'device.replace',
            id: playing.id,
            device: { id: freshDeviceId(this.document.score, ZONE_INSTRUMENT), deviceId: ZONE_INSTRUMENT, params: { ...params }, bypass: false },
          },
          { type: 'score.setMeta', patch: { [INSTRUMENT_META]: { id: instrument.id, name: instrument.name } } },
          ...this.presetTuningOps(),
        ],
      },
      label,
      author,
    )
    if (!applied) return false
    await this.instrumentLoaded()
    return true
  }

  /**
   * Writes again what the piece says of the made instrument it plays, as one
   * undo step: its own edits of the instrument's sounds (`edits`; left out,
   * it plays the instrument as the library has it), or another instrument
   * of the library in the Zone Sampler that is there, with its knobs as they
   * are. False where the piece plays no made instrument, or the arbiter did
   * not let the edit in. The audio follows through `setZoneInstrument`.
   */
  nameMadeInstrument(instrument: MadeInstrumentRef, label: string, author?: Author): boolean {
    if (!madeInstrumentOf(this.document.score)) return false
    return this.write({ type: 'score.setMeta', patch: { [INSTRUMENT_META]: madeInstrumentEntry(instrument) } }, label, author)
  }

  /** Call when a sample finishes decoding or the instrument changes: the instrument may be waiting for the sound. */
  private feedInstrument(): void {
    const zones = this.zoneInstrumentValue
    if (zones && this.instrumentId === ZONE_INSTRUMENT) {
      const zoned = this.synth.device as ZoneDevice
      // Handed over once a device: a load fades what is sounding and copies every sound again.
      if (this.zonesFed?.device === zoned && this.zonesFed.zones === zones) return
      this.zonesFed = { device: zoned, zones }
      this.zonePlanValue = zones.load && zoned.loadZones ? zoned.loadZones(zones.load.map, zones.load.samples, { overBudget: 'thin' }) : null
      return
    }
    this.zonesFed = null
    if (this.instrumentSampleId === null || !this.sampleInstruments.has(this.instrumentId)) return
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
   * track, and its effects in place of the track's. One edit of the
   * arrangement, so it is saved with it and is one undo step; a preset that
   * names something this build cannot make, or that does not load, changes
   * nothing.
   */
  async loadPreset(preset: Patch, author?: Author): Promise<PresetLoad> {
    const settings = preset.instrument
    if (!settings) throw new Error(`"${preset.name}" has no instrument`)
    // The renderer refuses a document that names a device it cannot make.
    const [issue] = validatePatch(preset, this.engine.devices)
    if (issue) throw new Error(`"${preset.name}" cannot be loaded: ${issue.path} ${issue.message}`)
    // Nor does a load put on a channel what a piece only keeps: a stand-in, or a preset known by name alone.
    const lacking = unknownInPatch(preset, this.engine.devices)
    if (lacking) throw new Error(`"${preset.name}" cannot be loaded: ${lacking}`)
    const pick = ++this.instrumentPick
    await this.proveInstrument(settings.deviceId)
    for (const part of Object.values(preset.maker?.parts ?? {})) await this.proveInstrument(part.deviceId)
    for (const effect of preset.effects) await this.tryDevice(effect.deviceId)
    // Another preset, or a pick in the instrument list, was made meanwhile.
    if (pick !== this.instrumentPick) return 'superseded'
    const swapped = instrumentOf(this.document.score)?.deviceId !== settings.deviceId
    const label = `Load ${preset.name}`
    const params = paramsWithClock(
      this.document.score,
      this.engine.devices.describe(settings.deviceId),
      settings.params ?? {},
      settings.preset,
    )
    const timed = { ...preset, instrument: { ...settings, params } }
    const ops = withFreeDeviceIds(this.document.score, patchInstrumentOps(this.document.score, SYNTH_TRACK, timed))
    // A preset is what plays the notes whole: one with no note maker takes out the one that was there.
    const maker = makerFrom(preset.maker)
    if (!sameMaker(maker, this.maker)) ops.push({ type: 'score.setMeta', patch: { [MAKER_META]: makerEntry(maker) } })
    ops.push(...this.presetTuningOps(preset.tuning))
    const applied = this.write({ type: 'batch', ops, label }, label, author)
    if (!applied) {
      await this.whenRendered()
      return 'superseded'
    }
    await this.instrumentLoaded()
    return swapped ? 'swapped' : 'updated'
  }

  /**
   * What of the Keys' tuning goes with a change of what they play. A preset
   * with a tuning of its own brings it, and it goes again with the preset. One
   * the person gave the Keys stays through every preset that has none.
   */
  private presetTuningOps(tuning?: KeyTuningId): Operation[] {
    const entry = this.document.score.meta?.[TUNINGS_META]
    const was = ownTuningsFrom(entry)[KEYS_TUNED]
    const next = tuning ? { tuning, preset: true as const } : was?.preset ? null : was
    if (sameOwnTuning(was, next)) return []
    return [{ type: 'score.setMeta', patch: { [TUNINGS_META]: withOwnTuning(entry, KEYS_TUNED, next ?? null) } }]
  }

  /** The tuning the Keys have for themselves, or none: what a preset made of them carries. */
  get ownKeysTuning(): KeyTuningId | undefined {
    return ownTuningsFrom(this.document.score.meta?.[TUNINGS_META])[KEYS_TUNED]?.tuning
  }

  /**
   * One edit of the arrangement as its own undo step, in `author`'s name or
   * the person's. False when the arbiter did not let it in; for another
   * author that is an error, since what it would change is the person's for now.
   */
  private write(op: Operation, label: string, author?: Author): boolean {
    const { outcome, ticket } = this.arbiter.apply(op, { label, ...(author ? { author } : {}) })
    if (outcome === 'applied') {
      // The next edit is its own undo step.
      this.arbiter.endGesture()
      return true
    }
    // Nothing was written, so no step ends: the drag that kept it out goes on as one.
    // A write left waiting would land later, after the caller was told it was not made.
    if (ticket !== undefined) this.arbiter.cancel(ticket)
    if (author) throw new Error(HELD_NOTICE)
    return false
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
        const channel = sampleId === null ? null : this.channelStrip(sampleId)
        return channel ? { host: channel.strip, pinned: channel.pinned } : null
      }
      case 'input':
        return { host: this.input.strip, pinned: 0 }
      case 'master':
        // The stages the engine keeps there are not in it: every effect of the master is, its plate among them.
        return { host: this.masterEffects, pinned: 0 }
    }
  }

  /**
   * Which of the master's `effects` stands right behind the stages the engine
   * keeps among them (the vibe's medium, the Tone filter): its place among
   * the effects, or -1 where none does (the stages are last, or not there).
   */
  private behindStages(effects: readonly Device[]): number {
    const all = this.engine.master.inserts
    return effects.findIndex((device) => {
      const front = all[all.indexOf(device) - 1]
      return front !== undefined && (front === this.vibeStage || front === this.toneStage)
    })
  }

  /**
   * Ears on a channel, for whoever listens in numbers and not through the
   * speakers (`hearing.ts`, the agent's `listen`): one on what the channel
   * sends on, and with `chain` one on what goes into its effects and one on
   * what comes out of each. The Sound channel needs the sample whose strokes
   * it is; null for a sound that has no track. They are the caller's to
   * start and to close, and nothing of them is kept.
   */
  async openEars(
    channel: EffectChannel,
    sampleId: number | null = null,
    { chain = false }: { chain?: boolean } = {},
  ): Promise<ChannelEars | null> {
    const make = () => TakeRecorder.create(this.context, { chunkFrames: EAR_CHUNK_FRAMES, ...this.earDevices })
    for (let tries = 0; tries < EAR_TRIES; tries += 1) {
      const target = this.effectHost(channel, sampleId)
      if (!target) return null
      const effects = chain ? target.host.inserts.slice(target.pinned) : []
      // The effect behind the master's stages is handed what they put out: behind the first effect that
      // is one more ear, in front of it that is where the way in is.
      const staged = channel === 'master' ? this.behindStages(effects) : -1
      const made = await Promise.allSettled([make(), ...(chain ? [make(), ...effects.map(make), ...(staged > 0 ? [make()] : [])] : [])])
      const failed = made.find((one) => one.status === 'rejected')
      if (failed) {
        // One that could not be made leaves none behind.
        for (const one of made) if (one.status === 'fulfilled') one.value.dispose()
        throw failed.reason
      }
      const [out, into, ...rest] = made.map((one) => (one as PromiseFulfilledResult<TakeRecorder>).value) as [TakeRecorder, ...TakeRecorder[]]
      const after = rest.slice(0, effects.length)
      const handed = staged > 0 ? rest[effects.length] : undefined
      const ears = [out, ...(into ? [into] : []), ...rest]
      // The worklets loaded meanwhile: the chain is listened to as it stands now, or the ears are made again.
      const now = this.effectHost(channel, sampleId)
      const stands =
        now?.host === target.host &&
        (!chain ||
          (now.host.inserts.length === target.pinned + effects.length &&
            effects.every((device, index) => now.host.inserts[target.pinned + index] === device) &&
            (channel !== 'master' || this.behindStages(effects) === staged)))
      if (!stands) {
        for (const ear of ears) ear.dispose()
        if (!now) return null
        continue
      }
      // The master is a bus, which hands out copies of what leaves it; every other channel is a strip.
      const strip =
        channel === 'instrument'
          ? this.synth.strip
          : channel === 'input'
            ? this.input.strip
            : channel === 'sound' && sampleId !== null
              ? (this.channelStrip(sampleId)?.strip ?? null)
              : null
      let untap: () => void
      if (strip) untap = strip.tap(out.node)
      else {
        const { master } = this.engine
        master.addTap(out.node)
        untap = () => master.removeTap(out.node)
      }
      // What the stages hand on: the last of them stands right in front of that effect.
      const stagesOut = staged >= 0 ? this.engine.master.inserts[this.engine.master.inserts.indexOf(effects[staged]) - 1].output : null
      if (into) {
        const before =
          staged === 0 && stagesOut
            ? stagesOut
            : target.pinned > 0
              ? target.host.inserts[target.pinned - 1].output
              : (strip?.input ?? this.engine.master.input)
        into.connect(before)
      }
      after.forEach((ear, index) => ear.connect(effects[index].output))
      if (handed && stagesOut) handed.connect(stagesOut)
      let closed = false
      return {
        out,
        into: into ?? null,
        after: after.map((ear, index) => ({ device: effects[index], ear, ...(handed && index === staged ? { before: handed } : {}) })),
        close: () => {
          if (closed) return
          closed = true
          untap()
          for (const ear of ears) ear.dispose()
        },
      }
    }
    throw new Error('The effects of the channel kept changing, so it could not be listened to.')
  }

  /**
   * True for the strip or the sum of the desk the mix is on (`desks.ts`): it
   * stands in a channel's chain as an effect does, and nobody chose it for
   * that channel.
   */
  isDeskStrip(device: Device): boolean {
    const id = this.arbiter.deviceIdFor(device)
    return id !== undefined && isLaidDesk({ id })
  }

  /** The effects a person has on a channel, in signal order: after what the app pins there, and without the desk's strip. */
  ownEffects(channel: EffectChannel, sampleId: number | null = null): readonly Device[] {
    const target = this.effectHost(channel, sampleId)
    return target ? target.host.inserts.slice(target.pinned).filter((device) => !this.isDeskStrip(device)) : []
  }

  /** The registry ids of a channel's effects in signal order (`ownEffects`). */
  effectIds(channel: EffectChannel, sampleId: number | null = null): string[] {
    return this.ownEffects(channel, sampleId).map((device) => device.id)
  }

  /**
   * The same effects, each by the id the piece knows it by. Two chains made
   * of the same effects have the same registry ids and never the same ones of
   * these: every load writes devices of its own, and an undo brings back the
   * ones that were there.
   */
  effectDeviceIds(channel: EffectChannel, sampleId: number | null = null): string[] {
    return this.ownEffects(channel, sampleId).map((device) => this.arbiter.deviceIdFor(device) ?? '')
  }

  /**
   * Put a chain on a channel in place of the effects it has; the inserts the
   * app pins (a sound's level trim) stay, and on the master so do its plate,
   * while that is the first thing there, and its limiter, after the chain,
   * unless the chain has its own. Every
   * channel's effects belong to the arrangement, so the load is one edit of
   * the document: saved with it, and one undo step. Resolves false when the
   * sound has no track yet. `author` is who loaded it when that is not the
   * person at the screen.
   */
  async loadChain(
    channel: EffectChannel,
    chain: Patch,
    sampleId: number | null = null,
    author?: Author,
  ): Promise<boolean> {
    // The plate a chain is put behind is the piece's own reverb, as it was while the engine kept it.
    if (channel === 'master') return this.loadScoredChain(MASTER_OWNER, masterChainPinned(this.document.score), chain, author)
    if (channel === 'instrument') return this.loadScoredChain(SYNTH_TRACK, 0, chain, author)
    if (channel === 'input') return this.loadScoredChain(INPUT_TRACK, 0, chain, author)
    if (sampleId === null || !findTrack(this.document.score, brushTrackName(sampleId))) return false
    // The trim is a track's first insert in the document too; a merged channel's strip has none.
    const { owner, pinned } = soundStrip(this.document.score, sampleId)
    return this.loadScoredChain(owner, pinned, chain, author)
  }

  /**
   * Add one effect to a channel's chain, after the effects it has: on the
   * master in front of the limiter while that is the last thing there, so the
   * mix stays limited. One edit of the document: saved with it, and one undo
   * step. Resolves false when the sound has no track yet, the edit had to
   * wait, or it was undone while the effect was being made; throws when the
   * effect is written and could not be made.
   */
  async addEffect(
    channel: EffectChannel,
    effect: PatchDevice,
    sampleId: number | null = null,
    author?: Author,
  ): Promise<boolean> {
    const owner = this.effectOwner(channel, sampleId)
    if (owner === null) return false
    const index = addedEffectIndex(this.document.score, owner)
    const device = scoreDeviceFromPatch(freshDeviceId(this.document.score, effect.deviceId), effect)
    const applied = this.write(
      { type: 'device.add', owner, device, ...(index !== undefined ? { index } : {}) },
      `Add ${effect.deviceId}`,
      author,
    )
    await this.whenRendered()
    // Undone while it was being made: it is in no piece to be missing from, and not there to show.
    if (applied && !findDevice(this.document.score, device.id)) return false
    // The engine only logs a device it could not make: one the graph does not have says so. The
    // chain is not counted for it, as another effect may have come or gone while this one was made.
    if (applied && !this.deviceInGraph(device.id)) {
      const name = this.engine.devices.get(effect.deviceId)?.name ?? effect.deviceId
      throw new Error(`${name} could not be loaded here, so it makes no sound. Undo takes it out of the piece.`)
    }
    return applied
  }

  /** What the document calls the strip a channel's effects are on; null for a sound that has no track yet. */
  private effectOwner(channel: EffectChannel, sampleId: number | null): string | null {
    if (channel === 'master') return MASTER_OWNER
    if (channel === 'instrument') return SYNTH_TRACK
    if (channel === 'input') return INPUT_TRACK
    if (sampleId === null || !findTrack(this.document.score, brushTrackName(sampleId))) return null
    return soundStrip(this.document.score, sampleId).owner
  }

  /**
   * Add a chain's effects to a channel's chain, after the effects it has and
   * in the chain's order: what `addEffect` does with one, for a whole chain.
   * Nothing comes off, where `loadChain` puts the chain in the place of what
   * is there. On the master they go in front of the limiter while that is
   * the last thing there, and a chain that ends in a limiter of the master's
   * kind is added without it, where one of another kind stays (`chainAddOps`). One edit of the document: saved with
   * it, and one undo takes the whole chain back. Resolves false when the
   * sound has no track yet, the edit had to wait, or it was undone while the
   * effects were being made; throws when the chain names what this build
   * cannot make, when there is nothing of it to add, or when an effect is
   * written and could not be made.
   */
  async addChain(
    channel: EffectChannel,
    chain: Patch,
    sampleId: number | null = null,
    author?: Author,
  ): Promise<boolean> {
    const owner = this.effectOwner(channel, sampleId)
    return owner === null ? false : this.addChainTo(owner, chain, author)
  }

  /** The same for a strip the document knows as `owner`: the chain the bottom bar shows knows its strip, not its sound. */
  async addChainTo(owner: string, chain: Patch, author?: Author): Promise<boolean> {
    // The renderer refuses a document that names a device it cannot make.
    const [issue] = validatePatch(chain, this.engine.devices)
    if (issue) throw new Error(`"${chain.name}" cannot be added: ${issue.path} ${issue.message}`)
    const lacking = unknownInPatch(chain, this.engine.devices)
    if (lacking) throw new Error(`"${chain.name}" cannot be added: ${lacking}`)
    const ops = chainAddOps(this.document.score, owner, chain)
    if (ops.length === 0) {
      throw new Error(
        // A chain has an effect at least (`validatePatch`); a preset given here may be an instrument alone.
        chain.effects.length === 0
          ? `"${chain.name}" has no effects to add.`
          : `"${chain.name}" is a limiter alone, and the Master keeps its own as the last thing the mix passes: nothing was added.`,
      )
    }
    const label = `Add ${chain.name}`
    const applied = this.write({ type: 'batch', ops, label }, label, author)
    await this.whenRendered()
    if (!applied) return false
    const added = ops.flatMap((op) => (op.type === 'device.add' ? [op.device] : []))
    // Undone while they were being made: they are in no piece to be missing from. One batch, so all or none.
    const kept = added.filter((device) => findDevice(this.document.score, device.id))
    if (kept.length === 0) return false
    // The engine only logs a device it could not make: one the graph does not have says so.
    const missing = kept.filter((device) => !this.deviceInGraph(device.id))
    if (missing.length > 0) {
      const names = [...new Set(missing.map((device) => this.engine.devices.get(device.deviceId)?.name ?? device.deviceId))]
      throw new Error(
        `${names.join(', ')} of "${chain.name}" could not be loaded here, so ${names.length === 1 ? 'it makes' : 'they make'} no sound. Undo takes the chain out of the piece.`,
      )
    }
    return true
  }

  /**
   * Whether the graph has the device the document calls `id` (its instance id
   * there). One the engine could not make is written in the document and is
   * not in the graph: ask once the graph has caught up (`whenRendered`).
   */
  deviceInGraph(id: string): boolean {
    try {
      this.renderer.device(id)
      return true
    } catch {
      return false
    }
  }

  /** The settings a device of a patch or of the document names: its preset's, and over them the ones written on it. */
  private namedParams(device: PatchDevice): Readonly<Record<string, number>> {
    const descriptor = this.engine.devices.get(device.deviceId)
    const preset = descriptor && device.preset !== undefined ? resolvePreset(descriptor, device.preset).params : {}
    return { ...preset, ...device.params }
  }

  private async loadScoredChain(
    owner: string,
    pinned: number,
    chain: Patch,
    author?: Author,
  ): Promise<boolean> {
    // The renderer refuses a document that names a device it cannot make.
    const [issue] = validatePatch(chain, this.engine.devices)
    if (issue) throw new Error(`"${chain.name}" cannot be loaded: ${issue.path} ${issue.message}`)
    const lacking = unknownInPatch(chain, this.engine.devices)
    if (lacking) throw new Error(`"${chain.name}" cannot be loaded: ${lacking}`)
    const label = `Load ${chain.name}`
    const ops = chainOps(this.document.score, owner, chain, pinned, (device) => this.namedParams(device))
    const applied = this.write({ type: 'batch', ops, label }, label, author)
    await this.whenRendered()
    return applied
  }

  /**
   * Play rendered audio into the master, beside whatever is sounding: no
   * track, instrument or effect of the session is touched. One preview at a
   * time; `onEnded` is called when it has played out, not when it is stopped.
   *
   * `atPreviewVolume` is a row being heard before it is used (a preset, a
   * chain, an effect, an instrument): it sounds at the preview level and
   * follows it. Left out, the audio is heard as it is: what a tool plays to
   * be judged by its level (a cleaned sound, a sound being trimmed).
   */
  playPreview(audio: PlanarAudio, onEnded?: () => void, { atPreviewVolume = false }: { atPreviewVolume?: boolean } = {}): void {
    this.stopPreview()
    if ((audio.channels[0]?.length ?? 0) === 0) return
    const source = this.context.createBufferSource()
    const gain = this.context.createGain()
    // The gain is this preview's own, made at its level: nothing of it sounds at another.
    const level = atPreviewVolume ? this.previewLevelValue : 1
    if (atPreviewVolume) gain.gain.value = level
    source.buffer = this.audioBuffer(audio)
    source.connect(gain)
    gain.connect(this.engine.master.input)
    const playing = { source, gain, follows: atPreviewVolume, glide: { from: level, to: level, at: this.context.currentTime } }
    source.onended = () => {
      if (this.preview !== playing) return
      this.preview = null
      gain.disconnect()
      this.auditionEnded()
      onEnded?.()
    }
    this.preview = playing
    this.foundLevel.auditionBegan()
    source.start()
  }

  stopPreview(): void {
    const playing = this.preview
    if (!playing) return
    this.preview = null
    this.fadeAway(playing)
    this.auditionEnded()
  }

  /** Fades what a source plays to nothing and stops it, so stopping does not click. */
  private fadeAway({ source, gain, glide }: { source: AudioBufferSourceNode; gain: GainNode; glide: PreviewGlide }): void {
    const now = this.context.currentTime
    source.onended = () => gain.disconnect()
    // From the level it has, which may be the preview level or on its way there.
    gain.gain.cancelScheduledValues(now)
    gain.gain.setValueAtTime(glideLevel(glide, now), now)
    gain.gain.linearRampToValueAtTime(0, now + PREVIEW_STOP_FADE_SEC)
    source.stop(now + PREVIEW_STOP_FADE_SEC)
  }

  /** The level the browser's previews are heard at, as a gain: 1 is as they were made. */
  get previewLevel(): number {
    return this.previewLevelValue
  }

  /**
   * Sets the level the browser's previews are heard at: a sample played from
   * its row, a preset or a chain rendered beside the piece. What is being
   * previewed now follows it; the piece, the brush heard while painting and
   * the keys do not.
   */
  setPreviewLevel(level: number): void {
    this.previewLevelValue = Number.isFinite(level) ? Math.max(0, level) : 1
    const now = this.context.currentTime
    for (const playing of [this.preview?.follows ? this.preview : null, this.heard]) {
      if (!playing) continue
      playing.glide = { from: glideLevel(playing.glide, now), to: this.previewLevelValue, at: now }
      playing.gain.gain.cancelScheduledValues(now)
      playing.gain.gain.setTargetAtTime(this.previewLevelValue, now, PREVIEW_LEVEL_GLIDE_SEC)
    }
  }

  /** A preview, a row being heard or the audition voice fell silent: with none sounding, the audition is over. */
  private auditionEnded(): void {
    if (this.preview === null && this.sampleEnd === null && this.heard === null) this.foundLevel.auditionOver()
  }

  /** The master's limiters whose Auto gain is on: what turns the mix up, and by how much is the piece's to find. */
  private listeningLimiters(): ListeningLimiter[] {
    return this.engine.master.inserts
      .filter(
        (device) =>
          device.id === MASTER_LIMITER &&
          LIMITER_AUTO_GAIN in device.params &&
          device.getParam(LIMITER_AUTO_GAIN) > 0,
      )
      .flatMap((device) => (isMeteredDevice(device) && LIMITER_LIFT_METER in device.meters ? [device] : []))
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

  /**
   * Turn a knob of the master's plate on the graph alone, where the piece has
   * one. The arrangement keeps the knobs and the engine follows it, so the
   * page edits the document instead; this is for an engine nothing is saved from.
   */
  setReverbParam(param: ReverbParam, value: number): void {
    this.masterPlate()?.setParam(param, value)
  }

  /** The Master fader on the graph alone; the arrangement's own master level is what the engine follows. */
  setMasterGain(value: number): void {
    this.engine.master.setLevel(value)
  }

  /**
   * Sends everything the engine sounds into `node`, a node of its own context, in place of
   * that context's output: a piece played inside another page's mix, which keeps the
   * piece's level in its own hands (`player/piece.ts`, the radio). The master's meter is
   * the last thing every sound passes on its way out, so the meter is what is led there.
   */
  soundInto(node: AudioNode): void {
    const master = this.engine.master
    const last = master.meter?.output
    if (!last) throw new Error('The engine has no meter on its master to lead elsewhere.')
    last.disconnect(master.router.output)
    last.connect(node)
  }

  /** The master's plate in the graph: the device the arrangement's `MASTER_REVERB` is, once it is made. */
  masterPlate(): Device | null {
    const scored = masterReverbOf(this.document.score)
    if (!scored) return null
    try {
      const device = this.renderer.device(scored.id)
      return this.engine.master.inserts.includes(device) ? device : null
    } catch {
      // Not made yet, or it could not be made here.
      return null
    }
  }

  /** The sum of the desk the mix is on while it is the first thing on the master; null otherwise. */
  private deskSum(): Device | null {
    const first = this.masterEffects.inserts[0]
    return first && this.isDeskStrip(first) ? first : null
  }

  /**
   * Puts the vibe's stage and the Tone filter where they belong among the
   * master's inserts: right behind its plate, or first where it has none
   * (behind the sum of a desk, which makes one mix of the channels), and never behind its limiter (`master-stages.ts`). Asked again after every render, since a bus only
   * adds at its end and a plate that came after them stands behind them.
   */
  private placeStages(): void {
    const master = this.engine.master
    const plate = this.stagesBehind ?? this.masterPlate() ?? this.deskSum()
    placeInserts(
      master,
      stagedOrder(master.inserts, [this.vibeStage, this.toneStage], plate, (device) => device.id === MASTER_LIMITER),
    )
  }

  /**
   * Puts the stages behind `device`, one of the master's inserts, or first
   * for null: for an engine whose master effects were put on by hand and are
   * not the document's (a render, `bounce.ts`).
   */
  standStagesBehind(device: Device | null): void {
    this.stagesBehind = device
    this.placeStages()
  }

  // A performance ---------------------------------------------------------------

  /** Where the Space dial of a performance stands (0 … 1; 0.5 is the reverb as the arrangement has it). */
  get performSpace(): number {
    return this.performSpaceValue
  }

  /** Where the graph has the Space dial: behind `performSpace` while a morph, or Reset, takes the mix there. */
  get performSpaceOnGraph(): number {
    return this.spaceOnGraph
  }

  /** The mix of the master's plate as the arrangement has it, wherever the Space dial has the graph's; 0 with no plate. */
  get composedReverbMix(): number {
    return reverbOf(this.document.score).mix
  }

  /**
   * The Space dial of a performance: the mix of the master's plate on the
   * graph alone, drier below the middle and wetter above it. The arrangement
   * keeps its own mix. A piece whose plate was taken off has nothing for the
   * dial to turn.
   *
   * A scene hands it the morph it comes in over (`at` on the audio clock,
   * over `seconds`): the mix then travels there as the scene's rides and Tone
   * do, so the room comes in with the scene instead of cutting to it.
   */
  setPerformSpace(space: number, glide: { at?: number; seconds?: number } = {}): void {
    const value = Math.min(1, Math.max(0, Number.isFinite(space) ? space : PERFORM_SPACE_REST))
    if (value === this.performSpaceValue) return
    this.performSpaceValue = value
    // The mix goes on from where it has got to, and the travel it was on is over.
    const from = this.spaceOnGraph
    this.dropSpaceTravel()
    const seconds = Math.max(0, glide.seconds ?? 0)
    if (seconds < PERFORM_SPACE_GLIDE_MIN_SEC) {
      this.writeSpace(value)
      return
    }
    const at = Math.max(this.currentTime, glide.at ?? this.currentTime)
    this.spaceTravel = setInterval(() => {
      const through = (this.currentTime - at) / seconds
      // Before the line the mix stays where it was; at the end of the morph it is exactly there.
      if (through <= 0) return
      if (through >= 1) {
        this.dropSpaceTravel()
        this.writeSpace(value)
        return
      }
      this.writeSpace(value + (from - value) * Math.exp(-through * MORPH_TIME_CONSTANTS))
    }, PERFORM_SPACE_STEP_MS)
  }

  /** The Space dial on the graph at `space`: the master's plate sounds at that, over the mix the arrangement has. */
  private writeSpace(space: number): void {
    this.spaceOnGraph = space
    const plate = this.masterPlate()
    if (plate && isSpaced(plate)) plate.performSpace(space)
  }

  /** A travel in flight is let go of: the mix stays where it has got to. */
  private dropSpaceTravel(): void {
    if (this.spaceTravel !== null) clearInterval(this.spaceTravel)
    this.spaceTravel = null
  }

  // The vibe -------------------------------------------------------------------

  /** The vibe the graph is in, or is on its way to: the document's. */
  get vibe(): VibeSetting {
    return this.vibeValue
  }

  /** Resolves once the room and the medium are as the vibe says, as far as they could be made. */
  whenVibeSettled(): Promise<void> {
    return this.vibeSettled
  }

  /**
   * The document's vibe may have changed: the medium takes it at once, and
   * the room once the vibe has rested (`VIBE_ROOM_SETTLE_MS`), or straight
   * away when asked not to wait.
   */
  private followVibe(options: { settle?: boolean } = {}): void {
    const vibe = vibeSettingOf(this.document.score)
    if (sameVibe(vibe, this.vibeValue)) return
    this.vibeValue = vibe
    const medium = this.vibeStage.set(vibeMedium(vibe)).catch((error: unknown) => {
      // The piece plays without its medium: the room still says which vibe it is.
      console.warn('Ambient Town: the vibe\u2019s medium could not be made', error)
    })
    this.dropVibeRoomTimer()
    const room = (): void => {
      this.engine.setSpace(vibeRoom(this.vibeValue))
      // Tracks the engine made by hand are not on its list.
      this.standInHeads?.refreshSpace()
      for (const { track } of this.standInTails.values()) track.refreshSpace()
    }
    if (options.settle === false) {
      room()
      this.vibeSettled = medium
      return
    }
    this.vibeSettled = Promise.all([
      medium,
      new Promise<void>((resolve) => {
        this.vibeRoomWaiting = resolve
        this.vibeRoomTimer = setTimeout(() => {
          this.vibeRoomTimer = null
          this.vibeRoomWaiting = null
          room()
          resolve()
        }, VIBE_ROOM_SETTLE_MS)
      }),
    ]).then(() => undefined)
  }

  /** A room that was waiting for the vibe to rest is not made; whoever waited on it is let go. */
  private dropVibeRoomTimer(): void {
    if (this.vibeRoomTimer !== null) clearTimeout(this.vibeRoomTimer)
    this.vibeRoomTimer = null
    this.vibeRoomWaiting?.()
    this.vibeRoomWaiting = null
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

  /**
   * The strip a sound has in the mix, once the graph has it: its own track's,
   * or the strip of the channel it was merged into, which every sound of that
   * channel plays through. What is done to a sound's level, pan, mute, solo
   * or effects is done here. `pinned` is how many of the strip's first
   * inserts are not effects (a track's trim).
   */
  channelStrip(sampleId: number): ChannelStripInMix | null {
    const rendered = this.renderer.rendered
    if (!rendered || findTrack(rendered, brushTrackName(sampleId))?.kind !== 'audio') return null
    const { channel, owner, pinned } = soundStrip(rendered, sampleId)
    try {
      const strip = pinned === 0 ? this.renderer.group(owner).strip : this.renderer.audioTrack(owner).strip
      return { channel, owner, strip, pinned, shared: pinned === 0 }
    } catch {
      // Declared but not in the graph yet: the next render brings it.
      return null
    }
  }

  /**
   * The bus the sounds of a merged channel play through (`channel-merge.ts`),
   * by the sound the channel is named after, once the graph has it; null for
   * a channel of one sound, which has none.
   */
  channelBus(sampleId: number): GroupTrack | null {
    const name = channelGroupName(sampleId)
    if (!this.renderer.rendered?.groups.some((group) => group.id === name)) return null
    try {
      return this.renderer.group(name)
    } catch {
      // Declared but not in the graph yet: the next render brings it.
      return null
    }
  }

  /** Every merged channel's bus in the graph, in the order the sounds they are named after were first used. */
  channelBuses(): { sampleId: number; bus: GroupTrack }[] {
    const rendered = this.renderer.rendered
    if (!rendered) return []
    return brushTracksOf(rendered).flatMap(({ sampleId }) => {
      const bus = this.channelBus(sampleId)
      return bus ? [{ sampleId, bus }] : []
    })
  }

  /**
   * The piece whole, while the graph holds it as its loop brace has it
   * (`pages/live/played-piece.ts`): the strokes cut at the brace's ends and
   * laid from its start, and no lane of its own length. A render to a file
   * takes the strokes, the lanes and the level lines from here, since a file
   * is the piece and not the part of it the loop is around. Null while the
   * graph is the piece as it stands, and then the graph is what to read.
   */
  get wholePiece(): Score | null {
    return this.played.score === this.document.score ? null : this.document.score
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
    this.routeInput(this.context.createMediaStreamSource(stream), mode)
  }

  /**
   * Route a node of this context into the mix as the live input, where a
   * captured stream goes: through the input format, the input's effects,
   * level and monitor switch, with the meter, the take recorder and the keep
   * buffer on it. A Link Audio channel from another program comes in this
   * way. A second call, or a stream, replaces it. The node stays its owner's:
   * taking the input off again disconnects it and ends nothing.
   */
  enableLiveInputNode(node: AudioNode, mode: InputMode = this.inputModeValue): void {
    this.dropInput()
    this.inputNode = node
    this.routeInput(node, mode)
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

  /**
   * The node played in as the live input, or null (a captured stream is not
   * one): tells whoever owns a node whether it is still the input.
   */
  get liveInputNode(): AudioNode | null {
    return this.inputNode
  }

  /** Which of the device's channels the input plays: the pair, their sum, or one of them from both sides. */
  get liveInputMode(): InputMode {
    return this.inputModeValue
  }

  setLiveInputMode(mode: InputMode): void {
    this.inputModeValue = mode
    this.inputFormat?.setMode(mode)
  }

  /**
   * Hear the input or not on the graph alone; the strip's gate ramps, so no
   * clicks. The switch is the arrangement's (the input track's mute), which
   * the page edits and the engine follows.
   */
  setLiveInputMonitor(enabled: boolean): void {
    this.input.strip.setMute(!enabled)
  }

  get liveInputMonitor(): boolean {
    return !this.input.strip.mute
  }

  /**
   * The highest sample coming in right now, 0..1, after the input format and
   * before the effects, level and monitor switch: what the device is sending,
   * on whichever side is the louder. 0 while there is no input.
   */
  liveInputLevel(): number {
    const format = this.inputFormat
    if (!format) return 0
    this.inputMeter ??= this.meterOf(format.output)
    return peakOf(this.inputMeter.sides)
  }

  /** An analyser a side on a pair: one analyser folds its input down to a single channel, and a source on one side reads at half. */
  private meterOf(pair: AudioNode): InputMeter {
    const splitter = this.context.createChannelSplitter(2)
    pair.connect(splitter)
    const sides = [0, 1].map((side) => {
      const analyser = this.context.createAnalyser()
      analyser.fftSize = 1024
      splitter.connect(analyser, side)
      return analyser
    })
    return { splitter, sides }
  }

  // A second device ------------------------------------------------------------

  /**
   * Plays a second captured stream in beside the first, on the same input
   * track: through channels of its own (`mode`) and a level of its own
   * (`gain`), then where the first goes, so the input's effects, level and
   * monitor switch are over both and whatever records the input hears both.
   * A second call replaces the stream. The first device is not touched, and
   * neither needs the other to play.
   *
   * As a voice over (`voiceOver`) it goes another way: past the input's
   * effects, level and monitor switch and past everything on the master but
   * its limiter, so it is heard dry over the mix, whether Monitor is on or
   * not, and is in nothing that records the input.
   */
  enableSecondInput(stream: MediaStream, mode: InputMode = 'stereo', gain = 1, voiceOver = false): void {
    this.dropSecondInput()
    const format = new InputFormat(this.context, this.context.createMediaStreamSource(stream), mode)
    const trim = this.context.createGain()
    trim.gain.value = secondInputGain(gain)
    format.output.connect(trim)
    const inChannel = this.secondInChannel(voiceOver)
    const toChannel = this.context.createGain()
    toChannel.gain.value = inChannel ? 1 : 0
    const toLimiter = this.context.createGain()
    toLimiter.gain.value = voiceOver ? 1 : 0
    trim.connect(toChannel)
    trim.connect(toLimiter)
    this.second = { stream, format, trim, toChannel, toLimiter, limiterIn: null, voiceOver, inChannel, meter: null }
    this.joinInput(toChannel)
    this.placeVoiceOver()
    this.tapInput()
  }

  /** Takes the second device out and releases its capture; the first plays on. */
  disableSecondInput(): void {
    if (!this.second) return
    this.dropSecondInput()
    this.leaveInput()
    this.tapInput()
  }

  /** The second device's stream, or null: tells a device that went away from one that was replaced. */
  get secondInputStream(): MediaStream | null {
    return this.second?.stream ?? null
  }

  /** Which of the second device's channels play: as `setLiveInputMode`, for it alone. */
  setSecondInputMode(mode: InputMode): void {
    this.second?.format.setMode(mode)
  }

  /** The second device's own level, 0 to `SECOND_INPUT_GAIN_MAX`: how it sits against the first. It ramps, so no click. */
  setSecondInputGain(gain: number): void {
    this.second?.trim.gain.setTargetAtTime(secondInputGain(gain), this.context.currentTime, INPUT_MODE_RAMP_SEC)
  }

  /**
   * Whether the second device is a voice over: played past the input's
   * channel and the master's reverb, vibe and effects, into the master's
   * limiter, in place of beside the first device. The two ways cross over a
   * few milliseconds, so the switch does not click.
   */
  setSecondInputVoiceOver(voiceOver: boolean): void {
    const second = this.second
    if (!second) return
    second.voiceOver = voiceOver
    second.toLimiter.gain.setTargetAtTime(voiceOver ? 1 : 0, this.context.currentTime, INPUT_MODE_RAMP_SEC)
    this.sendSecond(true)
  }

  /**
   * Whether the second device goes to where it meets the first: not as a
   * voice over, and not while it is a voice that only plays the Keys beside a
   * first device, whose takes are then without it.
   */
  private secondInChannel(voiceOver: boolean): boolean {
    return !voiceOver && !(this.voiceOnlyValue && this.inputFormat !== null)
  }

  /** Opens or shuts the second device's way to the channel as things now stand; `again` says it whether it changed or not. */
  private sendSecond(again = false): void {
    const second = this.second
    if (!second) return
    const inChannel = this.secondInChannel(second.voiceOver)
    if (!again && inChannel === second.inChannel) return
    second.inChannel = inChannel
    second.toChannel.gain.setTargetAtTime(inChannel ? 1 : 0, this.context.currentTime, INPUT_MODE_RAMP_SEC)
  }

  /**
   * The highest sample the second device is sending right now, 0..1, after
   * its channels and its own level and before it meets the first. 0 while
   * there is none.
   */
  secondInputLevel(): number {
    const second = this.second
    if (!second) return 0
    second.meter ??= this.meterOf(second.trim)
    return peakOf(second.meter.sides)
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
      // A take is placed by the clock: no hand stays on the tape while one is recorded.
      steady: () => this.steadySpeed(),
      // A layer cut by a change of tempo lands on its beat at the new one.
      beatSec: () => BEAT_SEC,
      // Beside the strokes, so a stand-in takes the Clips level and pan as its
      // stroke will, and placed as that stroke's clip will be.
      bridgeOutput: (pass, startSec) =>
        this.standInOutput(this.standInHeadTrack(), handlers.placeOf?.(pass, startSec) ?? {}),
    })
    this.tapInput()
    return this.loopRecorderValue
  }

  // Keeping what was just played ---------------------------------------------------

  /**
   * The buffer that always holds the last pass of one channel, so what was
   * just played can be kept after the fact. Made on first use (its capture
   * worklet has to load) and kept; a second call hands back the same one
   * with the new handlers ignored.
   */
  async keepBuffer(
    handlers: KeepHandlers = {},
    devices: TakeRecorderOptions = {},
  ): Promise<KeepBuffer> {
    if (this.keepBufferValue) return this.keepBufferValue
    const recorder = await TakeRecorder.create(this.context, devices)
    // Another call got there while the worklet loaded.
    if (this.keepBufferValue) {
      recorder.dispose()
      return this.keepBufferValue
    }
    this.keepRecorder = recorder
    this.keepBufferValue = new KeepBuffer({
      context: this.context,
      transport: this.engine.transport,
      recorder,
      // Sound made in the graph is heard as it is captured; the input arrives a round trip late.
      latencySec: () =>
        this.keepChannel === 'input' ? (handlers.inputLatencySec?.() ?? 0) : 0,
      // A fold of the strokes or of the mix is one thing, however it paused.
      sectionGapSec: () =>
        this.keepChannel === 'strokes' || this.keepChannel === 'mix' ? Infinity : KEEP_SECTION_GAP_SEC,
      // The input brings its own hiss: silence on it is measured.
      measured: () => this.keepChannel === 'input',
      ...(handlers.onGhost ? { onGhost: handlers.onGhost } : {}),
    })
    this.tapKeep()
    this.holdKeep()
    return this.keepBufferValue
  }

  /**
   * The buffer that holds the last pass of the live input, in both the
   * choices that listen to it (`played` and `input`): beside the keys, which
   * run into the first buffer, each is kept as a sound of its own, in its own
   * time; and what it has heard is still there when Keep is pointed from the
   * one choice to the other. Made on first use and kept, like the first.
   */
  async keepInputBuffer(
    handlers: KeepHandlers = {},
    devices: TakeRecorderOptions = {},
  ): Promise<KeepBuffer> {
    if (this.keepInputBufferValue) return this.keepInputBufferValue
    const recorder = await TakeRecorder.create(this.context, devices)
    // Another call got there while the worklet loaded.
    if (this.keepInputBufferValue) {
      recorder.dispose()
      return this.keepInputBufferValue
    }
    this.keepInputRecorder = recorder
    this.keepInputBufferValue = new KeepBuffer({
      context: this.context,
      transport: this.engine.transport,
      recorder,
      latencySec: () => handlers.inputLatencySec?.() ?? 0,
      sectionGapSec: () => KEEP_SECTION_GAP_SEC,
      measured: () => true,
      ...(handlers.onGhost ? { onGhost: handlers.onGhost } : {}),
    })
    this.tapKeepInput()
    this.holdKeep()
    return this.keepInputBufferValue
  }

  /**
   * A capture of the live input for what is sung into it (`sing-listener.ts`):
   * one channel, as the input comes in, ahead of its effects, level and
   * monitor switch, in chunks short enough to follow a voice by. It follows
   * the input when a device is swapped, and goes over to the second device
   * for as long as one plays in. Made on first use and kept; it hears
   * nothing until it is started.
   */
  async singRecorder(devices: TakeRecorderOptions = {}): Promise<TakeRecorder> {
    if (this.singRecorderValue) return this.singRecorderValue
    const recorder = await TakeRecorder.create(this.context, {
      channelCount: 1,
      chunkFrames: SING_CHUNK_FRAMES,
      ...devices,
    })
    // Another call got there while the worklet loaded.
    if (this.singRecorderValue) {
      recorder.dispose()
      return this.singRecorderValue
    }
    this.singRecorderValue = recorder
    this.tapSing()
    return recorder
  }

  /**
   * Points the sing capture at the voice, or at nothing. While a second
   * device plays in that is the voice's microphone, and Sing hears it alone,
   * as it comes in: after its channels and ahead of its own level, a voice
   * over or not, so an instrument on the first device is not sung along
   * with. With no second device, the input as it comes in.
   */
  private tapSing(): void {
    const recorder = this.singRecorderValue
    if (!recorder) return
    const voice = this.second?.format.output ?? this.inputDry
    if (voice) recorder.connect(voice)
    else recorder.disconnect()
  }

  // The record modes' own voices -------------------------------------------------

  /**
   * A voice of a record mode: a device of the engine's own, outside the
   * arrangement, that sounds straight into the master and has a capture of
   * its own for Keep (`record-voice.ts`). Made on first use, on `params`,
   * and kept; nothing of it is saved.
   */
  recordVoice(
    kind: RecordVoiceKind,
    params: Readonly<Record<string, number>> = {},
    devices: TakeRecorderOptions = {},
  ): Promise<RecordVoice> {
    const made = this.recordVoices.get(kind)
    if (made) return made
    const making = (async () => {
      const [device, recorder] = await Promise.all([
        this.engine.devices.create(RECORD_VOICES[kind], this.context, { params: { ...params } }),
        TakeRecorder.create(this.context, devices),
      ])
      // Never longer than one pass of the loop: what Keep lays down comes round once.
      return new RecordVoice(device, recorder, this.context, this.engine.master.input, () => this.playedSpanSec())
    })()
    this.recordVoices.set(kind, making)
    // One that did not load is tried again on the next press.
    making.catch(() => this.recordVoices.delete(kind))
    return making
  }

  /**
   * What Freeze listens to: the keys as they are heard, after their effects
   * and level, and the live input as it comes in while it is on.
   */
  freezeSources(): AudioNode[] {
    const dry = this.inputDry
    return dry ? [this.synth.strip.fader, dry] : [this.synth.strip.fader]
  }

  /**
   * The click (`metronome.ts`): a tick on every count of the bar while the
   * piece plays, straight to the output, so it is in nothing that is kept,
   * exported or sent on. Off until it is switched on.
   */
  setClick(on: boolean): void {
    if (!on) {
      this.metronome?.stop()
      return
    }
    // A beat is heard once the mix is through the master: the click waits that long too, as it now is.
    this.metronome ??= new Metronome(this.context, this.engine.transport, undefined, undefined, () => this.masterLatencySec())
    this.metronome.start()
  }

  get click(): boolean {
    return this.metronome?.running ?? false
  }

  /** The count the click keeps changed (a tempo, a time signature): its ticks to come are put down again. */
  clickAgain(): void {
    this.metronome?.again()
  }

  /** How long one time round the loop that plays is: the piece, or under a loop brace the brace. */
  private playedSpanSec(): number {
    const brace = this.played === this.document ? null : playedBraceOf(this.document.score)
    return brace ? braceLengthSec(brace) : LOOP_LENGTH_SEC
  }

  /**
   * Where the playhead is at a time on the audio clock, and the loop it runs
   * in (null where it does not come round). Both are the transport's: under a
   * loop brace the place is counted from the brace's start and the loop is
   * the brace's length, so what a record mode works out from them comes round
   * with the brace. Whoever lays it on the field puts it on the piece's
   * timeline there (`pieceSecOf`, as `use-keep.ts` does).
   */
  placeAt(contextTime: number): { positionSec: number; loopSec: number | null } {
    const { transport } = this.engine
    const { enabled, lengthSec } = transport.loop
    return {
      positionSec: transport.position(contextTime).positionSec,
      loopSec: enabled && Number.isFinite(lengthSec) && lengthSec > 0 ? lengthSec : null,
    }
  }

  /**
   * A voice for a call (`use-answer.ts`): a second copy of the instrument
   * under the keys, on the settings it has now, straight into the master at
   * `CALL_VOICE_GAIN`, so the call is heard and is not in what Keep holds of
   * the keys. Made again when another instrument is under the keys. Null
   * where the instrument cannot be had twice (a hosted plug-in, one that
   * does not load): the sine that auditions sounds stands in.
   */
  async callVoice(): Promise<NoteDevice> {
    const playing = instrumentOf(this.renderer.rendered ?? this.document.score)
    const id = playing?.deviceId ?? BUILT_IN_INSTRUMENT
    // A made instrument is part of what the voice is: another one is another voice, and so is the same one with its sounds edited.
    const key = `${id} ${JSON.stringify(playing?.params ?? {})} ${id === ZONE_INSTRUMENT ? `${this.zoneInstrumentValue?.id ?? ''} ${this.zoneInstrumentLoad}` : ''}`
    if (this.callVoiceValue?.key !== key) {
      const before = this.callVoiceValue
      void before?.voice.then((voice) => voice?.dispose())
      const voice = (async (): Promise<NoteDevice | null> => {
        const descriptor = id === BUILT_IN_INSTRUMENT ? null : this.engine.devices.describe(id)
        if (!descriptor || descriptor.kind === 'native' || descriptor.unavailable) return null
        try {
          const device = await this.engine.devices.create(id, this.context, { params: { ...playing?.params } })
          if (!isNoteDevice(device)) {
            device.dispose()
            return null
          }
          const level = this.context.createGain()
          level.gain.value = CALL_VOICE_GAIN
          device.output.connect(level)
          level.connect(this.engine.master.input)
          // A sample instrument plays the sound the keys' one does.
          const loaded = this.instrumentSampleId === null ? undefined : this.sample(this.instrumentSampleId)
          const sampled = device as NoteDevice & {
            loadSample?: (channels: readonly Float32Array[], sampleRate: number) => void
          }
          const zones = this.zoneInstrumentValue
          if (zones && id === ZONE_INSTRUMENT) {
            // A made instrument: the call's voice plays it too.
            if (zones.load) (device as ZoneDevice).loadZones?.(zones.load.map, zones.load.samples, { overBudget: 'thin' })
          } else if (loaded && sampled.loadSample && this.sampleInstruments.has(id)) {
            const buffer = loaded.buffer
            sampled.loadSample(
              Array.from({ length: Math.min(2, buffer.numberOfChannels) }, (_, index) => buffer.getChannelData(index)),
              buffer.sampleRate,
            )
          }
          return device
        } catch {
          return null
        }
      })()
      this.callVoiceValue = { key, voice }
    }
    return (await this.callVoiceValue.voice) ?? this.audition
  }

  /** What a call's note is struck at on its voice: under what a key press gets. */
  get callGain(): number {
    return this.keyGain * CALL_NOTE_SHARE
  }

  /**
   * Plays a stretch of a loaded sound once, straight into the master and a
   * little under its own level: the call lifted from a stroke. Answers a
   * function that stops it, or null when the sound is not loaded.
   */
  playCallSound(sampleId: number, offsetSec: number, durationSec: number): (() => void) | null {
    const loaded = this.sample(sampleId)
    if (!loaded) return null
    const source = this.context.createBufferSource()
    source.buffer = loaded.buffer
    const level = this.context.createGain()
    const now = this.context.currentTime
    const length = Math.max(0.05, Math.min(durationSec, loaded.durationSec - offsetSec))
    const fade = Math.min(0.03, length / 4)
    level.gain.setValueAtTime(0, now)
    level.gain.linearRampToValueAtTime(CALL_VOICE_GAIN, now + fade)
    level.gain.setValueAtTime(CALL_VOICE_GAIN, now + length - fade)
    level.gain.linearRampToValueAtTime(0, now + length)
    source.connect(level)
    level.connect(this.engine.master.input)
    source.start(now, Math.max(0, offsetSec), length)
    source.onended = () => level.disconnect()
    return () => {
      try {
        source.stop()
      } catch {
        // Already over.
      }
    }
  }

  // The record modes' own ears and reel heads -----------------------------------------

  /**
   * An ear of a record mode: a capture of its own, a tap that is never in
   * the path that is heard. It listens to nothing until `setModeSource`
   * points it, and follows the live input when a device is swapped. Made on
   * first use and kept; nothing of it is saved.
   */
  modeEar(name: ModeEar, devices: TakeRecorderOptions = {}): Promise<TakeRecorder> {
    const made = this.modeEarsMaking.get(name)
    if (made) return made
    const making = TakeRecorder.create(this.context, devices).then((recorder) => {
      this.modeEars.set(name, { recorder, source: null, tapped: false })
      return recorder
    })
    this.modeEarsMaking.set(name, making)
    // One that did not load is tried again on the next press.
    making.catch(() => this.modeEarsMaking.delete(name))
    return making
  }

  /** Points an ear at the live input, the keys or the piece's output, or at nothing. */
  setModeSource(name: ModeEar, source: ModeSource | null): void {
    const ear = this.modeEars.get(name)
    if (!ear) return
    ear.source = source
    this.tapModeEar(ear)
  }

  private tapModeEars(): void {
    for (const ear of this.modeEars.values()) this.tapModeEar(ear)
  }

  private tapModeEar(ear: { recorder: TakeRecorder; source: ModeSource | null; tapped: boolean }): void {
    const { recorder, source } = ear
    if (ear.tapped && source !== 'piece') {
      this.engine.master.removeTap(recorder.node)
      ear.tapped = false
    }
    if (source === 'piece') {
      // After the room and the master's own effects: the master hands out copies of that.
      recorder.disconnect()
      if (!ear.tapped) this.engine.master.addTap(recorder.node)
      ear.tapped = true
      return
    }
    const dry = this.inputDry
    const node =
      source === 'keys'
        ? this.synth.strip.fader
        : source === 'input' && dry
          ? this.recordWetValue
            ? this.input.strip.fader
            : dry
          : null
    if (node) recorder.connect(node)
    else recorder.disconnect()
  }

  /**
   * A head that plays a reel (`reel-player.ts`), straight into the master so
   * it is heard with the piece. Made on first use and kept; nothing of it
   * is saved.
   */
  reelHead(name: ReelHead, devices: ReelPlayerOptions = {}): Promise<ReelPlayer> {
    const made = this.reelHeads.get(name)
    if (made) return made
    const making = ReelPlayer.create(this.context, this.engine.master.input, devices)
    this.reelHeads.set(name, making)
    making.catch(() => this.reelHeads.delete(name))
    return making
  }

  /** What Keep listens to. */
  get keepSource(): KeepSource {
    return this.keepSourceValue
  }

  /** The channel the first keep buffer listens to: the keys while everything played is kept. */
  get keepChannel(): KeepChannel {
    return this.keepSourceValue === 'played' ? 'keys' : this.keepSourceValue
  }

  /** Whether Keep listens to the live input: it has a buffer of its own in both choices that do. */
  private get hearsInput(): boolean {
    return this.keepSourceValue === 'played' || this.keepSourceValue === 'input'
  }

  /** Points Keep at something else; what a buffer held of a channel it no longer listens to is let go. */
  setKeepSource(source: KeepSource): void {
    if (source === this.keepSourceValue) return
    const channel = this.keepChannel
    this.keepSourceValue = source
    this.tapKeep()
    if (this.keepChannel !== channel) this.keepBufferValue?.reset()
    this.tapKeepInput()
    // The input stays in the same buffer whether it is kept beside the keys
    // or on its own, so Played and Input hand what it has heard to each other.
    if (!this.hearsInput) this.keepInputBufferValue?.reset()
    this.holdKeep()
  }

  /**
   * While a take is being recorded, what it is recorded from is not offered
   * to Keep as well: the take keeps it. That is the input, whose buffer lets
   * go of what it held and hears nothing until this is taken back; or, while
   * a take is of the Keys (`takeSource`), the buffer that holds the keys.
   */
  holdKeepInput(on: boolean): void {
    this.taking = on
    this.holdKeep()
  }

  private holdKeep(): void {
    const keys = this.takeSource === 'keys'
    // A voice that only plays the Keys is not held beside them. Pointed at the input alone, Keep was asked for it.
    this.keepInputBufferValue?.hold((this.taking && !keys) || (this.inputIsVoice && this.keepSourceValue === 'played'))
    this.keepBufferValue?.hold(this.taking && keys && this.keepChannel === 'keys')
  }

  /**
   * The voice at the live input plays the Keys and is not itself to be kept
   * (Sing, with its notes on and the voice not asked for): for as long as
   * this holds, its microphone is in no take.
   *
   * With one device the voice is the whole input: Keep does not hold the
   * input beside the keys, and a take is recorded from what the voice plays
   * (`takeSource`). With a second device the voice is on that one
   * (`tapSing`), which is taken out of the channel: the first is heard, kept
   * and recorded as ever, without it.
   */
  setVoiceOnly(on: boolean): void {
    if (on === this.voiceOnlyValue) return
    this.voiceOnlyValue = on
    this.tapInput()
  }

  get voiceOnly(): boolean {
    return this.voiceOnlyValue
  }

  /** The live input is nothing but a voice that only plays the Keys: a second device beside a first is that voice, and the first is not. */
  private get inputIsVoice(): boolean {
    return this.voiceOnlyValue && !(this.second !== null && this.inputFormat !== null)
  }

  /**
   * What a take is recorded from now: the live input, or the Keys after
   * their effects and level while the input is nothing but a voice that
   * plays them. Sound made in the graph is heard as it is captured, so such
   * a take is not placed by the input's round trip.
   */
  get takeSource(): TakeSource {
    return this.inputIsVoice ? 'keys' : 'input'
  }

  /** Points the input's own keep capture at the input, as takes hear it, or at nothing. */
  private tapKeepInput(): void {
    const recorder = this.keepInputRecorder
    if (!recorder) return
    const dry = this.inputDry
    if (!this.hearsInput || !dry) recorder.disconnect()
    else recorder.connect(this.recordWetValue ? this.input.strip.fader : dry)
  }

  /** Points the keep capture at its channel, as that channel stands in the graph now. */
  private tapKeep(): void {
    const recorder = this.keepRecorder
    if (!recorder) return
    const source = this.keepChannel
    if (source === 'mix') {
      // With Auto gain on, the mix as it goes into the limiter: what the limiter turns it up by is in no
      // take, or the take, played through the same master, would be turned up a second time.
      const unlifted = this.mixBeforeAutoGain()
      if (unlifted) {
        if (this.keepTapped) this.engine.master.removeTap(recorder.node)
        this.keepTapped = false
        // Wired afresh each time: the master cuts every wire out of a node when the chain around it changes.
        recorder.disconnect()
        recorder.connect(unlifted)
        return
      }
      // After the master's effects: the master hands out copies of that.
      recorder.disconnect()
      if (!this.keepTapped) this.engine.master.addTap(recorder.node)
      this.keepTapped = true
      return
    }
    if (this.keepTapped) this.engine.master.removeTap(recorder.node)
    this.keepTapped = false
    // The input is heard by its own buffer, in both the choices that listen to it.
    const node =
      source === 'keys'
        ? this.synth.strip.fader
        : source === 'strokes'
          ? this.clips.strip.fader
          : null
    if (node) recorder.connect(node)
    else recorder.disconnect()
  }

  /**
   * Where the mix goes into the first of the master's limiters that turns it up (Auto gain on, not switched off),
   * if one does: with two of them, what the first adds is in no take either.
   */
  private mixBeforeAutoGain(): AudioNode | null {
    const master = this.engine.master
    const inserts = master.inserts
    for (let index = 0; index < inserts.length; index += 1) {
      const device = inserts[index]
      const lifts =
        device.id === MASTER_LIMITER &&
        !device.bypass &&
        LIMITER_AUTO_GAIN in device.params &&
        device.getParam(LIMITER_AUTO_GAIN) > 0
      // The fader feeds the first of the master's inserts.
      if (lifts) return index === 0 ? master.input : inserts[index - 1].output
    }
    return null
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
      spaceColour: () => this.engine.spaceColour(),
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
      const roomSec = track.spaceTailSec
      if (now < endsAt + roomSec + STAND_IN_TRACK_GRACE_SEC) continue
      track.dispose()
      this.standInTails.delete(sampleId)
    }
  }

  /** Points whatever listens to the live input at it, as its devices and what is made of them now stand. */
  private tapInput(): void {
    // The input's keep buffer hears it the way takes do.
    this.tapKeepInput()
    this.tapSing()
    this.tapModeEars()
    this.sendSecond()
    this.tapTake()
    this.holdKeep()
  }

  /**
   * Points the take recorder at what takes are recorded from: the live input,
   * after its effects and level or straight off the input format, or the
   * Keys. A recording under way goes over with it: the layer in hand ends
   * here, and the next is placed by the other's own delay.
   */
  private tapTake(): void {
    const from = this.takeSource
    if (from !== this.takenFrom) {
      this.takenFrom = from
      this.loopRecorderValue?.retake()
    }
    const recorder = this.takeRecorder
    if (!recorder) return
    const dry = this.inputDry
    if (from === 'keys') recorder.connect(this.synth.strip.fader)
    else if (!dry) recorder.disconnect()
    else recorder.connect(this.recordWetValue ? this.input.strip.fader : dry)
  }

  /**
   * The live input as it comes in, ahead of its effects, level and monitor
   * switch: its devices, each through its own channels, where they meet.
   * Null while no device plays in.
   */
  private get inputDry(): AudioNode | null {
    return this.inputFormat || this.second ? this.inputJoin : null
  }

  /** Puts a source where the live input goes: the input format, then the input track, with the recorders on it. */
  private routeInput(source: AudioNode, mode: InputMode): void {
    this.inputModeValue = mode
    this.inputFormat = new InputFormat(this.context, source, mode)
    this.joinInput(this.inputFormat.output)
    this.tapInput()
  }

  /** Brings a device's pair to where the input's devices meet, which the input track plays. */
  private joinInput(pair: AudioNode): void {
    const join = (this.inputJoin ??= this.context.createGain())
    pair.connect(join)
    if (this.input.source !== join) this.input.attach(join)
  }

  /** Takes the input off its track once no device is left playing in. */
  private leaveInput(): void {
    if (this.inputFormat || this.second) return
    // An engine taken down before this one (a render that fails lets go of its own) took the input's strip with it.
    if (!this.renderer.isDisposed) this.input.detach()
    // The track unwired the meeting point from all that listened to it: the next device meets at a new one,
    // which whatever records the input is pointed at afresh.
    this.inputJoin = null
  }

  private dropInput(): void {
    this.inputMeter?.splitter.disconnect()
    this.inputMeter = null
    // The format lets go of its source, which is all a node of somebody else's needs.
    this.inputFormat?.dispose()
    this.inputFormat = null
    this.inputNode = null
    this.stopInputStream()
    this.leaveInput()
  }

  private dropSecondInput(): void {
    const second = this.second
    if (!second) return
    this.second = null
    second.meter?.splitter.disconnect()
    second.trim.disconnect()
    second.toChannel.disconnect()
    second.toLimiter.disconnect()
    second.format.dispose()
    closeMicrophone(second.stream)
  }

  /** Points the second device's way past the effects at the master's limiter as the chain now stands. */
  private placeVoiceOver(): void {
    const second = this.second
    if (!second) return
    const into = this.pastMasterEffects()
    if (second.limiterIn === into) return
    second.toLimiter.disconnect()
    second.toLimiter.connect(into)
    second.limiterIn = into
  }

  /**
   * Where sound goes in to pass everything on the master but its limiter:
   * its plate, the vibe's medium, the Tone filter and the effects added to
   * it all come first. The last limiter there; with none (the person took
   * it off) the master's way out, so a voice over is heard all the same.
   */
  private pastMasterEffects(): AudioNode {
    const inserts = this.engine.master.inserts
    for (let index = inserts.length - 1; index >= 0; index -= 1) {
      if (inserts[index].id === MASTER_LIMITER) return inserts[index].input
    }
    return this.engine.master.destinationNode
  }

  /** What the context reports about its own buffering. */
  latency(): ContextLatency {
    return describeContextLatency(this.context)
  }

  /**
   * How long the master's own chain holds back everything that goes through
   * it, in seconds: its limiter looks ahead, and a plug-in on it may too.
   * What the transport plays now is heard this much after the output's own
   * delay. Link keeps the field in step by it, and a take from a Link channel
   * is placed by it.
   */
  masterLatencySec(): number {
    const report = this.engine.latencyReport()
    return report.sampleRate > 0 ? report.masterSamples / report.sampleRate : 0
  }

  /** The device the engine plays to; null while it is the system's own output. */
  get outputDeviceId(): string | null {
    return sinkOf(this.context as SinkContext)
  }

  /**
   * Moves the sound to another output device as it plays (null: back to the
   * system's own). The context keeps the rate it was opened at, so a device
   * running at another rate is resampled until audio starts again on it.
   * Rejects where the browser cannot choose an output or does not know the device.
   */
  async setOutputDevice(deviceId: string | null): Promise<void> {
    const context = this.context as SinkContext
    if (typeof context.setSinkId !== 'function') {
      throw new Error('This browser plays to the system output only.')
    }
    await context.setSinkId(deviceId ?? '')
  }

  /**
   * Play a chirp and time its return through the live input (speakers → mic
   * or a loopback cable). Requires an enabled input.
   */
  measureRoundTripLatency(
    options: Omit<MeasureRoundTripOptions, 'context' | 'input'> = {},
  ): Promise<RoundTripMeasurement> {
    // The first device alone: a second one hears the chirps too, at a delay of its own.
    const source = this.inputFormat?.output
    if (!source) return Promise.reject(new Error('Enable the live input before measuring'))
    return measureRoundTrip({ context: this.context, input: source, ...options })
  }

  private stopInputStream(): void {
    const stream = this.inputStream
    if (!stream) return
    this.inputStream = null
    closeMicrophone(stream)
  }

  // Decodes an audio file with the browser's decoder and keeps the result:
  // the peaks draw the clip, the buffer feeds clip playback, and the raw PCM
  // is what the codec-free core receives when auditioned. Decoding runs on
  // the engine's context so the PCM is already at the core's sample rate.
  //
  // The file is decoded here and not by the store: a kind the browser has no
  // reader for (an AIFF, a CAF) goes through as the WAV of its samples, and
  // one that cannot be decoded is refused with the reason (audio-file.ts).
  //
  // The store reads all of what it is given for its waveform and its kind,
  // on this thread. With `read`, the audio is read for that look wherever
  // `read` has it read (a worker), and the store takes the look with the
  // audio.
  async loadSample(sampleId: number, encoded: ArrayBuffer, read?: SoundReader): Promise<LoadedSample> {
    const buffer = await decodeAudioFile(this.context, encoded)
    const known = read ? knownSample(await lookFrom(read, wholeBuffer(buffer))) : undefined
    const loaded = await this.engine.samples.load(String(sampleId), buffer, known)
    if (sampleId === this.instrumentSampleId) this.feedInstrument()
    return loaded
  }

  /**
   * Keep rendered audio (a factory sound) as a sample, as if it had been
   * decoded from a file. Audio that comes with its look (sound-look.ts: a
   * worker rendered it, or an earlier visit kept it) is not read again for
   * its waveform and its kind; audio that comes without (a take) is read
   * wherever `read` has it read, and here when that gives nothing.
   */
  async adoptSample(sampleId: number, audio: PlanarAudio, read?: SoundReader): Promise<LoadedSample> {
    const look = knownLook(audio) ?? (read ? await lookFrom(read, audio) : undefined)
    const loaded = await this.engine.samples.load(String(sampleId), this.audioBuffer(audio), knownSample(look))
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

  /**
   * Plays a loaded sample once, into the master.
   *
   * `atPreviewVolume` is a sound being heard before it is used (a row of the browser): it sounds
   * at the preview level and follows it, all of it however long it is, from `fromSec` into it,
   * and `onEnded` is called when it has played out, not when it is stopped. It plays from a
   * source of its own, with a gain made at its level before it sounds: a gain that has been set
   * before, set again as a sound starts, lands a frame late on some blocks in Chromium, and that
   * frame of a quiet preview was heard at the level before, as a click.
   *
   * Left out, the sound is the brush heard while a stroke is painted: the audition core's single
   * sample voice plays it from its start as loud as a stroke of it, which is what painting with
   * it is to sound like, and as much of it as the voice holds.
   */
  playSample(
    sampleId: number,
    {
      atPreviewVolume = false,
      fromSec = 0,
      onEnded,
    }: { atPreviewVolume?: boolean; fromSec?: number; onEnded?: () => void } = {},
  ): void {
    const loaded = this.sample(sampleId)
    if (!loaded) return
    // One sample is auditioned at a time, whichever of the two plays it.
    if (atPreviewVolume) {
      if (this.sampleEnd !== null) this.stopVoice()
      this.hearSample(sampleId, loaded.buffer, fromSec, onEnded)
      return
    }
    this.stopHeard()
    if (this.voiceSampleId !== sampleId) {
      loadSampleIntoInstrument(this.audition, loaded.buffer)
      this.voiceSampleId = sampleId
    }
    playInstrumentSample(this.audition)
    // The voice plays it once and does not say when it is done.
    this.dropSampleEnd()
    this.sampleEnd = setTimeout(() => {
      this.sampleEnd = null
      this.auditionEnded()
    }, auditionSeconds(loaded.buffer) * 1000)
    this.foundLevel.auditionBegan()
  }

  /**
   * A row of the browser, from `fromSec` into its sound. From its first frame the sound is at
   * the preview level at once, its attack as it was made. From anywhere inside it the sound
   * comes up from nothing in a few milliseconds: a sound cut into where it is loud would click.
   */
  private hearSample(sampleId: number, buffer: AudioBuffer, fromSec: number, onEnded?: () => void): void {
    this.stopHeard()
    const durationSec = buffer.duration
    const from = Number.isFinite(fromSec) ? Math.min(Math.max(fromSec, 0), durationSec) : 0
    const now = this.context.currentTime
    const source = this.context.createBufferSource()
    const gain = this.context.createGain()
    const level = this.previewLevelValue
    const rises = from > 0
    gain.gain.value = rises ? 0 : level
    if (rises) gain.gain.setTargetAtTime(level, now, PREVIEW_LEVEL_GLIDE_SEC)
    source.buffer = buffer
    source.connect(gain)
    gain.connect(this.engine.master.input)
    const playing: HeardSample = {
      sampleId,
      source,
      gain,
      glide: { from: rises ? 0 : level, to: level, at: now },
      fromSec: from,
      at: now,
      durationSec,
    }
    source.onended = () => {
      if (this.heard !== playing) return
      this.heard = null
      gain.disconnect()
      this.auditionEnded()
      onEnded?.()
    }
    this.heard = playing
    this.foundLevel.auditionBegan()
    source.start(0, from)
  }

  /**
   * Where the row being heard stands: which sound, how far into it the play is, and how long
   * it is. Null with no row sounding; the brush heard while painting is not one.
   */
  heardPosition(): HeardPosition | null {
    const playing = this.heard
    if (!playing) return null
    const atSec = playing.fromSec + Math.max(0, this.context.currentTime - playing.at)
    return { sampleId: playing.sampleId, atSec: Math.min(atSec, playing.durationSec), durationSec: playing.durationSec }
  }

  stopSample(): void {
    this.stopVoice()
    this.stopHeard()
    this.auditionEnded()
  }

  private stopVoice(): void {
    stopInstrumentSample(this.audition)
    this.dropSampleEnd()
  }

  private stopHeard(): void {
    const playing = this.heard
    if (!playing) return
    this.heard = null
    this.fadeAway(playing)
  }

  private dropSampleEnd(): void {
    if (this.sampleEnd !== null) clearTimeout(this.sampleEnd)
    this.sampleEnd = null
  }

  /**
   * Reads what every hosted plug-in holds right now into the arrangement:
   * what to call before the arrangement is saved for the last time (the
   * window is closing), so a change the plug-in never announced is in it.
   * Resolves to how many plug-ins had something new.
   */
  capturePluginState(): Promise<number> {
    return captureNativeState(this.document, this.renderer, {
      onError: (error) =>
        console.warn('Ambient Town: a plug-in did not hand over its state', error),
    })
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
    this.desks?.dispose()
    this.keysMaker.dispose()
    this.makerPartsPick += 1
    for (const { device } of this.makerParts.values()) device.dispose()
    this.makerParts.clear()
    for (const { device, timer } of this.makerTails) {
      clearTimeout(timer)
      device.dispose()
    }
    this.makerTails.clear()
    this.metronome?.stop()
    this.forgetStrokeEdits()
    this.loopRecorderValue?.dispose()
    this.takeRecorder?.dispose()
    this.keepBufferValue?.dispose()
    this.keepInputBufferValue?.dispose()
    this.keepInputRecorder?.dispose()
    this.singRecorderValue?.dispose()
    for (const voice of this.recordVoices.values()) void voice.then((made) => made.dispose()).catch(() => {})
    this.recordVoices.clear()
    for (const ear of this.modeEars.values()) {
      if (ear.tapped) this.engine.master.removeTap(ear.recorder.node)
      ear.recorder.dispose()
    }
    this.modeEars.clear()
    this.modeEarsMaking.clear()
    for (const head of this.reelHeads.values()) void head.then((made) => made.dispose()).catch(() => {})
    this.reelHeads.clear()
    void this.callVoiceValue?.voice.then((voice) => voice?.dispose())
    this.callVoiceValue = null
    if (this.keepTapped && this.keepRecorder) this.engine.master.removeTap(this.keepRecorder.node)
    this.keepRecorder?.dispose()
    for (const { bridge } of this.standIns.values()) bridge.stop()
    this.standIns.clear()
    this.standInHeads?.dispose()
    this.standInHeads = null
    for (const { track } of this.standInTails.values()) track.dispose()
    this.standInTails.clear()
    this.dropSecondInput()
    this.dropInput()
    this.stopPreview()
    this.stopHeard()
    this.dropSampleEnd()
    this.foundLevel.dispose()
    for (const { timer } of this.syncs.values()) clearTimeout(timer)
    this.syncs.clear()
    this.stopFollowing()
    this.dropSpaceTravel()
    this.dropVibeRoomTimer()
    this.stopFollowingPlugins()
    this.stopFollowingTransport()
    this.stopFollowingMaster()
    this.renderListeners.clear()
    this.arbiter.dispose()
    // The audition core is no track's, so the engine does not take it down;
    // nor does a bus take down its inserts: the stages are this engine's to
    // end, and the vibe's holds a device. Left alone each would keep its
    // memory for as long as the page lives, and every export builds them anew.
    this.audition.dispose()
    this.vibeStage.dispose()
    this.toneStage.dispose()
    this.engine.dispose()
  }

  async close(): Promise<void> {
    this.dispose()
    await this.context.close()
  }
}

/**
 * Leaves `document` in a state the engine can render. An arrangement saved
 * without an instrument track or before the master had its limiter is given
 * them, and whatever it names that this build does not have is stood in for
 * and stays in it; a document that still cannot be rendered, or that this app
 * did not write, is replaced by an empty arrangement and returned as text so
 * the caller can keep it.
 */
function makePlayable(document: ScoreDocument, engine: Engine): string | null {
  if (bringUpToDate(document, engine.devices)) return null
  const unplayable = serializeScore(document.score)
  document.load(createArrangementScore())
  return unplayable
}

/**
 * Brings an arrangement written by another build up to this one, in place.
 * One from an earlier build is given what a new one starts with. One from a
 * later build keeps what this one does not have: its devices and presets as
 * stand-ins in the registry (`standInForUnknown`), and the settings this
 * build's devices have no parameter for beside them (`repairOps`), which a
 * build that has the parameter takes back (`restoreOps`). None of it is an
 * undo step. False when it still cannot be rendered, or this app did not
 * write it.
 */
function bringUpToDate(document: ScoreDocument, devices: DeviceRegistry): boolean {
  if (!isArrangementScore(document.score)) return false
  standInForUnknown(document.score, devices)
  // Saved by an earlier build: it gets what a new one starts with (the instrument track, the master's limiter).
  const upgrades = [...upgradeOps(document.score), ...restoreOps(document.score, devices)]
  if (upgrades.length > 0) {
    document.apply(
      { type: 'batch', ops: upgrades, label: 'Bring up to this build' },
      { history: false },
    )
  }
  const repairs = repairOps(document.score, devices)
  if (repairs.length > 0) {
    document.apply(
      { type: 'batch', ops: repairs, label: 'Keep settings this build lacks' },
      { history: false },
    )
  }
  return isRenderable(document.score, devices)
}
