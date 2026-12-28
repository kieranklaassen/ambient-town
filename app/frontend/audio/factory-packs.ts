// The library's packs as the workstation uses them: a hundred presets each
// that share one idea, on the shelf it belongs to, and effect chains in the
// same idea for a pack that has them. A pack of the last shelf is one
// instrument's own presets, five hundred or 250 in ten directions. Their names
// come with the page; their presets and their chains are thousands of entries
// the page does not need to start, so each of the two is a script of its own,
// fetched once the page is up and kept from then on. Until they have arrived
// the lists show the bank alone. The packs' sounds are a third such script
// (factory-sounds.ts).
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server state.

import {
  FACTORY_PACKS,
  loadFactoryPackChains,
  loadFactoryPacks,
  type FactoryChain,
  type FactoryPack,
  type FactoryPreset,
} from '@kieranklaassen/live-mix/dsp'

import { fetchingAnew } from './fetch-anew'

export type { FactoryPack }

/** The packs in the library's order, known before any of their presets are. */
export const PACKS: readonly FactoryPack[] = FACTORY_PACKS

/** The shelves the packs stand on, in the order they are listed, each with its name. */
export const PACK_SHELVES: readonly { id: FactoryPack['shelf']; name: string }[] = [
  { id: 'scenes', name: 'Scenes' },
  { id: 'harmony', name: 'Harmony' },
  { id: 'melody', name: 'Melody' },
  { id: 'time', name: 'Time' },
  { id: 'hands', name: 'Hands' },
  { id: 'instruments', name: 'Instruments' },
]

/** `packs` by their shelves, in the shelves' order, without the shelves that are empty. */
export function shelved(packs: readonly FactoryPack[]): { name: string; packs: readonly FactoryPack[] }[] {
  return PACK_SHELVES.map((shelf) => ({ name: shelf.name, packs: packs.filter((pack) => pack.shelf === shelf.id) })).filter(
    (shelf) => shelf.packs.length > 0,
  )
}

const packsById = new Map(PACKS.map((pack) => [pack.id, pack]))

export function packById(id: string): FactoryPack | undefined {
  return packsById.get(id)
}

/** How many presets the packs hold between them, known before they are fetched. */
export const PACK_PRESET_COUNT = PACKS.reduce((sum, pack) => sum + pack.count, 0)

const NONE: readonly FactoryPreset[] = []

let presets: readonly FactoryPreset[] = NONE
let byId: ReadonlyMap<string, FactoryPreset> = new Map()
let asked: Promise<readonly FactoryPreset[]> | null = null
const listeners = new Set<() => void>()

/** Every pack preset that has arrived: none until `loadPacks` has finished, all of them after. */
export function packPresets(): readonly FactoryPreset[] {
  return presets
}

export function packPresetById(id: string): FactoryPreset | undefined {
  return byId.get(id)
}

/**
 * Fetches the packs' presets, once: every call shares the one fetch. A fetch
 * that failed (the page went offline as it opened) is tried again by the next
 * call.
 */
export function loadPacks(): Promise<readonly FactoryPreset[]> {
  return (asked ??= loadFactoryPacks().then(
    (loaded) => {
      presets = loaded
      byId = new Map(loaded.map((preset) => [preset.id, preset]))
      for (const listener of listeners) listener()
      return loaded
    },
    (failure: unknown) => {
      asked = null
      throw failure
    },
  ))
}

/** Tells `listener` when the packs' presets have arrived. */
export function subscribePacks(listener: () => void): () => void {
  listeners.add(listener)
  return () => listeners.delete(listener)
}

// The packs' chains ---------------------------------------------------------------

/** The packs that have chains, in the library's order: known before any of their chains are. */
export const CHAIN_PACKS: readonly FactoryPack[] = PACKS.filter((pack) => pack.chains > 0)

const chainPacksById = new Map(CHAIN_PACKS.map((pack) => [pack.id, pack]))

/** A pack that has chains, by its id. */
export function chainPackById(id: string): FactoryPack | undefined {
  return chainPacksById.get(id)
}

/** How many chains the packs hold between them, known before they are fetched. */
export const PACK_CHAIN_COUNT = CHAIN_PACKS.reduce((sum, pack) => sum + pack.chains, 0)

const NO_CHAINS: readonly FactoryChain[] = []

let chains: readonly FactoryChain[] = NO_CHAINS
let chainsById: ReadonlyMap<string, FactoryChain> = new Map()
// With no pack that has chains there is nothing to fetch: they have arrived, all none of them.
let chainsArrived = CHAIN_PACKS.length === 0
let chainsAsked: Promise<readonly FactoryChain[]> | null = null
const chainListeners = new Set<() => void>()
// A later fetch asks for the script under a fresh address: the browser keeps the first one as failed (fetch-anew.ts).
// The presets' script cannot be fetched so: it leans on a script of data the browser keeps as failed as well.
const fetchChains = fetchingAnew(loadFactoryPackChains, 'PACK_CHAINS')

/** Every pack chain that has arrived: none until `loadPackChains` has finished, all of them after. */
export function packChains(): readonly FactoryChain[] {
  return chains
}

export function packChainById(id: string): FactoryChain | undefined {
  return chainsById.get(id)
}

/** True once the packs' chains are known: an id nothing knows by then names no factory chain. */
export function packChainsArrived(): boolean {
  return chainsArrived
}

/**
 * Fetches the packs' chains, once: every call shares the one fetch. A fetch
 * that failed (the page went offline as it opened) is tried again by the next
 * call, which asks the network anew. Where no pack has chains nothing is
 * fetched.
 */
export function loadPackChains(): Promise<readonly FactoryChain[]> {
  if (CHAIN_PACKS.length === 0) return Promise.resolve(NO_CHAINS)
  return (chainsAsked ??= fetchChains().then(
    (loaded) => {
      chains = loaded
      chainsById = new Map(loaded.map((chain) => [chain.id, chain]))
      chainsArrived = true
      for (const listener of chainListeners) listener()
      return loaded
    },
    (failure: unknown) => {
      chainsAsked = null
      throw failure
    },
  ))
}

/** Tells `listener` when the packs' chains have arrived. */
export function subscribePackChains(listener: () => void): () => void {
  chainListeners.add(listener)
  return () => chainListeners.delete(listener)
}
