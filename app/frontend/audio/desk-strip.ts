// A desk's strip among the effects of a chain.
//
// A mix that is on a desk (`desks.ts`) has a strip of it at the end of each
// channel's chain and its sum at the head of the master's. Both are devices
// like any other, and what edits a chain has to know them: an effect added to
// a channel goes in front of its strip, as it is plugged in ahead of a desk
// and not behind it, and a chain put in the place of another leaves the strip
// where it is.

import { MASTER_OWNER, deskDeviceId, findStripHost, type Score, type ScoreDevice } from '@kieranklaassen/live-mix'

const LAID = deskDeviceId('')

/** Whether a device of the document is the strip or the sum of the desk its mix is on, and not one a person put in. */
export function isLaidDesk(device: Pick<ScoreDevice, 'id'>): boolean {
  return device.id.startsWith(LAID)
}

function insertsOf(score: Score, owner: string): readonly ScoreDevice[] {
  return owner === MASTER_OWNER ? score.master.inserts : (findStripHost(score, owner)?.strip.inserts ?? [])
}

/** The strip laid on a channel, or the sum on the master; null where there is none. */
export function laidDesk(score: Score, owner: string): ScoreDevice | null {
  const id = deskDeviceId(owner)
  return insertsOf(score, owner).find((device) => device.id === id) ?? null
}

/** Where a channel's strip stands while it is the last thing in the chain, which is where what is added goes; undefined otherwise. */
export function deskStripIndex(score: Score, owner: string): number | undefined {
  if (owner === MASTER_OWNER) return undefined
  const inserts = insertsOf(score, owner)
  const last = inserts.length - 1
  return last >= 0 && isLaidDesk(inserts[last]) ? last : undefined
}

/** How many of the master's inserts are the desk's sum at its head: 1, or 0 for a mix whose sum is not there. */
export function deskSumsAhead(score: Score): number {
  const first = score.master.inserts[0]
  return first && isLaidDesk(first) ? 1 : 0
}
