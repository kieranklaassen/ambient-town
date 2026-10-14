import { describe, expect, it } from 'vitest'

import type { SoundAnalysis } from '@kieranklaassen/live-mix'

import { PRESETS } from '@/audio/factory'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { SOUND_FAMILIES, soundFamily } from '@/audio/families'
import type { LiveEngine, LoadedSample } from '@/audio/live-engine'
import { MADE_SAMPLE_ID_BASE, type MadeSound } from '@/audio/made-sounds'
import type { LocalFolderView } from '@/pages/live/local-folders'

import type { SoundEntry } from '../host'
import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { AUDIO_OFF } from './shared'
import { soundTools } from './sounds'

type Row = Record<string, any>

const FERRY = { id: 7, name: 'Quay ferry horn', url: '/samples/7.wav' }
const GULLS = { id: 8, name: 'Quay gulls', url: '/samples/8.wav' }

const MADE: MadeSound = {
  sampleId: MADE_SAMPLE_ID_BASE + 3,
  name: 'Quay pad',
  kind: 'pad',
  description: 'Four held notes, slow as the tide at the quayside.',
  patch: PRESETS[0],
  notes: [
    { note: 57, atSec: 0, durSec: 10, gain: 0.7 },
    { note: 64, atSec: 0.5, durSec: 9.5 },
  ],
  source: null,
  durationSec: 12,
  skipSec: 2,
  loopCrossfadeSec: 1.5,
  fadeOutSec: 0,
  peakDb: -3,
}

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

/** A decoded sample as the engine keeps one: half a second of a quiet ramp, in mono. */
function decoded(sampleId: number): LoadedSample {
  const data = Float32Array.from({ length: 24_000 }, (_, frame) => (frame / 24_000) * 0.5)
  const buffer = {
    length: data.length,
    sampleRate: 48_000,
    numberOfChannels: 1,
    duration: 0.5,
    getChannelData: () => data,
  }
  return {
    kind: 'buffer',
    id: String(sampleId),
    buffer: buffer as unknown as AudioBuffer,
    durationSec: 0.5,
    bytes: data.byteLength,
    peaks: null,
    analysis: null,
  }
}

/** An engine that has decoded the sounds named, and nothing else: all these tools ask of one. */
function engineWith(...sampleIds: number[]): LiveEngine {
  const samples = new Map(sampleIds.map((id) => [id, decoded(id)]))
  return { sample: (id: number) => samples.get(id) } as unknown as LiveEngine
}

/** Adds files of the local folder to what the browser lists; the test host has no folder of its own. */
function withLocalFiles(host: TestHost, ...names: string[]): SoundEntry[] {
  const files = names.map((name, index): SoundEntry => ({ id: -(index + 1), name, url: `blob:${name}`, source: 'local' }))
  const state = host.state
  host.state = () => {
    const now = state()
    return { ...now, sounds: [...now.sounds, ...files] }
  }
  return files
}

/** The same for the files of the folder the desktop app watches, which come to the page under addresses of the app's own. */
function withWatchedFiles(host: TestHost, ...names: string[]): SoundEntry[] {
  const files = names.map((name, index): SoundEntry => ({ id: -(index + 101), name, url: `/watched-folder/key${index}?v=1-2`, source: 'local' }))
  const state = host.state
  host.state = () => {
    const now = state()
    return { ...now, sounds: [...now.sounds, ...files] }
  }
  return files
}

function ids(result: Row): number[] {
  return result.sounds.map((sound: Row) => sound.soundId)
}

