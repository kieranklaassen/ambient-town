import { describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES, VARIANT_SEEDS, variantOf, variantSampleId } from '@/audio/factory-sounds'

import {
  DEFAULT_VARY,
  MAX_VARIANTS_PER_PIECE,
  MAX_VARIANTS_PER_SOUND,
  VARY_STORAGE_KEY,
  keepVary,
  nextVariant,
  storedVary,
  variantForStroke,
  variantSeed,
  variantToLay,
  variantsInUse,
} from './stroke-variants'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const [pad, bell] = FACTORY_SAMPLES
const SEED = 20261004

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
function painted(count: number, amount: number, sample = pad, from: SampleRegion[] = []): SampleRegion[] {
  const laid = [...from]
  for (let n = 0; n < count; n += 1) {
    laid.push(stroke(sample, variantToLay(laid, sample.id, SEED, amount)))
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

describe('the Vary amount', () => {
  it('is a quarter until somebody says otherwise, and is kept as whole per cent', () => {
    expect(storedVary(null)).toBe(DEFAULT_VARY)
    expect(storedVary(storage())).toBe(DEFAULT_VARY)
    const browser = storage()
    keepVary(browser, 62.4)
    expect(browser.kept[VARY_STORAGE_KEY]).toBe('62')
    expect(storedVary(browser)).toBe(62)
  })

  it('holds 0 as 0, and reads what cannot be an amount as the default', () => {
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: '0' }))).toBe(0)
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: '400' }))).toBe(100)
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: '-3' }))).toBe(0)
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: 'a lot' }))).toBe(DEFAULT_VARY)
    expect(storedVary(storage({ [VARY_STORAGE_KEY]: ' ' }))).toBe(DEFAULT_VARY)
  })

  it('goes without a browser that keeps anything', () => {
    const closed = {
      getItem: () => {
        throw new Error('no storage')
      },
      setItem: () => {
        throw new Error('no storage')
      },
    }
    expect(storedVary(closed)).toBe(DEFAULT_VARY)
    expect(() => keepVary(closed, 10)).not.toThrow()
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
    expect(nextVariant([], pad.sound, SEED, 0)).toBeNull()
  })

  it('is a variant of that sound at that amount, the same one until a stroke takes it', () => {
    const first = nextVariant([], pad.sound, SEED, 25)
    expect(first).not.toBeNull()
    expect(variantOf(first ?? 0)).toEqual({
      number: pad.sound.number,
      seed: variantSeed(SEED, pad.sound.number, 0),
      amount: 25,
    })
    expect(nextVariant([], pad.sound, SEED, 25)).toBe(first)
    expect(nextVariant([stroke(pad, first ?? undefined)], pad.sound, SEED, 25)).not.toBe(first)
  })

  it('is one the piece does not have, also after a stroke was taken off', () => {
    const laid = painted(4, 25)
    const without = laid.filter((_, index) => index !== 1)
    const next = nextVariant(without, pad.sound, SEED, 25)
    expect(next).not.toBeNull()
    expect(variantsInUse(without)).not.toContain(next)
  })

  it('stops at so many of one sound at one amount, and starts again at another amount', () => {
    const laid = painted(MAX_VARIANTS_PER_SOUND, 25)
    expect(variantsInUse(laid, pad.id)).toHaveLength(MAX_VARIANTS_PER_SOUND)
    expect(nextVariant(laid, pad.sound, SEED, 25)).toBeNull()
    expect(nextVariant(laid, bell.sound, SEED, 25)).not.toBeNull()
    expect(variantOf(nextVariant(laid, pad.sound, SEED, 60) ?? 0)?.amount).toBe(60)
  })

  it('stops when the piece holds as many as it may', () => {
    let laid: SampleRegion[] = []
    for (const sample of FACTORY_SAMPLES.slice(0, MAX_VARIANTS_PER_PIECE / MAX_VARIANTS_PER_SOUND)) {
      laid = painted(MAX_VARIANTS_PER_SOUND, 25, sample, laid)
    }
    expect(variantsInUse(laid)).toHaveLength(MAX_VARIANTS_PER_PIECE)
    const another = FACTORY_SAMPLES[MAX_VARIANTS_PER_PIECE / MAX_VARIANTS_PER_SOUND]
    expect(nextVariant(laid, another.sound, SEED, 25)).toBeNull()
    expect(nextVariant(laid, pad.sound, SEED, 60)).toBeNull()
  })
})

