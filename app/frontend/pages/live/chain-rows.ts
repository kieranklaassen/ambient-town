import { describeFactoryDevice, type ChainPatch } from '@/audio/factory'
import type { DeviceChannel } from './device-strip'

// What the two lists of chains share: the Chains list of the browser and the
// list the Add effect place opens.

/** A chain's effects by name, in the order the signal runs through them. */
export function chainSteps(patch: ChainPatch): string[] {
  return patch.effects.map((effect) => describeFactoryDevice(effect.deviceId)?.name ?? effect.deviceId)
}

/** What each channel is, in the words of what suits it: "Fits keys", "Fits a sound". The pickers sort by it, whatever the chain in hand is called. */
export const SUITS: Readonly<Record<DeviceChannel, string>> = {
  instrument: 'keys',
  sound: 'a sound',
  input: 'a mic',
  master: 'a master',
}

/** The words of the tick that puts what suits a channel first. */
export const fitsFirst = (channel: DeviceChannel): string => `Fits ${SUITS[channel]} first`

/**
 * The chain groups that suit each channel, first one first: what "For Keys",
 * "For Sound", "For Mic" and "For Master" of the browser, and "Fits keys
 * first" of the picker, put at the head of the list. The
 * rule is small on purpose. Notes played on Keys are dry and short, so they
 * get a room, repeats and movement. Strokes are finished sounds laid on the
 * field, so they get what changes their grain: tape, texture and pitch. A
 * voice or an instrument at the Mic wants repeats to play against and a room.
 * The Master group was made for the whole mix and nothing else is.
 */
export const CHAIN_GROUPS_FOR: Readonly<Record<DeviceChannel, readonly string[]>> = {
  instrument: ['space', 'echo', 'motion'],
  sound: ['tape', 'texture', 'pitch'],
  input: ['echo', 'space'],
  master: ['master'],
}
