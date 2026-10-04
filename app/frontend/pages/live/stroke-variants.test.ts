import { describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES, NO_VARY, VARIANT_SEEDS, isVariantSampleId, variantOf, variantSampleId, type VaryAmounts } from '@/audio/factory-sounds'

import {
  DEFAULT_VARY,
  MAX_VARIANTS_PER_PIECE,
  MAX_VARIANTS_PER_SOUND,
  VARY_STORAGE_KEY,
  keepVary,
  nextVariant,
  soundsAhead,
  storedVary,
  variantForStroke,
  variantSeed,
  variantToLay,
  variantsInUse,
} from './stroke-variants'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const [pad, bell] = FACTORY_SAMPLES
const SEED = 20261004
/** Vary with the touch alone at so many per cent: one setting of it among many. */
const AT = (touch: number): VaryAmounts => ({ ...NO_VARY, touch })

let strokes = 0
function stroke(sample = pad, variant?: number): SampleRegion {
  strokes += 1
  return {
    ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0 }),
    id: `s${strokes}`,
    ...(variant === undefined ? {} : { variant }),
  }
}

/** A piece painted one stroke at a time, each taking the variant made ready for it. */
function painted(count: number, amounts: VaryAmounts, sample = pad, from: SampleRegion[] = []): SampleRegion[] {
  const laid = [...from]
  for (let n = 0; n < count; n += 1) {
    laid.push(stroke(sample, variantToLay(laid, sample.id, SEED, amounts)))
  }
  return laid
}

function storage(kept: Record<string, string> = {}) {
  return {
    getItem: (key: string) => kept[key] ?? null,
    setItem: (key: string, value: string) => void (kept[key] = value),
    kept,
  }
}

describe('the Vary amounts', () => {
  it('are a little of each kind until somebody says otherwise, and are kept as steps of five per cent', () => {
    expect(storedVary(null)).toEqual(DEFAULT_VARY)
    expect(storedVary(storage())).toEqual(DEFAULT_VARY)
    expect(DEFAULT_VARY).toEqual({ chords: 10, speed: 10, pattern: 10, touch: 25 })
    const browser = storage()
    keepVary(browser, { chords: 62.4, speed: 0, pattern: 5, touch: 100 })
    expect(JSON.parse(browser.kept[VARY_STORAGE_KEY])).toEqual({ chords: 60, speed: 0, pattern: 5, touch: 100 })
    expect(storedVary(browser)).toEqual({ chords: 60, speed: 0, pattern: 5, touch: 100 })
  })

  it('read a single number as that much of every kind: 0 turns it all off', () => {
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: '0' }))).toEqual(NO_VARY)
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: '400' }))).toEqual({ chords: 100, speed: 100, pattern: 100, touch: 100 })
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: '-3' }))).toEqual(NO_VARY)
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: '40' }))).toEqual({ chords: 40, speed: 40, pattern: 40, touch: 40 })
  })

  it('give a kind that was not kept its default, and read what cannot be amounts as the default', () => {
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: '{"touch":50}' }))).toEqual({ ...DEFAULT_VARY, touch: 50 })
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: '{"touch":"a lot","chords":0}' }))).toEqual({ ...DEFAULT_VARY, chords: 0 })
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: 'a lot' }))).toEqual(DEFAULT_VARY)
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: ' ' }))).toEqual(DEFAULT_VARY)
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: '[25]' }))).toEqual(DEFAULT_VARY)
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: 'null' }))).toEqual(DEFAULT_VARY)
  })

  it('go without a browser that keeps anything', () => {
    const closed = {
      getItem: () => {
        throw new Error('no storage')
      },
      setItem: () => {
        throw new Error('no storage')
      },
    }
    expect(storedVary(closed)).toEqual(DEFAULT_VARY)
    expect(() => keepVary(closed, AT(10))).not.toThrow()
  })
})

describe('the seed of a variant', () => {
  it('is the same for the same piece, sound and place in line, and within what a variant keeps', () => {
    for (let n = 0; n < 50; n += 1) {
      const seed = variantSeed(SEED, pad.sound.number, n)
      expect(seed).toBe(variantSeed(SEED, pad.sound.number, n))
      expect(seed).toBeGreaterThanOrEqual(1)
      expect(seed).toBeLessThanOrEqual(VARIANT_SEEDS)
    }
  })

  it('is another for another piece, another sound and the next in line', () => {
    const of = (piece: number, sound: number) =>
      Array.from({ length: 8 }, (_, n) => variantSeed(piece, sound, n)).join(' ')
    expect(of(SEED, pad.sound.number)).not.toBe(of(SEED + 1, pad.sound.number))
    expect(of(SEED, pad.sound.number)).not.toBe(of(SEED, bell.sound.number))
    expect(new Set(of(SEED, pad.sound.number).split(' ')).size).toBe(8)
  })
})

