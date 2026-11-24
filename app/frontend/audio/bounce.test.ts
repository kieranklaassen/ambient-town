// The bounce on the library's recording mocks: what it reads off the running
// engine, that the offline engine is told exactly what the live one is for
// the same arrangement, how the mixer and effects reach it, and where the
// file ends. The arrangement is put into the engine's score document, as the
// page does it.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { afterEach, beforeAll, beforeEach, describe, expect, it, vi } from 'vitest'

import {
  DEFAULT_SPACE,
  ScoreDocument,
  clipSourceOnPass,
  createEngine,
  cutQDb,
  decodeWav,
  holdRenderAt,
  readWavInfo,
  soundsOnPass,
  type Breakpoint,
  type Clip,
  type Device,
  type OfflineContextFactory,
  type Operation,
  type PlanarAudio,
  type Score,
} from '@kieranklaassen/live-mix'
import {
  MissingNativeDevice,
  NativeDevice,
  NativeHostClient,
  registerNativeDevices,
} from '@kieranklaassen/live-mix/native'
import {
  FAKE_HOST_ADDRESS,
  FAKE_REVERB,
  FAKE_STATE,
  FAKE_SYNTH,
  FakePluginHost,
  MockAudioBuffer,
  advance,
  asAudioContext,
  configureMocks,
  createMockContext,
  createMockOfflineContext,
  scheduleSnapshotOf,
  type MockAudioContext,
  type MockAudioNode,
  type MockOfflineAudioContext,
} from '@kieranklaassen/live-mix/testing'
import { type WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'

import { standInFor, type StandIn } from '@/agent/testing-engine'

import {
  MASTER_LIMITER,
  MASTER_REVERB,
  MASTER_REVERB_DEVICE,
  PLATE_DEFAULTS,
  brushLaneId,
  brushTrackName,
  createArrangementScore,
  instrumentOf,
  soundOps,
} from './arrangement-score'
import {
  BOUNCE_FADE_MAX_SEC,
  BOUNCE_FADE_MIN_SEC,
  BOUNCE_FADE_SEC,
  BOUNCE_SILENCE_FLOOR,
  BOUNCE_TAIL_MAX_SEC,
  LOOP_JOIN_SEC,
  playedVariants,
  RENDER_QUANTUM_FRAMES,
  applyMix,
  arrangementEndSec,
  bounce,
  captureMix,
  capturePluginStates,
  clampFadeSec,
  fadeGain,
  fadeOut,
  fadePasses,
  holdRender,
  keepLoop,
  leadClipId,
  loopComesRound,
  loopLeadPasses,
  onePassScore,
  passClipId,
  passOrder,
  renderBounce,
  scheduleNotes,
  trimToSound,
  undecodedSamples,
  undecodedVariants,
  unrollPasses,
  wholeFileLimiter,
  channelMix,
  type BrushState,
  type MixState,
  type RenderHold,
  type RenderProgress,
} from './bounce'
import { planNotes, type NoteEvent } from './bounce-notes'
import { Arrangement, strokeClip } from '@/pages/live/arrangement'
import { mergeOps } from '@/pages/live/channel-merge'
import { playedDocumentOf } from '@/pages/live/played-piece'
import { regionToClip } from '@/pages/live/regions-to-clips'
import { chordChoices, strokeAudioIds } from '@/pages/live/stroke-chords'
import { strokesGivenWay, waysOffered } from '@/pages/live/stroke-ways'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { FADE_IN_MAX_SEC, FADE_IN_SEC } from './fade-in'
import { FACTORY_SAMPLES } from './factory-sounds'
import { DEFAULT_CHORDS, chordDrift, chordParameters } from './chords'
import {
  BUILT_IN_INSTRUMENT,
  DEFAULT_MASTER_GAIN,
  INSTRUMENT_KEY_GAIN,
  LIVE_ENGINE_OPTIONS,
  LOOP_LENGTH_SEC,
  PERFORM_SPACE_REST,
  SINE_KEY_GAIN,
  performedMix,
  type LiveEngine,
  type LiveEngineDeviceOptions,
} from './live-engine'
import { setPlayedLoop } from './loop-brace'
import { midiToFrequency } from './midi'
import { DEFAULT_BPM, setFieldTempo } from './tempo'
import { MEDIUM_DEVICE, NO_VIBE, VIBE_META, vibeMedium, vibeRoom, type VibeSetting } from './vibes'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))

/**
 * What stands in for the limiter run over a finished render (live-mix's
 * `limitRendered`, whose module node cannot load): it lists what it was
 * handed and leaves the audio as it is, unless a test turns it up by `gain`.
 */
const wholeFile = vi.hoisted(() => ({
  runs: [] as { frames: number; channels: number; params: Record<string, number> }[],
  gain: 1,
}))
vi.mock('@kieranklaassen/live-mix/dsp', async (original) => ({
  ...(await original<typeof import('@kieranklaassen/live-mix/dsp')>()),
  limitRendered: async (audio: PlanarAudio, params: Record<string, number> = {}) => {
    wholeFile.runs.push({ frames: audio.channels[0].length, channels: audio.channels.length, params: { ...params } })
    for (const channel of audio.channels) {
      if (wholeFile.gain !== 1) for (let i = 0; i < channel.length; i += 1) channel[i] *= wholeFile.gain
    }
    return { autoGainDb: 20 * Math.log10(wholeFile.gain) }
  },
}))

const SAMPLE_RATE = 48000
const here = dirname(fileURLToPath(import.meta.url))
let devices: LiveEngineDeviceOptions

/** The sine core's processor answers a `sync` once it has handled what came before it; so does its mock. */
const mockNodeFactory: WorkletNodeFactory = (context, name, options) => {
  const node = (context as unknown as MockAudioContext).createWorkletNode(name, options)
  const post = node.port.postMessage.bind(node.port)
  node.port.postMessage = (message: unknown, transfer?: unknown[]) => {
    post(message, transfer)
    const sent = message as { type?: string; id?: number }
    if (sent.type === 'sync') queueMicrotask(() => node.port.receive({ type: 'synced', id: sent.id }))
  }
  return node as unknown as AudioWorkletNode
}

beforeAll(async () => {
  const engineModule = await WebAssembly.compile(await readFile(join(here, 'engine.wasm')))
  const plateModule = await WebAssembly.compile(
    await readFile(
      join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm'),
    ),
  )
  devices = {
    instrument: { wasm: engineModule, createNode: mockNodeFactory },
    plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
  }
})

/** The master's limiter as a piece starts with it, in the document and as an export captures it. */
const LIMITER = 'ambient-limiter-1'
const LIMITER_STATE = {
  id: MASTER_LIMITER,
  params: { ceiling: -0.3, gain: 0, release: 1.5, ride: 1, autoGain: 12 },
}
/** The master's plate as a piece starts with it, first on the master, as an export captures it. */
const PLATE_STATE = { id: MASTER_REVERB_DEVICE, params: { ...PLATE_DEFAULTS } }
/** The plate among the master's effects of a captured mix: the last of those the vibe's medium comes after. */
const plateOf = (mix: MixState) => mix.masterEffects[(mix.masterStagesAt ?? 0) - 1]
/**
 * The mix a plate sounds at, read off the device itself. With the Space dial of a performance turned it
 * is not the mix the plate is set to, which is the piece's and what `getParam` reads (`space-dial.ts`).
 */
const soundingMix = (plate: Device) => (plate as Device & { paramAt(name: string): number }).paramAt('mix')

async function build(document?: ScoreDocument) {
  const { LiveEngine } = await import('./live-engine')
  const ctx = createMockContext({ sampleRate: SAMPLE_RATE })
  // Every arrangement has the master's limiter, and node cannot load its
  // module: every one made, the piece's and then each render's, is listed.
  let limiters: StandIn[] = []
  const live = await LiveEngine.create(
    asAudioContext(ctx) as AudioContext,
    { ...devices, register: (registry) => (limiters = standInFor(registry, MASTER_LIMITER)) },
    document,
  )
  return { ctx, live, limiters }
}

/** Turns the piece's limiter into the one an older piece has, without auto gain: a render keeps that one in its mix. */
async function withoutAutoGain(live: LiveEngine): Promise<void> {
  live.document.apply({ type: 'device.setParams', device: LIMITER, params: { autoGain: 0 } })
  await live.whenRendered()
}

/** A piece whose master has had its limiter taken off. */
function withoutLimiter(): ScoreDocument {
  const document = new ScoreDocument(createArrangementScore())
  document.apply({ type: 'device.remove', id: LIMITER }, { history: false })
  return document
}

/** The master's inserts as they stand in the graph: the engine's two stages by what they are, an effect by its id. */
const masterOrder = (engine: LiveEngine): string[] =>
  engine.engine.master.inserts.map((device) =>
    device === engine.vibeStage ? 'vibe' : device === engine.toneStage ? 'tone' : device.id,
  )

/** The engine a render builds for `mix`, before the mix is put on it: on the piece's registry, from the one-pass document. */
async function renderEngine(live: LiveEngine, mix: MixState): Promise<LiveEngine> {
  const { LiveEngine } = await import('./live-engine')
  const ctx = createMockOfflineContext({ numberOfChannels: 2, length: SAMPLE_RATE, sampleRate: SAMPLE_RATE })
  const engine = createEngine({
    ...LIVE_ENGINE_OPTIONS,
    context: asAudioContext(ctx),
    devices: live.engine.devices,
  })
  return LiveEngine.build(engine, devices, new ScoreDocument(onePassScore(mix)))
}

/**
 * The master of the engine a render builds once `mix` (what `live` plays, unless one is handed in) is put on
 * it: its inserts as they stand, and the devices `applyMix` made, the master's effects first of them.
 */
async function renderedMaster(live: LiveEngine, mix: MixState = captureMix(live)) {
  const made: Device[] = []
  const rendering = await renderEngine(live, mix)
  try {
    await applyMix(rendering, mix, false, made)
    return { mix, made, inserts: [...rendering.engine.master.inserts], order: masterOrder(rendering) }
  } finally {
    rendering.dispose()
    for (const device of made) device.dispose()
  }
}

/** What the mocks "render": the same level on both channels, frame by frame. */
function rendered(ctx: MockOfflineAudioContext, shape: (frame: number) => number): MockAudioBuffer {
  const buffer = new MockAudioBuffer(2, ctx.length, ctx.sampleRate)
  // A plain loop: `Float32Array.from` with a function takes far longer over a render's frames.
  const channel = new Float32Array(ctx.length)
  for (let frame = 0; frame < channel.length; frame += 1) channel[frame] = shape(frame)
  buffer.copyToChannel(channel, 0)
  buffer.copyToChannel(channel, 1)
  return buffer
}

/**
 * One second of sound, so a bounce has something to end on. Filled where it
 * lies: a render of many passes is millions of frames of silence after it.
 */
const blip = (ctx: MockOfflineAudioContext): MockAudioBuffer => {
  const buffer = new MockAudioBuffer(2, ctx.length, ctx.sampleRate)
  for (const channel of [0, 1]) buffer.getChannelData(channel).fill(0.25, 0, SAMPLE_RATE)
  return buffer
}

let offline: MockOfflineAudioContext[] = []
/** Fills in the rendered audio; a test may set its own. */
let render: (ctx: MockOfflineAudioContext) => MockAudioBuffer = blip
const createContext: OfflineContextFactory = (options) => {
  const ctx = createMockOfflineContext({ ...options, render: (made) => render(made) })
  offline.push(ctx)
  return ctx as unknown as ReturnType<OfflineContextFactory>
}

/** The holds a bounce asked for; `renderWithNotes` sends them as rendering starts, in time order. */
let holds: { timeSec: number; send: () => Promise<void> }[] = []
const hold: RenderHold = (_context, timeSec, send) => holds.push({ timeSec, send })
const renderWithNotes = (ctx: MockOfflineAudioContext): MockAudioBuffer => {
  // The notes are posted as each send is called; the mocks render nothing, so nobody waits for them to land.
  for (const held of [...holds].sort((a, b) => a.timeSec - b.timeSec)) void held.send()
  return blip(ctx)
}

beforeEach(() => {
  offline = []
  holds = []
  render = blip
  wholeFile.runs = []
  wholeFile.gain = 1
})

function clip(id: string, sampleId: number, startSec = 0, extra: Partial<Clip> = {}): Clip {
  return {
    id,
    sourceId: String(sampleId),
    startSec,
    offsetSec: 0,
    durationSec: 2,
    fadeInSec: 0,
    fadeOutSec: 0,
    fadeCurve: 'linear',
    gainDb: 0,
    ...extra,
  }
}

const level: Breakpoint[] = [
  { timeSec: 1, value: -20, curve: 'linear' },
  { timeSec: 3, value: 0, curve: 'step' },
]

async function edit(live: LiveEngine, ...ops: Operation[]): Promise<void> {
  for (const op of ops) live.document.apply(op)
  await live.whenRendered()
}

/** Gives each sound its place in the document, then lays its strokes down. */
async function paint(live: LiveEngine, ...clips: Clip[]): Promise<void> {
  for (const placed of clips) {
    const sampleId = Number(placed.sourceId)
    await edit(
      live,
      ...soundOps(live.document.score, { sampleId, name: `Sample ${sampleId}` }),
      { type: 'clip.add', track: brushTrackName(sampleId), clip: placed },
    )
  }
}

function brush(live: LiveEngine, sampleId: number) {
  const found = live.brushTrack(sampleId)
  if (!found) throw new Error(`no brush track for ${sampleId}`)
  return found
}

/** Two sounds, a crossfade, a loudness trim and a level lane. */
async function arrange(live: LiveEngine): Promise<void> {
  await live.loadSample(7, new ArrayBuffer(4))
  await live.loadSample(9, new ArrayBuffer(4))
  await paint(
    live,
    clip('a', 7, 0, { fadeOutSec: 0.5 }),
    clip('b', 7, 1.5, { fadeInSec: 0.5, gainDb: -6 }),
    clip('c', 9, 2.5, { durationSec: 1.5 }),
  )
  await edit(live, { type: 'lane.setBreakpoints', id: brushLaneId(7), breakpoints: level })
}

function tone(frames: number, amplitude: (frame: number) => number): Float32Array {
  return Float32Array.from({ length: frames }, (_, frame) => amplitude(frame))
}

function planar(...channels: Float32Array[]): PlanarAudio {
  return { channels, sampleRate: SAMPLE_RATE }
}

describe('captureMix', () => {
  it('reads the strokes, the level lanes and the mixer off the running engine', async () => {
    const { live } = await build()
    await arrange(live)
    live.setMasterGain(0.5)
    live.setReverbParam('decay', 0.9)
    live.clips.strip.setLevel(0.7)
    const [seven, nine] = live.brushTracks()
    seven.track.strip.setLevel(0.4)
    seven.track.strip.setPan(-0.5)
    nine.track.strip.setMute(true)
    nine.track.strip.setSolo(true)

    const mix = captureMix(live)
    expect(mix.sampleRate).toBe(SAMPLE_RATE)
    expect(mix.masterLevel).toBe(0.5)
    // The plate is the first of the master's effects, on, with the knob as the graph has it.
    expect(mix.masterEffects.map((effect) => effect.id)).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
    expect(mix.masterEffects[0].params).toEqual({ ...PLATE_DEFAULTS, decay: 0.9 })
    expect(mix.masterStagesAt).toBe(1)
    expect(mix.clips.strip.level).toBe(0.7)
    expect(mix.brushes.map((brush) => brush.sampleId)).toEqual([7, 9])
    expect(mix.brushes[0].clips.map((placed) => placed.id)).toEqual(['a', 'b'])
    expect(mix.brushes[0].automation.map(({ timeSec, value }) => [timeSec, value])).toEqual([
      [1, -20],
      [3, 0],
    ])
    expect(mix.brushes[0].strip).toEqual({
      inputGain: 1,
      level: 0.4,
      pan: -0.5,
      mute: false,
      solo: false,
    })
    expect(mix.brushes[1].strip).toMatchObject({ mute: true, solo: true })
    expect(mix.brushes[0].buffer).toBe(live.sample(7)?.buffer)
    expect(arrangementEndSec(mix)).toBe(4)
    expect(undecodedSamples(mix)).toEqual([])
  })

  it('is a copy: editing the arrangement afterwards does not reach it', async () => {
    const { live } = await build()
    await arrange(live)
    const mix = captureMix(live)
    await edit(
      live,
      { type: 'clip.remove', track: brushTrackName(7), id: 'a' },
      { type: 'clip.remove', track: brushTrackName(7), id: 'b' },
      { type: 'lane.setBreakpoints', id: brushLaneId(7), breakpoints: [] },
    )
    brush(live, 7).track.strip.setLevel(0.1)
    expect(mix.brushes[0].clips).toHaveLength(2)
    expect(mix.brushes[0].automation).toHaveLength(2)
    expect(mix.brushes[0].strip.level).toBe(1)
  })

  it('lists each chain’s effects after its pinned insert, without the bypassed ones', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const context = asAudioContext(ctx)
    const { track } = brush(live, 7)
    const filter = await live.engine.devices.create('filter', context, {
      params: { frequency: 400 },
    })
    const delay = await live.engine.devices.create('delay', context)
    delay.bypass = true
    track.strip.addInsert(filter)
    track.strip.addInsert(delay)
    live.engine.master.addInsert(await live.engine.devices.create('eq3', context))

    const mix = captureMix(live)
    // The level trim of a sound is pinned, and built with the graph.
    expect(mix.brushes[0].effects.map((effect) => effect.id)).toEqual(['filter'])
    expect(mix.brushes[0].effects[0].params.frequency).toBe(400)
    expect(mix.brushes[1].effects).toEqual([])
    // Nothing of the master's is pinned: the plate and the limiter are its from the start, and the EQ
    // was put on the graph after them by hand. The stages the engine keeps there are no effect of it.
    expect(mix.masterEffects).toEqual([PLATE_STATE, LIMITER_STATE, expect.objectContaining({ id: 'eq3' })])
  })

  it('has the master’s plate among its effects, and says how many of them the vibe’s medium comes after', async () => {
    const { live } = await build()
    await arrange(live)
    // A new piece: the plate first, and the medium right behind it.
    let mix = captureMix(live)
    expect(mix.masterEffects).toEqual([PLATE_STATE, LIMITER_STATE])
    expect(mix.masterStagesAt).toBe(1)
    expect(plateOf(mix)).toEqual(PLATE_STATE)

    // An effect in front of the plate is counted with it.
    await edit(live, {
      type: 'device.add',
      owner: 'master',
      device: { id: 'before', deviceId: 'utility', params: {}, bypass: false },
      index: 0,
    })
    mix = captureMix(live)
    expect(mix.masterEffects.map((effect) => effect.id)).toEqual(['utility', MASTER_REVERB_DEVICE, MASTER_LIMITER])
    expect(mix.masterStagesAt).toBe(2)
    expect(plateOf(mix)).toEqual(PLATE_STATE)

    // Bypassed, it does not go across, and is not counted.
    await edit(live, { type: 'device.bypass', device: 'before', bypass: true })
    mix = captureMix(live)
    expect(mix.masterEffects).toEqual([PLATE_STATE, LIMITER_STATE])
    expect(mix.masterStagesAt).toBe(1)

    // A plate that is switched off is left out like any effect: the medium comes after what is in front of it.
    await edit(
      live,
      { type: 'device.bypass', device: 'before', bypass: false },
      { type: 'device.bypass', device: MASTER_REVERB, bypass: true },
    )
    mix = captureMix(live)
    expect(mix.masterEffects.map((effect) => effect.id)).toEqual(['utility', MASTER_LIMITER])
    expect(mix.masterStagesAt).toBe(1)

    // With no plate on the master the medium comes first.
    await edit(live, { type: 'device.remove', id: MASTER_REVERB })
    mix = captureMix(live)
    expect(mix.masterEffects.map((effect) => effect.id)).toEqual(['utility', MASTER_LIMITER])
    expect(mix.masterStagesAt).toBe(0)
  })

  it('captures the plate’s mix as the piece has it while the Space dial of a performance has it elsewhere', async () => {
    const { live } = await build()
    await arrange(live)
    // An effect in front of the plate, with a mix of its own that the dial is nothing to.
    await edit(
      live,
      { type: 'device.setParams', device: MASTER_REVERB, params: { mix: 0.2 } },
      {
        type: 'device.add',
        owner: 'master',
        device: { id: 'before', deviceId: 'delay', params: { mix: 0.6 }, bypass: false },
        index: 0,
      },
    )
    const plate = live.masterPlate()!
    expect(live.composedReverbMix).toBe(0.2)
    expect(plate.getParam('mix')).toBe(0.2)
    expect(soundingMix(plate)).toBe(0.2)

    // The dial moves the mix the plate sounds at. The plate goes on reading as the piece has it, which is what is captured.
    live.setPerformSpace(1)
    expect(soundingMix(plate)).toBe(performedMix(0.2, 1))
    expect(plate.getParam('mix')).toBe(0.2)
    let mix = captureMix(live)
    expect(mix.masterEffects.map((effect) => [effect.id, effect.params.mix])).toEqual([
      ['delay', 0.6],
      [MASTER_REVERB_DEVICE, 0.2],
      [MASTER_LIMITER, undefined],
    ])
    expect(plateOf(mix).params).toEqual({ ...PLATE_DEFAULTS, mix: 0.2 })

    // An edit of the piece's mix lands on the plate as the performed one, and the plate reads as the piece's.
    await edit(live, { type: 'device.setParams', device: MASTER_REVERB, params: { mix: 0.3 } })
    expect(soundingMix(plate)).toBe(performedMix(0.3, 1))
    expect(plate.getParam('mix')).toBe(0.3)
    expect(plateOf(captureMix(live)).params.mix).toBe(0.3)

    // A plate that is switched off does not go across, and nothing else is given its mix.
    await edit(live, { type: 'device.bypass', device: MASTER_REVERB, bypass: true })
    mix = captureMix(live)
    expect(mix.masterEffects.map((effect) => [effect.id, effect.params.mix])).toEqual([
      ['delay', 0.6],
      [MASTER_LIMITER, undefined],
    ])
    expect(mix.masterStagesAt).toBe(1)

    // At rest the plate is read as it stands.
    await edit(live, { type: 'device.bypass', device: MASTER_REVERB, bypass: false })
    live.setPerformSpace(PERFORM_SPACE_REST)
    expect(soundingMix(plate)).toBe(0.3)
    expect(plate.getParam('mix')).toBe(0.3)
    expect(plateOf(captureMix(live)).params.mix).toBe(0.3)
  })

  it('names the sounds that are painted but not decoded', async () => {
    const { live } = await build()
    await paint(live, clip('a', 7))
    const mix = captureMix(live)
    expect(mix.brushes[0].buffer).toBeNull()
    expect(undecodedSamples(mix)).toEqual([7])
  })
})

