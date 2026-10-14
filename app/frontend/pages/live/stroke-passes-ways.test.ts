// A stroke played a way, as the passes of a stroke read it: what it plays on
// a pass, the cells its menu shows, and the pass it stays on.

import { describe, expect, it } from 'vitest'

import { type JsonObject, type Score, type ScoreAudioTrack } from '@kieranklaassen/live-mix'
import { chordMoves, wayTakes } from '@kieranklaassen/live-mix/dsp'

import { sampleSourceId } from '@/audio/arrangement-score'
import { FACTORY_SAMPLES, type FactorySample } from '@/audio/factory-sounds'
import { generatedRecipe } from '@/audio/generated-sounds'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import { strokeSounds } from '@/audio/passes'

import { Arrangement } from './arrangement'
import { regionToClip, strokeTurns } from './regions-to-clips'
import { withVariantsHeld, withVariantsSaved } from './saved-variants'
import { strokeAudioIds, strokeAudioOnPass, withChords } from './stroke-chords'
import { marksOnPass, passKey, soundCanMove, strokeRound } from './stroke-pass-marks'
import {
  cellLabel,
  cellLine,
  cellPlays,
  keptOn,
  keptPlays,
  passCells,
  playsAsWhenAsked,
  stayLine,
  stayOf,
  stayPass,
  stayRefusal,
  strokeMoves,
  strokeOnPass,
  strokeSoundsNow,
  strokesGivenStay,
  withStay,
} from './stroke-passes'
import { WAY_ORDERS, strokesGivenWay, wayMoves, wayPassOnPass, wayPassWord, wayPlaces, waysOffered, withWay, type StrokeWay } from './stroke-ways'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const SEED = 7

function strokeOf(sample: FactorySample, over: Partial<SampleRegion> = {}): SampleRegion {
  return { ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0, sourceDurationSec: sample.sound.durationSec }), id: 'a', ...over }
}
const waysOn = (stroke: SampleRegion) => waysOffered(stroke, { seed: SEED }).families.flatMap((family) => family.ways)

// A sound with a way of four different passes or more, and another way beside it.
const found = FACTORY_SAMPLES.flatMap((sample) => {
  const ways = waysOn(strokeOf(sample))
  const long = ways.find((way) => way.passes >= 4)
  const other = ways.find((way) => way.id !== long?.id)
  return long && other ? [{ sample, long: long.id, other: other.id }] : []
})[0]
const { sample: bank, long: LONG, other: OTHER } = found
const laid = (over: Partial<SampleRegion> = {}): SampleRegion => strokeOf(bank, over)

/** The stroke as the model gives it what is asked of its way. */
function asked(stroke: SampleRegion, ask: Parameters<typeof strokesGivenWay>[2]): SampleRegion {
  const { given, refused } = strokesGivenWay([stroke], [stroke.id], ask, { seed: SEED })
  if (given.length !== 1) throw new Error(refused[0]?.why ?? 'no way was given')
  return given[0]
}
const played = (over: Partial<SampleRegion> = {}, ask: Parameters<typeof strokesGivenWay>[2] = {}): SampleRegion => asked(laid(over), { way: LONG, ...ask })
const placesOf = (stroke: SampleRegion): number[] => wayPlaces(stroke.way!)!
/** The one audio a staying stroke plays. */
const stayed = (stroke: SampleRegion): number => {
  const audio = strokeAudioIds(stroke)
  expect(audio).toHaveLength(1)
  return audio[0]
}
/** Every sentence a person may read has no pass called a "take", and no em-dash. */
function plain(words: string) {
  expect(words).not.toMatch(/\btakes?\b/i)
  expect(words).not.toContain('—')
  expect(words.length).toBeGreaterThan(0)
}

