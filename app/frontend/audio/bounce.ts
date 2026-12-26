// Bounce: the arrangement rendered to a WAV file, faster than real time.
//
// The library renders an engine on an offline context from a virtual clock,
// so a bounce is a function of the arrangement alone. This module reads what
// the running engine is playing (strokes as clips, level lanes, the mixer, the
// effect chains, the master's plate among them) and builds the same graph a second time with
// `LiveEngine.build`, the code that built the first: the strokes and lanes go
// into the second engine's own score document, as they do in the first. The
// timeline is rendered without the loop, the reverb rings out after the last
// stroke instead of being cut, and the file ends where the sound does.
//
// A bounce can hold more than one pass of the loop. The passes are laid end
// to end on the one timeline of the render (`unrollPasses`): each has the
// strokes the piece's seed gives that pass (a stroke with a chance sits some
// out, `audio/passes.ts`), and the chords drift from round to round as they
// do live. So the file is the piece from its first pass on, the same every
// time it is exported with that seed: the same strokes at the same frames.
// The samples are the same to within two steps of 24 bits, and not always to
// the bit: where three sounds or more reach one node at once, a browser sums
// them in an order of its own from render to render, and floats summed in
// another order round another way. One or two sounds most often give the
// same bytes; the README's Export section has the rarer second cause (a voice
// that ends still moving is taken out of the render at a block the page picks).
//
// A bounce has one of two shapes. A one shot starts on the first pass and
// rings out after the last. A loop is a file to be played round and round:
// the last pass is rendered once more in front of the first and not written
// (more than one where a stroke from before it still sounds in it,
// `loopLeadPasses`), so what it leaves ringing lies under the start of the
// file, and the file ends on the loop's edge without a tail. Its last 20 ms
// cross onto the last of that lead-in (`keepLoop`), which is what its first
// frame follows in the render: what runs on by itself (the reverb's
// modulation, a chorus) is at another turn there than at the file's end, and
// cut as it was the join was a step. Played on repeat, its end runs into its
// start as the piece does when it comes round.
//
// A third shape is a one shot with another ending. A fade-out starts on the
// first pass too, and after the last the piece plays on, into the passes
// that would come next, while the file is turned down to nothing over a
// number of seconds. Every pass asked for is heard whole, and the file ends
// on silence where the fade does, with no tail after it.
//
// A one shot and a fade-out can come in slowly as well (`fade-in.ts`): the
// whole file turned up from silence over a number of seconds, or the piece
// built up layer by layer, each band of the field on a fade of its own. A
// loop starts where its end leaves off, so it has no fade in.
//
// The instrument is in the file for what plays it without a hand on it: the
// notes the latch holds and the generated chords. An instrument takes notes
// as messages with no timestamp, so the render is held at each note's time,
// the messages are sent, and once the audio thread has them the render
// carries on: a note lands on the 128 frame block at or after its time, the
// same place every time.
//
// Not in a bounce: what is played by hand (the keys, MIDI, the live input).
// A sound that has strokes and no audio stops a bounce while it is still
// loading. One that is known to be gone (`BounceOptions.gone`) does not: its
// strokes are silent in the file, as they are when the piece plays. A variant
// that strokes play stops one too while it is on its way
// (`BounceOptions.loading`): with no audio and none coming, its strokes play
// the sound as it is listed.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import {
  ParamLane,
  ScoreDocument,
  FINGER_AXES,
  canHoldRender,
  clipSourceOnPass,
  defaultStrip,
  encodeWav,
  groupDestination,
  holdRenderAt,
  isAlignmentDelay,
  isModulatedDevice,
  renderOffline,
  scoreDeviceModulations,
  type Breakpoint,
  type ChannelStrip,
  type Clip,
  type Device,
  type DeviceRegistry,
  type Engine,
  type OfflineContextFactory,
  type Operation,
  type ParamModulation,
  type PlanarAudio,
  type Score,
  type WavBitDepth,
} from '@kieranklaassen/live-mix'
import { limitRendered } from '@kieranklaassen/live-mix/dsp'
import {
  NativeDevice,
  isMissingNativeDevice,
  isNativeDeviceId,
  nativePluginName,
} from '@kieranklaassen/live-mix/native'

import { NO_NOTES, hasNotes, planNotes, type BounceNotes, type NoteEvent, type PlannedMaker } from './bounce-notes'
import {
  FADE_IN_SEC,
  FADE_IN_SILENT_DB,
  clampFadeInSec,
  fadeInLane,
  fadeInto,
  inLayers,
  type FadeIn,
  type FadeWindow,
  type StrokeHeights,
} from './fade-in'
import { clampExportPasses, maxExportPasses, seedOf, strokeSounds } from './passes'
import { lanePassesIn } from './realign'
import {
  BRUSH_TRIM_DEVICE,
  BRUSH_TRIM_PARAM,
  CLIPS_GROUP,
  LIMITER_AUTO_GAIN,
  MAKER_META,
  MASTER_LIMITER,
  SYNTH_TRACK,
  brushLaneId,
  brushTrackName,
  channelGroupName,
  createArrangementScore,
  instrumentOf,
  sampleSourceId,
  soundOps,
} from './arrangement-score'
import { isUnknownDevice, nameFromId } from './unknown-devices'
import { makerEntry } from './note-maker'
import { VIBE_META, type VibeSetting } from './vibes'
import {
  BRUSH_PINNED_INSERTS,
  LIVE_ENGINE_OPTIONS,
  LOOP_LENGTH_SEC,
  LiveEngine,
  SCHEDULE_TICK_MS,
  type BrushTrack,
  type LiveEngineDeviceOptions,
  type ZoneInstrument,
} from './live-engine'

/** How long past the last stroke a render runs: the longest the mix may ring on. A tail still sounding there is faded. */
export const BOUNCE_TAIL_MAX_SEC = 30
/** Below this the tail counts as over: -80 dBFS. */
export const BOUNCE_SILENCE_FLOOR = 1e-4
/** Silence kept after the last audible frame, so the file does not end on the floor's edge. */
export const BOUNCE_TAIL_MARGIN_SEC = 0.25
/** The fade a tail gets when it is still sounding at the cap. */
export const BOUNCE_CUT_FADE_SEC = 2
export const BOUNCE_BIT_DEPTH: WavBitDepth = 24
/** How long a fade-out's fade is when nothing else is asked: slow enough to be heard as an ending. */
export const BOUNCE_FADE_SEC = 20
export const BOUNCE_FADE_MIN_SEC = 1
export const BOUNCE_FADE_MAX_SEC = 120
/** A stroke this close under the lead-in's start is on it, worked out with another rounding. */
const LEAD_EDGE_SEC = 1e-6
/** The block an audio context renders in: a note can only start on one. */
export const RENDER_QUANTUM_FRAMES = 128

/** A device as a bounce rebuilds it: its registry id and every parameter. */
export interface DeviceState {
  id: string
  params: Record<string, number>
  /**
   * A hosted plug-in's own state, as its preset file would hold it: what it
   * keeps besides its parameters (a loaded sample, a mode with no knob).
   */
  state?: string
  /**
   * The LFOs on its knobs, by parameter, as the effect's worklet works them
   * out: `params` holds where each knob is set, and this what swings it. From
   * the top of the clock, so the same piece exports the same every time.
   */
  modulations?: Record<string, ParamModulation>
  /** A channel's strip of the desk the mix is on (`desks.ts`): in a bounce as it is live, and left out of a merge of strokes. */
  desk?: true
}

export interface StripState {
  inputGain: number
  level: number
  pan: number
  mute: boolean
  solo: boolean
}

/** A variant of a sound as a render plays it: the sample id its clips name, and its audio. */
export interface BrushVariant {
  sampleId: number
  buffer: AudioBuffer
}

/**
 * A sound's strokes as a render plays them, with the audio of the variants
 * they name: the one a stroke plays, and for a stroke that takes chords in
 * turn (`pages/live/stroke-chords.ts`) the one of each chord. A stroke whose
 * variant has no audio here (it is still being rendered, or could not be)
 * plays the sound as it is listed, and a chord that has none plays what the
 * stroke starts on: a file has no stroke that is silent for that. `missing`
 * is the variants that had none: a render waits for one that is on its way
 * (`BounceOptions.loading`).
 */
