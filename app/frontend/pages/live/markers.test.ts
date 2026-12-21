import { describe, expect, it } from 'vitest'

import {
  MARKER_BACK_GRACE_SEC,
  MARKER_MAX,
  MARKER_NAME_MAX,
  addMarker,
  clampMarkerSec,
  cleanMarkerName,
  describeMarker,
  markerAt,
  markerByNumber,
  markerLabel,
  markerNumber,
  markerPlaceFor,
  markersFromJson,
  markersToJson,
  moveMarker,
  nextMarker,
  previousMarker,
  removeMarker,
  renameMarker,
  type Marker,
} from './markers'
import { LOOP_LENGTH_SEC } from './timeline-model'

const marker = (id: string, sec: number, name = ''): Marker => ({ id, sec, name })

const THREE = [marker('a', 4), marker('b', 12, 'Bridge'), marker('c', 20)]

describe('where a marker can stand', () => {
  it('is on the timeline, short of its very end, to the millisecond', () => {
    expect(clampMarkerSec(-3)).toBe(0)
    expect(clampMarkerSec(7.98765)).toBe(7.988)
    expect(clampMarkerSec(LOOP_LENGTH_SEC)).toBeLessThan(LOOP_LENGTH_SEC)
    expect(clampMarkerSec(Number.NaN)).toBe(0)
  })

  it('is where the playhead stands when stopped, and on the grid while it plays', () => {
    expect(markerPlaceFor(7.98, false)).toBe(7.98)
    expect(markerPlaceFor(7.98, true)).toBe(8)
    expect(markerPlaceFor(7.6, true)).toBe(7.5)
  })
})

describe('setting, moving, naming and removing', () => {
  it('sets a marker in its place among the others', () => {
    const { markers, marker: added } = addMarker(THREE, 8, { id: 'd' })
    expect(markers.map((item) => item.id)).toEqual(['a', 'd', 'b', 'c'])
    expect(added).toEqual({ id: 'd', sec: 8, name: '' })
    expect(markerNumber(markers, 'd')).toBe(2)
    // The one that was third is now the fourth.
    expect(markerNumber(markers, 'c')).toBe(4)
  })

  it('keeps the marker a place already has, and names it when a name is given', () => {
    const same = addMarker(THREE, 12.01)
    expect(same.markers).toBe(THREE)
    expect(same.marker?.id).toBe('b')
    const named = addMarker(THREE, 4, { name: '  Intro  ' })
    expect(named.marker).toEqual({ id: 'a', sec: 4, name: 'Intro' })
    expect(named.markers.map((item) => item.name)).toEqual(['Intro', 'Bridge', ''])
  })

  it('takes no more than the timeline has room for', () => {
    const full = Array.from({ length: MARKER_MAX }, (_, index) => marker(`m${index}`, index * 0.25))
    const edit = addMarker(full, 31)
    expect(edit.marker).toBeNull()
    expect(edit.markers).toBe(full)
  })

  it('moves a marker past its neighbours, and it takes the number of where it lands', () => {
    const moved = moveMarker(THREE, 'a', 16)
    expect(moved.map((item) => item.id)).toEqual(['b', 'a', 'c'])
    expect(markerNumber(moved, 'a')).toBe(2)
    expect(moveMarker(THREE, 'a', 4)).toBe(THREE)
    expect(moveMarker(THREE, 'nobody', 4)).toBe(THREE)
  })

  it('names a marker in a few words and goes back to its number with none', () => {
    const named = renameMarker(THREE, 'a', `  a   very ${'long '.repeat(10)}name`)
    expect(named[0].name.length).toBeLessThanOrEqual(MARKER_NAME_MAX)
    expect(named[0].name.startsWith('a very long')).toBe(true)
    expect(renameMarker(THREE, 'b', '')[1].name).toBe('')
    expect(renameMarker(THREE, 'b', 'Bridge')).toBe(THREE)
    expect(cleanMarkerName(' \n two\twords ')).toBe('two words')
  })

  it('removes one and leaves the rest as they were', () => {
    expect(removeMarker(THREE, 'b').map((item) => item.id)).toEqual(['a', 'c'])
    expect(removeMarker(THREE, 'nobody')).toBe(THREE)
  })
})