describe('list_sounds', () => {
  it('lists the factory sounds with id, kind, length and how many strokes each has', async () => {
    const host = createTestHost()
    const result = await call(host, 'list_sounds', { limit: 200 })
    expect(result.total).toBe(FACTORY_SAMPLES.length)
    // However many the bank holds: one call gives at most 200, and the rest is read on with offset.
    const listed = ids(result)
    while (listed.length < result.total) {
      const more = ids(await call(host, 'list_sounds', { offset: listed.length, limit: 200 }))
      expect(more.length).toBeGreaterThan(0)
      listed.push(...more)
    }
    expect(listed).toEqual(FACTORY_SAMPLES.map((sample) => sample.id))
    const [first] = FACTORY_SAMPLES
    expect(result.sounds[0]).toEqual({
      soundId: first.id,
      name: first.name,
      source: 'factory',
      kind: first.sound.kind,
      durationSec: first.sound.durationSec,
      description: first.sound.description,
      strokes: 0,
      // A way has passes to play on it: the pip beside its kind in the list.
      takesWay: true,
      // It has chords to stand on, so a stroke of it can take them in turn.
      passesCanDiffer: true,
    })
  })

  it('gives the first sixty when nothing narrows the list, and says how many there are', async () => {
    const result = await call(createTestHost(), 'list_sounds')
    expect(FACTORY_SAMPLES.length).toBeGreaterThan(60)
    expect(result.total).toBe(FACTORY_SAMPLES.length)
    expect(ids(result)).toEqual(FACTORY_SAMPLES.slice(0, 60).map((sample) => sample.id))
    // A kind of sixty or fewer comes back whole. A longer one (the one-shots, since the single hits of the Club Kit)
    // gives its first sixty, says how many there are, and comes back whole with a limit that holds it.
    for (const kind of ['drone', 'pad', 'texture', 'oneshot', 'melodic']) {
      const own = FACTORY_SAMPLES.filter((sample) => sample.sound.kind === kind).length
      const ofKind = await call(createTestHost(), 'list_sounds', { kind })
      expect(ofKind.total, kind).toBe(own)
      expect(ofKind.sounds, kind).toHaveLength(Math.min(own, 60))
      expect((await call(createTestHost(), 'list_sounds', { kind, limit: 200 })).sounds, kind).toHaveLength(own)
    }
  })

  it('says which factory sounds are basses, drum loops and glitch loops, and lists a family alone', async () => {
    const host = createTestHost()
    for (const family of SOUND_FAMILIES) {
      const own = FACTORY_SAMPLES.filter((sample) => soundFamily(sample.id) === family)
      expect(own.length, family).toBeGreaterThan(0)
      const listed = await call(host, 'list_sounds', { family, limit: 200 })
      expect(ids(listed), family).toEqual(own.map((sample) => sample.id))
      expect(listed.sounds.every((sound: Row) => sound.family === family), family).toBe(true)
    }
    // The drum loops are not every beat: a pulse on a marimba is a beat of no family, and its row has none.
    const beats = (await call(host, 'list_sounds', { kind: 'beat', limit: 200 })).sounds
    expect(beats.some((sound: Row) => sound.family === 'drums')).toBe(true)
    expect(beats.some((sound: Row) => !('family' in sound))).toBe(true)
    // "drum", the word list_devices has for the kits' family, lists the drum loops too, and their rows still say drums.
    const byDrum = await call(host, 'list_sounds', { family: 'drum', limit: 200 })
    expect(byDrum.sounds).toEqual((await call(host, 'list_sounds', { family: 'drums', limit: 200 })).sounds)
    expect(byDrum.sounds.length).toBeGreaterThan(0)
    expect(byDrum.sounds.every((sound: Row) => sound.family === 'drums')).toBe(true)
    expect(await refusal(host, 'list_sounds', { family: 'strings' })).toContain('family')
  })

  it('lists made sounds, library uploads and local files after them, each with where it is from', async () => {
    const host = createTestHost({ library: [FERRY] })
    host.made.saveSound(MADE)
    const [file] = withLocalFiles(host, 'field-recording.wav')
    // Read from where the bank ends, whatever its size: one call may not reach that far.
    const result = await call(host, 'list_sounds', { offset: FACTORY_SAMPLES.length, limit: 200 })
    expect(result.total).toBe(FACTORY_SAMPLES.length + 3)
    expect(result.sounds).toEqual([
      {
        soundId: MADE.sampleId,
        name: 'Quay pad',
        source: 'made',
        kind: 'pad',
        durationSec: 12,
        description: MADE.description,
        strokes: 0,
      },
      // Nothing is known of an upload or a file until it has been decoded.
      { soundId: FERRY.id, name: FERRY.name, source: 'library', kind: null, durationSec: null, strokes: 0 },
      { soundId: file.id, name: file.name, source: 'local', kind: null, durationSec: null, strokes: 0 },
    ])
  })

  it('says why a file that was tried and could not be read is silent, on its row and when asked of it', async () => {
    const host = createTestHost()
    const [lossless, fine] = withLocalFiles(host, 'lossless.m4a', 'rain.aif')
    const why = 'Apple Lossless (ALAC) cannot be decoded here. AAC in an M4A file can, and so can FLAC.'
    const state = host.state
    host.state = () => ({ ...state(), sampleFaults: new Map([[lossless.id, why]]) })
    const { sounds } = await call(host, 'list_sounds', { source: 'local' })
    expect(sounds).toEqual([
      { soundId: lossless.id, name: lossless.name, source: 'local', kind: null, durationSec: null, strokes: 0, unreadable: why },
      { soundId: fine.id, name: fine.name, source: 'local', kind: null, durationSec: null, strokes: 0 },
    ])
    expect((await call(host, 'get_sound', { soundId: lossless.id })).unreadable).toBe(why)
    expect((await call(host, 'get_sound', { soundId: fine.id })).unreadable).toBeUndefined()
  })

  it('filters by where a sound is from', async () => {
    const host = createTestHost({ library: [FERRY, GULLS] })
    host.made.saveSound(MADE)
    const [file] = withLocalFiles(host, 'field-recording.wav')

    const factory = await call(host, 'list_sounds', { source: 'factory' })
    expect(factory.total).toBe(FACTORY_SAMPLES.length)
    expect(factory.sounds.every((sound: Row) => sound.source === 'factory')).toBe(true)

    expect(ids(await call(host, 'list_sounds', { source: 'made' }))).toEqual([MADE.sampleId])
    expect(ids(await call(host, 'list_sounds', { source: 'library' }))).toEqual([FERRY.id, GULLS.id])
    expect(ids(await call(host, 'list_sounds', { source: 'local' }))).toEqual([file.id])
  })

  it('has nothing under a source that is empty', async () => {
    const host = createTestHost()
    for (const source of ['made', 'library', 'local']) {
      expect(await call(host, 'list_sounds', { source })).toEqual({ total: 0, sounds: [] })
    }
  })

  it('filters by kind', async () => {
    const host = createTestHost({ library: [FERRY] })
    host.made.saveSound(MADE)
    for (const kind of ['drone', 'pad', 'oneshot']) {
      const result = await call(host, 'list_sounds', { kind, limit: 200 })
      const expected = FACTORY_SAMPLES.filter((sample) => sample.sound.kind === kind).length + (kind === MADE.kind ? 1 : 0)
      expect(expected).toBeGreaterThan(0)
      expect(result.total).toBe(expected)
      expect(result.sounds.every((sound: Row) => sound.kind === kind)).toBe(true)
    }
  })

  it('goes by the kind the page measured over the one a recipe names', async () => {
    const host = createTestHost()
    const [first] = FACTORY_SAMPLES
    const analysis: SoundAnalysis = {
      kind: 'beat',
      onsetsSec: [0, 0.5, 1, 1.5],
      tempo: { bpm: 120.04, confidence: 0.9, beatSec: 0.5 },
      loop: true,
    }
    // The first sound of the bank is no beat as its recipe has it: only the measurement makes it one.
    const before = await call(host, 'list_sounds', { kind: 'beat', limit: 200 })
    expect(ids(before)).not.toContain(first.id)
    host.page.sampleInfo = new Map([[first.id, { peaks: null, durationSec: 9.5, analysis }]])
    const result = await call(host, 'list_sounds', { kind: 'beat', limit: 200 })
    expect(result.total).toBe(before.total + 1)
    expect(result.sounds.find((each: { soundId: string }) => each.soundId === first.id)).toMatchObject({
      soundId: first.id,
      kind: 'beat',
      durationSec: 9.5,
      bpm: 120,
    })
  })

  describe('of a sound that keeps time', () => {
    // Found by what they are: the bank's sounds that keep time are still being written.
    const TIMED = FACTORY_SAMPLES.filter((sample) => sample.sound.bpm !== undefined)
    const PLAIN = FACTORY_SAMPLES.find((sample) => sample.sound.bpm === undefined)!
    /** Every factory sound as list_sounds has it, read on with offset: the bank may hold more than one call gives. */
    async function listed(host: TestHost): Promise<Row[]> {
      const rows: Row[] = []
      for (;;) {
        const page = await call(host, 'list_sounds', { source: 'factory', offset: rows.length, limit: 200 })
        rows.push(...page.sounds)
        if (rows.length >= page.total || page.sounds.length === 0) return rows
      }
    }
    const row = async (host: TestHost, soundId: number): Promise<Row> =>
      (await listed(host)).find((sound) => sound.soundId === soundId)!

    /** The page lists `soundId` with this length: its length at the tempo the piece has now. */
    function listedAt(host: TestHost, soundId: number, durationSec: number | undefined): void {
      const state = host.state
      host.state = () => {
        const now = state()
        return { ...now, sounds: now.sounds.map((sound) => (sound.id === soundId ? { ...sound, durationSec } : sound)) }
      }
    }

    it('says so of each one, and says nothing of the kind of any other', async () => {
      expect(TIMED.length).toBeGreaterThan(0)
      const rows = await listed(createTestHost())
      expect(rows).toHaveLength(FACTORY_SAMPLES.length)
      const keeping = rows.filter((sound) => 'keepsTime' in sound)
      expect(keeping.map((sound) => sound.soundId)).toEqual(TIMED.map((sample) => sample.id))
      expect(keeping.every((sound) => sound.keepsTime === true)).toBe(true)
      // Read one at a time it says the same.
      const host = createTestHost()
      expect((await call(host, 'get_sound', { soundId: TIMED[0].id })).keepsTime).toBe(true)
      expect('keepsTime' in (await call(host, 'get_sound', { soundId: PLAIN.id }))).toBe(false)
    })

    it('says which of them end: a fill or a rise, and never a loop or a sound with no beat to it', async () => {
      const ENDING = TIMED.filter((sample) => sample.sound.loopCrossfadeSec === undefined)
      expect(ENDING.length).toBeGreaterThan(0)
      expect(ENDING.length).toBeLessThan(TIMED.length)
      const rows = await listed(createTestHost())
      const ending = rows.filter((sound) => 'ends' in sound)
      expect(ending.map((sound) => sound.soundId)).toEqual(ENDING.map((sample) => sample.id))
      // Each says both: it keeps time, and it ends.
      expect(ending.every((sound) => sound.ends === true && sound.keepsTime === true)).toBe(true)
      // A fill is a drum sound that ends; a rise is a texture of no family. A single hit of the kit keeps no time, and says neither.
      const fill = ending.find((sound) => sound.name === 'Snare roll fill')
      const rise = ending.find((sound) => sound.name === 'Noise riser, one bar')
      expect(fill).toMatchObject({ kind: 'beat', family: 'drums', durationSec: 2 })
      expect(rise).toMatchObject({ kind: 'texture', durationSec: 2 })
      expect('family' in rise!).toBe(false)
      const hit = rows.find((sound) => sound.name === 'Club kick')!
      expect(hit).toMatchObject({ kind: 'oneshot', family: 'drums' })
      expect('keepsTime' in hit || 'ends' in hit).toBe(false)
      // Read one at a time it says the same.
      const host = createTestHost()
      expect(await call(host, 'get_sound', { soundId: ENDING[0].id })).toMatchObject({ keepsTime: true, ends: true })
      expect('ends' in (await call(host, 'get_sound', { soundId: TIMED.find((sample) => sample.sound.loopCrossfadeSec !== undefined)!.id }))).toBe(false)
      expect('ends' in (await call(host, 'get_sound', { soundId: PLAIN.id }))).toBe(false)
    })

    it('gives the length it is listed with, where the audio that is loaded is still the tempo before’s', async () => {
      const host = createTestHost()
      const [timed] = TIMED
      // The piece went to two thirds of the tempo: the list has the sound half as long again, the engine the render before.
      const atTempo = Math.round(timed.sound.durationSec * 150) / 100
      listedAt(host, timed.id, atTempo)
      host.page.sampleInfo = new Map([
        [timed.id, { peaks: null, durationSec: timed.sound.durationSec, analysis: null }],
        [PLAIN.id, { peaks: null, durationSec: 9.5, analysis: null }],
      ])
      expect((await row(host, timed.id)).durationSec).toBe(atTempo)
      expect((await call(host, 'get_sound', { soundId: timed.id })).durationSec).toBe(atTempo)
      // A sound with no beat to it is as long as its audio, whatever the list says, as it always was.
      expect(PLAIN.sound.durationSec).not.toBe(9.5)
      expect((await row(host, PLAIN.id)).durationSec).toBe(9.5)
    })

    it('gives the length of the audio that is loaded where the list has none', async () => {
      const host = createTestHost()
      const [timed] = TIMED
      listedAt(host, timed.id, undefined)
      expect((await row(host, timed.id)).durationSec).toBeNull()
      host.page.sampleInfo = new Map([[timed.id, { peaks: null, durationSec: 9.5, analysis: null }]])
      expect(await row(host, timed.id)).toMatchObject({ durationSec: 9.5, keepsTime: true })
    })
  })

  it('filters by words in the name or the description, whatever their case or order', async () => {
    const host = createTestHost({ library: [FERRY, GULLS] })
    host.made.saveSound(MADE)

    expect(ids(await call(host, 'list_sounds', { query: 'ferry' }))).toEqual([FERRY.id])
    expect(ids(await call(host, 'list_sounds', { query: 'HORN quay' }))).toEqual([FERRY.id])
    expect(ids(await call(host, 'list_sounds', { query: 'quay' }))).toEqual([MADE.sampleId, FERRY.id, GULLS.id])
    // "quayside" is only in the made sound's description.
    expect(ids(await call(host, 'list_sounds', { query: 'quayside' }))).toEqual([MADE.sampleId])
  })

  it('wants every word of the query, not any of them', async () => {
    const host = createTestHost({ library: [FERRY, GULLS] })
    expect(await call(host, 'list_sounds', { query: 'ferry gulls' })).toEqual({ total: 0, sounds: [] })
    expect(await call(host, 'list_sounds', { query: 'no-such-sound-anywhere' })).toEqual({ total: 0, sounds: [] })
  })

  it('takes a blank query as none', async () => {
    const host = createTestHost()
    expect((await call(host, 'list_sounds', { query: '   ' })).total).toBe(FACTORY_SAMPLES.length)
  })

  it('cuts the list at the limit and still counts everything that matched', async () => {
    const host = createTestHost()
    const result = await call(host, 'list_sounds', { limit: 3 })
    expect(result.total).toBe(FACTORY_SAMPLES.length)
    expect(ids(result)).toEqual(FACTORY_SAMPLES.slice(0, 3).map((sample) => sample.id))
  })

  it('lists sixty at most unless told otherwise', async () => {
    const many = Array.from({ length: 70 }, (_, index) => ({ id: index + 1, name: `Take ${index + 1}`, url: `/samples/${index + 1}.wav` }))
    const host = createTestHost({ library: many })
    const byDefault = await call(host, 'list_sounds', { source: 'library' })
    expect(byDefault.total).toBe(70)
    expect(byDefault.sounds).toHaveLength(60)
    expect((await call(host, 'list_sounds', { source: 'library', limit: 200 })).sounds).toHaveLength(70)
  })

  it('refuses a limit outside 1 to 200, and a source or kind there is none of', async () => {
    const host = createTestHost()
    for (const args of [{ limit: 0 }, { limit: 201 }, { limit: 2.5 }, { source: 'cloud' }, { kind: 'noise' }, { onTimeline: 'yes' }]) {
      expect(await refusal(host, 'list_sounds', args)).toContain('do not fit list_sounds')
    }
  })

  it('counts the strokes of each sound and filters to the ones on the timeline', async () => {
    const host = createTestHost({ library: [FERRY] })
    const [first, second] = FACTORY_SAMPLES
    await call(host, 'add_strokes', {
      strokes: [
        { soundId: second.id, startSec: 0 },
        { soundId: FERRY.id, startSec: 4 },
        { soundId: second.id, startSec: 16 },
      ],
    })
    const painted = await call(host, 'list_sounds', { onTimeline: true })
    expect(painted.total).toBe(2)
    expect(painted.sounds.map((sound: Row) => [sound.soundId, sound.strokes])).toEqual([
      [second.id, 2],
      [FERRY.id, 1],
    ])

    const all = await call(host, 'list_sounds', { onTimeline: false })
    expect(all.total).toBe(FACTORY_SAMPLES.length + 1)
    expect(all.sounds.find((sound: Row) => sound.soundId === first.id).strokes).toBe(0)
  })

  it('combines the filters', async () => {
    const host = createTestHost({ library: [FERRY] })
    const drone = FACTORY_SAMPLES.find((sample) => sample.sound.kind === 'drone')!
    const pad = FACTORY_SAMPLES.find((sample) => sample.sound.kind === 'pad')!
    await call(host, 'add_strokes', {
      strokes: [
        { soundId: drone.id, startSec: 0 },
        { soundId: pad.id, startSec: 0 },
        { soundId: FERRY.id, startSec: 0 },
      ],
    })
    expect(ids(await call(host, 'list_sounds', { source: 'factory', kind: 'pad', onTimeline: true }))).toEqual([pad.id])
  })

  it('still lists a sound the timeline names after the browser has lost it', async () => {
    const host = createTestHost({ library: [FERRY] })
    await call(host, 'add_strokes', { strokes: [{ soundId: FERRY.id, startSec: 0 }] })
    await call(host, 'delete_library_sound', { soundId: FERRY.id })
    const result = await call(host, 'list_sounds', { onTimeline: true })
    expect(result.sounds).toEqual([
      expect.objectContaining({ soundId: FERRY.id, name: FERRY.name, source: 'library', strokes: 1 }),
    ])
  })

  it('changes nothing', async () => {
    const host = createTestHost({ library: [FERRY] })
    const before = JSON.stringify(host.page)
    await call(host, 'list_sounds', { query: 'ferry' })
    expect(JSON.stringify(host.page)).toBe(before)
    expect(host.log).toEqual([])
  })
})

