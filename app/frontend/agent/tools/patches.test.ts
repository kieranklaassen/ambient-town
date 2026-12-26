// The patch tools: the Presets and Chains lists, saving and deleting made
// ones, and loading and previewing them. Loading needs the audio engine; the
// engine here is the real one over stand-in devices (see testing-engine.ts).

import { afterEach, beforeAll, describe, expect, it } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'

import { CHAINS, PRESETS } from '@/audio/factory'
import { CHAIN_PACKS, loadPackChains, loadPacks, PACKS, packChains, packPresets } from '@/audio/factory-packs'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { SINE_GAIN } from '@/audio/key-gain'
import type { LiveEngine } from '@/audio/live-engine'
import { MADE_LIBRARY_KEY } from '@/pages/live/made-library'

import type { AgentHost } from '../host'
import { MAX_RESULT_CHARS } from '../chat'
import { runTool } from '../run'
import { createTestHost, memoryStorage } from '../testing'
import { createAudioTestHost, registerStandIn, standIn } from '../testing-engine'
import { AUDIO_OFF, PRESET_CATEGORY_IDS } from './shared'

// A tool's result is plain JSON; a test reads into it where it asserts.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Result = Record<string, any>

/** Calls a tool that should work, and hands back its result. */
async function ok(host: AgentHost, name: string, args: unknown = {}): Promise<Result> {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Result
}

