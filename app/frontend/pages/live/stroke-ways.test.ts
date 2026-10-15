import { describe, expect, it } from 'vitest'

import { MAX_CLIP_TURNS } from '@kieranklaassen/live-mix'
import { TAKE_ORDERS, WAYS, WAY_FAMILIES, chordMoves, playSound, varySound, wayTakes, waysFor } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES, factorySample, variantOnChord, variantSampleId, type FactorySample } from '@/audio/factory-sounds'
import { generatedRecipe } from '@/audio/generated-sounds'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'
import { madeWayNotes, readWayTakeUrl, strokeAudio, wayTakeUrlOf } from '@/audio/way-takes'

import {
  ANOTHER_WAY,
  MAX_WAY_PASSES,
  WAY_FAR_STOPS,
  WAY_HOLD_CHOICES,
  WAY_ORDERS,
  anotherWay,
  cleanWay,
  sameWay,
  strokeWayToJson,
  strokesGivenWay,
  strokesRecounted,
  NO_WAY,
  wayAnswerWhy,
  wayAskArgs,
  wayAudioIds,
  wayBaseAudio,
  wayChordsRefusal,
  wayFarCells,
  wayHoldsWords,
  wayLine,
  wayName,
  wayNow,
  LENT_WORDS,
  NOT_FOR_STROKE,
  reasonOf,
  waysByPress,
  wayPassesInUse,
  wayPassesRefusal,
  wayPassesUnnamed,
  wayPlaces,
  wayRecounted,
  waySentence,
  wayShown,
  waysListed,
  waysOffered,
  withWay,
  type StrokeWay,
  type WayOrder,
} from './stroke-ways'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const SEED = 7
const DEFAULT_VARY = { chords: 40, speed: 25, pattern: 50, touch: 50 }

function laid(sample: FactorySample, over: Partial<SampleRegion> = {}): SampleRegion {
  return { ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0, sourceDurationSec: sample.sound.durationSec }), id: 'a', ...over }
}
/** A stroke of audio: it has no notes. */
function rain(over: Partial<SampleRegion> = {}): SampleRegion {
  return { ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 0, sourceDurationSec: 10 }), id: 'r', ...over }
}
const listedOn = (stroke: SampleRegion): string[] => waysOffered(stroke, { seed: SEED }).families.flatMap((family) => family.ways.map((way) => way.id))

// A sound with a few ways to list, and the first two of them.
const phrase = FACTORY_SAMPLES.find((each) => !each.sound.loopCrossfadeSec && listedOn(laid(each)).length >= 3)!
const [first, second] = listedOn(laid(phrase))
const rowOf = (id: string) => WAYS.find((way) => way.id === id)!
const ownFar = (id: string): number => Math.round(rowOf(id).far.default * 100)
/** The word the model gives a stroke of `phrase` for a way. */
function wordFor(id: string, over: Partial<StrokeWay> = {}): StrokeWay {
  const far = over.far ?? ownFar(id)
  const seed = over.seed ?? SEED
  const counted = wayTakes(phrase.sound, { way: id, seed, far: far / 100 })
  return { id, seed, far, order: 'in-turn', holds: 1, takes: counted.takes, round: [...counted.round], ...over }
}

/** Every sentence a person may read has no pass called a "take", and no em-dash. */
function plain(words: string) {
  expect(words).not.toMatch(/\btakes?\b/i)
  expect(words).not.toContain('—')
  expect(words.length).toBeGreaterThan(0)
}

describe('the orders', () => {
  it('are the four the library has, under its names, each with a sentence of the app', () => {
    expect(WAY_ORDERS.map((order) => order.id)).toEqual(TAKE_ORDERS.map((order) => order.id))
    expect(WAY_ORDERS.map((order) => order.name)).toEqual(TAKE_ORDERS.map((order) => order.name))
    for (const order of WAY_ORDERS) {
      plain(order.words)
      expect(order.words.length).toBeLessThanOrEqual(300)
    }
  })

  it('give a list a clip can hold, the same on a second call, that names the passes the order promises', () => {
    for (const order of WAY_ORDERS) {
      for (let takes = 2; takes <= 8; takes += 1) {
        for (const length of [1, 2, 3, 5, 8, 11, 16]) {
          for (const seed of [0, 1, SEED, -40]) {
            // A round as a way gives one: every pass in it, some of them more than once.
            const round = Array.from({ length: Math.max(length, takes) }, (_, place) => (place < takes ? place : (place * 3 + seed + 40) % takes))
            const way: StrokeWay = { id: first, seed, far: 50, order: order.id, holds: 1, takes, round }
            const places = wayPlaces(way)!
            const about = `${order.id} ${takes} ${length} ${seed}`
            expect(places, about).not.toBeNull()
            expect(places.length, about).toBeLessThanOrEqual(MAX_CLIP_TURNS)
            expect(places.every((take) => Number.isInteger(take) && take >= 0 && take < takes), about).toBe(true)
            expect(wayPlaces({ ...way, round: [...round] }), about).toEqual(places)
            const named = new Set(places).size
            if (order.id === 'mostly-stays') expect(named, about).toBeGreaterThanOrEqual(2)
            else expect(named, about).toBe(takes)
          }
        }
      }
    }
  })

  it('give no list where it would be longer than a clip holds turns: it is never cut', () => {
    const round = Array.from({ length: MAX_CLIP_TURNS + 1 }, (_, place) => place % 8)
    expect(wayPlaces({ id: first, seed: 1, far: 50, order: 'in-turn', holds: 1, takes: 8, round })).toBeNull()
    // And a word as it is read from a piece never has such a round.
    const read = cleanWay({ id: first, seed: 1, far: 50, order: 'in-turn', holds: 1, takes: 8, round })!
    expect(read.round).toEqual([0, 1, 2, 3, 4, 5, 6, 7])
    expect(wayPlaces(read)).not.toBeNull()
  })

  it('do not ask how long a place lasts: the same list whatever Holds is', () => {
    const way = wordFor(first)
    expect(wayPlaces({ ...way, holds: 8 })).toEqual(wayPlaces(way))
  })
})

