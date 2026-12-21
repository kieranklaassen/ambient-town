// An LFO on a knob is a modulator and a route of the arrangement. These hold
// the operations to what the document takes, and to what an older build of
// the app finds in the piece: nothing but `modulators` and `routes`.

import { describe, expect, it } from 'vitest'

import { ScoreDocument, validateScore, type Device, type Operation, type Score } from '@kieranklaassen/live-mix'

import {
  KNOB_LFO_DEFAULT,
  KNOB_LFO_SHAPES,
  describeKnobLfo,
  fitKnobLfo,
  formatKnobLfoDepth,
  formatKnobLfoRate,
  knobLfoBlock,
  knobLfoOf,
  knobLfos,
  readKnobLfoRate,
  removeKnobLfoOp,
  setKnobLfoOp,
} from './knob-lfo'

/** A piece with two effects on the master. */
function piece(): ScoreDocument {
  const document = new ScoreDocument()
  document.apply({ type: 'device.add', owner: 'master', device: { id: 'echo', deviceId: 'tape-echo', params: {}, bypass: false } })
  document.apply({ type: 'device.add', owner: 'master', device: { id: 'wide', deviceId: 'stereo-widener', params: {}, bypass: false } })
  document.endGesture()
  return document
}

function apply(document: ScoreDocument, op: Operation | null): Score {
  if (!op) throw new Error('nothing to apply')
  document.apply(op)
  document.endGesture()
  expect(validateScore(document.score)).toEqual([])
  return document.score
}