// The page's engine plays the piece as its loop brace has it (`pages/live/played-piece.ts`): the strokes cut at
// the brace's ends and laid from 0. A file is the piece, whatever the loop is around.
describe('captureMix under a loop brace', () => {
  afterEach(() => setPlayedLoop(null))

  /** A stroke of a 10 s sound, 4 s long from the sound's start unless told otherwise. */
  function stroke(id: string, startSec: number, overrides: Partial<SampleRegion> = {}): SampleRegion {
    return {
      ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec, sourceDurationSec: 10 }),
      id,
      durationSec: 4,
      ...overrides,
    }
  }

  /**
   * The engine as the page builds it, on a piece of two sounds: of the first, a stroke across where the brace
   * will start with a level line of its own, one inside the brace and one far outside it; of the second, one
   * across the brace's end.
   */
  async function page() {
    const arrangement = new Arrangement(undefined, { bracePlays: true })
    arrangement.commit(
      [
        stroke('a', 6, { automation: [[0, 1], [1, 0]] }),
        stroke('b', 9, { durationSec: 1 }),
        stroke('c', 20),
        stroke('z', 10, { sampleId: 8, name: 'Bell', url: '/bell.wav', row: 8 }),
      ],
      'Paint',
    )
    const { LiveEngine } = await import('./live-engine')
    const ctx = createMockContext({ sampleRate: SAMPLE_RATE })
    const live = await LiveEngine.create(
      asAudioContext(ctx) as AudioContext,
      { ...devices, register: (registry) => void standInFor(registry, MASTER_LIMITER), played: playedDocumentOf(arrangement) },
      arrangement.document,
    )
    await live.loadSample(7, new ArrayBuffer(4))
    await live.loadSample(8, new ArrayBuffer(4))
    await live.whenRendered()
    return { arrangement, live }
  }

  /** What a capture has of each sound that is the piece's: where its strokes lie, its lane and its level line. */
  const ofThePiece = (live: LiveEngine) =>
    captureMix(live).brushes.map(({ sampleId, clips, laneSec, automation }) => ({ sampleId, clips, laneSec, automation }))
  const places = (clips: readonly Clip[]) => clips.map((placed) => [placed.id, placed.startSec, placed.durationSec, placed.offsetSec ?? 0])

  it('captures the strokes of the whole piece where they were painted, not the ones the brace cut and moved', async () => {
    const { arrangement, live } = await page()
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    // What the graph plays: the part inside the brace, from 0.
    expect(places(brush(live, 7).track.clips.all())).toEqual([
      ['a', 0, 2, 2],
      ['b', 1, 1, 0],
    ])
    expect(places(brush(live, 8).track.clips.all())).toEqual([['z', 2, 2, 0]])

    const mix = captureMix(live)
    expect(mix.brushes.map((captured) => captured.sampleId)).toEqual([7, 8])
    expect(places(mix.brushes[0].clips)).toEqual([
      ['a', 6, 4, 0],
      ['b', 9, 1, 0],
      ['c', 20, 4, 0],
    ])
    expect(places(mix.brushes[1].clips)).toEqual([['z', 10, 4, 0]])
    // The file runs to where the last stroke of the piece ends, well past the brace.
    expect(arrangementEndSec(mix)).toBe(24)
    expect(mix.brushes[0].buffer).toBe(live.sample(7)?.buffer)
    expect(undecodedSamples(mix)).toEqual([])
  })

  it('captures the same strokes, lanes and level lines with a brace on as with none', async () => {
    const { arrangement, live } = await page()
    // Repeats gives a sound a lane of its own length, which is a length of the whole piece.
    arrangement.setRealign('never')
    await live.whenRendered()
    const whole = ofThePiece(live)
    // The first sound keeps the field's length; the second comes round a little later each pass.
    expect(whole[0].laneSec).toBeUndefined()
    expect(whole[1].laneSec).toBeGreaterThan(LOOP_LENGTH_SEC)
    expect(whole[0].automation.length).toBeGreaterThan(0)

    arrangement.loopAround(8, 12)
    await live.whenRendered()
    // The graph under the brace has no lane of its own length, and of the level line only what lies in the brace.
    expect(live.brushTracks().map(({ track }) => track.loopLengthSec ?? null)).toEqual([null, null])
    expect(brush(live, 7).automation.breakpoints).not.toEqual(whole[0].automation)
    expect(ofThePiece(live)).toEqual(whole)

    // Moved, the same again; and with the brace off the graph is the piece and says the same of itself.
    arrangement.loopAround(20, 24)
    await live.whenRendered()
    expect(ofThePiece(live)).toEqual(whole)
    arrangement.loopWhole()
    await live.whenRendered()
    expect(live.wholePiece).toBeNull()
    expect(ofThePiece(live)).toEqual(whole)
  })

  it('is a copy under a brace too: an edit of the piece afterwards does not reach it', async () => {
    const { arrangement, live } = await page()
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    const mix = captureMix(live)
    arrangement.commit([], 'Clear')
    await live.whenRendered()
    expect(mix.brushes[0].clips).toHaveLength(3)
    expect(mix.brushes[0].automation.length).toBeGreaterThan(0)
  })
})

describe('bounce', () => {
  it('renders one pass from the start, without the loop, as long as the strokes plus the tail', async () => {
    const { live } = await build()
    await arrange(live)
    const result = await bounce(live, { devices, createContext })

    expect(offline).toHaveLength(1)
    const [ctx] = offline
    expect(ctx.renderCount).toBe(1)
    expect(ctx.sampleRate).toBe(SAMPLE_RATE)
    expect(ctx.length).toBe((4 + BOUNCE_TAIL_MAX_SEC) * SAMPLE_RATE)
    const starts = ctx.sources.map((source) => source.startCalls.calls[0]?.[0] as number).sort()
    expect(starts).toEqual([0, 1.5, 2.5])
    expect(result.arrangementSec).toBe(4)
    expect(result.passSec).toBe(4)
    // Nothing plays the instrument, so it is told nothing but to stop when the render is done.
    expect(ctx.workletNodes[0].port.posted.calls).toEqual([[{ type: 'dispose' }, undefined]])
  })

  it('tells the offline graph exactly what the live engine tells its own', async () => {
    vi.useFakeTimers()
    configureMocks({ advanceTimers: vi.advanceTimersByTimeAsync })
    try {
      // On a master with its plate alone: a live graph makes the limiter before
      // its tracks and a render after them, which only renumbers the nodes
      // compared here. The plate is made at those two moments as well, and is
      // one worklet, which is not among them.
      const { ctx, live } = await build(withoutLimiter())
      await arrange(live)
      live.engine.transport.start(0)
      await advance(ctx, 6, 40)
      // Before pausing: a pause stops the voices, which a render never does.
      const played = scheduleSnapshotOf(ctx)
      live.engine.transport.pause()

      // Read as rendering starts: afterwards the bounce disposes its engine, which stops the voices too.
      let told: ReturnType<MockOfflineAudioContext['scheduleSnapshot']> | undefined
      render = (offlineCtx) => {
        told = offlineCtx.scheduleSnapshot()
        return blip(offlineCtx)
      }
      await bounce(live, { devices, createContext })
      expect(told?.sources).toHaveLength(3)
      expect(told?.sources).toEqual(played.sources)
      // A live strip approaches its level from the first moment, and a render's starts there.
      const set = played.params.map((param) => ({
        ...param,
        events: param.events.map((event) =>
          event.method === 'setTargetAtTime' && event.args[1] === 0 ? { method: 'setValueAtTime', args: event.args.slice(0, 2) } : event,
        ),
      }))
      expect(told?.params).toEqual(set)
    } finally {
      configureMocks({})
      vi.useRealTimers()
    }
  })

  it('is the same every time', async () => {
    const { live } = await build()
    await arrange(live)
    await bounce(live, { devices, createContext })
    await bounce(live, { devices, createContext })
    expect(offline[0].scheduleSnapshot().sources).toHaveLength(3)
    expect(offline[0].scheduleSnapshot()).toEqual(offline[1].scheduleSnapshot())
  })

  it('carries the mixer over, set from the first frame instead of ramped', async () => {
    const { live } = await build()
    await arrange(live)
    live.setMasterGain(0.5)
    live.setReverbParam('decay', 0.9)
    live.clips.strip.setPan(0.25)
    const [seven, nine] = live.brushTracks()
    seven.track.strip.setLevel(0.4)
    nine.track.strip.setSolo(true)

    // The render's engine is disposed with the bounce, so read it while it is built.
    const result = await bounce(live, { devices, createContext })
    expect(result.arrangementSec).toBe(4)
    const [ctx] = offline
    // Master fader: the first gain, created at the captured level. Its document asks for that level, and nothing else does.
    expect(ctx.gains[0].gain.value).toBe(0.5)
    expect(ctx.gains[0].gain.events.map((event) => event.args[0])).toEqual([0.5])
    // The plate is made for the file with the master's other effects, after the two instrument cores. It
    // starts on the captured values (processor options), not on a message.
    expect(ctx.workletNodes.map((node) => node.name)).toEqual([
      'ambient-instrument',
      'ambient-instrument',
      'live-mix-wasm-device',
    ])
    const plate = ctx.workletNodes[2]
    const options = plate.options?.processorOptions as { params: [number, number][] }
    expect(options.params).toContainEqual([expect.any(Number), 0.9])
    // Nothing is sent to it but the word to let go when the render is done.
    expect(posted(plate)).toEqual([])
    // Every strip setting is one event at time zero with no time constant.
    const settings = [...ctx.gains, ...ctx.panners].flatMap((node) =>
      ('pan' in node ? node.pan : node.gain).events.filter(
        (event) => event.method === 'setTargetAtTime' && event.args[2] === 0,
      ),
    )
    expect(settings.map((event) => event.args)).toEqual(
      expect.arrayContaining([
        [0.4, 0, 0],
        [0.25, 0, 0],
        // The solo on the second sound closes the first one's gate.
        [0, 0, 0],
      ]),
    )
    expect(settings.every((event) => event.args[1] === 0)).toBe(true)
  })

  it('leaves the live engine as it was', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const before = scheduleSnapshotOf(ctx)
    const nodes = ctx.gains.length
    await bounce(live, { devices, createContext })
    expect(scheduleSnapshotOf(ctx)).toEqual(before)
    expect(ctx.gains).toHaveLength(nodes)
    expect(live.brushTracks().map((brush) => brush.track.clips.all().length)).toEqual([2, 1])
    expect(live.sample(7)).toBeDefined()
  })

  it('rebuilds each chain’s effects with their settings', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const context = asAudioContext(ctx)
    brush(live, 7).track.strip.addInsert(
      await live.engine.devices.create('filter', context, { params: { frequency: 400, q: 2 } }),
    )
    const bypassed = await live.engine.devices.create('delay', context)
    bypassed.bypass = true
    live.engine.master.addInsert(bypassed)

    await bounce(live, { devices, createContext })
    const [rendered] = offline
    expect(rendered.filters).toHaveLength(1)
    expect(rendered.filters[0].frequency.value).toBe(400)
    // A low-pass: the node reads its Q in decibels, and the device hands it the knob's ratio as that.
    expect(rendered.filters[0].Q.value).toBeCloseTo(cutQDb(2), 6)
    // Set outright when the device is made, so nothing glides in at the start.
    expect(rendered.filters[0].frequency.events).toEqual([])
    // The bypassed delay is not rebuilt.
    expect(rendered.delays).toHaveLength(0)
  })

  it('puts the vibe’s medium and the Tone filter of the file where they stand in the piece: right behind the plate, and first on a master without one', async () => {
    const { live } = await build()
    await arrange(live)
    await edit(live, { type: 'device.setParams', device: MASTER_REVERB, params: { decay: 0.9 } })

    // A new piece. The render starts with nothing of its own on the master but the two stages.
    expect(masterOrder(live)).toEqual([MASTER_REVERB_DEVICE, 'vibe', 'tone', MASTER_LIMITER])
    const bare = await renderEngine(live, captureMix(live))
    expect(masterOrder(bare)).toEqual(['vibe', 'tone'])
    bare.dispose()
    let file = await renderedMaster(live)
    expect(file.order).toEqual([MASTER_REVERB_DEVICE, 'vibe', 'tone', MASTER_LIMITER])
    // The plate there is the one made for the file from the captured one, on its knobs.
    expect(file.mix.masterStagesAt).toBe(1)
    expect(file.inserts[0]).toBe(file.made[0])
    expect(file.made[0].getParam('decay')).toBe(0.9)
    // A mix that does not say where the stages stand has them first, as one with no plate does.
    const unsaid: MixState = { ...file.mix, masterStagesAt: undefined }
    expect((await renderedMaster(live, unsaid)).order).toEqual(['vibe', 'tone', MASTER_REVERB_DEVICE, MASTER_LIMITER])

    // An effect in front of the plate: the stages are still right behind the plate.
    await edit(live, {
      type: 'device.add',
      owner: 'master',
      device: { id: 'before', deviceId: 'utility', params: {}, bypass: false },
      index: 0,
    })
    expect(masterOrder(live)).toEqual(['utility', MASTER_REVERB_DEVICE, 'vibe', 'tone', MASTER_LIMITER])
    file = await renderedMaster(live)
    expect(file.order).toEqual(['utility', MASTER_REVERB_DEVICE, 'vibe', 'tone', MASTER_LIMITER])
    expect(file.mix.masterStagesAt).toBe(2)
    expect(file.inserts[1]).toBe(file.made[1])
    expect(file.made[1].getParam('decay')).toBe(0.9)

    // A plate that is switched off is not made for the file: the stages stand where it would be.
    await edit(live, { type: 'device.bypass', device: MASTER_REVERB, bypass: true })
    expect(masterOrder(live)).toEqual(['utility', MASTER_REVERB_DEVICE, 'vibe', 'tone', MASTER_LIMITER])
    expect((await renderedMaster(live)).order).toEqual(['utility', 'vibe', 'tone', MASTER_LIMITER])

    // A master without a plate: the stages are first, in the piece and in the file.
    await edit(live, { type: 'device.remove', id: MASTER_REVERB })
    expect(masterOrder(live)).toEqual(['vibe', 'tone', 'utility', MASTER_LIMITER])
    file = await renderedMaster(live)
    expect(file.order).toEqual(['vibe', 'tone', 'utility', MASTER_LIMITER])
    expect(file.mix.masterStagesAt).toBe(0)
  })

  it('leaves the vibe’s medium and the Tone filter of the file in front of the limiter when the plate is behind it, as they stand in the piece', async () => {
    const { live } = await build()
    await arrange(live)
    await edit(live, { type: 'device.setParams', device: MASTER_REVERB, params: { decay: 0.9 } })

    // The plate moved behind the limiter. The stages do not follow it there (`master-stages.ts`): they are
    // first on the master, and none of its effects comes before the medium. That is read off the graph,
    // and not by where the plate is.
    await edit(live, { type: 'device.move', id: MASTER_REVERB, index: 1 })
    expect(masterOrder(live)).toEqual(['vibe', 'tone', MASTER_LIMITER, MASTER_REVERB_DEVICE])
    let file = await renderedMaster(live)
    expect(file.mix.masterEffects).toEqual([LIMITER_STATE, { ...PLATE_STATE, params: { ...PLATE_DEFAULTS, decay: 0.9 } }])
    expect(file.mix.masterStagesAt).toBe(0)
    expect(file.order).toEqual(['vibe', 'tone', MASTER_LIMITER, MASTER_REVERB_DEVICE])
    // The plate of the file is the one made from the captured one, last on its master.
    expect(file.inserts[3]).toBe(file.made[1])
    expect(file.made[1].getParam('decay')).toBe(0.9)

    // An effect in front of the limiter is in front of the stages, in the piece and in the file.
    await edit(live, {
      type: 'device.add',
      owner: 'master',
      device: { id: 'before', deviceId: 'utility', params: {}, bypass: false },
      index: 0,
    })
    expect(masterOrder(live)).toEqual(['utility', 'vibe', 'tone', MASTER_LIMITER, MASTER_REVERB_DEVICE])
    file = await renderedMaster(live)
    expect(file.mix.masterStagesAt).toBe(1)
    expect(file.order).toEqual(['utility', 'vibe', 'tone', MASTER_LIMITER, MASTER_REVERB_DEVICE])

    // Switched off, it does not go across and is not counted: the stages are first in the file.
    await edit(live, { type: 'device.bypass', device: 'before', bypass: true })
    expect(masterOrder(live)).toEqual(['utility', 'vibe', 'tone', MASTER_LIMITER, MASTER_REVERB_DEVICE])
    file = await renderedMaster(live)
    expect(file.mix.masterStagesAt).toBe(0)
    expect(file.order).toEqual(['vibe', 'tone', MASTER_LIMITER, MASTER_REVERB_DEVICE])

    // One between the limiter and the plate is behind the stages with them.
    await edit(
      live,
      { type: 'device.bypass', device: 'before', bypass: false },
      { type: 'device.move', id: 'before', index: 1 },
    )
    expect(masterOrder(live)).toEqual(['vibe', 'tone', MASTER_LIMITER, 'utility', MASTER_REVERB_DEVICE])
    file = await renderedMaster(live)
    expect(file.mix.masterStagesAt).toBe(0)
    expect(file.order).toEqual(['vibe', 'tone', MASTER_LIMITER, 'utility', MASTER_REVERB_DEVICE])

    // A limiter that is switched off does not go across. The stages stay where they stood in front of it.
    await edit(live, { type: 'device.bypass', device: LIMITER, bypass: true })
    expect(masterOrder(live)).toEqual(['vibe', 'tone', MASTER_LIMITER, 'utility', MASTER_REVERB_DEVICE])
    file = await renderedMaster(live)
    expect(file.mix.masterStagesAt).toBe(0)
    expect(file.order).toEqual(['vibe', 'tone', 'utility', MASTER_REVERB_DEVICE])

    // The plate moved back to the head of the chain: the stages are right behind it again, in both.
    await edit(
      live,
      { type: 'device.bypass', device: LIMITER, bypass: false },
      { type: 'device.move', id: MASTER_REVERB, index: 0 },
    )
    expect(masterOrder(live)).toEqual([MASTER_REVERB_DEVICE, 'vibe', 'tone', MASTER_LIMITER, 'utility'])
    file = await renderedMaster(live)
    expect(file.mix.masterStagesAt).toBe(1)
    expect(file.order).toEqual([MASTER_REVERB_DEVICE, 'vibe', 'tone', MASTER_LIMITER, 'utility'])
  })

  // A render's context never runs again, and a device that is not disposed
  // keeps its memory for as long as the page lives: a browser has room for
  // about 120 of them, and the twentieth export on one page came out silent.
  it('disposes every device it made when the file is done, and none of the piece’s', async () => {
    const { ctx: page, live, limiters } = await build()
    await arrange(live)
    await withoutAutoGain(live)
    await bounce(live, { devices, createContext })

    const [ctx] = offline
    // The render's two instrument cores and its plate: each is told to let go, last of all.
    expect(ctx.workletNodes.map((node) => node.name).sort()).toEqual([
      'ambient-instrument',
      'ambient-instrument',
      'live-mix-wasm-device',
    ])
    for (const node of ctx.workletNodes) expect(allPosted(node).at(-1)).toEqual({ type: 'dispose' })
    // The master's limiter is put on the render's strip by hand, as its plate is, and no strip disposes its inserts.
    expect(limiters).toHaveLength(2)
    expect(limiters[1].disposed).toBe(true)

    // The piece plays on with its own.
    expect(limiters[0].disposed).toBe(false)
    for (const node of page.workletNodes) {
      expect(allPosted(node).map((message) => message.type)).not.toContain('dispose')
    }
  })

  it('disposes what it made when the render cannot be built', async () => {
    const { ctx, live, limiters } = await build()
    await arrange(live)
    const node = asAudioContext(ctx).createGain()
    // The plate and the limiter are made for the file before this one is refused.
    live.engine.master.addInsert({
      id: 'hosted-plugin',
      input: node,
      output: node,
      params: {},
      setParam: () => {},
      getParam: () => 0,
      bypass: false,
      latencySec: 0,
      dispose: () => node.disconnect(),
    })
    await expect(bounce(live, { devices, createContext })).rejects.toThrow(/hosted-plugin/)
    expect(offline[0].workletNodes.map((made) => made.name)).toContain('live-mix-wasm-device')
    for (const made of offline[0].workletNodes) {
      expect(allPosted(made).at(-1)).toEqual({ type: 'dispose' })
    }
    expect(limiters.slice(1).every((limiter) => limiter.disposed)).toBe(true)
    expect(limiters[0].disposed).toBe(false)
  })

  it('disposes the effects of a chain whose next one could not be made for the file', async () => {
    const { ctx, live, limiters } = await build()
    await arrange(live)
    const id = 'reluctant'
    const node = asAudioContext(ctx).createGain()
    // After the limiter in the master's chain: it plays in the piece, and its module does not load a second time.
    live.engine.master.addInsert({
      id,
      input: node,
      output: node,
      params: {},
      setParam: () => {},
      getParam: () => 0,
      bypass: false,
      latencySec: 0,
      dispose: () => node.disconnect(),
    })
    live.engine.devices.register(
      {
        id,
        name: 'Reluctant',
        kind: 'wasm',
        category: 'dynamics',
        version: 1,
        params: {},
        dynamicParams: true,
        create: () => Promise.reject(new Error('Its module did not load.')),
      },
      { replace: true },
    )
    await expect(bounce(live, { devices, createContext })).rejects.toThrow('Its module did not load.')
    // The limiter was made for the file before that: it is not left behind.
    expect(limiters).toHaveLength(2)
    expect(limiters[1].disposed).toBe(true)
    expect(limiters[0].disposed).toBe(false)
  })

  it('refuses an effect it cannot make again', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const node = asAudioContext(ctx).createGain()
    live.engine.master.addInsert({
      id: 'hosted-plugin',
      input: node,
      output: node,
      params: {},
      setParam: () => {},
      getParam: () => 0,
      bypass: false,
      latencySec: 0,
      dispose: () => node.disconnect(),
    })
    await expect(bounce(live, { devices, createContext })).rejects.toThrow(/hosted-plugin/)
  })

  it('leaves the stand-in for a plug-in that is not there out, like a bypassed effect', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    live.engine.master.addInsert(
      new MissingNativeDevice(asAudioContext(ctx), 'native:VST3-Gone-1-2', { p7: 0.3 }),
    )
    expect(captureMix(live).masterEffects).toEqual([PLATE_STATE, LIMITER_STATE])
    await expect(bounce(live, { devices, createContext })).resolves.toBeDefined()
  })

  it('renders through a limiter without auto gain as it stands: one, on its settings, and none when it is off', async () => {
    const { live, limiters } = await build()
    await arrange(live)
    expect(limiters).toHaveLength(1)
    live.document.apply({ type: 'device.setParams', device: LIMITER, params: { ceiling: -3 } })
    await withoutAutoGain(live)

    const result = await renderBounce(live, { devices, createContext })
    // The render's own, and only one: the one a new piece starts with is not a second.
    expect(limiters).toHaveLength(2)
    expect(limiters[1].device.getParam('ceiling')).toBe(-3)
    expect(limiters[1].device.getParam('gain')).toBe(0)
    expect(limiters[0].disposed).toBe(false)
    // In the mix, as it plays: nothing is run over the file afterwards.
    expect(wholeFile.runs).toEqual([])
    expect(result.autoGainDb).toBeNull()

    live.document.apply({ type: 'device.bypass', device: LIMITER, bypass: true })
    await live.whenRendered()
    // The plate is all that is left on the master.
    expect(captureMix(live).masterEffects).toEqual([PLATE_STATE])
    expect((await renderBounce(live, { devices, createContext })).autoGainDb).toBeNull()
    expect(limiters).toHaveLength(2)
    expect(wholeFile.runs).toEqual([])
  })

  it('runs a limiter with auto gain over the finished render, and leaves it out of the mix', async () => {
    const { live, limiters } = await build()
    await arrange(live)
    live.document.apply({ type: 'device.setParams', device: LIMITER, params: { ceiling: -2 } })
    await live.whenRendered()
    wholeFile.gain = 2

    const result = await renderBounce(live, { devices, createContext })
    // The render made no limiter of its own: the piece's is the only one there is.
    expect(limiters).toHaveLength(1)
    // It was handed the whole render, tail and all, with the limiter's settings as they stand.
    expect(wholeFile.runs).toEqual([
      { frames: offline[0].length, channels: 2, params: { ...LIMITER_STATE.params, ceiling: -2 } },
    ])
    expect(result.audio.channels[0].length).toBeLessThan(offline[0].length)
    // The file is what came back: the second of sound at 0.25, turned up by the one gain.
    expect(result.autoGainDb).toBeCloseTo(6.02, 2)
    expect(result.peak).toBeCloseTo(0.5, 6)
    expect(result.audio.channels[0][0]).toBeCloseTo(0.5, 6)
    // The piece itself is as it was.
    expect(captureMix(live).masterEffects).toEqual([
      PLATE_STATE,
      { ...LIMITER_STATE, params: { ...LIMITER_STATE.params, ceiling: -2 } },
    ])
  })

  it('holds the whole-file limiter to a lower ceiling when the render is asked to, and never raises one', async () => {
    const { live } = await build()
    await arrange(live)
    // A new piece's limiter rests at -0.3 dB; a render that will be an MP3 asks for -1.
    await renderBounce(live, { devices, createContext, ceilingDb: -1 })
    expect(wholeFile.runs.map((run) => run.params)).toEqual([{ ...LIMITER_STATE.params, ceiling: -1 }])
    // The piece's own limiter is as it was.
    expect(captureMix(live).masterEffects).toEqual([PLATE_STATE, LIMITER_STATE])

    // A ceiling already under it stays where it is.
    live.document.apply({ type: 'device.setParams', device: LIMITER, params: { ceiling: -3 } })
    await live.whenRendered()
    wholeFile.runs = []
    await renderBounce(live, { devices, createContext, ceilingDb: -1 })
    expect(wholeFile.runs.map((run) => run.params.ceiling)).toEqual([-3])
  })

  it('leaves a limiter that stays in the mix at its own ceiling, whatever the render is asked', async () => {
    const { live, limiters } = await build()
    await arrange(live)
    await withoutAutoGain(live)
    await renderBounce(live, { devices, createContext, ceilingDb: -1 })
    expect(wholeFile.runs).toEqual([])
    expect(limiters[1].device.getParam('ceiling')).toBe(LIMITER_STATE.params.ceiling)
  })

  it('hands the whole-file limiter a loop with its lead-in, before the file is cut out of it', async () => {
    const { live } = await build()
    await arrange(live)
    render = (ctx) => rendered(ctx, () => 0.25)
    const result = await renderBounce(live, { devices, createContext, shape: 'loop' })
    expect(wholeFile.runs).toHaveLength(1)
    expect(wholeFile.runs[0].frames).toBe(offline[0].length)
    expect(result.audio.channels[0].length).toBe(LOOP_LENGTH_SEC * SAMPLE_RATE)
    expect(wholeFile.runs[0].frames).toBe(2 * LOOP_LENGTH_SEC * SAMPLE_RATE)
    expect(result.autoGainDb).toBe(0)
  })

  it('keeps a limiter with auto gain in the mix when something on the master comes after it', async () => {
    const { live, limiters } = await build()
    await arrange(live)
    // At the end of the master's chain, where only a deliberate move puts an effect.
    await edit(live, {
      type: 'device.add',
      owner: 'master',
      device: { id: 'after', deviceId: 'utility', params: {}, bypass: false },
    })
    const captured = captureMix(live).masterEffects
    expect(captured.map((device) => device.id)).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER, 'utility'])
    expect(wholeFileLimiter(captured)).toBeNull()

    const result = await renderBounce(live, { devices, createContext })
    expect(wholeFile.runs).toEqual([])
    expect(result.autoGainDb).toBeNull()
    expect(limiters).toHaveLength(2)
    expect(limiters[1].device.getParam('autoGain')).toBe(12)
  })

  it('knows the limiter a render runs over the whole file: last on the master, its auto gain on', () => {
    const eq = { id: 'ambient-eq', params: { lowCut: 30 } }
    expect(wholeFileLimiter([eq, LIMITER_STATE])).toBe(LIMITER_STATE)
    expect(wholeFileLimiter([LIMITER_STATE, eq])).toBeNull()
    expect(wholeFileLimiter([])).toBeNull()
    // An older piece's limiter: no auto gain in what it saved, or auto gain at 0.
    expect(wholeFileLimiter([{ id: MASTER_LIMITER, params: { ceiling: -1, gain: 0, release: 1.5, ride: 1 } }])).toBeNull()
    expect(wholeFileLimiter([{ ...LIMITER_STATE, params: { ...LIMITER_STATE.params, autoGain: 0 } }])).toBeNull()
  })

  it('stops when a plug-in that is playing does not load for the file', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const id = 'native:VST3-Fickle-3-4'
    const node = asAudioContext(ctx).createGain()
    live.engine.master.addInsert({
      id,
      input: node,
      output: node,
      params: {},
      setParam: () => {},
      getParam: () => 0,
      bypass: false,
      latencySec: 0,
      dispose: () => node.disconnect(),
    })
    // What the library hands back when the host cannot load an effect: a stand-in that says why.
    live.engine.devices.register(
      {
        id,
        name: 'Fickle',
        kind: 'native',
        category: 'plugin',
        version: 1,
        params: {},
        dynamicParams: true,
        create: (context, options) =>
          new MissingNativeDevice(context, id, options.params, 'Fickle did not load: its file is gone.'),
      },
      { replace: true },
    )
    await expect(bounce(live, { devices, createContext })).rejects.toThrow(
      'The export stopped: Fickle did not load: its file is gone. Its sound passes through unchanged and its settings are kept.',
    )
  })

  it('starts a hosted plug-in in the file on the state it holds, not only on its knobs', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const host = new FakePluginHost()
    const client = await NativeHostClient.connect(FAKE_HOST_ADDRESS, {
      createSocket: host.createSocket,
    })
    const hosted = await NativeDevice.create(asAudioContext(ctx), client, FAKE_REVERB.id, {
      processorUrl: 'https://app.example/worklets/native-bridge.js',
      pumpUrl: 'https://app.example/worklets/native-pump.js',
      createNode: mockNodeFactory,
      createWorker: () => ({ onmessage: null, postMessage: () => {}, terminate: () => {} }),
      params: { p7: 0.3 },
    })
    live.engine.master.addInsert(hosted)
    expect([...(await capturePluginStates(live)).values()]).toEqual(['c3RhdGU='])

    // The file's copy is made through the registry; this one records what it was asked for.
    const asked: Record<string, unknown>[] = []
    live.engine.devices.register(
      {
        id: hosted.id,
        name: 'Fake Verb',
        kind: 'native',
        category: 'plugin',
        version: 1,
        params: {},
        dynamicParams: true,
        create: (context, options) => {
          asked.push({ ...options })
          const node = context.createGain()
          return {
            id: hosted.id,
            input: node,
            output: node,
            params: {},
            setParam: () => {},
            getParam: () => 0,
            bypass: false,
            latencySec: 0,
            dispose: () => node.disconnect(),
          }
        },
      },
      { replace: true },
    )
    await bounce(live, { devices, createContext })
    expect(asked).toHaveLength(1)
    expect(asked[0].state).toBe('c3RhdGU=')
    expect(asked[0].params).toMatchObject({ p7: 0.3 })
    hosted.dispose()
    client.close()
  })

  it('has nothing to render on an empty field, and waits for a sound that is still decoding', async () => {
    const { live } = await build()
    await expect(bounce(live, { devices, createContext })).rejects.toThrow(/paint a stroke/)
    await paint(live, clip('a', 7))
    await expect(bounce(live, { devices, createContext })).rejects.toThrow(/still loading/)
    expect(offline).toHaveLength(0)
  })

  it('leaves a sound that is known to be gone silent, as it is live, and still waits for one that is on its way', async () => {
    const { live } = await build()
    await live.loadSample(9, new ArrayBuffer(4))
    // Sound 7 has a stroke and no audio: a take this browser no longer keeps, say.
    await paint(live, clip('a', 7), clip('b', 9, 1))
    // Told nothing of it, the render takes it to be loading.
    await expect(bounce(live, { devices, createContext })).rejects.toThrow(/still loading/)
    expect(offline).toHaveLength(0)

    const gone = (sampleId: number) => sampleId === 7
    const result = await bounce(live, { devices, createContext, gone })
    expect(result.silent).toEqual([7])
    // Only the sound with audio is played. The silent stroke is still on the timeline: the file is no shorter for it.
    const [ctx] = offline
    expect(ctx.sources.map((source) => source.startCalls.calls[0]?.[0])).toEqual([1])
    expect(result.arrangementSec).toBe(3)
    // A piece with nothing in it to be silent says so with an empty list.
    await edit(live, { type: 'clip.remove', track: brushTrackName(7), id: 'a' })
    expect((await bounce(live, { devices, createContext, gone })).silent).toEqual([])

    // A second sound without audio, which nobody knows to be gone, is on its way.
    await paint(live, clip('a', 7), clip('c', 11, 2))
    await expect(bounce(live, { devices, createContext, gone })).rejects.toThrow(/still loading/)
    expect(offline).toHaveLength(2)
  })

  it('writes a 24-bit WAV that ends where the tail does', async () => {
    const { live } = await build()
    await arrange(live)
    // Full level for the 4 s of strokes, then a tail that is gone 3 s later.
    const strokes = 4 * SAMPLE_RATE
    const tail = 3 * SAMPLE_RATE
    render = (ctx) =>
      rendered(ctx, (frame) =>
        frame < strokes ? 0.5 : frame < strokes + tail ? 0.5 * (1 - (frame - strokes) / tail) : 0,
      )

    const result = await bounce(live, { devices, createContext })
    expect(result.arrangementSec).toBe(4)
    // 7 s of sound plus the quarter-second margin, give or take the last frames under the floor.
    expect(result.durationSec).toBeGreaterThan(7.2)
    expect(result.durationSec).toBeLessThanOrEqual(7.25)
    expect(result.peak).toBeCloseTo(0.5, 6)

    const info = readWavInfo(result.wav)
    expect(info).toMatchObject({ sampleRate: SAMPLE_RATE, channelCount: 2, bitDepth: 24 })
    const decoded = decodeWav(result.wav)
    expect(decoded.channels[0]).toHaveLength(result.audio.channels[0].length)
    expect(decoded.channels[0][SAMPLE_RATE]).toBeCloseTo(0.5, 5)
  })

  it('ends with the sound when the last stroke is silent, and has no file for a silent mix', async () => {
    const { live } = await build()
    await arrange(live)
    // The strokes run to 4 s; only the first second sounds.
    const short = await bounce(live, { devices, createContext })
    expect(short.arrangementSec).toBe(4)
    expect(short.durationSec).toBe(1.25)

    render = (ctx) => rendered(ctx, () => 0)
    await expect(bounce(live, { devices, createContext })).rejects.toThrow(/silent or muted/)
  })

  it('keeps the master at its default when the fader was never moved', async () => {
    const { live } = await build()
    await arrange(live)
    await bounce(live, { devices, createContext })
    expect(offline[0].gains[0].gain.value).toBe(DEFAULT_MASTER_GAIN)
  })
})

