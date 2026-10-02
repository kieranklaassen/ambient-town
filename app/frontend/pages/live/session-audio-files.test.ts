// The audio files a session file carries: which sounds they are, how each is
// read to go in, and how each becomes a take where the file is opened.

import { createHash } from 'node:crypto'

import { afterEach, describe, expect, it, vi } from 'vitest'

import { decodeWav, encodeWav, parseScore, readWavInfo, type PlanarAudio } from '@kieranklaassen/live-mix'

import { brushLaneId, brushTrackName, brushTrimId } from '@/audio/arrangement-score'
import { UnreadableAudio } from '@/audio/audio-file'
import { FACTORY_SAMPLE_ID_BASE } from '@/audio/factory-sounds'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'
import { takeSampleId, takeUrl } from '@/audio/takes'
import { memoryTakeShelf, tone } from '@/test/take-shelf'
import { tinyAiff } from '@/test/tiny-aiff'

import { Arrangement } from './arrangement'
import { MadeLibrary } from './made-library'
import { fetchTakes, packSession, takesNamedBy, unpackSession } from './saved-sessions'
import {
  adoptSoundFiles,
  decodeSoundFile,
  isFileSampleId,
  isSavedSoundFile,
  readSoundFiles,
  soundFileExtension,
  soundFileType,
  soundFileUid,
  soundFilesIn,
  type SavedSoundFile,
} from './session-audio-files'
import { createSampleRegion, type SampleRegion } from './timeline-model'

afterEach(() => {
  vi.unstubAllGlobals()
})

const LOCAL = -1
const LIBRARY = 7
const MADE = MADE_SAMPLE_ID_BASE
const RAIN_URL = '/rails/active_storage/blobs/redirect/abc/rain.mp3'

function stroke(id: string, sampleId: number, name: string, url: string): SampleRegion {
  return { ...createSampleRegion({ sampleId, name, url, startSec: 2, sourceDurationSec: 4 }), id }
}

const kick = (id = 'kick') => stroke(id, LOCAL, 'drums/kick.wav', 'blob:kick')
const rain = (id = 'rain') => stroke(id, LIBRARY, 'Rain', RAIN_URL)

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

const entry = (sampleId: number, uid: string, name = 'Rain'): SavedSoundFile => ({
  sampleId,
  uid,
  name,
  file: `audio/files/${uid}.mp3`,
  type: 'audio/mpeg',
})

describe('which sounds are audio files', () => {
  it('are the Local and the Library ones, and no factory sound, made sound or take', () => {
    expect([-1, -40, 1, 7, FACTORY_SAMPLE_ID_BASE - 1].every(isFileSampleId)).toBe(true)
    expect([0, 0.5, FACTORY_SAMPLE_ID_BASE, MADE, takeSampleId(1), Number.NaN].some(isFileSampleId)).toBe(false)
  })

  it('are carried for the sounds a stroke uses, and the ones a made sound in use is made from', () => {
    const made = new MadeLibrary()
    made.saveSound(madeFrom(MADE, -3))
    made.saveSound(madeFrom(MADE + 1, 12))
    const arrangement = new Arrangement()
    arrangement.commit(
      [
        kick(),
        rain(),
        stroke('gone', 9, 'Wind', '/wind.wav'),
        stroke('factory', FACTORY_SAMPLE_ID_BASE + 1, 'Bowl', 'factory:bowl'),
        stroke('take', takeSampleId(1), 'Take 1', takeUrl(takeSampleId(1))),
        stroke('made', MADE, 'Shimmer', madeSoundUrl(MADE)),
      ],
      'Paint',
    )
    // The last stroke of a sound is taken off: its strip stays, and nothing plays it.
    arrangement.commit(
      arrangement.strokes.filter((region) => region.id !== 'gone'),
      'Delete',
    )
    expect(soundFilesIn(parseScore(arrangement.serialize()), made)).toEqual([
      // A Local sound's address is not in the score: it is only good until the page closes.
      { sampleId: LOCAL, name: 'drums/kick.wav', url: '' },
      { sampleId: LIBRARY, name: 'Rain', url: RAIN_URL },
      // What the made sound on the field is made from; the other made sound is not in use.
      { sampleId: -3, name: null, url: '' },
    ])
  })
})

