import { afterEach, describe, expect, it } from 'vitest'

import { DEFAULT_BARS, DEFAULT_BPM, DEFAULT_SIGNATURE, defaultGrid, setFieldBars, setFieldGrid, setFieldTempo, setFieldTime } from '@/audio/tempo'

import { barSecAt, barWords, barsForSeconds, pieceSec, pieceSecRange, pieceWords } from './time-text'

afterEach(() => {
  // The signature first: the bars are counted in bars of it.
  setFieldTime('time', DEFAULT_SIGNATURE)
  setFieldGrid(defaultGrid())
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('how long a piece is, as a person reads it', () => {
  it('is in seconds while the piece is read by time', () => {
    expect(pieceWords(16)).toBe('32 seconds')
    expect(pieceWords(16, false)).toBe('32 seconds')
    expect(pieceWords(40, false)).toBe('80 seconds')
    // At another tempo the same bars are other seconds.
    expect(pieceWords(16, false, 96)).toBe('40 seconds')
    expect(pieceWords(1, false, 100)).toBe('2.4 seconds')
    expect(pieceWords(1, false, 240)).toBe('1 second')
  })

  it('is in bars while the piece is read by tempo, whatever the tempo', () => {
    expect(pieceWords(16, true)).toBe('16 bars')
    expect(pieceWords(1, true)).toBe('1 bar')
    expect(pieceWords(40, true, 96)).toBe('40 bars')
  })

  it('is the field’s own length where it is handed none', () => {
    expect(pieceWords()).toBe('32 seconds')
    setFieldBars(24)
    setFieldTempo(60)
    expect(pieceWords()).toBe('96 seconds')
    expect(pieceWords(undefined, true)).toBe('24 bars')
  })

  it('counts the seconds of bars of the piece’s own signature', () => {
    setFieldTime('time', { beats: 3, unit: 4 })
    // Sixteen bars of three beats at 120.
    expect(pieceSec(16)).toBe(24)
    expect(pieceWords(16)).toBe('24 seconds')
    expect(pieceWords()).toBe('24 seconds')
    expect(pieceWords(5, false)).toBe('7.5 seconds')
    setFieldTime('bpm', { beats: 3, unit: 4 })
    expect(pieceWords(16, true)).toBe('16 bars')
  })
})

describe('the step a length moves by, as a person reads it', () => {
  it('is what a bar comes to in seconds while the piece is read by time', () => {
    expect(barWords()).toBe('2 s')
    expect(barWords(false)).toBe('2 s')
    expect(barWords(false, 60)).toBe('4 s')
    expect(barWords(false, 100)).toBe('2.4 s')
  })

  it('is a bar while the piece is read by tempo, whatever the tempo', () => {
    expect(barWords(true)).toBe('1 bar')
    expect(barWords(true, 60)).toBe('1 bar')
  })

  it('follows the field’s tempo and the bar of its signature', () => {
    setFieldTempo(60)
    expect(barWords()).toBe('4 s')
    setFieldTempo(DEFAULT_BPM)
    setFieldTime('time', { beats: 3, unit: 4 })
    expect(barSecAt()).toBe(1.5)
    expect(barWords()).toBe('1.5 s')
    setFieldTime('time', { beats: 7, unit: 8 })
    expect(barWords()).toBe('1.8 s')
    expect(barWords(true)).toBe('1 bar')
  })
})

describe('lengths in seconds of a piece in another signature', () => {
  it('run from one bar to the most bars of that signature', () => {
    expect(pieceSecRange()).toEqual({ min: 2, max: 512 })
    setFieldTime('time', { beats: 3, unit: 4 })
    // One bar of three, and 341 of them.
    expect(pieceSecRange()).toEqual({ min: 1.5, max: 511.5 })
    expect(pieceSecRange(60)).toEqual({ min: 3, max: 1023 })
  })

  it('come to the nearest whole bars of that signature', () => {
    expect(barsForSeconds(24)).toBe(12)
    setFieldTime('time', { beats: 3, unit: 4 })
    expect(barsForSeconds(24)).toBe(16)
    expect(barsForSeconds(7.4)).toBe(5)
    expect(barsForSeconds(9999)).toBe(341)
  })
})
