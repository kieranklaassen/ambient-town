import { describe, expect, it } from 'vitest'

import { DeviceRegistry, parseScore, serializeScore, type Score } from '@kieranklaassen/live-mix'

import { INSTRUMENT_META, createArrangementScore, instrumentOf, madeInstrumentOf, repairOps } from '@/audio/arrangement-score'
import { ZONE_INSTRUMENT, playedInstrument, type MadeInstrument, type SoundEdits } from '@/audio/made-instruments'
import { takeSampleId } from '@/audio/takes'
import { standInForUnknown } from '@/audio/unknown-devices'
import before from '@/test/fixtures/session-before-instruments.json'

import { Arrangement } from './arrangement'
import { MADE_INSTRUMENTS_KEY, MADE_LIBRARY_KEY, MadeLibrary, isMadeSound } from './made-library'
import { adoptMadeInstruments, madeInstrumentsIn, packSession, takesIn, takesNamedBy, unpackSession, type SavedTake } from './saved-sessions'

function storage() {
  const kept = new Map<string, string>()
  return {
    kept,
    getItem: (key: string) => kept.get(key) ?? null,
    setItem: (key: string, value: string) => void kept.set(key, value),
    removeItem: (key: string) => void kept.delete(key),
  }
}

const FELT: MadeInstrument = {
  kind: 'instrument',
  id: 'a3f0c1d2-0000-4000-8000-000000000001',
  name: 'Felt',
  from: 'played',
  take: takeSampleId(4),
  sounds: [
    { name: 'C2', start: 0, frames: 48000, channels: 1 },
    { name: 'C3', start: 48000, frames: 48000, channels: 1 },
  ],
  zones: [
    { sample: 'C2', rootKey: 36, loKey: 0, hiKey: 41 },
    { sample: 'C3', rootKey: 48, loKey: 42, hiKey: 127 },
  ],
  createdAt: 1790000000000,
}

const FELT_TAKE: SavedTake = { sampleId: FELT.take, uid: '1c9f6d1e-52c4-4d5e-9a57-1f0c2e3d4a5b', name: 'Felt', durationSec: 2, channelCount: 1, sampleRate: 48000, createdAt: 1790000000000 }

/** An arrangement whose keys play a made instrument. */
function arrangementWith(instrument: Pick<MadeInstrument, 'id' | 'name'>): Arrangement {
  const arrangement = new Arrangement()
  const playing = instrumentOf(arrangement.score)!
  arrangement.document.apply({
    type: 'batch',
    label: 'Play',
    ops: [
      { type: 'device.replace', id: playing.id, device: { id: 'zone-sampler-1', deviceId: ZONE_INSTRUMENT, params: { attack: 0.2 }, bypass: false } },
      { type: 'score.setMeta', patch: { [INSTRUMENT_META]: { id: instrument.id, name: instrument.name } } },
    ],
  })
  arrangement.document.endGesture()
  return arrangement
}

/** A piece whose keys play a made instrument, as the browser keeps it. */
function pieceWith(instrument: Pick<MadeInstrument, 'id' | 'name'>): string {
  return arrangementWith(instrument).serialize()
}

describe('a session saved before there were made instruments', () => {
  it('opens exactly as the build that saved it opened it', () => {
    const made = new MadeLibrary(storage())
    const moved = new Map(before.moved as [number, number][])
    expect(takesNamedBy(before.saved)).toEqual(before.named)
    const opened = unpackSession(before.saved, made, moved)
    expect(JSON.parse(serializeScore(opened))).toEqual(before.opened)
    // Its made sound is in the library as it was then, and nothing else is.
    expect(made.snapshot.sounds).toEqual(before.library.sounds)
    expect(made.snapshot.presets).toEqual([])
    expect(made.snapshot.chains).toEqual([])
    expect(made.snapshot.instruments).toEqual([])
    // It plays the instrument it was saved with, and names no made instrument.
    expect(instrumentOf(opened)).toMatchObject({ deviceId: 'sampler', params: { tune: -12 } })
    expect(madeInstrumentOf(opened)).toBeNull()
  })

  it('is saved again with nothing added to it', () => {
    const made = new MadeLibrary(storage())
    const opened = unpackSession(before.saved, made, new Map())
    const again = packSession(serializeScore(opened), made, before.saved.takes as SavedTake[])
    expect(again.made).toEqual(before.saved.made)
    expect(again.made.every(isMadeSound)).toBe(true)
    expect(again.score).toEqual(before.saved.score)
    expect(takesIn(opened, made)).toEqual(before.named)
  })

  it('keeps a piece that names an instrument of its own but plays another device as it is', () => {
    // The word `instrument` in a piece's meta counts only while the Zone Sampler is under the keys.
    const score = createArrangementScore()
    score.meta = { ...score.meta, [INSTRUMENT_META]: { id: FELT.id, name: FELT.name } }
    expect(madeInstrumentOf(score)).toBeNull()
  })
})