/** Calls a tool that should be refused, and hands back what it said. */
async function refused(host: AgentHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused: ${JSON.stringify(outcome.result)}`)
  return outcome.error
}

const RAIN = { id: 7, name: 'Rain', url: '/rain.wav' }
// The tape echo's presets as a refusal lists them: all of them, in the library's order.
const TAPE_ECHO_PRESETS = Object.keys(STOCK_WASM_DEVICES.find((device) => device.id === 'tape-echo')?.presets ?? {})
  .map((name) => `"${name}"`)
  .join(', ')

const WARM_SINE = {
  name: 'Warm sine',
  description: 'A sine with a quiet echo.',
  instrument: { deviceId: 'sine', params: { gain: 0.3 } },
  effects: [{ deviceId: 'tape-echo', preset: 'Short and soft', params: { mix: 0.2 } }],
}

const DUB_WASH = {
  name: 'Dub Wash!',
  description: 'Dark repeats into a plate.',
  effects: [
    { deviceId: 'tape-echo', preset: 'Dub wash' },
    { deviceId: 'plate-reverb', params: { mix: 0.3 }, bypass: true },
  ],
}

const engines: LiveEngine[] = []

/** `seconds` of a quiet tone, for the engine to keep as a decoded sound. */
function tone(seconds: number): PlanarAudio {
  const channel = Float32Array.from({ length: Math.round(seconds * 48_000) }, (_, i) =>
    0.25 * Math.sin((2 * Math.PI * 220 * i) / 48_000),
  )
  return { sampleRate: 48_000, channels: [channel] }
}

/**
 * A host whose audio runs, with stand-ins for the devices the test will put
 * on a channel. Its master starts bare, like the other chains.
 */
async function audioHost(...deviceIds: string[]) {
  return hostWith({ bareMaster: true }, deviceIds)
}

/** The same as a piece starts: with the plate reverb first on its master, and the limiter last. */
async function limitedHost(...deviceIds: string[]) {
  return hostWith({}, deviceIds)
}

async function hostWith(options: { bareMaster?: boolean }, deviceIds: string[]) {
  const made = await createAudioTestHost({ library: [RAIN], ...options })
  engines.push(made.engine)
  for (const deviceId of deviceIds) standIn(made.engine, made.context, deviceId)
  return made
}

afterEach(async () => {
  for (const engine of engines.splice(0)) await engine.close()
})

const ids = (listed: Result): string[] => listed.patches.map((patch: Result) => patch.patchId)

// The packs' presets and their chains are fetched after the page is up; a tool waits for them (run.ts).
beforeAll(async () => {
  await loadPacks()
  await loadPackChains()
})

/** Every factory preset in the order list_patches gives them: the bank's, then each pack's. */
const factoryPresets = () => [...PRESETS, ...packPresets()]

/** Every factory chain in that order: the bank's, then each pack's. */
const factoryChains = () => [...CHAINS, ...packChains()]

/** Reads a whole list, four hundred at a time, the way a caller pages through it. */
async function everyPatch(host: AgentHost, args: Result = {}): Promise<Result> {
  const patches: Result[] = []
  for (;;) {
    const page = await ok(host, 'list_patches', { ...args, limit: 400, offset: patches.length })
    expect(page.offset).toBe(patches.length)
    patches.push(...page.patches)
    if (page.patches.length === 0 || patches.length >= page.total) return { total: page.total, patches }
  }
}

/**
 * A patch as a result says it measured: the numbers are the trial's own
 * (patch-meter.test.ts holds them to what they should be), so here they are
 * checked for being there, and what a test knows of them is given in `known`.
 */
const measuredAs = (known: Record<string, unknown> = {}) => ({
  on: expect.any(String),
  peakDb: expect.any(Number),
  loudestDb: expect.any(Number),
  attackSec: expect.any(Number),
  ringSec: expect.toSatisfy((value) => value === null || typeof value === 'number'),
  brightnessHz: expect.any(Number),
  widthDb: expect.toSatisfy((value) => value === null || typeof value === 'number'),
  problems: [],
  ...known,
})

/** What a preset filed under keys is tried on, as a result says it. */
const KEYS_PHRASE = /^the keys phrase \(\d+ notes, let go by [\d.]+ s\), 12 s$/

/** What a chain's measuring adds: the dry sound it was fed. */
const DRY = {
  levelChangeDb: expect.any(Number),
  brightnessHz: expect.any(Number),
  widthDb: expect.any(Number),
}

async function effectIds(host: AgentHost, channel: string, soundId?: number): Promise<string[]> {
  const read = await ok(host, 'get_channel', { channel, ...(soundId === undefined ? {} : { soundId }) })
  return read.effects.map((effect: Result) => effect.deviceId)
}

describe('list_patches', () => {
  it('lists the factory presets and then the chains, eighty at a time unless told otherwise', async () => {
    const host = createTestHost()
    const listed = await ok(host, 'list_patches')
    expect(listed.total).toBe(factoryPresets().length + factoryChains().length)
    expect(listed.offset).toBe(0)
    expect(listed.patches).toHaveLength(80)
    expect(listed.patches[0]).toEqual({
      patchId: 'sine-concert-hall',
      type: 'preset',
      name: 'Sine in a hall',
      category: 'keys',
      description: 'Plain sine tones, widened a little and set in a concert hall.',
      instrument: 'sine',
      effects: ['chorus', 'hall-reverb'],
    })

    const everything = await everyPatch(host)
    expect(ids(everything)).toEqual([...factoryPresets(), ...factoryChains()].map((patch) => patch.id))
    expect(new Set(ids(everything)).size).toBe(everything.total)
    const few = await ok(host, 'list_patches', { limit: 3 })
    expect(few.total).toBe(everything.total)
    expect(ids(few)).toEqual(PRESETS.slice(0, 3).map((patch) => patch.id))
    expect(await refused(host, 'list_patches', { limit: 0 })).toBe(
      'Those arguments do not fit list_patches: limit expected ≥ 1, got 0.',
    )
  })

  it('narrows the list by type and by category', async () => {
    const host = createTestHost()
    const presets = await everyPatch(host, { type: 'preset' })
    expect(ids(presets)).toEqual(factoryPresets().map((patch) => patch.id))
    expect(presets.patches.every((patch: Result) => patch.type === 'preset' && typeof patch.instrument === 'string')).toBe(true)

    const chains = await everyPatch(host, { type: 'chain' })
    expect(ids(chains)).toEqual(factoryChains().map((patch) => patch.id))
    expect(chains.patches[0]).toEqual({
      patchId: 'long-plate',
      type: 'chain',
      name: 'Long plate',
      category: 'space',
      description: 'A bright steel plate with a long even tail, the plain reverb for anything.',
      effects: ['plate-reverb'],
    })
    expect(chains.patches.every((patch: Result) => patch.type === 'chain' && !('instrument' in patch))).toBe(true)

    expect(ids(await everyPatch(host, { category: 'space' }))).toEqual(
      factoryChains()
        .filter((patch) => patch.category === 'space')
        .map((patch) => patch.id),
    )
    expect(ids(await everyPatch(host, { category: 'keys' }))).toEqual(
      factoryPresets()
        .filter((patch) => patch.category === 'keys')
        .map((patch) => patch.id),
    )
    // "texture" is a category of both lists.
    const textures = await everyPatch(host, { category: 'texture' })
    expect(new Set(textures.patches.map((patch: Result) => patch.type))).toEqual(new Set(['preset', 'chain']))
    expect(ids(await everyPatch(host, { category: 'texture', type: 'chain' }))).toEqual(
      factoryChains()
        .filter((patch) => patch.category === 'texture')
        .map((patch) => patch.id),
    )
    expect(await ok(host, 'list_patches', { category: 'space', type: 'preset' })).toEqual({ total: 0, offset: 0, patches: [] })
    expect(await refused(host, 'list_patches', { type: 'sound' })).toBe(
      'Those arguments do not fit list_patches: type expected one of "preset", "chain", got "sound".',
    )
  })

  it('narrows the list to patches that have every word of the query in their name, description or devices', async () => {
    const host = createTestHost()
    expect(ids(await ok(host, 'list_patches', { query: 'sine concert hall', pack: 'factory' }))).toEqual(['sine-concert-hall'])
    expect(ids(await ok(host, 'list_patches', { query: '  LONG   Plate ', type: 'chain' }))).toContain('long-plate')

    const echoed = await everyPatch(host, { query: 'tape-echo' })
    expect(ids(echoed)).toEqual(
      [...factoryPresets(), ...factoryChains()]
        .filter((patch) =>
          `${patch.name} ${patch.description} ${patch.instrument?.deviceId ?? ''} ${patch.effects.map((effect) => effect.deviceId).join(' ')}`
            .toLowerCase()
            .includes('tape-echo'),
        )
        .map((patch) => patch.id),
    )
    expect(ids(echoed)).toEqual(expect.arrayContaining(['sine-three-heads', 'tape-echo-wash', 'three-head-echo']))
    expect(await ok(host, 'list_patches', { query: 'sine theremin' })).toEqual({ total: 0, offset: 0, patches: [] })
  })

  it('lists made patches before the factory ones of their type, marked as made', async () => {
    const host = createTestHost()
    await ok(host, 'save_preset', WARM_SINE)
    await ok(host, 'save_chain', DUB_WASH)

    const everything = await everyPatch(host)
    expect(everything.total).toBe(factoryPresets().length + factoryChains().length + 2)
    expect(ids(everything)[0]).toBe('made-warm-sine')
    expect(ids(everything)[factoryPresets().length + 1]).toBe('made-dub-wash')

    expect((await ok(host, 'list_patches', { made: true })).patches).toEqual([
      {
        patchId: 'made-warm-sine',
        type: 'preset',
        name: 'Warm sine',
        category: 'pad',
        description: 'A sine with a quiet echo.',
        instrument: 'sine',
        effects: ['tape-echo'],
        made: true,
      },
      {
        patchId: 'made-dub-wash',
        type: 'chain',
        name: 'Dub Wash!',
        category: 'space',
        description: 'Dark repeats into a plate.',
        effects: ['tape-echo', 'plate-reverb'],
        made: true,
      },
    ])
    const factory = await everyPatch(host, { made: false })
    expect(factory.total).toBe(factoryPresets().length + factoryChains().length)
    expect(factory.patches.some((patch: Result) => patch.made)).toBe(false)
    expect(ids(await ok(host, 'list_patches', { made: true, type: 'chain' }))).toEqual(['made-dub-wash'])
    expect(ids(await ok(host, 'list_patches', { query: 'sine quiet echo', made: true }))).toEqual(['made-warm-sine'])
  })

  it('narrows the presets to one pack, to the ones in no pack, and to one instrument', async () => {
    const host = createTestHost()
    await ok(host, 'save_preset', WARM_SINE)
    const pack = PACKS[0]
    const own = packPresets().filter((preset) => preset.pack === pack.id)
    expect(own).toHaveLength(pack.count)

    const listed = await everyPatch(host, { pack: pack.id, type: 'preset' })
    expect(ids(listed)).toEqual(own.map((preset) => preset.id))
    expect(listed.patches.every((patch: Result) => patch.type === 'preset' && patch.pack === pack.id)).toBe(true)

    // The presets of no pack: the bank's own, without the made ones.
    const bank = await everyPatch(host, { pack: 'factory', type: 'preset' })
    expect(ids(bank)).toEqual(PRESETS.map((patch) => patch.id))
    expect(bank.patches.some((patch: Result) => 'pack' in patch)).toBe(false)

    const instrument = own[0].instrument.deviceId
    expect(ids(await everyPatch(host, { pack: pack.id, instrument }))).toEqual(
      own.filter((preset) => preset.instrument.deviceId === instrument).map((preset) => preset.id),
    )
    expect(ids(await everyPatch(host, { instrument: 'sine' }))).toEqual([
      'made-warm-sine',
      ...factoryPresets()
        .filter((preset) => preset.instrument.deviceId === 'sine')
        .map((preset) => preset.id),
    ])
    expect(await ok(host, 'list_patches', { instrument: 'tape-echo' })).toEqual({ total: 0, offset: 0, patches: [] })
    expect(await refused(host, 'list_patches', { pack: 'no-such-pack' })).toBe(
      'There is no pack "no-such-pack". Call list_packs for the ids there are.',
    )
  })

  it('reads on from an offset, and past the end gives nothing', async () => {
    const host = createTestHost()
    const pack = PACKS[0]
    const own = packPresets().filter((preset) => preset.pack === pack.id)
    const page = await ok(host, 'list_patches', { pack: pack.id, type: 'preset', limit: 10, offset: 95 })
    expect(page.total).toBe(own.length)
    expect(page.offset).toBe(95)
    expect(ids(page)).toEqual(own.slice(95, 105).map((preset) => preset.id))
    expect(await ok(host, 'list_patches', { pack: pack.id, type: 'preset', offset: 500 })).toEqual({ total: own.length, offset: 500, patches: [] })
    expect(await refused(host, 'list_patches', { offset: -1 })).toBe(
      'Those arguments do not fit list_patches: offset expected ≥ 0, got -1.',
    )
  })

  it('narrows the chains to one pack and to the ones in no pack, and reads a pack\'s chains on from an offset', async () => {
    const host = createTestHost()
    await ok(host, 'save_chain', DUB_WASH)
    // The first pack that has chains: which packs have them, and how many, is the library's to change.
    const pack = CHAIN_PACKS[0]
    const own = packChains().filter((chain) => chain.pack === pack.id)
    expect(own).toHaveLength(pack.chains)

    const listed = await everyPatch(host, { pack: pack.id, type: 'chain' })
    expect(ids(listed)).toEqual(own.map((chain) => chain.id))
    expect(listed.patches.every((patch: Result) => patch.type === 'chain' && patch.pack === pack.id && !('instrument' in patch))).toBe(true)
    expect(listed.patches[0]).toEqual({
      patchId: own[0].id,
      type: 'chain',
      name: own[0].name,
      category: own[0].category,
      description: own[0].description,
      effects: own[0].effects.map((effect) => effect.deviceId),
      pack: pack.id,
    })

    // A pack with no type is its presets and then its chains.
    const presets = packPresets().filter((preset) => preset.pack === pack.id)
    expect(ids(await everyPatch(host, { pack: pack.id }))).toEqual([...presets, ...own].map((patch) => patch.id))

    // The chains of no pack: the bank's own, without the made ones.
    const bank = await everyPatch(host, { pack: 'factory', type: 'chain' })
    expect(ids(bank)).toEqual(CHAINS.map((chain) => chain.id))
    expect(bank.patches.some((patch: Result) => 'pack' in patch)).toBe(false)
    expect(ids(await everyPatch(host, { pack: 'factory' }))).toEqual([...PRESETS, ...CHAINS].map((patch) => patch.id))

    const category = own[0].category
    expect(ids(await everyPatch(host, { pack: pack.id, type: 'chain', category }))).toEqual(
      own.filter((chain) => chain.category === category).map((chain) => chain.id),
    )
    expect(ids(await everyPatch(host, { pack: pack.id, query: own[0].name }))).toContain(own[0].id)

    const from = Math.max(0, own.length - 5)
    const page = await ok(host, 'list_patches', { pack: pack.id, type: 'chain', limit: 10, offset: from })
    expect(page).toMatchObject({ total: own.length, offset: from })
    expect(ids(page)).toEqual(own.slice(from).map((chain) => chain.id))

    // A pack that has no chains, where the library has one, has presets and none of these.
    const without = PACKS.find((one) => one.chains === 0)
    if (without) expect(await ok(host, 'list_patches', { pack: without.id, type: 'chain' })).toEqual({ total: 0, offset: 0, patches: [] })
  })
})

describe('list_packs', () => {
  it('lists every pack with what it is and how many presets, sounds and chains it holds, and the factory ones beside them', async () => {
    const listed = await ok(createTestHost(), 'list_packs', { limit: 200 })
    expect(listed.total).toBe(PACKS.length)
    expect(listed.packs).toEqual(
      PACKS.map((pack) => ({
        pack: pack.id,
        name: pack.name,
        shelf: pack.shelf,
        description: pack.description,
        presets: pack.count,
        ...(pack.instrument && { instrument: pack.instrument, directions: Object.fromEntries(pack.directions!.map(({ name, count }) => [name, count])) }),
        sounds: pack.sounds,
        chains: pack.chains,
      })),
    )
    expect(listed.factory).toEqual({ pack: 'factory', name: 'Factory', presets: PRESETS.length, sounds: FACTORY_SAMPLES.length, chains: CHAINS.length })
    expect(listed.packs.reduce((sum: number, pack: Result) => sum + pack.presets, 0)).toBe(packPresets().length)
    expect(listed.packs.reduce((sum: number, pack: Result) => sum + pack.chains, 0)).toBe(packChains().length)
    // The packs with chains are the ones list_patches has chains for.
    expect(listed.packs.filter((pack: Result) => pack.chains > 0).map((pack: Result) => pack.pack)).toEqual(CHAIN_PACKS.map((pack) => pack.id))
  })

  it('narrows to a shelf or to words, and pages', async () => {
    const host = createTestHost()
    const shelf = await ok(host, 'list_packs', { shelf: 'scenes', limit: 3, offset: 1 })
    const scenes = PACKS.filter((pack) => pack.shelf === 'scenes')
    expect(shelf.total).toBe(scenes.length)
    expect(shelf.packs.map((pack: Result) => pack.pack)).toEqual(scenes.slice(1, 4).map((pack) => pack.id))
    const word = await ok(host, 'list_packs', { query: 'PIANO desert' })
    expect(word).toMatchObject({ total: 0, packs: [] })
    const one = await ok(host, 'list_packs', { query: PACKS[0].name })
    expect(one.packs.map((pack: Result) => pack.pack)).toContain(PACKS[0].id)
    // With nothing asked the answer is a page of them and not all.
    expect((await ok(host, 'list_packs', {})).packs.length).toBe(Math.min(60, PACKS.length))
  })

  it('finds an instrument\u2019s own pack by the instrument or by a direction, and reads one direction of it', async () => {
    const host = createTestHost()
    const own = PACKS.find((pack) => pack.instrument)!
    const direction = own.directions![3]
    const byInstrument = await ok(host, 'list_packs', { instrument: own.instrument })
    expect(byInstrument.packs.map((pack: Result) => pack.pack)).toEqual([own.id])
    const byDirection = await ok(host, 'list_packs', { query: direction.name.toUpperCase() })
    expect(byDirection.packs.map((pack: Result) => pack.pack)).toContain(own.id)
    expect((await ok(host, 'list_packs', { instrument: 'felt-piano' })).total).toBe(0)

    const read = await ok(host, 'list_patches', { pack: own.id, direction: direction.name.toLowerCase(), limit: 100 })
    expect(read.total).toBe(direction.count)
    for (const patch of read.patches) expect(patch).toMatchObject({ pack: own.id, direction: direction.name, instrument: own.instrument })
    // A direction the pack does not have is refused, with the ones it has.
    expect(await refused(host, 'list_patches', { pack: own.id, direction: 'no such thing' })).toContain(own.directions![0].name)
    expect(await refused(host, 'list_patches', { pack: PACKS[0].id, direction: direction.name })).toContain('list_packs')
    // A whole pack is more than one answer holds: what comes is whole rows, and says where the rest is.
    const start = await ok(host, 'list_patches', { pack: own.id, limit: 400 })
    expect(JSON.stringify(start).length).toBeLessThan(MAX_RESULT_CHARS)
    expect(start.patches.length).toBeLessThan(400)
    expect(start.next).toBe(start.patches.length)
    const rest = await ok(host, 'list_patches', { pack: own.id, limit: 400, offset: start.next })
    expect(rest.patches[0].patchId).toBe(packPresets().filter((preset) => preset.pack === own.id)[start.next].id)
    const last = await ok(host, 'list_patches', { pack: own.id, limit: 400, offset: own.count - 1 })
    expect(last.next).toBeUndefined()
  })

  it('loads a pack preset like any other', async () => {
    const preset = packPresets()[0]
    const read = await ok(createTestHost(), 'get_patch', { patchId: preset.id })
    expect(read.patchId).toBe(preset.id)
    expect(read.type).toBe('preset')
    expect(read.instrument.deviceId).toBe(preset.instrument.deviceId)
  })

  it('reads a pack chain in full like any other, and keeps its id from a made one', async () => {
    const host = createTestHost()
    const chain = packChains()[0]
    expect(await ok(host, 'get_patch', { patchId: chain.id })).toEqual({
      patchId: chain.id,
      type: 'chain',
      name: chain.name,
      category: chain.category,
      description: chain.description,
      pack: chain.pack,
      instrument: null,
      effects: chain.effects,
    })
    // It is a factory chain: not one to save over, to delete, or to load as a preset.
    expect(await refused(host, 'save_chain', { ...DUB_WASH, id: chain.id })).toBe(
      `"${chain.id}" is a factory chain and cannot be changed. Leave id out to save yours as a new one.`,
    )
    expect(await refused(host, 'delete_patch', { patchId: chain.id })).toBe(`"${chain.name}" is a factory chain and cannot be deleted.`)
  })
})

describe('get_patch', () => {
  it('gives a preset in full: the instrument and every effect as it is loaded', async () => {
    expect(await ok(createTestHost(), 'get_patch', { patchId: 'sine-halo' })).toEqual({
      patchId: 'sine-halo',
      type: 'preset',
      name: 'Sine halo',
      category: 'pad',
      description: 'Held sines under a reverb that climbs an octave with every pass.',
      instrument: { deviceId: 'sine', params: { gain: 0.2 } },
      effects: [
        { deviceId: 'shimmer', preset: 'Rising choir', params: { mix: 0.45, decay: 10 } },
        { deviceId: 'stereo-widener', preset: 'Wide' },
      ],
    })
  })

  it('gives a chain in full, with no instrument', async () => {
    expect(await ok(createTestHost(), 'get_patch', { patchId: 'tape-echo-wash' })).toEqual({
      patchId: 'tape-echo-wash',
      type: 'chain',
      name: 'Tape echo wash',
      category: 'echo',
      description: 'Dotted tape repeats that darken as they pile up, left to blur in a hall.',
      instrument: null,
      effects: [
        { deviceId: 'tape-echo', preset: 'Dub wash', params: { feedback: 0.72, mix: 0.4 } },
        { deviceId: 'fdn-reverb', preset: 'Hall', params: { mix: 0.3 } },
      ],
    })
  })

  it('gives a made patch as it was saved, ready to copy into another call', async () => {
    const host = createTestHost()
    await ok(host, 'save_preset', WARM_SINE)
    await ok(host, 'save_chain', DUB_WASH)
    const preset = await ok(host, 'get_patch', { patchId: 'made-warm-sine' })
    expect(preset).toMatchObject({ type: 'preset', made: true, instrument: WARM_SINE.instrument, effects: WARM_SINE.effects })
    const chain = await ok(host, 'get_patch', { patchId: 'made-dub-wash' })
    expect(chain).toMatchObject({ type: 'chain', made: true, instrument: null, effects: DUB_WASH.effects })

    // What it gives back is what create_sound takes.
    const made = await ok(host, 'create_sound', {
      name: 'From the preset',
      durationSec: 1,
      instrument: preset.instrument,
      effects: preset.effects,
      notes: [{ note: 60, atSec: 0, durSec: 0.5 }],
    })
    expect(made.source).toBe('made')
  })

  it('refuses an id there is no patch for', async () => {
    const host = createTestHost()
    expect(await refused(host, 'get_patch', { patchId: 'made-nothing' })).toBe(
      'There is no preset or chain "made-nothing". Call list_patches for the ids there are.',
    )
    expect(await refused(host, 'get_patch')).toBe('Those arguments do not fit get_patch: patchId is required.')
  })
})

describe('save_preset', () => {
  it('keeps a described preset with the made ones and turns the browser to them', async () => {
    const storage = memoryStorage()
    const host = createTestHost({ storage })
    expect(await ok(host, 'save_preset', { ...WARM_SINE, category: 'keys' })).toEqual({
      patchId: 'made-warm-sine',
      type: 'preset',
      name: 'Warm sine',
      category: 'keys',
      description: 'A sine with a quiet echo.',
      instrument: 'sine',
      effects: ['tape-echo'],
      made: true,
      where: 'Browser, Presets, Made',
      // It cannot be heard by who saved it, so it comes back measured: the sine in mono, an echo after it.
      measured: measuredAs({ on: expect.stringMatching(KEYS_PHRASE) }),
    })
    expect(host.page.browser.mode).toBe('presets')
    expect(host.made.preset('made-warm-sine')).toEqual({
      id: 'made-warm-sine',
      name: 'Warm sine',
      category: 'keys',
      description: 'A sine with a quiet echo.',
      instrument: WARM_SINE.instrument,
      effects: WARM_SINE.effects,
    })
    expect(JSON.parse(storage.data.get(MADE_LIBRARY_KEY)!).presets).toHaveLength(1)
    expect((await ok(host, 'get_state')).made).toEqual({ sounds: 0, presets: 1, chains: 0 })
  })

  it('files a preset under "pad" with no description and no effects unless told', async () => {
    const host = createTestHost()
    const saved = await ok(host, 'save_preset', { name: 'Bare', instrument: { deviceId: 'string-machine' } })
    expect(saved).toMatchObject({ patchId: 'made-bare', category: 'pad', description: '', instrument: 'string-machine', effects: [] })
    expect(await refused(host, 'save_preset', { ...WARM_SINE, category: 'space' })).toBe(
      `Those arguments do not fit save_preset: category expected one of ${PRESET_CATEGORY_IDS.map((id) => `"${id}"`).join(', ')}, got "space".`,
    )
  })

  it('gives a second preset of the same name an id of its own', async () => {
    const host = createTestHost()
    expect((await ok(host, 'save_preset', WARM_SINE)).patchId).toBe('made-warm-sine')
    expect((await ok(host, 'save_preset', WARM_SINE)).patchId).toBe('made-warm-sine-2')
    expect((await ok(host, 'save_preset', { ...WARM_SINE, name: '  WARM   sine?' })).patchId).toBe('made-warm-sine-3')
    expect(ids(await ok(host, 'list_patches', { made: true }))).toHaveLength(3)
  })

  it('gives two patches of one name saved at once an id each', async () => {
    const host = createTestHost()
    const saved = await Promise.all([
      ok(host, 'save_preset', WARM_SINE),
      ok(host, 'save_preset', { ...WARM_SINE, description: 'The second of the two.' }),
      ok(host, 'save_chain', { ...DUB_WASH, name: 'Warm sine' }),
    ])
    // Each was tried while the others were, and none has taken another's place or its id. Which trial ends first,
    // and so which of the three has the name's own id, is not for this test to say.
    const [first, second, chain] = saved.map((patch) => patch.patchId)
    expect([first, second, chain].sort()).toEqual(['made-warm-sine', 'made-warm-sine-2', 'made-warm-sine-3'])
    expect(host.made.preset(first)?.description).toBe('A sine with a quiet echo.')
    expect(host.made.preset(second)?.description).toBe('The second of the two.')
    expect(host.made.snapshot.presets).toHaveLength(2)
    expect(host.made.snapshot.chains.map((patch) => patch.id)).toEqual([chain])
    // Deleting one leaves the others.
    await ok(host, 'delete_patch', { patchId: first })
    expect(ids(await ok(host, 'list_patches', { made: true })).sort()).toEqual([second, chain].sort())
  })

  it('replaces a made preset when given its id, and keeps its category unless told', async () => {
    const host = createTestHost()
    await ok(host, 'save_preset', { ...WARM_SINE, category: 'drone' })
    const replaced = await ok(host, 'save_preset', {
      id: 'made-warm-sine',
      name: 'Warmer sine',
      description: 'Now with a hall.',
      instrument: { deviceId: 'sine', params: { gain: 0.4 } },
      effects: [{ deviceId: 'hall-reverb', preset: 'Hall' }],
    })
    expect(replaced).toMatchObject({
      patchId: 'made-warm-sine',
      name: 'Warmer sine',
      category: 'drone',
      description: 'Now with a hall.',
      effects: ['hall-reverb'],
    })
    expect(ids(await ok(host, 'list_patches', { made: true }))).toEqual(['made-warm-sine'])
    expect((await ok(host, 'get_patch', { patchId: 'made-warm-sine' })).instrument).toEqual({
      deviceId: 'sine',
      params: { gain: 0.4 },
    })
    // What a replacement does not say again stays: the description as well as the category.
    const { description: _unsaid, ...unsaid } = WARM_SINE
    expect(await ok(host, 'save_preset', { ...unsaid, id: 'made-warm-sine', category: 'bell' })).toMatchObject({
      category: 'bell',
      description: 'Now with a hall.',
    })
  })

  it('refuses to replace what is not a made preset', async () => {
    const host = createTestHost()
    await ok(host, 'save_chain', DUB_WASH)
    expect(await refused(host, 'save_preset', { ...WARM_SINE, id: 'made-nothing' })).toBe(
      'There is no preset "made-nothing" to replace. Leave id out to save a new one.',
    )
    expect(await refused(host, 'save_preset', { ...WARM_SINE, id: 'sine-halo' })).toBe(
      '"sine-halo" is a factory preset and cannot be changed. Leave id out to save yours as a new one.',
    )
    expect(await refused(host, 'save_preset', { ...WARM_SINE, id: 'made-dub-wash' })).toBe(
      '"made-dub-wash" is a chain, not a preset.',
    )
    expect(host.made.snapshot.presets).toEqual([])
    expect(host.made.chain('made-dub-wash')?.effects).toEqual(DUB_WASH.effects)
  })

  it('refuses a preset that would not load, and keeps nothing', async () => {
    const host = createTestHost()
    expect(await refused(host, 'save_preset', { name: 'Echo', instrument: { deviceId: 'tape-echo' } })).toBe(
      '"tape-echo" is an effect. A preset needs an instrument; an effects-only patch is saved with save_chain.',
    )
    expect(await refused(host, 'save_preset', { name: 'Lost', instrument: { deviceId: 'theremin' } })).toBe(
      'There is no device "theremin". Call list_devices for the ids there are.',
    )
    expect(
      await refused(host, 'save_preset', {
        name: 'Loud',
        instrument: { deviceId: 'sine', params: { gain: 7 } },
        effects: [{ deviceId: 'sine' }, { deviceId: 'tape-echo', preset: 'Four heads' }],
      }),
    ).toBe(
      'The patch will not load: instrument.params.gain 7 is outside 0..2; ' +
        'effects[0].deviceId "sine" is an instrument, not an effect; ' +
        `effects[1].preset "tape-echo" has no preset "Four heads"; it has ${TAPE_ECHO_PRESETS}. ` +
        "See get_device for a device's parameters and presets.",
    )
    expect(await refused(host, 'save_preset', { instrument: { deviceId: 'sine' } })).toBe(
      'Those arguments do not fit save_preset: name is required.',
    )
    expect(await refused(host, 'save_preset', { name: '', instrument: { deviceId: 'sine' } })).toBe(
      'Those arguments do not fit save_preset: name expected at least 1 characters.',
    )
    expect(host.made.snapshot.presets).toEqual([])
    expect(host.page.browser.mode).toBe('samples')
  })

  it('refuses a name of spaces alone, which would be a row with nothing on it', async () => {
    const host = createTestHost()
    const blank = 'A name of spaces alone would leave its row blank: give it a name.'
    expect(await refused(host, 'save_preset', { name: '   ', instrument: { deviceId: 'sine' } })).toBe(blank)
    expect(await refused(host, 'save_chain', { name: ' \t ', effects: [{ deviceId: 'tape-echo' }] })).toBe(blank)
    expect(host.made.snapshot.presets).toEqual([])
    expect(host.made.snapshot.chains).toEqual([])
  })

  it('cannot capture the instrument channel before audio has started', async () => {
    const host = createTestHost()
    expect(await refused(host, 'save_preset', { name: 'As it stands' })).toBe(AUDIO_OFF)
    expect(host.made.snapshot.presets).toEqual([])
  })
})

describe('save_chain', () => {
  it('keeps a described chain with the made ones and turns the browser to them', async () => {
    const storage = memoryStorage()
    const host = createTestHost({ storage })
    expect(await ok(host, 'save_chain', { ...DUB_WASH, category: 'echo' })).toEqual({
      patchId: 'made-dub-wash',
      type: 'chain',
      name: 'Dub Wash!',
      category: 'echo',
      description: 'Dark repeats into a plate.',
      effects: ['tape-echo', 'plate-reverb'],
      made: true,
      where: 'Browser, Chains, Made',
      // Its repeats are still going where the trial ends, six seconds after the piano stopped.
      measured: measuredAs({
        on: 'a dry electric piano for 6 s, then left to ring to 12 s',
        ringSec: null,
        ringsLongerThanSec: 6,
        dry: DRY,
      }),
    })
    expect(host.page.browser.mode).toBe('chains')
    expect(host.made.chain('made-dub-wash')).toEqual({
      id: 'made-dub-wash',
      name: 'Dub Wash!',
      category: 'echo',
      description: 'Dark repeats into a plate.',
      effects: DUB_WASH.effects,
    })
    expect(JSON.parse(storage.data.get(MADE_LIBRARY_KEY)!).chains).toHaveLength(1)
    expect((await ok(host, 'get_state')).made).toEqual({ sounds: 0, presets: 0, chains: 1 })
  })

  it('files a chain under "space" unless told, and keeps the category of one it replaces', async () => {
    const host = createTestHost()
    expect((await ok(host, 'save_chain', DUB_WASH)).category).toBe('space')
    expect((await ok(host, 'save_chain', { ...DUB_WASH, category: 'tape' })).patchId).toBe('made-dub-wash-2')

    const replaced = await ok(host, 'save_chain', {
      id: 'made-dub-wash-2',
      name: 'Plate only',
      effects: [{ deviceId: 'plate-reverb', preset: 'Long plate' }],
    })
    expect(replaced).toMatchObject({ patchId: 'made-dub-wash-2', name: 'Plate only', category: 'tape', effects: ['plate-reverb'] })
    expect(replaced.description).toBe(DUB_WASH.description)
    expect(ids(await ok(host, 'list_patches', { made: true }))).toEqual(['made-dub-wash', 'made-dub-wash-2'])
    expect(await refused(host, 'save_chain', { ...DUB_WASH, category: 'pad' })).toBe(
      'Those arguments do not fit save_chain: category expected one of "space", "echo", "tape", "motion", "texture", "pitch", "master", got "pad".',
    )
  })

  it('refuses to replace what is not a made chain', async () => {
    const host = createTestHost()
    await ok(host, 'save_preset', WARM_SINE)
    expect(await refused(host, 'save_chain', { ...DUB_WASH, id: 'made-nothing' })).toBe(
      'There is no chain "made-nothing" to replace. Leave id out to save a new one.',
    )
    expect(await refused(host, 'save_chain', { ...DUB_WASH, id: 'long-plate' })).toBe(
      '"long-plate" is a factory chain and cannot be changed. Leave id out to save yours as a new one.',
    )
    expect(await refused(host, 'save_chain', { ...DUB_WASH, id: 'made-warm-sine' })).toBe(
      '"made-warm-sine" is a preset, not a chain.',
    )
    expect(host.made.snapshot.chains).toEqual([])
  })

  it('refuses a chain that would not load, or that names no effects', async () => {
    const host = createTestHost()
    expect(await refused(host, 'save_chain', { name: 'Nothing' })).toBe(
      'Give effects, or a channel to capture the effects from.',
    )
    expect(await refused(host, 'save_chain', { name: 'Nothing', effects: [] })).toBe(
      'Those arguments do not fit save_chain: effects expected at least 1 items.',
    )
    expect(
      await refused(host, 'save_chain', {
        name: 'Broken',
        effects: [{ deviceId: 'string-machine' }, { deviceId: 'tape-echo', params: { mix: 2 } }, { deviceId: 'gone' }],
      }),
    ).toBe(
      'The patch will not load: effects[0].deviceId "string-machine" is an instrument, not an effect; ' +
        'effects[1].params.mix 2 is outside 0..1; ' +
        'effects[2].deviceId there is no device "gone". ' +
        "See get_device for a device's parameters and presets.",
    )
    expect(await refused(host, 'save_chain', { name: 'Typed', effects: [{ deviceId: 'tape-echo', params: { mix: 'half' } }] })).toBe(
      'Those arguments do not fit save_chain: effects[0].params.mix expected number, got string.',
    )
    expect(host.made.snapshot.chains).toEqual([])
  })

  it('cannot capture a channel before audio has started', async () => {
    const host = createTestHost()
    expect(await refused(host, 'save_chain', { name: 'As it stands', channel: 'master' })).toBe(AUDIO_OFF)
    expect(host.made.snapshot.chains).toEqual([])
  })
})

describe('delete_patch', () => {
  it('removes a made preset or chain, once', async () => {
    const host = createTestHost()
    await ok(host, 'save_preset', WARM_SINE)
    await ok(host, 'save_chain', DUB_WASH)

    expect(await ok(host, 'delete_patch', { patchId: 'made-warm-sine' })).toEqual({ deleted: 'Warm sine' })
    expect(ids(await ok(host, 'list_patches', { made: true }))).toEqual(['made-dub-wash'])
    expect(await refused(host, 'delete_patch', { patchId: 'made-warm-sine' })).toBe(
      'There is no preset or chain "made-warm-sine". Call list_patches for the ids there are.',
    )
    expect(await ok(host, 'delete_patch', { patchId: 'made-dub-wash' })).toEqual({ deleted: 'Dub Wash!' })
    expect((await ok(host, 'list_patches', { made: true })).total).toBe(0)
    expect((await ok(host, 'get_state')).made).toEqual({ sounds: 0, presets: 0, chains: 0 })
    // The id is free again.
    expect((await ok(host, 'save_preset', WARM_SINE)).patchId).toBe('made-warm-sine')
  })

  it('leaves a made preset or chain deleted while its replacement was being tried deleted', async () => {
    const host = createTestHost()
    await ok(host, 'save_preset', WARM_SINE)
    await ok(host, 'save_chain', DUB_WASH)
    for (const [tool, id, replacement] of [
      ['save_preset', 'made-warm-sine', WARM_SINE],
      ['save_chain', 'made-dub-wash', DUB_WASH],
    ] as const) {
      // The trial of the replacement is held until the row's × has taken the patch away.
      let trying!: () => void
      const reached = new Promise<void>((resolve) => (trying = resolve))
      let release!: () => void
      const held = new Promise<void>((resolve) => (release = resolve))
      host.renderTrial = () => {
        trying()
        return held.then(() => tone(1))
      }
      const saving = runTool(host, tool, { ...replacement, id, name: 'Another' }, 'script')
      await reached
      host.made.removePatch(id)
      release()

      const outcome = await saving
      expect(ids(await ok(host, 'list_patches', { made: true }))).not.toContain(id)
      expect(outcome.ok ? 'kept' : outcome.error).toContain('was deleted while its replacement was tried, so nothing was kept.')
    }
    expect((await ok(host, 'list_patches', { made: true })).total).toBe(0)
  })

  it('refuses the factory ones', async () => {
    const host = createTestHost()
    expect(await refused(host, 'delete_patch', { patchId: 'sine-halo' })).toBe(
      '"Sine halo" is a factory preset and cannot be deleted.',
    )
    expect(await refused(host, 'delete_patch', { patchId: 'long-plate' })).toBe(
      '"Long plate" is a factory chain and cannot be deleted.',
    )
    expect((await ok(host, 'list_patches')).total).toBe(factoryPresets().length + factoryChains().length)
  })
})

describe('loading and previewing before audio has started', () => {
  it.each([
    ['load_preset', { patchId: 'sine-halo' }],
    ['load_chain', { patchId: 'long-plate', channel: 'master' }],
    ['add_chain', { patchId: 'long-plate', channel: 'master' }],
    ['audition_patch', { patchId: 'long-plate' }],
  ])('%s says the engine is not there yet', async (name, args) => {
    const host = createTestHost()
    expect(await refused(host, name, args)).toBe(AUDIO_OFF)
    expect(host.page.previewingId).toBeNull()
  })

  it('still checks the arguments first', async () => {
    const host = createTestHost()
    expect(await refused(host, 'load_chain', { patchId: 'long-plate' })).toBe(
      'Those arguments do not fit load_chain: channel is required.',
    )
    expect(await refused(host, 'load_chain', { patchId: 'long-plate', channel: 'reverb' })).toBe(
      'Those arguments do not fit load_chain: channel expected one of "instrument", "sound", "input", "master", got "reverb".',
    )
    expect(await refused(host, 'load_preset')).toBe('Those arguments do not fit load_preset: patchId is required.')
  })
})

describe('load_chain', () => {
  it('loads a chain of a pack by its id, as it loads one of the bank', async () => {
    const chain = packChains()[0]
    const deviceIds = chain.effects.map((effect) => effect.deviceId)
    const { host } = await audioHost(...deviceIds)
    expect(await ok(host, 'load_chain', { patchId: chain.id, channel: 'master' })).toEqual({
      loaded: chain.name,
      channel: 'master',
      effects: deviceIds,
    })
    expect(await effectIds(host, 'master')).toEqual(deviceIds)
    // One undo step, like any load.
    expect(await ok(host, 'undo')).toMatchObject({ undone: 1, canUndo: false })
    expect(await effectIds(host, 'master')).toEqual([])
    // The star and the preview go by the same id.
    expect((await ok(host, 'audition_patch', { patchId: chain.id })).previewing).toBe(chain.name)
    await ok(host, 'set_starred', { key: `chain:${chain.id}`, on: true })
    expect((await ok(host, 'get_picks')).starred).toContain(`chain:${chain.id}`)
    expect(await refused(host, 'load_preset', { patchId: chain.id })).toBe(`"${chain.id}" is an effect chain: load it with load_chain.`)
  })

  it('puts a chain on the master in place of the effects there, each load one undo step', async () => {
    const { host } = await audioHost('plate-reverb', 'tape-echo', 'fdn-reverb')
    expect(await ok(host, 'load_chain', { patchId: 'long-plate', channel: 'master' })).toEqual({
      loaded: 'Long plate',
      channel: 'master',
      effects: ['plate-reverb'],
    })
    const plate = (await ok(host, 'get_device', { deviceId: 'plate-reverb' })).presets['Long plate']
    expect((await ok(host, 'get_channel', { channel: 'master' })).effects).toMatchObject([
      { index: 0, deviceId: 'plate-reverb', bypass: false, params: plate },
    ])

    expect(await ok(host, 'load_chain', { patchId: 'tape-echo-wash', channel: 'master' })).toEqual({
      loaded: 'Tape echo wash',
      channel: 'master',
      effects: ['tape-echo', 'fdn-reverb'],
    })
    const wash = await ok(host, 'get_channel', { channel: 'master' })
    expect(wash.effects[0].params).toMatchObject({ feedback: 0.72, mix: 0.4 })
    expect(wash.effects[1].params.mix).toBe(0.3)

    expect(await ok(host, 'undo')).toMatchObject({ undone: 1, canUndo: true, canRedo: true })
    expect(await effectIds(host, 'master')).toEqual(['plate-reverb'])
    expect(await ok(host, 'undo')).toMatchObject({ undone: 1, canUndo: false })
    expect(await effectIds(host, 'master')).toEqual([])
    await ok(host, 'redo')
    expect(await effectIds(host, 'master')).toEqual(['plate-reverb'])
  })

  it('leaves the limiter a piece starts with last on the master, after the chain, load after load', async () => {
    const { host } = await limitedHost('plate-reverb', 'tape-echo', 'fdn-reverb')
    expect(await effectIds(host, 'master')).toEqual(['plate-reverb', 'ambient-limiter'])
    // The chain goes behind the plate the piece starts with, which is first, and in front of the limiter.
    expect(await ok(host, 'load_chain', { patchId: 'long-plate', channel: 'master' })).toEqual({
      loaded: 'Long plate',
      channel: 'master',
      effects: ['plate-reverb', 'plate-reverb', 'ambient-limiter'],
    })
    await ok(host, 'load_chain', { patchId: 'tape-echo-wash', channel: 'master' })
    expect(await effectIds(host, 'master')).toEqual(['plate-reverb', 'tape-echo', 'fdn-reverb', 'ambient-limiter'])
    // Switched off, it stays off through a load.
    await ok(host, 'set_strip_tools', { channel: 'master', limit: false })
    await ok(host, 'load_chain', { patchId: 'long-plate', channel: 'master' })
    expect((await ok(host, 'get_channel', { channel: 'master' })).effects).toMatchObject([
      { deviceId: 'plate-reverb', bypass: false },
      { deviceId: 'plate-reverb', bypass: false },
      { deviceId: 'ambient-limiter', bypass: true },
    ])
    // Each load is still one undo step.
    await ok(host, 'undo')
    expect(await effectIds(host, 'master')).toEqual(['plate-reverb', 'tape-echo', 'fdn-reverb', 'ambient-limiter'])
  })

  it('keeps the plate a piece starts with while it is first on the master, and replaces one that was moved from the head', async () => {
    const { host, engine } = await limitedHost('plate-reverb', 'tape-echo', 'fdn-reverb')
    /** The master's effects as the arrangement holds them, each by the id the piece knows it by. */
    const written = () => engine.arbiter.score.master.inserts.map((device) => device.id)
    expect(written()).toEqual(['reverb', 'ambient-limiter-1'])
    await ok(host, 'set_control', { controlId: 'reverb.decay', value: 0.9 })
    await ok(host, 'load_chain', { patchId: 'long-plate', channel: 'master' })
    // The piece's own plate stays as it was set, and the chain's comes behind it on the chain's settings.
    const longPlate = (await ok(host, 'get_device', { deviceId: 'plate-reverb' })).presets['Long plate']
    expect((await ok(host, 'get_channel', { channel: 'master' })).effects).toMatchObject([
      { index: 0, deviceId: 'plate-reverb', params: { mix: 0.35, decay: 0.9, damping: 0.3, predelayMs: 20 } },
      { index: 1, deviceId: 'plate-reverb', params: longPlate },
      { index: 2, deviceId: 'ambient-limiter' },
    ])
    expect(written()).toEqual(['reverb', 'plate-reverb-1', 'ambient-limiter-1'])
    // The Reverb controls turn the piece's own still.
    expect(host.arrangement.snapshot.controls).toMatchObject({ 'reverb.mix': 0.35, 'reverb.decay': 0.9 })

    // Moved behind another effect it is one of the effects a chain takes the place of.
    await ok(host, 'move_effect', { channel: 'master', index: 0, toIndex: 1 })
    expect(written()).toEqual(['plate-reverb-1', 'reverb', 'ambient-limiter-1'])
    expect(await ok(host, 'load_chain', { patchId: 'tape-echo-wash', channel: 'master' })).toEqual({
      loaded: 'Tape echo wash',
      channel: 'master',
      effects: ['tape-echo', 'fdn-reverb', 'ambient-limiter'],
    })
    expect(written()).not.toContain('reverb')
    expect(engine.masterPlate()).toBeNull()
    expect(host.arrangement.snapshot.controls['reverb.mix']).toBe(0)
    // One undo step, which brings the plate back where it stood, as it was set.
    await ok(host, 'undo')
    expect(await effectIds(host, 'master')).toEqual(['plate-reverb', 'plate-reverb', 'ambient-limiter'])
    expect(written()).toEqual(['plate-reverb-1', 'reverb', 'ambient-limiter-1'])
    expect(host.arrangement.snapshot.controls).toMatchObject({ 'reverb.mix': 0.35, 'reverb.decay': 0.9 })
  })

  it('puts a chain on every stroke of a sound, giving the sound a track if it had none', async () => {
    const { host } = await audioHost('plate-reverb', 'tape-echo', 'fdn-reverb')
    expect(host.arrangement.snapshot.sounds).toEqual([])
    expect(await ok(host, 'load_chain', { patchId: 'tape-echo-wash', channel: 'sound', soundId: RAIN.id })).toEqual({
      loaded: 'Tape echo wash',
      channel: 'sound',
      effects: ['tape-echo', 'fdn-reverb'],
    })
    expect(host.arrangement.snapshot.sounds.map((sound) => sound.sampleId)).toEqual([RAIN.id])
    expect((await ok(host, 'get_mix')).sounds[0]).toMatchObject({ soundId: RAIN.id, effects: ['tape-echo', 'fdn-reverb'] })
    // The master has none of it.
    expect(await effectIds(host, 'master')).toEqual([])

    await ok(host, 'load_chain', { patchId: 'long-plate', channel: 'sound', soundId: RAIN.id })
    expect(await effectIds(host, 'sound', RAIN.id)).toEqual(['plate-reverb'])
    await ok(host, 'undo')
    expect(await effectIds(host, 'sound', RAIN.id)).toEqual(['tape-echo', 'fdn-reverb'])
  })

  it('puts a chain on the instrument, each load one undo step', async () => {
    const { host, engine } = await audioHost('plate-reverb', 'tape-echo', 'fdn-reverb')
    expect(await ok(host, 'load_chain', { patchId: 'tape-echo-wash', channel: 'instrument' })).toEqual({
      loaded: 'Tape echo wash',
      channel: 'instrument',
      effects: ['tape-echo', 'fdn-reverb'],
    })
    expect(await ok(host, 'load_chain', { patchId: 'long-plate', channel: 'instrument' })).toMatchObject({
      effects: ['plate-reverb'],
    })
    // Saved with the arrangement, beside the instrument it is on.
    const track = engine.document.score.tracks.find((entry) => entry.id === 'synth')!
    expect(track.strip.inserts.map((device) => device.deviceId)).toEqual(['plate-reverb'])
    // The agent loaded it, so its next edit of the chain is not held up.
    await ok(host, 'update_effect', { channel: 'instrument', index: 0, params: { mix: 0.2 } })
    await ok(host, 'undo')

    await ok(host, 'undo')
    expect(await effectIds(host, 'instrument')).toEqual(['tape-echo', 'fdn-reverb'])
    await ok(host, 'undo')
    expect(await effectIds(host, 'instrument')).toEqual([])
    expect(await refused(host, 'undo')).toBe('There is nothing to undo.')
  })

  it('puts a chain on the live input, each load one undo step', async () => {
    const { host } = await audioHost('plate-reverb', 'tape-echo', 'fdn-reverb')
    expect(await ok(host, 'load_chain', { patchId: 'tape-echo-wash', channel: 'input' })).toEqual({
      loaded: 'Tape echo wash',
      channel: 'input',
      effects: ['tape-echo', 'fdn-reverb'],
    })
    expect(await ok(host, 'load_chain', { patchId: 'long-plate', channel: 'input' })).toMatchObject({
      effects: ['plate-reverb'],
    })
    expect(await effectIds(host, 'input')).toEqual(['plate-reverb'])
    await ok(host, 'undo')
    expect(await effectIds(host, 'input')).toEqual(['tape-echo', 'fdn-reverb'])
    await ok(host, 'undo')
    expect(await effectIds(host, 'input')).toEqual([])
    expect(await refused(host, 'undo')).toBe('There is nothing to undo.')
  })

  it('loads a made chain as it was saved, bypassed effects and all', async () => {
    const { host } = await audioHost('plate-reverb', 'tape-echo')
    await ok(host, 'save_chain', DUB_WASH)
    await ok(host, 'load_chain', { patchId: 'made-dub-wash', channel: 'master' })
    const dubWash = (await ok(host, 'get_device', { deviceId: 'tape-echo' })).presets['Dub wash']
    expect((await ok(host, 'get_channel', { channel: 'master' })).effects).toMatchObject([
      { deviceId: 'tape-echo', bypass: false, params: dubWash },
      { deviceId: 'plate-reverb', bypass: true, params: { mix: 0.3 } },
    ])
    // Deleting the patch leaves what it was loaded onto.
    await ok(host, 'delete_patch', { patchId: 'made-dub-wash' })
    expect(await effectIds(host, 'master')).toEqual(['tape-echo', 'plate-reverb'])
  })

  it('refuses a chain asked for while another is loading, and answers for the one that ran alone', async () => {
    const { host } = await audioHost('plate-reverb', 'tape-echo', 'fdn-reverb')
    const [first, second] = await Promise.all([
      runTool(host, 'load_chain', { patchId: 'long-plate', channel: 'master' }, 'script'),
      runTool(host, 'load_chain', { patchId: 'tape-echo-wash', channel: 'instrument' }, 'script'),
    ])
    expect(first).toEqual({ ok: true, result: { loaded: 'Long plate', channel: 'master', effects: ['plate-reverb'] } })
    // The page loads one chain at a time: the second never ran, and says so.
    expect(second).toEqual({ ok: false, error: 'Another chain is still loading. Try again in a moment.' })
    expect(await effectIds(host, 'instrument')).toEqual([])

    // The same chain again while it loads: not an answer for a load that never ran.
    const again = await Promise.all([
      runTool(host, 'load_chain', { patchId: 'tape-echo-wash', channel: 'instrument' }, 'script'),
      runTool(host, 'load_chain', { patchId: 'long-plate', channel: 'master' }, 'script'),
    ])
    expect(again[0]).toMatchObject({ ok: true, result: { loaded: 'Tape echo wash' } })
    expect(again[1]).toEqual({ ok: false, error: 'Another chain is still loading. Try again in a moment.' })
  })

  it('refuses a preset, a patch there is not, and a sound channel with no sound', async () => {
    const { host } = await audioHost('plate-reverb')
    expect(await refused(host, 'load_chain', { patchId: 'sine-halo', channel: 'master' })).toBe(
      '"sine-halo" is an instrument preset: load it with load_preset.',
    )
    expect(await refused(host, 'load_chain', { patchId: 'made-nothing', channel: 'master' })).toBe(
      'There is no preset or chain "made-nothing". Call list_patches for the ids there are.',
    )
    expect(await refused(host, 'load_chain', { patchId: 'long-plate', channel: 'sound' })).toBe(
      'The "sound" channel needs a soundId: which sound\'s strokes?',
    )
    expect(await refused(host, 'load_chain', { patchId: 'long-plate', channel: 'sound', soundId: 99 })).toBe(
      'There is no sound 99. Call list_sounds for the ids there are.',
    )
    expect(await effectIds(host, 'master')).toEqual([])
    expect(host.arrangement.snapshot.sounds).toEqual([])
  })
})

describe('add_chain', () => {
  it('adds a chain after the effects a channel has, and one undo takes the whole chain back', async () => {
    const { host, engine } = await audioHost('plate-reverb', 'tape-echo', 'fdn-reverb')
    await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'plate-reverb', params: { mix: 0.2 } })
    expect(await ok(host, 'add_chain', { patchId: 'tape-echo-wash', channel: 'instrument' })).toEqual({
      added: 'Tape echo wash',
      channel: 'instrument',
      count: 2,
      effects: ['plate-reverb', 'tape-echo', 'fdn-reverb'],
    })
    // What was there is as it was, and the chain's effects are set as the chain has them.
    const channel = await ok(host, 'get_channel', { channel: 'instrument' })
    expect(channel.effects[0].params.mix).toBe(0.2)
    expect(channel.effects[1].params).toMatchObject({ feedback: 0.72, mix: 0.4 })
    expect(channel.effects[2].params.mix).toBe(0.3)
    // Saved with the arrangement, beside the instrument it is on.
    const track = engine.document.score.tracks.find((entry) => entry.id === 'synth')!
    expect(track.strip.inserts.map((device) => device.deviceId)).toEqual(['plate-reverb', 'tape-echo', 'fdn-reverb'])
    // The agent added it, so its next edit of the chain is not held up.
    await ok(host, 'update_effect', { channel: 'instrument', index: 1, params: { mix: 0.2 } })
    await ok(host, 'undo')

    await ok(host, 'undo')
    expect(await effectIds(host, 'instrument')).toEqual(['plate-reverb'])
    await ok(host, 'redo')
    expect(await effectIds(host, 'instrument')).toEqual(['plate-reverb', 'tape-echo', 'fdn-reverb'])
    // The same chain again is the same effects again, after the first.
    expect((await ok(host, 'add_chain', { patchId: 'tape-echo-wash', channel: 'instrument' })).effects).toEqual([
      'plate-reverb',
      'tape-echo',
      'fdn-reverb',
      'tape-echo',
      'fdn-reverb',
    ])
  })

  it('adds a chain to every stroke of a sound, giving the sound a track if it had none, and to the live input', async () => {
    const { host } = await audioHost('plate-reverb', 'tape-echo', 'fdn-reverb')
    expect(host.arrangement.snapshot.sounds).toEqual([])
    expect(await ok(host, 'add_chain', { patchId: 'long-plate', channel: 'sound', soundId: RAIN.id })).toEqual({
      added: 'Long plate',
      channel: 'sound',
      count: 1,
      effects: ['plate-reverb'],
    })
    expect(host.arrangement.snapshot.sounds.map((sound) => sound.sampleId)).toEqual([RAIN.id])
    await ok(host, 'add_chain', { patchId: 'tape-echo-wash', channel: 'sound', soundId: RAIN.id })
    expect((await ok(host, 'get_mix')).sounds[0]).toMatchObject({ soundId: RAIN.id, effects: ['plate-reverb', 'tape-echo', 'fdn-reverb'] })
    // The master has none of it.
    expect(await effectIds(host, 'master')).toEqual([])
    await ok(host, 'undo')
    expect(await effectIds(host, 'sound', RAIN.id)).toEqual(['plate-reverb'])

    expect((await ok(host, 'add_chain', { patchId: 'tape-echo-wash', channel: 'input' })).effects).toEqual(['tape-echo', 'fdn-reverb'])
    expect(await effectIds(host, 'input')).toEqual(['tape-echo', 'fdn-reverb'])
  })

  it('adds a chain to the master in front of the limiter, and leaves out the limiter a chain ends in', async () => {
    const { host } = await limitedHost('plate-reverb', 'chorus')
    // The plate the piece starts with is an effect the master has: the chain's plate goes behind it.
    expect(await ok(host, 'add_chain', { patchId: 'long-plate', channel: 'master' })).toEqual({
      added: 'Long plate',
      channel: 'master',
      count: 1,
      effects: ['plate-reverb', 'plate-reverb', 'ambient-limiter'],
    })
    const longPlate = (await ok(host, 'get_device', { deviceId: 'plate-reverb' })).presets['Long plate']
    const chain = (await ok(host, 'get_channel', { channel: 'master' })).effects
    expect(chain[0].params).toEqual({ mix: 0.35, decay: 0.7, damping: 0.3, predelayMs: 20 })
    expect(chain[1].params).toMatchObject(longPlate)
    const before = chain[2].params
    // Two choruses and a limiter: the two go in, each a device of its own, and the piece keeps its limiter as it was.
    expect(await ok(host, 'add_chain', { patchId: 'twin-rate-ensemble', channel: 'master' })).toEqual({
      added: 'Twin rate ensemble',
      channel: 'master',
      count: 2,
      effects: ['plate-reverb', 'plate-reverb', 'chorus', 'chorus', 'ambient-limiter'],
    })
    expect((await ok(host, 'get_channel', { channel: 'master' })).effects[4].params).toEqual(before)
    await ok(host, 'undo')
    expect(await effectIds(host, 'master')).toEqual(['plate-reverb', 'plate-reverb', 'ambient-limiter'])
    // On a channel with no limiter of the piece's the chain is added whole.
    expect((await ok(host, 'add_chain', { patchId: 'twin-rate-ensemble', channel: 'input' })).effects).toEqual([
      'chorus',
      'chorus',
      'ambient-limiter',
    ])
  })

  it('adds a made chain as it was saved, bypassed effects and all', async () => {
    const { host } = await audioHost('plate-reverb', 'tape-echo', 'fdn-reverb')
    await ok(host, 'save_chain', DUB_WASH)
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'fdn-reverb' })
    await ok(host, 'add_chain', { patchId: 'made-dub-wash', channel: 'master' })
    const dubWash = (await ok(host, 'get_device', { deviceId: 'tape-echo' })).presets['Dub wash']
    expect((await ok(host, 'get_channel', { channel: 'master' })).effects).toMatchObject([
      { deviceId: 'fdn-reverb', bypass: false },
      { deviceId: 'tape-echo', bypass: false, params: dubWash },
      { deviceId: 'plate-reverb', bypass: true, params: { mix: 0.3 } },
    ])
  })

  it('refuses a preset, a patch there is not, a sound channel with no sound, and a limiter alone on the master', async () => {
    const { host } = await limitedHost('plate-reverb')
    expect(await refused(host, 'add_chain', { patchId: 'sine-halo', channel: 'master' })).toBe(
      '"sine-halo" is an instrument preset: load it with load_preset.',
    )
    expect(await refused(host, 'add_chain', { patchId: 'made-nothing', channel: 'master' })).toBe(
      'There is no preset or chain "made-nothing". Call list_patches for the ids there are.',
    )
    expect(await refused(host, 'add_chain', { patchId: 'long-plate', channel: 'sound' })).toBe(
      'The "sound" channel needs a soundId: which sound\'s strokes?',
    )
    expect(await refused(host, 'add_chain', { patchId: 'long-plate', channel: 'sound', soundId: 99 })).toBe(
      'There is no sound 99. Call list_sounds for the ids there are.',
    )
    await ok(host, 'save_chain', { name: 'Ceiling', description: 'A limiter alone.', effects: [{ deviceId: 'ambient-limiter' }] })
    expect(await refused(host, 'add_chain', { patchId: 'made-ceiling', channel: 'master' })).toBe(
      '"Ceiling" is a limiter alone, and the Master keeps its own as the last thing the mix passes: nothing was added.',
    )
    expect(await effectIds(host, 'master')).toEqual(['plate-reverb', 'ambient-limiter'])
    expect(host.arrangement.snapshot.sounds).toEqual([])
    expect(await refused(host, 'undo')).toBe('There is nothing to undo.')
  })

  it('still checks the arguments first', async () => {
    const host = createTestHost()
    expect(await refused(host, 'add_chain', { patchId: 'long-plate' })).toBe(
      'Those arguments do not fit add_chain: channel is required.',
    )
  })
})

describe('load_preset', () => {
  it('sets the instrument as the preset has it and replaces the instrument channel\'s effects', async () => {
    const { host, engine } = await audioHost('shimmer', 'stereo-widener', 'tape-echo')
    await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'tape-echo' })

    expect(await ok(host, 'load_preset', { patchId: 'sine-halo' })).toEqual({
      loaded: 'Sine halo',
      instrument: 'sine',
      effects: ['shimmer', 'stereo-widener'],
    })
    const channel = await ok(host, 'get_channel', { channel: 'instrument' })
    expect(channel.instrument).toEqual({ deviceId: 'sine', params: { gain: 0.2 } })
    expect(channel.effects.map((effect: Result) => effect.deviceId)).toEqual(['shimmer', 'stereo-widener'])
    expect(channel.effects[0].params).toMatchObject({ mix: 0.45, decay: 10 })
    expect(channel.effects[1].params).toEqual({ width: 0.8 })
    expect(engine.instrumentId).toBe('sine')
    // The agent loaded it, so the knobs it turns next are not held up.
    await ok(host, 'set_instrument_params', { params: { gain: 0.3 } })
    await ok(host, 'undo')

    // The whole preset is one undo step: the knobs and the effects it replaced come back.
    await ok(host, 'undo')
    const before = await ok(host, 'get_channel', { channel: 'instrument' })
    expect(before.instrument).toEqual({ deviceId: 'sine', params: { gain: SINE_GAIN } })
    expect(before.effects.map((effect: Result) => effect.deviceId)).toEqual(['tape-echo'])
  })

  it('swaps the instrument when the preset is for another one', async () => {
    const { host, engine } = await audioHost('string-machine', 'tape-echo')
    await ok(host, 'save_preset', {
      name: 'Slow strings',
      category: 'string',
      instrument: { deviceId: 'string-machine', params: { attack: 2, volume: -12 } },
      effects: [{ deviceId: 'tape-echo', preset: 'Short and soft' }],
    })
    expect(await ok(host, 'load_preset', { patchId: 'made-slow-strings' })).toEqual({
      loaded: 'Slow strings',
      instrument: 'string-machine',
      effects: ['tape-echo'],
    })
    expect(engine.instrumentId).toBe('string-machine')
    expect(host.page.instrumentId).toBe('string-machine')
    const channel = await ok(host, 'get_channel', { channel: 'instrument' })
    expect(channel.instrument.deviceId).toBe('string-machine')
    expect(channel.instrument.params).toMatchObject({ attack: 2, volume: -12, release: 1.8 })
    expect((await ok(host, 'get_state')).devices.instrument).toMatchObject({ deviceId: 'string-machine' })
  })

  it('refuses a chain, a patch there is not, and a load while another instrument is loading', async () => {
    const { host, engine } = await audioHost('shimmer', 'stereo-widener')
    expect(await refused(host, 'load_preset', { patchId: 'long-plate' })).toBe(
      '"long-plate" is an effect chain: load it with load_chain.',
    )
    expect(await refused(host, 'load_preset', { patchId: 'made-nothing' })).toBe(
      'There is no preset or chain "made-nothing". Call list_patches for the ids there are.',
    )
    host.page.instrumentLoadingId = 'organ'
    expect(await refused(host, 'load_preset', { patchId: 'sine-halo' })).toBe(
      'Another instrument is still loading. Try again in a moment.',
    )
    expect(engine.effectIds('instrument')).toEqual([])
  })
})

describe('saving what is on a channel', () => {
  it('save_chain captures a channel\'s effects with their knobs as they stand', async () => {
    const { host } = await audioHost('tape-echo', 'stereo-widener')
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'tape-echo', preset: 'Three heads', params: { mix: 0.2 } })
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'stereo-widener', params: { width: 0.9 }, bypass: true })
    const onMaster = (await ok(host, 'get_channel', { channel: 'master' })).effects

    expect(await ok(host, 'save_chain', { name: 'Master as it stands', category: 'master', channel: 'master' })).toEqual({
      patchId: 'made-master-as-it-stands',
      type: 'chain',
      name: 'Master as it stands',
      category: 'master',
      description: '',
      effects: ['tape-echo', 'stereo-widener'],
      made: true,
      where: 'Browser, Chains, Made',
      measured: measuredAs({ dry: DRY }),
    })
    // Every parameter is in it.
    const saved = await ok(host, 'get_patch', { patchId: 'made-master-as-it-stands' })
    expect(saved.effects).toHaveLength(2)
    expect(saved.effects[0]).toMatchObject({ deviceId: 'tape-echo', params: onMaster[0].params })
    expect(saved.effects[0].params).toMatchObject({ time: 540, heads: 2, mix: 0.2 })
    expect(saved.effects[1]).toMatchObject({ deviceId: 'stereo-widener', params: { width: 0.9 }, bypass: true })

    // Loaded elsewhere it is the same chain.
    await ok(host, 'load_chain', { patchId: 'made-master-as-it-stands', channel: 'input' })
    const onInput = (await ok(host, 'get_channel', { channel: 'input' })).effects
    expect(onInput.map(({ deviceId, bypass, params }: Result) => ({ deviceId, bypass, params }))).toEqual(
      onMaster.map(({ deviceId, bypass, params }: Result) => ({ deviceId, bypass, params })),
    )
  })

  it('save_chain captures what is behind the plate a piece starts with on the master, and the chain loads back as it was', async () => {
    const { host, engine } = await limitedHost('tape-echo', 'plate-reverb')
    const written = () => engine.arbiter.score.master.inserts.map((device) => device.id)
    await ok(host, 'add_effect', { channel: 'master', deviceId: 'tape-echo', params: { mix: 0.2 } })
    await ok(host, 'set_control', { controlId: 'reverb.decay', value: 0.9 })
    const before = (await ok(host, 'get_channel', { channel: 'master' })).effects
    expect(before.map((effect: Result) => effect.deviceId)).toEqual(['plate-reverb', 'tape-echo', 'ambient-limiter'])

    // The plate is the piece's own room, which a chain loaded on the master leaves standing: it is not in the chain.
    const saved = await ok(host, 'save_chain', { name: 'Behind the plate', category: 'master', channel: 'master' })
    expect(saved.effects).toEqual(['tape-echo', 'ambient-limiter'])
    await ok(host, 'load_chain', { patchId: saved.patchId, channel: 'master' })
    const after = (await ok(host, 'get_channel', { channel: 'master' })).effects
    expect(after).toEqual(before)
    expect(written()[0]).toBe('reverb')

    // Moved from the head it is one of the effects, captured with the rest and loaded with them.
    await ok(host, 'move_effect', { channel: 'master', index: 0, toIndex: 1 })
    const moved = await ok(host, 'save_chain', { name: 'With the plate', category: 'master', channel: 'master' })
    expect(moved.effects).toEqual(['tape-echo', 'plate-reverb', 'ambient-limiter'])
    expect((await ok(host, 'get_patch', { patchId: moved.patchId })).effects[1]).toMatchObject({
      deviceId: 'plate-reverb',
      params: { mix: 0.35, decay: 0.9, damping: 0.3, predelayMs: 20 },
    })
    // A master with nothing but its plate has nothing behind it to capture, and the refusal says which effect that is.
    const plain = await limitedHost()
    await ok(plain.host, 'remove_effect', { channel: 'master', index: 1 })
    expect(await effectIds(plain.host, 'master')).toEqual(['plate-reverb'])
    expect(await refused(plain.host, 'save_chain', { name: 'Empty', channel: 'master' })).toBe(
      'The master channel has no effects behind its plate reverb to capture: the plate stays with the piece, and a chain is what comes after it.',
    )
    expect(plain.host.made.snapshot.chains).toEqual([])
  })

  it('save_chain captures the effects of a sound, without the level trim the app pins there', async () => {
    const { host } = await audioHost('tape-echo')
    await ok(host, 'add_effect', { channel: 'sound', soundId: RAIN.id, deviceId: 'tape-echo', preset: 'Short and soft' })
    const saved = await ok(host, 'save_chain', { name: 'Rain echo', channel: 'sound', soundId: RAIN.id })
    expect(saved.effects).toEqual(['tape-echo'])
    const preset = (await ok(host, 'get_device', { deviceId: 'tape-echo' })).presets['Short and soft']
    expect((await ok(host, 'get_patch', { patchId: saved.patchId })).effects).toMatchObject([
      { deviceId: 'tape-echo', params: preset },
    ])
  })

  it('save_chain and save_preset refuse the knobs of a hosted plug-in, which no patch loads with, and keep nothing', async () => {
    const { host, engine, context } = await audioHost()
    // A hosted plug-in as the registry holds one: its descriptor names no knobs, and the device it makes has them.
    for (const [id, category] of [['native:test-verb', 'plugin'], ['native:test-keys', 'instrument']] as const) {
      registerStandIn(engine, context, {
        id,
        name: 'Test plug-in',
        kind: 'native',
        category,
        description: 'A plug-in the host found.',
        version: 1,
        params: { mix: { id: 0, min: 0, max: 1, default: 0.5 } },
      })
      engine.engine.devices.register({ ...engine.engine.devices.get(id)!, params: {}, dynamicParams: true }, { replace: true })
    }
    await ok(host, 'add_effect', { channel: 'input', deviceId: 'native:test-verb', params: { mix: 0.25 } })
    const knobs = (path: string, id: string) =>
      `The patch will not load: ${path}.params "${id}" is a hosted plug-in, and a preset or chain cannot keep a plug-in's settings: without params it is kept as it comes. See get_device for a device's parameters and presets.`
    // Captured from the channel, the plug-in comes with its knobs as they stand.
    expect(await refused(host, 'save_chain', { name: 'As it stands', channel: 'input' })).toBe(knobs('effects[0]', 'native:test-verb'))
    expect(
      await refused(host, 'save_chain', { name: 'Described', effects: [{ deviceId: 'native:test-verb', params: { mix: 0.3 } }] }),
    ).toBe(knobs('effects[0]', 'native:test-verb'))
    expect(
      await refused(host, 'save_preset', { name: 'Keys', instrument: { deviceId: 'native:test-keys', params: { mix: 0.3 } } }),
    ).toBe(knobs('instrument', 'native:test-keys'))
    expect(host.made.snapshot.chains).toEqual([])
    expect(host.made.snapshot.presets).toEqual([])

    // Named alone it is kept, and the chain loads: the plug-in as it comes.
    const saved = await ok(host, 'save_chain', { name: 'Plain', effects: [{ deviceId: 'native:test-verb' }] })
    await ok(host, 'load_chain', { patchId: saved.patchId, channel: 'master' })
    expect(await effectIds(host, 'master')).toEqual(['native:test-verb'])
  })

  it('save_chain refuses a channel with no effects, and a sound channel with no sound', async () => {
    const { host } = await audioHost()
    for (const channel of ['master', 'instrument', 'input']) {
      expect(await refused(host, 'save_chain', { name: 'Empty', channel })).toBe(
        `The ${channel} channel has no effects to capture.`,
      )
    }
    expect(await refused(host, 'save_chain', { name: 'Empty', channel: 'sound', soundId: RAIN.id })).toBe(
      'The sound channel has no effects to capture.',
    )
    expect(await refused(host, 'save_chain', { name: 'Empty', channel: 'sound' })).toBe(
      'The "sound" channel needs a soundId: which sound\'s strokes?',
    )
    expect(host.made.snapshot.chains).toEqual([])
  })

  it('save_preset captures the instrument that is playing, its knobs and its effects', async () => {
    const { host } = await audioHost('string-machine', 'tape-echo', 'stereo-widener')
    await ok(host, 'set_instrument', { deviceId: 'string-machine' })
    await ok(host, 'set_instrument_params', { params: { attack: 1.5 } })
    await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'tape-echo', params: { mix: 0.25 } })
    const playing = (await ok(host, 'get_channel', { channel: 'instrument' })).instrument

    expect(await ok(host, 'save_preset', { name: 'Strings as they stand', category: 'string' })).toMatchObject({
      patchId: 'made-strings-as-they-stand',
      type: 'preset',
      category: 'string',
      instrument: 'string-machine',
      effects: ['tape-echo'],
    })
    const saved = await ok(host, 'get_patch', { patchId: 'made-strings-as-they-stand' })
    expect(saved.instrument).toMatchObject({ deviceId: 'string-machine', params: playing.params })
    expect(saved.instrument.params.attack).toBe(1.5)
    expect(saved.effects).toMatchObject([{ deviceId: 'tape-echo', params: { mix: 0.25, time: 380 } }])

    // Given effects go with the captured instrument in place of the channel's.
    await ok(host, 'save_preset', { name: 'Strings, widened', effects: [{ deviceId: 'stereo-widener', preset: 'Wide' }] })
    expect(await ok(host, 'get_patch', { patchId: 'made-strings-widened' })).toMatchObject({
      instrument: { deviceId: 'string-machine' },
      effects: [{ deviceId: 'stereo-widener', preset: 'Wide' }],
    })
  })

  it('save_preset captures the sine under the id the app knows it by, and the preset loads again', async () => {
    const { host } = await audioHost('tape-echo')
    await ok(host, 'set_instrument_params', { params: { gain: 0.5 } })
    await ok(host, 'save_preset', { name: 'Half sine' })
    expect(await ok(host, 'get_patch', { patchId: 'made-half-sine' })).toMatchObject({
      instrument: { deviceId: 'sine', params: { gain: 0.5 } },
      effects: [],
    })
    await ok(host, 'set_instrument_params', { params: { gain: 1 } })
    await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'tape-echo' })
    expect(await ok(host, 'load_preset', { patchId: 'made-half-sine' })).toEqual({
      loaded: 'Half sine',
      instrument: 'sine',
      effects: [],
    })
    expect((await ok(host, 'get_channel', { channel: 'instrument' })).instrument).toEqual({
      deviceId: 'sine',
      params: { gain: 0.5 },
    })
  })
})

describe('audition_patch', () => {
  it('previews a preset or a chain without loading it', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'save_chain', DUB_WASH)
    expect(await ok(host, 'audition_patch', { patchId: 'sine-halo' })).toEqual({ previewing: 'Sine halo', type: 'preset' })
    expect(host.page.previewingId).toBe('sine-halo')
    expect(await ok(host, 'audition_patch', { patchId: 'made-dub-wash' })).toEqual({ previewing: 'Dub Wash!', type: 'chain' })
    expect(host.page.previewingId).toBe('made-dub-wash')

    expect(engine.effectIds('instrument')).toEqual([])
    expect(engine.effectIds('master')).toEqual([])
    expect(await refused(host, 'audition_patch', { patchId: 'made-nothing' })).toBe(
      'There is no preset or chain "made-nothing". Call list_patches for the ids there are.',
    )
    expect(host.page.previewingId).toBe('made-dub-wash')
  })
})

describe('measure_patch', () => {
  it('measures a factory preset on the phrase of its category, and changes nothing', async () => {
    const host = createTestHost()
    const before = await ok(host, 'get_state')
    const read = await ok(host, 'measure_patch', { patchId: 'sine-halo' })
    expect(read).toEqual({
      patchId: 'sine-halo',
      name: 'Sine halo',
      type: 'preset',
      category: PRESETS.find((patch) => patch.id === 'sine-halo')!.category,
      measured: measuredAs({ on: expect.stringMatching(/^the \w+ phrase \(\d+ notes?, let go by [\d.]+ s\), 12 s$/) }),
    })
    // A factory preset is inside what the bank keeps to: quieter than -3 at its peak, and it is heard.
    expect(read.measured.peakDb).toBeLessThanOrEqual(-3)
    expect(read.measured.loudestDb).toBeGreaterThanOrEqual(-36)
    expect(read.measured.widthDb).not.toBeNull()
    expect(await ok(host, 'get_state')).toEqual(before)
    expect(host.page.browser.mode).toBe('samples')
  })

  it('measures a factory chain against the dry piano it was fed', async () => {
    const host = createTestHost()
    const read = await ok(host, 'measure_patch', { patchId: 'long-plate' })
    expect(read).toEqual({
      patchId: 'long-plate',
      name: CHAINS.find((patch) => patch.id === 'long-plate')!.name,
      type: 'chain',
      measured: measuredAs({ on: 'a dry electric piano for 6 s, then left to ring to 12 s', dry: DRY }),
    })
    // A long plate rings on after the piano has stopped, and is wider than the piano was.
    expect(read.measured.ringSec === null || read.measured.ringSec > 1).toBe(true)
    expect(read.measured.widthDb).toBeGreaterThan(read.measured.dry.widthDb)
    expect(Math.abs(read.measured.dry.levelChangeDb)).toBeLessThan(9)
  })

  it('tries a preset that is not saved, by the phrase of the category given, and keeps nothing', async () => {
    const host = createTestHost()
    const described = { instrument: WARM_SINE.instrument, effects: WARM_SINE.effects }
    const pad = await ok(host, 'measure_patch', described)
    expect(pad).toEqual({ type: 'preset', category: 'pad', measured: measuredAs({ on: expect.stringMatching(/^the pad phrase/) }) })
    const keys = await ok(host, 'measure_patch', { ...described, category: 'keys' })
    expect(keys.measured.on).toMatch(KEYS_PHRASE)
    expect(keys.measured.on).not.toBe(pad.measured.on)
    expect(host.made.snapshot.presets).toEqual([])
    expect((await ok(host, 'list_patches', { made: true })).patches).toEqual([])
  })

  it('says where a patch is outside what the factory ones keep to', async () => {
    const host = createTestHost()
    const loud = await ok(host, 'measure_patch', { instrument: { deviceId: 'sine', params: { gain: 2 } }, category: 'keys' })
    expect(loud.measured.problems).toHaveLength(1)
    expect(loud.measured.problems[0]).toMatch(/^Too loud: /)

    const idle = await ok(host, 'measure_patch', { effects: [{ deviceId: 'plate-reverb', bypass: true }] })
    expect(idle.type).toBe('chain')
    expect(idle.measured.problems).toEqual([
      'It changes nothing that can be heard: what comes out is what went in. Raise a mix, or check that its effects are not bypassed.',
    ])
    expect(idle.measured.dry.levelChangeDb).toBe(0)

    // A silent one is measured like any other: it is keeping it that is refused.
    const silent = await ok(host, 'measure_patch', { instrument: { deviceId: 'sine', params: { gain: 0 } } })
    expect(silent.measured.problems).toHaveLength(1)
    expect(silent.measured.problems[0]).toMatch(/^Silent on its phrase/)
  })

  it('feeds a chain a sound of the session, and plays one on a sample instrument', async () => {
    const { host, engine } = await audioHost()
    await engine.adoptSample(RAIN.id, tone(2))
    const chain = await ok(host, 'measure_patch', { effects: DUB_WASH.effects, soundId: RAIN.id })
    // Two seconds of it: a sound shorter than six feeds the chain for as long as it is.
    expect(chain.measured.on).toBe('"Rain" for 2 s, then left to ring to 12 s')
    expect(chain.measured.dry).toEqual({
      levelChangeDb: expect.any(Number),
      brightnessHz: expect.any(Number),
      widthDb: expect.toSatisfy((value) => value === null || typeof value === 'number'),
    })

    const sampled = await ok(host, 'measure_patch', { instrument: { deviceId: 'sampler' }, soundId: RAIN.id, category: 'keys' })
    expect(sampled.measured.on).toMatch(/^the keys phrase \(\d+ notes, let go by [\d.]+ s\) playing "Rain", 12 s$/)
    expect(sampled.measured.peakDb).toBeGreaterThan(-70)
  })

  it('renders through the page\'s render workers where the page has them', async () => {
    const host = createTestHost()
    const trials: { patch: string; feed: unknown }[] = []
    const silence = { sampleRate: 48_000, channels: [new Float32Array(48_000), new Float32Array(48_000)] }
    host.renderTrial = (patch, feed) => {
      trials.push({ patch: patch.id, feed })
      return Promise.resolve(silence)
    }
    const read = await ok(host, 'measure_patch', { patchId: 'long-plate' })
    // The chain, and the dry sound to set it against.
    expect(trials).toEqual([
      { patch: 'long-plate', feed: undefined },
      { patch: 'trial-dry', feed: undefined },
    ])
    expect(read.measured.problems).toEqual([
      'Nothing comes out of it: an effect at full mix lets nothing through, or a level is at 0.',
    ])

    // No workers on this page (they could not be started): the trial is rendered here.
    host.renderTrial = () => null
    expect((await ok(host, 'measure_patch', { patchId: 'long-plate' })).measured.problems).toEqual([])
  })

  it('refuses what there is nothing to measure of, and what cannot be rendered beside the session', async () => {
    const host = createTestHost()
    expect(await refused(host, 'measure_patch')).toBe('Nothing to measure: give patchId, or an instrument, or effects.')
    expect(await refused(host, 'measure_patch', { effects: [] })).toBe(
      'Nothing to measure: give patchId, or an instrument, or effects.',
    )
    expect(await refused(host, 'measure_patch', { patchId: 'sine-halo', effects: DUB_WASH.effects })).toBe(
      'Give patchId, or instrument and effects, not both.',
    )
    expect(await refused(host, 'measure_patch', { patchId: 'made-nothing' })).toBe(
      'There is no preset or chain "made-nothing". Call list_patches for the ids there are.',
    )
    expect(await refused(host, 'measure_patch', { instrument: WARM_SINE.instrument, category: 'space' })).toBe(
      `There is no preset category "space". The categories are ${PRESET_CATEGORY_IDS.join(', ')}.`,
    )
    expect(await refused(host, 'measure_patch', { instrument: { deviceId: 'sine', params: { gain: 7 } } })).toBe(
      "The patch will not load: instrument.params.gain 7 is outside 0..2. See get_device for a device's parameters and presets.",
    )
    // A sampler with nothing to play, and a sound that is not decoded while audio is off.
    expect(await refused(host, 'measure_patch', { instrument: { deviceId: 'sampler' } })).toBe(
      'It cannot be measured: sampler plays a sample and there is none to play: give soundId, with audio running.',
    )
    const withRain = createTestHost({ library: [RAIN] })
    expect(await refused(withRain, 'measure_patch', { effects: DUB_WASH.effects, soundId: RAIN.id })).toBe(
      `Measuring on "Rain" needs it decoded. ${AUDIO_OFF}`,
    )
    expect(await refused(withRain, 'measure_patch', { effects: DUB_WASH.effects, soundId: 404 })).toMatch(/404/)
  })
})

describe('what a save says of the patch it kept', () => {
  it('keeps a patch that is outside the limits, and says where', async () => {
    const host = createTestHost()
    const saved = await ok(host, 'save_preset', { name: 'Hot sine', category: 'keys', instrument: { deviceId: 'sine', params: { gain: 2 } } })
    expect(saved.measured.problems).toHaveLength(1)
    expect(saved.measured.problems[0]).toMatch(/^Too loud: /)
    expect(host.made.preset('made-hot-sine')).toBeDefined()

    // Saved again under its id with the level down, it is inside them.
    const again = await ok(host, 'save_preset', { id: 'made-hot-sine', name: 'Hot sine', instrument: { deviceId: 'sine', params: { gain: 0.3 } } })
    expect(again).toMatchObject({ patchId: 'made-hot-sine', category: 'keys', measured: { problems: [] } })
    expect(again.measured.loudestDb).toBeLessThan(saved.measured.loudestDb)
    expect(host.made.snapshot.presets).toHaveLength(1)
  })

  it('refuses a preset or a chain nothing comes out of, and keeps what was there', async () => {
    const host = createTestHost()
    expect(
      await refused(host, 'save_preset', { name: 'Mute', category: 'keys', instrument: { deviceId: 'sine', params: { gain: 0 } } }),
    ).toMatch(/^The preset is silent on the keys phrase \(\d+ notes, let go by [\d.]+ s\), 12 s, so it was not kept\. Silent on its phrase: /)
    expect(host.made.snapshot.presets).toEqual([])
    expect(host.page.browser.mode).toBe('samples')

    // One that is there stays as it was when its replacement is silent.
    await ok(host, 'save_preset', { ...WARM_SINE, category: 'keys' })
    expect(
      await refused(host, 'save_preset', { id: 'made-warm-sine', name: 'Warm sine', instrument: { deviceId: 'sine', params: { gain: 0 } } }),
    ).toMatch(/^The preset is silent/)
    expect(host.made.preset('made-warm-sine')?.instrument).toEqual(WARM_SINE.instrument)
  })

  it('keeps a preset it has no way to try, and says why it is not measured', async () => {
    const host = createTestHost()
    const saved = await ok(host, 'save_preset', { name: 'Loose grains', instrument: { deviceId: 'sampler' } })
    expect(saved).toMatchObject({
      patchId: 'made-loose-grains',
      unmeasured: 'sampler plays a sample and there is none to play: give soundId, with audio running.',
    })
    expect(saved.measured).toBeUndefined()
    expect(host.made.preset('made-loose-grains')).toBeDefined()
  })

  it('measures a preset on a sample instrument on the sound it is told to play, as its own words ask', async () => {
    const { host, engine } = await audioHost()
    await engine.adoptSample(RAIN.id, tone(2))
    // No sound to play: kept, unmeasured, and told what to give.
    const bare = await ok(host, 'save_preset', { name: 'Rain keys', category: 'keys', instrument: { deviceId: 'sampler' } })
    expect(bare.unmeasured).toBe('sampler plays a sample and there is none to play: give soundId, with audio running.')

    // Given it, with the id to replace: measured playing that sound.
    const saved = await ok(host, 'save_preset', {
      id: bare.patchId,
      name: 'Rain keys',
      instrument: { deviceId: 'sampler' },
      soundId: RAIN.id,
    })
    expect(saved.unmeasured).toBeUndefined()
    expect(saved.measured).toEqual(
      measuredAs({ on: expect.stringMatching(/^the keys phrase \(\d+ notes, let go by [\d.]+ s\) playing "Rain", 12 s$/) }),
    )
    // The sound is what it was tried on: it is not part of the preset.
    expect(host.made.preset('made-rain-keys')).toEqual({
      id: 'made-rain-keys',
      name: 'Rain keys',
      category: 'keys',
      description: '',
      instrument: { deviceId: 'sampler' },
      effects: [],
    })
    expect(host.made.snapshot.presets).toHaveLength(1)

    // A sound there is not fails the trial, not the save.
    const lost = await ok(host, 'save_preset', { id: bare.patchId, name: 'Rain keys', instrument: { deviceId: 'sampler' }, soundId: 404 })
    expect(lost.unmeasured).toMatch(/^The trial failed: .*404/)
    expect(host.made.preset('made-rain-keys')).toBeDefined()
  })

  it('keeps a patch whose trial failed, with what went wrong in place of the numbers', async () => {
    const host = createTestHost()
    host.renderTrial = () => Promise.reject(new Error('The render worker stopped.'))
    const saved = await ok(host, 'save_chain', DUB_WASH)
    expect(saved).toMatchObject({ patchId: 'made-dub-wash', unmeasured: 'The trial failed: The render worker stopped.' })
    expect(host.made.chain('made-dub-wash')).toBeDefined()
  })
})
