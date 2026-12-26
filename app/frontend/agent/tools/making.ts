// Making sounds: an instrument playing notes through effects, or an existing
// sound run through effects, rendered in the page and kept as a recipe. What
// is made shows in the browser's Made tab, where the person plays, paints
// with and deletes it like any other sound.

import { analyzeSound, type Patch, type PatchDevice, type PlanarAudio } from '@kieranklaassen/live-mix'
import { DEVICE_CATEGORIES } from '@kieranklaassen/live-mix'
import type { PhraseNote } from '@kieranklaassen/live-mix/dsp'

import { withCurrentPatchIds } from '@/audio/device-ids'
import { deviceWords, wordsAnswer } from '@/audio/device-words'
import { hearsFingers } from '@/audio/hears-fingers'
import { INSTRUMENT_FAMILY_NAMES, instrumentFamily, instrumentFamilyNamed } from '@/audio/families'
import { planarFromSample } from '@/audio/factory'
import {
  MADE_DEFAULT_PEAK_DB,
  checkPatch,
  madeKeyTuning,
  measureLevel,
  playsSample,
  renderMadeSound,
} from '@/audio/made-render'
import {
  MADE_SOUND_MAX_NOTES,
  MADE_SOUND_MAX_SEC,
  madeSoundUrl,
  type MadeSound,
} from '@/audio/made-sounds'
import { soundTunedAs, tuningsOf } from '@/audio/own-tuning'
import { knownLook } from '@/audio/sound-look'
import { madeRecipeAt, madeWayTakesOf, wayTakeUrlOf } from '@/audio/way-takes'
import { fittedEffectPreset } from '@/pages/live/saved-effect-presets'
import { strokeAudioIds } from '@/pages/live/stroke-chords'

import type { AgentHost } from '../host'
import {
  boolean,
  choice,
  fail,
  list,
  number,
  object,
  round,
  string,
  type AgentTool,
} from '../tool'
import { FINGERS_BRIEF, withFingers } from './finger-notes'
import { describeSound } from './sounds'
import {
  AUDIO_OFF,
  PATCH_DEVICE,
  SOUND_ID,
  findDeviceDescriptor,
  findPatch,
  findSound,
  isChannelOnly,
  isPlugin,
  listDevices,
  needName,
} from './shared'

/** A render quieter than this is treated as silence: nothing is kept. */
const SILENCE_DB = -70

const NOTE = object(
  {
    note: number('MIDI note number: 60 is middle C, 48 the C below. Fractions detune.', {
      minimum: 0,
      maximum: 127,
    }),
    atSec: number('Its start, in seconds of the render.', { minimum: 0 }),
    durSec: number('How long it is held; its release rings on after.', { exclusiveMinimum: 0 }),
    gain: number('Velocity, 0 to 1 (default 0.8).', { minimum: 0, maximum: 1 }),
    fingers: FINGERS_BRIEF,
  },
  ['note', 'atSec', 'durSec'],
)

const RECIPE = {
  description: string('One sentence: what it sounds like and what it is for.', { maxLength: 240 }),
  presetId: string(
    'Play the notes on this instrument preset (from list_patches), with its effects. Instead of instrument.',
  ),
  instrument: {
    ...PATCH_DEVICE,
    description:
      'The instrument that plays the notes. Leave out both this and presetId to make an effect-processed version of sourceSoundId instead.',
  },
  effects: list(
    'Effects in signal order: after the instrument (after the preset\'s own, with presetId), or alone over sourceSoundId.',
    PATCH_DEVICE,
    { maxItems: 12 },
  ),
  notes: list('What the instrument plays; fingers as in play_notes.', NOTE, { maxItems: MADE_SOUND_MAX_NOTES }),
  sourceSoundId: {
    ...SOUND_ID,
    description:
      'The existing sound an effect chain processes, or the one a sample instrument (granular, sampler: see list_devices) plays. Needs audio running.',
  },
  durationSec: number('Length of the sound in seconds, tail included.', {
    minimum: 0.25,
    maximum: MADE_SOUND_MAX_SEC,
  }),
  loop: boolean(
    'Repeat without a seam: a stroke longer than the sound loops cleanly.',
  ),
  loopCrossfadeSec: number('With loop: seconds of crossfade over the seam (default a quarter of the length, at most 2).', {
    minimum: 0.05,
    maximum: 10,
  }),
  skipSec: number('Seconds rendered and dropped first, so the sound begins with the attack over and the reverb full.', {
    minimum: 0,
    maximum: 30,
  }),
  fadeOutSec: number('Fade at the end of a sound that does not loop (default 0.05).', { minimum: 0, maximum: 30 }),
  peakDb: number('Peak level the render is brought to, in dBFS (default -6).', { minimum: -30, maximum: 0 }),
}