/** A registry instrument made on whichever context asks: a gain node that records what it is told. */
function registerPad(live: LiveEngine, id = 'pad') {
  const made: {
    context: BaseAudioContext
    params: Record<string, number>
    notes: string[]
    loadSample: ReturnType<typeof vi.fn>
    dispose: ReturnType<typeof vi.fn>
  }[] = []
  const spec = { id: 0, name: 'Volume', min: 0, max: 1, default: 1, taper: 'linear', unit: '' } as const
  // The registry is the library's shared one: an earlier test's pad is still in it.
  if (live.engine.devices.has(id)) live.engine.devices.unregister(id)
  live.engine.devices.register({
    id,
    name: id,
    kind: 'wasm',
    category: 'instrument',
    version: 1,
    params: { volume: spec },
    create: async (context, options) => {
      const node = context.createGain()
      const params: Record<string, number> = { volume: 1, ...options.params }
      const record = { context, params, notes: [] as string[], loadSample: vi.fn(), dispose: vi.fn() }
      made.push(record)
      return {
        id,
        input: node,
        output: node,
        params: { volume: spec },
        setParam: (name: string, value: number) => {
          params[name] = value
        },
        getParam: (name: string) => params[name],
        bypass: false,
        latencySec: 0,
        dispose: record.dispose,
        noteOn: (noteId: number, frequency: number, gain: number) =>
          record.notes.push(`on ${noteId} ${frequency.toFixed(1)} ${gain}`),
        noteOff: (noteId: number) => record.notes.push(`off ${noteId}`),
        loadSample: record.loadSample,
      }
    },
  })
  return made
}

const allPosted = (node: { port: { posted: { calls: unknown[][] } } }) =>
  node.port.posted.calls.map((call) => call[0] as { type: string })
/** The notes a node was sent, without the `sync` that follows each group and the `dispose` that ends the render. */
const posted = (node: { port: { posted: { calls: unknown[][] } } }) =>
  allPosted(node).filter((message) => message.type !== 'sync' && message.type !== 'dispose')

describe('a bounce of strokes that play variants of their sound', () => {
  // A variant's sample id, as `factory-sounds.ts` makes them: far above every sound's own.
  const VARIANT = 1_000_000_070_001_237

  /** Sound 7 with one stroke as it is listed and one that names a variant of it. */
  async function varied(live: LiveEngine, withAudio = true): Promise<void> {
    await live.loadSample(7, new ArrayBuffer(4))
    if (withAudio) await live.loadSample(VARIANT, new ArrayBuffer(4))
    await paint(live, clip('a', 7, 0))
    await edit(
      live,
      { type: 'source.add', source: { id: String(VARIANT) } },
      { type: 'clip.add', track: brushTrackName(7), clip: clip('v', 7, 2, { sourceId: String(VARIANT) }) },
    )
  }

  it('captures a variant with its audio, beside the sound whose track its stroke is on', async () => {
    const { live } = await build()
    await varied(live)
    const [seven] = captureMix(live).brushes
    expect(seven.sampleId).toBe(7)
    expect(seven.clips.map((played) => [played.id, played.sourceId])).toEqual([
      ['a', '7'],
      ['v', String(VARIANT)],
    ])
    expect(seven.variants).toEqual([{ sampleId: VARIANT, buffer: live.sample(VARIANT)?.buffer }])
    expect(seven.buffer).toBe(live.sample(7)?.buffer)
  })

  it('plays each stroke from its own audio in the file', async () => {
    const { live } = await build()
    await varied(live)
    await bounce(live, { devices, createContext })
    const played = offline[0].sources
      .map((source) => ({ at: source.startCalls.calls[0]?.[0] as number, buffer: source.buffer }))
      .sort((a, b) => a.at - b.at)
    expect(played.map((each) => each.at)).toEqual([0, 2])
    expect(played[0].buffer).toBe(live.sample(7)?.buffer)
    expect(played[1].buffer).toBe(live.sample(VARIANT)?.buffer)
  })

  it('plays the sound as it is listed where a variant has no audio and none is coming: no stroke of the file is silent for it', async () => {
    const { live } = await build()
    await varied(live, false)
    const [seven] = captureMix(live).brushes
    expect(seven.clips.map((played) => played.sourceId)).toEqual(['7', '7'])
    expect(seven.variants).toBeUndefined()
    // The variant the stroke names is kept beside it, for whoever knows whether it is on its way.
    expect(seven.missing).toEqual([VARIANT])
    expect(undecodedVariants(captureMix(live))).toEqual([VARIANT])
    // Told nothing of it, or that another sound is loading, the render takes it to be one that will not come.
    await bounce(live, { devices, createContext, loading: (sampleId) => sampleId === 7 })
    expect(offline[0].sources.map((source) => source.startCalls.calls[0]?.[0] as number).sort()).toEqual([0, 2])
  })

  it('waits for a variant that is on its way, as it waits for a sound: the file is not made with the sound as listed in its place', async () => {
    const { live } = await build()
    await varied(live, false)
    const loading = (sampleId: number) => sampleId === VARIANT
    await expect(bounce(live, { devices, createContext, loading })).rejects.toThrow(/still loading/)
    expect(offline).toHaveLength(0)

    // It has arrived: nothing is missing, and the stroke plays its own audio.
    await live.loadSample(VARIANT, new ArrayBuffer(4))
    expect(captureMix(live).brushes[0].missing).toBeUndefined()
    expect(undecodedVariants(captureMix(live))).toEqual([])
    await bounce(live, { devices, createContext, loading })
    const played = offline[0].sources
      .map((source) => ({ at: source.startCalls.calls[0]?.[0] as number, buffer: source.buffer }))
      .sort((a, b) => a.at - b.at)
    expect(played.map((each) => each.buffer)).toEqual([live.sample(7)?.buffer, live.sample(VARIANT)?.buffer])
  })

  it('does not wait for the variant of a sound that has no stroke left', async () => {
    const { live } = await build()
    await varied(live, false)
    await live.loadSample(9, new ArrayBuffer(4))
    await paint(live, clip('b', 9, 1))
    await edit(
      live,
      { type: 'clip.remove', track: brushTrackName(7), id: 'a' },
      { type: 'clip.remove', track: brushTrackName(7), id: 'v' },
    )
    expect(undecodedVariants(captureMix(live))).toEqual([])
    await bounce(live, { devices, createContext, loading: (sampleId) => sampleId === VARIANT })
    expect(offline).toHaveLength(1)
  })

  it('reads the variants off the strokes alone', () => {
    const audio = {} as AudioBuffer
    const { clips, variants, missing } = playedVariants(
      7,
      [clip('a', 7), clip('b', 7, 2, { sourceId: '900' }), clip('c', 7, 4, { sourceId: '900' }), clip('d', 7, 6, { sourceId: '901' })],
      (sampleId) => (sampleId === 900 ? audio : null),
    )
    expect(clips.map((played) => played.sourceId)).toEqual(['7', '900', '900', '7'])
    expect(variants).toEqual([{ sampleId: 900, buffer: audio }])
    // The one that had no audio, once however many strokes name it.
    expect(missing).toEqual([901])
    expect(playedVariants(7, [clip('a', 7)], () => null).missing).toEqual([])
  })
})

