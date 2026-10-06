import { describe, expect, it } from 'vitest'

import { ANSWER_BEATS, CALL_SHAPES, answerAsCall, callFromKey, chordTones, inLoop, meets, scaleNote } from './answer'

const C_MAJOR = { root: 0, scale: 'major' } as const
const A_MINOR = { root: 9, scale: 'minor' } as const

describe('the call made by rule', () => {
  it('walks the notes of the key\'s own chord, in the middle of the keys', () => {
    expect(chordTones(C_MAJOR, 0)).toEqual([60, 64, 67, 72])
    expect(chordTones(A_MINOR, 0)).toEqual([57, 60, 64, 69])
  })

  it('takes the chord that sounds: the fourth of C is F, the sixth comes down to A', () => {
    expect(chordTones(C_MAJOR, 3)).toEqual([65, 69, 72, 77])
    expect(chordTones(C_MAJOR, 5)).toEqual([57, 60, 64, 69])
  })

  it('stays in a scale of five notes', () => {
    const lock = { root: 2, scale: 'minor-pentatonic' } as const
    for (const tone of chordTones(lock, 0)) expect([0, 3, 5, 7, 10]).toContain((tone - 2) % 12)
    expect(scaleNote(lock, 5)).toBe(scaleNote(lock, 0) + 12)
  })

  it('fills the length it is given and never runs past it', () => {
    for (let round = 0; round < CALL_SHAPES.length; round += 1) {
      const call = callFromKey(C_MAJOR, 0, round, 2)
      const last = call[call.length - 1]!
      expect(call[0]!.atSec).toBe(0)
      expect(last.atSec + last.durationSec).toBeLessThanOrEqual(2)
      expect(last.atSec + last.durationSec).toBeGreaterThan(1.7)
    }
  })

  it('is the same for the same key, chord and round, and another the round after', () => {
    expect(callFromKey(C_MAJOR, 0, 1, 2)).toEqual(callFromKey(C_MAJOR, 0, 1, 2))
    expect(callFromKey(C_MAJOR, 0, 1, 2)).not.toEqual(callFromKey(C_MAJOR, 0, 2, 2))
    expect(callFromKey(C_MAJOR, 0, CALL_SHAPES.length, 2)).toEqual(callFromKey(C_MAJOR, 0, 0, 2))
  })

  it('has shapes of eight steps each', () => {
    for (const shape of CALL_SHAPES) expect(shape.reduce((sum, [, steps]) => sum + steps, 0)).toBe(8)
    expect(ANSWER_BEATS).toEqual([2, 4, 8])
  })
})

describe('an answer as the next call', () => {
  it('starts on its first note and ends inside the length', () => {
    const call = answerAsCall(
      [
        { note: 64, atSec: 0.5, durationSec: 0.4 },
        { note: 67, atSec: 1.6, durationSec: 3 },
        { note: 72, atSec: 2.4, durationSec: 0.2 },
      ],
      2,
    )
    expect(call).toEqual([
      { note: 64, atSec: 0, durationSec: 0.4 },
      { note: 67, atSec: 1.1, durationSec: expect.closeTo(0.9, 6) },
    ])
  })

  it('is nothing when nothing was played', () => {
    expect(answerAsCall([], 2)).toEqual([])
  })
})

describe('stretches in a loop', () => {
  it('is one piece inside the loop and two past its end', () => {
    expect(inLoop({ startSec: 4, durationSec: 2 }, 32)).toEqual([{ startSec: 4, durationSec: 2 }])
    expect(inLoop({ startSec: 31, durationSec: 2 }, 32)).toEqual([
      { startSec: 31, durationSec: 1 },
      { startSec: 0, durationSec: 1 },
    ])
    expect(inLoop({ startSec: 40, durationSec: 2 }, null)).toEqual([{ startSec: 40, durationSec: 2 }])
  })

  it('meets another where they share time, not where they only touch', () => {
    expect(meets({ startSec: 1, durationSec: 2 }, [{ startSec: 2.5, durationSec: 1 }])).toBe(true)
    expect(meets({ startSec: 1, durationSec: 2 }, [{ startSec: 3, durationSec: 1 }])).toBe(false)
    expect(meets({ startSec: 1, durationSec: 2 }, [])).toBe(false)
  })
})
