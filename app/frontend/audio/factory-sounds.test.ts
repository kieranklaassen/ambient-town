import { beforeEach, describe, expect, it, vi } from 'vitest'

import type { FactorySound } from '@kieranklaassen/live-mix/dsp'

import { fakeSoundPacks } from '../test/fake-sound-packs'

// What the library answers with here: a test sets it before it loads the module.
const library = vi.hoisted(() => ({
  packs: 2,
  fetch: null as null | (() => Promise<readonly FactorySound[]>),
  asked: 0,
}))

vi.mock('@kieranklaassen/live-mix/dsp', async (importOriginal) => {
  const original = await importOriginal<typeof import('@kieranklaassen/live-mix/dsp')>()
  const { fakeSoundPacks: fake } = await import('../test/fake-sound-packs')
  // Read as the module under test is loaded: each test loads it anew, with as many packs as it says.
  return {
    ...original,
    get FACTORY_PACKS() {
      return fake(original, library.packs).FACTORY_PACKS
    },
    loadFactoryPackSounds: () => {
      library.asked += 1
      return library.fetch ? library.fetch() : Promise.resolve(fake(original, library.packs).sounds)
    },
  }
})

/** The module as a page that has just opened has it, with `packs` of the library's packs having sounds. */
async function opened(packs = 2) {
  library.packs = packs
  library.fetch = null
  library.asked = 0
  vi.resetModules()
  const dsp = await import('@kieranklaassen/live-mix/dsp')
  return { sounds: await import('./factory-sounds'), dsp, fake: fakeSoundPacks(dsp, packs).sounds }
}

describe('the factory sounds as samples', () => {
  beforeEach(() => {
    library.fetch = null
  })

  it('knows the bank from the first line that runs, and nothing of a pack before the packs are fetched', async () => {
    const { sounds, dsp, fake } = await opened()
    expect(sounds.FACTORY_SAMPLES).toHaveLength(dsp.FACTORY_SOUNDS.length)
    expect(sounds.FACTORY_SAMPLES.every((sample) => sample.sound.pack === undefined)).toBe(true)
    expect(sounds.SOUND_PACKS.map((pack) => pack.id)).toEqual(dsp.FACTORY_PACKS.slice(0, 2).map((pack) => pack.id))
    expect(sounds.PACK_SOUND_COUNT).toBe(fake.length)
    expect(sounds.packSamples()).toEqual([])
    expect(sounds.soundPacksArrived()).toBe(false)
    expect(sounds.factorySoundFromUrl(sounds.factorySoundUrl(fake[0]))).toBeUndefined()
    expect(sounds.factorySample(sounds.factorySampleId(fake[0]))).toBeUndefined()
    expect(library.asked).toBe(0)
  })

  it('fetches the packs once however often it is asked, and knows their sounds from then on', async () => {
    const { sounds, fake } = await opened()
    const told = vi.fn()
    sounds.subscribeSoundPacks(told)
    const [first, second] = await Promise.all([sounds.loadSoundPacks(), sounds.loadSoundPacks()])
    expect(library.asked).toBe(1)
    expect(first).toBe(second)
    expect(told).toHaveBeenCalledTimes(1)
    expect(sounds.soundPacksArrived()).toBe(true)
    expect(sounds.packSamples().map((sample) => sample.sound.id)).toEqual(fake.map((sound) => sound.id))
    // A pack's sound is a sample as the bank's are: the base and its number, and its id as a url.
    const sample = sounds.factorySample(sounds.FACTORY_SAMPLE_ID_BASE + fake[0].number)
    expect(sample?.url).toBe(`factory:${fake[0].id}`)
    expect(sounds.factorySoundFromUrl(`factory:${fake[0].id}`)?.pack).toBe(fake[0].pack)
    expect(sounds.soundPackById(fake[0].pack!)?.sounds).toBe(3)
    // The bank is what it was.
    expect(sounds.FACTORY_SAMPLES.some((entry) => entry.sound.pack !== undefined)).toBe(false)
  })

  it('waits for the packs before it says a name is no sound, and fetches them itself', async () => {
    const { sounds, fake } = await opened()
    const url = `factory:${fake[4].id}`
    const known = sounds.factorySoundKnown(url)
    expect(sounds.factorySoundFromUrl(url)).toBeUndefined()
    expect((await known)?.id).toBe(fake[4].id)
    expect(await sounds.factorySoundKnown('factory:no-such-sound')).toBeUndefined()
    expect(library.asked).toBe(1)
  })

  it('answers for a sound of the bank at once, with nothing fetched', async () => {
    const { sounds } = await opened()
    const [bank] = sounds.FACTORY_SAMPLES
    expect((await sounds.factorySoundKnown(bank.url))?.id).toBe(bank.sound.id)
    expect(await sounds.factorySoundKnown('https://example.test/a.wav')).toBeUndefined()
    expect(library.asked).toBe(0)
  })

  it('waits for the packs before it says an id is no sound’s, for whoever names a sound by its id alone', async () => {
    const { sounds, fake } = await opened()
    const [bank] = sounds.FACTORY_SAMPLES
    // The bank's are known at once, and an id no factory sound or variant of one can have is none without asking: a made sound's, a take's, an upload's.
    expect(await sounds.factorySampleKnown(bank.id)).toBe(bank)
    for (const other of [41, -3, 2_000_000_000, 3_000_000_001]) {
      expect(sounds.isFactoryOrVariantSampleId(other)).toBe(false)
      expect(await sounds.factorySampleKnown(other)).toBeUndefined()
    }
    expect(library.asked).toBe(0)
    const sampleId = sounds.factorySampleId(fake[4])
    expect(sounds.isFactorySampleId(sampleId)).toBe(true)
    const known = sounds.factorySampleKnown(sampleId)
    expect(sounds.factorySample(sampleId)).toBeUndefined()
    expect((await known)?.url).toBe(`factory:${fake[4].id}`)
    expect(await sounds.factorySampleKnown(1_000_099_999)).toBeUndefined()
    expect(library.asked).toBe(1)
  })

  it('waits for the packs for a variant of a pack’s sound, named by its id alone', async () => {
    const { sounds, fake } = await opened()
    const variant = sounds.variantSampleId(fake[4], 7, { touch: 25 })
    expect(sounds.isFactoryOrVariantSampleId(variant)).toBe(true)
    const known = sounds.factorySampleKnown(variant)
    expect(sounds.factorySample(variant)).toBeUndefined()
    expect((await known)?.url).toBe(`factory:${fake[4].id}~7~0-0-0-25`)
    expect(library.asked).toBe(1)
  })

  it('tries again after a fetch that failed: the page was offline as it opened', async () => {
    const { sounds, fake } = await opened()
    library.fetch = () => Promise.reject(new Error('offline'))
    await expect(sounds.loadSoundPacks()).rejects.toThrow('offline')
    expect(await sounds.factorySoundKnown(`factory:${fake[0].id}`)).toBeUndefined()
    expect(await sounds.factorySampleKnown(sounds.factorySampleId(fake[0]))).toBeUndefined()
    expect(sounds.soundPacksArrived()).toBe(false)
    library.fetch = null
    expect((await sounds.factorySoundKnown(`factory:${fake[0].id}`))?.id).toBe(fake[0].id)
    expect(library.asked).toBe(4)
  })

  it('fetches nothing where no pack has sounds: they have arrived, all none of them', async () => {
    const { sounds } = await opened(0)
    expect(sounds.SOUND_PACKS).toEqual([])
    expect(sounds.soundPacksArrived()).toBe(true)
    expect(await sounds.loadSoundPacks()).toEqual([])
    expect(await sounds.factorySoundKnown('factory:no-such-sound')).toBeUndefined()
    expect(library.asked).toBe(0)
  })
})