describe('a way as it is read from a piece', () => {
  const word = { id: first, seed: 3, far: 50, order: 'dealt', holds: 2, takes: 3, round: [0, 1, 2, 1] }

  it('comes back as it is where it is whole', () => {
    expect(cleanWay(word)).toEqual(word)
    expect(strokeWayToJson(cleanWay(word)!)).toEqual(word)
  })

  it('is no way where this build does not have the way, and where the count is none a way gives', () => {
    expect(cleanWay({ ...word, id: 'no-such-way' })).toBeUndefined()
    expect(cleanWay({ ...word, id: 12 })).toBeUndefined()
    expect(cleanWay({ ...word, takes: 1 })).toBeUndefined()
    expect(cleanWay({ ...word, takes: 9 })).toBeUndefined()
    expect(cleanWay({ ...word, takes: 2.5 })).toBeUndefined()
    expect(cleanWay({ ...word, takes: undefined })).toBeUndefined()
    expect(cleanWay(null)).toBeUndefined()
    expect(cleanWay('rising')).toBeUndefined()
    expect(cleanWay([word])).toBeUndefined()
  })

  it('is read leniently otherwise: the order, how far, how long a place lasts, the seed and the round', () => {
    expect(cleanWay({ ...word, order: 'sideways' })!.order).toBe('in-turn')
    expect(cleanWay({ ...word, far: -5 })!.far).toBe(0)
    expect(cleanWay({ ...word, far: 140 })!.far).toBe(100)
    expect(cleanWay({ ...word, far: 33.4 })!.far).toBe(33)
    expect(cleanWay({ ...word, far: 'half' })!.far).toBe(0)
    expect(cleanWay({ ...word, holds: 0 })!.holds).toBe(1)
    expect(cleanWay({ ...word, holds: 900 })!.holds).toBe(64)
    expect(cleanWay({ ...word, holds: undefined })!.holds).toBe(1)
    expect(cleanWay({ ...word, seed: 3.6 })!.seed).toBe(4)
    expect(cleanWay({ ...word, seed: 'x' })!.seed).toBe(0)
    expect(cleanWay({ ...word, round: [0, 3] })!.round).toEqual([0, 1, 2])
    expect(cleanWay({ ...word, round: [] })!.round).toEqual([0, 1, 2])
    expect(cleanWay({ ...word, round: 'x' })!.round).toEqual([0, 1, 2])
  })

  it('is no way beside chords taken in turn, which stay; one chord and a way go together', () => {
    expect(cleanWay(word, { steps: [0, 5], every: 1 })).toBeUndefined()
    expect(cleanWay(word, { steps: [5], every: 1 })).toEqual(word)
    expect(cleanWay(word, undefined)).toEqual(word)
  })

  it('is told apart from another by every part of it', () => {
    const way = cleanWay(word)!
    expect(sameWay(way, { ...way, round: [...way.round] })).toBe(true)
    expect(sameWay(undefined, undefined)).toBe(true)
    expect(sameWay(way, undefined)).toBe(false)
    const others: StrokeWay[] = [
      { ...way, id: second },
      { ...way, seed: 4 },
      { ...way, far: 51 },
      { ...way, order: 'grows' },
      { ...way, holds: 4 },
      { ...way, takes: 4 },
      { ...way, round: [0, 1, 2] },
      { ...way, round: [0, 1, 2, 0] },
    ]
    for (const other of others) expect(sameWay(way, other)).toBe(false)
  })
})

describe('the audio of a stroke with a way', () => {
  it('is one pass for each place of the order, each at a url that says the audio, the way, the seed, how far and which pass', () => {
    const way = wordFor(first, { order: 'dealt' })
    const stroke = laid(phrase, { way })
    const ids = wayAudioIds(stroke)!
    const places = wayPlaces(way)!
    expect(ids).toHaveLength(places.length)
    ids.forEach((id, place) => {
      expect(readWayTakeUrl(wayTakeUrlOf(id)!)).toEqual({ baseUrl: phrase.url, way: first, seed: SEED, far: way.far, take: places[place] })
      const audio = strokeAudio(stroke, id)!
      const played = playSound(phrase.sound, { way: first, seed: SEED, far: way.far / 100, take: places[place] })
      expect(audio.recipe?.phrase.notes).toEqual(played.phrase.notes)
    })
    // As many different audios as the way has passes.
    expect(new Set(ids).size).toBe(way.takes)
    expect(wayAudioIds(laid(phrase, { way: { ...way } }))).toEqual(ids)
  })

  it('is played from the variant the stroke varies by, and from the one chord it is held on', () => {
    const variant = variantSampleId(phrase.sound, 12, DEFAULT_VARY)
    const variantUrl = factorySample(variant)!.url
    const onVariant = laid(phrase, { variant, way: wordFor(first) })
    expect(wayBaseAudio(onVariant)).toBe(variant)
    for (const id of wayAudioIds(onVariant)!) expect(readWayTakeUrl(wayTakeUrlOf(id)!)!.baseUrl).toBe(variantUrl)

    const pad = FACTORY_SAMPLES.find((each) => chordMoves(each.sound).length >= 2 && listedOn(laid(each)).length > 0)!
    const [step] = chordMoves(pad.sound)
    const held = laid(pad, { chords: { steps: [step], every: 1 } })
    const onChord = variantOnChord(pad.id, undefined, step)!
    expect(wayBaseAudio(held)).toBe(onChord)
    const [id] = listedOn(held)
    const { given } = strokesGivenWay([held], ['a'], { way: id }, { seed: SEED })
    expect(given).toHaveLength(1)
    for (const audio of wayAudioIds(given[0])!) expect(readWayTakeUrl(wayTakeUrlOf(audio)!)!.baseUrl).toBe(factorySample(onChord)!.url)
  })

  it('is nothing for a stroke with no way, one that takes chords in turn, and one whose order has no list', () => {
    expect(wayAudioIds(laid(phrase))).toBeNull()
    expect(wayAudioIds(laid(phrase, { way: wordFor(first), chords: { steps: [0, 5], every: 1 } }))).toBeNull()
    const round = Array.from({ length: MAX_CLIP_TURNS + 1 }, (_, place) => place % 2)
    expect(wayAudioIds(laid(phrase, { way: { ...wordFor(first), takes: 2, round } }))).toBeNull()
    expect(wayAudioIds(rain({ way: wordFor(first) }))).toBeNull()
  })
})

