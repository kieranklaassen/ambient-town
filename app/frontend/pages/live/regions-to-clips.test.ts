import { describe, expect, it } from 'vitest'

import { ParamLane } from '@kieranklaassen/live-mix'

import {
  AUTOMATION_FLOOR_DB,
  AUTOMATION_RANGE_DB,
  AUTOMATION_RELEASE_SEC,
  arrangeBySample,
  automationBreakpoints,
  automationDb,
  regionToClip,
  regionsToClips,
  sampleSourceId,
} from './regions-to-clips'
import { effectiveFades } from './timeline-clips'
import { createSampleRegion, type SampleRegion } from './timeline-model'

// 3..7 s on the timeline, entering a 10 s source at 1.5 s.
function region(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 7, name: 'a', url: '/a.wav', startSec: 3, sourceDurationSec: 10 }),
    id: 'r1',
    offsetSec: 1.5,
    durationSec: 4,
    ...overrides,
  }
}

describe('regionToClip', () => {
  it('maps a stroke one-to-one onto a linear clip with unity gain', () => {
    expect(regionToClip(region({ fadeInSec: 0.25, fadeOutSec: 0.5 }))).toEqual({
      id: 'r1',
      sourceId: '7',
      startSec: 3,
      offsetSec: 1.5,
      durationSec: 4,
      fadeInSec: 0.25,
      fadeOutSec: 0.5,
      fadeCurve: 'linear',
      gainDb: 0,
    })
    expect(sampleSourceId(7)).toBe('7')
  })

  it('plays the fades it is handed instead of the stroke’s own', () => {
    const clip = regionToClip(region({ fadeInSec: 0.25 }), { fadeInSec: 1, fadeOutSec: 2 })
    expect(clip.fadeInSec).toBe(1)
    expect(clip.fadeOutSec).toBe(2)
  })

  it('turns the brush size into the clip gain', () => {
    expect(regionToClip(region({ rows: 1 })).gainDb).toBe(-6)
    expect(regionToClip(region({ rows: 2 })).gainDb).toBe(0)
    expect(regionToClip(region({ rows: 3 })).gainDb).toBeCloseTo(3.51, 2)
    expect(regionToClip(region({ rows: 4 })).gainDb).toBe(6)
  })

  it('loops a stroke longer than the rest of its source, and only then', () => {
    // 8.5 s of the source are left after the 1.5 s offset.
    expect(regionToClip(region({ durationSec: 8.5 }))).not.toHaveProperty('loop')
    expect(regionToClip(region({ durationSec: 9 })).loop).toBe(true)
    expect(regionToClip(region({ durationSec: 9, offsetSec: 0 }))).not.toHaveProperty('loop')
    // Nothing is known to repeat until the sample has decoded.
    expect(regionToClip(region({ durationSec: 30, sourceDurationSec: null }))).not.toHaveProperty(
      'loop',
    )
  })
})

describe('regionsToClips', () => {
  it('maps every sounding stroke in order', () => {
    const clips = regionsToClips([region(), region({ id: 'r2', startSec: 12, rows: 4 })], new Map())
    expect(clips.map((clip) => clip.id)).toEqual(['r1', 'r2'])
    expect(clips.map((clip) => clip.gainDb)).toEqual([0, 6])
    expect(clips[1].startSec).toBe(12)
  })

  it('leaves muted strokes out', () => {
    const clips = regionsToClips(
      [region(), region({ id: 'quiet', muted: true }), region({ id: 'r3', startSec: 20 })],
      new Map(),
    )
    expect(clips.map((clip) => clip.id)).toEqual(['r1', 'r3'])
    expect(regionsToClips([region({ muted: true })], new Map())).toEqual([])
  })

  it('sets loop on the strokes that outlast their source', () => {
    const clips = regionsToClips([region(), region({ id: 'long', durationSec: 20 })], new Map())
    expect(clips[0]).not.toHaveProperty('loop')
    expect(clips[1].loop).toBe(true)
  })

  it('prefers the overlap-derived fades so the drawn crossfade is the played one', () => {
    const a = region({ id: 'a', sampleId: 1, startSec: 0, offsetSec: 0 })
    const b = region({ id: 'b', sampleId: 2, startSec: 3, offsetSec: 0 })
    const fades = effectiveFades([a, b])
    const clips = regionsToClips([a, b], fades)
    expect(clips[0].fadeOutSec).toBe(fades.get('a')?.fadeOutSec)
    expect(clips[1].fadeInSec).toBe(fades.get('b')?.fadeInSec)
    expect(clips[0].fadeOutSec).toBe(1)
  })

  it('plays strokes on separate rows at full length, without a crossfade', () => {
    const a = region({ id: 'a', startSec: 0, row: 0 })
    const b = region({ id: 'b', startSec: 3, row: 2 })
    const clips = regionsToClips([a, b], effectiveFades([a, b]))
    expect(clips[0].fadeOutSec).toBe(0)
    expect(clips[1].fadeInSec).toBe(0)
  })

  it('falls back to a stroke’s own fades when the map has none for it', () => {
    const clips = regionsToClips([region({ fadeInSec: 0.25, fadeOutSec: 0.5 })], new Map())
    expect(clips[0].fadeInSec).toBe(0.25)
    expect(clips[0].fadeOutSec).toBe(0.5)
  })
})

