// Instrument presets and effect chains: the browser's Presets and Chains
// lists. The factory ones ship with the app; made ones are kept beside them
// and load, preview and delete the same way. Nothing that makes one through
// these tools can hear it, so a patch is measured when it is saved, and can
// be measured before (patch-meter.ts).

import { AGENT_AUTHOR, capturePatchDevice, type Patch, type PatchDevice, type PatchMaker, type PlanarAudio } from '@kieranklaassen/live-mix'
import {
  CHAIN_PREVIEW_INPUT_SECONDS,
  FACTORY_CHAIN_CATEGORIES,
  FACTORY_PRESET_CATEGORIES,
  type KeyTuningId,
} from '@kieranklaassen/live-mix/dsp'

import { masterChainPinned } from '@/audio/arrangement-score'
import { withCurrentPatchIds } from '@/audio/device-ids'
import { devicesWords, wordsAnswer } from '@/audio/device-words'
import { CHAINS, PRESETS, describeFactoryDevice, planarFromSample, presetPhrase, type PresetPatch } from '@/audio/factory'
import { PACKS, PACK_SHELVES, packById, packChainsArrived, packPresets } from '@/audio/factory-packs'
import { FACTORY_SAMPLES, soundPacksArrived } from '@/audio/factory-sounds'
import { checkPatch, playsSample, type PatchProblem } from '@/audio/made-render'
import {
  DRY_CHAIN,
  TRIAL_SECONDS,
  TRIAL_SILENCE_DB,
  chainEffect,
  chainProblems,
  presetProblems,
  readTrial,
  renderTrial,
  trialReleaseSec,
  type PatchReading,
} from '@/audio/patch-meter'
import { madePatchId } from '@/pages/live/made-library'

import type { AgentHost } from '../host'
import {
  boolean,
  choice,
  fail,
  integer,
  list,
  object,
  round,
  string,
  type AgentTool,
} from '../tool'
import { describeEffects } from './devices'
import {
  AUDIO_OFF,
  CHAIN_CATEGORY_IDS,
  CHANNEL_ARGUMENTS,
  PATCH_DEVICE,
  PRESET_CATEGORY_IDS,
  SOUND_ID,
  activeSoundOf,
  allPatches,
  describeDevice,
  describePickable,
  findDeviceDescriptor,
  findPatch,
  findSound,
  needEngine,
  needName,
  resolveChannel,
  type PatchEntry,
} from './shared'

const PATCH_ID = string('A preset or chain id from list_patches.')

/** What list_patches calls the factory presets and chains that belong to no pack. */
const FACTORY_PACK = 'factory'

/** What list_patches adds when the packs' presets, or their chains, are not here to list. The runner asked for them before the tool ran (run.ts), so they could not be fetched. */
const notFetched = (what: string) =>
  `The ${what} of the packs could not be fetched (the page is offline, or has to be reloaded to fetch them), so none of them is listed. The factory ${what} are, under pack "${FACTORY_PACK}".`

function describePatch(entry: PatchEntry) {
  const { patch, type, made } = entry
  return {
    patchId: patch.id,
    type,
    name: patch.name,
    category: patch.category,
    description: patch.description,
    ...(patch.instrument ? { instrument: patch.instrument.deviceId } : {}),
    ...(patch.maker ? { noteMaker: patch.maker.makerId } : {}),
    ...(patch.tuning ? { tuning: patch.tuning } : {}),
    effects: patch.effects.map((effect) => effect.deviceId),
    ...(entry.pack ? { pack: entry.pack } : {}),
    ...(entry.direction ? { direction: entry.direction } : {}),
    ...(made ? { made: true } : {}),
  }
}

/**
 * The knobs a patch names of a hosted plug-in. A plug-in says its knobs once it is loaded, and the
 * engine loads no preset or chain that names a parameter its device does not list: kept, such a
 * patch could never be loaded. One that names the plug-in alone loads it as it comes.
 */