describe('the ways a stroke can be given', () => {
  it('are the ways with two different passes or more on its notes, family by family in the library\'s order', () => {
    const offered = waysOffered(laid(phrase), { seed: SEED })
    expect(offered.why).toBeNull()
    const ids = offered.families.flatMap((family) => family.ways.map((way) => way.id))
    const expected = waysFor(phrase.sound, { seed: SEED }).filter(
      (id) => wayTakes(phrase.sound, { way: id, seed: SEED, far: rowOf(id).far.default }).takes >= 2,
    )
    expect([...ids].sort()).toEqual([...expected].sort())
    // Families in the library's order, and none with nothing to list.
    const order = WAY_FAMILIES.map((family) => family.id)
    const families = offered.families.map((family) => family.id)
    expect(families).toEqual(order.filter((id) => families.includes(id)))
    for (const family of offered.families) {
      expect(family.name).toBe(WAY_FAMILIES.find((each) => each.id === family.id)!.name)
      expect(family.ways.length).toBeGreaterThan(0)
      for (const way of family.ways) {
        const row = rowOf(way.id)
        expect(row.family).toBe(family.id)
        expect(way).toMatchObject({ name: row.name, words: row.words, farWords: row.far.words, far: ownFar(way.id) })
        expect(way.passes).toBe(wayTakes(phrase.sound, { way: way.id, seed: SEED, far: row.far.default }).takes)
        expect(way.passes).toBeGreaterThanOrEqual(2)
      }
    }
  })

  it('are listed for the variant the stroke plays: the notes without its touch', () => {
    const variant = variantSampleId(phrase.sound, 31, DEFAULT_VARY)
    const plainNotes = varySound(phrase.sound, { seed: 31, chords: 0.4, speed: 0.25, pattern: 0.5, touch: 0 })
    const expected = waysFor(plainNotes, { seed: SEED }).filter((id) => wayTakes(plainNotes, { way: id, seed: SEED, far: rowOf(id).far.default }).takes >= 2)
    expect([...listedOn(laid(phrase, { variant }))].sort()).toEqual([...expected].sort())
  })

  it('are the ways of a held chord for a sound of one held note or two, on the notes it is lent', () => {
    const heldOf = (notes: number) => FACTORY_SAMPLES.find((each) => each.sound.loopCrossfadeSec && !each.sound.kit && each.sound.source === undefined && new Set(each.sound.phrase.notes.map((note) => note.note)).size === notes && each.sound.phrase.notes.every((note) => note.atSec === 0))!
    const [one, two, chord] = [heldOf(1), heldOf(2), heldOf(4)]
    const HELD = ['rising', 'there-and-back', 'outside-in', 'staggered-entries', 'voices-come-and-go', 'unequal-rounds']
    for (const sample of [one, two]) {
      expect(listedOn(laid(sample)), sample.name).toEqual(HELD)
      expect(waysOffered(laid(sample), { seed: SEED }).why).toBeNull()
    }
    // Three notes are above the lowest once it is lent: a sound of one note is lent three, of two is lent two.
    expect(waysListed(laid(one), { seed: SEED }).lent).toBe(3)
    expect(waysListed(laid(two), { seed: SEED }).lent).toBe(2)
    // A chord of its own is dealt as written, and audio has no notes to lend to.
    expect(waysListed(laid(chord), { seed: SEED }).lent).toBe(0)
    expect(waysListed(laid(phrase), { seed: SEED }).lent).toBe(0)
    expect(waysListed(rain(), { seed: SEED }).lent).toBe(0)
    plain(LENT_WORDS)
  })

  it('are one sentence where there is none to pick: audio, chords in turn, and a sound no way fits', () => {
    const audio = waysOffered(rain(), { seed: SEED })
    expect(audio.families).toEqual([])
    expect(audio.why).toContain('"Rain"')
    plain(audio.why!)

    const chords = waysOffered(laid(phrase, { chords: { steps: [0, 5], every: 1 } }), { seed: SEED })
    expect(chords.families).toEqual([])
    expect(chords.why).toContain('chords in turn')
    plain(chords.why!)

    const still = FACTORY_SAMPLES.find((each) => waysFor(each.sound, { seed: SEED }).length === 0)!
    const none = waysOffered(laid(still), { seed: SEED })
    expect(none.families).toEqual([])
    expect(none.why).toMatch(new RegExp(`^No way can play "${still.name}"[:.] `))
    plain(none.why!)
  })

  it('say in a line why no way can play a sound: that it has no notes, the one reason, or that the list says', () => {
    const none = FACTORY_SAMPLES.filter((each) => waysFor(each.sound, { seed: SEED }).length === 0)
    const whyOf = (sample: FactorySample) => waysListed(laid(sample), { seed: SEED })
    // A sound whose keys are hits of a kit or cuts of another sound's audio: said in the app's words, not the library's.
    const cut = none.find((each) => each.sound.kit || wayTakes(each.sound, { way: 'rising', seed: SEED, far: 0 }).refusal === 'Its keys are not notes.')!
    expect(whyOf(cut).why).toBe(`No way can play "${cut.name}": it has no notes of its own.`)
    // Every sentence of the kind names the sound and ends as a sentence, and none speaks of keys or of two passes.
    const forms = new Set<string>()
    for (const sample of none) {
      const listed = whyOf(sample)
      expect(listed.ofSound, sample.name).toBe(true)
      expect(listed.why, sample.name).toMatch(new RegExp(`^No way can play "${sample.name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}"[:.] .+\\.$`))
      expect(listed.why, sample.name).not.toMatch(/keys are not notes|two different passes/)
      plain(listed.why!)
      forms.add(listed.why!.replace(`"${sample.name}"`, '"X"'))
      // Each way's own reason is in the same words.
      for (const way of listed.families.flatMap((family) => family.ways)) expect(way.why, `${sample.name} ${way.id}`).not.toContain('keys are not notes')
    }
    expect(forms.has(`No way can play "X": it has no notes of its own.`)).toBe(true)
    // It is the stroke, not the sound, that keeps a stroke with chords in turn from a way; and a stroke that can be given one says nothing.
    expect(waysListed(laid(phrase, { chords: { steps: [0, 5], every: 1 } }), { seed: SEED }).ofSound).toBe(false)
    expect(waysListed(laid(phrase), { seed: SEED }).ofSound).toBe(false)
    expect(waysListed(rain(), { seed: SEED }).ofSound).toBe(true)
  })
})

describe('the list of every way as the bar draws it', () => {
  const all = (sample: FactorySample) => waysListed(laid(sample), { seed: SEED })
  const ids = (ways: readonly { id: string }[]) => ways.map((way) => way.id)

  it('has the ways a press sets first, in the table\'s order, and every other way once under what it lacks', () => {
    const listed = all(phrase)
    const parts = waysByPress(listed)
    const table = listed.families.flatMap((family) => family.ways)
    expect(ids(parts.can)).toEqual(ids(table.filter((way) => way.why === null)))
    expect(parts.can.length).toBeGreaterThan(0)
    const held = parts.held.flatMap((group) => group.ways)
    expect(ids(held)).toHaveLength(WAYS.length - parts.can.length)
    expect(new Set([...ids(parts.can), ...ids(held)]).size).toBe(WAYS.length)
    for (const group of parts.held) {
      // The heading is the reason every way under it gives, as a few words with no full stop.
      for (const way of group.ways) expect(reasonOf(way.why!), way.id).toBe(`${group.lacks}.`)
      expect(group.lacks).not.toBe(NOT_FOR_STROKE)
      plain(group.lacks)
    }
    // No two groups lack the same.
    expect(new Set(parts.held.map((group) => group.lacks)).size).toBe(parts.held.length)
  })

  it('keeps the way that is on among the ways to press, also where it has nothing to play now', () => {
    const listed = all(phrase)
    const lacking = listed.families.flatMap((family) => family.ways).find((way) => way.why !== null)!
    expect(ids(waysByPress(listed).can)).not.toContain(lacking.id)
    const parts = waysByPress(listed, lacking.id)
    expect(ids(parts.can)).toContain(lacking.id)
    expect(ids(parts.held.flatMap((group) => group.ways))).not.toContain(lacking.id)
  })

  it('puts every way under one plain heading where the stroke has no notes for any, and under what each lacks where it has', () => {
    // Audio: every way is held for the stroke's one reason, which the line over the list gives.
    const audio = waysByPress(waysListed(rain(), { seed: SEED }))
    expect(audio.can).toEqual([])
    expect(audio.held.map((group) => group.lacks)).toEqual([NOT_FOR_STROKE])
    expect(audio.held[0].ways).toHaveLength(WAYS.length)
    // A factory sound no way can play: the ways still say what each lacks, where they lack different things.
    const still = FACTORY_SAMPLES.find((each) => waysFor(each.sound, { seed: SEED }).length === 0)!
    const none = waysByPress(all(still))
    expect(none.can).toEqual([])
    expect(none.held.flatMap((group) => group.ways)).toHaveLength(WAYS.length)
    if (none.held.length > 1) expect(none.held.map((group) => group.lacks)).not.toContain(NOT_FOR_STROKE)
    else expect(none.held[0].lacks).toBe(NOT_FOR_STROKE)
  })

  it('reads a row\'s reason after the stroke\'s name, whatever the name holds', () => {
    expect(reasonOf('Rising has nothing different to play on "Pad": Needs a phrase.')).toBe('Needs a phrase.')
    expect(reasonOf('Rising has nothing different to play on "Take: 3": Needs a phrase.')).toBe('Needs a phrase.')
    expect(reasonOf('"Rain" is audio.')).toBe('"Rain" is audio.')
  })
})

