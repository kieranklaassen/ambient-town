// The packs' sounds as the agent's tools answer for them when they could not
// be fetched: the page went offline as it opened, or a browser that will not
// ask twice for a script that failed has to be reloaded. The tool runner asks
// for them before every tool (run.ts) and goes on without them. The packs
// here are the test's own (test/fake-sound-packs.ts): two packs of three
// sounds, and a fetch that fails until the test says the network is back.

import { describe, expect, it, vi } from 'vitest'

import { FACTORY_PACKS, FACTORY_SOUNDS } from '@kieranklaassen/live-mix/dsp'

import { soundPacksArrived } from '@/audio/factory-sounds'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'

const library = vi.hoisted(() => ({ offline: true, asked: 0 }))

vi.mock('@kieranklaassen/live-mix/dsp', async (importOriginal) => {
  const original = await importOriginal<typeof import('@kieranklaassen/live-mix/dsp')>()
  const { fakeSoundPacks } = await import('../../test/fake-sound-packs')
  const { FACTORY_PACKS, sounds } = fakeSoundPacks(original)
  return {
    ...original,
    FACTORY_PACKS,
    loadFactoryPackSounds: () => {
      library.asked += 1
      return library.offline ? Promise.reject(new Error('offline')) : Promise.resolve(sounds)
    },
  }
})

type Row = Record<string, any>

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

const [first] = FACTORY_PACKS

describe('the packs’ sounds when they could not be fetched', () => {
  it('list_sounds says so where a pack’s sounds were asked for, instead of answering that there are none', async () => {
    const host = createTestHost({ packSounds: true })
    const pack = await call(host, 'list_sounds', { pack: first.id })
    expect(soundPacksArrived()).toBe(false)
    expect(pack).toMatchObject({ total: 0, sounds: [] })
    expect(String(pack.note)).toContain('could not be fetched')
    // Every sound, and every factory sound: the bank's are listed, and the note says what is missing.
    const all = await call(host, 'list_sounds', { limit: 200 })
    expect(all.total).toBe(FACTORY_SOUNDS.length)
    expect(all.note).toBe(pack.note)
    expect((await call(host, 'list_sounds', { source: 'factory', query: 'rain' })).note).toBe(pack.note)
  })

  it('list_sounds says nothing of it where no pack’s sound could have been listed', async () => {
    const host = createTestHost({ packSounds: true })
    expect((await call(host, 'list_sounds', { pack: 'factory', limit: 200 })).note).toBeUndefined()
    for (const source of ['made', 'library', 'local', 'take']) {
      expect((await call(host, 'list_sounds', { source })).note).toBeUndefined()
    }
    expect(soundPacksArrived()).toBe(false)
  })

  it('list_packs marks each pack whose sounds are not here, beside the number it holds', async () => {
    const host = createTestHost({ packSounds: true })
    const { packs } = await call(host, 'list_packs', { limit: 200 })
    expect(packs.map((pack: Row) => pack.sounds)).toEqual(FACTORY_PACKS.map((_, at) => (at < 2 ? 3 : 0)))
    // A pack that has no sounds lacks none.
    expect(packs.map((pack: Row) => pack.soundsFetched)).toEqual(FACTORY_PACKS.map((_, at) => (at < 2 ? false : undefined)))
    expect(soundPacksArrived()).toBe(false)
  })

  it('and neither says it once the network is back and the next call has fetched them', async () => {
    const host = createTestHost({ packSounds: true })
    library.offline = false
    const before = library.asked
    const pack = await call(host, 'list_sounds', { pack: first.id })
    expect(library.asked).toBe(before + 1)
    expect(soundPacksArrived()).toBe(true)
    expect(pack.total).toBe(3)
    expect('note' in pack).toBe(false)
    expect('note' in (await call(host, 'list_sounds', { limit: 200 }))).toBe(false)
    const { packs } = await call(host, 'list_packs', { limit: 200 })
    expect(packs.some((row: Row) => 'soundsFetched' in row)).toBe(false)
  })
})