describe('the variant made ready for the next stroke', () => {
  it('is none at an amount of 0', () => {
    expect(nextVariant([], pad.sound, SEED, AT(0))).toBeNull()
  })

  it('is a variant of that sound at that amount, the same one until a stroke takes it', () => {
    const first = nextVariant([], pad.sound, SEED, AT(25))
    expect(first).not.toBeNull()
    expect(variantOf(first ?? 0)).toEqual({
      number: pad.sound.number,
      seed: variantSeed(SEED, pad.sound.number, 0),
      amounts: AT(25),
    })
    expect(nextVariant([], pad.sound, SEED, AT(25))).toBe(first)
    expect(nextVariant([stroke(pad, first ?? undefined)], pad.sound, SEED, AT(25))).not.toBe(first)
  })

  it('is one the piece does not have, also after a stroke was taken off', () => {
    const laid = painted(4, AT(25))
    const without = laid.filter((_, index) => index !== 1)
    const next = nextVariant(without, pad.sound, SEED, AT(25))
    expect(next).not.toBeNull()
    expect(variantsInUse(without)).not.toContain(next)
  })

  it('stops at so many of one sound at one setting of Vary, and starts again at another', () => {
    const laid = painted(MAX_VARIANTS_PER_SOUND, AT(25))
    expect(variantsInUse(laid, pad.id)).toHaveLength(MAX_VARIANTS_PER_SOUND)
    expect(nextVariant(laid, pad.sound, SEED, AT(25))).toBeNull()
    expect(nextVariant(laid, bell.sound, SEED, AT(25))).not.toBeNull()
    expect(variantOf(nextVariant(laid, pad.sound, SEED, AT(60)) ?? 0)?.amounts).toEqual(AT(60))
  })

  it('stops when the piece holds as many as it may', () => {
    let laid: SampleRegion[] = []
    for (const sample of FACTORY_SAMPLES.slice(0, MAX_VARIANTS_PER_PIECE / MAX_VARIANTS_PER_SOUND)) {
      laid = painted(MAX_VARIANTS_PER_SOUND, AT(25), sample, laid)
    }
    expect(variantsInUse(laid)).toHaveLength(MAX_VARIANTS_PER_PIECE)
    const another = FACTORY_SAMPLES[MAX_VARIANTS_PER_PIECE / MAX_VARIANTS_PER_SOUND]
    expect(nextVariant(laid, another.sound, SEED, AT(25))).toBeNull()
    expect(nextVariant(laid, pad.sound, SEED, AT(60))).toBeNull()
  })
})

describe('the variant a stroke laid now plays', () => {
  const prepared = variantSampleId(pad.sound, 11, AT(25))
  const here = (...ids: number[]) => (variant: number) => ids.includes(variant)

  it('is the one made ready, when its audio is there', () => {
    expect(variantForStroke([], pad.id, prepared, here(prepared), AT(25))).toBe(prepared)
  })

  it('is not the one made ready where a stroke of that sound plays it already', () => {
    // Strokes thrown together are counted as they are laid, so the second of a sound takes its own.
    const other = variantSampleId(pad.sound, 3, AT(25))
    const laid = [stroke(pad, prepared), stroke(pad, prepared), stroke(pad, other)]
    expect(variantForStroke(laid, pad.id, prepared, here(prepared, other), AT(25))).toBe(other)
  })

  it('is the sound as it is listed when nothing is ready and the piece has no variant of it', () => {
    expect(variantForStroke([], pad.id, prepared, here(), AT(25))).toBeUndefined()
    expect(variantForStroke([], pad.id, undefined, here(), AT(25))).toBeUndefined()
    // Another sound's variants are no use to it.
    const other = variantSampleId(bell.sound, 3, AT(25))
    expect(variantForStroke([stroke(bell, other)], pad.id, undefined, here(other), AT(25))).toBeUndefined()
  })

  it('is always the sound as it is listed at an amount of 0', () => {
    const had = variantSampleId(pad.sound, 3, AT(25))
    expect(variantForStroke([stroke(pad, had)], pad.id, prepared, here(prepared, had), AT(0))).toBeUndefined()
  })

  it('is otherwise the variant of its sound the fewest strokes play, of those whose audio is there', () => {
    const [a, b, c] = [1, 2, 3].map((seed) => variantSampleId(pad.sound, seed, AT(25)))
    const laid = [stroke(pad, a), stroke(pad, a), stroke(pad, b), stroke(pad, c), stroke(pad, c), stroke(pad)]
    expect(variantForStroke(laid, pad.id, prepared, here(a, b, c), AT(25))).toBe(b)
    expect(variantForStroke(laid, pad.id, prepared, here(a, c), AT(25))).toBe(a)
    expect(variantForStroke(laid, pad.id, prepared, here(), AT(25))).toBeUndefined()
  })

  it('gives the one made ready to the first of several strokes laid at once, and shares the others out', () => {
    // A throw of the hand: each stroke is asked for with the ones before it, and nothing new is made ready in between.
    const [a, b] = [1, 2].map((seed) => variantSampleId(pad.sound, seed, AT(25)))
    const laid = [stroke(pad, a), stroke(pad, b), stroke(pad, b)]
    const thrown = [...laid]
    for (let n = 0; n < 4; n += 1) {
      thrown.push(stroke(pad, variantForStroke(thrown, pad.id, prepared, here(prepared, a, b), AT(25))))
    }
    expect(thrown.slice(laid.length).map((each) => each.variant)).toEqual([prepared, a, prepared, a])
    // With nothing else of the sound in the piece the one made ready is all there is: it is shared, not waited for.
    const alone = [stroke(pad, variantForStroke([], pad.id, prepared, here(prepared), AT(25)))]
    expect(variantForStroke(alone, pad.id, prepared, here(prepared), AT(25))).toBe(prepared)
  })

  it('takes one at the setting Vary is at now before one at another', () => {
    const near = variantSampleId(pad.sound, 1, AT(25))
    const far = variantSampleId(pad.sound, 2, AT(80))
    const laid = [stroke(pad, near), stroke(pad, far), stroke(pad, far)]
    expect(variantForStroke(laid, pad.id, undefined, here(near, far), AT(80))).toBe(far)
    expect(variantForStroke(laid, pad.id, undefined, here(near, far), AT(25))).toBe(near)
    expect(variantForStroke(laid, pad.id, undefined, here(near, far), AT(50))).toBe(near)    // Another kind turned up is another setting: neither is at it, so the one fewer strokes play.
    expect(variantForStroke(laid, pad.id, undefined, here(near, far), { ...AT(80), chords: 5 })).toBe(near)
  })
})

