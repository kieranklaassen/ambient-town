import { describe, expect, it } from 'vitest'

import {
  carriedNote,
  carryLifted,
  carveRange,
  changeRange,
  copyRange,
  copyStrokes,
  cropRange,
  cutsInto,
  duplicateRange,
  liftRange,
  partBoxes,
  partNote,
  rangeOfSelection,
  endsWithLoop,
  carryRoom,
  heldInRoom,
  partLength,
  partOn,
  partWords,
  pasteCopied,
  rangeCovers,
  rangeOf,
  rangeOnField,
  rangeRefusal,
  rangeStamp,
  removeRange,
  resizeRange,
  strokesInBox,
  wholeRange,
} from './stroke-range'
import { MIN_CLIP_SEC, clipEndSec, effectiveFades, reverseClip } from './timeline-clips'
import { ROOM_ROWS, createSampleRegion, type SampleRegion } from './timeline-model'

const LOOP = 32

/** A stroke of a 6 s sound on rows 0 and 1, 6 s long unless told otherwise. */
function stroke(id: string, startSec: number, overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 1, name: id.toUpperCase(), url: '/u', startSec }),
    id,
    durationSec: 6,
    sourceDurationSec: 6,
    ...overrides,
  }
}

// `a` 2..8 s on rows 0 and 1; `b` 4..10 s of another sound on rows 6 and 7; `c` 20..26 s by itself on a's rows.
const A = stroke('a', 2)
const B = stroke('b', 4, { row: 6, sampleId: 2 })
const C = stroke('c', 20)
const FIELD = [A, B, C]

/** Each stroke as its id (or "new"), its start, its length and where it enters its sound. */
const shape = (strokes: readonly SampleRegion[], known: readonly string[] = ['a', 'b', 'c']) =>
  strokes.map((each) => [known.includes(each.id) ? each.id : 'new', each.startSec, each.durationSec, each.offsetSec])

/** No two strokes of one sound on one row lie into each other: nothing plays twice. */
function nothingDoubled(strokes: readonly SampleRegion[]): boolean {
  return strokes.every((one, index) =>
    strokes.every(
      (other, at) =>
        at <= index ||
        one.sampleId !== other.sampleId ||
        one.row !== other.row ||
        one.startSec >= clipEndSec(other) - 1e-9 ||
        other.startSec >= clipEndSec(one) - 1e-9,
    ),
  )
}

describe('partOn', () => {
  it('is what of the stroke lies between the two seconds, whichever way round they are given', () => {
    expect(partOn(A, 3, 5)).toEqual({ fromSec: 3, toSec: 5, whole: false })
    expect(partOn(A, 5, 3)).toEqual({ fromSec: 3, toSec: 5, whole: false })
    expect(partOn(A, 0, 5)).toEqual({ fromSec: 2, toSec: 5, whole: false })
    expect(partOn(A, 5, 30)).toEqual({ fromSec: 5, toSec: 8, whole: false })
    expect(partOn(A, 0, 30)).toEqual({ fromSec: 2, toSec: 8, whole: true })
  })

  it('takes an end nearer an end of the stroke than the shortest stroke to be that end', () => {
    expect(partOn(A, 2 + MIN_CLIP_SEC / 2, 5)).toEqual({ fromSec: 2, toSec: 5, whole: false })
    expect(partOn(A, 3, 8 - MIN_CLIP_SEC / 2)).toEqual({ fromSec: 3, toSec: 8, whole: false })
    expect(partOn(A, 2.01, 7.99)?.whole).toBe(true)
  })

  it('is nothing where less than the shortest stroke of it lies there', () => {
    expect(partOn(A, 0, 2)).toBeNull()
    expect(partOn(A, 0, 2 + MIN_CLIP_SEC / 2)).toBeNull()
    expect(partOn(A, 8 - MIN_CLIP_SEC / 2, 12)).toBeNull()
    expect(partOn(A, 5, 5 + MIN_CLIP_SEC / 2)).toBeNull()
    expect(partOn(A, 10, 12)).toBeNull()
  })
})

