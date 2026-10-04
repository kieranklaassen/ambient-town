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

  it('tries again after a fetch that failed: the page was offline as it opened', async () => {
    const { sounds, fake } = await opened()
    library.fetch = () => Promise.reject(new Error('offline'))
    await expect(sounds.loadSoundPacks()).rejects.toThrow('offline')
    expect(await sounds.factorySoundKnown(`factory:${fake[0].id}`)).toBeUndefined()
    expect(sounds.soundPacksArrived()).toBe(false)
    library.fetch = null
    expect((await sounds.factorySoundKnown(`factory:${fake[0].id}`))?.id).toBe(fake[0].id)
    expect(library.asked).toBe(3)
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
  it('has a sample id that says which sound, which seed and how much, and reads back', async () => {
    const { sounds } = await opened()
    const [sample] = sounds.FACTORY_SAMPLES
    const id = sounds.variantSampleId(sample.sound, 4711, 25)
    expect(sounds.variantOf(id)).toEqual({ number: sample.sound.number, seed: 4711, amount: 25 })
    expect(sounds.isVariantSampleId(id)).toBe(true)
    expect(sounds.variantSoundSampleId(id)).toBe(sample.id)
    expect(Number.isSafeInteger(id)).toBe(true)
    // Every seed and amount of the highest-numbered sound is still a number that holds exactly, and its own.
    const last = { ...sample.sound, number: 25_100 }
    const ids = [1, sounds.VARIANT_SEEDS].flatMap((seed) => [1, 100].map((amount) => sounds.variantSampleId(last, seed, amount)))
    expect(new Set(ids).size).toBe(4)
    for (const each of ids) expect(Number.isSafeInteger(each)).toBe(true)
  })

  it('is the sound itself at an amount of 0', async () => {
    const { sounds } = await opened()
    const [sample] = sounds.FACTORY_SAMPLES
    expect(sounds.variantSampleId(sample.sound, 9, 0)).toBe(sample.id)
    expect(sounds.variantSampleId(sample.sound, 9, Number.NaN)).toBe(sample.id)
    expect(sounds.variantOf(sample.id)).toBeNull()
    expect(sounds.isVariantSampleId(sample.id)).toBe(false)
    expect(sounds.variantSoundSampleId(sample.id)).toBeNull()
  })

  it('keeps its seed and amount within what an id holds', async () => {
    const { sounds } = await opened()
    expect(sounds.clampVaryAmount(140)).toBe(100)
    expect(sounds.clampVaryAmount(-2)).toBe(0)
    expect(sounds.clampVaryAmount(24.6)).toBe(25)
    expect(sounds.clampVariantSeed(0)).toBe(sounds.VARIANT_SEEDS)
    expect(sounds.clampVariantSeed(sounds.VARIANT_SEEDS + 1)).toBe(1)
    expect(sounds.clampVariantSeed(Number.NaN)).toBe(1)
  })

  it('is a sample of its own: the sound by name, another recipe under another id and url', async () => {
    const { sounds } = await opened()
    const sample = sounds.FACTORY_SAMPLES.find((each) => each.sound.phrase.notes.length > 2) ?? sounds.FACTORY_SAMPLES[0]
    const id = sounds.variantSampleId(sample.sound, 12, 100)
    const variant = sounds.factorySample(id)
    expect(variant).toBeDefined()
    expect(variant?.id).toBe(id)
    expect(variant?.name).toBe(sample.name)
    expect(variant?.url).toBe(`${sample.url}~12~100`)
    expect(variant?.sound.id).toBe(`${sample.sound.id}~12~100`)
    expect(variant?.sound.number).toBe(sample.sound.number)
    expect(variant?.sound.durationSec).toBe(sample.sound.durationSec)
    expect(variant?.sound.phrase.notes).not.toEqual(sample.sound.phrase.notes)
    // Asked for again it is the same one, and its url names it too.
    expect(sounds.factorySample(id)).toBe(variant)
    expect(sounds.factorySoundFromUrl(variant?.url ?? '')).toBe(variant?.sound)
    // The sound's own url still names the sound.
    expect(sounds.factorySoundFromUrl(sample.url)).toBe(sample.sound)
  })

  it('is not named by a url that is not one', async () => {
    const { sounds } = await opened()
    const [sample] = sounds.FACTORY_SAMPLES
    for (const tail of ['~', '~0~25', '~12', '~12~0', '~12~101', '~12~25~3', '~1e2~25', '~-4~25', `~${sounds.VARIANT_SEEDS + 1}~25`]) {
      expect(sounds.factorySoundFromUrl(`${sample.url}${tail}`), tail).toBeUndefined()
    }
    expect(sounds.factorySoundFromUrl('factory:no-such-sound~12~25')).toBeUndefined()
  })

  it('of a pack\u2019s sound is there once the packs have arrived, and waited for until then', async () => {
    const { sounds, fake } = await opened()
    const sound = fake[0]
    const id = sounds.variantSampleId(sound, 7, 40)
    const url = sounds.variantUrl(sounds.factorySoundUrl(sound), { seed: 7, amount: 40 })
    expect(sounds.factorySample(id)).toBeUndefined()
    expect(sounds.factorySoundFromUrl(url)).toBeUndefined()
    const known = await sounds.factorySoundKnown(url)
    expect(known?.id).toBe(`${sound.id}~7~40`)
    expect(sounds.factorySample(id)?.sound).toBe(known)
  })
})
