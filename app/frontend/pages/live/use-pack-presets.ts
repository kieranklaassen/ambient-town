import { useSyncExternalStore } from 'react'

import type { FactoryPreset } from '@kieranklaassen/live-mix/dsp'

import { packPresets, subscribePacks } from '@/audio/factory-packs'

/** The packs' presets: none until they have been fetched (factory-packs.ts), all of them from then on. */
export function usePackPresets(): readonly FactoryPreset[] {
  return useSyncExternalStore(subscribePacks, packPresets, packPresets)
}
