// Packs of sounds for a test. The library's packs get their sounds a few
// packs at a time, and what a pack holds is the library's to change: a test
// that needs a pack sound makes its own, by standing these in for the
// library's with `vi.mock('@kieranklaassen/live-mix/dsp', ...)`.
//
// Nothing of the library is imported here but its types: the module is what
// the mock is made from.

import type { FactoryPack, FactorySound } from '@kieranklaassen/live-mix/dsp'

type Library = typeof import('@kieranklaassen/live-mix/dsp')

/** How many of the library's packs have sounds here, and how many each. */
export const FAKE_PACKS = 2
export const FAKE_PACK_SIZE = 3

export interface FakeSoundPacks {
  FACTORY_PACKS: readonly FactoryPack[]
  /** The sounds `loadFactoryPackSounds` answers with: recipes of the bank under ids, numbers and names of their own. */
  sounds: readonly FactorySound[]
}

/** The library's first packs with a few sounds each, and every other pack with none. */
export function fakeSoundPacks(library: Library, packs = FAKE_PACKS, size = FAKE_PACK_SIZE): FakeSoundPacks {
  const FACTORY_PACKS = library.FACTORY_PACKS.map((pack, at) => ({ ...pack, sounds: at < packs ? size : 0 }))
  const sounds = FACTORY_PACKS.slice(0, packs).flatMap((pack, at) =>
    Array.from({ length: size }, (_, n): FactorySound => {
      const from = library.FACTORY_SOUNDS[(at * size + n) % library.FACTORY_SOUNDS.length]
      return {
        ...from,
        id: `${pack.id}-test-${n + 1}`,
        number: (at + 1) * 1000 + n + 1,
        name: `Test ${n + 1} of ${pack.name}`,
        description: `A sound of the pack ${pack.name}, for a test.`,
        pack: pack.id,
      }
    }),
  )
  return { FACTORY_PACKS, sounds }
}
