// The audio files a session carries, where a cue plays one of them: the
// sound becomes a take where the session is opened, and the cue goes on
// playing it, as its strokes do.

import { describe, expect, it } from 'vitest'

import {
  emptyPerformSet,
  parseScore,
  type PerformCue,
  type PerformSet,
  type PlanarAudio,
} from '@kieranklaassen/live-mix'

import { brushTrackName } from '@/audio/arrangement-score'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'
import { takeSampleId, takeUrl } from '@/audio/takes'
import { memoryTakeShelf, tone } from '@/test/take-shelf'

import { Arrangement } from './arrangement'
import { MadeLibrary } from './made-library'
import { cueSoundIds, packSession, unpackSession } from './saved-sessions'
import {
  adoptSoundFiles,
  carriedBefore,
  readSoundFiles,
  savedBefore,
  soundFileEntry,
  soundFilesIn,
  soundsWithoutFile,
  type SavedSoundFile,
} from './session-audio-files'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const LOCAL = -1
const LIBRARY = 7
const MADE = MADE_SAMPLE_ID_BASE
const RAIN_URL = '/rails/active_storage/blobs/redirect/abc/rain.mp3'

function stroke(id: string, sampleId: number, name: string, url: string): SampleRegion {
  return { ...createSampleRegion({ sampleId, name, url, startSec: 2, sourceDurationSec: 4 }), id }
}

const kick = () => stroke('kick', LOCAL, 'drums/kick.wav', 'blob:kick')
const rain = () => stroke('rain', LIBRARY, 'Rain', RAIN_URL)

/** A made sound that runs effects over the sound `source`. */
function madeFrom(sampleId: number, source: number | null): MadeSound {
  return {
    sampleId,
    name: 'Shimmer',
    kind: 'pad',
    description: 'A sound through a reverb.',
    patch: { id: 'sound', name: 'Shimmer', category: 'made', description: '', instrument: { deviceId: 'sine' }, effects: [] },
    notes: [],
    source,
    durationSec: 4,
    skipSec: 0,
    loopCrossfadeSec: 0,
    fadeOutSec: 0.05,
    peakDb: -6,
  }
}

/** The bytes of a made-up audio file, and what the test's decoder makes of them: each byte a sample. */
const bytesOf = (...values: number[]) => Uint8Array.from(values)
const decodeBytes = async (bytes: ArrayBuffer): Promise<PlanarAudio> =>
  tone(...Array.from(new Uint8Array(bytes), (byte) => byte / 256))

const entry = (sampleId: number, uid: string, name = 'Rain'): SavedSoundFile => ({
  sampleId,
  uid,
  name,
  file: `audio/files/${uid}.mp3`,
  type: 'audio/mpeg',
})

/** A cue that plays this sound. */
function cue(id: string, sampleId: number, rest: Partial<PerformCue> = {}): PerformCue {
  return { id, name: id, sample: String(sampleId), ...rest }
}

function setOf(cues: PerformCue[], rest: Partial<PerformSet> = {}): PerformSet {
  return { ...emptyPerformSet(), ...rest, cues }
}

/** A session read from a file: the arrangement as saved, and the audio files it carries by uid. */
function fileOf(
  arrangement: Arrangement,
  files: readonly unknown[],
  audio: Record<string, Uint8Array> = {},
  made = new MadeLibrary(),
) {
  return {
    ...packSession(arrangement.serialize(), made),
    takes: [],
    files,
    soundFile: (uid: string) => audio[uid]?.slice().buffer ?? null,
  }
}

/** The set a saved score keeps, as it is written there. */
function savedSet(score: unknown): unknown {
  return (score as { meta?: { perform?: unknown } }).meta?.perform
}

/** A Local and a Library sound on the field, cues that play them, and a file for each sound. */
function carried(cues: PerformCue[], rest: Partial<PerformSet> = {}) {
  const arrangement = new Arrangement()
  arrangement.commit([kick(), rain()], 'Paint')
  arrangement.setPerform(setOf(cues, rest), 'Add cues')
  return fileOf(arrangement, [entry(LOCAL, 'kick-uid', 'drums/kick.wav'), entry(LIBRARY, 'rain-uid')], {
    'kick-uid': bytesOf(16, 8),
    'rain-uid': bytesOf(64, 128, 32),
  })
}