function pluginKnobs(host: AgentHost, patch: Pick<Patch, 'instrument' | 'effects'>): PatchProblem[] {
  const describe = describeDevice(host)
  const named: [string, PatchDevice][] = patch.effects.map((effect, index) => [`effects[${index}]`, effect])
  if (patch.instrument) named.unshift(['instrument', patch.instrument])
  return named
    .filter(([, device]) => describe(device.deviceId)?.dynamicParams && Object.keys(device.params ?? {}).length > 0)
    .map(([path, device]) => ({
      path: `${path}.params`,
      message: `"${device.deviceId}" is a hosted plug-in, and a preset or chain cannot keep a plug-in's settings: without params it is kept as it comes`,
    }))
}

/** The patch, checked, with a device named by an id it had before it was renamed under the id of today. */
function checkedPatch<T extends Patch>(host: AgentHost, patch: T): T {
  const problems = [...checkPatch(patch, describePickable(host)), ...pluginKnobs(host, patch)]
  if (problems.length > 0) {
    fail(`The patch will not load: ${problems.map((problem) => `${problem.path} ${problem.message}`).join('; ')}. See get_device for a device's parameters and presets.`)
  }
  return withCurrentPatchIds(patch)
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

/** A new patch under an id that is still free now it has been tried: another of its name may have been kept in that time. */
function underFreeId<T extends Patch>(host: AgentHost, type: 'preset' | 'chain', id: string | undefined, patch: T): T {
  return id === undefined ? { ...patch, id: saveId(host, type, undefined, patch.name) } : patch
}

/** Refuses a save over a made patch that was deleted while the save was tried: keeping it would bring that patch back. */
function stillToReplace(host: AgentHost, type: 'preset' | 'chain', id: string | undefined): void {
  if (id === undefined) return
  if (type === 'preset' ? host.made.preset(id) : host.made.chain(id)) return
  fail(`The ${type} "${id}" was deleted while its replacement was tried, so nothing was kept. Leave id out to save a new one.`)
}

// Measuring -------------------------------------------------------------------------

/** What a patch was tried on and how it read: the numbers a result carries. */
interface Measured {
  /** What it played or was fed, in words. */
  on: string
  peakDb: number
  loudestDb: number
  attackSec: number
  /** Null when it still rang where the trial ended: `ringsLongerThanSec` says how long that was. */
  ringSec: number | null
  ringsLongerThanSec?: number
  brightnessHz: number
  /** Null for mono. */
  widthDb: number | null
  /** A chain: the dry sound it was fed, to set its own numbers against. */
  dry?: { levelChangeDb: number; brightnessHz: number; widthDb: number | null }
  /** Where it is outside what the factory patches keep to; empty when it would pass as one of them. */
  problems: string[]
}

/** A trial that could not be run here, and why. */
interface Unmeasured {
  unmeasured: string
}

function isPresetPatch(patch: Patch): patch is PresetPatch {
  return patch.instrument !== undefined
}

/** The sound a trial runs on: decoded by the engine, at its rate. */
async function trialSound(host: AgentHost, soundId: number, seconds: number): Promise<{ soundId: number; audio: PlanarAudio; name: string }> {
  const sound = findSound(host, soundId)
  if (!host.engine()) fail(`Measuring on "${sound.name}" needs it decoded. ${AUDIO_OFF}`)
  const loaded =
    (await host.loadSample(sound.id, sound.url)) ?? fail(`"${sound.name}" could not be loaded.`)
  return { soundId: sound.id, audio: planarFromSample(loaded.buffer, seconds), name: sound.name }
}

function trialAudio(host: AgentHost, patch: Patch, feed?: { soundId: number; audio: PlanarAudio }): Promise<PlanarAudio> {
  return (
    host.renderTrial?.(patch, feed) ??
    renderTrial(patch, host.renderContext(), isPresetPatch(patch) ? { sample: feed?.audio } : { input: feed?.audio })
  )
}

function readingNumbers(reading: PatchReading) {
  return {
    peakDb: round(reading.peakDb, 1),
    loudestDb: round(reading.loudestDb, 1),
    attackSec: round(reading.attackSec, 2),
    ringSec: reading.ringSec === null ? null : round(reading.ringSec, 2),
    ...(reading.ringsPastSec === undefined ? {} : { ringsLongerThanSec: round(reading.ringsPastSec, 1) }),
    brightnessHz: Math.round(reading.brightnessHz),
    widthDb: reading.widthDb === null ? null : round(reading.widthDb, 1),
  }
}

/**
 * Tries a patch and reads it: a preset on the phrase of its category, a
 * chain on a dry electric piano, or either on `soundId`. A patch the app
 * cannot render offline (a plug-in in it, a sample instrument with nothing
 * to play) comes back unmeasured, with the reason.
 */
async function measurePatch(host: AgentHost, patch: Patch, soundId?: number): Promise<{ measured: Measured; silent: boolean } | Unmeasured> {
  const devices = patch.instrument ? [patch.instrument, ...patch.effects] : patch.effects
  const outside = devices.map((device) => device.deviceId).filter((deviceId) => !describeFactoryDevice(deviceId))
  if (outside.length > 0) {
    return { unmeasured: `${outside.join(', ')} ${outside.length === 1 ? 'runs' : 'run'} on a channel only, and a patch is measured from a render made beside the session.` }
  }
  if (isPresetPatch(patch)) {
    // A granular synth or a sampler is tried on the sound named, else on the brush, as it will play once loaded.
    const brush = host.state().brush
    const plays = playsSample(patch) ? (soundId ?? (host.engine() ? brush?.id : undefined)) : undefined
    if (playsSample(patch) && plays === undefined) {
      return { unmeasured: `${patch.instrument.deviceId} plays a sample and there is none to play: give soundId, with audio running.` }
    }
    const feed = plays === undefined ? undefined : await trialSound(host, plays, Infinity)
    const reading = readTrial(await trialAudio(host, patch, feed), trialReleaseSec(patch))
    const phrase = presetPhrase(patch)
    return {
      silent: reading.peakDb < TRIAL_SILENCE_DB,
      measured: {
        on: `${'preview' in patch && typeof patch.preview === 'object' ? 'a phrase of its own' : `the ${patch.category} phrase`} (${phrase.notes.length} ${phrase.notes.length === 1 ? 'note' : 'notes'}, let go by ${round(trialReleaseSec(patch), 1)} s)${feed ? ` playing "${feed.name}"` : ''}, ${TRIAL_SECONDS} s`,
        ...readingNumbers(reading),
        problems: presetProblems(reading),
      },
    }
  }
  const feed = soundId === undefined ? undefined : await trialSound(host, soundId, CHAIN_PREVIEW_INPUT_SECONDS)
  const release = trialReleaseSec(patch, { input: feed?.audio })
  const [wet, dry] = await Promise.all([trialAudio(host, patch, feed), trialAudio(host, DRY_CHAIN, feed)])
  const reading = readTrial(wet, release)
  const dryReading = readTrial(dry, release)
  const effect = chainEffect(wet, dry, reading, dryReading)
  return {
    silent: reading.peakDb < TRIAL_SILENCE_DB,
    measured: {
      on: `${feed ? `"${feed.name}"` : 'a dry electric piano'} for ${round(release, 1)} s, then left to ring to ${TRIAL_SECONDS} s`,
      ...readingNumbers(reading),
      dry: {
        levelChangeDb: round(effect.levelChangeDb, 1),
        brightnessHz: Math.round(effect.dryBrightnessHz),
        widthDb: effect.dryWidthDb === null ? null : round(effect.dryWidthDb, 1),
      },
      problems: chainProblems(reading, effect),
    },
  }
}

/** Measures a patch about to be kept, and refuses one nothing comes out of. */
async function measuredToKeep(host: AgentHost, patch: Patch, type: 'preset' | 'chain', soundId?: number): Promise<Measured | Unmeasured> {
  let tried: Awaited<ReturnType<typeof measurePatch>>
  try {
    tried = await measurePatch(host, patch, soundId)
  } catch (error) {
    // The patch is sound (it was checked); what failed is the trial, and that does not stand in the way of keeping it.
    return { unmeasured: `The trial failed: ${error instanceof Error ? error.message : String(error)}` }
  }
  if ('unmeasured' in tried) return tried
  if (tried.silent) {
    fail(`The ${type} is silent on ${tried.measured.on}, so it was not kept. ${tried.measured.problems[0]}`)
  }
  return tried.measured
}

const MEASURED =
  'It comes back measured, since you cannot hear it: "measured" has level, attack, ring, brightness and width on a known phrase, and "problems" says where it is outside what the factory patches keep to (empty when it would pass as one). One nothing comes out of is refused. To change it, save again with its id.'

const SAVE_COMMON = {
  id: string('Replace this made patch instead of saving a new one.'),
  name: string('What the list calls it.', { minLength: 1, maxLength: 60 }),
  description: string('One sentence: what it sounds like and what it is for.', { maxLength: 240 }),
}

/** What one answer holds of a list, in characters: under what the chat cuts a result at, which would end it in the middle of a row. */
const ANSWER_CHARS = 47_000

function asMuchAsFits<T>(rows: readonly T[]): T[] {
  let room = ANSWER_CHARS
  const end = rows.findIndex((row) => (room -= JSON.stringify(row).length + 1) < 0)
  return end < 0 ? [...rows] : rows.slice(0, end)
}

export const patchTools: AgentTool[] = [
  {
    name: 'list_patches',
    title: 'List presets and chains',
    description:
      'The instrument presets (an instrument with its settings and effects, loaded onto the Keys channel, "instrument") and effect chains (effects only, loaded onto any channel) in the browser, factory and made. Each has its id, category, a line on how it sounds, the devices it is built from and, for one of a pack, the pack and its direction there. There are thousands: narrow them, and read on with offset at next. When the packs\' could not be fetched (the page is offline) a note says so, and none of them is listed.',
    area: 'patches',
    input: object({
      type: choice('Only presets, or only chains.', ['preset', 'chain']),
      category: string(
        `Only this category. Presets: ${PRESET_CATEGORY_IDS.join(', ')}. Chains: ${CHAIN_CATEGORY_IDS.join(', ')}.`,
      ),
      pack: string(`Only the presets and chains of this pack, by its id from list_packs; "${FACTORY_PACK}" for the factory ones that belong to no pack. With type, only its presets or only its chains.`),
      direction: string('Only this direction of an instrument\'s pack, as list_packs names it.'),
      instrument: string('Only presets of this instrument, by its device id.'),
      made: boolean('Only made ones (true) or only factory ones (false).'),
      query: string('Only patches whose name, description or devices (by id, or by what they are asked for by: binaural, brainwave, theta, sleep) have every one of these words.'),
      limit: integer('At most this many (default 80).', { minimum: 1, maximum: 400 }),
      offset: integer('Leave out this many from the start, to read on where the last call stopped (default 0).', { minimum: 0 }),
    }),
    readOnly: true,
    run: (
      args: {
        type?: 'preset' | 'chain'
        category?: string
        pack?: string
        direction?: string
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
      const direction = args.direction?.toLowerCase()
      if (direction !== undefined) {
        const of = packById(args.pack ?? '')
        const there = (of ? [of] : PACKS).flatMap((pack) => pack.directions ?? [])
        if (!there.some(({ name }) => name.toLowerCase() === direction)) {
          fail(`There is no direction "${args.direction}"${of ? ` in ${of.name}` : ''}. ${of && there.length > 0 ? `It has ${there.map(({ name }) => name).join(', ')}.` : 'list_packs gives the directions of an instrument\'s pack.'}`)
        }
      }
      const inPack = (entry: PatchEntry) => {
        if (args.pack === undefined) return true
        // A made preset or chain is of no pack and is not a factory one either.
        if (entry.made) return false
        return args.pack === FACTORY_PACK ? entry.pack === undefined : entry.pack === args.pack
      }
      const words = (args.query ?? '').toLowerCase().split(/\s+/).filter(Boolean)
      const entries = allPatches(host)
        .filter((entry) => !args.type || entry.type === args.type)
        .filter((entry) => !args.category || entry.patch.category === args.category)
        .filter(inPack)
        .filter((entry) => direction === undefined || entry.direction?.toLowerCase() === direction)
        .filter((entry) => !args.instrument || entry.patch.instrument?.deviceId === args.instrument)
        .filter((entry) => args.made === undefined || entry.made === args.made)
        .filter((entry) => {
          if (words.length === 0) return true
          const row = describePatch(entry)
          const asked = devicesWords([...(row.instrument ? [row.instrument] : []), ...row.effects])
          const text = `${row.name} ${row.description} ${row.instrument ?? ''} ${row.effects.join(' ')}`.toLowerCase()
          return words.every((word) => text.includes(word) || wordsAnswer(asked, word))
        })
      const offset = args.offset ?? 0
      // A pack's presets or chains were asked for, alone or among the rest, and are not here: said, where the list alone would say the pack holds none.
      const ofPacks = PACKS.length > 0 && args.pack !== FACTORY_PACK && args.made !== true
      // What the other arguments leave to list: a category is the presets' or the chains', and a chain has no instrument and no direction.
      const inCategory = (ids: readonly string[]) => args.category === undefined || ids.some((id) => id === args.category)
      const presetsAsked = args.type !== 'chain' && inCategory(PRESET_CATEGORY_IDS)
      const chainsAsked = args.type !== 'preset' && args.instrument === undefined && direction === undefined && inCategory(CHAIN_CATEGORY_IDS)
      const lacking = [
        ...(ofPacks && presetsAsked && packPresets().length === 0 ? ['presets'] : []),
        ...(ofPacks && chainsAsked && PACKS.some((pack) => pack.chains > 0) && !packChainsArrived() ? ['chains'] : []),
      ]
      const patches = asMuchAsFits(entries.slice(offset, offset + (args.limit ?? 80)).map(describePatch))
      const next = offset + patches.length
      return {
        total: entries.length,
        offset,
        patches,
        ...(patches.length > 0 && next < entries.length ? { next } : {}),
        ...(lacking.length > 0 ? { note: notFetched(lacking.join(' and ')) } : {}),
      }
    },
  },
  {
    name: 'list_packs',
    title: 'List the packs',
    description:
      'The packs: each a hundred instrument presets that share one idea and, for a pack that has them, a hundred factory sounds played on those presets and effect chains in the same idea. A pack stands on a shelf: scenes (a place or a mood, on every instrument), harmony, melody, time (rhythm and meter) or hands (what is done on an instrument), and those have presets alone, each heard in Play on a phrase that shows the idea. A pack on the shelf instruments is one instrument\'s own presets, five hundred or 250, in ten directions. Each has its id, its name, its shelf, a line on what it is and how many presets, sounds and chains it holds, and an instrument\'s pack its instrument and its directions with how many presets each has. There are many: narrow with shelf, instrument or query, and page with offset. The Pack bars of the Presets list, of the Chains list and of the Factory sounds. list_patches with pack reads one pack\'s presets and chains (type narrows it to either), list_sounds with pack its sounds. A pack whose presets could not be fetched (the page is offline) says fetched false, one whose sounds could not says soundsFetched false, and one whose chains could not says chainsFetched false: list_patches or list_sounds then has none of them, whatever number the pack holds, and says so in a note.',
    area: 'patches',
    input: object({
      shelf: choice('Only the packs of this shelf.', PACK_SHELVES.map((shelf) => shelf.id)),
      instrument: string('Only the pack of this instrument\'s own presets, by its device id. Not every instrument has one.'),
      query: string('Only packs whose name, id, line or directions have every one of these words: "fourths", "bells", "canon".'),
      limit: integer('At most this many (default 60).', { minimum: 1, maximum: 200 }),
      offset: integer('Leave out this many from the start, to read on where the last call stopped (default 0).', { minimum: 0 }),
    }),
    readOnly: true,
    run: (args: { shelf?: string; instrument?: string; query?: string; limit?: number; offset?: number }, host) => {
      const words = (args.query ?? '').toLowerCase().split(/\s+/).filter(Boolean)
      const asked = PACKS.filter(
        (pack) => (!args.shelf || pack.shelf === args.shelf) && (!args.instrument || pack.instrument === args.instrument),
      ).filter((pack) => {
        const text = `${pack.name} ${pack.id} ${pack.description} ${pack.directions?.map(({ name }) => name).join(' ') ?? ''}`.toLowerCase()
        return words.every((word) => text.includes(word))
      })
      const offset = args.offset ?? 0
      const loaded = new Set(allPatches(host).flatMap((entry) => (entry.type === 'preset' && entry.pack ? [entry.pack] : [])))
      return {
        total: asked.length,
        offset,
        packs: asMuchAsFits(asked.slice(offset, offset + (args.limit ?? 60)).map(({ id, name, description, shelf, count, instrument, directions, sounds, chains }) => ({
          pack: id,
          name,
          shelf,
          description,
          presets: count,
          ...(instrument ? { instrument, directions: Object.fromEntries(directions?.map(({ name, count }) => [name, count]) ?? []) } : {}),
          sounds,
          chains,
          // False only when the packs could not be fetched (the page is offline): list_patches then has none of its presets.
          ...(loaded.has(id) ? {} : { fetched: false }),
          // The sounds come in a fetch of their own, which may fail where the presets' did not: list_sounds then has none of the pack's.
          ...(sounds > 0 && !soundPacksArrived() ? { soundsFetched: false } : {}),
          // So do the chains: list_patches then has none of the pack's chains.
          ...(chains > 0 && !packChainsArrived() ? { chainsFetched: false } : {}),
        }))),
        factory: { pack: FACTORY_PACK, name: 'Factory', presets: PRESETS.length, sounds: FACTORY_SAMPLES.length, chains: CHAINS.length },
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
      'Loads an instrument preset: its instrument with its settings goes under the keys and its effects replace the ones on the Keys channel ("instrument"). A click on a row of the Presets list. The bottom bar switches to that channel to show it. Saved with the arrangement, and one undo step.',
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
      'Puts an effect chain on a channel in place of the effects it has: a click on a row of the Chains list, with "Onto" set to the channel. It is saved with the arrangement and one undo step. On the master a plate reverb that is first stays first, and the limiter stays, last, after the chain; a chain that brings a limiter of its own puts that one in its place, and the Auto gain the piece\'s limiter had goes over to it unless the chain names its own, so the piece is not dropped by what Auto gain had added.',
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
      // The page loads one chain at a time: one asked for meanwhile did not run, and the channel is not this call's to read.
      if (!(await host.loadChain(patch, args.channel, resolved.sound ? activeSoundOf(host, resolved.sound) : null))) {
        fail('Another chain is still loading. Try again in a moment.')
      }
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
    name: 'add_chain',
    title: 'Add a chain',
    description:
      'Adds an effect chain\'s effects to a channel after the effects it has, in the chain\'s order, and takes nothing off: the Add chain cell at the end of a chain in the bottom bar, a row on the Chains side of its list, or one of its recent chains. load_chain puts a chain in the place of what is there instead. It is saved with the arrangement, and one undo step takes the whole chain back. On the master, while its limiter is the last thing there, the effects go in front of it and a chain that ends in an Ambient Limiter of its own, the kind the master keeps, is added without it. A limiter of another kind is one of the chain\'s effects and goes in with them.',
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
      const sampleId = resolved.sound?.id ?? null
      const before = describeEffects(engine, resolved.target).length
      // What the engine refuses (an effect this build cannot make, a limiter alone on the master, a control the person holds) it says in a sentence.
      const added = await engine
        .addChain(args.channel, patch, sampleId, AGENT_AUTHOR)
        .catch((error: unknown) => fail(error instanceof Error ? error.message : String(error)))
      await host.settle()
      if (!added) {
        fail(`"${patch.name}" was undone or taken out while it was being made: none of it is in the chain, and there is nothing of it to undo.`)
      }
      const target = engine.effectHost(args.channel, sampleId) ?? resolved.target
      const effects = describeEffects(engine, target).map((effect) => effect.deviceId)
      return { added: patch.name, channel: args.channel, count: effects.length - before, effects }
    },
  },
  {
    name: 'audition_patch',
    title: 'Preview a preset or chain',
    description:
      'Plays eight seconds of a preset or a chain beside the session without loading anything: its Play button. A chain is heard on the sound the Sound channel ("sound") shows, else on a dry electric piano. stop_audition stops it.',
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
    name: 'measure_patch',
    title: 'Measure a preset or chain',
    description:
      `What a preset or a chain sounds like, in numbers, since you cannot hear it. Give patchId for one in the lists (a factory one of the same category is a reference to set your own against), or describe one (instrument and effects, or effects alone) to try it before you save it. A preset plays the phrase of its category for ${TRIAL_SECONDS} seconds as it leaves the patch; a chain is fed six seconds of a dry electric piano, or of soundId, and left to ring. Comes back with peak and loudest level in dBFS, attackSec, ringSec (how long it sounds on after the last note is let go; null with ringsLongerThanSec when it outlasts the trial), brightnessHz (where its energy sits: most factory presets run from about 150, dark, to 1,900, bright, with 550 in the middle), widthDb (side against mid: null is mono, most factory presets run from -22 to -3, above 0 it thins out on one speaker), for a chain "dry" (what it was fed, and how much louder it came out), and "problems": where it is outside what the factory patches keep to. Changes nothing.`,
    area: 'patches',
    input: object({
      patchId: { ...PATCH_ID, description: 'Measure this preset or chain from list_patches. Instead of instrument and effects.' },
      instrument: { ...PATCH_DEVICE, description: 'Try a preset not saved yet: its instrument. Leave out, with effects, to try a chain.' },
      effects: list('The effects of the patch being tried, in signal order.', PATCH_DEVICE, { maxItems: 12 }),
      category: string(
        `For a preset being tried: its category, which decides the phrase it plays (${PRESET_CATEGORY_IDS.join(', ')}; default pad).`,
      ),
      soundId: {
        ...SOUND_ID,
        description: 'The sound a chain is fed instead of the dry piano, or the one a sample instrument (granular, sampler) plays. Needs audio running.',
      },
    }),
    readOnly: true,
    run: async (
      args: { patchId?: string; instrument?: PatchDevice; effects?: PatchDevice[]; category?: string; soundId?: number },
      host,
    ) => {
      const described = args.instrument !== undefined || args.effects !== undefined
      if (args.patchId !== undefined && described) fail('Give patchId, or instrument and effects, not both.')
      let entry: { patch: Patch; type: 'preset' | 'chain' }
      if (args.patchId !== undefined) {
        entry = findPatch(host, args.patchId)
      } else {
        if (!args.instrument && (args.effects ?? []).length === 0) {
          fail('Nothing to measure: give patchId, or an instrument, or effects.')
        }
        if (args.instrument && !PRESET_CATEGORY_IDS.includes(args.category ?? 'pad')) {
          fail(`There is no preset category "${args.category}". The categories are ${PRESET_CATEGORY_IDS.join(', ')}.`)
        }
        const patch = checkedPatch(host, {
          id: 'trial',
          name: 'Trial',
          category: args.instrument ? (args.category ?? 'pad') : 'trial',
          description: '',
          ...(args.instrument ? { instrument: args.instrument } : {}),
          effects: args.effects ?? [],
        })
        entry = { patch, type: args.instrument ? 'preset' : 'chain' }
      }
      const tried = await measurePatch(host, entry.patch, args.soundId)
      if ('unmeasured' in tried) fail(`It cannot be measured: ${tried.unmeasured}`)
      return {
        ...(args.patchId !== undefined ? { patchId: entry.patch.id, name: entry.patch.name } : {}),
        type: entry.type,
        ...(isPresetPatch(entry.patch) ? { category: entry.patch.category } : {}),
        measured: tried.measured,
      }
    },
  },
  {
    name: 'save_preset',
    title: 'Save an instrument preset',
    description:
      `Makes an instrument preset and keeps it in the Presets list under "Made": the person's own sound for an instrument, with its effects. Either describe it (instrument with params, then effects), or leave instrument out to capture what is on the Keys channel ("instrument") now, its note maker too. Give id to replace a made preset. ${MEASURED}`,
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
        soundId: {
          ...SOUND_ID,
          description: 'The sound a sample instrument (granular, sampler) plays while it is measured. Needs audio running.',
        },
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
        soundId?: number
      },
      host,
    ) => {
      needName(args.name)
      let instrument = args.instrument
      let effects = args.effects
      let maker: PatchMaker | null = null
      let tuning: KeyTuningId | undefined
      if (!instrument) {
        const engine = needEngine(host)
        instrument = capturePatchDevice(engine.synth.device)
        effects ??= engine.ownEffects('instrument').map(capturePatchDevice)
        // What stands in front of the instrument is of the sound as it is: captured with it.
        maker = engine.maker
        tuning = engine.ownKeysTuning
      }
      if (findDeviceDescriptor(host, instrument.deviceId).category !== 'instrument') {
        fail(`"${instrument.deviceId}" is an effect. A preset needs an instrument; an effects-only patch is saved with save_chain.`)
      }
      const tried = checkedPatch(host, {
        id: saveId(host, 'preset', args.id, args.name),
        name: args.name,
        category: args.category ?? (args.id ? host.made.preset(args.id)?.category : undefined) ?? 'pad',
        description: args.description ?? (args.id ? host.made.preset(args.id)?.description : undefined) ?? '',
        instrument,
        ...(maker ? { maker } : {}),
        ...(tuning ? { tuning } : {}),
        effects: effects ?? [],
      })
      const measured = await measuredToKeep(host, tried, 'preset', args.soundId)
      stillToReplace(host, 'preset', args.id)
      const patch = underFreeId(host, 'preset', args.id, tried)
      host.made.savePatch(patch)
      host.showBrowser({ mode: 'presets' })
      await host.settle()
      return {
        ...describePatch({ patch, type: 'preset', made: true }),
        where: 'Browser, Presets, Made',
        ...('unmeasured' in measured ? measured : { measured }),
      }
    },
  },
  {
    name: 'save_chain',
    title: 'Save an effect chain',
    description:
      `Makes an effect chain (an effect preset) and keeps it in the Chains list under "Made". Either list its effects, or leave effects out and name a channel to capture the effects on it right now (on the master without a plate reverb that is first, which load_chain leaves standing). Give id to replace a made chain. ${MEASURED}`,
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
      needName(args.name)
      let effects = args.effects
      if (!effects) {
        if (!args.channel) fail('Give effects, or a channel to capture the effects from.')
        const { target } = await resolveChannel(host, { channel: args.channel, soundId: args.soundId })
        // On the master a chain is what comes behind the plate while that is the first thing there, as
        // load_chain leaves it standing: captured with it, a chain loaded back would put a second plate behind the first.
        const kept = args.channel === 'master' ? masterChainPinned(needEngine(host).arbiter.score) : 0
        // The strip of a desk the mix is on is the mix's, and is in no chain.
        const engine = needEngine(host)
        effects = target.host.inserts
          .slice(target.pinned + kept)
          .filter((device) => !engine.isDeskStrip(device))
          .map(capturePatchDevice)
        if (effects.length === 0) {
          fail(
            kept > 0
              ? 'The master channel has no effects behind its plate reverb to capture: the plate stays with the piece, and a chain is what comes after it.'
              : `The ${args.channel} channel has no effects to capture.`,
          )
        }
      }
      const tried = checkedPatch(host, {
        id: saveId(host, 'chain', args.id, args.name),
        name: args.name,
        category: args.category ?? (args.id ? host.made.chain(args.id)?.category : undefined) ?? 'space',
        description: args.description ?? (args.id ? host.made.chain(args.id)?.description : undefined) ?? '',
        effects,
      })
      const measured = await measuredToKeep(host, tried, 'chain')
      stillToReplace(host, 'chain', args.id)
      const patch = underFreeId(host, 'chain', args.id, tried)
      host.made.savePatch(patch)
      host.showBrowser({ mode: 'chains' })
      await host.settle()
      return {
        ...describePatch({ patch, type: 'chain', made: true }),
        where: 'Browser, Chains, Made',
        ...('unmeasured' in measured ? measured : { measured }),
      }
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