describe('a bounce of a stroke that takes chords in turn', () => {
  /** A sound of the bank, since only a factory sound has chords to take: one that can be put on two besides its own. */
  function bankSound() {
    const sound = FACTORY_SAMPLES.find((sample) => chordChoices(sample.id).length >= 3)
    if (!sound) throw new Error('no sound of the bank has three chords to choose from')
    return sound
  }
  const PAD = bankSound()
  // Those two, as steps along the key from the sound's own chord.
  const [NEAR, FAR] = chordChoices(PAD.id).filter((step) => step !== 0)

  /** A stroke of it on these chords, each for `every` passes, as the field keeps one. */
  const stroke = (steps: readonly number[], every = 1): SampleRegion => ({
    ...createSampleRegion({ id: 'pad', sampleId: PAD.id, name: PAD.name, url: PAD.url, startSec: 0, durationSec: 2 }),
    chords: { steps, every },
  })

  /**
   * Lays the stroke down as the page holds it: its clip on the sound's track,
   * and a source for the audio of each chord. The chords in `notYet` have no
   * audio so far. Answers the audio of each chord, in the stroke's order.
   */
  async function chorded(live: LiveEngine, pad: SampleRegion, notYet: readonly number[] = []): Promise<number[]> {
    const audio = strokeAudioIds(pad)
    await live.loadSample(PAD.id, new ArrayBuffer(4))
    await edit(live, ...soundOps(live.document.score, { sampleId: PAD.id, name: PAD.name }))
    for (const id of new Set(audio)) {
      // The sound's own chord is the sound as it is listed, which has its source.
      if (id === PAD.id) continue
      if (!notYet.includes(id)) await live.loadSample(id, new ArrayBuffer(4))
      await edit(live, { type: 'source.add', source: { id: String(id) } })
    }
    await edit(live, { type: 'clip.add', track: brushTrackName(PAD.id), clip: regionToClip(pad) })
    return audio
  }

  /** The audio the engine holds for each of these, which no two share. */
  function buffersOf(live: LiveEngine, sampleIds: readonly number[]) {
    const buffers = sampleIds.map((sampleId) => live.sample(sampleId)?.buffer)
    expect(buffers.every((buffer) => buffer !== undefined)).toBe(true)
    expect(new Set(buffers).size).toBe(sampleIds.length)
    return buffers
  }

  /** What a render played, in the order it started: when, and which of `sampleIds` it was the audio of. */
  function playedIn(ctx: MockOfflineAudioContext, live: LiveEngine, sampleIds: readonly number[]) {
    const buffers = buffersOf(live, sampleIds)
    return ctx.sources
      .map((source) => ({ at: source.startCalls.calls[0]?.[0] as number, buffer: source.buffer }))
      .sort((a, b) => a.at - b.at)
      .map(({ at, buffer }) => [at, sampleIds[buffers.findIndex((each) => each === buffer)]])
  }

  it('captures the audio of every chord the stroke takes in turn, beside the sound itself', async () => {
    const { live } = await build()
    const [own, near, far] = await chorded(live, stroke([0, NEAR, FAR], 2))
    // Three chords are three sounds, and the sound's own chord is the sound as it is listed.
    expect(own).toBe(PAD.id)
    const [sound, onNear, onFar] = buffersOf(live, [own, near, far])
    const [pad, ...others] = captureMix(live).brushes
    expect(others).toEqual([])
    expect(pad.sampleId).toBe(PAD.id)
    expect(pad.buffer).toBe(sound)
    // The stroke as it was laid: on its first chord, and the three in turn, two passes each.
    expect(pad.clips.map((played) => [played.id, played.sourceId, played.turns])).toEqual([
      ['pad', String(own), { sourceIds: [String(own), String(near), String(far)], every: 2 }],
    ])
    expect(pad.variants?.map((variant) => variant.sampleId)).toEqual([near, far])
    expect(pad.variants?.[0].buffer).toBe(onNear)
    expect(pad.variants?.[1].buffer).toBe(onFar)
  })

  it('plays each pass of the file from the audio of the chord that pass is on', async () => {
    const { live } = await build()
    const [own, near] = await chorded(live, stroke([0, NEAR], 2))
    const result = await bounce(live, { devices, createContext, passes: 5 })
    expect(result.passes).toBe(5)
    // Two chords, two passes each: the fifth pass is the first chord come round.
    expect(playedIn(offline[0], live, [own, near])).toEqual([
      [0, own],
      [LOOP_LENGTH_SEC, own],
      [2 * LOOP_LENGTH_SEC, near],
      [3 * LOOP_LENGTH_SEC, near],
      [4 * LOOP_LENGTH_SEC, own],
    ])
    // One pass is the stroke on the chord it starts on.
    await bounce(live, { devices, createContext })
    expect(playedIn(offline[1], live, [own, near])).toEqual([[0, own]])
  })

  it('leads a loop of the file in on the chord of its last pass', async () => {
    const { live } = await build()
    const [own, near, far] = await chorded(live, stroke([0, NEAR, FAR]))
    // Sound all through: the part of a loop's render that is kept comes after its first second.
    render = (ctx) => rendered(ctx, () => 0.25)
    const result = await bounce(live, { devices, createContext, passes: 3, shape: 'loop' })
    expect(result.shape).toBe('loop')
    // The third pass once in front, on the third chord as it is in the file, and then the three.
    expect(playedIn(offline[0], live, [own, near, far])).toEqual([
      [0, far],
      [LOOP_LENGTH_SEC, own],
      [2 * LOOP_LENGTH_SEC, near],
      [3 * LOOP_LENGTH_SEC, far],
    ])
  })

  it('plays a stroke that starts on another chord than its sound’s from that chord’s audio', async () => {
    const { live } = await build()
    const [near, own] = await chorded(live, stroke([NEAR, 0]))
    const [pad] = captureMix(live).brushes
    expect(pad.clips.map((played) => played.sourceId)).toEqual([String(near)])
    await bounce(live, { devices, createContext, passes: 3 })
    expect(playedIn(offline[0], live, [own, near])).toEqual([
      [0, near],
      [LOOP_LENGTH_SEC, own],
      [2 * LOOP_LENGTH_SEC, near],
    ])
  })

  it('plays what the stroke starts on for a chord whose audio is not there yet: no pass of the file is silent for it', async () => {
    const { live } = await build()
    const pad = stroke([NEAR, 0, FAR])
    const [near, own, far] = strokeAudioIds(pad)
    await chorded(live, pad, [far])
    expect(live.sample(far)).toBeUndefined()
    const [captured] = captureMix(live).brushes
    // The turn of the chord that is missing is the first chord's: the stroke's start, not the sound as it is listed.
    expect(captured.clips.map((played) => [played.sourceId, played.turns])).toEqual([
      [String(near), { sourceIds: [String(near), String(own), String(near)] }],
    ])
    expect(captured.variants?.map((variant) => variant.sampleId)).toEqual([near])
    await bounce(live, { devices, createContext, passes: 3 })
    expect(playedIn(offline[0], live, [own, near])).toEqual([
      [0, near],
      [LOOP_LENGTH_SEC, own],
      [2 * LOOP_LENGTH_SEC, near],
    ])
  })

  it('plays the sound as it is listed for every chord while none has audio', async () => {
    const { live } = await build()
    const pad = stroke([NEAR, FAR], 4)
    await chorded(live, pad, strokeAudioIds(pad))
    const [captured] = captureMix(live).brushes
    expect(captured.clips.map((played) => [played.sourceId, played.turns])).toEqual([
      [String(PAD.id), { sourceIds: [String(PAD.id), String(PAD.id)], every: 4 }],
    ])
    expect(captured.variants).toBeUndefined()
    await bounce(live, { devices, createContext, passes: 2 })
    expect(playedIn(offline[0], live, [PAD.id])).toEqual([
      [0, PAD.id],
      [LOOP_LENGTH_SEC, PAD.id],
    ])
  })

  it('reads the chord audio off the strokes alone', () => {
    // Audio that is its own and nothing else's: two of these are never taken for one another.
    const first = { of: 900 } as unknown as AudioBuffer
    const second = { of: 901 } as unknown as AudioBuffer
    const asked: number[] = []
    const strokes = [
      clip('plain', 7),
      // On the sound's own chord and two others, each with its audio.
      clip('all', 7, 2, { turns: { sourceIds: ['7', '900', '901'], every: 2 } }),
      // Its second chord has no audio yet: that turn is what the stroke starts on.
      clip('one', 7, 4, { sourceId: '900', turns: { sourceIds: ['900', '902'] } }),
      // Its first chord has none: the stroke starts on the sound as it is listed, and the second keeps its own.
      clip('start', 7, 6, { sourceId: '903', turns: { sourceIds: ['903', '901'], every: 4 } }),
    ]
    const before = JSON.stringify(strokes)
    const { clips, variants, missing } = playedVariants(7, strokes, (sampleId) => {
      asked.push(sampleId)
      return sampleId === 900 ? first : sampleId === 901 ? second : null
    })
    // The chords that had no audio: a render waits for one that is on its way.
    expect(missing).toEqual([902, 903])
    expect(clips.map((played) => [played.id, played.sourceId, played.turns])).toEqual([
      ['plain', '7', undefined],
      ['all', '7', { sourceIds: ['7', '900', '901'], every: 2 }],
      ['one', '900', { sourceIds: ['900', '900'] }],
      ['start', '7', { sourceIds: ['7', '901'], every: 4 }],
    ])
    expect('turns' in clips[0]).toBe(false)
    // Each chord's audio once, however many strokes take it, and none for a chord that has none.
    expect(variants.map((variant) => variant.sampleId)).toEqual([900, 901])
    expect(variants[0].buffer).toBe(first)
    expect(variants[1].buffer).toBe(second)
    // The sound itself is not asked for as a variant, and each chord is looked up once.
    expect(asked).toEqual([900, 901, 902, 903])
    // Copies: the strokes it read are as they were.
    expect(JSON.stringify(strokes)).toBe(before)
    expect(clips[1].turns).not.toBe(strokes[1].turns)
  })
})

describe('a bounce of a stroke played a way', () => {
  const SEED = 7
  type Bank = (typeof FACTORY_SAMPLES)[number]
  const laid = (sample: Bank): SampleRegion =>
    createSampleRegion({ id: 'pad', sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0, durationSec: 2 })
  const listed = (sample: Bank) => waysOffered(laid(sample), { seed: SEED }).families.flatMap((family) => family.ways)
  /** A sound of the bank that has a way to be played: only a sound with notes of its own has one. */
  function bankSound() {
    const sound = FACTORY_SAMPLES.find((sample) => listed(sample).length > 0)
    if (!sound) throw new Error('no sound of the bank has a way to be played')
    return sound
  }
  const PAD = bankSound()

  /** A stroke of it played the first way it lists, each place of the order for `holds` passes. */
  function stroke(holds = 1): SampleRegion {
    const { given, refused } = strokesGivenWay([laid(PAD)], ['pad'], { way: listed(PAD)[0].id, holds }, { seed: SEED })
    if (given.length !== 1) throw new Error(refused[0]?.why ?? 'no way was given')
    return given[0]
  }

  /**
   * Lays the stroke down as the page holds it: its clip on the sound's track,
   * and a source for the audio of each pass of its way. The passes in `notYet`
   * have no audio so far. Answers the audio of each place, in the way's order.
   */
  async function played(live: LiveEngine, pad: SampleRegion, notYet: readonly number[] = []): Promise<number[]> {
    const audio = strokeAudioIds(pad)
    await live.loadSample(PAD.id, new ArrayBuffer(4))
    await edit(live, ...soundOps(live.document.score, { sampleId: PAD.id, name: PAD.name }))
    for (const id of new Set(audio)) {
      if (!notYet.includes(id)) await live.loadSample(id, new ArrayBuffer(4))
      await edit(live, { type: 'source.add', source: { id: String(id) } })
    }
    await edit(live, { type: 'clip.add', track: brushTrackName(PAD.id), clip: regionToClip(pad) })
    return audio
  }

  /** What a render played, in the order it started: when, and which of `sampleIds` it was the audio of. */
  function playedIn(ctx: MockOfflineAudioContext, live: LiveEngine, sampleIds: readonly number[]) {
    const buffers = sampleIds.map((sampleId) => live.sample(sampleId)?.buffer)
    expect(buffers.every((buffer) => buffer !== undefined)).toBe(true)
    expect(new Set(buffers).size).toBe(sampleIds.length)
    return ctx.sources
      .map((source) => ({ at: source.startCalls.calls[0]?.[0] as number, buffer: source.buffer }))
      .sort((a, b) => a.at - b.at)
      .map(({ at, buffer }) => [at, sampleIds[buffers.findIndex((each) => each === buffer)]])
  }

  it('captures the audio of every pass of the way beside the sound, and plays each pass of the file from the place that pass is on', async () => {
    const { live } = await build()
    const pad = stroke(2)
    const audio = await played(live, pad)
    const passes = [...new Set(audio)]
    // A way is two passes that differ at the least, and none of them is the sound as it is listed.
    expect(passes.length).toBeGreaterThan(1)
    expect(passes).not.toContain(PAD.id)
    const [captured, ...others] = captureMix(live).brushes
    expect(others).toEqual([])
    expect(captured.sampleId).toBe(PAD.id)
    expect(captured.clips.map((clip) => [clip.sourceId, clip.turns])).toEqual([
      [String(audio[0]), { sourceIds: audio.map(String), every: 2 }],
    ])
    expect(captured.variants?.map((variant) => variant.sampleId)).toEqual(passes)
    expect(captured.missing).toBeUndefined()
    // Each place for two passes, in the way's order.
    const result = await bounce(live, { devices, createContext, passes: 5 })
    expect(result.passes).toBe(5)
    expect(playedIn(offline[0], live, [PAD.id, ...passes])).toEqual(
      [0, 1, 2, 3, 4].map((pass) => [pass * LOOP_LENGTH_SEC, audio[Math.floor(pass / 2) % audio.length]]),
    )
    // The file has passes that differ where the places do.
    expect(audio[1]).not.toBe(audio[0])
  })

  it('waits for a pass that is still being rendered, and plays the stroke’s start for one that will not come', async () => {
    const { live } = await build()
    const pad = stroke()
    const places = strokeAudioIds(pad)
    const late = places.find((id) => id !== places[0])!
    const audio = await played(live, pad, [late])
    expect(live.sample(late)).toBeUndefined()
    const [captured] = captureMix(live).brushes
    expect(captured.missing).toEqual([late])
    // Told that it is on its way, the render does not start: the existing sentence.
    await expect(bounce(live, { devices, createContext, loading: (sampleId) => sampleId === late })).rejects.toThrow(/still loading/)
    // Told nothing of it, the places it has are the first place's: no pass of the file is silent for it.
    const first = String(audio[0])
    expect(captured.clips[0].turns?.sourceIds).toEqual(audio.map((id) => (id === late ? first : String(id))))
    await bounce(live, { devices, createContext, passes: 2 })
    const there = [...new Set(audio)].filter((id) => id !== late)
    expect(playedIn(offline[0], live, there).map(([, id]) => id)).toEqual(
      [0, 1].map((pass) => (audio[pass % audio.length] === late ? audio[0] : audio[pass % audio.length])),
    )
  })
})

describe('bounce with a vibe', () => {
  const made: { context: BaseAudioContext; params: Readonly<Record<string, number>>; node: AudioNode }[] = []
  /** The engine's own devices plus a medium that records where and how it was made. */
  const withMedium = (): LiveEngineDeviceOptions => ({
    ...devices,
    register: (registry) => {
      registry.register(
        {
          id: MEDIUM_DEVICE,
          name: 'Patina',
          kind: 'wasm',
          category: 'texture',
          version: 1,
          params: { drive: { id: 1, name: 'Drive', min: 0, max: 1, default: 0, taper: 'linear', unit: '' } },
          create: async (context, { params = {} }) => {
            const node = context.createGain()
            made.push({ context, params, node })
            const values: Record<string, number> = { ...params }
            return {
              id: MEDIUM_DEVICE,
              input: node,
              output: node,
              params: {},
              setParam: (name: string, value: number) => {
                values[name] = value
              },
              getParam: (name: string) => values[name] ?? 0,
              bypass: false,
              latencySec: 0,
              dispose: () => {},
            }
          },
        },
        { replace: true },
      )
    },
  })

  async function buildIn(vibe: VibeSetting) {
    made.length = 0
    const { LiveEngine } = await import('./live-engine')
    const ctx = createMockContext({ sampleRate: SAMPLE_RATE })
    const live = await LiveEngine.create(asAudioContext(ctx) as AudioContext, withMedium())
    await live.loadSample(7, new ArrayBuffer(4))
    // A stroke far enough back to be sent into the room.
    await paint(live, clip('a', 7, 0, { spaceDb: -6 }))
    await edit(live, { type: 'score.setMeta', patch: { [VIBE_META]: { ...vibe } } })
    await live.whenVibeSettled()
    return { ctx, live }
  }

  it('captures the vibe with the mix', async () => {
    const { live } = await buildIn({ id: 'tape', amount: 0.5 })
    expect(captureMix(live).vibe).toEqual({ id: 'tape', amount: 0.5 })
    expect(captureMix((await build()).live).vibe).toEqual(NO_VIBE)
  })

  it('puts the file on the vibe’s medium, set as the vibe says from the first frame', async () => {
    const vibe = { id: 'tape', amount: 0.5 }
    const { live } = await buildIn(vibe)
    // One for the engine that is playing.
    expect(made).toHaveLength(1)
    await bounce(live, { devices: withMedium(), createContext })
    const [rendered] = offline
    expect(made).toHaveLength(2)
    expect(made[1].context).toBe(rendered)
    expect(made[1].params).toEqual(vibeMedium(vibe))
  })

  it('puts the medium of the file behind its plate, as the piece has it: the mix goes onto the tape with its reverb', async () => {
    const { live } = await buildIn({ id: 'tape', amount: 0.5 })
    const asNode = (node: unknown) => node as MockAudioNode
    // In the piece the plate runs into the medium, and nothing comes back.
    const playing = asNode(made[0].node)
    expect(asNode(live.masterPlate()?.output).reaches(playing)).toBe(true)
    expect(playing.reaches(asNode(live.masterPlate()?.input))).toBe(false)

    // Read as rendering starts: afterwards the bounce disposes its engine, which takes the graph apart.
    let wired: boolean[] = []
    render = (ctx) => {
      const [plate] = ctx.workletNodes.filter((node) => node.name === 'live-mix-wasm-device')
      const medium = asNode(made[1].node)
      wired = [plate.reaches(medium), medium.reaches(plate), medium.reaches(asNode(ctx.destination))]
      return blip(ctx)
    }
    await bounce(live, { devices: withMedium(), createContext })
    expect(made[1].context).toBe(offline[0])
    expect(wired).toEqual([true, false, true])
  })

  it('sends the strokes of the file into the vibe’s room', async () => {
    const fog = { id: 'fog', amount: 1 }
    const { live } = await buildIn(fog)
    await bounce(live, { devices: withMedium(), createContext })
    const [inFog] = offline
    expect(inFog.convolvers).toHaveLength(1)
    const room = { ...DEFAULT_SPACE, ...vibeRoom(fog) }
    expect(inFog.convolvers[0].buffer?.duration).toBeGreaterThan(room.decaySec)
    // Fog is a room alone: nothing drives what goes into it, and no medium is made for the file.
    expect(inFog.shapers).toHaveLength(0)
    expect(made).toHaveLength(0)

    offline = []
    const grit = await buildIn({ id: 'grit', amount: 1 })
    await bounce(grit.live, { devices: withMedium(), createContext })
    const [inGrit] = offline
    // Grit drives what goes into the room, which is as long as the stock one.
    expect(inGrit.shapers).toHaveLength(1)
    expect(inGrit.convolvers[0].buffer?.duration).toBeLessThan(inFog.convolvers[0].buffer!.duration)
  })

  it('renders a clean piece with no medium and the stock room', async () => {
    const { live } = await buildIn(NO_VIBE)
    await bounce(live, { devices: withMedium(), createContext })
    const [rendered] = offline
    expect(made).toHaveLength(0)
    expect(rendered.shapers).toHaveLength(0)
    expect(rendered.delays).toHaveLength(0)
    expect(rendered.convolvers).toHaveLength(1)
  })
})