interface RecipeArguments {
  name?: string
  description?: string
  presetId?: string
  instrument?: PatchDevice
  effects?: readonly PatchDevice[]
  notes?: readonly PhraseNote[]
  sourceSoundId?: number
  durationSec?: number
  loop?: boolean
  loopCrossfadeSec?: number
  skipSec?: number
  fadeOutSec?: number
  peakDb?: number
}

/** The patch a call describes: a preset with more effects after it, an instrument with effects, or effects alone. */
function patchFrom(host: AgentHost, args: RecipeArguments, name: string): Patch {
  if (args.presetId !== undefined && args.instrument !== undefined) {
    fail('Give presetId or instrument, not both.')
  }
  const shell = { id: 'sound', name, category: 'made', description: '' }
  // A device named by an id it had before it was renamed is kept under the id of today.
  if (args.presetId !== undefined) {
    const { patch, type } = findPatch(host, args.presetId)
    if (type !== 'preset') fail(`"${args.presetId}" is an effect chain. Put its effects in "effects", or name an instrument preset.`)
    return withCurrentPatchIds({ ...shell, instrument: patch.instrument, effects: [...patch.effects, ...(args.effects ?? [])] })
  }
  return withCurrentPatchIds({
    ...shell,
    ...(args.instrument ? { instrument: args.instrument } : {}),
    effects: args.effects ?? [],
  })
}

/** Checks a recipe the way a person would before pressing render: complete, and made of devices that exist. */
function checkRecipe(recipe: MadeSound): void {
  const problems = checkPatch(recipe.patch)
  if (problems.length > 0) {
    fail(`The patch will not load: ${problems.map((problem) => `${problem.path} ${problem.message}`).join('; ')}. See get_device for a device's parameters and presets.`)
  }
  if (recipe.patch.instrument) {
    if (recipe.notes.length === 0) fail('An instrument needs notes to play: give "notes".')
    const late = recipe.notes.find((note) => note.atSec >= recipe.skipSec + recipe.durationSec)
    if (late) {
      fail(`A note starts at ${late.atSec} s, after the sound has ended (${recipe.skipSec + recipe.durationSec} s with skipSec). Move it earlier or make the sound longer.`)
    }
    if (playsSample(recipe.patch) && recipe.source === null) {
      fail(`"${recipe.patch.instrument.deviceId}" plays a sample: give sourceSoundId, the sound it plays.`)
    }
  } else {
    if (recipe.patch.effects.length === 0) {
      fail('Nothing to render: give an instrument (or presetId) with notes, or effects with a sourceSoundId to process.')
    }
    if (recipe.source === null) fail('Effects alone need a sound to process: give sourceSoundId.')
  }
  if (recipe.loopCrossfadeSec >= recipe.durationSec) {
    fail('loopCrossfadeSec has to be shorter than the sound.')
  }
}

/**
 * True while what a recipe names as its source is made from the recipe's own
 * sound. A made source has a source of its own, and so on down: none of them
 * may be this sound, or loading either one would wait on the other for ever.
 */
