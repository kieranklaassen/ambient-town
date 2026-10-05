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
    // The fifth place of the amounts is free for a kind to come: an id with something there is not ours to play.
    const levels = 100 / sounds.VARY_STEP + 1
    expect(sounds.variantOf(id + levels ** 4)).toBeNull()
    // Nor is it taken for a variant of the sound: a stroke that names it is read as the sound as listed.
    expect(sounds.variantSoundSampleId(id + levels ** 4)).toBeNull()
    expect(sounds.factorySample(id + levels ** 4)).toBeUndefined()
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
      '~12~10-0-35-25~3',
      '~1e2~10-0-35-25',
      '~-4~10-0-35-25',
      `~${sounds.VARIANT_SEEDS + 1}~10-0-35-25`,
    ]
    for (const tail of tails) expect(sounds.factorySoundFromUrl(`${sample.url}${tail}`), tail).toBeUndefined()
    expect(sounds.factorySoundFromUrl('factory:no-such-sound~12~10-0-35-25')).toBeUndefined()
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
