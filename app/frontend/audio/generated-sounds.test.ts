// A generated sound as the app keeps it: a made sound's recipe with the seed,
// kind, chord and key it came from beside it, and that recipe made again in
// another key. Arithmetic on the recipes only; nothing is rendered here.

import { describe, expect, it } from 'vitest'

import { FACTORY_MODES, FACTORY_PEAK_DB, keyChord, type FactoryKey } from '@kieranklaassen/live-mix/dsp'

import { keyMode } from './chords'
import {
  GENERATED_KINDS,
  GENERATED_KIND_LABELS,
  factoryShift,
  freeName,
  generatedRecipe,
  newSeed,
  pieceKey,
  plainDegree,
  recipeInKey,
  sameKey,
} from './generated-sounds'
import { MADE_SAMPLE_ID_BASE, type MadeSound } from './made-sounds'
import { SCALES } from './play-tools'

const FIRST = MADE_SAMPLE_ID_BASE
const C_MAJOR: FactoryKey = { root: 0, mode: 'major' }
const E_MINOR: FactoryKey = { root: 4, mode: 'minor' }

/** The pitch classes of a key. */
const notesOf = (key: FactoryKey) => new Set(FACTORY_MODES[key.mode].map((step) => (key.root + step) % 12))
/** A note's pitch class. A steady tone is tuned a few cents off its note so the loop closes on a whole cycle. */
const classOf = (note: number) => ((Math.round(note) % 12) + 12) % 12

describe('the key of the piece', () => {
  it('is the root with the seven-note mode its scale belongs to', () => {
    expect(pieceKey({ root: 0, scale: 'major' })).toEqual(C_MAJOR)
    expect(pieceKey({ root: 4, scale: 'minor' })).toEqual(E_MINOR)
    expect(pieceKey({ root: 2, scale: 'dorian' })).toEqual({ root: 2, mode: 'dorian' })
    // A five-note scale is some of the notes of a mode: the pentatonics are in major and minor.
    expect(pieceKey({ root: 9, scale: 'minor-pentatonic' })).toEqual({ root: 9, mode: 'minor' })
    expect(pieceKey({ root: 7, scale: 'major-pentatonic' })).toEqual({ root: 7, mode: 'major' })
    // Every scale the app has names a mode the generator has.
    for (const { id } of SCALES) expect(Object.keys(FACTORY_MODES)).toContain(keyMode({ root: 0, scale: id }))
  })

  it('moves the factory sounds nowhere on the white keys, and the short way round elsewhere', () => {
    expect(factoryShift({ root: 0, scale: 'major' })).toBe(0)
    expect(factoryShift({ root: 9, scale: 'minor' })).toBe(0)
    expect(factoryShift({ root: 2, scale: 'dorian' })).toBe(0)
    // E minor is G major: the bank goes down a fourth, not up a fifth.
    expect(factoryShift({ root: 4, scale: 'minor' })).toBe(-5)
    expect(factoryShift({ root: 2, scale: 'major' })).toBe(2)
    expect(factoryShift({ root: 6, scale: 'major' })).toBe(6)
  })

  it('has a word for each kind the Generate row offers', () => {
    expect(GENERATED_KINDS.map((kind) => GENERATED_KIND_LABELS[kind])).toEqual([
      'Drone',
      'Pad',
      'Texture',
      'Hit',
      'Phrase',
    ])
  })
})

describe('generatedRecipe', () => {
  it('is a made sound like any other, with what it was made from beside it', () => {
    const sound = generatedRecipe(FIRST, { seed: 7, kind: 'pad', degree: 3 }, C_MAJOR)
    expect(sound).toMatchObject({
      sampleId: FIRST,
      kind: 'pad',
      source: null,
      peakDb: FACTORY_PEAK_DB,
      generated: { seed: 7, kind: 'pad', degree: 3, key: C_MAJOR, pitched: true },
    })
    expect(sound.patch.instrument).toBeDefined()
    expect(sound.notes.length).toBeGreaterThan(0)
    expect(sound.durationSec).toBeGreaterThan(0)
    // Named after its chord: the fourth chord of C major is on F.
    expect(sound.generated!.chord).toMatch(/^F/)
    expect(sound.name.endsWith(sound.generated!.chord)).toBe(true)
  })

  it('gives the same sound for the same seed, kind, chord and key', () => {
    for (const kind of GENERATED_KINDS) {
      const one = generatedRecipe(FIRST, { seed: 42, kind, degree: 0 }, E_MINOR)
      expect(generatedRecipe(FIRST, { seed: 42, kind, degree: 0 }, E_MINOR), kind).toEqual(one)
      expect(generatedRecipe(FIRST, { seed: 43, kind, degree: 0 }, E_MINOR), kind).not.toEqual(one)
    }
  })

  it('lets the seed choose the kind and the chord that were not asked for', () => {
    const kinds = new Set<string>()
    for (let seed = 1; seed <= 40; seed += 1) {
      const drawn = generatedRecipe(FIRST, { seed }, C_MAJOR).generated!
      kinds.add(drawn.kind)
      expect(generatedRecipe(FIRST, { seed }, C_MAJOR).generated).toEqual(drawn)
    }
    expect([...kinds].sort()).toEqual([...GENERATED_KINDS].sort())
  })

  it('keeps every note of a pitched sound in the key', () => {
    for (const key of [C_MAJOR, E_MINOR, { root: 10, mode: 'lydian' } as FactoryKey]) {
      const inKey = notesOf(key)
      for (const kind of ['drone', 'pad', 'oneshot', 'melodic'] as const) {
        for (let seed = 1; seed <= 12; seed += 1) {
          const sound = generatedRecipe(FIRST, { seed, kind }, key)
          for (const { note } of sound.notes) expect(inKey.has(classOf(note)), sound.name).toBe(true)
        }
      }
    }
  })
})