describe('a cue that plays a carried file', () => {
  it('plays the take the file became, as the sound’s strokes do', async () => {
    const file = carried([cue('thud', LOCAL), cue('drops', LIBRARY)])
    // This browser has a Take 1 of its own.
    const mine = memoryTakeShelf([{ number: 1, audio: tone(0.9) }], 'mine')
    const brought = await adoptSoundFiles(file, mine.shelf, decodeBytes, new Map(), 5_000)
    const [kickTake, rainTake] = [takeSampleId(2), takeSampleId(3)]
    expect(mine.summaries.get(kickTake)).toMatchObject({ uid: 'kick-uid', name: 'drums/kick.wav' })
    expect(mine.summaries.get(rainTake)).toMatchObject({ uid: 'rain-uid', name: 'Rain' })

    const opened = new Arrangement(unpackSession(brought, new MadeLibrary(), brought.moved))
    expect(opened.strokes.map((region) => [region.id, region.sampleId])).toEqual([
      ['kick', kickTake],
      ['rain', rainTake],
    ])
    expect(opened.snapshot.perform.cues.map((entry) => [entry.id, entry.sample])).toEqual([
      ['thud', String(kickTake)],
      ['drops', String(rainTake)],
    ])
    expect(cueSoundIds(opened.score)).toEqual([kickTake, rainTake])
  })

  it('is written as a take in the score that is handed on, under the number its sound is given there', async () => {
    const file = carried([cue('thud', LOCAL), cue('drops', LIBRARY)])
    const brought = await adoptSoundFiles(file, memoryTakeShelf([], 'mine').shelf, decodeBytes)
    // The session had no takes: its two files are its Take 1 and Take 2.
    const sources = (brought.score as { sources: { id: string; url: string }[] }).sources
    expect(sources.map((source) => [source.id, source.url])).toEqual([
      [String(takeSampleId(1)), takeUrl(takeSampleId(1))],
      [String(takeSampleId(2)), takeUrl(takeSampleId(2))],
    ])
    expect(cueSoundIds(brought.score as { meta?: Record<string, unknown> })).toEqual([takeSampleId(1), takeSampleId(2)])
    // The score it was read from is left as it was.
    expect(cueSoundIds(file.score as { meta?: Record<string, unknown> })).toEqual([LOCAL, LIBRARY])
  })

  it('keeps everything else it was saved with, and the rest of the set', async () => {
    const thud = cue('thud', LOCAL, { name: '7', gainDb: -6, pan: 0.25, spaceDb: -12, quantize: 'bar' })
    const scenes = [{ id: 'dawn', name: 'Dawn', rides: { [brushTrackName(LOCAL)]: 0, [brushTrackName(LIBRARY)]: 1 }, dials: {} }]
    const file = carried([thud], { scenes, cueQuantize: 'none', morphBars: 4 })
    const brought = await adoptSoundFiles(file, memoryTakeShelf([], 'mine').shelf, decodeBytes)
    const [kickTake, rainTake] = [takeSampleId(1), takeSampleId(2)]

    const { perform } = new Arrangement(unpackSession(brought, new MadeLibrary(), brought.moved)).snapshot
    // A cue called by the Library sound's number keeps its name.
    expect(perform.cues).toEqual([{ ...thud, sample: String(kickTake) }])
    expect(perform).toMatchObject({ cueQuantize: 'none', morphBars: 4 })
    // A scene rides the sounds by their tracks, which went with them.
    expect(perform.scenes).toEqual([
      { ...scenes[0], rides: { [brushTrackName(kickTake)]: 0, [brushTrackName(rainTake)]: 1 } },
    ])
  })

  it('leaves a cue of any other sound as it is', async () => {
    const cues = [cue('thud', LOCAL), cue('gong', 9), cue('shimmer', MADE), cue('clap', takeSampleId(4)), cue('bird', -2)]
    const file = carried(cues)
    const brought = await adoptSoundFiles(file, memoryTakeShelf([], 'mine').shelf, decodeBytes)
    // A factory sound, a made sound, a recorded take and a Local sound the session carries no file for.
    // The kick becomes the take after the one a cue already names, so the two are never one sound.
    expect(cueSoundIds(brought.score as { meta?: Record<string, unknown> })).toEqual([
      takeSampleId(5),
      9,
      MADE,
      takeSampleId(4),
      -2,
    ])
  })

  it('stays on the sound as it was saved when the file cannot be read', async () => {
    const file = carried([cue('thud', LOCAL), cue('drops', LIBRARY)])
    const decode = async (bytes: ArrayBuffer) => {
      if (bytes.byteLength === 2) throw new Error('Unable to decode audio data')
      return decodeBytes(bytes)
    }
    const brought = await adoptSoundFiles(file, memoryTakeShelf([], 'mine').shelf, decode)
    expect(brought.unread).toEqual([{ name: 'drums/kick.wav', why: 'Unable to decode audio data', uid: 'kick-uid' }])
    const opened = new Arrangement(unpackSession(brought, new MadeLibrary(), brought.moved))
    expect(opened.snapshot.perform.cues.map((entry) => entry.sample)).toEqual([String(LOCAL), String(takeSampleId(1))])
    expect(opened.strokes.map((region) => region.sampleId)).toEqual([LOCAL, takeSampleId(1)])
  })

  it('plays the take when the file is on no stroke, and a made sound in use was made from it', async () => {
    const theirs = new MadeLibrary()
    theirs.saveSound(madeFrom(MADE, -3))
    const arrangement = new Arrangement()
    arrangement.commit([stroke('made', MADE, 'Shimmer', madeSoundUrl(MADE))], 'Paint')
    arrangement.setPerform(setOf([cue('hat', -3), cue('shimmer', MADE)]), 'Add cues')
    const file = fileOf(arrangement, [entry(-3, 'hat-uid', 'hat.mp3')], { 'hat-uid': bytesOf(64) }, theirs)

    const mine = memoryTakeShelf([], 'mine')
    const made = new MadeLibrary()
    const brought = await adoptSoundFiles(file, mine.shelf, decodeBytes)
    const opened = new Arrangement(unpackSession(brought, made, brought.moved))
    expect(made.sound(MADE)?.source).toBe(takeSampleId(1))
    expect(opened.snapshot.perform.cues.map((entry) => [entry.id, entry.sample])).toEqual([
      ['hat', String(takeSampleId(1))],
      ['shimmer', String(MADE)],
    ])
  })
})

