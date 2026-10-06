// Made instruments: instruments of the person's own, kept in their library
// and played through the Zone Sampler (`audio/made-instruments.ts`). The tools
// that list, load, rename and delete them.

import { INSTRUMENT_NAME_MAX, instrumentBytes, instrumentName, keyName, megabytes, type MadeInstrument } from '@/audio/made-instruments'

import type { AgentHost } from '../host'
import { NO_ARGUMENTS, fail, object, string, type AgentTool } from '../tool'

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

const INSTRUMENT = string('The instrument, by its id or its name (list_instruments has both).')

export const instrumentTools: AgentTool[] = [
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
