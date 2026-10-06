import { describe, expect, it } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import type { MadeInstrument } from '@/audio/made-instruments'
import { NO_MADE_INSTRUMENT } from '@/pages/live/use-made-instrument'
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

describe('sample_instrument', () => {
  it('reports an empty panel, and does not open the microphone for an agent', async () => {
    const host = createTestHost()
    host.attach(engine)
    expect(await call(host, 'sample_instrument')).toEqual({
      recording: false,
      playedAgain: 'replace',
      name: '',
      sampledKeys: [],
      lastNote: null,
      askedFor: null,
      memoryUsed: '0.0 MB',
      memoryBudget: '61.0 MB',
      unpitchedLetGo: 0,
    })
    expect(await refusal(host, 'sample_instrument', { on: true })).toMatch(/does not open the microphone for you/)
    expect(host.log.some((line) => line.startsWith('sample instrument'))).toBe(false)
  })

  it('needs audio to listen', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'sample_instrument', { on: true })).toBe(AUDIO_OFF)
  })

  it('listens over an input that is on, names the next useful key, lets a key go, and makes the instrument on stop', async () => {
    const host = createTestHost()
    host.attach(engine)
    // The person has the live input on.
    host.page.input = { ...host.page.input, enabled: true }
    const listening = await call(host, 'sample_instrument', { on: true, playedAgain: 'round-robin', name: 'Felt' })
    expect(listening).toMatchObject({ recording: true, playedAgain: 'round-robin', name: 'Felt' })
    expect(listening.sampledKeys).toEqual([
      { key: 36, name: 'C2', takes: 1, velocityLayers: 1, reaches: ['C-1', 'F♯2'] },
      { key: 48, name: 'C3', takes: 1, velocityLayers: 1, reaches: ['G2', 'F♯3'] },
      { key: 60, name: 'C4', takes: 1, velocityLayers: 1, reaches: ['G3', 'G9'] },
    ])
    expect(host.state().record).toEqual({ mode: 'instrument', running: ['instrument'] })
    expect((await call(host, 'sample_instrument', { nextKey: true })).askedFor).toEqual({ key: 72, name: 'C5' })
    expect(await refusal(host, 'sample_instrument', { dropKey: 50 })).toBe('D3 (50) is not sampled: the sampled keys are C2 (36), C3 (48), C4 (60).')
    expect((await call(host, 'sample_instrument', { dropKey: 48 })).sampledKeys.map((one: Row) => one.name)).toEqual(['C2', 'C4'])
    const made = await call(host, 'sample_instrument', { on: false })
    expect(made.recording).toBe(false)
    expect(made.made).toMatchObject({ name: 'Felt', from: 'played', zones: 2, sampledKeys: ['C2', 'C4'] })
    expect(made.playing).toMatchObject({ name: 'Felt', here: true })
    expect(made.instruments.map((one: Row) => one.name)).toEqual(['Felt'])
    expect(host.state().record.running).toEqual([])
  })

  it('fails on stop when nothing was caught, and on dropping a note when there is none', async () => {
    const host = createTestHost()
    host.attach(engine)
    expect(await refusal(host, 'sample_instrument', { on: false })).toMatch(/No note was heard/)
    expect(await refusal(host, 'sample_instrument', { dropLast: true })).toBe('No note has been caught, so there is none to let go.')
  })
})

