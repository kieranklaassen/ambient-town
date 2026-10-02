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
// The instrument is in the file for what plays it without a hand on it: the
// notes the latch holds and the generated chords. An instrument takes notes
// as messages with no timestamp, so the render is held at each note's time,
// the messages are sent, and once the audio thread has them the render
// carries on: a note lands on the 128 frame block at or after its time, the
// same place every time.
//
// Not in a bounce: what is played by hand (the keys, MIDI, the live input).
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import {
  ScoreDocument,
  canHoldRender,
  encodeWav,
  holdRenderAt,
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
  NativeDevice,
  isMissingNativeDevice,
  isNativeDeviceId,
  nativePluginName,
} from '@kieranklaassen/live-mix/native'

import { NO_NOTES, hasNotes, planNotes, type BounceNotes, type NoteEvent } from './bounce-notes'
import {
  brushLaneId,
  brushTrackName,
  createArrangementScore,
  instrumentOf,
  soundOps,
} from './arrangement-score'
import {
  BRUSH_PINNED_INSERTS,
  LIVE_ENGINE_OPTIONS,
  LOOP_LENGTH_SEC,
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
  instrument: InstrumentState
}

/** The states of the hosted plug-ins in a mix, read before it is captured. */
export type PluginStates = ReadonlyMap<Device, string>

const NO_STATES: PluginStates = new Map()

