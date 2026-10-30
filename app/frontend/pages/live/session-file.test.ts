// A session as one file: what is in it, and what is said of a file that is
// not one.

import { describe, expect, it } from 'vitest'

import { decodeWav, encodeWav, parseScore, wavBlob } from '@kieranklaassen/live-mix'

import { takeSampleId, takeUrl } from '@/audio/takes'
import { memoryTakeShelf, tone } from '@/test/take-shelf'

import { Arrangement } from './arrangement'
import { MadeLibrary } from './made-library'
import {
  fetchTakes,
  keepTakes,
  packSession,
  takesForFile,
  takesFromFile,
  takesIn,
  takesNamedBy,
  unpackSession,
  type SavedTake,
} from './saved-sessions'
import { isSavedSoundFile } from './session-audio-files'
import {
  SESSION_FILE_FORMAT,
  SessionFileError,
  packSessionFile,
  readSessionFile,
  sessionFileName,
  sessionNameOfFile,
} from './session-file'
import { createSampleRegion } from './timeline-model'
import { unzip, zipFiles } from './zip'

const TAKE = takeSampleId(1)

const take = (uid: string, sampleId = TAKE): SavedTake => ({
  sampleId,
  uid,
  name: 'Take 1',
  durationSec: 1,
  channelCount: 1,
  sampleRate: 48_000,
  createdAt: 1_001,
})

/** An arrangement with one stroke of a take. */
function withATake(): Arrangement {
  const arrangement = new Arrangement()
  arrangement.commit(
    [
      {
        ...createSampleRegion({ sampleId: TAKE, name: 'Take 1', url: takeUrl(TAKE), startSec: 2, sourceDurationSec: 1 }),
        id: 'take',
      },
    ],
    'Paint',
  )
  return arrangement
}

/** An MP3 as far as these tests go: bytes that are not a WAV. */
const MP3 = Uint8Array.from([0x49, 0x44, 0x33, 4, 0, 0, 0, 0, 0, 21, 0xff, 0xfb])

const manifestOf = async (bytes: Uint8Array) =>
  JSON.parse(new TextDecoder().decode((await unzip(bytes)).get('session.json'))) as Record<string, unknown>

/** A file with this manifest and nothing else. */
const fileOf = async (manifest: unknown) =>
  new Uint8Array(
    await zipFiles([{ name: 'session.json', bytes: new TextEncoder().encode(JSON.stringify(manifest)) }]).arrayBuffer(),
  )

describe('a session file’s name', () => {
  it('is the session’s, with nothing in it a file system refuses', () => {
    expect(sessionFileName('Rain study')).toBe('Rain study.ambient')
    expect(sessionFileName('  a/b: c?  ')).toBe('a b c.ambient')
    expect(sessionFileName('...')).toBe('Untitled.ambient')
    expect(sessionFileName('')).toBe('Untitled.ambient')
  })

  it('names the session that is opened from it', () => {
    expect(sessionNameOfFile('Rain study.ambient')).toBe('Rain study')
    expect(sessionNameOfFile('/Users/k/Music/Rain study.AMBIENT')).toBe('Rain study')
    expect(sessionNameOfFile('C:\\Music\\Rain.ambient')).toBe('Rain')
    expect(sessionNameOfFile('notes.txt')).toBe('notes.txt')
    // A page shown inside another page hands the file over in a zip.
    expect(sessionNameOfFile('Rain study.zip')).toBe('Rain study')
    expect(sessionNameOfFile('Rain study.ambient.zip')).toBe('Rain study')
    expect(sessionNameOfFile('.ambient')).toBe('Untitled')
  })
})

