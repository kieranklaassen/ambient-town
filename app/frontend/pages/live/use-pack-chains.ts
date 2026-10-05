import { useSyncExternalStore } from 'react'

import type { FactoryChain } from '@kieranklaassen/live-mix/dsp'

import { packChains, subscribePackChains } from '@/audio/factory-packs'

/** The packs' chains: none until they have been fetched (factory-packs.ts), all of them from then on. */
export function usePackChains(): readonly FactoryChain[] {
  return useSyncExternalStore(subscribePackChains, packChains, packChains)
}
