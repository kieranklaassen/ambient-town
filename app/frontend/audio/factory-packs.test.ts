import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { pathToFileURL } from 'node:url'

import { beforeEach, describe, expect, it, vi } from 'vitest'

import type { FactoryChain } from '@kieranklaassen/live-mix/dsp'

import { fakeChainPacks } from '../test/fake-chain-packs'

// What the library answers with here: a test sets it before it loads the module.
const library = vi.hoisted(() => ({
  packs: 2,
  fetch: null as null | (() => Promise<readonly FactoryChain[]>),
  asked: 0,
}))

vi.mock('@kieranklaassen/live-mix/dsp', async (importOriginal) => {
  const original = await importOriginal<typeof import('@kieranklaassen/live-mix/dsp')>()
  const { fakeChainPacks: fake } = await import('../test/fake-chain-packs')
  // Read as the module under test is loaded: each test loads it anew, with as many packs as it says.
  return {
    ...original,
    get FACTORY_PACKS() {
      return fake(original, library.packs).FACTORY_PACKS
    },
    loadFactoryPackChains: () => {
      library.asked += 1
      return library.fetch ? library.fetch() : Promise.resolve(fake(original, library.packs).chains)
    },
  }
})

/** The modules as a page that has just opened has them, with `packs` of the library's packs having chains. */
async function opened(packs = 2) {
  library.packs = packs
  library.fetch = null
  library.asked = 0
  vi.resetModules()
  const dsp = await import('@kieranklaassen/live-mix/dsp')
  return {
    packs: await import('./factory-packs'),
    factory: await import('./factory'),
    dsp,
    fake: fakeChainPacks(dsp, packs).chains,
  }
}

describe('the packs’ chains', () => {
  beforeEach(() => {
    library.fetch = null
  })

  it('knows which packs have chains from the first line that runs, and none of their chains before they are fetched', async () => {
    const { packs, factory, dsp, fake } = await opened()
    expect(packs.PACKS).toHaveLength(dsp.FACTORY_PACKS.length)
    // A pack with no chains is no pack of chains.
    expect(packs.CHAIN_PACKS.map((pack) => pack.id)).toEqual(dsp.FACTORY_PACKS.slice(0, 2).map((pack) => pack.id))
    expect(packs.PACK_CHAIN_COUNT).toBe(fake.length)
    expect(packs.chainPackById(fake[0].pack!)?.chains).toBe(3)
    expect(packs.chainPackById(dsp.FACTORY_PACKS[2].id)).toBeUndefined()
    expect(packs.packChains()).toEqual([])
    expect(packs.packChainsArrived()).toBe(false)
    expect(packs.packChainById(fake[0].id)).toBeUndefined()
    expect(factory.chainById(fake[0].id)).toBeUndefined()
    expect(library.asked).toBe(0)
  })

  it('fetches them once however often it is asked, and finds each by its id from then on', async () => {
    const { packs, factory, fake } = await opened()
    const told = vi.fn()
    const untell = packs.subscribePackChains(told)
    const [first, second] = await Promise.all([packs.loadPackChains(), packs.loadPackChains()])
    expect(library.asked).toBe(1)
    expect(first).toBe(second)
    expect(told).toHaveBeenCalledTimes(1)
    expect(packs.packChainsArrived()).toBe(true)
    expect(packs.packChains().map((chain) => chain.id)).toEqual(fake.map((chain) => chain.id))
    // A pack's chain is found where a chain of the bank is: by its id.
    for (const chain of fake) expect(factory.chainById(chain.id)).toEqual(chain)
    expect(factory.chainById(factory.CHAINS[0].id)).toBe(factory.CHAINS[0])
    expect(factory.chainById('no-such-chain')).toBeUndefined()
    // The bank is what it was, and a later call fetches nothing more.
    expect(factory.CHAINS.some((chain) => chain.pack !== undefined)).toBe(false)
    untell()
    await packs.loadPackChains()
    expect(library.asked).toBe(1)
    expect(told).toHaveBeenCalledTimes(1)
  })

  it('tries again after a fetch that failed: the page was offline as it opened', async () => {
    const { packs, fake } = await opened()
    library.fetch = () => Promise.reject(new Error('offline'))
    await expect(packs.loadPackChains()).rejects.toThrow('offline')
    expect(packs.packChainsArrived()).toBe(false)
    expect(packs.packChains()).toEqual([])
    library.fetch = null
    expect(await packs.loadPackChains()).toHaveLength(fake.length)
    expect(packs.packChainById(fake[0].id)).toEqual(fake[0])
    expect(library.asked).toBe(2)
  })

  it('fetches them under a fresh address when the browser keeps the first fetch as failed', async () => {
    const { packs, fake } = await opened()
    // The script as a file, and the failure as Chromium words it: the same one every time, the network never asked.
    const folder = fs.mkdtempSync(path.join(os.tmpdir(), 'pack-chains-'))
    const script = path.join(folder, 'all.mjs')
    fs.writeFileSync(script, `export const PACK_CHAINS = ${JSON.stringify(fake)}\n`)
    library.fetch = () => Promise.reject(new TypeError(`Failed to fetch dynamically imported module: ${pathToFileURL(script).href}`))
    try {
      await expect(packs.loadPackChains()).rejects.toThrow('Failed to fetch')
      expect(packs.packChainsArrived()).toBe(false)
      // A press, or a tool that waits for them: the library fails as before, and the chains arrive all the same.
      expect(await packs.loadPackChains()).toEqual(fake)
      expect(library.asked).toBe(2)
      expect(packs.packChainsArrived()).toBe(true)
      expect(packs.packChainById(fake[0].id)).toEqual(fake[0])
    } finally {
      fs.rmSync(folder, { recursive: true })
    }
  })

  it('fetches nothing where no pack has chains: they have arrived, all none of them', async () => {
    const { packs } = await opened(0)
    expect(packs.CHAIN_PACKS).toEqual([])
    expect(packs.PACK_CHAIN_COUNT).toBe(0)
    expect(packs.packChainsArrived()).toBe(true)
    expect(await packs.loadPackChains()).toEqual([])
    expect(library.asked).toBe(0)
  })
})