export function playedVariants(
  sampleId: number,
  clips: readonly Clip[],
  audio: (sampleId: number) => AudioBuffer | null,
): { clips: Clip[]; variants: BrushVariant[]; missing: number[] } {
  const own = sampleSourceId(sampleId)
  const variants = new Map<string, BrushVariant | null>()
  /** The source as the render has it: itself where its audio is here, else `otherwise`. */
  const had = (sourceId: string, otherwise: string): string => {
    if (sourceId === own) return own
    if (!variants.has(sourceId)) {
      const variant = Number(sourceId)
      const buffer = Number.isSafeInteger(variant) ? audio(variant) : null
      variants.set(sourceId, buffer ? { sampleId: variant, buffer } : null)
    }
    return variants.get(sourceId) ? sourceId : otherwise
  }
  const played = clips.map((clip): Clip => {
    const sourceId = had(clip.sourceId, own)
    if (!clip.turns) return { ...clip, sourceId }
    return { ...clip, sourceId, turns: { ...clip.turns, sourceIds: clip.turns.sourceIds.map((each) => had(each, sourceId)) } }
  })
  return {
    clips: played,
    variants: [...variants.values()].filter((variant) => variant !== null),
    missing: [...variants].flatMap(([sourceId, variant]) => (variant === null ? [Number(sourceId)] : [])),
  }
}

/** One sound's part of the mix: its strokes, its level lane, its mixer row and its effects. */
export interface BrushState {
  sampleId: number
  /** How long the sound's lane is when it loops at a length of its own (`audio/realign.ts`). Absent: the field's loop. */
  laneSec?: number
  buffer: AudioBuffer | null
  clips: Clip[]
  /**
   * The variants of the sound its strokes play (`pages/live/stroke-variants.ts`),
   * each with its audio: a clip names the one it plays as its source. Absent
   * when every stroke plays the sound as it is listed.
   */
  variants?: BrushVariant[]
  /** The variants its strokes name that have no audio here, so that those strokes play the sound as it is listed. Absent when there is none. */
  missing?: number[]
  automation: Breakpoint[]
  strip: StripState
  effects: DeviceState[]
  /**
   * The merged channel the sound plays through (`pages/live/channel-merge.ts`),
   * as the sound that channel is named after: its track feeds that channel's
   * bus (`MixState.channels`). Absent: it plays straight into the clips bus.
   */
  channel?: number
  /** The fade the sound comes in on, in a render that comes in by layer (`fade-in.ts`): a second level lane, over its own. */
  fadeIn?: FadeWindow
}

/** The bus of a merged channel: the mixer row and the effects every sound of the channel plays through. */
export interface ChannelState {
  /** The sound the channel is named after. */
  sampleId: number
  strip: StripState
  effects: DeviceState[]
}

/** What the keys play: the instrument, its settings, its mixer strip and its effects. */
export interface InstrumentState {
  /** `BUILT_IN_INSTRUMENT` or a registry id. */
  id: string
  params: Record<string, number>
  /** A hosted instrument's own state; see `DeviceState.state`. */
  state?: string
  /** The level a note without velocity is played at. */
  keyGain: number
  strip: StripState
  effects: DeviceState[]
  /** The sound a sample instrument plays, when it has one that is decoded. */
  sample: { id: number; buffer: AudioBuffer } | null
  /** The made instrument the Zone Sampler plays, with its sounds; left out or null where it plays none. */
  zones?: ZoneInstrument | null
  /** The fade it comes in on, in a render that comes in by layer: with the first band. */
  fadeIn?: FadeWindow
  /** The note maker that writes its notes, with the key it counts in; left out or null where the keys go straight to it. */
  maker?: PlannedMaker | null
}

/** Everything a bounce needs from the running engine, copied so later edits do not reach it. */
export interface MixState {
  sampleRate: number
  masterLevel: number
  /** The master's effects in order, its plate among them while that is on. */
  masterEffects: DeviceState[]
  /**
   * How many of `masterEffects` come before the vibe's medium, which stands
   * right behind the master's plate (`master-stages.ts`). Left out or 0, the
   * medium comes first, as on a master without a plate.
   */
  masterStagesAt?: number
  /** The vibe of the piece: its room and its medium (`vibes.ts`). */
  vibe: VibeSetting
  /** The bus all painted sound runs through. */
  clips: { strip: StripState; effects: DeviceState[] }
  brushes: BrushState[]
  /** The buses of the merged channels; absent or empty when no two sounds share a channel. */
  channels?: ChannelState[]
  instrument: InstrumentState
  /** The piece's seed: which passes a stroke with a chance sounds on. */
  seed: number
}

/** The states of the hosted plug-ins in a mix, read before it is captured. */
export type PluginStates = ReadonlyMap<Device, string>

const NO_STATES: PluginStates = new Map()

/** What moves a device's knobs in the arrangement, for the render to make it with; nothing for a device nothing moves. */
type Moved = (device: Device) => Record<string, ParamModulation> | undefined

const UNMOVED: Moved = () => undefined

/** The LFOs the arrangement routes onto the knobs of the engine's devices. */
function movedIn(live: LiveEngine): Moved {
  const score = live.document.score
  if (score.routes.length === 0) return UNMOVED
  return (device) => {
    const id = live.arbiter.deviceIdFor(device)
    // Only what the device moves itself: the engine's matrix sends values from the page, which a render has no clock for.
    if (id === undefined || !isModulatedDevice(device)) return undefined
    const found = scoreDeviceModulations(score, id)
    return Object.keys(found).length > 0 ? found : undefined
  }
}

function deviceState(device: Device, states: PluginStates = NO_STATES, moved: Moved = UNMOVED): DeviceState {
  const params: Record<string, number> = {}
  for (const name of Object.keys(device.params)) params[name] = device.getParam(name)
  const state = states.get(device)
  const modulations = moved(device)
  return {
    id: device.id,
    params,
    ...(state === undefined ? {} : { state }),
    ...(modulations === undefined ? {} : { modulations }),
  }
}

/**
 * The effects of a chain after its pinned inserts. A bypassed effect passes
 * its input through, so it is left out; so is the stand-in for a plug-in that
 * is not there, and the delay the library adds to line tracks up, which the
 * render works out again for itself.
 */
function effectsOf(
  inserts: readonly Device[],
  pinned: number,
  states: PluginStates = NO_STATES,
  moved: Moved = UNMOVED,
  laid: (device: Device) => boolean = () => false,
): DeviceState[] {
  return inserts
    .slice(pinned)
    .filter(
      (device) => !device.bypass && !isAlignmentDelay(device) && !isMissingNativeDevice(device),
    )
    .map((device) => ({ ...deviceState(device, states, moved), ...(laid(device) ? { desk: true as const } : {}) }))
}

/**
 * Asks every hosted plug-in in the mix for its state, so the render starts
 * each on what it holds now and not only on its knobs. A plug-in that does
 * not answer is rendered from its parameters.
 */
export async function capturePluginStates(live: LiveEngine): Promise<PluginStates> {
  const hosted = [
    live.synth.device,
    ...live.synth.strip.inserts,
    ...live.engine.master.inserts,
    ...live.clips.strip.inserts,
    ...live.brushTracks().flatMap(({ track }) => track.strip.inserts),
    ...live.channelBuses().flatMap(({ bus }) => bus.strip.inserts),
  ].filter((device): device is NativeDevice => device instanceof NativeDevice)
  const states = new Map<Device, string>()
  await Promise.all(
    hosted.map(async (device) => {
      try {
        states.set(device, await device.getState())
      } catch {
        // Its parameters still go across.
      }
    }),
  )
  return states
}

function stripState(strip: ChannelStrip): StripState {
  return {
    inputGain: strip.inputGain,
    level: strip.level,
    pan: strip.pan,
    mute: strip.mute,
    solo: strip.solo,
  }
}

function instrumentState(live: LiveEngine, states: PluginStates, moved: Moved): InstrumentState {
  const sampleId = live.instrumentSample
  const buffer = sampleId === null ? null : (live.sample(sampleId)?.buffer ?? null)
  const device = deviceState(live.synth.device, states)
  return {
    id: live.instrumentId,
    params: device.params,
    ...(device.state === undefined ? {} : { state: device.state }),
    keyGain: live.keyGain,
    strip: stripState(live.synth.strip),
    effects: effectsOf(live.synth.strip.inserts, 0, states, moved),
    sample: sampleId !== null && buffer ? { id: sampleId, buffer } : null,
    zones: live.zoneInstrument,
    ...(live.makerPlays && live.maker
      ? { maker: { maker: live.maker, key: live.makerKey, parts: live.makerPartsLoaded } }
      : {}),
  }
}

/** One sound's strokes, lane length and level line as the piece's own score has them (`LiveEngine.wholePiece`). */
function brushInPiece(piece: Score, sampleId: number): { clips: readonly Clip[]; laneSec: number | null; breakpoints: readonly Breakpoint[] } {
  const track = piece.tracks.find((candidate) => candidate.id === brushTrackName(sampleId))
  const lane = piece.lanes.find((candidate) => candidate.id === brushLaneId(sampleId))
  return {
    clips: track?.kind === 'audio' ? track.clips : [],
    laneSec: track?.kind === 'audio' ? (track.loopLengthSec ?? null) : null,
    breakpoints: lane?.breakpoints ?? [],
  }
}

