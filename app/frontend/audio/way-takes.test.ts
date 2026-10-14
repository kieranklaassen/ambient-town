import { describe, expect, it, vi } from 'vitest'

import type { FactorySound, PhraseNote } from '@kieranklaassen/live-mix/dsp'

import { fakeSoundPacks } from '../test/fake-sound-packs'

vi.mock('@kieranklaassen/live-mix/dsp', async (importOriginal) => {
  const original = await importOriginal<typeof import('@kieranklaassen/live-mix/dsp')>()
  const { fakeSoundPacks: fake } = await import('../test/fake-sound-packs')
  return {
    ...original,
    FACTORY_PACKS: fake(original).FACTORY_PACKS,
    loadFactoryPackSounds: () => Promise.resolve(fake(original).sounds),
  }
})

/** The modules as a page that has just opened has them: no pass is known yet. */
async function opened() {
  vi.resetModules()
  const dsp = await import('@kieranklaassen/live-mix/dsp')
  const sounds = await import('./factory-sounds')
  const takes = await import('./way-takes')
  const jobs = await import('./render-jobs')
  return { dsp, sounds, takes, jobs, fake: fakeSoundPacks(dsp).sounds }
}

const notesKey = (notes: readonly PhraseNote[]): string =>
  JSON.stringify(notes.map((note) => [note.atSec, note.durSec, note.note, note.gain ?? null]))

/** What Vary stands at until somebody moves it (pages/live/stroke-variants.ts). */
const DEFAULT_VARY = { chords: 40, speed: 25, pattern: 50, touch: 50 }

describe('the url of a pass of a way', () => {
  it('is read back to the audio it plays, the way, the seed, how far and which pass', async () => {
    const { takes } = await opened()
    const base = 'factory:soft-pad-fmaj7~12~10-0-35-25~-2'
    const url = takes.wayTakeUrl(base, { way: 'leave-one-out', seed: -7, far: 50, take: 3 })
    expect(url).toBe('factory:soft-pad-fmaj7~12~10-0-35-25~-2@leave-one-out@-7@50@3')
    expect(takes.readWayTakeUrl(url)).toEqual({ baseUrl: base, way: 'leave-one-out', seed: -7, far: 50, take: 3 })
  })

  it('is read as nothing where a part of it is broken, and where it is another kind of url', async () => {
    const { takes } = await opened()
    const read = takes.readWayTakeUrl
    expect(read('factory:soft-pad-fmaj7')).toBeNull()
    expect(read('factory:soft-pad-fmaj7@rising@1@50')).toBeNull()
    expect(read('factory:soft-pad-fmaj7@rising@1@50@0@0')).toBeNull()
    expect(read('factory:soft-pad-fmaj7@Rising@1@50@0')).toBeNull()
    expect(read('factory:soft-pad-fmaj7@rising@1.5@50@0')).toBeNull()
    expect(read('factory:soft-pad-fmaj7@rising@01@50@0')).toBeNull()
    expect(read('factory:soft-pad-fmaj7@rising@1@101@0')).toBeNull()
    expect(read('factory:soft-pad-fmaj7@rising@1@50@-1')).toBeNull()
    expect(read('factory:soft-pad-fmaj7@rising@1@50@64')).toBeNull()
    expect(read('made:2000000001@rising@1@50@0')).toBeNull()
    expect(read('https://example.test/a@rising@1@50@0')).toBeNull()
  })

  it('leaves a variant url with a part too many as unreadable as it was', async () => {
    const { sounds } = await opened()
    const [sample] = sounds.FACTORY_SAMPLES
    const variant = sounds.variantUrl(sample.url, { seed: 3, amounts: { chords: 10, speed: 0, pattern: 35, touch: 25 }, chord: 2 })
    expect(sounds.factorySoundFromUrl(variant)).toBeDefined()
    expect(sounds.factorySoundFromUrl(`${variant}~9`)).toBeUndefined()
  })
})

