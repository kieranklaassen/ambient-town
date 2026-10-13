// Made instruments: instruments of the person's own, kept in their library
// and played through the Zone Sampler (`audio/made-instruments.ts`). The tools
// that list, preview, load, rename and delete them, and that edit their sounds.

import { INSTRUMENT_FORMATS, type InstrumentFormat } from '@/audio/instrument-files'
import { GUIDE_HI_KEY, GUIDE_LO_KEY, LAYER_GAP_DB, PLAYED_AGAIN, ROUND_ROBIN_MAX, type PlayedAgain } from '@/audio/instrument-zones'
import { INSTRUMENT_NAME_MAX, SOUND_GAIN_MAX_DB, SOUND_GAIN_MIN_DB, instrumentBytes, instrumentName, isSoundEdited, keyName, megabytes, type MadeInstrument } from '@/audio/made-instruments'

import type { AgentHost } from '../host'
import { soundTimes, type EditScope, type SoundEditSec, type SoundsStanding } from '@/pages/live/use-instrument-editor'
import { PULL_HITS_FROM, PULL_MAX_SEC, momentName } from '@/pages/live/use-pull-instrument'

import { NO_ARGUMENTS, boolean, choice, fail, integer, list, number, object, round, string, type AgentTool } from '../tool'
import { findSound, needEngine } from './shared'

/** Whose edits of an instrument's sounds a tool reads or changes. */
const EDIT_SCOPES = ['piece', 'library'] as const satisfies readonly EditScope[]
/** Where a piece's own edits are saved to. */
const SAVE_TO = ['instrument', 'new'] as const

/** One instrument of the library as an agent is told of it. */
export function describeInstrument(instrument: MadeInstrument) {
  const roots = [...new Set(instrument.zones.map((zone) => zone.rootKey))].sort((a, b) => a - b)
  return {
    id: instrument.id,
    name: instrument.name,
    // played: notes played into the live input; pulled: found in a recording; imported: opened from a file.
    from: instrument.from,
    zones: instrument.zones.length,
    sampledKeys: roots.map(keyName),
    memory: megabytes(instrumentBytes(instrument.sounds)),
    // The take that holds its sounds, listed under Takes.
    takeId: instrument.take,
    // How many of its sounds are trimmed, faded or set to a level of their own (edit_instrument_sounds reads and changes them).
    sounds: instrument.sounds.length,
    soundsEdited: instrument.sounds.filter(isSoundEdited).length,
  }
}

/**
 * An instrument's sounds as an agent is told of them: times in seconds from
 * the start of each sound as it was made, at the rate of its recording.
 */
export function describeSounds(instrument: MadeInstrument, sampleRate: number, standing: SoundsStanding) {
  return {
    instrument: { id: instrument.id, name: instrument.name },
    // Whose edits these are: "piece" is the open piece's own, which stay in the piece; "library" is the instrument's in the library.
    in: standing.where,
    // True where the open piece plays it: an edit in the piece is under the keys as soon as it is made.
    playing: standing.playing,
    // Where it plays it: whether the piece keeps edits of its own (false: it plays the instrument as the library has it,
    // and follows the library's), and how many sounds play otherwise in the piece than in the library.
    ...(standing.playing ? { pieceKeepsItsOwnEdits: standing.own, soundsThatDifferFromLibrary: standing.differs } : {}),
    // In the order they lie in the instrument's recording. madeSec is how long a sound was made; playsSec is what its trim leaves.
    sounds: instrument.sounds.map((sound) => {
      const times = soundTimes(sound, sampleRate)
      return {
        name: sound.name,
        keys: [...new Set(instrument.zones.filter((zone) => zone.sample === sound.name).map((zone) => keyName(zone.rootKey)))],
        madeSec: round(times.madeSec),
        startSec: round(times.startSec),
        endSec: round(times.endSec),
        playsSec: round(times.endSec - times.startSec),
        fadeInSec: round(times.fadeInSec),
        fadeOutSec: round(times.fadeOutSec),
        gainDb: times.gainDb,
        edited: times.edited,
      }
    }),
    soundsEdited: instrument.sounds.filter(isSoundEdited).length,
  }
}