describe('what is said of a carried file', () => {
  it('is a uid that is a hash of its bytes, the same for the same audio', async () => {
    const bytes = bytesOf(1, 2, 3, 4)
    const uid = await soundFileUid(bytes)
    expect(uid).toBe(createHash('sha256').update(bytes).digest('hex').slice(0, 32))
    expect(await soundFileUid(bytesOf(1, 2, 3, 4))).toBe(uid)
    expect(await soundFileUid(bytesOf(1, 2, 3, 5))).not.toBe(uid)
  })

  it('is still a uid of the bytes on a page that is handed no hash', async () => {
    vi.stubGlobal('crypto', {})
    const uid = await soundFileUid(bytesOf(1, 2, 3, 4))
    expect(uid).toBe('crc-b63cfbcd-4')
    expect(await soundFileUid(bytesOf(1, 2, 3, 4))).toBe(uid)
    expect(await soundFileUid(bytesOf(1, 2, 3, 5))).not.toBe(uid)
  })

  it('is the media type it was served as, or what its name says when that says nothing', () => {
    expect(soundFileType('Rain', 'audio/mpeg')).toBe('audio/mpeg')
    expect(soundFileType('rain.flac', 'Audio/X-WAV; charset=binary')).toBe('audio/x-wav')
    expect(soundFileType('drums/kick.WAV', '')).toBe('audio/wav')
    expect(soundFileType('rain.m4a', 'application/octet-stream')).toBe('audio/mp4')
    expect(soundFileType('rain.caf', '')).toBe('audio/caf')
    expect(soundFileType('rain.aifc', '')).toBe('audio/aiff')
    expect(soundFileType('rain.opus', '')).toBe('audio/opus')
    expect(soundFileType('Rain', '')).toBe('')
    expect(soundFileType('notes.txt', 'application/octet-stream')).toBe('application/octet-stream')
  })

  it('ends in its name’s extension, else the one its type goes by', () => {
    expect(soundFileExtension({ name: 'drums/kick.WAV', type: '' })).toBe('wav')
    expect(soundFileExtension({ name: 'rain.aiff', type: 'audio/mpeg' })).toBe('aiff')
    // A file is carried under the ending it came with, so it opens as the kind it is.
    for (const ending of ['aifc', 'caf', 'opus', 'oga', 'weba', 'flac', 'aac']) {
      expect(soundFileExtension({ name: `rain.${ending}`, type: '' })).toBe(ending)
    }
    expect(soundFileExtension({ name: 'Rain', type: 'audio/x-caf' })).toBe('caf')
    expect(soundFileExtension({ name: 'Rain', type: 'audio/ogg; codecs=opus' })).toBe('ogg')
    expect(soundFileExtension({ name: 'Rain', type: 'audio/mpeg' })).toBe('mp3')
    expect(soundFileExtension({ name: 'Rain v1.2', type: 'audio/x-m4a' })).toBe('m4a')
    expect(soundFileExtension({ name: 'Rain', type: 'audio/x-wav' })).toBe('wav')
    expect(soundFileExtension({ name: 'Rain', type: '' })).toBe('bin')
  })

  it('is read back only when every part of it is there', () => {
    expect(isSavedSoundFile(entry(LOCAL, 'abc'))).toBe(true)
    const { file: _file, ...noFile } = entry(LOCAL, 'abc')
    for (const garbled of [null, 'abc', [], noFile, entry(LOCAL, ''), entry(MADE, 'abc'), entry(takeSampleId(1), 'abc')]) {
      expect(isSavedSoundFile(garbled)).toBe(false)
    }
    expect(isSavedSoundFile({ ...entry(LIBRARY, 'abc'), sampleId: '7' })).toBe(false)
  })
})

