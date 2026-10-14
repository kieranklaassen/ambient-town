import { describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES, NO_VARY, isVariantSampleId, variantSampleId } from '@/audio/factory-sounds'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import type { SoundLook } from '@/audio/sound-look'
import { takeName, takeSampleId, takeUrl } from '@/audio/takes'
import { isWayTakeSampleId } from '@/audio/way-takes'

import { Arrangement } from './arrangement'
import { HAND_KINDS, emptyHand, type HandState } from './focus-hand'
import {
  dealtAgain,
  plainStroke,
  remoteHandSounds,
  remoteLists,
  remoteMayPaint,
  remoteOffer,
  remoteSoundEntries,
  slotsToDealAgain,
} from './remote-sounds'
import type { FactorySampleItem } from './sample-browser'
import type { SampleItem } from './sample-library'
import { strokeAudioIds } from './stroke-chords'
import { keepVary, storedVary, variantToLay } from './stroke-variants'
import { strokesGivenWay, waysOffered } from './stroke-ways'
import { createSampleRegion } from './timeline-model'

// This page's own lists, as the browser shows them while the station plays.

/** A sound of the bank. There is one of each kind the hand holds, and a second pad. */
function bank(number: number, name: string, kind: FactorySampleItem['kind']): FactorySampleItem {
  return { id: 1_000_000_000 + number, name, url: `factory:bank-${number}`, kind, durationSec: 8, description: `${name}, from the bank.` }
}
const LOW_DRONE = bank(1, 'Low drone', 'drone')
const SLOW_PAD = bank(2, 'Slow pad', 'pad')
const WIND = bank(3, 'Wind', 'texture')
const BOWL = bank(4, 'Bowl', 'oneshot')
const PHRASE = bank(5, 'Phrase', 'melodic')
const WIDE_PAD = bank(6, 'Wide pad', 'pad')
const BANK = [LOW_DRONE, SLOW_PAD, WIND, BOWL, PHRASE, WIDE_PAD]

/** A sound of the pack the main station has, and one of a pack it has not. */
const TIN_BELL: FactorySampleItem = { ...bank(501, 'Tin bell', 'oneshot'), pack: 'tin' }
const FELT_KEYS: FactorySampleItem = { ...bank(601, 'Felt keys', 'melodic'), pack: 'felt' }
const FACTORY = [...BANK, TIN_BELL, FELT_KEYS]

/** The account's Library, as this page lists it. */
const RAIN: SampleItem = { id: 42, name: 'Rain', url: '/samples/42/rain.wav' }
const SEA: SampleItem = { id: 43, name: 'Sea', url: '/samples/43/sea.wav' }

// The numbers a browser gives out by itself: the first made sound, the first take and the first local file of
// any browser go by these.
const MADE = MADE_SAMPLE_ID_BASE + 1
const TAKE = takeSampleId(1)
const LOCAL = -1
/** A variant of the bank's first sound, as a stroke laid with Vary above 0 plays one. */
const [RECIPE] = FACTORY_SAMPLES
const VARIANT = variantSampleId(RECIPE.sound, 3, { ...NO_VARY, touch: 50 })

/** What this station made itself, under the number the main station gave another sound. */
const OWN_MADE: FactorySampleItem = { id: MADE, name: 'Warm pad', url: madeSoundUrl(MADE), kind: 'pad', durationSec: 8, description: 'Made here.' }

/** A piece with nothing in it. */
const emptyPiece = () => new Arrangement().score.sources

/**
 * The main station's piece: its made sound, its take and a file of its local
 * folder, each under the first number of its kind, and a stroke of the bank's
 * first sound on a variant.
 */
function mainPiece() {
  const arrangement = new Arrangement()
  arrangement.ensureSound({ sampleId: MADE, name: 'Glass bell', url: madeSoundUrl(MADE), colour: 3, durationSec: 3.2 })
  arrangement.ensureSound({ sampleId: TAKE, name: takeName(TAKE), url: takeUrl(TAKE), colour: 5, durationSec: 12 })
  arrangement.ensureSound({ sampleId: LOCAL, name: 'creek.wav', url: 'blob:creek', colour: 2 })
  const stroke = createSampleRegion({ sampleId: RECIPE.id, name: RECIPE.name, url: RECIPE.url, startSec: 0, sourceDurationSec: RECIPE.sound.durationSec })
  arrangement.commit([{ ...stroke, variant: VARIANT }], 'Paint stroke')
  return arrangement.score.sources
}