describe('a session saved with a made instrument', () => {
  it('carries the instrument\'s recipe after its made sounds, and its take among the takes', () => {
    const made = new MadeLibrary(storage())
    made.saveInstrument(FELT)
    const serialized = pieceWith(FELT)
    const score = parseScore(serialized)
    expect(madeInstrumentOf(score)).toEqual({ id: FELT.id, name: 'Felt' })
    expect(madeInstrumentsIn(score, made)).toEqual([FELT])
    expect(takesIn(score, made)).toEqual([FELT.take])
    const packed = packSession(serialized, made, [FELT_TAKE])
    expect(packed.made).toEqual([FELT])
    expect(packed.takes).toEqual([FELT_TAKE])
    expect(takesNamedBy(packed)).toEqual([FELT.take])
    // The score itself gained one entry of meta and the Zone Sampler on the synth track: nothing else.
    expect((packed.score as { meta: Record<string, unknown> }).meta[INSTRUMENT_META]).toEqual({ id: FELT.id, name: 'Felt' })
  })

  it('opens in a browser that has never seen it, with the take under the number it has there', () => {
    const made = new MadeLibrary(storage())
    made.saveInstrument(FELT)
    const packed = JSON.parse(JSON.stringify(packSession(pieceWith(FELT), made, [FELT_TAKE]))) as ReturnType<typeof packSession>
    const elsewhere = storage()
    const fresh = new MadeLibrary(elsewhere)
    const opened = unpackSession(packed, fresh, new Map([[FELT.take, takeSampleId(11)]]))
    expect(madeInstrumentOf(opened)).toEqual({ id: FELT.id, name: 'Felt' })
    expect(fresh.snapshot.instruments).toEqual([{ ...FELT, take: takeSampleId(11) }])
    // Kept under the instruments' own key, and read back from it.
    expect(JSON.parse(elsewhere.kept.get(MADE_INSTRUMENTS_KEY)!).instruments).toHaveLength(1)
    expect(new MadeLibrary(elsewhere).instrument(FELT.id)?.take).toBe(takeSampleId(11))
    // Saved again from there, it is the same piece with the take's number of that browser.
    const again = packSession(serializeScore(opened), fresh, [{ ...FELT_TAKE, sampleId: takeSampleId(11) }])
    expect(again.score).toEqual(packed.score)
    expect(again.made).toEqual([{ ...FELT, take: takeSampleId(11) }])
  })

  it('leaves an instrument this browser already has as it is here', () => {
    const made = new MadeLibrary(storage())
    made.saveInstrument({ ...FELT, name: 'Felt, renamed here' })
    adoptMadeInstruments([FELT], made, new Map([[FELT.take, takeSampleId(30)]]))
    expect(made.snapshot.instruments).toEqual([{ ...FELT, name: 'Felt, renamed here' }])
  })

  it('never takes a piece\'s edits over an instrument that is already here, however late the piece says they were made', () => {
    const made = new MadeLibrary(storage())
    const here: MadeInstrument = { ...FELT, name: 'Felt, renamed here', take: takeSampleId(30), sounds: [FELT.sounds[0]!, { ...FELT.sounds[1]!, edit: { fadeIn: 480 } }], editedAt: 1790000001000 }
    made.saveInstrument(here)
    // A piece from elsewhere, shared or sent as a file, with the same instrument edited otherwise and stamped later.
    const theirs: MadeInstrument = { ...FELT, sounds: [{ ...FELT.sounds[0]!, edit: { start: 4800, fadeOut: 2400, gainDb: 12 } }, FELT.sounds[1]!], editedAt: 9990000000000 }
    adoptMadeInstruments([theirs], made, new Map([[FELT.take, takeSampleId(31)]]))
    expect(made.snapshot.instruments).toEqual([here])
    // Nor does one with every sound put back take the edits made here away.
    adoptMadeInstruments([{ ...FELT, editedAt: 9990000000001 }], made)
    expect(made.snapshot.instruments).toEqual([here])
  })

  it('adds an instrument that is not here with its edits, as the piece carries it', () => {
    const made = new MadeLibrary(storage())
    const edited: MadeInstrument = { ...FELT, sounds: [{ ...FELT.sounds[0]!, edit: { start: 4800, fadeOut: 2400 } }, FELT.sounds[1]!], editedAt: 1790000005000 }
    adoptMadeInstruments([edited], made, new Map([[FELT.take, takeSampleId(31)]]))
    expect(made.snapshot.instruments).toEqual([{ ...edited, take: takeSampleId(31) }])
  })

  it('carries an edited instrument as it is edited, and one never edited byte for byte as before', () => {
    const made = new MadeLibrary(storage())
    made.saveInstrument(FELT)
    const before = JSON.stringify(packSession(pieceWith(FELT), made, [FELT_TAKE]))
    const edited = made.editInstrumentSounds(FELT.id, 'C3', { fadeOut: 4800 }, 1790000002000)!
    const after = packSession(pieceWith(FELT), made, [FELT_TAKE])
    expect(after.made).toEqual([edited])
    expect(edited.sounds[1]).toEqual({ ...FELT.sounds[1]!, edit: { fadeOut: 4800 } })
    // Put back, the recipe says nothing of an edit but when: the sounds and the piece are as they were.
    const back = made.editInstrumentSounds(FELT.id, null, null, 1790000003000)!
    expect(back.sounds).toEqual(FELT.sounds)
    expect(JSON.stringify(packSession(pieceWith(FELT), made, [FELT_TAKE]).score)).toBe(JSON.stringify(JSON.parse(before).score))
    // No such instrument or sound: nothing is changed and nothing is answered.
    expect(made.editInstrumentSounds('nobody', null, { fadeIn: 1 })).toBeUndefined()
    expect(made.editInstrumentSounds(FELT.id, 'B9', { fadeIn: 1 })).toBeUndefined()
  })

  it('opens when the instrument is missing: the piece goes on naming it, and nothing is made up', () => {
    const made = new MadeLibrary(storage())
    made.saveInstrument(FELT)
    const whole = packSession(pieceWith(FELT), made, [FELT_TAKE])
    // As a browser saves it that no longer has the instrument: named by the piece, carried by nothing.
    const without = { score: whole.score, made: [], takes: [] }
    const fresh = new MadeLibrary(storage())
    expect(takesNamedBy(without)).toEqual([])
    const opened = unpackSession(without, fresh)
    expect(madeInstrumentOf(opened)).toEqual({ id: FELT.id, name: 'Felt' })
    expect(instrumentOf(opened)?.deviceId).toBe(ZONE_INSTRUMENT)
    expect(fresh.snapshot.instruments).toEqual([])
    expect(madeInstrumentsIn(opened, fresh)).toEqual([])
    // Saved from there it still names the instrument, and carries none.
    const again = packSession(serializeScore(opened), fresh)
    expect(again.made).toEqual([])
    expect(again.score).toEqual(whole.score)
  })

  it('ignores an instrument recipe it cannot read, and opens', () => {
    const made = new MadeLibrary(storage())
    made.saveInstrument(FELT)
    const whole = packSession(pieceWith(FELT), made, [FELT_TAKE])
    const fresh = new MadeLibrary(storage())
    const opened = unpackSession({ score: whole.score, made: [{ ...FELT, zones: 'none' }, { kind: 'instrument' }, 7, null] }, fresh)
    expect(fresh.snapshot.instruments).toEqual([])
    expect(madeInstrumentOf(opened)).toEqual({ id: FELT.id, name: 'Felt' })
  })
})