describe('how far, as cells', () => {
  /** What a way plays at an amount, as one string. */
  const playsAt = (sample: FactorySample, way: string, far: number): string | null => {
    const playing = { way, seed: SEED, far: far / 100 }
    const { takes } = wayTakes(sample.sound, playing)
    if (takes < 2) return null
    return Array.from({ length: takes }, (_, take) => JSON.stringify(playSound(sample.sound, { ...playing, take }).phrase.notes)).join('|')
  }
  /** The first sound and way of the bank whose amounts read as `fits` wants. */
  function found(fits: (plays: (string | null)[]) => boolean): { sample: FactorySample; way: string; plays: (string | null)[] } {
    for (const sample of FACTORY_SAMPLES.slice(0, 120)) {
      for (const way of waysFor(sample.sound, { seed: SEED })) {
        const plays = WAY_FAR_STOPS.map((far) => playsAt(sample, way, far))
        if (fits(plays)) return { sample, way, plays }
      }
    }
    throw new Error('the bank has no such sound and way')
  }
  const strokeOf = (sample: FactorySample, way: string, far: number): SampleRegion => {
    const counted = wayTakes(sample.sound, { way, seed: SEED, far: far / 100 })
    return laid(sample, { way: { id: way, seed: SEED, far, order: 'in-turn', holds: 1, takes: Math.max(2, counted.takes), round: [...counted.round] } })
  }

  it('are the amounts at which the way has two different passes, one cell where neighbours give the same passes', () => {
    const { sample, way, plays } = found((each) => each.some((played, stop) => stop > 0 && played !== null && played === each[stop - 1]) && new Set(each.filter(Boolean)).size >= 2)
    const cells = wayFarCells(strokeOf(sample, way, 0))
    // One cell for each run of the same passes, at the run's lowest amount.
    const expected = WAY_FAR_STOPS.filter((_, stop) => plays[stop] !== null && (stop === 0 || plays[stop] !== plays[stop - 1]))
    expect(cells.map((cell) => cell.far)).toEqual(expected)
    expect(cells.length).toBeLessThan(plays.filter(Boolean).length)
  })

  it('light the cell that holds the stroke\'s amount, also between two of the amounts', () => {
    const { sample, way } = found((each) => each.every((played, stop) => played !== null && (stop === 0 || played !== each[stop - 1])))
    expect(wayFarCells(strokeOf(sample, way, 50)).map((cell) => cell.lit)).toEqual([false, false, true, false, false])
    expect(wayFarCells(strokeOf(sample, way, 60)).map((cell) => cell.lit)).toEqual([false, false, true, false, false])
    expect(wayFarCells(strokeOf(sample, way, 100)).map((cell) => cell.lit)).toEqual([false, false, false, false, true])
  })

  it('are none where there is one cell or no cell: there is then nothing to choose', () => {
    const { sample, way } = found((each) => new Set(each.filter(Boolean)).size === 1 && each.filter(Boolean).length >= 2)
    expect(wayFarCells(strokeOf(sample, way, 50))).toEqual([])
    expect(wayFarCells(laid(phrase))).toEqual([])
    expect(wayFarCells(rain({ way: wordFor(first) }))).toEqual([])
  })
})

describe('another way', () => {
  const listed = listedOn(laid(phrase))

  it('is a listed way that is not the one on, from no way and from each listed way', () => {
    expect(listed).toContain(anotherWay(listed, SEED, undefined))
    for (const on of listed) {
      const next = anotherWay(listed, SEED, on)!
      expect(listed).toContain(next)
      expect(next).not.toBe(on)
    }
  })

  it('goes through every listed way before it comes back to one, in an order the seed draws', () => {
    const walk = (seed: number): string[] => {
      const seen: string[] = []
      let on: string | undefined
      for (let press = 0; press < listed.length; press += 1) {
        on = anotherWay(listed, seed, on)
        seen.push(on!)
      }
      return seen
    }
    expect([...walk(SEED)].sort()).toEqual([...listed].sort())
    expect(walk(SEED)).toEqual(walk(SEED))
    expect([3, 11, 19, 240, 5001].some((seed) => walk(seed).join() !== walk(SEED).join())).toBe(true)
    // The order does not depend on how the ways were handed over.
    expect(anotherWay([...listed].reverse(), SEED, listed[0])).toBe(anotherWay(listed, SEED, listed[0]))
  })

  it('is none where the one listed way is on, and that way where a way no longer listed is on', () => {
    expect(anotherWay([first], SEED, first)).toBeUndefined()
    expect(anotherWay([], SEED, undefined)).toBeUndefined()
    expect(anotherWay([first], SEED, 'gone')).toBe(first)
  })
})

