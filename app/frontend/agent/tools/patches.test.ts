// The patch tools: the Presets and Chains lists, saving and deleting made
// ones, and loading and previewing them. Loading needs the audio engine; the
// engine here is the real one over stand-in devices (see testing-engine.ts).

import { afterEach, beforeAll, describe, expect, it } from 'vitest'

import { CHAINS, PRESETS } from '@/audio/factory'
import { loadPacks, PACKS, packPresets } from '@/audio/factory-packs'
import type { LiveEngine } from '@/audio/live-engine'
import { MADE_LIBRARY_KEY } from '@/pages/live/made-library'

import type { AgentHost } from '../host'
import { runTool } from '../run'
import { createTestHost, memoryStorage } from '../testing'
import { createAudioTestHost, standIn } from '../testing-engine'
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

const WARM_SINE = {
  name: 'Warm sine',
  description: 'A sine with a quiet echo.',
  instrument: { deviceId: 'sine', params: { gain: 0.3 } },
  effects: [{ deviceId: 'tape-echo', preset: 'Discreet', params: { mix: 0.2 } }],
}

const DUB_WASH = {
  name: 'Dub Wash!',
  description: 'Dark repeats into a plate.',
  effects: [
    { deviceId: 'tape-echo', preset: 'Dub wash' },
    { deviceId: 'dattorro', params: { mix: 0.3 }, bypass: true },
  ],
}

const engines: LiveEngine[] = []

/**
 * A host whose audio runs, with stand-ins for the devices the test will put
 * on a channel. Its master starts bare, like the other chains.
 */
async function audioHost(...deviceIds: string[]) {
  return hostWith({ bareMaster: true }, deviceIds)
}

/** The same as a piece starts: with the limiter on its master. */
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

// The packs' presets are fetched after the page is up; a tool waits for them (run.ts).
beforeAll(async () => {
  await loadPacks()
})

/** Every factory preset in the order list_patches gives them: the bank's, then each pack's. */
const factoryPresets = () => [...PRESETS, ...packPresets()]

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

async function effectIds(host: AgentHost, channel: string, soundId?: number): Promise<string[]> {
  const read = await ok(host, 'get_channel', { channel, ...(soundId === undefined ? {} : { soundId }) })
  return read.effects.map((effect: Result) => effect.deviceId)
}

