// The packs' presets as the agent's tools answer for them when they could not
// be fetched: the page went offline as it opened. The tool runner asks for
// them before every tool (run.ts) and goes on without them, with the factory
// presets alone. The twin of sound-packs-unfetched.test.ts, for the presets.

import { describe, expect, it, vi } from 'vitest'

import { PRESETS } from '@/audio/factory'
import { PACKS, loadPacks, packPresets } from '@/audio/factory-packs'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'

// The packs never arrive here: every fetch fails, as the script's does.
vi.mock('@/audio/factory-packs', async (original) => ({
  ...(await original<typeof import('@/audio/factory-packs')>()),
  loadPacks: vi.fn(() => Promise.reject(new Error('offline'))),
}))

type Row = Record<string, any>

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

const [first] = PACKS

describe('the packs’ presets when they could not be fetched', () => {
  it('list_patches says so where a pack’s presets were asked for, instead of answering that there are none', async () => {
    const host = createTestHost()
    const pack = await call(host, 'list_patches', { pack: first.id, type: 'preset' })
    expect(loadPacks).toHaveBeenCalled()
    expect(packPresets()).toHaveLength(0)
    expect(pack).toMatchObject({ total: 0, patches: [] })
    expect(String(pack.note)).toContain('presets of the packs could not be fetched')
    // The pack's chains are a script of their own and did arrive: they are listed, under the same note.
    const all = await call(host, 'list_patches', { pack: first.id })
    expect(all.total).toBe(first.chains)
    expect(all.patches.every((patch: Row) => patch.type === 'chain')).toBe(true)
    expect(all.note).toBe(pack.note)
    // Every patch, and every preset: the factory presets are listed, and the note says what is missing.
    expect((await call(host, 'list_patches', { limit: 1 })).note).toBe(pack.note)
    const presets = await call(host, 'list_patches', { type: 'preset', made: false, limit: 1 })
    expect(presets.total).toBe(PRESETS.length)
    expect(presets.note).toBe(pack.note)
  })

  it('list_patches says nothing of it where no pack’s preset could have been listed', async () => {
    const host = createTestHost()
    expect((await call(host, 'list_patches', { pack: 'factory', limit: 1 })).note).toBeUndefined()
    expect((await call(host, 'list_patches', { type: 'chain', limit: 1 })).note).toBeUndefined()
    expect((await call(host, 'list_patches', { made: true })).note).toBeUndefined()
    // "space" is a category of chains: no preset of a pack is missing from the answer.
    expect((await call(host, 'list_patches', { category: 'space', limit: 1 })).note).toBeUndefined()
  })

  it('list_packs marks each pack whose presets are not here, beside the number it holds', async () => {
    const host = createTestHost()
    // An answer holds as many packs as fit in it: the rest are read on from where it stopped.
    const packs: Row[] = []
    for (let total = Infinity; packs.length < total;) {
      const page = await call(host, 'list_packs', { limit: 200, offset: packs.length })
      expect(page.packs.length).toBeGreaterThan(0)
      packs.push(...page.packs)
      total = page.total
    }
    expect(packs.map((pack) => pack.presets)).toEqual(PACKS.map((pack) => pack.count))
    expect(packs.every((pack) => pack.fetched === false)).toBe(true)
  })
})