describe('a way for strokes', () => {
  const sounds = { seed: SEED }

  it('sets a new way at its own How far, In turn, each place one pass, on the piece\'s seed', () => {
    const { given, refused } = strokesGivenWay([laid(phrase)], ['a'], { way: first }, sounds)
    expect(refused).toEqual([])
    expect(given).toHaveLength(1)
    expect(given[0].way).toEqual(wordFor(first))
    expect(given[0].way!.takes).toBeGreaterThanOrEqual(2)
  })

  it('keeps the order and how long a place lasts under another way, and moves How far to the new way\'s own', () => {
    const before = laid(phrase, { way: wordFor(first, { order: 'grows', holds: 4, far: ownFar(first) === 100 ? 75 : 100, seed: 2 }) })
    const { given } = strokesGivenWay([before], ['a'], { way: second }, sounds)
    expect(given[0].way).toEqual(wordFor(second, { order: 'grows', holds: 4 }))
    // The seed is the piece's as it is now.
    expect(given[0].way!.seed).toBe(SEED)
  })

  it('changes the order and how long a place lasts from the word alone: the passes are not counted anew', () => {
    // A count the notes would not give now: it stays as the word has it.
    const before = laid(phrase, { way: { ...wordFor(first), takes: 2, round: [0, 1] } })
    const { given } = strokesGivenWay([before], ['a'], { order: 'dealt', holds: 8 }, sounds)
    expect(given[0].way).toEqual({ ...before.way!, order: 'dealt', holds: 8 })
    // And on a stroke whose notes are not here to be read.
    const away = rain({ way: wordFor(first) })
    expect(strokesGivenWay([away], ['r'], { order: 'grows' }, sounds).given[0].way).toEqual({ ...away.way!, order: 'grows' })
  })

  it('counts the passes anew where How far or the seed is said, and keeps the way, the order and the rest', () => {
    const before = laid(phrase, { way: wordFor(first, { order: 'dealt', holds: 2 }) })
    const far = WAY_FAR_STOPS.find((stop) => stop !== before.way!.far && wayTakes(phrase.sound, { way: first, seed: SEED, far: stop / 100 }).takes >= 2)!
    expect(strokesGivenWay([before], ['a'], { far }, sounds).given[0].way).toEqual(wordFor(first, { far, order: 'dealt', holds: 2 }))
    const seeded = strokesGivenWay([before], ['a'], { seed: 91 }, { seed: 4 })
    if (seeded.given.length > 0) expect(seeded.given[0].way).toEqual(wordFor(first, { seed: 91, order: 'dealt', holds: 2 }))
    else expect(seeded.refused[0].why).toContain(wayName(first))
  })

  it('takes a way off, and says so where there is none to take off', () => {
    const before = laid(phrase, { way: wordFor(first) })
    const { given } = strokesGivenWay([before], ['a'], { way: null }, sounds)
    expect(given[0].way).toBeUndefined()
    expect('way' in given[0]).toBe(false)
    const none = strokesGivenWay([laid(phrase)], ['a'], { way: null }, sounds)
    expect(none.given).toEqual([])
    expect(none.refused[0].why).toBe(`"${phrase.name}" has no way on it.`)
  })

  it('gives the next of the listed ways for "another", as Another way does', () => {
    const listed = listedOn(laid(phrase))
    const { given } = strokesGivenWay([laid(phrase)], ['a'], { way: ANOTHER_WAY }, sounds)
    expect(given[0].way!.id).toBe(anotherWay(listed, SEED, undefined))
    const again = strokesGivenWay(given, ['a'], { way: ANOTHER_WAY }, sounds)
    expect(again.given[0].way!.id).toBe(anotherWay(listed, SEED, given[0].way!.id))
    expect(again.given[0].way!.id).not.toBe(given[0].way!.id)
  })

  it('refuses in a sentence: no such way, a way with nothing to play, the same way again, audio, chords in turn, no way yet', () => {
    const why = (strokes: SampleRegion[], ask: Parameters<typeof strokesGivenWay>[2]): string => {
      const { given, refused } = strokesGivenWay(strokes, [strokes[0].id], ask, sounds)
      expect(given).toEqual([])
      expect(refused).toHaveLength(1)
      expect(refused[0]).toMatchObject({ strokeId: strokes[0].id, name: strokes[0].name })
      plain(refused[0].why)
      return refused[0].why
    }
    expect(why([laid(phrase)], { way: 'no-such-way' })).toBe('There is no way "no-such-way".')
    const nothing = WAYS.find((way) => wayTakes(phrase.sound, { way: way.id, seed: SEED, far: way.far.default }).takes < 2)!
    expect(why([laid(phrase)], { way: nothing.id })).toContain(`${nothing.name} has nothing different to play on "${phrase.name}": `)
    expect(why([laid(phrase, { way: wordFor(first) })], { way: first })).toContain('already')
    expect(why([rain()], { way: first })).toContain('is audio')
    expect(why([laid(phrase, { chords: { steps: [0, 5], every: 1 } })], { way: first })).toContain('chords in turn')
    expect(why([laid(phrase)], { order: 'dealt' })).toContain('no way yet')
  })

  it('puts the library\'s reason in the app\'s words where the library speaks of takes', () => {
    // Every reason the library gives for a way on a bank sound comes through without the word.
    let seen = 0
    for (const sample of FACTORY_SAMPLES.slice(0, 60)) {
      for (const way of WAYS) {
        if (wayTakes(sample.sound, { way: way.id, seed: SEED, far: way.far.default }).takes >= 2) continue
        const { refused } = strokesGivenWay([laid(sample)], ['a'], { way: way.id }, sounds)
        plain(refused[0].why)
        seen += 1
      }
    }
    expect(seen).toBeGreaterThan(100)
  })

  it('gives each stroke asked its own answer, the ones asked first first', () => {
    const strokes = [laid(phrase, { id: 'a' }), rain(), laid(phrase, { id: 'c', way: wordFor(first) })]
    const { given, refused } = strokesGivenWay(strokes, ['a', 'r', 'c', 'gone'], { way: first }, sounds)
    expect(given.map((stroke) => stroke.id)).toEqual(['a'])
    expect(refused.map((each) => each.strokeId)).toEqual(['r', 'c'])
  })
})

describe('the passes of ways a piece holds', () => {
  const sounds = { seed: SEED }
  /** Strokes of other sounds that hold `passes` passes of ways between them, by their paint. */
  function holding(passes: number): SampleRegion[] {
    const strokes: SampleRegion[] = []
    let left = passes
    for (let n = 0; left > 0; n += 1) {
      const takes = Math.min(8, left === 9 ? 7 : left)
      strokes.push(laid(phrase, { id: `h${n}`, way: { id: first, seed: 1000 + n, far: 50, order: 'in-turn', holds: 1, takes, round: Array.from({ length: takes }, (_, take) => take) } }))
      left -= takes
    }
    return strokes
  }

  it('are counted once for each different audio, way, seed and How far, however many strokes share them, muted or not', () => {
    const way = wordFor(first)
    expect(wayPassesInUse([laid(phrase)])).toBe(0)
    expect(wayPassesInUse([laid(phrase, { way })])).toBe(way.takes)
    expect(wayPassesInUse([laid(phrase, { way }), laid(phrase, { id: 'b', way: { ...way, order: 'dealt', holds: 4 }, muted: true })])).toBe(way.takes)
    expect(wayPassesInUse([laid(phrase, { way, muted: true })])).toBe(way.takes)
    // Another seed, another How far, another way and another audio are each passes of their own.
    const variant = variantSampleId(phrase.sound, 12, DEFAULT_VARY)
    const others = [{ ...way, seed: way.seed + 1 }, { ...way, far: way.far === 0 ? 1 : way.far - 1 }, { ...way, id: second }]
    for (const other of others) expect(wayPassesInUse([laid(phrase, { way }), laid(phrase, { id: 'b', way: other })])).toBe(way.takes * 2)
    expect(wayPassesInUse([laid(phrase, { way }), laid(phrase, { id: 'b', variant, way })])).toBe(way.takes * 2)
    expect(wayPassesInUse(holding(MAX_WAY_PASSES))).toBe(MAX_WAY_PASSES)
  })

  it('may reach the most a piece holds and not pass it', () => {
    const takes = wordFor(first).takes
    const room = holding(MAX_WAY_PASSES - takes)
    const fits = strokesGivenWay([...room, laid(phrase)], ['a'], { way: first }, sounds)
    expect(fits.refused).toEqual([])
    expect(wayPassesInUse([...room, ...fits.given])).toBe(MAX_WAY_PASSES)

    const full = holding(MAX_WAY_PASSES - takes + 1)
    const over = strokesGivenWay([...full, laid(phrase)], ['a'], { way: first }, sounds)
    expect(over.given).toEqual([])
    expect(over.refused[0].why).toContain(String(MAX_WAY_PASSES))
    plain(over.refused[0].why)
    // A stroke that shares its passes with one that has them costs nothing more.
    const shared = [...full, laid(phrase, { id: 'b', way: wordFor(first) })]
    expect(wayPassesInUse(shared)).toBeGreaterThan(MAX_WAY_PASSES)
    expect(strokesGivenWay([...shared, laid(phrase)], ['a'], { way: first }, sounds).refused).toEqual([])
  })

  it('refuse a change that takes a piece further past the most, and let one that does not', () => {
    const way = wordFor(first)
    const over = [...holding(MAX_WAY_PASSES + 6), laid(phrase, { way })]
    expect(wayPassesRefusal(over, over)).toBeNull()
    expect(wayPassesRefusal(over, over.slice(1))).toBeNull()
    expect(wayPassesRefusal(over, [...over, laid(phrase, { id: 'b', way: { ...way, seed: 77 } })])).not.toBeNull()
    expect(wayPassesRefusal([], holding(MAX_WAY_PASSES))).toBeNull()
    expect(wayPassesRefusal([], holding(MAX_WAY_PASSES + 1))).not.toBeNull()
    // Taking a way off, and a change of order, are never refused for the count.
    const off = strokesGivenWay(over, ['a'], { way: null }, sounds)
    expect(off.given).toHaveLength(1)
    expect(strokesGivenWay(over, ['a'], { order: 'grows' }, sounds).given).toHaveLength(1)
  })
})

