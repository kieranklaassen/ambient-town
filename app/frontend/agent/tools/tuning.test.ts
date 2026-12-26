import { describe, expect, it } from 'vitest'

import { KEY_TUNINGS, KIT_INSTRUMENTS } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { KEYS_TUNED, soundTuned, tunesSound } from '@/audio/own-tuning'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { createAudioTestHost } from '../testing-engine'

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

const TUNED = FACTORY_SAMPLES.find(({ id }) => tunesSound(id, undefined) === 'notes')!
const DRUMS = FACTORY_SAMPLES.find(({ id }) => tunesSound(id, undefined) === 'drums')!
const own = (host: TestHost) => host.arrangement.snapshot.ownTunings

describe('list_tunings', () => {
  it('lists every tuning with the cents of its keys, and says that all of a new piece is in Equal', async () => {
    const host = createTestHost()
    const listed = await call(host, 'list_tunings')
    expect(listed.tunings.map((row: Row) => row.tuning)).toEqual([...KEY_TUNINGS])
    for (const row of listed.tunings) {
      expect(row.centsFromEqual, row.tuning).toHaveLength(12)
      expect(row.about.length, row.tuning).toBeGreaterThan(20)
    }
    const just = listed.tunings.find((row: Row) => row.tuning === 'just')
    expect(just.centsFromEqual[4]).toBeCloseTo(-13.7, 1)
    expect(just).not.toHaveProperty('itsKeys')
    expect(listed.tunings.find((row: Row) => row.tuning === 'slendro')).toMatchObject({ setsScale: 'major-pentatonic', itsKeys: [0, 2, 4, 7, 9] })
    expect(listed).toMatchObject({ piece: { tuning: 'equal' }, keys: { own: false }, soundsWithTheirOwn: [] })
  })
})

