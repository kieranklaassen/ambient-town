import { describe, expect, it } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import { instrumentPatchId } from '@/audio/instrument-preview'
import type { MadeInstrument } from '@/audio/made-instruments'
import { NO_MADE_INSTRUMENT } from '@/pages/live/use-made-instrument'
import { takeSampleId } from '@/audio/takes'

import { runTool } from '../run'
import { STAND_IN_SAMPLE_RATE, createTestHost, type TestHost } from '../testing'
import { AUDIO_OFF } from './shared'

type Row = Record<string, any>

const round3 = (value: number) => Math.round(value * 1000) / 1000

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
      instruments: [{ id: FELT.id, name: 'Felt', from: 'played', zones: 2, sampledKeys: ['C2', 'G2'], memory: '2.0 MB', takeId: FELT.take, sounds: 2, soundsEdited: 0 }],
    })
  })
})

describe('audition_instrument', () => {
  it('previews a made instrument on its row, and stop_audition stops it', async () => {
    const host = createTestHost()
    host.made.saveInstrument(FELT)
    expect(await refusal(host, 'audition_instrument', { instrument: 'Felt' })).toBe(AUDIO_OFF)
    host.attach(engine)
    expect(await call(host, 'audition_instrument', { instrument: 'felt' })).toEqual({ previewing: 'Felt' })
    expect(host.log).toContain('preview instrument Felt')
    expect(host.state().previewingId).toBe(instrumentPatchId(FELT.id))
    await call(host, 'stop_audition')
    expect(host.state().previewingId).toBeNull()
    expect(await refusal(host, 'audition_instrument', { instrument: 'Glass' })).toMatch(/No made instrument has the id or name "Glass"/)
  })
})

