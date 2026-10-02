import { describe, expect, it } from 'vitest'
import { createPickTurns } from './pick-turns'

describe('pick turns', () => {
  it('keeps the turn with the one pick there is', () => {
    const turns = createPickTurns()
    const only = turns.take()
    expect(only()).toBe(true)
  })

  it('hands the turn to a later pick, for good', () => {
    const turns = createPickTurns()
    const preset = turns.take()
    const picker = turns.take()
    // The preset's load ends after the picker's pick was made: it has no say.
    expect(preset()).toBe(false)
    expect(picker()).toBe(true)
    const third = turns.take()
    expect(picker()).toBe(false)
    expect(third()).toBe(true)
  })
})
