// @vitest-environment node

// An LFO on an effect's knob in an export: the render's own effect is made
// moving, with what the arrangement routes onto its knobs, so the file has
// the swing from its first frame. The mocks render no sound: what is tested
// is what a render is told. How it sounds is measured in a browser
// (`docs/lfos.md`).

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { beforeAll, beforeEach, describe, expect, it, vi } from 'vitest'

import {
  scoreDeviceModulations,
  type Clip,
  type OfflineContextFactory,
  type Operation,
  type PlanarAudio,
} from '@kieranklaassen/live-mix'
import {
  MockAudioBuffer,
  asAudioContext,
  createMockContext,
  createMockOfflineContext,
  type MockAudioContext,
  type MockAudioWorkletNode,
  type MockOfflineAudioContext,
} from '@kieranklaassen/live-mix/testing'
import { type WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'

import { registerStandIn, standInFor, type StandIn } from '@/agent/testing-engine'

import {
  MASTER_LIMITER,
  MASTER_REVERB,
  MASTER_REVERB_DEVICE,
  PLATE_DEFAULTS,
  brushTrackName,
  soundOps,
} from './arrangement-score'
import { bounce, captureMix } from './bounce'
import { removeKnobLfoOp, setKnobLfoOp } from './knob-lfo'
import { performedMix, type LiveEngine, type LiveEngineDeviceOptions } from './live-engine'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))
// The limiter run over a finished render: node cannot load its module, and nothing here is about it.
vi.mock('@kieranklaassen/live-mix/dsp', async (original) => ({
  ...(await original<typeof import('@kieranklaassen/live-mix/dsp')>()),
  limitRendered: async (_audio: PlanarAudio) => ({ autoGainDb: 0 }),
}))

const SAMPLE_RATE = 48000
const ECHO = 'tape-echo'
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
    await readFile(join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm')),
  )
  devices = {
    instrument: { wasm: engineModule, createNode: mockNodeFactory },
    plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
  }
})

let offline: MockOfflineAudioContext[] = []
const createContext: OfflineContextFactory = (options) => {
  const ctx = createMockOfflineContext({
    ...options,
    render: (made) => {
      // One second of sound, so the bounce has something to end on.
      const buffer = new MockAudioBuffer(2, made.length, made.sampleRate)
      for (const channel of [0, 1]) buffer.getChannelData(channel).fill(0.25, 0, SAMPLE_RATE)
      return buffer
    },
  })
  offline.push(ctx)
  return ctx as unknown as ReturnType<OfflineContextFactory>
}

beforeEach(() => {
  offline = []
})

/**
 * A piece with one stroke of one sound, and every echo and limiter made for
 * it listed: the piece's own first, then each render's. Node cannot load
 * their modules, so stand-ins that move their own parameters take their place.
 */
async function build() {
  const { LiveEngine } = await import('./live-engine')
  const ctx = createMockContext({ sampleRate: SAMPLE_RATE })
  let echoes: StandIn[] = []
  const live = await LiveEngine.create(asAudioContext(ctx) as AudioContext, {
    ...devices,
    register: (registry) => {
      standInFor(registry, MASTER_LIMITER)
      echoes = standInFor(registry, ECHO)
    },
  })
  await live.loadSample(7, new ArrayBuffer(4))
  const stroke: Clip = {
    id: 'a',
    sourceId: '7',
    startSec: 0,
    offsetSec: 0,
    durationSec: 2,
    fadeInSec: 0,
    fadeOutSec: 0,
    fadeCurve: 'linear',
    gainDb: 0,
  }
  await edit(live, ...soundOps(live.document.score, { sampleId: 7, name: 'Sample 7' }), {
    type: 'clip.add',
    track: brushTrackName(7),
    clip: stroke,
  })
  return { ctx, live, echoes: () => echoes }
}

async function edit(live: LiveEngine, ...ops: (Operation | null)[]): Promise<void> {
  for (const op of ops) if (op) live.document.apply(op)
  await live.whenRendered()
}

/** Puts an echo on `owner` (a track's name, or the master) under the document's id `id`. */
const echoOn = (owner: string, id: string): Operation => ({
  type: 'device.add',
  owner,
  device: { id, deviceId: ECHO, params: {}, bypass: false },
})