/**
 * Reads the mix off the running engine. Synchronous, so it is one moment of
 * it; `states` is what `capturePluginStates` read just before.
 */
export function captureMix(live: LiveEngine, states: PluginStates = NO_STATES): MixState {
  // The master's effects alone: the stages the engine keeps among them are built again by the render's own engine.
  const master = live.masterEffects
  const moved = movedIn(live)
  // Under a loop brace the graph plays a part of the piece, cut out and laid from 0. A file is the piece:
  // where each stroke lies, each sound's lane and its level line are then read off the piece itself.
  const whole = live.wholePiece
  // A performance is not the piece: with the Space dial turned, the plate still reads as the mix it was composed at.
  const masterEffects = effectsOf(master.inserts, 0, states, moved)
  // Where the vibe's medium stands among them: behind as many of the effects that go across as it is behind on the graph.
  const all = live.engine.master.inserts
  const ahead = all.slice(0, Math.max(0, all.indexOf(live.vibeStage))).filter((device) => device !== live.toneStage)
  const masterStagesAt = effectsOf(ahead, 0).length
  return {
    sampleRate: live.context.sampleRate,
    masterLevel: master.targetLevel,
    masterEffects,
    masterStagesAt,
    vibe: { ...live.vibe },
    clips: {
      strip: stripState(live.clips.strip),
      effects: effectsOf(live.clips.strip.inserts, 0, states, moved),
    },
    brushes: live.brushTracks().map(({ sampleId, track, automation }) => {
      const scored = whole ? brushInPiece(whole, sampleId) : null
      const { clips, variants, missing } = playedVariants(
        sampleId,
        scored ? scored.clips : track.clips.all(),
        (variant) => live.sample(variant)?.buffer ?? null,
      )
      const channel = live.channelStrip(sampleId)
      const laneSec = scored ? scored.laneSec : track.loopLengthSec
      return {
        sampleId,
        ...(laneSec != null ? { laneSec } : {}),
        buffer: live.sample(sampleId)?.buffer ?? null,
        clips,
        ...(variants.length > 0 ? { variants } : {}),
        ...(missing.length > 0 ? { missing } : {}),
        automation: (scored ? scored.breakpoints : automation.breakpoints).map((point) => ({ ...point })),
        strip: stripState(track.strip),
        effects: effectsOf(track.strip.inserts, BRUSH_PINNED_INSERTS, states, moved, (device) => live.isDeskStrip(device)),
        ...(channel?.shared ? { channel: channel.channel } : {}),
      }
    }),
    channels: live.channelBuses().map(({ sampleId, bus }) => ({
      sampleId,
      strip: stripState(bus.strip),
      effects: effectsOf(bus.strip.inserts, 0, states, moved, (device) => live.isDeskStrip(device)),
    })),
    instrument: instrumentState(live, states, moved),
    seed: seedOf(live.document.score),
  }
}

/** The id a stroke's clip has on a later pass of an unrolled render; the first pass keeps its own. */
export function passClipId(clipId: string, pass: number): string {
  return pass === 0 ? clipId : `${clipId}@${pass + 1}`
}

/**
 * The id a stroke's clip has in the pass a loop is led in with, which is
 * rendered and not written. A lane shorter than the field's pass comes round
 * inside the lead-in more than once: `instance` counts those copies from 0.
 */
export function leadClipId(clipId: string, instance = 0): string {
  return instance === 0 ? `${clipId}@lead` : `${clipId}@lead${instance + 1}`
}

/**
 * A file to play once, with its tail; one to play round and round; or one to
 * play once that plays on past its last pass and fades to silence.
 */
export type BounceShape = 'one-shot' | 'loop' | 'fade-out'

/** A fade's length in seconds, from anything typed: a whole number of them, within what a fade may be. */
export function clampFadeSec(fadeSec: number): number {
  if (!Number.isFinite(fadeSec)) return BOUNCE_FADE_SEC
  return Math.min(BOUNCE_FADE_MAX_SEC, Math.max(BOUNCE_FADE_MIN_SEC, Math.round(fadeSec)))
}

/** How many passes after the last a fade of `fadeSec` plays into: the piece goes on under it. */
export function fadePasses(fadeSec: number, passSec: number = LOOP_LENGTH_SEC): number {
  if (!(fadeSec > 0) || !(passSec > 0)) return 0
  return Math.ceil(fadeSec / passSec - LEAD_EDGE_SEC)
}

/**
 * The passes a render lays end to end, in order (0 is the piece's first). A
 * loop is led in with its own last passes, `leadPasses` of them: that is what
 * is heard before the first when the file repeats.
 */
export function passOrder(passes: number, shape: BounceShape, leadPasses = 1): number[] {
  const order = Array.from({ length: passes }, (_, pass) => pass)
  return shape === 'loop' ? [...order.slice(passes - leadPasses), ...order] : order
}

/**
 * One sound's level lane over `count` passes laid end to end. Live, the
 * lane is read at the playhead: before its first breakpoint it has that
 * one's value, after its last it holds, and at the loop's end it starts
 * again. So each pass here begins on the first value and holds its last up
 * to the next. `open` says the last pass runs on past the loop's end, as a
 * one shot's does and a loop's does not.
 */
function unrollLane(
  breakpoints: readonly Breakpoint[],
  count: number,
  passSec: number,
  open = true,
): Breakpoint[] {
  if (breakpoints.length === 0 || (count <= 1 && open)) {
    return breakpoints.map((point) => ({ ...point }))
  }
  const out: Breakpoint[] = []
  for (let pass = 0; pass < count; pass += 1) {
    const last = pass === count - 1
    // What lies past the loop's end is only reached on a last pass that runs on.
    const inPass =
      last && open ? breakpoints : breakpoints.filter((point) => point.timeSec < passSec)
    if (inPass.length === 0) continue
    const at = pass * passSec
    if (pass > 0 && inPass[0].timeSec > 0) {
      out.push({ timeSec: at, value: inPass[0].value, curve: 'step' })
    }
    inPass.forEach((point, index) => {
      const held = !last && index === inPass.length - 1
      out.push({ ...point, timeSec: at + point.timeSec, ...(held ? { curve: 'step' } : {}) })
    })
  }
  return out
}

/** How long before a loop's lead-in ends a lane lets go of its last value there, for the piece's first. */
const LEAD_JOIN_SEC = 0.001

/**
 * A lane over the piece, with the last `leadSec` before `totalSec` put in
 * front of it: what a loop is led in with when the lane does not come round
 * with the field. The lead-in starts on the value the lane has there, goes
 * the way it was going, and gives way to the piece's first value at the join.
 */
function leadLane(points: readonly Breakpoint[], totalSec: number, leadSec: number): Breakpoint[] {
  if (points.length === 0) return []
  const lane = new ParamLane({ breakpoints: points })
  const from = totalSec - leadSec
  const join = totalSec - LEAD_JOIN_SEC
  // The segment the lead-in starts part-way through keeps its shape.
  const under = [...points].reverse().find((point) => point.timeSec <= from)
  const out: Breakpoint[] = [
    { timeSec: 0, value: lane.valueAt(from), ...(under?.curve ? { curve: under.curve } : {}) },
  ]
  for (const point of points) {
    if (point.timeSec > from && point.timeSec < join) {
      out.push({ ...point, timeSec: point.timeSec - from })
    }
  }
  out.push({ timeSec: leadSec - LEAD_JOIN_SEC, value: lane.valueAt(join), curve: 'step' })
  if (points[0].timeSec > 0) out.push({ timeSec: leadSec, value: points[0].value, curve: 'step' })
  for (const point of points) out.push({ ...point, timeSec: leadSec + point.timeSec })
  return out
}

/**
 * How many passes a loop is led in with: its last, and as many before that as
 * it takes for every stroke still sounding in the last to start inside the
 * lead-in. A stroke on a lane of its own can start before the field's last
 * pass and sound on into it, even past the end; led in with one pass it would
 * be missing from the join, and what it sends to the reverb with it. Never
 * more passes than the loop has, since no stroke starts before the piece.
 *
 * The render is one buffer in memory, and the longest export (`most` passes)
 * is led in with one pass: a longer lead-in is only what fits in a render of
 * that length, so a loop of the most passes keeps the one.
 */