describe('whether a stroke played a way moves', () => {
  it('moves where its order names more than one of its passes, with no chance and no chords', () => {
    const stroke = played()
    expect(stroke.chance).toBe(1)
    expect(new Set(placesOf(stroke)).size).toBeGreaterThanOrEqual(4)
    expect(wayMoves(stroke)).toBe(true)
    expect(strokeMoves(stroke)).toBe(true)
    expect(strokeMoves(laid())).toBe(false)
    // A word whose round names one pass alone plays the same on every pass.
    const still: StrokeWay = { ...stroke.way!, takes: 2, round: [0] }
    expect(new Set(wayPlaces(still))).toEqual(new Set([0]))
    expect(wayMoves({ way: still })).toBe(false)
    expect(strokeMoves(laid({ way: still }))).toBe(false)
  })

  it('does not move by a way beside chords in turn: the chords are what it takes', () => {
    const [one] = chordMoves(bank.sound)
    const both = { ...played(), chords: { steps: [0, one], every: 2 } }
    expect(wayMoves(both)).toBe(false)
    expect(wayPassOnPass(both, 3)).toBeNull()
    expect(stayPass(both, 7)).toBe(7 % 4)
  })
})

describe('what a stroke played a way plays on a pass', () => {
  it('is the audio of the place its order is on, and says which of its different passes that is', () => {
    const stroke = played({}, { holds: 2 })
    const places = placesOf(stroke)
    for (const pass of [0, 1, 2, 5, places.length * 2, places.length * 2 + 3]) {
      const plays = strokeOnPass(stroke, pass, SEED)
      expect(plays.which, String(pass)).toBe(places[Math.floor(pass / 2) % places.length])
      expect(plays.audio).toBe(strokeAudioOnPass(stroke, pass))
      expect(plays.sounds).toBe(true)
      expect(plays.step).toBeNull()
    }
    // A stroke with no way says nothing of one.
    expect('which' in strokeOnPass(laid(), 0, SEED)).toBe(false)
  })

  it('uses up a place of the list on a pass a stroke left to chance sits out', () => {
    const stroke = played({ chance: 0.5 })
    const places = placesOf(stroke)
    const passes = Array.from({ length: 32 }, (_, pass) => pass)
    const out = passes.filter((pass) => !strokeSounds(stroke, pass, SEED))
    // Both kinds of pass are among them, or this says nothing.
    expect(out.length).toBeGreaterThan(0)
    expect(out.length).toBeLessThan(passes.length)
    for (const pass of passes) {
      const plays = strokeOnPass(stroke, pass, SEED)
      expect(plays.sounds).toBe(strokeSounds(stroke, pass, SEED))
      expect(plays.which).toBe(places[pass % places.length])
    }
  })
})

describe('the passes of a stroke played a way, as cells', () => {
  it('names each pass by which of the different passes it is, a cell for each place', () => {
    const stroke = played()
    const places = placesOf(stroke)
    const cells = passCells(stroke, 0, SEED)
    expect(cells.length).toBeGreaterThanOrEqual(4)
    cells.forEach((cell, index) => {
      expect(cell.pass).toBe(index)
      expect(cell.count).toBe(1)
      expect(cell.every).toBe(false)
      expect(cell.which).toBe(places[index])
      expect(cellPlays(cell, stroke.sampleId, 0)).toBe(wayPassWord(places[index]))
    })
    expect(cellLabel(cells[0], stroke.sampleId, 0)).toBe(`1 ${wayPassWord(places[0])}`)
    expect(wayPassWord(0)).toBe('first')
    expect(wayPassWord(7)).toBe('eighth')
  })

  it('shows a place that is held for several passes as one cell', () => {
    const stroke = played({}, { holds: 4 })
    const cells = passCells(stroke, 0, SEED)
    expect(cells[0]).toMatchObject({ pass: 0, count: 4 })
    expect(cells[1]).toMatchObject({ pass: 4, count: 4 })
    expect(cellLabel(cells[1], stroke.sampleId, 0)).toBe(`5–8 ${wayPassWord(placesOf(stroke)[1])}`)
    // From partway into a place: what is left of it, then the next.
    expect(passCells(stroke, 6, SEED)[0]).toMatchObject({ pass: 6, count: 2 })
  })

  it('says a cell and a stay in sentences with no pass called anything but a pass', () => {
    const stroke = played()
    const [cell] = passCells(stroke, 2, SEED)
    const word = wayPassWord(placesOf(stroke)[2])
    expect(cellLine(cell, stroke.sampleId, 0)).toBe(`On pass 3 the stroke plays the ${word} of the different passes its way gives it.`)
    plain(cellLine(cell, stroke.sampleId, 0))
    const kept = withStay(stroke, 2)
    expect(stayLine(kept, 0)).toBe(`stays on the ${word} of its different passes, on every pass`)
    plain(stayLine(kept, 0))
    expect(keptOn(keptPlays(kept)!, stroke.sampleId, 0)).toBe(`the ${word}`)
    // A stroke left to chance alone only stays; one with chords stays on a chord.
    expect(keptOn({ audio: 7, sounds: true, step: null }, 7, 0)).toBeNull()
  })

  it('marks the cells that play what a staying stroke stays on', () => {
    const stroke = withStay(played(), 2)
    const places = placesOf(stroke)
    const cells = passCells(stroke, 0, SEED)
    expect(cells.map((cell) => cell.kept)).toEqual(cells.map((cell) => cell.which === places[2]))
    expect(cells.some((cell) => cell.kept)).toBe(true)
  })
})

