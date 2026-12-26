// The graph the workstation runs on, built on the library's recording mocks
// with the real committed engine.wasm and plate-reverb.wasm: proves the wiring
// (synth + brush tracks → clips group → master 0.8 → plate → meter →
// destination), that the synth track and the painted half follow the
// arrangement's score document, the parameter routing, and that engine.wasm
// implements the device ABI plus the instrument's extras.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import {
  AMBIENT_LIVE_MIDI_MAP_FORMAT,
  MAPPING_TABLE_FORMAT,
  MidiDecoder,
  controlTargetKey,
  parseMappingTable,
  ScoreDocument,
  findTrack,
  createScore,
  parseScore,
  readWavInfo,
  type Breakpoint,
  type Clip,
  type ControlEvent,
  type ControlTarget,
  type Device,
  type DeviceDescriptor,
  type DeviceRegistry,
  type Operation,
  type Patch,
  type PatchDevice,
  type PlanarAudio,
  type Score,
  type StorageLike,
} from '@kieranklaassen/live-mix'
import {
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
  asAudioContext,
  createMockContext,
  type MockAudioContext,
  type MockAudioNode,
  type MockAudioWorkletNode,
  type MockGainNode,
} from '@kieranklaassen/live-mix/testing'
import {
  PLATE_REVERB_PARAMS,
  SAMPLE_DEVICE_IDS,
  STOCK_WASM_DEVICES,
  type WorkletNodeFactory,
} from '@kieranklaassen/live-mix/dsp'

import { standInFor } from '@/agent/testing-engine'
import { tinyAiff } from '@/test/tiny-aiff'
import { mergeOps, splitOps } from '@/pages/live/channel-merge'

import {
  DEFAULT_MASTER_GAIN,
  INPUT_TRACK,
  KEPT_META,
  MASTER_LIMITER,
  MASTER_REVERB,
  MASTER_REVERB_DEVICE,
  SYNTH_TRACK,
  brushLaneId,
  brushTracksOf,
  createArrangementScore,
  instrumentOf,
  madeInstrumentOf,
  masterLimiterOf,
  masterReverbOf,
  soundOps,
} from './arrangement-score'
import { UnreadableAudio } from './audio-file'
import { openMicrophone } from './audio-session'
import { captureMix } from './bounce'
import { timelineSeconds } from './chord-player'
import { deskOps, desksHere, type DeskId } from './desks'
import { SINE_GAIN } from './key-gain'
import { HANDOVER_LEAD_SEC, TakeBridge, plainStandIn } from './loop-recorder'
import { NoteRouter } from './play-tools'
import { describeAudio, withLook, type SoundLook } from './sound-look'
import { TAKE_RECORDER_PROCESSOR_NAME } from './take-recorder'
import { TONE_REST } from './tone-stage'
import {
  MIDI_MAP_STORAGE_KEY,
  createLiveControlSurface,
  liveControl,
  liveControlFor,
  liveControlFromUnit,
  liveControlsOf,
  reverbOf,
  reverbOps,
  unitFromLiveControl,
  type LiveControlId,
  type ReverbParam,
} from './live-controls'
import {
  BRUSH_PINNED_INSERTS,
  BUILT_IN_INSTRUMENT,
  INSTRUMENT_KEY_GAIN,
  INSTRUMENT_TAIL_MS,
  PERFORM_SPACE_REST,
  PERFORM_SPACE_WET,
  PREVIEW_LEVEL_GLIDE_SEC,
  PREVIEW_STOP_FADE_SEC,
  REJOIN_SETTLE_MS,
  SCHEDULE_LOOKAHEAD_SEC,
  brushTrackName,
  type LiveEngine,
  liveInputConstraints,
  performedMix,
  SECOND_INPUT_GAIN_MAX,
  secondInputGain,
  SINE_KEY_GAIN,
  STROKE_LEAD_SEC,
  STROKE_PASSED_SEC,
  SYNC_TIMEOUT_MS,
} from './live-engine'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('./take-recorder-processor?worker&url', () => ({ default: '/take-recorder.js' }))

const here = dirname(fileURLToPath(import.meta.url))
let engineModule: WebAssembly.Module
let plateModule: WebAssembly.Module

const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(
    name,
    options,
  ) as unknown as AudioWorkletNode

beforeAll(async () => {
  engineModule = await WebAssembly.compile(await readFile(join(here, 'engine.wasm')))
  plateModule = await WebAssembly.compile(
    await readFile(
      join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm'),
    ),
  )
})

async function build(
  sampleInstruments?: ReadonlySet<string>,
  document?: ScoreDocument,
  register?: (devices: DeviceRegistry) => void,
) {
  const { LiveEngine } = await import('./live-engine')
  const ctx = createMockContext({ sampleRate: 48000 })
  const live = await LiveEngine.create(
    asAudioContext(ctx) as AudioContext,
    {
      instrument: { wasm: engineModule, createNode: mockNodeFactory },
      plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
      sampleInstruments,
      // Every arrangement has the master's limiter, and node cannot load its module.
      register: (devices) => {
        standInFor(devices, MASTER_LIMITER)
        register?.(devices)
      },
    },
    document,
  )
  return { ctx, live }
}

/** Applies operations to the engine's document, as the page's arrangement does, and waits for the graph. */
async function edit(live: LiveEngine, ...ops: Operation[]) {
  for (const op of ops) live.document.apply(op)
  await live.whenRendered()
}

/** Gives a sound its source, track and level lane, the way the arrangement does before the first stroke. */
async function addSound(live: LiveEngine, sampleId: number, name = `Sample ${sampleId}`) {
  await edit(live, ...soundOps(live.document.score, { sampleId, name }))
  const brush = live.brushTrack(sampleId)
  if (!brush) throw new Error(`no brush track for ${sampleId}`)
  return brush
}

/** The master's plate in the graph: the device the arrangement's reverb is made as. */
function plateOf(live: LiveEngine): Device {
  const plate = live.masterPlate()
  if (!plate) throw new Error('no plate on the master')
  return plate
}

const asWorklet = (node: AudioNode) => node as unknown as MockAudioWorkletNode

/** The worklet the master's plate runs on: the device is its own node. */
const plateNodeOf = (live: LiveEngine) => asWorklet(plateOf(live).output)

/**
 * The mix a plate sounds at, read off the device itself. With the Space dial of a performance turned it
 * is not the mix the plate is set to, which is the piece's and what `getParam` reads (`space-dial.ts`).
 */
const soundingMix = (plate: Device) => (plate as Device & { paramAt(name: string): number }).paramAt('mix')

/**
 * Devices in the order they stand in, each by the name it is given here. A device is told by which one
 * it is and not by what it looks like: a plate and the one made after it are not taken for each other.
 */
const byName = (devices: readonly Device[], named: Record<string, Device>): string[] =>
  devices.map((device) => Object.keys(named).find((name) => named[name] === device) ?? `unnamed ${device.id}`)

/** The master's inserts as they stand on the bus, the engine's two stages among them, by those names. */
const masterOrder = (live: LiveEngine, named: Record<string, Device>) => byName(live.engine.master.inserts, named)

describe('engine.wasm', () => {
  it('implements the device ABI plus note and sample-audition exports', async () => {
    const instance = await WebAssembly.instantiate(engineModule, {})
    const exports = instance.exports as Record<string, unknown>
    for (const name of [
      'device_init',
      'device_set_param',
      'device_in_left',
      'device_in_right',
      'device_out_left',
      'device_out_right',
      'device_max_block_frames',
      'device_process',
      'device_note_on',
      'device_note_off',
      'instrument_sample_buffer',
      'instrument_sample_capacity_frames',
      'instrument_sample_loaded',
      'instrument_sample_play',
      'instrument_sample_stop',
      'instrument_sample_playing',
    ]) {
      expect(typeof exports[name], name).toBe('function')
    }
    const e = exports as {
      _initialize?: () => void
      device_init: (sr: number, n: number) => void
      device_note_on: (id: number, hz: number, gain: number) => void
      device_process: (n: number) => void
      device_out_left: () => number
      memory: WebAssembly.Memory
    }
    e._initialize?.()
    e.device_init(48000, 128)
    e.device_note_on(1, 440, 0.5)
    for (let i = 0; i < 40; i += 1) e.device_process(128)
    const out = new Float32Array(e.memory.buffer, e.device_out_left(), 128)
    expect(Math.max(...out.map(Math.abs))).toBeGreaterThan(0.1)
  })
})

describe('LiveEngine graph', () => {
  it('wires synth and clips into a 0.8 master, then the plate, the limiter, the meter and the destination', async () => {
    const { ctx, live } = await build()
    const master = ctx.gains[0]
    expect(master.gain.value).toBe(0.8)
    // The audition core is the engine's own; the plate and the sine under the
    // keys are made from the arrangement, which names them.
    const [auditionNode] = ctx.workletNodes
    const plateNode = plateNodeOf(live)
    const [synthNode] = ctx.workletNodes.filter((node) => node !== auditionNode && node !== plateNode)
    expect(ctx.workletNodes).toHaveLength(3)
    expect(ctx.workletNodes).toContain(plateNode)
    expect(auditionNode.name).toBe('ambient-instrument')
    expect(plateNode.name).toBe('live-mix-wasm-device')
    expect(synthNode.name).toBe('ambient-instrument')
    expect(ctx.audioWorklet.modules).toEqual(['/instrument-processor.js', '/wasm-device.js'])
    expect(auditionNode.isConnectedTo(master)).toBe(true)
    expect(live.synth).toBe(live.engine.instrument(SYNTH_TRACK))
    expect(live.synth.device.id).toBe(BUILT_IN_INSTRUMENT)
    expect(live.synth.device.output).toBe(synthNode)
    expect(synthNode.reaches(master)).toBe(true)
    expect(instrumentOf(live.document.score)).toEqual({
      id: 'sine-1',
      deviceId: BUILT_IN_INSTRUMENT,
      params: { gain: SINE_GAIN },
      bypass: false,
    })
    // master fader → plate → the vibe's stage → the Tone stage of a performance (post-fader inserts) → the limiter every piece starts with → analyser meter → destination
    const meter = ctx.analysers[0]
    expect(meter.fftSize).toBe(2048)
    expect(master.isConnectedTo(plateNode)).toBe(true)
    expect(plateNode.isConnectedTo(asNode(live.vibeStage.input))).toBe(true)
    // The master's effects are the plate and the limiter; the two stages stand between them.
    const [plate, limiter] = live.masterEffects.inserts
    expect(live.masterEffects.inserts).toHaveLength(2)
    expect(plate).toBe(plateOf(live))
    expect(live.engine.master.inserts).toEqual([plate, live.vibeStage, live.toneStage, limiter])
    expect(limiter.id).toBe(MASTER_LIMITER)
    // On: nothing pushed into it by hand, a ceiling 0.3 dB under full scale, and up to 12 dB of auto gain.
    expect(limiter.bypass).toBe(false)
    expect(['gain', 'ceiling', 'autoGain'].map((name) => limiter.getParam(name))).toEqual([
      0,
      expect.closeTo(-0.3, 5),
      12,
    ])
    expect(asNode(live.vibeStage.output).isConnectedTo(asNode(live.toneStage.input))).toBe(true)
    expect(asNode(live.toneStage.output).isConnectedTo(asNode(limiter.input))).toBe(true)
    expect(asNode(limiter.output).isConnectedTo(meter)).toBe(true)
    expect(live.document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'ambient-limiter-1'])
    // The plate is an effect of the arrangement like the limiter, with every knob where the device has it by default.
    expect(masterReverbOf(live.document.score)).toEqual({
      id: MASTER_REVERB,
      deviceId: MASTER_REVERB_DEVICE,
      params: { mix: 0.35, decay: 0.7, damping: 0.3, predelayMs: 20 },
      bypass: false,
    })
    expect(['mix', 'decay', 'damping', 'predelayMs'].map((name) => plate.getParam(name))).toEqual([0.35, 0.7, 0.3, 20])
    // They were there from the start: nothing to undo.
    expect(live.document.canUndo).toBe(false)
    expect(meter.isConnectedTo(ctx.destination)).toBe(true)
    expect(master.reaches(ctx.destination)).toBe(true)
    // Painted sound sums in a group; its tracks come with the samples.
    expect(live.clips.name).toBe('clips')
    expect(live.engine.group('clips')).toBe(live.clips)
    expect(live.clips.members).toEqual([])
    expect(live.engine.tracks).toEqual([])
    expect((live.clips.strip.output as unknown as MockAudioNode).reaches(master)).toBe(true)
    expect(live.engine.transport.loop).toEqual({ enabled: true, lengthSec: 32 })
    expect(live.engine.scheduler.tickMs).toBe(40)
  })

  it('sounds into a node of another page\u2019s mix in place of the destination, once it is led there', async () => {
    const { ctx, live } = await build()
    const master = ctx.gains[0]
    const meter = ctx.analysers[0]
    const mix = ctx.createGain()

    live.soundInto(mix as unknown as AudioNode)
    expect(meter.isConnectedTo(mix)).toBe(true)
    expect(meter.isConnectedTo(ctx.destination)).toBe(false)
    // Everything the engine sounds passes the meter: none of it reaches the destination by another way.
    expect(master.reaches(mix)).toBe(true)
    expect(master.reaches(ctx.destination)).toBe(false)
    expect((live.clips.strip.output as unknown as MockAudioNode).reaches(ctx.destination)).toBe(false)
  })

  it('routes reverb params to the plate, master gain to the fader, notes to the synth', async () => {
    const { ctx, live } = await build()
    const plateNode = plateNodeOf(live)
    const synthNode = asWorklet(live.synth.device.output)
    live.setReverbParam('decay', 0.9)
    live.setReverbParam('predelayMs', 40)
    expect(plateNode.port.posted.calls.map((c) => c[0])).toEqual([
      { type: 'set-param', paramId: PLATE_REVERB_PARAMS.decay.id, value: 0.9 },
      { type: 'set-param', paramId: PLATE_REVERB_PARAMS.predelayMs.id, value: 40 },
    ])
    ctx.currentTime = 2
    live.setMasterGain(0.5)
    expect(ctx.gains[0].gain.lastEvent('setTargetAtTime')?.args).toEqual([0.5, 2, 0.005])

    live.noteOn(60, 440, 0.4)
    live.noteOff(60)
    expect(synthNode.port.posted.calls.map((c) => c[0])).toEqual([
      { type: 'note-on', noteId: 60, frequency: 440, gain: 0.4 },
      { type: 'note-off', noteId: 60 },
    ])
  })

  it('hands the decoder an AIFF as a WAV, and says why a file it refuses cannot be read', async () => {
    const { ctx, live } = await build()
    await live.loadSample(7, tinyAiff())
    const handed = ctx.decodeCalls.calls.at(-1)![0] as ArrayBuffer
    expect(readWavInfo(handed)).toMatchObject({ sampleRate: 44_100, channelCount: 1, bitDepth: 16 })
    expect(live.sample(7)).toBeDefined()

    ctx.decode = () => {
      throw new Error('EncodingError')
    }
    const refused = live.loadSample(8, new Uint8Array([0x49, 0x44, 0x33, 4, 0, 0, 0, 0, 0, 0]).buffer)
    await expect(refused).rejects.toBeInstanceOf(UnreadableAudio)
    await expect(refused).rejects.toThrow('This MP3 file is damaged or cut short.')
    expect(live.sample(8)).toBeUndefined()
  })

  it('decodes samples with peaks and auditions them on a core of its own, once per sample', async () => {
    const { ctx, live } = await build()
    // The audition core, not the instrument under the keys.
    const [synthNode] = ctx.workletNodes
    const keysNode = asWorklet(live.synth.device.output)
    const loaded = await live.loadSample(7, new ArrayBuffer(2))
    expect(loaded.durationSec).toBe(2)
    expect(loaded.peaks?.min).toHaveLength(512)
    expect(live.sample(7)).toBe(loaded)
    expect(live.sample(8)).toBeUndefined()
    expect(loaded.buffer).toBeInstanceOf(MockAudioBuffer)

    live.playSample(7)
    live.playSample(7)
    live.stopSample()
    const types = synthNode.port.posted.calls.map((c) => (c[0] as { type: string }).type)
    expect(types).toEqual(['load-sample', 'play-sample', 'play-sample', 'stop-sample'])
    const load = synthNode.port.posted.calls[0][0] as { frames: number; channels: number }
    expect(load.frames).toBe(2 * 48000)
    expect(load.channels).toBe(2)

    live.forgetSample(7)
    expect(live.sample(7)).toBeUndefined()
    live.playSample(7)
    expect(synthNode.port.posted.count).toBe(4)
    expect(keysNode.port.posted.count).toBe(0)
  })

  it('plays a row of the browser from a source of its own at the preview level, and the brush while painting on the voice as it is', async () => {
    const { ctx, live } = await build()
    const [auditionNode] = ctx.workletNodes
    const last = () => auditionNode.port.posted.calls.at(-1)?.[0]
    const loaded = await live.loadSample(7, new ArrayBuffer(2))
    expect(live.previewLevel).toBe(1)
    live.setPreviewLevel(0.25)
    expect(live.heardPosition()).toBeNull()

    // A row: the sound's own buffer, whole, through a gain made at the level before it sounds.
    ctx.currentTime = 1
    live.playSample(7, { atPreviewVolume: true })
    const source = ctx.sources.at(-1)!
    const gain = ctx.gains.at(-1)!
    expect(source.buffer).toBe(loaded.buffer)
    expect(source.startCalls.calls[0]).toEqual([0, 0])
    expect(gain.gain.value).toBe(0.25)
    // From its first frame it is at the level at once: its attack is as it was made.
    expect(gain.gain.lastEvent('setTargetAtTime')).toBeUndefined()
    expect(source.reaches(asNode(live.engine.master.input))).toBe(true)
    // The voice is told nothing: it is the brush's.
    expect(auditionNode.port.posted.count).toBe(0)

    // What is sounding follows the level.
    ctx.currentTime = 1.5
    live.setPreviewLevel(0.5)
    expect(gain.gain.lastEvent('setTargetAtTime')?.args).toEqual([0.5, 1.5, PREVIEW_LEVEL_GLIDE_SEC])
    // Stopped, it fades from the level it came to and is followed no longer.
    ctx.currentTime = 2
    live.stopSample()
    expect(gain.gain.lastEvent('setValueAtTime')?.args[0]).toBeCloseTo(0.5, 9)
    expect(gain.gain.lastEvent('linearRampToValueAtTime')?.args).toEqual([0, 2 + PREVIEW_STOP_FADE_SEC])
    expect(source.stopCalls.calls[0]).toEqual([2 + PREVIEW_STOP_FADE_SEC])
    expect(live.heardPosition()).toBeNull()
    live.setPreviewLevel(0.1)
    expect(gain.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(0.5)

    // The brush heard while a stroke is painted is the voice's, as loud as the stroke, wherever the level stands.
    const sources = ctx.sources.length
    live.playSample(7)
    expect(last()).toEqual({ type: 'play-sample' })
    live.setPreviewLevel(0.3)
    expect(last()).toEqual({ type: 'play-sample' })
    expect(ctx.sources).toHaveLength(sources)
    expect(live.heardPosition()).toBeNull()

    // One sample is auditioned at a time: a row stops the voice, and the brush stops a row.
    live.playSample(7, { atPreviewVolume: true })
    expect(last()).toEqual({ type: 'stop-sample' })
    const row = ctx.sources.at(-1)!
    expect(ctx.gains.at(-1)!.gain.value).toBe(0.3)
    live.playSample(7)
    expect(row.stopCalls.count).toBe(1)
    expect(last()).toEqual({ type: 'play-sample' })
    live.stopSample()

    // At the foot of the fader a row starts at nothing.
    live.setPreviewLevel(0)
    live.playSample(7, { atPreviewVolume: true })
    expect(ctx.gains.at(-1)!.gain.value).toBe(0)
    // A sound that is not loaded plays nothing.
    const before = ctx.sources.length
    live.playSample(8, { atPreviewVolume: true })
    expect(ctx.sources).toHaveLength(before)
    await live.close()
  })

  it('plays a row from anywhere in its sound, says where the play stands, and says when it has played out', async () => {
    const { ctx, live } = await build()
    await live.loadSample(7, new ArrayBuffer(2))
    live.setPreviewLevel(0.5)
    const ended = vi.fn()

    ctx.currentTime = 10
    live.playSample(7, { atPreviewVolume: true, fromSec: 0.5, onEnded: ended })
    const first = ctx.sources.at(-1)!
    const firstGain = ctx.gains.at(-1)!
    expect(first.startCalls.calls[0]).toEqual([0, 0.5])
    // Cut into where it may be loud, the sound comes up from nothing in a few milliseconds.
    expect(firstGain.gain.value).toBe(0)
    expect(firstGain.gain.lastEvent('setTargetAtTime')?.args).toEqual([0.5, 10, PREVIEW_LEVEL_GLIDE_SEC])
    expect(live.heardPosition()).toEqual({ sampleId: 7, atSec: 0.5, durationSec: 2 })
    ctx.currentTime = 10.75
    expect(live.heardPosition()).toEqual({ sampleId: 7, atSec: 1.25, durationSec: 2 })
    // Never past its end, however late it is asked.
    ctx.currentTime = 40
    expect(live.heardPosition()?.atSec).toBe(2)

    // Put somewhere else while it sounds: the one before fades from the level it had come to, and is not one that played out.
    ctx.currentTime = 10 + PREVIEW_LEVEL_GLIDE_SEC
    live.playSample(7, { atPreviewVolume: true, fromSec: 1.5, onEnded: ended })
    const second = ctx.sources.at(-1)!
    expect(second).not.toBe(first)
    expect(second.startCalls.calls[0]).toEqual([0, 1.5])
    expect(firstGain.gain.lastEvent('setValueAtTime')?.args[0]).toBeCloseTo(0.5 * (1 - Math.exp(-1)), 9)
    expect(first.stopCalls.calls[0]).toEqual([10 + PREVIEW_LEVEL_GLIDE_SEC + PREVIEW_STOP_FADE_SEC])
    first.finish()
    expect(ended).not.toHaveBeenCalled()
    expect(live.heardPosition()?.atSec).toBe(1.5)

    // Played to its end, it says so once and nothing is heard any more.
    second.finish()
    expect(ended).toHaveBeenCalledTimes(1)
    expect(live.heardPosition()).toBeNull()
    expect(second.reaches(asNode(live.engine.master.input))).toBe(false)

    // Where it starts is held inside the sound; what is no number is its start.
    live.playSample(7, { atPreviewVolume: true, fromSec: 99 })
    expect(ctx.sources.at(-1)!.startCalls.calls[0]).toEqual([0, 2])
    live.playSample(7, { atPreviewVolume: true, fromSec: -4 })
    expect(ctx.sources.at(-1)!.startCalls.calls[0]).toEqual([0, 0])
    live.playSample(7, { atPreviewVolume: true, fromSec: Number.NaN })
    expect(ctx.sources.at(-1)!.startCalls.calls[0]).toEqual([0, 0])
    // A stopped row is not one that played out.
    const stopped = vi.fn()
    live.playSample(7, { atPreviewVolume: true, onEnded: stopped })
    const last = ctx.sources.at(-1)!
    live.stopSample()
    last.finish()
    expect(stopped).not.toHaveBeenCalled()
    await live.close()
  })

  it('plays the whole of a row longer than the audition voice holds', async () => {
    const { ctx, live } = await build()
    const frames = (1 << 21) + 10 * 48000
    await live.adoptSample(8, { sampleRate: 48000, channels: [new Float32Array(frames)] })
    const [auditionNode] = ctx.workletNodes
    live.playSample(8, { atPreviewVolume: true, fromSec: 50 })
    // Nothing of it is cut to what the voice holds: the source has the sound itself.
    expect(ctx.sources.at(-1)!.buffer?.length).toBe(frames)
    expect(ctx.sources.at(-1)!.startCalls.calls[0]).toEqual([0, 50])
    expect(live.heardPosition()).toEqual({ sampleId: 8, atSec: 50, durationSec: frames / 48000 })
    expect(auditionNode.port.posted.count).toBe(0)
    await live.close()
  })


  it('outputLevel reads the master meter and close disposes the engine', async () => {
    const { ctx, live } = await build()
    const plateNode = plateNodeOf(live)
    ctx.analysers[0].level = 0.3
    expect(live.outputLevel()).toBeCloseTo(0.3)
    await live.close()
    expect(ctx.state).toBe('closed')
    expect(ctx.workletNodes[0].disconnectCalls.count).toBeGreaterThanOrEqual(1)
    // The plate is the arrangement's device, and is ended with the engine all the same.
    expect(plateNode.port.posted.calls.at(-1)?.[0]).toEqual({ type: 'dispose' })
  })
})

/** A registry instrument that needs no module: a gain node that records its notes. */
function fakeInstrument(ctx: MockAudioContext, id: string, log: string[]) {
  const node = ctx.createGain()
  const device = {
    id,
    input: node as unknown as AudioNode,
    output: node as unknown as AudioNode,
    params: {},
    setParam: () => {},
    getParam: () => 0,
    bypass: false,
    latencySec: 0,
    dispose: vi.fn(),
    noteOn: (noteId: number) => log.push(`${id} on ${noteId}`),
    noteOff: (noteId: number) => log.push(`${id} off ${noteId}`),
    loadSample: vi.fn(),
  }
  return { node, device }
}

function registerInstrument(live: LiveEngine, ctx: MockAudioContext, id: string, log: string[]) {
  const made: ReturnType<typeof fakeInstrument>[] = []
  if (live.engine.devices.has(id)) live.engine.devices.unregister(id)
  live.engine.devices.register({
    id,
    name: id,
    kind: 'wasm',
    category: 'instrument',
    version: 1,
    params: {
      volume: { id: 0, name: 'Volume', min: 0, max: 1, default: 1, taper: 'linear', unit: '' },
    },
    create: async () => {
      const instrument = fakeInstrument(ctx, id, log)
      made.push(instrument)
      return instrument.device
    },
  })
  return made
}

const asNode = (node: AudioNode) => node as unknown as MockAudioNode

