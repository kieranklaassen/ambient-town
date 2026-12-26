// The desk the mix is on: a strip of one mixing desk at the end of every
// channel and its sum at the head of the master. What a person does with it
// in the panel of the Mix's Desk cell and at the end of a chain is one tool
// here, and every write is the arrangement's own, so it is the same one step
// of undo.

import { MASTER_OWNER } from '@kieranklaassen/live-mix'

import { INPUT_TRACK, SYNTH_TRACK, soundStrip, soundStripOwner } from '@/audio/arrangement-score'
import { deskSeats, deskLine, deskName, deskWord, desksHere, type DeskId } from '@/audio/desks'
import { laidDesk } from '@/audio/desk-strip'
import type { EffectChannel } from '@/audio/live-engine'

import type { AgentHost } from '../host'
import { boolean, choice, fail, number, object, round, type AgentTool } from '../tool'
import { CHANNEL_ARGUMENTS, findSound, needEngine } from './shared'

const NONE = 'none'

/** A channel of the mix by the owner of its strip, as the tools name one. */
function channelOf(host: AgentHost, owner: string) {
  if (owner === SYNTH_TRACK) return { channel: 'instrument' as const, name: 'Keys' }
  if (owner === INPUT_TRACK) return { channel: 'input' as const, name: 'Mic' }
  if (owner === MASTER_OWNER) return { channel: 'master' as const, name: 'Master' }
  const { score } = needEngine(host).arbiter
  const sound = host.arrangement.snapshot.sounds.find(
    (entry) => soundStripOwner(score, entry.sampleId) === owner && soundStrip(score, entry.sampleId).channel === entry.sampleId,
  )
  return { channel: 'sound' as const, ...(sound ? { soundId: sound.sampleId, name: sound.name } : {}) }
}

const aDesk = (desk: string) => ({ desk, name: deskName(desk), word: deskWord(desk) })

/** The desk the mix is on, as the mix tells it; nothing for a mix that is on none. */
export function describeDesk(host: AgentHost) {
  const state = host.arrangement.snapshot.desk
  if (state.desk === null) return null
  return {
    ...aDesk(state.desk),
    ...(state.here
      ? {}
      : { unavailable: true, note: 'This build does not have that desk: the piece keeps it, and the sound passes through it as it is.' }),
    amount: round(state.amount, 4),
    hiss: round(state.hiss, 4),
    channelsOnIt: state.strips,
    ...(state.off.length > 0 ? { offTheDesk: state.off.map((owner) => channelOf(host, owner)) } : {}),
  }
}

/** What `compare` goes to: the desk before, or none. */
function before(host: AgentHost) {
  const { last } = host.arrangement.snapshot.desk
  if (last === undefined) return {}
  return { compareGoesTo: last === null ? { desk: NONE } : aDesk(last) }
}

const DESK_LIST = desksHere()
  .map((desk) => `"${desk}" (${deskName(desk)}, ${deskWord(desk).toLowerCase()}: ${deskLine(desk)})`)
  .join('; ')

interface DeskArguments {
  desk?: DeskId | typeof NONE
  amount?: number
  hiss?: number
  compare?: boolean
  onDesk?: boolean
  channel?: EffectChannel
  soundId?: number
}

/** The strip a call names, by its owner; every one where it names none. */
function ownerNamed(host: AgentHost, { channel, soundId }: DeskArguments): string | undefined {
  if (channel === undefined) {
    if (soundId !== undefined) fail('soundId goes with channel "sound".')
    return undefined
  }
  if (channel !== 'sound' && soundId !== undefined) fail('soundId goes with channel "sound".')
  if (channel === 'instrument') return SYNTH_TRACK
  if (channel === 'input') return INPUT_TRACK
  if (channel === 'master') return MASTER_OWNER
  if (soundId === undefined) fail('Give the soundId of the painted sound.')
  const { score } = needEngine(host).arbiter
  const sound = findSound(host, soundId!)
  const owner = soundStripOwner(score, sound.id)
  if (!deskSeats(score).some((seat) => seat.owner === owner)) {
    fail(`"${sound.name}" has no channel in the mix: nothing is painted with it.`)
  }
  return owner
}