describe('rangeOf, strokesInBox, rangeOnField', () => {
  it('keeps only the strokes that have a part there, in the order of the field', () => {
    expect(rangeOf(FIELD, 9, 3, ['c', 'b', 'a'])).toEqual({ fromSec: 3, toSec: 9, ids: ['a', 'b'] })
    expect(rangeOf(FIELD, 12, 14, ['a', 'b', 'c'])).toBeNull()
    expect(rangeOf(FIELD, 3, 9, [])).toBeNull()
  })

  it('finds the strokes a box crosses: on any of its rows, between its seconds', () => {
    // From row 3 down to row 6 between 3 and 5 s: `b` on rows 6 and 7 is crossed, `a` on rows 0 and 1 is not.
    expect(strokesInBox(FIELD, 3, 5, 3, 6)).toEqual(['b'])
    // Dragged upwards, the rows are the same rows.
    expect(strokesInBox(FIELD, 3, 5, 6, 1)).toEqual(['a', 'b'])
    expect(strokesInBox(FIELD, 12, 14, 0, 23)).toEqual([])
  })

  it('lets go of the strokes that have left the field, and of itself when none is left', () => {
    const range = { fromSec: 3, toSec: 9, ids: ['a', 'b'] }
    expect(rangeOnField(range, FIELD)).toBe(range)
    expect(rangeOnField(range, [B, C])).toEqual({ fromSec: 3, toSec: 9, ids: ['b'] })
    expect(rangeOnField(range, [C])).toBeNull()
    expect(rangeOnField(null, FIELD)).toBeNull()
  })

  it('says whether it cuts into a stroke, and whether a place on a stroke is inside it', () => {
    expect(cutsInto({ fromSec: 3, toSec: 9, ids: ['a'] }, FIELD)).toBe(true)
    expect(cutsInto({ fromSec: 0, toSec: 12, ids: ['a', 'b'] }, FIELD)).toBe(false)
    const range = { fromSec: 3, toSec: 5, ids: ['a'] }
    expect(rangeCovers(range, A, 4)).toBe(true)
    expect(rangeCovers(range, A, 6)).toBe(false)
    expect(rangeCovers(range, B, 4.5)).toBe(false)
    expect(rangeCovers(null, A, 4)).toBe(false)
  })

  it('says where it lies on each stroke, and how far that can be carried', () => {
    const boxes = partBoxes(FIELD, { fromSec: 3, toSec: 9, ids: ['a', 'b'] })
    expect(boxes).toEqual([
      { id: 'a', fromSec: 3, toSec: 8, row: 0, rows: 2 },
      { id: 'b', fromSec: 4, toSec: 9, row: 6, rows: 2 },
    ])
    expect(partBoxes(FIELD, null)).toEqual([])
    const room = carryRoom(boxes, LOOP, ROOM_ROWS)
    expect(room).toEqual({ minSec: -3, maxSec: 23, minRows: 0, maxRows: 16 })
    expect(heldInRoom(room, 100, 3.4)).toEqual({ deltaSec: 23, deltaRows: 3 })
    expect(heldInRoom(room, -100, -100)).toEqual({ deltaSec: -3, deltaRows: 0 })
  })

  it('is let go of by any other selection than its own strokes', () => {
    const range = { fromSec: 3, toSec: 9, ids: ['a', 'b'] }
    expect(rangeOfSelection(range, [B, A], FIELD)).toBe(range)
    expect(rangeOfSelection(range, [A], FIELD)).toBeNull()
    expect(rangeOfSelection(range, [A, B, C], FIELD)).toBeNull()
    expect(rangeOfSelection(range, [A, C], FIELD)).toBeNull()
    // A stroke of it that has left the field is no longer part of it, nor of the selection.
    expect(rangeOfSelection(range, [B], [B, C])).toEqual({ fromSec: 3, toSec: 9, ids: ['b'] })
    expect(rangeOfSelection(null, [], FIELD)).toBeNull()
  })

  it('is stamped by where its strokes lie and what of their sound they play', () => {
    const range = { fromSec: 3, toSec: 5, ids: ['a', 'b'] }
    const stamp = rangeStamp(range, FIELD)
    // The order of the field, and strokes that are not its own, make no odds.
    expect(rangeStamp(range, [C, B, A])).toBe(stamp)
    expect(rangeStamp(range, [A, B, { ...C, startSec: 21 }])).toBe(stamp)
    expect(rangeStamp(range, [A, { ...B, muted: true }, C])).toBe(stamp)
    // A stroke of it that is moved, trimmed, slid, turned round or gone makes it another.
    for (const change of [{ startSec: 2.5 }, { durationSec: 5 }, { offsetSec: 1 }, { reversed: true }]) {
      expect(rangeStamp(range, [{ ...A, ...change }, B, C])).not.toBe(stamp)
    }
    expect(rangeStamp(range, [B, C])).not.toBe(stamp)
  })

  it('is all of some strokes from where the first starts to where the last ends', () => {
    expect(wholeRange([B, A])).toEqual({ fromSec: 2, toSec: 10, ids: ['b', 'a'] })
    expect(wholeRange([])).toBeNull()
  })
})

