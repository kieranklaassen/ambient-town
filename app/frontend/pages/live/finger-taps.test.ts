import { describe, expect, it } from 'vitest'

import {
  FINGER_TAP_LAND_MS,
  FINGER_TAP_MS,
  FINGER_TAP_SLOP_PX,
  fingerTapOver,
  joinFingerTap,
  liftFingerTap,
  startFingerTap,
  strayFingerTap,
} from './finger-taps'

describe('Fingers tapped together', () => {
  it('undo with two, once the second of them has lifted', () => {
    const tap = startFingerTap(1000, 1, 2)
    expect(liftFingerTap(tap, 1, 1100)).toBeNull()
    expect(fingerTapOver(tap)).toBe(false)
    expect(liftFingerTap(tap, 2, 1120)).toBe('undo')
    expect(fingerTapOver(tap)).toBe(true)
  })

  it('redo with three that land together', () => {
    const tap = startFingerTap(1000, 1, 2)
    joinFingerTap(tap, 3, 1000 + FINGER_TAP_LAND_MS)
    expect(liftFingerTap(tap, 3, 1300)).toBeNull()
    expect(liftFingerTap(tap, 1, 1310)).toBeNull()
    expect(liftFingerTap(tap, 2, 1320)).toBe('redo')
  })

  it('are no tap when the third comes late, or after one of the two has lifted', () => {
    const late = startFingerTap(1000, 1, 2)
    joinFingerTap(late, 3, 1001 + FINGER_TAP_LAND_MS)
    liftFingerTap(late, 1, 1300)
    liftFingerTap(late, 2, 1300)
    expect(liftFingerTap(late, 3, 1300)).toBeNull()

    const after = startFingerTap(1000, 1, 2)
    liftFingerTap(after, 1, 1050)
    joinFingerTap(after, 3, 1060)
    liftFingerTap(after, 2, 1100)
    expect(liftFingerTap(after, 3, 1100)).toBeNull()
    expect(fingerTapOver(after)).toBe(true)
  })

  it('are no tap with four', () => {
    const tap = startFingerTap(1000, 1, 2)
    joinFingerTap(tap, 3, 1010)
    joinFingerTap(tap, 4, 1020)
    for (const id of [1, 2, 3]) liftFingerTap(tap, id, 1100)
    expect(liftFingerTap(tap, 4, 1100)).toBeNull()
  })

  it('are no tap once one has moved from where it landed: that is a pinch, or a swipe', () => {
    const tap = startFingerTap(1000, 1, 2)
    strayFingerTap(tap, 1, FINGER_TAP_SLOP_PX)
    expect(tap.broken).toBe(false)
    strayFingerTap(tap, 2, FINGER_TAP_SLOP_PX + 1)
    liftFingerTap(tap, 1, 1100)
    expect(liftFingerTap(tap, 2, 1100)).toBeNull()
  })

  it('are no tap when they stay: a hand laid on the field', () => {
    const tap = startFingerTap(1000, 1, 2)
    liftFingerTap(tap, 1, 1000 + FINGER_TAP_MS)
    expect(liftFingerTap(tap, 2, 1001 + FINGER_TAP_MS)).toBeNull()
    const quick = startFingerTap(1000, 1, 2)
    liftFingerTap(quick, 1, 1000 + FINGER_TAP_MS)
    expect(liftFingerTap(quick, 2, 1000 + FINGER_TAP_MS)).toBe('undo')
  })

  it('are no tap when the system takes one back', () => {
    const tap = startFingerTap(1000, 1, 2)
    liftFingerTap(tap, 1, 1100, true)
    expect(liftFingerTap(tap, 2, 1100)).toBeNull()
  })

  it('hear nothing of a finger that is none of them, and a finger only once', () => {
    const tap = startFingerTap(1000, 1, 2)
    strayFingerTap(tap, 9, 500)
    expect(liftFingerTap(tap, 9, 1100)).toBeNull()
    joinFingerTap(tap, 2, 1500)
    expect(tap.fingers).toBe(2)
    liftFingerTap(tap, 1, 1100)
    expect(liftFingerTap(tap, 1, 1100)).toBeNull()
    expect(liftFingerTap(tap, 2, 1100)).toBe('undo')
  })
})