describe('a way beside chords, and under new notes', () => {
  it('refuses chords in turn on a stroke with a way and names the way; one chord passes', () => {
    const stroke = laid(phrase, { way: wordFor(first) })
    const why = wayChordsRefusal(stroke, { steps: [0, 5], every: 1 })!
    expect(why).toContain(wayName(first))
    expect(why).toContain(`"${phrase.name}"`)
    plain(why)
    expect(wayChordsRefusal(stroke, { steps: [5], every: 1 })).toBeNull()
    expect(wayChordsRefusal(stroke, undefined)).toBeNull()
    expect(wayChordsRefusal(laid(phrase), { steps: [0, 5], every: 1 })).toBeNull()
  })

  it('counts the way anew on the notes the stroke now plays, and keeps the rest of the word', () => {
    const way = wordFor(first, { order: 'dealt', holds: 2 })
    let moved = 0
    for (let seed = 1; seed <= 40 && moved < 3; seed += 1) {
      const variant = variantSampleId(phrase.sound, seed, DEFAULT_VARY)
      const stroke = laid(phrase, { variant, way })
      const notes = varySound(phrase.sound, { seed, chords: 0.4, speed: 0.25, pattern: 0.5, touch: 0 })
      const counted = wayTakes(notes, { way: first, seed: SEED, far: way.far / 100 })
      const { stroke: next, off } = wayRecounted(stroke)
      if (counted.takes < 2) {
        expect(next.way).toBeUndefined()
        expect(off).toContain(wayName(first))
        plain(off!)
      } else {
        expect(off).toBeNull()
        expect(next.way).toEqual({ ...way, takes: counted.takes, round: counted.round })
        if (sameWay(next.way, way)) expect(next).toBe(stroke)
        else moved += 1
      }
    }
  })

  it('takes the way off, and says so, where fewer than two different passes are left', () => {
    // A sound the way has nothing to play on, under a word that says it has.
    const nothing = WAYS.find((way) => wayTakes(phrase.sound, { way: way.id, seed: SEED, far: way.far.default }).takes < 2)!
    const word: StrokeWay = { id: nothing.id, seed: SEED, far: ownFar(nothing.id), order: 'in-turn', holds: 1, takes: 2, round: [0, 1] }
    const stroke = laid(phrase, { way: word })
    const { stroke: next, off } = wayRecounted(stroke)
    expect(next.way).toBeUndefined()
    expect(next.id).toBe(stroke.id)
    expect(off).toBe(`"${phrase.name}" is no longer played ${nothing.name}: on its new notes the way has fewer than two different passes.`)
    plain(off!)
    // The same reading for the menu: the lit cell says the way has nothing different to play there.
    const now = wayNow(stroke)!
    expect(now.passes).toBe(0)
    expect(now.why).toContain(`${nothing.name} has nothing different to play on "${phrase.name}"`)
    plain(now.why!)
    expect(wayNow(laid(phrase, { way: wordFor(first) }))).toEqual({ passes: wordFor(first).takes, why: null })
    expect(wayNow(laid(phrase))).toBeNull()
  })

  it('counts several strokes anew in the order they are named: the way taken off with its line, the cap kept, the rest as they came', () => {
    const way = wordFor(first)
    const nothing = WAYS.find((each) => wayTakes(phrase.sound, { way: each.id, seed: SEED, far: each.far.default }).takes < 2)!
    const gone: StrokeWay = { id: nothing.id, seed: SEED, far: ownFar(nothing.id), order: 'in-turn', holds: 1, takes: 2, round: [0, 1] }
    // A variant on which the first way still has two passes or more.
    const variant = Array.from({ length: 40 }, (_, seed) => variantSampleId(phrase.sound, seed + 1, DEFAULT_VARY)).find(
      (each) => wayRecounted(laid(phrase, { variant: each, way })).stroke.way !== undefined,
    )!
    const piece = [laid(phrase, { id: 'bare' }), laid(phrase, { id: 'kept', way }), laid(phrase, { id: 'lost', way: gone })]
    const changed = [{ ...piece[2] }, { ...piece[1], variant }, { ...piece[0], variant }, laid(phrase, { id: 'elsewhere', way })]
    const { given, off, refused } = strokesRecounted(piece, changed)
    expect(given.map((stroke) => stroke.id)).toEqual(['lost', 'kept', 'bare'])
    expect(given[0].way).toBeUndefined()
    expect(off).toEqual([{ strokeId: 'lost', name: phrase.name, says: wayRecounted(piece[2]).off }])
    expect(given[1]).toEqual(wayRecounted({ ...piece[1], variant }).stroke)
    expect(given[1].way).toBeDefined()
    expect(given[2]).toEqual({ ...piece[0], variant })
    expect(refused).toEqual([])

    // A piece that is full: the new notes are passes of their own, which it has no room for.
    const takes = given[1].way!.takes
    const full = Array.from({ length: Math.ceil((MAX_WAY_PASSES - way.takes + 1) / 8) }, (_, n) =>
      laid(phrase, { id: `h${n}`, way: { id: second, seed: 2000 + n, far: 50, order: 'in-turn', holds: 1, takes: 8, round: [0, 1, 2, 3, 4, 5, 6, 7] } }),
    )
    // Another stroke shares the old passes, so the change frees none.
    const sharing = [...full, laid(phrase, { id: 'kept', way }), laid(phrase, { id: 'twin', way })]
    expect(wayPassesInUse(sharing) + takes).toBeGreaterThan(MAX_WAY_PASSES)
    const over = strokesRecounted(sharing, [{ ...sharing[sharing.length - 2], variant }])
    expect(over.given).toEqual([])
    expect(over.refused).toEqual([{ strokeId: 'kept', name: phrase.name, why: expect.stringContaining(String(MAX_WAY_PASSES)) }])
  })

  it('leaves a stroke with no way, and one whose notes are not here, as it is', () => {
    const bare = laid(phrase)
    expect(wayRecounted(bare)).toEqual({ stroke: bare, off: null })
    const away = rain({ way: wordFor(first) })
    expect(wayRecounted(away).stroke).toBe(away)
  })
})