describe('get_sound', () => {
  it('describes a factory sound as its list row, without a recipe', async () => {
    const host = createTestHost()
    const [first] = FACTORY_SAMPLES
    const sound = await call(host, 'get_sound', { soundId: first.id })
    expect(sound).toEqual((await call(host, 'list_sounds', { limit: 1 })).sounds[0])
    expect(sound.recipe).toBeUndefined()
    expect(sound.analysis).toBeUndefined()
    expect(sound.level).toBeUndefined()
  })

  it('gives the recipe a made sound is rendered from', async () => {
    const host = createTestHost()
    host.made.saveSound(MADE)
    const sound = await call(host, 'get_sound', { soundId: MADE.sampleId })
    expect(sound).toMatchObject({ soundId: MADE.sampleId, name: 'Quay pad', source: 'made', kind: 'pad', durationSec: 12 })
    expect(sound.recipe).toEqual({
      patch: { instrument: PRESETS[0].instrument, effects: PRESETS[0].effects },
      notes: MADE.notes,
      sourceSoundId: null,
      durationSec: 12,
      skipSec: 2,
      loopCrossfadeSec: 1.5,
      fadeOutSec: 0,
      peakDb: -3,
    })
  })

  it('describes an upload nothing is known of yet', async () => {
    const host = createTestHost({ library: [FERRY] })
    expect(await call(host, 'get_sound', { soundId: FERRY.id })).toEqual({
      soundId: FERRY.id,
      name: FERRY.name,
      source: 'library',
      kind: null,
      durationSec: null,
      strokes: 0,
    })
  })

  it('counts its strokes and says when it is the brush', async () => {
    const host = createTestHost()
    const [first] = FACTORY_SAMPLES
    await call(host, 'add_strokes', {
      strokes: [
        { soundId: first.id, startSec: 0, durationSec: 2 },
        { soundId: first.id, startSec: 4, durationSec: 2 },
      ],
    })
    await call(host, 'set_brush', { soundId: first.id })
    expect(await call(host, 'get_sound', { soundId: first.id })).toMatchObject({ strokes: 2, brush: true })
  })

  it('refuses a sound that is not there', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'get_sound', { soundId: 12345 })).toBe(
      'There is no sound 12345. Call list_sounds for the ids there are.',
    )
    expect(await refusal(host, 'get_sound', {})).toContain('soundId is required')
    expect(await refusal(host, 'get_sound', { soundId: '7' })).toContain('soundId')
  })

  it('cannot measure a sound until audio has started', async () => {
    const host = createTestHost()
    const [first] = FACTORY_SAMPLES
    expect(await refusal(host, 'get_sound', { soundId: first.id, analyze: true })).toBe(AUDIO_OFF)
    // Without the measurement it answers all the same.
    expect((await call(host, 'get_sound', { soundId: first.id, analyze: false })).soundId).toBe(first.id)
  })
})

