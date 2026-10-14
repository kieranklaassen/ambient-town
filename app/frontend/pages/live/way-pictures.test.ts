// A way drawn: the pictures of its passes, on a stroke's notes and on the notes written for the list.

import { describe, expect, it } from 'vitest'

import { WAYS } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES, type FactorySample } from '@/audio/factory-sounds'

import { strokesGivenWay, waysListed, waysOffered, wayPassesPlayed } from './stroke-ways'
import { createSampleRegion, type SampleRegion } from './timeline-model'
import { LISTED_PASSES, passPictures, strokeListPictures, strokeWayPictures, wayExamplePictures, waysWithoutExample } from './way-pictures'

const SEED = 7

function strokeOf(sample: FactorySample): SampleRegion {
  return { ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0, sourceDurationSec: sample.sound.durationSec }), id: 'a' }
}

describe('the picture of a way in the list', () => {
  it('is drawn for every way of the table, two passes at the least and four at the most', () => {
    expect(waysWithoutExample()).toEqual([])
    for (const way of WAYS) {
      const drawn = wayExamplePictures(way.id)
      expect(drawn.length, way.id).toBeGreaterThanOrEqual(2)
      expect(drawn.length, way.id).toBeLessThanOrEqual(LISTED_PASSES)
    }
  })

  it('shows passes that differ from one another', () => {
    for (const way of WAYS) {
      const drawn = wayExamplePictures(way.id).map((pass) => JSON.stringify(pass.marks.filter((mark) => mark.kind !== 'rest')))
      expect(new Set(drawn).size, way.id).toBe(drawn.length)
    }
  })

  it('keeps every mark inside the picture', () => {
    for (const way of WAYS) {
      for (const pass of wayExamplePictures(way.id)) {
        expect(pass.marks.length, way.id).toBeGreaterThan(0)
        for (const mark of pass.marks) {
          expect(mark.x).toBeGreaterThanOrEqual(0)
          expect(mark.x + mark.w).toBeLessThanOrEqual(1 + 1e-9)
          expect(mark.y).toBeGreaterThanOrEqual(0)
          expect(mark.y).toBeLessThanOrEqual(1)
        }
      }
    }
  })

  it('is nothing for a way the table does not have', () => {
    expect(wayExamplePictures('no-such-way')).toEqual([])
  })
})

describe('the picture of the way a stroke is played', () => {
  // A sound with a way of three different passes or more.
  const found = FACTORY_SAMPLES.flatMap((sample) => {
    const way = waysOffered(strokeOf(sample), { seed: SEED }).families.flatMap((family) => family.ways).find((each) => each.passes >= 3)
    return way ? [{ sample, way }] : []
  })[0]
  const plain = strokeOf(found.sample)
  const played = strokesGivenWay([plain], [plain.id], { way: found.way.id }, { seed: SEED }).given[0]

  it('has a picture for each different pass, as the pips stand', () => {
    const drawn = strokeWayPictures(played, {})
    expect(drawn).toHaveLength(played.way!.takes)
    expect(wayPassesPlayed(played, {})!.passes).toHaveLength(played.way!.takes)
  })

  it('marks what a pass plays that is not written, and what it leaves out', () => {
    const { written, passes } = wayPassesPlayed(played, {})!
    const drawn = passPictures(written, passes)
    // The notes as written, drawn against themselves, are all as written.
    expect(passPictures(written, [written])[0].marks.every((mark) => mark.kind === 'same')).toBe(true)
    // Between them the different passes are not: a way that changed no note would have one pass.
    expect(drawn.some((pass) => pass.marks.some((mark) => mark.kind !== 'same'))).toBe(true)
  })

  it('is none for a stroke with no way', () => {
    expect(strokeWayPictures(plain, {})).toBeNull()
    expect(wayPassesPlayed(plain, {})).toBeNull()
  })
})

describe('every way listed for a stroke', () => {
  it('lists the whole table for any sound, each way with its passes or with why it has none', () => {
    for (const sample of FACTORY_SAMPLES) {
      const stroke = strokeOf(sample)
      const listed = waysListed(stroke, { seed: SEED })
      const ways = listed.families.flatMap((family) => family.ways)
      expect(ways.map((way) => way.id), sample.name).toEqual(WAYS.map((way) => way.id))
      for (const way of ways) {
        if (way.why === null) expect(way.passes, `${sample.name} ${way.id}`).toBeGreaterThanOrEqual(2)
        else expect(way.passes, `${sample.name} ${way.id}`).toBe(0)
      }
      // What can be picked is what the stroke is offered.
      const offered = waysOffered(stroke, { seed: SEED })
      expect(offered.families.flatMap((family) => family.ways.map((way) => way.id))).toEqual(ways.filter((way) => way.why === null).map((way) => way.id))
      expect(listed.why).toBe(offered.why)
    }
  })

  it('says of a recording why no way is its to take, on every row', () => {
    const file: SampleRegion = { ...createSampleRegion({ sampleId: 12, name: 'Field tape', url: '/audio/field-tape.wav', startSec: 0, sourceDurationSec: 4 }), id: 'f' }
    const listed = waysListed(file, { seed: SEED })
    const ways = listed.families.flatMap((family) => family.ways)
    expect(ways).toHaveLength(WAYS.length)
    expect(listed.why).toContain('is audio')
    expect(ways.every((way) => way.why === listed.why)).toBe(true)
  })
})

describe('the ways a stroke can be given, drawn on its own notes', () => {
  it('has a picture for every way the stroke can be given and for no other, its first passes and four at most', () => {
    let drawn = 0
    for (const sample of FACTORY_SAMPLES) {
      const stroke = strokeOf(sample)
      const here = strokeListPictures(stroke, { seed: SEED })
      const can = waysListed(stroke, { seed: SEED }).families.flatMap((family) => family.ways).filter((way) => way.why === null)
      expect([...here.keys()].sort(), sample.name).toEqual(can.map((way) => way.id).sort())
      for (const way of can) expect(here.get(way.id), `${sample.name} ${way.id}`).toHaveLength(Math.min(way.passes, LISTED_PASSES))
      drawn += here.size
    }
    expect(drawn).toBeGreaterThan(0)
  })

  it('draws what a press on the way would lay: the same pictures the stroke then has', () => {
    const sample = FACTORY_SAMPLES.find((each) => waysOffered(strokeOf(each), { seed: SEED }).families.length > 0)!
    const stroke = strokeOf(sample)
    for (const way of waysOffered(stroke, { seed: SEED }).families.flatMap((family) => family.ways)) {
      const [played] = strokesGivenWay([stroke], [stroke.id], { way: way.id }, { seed: SEED }).given
      const own = strokeWayPictures(played, {})!
      expect(strokeListPictures(stroke, { seed: SEED }).get(way.id), way.id).toEqual(own.slice(0, LISTED_PASSES))
    }
  })

  it('is empty for a recording', () => {
    const rain = { ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 0, sourceDurationSec: 10 }), id: 'r' }
    expect(strokeListPictures(rain, { seed: SEED }).size).toBe(0)
  })
})