describe('carveRange', () => {
  it('cuts a stroke at both ends of the part, and nothing is taken off it', () => {
    const { strokes, inside, cut, loading } = carveRange(FIELD, { fromSec: 3, toSec: 5, ids: ['a'] })
    expect(shape(strokes)).toEqual([
      ['a', 2, 1, 0],
      ['new', 3, 2, 1],
      ['new', 5, 3, 3],
      ['b', 4, 6, 0],
      ['c', 20, 6, 0],
    ])
    expect(inside).toEqual([strokes[1]])
    expect(cut).toHaveLength(1)
    expect(cut[0].of).toBe(A)
    expect(cut[0].pieces).toEqual(strokes.slice(0, 3))
    expect(loading).toEqual([])
    // The strokes it is not about are the same strokes.
    expect(strokes[3]).toBe(B)
    expect(strokes[4]).toBe(C)
  })

  it('cuts once where the part reaches an end of the stroke, and not at all where the stroke is wholly inside', () => {
    const start = carveRange(FIELD, { fromSec: 0, toSec: 5, ids: ['a'] })
    expect(shape(start.strokes).slice(0, 2)).toEqual([
      ['a', 2, 3, 0],
      ['new', 5, 3, 3],
    ])
    expect(start.inside.map((each) => each.id)).toEqual(['a'])

    const whole = carveRange(FIELD, { fromSec: 0, toSec: 12, ids: ['a', 'b'] })
    expect(whole.strokes).toBe(FIELD)
    expect(whole.inside).toEqual([A, B])
    expect(whole.cut).toEqual([])
  })

  it('cuts every stroke of the range, each where the part lies on it', () => {
    const { strokes, inside } = carveRange(FIELD, { fromSec: 3, toSec: 9, ids: ['a', 'b'] })
    // `a` ends inside the part: one cut. `b` starts before it and ends after it: two.
    expect(shape(strokes)).toEqual([
      ['a', 2, 1, 0],
      ['new', 3, 5, 1],
      ['b', 4, 5, 0],
      ['new', 9, 1, 5],
      ['c', 20, 6, 0],
    ])
    expect(inside.map((each) => [each.startSec, each.durationSec])).toEqual([
      [3, 5],
      [4, 5],
    ])
  })

  it('leaves a stroke whose sound is still loading out, unless all of it is inside', () => {
    const waiting = stroke('w', 12, { sourceDurationSec: null })
    const partly = carveRange([waiting], { fromSec: 13, toSec: 15, ids: ['w'] })
    expect(partly.inside).toEqual([])
    expect(partly.loading).toEqual([waiting])
    expect(rangeRefusal(partly)).toContain('still loading')
    const wholly = carveRange([waiting], { fromSec: 10, toSec: 20, ids: ['w'] })
    expect(wholly.inside).toEqual([waiting])
    expect(wholly.loading).toEqual([])
  })

  it('cuts a stroke that repeats its sound only at the two ends of the part, wherever in a repeat they fall', () => {
    // A 2 s sound repeated five times, 10..20 s; the part is 11..15 s, inside the first repeat and inside the third.
    const looped = stroke('l', 10, { durationSec: 10, sourceDurationSec: 2 })
    const { strokes, inside, cut } = carveRange([looped], { fromSec: 11, toSec: 15, ids: ['l'] })
    expect(shape(strokes, ['l'])).toEqual([
      // Short of the repeat: it plays its second of the sound once.
      ['l', 10, 1, 0],
      // Each of the others begins a second into a repeat and comes round to the top.
      ['new', 11, 4, 0],
      ['new', 15, 5, 0],
    ])
    expect(strokes.map((each) => each.phaseSec)).toEqual([undefined, 1, 1])
    expect(inside.map((each) => [each.startSec, each.durationSec, each.phaseSec])).toEqual([[11, 4, 1]])
    expect(cut).toHaveLength(1)
    expect(cut[0].pieces).toHaveLength(3)
  })

  it('turns a part across a repeat round so it plays the same seconds of its sound the other way', () => {
    // A 4 s sound three times over, 0..12 s. The part 3..4.5 s plays its last second and then its first half second.
    const looped = stroke('l', 0, { durationSec: 12, sourceDurationSec: 4 })
    const { strokes, changed } = changeRange([looped], { fromSec: 3, toSec: 4.5, ids: ['l'] }, reverseClip)
    expect(strokes).toHaveLength(3)
    expect(changed).toHaveLength(1)
    // Backwards: the half second from 0.5 s down to the top, then the last second from the end down.
    expect(changed[0]).toMatchObject({ startSec: 3, durationSec: 1.5, reversed: true, offsetSec: 0, phaseSec: 3.5 })
    // The pieces either side are as Split leaves them.
    expect(strokes.filter((each) => !each.reversed).map((each) => [each.startSec, each.durationSec, each.phaseSec])).toEqual([
      [0, 3, undefined],
      [4.5, 7.5, 0.5],
    ])
  })

  it('makes a part across a repeat of the sound one piece, however little of it lies either side', () => {
    // A 2 s sound repeated, 10..20 s. 80 ms across the repeat at 12 s: 40 ms of the end of the sound and 40 ms
    // of its top, in one piece that comes round.
    const looped = stroke('l', 10, { durationSec: 10, sourceDurationSec: 2 })
    const range = { fromSec: 11.96, toSec: 12.04, ids: ['l'] }
    const carved = carveRange([looped], range)
    expect(carved.inside).toHaveLength(1)
    expect(carved.inside[0]).toMatchObject({ startSec: 11.96, offsetSec: 0 })
    expect(carved.inside[0].durationSec).toBeCloseTo(0.08, 9)
    expect(carved.inside[0].phaseSec).toBeCloseTo(1.96, 9)
    expect(carved.strokes).toHaveLength(3)
    expect(copyRange([looped], range)!.strokes).toHaveLength(1)
  })

  it('cuts a level line at the level that played, as Split does', () => {
    const levelled = stroke('v', 0, { automation: [[0, 1], [1, 0.4]] })
    const { inside } = carveRange([levelled], { fromSec: 2, toSec: 4, ids: ['v'] })
    expect(inside).toHaveLength(1)
    const [first, last] = [inside[0].automation[0], inside[0].automation[inside[0].automation.length - 1]]
    // The line as it is drawn is at 0.8 a third of the way and 0.6 at two thirds: what played was over that.
    expect(first[0]).toBe(0)
    expect(first[1]).toBeGreaterThan(0.8)
    expect(last[0]).toBe(1)
    expect(last[1]).toBeGreaterThan(0.6)
  })
})