describe('audition_sound', () => {
  it('is refused until audio has started', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'audition_sound', { soundId: FACTORY_SAMPLES[0].id })).toBe(AUDIO_OFF)
    expect(host.page.playingSampleId).toBeNull()
  })

  it('plays the sound the way the browser does once there is audio', async () => {
    const host = createTestHost({ engine: engineWith() })
    const [first, second] = FACTORY_SAMPLES
    expect(await call(host, 'audition_sound', { soundId: first.id })).toEqual({ playing: first.name, soundId: first.id })
    expect(host.page.playingSampleId).toBe(first.id)

    // One thing is auditioned at a time.
    await call(host, 'audition_sound', { soundId: second.id })
    expect(host.page.playingSampleId).toBe(second.id)
  })

  it('plays it from a place in the sound, moves the play when asked again, and says where it stands', async () => {
    const [first] = FACTORY_SAMPLES
    const host = createTestHost({ engine: engineWith(first.id) })
    const lengthSec = host.engine()!.sample(first.id)!.durationSec
    expect(await call(host, 'audition_sound', { soundId: first.id, fromSec: 0.25 })).toEqual({ playing: first.name, soundId: first.id, fromSec: 0.25, lengthSec })
    expect(host.state().auditionAt).toEqual({ sec: 0.25, lengthSec })
    // Again while it sounds: the play is put there.
    expect(await call(host, 'audition_sound', { soundId: first.id, fromSec: 0.4 })).toMatchObject({ fromSec: 0.4 })
    expect(host.page.auditionAt).toEqual({ sec: 0.4, lengthSec })
    // Its start, said outright, is answered as a place too.
    expect(await call(host, 'audition_sound', { soundId: first.id, fromSec: 0 })).toEqual({ playing: first.name, soundId: first.id, fromSec: 0, lengthSec })
    // Stopped, there is no place any more.
    await call(host, 'stop_audition')
    expect(host.state().auditionAt).toBeNull()
  })

  it('says in get_state where the play stands and how long the sound is, while one sounds here', async () => {
    const host = createTestHost()
    host.page.playingSampleId = FACTORY_SAMPLES[0].id
    host.page.auditionAt = { sec: 62.504, lengthSec: 200.25 }
    expect((await call(host, 'get_state')).auditioning).toEqual({ soundId: FACTORY_SAMPLES[0].id, patchId: null, atSec: 62.5, lengthSec: 200.25 })
    // A sound heard on another station, or the brush heard while painting, has no place to say.
    host.page.auditionAt = null
    expect((await call(host, 'get_state')).auditioning).toEqual({ soundId: FACTORY_SAMPLES[0].id, patchId: null })
  })

  it('says so when the sound is heard where its play cannot be put: the main station of a remote plays a row from its start', async () => {
    const [first] = FACTORY_SAMPLES
    const host = createTestHost({ engine: engineWith(first.id) })
    host.playSample = async (sample) => {
      host.page.playingSampleId = sample.id
    }
    expect(await call(host, 'audition_sound', { soundId: first.id, fromSec: 0.25 })).toEqual({
      playing: first.name,
      soundId: first.id,
      note: 'It plays from its start: where this sound is heard, its play cannot be put somewhere from here.',
    })
    // Asked for from its start, there is nothing to say.
    expect(await call(host, 'audition_sound', { soundId: first.id })).toEqual({ playing: first.name, soundId: first.id })
  })

  it('refuses a place at or past the end of the sound, and one before its start', async () => {
    const [first] = FACTORY_SAMPLES
    const host = createTestHost({ engine: engineWith(first.id) })
    const lengthSec = host.engine()!.sample(first.id)!.durationSec
    expect(await refusal(host, 'audition_sound', { soundId: first.id, fromSec: lengthSec })).toBe(`"${first.name}" is ${lengthSec} seconds long: fromSec has to be less than that.`)
    expect(await refusal(host, 'audition_sound', { soundId: first.id, fromSec: lengthSec + 30 })).toContain('fromSec has to be less than that')
    expect(host.page.playingSampleId).toBeNull()
    expect(await refusal(host, 'audition_sound', { soundId: first.id, fromSec: -1 })).toContain('fromSec')
    expect(host.page.playingSampleId).toBeNull()
  })

  it('refuses a sound that is not there', async () => {
    const host = createTestHost({ engine: engineWith() })
    expect(await refusal(host, 'audition_sound', { soundId: 12345 })).toContain('There is no sound 12345')
    expect(host.page.playingSampleId).toBeNull()
  })

  it('fails when the sound did not start', async () => {
    const host = createTestHost({ engine: engineWith(), library: [FERRY] })
    host.playSample = async () => {}
    expect(await refusal(host, 'audition_sound', { soundId: FERRY.id })).toBe(`"${FERRY.name}" could not be loaded to play.`)
  })

  it('leaves the timeline alone', async () => {
    const host = createTestHost({ engine: engineWith() })
    await call(host, 'audition_sound', { soundId: FACTORY_SAMPLES[0].id })
    expect(host.arrangement.snapshot.strokes).toEqual([])
    expect(host.arrangement.snapshot.sounds).toEqual([])
    expect(host.page.transport).toBe('stopped')
  })
})