describe('list_patches', () => {
  it('lists the factory presets and then the chains, eighty at a time unless told otherwise', async () => {
    const host = createTestHost()
    const listed = await ok(host, 'list_patches')
    expect(listed.total).toBe(factoryPresets().length + CHAINS.length)
    expect(listed.offset).toBe(0)
    expect(listed.patches).toHaveLength(80)
    expect(listed.patches[0]).toEqual({
      patchId: 'sine-concert-hall',
      type: 'preset',
      name: 'Sine in a hall',
      category: 'keys',
      description: 'Plain sine tones, widened a little and set in a concert hall.',
      instrument: 'sine',
      effects: ['chorus', 'zita-rev1'],
    })

    const everything = await everyPatch(host)
    expect(ids(everything)).toEqual([...factoryPresets(), ...CHAINS].map((patch) => patch.id))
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

    const chains = await ok(host, 'list_patches', { type: 'chain' })
    expect(ids(chains)).toEqual(CHAINS.map((patch) => patch.id))
    expect(chains.patches[0]).toEqual({
      patchId: 'long-plate',
      type: 'chain',
      name: 'Long plate',
      category: 'space',
      description: 'A bright steel plate with a long even tail, the plain reverb for anything.',
      effects: ['dattorro'],
    })
    expect(chains.patches.every((patch: Result) => patch.type === 'chain' && !('instrument' in patch))).toBe(true)

    expect(ids(await ok(host, 'list_patches', { category: 'space' }))).toEqual(
      CHAINS.filter((patch) => patch.category === 'space').map((patch) => patch.id),
    )
    expect(ids(await everyPatch(host, { category: 'keys' }))).toEqual(
      factoryPresets()
        .filter((patch) => patch.category === 'keys')
        .map((patch) => patch.id),
    )
    // "texture" is a category of both lists.
    const textures = await everyPatch(host, { category: 'texture' })
    expect(new Set(textures.patches.map((patch: Result) => patch.type))).toEqual(new Set(['preset', 'chain']))
    expect(ids(await ok(host, 'list_patches', { category: 'texture', type: 'chain' }))).toEqual(
      CHAINS.filter((patch) => patch.category === 'texture').map((patch) => patch.id),
    )
    expect(await ok(host, 'list_patches', { category: 'space', type: 'preset' })).toEqual({ total: 0, offset: 0, patches: [] })
    expect(await refused(host, 'list_patches', { type: 'sound' })).toBe(
      'Those arguments do not fit list_patches: type expected one of "preset", "chain", got "sound".',
    )
  })

  it('narrows the list to patches that have every word of the query in their name, description or devices', async () => {
    const host = createTestHost()
    expect(ids(await ok(host, 'list_patches', { query: 'sine hall', pack: 'factory' }))).toEqual(['sine-concert-hall'])
    expect(ids(await ok(host, 'list_patches', { query: '  LONG   Plate ', type: 'chain' }))).toContain('long-plate')

    const echoed = await everyPatch(host, { query: 'tape-echo' })
    expect(ids(echoed)).toEqual(
      [...factoryPresets(), ...CHAINS]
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
    expect(everything.total).toBe(factoryPresets().length + CHAINS.length + 2)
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
        effects: ['tape-echo', 'dattorro'],
        made: true,
      },
    ])
    const factory = await everyPatch(host, { made: false })
    expect(factory.total).toBe(factoryPresets().length + CHAINS.length)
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

    const listed = await everyPatch(host, { pack: pack.id })
    expect(ids(listed)).toEqual(own.map((preset) => preset.id))
    expect(listed.patches.every((patch: Result) => patch.type === 'preset' && patch.pack === pack.id)).toBe(true)

    // The presets of no pack: the bank's own, without the made ones and the chains.
    const bank = await everyPatch(host, { pack: 'factory' })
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
    const page = await ok(host, 'list_patches', { pack: pack.id, limit: 10, offset: 95 })
    expect(page.total).toBe(own.length)
    expect(page.offset).toBe(95)
    expect(ids(page)).toEqual(own.slice(95, 105).map((preset) => preset.id))
    expect(await ok(host, 'list_patches', { pack: pack.id, offset: 500 })).toEqual({ total: own.length, offset: 500, patches: [] })
    expect(await refused(host, 'list_patches', { offset: -1 })).toBe(
      'Those arguments do not fit list_patches: offset expected ≥ 0, got -1.',
    )
  })
})