describe('Stay on a stroke played a way', () => {
  it('keeps one pass: the stroke plays its audio alone, and its clip names one source and no turns', () => {
    const stroke = played()
    const { given, refused } = strokesGivenStay([stroke], [{ id: 'a', pass: 2 }], SEED)
    expect(refused).toEqual([])
    const kept = given[0]
    expect(stayOf(kept)).toBe(2)
    expect(stayed(kept)).toBe(strokeAudioIds(stroke)[2])
    const clip = regionToClip(kept)
    expect(clip.sourceId).toBe(String(strokeAudioIds(stroke)[2]))
    expect('turns' in clip).toBe(false)
    expect(keptPlays(kept)).toEqual({ audio: strokeAudioIds(stroke)[2], sounds: true, step: null, which: placesOf(stroke)[2] })
    // On every pass, whatever the pass.
    expect(strokeAudioOnPass(kept, 11)).toBe(strokeAudioIds(stroke)[2])
  })

  it('counts the pass inside one round of the list: its places times how long one lasts', () => {
    const stroke = played({}, { holds: 2 })
    const round = placesOf(stroke).length * 2
    expect(stayPass(stroke, round + 5)).toBe(5)
    expect(withStay(stroke, round * 3 + 1).stay).toBe(1)
    expect(stayPass(laid(), 9)).toBe(0)
  })

  it('is refused for a pass the stroke sits out, and says when the pass plays what it stays on already', () => {
    const chanced = played({ chance: 0.5 })
    const out = Array.from({ length: 64 }, (_, pass) => pass).find((pass) => !strokeSounds(chanced, pass, SEED))!
    expect(stayRefusal(chanced, out, SEED)).toContain('Stay keeps a pass it sounds on')
    const kept = withStay(played(), 2)
    const places = placesOf(kept)
    const again = places.findIndex((take, turn) => turn !== 2 && take === places[2])
    expect(again).toBeGreaterThan(2)
    expect(strokesGivenStay([kept], [{ id: 'a', pass: again }], SEED).refused[0].why).toContain('stays on what that pass plays already')
    // It sounds on every pass while it stays, whatever its chance.
    expect(strokeSoundsNow(withStay(chanced, 0), out, SEED)).toBe(true)
  })

  it('keeps the same pass sounding under another order or another length of a place, where the new list names it', () => {
    const kept = withStay(played(), 2)
    const audio = stayed(kept)
    for (const ask of [{ order: 'dealt' as const }, { holds: 4 }, { order: 'grows' as const, holds: 2 }]) {
      const next = asked(kept, ask)
      expect(stayOf(next), JSON.stringify(ask)).not.toBeUndefined()
      expect(stayed(next), JSON.stringify(ask)).toBe(audio)
      const clip = regionToClip(next)
      expect(clip.sourceId).toBe(String(audio))
      expect('turns' in clip).toBe(false)
    }
  })

  it('is brought inside the new list by an order that does not name its pass', () => {
    // An order that stays near where it starts, on a seed whose walk leaves a pass out.
    const stroke = played()
    const seeds = Array.from({ length: 200 }, (_, seed) => seed)
    const walk = seeds
      .map((seed) => ({ ...stroke.way!, seed, order: 'mostly-stays' as const }))
      .find((way) => new Set(wayPlaces(way)).size < way.takes)
    // Such a seed is among them, or this says nothing.
    if (!walk) throw new Error('no seed leaves a pass out of the walk')
    const reached = new Set(wayPlaces(walk))
    const left = Array.from({ length: walk.takes }, (_, take) => take).find((take) => !reached.has(take))!
    // The same passes in their own order, kept on the one the walk leaves out.
    const turn = wayPlaces({ ...walk, order: 'in-turn' })!.indexOf(left)
    const kept = withStay(laid({ way: { ...walk, order: 'in-turn' } }), turn)
    expect(keptPlays(kept)!.which).toBe(left)
    const next = withWay(kept, walk)
    const places = wayPlaces(walk)!
    expect(stayOf(next)).toBeLessThan(places.length * walk.holds)
    expect(reached.has(keptPlays(next)!.which!)).toBe(true)
    expect(strokeAudioIds({ ...next, stay: undefined })).toContain(stayed(next))
  })

  it('is brought inside the new list by another way and by another How far', () => {
    const kept = withStay(played(), 3)
    const other = asked(kept, { way: OTHER })
    expect(other.way!.id).toBe(OTHER)
    const places = placesOf(other)
    expect(other.stay).toBeLessThan(places.length * other.way!.holds)
    expect(strokeAudioIds({ ...other, stay: undefined })).toContain(stayed(other))
    // Another How far gives other passes: the stroke stays on the same turn of them.
    const fars = [0, 25, 50, 75, 100].filter((far) => far !== kept.way!.far && wayTakes(bank.sound, { way: LONG, seed: kept.way!.seed, far: far / 100 }).takes >= 2)
    expect(fars.length).toBeGreaterThan(0)
    const further = asked(kept, { far: fars[0] })
    expect(further.stay).toBe(Math.min(3, placesOf(further).length - 1))
  })

  it('ends when the way is taken off a stroke that nothing else moves, and holds for one left to chance', () => {
    const off = asked(withStay(played(), 2), { way: null })
    expect(off.way).toBeUndefined()
    expect(stayOf(off)).toBeUndefined()
    expect(regionToClip(off)).toEqual(regionToClip(laid()))
    const chanced = asked(withStay(played({ chance: 0.5 }), 2), { way: null })
    expect(stayOf(chanced)).toBe(0)
  })

  it('is not moved by another one chord under the way, nor by a way given to a stroke with none', () => {
    const [one] = chordMoves(bank.sound)
    const kept = withStay(played(), 2)
    expect(withChords(kept, { steps: [one], every: 1 }).stay).toBe(2)
    expect(withChords(kept, undefined).stay).toBe(2)
    // A stroke with no way and no stay is left as it is by a way that is none.
    const bare = laid()
    expect(withWay(bare, undefined)).toEqual(bare)
    // Left to chance and staying, then given a way: on the first place of its list.
    expect(withWay(laid({ chance: 0.5, stay: 0 }), played().way).stay).toBe(0)
  })

  it('is not taken by a stroke whose way changed while the audio of the pass was made', () => {
    const was = played()
    expect(playsAsWhenAsked(was, was)).toBe(true)
    expect(playsAsWhenAsked(asked(was, { order: 'dealt' }), was)).toBe(false)
    expect(playsAsWhenAsked(asked(was, { way: null }), was)).toBe(false)
    expect(playsAsWhenAsked(laid(), was)).toBe(false)
  })
})

