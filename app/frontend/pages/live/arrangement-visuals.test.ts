import { describe, expect, it } from 'vitest'

import { parseScore, serializeScore } from '@kieranklaassen/live-mix'
import { addVisual, emptyVisualSet, setVisualKnob, setVisualPalette, VISUALS_META, type VisualSet } from '@kieranklaassen/live-mix/visuals'


import { Arrangement } from './arrangement'
import { createSampleRegion, type SampleRegion } from './timeline-model'

function stroke(over: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 1, sourceDurationSec: 10 }),
    durationSec: 4,
    ...over,
  }
}

/** A set with one visual of a kind, placed or linked. */
function withVisual(set: VisualSet, kind: string, strokeId?: string): VisualSet {
  return addVisual(set, kind, strokeId === undefined ? {} : { stroke: strokeId }).set
}

describe("a piece's visuals", () => {
  it('has none until one is added, and keeps no entry for none', () => {
    const arrangement = new Arrangement()
    expect(arrangement.snapshot.visuals).toBe(emptyVisualSet())
    expect(arrangement.score.meta?.[VISUALS_META]).toBeUndefined()
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('are an undo step, and the same set again is none', () => {
    const arrangement = new Arrangement()
    const set = withVisual(emptyVisualSet(), 'dot-globe')
    arrangement.setVisuals(set, 'Add Dot globe')
    expect(arrangement.snapshot.visuals.list.map((visual) => visual.kind)).toEqual(['dot-globe'])
    const snapshot = arrangement.snapshot
    arrangement.setVisuals(set, 'Add Dot globe')
    expect(arrangement.snapshot).toBe(snapshot)
    arrangement.undo()
    expect(arrangement.snapshot.visuals.list).toEqual([])
    expect(arrangement.score.meta?.[VISUALS_META]).toBeUndefined()
    arrangement.redo()
    expect(arrangement.snapshot.visuals.list).toHaveLength(1)
  })

  it('keep no entry once the last one is removed and the look is as a piece starts', () => {
    const arrangement = new Arrangement()
    arrangement.setVisuals(withVisual(emptyVisualSet(), 'meadow'), 'Add Meadow')
    expect(arrangement.score.meta?.[VISUALS_META]).toBeDefined()
    arrangement.setVisuals(emptyVisualSet(), 'Remove Meadow')
    expect(arrangement.score.meta?.[VISUALS_META] ?? null).toBeNull()
    // Another palette alone is worth keeping.
    arrangement.setVisuals(setVisualPalette(emptyVisualSet(), 'sea'), 'Change palette')
    expect(arrangement.snapshot.visuals.palette).toBe('sea')
  })

  it('are one step however far a knob was turned in a gesture', () => {
    const arrangement = new Arrangement()
    const set = withVisual(emptyVisualSet(), 'dot-globe')
    const id = set.list[0].id
    arrangement.setVisuals(set, 'Add Dot globe')
    arrangement.beginGesture()
    for (const value of [0.2, 0.4, 0.6]) {
      arrangement.setVisuals(setVisualKnob(arrangement.snapshot.visuals, id, 'size', { value }), 'Change Dot globe')
    }
    arrangement.endGesture()
    expect(arrangement.snapshot.visuals.list[0].knobs.size.value).toBe(0.6)
    arrangement.undo()
    expect(arrangement.snapshot.visuals.list[0].knobs.size.value).toBe(0.5)
  })

  it('come back from a saved piece as they were', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ id: 'rain' })], 'Paint')
    let set = withVisual(emptyVisualSet(), 'dot-globe', 'rain')
    set = addVisual(set, 'trails', { lane: 2, beat: 8, beats: 16 }).set
    set = setVisualKnob(set, set.list[0].id, 'glow', { value: 0.3, follows: 'hits' })
    arrangement.setVisuals(set, 'Visuals')
    const opened = new Arrangement(parseScore(serializeScore(arrangement.score)))
    expect(opened.snapshot.visuals).toEqual(arrangement.snapshot.visuals)
  })

  it('stay with a stroke that is moved, and go with one that is removed, in the same undo step', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ id: 'rain' }), stroke({ id: 'other', startSec: 9 })], 'Paint')
    arrangement.setVisuals(withVisual(emptyVisualSet(), 'dot-globe', 'rain'), 'Add Dot globe')
    arrangement.commit(
      arrangement.strokes.map((region) => (region.id === 'rain' ? { ...region, startSec: 3 } : region)),
      'Move',
    )
    expect(arrangement.snapshot.visuals.list.map((visual) => visual.stroke)).toEqual(['rain'])
    arrangement.commit(arrangement.strokes.filter((region) => region.id !== 'rain'), 'Remove')
    expect(arrangement.snapshot.visuals.list).toEqual([])
    arrangement.undo()
    expect(arrangement.strokes.map((region) => region.id)).toContain('rain')
    expect(arrangement.snapshot.visuals.list.map((visual) => visual.stroke)).toEqual(['rain'])
  })

  it('go on with the first part of a stroke that is cut in two', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ id: 'rain', startSec: 1, durationSec: 4 })], 'Paint')
    arrangement.setVisuals(withVisual(emptyVisualSet(), 'dot-globe', 'rain'), 'Add Dot globe')
    const [whole] = arrangement.strokes
    arrangement.commit(
      [
        { ...whole, id: 'second', startSec: 3, durationSec: 2, offsetSec: 2 },
        { ...whole, id: 'first', durationSec: 2 },
      ],
      'Cut',
    )
    expect(arrangement.snapshot.visuals.list.map((visual) => visual.stroke)).toEqual(['first'])
  })

  it('keep a visual whose stroke was gone already, whatever the strokes do after', () => {
    // As a piece comes back from a build that knows no visuals, where the linked stroke was removed.
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ id: 'other', startSec: 9 })], 'Paint')
    arrangement.setVisuals(withVisual(emptyVisualSet(), 'dot-globe', 'rain'), 'Add Dot globe')
    const before = arrangement.snapshot.visuals
    arrangement.commit([...arrangement.strokes, stroke({ id: 'new', startSec: 20 })], 'Paint')
    arrangement.commit([], 'Clear')
    expect(arrangement.snapshot.visuals).toBe(before)
    expect(arrangement.snapshot.visuals.list.map((visual) => visual.stroke)).toEqual(['rain'])
  })

  it('leave the visuals of the Visuals section alone whatever the strokes do', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ id: 'rain' })], 'Paint')
    arrangement.setVisuals(withVisual(emptyVisualSet(), 'meadow'), 'Add Meadow')
    const before = arrangement.snapshot.visuals
    arrangement.commit([], 'Clear')
    expect(arrangement.snapshot.visuals).toBe(before)
  })
})