describe('a variant of a factory sound', () => {
  const some = { chords: 10, speed: 0, pattern: 35, touch: 25 }
  const all = { chords: 100, speed: 100, pattern: 100, touch: 100 }

  it('has a sample id that says which sound, which seed and how much of each kind, and reads back', async () => {
    const { sounds } = await opened()
    const [sample] = sounds.FACTORY_SAMPLES
    const id = sounds.variantSampleId(sample.sound, 471, some)
    expect(sounds.variantOf(id)).toEqual({ number: sample.sound.number, seed: 471, amounts: some })
    expect(sounds.isVariantSampleId(id)).toBe(true)
    expect(sounds.variantSoundSampleId(id)).toBe(sample.id)
    expect(Number.isSafeInteger(id)).toBe(true)
    // Every seed and amount of the highest-numbered sound is still a number that holds exactly, and its own.
    const last = { ...sample.sound, number: 25_100 }
    const settings = [all, ...sounds.VARY_KINDS.map((kind) => ({ ...sounds.NO_VARY, [kind]: sounds.VARY_STEP }))]
    const ids = [1, sounds.VARIANT_SEEDS].flatMap((seed) => settings.map((amounts) => sounds.variantSampleId(last, seed, amounts)))
    expect(new Set(ids).size).toBe(ids.length)
    for (const each of ids) {
      expect(Number.isSafeInteger(each)).toBe(true)
      expect(sounds.variantOf(each)?.number).toBe(25_100)
    }
    // A kind left out is at 0.
    expect(sounds.variantOf(sounds.variantSampleId(sample.sound, 3, { touch: 25 }))?.amounts).toEqual({ ...sounds.NO_VARY, touch: 25 })
  })

  it('is the sound itself with every kind at 0', async () => {
    const { sounds } = await opened()
    const [sample] = sounds.FACTORY_SAMPLES
    expect(sounds.variantSampleId(sample.sound, 9, sounds.NO_VARY)).toBe(sample.id)
    expect(sounds.variantSampleId(sample.sound, 9, {})).toBe(sample.id)
    expect(sounds.variantSampleId(sample.sound, 9, { touch: Number.NaN })).toBe(sample.id)
    expect(sounds.variantOf(sample.id)).toBeNull()
    expect(sounds.isVariantSampleId(sample.id)).toBe(false)
    expect(sounds.variantSoundSampleId(sample.id)).toBeNull()
    expect(sounds.variesAtAll(sounds.NO_VARY)).toBe(false)
    expect(sounds.variesAtAll({ ...sounds.NO_VARY, speed: 5 })).toBe(true)
  })

  it('keeps its seed and amounts within what an id holds', async () => {
    const { sounds } = await opened()
    expect(sounds.clampVaryAmount(140)).toBe(100)
    expect(sounds.clampVaryAmount(-2)).toBe(0)
    // An amount is a step of five.
    expect(sounds.clampVaryAmount(24.6)).toBe(25)
    expect(sounds.clampVaryAmount(12)).toBe(10)
    expect(sounds.clampVaryAmounts({ chords: 33, touch: 250 })).toEqual({ chords: 35, speed: 0, pattern: 0, touch: 100 })
    expect(sounds.sameVary(some, { ...some })).toBe(true)
    expect(sounds.sameVary(some, { ...some, speed: 5 })).toBe(false)
    expect(sounds.clampVariantSeed(0)).toBe(sounds.VARIANT_SEEDS)
    expect(sounds.clampVariantSeed(sounds.VARIANT_SEEDS + 1)).toBe(1)
    expect(sounds.clampVariantSeed(Number.NaN)).toBe(1)
  })

  it('is not read from an id that holds an amount of a kind this build does not know', async () => {
    const { sounds } = await opened()
    const [sample] = sounds.FACTORY_SAMPLES
    const id = sounds.variantSampleId(sample.sound, 12, some)
    // The sixth place of the amounts is free for a kind to come: an id with something there is not ours to play.
    const levels = 100 / sounds.VARY_STEP + 1
    expect(sounds.variantOf(id + levels ** 5)).toBeNull()
    // Nor is it taken for a variant of the sound: a stroke that names it is read as the sound as listed.
    expect(sounds.variantSoundSampleId(id + levels ** 5)).toBeNull()
    expect(sounds.factorySample(id + levels ** 5)).toBeUndefined()
    // The fifth place says a chord, seven of them: a level past those was written by nothing here.
    expect(sounds.variantOf(id + 7 * levels ** 4)?.chord).toBe(sounds.CHORD_STEP_REACH)
    expect(sounds.variantOf(id + 8 * levels ** 4)).toBeNull()
    expect(sounds.factorySample(id + 8 * levels ** 4)).toBeUndefined()
  })

  it('is a sample of its own: the sound by name, another recipe under another id and url', async () => {
    const { sounds } = await opened()
    const sample = sounds.FACTORY_SAMPLES.find((each) => each.sound.phrase.notes.length > 2) ?? sounds.FACTORY_SAMPLES[0]
    const id = sounds.variantSampleId(sample.sound, 12, all)
    const variant = sounds.factorySample(id)
    expect(variant).toBeDefined()
    expect(variant?.id).toBe(id)
    expect(variant?.name).toBe(sample.name)
    expect(variant?.url).toBe(`${sample.url}~12~100-100-100-100`)
    expect(variant?.sound.id).toBe(`${sample.sound.id}~12~100-100-100-100`)
    expect(variant?.sound.number).toBe(sample.sound.number)
    expect(variant?.sound.durationSec).toBe(sample.sound.durationSec)
    expect(variant?.sound.phrase.notes).not.toEqual(sample.sound.phrase.notes)
    // Asked for again it is the same one, and its url names it too.
    expect(sounds.factorySample(id)).toBe(variant)
    expect(sounds.factorySoundFromUrl(variant?.url ?? '')).toBe(variant?.sound)
    // The sound's own url still names the sound.
    expect(sounds.factorySoundFromUrl(sample.url)).toBe(sample.sound)
    // What it does, said without rendering it.
    const does = sounds.variantChanges(id)
    expect(does).not.toBeNull()
    expect(Object.keys(does ?? {}).sort()).toEqual(['chordSteps', 'laterSec', 'octaves', 'rate', 'rests', 'swaps'])
    expect(sounds.variantChanges(sample.id)).toBeNull()
  })

  it('writes its amounts in its url in one order: chords, speed, pattern, touch', async () => {
    const { sounds } = await opened()
    const [sample] = sounds.FACTORY_SAMPLES
    expect(sounds.variantUrl(sample.url, { seed: 7, amounts: some })).toBe(`${sample.url}~7~10-0-35-25`)
    expect(sounds.factorySample(sounds.variantSampleId(sample.sound, 7, some))?.url).toBe(`${sample.url}~7~10-0-35-25`)
  })

  it('is not named by a url that is not one', async () => {
    const { sounds } = await opened()
    const [sample] = sounds.FACTORY_SAMPLES
    const tails = [
      '~',
      '~12',
      '~12~25',
      '~0~10-0-35-25',
      '~12~0-0-0-0',
      '~12~10-0-35',
      '~12~10-0-35-25-5',
      '~12~10-0-35-105',
      '~12~10-0-35-12',
      '~12~10-0-35-25~4',
      '~12~10-0-35-25~-4',
      '~12~10-0-35-25~+2',
      '~12~10-0-35-25~-0',
      '~12~10-0-35-25~2.0',
      '~12~10-0-35-25~',
      '~12~10-0-35-25~2~1',
      '~12~0-0-0-0~0',
      '~2~0-0-0-0~2',
      '~1e2~10-0-35-25',
      '~-4~10-0-35-25',
      `~${sounds.VARIANT_SEEDS + 1}~10-0-35-25`,
    ]
    for (const tail of tails) expect(sounds.factorySoundFromUrl(`${sample.url}${tail}`), tail).toBeUndefined()
    expect(sounds.factorySoundFromUrl('factory:no-such-sound~12~10-0-35-25')).toBeUndefined()
  })

  it('says a chord in a place of its own, and reads back with it', async () => {
    const { sounds } = await opened()
    const [sample] = sounds.FACTORY_SAMPLES
    const base = sounds.variantSampleId(sample.sound, 471, some)
    const steps = [-3, -2, -1, 0, 1, 2, 3]
    const ids = steps.map((step) => sounds.variantSampleId(sample.sound, 471, some, step))
    // Seven ids of their own, none of them the variant with its chord left to the seed.
    expect(new Set([base, ...ids]).size).toBe(8)
    for (const [index, id] of ids.entries()) {
      expect(sounds.variantOf(id)).toEqual({ number: sample.sound.number, seed: 471, amounts: some, chord: steps[index] })
      expect(Number.isSafeInteger(id)).toBe(true)
      expect(sounds.variantSoundSampleId(id)).toBe(sample.id)
      // The variant it is a chord of: the same seed and amounts.
      expect(sounds.variantWithoutChord(id)).toBe(base)
      expect(sounds.variantOnChord(sample.id, base, steps[index])).toBe(id)
    }
    // A variant whose chord was never said has nothing in that place: it is the id it always was.
    expect(sounds.variantOf(base)).toEqual({ number: sample.sound.number, seed: 471, amounts: some })
    expect(sounds.variantWithoutChord(base)).toBe(base)
    // A chord past the reach is the furthest one that way; what is no number is the sound's own.
    expect(sounds.variantSampleId(sample.sound, 471, some, 9)).toBe(ids[6])
    expect(sounds.variantSampleId(sample.sound, 471, some, -9)).toBe(ids[0])
    expect(sounds.variantSampleId(sample.sound, 471, some, Number.NaN)).toBe(ids[3])
    expect(sounds.clampChordStep(2.4)).toBe(2)
    expect(Object.is(sounds.clampChordStep(-0.2), 0)).toBe(true)
    // The highest-numbered sound, the last seed, every kind full and the furthest chord still hold exactly.
    const last = { ...sample.sound, number: 25_100 }
    const far = sounds.variantSampleId(last, sounds.VARIANT_SEEDS, all, 3)
    expect(Number.isSafeInteger(far)).toBe(true)
    expect(sounds.variantOf(far)).toEqual({ number: 25_100, seed: sounds.VARIANT_SEEDS, amounts: all, chord: 3 })
  })

  it('on a said chord with every kind at 0 is the sound moved there, under one seed, and its own chord is the sound', async () => {
    const { sounds } = await opened()
    const [sample] = sounds.FACTORY_SAMPLES
    const moved = sounds.variantSampleId(sample.sound, 9, sounds.NO_VARY, 2)
    expect(moved).not.toBe(sample.id)
    // No seed has anything to draw, so every seed is the one id.
    expect(sounds.variantSampleId(sample.sound, 471, {}, 2)).toBe(moved)
    expect(sounds.variantOf(moved)).toEqual({ number: sample.sound.number, seed: 1, amounts: sounds.NO_VARY, chord: 2 })
    expect(sounds.variantOnChord(sample.id, undefined, 2)).toBe(moved)
    // The variant it is a chord of is the sound as listed.
    expect(sounds.variantWithoutChord(moved)).toBeUndefined()
    // Its own chord, said or not, is the sound itself.
    expect(sounds.variantSampleId(sample.sound, 9, sounds.NO_VARY, 0)).toBe(sample.id)
    expect(sounds.variantOnChord(sample.id, undefined, 0)).toBe(sample.id)
    // A sample that is no variant has no variant to give back.
    expect(sounds.variantWithoutChord(sample.id)).toBeNull()
    // An id with a chord under another seed, or with its own chord, at 0 in every kind was written by nothing here.
    const levels = 100 / sounds.VARY_STEP + 1
    expect(sounds.variantOf(moved + levels ** 6)).toBeNull()
    expect(sounds.variantOf(moved - 2 * levels ** 4)).toBeNull()
  })

  it('is put on a chord from the numbers alone, and only for the sound it is a variant of', async () => {
    const { sounds } = await opened()
    const [sample, other] = sounds.FACTORY_SAMPLES
    const base = sounds.variantSampleId(sample.sound, 12, some)
    // A variant of another sound, a variant that already says a chord, and what is no factory sound.
    expect(sounds.variantOnChord(other.id, base, 2)).toBeNull()
    expect(sounds.variantOnChord(sample.id, sounds.variantSampleId(sample.sound, 12, some, 1), 2)).toBeNull()
    expect(sounds.variantOnChord(7, undefined, 2)).toBeNull()
    expect(sounds.variantOnChord(sample.id, 7, 2)).toBeNull()
    // The same id as the one made from the sound, whatever has arrived: a pack's sound that is not here yet too.
    const unfetched = sounds.FACTORY_SAMPLES[0].id + 20_000
    const ahead = sounds.variantOnChord(unfetched, undefined, -3)
    expect(sounds.variantOf(ahead ?? 0)).toEqual({ number: unfetched - sounds.FACTORY_SAMPLES[0].id + sample.sound.number, seed: 1, amounts: sounds.NO_VARY, chord: -3 })
    expect(sounds.variantSoundSampleId(ahead ?? 0)).toBe(unfetched)
  })

  it('on a said chord is a sample of its own, with the chord at the end of its url', async () => {
    const { sounds, dsp } = await opened()
    const sample = sounds.FACTORY_SAMPLES.find((each) => dsp.chordMoves(each.sound).includes(2)) ?? sounds.FACTORY_SAMPLES[0]
    const base = sounds.variantSampleId(sample.sound, 12, some)
    const id = sounds.variantOnChord(sample.id, base, 2) ?? 0
    const variant = sounds.factorySample(id)
    expect(variant?.id).toBe(id)
    expect(variant?.name).toBe(sample.name)
    expect(variant?.url).toBe(`${sample.url}~12~10-0-35-25~2`)
    expect(variant?.sound.durationSec).toBe(sample.sound.durationSec)
    // The library's own answer for that seed, those amounts and that chord.
    expect(variant?.sound.phrase).toEqual(dsp.varySound(sample.sound, { seed: 12, chords: 0.1, speed: 0, pattern: 0.35, touch: 0.25, chord: 2 }).phrase)
    expect(sounds.variantChanges(id)?.chordSteps).toBe(2)
    expect(sounds.factorySoundFromUrl(variant?.url ?? '')).toBe(variant?.sound)
    // The sound as listed on that chord: one seed, every kind at 0.
    const moved = sounds.factorySample(sounds.variantOnChord(sample.id, undefined, 2) ?? 0)
    expect(moved?.url).toBe(`${sample.url}~1~0-0-0-0~2`)
    expect(moved?.sound.phrase).toEqual(dsp.varySound(sample.sound, { seed: 1, chords: 0, speed: 0, pattern: 0, touch: 0, chord: 2 }).phrase)
    expect(moved?.sound.phrase.notes).not.toEqual(sample.sound.phrase.notes)
    expect(sounds.factorySoundFromUrl(moved?.url ?? '')).toBe(moved?.sound)
    // The variant's own chord said: `~0`, and another sample than the variant whose seed drew its chord.
    expect(sounds.variantUrl(sample.url, { seed: 12, amounts: some, chord: 0 })).toBe(`${sample.url}~12~10-0-35-25~0`)
    expect(sounds.variantUrl(sample.url, { seed: 12, amounts: some, chord: -3 })).toBe(`${sample.url}~12~10-0-35-25~-3`)
    expect(sounds.factorySoundFromUrl(`${sample.url}~12~10-0-35-25~0`)).toBe(sounds.factorySample(sounds.variantOnChord(sample.id, base, 0) ?? 0)?.sound)
  })

  it('of a pack’s sound is there once the packs have arrived, and waited for until then', async () => {
    const { sounds, fake } = await opened()
    const sound = fake[0]
    const id = sounds.variantSampleId(sound, 7, some)
    const url = sounds.variantUrl(sounds.factorySoundUrl(sound), { seed: 7, amounts: some })
    expect(sounds.factorySample(id)).toBeUndefined()
    expect(sounds.factorySoundFromUrl(url)).toBeUndefined()
    const known = await sounds.factorySoundKnown(url)
    expect(known?.id).toBe(`${sound.id}~7~10-0-35-25`)
    expect(sounds.factorySample(id)?.sound).toBe(known)
  })
})