describe('unrollPasses', () => {
  const strip = { inputGain: 1, level: 1, pan: 0, mute: false, solo: false }
  const brushOf = (clips: Clip[], automation: Breakpoint[] = []): BrushState => ({
    sampleId: 7,
    buffer: null,
    clips,
    automation,
    strip,
    effects: [],
  })
  const laid = (brushes: BrushState[]) => brushes[0].clips.map((placed) => [placed.id, placed.startSec])
  /** The audio each clip of a layout plays. */
  const heard = (brush: BrushState) => brush.clips.map((placed) => [placed.id, placed.sourceId])
  const withoutTurns = (brush: BrushState) => brush.clips.every((placed) => !('turns' in placed))

  it('leaves one pass as it is, with no chance left on a clip', () => {
    const brushes = [brushOf([clip('a', 7, 0), clip('b', 7, 4, { chance: 1 })], level)]
    const [one] = unrollPasses(brushes, 1, 7)
    expect(laid([one])).toEqual([
      ['a', 0],
      ['b', 4],
    ])
    expect(one.clips.every((placed) => !('chance' in placed))).toBe(true)
    expect(one.automation).toEqual(level)
    // A copy: the mix it came from is not touched.
    expect(one.clips[0]).not.toBe(brushes[0].clips[0])
    expect(one.automation[0]).not.toBe(level[0])
  })

  it('lays each pass a loop further on, each clip under an id of its own', () => {
    const [three] = unrollPasses([brushOf([clip('a', 7, 0), clip('b', 7, 4)])], 3, 7)
    expect(laid([three])).toEqual([
      ['a', 0],
      ['b', 4],
      ['a@2', LOOP_LENGTH_SEC],
      ['b@2', LOOP_LENGTH_SEC + 4],
      ['a@3', 2 * LOOP_LENGTH_SEC],
      ['b@3', 2 * LOOP_LENGTH_SEC + 4],
    ])
    expect(passClipId('a', 0)).toBe('a')
    expect(passClipId('a', 13)).toBe('a@14')
    // Everything but where it is and what it is called is the stroke's own.
    expect({ ...three.clips[2], id: 'a', startSec: 0 }).toEqual(clip('a', 7, 0))
  })

  it('leaves a stroke out of the passes it sits out, as the scheduler does live', () => {
    const maybe = clip('maybe', 7, 4, { chance: 0.5 })
    for (const seed of [7, 8]) {
      const [brush] = unrollPasses([brushOf([clip('sure', 7, 0), maybe])], 16, seed)
      const expected = Array.from({ length: 16 }, (_, pass) => pass).flatMap((pass) => [
        [passClipId('sure', pass), pass * LOOP_LENGTH_SEC],
        ...(soundsOnPass(maybe, pass, seed) ? [[passClipId('maybe', pass), pass * LOOP_LENGTH_SEC + 4]] : []),
      ])
      expect(laid([brush])).toEqual(expected)
      const heard = brush.clips.filter((placed) => placed.id.startsWith('maybe')).length
      expect(heard).toBeGreaterThan(3)
      expect(heard).toBeLessThan(13)
    }
    const starts = (seed: number) => laid(unrollPasses([brushOf([maybe])], 16, seed))
    expect(starts(7)).not.toEqual(starts(8))
    expect(starts(7)).toEqual(starts(7))
  })

  it('lays a sound whose lane has a length of its own out at that length, for as long as the field’s passes last', () => {
    const lane = 38
    const onLane: BrushState = { ...brushOf([clip('a', 7, 0), clip('late', 7, 30)]), laneSec: lane }
    const onField = brushOf([clip('b', 7, 4)])
    const [slid, field] = unrollPasses([onLane, onField], 3, 7)
    // Three passes of the field are 96 s: the lane begins at 0, 38 and 76, and what would start past 96 is left out.
    expect(laid([slid])).toEqual([
      ['a', 0],
      ['late', 30],
      ['a@2', lane],
      ['late@2', lane + 30],
      ['a@3', 2 * lane],
    ])
    expect(laid([field])).toEqual([
      ['b', 4],
      ['b@2', LOOP_LENGTH_SEC + 4],
      ['b@3', 2 * LOOP_LENGTH_SEC + 4],
    ])
    // One pass is the field as painted, lane or not.
    expect(laid(unrollPasses([onLane], 1, 7))).toEqual([
      ['a', 0],
      ['late', 30],
    ])
    // At the meeting the lanes are back together: 19 passes of the field hold 16 of the lane, and no start of a 17th.
    const [whole] = unrollPasses([{ ...brushOf([clip('a', 7, 0)]), laneSec: lane }], 19, 7)
    expect(whole.clips).toHaveLength(16)
    expect(whole.clips[15].startSec).toBe(15 * lane)
  })

  it('draws a chance on the passes of the sound’s own lane', () => {
    const lane = 38
    const maybe = clip('maybe', 7, 4, { chance: 0.5 })
    const [brush] = unrollPasses([{ ...brushOf([maybe]), laneSec: lane }], 19, 7)
    const expected = Array.from({ length: 16 }, (_, pass) => pass)
      .filter((pass) => soundsOnPass(maybe, pass, 7))
      .map((pass) => [passClipId('maybe', pass), pass * lane + 4])
    expect(laid([brush])).toEqual(expected)
    expect(expected.length).toBeGreaterThan(3)
    expect(expected.length).toBeLessThan(13)
  })

  it('gives each pass’s copy of a stroke the audio of the chord that pass is on, and leaves no turns on a clip', () => {
    // Two chords, each for two passes: the fifth pass is the first chord come round.
    const pad = clip('pad', 7, 0, { turns: { sourceIds: ['7', '900'], every: 2 } })
    const brushes = [brushOf([pad])]
    const [five] = unrollPasses(brushes, 5, 7)
    expect(heard(five)).toEqual([
      ['pad', '7'],
      ['pad@2', '7'],
      ['pad@3', '900'],
      ['pad@4', '900'],
      ['pad@5', '7'],
    ])
    expect(heard(five).map(([, sourceId]) => sourceId)).toEqual(
      [0, 1, 2, 3, 4].map((pass) => clipSourceOnPass(pad, pass)),
    )
    // The render's clock counts no passes, so a clip that kept its turns would play its first on every one.
    expect(withoutTurns(five)).toBe(true)
    // Where each copy lies is as for any stroke, and everything else about it is the stroke's own.
    expect(laid([five])).toEqual([0, 1, 2, 3, 4].map((pass) => [passClipId('pad', pass), pass * LOOP_LENGTH_SEC]))
    expect({ ...five.clips[2], id: 'pad', startSec: 0 }).toEqual(clip('pad', 7, 0, { sourceId: '900' }))
    // A chord a pass where no length is said, and a list of three comes round on the fourth.
    const each = clip('pad', 7, 0, { sourceId: '900', turns: { sourceIds: ['900', '901', '902'] } })
    expect(heard(unrollPasses([brushOf([each])], 4, 7)[0])).toEqual([
      ['pad', '900'],
      ['pad@2', '901'],
      ['pad@3', '902'],
      ['pad@4', '900'],
    ])
    // One pass is the stroke on its first chord, with no turns either.
    const [one] = unrollPasses(brushes, 1, 7)
    expect(heard(one)).toEqual([['pad', '7']])
    expect(withoutTurns(one)).toBe(true)
    // The mix it was laid out from keeps its turns.
    expect(brushes[0].clips[0]).toEqual(clip('pad', 7, 0, { turns: { sourceIds: ['7', '900'], every: 2 } }))
  })

  it('lays a stroke that stays on every pass, each time on the audio of the pass it stays on', () => {
    const pad = FACTORY_SAMPLES.find((each) => chordChoices(each.id).length >= 3)!
    const [up, down] = chordChoices(pad.id).filter((step) => step !== 0)
    const moving: SampleRegion = {
      ...createSampleRegion({ sampleId: pad.id, name: pad.name, url: pad.url, startSec: 0, sourceDurationSec: pad.sound.durationSec }),
      id: 'pad',
      chance: 0.5,
      chords: { steps: [0, up, down], every: 2 },
    }
    // Pass 4 is on the second chord.
    const staying: SampleRegion = { ...moving, stay: 3 }
    const kept = String(strokeAudioIds(staying)[0])
    expect(kept).toBe(String(strokeAudioIds(moving)[1]))
    const passes = Array.from({ length: 12 }, (_, pass) => pass)
    const [brush] = unrollPasses([brushOf([strokeClip(staying, staying, 0)])], 12, 7)
    expect(heard(brush)).toEqual(passes.map((pass) => [passClipId('pad', pass), kept]))
    // Let move, the same stroke sits passes out and takes its chords in turn.
    const [free] = unrollPasses([brushOf([strokeClip(moving, moving, 0)])], 12, 7)
    expect(free.clips.length).toBeLessThan(12)
    expect(new Set(free.clips.map((placed) => placed.sourceId)).size).toBeGreaterThan(1)
  })

  it('counts a chord’s passes whether the stroke sounds on them or sits them out', () => {
    const chords = ['7', '900', '901']
    const maybe = clip('maybe', 7, 4, { chance: 0.5, turns: { sourceIds: chords } })
    const [brush] = unrollPasses([brushOf([maybe])], 16, 7)
    const sounding = Array.from({ length: 16 }, (_, pass) => pass).filter((pass) => soundsOnPass(maybe, pass, 7))
    expect(heard(brush)).toEqual(sounding.map((pass) => [passClipId('maybe', pass), chords[pass % 3]]))
    // Counted by the times it sounded, the chords would have slipped behind the piece.
    expect(sounding.map((pass) => pass % 3)).not.toEqual(sounding.map((_, time) => time % 3))
    expect(withoutTurns(brush)).toBe(true)
    expect(brush.clips.every((placed) => !('chance' in placed))).toBe(true)
  })

  it('counts the chords of a sound whose lane has a length of its own on the passes of that lane, not the field’s', () => {
    // A lane half as long as the field's pass comes round six times in three passes of the field.
    const lane = LOOP_LENGTH_SEC / 2
    const pad = clip('pad', 7, 1, { turns: { sourceIds: ['7', '900'], every: 2 } })
    const [slid, field] = unrollPasses([{ ...brushOf([pad]), laneSec: lane }, brushOf([pad])], 3, 7)
    expect(slid.clips.map((placed) => [placed.id, placed.startSec, placed.sourceId])).toEqual([
      ['pad', 1, '7'],
      ['pad@2', lane + 1, '7'],
      // The lane's third pass starts inside the field's second, and is on the second chord all the same.
      ['pad@3', 2 * lane + 1, '900'],
      ['pad@4', 3 * lane + 1, '900'],
      ['pad@5', 4 * lane + 1, '7'],
      ['pad@6', 5 * lane + 1, '7'],
    ])
    expect(withoutTurns(slid)).toBe(true)
    // The same stroke on a lane of the field's length changes with the field.
    expect(field.clips.map((placed) => [placed.id, placed.startSec, placed.sourceId])).toEqual([
      ['pad', 1, '7'],
      ['pad@2', LOOP_LENGTH_SEC + 1, '7'],
      ['pad@3', 2 * LOOP_LENGTH_SEC + 1, '900'],
    ])
    // A lane longer than the field's pass: 16 of its passes in the field's 19, a chord to each.
    const long = 38
    const [whole] = unrollPasses(
      [{ ...brushOf([clip('pad', 7, 0, { turns: { sourceIds: ['7', '900'] } })]), laneSec: long }],
      19,
      7,
    )
    expect(whole.clips.map((placed) => [placed.startSec, placed.sourceId])).toEqual(
      Array.from({ length: 16 }, (_, pass) => [pass * long, pass % 2 === 0 ? '7' : '900']),
    )
    // Its seventh pass starts in the field's eighth: counted on the field it would be on the other chord.
    expect(Math.floor((6 * long) / LOOP_LENGTH_SEC) % 2).not.toBe(6 % 2)
  })

  it('lays a clip that takes no turns out as it always was, on its own audio in every pass', () => {
    // A stroke of the sound as it is listed, and one of a variant of it, with all a stroke may say.
    const plain = [
      clip('a', 7, 0),
      clip('v', 7, 4, { sourceId: '900', reversed: true, gainDb: -3, fadeInSec: 0.5, loop: true, pan: -0.5 }),
    ]
    const layouts: BrushState[] = [
      unrollPasses([brushOf(plain)], 3, 7)[0],
      unrollPasses([brushOf(plain)], 3, 7, LOOP_LENGTH_SEC, 'loop')[0],
      unrollPasses([{ ...brushOf(plain), laneSec: 38 }], 3, 7, LOOP_LENGTH_SEC, 'loop')[0],
    ]
    // Three passes of two strokes; a loop has its last pass, or what the lane plays over it, once more in front.
    expect(layouts.map((brush) => brush.clips.length)).toEqual([6, 8, 8])
    for (const brush of layouts) {
      for (const placed of brush.clips) {
        const from = plain.find((each) => each.id === placed.id.split('@')[0])
        if (!from) throw new Error(`no stroke for ${placed.id}`)
        // To the key: nothing is added to a clip that had no turns, and nothing but its id and its place is changed.
        expect({ ...placed, id: from.id, startSec: from.startSec }).toStrictEqual(from)
      }
    }
  })

  it('starts the level lane of such a sound over at the lane’s length', () => {
    const [two] = unrollPasses([{ ...brushOf([clip('a', 7, 0)], level), laneSec: 38 }], 2, 7)
    expect(two.automation.map((point) => point.timeSec)).toEqual([1, 3, 38, 39, 41])
  })

  it('starts the level lane over each pass and holds its last value to the end of the pass', () => {
    const [two] = unrollPasses([brushOf([clip('a', 7, 0)], level)], 2, 7)
    expect(two.automation).toEqual([
      { timeSec: 1, value: -20, curve: 'linear' },
      // Held, where live the lane stays on its last value until the loop comes round.
      { timeSec: 3, value: 0, curve: 'step' },
      // Before its first point a lane has that point's value: so does the next pass.
      { timeSec: LOOP_LENGTH_SEC, value: -20, curve: 'step' },
      { timeSec: LOOP_LENGTH_SEC + 1, value: -20, curve: 'linear' },
      { timeSec: LOOP_LENGTH_SEC + 3, value: 0, curve: 'step' },
    ])
    // A lane that starts at 0 needs no point put before it; one that ramps out keeps its ramp on the last pass only.
    const ramp: Breakpoint[] = [
      { timeSec: 0, value: -6, curve: 'linear' },
      { timeSec: 8, value: 0, curve: 'linear' },
    ]
    const [ramped] = unrollPasses([brushOf([clip('a', 7, 0)], ramp)], 2, 7)
    expect(ramped.automation).toEqual([
      { timeSec: 0, value: -6, curve: 'linear' },
      { timeSec: 8, value: 0, curve: 'step' },
      { timeSec: LOOP_LENGTH_SEC, value: -6, curve: 'linear' },
      { timeSec: LOOP_LENGTH_SEC + 8, value: 0, curve: 'linear' },
    ])
    expect(unrollPasses([brushOf([clip('a', 7, 0)])], 5, 7)[0].automation).toEqual([])
  })

  it('leads a loop in with its last pass, under ids of its own, and lays the passes out after it', () => {
    expect(passOrder(3, 'one-shot')).toEqual([0, 1, 2])
    expect(passOrder(3, 'loop')).toEqual([2, 0, 1, 2])
    expect(passOrder(1, 'loop')).toEqual([0, 0])
    const [looped] = unrollPasses([brushOf([clip('a', 7, 0), clip('b', 7, 4)])], 2, 7, LOOP_LENGTH_SEC, 'loop')
    expect(laid([looped])).toEqual([
      [leadClipId('a'), 0],
      [leadClipId('b'), 4],
      ['a', LOOP_LENGTH_SEC],
      ['b', LOOP_LENGTH_SEC + 4],
      ['a@2', 2 * LOOP_LENGTH_SEC],
      ['b@2', 2 * LOOP_LENGTH_SEC + 4],
    ])
    expect(new Set(looped.clips.map((placed) => placed.id)).size).toBe(6)
  })

  it('leads a loop in with the strokes its last pass has, not the first one’s', () => {
    const maybe = clip('maybe', 7, 4, { chance: 0.5 })
    // A seed and a length where the first and the last pass differ.
    const passes = 8
    const seed = [7, 8, 9, 10, 11, 12].find(
      (each) => soundsOnPass(maybe, 0, each) !== soundsOnPass(maybe, passes - 1, each),
    )
    expect(seed).toBeDefined()
    const [looped] = unrollPasses([brushOf([maybe])], passes, seed as number, LOOP_LENGTH_SEC, 'loop')
    const led = looped.clips.some((placed) => placed.id === leadClipId('maybe'))
    expect(led).toBe(soundsOnPass(maybe, passes - 1, seed as number))
    const first = looped.clips.some((placed) => placed.id === 'maybe')
    expect(first).toBe(soundsOnPass(maybe, 0, seed as number))
  })

  it('leads a loop in on the chord its last pass is on, not the one the piece starts on', () => {
    const pad = clip('pad', 7, 0, { turns: { sourceIds: ['7', '900', '901'] } })
    const [looped] = unrollPasses([brushOf([pad])], 3, 7, LOOP_LENGTH_SEC, 'loop')
    // What is heard before the first pass when the file comes round is its third, on the third chord.
    expect(heard(looped)).toEqual([
      [leadClipId('pad'), '901'],
      ['pad', '7'],
      ['pad@2', '900'],
      ['pad@3', '901'],
    ])
    expect(heard(looped)[0][1]).toBe(clipSourceOnPass(pad, 2))
    expect(withoutTurns(looped)).toBe(true)
    // Led in with two passes of four, each copy is on the chord of the pass it stands for: the third and the fourth.
    const [longer] = unrollPasses([brushOf([pad])], 4, 7, LOOP_LENGTH_SEC, 'loop', 2)
    expect(longer.clips.map((placed) => [placed.id, placed.startSec, placed.sourceId])).toEqual([
      [leadClipId('pad'), 0, '901'],
      [leadClipId('pad', 1), LOOP_LENGTH_SEC, '7'],
      ['pad', 2 * LOOP_LENGTH_SEC, '7'],
      ['pad@2', 3 * LOOP_LENGTH_SEC, '900'],
      ['pad@3', 4 * LOOP_LENGTH_SEC, '901'],
      ['pad@4', 5 * LOOP_LENGTH_SEC, '7'],
    ])
    // A loop of one pass is led in with that pass, on the first chord.
    const [single] = unrollPasses([brushOf([pad])], 1, 7, LOOP_LENGTH_SEC, 'loop')
    expect(heard(single)).toEqual([
      [leadClipId('pad'), '7'],
      ['pad', '7'],
    ])
  })

  it('starts a loop’s level lane over on every pass, the last one too', () => {
    const ramp: Breakpoint[] = [
      { timeSec: 0, value: -6, curve: 'linear' },
      { timeSec: 8, value: 0, curve: 'linear' },
    ]
    const [looped] = unrollPasses([brushOf([clip('a', 7, 0)], ramp)], 1, 7, LOOP_LENGTH_SEC, 'loop')
    expect(looped.automation).toEqual([
      { timeSec: 0, value: -6, curve: 'linear' },
      { timeSec: 8, value: 0, curve: 'step' },
      { timeSec: LOOP_LENGTH_SEC, value: -6, curve: 'linear' },
      { timeSec: LOOP_LENGTH_SEC + 8, value: 0, curve: 'linear' },
    ])
  })
})

describe('a loop of sounds on lanes of their own (Realign)', () => {
  const strip = { inputGain: 1, level: 1, pan: 0, mute: false, solo: false }
  const brushOf = (clips: Clip[], laneSec?: number, automation: Breakpoint[] = []): BrushState => ({
    sampleId: 7,
    ...(laneSec === undefined ? {} : { laneSec }),
    buffer: null,
    clips,
    automation,
    strip,
    effects: [],
  })
  const laid = (brush: BrushState) => brush.clips.map((placed) => [placed.id, placed.startSec])
  const lane = 38

  it('leads each lane in with what it plays over the last pass of the field', () => {
    const [slid, field] = unrollPasses(
      [brushOf([clip('a', 7, 0), clip('late', 7, 30)], lane), brushOf([clip('b', 7, 4)])],
      3,
      7,
      LOOP_LENGTH_SEC,
      'loop',
    )
    // Three passes are 96 s; the lead-in is the piece from 64 s on. The lane plays `late` at 68 and `a` at 76.
    expect(laid(slid)).toEqual([
      [leadClipId('late'), 4],
      [leadClipId('a'), 12],
      ['a', LOOP_LENGTH_SEC],
      ['late', LOOP_LENGTH_SEC + 30],
      ['a@2', LOOP_LENGTH_SEC + lane],
      ['late@2', LOOP_LENGTH_SEC + lane + 30],
      ['a@3', LOOP_LENGTH_SEC + 2 * lane],
    ])
    expect(new Set(slid.clips.map((placed) => placed.id)).size).toBe(7)
    // The lane of the field's own length is led in with its last pass, as ever.
    expect(laid(field)).toEqual([
      [leadClipId('b'), 4],
      ['b', LOOP_LENGTH_SEC + 4],
      ['b@2', 2 * LOOP_LENGTH_SEC + 4],
      ['b@3', 3 * LOOP_LENGTH_SEC + 4],
    ])
  })

  it('leads each lane in on the chords of the lane’s own passes that play there', () => {
    const chords = ['7', '900', '901']
    const [slid, field] = unrollPasses(
      [
        brushOf([clip('a', 7, 0, { turns: { sourceIds: chords } }), clip('late', 7, 30, { turns: { sourceIds: chords } })], lane),
        brushOf([clip('b', 7, 4, { turns: { sourceIds: chords } })]),
      ],
      3,
      7,
      LOOP_LENGTH_SEC,
      'loop',
    )
    // The lead-in is the piece from 64 s on: `late` at 68 s is of the lane's second pass, `a` at 76 s of its third.
    expect(slid.clips.map((placed) => [placed.id, placed.startSec, placed.sourceId])).toEqual([
      [leadClipId('late'), 4, '900'],
      [leadClipId('a'), 12, '901'],
      ['a', LOOP_LENGTH_SEC, '7'],
      ['late', LOOP_LENGTH_SEC + 30, '7'],
      ['a@2', LOOP_LENGTH_SEC + lane, '900'],
      ['late@2', LOOP_LENGTH_SEC + lane + 30, '900'],
      ['a@3', LOOP_LENGTH_SEC + 2 * lane, '901'],
    ])
    // The lane of the field's length is led in on its last pass's chord.
    expect(field.clips.map((placed) => [placed.id, placed.sourceId])).toEqual([
      [leadClipId('b'), '901'],
      ['b', '7'],
      ['b@2', '900'],
      ['b@3', '901'],
    ])
    expect([slid, field].every((brush) => brush.clips.every((placed) => !('turns' in placed)))).toBe(true)
    // A lane that comes round twice in the lead-in: both copies there, each on its own pass's chord.
    const short = LOOP_LENGTH_SEC / 2
    const [twice] = unrollPasses(
      [brushOf([clip('a', 7, 1, { turns: { sourceIds: ['7', '900', '901', '902'] } })], short)],
      2,
      7,
      LOOP_LENGTH_SEC,
      'loop',
    )
    expect(twice.clips.map((placed) => [placed.id, placed.sourceId])).toEqual([
      [leadClipId('a'), '901'],
      [leadClipId('a', 1), '902'],
      ['a', '7'],
      ['a@2', '900'],
      ['a@3', '901'],
      ['a@4', '902'],
    ])
  })

  it('takes a stroke on the lead-in’s first frame, whichever way the lane’s length rounds', () => {
    // 17 passes of a lane 608 / 17 s long are a hair under the 608 s the field takes for 19.
    const uneven = 608 / 17
    for (const [laneSec, passes, at] of [
      [uneven, 19, 18 * LOOP_LENGTH_SEC - 16 * uneven],
      [lane, 19, 6],
    ] as const) {
      const [brush] = unrollPasses([brushOf([clip('a', 7, at)], laneSec)], passes, 7, LOOP_LENGTH_SEC, 'loop')
      const led = brush.clips.filter((placed) => placed.id === leadClipId('a'))
      expect(led, String(laneSec)).toHaveLength(1)
      expect(led[0].startSec).toBeCloseTo(0, 6)
      expect(led[0].startSec).toBeGreaterThanOrEqual(0)
    }
  })

  it('gives every copy of a stroke in the lead-in an id of its own', () => {
    // A lane shorter than the field's pass comes round twice in the lead-in: both strokes are in it.
    const short = LOOP_LENGTH_SEC / 2
    const [brush] = unrollPasses([brushOf([clip('a', 7, 1)], short)], 2, 7, LOOP_LENGTH_SEC, 'loop')
    const led = brush.clips.filter((placed) => placed.id.includes('@lead'))
    expect(led.map((placed) => [placed.id, placed.startSec])).toEqual([
      [leadClipId('a'), 1],
      [leadClipId('a', 1), short + 1],
    ])
    expect(new Set(brush.clips.map((placed) => placed.id)).size).toBe(brush.clips.length)
  })

  it('reaches back for a stroke that started before the last pass and still sounds in it', () => {
    // Three passes are 96 s and the last starts at 64 s. On its second pass the lane plays `drone` from 38 s to 74 s.
    const drone = clip('drone', 7, 0, { durationSec: 36 })
    const brushes = [brushOf([drone], lane), brushOf([clip('b', 7, 4)])]
    expect(loopLeadPasses(brushes, 3, 7, LOOP_LENGTH_SEC)).toBe(2)
    const [slid, field] = unrollPasses(brushes, 3, 7, LOOP_LENGTH_SEC, 'loop')
    // The lead-in is the piece from 32 s on: the drone is in it whole at 38 s, and again at 76 s.
    expect(laid(slid)).toEqual([
      [leadClipId('drone'), 6],
      [leadClipId('drone', 1), 44],
      ['drone', 2 * LOOP_LENGTH_SEC],
      ['drone@2', 2 * LOOP_LENGTH_SEC + lane],
      ['drone@3', 2 * LOOP_LENGTH_SEC + 2 * lane],
    ])
    // The field's own lane is led in with its last two passes.
    expect(laid(field)).toEqual([
      [leadClipId('b'), 4],
      [leadClipId('b', 1), LOOP_LENGTH_SEC + 4],
      ['b', 2 * LOOP_LENGTH_SEC + 4],
      ['b@2', 3 * LOOP_LENGTH_SEC + 4],
      ['b@3', 4 * LOOP_LENGTH_SEC + 4],
    ])
    expect(passOrder(3, 'loop', 2)).toEqual([1, 2, 0, 1, 2])
  })

  it('is led in with one pass when nothing from before the last pass sounds in it', () => {
    // The lane's second pass plays `short` from 38 s to 62 s: over before the last pass starts at 64 s.
    const short = clip('short', 7, 0, { durationSec: 24 })
    expect(loopLeadPasses([brushOf([short], lane)], 3, 7, LOOP_LENGTH_SEC)).toBe(1)
    // A muted stroke, and one that sits the pass out, are not reached back for.
    const muted = clip('muted', 7, 0, { durationSec: 36, muted: true })
    expect(loopLeadPasses([brushOf([muted], lane)], 3, 7, LOOP_LENGTH_SEC)).toBe(1)
    const never = clip('never', 7, 0, { durationSec: 36, chance: 0 })
    expect(loopLeadPasses([brushOf([never], lane)], 3, 7, LOOP_LENGTH_SEC)).toBe(1)
    // Lanes of the field's length, and a loop of one pass, have nothing before the last pass to reach for.
    expect(loopLeadPasses([brushOf([clip('b', 7, 4, { durationSec: 28 })])], 3, 7, LOOP_LENGTH_SEC)).toBe(1)
    expect(loopLeadPasses([brushOf([clip('d', 7, 0, { durationSec: 36 })], lane)], 1, 7, LOOP_LENGTH_SEC)).toBe(1)
  })

  it('reaches back only as far as the longest export has room for', () => {
    const drone = clip('drone', 7, 0, { durationSec: 36 })
    const brushes = [brushOf([drone], lane)]
    // Three passes of at most four: a second pass of lead-in still fits the longest render.
    expect(loopLeadPasses(brushes, 3, 7, LOOP_LENGTH_SEC, 4)).toBe(2)
    // Three of at most three: the render is as long as it may be with the one.
    expect(loopLeadPasses(brushes, 3, 7, LOOP_LENGTH_SEC, 3)).toBe(1)
  })

  it('reaches no further back than the piece is long', () => {
    // Two passes are 64 s. A stroke from 2 s to 40 s sounds in the last pass and starts in the first.
    const long = clip('long', 7, 2, { durationSec: 38 })
    const brushes = [brushOf([long], 40)]
    expect(loopLeadPasses(brushes, 2, 7, LOOP_LENGTH_SEC)).toBe(2)
    const [brush] = unrollPasses(brushes, 2, 7, LOOP_LENGTH_SEC, 'loop')
    // The lead-in is the whole piece: the stroke at 2 s and at 42 s, then the piece itself.
    expect(laid(brush)).toEqual([
      [leadClipId('long'), 2],
      [leadClipId('long', 1), 42],
      ['long', 2 * LOOP_LENGTH_SEC + 2],
      ['long@2', 2 * LOOP_LENGTH_SEC + 42],
    ])
  })

  it('draws the lead-in’s chances on the lane’s own passes', () => {
    const maybe = clip('maybe', 7, 30, { chance: 0.5 })
    // The lane's sixteenth pass (15) starts at 570 s: its stroke at 600 s is in the last 32 s of 19 passes.
    for (const seed of [7, 8, 9, 10]) {
      const [brush] = unrollPasses([brushOf([maybe], lane)], 19, seed, LOOP_LENGTH_SEC, 'loop')
      const led = brush.clips.some((placed) => placed.id === leadClipId('maybe'))
      expect(led, String(seed)).toBe(soundsOnPass(maybe, 15, seed))
    }
  })

  it('leads the level lane in from where it is, and starts the piece on its first value', () => {
    const [brush] = unrollPasses([brushOf([clip('a', 7, 0)], lane, level)], 2, 7, LOOP_LENGTH_SEC, 'loop')
    // Two passes are 64 s: the lead-in is the lane from 32 s, where it holds 0 dB until it starts over at 38.
    expect(brush.automation).toEqual([
      { timeSec: 0, value: 0, curve: 'step' },
      { timeSec: 6, value: -20, curve: 'step' },
      { timeSec: 7, value: -20, curve: 'linear' },
      { timeSec: 9, value: 0, curve: 'step' },
      { timeSec: expect.closeTo(LOOP_LENGTH_SEC - 0.001, 9), value: 0, curve: 'step' },
      // The piece's first value from the join on, as before the first point of any lane.
      { timeSec: LOOP_LENGTH_SEC, value: -20, curve: 'step' },
      { timeSec: LOOP_LENGTH_SEC + 1, value: -20, curve: 'linear' },
      { timeSec: LOOP_LENGTH_SEC + 3, value: 0, curve: 'step' },
      { timeSec: LOOP_LENGTH_SEC + lane, value: -20, curve: 'step' },
      { timeSec: LOOP_LENGTH_SEC + lane + 1, value: -20, curve: 'linear' },
      { timeSec: LOOP_LENGTH_SEC + lane + 3, value: 0, curve: 'step' },
    ])
    const times = brush.automation.map((point) => point.timeSec)
    expect([...times].sort((a, b) => a - b)).toEqual(times)
    expect(new Set(times).size).toBe(times.length)
    // A lead-in that starts part-way up a ramp starts on the ramp's value there.
    const ramp: Breakpoint[] = [
      { timeSec: 0, value: -12, curve: 'linear' },
      { timeSec: 36, value: 0, curve: 'linear' },
    ]
    const [ramped] = unrollPasses([brushOf([clip('a', 7, 0)], lane, ramp)], 1, 7, LOOP_LENGTH_SEC, 'loop')
    // One pass: the lead-in is the piece from 0, so it starts on the ramp's foot.
    expect(ramped.automation[0]).toEqual({ timeSec: 0, value: -12, curve: 'linear' })
    const [later] = unrollPasses([brushOf([clip('a', 7, 0)], lane, ramp)], 2, 7, LOOP_LENGTH_SEC, 'loop')
    // Two passes: it starts 32 s in, eight ninths of the way up.
    expect(later.automation[0].value).toBeCloseTo(-12 + (12 * 32) / 36, 6)
    expect(later.automation[0].curve).toBe('linear')
    expect(unrollPasses([brushOf([clip('a', 7, 0)], lane)], 2, 7, LOOP_LENGTH_SEC, 'loop')[0].automation).toEqual([])
  })

  it('knows when a loop ends with every lane back at its start', () => {
    expect(loopComesRound([LOOP_LENGTH_SEC, LOOP_LENGTH_SEC], 3)).toBe(true)
    expect(loopComesRound([], 1)).toBe(true)
    // A lane of 38 s makes 16 passes in the field's 19.
    expect(loopComesRound([LOOP_LENGTH_SEC, lane], 19)).toBe(true)
    expect(loopComesRound([LOOP_LENGTH_SEC, lane], 38)).toBe(true)
    expect(loopComesRound([LOOP_LENGTH_SEC, lane], 3)).toBe(false)
    expect(loopComesRound([LOOP_LENGTH_SEC, lane], 18)).toBe(false)
    // Lengths that are not whole numbers: 17 and 16 passes in 608 s.
    expect(loopComesRound([608 / 17, 608 / 16], 19)).toBe(true)
    expect(loopComesRound([608 / 17, 608 / 16], 17)).toBe(false)
    // Whole milliseconds with no factor in common (Never) do not meet in an export.
    for (let passes = 1; passes <= 40; passes += 1) {
      expect(loopComesRound([LOOP_LENGTH_SEC, 35.777], passes), String(passes)).toBe(false)
    }
    // At another tempo the field is another length.
    expect(loopComesRound([64, 76], 19, 64)).toBe(true)
    expect(loopComesRound([64, 76], 19, 32)).toBe(false)
  })
})

