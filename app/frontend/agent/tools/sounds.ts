// The sounds the browser lists: reading them, hearing them, and keeping or
// removing the ones that live on the server.

import { encodeWav } from '@kieranklaassen/live-mix'

import { SOUND_FAMILY_NAMES, soundFamily, soundFamilyNamed } from '@/audio/families'
import { planarFromSample } from '@/audio/factory'
import { endsInTime, keepsTime, knownDurationSec, soundPackById, soundPacksArrived } from '@/audio/factory-sounds'
import { hear } from '@/audio/hearing'
import { measureLevel } from '@/audio/made-render'
import { TAG_COLOURS, hasTag } from '@/pages/live/file-tags'
import { soundCanMove, soundTakesChords } from '@/pages/live/stroke-pass-marks'

import type { AgentHost, SoundEntry } from '../host'
import {
  NO_ARGUMENTS,
  boolean,
  choice,
  fail,
  integer,
  number,
  object,
  round,
  string,
  type AgentTool,
} from '../tool'
import { spectrumOf, stereoOf } from './listening'
import { SOUND_ID, findSound, isOffered, needEngine, remoteOf } from './shared'

/** How much of a sound get_sound reads the spectrum of: a longer one is read from its start. */
const HEARD_MAX_SEC = 60
const SOUND_KINDS = ['texture', 'pad', 'drone', 'oneshot', 'melodic', 'beat'] as const
/** In place of a pack's id: the factory sounds that belong to no pack, as list_patches has it for presets. */
const FACTORY_BANK = 'factory'
/** What list_sounds adds when the packs' sounds are not here to list. The runner asked for them before the tool ran (run.ts), so they could not be fetched. */
const PACKS_NOT_FETCHED =
  'The sounds of the packs could not be fetched (the page is offline, or has to be reloaded to fetch them), so none of them is listed. The factory bank\'s are, under pack "factory".'

/** What a tool says of the watched folder where there is none to watch. */
const NOT_WATCHING_HERE =
  'Only the desktop app watches a folder for voice memos. In a browser the person adds folders under Local, with Add folder.'

/** What the answer adds on a remote, where the sounds listed are not this app's own. */
const WATCHED_ON_REMOTE =
  'This station is in control mode: the local sounds it lists are the main station\'s, and this folder\'s files are not among them. They are again once this station plays here (set_station with mode "alone").'

/** The folder the desktop app watches, as a tool's answer has it. */
export function describeWatchedFolder(host: AgentHost) {
  const watched = host.state().watchedFolder
  if (watched === null) return { desktop: false, note: NOT_WATCHING_HERE }
  if (watched === 'asking') return { desktop: true, asking: true }
  if (watched.folder === null) {
    return {
      desktop: true,
      watching: false,
      note: 'No folder is watched. The person picks one with Choose on Voice memos under Local, or in Settings, Voice memos folder, Choose folder: the system shows its folder panel only to them.',
    }
  }
  return {
    desktop: true,
    watching: true,
    folder: watched.folder,
    files: watched.files.length,
    ...(watched.more > 0 ? { more: watched.more } : {}),
    ...(watched.error ? { error: watched.error } : {}),
    ...(remoteOf(host) ? { note: WATCHED_ON_REMOTE } : {}),
  }
}

/** How a folder is added under Local here, in words for an answer. */
const ADDED_BY = {
  app: 'The person adds a folder with Add folder under Local, in the system\'s folder panel. The desktop app keeps it listed from launch to launch and watches it, so a file that turns up in it is listed by itself.',
  'directory-picker': 'The person adds a folder with Add folder under Local, in the browser\'s folder picker. A browser is not told when a folder changes: lookAgain reads the folders again.',
  'file-input': 'The person adds a folder or files with Add files under Local. This browser hands the page the files and not the folder, so they are listed until the page closes and there is nothing to read again.',
} as const