describe('a factory sound written wholly in the bass', () => {
  const byNumber = (sounds: Awaited<ReturnType<typeof opened>>['sounds'], number: number) =>
    sounds.FACTORY_SAMPLES.find((sample) => sample.sound.number === number)!

  it('is told by its notes: none over E3 and one under C3, on an instrument that has pitches, in audio of its own', async () => {
    const { sounds } = await opened()
    for (const sample of sounds.FACTORY_SAMPLES) {
      const { sound } = sample
      const pitched = !sound.kit && sound.source === undefined && sound.phrase.notes.length > 0
      const low = sound.phrase.notes.every((note) => note.note <= 52)
      const reaches = sound.phrase.notes.some((note) => note.note < 48)
      expect(sounds.isBassSound(sample.id), sound.id).toBe(pitched && low && reaches)
    }
    // The bank's bass (201 to 268) is bass, all but a sound that is played up the neck, from C3: low, and no bass.
    const upTheNeck: number[] = []
    for (let number = 201; number <= 268; number += 1) {
      const sample = byNumber(sounds, number)
      if (sample.sound.phrase.notes.every((note) => note.note >= 48)) upTheNeck.push(number)
      else expect(sounds.isBassSound(sample.id), String(number)).toBe(true)
    }
    expect(upTheNeck).toEqual([261])
    for (const number of upTheNeck) expect(sounds.isBassSound(byNumber(sounds, number).id), String(number)).toBe(false)
    // A pad that climbs out of the bass is not, however low it starts; nor is a loop on a kit, whose low notes are drums.
    const climbs = sounds.FACTORY_SAMPLES.find(
      ({ sound }) => !sound.kit && sound.phrase.notes.some((note) => note.note <= 45) && sound.phrase.notes.some((note) => note.note > 52),
    )!
    expect(sounds.isBassSound(climbs.id), climbs.sound.id).toBe(false)
    const onAKit = sounds.FACTORY_SAMPLES.find(({ sound }) => sound.kit)!
    expect(sounds.isBassSound(onAKit.id), onAKit.sound.id).toBe(false)
  })

  it('is told by a variant\u2019s id too, and is no id that is not a factory sound\u2019s', async () => {
    const { sounds } = await opened()
    const line = byNumber(sounds, 251)
    expect(sounds.isBassSound(sounds.variantSampleId(line.sound, 7, { touch: 25 }))).toBe(true)
    for (const other of [41, -3, 0, 2_000_000_000, 1_000_099_999, Number.NaN]) {
      expect(sounds.isBassSound(other), String(other)).toBe(false)
    }
  })
})