/** A main station that has the tin pack and the Library. */
const MAIN = { packs: ['tin'], library: true }

function look(kind: FactorySampleItem['kind'], durationSec: number): SoundLook {
  return {
    peaks: { min: Float32Array.of(-0.5, -0.25), max: Float32Array.of(0.5, 0.25) },
    analysis: { kind, onsetsSec: [0], tempo: null, loop: false },
    durationSec,
  }
}

describe('what a remote may paint', () => {
  const offer = remoteOffer({ sources: mainPiece(), main: MAIN, factory: FACTORY, library: [RAIN] })
  const bare = remoteOffer({ sources: emptyPiece(), main: MAIN, factory: FACTORY, library: [RAIN] })

  it('offers the bank, the packs the main station has and the Library it can play', () => {
    // Whether the piece has them or not.
    for (const either of [offer, bare]) {
      expect(remoteMayPaint(either, SLOW_PAD.id)).toEqual({ ok: true })
      expect(remoteMayPaint(either, TIN_BELL.id)).toEqual({ ok: true })
      expect(remoteMayPaint(either, RAIN.id)).toEqual({ ok: true })
    }
  })

  it('offers a made sound, a take, a local file and a variant only when the piece has them', () => {
    expect(isVariantSampleId(VARIANT)).toBe(true)
    for (const id of [MADE, TAKE, LOCAL, VARIANT]) expect(remoteMayPaint(offer, id)).toEqual({ ok: true })

    expect(remoteMayPaint(bare, MADE)).toEqual({ ok: false, why: 'made' })
    expect(remoteMayPaint(bare, TAKE)).toEqual({ ok: false, why: 'take' })
    expect(remoteMayPaint(bare, LOCAL)).toEqual({ ok: false, why: 'local' })
    expect(remoteMayPaint(bare, VARIANT)).toEqual({ ok: false, why: 'variant' })
    // Another of this station's own, beside the ones the piece has.
    expect(remoteMayPaint(offer, MADE + 1)).toEqual({ ok: false, why: 'made' })
    expect(remoteMayPaint(offer, takeSampleId(2))).toEqual({ ok: false, why: 'take' })
    expect(remoteMayPaint(offer, -2)).toEqual({ ok: false, why: 'local' })
  })

  it('never offers a pass of the way a stroke is played, though the piece has its audio', () => {
    // A sound of the bank that has a way to be played, and a stroke of it played the first it lists.
    const laid = (sample: (typeof FACTORY_SAMPLES)[number]) => ({
      ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0, sourceDurationSec: sample.sound.durationSec }),
      id: 'way',
    })
    const listed = (sample: (typeof FACTORY_SAMPLES)[number]) => waysOffered(laid(sample), { seed: 7 }).families.flatMap((family) => family.ways)
    const sample = FACTORY_SAMPLES.find((each) => listed(each).length > 0)!
    const { given } = strokesGivenWay([laid(sample)], ['way'], { way: listed(sample)[0].id }, { seed: 7 })
    const arrangement = new Arrangement()
    arrangement.commit(given, 'Paint stroke')
    const passes = strokeAudioIds(given[0])
    expect(passes.length).toBeGreaterThan(1)
    expect(passes.every(isWayTakeSampleId)).toBe(true)
    const withWay = remoteOffer({ sources: arrangement.score.sources, main: MAIN, factory: FACTORY, library: [RAIN] })
    // The piece has a source for each pass: that is audio a stroke plays, not a sound of the piece.
    for (const pass of passes) {
      expect(withWay.piece.has(pass)).toBe(true)
      expect(remoteMayPaint(withWay, pass)).toEqual({ ok: false, why: 'pass' })
      expect(remoteMayPaint(bare, pass)).toEqual({ ok: false, why: 'pass' })
    }
    const lists = remoteLists(withWay, new Map())
    const listedIds = [...lists.factory, ...lists.made, ...lists.library, ...lists.local, ...lists.takes].map((sound) => sound.id)
    for (const pass of passes) expect(listedIds).not.toContain(pass)
  })

  it('refuses a sound of a pack the main station has not, and says so', () => {
    expect(remoteMayPaint(offer, FELT_KEYS.id)).toEqual({ ok: false, why: 'pack' })
    expect(remoteMayPaint(remoteOffer({ sources: emptyPiece(), main: { packs: ['tin', 'felt'], library: true }, factory: FACTORY, library: [] }), FELT_KEYS.id)).toEqual({ ok: true })
  })

  it('offers no Library sound the piece has not when the main station lists no Library', () => {
    const arrangement = new Arrangement()
    arrangement.ensureSound({ sampleId: SEA.id, name: SEA.name, url: SEA.url, colour: 1 })
    const noLibrary = remoteOffer({ sources: arrangement.score.sources, main: { packs: ['tin'], library: false }, factory: FACTORY, library: [RAIN, SEA] })
    expect(remoteMayPaint(noLibrary, RAIN.id)).toEqual({ ok: false, why: 'library' })
    expect(remoteMayPaint(noLibrary, SEA.id)).toEqual({ ok: true })
    expect(remoteLists(noLibrary, new Map()).library).toEqual([SEA])
  })

  it("refuses what the station held while it played when that is its own, whatever the piece has under the number", () => {
    // The brush picked before control mode was entered is the pad made here; the piece's sound under that number is the main station's bell.
    expect(remoteMayPaint(offer, OWN_MADE.id, 'own')).toEqual({ ok: false, why: 'made' })
    expect(remoteMayPaint(offer, TAKE, 'own')).toEqual({ ok: false, why: 'take' })
    expect(remoteMayPaint(offer, LOCAL, 'own')).toEqual({ ok: false, why: 'local' })
    // A factory sound and a sample of the Library go by the same number on every station.
    expect(remoteMayPaint(offer, SLOW_PAD.id, 'own')).toEqual({ ok: true })
    expect(remoteMayPaint(offer, RAIN.id, 'own')).toEqual({ ok: true })
    expect(remoteMayPaint(offer, FELT_KEYS.id, 'own')).toEqual({ ok: false, why: 'pack' })
  })

  it('offers the bank and the piece alone while no main station is listed', () => {
    const alone = remoteOffer({ sources: mainPiece(), main: null, factory: FACTORY, library: [RAIN] })
    expect(remoteMayPaint(alone, SLOW_PAD.id)).toEqual({ ok: true })
    expect(remoteMayPaint(alone, MADE)).toEqual({ ok: true })
    expect(remoteMayPaint(alone, TIN_BELL.id)).toEqual({ ok: false, why: 'pack' })
    expect(remoteMayPaint(alone, RAIN.id)).toEqual({ ok: false, why: 'library' })
  })

  it('refuses a number no sound this station lists goes by', () => {
    // A factory sound of a pack that has not arrived here: which pack it is of cannot be told.
    expect(remoteMayPaint(offer, 1_000_000_999)).toEqual({ ok: false, why: 'unknown' })
  })
})