describe('an LFO on a knob', () => {
  it('is a modulator of its own and a route from it onto the knob, both ways round its value', () => {
    const document = piece()
    const score = apply(document, setKnobLfoOp(document.score, 'echo', 'feedback'))
    expect(score.modulators).toEqual([{ id: 'knob-lfo-1', kind: 'lfo', rateHz: 0.25, shape: 'sine', depth: 1, phase: 0 }])
    expect(score.routes).toEqual([
      { id: 'knob-lfo-1', source: 'knob-lfo-1', target: { kind: 'device', device: 'echo', param: 'feedback' }, depth: 0.15, polarity: 'bipolar' },
    ])
    expect(knobLfoOf(score, 'echo', 'feedback')).toEqual({
      ...KNOB_LFO_DEFAULT,
      device: 'echo',
      param: 'feedback',
      modulator: 'knob-lfo-1',
      route: 'knob-lfo-1',
    })
    expect(knobLfoOf(score, 'echo', 'time')).toBeNull()
    expect(knobLfoOf(score, 'wide', 'feedback')).toBeNull()
  })

  it('is one undo step to add, and one to take off', () => {
    const document = piece()
    const before = document.score
    apply(document, setKnobLfoOp(document.score, 'echo', 'feedback', { shape: 'square', rateHz: 2, depth: 0.5 }))
    document.undo()
    expect(document.score).toEqual(before)
    document.redo()
    const with1 = document.score
    expect(knobLfoOf(with1, 'echo', 'feedback')).toMatchObject({ shape: 'square', rateHz: 2, depth: 0.5 })
    apply(document, removeKnobLfoOp(document.score, 'echo', 'feedback'))
    expect(document.score.modulators).toEqual([])
    expect(document.score.routes).toEqual([])
    document.undo()
    expect(document.score).toEqual(with1)
  })

  it('reads every shape back as it was set', () => {
    for (const shape of KNOB_LFO_SHAPES) {
      const document = piece()
      const score = apply(document, setKnobLfoOp(document.score, 'echo', 'mix', { shape, rateHz: 3, depth: 0.4 }))
      expect(knobLfoOf(score, 'echo', 'mix')).toMatchObject({ shape, rateHz: 3, depth: 0.4 })
    }
  })

  it('keeps a falling ramp as a saw turned over, and the two random shapes as a seeded source', () => {
    const document = piece()
    let score = apply(document, setKnobLfoOp(document.score, 'echo', 'mix', { shape: 'rampDown', depth: 0.3 }))
    expect(score.modulators[0]).toMatchObject({ kind: 'lfo', shape: 'saw' })
    expect(score.routes[0].depth).toBe(-0.3)
    score = apply(document, setKnobLfoOp(score, 'echo', 'mix', { shape: 'rampUp' }))
    expect(score.modulators[0]).toMatchObject({ kind: 'lfo', shape: 'saw' })
    expect(score.routes[0].depth).toBe(0.3)
    score = apply(document, setKnobLfoOp(score, 'echo', 'mix', { shape: 'steps' }))
    expect(score.modulators).toEqual([{ id: 'knob-lfo-1', kind: 'random', rateHz: 0.25, seed: expect.any(Number), smooth: false }])
    expect(score.routes).toEqual([
      { id: 'knob-lfo-1', source: 'knob-lfo-1', target: { kind: 'device', device: 'echo', param: 'mix' }, depth: 0.3, polarity: 'bipolar' },
    ])
    const seed = score.modulators[0].kind === 'random' ? score.modulators[0].seed : null
    score = apply(document, setKnobLfoOp(score, 'echo', 'mix', { shape: 'drift' }))
    // The same throws, glided between: the seed stays.
    expect(score.modulators).toEqual([{ id: 'knob-lfo-1', kind: 'random', rateHz: 0.25, seed, smooth: true }])
  })

  it('changes the rate, or the depth, in one plain operation, so a drag of either is one undo step', () => {
    const document = piece()
    const score = apply(document, setKnobLfoOp(document.score, 'echo', 'mix'))
    expect(setKnobLfoOp(score, 'echo', 'mix', { rateHz: 1.5 })).toEqual({ type: 'modulator.update', id: 'knob-lfo-1', patch: { rateHz: 1.5 } })
    expect(setKnobLfoOp(score, 'echo', 'mix', { depth: 0.6 })).toEqual({ type: 'route.update', id: 'knob-lfo-1', depth: 0.6, polarity: 'bipolar' })
    expect(setKnobLfoOp(score, 'echo', 'mix', { shape: 'triangle' })).toEqual({ type: 'modulator.update', id: 'knob-lfo-1', patch: { shape: 'triangle' } })
    // Nothing asked that is not so already: nothing to do, and no undo step.
    expect(setKnobLfoOp(score, 'echo', 'mix', {})).toBeNull()
    expect(setKnobLfoOp(score, 'echo', 'mix', { ...KNOB_LFO_DEFAULT })).toBeNull()
  })

  it('keeps what is asked inside the ranges', () => {
    expect(fitKnobLfo({ shape: 'sine', rateHz: 1000, depth: 4 })).toEqual({ shape: 'sine', rateHz: 20, depth: 1 })
    expect(fitKnobLfo({ shape: 'sine', rateHz: 0, depth: -1 })).toEqual({ shape: 'sine', rateHz: 0.01, depth: 0 })
    expect(fitKnobLfo({ shape: 'sine', rateHz: Number.NaN, depth: Number.NaN })).toEqual(KNOB_LFO_DEFAULT)
  })

  it('gives each knob a number of its own, and lists them in the order they were added', () => {
    const document = piece()
    apply(document, setKnobLfoOp(document.score, 'echo', 'mix'))
    apply(document, setKnobLfoOp(document.score, 'wide', 'width', { shape: 'drift' }))
    const score = apply(document, setKnobLfoOp(document.score, 'echo', 'time', { rateHz: 2 }))
    expect(score.modulators.map((modulator) => modulator.id)).toEqual(['knob-lfo-1', 'knob-lfo-2', 'knob-lfo-3'])
    expect(knobLfos(score).map((lfo) => `${lfo.device}.${lfo.param}`)).toEqual(['echo.mix', 'wide.width', 'echo.time'])
    expect(knobLfos(score, 'echo').map((lfo) => lfo.param)).toEqual(['mix', 'time'])
    expect(knobLfos(score, 'nothing')).toEqual([])
    // A number that came free is taken again.
    apply(document, removeKnobLfoOp(document.score, 'wide', 'width'))
    const again = apply(document, setKnobLfoOp(document.score, 'wide', 'width'))
    expect(knobLfoOf(again, 'wide', 'width')?.modulator).toBe('knob-lfo-2')
  })

  it('sweeps the modulators an effect left behind with the next LFO that is added, in the same step', () => {
    const document = piece()
    apply(document, setKnobLfoOp(document.score, 'echo', 'mix'))
    apply(document, setKnobLfoOp(document.score, 'echo', 'time'))
    // Taking the effect out takes its routes, and leaves their modulators.
    const bare = apply(document, { type: 'device.remove', id: 'echo' })
    expect(bare.routes).toEqual([])
    expect(bare.modulators.map((modulator) => modulator.id)).toEqual(['knob-lfo-1', 'knob-lfo-2'])
    const swept = apply(document, setKnobLfoOp(bare, 'wide', 'width'))
    expect(swept.modulators.map((modulator) => modulator.id)).toEqual(['knob-lfo-1'])
    expect(knobLfoOf(swept, 'wide', 'width')?.modulator).toBe('knob-lfo-1')
    // Undo is in order: the sweep is undone first, then the effect comes back with both of its LFOs.
    document.undo()
    document.undo()
    expect(knobLfos(document.score, 'echo').map((lfo) => lfo.param)).toEqual(['mix', 'time'])
    expect(validateScore(document.score)).toEqual([])
  })

  it('leaves a modulator that is not its own alone, and gives the knob one of its own when it is changed', () => {
    const document = piece()
    document.apply({ type: 'modulator.add', modulator: { id: 'slow', kind: 'lfo', rateHz: 0.1, shape: 'sine', depth: 0.5, phase: 0 } })
    document.apply({ type: 'route.add', route: { id: 'slow-mix', source: 'slow', target: { kind: 'device', device: 'echo', param: 'mix' }, depth: 0.4, polarity: 'bipolar' } })
    document.apply({ type: 'route.add', route: { id: 'slow-width', source: 'slow', target: { kind: 'device', device: 'wide', param: 'width' }, depth: 0.2, polarity: 'bipolar' } })
    document.endGesture()
    // What is heard is the two depths together.
    expect(knobLfoOf(document.score, 'echo', 'mix')).toMatchObject({ shape: 'sine', rateHz: 0.1, depth: 0.2, modulator: 'slow' })
    const score = apply(document, setKnobLfoOp(document.score, 'echo', 'mix', { rateHz: 1 }))
    expect(knobLfoOf(score, 'echo', 'mix')).toMatchObject({ rateHz: 1, depth: 0.2, modulator: 'knob-lfo-1' })
    // The other knob still rides the first, untouched.
    expect(knobLfoOf(score, 'wide', 'width')).toMatchObject({ rateHz: 0.1, depth: 0.1, modulator: 'slow' })
    // Taking the LFO off one knob of a shared source takes the route only.
    document.undo()
    const one = apply(document, removeKnobLfoOp(document.score, 'echo', 'mix'))
    expect(one.modulators.map((modulator) => modulator.id)).toEqual(['slow'])
    expect(one.routes.map((route) => route.id)).toEqual(['slow-width'])
  })

  it('is not an LFO when what is routed is not a clock source: a macro moves the knob by hand', () => {
    const document = piece()
    document.apply({ type: 'modulator.add', modulator: { id: 'hand', kind: 'macro', value: 0.5 } })
    document.apply({ type: 'route.add', route: { id: 'hand-mix', source: 'hand', target: { kind: 'device', device: 'echo', param: 'mix' }, depth: 0.4, polarity: 'unipolar' } })
    document.endGesture()
    expect(knobLfoOf(document.score, 'echo', 'mix')).toBeNull()
    expect(knobLfos(document.score)).toEqual([])
    expect(removeKnobLfoOp(document.score, 'echo', 'mix')).toBeNull()
  })

  it('has nothing to take off a knob that has none', () => {
    expect(removeKnobLfoOp(piece().score, 'echo', 'mix')).toBeNull()
  })
})

