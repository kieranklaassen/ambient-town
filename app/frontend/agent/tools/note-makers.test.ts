import { describe, expect, it } from 'vitest'

import { NOTE_MAKERS, describeMaker, listPresets } from '@kieranklaassen/live-mix'
import { KIT_INSTRUMENTS } from '@kieranklaassen/live-mix/dsp'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'

type Row = Record<string, any>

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

const mirror = describeMaker('mirror-on-d')!
const preset = listPresets(mirror)[1].name

describe('list_note_makers', () => {
  it('lists every maker, and says there is none now', async () => {
    const host = createTestHost()
    const listed = await call(host, 'list_note_makers')
    expect(listed.noteMakers.map((row: Row) => row.maker)).toEqual(NOTE_MAKERS.map(({ id }) => id))
    expect(listed.now).toMatchObject({ maker: null })
  })

  it('reads one whole: its controls with ranges, its presets and its voices', async () => {
    const host = createTestHost()
    for (const maker of NOTE_MAKERS) {
      const row = await call(host, 'list_note_makers', { maker: maker.id })
      expect(row.params.map((param: Row) => param.param), maker.id).toEqual(Object.keys(maker.params))
      for (const param of row.params) expect(param.values ?? param.max, `${maker.id} ${param.param}`).toBeDefined()
      expect(row.presets, maker.id).toEqual(listPresets(maker).map(({ name }) => name))
      expect(row.parts.map((part: Row) => part.part), maker.id).toEqual(maker.parts.map(({ id }) => id))
    }
    const row = await call(host, 'list_note_makers', { maker: 'mirror-on-d' })
    expect(row.partInstruments).toContain('choir')
    for (const never of ['sampler', 'granular-synth', 'zone-sampler']) expect(row.partInstruments).not.toContain(never)
  })

  it('names the makers for an id there is none of', async () => {
    expect(await refusal(createTestHost(), 'list_note_makers', { maker: 'x' })).toContain('mirror-on-d')
  })
})

describe('set_note_maker', () => {
  it('puts one in, turns its controls, gives a voice an instrument, and takes it out: an undo step each', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_note_maker', { maker: 'mirror-on-d', preset, params: { level: 0.5 }, parts: { mirror: 'choir' } })).toMatchObject({
      maker: 'mirror-on-d',
      preset,
      on: true,
      params: { level: 0.5 },
      parts: { mirror: 'choir' },
    })
    expect(host.arrangement.snapshot.maker).toEqual({ makerId: 'mirror-on-d', preset, params: { level: 0.5 }, parts: { mirror: { deviceId: 'choir' } } })
    expect(await call(host, 'set_note_maker', { on: false, parts: { mirror: 'keys' } })).toMatchObject({ on: false })
    expect(host.arrangement.snapshot.maker).toEqual({ makerId: 'mirror-on-d', preset, params: { level: 0.5 }, bypass: true })
    expect(await call(host, 'set_note_maker', { maker: 'none' })).toMatchObject({ maker: null })
    expect(host.arrangement.snapshot.maker).toBeNull()
    host.arrangement.undo()
    expect(host.arrangement.snapshot.maker?.bypass).toBe(true)
    host.arrangement.undo()
    host.arrangement.undo()
    expect(host.arrangement.snapshot.maker).toBeNull()
  })

  it('refuses what there is none of, and changes nothing', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_note_maker')).toContain('Give maker')
    expect(await refusal(host, 'set_note_maker', { on: true })).toContain('no note maker')
    expect(await refusal(host, 'set_note_maker', { maker: 'x' })).toContain('mirror-on-d')
    expect(await refusal(host, 'set_note_maker', { maker: 'mirror-on-d', preset: 'x' })).toContain(preset)
    expect(await refusal(host, 'set_note_maker', { maker: 'mirror-on-d', params: { x: 1 } })).toContain('level')
    expect(await refusal(host, 'set_note_maker', { maker: 'mirror-on-d', params: { toString: 1 } })).toContain('level')
    expect(await refusal(host, 'set_note_maker', { maker: 'mirror-on-d', params: { level: 4 } })).toContain('from 0 to 1')
    expect(await refusal(host, 'set_note_maker', { maker: 'mirror-on-d', parts: { x: 'choir' } })).toContain('mirror')
    expect(await refusal(host, 'set_note_maker', { maker: 'mirror-on-d', parts: { mirror: 'sampler' } })).toContain('choir')
    expect(await refusal(host, 'set_note_maker', { maker: 'none', on: true })).toContain('nothing else')
    expect(host.arrangement.snapshot.maker).toBeNull()
  })

  it('says when a kit stands under it', async () => {
    const host = createTestHost()
    host.page.instrumentId = KIT_INSTRUMENTS[0]
    expect(await call(host, 'set_note_maker', { maker: 'mirror-on-d' })).toHaveProperty('kit')
  })
})