describe('stop_audition', () => {
  it('stops a sound that is playing', async () => {
    const host = createTestHost({ engine: engineWith() })
    await call(host, 'audition_sound', { soundId: FACTORY_SAMPLES[0].id })
    expect(await call(host, 'stop_audition')).toEqual({ stopped: true })
    expect(host.page.playingSampleId).toBeNull()
  })

  it('stops a preset or chain preview too', async () => {
    const host = createTestHost()
    host.page.previewingId = 'some-preset'
    await call(host, 'stop_audition')
    expect(host.page.previewingId).toBeNull()
    expect((await call(host, 'get_state')).auditioning).toEqual({ soundId: null, patchId: null })
  })

  it('needs no audio and is fine with nothing playing', async () => {
    const host = createTestHost()
    expect(await call(host, 'stop_audition')).toEqual({ stopped: true })
  })

  it('leaves the transport running', async () => {
    const host = createTestHost({ engine: engineWith() })
    host.page.transport = 'playing'
    host.page.playheadSec = 9
    await call(host, 'stop_audition')
    expect(host.page.transport).toBe('playing')
    expect(host.page.playheadSec).toBe(9)
  })
})

describe('save_sound_to_library', () => {
  const [factory] = FACTORY_SAMPLES

  it('is refused in the static build, where there is no server', async () => {
    const host = createTestHost({ engine: engineWith(factory.id) })
    expect(host.server).toBe(false)
    expect(await refusal(host, 'save_sound_to_library', { soundId: factory.id })).toBe(
      'There is no server in this build, so there is no library to upload to.',
    )
    expect(host.log).toEqual([])
  })

  it('is refused until audio has started', async () => {
    const host = createTestHost({ library: [FERRY] })
    expect(await refusal(host, 'save_sound_to_library', { soundId: factory.id })).toBe(AUDIO_OFF)
    expect(host.log).toEqual([])
  })

  it('uploads the sound as a WAV under its own name and answers with its new id', async () => {
    const host = createTestHost({ library: [FERRY], engine: engineWith(factory.id) })
    let uploaded: ArrayBuffer | null = null
    const upload = host.uploadSample
    host.uploadSample = async (name, wav) => {
      uploaded = wav
      await upload(name, wav)
    }

    const result = await call(host, 'save_sound_to_library', { soundId: factory.id })
    expect(host.log).toEqual([`upload ${factory.name}`])
    expect(result.uploaded).toBe(factory.name)

    const library = await call(host, 'list_sounds', { source: 'library' })
    expect(library.total).toBe(2)
    const added = library.sounds.find((sound: Row) => sound.soundId !== FERRY.id)
    expect(added.name).toBe(factory.name)
    expect(result.soundId).toBe(added.soundId)

    // A RIFF/WAVE file holding the half second the engine decoded, in 24 bits.
    const bytes = new Uint8Array(uploaded!)
    const text = (from: number) => String.fromCharCode(...bytes.slice(from, from + 4))
    expect(text(0)).toBe('RIFF')
    expect(text(8)).toBe('WAVE')
    expect(bytes.byteLength).toBeGreaterThanOrEqual(24_000 * 3)
  })

  it('uploads under another name when given one', async () => {
    const host = createTestHost({ library: [FERRY], engine: engineWith(factory.id) })
    const result = await call(host, 'save_sound_to_library', { soundId: factory.id, name: 'Kept drone' })
    expect(result.uploaded).toBe('Kept drone')
    expect(host.log).toEqual(['upload Kept drone'])
    expect((await call(host, 'get_sound', { soundId: result.soundId })).name).toBe('Kept drone')
  })

  it('works on a server whose library is still empty', async () => {
    const host = createTestHost({ server: true, engine: engineWith(factory.id) })
    const result = await call(host, 'save_sound_to_library', { soundId: factory.id })
    expect(ids(await call(host, 'list_sounds', { source: 'library' }))).toEqual([result.soundId])
  })

  it('fails when the sound cannot be loaded, and uploads nothing', async () => {
    const host = createTestHost({ library: [FERRY], engine: engineWith() })
    expect(await refusal(host, 'save_sound_to_library', { soundId: factory.id })).toBe(
      `"${factory.name}" could not be loaded.`,
    )
    expect(host.log).toEqual([])
  })

  it('refuses a sound that is not there, and a name that is empty or too long', async () => {
    const host = createTestHost({ library: [FERRY], engine: engineWith(factory.id) })
    expect(await refusal(host, 'save_sound_to_library', { soundId: 12345 })).toContain('There is no sound 12345')
    expect(await refusal(host, 'save_sound_to_library', { soundId: factory.id, name: '' })).toContain('name')
    expect(await refusal(host, 'save_sound_to_library', { soundId: factory.id, name: 'x'.repeat(81) })).toContain('name')
    expect(host.log).toEqual([])
  })
})

