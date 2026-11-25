// The packs' sounds as the agent's tools reach them. The library's packs get
// their sounds a few at a time, so the packs here are the test's own
// (test/fake-sound-packs.ts): two packs of three sounds.

import { describe, expect, it, vi } from 'vitest'

import { FACTORY_PACKS, FACTORY_SOUNDS } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES, packSamples, soundPacksArrived } from '@/audio/factory-sounds'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'

vi.mock('@kieranklaassen/live-mix/dsp', async (importOriginal) => {
  const original = await importOriginal<typeof import('@kieranklaassen/live-mix/dsp')>()
  const { fakeSoundPacks } = await import('../../test/fake-sound-packs')
  const { FACTORY_PACKS, sounds } = fakeSoundPacks(original)
  return { ...original, FACTORY_PACKS, loadFactoryPackSounds: () => Promise.resolve(sounds) }
})

type Row = Record<string, any>

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

const [first, second, none] = FACTORY_PACKS

describe('the packs’ sounds', () => {
  it('are fetched by the first tool call, whichever it is, and listed from then on', async () => {
    const host = createTestHost({ packSounds: true })
    expect(soundPacksArrived()).toBe(false)
    const all = await call(host, 'list_sounds', { limit: 200 })
    expect(soundPacksArrived()).toBe(true)
    expect(all.total).toBe(FACTORY_SOUNDS.length + 6)
    // The bank's first, as the browser lists them, then the packs': however many the bank holds, and one call may not reach its end.
    const bank = FACTORY_SOUNDS.length
    expect(all.sounds.every((row: Row, at: number) => (row.pack === undefined) === (at < bank))).toBe(true)
    const after = await call(host, 'list_sounds', { offset: bank, limit: 200 })
    expect(after.sounds.map((row: Row) => row.pack)).toEqual([first.id, first.id, first.id, second.id, second.id, second.id])
  })

  it('lists one pack’s sounds, each with its pack, and the bank’s alone under "factory"', async () => {
    const host = createTestHost({ packSounds: true })
    const pack = await call(host, 'list_sounds', { pack: second.id })
    expect(pack.total).toBe(3)
    expect(pack.sounds.map((row: Row) => row.soundId)).toEqual(packSamples().slice(3).map((sample) => sample.id))
    expect(pack.sounds.every((row: Row) => row.pack === second.id && row.source === 'factory')).toBe(true)
    const bank = await call(host, 'list_sounds', { pack: 'factory', limit: 200 })
    expect(bank.total).toBe(FACTORY_SAMPLES.length)
    expect(bank.sounds.some((row: Row) => row.pack !== undefined)).toBe(false)
  })

  it('combines the pack with the other filters, and reads on with offset', async () => {
    const host = createTestHost({ packSounds: true })
    const [, sample] = packSamples().length > 0 ? packSamples() : (await call(host, 'list_packs'), packSamples())
    const found = await call(host, 'list_sounds', { pack: first.id, kind: sample.sound.kind, query: 'test 2' })
    expect(found.sounds.map((row: Row) => row.soundId)).toEqual([sample.id])
    const rest = await call(host, 'list_sounds', { pack: first.id, offset: 2 })
    expect(rest).toMatchObject({ total: 3, offset: 2 })
    expect(rest.sounds).toHaveLength(1)
  })

  it('refuses a pack that has no sounds, and one there is none of', async () => {
    const host = createTestHost({ packSounds: true })
    for (const pack of [none.id, 'no-such-pack']) {
      const outcome = await runTool(host, 'list_sounds', { pack }, 'script')
      expect(outcome).toMatchObject({ ok: false })
      expect(!outcome.ok && outcome.error).toContain('list_packs')
    }
  })

  it('says how many sounds each pack holds, and the bank', async () => {
    const host = createTestHost({ packSounds: true })
    const { packs, factory } = await call(host, 'list_packs', { limit: 200 })
    expect(packs.map((pack: Row) => pack.sounds)).toEqual(FACTORY_PACKS.map((pack, at) => (at < 2 ? 3 : 0)))
    expect(factory.sounds).toBe(FACTORY_SOUNDS.length)
  })

  it('reads and paints with a pack’s sound by its id, as with any other', async () => {
    const host = createTestHost({ packSounds: true })
    await call(host, 'list_packs')
    const [sample] = packSamples()
    expect(await call(host, 'get_sound', { soundId: sample.id })).toMatchObject({ soundId: sample.id, source: 'factory', pack: first.id, kind: sample.sound.kind })
    await call(host, 'add_strokes', { strokes: [{ soundId: sample.id, startSec: 0, durationSec: 4, row: 0 }] })
    const used = host.arrangement.snapshot.sounds.find((sound) => sound.sampleId === sample.id)
    expect(used).toMatchObject({ name: sample.name, url: sample.url })
    expect((await call(host, 'list_sounds', { onTimeline: true })).sounds.map((row: Row) => row.soundId)).toEqual([sample.id])
  })
})
