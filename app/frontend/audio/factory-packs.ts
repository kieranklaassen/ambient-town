// The library's packs as the workstation uses them: a hundred presets each,
// across every instrument, that share one idea of sound. Their names come with
// the page; their presets are thousands of entries the page does not need to
// start, so they are a script of their own, fetched once the page is up and
// kept from then on. Until they have arrived the lists show the bank alone.
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server state.

import {
  FACTORY_PACKS,
  loadFactoryPacks,
  type FactoryPack,
  type FactoryPreset,
} from '@kieranklaassen/live-mix/dsp'

export type { FactoryPack }

/** The packs in the library's order, known before any of their presets are. */
export const PACKS: readonly FactoryPack[] = FACTORY_PACKS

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