export function loopLeadPasses(
  brushes: readonly BrushState[],
  passes: number,
  seed: number,
  passSec: number = LOOP_LENGTH_SEC,
  most: number = maxExportPasses(passSec),
): number {
  const totalSec = passes * passSec
  const lastSec = totalSec - passSec
  let fromSec = lastSec
  for (const brush of brushes) {
    const laneSec = brush.laneSec ?? passSec
    const lanePasses = laneSec !== passSec ? lanePassesIn(laneSec, totalSec) : passes
    for (let pass = 0; pass < lanePasses; pass += 1) {
      for (const clip of brush.clips) {
        const startSec = clip.startSec + pass * laneSec
        if (startSec >= fromSec - LEAD_EDGE_SEC) continue
        if (clip.muted || startSec + clip.durationSec <= lastSec + LEAD_EDGE_SEC) continue
        if (!strokeSounds({ id: clip.id, chance: clip.chance ?? 1 }, pass, seed)) continue
        fromSec = startSec
      }
    }
  }
  const before = Math.ceil((lastSec - fromSec - LEAD_EDGE_SEC) / passSec)
  const room = Math.max(1, most + 1 - passes)
  return Math.min(Math.max(1, passes), 1 + Math.max(0, before), room)
}

/**
 * The brushes with `passes` passes of the loop laid end to end: pass `n`
 * (from 0) has, `n` loops along, the strokes that sound on it with this
 * seed, each on the audio it plays on that pass (a stroke that takes chords
 * in turn plays another every so many). No clip keeps a chance or its turns,
 * so the render plays exactly what is laid out.
 *
 * A sound whose lane loops at a length of its own is laid out at that length
 * for as long as the field's passes last, and its chances are drawn on its
 * own passes, so the file has the lanes sliding apart as they do live. The
 * file ends with the field's last pass: a lane's pass that begins before
 * then is in it, with the strokes that start before then.
 *
 * As a loop, what is heard over the end of the piece comes once more in
 * front of its start: the last passes themselves (`passOrder`), and of a
 * lane with a length of its own whatever it plays in that stretch. The
 * lead-in is `leadPasses` long, by default as long as `loopLeadPasses` asks.
 * The file closes on itself in sound either way; it closes on itself as a
 * piece when the lanes are back at their starts at its end (`loopComesRound`).
 */
export function unrollPasses(
  brushes: readonly BrushState[],
  passes: number,
  seed: number,
  passSec: number = LOOP_LENGTH_SEC,
  shape: BounceShape = 'one-shot',
  leadPasses: number = shape === 'loop' ? loopLeadPasses(brushes, passes, seed, passSec) : 0,
): BrushState[] {
  const loop = shape === 'loop'
  const totalSec = passes * passSec
  const leadSec = loop ? leadPasses * passSec : 0
  // The passes of the field in the render, the lead-in counted.
  const places = passOrder(passes, shape, leadPasses).length
  return brushes.map((brush) => {
    const laneSec = brush.laneSec ?? passSec
    const own = laneSec !== passSec
    const lanePasses = own ? lanePassesIn(laneSec, totalSec) : passes
    const lead: Clip[] = []
    // How many copies of each stroke the lead-in already holds, so each has its own id.
    const leads = new Map<string, number>()
    const clips: Clip[] = []
    for (let pass = 0; pass < lanePasses; pass += 1) {
      for (const clip of brush.clips) {
        const startSec = clip.startSec + pass * laneSec
        if (own && startSec >= totalSec) continue
        if (!strokeSounds({ id: clip.id, chance: clip.chance ?? 1 }, pass, seed)) continue
        const { chance: _chance, turns: _turns, ...laid } = clip
        // The render's clock counts no passes: what the stroke plays on this one is written out.
        const played = { ...laid, sourceId: clipSourceOnPass(clip, pass) }
        clips.push({
          ...played,
          id: passClipId(clip.id, pass),
          // A lane of the field's length is counted in whole passes, as the field is.
          startSec: own ? leadSec + startSec : clip.startSec + (places - passes + pass) * passSec,
        })
        if (!loop) continue
        // Where the stroke starts in the lead-in, when it starts there at all.
        const leadAt = own
          ? startSec - (totalSec - leadSec)
          : pass >= passes - leadPasses
            ? clip.startSec + (pass - (passes - leadPasses)) * passSec
            : -1
        if (leadAt > -LEAD_EDGE_SEC) {
          const instance = leads.get(clip.id) ?? 0
          leads.set(clip.id, instance + 1)
          lead.push({ ...played, id: leadClipId(clip.id, instance), startSec: Math.max(0, leadAt) })
        }
      }
    }
    const automation = !own
      ? unrollLane(brush.automation, places, passSec, !loop)
      : loop
        ? leadLane(unrollLane(brush.automation, lanePasses, laneSec, false), totalSec, leadSec)
        : unrollLane(brush.automation, lanePasses, laneSec)
    return { ...brush, clips: [...lead, ...clips], automation }
  })
}

/**
 * Whether a loop of `passes` passes ends with every lane back at its start,
 * so that played round it is the piece coming round and not a cut back to
 * the beginning. Always, when every lane is the field's length.
 */
export function loopComesRound(
  laneSecs: readonly number[],
  passes: number,
  passSec: number = LOOP_LENGTH_SEC,
): boolean {
  const totalSec = passes * passSec
  return laneSecs.every((laneSec) => {
    if (laneSec === passSec) return true
    const turns = totalSec / laneSec
    return Math.abs(turns - Math.round(turns)) * laneSec <= LEAD_EDGE_SEC
  })
}

/**
 * The brushes with only the strokes that start before `endSec`: what a
 * render that stops there plays. A stroke that starts before it and runs on
 * past it stays whole, and is cut with the render.
 */
export function startingBefore(brushes: readonly BrushState[], endSec: number): BrushState[] {
  return brushes.map((brush) => ({
    ...brush,
    clips: brush.clips.filter((clip) => clip.startSec < endSec - LEAD_EDGE_SEC),
  }))
}

/** Where the last stroke ends, in seconds; 0 for an empty field. */
export function arrangementEndSec(mix: MixState): number {
  let end = 0
  for (const brush of mix.brushes) {
    for (const clip of brush.clips) end = Math.max(end, clip.startSec + clip.durationSec)
  }
  return end
}

/**
 * The sounds that have strokes and no audio in the engine. One of them is on
 * its way, and cannot be rendered yet, unless it is known to be gone
 * (`BounceOptions.gone`).
 */
export function undecodedSamples(mix: MixState): number[] {
  return mix.brushes
    .filter((brush) => brush.clips.length > 0 && brush.buffer === null)
    .map((brush) => brush.sampleId)
}

/**
 * The variants that strokes name and that have no audio in the engine
 * (`BrushState.missing`). The strokes of one play the sound as it is listed;
 * one that is on its way (`BounceOptions.loading`) cannot be rendered yet.
 */
export function undecodedVariants(mix: MixState): number[] {
  return mix.brushes.flatMap((brush) => (brush.clips.length > 0 ? (brush.missing ?? []) : []))
}

// A render starts at time zero, so a ramp from unity would be heard on the
// first stroke (and a muted sound would leak its first milliseconds). A time
// constant of zero makes every setting hold from the first frame.
const AT_ONCE = { at: 0, timeConstant: 0 } as const

function applyStrip(strip: ChannelStrip, state: StripState): void {
  if (state.inputGain !== 1) strip.setInputGain(state.inputGain, AT_ONCE)
  if (state.level !== 1) strip.setLevel(state.level, AT_ONCE)
  if (state.pan !== 0) strip.setPan(state.pan, AT_ONCE)
  if (state.mute) strip.setMute(true, AT_ONCE)
  if (state.solo) strip.setSolo(true, AT_ONCE)
}

async function createEffects(
  registry: DeviceRegistry,
  context: BaseAudioContext,
  effects: readonly DeviceState[],
): Promise<Device[]> {
  const created: Device[] = []
  try {
    for (const effect of effects) {
      if (!registry.has(effect.id)) {
        throw new Error(`The effect "${effect.id}" cannot be rendered to a file.`)
      }
      const device = await registry.create(effect.id, context, {
        params: effect.params,
        ...(effect.state === undefined ? {} : { state: effect.state }),
        // Made moving: a message sent after it is made may reach its worklet when the render is over.
        ...(effect.modulations === undefined ? {} : { modulations: effect.modulations }),
      })
      created.push(device)
      if (isMissingNativeDevice(device)) {
        // The plug-in played a moment ago and did not load for the file: a
        // stand-in would leave it out of the export without a word.
        throw new Error(`The export stopped: ${device.notice}`)
      }
    }
  } catch (error) {
    // The caller never gets these, whatever stopped the chain: also an
    // effect that could not be made at all (its module did not load).
    for (const device of created) device.dispose()
    throw error
  }
  return created
}

/** The trim a track's fade in is played on, after the one its own level lane moves. */
export function fadeInTrimId(track: string): string {
  return `${track}-fade-in`
}

/**
 * A track's fade in: a trim of its own ahead of the track's effects, silent
 * from the first frame, and the lane that brings it up.
 */