describe('a cue that plays a Local or Library sound which is on no stroke', () => {
  /** The kick on the field; a cue for a Local hat and one for a Library bell, neither painted. */
  function withCuesOnly() {
    const arrangement = new Arrangement()
    arrangement.commit([kick()], 'Paint')
    arrangement.setPerform(setOf([cue('hat', -3), cue('bell', 12), cue('gong', MADE)]), 'Add cues')
    return arrangement
  }

  it('has its audio file asked for when the session is saved, under its cue’s name', () => {
    const sounds = soundFilesIn(parseScore(withCuesOnly().serialize()), new MadeLibrary())
    // The score has no name and no address for a sound that is on no stroke: the cue has a name for it.
    expect(sounds).toEqual([
      { sampleId: LOCAL, name: 'drums/kick.wav', url: '' },
      { sampleId: -3, name: 'hat', url: '' },
      { sampleId: 12, name: 'bell', url: '' },
    ])
  })

  it('goes by the first cue that names it, and by the score where the sound is on the field', () => {
    const arrangement = new Arrangement()
    arrangement.commit([kick()], 'Paint')
    arrangement.setPerform(setOf([cue('thud', LOCAL), cue('tick', -3), cue('tock', -3), cue('ring', 12)]), 'Add cues')
    const score = parseScore(arrangement.serialize())
    expect(soundFilesIn(score, new MadeLibrary())).toEqual([
      { sampleId: LOCAL, name: 'drums/kick.wav', url: '' },
      { sampleId: -3, name: 'tick', url: '' },
      { sampleId: 12, name: 'ring', url: '' },
    ])

    // A score written elsewhere, whose cue has no name: it says nothing, and the list the sound is in today has to.
    const set = (score.meta as { perform: { cues: { name: string }[] } }).perform
    set.cues[3].name = ''
    expect(soundFilesIn(score, new MadeLibrary())[2]).toEqual({ sampleId: 12, name: null, url: '' })
  })

  it('keeps its file through a later save that cannot read it', async () => {
    const sounds = soundFilesIn(parseScore(withCuesOnly().serialize()), new MadeLibrary()).filter(
      (sound) => sound.sampleId === -3,
    )
    // The first save: its folder is open, and the hat is listed there under its file's name.
    const first = await readSoundFiles(sounds, {
      listed: () => ({ name: 'kit/hat 03.mp3', url: 'blob:hat' }),
      fetch: async () => ({ bytes: bytesOf(64).buffer, type: '' }),
    })
    // It is written down under the cue's name, which a later save can read off the score again; what kind
    // of file it is, the cue's name does not say and the listed one does.
    expect(first.map((file) => [file.sampleId, file.name, file.type])).toEqual([[-3, 'hat', 'audio/mpeg']])
    const earlier = {
      files: first.map(({ bytes: _bytes, ...said }) => ({ ...said, file: soundFileEntry(said) })),
      soundFile: (uid: string) => first.find((file) => file.uid === uid)?.bytes.slice().buffer ?? null,
    }

    // After a reload the folder is closed: the sound is not listed and nothing of it can be read.
    const read = await readSoundFiles(sounds, {
      listed: () => null,
      fetch: async () => {
        throw new Error('The folder is closed.')
      },
    })
    expect(read).toEqual([])
    const missing = soundsWithoutFile(sounds, read)
    expect(savedBefore(missing, earlier.files)).toEqual(earlier.files)
    expect(carriedBefore(missing, earlier).map((file) => [file.sampleId, file.name, [...file.bytes]])).toEqual([
      [-3, 'hat', [64]],
    ])
    // Another machine gave the number to a sound of its own: that one is not the cue's.
    expect(savedBefore(missing, [{ ...earlier.files[0], name: 'snare.wav' }])).toEqual([])
  })

  it('plays the take its file became where the session is opened', async () => {
    const file = fileOf(
      withCuesOnly(),
      [entry(LOCAL, 'kick-uid', 'drums/kick.wav'), entry(-3, 'hat-uid', 'hat.mp3'), entry(12, 'bell-uid', 'Bell')],
      { 'kick-uid': bytesOf(16, 8), 'hat-uid': bytesOf(64), 'bell-uid': bytesOf(32, 32) },
    )
    const mine = memoryTakeShelf([], 'mine')
    const brought = await adoptSoundFiles(file, mine.shelf, decodeBytes)
    expect(brought.unread).toEqual([])
    const opened = new Arrangement(unpackSession(brought, new MadeLibrary(), brought.moved))
    const [hat, bell, gong] = opened.snapshot.perform.cues.map((entry) => Number(entry.sample))
    expect(gong).toBe(MADE)
    // Each is a take of its own here, and not the kick's.
    const kickTake = opened.strokes[0].sampleId
    expect(new Set([kickTake, hat, bell]).size).toBe(3)
    for (const take of [kickTake, hat, bell]) expect(take).toBeGreaterThanOrEqual(takeSampleId(1))
  })

  it('stays as it was saved when the session carries no file for it', async () => {
    const file = fileOf(withCuesOnly(), [entry(LOCAL, 'kick-uid', 'drums/kick.wav')], { 'kick-uid': bytesOf(16, 8) })
    const brought = await adoptSoundFiles(file, memoryTakeShelf([], 'mine').shelf, decodeBytes)
    expect(cueSoundIds(brought.score as { meta?: Record<string, unknown> })).toEqual([-3, 12, MADE])
  })
})