describe('LiveEngine instruments', () => {
  afterEach(() => {
    vi.useRealTimers()
  })

  it('registers the library\u2019s stock devices so the strip can list and add them', async () => {
    const { live } = await build()
    // Every instrument the library says plays a loaded sound is one it ships.
    for (const id of SAMPLE_DEVICE_IDS) expect(live.engine.devices.has(id), id).toBe(true)
    for (const descriptor of STOCK_WASM_DEVICES) {
      expect(live.engine.devices.has(descriptor.id), descriptor.id).toBe(true)
    }
    const instruments = live.engine.devices.list({ category: 'instrument' }).map((d) => d.id)
    expect(instruments).toContain('string-machine')
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.keyGain).toBe(SINE_KEY_GAIN)
  })

  it('puts a registry instrument on the synth track and sends it the notes', async () => {
    vi.useFakeTimers()
    const { ctx, live } = await build()
    const [auditionNode] = ctx.workletNodes
    const sineNode = asWorklet(live.synth.device.output)
    const log: string[] = []
    const made = registerInstrument(live, ctx, 'pad', log)
    live.synth.strip.setLevel(0.5)
    live.noteOn(60, 261.6)

    await expect(live.setInstrument('pad')).resolves.toBe(true)
    expect(live.instrumentId).toBe('pad')
    // A library instrument reads a key press as velocity, the sine core as amplitude.
    expect(live.keyGain).toBe(INSTRUMENT_KEY_GAIN)
    // Made once to find out that it loads and plays notes, then for the track.
    expect(made).toHaveLength(2)
    expect(made[0].device.dispose).toHaveBeenCalledTimes(1)
    const pad = made[1]
    expect(live.synth.device === pad.device).toBe(true)
    // The pick is written in the arrangement, under an instance id of its own.
    expect(instrumentOf(live.document.score)).toMatchObject({ id: 'pad-1', deviceId: 'pad' })
    // The held note was released on the sine core, which stays wired into the
    // strip while that release rings out…
    expect(sineNode.port.posted.calls.at(-1)?.[0]).toEqual({ type: 'note-off', noteId: 60 })
    expect(live.synth.strip.sourceNodes).toEqual([pad.node])
    expect(live.synth.strip.level).toBe(0.5)
    const stripInput = asNode(live.synth.strip.inputGainNode)
    expect(sineNode.isConnectedTo(stripInput)).toBe(true)
    // …and is taken down once it has.
    vi.advanceTimersByTime(INSTRUMENT_TAIL_MS)
    expect(sineNode.isConnectedTo(stripInput)).toBe(false)

    live.noteOn(64, 329.6, 0.3)
    live.noteOff(64)
    expect(log).toEqual(['pad on 64', 'pad off 64'])
    // Sample audition has a core of its own, whatever the keys play.
    await live.loadSample(7, new ArrayBuffer(2))
    live.playSample(7)
    expect((auditionNode.port.posted.calls.at(-1)?.[0] as { type: string }).type).toBe('play-sample')
    expect(auditionNode.isConnectedTo(ctx.gains[0])).toBe(true)
  })

  it('swaps between instruments, disposing the one that left once its tail has gone, and back to the sine core', async () => {
    vi.useFakeTimers()
    const { ctx, live } = await build()
    const log: string[] = []
    const pads = registerInstrument(live, ctx, 'pad', log)
    const bells = registerInstrument(live, ctx, 'bells', log)
    // With its nodes made, the strip's input is no longer the master's.
    live.synth.strip.setLevel(0.5)

    await live.setInstrument('pad')
    const pad = pads.at(-1)!
    await expect(live.setInstrument('bells')).resolves.toBe(true)
    const bell = bells.at(-1)!
    expect(live.synth.strip.sourceNodes).toEqual([bell.node])
    // The pad keeps ringing until its tail has gone.
    vi.advanceTimersByTime(INSTRUMENT_TAIL_MS - 1)
    expect(pad.device.dispose).not.toHaveBeenCalled()
    vi.advanceTimersByTime(1)
    expect(pad.device.dispose).toHaveBeenCalledTimes(1)

    // Picking the instrument already playing swaps nothing, and says so.
    const before = live.document.score
    await expect(live.setInstrument('bells')).resolves.toBe(false)
    expect(bells.at(-1)).toBe(bell)
    expect(live.document.score).toBe(before)

    // A preset of it, picked while it was still loading, lands all the same.
    await expect(live.setInstrument('bells', { volume: 0.3 })).resolves.toBe(true)
    expect(instrumentOf(live.document.score)).toMatchObject({
      deviceId: 'bells',
      params: { volume: 0.3 },
    })

    const nodes = ctx.workletNodes.length
    await live.setInstrument(BUILT_IN_INSTRUMENT)
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.keyGain).toBe(SINE_KEY_GAIN)
    expect(bell.device.dispose).not.toHaveBeenCalled()
    vi.advanceTimersByTime(INSTRUMENT_TAIL_MS)
    expect(bell.device.dispose).toHaveBeenCalledTimes(1)
    // A sine core made for the track: the arrangement names it like any instrument.
    expect(ctx.workletNodes).toHaveLength(nodes + 1)
    const sineNode = ctx.workletNodes.at(-1)!
    expect(live.synth.device.id).toBe(BUILT_IN_INSTRUMENT)
    expect(live.synth.strip.sourceNodes).toEqual([sineNode])
    expect(instrumentOf(live.document.score)).toMatchObject({ id: 'sine-1', deviceId: 'sine' })
    live.noteOn(60, 440, 0.4)
    expect(sineNode.port.posted.calls.at(-1)?.[0]).toEqual({
      type: 'note-on',
      noteId: 60,
      frequency: 440,
      gain: 0.4,
    })
  })

  it('makes each pick one undo step: undo and redo put the instruments back under the keys', async () => {
    const { ctx, live } = await build()
    const pads = registerInstrument(live, ctx, 'pad', [])
    const bells = registerInstrument(live, ctx, 'bells', [])
    await live.setInstrument('pad', { volume: 0.4 })
    await live.setInstrument('bells')
    expect(live.instrumentId).toBe('bells')

    live.document.undo()
    await live.whenRendered()
    expect(live.instrumentId).toBe('pad')
    expect(instrumentOf(live.document.score)).toMatchObject({ deviceId: 'pad', params: { volume: 0.4 } })
    expect(live.synth.device === pads.at(-1)!.device).toBe(true)

    live.document.undo()
    await live.whenRendered()
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.synth.device.id).toBe(BUILT_IN_INSTRUMENT)
    expect(live.document.canUndo).toBe(false)

    live.document.redo()
    live.document.redo()
    await live.whenRendered()
    expect(live.instrumentId).toBe('bells')
    expect(live.synth.device === bells.at(-1)!.device).toBe(true)
    await live.close()
  })

  it('opens a saved arrangement on the instrument, settings and effects it was saved with', async () => {
    const first = await build()
    registerInstrument(first.live, first.ctx, 'pad', [])
    registerInstrument(first.live, first.ctx, 'echo', [])
    await first.live.setInstrument('pad', { volume: 0.4 })
    await edit(
      first.live,
      {
        type: 'device.add',
        owner: SYNTH_TRACK,
        device: { id: 'echo-1', deviceId: 'echo', params: { volume: 0.2 }, bypass: false },
      },
      { type: 'device.setParam', device: 'pad-1', param: 'volume', value: 0.7 },
    )
    const saved = first.live.document.serialize()
    await first.live.close()

    // The next launch: the same arrangement, read back from where it was saved.
    const handed: Record<string, unknown[]> = { pad: [], echo: [] }
    const reopened = await build(undefined, new ScoreDocument(parseScore(saved)), (registry) => {
      for (const id of ['pad', 'echo']) {
        // The registry outlives one engine: the first one's devices are still in it.
        if (registry.has(id)) registry.unregister(id)
        registry.register({
          id,
          name: id,
          kind: 'wasm',
          category: id === 'pad' ? 'instrument' : 'delay',
          version: 1,
          params: {
            volume: { id: 0, name: 'Volume', min: 0, max: 1, default: 1, taper: 'linear', unit: '' },
          },
          create: async (context, options) => {
            handed[id].push(options.params)
            return fakeInstrument(context as unknown as MockAudioContext, id, []).device
          },
        })
      }
    })
    expect(reopened.live.unplayable).toBeNull()
    expect(reopened.live.instrumentId).toBe('pad')
    expect(reopened.live.keyGain).toBe(INSTRUMENT_KEY_GAIN)
    expect(handed.pad).toEqual([{ volume: 0.7 }])
    expect(handed.echo).toEqual([{ volume: 0.2 }])
    expect(reopened.live.effectIds('instrument')).toEqual(['echo'])
    await reopened.live.close()
  })

  it('takes down an instrument still inside its tail when the engine closes', async () => {
    vi.useFakeTimers()
    const { ctx, live } = await build()
    const pads = registerInstrument(live, ctx, 'pad', [])
    await live.setInstrument('pad')
    await live.setInstrument(BUILT_IN_INSTRUMENT)
    const pad = pads.at(-1)!

    // The pad is still ringing out when the engine closes.
    expect(pad.device.dispose).not.toHaveBeenCalled()
    await live.close()
    expect(pad.device.dispose).toHaveBeenCalledTimes(1)
    vi.advanceTimersByTime(INSTRUMENT_TAIL_MS)
    expect(pad.device.dispose).toHaveBeenCalledTimes(1)
    expect(vi.getTimerCount()).toBe(0)
  })

  it('starts a picked instrument on the settings it is handed, and is taken down without closing its context', async () => {
    vi.useFakeTimers()
    const { ctx, live } = await build()
    const handed: unknown[] = []
    if (live.engine.devices.has('pad')) live.engine.devices.unregister('pad')
    live.engine.devices.register({
      id: 'pad',
      name: 'pad',
      kind: 'wasm',
      category: 'instrument',
      version: 1,
      params: {
        volume: { id: 0, name: 'Volume', min: 0, max: 1, default: 1, taper: 'linear', unit: '' },
      },
      create: async (_context, options) => {
        handed.push(options.params)
        return fakeInstrument(ctx, 'pad', []).device
      },
    })
    await live.setInstrument('pad', { volume: 0.3 })
    // The trial is made on its defaults; the one on the track on what was handed in.
    expect(handed).toEqual([{}, { volume: 0.3 }])
    expect(instrumentOf(live.document.score)?.params).toEqual({ volume: 0.3 })
    expect(live.instrumentSample).toBeNull()
    live.setInstrumentSample(7)
    expect(live.instrumentSample).toBe(7)

    // What a bounce does with its engine: the graph goes, the timers with it, the context stays.
    live.dispose()
    expect(ctx.state).not.toBe('closed')
    for (const node of ctx.workletNodes) {
      expect(node.disconnectCalls.count).toBeGreaterThanOrEqual(1)
    }
    expect(vi.getTimerCount()).toBe(0)
  })

  it('knows when the audio thread has taken in the notes sent so far', async () => {
    const { ctx, live } = await build()
    const [auditionNode] = ctx.workletNodes
    const sineNode = asWorklet(live.synth.device.output)
    const syncsOn = (node: MockAudioWorkletNode) =>
      node.port.posted.calls
        .map((call) => call[0] as { type: string; id: number })
        .filter((message) => message.type === 'sync')
    const syncs = () => syncsOn(sineNode)
    let delivered = false
    live.noteOn(60, 261.6)
    const waiting = live.notesDelivered().then(() => (delivered = true))
    // Asked on the port the note went out on, after the note.
    expect(sineNode.port.posted.calls.map((call) => (call[0] as { type: string }).type)).toEqual([
      'note-on',
      'sync',
    ])
    expect(syncsOn(auditionNode)).toEqual([])
    await Promise.resolve()
    expect(delivered).toBe(false)
    // An answer to something else does not count.
    sineNode.port.receive({ type: 'synced', id: syncs()[0].id + 100 })
    sineNode.port.receive({ type: 'ready', deviceId: 'sine', maxBlockFrames: 128 })
    await Promise.resolve()
    expect(delivered).toBe(false)
    sineNode.port.receive({ type: 'synced', id: syncs()[0].id })
    await waiting
    expect(delivered).toBe(true)

    // A library instrument's notes go out on another port: the audition core is asked twice.
    registerInstrument(live, ctx, 'pad', [])
    await live.setInstrument('pad')
    const asked = () => syncsOn(auditionNode)
    const twice = live.notesDelivered()
    expect(asked()).toHaveLength(1)
    auditionNode.port.receive({ type: 'synced', id: asked()[0].id })
    await Promise.resolve()
    await Promise.resolve()
    expect(asked()).toHaveLength(2)
    auditionNode.port.receive({ type: 'synced', id: asked()[1].id })
    await twice
    expect(syncs()).toHaveLength(1)
    await live.close()
  })

  it('gives up on an audio thread that does not answer', async () => {
    vi.useFakeTimers()
    const { live } = await build()
    const waiting = live.notesDelivered()
    const failed = expect(waiting).rejects.toThrow('The audio engine stopped answering.')
    await vi.advanceTimersByTimeAsync(SYNC_TIMEOUT_MS)
    await failed
    // Taking the engine down drops the waits it still has, with their timers.
    void live.notesDelivered()
    expect(vi.getTimerCount()).toBe(1)
    live.dispose()
    expect(vi.getTimerCount()).toBe(0)
  })

  it('lets the last pick win when two instruments load at once', async () => {
    const { ctx, live } = await build()
    const log: string[] = []
    const pads = registerInstrument(live, ctx, 'pad', log)
    const bells = registerInstrument(live, ctx, 'bells', log)
    // Only the pick that ends up on the track reports a swap.
    expect(await Promise.all([live.setInstrument('pad'), live.setInstrument('bells')])).toEqual([
      false,
      true,
    ])
    expect(live.instrumentId).toBe('bells')
    expect(live.synth.device === bells.at(-1)!.device).toBe(true)
    // The pad was only ever tried: nothing of it is left, in the graph or in the arrangement.
    for (const pad of pads) expect(pad.device.dispose).toHaveBeenCalledTimes(1)
    expect(bells.at(-1)!.device.dispose).not.toHaveBeenCalled()
    live.document.undo()
    await live.whenRendered()
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.document.canUndo).toBe(false)
  })

  it('drops a pick when another piece takes the field while the instrument is being tried', async () => {
    const { ctx, live } = await build()
    registerInstrument(live, ctx, 'pad', [])
    const picking = live.setInstrument('pad')
    // A saved session opened in the same moment: the pick was made for the piece that left.
    live.document.load(live.playable(createArrangementScore())!)
    await expect(picking).resolves.toBe(false)
    await live.whenRendered()
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    // The piece that came is as it was opened: nothing in it to undo.
    expect(live.document.canUndo).toBe(false)
  })

  it('refuses a device that plays no notes or does not load, and keeps the instrument it had', async () => {
    const { ctx, live } = await build()
    const before = live.document.score
    // An effect: it takes no notes. It is made once to find that out, and taken down.
    const halls = registerRecorded(live, ctx, 'hall', 'reverb')
    await expect(live.setInstrument('hall')).rejects.toThrow(/not an instrument/)
    expect(halls).toHaveLength(1)
    expect(halls[0].device.dispose).toHaveBeenCalledTimes(1)
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    await expect(live.setInstrument('hall')).rejects.toThrow(/not an instrument/)
    expect(halls).toHaveLength(1)
    await expect(live.setInstrument('no-such-device')).rejects.toThrow()
    registerRecorded(live, ctx, 'broken-pad', 'instrument', true)
    await expect(live.setInstrument('broken-pad')).rejects.toThrow(/would not load/)
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    // Nothing was written: the arrangement is as it was, with nothing to undo.
    expect(live.document.score).toBe(before)
    expect(live.document.canUndo).toBe(false)
  })

  it('hands a sample instrument the brush, now or once it has decoded', async () => {
    const sampleInstrument = 'grains'
    const { ctx, live } = await build(new Set([sampleInstrument]))
    const log: string[] = []
    const grains = registerInstrument(live, ctx, sampleInstrument, log)
    const pads = registerInstrument(live, ctx, 'pad', log)

    await live.loadSample(7, new ArrayBuffer(2))
    live.setInstrumentSample(7)
    await live.setInstrument(sampleInstrument)
    // The graph says when the instrument is there; the brush goes to it then.
    await live.whenRendered()
    const { loadSample } = grains.at(-1)!.device
    expect(loadSample).toHaveBeenCalledTimes(1)
    const [channels, rate] = loadSample.mock.calls[0] as [Float32Array[], number]
    expect(channels).toHaveLength(2)
    expect(channels[0]).toHaveLength(2 * 48000)
    expect(rate).toBe(48000)

    // A brush that has not decoded yet arrives when it does.
    live.setInstrumentSample(9)
    expect(loadSample).toHaveBeenCalledTimes(1)
    await live.loadSample(9, new ArrayBuffer(2))
    expect(loadSample).toHaveBeenCalledTimes(2)
    live.setInstrumentSample(9)
    expect(loadSample).toHaveBeenCalledTimes(2)

    // An instrument that plays no sample is left alone.
    await live.setInstrument('pad')
    await live.whenRendered()
    live.setInstrumentSample(7)
    expect(pads.at(-1)!.device.loadSample).not.toHaveBeenCalled()

    // Undone back to, the sample instrument is a new one: it is handed the brush again.
    live.document.undo()
    await live.whenRendered()
    await live.whenRendered()
    expect(live.instrumentId).toBe(sampleInstrument)
    expect(grains.at(-1)!.device.loadSample).toHaveBeenCalledTimes(1)
  })

  it('adds a sound\u2019s effects through the arrangement, after its level trim', async () => {
    const { ctx, live } = await build()
    const { track } = await addSound(live, 7)
    const made = registerInstrument(live, ctx, 'echo', [])
    await edit(live, {
      type: 'device.add',
      owner: 'brush-7',
      device: { id: 'echo-1', deviceId: 'echo', params: {}, bypass: false },
    })
    expect(track.strip.inserts).toHaveLength(BRUSH_PINNED_INSERTS + 1)
    expect(track.strip.inserts[BRUSH_PINNED_INSERTS]).toBe(made[0].device)
    // Undo takes it out of the graph and disposes it.
    live.document.undo()
    await live.whenRendered()
    expect(track.strip.inserts).toHaveLength(BRUSH_PINNED_INSERTS)
    expect(made[0].device.dispose).toHaveBeenCalledTimes(1)
  })

  it('keeps the plate, the vibe and the Tone stage first on the master so added effects follow them', async () => {
    const { ctx, live } = await build()
    const plate = plateOf(live)
    expect(live.engine.master.inserts.slice(0, 3)).toEqual([plate, live.vibeStage, live.toneStage])
    const limiter = live.masterEffects.inserts[1]
    const effect = fakeInstrument(ctx, 'echo', []).device
    live.engine.master.addInsert(effect)
    expect(live.engine.master.inserts).toEqual([plate, live.vibeStage, live.toneStage, limiter, effect])
    expect(asNode(plate.output).isConnectedTo(asNode(live.vibeStage.input))).toBe(true)
    expect(asNode(live.vibeStage.output).isConnectedTo(asNode(live.toneStage.input))).toBe(true)
    expect(asNode(live.toneStage.output).isConnectedTo(asNode(limiter.input))).toBe(true)
    expect(asNode(limiter.output).isConnectedTo(asNode(effect.input))).toBe(true)
  })
})


function clip(id: string, sampleId: number, startSec = 0): Clip {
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
  }
}

describe('LiveEngine brush tracks', () => {
  it('names a brush track after its sample', () => {
    expect(brushTrackName(7)).toBe('brush-7')
    expect(brushTrackName(12)).toBe('brush-12')
  })

  it('has no track for a sound until the arrangement gives it one, then keeps handing back the same one', async () => {
    const { live } = await build()
    expect(live.brushTrack(7)).toBeNull()
    const brush = await addSound(live, 7)
    expect(brush.sampleId).toBe(7)
    expect(brush.track.name).toBe('brush-7')
    expect(live.engine.track('brush-7')).toBe(brush.track)
    // Clip starts are handed to the graph 200 ms ahead of the audio clock.
    expect(SCHEDULE_LOOKAHEAD_SEC).toBe(0.2)
    expect(brush.track.lookaheadSec).toBe(0.2)

    expect(live.brushTrack(7)).toBe(brush)
    expect(live.engine.tracks).toHaveLength(1)

    const other = await addSound(live, 9)
    expect(other).not.toBe(brush)
    expect(other.track).not.toBe(brush.track)
    expect(other.automation).not.toBe(brush.automation)
    expect(live.brushTrack(7)).toBe(brush)
    expect(live.engine.tracks.map((track) => track.name)).toEqual(['brush-7', 'brush-9'])
  })

  it('routes each brush track through the clips group into the master', async () => {
    const { ctx, live } = await build()
    const master = ctx.gains[0]
    const { track } = await addSound(live, 7)
    expect(live.clips.members).toEqual([track.strip])
    expect(track.strip.parent).toBe(live.clips.strip)
    expect(asNode(track.strip.output).reaches(asNode(live.clips.input))).toBe(true)
    expect(asNode(track.strip.output).reaches(master)).toBe(true)
    expect(asNode(track.strip.output).reaches(ctx.destination)).toBe(true)

    await addSound(live, 9)
    expect(live.clips.members).toHaveLength(2)
    // The group fader is one level for all painted sound.
    ctx.currentTime = 1
    live.clips.strip.setLevel(0.5)
    expect(live.clips.strip.fader.gain.lastEvent('setTargetAtTime')?.args).toEqual([0.5, 1, 0.005])
  })

  it('gives each brush track a gain insert its level lane writes to, leaving the fader alone', async () => {
    const { ctx, live } = await build()
    const gainsBefore = ctx.gains.length
    const brush = await addSound(live, 7)
    expect(brush.track.strip.inserts).toHaveLength(BRUSH_PINNED_INSERTS)
    expect(brush.track.strip.inserts[0].id).toBe('utility')
    expect(ctx.gains.length).toBeGreaterThan(gainsBefore)

    // The lane is in dB over the utility's gain range, flat at unity until automated.
    expect(brush.automation.min).toBe(-60)
    expect(brush.automation.max).toBe(12)
    expect(brush.automation.defaultValue).toBe(0)
    expect(brush.automation.breakpoints).toEqual([])
    expect(brush.automation.valueAt(5)).toBe(0)

    const writers = [...live.engine.automation.writers]
    expect(writers).toHaveLength(1)
    expect(writers[0].lane).toBe(brush.automation)
    expect(brush.track.strip.level).toBe(1)

    await addSound(live, 9)
    expect(live.engine.automation.writers.size).toBe(2)
  })

  it('writes the level lane to the insert while the transport plays', async () => {
    const { ctx, live } = await build()
    const brush = await addSound(live, 7)
    const written = () => ctx.gains.filter((gain) => gain.gain.events.length > 0)
    const before = written()

    // −20 dB across the first four seconds of the loop.
    await edit(live, {
      type: 'lane.setBreakpoints',
      id: brushLaneId(7),
      breakpoints: [
        { timeSec: 0, value: -20, curve: 'linear' },
        { timeSec: 4, value: -20, curve: 'linear' },
      ],
    })
    live.engine.transport.start()
    live.engine.automation.tick()
    const [trim] = written().filter((gain) => !before.includes(gain))
    const event = trim.gain.events.find((entry) => entry.method === 'setValueAtTime')
    expect(event?.args[0]).toBeCloseTo(0.1, 6)
    // The insert sits on the track, ahead of the group; the mixer's fader is not what moves.
    expect(trim).not.toBe(brush.track.strip.fader)
    expect(trim).not.toBe(live.clips.strip.fader)
    expect(trim.reaches(asNode(live.clips.input))).toBe(true)
    await live.close()
  })

  it('lists the brush tracks in the order the sounds were first used', async () => {
    const { live } = await build()
    expect(live.brushTracks()).toEqual([])
    const nine = await addSound(live, 9)
    const seven = await addSound(live, 7)
    expect(live.brushTracks()).toEqual([nine, seven])
    expect(live.brushTracks().map((brush) => brush.sampleId)).toEqual([9, 7])
    // A fresh list each time: the caller cannot reorder the engine's own.
    expect(live.brushTracks()).not.toBe(live.brushTracks())
  })

  it('forgetSample drops the audio and keeps the sound’s track and strokes', async () => {
    const { live } = await build()
    await live.loadSample(7, new ArrayBuffer(2))
    await live.loadSample(9, new ArrayBuffer(2))
    const seven = await addSound(live, 7)
    const nine = await addSound(live, 9)
    await edit(
      live,
      { type: 'clip.add', track: 'brush-7', clip: clip('a', 7) },
      { type: 'clip.add', track: 'brush-9', clip: clip('b', 9) },
    )

    live.forgetSample(7)
    expect(live.sample(7)).toBeUndefined()
    expect(live.sample(9)).toBeDefined()
    expect(live.brushTracks()).toEqual([seven, nine])
    expect(seven.track.clips.all().map((placed) => placed.id)).toEqual(['a'])
    expect(seven.track.voices()).toEqual([])
    expect(nine.track.clips.all().map((placed) => placed.id)).toEqual(['b'])
  })
})

const VERB_ID = 'native:VST3-ValhallaVintageVerb-5a3c1f2e-a1b2c3d4'
const KEYS_ID = 'native:VST3-Electric Keys-9d8c7b6a-11223344'
// The engines here share the library's registry, so each test names its own plug-in.
const HOSTED_ID = 'native:VST3-Hosted Verb-77aa-88bb'

describe('LiveEngine follows the arrangement', () => {
  const level: Breakpoint[] = [
    { timeSec: 4, value: -20 },
    { timeSec: 8, value: 0, curve: 'step' },
  ]

  it('starts on an empty arrangement of its own: the clips group and the loop', async () => {
    const { live } = await build()
    expect(live.unplayable).toBeNull()
    expect(live.document.score.groups.map((group) => group.id)).toEqual(['clips'])
    expect(live.renderer.group('clips')).toBe(live.clips)
    expect(live.arbiter.document).toBe(live.document)
  })

  it('puts each sound’s clips on its own brush track and its level on its lane', async () => {
    const { live } = await build()
    const seven = await addSound(live, 7)
    const nine = await addSound(live, 9)
    await edit(
      live,
      { type: 'clip.add', track: 'brush-7', clip: clip('a', 7, 0) },
      { type: 'clip.add', track: 'brush-7', clip: clip('b', 7, 8) },
      { type: 'clip.add', track: 'brush-9', clip: clip('c', 9, 2) },
      { type: 'lane.setBreakpoints', id: brushLaneId(7), breakpoints: level },
    )
    expect(seven.track.clips.all()).toEqual([clip('a', 7, 0), clip('b', 7, 8)])
    expect(nine.track.clips.all()).toEqual([clip('c', 9, 2)])
    expect(seven.automation.breakpoints.map(({ timeSec, value }) => [timeSec, value])).toEqual([
      [4, -20],
      [8, 0],
    ])
    expect(seven.automation.valueAt(6)).toBe(-10)
    expect(nine.automation.breakpoints).toEqual([])
    expect(nine.automation.valueAt(6)).toBe(0)
  })

  it('undo and redo reach the graph, and a mixer setting made on the engine stays', async () => {
    const { live } = await build()
    const seven = await addSound(live, 7)
    await edit(live, { type: 'clip.add', track: 'brush-7', clip: clip('a', 7) })
    await edit(live, { type: 'clip.update', track: 'brush-7', id: 'a', patch: { startSec: 6 } })
    expect(seven.track.clips.get('a')?.startSec).toBe(6)

    live.document.undo()
    await live.whenRendered()
    expect(seven.track.clips.get('a')?.startSec).toBe(0)
    live.document.undo()
    await live.whenRendered()
    expect(seven.track.clips.all()).toEqual([])
    // The track outlives its last stroke.
    expect(live.brushTrack(7)).toBe(seven)

    live.document.redo()
    live.document.redo()
    await live.whenRendered()
    expect(seven.track.clips.get('a')?.startSec).toBe(6)
  })

  it('a muted clip stays on its track and is never started', async () => {
    const { ctx, live } = await build()
    await live.loadSample(7, new ArrayBuffer(2))
    const { track } = await addSound(live, 7)
    await edit(live, {
      type: 'clip.add',
      track: 'brush-7',
      clip: { ...clip('a', 7, 0.1), muted: true },
    })
    live.engine.transport.start()
    live.engine.scheduler.tick()
    expect(track.clips.all()).toHaveLength(1)
    expect(ctx.sources).toHaveLength(0)
    await live.close()
  })

  /** Long enough for edits to rest and the strokes they changed to be entered. */
  const settled = () => new Promise((resolve) => setTimeout(resolve, REJOIN_SETTLE_MS + 30))

  it('plays a stroke the playhead is inside from that point in it', async () => {
    const { ctx, live } = await build()
    await live.loadSample(7, new ArrayBuffer(2))
    await addSound(live, 7)
    await edit(live, { type: 'clip.add', track: 'brush-7', clip: { ...clip('a', 7, 2), durationSec: 8 } })
    live.engine.transport.seek(5)
    live.engine.transport.start()
    live.engine.scheduler.tick()
    expect(ctx.sources).toHaveLength(1)
    const [when, offset, duration] = ctx.sources[0].startCalls.calls[0]!
    // Three seconds into the stroke, with five of its eight left.
    expect(offset - (when - ctx.currentTime)).toBeCloseTo(3, 6)
    expect(offset + duration).toBeCloseTo(8, 6)
    await live.close()
  })

  it('enters a stroke painted under the playhead once the edit rests', async () => {
    const { ctx, live } = await build()
    await live.loadSample(7, new ArrayBuffer(2))
    await addSound(live, 7)
    live.engine.transport.start()
    ctx.currentTime = 1
    live.engine.scheduler.tick()
    await edit(live, { type: 'clip.add', track: 'brush-7', clip: { ...clip('a', 7, 0.5), durationSec: 4 } })
    // Its start has passed: nothing plays it yet.
    expect(ctx.sources).toHaveLength(0)
    await settled()
    expect(ctx.sources).toHaveLength(1)
    const [when, offset] = ctx.sources[0].startCalls.calls[0]!
    expect(offset - (when - ctx.currentTime)).toBeCloseTo(0.5, 6)
    await live.close()
  })

  it('plays a sounding stroke as it now is when its shape changes, and leaves it be when only its place does', async () => {
    const { ctx, live } = await build()
    await live.loadSample(7, new ArrayBuffer(2))
    await addSound(live, 7)
    await edit(live, {
      type: 'clip.add',
      track: 'brush-7',
      clip: { ...clip('a', 7, 0), durationSec: 4, pan: 0 },
    })
    live.engine.transport.start()
    live.engine.scheduler.tick()
    ctx.currentTime = 1
    live.engine.scheduler.tick()
    expect(ctx.sources).toHaveLength(1)

    // Quieter, off to a side: the voice that sounds follows, and is not started again.
    await edit(live, { type: 'clip.update', track: 'brush-7', id: 'a', patch: { gainDb: -6, pan: 0.3 } })
    await settled()
    expect(ctx.sources).toHaveLength(1)
    expect(ctx.sources[0].stopCalls.count).toBe(0)

    // Backwards: the voice that sounds cannot become that, so the stroke is entered afresh.
    await edit(live, { type: 'clip.update', track: 'brush-7', id: 'a', patch: { reversed: true } })
    await settled()
    expect(ctx.sources).toHaveLength(2)
    expect(ctx.sources[0].stopCalls.count).toBe(1)
    await live.close()
  })

  it('a stroke without a place follows its level as it sounds, and is entered afresh when it is given one', async () => {
    const { ctx, live } = await build()
    await live.loadSample(7, new ArrayBuffer(2))
    await addSound(live, 7)
    // As a stroke is with Depth at 0: a level and nothing else.
    await edit(live, { type: 'clip.add', track: 'brush-7', clip: { ...clip('a', 7, 0), durationSec: 4 } })
    live.engine.transport.start()
    live.engine.scheduler.tick()
    ctx.currentTime = 1
    live.engine.scheduler.tick()
    expect(ctx.sources).toHaveLength(1)
    const panners = ctx.panners.length

    // Turned down: the voice that sounds takes the level, and is not started again.
    await edit(live, { type: 'clip.update', track: 'brush-7', id: 'a', patch: { gainDb: -9 } })
    await settled()
    expect(ctx.sources).toHaveLength(1)
    expect(ctx.sources[0].stopCalls.count).toBe(0)
    const trims = ctx.gains.filter(
      (gain) => gain.gain.lastEvent('exponentialRampToValueAtTime')?.args[0] === 10 ** (-9 / 20),
    )
    expect(trims).toHaveLength(1)
    expect(ctx.panners).toHaveLength(panners)

    // Depth comes up: the stroke has a place now, and its voice no nodes to take it with.
    await edit(live, {
      type: 'clip.update',
      track: 'brush-7',
      id: 'a',
      patch: { pan: 0.3, lowpassHz: 6000, spaceDb: -12 },
    })
    await settled()
    expect(ctx.sources).toHaveLength(2)
    expect(ctx.sources[0].stopCalls.count).toBe(1)
    expect(ctx.panners).toHaveLength(panners + 1)
    await live.close()
  })

  it('takes a tempo change as one thing: the playhead stays on its beat and what sounds plays on', async () => {
    const { ctx, live } = await build()
    await live.loadSample(7, new ArrayBuffer(2))
    await addSound(live, 7)
    await edit(
      live,
      { type: 'clip.add', track: 'brush-7', clip: { ...clip('a', 7, 1), durationSec: 8 } },
      { type: 'clip.add', track: 'brush-7', clip: { ...clip('b', 7, 10), durationSec: 2 } },
    )
    live.engine.transport.start()
    live.engine.scheduler.tick()
    ctx.currentTime = 3
    live.engine.scheduler.tick()
    expect(ctx.sources).toHaveLength(1)

    // 120 to 60 bpm: every time on the timeline doubles, written as the arrangement writes it.
    live.retime(2, () =>
      live.document.apply({
        type: 'batch',
        label: 'Change tempo',
        ops: [
          { type: 'tempo.set', segments: [{ atSec: 0, bpm: 60 }] },
          { type: 'transport.loop', lengthSec: 64 },
          { type: 'clip.update', track: 'brush-7', id: 'a', patch: { startSec: 2 } },
          { type: 'clip.update', track: 'brush-7', id: 'b', patch: { startSec: 20 } },
        ],
      }),
    )
    await live.whenRendered()
    expect(live.engine.transport.loop.lengthSec).toBe(64)
    // Beat 6 was 3 s in and is 6 s in.
    expect(live.engine.transport.position().positionSec).toBeCloseTo(6, 6)
    // Every stroke moved, and none of them is an edit to be entered afresh.
    await settled()
    expect(ctx.sources).toHaveLength(1)
    expect(ctx.sources[0].stopCalls.count).toBe(0)

    // The stroke still to come starts on its beat, at the new tempo: 14 s on from here.
    ctx.currentTime = 16.9
    live.engine.scheduler.tick()
    expect(ctx.sources).toHaveLength(2)
    expect(ctx.sources[1].startCalls.calls[0]![0]).toBeCloseTo(17, 6)
    await live.close()
  })

  it('makes an engine with the loop the field has at its tempo', async () => {
    const { LIVE_ENGINE_OPTIONS } = await import('./live-engine')
    const { DEFAULT_BPM, setFieldTempo } = await import('./tempo')
    expect(LIVE_ENGINE_OPTIONS.loop).toEqual({ enabled: true, lengthSec: 32 })
    setFieldTempo(60)
    try {
      expect({ ...LIVE_ENGINE_OPTIONS }.loop).toEqual({ enabled: true, lengthSec: 64 })
    } finally {
      setFieldTempo(DEFAULT_BPM)
    }
  })

  it('makes an engine that joins strokes of one sound that lie end to end, so a stroke cut in two plays as it did whole', async () => {
    // What the join does is the engine's, and measured on a build (docs/split.md): here only that it is asked for,
    // by the engine that plays, the one a bounce and a merge render with, and the player's.
    const { LIVE_ENGINE_OPTIONS } = await import('./live-engine')
    expect(LIVE_ENGINE_OPTIONS.joinClips).toBe(true)
  })

  it('has nothing to enter for an edit made before Play, or before the playhead was put elsewhere', async () => {
    const { ctx, live } = await build()
    await live.loadSample(7, new ArrayBuffer(2))
    await addSound(live, 7)
    await edit(live, { type: 'clip.add', track: 'brush-7', clip: { ...clip('a', 7, 0), durationSec: 4 } })
    // Play right after the edit: it starts the stroke itself, and once is enough.
    live.engine.transport.start()
    live.engine.scheduler.tick()
    ctx.currentTime = 0.1
    await settled()
    expect(ctx.sources).toHaveLength(1)
    expect(ctx.sources[0].stopCalls.count).toBe(0)

    await edit(live, { type: 'clip.update', track: 'brush-7', id: 'a', patch: { durationSec: 6 } })
    live.engine.transport.seek(2)
    live.engine.scheduler.tick()
    const entered = ctx.sources.length
    await settled()
    expect(ctx.sources).toHaveLength(entered)
    await live.close()
  })

  it('tells its listeners each time the graph has caught up', async () => {
    const { live } = await build()
    const rendered = vi.fn()
    const stop = live.onRendered(rendered)
    const before = live.renderCount
    await addSound(live, 7)
    await vi.waitFor(() => expect(rendered).toHaveBeenCalled())
    expect(live.renderCount).toBeGreaterThan(before)
    expect(live.brushTrack(7)).not.toBeNull()
    stop()
  })

  it('renders a saved arrangement on start: its tracks, clips and effects', async () => {
    const saved = new ScoreDocument(createArrangementScore())
    for (const op of soundOps(saved.score, { sampleId: 7, name: 'Rain' })) saved.apply(op)
    saved.apply({ type: 'clip.add', track: 'brush-7', clip: clip('a', 7, 4) })
    saved.apply({ type: 'strip.set', owner: 'brush-7', param: 'level', value: 0.4 })
    const restored = new ScoreDocument(JSON.parse(saved.serialize()))

    const { live } = await build(undefined, restored)
    expect(live.unplayable).toBeNull()
    expect(live.document).toBe(restored)
    const brush = live.brushTrack(7)
    expect(brush?.track.clips.all().map((placed) => placed.id)).toEqual(['a'])
    expect(brush?.track.strip.level).toBe(0.4)
    expect(live.clips.members).toEqual([brush?.track.strip])
  })

  it('keeps an effect this build does not have in its chain as a stand-in, and a setting it lacks beside its device', async () => {
    const saved = new ScoreDocument(createArrangementScore())
    for (const op of soundOps(saved.score, { sampleId: 7, name: 'Rain' })) saved.apply(op)
    saved.apply({ type: 'clip.add', track: 'brush-7', clip: clip('a', 7, 4) })
    saved.apply({
      type: 'device.add',
      owner: 'brush-7',
      device: { id: 'later-1', deviceId: 'a-device-of-a-later-build', params: { amount: 1 }, bypass: false },
    })
    saved.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'trim-1', deviceId: 'utility', params: { gainDb: -3, later: 2 }, bypass: false },
    })

    const { live } = await build(undefined, saved)
    expect(live.unplayable).toBeNull()
    const track = findTrack(live.document.score, 'brush-7')!
    expect(track.strip.inserts.map((device) => [device.deviceId, device.params])).toEqual([
      ['utility', {}],
      ['a-device-of-a-later-build', { amount: 1 }],
    ])
    // On the graph it is a wire that holds its settings: the sound of the track passes through it.
    const [, standIn] = live.brushTrack(7)?.track.strip.inserts ?? []
    expect(standIn?.id).toBe('a-device-of-a-later-build')
    expect(standIn?.getParam('amount')).toBe(1)
    expect(standIn?.output).toBe(standIn?.input)
    expect(live.engine.devices.describe('a-device-of-a-later-build')).toMatchObject({ unavailable: true })
    // The setting the utility of this build has no parameter for is off the device, and kept with the piece.
    expect(live.document.score.master.inserts.map((device) => [device.id, device.params])).toEqual([
      ['reverb', { mix: 0.35, decay: 0.7, damping: 0.3, predelayMs: 20 }],
      ['ambient-limiter-1', { ceiling: -0.3, gain: 0, release: 1.5, ride: 1, autoGain: 12 }],
      ['trim-1', { gainDb: -3 }],
    ])
    expect(live.document.score.meta?.[KEPT_META]).toEqual({
      params: { 'trim-1': { deviceId: 'utility', params: { later: 2 } } },
    })
    expect(live.brushTrack(7)?.track.clips.all()).toHaveLength(1)
    // None of it is something to undo.
    expect(live.document.canUndo).toBe(saved.canUndo)
  })

  it('gives an arrangement saved before the instrument was in it the sine core under the keys', async () => {
    const written = new ScoreDocument(createArrangementScore())
    for (const op of soundOps(written.score, { sampleId: 7, name: 'Rain' })) written.apply(op)
    written.apply({ type: 'clip.add', track: 'brush-7', clip: clip('a', 7, 4) })
    // As a build before this one saved it: no track for the keys, and none for the live input.
    const old = parseScore(written.serialize())
    old.tracks = old.tracks.filter((track) => track.id !== SYNTH_TRACK && track.id !== INPUT_TRACK)
    const saved = new ScoreDocument(old)

    const { live } = await build(undefined, saved)
    expect(live.unplayable).toBeNull()
    expect(live.document.score.tracks.map((track) => track.id)).toEqual([SYNTH_TRACK, INPUT_TRACK, 'brush-7'])
    // The live input is the document's track, there before any stream is.
    expect(live.input.name).toBe(INPUT_TRACK)
    expect(live.liveInputMonitor).toBe(true)
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.synth.device.id).toBe(BUILT_IN_INSTRUMENT)
    expect(live.brushTrack(7)?.track.clips.all()).toHaveLength(1)
    expect(live.brushTracks().map((brush) => brush.sampleId)).toEqual([7])
    // Bringing an old save up to date is not something to undo.
    expect(live.document.canUndo).toBe(false)
    await live.close()
  })

  it('plays another arrangement when the document takes one in place of its own', async () => {
    const { live } = await build()
    await addSound(live, 7, 'Rain')
    await edit(live, { type: 'clip.add', track: 'brush-7', clip: clip('a', 7, 4) })
    const clips = live.clips
    const rendered = vi.fn()
    live.onRendered(rendered)

    // A saved session: one sound in common, one of its own, a quieter group.
    const other = new ScoreDocument(createArrangementScore())
    for (const sampleId of [7, 9]) {
      for (const op of soundOps(other.score, { sampleId, name: `Sound ${sampleId}` })) other.apply(op)
    }
    other.apply({ type: 'clip.add', track: 'brush-7', clip: clip('b', 7, 12) })
    other.apply({ type: 'clip.add', track: 'brush-9', clip: clip('c', 9, 2) })
    other.apply({ type: 'strip.set', owner: 'clips', param: 'level', value: 0.5 })

    const playable = live.playable(parseScore(other.serialize()))
    expect(playable).not.toBeNull()
    live.document.load(playable!)
    await live.whenRendered()

    expect(live.brushTracks().map((brush) => brush.sampleId)).toEqual([7, 9])
    expect(live.brushTrack(7)?.track.clips.all().map((placed) => placed.id)).toEqual(['b'])
    expect(live.brushTrack(9)?.track.clips.all().map((placed) => placed.id)).toEqual(['c'])
    // The group every sound feeds is the one the engine has held from the start.
    expect(live.renderer.group('clips')).toBe(clips)
    expect(clips.strip.level).toBe(0.5)
    expect(live.document.canUndo).toBe(false)
    expect(rendered).toHaveBeenCalled()

    // And an empty one, as a new session starts: every sound's track goes.
    live.document.load(live.playable(createArrangementScore())!)
    await live.whenRendered()
    expect(live.brushTracks()).toEqual([])
    expect(live.brushTrack(7)).toBeNull()
    expect(live.renderer.group('clips')).toBe(clips)
    expect(live.synth.device.id).toBe(BUILT_IN_INSTRUMENT)
    await live.close()
  })

  it('brings an arrangement about to be opened up to this build, and refuses one it cannot play', async () => {
    const { live } = await build()
    const written = new ScoreDocument(createArrangementScore())
    written.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'gone-1', deviceId: 'a-device-that-left', params: { amount: 1 }, bypass: false },
    })
    const old = parseScore(written.serialize())
    old.tracks = []

    const playable = live.playable(old)!
    expect(playable.tracks.map((track) => track.id)).toEqual([SYNTH_TRACK, INPUT_TRACK])
    // The device this build lacks stays where it was saved: it is stood in for, not taken out.
    expect(playable.master.inserts.map((device) => device.id)).toEqual(['reverb', 'ambient-limiter-1', 'gone-1'])
    // What was handed in is left as it was.
    expect(old.tracks).toEqual([])

    // Not this app's document: nothing to open.
    expect(live.playable(createScore({ id: 'elsewhere', name: 'Elsewhere' }))).toBeNull()
    expect(live.document.score.groups.map((group) => group.id)).toEqual(['clips'])
    await live.close()
  })

  /**
   * An engine on `document`, which takes `next` while the build waits for its graph: the page is up
   * by then and has no engine to ask (`swapArrangement`), so a session opened in that moment, or the
   * account's newer save coming by itself, is loaded as it is.
   */
  async function buildAsAnotherPieceArrives(document: ScoreDocument, next: Score) {
    // What the renderer cannot make as it came, it says: counted here and kept off the test's output.
    const errors = vi.spyOn(console, 'error').mockImplementation(() => {})
    try {
      const built = await build(undefined, document, () => queueMicrotask(() => document.load(next)))
      return { ...built, said: errors.mock.calls.length }
    } finally {
      errors.mockRestore()
    }
  }

  it('brings a piece up to this build when it took the field while the engine was being built', async () => {
    const written = new ScoreDocument(createArrangementScore())
    written.apply({
      type: 'device.add',
      owner: 'master',
      // An id of its own: the registry is the one every engine of this file shares, and a device stood in for once stays stood in for.
      device: { id: 'gone-1', deviceId: 'a-device-that-left-meanwhile', params: { amount: 1 }, bypass: false },
    })
    const old = parseScore(written.serialize())
    old.tracks = []

    const { live, said } = await buildAsAnotherPieceArrives(new ScoreDocument(createArrangementScore()), old)
    expect(live.unplayable).toBeNull()
    expect(live.document.score.tracks.map((track) => track.id)).toEqual([SYNTH_TRACK, INPUT_TRACK])
    expect(live.document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'ambient-limiter-1', 'gone-1'])
    // And it is on the graph: the master has its plate, the engine's two stages behind that, then its limiter and the stand-in.
    const [plate, limiter, standIn] = live.masterEffects.inserts
    expect(live.masterEffects.inserts).toHaveLength(3)
    expect(plate).toBe(plateOf(live))
    expect(standIn.id).toBe('a-device-that-left-meanwhile')
    expect(live.engine.master.inserts).toEqual([plate, live.vibeStage, live.toneStage, limiter, standIn])
    // As it came it could not be made, which was said once, before it was brought up.
    expect(said).toBe(1)
    await live.close()
  })

  it('stands in for a plug-in this machine lacks in a piece that took the field while the engine was being built', async () => {
    const saved = new ScoreDocument(createArrangementScore())
    for (const op of soundOps(saved.score, { sampleId: 7, name: 'Rain' })) saved.apply(op)
    saved.apply({
      type: 'device.add',
      owner: 'brush-7',
      device: { id: 'verb-1', deviceId: VERB_ID, params: { p12: 0.3 }, bypass: false },
    })
    const before = saved.serialize()

    const { live } = await buildAsAnotherPieceArrives(
      new ScoreDocument(createArrangementScore()),
      parseScore(before),
    )
    expect(live.unplayable).toBeNull()
    expect(live.document.serialize()).toBe(before)
    expect(live.engine.devices.describe(VERB_ID)).toMatchObject({ unavailable: true })
    // Nothing in the piece changed for the stand-in, and it is rendered all the same.
    const [, standIn] = live.brushTrack(7)?.track.strip.inserts ?? []
    expect(standIn?.id).toBe(VERB_ID)
    expect(standIn?.getParam('p12')).toBe(0.3)
    await live.close()
  })

  it('sets aside a piece it cannot play that took the field while the engine was being built', async () => {
    const { live } = await buildAsAnotherPieceArrives(
      new ScoreDocument(createArrangementScore()),
      createScore({ id: 'elsewhere', name: 'Elsewhere' }),
    )
    expect(live.unplayable).toContain('"elsewhere"')
    expect(live.document.score.groups.map((group) => group.id)).toEqual(['clips'])
    expect(live.clips.name).toBe('clips')
    await live.close()
  })

  it('keeps the first piece it set aside when another it cannot play takes the field while it is being built', async () => {
    const { live } = await buildAsAnotherPieceArrives(
      new ScoreDocument(createScore({ id: 'here', name: 'Here' })),
      createScore({ id: 'elsewhere', name: 'Elsewhere' }),
    )
    // The browser's own piece is nowhere else; the one that came since is still where it was opened from.
    expect(live.unplayable).toContain('"here"')
    expect(live.document.score.groups.map((group) => group.id)).toEqual(['clips'])
    await live.close()
  })

  it('still keeps the piece it set aside when one it can play takes the field while it is being built', async () => {
    const saved = new ScoreDocument(createArrangementScore())
    for (const op of soundOps(saved.score, { sampleId: 7, name: 'Rain' })) saved.apply(op)
    const { live } = await buildAsAnotherPieceArrives(
      new ScoreDocument(createScore({ id: 'here', name: 'Here' })),
      parseScore(saved.serialize()),
    )
    // The page takes its copy of the first from here once the engine is built (`adoptAudio`).
    expect(live.unplayable).toContain('"here"')
    expect(live.brushTrack(7)).toBeDefined()
    await live.close()
  })

  it('gives a piece saved before the master had its limiter one, last, and leaves a limiter that is off as it is', async () => {
    const written = new ScoreDocument(createArrangementScore())
    written.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'trim-1', deviceId: 'utility', params: { gainDb: -3 }, bypass: false },
    })
    // As a build before this one saved it: nothing says the piece was given a limiter, and it has none.
    // Such a build kept the plate out of the arrangement as well, so the piece has only the trim on its master.
    const old = parseScore(written.serialize())
    old.master.inserts = old.master.inserts.filter((device) => device.id === 'trim-1')
    delete old.meta

    const { live } = await build(undefined, new ScoreDocument(old))
    expect(live.unplayable).toBeNull()
    // The plate it always played through comes first, and the limiter last.
    expect(live.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, 'utility', MASTER_LIMITER])
    expect(live.masterEffects.inserts[2].bypass).toBe(false)
    // Not something to undo, and opened a second time nothing is added.
    expect(live.document.canUndo).toBe(false)
    const again = live.playable(parseScore(live.document.serialize()))!
    expect(again.master.inserts.map((device) => device.id)).toEqual(['reverb', 'trim-1', 'ambient-limiter-1'])

    // Switched off, or taken off the master: that is how the piece opens.
    live.document.apply({ type: 'device.bypass', device: 'ambient-limiter-1', bypass: true })
    const off = live.playable(parseScore(live.document.serialize()))!
    expect(off.master.inserts.map((device) => [device.id, device.bypass])).toEqual([
      ['reverb', false],
      ['trim-1', false],
      ['ambient-limiter-1', true],
    ])
    live.document.apply({ type: 'device.remove', id: 'ambient-limiter-1' })
    const taken = live.playable(parseScore(live.document.serialize()))!
    expect(taken.master.inserts.map((device) => device.id)).toEqual(['reverb', 'trim-1'])
    await live.close()
  })

  it('keeps an instrument this build lacks under the keys, silent, with its settings and its preset\'s name', async () => {
    const saved = new ScoreDocument(createArrangementScore())
    saved.apply({
      type: 'device.replace',
      id: instrumentOf(saved.score)!.id,
      device: { id: 'later-1', deviceId: 'an-instrument-of-a-later-build', preset: 'Its own', params: { tone: 1 }, bypass: false },
    })
    const before = saved.serialize()

    const { live } = await build(undefined, saved)
    expect(live.unplayable).toBeNull()
    // The piece is as it was saved, and the instrument it names is under the keys as a stand-in.
    expect(live.document.serialize()).toBe(before)
    expect(live.instrumentId).toBe('an-instrument-of-a-later-build')
    const standIn = live.synth.device
    expect(standIn.id).toBe('an-instrument-of-a-later-build')
    expect(standIn.getParam('tone')).toBe(1)
    expect((standIn as { notice?: string }).notice).toBe(
      'Not in this build. It plays nothing and its settings are kept.',
    )
    expect(() => {
      live.noteOn(60, 261.6)
      live.noteOff(60)
    }).not.toThrow()
    // It cannot be had twice either: a call is answered by a voice that sounds, not by a second stand-in.
    expect((await live.callVoice()).id).not.toBe('an-instrument-of-a-later-build')
    await live.close()
  })

  it('keeps a plug-in instrument this machine lacks under the keys, silent, with its settings and state', async () => {
    const saved = new ScoreDocument(createArrangementScore())
    saved.apply({
      type: 'device.replace',
      id: instrumentOf(saved.score)!.id,
      device: {
        id: 'keys-1',
        deviceId: KEYS_ID,
        params: { p3: 0.6 },
        bypass: false,
        state: 'd2hhdCBpdCBsb2FkZWQ=',
      },
    })
    const before = saved.serialize()

    // A browser tab, or the desktop app without that plug-in: nothing registers it.
    const { live } = await build(undefined, saved)
    expect(live.unplayable).toBeNull()
    expect(live.document.serialize()).toBe(before)
    expect(live.instrumentId).toBe(KEYS_ID)
    const standIn = live.synth.device
    expect(standIn.id).toBe(KEYS_ID)
    expect(standIn.getParam('p3')).toBe(0.6)
    expect((standIn as { notice?: string }).notice).toMatch(/not available/)
    // The keys play nothing, and say nothing about it.
    expect(() => {
      live.noteOn(60, 261.6)
      live.noteOff(60)
    }).not.toThrow()
    // Another instrument can still be picked, and undo brings the plug-in's place back.
    await expect(live.setInstrument(BUILT_IN_INSTRUMENT)).resolves.toBe(true)
    live.document.undo()
    await live.whenRendered()
    expect(live.document.serialize()).toBe(before)
    await live.close()
  })

  it('keeps a plug-in this machine lacks in the arrangement, settings and all, and plays around it', async () => {
    const saved = new ScoreDocument(createArrangementScore())
    for (const op of soundOps(saved.score, { sampleId: 7, name: 'Rain' })) saved.apply(op)
    saved.apply({
      type: 'device.add',
      owner: 'brush-7',
      device: { id: 'verb-1', deviceId: VERB_ID, params: { p12: 0.3 }, bypass: false },
    })
    const before = saved.serialize()

    // A browser tab, or the desktop app without that plug-in: nothing registers it.
    const { live } = await build(undefined, saved)
    expect(live.unplayable).toBeNull()
    expect(live.document.serialize()).toBe(before)
    expect(live.engine.devices.describe(VERB_ID)).toMatchObject({
      name: 'ValhallaVintageVerb (not available)',
      unavailable: true,
    })
    const [, standIn] = live.brushTrack(7)?.track.strip.inserts ?? []
    expect(standIn.id).toBe(VERB_ID)
    // A wire: what goes in comes out.
    expect(standIn.input).toBe(standIn.output)
    expect(standIn.getParam('p12')).toBe(0.3)
  })

  it('takes plug-ins into its registry before it reads the arrangement', async () => {
    const saved = new ScoreDocument(createArrangementScore())
    saved.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'verb-1', deviceId: HOSTED_ID, params: { amount: 0.25 }, bypass: false },
    })
    const seen: string[] = []
    const { live } = await build(undefined, saved, (registry) => {
      seen.push(`stock devices: ${registry.has('utility')}`)
      // Stands for what the plug-in host registers: a device by that id.
      registry.register({
        id: HOSTED_ID,
        name: 'Hosted Verb',
        kind: 'native',
        category: 'plugin',
        version: 1,
        params: {},
        dynamicParams: true,
        create: (context, options) => {
          const node = context.createGain()
          const values: Record<string, number> = { ...options?.params }
          return Promise.resolve({
            id: HOSTED_ID,
            input: node,
            output: node,
            params: {},
            setParam: (name: string, value: number) => void (values[name] = value),
            getParam: (name: string) => values[name] ?? 0,
            bypass: false,
            latencySec: 0,
            dispose: () => {},
          })
        },
      })
    })
    expect(seen).toEqual(['stock devices: true'])
    expect(live.unplayable).toBeNull()
    expect(live.engine.devices.describe(HOSTED_ID).unavailable).toBeUndefined()
    const hosted = live.engine.master.inserts.find((device) => device.id === HOSTED_ID)
    expect(hosted?.getParam('amount')).toBe(0.25)
    expect(live.document.score.master.inserts.at(-1)?.params).toEqual({ amount: 0.25 })
  })

  it('sets aside a document it cannot play and starts empty', async () => {
    const foreign = new ScoreDocument()
    const { live } = await build(undefined, foreign)
    expect(live.unplayable).toContain('"format"')
    expect(live.document.score.groups.map((group) => group.id)).toEqual(['clips'])
    expect(live.clips.name).toBe('clips')
  })

  it('loads the empty arrangement over the one it cannot play, which whoever follows the document hears', async () => {
    const foreign = new ScoreDocument()
    const heard: string[] = []
    foreign.onChange((change) => heard.push(change.kind))
    const { live } = await build(undefined, foreign)
    expect(live.unplayable).not.toBeNull()
    // The page's saved sessions let go of the session the piece was on at this (`use-saved-sessions.ts`).
    expect(heard[0]).toBe('load')
  })

  it('takes down what it made of an engine that could not be built, and no longer follows the arrangement', async () => {
    const { LiveEngine } = await import('./live-engine')
    const said = vi.spyOn(console, 'error').mockImplementation(() => {})
    // The piece has an effect on its master that does not load here: nothing of it renders.
    // It comes after the plate, which is made by then.
    const document = new ScoreDocument(createArrangementScore())
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'echo-1', deviceId: 'echo', params: {}, bypass: false },
      index: 1,
    })
    let tried = 0
    const ctx = createMockContext({ sampleRate: 48000 })
    const building = LiveEngine.create(
      asAudioContext(ctx) as AudioContext,
      {
        instrument: { wasm: engineModule, createNode: mockNodeFactory },
        plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
        register: (devices) => {
          standInFor(devices, MASTER_LIMITER)
          if (devices.has('echo')) devices.unregister('echo')
          devices.register({
            id: 'echo',
            name: 'echo',
            kind: 'wasm',
            category: 'delay',
            version: 1,
            params: RECORDED_PARAMS,
            create: async () => {
              tried += 1
              throw new Error('echo would not load')
            },
          })
        },
      },
      document,
    )
    await expect(building).rejects.toThrow()
    expect(tried).toBe(1)
    const logged = said.mock.calls.length

    // The page lives on with the piece, and Retry builds another engine on it: an edit is not
    // tried again on the one that failed.
    document.apply({ type: 'strip.set', owner: 'master', param: 'level', value: 0.5 })
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(tried).toBe(1)
    expect(said.mock.calls.length).toBe(logged)
    // The audition core and the plate went with it: the plate was made for the master, and is ended.
    const [auditionNode] = ctx.workletNodes
    const plateNode = ctx.workletNodes.find((node) => node.name === 'live-mix-wasm-device')!
    expect(ctx.workletNodes).toHaveLength(2)
    expect(auditionNode.disconnectCalls.count).toBeGreaterThanOrEqual(1)
    expect(plateNode.disconnectCalls.count).toBeGreaterThanOrEqual(1)
    expect(plateNode.port.posted.calls.at(-1)?.[0]).toEqual({ type: 'dispose' })
    said.mockRestore()
  })

  it('hands a clip to the graph once its start is inside the lookahead', async () => {
    const { ctx, live } = await build()
    await live.loadSample(7, new ArrayBuffer(2))
    const { track } = await addSound(live, 7)
    await edit(
      live,
      { type: 'clip.add', track: 'brush-7', clip: clip('a', 7, 0.1) },
      { type: 'clip.add', track: 'brush-7', clip: clip('late', 7, 10) },
    )
    expect(ctx.sources).toHaveLength(0)
    live.engine.transport.start()
    live.engine.scheduler.tick()
    // Only the clip starting within 200 ms has a source; the one at 10 s waits.
    expect(ctx.sources).toHaveLength(1)
    expect(track.voices()).toHaveLength(1)
    expect(ctx.sources[0].reaches(asNode(live.clips.input))).toBe(true)
    expect(ctx.sources[0].reaches(ctx.destination)).toBe(true)
    await live.close()
  })
})