describe('removeRange', () => {
  it('takes the part off and leaves the stroke on either side of the gap', () => {
    const { strokes } = removeRange(FIELD, { fromSec: 3, toSec: 5, ids: ['a'] })
    expect(shape(strokes)).toEqual([
      ['a', 2, 1, 0],
      ['new', 5, 3, 3],
      ['b', 4, 6, 0],
      ['c', 20, 6, 0],
    ])
  })

  it('a stroke that loses its start is still that stroke: what is left of it keeps its id', () => {
    const { strokes } = removeRange(FIELD, { fromSec: 0, toSec: 5, ids: ['a'] })
    expect(shape(strokes)).toEqual([
      ['a', 5, 3, 3],
      ['b', 4, 6, 0],
      ['c', 20, 6, 0],
    ])
  })

  it('takes a whole stroke of the range with it, and gives the field back as it was when there is nothing to take', () => {
    expect(removeRange(FIELD, { fromSec: 0, toSec: 12, ids: ['a', 'b'] }).strokes).toEqual([C])
    expect(removeRange(FIELD, { fromSec: 12, toSec: 14, ids: ['a'] }).strokes).toBe(FIELD)
  })
})

describe('cropRange', () => {
  it('keeps the part and takes off the rest of its strokes, and a stroke keeps its id', () => {
    const { strokes, kept } = cropRange(FIELD, { fromSec: 3, toSec: 5, ids: ['a'] })
    expect(shape(strokes)).toEqual([
      ['a', 3, 2, 1],
      ['b', 4, 6, 0],
      ['c', 20, 6, 0],
    ])
    expect(kept).toEqual([strokes[0]])
    // The new edges are square: the fades were at the stroke's own ends.
    expect(strokes[0].fadeInSec).toBe(0)
    expect(strokes[0].fadeOutSec).toBe(0)
  })

  it('gives the field back as it was when the strokes lie wholly inside', () => {
    expect(cropRange(FIELD, { fromSec: 0, toSec: 12, ids: ['a', 'b'] }).strokes).toBe(FIELD)
  })
})

