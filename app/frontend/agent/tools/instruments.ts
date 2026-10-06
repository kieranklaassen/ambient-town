// Made instruments: instruments of the person's own, kept in their library
// and played through the Zone Sampler (`audio/made-instruments.ts`). The tools
// that list, load, rename and delete them.

import { GUIDE_HI_KEY, GUIDE_LO_KEY, LAYER_GAP_DB, PLAYED_AGAIN, ROUND_ROBIN_MAX, type PlayedAgain } from '@/audio/instrument-zones'
import { INSTRUMENT_NAME_MAX, instrumentBytes, instrumentName, keyName, megabytes, type MadeInstrument } from '@/audio/made-instruments'

import type { AgentHost } from '../host'
import { NO_ARGUMENTS, boolean, choice, fail, integer, object, round, string, type AgentTool } from '../tool'
import { needEngine } from './shared'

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
          ...(madeInstrument.thinned ? { thinned: madeInstrument.thinned } : {}),
        }
      : null,
    instruments: host.made.snapshot.instruments.map(describeInstrument),
  }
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
        ...(outcome.made?.made ? { made: describeInstrument(outcome.made.instrument), ...(outcome.made.notLoaded ? { notUnderTheKeys: outcome.made.notLoaded } : {}), ...describeInstruments(host) } : {}),
      }
    },
  },
  {
    name: 'list_instruments',
    title: 'List the made instruments',
    description:
      'The instruments of the person\'s own making, as the browser lists them under Presets, Your instruments: each with its id, name, where it came from (played into the live input, pulled out of a recording, or imported from a file), how many zones it has, the keys that were sampled, the sample memory it takes, and the take that holds its sounds. playing is the one this piece plays through the Zone Sampler, or null; here false means the piece names an instrument that is not in this library, with why: the piece is whole all the same, and the keys play the Zone Sampler\'s own tones.',
    area: 'devices',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: (_args: Record<string, never>, host) => describeInstruments(host),
  },
  {
    name: 'load_instrument',
    title: 'Play a made instrument under the keys',
    description:
      'Puts a made instrument under the keys: a press on its row under Presets, Your instruments. The keys\' instrument becomes the Zone Sampler playing it, the piece names it from then on and is saved with it, and it is one undo step. The Zone Sampler\'s knobs (set_instrument_params: tune, fine, attack, release, tone, velocity, volume) shape it. Fails when there is no such instrument.',
    area: 'devices',
    input: object({ instrument: INSTRUMENT }, ['instrument']),
    needsAudio: true,
    run: async (args: { instrument: string }, host) => {
      const instrument = findInstrument(host, args.instrument)
      const refused = await host.loadMadeInstrument(instrument.id)
      await host.settle()
      if (refused) fail(`"${instrument.name}" was not loaded: ${refused}`)
      return { loaded: instrument.name, ...describeInstruments(host) }
    },
  },
  {
    name: 'rename_instrument',
    title: 'Rename a made instrument',
    description: `Gives a made instrument another name, at most ${INSTRUMENT_NAME_MAX} characters: the pencil on its row. A piece that plays it finds it all the same, by its id. Fails when the name is empty or another instrument has it.`,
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
      'Deletes a made instrument from the library: the × on its row. It cannot be undone, so ask the person first. The take that holds its sounds stays under Takes (delete_take removes that). The instrument this piece plays cannot be deleted: pick another instrument first (set_instrument). Another piece that plays it still opens, and says the instrument is not here.',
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