/** The library's mock has no splitter or merger; gains stand in for the input format's matrix. */
function withChannelNodes(ctx: MockAudioContext) {
  Object.assign(ctx, {
    createChannelSplitter: () => ctx.createGain(),
    createChannelMerger: () => ctx.createGain(),
  })
}

function mockStream() {
  const stopped: string[] = []
  const track = (id: string) => ({ id, stop: () => void stopped.push(id) })
  const tracks = [track('mic')]
  const stream = {
    getAudioTracks: () => tracks,
    getTracks: () => tracks,
  } as unknown as MediaStream
  return { stream, stopped }
}

describe('LiveEngine tape speed', () => {
  it('runs the timeline at the speed it is given, from where it is', async () => {
    const { ctx, live } = await build()
    const transport = live.engine.transport
    expect(live.speed).toBe(1)
    transport.start()
    ctx.currentTime = 4
    expect(live.setSpeed('tape', 1.05)).toBe(true)
    expect(live.speed).toBe(1.05)
    expect(transport.rate).toBe(1.05)
    // No jump: the playhead is where it was, and moves on faster.
    expect(transport.position().positionSec).toBeCloseTo(4, 9)
    ctx.currentTime = 6
    expect(transport.position().positionSec).toBeCloseTo(4 + 2 * 1.05, 9)
    expect(live.setSpeed('tape', 1)).toBe(true)
    expect(live.speed).toBe(1)
    ctx.currentTime = 7
    expect(transport.position().positionSec).toBeCloseTo(4 + 2 * 1.05 + 1, 9)
    await live.close()
  })

  it('keeps the speed while the timeline is stopped, for when it plays', async () => {
    const { ctx, live } = await build()
    expect(live.setSpeed('tape', 0.96)).toBe(true)
    live.engine.transport.start()
    ctx.currentTime = 5
    expect(live.engine.transport.position().positionSec).toBeCloseTo(5 * 0.96, 9)
    await live.close()
  })

  it('multiplies what each of its sources asks for, so a hand drifts around a tempo that was set', async () => {
    const { live } = await build()
    expect(live.speedOf('tape')).toBe(1)
    live.setSpeed('link', 1.1)
    live.setSpeed('tape', 0.98)
    expect(live.speed).toBeCloseTo(1.1 * 0.98, 12)
    expect(live.speedOf('link')).toBe(1.1)
    expect(live.speedOf('tape')).toBe(0.98)
    // Letting go of the tape leaves the tempo where it was set.
    live.setSpeed('tape', 1)
    expect(live.speed).toBe(1.1)
    expect(live.speedOf('tape')).toBe(1)
    live.setSpeed('link', 1)
    expect(live.speed).toBe(1)
    await live.close()
  })

  it('keeps the pass the timeline set off on through a change of speed, and takes a new one when it is moved', async () => {
    const { ctx, live } = await build()
    const transport = live.engine.transport
    expect(live.runPass).toBeNull()
    transport.start()
    const first = live.runPass
    expect(first).toBe(transport.anchor!.iteration)
    // Into the second pass of the 32 s loop, then a hand on the tape.
    ctx.currentTime = 40
    live.setSpeed('tape', 1.04)
    expect(transport.anchor!.iteration).toBe(first! + 1)
    expect(live.runPass).toBe(first)
    // What follows the piece (the chords) counts its passes from Stop, and that count holds too.
    expect(transport.pass()).toBe(1)
    expect(timelineSeconds(transport, 40)).toBeCloseTo(40, 9)
    live.setSpeed('tape', 1)
    expect(live.runPass).toBe(first)
    // Moved: a new run, in the same pass of the piece.
    transport.seek(4)
    expect(live.runPass).toBe(transport.anchor!.iteration)
    expect(live.runPass).not.toBe(first)
    expect(timelineSeconds(transport, 40)).toBeCloseTo(32 + 4, 9)
    transport.stop()
    expect(live.runPass).toBeNull()
    expect(transport.pass()).toBe(0)
    await live.close()
  })

  it('takes no speed that is not one, and stays within what the transport plays', async () => {
    const { live } = await build()
    for (const factor of [0, -1, Number.NaN, Number.POSITIVE_INFINITY]) {
      expect(live.setSpeed('tape', factor)).toBe(false)
    }
    expect(live.speed).toBe(1)
    live.setSpeed('link', 100)
    expect(live.speed).toBe(4)
    live.setSpeed('link', 0.001)
    expect(live.speed).toBe(0.25)
    await live.close()
  })

  it('plays what is painted faster and higher with it', async () => {
    const { ctx, live } = await build()
    await live.loadSample(7, new ArrayBuffer(2))
    const brush = await addSound(live, 7)
    await edit(live, { type: 'clip.add', track: 'brush-7', clip: clip('a', 7, 1) })
    live.engine.transport.start()
    live.setSpeed('tape', 1.06)
    expect(brush.track.rate).toBe(1.06)
    ctx.currentTime = 0.9
    live.engine.scheduler.tick()
    expect(ctx.sources).toHaveLength(1)
    const source = ctx.sources[0]
    expect(source.playbackRate.value).toBeCloseTo(1.06, 6)
    // It begins when the tape gets there: a second of timeline, sooner on the clock.
    const [when] = source.startCalls.calls[0] as number[]
    expect(when).toBeCloseTo(1 / 1.06, 9)
    // A hand on it while it sounds bends it, and does not start it again.
    ctx.currentTime = 1.5
    live.setSpeed('tape', 0.95)
    expect(ctx.sources).toHaveLength(1)
    expect(source.playbackRate.lastEvent('setValueAtTime')?.args).toEqual([0.95, 1.5])
    await live.close()
  })
})