function fadeInOps(track: string, window: FadeWindow): Operation[] {
  const device = fadeInTrimId(track)
  return [
    {
      type: 'device.add',
      owner: track,
      device: {
        id: device,
        deviceId: BRUSH_TRIM_DEVICE,
        params: { [BRUSH_TRIM_PARAM]: FADE_IN_SILENT_DB },
        bypass: false,
      },
    },
    {
      type: 'lane.add',
      lane: {
        id: `${device}-level`,
        target: { kind: 'device', device, param: BRUSH_TRIM_PARAM },
        defaultValue: 0,
        breakpoints: fadeInLane(window),
      },
    },
  ]
}

/**
 * Puts the captured strokes and level lanes into the offline engine's own
 * document, which gives each sound its track, and waits for the graph. With
 * `instrumentFadeIn`, the instrument's track gets that fade.
 */
async function arrange(
  offline: LiveEngine,
  brushes: readonly BrushState[],
  channels: readonly ChannelState[],
  instrumentFadeIn?: FadeWindow,
): Promise<void> {
  const ops: Operation[] = []
  if (instrumentFadeIn) ops.push(...fadeInOps(SYNTH_TRACK, instrumentFadeIn))
  // A sound that comes in by layer is here more than once, with the same variants each time.
  const variants = new Set<number>()
  for (const brush of brushes) {
    // Each sound's ops are worked out against a document the ones before it
    // have not reached yet; they only ever name their own sound, so that holds.
    ops.push(
      ...soundOps(offline.document.score, {
        sampleId: brush.sampleId,
        name: brushTrackName(brush.sampleId),
      }),
    )
    // The variants its strokes name: a source each, before the clips that play them.
    for (const variant of brush.variants ?? []) {
      if (variants.has(variant.sampleId)) continue
      variants.add(variant.sampleId)
      ops.push({ type: 'source.add', source: { id: sampleSourceId(variant.sampleId) } })
    }
    for (const clip of brush.clips) {
      ops.push({ type: 'clip.add', track: brushTrackName(brush.sampleId), clip })
    }
    if (brush.automation.length > 0) {
      ops.push({
        type: 'lane.setBreakpoints',
        id: brushLaneId(brush.sampleId),
        breakpoints: brush.automation,
      })
    }
    if (brush.fadeIn) ops.push(...fadeInOps(brushTrackName(brush.sampleId), brush.fadeIn))
  }
  // The merged channels: a bus each, and every track of its sounds feeding it. A sound that
  // comes in by layer has more tracks than one, and they all go where the sound went.
  const routed = new Set<number>()
  for (const channel of channels) {
    const bus = channelGroupName(channel.sampleId)
    const members = brushes.filter((brush) => brush.channel === channel.sampleId && !routed.has(brush.sampleId))
    if (members.length === 0) continue
    ops.push({
      type: 'group.add',
      group: { id: bus, name: bus, destination: groupDestination(CLIPS_GROUP), strip: defaultStrip() },
    })
    for (const brush of members) {
      routed.add(brush.sampleId)
      ops.push({ type: 'strip.route', id: brushTrackName(brush.sampleId), destination: groupDestination(bus) })
    }
  }
  if (ops.length === 0) return
  offline.document.apply({ type: 'batch', ops, label: 'Bounce' }, { history: false })
  await offline.whenRendered()
}

function brushOf(offline: LiveEngine, sampleId: number): BrushTrack {
  const brush = offline.brushTrack(sampleId)
  if (!brush) throw new Error(`The sound ${sampleId} could not be rendered to a file.`)
  return brush
}

/**
 * Whether the captured instrument can be made again for the file. One the
 * registry does not have, a hosted plug-in that is not available, or one of
 * a later build that this one only keeps (`unknown-devices.ts`), stops the
 * export before anything is built: the file would be without its notes, and
 * nothing would say so.
 */
function checkInstrument(registry: DeviceRegistry, state: InstrumentState): void {
  const descriptor = registry.get(state.id)
  if (descriptor && !descriptor.unavailable) return
  throw new Error(
    isNativeDeviceId(state.id)
      ? `The export stopped: the plug-in instrument ${descriptor?.name ?? nativePluginName(state.id)} is not available.`
      : isUnknownDevice(descriptor)
        ? `The export stopped: this build does not have the instrument ${nameFromId(state.id)}, so the notes it plays would be missing from the file.`
        : `The instrument "${state.id}" cannot be rendered to a file.`,
  )
}

/**
 * Gives the captured instrument, which the offline arrangement already
 * names, its effects and the sound it plays. A hosted plug-in that played a
 * moment ago can fail to load a second time (the host has gone): the export
 * stops and says so, as it does for an effect, rather than rendering a
 * silent stand-in.
 */
async function applyInstrument(
  offline: LiveEngine,
  state: InstrumentState,
  made: Device[],
): Promise<void> {
  const { engine, context } = offline
  const device = offline.synth.device
  if (isMissingNativeDevice(device)) throw new Error(`The export stopped: ${device.notice}`)
  const effects = await createEffects(engine.devices, context, state.effects)
  made.push(...effects)
  for (const effect of effects) offline.synth.strip.addInsert(effect)
  if (state.sample) {
    await engine.samples.load(String(state.sample.id), state.sample.buffer)
    offline.setInstrumentSample(state.sample.id)
  }
  if (state.zones) offline.setZoneInstrument(state.zones)
}

/**
 * Makes `offline`, a freshly built engine, the mix that was captured; the
 * Master fader goes in when it is built, from its document. The instrument is set up only when
 * `withInstrument` says something will play it.
 *
 * The effects are put on the strips by hand, and a strip does not dispose its
 * inserts: each one made is added to `made`, for the caller to dispose when
 * the render is done, also when this throws half-way.
 */
export async function applyMix(
  offline: LiveEngine,
  mix: MixState,
  withInstrument = false,
  made: Device[] = [],
): Promise<void> {
  const { engine, context } = offline
  const make = async (effects: readonly DeviceState[]): Promise<Device[]> => {
    const devices = await createEffects(engine.devices, context, effects)
    made.push(...devices)
    return devices
  }
  // The document first: nothing changes it after this, so what is added to
  // the strips by hand below is not something a later render would take off.
  const channels = mix.channels ?? []
  await arrange(offline, mix.brushes, channels, withInstrument ? mix.instrument.fadeIn : undefined)
  const masterEffects = await make(mix.masterEffects)
  for (const device of masterEffects) engine.master.addInsert(device)
  // The vibe's medium and the Tone filter go where they stood among them: behind the plate.
  offline.standStagesBehind(masterEffects[(mix.masterStagesAt ?? 0) - 1] ?? null)
  for (const device of await make(mix.clips.effects)) offline.clips.strip.addInsert(device)
  for (const brush of mix.brushes) {
    const { track } = brushOf(offline, brush.sampleId)
    for (const device of await make(brush.effects)) track.strip.addInsert(device)
    if (brush.buffer) await engine.samples.load(String(brush.sampleId), brush.buffer)
    for (const variant of brush.variants ?? []) {
      if (engine.samples.get(String(variant.sampleId))) continue
      await engine.samples.load(String(variant.sampleId), variant.buffer)
    }
  }
  // A bus no sound of the render feeds was not made, and has nothing to play.
  const buses = channels.flatMap((channel) => {
    const bus = offline.channelBus(channel.sampleId)
    return bus ? [{ channel, bus }] : []
  })
  for (const { channel, bus } of buses) {
    for (const device of await make(channel.effects)) bus.strip.addInsert(device)
  }
  if (withInstrument) await applyInstrument(offline, mix.instrument, made)
  // Mixer settings last: a strip that joins after a solo is gated with the
  // usual ramp, and every track exists by now.
  if (withInstrument) applyStrip(offline.synth.strip, mix.instrument.strip)
  applyStrip(offline.clips.strip, mix.clips.strip)
  for (const brush of mix.brushes) {
    applyStrip(brushOf(offline, brush.sampleId).track.strip, brush.strip)
  }
  for (const { channel, bus } of buses) applyStrip(bus.strip, channel.strip)
}

/** The highest sample of any channel, as a linear level. */
function peakOf(channels: readonly Float32Array[]): number {
  let peak = 0
  for (const channel of channels) {
    for (let i = 0; i < channel.length; i += 1) {
      const level = Math.abs(channel[i])
      if (level > peak) peak = level
    }
  }
  return peak
}

/** The last frame any channel is above `floor`, or -1 when none is. */
function lastAudibleFrame(channels: readonly Float32Array[], floor: number): number {
  let last = -1
  for (const channel of channels) {
    for (let i = channel.length - 1; i > last; i -= 1) {
      if (Math.abs(channel[i]) > floor) {
        last = i
        break
      }
    }
  }
  return last
}