describe('the sample id of a pass of a way', () => {
  const url = 'factory:soft-pad-fmaj7@rising@1@50@0'

  it('is the same number for the same url on every call and every build, in a range no other sample has', async () => {
    const first = await opened()
    const id = first.takes.wayTakeSampleId(url)
    expect(id).toBe(first.takes.wayTakeSampleId(url))
    // Written down: a held piece names a pass by this number, so no build may come to another.
    expect(id).toBe(232_679_946_974_804)
    const second = await opened()
    expect(second.takes.wayTakeSampleId(url)).toBe(id)
    const { takes, sounds } = second
    const ids = Array.from({ length: 400 }, (_, take) => takes.wayTakeSampleId(takes.wayTakeUrl('factory:soft-pad-fmaj7', { way: 'rising', seed: take, far: take % 101, take: take % 8 })))
    expect(new Set(ids).size).toBe(ids.length)
    for (const each of ids) {
      expect(each).not.toBeNull()
      expect(Number.isSafeInteger(each)).toBe(true)
      expect(each!).toBeGreaterThanOrEqual(4_000_000_000)
      expect(each!).toBeLessThan(sounds.VARIANT_SAMPLE_ID_BASE)
      expect(takes.isWayTakeSampleId(each!)).toBe(true)
      expect(sounds.variantOf(each!)).toBeNull()
      expect(sounds.isFactorySampleId(each!)).toBe(false)
    }
    expect(takes.wayTakeUrlOf(id!)).toBe(url)
    expect(takes.wayTakeSampleId('factory:soft-pad-fmaj7')).toBeNull()
  })

  it('is never shared by two urls: the second is refused', async () => {
    const other = 'factory:soft-pad-fmaj7@rising@1@50@1'
    const id = (await opened()).takes.wayTakeSampleId(url)!
    const { takes, sounds } = await opened()
    // A held piece says that number is another pass.
    expect(takes.knowWayTake(id, other)).toBe(true)
    expect(takes.knowWayTake(id, other)).toBe(true)
    expect(takes.knowWayTake(id, url)).toBe(false)
    expect(takes.wayTakeSampleId(url)).toBeNull()
    expect(takes.wayTakeUrlOf(id)).toBe(other)
    // Its url still names its own recipe, so a source that carries it is still rendered as what it says.
    const played = sounds.factorySoundFromUrl(url)
    expect(played?.id).toBe(url.slice('factory:'.length))
    // Not a number a pass may have, and not a url that is a pass's.
    expect(takes.knowWayTake(12, url)).toBe(false)
    expect(takes.knowWayTake(id + 1, 'factory:soft-pad-fmaj7')).toBe(false)
  })
})