function sourceMadeFromIt(host: AgentHost, recipe: MadeSound): boolean {
  if (recipe.source === null) return false
  const seen = new Set<number>()
  let above = host.made.sound(recipe.source)
  while (above && above.source !== null && !seen.has(above.sampleId)) {
    if (above.source === recipe.sampleId) return true
    seen.add(above.sampleId)
    above = host.made.sound(above.source)
  }
  return false
}

/** The audio a recipe's source is: decoded by the engine, at its rate. */
async function sourceAudio(host: AgentHost, recipe: MadeSound): Promise<PlanarAudio | undefined> {
  if (recipe.source === null) return undefined
  if (recipe.source === recipe.sampleId) fail('A sound cannot be its own source.')
  const source = findSound(host, recipe.source)
  if (sourceMadeFromIt(host, recipe)) {
    fail(`"${source.name}" is made from "${recipe.name}", so it cannot be its source.`)
  }
  if (!host.engine()) fail(`Using "${source.name}" as a source needs it decoded. ${AUDIO_OFF}`)
  const loaded =
    (await host.loadSample(source.id, source.url)) ??
    fail(`The source "${source.name}" could not be loaded.`)
  return planarFromSample(loaded.buffer)
}

/** True while a sound is one `findSound` finds: listed in the browser, or still named by the arrangement. */
function soundThere(host: AgentHost, soundId: number): boolean {
  return (
    host.state().sounds.some((sound) => sound.id === soundId) ||
    host.arrangement.snapshot.sounds.some((sound) => sound.sampleId === soundId)
  )
}

/** A recipe's audio, in the piece's tuning or the one it has there for itself: rendered off the page's own thread where the page can, here where it cannot. */
export function renderRecipe(host: AgentHost, recipe: MadeSound, source?: PlanarAudio): Promise<PlanarAudio> {
  const keyTuning = () => madeKeyTuning(recipe, soundTunedAs(tuningsOf(host.arrangement.document.score), recipe.sampleId))
  return host.renderMade?.(recipe, source) ?? renderMadeSound(recipe, { ...host.renderContext(), source, keyTuning: keyTuning() })
}

/**
 * Makes the passes of ways that are loaded of a made sound again, from its
 * recipe as it is kept now. Wherever a made sound's audio is replaced under
 * its id (its recipe was changed, another was generated in its place, the
 * key of the piece moved), the passes of it that are loaded are of the notes
 * before. One a stroke of the piece plays is rendered and swapped under its
 * strokes, as the sound is; one nothing plays is let go, and is rendered
 * from the recipe of then when it is next needed. The strokes keep the word
 * they have (stroke-ways.ts): a pass numbered past the last the way now has
 * is the first again, and where the way has nothing to play any more, or
 * the sound is no longer a generated one, every pass is the sound. `own` is
 * the sound's own audio where it was just rendered, for the passes that are
 * the sound.
 */
export async function passesMadeAgain(host: AgentHost, sampleId: number, own?: PlanarAudio): Promise<void> {
  const loaded = madeWayTakesOf(sampleId).filter((passId) => host.engine()?.sample(passId))
  if (loaded.length === 0) return
  const played = new Set<number>()
  for (const stroke of host.arrangement.strokes) {
    if (stroke.sampleId === sampleId && stroke.way) for (const id of strokeAudioIds(stroke)) played.add(id)
  }
  for (const passId of loaded) {
    const engine = host.engine()
    const sound = host.made.sound(sampleId)
    const url = wayTakeUrlOf(passId)
    if (!engine || !sound || url === undefined) return
    if (!played.has(passId)) {
      engine.forgetSample(passId)
      continue
    }
    const recipe = madeRecipeAt(url, sound)
    const audio = recipe === sound && own ? own : await renderRecipe(host, recipe)
    // The render took a while, and the sound was changed again or deleted meanwhile: whoever did that makes its passes again.
    if (host.made.sound(sampleId) !== sound) return
    await host.adoptSample(passId, audio, true)
  }
}

