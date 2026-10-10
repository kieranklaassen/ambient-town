import { describe, expect, it } from 'vitest'

import { DEFAULT_PERFORM_ROWS } from './workstation-layout'
import { PLAIN_DECK_ROWS, deckSize, type DeckSize } from './perform-size'

/** A bar this many rows tall and cells wide, which is known to be taller than the plain deck's. */
function sized(rows: number, cols: number): DeckSize {
  const size = deckSize(rows, cols)
  if (!size) throw new Error(`a bar of ${rows} rows and ${cols} cells keeps the plain deck`)
  return size
}

// The bar of a window 1440 wide with the info view beside it, one 1800 wide, and one 1280 wide.
const LAPTOP = 60
const DESK = 78
const SMALL = 52

describe('the plain deck', () => {
  it('is kept in a bar of ten rows and fewer, whatever its width', () => {
    for (const rows of [1, 2, 6, 8, PLAIN_DECK_ROWS]) {
      for (const cols of [36, SMALL, LAPTOP, DESK, 120]) expect(deckSize(rows, cols), `${rows} by ${cols}`).toBeNull()
    }
  })

  it('is kept under a finger, where every cell is 40px already, however tall the bar', () => {
    for (const rows of [11, DEFAULT_PERFORM_ROWS, 40]) expect(deckSize(rows, DESK, true)).toBeNull()
  })

  it('is kept in a bar too narrow for the blocks side by side, where they are stacked', () => {
    expect(deckSize(DEFAULT_PERFORM_ROWS, 35)).toBeNull()
    expect(deckSize(DEFAULT_PERFORM_ROWS, 16)).toBeNull()
    expect(deckSize(DEFAULT_PERFORM_ROWS, 36)).not.toBeNull()
  })

  it('is kept before the bar is measured', () => {
    expect(deckSize(DEFAULT_PERFORM_ROWS, 0)).toBeNull()
    expect(deckSize(Number.NaN, LAPTOP)).toBeNull()
  })
})

describe('the pads of a taller bar', () => {
  it('are larger at the height the bar starts at: a scene four cells, a sound and a cue three', () => {
    const size = sized(DEFAULT_PERFORM_ROWS, LAPTOP)
    expect(size.bodyRows).toBe(18)
    expect(size).toMatchObject({ scene: 4, sound: 3, cue: 3 })
  })

  it('step up by whole cells as the bar grows, and never back down', () => {
    let last = sized(11, LAPTOP)
    expect(last).toMatchObject({ scene: 3, sound: 2, cue: 2 })
    for (let rows = 12; rows <= 40; rows += 1) {
      const size = sized(rows, LAPTOP)
      for (const pad of ['scene', 'sound', 'cue'] as const) {
        expect(Number.isInteger(size[pad]), `${pad} at ${rows}`).toBe(true)
        expect(size[pad], `${pad} at ${rows}`).toBeGreaterThanOrEqual(last[pad])
        expect(size[pad] - last[pad], `${pad} at ${rows}`).toBeLessThanOrEqual(1)
      }
      last = size
    }
  })

  it('stop at a most: a scene at six cells, a sound at three, a cue at four', () => {
    expect(sized(40, DESK)).toMatchObject({ scene: 6, sound: 3, cue: 4 })
    expect(sized(200, DESK)).toMatchObject({ scene: 6, sound: 3, cue: 4 })
  })

  it('leave at least four rows of scenes and six of sounds and cues in sight once they have grown', () => {
    for (let rows = 11; rows <= 40; rows += 1) {
      const size = sized(rows, LAPTOP)
      if (size.scene > 3) expect(Math.floor(size.bodyRows / size.scene), `scenes at ${rows}`).toBeGreaterThanOrEqual(4)
      if (size.sound > 2) expect(Math.floor(size.bodyRows / size.sound), `sounds at ${rows}`).toBeGreaterThanOrEqual(6)
      if (size.cue > 2) expect(Math.floor(size.bodyRows / size.cue), `cues at ${rows}`).toBeGreaterThanOrEqual(6)
    }
  })

  it('show more of each list than the plain deck did, at every height', () => {
    // The plain deck in ten rows: two rows of scenes, four of sounds, four of cues.
    for (let rows = 11; rows <= 40; rows += 1) {
      const size = sized(rows, LAPTOP)
      expect(size.bodyRows / size.scene, `scenes at ${rows}`).toBeGreaterThan(2.5)
      expect(size.bodyRows / size.sound, `sounds at ${rows}`).toBeGreaterThan(4)
      expect(size.bodyRows / size.cue, `cues at ${rows}`).toBeGreaterThan(4)
    }
  })

  it('count the rows the head takes: two in a bar under 45 cells', () => {
    expect(sized(DEFAULT_PERFORM_ROWS, 45).bodyRows).toBe(18)
    expect(sized(DEFAULT_PERFORM_ROWS, 44).bodyRows).toBe(17)
    // A row fewer is a step later: the sounds are still two cells there.
    expect(sized(DEFAULT_PERFORM_ROWS, 44)).toMatchObject({ scene: 4, sound: 2, cue: 2 })
  })

  it('are no narrower than a name asks: a grown scene pad 104px, a grown cue 90px', () => {
    expect(sized(11, LAPTOP)).toMatchObject({ sceneColPx: 96, cueColPx: 80 })
    expect(sized(DEFAULT_PERFORM_ROWS, LAPTOP)).toMatchObject({ sceneColPx: 104, cueColPx: 90 })
  })
})