describe('delete_library_sound', () => {
  it('is refused in the static build, where there is no server', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'delete_library_sound', { soundId: 7 })).toBe(
      'There is no server in this build, so there is no library to delete from.',
    )
    expect(host.log).toEqual([])
  })

  it('deletes an upload from the library, before audio has started too', async () => {
    const host = createTestHost({ library: [FERRY, GULLS] })
    expect(await call(host, 'delete_library_sound', { soundId: FERRY.id })).toEqual({ deleted: FERRY.name })
    expect(host.log).toEqual([`delete ${FERRY.id}`])
    expect(ids(await call(host, 'list_sounds', { source: 'library' }))).toEqual([GULLS.id])
  })

  it('leaves the strokes of the deleted sound on the timeline', async () => {
    const host = createTestHost({ library: [FERRY] })
    await call(host, 'add_strokes', { strokes: [{ soundId: FERRY.id, startSec: 0 }] })
    await call(host, 'delete_library_sound', { soundId: FERRY.id })
    expect(host.arrangement.snapshot.strokes).toHaveLength(1)
    expect(host.arrangement.snapshot.strokes[0].sampleId).toBe(FERRY.id)
  })

  it('deletes only uploads: a factory or made sound is refused', async () => {
    const host = createTestHost({ library: [FERRY] })
    host.made.saveSound(MADE)
    const [factory] = FACTORY_SAMPLES
    const error = await refusal(host, 'delete_library_sound', { soundId: factory.id })
    expect(error).toContain(`"${factory.name}" is a factory sound, not a library upload`)
    expect(await refusal(host, 'delete_library_sound', { soundId: MADE.sampleId })).toContain(
      `"${MADE.name}" is a made sound, not a library upload`,
    )
    expect(host.log).toEqual([])
    expect(host.made.sound(MADE.sampleId)).toBeDefined()
  })

  it('refuses a sound that is not there', async () => {
    const host = createTestHost({ library: [FERRY] })
    expect(await refusal(host, 'delete_library_sound', { soundId: 99 })).toContain('There is no sound 99')
    expect(await refusal(host, 'delete_library_sound', {})).toContain('soundId is required')
    expect(host.log).toEqual([])
  })
})

/** A folder the person added under Local, with files of these names, as the page hands it to the agent. */
function addedFolder(id: string, name: string, files: SoundEntry[], more: Partial<LocalFolderView> = {}): LocalFolderView {
  return { id, kind: 'added', name, path: null, samples: files.map(({ id: sampleId, name: fileName, url }) => ({ id: sampleId, name: fileName, url })), error: null, more: 0, asks: false, reading: false, again: false, ...more }
}

/** The voice memos folder of the desktop app. */
function memosFolder(files: SoundEntry[]): LocalFolderView {
  return { id: 'memos', kind: 'memos', name: 'Recordings', path: '/Users/someone/Recordings', samples: files.map(({ id, name, url }) => ({ id, name, url })), error: null, more: 0, asks: false, reading: false, again: false }
}

describe('the colour tags on a local sound', () => {
  const RED = { name: 'Red', colour: 'red' as const }
  const KEEP = { name: 'Keepers', colour: 'blue' as const }
  const PLAIN = { name: 'To sort', colour: null }

  function tagged() {
    const host = createTestHost()
    const [kick, snare, bell] = withLocalFiles(host, 'Kick.wav', 'Snare.wav', 'Bell.wav')
    host.page.localFolders = {
      way: 'app',
      kept: true,
      folders: [addedFolder('a1b2c3d4e5f6', 'Drums', [kick, snare, bell])],
      tags: new Map([
        [kick.id, [RED, KEEP]],
        [bell.id, [PLAIN]],
      ]),
    }
    return { host, kick, snare, bell }
  }
  const named = (answer: { sounds: { name: string }[] }) => answer.sounds.map((sound) => sound.name)

  it('are on the sound as list_sounds and get_sound have it: each tag\'s name and colour, and nothing for a file with none', async () => {
    const { host, kick, snare } = tagged()
    const { sounds } = await call(host, 'list_sounds', { source: 'local' })
    expect(sounds.find((sound: { name: string }) => sound.name === 'Kick.wav').tags).toEqual([RED, KEEP])
    expect(sounds.find((sound: { name: string }) => sound.name === 'Bell.wav').tags).toEqual([PLAIN])
    expect('tags' in sounds.find((sound: { name: string }) => sound.name === 'Snare.wav')).toBe(false)
    expect((await call(host, 'get_sound', { soundId: kick.id })).tags).toEqual([RED, KEEP])
    expect('tags' in (await call(host, 'get_sound', { soundId: snare.id }))).toBe(false)
  })

  it('narrow list_sounds by a colour or by a tag\'s own name, whatever the case', async () => {
    const { host } = tagged()
    expect(named(await call(host, 'list_sounds', { tag: 'red' }))).toEqual(['Kick.wav'])
    expect(named(await call(host, 'list_sounds', { tag: 'Blue' }))).toEqual(['Kick.wav'])
    expect(named(await call(host, 'list_sounds', { tag: 'keepers' }))).toEqual(['Kick.wav'])
    expect(named(await call(host, 'list_sounds', { tag: 'To sort' }))).toEqual(['Bell.wav'])
    const none = await call(host, 'list_sounds', { tag: 'green' })
    expect(none).toMatchObject({ total: 0, sounds: [] })
    // No tag said is no narrowing, as with the other filters.
    expect(named(await call(host, 'list_sounds', { source: 'local', tag: ' ' }))).toEqual(named(await call(host, 'list_sounds', { source: 'local' })))
    expect(host.log).toEqual([])
  })

  it('are on no sound where none are read, and a tag then finds nothing', async () => {
    const host = createTestHost()
    withLocalFiles(host, 'Kick.wav')
    const { sounds } = await call(host, 'list_sounds', { source: 'local' })
    expect(sounds.every((sound: object) => !('tags' in sound))).toBe(true)
    expect((await call(host, 'list_sounds', { tag: 'red' })).total).toBe(0)
  })
})

