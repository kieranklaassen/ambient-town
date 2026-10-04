// A session through a file and back, for pieces made by chance: whatever a
// piece is painted with, the one that opens has the same strokes, each on a
// sound of its own with the same audio behind it, and its cues play what they
// played. The pieces are drawn from a seed, so one that fails can be made again.

import { describe, expect, it } from 'vitest'

import { emptyPerformSet, parseScore, type PerformCue, type PlanarAudio } from '@kieranklaassen/live-mix'

import { FACTORY_SAMPLES, variantSampleId } from '@/audio/factory-sounds'
import { MADE_SAMPLE_ID_BASE, isMadeSampleId, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'
import { isTakeSampleId, takeSampleId, takeUrl } from '@/audio/takes'
import { memoryTakeShelf, tone } from '@/test/take-shelf'

import { Arrangement } from './arrangement'
import { MadeLibrary } from './made-library'
import {
  cueSoundIds,
  fetchTakes,
  keepTakes,
  packSession,
  takesForFile,
  takesFromFile,
  takesIn,
  takesNamedBy,
  unpackSession,
  type TakeShelf,
} from './saved-sessions'
import { adoptSoundFiles, isFileSampleId, readSoundFiles, soundFilesIn, type SoundFileHost } from './session-audio-files'
import { packSessionFile, readSessionFile } from './session-file'
import { createSampleRegion, type SampleRegion } from './timeline-model'

/** Numbers from a seed, 0 up to 1: the same seed draws the same piece. */
function drawer(seed: number) {
  let state = seed >>> 0
  const next = () => {
    state = (state + 0x6d2b79f5) >>> 0
    let t = state
    t = Math.imul(t ^ (t >>> 15), t | 1)
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61)
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
  return {
    next,
    whole: (below: number) => Math.floor(next() * below),
    chance: (odds: number) => next() < odds,
    pick: <T>(from: readonly T[]): T => from[Math.floor(next() * from.length)],
  }
}

/** Names a person might type, and names that are something else to a program. */
const NAMES = ['Rain', 'kick.wav', 'drums/snare 2.mp3', '__proto__', 'constructor', 'toString', '7', 'brush-7', '', 'Regen \u{1F327}']

/** The bytes of a made-up audio file, and what the tests' decoder makes of them: each byte a sample. */
const decodeBytes = async (bytes: ArrayBuffer): Promise<PlanarAudio> =>
  tone(...Array.from(new Uint8Array(bytes), (byte) => byte / 256))

function madeSound(sampleId: number, name: string, source: number | null): MadeSound {
  return {
    sampleId,
    name,
    kind: 'pad',
    description: 'A held sine.',
    patch: { id: 'sound', name, category: 'made', description: '', instrument: { deviceId: 'sine' }, effects: [] },
    // Each has a note of its own, so no two are the same recipe.
    notes: [{ note: 48 + (sampleId % 24), atSec: 0, durSec: 2, gain: 0.7 }],
    source,
    durationSec: 4,
    skipSec: 0,
    loopCrossfadeSec: 1,
    fadeOutSec: 0.05,
    peakDb: -6,
  }
}

interface Sound {
  sampleId: number
  name: string
  url: string
}

/** A browser: its takes, its made sounds, and the audio files it can reach by sample id. */
interface Browser {
  shelf: ReturnType<typeof memoryTakeShelf>
  made: MadeLibrary
  files: Map<number, { name: string; bytes: Uint8Array }>
}

function hostOf(browser: Browser): Pick<SoundFileHost, 'listed' | 'fetch'> {
  return {
    listed: (sampleId) => {
      const file = browser.files.get(sampleId)
      return file ? { name: file.name, url: `blob:${sampleId}` } : null
    },
    fetch: async (url) => {
      const file = browser.files.get(Number(url.replace(/^(blob:|\/library\/)/, '')))
      if (!file) throw new Error('Sound fetch failed (404)')
      return { bytes: file.bytes.slice().buffer, type: '' }
    },
  }
}

/** The piece as a session file, saved from this browser as Save to a file does it. */
async function saveToFile(arrangement: Arrangement, browser: Browser): Promise<Uint8Array> {
  const serialized = arrangement.serialize()
  const score = parseScore(serialized)
  const read = await readSoundFiles(soundFilesIn(score, browser.made), hostOf(browser))
  const bundle = takesForFile()
  const kept = await keepTakes(bundle.server, browser.shelf.shelf, takesIn(score, browser.made))
  return packSessionFile({ name: 'Drawn', ...packSession(serialized, browser.made, kept), files: read }, bundle.audio)
}

/** The piece a session file opens as in this browser, as Open does it. */
async function openFromFile(bytes: Uint8Array, browser: Browser) {
  const file = await readSessionFile(bytes)
  const shelf: TakeShelf = browser.shelf.shelf
  const moved = await fetchTakes(takesFromFile(file), shelf, file.takes, takesNamedBy(file))
  const brought = await adoptSoundFiles(file, shelf, decodeBytes, moved)
  return { arrangement: new Arrangement(unpackSession(brought, browser.made, brought.moved)), unread: brought.unread }
}

/** What a sound is, whatever number it goes by: its audio, or the recipe it is made by. */
async function whatItIs(sampleId: number, browser: Browser, depth = 0): Promise<unknown> {
  if (isTakeSampleId(sampleId)) {
    const audio = await browser.shelf.shelf.audio(sampleId)
    return audio ? { audio: [...audio.channels[0]].map((sample) => Math.round(sample * 256)) } : { silent: 'take' }
  }
  if (isMadeSampleId(sampleId)) {
    const sound = browser.made.sound(sampleId)
    if (!sound || depth > 4) return { silent: 'made' }
    return {
      made: sound.name,
      notes: sound.notes,
      from: sound.source === null ? null : await whatItIs(sound.source, browser, depth + 1),
    }
  }
  if (isFileSampleId(sampleId)) {
    const file = browser.files.get(sampleId)
    return file ? { audio: [...file.bytes] } : { silent: 'file' }
  }
  return { other: sampleId }
}

/** A piece as it sounds: its strokes in order with what each plays, and its cues with what each plays. */
async function heard(arrangement: Arrangement, browser: Browser) {
  const strokes = []
  for (const stroke of arrangement.strokes) {
    strokes.push({
      id: stroke.id,
      startSec: stroke.startSec,
      durationSec: stroke.durationSec,
      name: stroke.name,
      plays: await whatItIs(stroke.sampleId, browser),
    })
  }
  const cues = []
  for (const cue of arrangement.snapshot.perform.cues) {
    cues.push({ id: cue.id, name: cue.name, plays: await whatItIs(Number(cue.sample), browser) })
  }
  // No two sounds of the piece have become one.
  const sounds = new Set([...arrangement.strokes.map((stroke) => stroke.sampleId), ...cueSoundIds(arrangement.score)])
  return { strokes, cues, sounds: sounds.size }
}

/** A browser and a piece painted in it, drawn from the seed. */
function drawn(seed: number): { browser: Browser; arrangement: Arrangement } {
  const draw = drawer(seed)
  const browser: Browser = {
    shelf: memoryTakeShelf(
      // One in five has lost the audio of its third take: that take is silent wherever the piece opens.
      [1, 2, 3].map((number) => ({
        number,
        audio: number === 3 && seed % 5 === 0 ? null : tone((seed % 7) / 8, number / 8, -number / 16),
      })),
      `seed${seed}`,
    ),
    made: new MadeLibrary(),
    files: new Map(),
  }
  const pool: Sound[] = []
  // Library sounds, Local sounds, takes, and made sounds made from nothing or from one of the others.
  for (let n = 1; n <= 3; n += 1) {
    const sampleId = draw.whole(40) + 1
    if (pool.some((sound) => sound.sampleId === sampleId)) continue
    const name = draw.pick(NAMES) || `Library ${n}`
    pool.push({ sampleId, name, url: `/library/${sampleId}` })
    // Two sounds may have the very same audio.
    browser.files.set(sampleId, { name, bytes: Uint8Array.from([draw.whole(3) + 1, draw.whole(3) + 1, 9]) })
  }
  for (let n = 1; n <= 3; n += 1) {
    const name = `${draw.pick(NAMES) || 'local'} ${n}.wav`
    pool.push({ sampleId: -n, name, url: `blob:${-n}` })
    browser.files.set(-n, { name, bytes: Uint8Array.from([draw.whole(3) + 1, draw.whole(3) + 1, 9]) })
  }
  for (let n = 1; n <= 3; n += 1) {
    pool.push({ sampleId: takeSampleId(n), name: `Take ${n}`, url: takeUrl(takeSampleId(n)) })
  }
  for (let n = 0; n < 3; n += 1) {
    const sampleId = MADE_SAMPLE_ID_BASE + n
    const source = draw.chance(0.5) ? draw.pick(pool.filter((sound) => !isMadeSampleId(sound.sampleId))).sampleId : null
    const name = draw.pick(NAMES) || `Made ${n}`
    browser.made.saveSound(madeSound(sampleId, name, source))
    pool.push({ sampleId, name, url: madeSoundUrl(sampleId) })
  }
  // A file that cannot be read here is left out of the save, and its sound is silent wherever it opens.
  if (draw.chance(0.2)) browser.files.delete(draw.pick(pool.filter((sound) => isFileSampleId(sound.sampleId))).sampleId)

  const strokes: SampleRegion[] = []
  const count = draw.whole(8) + 1
  for (let n = 0; n < count; n += 1) {
    const sound = draw.pick(pool)
    strokes.push({
      ...createSampleRegion({
        sampleId: sound.sampleId,
        name: sound.name,
        url: sound.url,
        startSec: draw.whole(40) / 4,
        sourceDurationSec: 1 + draw.whole(8),
      }),
      id: `stroke-${n}`,
    })
  }
  const arrangement = new Arrangement()
  arrangement.commit(strokes, 'Paint')
  const cues: PerformCue[] = []
  for (let n = 0; n < draw.whole(4); n += 1) {
    // A cue's sound need not be on the field.
    cues.push({ id: `cue-${n}`, name: draw.pick(NAMES) || `Cue ${n}`, sample: String(draw.pick(pool).sampleId) })
  }
  if (cues.length > 0) arrangement.setPerform({ ...emptyPerformSet(), cues }, 'Cues')
  return { browser, arrangement }
}

/** A browser that never had the piece, with takes, made sounds and numbers of its own in the way. */
function another(seed: number): Browser {
  const made = new MadeLibrary()
  if (seed % 2 === 0) made.saveSound(madeSound(MADE_SAMPLE_ID_BASE, 'Theirs', null))
  if (seed % 3 === 0) made.saveSound({ ...madeSound(MADE_SAMPLE_ID_BASE + 1, 'Theirs too', null), notes: [] })
  return {
    shelf: memoryTakeShelf(seed % 2 === 0 ? [{ number: 1, audio: tone(0.9) }, { number: 2, audio: tone(-0.9) }] : [], 'other'),
    made,
    files: new Map(),
  }
}

const SEEDS = Array.from({ length: 150 }, (_, n) => n + 1)

describe('a piece drawn by chance, through a session file', () => {
  it('opens with the same strokes and cues, each playing what it played, in a browser that never had it', async () => {
    for (const seed of SEEDS) {
      const { browser, arrangement } = drawn(seed)
      const before = await heard(arrangement, browser)
      const bytes = await saveToFile(arrangement, browser)

      const there = another(seed)
      const opened = await openFromFile(bytes, there)
      expect(await heard(opened.arrangement, there), `seed ${seed}`).toEqual(before)
      expect(opened.unread, `seed ${seed}`).toEqual([])

      // Saved again from there and opened in a third, it is still the same piece.
      const third = another(seed + 1)
      const again = await openFromFile(await saveToFile(opened.arrangement, there), third)
      expect(await heard(again.arrangement, third), `seed ${seed}, saved again`).toEqual(before)
    }
  })

  it('opens as the piece it was in the browser that saved it, and takes nothing in twice', async () => {
    for (const seed of SEEDS) {
      const { browser, arrangement } = drawn(seed)
      const before = await heard(arrangement, browser)
      const numbers = arrangement.strokes.map((stroke) => stroke.sampleId)
      const bytes = await saveToFile(arrangement, browser)
      const opened = await openFromFile(bytes, browser)
      expect(await heard(opened.arrangement, browser), `seed ${seed}`).toEqual(before)
      // A sound that is an audio file moves: it is a take from here on. So does a take whose audio is
      // lost, which the file does not list, and a made sound made from either. Every other sound is the
      // one this browser has, under its own number.
      const moves = (sampleId: number): boolean => {
        if (isFileSampleId(sampleId)) return true
        if (isTakeSampleId(sampleId)) return !browser.shelf.audio.has(sampleId)
        const source = isMadeSampleId(sampleId) ? browser.made.sound(sampleId)?.source : null
        return source != null && moves(source)
      }
      const stays = numbers.map((sampleId) => !moves(sampleId))
      opened.arrangement.strokes.forEach((stroke, at) => {
        if (stays[at]) expect(stroke.sampleId, `seed ${seed}`).toBe(numbers[at])
      })

      // Opened once more, the sounds the first opening took in are used where they are.
      const lost = new Set(opened.arrangement.strokes.map((stroke) => stroke.sampleId).filter(moves))
      const takes = browser.shelf.summaries.size
      const recipes = browser.made.snapshot.sounds.length
      const again = await openFromFile(bytes, browser)
      again.arrangement.strokes.forEach((stroke, at) => {
        const first = opened.arrangement.strokes[at].sampleId
        if (!lost.has(first)) expect(stroke.sampleId, `seed ${seed}, opened again`).toBe(first)
      })
      expect(browser.shelf.summaries.size, `seed ${seed}`).toBe(takes)
      // Not so a made sound made from a lost take: the take gets a new number at every opening, and
      // the recipe, which names it by that number, is a new one each time.
      const fromALostTake = browser.made.snapshot.sounds.some(
        (sound) => sound.source !== null && isTakeSampleId(sound.source) && !browser.shelf.audio.has(sound.source),
      )
      if (!fromALostTake) expect(browser.made.snapshot.sounds.length, `seed ${seed}`).toBe(recipes)
    }
  })

  it('carries the variant a stroke of a factory sound plays, beside the sounds that move', async () => {
    for (const seed of [1, 2, 3]) {
      // A piece with files, takes and made sounds in it, and three strokes of one factory sound: as listed, and two variants.
      const { browser, arrangement } = drawn(seed)
      const drawnStrokes = arrangement.strokes.length
      const sample = FACTORY_SAMPLES[seed]
      const variants = [undefined, variantSampleId(sample.sound, 3, { touch: 25 }), variantSampleId(sample.sound, 7, { chords: 40, speed: 10 })]
      arrangement.commit(
        [
          ...arrangement.strokes,
          ...variants.map((variant, n) => ({
            ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 12 + n * 4, sourceDurationSec: 4 }),
            id: `factory-${n}`,
            ...(variant === undefined ? {} : { variant }),
          })),
        ],
        'Paint',
      )
      const played = (from: Arrangement) =>
        from.strokes.filter((stroke) => stroke.id.startsWith('factory-')).map((stroke) => [stroke.id, stroke.sampleId, stroke.variant])
      const before = played(arrangement)
      expect(before.map(([, , variant]) => variant)).toEqual(variants)

      // In the browser that saved it and in one that never had it: a factory sound and its variants are the same everywhere.
      for (const there of [browser, another(seed)]) {
        const opened = await openFromFile(await saveToFile(arrangement, browser), there)
        expect(played(opened.arrangement), `seed ${seed}`).toEqual(before)
        expect(opened.arrangement.strokes, `seed ${seed}`).toHaveLength(drawnStrokes + 3)
        expect(opened.unread, `seed ${seed}`).toEqual([])
      }
    }
  })
})