describe('changeRange', () => {
  it('changes the pieces inside and no others', () => {
    const { strokes, changed } = changeRange(FIELD, { fromSec: 3, toSec: 5, ids: ['a'] }, (piece) => ({ ...piece, muted: true }))
    expect(strokes.map((each) => each.muted)).toEqual([false, true, false, false, false])
    expect(changed).toEqual([strokes[1]])
  })

  it('gives the field back as it was when there is no part to change', () => {
    expect(changeRange(FIELD, { fromSec: 12, toSec: 14, ids: ['a'] }, (piece) => ({ ...piece, muted: true })).strokes).toBe(FIELD)
  })
})

describe('copying and pasting', () => {
  it('copies the part as strokes of its own and leaves the field as it is', () => {
    const copied = copyRange(FIELD, { fromSec: 3, toSec: 9, ids: ['a', 'b'] })
    expect(copied?.part).toBe(true)
    expect(copied?.strokes.map((each) => [each.startSec, each.durationSec, each.offsetSec])).toEqual([
      [3, 5, 1],
      [4, 5, 0],
    ])
    expect([copied?.fromSec, copied?.toSec]).toEqual([3, 9])
    expect(copyRange(FIELD, { fromSec: 12, toSec: 14, ids: ['a'] })).toBeNull()
  })

  it('copies whole strokes from where the first starts to where the last ends', () => {
    expect(copyStrokes([B, A])).toEqual({ strokes: [B, A], fromSec: 2, toSec: 10, part: false })
    expect(copyStrokes([])).toBeNull()
  })

  it('pastes what was copied so it begins at the place, each stroke as far into it as it was, as new strokes', () => {
    const copied = copyRange(FIELD, { fromSec: 3, toSec: 9, ids: ['a', 'b'] })!
    const { strokes, laid, fromSec, toSec } = pasteCopied(FIELD, copied, 12, LOOP)
    expect([fromSec, toSec]).toEqual([12, 18])
    expect(laid.map((each) => [each.startSec, each.durationSec, each.row])).toEqual([
      [12, 5, 0],
      [13, 5, 6],
    ])
    expect(strokes).toHaveLength(5)
    expect(new Set(strokes.map((each) => each.id)).size).toBe(5)
  })

  it('pastes as near to the place as keeps it whole inside the loop', () => {
    const copied = copyStrokes([A])!
    expect(pasteCopied(FIELD, copied, 30, LOOP).laid.map((each) => each.startSec)).toEqual([26])
  })

  it('a pasted part takes the place of what its sound had there on its rows; pasted whole strokes lie over it', () => {
    // 1 s of `a`, laid over the last second of `c`: `c` is of the same sound on the same rows.
    const part = copyRange(FIELD, { fromSec: 3, toSec: 4, ids: ['a'] })!
    const replaced = pasteCopied(FIELD, part, 25, LOOP)
    expect(shape(replaced.strokes).slice(2)).toEqual([
      ['c', 20, 5, 0],
      ['new', 25, 1, 1],
    ])
    expect(nothingDoubled(replaced.strokes)).toBe(true)
    // In the middle of `c` it leaves `c` on either side.
    const inside = pasteCopied(FIELD, part, 22, LOOP)
    expect(shape(inside.strokes).slice(2)).toEqual([
      ['c', 20, 2, 0],
      ['new', 23, 3, 3],
      ['new', 22, 1, 1],
    ])
    // A whole stroke pasted there lies over `c`, as it always did.
    const over = pasteCopied(FIELD, copyStrokes([A])!, 22, LOOP)
    expect(over.strokes).toHaveLength(4)
    expect(over.strokes[2]).toBe(C)
    // A stroke of another sound, or on other rows, is left alone by a part too.
    const elsewhere = pasteCopied([A, stroke('d', 20, { sampleId: 2 }), stroke('e', 20, { row: 6 })], part, 22, LOOP)
    expect(elsewhere.strokes).toHaveLength(4)
    expect(elsewhere.gaveWay).toEqual([])
  })

  it('says what gave way where a part landed, and what the cuts made for it change', () => {
    const part = copyRange(FIELD, { fromSec: 3, toSec: 4, ids: ['a'] })!
    expect(pasteCopied(FIELD, part, 22, LOOP).gaveWay).toEqual([{ sampleId: 1, name: 'C', row: 0, fromSec: 22, toSec: 23 }])
    expect(pasteCopied(FIELD, part, 22, LOOP).asides).toEqual([])
    // Where it lands on nothing of its sound, and where whole strokes are laid, nothing gives way.
    expect(pasteCopied(FIELD, part, 12, LOOP)).toMatchObject({ gaveWay: [], asides: [] })
    expect(pasteCopied(FIELD, copyStrokes([A])!, 22, LOOP)).toMatchObject({ gaveWay: [], asides: [] })
    // A part of two strokes that lie end to end takes one stretch of `c`: it is said once.
    const pair = [stroke('l', 10, { durationSec: 2 }), stroke('m', 12, { durationSec: 2 }), C]
    const two = copyRange(pair, { fromSec: 11, toSec: 14, ids: ['l', 'm'] })!
    expect(two.strokes).toHaveLength(2)
    expect(pasteCopied(pair, two, 21, LOOP).gaveWay).toEqual([{ sampleId: 1, name: 'C', row: 0, fromSec: 21, toSec: 24 }])
    // `c` fades out over its last 4 s: the cut at 23 s falls inside the fade.
    const faded = [A, B, { ...C, fadeOutSec: 4 }]
    const laid = pasteCopied(faded, copyRange(faded, { fromSec: 3, toSec: 4, ids: ['a'] })!, 22, LOOP)
    expect(laid.asides).toEqual(['A fade the cut fell inside ends at the cut now.'])
  })
})