describe('a set that has no cue to move', () => {
  it('is handed on as it was saved, with the sounds moved around it', async () => {
    const scenes = [{ id: 'dawn', name: 'Dawn', rides: {}, dials: {} }]
    const file = carried([], { scenes })
    const brought = await adoptSoundFiles(file, memoryTakeShelf([], 'mine').shelf, decodeBytes)
    expect(savedSet(brought.score)).toEqual(savedSet(file.score))
    expect(savedSet(brought.score)).toMatchObject({ scenes, cues: [] })
  })

  it('is left as it is when it cannot be read, and so is a cue that names no sound', async () => {
    const arrangement = new Arrangement()
    arrangement.commit([kick(), rain()], 'Paint')
    const files = [entry(LOCAL, 'kick-uid', 'drums/kick.wav'), entry(LIBRARY, 'rain-uid')]
    const audio = { 'kick-uid': bytesOf(16, 8), 'rain-uid': bytesOf(64, 128, 32) }
    const shelf = () => memoryTakeShelf([], 'mine').shelf
    /** The session with something else written where its set is kept. */
    const withSet = (set: unknown) => {
      const file = fileOf(arrangement, files, audio)
      const score = file.score as { meta?: Record<string, unknown> }
      return { ...file, score: { ...score, meta: { ...score.meta, perform: set } } }
    }

    for (const set of ['bell', null, 7, { cues: 'bell' }, { cues: { sample: '-1' } }]) {
      const brought = await adoptSoundFiles(withSet(set), shelf(), decodeBytes)
      expect(savedSet(brought.score)).toEqual(set)
    }
    const odd = { cues: [null, 'bell', { id: 'x', sample: -1 }, { id: 'y' }, { id: 'thud', sample: '-1' }] }
    const brought = await adoptSoundFiles(withSet(odd), shelf(), decodeBytes)
    expect(savedSet(brought.score)).toEqual({
      cues: [null, 'bell', { id: 'x', sample: -1 }, { id: 'y' }, { id: 'thud', sample: String(takeSampleId(1)) }],
    })
  })

  it('is no trouble in a piece that keeps no set at all', async () => {
    const arrangement = new Arrangement()
    arrangement.commit([kick()], 'Paint')
    const file = fileOf(arrangement, [entry(LOCAL, 'kick-uid', 'drums/kick.wav')], { 'kick-uid': bytesOf(16, 8) })
    const brought = await adoptSoundFiles(file, memoryTakeShelf([], 'mine').shelf, decodeBytes)
    expect(savedSet(brought.score)).toBeUndefined()
    const opened = new Arrangement(unpackSession(brought, new MadeLibrary(), brought.moved))
    expect(opened.strokes.map((region) => region.sampleId)).toEqual([takeSampleId(1)])
    expect(opened.snapshot.perform.cues).toEqual([])
  })
})