describe('packing a session into a file', () => {
  it('is a zip of the session and the audio of its takes, which any unzip program opens', async () => {
    const audio = new Map([['uid-1', wavBlob(tone(0.25, -0.5), { bitDepth: 32 })]])
    const bytes = await packSessionFile(
      { name: 'Rain study', score: { tracks: [] }, made: [], takes: [take('uid-1')] },
      audio,
      new Date('2026-10-02T21:30:00Z'),
    )
    const entries = await unzip(bytes)
    expect([...entries.keys()]).toEqual(['session.json', 'audio/uid-1.wav'])
    expect(await manifestOf(bytes)).toEqual({
      format: SESSION_FILE_FORMAT,
      version: 1,
      name: 'Rain study',
      savedAt: '2026-10-02T21:30:00.000Z',
      score: { tracks: [] },
      made: [],
      takes: [{ ...take('uid-1'), file: 'audio/uid-1.wav' }],
    })
    expect(decodeWav(entries.get('audio/uid-1.wav')!.slice().buffer).channels[0]).toEqual(
      Float32Array.from([0.25, -0.5]),
    )
  })

  it('names a take whose audio it was not given, without a file for it', async () => {
    const bytes = await packSessionFile({ name: 'x', score: {}, made: [], takes: [take('gone')] }, new Map())
    expect([...(await unzip(bytes)).keys()]).toEqual(['session.json'])
    expect((await manifestOf(bytes)).takes).toEqual([take('gone')])
    expect((await readSessionFile(bytes)).audio('gone')).toBeNull()
  })

  it('carries the audio files of its sounds byte for byte, and says which sound each is', async () => {
    const bytes = await packSessionFile(
      {
        name: 'Rain study',
        score: { tracks: [] },
        made: [],
        takes: [take('uid-1')],
        files: [
          { sampleId: -1, uid: 'aa11', name: 'drums/kick.mp3', type: 'audio/mpeg', bytes: MP3 },
          // A Library sound's name has no extension: its type says what the file is.
          { sampleId: 7, uid: 'bb22', name: 'Rain', type: 'audio/x-wav', bytes: Uint8Array.from([82, 73, 70, 70]) },
        ],
      },
      new Map([['uid-1', wavBlob(tone(0.25), { bitDepth: 32 })]]),
      new Date('2026-10-02T21:30:00Z'),
    )
    const entries = await unzip(bytes)
    expect([...entries.keys()]).toEqual([
      'session.json',
      'audio/uid-1.wav',
      'audio/files/aa11.mp3',
      'audio/files/bb22.wav',
    ])
    // The file as it was: an MP3 is not made a WAV.
    expect(entries.get('audio/files/aa11.mp3')).toEqual(MP3)
    const manifest = await manifestOf(bytes)
    expect(manifest.version).toBe(1)
    expect(manifest.files).toEqual([
      { sampleId: -1, uid: 'aa11', name: 'drums/kick.mp3', type: 'audio/mpeg', file: 'audio/files/aa11.mp3' },
      { sampleId: 7, uid: 'bb22', name: 'Rain', type: 'audio/x-wav', file: 'audio/files/bb22.wav' },
    ])
  })

  it('puts the same audio in once when two sounds have it, and never where a take of that uid is', async () => {
    const wav = Uint8Array.from([82, 73, 70, 70])
    const bytes = await packSessionFile(
      {
        name: 'x',
        score: {},
        made: [],
        // A take that was once this very file, opened from a session file: it has the file's uid.
        takes: [take('aa11')],
        files: [
          { sampleId: -1, uid: 'aa11', name: 'kick.wav', type: 'audio/wav', bytes: wav },
          { sampleId: 7, uid: 'aa11', name: 'Kick', type: 'audio/wav', bytes: wav },
        ],
      },
      new Map([['aa11', wavBlob(tone(0.25), { bitDepth: 32 })]]),
    )
    const entries = await unzip(bytes)
    expect([...entries.keys()]).toEqual(['session.json', 'audio/aa11.wav', 'audio/files/aa11.wav'])
    expect(entries.get('audio/files/aa11.wav')).toEqual(wav)
    expect(((await manifestOf(bytes)).files as unknown[]).length).toBe(2)
    const file = await readSessionFile(bytes)
    expect(new Uint8Array(file.soundFile('aa11')!)).toEqual(wav)
    expect(decodeWav(file.audio('aa11')!).channels[0]).toEqual(Float32Array.from([0.25]))
  })

  it('writes a session with no audio files as it did before it carried any', async () => {
    const at = new Date('2026-10-02T21:30:00Z')
    const session = { name: 'x', score: {}, made: [], takes: [take('gone')] }
    const before = await packSessionFile(session, new Map(), at)
    expect(await packSessionFile({ ...session, files: [] }, new Map(), at)).toEqual(before)
    expect('files' in (await manifestOf(before))).toBe(false)
  })
})

