import { afterEach, describe, expect, it } from 'vitest'

import { DEFAULT_SIGNATURE, setFieldTime } from '@/audio/tempo'

import { NO_SELECTION, selectAll, selectOnly, selectedIds } from './stroke-selection'
import {
  SPLIT_SHORTEST,
  selectionAfterSplit,
  splitAsides,
  splitHeld,
  splitNote,
  splitPlaceSec,
  splitRefusal,
  splitStrokesAt,
} from './stroke-split'
import { MIN_CLIP_SEC, clipEndSec } from './timeline-clips'
import { createSampleRegion, type SampleRegion } from './timeline-model'

/** A stroke of a 6 s sound, 6 s long unless told otherwise. */
function stroke(id: string, startSec: number, overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 1, name: id.toUpperCase(), url: '/u', startSec }),
    id,
    durationSec: 6,
    sourceDurationSec: 6,
    ...overrides,
  }
}

// `a` 2..8 s and `b` 4..10 s lie over each other on other rows; `c` 20..26 s is by itself.
const FIELD = [stroke('a', 2), stroke('b', 4, { row: 6, sampleId: 2 }), stroke('c', 20)]

describe('splitStrokesAt', () => {
  it('cuts every stroke the place lies on, whatever its sound and its row, and leaves the others', () => {
    const { strokes, cut } = splitStrokesAt(FIELD, 5)
    expect(cut.map(({ of }) => of.id)).toEqual(['a', 'b'])
    // Each stroke's pieces stand where it stood in the order, the first under its id.
    expect(strokes.map((each) => [each.id.length > 1 ? 'new' : each.id, each.startSec, each.durationSec])).toEqual([
      ['a', 2, 3],
      ['new', 5, 3],
      ['b', 4, 1],
      ['new', 5, 5],
      ['c', 20, 6],
    ])
    // The stroke that was not cut is the same stroke.
    expect(strokes[4]).toBe(FIELD[2])
    expect(new Set(strokes.map((each) => each.id)).size).toBe(5)
  })

  it('cuts only the strokes it is about, of those the place lies on', () => {
    const { strokes, cut } = splitStrokesAt(FIELD, 5, new Set(['b', 'c']))
    expect(cut.map(({ of }) => of.id)).toEqual(['b'])
    expect(strokes).toHaveLength(4)
    expect(strokes[0]).toBe(FIELD[0])
  })

  it('gives the field back as it was when nothing is cut: no step for undo to take back', () => {
    for (const at of [0, 2, 10, 15, 26, 30]) {
      const outcome = splitStrokesAt(FIELD, at)
      expect(outcome.cut, `at ${at}`).toEqual([])
      expect(outcome.strokes, `at ${at}`).toBe(FIELD)
    }
    expect(splitStrokesAt(FIELD, 5, new Set(['c'])).strokes).toBe(FIELD)
    expect(splitStrokesAt(FIELD, 5, new Set()).strokes).toBe(FIELD)
  })
})

describe('selectionAfterSplit', () => {
  it('gives a selected stroke\'s place to the part after the cut, so the next cut and Delete are about what is left', () => {
    const { cut } = splitStrokesAt(FIELD, 5, new Set(['a']))
    const after = cut[0].pieces[1].id
    expect(selectionAfterSplit(selectOnly('a'), cut)).toEqual(selectOnly(after))
  })

  it('leaves a stroke that was not selected unselected for having been cut: the arrows still move the playhead', () => {
    const { cut } = splitStrokesAt(FIELD, 5)
    expect(selectionAfterSplit(NO_SELECTION, cut)).toBe(NO_SELECTION)
    // And one selected that was not cut stays as it is.
    const kept = selectOnly('c')
    expect(selectionAfterSplit(kept, cut)).toBe(kept)
  })

  it('keeps the others of several selected, and the one picked last is still picked last, as its piece at the cut', () => {
    const { cut } = splitStrokesAt(FIELD, 5)
    const [afterA, afterB] = cut.map(({ pieces }) => pieces[1].id)
    // `a` picked last: its piece is.
    const next = selectionAfterSplit(selectAll(['c', 'b', 'a']), cut)
    expect(selectedIds(next)).toEqual(['c', afterB, afterA])
    expect(next.id).toBe(afterA)
    // `c`, which was not cut, picked last: it still is.
    expect(selectionAfterSplit(selectAll(['a', 'b', 'c']), cut).id).toBe('c')
  })

  it('selects the one piece after the cut of a stroke cut inside a repeat of its sound', () => {
    // 4..20 s of a 6 s sound entered 1 s in: cut 2 s into its second repeat.
    const round = stroke('r', 4, { offsetSec: 1, durationSec: 16 })
    const { strokes, cut } = splitStrokesAt([round], 11)
    expect(strokes).toHaveLength(2)
    expect(cut[0].pieces).toHaveLength(2)
    const after = cut[0].pieces[1]
    expect(after).toMatchObject({ startSec: 11, durationSec: 9, offsetSec: 1, phaseSec: 2 })
    const next = selectionAfterSplit(selectOnly('r'), cut)
    expect(selectedIds(next)).toEqual([after.id])
    expect(next.id).toBe(after.id)
  })
})