describe('set_tuning', () => {
  it('tunes the piece and gives the tuning a root of its own, an undo step each', async () => {
    const host = createTestHost()
    expect((await call(host, 'set_tuning', { of: 'piece', tuning: 'just' })).piece).toMatchObject({ tuning: 'just', root: 0, rootFollowsTheKey: true })
    expect((await call(host, 'set_tuning', { of: 'piece', root: 7 })).piece).toMatchObject({ tuning: 'just', rootName: 'G', rootFollowsTheKey: false })
    expect(host.keyTuning()).toEqual({ tuning: 'just', root: 7 })
    host.arrangement.undo()
    expect(host.keyTuning()).toEqual({ tuning: 'just', root: 0 })
    // One that is laid on a scale takes the piece there, in the same step.
    expect(await call(host, 'set_tuning', { of: 'piece', tuning: 'slendro' })).toMatchObject({ scale: 'major-pentatonic' })
    host.arrangement.undo()
    expect(host.state().scale.scale).toBe('major')
    expect(host.arrangement.snapshot.tuning).toBe('just')
  })

  it('gives the instrument on Keys one of its own, and has it follow the piece again', async () => {
    const host = createTestHost()
    await call(host, 'set_tuning', { of: 'piece', tuning: 'meantone' })
    expect((await call(host, 'set_tuning', { of: 'keys', tuning: 'pelog' })).keys).toMatchObject({ own: true, tuning: 'pelog', root: 0, rootFollowsThePiece: true })
    // The piece stays in its tuning and its scale.
    expect(host.arrangement.snapshot.tuning).toBe('meantone')
    expect(host.state().scale.scale).toBe('major')
    expect(host.keyTuning()).toMatchObject({ tuning: 'pelog', root: 0 })
    await call(host, 'set_tuning', { of: 'keys', root: 2 })
    expect(own(host)[KEYS_TUNED]).toEqual({ tuning: 'pelog', root: 2 })
    await call(host, 'set_tuning', { of: 'keys', root: null })
    expect(own(host)[KEYS_TUNED]).toEqual({ tuning: 'pelog' })
    expect((await call(host, 'set_tuning', { of: 'keys', tuning: 'as-piece' })).keys).toMatchObject({ own: false })
    expect(host.keyTuning()).toMatchObject({ tuning: 'meantone' })
    host.arrangement.undo()
    expect(own(host)[KEYS_TUNED]).toEqual({ tuning: 'pelog' })
  })

  it('tunes one painted sound alone, and lists it as having its own', async () => {
    const host = createTestHost()
    await call(host, 'add_strokes', { strokes: [{ soundId: TUNED.id, startSec: 0 }] })
    const { sound } = await call(host, 'set_tuning', { of: 'sound', soundId: TUNED.id, tuning: 'rast', root: 2 })
    expect(sound).toMatchObject({ soundId: TUNED.id, name: TUNED.name, own: true, tuningName: 'Rast', tuning: 'rast', rootName: 'D' })
    expect(own(host)).toEqual({ [soundTuned(TUNED.id)]: { tuning: 'rast', root: 2 } })
    expect((await call(host, 'list_tunings', { soundId: TUNED.id })).sound).toMatchObject({ own: true, tuning: 'rast' })
    expect((await call(host, 'list_tunings')).soundsWithTheirOwn).toMatchObject([{ soundId: TUNED.id, tuning: 'rast' }])
  })

  it('says of an instrument that plays whole keys that it does', async () => {
    const host = createTestHost()
    host.page.instrumentId = 'felt-piano'
    expect((await call(host, 'set_tuning', { of: 'keys', tuning: 'rast' })).keys).toMatchObject({ tunes: 'whole-keys', note: expect.stringContaining('whole keys') })
  })

  it('refuses what would not be heard or says nothing, and changes nothing', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_tuning', { of: 'piece' })).toContain('Give tuning, root or both')
    expect(await refusal(host, 'set_tuning', { of: 'piece', tuning: 'as-piece' })).toContain('follows nothing')
    expect(await refusal(host, 'set_tuning', { of: 'piece', tuning: 'equal', root: 3 })).toContain('no root')
    expect(await refusal(host, 'set_tuning', { of: 'sound', tuning: 'just' })).toContain('Give soundId')
    expect(await refusal(host, 'set_tuning', { of: 'keys', soundId: TUNED.id, tuning: 'just' })).toContain('soundId goes with')
    expect(await refusal(host, 'set_tuning', { of: 'keys', root: 3 })).toContain('no tuning of its own')
    expect(await refusal(host, 'set_tuning', { of: 'sound', soundId: DRUMS.id, tuning: 'just' })).toContain('are drums')
    expect(await refusal(host, 'set_tuning', { of: 'sound', soundId: 5, tuning: 'just' })).toContain('no sound 5')
    host.page.instrumentId = KIT_INSTRUMENTS[0]
    expect(await refusal(host, 'set_tuning', { of: 'keys', tuning: 'just' })).toContain('are drums')
    expect(host.arrangement.snapshot.tuning).toBe('equal')
    expect(own(host)).toEqual({})
  })
})

describe('audition_tuning', () => {
  it('waits for the audio', async () => {
    expect(await refusal(createTestHost(), 'audition_tuning', { tuning: 'just' })).toMatch(/audio/i)
  })

  it('plays a chord or a scale beside the piece on what is asked for, says where it is heard on a plain tone, and sets nothing', async () => {
    const { host, engine } = await createAudioTestHost()
    try {
      expect(await call(host, 'audition_tuning', { tuning: 'just' })).toEqual({ playing: 'chord', tuning: 'just', tuningName: 'Just', root: 0, rootName: 'C', heardOn: 'the instrument on Keys' })
      expect(host.state().previewingId).toBe('tuning:chord:just@0:major:instrument')
      expect(await call(host, 'audition_tuning', { tuning: 'rast', heard: 'scale', root: 2, on: 'plain' })).toMatchObject({ playing: 'scale', rootName: 'D', heardOn: 'a plain tone' })
      expect(host.state().previewingId).toBe('tuning:scale:rast@2:major:plain')
      expect(await call(host, 'audition_tuning', { tuning: 'just', soundId: TUNED.id })).toHaveProperty('heardOn', TUNED.name)
      expect(await call(host, 'audition_tuning', { tuning: 'just', soundId: DRUMS.id })).toMatchObject({ heardOn: 'a plain tone', note: expect.stringContaining('does not show') })
      expect(await refusal(host, 'audition_tuning', { tuning: 'just', on: 'sound' })).toContain('Give soundId')
      await call(host, 'stop_audition')
      expect(host.state().previewingId).toBeNull()
      expect(host.arrangement.snapshot).toMatchObject({ tuning: 'equal', ownTunings: {} })
    } finally {
      await engine.close()
    }
  })
})