describe('list_packs', () => {
  it('lists every pack with what it is and how many presets it holds, and the factory presets beside them', async () => {
    const listed = await ok(createTestHost(), 'list_packs')
    expect(listed.packs).toEqual(
      PACKS.map((pack) => ({ pack: pack.id, name: pack.name, description: pack.description, presets: pack.count })),
    )
    expect(listed.factory).toEqual({ pack: 'factory', name: 'Factory', presets: PRESETS.length })
    expect(listed.packs.reduce((sum: number, pack: Result) => sum + pack.presets, 0)).toBe(packPresets().length)
  })

  it('loads a pack preset like any other', async () => {
    const preset = packPresets()[0]
    const read = await ok(createTestHost(), 'get_patch', { patchId: preset.id })
    expect(read.patchId).toBe(preset.id)
    expect(read.type).toBe('preset')
    expect(read.instrument.deviceId).toBe(preset.instrument.deviceId)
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

  it('replaces a made preset when given its id, and keeps its category unless told', async () => {
    const host = createTestHost()
    await ok(host, 'save_preset', { ...WARM_SINE, category: 'drone' })
    const replaced = await ok(host, 'save_preset', {
      id: 'made-warm-sine',
      name: 'Warmer sine',
      description: 'Now with a hall.',
      instrument: { deviceId: 'sine', params: { gain: 0.4 } },
      effects: [{ deviceId: 'zita-rev1', preset: 'Hall' }],
    })
    expect(replaced).toMatchObject({
      patchId: 'made-warm-sine',
      name: 'Warmer sine',
      category: 'drone',
      description: 'Now with a hall.',
      effects: ['zita-rev1'],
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
        'effects[1].preset "tape-echo" has no preset "Four heads"; it has "Space echo", "Discreet", "Three heads", "Worn tape", "Dub wash", "Runaway". ' +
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
      effects: ['tape-echo', 'dattorro'],
      made: true,
      where: 'Browser, Chains, Made',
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
      effects: [{ deviceId: 'dattorro', preset: 'Long plate' }],
    })
    expect(replaced).toMatchObject({ patchId: 'made-dub-wash-2', name: 'Plate only', category: 'tape', effects: ['dattorro'] })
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

  it('refuses the factory ones', async () => {
    const host = createTestHost()
    expect(await refused(host, 'delete_patch', { patchId: 'sine-halo' })).toBe(
      '"Sine halo" is a factory preset and cannot be deleted.',
    )
    expect(await refused(host, 'delete_patch', { patchId: 'long-plate' })).toBe(
      '"Long plate" is a factory chain and cannot be deleted.',
    )
    expect((await ok(host, 'list_patches')).total).toBe(factoryPresets().length + CHAINS.length)
  })
})

describe('loading and previewing before audio has started', () => {
  it.each([
    ['load_preset', { patchId: 'sine-halo' }],
    ['load_chain', { patchId: 'long-plate', channel: 'master' }],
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
  it('puts a chain on the master in place of the effects there, each load one undo step', async () => {
    const { host } = await audioHost('dattorro', 'tape-echo', 'fdn-reverb')
    expect(await ok(host, 'load_chain', { patchId: 'long-plate', channel: 'master' })).toEqual({
      loaded: 'Long plate',
      channel: 'master',
      effects: ['dattorro'],
    })
    const plate = (await ok(host, 'get_device', { deviceId: 'dattorro' })).presets['Long plate']
    expect((await ok(host, 'get_channel', { channel: 'master' })).effects).toMatchObject([
      { index: 0, deviceId: 'dattorro', bypass: false, params: plate },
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
    expect(await effectIds(host, 'master')).toEqual(['dattorro'])
    expect(await ok(host, 'undo')).toMatchObject({ undone: 1, canUndo: false })
    expect(await effectIds(host, 'master')).toEqual([])
    await ok(host, 'redo')
    expect(await effectIds(host, 'master')).toEqual(['dattorro'])
  })

  it('leaves the limiter a piece starts with last on the master, after the chain, load after load', async () => {
    const { host } = await limitedHost('dattorro', 'tape-echo', 'fdn-reverb')
    expect(await effectIds(host, 'master')).toEqual(['ambient-limiter'])
    expect(await ok(host, 'load_chain', { patchId: 'long-plate', channel: 'master' })).toEqual({
      loaded: 'Long plate',
      channel: 'master',
      effects: ['dattorro', 'ambient-limiter'],
    })
    await ok(host, 'load_chain', { patchId: 'tape-echo-wash', channel: 'master' })
    expect(await effectIds(host, 'master')).toEqual(['tape-echo', 'fdn-reverb', 'ambient-limiter'])
    // Switched off, it stays off through a load.
    await ok(host, 'set_strip_tools', { channel: 'master', limit: false })
    await ok(host, 'load_chain', { patchId: 'long-plate', channel: 'master' })
    expect((await ok(host, 'get_channel', { channel: 'master' })).effects).toMatchObject([
      { deviceId: 'dattorro', bypass: false },
      { deviceId: 'ambient-limiter', bypass: true },
    ])
    // Each load is still one undo step.
    await ok(host, 'undo')
    expect(await effectIds(host, 'master')).toEqual(['tape-echo', 'fdn-reverb', 'ambient-limiter'])
  })

  it('puts a chain on every stroke of a sound, giving the sound a track if it had none', async () => {
    const { host } = await audioHost('dattorro', 'tape-echo', 'fdn-reverb')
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
    expect(await effectIds(host, 'sound', RAIN.id)).toEqual(['dattorro'])
    await ok(host, 'undo')
    expect(await effectIds(host, 'sound', RAIN.id)).toEqual(['tape-echo', 'fdn-reverb'])
  })

  it('puts a chain on the instrument, each load one undo step', async () => {
    const { host, engine } = await audioHost('dattorro', 'tape-echo', 'fdn-reverb')
    expect(await ok(host, 'load_chain', { patchId: 'tape-echo-wash', channel: 'instrument' })).toEqual({
      loaded: 'Tape echo wash',
      channel: 'instrument',
      effects: ['tape-echo', 'fdn-reverb'],
    })
    expect(await ok(host, 'load_chain', { patchId: 'long-plate', channel: 'instrument' })).toMatchObject({
      effects: ['dattorro'],
    })
    // Saved with the arrangement, beside the instrument it is on.
    const track = engine.document.score.tracks.find((entry) => entry.id === 'synth')!
    expect(track.strip.inserts.map((device) => device.deviceId)).toEqual(['dattorro'])
    // The agent loaded it, so its next edit of the chain is not held up.
    await ok(host, 'update_effect', { channel: 'instrument', index: 0, params: { mix: 0.2 } })
    await ok(host, 'undo')

    await ok(host, 'undo')
    expect(await effectIds(host, 'instrument')).toEqual(['tape-echo', 'fdn-reverb'])
    await ok(host, 'undo')
    expect(await effectIds(host, 'instrument')).toEqual([])
    expect(await refused(host, 'undo')).toBe('There is nothing to undo.')
  })

  it('puts a chain on the live input, which is not on the undo history', async () => {
    const { host } = await audioHost('dattorro', 'tape-echo', 'fdn-reverb')
    expect(await ok(host, 'load_chain', { patchId: 'tape-echo-wash', channel: 'input' })).toEqual({
      loaded: 'Tape echo wash',
      channel: 'input',
      effects: ['tape-echo', 'fdn-reverb'],
    })
    expect(await ok(host, 'load_chain', { patchId: 'long-plate', channel: 'input' })).toMatchObject({
      effects: ['dattorro'],
    })
    expect(await effectIds(host, 'input')).toEqual(['dattorro'])
    expect((await ok(host, 'get_state')).timeline.canUndo).toBe(false)
    expect(await refused(host, 'undo')).toBe('There is nothing to undo.')
  })

  it('loads a made chain as it was saved, bypassed effects and all', async () => {
    const { host } = await audioHost('dattorro', 'tape-echo')
    await ok(host, 'save_chain', DUB_WASH)
    await ok(host, 'load_chain', { patchId: 'made-dub-wash', channel: 'master' })
    const dubWash = (await ok(host, 'get_device', { deviceId: 'tape-echo' })).presets['Dub wash']
    expect((await ok(host, 'get_channel', { channel: 'master' })).effects).toMatchObject([
      { deviceId: 'tape-echo', bypass: false, params: dubWash },
      { deviceId: 'dattorro', bypass: true, params: { mix: 0.3 } },
    ])
    // Deleting the patch leaves what it was loaded onto.
    await ok(host, 'delete_patch', { patchId: 'made-dub-wash' })
    expect(await effectIds(host, 'master')).toEqual(['tape-echo', 'dattorro'])
  })

  it('refuses a preset, a patch there is not, and a sound channel with no sound', async () => {
    const { host } = await audioHost('dattorro')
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
    expect(before.instrument).toEqual({ deviceId: 'sine', params: { gain: 1 } })
    expect(before.effects.map((effect: Result) => effect.deviceId)).toEqual(['tape-echo'])
  })

  it('swaps the instrument when the preset is for another one', async () => {
    const { host, engine } = await audioHost('string-machine', 'tape-echo')
    await ok(host, 'save_preset', {
      name: 'Slow strings',
      category: 'string',
      instrument: { deviceId: 'string-machine', params: { attack: 2, volume: -12 } },
      effects: [{ deviceId: 'tape-echo', preset: 'Discreet' }],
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
    })
    // Every parameter is in it, and the plate the app pins on the master is not.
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

  it('save_chain captures the effects of a sound, without the level trim the app pins there', async () => {
    const { host } = await audioHost('tape-echo')
    await ok(host, 'add_effect', { channel: 'sound', soundId: RAIN.id, deviceId: 'tape-echo', preset: 'Discreet' })
    const saved = await ok(host, 'save_chain', { name: 'Rain echo', channel: 'sound', soundId: RAIN.id })
    expect(saved.effects).toEqual(['tape-echo'])
    const discreet = (await ok(host, 'get_device', { deviceId: 'tape-echo' })).presets.Discreet
    expect((await ok(host, 'get_patch', { patchId: saved.patchId })).effects).toMatchObject([
      { deviceId: 'tape-echo', params: discreet },
    ])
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