describe('LiveEngine live input', () => {
  it('creates no nodes until a stream is attached, then routes it into the master mix', async () => {
    const { ctx, live } = await build()
    const nodesBefore = ctx.allNodes().length
    expect(live.liveInputEnabled).toBe(false)
    expect(live.input.name).toBe('input')

    const { stream } = mockStream()
    live.enableLiveInput(stream)
    expect(live.liveInputEnabled).toBe(true)
    const source = ctx.streamSources[0]
    expect(source.mediaStream).toBe(stream)
    const master = ctx.gains[0]
    // Through the input format, which hands the track a pair whatever the device gave.
    expect(source.isConnectedTo(live.input.gainNode as unknown as MockAudioNode)).toBe(false)
    expect(source.reaches(live.input.gainNode as unknown as MockAudioNode)).toBe(true)
    expect(source.reaches(master)).toBe(true)
    expect(source.reaches(ctx.destination)).toBe(true)
    expect(ctx.allNodes().length).toBeGreaterThan(nodesBefore)
  })

  it('monitoring mutes and unmutes the input strip gate without touching the source', async () => {
    const { ctx, live } = await build()
    live.enableLiveInput(mockStream().stream)
    expect(live.liveInputMonitor).toBe(true)
    ctx.currentTime = 3
    live.setLiveInputMonitor(false)
    expect(live.liveInputMonitor).toBe(false)
    expect(live.input.strip.gate.gain.lastEvent('setTargetAtTime')?.args).toEqual([0, 3, 0.005])
    live.setLiveInputMonitor(true)
    expect(live.input.strip.gate.gain.lastEvent('setTargetAtTime')?.args).toEqual([1, 3, 0.005])
    expect(ctx.streamSources[0].reaches(ctx.gains[0])).toBe(true)
  })

  it('replacing or disabling the input stops the previous capture tracks', async () => {
    const { ctx, live } = await build()
    const first = mockStream()
    const second = mockStream()
    live.enableLiveInput(first.stream)
    live.enableLiveInput(second.stream)
    expect(first.stopped).toEqual(['mic'])
    expect(ctx.streamSources).toHaveLength(2)
    live.disableLiveInput()
    expect(second.stopped).toEqual(['mic'])
    expect(live.liveInputEnabled).toBe(false)
    expect(ctx.streamSources[1].disconnectCalls.count).toBeGreaterThan(0)
  })

  it('close releases the capture device', async () => {
    const { live } = await build()
    const { stream, stopped } = mockStream()
    live.enableLiveInput(stream)
    await live.close()
    expect(stopped).toEqual(['mic'])
  })

  it('hands an iPhone its playback session back when the microphone is let go of, and not while another has taken its place', async () => {
    const { live } = await build()
    // Safari's session as the engine left it when it opened its context.
    const session = { type: 'playback' }
    Object.defineProperty(navigator, 'audioSession', { value: session, configurable: true })
    try {
      const media = {
        getUserMedia: async () => {
          const track = { readyState: 'live', stop: () => void (track.readyState = 'ended') }
          return { getAudioTracks: () => [track], getTracks: () => [track] } as unknown as MediaStream
        },
      }
      live.enableLiveInput(await openMicrophone({ audio: true }, media))
      expect(session.type).toBe('play-and-record')
      // Another device is picked: it is open before the first is let go of.
      live.enableLiveInput(await openMicrophone({ audio: true }, media))
      expect(session.type).toBe('play-and-record')
      live.enableSecondInput(await openMicrophone({ audio: true }, media))
      live.disableLiveInput()
      expect(session.type).toBe('play-and-record')
      live.disableSecondInput()
      expect(session.type).toBe('playback')
      live.enableLiveInput(await openMicrophone({ audio: true }, media))
      expect(session.type).toBe('play-and-record')
      await live.close()
      expect(session.type).toBe('playback')
    } finally {
      Reflect.deleteProperty(navigator, 'audioSession')
    }
  })

  it('lets go of what is its own when its engine was taken down first', async () => {
    const { live } = await build()
    const { stream, stopped } = mockStream()
    live.enableLiveInput(stream)
    await live.keepBuffer({}, { createNode: mockNodeFactory })
    live.setKeepSource('mix')
    // What a render that fails does with the engine it made, before the bounce disposes the one it built on it.
    live.engine.dispose()
    expect(() => live.dispose()).not.toThrow()
    expect(stopped).toEqual(['mic'])
    // And once more, as `close` after it would.
    expect(() => live.dispose()).not.toThrow()
  })

  it('reports the context latency figures and refuses to measure without an input', async () => {
    const { live } = await build()
    expect(live.latency()).toEqual({ sampleRate: 48000, baseLatencySec: 0, outputLatencySec: 0 })
    await expect(live.measureRoundTripLatency()).rejects.toThrow(/Enable the live input/)
  })

  it('plays to the system output until told a device, and moves there as it plays', async () => {
    const { ctx, live } = await build()
    expect(live.outputDeviceId).toBeNull()
    // A browser that cannot choose an output says so, and the sound stays where it is.
    await expect(live.setOutputDevice('interface')).rejects.toThrow(/system output only/)

    const sink = ctx as unknown as { sinkId: string; setSinkId: (sinkId: string) => Promise<void> }
    sink.sinkId = ''
    sink.setSinkId = async (sinkId) => {
      if (sinkId === 'gone') throw new DOMException('the device gone is not found.', 'NotFoundError')
      sink.sinkId = sinkId
    }
    await live.setOutputDevice('interface')
    expect(live.outputDeviceId).toBe('interface')
    await expect(live.setOutputDevice('gone')).rejects.toThrow(/not found/)
    expect(live.outputDeviceId).toBe('interface')
    // Null is the system output again, which the browser spells as no sink at all.
    await live.setOutputDevice(null)
    expect(sink.sinkId).toBe('')
    expect(live.outputDeviceId).toBeNull()
  })

  it('asks the device for a stereo pair and its shortest buffer, with voice processing off', () => {
    expect(liveInputConstraints()).toEqual({
      audio: {
        echoCancellation: false,
        noiseSuppression: false,
        autoGainControl: false,
        // The shortest capture buffer the device has, where it has a choice.
        latency: { ideal: 0 },
        channelCount: { ideal: 2 },
      },
      video: false,
    })
    expect(liveInputConstraints('usb-interface').audio).toMatchObject({
      deviceId: { exact: 'usb-interface' },
      latency: { ideal: 0 },
    })
  })

  it('asks for echo cancelling alone where the speaker stands beside the microphone', () => {
    expect(liveInputConstraints(null, true).audio).toEqual({
      echoCancellation: true,
      noiseSuppression: false,
      autoGainControl: false,
      latency: { ideal: 0 },
      channelCount: { ideal: 2 },
    })
    expect(liveInputConstraints('headset', true).audio).toMatchObject({ echoCancellation: true, deviceId: { exact: 'headset' } })
  })

  it('remembers which channels the input plays, across devices', async () => {
    const { ctx, live } = await build()
    withChannelNodes(ctx)
    expect(live.liveInputMode).toBe('stereo')
    // Set before there is an input: the next one opens in it.
    live.setLiveInputMode('left')
    live.enableLiveInput(mockStream().stream)
    expect(live.liveInputMode).toBe('left')
    const cells = () => ctx.gains.filter((gain) => gain.gain.lastEvent('setTargetAtTime')?.args[2] === 0.005)
    const before = cells().length
    live.setLiveInputMode('mono')
    expect(live.liveInputMode).toBe('mono')
    expect(cells().length).toBeGreaterThanOrEqual(before)
    live.enableLiveInput(mockStream().stream)
    expect(live.liveInputMode).toBe('mono')
    expect(ctx.streamSources[1].reaches(ctx.destination)).toBe(true)
    // The first device's path is gone.
    expect(ctx.streamSources[0].reaches(ctx.destination)).toBe(false)
  })

  it('meters what the device sends, ahead of the monitor switch', async () => {
    const { ctx, live } = await build()
    withChannelNodes(ctx)
    expect(live.liveInputLevel()).toBe(0)
    live.enableLiveInput(mockStream().stream)
    const analysers = ctx.analysers.length
    expect(live.liveInputLevel()).toBe(0)
    const meter = ctx.analysers[analysers]
    expect(ctx.streamSources[0].reaches(meter)).toBe(true)
    meter.level = 0.4
    live.setLiveInputMonitor(false)
    expect(live.liveInputLevel()).toBeCloseTo(0.4, 6)
    meter.level = 3
    expect(live.liveInputLevel()).toBe(1)
    // One meter a side, however often it is read.
    expect(ctx.analysers).toHaveLength(analysers + 2)
    live.disableLiveInput()
    expect(live.liveInputLevel()).toBe(0)
  })

  it('meters each side of the input by itself: a source on one side reads at its own level', async () => {
    const { ctx, live } = await build()
    withChannelNodes(ctx)
    live.enableLiveInput(mockStream().stream)
    const analysers = ctx.analysers.length
    live.liveInputLevel()
    // One analyser on the pair would read it folded down to a single channel: a microphone on input 1 at half.
    expect(ctx.analysers).toHaveLength(analysers + 2)
    const [left, right] = ctx.analysers.slice(analysers)
    expect(ctx.streamSources[0].reaches(left)).toBe(true)
    expect(ctx.streamSources[0].reaches(right)).toBe(true)
    left.level = 0.95
    right.level = 0
    expect(live.liveInputLevel()).toBeCloseTo(0.95, 6)
    left.level = 0
    right.level = 0.3
    expect(live.liveInputLevel()).toBeCloseTo(0.3, 6)
    // Neither is left on the input that went.
    live.disableLiveInput()
    expect(ctx.streamSources[0].reaches(left)).toBe(false)
    expect(ctx.streamSources[0].reaches(right)).toBe(false)
  })

  it('takes a node as the input where a stream goes: a Link channel has no stream', async () => {
    const { ctx, live } = await build()
    withChannelNodes(ctx)
    // What a Link Audio receiver hands over: a node of this context that its owner feeds.
    const output = ctx.createGain()
    const before = ctx.streamSources.length
    live.enableLiveInputNode(output as unknown as AudioNode)
    expect(live.liveInputEnabled).toBe(true)
    expect(live.liveInputStream).toBeNull()
    expect(live.liveInputNode).toBe(output)
    // No microphone was opened for it.
    expect(ctx.streamSources).toHaveLength(before)
    // Through the input format and the input track, into the mix.
    expect(output.isConnectedTo(live.input.gainNode as unknown as MockAudioNode)).toBe(false)
    expect(output.reaches(live.input.gainNode as unknown as MockAudioNode)).toBe(true)
    expect(output.reaches(ctx.destination)).toBe(true)
    // The meter reads it ahead of the monitor switch, as it does a device.
    const analysers = ctx.analysers.length
    live.liveInputLevel()
    expect(output.reaches(ctx.analysers[analysers])).toBe(true)

    live.disableLiveInput()
    expect(live.liveInputEnabled).toBe(false)
    expect(live.liveInputNode).toBeNull()
    expect(output.reaches(ctx.destination)).toBe(false)
  })

  it('plays a node in through the channel modes, in the mode last set', async () => {
    const { ctx, live } = await build()
    withChannelNodes(ctx)
    live.setLiveInputMode('left')
    const output = ctx.createGain()
    live.enableLiveInputNode(output as unknown as AudioNode)
    expect(live.liveInputMode).toBe('left')
    // The matrix is in the path: the node reaches the mix through a splitter.
    expect(output.reaches(ctx.destination)).toBe(true)
    const cells = ctx.gains.filter((gain) => gain.gain.lastEvent('setTargetAtTime')?.args[2] === 0.005)
    expect(cells.length).toBeGreaterThanOrEqual(4)
    live.enableLiveInputNode(output as unknown as AudioNode, 'mono')
    expect(live.liveInputMode).toBe('mono')
  })

  it('swaps a device for a node and a node for a device, ending only what is its own', async () => {
    const { ctx, live } = await build()
    const microphone = mockStream()
    live.enableLiveInput(microphone.stream)
    const output = ctx.createGain()
    live.enableLiveInputNode(output as unknown as AudioNode)
    // The capture device is released; the node is the input.
    expect(microphone.stopped).toEqual(['mic'])
    expect(ctx.streamSources[0].reaches(ctx.destination)).toBe(false)
    expect(output.reaches(ctx.destination)).toBe(true)

    const second = mockStream()
    live.enableLiveInput(second.stream)
    expect(live.liveInputNode).toBeNull()
    expect(live.liveInputStream).toBe(second.stream)
    // Unwired, and left to whoever made it: nothing of the node's own was disconnected.
    expect(output.reaches(ctx.destination)).toBe(false)
    expect(ctx.streamSources[1].reaches(ctx.destination)).toBe(true)
  })

  it('plays a second device in beside the first, on the same track', async () => {
    const { ctx, live } = await build()
    withChannelNodes(ctx)
    const first = mockStream()
    const second = mockStream()
    live.enableLiveInput(first.stream)
    const strip = live.input.gainNode
    expect(live.secondInputStream).toBeNull()

    live.enableSecondInput(second.stream, 'left', 0.5)
    expect(live.secondInputStream).toBe(second.stream)
    expect(ctx.streamSources).toHaveLength(2)
    // Both reach the mix through the one input track, which was not attached again for the second.
    expect(live.input.gainNode).toBe(strip)
    for (const source of ctx.streamSources) {
      expect(source.reaches(strip as unknown as MockAudioNode)).toBe(true)
      expect(source.reaches(ctx.destination)).toBe(true)
    }
    // Nothing of the first was let go of.
    expect(first.stopped).toEqual([])

    live.disableSecondInput()
    expect(second.stopped).toEqual(['mic'])
    expect(live.secondInputStream).toBeNull()
    expect(ctx.streamSources[1].reaches(ctx.destination)).toBe(false)
    // The first plays on, on the track as it stood.
    expect(first.stopped).toEqual([])
    expect(live.input.gainNode).toBe(strip)
    expect(ctx.streamSources[0].reaches(ctx.destination)).toBe(true)
  })

  it('keeps the second device playing while the first is swapped, and the input on while either plays', async () => {
    const { ctx, live } = await build()
    const second = mockStream()
    live.enableLiveInput(mockStream().stream)
    live.enableSecondInput(second.stream)
    const strip = live.input.gainNode
    live.enableLiveInput(mockStream().stream)
    // The first's old path is gone, the new one is in, and the track was not taken off for it.
    expect(ctx.streamSources[0].reaches(ctx.destination)).toBe(false)
    expect(ctx.streamSources[2].reaches(ctx.destination)).toBe(true)
    expect(ctx.streamSources[1].reaches(ctx.destination)).toBe(true)
    expect(live.input.gainNode).toBe(strip)
    expect(second.stopped).toEqual([])

    live.disableLiveInput()
    expect(live.liveInputEnabled).toBe(true)
    expect(ctx.streamSources[1].reaches(ctx.destination)).toBe(true)
    live.disableSecondInput()
    expect(live.liveInputEnabled).toBe(false)
    expect(second.stopped).toEqual(['mic'])
  })

  it('gives the second device a level and a meter of its own', async () => {
    const { ctx, live } = await build()
    withChannelNodes(ctx)
    expect(live.secondInputLevel()).toBe(0)
    live.enableLiveInput(mockStream().stream)
    live.enableSecondInput(mockStream().stream, 'stereo', 0.25)
    const trim = ctx.gains.find((gain) => gain.gain.value === 0.25)!
    expect(ctx.streamSources[1].reaches(trim)).toBe(true)
    expect(ctx.streamSources[0].reaches(trim)).toBe(false)
    ctx.currentTime = 2
    live.setSecondInputGain(1.5)
    expect(trim.gain.lastEvent('setTargetAtTime')?.args).toEqual([1.5, 2, 0.005])
    // Never past what its knob can ask for.
    live.setSecondInputGain(9)
    expect(trim.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(SECOND_INPUT_GAIN_MAX)
    expect(secondInputGain(-1)).toBe(0)
    expect(secondInputGain(Number.NaN)).toBe(1)

    const analysers = ctx.analysers.length
    expect(live.secondInputLevel()).toBe(0)
    expect(ctx.analysers).toHaveLength(analysers + 2)
    const [left, right] = ctx.analysers.slice(analysers)
    // After its own level, and not the first device's sound.
    expect(trim.reaches(left)).toBe(true)
    expect(ctx.streamSources[0].reaches(left)).toBe(false)
    right.level = 0.6
    expect(live.secondInputLevel()).toBeCloseTo(0.6, 6)
    // The first device's meter does not read the second.
    live.liveInputLevel()
    const firstMeter = ctx.analysers[analysers + 2]
    expect(ctx.streamSources[0].reaches(firstMeter)).toBe(true)
    expect(ctx.streamSources[1].reaches(firstMeter)).toBe(false)
    live.disableSecondInput()
    expect(live.secondInputLevel()).toBe(0)
    expect(trim.reaches(left)).toBe(false)
  })

  it('records both devices as they come in, and each for as long as it plays', async () => {
    const { ctx, live } = await build()
    await live.loopRecorder({ latencySec: () => 0.02, onLayer: () => {} }, { createNode: mockNodeFactory })
    const node = ctx.workletNodes.find((worklet) => worklet.name === TAKE_RECORDER_PROCESSOR_NAME)!
    live.setRecordWet(false)
    live.enableLiveInput(mockStream().stream)
    live.enableSecondInput(mockStream().stream)
    expect(ctx.streamSources[0].reaches(node)).toBe(true)
    expect(ctx.streamSources[1].reaches(node)).toBe(true)
    // Another first device: the second is still heard, with the new one.
    live.enableLiveInput(mockStream().stream)
    expect(ctx.streamSources[0].reaches(node)).toBe(false)
    expect(ctx.streamSources[1].reaches(node)).toBe(true)
    expect(ctx.streamSources[2].reaches(node)).toBe(true)
    live.disableSecondInput()
    expect(ctx.streamSources[1].reaches(node)).toBe(false)
    expect(ctx.streamSources[2].reaches(node)).toBe(true)
    // With effects, both go through the one fader.
    live.enableSecondInput(mockStream().stream)
    live.setRecordWet(true)
    const fader = live.input.strip.fader as unknown as MockAudioNode
    expect(fader.isConnectedTo(node)).toBe(true)
    expect(ctx.streamSources[3].reaches(fader)).toBe(true)
    // Both gone, and then one back: what records is pointed at it again.
    live.setRecordWet(false)
    live.disableLiveInput()
    live.disableSecondInput()
    expect(ctx.streamSources[3].reaches(node)).toBe(false)
    live.enableSecondInput(mockStream().stream)
    expect(ctx.streamSources[4].reaches(node)).toBe(true)
  })

  it('plays the second device as a voice over: past the channel and the master’s effects, into its limiter', async () => {
    const { ctx, live } = await build()
    withChannelNodes(ctx)
    live.enableLiveInput(mockStream().stream)
    const strip = live.input.gainNode as unknown as MockAudioNode
    const limiter = live.masterEffects.inserts[1]
    expect(limiter.id).toBe(MASTER_LIMITER)
    const limiterIn = limiter.input as unknown as MockAudioNode

    live.enableSecondInput(mockStream().stream, 'stereo', 0.25, true)
    const trim = ctx.gains.find((gain) => gain.gain.value === 0.25)!
    // Two ways on from its own level: one to where the first device is, one to the limiter.
    const toLimiter = ctx.gains.find((gain) => trim.isConnectedTo(gain) && gain.isConnectedTo(limiterIn))!
    const toChannel = ctx.gains.find((gain) => trim.isConnectedTo(gain) && gain !== toLimiter)!
    expect(toChannel.reaches(strip)).toBe(true)
    // As a voice over the way to the channel is shut and the way to the limiter open.
    expect(toChannel.gain.value).toBe(0)
    expect(toLimiter.gain.value).toBe(1)
    // That way meets nothing of the channel's and nothing on the master ahead of the limiter.
    expect(toLimiter.reaches(strip)).toBe(false)
    for (const ahead of [plateOf(live), live.vibeStage, live.toneStage]) {
      expect(toLimiter.reaches(ahead.input as unknown as MockAudioNode)).toBe(false)
    }
    expect(toLimiter.reaches(ctx.destination)).toBe(true)
    // The first device goes where it went.
    expect(ctx.streamSources[0].reaches(toLimiter)).toBe(false)

    // Back to the channel, and to a voice over again: the two ways cross over, and nothing is wired afresh.
    ctx.currentTime = 3
    live.setSecondInputVoiceOver(false)
    expect(toChannel.gain.lastEvent('setTargetAtTime')?.args).toEqual([1, 3, 0.005])
    expect(toLimiter.gain.lastEvent('setTargetAtTime')?.args).toEqual([0, 3, 0.005])
    live.setSecondInputVoiceOver(true)
    expect(toChannel.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(0)
    expect(toLimiter.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(1)

    // The limiter taken off the master: straight to the master's way out. Put back: into it again.
    const out = live.engine.master.destinationNode as unknown as MockAudioNode
    live.engine.master.removeInsert(limiter)
    expect(toLimiter.isConnectedTo(limiterIn)).toBe(false)
    expect(toLimiter.isConnectedTo(out)).toBe(true)
    live.engine.master.addInsert(limiter)
    expect(toLimiter.isConnectedTo(limiterIn)).toBe(true)
    expect(toLimiter.isConnectedTo(out)).toBe(false)

    live.disableSecondInput()
    expect(toLimiter.isConnectedTo(limiterIn)).toBe(false)
    expect(trim.reaches(ctx.destination)).toBe(false)
    // With no second device a change of the master's chain has nothing to place.
    live.engine.master.removeInsert(limiter)
    live.engine.master.addInsert(limiter)
  })

  it('sends a second device through the channel unless it is a voice over', async () => {
    const { ctx, live } = await build()
    withChannelNodes(ctx)
    live.enableLiveInput(mockStream().stream)
    const limiterIn = live.masterEffects.inserts[1].input as unknown as MockAudioNode
    live.enableSecondInput(mockStream().stream, 'stereo', 0.25)
    const trim = ctx.gains.find((gain) => gain.gain.value === 0.25)!
    const toLimiter = ctx.gains.find((gain) => trim.isConnectedTo(gain) && gain.isConnectedTo(limiterIn))!
    const toChannel = ctx.gains.find((gain) => trim.isConnectedTo(gain) && gain !== toLimiter)!
    expect(toChannel.gain.value).toBe(1)
    expect(toLimiter.gain.value).toBe(0)
    // Nothing to switch while no second device plays.
    live.disableSecondInput()
    live.setSecondInputVoiceOver(true)
    expect(toLimiter.gain.lastEvent('setTargetAtTime')).toBeUndefined()
  })

  it('has Sing listen to the second device alone while one plays in, and to the input again without it', async () => {
    const { ctx, live } = await build()
    withChannelNodes(ctx)
    const sing = (await live.singRecorder({ createNode: mockNodeFactory })).node as unknown as MockAudioNode
    live.enableLiveInput(mockStream().stream)
    expect(ctx.streamSources[0].reaches(sing)).toBe(true)

    // The voice's microphone: Sing goes over to it, ahead of its own level, and lets go of the first device.
    live.enableSecondInput(mockStream().stream, 'left', 0.25)
    const trim = ctx.gains.find((gain) => gain.gain.value === 0.25)!
    expect(ctx.streamSources[1].reaches(sing)).toBe(true)
    expect(ctx.streamSources[0].reaches(sing)).toBe(false)
    expect(trim.reaches(sing)).toBe(false)
    // A voice over or not: it is the same microphone either way.
    live.setSecondInputVoiceOver(true)
    expect(ctx.streamSources[1].reaches(sing)).toBe(true)
    // The first device swapped under it: still the second.
    live.enableLiveInput(mockStream().stream)
    expect(ctx.streamSources[1].reaches(sing)).toBe(true)
    expect(ctx.streamSources[2].reaches(sing)).toBe(false)
    // Another second device: that one.
    live.enableSecondInput(mockStream().stream)
    expect(ctx.streamSources[1].reaches(sing)).toBe(false)
    expect(ctx.streamSources[3].reaches(sing)).toBe(true)

    // The second gone: the input as it comes in again.
    live.disableSecondInput()
    expect(ctx.streamSources[3].reaches(sing)).toBe(false)
    expect(ctx.streamSources[2].reaches(sing)).toBe(true)
    // And with no device at all, nothing.
    live.disableLiveInput()
    expect(ctx.streamSources[2].reaches(sing)).toBe(false)
  })

  it('releases the second device with the engine, and times a round trip on the first alone', async () => {
    const { live } = await build()
    const second = mockStream()
    live.enableSecondInput(second.stream)
    // The chirps are timed through the first device: a second one hears them at a delay of its own.
    await expect(live.measureRoundTripLatency()).rejects.toThrow(/Enable the live input/)
    await live.close()
    expect(second.stopped).toEqual(['mic'])
  })

  it('says how long the master’s chain holds the sound back', async () => {
    const { live } = await build()
    const report = live.engine.latencyReport()
    expect(live.masterLatencySec()).toBeCloseTo(report.masterSamples / report.sampleRate, 12)
    expect(live.masterLatencySec()).toBeGreaterThanOrEqual(0)
  })
})

describe('LiveEngine and the level the master limiter found', () => {
  /** A limiter in place of the real one that reports its gain as the real one does, and remembers what it was told. */
  function limiterThatReports() {
    const state = { lift: 12, told: [] as [string, number][] }
    const register = (devices: DeviceRegistry) => {
      const descriptor = devices.describe(MASTER_LIMITER)
      devices.register(
        {
          ...descriptor,
          create: (context, options) => {
            const node = (context as unknown as MockAudioContext).createGain() as unknown as AudioNode
            const values: Record<string, number> = {}
            for (const [name, spec] of Object.entries(descriptor.params)) values[name] = spec.default
            Object.assign(values, options.params ?? {})
            const device = {
              id: descriptor.id,
              input: node,
              output: node,
              params: descriptor.params,
              meters: { reduction: { id: 0, name: 'Reduction' }, lift: { id: 2, name: 'Lift' } },
              bypass: false,
              latencySec: 0,
              setParam: (name: string, value: number) => {
                values[name] = value
                state.told.push([name, value])
              },
              getParam: (name: string) => values[name] ?? 0,
              meter: (name: string) => (name === 'lift' ? state.lift : 0),
              watchMeters: () => () => {},
              dispose: () => {},
            }
            return device as unknown as Device
          },
        },
        { replace: true },
      )
    }
    return { state, register }
  }
  const AGAIN = [
    ['autoGain', 0],
    ['autoGain', 12],
  ]

  afterEach(() => {
    vi.useRealTimers()
  })

  it('has it listen again when another piece takes the field', async () => {
    const { state, register } = limiterThatReports()
    const { live } = await build(undefined, undefined, register)
    await live.whenRendered()
    state.told.length = 0
    // The same limiter, by its id, in the piece that comes: the engine keeps the device.
    live.document.load(live.playable(createArrangementScore())!)
    expect(state.told).toEqual(AGAIN)
    await live.whenRendered()
    expect(state.told).toEqual(AGAIN)
    await live.close()
  })

  it('has it listen again after an audition that brought the gain down while the piece stood still', async () => {
    const { state, register } = limiterThatReports()
    const { ctx, live } = await build(undefined, undefined, register)
    await live.loadSample(7, new ArrayBuffer(2))
    state.told.length = 0
    live.playSample(7)
    state.lift = 10.2
    live.stopSample()
    expect(state.told).toEqual(AGAIN)

    // A preview is an audition too, and so is one that plays out.
    state.told.length = 0
    state.lift = 12
    vi.useFakeTimers()
    live.playSample(7)
    state.lift = 9
    vi.advanceTimersByTime(1999)
    expect(state.told).toEqual([])
    vi.advanceTimersByTime(1)
    expect(state.told).toEqual(AGAIN)
    vi.useRealTimers()

    state.told.length = 0
    state.lift = 12
    live.playPreview({ sampleRate: 48000, channels: [new Float32Array(480), new Float32Array(480)] })
    state.lift = 11
    live.stopPreview()
    expect(state.told).toEqual(AGAIN)

    // So is a row of the browser, stopped or played out, and one put elsewhere in its sound is still the same audition.
    state.told.length = 0
    state.lift = 12
    live.playSample(7, { atPreviewVolume: true })
    live.playSample(7, { atPreviewVolume: true, fromSec: 1 })
    state.lift = 10
    expect(state.told).toEqual([])
    live.stopSample()
    expect(state.told).toEqual(AGAIN)
    state.told.length = 0
    state.lift = 12
    live.playSample(7, { atPreviewVolume: true })
    state.lift = 8
    ctx.sources.at(-1)!.finish()
    expect(state.told).toEqual(AGAIN)
    await live.close()
  })

  // The audition voice holds 2^21 frames of a sound and plays no more of it
  // (instrument.ts): the audition of a longer one is over there, not at its length.
  it('takes the audition of a sound longer than the voice holds to be over when the voice is', async () => {
    const { state, register } = limiterThatReports()
    const { live } = await build(undefined, undefined, register)
    const long = (1 << 21) + 10 * 48000
    await live.adoptSample(8, { sampleRate: 48000, channels: [new Float32Array(long)] })
    state.told.length = 0
    vi.useFakeTimers()
    live.playSample(8)
    state.lift = 9
    const heardMs = ((1 << 21) / 48000) * 1000
    vi.advanceTimersByTime(Math.floor(heardMs) - 1)
    expect(state.told).toEqual([])
    vi.advanceTimersByTime(2)
    expect(state.told).toEqual(AGAIN)
    vi.useRealTimers()
    await live.close()
  })

  it('leaves it be when the piece plays, and when the audition did not move a level it had found', async () => {
    const { state, register } = limiterThatReports()
    const { live } = await build(undefined, undefined, register)
    await live.loadSample(7, new ArrayBuffer(2))
    state.told.length = 0
    state.lift = 6
    live.playSample(7)
    live.stopSample()
    expect(state.told).toEqual([])

    live.engine.transport.start()
    live.playSample(7)
    state.lift = 3
    live.stopSample()
    expect(state.told).toEqual([])
    await live.close()
  })

  it('watches an audition that began beside the piece from the moment the piece stops', async () => {
    const { state, register } = limiterThatReports()
    const { live } = await build(undefined, undefined, register)
    await live.loadSample(7, new ArrayBuffer(2))
    state.told.length = 0
    state.lift = 6
    live.engine.transport.start()
    live.playSample(7)
    // The piece stops and the sound goes on alone: what it does to the level from here is its own doing.
    live.engine.transport.stop()
    state.lift = 3
    live.stopSample()
    expect(state.told).toEqual(AGAIN)

    // One that left the level alone after the stop leaves it found.
    state.told.length = 0
    state.lift = 6
    live.engine.transport.start()
    live.playSample(7)
    state.lift = 4
    live.engine.transport.stop()
    live.stopSample()
    expect(state.told).toEqual([])
    await live.close()
  })

  it('tells a limiter still owed the telling when the piece starts to play', async () => {
    const { state, register } = limiterThatReports()
    const { live } = await build(undefined, undefined, register)
    await live.whenRendered()
    const level = vi.spyOn(live, 'outputLevel').mockReturnValue(0.3)
    state.told.length = 0
    live.document.load(live.playable(createArrangementScore())!)
    // The last piece still rings.
    expect(state.told).toEqual([])
    live.engine.transport.start()
    expect(state.told).toEqual(AGAIN)
    level.mockRestore()
    await live.close()
  })
})

describe('LiveEngine keeping what was played', () => {
  const takeDevices = { createNode: mockNodeFactory }
  const captures = (ctx: MockAudioContext) =>
    ctx.workletNodes.filter((node) => node.name === TAKE_RECORDER_PROCESSOR_NAME)

  it('listens to everything played unless told otherwise: the keys in the first buffer', async () => {
    const { ctx, live } = await build()
    expect(live.keepSource).toBe('played')
    expect(live.keepChannel).toBe('keys')
    await live.keepBuffer({}, takeDevices)
    const [keys] = captures(ctx)
    expect((live.synth.strip.fader as unknown as MockAudioNode).isConnectedTo(keys!)).toBe(true)
    // A tap: nothing it hears goes on to the mix through it.
    expect(keys!.reaches(ctx.destination)).toBe(false)
  })

  it('gives the live input a buffer of its own, which hears it as takes do', async () => {
    const { ctx, live } = await build()
    const first = await live.keepBuffer({}, takeDevices)
    const [second, again] = await Promise.all([
      live.keepInputBuffer({}, takeDevices),
      live.keepInputBuffer({}, takeDevices),
    ])
    expect(again).toBe(second)
    expect(second).not.toBe(first)
    const [keys, input] = captures(ctx)
    const fader = live.input.strip.fader as unknown as MockAudioNode
    // Nothing to hear until the input is on.
    expect(fader.isConnectedTo(input!)).toBe(false)
    live.enableLiveInput(mockStream().stream)
    expect(fader.isConnectedTo(input!)).toBe(true)
    expect(fader.isConnectedTo(keys!)).toBe(false)
    // Dry, it hears the input as it comes in, like the recorder.
    live.setRecordWet(false)
    expect(fader.isConnectedTo(input!)).toBe(false)
    expect(ctx.streamSources[0].reaches(input!)).toBe(true)
    live.disableLiveInput()
    expect(ctx.streamSources[0].reaches(input!)).toBe(false)
  })

  it('keeps the input in its own buffer in both the choices that listen to it', async () => {
    const { ctx, live } = await build()
    await live.keepBuffer({}, takeDevices)
    const beside = await live.keepInputBuffer({}, takeDevices)
    live.enableLiveInput(mockStream().stream)
    const [keys, input] = captures(ctx)
    const fader = live.input.strip.fader as unknown as MockAudioNode
    const letGo = vi.spyOn(beside, 'reset')
    // The keys alone: the input is no longer listened to, so what was heard of it goes.
    live.setKeepSource('keys')
    expect(live.keepChannel).toBe('keys')
    expect(fader.isConnectedTo(input!)).toBe(false)
    expect(fader.isConnectedTo(keys!)).toBe(false)
    expect(letGo).toHaveBeenCalledTimes(1)
    live.setKeepSource('input')
    expect(live.keepChannel).toBe('input')
    expect(fader.isConnectedTo(input!)).toBe(true)
    expect(fader.isConnectedTo(keys!)).toBe(false)
    // Played listens to the input as well, in the same buffer: it holds what it heard across the change.
    live.setKeepSource('played')
    expect(live.keepChannel).toBe('keys')
    expect(fader.isConnectedTo(input!)).toBe(true)
    expect(letGo).toHaveBeenCalledTimes(1)
  })

  it('takes the whole mix as it goes into a limiter that turns it up, and as it leaves the master otherwise', async () => {
    const { ctx, live } = await build()
    await live.keepBuffer({}, takeDevices)
    const [mix] = captures(ctx)
    const inserts = () => live.engine.master.inserts
    // The master's chain by which device each insert is: the plate, the engine's two stages, and whichever limiter stands there.
    const chain = () =>
      masterOrder(live, { plate: plateOf(live), vibe: live.vibeStage, tone: live.toneStage }).map((name) =>
        name === `unnamed ${MASTER_LIMITER}` ? 'limiter' : name,
      )
    const limiter = () => inserts()[inserts().length - 1]
    const before = () => inserts()[inserts().length - 2].output as unknown as MockAudioNode
    const after = () => limiter().output as unknown as MockAudioNode
    expect(limiter().id).toBe(MASTER_LIMITER)
    live.setKeepSource('mix')
    // A new piece's limiter has Auto gain on: what it adds is in no take.
    expect(before().isConnectedTo(mix!)).toBe(true)
    expect(after().isConnectedTo(mix!)).toBe(false)
    // An effect put in front of the limiter rewires the chain: the take is still what goes into the limiter.
    registerRecorded(live, ctx, 'hall', 'reverb')
    expect(await live.addEffect('master', { deviceId: 'hall' })).toBe(true)
    expect(inserts().map((device) => device.id).slice(-2)).toEqual(['hall', MASTER_LIMITER])
    expect(before().isConnectedTo(mix!)).toBe(true)
    expect(after().isConnectedTo(mix!)).toBe(false)
    // Auto gain off: the mix as it leaves the master, as it always was.
    live.document.apply({ type: 'device.setParam', device: masterLimiterOf(live.document.score)!.id, param: 'autoGain', value: 0 })
    await live.whenRendered()
    await Promise.resolve()
    expect(before().isConnectedTo(mix!)).toBe(false)
    expect(after().isConnectedTo(mix!)).toBe(true)
    // And on again, then switched off whole: bypassed, it turns nothing up.
    live.document.apply({ type: 'device.setParam', device: masterLimiterOf(live.document.score)!.id, param: 'autoGain', value: 12 })
    await live.whenRendered()
    await Promise.resolve()
    expect(before().isConnectedTo(mix!)).toBe(true)
    expect(after().isConnectedTo(mix!)).toBe(false)
    // A second limiter that turns the mix up, in front of every effect but the plate: what it adds is in no take either.
    live.document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'ambient-limiter-2', deviceId: MASTER_LIMITER, params: { autoGain: 12 }, bypass: false },
      index: 1,
    })
    await live.whenRendered()
    await Promise.resolve()
    expect(live.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER, 'hall', MASTER_LIMITER])
    // The engine's stages stand between the plate and it: the take is what leaves the Tone stage.
    expect(chain().slice(0, 3)).toEqual(['plate', 'vibe', 'tone'])
    expect(inserts()[3].id).toBe(MASTER_LIMITER)
    const intoFirst = asNode(live.toneStage.output)
    expect(intoFirst.isConnectedTo(mix!)).toBe(true)
    expect(before().isConnectedTo(mix!)).toBe(false)
    expect(after().isConnectedTo(mix!)).toBe(false)
    // Moved in front of everything, the plate too. The engine's stages do not stand behind a limiter of the
    // master: they are in front of this one now, first on the bus, and the take is still what leaves the Tone
    // stage. The fader feeds the vibe's stage, and no take.
    live.document.apply({ type: 'device.move', id: 'ambient-limiter-2', index: 0 })
    await live.whenRendered()
    await Promise.resolve()
    expect(live.effectIds('master')).toEqual([MASTER_LIMITER, MASTER_REVERB_DEVICE, 'hall', MASTER_LIMITER])
    expect(inserts().map((device) => device.id)).toEqual([
      live.vibeStage.id,
      live.toneStage.id,
      MASTER_LIMITER,
      MASTER_REVERB_DEVICE,
      'hall',
      MASTER_LIMITER,
    ])
    expect(chain().slice(0, 4)).toEqual(['vibe', 'tone', 'limiter', 'plate'])
    const fader = asNode(live.engine.master.input)
    expect(intoFirst.isConnectedTo(mix!)).toBe(true)
    expect(fader.isConnectedTo(mix!)).toBe(false)
    expect(asNode(inserts()[2].output).isConnectedTo(mix!)).toBe(false)
    expect(before().isConnectedTo(mix!)).toBe(false)
    expect(after().isConnectedTo(mix!)).toBe(false)
    live.document.apply({ type: 'device.remove', id: 'ambient-limiter-2' })
    await live.whenRendered()
    await Promise.resolve()
    expect(chain().slice(0, 3)).toEqual(['plate', 'vibe', 'tone'])
    expect(fader.isConnectedTo(mix!)).toBe(false)
    expect(intoFirst.isConnectedTo(mix!)).toBe(false)
    expect(before().isConnectedTo(mix!)).toBe(true)
    live.document.apply({ type: 'device.bypass', device: masterLimiterOf(live.document.score)!.id, bypass: true })
    await live.whenRendered()
    await Promise.resolve()
    expect(before().isConnectedTo(mix!)).toBe(false)
    expect(after().isConnectedTo(mix!)).toBe(true)
    // Pointed elsewhere, the mix is let go of.
    live.setKeepSource('keys')
    expect(after().isConnectedTo(mix!)).toBe(false)
    expect(before().isConnectedTo(mix!)).toBe(false)
  })

  it('holds the input’s own buffer while a take is recorded, and no other', async () => {
    const { live } = await build()
    const first = await live.keepBuffer({}, takeDevices)
    const beside = await live.keepInputBuffer({}, takeDevices)
    const held = (buffer: typeof first) => (buffer as unknown as { held: boolean }).held
    live.holdKeepInput(true)
    expect([held(first), held(beside)]).toEqual([false, true])
    // The input is in that buffer when it is listened to alone as well.
    live.setKeepSource('input')
    expect([held(first), held(beside)]).toEqual([false, true])
    live.holdKeepInput(false)
    expect([held(first), held(beside)]).toEqual([false, false])
    await live.close()
  })

  it('leaves a voice that only plays the Keys out of everything played, and holds the keys while a take is of them', async () => {
    const { live } = await build()
    const first = await live.keepBuffer({}, takeDevices)
    const beside = await live.keepInputBuffer({}, takeDevices)
    const held = (buffer: typeof first) => (buffer as unknown as { held: boolean }).held
    live.enableLiveInput(mockStream().stream)
    expect(live.voiceOnly).toBe(false)
    live.setVoiceOnly(true)
    expect(live.voiceOnly).toBe(true)
    // The microphone is not held beside the notes it played.
    expect([held(first), held(beside)]).toEqual([false, true])
    // Pointed at the input alone, Keep was asked for the voice.
    live.setKeepSource('input')
    expect([held(first), held(beside)]).toEqual([false, false])
    live.setKeepSource('played')
    expect([held(first), held(beside)]).toEqual([false, true])
    // A take is of the Keys then: the buffer that holds them is held for as long as one is recorded.
    expect(live.takeSource).toBe('keys')
    live.holdKeepInput(true)
    expect([held(first), held(beside)]).toEqual([true, true])
    // The strokes or the mix are not what the take is of.
    live.setKeepSource('strokes')
    expect(held(first)).toBe(false)
    live.setKeepSource('played')
    expect([held(first), held(beside)]).toEqual([true, true])
    live.holdKeepInput(false)
    expect([held(first), held(beside)]).toEqual([false, true])
    // The voice is asked for too, or stops playing: the input is kept beside the keys as ever.
    live.setVoiceOnly(false)
    expect(live.takeSource).toBe('input')
    expect([held(first), held(beside)]).toEqual([false, false])
    live.holdKeepInput(true)
    expect([held(first), held(beside)]).toEqual([false, true])
    await live.close()
  })
})