describe('reading the audio files for a session file', () => {
  const sounds = [
    { sampleId: LOCAL, name: 'drums/kick.wav', url: '' },
    { sampleId: LIBRARY, name: 'Rain', url: RAIN_URL },
  ]

  it('takes each as it is, from where it is listed now or else where the score says', async () => {
    const asked: string[] = []
    const files = await readSoundFiles(sounds, {
      listed: (sampleId) => (sampleId === LOCAL ? { name: 'kick.wav', url: 'blob:kick' } : null),
      fetch: async (url) => {
        asked.push(url)
        return url === 'blob:kick'
          ? { bytes: bytesOf(9, 8, 7).buffer, type: '' }
          : { bytes: bytesOf(1, 2, 3, 4).buffer, type: 'audio/mpeg' }
      },
    })
    expect(asked).toEqual(['blob:kick', RAIN_URL])
    expect(files).toEqual([
      { sampleId: LOCAL, uid: await soundFileUid(bytesOf(9, 8, 7)), name: 'drums/kick.wav', type: 'audio/wav', bytes: bytesOf(9, 8, 7) },
      { sampleId: LIBRARY, uid: await soundFileUid(bytesOf(1, 2, 3, 4)), name: 'Rain', type: 'audio/mpeg', bytes: bytesOf(1, 2, 3, 4) },
    ])
  })

  it('goes by the name the browser lists a sound under when the score has none for it', async () => {
    const files = await readSoundFiles([{ sampleId: -3, name: null, url: '' }, { sampleId: 12, name: null, url: '/wind.wav' }], {
      listed: (sampleId) => (sampleId === -3 ? { name: 'hat.mp3', url: 'blob:hat' } : null),
      fetch: async () => ({ bytes: bytesOf(5).buffer, type: '' }),
    })
    expect(files.map((file) => [file.name, file.type])).toEqual([
      ['hat.mp3', 'audio/mpeg'],
      ['Sample 12', ''],
    ])
  })

  it('leaves out a sound with no address, one that cannot be fetched, an empty one and one from elsewhere', async () => {
    const asked: string[] = []
    const files = await readSoundFiles(
      [
        ...sounds,
        { sampleId: 8, name: 'Empty', url: '/empty.wav' },
        { sampleId: 9, name: 'Elsewhere', url: 'https://elsewhere.example/secret.wav' },
        { sampleId: 10, name: 'Wind', url: '/wind.wav' },
      ],
      {
        // The folder was not opened again after a reload: the Local sound is listed nowhere.
        listed: () => null,
        fetch: async (url) => {
          asked.push(url)
          if (url === RAIN_URL) throw new Error('Sound fetch failed (404)')
          return { bytes: url === '/empty.wav' ? new ArrayBuffer(0) : bytesOf(4, 4).buffer, type: 'audio/wav' }
        },
      },
    )
    expect(asked).toEqual([RAIN_URL, '/empty.wav', '/wind.wav'])
    expect(files.map((file) => file.sampleId)).toEqual([10])
  })
})

describe('decoding a carried file', () => {
  /** An audio context that decodes anything to one sample, and says what it was handed. */
  function fakeContext() {
    const handed: ArrayBuffer[] = []
    const context = {
      decodeAudioData: async (bytes: ArrayBuffer) => {
        handed.push(bytes)
        return { numberOfChannels: 1, sampleRate: 44_100, getChannelData: () => Float32Array.from([0.5]) }
      },
    } as unknown as BaseAudioContext
    return { context, handed }
  }

  it('reads a plain WAV sample for sample at its own rate, with no audio context', async () => {
    const audio: PlanarAudio = { sampleRate: 44_100, channels: [Float32Array.from([0.25, -0.5]), Float32Array.from([0.5, 0])] }
    expect(await decodeSoundFile(encodeWav(audio, { bitDepth: 32 }))).toEqual(audio)
    const whole = await decodeSoundFile(encodeWav(audio, { bitDepth: 16 }))
    expect(whole.sampleRate).toBe(44_100)
    expect(whole.channels[0][1]).toBeCloseTo(-0.5, 4)
  })

  it('hands anything else to the browser’s decoder, as a copy', async () => {
    const { context, handed } = fakeContext()
    const mp3 = bytesOf(0x49, 0x44, 0x33, 4).buffer
    expect(await decodeSoundFile(mp3, context)).toEqual({ sampleRate: 44_100, channels: [Float32Array.from([0.5])] })
    expect(new Uint8Array(handed[0])).toEqual(new Uint8Array(mp3))
    expect(handed[0]).not.toBe(mp3)
  })

  it('does not read a WAV of a kind it would read wrongly by itself', async () => {
    // 32-bit whole numbers: the header says so, and only the browser's decoder knows them.
    const wav = encodeWav(tone(0.25, -0.5), { bitDepth: 32 })
    new DataView(wav).setUint16(20, 1, true)
    const { context, handed } = fakeContext()
    expect((await decodeSoundFile(wav, context)).channels[0]).toEqual(Float32Array.from([0.5]))
    expect(handed).toHaveLength(1)
  })

  it('hands an AIFF over as the WAV the decoder reads, since no browser reads AIFF', async () => {
    const { context, handed } = fakeContext()
    await decodeSoundFile(tinyAiff(), context)
    expect(readWavInfo(handed[0])).toMatchObject({ sampleRate: 44_100, channelCount: 1, bitDepth: 16 })
    expect([...decodeWav(handed[0]).channels[0]].map((value) => Math.round(value * 100) / 100)).toEqual([0.5, -0.5])
  })

  it('says why a file the decoder refuses cannot be read', async () => {
    const context = { decodeAudioData: async () => Promise.reject(new Error('EncodingError')) } as unknown as BaseAudioContext
    // A tag and nothing after it.
    const refused = decodeSoundFile(bytesOf(0x49, 0x44, 0x33, 4, 0, 0, 0, 0, 0, 0).buffer, context)
    await expect(refused).rejects.toBeInstanceOf(UnreadableAudio)
    await expect(refused).rejects.toThrow('This MP3 file is damaged or cut short.')
  })

  it('says so where there is nothing to decode with', async () => {
    await expect(decodeSoundFile(bytesOf(0x49, 0x44, 0x33).buffer)).rejects.toThrow(/cannot decode audio files/)
  })
})