describe('whether a knob can take an LFO', () => {
  const params = { mix: { id: 0, name: 'Mix', min: 0, max: 1, default: 0.5 } }
  const plain = { id: 'delay', params } as unknown as Device
  const own = { id: 'tape-echo', params, modulates: true, modulate: () => {}, modulationOf: () => undefined, paramAt: () => 0 } as unknown as Device

  it('says yes for an effect that moves its own parameters on the audio thread', () => {
    expect(knobLfoBlock(own, true, 'mix')).toBeNull()
  })

  it('says why not for any other effect, for one the piece does not keep, and for a knob that is not there', () => {
    expect(knobLfoBlock(plain, true, 'mix')).toMatch(/cannot take an LFO yet/)
    expect(knobLfoBlock(own, false, 'mix')).toMatch(/not kept with the piece/)
    expect(knobLfoBlock(own, true, 'constructor')).toBe('There is no such knob.')
    expect(knobLfoBlock(undefined, true, 'mix')).toBe('There is no such knob.')
  })

  it('holds the limiter, which an export runs over the finished file with its knobs where they are set', () => {
    const limiter = { ...own, id: 'ambient-limiter' } as unknown as Device
    expect(knobLfoBlock(limiter, true, 'mix')).toMatch(/^The limiter takes no LFO/)
  })
})

describe('how an LFO is written', () => {
  it('shows a slow rate as the seconds one cycle takes, and a fast one in cycles a second', () => {
    expect(formatKnobLfoRate(0.25)).toBe('4.0 s')
    expect(formatKnobLfoRate(0.01)).toBe('100 s')
    expect(formatKnobLfoRate(0.5)).toBe('2.0 s')
    expect(formatKnobLfoRate(1)).toBe('1.00 Hz')
    expect(formatKnobLfoRate(7.5)).toBe('7.50 Hz')
    expect(formatKnobLfoRate(20)).toBe('20.0 Hz')
  })

  it('is read back as it is typed: a time or a rate, and a bare figure as the kind that stands there', () => {
    expect(readKnobLfoRate('8 s', 2)).toBe(0.125)
    expect(readKnobLfoRate('250 ms', 0.25)).toBe(4)
    expect(readKnobLfoRate('0,5 Hz', 0.25)).toBe(0.5)
    expect(readKnobLfoRate('5', 0.25)).toBe(0.2)
    expect(readKnobLfoRate('5', 2)).toBe(5)
    for (const text of ['', '0', 'slow', '3 bars']) expect(readKnobLfoRate(text, 2)).toBeNaN()
  })

  it('shows the depth as a share of the travel each way', () => {
    expect(formatKnobLfoDepth(0.15)).toBe('±15%')
    expect(formatKnobLfoDepth(1)).toBe('±100%')
    expect(describeKnobLfo(KNOB_LFO_DEFAULT)).toBe('Sine, 4.0 s, ±15%')
  })
})