/** The folders under Local, as a tool's answer has them. */
export function describeLocalFolders(host: AgentHost) {
  const { folders, way, kept } = host.state().localFolders
  return {
    folders: folders.map((folder) => ({
      folderId: folder.id,
      // The one the desktop app always has first, for voice memos, or one the person added.
      kind: folder.kind === 'memos' ? 'voice memos' : 'added',
      name: folder.name,
      ...(folder.path ? { path: folder.path } : {}),
      files: folder.samples.length,
      ...(folder.more > 0 ? { more: folder.more } : {}),
      ...(folder.error ? { error: folder.error } : {}),
      ...(folder.asks ? { waitsForPerson: 'The browser asks the person before it reads this folder again: Allow on the folder\'s head under Local.' } : {}),
      ...(folder.kind === 'memos' && folder.name === null ? { note: 'No folder is picked for voice memos yet. The person picks one with Choose on its head.' } : {}),
    })),
    // Whether a folder added here is listed again on the next visit.
    kept,
    note: remoteOf(host)
      ? 'This station is in control mode: the local sounds it lists are the main station\'s, and the files of these folders are not among them. They are again once this station plays here (set_station with mode "alone").'
      : ADDED_BY[way],
  }
}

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
    // The group the Samples list has it under ahead of its kind: a bass, a drum loop, a glitch loop.
    ...(soundFamily(sound.id) ? { family: soundFamily(sound.id) } : {}),
    durationSec:
      round(knownDurationSec(sound.id, info?.durationSec, sound.durationSec) ?? used?.durationSec ?? 0, 2) || null,
    ...(tempo ? { bpm: round(tempo.bpm, 1) } : {}),
    // A drum loop or a pulse: it is played at the tempo of the piece, so its length goes with set_tempo.
    ...(keepsTime(sound.id) ? { keepsTime: true } : {}),
    // A fill or a rise: it keeps time and does not come round, so a stroke of it ends with the sound.
    ...(endsInTime(sound.id) ? { ends: true } : {}),
    // The pip on its row: a stroke of it can be played a way (list_stroke_ways lists them for a stroke, set_stroke_way sets one).
    ...(soundCanMove(sound.id) ? { takesWay: true } : {}),
    // A stroke of it can take chords in turn (set_stroke_chords).
    ...(soundTakesChords(sound.id) ? { passesCanDiffer: true } : {}),
    ...(sound.description ? { description: sound.description } : {}),
    ...(sound.pack ? { pack: sound.pack } : {}),
    strokes: used?.strokes ?? 0,
    // The folder added under Local that the piece says a local sound was painted from: which of two files of one name it is.
    ...(used?.folder ? { folder: used.folder } : {}),
    ...(state.brush?.id === sound.id ? { brush: true } : {}),
    // It was tried and has no audio: the same sentence its row in the browser gives.
    ...(state.sampleFaults.has(sound.id) ? { unreadable: state.sampleFaults.get(sound.id) } : {}),
    // The colour tags the Mac keeps on its file, where the desktop app reads them: the dots on its row under Local.
    ...(sound.source === 'local' && state.localFolders.tags?.has(sound.id) ? { tags: state.localFolders.tags.get(sound.id)?.map(({ name, colour }) => ({ name, colour })) } : {}),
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

/** The folder the person added that a tool names, by its id or by its name. */
function addedFolder(host: AgentHost, named: string) {
  const { folders } = host.state().localFolders
  const added = folders.filter((folder) => folder.kind === 'added')
  const found = added.find((folder) => folder.id === named) ?? (added.filter((folder) => folder.name === named).length === 1 ? added.find((folder) => folder.name === named) : undefined)
  if (found) return found
  if (folders.some((folder) => folder.kind === 'memos' && (folder.id === named || folder.name === named))) {
    fail('That is the voice memos folder, which the desktop app always lists: set_watched_folder reads it again or stops watching it. Nothing was changed.')
  }
  if (added.filter((folder) => folder.name === named).length > 1) fail(`More than one folder is called "${named}". Name it by its folderId from list_local_folders. Nothing was changed.`)
  return fail(added.length === 0 ? 'No folder has been added under Local, so there is none to name. Adding one is the person\'s to do: Add folder under Local.' : `There is no folder "${named}" under Local. Call list_local_folders for the ones there are. Nothing was changed.`)
}