describe('bringing carried files in as takes', () => {
  const MP3 = bytesOf(64, 128, 32)

  /** A Local and a Library sound on the field, a marker called by a small number, and a file for each sound. */
  function carried() {
    const arrangement = new Arrangement()
    arrangement.commit([kick(), rain(), rain('rain-2')], 'Paint')
    arrangement.setMarkers([{ id: 'm', sec: 4, name: '7' }], 'Marker')
    return fileOf(arrangement, [entry(LOCAL, 'kick-uid', 'drums/kick.wav'), entry(LIBRARY, 'rain-uid')], {
      'kick-uid': bytesOf(16, 8),
      'rain-uid': MP3,
    })
  }

  it('keeps each as a take under its uid, and moves the sound and its strokes to it', async () => {
    const file = carried()
    // This browser has a Take 1 of its own.
    const mine = memoryTakeShelf([{ number: 1, audio: tone(0.9) }], 'mine')
    const brought = await adoptSoundFiles(file, mine.shelf, decodeBytes, new Map(), 5_000)
    const [kickTake, rainTake] = [takeSampleId(2), takeSampleId(3)]
    expect(mine.summaries.get(kickTake)).toEqual({
      id: kickTake,
      uid: 'kick-uid',
      name: 'drums/kick.wav',
      durationSec: 2 / 48_000,
      channelCount: 1,
      sampleRate: 48_000,
      createdAt: 5_000,
    })
    expect(mine.audio.get(kickTake)?.channels[0]).toEqual(Float32Array.from([16 / 256, 8 / 256]))
    expect(mine.summaries.get(rainTake)).toMatchObject({ uid: 'rain-uid', name: 'Rain' })
    expect(mine.audio.get(rainTake)?.channels[0]).toEqual(Float32Array.from([0.25, 0.5, 0.125]))
    expect(mine.audio.get(takeSampleId(1))?.channels[0]).toEqual(Float32Array.from([0.9]))

    const opened = new Arrangement(unpackSession(brought, new MadeLibrary(), brought.moved))
    expect(opened.strokes.map((region) => [region.id, region.sampleId, region.url, region.name])).toEqual([
      ['kick', kickTake, takeUrl(kickTake), 'drums/kick.wav'],
      ['rain', rainTake, takeUrl(rainTake), 'Rain'],
      ['rain-2', rainTake, takeUrl(rainTake), 'Rain'],
    ])
    // Nothing says the sound is a file of the local folder any more.
    expect(opened.snapshot.sounds.map((sound) => [sound.sampleId, sound.local, sound.url])).toEqual([
      [kickTake, false, takeUrl(kickTake)],
      [rainTake, false, takeUrl(rainTake)],
    ])
    const score = opened.document.score
    expect(score.sources.map((source) => source.id)).toEqual([String(kickTake), String(rainTake)])
    expect(score.sources.every((source) => source.meta?.local === undefined)).toBe(true)
    // Each sound's track, trim and level lane went with it.
    expect(score.tracks.map((track) => track.id).filter((id) => id.startsWith('brush-'))).toEqual([
      brushTrackName(kickTake),
      brushTrackName(rainTake),
    ])
    expect(score.lanes.map((lane) => [lane.id, lane.target])).toEqual([
      [brushLaneId(kickTake), { kind: 'device', device: brushTrimId(kickTake), param: 'gainDb' }],
      [brushLaneId(rainTake), { kind: 'device', device: brushTrimId(rainTake), param: 'gainDb' }],
    ])
    // A marker that happens to be called by the Library sound's number keeps its name.
    expect(opened.snapshot.markers.map((marker) => marker.name)).toEqual(['7'])
  })

  it('uses the take that is already here when the same file is opened again', async () => {
    const mine = memoryTakeShelf([], 'mine')
    let decodes = 0
    const decode = async (bytes: ArrayBuffer) => {
      decodes += 1
      return decodeBytes(bytes)
    }
    const first = await adoptSoundFiles(carried(), mine.shelf, decode)
    const second = await adoptSoundFiles(carried(), mine.shelf, decode)
    expect(decodes).toBe(2)
    expect([...mine.summaries.keys()]).toEqual([takeSampleId(1), takeSampleId(2)])
    expect([...second.moved]).toEqual([...first.moved])
    const opened = new Arrangement(unpackSession(second, new MadeLibrary(), second.moved))
    expect(opened.strokes.map((region) => region.sampleId)).toEqual([takeSampleId(1), takeSampleId(2), takeSampleId(2)])
  })

  it('leaves a sound as it was saved when its file cannot be decoded, is missing, or is not said rightly', async () => {
    const arrangement = new Arrangement()
    arrangement.commit([kick(), rain(), stroke('wind', 9, 'Wind', '/wind.wav'), stroke('hum', 10, 'Hum', '/hum.wav')], 'Paint')
    const file = fileOf(
      arrangement,
      [
        entry(LOCAL, 'kick-uid', 'drums/kick.wav'),
        // The file has no such entry.
        entry(LIBRARY, 'not-there'),
        // Not what this app writes.
        { sampleId: 9, name: 'Wind' },
        'wind',
        null,
        entry(10, 'hum-uid', 'Hum'),
        // A sound the session does not name, and a second say on one it does.
        entry(55, 'hum-uid', 'Stray'),
        entry(10, 'hum-uid', 'Hum again'),
      ],
      { 'kick-uid': bytesOf(1), 'hum-uid': bytesOf(32, 16) },
    )
    const mine = memoryTakeShelf([], 'mine')
    const decode = async (bytes: ArrayBuffer) => {
      if (bytes.byteLength === 1) throw new Error('Unable to decode audio data')
      return decodeBytes(bytes)
    }
    const brought = await adoptSoundFiles(file, mine.shelf, decode)
    const hum = takeSampleId(1)
    expect([...mine.summaries.values()].map((take) => [take.id, take.uid, take.name])).toEqual([[hum, 'hum-uid', 'Hum']])
    const opened = new Arrangement(unpackSession(brought, new MadeLibrary(), brought.moved))
    expect(opened.strokes.map((region) => [region.id, region.sampleId, region.url])).toEqual([
      ['kick', LOCAL, ''],
      ['rain', LIBRARY, RAIN_URL],
      ['wind', 9, '/wind.wav'],
      ['hum', hum, takeUrl(hum)],
    ])
    expect(opened.snapshot.sounds[0]).toMatchObject({ sampleId: LOCAL, local: true })
  })

  it('opens a session with nothing carried as it is', async () => {
    const arrangement = new Arrangement()
    arrangement.commit([kick(), rain()], 'Paint')
    const file = fileOf(arrangement, [])
    const moved = new Map([[takeSampleId(4), takeSampleId(1)]])
    const brought = await adoptSoundFiles(file, memoryTakeShelf().shelf, decodeBytes, moved)
    expect(brought.score).toBe(file.score)
    expect(brought.made).toBe(file.made)
    expect([...brought.moved]).toEqual([...moved])
  })

  it('keeps two sounds with the same audio as two, each time the file is opened', async () => {
    const arrangement = new Arrangement()
    arrangement.commit([kick(), rain()], 'Paint')
    // The same file, once from the folder and once uploaded: one uid.
    const file = () =>
      fileOf(arrangement, [entry(LOCAL, 'same', 'drums/kick.wav'), entry(LIBRARY, 'same')], { same: bytesOf(64) })
    const mine = memoryTakeShelf([], 'mine')
    const first = await adoptSoundFiles(file(), mine.shelf, decodeBytes)
    expect([...mine.summaries.values()].map((take) => [take.id, take.uid])).toEqual([
      [takeSampleId(1), 'same'],
      [takeSampleId(2), 'same-2'],
    ])
    const opened = new Arrangement(unpackSession(first, new MadeLibrary(), first.moved))
    expect(opened.strokes.map((region) => region.sampleId)).toEqual([takeSampleId(1), takeSampleId(2)])

    const second = await adoptSoundFiles(file(), mine.shelf, decodeBytes)
    expect(mine.summaries.size).toBe(2)
    expect([...second.moved]).toEqual([...first.moved])
  })

  it('goes beside the session’s recorded takes, whatever their numbers were where it was saved', async () => {
    // Where it was saved the session had a Take 2, and a Local sound that was once this very take's audio.
    const TAKE = takeSampleId(2)
    const arrangement = new Arrangement()
    arrangement.commit([stroke('take', TAKE, 'Take 2', takeUrl(TAKE)), kick()], 'Paint')
    const saved = packSession(arrangement.serialize(), new MadeLibrary(), [
      { sampleId: TAKE, uid: 'same', name: 'Take 2', durationSec: 1, channelCount: 1, sampleRate: 48_000, createdAt: 1 },
    ])
    const wav = encodeWav(tone(0.25), { bitDepth: 32 })
    const file = {
      ...saved,
      files: [entry(LOCAL, 'same', 'drums/kick.wav')],
      soundFile: () => bytesOf(64).slice().buffer,
    }
    // Here the take lands on number 1, and the carried file on number 2: the number the take had there.
    const mine = memoryTakeShelf([], 'mine')
    const moved = await fetchTakes({ takeAudio: async () => wav }, mine.shelf, file.takes, takesNamedBy(file))
    expect([...moved]).toEqual([[TAKE, takeSampleId(1)]])
    const brought = await adoptSoundFiles(file, mine.shelf, decodeBytes, moved)
    expect([...mine.summaries.values()].map((take) => [take.id, take.uid])).toEqual([
      [takeSampleId(1), 'same'],
      [takeSampleId(2), 'same-2'],
    ])
    const opened = new Arrangement(unpackSession(brought, new MadeLibrary(), brought.moved))
    expect(opened.strokes.map((region) => [region.id, region.sampleId, region.url])).toEqual([
      ['take', takeSampleId(1), takeUrl(takeSampleId(1))],
      ['kick', takeSampleId(2), takeUrl(takeSampleId(2))],
    ])
  })

  it('has a made sound that was made from a carried file made from the take', async () => {
    const theirs = new MadeLibrary()
    theirs.saveSound(madeFrom(MADE, -3))
    const arrangement = new Arrangement()
    arrangement.commit([stroke('made', MADE, 'Shimmer', madeSoundUrl(MADE))], 'Paint')
    const file = fileOf(arrangement, [entry(-3, 'hat-uid', 'hat.mp3')], { 'hat-uid': bytesOf(64) }, theirs)
    const mine = memoryTakeShelf([], 'mine')
    const made = new MadeLibrary()
    const brought = await adoptSoundFiles(file, mine.shelf, decodeBytes)
    const opened = new Arrangement(unpackSession(brought, made, brought.moved))
    expect(mine.summaries.get(takeSampleId(1))).toMatchObject({ uid: 'hat-uid', name: 'hat.mp3' })
    expect(made.sound(MADE)?.source).toBe(takeSampleId(1))
    expect(opened.strokes.map((region) => region.sampleId)).toEqual([MADE])
  })
})