describe('what a remote lists', () => {
  const offer = remoteOffer({ sources: mainPiece(), main: MAIN, factory: FACTORY, library: [RAIN] })

  it("lists the piece's made sound under Made, by the piece's name and look, where this station made another under that number", () => {
    const bell = look('oneshot', 3.2)
    const lists = remoteLists(offer, new Map([[MADE, bell]]))
    expect(lists.made).toEqual([
      { id: MADE, name: 'Glass bell', url: madeSoundUrl(MADE), colour: 3, kind: 'oneshot', durationSec: 3.2, description: '', look: bell },
    ])
    expect(lists.made[0].look?.peaks).toBe(bell.peaks)
    // This station's own made sound is nowhere a remote lists from: not in the tab, the hand's deal or Find.
    const names = [...lists.made, ...remoteHandSounds(lists), ...remoteSoundEntries(lists)].map((sound) => sound.name)
    expect(names).toContain('Glass bell')
    expect(names).not.toContain(OWN_MADE.name)
  })

  it('lists a sound of the piece before its look has arrived, with what the piece says of it', () => {
    const lists = remoteLists(offer, new Map())
    expect(lists.made).toEqual([{ id: MADE, name: 'Glass bell', url: madeSoundUrl(MADE), colour: 3, durationSec: 3.2, description: '', look: null }])
    expect(lists.takes).toEqual([{ id: TAKE, name: 'Take 1', url: takeUrl(TAKE), colour: 5, durationSec: 12, description: '', look: null }])
    // A local file has no address that means anything on another station, and no length until the main station has read it.
    expect(lists.local).toEqual([{ id: LOCAL, name: 'creek.wav', url: '', colour: 2, description: '', look: null }])
  })

  it('takes the length of a sound from its look once that has arrived', () => {
    const creek = look('texture', 41.5)
    expect(remoteLists(offer, new Map([[LOCAL, creek]])).local).toEqual([
      { id: LOCAL, name: 'creek.wav', url: '', colour: 2, kind: 'texture', durationSec: 41.5, description: '', look: creek },
    ])
  })

  it('lists none under Made, Local and Takes for a piece that has none', () => {
    const lists = remoteLists(remoteOffer({ sources: emptyPiece(), main: MAIN, factory: FACTORY, library: [RAIN] }), new Map([[MADE, look('pad', 8)]]))
    expect(lists.made).toEqual([])
    expect(lists.local).toEqual([])
    expect(lists.takes).toEqual([])
  })

  it('lists this page’s own factory and Library sounds that are offered, as the page lists them', () => {
    const lists = remoteLists(offer, new Map())
    expect(lists.factory).toEqual([...BANK, TIN_BELL])
    expect(lists.factory[0]).toBe(LOW_DRONE)
    expect(lists.library).toEqual([RAIN])
  })

  it("lists a Library sound of the piece that this page does not list, as the piece has it", () => {
    const arrangement = new Arrangement()
    arrangement.ensureSound({ sampleId: SEA.id, name: SEA.name, url: SEA.url, colour: 4, durationSec: 20 })
    // The Mac app lists no Library of its own.
    const lists = remoteLists(remoteOffer({ sources: arrangement.score.sources, main: MAIN, factory: FACTORY, library: [] }), new Map())
    expect(lists.library).toEqual([{ id: SEA.id, name: 'Sea', url: SEA.url, colour: 4, durationSec: 20, description: '', look: null }])
  })

  it('gives Find every sound a remote lists, each with where it comes from', () => {
    const entries = remoteSoundEntries(remoteLists(offer, new Map([[MADE, look('oneshot', 3.2)]])))
    expect(entries.map((entry) => [entry.id, entry.source])).toEqual([
      ...BANK.map((sound) => [sound.id, 'factory']),
      [TIN_BELL.id, 'factory'],
      [MADE, 'made'],
      [RAIN.id, 'library'],
      [LOCAL, 'local'],
      [TAKE, 'take'],
    ])
    expect(entries.find((entry) => entry.id === TIN_BELL.id)).toEqual({ ...TIN_BELL, source: 'factory' })
    expect(entries.find((entry) => entry.id === MADE)).toEqual({ id: MADE, name: 'Glass bell', url: madeSoundUrl(MADE), source: 'made', kind: 'oneshot', durationSec: 3.2, description: '' })
  })

  it('deals the hand from the bank and from the made sounds of the piece whose kind is known', () => {
    const before = remoteHandSounds(remoteLists(offer, new Map()))
    const after = remoteHandSounds(remoteLists(offer, new Map([[MADE, look('oneshot', 3.2)]])))
    const kinds = (sounds: typeof before) => Object.fromEntries(sounds.map((sound) => [sound.id, sound.kind]))
    expect(kinds(before)).toEqual({
      ...Object.fromEntries(BANK.map((sound) => [sound.id, sound.kind])),
      // Never dealt, and kept in a slot they were put in: a pack's sound, a sample, a file, a take, and a made sound whose look has not come.
      [TIN_BELL.id]: null,
      [MADE]: null,
      [RAIN.id]: null,
      [LOCAL]: null,
      [TAKE]: null,
    })
    expect(kinds(after)[MADE]).toBe('oneshot')
    expect(after.find((sound) => sound.id === MADE)?.name).toBe('Glass bell')
  })
})