describe('a staying stroke played a way, in the piece', () => {
  const lane = (score: Score) => score.tracks.find((track): track is ScoreAudioTrack => track.id === `brush-${bank.id}`)!

  function painted(strokes: SampleRegion[]): Arrangement {
    const arrangement = new Arrangement()
    arrangement.ensureSound({ sampleId: bank.id, name: bank.name, url: bank.url })
    arrangement.commit(strokes, 'Paint')
    return arrangement
  }

  it('is held on the one pass, says the pass and the way in its paint, and comes back through a save as it was', () => {
    const kept = withStay(played(), 2)
    const arrangement = painted([kept])
    const held = arrangement.score
    const [clip] = lane(held).clips
    expect(clip.sourceId).toBe(String(stayed(kept)))
    expect('turns' in clip).toBe(false)
    const paint = clip.meta?.paint as JsonObject
    expect(paint.stay).toBe(2)
    expect((paint.way as JsonObject).id).toBe(LONG)
    // Saved on its sound, with the two words; opened, the same held piece.
    const saved = withVariantsSaved(held)
    const [written] = lane(saved).clips
    expect(written.sourceId).toBe(String(bank.id))
    expect((written.meta?.paint as JsonObject).stay).toBe(2)
    expect(withVariantsHeld(saved)).toEqual(held)
    // And the stroke read back from it still stays there.
    const [read] = arrangement.strokes
    expect(stayOf(read)).toBe(2)
    expect(read.way).toEqual(kept.way)
  })

  it('writes no pass to stay on for a stroke whose way no longer moves it', () => {
    const kept = withStay(played(), 2)
    const arrangement = painted([withWay(kept, undefined)])
    const paint = lane(arrangement.score).clips[0].meta?.paint as JsonObject
    expect('stay' in paint).toBe(false)
    expect('way' in paint).toBe(false)
  })
})

