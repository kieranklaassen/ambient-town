import { useSyncExternalStore } from 'react'

import { packSamples, subscribeSoundPacks, type FactorySample } from '@/audio/factory-sounds'

/** The packs' sounds: none until they have been fetched (factory-sounds.ts), all of them from then on. */
export function usePackSamples(): readonly FactorySample[] {
  return useSyncExternalStore(subscribeSoundPacks, packSamples, packSamples)
}