describe('the sounds a variant is made ready for ahead', () => {
  const made = 2_000_000_001
  const variant = variantSampleId(pad.sound, 3, AT(25))

  it('are the brush alone where there is no hand', () => {
    expect(soundsAhead(pad.id)).toEqual([pad.id])
    expect(soundsAhead(null)).toEqual([])
  })

  it('are the brush first and then the rest of the hand, each once', () => {
    expect(soundsAhead(bell.id, [pad.id, bell.id])).toEqual([bell.id, pad.id])
    // Any has no sound of its own before its first stroke: the hand is all there is.
    expect(soundsAhead(null, [pad.id, bell.id])).toEqual([pad.id, bell.id])
  })

  it('leave out what does not vary: a made sound, a file, a variant itself', () => {
    expect(soundsAhead(made, [pad.id, -3, made])).toEqual([pad.id])
    // A variant is a factory sound to whoever looks it up by id: it is left out as a variant.
    expect(isVariantSampleId(variant)).toBe(true)
    expect(soundsAhead(variant, [bell.id, variant])).toEqual([bell.id])
  })
})

describe('the variant of a stroke laid with no hand on it', () => {
  it('is a new one for each stroke of a sound, then the ones the piece has in turn', () => {
    const laid = painted(MAX_VARIANTS_PER_SOUND * 2, AT(25))
    const variants = laid.map((each) => each.variant)
    expect(new Set(variants.slice(0, MAX_VARIANTS_PER_SOUND)).size).toBe(MAX_VARIANTS_PER_SOUND)
    expect(variants.every((variant) => variant !== undefined)).toBe(true)
    // The second eight share the first eight evenly.
    const plays = new Map<number, number>()
    for (const variant of variants) plays.set(variant ?? 0, (plays.get(variant ?? 0) ?? 0) + 1)
    expect([...plays.values()]).toEqual(Array(MAX_VARIANTS_PER_SOUND).fill(2))
  })

  it('is the same for the same piece, and another for another seed', () => {
    const again = (seed: number) => {
      const laid: SampleRegion[] = []
      for (let n = 0; n < 5; n += 1) laid.push(stroke(pad, variantToLay(laid, pad.id, seed, AT(25))))
      return laid.map((each) => each.variant).join(' ')
    }
    expect(again(SEED)).toBe(again(SEED))
    expect(again(SEED)).not.toBe(again(SEED + 1))
  })

  it('is none at an amount of 0, for a sound that is not a factory sound, and for a variant itself', () => {
    expect(variantToLay([], pad.id, SEED, AT(0))).toBeUndefined()
    expect(variantToLay([], 42, SEED, AT(25))).toBeUndefined()
    expect(variantToLay([], variantSampleId(pad.sound, 4, AT(25)), SEED, AT(25))).toBeUndefined()
  })
})
