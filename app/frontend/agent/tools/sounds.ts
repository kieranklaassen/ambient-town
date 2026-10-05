// The sounds the browser lists: reading them, hearing them, and keeping or
// removing the ones that live on the server.

import { encodeWav } from '@kieranklaassen/live-mix'

import { planarFromSample } from '@/audio/factory'
import { soundPackById, soundPacksArrived } from '@/audio/factory-sounds'
import { measureLevel } from '@/audio/made-render'

import type { AgentHost, SoundEntry } from '../host'
import {
  NO_ARGUMENTS,
  boolean,
  choice,
  fail,
  integer,
  object,
  round,
  string,
  type AgentTool,
} from '../tool'
import { SOUND_ID, findSound, isOffered, needEngine } from './shared'

const SOUND_KINDS = ['texture', 'pad', 'drone', 'oneshot', 'melodic', 'beat'] as const
/** In place of a pack's id: the factory sounds that belong to no pack, as list_patches has it for presets. */
const FACTORY_BANK = 'factory'
/** What list_sounds adds when the packs' sounds are not here to list. The runner asked for them before the tool ran (run.ts), so they could not be fetched. */
const PACKS_NOT_FETCHED =
  'The sounds of the packs could not be fetched (the page is offline, or has to be reloaded to fetch them), so none of them is listed. The factory bank\'s are, under pack "factory".'

/** One sound as a list row: what the browser shows for it, and how much of it is on the timeline. */
export function describeSound(host: AgentHost, sound: SoundEntry) {
  const state = host.state()
  const info = state.sampleInfo.get(sound.id)
  const used = host.arrangement.snapshot.sounds.find((entry) => entry.sampleId === sound.id)
  const tempo = info?.analysis?.tempo
  return {
    soundId: sound.id,
    name: sound.name,
    source: sound.source,
    kind: info?.analysis?.kind ?? sound.kind ?? null,
    durationSec: round(info?.durationSec ?? sound.durationSec ?? used?.durationSec ?? 0, 2) || null,
    ...(tempo ? { bpm: round(tempo.bpm, 1) } : {}),
    ...(sound.description ? { description: sound.description } : {}),
    ...(sound.pack ? { pack: sound.pack } : {}),
    strokes: used?.strokes ?? 0,
    ...(state.brush?.id === sound.id ? { brush: true } : {}),
    // It was tried and has no audio: the same sentence its row in the browser gives.
    ...(state.sampleFaults.has(sound.id) ? { unreadable: state.sampleFaults.get(sound.id) } : {}),
  }
}

/** Every sound the browser lists, then the ones only the arrangement still names. */
export function everySound(host: AgentHost): SoundEntry[] {
  const listed = host.state().sounds
  const ids = new Set(listed.map((sound) => sound.id))
  const orphans = host.arrangement.snapshot.sounds
    .filter((sound) => !ids.has(sound.sampleId))
    .map((sound) => findSound(host, sound.sampleId))
  return [...listed, ...orphans]
}