describe('LiveEngine recording the live input', () => {
  const handlers = { latencySec: () => 0.02, onLayer: () => {} }
  const takeDevices = { createNode: mockNodeFactory }
  const capture = (ctx: MockAudioContext) =>
    ctx.workletNodes.find((node) => node.name === TAKE_RECORDER_PROCESSOR_NAME)!

  it('makes one recorder, on first use', async () => {
    const { ctx, live } = await build()
    expect(capture(ctx)).toBeUndefined()
    const [first, second] = await Promise.all([
      live.loopRecorder(handlers, takeDevices),
      live.loopRecorder(handlers, takeDevices),
    ])
    expect(second).toBe(first)
    expect(await live.loopRecorder(handlers, takeDevices)).toBe(first)
    expect(ctx.audioWorklet.modules).toContain('/take-recorder.js')
    expect(first.state).toBe('idle')
  })

  it('records the input after its effects and level, and before the monitor switch', async () => {
    const { ctx, live } = await build()
    live.enableLiveInput(mockStream().stream)
    await live.loopRecorder(handlers, takeDevices)
    const node = capture(ctx)
    const fader = live.input.strip.fader as unknown as MockAudioNode
    const gate = live.input.strip.gate as unknown as MockAudioNode
    expect(live.recordWet).toBe(true)
    expect(fader.isConnectedTo(node)).toBe(true)
    expect(gate.reaches(node)).toBe(false)
    // A tap: nothing the recorder hears goes on to the mix through it.
    expect(node.reaches(ctx.destination)).toBe(false)
  })

  it('records the input as it comes in when asked for dry', async () => {
    const { ctx, live } = await build()
    live.enableLiveInput(mockStream().stream)
    await live.loopRecorder(handlers, takeDevices)
    const node = capture(ctx)
    const fader = live.input.strip.fader as unknown as MockAudioNode
    live.setRecordWet(false)
    expect(live.recordWet).toBe(false)
    expect(fader.isConnectedTo(node)).toBe(false)
    expect(ctx.streamSources[0].reaches(node)).toBe(true)
    expect((live.input.gainNode as unknown as MockAudioNode).reaches(node)).toBe(false)
  })

  it('follows the input to a new device, and lets go when there is none', async () => {
    const { ctx, live } = await build()
    await live.loopRecorder(handlers, takeDevices)
    const node = capture(ctx)
    live.setRecordWet(false)
    live.enableLiveInput(mockStream().stream)
    expect(ctx.streamSources[0].reaches(node)).toBe(true)
    live.enableLiveInput(mockStream().stream)
    expect(ctx.streamSources[0].reaches(node)).toBe(false)
    expect(ctx.streamSources[1].reaches(node)).toBe(true)
    live.disableLiveInput()
    expect(ctx.streamSources[1].reaches(node)).toBe(false)
  })

  it('records a node played in as the input, with its effects or as it comes in', async () => {
    const { ctx, live } = await build()
    await live.loopRecorder(handlers, takeDevices)
    const node = capture(ctx)
    const output = ctx.createGain()
    live.enableLiveInputNode(output as unknown as AudioNode)
    const fader = live.input.strip.fader as unknown as MockAudioNode
    expect(fader.isConnectedTo(node)).toBe(true)
    expect(output.reaches(node)).toBe(true)
    live.setRecordWet(false)
    expect(fader.isConnectedTo(node)).toBe(false)
    expect(output.reaches(node)).toBe(true)
    live.disableLiveInput()
    expect(output.reaches(node)).toBe(false)
  })

  it('records the Keys in place of a voice that only plays them, and the input again after', async () => {
    const { ctx, live } = await build()
    live.enableLiveInput(mockStream().stream)
    const looper = await live.loopRecorder(handlers, takeDevices)
    const node = capture(ctx)
    const fader = live.input.strip.fader as unknown as MockAudioNode
    const keys = live.synth.strip.fader as unknown as MockAudioNode
    const retake = vi.spyOn(looper, 'retake')
    expect(live.takeSource).toBe('input')

    live.setVoiceOnly(true)
    expect(live.takeSource).toBe('keys')
    // After the instrument's effects and level, as Keep hears the keys; nothing of the microphone.
    expect(keys.isConnectedTo(node)).toBe(true)
    expect(fader.isConnectedTo(node)).toBe(false)
    expect(ctx.streamSources[0].reaches(node)).toBe(false)
    // A recording under way goes over with it.
    expect(retake).toHaveBeenCalledTimes(1)
    // Said again, or the input asked for dry: the Keys still, and nothing goes over.
    live.setVoiceOnly(true)
    live.setRecordWet(false)
    expect(keys.isConnectedTo(node)).toBe(true)
    expect(ctx.streamSources[0].reaches(node)).toBe(false)
    expect(retake).toHaveBeenCalledTimes(1)
    // Another microphone under it: still the Keys.
    live.enableLiveInput(mockStream().stream)
    expect(keys.isConnectedTo(node)).toBe(true)
    expect(ctx.streamSources[1].reaches(node)).toBe(false)

    live.setVoiceOnly(false)
    expect(live.takeSource).toBe('input')
    expect(keys.isConnectedTo(node)).toBe(false)
    expect(ctx.streamSources[1].reaches(node)).toBe(true)
    expect(retake).toHaveBeenCalledTimes(2)
    await live.close()
  })

  it('takes a voice on a second device out of the channel while it only plays the Keys: the first is recorded without it', async () => {
    const { ctx, live } = await build()
    withChannelNodes(ctx)
    live.enableLiveInput(mockStream().stream)
    const looper = await live.loopRecorder(handlers, takeDevices)
    const retake = vi.spyOn(looper, 'retake')
    const node = capture(ctx)
    const sing = (await live.singRecorder({ createNode: mockNodeFactory })).node as unknown as MockAudioNode
    const fader = live.input.strip.fader as unknown as MockAudioNode
    const limiterIn = live.masterEffects.inserts[1].input as unknown as MockAudioNode
    live.enableSecondInput(mockStream().stream, 'stereo', 0.25)
    const trim = ctx.gains.find((gain) => gain.gain.value === 0.25)!
    const toLimiter = ctx.gains.find((gain) => trim.isConnectedTo(gain) && gain.isConnectedTo(limiterIn))!
    const toChannel = ctx.gains.find((gain) => trim.isConnectedTo(gain) && gain !== toLimiter)!
    expect(toChannel.gain.value).toBe(1)

    ctx.currentTime = 3
    live.setVoiceOnly(true)
    // The voice is on the second device: its way to the channel is shut, with no click, and the first is recorded as ever.
    expect(toChannel.gain.lastEvent('setTargetAtTime')?.args).toEqual([0, 3, 0.005])
    expect(toLimiter.gain.lastEvent('setTargetAtTime')).toBeUndefined()
    expect(live.takeSource).toBe('input')
    expect(fader.isConnectedTo(node)).toBe(true)
    expect(retake).not.toHaveBeenCalled()
    // Sing hears it ahead of that way, and goes on hearing it.
    expect(ctx.streamSources[1].reaches(sing)).toBe(true)
    // A voice over, and back: the way to the channel stays shut.
    live.setSecondInputVoiceOver(true)
    expect(toChannel.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(0)
    expect(toLimiter.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(1)
    live.setSecondInputVoiceOver(false)
    expect(toChannel.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(0)
    expect(toLimiter.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(0)

    // The first device gone: the second is the whole input, back in its channel, and a take is of the Keys.
    live.disableLiveInput()
    expect(toChannel.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(1)
    expect(live.takeSource).toBe('keys')
    expect(retake).toHaveBeenCalledTimes(1)
    live.enableLiveInput(mockStream().stream)
    expect(toChannel.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(0)
    expect(live.takeSource).toBe('input')

    // A second device opened while the voice only plays the Keys starts out of the channel.
    live.enableSecondInput(mockStream().stream, 'stereo', 0.5)
    const trimNow = ctx.gains.findLast((gain) => gain.gain.value === 0.5)!
    const shut = ctx.gains.find((gain) => trimNow.isConnectedTo(gain) && !gain.isConnectedTo(limiterIn))!
    expect(shut.gain.value).toBe(0)
    // The voice asked for too: in the channel again, beside the first.
    live.setVoiceOnly(false)
    expect(shut.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(1)
    expect(live.takeSource).toBe('input')
    await live.close()
  })

  it('records in time with the transport the engine plays on', async () => {
    const { live } = await build()
    live.enableLiveInput(mockStream().stream)
    const looper = await live.loopRecorder(handlers, takeDevices)
    expect(looper.start()).toBe(false)
    live.engine.transport.start()
    expect(looper.start()).toBe(true)
    live.engine.transport.stop()
    expect(looper.state).not.toBe('recording')
    await live.close()
  })

  it('puts the tape back to its own speed as a recording begins, and holds it there', async () => {
    const { ctx, live } = await build()
    live.enableLiveInput(mockStream().stream)
    const looper = await live.loopRecorder(handlers, takeDevices)
    const transport = live.engine.transport
    transport.start()
    ctx.currentTime = 2
    expect(live.setSpeed('tape', 1.04)).toBe(true)
    ctx.currentTime = 3
    expect(live.speedHeld).toBe(false)

    expect(looper.start()).toBe(true)
    // A recording counts the timeline off the audio clock: the two run together again.
    expect(live.speed).toBe(1)
    expect(live.speedOf('tape')).toBe(1)
    expect(live.speedHeld).toBe(true)
    // Where the tape had got to is where the recording starts from.
    expect(transport.anchor).toMatchObject({ contextTime: 3 })
    expect(transport.anchor!.positionSec).toBeCloseTo(2 + 1.04, 9)
    expect(looper.state).toBe('recording')

    // A hand has nothing to push, and the recording is not ended by one trying.
    expect(live.setSpeed('tape', 0.97)).toBe(false)
    expect(live.speed).toBe(1)
    expect(live.setSpeed('tape', 1)).toBe(true)
    expect(looper.state).toBe('recording')

    transport.stop()
    expect(looper.state).not.toBe('recording')
    await live.close()
  })

  /** A take with its sound loaded and its track made, as the page has it when a layer lands. */
  async function take(live: LiveEngine, sampleId: number, seconds: number) {
    await live.adoptSample(sampleId, {
      sampleRate: 48000,
      channels: [new Float32Array(48000 * seconds)],
    })
    return addSound(live, sampleId)
  }
  const head = { sampleRate: 48000, channels: [new Float32Array(48000 * 2)] }
  /** Where a stand-in's head plays in these tests: straight out, as before its take has a track. */
  const beside = (ctx: MockAudioContext, live: LiveEngine) =>
    plainStandIn(asAudioContext(ctx), live.context.destination)

  it('gives a stand-in the rest of its layer, through the track of the take', async () => {
    vi.useFakeTimers()
    const { ctx, live } = await build()
    const brush = await take(live, 77, 30)
    ctx.currentTime = 4
    const bridge = new TakeBridge(asAudioContext(ctx), beside(ctx, live), head, 4)
    ctx.currentTime = 4.2
    const sources = ctx.sources.length
    let ready = false
    void live.standInFor(77, bridge, 30).then(() => {
      ready = true
    })
    await vi.advanceTimersByTimeAsync(50)
    const rest = ctx.sources[sources]
    expect(rest.buffer).toBe(live.sample(77)?.buffer)
    expect(rest.startCalls.calls[0]![0]).toBeCloseTo(4.2 + HANDOVER_LEAD_SEC, 9)
    expect(rest.reaches(brush.track.strip.input as unknown as MockAudioNode)).toBe(true)
    expect(bridge.endsAt).toBeCloseTo(34, 9)
    // The start has long passed: the stroke can go on the field at once.
    expect(ready).toBe(true)
  })

  it('waits for the start of the stroke to pass before it is laid down', async () => {
    vi.useFakeTimers()
    const { ctx, live } = await build()
    await take(live, 78, 30)
    ctx.currentTime = 6
    // Set for a moment from now: too soon for the scheduler, so the stand-in plays it.
    const bridge = new TakeBridge(asAudioContext(ctx), beside(ctx, live), head, 6.1)
    let ready = false
    void live.standInFor(78, bridge, 30).then(() => {
      ready = true
    })
    await vi.advanceTimersByTimeAsync(60)
    expect(ready).toBe(false)
    ctx.currentTime = 6.1 + STROKE_PASSED_SEC + 0.001
    await vi.advanceTimersByTimeAsync(200)
    expect(ready).toBe(true)
    expect(bridge.playingAt(ctx.currentTime)).toBe(true)
  })

  it('leaves a stroke whose start is well ahead to the scheduler', async () => {
    const { ctx, live } = await build()
    await take(live, 79, 30)
    ctx.currentTime = 6
    const bridge = new TakeBridge(asAudioContext(ctx), beside(ctx, live), head, 6 + STROKE_LEAD_SEC + 0.1)
    const sources = ctx.sources.length
    await live.standInFor(79, bridge, 30)
    expect(ctx.sources).toHaveLength(sources)
    expect(bridge.playingAt(ctx.currentTime)).toBe(false)
    expect(ctx.sources[sources - 1].stopCalls.count).toBe(1)
  })

  it('stops a stand-in when its stroke is taken off the field again', async () => {
    vi.useFakeTimers()
    const { ctx, live } = await build()
    const brush = await take(live, 80, 30)
    const stroke = { ...clip('take-stroke', 80), durationSec: 30 }
    ctx.currentTime = 4
    const bridge = new TakeBridge(asAudioContext(ctx), beside(ctx, live), head, 4)
    ctx.currentTime = 4.2
    const waiting = live.standInFor(80, bridge, 30)
    await vi.advanceTimersByTimeAsync(50)
    await waiting
    vi.useRealTimers()
    // Edits before the stroke is on the field leave the stand-in playing.
    await edit(live, { type: 'clip.add', track: 'brush-80', clip: stroke })
    await edit(live, { type: 'clip.remove', track: 'brush-80', id: stroke.id })
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(bridge.playingAt(ctx.currentTime)).toBe(true)

    await edit(live, { type: 'clip.add', track: 'brush-80', clip: stroke })
    live.takeLaid(80, stroke.id)
    await edit(live, { type: 'clip.remove', track: 'brush-80', id: stroke.id })
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(bridge.playingAt(ctx.currentTime)).toBe(false)
  })

  it('stops a stand-in when its stroke is taken off, though another stroke of the take stays', async () => {
    const { ctx, live } = await build()
    await take(live, 86, 30)
    const { bridge } = await standingIn(ctx, live, 86)
    const stroke = { ...clip('take-stroke', 86), durationSec: 30 }
    await edit(live, { type: 'clip.add', track: 'brush-86', clip: stroke })
    live.takeLaid(86, stroke.id)
    // The take is painted a second time, further along.
    await edit(live, {
      type: 'clip.add',
      track: 'brush-86',
      clip: { ...clip('painted-again', 86), startSec: 20, durationSec: 5 },
    })
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(bridge.playingAt(ctx.currentTime)).toBe(true)

    await edit(live, { type: 'clip.remove', track: 'brush-86', id: stroke.id })
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(bridge.playingAt(ctx.currentTime)).toBe(false)
    await live.close()
  })

  it('does not take a stroke for gone before the graph has caught up with it', async () => {
    const { ctx, live } = await build()
    await take(live, 87, 30)
    const { bridge } = await standingIn(ctx, live, 87)
    const stroke = { ...clip('take-stroke', 87), durationSec: 30 }
    // Written to the document and reported laid in the same turn, as the page does.
    const added = edit(live, { type: 'clip.add', track: 'brush-87', clip: stroke })
    live.takeLaid(87, stroke.id)
    await added
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(bridge.playingAt(ctx.currentTime)).toBe(true)
    await live.close()
  })

  /** A stand-in for take `sampleId` with the rest of its layer set to play, as when the layer has just landed. */
  async function standingIn(
    ctx: MockAudioContext,
    live: LiveEngine,
    sampleId: number,
    place?: Parameters<LiveEngine['standInFor']>[3],
  ) {
    vi.useFakeTimers()
    ctx.currentTime = 4
    const bridge = new TakeBridge(asAudioContext(ctx), beside(ctx, live), head, 4)
    ctx.currentTime = 4.2
    const sources = ctx.sources.length
    const waiting = live.standInFor(sampleId, bridge, 30, place)
    await vi.advanceTimersByTimeAsync(50)
    await waiting
    vi.useRealTimers()
    return { bridge, rest: ctx.sources[sources]! }
  }

  it('plays the rest of a stand-in as its stroke will sound: its level, its side, its top end, its room', async () => {
    const { ctx, live } = await build()
    const brush = await take(live, 81, 30)
    const [panners, filters, convolvers] = [ctx.panners.length, ctx.filters.length, ctx.convolvers.length]
    const { rest } = await standingIn(ctx, live, 81, { gainDb: -6, pan: 0.4, lowpassHz: 6000, spaceDb: -12 })

    // The nodes a placed clip plays through, in front of the take's own track.
    expect(ctx.panners).toHaveLength(panners + 1)
    expect(ctx.panners.at(-1)!.pan.value).toBeCloseTo(0.4, 6)
    expect(ctx.filters).toHaveLength(filters + 1)
    expect(ctx.filters.at(-1)!.frequency.value).toBe(6000)
    expect(ctx.convolvers).toHaveLength(convolvers + 1)
    expect(ctx.convolvers.at(-1)!.buffer).toBe(live.engine.spaceImpulse())
    expect(rest.reaches(ctx.panners.at(-1)!)).toBe(true)
    expect(rest.reaches(ctx.convolvers.at(-1)!)).toBe(true)
    expect(ctx.panners.at(-1)!.reaches(brush.track.strip.input as unknown as MockAudioNode)).toBe(true)
    expect(ctx.convolvers.at(-1)!.reaches(brush.track.strip.input as unknown as MockAudioNode)).toBe(true)
    await live.close()
  })

  it('plays a stand-in straight into the track where the field is flat', async () => {
    const { ctx, live } = await build()
    await take(live, 82, 30)
    const [panners, filters] = [ctx.panners.length, ctx.filters.length]
    await standingIn(ctx, live, 82, { gainDb: 0 })
    expect(ctx.panners).toHaveLength(panners)
    expect(ctx.filters).toHaveLength(filters)
    await live.close()
  })

  it('holds the tape at its own speed until a take that is standing in has played through', async () => {
    const { ctx, live } = await build()
    await take(live, 84, 30)
    expect(live.speedHeld).toBe(false)
    const { bridge } = await standingIn(ctx, live, 84)
    // The stand-in plays by the clock: a tape pushed under it would run away from it.
    expect(bridge.playingAt(ctx.currentTime)).toBe(true)
    expect(live.speedHeld).toBe(true)
    expect(live.setSpeed('tape', 1.03)).toBe(false)
    expect(live.speed).toBe(1)
    // Stopped, as the transport does when it stops, it holds nothing.
    bridge.stop()
    expect(live.speedHeld).toBe(false)
    expect(live.setSpeed('tape', 1.03)).toBe(true)
    await live.close()
  })

  it('keeps the rest of a stand-in set to play through an edit made before it starts', async () => {
    const { ctx, live } = await build()
    const brush = await take(live, 83, 30)
    live.engine.transport.start()
    const { bridge, rest } = await standingIn(ctx, live, 83)
    // The layer's own stroke goes on the field before the rest has begun:
    // the scheduler takes back what it had set to play, and this is not its.
    expect(rest.startCalls.calls[0]![0]).toBeGreaterThan(ctx.currentTime)
    await edit(live, { type: 'clip.add', track: 'brush-83', clip: { ...clip('take-stroke', 83), durationSec: 30 } })
    expect(rest.stopCalls.count).toBe(0)
    expect(rest.reaches(brush.track.strip.input as unknown as MockAudioNode)).toBe(true)
    expect(bridge.playingAt(ctx.currentTime)).toBe(true)
    await live.close()
  })

  it('does not enter a take\'s stroke under the playhead while its stand-in plays it', async () => {
    const { ctx, live } = await build()
    await take(live, 86, 30)
    live.engine.transport.start()
    const { bridge, rest } = await standingIn(ctx, live, 86)
    const sources = ctx.sources.length
    // The stroke is laid with the playhead well inside it, as every take's is.
    await edit(live, { type: 'clip.add', track: 'brush-86', clip: { ...clip('take-stroke', 86), durationSec: 30 } })
    live.takeLaid(86, 'take-stroke')
    await new Promise((resolve) => setTimeout(resolve, REJOIN_SETTLE_MS + 30))
    expect(bridge.playingAt(ctx.currentTime)).toBe(true)
    expect(ctx.sources).toHaveLength(sources)
    expect(rest.stopCalls.count).toBe(0)
    await live.close()
  })

  it('moves a stand-in with its stroke when that is dragged down the field', async () => {
    const { ctx, live } = await build()
    await take(live, 84, 30)
    const { bridge } = await standingIn(ctx, live, 84, { gainDb: 0, pan: 0 })
    const stroke = { ...clip('take-stroke', 84), durationSec: 30, pan: 0 }
    await edit(live, { type: 'clip.add', track: 'brush-84', clip: stroke })
    live.takeLaid(84, stroke.id)
    const panner = ctx.panners.at(-1)!
    expect(panner.pan.eventsFor('setTargetAtTime')).toHaveLength(0)

    await edit(live, {
      type: 'clip.update',
      track: 'brush-84',
      id: stroke.id,
      patch: { gainDb: -4, pan: -0.5, lowpassHz: 9000 },
    })
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(panner.pan.lastEvent('setTargetAtTime')?.args[0]).toBeCloseTo(-0.5, 6)
    expect(ctx.filters.at(-1)!.frequency.lastEvent('setTargetAtTime')?.args[0]).toBe(9000)
    expect(bridge.playingAt(ctx.currentTime)).toBe(true)
    await live.close()
  })

  it('takes a stand-in\'s track down once its sound and its room have gone', async () => {
    const { ctx, live } = await build()
    const brush = await take(live, 85, 30)
    await standingIn(ctx, live, 85, { gainDb: -6, pan: 0.4, spaceDb: -12 })
    const room = ctx.convolvers.at(-1)!
    expect(room.reaches(brush.track.strip.input as unknown as MockAudioNode)).toBe(true)
    // The stand-in has ended, but its room has not died away yet: the track stays.
    ctx.currentTime = 4 + 30 + live.engine.spaceImpulse().duration / 2
    await edit(live, { type: 'clip.add', track: 'brush-85', clip: clip('soon', 85) })
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(room.reaches(brush.track.strip.input as unknown as MockAudioNode)).toBe(true)
    // Long after: the next change to the graph sweeps it up.
    ctx.currentTime = 4 + 30 + live.engine.spaceImpulse().duration + 5
    await edit(live, { type: 'clip.add', track: 'brush-85', clip: clip('later', 85) })
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(room.reaches(brush.track.strip.input as unknown as MockAudioNode)).toBe(false)
    await live.close()
  })

  it('close takes the recorder down with the engine', async () => {
    const { ctx, live } = await build()
    live.enableLiveInput(mockStream().stream)
    const looper = await live.loopRecorder(handlers, takeDevices)
    live.engine.transport.start()
    looper.start()
    await live.close()
    expect(looper.state).toBe('idle')
    expect(capture(ctx).port.onmessage).toBeNull()
  })
})

// The workstation's controls through the library's `ControlSurface` (U36):
// what `LiveEngine.applyControl` did in U27, now written by the surface's
// bindings — and a stored U27 table keeps driving the same targets.

const decoder = new MidiDecoder({ pair14Bit: false })
const midi = (...bytes: number[]): ControlEvent => decoder.decode(Uint8Array.from(bytes))[0]
const cc = (controller: number, value: number, channel = 1): ControlEvent =>
  midi(0xb0 | (channel - 1), controller, value)
const noteOn = (note: number, velocity = 100, channel = 1): ControlEvent =>
  midi(0x90 | (channel - 1), note, velocity)
const noteOff = (note: number, channel = 1): ControlEvent => midi(0x80 | (channel - 1), note, 0)

function memoryStorage(initial: Record<string, string> = {}) {
  const data = new Map(Object.entries(initial))
  const storage: StorageLike = {
    getItem: (key) => data.get(key) ?? null,
    setItem: (key, value) => void data.set(key, value),
    removeItem: (key) => void data.delete(key),
  }
  return { storage, data }
}

/** Exactly what U27's `serializeMidiMap` wrote under `ambient-live:midi-map`. */
const U27_STORED_TABLE = JSON.stringify({
  format: AMBIENT_LIVE_MIDI_MAP_FORMAT,
  mappings: [
    { source: { kind: 'cc', channel: 1, controller: 74 }, target: 'reverb.mix' },
    { source: { kind: 'cc', channel: 1, controller: 74 }, target: 'reverb.decay' },
    { source: { kind: 'cc', channel: 1, controller: 20 }, target: 'input.monitor' },
    { source: { kind: 'note', channel: 1, note: 37 }, target: 'synth.level' },
    { source: { kind: 'cc', channel: 2, controller: 7 }, target: 'master.gain' },
  ],
})

const setParams = (node: MockAudioWorkletNode) =>
  node.port.posted.calls
    .map((c) => c[0] as { type: string; paramId: number; value: number })
    .filter((message) => message.type === 'set-param')
    .map(({ paramId, value }) => ({ paramId, value }))

async function buildWithSurface(stored = U27_STORED_TABLE) {
  const { ctx, live } = await build()
  const { storage, data } = memoryStorage(stored ? { [MIDI_MAP_STORAGE_KEY]: stored } : {})
  const surface = createLiveControlSurface(() => live, { storage })
  return { ctx, live, surface, storage, data }
}

/** What a recorded device was made with, and every parameter written to it since. */
interface Recorded {
  device: Device & { dispose: ReturnType<typeof vi.fn> }
  node: MockAudioNode
  made: Record<string, number>
  sets: [string, number][]
}

const RECORDED_PARAMS = {
  tone: { id: 0, name: 'Tone', min: 0, max: 1, default: 0.5, taper: 'linear', unit: '' },
  volume: { id: 1, name: 'Volume', min: 0, max: 1, default: 1, taper: 'linear', unit: '' },
} as const

/** A registry device that needs no module and remembers its settings; `fail` makes it refuse to load. */
function registerRecorded(
  live: LiveEngine,
  ctx: MockAudioContext,
  id: string,
  category: DeviceDescriptor['category'],
  fail = false,
): Recorded[] {
  const made: Recorded[] = []
  // The registry outlives one engine: a test before this one may have left the id behind.
  if (live.engine.devices.has(id)) live.engine.devices.unregister(id)
  live.engine.devices.register({
    id,
    name: id,
    kind: 'wasm',
    category,
    version: 1,
    params: RECORDED_PARAMS,
    presets: { Dark: { tone: 0.1 }, Quiet: { volume: 0.25 } },
    create: async (_context, options) => {
      if (fail) throw new Error(`${id} would not load`)
      const node = ctx.createGain()
      const sets: [string, number][] = []
      const device = {
        id,
        input: node as unknown as AudioNode,
        output: node as unknown as AudioNode,
        params: RECORDED_PARAMS,
        setParam: (name: string, value: number) => sets.push([name, value]),
        getParam: () => 0,
        bypass: false,
        latencySec: 0,
        dispose: vi.fn(),
        ...(category === 'instrument' ? { noteOn: () => {}, noteOff: () => {} } : {}),
      }
      made.push({ device, node, made: { ...options?.params }, sets })
      return device
    },
  })
  return made
}

function preset(
  id: string,
  instrument: PatchDevice,
  effects: PatchDevice[] = [],
): Patch & { instrument: PatchDevice } {
  return { id, name: id, category: 'pad', description: '', instrument, effects }
}

function chain(id: string, effects: PatchDevice[]): Patch {
  return { id, name: id, category: 'space', description: '', effects }
}

/**
 * The devices of a kind that are in the graph. The engine makes a device once
 * to find out that it loads, and takes that one down again.
 */
const standing = (made: Recorded[]) =>
  made.filter((entry) => entry.device.dispose.mock.calls.length === 0)

const instrumentInserts = (live: LiveEngine) =>
  findTrack(live.document.score, SYNTH_TRACK)!.strip.inserts

describe('LiveEngine presets', () => {
  it('loads a preset: its instrument on its settings, its effects in place of the track’s', async () => {
    const { ctx, live } = await build()
    const pads = registerRecorded(live, ctx, 'pad', 'instrument')
    const halls = registerRecorded(live, ctx, 'hall', 'reverb')
    const echoes = registerRecorded(live, ctx, 'echo', 'delay')
    await live.loadChain('instrument', chain('before', [{ deviceId: 'hall' }]))
    const [old] = standing(halls)

    const landed = await live.loadPreset(
      preset('warm', { deviceId: 'pad', preset: 'Dark', params: { volume: 0.5 } }, [
        { deviceId: 'echo', params: { tone: 0.3 } },
        { deviceId: 'hall', preset: 'Quiet', bypass: true },
      ]),
    )
    expect(landed).toBe('swapped')
    expect(live.instrumentId).toBe('pad')
    const [pad] = standing(pads)
    const [echo] = standing(echoes)
    const [hall] = standing(halls)
    expect(live.synth.device === pad.device).toBe(true)
    // A device preset names every parameter; the explicit values go over it.
    expect(pad.made).toEqual({ tone: 0.1, volume: 0.5 })
    expect(live.synth.strip.inserts).toEqual([echo.device, hall.device])
    expect(echo.made).toMatchObject({ tone: 0.3 })
    expect(hall.made).toMatchObject({ volume: 0.25 })
    expect(hall.device.bypass).toBe(true)
    expect(old.device.dispose).toHaveBeenCalledTimes(1)

    // It is written in the arrangement as the preset says it, so it is saved with it…
    expect(instrumentOf(live.document.score)).toMatchObject({
      deviceId: 'pad',
      preset: 'Dark',
      params: { volume: 0.5 },
    })
    expect(instrumentInserts(live).map((device) => device.deviceId)).toEqual(['echo', 'hall'])
    expect(instrumentInserts(live)[1]).toMatchObject({ preset: 'Quiet', bypass: true })
    // …and the whole load is one undo step.
    live.document.undo()
    await live.whenRendered()
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.effectIds('instrument')).toEqual(['hall'])
    live.document.redo()
    await live.whenRendered()
    expect(live.instrumentId).toBe('pad')
    expect(live.effectIds('instrument')).toEqual(['echo', 'hall'])
    await live.close()
  })

  it('ends a key pressed on the new instrument while the effects that came with it still load', async () => {
    const { ctx, live } = await build()
    const log: string[] = []
    registerInstrument(live, ctx, 'pad', log)
    // An effect that takes a moment to load, as a module does: the instrument plays before it is there.
    if (live.engine.devices.has('slow-hall')) live.engine.devices.unregister('slow-hall')
    live.engine.devices.register({
      id: 'slow-hall',
      name: 'slow-hall',
      kind: 'wasm',
      category: 'reverb',
      version: 1,
      params: RECORDED_PARAMS,
      create: async () => {
        await new Promise((resolve) => setTimeout(resolve, 20))
        const node = ctx.createGain() as unknown as AudioNode
        return {
          id: 'slow-hall',
          input: node,
          output: node,
          params: RECORDED_PARAMS,
          setParam: () => {},
          getParam: () => 0,
          bypass: false,
          latencySec: 0,
          dispose: vi.fn(),
        }
      },
    })
    // The keys as the page wires them: through the router, which is told of
    // another instrument once the graph has caught up with the arrangement.
    const router = new NoteRouter({
      noteOn: (noteId, frequency, gain, share) => live.noteOn(noteId, frequency, gain ?? live.keyGain * share),
      noteOff: (noteId) => live.noteOff(noteId),
      instrument: () => live.synth.device,
    })
    let playing: unknown = live.synth.device
    live.onRendered(() => {
      if (live.synth.device !== playing) router.handOver()
      playing = live.synth.device
    })

    const loading = live.loadPreset(preset('held', { deviceId: 'pad' }, [{ deviceId: 'slow-hall' }]))
    await vi.waitFor(() => expect(live.synth.device.id).toBe('pad'), { interval: 1 })
    router.press('keys', 60, null)
    await expect(loading).resolves.toBe('swapped')
    router.release('keys', 60)
    expect(log).toEqual(['pad on 60', 'pad off 60'])
    await live.close()
  })

  it('sets the instrument already playing to another preset’s state without swapping it', async () => {
    const { ctx, live } = await build()
    const pads = registerRecorded(live, ctx, 'pad', 'instrument')
    const halls = registerRecorded(live, ctx, 'hall', 'reverb')
    await live.loadPreset(preset('one', { deviceId: 'pad', params: { tone: 0.9 } }, [{ deviceId: 'hall' }]))
    const [pad] = standing(pads)
    const [first] = standing(halls)
    const instance = instrumentOf(live.document.score)!.id

    const landed = await live.loadPreset(
      preset('two', { deviceId: 'pad', preset: 'Dark' }, [{ deviceId: 'hall', preset: 'Dark' }]),
    )
    expect(landed).toBe('updated')
    // The same instrument goes on playing: what it holds is not cut off.
    expect(standing(pads)).toEqual([pad])
    expect(live.synth.device === pad.device).toBe(true)
    expect(instrumentOf(live.document.score)).toEqual({
      id: instance,
      deviceId: 'pad',
      preset: 'Dark',
      params: {},
      bypass: false,
    })
    // Nothing of the preset before survives.
    expect(pad.sets.at(-1)).toEqual(['tone', 0.1])
    const [second] = standing(halls)
    expect(second).not.toBe(first)
    expect(live.synth.strip.inserts).toEqual([second.device])
    expect(first.device.dispose).toHaveBeenCalledTimes(1)
    await live.close()
  })

  it('loads a preset of the sine core: back on the track, at the preset\u2019s level', async () => {
    const { ctx, live } = await build()
    registerRecorded(live, ctx, 'pad', 'instrument')
    const halls = registerRecorded(live, ctx, 'hall', 'reverb')
    await live.setInstrument('pad')

    const sine = preset('sine-hall', { deviceId: BUILT_IN_INSTRUMENT, params: { gain: 0.2 } }, [
      { deviceId: 'hall' },
    ])
    expect(await live.loadPreset(sine)).toBe('swapped')
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.synth.strip.inserts).toEqual([standing(halls)[0].device])
    expect(live.synth.device.getParam('gain')).toBe(0.2)
    // Already on the sine, the next one changes what it runs through; one that
    // names no level puts the sine back on its own.
    const core = live.synth.device
    const plain = preset('sine-plain', { deviceId: BUILT_IN_INSTRUMENT })
    expect(await live.loadPreset(plain)).toBe('updated')
    expect(live.synth.device).toBe(core)
    expect(live.synth.strip.inserts).toEqual([])
    expect(core.getParam('gain')).toBe(1)

    // Picked in the instrument list after a preset, the sine is the one a new piece starts on, at its level.
    await live.setInstrument('pad')
    await live.setInstrument(BUILT_IN_INSTRUMENT)
    expect(live.synth.device.getParam('gain')).toBeCloseTo(SINE_GAIN, 6)
    await live.close()
  })

  it('brings a preset’s own tuning in the same step, and lets it go with the preset; one given by hand stays', async () => {
    const { ctx, live } = await build()
    registerRecorded(live, ctx, 'pad', 'instrument')
    registerRecorded(live, ctx, 'bell', 'instrument')
    const tunings = () => live.document.score.meta?.tunings
    const tuned: Patch = { ...preset('gong', { deviceId: 'pad' }), tuning: 'pelog' }
    await live.loadPreset(tuned)
    expect(tunings()).toEqual({ synth: { name: 'pelog', preset: true } })
    expect(live.ownKeysTuning).toBe('pelog')
    live.document.undo()
    await live.whenRendered()
    expect(tunings()).toBeUndefined()

    await live.loadPreset(tuned)
    await live.loadPreset(preset('plain', { deviceId: 'pad' }))
    expect(tunings()).toBeUndefined()
    // So does another instrument picked by itself, as one step.
    await live.loadPreset(tuned)
    await live.setInstrument('bell')
    expect(tunings()).toBeUndefined()
    live.document.undo()
    await live.whenRendered()
    expect(live.instrumentId).toBe('pad')
    expect(tunings()).toEqual({ synth: { name: 'pelog', preset: true } })

    // Given by hand, it is the Keys' and not the preset's.
    live.document.apply({ type: 'score.setMeta', patch: { tunings: { synth: { name: 'blue', root: 4 } } } })
    live.document.endGesture()
    await live.loadPreset(preset('plain', { deviceId: 'pad' }))
    await live.setInstrument('bell')
    expect(tunings()).toEqual({ synth: { name: 'blue', root: 4 } })
    await live.close()
  })

  it('changes nothing when a preset’s effect or instrument fails to load', async () => {
    const { ctx, live } = await build()
    registerRecorded(live, ctx, 'pad', 'instrument')
    registerRecorded(live, ctx, 'broken-pad', 'instrument', true)
    const halls = registerRecorded(live, ctx, 'hall', 'reverb')
    registerRecorded(live, ctx, 'broken', 'delay', true)
    await live.loadChain('instrument', chain('kept', [{ deviceId: 'hall' }]))
    const [kept] = standing(halls)
    const before = live.document.score

    await expect(
      live.loadPreset(preset('bad', { deviceId: 'pad' }, [{ deviceId: 'hall' }, { deviceId: 'broken' }])),
    ).rejects.toThrow(/would not load/)
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.synth.strip.inserts).toEqual([kept.device])

    await expect(
      live.loadPreset(preset('worse', { deviceId: 'broken-pad' }, [{ deviceId: 'hall' }])),
    ).rejects.toThrow(/would not load/)
    await expect(
      live.loadPreset(preset('lost', { deviceId: 'pad' }, [{ deviceId: 'not-in-this-build' }])),
    ).rejects.toThrow(/"lost" cannot be loaded/)
    await expect(live.loadPreset(chain('no-instrument', []))).rejects.toThrow(/no instrument/)
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.synth.strip.inserts).toEqual([kept.device])
    // Nothing of what was tried is left behind, and the arrangement was never told.
    expect(standing(halls)).toEqual([kept])
    expect(live.document.score).toBe(before)
    await live.close()
  })

  it('drops a preset when another piece takes the field while its devices are being tried', async () => {
    const { ctx, live } = await build()
    registerRecorded(live, ctx, 'pad', 'instrument')
    registerRecorded(live, ctx, 'hall', 'reverb')
    const loading = live.loadPreset(preset('first', { deviceId: 'pad' }, [{ deviceId: 'hall' }]))
    live.document.load(live.playable(createArrangementScore())!)
    await expect(loading).resolves.toBe('superseded')
    await live.whenRendered()
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.synth.strip.inserts).toEqual([])
    expect(live.document.canUndo).toBe(false)
  })

  it('lets the last preset win when two load at once', async () => {
    const { ctx, live } = await build()
    const pads = registerRecorded(live, ctx, 'pad', 'instrument')
    const bells = registerRecorded(live, ctx, 'bells', 'instrument')
    const halls = registerRecorded(live, ctx, 'hall', 'reverb')
    const echoes = registerRecorded(live, ctx, 'echo', 'delay')

    const landed = await Promise.all([
      live.loadPreset(preset('first', { deviceId: 'pad' }, [{ deviceId: 'hall' }])),
      live.loadPreset(preset('second', { deviceId: 'bells' }, [{ deviceId: 'echo' }])),
    ])
    expect(landed).toEqual(['superseded', 'swapped'])
    expect(live.instrumentId).toBe('bells')
    expect(live.synth.device === standing(bells)[0].device).toBe(true)
    expect(live.synth.strip.inserts).toEqual([standing(echoes)[0].device])
    expect(standing(pads)).toEqual([])
    expect(standing(halls)).toEqual([])
    // One load landed, so there is one step to undo.
    live.document.undo()
    expect(live.document.canUndo).toBe(false)
    await live.close()
  })
})

describe('LiveEngine chains', () => {
  it('names where each channel’s effects are and what stays in front of them', async () => {
    const { live } = await build()
    expect(live.effectHost('instrument')).toEqual({ host: live.synth.strip, pinned: 0 })
    expect(live.effectHost('input')).toEqual({ host: live.input.strip, pinned: 0 })
    // The master's are the bus without the two stages the engine keeps on it: nothing stays in front, the plate is one of them.
    const master = live.effectHost('master')!
    expect(master.host).toBe(live.masterEffects)
    expect(master.pinned).toBe(0)
    expect(master.host.inserts).toEqual([plateOf(live), live.engine.master.inserts[3]])
    // A sound's channel needs the sound, and the sound a track.
    expect(live.effectHost('sound')).toBeNull()
    expect(live.effectHost('sound', 7)).toBeNull()
    const brush = await addSound(live, 7)
    expect(live.effectHost('sound', 7)).toEqual({
      host: brush.track.strip,
      pinned: BRUSH_PINNED_INSERTS,
    })
    expect(live.effectIds('sound', 7)).toEqual([])
    // The master's own start with the plate and the limiter.
    expect(live.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
    await live.close()
  })

  it('loads a chain onto a sound as one edit of the arrangement, behind the level trim', async () => {
    const { ctx, live } = await build()
    const halls = registerRecorded(live, ctx, 'hall', 'reverb')
    const echoes = registerRecorded(live, ctx, 'echo', 'delay')
    const wash = chain('wash', [{ deviceId: 'echo', preset: 'Dark' }, { deviceId: 'hall' }])
    const { track } = await addSound(live, 7)
    const [trim] = track.strip.inserts
    const insertsInDocument = () =>
      brushTracksOf(live.document.score)[0].track.strip.inserts.map((device) => device.id)

    expect(await live.loadChain('sound', wash, 7)).toBe(true)
    expect(track.strip.inserts).toEqual([trim, echoes[0].device, halls[0].device])
    expect(live.effectIds('sound', 7)).toEqual(['echo', 'hall'])
    expect(insertsInDocument()).toEqual(['brush-7-trim', 'echo-1', 'hall-1'])
    expect(brushTracksOf(live.document.score)[0].track.strip.inserts[1].preset).toBe('Dark')

    // A second chain takes the first one's place, not a place after it.
    expect(await live.loadChain('sound', chain('dry-hall', [{ deviceId: 'hall' }]), 7)).toBe(true)
    expect(live.effectIds('sound', 7)).toEqual(['hall'])
    expect(track.strip.inserts[0]).toBe(trim)

    // Each load is one undo step.
    live.document.undo()
    await live.whenRendered()
    expect(live.effectIds('sound', 7)).toEqual(['echo', 'hall'])
    live.document.undo()
    await live.whenRendered()
    expect(live.effectIds('sound', 7)).toEqual([])
    expect(track.strip.inserts).toEqual([trim])
    await live.close()
  })

  it('loads a chain onto the master after the plate and in front of the limiter, and saves it with the arrangement', async () => {
    const { ctx, live } = await build()
    registerRecorded(live, ctx, 'hall', 'reverb')
    registerRecorded(live, ctx, 'echo', 'delay')
    const wash = chain('wash', [{ deviceId: 'echo' }, { deviceId: 'hall', bypass: true }])
    const plate = plateOf(live)
    const limiter = live.masterEffects.inserts[1]

    expect(await live.loadChain('master', wash)).toBe(true)
    // The plate is the one that was there, still first, with the engine's stages right behind it.
    expect(live.engine.master.inserts.slice(0, 3)).toEqual([plate, live.vibeStage, live.toneStage])
    expect(live.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, 'echo', 'hall', MASTER_LIMITER])
    expect(live.masterEffects.inserts[2].bypass).toBe(true)
    // The limiter is the one that was there, still on: the chain went in front of it.
    expect(live.masterEffects.inserts[3]).toBe(limiter)
    expect(live.engine.master.inserts.at(-1)).toBe(limiter)
    expect(limiter.bypass).toBe(false)
    expect(live.document.score.master.inserts.map((device) => device.id)).toEqual([
      'reverb',
      'echo-1',
      'hall-1',
      'ambient-limiter-1',
    ])

    // A second chain takes the first one's place, and the plate and the limiter stay again.
    expect(await live.loadChain('master', chain('dry-hall', [{ deviceId: 'hall' }]))).toBe(true)
    expect(live.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, 'hall', MASTER_LIMITER])
    expect(live.masterEffects.inserts[0]).toBe(plate)
    expect(live.masterEffects.inserts[2]).toBe(limiter)
    // Each load is one undo step.
    live.document.undo()
    live.document.undo()
    await live.whenRendered()
    expect(live.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
    expect(live.engine.master.inserts).toEqual([plate, live.vibeStage, live.toneStage, limiter])

    // A chain that brings a limiter puts its own there, set as the chain says.
    const ceiling = chain('ceiling', [{ deviceId: 'echo' }, { deviceId: MASTER_LIMITER, params: { ceiling: -2 } }])
    expect(await live.loadChain('master', ceiling)).toBe(true)
    expect(live.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, 'echo', MASTER_LIMITER])
    expect(live.masterEffects.inserts[2]).not.toBe(limiter)
    expect(live.masterEffects.inserts[2].getParam('ceiling')).toBe(-2)
    await live.close()
  })

  it('takes the plate off with the effects a chain replaces once it is no longer first on the master', async () => {
    const { ctx, live } = await build()
    registerRecorded(live, ctx, 'hall', 'reverb')
    registerRecorded(live, ctx, 'echo', 'delay')
    const limiter = live.masterEffects.inserts[1]
    // An effect in front of the plate: the plate is one of the master's effects like the rest.
    await edit(live, {
      type: 'device.add',
      owner: 'master',
      device: { id: 'echo-1', deviceId: 'echo', params: {}, bypass: false },
      index: 0,
    })
    expect(live.effectIds('master')).toEqual(['echo', MASTER_REVERB_DEVICE, MASTER_LIMITER])

    expect(await live.loadChain('master', chain('dry-hall', [{ deviceId: 'hall' }]))).toBe(true)
    expect(live.effectIds('master')).toEqual(['hall', MASTER_LIMITER])
    expect(masterReverbOf(live.document.score)).toBeNull()
    expect(live.masterPlate()).toBeNull()
    // With no plate the engine's stages come first, and the limiter that was there is still last.
    expect(live.engine.master.inserts).toEqual([live.vibeStage, live.toneStage, live.masterEffects.inserts[0], limiter])
    // One undo step brings the plate back where it stood, with the stages behind it.
    live.document.undo()
    await live.whenRendered()
    expect(live.effectIds('master')).toEqual(['echo', MASTER_REVERB_DEVICE, MASTER_LIMITER])
    expect(live.engine.master.inserts.map((device) => device.id).slice(0, 4)).toEqual([
      'echo',
      MASTER_REVERB_DEVICE,
      live.vibeStage.id,
      live.toneStage.id,
    ])
    await live.close()
  })

  it('leaves the arrangement alone for a sound with no track or a chain it cannot make', async () => {
    const { ctx, live } = await build()
    registerRecorded(live, ctx, 'hall', 'reverb')
    const before = live.document.score

    expect(await live.loadChain('sound', chain('hall', [{ deviceId: 'hall' }]), 7)).toBe(false)
    expect(await live.loadChain('sound', chain('hall', [{ deviceId: 'hall' }]))).toBe(false)
    await expect(
      live.loadChain('master', chain('bad', [{ deviceId: 'hall' }, { deviceId: 'missing' }])),
    ).rejects.toThrow(/"bad" cannot be loaded/)
    expect(live.document.score).toBe(before)
    expect(live.document.canUndo).toBe(false)
    await live.close()
  })

  it('answers false, and fails nothing, for an effect undone while it was being made', async () => {
    const { ctx, live } = await build()
    registerRecorded(live, ctx, 'hall', 'reverb')
    const adding = live.addEffect('instrument', { deviceId: 'hall' })
    live.document.undo()
    await expect(adding).resolves.toBe(false)
    expect(live.effectIds('instrument')).toEqual([])
    expect(instrumentInserts(live)).toEqual([])
    // One that would not load stays written in the piece, and is still said.
    registerRecorded(live, ctx, 'echo', 'delay', true)
    await expect(live.addEffect('instrument', { deviceId: 'echo' })).rejects.toThrow(
      'echo could not be loaded here, so it makes no sound. Undo takes it out of the piece.',
    )
    expect(instrumentInserts(live).map((device) => device.id)).toEqual(['echo-1'])
    await live.close()
  })

  it('does not say an effect could not be loaded because another left the chain as it was added', async () => {
    const { ctx, live } = await build()
    registerRecorded(live, ctx, 'hall', 'reverb')
    const echoes = registerRecorded(live, ctx, 'echo', 'delay')
    expect(await live.addEffect('instrument', { deviceId: 'hall' })).toBe(true)
    // Taken off the chain, and the graph has not caught up when the next one is added (it is
    // still making a plug-in elsewhere): the chain is no longer after than before, and has the effect.
    live.document.apply({ type: 'device.remove', id: 'hall-1' })
    await expect(live.addEffect('instrument', { deviceId: 'echo' })).resolves.toBe(true)
    expect(live.synth.strip.inserts).toEqual([standing(echoes)[0].device])
    expect(instrumentInserts(live).map((device) => device.id)).toEqual(['echo-1'])

    // The same id again, for one taken off and added in the same breath.
    live.document.apply({ type: 'device.remove', id: 'echo-1' })
    await expect(live.addEffect('instrument', { deviceId: 'echo' })).resolves.toBe(true)
    expect(live.effectIds('instrument')).toEqual(['echo'])
    await live.close()
  })

  it('loads a chain onto the instrument as one edit of the arrangement, saved with it', async () => {
    const { ctx, live } = await build()
    const halls = registerRecorded(live, ctx, 'hall', 'reverb')
    const echoes = registerRecorded(live, ctx, 'echo', 'delay')
    const wash = chain('wash', [{ deviceId: 'echo', preset: 'Dark' }, { deviceId: 'hall' }])

    expect(await live.loadChain('instrument', wash)).toBe(true)
    expect(live.synth.strip.inserts).toEqual([echoes[0].device, halls[0].device])
    expect(live.effectIds('instrument')).toEqual(['echo', 'hall'])
    expect(instrumentInserts(live).map((device) => device.id)).toEqual(['echo-1', 'hall-1'])
    expect(instrumentInserts(live)[0].preset).toBe('Dark')
    // The instrument under the keys is not the chain's to change.
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)

    // A second chain takes the first one's place, and each load is one undo step.
    expect(await live.loadChain('instrument', chain('dry-hall', [{ deviceId: 'hall' }]))).toBe(true)
    expect(live.effectIds('instrument')).toEqual(['hall'])
    live.document.undo()
    await live.whenRendered()
    expect(live.effectIds('instrument')).toEqual(['echo', 'hall'])
    live.document.undo()
    await live.whenRendered()
    expect(live.effectIds('instrument')).toEqual([])
    expect(live.document.canUndo).toBe(false)
    await live.close()
  })

  it('tells one load of a chain from another of the same effects by the ids the piece gives the devices', async () => {
    const { ctx, live } = await build()
    registerRecorded(live, ctx, 'hall', 'reverb')
    registerRecorded(live, ctx, 'echo', 'delay')
    const wash = chain('wash', [{ deviceId: 'echo', preset: 'Dark' }, { deviceId: 'hall' }])
    const twin = chain('twin', [{ deviceId: 'echo' }, { deviceId: 'hall' }])
    expect(live.effectDeviceIds('instrument')).toEqual([])
    expect(live.effectDeviceIds('sound', 7)).toEqual([])

    expect(await live.loadChain('instrument', wash)).toBe(true)
    expect(live.effectDeviceIds('instrument')).toEqual(['echo-1', 'hall-1'])
    // The same effects in the same order, and none of the same devices.
    expect(await live.loadChain('instrument', twin)).toBe(true)
    expect(live.effectIds('instrument')).toEqual(['echo', 'hall'])
    expect(live.effectDeviceIds('instrument')).toEqual(['echo-2', 'hall-2'])
    // An undo brings back the ones that were there, and a redo the ones it took off.
    live.document.undo()
    await live.whenRendered()
    expect(live.effectIds('instrument')).toEqual(['echo', 'hall'])
    expect(live.effectDeviceIds('instrument')).toEqual(['echo-1', 'hall-1'])
    live.document.redo()
    await live.whenRendered()
    expect(live.effectDeviceIds('instrument')).toEqual(['echo-2', 'hall-2'])

    // On the master the plate is one of them, in front of the chain, and the limiter, after it.
    // An id no device of the piece has any more is given again: the first load's were taken off by the second.
    expect(await live.loadChain('master', twin)).toBe(true)
    expect(live.effectDeviceIds('master')).toEqual([
      'reverb',
      'echo-1',
      'hall-1',
      masterLimiterOf(live.document.score)!.id,
    ])
    await live.close()
  })

  it('tells two presets of one instrument and the same effects apart the same way, once each has landed', async () => {
    const { ctx, live } = await build()
    registerRecorded(live, ctx, 'pad', 'instrument')
    registerRecorded(live, ctx, 'hall', 'reverb')
    expect(await live.loadPreset(preset('one', { deviceId: 'pad', params: { tone: 0.9 } }, [{ deviceId: 'hall' }]))).toBe('swapped')
    const one = live.effectDeviceIds('instrument')
    expect(one).toEqual(instrumentInserts(live).map((device) => device.id))
    expect(await live.loadPreset(preset('two', { deviceId: 'pad', params: { tone: 0.2 } }, [{ deviceId: 'hall' }]))).toBe('updated')
    const two = live.effectDeviceIds('instrument')
    expect(live.effectIds('instrument')).toEqual(['hall'])
    expect(two).toEqual(instrumentInserts(live).map((device) => device.id))
    expect(two).not.toEqual(one)
    live.document.undo()
    await live.whenRendered()
    expect(live.effectDeviceIds('instrument')).toEqual(one)
    await live.close()
  })

  it('loads a chain onto the live input as one edit of the arrangement, saved with it', async () => {
    const { ctx, live } = await build()
    const halls = registerRecorded(live, ctx, 'hall', 'reverb')
    const echoes = registerRecorded(live, ctx, 'echo', 'delay')
    const wash = chain('wash', [{ deviceId: 'echo', preset: 'Dark' }, { deviceId: 'hall' }])
    const inputInserts = () => findTrack(live.document.score, INPUT_TRACK)!.strip.inserts

    expect(await live.loadChain('input', wash)).toBe(true)
    expect(live.input.strip.inserts).toEqual([echoes[0].device, halls[0].device])
    expect(live.effectIds('input')).toEqual(['echo', 'hall'])
    expect(inputInserts().map((device) => device.id)).toEqual(['echo-1', 'hall-1'])
    // Opened again, the piece has the chain on its live input.
    const reopened = parseScore(live.document.serialize())
    expect(findTrack(reopened, INPUT_TRACK)?.strip.inserts.map((device) => device.deviceId)).toEqual([
      'echo',
      'hall',
    ])

    // A second chain takes the first one's place, and each load is one undo step.
    expect(await live.loadChain('input', chain('dry-hall', [{ deviceId: 'hall' }]))).toBe(true)
    expect(live.effectIds('input')).toEqual(['hall'])
    live.document.undo()
    await live.whenRendered()
    expect(live.effectIds('input')).toEqual(['echo', 'hall'])
    live.document.undo()
    await live.whenRendered()
    expect(live.effectIds('input')).toEqual([])
    expect(live.document.canUndo).toBe(false)

    // A chain it cannot make leaves the input and the arrangement as they were.
    const before = live.document.score
    await expect(
      live.loadChain('input', chain('bad', [{ deviceId: 'hall' }, { deviceId: 'missing' }])),
    ).rejects.toThrow(/"bad" cannot be loaded/)
    expect(live.document.score).toBe(before)
    expect(live.effectIds('input')).toEqual([])
    await live.close()
  })
})