export interface TrimOptions {
  floor?: number
  marginSec?: number
  fadeSec?: number
  /**
   * The audio is the caller's to give up: what comes back is a view of it,
   * and a cut tail is faded where it lies. A render of many passes is
   * hundreds of megabytes, which this saves holding twice.
   */
  inPlace?: boolean
}

/**
 * Ends a render where its sound does: after the last frame above the floor,
 * plus a short margin. Silence before the first stroke stays, since that is
 * where the stroke sits on the timeline. A render still above the floor on its
 * last frame was cut by the tail cap, and is faded out so the file does not
 * stop dead. A render with nothing above the floor comes back empty. The
 * audio handed in is left as it was unless `inPlace` says it may be used.
 */
export function trimToSound(audio: PlanarAudio, options: TrimOptions = {}): PlanarAudio {
  const { sampleRate } = audio
  const frames = audio.channels[0]?.length ?? 0
  const last = lastAudibleFrame(audio.channels, options.floor ?? BOUNCE_SILENCE_FLOOR)
  if (last < 0) return { channels: audio.channels.map(() => new Float32Array(0)), sampleRate }
  const margin = Math.round((options.marginSec ?? BOUNCE_TAIL_MARGIN_SEC) * sampleRate)
  const end = Math.min(frames, last + 1 + margin)
  const channels = audio.channels.map((channel) =>
    options.inPlace ? channel.subarray(0, end) : channel.slice(0, end),
  )
  if (last === frames - 1) {
    const fade = Math.min(end, Math.round((options.fadeSec ?? BOUNCE_CUT_FADE_SEC) * sampleRate))
    for (const channel of channels) {
      for (let i = 0; i < fade; i += 1) {
        // Equal-power, from full at the fade's start to nothing at the last frame.
        channel[end - fade + i] *= Math.cos(((i + 1) / fade) * (Math.PI / 2))
      }
    }
  }
  return { channels, sampleRate }
}

/**
 * Runs `send` when the render reaches `timeSec`, a time after its start, and
 * waits for it before the render goes on. The browser's way is to hold an
 * offline context there; a test hands in its own.
 */
export type RenderHold = (
  context: BaseAudioContext,
  timeSec: number,
  send: () => Promise<void>,
) => void

/**
 * Holds the render at `timeSec`, sends, and lets it carry on once what was
 * sent has arrived: a render let go any sooner leaves all but the first
 * message waiting for the next hold. The hold is the library's, which shares
 * a block's stop with whoever else wants one there: a hosted plug-in paces
 * the render with stops of its own, and a context takes one per block.
 */
export function holdRender(onError: (error: unknown) => void): RenderHold {
  return (context, timeSec, send) => {
    if (!canHoldRender(context)) {
      throw new Error(
        'This browser cannot put held notes or chords in a file. Let go of them and export again.',
      )
    }
    // Whatever happens in `send`, the library resumes the render.
    holdRenderAt(context, timeSec, send).catch(onError)
  }
}

/**
 * Hands every note to the instrument at its time. Notes at the very start go
 * now, and have arrived when this resolves; the rest are grouped by the
 * render block they land on, since a context can be held once per block, and
 * each group goes out in order.
 *
 * A note whose block starts at or after the render's last frame is left out,
 * as one at or after its end is: it would land past the file. The chords'
 * last note-off is one, where the beat does not divide the render's length to
 * the bit and it is worked out a hair under the end. A browser refuses to be
 * held there, and the export would fail on it.
 */
export async function scheduleNotes(
  offline: LiveEngine,
  events: readonly NoteEvent[],
  durationSec: number,
  hold: RenderHold,
): Promise<void> {
  const { sampleRate } = offline.context
  // As the library sizes the render's context.
  const frames = Math.ceil(durationSec * sampleRate)
  const groups = new Map<number, NoteEvent[]>()
  for (const event of events) {
    if (event.timeSec >= durationSec) continue
    const block = Math.ceil((event.timeSec * sampleRate) / RENDER_QUANTUM_FRAMES - 1e-6)
    if (block * RENDER_QUANTUM_FRAMES >= frames) continue
    const group = groups.get(block)
    if (group) group.push(event)
    else groups.set(block, [event])
  }
  const send = (group: readonly NoteEvent[]) => (): Promise<void> => {
    for (const event of group) {
      // Past the note maker: what it writes was written when the notes were planned.
      if (event.on) {
        offline.instrumentNoteOn(event.noteId, event.frequency, event.gain, event.part)
        for (const axis of FINGER_AXES) if (event.hand?.[axis] !== undefined) offline.instrumentNoteFinger(event.noteId, axis, event.hand[axis])
      } else offline.instrumentNoteOff(event.noteId, event.part)
    }
    return offline.notesDelivered()
  }
  let atStart: Promise<void> | null = null
  for (const [block, group] of groups) {
    if (block <= 0) atStart = send(group)()
    // Half a block before its edge, so rounding to the edge cannot put two groups on one.
    else hold(offline.context, ((block - 0.5) * RENDER_QUANTUM_FRAMES) / sampleRate, send(group))
  }
  await atStart
}

/** How far a render is, in seconds of what it renders. A loop's lead-in counts: it is rendered too. */
export interface RenderProgress {
  renderedSec: number
  totalSec: number
}

/** How often a render says how far it is. */
export const BOUNCE_PROGRESS_MS = 100

export interface BounceOptions {
  /**
   * How many passes of the loop the file holds, from the piece's first:
   * 1 to `MAX_EXPORT_PASSES`. Default 1.
   */
  passes?: number
  /** A file to play once, with its tail (the default), one to play round and round, or one that fades out. */
  shape?: BounceShape
  /**
   * How long a fade-out's fade is, in seconds: the piece plays on that long
   * after the last pass. Default `BOUNCE_FADE_SEC`; other shapes have none.
   */
  fadeSec?: number
  /**
   * How the file comes in: as the piece is (the default), the whole of it on
   * one fade, or layer by layer (`fade-in.ts`). A loop has none.
   */
  fadeIn?: FadeIn
  /**
   * How long coming in takes, in seconds: one fade's length, or until the
   * last layer is all there. Default `FADE_IN_SEC`, and never longer than
   * the passes.
   */
  fadeInSec?: number
  /** Where each stroke sits on the field, which says what layer it is in. Without it everything painted is one layer. */
  heights?: StrokeHeights
  /** How long a one shot's tail may ring after the end of the last pass. Default `BOUNCE_TAIL_MAX_SEC`. */
  tailSec?: number
  bitDepth?: WavBitDepth
  /** What plays the instrument by itself: the latched notes and the chords. Default: nothing. */
  notes?: BounceNotes
  /**
   * True for a sound that is known to have no audio here: a take this browser
   * no longer keeps, a file that cannot be read. Its strokes are silent in
   * the file, as they are when the piece plays. Any other sound without
   * audio is taken to be loading, and stops the render. Default: none is.
   */
  gone?: (sampleId: number) => boolean
  /**
   * True for a variant that is on its way into the engine: rendered now, its
   * strokes would be in the file as the sound is listed, so it stops the
   * render as a sound that is loading does. A variant without audio that is
   * not on its way (its render failed) plays the sound as listed. Default:
   * none is.
   */
  loading?: (sampleId: number) => boolean
  /** Device-loading overrides and the context factory, which tests replace. */
  devices?: LiveEngineDeviceOptions
  createContext?: OfflineContextFactory
  /**
   * One sound's channel and nothing else: the sounds that play through it,
   * as they reach the master (`channelMix`). The keys are not played. Default:
   * the whole mix.
   */
  channelOf?: number
  /** How the Master's limiter is run over the finished render when its Auto gain is on. Default: live-mix's `limitRendered`. */
  limit?: RenderLimit
  /**
   * The highest ceiling that limiter works to, dB: a render that will be an
   * MP3 passes the one a lossy file keeps under, since encoding lifts peaks.
   * A ceiling already lower stays. Only the limiter run over the finished
   * render takes it; one left in the mix (Auto gain off) keeps its own.
   */
  ceilingDb?: number
  /** How a note is sent at its time in the render. Default: `holdRender`. */
  hold?: RenderHold
  /** Told how far the render is, every `BOUNCE_PROGRESS_MS` while it runs and once when it is done. */
  onProgress?: (progress: RenderProgress) => void
}