describe('reading a session file', () => {
  it('gives back the session and each take’s audio by its uid', async () => {
    const wav = encodeWav(tone(0.5, 0.25), { bitDepth: 32 })
    const bytes = await packSessionFile(
      { name: 'Rain study', score: { tracks: [] }, made: [{ sampleId: 1 }], takes: [take('uid-1')] },
      new Map([['uid-1', new Blob([wav])]]),
      new Date('2026-10-02T21:30:00Z'),
    )
    const file = await readSessionFile(bytes)
    expect(file).toMatchObject({
      name: 'Rain study',
      savedAt: '2026-10-02T21:30:00.000Z',
      score: { tracks: [] },
      made: [{ sampleId: 1 }],
    })
    expect(file.takes).toEqual([{ ...take('uid-1'), file: 'audio/uid-1.wav' }])
    expect(new Uint8Array(file.audio('uid-1')!)).toEqual(new Uint8Array(wav))
    expect(file.audio('another')).toBeNull()
  })

  it('finds a take’s audio where the file says it is, or where this app puts it', async () => {
    const wav = new Uint8Array(encodeWav(tone(0.5), { bitDepth: 32 }))
    const manifest = {
      format: SESSION_FILE_FORMAT,
      version: 1,
      score: {},
      takes: [{ ...take('a'), file: 'recordings/first.wav' }, take('b')],
    }
    const bytes = new Uint8Array(
      await zipFiles([
        { name: 'session.json', bytes: new TextEncoder().encode(JSON.stringify(manifest)) },
        { name: 'recordings/first.wav', bytes: wav },
        { name: 'audio/b.wav', bytes: wav },
      ]).arrayBuffer(),
    )
    const file = await readSessionFile(bytes)
    expect(new Uint8Array(file.audio('a')!)).toEqual(wav)
    expect(new Uint8Array(file.audio('b')!)).toEqual(wav)
    expect(file).toMatchObject({ name: '', savedAt: '', made: [] })
  })

  it('reads a session that came wrapped in a zip, as a page inside another page hands it over', async () => {
    const wav = encodeWav(tone(0.5, 0.25), { bitDepth: 32 })
    const session = await packSessionFile(
      { name: 'Rain study', score: { tracks: [] }, made: [], takes: [take('uid-1')] },
      new Map([['uid-1', new Blob([wav])]]),
    )
    const wrap = async (entries: { name: string; bytes: Uint8Array }[]) =>
      new Uint8Array(await zipFiles(entries).arrayBuffer())

    const file = await readSessionFile(await wrap([{ name: 'Untitled.ambient', bytes: session }]))
    expect(file).toMatchObject({ name: 'Rain study', score: { tracks: [] } })
    expect(new Uint8Array(file.audio('uid-1')!)).toEqual(new Uint8Array(wav))

    // The wrap and the session in it share one limit: what the wrap unpacks to counts against the session's.
    const wrapped = await wrap([{ name: 'Untitled.ambient', bytes: session }])
    const inside = [...(await unzip(session)).values()].reduce((sum, entry) => sum + entry.length, 0)
    expect((await readSessionFile(wrapped, { most: session.length + inside })).name).toBe('Rain study')
    await expect(readSessionFile(wrapped, { most: session.length + inside - 1 })).rejects.toThrow(/more than can be opened here/)
    // Unwrapped, the same session opens within what it unpacks to by itself.
    expect((await readSessionFile(session, { most: inside })).name).toBe('Rain study')

    // One wrapping, not any number: what is in it has to be the session itself.
    const twice = await wrap([{ name: 'Untitled.ambient', bytes: await wrap([{ name: 'Untitled.ambient', bytes: session }]) }])
    await expect(readSessionFile(twice)).rejects.toThrow(/^This file is not an Ambient Town session\./)
    // Two sessions in one zip: which is meant is the person's to say.
    const two = await wrap([
      { name: 'One.ambient', bytes: session },
      { name: 'Two.ambient', bytes: session },
    ])
    await expect(readSessionFile(two)).rejects.toThrow('This zip holds more than one session. Unzip it and open the one you want.')
    // A session's own entries win over anything else that is in it.
    const direct = await wrap([
      { name: 'session.json', bytes: new TextEncoder().encode(JSON.stringify({ format: SESSION_FILE_FORMAT, version: 1, name: 'Outer', score: {} })) },
      { name: 'Inner.ambient', bytes: session },
    ])
    expect((await readSessionFile(direct)).name).toBe('Outer')
  })

  it('reads a session a Mac zipped, past the hidden file the Mac puts beside it', async () => {
    const session = await packSessionFile({ name: 'Rain study', score: { tracks: [] }, made: [], takes: [] }, new Map())
    // What Compress in the Finder makes of `Rain study.ambient`: the file, and a hidden one of its name that holds no session.
    const zipped = new Uint8Array(
      await zipFiles([
        { name: 'Rain study.ambient', bytes: session },
        { name: '__MACOSX/._Rain study.ambient', bytes: Uint8Array.from([0, 5, 22, 7, 0, 2, 0, 0]) },
      ]).arrayBuffer(),
    )
    expect(await readSessionFile(zipped)).toMatchObject({ name: 'Rain study', score: { tracks: [] } })
    // The hidden one alone is no session.
    const hidden = new Uint8Array(
      await zipFiles([{ name: '__MACOSX/._Rain study.ambient', bytes: Uint8Array.from([0, 5, 22, 7]) }]).arrayBuffer(),
    )
    await expect(readSessionFile(hidden)).rejects.toThrow(/^This file is not an Ambient Town session\./)
  })

  it('gives back each carried audio file by its uid, with what the file says of it', async () => {
    const files = [
      { sampleId: -1, uid: 'aa11', name: 'drums/kick.mp3', type: 'audio/mpeg', bytes: MP3 },
      { sampleId: 7, uid: 'bb22', name: 'Rain', type: 'audio/wav', bytes: Uint8Array.from([82, 73, 70, 70]) },
    ]
    const bytes = await packSessionFile({ name: 'Rain study', score: { tracks: [] }, made: [], takes: [], files }, new Map())
    const file = await readSessionFile(bytes)
    expect(file.files).toEqual([
      { sampleId: -1, uid: 'aa11', name: 'drums/kick.mp3', type: 'audio/mpeg', file: 'audio/files/aa11.mp3' },
      { sampleId: 7, uid: 'bb22', name: 'Rain', type: 'audio/wav', file: 'audio/files/bb22.wav' },
    ])
    expect(file.files.every(isSavedSoundFile)).toBe(true)
    expect(new Uint8Array(file.soundFile('aa11')!)).toEqual(MP3)
    expect(new Uint8Array(file.soundFile('bb22')!)).toEqual(Uint8Array.from([82, 73, 70, 70]))
    expect(file.soundFile('another')).toBeNull()
    // A take is not looked for among them, nor one of them among the takes.
    expect(file.audio('aa11')).toBeNull()

    // Handed over inside a zip, the session has them all the same.
    const wrapped = new Uint8Array(await zipFiles([{ name: 'Rain study.ambient', bytes }]).arrayBuffer())
    expect(new Uint8Array((await readSessionFile(wrapped)).soundFile('aa11')!)).toEqual(MP3)
  })

  it('reads a file written before audio files were carried as it always did', async () => {
    const wav = new Uint8Array(encodeWav(tone(0.5), { bitDepth: 32 }))
    // What the app wrote then: no `files` in the session.
    const manifest = {
      format: SESSION_FILE_FORMAT,
      version: 1,
      name: 'Rain study',
      savedAt: '2026-10-02T21:30:00.000Z',
      score: { tracks: [] },
      made: [],
      takes: [{ ...take('uid-1'), file: 'audio/uid-1.wav' }],
    }
    const bytes = new Uint8Array(
      await zipFiles([
        { name: 'session.json', bytes: new TextEncoder().encode(JSON.stringify(manifest)) },
        { name: 'audio/uid-1.wav', bytes: wav },
      ]).arrayBuffer(),
    )
    const file = await readSessionFile(bytes)
    expect(file).toMatchObject({ name: 'Rain study', score: { tracks: [] }, made: [], takes: manifest.takes })
    expect(new Uint8Array(file.audio('uid-1')!)).toEqual(wav)
    expect(file.files).toEqual([])
    expect(file.soundFile('uid-1')).toBeNull()
  })

  it('passes over what it does not know in the list of audio files', async () => {
    const session = { format: SESSION_FILE_FORMAT, version: 1, score: {} }
    for (const files of ['audio/files', 7, { uid: 'aa11', file: 'session.json' }, null]) {
      const file = await readSessionFile(await fileOf({ ...session, files }))
      expect(file.files).toEqual([])
      expect(file.soundFile('aa11')).toBeNull()
    }
    // Entries that are not what this app writes are handed on as they are, and find no audio.
    const garbled = ['aa11', null, 7, { uid: 7, file: 'session.json' }, { uid: 'aa11' }, { uid: 'bb22', file: 'audio/files/gone.mp3' }]
    const file = await readSessionFile(await fileOf({ ...session, files: garbled }))
    expect(file.files).toEqual(garbled)
    expect(file.files.some(isSavedSoundFile)).toBe(false)
    expect(file.soundFile('aa11')).toBeNull()
    expect(file.soundFile('bb22')).toBeNull()
  })

  it('says what is wrong with a file that is not a session', async () => {
    const notOne = /^This file is not an Ambient Town session\./
    await expect(readSessionFile(new TextEncoder().encode('RIFF....WAVE, some other file'))).rejects.toThrow(notOne)
    await expect(readSessionFile(new Uint8Array())).rejects.toBeInstanceOf(SessionFileError)
    // A zip of something else.
    const zip = new Uint8Array(await zipFiles([{ name: 'piece.wav', bytes: new Uint8Array(4) }]).arrayBuffer())
    await expect(readSessionFile(zip)).rejects.toThrow(notOne)
    await expect(readSessionFile(await fileOf({ format: 'another-app', version: 1 }))).rejects.toThrow(notOne)
    await expect(readSessionFile(await fileOf([1, 2]))).rejects.toThrow(notOne)
  })

  it('says a file from a newer version of the app needs the app updated', async () => {
    await expect(readSessionFile(await fileOf({ format: SESSION_FILE_FORMAT, version: 2, score: {} }))).rejects.toThrow(
      /saved by a newer version of the app/,
    )
  })

  it('says a file whose session cannot be read is damaged', async () => {
    const bytes = new Uint8Array(
      await zipFiles([{ name: 'session.json', bytes: new TextEncoder().encode('{"format":') }]).arrayBuffer(),
    )
    await expect(readSessionFile(bytes)).rejects.toThrow(/is damaged/)
  })
})