describe('edit_instrument_sounds', () => {
  /** A sound of `FELT` at the stand-in's rate: 262144 frames at 48 kHz. */
  const MADE_SEC = Math.round((262144 / STAND_IN_SAMPLE_RATE) * 1000) / 1000

  it('reports the sounds of an instrument in seconds, as they were made', async () => {
    const host = createTestHost()
    host.made.saveInstrument(FELT)
    expect(await call(host, 'edit_instrument_sounds', { instrument: 'Felt' })).toEqual({
      instrument: { id: FELT.id, name: 'Felt' },
      in: 'library',
      playing: false,
      sounds: [
        { name: 'C2', keys: ['C2'], madeSec: MADE_SEC, startSec: 0, endSec: MADE_SEC, playsSec: MADE_SEC, fadeInSec: 0, fadeOutSec: 0, gainDb: 0, edited: false },
        { name: 'G2', keys: ['G2'], madeSec: MADE_SEC, startSec: 0, endSec: MADE_SEC, playsSec: MADE_SEC, fadeInSec: 0, fadeOutSec: 0, gainDb: 0, edited: false },
      ],
      soundsEdited: 0,
    })
  })

  it('trims and fades one sound and sets its level, and the library keeps it', async () => {
    const host = createTestHost()
    host.made.saveInstrument(FELT)
    const edited = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'G2', startSec: 0.5, endSec: 3, fadeInSec: 0.01, fadeOutSec: 0.25, gainDb: -4.5 })
    expect(edited.sounds[1]).toEqual({ name: 'G2', keys: ['G2'], madeSec: MADE_SEC, startSec: 0.5, endSec: 3, playsSec: 2.5, fadeInSec: 0.01, fadeOutSec: 0.25, gainDb: -4.5, edited: true })
    expect(edited.sounds[0].edited).toBe(false)
    expect(edited.soundsEdited).toBe(1)
    expect(host.made.instrument(FELT.id)!.sounds[1]!.edit).toEqual({ start: 24000, end: 144000, fadeIn: 480, fadeOut: 12000, gainDb: -4.5 })
    expect(host.made.instrument(FELT.id)!.editedAt).toBeGreaterThan(0)
    expect(host.log).toContain('edit instrument Felt G2')
    expect((await call(host, 'list_instruments')).instruments[0]).toMatchObject({ sounds: 2, soundsEdited: 1, memory: '1.5 MB' })
    // A later change is laid over what the sound has: the trim stays.
    const again = await call(host, 'edit_instrument_sounds', { instrument: FELT.id, sound: 'G2', fadeOutSec: 0 })
    expect(again.sounds[1]).toMatchObject({ startSec: 0.5, endSec: 3, fadeOutSec: 0, gainDb: -4.5 })
    // endSec 0 is the end as it was made.
    expect((await call(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'G2', endSec: 0 })).sounds[1].endSec).toBe(MADE_SEC)
  })

  it('holds what is asked inside the sound', async () => {
    const host = createTestHost()
    host.made.saveInstrument(FELT)
    const held = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', startSec: 2, fadeInSec: 60, fadeOutSec: 60 })
    // The two fades never overlap: given together the fade in is kept and the fade out has what is left.
    expect(held.sounds[0]).toMatchObject({ startSec: 2, endSec: MADE_SEC, fadeInSec: round3(MADE_SEC - 2), fadeOutSec: 0 })
    // Given alone, a fade is held to where the other begins, and the answer says what it came to.
    await call(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', fadeInSec: 0.25 })
    const alone = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', fadeOutSec: 60 })
    expect(alone.sounds[0]).toMatchObject({ fadeInSec: 0.25, fadeOutSec: round3(MADE_SEC - 2 - 0.25) })
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', gainDb: 40 })).toMatch(/gainDb/)
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', startSec: -1 })).toMatch(/startSec/)
  })

  it('gives every sound the same fades with no sound named, and keeps a trim one sound\'s own', async () => {
    const host = createTestHost()
    host.made.saveInstrument(FELT)
    const all = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', fadeInSec: 0.005, fadeOutSec: 0.1, gainDb: 2 })
    expect(all.sounds.map((one: Row) => [one.fadeInSec, one.fadeOutSec, one.gainDb])).toEqual([[0.005, 0.1, 2], [0.005, 0.1, 2]])
    expect(all.soundsEdited).toBe(2)
    expect(host.log).toContain('edit instrument Felt every sound')
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', startSec: 0.2 })).toBe('startSec and endSec are one sound\'s own: name it with sound. Fades and a level can go to every sound at once.')
  })

  it('puts one sound back as it was made, or every sound', async () => {
    const host = createTestHost()
    host.made.saveInstrument(FELT)
    await call(host, 'edit_instrument_sounds', { instrument: 'Felt', fadeOutSec: 0.1 })
    const one = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', reset: true })
    expect(one.sounds.map((sound: Row) => sound.edited)).toEqual([false, true])
    const none = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', reset: true })
    expect(none.soundsEdited).toBe(0)
    expect(host.made.instrument(FELT.id)!.sounds.some((sound) => sound.edit)).toBe(false)
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', reset: true, fadeInSec: 0.1 })).toBe('reset puts a sound back as it was made: give it alone, or the changes without it.')
  })

  it('keeps an edit in the piece that plays the instrument, and leaves the library\'s as it is', async () => {
    const host = createTestHost({ engine })
    host.made.saveInstrument(FELT)
    await call(host, 'load_instrument', { instrument: 'Felt' })
    const before = await call(host, 'edit_instrument_sounds', { instrument: 'Felt' })
    expect(before).toMatchObject({ in: 'piece', playing: true, pieceKeepsItsOwnEdits: false, soundsThatDifferFromLibrary: 0 })
    const edited = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', endSec: 1 })
    expect(edited).toMatchObject({ in: 'piece', playing: true, pieceKeepsItsOwnEdits: true, soundsThatDifferFromLibrary: 1, soundsEdited: 1 })
    expect(edited.sounds[0]).toMatchObject({ name: 'C2', endSec: 1, edited: true })
    // What plays is the piece's; the library's instrument was not touched.
    expect(host.page.madeInstrument.named).toEqual({ id: FELT.id, name: 'Felt', edits: [{ sound: 'C2', end: 48000 }] })
    expect(host.page.madeInstrument.instrument?.sounds[0]!.edit).toEqual({ end: 48000 })
    expect(host.page.madeInstrument).toMatchObject({ own: true, differs: 1 })
    expect(host.made.instrument(FELT.id)).toEqual(FELT)
    expect(host.log).toContain('edit instrument Felt C2 in the piece')
    expect((await call(host, 'list_instruments')).playing).toMatchObject({ keepsItsOwnEdits: true, soundsThatDifferFromLibrary: 1 })
    // The library's can be read beside it, and is as it was made.
    const library = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', in: 'library' })
    expect(library).toMatchObject({ in: 'library', playing: true, soundsEdited: 0, soundsThatDifferFromLibrary: 1 })
    // A later edit in the piece is laid over the piece's own, not over the library's.
    const again = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', fadeOutSec: 0.1 })
    expect(again.sounds[0]).toMatchObject({ endSec: 1, fadeOutSec: 0.1 })
    expect(host.made.instrument(FELT.id)).toEqual(FELT)
  })

  it('saves the piece\'s edits to the instrument only when asked, and the piece keeps its own', async () => {
    const host = createTestHost({ engine })
    host.made.saveInstrument(FELT)
    await call(host, 'load_instrument', { instrument: 'Felt' })
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', save: 'instrument' })).toBe('This piece keeps no edits of its own for “Felt”: it plays it as the library has it.')
    await call(host, 'edit_instrument_sounds', { instrument: 'Felt', fadeOutSec: 0.1 })
    expect(host.made.instrument(FELT.id)).toEqual(FELT)
    const saved = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', save: 'instrument' })
    expect(saved).toMatchObject({ savedTo: 'Felt', soundsChangedInLibrary: 2, in: 'piece', pieceKeepsItsOwnEdits: true, soundsThatDifferFromLibrary: 0 })
    expect(host.made.instrument(FELT.id)!.sounds.map((sound) => sound.edit)).toEqual([{ fadeOut: 4800 }, { fadeOut: 4800 }])
    expect(host.made.instrument(FELT.id)!.editedAt).toBeGreaterThan(0)
    expect(host.page.madeInstrument.named?.edits).toEqual([
      { sound: 'C2', fadeOut: 4800 },
      { sound: 'G2', fadeOut: 4800 },
    ])
    // Saved again with nothing new, nothing changes there.
    expect((await call(host, 'edit_instrument_sounds', { instrument: 'Felt', save: 'instrument' })).soundsChangedInLibrary).toBe(0)
    // The library's can still be edited by itself: the piece, which keeps its own, does not follow.
    await call(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', gainDb: -6, in: 'library' })
    expect(host.made.instrument(FELT.id)!.sounds[0]!.edit).toEqual({ fadeOut: 4800, gainDb: -6 })
    expect(host.page.madeInstrument.instrument?.sounds[0]!.edit).toEqual({ fadeOut: 4800 })
    expect(host.page.madeInstrument).toMatchObject({ own: true, differs: 1 })
  })

  it('saves the piece\'s edits as a new instrument, which the piece then plays', async () => {
    const host = createTestHost({ engine })
    host.made.saveInstrument(FELT)
    await call(host, 'load_instrument', { instrument: 'Felt' })
    await call(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'G2', startSec: 0.5 })
    const saved = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', save: 'new', name: 'Felt, short' })
    expect(saved).toMatchObject({ savedAs: 'Felt, short', in: 'piece', playing: true, pieceKeepsItsOwnEdits: false, soundsThatDifferFromLibrary: 0, soundsEdited: 1 })
    const fresh = host.made.snapshot.instruments.find((one) => one.name === 'Felt, short')!
    expect(fresh.id).not.toBe(FELT.id)
    expect(fresh).toMatchObject({ take: FELT.take, zones: FELT.zones, from: 'played' })
    expect(fresh.sounds[1]!.edit).toEqual({ start: 24000 })
    expect(host.page.madeInstrument.named).toEqual({ id: fresh.id, name: 'Felt, short' })
    // The instrument it played is as it was.
    expect(host.made.instrument(FELT.id)).toEqual(FELT)
    // With no name it takes the one it has, with a number.
    await call(host, 'edit_instrument_sounds', { instrument: fresh.id, sound: 'C2', gainDb: 3 })
    expect((await call(host, 'edit_instrument_sounds', { instrument: fresh.id, save: 'new' })).savedAs).toBe('Felt, short 2')
    expect(host.made.snapshot.instruments).toHaveLength(3)
  })

  it('reverts the piece to the instrument as the library has it', async () => {
    const host = createTestHost({ engine })
    host.made.saveInstrument(FELT)
    await call(host, 'load_instrument', { instrument: 'Felt' })
    await call(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', endSec: 1 })
    const reverted = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', revert: true })
    expect(reverted).toMatchObject({ reverted: 'Felt', in: 'piece', pieceKeepsItsOwnEdits: false, soundsThatDifferFromLibrary: 0, soundsEdited: 0 })
    expect(host.page.madeInstrument.named).toEqual({ id: FELT.id, name: 'Felt' })
    expect(host.page.madeInstrument).toMatchObject({ own: false, differs: 0 })
    expect(host.log).toContain('revert sounds of Felt')
    // With none of its own left there is nothing to let go of, and that is said, as it is for a save.
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', revert: true })).toBe('This piece keeps no edits of its own for “Felt”: it plays it as the library has it.')
    expect(host.log.filter((line) => line === 'revert sounds of Felt')).toHaveLength(1)
  })

  it('refuses the piece\'s for an instrument the piece does not play, and save or revert with anything else', async () => {
    const host = createTestHost({ engine })
    host.made.saveInstrument(FELT)
    const notPlayed = 'This piece does not play “Felt”, so it keeps no edits of its own for it. Load it onto the keys first, or edit the instrument in the library.'
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', in: 'piece' })).toBe(notPlayed)
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', endSec: 1, in: 'piece' })).toBe(notPlayed)
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', save: 'new' })).toBe(notPlayed)
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', revert: true })).toBe(notPlayed)
    expect(host.made.snapshot.instruments).toEqual([FELT])
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', save: 'instrument', revert: true })).toBe('save keeps the piece\'s edits and revert lets go of them: give one of the two.')
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', save: 'instrument', fadeInSec: 0.1 })).toBe('save is given alone, with the instrument: make the edits first, then ask for it.')
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', revert: true, in: 'library' })).toBe('revert is of the open piece\'s own edits: leave in out.')
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', name: 'Glass' })).toBe('name is the name of a new instrument: give it with save "new".')
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', save: 'instrument', name: 'Glass' })).toBe('name is the name of a new instrument: give it with save "new".')
  })

  it('hears one sound as it is edited, and needs it named and audio on', async () => {
    const idle = createTestHost()
    idle.made.saveInstrument(FELT)
    expect(await refusal(idle, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', hear: true })).toBe(AUDIO_OFF)
    const host = createTestHost({ engine })
    host.made.saveInstrument(FELT)
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', hear: true })).toBe('hear plays one sound: name it with sound.')
    const heard = await call(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'C2', fadeInSec: 0.02, hear: true })
    expect(heard.hearing).toBe('C2')
    expect(host.log).toContain('hear instrument Felt C2')
  })

  it('fails for an instrument or a sound that is not there', async () => {
    const host = createTestHost()
    host.made.saveInstrument(FELT)
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Glass' })).toMatch(/No made instrument has the id or name "Glass"/)
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'D9', fadeInSec: 0.1 })).toBe('“Felt” has no sound called “D9”: it has “C2”, “G2”.')
    expect(await refusal(host, 'edit_instrument_sounds', { instrument: 'Felt', sound: 'D9' })).toBe('"Felt" has no sound called "D9": it has "C2", "G2".')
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
    expect(loaded.playing).toEqual({ id: FELT.id, name: 'Felt', here: true, memoryUsed: '2.0 MB', memoryBudget: '61.0 MB', keepsItsOwnEdits: false, soundsThatDifferFromLibrary: 0 })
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
    expect(host.state().record).toEqual({ mode: 'instrument', inside: true, running: ['instrument'] })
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
