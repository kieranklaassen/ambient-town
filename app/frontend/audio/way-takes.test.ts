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
  const generated = await import('./generated-sounds')
  const made = await import('./made-sounds')
  return { dsp, sounds, takes, jobs, generated, made, fake: fakeSoundPacks(dsp).sounds }
}

/** The first made sound's id (made-sounds.ts). */
const MADE = 2_000_000_000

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
    // A made sound's url names it by a number a made sound may have, and nothing else is read as one.
    expect(read('made:7@rising@1@50@0')).toBeNull()
    expect(read('made:soft@rising@1@50@0')).toBeNull()
    expect(read('take:3000000001@rising@1@50@0')).toBeNull()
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

describe('a pass of a generated sound', () => {
  const C_MAJOR = { root: 0, mode: 'major' as const }

  it('has a url that begins with the made sound\'s own, and a number of its own beside it', async () => {
    const { sounds, takes, made } = await opened()
    const base = made.madeSoundUrl(MADE + 4)
    const url = takes.wayTakeUrl(base, { way: 'rising', seed: 9, far: 50, take: 1 })
    expect(url).toBe(`made:${MADE + 4}@rising@9@50@1`)
    expect(takes.readWayTakeUrl(url)).toEqual({ baseUrl: base, way: 'rising', seed: 9, far: 50, take: 1 })
    const id = takes.wayTakeSampleId(url)!
    expect(takes.isWayTakeSampleId(id)).toBe(true)
    expect(takes.wayTakeUrlOf(id)).toBe(url)
    // What it plays another way is the made sound, by its id, by its url, and for a held piece that names the sound.
    expect(takes.madeWayTakeSound(url)).toBe(MADE + 4)
    expect(takes.madeSoundAt(url)).toBe(MADE + 4)
    expect(takes.madeSoundAt(base)).toBe(MADE + 4)
    expect(takes.wayTakeBase(id)).toBe(MADE + 4)
    expect(takes.wayTakeBaseFromUrl(url)).toBe(MADE + 4)
    expect(takes.wayTakeBaseOf(MADE + 4, url)).toBe(MADE + 4)
    expect(takes.wayTakeBaseOf(MADE + 5, url)).toBeNull()
    expect(takes.madeWayTakesOf(MADE + 4)).toEqual([id])
    expect(takes.madeWayTakesOf(MADE + 5)).toEqual([])
    // It is no factory sample: it has no factory recipe, nothing of the packs is waited for, and its sound is the made one.
    expect(sounds.factorySample(id)).toBeUndefined()
    expect(sounds.factorySoundFromUrl(url)).toBeUndefined()
    expect(await sounds.factorySampleKnown(id)).toBeUndefined()
    expect(sounds.listedSampleId(id)).toBe(MADE + 4)
    expect(takes.strokeAudio({ sampleId: MADE + 4, url: base }, id)).toEqual({ url, recipe: undefined })
    // A pass of a factory sound is not a made sound's.
    const factory = takes.wayTakeUrl(sounds.FACTORY_SAMPLES[0].url, { way: 'rising', seed: 9, far: 50, take: 1 })
    expect(takes.madeWayTakeSound(factory)).toBeNull()
    expect(takes.madeSoundAt(factory)).toBeNull()
  })

  it('gives every pass of a way other notes, and the pass that is the sound the sound\'s own recipe and render, for each kind that has a way', async () => {
    const { dsp, takes, jobs, generated } = await opened()
    const withWays: string[] = []
    for (const kind of generated.GENERATED_KINDS) {
      const sound = generated.generatedRecipe(MADE, { seed: 1, kind }, C_MAJOR)
      const asked = takes.madeWayNotes(sound)!
      // What the way is asked of is the sound's notes, as the library reads a sound, in the key it was generated in.
      expect(asked.playing.phrase.notes).toBe(sound.notes)
      expect(asked.playing.durationSec).toBe(sound.durationSec)
      expect(asked.key).toEqual(C_MAJOR)
      expect(takes.madeWayNotes(sound)).toBe(asked)
      const ways = dsp.waysFor(asked.playing, { seed: 5, key: asked.key })
      if (ways.length > 0) withWays.push(kind)
      for (const way of ways) {
        const far = Math.round(dsp.WAYS.find((row) => row.id === way)!.far.default * 100)
        const counted = dsp.wayTakes(asked.playing, { way, seed: 5, far: far / 100, key: asked.key })
        expect(counted.takes).toBeGreaterThanOrEqual(2)
        const passes = Array.from({ length: counted.takes }, (_, take) => takes.madeWayTake(sound, { way, seed: 5, far, take }))
        expect(new Set(passes.map((pass) => notesKey(pass.notes))).size).toBe(counted.takes)
        for (const [take, pass] of passes.entries()) {
          // The same pass asked again is the same object: one render (sample-loader.ts).
          expect(takes.madeWayTake(sound, { way, seed: 5, far, take })).toBe(pass)
          if (notesKey(pass.notes) === notesKey(sound.notes)) {
            expect(pass).toBe(sound)
            expect(jobs.renderJobKey({ kind: 'made', recipe: pass })).toBe(jobs.renderJobKey({ kind: 'made', recipe: sound }))
          } else {
            // The sound with other notes: the same instrument, level and fade, under the same id and name.
            expect(pass).toEqual({ ...sound, notes: pass.notes, durationSec: pass.durationSec, skipSec: pass.skipSec, loopCrossfadeSec: pass.loopCrossfadeSec })
            expect(jobs.renderJobKey({ kind: 'made', recipe: pass })).not.toBe(jobs.renderJobKey({ kind: 'made', recipe: sound }))
          }
        }
      }
    }
    // A drone, a pad, a hit and a phrase have ways; a texture has too few notes for any.
    expect(withWays).toEqual(['drone', 'pad', 'oneshot', 'melodic'])
  })

  it('moves the notes of a sound in a key away from the white keys along that key', async () => {
    const { dsp, takes, generated } = await opened()
    const key = { root: 1, mode: 'major' as const }
    const scale = new Set([0, 2, 4, 5, 7, 9, 11].map((step) => (step + key.root) % 12))
    const inKey = (notes: readonly PhraseNote[]) => notes.every((note) => scale.has(((note.note % 12) + 12) % 12))
    const sound = generated.generatedRecipe(MADE, { seed: 1, kind: 'melodic' }, key)
    expect(inKey(sound.notes)).toBe(true)
    const asked = takes.madeWayNotes(sound)!
    const way = 'one-note-slips'
    const { takes: count } = dsp.wayTakes(asked.playing, { way, seed: 5, far: 0.5, key })
    expect(count).toBeGreaterThanOrEqual(2)
    const passes = Array.from({ length: count }, (_, take) => takes.madeWayTake(sound, { way, seed: 5, far: 50, take }))
    // A note slips to its neighbour in the sound's key: every pass stays in it, and some note is one the sound does not have.
    expect(passes.every((pass) => inKey(pass.notes))).toBe(true)
    expect(passes.some((pass) => pass.notes.some((note) => !sound.notes.some((own) => own.note === note.note)))).toBe(true)
    // Read along the white keys, as a factory sound is, the same way would leave the key.
    const white = Array.from({ length: count }, (_, take) => dsp.playSound(asked.playing, { way, seed: 5, far: 0.5, take }))
    expect(white.every((pass) => inKey(pass.phrase.notes))).toBe(false)
  })

  it('plays a pass numbered past the last the way has as the first again, and the sound itself where the way has nothing to play', async () => {
    const { dsp, takes, generated } = await opened()
    const sound = generated.generatedRecipe(MADE, { seed: 1, kind: 'melodic' }, C_MAJOR)
    const asked = takes.madeWayNotes(sound)!
    const { takes: count } = dsp.wayTakes(asked.playing, { way: 'rising', seed: 5, far: 0.5, key: asked.key })
    const pass = (take: number) => takes.madeWayTake(sound, { way: 'rising', seed: 5, far: 50, take })
    // A count kept from the notes of another key may name a pass the way no longer has: it still has notes to render.
    expect(notesKey(pass(count).notes)).toBe(notesKey(pass(0).notes))
    expect(notesKey(pass(count + 1).notes)).toBe(notesKey(pass(1).notes))
    // A way with nothing to play on the sound, and a way this build's table does not have: every pass is the sound.
    const texture = generated.generatedRecipe(MADE + 1, { seed: 1, kind: 'texture' }, C_MAJOR)
    expect(dsp.wayTakes(takes.madeWayNotes(texture)!.playing, { way: 'rising', seed: 5, far: 0.5, key: C_MAJOR }).takes).toBeLessThan(2)
    expect(takes.madeWayTake(texture, { way: 'rising', seed: 5, far: 50, take: 1 })).toBe(texture)
    expect(takes.madeWayTake(sound, { way: 'no-such-way', seed: 5, far: 50, take: 1 })).toBe(sound)
  })

  it('has no way for a sound made by hand or made from another sound\'s audio: every pass is the sound', async () => {
    const { takes, generated, made } = await opened()
    const sound = generated.generatedRecipe(MADE, { seed: 1, kind: 'melodic' }, C_MAJOR)
    const byHand = { ...sound, generated: undefined }
    const fromAudio = { ...sound, source: 4 }
    for (const each of [byHand, fromAudio]) {
      expect(takes.madeWayNotes(each)).toBeNull()
      expect(takes.madeWayTake(each, { way: 'rising', seed: 5, far: 50, take: 1 })).toBe(each)
      expect(takes.madeRecipeAt(takes.wayTakeUrl(made.madeSoundUrl(MADE), { way: 'rising', seed: 5, far: 50, take: 1 }), each)).toBe(each)
    }
    // The recipe at the sound's own url is the sound; at a pass's url, the sound as that pass plays it.
    expect(takes.madeRecipeAt(made.madeSoundUrl(MADE), sound)).toBe(sound)
    const url = takes.wayTakeUrl(made.madeSoundUrl(MADE), { way: 'rising', seed: 5, far: 50, take: 1 })
    expect(takes.madeRecipeAt(url, sound)).toBe(takes.madeWayTake(sound, { way: 'rising', seed: 5, far: 50, take: 1 }))
    expect(notesKey(takes.madeRecipeAt(url, sound).notes)).not.toBe(notesKey(sound.notes))
  })
})
