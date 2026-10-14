import { afterEach, describe, expect, it } from 'vitest'

import { createArrangementScore } from './arrangement-score'
import {
  BRACE_META,
  BRACE_SHORTEST_SEC,
  braceFromJson,
  braceOf,
  braceToJson,
  fitBrace,
  inPlayedLoop,
  loopFromSec,
  loopSecOf,
  loopSpanSec,
  loopToSec,
  pieceSecOf,
  playedBraceOf,
  playedKeyOf,
  playedLoop,
  sameBrace,
  secInLoop,
  setPlayedLoop,
} from './loop-brace'
import { DEFAULT_BPM, LOOP_LENGTH_SEC } from './tempo'

afterEach(() => setPlayedLoop(null))

describe('fitBrace', () => {
  it('is the stretch asked for, whichever end is named first', () => {
    expect(fitBrace(8, 12, 32)).toEqual({ startSec: 8, endSec: 12 })
    expect(fitBrace(12, 8, 32)).toEqual({ startSec: 8, endSec: 12 })
  })

  it('is held inside the piece', () => {
    expect(fitBrace(-3, 12, 32)).toEqual({ startSec: 0, endSec: 12 })
    expect(fitBrace(28, 40, 32)).toEqual({ startSec: 28, endSec: 32 })
  })

  it('is no brace when it comes to the whole piece, or to none of it', () => {
    expect(fitBrace(0, 32, 32)).toBeNull()
    expect(fitBrace(-1, 40, 32)).toBeNull()
    expect(fitBrace(1e-9, 32 - 1e-9, 32)).toBeNull()
    expect(fitBrace(32, 40, 32)).toBeNull()
    expect(fitBrace(Number.NaN, 4, 32)).toBeNull()
    expect(fitBrace(4, Infinity, 32)).toBeNull()
    expect(fitBrace(4, 8, 0)).toBeNull()
  })

  it('is never shorter than the shortest loop: it runs on, or back from the end of the piece', () => {
    expect(fitBrace(8, 8.01, 32)).toEqual({ startSec: 8, endSec: 8 + BRACE_SHORTEST_SEC })
    expect(fitBrace(8, 8, 32)).toEqual({ startSec: 8, endSec: 8 + BRACE_SHORTEST_SEC })
    expect(fitBrace(31.9, 32, 32)).toEqual({ startSec: 32 - BRACE_SHORTEST_SEC, endSec: 32 })
  })
})

describe('the brace in the document', () => {
  it('is kept in beats, and read back in seconds at the tempo asked for', () => {
    const json = braceToJson({ startSec: 8, endSec: 12 }, 120)
    expect(json).toEqual({ from: 16, to: 24 })
    expect(braceFromJson(json, 120, 32)).toEqual({ startSec: 8, endSec: 12 })
    // Half the tempo: the same beats are twice as far along, in a piece twice as long.
    expect(braceFromJson(json, 60, 64)).toEqual({ startSec: 16, endSec: 24 })
  })

  it('reads as far as the piece goes, and as none where the piece ends before it', () => {
    const json = braceToJson({ startSec: 8, endSec: 12 }, 120)
    expect(braceFromJson(json, 120, 10)).toEqual({ startSec: 8, endSec: 10 })
    expect(braceFromJson(json, 120, 8)).toBeNull()
    expect(braceFromJson(json, 120, 6)).toBeNull()
  })

  it('reads anything that is no brace as none', () => {
    for (const json of [undefined, null, 4, 'a', [], [1, 2], {}, { from: 4 }, { from: 8, to: 4 }, { from: 4, to: 4 }, { from: -1, to: 4 }, { from: '1', to: 4 }]) {
      expect(braceFromJson(json, 120, 32), JSON.stringify(json)).toBeNull()
    }
  })

  it('is read off a score: none on a piece that never had one', () => {
    const score = createArrangementScore()
    expect(braceOf(score)).toBeNull()
    expect(playedBraceOf(score)).toBeNull()
    expect(playedKeyOf(score)).toBe('whole')

    const braced = { ...score, meta: { ...score.meta, [BRACE_META]: { from: 16, to: 24 } } }
    expect(braceOf(braced)).toEqual({ startSec: 8, endSec: 12 })
    expect(playedBraceOf(braced)).toEqual({ startSec: 8, endSec: 12 })
    expect(playedKeyOf(braced)).toBe('16:24')
  })

  it('does not play with the loop off: the timeline then runs through from end to end', () => {
    const score = createArrangementScore()
    const off = {
      ...score,
      meta: { ...score.meta, [BRACE_META]: { from: 16, to: 24 } },
      transport: { ...score.transport, loop: { ...score.transport.loop, enabled: false } },
    }
    expect(braceOf(off)).toEqual({ startSec: 8, endSec: 12 })
    expect(playedBraceOf(off)).toBeNull()
    expect(playedKeyOf(off)).toBe('whole')
  })

  it('tells two braces apart by more than float dust', () => {
    expect(sameBrace(null, null)).toBe(true)
    expect(sameBrace(null, { startSec: 0, endSec: 4 })).toBe(false)
    expect(sameBrace({ startSec: 8, endSec: 12 }, { startSec: 8 + 1e-9, endSec: 12 - 1e-9 })).toBe(true)
    expect(sameBrace({ startSec: 8, endSec: 12 }, { startSec: 8, endSec: 12.01 })).toBe(false)
  })
})

describe('the loop that plays', () => {
  it('is the whole piece until a brace is said, and every time is then itself', () => {
    expect(playedLoop()).toBeNull()
    expect(loopFromSec()).toBe(0)
    expect(loopSpanSec()).toBe(LOOP_LENGTH_SEC)
    expect(loopToSec()).toBe(LOOP_LENGTH_SEC)
    expect(pieceSecOf(5)).toBe(5)
    expect(loopSecOf(5)).toBe(5)
    expect(inPlayedLoop(5)).toBe(true)
    expect(DEFAULT_BPM).toBe(120)
  })

  it('counts from the brace\'s start under a brace', () => {
    setPlayedLoop({ startSec: 8, endSec: 12 })
    expect(loopFromSec()).toBe(8)
    expect(loopSpanSec()).toBe(4)
    expect(loopToSec()).toBe(12)
    expect(pieceSecOf(0)).toBe(8)
    expect(pieceSecOf(3.5)).toBe(11.5)
    expect(loopSecOf(9)).toBe(1)
    expect(loopSecOf(11.99)).toBeCloseTo(3.99)
  })

  it('has no place for a time outside the brace: that is the brace\'s start', () => {
    setPlayedLoop({ startSec: 8, endSec: 12 })
    for (const sec of [0, 7.99, 8, 12, 20]) expect(loopSecOf(sec), `${sec}`).toBe(0)
    expect(inPlayedLoop(7.99)).toBe(false)
    expect(inPlayedLoop(8)).toBe(true)
    expect(inPlayedLoop(11.99)).toBe(true)
    expect(inPlayedLoop(12)).toBe(false)
  })

  it('places a time in a brace handed to it, with nothing said', () => {
    expect(secInLoop(null, 20)).toBe(20)
    expect(secInLoop({ startSec: 8, endSec: 12 }, 9.5)).toBe(1.5)
    expect(secInLoop({ startSec: 8, endSec: 12 }, 20)).toBe(0)
    expect(playedLoop()).toBeNull()
  })
})
