import { describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES, NO_VARY, VARIANT_SEEDS, isVariantSampleId, variantNotes, variantOf, variantSampleId, type VaryAmounts } from '@/audio/factory-sounds'

import {
  DEFAULT_VARY,
  MAX_VARIANTS_PER_PIECE,
  MAX_VARIANTS_PER_SOUND,
  VARY_STORAGE_KEY,
  againLine,
  amountsAgain,
  keepVary,
  nextVariant,
  soundsAhead,
  storedVary,
  strokesVariedAgain,
  variantAgain,
  variantSeed,
  variantToLay,
  variantToShare,
  variantWords,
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
  it('are enough of each kind to hear until somebody says otherwise, and are kept as steps of five per cent', () => {
    expect(storedVary(null)).toEqual(DEFAULT_VARY)
    expect(storedVary(storage())).toEqual(DEFAULT_VARY)
    expect(DEFAULT_VARY).toEqual({ chords: 40, speed: 25, pattern: 50, touch: 50 })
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

describe('the variant a stroke shares once the piece holds as many as it may', () => {
  const only = (...ids: number[]) => (variant: number) => ids.includes(variant)

  it('is none where the piece has no variant of the sound', () => {
    expect(variantToShare([], pad.id, AT(25))).toBeUndefined()
    // Another sound's variants are no use to it.
    const other = variantSampleId(bell.sound, 3, AT(25))
    expect(variantToShare([stroke(bell, other)], pad.id, AT(25))).toBeUndefined()
  })

  it('is always none at an amount of 0', () => {
    const had = variantSampleId(pad.sound, 3, AT(25))
    expect(variantToShare([stroke(pad, had)], pad.id, AT(0))).toBeUndefined()
  })

  it('is the variant of its sound the fewest strokes play, of those whose audio can be had', () => {
    const [a, b, c] = [1, 2, 3].map((seed) => variantSampleId(pad.sound, seed, AT(25)))
    const laid = [stroke(pad, a), stroke(pad, a), stroke(pad, b), stroke(pad, c), stroke(pad, c), stroke(pad)]
    expect(variantToShare(laid, pad.id, AT(25))).toBe(b)
    expect(variantToShare(laid, pad.id, AT(25), only(a, c))).toBe(a)
    expect(variantToShare(laid, pad.id, AT(25), only())).toBeUndefined()
  })

  it('shares them out among several strokes laid at once', () => {
    // A throw of the hand: each stroke is asked for with the ones before it.
    const [a, b] = [1, 2].map((seed) => variantSampleId(pad.sound, seed, AT(25)))
    const thrown = [stroke(pad, a), stroke(pad, b), stroke(pad, b)]
    for (let n = 0; n < 4; n += 1) thrown.push(stroke(pad, variantToShare(thrown, pad.id, AT(25))))
    expect(thrown.slice(3).map((each) => each.variant)).toEqual([a, a, b, a])
  })

  it('takes one at the setting Vary is at now before one at another', () => {
    const near = variantSampleId(pad.sound, 1, AT(25))
    const far = variantSampleId(pad.sound, 2, AT(80))
    const laid = [stroke(pad, near), stroke(pad, far), stroke(pad, far)]
    expect(variantToShare(laid, pad.id, AT(80))).toBe(far)
    expect(variantToShare(laid, pad.id, AT(25))).toBe(near)
    expect(variantToShare(laid, pad.id, AT(50))).toBe(near)
    // Another kind turned up is another setting: neither is at it, so the one fewer strokes play.
    expect(variantToShare(laid, pad.id, { ...AT(80), chords: 5 })).toBe(near)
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

  it('is at the amounts Vary is at as the stroke is laid, whatever the piece has at other amounts', () => {
    // The amounts were turned up and a stroke laid at once: it is not given one of the six the piece has at the earlier amounts.
    const laid: SampleRegion[] = []
    for (let n = 0; n < 6; n += 1) laid.push(stroke(pad, variantToLay(laid, pad.id, SEED, AT(60))))
    const after = { ...AT(50), chords: 100 }
    for (let n = 0; n < 3; n += 1) laid.push(stroke(pad, variantToLay(laid, pad.id, SEED, after)))
    expect(laid.slice(6).map((each) => variantOf(each.variant!)?.amounts)).toEqual([after, after, after])
    expect(new Set(laid.map((each) => each.variant)).size).toBe(9)
  })

  it('is not one whose audio could not be had: the next stroke shares one the piece has, or is the sound as listed', () => {
    const next = variantToLay([], pad.id, SEED, AT(25))!
    expect(variantToLay([], pad.id, SEED, AT(25), (variant) => variant === next)).toBeUndefined()
    const had = variantSampleId(pad.sound, 700, AT(25))
    const laid = [stroke(pad, had)]
    const second = variantToLay(laid, pad.id, SEED, AT(25))!
    expect(second).not.toBe(had)
    expect(variantToLay(laid, pad.id, SEED, AT(25), (variant) => variant === second)).toBe(had)
    expect(variantToLay(laid, pad.id, SEED, AT(25), () => true)).toBeUndefined()
  })

  it('is none at an amount of 0, for a sound that is not a factory sound, and for a variant itself', () => {
    expect(variantToLay([], pad.id, SEED, AT(0))).toBeUndefined()
    expect(variantToLay([], 42, SEED, AT(25))).toBeUndefined()
    expect(variantToLay([], variantSampleId(pad.sound, 4, AT(25)), SEED, AT(25))).toBeUndefined()
  })
})

describe('the amounts Vary opens at', () => {
  const phrases = FACTORY_SAMPLES.filter((sample) => sample.sound.kind === 'melodic')
  /** Of eight strokes of each sound laid one after another, the share whose notes are the sound's own as listed. */
  const asListed = (amounts: VaryAmounts) => {
    let plain = 0
    for (const sample of phrases) {
      for (let n = 0; n < 8; n += 1) {
        const variant = variantSampleId(sample.sound, variantSeed(SEED, sample.sound.number, n), amounts)
        if (variantNotes(variant) === variantNotes(sample.id)) plain += 1
      }
    }
    return plain / (phrases.length * 8)
  }

  it('are heard: hardly a stroke of a phrase plays the very notes of the sound as listed', () => {
    expect(phrases.length).toBeGreaterThan(5)
    // The ones that still do are the three with under four strokes to rest or change places: two of
    // one note played through grains, and a drum loop of three hits. Every other phrase never does.
    expect(asListed(DEFAULT_VARY)).toBeLessThan(0.2)
    // Where they stood first, about every other stroke of a phrase did, and nine in ten of a held sound.
    expect(asListed({ chords: 10, speed: 10, pattern: 10, touch: 25 })).toBeGreaterThan(0.3)
  })
})

describe('Again: another variant for a stroke that is on the field', () => {
  const phrase = FACTORY_SAMPLES.find((sample) => sample.sound.kind === 'melodic')!
  const ALL: VaryAmounts = { chords: 100, speed: 100, pattern: 100, touch: 100 }

  /** A stroke pressed so many times, each press on what the one before left: the variants it went through. */
  function pressed(times: number, amounts: VaryAmounts, sample = phrase, others: SampleRegion[] = []): number[] {
    let held = stroke(sample, variantToLay(others, sample.id, SEED, amounts))
    const through = [held.variant ?? sample.id]
    for (let n = 0; n < times; n += 1) {
      const next = variantAgain([...others, held], held, SEED, amounts)
      if (next === undefined) break
      held = { ...held, variant: next }
      through.push(next)
    }
    return through
  }

  it('is a variant of the same sound at the amounts Vary is at, and never the one the stroke plays', () => {
    const held = stroke(pad, variantToLay([], pad.id, SEED, AT(25)))
    const next = variantAgain([held], held, SEED, AT(60))!
    expect(next).not.toBe(held.variant)
    expect(variantOf(next)).toMatchObject({ number: pad.sound.number, amounts: AT(60) })
    // A stroke that plays its sound as listed takes its first.
    const plain = stroke(pad)
    expect(variantOf(variantAgain([plain], plain, SEED, AT(60))!)?.amounts).toEqual(AT(60))
  })

  it('goes on from the one the stroke plays: press after press, never one it had before', () => {
    const through = pressed(20, ALL)
    expect(through).toHaveLength(21)
    expect(new Set(through).size).toBe(21)
    // And the same for the same piece.
    expect(pressed(20, ALL)).toEqual(through)
  })

  it('takes one whose notes are not the ones the stroke plays, at the amounts Vary opens at and where it stood first', () => {
    const FIRST: VaryAmounts = { chords: 10, speed: 10, pattern: 10, touch: 25 }
    for (const amounts of [DEFAULT_VARY, FIRST]) {
      // A phrase, and a held sound, which has few notes to vary: most of its variants play the notes as listed.
      for (const sample of [phrase, pad]) {
        const through = pressed(12, amounts, sample)
        for (let n = 1; n < through.length; n += 1) {
          expect(variantNotes(through[n]), `${sample.name}, press ${n}`).not.toBe(variantNotes(through[n - 1]))
        }
      }
    }
    // It looked past ones that differ by their touch alone: the pad's next variants in the order the seed gives them are mostly those.
    const held = stroke(pad, variantToLay([], pad.id, SEED, FIRST))
    const inOrder = Array.from({ length: 24 }, (_, n) => variantSampleId(pad.sound, variantSeed(SEED, pad.sound.number, n), FIRST))
    const after = inOrder.slice(inOrder.indexOf(held.variant!) + 1)
    const taken = variantAgain([held], held, SEED, FIRST)!
    expect(after.indexOf(taken)).toBeGreaterThan(0)
    expect(after.slice(0, after.indexOf(taken)).every((variant) => variantNotes(variant) === variantNotes(held.variant!))).toBe(true)
  })

  it('takes the next all the same where only the touch varies', () => {
    const through = pressed(6, AT(50))
    expect(new Set(through).size).toBe(7)
    expect(new Set(through.map((variant) => variantNotes(variant))).size).toBe(1)
  })

  it('never takes one another stroke of the piece plays while the piece may hold more', () => {
    const others = painted(5, DEFAULT_VARY, phrase)
    const through = pressed(10, DEFAULT_VARY, phrase, others)
    const theirs = variantsInUse(others)
    expect(through.slice(1).filter((variant) => theirs.includes(variant))).toEqual([])
  })

  it('shares another of its sound once the piece is full, and gives nothing where there is no other', () => {
    const full = painted(MAX_VARIANTS_PER_SOUND, AT(25))
    const held = stroke(pad, full[0].variant)
    const shared = variantAgain([...full, held], held, SEED, AT(25))!
    expect(variantsInUse(full)).toContain(shared)
    expect(shared).not.toBe(held.variant)
    // The one stroke of its sound in a piece that is full of other sounds' variants has no other to take.
    let others: SampleRegion[] = []
    for (const sample of FACTORY_SAMPLES.slice(2, 2 + MAX_VARIANTS_PER_PIECE / MAX_VARIANTS_PER_SOUND)) {
      others = painted(MAX_VARIANTS_PER_SOUND, AT(25), sample, others)
    }
    const alone = stroke(pad, variantSampleId(pad.sound, 5, AT(25)))
    expect(variantAgain([...others, alone], alone, SEED, AT(25))).toBeUndefined()
  })

  it('is not one whose audio could not be had', () => {
    const held = stroke(pad)
    const first = variantAgain([held], held, SEED, AT(25))!
    const second = variantAgain([held], held, SEED, AT(25), (variant) => variant === first)!
    expect(second).not.toBe(first)
    expect(variantAgain([held], held, SEED, AT(25), () => true)).toBeUndefined()
  })

  it('with Vary at 0 uses the amounts the stroke has, or the ones Vary opens at', () => {
    const had = stroke(pad, variantSampleId(pad.sound, 5, AT(60)))
    expect(amountsAgain(had, NO_VARY)).toEqual(AT(60))
    expect(amountsAgain(stroke(pad), NO_VARY)).toEqual(DEFAULT_VARY)
    expect(amountsAgain(had, AT(30))).toEqual(AT(30))
    expect(variantOf(variantAgain([had], had, SEED, NO_VARY)!)?.amounts).toEqual(AT(60))
  })

  it('has nothing for a sound that is not a factory sound', () => {
    const take: SampleRegion = { ...stroke(pad), sampleId: 42 }
    expect(variantAgain([take], take, SEED, DEFAULT_VARY)).toBeUndefined()
  })

  it('varies several strokes in one go, each with the ones before it counted', () => {
    const [a, b, c] = [stroke(phrase), stroke(phrase), stroke(pad)]
    const take: SampleRegion = { ...stroke(pad), sampleId: 42 }
    const varied = strokesVariedAgain([a, b, c, take], [a.id, b.id, a.id, c.id, take.id, 'gone'], SEED, DEFAULT_VARY)
    expect(varied.map((change) => change.id)).toEqual([a.id, b.id, c.id])
    expect(varied.map((change) => change.was)).toEqual([undefined, undefined, undefined])
    expect(varied[0].variant).not.toBe(varied[1].variant)
    expect(variantOf(varied[2].variant)?.number).toBe(pad.sound.number)
    // A ghost that waits has its variant: no stroke is given that one.
    const ghost = stroke(phrase, varied[0].variant)
    expect(strokesVariedAgain([a], [a.id], SEED, DEFAULT_VARY, [ghost])[0].variant).not.toBe(varied[0].variant)
  })

  it('says in a line what the stroke plays now, or why nothing was varied', () => {
    const held = { name: 'Handpan round Dm', sampleId: phrase.id }
    const take = { name: 'Take 3', sampleId: 42 }
    expect(againLine([], [])).toBe('Vary again has no stroke to vary: select one, or draw one first.')
    expect(againLine([take], [])).toBe('"Take 3" plays as it is: only factory sounds vary.')
    expect(againLine([take, take], [])).toBe('These strokes play as they are: only factory sounds vary.')
    expect(againLine([held], [])).toBe('Vary again found no other variant: the piece holds as many as it may.')
    const touched = variantSampleId(phrase.sound, 3, AT(50))
    expect(variantWords(touched)).toEqual([])
    expect(againLine([held], [{ id: 'a', was: undefined, variant: touched }])).toBe('Vary again: "Handpan round Dm" with another touch.')
    // One that plays something else says what: a chord, a speed, notes resting.
    const told = Array.from({ length: 40 }, (_, seed) => variantWords(variantSampleId(phrase.sound, seed + 1, ALL))).flat()
    expect(told.some((words) => /^on a chord a (third|fourth|step) (up|down)$/.test(words))).toBe(true)
    expect(told.some((words) => /^\d+ notes? resting$/.test(words))).toBe(true)
    const some = variantSampleId(phrase.sound, 3, ALL)
    expect(againLine([held], [{ id: 'a', was: undefined, variant: some }])).toBe(`Vary again: "Handpan round Dm" ${variantWords(some).join(', ')}.`)
    const two = [{ id: 'a', was: undefined, variant: some }, { id: 'b', was: undefined, variant: touched }]
    expect(againLine([held, held], two)).toBe('Vary again: 2 strokes varied.')
    expect(againLine([held, held, take], two)).toBe('Vary again: 2 strokes varied, 1 plays as it is.')
    expect(againLine([held, take, take], [two[0]])).toBe('Vary again: 1 stroke varied, 2 play as they are.')
  })
})
