// Packs of chains for a test. The library's packs get their chains a few
// packs at a time, and what a pack holds is the library's to change: a test
// that needs to say which packs have chains makes its own, by standing these
// in for the library's with `vi.mock('@kieranklaassen/live-mix/dsp', ...)`.
//
// Nothing of the library is imported here but its types: the module is what
// the mock is made from.

import type { FactoryChain, FactoryPack } from '@kieranklaassen/live-mix/dsp'

type Library = typeof import('@kieranklaassen/live-mix/dsp')

/** How many of the library's packs have chains here, and how many each. */
export const FAKE_CHAIN_PACKS = 2
export const FAKE_CHAIN_PACK_SIZE = 3

export interface FakeChainPacks {
  FACTORY_PACKS: readonly FactoryPack[]
  /** The chains `loadFactoryPackChains` answers with: chains of the bank under ids and names of their own. */
  chains: readonly FactoryChain[]
}

/** The library's first packs with a few chains each, and every other pack with none. */
export function fakeChainPacks(library: Library, packs = FAKE_CHAIN_PACKS, size = FAKE_CHAIN_PACK_SIZE): FakeChainPacks {
  const FACTORY_PACKS = library.FACTORY_PACKS.map((pack, at) => ({ ...pack, chains: at < packs ? size : 0 }))
  const chains = FACTORY_PACKS.slice(0, packs).flatMap((pack, at) =>
    Array.from({ length: size }, (_, n): FactoryChain => {
      const from = library.FACTORY_CHAINS[(at * size + n) % library.FACTORY_CHAINS.length]
      return {
        ...from,
        id: `${pack.id}-test-${n + 1}`,
        name: `Test ${n + 1} of ${pack.name}`,
        description: `A chain of the pack ${pack.name}, for a test.`,
        pack: pack.id,
      }
    }),
  )
  return { FACTORY_PACKS, chains }
}