describe('a bounce as a loop', () => {
  const startsOf = (ctx: MockOfflineAudioContext): number[] =>
    ctx.sources.map((source) => source.startCalls.calls[0]?.[0] as number).sort((a, b) => a - b)
  /** A level that rises with time, so where a file was cut from shows in its samples. */
  const ramp = (ctx: MockOfflineAudioContext): MockAudioBuffer =>
    rendered(ctx, (frame) => 0.1 + (0.8 * frame) / ctx.length)

  it('keeps the frames after the lead-in, to the frame', () => {
    const audio = planar(tone(10 * SAMPLE_RATE, (frame) => frame), tone(10 * SAMPLE_RATE, (frame) => -frame))
    const kept = keepLoop(audio, 2, 6)
    expect(kept.channels.map((channel) => channel.length)).toEqual([6 * SAMPLE_RATE, 6 * SAMPLE_RATE])
    expect(kept.channels[0][0]).toBe(2 * SAMPLE_RATE)
    // Up to the join the file is the render as it is.
    const join = Math.round(LOOP_JOIN_SEC * SAMPLE_RATE)
    expect(kept.channels[1][6 * SAMPLE_RATE - 1 - join]).toBe(-(8 * SAMPLE_RATE - 1 - join))
  })

  it('comes round on itself: its end crosses onto the end of the lead-in, which its first frame follows', () => {
    // The lead-in and the last pass end on the same strokes and another turn of
    // the reverb: here the lead-in rests on 0.25 and the passes on 0.75, and the
    // render runs from one into the other without a step where the file starts.
    const from = 2 * SAMPLE_RATE
    const rise = 100
    const level = (frame: number): number =>
      frame < from - rise ? 0.25 : frame >= from ? 0.75 : 0.25 + (0.5 * (frame - (from - rise) + 1)) / rise
    const audio = planar(tone(10 * SAMPLE_RATE, level), tone(10 * SAMPLE_RATE, (frame) => -level(frame)))
    const largestStepInRender = 0.5 / rise
    const kept = keepLoop(audio, 2, 6)
    const join = Math.round(LOOP_JOIN_SEC * SAMPLE_RATE)
    for (const [channel, sign] of [
      [kept.channels[0], 1],
      [kept.channels[1], -1],
    ] as const) {
      const last = channel.length - 1
      // The last frame is the one the render has before the file's first.
      expect(channel[last]).toBeCloseTo(sign * level(from - 1), 6)
      expect(Math.abs(channel[0] - channel[last])).toBeLessThanOrEqual(largestStepInRender + 1e-6)
      // Before the join nothing is touched, and across it no step is larger than the render's own.
      expect(channel[last - join]).toBe(Math.fround(sign * 0.75))
      for (let frame = last - join + 1; frame <= last; frame += 1) {
        expect(Math.abs(channel[frame] - channel[frame - 1])).toBeLessThanOrEqual(largestStepInRender + 1e-6)
      }
    }
  })

  it('a loop with no lead-in in front of it is cut as it is', () => {
    const audio = planar(tone(4 * SAMPLE_RATE, (frame) => frame), tone(4 * SAMPLE_RATE, (frame) => -frame))
    const kept = keepLoop(audio, 0, 4)
    expect(kept.channels[0][4 * SAMPLE_RATE - 1]).toBe(4 * SAMPLE_RATE - 1)
  })

  it('plays the pass through once in front and writes what comes after, with no tail', async () => {
    const { live } = await build()
    await arrange(live)
    render = ramp
    const result = await bounce(live, { devices, createContext, shape: 'loop' })
    const [ctx] = offline
    // The lead-in and the pass, and not a frame more.
    expect(ctx.length).toBe(2 * LOOP_LENGTH_SEC * SAMPLE_RATE)
    expect(startsOf(ctx)).toEqual(
      [0, LOOP_LENGTH_SEC].flatMap((at) => [0, 1.5, 2.5].map((startSec) => at + startSec)),
    )
    expect(result.shape).toBe('loop')
    expect(result.passes).toBe(1)
    expect(result.passSec).toBe(LOOP_LENGTH_SEC)
    expect(result.durationSec).toBe(LOOP_LENGTH_SEC)
    const [left] = result.audio.channels
    expect(left).toHaveLength(LOOP_LENGTH_SEC * SAMPLE_RATE)
    // The first frame kept is the first after the lead-in, and nothing is trimmed: up to the join the file is the
    // render, and its last frame is the lead-in's last, the one the first follows in the render.
    const join = Math.round(LOOP_JOIN_SEC * SAMPLE_RATE)
    expect(left[0]).toBeCloseTo(0.1 + 0.8 * 0.5, 6)
    expect(left[left.length - 1 - join]).toBeCloseTo(0.1 + (0.8 * (ctx.length - 1 - join)) / ctx.length, 6)
    expect(left[left.length - 1]).toBeCloseTo(0.1 + (0.8 * (ctx.length / 2 - 1)) / ctx.length, 6)
    const info = readWavInfo(result.wav)
    expect(info.frames).toBe(LOOP_LENGTH_SEC * SAMPLE_RATE)
    expect(info.bitDepth).toBe(24)
  })

  it('holds several passes behind one lead-in', async () => {
    const { live } = await build()
    await arrange(live)
    render = ramp
    const result = await renderBounce(live, { devices, createContext, shape: 'loop', passes: 3 })
    expect(offline[0].length).toBe(4 * LOOP_LENGTH_SEC * SAMPLE_RATE)
    expect(result.durationSec).toBe(3 * LOOP_LENGTH_SEC)
    expect(result.audio.channels[0]).toHaveLength(3 * LOOP_LENGTH_SEC * SAMPLE_RATE)
    expect(startsOf(offline[0])).toHaveLength(12)
    // A render is not a file yet.
    expect('wav' in result).toBe(false)
  })

  it('is led in with a pass more when a stroke from before the last pass still sounds in it', async () => {
    const { live } = await build()
    await live.loadSample(7, new ArrayBuffer(4))
    // On a lane 38 s long the stroke plays from 38 s to 74 s: across the start of the last of three passes.
    await paint(live, clip('drone', 7, 0, { durationSec: 36 }))
    await edit(live, { type: 'track.loop', id: brushTrackName(7), lengthSec: 38 })
    render = ramp
    const result = await renderBounce(live, { devices, createContext, shape: 'loop', passes: 3 })
    const [ctx] = offline
    // Two passes of lead-in and the three of the file.
    expect(ctx.length).toBe(5 * LOOP_LENGTH_SEC * SAMPLE_RATE)
    expect(startsOf(ctx)).toEqual([6, 44, 64, 102, 140])
    const [left] = result.audio.channels
    expect(left).toHaveLength(3 * LOOP_LENGTH_SEC * SAMPLE_RATE)
    // The file starts where the lead-in ends and runs to the render's last frame.
    expect(left[0]).toBeCloseTo(0.1 + 0.8 * 0.4, 6)
    // The end crosses onto the last of the lead-in, which is two passes long here.
    const join = Math.round(LOOP_JOIN_SEC * SAMPLE_RATE)
    expect(left[left.length - 1 - join]).toBeCloseTo(0.1 + (0.8 * (ctx.length - 1 - join)) / ctx.length, 6)
    expect(left[left.length - 1]).toBeCloseTo(0.1 + 0.8 * 0.4 - 0.8 / ctx.length, 6)
  })

  it('keeps the silence a loop ends on, and has no file for a silent mix', async () => {
    const { live } = await build()
    await arrange(live)
    // Sound in the lead-in and the first second after it, then nothing: a one shot would end there.
    render = (ctx) => rendered(ctx, (frame) => (frame < (LOOP_LENGTH_SEC + 1) * SAMPLE_RATE ? 0.25 : 0))
    const result = await bounce(live, { devices, createContext, shape: 'loop' })
    expect(result.audio.channels[0]).toHaveLength(LOOP_LENGTH_SEC * SAMPLE_RATE)
    render = (ctx) => rendered(ctx, (frame) => (frame < SAMPLE_RATE ? 0.25 : BOUNCE_SILENCE_FLOOR / 2))
    await expect(bounce(live, { devices, createContext, shape: 'loop' })).rejects.toThrow(/silent or muted/)
  })

  it('holds a latched note from the lead-in on and never lets go inside the file', async () => {
    const { live } = await build()
    render = (ctx) => {
      for (const held of [...holds].sort((a, b) => a.timeSec - b.timeSec)) void held.send()
      return ramp(ctx)
    }
    const result = await bounce(live, {
      devices,
      createContext,
      hold,
      shape: 'loop',
      passes: 2,
      notes: { held: [{ note: 48, gain: null }], chords: null },
    })
    expect(offline[0].length).toBe(3 * LOOP_LENGTH_SEC * SAMPLE_RATE)
    expect(result.durationSec).toBe(2 * LOOP_LENGTH_SEC)
    // The note goes on at the start; its release falls on the render's end, which is not rendered.
    expect(holds).toEqual([])
  })
})

describe('a bounce says how far it is', () => {
  it('from nothing to the whole render, the lead-in of a loop counted', async () => {
    vi.useFakeTimers()
    const { live } = await build()
    await arrange(live)
    const told: RenderProgress[] = []
    try {
      render = (ctx) => {
        // Half way, as the browser's context would say while it renders.
        Object.defineProperty(ctx, 'currentTime', { value: LOOP_LENGTH_SEC, configurable: true })
        vi.advanceTimersByTime(250)
        return rendered(ctx, () => 0.25)
      }
      await renderBounce(live, {
        devices,
        createContext,
        shape: 'loop',
        onProgress: (progress) => told.push(progress),
      })
    } finally {
      vi.useRealTimers()
    }
    const total = 2 * LOOP_LENGTH_SEC
    expect(told[0]).toEqual({ renderedSec: 0, totalSec: total })
    expect(told).toContainEqual({ renderedSec: LOOP_LENGTH_SEC, totalSec: total })
    expect(told.every((progress) => progress.totalSec === total)).toBe(true)
    // Nothing is told once the render is over.
    const count = told.length
    await new Promise((resolve) => setTimeout(resolve, 250))
    expect(told).toHaveLength(count)
  })

  it('ends on the whole of it', async () => {
    const { live } = await build()
    await arrange(live)
    const told: RenderProgress[] = []
    const result = await renderBounce(live, {
      devices,
      createContext,
      onProgress: (progress) => told.push(progress),
    })
    const total = result.arrangementSec + BOUNCE_TAIL_MAX_SEC
    expect(told[told.length - 1]).toEqual({ renderedSec: total, totalSec: total })
  })
})

describe('a bounce that fades out', () => {
  const startsOf = (ctx: MockOfflineAudioContext): number[] =>
    ctx.sources.map((source) => source.startCalls.calls[0]?.[0] as number).sort((a, b) => a - b)
  /** One level all the way, so what the fade does to it is the fade alone. */
  const steady = (ctx: MockOfflineAudioContext): MockAudioBuffer => rendered(ctx, () => 0.25)

  it('leaves full level slowly, is half-way down in the middle, and arrives at nothing slowly', () => {
    expect(fadeGain(0)).toBe(1)
    expect(fadeGain(0.5)).toBeCloseTo(0.5, 12)
    expect(fadeGain(1)).toBe(0)
    expect(fadeGain(-1)).toBe(1)
    expect(fadeGain(2)).toBe(0)
    // A tenth of the way in it is barely down, and a tenth from the end barely there: no step at either end.
    expect(fadeGain(0.1)).toBeGreaterThan(0.97)
    expect(fadeGain(0.9)).toBeLessThan(0.03)
    const steps = Array.from({ length: 101 }, (_, step) => fadeGain(step / 100))
    expect(steps).toEqual([...steps].sort((a, b) => b - a))
  })

  it('takes a fade in whole seconds within its bounds, and knows the passes it plays into', () => {
    expect(clampFadeSec(20.4)).toBe(20)
    expect(clampFadeSec(0)).toBe(BOUNCE_FADE_MIN_SEC)
    expect(clampFadeSec(-5)).toBe(BOUNCE_FADE_MIN_SEC)
    expect(clampFadeSec(1000)).toBe(BOUNCE_FADE_MAX_SEC)
    expect(clampFadeSec(Number.NaN)).toBe(BOUNCE_FADE_SEC)
    expect(fadePasses(0)).toBe(0)
    expect(fadePasses(20)).toBe(1)
    expect(fadePasses(LOOP_LENGTH_SEC)).toBe(1)
    expect(fadePasses(LOOP_LENGTH_SEC + 1)).toBe(2)
    // A short piece comes round several times under one fade.
    expect(fadePasses(20, 8)).toBe(3)
  })

  it('turns the end of the audio down to nothing where it lies, and cuts what comes after', () => {
    const audio = planar(tone(10 * SAMPLE_RATE, () => 0.5), tone(10 * SAMPLE_RATE, () => -0.5))
    const faded = fadeOut(audio, 8, 4)
    expect(faded.channels.map((channel) => channel.length)).toEqual([8 * SAMPLE_RATE, 8 * SAMPLE_RATE])
    const [left, right] = faded.channels
    // Untouched up to where the fade starts.
    expect(left[4 * SAMPLE_RATE - 1]).toBe(0.5)
    expect(left[6 * SAMPLE_RATE - 1]).toBeCloseTo(0.25, 6)
    expect(right[6 * SAMPLE_RATE - 1]).toBeCloseTo(-0.25, 6)
    // The last frame is silence: the file has an end.
    expect(left[8 * SAMPLE_RATE - 1]).toBe(0)
    expect(right[8 * SAMPLE_RATE - 1]).toBe(-0)
    // The same samples: a render of many passes is not held twice.
    expect(left.buffer).toBe(audio.channels[0].buffer)
    // A fade longer than the audio takes all of it.
    const short = fadeOut(planar(tone(SAMPLE_RATE, () => 0.5)), 1, 4)
    expect(short.channels[0]).toHaveLength(SAMPLE_RATE)
    expect(short.channels[0][SAMPLE_RATE / 2 - 1]).toBeCloseTo(0.25, 6)
    expect(short.channels[0][SAMPLE_RATE - 1]).toBe(0)
  })

  it('plays every pass whole, plays on into the next under the fade, and ends where the fade does', async () => {
    const { live } = await build()
    await arrange(live)
    render = steady
    const result = await bounce(live, { devices, createContext, shape: 'fade-out', passes: 2, fadeSec: 2 })
    const [ctx] = offline
    // The two passes and the fade, and no tail after it.
    expect(ctx.length).toBe((2 * LOOP_LENGTH_SEC + 2) * SAMPLE_RATE)
    // The third pass begins under the fade: its strokes that start before the fade is over are there.
    expect(startsOf(ctx)).toEqual([
      ...[0, 1].flatMap((pass) => [0, 1.5, 2.5].map((startSec) => pass * LOOP_LENGTH_SEC + startSec)),
      2 * LOOP_LENGTH_SEC,
      2 * LOOP_LENGTH_SEC + 1.5,
    ])
    expect(result).toMatchObject({ shape: 'fade-out', passes: 2, fadeSec: 2 })
    expect(result.passSec).toBe(2 * LOOP_LENGTH_SEC + 2)
    expect(result.durationSec).toBe(2 * LOOP_LENGTH_SEC + 2)
    const [left] = result.audio.channels
    expect(left).toHaveLength((2 * LOOP_LENGTH_SEC + 2) * SAMPLE_RATE)
    // Full level to the end of the last pass, half-way down a second later, silence on the last frame.
    expect(left[0]).toBe(0.25)
    expect(left[2 * LOOP_LENGTH_SEC * SAMPLE_RATE - 1]).toBe(0.25)
    expect(left[(2 * LOOP_LENGTH_SEC + 1) * SAMPLE_RATE - 1]).toBeCloseTo(0.125, 6)
    expect(left[left.length - 1]).toBe(0)
    expect(result.peak).toBe(0.25)
    expect(readWavInfo(result.wav).frames).toBe((2 * LOOP_LENGTH_SEC + 2) * SAMPLE_RATE)
  })

  it('fades for twenty seconds unless told, and no other shape has a fade', async () => {
    const { live } = await build()
    await arrange(live)
    render = steady
    const result = await renderBounce(live, { devices, createContext, shape: 'fade-out' })
    expect(result.fadeSec).toBe(BOUNCE_FADE_SEC)
    expect(result.durationSec).toBe(LOOP_LENGTH_SEC + BOUNCE_FADE_SEC)
    expect(offline[0].length).toBe((LOOP_LENGTH_SEC + BOUNCE_FADE_SEC) * SAMPLE_RATE)
    // Out of bounds, it is the nearest fade there may be.
    const long = await renderBounce(live, { devices, createContext, shape: 'fade-out', fadeSec: 900 })
    expect(long.fadeSec).toBe(BOUNCE_FADE_MAX_SEC)
    // 120 s of fade are three and three quarter passes: the piece comes round under it.
    expect(startsOf(offline[1])).toHaveLength(15)
    for (const shape of ['one-shot', 'loop'] as const) {
      const plain = await renderBounce(live, { devices, createContext, shape, fadeSec: 30 })
      expect(plain.fadeSec).toBe(0)
      const [left] = plain.audio.channels
      expect(left[left.length - 1]).not.toBe(0)
    }
  })

  it('draws the chances of the passes under the fade from the seed, as the piece would play them', async () => {
    const { live } = await build()
    await live.loadSample(7, new ArrayBuffer(4))
    await edit(live, { type: 'transport.seed', seed: 7 })
    await paint(live, clip('sure', 7, 0), clip('maybe', 7, 4, { chance: 0.5 }))
    await renderBounce(live, { devices, createContext, shape: 'fade-out', passes: 3, fadeSec: 2 * LOOP_LENGTH_SEC })
    expect(startsOf(offline[0])).toEqual(
      Array.from({ length: 5 }, (_, pass) => pass).flatMap((pass) => [
        pass * LOOP_LENGTH_SEC,
        ...(soundsOnPass({ id: 'maybe', chance: 0.5 }, pass, 7) ? [pass * LOOP_LENGTH_SEC + 4] : []),
      ]),
    )
  })

  it('lets a sound on a lane of its own come round under the fade at its own length', async () => {
    const { live } = await build()
    await live.loadSample(7, new ArrayBuffer(4))
    await live.loadSample(9, new ArrayBuffer(4))
    await paint(live, clip('field', 7, 1), clip('lane', 9, 0))
    await edit(live, { type: 'track.loop', id: brushTrackName(9), lengthSec: 38 })
    await renderBounce(live, { devices, createContext, shape: 'fade-out', passes: 1, fadeSec: 10 })
    // The file is 42 s: the field's stroke comes again at 33 s and the lane's at 38 s, both inside the fade.
    expect(startsOf(offline[0])).toEqual([0, 1, 33, 38])
    await renderBounce(live, { devices, createContext, shape: 'fade-out', passes: 1, fadeSec: 5 })
    expect(startsOf(offline[1])).toEqual([0, 1, 33])
  })

  it('holds a latched note through the fade, and plays the chords on under it', async () => {
    const { live } = await build()
    render = (ctx) => {
      for (const held of [...holds].sort((a, b) => a.timeSec - b.timeSec)) void held.send()
      return steady(ctx)
    }
    const result = await bounce(live, {
      devices,
      createContext,
      hold,
      shape: 'fade-out',
      passes: 2,
      fadeSec: 10,
      notes: { held: [{ note: 48, gain: null }], chords: null },
    })
    expect(offline[0].length).toBe((2 * LOOP_LENGTH_SEC + 10) * SAMPLE_RATE)
    expect(result.passSec).toBe(2 * LOOP_LENGTH_SEC + 10)
    // The note goes on at the start; its release falls on the file's end, in silence, and is not rendered.
    expect(holds).toEqual([])

    const scale = { root: 0, scale: 'major' } as const
    const asked: number[] = []
    const chords = (round: number) => {
      asked.push(round)
      return chordParameters(DEFAULT_CHORDS, scale)
    }
    await bounce(live, { devices, createContext, hold, shape: 'fade-out', passes: 2, fadeSec: 10, notes: { held: [], chords } })
    // A round a pass: the third begins under the fade.
    expect(new Set(asked)).toEqual(new Set([0, 1, 2]))
  })

  it('has no file for a silent mix', async () => {
    const { live } = await build()
    await arrange(live)
    render = (ctx) => rendered(ctx, () => BOUNCE_SILENCE_FLOOR / 2)
    await expect(bounce(live, { devices, createContext, shape: 'fade-out' })).rejects.toThrow(/silent or muted/)
  })
})

