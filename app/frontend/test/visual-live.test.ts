// What moves the picture now (`pages/live/visual-live.ts`): the frame that was last made is read, a new one is made
// only once that is old, and the reach of a knob is what it comes to with its source at rest and full.

import { describe, expect, it, vi } from 'vitest'

import { addVisual, emptyVisualSet, knobNow, linkVisual, setVisualKnob, VISUAL_STYLES, VisualDesk, type VisualSet, type VisualSignals } from '@kieranklaassen/live-mix/visuals'

import { knobReach, VisualLive } from '@/pages/live/visual-live'

const signals = (change: Partial<VisualSignals> = {}): VisualSignals => ({
  ...new VisualDesk(() => ({ set: emptyVisualSet(), playheadSec: 0, pieceSec: 16, beatSec: 0.5, playing: false, strokes: [], heard: null, energy: 0.5, space: 0.5, tone: 0.5, input: 0 })).sample(VISUAL_STYLES[0].id, 0, 0).signals,
  ...change,
})

function liveWith(made: () => VisualSignals, place = { beat: 0, strokeLevel: (_id: string) => 0 }) {
  const clock = { ms: 0 }
  const make = vi.fn(made)
  return { live: new VisualLive(make, () => place, () => clock.ms), make, clock }
}

describe('VisualLive', () => {
  it('reads the frame a picture was made with, and has none made beside it', () => {
    const { live, make, clock } = liveWith(() => signals({ level: 0.1 }))
    live.told(signals({ level: 0.8 }))
    expect(live.source('level', null)).toBeCloseTo(0.8)
    clock.ms = 50
    expect(live.source('level', null)).toBeCloseTo(0.8)
    expect(make).not.toHaveBeenCalled()
  })

  it('has one made where none was for a while, once for all that read it then', () => {
    const { live, make, clock } = liveWith(() => signals({ level: 0.3 }))
    expect(live.source('level', null)).toBeCloseTo(0.3)
    expect(live.source('low', null)).toBeGreaterThanOrEqual(0)
    expect(make).toHaveBeenCalledTimes(1)
    clock.ms = 100
    live.source('level', null)
    expect(make).toHaveBeenCalledTimes(2)
  })

  it('reads a visual’s own stroke from the stroke it is linked to, and none from one that is not', () => {
    const { live } = liveWith(() => signals(), { beat: 0, strokeLevel: (id) => (id === 's1' ? 0.6 : 0) })
    expect(live.source('stroke', 's1')).toBeCloseTo(0.6)
    expect(live.source('stroke', null)).toBe(0)
  })

  it('says where a knob stands and how much of a visual shows, as the picture has them', () => {
    const place = { beat: 2, strokeLevel: () => 0 }
    const made = signals({ level: 0.5 })
    const { live } = liveWith(() => made, place)
    let set: VisualSet = addVisual(emptyVisualSet(), 'dot-wall', { lane: 0, beat: 8, beats: 8 }).set
    set = setVisualKnob(set, set.list[0].id, 'level', { value: 0.8, follows: 'level' })
    const [visual] = set.list
    expect(live.knob(visual, visual.knobs.level)).toBeCloseTo(knobNow(visual.knobs.level, made, 0))
    // Before its stretch it does not show.
    expect(live.shows(visual)).toBe(0)
    place.beat = 12
    expect(live.shows(visual)).toBeCloseTo(knobNow(visual.knobs.level, made, 0))
    // A linked one shows with its stroke.
    const linked = linkVisual(set, visual.id, 's1').list[0]
    expect(live.shows(linked)).toBe(0)
  })
})

describe('knobReach', () => {
  it('is nothing while nothing is followed', () => {
    expect(knobReach({ value: 0.5, follows: null })).toEqual({ below: 0, above: 0 })
  })

  it.each(['level', 'low', 'hits', 'energy', 'place'] as const)('is what the knob comes to with %s at rest and full', (follows) => {
    for (const value of [0, 0.3, 0.7, 1]) {
      const knob = { value, follows }
      // Every reading a source can be at, through the engine's own sum.
      const at = [0, 0.25, 0.5, 0.75, 1].map((level) => knobNow(knob, signals({ level, low: level, hits: level, energy: level, place: level } as Partial<VisualSignals>), 0))
      const { below, above } = knobReach(knob)
      expect(Math.min(...at)).toBeGreaterThanOrEqual(value - below - 1e-6)
      expect(Math.max(...at)).toBeLessThanOrEqual(value + above + 1e-6)
    }
  })
})