/**
 * Renders a recipe, measures it, and keeps it (and its audio, once there is
 * an engine). A new sound comes with an id taken for it (`claimSampleId`), so
 * that two made at once never share one; refused, it gives the id back.
 */
export async function renderAndKeep(host: AgentHost, recipe: MadeSound, replacing: boolean) {
  try {
    return await renderToKeep(host, recipe, replacing)
  } catch (failure) {
    if (!replacing) host.made.releaseSampleId(recipe.sampleId)
    throw failure
  }
}

async function renderToKeep(host: AgentHost, recipe: MadeSound, replacing: boolean) {
  checkRecipe(recipe)
  const source = await sourceAudio(host, recipe)
  let audio: PlanarAudio
  try {
    audio = await renderRecipe(host, recipe, source)
  } catch (error) {
    fail(`The render failed: ${error instanceof Error ? error.message : String(error)}`)
  }
  const level = measureLevel(audio)
  if (level.peakDb < SILENCE_DB) {
    fail(
      'The render is silent, so nothing was kept. Usual causes: notes outside the range the instrument sounds in, a gain of 0, an effect with mix at 1 and nothing coming out of it, or skipSec past the end of the notes.',
    )
  }
  // A worker that rendered it has already read it for its kind (sound-look.ts).
  const analysis = knownLook(audio)?.analysis ?? analyzeSound(audio.channels, audio.sampleRate)
  const kept: MadeSound = { ...recipe, kind: analysis.kind }
  // The render took a while, and the sound it was for was deleted meanwhile: keeping it would bring that sound back.
  if (replacing && !host.made.sound(recipe.sampleId)) {
    fail(`"${recipe.name}" was deleted while it rendered, so nothing was kept.`)
  }
  // Or what it is made from went meanwhile, which nothing held yet: kept, the sound could never be rendered again.
  if (recipe.source !== null && !soundThere(host, recipe.source)) {
    fail(`What "${recipe.name}" is made from was deleted or closed while it rendered, so nothing was kept.`)
  }
  // Or its source was made from this very sound meanwhile, by a change of that one which rendered beside this
  // (each waits its turn behind changes of its own sound only): kept, each would be the other's source.
  if (sourceMadeFromIt(host, recipe)) {
    fail(
      `"${findSound(host, recipe.source!).name}" was made from "${recipe.name}" while it rendered, so it cannot be its source: nothing was kept.`,
    )
  }
  host.made.saveSound(kept)
  // Strokes painted with the sound it takes the place of go by its name from here on.
  host.arrangement.soundRenamed(kept.sampleId, kept.name)
  if (host.engine()) await host.adoptSample(kept.sampleId, audio, replacing)
  // Strokes that play it a way play passes of the notes it had: they are made again from the ones it has now.
  if (replacing) await passesMadeAgain(host, kept.sampleId, audio)
  await host.settle()
  return {
    ...describeSound(host, findSound(host, kept.sampleId)),
    analysis: {
      kind: analysis.kind,
      hits: analysis.onsetsSec.length,
      bpm: analysis.tempo ? round(analysis.tempo.bpm, 1) : null,
      loopsCleanly: analysis.loop,
    },
    level: { peakDb: round(level.peakDb, 1), averageDb: round(level.rmsDb, 1) },
    loops: kept.loopCrossfadeSec > 0,
  }
}

function loopCrossfade(args: RecipeArguments, durationSec: number, current: number): number {
  if (args.loop === false) return 0
  if (args.loopCrossfadeSec !== undefined) return args.loopCrossfadeSec
  if (args.loop === true) return current > 0 ? current : Math.min(2, durationSec / 4)
  return current
}

/** The change of each made sound that is rendering now, by the sound's id (update_sound, generate_sound in its place). */
const updating = new Map<number, Promise<unknown>>()

/**
 * Runs a change of a made sound once the changes of that sound that are rendering now have ended,
 * and holds the next one until it has: each starts from the recipe the one before it keeps.
 */
