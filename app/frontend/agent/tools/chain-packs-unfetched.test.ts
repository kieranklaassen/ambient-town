// The packs' chains as the agent's tools answer for them when they could not
// be fetched: the page went offline as it opened, or a browser that will not
// ask twice for a script that failed has to be reloaded. The tool runner asks
// for them before every tool until they are here (run.ts) and goes on without
// them. The packs here are the test's own (test/fake-chain-packs.ts): two
// packs of three chains, and a fetch that fails until the test says the
// network is back.

import { describe, expect, it, vi } from 'vitest'

import { FACTORY_CHAINS, FACTORY_PACKS } from '@kieranklaassen/live-mix/dsp'

import { packChainsArrived } from '@/audio/factory-packs'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'

const library = vi.hoisted(() => ({ offline: true, asked: 0 }))

vi.mock('@kieranklaassen/live-mix/dsp', async (importOriginal) => {
  const original = await importOriginal<typeof import('@kieranklaassen/live-mix/dsp')>()
  const { fakeChainPacks } = await import('../../test/fake-chain-packs')
  const { FACTORY_PACKS, chains } = fakeChainPacks(original)
  return {
    ...original,
    FACTORY_PACKS,
    loadFactoryPackChains: () => {
      library.asked += 1
      return library.offline ? Promise.reject(new Error('offline')) : Promise.resolve(chains)
    },
  }
})

// A tool's result is plain JSON; a test reads into it where it asserts.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Row = Record<string, any>

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

const [first] = FACTORY_PACKS

describe('the packs’ chains when they could not be fetched', () => {
  it('list_patches goes by the factory chains alone, and list_packs marks each pack whose chains are not here', async () => {
    const host = createTestHost()
    const pack = await call(host, 'list_patches', { pack: first.id, type: 'chain' })
    expect(pack).toMatchObject({ total: 0, offset: 0, patches: [] })
    // Said, where the list alone would say the pack holds none.
    expect(String(pack.note)).toContain('chains of the packs could not be fetched')
    expect(packChainsArrived()).toBe(false)
    expect((await call(host, 'list_patches', { type: 'chain', limit: 400 })).total).toBe(FACTORY_CHAINS.length)
    const { packs, factory } = await call(host, 'list_packs', { limit: 200 })
    expect(packs.map((pack: Row) => pack.chains)).toEqual(FACTORY_PACKS.map((_, at) => (at < 2 ? 3 : 0)))
    // A pack that has no chains lacks none.
    expect(packs.map((pack: Row) => pack.chainsFetched)).toEqual(FACTORY_PACKS.map((_, at) => (at < 2 ? false : undefined)))
    expect(factory.chains).toBe(FACTORY_CHAINS.length)
    // A chain of a pack is not there to be read: the refusal says where the ids are.
    const outcome = await runTool(host, 'get_patch', { patchId: `${first.id}-test-1` }, 'script')
    expect(outcome).toEqual({ ok: false, error: `There is no preset or chain "${first.id}-test-1". Call list_patches for the ids there are.` })
  })

  it('list_patches says nothing of it where the other arguments leave no chain to list', async () => {
    const host = createTestHost()
    // The packs' presets did arrive here, so what a note could only be about is the chains.
    expect((await call(host, 'list_patches', { category: 'space', limit: 1 })).note).toContain('chains of the packs could not be fetched')
    // A chain has no instrument, and "keys" is a category of presets: no chain of a pack is missing from either answer.
    const preset = (await call(host, 'list_patches', { type: 'preset', made: false, limit: 1 })).patches[0]
    expect((await call(host, 'list_patches', { instrument: preset.instrument, limit: 1 })).note).toBeUndefined()
    expect((await call(host, 'list_patches', { category: 'keys', limit: 1 })).note).toBeUndefined()
    expect((await call(host, 'list_patches', { pack: first.id, category: 'keys', limit: 1 })).note).toBeUndefined()
  })

  it('and has them once the network is back and the next call has fetched them', async () => {
    const host = createTestHost()
    library.offline = false
    const before = library.asked
    const pack = await call(host, 'list_patches', { pack: first.id, type: 'chain' })
    expect(library.asked).toBe(before + 1)
    expect(packChainsArrived()).toBe(true)
    expect(pack.total).toBe(3)
    expect(pack.patches.map((patch: Row) => patch.patchId)).toEqual([1, 2, 3].map((n) => `${first.id}-test-${n}`))
    expect((await call(host, 'get_patch', { patchId: `${first.id}-test-1` })).pack).toBe(first.id)
    const { packs } = await call(host, 'list_packs', { limit: 200 })
    expect(packs.some((row: Row) => 'chainsFetched' in row)).toBe(false)
    // They are here: no later call asks again.
    expect(library.asked).toBe(before + 1)
  })
})