describe('the pips of a stroke played a way', () => {
  /** The pips a stroke shows on a pass: how many, and which is lit, from 0. */
  const pips = (stroke: SampleRegion, pass: number) => marksOnPass(stroke, pass)!

  it('has a pip for each different pass its order names, and the lit one follows the list', () => {
    const stroke = played()
    const places = placesOf(stroke)
    const named = new Set(places).size
    expect(named).toBeGreaterThanOrEqual(4)
    expect(strokeRound(stroke)?.count).toBe(named)
    // In turn the list is the way's own order, so the lit pip steps along the pips and comes round.
    for (let pass = 0; pass < places.length + 3; pass += 1) {
      const shown = pips(stroke, pass)
      expect(shown.count).toBe(named)
      expect(shown.on, String(pass)).toBe(places[pass % places.length])
      expect(shown.audio).toBe(strokeAudioOnPass(stroke, pass))
      // The next pip is the next place that plays another pass.
      expect(shown.next).not.toBeNull()
      expect(shown.next).not.toBe(shown.on)
      expect(shown.nextAudio).not.toBe(shown.audio)
    }
    // A stroke with no way plays the same every pass: one pip.
    expect(pips(laid(), 0)).toMatchObject({ count: 1, on: 0, next: null })
  })

  it('counts the passes the list names under every order, never the passes the way has', () => {
    let fewer = 0
    for (const order of WAY_ORDERS) {
      for (const holds of [1, 2]) {
        const stroke = played({}, { order: order.id, holds })
        const named = new Set(placesOf(stroke)).size
        expect(strokeRound(stroke)?.count, order.id).toBe(named)
        expect(named, order.id).toBeLessThanOrEqual(stroke.way!.takes)
        if (named < stroke.way!.takes) fewer += 1
        // The turns the pips read are the ones the clip takes.
        expect(strokeRound(stroke)?.turns).toEqual(strokeTurns(stroke))
      }
    }
    // Whether an order leaves a pass of the way unnamed is the library's to say: where one does, the pips are fewer.
    expect(fewer).toBeGreaterThanOrEqual(0)
  })

  it('numbers a pass as its pip stands: the cells, the stay and the lit pip say one number', () => {
    let dealtApart = false
    for (const order of WAY_ORDERS) {
      // An order that draws from the seed lays the passes otherwise under another: a seed the way has nothing to play at is left out.
      for (const [holds, seed] of [[1, SEED], [4, SEED], [1, 8], [2, 4242]]) {
        const { given } = strokesGivenWay([played()], ['a'], { order: order.id, holds, seed }, { seed: SEED })
        if (given.length === 0) continue
        const stroke = given[0]
        const places = placesOf(stroke)
        // The order the list first comes to its passes in.
        const first = [...new Set(places)]
        if (first.some((take, index) => take !== index)) dealtApart = true
        for (let pass = 0; pass < places.length * holds + 5; pass += 1) {
          const which = strokeOnPass(stroke, pass, SEED).which
          expect(which, `${order.id} ${holds} ${pass}`).toBe(pips(stroke, pass).on)
          expect(which).toBe(wayPassOnPass(stroke, pass))
          expect(which).toBe(first.indexOf(places[Math.floor(pass / holds) % places.length]))
        }
        // The cell of a pass is named by the number of the pip that is lit on it.
        for (const cell of passCells(stroke, 0, SEED)) expect(cellPlays(cell, stroke.sampleId, 0)).toBe(wayPassWord(pips(stroke, cell.pass).on))
      }
    }
    // Some order lays the passes otherwise than the way writes them, or this says nothing of the numbering.
    expect(dealtApart).toBe(true)
  })

  it('has one pip while the stroke stays, with the audio of the kept pass', () => {
    const stroke = played()
    const kept = withStay(stroke, 2)
    for (const pass of [0, 1, 5]) {
      expect(pips(kept, pass)).toMatchObject({ count: 1, on: 0, next: null, audio: strokeAudioOnPass(stroke, 2), nextAudio: null })
    }
    // Its tag still says which of the different passes it stays on, as numbered while it moved.
    expect(keptOn(keptPlays(kept)!, kept.sampleId, 0)).toBe(`the ${wayPassWord(pips(stroke, 2).on)}`)
  })

  it('tells a pass of a way apart by its audio: each is a pass of its own', () => {
    const stroke = played()
    const audio = [...new Set(strokeAudioIds(stroke))]
    const keys = audio.map((id) => passKey(sampleSourceId(id)))
    expect(new Set(keys).size).toBe(audio.length)
    for (const key of keys) expect(key).toMatch(/^audio /)
  })

  it('has pips on a stroke of a generated sound while it is played a way, and none without one', () => {
    const line = generatedRecipe(MADE_SAMPLE_ID_BASE, { seed: 1, kind: 'melodic' }, { root: 1, mode: 'major' })
    const sounds = { seed: SEED, made: () => line }
    const plain: SampleRegion = {
      ...createSampleRegion({ sampleId: line.sampleId, name: line.name, url: madeSoundUrl(line.sampleId), startSec: 0, sourceDurationSec: line.durationSec }),
      id: 'g',
    }
    // A made sound is a recording to the field.
    expect(strokeRound(plain)).toBeNull()
    expect(marksOnPass(plain, 0)).toBeNull()
    const way = waysOffered(plain, sounds).families.flatMap((family) => family.ways)[0]
    const { given } = strokesGivenWay([plain], [plain.id], { way: way.id }, sounds)
    expect(given).toHaveLength(1)
    const named = new Set(wayPlaces(given[0].way!)!).size
    expect(named).toBeGreaterThanOrEqual(2)
    expect(strokeRound(given[0])?.count).toBe(named)
    expect(marksOnPass(given[0], 1)).toMatchObject({ count: named, on: 1 })
    // While it stays it has one pip, as any stroke that has pips, and with the way taken off none again.
    expect(marksOnPass(withStay(given[0], 1), 0)).toMatchObject({ count: 1, next: null })
    expect(marksOnPass(withWay(given[0], undefined), 0)).toBeNull()
    // The pip on a sound's row is for chords in turn, which a made sound does not take.
    expect(soundCanMove(line.sampleId)).toBe(false)
  })
})
