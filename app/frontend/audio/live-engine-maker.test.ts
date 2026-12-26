// The note maker inside the engine: the keys through it, the instruments of
// its voices on the Keys' own strip, a preset that brings one, and the render
// of it, on the library's recording mocks.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { beforeAll, describe, expect, it, vi } from 'vitest'

import { type PatchMaker, type ScoreDocument } from '@kieranklaassen/live-mix'
import { KIT_INSTRUMENTS, SAMPLE_DEVICE_IDS, type WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import { asAudioContext, createMockContext, type MockAudioContext, type MockAudioNode } from '@kieranklaassen/live-mix/testing'

import { standInFor } from '@/agent/testing-engine'
import { Arrangement } from '@/pages/live/arrangement'

import { MASTER_LIMITER } from './arrangement-score'
import { ZONE_INSTRUMENT } from './made-instruments'
import { midiToFrequency } from './midi'
import type { LiveEngine } from './live-engine'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('./take-recorder-processor?worker&url', () => ({ default: '/take-recorder.js' }))

const here = dirname(fileURLToPath(import.meta.url))
let engineModule: WebAssembly.Module
let plateModule: WebAssembly.Module

const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(name, options) as unknown as AudioWorkletNode

beforeAll(async () => {
  engineModule = await WebAssembly.compile(await readFile(join(here, 'engine.wasm')))
  plateModule = await WebAssembly.compile(
    await readFile(join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm')),
  )
})

async function build(document?: ScoreDocument) {
  const { LiveEngine } = await import('./live-engine')
  const ctx = createMockContext({ sampleRate: 48000 })
  const live = await LiveEngine.create(
    asAudioContext(ctx) as AudioContext,
    {
      instrument: { wasm: engineModule, createNode: mockNodeFactory },
      plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
      register: (devices) => standInFor(devices, MASTER_LIMITER),
    },
    document,
  )
  return { ctx, live }
}

/** A registry instrument that needs no module: it says what it is asked to play. */
function register(live: LiveEngine, ctx: MockAudioContext, id: string, log: string[]) {
  const made: { node: ReturnType<MockAudioContext['createGain']>; dispose: ReturnType<typeof vi.fn> }[] = []
  if (live.engine.devices.has(id)) live.engine.devices.unregister(id)
  live.engine.devices.register({
    id,
    name: id,
    kind: 'wasm',
    category: 'instrument',
    version: 1,
    params: { volume: { id: 0, name: 'Volume', min: 0, max: 1, default: 1, taper: 'linear', unit: '' } },
    create: async () => {
      const node = ctx.createGain()
      const dispose = vi.fn()
      made.push({ node, dispose })
      return {
        id,
        input: node as unknown as AudioNode,
        output: node as unknown as AudioNode,
        params: {},
        setParam: () => {},
        getParam: () => 0,
        bypass: false,
        latencySec: 0,
        dispose,
        noteOn: (_noteId: number, frequency: number, gain: number) => log.push(`${id} on ${frequency.toFixed(0)} ${gain.toFixed(2)}`),
        noteOff: () => log.push(`${id} off`),
      } as never
    },
  })
  return made
}

const MIRROR: PatchMaker = { makerId: 'mirror-on-d', params: { mode: 1, level: 1, delay: 0, fold: 0 } }
const hz = (note: number) => midiToFrequency(note).toFixed(0)
const play = (live: LiveEngine, note: number) => live.noteOn(note, midiToFrequency(note), 0.5)

describe('the keys through a note maker', () => {
  it('go straight to the instrument with none, and through it with one', async () => {
    const { ctx, live } = await build()
    const log: string[] = []
    register(live, ctx, 'pad', log)
    await live.setInstrument('pad')
    play(live, 65)
    live.noteOff(65)
    expect(log.splice(0)).toEqual([`pad on ${hz(65)} 0.50`, 'pad off'])

    expect(live.setMaker(MIRROR, 'Notes')).toBe(true)
    expect(live.setMaker({ ...MIRROR }, 'Notes')).toBe(false)
    expect(live.makerPlays).toBe(true)
    play(live, 65)
    expect(log.splice(0).sort()).toEqual([`pad on ${hz(59)} 0.50`, `pad on ${hz(65)} 0.50`])
    live.noteOff(65)
    expect(log.splice(0)).toEqual(['pad off', 'pad off'])

    live.setMaker(null, 'None')
    play(live, 65)
    expect(log.splice(0)).toEqual([`pad on ${hz(65)} 0.50`])
  })

  it('passes a finger on to an instrument that hears it, and to none while a maker writes the notes', async () => {
    const { ctx, live } = await build()
    // The app's own sine hears fingers, and its descriptor says so.
    expect(live.fingers).toBe(true)
    const log: string[] = []
    register(live, ctx, 'pad', log)
    await live.setInstrument('pad')
    expect(live.fingers).toBe(false)
    play(live, 65)
    live.noteFinger(65, 'bend', 1)
    expect(log.splice(0)).toEqual([`pad on ${hz(65)} 0.50`])

    const heard: string[] = []
    register(live, ctx, 'bender', log)
    await live.setInstrument('bender')
    ;(live.synth.device as unknown as { noteFinger: unknown }).noteFinger = (id: number, axis: string, value: number) =>
      heard.push(`${id} ${axis} ${value}`)
    play(live, 65)
    live.noteFinger(65, 'bend', 1)
    expect(live.fingers).toBe(true)
    expect(heard.splice(0)).toEqual(['65 bend 1'])
    live.noteOff(65)
    live.setMaker(MIRROR, 'Notes')
    expect(live.fingers).toBe(false)
    // A finger's own voice brings its key, tuned or not: the maker mirrors the key.
    log.splice(0)
    live.noteOn(1_000_000_001, midiToFrequency(65.1), 0.5, 65)
    live.noteFinger(1_000_000_001, 'bend', 1)
    expect(log.splice(0).sort()).toEqual([`bender on ${hz(59)} 0.50`, `bender on ${hz(65)} 0.50`])
    expect(heard).toEqual([])
  })

  it('follows the piece\'s key, an undo, and a piece that is opened with one', async () => {
    const arrangement = new Arrangement()
    arrangement.setMaker(MIRROR, 'Notes')
    arrangement.setKey({ root: 2, scale: 'major' })
    const { ctx, live } = await build(arrangement.document)
    const log: string[] = []
    register(live, ctx, 'pad', log)
    await live.setInstrument('pad')
    expect(live.maker).toEqual(MIRROR)
    // In D the mirror note is E: G over it, C sharp under.
    play(live, 67)
    expect(log.splice(0).sort()).toEqual([`pad on ${hz(61)} 0.50`, `pad on ${hz(67)} 0.50`].sort())
    live.noteOff(67)
    log.splice(0)
    arrangement.setKey({ root: 0, scale: 'major' })
    play(live, 65)
    expect(log.splice(0).sort()).toEqual([`pad on ${hz(59)} 0.50`, `pad on ${hz(65)} 0.50`].sort())
    live.noteOff(65)
    log.splice(0)
    arrangement.setMaker({ ...MIRROR, bypass: true }, 'Off')
    play(live, 65)
    expect(log.splice(0)).toEqual([`pad on ${hz(65)} 0.50`])
    live.noteOff(65)
    log.splice(0)
    arrangement.undo()
    play(live, 65)
    expect(log.splice(0)).toHaveLength(2)
  })

  it('leaves a kit its keys, and takes up again with the next instrument', async () => {
    const { ctx, live } = await build()
    const log: string[] = []
    register(live, ctx, 'pad', log)
    register(live, ctx, KIT_INSTRUMENTS[0], log)
    live.setMaker(MIRROR, 'Notes')
    await live.setInstrument(KIT_INSTRUMENTS[0])
    expect(live.makerPlays).toBe(false)
    play(live, 65)
    expect(log.splice(0)).toHaveLength(1)
    live.noteOff(65)
    log.splice(0)
    await live.setInstrument('pad')
    expect(live.makerPlays).toBe(true)
    play(live, 65)
    expect(log.splice(0)).toHaveLength(2)
  })

  it('lets a swap of the instrument forget what was down, and a late release stop nothing on the new one', async () => {
    const { ctx, live } = await build()
    const log: string[] = []
    register(live, ctx, 'pad', log)
    register(live, ctx, 'bells', log)
    live.setMaker(MIRROR, 'Notes')
    await live.setInstrument('pad')
    play(live, 65)
    await live.setInstrument('bells')
    log.splice(0)
    live.noteOff(65)
    expect(log.filter((line) => line.startsWith('bells on'))).toEqual([])
    play(live, 65)
    expect(log.filter((line) => line.startsWith('bells on'))).toHaveLength(2)
  })
})

describe('a voice with an instrument of its own', () => {
  const OWN: PatchMaker = { ...MIRROR, parts: { mirror: { deviceId: 'bells' } } }

  it('plays it into the Keys\' strip, keeps it when the instrument is swapped, and lets it go when it is taken back', async () => {
    const { ctx, live } = await build()
    const log: string[] = []
    register(live, ctx, 'pad', log)
    register(live, ctx, 'harp', log)
    const bells = register(live, ctx, 'bells', log)
    await live.setInstrument('pad')
    live.setMaker(OWN, 'Notes')
    await live.whenMakerSettled()
    expect(live.makerPartsLoaded).toEqual(['mirror'])
    const bell = bells.at(-1)!
    const stripInput = () => live.synth.strip.inputGainNode as unknown as MockAudioNode
    live.synth.strip.setLevel(0.5)
    expect(bell.node.isConnectedTo(stripInput())).toBe(true)
    play(live, 65)
    expect(log.splice(0).sort()).toEqual([`bells on ${hz(59)} 0.50`, `pad on ${hz(65)} 0.50`])
    live.noteOff(65)
    log.splice(0)

    await live.setInstrument('harp')
    expect(bell.node.isConnectedTo(stripInput())).toBe(true)
    play(live, 65)
    expect(log.splice(0).sort()).toEqual([`bells on ${hz(59)} 0.50`, `harp on ${hz(65)} 0.50`])
    live.noteOff(65)
    log.splice(0)

    live.setMaker(MIRROR, 'Notes')
    play(live, 65)
    expect(log.splice(0).sort()).toEqual([`harp on ${hz(59)} 0.50`, `harp on ${hz(65)} 0.50`].sort())
    expect(bell.dispose).not.toHaveBeenCalled()
    live.dispose()
    expect(bell.dispose).toHaveBeenCalledTimes(1)
  })

  it('plays the Keys\' instrument where its own does not load, says so once, and keeps it in the piece', async () => {
    const said = vi.spyOn(console, 'warn').mockImplementation(() => {})
    const { ctx, live } = await build()
    const log: string[] = []
    register(live, ctx, 'pad', log)
    await live.setInstrument('pad')
    live.setMaker({ ...MIRROR, parts: { mirror: { deviceId: 'not-here' } } }, 'Notes')
    await live.whenMakerSettled()
    live.setMaker({ ...MIRROR, params: { ...MIRROR.params, level: 0.5 }, parts: { mirror: { deviceId: 'not-here' } } }, 'Level')
    await live.whenMakerSettled()
    expect(said.mock.calls.length).toBe(1)
    said.mockRestore()
    play(live, 65)
    expect(log).toHaveLength(2)
    expect(live.maker?.parts).toEqual({ mirror: { deviceId: 'not-here' } })
  })

  it('refuses a sampler, a kit and a plug-in as a voice', async () => {
    const { playsMakerPart } = await import('./live-engine')
    for (const id of [...SAMPLE_DEVICE_IDS, ZONE_INSTRUMENT, KIT_INSTRUMENTS[0], 'native:vst3-x']) expect(playsMakerPart(id), id).toBe(false)
    expect(playsMakerPart('choir')).toBe(true)
  })
})

describe('a preset', () => {
  const preset = (maker?: PatchMaker) => ({ id: 'p', name: 'P', category: 'pad', description: '', instrument: { deviceId: 'pad' }, effects: [], ...(maker ? { maker } : {}) })

  it('brings its note maker, or takes out the one that is there, in the one undo step', async () => {
    const arrangement = new Arrangement()
    const { ctx, live } = await build(arrangement.document)
    const log: string[] = []
    register(live, ctx, 'pad', log)
    register(live, ctx, 'bells', log)
    const own: PatchMaker = { ...MIRROR, parts: { mirror: { deviceId: 'bells' } } }
    await live.loadPreset(preset({ ...own, key: { root: 5, steps: [0, 2, 4] } }) as never)
    expect(live.maker).toEqual(own)
    await live.whenMakerSettled()
    expect(live.makerPartsLoaded).toEqual(['mirror'])
    await live.loadPreset(preset() as never)
    expect(live.maker).toBeNull()
    arrangement.undo()
    expect(live.maker).toEqual(own)
    arrangement.undo()
    expect(live.maker).toBeNull()
  })

  it('whose voice names an instrument that is not here is refused whole', async () => {
    const { ctx, live } = await build()
    register(live, ctx, 'pad', [])
    await expect(live.loadPreset(preset({ ...MIRROR, parts: { mirror: { deviceId: 'not-here' } } }) as never)).rejects.toThrow()
    expect(live.maker).toBeNull()
  })
})