/** A finished render, before it is written to a file of any kind. */
export interface Rendered {
  audio: PlanarAudio
  /**
   * Length of the file: a one shot's to where the sound ends, tail included;
   * a loop's is its passes; a fade-out's is its passes and its fade.
   */
  durationSec: number
  /** Where the last stroke ends on the render's timeline, muted ones included. */
  arrangementSec: number
  /**
   * How much of the piece was played: to the end of the last stroke that
   * sounds, or to the end of the last pass when the instrument plays and
   * that is longer. A loop's is its passes, to the loop's edge; a fade-out's
   * is its passes and what plays on under the fade.
   */
  passSec: number
  /** How many passes of the loop are in the file; a fade-out's fade comes after them. */
  passes: number
  shape: BounceShape
  /** How long the file's fade is, in seconds; 0 for a shape without one. */
  fadeSec: number
  /** How the file comes in; `off` for a loop, whatever was asked. */
  fadeIn: FadeIn
  /** How long coming in takes, in seconds; 0 when the file comes in as the piece is. */
  fadeInSec: number
  /** How many layers came in one after another; 0 unless it came in by layer. */
  fadeInLayers: number
  /** Highest sample in the file, linear; above 1 the file clips. */
  peak: number
  /**
   * How far the Master limiter's Auto gain turned the whole file up, in dB:
   * one gain from the first sample to the last. Null when the file was not
   * levelled that way (`wholeFileLimiter`).
   */
  autoGainDb: number | null
  /** The sounds whose strokes are silent in the file because they have no audio here (`BounceOptions.gone`). */
  silent: number[]
}

export interface Bounce extends Rendered {
  /** The WAV file. */
  wav: ArrayBuffer
}

/**
 * The document a render starts from. The engine takes its loop from the
 * score, so the one pass is declared there: no wrap, and no end for a stroke
 * that overhangs the loop to be cut at. Its master has no effects (the
 * captured ones are put on by hand, the plate among them), and the Master
 * fader and the vibe are declared there too, since the engine takes both
 * from its document. With `instrument`, the keys
 * play the captured one from the first frame: it is made on its settings and
 * its state instead of gliding there from its defaults.
 */
export function onePassScore(mix: MixState, instrument?: InstrumentState): Score {
  const score = createArrangementScore()
  score.transport.loop = { enabled: false, lengthSec: null }
  // The master's effects are the captured ones, the plate and the limiter
  // among them when they are on: the ones a new piece starts with would be seconds.
  score.master.inserts = []
  // Where the engine's own master is made, so the document asks for no move.
  score.master.level = mix.masterLevel
  // The engine takes the vibe from the document as it is built: the room
  // and the medium are there before the first stroke.
  score.meta = {
    ...score.meta,
    [VIBE_META]: { id: mix.vibe.id, amount: mix.vibe.amount },
  }
  const device = instrumentOf(score)
  if (instrument && device) {
    device.deviceId = instrument.id
    device.params = { ...instrument.params }
    if (instrument.state !== undefined) device.state = instrument.state
  }
  // For the instruments of the maker's voices, which the engine makes from the document.
  if (instrument?.maker) score.meta = { ...score.meta, [MAKER_META]: makerEntry(instrument.maker.maker) }
  return score
}

/**
 * The mix cut down to one sound's channel as it reaches the master: the
 * sounds that play through that channel (every sound merged into it, when it
 * is a merged channel), its bus and the bus all painted sound runs through,
 * with their strips and effects as they are. What the master does is left
 * out: no effects on it, its fader at 1 and the vibe at none. The sound's own
 * mute stays; a solo elsewhere does not reach it, since that channel is not
 * in the mix. Throws for a sound that has no strokes in the piece.
 */
export function channelMix(mix: MixState, sampleId: number): MixState {
  const brush = mix.brushes.find((candidate) => candidate.sampleId === sampleId)
  if (!brush) throw new Error(`Sound ${sampleId} has no strokes in the piece, so it has no channel to render.`)
  const channelKey = (candidate: BrushState) => candidate.channel ?? candidate.sampleId
  const channel = channelKey(brush)
  return {
    ...mix,
    masterLevel: 1,
    masterEffects: [],
    masterStagesAt: 0,
    vibe: { ...mix.vibe, amount: 0 },
    brushes: mix.brushes.filter((candidate) => channelKey(candidate) === channel),
    channels: (mix.channels ?? []).filter((bus) => bus.sampleId === channel),
  }
}

/** The offline context a render runs on in a browser; a test hands in its own. */
export const browserContext: OfflineContextFactory = ({ numberOfChannels, length, sampleRate }) =>
  new OfflineAudioContext(numberOfChannels, length, sampleRate)

/** Runs the limiter at `params` over finished audio where it lies, and says how far its auto gain turned it up. */
export type RenderLimit = (
  audio: PlanarAudio,
  params: Readonly<Record<string, number>>,
) => Promise<{ autoGainDb: number }>

/**
 * The Master's limiter, when a render runs it over the finished file and not
 * in the mix: it is the last thing on the master and its Auto gain is on.
 *
 * Live, the auto gain finds its level as the piece plays and keeps it. A
 * render starts from nothing: left in the mix, the limiter would turn the
 * opening all the way up and come down over the first swell, and the file
 * would not be the piece. So the mix is rendered without it, the limiter
 * hears the whole of that, and the file gets the one gain it came down to,
 * the level the piece has live once the limiter has heard it through.
 *
 * With anything after it on the master the limiter stays where it is: what
 * follows has to hear what the limiter puts out.
 */
/** A limiter's values with its ceiling no higher than `ceilingDb`; as they are when none is given. */
function heldTo(
  params: Readonly<Record<string, number>>,
  ceilingDb: number | undefined,
): Readonly<Record<string, number>> {
  if (ceilingDb === undefined) return params
  return { ...params, ceiling: Math.min(params.ceiling ?? ceilingDb, ceilingDb) }
}

export function wholeFileLimiter(effects: readonly DeviceState[]): DeviceState | null {
  const last = effects[effects.length - 1]
  if (!last || last.id !== MASTER_LIMITER) return null
  return (last.params[LIMITER_AUTO_GAIN] ?? 0) > 0 ? last : null
}

/**
 * Render what the engine is playing: the timeline from the piece's first
 * pass, through the same mixer and effects. `passes` is how many times round
 * the loop it goes. A one shot rings out after the last pass and ends where
 * its sound does; a loop is led in with the end of itself, which is not kept,
 * and ends on the loop's edge; a fade-out plays on past the last pass for
 * `fadeSec` while it is turned down, and ends there. With `notes`, the
 * instrument plays them over those passes (and under a fade) and lets go at
 * the end. With `fadeIn`, a one shot or a fade-out comes in over `fadeInSec`:
 * the whole file turned up, or the piece layer by layer.
 */
