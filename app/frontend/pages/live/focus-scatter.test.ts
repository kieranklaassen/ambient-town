import { describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'

import { HAND_KINDS, type HandSound } from './focus-hand'
import { FALLS, scatterHand, scatterLine, type ScatterInput } from './focus-scatter'
import { clipEndSec } from './timeline-clips'
import { ROOM_ROWS, createSampleRegion, type SampleRegion } from './timeline-model'

const BEAT = 0.5
const BAR = BEAT * 4

const SOUNDS: HandSound[] = HAND_KINDS.map((kind, slot) => ({
  id: slot + 1,
  name: kind,
  url: `factory:${slot + 1}`,
  kind,
  durationSec: kind === 'oneshot' ? 1.3 : kind === 'melodic' ? 5 : 20,
}))

function input(over: Partial<ScatterInput> = {}): ScatterInput {
  return {
    sounds: SOUNDS,
    strokes: [],
    seed: 42,
    throw: 0,
    loopSec: 16 * BAR,
    beatSec: BEAT,
    decodedSec: () => null,
    ...over,
  }
}

function overlap(a: SampleRegion, b: SampleRegion): boolean {
  return (
    a.startSec < clipEndSec(b) - 1e-6 &&
    clipEndSec(a) > b.startSec + 1e-6 &&
    a.row < b.row + b.rows &&
    a.row + a.rows > b.row
  )
}

const onGrid = (sec: number, step: number) => Math.abs(sec / step - Math.round(sec / step)) < 1e-6

describe('scatterHand', () => {
  it('lays every sound of the hand, each as its kind falls', () => {
    for (let seed = 1; seed <= 40; seed += 1) {
      const laid = scatterHand(input({ seed }))
      for (const sound of SOUNDS) {
        const fall = FALLS[sound.kind as keyof typeof FALLS]
        const strokes = laid.filter((stroke) => stroke.sampleId === sound.id)
        expect(strokes.length).toBeGreaterThanOrEqual(1)
        expect(strokes.length).toBeLessThanOrEqual(fall.count[1])
        for (const stroke of strokes) {
          expect(stroke.row).toBeGreaterThanOrEqual(fall.rows[0])
          expect(stroke.row).toBeLessThanOrEqual(fall.rows[1])
          expect(stroke.row + stroke.rows).toBeLessThanOrEqual(ROOM_ROWS)
          expect(stroke.startSec).toBeGreaterThanOrEqual(0)
          expect(clipEndSec(stroke)).toBeLessThanOrEqual(16 * BAR + 1e-6)
          expect(onGrid(stroke.startSec, fall.on === 'bar' ? BAR : BEAT)).toBe(true)
        }
      }
    }
  })

  it('is the same throw for the same seed and number, and another for the next', () => {
    const places = (strokes: SampleRegion[]) => strokes.map(({ sampleId, startSec, durationSec, row, rows }) => ({ sampleId, startSec, durationSec, row, rows }))
    expect(places(scatterHand(input()))).toEqual(places(scatterHand(input())))
    expect(places(scatterHand(input({ throw: 1 })))).not.toEqual(places(scatterHand(input())))
  })

  it('puts the drone long at the back and the hits short in front', () => {
    for (let seed = 1; seed <= 20; seed += 1) {
      const laid = scatterHand(input({ seed }))
      const drone = laid.find((stroke) => stroke.sampleId === 1)
      expect(drone?.durationSec).toBeGreaterThanOrEqual(8 * BAR)
      expect(drone?.fadeInSec).toBeGreaterThan(0)
      for (const hit of laid.filter((stroke) => stroke.sampleId === 4)) {
        // Its own length, known from its recipe before it is read.
        expect(hit.durationSec).toBeCloseTo(1.3)
        expect(hit.row).toBeLessThan(drone?.row ?? 0)
      }
    }
  })

  it('lands on nothing that is there, nor on itself', () => {
    for (let seed = 1; seed <= 40; seed += 1) {
      const there = [createSampleRegion({ sampleId: 77, name: 'there', url: 'x', startSec: 0, durationSec: 8 * BAR, row: 4, rows: 4 })]
      const laid = scatterHand(input({ seed, strokes: there }))
      laid.forEach((stroke, index) => {
        expect(overlap(stroke, there[0])).toBe(false)
        laid.slice(index + 1).forEach((other) => expect(overlap(stroke, other)).toBe(false))
      })
    }
  })

  it('leaves out what a full field has no room for', () => {
    const wall = Array.from({ length: ROOM_ROWS / 4 }, (_, index) =>
      createSampleRegion({ sampleId: 77, name: 'wall', url: 'x', startSec: 0, durationSec: 16 * BAR, row: index * 4, rows: 4 }),
    )
    expect(scatterHand(input({ strokes: wall }))).toEqual([])
  })

  it('sounds the first stroke of a sound on every pass, and only hits and phrases on some', () => {
    for (let seed = 1; seed <= 30; seed += 1) {
      const laid = scatterHand(input({ seed }))
      for (const sound of SOUNDS) {
        const strokes = laid.filter((stroke) => stroke.sampleId === sound.id)
        expect(strokes[0].chance).toBe(1)
        if (sound.kind !== 'oneshot' && sound.kind !== 'melodic') {
          expect(strokes.every((stroke) => stroke.chance === 1)).toBe(true)
        }
        expect(strokes.every((stroke) => stroke.chance >= 0.5)).toBe(true)
      }
    }
  })

  it('fits a loop of two bars, and a slow piece as well as a fast one', () => {
    for (const beatSec of [0.25, 1.5]) {
      const loopSec = 2 * 4 * beatSec
      const laid = scatterHand(input({ loopSec, beatSec }))
      expect(laid.length).toBeGreaterThan(0)
      for (const stroke of laid) expect(clipEndSec(stroke)).toBeLessThanOrEqual(loopSec + 1e-6)
      // One stroke of a sound to every two bars: no sound twice in a loop this short.
      expect(new Set(laid.map((stroke) => stroke.sampleId)).size).toBe(laid.length)
    }
  })

  it('lays a sound that keeps time and ends whole, once, from a bar line, with no fade where it ends', () => {
    // The bank's sounds of that sort that the hand deals: a rise is a texture, a chord rise a pad, a sweep a hit.
    const banked = (number: number, kind: HandSound['kind']): HandSound => {
      const sample = FACTORY_SAMPLES.find((entry) => entry.sound.number === number)!
      return { id: sample.id, name: sample.name, url: sample.url, kind, durationSec: sample.sound.durationSec }
    }
    const [chordRise, rise, sweep] = [banked(475, 'pad'), banked(472, 'texture'), banked(476, 'oneshot')]
    const hand = SOUNDS.map((sound) => (sound.kind === 'pad' ? chordRise : sound.kind === 'texture' ? rise : sound.kind === 'oneshot' ? sweep : sound))
    for (let seed = 1; seed <= 40; seed += 1) {
      const laid = scatterHand(input({ seed, sounds: hand }))
      for (const sound of [chordRise, rise, sweep]) {
        const strokes = laid.filter((stroke) => stroke.sampleId === sound.id)
        expect(strokes.length, sound.name).toBeGreaterThanOrEqual(1)
        for (const stroke of strokes) {
          // As long as the sound and no longer, where a pad or a texture is laid over bars it would come round in.
          expect(stroke.durationSec, sound.name).toBe(sound.durationSec)
          expect(stroke.offsetSec, sound.name).toBe(0)
          expect(onGrid(stroke.startSec, BAR), sound.name).toBe(true)
          expect(stroke.fadeInSec + stroke.fadeOutSec, sound.name).toBe(0)
          expect(clipEndSec(stroke), sound.name).toBeLessThanOrEqual(16 * BAR + 1e-6)
        }
      }
      // The drone beside them still lies long at the back, as it did.
      expect(laid.find((stroke) => stroke.sampleId === 1)?.durationSec).toBeGreaterThanOrEqual(8 * BAR)
    }
    // In a piece shorter than the sound it is cut at the end, from the start of the piece.
    const short = scatterHand(input({ sounds: [null, chordRise, null, null, null], loopSec: 2 * BAR }))
    expect(short).toHaveLength(1)
    expect(short[0]).toMatchObject({ startSec: 0, durationSec: 2 * BAR, fixedLength: true })
  })

  it('takes a read sound at its real length, and lays an empty hand as nothing', () => {
    const laid = scatterHand(input({ decodedSec: (id) => (id === 4 ? 0.8 : null) }))
    for (const hit of laid.filter((stroke) => stroke.sampleId === 4)) {
      expect(hit.durationSec).toBeCloseTo(0.8)
      expect(hit.sourceDurationSec).toBeCloseTo(0.8)
    }
    expect(scatterHand(input({ sounds: [null, null, null, null, null] }))).toEqual([])
  })
})

describe('scatterLine', () => {
  it('says what a throw did', () => {
    const laid = scatterHand(input())
    expect(scatterLine(laid, false)).toMatch(/^Scattered \d+ strokes of 5 sounds\. Scatter again throws them another way$/)
    expect(scatterLine(laid, true)).toMatch(/^Thrown again: \d+ strokes of 5 sounds$/)
    expect(scatterLine([], false)).toMatch(/^Nothing scattered/)
  })
})