describe('a way in words', () => {
  it('is a line and a sentence that name the way, the passes, the order and how long a place lasts', () => {
    const one = laid(phrase, { way: wordFor(first) })
    const long = laid(phrase, { way: wordFor(first, { order: 'mostly-stays' as WayOrder, holds: 4 }) })
    for (const stroke of [one, long]) {
      const way = stroke.way!
      for (const words of [wayLine(stroke), waySentence(stroke)]) {
        plain(words)
        expect(words).toContain(wayName(first))
        expect(words).toContain(`${way.takes} different passes`)
        expect(words).toContain(WAY_ORDERS.find((order) => order.id === way.order)!.name)
      }
    }
    expect(wayLine(one)).toContain('each for one pass')
    expect(wayLine(long)).toContain('each for 4 passes')
    expect(waySentence(laid(phrase))).toBe('')
    plain(wayLine(laid(phrase)))
    expect(withWay(one, undefined)).toEqual(laid(phrase))
  })

  it('has a sentence for each length of a place the menu offers', () => {
    for (const holds of WAY_HOLD_CHOICES) {
      plain(wayHoldsWords(holds))
      expect(wayHoldsWords(holds).length).toBeLessThanOrEqual(300)
    }
    expect(new Set(WAY_HOLD_CHOICES.map(wayHoldsWords)).size).toBe(WAY_HOLD_CHOICES.length)
  })
})

describe('a way on a made sound', () => {
  const D_FLAT = { root: 1, mode: 'major' as const }
  const line = generatedRecipe(MADE_SAMPLE_ID_BASE, { seed: 1, kind: 'melodic' }, D_FLAT)
  const texture = generatedRecipe(MADE_SAMPLE_ID_BASE + 1, { seed: 1, kind: 'texture' }, D_FLAT)
  const byHand: MadeSound = { ...line, sampleId: MADE_SAMPLE_ID_BASE + 2, name: 'By hand', generated: undefined }
  const fromAudio: MadeSound = { ...line, sampleId: MADE_SAMPLE_ID_BASE + 3, name: 'From audio', source: phrase.id }
  const library = new Map([line, texture, byHand, fromAudio].map((sound) => [sound.sampleId, sound]))
  const here = { seed: SEED, made: (sampleId: number) => library.get(sampleId) }
  const of = (sound: MadeSound, over: Partial<SampleRegion> = {}): SampleRegion => ({
    ...createSampleRegion({ sampleId: sound.sampleId, name: sound.name, url: madeSoundUrl(sound.sampleId), startSec: 0, sourceDurationSec: sound.durationSec }),
    id: 'g',
    ...over,
  })
  const asked = madeWayNotes(line)!

  it('lists the ways with two different passes on a generated sound\'s notes, read in the key it was generated in', () => {
    const offered = waysOffered(of(line), here)
    expect(offered.why).toBeNull()
    const listed = offered.families.flatMap((family) => family.ways)
    const expected = waysFor(asked.playing, { seed: SEED, key: D_FLAT }).filter(
      (id) => wayTakes(asked.playing, { way: id, seed: SEED, far: rowOf(id).far.default, key: D_FLAT }).takes >= 2,
    )
    expect(listed.map((way) => way.id).sort()).toEqual([...expected].sort())
    for (const way of listed) {
      expect(way.passes).toBe(wayTakes(asked.playing, { way: way.id, seed: SEED, far: way.far / 100, key: D_FLAT }).takes)
    }
  })

  it('sets a way on it: the count and the round the way gives in that key, and passes at urls that begin with the made sound\'s', () => {
    const { given, refused } = strokesGivenWay([of(line)], ['g'], { way: 'one-note-slips' }, here)
    expect(refused).toEqual([])
    const counted = wayTakes(asked.playing, { way: 'one-note-slips', seed: SEED, far: rowOf('one-note-slips').far.default, key: D_FLAT })
    expect(given[0].way).toEqual({ id: 'one-note-slips', seed: SEED, far: ownFar('one-note-slips'), order: 'in-turn', holds: 1, takes: counted.takes, round: [...counted.round] })
    const ids = wayAudioIds(given[0])!
    expect(ids.length).toBeGreaterThanOrEqual(counted.takes)
    for (const id of ids) {
      expect(wayTakeUrlOf(id)).toMatch(new RegExp(`^made:${line.sampleId}@one-note-slips@${SEED}@${ownFar('one-note-slips')}@\\d+$`))
      expect(strokeAudio(given[0], id)).toEqual({ url: wayTakeUrlOf(id), recipe: undefined })
    }
    // The same from a stroke that says no address: a made sound's is its number.
    expect(wayAudioIds({ ...given[0], url: '' })).toEqual(ids)
    // What it has to play now, and the cells of How far, are read from the same notes.
    expect(wayNow(given[0], here)).toEqual({ passes: counted.takes, why: null })
    expect(wayNow(given[0])).toBeNull()
    for (const cell of wayFarCells(given[0], here)) expect(WAY_FAR_STOPS).toContain(cell.far)
    expect(wayRecounted(given[0], here).stroke).toBe(given[0])
    // Another way, as the press gives it, is one of those listed for it.
    const next = strokesGivenWay(given, ['g'], { way: ANOTHER_WAY }, here).given[0].way!
    expect(next.id).not.toBe('one-note-slips')
    expect(waysOffered(of(line), here).families.flatMap((family) => family.ways.map((way) => way.id))).toContain(next.id)
  })

  it('counts the way anew on the notes the sound has now, and takes it off where fewer than two passes are left', () => {
    const { given } = strokesGivenWay([of(line)], ['g'], { way: 'one-note-slips' }, here)
    // The sound was generated again as a texture: one held note, and One note slips needs a phrase.
    const fewer = { seed: SEED, made: () => ({ ...texture, sampleId: line.sampleId }) }
    const counted = wayRecounted(given[0], fewer)
    expect(counted.stroke.way).toBeUndefined()
    plain(counted.off!)
    expect(strokesRecounted(given, given, fewer).off).toHaveLength(1)
    // With no word of the made sounds the stroke is left as it is: its notes are not here to be read.
    expect(wayRecounted(given[0]).stroke).toBe(given[0])
  })

  it('is lent a chord where it is one held note, in the key it was generated in', () => {
    const listed = waysListed(of(texture), here)
    expect(listed.lent).toBeGreaterThan(0)
    expect(listed.why).toBeNull()
    expect(waysOffered(of(texture), here).families.flatMap((family) => family.ways.map((way) => way.id))).toContain('staggered-entries')
    // A phrase has notes of its own to deal.
    expect(waysListed(of(line), here).lent).toBe(0)
  })

  it('has no way, and says why in a sentence, for a sound made by hand, one made from audio, one no way fits, and on a station without the made sounds', () => {
    const why = (sound: MadeSound, sounds = here) => {
      const offered = waysOffered(of(sound), sounds)
      expect(offered.families).toEqual([])
      const refused = strokesGivenWay([of(sound)], ['g'], { way: 'rising' }, sounds).refused
      expect(refused).toEqual([{ strokeId: 'g', name: sound.name, why: offered.why }])
      plain(offered.why!)
      expect(offered.why).toContain(`"${sound.name}"`)
      return offered.why!
    }
    expect(why(byHand)).toContain('made by hand')
    expect(why(fromAudio)).toContain("another sound's audio")
    // A sound that is not among the made sounds here: nothing of it can be read.
    expect(why({ ...line, sampleId: MADE_SAMPLE_ID_BASE + 9, name: 'Gone' })).toContain('no longer among the made sounds')
    // A remote station keeps no made sounds: the sentence says where the way is set.
    expect(why(line, { seed: SEED })).toContain('main station')
    // A generated sound no way fits: one note held at the top of the keyboard, with no note above it to be lent.
    const high: MadeSound = { ...texture, sampleId: MADE_SAMPLE_ID_BASE + 4, name: 'High', notes: texture.notes.slice(0, 1).map((note) => ({ ...note, note: 96 })) }
    const withHigh = { seed: SEED, made: (sampleId: number) => (sampleId === high.sampleId ? high : library.get(sampleId)) }
    const none = waysOffered(of(high), withHigh)
    expect(none).toEqual({ families: [], why: `No way can play "${high.name}". The list says what each way needs.` })
    expect(waysListed(of(high), withHigh).lent).toBe(0)
    // A stroke that was given a way while its sound was generated keeps the word: asked what it has to play now, a
    // sound kept here that has no notes for a way any longer says so, and where the sound is not here nothing is said.
    const word = strokesGivenWay([of(line)], ['g'], { way: 'one-note-slips' }, here).given[0].way!
    for (const sound of [byHand, fromAudio]) {
      const now = wayNow(of(sound, { way: word }), here)!
      expect(now.passes).toBe(0)
      expect(now.why).toBe(`${why(sound)} It plays as it does without the way.`)
      plain(now.why!)
    }
    expect(wayNow(of(line, { sampleId: MADE_SAMPLE_ID_BASE + 9, name: 'Gone', way: word }), here)).toBeNull()
    expect(wayNow(of(byHand, { way: word }), { seed: SEED })).toBeNull()
    expect(wayNow(of(byHand), here)).toBeNull()
    // The four sentences are four.
    expect(new Set([why(byHand), why(fromAudio), why(line, { seed: SEED }), none.why]).size).toBe(4)
  })
})