function deviceState(device: Device, states: PluginStates = NO_STATES): DeviceState {
  const params: Record<string, number> = {}
  for (const name of Object.keys(device.params)) params[name] = device.getParam(name)
  const state = states.get(device)
  return state === undefined ? { id: device.id, params } : { id: device.id, params, state }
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
): DeviceState[] {
  return inserts
    .slice(pinned)
    .filter(
      (device) => !device.bypass && !isAlignmentDelay(device) && !isMissingNativeDevice(device),
    )
    .map((device) => deviceState(device, states))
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

function instrumentState(live: LiveEngine, states: PluginStates): InstrumentState {
  const sampleId = live.instrumentSample
  const buffer = sampleId === null ? null : (live.sample(sampleId)?.buffer ?? null)
  const device = deviceState(live.synth.device, states)
  return {
    id: live.instrumentId,
    params: device.params,
    ...(device.state === undefined ? {} : { state: device.state }),
    keyGain: live.keyGain,
    strip: stripState(live.synth.strip),
    effects: effectsOf(live.synth.strip.inserts, 0, states),
    sample: sampleId !== null && buffer ? { id: sampleId, buffer } : null,
  }
}

/**
 * Reads the mix off the running engine. Synchronous, so it is one moment of
 * it; `states` is what `capturePluginStates` read just before.
 */
export function captureMix(live: LiveEngine, states: PluginStates = NO_STATES): MixState {
  const master = live.engine.master
  return {
    sampleRate: live.context.sampleRate,
    masterLevel: master.targetLevel,
    plate: deviceState(live.plate),
    plateBypass: live.plate.bypass,
    masterEffects: effectsOf(master.inserts, MASTER_PINNED_INSERTS, states),
    clips: {
      strip: stripState(live.clips.strip),
      effects: effectsOf(live.clips.strip.inserts, 0, states),
    },
    brushes: live.brushTracks().map(({ sampleId, track, automation }) => ({
      sampleId,
      buffer: live.sample(sampleId)?.buffer ?? null,
      clips: track.clips.all().map((clip) => ({ ...clip })),
      automation: automation.breakpoints.map((point) => ({ ...point })),
      strip: stripState(track.strip),
      effects: effectsOf(track.strip.inserts, BRUSH_PINNED_INSERTS, states),
    })),
    instrument: instrumentState(live, states),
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
    const device = await registry.create(effect.id, context, {
      params: effect.params,
      ...(effect.state === undefined ? {} : { state: effect.state }),
    })
    created.push(device)
    if (isMissingNativeDevice(device)) {
      // The plug-in played a moment ago and did not load for the file: a
      // stand-in would leave it out of the export without a word.
      const notice = device.notice
      for (const made of created) made.dispose()
      throw new Error(`The export stopped: ${notice}`)
    }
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

/**
 * Whether the captured instrument can be made again for the file. One the
 * registry no longer has, or a hosted plug-in that is not available, stops
 * the export before anything is built: the offline arrangement would mend
 * itself around it and render without a word.
 */
function checkInstrument(registry: DeviceRegistry, state: InstrumentState): void {
  const descriptor = registry.get(state.id)
  if (descriptor && !descriptor.unavailable) return
  throw new Error(
    isNativeDeviceId(state.id)
      ? `The export stopped: the plug-in instrument ${descriptor?.name ?? nativePluginName(state.id)} is not available.`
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
async function applyInstrument(offline: LiveEngine, state: InstrumentState): Promise<void> {
  const { engine, context } = offline
  const device = offline.synth.device
  if (isMissingNativeDevice(device)) throw new Error(`The export stopped: ${device.notice}`)
  for (const effect of await createEffects(engine.devices, context, state.effects)) {
    offline.synth.strip.addInsert(effect)
  }
  if (state.sample) {
    await engine.samples.load(String(state.sample.id), state.sample.buffer)
    offline.setInstrumentSample(state.sample.id)
  }
}

/**
 * Makes `offline`, a freshly built engine, the mix that was captured; the
 * plate's values go in when it is built. The instrument is set up only when
 * `withInstrument` says something will play it.
 */
export async function applyMix(
  offline: LiveEngine,
  mix: MixState,
  withInstrument = false,
): Promise<void> {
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
  if (withInstrument) await applyInstrument(offline, mix.instrument)
  // Mixer settings last: a strip that joins after a solo is gated with the
  // usual ramp, and every track exists by now.
  if (withInstrument) applyStrip(offline.synth.strip, mix.instrument.strip)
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
 */
export async function scheduleNotes(
  offline: LiveEngine,
  events: readonly NoteEvent[],
  durationSec: number,
  hold: RenderHold,
): Promise<void> {
  const { sampleRate } = offline.context
  const groups = new Map<number, NoteEvent[]>()
  for (const event of events) {
    if (event.timeSec >= durationSec) continue
    const block = Math.ceil((event.timeSec * sampleRate) / RENDER_QUANTUM_FRAMES - 1e-6)
    const group = groups.get(block)
    if (group) group.push(event)
    else groups.set(block, [event])
  }
  const send = (group: readonly NoteEvent[]) => (): Promise<void> => {
    for (const event of group) {
      if (event.on) offline.noteOn(event.noteId, event.frequency, event.gain)
      else offline.noteOff(event.noteId)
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

export interface BounceOptions {
  /** How long the tail may ring after the end of the pass. Default `BOUNCE_TAIL_MAX_SEC`. */
  tailSec?: number
  bitDepth?: WavBitDepth
  /** What plays the instrument by itself: the latched notes and the chords. Default: nothing. */
  notes?: BounceNotes
  /** Device-loading overrides and the context factory, which tests replace. */
  devices?: LiveEngineDeviceOptions
  createContext?: OfflineContextFactory
  /** How a note is sent at its time in the render. Default: `holdRender`. */
  hold?: RenderHold
}

export interface Bounce {
  /** The WAV file. */
  wav: ArrayBuffer
  audio: PlanarAudio
  /** Length of the file: to where the sound ends, tail included. */
  durationSec: number
  /** Where the last stroke ends on the timeline, muted ones included. */
  arrangementSec: number
  /** How much of the timeline was played: to the last stroke, or one loop when the instrument plays and that is longer. */
  passSec: number
  /** Highest sample in the file, linear; above 1 the file clips. */
  peak: number
}

/**
 * The document a render starts from. The engine takes its loop from the
 * score, so the one pass is declared there: no wrap, and no end for a stroke
 * that overhangs the loop to be cut at. With `instrument`, the keys play the
 * captured one from the first frame: it is made on its settings and its
 * state instead of gliding there from its defaults.
 */
function onePassScore(instrument?: InstrumentState): Score {
  const score = createArrangementScore()
  score.transport.loop = { enabled: false, lengthSec: null }
  const device = instrumentOf(score)
  if (instrument && device) {
    device.deviceId = instrument.id
    device.params = { ...instrument.params }
    if (instrument.state !== undefined) device.state = instrument.state
  }
  return score
}

/**
 * Render what the engine is playing to a WAV file: one pass of the timeline
 * from its start, through the same mixer and effects, with the tail rung out.
 * With `notes`, the instrument plays them over the pass and lets go at its end.
 */
export async function bounce(live: LiveEngine, options: BounceOptions = {}): Promise<Bounce> {
  const mix = captureMix(live, await capturePluginStates(live))
  const notes = options.notes ?? NO_NOTES
  const playing = hasNotes(notes)
  const arrangementSec = arrangementEndSec(mix)
  if (arrangementSec <= 0 && !playing) throw new Error('Nothing to export: paint a stroke first.')
  if (undecodedSamples(mix).length > 0) {
    throw new Error('A sound is still loading. Try again in a moment.')
  }
  // Held notes and chords have no end of their own: they get one loop of the
  // timeline, or as far as the strokes reach past it.
  const passSec = playing ? Math.max(arrangementSec, LOOP_LENGTH_SEC) : arrangementSec
  const durationSec = passSec + (options.tailSec ?? BOUNCE_TAIL_MAX_SEC)
  const events = playing ? planNotes(notes, passSec, mix.instrument.keyGain) : []
  const devices = options.devices ?? {}

  const built: { offline?: LiveEngine } = {}
  let failure: unknown = null
  const hold = options.hold ?? holdRender((error) => (failure ??= error))
  try {
    const rendered = await renderOffline({
      durationSec,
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
      build: async (engine: Engine): Promise<void> => {
        if (playing) checkInstrument(engine.devices, mix.instrument)
        const offline = await LiveEngine.build(
          engine,
          {
            ...devices,
            // Handed over at creation, so it starts on its values instead of gliding from its defaults.
            plate: { ...devices.plate, params: mix.plate.params },
          },
          new ScoreDocument(onePassScore(playing ? mix.instrument : undefined)),
        )
        built.offline = offline
        await applyMix(offline, mix, playing)
        await scheduleNotes(offline, events, durationSec, hold)
      },
    })
    if (failure) throw failure
    const audio = trimToSound(rendered.audio)
    if (audio.channels[0].length === 0) {
      throw new Error('Nothing to export: every sound is silent or muted.')
    }
    return {
      wav: encodeWav(audio, { bitDepth: options.bitDepth ?? BOUNCE_BIT_DEPTH }),
      audio,
      durationSec: (audio.channels[0]?.length ?? 0) / audio.sampleRate,
      arrangementSec,
      passSec,
      peak: peakOf(audio.channels),
    }
  } finally {
    // Also on a failed build, so nothing it made is left behind.
    built.offline?.dispose()
  }
}