describe('duplicateRange', () => {
  it('lays the part again right after itself, in place of what the stroke had there', () => {
    const laid = duplicateRange(FIELD, { fromSec: 3, toSec: 5, ids: ['a'] }, LOOP)!
    expect(shape(laid.strokes)).toEqual([
      // `a` up to the end of the part, then what is left of it after the copy.
      ['a', 2, 3, 0],
      ['new', 7, 1, 5],
      ['b', 4, 6, 0],
      ['c', 20, 6, 0],
      // The copy: the same second to fourth second of the sound.
      ['new', 5, 2, 1],
    ])
    expect([laid.fromSec, laid.toSec]).toEqual([5, 7])
    // What the copy took the place of: those two seconds of `a` itself.
    expect(laid.gaveWay).toEqual([{ sampleId: 1, name: 'A', row: 0, fromSec: 5, toSec: 7 }])
    expect(nothingDoubled(laid.strokes)).toBe(true)
    // The strokes that touch on a row touch: none fades into another for it.
    for (const fades of effectiveFades(laid.strokes).values()) expect(fades).toEqual({ fadeInSec: 0, fadeOutSec: 0 })
  })

  it('pressed again goes on from the copy: the part a third time, and nothing doubled', () => {
    const once = duplicateRange(FIELD, { fromSec: 3, toSec: 5, ids: ['a'] }, LOOP)!
    const twice = duplicateRange(once.strokes, { fromSec: once.fromSec, toSec: once.toSec, ids: once.laid.map((each) => each.id) }, LOOP)!
    expect([twice.fromSec, twice.toSec]).toEqual([7, 9])
    expect(twice.laid.map((each) => [each.startSec, each.durationSec, each.offsetSec])).toEqual([[7, 2, 1]])
    // What was left of `a` after the first copy was 7..8 s: the second copy has taken its place.
    expect(twice.strokes.filter((each) => each.sampleId === 1 && each.row === 0 && each.startSec < 10).map((each) => [each.startSec, each.durationSec])).toEqual([
      [2, 3],
      [5, 2],
      [7, 2],
    ])
    expect(nothingDoubled(twice.strokes)).toBe(true)
  })

  it('is cut at the end of the loop, and is nothing where the part ends with the loop', () => {
    const late = stroke('z', 24, { durationSec: 8, sourceDurationSec: 8 })
    const laid = duplicateRange([late], { fromSec: 25, toSec: 29, ids: ['z'] }, LOOP)!
    expect(laid.laid.map((each) => [each.startSec, each.durationSec])).toEqual([[29, 3]])
    expect(laid.toSec).toBe(LOOP)
    expect(duplicateRange([late], { fromSec: 28, toSec: 32, ids: ['z'] }, LOOP)).toBeNull()
    expect(duplicateRange(FIELD, { fromSec: 12, toSec: 14, ids: ['a'] }, LOOP)).toBeNull()
  })
})

