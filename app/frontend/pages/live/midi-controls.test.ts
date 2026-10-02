import { describe, expect, it } from 'vitest'

import { KEEP_CONTROLLERS, keepPedalPressed } from './midi-controls'

describe('keepPedalPressed', () => {
  it('counts a pedal going down once, until it has come up', () => {
    const down = new Set<number>()
    expect(keepPedalPressed(down, 66, 127)).toBe(true)
    // A pedal that sends its travel says it is down many times.
    expect(keepPedalPressed(down, 66, 127)).toBe(false)
    expect(keepPedalPressed(down, 66, 90)).toBe(false)
    expect(keepPedalPressed(down, 66, 0)).toBe(false)
    expect(keepPedalPressed(down, 66, 64)).toBe(true)
  })

  it('tells the middle pedal from the left one', () => {
    const down = new Set<number>()
    expect(KEEP_CONTROLLERS).toEqual([66, 67])
    expect(keepPedalPressed(down, 66, 127)).toBe(true)
    expect(keepPedalPressed(down, 67, 127)).toBe(true)
    expect(keepPedalPressed(down, 67, 10)).toBe(false)
    expect(keepPedalPressed(down, 66, 127)).toBe(false)
  })
})