describe('a bounce that comes in slowly', () => {
  /** One level all the way, so what a fade does to it is the fade alone. */
  const steady = (ctx: MockOfflineAudioContext): MockAudioBuffer => rendered(ctx, () => 0.25)
  /** The engine a render built, to read what it was told to play. */
  async function rendering() {
    const { LiveEngine } = await import('./live-engine')
    const built = vi.spyOn(LiveEngine, 'build')
    return {
      score: async () => {
        const engine = (await built.mock.results[built.mock.results.length - 1].value) as LiveEngine
        return engine.document.score
      },
      restore: () => built.mockRestore(),
    }
  }
  const insertsOf = (score: Score, track: string): string[] =>
    score.tracks.find((each) => each.id === track)?.strip.inserts.map((insert) => insert.id) ?? []
  const fadesOf = (score: Score): Record<string, [number, number]> =>
    Object.fromEntries(
      score.lanes
        .filter((lane) => lane.id.endsWith('-fade-in-level'))
        .map((lane) => [
          lane.id.replace('-fade-in-level', ''),
          [lane.breakpoints[0].timeSec, lane.breakpoints[lane.breakpoints.length - 1].timeSec],
        ]),
    )
  /** `arrange`'s strokes on the field: `a` at the top, `c` in the middle, `b` at the bottom. */
  const heights = new Map([
    ['a', 1],
    ['b', 22],
    ['c', 11],
  ])

  it('turns the whole file up from silence, and is no longer for it', async () => {
    const { live } = await build()
    await arrange(live)
    render = steady
    const plain = await bounce(live, { devices, createContext })
    const result = await bounce(live, { devices, createContext, fadeIn: 'whole', fadeInSec: 2 })
    expect(result).toMatchObject({ shape: 'one-shot', fadeIn: 'whole', fadeInSec: 2, fadeInLayers: 0 })
    expect(plain).toMatchObject({ fadeIn: 'off', fadeInSec: 0, fadeInLayers: 0 })
    expect(result.durationSec).toBe(plain.durationSec)
    expect(offline[1].length).toBe(offline[0].length)
    const [left, right] = result.audio.channels
    expect(left[0]).toBe(0)
    expect(left[SAMPLE_RATE]).toBeCloseTo(0.125, 6)
    expect(right[SAMPLE_RATE]).toBeCloseTo(0.125, 6)
    expect(left[2 * SAMPLE_RATE]).toBe(0.25)
    // The strokes are where they were: the piece plays as it is under the fade.
    expect(offline[1].sources.map((source) => source.startCalls.calls[0]?.[0])).toEqual(
      offline[0].sources.map((source) => source.startCalls.calls[0]?.[0]),
    )
  })

  it('takes thirty seconds unless told, and never longer than the passes', async () => {
    const { live } = await build()
    await arrange(live)
    render = steady
    const unset = await bounce(live, { devices, createContext, fadeIn: 'whole' })
    expect(unset.fadeInSec).toBe(FADE_IN_SEC)
    const long = await bounce(live, { devices, createContext, fadeIn: 'whole', fadeInSec: 500 })
    expect(long.fadeInSec).toBe(LOOP_LENGTH_SEC)
    const longer = await bounce(live, { devices, createContext, fadeIn: 'whole', fadeInSec: 500, passes: 5 })
    expect(longer.fadeInSec).toBe(FADE_IN_MAX_SEC)
  })

  it('comes in and fades out in one file: the passes and the fade-out long', async () => {
    const { live } = await build()
    await arrange(live)
    render = steady
    const result = await bounce(live, {
      devices,
      createContext,
      shape: 'fade-out',
      passes: 2,
      fadeSec: 2,
      fadeIn: 'whole',
      fadeInSec: 4,
    })
    expect(result).toMatchObject({ shape: 'fade-out', fadeSec: 2, fadeIn: 'whole', fadeInSec: 4 })
    expect(result.durationSec).toBe(2 * LOOP_LENGTH_SEC + 2)
    const [left] = result.audio.channels
    expect(left[0]).toBe(0)
    expect(left[2 * SAMPLE_RATE]).toBeCloseTo(0.125, 6)
    expect(left[4 * SAMPLE_RATE]).toBe(0.25)
    expect(left[2 * LOOP_LENGTH_SEC * SAMPLE_RATE - 1]).toBe(0.25)
    expect(left[left.length - 1]).toBe(0)
  })

  it('leaves a loop as it is: its start follows its end', async () => {
    const { live } = await build()
    await arrange(live)
    render = steady
    const made = await rendering()
    const result = await bounce(live, { devices, createContext, shape: 'loop', fadeIn: 'layers', fadeInSec: 8, heights })
    expect(result).toMatchObject({ shape: 'loop', fadeIn: 'off', fadeInSec: 0, fadeInLayers: 0 })
    expect(result.audio.channels[0][0]).toBe(0.25)
    expect(fadesOf(await made.score())).toEqual({})
    const whole = await bounce(live, { devices, createContext, shape: 'loop', fadeIn: 'whole', fadeInSec: 8 })
    expect(whole.fadeIn).toBe('off')
    expect(whole.audio.channels[0][0]).toBe(0.25)
    made.restore()
  })

  it('brings the piece in by layer: each band of the field on a fade of its own, ahead of its effects', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    brush(live, 7).track.strip.addInsert(await live.engine.devices.create('delay', asAudioContext(ctx)))
    render = steady
    await bounce(live, { devices, createContext })
    const made = await rendering()
    const result = await bounce(live, { devices, createContext, fadeIn: 'layers', fadeInSec: 8, heights })
    const score = await made.score()
    made.restore()

    expect(result).toMatchObject({ shape: 'one-shot', fadeIn: 'layers', fadeInSec: 8, fadeInLayers: 3 })
    // The back from the start, the front half-way through its fade, the middle half-way through the front's.
    expect(fadesOf(score)).toEqual({ 'brush-7': [0, 4], 'brush-10': [2, 6], 'brush-9': [4, 8] })
    // Sound 7 is painted at the top and at the bottom: its top stroke plays on a track of its own.
    const clipsOn = (track: string) =>
      (score.tracks.find((each) => each.id === track) as { clips: Clip[] }).clips.map((played) => [
        played.id,
        played.sourceId,
      ])
    expect(clipsOn('brush-7')).toEqual([['b', '7']])
    expect(clipsOn('brush-10')).toEqual([['a', '10']])
    expect(clipsOn('brush-9')).toEqual([['c', '9']])
    // The fade is a trim after the sound's own, so a level drawn on the stroke still plays under it.
    expect(insertsOf(score, 'brush-7')).toEqual(['brush-7-trim', 'brush-7-fade-in'])
    expect(insertsOf(score, 'brush-10')).toEqual(['brush-10-trim', 'brush-10-fade-in'])
    const fade = score.lanes.find((lane) => lane.id === 'brush-10-fade-in-level')
    expect(fade?.target).toEqual({ kind: 'device', device: 'brush-10-fade-in', param: 'gainDb' })
    const own = score.lanes.find((lane) => lane.id === brushLaneId(7))?.breakpoints
    expect(own?.map((point) => [point.timeSec, point.value])).toEqual(level.map((point) => [point.timeSec, point.value]))
    expect(score.lanes.find((lane) => lane.id === brushLaneId(10))?.breakpoints).toEqual(own)
    // The whole file is not turned up as well: the layers are the fade.
    expect(result.audio.channels[0][0]).toBe(0.25)

    const [plain, layered] = offline
    // Every stroke starts where it did, and the sound's effect is on both of its tracks.
    expect(layered.sources.map((source) => source.startCalls.calls[0]?.[0]).sort()).toEqual([0, 1.5, 2.5])
    expect(plain.delays.length).toBeGreaterThan(0)
    expect(layered.delays).toHaveLength(2 * plain.delays.length)
    // The instrument does not play: it is left alone.
    expect(insertsOf(score, 'synth')).toEqual([])
  })

  it('leaves a sound that is gone silent by layer too, under its own number and not a layer’s track', async () => {
    const { live } = await build()
    await live.loadSample(9, new ArrayBuffer(4))
    // Sound 7 has no audio (a take this browser no longer keeps) and is painted at the top and at the bottom.
    await paint(live, clip('a', 7, 0), clip('b', 7, 1.5), clip('c', 9, 2.5, { durationSec: 1.5 }))
    render = steady
    const gone = (sampleId: number) => sampleId === 7
    expect((await bounce(live, { devices, createContext, gone })).silent).toEqual([7])

    const result = await bounce(live, { devices, createContext, gone, fadeIn: 'layers', fadeInSec: 8, heights })
    expect(result.fadeInLayers).toBe(3)
    expect(result.silent).toEqual([7])
    // Not known to be gone, it is still waited for.
    await expect(
      bounce(live, { devices, createContext, fadeIn: 'layers', fadeInSec: 8, heights }),
    ).rejects.toThrow(/still loading/)
  })

  it('is one layer without the strokes’ heights', async () => {
    const { live } = await build()
    await arrange(live)
    render = steady
    const made = await rendering()
    const result = await bounce(live, { devices, createContext, fadeIn: 'layers', fadeInSec: 8 })
    expect(result.fadeInLayers).toBe(1)
    expect(fadesOf(await made.score())).toEqual({ 'brush-7': [0, 8], 'brush-9': [0, 8] })
    made.restore()
  })

  it('brings held notes and chords in with the first layer', async () => {
    const { live } = await build()
    await arrange(live)
    render = renderWithNotes
    const made = await rendering()
    const result = await bounce(live, {
      devices,
      createContext,
      hold,
      fadeIn: 'layers',
      fadeInSec: 8,
      heights,
      notes: { held: [{ note: 48, gain: null }], chords: null },
    })
    const score = await made.score()
    expect(result.fadeInLayers).toBe(3)
    expect(insertsOf(score, 'synth')).toEqual(['synth-fade-in'])
    expect(fadesOf(score).synth).toEqual([0, 4])

    // On an empty field the instrument is all there is: it takes the whole time.
    holds = []
    const { live: empty } = await build()
    const alone = await bounce(empty, {
      devices,
      createContext,
      hold,
      fadeIn: 'layers',
      fadeInSec: 8,
      notes: { held: [{ note: 48, gain: null }], chords: null },
    })
    expect(alone.fadeInLayers).toBe(0)
    expect(fadesOf(await made.score())).toEqual({ synth: [0, 8] })
    made.restore()
  })
})

describe('a bounce of a merged channel', () => {
  /** The engine a render built, to read what it was told to play. */
  async function rendering() {
    const { LiveEngine } = await import('./live-engine')
    const built = vi.spyOn(LiveEngine, 'build')
    return {
      engine: async () => (await built.mock.results[built.mock.results.length - 1].value) as LiveEngine,
      restore: () => built.mockRestore(),
    }
  }
  const feeds = (score: Score): Record<string, string> =>
    Object.fromEntries(
      [...score.tracks, ...score.groups]
        .filter((owner) => owner.id.startsWith('brush-') || owner.id.startsWith('channel-'))
        .map((owner) => [owner.id, owner.destination.kind === 'group' ? owner.destination.id : 'master']),
    )

  /** `arrange`'s two sounds, the second merged into the first, with a filter on the bus they share. */
  async function merged(ctx: MockAudioContext, live: LiveEngine, arranged = false): Promise<void> {
    if (!arranged) await arrange(live)
    await edit(live, { type: 'batch', ops: mergeOps(live.document.score, 9, 7, 'into'), label: 'Merge' })
    const bus = live.channelBus(7)
    if (!bus) throw new Error('no bus for the merged channel')
    bus.strip.setLevel(0.4)
    bus.strip.setPan(-0.5)
    bus.strip.addInsert(
      await live.engine.devices.create('filter', asAudioContext(ctx), { params: { frequency: 400 } }),
    )
  }

  it('captures the bus the sounds share, and which sounds feed it', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const apart = captureMix(live)
    expect(apart.channels).toEqual([])
    expect(apart.brushes.map((each) => each.channel)).toEqual([undefined, undefined])

    await merged(ctx, live, true)
    const mix = captureMix(live)
    expect(mix.brushes.map((each) => [each.sampleId, each.channel])).toEqual([
      [7, 7],
      [9, 7],
    ])
    expect(mix.channels).toEqual([
      {
        sampleId: 7,
        strip: { inputGain: 1, level: 0.4, pan: -0.5, mute: false, solo: false },
        effects: [expect.objectContaining({ id: 'filter', params: expect.objectContaining({ frequency: 400 }) })],
      },
    ])
    // Each sound's own track has nothing set, and its strokes and level lane are its own still.
    expect(mix.brushes.map((each) => each.strip.level)).toEqual([1, 1])
    expect(mix.brushes.map((each) => each.clips.map((placed) => placed.id))).toEqual([['a', 'b'], ['c']])
    expect(mix.brushes[0].automation).toHaveLength(2)
    expect(mix.brushes.map((each) => each.effects)).toEqual([[], []])
  })

  it('cuts the mix to one channel: the sounds merged into it and its bus, and nothing of the master', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    live.setMasterGain(0.5)
    const apart = captureMix(live)
    const alone = channelMix(apart, 9)
    expect(alone.brushes.map((each) => each.sampleId)).toEqual([9])
    expect(alone.channels).toEqual([])
    expect(alone.masterEffects).toEqual([])
    expect(alone.masterLevel).toBe(1)
    expect(alone.vibe.amount).toBe(0)
    // The bus all painted sound runs through stays, and so does the instrument (it is not played).
    expect(alone.clips).toEqual(apart.clips)

    await merged(ctx, live, true)
    const joined = captureMix(live)
    for (const sampleId of [7, 9]) {
      const one = channelMix(joined, sampleId)
      expect(one.brushes.map((each) => each.sampleId)).toEqual([7, 9])
      expect(one.channels?.map((bus) => bus.sampleId)).toEqual([7])
    }
    expect(() => channelMix(joined, 11)).toThrow('Sound 11 has no strokes in the piece')
  })

  it('renders one channel when asked: no other sound, and the Master fader at 1', async () => {
    const { live } = await build()
    await arrange(live)
    const made = await rendering()
    await bounce(live, { devices, createContext, channelOf: 9 })
    const offlineEngine = await made.engine()
    made.restore()
    const { score } = offlineEngine.document
    expect(score.tracks.filter((track) => track.id.startsWith('brush-')).map((track) => track.id)).toEqual(['brush-9'])
    expect(score.master.level).toBe(1)
  })

  it('builds the bus for the file: both sounds through one chain, at the bus’s level', async () => {
    const { ctx, live } = await build()
    await merged(ctx, live)
    const made = await rendering()
    await bounce(live, { devices, createContext })
    const offlineEngine = await made.engine()
    made.restore()

    const { score } = offlineEngine.document
    expect(feeds(score)).toEqual({ 'brush-7': 'channel-7', 'brush-9': 'channel-7', 'channel-7': 'clips' })
    // One filter for the two sounds, not one each.
    const [rendered] = offline
    expect(rendered.filters).toHaveLength(1)
    expect(rendered.filters[0].frequency.value).toBe(400)
    // The bus's fader and pan are set outright at the start, as every strip's are.
    const settings = [...rendered.gains, ...rendered.panners].flatMap((node) =>
      ('pan' in node ? node.pan : node.gain).events.filter(
        (event) => event.method === 'setTargetAtTime' && event.args[2] === 0,
      ),
    )
    expect(settings.map((event) => event.args)).toEqual(
      expect.arrayContaining([
        [0.4, 0, 0],
        [-0.5, 0, 0],
      ]),
    )
  })

  it('keeps every track of a sound that comes in by layer on the bus its sound feeds', async () => {
    const { ctx, live } = await build()
    await merged(ctx, live)
    render = (context) => {
      const buffer = new MockAudioBuffer(2, context.length, context.sampleRate)
      for (const channel of [0, 1]) buffer.getChannelData(channel).fill(0.25)
      return buffer
    }
    const made = await rendering()
    // `arrange`'s strokes on the field: `a` at the top, `c` in the middle, `b` at the bottom.
    const heights = new Map([
      ['a', 1],
      ['b', 22],
      ['c', 11],
    ])
    await bounce(live, { devices, createContext, fadeIn: 'layers', fadeInSec: 8, heights })
    const offlineEngine = await made.engine()
    made.restore()
    // Sound 7 is painted at the top and at the bottom: its top stroke plays on a track of its own, into the same bus.
    expect(feeds(offlineEngine.document.score)).toEqual({
      'brush-7': 'channel-7',
      'brush-9': 'channel-7',
      'brush-10': 'channel-7',
      'channel-7': 'clips',
    })
    expect(offline[offline.length - 1].filters).toHaveLength(1)
  })
})

describe('bounce over many passes', () => {
  const startsOf = (ctx: MockOfflineAudioContext): number[] =>
    ctx.sources.map((source) => source.startCalls.calls[0]?.[0] as number).sort((a, b) => a - b)

  it('renders the passes end to end from the first, then the tail', async () => {
    const { live } = await build()
    await arrange(live)
    const result = await bounce(live, { devices, createContext, passes: 3 })
    const [ctx] = offline
    expect(result.passes).toBe(3)
    expect(result.arrangementSec).toBe(2 * LOOP_LENGTH_SEC + 4)
    expect(ctx.length).toBe((2 * LOOP_LENGTH_SEC + 4 + BOUNCE_TAIL_MAX_SEC) * SAMPLE_RATE)
    expect(startsOf(ctx)).toEqual(
      [0, 1, 2].flatMap((pass) => [0, 1.5, 2.5].map((startSec) => pass * LOOP_LENGTH_SEC + startSec)),
    )
    // One pass is what it always was.
    const one = await bounce(live, { devices, createContext })
    expect(one.passes).toBe(1)
    expect(startsOf(offline[1])).toEqual([0, 1.5, 2.5])
  })

  it('plays a stroke left to chance on the passes the seed gives it, the same in every export', async () => {
    const { live } = await build()
    await live.loadSample(7, new ArrayBuffer(4))
    await paint(live, clip('sure', 7, 0), clip('maybe', 7, 4, { chance: 0.5 }))
    const exported = async (seed: number) => {
      await edit(live, { type: 'transport.seed', seed })
      await bounce(live, { devices, createContext, passes: 12 })
      return startsOf(offline[offline.length - 1])
    }
    const expected = (seed: number) =>
      Array.from({ length: 12 }, (_, pass) => pass).flatMap((pass) => [
        pass * LOOP_LENGTH_SEC,
        ...(soundsOnPass({ id: 'maybe', chance: 0.5 }, pass, seed) ? [pass * LOOP_LENGTH_SEC + 4] : []),
      ])
    const seven = await exported(7)
    expect(seven).toEqual(expected(7))
    expect(seven.length).toBeGreaterThan(12)
    expect(seven.length).toBeLessThan(24)
    expect(await exported(8)).toEqual(expected(8))
    expect(expected(8)).not.toEqual(expected(7))
    expect(await exported(7)).toEqual(seven)
  })

  it('says so when no stroke sounds on the passes asked for', async () => {
    const { live } = await build()
    await live.loadSample(7, new ArrayBuffer(4))
    await edit(live, { type: 'transport.seed', seed: 7 })
    const silent = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'].find(
      (id) => !soundsOnPass({ id, chance: 0.5 }, 0, 7) && soundsOnPass({ id, chance: 0.5 }, 1, 7),
    )
    if (!silent) throw new Error('no stroke id here sits the first pass out and sounds on the second')
    await paint(live, clip(silent, 7, 0, { chance: 0.5 }))
    await expect(bounce(live, { devices, createContext })).rejects.toThrow(
      'Nothing to export: no stroke sounds on these passes. Export more passes, or try another seed.',
    )
    const two = await bounce(live, { devices, createContext, passes: 2 })
    expect(startsOf(offline[offline.length - 1])).toEqual([LOOP_LENGTH_SEC])
    expect(two.arrangementSec).toBe(LOOP_LENGTH_SEC + 2)
  })

  it('holds a latched note over all of them and lets go at the end of the last', async () => {
    const { live } = await build()
    render = renderWithNotes
    const result = await bounce(live, {
      devices,
      createContext,
      hold,
      passes: 3,
      notes: { held: [{ note: 48, gain: null }], chords: null },
    })
    expect(result.passSec).toBe(3 * LOOP_LENGTH_SEC)
    expect(offline[0].length).toBe((3 * LOOP_LENGTH_SEC + BOUNCE_TAIL_MAX_SEC) * SAMPLE_RATE)
    expect(holds).toHaveLength(1)
    expect(holds[0].timeSec).toBeGreaterThan(3 * LOOP_LENGTH_SEC - 0.01)
    expect(holds[0].timeSec).toBeLessThan(3 * LOOP_LENGTH_SEC)
  })

  it('plays chords that drift round by round, as the plan it is handed has them', async () => {
    const { live } = await build()
    const scale = { root: 0, scale: 'major' } as const
    const drift = chordDrift({ ...DEFAULT_CHORDS, drift: true }, scale, 7)
    const asked: number[] = []
    const chords = (round: number) => {
      asked.push(round)
      return chordParameters(drift(round), scale)
    }
    render = renderWithNotes
    await bounce(live, { devices, createContext, hold, passes: 3, notes: { held: [], chords } })
    // The four chords take the loop's length to come round: a round a pass.
    expect(new Set(asked)).toEqual(new Set([0, 1, 2]))
    const planned = planNotes({ held: [], chords }, 3 * LOOP_LENGTH_SEC, SINE_KEY_GAIN)
    const still = planNotes(
      { held: [], chords: chordParameters(DEFAULT_CHORDS, scale) },
      3 * LOOP_LENGTH_SEC,
      SINE_KEY_GAIN,
    )
    expect(planned.map((event) => event.noteId)).not.toEqual(still.map((event) => event.noteId))
    expect(posted(offline[0].workletNodes[1])).toEqual(
      planned.map((event) =>
        event.on
          ? { type: 'note-on', noteId: event.noteId, frequency: event.frequency, gain: event.gain }
          : { type: 'note-off', noteId: event.noteId },
      ),
    )
  })

  it('takes a whole number of passes from 1 to the most there may be', async () => {
    const { live } = await build()
    await arrange(live)
    expect((await bounce(live, { devices, createContext, passes: 0 })).passes).toBe(1)
    expect((await bounce(live, { devices, createContext, passes: 2.4 })).passes).toBe(2)
  })
})