describe('carrying a part', () => {
  const range = { fromSec: 3, toSec: 5, ids: ['a'] }

  it('takes the part out of its stroke and puts it where it is carried to', () => {
    const lifted = liftRange(FIELD, range, true)!
    const carried = carryLifted(lifted, 10, 4, false, LOOP, ROOM_ROWS)
    expect(shape(carried.strokes)).toEqual([
      ['a', 2, 1, 0],
      ['new', 5, 3, 3],
      ['b', 4, 6, 0],
      ['c', 20, 6, 0],
      ['new', 13, 2, 1],
    ])
    expect(carried.moved.map((each) => each.row)).toEqual([4])
    expect(carried.range).toEqual({ fromSec: 13, toSec: 15, ids: carried.moved.map((each) => each.id) })
    // Rows 4 and 5 had nothing of its sound.
    expect(carried.gaveWay).toEqual([])
  })

  it('says what gave way where it was carried to, and of a copy only the cuts where it landed', () => {
    // `a` fades in over 2.5 s, so the cut at 3 s falls inside its fade; `c` fades out over its last 4 s.
    const field = [{ ...A, fadeInSec: 2.5 }, B, { ...C, fadeOutSec: 4 }]
    const lifted = liftRange(field, range, true)!
    // Moved onto rows of its sound that are empty: the cuts are the two where it was taken out.
    const moved = carryLifted(lifted, 8, 0, false, LOOP, ROOM_ROWS)
    expect(moved.gaveWay).toEqual([])
    expect(moved.asides).toEqual(['A fade the cut fell inside ends at the cut now.'])
    expect(carriedNote('Moved', lifted, moved)).toBe('Moved 2 s of "A". A fade the cut fell inside ends at the cut now.')
    // Copied there, nothing is cut at all, and the line says no cut.
    const copied = carryLifted(lifted, 8, 0, true, LOOP, ROOM_ROWS)
    expect(copied.asides).toEqual([])
    expect(carriedNote('Copied', lifted, copied)).toBe('Copied 2 s of "A".')
    // Copied onto `c`, 22..24 s: `c` gives those two seconds up, and is cut inside its fade.
    const onto = carryLifted(lifted, 19, 0, true, LOOP, ROOM_ROWS)
    expect(onto.gaveWay).toEqual([{ sampleId: 1, name: 'C', row: 0, fromSec: 22, toSec: 24 }])
    expect(carriedNote('Copied', lifted, onto)).toBe('Copied 2 s of "A". A fade the cut fell inside ends at the cut now.')
    // Moved there both cuts are made, and what they change is said once.
    expect(carryLifted(lifted, 19, 0, false, LOOP, ROOM_ROWS).asides).toEqual(['A fade the cut fell inside ends at the cut now.'])
  })

  it('carried along its own stroke it takes the place of what the stroke had there, and leaves a gap behind', () => {
    const carried = carryLifted(liftRange(FIELD, range, true)!, 2, 0, false, LOOP, ROOM_ROWS)
    expect(carried.strokes.filter((each) => each.sampleId === 1 && each.startSec < 10).map((each) => [each.startSec, each.durationSec, each.offsetSec])).toEqual([
      [2, 1, 0],
      [7, 1, 5],
      [5, 2, 1],
    ])
    expect(nothingDoubled(carried.strokes)).toBe(true)
  })

  it('with the copy key a copy goes and the stroke stays whole; the copy is the same stroke at every move', () => {
    const lifted = liftRange(FIELD, range, true)!
    const first = carryLifted(lifted, 10, 0, true, LOOP, ROOM_ROWS)
    const next = carryLifted(lifted, 12, 0, true, LOOP, ROOM_ROWS)
    expect(first.strokes.slice(0, 3)).toEqual(FIELD)
    expect(first.moved.map((each) => [each.startSec, each.durationSec, each.offsetSec])).toEqual([[13, 2, 1]])
    expect(next.moved[0].id).toBe(first.moved[0].id)
    expect(next.moved[0].id).not.toBe('a')
  })

  it('carried nowhere, the field is as it stood: nothing is cut', () => {
    const lifted = liftRange(FIELD, range, true)!
    expect(carryLifted(lifted, 0, 0, false, LOOP, ROOM_ROWS).strokes).toBe(FIELD)
    expect(carryLifted(lifted, 0, 0, true, LOOP, ROOM_ROWS).strokes).toBe(FIELD)
  })

  it('goes no further than keeps all of it inside the loop and the field', () => {
    const lifted = liftRange(FIELD, { fromSec: 3, toSec: 9, ids: ['a', 'b'] }, true)!
    const far = carryLifted(lifted, 100, 100, false, LOOP, ROOM_ROWS)
    // The parts are 3..8 s and 4..9 s on rows 0 to 1 and 6 to 7: 23 s and 16 rows of room.
    expect([far.deltaSec, far.deltaRows]).toEqual([23, 16])
    const back = carryLifted(lifted, -100, -100, false, LOOP, ROOM_ROWS)
    expect([back.deltaSec, back.deltaRows]).toEqual([-3, 0])
  })

  it('carries whole strokes together and lays them over what is there', () => {
    const lifted = liftRange(FIELD, wholeRange([A, B])!, false)!
    const carried = carryLifted(lifted, 18, 0, false, LOOP, ROOM_ROWS)
    // `a` now lies over `c`, which is whole still; each is where it stood in the order of the field.
    expect(carried.strokes.map((each) => each.id)).toEqual(['a', 'b', 'c'])
    expect(carried.strokes[2]).toBe(C)
    expect(carried.moved.map((each) => [each.id, each.startSec])).toEqual([
      ['a', 20],
      ['b', 22],
    ])
  })
})

