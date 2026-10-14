import { describe, expect, it } from 'vitest'

import { ParamLane, reversedSourceSec } from '@kieranklaassen/live-mix'
import { chordMoves } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES, variantOnChord, variantSampleId } from '@/audio/factory-sounds'

import { strokePlace } from './paint-depth'
import {
  AUTOMATION_FLOOR_DB,
  AUTOMATION_RANGE_DB,
  AUTOMATION_RELEASE_SEC,
  automationBreakpoints,
  automationDb,
  regionToClip,
  sampleSourceId,
} from './regions-to-clips'
import { effectiveFades, reverseClip, strokeGainDb } from './timeline-clips'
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

  it('adds the stroke\u2019s own level to what its brush size gives', () => {
    expect(regionToClip(region({ gainDb: -6 })).gainDb).toBe(-6)
    expect(regionToClip(region({ rows: 4, gainDb: -6 })).gainDb).toBeCloseTo(0, 10)
    expect(regionToClip(region({ rows: 1, gainDb: 3 })).gainDb).toBe(strokeGainDb(1) + 3)
  })

  it('adds the stroke\u2019s own level to what its place on the field takes off as well', () => {
    const stroke = region({ row: 12, rows: 4, gainDb: -9 })
    const place = strokePlace(stroke, 1)
    expect(place.levelDb).toBeLessThan(0)
    expect(regionToClip(stroke, undefined, 1).gainDb).toBe(strokeGainDb(4) - 9 + place.levelDb)
    // Its place is the same wherever its level stands.
    expect(regionToClip(stroke, undefined, 1).pan).toBe(place.pan)
  })

  it('names no place on a flat field, so the clip plays straight into its track', () => {
    const clip = regionToClip(region({ row: 12 }))
    expect(clip.gainDb).toBe(0)
    expect(clip).not.toHaveProperty('pan')
    expect(clip).not.toHaveProperty('lowpassHz')
    expect(clip).not.toHaveProperty('spaceDb')
    expect(regionToClip(region({ row: 12 }), undefined, 0)).toEqual(clip)
  })

  it('writes where the stroke sits in depth onto the clip, on top of its brush size', () => {
    const stroke = region({ row: 12, rows: 4 })
    const place = strokePlace(stroke)
    const clip = regionToClip(stroke, undefined, 1)
    expect(clip.gainDb).toBe(strokeGainDb(4) + place.levelDb)
    expect(clip.pan).toBe(place.pan)
    expect(clip.lowpassHz).toBe(place.lowpassHz)
    expect(clip.spaceDb).toBe(place.spaceDb)
    // Half the depth is the place of a stroke half as far down.
    expect(regionToClip(stroke, undefined, 0.5).gainDb).toBe(
      strokeGainDb(4) + strokePlace(stroke, 0.5).levelDb,
    )
  })

  it('places a stroke in front too, in the middle with nothing taken off, so it can be moved back as it sounds', () => {
    const clip = regionToClip(region({ row: 0 }), undefined, 1)
    expect(clip.gainDb).toBe(0)
    expect(clip.pan).toBe(0)
    expect(clip).not.toHaveProperty('lowpassHz')
    expect(clip).not.toHaveProperty('spaceDb')
  })

  it('turns the brush size into the clip gain', () => {
    expect(regionToClip(region({ rows: 1 })).gainDb).toBe(-6)
    expect(regionToClip(region({ rows: 2 })).gainDb).toBe(0)
    expect(regionToClip(region({ rows: 3 })).gainDb).toBeCloseTo(3.51, 2)
    expect(regionToClip(region({ rows: 4 })).gainDb).toBe(6)
  })

  it('names the audio of a stroke\u2019s chords as the clip\u2019s turns, and the first of them as what it plays', () => {
    const bank = FACTORY_SAMPLES.find((each) => chordMoves(each.sound).length >= 2) ?? FACTORY_SAMPLES[0]
    const [one, two] = chordMoves(bank.sound)
    const of = (overrides: Partial<SampleRegion>) => regionToClip(region({ sampleId: bank.id, url: bank.url, ...overrides }))
    const onChord = (step: number, variant?: number) => String(variantOnChord(bank.id, variant, step))
    // No chords: the clip is what it was, with no word of turns.
    expect('turns' in of({})).toBe(false)
    const turning = of({ chords: { steps: [0, one, two], every: 4 } })
    expect(turning.sourceId).toBe(String(bank.id))
    expect(turning.turns).toEqual({ sourceIds: [String(bank.id), onChord(one), onChord(two)], every: 4 })
    // A chord a pass says nothing of how long: the engine's own.
    expect(of({ chords: { steps: [one, 0], every: 1 } })).toMatchObject({ sourceId: onChord(one), turns: { sourceIds: [onChord(one), String(bank.id)] } })
    expect('every' in (of({ chords: { steps: [one, 0], every: 1 } }).turns ?? {})).toBe(false)
    // Held on one chord it plays that chord's audio and takes no turns.
    const held = of({ chords: { steps: [two], every: 1 } })
    expect(held.sourceId).toBe(onChord(two))
    expect('turns' in held).toBe(false)
    // A stroke that varies plays its variant on each chord.
    const variant = variantSampleId(bank.sound, 471, { pattern: 35 })
    expect(of({ variant, chords: { steps: [0, one], every: 2 } }).turns).toEqual({ sourceIds: [onChord(0, variant), onChord(one, variant)], every: 2 })
    // Chords on what is no factory sound are not read: the take plays as it is.
    const take = regionToClip(region({ chords: { steps: [0, 1], every: 4 } }))
    expect(take.sourceId).toBe('7')
    expect('turns' in take).toBe(false)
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

  it('never loops a sound that keeps time and ends, however long the stroke: a fill or a rise plays once', () => {
    const banked = (number: number) => FACTORY_SAMPLES.find((sample) => sample.sound.number === number)!
    const of = (number: number, overrides: Partial<SampleRegion> = {}) =>
      region({ sampleId: banked(number).id, offsetSec: 0, sourceDurationSec: 2, durationSec: 14, ...overrides })
    // A fill and a rise of one bar, seven bars long as a piece written elsewhere may hold them.
    for (const number of [437, 471]) {
      const clip = regionToClip(of(number))
      expect(clip, String(number)).not.toHaveProperty('loop')
      expect(clip, String(number)).not.toHaveProperty('loopStartSec')
      expect(clip, String(number)).not.toHaveProperty('loopEndSec')
      expect(regionToClip(of(number, { reversed: true })), String(number)).not.toHaveProperty('loop')
      // A variant of one ends as it does.
      const variant = variantSampleId(banked(number).sound, 7, { touch: 25 })
      expect(regionToClip(of(number, { sampleId: variant })), String(number)).not.toHaveProperty('loop')
    }
    // A groove, a single hit, an upload, a made sound and a take come round as before.
    for (const sampleId of [banked(401).id, banked(451).id, 41, 2_000_000_003, 3_000_000_001]) {
      expect(regionToClip(of(401, { sampleId })), String(sampleId)).toMatchObject({ loop: true, loopStartSec: 0, loopEndSec: 2 })
    }
  })

  it('spells out the part a looping stroke repeats: its offset to the end of the source', () => {
    expect(regionToClip(region({ durationSec: 20 }))).toMatchObject({
      offsetSec: 1.5,
      loop: true,
      loopStartSec: 1.5,
      loopEndSec: 10,
    })
    expect(regionToClip(region())).not.toHaveProperty('loopStartSec')
  })

  it('a reversed stroke names the part of the source it plays from the other end', () => {
    // 1.5 s into the sound as it plays backwards, for 4 s: source seconds 4.5 to 8.5.
    const clip = regionToClip(region({ reversed: true }))
    expect(clip).toMatchObject({ reversed: true, offsetSec: 4.5, durationSec: 4 })
    expect(clip).not.toHaveProperty('loop')
    expect(regionToClip(region())).not.toHaveProperty('reversed')
    // Untrimmed, the whole source backwards.
    expect(regionToClip(region({ reversed: true, offsetSec: 0, durationSec: 10 })).offsetSec).toBe(0)
  })

  it('a reversed stroke that repeats cycles over the source up to its offset short of the end', () => {
    expect(regionToClip(region({ reversed: true, durationSec: 20 }))).toMatchObject({
      reversed: true,
      offsetSec: 0,
      loop: true,
      loopStartSec: 0,
      loopEndSec: 8.5,
    })
  })

  it('a stroke that repeats all of its sound, turned round, is read by the engine as what it played, the other way', () => {
    // The second of the 10 s source a stroke's clip reads `sec` seconds after it starts: a reversed clip as the
    // engine reads its mirrored copy (`reversedSourceSec`), a forward one round its loop region from its offset.
    const sourceSec = (stroke: SampleRegion, sec: number): number => {
      const clip = regionToClip(stroke)
      if (clip.reversed) return reversedSourceSec(clip, 10, sec)!
      const top = clip.loopStartSec!
      return top + ((clip.offsetSec - top + sec) % (clip.loopEndSec! - top))
    }
    const strokes = [
      region({ offsetSec: 0, durationSec: 25 }),
      region({ offsetSec: 0, durationSec: 17, phaseSec: 4 }),
      region({ offsetSec: 0, durationSec: 3, phaseSec: 8.5 }),
    ]
    for (const forwards of strokes) {
      const backwards = reverseClip(forwards)
      expect(regionToClip(backwards)).toMatchObject({ reversed: true, loop: true, loopStartSec: 0, loopEndSec: 10 })
      for (let sec = 0.013; sec < forwards.durationSec; sec += 0.171) {
        expect(sourceSec(backwards, sec), `at ${sec}`).toBeCloseTo(sourceSec(forwards, forwards.durationSec - sec), 9)
      }
    }
  })

  it('enters the part a looping stroke repeats as far in as the stroke begins: the piece after a cut inside a repeat', () => {
    // It repeats source seconds 1.5 to 10 and begins 3 s into a repeat: it enters at 4.5 s and comes round to 1.5 s.
    expect(regionToClip(region({ durationSec: 20, phaseSec: 3 }))).toMatchObject({
      offsetSec: 4.5,
      durationSec: 20,
      loop: true,
      loopStartSec: 1.5,
      loopEndSec: 10,
    })
    // Shorter than a repeat and still across the top of the sound: it loops, where one from the top would not.
    expect(regionToClip(region({ durationSec: 6, phaseSec: 3 }))).toMatchObject({ offsetSec: 4.5, loop: true, loopStartSec: 1.5, loopEndSec: 10 })
    // Backwards the part is the source's start to its offset short of the end, entered as far into it as it plays.
    expect(regionToClip(region({ reversed: true, durationSec: 20, phaseSec: 3 }))).toMatchObject({
      reversed: true,
      offsetSec: 3,
      loop: true,
      loopStartSec: 0,
      loopEndSec: 8.5,
    })
    // No phase, or none to speak of: the clip is as it always was.
    expect(regionToClip(region({ durationSec: 20, phaseSec: 0 }))).toEqual(regionToClip(region({ durationSec: 20 })))
  })

  it('leaves a reversed stroke of an undecoded sound where it is until the length is known', () => {
    const clip = regionToClip(region({ reversed: true, offsetSec: 0, sourceDurationSec: null }))
    expect(clip).toMatchObject({ reversed: true, offsetSec: 0 })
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

  it('is the lane from a second on, for a render that starts there: it opens on the level the lane has then', () => {
    const flat = region({ startSec: 4, durationSec: 8, automation: [[0.25, 0.5]] })
    // Part of the way along the stroke: the level there, and the bends before it left out.
    expect(automationBreakpoints([flat], 8)).toEqual([
      { timeSec: 8, value: -20, curve: 'linear' },
      { timeSec: 12, value: -20, curve: 'linear' },
      { timeSec: 12 + AUTOMATION_RELEASE_SEC, value: 0, curve: 'step' },
    ])
    // Ahead of the stroke: unity up to it, as from the top of the loop.
    expect(automationBreakpoints([flat], 2)).toEqual([{ timeSec: 2, value: 0, curve: 'step' }, ...automationBreakpoints([flat]).slice(1)])
    // Where the stroke starts: the lane as it is from there.
    expect(automationBreakpoints([flat], 4)).toEqual(automationBreakpoints([flat]).slice(1))
    // Once the stroke and its release are over there is no lane left.
    expect(automationBreakpoints([flat], 12 + AUTOMATION_RELEASE_SEC)).toEqual([])
    // From the top of the loop it is the lane itself.
    expect(automationBreakpoints([flat], 0)).toEqual(automationBreakpoints([flat]))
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