describe('why nothing was cut', () => {
  it('tells a place that is not on the stroke from one too near its end, and from a sound still loading', () => {
    const [a] = FIELD
    expect(splitHeld(a, 1)).toBe('away')
    expect(splitHeld(a, 2)).toBe('away')
    expect(splitHeld(a, 8)).toBe('away')
    expect(splitHeld(a, 2 + MIN_CLIP_SEC / 2)).toBe('edge')
    expect(splitHeld(a, 8 - MIN_CLIP_SEC / 2)).toBe('edge')
    expect(splitHeld({ ...a, sourceDurationSec: null }, 5)).toBe('loading')
  })

  it('says no stroke lies under the playhead, and how to put it on one', () => {
    expect(splitRefusal(FIELD, 15, null)).toBe('No stroke lies under the playhead. A click on the ruler over a stroke puts it there.')
    expect(splitRefusal([], 15, null)).toMatch(/^No stroke lies under the playhead\./)
  })

  it('says the playhead is not on the selected stroke, or on none of several', () => {
    expect(splitRefusal(FIELD, 15, new Set(['a']))).toBe('The playhead is not on the selected stroke. A click on the ruler over a stroke puts it there.')
    expect(splitRefusal(FIELD, 15, new Set(['a', 'b']))).toMatch(/^The playhead is not on a selected stroke\./)
    // Another stroke lies there, but it is not the one selected.
    expect(splitRefusal(FIELD, 22, new Set(['a']))).toMatch(/^The playhead is not on the selected stroke\./)
  })

  it('says a cut at a stroke\'s very end leaves a piece too short, and how short one may be', () => {
    expect(SPLIT_SHORTEST).toBe('50 ms')
    expect(splitRefusal(FIELD, 26 - MIN_CLIP_SEC / 2, null)).toBe('The playhead is at the very end of "C": a piece is 50 ms long at the least.')
    const twins = [stroke('a', 2), stroke('b', 2, { row: 6 })]
    expect(splitRefusal(twins, 2 + MIN_CLIP_SEC / 2, null)).toMatch(/at the very end of these strokes/)
  })

  it('says a stroke whose sound is not there yet is still loading', () => {
    const loading = [stroke('a', 2, { sourceDurationSec: null })]
    expect(splitRefusal(loading, 5, null)).toBe('"A" is still loading: it can be split once its sound is there.')
  })

  it('says it of the place a menu was asked for without the way to the ruler, which is the key\'s', () => {
    expect(splitRefusal(FIELD, 26 - MIN_CLIP_SEC / 2, new Set(['c']), 'that place')).toBe('That place is at the very end of "C": a piece is 50 ms long at the least.')
    expect(splitRefusal(FIELD, 15, new Set(['a']), 'that place')).toBe('That place is not on the selected stroke.')
  })
})