describe('resizeRange', () => {
  it('moves the ends, and takes in the rest of the stroke a part was cut from', () => {
    const { strokes, inside } = carveRange(FIELD, { fromSec: 3, toSec: 5, ids: ['a'] })
    const range = { fromSec: 3, toSec: 5, ids: inside.map((each) => each.id) }
    const longer = resizeRange(range, strokes, 3, 6)!
    expect([longer.fromSec, longer.toSec]).toEqual([3, 6])
    // The piece that was inside, and the piece after it of the same sound on the same rows.
    expect(longer.ids).toEqual([strokes[1].id, strokes[2].id])
    // `b` lies there too, of another sound on other rows: it is not taken in.
    expect(longer.ids).not.toContain('b')
    expect(resizeRange(range, strokes, 12, 14)).toBeNull()
  })
})

describe('how a part is said', () => {
  it('says its length, and whose it is', () => {
    expect(partLength(3, 5)).toBe('2 s')
    expect(partLength(3, 5.26)).toBe('2.3 s')
    expect(partLength(3, 3.25)).toBe('250 ms')
    expect(partWords([A], 3, 5)).toBe('2 s of "A"')
    expect(partWords([A, B], 3, 9)).toBe('6 s of 2 strokes')
  })

  it('says what an edit did, and what its cuts change past the joins', () => {
    const faded = stroke('f', 0, { fadeInSec: 3 })
    const carved = carveRange([faded], { fromSec: 1, toSec: 2, ids: ['f'] })
    expect(partNote('Muted', carved, 1, 2)).toBe('Muted 1 s of "F". A fade the cut fell inside ends at the cut now.')
    expect(partNote('Muted', carveRange(FIELD, { fromSec: 3, toSec: 5, ids: ['a'] }), 3, 5)).toBe('Muted 2 s of "A".')
    expect(endsWithLoop({ fromSec: 28, toSec: 32, ids: ['a'] }, LOOP)).toBe(true)
    expect(endsWithLoop({ fromSec: 3, toSec: 5, ids: ['a'] }, LOOP)).toBe(false)
  })
})