describe('a piece that keeps its own edits of its instrument\'s sounds', () => {
  const OWN: SoundEdits = [{ sound: 'C3', start: 4800, fadeOut: 2400 }]

  it('writes them beside the instrument\'s name as one undo step, and is as it was once that is undone', () => {
    const arrangement = arrangementWith(FELT)
    const before = arrangement.serialize()
    const device = instrumentOf(arrangement.score)
    expect(arrangement.snapshot.instrument).toEqual({ id: FELT.id, name: 'Felt' })
    expect(arrangement.nameMadeInstrument({ id: FELT.id, name: 'Felt', edits: OWN }, 'Edit “C3” of Felt')).toBe(true)
    expect(arrangement.snapshot.instrument).toEqual({ id: FELT.id, name: 'Felt', edits: OWN })
    expect(arrangement.score.meta?.[INSTRUMENT_META]).toEqual({ id: FELT.id, name: 'Felt', edits: OWN })
    // The Zone Sampler and its knobs are the same: only the piece's word of its sounds changed.
    expect(instrumentOf(arrangement.score)).toEqual(device)
    // A second edit is a second step.
    arrangement.nameMadeInstrument({ id: FELT.id, name: 'Felt', edits: [] }, 'Reset the sounds of Felt')
    expect(arrangement.snapshot.instrument).toEqual({ id: FELT.id, name: 'Felt', edits: [] })
    arrangement.undo()
    expect(arrangement.snapshot.instrument?.edits).toEqual(OWN)
    arrangement.undo()
    expect(arrangement.snapshot.instrument).toEqual({ id: FELT.id, name: 'Felt' })
    // With none of its own it is the piece it always was, byte for byte.
    expect(arrangement.serialize()).toBe(before)
  })

  it('says nothing of an instrument where the piece plays none', () => {
    const arrangement = new Arrangement()
    const before = arrangement.serialize()
    expect(arrangement.nameMadeInstrument({ id: FELT.id, name: 'Felt', edits: OWN }, 'Edit')).toBe(false)
    expect(arrangement.serialize()).toBe(before)
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('is saved with them, beside the library\'s recipe, which is the library\'s still', () => {
    const made = new MadeLibrary(storage())
    made.saveInstrument(FELT)
    const arrangement = arrangementWith(FELT)
    arrangement.nameMadeInstrument({ id: FELT.id, name: 'Felt', edits: OWN }, 'Edit')
    const packed = JSON.parse(JSON.stringify(packSession(arrangement.serialize(), made, [FELT_TAKE]))) as ReturnType<typeof packSession>
    expect((packed.score as { meta: Record<string, unknown> }).meta[INSTRUMENT_META]).toEqual({ id: FELT.id, name: 'Felt', edits: OWN })
    expect(packed.made).toEqual([FELT])
    expect(made.snapshot.instruments).toEqual([FELT])
  })

  it('plays them in a browser that has never seen the instrument, which gets the library\'s as it was saved', () => {
    const made = new MadeLibrary(storage())
    const library: MadeInstrument = { ...FELT, sounds: [{ ...FELT.sounds[0]!, edit: { fadeIn: 480 } }, FELT.sounds[1]!], editedAt: 1790000001000 }
    made.saveInstrument(library)
    const arrangement = arrangementWith(FELT)
    arrangement.nameMadeInstrument({ id: FELT.id, name: 'Felt', edits: OWN }, 'Edit')
    const packed = JSON.parse(JSON.stringify(packSession(arrangement.serialize(), made, [FELT_TAKE]))) as ReturnType<typeof packSession>
    const fresh = new MadeLibrary(storage())
    const opened = unpackSession(packed, fresh, new Map([[FELT.take, takeSampleId(11)]]))
    // The library there has the instrument as the library here has it, not as this piece plays it.
    expect(fresh.snapshot.instruments).toEqual([{ ...library, take: takeSampleId(11) }])
    const named = madeInstrumentOf(opened)!
    expect(named).toEqual({ id: FELT.id, name: 'Felt', edits: OWN })
    expect(playedInstrument(fresh.instrument(FELT.id)!, named).sounds.map((sound) => sound.edit)).toEqual([undefined, { start: 4800, fadeOut: 2400 }])
  })

  it('plays them over an instrument that is already here, which it leaves as it is', () => {
    const made = new MadeLibrary(storage())
    made.saveInstrument(FELT)
    const arrangement = arrangementWith(FELT)
    arrangement.nameMadeInstrument({ id: FELT.id, name: 'Felt', edits: OWN }, 'Edit')
    const packed = JSON.parse(JSON.stringify(packSession(arrangement.serialize(), made, [FELT_TAKE]))) as ReturnType<typeof packSession>
    const elsewhere = new MadeLibrary(storage())
    const here: MadeInstrument = { ...FELT, take: takeSampleId(30), sounds: [{ ...FELT.sounds[0]!, edit: { gainDb: -6 } }, FELT.sounds[1]!], editedAt: 1790000001000 }
    elsewhere.saveInstrument(here)
    const opened = unpackSession(packed, elsewhere, new Map([[FELT.take, takeSampleId(31)]]))
    expect(elsewhere.snapshot.instruments).toEqual([here])
    expect(playedInstrument(here, madeInstrumentOf(opened)!).sounds.map((sound) => sound.edit)).toEqual([undefined, { start: 4800, fadeOut: 2400 }])
  })

  it('reads edits it cannot make sense of as none kept, and opens', () => {
    const score = JSON.parse(pieceWith(FELT)) as Score & { meta: Record<string, unknown> }
    score.meta[INSTRUMENT_META] = { id: FELT.id, name: 'Felt', edits: 'all of them' }
    expect(madeInstrumentOf(parseScore(JSON.stringify(score)))).toEqual({ id: FELT.id, name: 'Felt' })
    score.meta[INSTRUMENT_META] = { id: FELT.id, name: 'Felt', edits: [{ sound: 'C3', start: -5, end: 'never' }, 7] }
    const named = madeInstrumentOf(parseScore(JSON.stringify(score)))!
    expect(named.edits).toEqual([{ sound: 'C3', start: -5 }])
    // A figure out of range is held where it is played: the sound is whole.
    expect(playedInstrument(FELT, named).sounds.map((sound) => sound.edit)).toEqual([undefined, undefined])
  })
})

describe('a build from before made instruments, given a piece saved with one', () => {
  it('takes the instrument\'s recipe for no made sound, so it adds nothing for it', () => {
    // That build keeps of a session's `made` what `isMadeSound` passes, and skips the rest.
    expect(isMadeSound(FELT)).toBe(false)
  })

  it('put the keys back on the sine core where it found no Zone Sampler; a registry without one now keeps it, as a stand-in', () => {
    const score: Score = parseScore(pieceWith(FELT))
    // A registry as that build has it: without the Zone Sampler. That build took the instrument out
    // of the piece (it is out and cannot be mended); the same registry in this build takes nothing out.
    const older = new DeviceRegistry()
    expect(repairOps(score, older)).toEqual([])
    standInForUnknown(score, older)
    expect(older.describe(instrumentOf(score)!.deviceId)).toMatchObject({ unavailable: true, category: 'instrument' })
    expect(madeInstrumentOf(score)).toEqual({ id: FELT.id, name: 'Felt' })
  })

  it('writes its library without touching the instruments, which have a key of their own', () => {
    const shared = storage()
    const now = new MadeLibrary(shared)
    now.saveInstrument(FELT)
    // What that build writes when it saves anything: the whole of the one key it knows.
    shared.setItem(MADE_LIBRARY_KEY, JSON.stringify({ version: 1, nextSampleId: 2_000_000_000, sounds: [], presets: [], chains: [], effects: [] }))
    now.reload()
    expect(now.snapshot.instruments).toEqual([FELT])
    expect(new MadeLibrary(shared).snapshot.instruments).toEqual([FELT])
  })
})

describe('the library\'s instruments', () => {
  it('keeps, renames and removes them, and finds a free name', () => {
    const kept = storage()
    const made = new MadeLibrary(kept)
    let changes = 0
    made.onChange(() => (changes += 1))
    made.saveInstrument(FELT)
    made.saveInstrument({ ...FELT, id: 'other', name: 'Felt 2' })
    expect(changes).toBe(2)
    expect(made.freeInstrumentName('felt')).toBe('felt 3')
    expect(made.freeInstrumentName('Glass')).toBe('Glass')
    expect(made.freeInstrumentName('   ')).toBe('Instrument')
    expect(made.renameInstrument('other', '  Glass  harp ')).toBe(true)
    expect(made.instrument('other')?.name).toBe('Glass harp')
    expect(made.renameInstrument('other', '   ')).toBe(false)
    expect(made.renameInstrument('nobody', 'x')).toBe(false)
    expect(made.removeInstrument(FELT.id)).toBe(true)
    expect(made.removeInstrument(FELT.id)).toBe(false)
    expect(new MadeLibrary(kept).snapshot.instruments.map((one) => one.name)).toEqual(['Glass harp'])
    // The rest of the library was never written for them.
    expect(kept.kept.has(MADE_LIBRARY_KEY)).toBe(false)
  })

  it('reads nothing from a key it cannot read', () => {
    const kept = storage()
    kept.setItem(MADE_INSTRUMENTS_KEY, '{nonsense')
    expect(new MadeLibrary(kept).snapshot.instruments).toEqual([])
    kept.setItem(MADE_INSTRUMENTS_KEY, JSON.stringify({ version: 9, instruments: [FELT] }))
    expect(new MadeLibrary(kept).snapshot.instruments).toEqual([])
    kept.setItem(MADE_INSTRUMENTS_KEY, JSON.stringify({ version: 1, instruments: [FELT, FELT, { kind: 'instrument' }] }))
    expect(new MadeLibrary(kept).snapshot.instruments).toEqual([FELT])
  })
})