export const soundTools: AgentTool[] = [
  {
    name: 'list_sounds',
    title: 'List sounds',
    description:
      'The sounds there are to paint with, as the browser lists them: factory sounds that ship with the app, made sounds (yours and earlier ones), the uploaded library, the local folder, and takes recorded from the live input. Each has its id, kind (texture, pad, drone, oneshot, melodic, beat), length, and how many strokes of it are on the timeline; a factory sound of a pack names its pack. A factory sound played on a bass or on a kit has a family too (bass, drums, glitch), which is the group the browser lists it under in place of its kind: what is played on a drum kit is family drums (its loops, fills and single hits), not every sound of kind beat. One with keepsTime is written on a beat: a loop (drums, glitches, a pulse, a bass line, a chord riff), or with ends beside it a fill, a rise or a sweep that is whole bars long and ends. It is played at the tempo of the piece, so its length here is its length at that tempo and a stroke of it stays as many beats long when set_tempo moves. A stroke longer than its sound repeats it; one of a sound with ends is never longer than the sound, so a fill or a rise is played once and stops: laid from a bar line, it ends on one. A sound that was tried and could not be read says why under unreadable: a file that is not audio the app decodes, or one that has gone. The factory bank alone is well over a hundred sounds and every pack that has sounds holds a hundred more (list_packs), so filter: total says how many match, and when that is more than came back, narrow by pack, kind, family or query, raise limit, or read on with offset. When the packs\' sounds could not be fetched (the page is offline) a note says so, and of the factory sounds only the bank\'s are listed. In the desktop app on a Mac a local sound has its file\'s colour tags (tags), read only. A painted local sound says its folder (folder).',
    area: 'sounds',
    input: object({
      source: choice('Only sounds from here; take is what was recorded from the live input.', ['factory', 'made', 'library', 'local', 'take']),
      kind: choice('Only sounds of this kind.', SOUND_KINDS),
      family: choice('Only the factory sounds of this family: the basses, what is played on a drum kit (loops, fills and single hits), or the glitch loops. "drum" is taken for drums, as list_devices names the kits\' family.', SOUND_FAMILY_NAMES),
      pack: string(`Only the factory sounds of this pack, by its id from list_packs; "${FACTORY_BANK}" for the factory sounds that belong to no pack.`),
      query: string('Only sounds whose name or description has every one of these words.'),
      tag: string(`Only the local sounds whose file has this tag: a colour (${TAG_COLOURS.join(', ')}) or a tag\'s name.`),
      onTimeline: boolean('Only sounds that have strokes on the timeline.'),
      limit: integer('At most this many (default 60).', { minimum: 1, maximum: 200 }),
      offset: integer('Leave out this many from the start, to read on where the last call stopped (default 0).', { minimum: 0 }),
    }),
    readOnly: true,
    run: (
      args: {
        source?: SoundEntry['source']
        kind?: string
        family?: string
        pack?: string
        query?: string
        tag?: string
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
      const family = args.family === undefined ? undefined : soundFamilyNamed(args.family)
      const rows = everySound(host)
        // On a remote, the sounds its main station can play: what this browser alone has is not painted with there.
        .filter((sound) => isOffered(host, sound.id))
        .filter(inPack)
        .map((sound) => describeSound(host, sound))
        .filter((row) => !args.source || row.source === args.source)
        .filter((row) => !args.kind || row.kind === args.kind)
        .filter((row) => !family || row.family === family)
        .filter((row) => !args.onTimeline || row.strokes > 0)
        .filter((row) => args.tag === undefined || args.tag.trim() === '' || hasTag(row.tags, args.tag))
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
      'Everything about one sound: where it is from, its kind and length, its strokes, and for a made sound the recipe it is rendered from (patch, notes, source), which update_sound can change. A take kept from the keys has its notes (played), as create_sound takes them. With analyze (audio must be running) the sound is decoded or rendered and measured: detected kind, number of hits, tempo of a beat, whether it loops cleanly, peak and average level, and its spectrum and stereo as listen gives them. spectrum.tones are its pitches, each with its note and cents off in the piece\'s tuning: what a sample is tuned to. listen measures it in the piece.',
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
      if (sound.notes) out.played = sound.notes
      if (args.analyze) {
        needEngine(host)
        const loaded =
          (await host.loadSample(sound.id, sound.url)) ??
          fail(`"${sound.name}" could not be loaded${sound.url ? '' : ': its file is not listed (a local file needs its folder added again under Local)'}.`)
        const audio = planarFromSample(loaded.buffer)
        const level = measureLevel(audio)
        // A sound that loops cleanly has no first instant and no last: its two ends are not read as a hit's are.
        const whole = !loaded.analysis?.loop
        const heard = hear(audio, { maxSeconds: HEARD_MAX_SEC, loudness: false, ...(whole ? {} : { begins: false, ends: false }) })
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
        if (!heard.silent) {
          out.spectrum = spectrumOf(heard, host.state().scale, host.soundTuning(sound.id))
          out.stereo = stereoOf(heard)
          if (loaded.durationSec > HEARD_MAX_SEC) out.spectrumOfSec = HEARD_MAX_SEC
        }
      }
      return out
    },
  },
  {
    name: 'audition_sound',
    title: 'Play a sound',
    description:
      "Plays a sound once through the speakers without touching the timeline: the browser's Play button. It plays to its end however long it is. fromSec starts it that many seconds into the sound and not at its start, which is what a press on the preview position at the foot of the browser does; called again with another fromSec while the sound plays, it moves the play there, so a long sound can be gone through part by part. One thing is auditioned at a time. get_state says where the play stands (auditioning.atSec, of lengthSec). The person hears it; you do not, so use get_sound with analyze to check it yourself.",
    area: 'sounds',
    input: object(
      {
        soundId: SOUND_ID,
        fromSec: number('How many seconds into the sound the play starts. Left out, its start. It has to be inside the sound: get_sound gives its length.', { minimum: 0 }),
      },
      ['soundId'],
    ),
    needsAudio: true,
    run: async (args: { soundId: number; fromSec?: number }, host) => {
      needEngine(host)
      const sound = findSound(host, args.soundId)
      const fromSec = args.fromSec ?? 0
      if (fromSec > 0) {
        // Past its end there is nothing to play, and the sound would be over as it began.
        const loaded = await host.loadSample(sound.id, sound.url).catch(() => null)
        if (loaded && fromSec >= loaded.durationSec) {
          fail(`"${sound.name}" is ${round(loaded.durationSec, 2)} seconds long: fromSec has to be less than that.`)
        }
      }
      await host.playSample(sound, fromSec)
      await host.settle()
      const state = host.state()
      if (state.playingSampleId !== sound.id) fail(`"${sound.name}" could not be loaded to play.`)
      // Where the play was put, as the page has it, when a place was asked for.
      const at = args.fromSec === undefined ? null : state.auditionAt
      return {
        playing: sound.name,
        soundId: sound.id,
        ...(at ? { fromSec: round(Math.min(fromSec, at.lengthSec), 2), lengthSec: round(at.lengthSec, 2) } : {}),
        // A remote's sounds are heard on the main station, which plays a row from its start.
        ...(fromSec > 0 && !at ? { note: 'It plays from its start: where this sound is heard, its play cannot be put somewhere from here.' } : {}),
      }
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
      'Uploads a sound to the account\'s library as a WAV file, so it is there wherever the person signs in, on the website and in the desktop app: what Upload under Library does with a file. Works for any sound, made ones included. Needs the person signed in (get_state says library.state: "ready"); the static build in a browser has no library.',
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
      if (!host.libraryServer) fail('There is no server in this build, so there is no library to upload to.')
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
      'Deletes an uploaded sample from the account\'s library for good, on the website and in the desktop app alike: the × on a Library row. Its strokes stay on the timeline and fall silent. This cannot be undone, so ask the person first.',
    area: 'sounds',
    input: object({ soundId: SOUND_ID }, ['soundId']),
    consequential: true,
    run: async (args: { soundId: number }, host) => {
      if (!host.libraryServer) fail('There is no server in this build, so there is no library to delete from.')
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
    name: 'list_local_folders',
    title: 'See the local folders, or read them again',
    description:
      'The folders under Local, as its tree lists them: in the desktop app the voice memos folder first (the one that is always there; set_watched_folder says more of it), then every folder the person added, in the order they were added. Each has its id, its name, how many audio files it lists (files) and how many more it holds than are listed (more), why it cannot be read when it cannot (error), and in the desktop app where it is (path). A folder a browser kept from an earlier visit may wait for the person to allow it again (waitsForPerson): the browser asks only them, on a press. kept says whether a folder added here is listed again on the next visit: yes in the desktop app, yes in a browser that hands out folders, no where only files are handed over. The files themselves are sounds: list_sounds with source "local", each named by its path under its folder ("Drums/Kick.wav"). lookAgain reads the added folders again first, or the one of folder, for a browser that is not told when a folder changes. Adding a folder is the person\'s own press, Add folder under Local: no tool names a place on their disk. remove_local_folder takes one off the list.',
    area: 'sounds',
    input: object({
      lookAgain: boolean('Read the added folders again before answering.'),
      folder: string('With lookAgain, only this folder: its folderId, or its name.'),
    }),
    run: async (args: { lookAgain?: boolean; folder?: string }, host) => {
      if (args.lookAgain) {
        await host.lookAtLocalFolders(args.folder === undefined ? undefined : addedFolder(host, args.folder).id)
        await host.settle()
      }
      return describeLocalFolders(host)
    },
  },
  {
    name: 'remove_local_folder',
    title: 'Remove a folder from Local',
    description:
      'Takes one folder the person added off the list under Local: the × on its head. The folder is only forgotten: nothing in it is touched and no file is deleted. Its files leave the local sounds; strokes painted with them stay and fall silent until the person adds the folder again. folder is its folderId from list_local_folders, or its name where only one folder has it. The voice memos folder is not removed this way: set_watched_folder with watching false stops that. Adding a folder is the person\'s to do.',
    area: 'sounds',
    input: object({ folder: string('The folder: its folderId from list_local_folders, or its name.') }, ['folder']),
    run: async (args: { folder: string }, host) => {
      const folder = addedFolder(host, args.folder)
      await host.removeLocalFolder(folder.id)
      await host.settle()
      return { removed: folder.name, files: folder.samples.length, folders: describeLocalFolders(host).folders }
    },
  },
  {
    name: 'clear_local_sounds',
    title: 'Remove every folder added under Local',
    description:
      'Takes every folder the person added under Local off the list at once: what the × on each folder\'s head does for one. The folders are only forgotten: nothing in them is touched. Their strokes stay and fall silent until the person adds the folders again. Adding a folder is the person\'s to do: the system only shows its folder picker to them. The voice memos folder the desktop app watches stays listed; set_watched_folder stops that. remove_local_folder takes one folder off.',
    area: 'sounds',
    input: NO_ARGUMENTS,
    run: async (_args, host) => {
      // The voice memos folder's recordings are local sounds too, and are not an added folder's to forget.
      const added = host.state().localFolders.folders.filter((folder) => folder.kind === 'added')
      await host.clearLocalSamples()
      await host.settle()
      return { cleared: added.reduce((count, folder) => count + folder.samples.length, 0), folders: added.length }
    },
  },
  {
    name: 'set_watched_folder',
    title: 'See or stop the voice memos folder',
    description:
      'The folder the desktop app keeps watching for voice memos: Voice memos folder in the settings, under Files, and the first folder under Local, which is always there. The person picks it once, and from then on its audio files are among the local sounds by themselves (list_sounds with source "local", the newest first, each under its title where the file carries one), every time the app opens, and a new recording a moment after it is finished. It is made for voice memos: the folder the Mac\'s Voice Memos records into, or any folder recordings land in. The files are read where they are, never changed, and sent nowhere unless one is painted with and the session saved. With nothing given the answer only reports: the folder\'s name and place (folder), how many audio files it lists (files) and how many more it holds than are listed (more), and why it cannot be read when it cannot (error: a Mac may keep the app out of a folder until the person allows the app under System Settings, Privacy & Security, Full Disk Access). lookAgain reads the folder again now. watching false stops watching: its files leave the list, nothing in the folder is touched, and strokes painted with its recordings stay and fall silent until it is watched again. Picking the folder is the person\'s own press, Choose on its head under Local or Choose folder in Settings, in the system\'s folder panel: no tool names a place on their disk. The folders the person adds under Local are another matter: list_local_folders. Anywhere but the desktop app nothing is watched and the answer says so.',
    area: 'sounds',
    input: object({
      watching: boolean('false stops watching the folder. true changes nothing: only the person picks a folder to watch.'),
      lookAgain: boolean('Read the folder again now.'),
    }),
    run: async (args: { watching?: boolean; lookAgain?: boolean }, host) => {
      if (args.watching !== undefined || args.lookAgain) {
        const watched = host.state().watchedFolder
        if (watched === null) fail(`${NOT_WATCHING_HERE} Nothing was changed.`)
        if (args.watching === true && (watched === 'asking' || watched.folder === null)) {
          fail('No folder is watched, and picking one is the person\'s to do: Choose on Voice memos under Local, or Settings, Voice memos folder, Choose folder. Nothing was changed.')
        }
        if (args.watching === false) await host.stopWatchingFolder()
        else if (args.lookAgain) await host.lookAtWatchedFolder()
      }
      await host.settle()
      return describeWatchedFolder(host)
    },
  },
]
