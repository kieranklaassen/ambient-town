// Instrument presets and effect chains: the browser's Presets and Chains
// lists. The factory ones ship with the app; made ones are kept beside them
// and load, preview and delete the same way.

import { capturePatchDevice, type Patch, type PatchDevice } from '@kieranklaassen/live-mix'
import {
  FACTORY_CHAIN_CATEGORIES,
  FACTORY_PRESET_CATEGORIES,
} from '@kieranklaassen/live-mix/dsp'

import { PRESETS } from '@/audio/factory'
import { PACKS, packById } from '@/audio/factory-packs'
import { checkPatch } from '@/audio/made-render'
import { madePatchId } from '@/pages/live/made-library'

import type { AgentHost } from '../host'
import {
  boolean,
  choice,
  fail,
  integer,
  list,
  object,
  string,
  type AgentTool,
} from '../tool'
import { describeEffects } from './devices'
import {
  CHAIN_CATEGORY_IDS,
  CHANNEL_ARGUMENTS,
  PATCH_DEVICE,
  PRESET_CATEGORY_IDS,
  activeSoundOf,
  allPatches,
  describeDevice,
  findDeviceDescriptor,
  findPatch,
  needEngine,
  resolveChannel,
  type PatchEntry,
} from './shared'

const PATCH_ID = string('A preset or chain id from list_patches.')

/** What list_patches calls the factory presets that belong to no pack. */
const FACTORY_PACK = 'factory'

function describePatch(entry: PatchEntry) {
  const { patch, type, made } = entry
  return {
    patchId: patch.id,
    type,
    name: patch.name,
    category: patch.category,
    description: patch.description,
    ...(patch.instrument ? { instrument: patch.instrument.deviceId } : {}),
    effects: patch.effects.map((effect) => effect.deviceId),
    ...(entry.type === 'preset' && entry.pack ? { pack: entry.pack } : {}),
    ...(made ? { made: true } : {}),
  }
}

function checkedPatch<T extends Patch>(host: AgentHost, patch: T): T {
  const problems = checkPatch(patch, describeDevice(host))
  if (problems.length > 0) {
    fail(`The patch will not load: ${problems.map((problem) => `${problem.path} ${problem.message}`).join('; ')}. See get_device for a device's parameters and presets.`)
  }
  return patch
}

/** The id a save writes to: a made patch being replaced, or a new one from the name. */
function saveId(host: AgentHost, type: 'preset' | 'chain', id: string | undefined, name: string): string {
  const taken = new Set(allPatches(host).map((entry) => entry.patch.id))
  if (id === undefined) return madePatchId(name, taken)
  const existing = allPatches(host).find((entry) => entry.patch.id === id)
  if (!existing) fail(`There is no ${type} "${id}" to replace. Leave id out to save a new one.`)
  if (!existing.made) fail(`"${id}" is a factory ${existing.type} and cannot be changed. Leave id out to save yours as a new one.`)
  if (existing.type !== type) fail(`"${id}" is a ${existing.type}, not a ${type}.`)
  return id
}

const SAVE_COMMON = {
  id: string('Replace this made patch instead of saving a new one.'),
  name: string('What the list calls it.', { minLength: 1, maxLength: 60 }),
  description: string('One sentence: what it sounds like and what it is for.', { maxLength: 240 }),
}