export const soundTools: AgentTool[] = [
  {
    name: 'list_sounds',
    title: 'List sounds',
    description:
      'The sounds there are to paint with, as the browser lists them: factory sounds that ship with the app, made sounds (yours and earlier ones), the uploaded library, the local folder, and takes recorded from the live input. Each has its id, kind (texture, pad, drone, oneshot, melodic, beat), length, and how many strokes of it are on the timeline; a factory sound of a pack names its pack. A sound that was tried and could not be read says why under unreadable: a file that is not audio the app decodes, or one that has gone. The factory bank alone is a hundred sounds and every pack that has sounds holds a hundred more (list_packs), so filter: total says how many match, and when that is more than came back, narrow by pack, kind or query, raise limit, or read on with offset. When the packs\' sounds could not be fetched (the page is offline) a note says so, and of the factory sounds only the bank\'s are listed.',
    area: 'sounds',
    input: object({
      source: choice('Only sounds from here; take is what was recorded from the live input.', ['factory', 'made', 'library', 'local', 'take']),
      kind: choice('Only sounds of this kind.', SOUND_KINDS),
      pack: string(`Only the factory sounds of this pack, by its id from list_packs; "${FACTORY_BANK}" for the factory sounds that belong to no pack.`),
      query: string('Only sounds whose name or description has every one of these words.'),
      onTimeline: boolean('Only sounds that have strokes on the timeline.'),
      limit: integer('At most this many (default 60).', { minimum: 1, maximum: 200 }),
      offset: integer('Leave out this many from the start, to read on where the last call stopped (default 0).', { minimum: 0 }),
    }),
    readOnly: true,
    run: (
      args: {
        source?: SoundEntry['source']
        kind?: string
        pack?: string
        query?: string
        onTimeline?: boolean
        limit?: number
        offset?: number
      },
      host,
    ) => {
      if (args.pack !== undefined && args.pack !== FACTORY_BANK && !soundPackById(args.pack)) {
        fail(`No pack "${args.pack}" has sounds. Call list_packs for the ones that do.`)
      }
      const inPack = (sound: SoundEntry) => {
        if (args.pack === undefined) return true
        if (sound.source !== 'factory') return false
        return args.pack === FACTORY_BANK ? sound.pack === undefined : sound.pack === args.pack
      }
      const words = (args.query ?? '').toLowerCase().split(/\s+/).filter(Boolean)
      const rows = everySound(host)
        // On a remote, the sounds its main station can play: what this browser alone has is not painted with there.
        .filter((sound) => isOffered(host, sound.id))
        .filter(inPack)
        .map((sound) => describeSound(host, sound))
        .filter((row) => !args.source || row.source === args.source)
        .filter((row) => !args.kind || row.kind === args.kind)
        .filter((row) => !args.onTimeline || row.strokes > 0)
        .filter((row) => {
          const text = `${row.name} ${row.description ?? ''}`.toLowerCase()
          return words.every((word) => text.includes(word))
        })
      const offset = args.offset ?? 0
      // A pack's sounds were asked for, alone or among the rest, and are not here: said, where the list alone would say the pack holds none.
      const lacking = !soundPacksArrived() && args.pack !== FACTORY_BANK && (!args.source || args.source === 'factory')
      return {
        total: rows.length,
        ...(offset > 0 ? { offset } : {}),
        sounds: rows.slice(offset, offset + (args.limit ?? 60)),
        ...(lacking ? { note: PACKS_NOT_FETCHED } : {}),
      }
    },
  },
  {
    name: 'get_sound',
    title: 'Read a sound',
    description:
      'Everything about one sound: where it is from, its kind and length, its strokes, and for a made sound the recipe it is rendered from (patch, notes, source), which update_sound can change. With analyze (audio must be running) the sound is decoded or rendered and measured: detected kind, number of hits, tempo of a beat, whether it loops cleanly, peak and average level. That measurement is how you check a sound without ears.',
    area: 'sounds',
    input: object(
      {
        soundId: SOUND_ID,
        analyze: boolean('Decode the sound and measure it (needs audio running).'),
      },
      ['soundId'],
    ),
    readOnly: true,
    run: async (args: { soundId: number; analyze?: boolean }, host) => {
      const sound = findSound(host, args.soundId)
      const recipe = host.made.sound(sound.id)
      const out: Record<string, unknown> = { ...describeSound(host, sound) }
      if (recipe) {
        out.recipe = {
          patch: { instrument: recipe.patch.instrument ?? null, effects: recipe.patch.effects },
          notes: recipe.notes,
          sourceSoundId: recipe.source,
          durationSec: recipe.durationSec,
          skipSec: recipe.skipSec,
          loopCrossfadeSec: recipe.loopCrossfadeSec,
          fadeOutSec: recipe.fadeOutSec,
          peakDb: recipe.peakDb,
        }
      }
      if (args.analyze) {
        needEngine(host)
        const loaded =
          (await host.loadSample(sound.id, sound.url)) ??
          fail(`"${sound.name}" could not be loaded${sound.url ? '' : ': its file is not open (a local file needs its folder opened again)'}.`)
        const level = measureLevel(planarFromSample(loaded.buffer))
        out.durationSec = round(loaded.durationSec, 2)
        out.analysis = loaded.analysis
          ? {
              kind: loaded.analysis.kind,
              hits: loaded.analysis.onsetsSec.length,
              bpm: loaded.analysis.tempo ? round(loaded.analysis.tempo.bpm, 1) : null,
              loopsCleanly: loaded.analysis.loop,
            }
          : null
        out.level = { peakDb: round(level.peakDb, 1), averageDb: round(level.rmsDb, 1) }
      }
      return out
    },
  },
  {
    name: 'audition_sound',
    title: 'Play a sound',
    description:
      "Plays a sound once through the speakers without touching the timeline: the browser's Play button. One thing is auditioned at a time. The person hears it; you do not, so use get_sound with analyze to check it yourself.",
    area: 'sounds',
    input: object({ soundId: SOUND_ID }, ['soundId']),
    needsAudio: true,
    run: async (args: { soundId: number }, host) => {
      needEngine(host)
      const sound = findSound(host, args.soundId)
      await host.playSample(sound)
      await host.settle()
      if (host.state().playingSampleId !== sound.id) fail(`"${sound.name}" could not be loaded to play.`)
      return { playing: sound.name, soundId: sound.id }
    },
  },
  {
    name: 'stop_audition',
    title: 'Stop the audition',
    description: 'Stops whatever is being auditioned: a sound, or a preset or chain preview. The timeline keeps playing.',
    area: 'sounds',
    input: NO_ARGUMENTS,
    run: async (_args, host) => {
      host.stopSample()
      host.stopPreview()
      await host.settle()
      return { stopped: true }
    },
  },
  {
    name: 'save_sound_to_library',
    title: 'Keep a sound in the library',
    description:
      'Uploads a sound to the server\'s library as a WAV file, so it is there on every device the person signs in on: what the Library tab\'s Upload does with a file. Works for any sound, made ones included. Only in the Rails app (get_state says server: true).',
    area: 'sounds',
    input: object(
      {
        soundId: SOUND_ID,
        name: string('The name in the library (default: the sound\'s own).', { minLength: 1, maxLength: 80 }),
      },
      ['soundId'],
    ),
    needsAudio: true,
    run: async (args: { soundId: number; name?: string }, host) => {
      if (!host.server) fail('There is no server in this build, so there is no library to upload to.')
      needEngine(host)
      const sound = findSound(host, args.soundId)
      const loaded = (await host.loadSample(sound.id, sound.url)) ?? fail(`"${sound.name}" could not be loaded.`)
      const name = args.name ?? sound.name
      const before = new Set(host.state().sounds.filter((entry) => entry.source === 'library').map((entry) => entry.id))
      await host.uploadSample(name, encodeWav(planarFromSample(loaded.buffer), { bitDepth: 24 }))
      await host.settle()
      const added = host.state().sounds.find((entry) => entry.source === 'library' && !before.has(entry.id))
      return { uploaded: name, soundId: added?.id ?? null }
    },
  },
  {
    name: 'delete_library_sound',
    title: 'Delete from the library',
    description:
      'Deletes an uploaded sample from the server\'s library for good: the × on a Library row. Its strokes stay on the timeline and fall silent. This cannot be undone, so ask the person first.',
    area: 'sounds',
    input: object({ soundId: SOUND_ID }, ['soundId']),
    consequential: true,
    run: async (args: { soundId: number }, host) => {
      if (!host.server) fail('There is no server in this build, so there is no library to delete from.')
      const sound = findSound(host, args.soundId)
      if (sound.source !== 'library') {
        fail(`"${sound.name}" is a ${sound.source} sound, not a library upload. A made sound is removed with delete_sound, a take with delete_take.`)
      }
      await host.deleteLibrarySample(sound.id)
      await host.settle()
      return { deleted: sound.name }
    },
  },
  {
    name: 'clear_local_sounds',
    title: 'Close the local folder',
    description:
      'Forgets the files of the local folder: the Local tab\'s Clear. Their strokes stay and fall silent until the person opens the folder again. Opening a folder is the person\'s to do: the browser only shows its file picker to them.',
    area: 'sounds',
    input: NO_ARGUMENTS,
    run: async (_args, host) => {
      const had = host.state().sounds.filter((sound) => sound.source === 'local').length
      host.clearLocalSamples()
      await host.settle()
      return { cleared: had }
    },
  },
]