describe('a session with a take, through a file', () => {
  it('comes back sample for sample in a browser that never recorded it, beside that browser’s own takes', async () => {
    // One machine records a take, paints with it and saves the session to a file.
    const theirs = memoryTakeShelf([{ number: 1, audio: tone(0.25, -0.5, 0.125) }], 'theirs')
    const made = new MadeLibrary()
    const serialized = withATake().serialize()
    const bundle = takesForFile()
    const kept = await keepTakes(bundle.server, theirs.shelf, takesIn(parseScore(serialized), made))
    expect(kept.map((entry) => entry.uid)).toEqual(['theirs-1'])
    const bytes = await packSessionFile({ name: 'With a take', ...packSession(serialized, made, kept) }, bundle.audio)

    // Saved again, the audio goes into the file again: a file has all of it every time.
    const again = takesForFile()
    await keepTakes(again.server, theirs.shelf, [TAKE])
    expect([...again.audio.keys()]).toEqual(['theirs-1'])

    // Another machine has a Take 1 of its own.
    const mine = memoryTakeShelf([{ number: 1, audio: tone(0.9) }], 'mine')
    const file = await readSessionFile(bytes)
    const moved = await fetchTakes(takesFromFile(file), mine.shelf, file.takes, takesNamedBy(file))
    const theirTake = takeSampleId(2)
    expect([...moved]).toEqual([[TAKE, theirTake]])
    expect(mine.audio.get(theirTake)?.channels[0]).toEqual(Float32Array.from([0.25, -0.5, 0.125]))
    expect(mine.summaries.get(theirTake)).toMatchObject({ name: 'Take 1', uid: 'theirs-1', sampleRate: 48_000 })
    expect(mine.audio.get(TAKE)?.channels[0]).toEqual(Float32Array.from([0.9]))

    const opened = new Arrangement(unpackSession(file, new MadeLibrary(), moved))
    expect(opened.strokes.map((entry) => [entry.sampleId, entry.url])).toEqual([[theirTake, takeUrl(theirTake)]])

    // Opened where it was saved, the take is the one already there.
    const home = await fetchTakes(takesFromFile(file), theirs.shelf, file.takes, takesNamedBy(file))
    expect([...home]).toEqual([[TAKE, TAKE]])
  })

  it('opens with the take silent, under a number of its own, when the file does not carry its audio', async () => {
    const serialized = withATake().serialize()
    const bytes = await packSessionFile(
      { name: 'Lost', ...packSession(serialized, new MadeLibrary(), [take('lost')]) },
      new Map(),
    )
    const mine = memoryTakeShelf([{ number: 1, audio: tone(0.9) }], 'mine')
    const file = await readSessionFile(bytes)
    const moved = await fetchTakes(takesFromFile(file), mine.shelf, file.takes, takesNamedBy(file))
    // Not this browser's Take 1: a number with nothing behind it.
    expect([...moved]).toEqual([[TAKE, takeSampleId(2)]])
    expect(mine.audio.has(takeSampleId(2))).toBe(false)
  })
})