describe('plainDegree', () => {
  it('keeps a chord by its number, and passes the diminished one to the chord a third above', () => {
    // The seventh chord of a major key is diminished; the second is of a minor key.
    expect([0, 1, 2, 3, 4, 5, 6].map((degree) => plainDegree(C_MAJOR, degree))).toEqual([0, 1, 2, 3, 4, 5, 1])
    expect([0, 1, 2, 3, 4, 5, 6].map((degree) => plainDegree(E_MINOR, degree))).toEqual([0, 3, 2, 3, 4, 5, 6])
    for (const mode of Object.keys(FACTORY_MODES) as FactoryKey['mode'][]) {
      for (let degree = 0; degree < 7; degree += 1) {
        const key = { root: 0, mode }
        expect(keyChord(key, plainDegree(key, degree)).fifth, `${mode} ${degree}`).toBe(7)
      }
    }
  })
})

describe('recipeInKey', () => {
  it('makes the same sound in the new key: the seed, kind and chord number kept, the notes moved', () => {
    const sound = generatedRecipe(FIRST, { seed: 11, kind: 'drone', degree: 0 }, C_MAJOR)
    const moved = recipeInKey(sound, E_MINOR)!
    expect(moved.sampleId).toBe(FIRST)
    expect(moved.generated).toMatchObject({ seed: 11, kind: 'drone', degree: 0, key: E_MINOR })
    expect(moved.generated!.chord).toMatch(/^E/)
    // The same instrument and effects, in the same order.
    expect(moved.patch.instrument?.deviceId).toBe(sound.patch.instrument?.deviceId)
    expect(moved.patch.effects.map((effect) => effect.deviceId)).toEqual(
      sound.patch.effects.map((effect) => effect.deviceId),
    )
    expect(moved.durationSec).toBe(sound.durationSec)
    const inKey = notesOf(E_MINOR)
    for (const { note } of moved.notes) expect(inKey.has(classOf(note))).toBe(true)
    // And back again it is the sound it was.
    expect(recipeInKey(moved, C_MAJOR)).toEqual(sound)
  })

  it('has nothing to do for a sound already there, one with no pitch, or one that was not generated', () => {
    const sound = generatedRecipe(FIRST, { seed: 11, kind: 'pad', degree: 0 }, C_MAJOR)
    expect(recipeInKey(sound, C_MAJOR)).toBeNull()
    expect(recipeInKey(sound, { root: 0, mode: 'major' })).toBeNull()

    const weather = Array.from({ length: 30 }, (_, seed) =>
      generatedRecipe(FIRST, { seed, kind: 'texture' }, C_MAJOR),
    ).find((made) => !made.generated!.pitched)!
    expect(weather).toBeDefined()
    expect(recipeInKey(weather, E_MINOR)).toBeNull()

    const { generated: _generated, ...byHand } = sound
    expect(recipeInKey(byHand as MadeSound, E_MINOR)).toBeNull()
  })

  it('sits out a key where its chord is the diminished one, and takes its own number again after', () => {
    // The second chord: D minor in C major, F sharp diminished in E minor.
    const sound = generatedRecipe(FIRST, { seed: 5, kind: 'melodic', degree: 1 }, C_MAJOR)
    const moved = recipeInKey(sound, E_MINOR)!
    // It plays the chord a third above, A minor, and still says which number it is.
    expect(moved.generated!.degree).toBe(1)
    expect(moved.generated!.chord).toMatch(/^Am/)
    expect(moved.name).not.toContain('°')
    expect(recipeInKey(moved, C_MAJOR)).toEqual(sound)
  })

  it('knows two keys apart by root and mode', () => {
    expect(sameKey(C_MAJOR, { root: 0, mode: 'major' })).toBe(true)
    expect(sameKey(C_MAJOR, { root: 0, mode: 'lydian' })).toBe(false)
    expect(sameKey(C_MAJOR, { root: 7, mode: 'major' })).toBe(false)
  })
})

describe('freeName and newSeed', () => {
  const named = (offset: number, name: string) => ({ sampleId: FIRST + offset, name }) as MadeSound

  it('counts up when another made sound has the name, and never against the sound itself', () => {
    const sounds = [named(0, 'Warm pad Cadd9'), named(1, 'Warm pad Cadd9 2')]
    expect(freeName('Glass pad G', FIRST + 2, sounds)).toBe('Glass pad G')
    expect(freeName('Warm pad Cadd9', FIRST + 2, sounds)).toBe('Warm pad Cadd9 3')
    expect(freeName('Warm pad Cadd9', FIRST, sounds)).toBe('Warm pad Cadd9')
    expect(freeName('Warm pad Cadd9', FIRST + 1, sounds)).toBe('Warm pad Cadd9 2')
  })

  it('draws a whole number a Uint32 holds', () => {
    expect(newSeed(() => 0)).toBe(0)
    expect(newSeed(() => 0.5)).toBe(2_147_483_648)
    expect(newSeed(() => 0.999_999_999_9)).toBe(4_294_967_295)
    const drawn = newSeed()
    expect(Number.isInteger(drawn) && drawn >= 0 && drawn <= 4_294_967_295).toBe(true)
  })
})