describe('bounce with the instrument', () => {
  const drone = { held: [{ note: 48, gain: null }], chords: null }

  it('reads what the keys play off the running engine', async () => {
    const { ctx, live } = await build()
    live.synth.device.setParam('gain', 0.5)
    live.synth.strip.setLevel(0.6)
    live.synth.strip.addInsert(await live.engine.devices.create('filter', asAudioContext(ctx)))
    const { instrument } = captureMix(live)
    expect(instrument).toMatchObject({
      id: BUILT_IN_INSTRUMENT,
      params: { gain: 0.5 },
      keyGain: SINE_KEY_GAIN,
      sample: null,
    })
    expect(instrument.strip.level).toBe(0.6)
    expect(instrument.effects.map((effect) => effect.id)).toEqual(['filter'])
  })

  it('renders one loop of a held note on an empty field, and lets go at its end', async () => {
    const { live } = await build()
    live.synth.device.setParam('gain', 0.5)
    render = renderWithNotes
    const result = await bounce(live, { devices, createContext, hold, notes: drone })

    expect(result.arrangementSec).toBe(0)
    expect(result.passSec).toBe(LOOP_LENGTH_SEC)
    const [ctx] = offline
    expect(ctx.length).toBe((LOOP_LENGTH_SEC + BOUNCE_TAIL_MAX_SEC) * SAMPLE_RATE)
    // The sine core under the keys (after the audition core, and before the plate) starts on the live one's settings.
    const sine = ctx.workletNodes[1]
    const options = sine.options?.processorOptions as { params: [number, number][] }
    expect(options.params).toContainEqual([expect.any(Number), 0.5])
    // On before rendering starts; off held for the block the pass ends on.
    expect(holds).toHaveLength(1)
    const endBlock = (LOOP_LENGTH_SEC * SAMPLE_RATE) / RENDER_QUANTUM_FRAMES
    expect(holds[0].timeSec).toBeCloseTo(((endBlock - 0.5) * RENDER_QUANTUM_FRAMES) / SAMPLE_RATE, 9)
    expect(posted(sine)).toEqual([
      { type: 'note-on', noteId: 48, frequency: midiToFrequency(48), gain: SINE_KEY_GAIN },
      { type: 'note-off', noteId: 48 },
    ])
    // Each group is followed by a sync: the render waits for its answer before it goes on.
    // When the render is done the instrument is told to stop.
    expect(allPosted(sine).map((message) => message.type)).toEqual([
      'note-on',
      'sync',
      'note-off',
      'sync',
      'dispose',
    ])
  })

  it('plays as far as the strokes reach when that is past the loop', async () => {
    const { live } = await build()
    await arrange(live)
    const short = await bounce(live, { devices, createContext, hold, notes: drone })
    expect(short.passSec).toBe(LOOP_LENGTH_SEC)
    expect(offline[0].sources).toHaveLength(3)

    await paint(live, clip('far', 7, 38))
    holds = []
    const long = await bounce(live, { devices, createContext, hold, notes: drone })
    expect(long.passSec).toBe(40)
    expect(offline[1].length).toBe((40 + BOUNCE_TAIL_MAX_SEC) * SAMPLE_RATE)
    expect(holds[0].timeSec).toBeGreaterThan(39.99)
    expect(holds[0].timeSec).toBeLessThan(40)
  })

  it('sends the chords to the instrument in order, one hold a block', async () => {
    const { live } = await build()
    const chords = chordParameters(DEFAULT_CHORDS, { root: 0, scale: 'major' })
    render = renderWithNotes
    await bounce(live, { devices, createContext, hold, notes: { held: [], chords } })

    const planned = planNotes({ held: [], chords }, LOOP_LENGTH_SEC, SINE_KEY_GAIN)
    expect(planned.length).toBeGreaterThan(10)
    const times = holds.map((held) => held.timeSec)
    expect(new Set(times).size).toBe(times.length)
    expect(posted(offline[0].workletNodes[1])).toEqual(
      planned.map((event) =>
        event.on
          ? { type: 'note-on', noteId: event.noteId, frequency: event.frequency, gain: event.gain }
          : { type: 'note-off', noteId: event.noteId },
      ),
    )
  })

  it('puts the picked instrument on the keys with its settings, its strip, its effects and its sound', async () => {
    const { ctx, live } = await build()
    await arrange(live)
    const pads = registerPad(live)
    const withSamples = { ...devices, sampleInstruments: new Set(['pad']) }
    try {
      await live.setInstrument('pad')
      live.synth.device.setParam('volume', 0.3)
      live.synth.strip.setLevel(0.6)
      live.synth.strip.addInsert(
        await live.engine.devices.create('filter', asAudioContext(ctx), { params: { frequency: 800 } }),
      )
      live.setInstrumentSample(7)

      render = renderWithNotes
      await bounce(live, { devices: withSamples, createContext, hold, notes: drone })

      // One made to try the pick and taken down, the live one, and the render's.
      expect(pads).toHaveLength(3)
      const [, playing, rendered] = pads
      expect(rendered.context).toBe(offline[0])
      expect(rendered.params).toEqual({ volume: 0.3 })
      // A library instrument takes a key press as velocity.
      expect(rendered.notes).toEqual([
        `on 48 ${midiToFrequency(48).toFixed(1)} ${INSTRUMENT_KEY_GAIN}`,
        'off 48',
      ])
      expect(rendered.loadSample).toHaveBeenCalledTimes(1)
      expect(offline[0].filters).toHaveLength(1)
      expect(offline[0].filters[0].frequency.value).toBe(800)
      const levels = offline[0].gains.flatMap((node) =>
        node.gain.events.filter((event) => event.method === 'setTargetAtTime'),
      )
      expect(levels.map((event) => event.args)).toContainEqual([0.6, 0, 0])
      // The render's instrument goes with its engine; the live one is untouched.
      expect(rendered.dispose).toHaveBeenCalled()
      expect(playing.dispose).not.toHaveBeenCalled()
      expect(playing.notes).toEqual([])
      // The arrangement that plays is not the one that was rendered: it has no new step to undo.
      expect(instrumentOf(live.document.score)).toMatchObject({ deviceId: 'pad' })
    } finally {
      await live.close()
    }
  })

  it('does not rewire a render part-way through, however long it takes', async () => {
    vi.useFakeTimers()
    configureMocks({ advanceTimers: vi.advanceTimersByTimeAsync })
    const { live } = await build()
    await arrange(live)
    registerPad(live)
    try {
      await live.setInstrument('pad')
      const disconnects = (offlineCtx: MockOfflineAudioContext): number =>
        offlineCtx.workletNodes.reduce((count, node) => count + node.disconnectCalls.count, 0)
      let before = -1
      let after = -1
      render = (offlineCtx) => {
        before = disconnects(offlineCtx)
        // A render takes as long as it takes: longer than any tail a swap leaves ringing live.
        vi.advanceTimersByTime(10_000)
        after = disconnects(offlineCtx)
        return blip(offlineCtx)
      }
      await bounce(live, { devices, createContext, hold, notes: drone })
      expect(before).toBeGreaterThanOrEqual(0)
      expect(after).toBe(before)
    } finally {
      configureMocks({})
      vi.useRealTimers()
      await live.close()
    }
  })

  it('leaves the instrument out of a render nothing plays it in', async () => {
    const { live } = await build()
    await arrange(live)
    const pads = registerPad(live)
    try {
      await live.setInstrument('pad')
      const made = pads.length
      await bounce(live, { devices, createContext, hold })
      expect(pads).toHaveLength(made)
      expect(holds).toEqual([])
    } finally {
      await live.close()
    }
  })

  it('stops when a plug-in instrument that is playing does not load for the file', async () => {
    const { live } = await build()
    const id = 'native:VST3-Fickle Synth-5-6'
    registerPad(live, id)
    try {
      await live.setInstrument(id)
      // The second time, for the file, the host cannot load it: the library
      // hands back a stand-in that plays nothing and says why.
      const pad = live.engine.devices.describe(id)
      live.engine.devices.register(
        {
          ...pad,
          name: 'Fickle Synth',
          kind: 'native',
          create: (context, options) =>
            new MissingNativeDevice(
              context,
              id,
              options.params,
              'Fickle Synth did not load: the host could not open its file.',
              true,
            ),
        },
        { replace: true },
      )
      await expect(bounce(live, { devices, createContext, hold, notes: drone })).rejects.toThrow(
        'The export stopped: Fickle Synth did not load: the host could not open its file. It plays nothing and its settings are kept.',
      )

      // The host has gone and left a stand-in, or nothing at all.
      live.engine.devices.register({ ...pad, name: 'Fickle Synth', unavailable: true }, { replace: true })
      await expect(bounce(live, { devices, createContext, hold, notes: drone })).rejects.toThrow(
        'The export stopped: the plug-in instrument Fickle Synth is not available.',
      )
      live.engine.devices.unregister(id)
      await expect(bounce(live, { devices, createContext, hold, notes: drone })).rejects.toThrow(
        'The export stopped: the plug-in instrument Fickle Synth is not available.',
      )
    } finally {
      if (live.engine.devices.has(id)) live.engine.devices.unregister(id)
      await live.close()
    }
  })

  it('stops when the notes would play on an instrument this build does not have, and renders the strokes when nothing plays it', async () => {
    const saved = new ScoreDocument(createArrangementScore())
    saved.apply({
      type: 'device.replace',
      id: instrumentOf(saved.score)!.id,
      device: { id: 'later-1', deviceId: 'an-instrument-no-export-has', params: { tone: 1 }, bypass: false },
    })
    const { live } = await build(saved)
    try {
      await arrange(live)
      // The file would be the piece without its notes, and nothing in it would say so.
      await expect(bounce(live, { devices, createContext, hold, notes: drone })).rejects.toThrow(
        'The export stopped: this build does not have the instrument An Instrument No Export Has, so the notes it plays would be missing from the file.',
      )
      // With no notes for it, the piece is its strokes: they are rendered as they are heard.
      const { audio } = await bounce(live, { devices, createContext, hold })
      expect(audio.channels[0].length).toBeGreaterThan(0)
      expect(holds).toEqual([])
      // The piece still names the instrument, with its settings.
      expect(instrumentOf(live.document.score)).toMatchObject({ deviceId: 'an-instrument-no-export-has', params: { tone: 1 } })
    } finally {
      await live.close()
    }
  })

  it('starts a hosted instrument in the file on the state it holds, not only on its knobs', async () => {
    const { live } = await build()
    const host = new FakePluginHost()
    const client = await NativeHostClient.connect(FAKE_HOST_ADDRESS, {
      createSocket: host.createSocket,
    })
    registerNativeDevices(client, [FAKE_SYNTH], {
      registry: live.engine.devices,
      defaults: {
        processorUrl: 'https://app.example/worklets/native-bridge.js',
        pumpUrl: 'https://app.example/worklets/native-pump.js',
        createNode: mockNodeFactory,
        createWorker: () => ({ onmessage: null, postMessage: () => {}, terminate: () => {} }),
      },
    })
    const id = `native:${FAKE_SYNTH.id}`
    try {
      await live.setInstrument(id, { p1: 0.8 })
      expect(live.synth.device).toBeInstanceOf(NativeDevice)

      // The file's copy is made through the registry; this one records what it was asked for.
      const asked: Record<string, unknown>[] = []
      live.engine.devices.register(
        {
          ...live.engine.devices.describe(id),
          create: (context, options) => {
            asked.push({ ...options })
            const node = context.createGain()
            return {
              id,
              input: node,
              output: node,
              params: {},
              setParam: () => {},
              getParam: () => 0,
              bypass: false,
              latencySec: 0,
              dispose: () => node.disconnect(),
              noteOn: () => {},
              noteOff: () => {},
            }
          },
        },
        { replace: true },
      )
      render = renderWithNotes
      await bounce(live, { devices, createContext, hold, notes: drone })
      expect(asked).toHaveLength(1)
      expect(asked[0].state).toBe(FAKE_STATE)
      expect(asked[0].params).toMatchObject({ p1: 0.8 })
    } finally {
      live.engine.devices.unregister(id)
      await live.close()
      client.close()
    }
  })

  it('refuses an instrument it cannot make again, before anything is built for the file', async () => {
    const { live } = await build()
    registerPad(live)
    try {
      await live.setInstrument('pad')
      live.engine.devices.unregister('pad')
      await expect(bounce(live, { devices, createContext, hold, notes: drone })).rejects.toThrow(
        'The instrument "pad" cannot be rendered to a file.',
      )
      expect(offline[0].renderCount).toBe(0)
      expect(offline[0].workletNodes).toEqual([])
    } finally {
      await live.close()
    }
  })
})

describe('scheduleNotes', () => {
  function recorder() {
    const sent: string[] = []
    const target = {
      context: { sampleRate: SAMPLE_RATE },
      instrumentNoteOn: (noteId: number) => sent.push(`on ${noteId}`),
      instrumentNoteOff: (noteId: number) => sent.push(`off ${noteId}`),
      notesDelivered: async () => {
        sent.push('delivered')
      },
    } as unknown as LiveEngine
    return { sent, target }
  }
  const at = (timeSec: number, on: boolean, noteId: number): NoteEvent => ({
    timeSec,
    on,
    noteId,
    frequency: 220,
    gain: 0.4,
  })
  const block = RENDER_QUANTUM_FRAMES / SAMPLE_RATE
  type Held = { timeSec: number; send: () => Promise<void> }
  const blocks = (held: Held[]) => held.map((entry) => Math.round((entry.timeSec / block) * 1e6) / 1e6)

  it('sends what starts at zero at once, waits for it to land, and holds the render for the rest', async () => {
    const { sent, target } = recorder()
    const held: Held[] = []
    await scheduleNotes(target, [at(0, true, 1), at(1, true, 2), at(2, false, 1)], 10, (_c, timeSec, send) =>
      held.push({ timeSec, send }),
    )
    expect(sent).toEqual(['on 1', 'delivered'])
    // A note on a block's edge is held half a block before it, whichever way the browser rounds.
    expect(blocks(held)).toEqual([374.5, 749.5])
    await held[0].send()
    await held[1].send()
    expect(sent).toEqual(['on 1', 'delivered', 'on 2', 'delivered', 'off 1', 'delivered'])
  })

  it('puts notes that land on one block in one hold, in order, and the next block in its own', async () => {
    const { sent, target } = recorder()
    const held: Held[] = []
    // A strum: three notes inside one block, a fourth just into the next.
    const events = [
      at(1 + 0.1 * block, true, 1),
      at(1 + 0.5 * block, true, 2),
      at(1 + 0.9 * block, false, 1),
      at(1 + 1.1 * block, true, 3),
    ]
    await scheduleNotes(target, events, 10, (_c, timeSec, send) => held.push({ timeSec, send }))
    expect(blocks(held)).toEqual([375.5, 376.5])
    await held[0].send()
    // One wait for the whole group, after its last note.
    expect(sent).toEqual(['on 1', 'on 2', 'off 1', 'delivered'])
  })

  it('drops what falls at or after the end of the render', async () => {
    const { target } = recorder()
    const held: number[] = []
    await scheduleNotes(target, [at(5, false, 1), at(6, false, 2)], 5, (_c, timeSec) => held.push(timeSec))
    expect(held).toEqual([])
  })

  it('drops what would land on the block after the render’s last frame, where a browser refuses to be held', async () => {
    const { target } = recorder()
    const held: Held[] = []
    // Ten seconds are 3750 blocks to the frame. A note-off a hair under the end and one half a block before it
    // both land where the render stops; one a block earlier is still inside it.
    const events = [at(10 - 1.5 * block, false, 3), at(10 - block / 2, false, 2), at(10 - 1e-9, false, 1)]
    await scheduleNotes(target, events, 10, (_c, timeSec, send) => held.push({ timeSec, send }))
    expect(blocks(held)).toEqual([3748.5])
  })

  it('asks for no hold past the end for chords whose last note-off is worked out a hair under it', async () => {
    const { target } = recorder()
    // At 100 bpm one pass and a fade of 20 s are 58.4 s, which the beat does not divide to the bit.
    setFieldTempo(100)
    try {
      const lengthSec = (16 * 4 * 60) / 100 + 20
      const chords = chordParameters(DEFAULT_CHORDS, { root: 0, scale: 'major' })
      const events = planNotes({ held: [], chords }, lengthSec, INSTRUMENT_KEY_GAIN)
      const last = events[events.length - 1]
      // The chord that sounds at the end is let go there, by another rounding than the render's length.
      expect(last.on).toBe(false)
      expect(last.timeSec).toBeLessThan(lengthSec)
      expect(last.timeSec).toBeCloseTo(lengthSec, 9)

      const held: Held[] = []
      await scheduleNotes(target, events, lengthSec, (_c, timeSec, send) => held.push({ timeSec, send }))
      const frames = Math.ceil(lengthSec * SAMPLE_RATE)
      const past = held.filter(
        ({ timeSec }) => Math.ceil((timeSec * SAMPLE_RATE) / RENDER_QUANTUM_FRAMES) * RENDER_QUANTUM_FRAMES >= frames,
      )
      expect(past).toEqual([])
      expect(held.length).toBeGreaterThan(0)
    } finally {
      setFieldTempo(DEFAULT_BPM)
    }
  })
})

describe('holdRender', () => {
  function context(suspend: (timeSec: number) => Promise<void>) {
    const log: string[] = []
    const ctx = {
      // A rate at which the times below fall on a render block: a hold rounds up to one.
      sampleRate: 256,
      startRendering: () => Promise.reject(new Error('not rendered here')),
      suspend: (timeSec: number) => {
        log.push(`suspend ${timeSec}`)
        return suspend(timeSec)
      },
      resume: () => {
        log.push('resume')
        return Promise.resolve()
      },
    } as unknown as BaseAudioContext
    return { ctx, log }
  }
  const settle = () => new Promise((resolve) => setTimeout(resolve, 0))

  it('holds the render at the time, sends, and lets it carry on only once what was sent has landed', async () => {
    const errors: unknown[] = []
    const { ctx, log } = context(() => Promise.resolve())
    let landed = (): void => {}
    holdRender((error) => errors.push(error))(ctx, 1.5, () => {
      log.push('send')
      return new Promise<void>((resolve) => (landed = resolve))
    })
    expect(log).toEqual(['suspend 1.5'])
    await settle()
    // Still held: let go now, the notes after the first would wait for the next hold.
    expect(log).toEqual(['suspend 1.5', 'send'])
    landed()
    await settle()
    expect(log).toEqual(['suspend 1.5', 'send', 'resume'])
    expect(errors).toEqual([])
  })

  it('lets the render carry on when a send fails, and reports it', async () => {
    const errors: unknown[] = []
    const { ctx, log } = context(() => Promise.resolve())
    holdRender((error) => errors.push(error))(ctx, 1, () => Promise.reject(new Error('note failed')))
    await settle()
    expect(log).toEqual(['suspend 1', 'resume'])
    expect(errors).toEqual([new Error('note failed')])
  })

  it('reports a hold the browser refuses', async () => {
    const errors: unknown[] = []
    const { ctx, log } = context(() => Promise.reject(new Error('cannot suspend twice')))
    holdRender((error) => errors.push(error))(ctx, 1, async () => {
      log.push('send')
    })
    await settle()
    expect(log).toEqual(['suspend 1'])
    expect(errors).toEqual([new Error('cannot suspend twice')])
  })

  it('shares a block with another hold there: one stop, both run, one resume', async () => {
    const errors: unknown[] = []
    const { ctx, log } = context(() => Promise.resolve())
    const hold = holdRender((error) => errors.push(error))
    hold(ctx, 1, async () => {
      log.push('first')
    })
    // What a hosted plug-in does to pace the render: the library's own hold, same block.
    void holdRenderAt(ctx as unknown as OfflineAudioContext, 1, () => {
      log.push('second')
    })
    await settle()
    expect(log).toEqual(['suspend 1', 'first', 'second', 'resume'])
    expect(errors).toEqual([])
  })

  it('says so where a render cannot be held at all', () => {
    expect(() => holdRender(() => {})({} as BaseAudioContext, 1, async () => {})).toThrow(
      /cannot put held notes or chords in a file/,
    )
  })
})

describe('trimToSound', () => {
  const second = SAMPLE_RATE
  /** Whether two channels hold the same samples; `toEqual` takes seconds over this many. */
  const sameSamples = (a: Float32Array, b: Float32Array): boolean =>
    a.length === b.length && a.every((sample, frame) => sample === b[frame])

  it('ends after the last frame above the floor, plus the margin', () => {
    // Audible for 6 s, then just under the floor.
    const channel = tone(10 * second, (frame) =>
      frame < 6 * second ? 0.1 : BOUNCE_SILENCE_FLOOR * 0.9,
    )
    const trimmed = trimToSound(planar(channel), { marginSec: 0.5 })
    expect(trimmed.sampleRate).toBe(SAMPLE_RATE)
    expect(trimmed.channels[0]).toHaveLength(6.5 * second)
    // Untouched: a tail that ended by itself needs no fade.
    expect(trimmed.channels[0][6 * second - 1]).toBeCloseTo(0.1, 6)
  })

  it('keeps the silence before the first stroke', () => {
    const channel = tone(10 * second, (frame) =>
      frame >= 2 * second && frame < 3 * second ? 0.1 : 0,
    )
    const trimmed = trimToSound(planar(channel), { marginSec: 0 })
    expect(trimmed.channels[0]).toHaveLength(3 * second)
    expect(trimmed.channels[0][second]).toBe(0)
    expect(trimmed.channels[0][2 * second]).toBeCloseTo(0.1, 6)
  })

  it('takes the longest channel\u2019s tail', () => {
    const left = tone(10 * second, (frame) => (frame < 5 * second ? 0.1 : 0))
    const right = tone(10 * second, (frame) => (frame < 7 * second ? 0.1 : 0))
    const trimmed = trimToSound(planar(left, right), { marginSec: 0 })
    expect(trimmed.channels.map((channel) => channel.length)).toEqual([7 * second, 7 * second])
  })

  it('fades a tail that is still sounding where the render stops', () => {
    const channel = tone(10 * second, () => 0.2)
    const trimmed = trimToSound(planar(channel), { fadeSec: 2 })
    const out = trimmed.channels[0]
    expect(out).toHaveLength(10 * second)
    expect(out[8 * second - 1]).toBeCloseTo(0.2, 6)
    expect(out[9 * second]).toBeLessThan(0.2)
    expect(out[9 * second]).toBeGreaterThan(0.1)
    expect(Math.abs(out[10 * second - 1])).toBeLessThan(1e-6)
    // The caller's audio is not written to.
    expect(channel[10 * second - 1]).toBeCloseTo(0.2, 6)
  })

  it('trims audio it is given to keep where it lies: the same samples, without a second copy', () => {
    const channel = tone(10 * second, (frame) => (frame < 6 * second ? 0.1 : 0))
    const kept = trimToSound(planar(channel), { marginSec: 0.5 })
    const view = trimToSound(planar(channel), { marginSec: 0.5, inPlace: true })
    expect(view.channels[0]).toHaveLength(6.5 * second)
    expect(sameSamples(view.channels[0], kept.channels[0])).toBe(true)
    expect(view.channels[0].buffer).toBe(channel.buffer)
    expect(kept.channels[0].buffer).not.toBe(channel.buffer)
    // A tail cut by the cap is faded in the audio itself.
    const cut = tone(10 * second, () => 0.2)
    const faded = trimToSound(planar(cut), { fadeSec: 2, inPlace: true })
    const copied = trimToSound(planar(tone(10 * second, () => 0.2)), { fadeSec: 2 })
    expect(sameSamples(faded.channels[0], copied.channels[0])).toBe(true)
    expect(Math.abs(cut[10 * second - 1])).toBeLessThan(1e-6)
  })

  it('comes back empty when nothing is above the floor', () => {
    const quiet = tone(2 * second, () => BOUNCE_SILENCE_FLOOR * 0.5)
    const trimmed = trimToSound(planar(quiet, quiet))
    expect(trimmed.channels.map((channel) => channel.length)).toEqual([0, 0])
  })
})