describe('the variant a stroke laid now plays', () => {
  const prepared = variantSampleId(pad.sound, 11, 25)
  const here = (...ids: number[]) => (variant: number) => ids.includes(variant)

  it('is the one made ready, when its audio is there', () => {
    expect(variantForStroke([], pad.id, prepared, here(prepared), 25)).toBe(prepared)
  })

  it('is the sound as it is listed when nothing is ready and the piece has no variant of it', () => {
    expect(variantForStroke([], pad.id, prepared, here(), 25)).toBeUndefined()
    expect(variantForStroke([], pad.id, undefined, here(), 25)).toBeUndefined()
    // Another sound's variants are no use to it.
    const other = variantSampleId(bell.sound, 3, 25)
    expect(variantForStroke([stroke(bell, other)], pad.id, undefined, here(other), 25)).toBeUndefined()
  })

  it('is always the sound as it is listed at an amount of 0', () => {
    const had = variantSampleId(pad.sound, 3, 25)
    expect(variantForStroke([stroke(pad, had)], pad.id, prepared, here(prepared, had), 0)).toBeUndefined()
  })

  it('is otherwise the variant of its sound the fewest strokes play, of those whose audio is there', () => {
    const [a, b, c] = [1, 2, 3].map((seed) => variantSampleId(pad.sound, seed, 25))
    const laid = [stroke(pad, a), stroke(pad, a), stroke(pad, b), stroke(pad, c), stroke(pad, c), stroke(pad)]
    expect(variantForStroke(laid, pad.id, prepared, here(a, b, c), 25)).toBe(b)
    expect(variantForStroke(laid, pad.id, prepared, here(a, c), 25)).toBe(a)
    expect(variantForStroke(laid, pad.id, prepared, here(), 25)).toBeUndefined()
  })

  it('takes one at the amount Vary is at now before one at another', () => {
    const near = variantSampleId(pad.sound, 1, 25)
    const far = variantSampleId(pad.sound, 2, 80)
    const laid = [stroke(pad, near), stroke(pad, far), stroke(pad, far)]
    expect(variantForStroke(laid, pad.id, undefined, here(near, far), 80)).toBe(far)
    expect(variantForStroke(laid, pad.id, undefined, here(near, far), 25)).toBe(near)
    expect(variantForStroke(laid, pad.id, undefined, here(near, far), 50)).toBe(near)
  })
})

describe('the variant of a stroke laid with no hand on it', () => {
  it('is a new one for each stroke of a sound, then the ones the piece has in turn', () => {
    const laid = painted(MAX_VARIANTS_PER_SOUND * 2, 25)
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
      for (let n = 0; n < 5; n += 1) laid.push(stroke(pad, variantToLay(laid, pad.id, seed, 25)))
      return laid.map((each) => each.variant).join(' ')
    }
    expect(again(SEED)).toBe(again(SEED))
    expect(again(SEED)).not.toBe(again(SEED + 1))
  })

  it('is none at an amount of 0, for a sound that is not a factory sound, and for a variant itself', () => {
    expect(variantToLay([], pad.id, SEED, 0)).toBeUndefined()
    expect(variantToLay([], 42, SEED, 25)).toBeUndefined()
    expect(variantToLay([], variantSampleId(pad.sound, 4, 25), SEED, 25)).toBeUndefined()
  })
})