describe('the recipe of a pass of a way', () => {
  it('is the sound with the notes of that pass, under an id and a url of its own', async () => {
    const { dsp, sounds, takes, jobs } = await opened()
    const sample = sounds.FACTORY_SAMPLES.find((each) => each.sound.id === 'thumb-dub-line-am')!
    const playing = { way: 'leave-one-out', seed: 4, far: 0.5 }
    const counted = dsp.wayTakes(sample.sound, playing)
    expect(counted.takes).toBeGreaterThanOrEqual(2)
    const keys = new Set<string>()
    for (let take = 0; take < counted.takes; take += 1) {
      const url = takes.wayTakeUrl(sample.url, { way: 'leave-one-out', seed: 4, far: 50, take })
      const id = takes.wayTakeSampleId(url)!
      const pass = sounds.factorySample(id)!
      expect(pass.url).toBe(url)
      expect(pass.name).toBe(sample.name)
      expect(notesKey(pass.sound.phrase.notes)).toBe(notesKey(dsp.playSound(sample.sound, { ...playing, take }).phrase.notes))
      expect(sounds.factorySoundFromUrl(url)).toBe(pass.sound)
      expect(takes.wayTakeBase(id)).toBe(sample.id)
      expect(takes.strokeAudio({ sampleId: sample.id, url: sample.url }, id)).toEqual({ url, recipe: pass.sound })
      // What goes by the sound's id goes by the pass's sound: it keeps time where its sound does, and is as long.
      expect(sounds.keepsTime(id)).toBe(sounds.keepsTime(sample.id))
      expect(sounds.timedDurationSec(id, 90)).toBe(sounds.timedDurationSec(sample.id, 90))
      keys.add(jobs.renderJobKey(jobs.soundJob(pass.sound, 0, 120))!)
    }
    // Every pass is a render of its own.
    expect(keys.size).toBe(counted.takes)
  })

  it('is its audio\'s own recipe where the pass is the notes as written: an id of its own, and one render', async () => {
    const { dsp, sounds, takes, jobs } = await opened()
    let found = 0
    for (const sample of sounds.FACTORY_SAMPLES) {
      for (const way of dsp.WAYS) {
        const playing = { way: way.id, seed: 1, far: way.far.default }
        const counted = dsp.wayTakes(sample.sound, playing)
        for (let take = 0; take < counted.takes; take += 1) {
          if (dsp.playSound(sample.sound, { ...playing, take }) !== sample.sound) continue
          const id = takes.wayTakeSampleId(takes.wayTakeUrl(sample.url, { way: way.id, seed: 1, far: Math.round(way.far.default * 100), take }))!
          expect(id).not.toBe(sample.id)
          const pass = sounds.factorySample(id)!
          expect(pass.id).toBe(id)
          expect(pass.sound).toBe(sample.sound)
          expect(takes.wayTakeIsItsAudio(id)).toBe(true)
          expect(jobs.renderJobKey(jobs.soundJob(pass.sound, 3, 120))).toBe(jobs.renderJobKey(jobs.soundJob(sample.sound, 3, 120)))
          found += 1
        }
      }
      if (found > 40) break
    }
    expect(found).toBeGreaterThan(0)
  })

  it('gives every pass of every way other notes than the rest, on every sound of the bank', async () => {
    const { dsp, sounds, takes } = await opened()
    let asked = 0
    for (const sample of sounds.FACTORY_SAMPLES) {
      for (const way of dsp.WAYS) {
        const far = Math.round(way.far.default * 100)
        const counted = dsp.wayTakes(sample.sound, { way: way.id, seed: 7, far: far / 100 })
        if (counted.takes === 0) continue
        const keys = new Set<string>()
        for (let take = 0; take < counted.takes; take += 1) {
          const sound = sounds.factorySoundFromUrl(takes.wayTakeUrl(sample.url, { way: way.id, seed: 7, far, take }))!
          keys.add(notesKey(sound.phrase.notes))
        }
        expect(keys.size, `${sample.sound.id} ${way.id}`).toBe(counted.takes)
        asked += 1
      }
    }
    expect(asked).toBeGreaterThan(500)
  }, 240_000)

  it('asks the way of a variant without its touch, and puts the touch on what the way wrote', async () => {
    const { dsp, sounds, takes } = await opened()
    let asked = 0
    let its = 0
    for (const sample of sounds.FACTORY_SAMPLES) {
      for (const seed of [3, 58, 411]) {
        const variantId = sounds.variantSampleId(sample.sound, seed, DEFAULT_VARY)
        const variant = sounds.factorySample(variantId)!
        const variation = { seed, chords: 0.4, speed: 0.25, pattern: 0.5, touch: 0.5 }
        const plain = dsp.varySound(sample.sound, { ...variation, touch: 0 })
        // The note the sound stands on, and how often one pass of the variant strikes it.
        const floor = Math.round(Math.min(...plain.phrase.notes.map((note) => note.note)))
        const stands = (sound: FactorySound): number => sound.phrase.notes.filter((note) => Math.round(note.note) === floor).length
        for (const wayId of dsp.waysFor(plain, { seed: 5 })) {
          const way = dsp.WAYS.find((each) => each.id === wayId)!
          const far = Math.round(way.far.default * 100)
          const playing = { way: wayId, seed: 5, far: far / 100 }
          const counted = dsp.wayTakes(plain, playing)
          expect(counted.takes, `${sample.sound.id} ${wayId} ${seed}`).toBeGreaterThanOrEqual(2)
          for (let take = 0; take < counted.takes; take += 1) {
            const url = takes.wayTakeUrl(variant.url, { way: wayId, seed: 5, far, take })
            const pass = sounds.factorySoundFromUrl(url)!
            const played = dsp.playSound(plain, { ...playing, take })
            if (played === plain) {
              // The variant's notes as they are: the variant's own recipe.
              expect(pass).toBe(variant.sound)
              its += 1
              continue
            }
            const touched = dsp.varySound(played, { seed, chords: 0, speed: 0, pattern: 0, touch: 0.5 })
            expect(notesKey(pass.phrase.notes), `${sample.sound.id} ${wayId} ${seed} ${take}`).toBe(notesKey(touched.phrase.notes))
            // The way dealt the other notes: none of the moments on the standing note lost it to the touch.
            if (!sample.sound.kit && sample.sound.source === undefined) {
              expect(stands(pass), `${sample.sound.id} ${wayId} ${seed} ${take}`).toBeGreaterThanOrEqual(stands(played))
            }
            asked += 1
          }
          // The passes differ by more than the cents a touch moves a note: counted without it, they differ in their notes.
          const whole = new Set(
            Array.from({ length: counted.takes }, (_, take) => notesKey(dsp.playSound(plain, { ...playing, take }).phrase.notes)),
          )
          expect(whole.size).toBe(counted.takes)
        }
      }
    }
    expect(asked).toBeGreaterThan(1000)
    expect(its).toBeGreaterThan(0)
  }, 480_000)

  it('waits for a pack: a pass of a pack\'s sound is known once the packs have arrived, by its url and by its id', async () => {
    const { sounds, takes, fake } = await opened()
    const of = fake[0]
    const url = takes.wayTakeUrl(sounds.factorySoundUrl(of), { way: 'leave-one-out', seed: 2, far: 50, take: 1 })
    const id = takes.wayTakeSampleId(url)!
    expect(sounds.factorySoundFromUrl(url)).toBeUndefined()
    expect(sounds.factorySample(id)).toBeUndefined()
    expect(takes.wayTakeBase(id)).toBeNull()
    const known = await sounds.factorySampleKnown(id)
    expect(known?.url).toBe(url)
    expect(known?.name).toBe(of.name)
    expect(await sounds.factorySoundKnown(url)).toBe(known?.sound)
    expect(takes.wayTakeBase(id)).toBe(sounds.factorySampleId(of))
    expect(takes.wayTakeBaseFromUrl(url)).toBe(sounds.factorySampleId(of))
  })
})