/** The made instrument the piece plays, and the library's instruments. */
export function describeInstruments(host: AgentHost) {
  const { madeInstrument } = host.state()
  return {
    playing: madeInstrument.named
      ? {
          id: madeInstrument.named.id,
          name: madeInstrument.named.name,
          // False where the piece names an instrument that is not here: the keys then play the Zone Sampler's own tones.
          here: madeInstrument.missing === null,
          ...(madeInstrument.missing ? { missing: madeInstrument.missing } : {}),
          memoryUsed: megabytes(madeInstrument.usedBytes),
          memoryBudget: megabytes(madeInstrument.budgetBytes),
          // The piece keeps edits of its own for the instrument's sounds, in place of the library's (edit_instrument_sounds), and how many sounds play otherwise here than in the library.
          keepsItsOwnEdits: madeInstrument.own,
          soundsThatDifferFromLibrary: madeInstrument.differs,
          ...(madeInstrument.thinned ? { thinned: madeInstrument.thinned } : {}),
        }
      : null,
    instruments: host.made.snapshot.instruments.map(describeInstrument),
  }
}

/** How long an answer waits for an instrument that was put under the keys to be read from its take. */
const LANDS_WITHIN_MS = 4000

/**
 * The made instruments once the one just put under the keys has landed. The
 * page names what plays only when the instrument's sounds have been read
 * from its take and handed to the Zone Sampler, a moment after the load
 * itself answers: this waits for that, so `playing` is the one that plays.
 * One that has still not landed is named as on its way, never as null.
 */
async function describeLanded(host: AgentHost, instrument: MadeInstrument) {
  const until = Date.now() + LANDS_WITHIN_MS
  while (host.state().madeInstrument.named?.id !== instrument.id && Date.now() < until) {
    await new Promise((resolve) => setTimeout(resolve, 25))
    await host.settle()
  }
  const described = describeInstruments(host)
  if (described.playing?.id === instrument.id) return described
  return { ...described, playing: { id: instrument.id, name: instrument.name, loading: true as const } }
}

/** The instrument an id or a name names; fails with the ones there are. */
export function findInstrument(host: AgentHost, wanted: string): MadeInstrument {
  const { instruments } = host.made.snapshot
  const found =
    instruments.find((instrument) => instrument.id === wanted) ??
    instruments.find((instrument) => instrument.name.toLowerCase() === wanted.trim().toLowerCase())
  if (found) return found
  return fail(
    instruments.length === 0
      ? 'There are no made instruments yet: sample_instrument makes one from notes played into the live input, pull_instrument from a recording.'
      : `No made instrument has the id or name "${wanted}": there are ${instruments.map((instrument) => `"${instrument.name}"`).join(', ')}.`,
  )
}

/** Instrument in the Record panel, as an agent is told of it. */
export function describeSampling(host: AgentHost) {
  const { sampling } = host.state()
  return {
    recording: sampling.recording,
    playedAgain: sampling.again,
    name: sampling.name,
    // Lowest first. reaches is the span of keys each sampled key plays; takes counts its velocity layers and the takes that take turns.
    sampledKeys: sampling.keys.map((one) => ({ key: one.key, name: one.name, takes: one.takes, velocityLayers: one.layers, reaches: [keyName(one.lo), keyName(one.hi)] })),
    lastNote: sampling.last ? { key: sampling.last.key, name: sampling.last.name, cents: sampling.last.cents, durationSec: round(sampling.last.durationSec, 2), levelDb: round(sampling.last.levelDb, 1) } : null,
    askedFor: sampling.asked === null ? null : { key: sampling.asked, name: keyName(sampling.asked) },
    memoryUsed: megabytes(sampling.usedBytes),
    memoryBudget: megabytes(sampling.budgetBytes),
    unpitchedLetGo: sampling.skipped,
    ...(sampling.note ? { note: sampling.note } : {}),
  }
}