describe('the folder a local sound of the piece is from', () => {
  it('is on the sound as list_sounds and get_sound have it, where the piece keeps one, and on no other', async () => {
    const host = createTestHost()
    const [kick, snare] = withLocalFiles(host, 'Kick.wav', 'Snare.wav')
    // The piece keeps the folder a local sound's file is in when the sound is first painted with; the snare is a file picked by itself.
    host.arrangement.ensureSound({ sampleId: kick.id, name: kick.name, url: kick.url, folder: 'Pack two' })
    host.arrangement.ensureSound({ sampleId: snare.id, name: snare.name, url: snare.url })
    const { sounds } = await call(host, 'list_sounds', { source: 'local' })
    expect(sounds.find((sound: { name: string }) => sound.name === 'Kick.wav').folder).toBe('Pack two')
    expect('folder' in sounds.find((sound: { name: string }) => sound.name === 'Snare.wav')).toBe(false)
    expect((await call(host, 'get_sound', { soundId: kick.id })).folder).toBe('Pack two')
    // A sound that is no local file has none.
    expect((await call(host, 'list_sounds', { source: 'factory', limit: 5 })).sounds.every((sound: object) => !('folder' in sound))).toBe(true)
  })
})

describe('list_local_folders', () => {
  it('lists none in a browser that adds none, and says how one is added there', async () => {
    const host = createTestHost()
    const answer = await call(host, 'list_local_folders')
    expect(answer.folders).toEqual([])
    expect(answer.kept).toBe(false)
    expect(answer.note).toContain('Add files under Local')
    expect(host.log).toEqual([])
  })

  it('lists the voice memos folder first and then each folder added, with what stands in the way', async () => {
    const host = createTestHost()
    const recordings = withWatchedFiles(host, 'Kitchen hum.m4a', 'Rain on the roof.m4a')
    const drums = withLocalFiles(host, 'Kick.wav', 'Deep/Sub.aif')
    host.page.localFolders = {
      way: 'app',
      kept: true,
      folders: [
        memosFolder(recordings),
        addedFolder('a1b2c3d4e5f6', 'Drums', drums, { path: '/Users/someone/Sounds/Drums', more: 12 }),
        addedFolder('0f0f0f0f0f0f', 'Gone', [], { path: '/Volumes/Card/Gone', error: 'The folder is not there now.' }),
      ],
    }
    const answer = await call(host, 'list_local_folders')
    expect(answer.folders).toEqual([
      { folderId: 'memos', kind: 'voice memos', name: 'Recordings', path: '/Users/someone/Recordings', files: 2 },
      { folderId: 'a1b2c3d4e5f6', kind: 'added', name: 'Drums', path: '/Users/someone/Sounds/Drums', files: 2, more: 12 },
      { folderId: '0f0f0f0f0f0f', kind: 'added', name: 'Gone', path: '/Volumes/Card/Gone', files: 0, error: 'The folder is not there now.' },
    ])
    expect(answer.kept).toBe(true)
    expect(answer.note).toContain('keeps it listed from launch to launch and watches it')
    expect(host.log).toEqual([])
  })

  it('says of a folder a browser kept that it waits for the person, and of a voice memos folder not picked yet', async () => {
    const host = createTestHost()
    host.page.localFolders = { way: 'directory-picker', kept: true, folders: [addedFolder('f1', 'Field', [], { asks: true })] }
    const [waits] = (await call(host, 'list_local_folders')).folders
    expect(waits.waitsForPerson).toContain('Allow on the folder\'s head')
    host.page.localFolders = { way: 'app', kept: true, folders: [{ ...memosFolder([]), name: null, path: null }] }
    const [memos] = (await call(host, 'list_local_folders')).folders
    expect(memos).toMatchObject({ folderId: 'memos', kind: 'voice memos', name: null, files: 0 })
    expect(memos.note).toContain('The person picks one with Choose')
  })

  it('reads the added folders again first when asked, every one or the one named by id or by name', async () => {
    const host = createTestHost()
    host.page.localFolders = { way: 'directory-picker', kept: true, folders: [addedFolder('f1', 'Field', []), addedFolder('d1', 'Drums', [])] }
    await call(host, 'list_local_folders', { lookAgain: true })
    await call(host, 'list_local_folders', { lookAgain: true, folder: 'd1' })
    await call(host, 'list_local_folders', { lookAgain: true, folder: 'Field' })
    expect(host.log).toEqual(['look at local folders', 'look at local folder d1', 'look at local folder f1'])
    expect(await refusal(host, 'list_local_folders', { lookAgain: true, folder: 'Nowhere' })).toContain('There is no folder "Nowhere" under Local')
    expect(host.log).toHaveLength(3)
  })
})