describe('the pad for Energy and Tone', () => {
  it('is a square as tall as the block, with the knobs beside it, where the bar is wide', () => {
    const size = sized(DEFAULT_PERFORM_ROWS, DESK)
    expect(size).toMatchObject({ knobs: 'beside', pad: 18, padPx: 344, knobPx: 44, knobGapPx: 12 })
    // The block's eighteen rows, less the 8px of margin over and under the square.
    expect(size.padPx).toBe(size.bodyRows * 20 - 16)
  })

  it('has the knobs in a row under it where that leaves the larger square', () => {
    // A bar of 60 cells gives the dials 16: a square of 12 with the knobs beside it, or of 14 with them under it.
    expect(sized(DEFAULT_PERFORM_ROWS, LAPTOP)).toMatchObject({ knobs: 'under', pad: 14, padPx: 264, knobPx: 44, knobGapPx: 16 })
    expect(sized(DEFAULT_PERFORM_ROWS, SMALL)).toMatchObject({ knobs: 'under', pad: 12, padPx: 224, knobPx: 44 })
  })

  it('grows a cell a row from the plain deck on, with the knobs beside it as they were', () => {
    expect(sized(11, LAPTOP)).toMatchObject({ knobs: 'beside', pad: 9, padPx: 164, knobPx: 28 })
    expect(sized(12, LAPTOP)).toMatchObject({ knobs: 'beside', pad: 10, padPx: 184, knobPx: 36 })
    expect(sized(14, LAPTOP)).toMatchObject({ knobs: 'beside', pad: 12, padPx: 224, knobPx: 36 })
  })

  it('never shrinks as the bar is dragged taller, and is never smaller than the plain deck has it', () => {
    for (const cols of [36, 44, 45, SMALL, LAPTOP, DESK, 100]) {
      let last = 8
      for (let rows = 11; rows <= 40; rows += 1) {
        const { pad } = sized(rows, cols)
        expect(pad, `${rows} by ${cols}`).toBeGreaterThanOrEqual(last)
        last = pad
      }
    }
  })

  it('always fits the block: the square under the label, and the knobs beside or under it', () => {
    for (const cols of [36, 44, 45, SMALL, LAPTOP, DESK, 100]) {
      for (let rows = 11; rows <= 40; rows += 1) {
        const size = sized(rows, cols)
        const where = `${rows} by ${cols}`
        if (size.knobs === 'beside') {
          expect(size.pad, where).toBeLessThanOrEqual(size.bodyRows)
          // Three knobs, each with its name over it, down the pad's height.
          expect(3 * (size.knobPx + 22) + 2 * size.knobGapPx, where).toBeLessThanOrEqual(size.pad * 20)
        } else {
          expect(size.pad + 4, where).toBeLessThanOrEqual(size.bodyRows)
          // Three knobs across the pad's width.
          expect(3 * (size.knobPx + 12) + 2 * size.knobGapPx, where).toBeLessThanOrEqual(size.padPx)
        }
        expect(size.knobGapPx, where).toBeGreaterThanOrEqual(0)
      }
    }
  })

  it('stops at twenty cells, however large the bar', () => {
    expect(sized(40, 100).pad).toBe(20)
    expect(sized(40, 200).pad).toBe(20)
  })

  it('leaves the other three blocks their room: the dials are never more than what is over, or twelve cells', () => {
    for (const cols of [36, 45, SMALL, LAPTOP, DESK]) {
      for (let rows = 11; rows <= 40; rows += 1) {
        const size = sized(rows, cols)
        const width = size.knobs === 'beside' ? size.pad + 4 : size.pad
        expect(width, `${rows} by ${cols}`).toBeLessThanOrEqual(Math.max(12, cols - 44))
      }
    }
  })
})
