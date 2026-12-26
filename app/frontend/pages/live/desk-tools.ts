import { createContext } from 'react'

import { MASTER_OWNER } from '@kieranklaassen/live-mix'
import { DEVICE_SKINS } from '@kieranklaassen/live-mix/react'

import { INPUT_TRACK, SYNTH_TRACK } from '@/audio/arrangement-score'
import { deskName, type DeskId, type MixDesk } from '@/audio/desks'
import { ownKey } from '@/audio/own-key'

// What the mixer's own parts ask of the desk the mix is on: the page hands
// it to the bottom bar, whose tabs' row, strips and chains all show it.

/** The desk the mix is on, and what a person does with it: the page does each, as one step of undo. */
export interface DeskTools {
  state: MixDesk
  /** The desks there are, in the engine's order. */
  desks: readonly DeskId[]
  /** Puts the mix on a desk, or on none. */
  onPick: (desk: DeskId | null) => void
  /** How much of the desk there is (0 to 2), or how much it hisses (0 to 1). */
  onValue: (value: 'amount' | 'hiss', to: number) => void
  /** A hand took one of the two, or let it go: what it turns meanwhile is one step. */
  onHeld: (held: boolean) => void
  /** The desk before and this one change places. */
  onCompare: () => void
  /** Takes one channel off the desk, or the desk's sum off the Master. */
  onTakeOff: (owner: string) => void
  /** Puts channels that are off the desk back on it, by the owner of their strip: every one where none is named. */
  onPutBack: (owners?: readonly string[]) => void
}

/** Null where the mix has no desks to stand on: a strip drawn by itself. */
export const DeskContext = createContext<DeskTools | null>(null)

/** What a mix on no desk is called wherever a desk's name would stand. */
export const NO_DESK = 'No desk'

export const deskCalled = (desk: string | null): string => (desk === null ? NO_DESK : deskName(desk))

/** The colours of a desk's plate; null for a desk that has no look here, and for none. */
export function deskPlate(desk: string | null): { plate: string; ink: string } | null {
  return desk !== null && ownKey(DEVICE_SKINS, desk) ? DEVICE_SKINS[desk] : null
}

/** `amount` and `hiss` as they are read and typed: in percent. */
export const percentOf = (value: number): number => Math.round(value * 100)

/** What a strip's channel is called: the fixed ones by their place, a sound's by its own name. */
export function channelCalled(owner: string, sounds: readonly { name: string; strip: { name: string } }[]): string | null {
  if (owner === SYNTH_TRACK) return 'Keys'
  if (owner === INPUT_TRACK) return 'Mic'
  if (owner === MASTER_OWNER) return 'Master'
  return sounds.find((channel) => channel.strip.name === owner)?.name ?? null
}