describe('an export of a piece with an LFO on a knob', () => {
  it('captures what moves each knob with its effect, on a sound and on the master', async () => {
    const { live } = await build()
    await edit(live, echoOn(brushTrackName(7), 'echo-a'), echoOn('master', 'echo-b'))
    expect(captureMix(live).brushes[0].effects).toEqual([expect.not.objectContaining({ modulations: expect.anything() })])

    await edit(live, setKnobLfoOp(live.document.score, 'echo-a', 'feedback', { shape: 'triangle', rateHz: 2, depth: 0.2 }))
    await edit(live, setKnobLfoOp(live.document.score, 'echo-a', 'mix'))
    await edit(live, setKnobLfoOp(live.document.score, 'echo-b', 'time', { shape: 'drift', rateHz: 0.1, depth: 0.5 }))

    const mix = captureMix(live)
    const onSound = mix.brushes[0].effects[0]
    expect(onSound.id).toBe(ECHO)
    expect(Object.keys(onSound.modulations ?? {}).sort()).toEqual(['feedback', 'mix'])
    // Exactly what the library reads off the arrangement for that device: the piece's own effect was handed the same.
    expect(onSound.modulations).toEqual(scoreDeviceModulations(live.document.score, 'echo-a'))
    expect(onSound.modulations?.feedback.routes).toEqual([
      expect.objectContaining({ depth: 0.2, source: expect.objectContaining({ kind: 'lfo', shape: 'triangle', rateHz: 2 }) }),
    ])
    const onMaster = mix.masterEffects.find((effect) => effect.id === ECHO)
    expect(onMaster?.modulations).toEqual(scoreDeviceModulations(live.document.score, 'echo-b'))
    expect(onMaster?.modulations?.time.routes[0].source.kind).toBe('random')
    // The knobs are captured where they are set, not where the LFO has them.
    expect(onSound.params.feedback).toBe(live.engine.devices.describe(ECHO).params.feedback.default)
  })

  it('makes the render’s effect moving, with the same routes, and leaves the piece’s own alone', async () => {
    const { live, echoes } = await build()
    await edit(live, echoOn(brushTrackName(7), 'echo-a'))
    await edit(live, setKnobLfoOp(live.document.score, 'echo-a', 'feedback', { shape: 'square', rateHz: 1, depth: 0.3 }))
    const wanted = scoreDeviceModulations(live.document.score, 'echo-a')
    expect(echoes()).toHaveLength(1)
    expect(echoes()[0].modulations).toEqual(wanted)

    await bounce(live, { devices, createContext })

    // The render made one more, moving from the moment it was made: nothing is sent to it afterwards.
    expect(echoes()).toHaveLength(2)
    expect(echoes()[1].modulations).toEqual(wanted)
    expect(echoes()[1].disposed).toBe(true)
    expect(echoes()[0].disposed).toBe(false)
    expect(echoes()[0].modulations).toEqual(wanted)
  })

  it('makes it plain again once the LFO is taken off', async () => {
    const { live, echoes } = await build()
    await edit(live, echoOn(brushTrackName(7), 'echo-a'))
    await edit(live, setKnobLfoOp(live.document.score, 'echo-a', 'feedback'))
    await edit(live, removeKnobLfoOp(live.document.score, 'echo-a', 'feedback'))
    expect(captureMix(live).brushes[0].effects[0].modulations).toBeUndefined()

    await bounce(live, { devices, createContext })
    expect(echoes()[1].modulations).toEqual({})
  })

  // The master's plate is an effect of its chain, and the one device here that is the library's own and not
  // a stand-in: what its worklet in the render is made on can be read.
  it('makes the render’s plate moving when an LFO is on one of its knobs, around the knob as the piece has it', async () => {
    const { live } = await build()
    await edit(live, setKnobLfoOp(live.document.score, MASTER_REVERB, 'mix', { shape: 'sine', rateHz: 0.5, depth: 0.1 }))
    const wanted = scoreDeviceModulations(live.document.score, MASTER_REVERB)
    expect(Object.keys(wanted)).toEqual(['mix'])
    // A performance has the plate's mix elsewhere on the graph: the file is the piece.
    live.setPerformSpace(1)
    // The plate was told the performed mix, which the LFO swings around on the graph, and it still reads as the piece has it.
    const livePlate = live.masterPlate()!
    const mixId = live.engine.devices.describe(MASTER_REVERB_DEVICE).params.mix.id
    const told = (livePlate.output as unknown as MockAudioWorkletNode).port.posted.calls.map(([message]) => message)
    expect(told[told.length - 1]).toEqual({ type: 'set-param', paramId: mixId, value: performedMix(PLATE_DEFAULTS.mix, 1) })
    expect(livePlate.getParam('mix')).toBe(PLATE_DEFAULTS.mix)

    const mix = captureMix(live)
    const plate = mix.masterEffects[(mix.masterStagesAt ?? 0) - 1]
    expect(plate).toEqual({ id: MASTER_REVERB_DEVICE, params: { ...PLATE_DEFAULTS }, modulations: wanted })

    await bounce(live, { devices, createContext })
    const made = offline[0].workletNodes.filter((node) => node.name === 'live-mix-wasm-device')
    expect(made).toHaveLength(1)
    const { processorOptions: options } = made[0].options as {
      processorOptions: {
        params: [number, number][]
        modulations?: { paramId: number; base: number; modulation: unknown }[]
      }
    }
    expect(options.params).toContainEqual([mixId, PLATE_DEFAULTS.mix])
    expect(options.modulations).toEqual([
      expect.objectContaining({ paramId: mixId, base: PLATE_DEFAULTS.mix, modulation: wanted.mix }),
    ])
  })

  it('captures nothing for an effect that does not move its own knobs, whatever is routed to it', async () => {
    const { ctx, live } = await build()
    // A plug-in, as the desktop app's host adds one: the engine's matrix moves it from the page, which a render has no clock for.
    registerStandIn(live, ctx, {
      id: 'native:VST3-Plain-1-2',
      name: 'Plain',
      kind: 'native',
      category: 'plugin',
      version: 1,
      params: { mix: { id: 0, name: 'Mix', min: 0, max: 1, default: 0.5, taper: 'linear', unit: '' } },
    })
    await edit(live, {
      type: 'device.add',
      owner: brushTrackName(7),
      device: { id: 'plain-a', deviceId: 'native:VST3-Plain-1-2', params: {}, bypass: false },
    })
    await edit(live, setKnobLfoOp(live.document.score, 'plain-a', 'mix'))
    expect(live.document.score.routes).toHaveLength(1)
    expect(captureMix(live).brushes[0].effects[0].modulations).toBeUndefined()
  })
})