describe('automationDb', () => {
  it('maps the top of the stroke to unity and spans 40 dB below it', () => {
    expect(AUTOMATION_RANGE_DB).toBe(40)
    expect(automationDb(1)).toBe(0)
    expect(automationDb(0.75)).toBe(-10)
    expect(automationDb(0.5)).toBe(-20)
    expect(automationDb(0.25)).toBe(-30)
    expect(automationDb(0.01)).toBeCloseTo(-39.6, 10)
  })

  it('drops to the silence floor at the bottom', () => {
    expect(AUTOMATION_FLOOR_DB).toBe(-60)
    expect(automationDb(0)).toBe(-60)
    expect(automationDb(-0.5)).toBe(-60)
  })

  it('never boosts above unity', () => {
    expect(automationDb(1.5)).toBe(0)
  })
})

describe('automationBreakpoints', () => {
  // 4..12 s, fading from full level through −20 dB to silence.
  const fading = region({
    id: 'fade',
    startSec: 4,
    durationSec: 8,
    automation: [
      [0, 1],
      [0.5, 0.5],
      [1, 0],
    ],
  })

  it('places the line at the stroke’s seconds, in dB', () => {
    const points = automationBreakpoints([fading])
    expect(points.map(({ timeSec, value }) => [timeSec, value]).slice(1, -1)).toEqual([
      // Entering at the first level, then the three breakpoints, then the end.
      [4, 0],
      [4, 0],
      [8, -20],
      [12, -60],
      [12, -60],
    ])
    expect(points.slice(1, -1).every((point) => point.curve === 'linear')).toBe(true)
  })

  it('returns to 0 dB 20 ms after the stroke ends', () => {
    expect(AUTOMATION_RELEASE_SEC).toBe(0.02)
    const last = automationBreakpoints([fading]).at(-1)!
    expect(last.timeSec).toBeCloseTo(12.02, 10)
    expect(last.value).toBe(0)
    expect(last.curve).toBe('step')
  })

  it('holds unity from the top of the loop up to the first automated stroke', () => {
    expect(automationBreakpoints([fading])[0]).toEqual({ timeSec: 0, value: 0, curve: 'step' })
    // A stroke at the origin needs no lead-in.
    const first = automationBreakpoints([{ ...fading, startSec: 0 }])[0]
    expect(first).toEqual({ timeSec: 0, value: 0, curve: 'linear' })
    expect(automationBreakpoints([{ ...fading, startSec: 0 }])).toHaveLength(6)
  })

  it('holds a single breakpoint’s level across the whole stroke', () => {
    const flat = region({ startSec: 4, durationSec: 8, automation: [[0.25, 0.5]] })
    expect(automationBreakpoints([flat]).slice(1)).toEqual([
      { timeSec: 4, value: -20, curve: 'linear' },
      { timeSec: 6, value: -20, curve: 'linear' },
      { timeSec: 12, value: -20, curve: 'linear' },
      { timeSec: 12 + AUTOMATION_RELEASE_SEC, value: 0, curve: 'step' },
    ])
  })

  it('adds nothing for strokes without automation or muted ones', () => {
    expect(automationBreakpoints([])).toEqual([])
    expect(automationBreakpoints([region()])).toEqual([])
    expect(automationBreakpoints([{ ...fading, muted: true }])).toEqual([])
    expect(automationBreakpoints([region(), { ...fading, muted: true }])).toEqual([])
  })

  it('lays the strokes out in time order whatever order they were painted in', () => {
    const later = { ...fading, id: 'later', startSec: 20, durationSec: 4 }
    const times = automationBreakpoints([later, fading]).map((point) => point.timeSec)
    expect(times).toEqual([...times].sort((a, b) => a - b))
    expect(times[1]).toBe(4)
    expect(times.at(-1)).toBeCloseTo(24.02, 10)
  })

  it('reads on a lane as unity everywhere but under the automated strokes', () => {
    const swell: SampleRegion = {
      ...fading,
      id: 'swell',
      startSec: 20,
      durationSec: 4,
      automation: [
        [0, 0.5],
        [1, 1],
      ],
    }
    // The engine's level lane for a brush track (see `LiveEngine.brushTrack`).
    const lane = new ParamLane({ min: -60, max: 12, defaultValue: 0 })
    lane.replace(automationBreakpoints([fading, swell]))
    // Before the first stroke: a plain stroke of the same sample plays at its own level.
    expect(lane.valueAt(0)).toBe(0)
    expect(lane.valueAt(3.9)).toBe(0)
    expect(lane.valueAt(4)).toBe(0)
    expect(lane.valueAt(6)).toBeCloseTo(-10, 5)
    expect(lane.valueAt(8)).toBeCloseTo(-20, 5)
    expect(lane.valueAt(10)).toBeCloseTo(-40, 5)
    expect(lane.valueAt(11.999)).toBeLessThan(-59)
    // Between the strokes and after the last one.
    expect(lane.valueAt(12.02)).toBe(0)
    expect(lane.valueAt(16)).toBe(0)
    expect(lane.valueAt(19.99)).toBe(0)
    expect(lane.valueAt(20)).toBeCloseTo(-20, 5)
    expect(lane.valueAt(22)).toBeCloseTo(-10, 5)
    expect(lane.valueAt(24.02)).toBe(0)
    expect(lane.valueAt(30)).toBe(0)
  })
})