export const deskTools: AgentTool[] = [
  {
    name: 'set_desk',
    title: 'Put the mix on a desk',
    description:
      `Puts the whole mix on one mixing desk, as the Desk cell of the Mix does: every channel (each sound, the Keys and the Mic) then ends in a strip of that desk and the Master begins with its sum, so each sound is coloured by its own strip and all of them together by the sum. The desks: ${DESK_LIST}. "none" takes the mix off its desk. A new piece is on none. A sound that comes later has its strip by itself, and a channel that goes takes its strip along. amount is how much of the desk there is (0 none of it, 1 the desk as it is, 2 twice that), hiss how much of its noise (0 none, 1 all); both are for every strip at once, go along to the next desk, and can be given with a desk or alone. compare: true changes places with the desk before (or with none), as it stood, to hear one against the other: call it, listen, call it again; back where it began it leaves no undo step. onDesk: false takes one channel off the desk and leaves the rest on it, onDesk: true puts one back, or with no channel every one that is off. It is for a mix that wants one character from end to end; one sound alone is coloured with add_effect. A desk changes the level a little: listen before and after. Changing it while the piece plays dips the sound for a moment and does not click. A strip is an effect of its channel, marked deskOfTheMix in the chain, so update_effect turns its own knobs. Saved with the piece, and one call is one undo step. Returns the desk as the mix is on it, and the desks there are.`,
    area: 'mix',
    input: object({
      desk: choice('The desk, or "none".', [NONE, ...desksHere()]),
      amount: number('How much of the desk, 0 to 2; 1 is the desk as it is.', { minimum: 0, maximum: 2 }),
      hiss: number("How much of the desk's noise, 0 (none) to 1.", { minimum: 0, maximum: 1 }),
      compare: boolean('true: change places with the desk before.'),
      onDesk: boolean('One channel on the desk (true) or off it (false); with true and no channel, every one that is off.'),
      channel: { ...CHANNEL_ARGUMENTS.channel, description: 'With onDesk: the channel.' },
      soundId: CHANNEL_ARGUMENTS.soundId,
    }),
    needsAudio: true,
    run: async (args: DeskArguments, host) => {
      const engine = needEngine(host)
      const { arrangement } = host
      const picks = args.desk !== undefined || args.amount !== undefined || args.hiss !== undefined
      const asked = [picks, args.compare === true, args.onDesk !== undefined].filter(Boolean).length
      if (asked === 0) fail('Give desk, amount or hiss; or compare: true; or onDesk.')
      if (asked > 1) fail('Give one at a time: a desk with its amount and hiss, compare, or onDesk.')
      if (args.onDesk === undefined && (args.channel !== undefined || args.soundId !== undefined)) {
        fail('channel and soundId go with onDesk: the desk, amount and hiss are for the whole mix.')
      }
      const now = arrangement.snapshot.desk
      let changed: boolean
      if (args.compare) {
        if (now.last === undefined) fail('There is no desk before this one to compare with: put the mix on another first.')
        if (now.last !== null && !desksHere().some((desk) => desk === now.last)) {
          fail(`The desk before was ${deskName(now.last)}, which this build does not have.`)
        }
        changed = arrangement.compareDesk()
      } else if (args.onDesk !== undefined) {
        if (now.desk === null) fail('The mix is on no desk: give desk first.')
        const owner = ownerNamed(host, args)
        if (args.onDesk) {
          if (!now.here) fail(`This build does not have ${deskName(now.desk)}, so no channel can be put on it.`)
          changed = arrangement.putBackOnDesk(owner === undefined ? undefined : [owner])
        } else {
          if (owner === undefined) fail('Give the channel to take off the desk; desk "none" takes the whole mix off it.')
          changed = arrangement.takeOffDesk(owner!)
        }
      } else {
        const values = { amount: args.amount, hiss: args.hiss }
        const desk = args.desk === undefined ? now.desk : args.desk === NONE ? null : args.desk
        if (desk === null && (args.amount !== undefined || args.hiss !== undefined)) {
          fail('amount and hiss are a desk\'s, and the mix is on none: give desk as well.')
        }
        if (args.desk === undefined && !now.here) fail(`This build does not have ${deskName(now.desk!)}, so it cannot be turned.`)
        changed = arrangement.setDesk(desk as DeskId | null, values)
      }
      await engine.whenRendered()
      await host.settle()
      // The engine only logs a device it could not make: a desk that is written and not there is said as it is.
      const { score } = engine.arbiter
      const unmade = deskSeats(score).flatMap(({ owner }) => {
        const laid = laidDesk(score, owner)
        return laid && !engine.deviceInGraph(laid.id) ? [laid] : []
      })
      if (changed && host.arrangement.snapshot.desk.here && unmade.length > 0) {
        fail(`${deskName(unmade[0].deviceId)} could not be loaded here, so it makes no sound. It is written in the piece all the same: undo takes it out.`)
      }
      return {
        ...(changed ? {} : { note: 'The mix stood like that already: nothing was changed.' }),
        desk: describeDesk(host) ?? { desk: NONE },
        ...before(host),
        desks: desksHere().map((desk) => ({ ...aDesk(desk), does: deskLine(desk) })),
      }
    },
  },
]
