// Bounce: the arrangement rendered to a WAV file, faster than real time.
//
// The library renders an engine on an offline context from a virtual clock,
// so a bounce is a function of the arrangement alone. This module reads what
// the running engine is playing (strokes as clips, level lanes, the mixer, the
// effect chains, the plate) and builds the same graph a second time with
// `LiveEngine.build`, the code that built the first: the strokes and lanes go
// into the second engine's own score document, as they do in the first. One
// pass of the timeline is rendered without the loop, the reverb rings out
// after the last stroke instead of being cut, and the file ends where the
// sound does.
//
// Not in a bounce: what is played by hand (the keys, MIDI, the live input).
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import {
  ScoreDocument,
  encodeWav,
  isAlignmentDelay,
  renderOffline,
  type Breakpoint,
  type ChannelStrip,
  type Clip,
  type Device,
  type DeviceRegistry,
  type Engine,
  type OfflineContextFactory,
  type Operation,
  type PlanarAudio,
  type Score,
  type WavBitDepth,
} from '@kieranklaassen/live-mix'

import {
  brushLaneId,
  brushTrackName,
  createArrangementScore,
  soundOps,
} from './arrangement-score'
import {
  BRUSH_PINNED_INSERTS,
  LIVE_ENGINE_OPTIONS,
  LiveEngine,
  MASTER_PINNED_INSERTS,
  SCHEDULE_TICK_MS,
  type BrushTrack,
  type LiveEngineDeviceOptions,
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

/** A device as a bounce rebuilds it: its registry id and every parameter. */
export interface DeviceState {
  id: string
  params: Record<string, number>
}

export interface StripState {
  inputGain: number
  level: number
  pan: number
  mute: boolean
  solo: boolean
}

/** One sound's part of the mix: its strokes, its level lane, its mixer row and its effects. */
export interface BrushState {
  sampleId: number
  buffer: AudioBuffer | null
  clips: Clip[]
  automation: Breakpoint[]
  strip: StripState
  effects: DeviceState[]
}

/** Everything a bounce needs from the running engine, copied so later edits do not reach it. */
export interface MixState {
  sampleRate: number
  masterLevel: number
  plate: DeviceState
  /** A bypassed plate is left in, bypassed: it is the master's pinned insert. */
  plateBypass: boolean
  masterEffects: DeviceState[]
  /** The bus all painted sound runs through. */
  clips: { strip: StripState; effects: DeviceState[] }
  brushes: BrushState[]
}

function deviceState(device: Device): DeviceState {
  const params: Record<string, number> = {}
  for (const name of Object.keys(device.params)) params[name] = device.getParam(name)
  return { id: device.id, params }
}

/**
 * The effects of a chain after its pinned inserts. A bypassed effect passes
 * its input through, so it is left out; so is the delay the library adds to
 * line tracks up, which the render works out again for itself.
 */
function effectsOf(inserts: readonly Device[], pinned: number): DeviceState[] {
  return inserts
    .slice(pinned)
    .filter((device) => !device.bypass && !isAlignmentDelay(device))
    .map(deviceState)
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

/** Reads the mix off the running engine. Synchronous, so it is one moment of it. */
export function captureMix(live: LiveEngine): MixState {
  const master = live.engine.master
  return {
    sampleRate: live.context.sampleRate,
    masterLevel: master.targetLevel,
    plate: deviceState(live.plate),
    plateBypass: live.plate.bypass,
    masterEffects: effectsOf(master.inserts, MASTER_PINNED_INSERTS),
    clips: { strip: stripState(live.clips.strip), effects: effectsOf(live.clips.strip.inserts, 0) },
    brushes: live.brushTracks().map(({ sampleId, track, automation }) => ({
      sampleId,
      buffer: live.sample(sampleId)?.buffer ?? null,
      clips: track.clips.all().map((clip) => ({ ...clip })),
      automation: automation.breakpoints.map((point) => ({ ...point })),
      strip: stripState(track.strip),
      effects: effectsOf(track.strip.inserts, BRUSH_PINNED_INSERTS),
    })),
  }
}

/** Where the last stroke ends, in seconds; 0 for an empty field. */
export function arrangementEndSec(mix: MixState): number {
  let end = 0
  for (const brush of mix.brushes) {
    for (const clip of brush.clips) end = Math.max(end, clip.startSec + clip.durationSec)
  }
  return end
}

/** The sounds that have strokes but are not decoded yet, so cannot be rendered. */
export function undecodedSamples(mix: MixState): number[] {
  return mix.brushes
    .filter((brush) => brush.clips.length > 0 && brush.buffer === null)
    .map((brush) => brush.sampleId)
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
  for (const effect of effects) {
    if (!registry.has(effect.id)) {
      for (const device of created) device.dispose()
      throw new Error(`The effect "${effect.id}" cannot be rendered to a file.`)
    }
    created.push(await registry.create(effect.id, context, { params: effect.params }))
  }
  return created
}

/**
 * Puts the captured strokes and level lanes into the offline engine's own
 * document, which gives each sound its track, and waits for the graph.
 */
async function arrange(offline: LiveEngine, brushes: readonly BrushState[]): Promise<void> {
  const ops: Operation[] = []
  for (const brush of brushes) {
    // Each sound's ops are worked out against a document the ones before it
    // have not reached yet; they only ever name their own sound, so that holds.
    ops.push(
      ...soundOps(offline.document.score, {
        sampleId: brush.sampleId,
        name: brushTrackName(brush.sampleId),
      }),
    )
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

/** Makes `offline`, a freshly built engine, the mix that was captured; the plate's values go in when it is built. */
export async function applyMix(offline: LiveEngine, mix: MixState): Promise<void> {
  const { engine, context } = offline
  offline.plate.bypass = mix.plateBypass
  // The document first: nothing changes it after this, so what is added to
  // the strips by hand below is not something a later render would take off.
  await arrange(offline, mix.brushes)
  for (const device of await createEffects(engine.devices, context, mix.masterEffects)) {
    engine.master.addInsert(device)
  }
  for (const device of await createEffects(engine.devices, context, mix.clips.effects)) {
    offline.clips.strip.addInsert(device)
  }
  for (const brush of mix.brushes) {
    const { track } = brushOf(offline, brush.sampleId)
    for (const device of await createEffects(engine.devices, context, brush.effects)) {
      track.strip.addInsert(device)
    }
    if (brush.buffer) await engine.samples.load(String(brush.sampleId), brush.buffer)
  }
  // Mixer settings last: a strip that joins after a solo is gated with the
  // usual ramp, and every track exists by now.
  applyStrip(offline.clips.strip, mix.clips.strip)
  for (const brush of mix.brushes) {
    applyStrip(brushOf(offline, brush.sampleId).track.strip, brush.strip)
  }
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
}

/**
 * Ends a render where its sound does: after the last frame above the floor,
 * plus a short margin. Silence before the first stroke stays, since that is
 * where the stroke sits on the timeline. A render still above the floor on its
 * last frame was cut by the tail cap, and is faded out so the file does not
 * stop dead. A render with nothing above the floor comes back empty.
 */
export function trimToSound(audio: PlanarAudio, options: TrimOptions = {}): PlanarAudio {
  const { sampleRate } = audio
  const frames = audio.channels[0]?.length ?? 0
  const last = lastAudibleFrame(audio.channels, options.floor ?? BOUNCE_SILENCE_FLOOR)
  if (last < 0) return { channels: audio.channels.map(() => new Float32Array(0)), sampleRate }
  const margin = Math.round((options.marginSec ?? BOUNCE_TAIL_MARGIN_SEC) * sampleRate)
  const end = Math.min(frames, last + 1 + margin)
  const channels = audio.channels.map((channel) => channel.slice(0, end))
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

export interface BounceOptions {
  /** How long the tail may ring after the last stroke. Default `BOUNCE_TAIL_MAX_SEC`. */
  tailSec?: number
  bitDepth?: WavBitDepth
  /** Device-loading overrides and the context factory, which tests replace. */
  devices?: LiveEngineDeviceOptions
  createContext?: OfflineContextFactory
}

export interface Bounce {
  /** The WAV file. */
  wav: ArrayBuffer
  audio: PlanarAudio
  /** Length of the file: to where the sound ends, tail included. */
  durationSec: number
  /** Where the last stroke ends on the timeline, muted ones included. */
  arrangementSec: number
  /** Highest sample in the file, linear; above 1 the file clips. */
  peak: number
}

/**
 * The document a render starts from. The engine takes its loop from the
 * score, so the one pass is declared there: no wrap, and no end for a stroke
 * that overhangs the loop to be cut at.
 */
function onePassScore(): Score {
  const score = createArrangementScore()
  score.transport.loop = { enabled: false, lengthSec: null }
  return score
}

/** The mix as it will be rendered: what `captureMix` read, with the plate's start-up values. */
function buildOffline(mix: MixState, devices: LiveEngineDeviceOptions) {
  return async (engine: Engine): Promise<void> => {
    const offline = await LiveEngine.build(
      engine,
      {
        ...devices,
        // Handed over at creation, so the plate starts on them instead of gliding from its defaults.
        plate: { ...devices.plate, params: mix.plate.params },
      },
      new ScoreDocument(onePassScore()),
    )
    await applyMix(offline, mix)
  }
}

/**
 * Render what the engine is playing to a WAV file: one pass of the timeline
 * from its start, through the same mixer and effects, with the tail rung out.
 */
export async function bounce(live: LiveEngine, options: BounceOptions = {}): Promise<Bounce> {
  const mix = captureMix(live)
  const arrangementSec = arrangementEndSec(mix)
  if (arrangementSec <= 0) throw new Error('Nothing to export: paint a stroke first.')
  if (undecodedSamples(mix).length > 0) {
    throw new Error('A sound is still loading. Try again in a moment.')
  }
  const tailSec = options.tailSec ?? BOUNCE_TAIL_MAX_SEC
  const rendered = await renderOffline({
    durationSec: arrangementSec + tailSec,
    sampleRate: mix.sampleRate,
    // The live scheduler's step, so the two engines hand over the same windows.
    tickSec: SCHEDULE_TICK_MS / 1000,
    createContext: options.createContext,
    engine: {
      ...LIVE_ENGINE_OPTIONS,
      master: { ...LIVE_ENGINE_OPTIONS.master, gain: mix.masterLevel },
      // The buffers arrive decoded; nothing draws or classifies them here.
      samples: { peaks: false, analysis: false },
      // One pass, as `onePassScore` declares it.
      loop: { enabled: false, lengthSec: Infinity },
      devices: live.engine.devices,
    },
    build: buildOffline(mix, options.devices ?? {}),
  })
  rendered.engine.dispose()
  const audio = trimToSound(rendered.audio)
  if (audio.channels[0].length === 0) {
    throw new Error('Nothing to export: every sound is silent or muted.')
  }
  return {
    wav: encodeWav(audio, { bitDepth: options.bitDepth ?? BOUNCE_BIT_DEPTH }),
    audio,
    durationSec: (audio.channels[0]?.length ?? 0) / audio.sampleRate,
    arrangementSec,
    peak: peakOf(audio.channels),
  }
}
