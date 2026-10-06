import { describe, expect, it } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import type { MadeInstrument } from '@/audio/made-instruments'
import { takeSampleId } from '@/audio/takes'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { AUDIO_OFF } from './shared'

type Row = Record<string, any>

const engine = {} as unknown as LiveEngine

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function refusal(host: TestHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused`)
  return outcome.error
}

const FELT: MadeInstrument = {
  kind: 'instrument',
  id: 'a3f0c1d2-0000-4000-8000-000000000001',
  name: 'Felt',
  from: 'played',
  take: takeSampleId(4),
  sounds: [
    { name: 'C2', start: 0, frames: 262144, channels: 1 },
    { name: 'G2', start: 262144, frames: 262144, channels: 1 },
  ],
  zones: [
    { sample: 'C2', rootKey: 36, loKey: 0, hiKey: 39 },
    { sample: 'G2', rootKey: 43, loKey: 40, hiKey: 127 },
  ],
  createdAt: 1,
}

describe('list_instruments', () => {
  it('lists none, then each made instrument as the browser does', async () => {
    const host = createTestHost()
    expect(await call(host, 'list_instruments')).toEqual({ playing: null, instruments: [] })
    host.made.saveInstrument(FELT)
    expect(await call(host, 'list_instruments')).toEqual({
      playing: null,
      instruments: [{ id: FELT.id, name: 'Felt', from: 'played', zones: 2, sampledKeys: ['C2', 'G2'], memory: '2.0 MB', takeId: FELT.take }],
    })
  })
})

describe('load_instrument, rename_instrument and delete_instrument', () => {
  it('needs audio to load, and finds an instrument by its id or its name', async () => {
    const host = createTestHost()
    host.made.saveInstrument(FELT)
    expect(await refusal(host, 'load_instrument', { instrument: 'Felt' })).toBe(AUDIO_OFF)
    host.attach(engine)
    expect(await refusal(host, 'load_instrument', { instrument: 'Glass' })).toBe('No made instrument has the id or name "Glass": there are "Felt".')
    const loaded = await call(host, 'load_instrument', { instrument: 'felt' })
    expect(loaded.loaded).toBe('Felt')
    expect(loaded.playing).toEqual({ id: FELT.id, name: 'Felt', here: true, memoryUsed: '2.0 MB', memoryBudget: '61.0 MB' })
    expect(host.log).toContain('load instrument Felt')
    expect((await call(host, 'load_instrument', { instrument: FELT.id })).playing.id).toBe(FELT.id)
  })

  it('says there are none to load', async () => {
    const host = createTestHost()
    host.attach(engine)
    expect(await refusal(host, 'load_instrument', { instrument: 'Felt' })).toMatch(/There are no made instruments yet/)
  })

  it('renames, and refuses an empty name or one another instrument has', async () => {
    const host = createTestHost()
    host.made.saveInstrument(FELT)
    host.made.saveInstrument({ ...FELT, id: 'other', name: 'Glass' })
    expect(await refusal(host, 'rename_instrument', { instrument: 'Felt', name: '  ' })).toBe('A name has at least one character that is not a space.')
    expect(await refusal(host, 'rename_instrument', { instrument: 'Felt', name: 'glass' })).toBe('Another instrument is called "Glass": give this one a name of its own.')
    const renamed = await call(host, 'rename_instrument', { instrument: 'Felt', name: ' Felt  piano ' })
    expect(renamed).toMatchObject({ renamed: 'Felt', to: 'Felt piano' })
    expect(host.made.instrument(FELT.id)?.name).toBe('Felt piano')
  })

  it('deletes one that no piece plays, and not the one this piece plays', async () => {
    const host = createTestHost()
    host.attach(engine)
    host.made.saveInstrument(FELT)
    host.made.saveInstrument({ ...FELT, id: 'other', name: 'Glass' })
    await call(host, 'load_instrument', { instrument: 'Felt' })
    expect(await refusal(host, 'delete_instrument', { instrument: 'Felt' })).toBe('"Felt" was not deleted: This piece plays it: pick another instrument first, then delete it.')
    const deleted = await call(host, 'delete_instrument', { instrument: 'Glass' })
    expect(deleted.deleted).toBe('Glass')
    expect(deleted.instruments.map((one: Row) => one.name)).toEqual(['Felt'])
  })
})
