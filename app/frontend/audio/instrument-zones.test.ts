import { describe, expect, it } from 'vitest'

import { normalizeZoneMap, planZoneLoad } from '@kieranklaassen/live-mix/dsp'

import { hitKeys, keyReach, layInstrument, layZones, nextUsefulKey, placeNotes, placedName, type SoundedNote, type ZoneNote } from './instrument-zones'
import { ZONE_CAPACITY, instrumentSizes } from './made-instruments'

const note = (id: number, key: number, levelDb = -12, cents = 0): ZoneNote => ({ id, key, cents, levelDb })

describe('placeNotes', () => {
  it('keeps the newest take of a key where again replaces', () => {
    const placed = placeNotes([note(1, 60), note(2, 48), note(3, 60, -14)], 'replace')
    expect(placed.map((one) => [one.note.id, one.layer, one.layers, one.turn, one.turns])).toEqual([
      [2, 0, 1, 1, 1],
      [3, 0, 1, 1, 1],
    ])
  })

  it('lets the takes of a key take turns where again is round robin, the newest four', () => {
    const placed = placeNotes([1, 2, 3, 4, 5].map((id) => note(id, 60)), 'round-robin')
    expect(placed.map((one) => [one.note.id, one.turn, one.turns])).toEqual([
      [2, 1, 4],
      [3, 2, 4],
      [4, 3, 4],
      [5, 4, 4],
    ])
  })

  it('makes a soft and a loud take of one key two layers, either way', () => {
    for (const again of ['replace', 'round-robin'] as const) {
      const placed = placeNotes([note(1, 60, -6), note(2, 60, -24)], again)
      expect(placed.map((one) => [one.note.id, one.layer, one.layers])).toEqual([
        [2, 0, 2],
        [1, 1, 2],
      ])
    }
  })

  it('has at most three layers a key: the loudest takes share the top one', () => {
    const placed = placeNotes([note(1, 60, -50), note(2, 60, -38), note(3, 60, -26), note(4, 60, -6)], 'round-robin')
    expect(placed.map((one) => [one.note.id, one.layer, one.layers, one.turns])).toEqual([
      [1, 0, 3, 1],
      [2, 1, 3, 1],
      [3, 2, 3, 2],
      [4, 2, 3, 2],
    ])
  })
})

describe('keyReach and layZones', () => {
  it('spreads each sampled key halfway to its neighbours, and the ends to the ends of the keyboard', () => {
    expect(keyReach([48, 36, 43, 60, 67])).toEqual([
      { key: 36, lo: 0, hi: 39 },
      { key: 43, lo: 40, hi: 45 },
      { key: 48, lo: 46, hi: 54 },
      { key: 60, lo: 55, hi: 63 },
      { key: 67, lo: 64, hi: 127 },
    ])
    expect(keyReach([60])).toEqual([{ key: 60, lo: 0, hi: 127 }])
    expect(keyReach([])).toEqual([])
  })

  it('stops short of a key that holds a hit', () => {
    expect(keyReach([36, 48], [24, 25, 40])).toEqual([
      { key: 36, lo: 26, hi: 39 },
      { key: 48, lo: 43, hi: 127 },
    ])
  })

  it('covers every key once, tunes a note that was off, and names each sound', () => {
    const placed = placeNotes([note(1, 36, -10, 12), note(2, 43, -10, -2), note(3, 48)], 'replace')
    const zones = layZones(placed)
    expect(zones).toEqual([
      { sample: 'C2', rootKey: 36, loKey: 0, hiKey: 39, tuneCents: -12 },
      { sample: 'G2', rootKey: 43, loKey: 40, hiKey: 45 },
      { sample: 'C3', rootKey: 48, loKey: 46, hiKey: 127 },
    ])
    for (let key = 0; key <= 127; key += 1) expect(zones.filter((zone) => key >= zone.loKey! && key <= zone.hiKey!)).toHaveLength(1)
  })

  it('splits the velocities between layers, and gives takes that take turns one group', () => {
    const placed = placeNotes([note(1, 60, -30), note(2, 60, -6), note(3, 60, -7), note(4, 62, -6), note(5, 62, -6)], 'round-robin')
    expect(placed.map(placedName)).toEqual(['C4 soft', 'C4 loud 1', 'C4 loud 2', 'D4 1', 'D4 2'])
    const zones = layZones(placed)
    expect(zones.map((zone) => [zone.loVel, zone.hiVel, zone.roundRobin])).toEqual([
      [0, 63, undefined],
      [64, 127, { group: 1, position: 1, length: 2 }],
      [64, 127, { group: 1, position: 2, length: 2 }],
      [undefined, undefined, { group: 2, position: 1, length: 2 }],
      [undefined, undefined, { group: 2, position: 2, length: 2 }],
    ])
    // The library takes the map as it is.
    const read = normalizeZoneMap({ zones })
    expect(read.problems).toEqual([])
    expect(read.map.zones).toHaveLength(5)
  })
})