/** Pull instrument's window, as an agent is told of it. */
export function describePull(host: AgentHost) {
  const { pull } = host.state()
  if (!pull.sound) return { open: false as const, ...(pull.note ? { note: pull.note } : {}) }
  const kept = pull.moments.filter((moment) => moment.kept)
  return {
    open: true as const,
    sound: { soundId: pull.sound.soundId, name: pull.sound.name, durationSec: round(pull.sound.durationSec, 2) },
    // In the order they sound. is: a key's name for a note, "hit" for a sound without a steady pitch. landsOn: the key a kept moment plays on.
    moments: pull.moments.map((moment) => ({
      id: moment.id,
      is: momentName(moment),
      ...(moment.key === null ? {} : { key: moment.key, cents: moment.cents }),
      fromSec: round(moment.fromSec, 2),
      toSec: round(moment.toSec, 2),
      levelDb: round(moment.levelDb, 1),
      kept: moment.kept,
      ...(moment.kept && moment.landsOn !== null ? { landsOn: { key: moment.landsOn, name: keyName(moment.landsOn) } } : {}),
    })),
    notes: pull.moments.filter((moment) => moment.key !== null).length,
    hits: pull.moments.filter((moment) => moment.key === null).length,
    kept: kept.length,
    hitsFrom: { key: pull.hitsFrom, name: keyName(pull.hitsFrom) },
    name: pull.name,
    memoryUsed: megabytes(pull.usedBytes),
    memoryBudget: megabytes(pull.budgetBytes),
    hearing: pull.hearing,
    ...(pull.note ? { note: pull.note } : {}),
  }
}

const INSTRUMENT = string('The instrument, by its id or its name (list_instruments has both).')