const SYNTH_ID = `native:${FAKE_SYNTH.id}`
const REVERB_ID = `native:${FAKE_REVERB.id}`
const GHOST = { ...FAKE_SYNTH, id: 'VST3-Ghost Synth-0a0b-0c0d', name: 'Ghost Synth' }

/** An engine in the desktop app: its registry holds what the plug-in host found. */
async function buildWithHost(document?: ScoreDocument, host = new FakePluginHost()) {
  const client = await NativeHostClient.connect(FAKE_HOST_ADDRESS, {
    createSocket: host.createSocket,
  })
  const built = await build(undefined, document, (registry) => {
    // The fake host knows the synth and the reverb; the ghost is one it found and can no longer load.
    registerNativeDevices(client, [FAKE_SYNTH, FAKE_REVERB, GHOST], {
      registry,
      defaults: {
        processorUrl: 'https://app.example/worklets/native-bridge.js',
        pumpUrl: 'https://app.example/worklets/native-pump.js',
        createNode: mockNodeFactory,
        createWorker: () => ({ onmessage: null, postMessage: () => {}, terminate: () => {} }),
      },
    })
  })
  const close = async () => {
    await built.live.close()
    client.close()
    for (const id of [SYNTH_ID, REVERB_ID, `native:${GHOST.id}`]) {
      if (built.live.engine.devices.has(id)) built.live.engine.devices.unregister(id)
    }
  }
  return { ...built, host, client, close }
}

/** The fake host's slot for the plug-in a device stands for. */
function slotOf(host: FakePluginHost, device: unknown) {
  const slot = host.slots.get((device as NativeDevice).slot.slot)
  if (!slot) throw new Error('the host has no such slot')
  return slot
}

describe('LiveEngine hosted plug-ins', () => {
  afterEach(() => {
    vi.useRealTimers()
  })

  it('keeps what a plug-in instrument holds besides its knobs in the arrangement, with no undo step', async () => {
    vi.useFakeTimers()
    const { live, host, close } = await buildWithHost()
    await expect(live.setInstrument(SYNTH_ID)).resolves.toBe(true)
    const synth = live.synth.device
    expect(synth).toBeInstanceOf(NativeDevice)
    // Read as soon as the plug-in is there: the state it starts on.
    await vi.advanceTimersByTimeAsync(0)
    expect(instrumentOf(live.document.score)).toMatchObject({ deviceId: SYNTH_ID, state: FAKE_STATE })

    // The person loads a sample in the plug-in's own window: no knob moves, the plug-in says its state changed.
    slotOf(host, synth).state = 'YSBzYW1wbGU='
    host.emit('stateChanged', { slot: (synth as NativeDevice).slot.slot })
    await vi.advanceTimersByTimeAsync(600)
    expect(instrumentOf(live.document.score)?.state).toBe('YSBzYW1wbGU=')
    // Undo takes the pick back, not the plug-in's own goings-on.
    live.document.undo()
    await live.whenRendered()
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.document.canUndo).toBe(false)
    await close()
  })

  it('opens a saved arrangement with each plug-in on the state it was saved with', async () => {
    const first = await buildWithHost()
    await first.live.setInstrument(SYNTH_ID)
    await edit(first.live, {
      type: 'device.add',
      owner: 'master',
      device: { id: 'verb-1', deviceId: REVERB_ID, params: {}, bypass: false },
    })
    slotOf(first.host, first.live.synth.device).state = 'YSBzYW1wbGU='
    slotOf(first.host, first.live.engine.master.inserts.at(-1)).state = 'YSBjdXJ2ZQ=='
    // The window is closing: nothing announced those changes, so they are read now.
    await expect(first.live.capturePluginState()).resolves.toBe(2)
    await expect(first.live.capturePluginState()).resolves.toBe(0)
    const saved = first.live.document.serialize()
    await first.close()

    const reopened = await buildWithHost(new ScoreDocument(parseScore(saved)))
    expect(reopened.live.unplayable).toBeNull()
    expect(reopened.live.instrumentId).toBe(SYNTH_ID)
    expect(slotOf(reopened.host, reopened.live.synth.device)).toMatchObject({
      plugin: FAKE_SYNTH.id,
      state: 'YSBzYW1wbGU=',
    })
    expect(slotOf(reopened.host, reopened.live.engine.master.inserts.at(-1))).toMatchObject({
      plugin: FAKE_REVERB.id,
      state: 'YSBjdXJ2ZQ==',
    })
    // Loaded with what was saved, so there was nothing to read back.
    expect(reopened.live.document.serialize()).toBe(saved)
    await reopened.close()
  })

  it('goes back to the instrument it had when a plug-in instrument does not load, and says why', async () => {
    const { live, close } = await buildWithHost()
    const before = live.document.serialize()
    await expect(live.setInstrument(`native:${GHOST.id}`)).rejects.toThrow(
      /Ghost Synth did not load: .*It plays nothing and its settings are kept\./,
    )
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.synth.device.id).toBe(BUILT_IN_INSTRUMENT)
    expect(live.document.serialize()).toBe(before)
    expect(live.document.canUndo).toBe(false)
    // A plug-in that is an effect is not something the keys can play.
    await expect(live.setInstrument(REVERB_ID)).rejects.toThrow(/not an instrument/)
    expect(live.document.serialize()).toBe(before)
    await close()
  })

  it('loads nothing of a preset whose plug-in instrument does not load, and says why', async () => {
    const { live, close } = await buildWithHost()
    await edit(live, {
      type: 'device.add',
      owner: SYNTH_TRACK,
      device: { id: 'verb-1', deviceId: REVERB_ID, params: {}, bypass: false },
    })
    const before = live.document.serialize()
    const preset: Patch = {
      id: 'ghost-pad',
      name: 'Ghost pad',
      instrument: { deviceId: `native:${GHOST.id}`, params: {} },
      effects: [],
    }
    await expect(live.loadPreset(preset)).rejects.toThrow(/Ghost Synth did not load/)
    // The sine and the effect after it are still what the keys play.
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.synth.device.id).toBe(BUILT_IN_INSTRUMENT)
    expect(live.effectIds('instrument')).toEqual([REVERB_ID])
    expect(live.document.serialize()).toBe(before)
    await close()
  })
})

