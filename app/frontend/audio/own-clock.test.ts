import { afterEach, describe, expect, it } from 'vitest'

import { ScoreDocument, type Score } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'

import { Arrangement } from '@/pages/live/arrangement'

import { SYNTH_TRACK, createArrangementScore, instrumentOf, tempoOps, timeOps } from './arrangement-score'
import { describeFactoryDevice } from './factory'
import { clockAt, clockIsWith, clockOps, clockParamOf, paramsWithClock, withoutClock } from './own-clock'
import { DEFAULT_BPM, DEFAULT_SIGNATURE, DEFAULT_TIME_BASE, setFieldTempo, setFieldTime } from './tempo'

const CLOCKED = { 'ensemble-poly': 'tempo', 'step-line': 'rate', 'struck-filters': 'rate', 'two-gates': 'rate' }
const device = (id: string) => describeFactoryDevice(id)!

/** A piece at `bpm`, counted in beats or in time, with `id` under the keys. */
function piece(bpm: number, id: string, params: Record<string, number> = {}, by: 'bpm' | 'time' = 'bpm'): Score {
  const document = new ScoreDocument(createArrangementScore())
  for (const op of [...tempoOps(document.score, bpm), ...timeOps(document.score, { by, signature: DEFAULT_SIGNATURE })]) document.apply(op)
  document.apply({ type: 'device.replace', id: instrumentOf(document.score)!.id, device: { id: 'own', deviceId: id, params, bypass: false } })
  return document.score
}

afterEach(() => {
  setFieldTempo(DEFAULT_BPM)
  setFieldTime(DEFAULT_TIME_BASE, DEFAULT_SIGNATURE)
})

describe('the clock of an instrument that has one', () => {
  it('is the one knob in beats a minute, which four instruments have and no other device', () => {
    const found = STOCK_WASM_DEVICES.flatMap(({ id, params }) => {
      const clock = clockParamOf(params)
      return clock === undefined ? [] : [[id, clock]]
    })
    expect(Object.fromEntries(found)).toEqual(CLOCKED)
    for (const [id, clock] of Object.entries(CLOCKED)) {
      const { params } = device(id)
      expect(Object.keys(withoutClock(params))).toEqual(Object.keys(params).filter((key) => key !== clock))
    }
    const { params } = device('felt-piano')
    expect(withoutClock(params)).toBe(params)
  })

  it('goes to the tempo, or to as many times twice or half of it as lies nearest', () => {
    const wide = { min: 3, max: 300 }
    expect(clockAt(72, 84, wide)).toBe(72)
    // A little over half an octave off is still the piece's own beat.
    expect(clockAt(72, 104, wide)).toBe(72)
    expect(clockAt(72, 140, wide)).toBe(144)
    // A row that takes a minute a bar stays slow.
    expect(clockAt(80, 9, wide)).toBe(10)
    // Inside the knob's range, whatever is nearest.
    expect(clockAt(200, 230, { min: 30, max: 240 })).toBe(200)
    expect(clockAt(170, 340, { min: 30, max: 240 })).toBe(170)
    // Nothing to be had: it stays.
    expect(clockAt(50, 7, { min: 6, max: 8 })).toBe(6.25)
    expect(clockAt(50, 7, { min: 6.5, max: 8 })).toBe(7)
  })

  it('is with a tempo at twice and half of it, and not beside it', () => {
    for (const clock of [22.5, 45, 90, 180]) expect(clockIsWith(clock, 90), `${clock}`).toBe(true)
    for (const clock of [60, 84, 91, 135]) expect(clockIsWith(clock, 90), `${clock}`).toBe(false)
  })
})

describe('an instrument put under the keys', () => {
  it('starts with the piece’s clock, from its own default or its preset’s', () => {
    for (const [id, clock] of Object.entries(CLOCKED)) {
      const score = piece(96, 'sine')
      expect(paramsWithClock(score, device(id), {})[clock], id).toBe(96)
      for (const [name, preset] of Object.entries(device(id).presets!)) {
        const params = paramsWithClock(score, device(id), {}, name)
        expect(clockIsWith(params[clock], 96), `${id}: ${name}`).toBe(true)
        // Nothing else is said, and it is less than an octave from what the preset was made at.
        expect(Object.keys(params)).toEqual([clock])
        const own = typeof preset[clock] === 'number' ? preset[clock] : device(id).params[clock].default
        expect(Math.abs(Math.log2(params[clock] / own)), `${id}: ${name}`).toBeLessThanOrEqual(1)
      }
    }
  })

  it('keeps its own in a piece that has no beats, and one with no clock is handed back as it came', () => {
    const params = { drive: 0.2 }
    expect(paramsWithClock(piece(96, 'sine', {}, 'time'), device('step-line'), params)).toBe(params)
    expect(paramsWithClock(piece(96, 'sine'), device('felt-piano'), params)).toBe(params)
    expect(paramsWithClock(piece(96, 'sine'), undefined, params)).toBe(params)
  })
})

describe('a change of tempo', () => {
  it('takes a clock that is with the piece along, as many octaves from it as it was', () => {
    expect(clockOps(piece(80, 'step-line', { rate: 80 }), 100, describeFactoryDevice)).toEqual([
      { type: 'device.setParams', device: 'own', params: { rate: 100 } },
    ])
    expect(clockOps(piece(80, 'step-line', { rate: 20 }), 100, describeFactoryDevice)).toEqual([
      { type: 'device.setParams', device: 'own', params: { rate: 25 } },
    ])
    // Twice is past the top of the knob: once, then.
    expect(clockOps(piece(100, 'two-gates', { rate: 200 }), 130, describeFactoryDevice)).toEqual([
      { type: 'device.setParams', device: 'own', params: { rate: 130 } },
    ])
  })

  it('leaves one that was turned to a number of its own, and an instrument with none', () => {
    expect(clockOps(piece(80, 'step-line', { rate: 87 }), 100, describeFactoryDevice)).toEqual([])
    expect(clockOps(piece(80, 'felt-piano'), 100, describeFactoryDevice)).toEqual([])
    expect(clockOps(piece(80, 'native:not-here', { rate: 80 }), 100, describeFactoryDevice)).toEqual([])
    expect(clockOps(piece(80, 'step-line', { rate: 80 }), 80, describeFactoryDevice)).toEqual([])
  })

  it('is one step with the tempo: one undo takes both back, and a Link session’s takes the clock along too', () => {
    const arrangement = new Arrangement(piece(80, 'step-line', { rate: 80 }))
    const rate = () => {
      const track = arrangement.score.tracks.find((entry) => entry.id === SYNTH_TRACK)
      return track?.kind === 'instrument' ? track.device.params.rate : undefined
    }
    const steps = arrangement.undoSteps.length
    arrangement.setTempo(100)
    expect([arrangement.bpm, rate()]).toEqual([100, 100])
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(arrangement.undo()).toBe(true)
    expect([arrangement.bpm, rate()]).toEqual([80, 80])
    arrangement.setTempo(92.5, 'session')
    expect(rate()).toBe(92.5)
  })
})