export const patchTools: AgentTool[] = [
  {
    name: 'list_patches',
    title: 'List presets and chains',
    description:
      'The instrument presets (an instrument with its settings and effects, loaded onto the Keys channel, "instrument") and effect chains (effects only, loaded onto any channel) in the browser, factory and made. Each has its id, category, a line on how it sounds, and the devices it is built from. There are thousands of presets: narrow with pack, instrument, category or query, and page with offset.',
    area: 'patches',
    input: object({
      type: choice('Only presets, or only chains.', ['preset', 'chain']),
      category: string(
        `Only this category. Presets: ${PRESET_CATEGORY_IDS.join(', ')}. Chains: ${CHAIN_CATEGORY_IDS.join(', ')}.`,
      ),
      pack: string(`Only the presets of this pack, by its id from list_packs; "${FACTORY_PACK}" for the presets that belong to no pack.`),
      instrument: string('Only presets of this instrument, by its device id.'),
      made: boolean('Only made ones (true) or only factory ones (false).'),
      query: string('Only patches whose name, description or devices have every one of these words.'),
      limit: integer('At most this many (default 80).', { minimum: 1, maximum: 400 }),
      offset: integer('Leave out this many from the start, to read on where the last call stopped (default 0).', { minimum: 0 }),
    }),
    readOnly: true,
    run: (
      args: {
        type?: 'preset' | 'chain'
        category?: string
        pack?: string
        instrument?: string
        made?: boolean
        query?: string
        limit?: number
        offset?: number
      },
      host,
    ) => {
      if (args.pack !== undefined && args.pack !== FACTORY_PACK && !packById(args.pack)) {
        fail(`There is no pack "${args.pack}". Call list_packs for the ids there are.`)
      }
      const inPack = (entry: PatchEntry) => {
        if (args.pack === undefined) return true
        if (entry.type !== 'preset' || entry.made) return false
        return args.pack === FACTORY_PACK ? entry.pack === undefined : entry.pack === args.pack
      }
      const words = (args.query ?? '').toLowerCase().split(/\s+/).filter(Boolean)
      const rows = allPatches(host)
        .filter((entry) => !args.type || entry.type === args.type)
        .filter((entry) => !args.category || entry.patch.category === args.category)
        .filter(inPack)
        .filter((entry) => !args.instrument || entry.patch.instrument?.deviceId === args.instrument)
        .filter((entry) => args.made === undefined || entry.made === args.made)
        .map(describePatch)
        .filter((row) => {
          const text = `${row.name} ${row.description} ${row.instrument ?? ''} ${row.effects.join(' ')}`.toLowerCase()
          return words.every((word) => text.includes(word))
        })
      const offset = args.offset ?? 0
      return { total: rows.length, offset, patches: rows.slice(offset, offset + (args.limit ?? 80)) }
    },
  },
  {
    name: 'list_packs',
    title: 'List the preset packs',
    description:
      'The packs of instrument presets: each a hundred presets across every instrument that share one idea of sound, with its id, its name, a line on what it is and how many presets it holds. The Pack bar of the Presets list. list_patches with pack reads one pack\'s presets.',
    area: 'patches',
    input: object({}),
    readOnly: true,
    run: (_args: Record<string, never>, host) => {
      const loaded = new Set(allPatches(host).flatMap((entry) => (entry.type === 'preset' && entry.pack ? [entry.pack] : [])))
      return {
        packs: PACKS.map(({ id, name, description, count }) => ({
          pack: id,
          name,
          description,
          presets: count,
          // False only when the packs could not be fetched (the page is offline): list_patches then has none of its presets.
          ...(loaded.has(id) ? {} : { fetched: false }),
        })),
        factory: { pack: FACTORY_PACK, name: 'Factory', presets: PRESETS.length },
      }
    },
  },
  {
    name: 'get_patch',
    title: 'Read a preset or chain',
    description:
      'One preset or chain in full: its instrument and every effect with the preset and parameter values each is loaded with. A good starting point to copy into create_sound, save_preset or save_chain.',
    area: 'patches',
    input: object({ patchId: PATCH_ID }, ['patchId']),
    readOnly: true,
    run: (args: { patchId: string }, host) => {
      const entry = findPatch(host, args.patchId)
      return {
        ...describePatch(entry),
        instrument: entry.patch.instrument ?? null,
        effects: entry.patch.effects,
      }
    },
  },
  {
    name: 'load_preset',
    title: 'Load a preset',
    description:
      'Loads an instrument preset: its instrument with its settings goes under the keys and its effects replace the ones on the Keys channel ("instrument"). A click on a row of the Presets list. The device strip switches to that channel to show it. Saved with the arrangement, and one undo step.',
    area: 'patches',
    input: object({ patchId: PATCH_ID }, ['patchId']),
    needsAudio: true,
    run: async (args: { patchId: string }, host) => {
      const engine = needEngine(host)
      const { patch, type } = findPatch(host, args.patchId)
      if (type !== 'preset') fail(`"${args.patchId}" is an effect chain: load it with load_chain.`)
      if (host.state().instrumentLoadingId !== null) fail('Another instrument is still loading. Try again in a moment.')
      await host.loadPreset(patch)
      await host.settle()
      const error = host.state().patchError
      if (error) fail(`The preset did not load: ${error}`)
      if (engine.instrumentId !== patch.instrument?.deviceId) fail('The preset did not load: another load took over.')
      return {
        loaded: patch.name,
        instrument: engine.instrumentId,
        effects: describeEffects(engine, engine.effectHost('instrument')!).map((effect) => effect.deviceId),
      }
    },
  },
  {
    name: 'load_chain',
    title: 'Load a chain',
    description:
      'Puts an effect chain on a channel in place of the effects it has: a click on a row of the Chains list, with "Onto" set to the channel. On the instrument, a sound or the master it is saved with the arrangement and one undo step.',
    area: 'patches',
    input: object({ patchId: PATCH_ID, ...CHANNEL_ARGUMENTS }, ['patchId', 'channel']),
    needsAudio: true,
    run: async (
      args: { patchId: string; channel: 'instrument' | 'sound' | 'input' | 'master'; soundId?: number },
      host,
    ) => {
      const engine = needEngine(host)
      const { patch, type } = findPatch(host, args.patchId)
      if (type !== 'chain') fail(`"${args.patchId}" is an instrument preset: load it with load_preset.`)
      const resolved = await resolveChannel(host, args)
      await host.loadChain(patch, args.channel, resolved.sound ? activeSoundOf(host, resolved.sound) : null)
      await engine.whenRendered()
      await host.settle()
      const error = host.state().patchError
      if (error) fail(`The chain did not load: ${error}`)
      const target = engine.effectHost(args.channel, resolved.sound?.id ?? null) ?? resolved.target
      const effects = describeEffects(engine, target).map((effect) => effect.deviceId)
      // The engine only logs a device it could not make; the chain it was to be in says so.
      const missing = patch.effects.map((effect) => effect.deviceId).filter((deviceId) => !effects.includes(deviceId))
      if (missing.length > 0) {
        fail(`The chain loaded without ${missing.join(', ')}: the engine could not make ${missing.length === 1 ? 'it' : 'them'} here. The channel now has ${effects.join(', ') || 'no effects'}.`)
      }
      return { loaded: patch.name, channel: args.channel, effects }
    },
  },
  {
    name: 'audition_patch',
    title: 'Preview a preset or chain',
    description:
      'Plays eight seconds of a preset or a chain beside the session without loading anything: its Play button. A chain is heard on the sound the Strokes channel ("sound") shows, else on a dry electric piano. stop_audition stops it.',
    area: 'patches',
    input: object({ patchId: PATCH_ID }, ['patchId']),
    needsAudio: true,
    run: async (args: { patchId: string }, host) => {
      needEngine(host)
      const { patch, type } = findPatch(host, args.patchId)
      if (type === 'preset') host.previewPreset(patch)
      else host.previewChain(patch)
      await host.settle()
      return { previewing: patch.name, type }
    },
  },
  {
    name: 'save_preset',
    title: 'Save an instrument preset',
    description:
      'Keeps an instrument preset in the Presets list under "Made". Either describe it (instrument with params, then effects), or leave instrument out to capture what is on the Keys channel ("instrument") right now, knobs as they stand. Give id to replace a made preset.',
    area: 'patches',
    input: object(
      {
        ...SAVE_COMMON,
        category: choice(
          'Where it sorts, and which phrase its preview plays.',
          FACTORY_PRESET_CATEGORIES.map((category) => category.id),
        ),
        instrument: PATCH_DEVICE,
        effects: list('Effects after the instrument, in signal order.', PATCH_DEVICE, { maxItems: 12 }),
      },
      ['name'],
    ),
    run: async (
      args: {
        id?: string
        name: string
        description?: string
        category?: string
        instrument?: PatchDevice
        effects?: PatchDevice[]
      },
      host,
    ) => {
      let instrument = args.instrument
      let effects = args.effects
      if (!instrument) {
        const engine = needEngine(host)
        instrument = capturePatchDevice(engine.synth.device)
        effects ??= engine.effectHost('instrument')!.host.inserts.map(capturePatchDevice)
      }
      if (findDeviceDescriptor(host, instrument.deviceId).category !== 'instrument') {
        fail(`"${instrument.deviceId}" is an effect. A preset needs an instrument; an effects-only patch is saved with save_chain.`)
      }
      const patch = checkedPatch(host, {
        id: saveId(host, 'preset', args.id, args.name),
        name: args.name,
        category: args.category ?? (args.id ? host.made.preset(args.id)?.category : undefined) ?? 'pad',
        description: args.description ?? (args.id ? host.made.preset(args.id)?.description : undefined) ?? '',
        instrument,
        effects: effects ?? [],
      })
      host.made.savePatch(patch)
      host.showBrowser({ mode: 'presets' })
      await host.settle()
      return { ...describePatch({ patch, type: 'preset', made: true }), where: 'Browser, Presets, Made' }
    },
  },
  {
    name: 'save_chain',
    title: 'Save an effect chain',
    description:
      'Keeps an effect chain in the Chains list under "Made". Either list its effects, or leave effects out and name a channel to capture the effects on it right now. Give id to replace a made chain.',
    area: 'patches',
    input: object(
      {
        ...SAVE_COMMON,
        category: choice(
          'Where it sorts.',
          FACTORY_CHAIN_CATEGORIES.map((category) => category.id),
        ),
        effects: list('The effects in signal order.', PATCH_DEVICE, { minItems: 1, maxItems: 12 }),
        ...CHANNEL_ARGUMENTS,
      },
      ['name'],
    ),
    run: async (
      args: {
        id?: string
        name: string
        description?: string
        category?: string
        effects?: PatchDevice[]
        channel?: 'instrument' | 'sound' | 'input' | 'master'
        soundId?: number
      },
      host,
    ) => {
      let effects = args.effects
      if (!effects) {
        if (!args.channel) fail('Give effects, or a channel to capture the effects from.')
        const { target } = await resolveChannel(host, { channel: args.channel, soundId: args.soundId })
        effects = target.host.inserts.slice(target.pinned).map(capturePatchDevice)
        if (effects.length === 0) fail(`The ${args.channel} channel has no effects to capture.`)
      }
      const patch = checkedPatch(host, {
        id: saveId(host, 'chain', args.id, args.name),
        name: args.name,
        category: args.category ?? (args.id ? host.made.chain(args.id)?.category : undefined) ?? 'space',
        description: args.description ?? (args.id ? host.made.chain(args.id)?.description : undefined) ?? '',
        effects,
      })
      host.made.savePatch(patch)
      host.showBrowser({ mode: 'chains' })
      await host.settle()
      return { ...describePatch({ patch, type: 'chain', made: true }), where: 'Browser, Chains, Made' }
    },
  },
  {
    name: 'delete_patch',
    title: 'Delete a made preset or chain',
    description:
      'Removes a made preset or chain from its list: the × on its row. Factory ones cannot be removed. What it was loaded onto keeps its devices. Ask the person before deleting one you did not make in this conversation.',
    area: 'patches',
    input: object({ patchId: PATCH_ID }, ['patchId']),
    consequential: true,
    run: async (args: { patchId: string }, host) => {
      const entry = findPatch(host, args.patchId)
      if (!entry.made) fail(`"${entry.patch.name}" is a factory ${entry.type} and cannot be deleted.`)
      host.made.removePatch(entry.patch.id)
      await host.settle()
      return { deleted: entry.patch.name }
    },
  },
]