describe('what an audio a stroke plays is', () => {
  it('answers its sound, a variant and a pass each with its url and recipe, and any other number with nothing', async () => {
    const { sounds, takes } = await opened()
    const [listed] = sounds.FACTORY_SAMPLES
    const sample = { sampleId: listed.id, url: listed.url }
    expect(takes.strokeAudio(sample, listed.id)).toEqual({ url: listed.url, recipe: listed.sound })
    const variantId = sounds.variantSampleId(listed.sound, 9, DEFAULT_VARY)
    const variant = sounds.factorySample(variantId)!
    expect(takes.strokeAudio(sample, variantId)).toEqual({ url: variant.url, recipe: variant.sound })
    const url = takes.wayTakeUrl(variant.url, { way: 'rising', seed: 1, far: 50, take: 0 })
    const id = takes.wayTakeSampleId(url)!
    expect(takes.strokeAudio(sample, id)).toEqual({ url, recipe: sounds.factorySoundFromUrl(url) })
    expect(takes.wayTakeBase(id)).toBe(variantId)
    // A number that is a pass's by its range and no pass known here: nothing, and never the sound as listed.
    expect(takes.strokeAudio(sample, id + 1)).toBeNull()
    expect(takes.strokeAudio(sample, 17)).toBeNull()
    // A file's stroke: its own audio is at its own address, with no recipe.
    expect(takes.strokeAudio({ sampleId: 17, url: '/samples/17.wav' }, 17)).toEqual({ url: '/samples/17.wav', recipe: undefined })
  })
})