export async function renderBounce(
  live: LiveEngine,
  options: BounceOptions = {},
): Promise<Rendered> {
  const whole = captureMix(live, await capturePluginStates(live))
  const heard = options.channelOf === undefined ? whole : channelMix(whole, options.channelOf)
  // With its Auto gain on, the Master's limiter is run over the finished render instead (below).
  const limiter = wholeFileLimiter(heard.masterEffects)
  const captured: MixState = limiter
    ? { ...heard, masterEffects: heard.masterEffects.slice(0, -1) }
    : heard
  const passes = clampExportPasses(options.passes ?? 1)
  const shape = options.shape ?? 'one-shot'
  const loop = shape === 'loop'
  const fade = shape === 'fade-out'
  const fadeSec = fade ? clampFadeSec(options.fadeSec ?? BOUNCE_FADE_SEC) : 0
  // Where a fade-out ends: its passes, and the fade after them.
  const fadeEndSec = passes * LOOP_LENGTH_SEC + fadeSec
  const leadPasses = loop
    ? loopLeadPasses(captured.brushes, passes, captured.seed, LOOP_LENGTH_SEC)
    : 0
  // Under a fade the piece goes on into the passes that come next, as far as the fade reaches.
  const unrolled = unrollPasses(
    captured.brushes,
    passes + fadePasses(fadeSec),
    captured.seed,
    LOOP_LENGTH_SEC,
    loop ? 'loop' : 'one-shot',
    leadPasses,
  )
  const laid = fade ? startingBefore(unrolled, fadeEndSec) : unrolled
  // One channel is painted sound alone: the keys go to the master by their own strip.
  const notes = options.channelOf === undefined ? (options.notes ?? NO_NOTES) : NO_NOTES
  const playing = hasNotes(notes)
  // A loop starts where its end leaves off: there is nothing to come in from.
  const fadeIn = loop ? 'off' : (options.fadeIn ?? 'off')
  // The piece is in by the end of its passes at the latest: what comes after them is its ending.
  const fadeInSec =
    fadeIn === 'off'
      ? 0
      : Math.min(clampFadeInSec(options.fadeInSec ?? FADE_IN_SEC), passes * LOOP_LENGTH_SEC)
  const layered =
    fadeIn === 'layers'
      ? inLayers(
          laid,
          options.heights ?? new Map(),
          fadeInSec,
          captured.instrument.sample ? [captured.instrument.sample.id] : [],
        )
      : null
  const mix: MixState = {
    ...captured,
    brushes: layered?.brushes ?? laid,
    // What is not painted comes in with the first layer.
    instrument: layered ? { ...captured.instrument, fadeIn: layered.first } : captured.instrument,
  }
  const arrangementSec = arrangementEndSec(mix)
  if (arrangementSec <= 0 && !playing) {
    throw new Error(
      arrangementEndSec(captured) > 0
        ? 'Nothing to export: no stroke sounds on these passes. Export more passes, or try another seed.'
        : 'Nothing to export: paint a stroke first.',
    )
  }
  // A sound that is gone will never load: its strokes are left silent, as
  // they are live. Any other without audio is on its way. Read before the
  // layers are cut: a band's own track goes by a number that is no sound's.
  const silent = undecodedSamples({ ...mix, brushes: laid })
  // A variant on its way is waited for as its sound is: the file would have the sound as listed under its strokes.
  const awaited = undecodedVariants({ ...mix, brushes: laid })
  if (
    silent.some((sampleId) => !options.gone?.(sampleId)) ||
    awaited.some((variant) => options.loading?.(variant) === true)
  ) {
    throw new Error('A sound is still loading. Try again in a moment.')
  }
  // A loop is its passes and no more, behind its lead-in, and a fade-out is
  // its passes and its fade. In a one shot, held notes and chords have no end
  // of their own: they get the loop for each pass, or as far as the strokes
  // reach past the last.
  const leadSec = leadPasses * LOOP_LENGTH_SEC
  const passSec = loop
    ? passes * LOOP_LENGTH_SEC
    : fade
      ? fadeEndSec
      : playing
        ? Math.max(arrangementSec, passes * LOOP_LENGTH_SEC)
        : arrangementSec
  const durationSec = loop
    ? leadSec + passSec
    : fade
      ? passSec
      : passSec + (options.tailSec ?? BOUNCE_TAIL_MAX_SEC)
  const events = playing ? planNotes(notes, passSec, mix.instrument.keyGain, leadSec, mix.instrument.maker ?? null) : []
  const devices = options.devices ?? {}

  // The render's context, to read how far it is while it runs.
  let context: BaseAudioContext | null = null
  const createContext: OfflineContextFactory = (size) => {
    const made = (options.createContext ?? browserContext)(size)
    context = made
    return made
  }
  const report = options.onProgress
  const tell = (renderedSec: number): void =>
    report?.({ renderedSec: Math.min(durationSec, Math.max(0, renderedSec)), totalSec: durationSec })
  const ticking = report
    ? setInterval(() => tell(context?.currentTime ?? 0), BOUNCE_PROGRESS_MS)
    : null

  const built: { offline?: LiveEngine } = {}
  // The effects the render makes by hand, which no strip disposes.
  const made: Device[] = []
  let failure: unknown = null
  const hold = options.hold ?? holdRender((error) => (failure ??= error))
  try {
    tell(0)
    const rendered = await renderOffline({
      durationSec,
      sampleRate: mix.sampleRate,
      // The live scheduler's step, so the two engines hand over the same windows.
      tickSec: SCHEDULE_TICK_MS / 1000,
      createContext,
      engine: {
        ...LIVE_ENGINE_OPTIONS,
        master: { ...LIVE_ENGINE_OPTIONS.master, gain: mix.masterLevel },
        // The buffers arrive decoded; nothing draws or classifies them here.
        samples: { peaks: false, analysis: false },
        // One pass, as `onePassScore` declares it.
        loop: { enabled: false, lengthSec: Infinity },
        devices: live.engine.devices,
      },
      build: async (engine: Engine): Promise<void> => {
        if (playing) checkInstrument(engine.devices, mix.instrument)
        const offline = await LiveEngine.build(
          engine,
          devices,
          new ScoreDocument(onePassScore(mix, playing ? mix.instrument : undefined)),
        )
        built.offline = offline
        await applyMix(offline, mix, playing, made)
        await scheduleNotes(offline, events, durationSec, hold)
      },
    })
    if (failure) throw failure
    // The whole render, its lead-in and its tail too: the limiter hears what the mix would have fed it.
    const autoGainDb = limiter
      ? (await (options.limit ?? limitRendered)(rendered.audio, heldTo(limiter.params, options.ceilingDb)))
          .autoGainDb
      : null
    // The render's own copy, read by nothing else: cut where it lies.
    const audio = loop
      ? keepLoop(rendered.audio, leadSec, passSec)
      : fade
        ? fadeOut(rendered.audio, passSec, fadeSec)
        : trimToSound(rendered.audio, { inPlace: true })
    if (fadeIn === 'whole') fadeInto(audio, fadeInSec)
    const peak = peakOf(audio.channels)
    if (audio.channels[0].length === 0 || ((loop || fade) && peak <= BOUNCE_SILENCE_FLOOR)) {
      throw new Error('Nothing to export: every sound is silent or muted.')
    }
    tell(durationSec)
    return {
      audio,
      durationSec: (audio.channels[0]?.length ?? 0) / audio.sampleRate,
      arrangementSec,
      passSec,
      passes,
      shape,
      fadeSec,
      fadeIn,
      fadeInSec,
      fadeInLayers: layered?.layers.length ?? 0,
      peak,
      autoGainDb,
      silent,
    }
  } finally {
    if (ticking !== null) clearInterval(ticking)
    // Also on a failed build, so nothing it made is left behind. A render's
    // context never runs again, so a device that is not disposed keeps its
    // memory for as long as the page lives, and a browser has room for about
    // 120 of them: past that an effect cannot start and the file is silent.
    built.offline?.dispose()
    for (const device of made) device.dispose()
  }
}

/**
 * How long a loop's end takes to cross onto the end of its lead-in. The two
 * are the same strokes heard at another turn of whatever runs on by itself
 * (the reverb's modulation, a chorus), so for the ear they are one sound, and
 * for the samples they are not.
 */
export const LOOP_JOIN_SEC = 0.02

/**
 * A loop's part of its render: the passes after the lead-in, to the frame.
 * Nothing is trimmed, since the last frame is followed by the first when the
 * file is played round. For that to be the piece coming round and not a step,
 * the file's last `LOOP_JOIN_SEC` cross onto the last of the lead-in, which is
 * what the render has in front of the file's first frame: the last frame of
 * the file is the one its first follows there. Everything before the join is
 * the render as it is.
 */
export function keepLoop(audio: PlanarAudio, leadSec: number, lengthSec: number): PlanarAudio {
  const { sampleRate } = audio
  const from = Math.round(leadSec * sampleRate)
  const to = from + Math.round(lengthSec * sampleRate)
  const join = Math.min(from, to - from, Math.round(LOOP_JOIN_SEC * sampleRate))
  const channels = audio.channels.map((channel) => {
    for (let i = 0; i < join; i += 1) {
      const end = fadeGain((i + 1) / join)
      channel[to - join + i] = channel[to - join + i] * end + channel[from - join + i] * (1 - end)
    }
    return channel.subarray(from, to)
  })
  return { channels, sampleRate }
}

/**
 * How loud a fade is `position` of the way through it, 0 to 1: a raised
 * cosine. It leaves full level slowly and arrives at nothing slowly, which is
 * heard as one even turn of the fader; a straight line is heard as nothing
 * much and then a drop.
 */
export function fadeGain(position: number): number {
  if (position <= 0) return 1
  if (position >= 1) return 0
  return 0.5 * (1 + Math.cos(Math.PI * position))
}

/**
 * A fade-out's part of its render: the first `lengthSec`, with the last
 * `fadeSec` of that turned down to nothing where they lie. The last frame is
 * silence, so the file has an end and no tail is kept after it.
 */
export function fadeOut(audio: PlanarAudio, lengthSec: number, fadeSec: number): PlanarAudio {
  const { sampleRate } = audio
  const frames = audio.channels[0]?.length ?? 0
  const end = Math.min(frames, Math.round(lengthSec * sampleRate))
  const fade = Math.min(end, Math.round(fadeSec * sampleRate))
  const channels = audio.channels.map((channel) => channel.subarray(0, end))
  for (let i = 0; i < fade; i += 1) {
    const gain = fadeGain((i + 1) / fade)
    for (const channel of channels) channel[end - fade + i] *= gain
  }
  return { channels, sampleRate }
}

/** `renderBounce`, written as a WAV file. */
export async function bounce(live: LiveEngine, options: BounceOptions = {}): Promise<Bounce> {
  const rendered = await renderBounce(live, options)
  return {
    ...rendered,
    wav: encodeWav(rendered.audio, { bitDepth: options.bitDepth ?? BOUNCE_BIT_DEPTH }),
  }
}