describe('pull_instrument', () => {
  it('reports the window shut, and needs audio to open a sound', async () => {
    const idle = createTestHost()
    expect(await call(idle, 'pull_instrument')).toEqual({ open: false })
    const soundId = idle.state().sounds[0]!.id
    expect(await refusal(idle, 'pull_instrument', { soundId })).toBe(AUDIO_OFF)
    expect(await refusal(idle, 'pull_instrument', { keepAllNotes: true })).toBe('No sound is open in Pull instrument: give a soundId to open one.')
  })

  it('opens a sound, keeps notes and a hit, and makes the instrument', async () => {
    const host = createTestHost({ engine })
    const sound = host.state().sounds[0]!
    const opened = await call(host, 'pull_instrument', { soundId: sound.id })
    expect(opened).toMatchObject({ open: true, sound: { soundId: sound.id, name: sound.name }, notes: 3, hits: 1, kept: 0, hitsFrom: { key: 24, name: 'C1' } })
    expect(opened.moments.map((one: Row) => one.is)).toEqual(['C2', 'hit', 'C3', 'C3'])
    expect(await refusal(host, 'pull_instrument', { keep: [9] })).toBe('No moment has the id 9: the moments are 1, 2, 3, 4.')
    const kept = await call(host, 'pull_instrument', { keepAllNotes: true, keep: [2], hitsFrom: 36, name: 'Low strings' })
    expect(kept.kept).toBe(4)
    // C2 has key 36: the hit goes on the next.
    expect(kept.moments[1]).toMatchObject({ is: 'hit', kept: true, landsOn: { key: 37, name: 'C♯2' } })
    expect((await call(host, 'pull_instrument', { letGo: [4], hear: 1 })).hearing).toBe(1)
    const made = await call(host, 'pull_instrument', { make: true })
    expect(made.made).toMatchObject({ name: 'Low strings', from: 'pulled', zones: 3 })
    expect(made.playing).toMatchObject({ name: 'Low strings', here: true })
    expect(await call(host, 'pull_instrument')).toEqual({ open: false })
  })

  it('names the instrument that plays when the page names it a moment after the load answers', async () => {
    const host = createTestHost({ engine })
    await call(host, 'pull_instrument', { soundId: host.state().sounds[0]!.id })
    await call(host, 'pull_instrument', { keepAllNotes: true, name: 'Late strings' })
    // As the page: the load answers at once, and what plays is named once its sounds are read from the take.
    const load = host.loadMadeInstrument
    host.loadMadeInstrument = async (id) => {
      const refused = await load(id)
      const landed = host.page.madeInstrument
      host.page.madeInstrument = NO_MADE_INSTRUMENT
      setTimeout(() => (host.page.madeInstrument = landed), 150)
      return refused
    }
    const made = await call(host, 'pull_instrument', { make: true })
    expect(made.playing).toMatchObject({ id: made.made.id, name: 'Late strings', here: true })
    expect(made.playing.loading).toBeUndefined()
    expect((await call(host, 'list_instruments')).playing).toEqual(made.playing)
  })

  it('fails to make with nothing kept, and shuts without making anything', async () => {
    const host = createTestHost({ engine })
    await call(host, 'pull_instrument', { soundId: host.state().sounds[0]!.id })
    expect(await refusal(host, 'pull_instrument', { make: true })).toMatch(/Nothing is kept yet/)
    expect(await call(host, 'pull_instrument', { close: true })).toEqual({ open: false })
    expect(host.made.snapshot.instruments).toEqual([])
  })
})

describe('instrument files', () => {
  it('reports what the last opening said, loads less of one that waits, and puts the note away', async () => {
    const host = createTestHost({ engine })
    expect(await call(host, 'import_instrument')).toEqual({ said: [], waitsForLoadLess: false })
    expect(await refusal(host, 'import_instrument', { loadLess: true })).toMatch(/^No instrument is waiting to be loaded thinned/)
    host.page.instrumentFiles = { note: 'It needs 91.6 MB of sample memory.\nLoad less loads it thinned.', waiting: true }
    expect(await call(host, 'import_instrument')).toEqual({ said: ['It needs 91.6 MB of sample memory.', 'Load less loads it thinned.'], waitsForLoadLess: true })
    const opened = await call(host, 'import_instrument', { loadLess: true })
    expect(opened.opened).toMatchObject({ name: 'Opened', from: 'imported' })
    expect(opened.said[1]).toMatch(/stereo folded to mono/)
    expect(opened.instruments.map((one: Row) => one.name)).toContain('Opened')
    expect(await call(host, 'import_instrument', { dismiss: true })).toEqual({ said: [], waitsForLoadLess: false })
    expect(await refusal(createTestHost(), 'import_instrument', { loadLess: true })).toBe(AUDIO_OFF)
  })

  it('exports a made instrument as either file kind, and no other', async () => {
    const host = createTestHost({ engine })
    host.made.saveInstrument(FELT)
    expect(await call(host, 'export_instrument', { instrument: 'felt', format: 'sfz' })).toEqual({ saved: 'Felt sfz.zip', where: "The person's downloads", said: ['“Felt” was written as Felt sfz.zip.'] })
    expect((await call(host, 'export_instrument', { instrument: FELT.id, format: 'dspreset' })).saved).toBe('Felt dspreset.zip')
    expect(host.log).toContain(`export instrument ${FELT.id} dspreset`)
    expect(await refusal(host, 'export_instrument', { instrument: 'Felt', format: 'exs' })).toMatch(/format/)
    expect(await refusal(host, 'export_instrument', { instrument: 'Nobody', format: 'sfz' })).toMatch(/No made instrument has the id or name "Nobody"/)
  })
})
