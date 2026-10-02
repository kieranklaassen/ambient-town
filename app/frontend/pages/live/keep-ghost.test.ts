import { describe, expect, it } from 'vitest'

import { GHOST_MIN_PITCH_SPAN, ghostNoteBoxes } from './keep-ghost'

const note = (pitch: number, startSec: number, durationSec: number) => ({ pitch, startSec, durationSec, gain: 0.5 })

describe('ghostNoteBoxes', () => {
  it('draws time at the timeline\'s scale and higher notes higher', () => {
    const boxes = ghostNoteBoxes(
      { notes: [note(60, 0.5, 1), note(72, 2, 0.5)], pitches: [60, 72] },
      40,
      200,
      40,
    )
    expect(boxes).toHaveLength(2)
    expect(boxes[0]).toMatchObject({ x: 20, width: 40 })
    expect(boxes[1]).toMatchObject({ x: 80, width: 20 })
    expect(boxes[1]!.y).toBeLessThan(boxes[0]!.y)
    for (const box of boxes) {
      expect(box.y).toBeGreaterThanOrEqual(0)
      expect(box.y + box.height).toBeLessThanOrEqual(40)
    }
  })

  it('puts a single held note in the middle, as a line', () => {
    const [box] = ghostNoteBoxes({ notes: [note(64, 0, 4)], pitches: [64, 64] }, 10, 40, 40)
    expect(box!.height).toBeLessThan(40 / (GHOST_MIN_PITCH_SPAN - 4))
    expect(box!.y + box!.height / 2).toBeGreaterThan(14)
    expect(box!.y + box!.height / 2).toBeLessThan(26)
  })

  it('keeps every mark inside the ghost, and a note just struck visible', () => {
    const boxes = ghostNoteBoxes(
      { notes: [note(60, 1.99, 0), note(61, 0, 99)], pitches: [60, 61] },
      50,
      100,
      40,
    )
    expect(boxes[0]!.x).toBeLessThanOrEqual(99)
    expect(boxes[0]!.width).toBeGreaterThan(0)
    expect(boxes[1]!.x + boxes[1]!.width).toBeLessThanOrEqual(100)
  })

  it('draws nothing for a channel that is not played with notes', () => {
    expect(ghostNoteBoxes({ notes: [], pitches: null }, 40, 200, 40)).toEqual([])
  })
})