describe('the passes a station keeps for its strokes', () => {
  const given = (stroke: SampleRegion, way: string) => strokesGivenWay([stroke], [stroke.id], { way }, { seed: SEED }).given[0]

  it('are let go where no stroke names them: each way set in turn leaves only its own passes named', () => {
    const held = new Set<number>()
    let now = laid(phrase)
    const history: SampleRegion[] = [now]
    for (const way of listedOn(laid(phrase))) {
      now = given(now, way)
      history.push(now)
      const mine = wayAudioIds(now)!
      for (const id of mine) held.add(id)
      // What is let go is every pass kept so far that is not this way's.
      const gone = wayPassesUnnamed([now], held)
      expect([...gone].sort()).toEqual([...held].filter((id) => !mine.includes(id)).sort())
      for (const id of gone) held.delete(id)
      expect([...held].sort()).toEqual([...new Set(mine)].sort())
    }
    // An undo back to an earlier way names that way's passes again, and no other.
    const earlier = history[1]
    expect(wayPassesUnnamed([earlier], held).sort()).toEqual([...held].sort())
    expect(wayAudioIds(earlier)!.every((id) => !held.has(id))).toBe(true)
    // With no way nothing is named: every pass kept may go.
    expect(wayPassesUnnamed([history[0]], held).sort()).toEqual([...held].sort())
  })

  it('are kept while any stroke names them, and are never the sound, a variant or a chord of it', () => {
    const a = given(laid(phrase), first)
    const b = given(laid(phrase, { id: 'b' }), second)
    const held = new Set([...wayAudioIds(a)!, ...wayAudioIds(b)!, phrase.id, variantOnChord(phrase.id, undefined, 2)])
    expect(wayPassesUnnamed([a, b], held)).toEqual([])
    // With `b` gone, the passes it alone played go; what `a` plays, and audio that is no pass of a way, stays.
    const gone = wayPassesUnnamed([a], held)
    expect(gone.sort()).toEqual([...new Set(wayAudioIds(b)!)].filter((id) => !wayAudioIds(a)!.includes(id)).sort())
    expect(gone).not.toContain(phrase.id)
    expect(gone).not.toContain(variantOnChord(phrase.id, undefined, 2))
    // A stroke that shares the passes holds them as well as the first did.
    expect(wayPassesUnnamed([{ ...b, id: 'c' }], new Set(wayAudioIds(b)!))).toEqual([])
  })
})

describe('a way asked of the main station', () => {
  it('is said as the tool that sets a way reads it, with only what was asked', () => {
    expect(wayAskArgs('s', { way: first })).toEqual({ strokeIds: ['s'], way: first })
    expect(wayAskArgs('s', { way: null })).toEqual({ strokeIds: ['s'], way: NO_WAY })
    expect(wayAskArgs('s', { way: ANOTHER_WAY })).toEqual({ strokeIds: ['s'], way: ANOTHER_WAY })
    // How far goes as the tool takes it, 0 to 1; the rest as they are.
    expect(wayAskArgs('s', { far: 75 })).toEqual({ strokeIds: ['s'], far: 0.75 })
    expect(wayAskArgs('s', { order: 'dealt', holds: 4 })).toEqual({ strokeIds: ['s'], order: 'dealt', holds: 4 })
    expect(wayAskArgs('s', { way: second, far: 25, order: 'grows', holds: 2, seed: 11 })).toEqual({
      strokeIds: ['s'],
      way: second,
      far: 0.25,
      order: 'grows',
      holds: 2,
      seed: 11,
    })
    // Kept inside what a way takes.
    expect(wayAskArgs('s', { far: 140, holds: 0 })).toEqual({ strokeIds: ['s'], far: 1, holds: 1 })
  })

  it('has its reason read from the answer where the stroke was left as it was, and none where it was not', () => {
    const answer = { strokes: [{ strokeId: 'a' }], unchanged: [{ strokeId: 'b', why: 'It is audio.' }, { strokeId: 'c' }] }
    expect(wayAnswerWhy(answer, 'b')).toBe('It is audio.')
    expect(wayAnswerWhy(answer, 'a')).toBeNull()
    // A stroke listed with no reason, an answer with no list, and a press that did not happen say nothing.
    expect(wayAnswerWhy(answer, 'c')).toBeNull()
    expect(wayAnswerWhy({ strokes: [] }, 'b')).toBeNull()
    expect(wayAnswerWhy({ unchanged: 'no' }, 'b')).toBeNull()
    expect(wayAnswerWhy(undefined, 'b')).toBeNull()
    expect(wayAnswerWhy(null, 'b')).toBeNull()
  })
})

describe('what the menu shows of a stroke\'s way', () => {
  it('is every way listed, the ones it can be given, what its own way has to play now, and the cells of How far, read together', () => {
    const plain = laid(phrase)
    expect(wayShown(plain, { seed: SEED })).toEqual({ all: waysListed(plain, { seed: SEED }), offered: waysOffered(plain, { seed: SEED }), now: null, far: [] })
    const [on] = strokesGivenWay([plain], ['a'], { way: first }, { seed: SEED }).given
    const shown = wayShown(on, { seed: SEED })
    expect(shown.offered).toEqual(waysOffered(on, { seed: SEED }))
    expect(shown.all).toEqual(waysListed(on, { seed: SEED }))
    expect(shown.now).toEqual(wayNow(on, { seed: SEED }))
    expect(shown.now).toEqual({ passes: on.way!.takes, why: null })
    expect(shown.far).toEqual(wayFarCells(on, { seed: SEED }))
    // A stroke of audio has a sentence and nothing else.
    expect(wayShown(rain(), { seed: SEED })).toEqual({ all: waysListed(rain(), { seed: SEED }), offered: waysOffered(rain(), { seed: SEED }), now: null, far: [] })
  })
})