export async function inTurn<T>(soundId: number, change: () => Promise<T>): Promise<T> {
  for (let before = updating.get(soundId); before; before = updating.get(soundId)) {
    await before.catch(() => {})
  }
  const kept = change()
  updating.set(soundId, kept)
  try {
    return await kept
  } finally {
    if (updating.get(soundId) === kept) updating.delete(soundId)
  }
}

export const makingTools: AgentTool[] = [
  {
    name: 'list_devices',
    title: 'List instruments and effects',
    description:
      'Every instrument and effect in the app with a line on what it is: the building blocks of a made sound, a preset, a chain, or a channel\'s effects. get_device gives one device\'s parameters and presets. An instrument of the app\'s own says its family, the group of the Presets list most of its presets are in (pad, keys, bass, bell, string, plucked, wind, voice, organ, drone, texture, drum): the picker lists the instruments under it, so family "drum" is the kits, and the group\'s own name ("drums") is taken for it too. A plug-in instrument has none here; the picker lists those together under Plug-ins. Once audio runs the list also has devices that go on channels only (marked channelsOnly): a few plain filters, EQs and dynamics, and in the desktop app the VST3 and Audio Unit plug-ins found on the machine (marked plugin too). A made sound is rendered offline, from the devices without that mark.',
    area: 'making',
    input: object({
      category: choice(
        'Only this kind of device.',
        DEVICE_CATEGORIES.map((category) => category.id),
      ),
      family: choice(
        'Only the instruments of this family, as the instrument picker groups them: "drum" for the kits, "bass" for the basses. A family is taken by its id or by its group\'s name, so "drum" and "drums" are the same.',
        INSTRUMENT_FAMILY_NAMES,
      ),
      query: string('Only devices whose name, description or what they are asked for by (binaural, brainwave, theta, sleep) has every one of these words.'),
    }),
    readOnly: true,
    run: (args: { category?: string; family?: string; query?: string }, host) => {
      const words = (args.query ?? '').toLowerCase().split(/\s+/).filter(Boolean)
      const family = args.family === undefined ? undefined : instrumentFamilyNamed(args.family)
      // The ones named by the words lead, then the ones asked for by them, then what only says them of itself.
      const place = (device: { id: string; name: string }): number => {
        const name = `${device.id} ${device.name}`.toLowerCase()
        const asked = deviceWords(device.id)
        return words.every((word) => name.includes(word)) ? 0 : words.every((word) => name.includes(word) || wordsAnswer(asked, word)) ? 1 : 2
      }
      const devices = listDevices(host)
        .filter((device) => !args.category || device.category === args.category)
        .filter((device) => !family || (device.category === 'instrument' && instrumentFamily(device.id)?.id === family.id))
        .filter((device) => {
          const text = `${device.id} ${device.name} ${device.description ?? ''}`.toLowerCase()
          const asked = deviceWords(device.id)
          return words.every((word) => text.includes(word) || wordsAnswer(asked, word))
        })
        .sort((a, b) => place(a) - place(b))
        .map((device) => ({
          deviceId: device.id,
          name: device.name,
          category: device.category,
          ...(device.category === 'instrument' && instrumentFamily(device.id) ? { family: instrumentFamily(device.id)!.id } : {}),
          description: device.description ?? '',
          parameters: Object.keys(device.params).length,
          presets: Object.keys(device.presets ?? {}),
          ...(playsSample({ instrument: { deviceId: device.id } }) ? { playsSample: true } : {}),
          ...(hearsFingers(device.id) ? { fingers: true } : {}),
          // A made sound is rendered from the devices the app can run offline; the rest go on channels only.
          ...(isChannelOnly(device) ? { channelsOnly: true } : {}),
          ...(isChannelOnly(device) ? { channelsOnly: true } : {}),
        ...(isPlugin(device) ? { plugin: true } : {}),
          ...(device.unavailable ? { unavailable: true } : {}),
        }))
      return { total: devices.length, devices }
    },
  },
  {
    name: 'get_device',
    title: 'Read a device',
    description:
      'One instrument or effect in full: every parameter with its range, default, unit and (for a choice) its labels, and every preset with the values it sets. For an effect, savedPresets are the ones the person saved from it (save_effect_preset, or the save cell on the effect), listed first wherever its presets are. Read it before writing params for a device you have not used.',
    area: 'making',
    input: object({ deviceId: string('A device id from list_devices.') }, ['deviceId']),
    readOnly: true,
    run: (args: { deviceId: string }, host) => {
      const device = findDeviceDescriptor(host, args.deviceId)
      return {
        deviceId: device.id,
        name: device.name,
        category: device.category,
        description: device.description ?? '',
        // A finger on a note bends it, presses it and slides on it: the lines of play_notes and create_sound are heard.
        ...(hearsFingers(device.id) ? { fingers: true } : {}),
        parameters: Object.entries(device.params).map(([name, spec]) => ({
          name,
          min: spec.min,
          max: spec.max,
          default: spec.default,
          ...(spec.unit ? { unit: spec.unit } : {}),
          ...(spec.taper === 'log' ? { taper: 'log' } : {}),
          ...(spec.choices ? { choices: spec.choices } : {}),
        })),
        presets: device.presets ?? {},
        ...(host.made.effectPresets(device.id).length > 0
          ? {
              // As the page lists them: without a knob the effect has no more, which an older version of it left behind.
              savedPresets: Object.fromEntries(
                host.made
                  .effectPresets(device.id)
                  .map((preset) => [preset.name, fittedEffectPreset(preset, () => device).params]),
              ),
            }
          : {}),
        ...(isPlugin(device) ? { plugin: true } : {}),
      }
    },
  },
  {
    name: 'create_sound',
    title: 'Make a sound',
    description:
      'Makes a new sound to paint with, rendered here from the app\'s own instruments and effects, and puts it in the browser under Made. Two ways: (1) an instrument (or presetId) playing "notes" through "effects": a pad, a drone, a bell line, a texture; (2) "effects" alone over "sourceSoundId": a processed version of an existing sound (frozen, shimmered, reversed-sounding, degraded). For anything sustained set loop so strokes of any length repeat cleanly, and skipSec of a few seconds so it starts with the reverb already full. A silent render is refused. Paint it with add_strokes; nothing is on the timeline until you do.',
    area: 'making',
    input: object(
      {
        name: string('What the browser calls it.', { minLength: 1, maxLength: 60 }),
        ...RECIPE,
        audition: boolean('Play it once when it is ready (needs audio running).'),
        brush: boolean('Make it the brush, so the person can paint with it straight away.'),
      },
      ['name', 'durationSec'],
    ),
    run: async (args: RecipeArguments & { name: string; durationSec: number; audition?: boolean; brush?: boolean }, host) => {
      needName(args.name)
      // Checked before an id is taken for the sound: a patch that is refused uses none up.
      const patch = patchFrom(host, args, args.name)
      const sampleId = host.made.claimSampleId()
      const recipe: MadeSound = {
        sampleId,
        name: args.name,
        kind: 'texture',
        description: args.description ?? '',
        patch,
        notes: withFingers(args.notes ?? []),
        source: args.sourceSoundId ?? null,
        durationSec: args.durationSec,
        skipSec: args.skipSec ?? 0,
        loopCrossfadeSec: loopCrossfade(args, args.durationSec, 0),
        fadeOutSec: args.fadeOutSec ?? 0.05,
        peakDb: args.peakDb ?? MADE_DEFAULT_PEAK_DB,
      }
      const made = await renderAndKeep(host, recipe, false)
      const entry = findSound(host, sampleId)
      host.showBrowser({ mode: 'samples', tab: 'made' })
      if (args.brush) host.pickBrush(entry)
      if (args.audition && host.engine()) await host.playSample(entry)
      await host.settle()
      return { ...made, url: madeSoundUrl(sampleId), where: 'Browser, Samples, From: Made' }
    },
  },
  {
    name: 'update_sound',
    title: 'Change a made sound',
    description:
      'Changes a made sound\'s recipe and renders it again: give only what should change (see its recipe with get_sound). Every stroke of the sound plays the new version. Giving instrument or effects replaces that part of the patch; presetId replaces both (the preset\'s effects, then any given); "notes" replaces all notes. A generated sound changed this way stops following the key of the piece; generate_sound with its soundId gives another in its place instead.',
    area: 'making',
    input: object(
      {
        soundId: SOUND_ID,
        name: string('A new name.', { minLength: 1, maxLength: 60 }),
        ...RECIPE,
      },
      ['soundId'],
    ),
    // Asked again while a change of the same sound renders: this one starts from the recipe that
    // one keeps. Both read as it was, the one that ends last would undo what the other answered it kept.
    run: (args: RecipeArguments & { soundId: number }, host) => inTurn(args.soundId, async () => {
      const current =
        host.made.sound(args.soundId) ??
        fail(`Sound ${args.soundId} is not a made sound, so it has no recipe to change. Make a new one from it with create_sound and sourceSoundId.`)
      if (args.name !== undefined) needName(args.name)
      const name = args.name ?? current.name
      const repatched =
        args.presetId !== undefined || args.instrument !== undefined || args.effects !== undefined
      // Effects alone keep the instrument that is there; one named by an id it had is kept under the id of today, as patchFrom keeps it.
      const patch = !repatched
        ? { ...current.patch, name }
        : args.presetId === undefined && args.instrument === undefined
          ? withCurrentPatchIds({ ...current.patch, name, effects: args.effects ?? [] })
          : patchFrom(host, args.presetId !== undefined ? args : { ...args, effects: args.effects ?? current.patch.effects }, name)
      const durationSec = args.durationSec ?? current.durationSec
      const recipe: MadeSound = {
        ...current,
        name,
        description: args.description ?? current.description,
        patch,
        notes: args.notes ? withFingers(args.notes) : current.notes,
        source: args.sourceSoundId ?? current.source,
        durationSec,
        skipSec: args.skipSec ?? current.skipSec,
        loopCrossfadeSec: loopCrossfade(args, durationSec, current.loopCrossfadeSec),
        fadeOutSec: args.fadeOutSec ?? current.fadeOutSec,
        peakDb: args.peakDb ?? current.peakDb,
        // Changed by hand it is no longer what its seed gives, so it stays as it is when the key changes.
        generated: undefined,
      }
      return renderAndKeep(host, recipe, true)
    }),
  },
  {
    name: 'delete_sound',
    title: 'Delete a made sound',
    description:
      'Removes a made sound from the browser: the × on its row under Made. It is refused while the sound has strokes on the timeline (remove them first, or they would fall silent). A deleted recipe is gone, so ask the person before deleting a sound you did not make in this conversation.',
    area: 'making',
    input: object({ soundId: SOUND_ID }, ['soundId']),
    consequential: true,
    run: async (args: { soundId: number }, host) => {
      const sound =
        host.made.sound(args.soundId) ??
        fail(`Sound ${args.soundId} is not a made sound. A library upload is removed with delete_library_sound.`)
      const used = host.arrangement.snapshot.sounds.find((entry) => entry.sampleId === sound.sampleId)
      if (used && used.strokes > 0) {
        fail(`"${sound.name}" has ${used.strokes} ${used.strokes === 1 ? 'stroke' : 'strokes'} on the timeline. Remove ${used.strokes === 1 ? 'it' : 'them'} first (remove_strokes), or ${used.strokes === 1 ? 'it' : 'they'} would fall silent.`)
      }
      const dependents = host.made.snapshot.sounds.filter((entry) => entry.source === sound.sampleId)
      if (dependents.length > 0) {
        fail(`"${sound.name}" is the source of ${dependents.map((entry) => `"${entry.name}"`).join(', ')}. Delete those first.`)
      }
      host.removeMadeSound(sound.sampleId)
      await host.settle()
      return { deleted: sound.name }
    },
  },
]