describe('what a cut did, as it is said', () => {
  it('names the one stroke, or counts them', () => {
    expect(splitNote(splitStrokesAt(FIELD, 22))).toBe('"C" is split at the playhead.')
    expect(splitNote(splitStrokesAt(FIELD, 5))).toBe('2 strokes are split at the playhead.')
    expect(splitNote(splitStrokesAt(FIELD, 22), 'that place')).toBe('"C" is split at that place.')
  })

  it('says the same of a stroke that repeats its sound, cut inside a repeat or on one: it is one cut', () => {
    const round = stroke('r', 4, { offsetSec: 1, durationSec: 16 })
    expect(splitNote(splitStrokesAt([round], 11))).toBe('"R" is split at the playhead.')
    expect(splitNote(splitStrokesAt([round], 9))).toBe('"R" is split at the playhead.')
  })

  it('says what of a cut is heard after all: a fade it fell inside, a stroke left to chance', () => {
    expect(splitAsides(splitStrokesAt(FIELD, 5))).toEqual([])
    const faded = [stroke('a', 2, { fadeInSec: 2, fadeOutSec: 2 })]
    // 3 s in: clear of both fades.
    expect(splitAsides(splitStrokesAt(faded, 5))).toEqual([])
    for (const at of [3, 7]) {
      expect(splitNote(splitStrokesAt(faded, at)), `at ${at}`).toBe('"A" is split at the playhead. A fade the cut fell inside ends at the cut now.')
    }
    const chancy = [stroke('a', 2, { chance: 0.5 })]
    expect(splitNote(splitStrokesAt(chancy, 5))).toBe('"A" is split at the playhead. Each piece is left to chance by itself.')
  })

  describe('a cross-fade, which is made from how strokes on a row overlap', () => {
    const RECROSSED = 'The pieces cross-fade with the strokes on their rows otherwise than the stroke did.'
    // `a` 2..8 s and `b` 6..12 s share a row: they cross-fade over 6..8 s.
    const crossing = [stroke('a', 2), stroke('b', 6)]
    // `long` 2..14 s with `short` 6..8 s inside it on its row: no cross-fade.
    const inside = [stroke('long', 2, { durationSec: 12, sourceDurationSec: 12 }), stroke('short', 6, { durationSec: 2 })]

    it('is as it was for a cut clear of it', () => {
      for (const at of [4, 5.9]) {
        const outcome = splitStrokesAt(crossing, at)
        expect(outcome.cut.map(({ of }) => of.id), `at ${at}`).toEqual(['a'])
        expect(outcome.recrossed, `at ${at}`).toBe(false)
        expect(splitAsides(outcome), `at ${at}`).toEqual([])
      }
      expect(splitStrokesAt(crossing, 10).recrossed).toBe(false)
      // Strokes on other rows never cross-fade.
      expect(splitStrokesAt(FIELD, 5).recrossed).toBe(false)
    })

    it('is said to be another for a cut inside it, of both strokes or of one', () => {
      for (const only of [null, new Set(['a']), new Set(['b'])]) {
        const outcome = splitStrokesAt(crossing, 7, only)
        expect(outcome.recrossed).toBe(true)
        expect(splitAsides(outcome)).toEqual([RECROSSED])
      }
      expect(splitNote(splitStrokesAt(crossing, 7))).toBe(`2 strokes are split at the playhead. ${RECROSSED}`)
    })

    it('is said to have come where a stroke lay inside a longer one and only one of the two is cut through', () => {
      // Both cut where they lie over each other: the short pieces still lie inside the long ones.
      expect(splitStrokesAt(inside, 7).recrossed).toBe(false)
      // The long one alone: the short one now runs past the end of a piece, and into the next.
      expect(splitStrokesAt(inside, 7, new Set(['long'])).recrossed).toBe(true)
      // The short one alone still lies inside the long one, in two.
      expect(splitStrokesAt(inside, 7, new Set(['short'])).recrossed).toBe(false)
      // The long one cut clear of the short one.
      expect(splitStrokesAt(inside, 10).recrossed).toBe(false)
    })

    it('is not counted for a fade of the stroke\'s own that the cut fell inside', () => {
      const faded = [stroke('a', 2, { fadeInSec: 2, fadeOutSec: 2 })]
      expect(splitStrokesAt(faded, 3).recrossed).toBe(false)
      expect(splitStrokesAt(faded, 7).recrossed).toBe(false)
    })

    it('says nothing where nothing is cut', () => {
      expect(splitStrokesAt(crossing, 0.5).recrossed).toBe(false)
    })
  })
})

describe('splitPlaceSec', () => {
  afterEach(() => setFieldTime('time', DEFAULT_SIGNATURE))
  const [a] = FIELD

  it('cuts right under the pointer in a piece read by time, which draws no grid', () => {
    expect(splitPlaceSec(a, 5.13, 0.5)).toBe(5.13)
  })

  it('cuts on the nearest line of the grid in a piece read by BPM, and under the pointer with the snap let go of', () => {
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    expect(splitPlaceSec(a, 5.13, 0.5)).toBe(5)
    expect(splitPlaceSec(a, 5.4, 0.5)).toBe(5.5)
    expect(splitPlaceSec(a, 5.13, 0)).toBe(5.13)
  })

  it('cuts under the pointer where the nearest line is not inside the stroke, so a short stroke can still be cut', () => {
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    // The nearest line is the stroke's own start, or its end.
    expect(splitPlaceSec(a, 2.2, 0.5)).toBe(2.2)
    expect(splitPlaceSec(a, 7.9, 0.5)).toBe(7.9)
    // A stroke between two lines of a bar's grid.
    const short = stroke('s', 4.25, { durationSec: 1 })
    expect(clipEndSec(short)).toBe(5.25)
    expect(splitPlaceSec(short, 4.8, 2)).toBe(4.8)
  })
})