describe('arrangeBySample', () => {
  const pad = region({ id: 'pad-1', sampleId: 7, startSec: 0 })
  const bell = region({ id: 'bell-1', sampleId: 9, startSec: 2, rows: 4 })
  const padAgain = region({
    id: 'pad-2',
    sampleId: 7,
    startSec: 10,
    automation: [
      [0, 0.5],
      [1, 1],
    ],
  })

  it('groups the strokes by sample, in the order the samples first appear', () => {
    const arrangement = arrangeBySample([pad, bell, padAgain], new Map())
    expect(arrangement.map((part) => part.sampleId)).toEqual([7, 9])
    expect(arrangement[0].clips.map((clip) => clip.id)).toEqual(['pad-1', 'pad-2'])
    expect(arrangement[1].clips.map((clip) => clip.id)).toEqual(['bell-1'])
    expect(Object.keys(arrangement[0]).sort()).toEqual(['automation', 'clips', 'sampleId'])
  })

  it('gives each sample its own clips and its own level lane', () => {
    const [pads, bells] = arrangeBySample([pad, bell, padAgain], new Map())
    expect(pads.clips).toEqual(regionsToClips([pad, padAgain], new Map()))
    expect(pads.automation).toEqual(automationBreakpoints([pad, padAgain]))
    expect(pads.automation.length).toBeGreaterThan(0)
    expect(bells.clips).toEqual([regionToClip(bell)])
    expect(bells.clips[0].gainDb).toBe(6)
    // The bell has no automated stroke: its track stays at unity.
    expect(bells.automation).toEqual([])
  })

  it('hands the crossfades through to the clips', () => {
    const overlapping = region({ id: 'pad-3', sampleId: 7, startSec: 3 })
    const regions = [pad, overlapping]
    const [pads] = arrangeBySample(regions, effectiveFades(regions))
    expect(pads.clips[0].fadeOutSec).toBe(1)
    expect(pads.clips[1].fadeInSec).toBe(1)
  })

  it('keeps a sample whose strokes are all muted, playing nothing', () => {
    const arrangement = arrangeBySample([{ ...pad, muted: true }, bell], new Map())
    expect(arrangement[0]).toEqual({ sampleId: 7, clips: [], automation: [] })
    expect(arrangement[1].clips).toHaveLength(1)
  })

  it('is empty for an empty field', () => {
    expect(arrangeBySample([], new Map())).toEqual([])
  })
})