describe('a hand on a remote', () => {
  const offer = remoteOffer({ sources: mainPiece(), main: MAIN, factory: FACTORY, library: [RAIN] })
  const sounds = remoteHandSounds(remoteLists(offer, new Map([[MADE, look('oneshot', 3.2)]])))
  /** The hand as this station left it: one sound to a slot, in the order of the slots. */
  const hand = (ids: readonly (number | null)[]): HandState => ({ ...emptyHand(7), ids, dealt: ids })

  it("deals a slot that holds this station's own made sound a factory sound of its kind on entering control mode", () => {
    // The pad slot holds the pad made here. The piece has the main station's bell under the same number.
    const own = hand([LOW_DRONE.id, OWN_MADE.id, WIND.id, BOWL.id, PHRASE.id])
    const slots = slotsToDealAgain(own.ids, offer, 'own')
    expect(slots).toEqual([HAND_KINDS.indexOf('pad')])

    const dealt = dealtAgain(own, slots, sounds)
    expect([SLOW_PAD.id, WIDE_PAD.id]).toContain(dealt.ids[1])
    expect(sounds.find((sound) => sound.id === dealt.ids[1])?.kind).toBe('pad')
    expect(dealt.ids.filter((_, slot) => slot !== 1)).toEqual([LOW_DRONE.id, WIND.id, BOWL.id, PHRASE.id])
    // Its own hand is as it was, to be had back on leaving.
    expect(own.ids).toEqual([LOW_DRONE.id, OWN_MADE.id, WIND.id, BOWL.id, PHRASE.id])
  })

  it('deals again a slot whose sound the main station cannot play, and a take or a file of this station', () => {
    expect(slotsToDealAgain([TAKE, SLOW_PAD.id, LOCAL, TIN_BELL.id, FELT_KEYS.id], offer, 'own')).toEqual([0, 2, 4])
  })

  it('leaves a slot alone that was dealt the made sound of the piece since', () => {
    expect(slotsToDealAgain([LOW_DRONE.id, SLOW_PAD.id, WIND.id, MADE, null], offer, 'piece')).toEqual([])
    // One the piece has not is this station's own, however it came to be there.
    expect(slotsToDealAgain([LOW_DRONE.id, SLOW_PAD.id, WIND.id, MADE + 1, null], offer, 'piece')).toEqual([3])
  })
})