describe('nextUsefulKey', () => {
  it('asks for middle C first', () => {
    expect(nextUsefulKey([])).toBe(60)
  })

  it('asks for the octaves of the first note, nearest first, then its fifths, then the widest gap', () => {
    const keys = [48]
    const asked: number[] = []
    for (let count = 0; count < 40; count += 1) {
      const next = nextUsefulKey(keys)
      if (next === null) break
      asked.push(next)
      keys.push(next)
    }
    expect(asked.slice(0, 4).sort((a, b) => a - b)).toEqual([36, 60, 72, 84])
    expect(asked[0]).toBe(36)
    expect(asked.slice(4, 8).sort((a, b) => a - b)).toEqual([43, 55, 67, 79])
    // Then the middles of the gaps, until no key between C2 and C6 is more than two from a sampled one.
    expect(asked.slice(8, 12).sort((a, b) => a - b)).toEqual([39, 51, 63, 75])
    expect(asked.length).toBe(16)
    for (let key = 36; key <= 84; key += 1) expect(Math.min(...keys.map((one) => Math.abs(one - key)))).toBeLessThanOrEqual(2)
  })

  it('goes by the note that was played first, and takes a neighbouring key for the octave', () => {
    expect(nextUsefulKey([52, 64])).toBe(76)
    expect(nextUsefulKey([60, 49, 71, 37, 83])).toBe(55)
  })

  it('asks for the middle of the widest gap when the octaves and fifths are there', () => {
    expect(nextUsefulKey([36, 48, 60, 72, 84, 43, 55, 67, 79])).toBe(39)
    expect(nextUsefulKey([36, 40, 44, 48, 52, 56, 60, 64, 68, 72, 76, 80, 84])).toBeNull()
    expect(nextUsefulKey([36, 48, 60, 72, 84], 24, 96)).toBe(24)
  })
})

describe('layInstrument', () => {
  const sounded = (id: number, key: number, frames: number, levelDb = -12): SoundedNote => ({ ...note(id, key, levelDb), audio: { sampleRate: 48000, channels: [new Float32Array(frames).fill(id / 10)] } })

  it('lays the sounds back to back and the zones over them, in a load the Zone Sampler takes', () => {
    const laid = layInstrument([sounded(1, 48, 1000), sounded(2, 36, 2000), sounded(3, 48, 500)], 'replace')!
    expect(laid.sounds).toEqual([
      { name: 'C2', start: 0, frames: 2000, channels: 1 },
      { name: 'C3', start: 2000, frames: 500, channels: 1 },
    ])
    expect(laid.audio.channels[0]).toHaveLength(2500)
    expect(laid.audio.channels[0]![2000]).toBeCloseTo(0.3)
    expect(laid.zones.map((zone) => zone.sample)).toEqual(['C2', 'C3'])
    const plan = planZoneLoad({ zones: laid.zones }, instrumentSizes(laid, 48000), ZONE_CAPACITY)
    expect(plan.ok).toBe(true)
    expect(plan.ok && plan.missing).toEqual([])
  })

  it('puts hits on keys of their own from C1 up, at their own pitch, and keeps the notes off those keys', () => {
    const hit = { audio: { sampleRate: 48000, channels: [new Float32Array(300)] } }
    const laid = layInstrument([sounded(1, 25, 1000), sounded(2, 60, 1000)], 'replace', [hit, hit, hit])!
    expect(hitKeys(3, [25])).toEqual([24, 26, 27])
    expect(laid.zones).toEqual([
      { sample: 'Cs1', rootKey: 25, loKey: 25, hiKey: 25 },
      { sample: 'C4', rootKey: 60, loKey: 43, hiKey: 127 },
      { sample: 'hit C1', rootKey: 24, loKey: 24, hiKey: 24, pitchTrack: 0 },
      { sample: 'hit D1', rootKey: 26, loKey: 26, hiKey: 26, pitchTrack: 0 },
      { sample: 'hit Eb1', rootKey: 27, loKey: 27, hiKey: 27, pitchTrack: 0 },
    ])
    expect(laid.sounds).toHaveLength(5)
  })

  it('makes one of hits alone, and nothing of nothing', () => {
    const hit = { audio: { sampleRate: 44100, channels: [new Float32Array(300)] } }
    expect(layInstrument([], 'replace', [hit])!.audio.sampleRate).toBe(44100)
    expect(layInstrument([], 'replace')).toBeNull()
  })
})