export const instrumentTools: AgentTool[] = [
  {
    name: 'sample_instrument',
    title: 'Sample an instrument played into the input',
    description:
      `Instrument in the Record panel: the person plays the notes of an instrument one at a time into the live input, and each is caught (its start by its rise out of the room, its end by its dying away or the next note, its pitch by the pitch tracker), named for its key, trimmed, and laid as a zone that reaches halfway to its neighbours, so every key plays. on true starts listening, but only over a live input that is already on: this never opens the microphone, which is the person's to switch on (set_live_input, or their press on Record in the panel); a new recording starts with nothing caught. on false stops and makes an instrument of what was caught: it is named (name, at most ${INSTRUMENT_NAME_MAX} characters, else "Instrument" with a number), put in the library (list_instruments) and put under the keys; its sounds are one take. playedAgain is what a key played a second time does: "replace" takes the old one's place, "round-robin" keeps up to ${ROUND_ROBIN_MAX} takes that take turns; either way two takes of one key more than ${LAYER_GAP_DB} dB apart are a soft and a loud velocity layer. nextKey true names the key that would be the most use to play next and rings it for the person (octaves of the first note first, then its fifths, then the middle of the widest gap, between ${keyName(GUIDE_LO_KEY)} and ${keyName(GUIDE_HI_KEY)}); nothing is asked for otherwise, and notes are taken in any order. dropLast true lets the last note caught go; dropKey lets every take of that key go. Without arguments it only reports: the keys sampled and how far each reaches, the last note, the memory used of the Zone Sampler's budget, and how many sounds without a steady pitch were let go. You cannot hear the notes; the person plays and listens. playedAgain is kept in the browser.`,
    area: 'input',
    input: object({
      on: boolean('Start listening for notes over a live input that is already on (true), or stop and make the instrument (false).'),
      playedAgain: choice('What a key played again does.', PLAYED_AGAIN),
      name: string('The name the instrument will have.', { maxLength: INSTRUMENT_NAME_MAX }),
      nextKey: boolean('Name and ring the key that would be the most use to play next.'),
      dropLast: boolean('Let the last note caught go.'),
      dropKey: integer('Let every take of this key go, as a MIDI note.', { minimum: 0, maximum: 127 }),
    }),
    run: async (args: { on?: boolean; playedAgain?: PlayedAgain; name?: string; nextKey?: boolean; dropLast?: boolean; dropKey?: number }, host) => {
      const state = host.state()
      if (args.on !== undefined || args.nextKey) needEngine(host)
      if (args.on === true && !state.input.enabled && !state.sampling.recording) {
        fail('The live input is off, and Instrument does not open the microphone for you: ask the person to press Record in the Record panel themselves, or switch the input on with set_live_input if they asked for that, then try again.')
      }
      if (args.dropKey !== undefined && !state.sampling.keys.some((one) => one.key === args.dropKey)) {
        fail(`${keyName(args.dropKey)} (${args.dropKey}) is not sampled: the sampled keys are ${state.sampling.keys.map((one) => `${one.name} (${one.key})`).join(', ') || 'none'}.`)
      }
      if (args.dropLast && !state.sampling.last) fail('No note has been caught, so there is none to let go.')
      if (Object.values(args).every((value) => value === undefined)) return describeSampling(host)
      const outcome = await host.sampleInstrument({ on: args.on, again: args.playedAgain, name: args.name, next: args.nextKey, dropLast: args.dropLast, dropKey: args.dropKey })
      await host.settle()
      if (outcome.made && !outcome.made.made) fail(outcome.made.reason)
      if (!outcome.done) fail(`Instrument did not take that: ${host.state().sampling.note ?? 'what was asked could not be done'}`)
      return {
        ...describeSampling(host),
        ...(outcome.made?.made ? { made: describeInstrument(outcome.made.instrument), ...(outcome.made.notLoaded ? { notUnderTheKeys: outcome.made.notLoaded } : {}), ...(outcome.made.notLoaded ? describeInstruments(host) : await describeLanded(host, outcome.made.instrument)) } : {}),
      }
    },
  },
  {
    name: 'pull_instrument',
    title: 'Pull an instrument out of a recording',
    description:
      `Pull instrument, a row of a sound's menu (a right-click on its row in the browser or on a stroke of it; under a finger the ⋯ cell on the row, or a long press on the stroke), and Find's Pull instrument for the sound in hand: a recording is opened in a window as a wave with every note and every hit in it found, marked and named, a note by its key and a sound without a steady pitch as a hit. soundId opens a sound (any sound list_sounds lists, up to ${PULL_MAX_SEC} s) and finds them; close true shuts the window, making nothing. keep and letGo take moments' ids: a kept note lands on its key, tuned to it, and a kept hit on a key of its own, the first on hitsFrom (a MIDI note, C1 = 24 to begin with) and the next on the keys above, at its own pitch whatever the key. keepAllNotes true keeps every note; keepNone true lets all go. Two kept notes of one key take turns (round robin), or are a soft and a loud velocity layer when more than ${LAYER_GAP_DB} dB apart. hear plays a moment by its id beside the piece (0 stops): by hand a press hears a moment and the next press keeps it. name is what the instrument will be called (else the sound's name and "instrument"). make true makes an instrument of what is kept: it goes into the library (list_instruments) and under the keys, its sounds become one take, each note reaches halfway to its neighbours, and the window shuts; the answer waits until it plays and names it as playing (loading true there: its sounds were still being read from the take, and list_instruments says when it plays). Without arguments it reports the window. The recording itself is never changed. You cannot hear the moments; the person does. Fails when a moment named is not there, when what is kept would not fit the Zone Sampler, or when make is asked with nothing kept.`,
    area: 'devices',
    input: object({
      soundId: integer('Open this sound in the window.'),
      close: boolean('Shut the window without making anything.'),
      keep: list('Moments to keep, by id.', integer('A moment\'s id.', { minimum: 1 })),
      letGo: list('Kept moments to let go, by id.', integer('A moment\'s id.', { minimum: 1 })),
      keepAllNotes: boolean('Keep every note that was found.'),
      keepNone: boolean('Let every kept moment go.'),
      hitsFrom: integer('The key the first kept hit goes on, as a MIDI note.', { minimum: PULL_HITS_FROM.min, maximum: PULL_HITS_FROM.max }),
      name: string('The name the instrument will have.', { maxLength: INSTRUMENT_NAME_MAX }),
      hear: integer('Play the moment with this id; 0 stops what plays.', { minimum: 0 }),
      make: boolean('Make an instrument of what is kept, and put it under the keys.'),
    }),
    run: async (args: { soundId?: number; close?: boolean; keep?: number[]; letGo?: number[]; keepAllNotes?: boolean; keepNone?: boolean; hitsFrom?: number; name?: string; hear?: number; make?: boolean }, host) => {
      if (Object.values(args).every((value) => value === undefined)) return describePull(host)
      if (args.close) {
        host.closePull()
        await host.settle()
        return describePull(host)
      }
      if (args.soundId !== undefined) {
        needEngine(host)
        const sound = findSound(host, args.soundId)
        if (!(await host.openPull(sound.id))) fail(host.state().pull.note ?? `"${sound.name}" could not be opened.`)
        await host.settle()
      }
      const { pull } = host.state()
      const changes = args.keep !== undefined || args.letGo !== undefined || args.keepAllNotes !== undefined || args.keepNone !== undefined || args.hitsFrom !== undefined || args.name !== undefined || args.hear !== undefined
      if ((changes || args.make) && !pull.sound) fail('No sound is open in Pull instrument: give a soundId to open one.')
      const named = [...(args.keep ?? []), ...(args.letGo ?? []), ...(args.hear ? [args.hear] : [])]
      const missing = named.filter((id) => !pull.moments.some((moment) => moment.id === id))
      if (missing.length > 0) fail(`No moment has the id ${missing.join(', ')}: the moments are ${pull.moments.map((moment) => moment.id).join(', ') || 'none'}.`)
      if (args.hear !== undefined && args.hear > 0) needEngine(host)
      if (changes) {
        const done = await host.setPull({ keep: args.keep, letGo: args.letGo, keepAllNotes: args.keepAllNotes, keepNone: args.keepNone, hitsFrom: args.hitsFrom, name: args.name, hear: args.hear === undefined ? undefined : args.hear === 0 ? null : args.hear })
        await host.settle()
        if (!done) fail(`Pull instrument did not take that: ${host.state().pull.note ?? 'what was asked could not be done'}`)
      }
      if (args.make) {
        needEngine(host)
        const outcome = await host.makePulled()
        await host.settle()
        if (!outcome.made) fail(outcome.reason)
        return { made: describeInstrument(outcome.instrument), ...(outcome.notLoaded ? { notUnderTheKeys: outcome.notLoaded } : {}), ...(outcome.notLoaded ? describeInstruments(host) : await describeLanded(host, outcome.instrument)) }
      }
      return describePull(host)
    },
  },
  {
    name: 'import_instrument',
    title: 'Load less of an opened instrument file',
    description:
      'Instrument file, the row at the head of the list in Presets: Open files and Folder open an .sfz or a .dspreset file together with the samples it names as a made instrument, which goes into the library and under the keys. Choosing the files is the person\'s: a browser shows its file picker only to them, so this tool cannot open one. What it does is the rest: without arguments it reports what the last opening or export said (what the file asks for that is not played, samples that were not picked, what did not fit), and whether an instrument waits because it needs more than the Zone Sampler\'s sample memory. loadLess true loads that one thinned until it fits, in this order: stereo folded to mono, one take of each round robin, one velocity layer, every other sampled key; the keys left out play the nearest one kept. dismiss true puts the note away and lets a waiting instrument go. No other instrument format is read. Fails when loadLess is asked and nothing waits.',
    area: 'devices',
    input: object({
      loadLess: boolean('Load the instrument that did not fit, thinned until it does.'),
      dismiss: boolean('Put the note away; an instrument that waits is let go.'),
    }),
    run: async (args: { loadLess?: boolean; dismiss?: boolean }, host) => {
      const told = () => {
        const { instrumentFiles } = host.state()
        return { said: instrumentFiles.note ? instrumentFiles.note.split('\n') : [], waitsForLoadLess: instrumentFiles.waiting }
      }
      if (args.dismiss) {
        host.dismissInstrumentNote()
        await host.settle()
        return told()
      }
      if (!args.loadLess) return told()
      needEngine(host)
      if (!host.state().instrumentFiles.waiting) fail('No instrument is waiting to be loaded thinned: the person opens one with Open files or Folder at the head of the list in Presets.')
      const outcome = await host.thinInstrument()
      await host.settle()
      if (!outcome.instrument) fail(outcome.report.join(' '))
      return { opened: describeInstrument(outcome.instrument), said: outcome.report, ...describeInstruments(host) }
    },
  },
  {
    name: 'export_instrument',
    title: 'Export a made instrument as SFZ or .dspreset',
    description:
      'Writes a made instrument out as a file other samplers read, with its samples: the sfz and dsp cells at the foot of Presets once its row is picked. Each sound is written as it is edited now. format "sfz" writes an .sfz text file, "dspreset" a .dspreset one; either comes with every sound as a WAV file under samples/, all in one zip handed to the person\'s downloads. Nothing goes to a server. said lists what the format could not hold. Fails when there is no such instrument, or when the take that holds its sounds is not in this browser.',
    area: 'devices',
    input: object({ instrument: INSTRUMENT, format: choice('The kind of instrument file to write.', INSTRUMENT_FORMATS) }, ['instrument', 'format']),
    run: async (args: { instrument: string; format: InstrumentFormat }, host) => {
      const instrument = findInstrument(host, args.instrument)
      const outcome = await host.exportInstrument(instrument.id, args.format)
      await host.settle()
      if (!outcome.saved) fail(outcome.report.join(' '))
      return { saved: outcome.saved, where: "The person's downloads", said: outcome.report }
    },
  },
  {
    name: 'list_instruments',
    title: 'List the made instruments',
    description:
      'The instruments of the person\'s own making, as the browser lists them at the head of Presets, under Made, ahead of the made presets: each with its id, name, where it came from (played into the live input, pulled out of a recording, or imported from a file), how many zones it has, the keys that were sampled, the sample memory it takes, the take that holds its sounds, and how many of its sounds are edited (edit_instrument_sounds). playing is the one this piece plays through the Zone Sampler, or null, with whether the piece keeps edits of its own for its sounds in place of the library\'s (keepsItsOwnEdits) and how many sounds then play otherwise in the piece than in the library; here false means the piece names an instrument that is not in this library, with why: the piece is whole all the same, and the keys play the Zone Sampler\'s own tones.',
    area: 'devices',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: (_args: Record<string, never>, host) => describeInstruments(host),
  },
  {
    name: 'audition_instrument',
    title: 'Preview a made instrument',
    description:
      'Plays a made instrument beside the session without loading it: the play cell on its row under Presets, Made. Its sampled keys sound one after the other, lowest first (of many, eight spread from the lowest to the highest), through the Zone Sampler the keys would play it through, with its sounds as they are edited now. stop_audition stops it. You cannot hear it; the person does. Fails when there is no such instrument, or when the recording that holds its sounds is not in this browser.',
    area: 'devices',
    input: object({ instrument: INSTRUMENT }, ['instrument']),
    needsAudio: true,
    run: async (args: { instrument: string }, host) => {
      needEngine(host)
      const instrument = findInstrument(host, args.instrument)
      const refused = await host.previewMadeInstrument(instrument.id)
      await host.settle()
      if (refused) fail(refused)
      return { previewing: instrument.name }
    },
  },
  {
    name: 'edit_instrument_sounds',
    title: 'Edit the sounds of a made instrument',
    description:
      `Edit sounds, at the foot of Presets once an instrument of the person's own is picked: where each sound of the instrument starts and stops, how it fades in and out, and its level beside the others. Times are seconds from the start of the sound as it was made. startSec and endSec trim it (endSec 0 is its end as it was made); fadeInSec and fadeOutSec are straight fades inside what the trim leaves, from where it starts and to where it stops, and never overlap: one given alone is held to where the other begins, and the answer says what it came to; gainDb is its level, ${SOUND_GAIN_MIN_DB} to ${SOUND_GAIN_MAX_DB}, 0 as it was made. sound names one sound (the answer lists them, with the keys each plays on); left out, the change goes to every sound, which is how one fade is given to all of them. reset true puts the sound, or every sound, back as it was made. hear true plays the named sound once as it is edited now, at the pitch it was recorded at, beside the piece (stop_audition stops it). With only the instrument it reports its sounds. The recording that holds the sounds is never changed, so every edit can be put back. Where an edit goes is as a set and its preset are in Ableton Live. While the open piece plays the instrument, an edit stays in the piece: it is saved with the piece, it is one undo step, it is under the keys at once, and the instrument in the library is left as it is for every other piece. The answer's "in" says which it was: "piece" or "library". save "instrument" writes the piece's edits over the ones the library's instrument has, so every piece that plays it as the library has it plays it so (the piece keeps its own); save "new" saves the instrument as the piece plays it as a new instrument of the library, under name or else the name it has with a number, and has the piece play that one, as one undo step. revert true lets go of the piece's own edits, so it plays the instrument as the library has it again and follows it: one undo step. A piece that has never had an edit of its own plays the instrument as the library has it, so save "instrument" and revert are refused for it: there is nothing of its own to save or let go of. An instrument the open piece does not play is edited in the library, and that edit is not on the undo history; reset undoes it. in "library" reads or edits the library's instrument even while the piece plays it; in "piece" fails where the piece does not play it. save and revert are each given alone. You cannot hear the sounds; the person does. Fails when there is no such instrument or sound, or when the recording that holds its sounds is not in this browser.`,
    area: 'devices',
    input: object(
      {
        instrument: INSTRUMENT,
        sound: string('One sound of the instrument, by its name. Left out, a change goes to every sound.'),
        startSec: number('Where the sound starts, in seconds from the start of the sound as it was made.', { minimum: 0 }),
        endSec: number('Where the sound stops, in seconds from the start of the sound as it was made; 0 is its end as it was made.', { minimum: 0 }),
        fadeInSec: number('How long it takes to rise from silence, in seconds; 0 takes the fade away.', { minimum: 0 }),
        fadeOutSec: number('How long it takes to fall to silence, in seconds; 0 takes the fade away.', { minimum: 0 }),
        gainDb: number('Its level beside the other sounds, in dB; 0 as it was made.', { minimum: SOUND_GAIN_MIN_DB, maximum: SOUND_GAIN_MAX_DB }),
        reset: boolean('Put the sound, or every sound, back as it was made.'),
        hear: boolean('Play the named sound once as it is edited now.'),
        in: choice('Whose edits to read or change: the open piece\'s own, or the instrument\'s in the library. Left out: the piece\'s where it plays the instrument, else the library\'s.', EDIT_SCOPES),
        save: choice('Save the open piece\'s own edits: "instrument" writes them over the ones the library\'s instrument has, "new" saves them as a new instrument of the library that the piece then plays.', SAVE_TO),
        name: string(`With save "new": the name of the new instrument, at most ${INSTRUMENT_NAME_MAX} characters. Left out, the name it has, with a number.`),
        revert: boolean('Let go of the open piece\'s own edits: it plays the instrument as the library has it again.'),
      },
      ['instrument'],
    ),
    run: async (
      args: {
        instrument: string
        sound?: string
        startSec?: number
        endSec?: number
        fadeInSec?: number
        fadeOutSec?: number
        gainDb?: number
        reset?: boolean
        hear?: boolean
        in?: EditScope
        save?: (typeof SAVE_TO)[number]
        name?: string
        revert?: boolean
      },
      host,
    ) => {
      const instrument = findInstrument(host, args.instrument)
      const change: SoundEditSec = {}
      if (args.startSec !== undefined) change.startSec = args.startSec
      if (args.endSec !== undefined) change.endSec = args.endSec
      if (args.fadeInSec !== undefined) change.fadeInSec = args.fadeInSec
      if (args.fadeOutSec !== undefined) change.fadeOutSec = args.fadeOutSec
      if (args.gainDb !== undefined) change.gainDb = args.gainDb
      const changes = Object.keys(change).length > 0
      if (args.reset && changes) fail('reset puts a sound back as it was made: give it alone, or the changes without it.')
      if (args.hear && args.sound === undefined) fail('hear plays one sound: name it with sound.')
      if (args.sound === undefined && (args.startSec !== undefined || args.endSec !== undefined) && instrument.sounds.length > 1) {
        fail('startSec and endSec are one sound\'s own: name it with sound. Fades and a level can go to every sound at once.')
      }
      if (args.save !== undefined || args.revert) {
        if (args.save !== undefined && args.revert) fail('save keeps the piece\'s edits and revert lets go of them: give one of the two.')
        if (args.reset || changes || args.hear || args.sound !== undefined) fail(`${args.save !== undefined ? 'save' : 'revert'} is given alone, with the instrument: make the edits first, then ask for it.`)
        if (args.in === 'library') fail(`${args.save !== undefined ? 'save' : 'revert'} is of the open piece's own edits: leave in out.`)
        if (args.name !== undefined && args.save !== 'new') fail('name is the name of a new instrument: give it with save "new".')
        const done = args.save !== undefined ? host.saveInstrumentSounds(instrument.id, args.save, args.name) : host.revertInstrumentSounds(instrument.id)
        await host.settle()
        if (done.refused !== undefined) fail(done.refused)
        // As the piece plays it now: after save "new" that is the new instrument.
        const now = await host.instrumentSounds(done.instrument.id, 'piece')
        if (now.refused !== undefined) fail(now.refused)
        return {
          ...(args.save === 'instrument' && 'saved' in done ? { savedTo: done.instrument.name, soundsChangedInLibrary: done.saved } : {}),
          ...(args.save === 'new' ? { savedAs: done.instrument.name } : {}),
          ...(args.revert ? { reverted: done.instrument.name } : {}),
          ...describeSounds(now.instrument, now.sampleRate, now),
        }
      }
      if (args.name !== undefined) fail('name is the name of a new instrument: give it with save "new".')
      if (args.hear) needEngine(host)
      const outcome = args.reset || changes ? await host.editInstrumentSounds(instrument.id, args.sound ?? null, args.reset ? null : change, args.in) : await host.instrumentSounds(instrument.id, args.in)
      await host.settle()
      if (outcome.refused !== undefined) fail(outcome.refused)
      if (args.sound !== undefined && !outcome.instrument.sounds.some((sound) => sound.name === args.sound)) {
        fail(`"${instrument.name}" has no sound called "${args.sound}": it has ${instrument.sounds.map((sound) => `"${sound.name}"`).join(', ')}.`)
      }
      if (args.hear && args.sound !== undefined) {
        const silent = await host.hearInstrumentSound(instrument.id, args.sound, args.in)
        await host.settle()
        if (silent) fail(silent)
      }
      return { ...describeSounds(outcome.instrument, outcome.sampleRate, outcome), ...(args.hear ? { hearing: args.sound } : {}) }
    },
  },
  {
    name: 'load_instrument',
    title: 'Play a made instrument under the keys',
    description:
      'Puts a made instrument under the keys: a double press on its row under Presets, Made, or Load onto Keys at the foot of the list. The keys\' instrument becomes the Zone Sampler playing it, the piece names it from then on and is saved with it, and it is one undo step. The Zone Sampler\'s knobs (set_instrument_params: tune, fine, attack, release, tone, velocity, volume) shape it. Fails when there is no such instrument.',
    area: 'devices',
    input: object({ instrument: INSTRUMENT }, ['instrument']),
    needsAudio: true,
    run: async (args: { instrument: string }, host) => {
      const instrument = findInstrument(host, args.instrument)
      const refused = await host.loadMadeInstrument(instrument.id)
      await host.settle()
      if (refused) fail(`"${instrument.name}" was not loaded: ${refused}`)
      return { loaded: instrument.name, ...(await describeLanded(host, instrument)) }
    },
  },
  {
    name: 'rename_instrument',
    title: 'Rename a made instrument',
    description: `Gives a made instrument another name, at most ${INSTRUMENT_NAME_MAX} characters: Rename at the foot of Presets once its row is picked. A piece that plays it finds it all the same, by its id. Fails when the name is empty or another instrument has it.`,
    area: 'devices',
    input: object({ instrument: INSTRUMENT, name: string('The new name.') }, ['instrument', 'name']),
    run: async (args: { instrument: string; name: string }, host) => {
      const instrument = findInstrument(host, args.instrument)
      const name = instrumentName(args.name)
      if (name === '') fail('A name has at least one character that is not a space.')
      const taken = host.made.snapshot.instruments.find((other) => other.id !== instrument.id && other.name.toLowerCase() === name.toLowerCase())
      if (taken) fail(`Another instrument is called "${taken.name}": give this one a name of its own.`)
      host.made.renameInstrument(instrument.id, name)
      await host.settle()
      return { renamed: instrument.name, to: name, ...describeInstruments(host) }
    },
  },
  {
    name: 'delete_instrument',
    title: 'Delete a made instrument',
    description:
      'Deletes a made instrument from the library: the × on its row under Presets, Made. It cannot be undone, so ask the person first. The take that holds its sounds stays under Takes (delete_take removes that). The instrument this piece plays cannot be deleted, and the line under the list says so: pick another instrument first (set_instrument). A saved piece that plays it carries a copy of it and puts it back in the library when it is opened; a piece that came without it still opens, and says the instrument is not here.',
    area: 'devices',
    input: object({ instrument: INSTRUMENT }, ['instrument']),
    consequential: true,
    run: async (args: { instrument: string }, host) => {
      const instrument = findInstrument(host, args.instrument)
      const refused = host.deleteMadeInstrument(instrument.id)
      await host.settle()
      if (refused) fail(`"${instrument.name}" was not deleted: ${refused}`)
      return { deleted: instrument.name, ...describeInstruments(host) }
    },
  },
]