describe('LiveEngine previews and rendered samples', () => {
  const rendered = (frames = 4, sampleRate = 48000): PlanarAudio => ({
    sampleRate,
    channels: [new Float32Array(frames).fill(0.25), new Float32Array(frames).fill(-0.25)],
  })

  it('plays rendered audio into the master and touches nothing else', async () => {
    const { ctx, live } = await build()
    const inserts = [...live.synth.strip.inserts]
    const ended = vi.fn()
    live.playPreview(rendered(), ended)

    const [source] = ctx.sources
    expect(source.buffer?.numberOfChannels).toBe(2)
    expect(source.buffer?.length).toBe(4)
    expect(Array.from(source.buffer!.getChannelData(1))).toEqual([-0.25, -0.25, -0.25, -0.25])
    expect(source.startCalls.count).toBe(1)
    expect(source.reaches(asNode(live.engine.master.input))).toBe(true)
    expect(live.previewing).toBe(true)
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(live.synth.strip.inserts).toEqual(inserts)
    expect(live.engine.tracks).toEqual([])

    source.finish()
    expect(ended).toHaveBeenCalledTimes(1)
    expect(live.previewing).toBe(false)
    expect(source.reaches(asNode(live.engine.master.input))).toBe(false)
    await live.close()
  })

  it('plays one preview at a time and fades the one it stops', async () => {
    const { ctx, live } = await build()
    const firstEnded = vi.fn()
    ctx.currentTime = 3
    live.playPreview(rendered(), firstEnded)
    live.playPreview(rendered(8))
    const [first, second] = ctx.sources
    expect(first.stopCalls.calls[0]).toEqual([3 + PREVIEW_STOP_FADE_SEC])
    expect(second.startCalls.count).toBe(1)
    // A stopped preview is not one that played out.
    first.finish()
    expect(firstEnded).not.toHaveBeenCalled()
    expect(live.previewing).toBe(true)

    live.stopPreview()
    expect(second.stopCalls.count).toBe(1)
    expect(live.previewing).toBe(false)
    live.stopPreview()
    expect(second.stopCalls.count).toBe(1)

    // Nothing to play is nothing played.
    live.playPreview({ sampleRate: 48000, channels: [] })
    expect(ctx.sources).toHaveLength(2)
    await live.close()
  })

  it('plays a preview at the preview level, has it follow the level, and fades it from where it is', async () => {
    const { ctx, live } = await build()
    live.setPreviewLevel(0.25)
    expect(live.previewLevel).toBe(0.25)
    live.playPreview(rendered(), undefined, { atPreviewVolume: true })
    // The gain is the preview's own, made at the level: nothing of it sounds at another.
    const gain = ctx.gains.at(-1)!
    expect(gain.gain.value).toBe(0.25)
    expect(ctx.sources[0].reaches(asNode(live.engine.master.input))).toBe(true)

    ctx.currentTime = 2
    live.setPreviewLevel(0.5)
    expect(gain.gain.lastEvent('setTargetAtTime')?.args).toEqual([0.5, 2, PREVIEW_LEVEL_GLIDE_SEC])

    // Stopped long after the level moved, it fades from the level it came to: the engine reckons where the
    // glide is and never reads it back from the node, whose `value` may still be the one it was made at.
    ctx.currentTime = 3
    live.stopPreview()
    expect(gain.gain.value).toBe(0.25)
    expect(gain.gain.lastEvent('setValueAtTime')?.args[0]).toBeCloseTo(0.5, 9)
    expect(gain.gain.lastEvent('setValueAtTime')?.args[1]).toBe(3)
    expect(gain.gain.lastEvent('linearRampToValueAtTime')?.args).toEqual([0, 3 + PREVIEW_STOP_FADE_SEC])
    // With nothing sounding the level is only kept, for the next preview.
    live.setPreviewLevel(2)
    expect(gain.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(0.5)
    live.playPreview(rendered(), undefined, { atPreviewVolume: true })
    expect(ctx.gains.at(-1)!.gain.value).toBe(2)

    // Stopped part way through a glide, and through a second one begun before the first was over, it fades
    // from where the glide had got to.
    const gliding = ctx.gains.at(-1)!
    ctx.currentTime = 5
    live.setPreviewLevel(1)
    ctx.currentTime = 5 + PREVIEW_LEVEL_GLIDE_SEC
    const partWay = 1 + (2 - 1) * Math.exp(-1)
    live.setPreviewLevel(0)
    ctx.currentTime = 5 + 2 * PREVIEW_LEVEL_GLIDE_SEC
    live.stopPreview()
    expect(gliding.gain.lastEvent('setValueAtTime')?.args[0]).toBeCloseTo(partWay * Math.exp(-1), 9)
    live.setPreviewLevel(2)

    // What a tool plays to be judged by its level is heard as it is, and stays so while the level moves.
    live.playPreview(rendered())
    const plain = ctx.gains.at(-1)!
    expect(plain.gain.value).toBe(1)
    live.setPreviewLevel(0.1)
    expect(plain.gain.lastEvent('setTargetAtTime')).toBeUndefined()
    ctx.currentTime = 6
    live.stopPreview()
    expect(plain.gain.lastEvent('setValueAtTime')?.args).toEqual([1, 6])

    // Under nothing is nothing, and what is no number is the preview as it was made.
    live.setPreviewLevel(-3)
    expect(live.previewLevel).toBe(0)
    live.setPreviewLevel(Number.NaN)
    expect(live.previewLevel).toBe(1)
    await live.close()
  })

  it('keeps rendered audio as a sample and hands it to a sample instrument waiting for it', async () => {
    const sampleInstrument = 'grains'
    const { ctx, live } = await build(new Set([sampleInstrument]))
    const grains = registerInstrument(live, ctx, sampleInstrument, [])
    await live.setInstrument(sampleInstrument)
    live.setInstrumentSample(1_000_000_101)

    const loaded = await live.adoptSample(1_000_000_101, rendered(48000))
    expect(loaded.durationSec).toBe(1)
    expect(loaded.peaks?.min).toHaveLength(512)
    expect(live.sample(1_000_000_101)).toBe(loaded)
    expect(grains.at(-1)!.device.loadSample).toHaveBeenCalledTimes(1)
    // It gets a track like any decoded sample.
    await addSound(live, 1_000_000_101)
    expect(live.brushTracks().map((channel) => channel.sampleId)).toEqual([1_000_000_101])
    await live.close()
  })

  it('takes rendered audio in with the look that came with it, and works one out for audio that has none', async () => {
    const { live } = await build()
    const audio = rendered(48000)
    const look = describeAudio(audio)
    const known = await live.adoptSample(1_000_000_102, withLook(audio, look))
    // The very arrays the worker made: the sound was not read again on this thread.
    expect(known.peaks).toBe(look.peaks)
    expect(known.analysis).toBe(look.analysis)

    const worked = await live.adoptSample(1_000_000_103, rendered(48000))
    expect(worked.peaks).not.toBe(look.peaks)
    expect(worked.peaks).toEqual(look.peaks)
    expect(worked.analysis).toEqual(look.analysis)
    await live.close()
  })

  it('has audio that comes without its look read wherever its reader reads it, and reads it here when that gives nothing', async () => {
    const { live } = await build()
    const take = rendered(48000)
    const look = describeAudio(rendered(48000))
    const read = vi.fn(async (_audio: PlanarAudio): Promise<SoundLook | undefined> => look)
    const elsewhere = await live.adoptSample(3_000_000_001, take, read)
    expect(read).toHaveBeenCalledWith(take)
    expect(elsewhere.peaks).toBe(look.peaks)
    expect(elsewhere.analysis).toBe(look.analysis)

    // Audio with its look is not read at all.
    await live.adoptSample(3_000_000_002, withLook(rendered(48000), look), read)
    expect(read).toHaveBeenCalledTimes(1)

    // A reader with nothing to say, or one that failed: the store reads the sound itself.
    read.mockResolvedValueOnce(undefined)
    const here = await live.adoptSample(3_000_000_003, rendered(48000), read)
    expect(here.peaks === look.peaks).toBe(false)
    expect(here.peaks).toEqual(look.peaks)
    read.mockRejectedValueOnce(new Error('The worker that was to read this sound was lost.'))
    const afterAll = await live.adoptSample(3_000_000_004, rendered(48000), read)
    expect(afterAll.peaks).toEqual(look.peaks)
    await live.close()
  })

  it('decodes a file first when it has a reader, and hands the reader every channel of it', async () => {
    const { live } = await build()
    const look: SoundLook = { ...describeAudio(rendered(48000)), durationSec: 2 }
    const read = vi.fn(async (_audio: PlanarAudio): Promise<SoundLook | undefined> => look)
    const loaded = await live.loadSample(7, new ArrayBuffer(2), read)
    expect(loaded.durationSec).toBe(2)
    // What was decoded is what was read, not copied: both of its channels, at the context's rate.
    const heard = read.mock.calls[0][0]
    expect(heard.sampleRate).toBe(loaded.buffer.sampleRate)
    expect(heard.channels).toHaveLength(loaded.buffer.numberOfChannels)
    expect(heard.channels[0] === loaded.buffer.getChannelData(0)).toBe(true)
    expect(loaded.peaks).toBe(look.peaks)
    expect(loaded.analysis).toBe(look.analysis)
    expect(live.sample(7)).toBe(loaded)

    // With nothing said of it, it is loaded as a file always was.
    read.mockResolvedValueOnce(undefined)
    const plain = await live.loadSample(8, new ArrayBuffer(2), read)
    expect(plain.peaks?.min).toHaveLength(512)
    await live.close()
  })
})

describe('LiveEngine merged channels', () => {
  /** Two sounds with a track each, and an echo on the second one's. */
  async function twoSounds() {
    const built = await build()
    const { ctx, live } = built
    registerRecorded(live, ctx, 'echo', 'delay')
    await addSound(live, 7, 'Rain')
    await addSound(live, 9, 'Choir')
    await live.addEffect('sound', { deviceId: 'echo', params: { tone: 0.2 } }, 9)
    return built
  }
  const merge = (live: LiveEngine, from: number, into: number, keep: 'into' | 'from' = 'into') =>
    edit(live, { type: 'batch', ops: mergeOps(live.document.score, from, into, keep), label: 'Merge' })
  const ids = (strip: { inserts: readonly Device[] }) => strip.inserts.map((device) => device.id)

  it('gives the sounds of a merged channel one strip, the bus their tracks feed, and the effects that were kept', async () => {
    const { live } = await twoSounds()
    expect(live.channelBuses()).toEqual([])
    expect(live.channelStrip(9)).toMatchObject({ channel: 9, owner: 'brush-9', pinned: 1, shared: false })
    expect(live.effectIds('sound', 9)).toEqual(['echo'])

    // The rain goes into the choir: the choir's echo is the one chain there is, and it is kept.
    await merge(live, 7, 9)
    const bus = live.channelBus(9)!
    expect(live.channelBuses()).toEqual([{ sampleId: 9, bus }])
    expect(live.channelBus(7)).toBeNull()
    for (const sampleId of [7, 9]) {
      expect(live.channelStrip(sampleId)).toEqual({ channel: 9, owner: 'channel-9', strip: bus.strip, pinned: 0, shared: true })
      expect(live.effectHost('sound', sampleId)).toEqual({ host: bus.strip, pinned: 0 })
      expect(live.effectIds('sound', sampleId)).toEqual(['echo'])
    }
    // The bus is named as the document names it, which is how an edit on the strip finds its owner.
    expect(bus.strip.name).toBe('channel-9')
    expect(ids(bus.strip)).toEqual(['echo'])
    // Each sound still has its own track, with its trim and nothing else, feeding the bus.
    expect(ids(live.brushTrack(7)!.track.strip)).toEqual(['utility'])
    expect(ids(live.brushTrack(9)!.track.strip)).toEqual(['utility'])
    expect(bus.members).toEqual([live.brushTrack(7)!.track.strip, live.brushTrack(9)!.track.strip])
    expect(live.clips.members).toContain(bus.strip)
  })

  it('puts an effect or a chain given to either sound on the bus', async () => {
    const { ctx, live } = await twoSounds()
    registerRecorded(live, ctx, 'hall', 'reverb')
    await merge(live, 7, 9)
    expect(await live.addEffect('sound', { deviceId: 'hall', params: {} }, 7)).toBe(true)
    const group = () => live.document.score.groups.find((each) => each.id === 'channel-9')!
    expect(group().strip.inserts.map((device) => device.deviceId)).toEqual(['echo', 'hall'])
    expect(ids(live.channelBus(9)!.strip)).toEqual(['echo', 'hall'])

    expect(await live.loadChain('sound', chain('only-hall', [{ deviceId: 'hall' }]), 7)).toBe(true)
    expect(group().strip.inserts.map((device) => device.deviceId)).toEqual(['hall'])
    expect(ids(live.channelBus(9)!.strip)).toEqual(['hall'])
    expect(ids(live.brushTrack(7)!.track.strip)).toEqual(['utility'])
  })

  it('follows a merge taken back, done again and split in the graph: the chain is on one strip at a time', async () => {
    const { live } = await twoSounds()
    await merge(live, 7, 9)
    live.document.undo()
    await live.whenRendered()
    expect(live.channelBuses()).toEqual([])
    expect(ids(live.brushTrack(9)!.track.strip)).toEqual(['utility', 'echo'])
    expect(live.clips.members).toEqual(
      expect.arrayContaining([live.brushTrack(7)!.track.strip, live.brushTrack(9)!.track.strip]),
    )

    live.document.redo()
    await live.whenRendered()
    expect(ids(live.channelBus(9)!.strip)).toEqual(['echo'])
    expect(ids(live.brushTrack(9)!.track.strip)).toEqual(['utility'])

    // Split: the bus goes, the choir has its echo on its own track again, with its settings.
    const split = splitOps(live.document.score, 7)!
    await edit(live, { type: 'batch', ops: split.ops, label: 'Split' })
    expect(live.channelBuses()).toEqual([])
    expect(ids(live.brushTrack(9)!.track.strip)).toEqual(['utility', 'echo'])
    expect(ids(live.brushTrack(7)!.track.strip)).toEqual(['utility'])
    const echo = findTrack(live.document.score, 'brush-9')!.strip.inserts[1]
    expect(echo).toMatchObject({ deviceId: 'echo', params: { tone: 0.2 } })
    expect(live.channelStrip(7)).toMatchObject({ owner: 'brush-7', pinned: 1, shared: false })
  })

  it('moves the chain of the channel that goes onto the bus when that is the one kept', async () => {
    const { live } = await twoSounds()
    // The choir, with the echo, goes into the rain, which has none.
    await merge(live, 9, 7, 'from')
    expect(ids(live.channelBus(7)!.strip)).toEqual(['echo'])
    expect(ids(live.brushTrack(9)!.track.strip)).toEqual(['utility'])
    expect(live.effectIds('sound', 9)).toEqual(['echo'])
  })

  it('turns a control mapped to a sound’s strip into the strip of the channel it plays through', async () => {
    const { live } = await twoSounds()
    const surface = createLiveControlSurface(() => live, { storage: null })
    surface.map({
      source: { kind: 'cc', channel: 1, controller: 30 },
      target: { kind: 'strip', track: 'brush-7', control: 'level' },
    })
    const own = live.brushTrack(7)!.track.strip
    surface.handle(cc(30, 64))
    await live.whenRendered()
    const half = own.level
    expect(half).toBeGreaterThan(0)
    expect(half).toBeLessThan(1)

    // Merged into the choir, the same knob is the channel's fader: the rain's own track is left alone.
    await merge(live, 7, 9)
    const bus = live.channelBus(9)!.strip
    expect([own.level, bus.level]).toEqual([1, 1])
    surface.handle(cc(30, 64))
    await live.whenRendered()
    expect(bus.level).toBe(half)
    expect(own.level).toBe(1)
    expect(live.document.score.groups.find((each) => each.id === 'channel-9')?.strip.level).toBe(half)

    // Split off again it is the rain's own once more, which starts where the channel stood.
    await edit(live, { type: 'batch', ops: splitOps(live.document.score, 7)!.ops, label: 'Split' })
    expect(own.level).toBe(half)
    surface.handle(cc(30, 0))
    await live.whenRendered()
    expect(own.level).toBe(0)
    expect(live.brushTrack(9)!.track.strip.level).toBe(half)
  })
})

describe('ControlSurface over the LiveEngine', () => {
  it('loads a stored U27 table (format 1) and drives the same targets with the same values', async () => {
    const { ctx, live, surface, data } = await buildWithSurface()
    const plate = plateOf(live)
    const plateNode = plateNodeOf(live)
    expect(surface.table).toHaveLength(5)

    // CC 74 sets mix to 1 and decay to the knob's 0.99, as U27's ranges did. The plate is an
    // effect of the arrangement: the turn is an edit of it, on the graph once that is rendered.
    expect(surface.handle(cc(74, 127))).toMatchObject({ consumed: true })
    expect(reverbOf(live.document.score)).toMatchObject({ mix: 1, decay: 0.99 })
    await live.whenRendered()
    expect(setParams(plateNode)).toEqual([
      { paramId: PLATE_REVERB_PARAMS.mix.id, value: 1 },
      { paramId: PLATE_REVERB_PARAMS.decay.id, value: 0.99 },
    ])
    expect(plate.getParam('decay')).toBe(0.99)
    surface.handle(cc(74, 64))
    await live.whenRendered()
    expect(plate.getParam('mix')).toBeCloseTo(64 / 127)
    expect(plate.getParam('decay')).toBeCloseTo(0.99 * (64 / 127))

    // A MIDI switch on the monitor: ≥ 64 is on (mute off), below is off. It
    // is an edit of the arrangement, on the graph once that is rendered.
    surface.handle(cc(20, 63))
    await live.whenRendered()
    expect(live.liveInputMonitor).toBe(false)
    surface.handle(cc(20, 64))
    await live.whenRendered()
    expect(live.liveInputMonitor).toBe(true)

    // A pad on a continuous target sets from velocity; the release does nothing.
    surface.handle(noteOn(37, 127))
    await live.whenRendered()
    expect(live.synth.strip.level).toBe(1.5)
    surface.handle(noteOn(37, 64))
    await live.whenRendered()
    expect(live.synth.strip.level).toBeCloseTo((64 / 127) * 1.5)
    expect(surface.handle(noteOff(37))).toMatchObject({ consumed: true, applied: [] })
    await live.whenRendered()
    expect(live.synth.strip.level).toBeCloseTo((64 / 127) * 1.5)

    // Channels match: CC 7 on channel 2 is the master, on channel 1 nothing.
    ctx.currentTime = 2
    surface.handle(cc(7, 127, 2))
    await live.whenRendered()
    expect(ctx.gains[0].gain.lastEvent('setTargetAtTime')?.args).toEqual([1.5, 2, 0.005])
    expect(surface.handle(cc(7, 0, 1))).toMatchObject({ consumed: false, applied: [] })

    // Nothing was edited, so the stored key is still U27's format 1.
    expect(JSON.parse(data.get(MIDI_MAP_STORAGE_KEY)!).format).toBe(AMBIENT_LIVE_MIDI_MAP_FORMAT)
  })

  it('rewrites the stored table as format 2 with the knobs\u2019 spans on the first edit', async () => {
    const { surface, data } = await buildWithSurface()
    surface.unmap(liveControl('master.gain').target)
    const saved = JSON.parse(data.get(MIDI_MAP_STORAGE_KEY)!)
    expect(saved.format).toBe(MAPPING_TABLE_FORMAT)
    expect(saved.mappings).toHaveLength(4)
    const byId = (id: LiveControlId) =>
      saved.mappings.find(
        (mapping: { target: ControlTarget }) =>
          controlTargetKey(mapping.target) === controlTargetKey(liveControl(id).target),
      )
    expect(byId('reverb.decay')).toMatchObject({
      source: { kind: 'cc', channel: 1, controller: 74 },
      mode: 'set',
      output: { min: 0, max: 0.99 },
    })
    expect(byId('input.monitor')).toMatchObject({ mode: 'set', output: { min: 1, max: 0 } })
    expect(byId('reverb.mix')).toMatchObject({ output: { min: 0, max: 1 } })
    // Reloading the saved table needs no migration and drives the same targets.
    expect(parseMappingTable(data.get(MIDI_MAP_STORAGE_KEY))).toEqual(surface.table)
    surface.clear()
    expect(data.has(MIDI_MAP_STORAGE_KEY)).toBe(false)
  })

  it('learns with U27 semantics: a pad on the monitor toggles it, a knob covers the knob range', async () => {
    const { live, surface, data } = await buildWithSurface('')
    expect(surface.table).toEqual([])
    expect(data.has(MIDI_MAP_STORAGE_KEY)).toBe(false)
    const monitor = liveControl('input.monitor').target
    const decay = liveControl('reverb.decay').target

    surface.beginLearn(monitor)
    expect(surface.handle(noteOff(36))).toMatchObject({ consumed: false })
    expect(surface.handle(noteOn(36))).toMatchObject({ consumed: true })
    expect(surface.mappingFor(monitor)).toMatchObject({
      source: { kind: 'note', channel: 1, note: 36 },
      mode: 'toggle',
      output: { min: 1, max: 0 },
    })
    expect(live.liveInputMonitor).toBe(true)
    surface.handle(noteOn(36))
    await live.whenRendered()
    expect(live.liveInputMonitor).toBe(false)
    expect(surface.handle(noteOff(36))).toMatchObject({ consumed: true, applied: [] })
    surface.handle(noteOn(36))
    await live.whenRendered()
    expect(live.liveInputMonitor).toBe(true)

    surface.beginLearn(decay)
    surface.handle(cc(71, 5))
    expect(surface.mappingFor(decay)).toMatchObject({
      source: { kind: 'cc', channel: 1, controller: 71 },
      mode: 'set',
      output: { min: 0, max: 0.99 },
    })
    surface.handle(cc(71, 127))
    await live.whenRendered()
    expect(plateOf(live).getParam('decay')).toBe(0.99)

    // Learn replaces the binding and keeps the span.
    surface.beginLearn(decay)
    surface.handle(cc(72, 0))
    expect(surface.table).toHaveLength(2)
    expect(surface.mappingFor(decay)).toMatchObject({
      source: { kind: 'cc', channel: 1, controller: 72 },
      output: { min: 0, max: 0.99 },
    })

    // Re-learning the monitor's pad onto a CC switch sets again (U27), not toggles.
    surface.beginLearn(monitor)
    surface.handle(cc(20, 127))
    expect(surface.mappingFor(monitor)).toMatchObject({
      source: { kind: 'cc', channel: 1, controller: 20 },
      mode: 'set',
      output: { min: 1, max: 0 },
    })
    surface.handle(cc(20, 63))
    await live.whenRendered()
    expect(live.liveInputMonitor).toBe(false)
    surface.handle(cc(20, 64))
    await live.whenRendered()
    expect(live.liveInputMonitor).toBe(true)
    surface.handle(cc(20, 127))
    await live.whenRendered()
    expect(live.liveInputMonitor).toBe(true)

    // What was saved is the normalised table, not the one learn produced.
    expect(parseMappingTable(data.get(MIDI_MAP_STORAGE_KEY))).toEqual(surface.table)
    expect(JSON.parse(data.get(MIDI_MAP_STORAGE_KEY)!).mappings).toContainEqual(
      expect.objectContaining({
        source: { kind: 'cc', channel: 1, controller: 20 },
        mode: 'set',
        output: { min: 1, max: 0 },
      }),
    )

    // `Clear all` empties the table and removes the key.
    surface.clear()
    expect(surface.table).toEqual([])
    expect(data.has(MIDI_MAP_STORAGE_KEY)).toBe(false)
  })

  it('takes the on-screen controls to the same ramped setters, by way of the arrangement', async () => {
    const { ctx, live, surface } = await buildWithSurface('')
    const plateNode = plateNodeOf(live)
    const set = (id: LiveControlId, value: number) => {
      const spec = liveControl(id)
      return surface.set(spec.target, unitFromLiveControl(spec, value))
    }
    expect(set('reverb.mix', 0.5)).toBe(true)
    set('reverb.decay', 0.8)
    set('reverb.damping', 0.2)
    set('reverb.predelayMs', 10)
    // The document has them as they are set; the plate, like the strips, takes its own when it is rendered.
    expect(reverbOf(live.document.score)).toEqual({ mix: 0.5, decay: 0.8, damping: 0.2, predelayMs: 10 })
    expect(masterReverbOf(live.document.score)?.params).toEqual({ mix: 0.5, decay: 0.8, damping: 0.2, predelayMs: 10 })
    expect(setParams(plateNode)).toEqual([])
    await live.whenRendered()
    expect(setParams(plateNode)).toEqual([
      { paramId: PLATE_REVERB_PARAMS.mix.id, value: 0.5 },
      { paramId: PLATE_REVERB_PARAMS.decay.id, value: 0.8 },
      { paramId: PLATE_REVERB_PARAMS.damping.id, value: 0.2 },
      { paramId: PLATE_REVERB_PARAMS.predelayMs.id, value: 10 },
    ])
    ctx.currentTime = 1
    set('master.gain', 0.6)
    await live.whenRendered()
    expect(live.document.score.master.level).toBe(0.6)
    expect(ctx.gains[0].gain.lastEvent('setTargetAtTime')?.args).toEqual([0.6, 1, 0.005])

    ctx.currentTime = 4
    set('synth.level', 0.7)
    set('synth.pan', -0.5)
    await live.whenRendered()
    expect(live.synth.strip.level).toBe(0.7)
    expect(live.synth.strip.fader.gain.lastEvent('setTargetAtTime')?.args).toEqual([0.7, 4, 0.005])
    expect(live.synth.strip.pan).toBe(-0.5)
    expect(live.synth.strip.panner.pan.lastEvent('setTargetAtTime')?.args).toEqual([-0.5, 4, 0.005])
    set('clips.level', 1.2)
    set('clips.pan', 0.25)
    await live.whenRendered()
    expect(live.clips.strip.level).toBe(1.2)
    expect(live.clips.strip.pan).toBe(0.25)
    set('input.level', 0.3)
    set('input.pan', 1)
    await live.whenRendered()
    expect(live.input.strip.level).toBe(0.3)
    expect(live.input.strip.pan).toBe(1)
    set('input.monitor', 0)
    await live.whenRendered()
    expect(live.liveInputMonitor).toBe(false)
    expect(live.input.strip.gate.gain.lastEvent('setTargetAtTime')?.args).toEqual([0, 4, 0.005])
    set('input.monitor', 1)
    await live.whenRendered()
    expect(live.liveInputMonitor).toBe(true)
    // Every one of them is in the document, where the page reads its knobs.
    expect(liveControlsOf(live.document.score)).toEqual({
      'reverb.mix': 0.5,
      'reverb.decay': 0.8,
      'reverb.damping': 0.2,
      'reverb.predelayMs': 10,
      'master.gain': 0.6,
      'synth.level': 0.7,
      'synth.pan': -0.5,
      'clips.level': 1.2,
      'clips.pan': 0.25,
      'input.level': 0.3,
      'input.pan': 1,
      'input.monitor': 1,
    })
    // The synth still reaches the output through its materialised strip.
    expect(ctx.workletNodes[0].reaches(ctx.destination)).toBe(true)
  })

  it('makes a turn of a workstation control one undo step, on the plate and on a strip alike', async () => {
    const { ctx, live, surface } = await buildWithSurface('')
    const set = (id: LiveControlId, value: number) => {
      const spec = liveControl(id)
      return surface.set(spec.target, unitFromLiveControl(spec, value))
    }
    // A turn is many writes of one control.
    set('reverb.decay', 0.8)
    set('reverb.decay', 0.9)
    set('master.gain', 0.7)
    set('master.gain', 0.6)
    await live.whenRendered()
    const plate = plateOf(live)
    expect(plate.getParam('decay')).toBe(0.9)
    expect(ctx.gains[0].gain.lastEvent('setTargetAtTime')?.args[0]).toBe(0.6)

    live.document.undo()
    await live.whenRendered()
    expect(live.document.score.master.level).toBe(DEFAULT_MASTER_GAIN)
    expect(ctx.gains[0].gain.lastEvent('setTargetAtTime')?.args[0]).toBe(DEFAULT_MASTER_GAIN)
    expect(plate.getParam('decay')).toBe(0.9)
    live.document.undo()
    await live.whenRendered()
    expect(plate.getParam('decay')).toBe(PLATE_REVERB_PARAMS.decay.default)
    expect(reverbOf(live.document.score).decay).toBe(PLATE_REVERB_PARAMS.decay.default)
    expect(live.document.canUndo).toBe(false)

    live.document.redo()
    await live.whenRendered()
    expect(plate.getParam('decay')).toBe(0.9)
    live.document.redo()
    await live.whenRendered()
    expect(ctx.gains[0].gain.lastEvent('setTargetAtTime')?.args[0]).toBe(0.6)
    await live.close()
  })

  it('opens a piece with the reverb, the Master fader and the live input as it was saved with them', async () => {
    const written = new ScoreDocument(createArrangementScore())
    for (const op of [...reverbOps(written.score, 'mix', 0.6), ...reverbOps(written.score, 'decay', 0.9)]) written.apply(op)
    written.apply({ type: 'strip.set', owner: 'master', param: 'level', value: 0.5 })
    written.apply({ type: 'strip.mute', owner: INPUT_TRACK, mute: true })
    written.apply({ type: 'strip.set', owner: INPUT_TRACK, param: 'level', value: 0.4 })
    const { ctx, live } = await build(undefined, new ScoreDocument(parseScore(written.serialize())))
    const plateNode = plateNodeOf(live)

    // The plate is made on its knobs, not turned to them: nothing is posted, and the two that were not turned are at their defaults.
    const made = plateNode.options?.processorOptions as { params: [number, number][] }
    expect(made.params).toEqual(
      expect.arrayContaining([
        [PLATE_REVERB_PARAMS.mix.id, 0.6],
        [PLATE_REVERB_PARAMS.decay.id, 0.9],
        [PLATE_REVERB_PARAMS.damping.id, PLATE_REVERB_PARAMS.damping.default],
        [PLATE_REVERB_PARAMS.predelayMs.id, PLATE_REVERB_PARAMS.predelayMs.default],
      ]),
    )
    expect(setParams(plateNode)).toEqual([])
    expect(plateOf(live).getParam('mix')).toBe(0.6)
    // One plate, the piece's own: nothing was carried over beside it.
    expect(live.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
    expect(ctx.gains[0].gain.lastEvent('setTargetAtTime')?.args[0]).toBe(0.5)
    expect(live.liveInputMonitor).toBe(false)
    expect(live.input.strip.level).toBe(0.4)
    // Opening is nothing to undo.
    expect(live.document.canUndo).toBe(false)
    await live.close()
  })

  it('reports what a controller wrote so the knobs can follow', async () => {
    const { live, surface } = await buildWithSurface()
    const applied: [LiveControlId, number][] = []
    surface.onChange((change) => {
      if (change.type !== 'applied' || change.unit === null) return
      const spec = liveControlFor(change.change.target)!
      applied.push([spec.id, liveControlFromUnit(spec, change.unit)])
    })
    surface.handle(cc(74, 127))
    surface.handle(cc(20, 0))
    surface.handle(noteOn(37, 127))
    expect(applied).toEqual([
      ['reverb.mix', 1],
      ['reverb.decay', 0.99],
      ['input.monitor', 0],
      ['synth.level', 1.5],
    ])
    await live.whenRendered()
    expect(live.liveInputMonitor).toBe(false)
  })

  it('answers for a plate that was taken off, so that Mix turned up by a controller puts it back: first on the master, in one step', async () => {
    const { live, surface } = await buildWithSurface('')
    const mix = liveControl('reverb.mix').target
    const decay = liveControl('reverb.decay').target
    const masterIds = () => live.document.score.master.inserts.map((device) => device.id)
    await edit(live, { type: 'device.remove', id: MASTER_REVERB })
    live.document.endGesture()
    const [limiter] = live.masterEffects.inserts
    const bare = live.document.score
    const steps = live.document.history.undoStack.length
    expect(live.masterPlate()).toBeNull()

    // Its controls read as the Reverb controls show a piece with no plate: Mix all the way down, and
    // the others where the plate comes in.
    expect(surface.read(mix)).toBe(0)
    expect(surface.read(decay)).toBe(PLATE_REVERB_PARAMS.decay.default)
    expect(surface.read(liveControl('reverb.damping').target)).toBe(PLATE_REVERB_PARAMS.damping.default)
    expect(surface.read(liveControl('reverb.predelayMs').target)).toBeCloseTo(20 / 250)

    // Decay has nothing to turn there. The move is the controller's all the same: it is taken, and nothing changes.
    surface.beginLearn(decay)
    surface.handle(cc(71, 5))
    expect(surface.handle(cc(71, 127))).toMatchObject({ consumed: true, applied: [{ kind: 'set', target: decay }] })
    expect(surface.set(decay, 0.5)).toBe(true)
    // Nor is Mix put all the way down, where it reads, a plate.
    expect(surface.set(mix, 0)).toBe(true)
    expect(live.document.score).toBe(bare)
    expect(live.document.history.undoStack).toHaveLength(steps)
    expect(surface.read(decay)).toBe(PLATE_REVERB_PARAMS.decay.default)
    await live.whenRendered()
    expect(live.masterPlate()).toBeNull()

    // Mix turned up: the plate is in the piece at once, first on the master, on that mix and otherwise
    // as a plain piece has it. It is one step to undo.
    surface.beginLearn(mix)
    surface.handle(cc(74, 0))
    expect(live.document.score).toBe(bare)
    expect(surface.handle(cc(74, 64))).toMatchObject({ consumed: true, applied: [{ kind: 'set', target: mix }] })
    expect(masterIds()).toEqual(['reverb', 'ambient-limiter-1'])
    expect(masterReverbOf(live.document.score)).toEqual({
      id: MASTER_REVERB,
      deviceId: MASTER_REVERB_DEVICE,
      params: { mix: expect.closeTo(64 / 127), decay: 0.7, damping: 0.3, predelayMs: 20 },
      bypass: false,
    })
    expect(live.document.history.undoStack).toHaveLength(steps + 1)
    // On the graph once that is rendered, with the engine's stages right behind it.
    await live.whenRendered()
    const plate = plateOf(live)
    expect(plate.getParam('mix')).toBeCloseTo(64 / 127)
    expect(masterOrder(live, { plate, vibe: live.vibeStage, tone: live.toneStage, limiter })).toEqual([
      'plate',
      'vibe',
      'tone',
      'limiter',
    ])
    // From here on the controls are the plate's own again.
    expect(surface.read(mix)).toBeCloseTo(64 / 127)
    surface.handle(cc(71, 127))
    await live.whenRendered()
    expect(plate.getParam('decay')).toBe(0.99)
    expect(live.document.history.undoStack).toHaveLength(steps + 2)

    // Undone, the turn of Decay first and then the plate: the piece has none again, and Mix reads all the way down.
    live.document.undo()
    live.document.undo()
    await live.whenRendered()
    expect(masterIds()).toEqual(['ambient-limiter-1'])
    expect(live.masterPlate()).toBeNull()
    expect(masterOrder(live, { vibe: live.vibeStage, tone: live.toneStage, limiter })).toEqual(['vibe', 'tone', 'limiter'])
    expect(surface.read(mix)).toBe(0)

    // The control on screen brings it back the same way.
    expect(surface.set(mix, 0.25)).toBe(true)
    expect(masterIds()).toEqual(['reverb', 'ambient-limiter-1'])
    expect(reverbOf(live.document.score)).toEqual({ mix: 0.25, decay: 0.7, damping: 0.3, predelayMs: 20 })
    await live.whenRendered()
    expect(plateOf(live).getParam('mix')).toBe(0.25)
    expect(live.engine.master.inserts[0]).toBe(plateOf(live))
    await live.close()
  })

  it('has no plate to bring back where another effect goes by its id: a control that effect has no knob for answers nothing', async () => {
    const { ctx, live, surface } = await buildWithSurface('')
    registerRecorded(live, ctx, 'echo', 'delay')
    const mix = liveControl('reverb.mix').target
    const decay = liveControl('reverb.decay').target
    surface.beginLearn(mix)
    surface.handle(cc(74, 0))
    // An effect with knobs of its own, and none of the plate's, under the id the plate goes by.
    const named = (owner: string): Operation => ({
      type: 'device.add',
      owner,
      device: { id: MASTER_REVERB, deviceId: 'echo', params: {}, bypass: false },
      index: 0,
    })
    await edit(live, { type: 'device.remove', id: MASTER_REVERB }, named('master'))
    expect(live.unplayable).toBeNull()
    expect(live.effectIds('master')).toEqual(['echo', MASTER_LIMITER])
    expect(masterReverbOf(live.document.score)).toBeNull()

    const nothingAnswers = () => {
      const { score } = live.document
      expect(surface.read(mix)).toBeNull()
      expect(surface.read(decay)).toBeNull()
      expect(surface.set(mix, 0.5)).toBe(false)
      expect(surface.set(decay, 0.5)).toBe(false)
      // A mapped controller is taken, and moves nothing.
      expect(surface.handle(cc(74, 64))).toMatchObject({ consumed: true, applied: [] })
      expect(live.document.score).toBe(score)
    }
    nothingAnswers()

    // On another channel's chain it holds the id just the same.
    await edit(live, { type: 'device.remove', id: MASTER_REVERB }, named(SYNTH_TRACK))
    expect(live.effectIds('master')).toEqual([MASTER_LIMITER])
    expect(live.effectIds('instrument')).toEqual(['echo'])
    nothingAnswers()
    await live.whenRendered()
    expect(live.masterPlate()).toBeNull()

    // Once nothing goes by the id, the plate can come back to it.
    await edit(live, { type: 'device.remove', id: MASTER_REVERB })
    expect(surface.read(mix)).toBe(0)
    expect(surface.set(mix, 0.5)).toBe(true)
    await live.whenRendered()
    expect(live.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
    expect(plateOf(live).getParam('mix')).toBe(0.5)
    await live.close()
  })

  it('takes the whole of a sweep that brings the plate back: the turns made while the plate is being made are not lost', async () => {
    const { live, surface } = await buildWithSurface('')
    const mix = liveControl('reverb.mix').target
    const decay = liveControl('reverb.decay').target
    await edit(live, { type: 'device.remove', id: MASTER_REVERB })
    live.document.endGesture()
    surface.beginLearn(mix)
    surface.handle(cc(74, 0))
    surface.beginLearn(decay)
    surface.handle(cc(71, 0))

    // A knob swept up from nothing: its first step puts the plate in the piece, and the graph has yet to make it.
    expect(surface.handle(cc(74, 1))).toMatchObject({ applied: [{ kind: 'set', target: mix }] })
    expect(masterReverbOf(live.document.score)).not.toBeNull()
    expect(live.masterPlate()).toBeNull()
    // The rest of the sweep lands in the piece all the same, and so does another of its knobs.
    expect(surface.handle(cc(74, 40))).toMatchObject({ applied: [{ kind: 'set', target: mix }] })
    expect(surface.handle(cc(74, 100))).toMatchObject({ applied: [{ kind: 'set', target: mix }] })
    expect(surface.handle(cc(71, 127))).toMatchObject({ applied: [{ kind: 'set', target: decay }] })
    expect(surface.read(mix)).toBeCloseTo(100 / 127)
    expect(reverbOf(live.document.score)).toMatchObject({ mix: expect.closeTo(100 / 127), decay: 0.99 })

    // Made, the plate stands where the sweep ended.
    await live.whenRendered()
    const plate = plateOf(live)
    expect(plate.getParam('mix')).toBeCloseTo(100 / 127)
    expect(plate.getParam('decay')).toBe(0.99)
    await live.close()
  })

  it('writes another effect that goes by the plate’s id as any effect is written: a knob of the plate’s name is its own', async () => {
    const { live, surface } = await buildWithSurface('')
    const mix = liveControl('reverb.mix').target
    await edit(
      live,
      { type: 'device.remove', id: MASTER_REVERB },
      { type: 'device.add', owner: 'master', device: { id: MASTER_REVERB, deviceId: 'delay', params: { mix: 0.6 }, bypass: false }, index: 0 },
    )
    live.document.endGesture()
    expect(live.unplayable).toBeNull()
    expect(masterReverbOf(live.document.score)).toBeNull()
    const held = () => live.document.score.master.inserts.find((device) => device.id === MASTER_REVERB)

    expect(surface.read(mix)).toBeCloseTo(0.6)
    expect(surface.set(mix, 0.25)).toBe(true)
    expect(held()).toMatchObject({ deviceId: 'delay', params: { mix: 0.25 } })
    // No plate came of it.
    expect(live.document.score.master.inserts.map((device) => device.deviceId)).toEqual(['delay', 'ambient-limiter'])
    await live.whenRendered()
    expect(live.masterPlate()).toBeNull()
    await live.close()
  })

  it('holds the table before audio starts; nothing answers until an engine exists', async () => {
    const { storage, data } = memoryStorage({ [MIDI_MAP_STORAGE_KEY]: U27_STORED_TABLE })
    let live: LiveEngine | null = null
    const surface = createLiveControlSurface(() => live, { storage })
    expect(surface.table).toHaveLength(5)
    expect(surface.mappingFor(liveControl('reverb.decay').target)?.output).toEqual({
      min: 0,
      max: 0.99,
    })
    expect(JSON.parse(data.get(MIDI_MAP_STORAGE_KEY)!).format).toBe(AMBIENT_LIVE_MIDI_MAP_FORMAT)
    expect(surface.set(liveControl('reverb.mix').target, 1)).toBe(false)
    expect(surface.handle(cc(74, 127))).toMatchObject({ consumed: true, applied: [] })

    const built = await build()
    live = built.live
    surface.handle(cc(74, 127))
    await live.whenRendered()
    expect(plateOf(live).getParam('mix')).toBe(1)
  })
})

describe('LiveEngine and the master’s plate', () => {
  /** The master's chain as it is wired: the fader feeds its first insert, each insert the next, the last one the meter, and none anything else. */
  const wiredThrough = (live: LiveEngine) => {
    const master = live.engine.master
    const from = [asNode(master.input), ...master.inserts.map((device) => asNode(device.output))]
    const into = [...master.inserts.map((device) => asNode(device.input)), asNode(master.destinationNode)]
    return from.every((node, index) => node.outputs.size === 1 && node.isConnectedTo(into[index]))
  }

  const echoAt = (index: number): Operation => ({
    type: 'device.add',
    owner: 'master',
    device: { id: 'echo-1', deviceId: 'echo', params: {}, bypass: false },
    index,
  })

  it('has its stages in their place again before a change of desks lets the mix be heard', async () => {
    const { ctx, live } = await build()
    ;(ctx as { state: string }).state = 'running'
    for (const desk of desksHere()) standInFor(live.engine.devices, desk)
    const [first, second] = desksHere()
    const master = live.engine.master
    const change = async (desk: DeskId | null) => {
      live.document.apply({ type: 'batch', ops: deskOps(live.document.score, desk) })
      await live.whenRendered()
      await new Promise((resolve) => setTimeout(resolve, 5))
    }
    await change(first)
    // The switch both gates hang on: what the master's chain is the moment it is let go.
    const source = ctx.sources.find((node) => node.loop && node.buffer?.length === 128)!
    const gate = [...source.outputs][0] as MockGainNode
    const chains: string[][] = []
    const named = () => master.inserts.map((device) => device.id)
    const set = gate.gain.setValueAtTime.bind(gate.gain)
    gate.gain.setValueAtTime = (...args) => {
      if (args[0] === 0) chains.push(named())
      return set(...args)
    }
    for (const desk of [second, null, first]) {
      await change(desk)
      expect(chains.at(-1)).toEqual(named())
      expect(wiredThrough(live)).toBe(true)
      expect(named()[0]).toBe(desk ?? MASTER_REVERB_DEVICE)
      expect(master.inserts.indexOf(live.vibeStage)).toBe(master.inserts.indexOf(plateOf(live)) + 1)
    }
    expect(chains).toHaveLength(3)
    await live.close()
  })

  it('stands its two stages right behind the plate wherever the piece has it, and first on a master without one', async () => {
    const { ctx, live } = await build()
    const echoes = registerRecorded(live, ctx, 'echo', 'delay')
    const { vibeStage: vibe, toneStage: tone } = live
    const plate = plateOf(live)
    const limiter = live.masterEffects.inserts[1]
    expect(masterOrder(live, { plate, vibe, tone, limiter })).toEqual(['plate', 'vibe', 'tone', 'limiter'])
    expect(wiredThrough(live)).toBe(true)

    // Taken off the master, as any effect is: the stages come first.
    await edit(live, { type: 'device.remove', id: MASTER_REVERB })
    expect(live.masterPlate()).toBeNull()
    expect(masterOrder(live, { plate, vibe, tone, limiter })).toEqual(['vibe', 'tone', 'limiter'])
    expect(wiredThrough(live)).toBe(true)

    // Brought back by the Mix of the Reverb controls, first on the master. The bus adds it at its end,
    // behind the stages: they are behind it once the graph has caught up.
    await edit(live, ...reverbOps(live.document.score, 'mix', 0.5))
    expect(live.document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'ambient-limiter-1'])
    const back = plateOf(live)
    expect(back).not.toBe(plate)
    expect(back.getParam('mix')).toBe(0.5)
    expect(masterOrder(live, { plate, back, vibe, tone, limiter })).toEqual(['back', 'vibe', 'tone', 'limiter'])
    expect(wiredThrough(live)).toBe(true)

    // An effect behind the plate is behind the stages too.
    await edit(live, echoAt(1))
    const echo = echoes[0].device
    const named = { back, vibe, tone, echo, limiter }
    expect(masterOrder(live, named)).toEqual(['back', 'vibe', 'tone', 'echo', 'limiter'])
    expect(wiredThrough(live)).toBe(true)

    // The plate moved behind that effect: the effect, the plate, the stages.
    await edit(live, { type: 'device.move', id: MASTER_REVERB, index: 1 })
    expect(live.document.score.master.inserts.map((device) => device.id)).toEqual([
      'echo-1',
      'reverb',
      'ambient-limiter-1',
    ])
    expect(live.masterPlate()).toBe(back)
    expect(masterOrder(live, named)).toEqual(['echo', 'back', 'vibe', 'tone', 'limiter'])
    expect(wiredThrough(live)).toBe(true)

    // And to the end of the chain, behind the limiter. There the stages do not follow it: they stay in
    // front of the limiter, behind what was in front of the plate.
    await edit(live, { type: 'device.move', id: MASTER_REVERB, index: 2 })
    expect(live.masterPlate()).toBe(back)
    expect(masterOrder(live, named)).toEqual(['echo', 'vibe', 'tone', 'limiter', 'back'])
    expect(wiredThrough(live)).toBe(true)

    // Undone, it is where it was, and so are they.
    live.document.undo()
    await live.whenRendered()
    expect(masterOrder(live, named)).toEqual(['echo', 'back', 'vibe', 'tone', 'limiter'])
    expect(wiredThrough(live)).toBe(true)
    await live.close()
  })

  it('leaves its stages in front of the limiter when the plate is moved behind it, and stands them behind the plate again when it is moved back', async () => {
    const { live } = await build()
    const { vibeStage: vibe, toneStage: tone } = live
    const plate = plateOf(live)
    const limiter = live.masterEffects.inserts[1]
    const named = { plate, vibe, tone, limiter }
    const documentIds = () => live.document.score.master.inserts.map((device) => device.id)
    expect(masterOrder(live, named)).toEqual(['plate', 'vibe', 'tone', 'limiter'])

    // The plate behind the limiter is an order the piece may have: the limiter is no longer the last thing
    // the mix passes. The vibe's medium and the Tone filter do not go there with it, where nothing would
    // limit them: they are first on the master, as on one with no plate.
    await edit(live, { type: 'device.move', id: MASTER_REVERB, index: 1 })
    expect(documentIds()).toEqual(['ambient-limiter-1', 'reverb'])
    expect(live.masterPlate()).toBe(plate)
    expect(masterOrder(live, named)).toEqual(['vibe', 'tone', 'limiter', 'plate'])
    expect(wiredThrough(live)).toBe(true)
    expect(asNode(live.engine.master.input).isConnectedTo(asNode(vibe.input))).toBe(true)
    // The chain is drawn as the piece has it, and the stages are still none of it.
    expect(live.masterEffects.inserts).toHaveLength(2)
    expect(live.masterEffects.inserts[0]).toBe(limiter)
    expect(live.masterEffects.inserts[1]).toBe(plate)
    expect(live.effectIds('master')).toEqual([MASTER_LIMITER, MASTER_REVERB_DEVICE])

    // A render that changes nothing of the chain leaves them there.
    await edit(live, { type: 'strip.set', owner: 'master', param: 'level', value: 0.5 })
    expect(masterOrder(live, named)).toEqual(['vibe', 'tone', 'limiter', 'plate'])

    // Moved back to the head of the chain, the plate has them right behind it again.
    await edit(live, { type: 'device.move', id: MASTER_REVERB, index: 0 })
    expect(documentIds()).toEqual(['reverb', 'ambient-limiter-1'])
    expect(live.masterPlate()).toBe(plate)
    expect(masterOrder(live, named)).toEqual(['plate', 'vibe', 'tone', 'limiter'])
    expect(wiredThrough(live)).toBe(true)

    // By moving the limiter instead, in front of the plate: the same order, and the same place for the stages.
    await edit(live, { type: 'device.move', id: 'ambient-limiter-1', index: 0 })
    expect(documentIds()).toEqual(['ambient-limiter-1', 'reverb'])
    expect(masterOrder(live, named)).toEqual(['vibe', 'tone', 'limiter', 'plate'])
    expect(wiredThrough(live)).toBe(true)
    // Undo and redo take the stages along both ways.
    live.document.undo()
    await live.whenRendered()
    expect(masterOrder(live, named)).toEqual(['plate', 'vibe', 'tone', 'limiter'])
    live.document.redo()
    await live.whenRendered()
    expect(masterOrder(live, named)).toEqual(['vibe', 'tone', 'limiter', 'plate'])
    expect(wiredThrough(live)).toBe(true)

    // With the limiter taken off, nothing is in the plate's way: the stages are behind it, wherever it is.
    await edit(live, { type: 'device.remove', id: 'ambient-limiter-1' })
    expect(masterOrder(live, named)).toEqual(['plate', 'vibe', 'tone'])
    expect(wiredThrough(live)).toBe(true)
    await live.close()
  })

  it('shows the master as its effects alone: never the stages, and the same list for as long as the effects are the same', async () => {
    const { ctx, live } = await build()
    const echoes = registerRecorded(live, ctx, 'echo', 'delay')
    const { vibeStage: vibe, toneStage: tone, masterEffects } = live
    const plate = plateOf(live)
    const first = masterEffects.inserts
    expect(first).toHaveLength(2)
    expect(first[0]).toBe(plate)
    expect(first[1]).toBe(live.engine.master.inserts[3])
    const [, limiter] = first
    // The bus as it stands and the chain as it is shown, each device by which one it is.
    const named = () => ({ plate, vibe, tone, limiter, ...(echoes[0] ? { echo: echoes[0].device } : {}) })
    const order = () => masterOrder(live, named())
    const effects = () => byName(masterEffects.inserts, named())
    // Read again it is the same array: whoever draws the chain is told of no change where there is none.
    expect(masterEffects.inserts).toBe(first)
    // An edit that leaves the chain alone is rendered, and a stage that steps out and back in is put elsewhere: neither is one.
    await edit(live, { type: 'strip.set', owner: 'master', param: 'level', value: 0.5 })
    live.engine.master.removeInsert(tone)
    live.engine.master.addInsert(tone)
    expect(order()).toEqual(['plate', 'vibe', 'limiter', 'tone'])
    expect(masterEffects.inserts).toBe(first)

    // An effect added: another list, in the order of the chain, and the stage left out of place is back in its own.
    await edit(live, echoAt(1))
    const second = masterEffects.inserts
    expect(second).not.toBe(first)
    expect(effects()).toEqual(['plate', 'echo', 'limiter'])
    expect(masterEffects.inserts).toBe(second)
    expect(order()).toEqual(['plate', 'vibe', 'tone', 'echo', 'limiter'])

    // With no plate the stages are the first two on the bus, and still none of its effects.
    await edit(live, { type: 'device.remove', id: MASTER_REVERB })
    expect(order()).toEqual(['vibe', 'tone', 'echo', 'limiter'])
    expect(effects()).toEqual(['echo', 'limiter'])
    for (const stage of [vibe, tone]) expect(masterEffects.inserts.includes(stage)).toBe(false)

    // In every other respect it is the bus: what it is asked, the bus does.
    expect(masterEffects.name).toBe('master')
    expect(masterEffects.input).toBe(live.engine.master.input)
    expect(masterEffects.targetLevel).toBe(0.5)
    const extra = fakeInstrument(ctx, 'by-hand', []).device
    masterEffects.addInsert(extra)
    expect(live.engine.master.inserts.at(-1)).toBe(extra)
    expect(masterEffects.inserts).toHaveLength(3)
    expect(masterEffects.inserts[2]).toBe(extra)
    expect(effects().slice(0, 2)).toEqual(['echo', 'limiter'])
    masterEffects.removeInsert(extra)
    expect(order()).toEqual(['vibe', 'tone', 'echo', 'limiter'])
    // The engine the chain is drawn with has it for a master, and is the engine itself otherwise.
    expect(live.effectsEngine.master).toBe(masterEffects)
    expect(live.effectsEngine.devices).toBe(live.engine.devices)
    expect(live.effectsEngine.transport).toBe(live.engine.transport)
    await live.close()
  })

  /** A piece as a build from before the plate was an effect saved it: the plate's knobs in `meta`, and no plate on the master. */
  const savedBefore = (reverb: Record<string, number>): ScoreDocument => {
    const old = parseScore(new ScoreDocument(createArrangementScore()).serialize())
    old.master.inserts = old.master.inserts.filter((device) => device.id !== MASTER_REVERB)
    old.meta = { ...old.meta, reverb }
    return new ScoreDocument(old)
  }

  it('carries the plate of a piece saved before it was an effect onto the master, first, on the knobs it had', async () => {
    const knobs = { mix: 0.5, decay: 0.8, damping: 0.2, predelayMs: 10 }
    const { live } = await build(undefined, savedBefore(knobs))
    expect(live.unplayable).toBeNull()
    expect(live.document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'ambient-limiter-1'])
    expect(masterReverbOf(live.document.score)).toEqual({
      id: MASTER_REVERB,
      deviceId: MASTER_REVERB_DEVICE,
      params: knobs,
      bypass: false,
    })
    // The entry keeps its other knobs with the mix at 0: nothing is left to carry, and a build from before adds no reverb of its own.
    expect(live.document.score.meta?.reverb).toEqual({ ...knobs, mix: 0 })
    expect(reverbOf(live.document.score)).toEqual(knobs)

    // The plate is made on those knobs, not turned to them, and the stages are behind it before the first sound.
    const plate = plateOf(live)
    const plateNode = plateNodeOf(live)
    const made = plateNode.options?.processorOptions as { params: [number, number][] }
    expect(made.params).toEqual(
      expect.arrayContaining([
        [PLATE_REVERB_PARAMS.mix.id, 0.5],
        [PLATE_REVERB_PARAMS.decay.id, 0.8],
        [PLATE_REVERB_PARAMS.damping.id, 0.2],
        [PLATE_REVERB_PARAMS.predelayMs.id, 10],
      ]),
    )
    expect(setParams(plateNode)).toEqual([])
    expect(masterOrder(live, { plate, vibe: live.vibeStage, tone: live.toneStage, limiter: live.masterEffects.inserts[1] })).toEqual([
      'plate',
      'vibe',
      'tone',
      'limiter',
    ])
    // Carrying it over is nothing to undo, and opened a second time there is still one plate.
    expect(live.document.canUndo).toBe(false)
    const again = live.playable(parseScore(live.document.serialize()))!
    expect(again.master.inserts.map((device) => device.id)).toEqual(['reverb', 'ambient-limiter-1'])
    await live.close()
  })

  it('gives no plate to a piece saved with its reverb all the way down: the stages are first on its master', async () => {
    const { ctx, live } = await build(undefined, savedBefore({ mix: 0, decay: 0.8, damping: 0.2, predelayMs: 10 }))
    expect(live.unplayable).toBeNull()
    expect(live.document.score.master.inserts.map((device) => device.id)).toEqual(['ambient-limiter-1'])
    expect(masterReverbOf(live.document.score)).toBeNull()
    expect(live.document.score.meta?.reverb).toEqual({ mix: 0, decay: 0.8, damping: 0.2, predelayMs: 10 })
    expect(live.masterPlate()).toBeNull()
    // No plate was made: the audition core and the sine under the keys are the only worklets.
    expect(ctx.workletNodes.map((node) => node.name)).toEqual(['ambient-instrument', 'ambient-instrument'])
    const [limiter] = live.masterEffects.inserts
    expect(limiter.id).toBe(MASTER_LIMITER)
    expect(masterOrder(live, { vibe: live.vibeStage, tone: live.toneStage, limiter })).toEqual(['vibe', 'tone', 'limiter'])
    expect(asNode(live.engine.master.input).isConnectedTo(asNode(live.vibeStage.input))).toBe(true)
    // The Reverb controls read it as it sounds: no reverb, and nothing to turn but the Mix.
    expect(reverbOf(live.document.score).mix).toBe(0)
    expect(live.composedReverbMix).toBe(0)
    expect(live.document.canUndo).toBe(false)
    await live.close()
  })
})

describe('the Space dial of a performance', () => {
  /**
   * The piece turns a knob of its reverb: an edit of the arrangement, as the Reverb controls make one,
   * which the plate has once the graph has caught up.
   */
  const turn = async (live: LiveEngine, values: Partial<Record<ReverbParam, number>>) => {
    for (const [param, value] of Object.entries(values)) {
      for (const op of reverbOps(live.document.score, param as ReverbParam, value)) live.document.apply(op)
    }
    // Each turn is an undo step of its own.
    live.document.endGesture()
    await live.whenRendered()
  }

  /** An engine whose arrangement has its reverb's mix at `mix`. */
  async function withMix(mix: number) {
    const built = await build()
    await turn(built.live, { mix })
    const plate = plateOf(built.live)
    const plateNode = plateNodeOf(built.live)
    plateNode.port.posted.calls.length = 0
    return { ...built, plate, plateNode }
  }

  const mixes = (plateNode: MockAudioWorkletNode) =>
    setParams(plateNode)
      .filter(({ paramId }) => paramId === PLATE_REVERB_PARAMS.mix.id)
      .map(({ value }) => value)

  it('leaves a reverb that is off or all the way down out, wherever it stands', () => {
    for (const space of [0, 0.25, PERFORM_SPACE_REST, 0.75, 1]) {
      expect(performedMix(0, space), `${space}`).toBe(0)
      expect(performedMix(-0.2, space), `${space}`).toBe(0)
    }
  })

  it('gives the mix as composed at rest', () => {
    expect(PERFORM_SPACE_REST).toBe(0.5)
    for (const mix of [0.01, 0.3, 0.5, PERFORM_SPACE_WET, 1]) expect(performedMix(mix, PERFORM_SPACE_REST)).toBe(mix)
  })

  it('dries the mix out to nothing below the middle, and wets it above', () => {
    expect(performedMix(0.4, 0)).toBe(0)
    expect(performedMix(0.4, 0.25)).toBeCloseTo(0.2)
    expect(performedMix(0.4, 0.75)).toBeCloseTo(0.4 + (PERFORM_SPACE_WET - 0.4) / 2)
    expect(performedMix(0.4, 1)).toBeCloseTo(PERFORM_SPACE_WET)
    // Never a step down as the dial goes up, the middle included.
    let last = -1
    for (let step = 0; step <= 100; step += 1) {
      const now = performedMix(0.4, step / 100)
      expect(now, `${step}`).toBeGreaterThanOrEqual(last)
      last = now
    }
  })

  it('has nothing to add to a mix that is wetter than it goes already, and still dries it out', () => {
    expect(performedMix(0.95, 1)).toBe(0.95)
    expect(performedMix(1, 0.75)).toBe(1)
    expect(performedMix(PERFORM_SPACE_WET, 1)).toBe(PERFORM_SPACE_WET)
    expect(performedMix(0.95, 0.25)).toBeCloseTo(0.475)
    expect(performedMix(1, 0)).toBe(0)
  })

  it('reads a dial past its ends as at its end, and one that is no number as at rest', () => {
    expect(performedMix(0.4, -3)).toBe(0)
    expect(performedMix(0.4, 7)).toBeCloseTo(PERFORM_SPACE_WET)
    expect(performedMix(0.4, Number.NaN)).toBe(0.4)
    expect(performedMix(0.4, Number.POSITIVE_INFINITY)).toBe(0.4)
  })

  it('rests in the middle of a new engine, with the reverb as the arrangement has it', async () => {
    const { live } = await build()
    const plateNode = plateNodeOf(live)
    expect(live.performSpace).toBe(PERFORM_SPACE_REST)
    expect(reverbOf(live.document.score).mix).toBe(0.35)
    expect(live.composedReverbMix).toBe(0.35)
    // At rest the mix the plate is set to and the mix it sounds at are one number.
    expect(plateOf(live).getParam('mix')).toBe(0.35)
    expect(soundingMix(plateOf(live))).toBe(0.35)
    // Put where it already is, nothing is told to the plate.
    live.setPerformSpace(PERFORM_SPACE_REST)
    expect(setParams(plateNode)).toEqual([])
    await live.close()
  })

  it('moves the mix the plate sounds at over the composed one, which the plate goes on reading as, and nothing in the arrangement', async () => {
    const { live, plate, plateNode } = await withMix(0.4)
    const { score } = live.document
    const steps = live.document.history.undoStack.length

    live.setPerformSpace(1)
    expect(live.performSpace).toBe(1)
    expect(soundingMix(plate)).toBeCloseTo(PERFORM_SPACE_WET)
    expect(plate.getParam('mix')).toBe(0.4)
    live.setPerformSpace(0.25)
    expect(soundingMix(plate)).toBeCloseTo(0.2)
    expect(plate.getParam('mix')).toBe(0.4)
    live.setPerformSpace(0)
    expect(soundingMix(plate)).toBe(0)
    expect(plate.getParam('mix')).toBe(0.4)
    live.setPerformSpace(PERFORM_SPACE_REST)
    expect(soundingMix(plate)).toBe(0.4)
    expect(plate.getParam('mix')).toBe(0.4)
    expect(mixes(plateNode)).toEqual([expect.closeTo(PERFORM_SPACE_WET), expect.closeTo(0.2), 0, 0.4])
    // Only the mix: the plate's other knobs were not written.
    expect(setParams(plateNode)).toHaveLength(4)

    // The piece keeps the reverb it was composed with, and has nothing more to undo.
    expect(live.document.score).toBe(score)
    expect(reverbOf(live.document.score).mix).toBe(0.4)
    expect(live.composedReverbMix).toBe(0.4)
    expect(live.document.history.undoStack).toHaveLength(steps)
    await live.close()
  })

  it('stays inside its travel, and tells the plate nothing of where it already stands', async () => {
    const { live, plate, plateNode } = await withMix(0.4)
    live.setPerformSpace(7)
    expect(live.performSpace).toBe(1)
    live.setPerformSpace(1)
    live.setPerformSpace(3)
    expect(mixes(plateNode)).toHaveLength(1)
    live.setPerformSpace(-3)
    expect(live.performSpace).toBe(0)
    expect(soundingMix(plate)).toBe(0)
    expect(plate.getParam('mix')).toBe(0.4)
    live.setPerformSpace(Number.NaN)
    expect(live.performSpace).toBe(PERFORM_SPACE_REST)
    expect(soundingMix(plate)).toBe(0.4)
    expect(plate.getParam('mix')).toBe(0.4)
    expect(mixes(plateNode)).toEqual([expect.closeTo(PERFORM_SPACE_WET), 0, 0.4])
    await live.close()
  })

  it('stays where it was put when the piece changes its reverb’s mix, and leaves the other knobs alone', async () => {
    const { live, plate, plateNode } = await withMix(0.4)
    live.setPerformSpace(0.25)
    await turn(live, { mix: 0.8 })
    expect(live.performSpace).toBe(0.25)
    expect(soundingMix(plate)).toBeCloseTo(0.4)
    // The plate reads as the piece has it: what its knob shows, and what a turn of that knob starts from.
    expect(plate.getParam('mix')).toBe(0.8)
    expect(reverbOf(live.document.score).mix).toBe(0.8)
    // A knob that is not the mix goes to the plate as the piece has it.
    await turn(live, { decay: 0.9 })
    expect(plate.getParam('decay')).toBe(0.9)
    expect(soundingMix(plate)).toBeCloseTo(0.4)
    expect(plate.getParam('mix')).toBe(0.8)
    // The plate is told the performed mix alone, once for the turn of the dial and once for the piece's
    // new mix. The composed mix never reaches it while the dial is off rest, and a render that changes
    // nothing of its mix tells it nothing.
    expect(mixes(plateNode)).toEqual([expect.closeTo(0.2), expect.closeTo(0.4)])

    // Above the middle too: wetter than the dial goes, the piece's own mix is what is heard.
    live.setPerformSpace(1)
    expect(soundingMix(plate)).toBeCloseTo(PERFORM_SPACE_WET)
    await turn(live, { mix: 0.95 })
    expect(soundingMix(plate)).toBe(0.95)
    expect(plate.getParam('mix')).toBe(0.95)
    // Back at rest the plate is where the piece has it.
    live.setPerformSpace(PERFORM_SPACE_REST)
    await turn(live, { mix: 0.3 })
    expect(soundingMix(plate)).toBe(0.3)
    expect(plate.getParam('mix')).toBe(0.3)
    await live.close()
  })

  it('is not lost when a change of the reverb is undone, or done again', async () => {
    const { live, plate, plateNode } = await withMix(0.4)
    await turn(live, { mix: 0.8 })
    live.setPerformSpace(0.25)
    expect(soundingMix(plate)).toBeCloseTo(0.4)
    expect(plate.getParam('mix')).toBe(0.8)
    live.document.undo()
    await live.whenRendered()
    expect(reverbOf(live.document.score).mix).toBe(0.4)
    expect(live.performSpace).toBe(0.25)
    expect(soundingMix(plate)).toBeCloseTo(0.2)
    expect(plate.getParam('mix')).toBe(0.4)
    live.document.redo()
    await live.whenRendered()
    expect(soundingMix(plate)).toBeCloseTo(0.4)
    expect(plate.getParam('mix')).toBe(0.8)
    // Since the dial was turned the plate has heard performed mixes only.
    expect(mixes(plateNode)).toEqual([0.8, expect.closeTo(0.4), expect.closeTo(0.2), expect.closeTo(0.4)])
    // Let go, the reverb is the one the piece has now.
    live.setPerformSpace(PERFORM_SPACE_REST)
    expect(soundingMix(plate)).toBe(0.8)
    expect(plate.getParam('mix')).toBe(0.8)
    await live.close()
  })

  it('has nothing to turn up in a reverb the piece has all the way down, until the piece turns it up', async () => {
    const { live, plate } = await withMix(0)
    // The plate is still on the master, turned all the way down.
    expect(live.masterPlate()).toBe(plate)
    live.setPerformSpace(1)
    expect(soundingMix(plate)).toBe(0)
    expect(plate.getParam('mix')).toBe(0)
    await turn(live, { mix: 0.2 })
    expect(soundingMix(plate)).toBeCloseTo(PERFORM_SPACE_WET)
    expect(plate.getParam('mix')).toBe(0.2)
    await live.close()
  })

  it('holds the plate where it was put through whatever else the piece changes, and puts a plate made anew there too', async () => {
    const { live, plate, plateNode } = await withMix(0.4)
    live.setPerformSpace(0.25)
    // Something else in the piece changes and the graph catches up: the mix is the performed one still,
    // and the plate was told nothing more.
    await addSound(live, 7)
    await edit(live, { type: 'strip.set', owner: 'master', param: 'level', value: 0.5 })
    expect(soundingMix(plate)).toBeCloseTo(0.2)
    expect(plate.getParam('mix')).toBe(0.4)
    expect(reverbOf(live.document.score).mix).toBe(0.4)
    expect(mixes(plateNode)).toEqual([expect.closeTo(0.2)])
    // Taken off and brought back by undo, the plate is another device, made on the piece's own mix: once the
    // graph has caught up it is where the dial stands, and reads as the piece has it.
    await edit(live, { type: 'device.remove', id: MASTER_REVERB })
    live.document.undo()
    await live.whenRendered()
    const back = plateOf(live)
    expect(back).not.toBe(plate)
    expect(reverbOf(live.document.score).mix).toBe(0.4)
    expect(soundingMix(back)).toBeCloseTo(0.2)
    expect(back.getParam('mix')).toBe(0.4)
    expect(mixes(plateNodeOf(live))).toEqual([expect.closeTo(0.2)])
    expect(live.performSpace).toBe(0.25)
    // Back at rest it sounds as it was made.
    live.setPerformSpace(PERFORM_SPACE_REST)
    expect(soundingMix(back)).toBe(0.4)
    expect(back.getParam('mix')).toBe(0.4)
    await live.close()
  })

  it('has nothing to turn on a piece whose plate was taken off, until the piece has one again', async () => {
    const { live, plateNode } = await withMix(0.4)
    await edit(live, { type: 'device.remove', id: MASTER_REVERB })
    const { score } = live.document
    const [limiter] = live.masterEffects.inserts
    expect(live.masterPlate()).toBeNull()
    expect(live.composedReverbMix).toBe(0)

    live.setPerformSpace(1)
    live.setPerformSpace(0.25)
    // The dial stands where it was put, and that is all: the plate that left is told nothing, the piece is
    // not edited, and no plate comes back for it.
    expect(live.performSpace).toBe(0.25)
    expect(mixes(plateNode)).toEqual([])
    expect(live.document.score).toBe(score)
    expect(live.masterPlate()).toBeNull()
    expect(masterOrder(live, { vibe: live.vibeStage, tone: live.toneStage, limiter })).toEqual(['vibe', 'tone', 'limiter'])

    // The piece turns its Mix up, which puts a plate on the master again: that one is where the dial stands.
    await turn(live, { mix: 0.4 })
    expect(reverbOf(live.document.score).mix).toBe(0.4)
    expect(soundingMix(plateOf(live))).toBeCloseTo(0.2)
    expect(plateOf(live).getParam('mix')).toBe(0.4)
    await live.close()
  })

  it('does not reach the engine a bounce builds from the same piece', async () => {
    const { live, plate } = await withMix(0.4)
    live.setPerformSpace(1)
    live.toneStage.set(0.1)
    // What a bounce does: a second engine, on a document of its own that says what the piece says.
    const { live: offline } = await build(undefined, new ScoreDocument(parseScore(live.document.serialize())))
    const offlinePlate = plateNodeOf(offline)
    expect(offline.performSpace).toBe(PERFORM_SPACE_REST)
    expect(plateOf(offline)).not.toBe(plate)
    expect(plateOf(offline).getParam('mix')).toBe(0.4)
    expect(soundingMix(plateOf(offline))).toBe(0.4)
    expect(setParams(offlinePlate)).toEqual([])
    expect(offline.toneStage.tone).toBe(TONE_REST)
    expect(offline.toneStage.filtering).toBe(false)
    // Nor does the one that is performed hear of the other.
    offline.setPerformSpace(0)
    expect(soundingMix(plateOf(offline))).toBe(0)
    offline.dispose()
    expect(live.performSpace).toBe(1)
    expect(soundingMix(plate)).toBeCloseTo(PERFORM_SPACE_WET)
    expect(plate.getParam('mix')).toBe(0.4)
    expect(live.toneStage.tone).toBe(0.1)
    await live.close()
  })

  // A bounce reads the plate's knobs off the running graph (`captureMix`). The plate reads as the mix the
  // piece is composed with wherever the Space dial has the sound, so that is the mix the export gets.
  it('hands a bounce the reverb as the piece has it, wherever the dial stands', async () => {
    const { live, plate } = await withMix(0.4)
    live.setPerformSpace(1)
    try {
      expect(soundingMix(plate)).toBeCloseTo(PERFORM_SPACE_WET)
      expect(plate.getParam('mix')).toBe(0.4)
      // The plate is the first of the master's effects in the mix, and the vibe's medium goes right behind it.
      const mix = captureMix(live)
      expect(mix.masterEffects.map((device) => device.id)).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
      expect(mix.masterStagesAt).toBe(1)
      expect(mix.masterEffects[0].params.mix).toBe(0.4)
      // Drier than the piece has it too, and all the way out.
      for (const space of [0.25, 0]) {
        live.setPerformSpace(space)
        expect(soundingMix(plate)).toBeCloseTo(performedMix(0.4, space))
        expect(captureMix(live).masterEffects[0].params.mix).toBe(0.4)
      }
    } finally {
      await live.close()
    }
  })

  it('ends the Tone stage with the engine', async () => {
    const { live } = await build()
    live.toneStage.set(0.2)
    expect(live.toneStage.filtering).toBe(true)
    await live.close()
    // Put away, it is moved by nothing.
    live.toneStage.set(0.9)
    expect(live.toneStage.tone).toBe(0.2)
  })
})

describe('LiveEngine made instruments', () => {
  const ZONES = 'zone-sampler'
  const plan = { ok: true as const, zones: [], samples: ['c3'], mono: false, bytes: 400, budgetBytes: 64_000_000, thinned: [], missing: [], problems: [] }

  /** The Zone Sampler with no module behind it: each one made remembers what it was loaded with. */
  function registerZoneSampler(live: LiveEngine, ctx: MockAudioContext) {
    const made: { loadZones: ReturnType<typeof vi.fn>; loadSample: ReturnType<typeof vi.fn> }[] = []
    if (live.engine.devices.has(ZONES)) live.engine.devices.unregister(ZONES)
    live.engine.devices.register({
      id: ZONES,
      name: 'Zone Sampler',
      kind: 'wasm',
      category: 'instrument',
      version: 1,
      params: { attack: { id: 0, name: 'Attack', min: 0.001, max: 8, default: 0.003, taper: 'linear', unit: 's' } },
      create: async () => {
        const instrument = fakeInstrument(ctx, ZONES, [])
        const device = { ...instrument.device, loadZones: vi.fn(() => plan) }
        made.push(device)
        return device
      },
    })
    return made
  }

  const zones = (id = 'felt') => ({
    id,
    load: { map: { name: 'Felt', zones: [{ sample: 'c3', rootKey: 48 }] }, samples: { c3: { channels: [new Float32Array(100)], sampleRate: 48000 } } },
  })

  it('puts a made instrument under the keys as one undo step, and the piece names it', async () => {
    const { ctx, live } = await build(new Set([ZONES]))
    registerZoneSampler(live, ctx)
    expect(madeInstrumentOf(live.document.score)).toBeNull()
    expect(await live.playMadeInstrument({ id: 'felt', name: 'Felt' }, { attack: 0.5 })).toBe(true)
    expect(live.instrumentId).toBe(ZONES)
    expect(instrumentOf(live.document.score)).toMatchObject({ deviceId: ZONES, params: { attack: 0.5 } })
    expect(live.document.score.meta?.instrument).toEqual({ id: 'felt', name: 'Felt' })
    expect(madeInstrumentOf(live.document.score)).toEqual({ id: 'felt', name: 'Felt' })
    // One step back: the instrument that was there, and no made instrument named.
    live.document.undo()
    await live.whenRendered()
    expect(live.instrumentId).toBe(BUILT_IN_INSTRUMENT)
    expect(madeInstrumentOf(live.document.score)).toBeNull()
    expect(live.document.canUndo).toBe(false)
  })

  it('writes the piece\'s own edits of its sounds beside the instrument\'s name: one undo step, and the device stays', async () => {
    const { ctx, live } = await build(new Set([ZONES]))
    const made = registerZoneSampler(live, ctx)
    // A piece that plays no made instrument has none to say anything of.
    expect(live.nameMadeInstrument({ id: 'felt', name: 'Felt', edits: [] }, 'Edit')).toBe(false)
    expect(live.document.canUndo).toBe(false)
    await live.playMadeInstrument({ id: 'felt', name: 'Felt' }, { attack: 0.5 })
    await live.whenRendered()
    const device = instrumentOf(live.document.score)
    // The devices made for the load itself: none is made after it.
    const devices = made.length
    const edits = [{ sound: 'c3', start: 100, fadeOut: 50 }]
    expect(live.nameMadeInstrument({ id: 'felt', name: 'Felt', edits }, 'Edit “c3” of Felt')).toBe(true)
    expect(live.document.score.meta?.instrument).toEqual({ id: 'felt', name: 'Felt', edits })
    expect(madeInstrumentOf(live.document.score)).toEqual({ id: 'felt', name: 'Felt', edits })
    // The entry is the piece's own: what was handed over can change without it.
    edits[0]!.start = 999
    expect(madeInstrumentOf(live.document.score)?.edits).toEqual([{ sound: 'c3', start: 100, fadeOut: 50 }])
    // Another edit is another step; neither makes a new device or touches its knobs.
    expect(live.nameMadeInstrument({ id: 'felt', name: 'Felt', edits: [] }, 'Reset the sounds of Felt')).toBe(true)
    await live.whenRendered()
    expect(instrumentOf(live.document.score)).toEqual(device)
    expect(made).toHaveLength(devices)
    live.document.undo()
    expect(madeInstrumentOf(live.document.score)?.edits).toEqual([{ sound: 'c3', start: 100, fadeOut: 50 }])
    live.document.undo()
    expect(live.document.score.meta?.instrument).toEqual({ id: 'felt', name: 'Felt' })
    // Another instrument of the library in the same Zone Sampler, as Save as new leaves it.
    expect(live.nameMadeInstrument({ id: 'felt-2', name: 'Felt 2' }, 'Play Felt 2')).toBe(true)
    await live.whenRendered()
    expect(madeInstrumentOf(live.document.score)).toEqual({ id: 'felt-2', name: 'Felt 2' })
    expect(instrumentOf(live.document.score)).toEqual(device)
    expect(made).toHaveLength(devices)
  })

  it('hands the Zone Sampler its zones once, and again to one that comes onto the track later', async () => {
    const { ctx, live } = await build(new Set([ZONES]))
    const made = registerZoneSampler(live, ctx)
    const felt = zones()
    // Handed over before the instrument is there: it waits for it.
    expect(live.setZoneInstrument(felt)).toBeNull()
    await live.playMadeInstrument({ id: 'felt', name: 'Felt' })
    await live.whenRendered()
    const first = made.at(-1)!
    expect(first.loadZones).toHaveBeenCalledTimes(1)
    expect(first.loadZones).toHaveBeenCalledWith(felt.load.map, felt.load.samples, { overBudget: 'thin' })
    expect(live.zonePlan).toBe(plan)
    // The same instrument again changes nothing: a load would fade what is sounding.
    expect(live.setZoneInstrument(felt)).toBe(plan)
    expect(first.loadZones).toHaveBeenCalledTimes(1)
    // Another made instrument is a Zone Sampler of its own, which is handed its own zones.
    const glass = zones('glass')
    live.setZoneInstrument(glass)
    expect(first.loadZones).toHaveBeenCalledTimes(2)
    await live.playMadeInstrument({ id: 'glass', name: 'Glass' })
    await live.whenRendered()
    expect(made.at(-1)).not.toBe(first)
    expect(made.at(-1)!.loadZones).toHaveBeenCalledWith(glass.load.map, glass.load.samples, { overBudget: 'thin' })
  })

  it('does not put the brush in the place of a made instrument, also one that is missing here', async () => {
    const { ctx, live } = await build(new Set([ZONES]))
    const made = registerZoneSampler(live, ctx)
    await live.loadSample(7, new ArrayBuffer(2))
    live.setInstrumentSample(7)
    // Named by the piece, not in this library: nothing is loaded, and the device keeps its own tones.
    live.setZoneInstrument({ id: 'felt', load: null })
    await live.playMadeInstrument({ id: 'felt', name: 'Felt' })
    await live.whenRendered()
    expect(made.at(-1)!.loadZones).not.toHaveBeenCalled()
    expect(made.at(-1)!.loadSample).not.toHaveBeenCalled()
    expect(live.zonePlan).toBeNull()
    // Let go of: the Zone Sampler plays the brush, as a sample instrument does.
    live.setZoneInstrument(null)
    expect(made.at(-1)!.loadSample).toHaveBeenCalledTimes(1)
  })

  it('gives a bounce the made instrument with its sounds', async () => {
    const { ctx, live } = await build(new Set([ZONES]))
    registerZoneSampler(live, ctx)
    const felt = zones()
    live.setZoneInstrument(felt)
    await live.playMadeInstrument({ id: 'felt', name: 'Felt' })
    await live.whenRendered()
    expect(captureMix(live).instrument.zones).toBe(felt)
  })
})