describe('remove_local_folder', () => {
  it('takes one added folder off the list, by its id or by its name, and says nothing in it was touched', async () => {
    const host = createTestHost()
    const drums = withLocalFiles(host, 'Kick.wav', 'Snare.wav')
    host.page.localFolders = { way: 'app', kept: true, folders: [addedFolder('d1', 'Drums', drums), addedFolder('f1', 'Field', [])] }
    expect(await call(host, 'remove_local_folder', { folder: 'd1' })).toEqual({
      removed: 'Drums',
      files: 2,
      folders: [{ folderId: 'f1', kind: 'added', name: 'Field', files: 0 }],
    })
    expect(await call(host, 'remove_local_folder', { folder: 'Field' })).toMatchObject({ removed: 'Field', folders: [] })
    expect(host.log).toEqual(['remove local folder d1', 'remove local folder f1'])
    const tool = soundTools.find((candidate) => candidate.name === 'remove_local_folder')!
    expect(tool.description).toContain('no file is deleted')
  })

  it('refuses the voice memos folder, a folder there is not, and a name two folders share', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'remove_local_folder', { folder: 'Drums' })).toContain('No folder has been added under Local')
    host.page.localFolders = {
      way: 'app',
      kept: true,
      folders: [memosFolder([]), addedFolder('d1', 'Drums', []), addedFolder('d2', 'Drums', [])],
    }
    expect(await refusal(host, 'remove_local_folder', { folder: 'memos' })).toContain('That is the voice memos folder')
    expect(await refusal(host, 'remove_local_folder', { folder: 'Recordings' })).toContain('set_watched_folder')
    expect(await refusal(host, 'remove_local_folder', { folder: 'Drums' })).toContain('More than one folder is called "Drums"')
    expect(await refusal(host, 'remove_local_folder', { folder: 'Field' })).toContain('There is no folder "Field" under Local')
    expect(await refusal(host, 'remove_local_folder', {})).toContain('folder is required')
    expect(host.log).toEqual([])
    expect(await call(host, 'remove_local_folder', { folder: 'd2' })).toMatchObject({ removed: 'Drums' })
  })

  it('leaves the strokes of the folder’s files on the timeline', async () => {
    const host = createTestHost()
    const [file] = withLocalFiles(host, 'a.wav')
    host.page.localFolders = { way: 'app', kept: true, folders: [addedFolder('d1', 'Drums', [file])] }
    await call(host, 'add_strokes', { strokes: [{ soundId: file.id, startSec: 0 }] })
    await call(host, 'remove_local_folder', { folder: 'd1' })
    expect(host.arrangement.snapshot.strokes).toHaveLength(1)
    expect(host.arrangement.snapshot.strokes[0].sampleId).toBe(file.id)
  })
})

describe('clear_local_sounds', () => {
  it('takes every folder added off the list and says how many files and folders there were', async () => {
    const host = createTestHost()
    const [a, b, c] = withLocalFiles(host, 'a.wav', 'b.wav', 'c.wav')
    host.page.localFolders = { way: 'app', kept: true, folders: [addedFolder('d1', 'Drums', [a, b]), addedFolder('f1', 'Field', [c])] }
    expect(await call(host, 'clear_local_sounds')).toEqual({ cleared: 3, folders: 2 })
    expect(host.log).toEqual(['clear local'])
    expect((await call(host, 'list_local_folders')).folders).toEqual([])
  })

  it('leaves the voice memos folder’s files, which are not an added folder’s', async () => {
    const host = createTestHost()
    const [a] = withLocalFiles(host, 'a.wav')
    const recordings = withWatchedFiles(host, 'Kitchen hum.m4a', 'Rain on the roof.m4a')
    host.page.localFolders = { way: 'app', kept: true, folders: [memosFolder(recordings), addedFolder('d1', 'Drums', [a])] }
    expect(await call(host, 'clear_local_sounds')).toEqual({ cleared: 1, folders: 1 })
    expect(host.log).toEqual(['clear local'])
    expect((await call(host, 'list_local_folders')).folders.map((folder: Row) => folder.folderId)).toEqual(['memos'])
  })

  it('with no folder added clears nothing', async () => {
    const host = createTestHost({ library: [FERRY] })
    expect(await call(host, 'clear_local_sounds')).toEqual({ cleared: 0, folders: 0 })
    expect(ids(await call(host, 'list_sounds', { source: 'library' }))).toEqual([FERRY.id])
  })

  it('leaves the strokes of local files on the timeline', async () => {
    const host = createTestHost()
    const [file] = withLocalFiles(host, 'a.wav')
    host.page.localFolders = { way: 'app', kept: true, folders: [addedFolder('d1', 'Drums', [file])] }
    await call(host, 'add_strokes', { strokes: [{ soundId: file.id, startSec: 0 }] })
    await call(host, 'clear_local_sounds')
    expect(host.arrangement.snapshot.strokes).toHaveLength(1)
    expect(host.arrangement.snapshot.strokes[0].sampleId).toBe(file.id)
  })
})

describe('set_watched_folder', () => {
  const RECORDINGS = { name: 'Recordings', path: '/Users/someone/Library/Recordings' }
  const file = (name: string, index: number) => ({ key: `key${index}`, name, former: [], size: 4000, modified: 1000 + index })
  const WATCHING = { folder: RECORDINGS, files: ['Kitchen hum.m4a', 'Rain on the roof.m4a'].map(file), error: null, more: 0 }

  it('says in a browser that only the desktop app watches a folder, and changes nothing there', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_watched_folder')).toEqual({
      desktop: false,
      note: 'Only the desktop app watches a folder for voice memos. In a browser the person adds folders under Local, with Add folder.',
    })
    expect(await refusal(host, 'set_watched_folder', { watching: false })).toContain('Only the desktop app watches a folder')
    expect(await refusal(host, 'set_watched_folder', { lookAgain: true })).toContain('Nothing was changed')
    expect(host.log).toEqual([])
  })

  it('reports the folder, how many files it lists and what stands in the way', async () => {
    const host = createTestHost()
    host.page.watchedFolder = 'asking'
    expect(await call(host, 'set_watched_folder')).toEqual({ desktop: true, asking: true })
    host.page.watchedFolder = WATCHING
    expect(await call(host, 'set_watched_folder')).toEqual({ desktop: true, watching: true, folder: RECORDINGS, files: 2 })
    host.page.watchedFolder = { folder: RECORDINGS, files: [], error: 'The Mac does not let the app read this folder.', more: 0 }
    expect(await call(host, 'set_watched_folder')).toEqual({
      desktop: true,
      watching: true,
      folder: RECORDINGS,
      files: 0,
      error: 'The Mac does not let the app read this folder.',
    })
    host.page.watchedFolder = { ...WATCHING, more: 12 }
    expect((await call(host, 'set_watched_folder')).more).toBe(12)
    expect(host.log).toEqual([])
  })

  it('leaves picking a folder to the person', async () => {
    const host = createTestHost()
    host.page.watchedFolder = { folder: null, files: [], error: null, more: 0 }
    const none = await call(host, 'set_watched_folder')
    expect(none).toMatchObject({ desktop: true, watching: false })
    expect(none.note).toContain('Choose folder')
    expect(await refusal(host, 'set_watched_folder', { watching: true })).toContain('picking one is the person\'s to do')
    expect(host.log).toEqual([])
    // With a folder watched there is nothing to switch on: it is, and stays, that folder.
    host.page.watchedFolder = WATCHING
    expect(await call(host, 'set_watched_folder', { watching: true })).toMatchObject({ watching: true, files: 2 })
    expect(host.log).toEqual([])
  })

  it('reads the folder again, and stops watching it', async () => {
    const host = createTestHost()
    host.page.watchedFolder = WATCHING
    expect(await call(host, 'set_watched_folder', { lookAgain: true })).toMatchObject({ watching: true, files: 2 })
    expect(host.log).toEqual(['look at watched folder'])
    expect(await call(host, 'set_watched_folder', { watching: false })).toMatchObject({ desktop: true, watching: false })
    expect(host.log).toEqual(['look at watched folder', 'stop watching'])
  })
})