describe('a stroke laid on a remote', () => {
  it('carries no variant with Vary above 0', () => {
    const kept: Record<string, string> = {}
    const storage = { getItem: (key: string) => kept[key] ?? null, setItem: (key: string, value: string) => void (kept[key] = value) }
    keepVary(storage, { ...NO_VARY, touch: 50 })
    const arrangement = new Arrangement()
    const stroke = createSampleRegion({ sampleId: RECIPE.id, name: RECIPE.name, url: RECIPE.url, startSec: 0, sourceDurationSec: RECIPE.sound.durationSec })
    // Where the station plays, the stroke is laid on a variant of its sound.
    const variant = variantToLay(arrangement.strokes, RECIPE.id, arrangement.snapshot.seed, storedVary(storage))
    expect(variant).toBeDefined()

    arrangement.commit([plainStroke({ ...stroke, variant })], 'Paint stroke')

    expect(arrangement.strokes).toHaveLength(1)
    expect(arrangement.strokes[0].sampleId).toBe(RECIPE.id)
    expect(arrangement.strokes[0].variant).toBeUndefined()
    // The piece was given the sound and no variant of it.
    expect(arrangement.score.sources.map((source) => source.id)).toEqual([String(RECIPE.id)])
  })

  it('is the stroke it was given when that has no variant', () => {
    const stroke = createSampleRegion({ sampleId: RAIN.id, name: RAIN.name, url: RAIN.url, startSec: 0 })
    expect(plainStroke(stroke)).toBe(stroke)
  })
})