describe('what a marker is called', () => {
  it('is its name in the lane, or its number', () => {
    expect(markerLabel(THREE[0], 1)).toBe('1')
    expect(markerLabel(THREE[1], 2)).toBe('Bridge')
    expect(describeMarker(THREE[0], 1)).toBe('marker 1')
    expect(describeMarker(THREE[1], 2)).toBe('marker 2 (Bridge)')
  })

  it('is its number in the lane where a name has no room, and nothing where a number has none', () => {
    expect(markerLabel(THREE[1], 2, 60)).toBe('Bridge')
    expect(markerLabel(THREE[1], 2, 36)).toBe('2')
    // A short one is whole in the same room.
    expect(markerLabel({ ...THREE[1], name: 'B2' }, 2, 36)).toBe('B2')
    expect(markerLabel(THREE[1], 2, 10)).toBe('')
    // Two figures need more room than one.
    expect(markerLabel(THREE[0], 12, 24)).toBe('')
    expect(markerLabel(THREE[0], 12, 26)).toBe('12')
  })

  it('is found by its number from the left and by its place', () => {
    expect(markerByNumber(THREE, 3)?.id).toBe('c')
    expect(markerByNumber(THREE, 4)).toBeNull()
    expect(markerByNumber(THREE, 0)).toBeNull()
    expect(markerByNumber(THREE, 1.5)).toBeNull()
    expect(markerAt(THREE, 12.015)?.id).toBe('b')
    expect(markerAt(THREE, 12.5)).toBeNull()
    expect(markerNumber(THREE, 'nobody')).toBe(0)
  })
})

describe('the next marker and the one before', () => {
  it('goes to the first marker after the playhead, and nowhere after the last', () => {
    expect(nextMarker(THREE, 0)?.id).toBe('a')
    // Standing on a marker, next is the one after it.
    expect(nextMarker(THREE, 4)?.id).toBe('b')
    expect(nextMarker(THREE, 20)).toBeNull()
    expect(nextMarker([], 3)).toBeNull()
  })

  it('goes to the marker before the playhead, and none before the first', () => {
    expect(previousMarker(THREE, 13)?.id).toBe('b')
    expect(previousMarker(THREE, 12)?.id).toBe('a')
    expect(previousMarker(THREE, 4)).toBeNull()
    expect(previousMarker(THREE, 2)).toBeNull()
  })

  it('playing, steps over the marker the playhead has only just left', () => {
    const justAfter = 12 + MARKER_BACK_GRACE_SEC / 2
    expect(previousMarker(THREE, justAfter, false)?.id).toBe('b')
    expect(previousMarker(THREE, justAfter, true)?.id).toBe('a')
    // Well past it, back is that marker again.
    expect(previousMarker(THREE, 12 + MARKER_BACK_GRACE_SEC * 2, true)?.id).toBe('b')
    // With none before the one just left, it goes back to that one.
    expect(previousMarker(THREE, 4.2, true)?.id).toBe('a')
  })
})

describe('markers in the document', () => {
  it('are written in order, a name only where there is one', () => {
    expect(markersToJson([THREE[2], THREE[0], THREE[1]])).toEqual({
      list: [
        { id: 'a', sec: 4 },
        { id: 'b', sec: 12, name: 'Bridge' },
        { id: 'c', sec: 20 },
      ],
    })
  })

  it('come back as they were written', () => {
    expect(markersFromJson(markersToJson(THREE))).toEqual(THREE)
  })

  it('leave out whatever is not a marker', () => {
    expect(markersFromJson(undefined)).toEqual([])
    expect(markersFromJson([1, 2])).toEqual([])
    expect(markersFromJson({ list: 'no' })).toEqual([])
    expect(
      markersFromJson({
        list: [
          { id: 'late', sec: 99 },
          null,
          { id: '', sec: 1 },
          { id: 'x', sec: 'three' },
          { id: 'early', sec: 2, name: 7 },
          { id: 'early', sec: 9 },
        ],
      }),
    ).toEqual([
      { id: 'early', sec: 2, name: '' },
      { id: 'late', sec: clampMarkerSec(99), name: '' },
    ])
  })

  it('take no more than the most a timeline holds', () => {
    const list = Array.from({ length: MARKER_MAX + 10 }, (_, index) => ({ id: `m${index}`, sec: index * 0.1 }))
    expect(markersFromJson({ list })).toHaveLength(MARKER_MAX)
  })
})