describe('a factory sound that keeps time', () => {
  /** The first sound of the bank with a tempo of its own (a pulse, a drum loop), and the first with none. */
  const pair = (sounds: Awaited<ReturnType<typeof opened>>['sounds']) => ({
    timed: sounds.FACTORY_SAMPLES.find((sample) => sample.sound.bpm !== undefined)!,
    plain: sounds.FACTORY_SAMPLES.find((sample) => sample.sound.bpm === undefined)!,
  })

  it('is told from one with no beat to it by its sample id', async () => {
    const { sounds } = await opened()
    const { timed, plain } = pair(sounds)
    expect(sounds.keepsTime(timed.id)).toBe(true)
    expect(sounds.keepsTime(plain.id)).toBe(false)
    // Every sound of the bank is one or the other by its recipe, and by nothing else.
    for (const sample of sounds.FACTORY_SAMPLES) {
      expect(sounds.keepsTime(sample.id), sample.sound.id).toBe(sample.sound.bpm !== undefined)
    }
  })

  it('says no tempo on a row or a stroke: it is at the piece\u2019s, which the page does not show', async () => {
    const { sounds } = await opened()
    const { timed, plain } = pair(sounds)
    const found = { bpm: 95.6 }
    expect(sounds.shownBpm(timed.id, found)).toBeNull()
    expect(sounds.shownBpm(sounds.variantSampleId(timed.sound, 7, { touch: 25 }), found)).toBeNull()
    // Every other sound says the tempo found in its audio, to the whole beat, and nothing where none was found.
    expect(sounds.shownBpm(plain.id, found)).toBe(96)
    expect(sounds.shownBpm(42, found)).toBe(96)
    expect(sounds.shownBpm(42, null)).toBeNull()
    expect(sounds.shownBpm(42, undefined)).toBeNull()
  })

  it('is told by a variant\u2019s id too: a variant keeps time when its sound does', async () => {
    const { sounds } = await opened()
    const { timed, plain } = pair(sounds)
    const ofTimed = sounds.variantSampleId(timed.sound, 7, { touch: 25 })
    const ofPlain = sounds.variantSampleId(plain.sound, 7, { touch: 25 })
    expect(sounds.keepsTime(ofTimed)).toBe(true)
    expect(sounds.keepsTime(ofPlain)).toBe(false)
    // The variant's own recipe still says the tempo it is written at: that is what it is rendered from (render-jobs.ts).
    expect(sounds.factorySample(ofTimed)?.sound.bpm).toBe(timed.sound.bpm)
    expect(sounds.factorySample(ofPlain)?.sound.bpm).toBeUndefined()
  })

  it('is not an id that is no factory sound\u2019s', async () => {
    const { sounds } = await opened()
    const { timed } = pair(sounds)
    // An upload, a file of this computer, a made sound, a take, a number of the bank's range no sound has, and no number at all.
    for (const other of [41, -3, 0, 2_000_000_000, 3_000_000_001, 1_000_099_999, Number.NaN]) {
      expect(sounds.keepsTime(other), String(other)).toBe(false)
    }
    // Nor a variant of a sound nothing knows, though its id reads as a variant's.
    const unknown = sounds.variantSampleId({ ...timed.sound, number: 25_100 }, 7, { touch: 25 })
    expect(sounds.variantOf(unknown)).not.toBeNull()
    expect(sounds.keepsTime(unknown)).toBe(false)
  })

  it('and ends is told from a loop: a tempo of its own and nothing folded over its start', async () => {
    const { sounds } = await opened()
    // A fill and a rise, which keep time and end; a groove, which keeps time and comes round; a single hit and a pad, which keep none.
    const byNumber = (number: number) => sounds.FACTORY_SAMPLES.find((sample) => sample.sound.number === number)!
    const [fill, rise, groove, hit] = [437, 471, 401, 451].map(byNumber)
    const pad = sounds.FACTORY_SAMPLES.find((sample) => sample.sound.bpm === undefined && sample.sound.loopCrossfadeSec !== undefined)!
    for (const sample of [fill, rise]) {
      expect(sounds.keepsTime(sample.id), sample.name).toBe(true)
      expect(sounds.endsInTime(sample.id), sample.name).toBe(true)
      // A variant of one ends as it does.
      expect(sounds.endsInTime(sounds.variantSampleId(sample.sound, 7, { touch: 25 })), sample.name).toBe(true)
    }
    for (const sample of [groove, hit, pad]) {
      expect(sounds.endsInTime(sample.id), sample.name).toBe(false)
      expect(sounds.endsInTime(sounds.variantSampleId(sample.sound, 7, { touch: 25 })), sample.name).toBe(false)
    }
    // Every sound of the bank is one or the other by its recipe, and by nothing else.
    const ending = sounds.FACTORY_SAMPLES.filter((sample) => sounds.endsInTime(sample.id))
    for (const sample of sounds.FACTORY_SAMPLES) {
      expect(sounds.endsInTime(sample.id), sample.sound.id).toBe(sample.sound.bpm !== undefined && sample.sound.loopCrossfadeSec === undefined)
    }
    // Each is whole bars at the tempo it is written at, so it can end on a bar line: the bank has some, and no loop among them.
    expect(ending.length).toBeGreaterThan(0)
    for (const { sound } of ending) {
      const bars = sound.durationSec / ((60 / sound.bpm!) * 4)
      expect(bars, sound.id).toBeCloseTo(Math.round(bars), 9)
      expect(bars, sound.id).toBeGreaterThanOrEqual(1)
    }
    // Nor is it an id that is no factory sound's.
    for (const other of [41, -3, 0, 2_000_000_000, 3_000_000_001, 1_000_099_999, Number.NaN]) expect(sounds.endsInTime(other), String(other)).toBe(false)
  })

  it('shows a sound that keeps time as the kind its recipe names, whatever was read from its render', async () => {
    const { sounds } = await opened()
    const byNumber = (number: number) => sounds.FACTORY_SAMPLES.find((sample) => sample.sound.number === number)!
    const read = (kind: FactorySound['kind']) => ({ peaks: null, durationSec: 2, analysis: { kind, onsetsSec: [0], tempo: null, loop: false } })
    // Swung hats that come round, read alone as a single hit, and a fill that ends in a roll, read as a texture: both are beats.
    const [hats, fill] = [423, 438].map(byNumber)
    expect(hats.sound.kind).toBe('beat')
    expect(sounds.lookAsListed(hats.id, read('oneshot'))).toEqual(read('beat'))
    expect(sounds.lookAsListed(fill.id, read('texture'))).toEqual(read('beat'))
    // A variant of one is the sound played once more: the same kind.
    expect(sounds.lookAsListed(sounds.variantSampleId(hats.sound, 7, { touch: 25 }), read('oneshot')).analysis.kind).toBe('beat')
    // What was read is left as it was: the look given in is not changed, and the rest of it is kept.
    const given = read('oneshot')
    const shown = sounds.lookAsListed(hats.id, given)
    expect(given.analysis.kind).toBe('oneshot')
    expect(shown).not.toBe(given)
    expect(shown.analysis.onsetsSec).toBe(given.analysis.onsetsSec)
    // One that was read as its recipe has it, one with nothing read, and a sound that keeps no time come back as they are.
    const same = read('beat')
    expect(sounds.lookAsListed(hats.id, same)).toBe(same)
    const unread = { peaks: null, durationSec: 2, analysis: null }
    expect(sounds.lookAsListed(hats.id, unread)).toBe(unread)
    const pad = sounds.FACTORY_SAMPLES.find((sample) => sample.sound.bpm === undefined && sample.sound.kind === 'pad')!
    const heard = read('texture')
    expect(sounds.lookAsListed(pad.id, heard)).toBe(heard)
    // Nor is anything changed for an id that is no factory sound's: a take, a file.
    expect(sounds.lookAsListed(41, heard)).toBe(heard)
  })

  it('lays a stroke by its listed length, and any other sound by its loaded audio or not at all', async () => {
    const { sounds } = await opened()
    const { timed, plain } = pair(sounds)
    // The listed length is the one at the tempo of the piece; the loaded audio may still be the tempo before's.
    expect(sounds.laidDurationSec(timed.id, 4, 5)).toBe(5)
    expect(sounds.laidDurationSec(timed.id, undefined, 5)).toBe(5)
    expect(sounds.laidDurationSec(timed.id, 4, null)).toBe(4)
    expect(sounds.laidDurationSec(timed.id, undefined, undefined)).toBeNull()
    expect(sounds.laidDurationSec(sounds.variantSampleId(timed.sound, 7, { touch: 25 }), 4, 5)).toBe(5)
    // A sound with no beat is laid by its audio once that is read: the length it is listed with is not handed on as its audio's.
    expect(sounds.laidDurationSec(plain.id, 4, 5)).toBe(4)
    expect(sounds.laidDurationSec(plain.id, undefined, 5)).toBeNull()
  })

  it('is held by the piece at its length at the tempo of the piece, whatever audio is loaded', async () => {
    const { sounds } = await opened()
    const { timed, plain } = pair(sounds)
    const written = timed.sound.durationSec
    const variant = sounds.variantSampleId(timed.sound, 7, { touch: 25 })
    // As many beats long at any tempo: at 96 a loop written at 120 is a quarter longer.
    expect(sounds.timedDurationSec(timed.id, 120)).toBe(written)
    expect(sounds.timedDurationSec(timed.id, 96)).toBeCloseTo(written * 1.25, 9)
    expect(sounds.timedDurationSec(variant, 96)).toBeCloseTo(written * 1.25, 9)
    expect(sounds.timedDurationSec(plain.id, 96)).toBeUndefined()
    expect(sounds.timedDurationSec(42, 96)).toBeUndefined()
    expect(sounds.timedDurationSec(timed.id, 0)).toBeUndefined()
    // The tempo has moved to 96 and the render of 120 is still what the engine holds: the piece is not told its length.
    expect(sounds.heldDurationSec(96, timed.id, written)).toBeCloseTo(written * 1.25, 9)
    expect(sounds.heldDurationSec(96, variant, written)).toBeCloseTo(written * 1.25, 9)
    // Nothing is held for a sound with no audio yet, and every other sound is as long as its audio.
    expect(sounds.heldDurationSec(96, timed.id, undefined)).toBeNull()
    expect(sounds.heldDurationSec(96, plain.id, 7.5)).toBe(7.5)
    expect(sounds.heldDurationSec(96, plain.id, undefined)).toBeNull()
  })

  it('of a pack is known to keep time once the packs have arrived, and not before', async () => {
    const { sounds, fake } = await opened()
    const { timed } = pair(sounds)
    // A pack's drum loop: a recipe of the bank that keeps time, under an id and a number of the pack's.
    const packed: FactorySound = { ...timed.sound, id: `${fake[0].pack}-test-9`, number: 1009, pack: fake[0].pack }
    library.fetch = () => Promise.resolve([...fake, packed])
    const sampleId = sounds.factorySampleId(packed)
    const variant = sounds.variantSampleId(packed, 7, { touch: 25 })
    expect(sounds.keepsTime(sampleId)).toBe(false)
    await sounds.loadSoundPacks()
    expect(sounds.keepsTime(sampleId)).toBe(true)
    expect(sounds.keepsTime(variant)).toBe(true)
    expect(sounds.keepsTime(sounds.factorySampleId(fake[0]))).toBe(fake[0].bpm !== undefined)
  })

  it('and ends is told for a pack\u2019s sound by its recipe too: one with no tempo of its own is never one', async () => {
    const { sounds, fake } = await opened()
    const fill = sounds.FACTORY_SAMPLES.find((sample) => sample.sound.number === 437)!
    // A pack's fill: the bank's recipe under an id and a number of the pack's.
    const packed: FactorySound = { ...fill.sound, id: `${fake[0].pack}-test-9`, number: 1009, pack: fake[0].pack }
    library.fetch = () => Promise.resolve([...fake, packed])
    expect(sounds.endsInTime(sounds.factorySampleId(packed))).toBe(false)
    await sounds.loadSoundPacks()
    expect(sounds.endsInTime(sounds.factorySampleId(packed))).toBe(true)
    // Every other sound of the packs is told by the same two words of its recipe, and none here has a tempo.
    for (const sound of fake) {
      expect(sounds.endsInTime(sounds.factorySampleId(sound)), sound.id).toBe(sound.bpm !== undefined && sound.loopCrossfadeSec === undefined)
    }
    expect(fake.some((sound) => sound.bpm === undefined)).toBe(true)
  })

  describe('and how long one pass of it is known to be', () => {
    it('is the length it is listed with before the length of the audio that is loaded, as it is for a variant of it', async () => {
      const { sounds } = await opened()
      const { timed } = pair(sounds)
      // The list says its length at the tempo of now; what is loaded may still be the render for the tempo before.
      expect(sounds.knownDurationSec(timed.id, 4, 6)).toBe(6)
      expect(sounds.knownDurationSec(sounds.variantSampleId(timed.sound, 7, { touch: 25 }), 4, 6)).toBe(6)
    })

    it('is the length of the loaded audio before the listed one for every other sound', async () => {
      const { sounds } = await opened()
      const { plain } = pair(sounds)
      // A sound with no beat, a variant of one, an upload, a made sound: the audio is the sound, and the list may be a guess.
      for (const other of [plain.id, sounds.variantSampleId(plain.sound, 7, { touch: 25 }), 41, 2_000_000_000]) {
        expect(sounds.knownDurationSec(other, 4, 6), String(other)).toBe(4)
      }
    })

    it('is whichever of the two there is when the other is missing, and nothing when both are', async () => {
      const { sounds } = await opened()
      const { timed, plain } = pair(sounds)
      for (const id of [timed.id, plain.id, 41]) {
        expect(sounds.knownDurationSec(id, 4, undefined), String(id)).toBe(4)
        // A list that says null has no length to give (a file not yet decoded): that is no length, not one of nothing.
        expect(sounds.knownDurationSec(id, 4, null), String(id)).toBe(4)
        expect(sounds.knownDurationSec(id, undefined, 6), String(id)).toBe(6)
        expect(sounds.knownDurationSec(id, undefined, undefined), String(id)).toBeUndefined()
        expect(sounds.knownDurationSec(id, undefined, null), String(id)).toBeUndefined()
      }
    })

    it('goes by the list for a pack’s sound that keeps time only once the packs have arrived', async () => {
      const { sounds, fake } = await opened()
      const { timed } = pair(sounds)
      const packed: FactorySound = { ...timed.sound, id: `${fake[0].pack}-test-9`, number: 1009, pack: fake[0].pack }
      library.fetch = () => Promise.resolve([...fake, packed])
      const sampleId = sounds.factorySampleId(packed)
      // Not yet known to keep time, it is taken as any other sound is.
      expect(sounds.knownDurationSec(sampleId, 4, 6)).toBe(4)
      await sounds.loadSoundPacks()
      expect(sounds.knownDurationSec(sampleId, 4, 6)).toBe(6)
    })
  })
})
