import { describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES, variantSampleId } from '@/audio/factory-sounds'

import {
  MIN_CLIP_SEC,
  AUTOMATION_RANGE_DB,
  addAutomationPoint,
  applySourceDuration,
  automationHeardAt,
  automationValueAt,
  clipBetween,
  clipEndSec,
  clipPhaseSec,
  clipRepeats,
  crossfadedEdges,
  duplicateClip,
  pasteClip,
  effectiveFades,
  eraseSpan,
  fadesCarriedOver,
  fromTheTop,
  heldToSound,
  isClipLooping,
  levelWaveScale,
  mostLengthSec,
  moveAutomationPoint,
  moveClip,
  moveClipRows,
  passLengthSec,
  passSourceStartSec,
  quantizeClip,
  removeAutomationPoint,
  reverseClip,
  rowsOverlap,
  setClipGain,
  setFadeIn,
  setFadeOut,
  settledPhase,
  soundingPassSec,
  splitClip,
  strokeGainDb,
  trimClipEnd,
  trimClipStart,
  cropStrokes,
  repeatStrokes,
} from './timeline-clips'
import {
  LOOP_LENGTH_SEC,
  MAX_STROKE_ROWS,
  STROKE_GAIN_MAX_DB,
  STROKE_GAIN_MIN_DB,
  createSampleRegion,
  type AutomationPoint,
  type SampleRegion,
} from './timeline-model'

/**
 * The second of its sound a stroke that repeats plays `sec` seconds after it starts, as the engine reads it
 * (`regionToClip`, live-mix `mirrorSlice`): forwards from its offset, backwards down from that offset short of
 * the sound's end, each `phaseSec` into the part it repeats.
 */
function soundSecAt(stroke: SampleRegion, sec: number): number {
  const pass = passLengthSec(stroke)!
  const along = (clipPhaseSec(stroke) + sec) % pass
  return stroke.reversed ? stroke.sourceDurationSec! - stroke.offsetSec - along : stroke.offsetSec + along
}

function clip(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4 }),
    durationSec: 6,
    sourceDurationSec: 6,
    ...overrides,
  }
}

describe('passSourceStartSec', () => {
  it('is the offset on a forward stroke, and null until the sample is decoded', () => {
    expect(passSourceStartSec(clip({ offsetSec: 1, durationSec: 3 }))).toBe(1)
    expect(passSourceStartSec(clip({ sourceDurationSec: null }))).toBeNull()
  })

  it('on a reversed stroke is where the part it reads backwards begins', () => {
    // 3 s of a 6 s sound, entered 1 s into it as it plays backwards: source seconds 2 to 5.
    expect(passSourceStartSec(clip({ reversed: true, offsetSec: 1, durationSec: 3 }))).toBe(2)
    // A repeating stroke reads everything up to its offset short of the end.
    expect(passSourceStartSec(clip({ reversed: true, offsetSec: 1, durationSec: 12 }))).toBe(0)
    expect(passSourceStartSec(clip({ reversed: true }))).toBe(0)
  })
})

describe('reverseClip', () => {
  it('plays the same part of the sound the other way, and back again', () => {
    const forwards = clip({ offsetSec: 1, durationSec: 3 })
    const backwards = reverseClip(forwards)
    expect(backwards).toMatchObject({ reversed: true, offsetSec: 2, durationSec: 3 })
    // The same source seconds either way.
    expect(passSourceStartSec(backwards)).toBe(passSourceStartSec(forwards))
    expect(reverseClip(backwards)).toEqual(forwards)
  })

  it('keeps the trim of a stroke that repeats, so it repeats as often as before', () => {
    const forwards = clip({ offsetSec: 1, durationSec: 12 })
    const backwards = reverseClip(forwards)
    expect(backwards).toMatchObject({ reversed: true, offsetSec: 1 })
    expect(clipRepeats(backwards)).toBe(clipRepeats(forwards))
  })

  it('turns a stroke that repeats round so it plays what it played, the other way', () => {
    const mirrored = (forwards: SampleRegion) => {
      const backwards = reverseClip(forwards)
      expect(backwards.reversed).toBe(!forwards.reversed)
      expect(isClipLooping(backwards)).toBe(true)
      for (let sec = 0.013; sec < forwards.durationSec; sec += 0.171) {
        expect(soundSecAt(backwards, sec), `at ${sec}`).toBeCloseTo(soundSecAt(forwards, forwards.durationSec - sec), 9)
      }
      expect(reverseClip(backwards)).toEqual(forwards)
      return backwards
    }
    // Whole repeats: it begins at the top either way, as it always did.
    expect('phaseSec' in mirrored(clip({ durationSec: 12 }))).toBe(false)
    // Two and a half times its sound: it ended halfway through, so backwards it begins halfway.
    expect(mirrored(clip({ durationSec: 15 }))).toMatchObject({ offsetSec: 0, phaseSec: 3 })
    // The piece after a cut inside a repeat that runs to the end of whole repeats: backwards it begins at the top,
    // and ends where the cut fell.
    const piece = clip({ startSec: 6, durationSec: 10, phaseSec: 2 })
    expect('phaseSec' in mirrored(piece)).toBe(false)
    // One that begins and ends partway, and one shorter than its sound that comes round.
    expect(mirrored(clip({ durationSec: 9, phaseSec: 2 }))).toMatchObject({ phaseSec: 1 })
    expect(mirrored(clip({ durationSec: 1.5, phaseSec: 5 }))).toMatchObject({ phaseSec: 5.5 })
    // And one that is reversed already turns back the same way.
    mirrored(clip({ durationSec: 15, reversed: true }))
    mirrored(clip({ durationSec: 9, phaseSec: 2, reversed: true }))
  })

  it('turns one that repeats from an offset round onto a part as long, that much earlier in its sound', () => {
    // 1 s into a 6 s sound it repeats seconds 1..6. Backwards a stroke repeats the sound's start up to its
    // offset short of the end (`passSourceStartSec`), seconds 0..5: every second it plays is the offset earlier.
    for (const forwards of [clip({ offsetSec: 1, durationSec: 12.5 }), clip({ offsetSec: 1, durationSec: 9, phaseSec: 2 })]) {
      const backwards = reverseClip(forwards)
      for (let sec = 0.013; sec < forwards.durationSec; sec += 0.171) {
        expect(soundSecAt(backwards, sec), `at ${sec}`).toBeCloseTo(soundSecAt(forwards, forwards.durationSec - sec) - 1, 9)
      }
      expect(reverseClip(backwards)).toEqual(forwards)
    }
  })

  it('only flips the flag while the sample is not decoded', () => {
    const pending = clip({ sourceDurationSec: null })
    expect(reverseClip(pending)).toEqual({ ...pending, reversed: true })
  })

  it('leaves everything else about the stroke alone', () => {
    const drawn = clip({ fadeInSec: 1, fadeOutSec: 2, rows: 3, automation: [[0, 0.5]] })
    expect(reverseClip(drawn)).toEqual({ ...drawn, reversed: true })
  })
})

describe('passLengthSec / clipRepeats / isClipLooping', () => {
  it('measures one pass from where the stroke enters the source', () => {
    expect(passLengthSec(clip())).toBe(6)
    expect(passLengthSec(clip({ offsetSec: 1 }))).toBe(5)
    expect(passLengthSec(clip({ sourceDurationSec: null }))).toBeNull()
  })

  it('never reports a pass shorter than the minimum clip', () => {
    expect(passLengthSec(clip({ offsetSec: 6 }))).toBe(MIN_CLIP_SEC)
  })

  it('plays one pass until the stroke outlives the source, then counts the repeats', () => {
    expect(clipRepeats(clip({ durationSec: 3 }))).toBe(1)
    expect(clipRepeats(clip({ durationSec: 6 }))).toBe(1)
    expect(clipRepeats(clip({ durationSec: 12 }))).toBe(2)
    expect(clipRepeats(clip({ durationSec: 7.5, offsetSec: 1 }))).toBeCloseTo(1.5, 5)
    // Nothing repeats while the source length is still unknown.
    expect(clipRepeats(clip({ durationSec: 30, sourceDurationSec: null }))).toBe(1)
  })

  it('loops only once the stroke is longer than what is left of the source', () => {
    expect(isClipLooping(clip({ durationSec: 6 }))).toBe(false)
    expect(isClipLooping(clip({ durationSec: 6 + 1e-9 }))).toBe(false)
    expect(isClipLooping(clip({ durationSec: 6.1 }))).toBe(true)
    expect(isClipLooping(clip({ durationSec: 5.5, offsetSec: 1 }))).toBe(true)
    expect(isClipLooping(clip({ durationSec: 30, sourceDurationSec: null }))).toBe(false)
  })
})

describe('strokeGainDb', () => {
  it('plays the default two rows at the sample\u2019s own level and 6 dB per doubling', () => {
    expect(strokeGainDb(2)).toBe(0)
    expect(strokeGainDb(4)).toBe(6)
    expect(strokeGainDb(1)).toBe(-6)
    expect(strokeGainDb(3)).toBeCloseTo(6 * Math.log2(1.5), 10)
  })

  it('clamps to the brush sizes the field has', () => {
    expect(strokeGainDb(0)).toBe(-6)
    expect(strokeGainDb(16)).toBe(strokeGainDb(MAX_STROKE_ROWS))
    expect(strokeGainDb(2.4)).toBe(0)
  })
})

describe('rowsOverlap', () => {
  const at = (row: number, rows: number) => clip({ row, rows })

  it('is true when the strokes share a row, from either side', () => {
    expect(rowsOverlap(at(0, 2), at(1, 2))).toBe(true)
    expect(rowsOverlap(at(1, 2), at(0, 2))).toBe(true)
    expect(rowsOverlap(at(0, 4), at(2, 1))).toBe(true)
    expect(rowsOverlap(at(3, 1), at(3, 1))).toBe(true)
  })

  it('is false for strokes that only touch', () => {
    expect(rowsOverlap(at(0, 2), at(2, 2))).toBe(false)
    expect(rowsOverlap(at(2, 2), at(0, 2))).toBe(false)
    expect(rowsOverlap(at(0, 1), at(5, 4))).toBe(false)
  })
})

describe('moveClip', () => {
  it('shifts startSec and leaves the source slice untouched', () => {
    const moved = moveClip(clip(), 2)
    expect(moved.startSec).toBeCloseTo(6, 5)
    expect(moved.offsetSec).toBe(0)
    expect(moved.durationSec).toBe(6)
  })

  it('clamps so the clip stays inside the loop', () => {
    const moved = moveClip(clip(), LOOP_LENGTH_SEC)
    expect(moved.startSec).toBeCloseTo(LOOP_LENGTH_SEC - 6, 5)
  })

  it('clamps at the timeline origin', () => {
    expect(moveClip(clip(), -10).startSec).toBe(0)
  })
})

describe('moveClipRows', () => {
  it('moves the stroke by whole rows and nothing else', () => {
    const moved = moveClipRows(clip(), 3, 8)
    expect(moved.row).toBe(3)
    expect(moved).toEqual({ ...clip({ id: moved.id }), row: 3 })
    expect(moveClipRows(clip(), 1.4, 8).row).toBe(1)
  })

  it('keeps the whole stroke inside the field', () => {
    expect(moveClipRows(clip({ rows: 2 }), 10, 8).row).toBe(6)
    expect(moveClipRows(clip({ rows: 4 }), 10, 8).row).toBe(4)
    expect(moveClipRows(clip({ row: 3 }), -10, 8).row).toBe(0)
    // A field smaller than the brush pins it to the top.
    expect(moveClipRows(clip({ row: 0, rows: 4 }), 2, 3).row).toBe(0)
  })

  it('returns the same stroke when the row does not change', () => {
    const resting = clip()
    expect(moveClipRows(resting, 0, 8)).toBe(resting)
    expect(moveClipRows(resting, -2, 8)).toBe(resting)
  })
})

describe('trimClipStart', () => {
  it('moves the start into the source and shortens the clip', () => {
    const trimmed = trimClipStart(clip(), 2)
    expect(trimmed.startSec).toBeCloseTo(6, 5)
    expect(trimmed.offsetSec).toBeCloseTo(2, 5)
    expect(trimmed.durationSec).toBeCloseTo(4, 5)
  })

  it('stops at the source start when dragged out past it', () => {
    const trimmed = trimClipStart(clip({ startSec: 4, offsetSec: 1, durationSec: 5 }), -3)
    expect(trimmed.offsetSec).toBe(0)
    expect(trimmed.durationSec).toBeCloseTo(6, 5)
    expect(trimmed.startSec).toBeCloseTo(3, 5)
  })

  it('stops at the minimum clip length when dragged inward', () => {
    const trimmed = trimClipStart(clip(), 100)
    expect(trimmed.durationSec).toBeCloseTo(MIN_CLIP_SEC, 5)
  })

  it('does nothing while the source duration is unknown', () => {
    const pending = clip({ sourceDurationSec: null })
    expect(trimClipStart(pending, 2)).toBe(pending)
  })

  describe('on a stroke that repeats its source', () => {
    // 0..12 s, entering a 6 s source at 1 s: a 5 s pass played 2.4 times.
    const looping = clip({ id: 'a', startSec: 0, durationSec: 12, offsetSec: 1 })

    it('enters where the repeat had got to when dragged in past a repeat', () => {
      // 7 s in is 2 s into the second pass: source second 1 + 2.
      expect(trimClipStart(looping, 7)).toMatchObject({ startSec: 7, durationSec: 5, offsetSec: 3 })
      // Dragged in to a repeat: the top of the pass.
      expect(trimClipStart(looping, 5)).toMatchObject({ startSec: 5, durationSec: 7, offsetSec: 1 })
    })

    it('enters the source where an erase from the start to there would', () => {
      for (const by of [1, 2.5, 4.75, 4.98, 5, 5.25, 8, 11.5]) {
        const trimmed = trimClipStart(looping, by)
        expect(trimmed.offsetSec, `dragged in ${by}`).toBe(eraseSpan(looping, 0, by)[0].offsetSec)
        expect(trimmed.offsetSec, `dragged in ${by}`).toBeLessThan(6)
      }
    })

    it('comes back out as far as the start of the source', () => {
      const trimmed = trimClipStart(looping, 7)
      expect(trimClipStart(trimmed, -100)).toMatchObject({ startSec: 4, durationSec: 8, offsetSec: 0 })
    })
  })
})

/** A sound of the bank by its number: 437 a fill and 471 a rise, which keep time and end; 401 a groove that comes round; 451 a single hit. */
const banked = (number: number) => FACTORY_SAMPLES.find((sample) => sample.sound.number === number)!

/** A stroke of that sound from the start of the piece, two seconds long as the fill and the one bar rise are at 120. */
function strokeOf(number: number, overrides: Partial<SampleRegion> = {}): SampleRegion {
  const sample = banked(number)
  return clip({ sampleId: sample.id, name: sample.name, startSec: 0, durationSec: 2, sourceDurationSec: 2, ...overrides })
}

describe('mostLengthSec / heldToSound', () => {
  it('lets a stroke of a sound that keeps time and ends be as long as what is left of the sound, and no longer', () => {
    for (const number of [437, 471]) {
      expect(mostLengthSec(strokeOf(number)), String(number)).toBe(2)
      expect(mostLengthSec(strokeOf(number, { offsetSec: 0.5 })), String(number)).toBe(1.5)
      // At 96 the sound is a quarter longer, and so is the longest stroke of it.
      expect(mostLengthSec(strokeOf(number, { sourceDurationSec: 2.5 })), String(number)).toBe(2.5)
      // Not decoded yet, there is nothing to hold it to.
      expect(mostLengthSec(strokeOf(number, { sourceDurationSec: null })), String(number)).toBe(Infinity)
    }
    // A variant of the fill ends as the fill does.
    const variant = variantSampleId(banked(437).sound, 7, { touch: 25 })
    expect(mostLengthSec(strokeOf(437, { sampleId: variant }))).toBe(2)
  })

  it('sets no limit for a loop, a single hit, or a sound that is no factory sound: a longer stroke repeats those', () => {
    for (const stroke of [strokeOf(401, { sourceDurationSec: 4 }), strokeOf(451), clip()]) {
      expect(mostLengthSec(stroke), stroke.name).toBe(Infinity)
      const long = { ...stroke, durationSec: 16 }
      expect(heldToSound(long), stroke.name).toBe(long)
      expect(isClipLooping(long), stroke.name).toBe(true)
    }
  })

  it('touches no sound but those: an upload, a made sound, a take and a number no sound of the bank has', () => {
    // A file of the library, a made sound, a take, and a number in a pack's range with no pack fetched.
    for (const sampleId of [41, 2_000_000_003, 3_000_000_001, 1_000_001_001]) {
      const long = clip({ sampleId, startSec: 0, offsetSec: 0, sourceDurationSec: 2, durationSec: 16 })
      expect(mostLengthSec(long), String(sampleId)).toBe(Infinity)
      expect(heldToSound(long), String(sampleId)).toBe(long)
      expect(isClipLooping(long), String(sampleId)).toBe(true)
      expect(clipEndSec(trimClipEnd({ ...long, durationSec: 2 }, 100)), String(sampleId)).toBeCloseTo(LOOP_LENGTH_SEC, 5)
    }
  })

  it('ends a stroke of a fill or a rise with the sound, where it was made longer', () => {
    for (const number of [437, 471]) {
      const long = strokeOf(number, { durationSec: 16 })
      expect(isClipLooping(long)).toBe(true)
      const held = heldToSound(long)
      expect(held, String(number)).toMatchObject({ startSec: 0, durationSec: 2, offsetSec: 0, sourceDurationSec: 2 })
      expect(isClipLooping(held), String(number)).toBe(false)
      expect(clipRepeats(held), String(number)).toBe(1)
      // From partway into the sound it ends where the sound does.
      expect(heldToSound(strokeOf(number, { offsetSec: 0.5, durationSec: 16 })).durationSec, String(number)).toBe(1.5)
    }
  })

  it('gives back the same stroke when it is no longer than the sound, to the float dust beats in seconds leave', () => {
    for (const stroke of [strokeOf(437), strokeOf(437, { durationSec: 1 }), strokeOf(437, { durationSec: 2 + 1e-9 }), strokeOf(471, { sourceDurationSec: null, durationSec: 16 })]) {
      expect(heldToSound(stroke)).toBe(stroke)
    }
  })

  it('keeps the part of the level line that lay over the sound, and the fades inside what is left', () => {
    const long = strokeOf(437, {
      durationSec: 8,
      fadeInSec: 1,
      fadeOutSec: 4,
      automation: [
        [0, 1],
        [1, 0],
      ],
    })
    const held = heldToSound(long)
    expect(held.durationSec).toBe(2)
    // The first quarter of a line from 1 to 0, stretched back over the stroke.
    expect(held.automation).toEqual([
      [0, 1],
      [1, 0.75],
    ])
    expect(held.fadeInSec + held.fadeOutSec).toBeLessThanOrEqual(2)
  })

  it('holds a reversed stroke as it holds a forward one: read back to the start of the sound, and not round again', () => {
    const turned = reverseClip(strokeOf(471, { durationSec: 1.5 }))
    expect(turned).toMatchObject({ reversed: true, offsetSec: 0.5 })
    expect(mostLengthSec(turned)).toBe(1.5)
    expect(heldToSound({ ...turned, durationSec: 8 }).durationSec).toBe(1.5)
  })
})

describe('trimClipEnd', () => {
  it('stops at the end of a sound that keeps time and ends, where any other sound is repeated', () => {
    // A fill trimmed to its first second, then its end dragged out past the end of the sound.
    const fill = strokeOf(437, { durationSec: 1 })
    expect(trimClipEnd(fill, 0.5).durationSec).toBe(1.5)
    const out = trimClipEnd(fill, 100)
    expect(out.durationSec).toBe(2)
    expect(isClipLooping(out)).toBe(false)
    // At its end already, a drag further is no change, and so no step to undo.
    expect(trimClipEnd(out, 3)).toBe(out)
    // From partway in, the end is still the end of the sound.
    expect(trimClipEnd(strokeOf(471, { offsetSec: 0.5, durationSec: 1 }), 100).durationSec).toBe(1.5)
    // The groove beside it goes on round, to the end of the piece.
    const groove = trimClipEnd(strokeOf(401, { sourceDurationSec: 4, durationSec: 4 }), 100)
    expect(clipEndSec(groove)).toBeCloseTo(LOOP_LENGTH_SEC, 5)
    expect(isClipLooping(groove)).toBe(true)
    // And so does a single hit, as it did before there were fills.
    expect(isClipLooping(trimClipEnd(strokeOf(451), 6))).toBe(true)
  })

  it('repeats the source when dragged past its end', () => {
    const origin = clip({ durationSec: 4, offsetSec: 1, sourceDurationSec: 6 })
    const trimmed = trimClipEnd(origin, 3)
    expect(trimmed.durationSec).toBeCloseTo(7, 5)
    expect(trimmed.offsetSec).toBe(1)
    expect(isClipLooping(trimmed)).toBe(true)
    expect(clipRepeats(trimmed)).toBeCloseTo(7 / 5, 5)
  })

  it('extends as far as the loop end, however short the source', () => {
    const trimmed = trimClipEnd(clip({ durationSec: 4, offsetSec: 1, sourceDurationSec: 6 }), 100)
    expect(trimmed.durationSec).toBeCloseTo(LOOP_LENGTH_SEC - 4, 5)
    expect(clipEndSec(trimmed)).toBeCloseTo(LOOP_LENGTH_SEC, 5)
  })

  it('does nothing while the source duration is unknown', () => {
    const pending = clip({ sourceDurationSec: null })
    expect(trimClipEnd(pending, 2)).toBe(pending)
  })

  it('stops at the minimum clip length', () => {
    expect(trimClipEnd(clip(), -100).durationSec).toBeCloseTo(MIN_CLIP_SEC, 5)
  })

  it('does not run past the end of the loop', () => {
    const late = clip({ startSec: LOOP_LENGTH_SEC - 3, sourceDurationSec: 30, durationSec: 3 })
    expect(trimClipEnd(late, 10).durationSec).toBeCloseTo(3, 5)
  })

  it('keeps the fade pair inside a shortened clip', () => {
    const trimmed = trimClipEnd(clip({ fadeInSec: 3, fadeOutSec: 3 }), -2)
    expect(trimmed.durationSec).toBeCloseTo(4, 5)
    expect(trimmed.fadeInSec).toBeCloseTo(3, 5)
    expect(trimmed.fadeOutSec).toBeCloseTo(1, 5)
  })
})

describe('fades', () => {
  it('clamps a fade to the clip length', () => {
    expect(setFadeIn(clip(), 100).fadeInSec).toBeCloseTo(6, 5)
  })

  it('clamps the edited fade so the pair fits the clip', () => {
    const faded = setFadeOut(setFadeIn(clip({ durationSec: 4 }), 3), 3)
    expect(faded.fadeInSec).toBeCloseTo(3, 5)
    expect(faded.fadeOutSec).toBeCloseTo(1, 5)
  })

})

describe('fadesCarriedOver', () => {
  it('hands on the fades that stayed as they were as the same objects, and no other', () => {
    const first = clip({ id: 'a', startSec: 0, durationSec: 4 })
    const second = clip({ id: 'b', startSec: 8, durationSec: 4 })
    const before = effectiveFades([setFadeIn(first, 1), second])
    const after = fadesCarriedOver(before, effectiveFades([setFadeIn(first, 1), setFadeOut(second, 1), clip({ id: 'c', startSec: 20 })]))
    expect(after.get('a')).toBe(before.get('a'))
    expect(after.get('b')).toEqual({ fadeInSec: 0, fadeOutSec: 1 })
    expect(before.get('b')).toEqual({ fadeInSec: 0, fadeOutSec: 0 })
    expect([...after.keys()]).toEqual(['a', 'b', 'c'])
  })
})

describe('effectiveFades', () => {
  const first = clip({ id: 'a', startSec: 4, durationSec: 6 })
  const second = clip({ id: 'b', startSec: 12, durationSec: 6 })

  it('leaves explicit fades alone when clips do not overlap', () => {
    const fades = effectiveFades([setFadeIn(first, 1), second])
    expect(fades.get('a')).toEqual({ fadeInSec: 1, fadeOutSec: 0 })
    expect(fades.get('b')).toEqual({ fadeInSec: 0, fadeOutSec: 0 })
  })

  it('crossfades across the overlap', () => {
    const overlapping = clip({ id: 'b', startSec: 9, durationSec: 6 })
    const fades = effectiveFades([first, overlapping])
    expect(fades.get('a')?.fadeOutSec).toBeCloseTo(1, 5)
    expect(fades.get('b')?.fadeInSec).toBeCloseTo(1, 5)
  })

  it('keeps a longer explicit fade over a shorter overlap', () => {
    const overlapping = clip({ id: 'b', startSec: 9, durationSec: 6 })
    const fades = effectiveFades([setFadeOut(first, 2), overlapping])
    expect(fades.get('a')?.fadeOutSec).toBeCloseTo(2, 5)
  })

  it('orders by start time regardless of array order', () => {
    const overlapping = clip({ id: 'b', startSec: 9, durationSec: 6 })
    const fades = effectiveFades([overlapping, first])
    expect(fades.get('a')?.fadeOutSec).toBeCloseTo(1, 5)
    expect(fades.get('b')?.fadeInSec).toBeCloseTo(1, 5)
  })

  it('layers strokes on separate rows without a crossfade', () => {
    const below = clip({ id: 'b', startSec: 9, durationSec: 6, row: 2 })
    const fades = effectiveFades([first, below])
    expect(fades.get('a')).toEqual({ fadeInSec: 0, fadeOutSec: 0 })
    expect(fades.get('b')).toEqual({ fadeInSec: 0, fadeOutSec: 0 })
  })

  it('crossfades strokes that share only one of their rows', () => {
    const lower = clip({ id: 'b', startSec: 9, durationSec: 6, row: 1 })
    const fades = effectiveFades([first, lower])
    expect(fades.get('a')?.fadeOutSec).toBeCloseTo(1, 5)
    expect(fades.get('b')?.fadeInSec).toBeCloseTo(1, 5)
  })

  it('does not crossfade strokes that share a row but only touch in time', () => {
    const next = clip({ id: 'b', startSec: 10, durationSec: 6 })
    const fades = effectiveFades([first, next])
    expect(fades.get('a')).toEqual({ fadeInSec: 0, fadeOutSec: 0 })
    expect(fades.get('b')).toEqual({ fadeInSec: 0, fadeOutSec: 0 })
  })

  it('layers a stroke that sits wholly inside a longer one on the same rows', () => {
    const inside = clip({ id: 'b', startSec: 6, durationSec: 2 })
    const fades = effectiveFades([first, inside])
    expect(fades.get('a')).toEqual({ fadeInSec: 0, fadeOutSec: 0 })
    expect(fades.get('b')).toEqual({ fadeInSec: 0, fadeOutSec: 0 })
  })

  it('looks past a neighbour on other rows to a later one on the same rows', () => {
    const below = clip({ id: 'b', startSec: 5, durationSec: 20, row: 2 })
    const tail = clip({ id: 'c', startSec: 9, durationSec: 6 })
    const fades = effectiveFades([first, below, tail])
    expect(fades.get('a')?.fadeOutSec).toBeCloseTo(1, 5)
    expect(fades.get('b')).toEqual({ fadeInSec: 0, fadeOutSec: 0 })
  })

  it('looks past a stroke inside this one to the neighbour that overlaps its end', () => {
    const inside = clip({ id: 'b', startSec: 6, durationSec: 2 })
    const tail = clip({ id: 'c', startSec: 9, durationSec: 6 })
    const fades = effectiveFades([first, inside, tail])
    expect(fades.get('a')?.fadeOutSec).toBeCloseTo(1, 5)
    expect(fades.get('b')).toEqual({ fadeInSec: 0, fadeOutSec: 0 })
    expect(fades.get('c')?.fadeInSec).toBeCloseTo(1, 5)
  })

  it('looks past a stroke on other rows to the next one that shares a row', () => {
    // a: rows 0-1, 4..10 s. b: rows 2-3, 8..14 s. c: rows 1-2, 9..15 s.
    const b = clip({ id: 'b', startSec: 8, durationSec: 6, row: 2 })
    const c = clip({ id: 'c', startSec: 9, durationSec: 6, row: 1 })
    const fades = effectiveFades([first, b, c])
    expect(fades.get('a')).toEqual({ fadeInSec: 0, fadeOutSec: 1 })
    expect(fades.get('b')).toEqual({ fadeInSec: 0, fadeOutSec: 5 })
    // Both neighbours fade into c; the longer overlap is the one it draws.
    expect(fades.get('c')).toEqual({ fadeInSec: 5, fadeOutSec: 0 })
  })
})

describe('crossfadedEdges', () => {
  const first = clip({ id: 'a', startSec: 4, durationSec: 6 })
  const overlapping = clip({ id: 'b', startSec: 9, durationSec: 6 })

  it('names the edges whose fade comes from an overlap', () => {
    const clips = [first, overlapping]
    const edges = crossfadedEdges(clips, effectiveFades(clips))
    expect([...edges.fadeOut]).toEqual(['a'])
    expect([...edges.fadeIn]).toEqual(['b'])
  })

  it('leaves out an edge whose own fade already covers the overlap', () => {
    const clips = [setFadeOut(first, 2), overlapping]
    const edges = crossfadedEdges(clips, effectiveFades(clips))
    expect(edges.fadeOut.size).toBe(0)
    expect([...edges.fadeIn]).toEqual(['b'])
  })

  it('finds none between strokes on separate rows', () => {
    const clips = [first, { ...overlapping, row: 2 }]
    const edges = crossfadedEdges(clips, effectiveFades(clips))
    expect(edges.fadeIn.size).toBe(0)
    expect(edges.fadeOut.size).toBe(0)
  })

  it('skips strokes the fades do not cover', () => {
    const edges = crossfadedEdges([first, overlapping], new Map())
    expect(edges.fadeIn.size).toBe(0)
    expect(edges.fadeOut.size).toBe(0)
  })
})

describe('applySourceDuration', () => {
  it('takes the whole source the first time it is known', () => {
    const pending = clip({ sourceDurationSec: null, durationSec: 2 })
    const resolved = applySourceDuration(pending, 7.5)
    expect(resolved.sourceDurationSec).toBe(7.5)
    expect(resolved.durationSec).toBeCloseTo(7.5, 5)
    expect(resolved.offsetSec).toBe(0)
  })

  it('takes it from the top, whatever phase the stroke was given while its sound was unknown', () => {
    const pending = clip({ sourceDurationSec: null, durationSec: 2, phaseSec: 1 })
    const resolved = applySourceDuration(pending, 4)
    expect(resolved).toMatchObject({ durationSec: 4, offsetSec: 0 })
    expect('phaseSec' in resolved).toBe(false)
    expect(isClipLooping(resolved)).toBe(false)
    // One given its length by hand keeps what it was given, where it comes round.
    const fixed = applySourceDuration(clip({ sourceDurationSec: null, durationSec: 9, phaseSec: 1, fixedLength: true }), 4)
    expect(fixed).toMatchObject({ durationSec: 9, offsetSec: 0, phaseSec: 1 })
  })

  it('trims a source longer than the room left in the loop', () => {
    const late = clip({ sourceDurationSec: null, durationSec: 2, startSec: LOOP_LENGTH_SEC - 5 })
    const resolved = applySourceDuration(late, 60)
    expect(resolved.durationSec).toBeCloseTo(5, 5)
    expect(resolved.startSec + resolved.durationSec).toBeCloseTo(LOOP_LENGTH_SEC, 5)
  })

  it('keeps an existing trim', () => {
    const trimmed = clip({ offsetSec: 1, durationSec: 3 })
    const resolved = applySourceDuration(trimmed, 6)
    expect(resolved.durationSec).toBe(3)
    expect(resolved.offsetSec).toBe(1)
  })

  it('keeps the painted length of a stroke painted before its sample decoded', () => {
    const painted = clip({ sourceDurationSec: null, durationSec: 1.5, fixedLength: true })
    const resolved = applySourceDuration(painted, 7.5)
    expect(resolved.sourceDurationSec).toBe(7.5)
    expect(resolved.durationSec).toBe(1.5)
    expect(resolved.startSec).toBe(painted.startSec)
    expect(resolved.fixedLength).toBe(true)
  })

  it('lets a stroke painted longer than its source repeat it', () => {
    const painted = clip({ sourceDurationSec: null, durationSec: 10, fixedLength: true })
    const resolved = applySourceDuration(painted, 4)
    expect(resolved.durationSec).toBe(10)
    expect(clipRepeats(resolved)).toBeCloseTo(2.5, 5)
  })

  it('ends a stroke painted longer than a fill or a rise with the sound, once the sound is decoded', () => {
    for (const number of [437, 471]) {
      const painted = strokeOf(number, { sourceDurationSec: null, durationSec: 10, fixedLength: true })
      const resolved = applySourceDuration(painted, 2)
      expect(resolved, String(number)).toMatchObject({ startSec: 0, durationSec: 2, sourceDurationSec: 2, fixedLength: true })
      expect(isClipLooping(resolved), String(number)).toBe(false)
      // One painted shorter keeps the length it was painted at.
      expect(applySourceDuration({ ...painted, durationSec: 0.5 }, 2).durationSec, String(number)).toBe(0.5)
      // Turned round while it was decoding, it is held the same and then turned.
      const turned = applySourceDuration(reverseClip(painted), 2)
      expect(turned, String(number)).toMatchObject({ reversed: true, durationSec: 2, offsetSec: 0 })
    }
  })

  it('a painted stroke reversed before its sample decoded keeps the part it was painted over', () => {
    const painted = clip({ sourceDurationSec: null, durationSec: 1.5, fixedLength: true })
    const resolved = applySourceDuration(reverseClip(painted), 7.5)
    expect(resolved.reversed).toBe(true)
    expect(resolved.durationSec).toBe(1.5)
    // Source seconds [0, 1.5), read backwards: the same slice the forward stroke plays.
    expect(passSourceStartSec(resolved)).toBeCloseTo(0, 5)
    expect(resolved.offsetSec).toBeCloseTo(6, 5)
    // And Reverse again gives back the stroke as it would have landed forwards.
    expect(reverseClip(resolved)).toEqual(applySourceDuration(painted, 7.5))
  })

  it('a reversed stroke that takes a source too long for the loop keeps its start, like a forward one', () => {
    const late = clip({ sourceDurationSec: null, durationSec: 2, startSec: LOOP_LENGTH_SEC - 5 })
    const resolved = applySourceDuration(reverseClip(late), 60)
    expect(resolved.reversed).toBe(true)
    expect(resolved.durationSec).toBeCloseTo(5, 5)
    expect(passSourceStartSec(resolved)).toBeCloseTo(0, 5)
  })

  it('a reversed stroke painted longer than its source repeats it from the trim it had', () => {
    const painted = clip({ sourceDurationSec: null, durationSec: 10, fixedLength: true })
    const resolved = applySourceDuration(reverseClip(painted), 4)
    expect(resolved.reversed).toBe(true)
    expect(resolved.offsetSec).toBe(0)
    expect(clipRepeats(resolved)).toBeCloseTo(2.5, 5)
  })
})

describe('automation', () => {
  const line: AutomationPoint[] = [
    [0.2, 1],
    [0.5, 0.4],
    [0.8, 0],
  ]

  describe('automationValueAt', () => {
    it('is flat at full level without points', () => {
      expect(automationValueAt([], 0)).toBe(1)
      expect(automationValueAt([], 0.7)).toBe(1)
    })

    it('holds the first level before the line and the last after it', () => {
      expect(automationValueAt(line, 0)).toBe(1)
      expect(automationValueAt(line, 0.2)).toBe(1)
      expect(automationValueAt(line, 0.8)).toBe(0)
      expect(automationValueAt(line, 1)).toBe(0)
      expect(automationValueAt([[0.5, 0.3]], 0.1)).toBe(0.3)
      expect(automationValueAt([[0.5, 0.3]], 0.9)).toBe(0.3)
    })

    it('interpolates linearly between breakpoints', () => {
      expect(automationValueAt(line, 0.35)).toBeCloseTo(0.7, 10)
      expect(automationValueAt(line, 0.5)).toBeCloseTo(0.4, 10)
      expect(automationValueAt(line, 0.65)).toBeCloseTo(0.2, 10)
    })

    it('drops straight down where two breakpoints share a position', () => {
      const step: AutomationPoint[] = [
        [0, 1],
        [0.5, 1],
        [0.5, 0],
        [1, 0],
      ]
      expect(automationValueAt(step, 0.5)).toBe(1)
      expect(automationValueAt(step, 0.51)).toBe(0)
    })
  })

  describe('automationHeardAt', () => {
    /** The gain a value on the line plays at, as the brush's trim has it. */
    const gain = (value: number) => (value <= 0 ? 0 : 10 ** (((value - 1) * AUTOMATION_RANGE_DB) / 20))

    it('is the line as it is drawn on a point, where the line lies flat and off its ends', () => {
      expect(automationHeardAt([], 0.4)).toBe(1)
      expect(automationHeardAt(line, 0)).toBe(1)
      expect(automationHeardAt(line, 0.2)).toBe(1)
      expect(automationHeardAt(line, 0.5)).toBe(0.4)
      expect(automationHeardAt(line, 0.8)).toBe(0)
      expect(automationHeardAt(line, 1)).toBe(0)
      const flat: AutomationPoint[] = [[0.1, 0.3], [0.9, 0.3]]
      expect(automationHeardAt(flat, 0.5)).toBe(0.3)
    })

    it('between two points is on the straight line in gain the engine plays, which is over the drawn one', () => {
      const rise: AutomationPoint[] = [[0, 0.3], [1, 0.9]]
      for (const t of [0.1, 0.25, 0.5, 0.75, 0.9]) {
        const heard = automationHeardAt(rise, t)
        expect(gain(heard), `at ${t}`).toBeCloseTo(gain(0.3) + (gain(0.9) - gain(0.3)) * t, 12)
        expect(heard, `at ${t}`).toBeGreaterThan(automationValueAt(rise, t))
      }
      // Halfway from −28 dB to −4 dB the picture has −16 dB; what plays is −9.5 dB.
      expect((automationHeardAt(rise, 0.5) - 1) * AUTOMATION_RANGE_DB).toBeCloseTo(-9.49, 2)
      expect((automationValueAt(rise, 0.5) - 1) * AUTOMATION_RANGE_DB).toBeCloseTo(-16, 10)
    })

    it('goes down to silence in gain: halfway there is half the level, and the last of it is silence', () => {
      const fall: AutomationPoint[] = [[0, 1], [1, 0]]
      expect(gain(automationHeardAt(fall, 0.5))).toBeCloseTo(0.5, 12)
      // Under what any value over the bottom plays at (−40 dB): the nearer of that and silence.
      expect(gain(automationHeardAt(fall, 0.992))).toBeCloseTo(0.01, 6)
      expect(automationHeardAt(fall, 0.997)).toBe(0)
    })

    it('steps where two points share a position, as the drawn line does', () => {
      const step: AutomationPoint[] = [[0, 1], [0.5, 1], [0.5, 0], [1, 0]]
      expect(automationHeardAt(step, 0.5)).toBe(1)
      expect(automationHeardAt(step, 0.51)).toBe(0)
    })
  })

  describe('addAutomationPoint', () => {
    it('keeps the line ordered and says where the point landed', () => {
      const one = addAutomationPoint(clip(), 0.5, 0.4)
      expect(one.index).toBe(0)
      expect(one.clip.automation).toEqual([[0.5, 0.4]])

      const before = addAutomationPoint(one.clip, 0.2, 1)
      expect(before.index).toBe(0)
      const after = addAutomationPoint(before.clip, 0.8, 0)
      expect(after.index).toBe(2)
      expect(after.clip.automation).toEqual(line)

      const between = addAutomationPoint(after.clip, 0.6, 0.9)
      expect(between.index).toBe(2)
      expect(between.clip.automation.map(([t]) => t)).toEqual([0.2, 0.5, 0.6, 0.8])
    })

    it('lands a point at an occupied position after the one already there', () => {
      const added = addAutomationPoint(clip({ automation: line }), 0.5, 1)
      expect(added.index).toBe(2)
      expect(added.clip.automation[1]).toEqual([0.5, 0.4])
      expect(added.clip.automation[2]).toEqual([0.5, 1])
    })

    it('clamps position and level to 0..1 and leaves the original alone', () => {
      const origin = clip({ automation: line })
      const added = addAutomationPoint(origin, 1.5, -1)
      expect(added.index).toBe(3)
      expect(added.clip.automation[3]).toEqual([1, 0])
      expect(addAutomationPoint(origin, -0.5, 2).clip.automation[0]).toEqual([0, 1])
      expect(origin.automation).toEqual(line)
    })
  })

  describe('moveAutomationPoint', () => {
    const origin = clip({ automation: line })

    it('moves one breakpoint and leaves the others', () => {
      const moved = moveAutomationPoint(origin, 1, 0.6, 0.9)
      expect(moved.automation).toEqual([
        [0.2, 1],
        [0.6, 0.9],
        [0.8, 0],
      ])
    })

    it('cannot pass its neighbours, so the line never folds back', () => {
      expect(moveAutomationPoint(origin, 1, 0.95, 0.4).automation[1]).toEqual([0.8, 0.4])
      expect(moveAutomationPoint(origin, 1, 0.05, 0.4).automation[1]).toEqual([0.2, 0.4])
    })

    it('lets the end points reach the ends of the stroke and clamps the level', () => {
      expect(moveAutomationPoint(origin, 0, -1, 2).automation[0]).toEqual([0, 1])
      expect(moveAutomationPoint(origin, 0, 0.7, 0.5).automation[0]).toEqual([0.5, 0.5])
      expect(moveAutomationPoint(origin, 2, 3, -2).automation[2]).toEqual([1, 0])
    })

    it('ignores an index that is not on the line', () => {
      expect(moveAutomationPoint(origin, 3, 0.5, 0.5)).toBe(origin)
      expect(moveAutomationPoint(origin, -1, 0.5, 0.5)).toBe(origin)
    })
  })

  describe('removeAutomationPoint', () => {
    const origin = clip({ automation: line })

    it('takes one breakpoint off the line', () => {
      expect(removeAutomationPoint(origin, 1).automation).toEqual([
        [0.2, 1],
        [0.8, 0],
      ])
      expect(origin.automation).toEqual(line)
    })

    it('ignores an index that is not on the line', () => {
      expect(removeAutomationPoint(origin, 3)).toBe(origin)
      expect(removeAutomationPoint(origin, -1)).toBe(origin)
    })
  })
})

describe('splitClip', () => {
  // 4..10 s on the timeline, the whole of a 6 s source.
  const stroke = clip({ id: 'a', fadeInSec: 1, fadeOutSec: 1 })
  // 4..20 s of a 6 s source entered 1 s in: it comes round every 5 s, at 9, 14 and 19 s.
  const round = clip({ id: 'r', offsetSec: 1, durationSec: 16 })

  /** The second of its sound a stroke plays at a second of the timeline, going by where it enters and comes round. */
  function playedAt(piece: SampleRegion, sec: number): number {
    const pass = passLengthSec(piece)!
    const into = sec - piece.startSec
    return piece.offsetSec + (isClipLooping(piece) ? (clipPhaseSec(piece) + into) % pass : into)
  }

  /** Every second of the stroke is in one piece, which plays there what the stroke played. */
  function playsTheSame(of: SampleRegion, pieces: readonly SampleRegion[], but: (sec: number) => boolean = () => false) {
    for (let sec = of.startSec + 0.0101; sec < clipEndSec(of); sec += 0.0373) {
      const over = pieces.filter((piece) => piece.startSec <= sec && clipEndSec(piece) > sec)
      expect(over, `at ${sec}`).toHaveLength(1)
      if (!but(sec)) expect(playedAt(over[0], sec), `at ${sec}`).toBeCloseTo(playedAt(of, sec), 9)
    }
  }

  /** The pieces lie end to end: none starts before the one before it ends, which would be a cross-fade. */
  function endToEnd(of: SampleRegion, pieces: readonly SampleRegion[]) {
    expect(pieces[0].startSec).toBe(of.startSec)
    for (let index = 1; index < pieces.length; index += 1) {
      const gap = pieces[index].startSec - clipEndSec(pieces[index - 1])
      expect(gap, `piece ${index}`).toBeGreaterThanOrEqual(0)
      expect(gap, `piece ${index}`).toBeLessThan(1e-9)
    }
    expect(clipEndSec(pieces[pieces.length - 1])).toBeCloseTo(clipEndSec(of), 9)
    expect(clipEndSec(pieces[pieces.length - 1])).toBeLessThanOrEqual(clipEndSec(of))
  }

  it('cuts a stroke in two that lie end to end, each on the part of the sound it had', () => {
    const pieces = splitClip(stroke, 6.5)
    expect(pieces).toHaveLength(2)
    const [left, right] = pieces
    expect(left).toMatchObject({ id: 'a', startSec: 4, durationSec: 2.5, offsetSec: 0 })
    expect(right).toMatchObject({ startSec: 6.5, durationSec: 3.5, offsetSec: 2.5 })
    expect(right.id).not.toBe('a')
    endToEnd(stroke, pieces)
    playsTheSame(stroke, pieces)
    for (const piece of pieces) {
      // Everything else about it is the stroke's.
      expect({ ...piece, id: '', startSec: 0, durationSec: 0, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0, automation: [], fixedLength: false }).toEqual({
        ...stroke,
        id: '',
        startSec: 0,
        durationSec: 0,
        offsetSec: 0,
        fadeInSec: 0,
        fadeOutSec: 0,
        automation: [],
        fixedLength: false,
      })
      // A piece keeps its length when the sample is decoded again, and neither repeats its sound.
      expect(piece.fixedLength).toBe(true)
      expect(isClipLooping(piece)).toBe(false)
    }
  })

  it('leaves the fade in on the first piece and the fade out on the last, and cuts the new edges square', () => {
    const [left, right] = splitClip(stroke, 7)
    expect(left).toMatchObject({ fadeInSec: 1, fadeOutSec: 0 })
    expect(right).toMatchObject({ fadeInSec: 0, fadeOutSec: 1 })
    // Two pieces that only touch are not cross-faded.
    const fades = effectiveFades([left, right])
    expect(fades.get(left.id)).toMatchObject({ fadeInSec: 1, fadeOutSec: 0 })
    expect(fades.get(right.id)).toMatchObject({ fadeInSec: 0, fadeOutSec: 1 })
    expect(crossfadedEdges([left, right], fades)).toEqual({ fadeIn: new Set(), fadeOut: new Set() })
  })

  it('holds a fade the cut falls inside to its piece', () => {
    const faded = clip({ id: 'a', fadeInSec: 3, fadeOutSec: 2 })
    const [left, right] = splitClip(faded, 5)
    expect(left).toMatchObject({ durationSec: 1, fadeInSec: 1, fadeOutSec: 0 })
    expect(right).toMatchObject({ durationSec: 5, fadeInSec: 0, fadeOutSec: 2 })
    const [, last] = splitClip(faded, 9)
    expect(last).toMatchObject({ durationSec: 1, fadeOutSec: 1 })
  })

  it('cuts the level line where the stroke is cut, so each piece plays at the level the stroke played', () => {
    const line: AutomationPoint[] = [[0, 1], [0.5, 0.2], [1, 0.6]]
    const levelled = clip({ id: 'a', automation: line })
    const pieces = splitClip(levelled, 6)
    const [left, right] = pieces
    for (let sec = 4; sec <= 10; sec += 0.25) {
      const piece = sec <= 6 ? left : right
      expect(automationHeardAt(piece.automation, (sec - piece.startSec) / piece.durationSec), `at ${sec}`).toBeCloseTo(
        automationHeardAt(line, (sec - 4) / 6),
        9,
      )
    }
    // The level at the cut is the one that played there, over the drawn line between two points: both pieces have it.
    const atCut = automationHeardAt(line, 2 / 6)
    expect(atCut).toBeGreaterThan(automationValueAt(line, 2 / 6))
    expect(left.automation).toEqual([[0, 1], [1, atCut]])
    expect(right.automation).toEqual([[0, atCut], [0.25, 0.2], [1, 0.6]])
    // On a point of the line, and where it lies flat, that is the line as drawn.
    const [, onPoint] = splitClip(levelled, 7)
    expect(onPoint.automation).toEqual([[0, 0.2], [1, 0.6]])
    // A stroke with no line has none after.
    for (const piece of splitClip(stroke, 6)) expect(piece.automation).toEqual([])
  })

  it('cuts a stroke entered partway into its sound, and one played backwards, by how far in each piece enters', () => {
    const late = clip({ id: 'a', offsetSec: 1.5, durationSec: 4 })
    const pieces = splitClip(late, 5)
    expect(pieces.map((piece) => piece.offsetSec)).toEqual([1.5, 2.5])
    playsTheSame(late, pieces)
    // Backwards the offset counts from the end of the sound, as it plays: the same sum.
    const back = splitClip({ ...late, reversed: true }, 5)
    expect(back.map((piece) => [piece.offsetSec, piece.reversed])).toEqual([[1.5, true], [2.5, true]])
    expect(back.map(passSourceStartSec)).toEqual([passSourceStartSec({ ...late, reversed: true })! + 3, passSourceStartSec({ ...late, reversed: true })!])
  })

  it('cuts a stroke that repeats its sound on a repeat in two, and both go on from the top', () => {
    for (const at of [9, 14, 19]) {
      const pieces = splitClip(round, at)
      expect(pieces.map((piece) => [piece.startSec, piece.offsetSec]), `at ${at}`).toEqual([[4, 1], [at, 1]])
      endToEnd(round, pieces)
      playsTheSame(round, pieces)
    }
  })

  it('cuts one inside a repeat in two: the second begins partway into that repeat and comes round to the top', () => {
    // 11 s is 2 s into the repeat that starts at 9 s, 3 s into the sound.
    const pieces = splitClip(round, 11)
    expect(pieces).toHaveLength(2)
    const [first, second] = pieces
    expect(first).toMatchObject({ id: 'r', startSec: 4, durationSec: 7, offsetSec: 1 })
    expect(first.phaseSec).toBeUndefined()
    // The top of what it repeats is the stroke's, and it begins 2 s into it.
    expect(second).toMatchObject({ startSec: 11, durationSec: 9, offsetSec: 1, phaseSec: 2 })
    expect(second.id).not.toBe('r')
    expect(pieces.map(isClipLooping)).toEqual([true, true])
    expect(passLengthSec(second)).toBe(5)
    endToEnd(round, pieces)
    playsTheSame(round, pieces)
    // Inside the first repeat the first piece plays once.
    const early = splitClip(round, 6)
    expect(early.map((piece) => [piece.startSec, piece.durationSec, piece.offsetSec, piece.phaseSec])).toEqual([[4, 2, 1, undefined], [6, 14, 1, 2]])
    expect(early.map(isClipLooping)).toEqual([false, true])
    playsTheSame(round, early)
  })

  it('cuts a piece that begins partway into a repeat again, and each cut is counted from where the sound had got to', () => {
    const [, second] = splitClip(round, 11)
    // 11..20 s, 2 s into its repeat: the sound comes round at 14 and 19 s. 16 s is 2 s into the repeat from 14 s.
    const again = splitClip(second, 16)
    expect(again.map((piece) => [piece.startSec, piece.durationSec, piece.offsetSec, piece.phaseSec])).toEqual([[11, 5, 1, 2], [16, 4, 1, 2]])
    endToEnd(second, again)
    playsTheSame(round, [splitClip(round, 11)[0], ...again])
    // Before it first comes round, at 12 s: the first of the two plays the sound once from the first cut.
    const short = splitClip(second, 12)
    expect(short.map((piece) => [piece.startSec, piece.durationSec, piece.offsetSec, piece.phaseSec])).toEqual([[11, 1, 3, undefined], [12, 8, 1, 3]])
    expect(short.map(isClipLooping)).toEqual([false, true])
    playsTheSame(second, short)
    // On the repeat: the second of the two begins at the top.
    const top = splitClip(second, 14)
    expect(top.map((piece) => [piece.startSec, piece.durationSec, piece.offsetSec, piece.phaseSec])).toEqual([[11, 3, 3, undefined], [14, 6, 1, undefined]])
    playsTheSame(second, top)
  })

  it('cuts one that plays backwards inside a repeat the same way: the phase counts into the sound as it plays', () => {
    const back = { ...round, reversed: true }
    const pieces = splitClip(back, 11)
    expect(pieces.map((piece) => [piece.startSec, piece.durationSec, piece.offsetSec, piece.phaseSec, piece.reversed])).toEqual([
      [4, 7, 1, undefined, true],
      [11, 9, 1, 2, true],
    ])
    // Both read the same part of the source: its first 5 s, from the far end back.
    expect(pieces.map(passSourceStartSec)).toEqual([0, 0])
    playsTheSame(back, pieces)
  })

  it('cuts one inside its last repeat in two, when the stroke ends before the sound comes round again', () => {
    // 19 s is the last repeat; the stroke ends at 20 s, 1 s into it.
    const pieces = splitClip(round, 19.5)
    expect(pieces.map((piece) => [piece.startSec, piece.durationSec, piece.offsetSec])).toEqual([[4, 15.5, 1], [19.5, 0.5, 1.5]])
    endToEnd(round, pieces)
    playsTheSame(round, pieces)
  })

  it('makes a cut a little before a repeat where it is asked for, and takes a hair either side of a repeat for the repeat', () => {
    // 25 ms before the sound comes round at 14 s: cut there, and the second piece comes round 25 ms on.
    const before = splitClip(round, 14 - MIN_CLIP_SEC / 2)
    expect(before).toHaveLength(2)
    expect(before[1]).toMatchObject({ startSec: 14 - MIN_CLIP_SEC / 2, offsetSec: 1 })
    expect(before[1].phaseSec).toBeCloseTo(5 - MIN_CLIP_SEC / 2, 9)
    endToEnd(round, before)
    playsTheSame(round, before)
    // Float dust: the cut is on the repeat, and the second piece begins at the top.
    for (const dust of [14 + 1e-9, 14 - 1e-9]) {
      const pieces = splitClip(round, dust)
      expect(pieces).toHaveLength(2)
      expect(pieces[1]).toMatchObject({ startSec: dust, offsetSec: 1 })
      expect(pieces[1].phaseSec).toBeUndefined()
      endToEnd(round, pieces)
    }
  })

  it('lets a second piece come round for a sliver of the stroke that lies after the next repeat', () => {
    // The sound comes round at 19 s, and the stroke ends 20 ms after.
    const sliver = clip({ id: 's', offsetSec: 1, durationSec: 15 + MIN_CLIP_SEC * 0.4 })
    const pieces = splitClip(sliver, 16)
    expect(pieces).toHaveLength(2)
    expect(pieces[1]).toMatchObject({ startSec: 16, offsetSec: 1, phaseSec: 2 })
    expect(isClipLooping(pieces[1])).toBe(true)
    endToEnd(sliver, pieces)
    playsTheSame(sliver, pieces)
  })

  it('lies end to end at places that are not round in binary, and neither piece outlasts the sound', () => {
    const odd = clip({ id: 'o', startSec: 0.1, durationSec: 5.7, sourceDurationSec: 5.7 })
    for (const at of [0.3, 1.1, 2.7, 3.3333333333, 4.9, 5.7]) {
      const pieces = splitClip(odd, at)
      expect(pieces, `at ${at}`).toHaveLength(2)
      endToEnd(odd, pieces)
      for (const piece of pieces) {
        expect(piece.offsetSec + piece.durationSec, `at ${at}`).toBeLessThanOrEqual(5.7)
        expect(isClipLooping(piece), `at ${at}`).toBe(false)
      }
      expect(effectiveFades(pieces).get(pieces[1].id), `at ${at}`).toMatchObject({ fadeInSec: 0 })
    }
    // And of one that repeats, in thirds of a second.
    const thirds = clip({ id: 't', startSec: 1 / 3, durationSec: 17 / 3, sourceDurationSec: 4 / 3 })
    for (const at of [2 / 3, 1, 5 / 3, 2.2, 3.1, 5.9]) {
      const pieces = splitClip(thirds, at)
      expect(pieces, `at ${at}`).toHaveLength(2)
      endToEnd(thirds, pieces)
      playsTheSame(thirds, pieces)
    }
  })

  it('leaves the stroke as it is when the cut is not inside it, or a piece would be shorter than the shortest stroke', () => {
    for (const at of [0, 4, 10, 12, 4 + MIN_CLIP_SEC / 2, 10 - MIN_CLIP_SEC / 2, Number.NaN, Infinity]) {
      const pieces = splitClip(stroke, at)
      expect(pieces, `at ${at}`).toHaveLength(1)
      expect(pieces[0], `at ${at}`).toBe(stroke)
    }
    // The shortest piece there is, at either end.
    expect(splitClip(stroke, 4 + MIN_CLIP_SEC * 1.01)[0].durationSec).toBeCloseTo(MIN_CLIP_SEC * 1.01, 9)
    expect(splitClip(stroke, 10 - MIN_CLIP_SEC * 1.01)).toHaveLength(2)
  })

  it('leaves a stroke whose sound is not decoded yet: where a piece enters the sound is not known', () => {
    const loading = clip({ id: 'l', sourceDurationSec: null })
    expect(splitClip(loading, 6)).toEqual([loading])
  })

  it('keeps the variant, the chords, the level, the chance and the mute of the stroke on every piece', () => {
    const varied = clip({ id: 'v', variant: 9001, chords: { steps: [0, 2], every: 2 }, gainDb: -6, chance: 0.5, muted: true, rows: 3, row: 7 })
    for (const piece of splitClip(varied, 6)) {
      expect(piece).toMatchObject({ variant: 9001, chords: { steps: [0, 2], every: 2 }, gainDb: -6, chance: 0.5, muted: true, rows: 3, row: 7 })
    }
  })
})

describe('clipBetween', () => {
  // 4..10 s on the timeline, the whole of a 6 s source.
  const once = clip({ id: 'a', fadeInSec: 1, fadeOutSec: 1 })
  // 4..20 s of a 6 s source entered 1 s in: it comes round every 5 s, at 9, 14 and 19 s.
  const round = clip({ id: 'r', offsetSec: 1, durationSec: 16 })

  /** Whether two seconds of a sound `pass` long, taken round it, are the same second: a cut a hair off a repeat is on it. */
  function sameSecond(a: number, b: number, pass: number): boolean {
    const apart = Math.abs(a - b) % pass
    return Math.min(apart, pass - apart) < 1e-5
  }

  it('is the stroke itself where it lies wholly between the two', () => {
    expect(clipBetween(once, 2, 12)).toBe(once)
    expect(clipBetween(once, 4, 10)).toBe(once)
    expect(clipBetween(round, 4 - 1e-7, 20 + 1e-7)).toBe(round)
  })

  it('is what Split leaves between two cuts, under the stroke\'s own id', () => {
    for (const of of [once, round, clip({ id: 'p', offsetSec: 1, durationSec: 9, phaseSec: 2 }), reverseClip(round)]) {
      const from = of.startSec + 1.3
      const to = clipEndSec(of) - 0.7
      const cut = splitClip(splitClip(of, from)[1], to)[0]
      expect(clipBetween(of, from, to)).toEqual({ ...cut, id: of.id })
    }
  })

  it('leaves an end of the stroke that lies between the two as it is, fade and all', () => {
    expect(clipBetween(once, 0, 7)).toMatchObject({ id: 'a', startSec: 4, durationSec: 3, fadeInSec: 1, fadeOutSec: 0 })
    expect(clipBetween(once, 7, 30)).toMatchObject({ id: 'a', startSec: 7, durationSec: 3, offsetSec: 3, fadeInSec: 0, fadeOutSec: 1 })
  })

  it('cuts nearer an end of the stroke than the shortest stroke is long: what is left repeats what the stroke repeated', () => {
    // A hair into the stroke, where Split refuses: the part goes on from there and comes round to the same top.
    const part = clipBetween(round, 4.03, 20)!
    expect(part).toMatchObject({ id: 'r', startSec: 4.03, offsetSec: 1 })
    expect(part.phaseSec).toBeCloseTo(0.03, 9)
    expect(passLengthSec(part)).toBe(5)
    expect(splitClip(round, 4.03)).toEqual([round])

    const phased = clip({ id: 'p', offsetSec: 1, durationSec: 16, phaseSec: 2 })
    for (const of of [round, phased, reverseClip(round), reverseClip(phased)]) {
      const pass = passLengthSec(of)!
      for (const into of [2e-6, 0.001, 0.03, MIN_CLIP_SEC - 1e-4, MIN_CLIP_SEC, 0.4]) {
        for (const short of [0, 2e-6, 0.03, MIN_CLIP_SEC - 1e-4, 0.4]) {
          const from = of.startSec + into
          const to = clipEndSec(of) - short
          const between = clipBetween(of, from, to)!
          expect(between.startSec, `${of.id} ${into} ${short}`).toBe(from)
          expect(clipEndSec(between), `${of.id} ${into} ${short}`).toBeCloseTo(to, 9)
          expect(passLengthSec(between), `${of.id} ${into} ${short}`).toBe(pass)
          for (let sec = from + 0.0101; sec < to; sec += 0.3173) {
            const played = soundSecAt(between, sec - between.startSec)
            expect(sameSecond(played, soundSecAt(of, sec - of.startSec), pass), `${of.id} ${into} ${short} at ${sec}: ${played}`).toBe(true)
          }
        }
      }
    }
  })

  it('cuts a stroke that plays its sound once a hair into it, and a hair short of its end', () => {
    const part = clipBetween(once, 4.03, 9.98)!
    expect(part).toMatchObject({ id: 'a', startSec: 4.03, fadeInSec: 0, fadeOutSec: 0 })
    expect(part.offsetSec).toBeCloseTo(0.03, 9)
    expect(part.durationSec).toBeCloseTo(5.95, 9)
    expect(isClipLooping(part)).toBe(false)
  })

  it('cuts the level line at both ends at the level that was heard there', () => {
    const line: AutomationPoint[] = [[0, 1], [1, 0.5]]
    const part = clipBetween(clip({ id: 'l', automation: line }), 5.5, 8.5)!
    expect(part.automation).toEqual([[0, automationHeardAt(line, 0.25)], [1, automationHeardAt(line, 0.75)]])
    // Louder than the picture between two points far apart: the drawn value would turn the part down.
    expect(part.automation[1][1]).toBeGreaterThan(automationValueAt(line, 0.75) + 0.05)
  })

  it('is nothing where less than the shortest stroke lies between the two, or the sound is not decoded yet', () => {
    expect(clipBetween(once, 0, 4 + MIN_CLIP_SEC / 2)).toBeNull()
    expect(clipBetween(once, 10 - MIN_CLIP_SEC / 2, 30)).toBeNull()
    expect(clipBetween(once, 12, 30)).toBeNull()
    expect(clipBetween(once, 7, 7)).toBeNull()
    expect(clipBetween(once, 7, Number.NaN)).toBeNull()
    expect(clipBetween(clip({ id: 'l', sourceDurationSec: null }), 5, 8)).toBeNull()
  })

  it('leaves the stroke it was given as it was', () => {
    const before = JSON.stringify(round)
    clipBetween(round, 4.03, 12)
    expect(JSON.stringify(round)).toBe(before)
  })
})

describe('a stroke that begins partway into a repeat of its sound', () => {
  // 11..20 s of a 6 s source entered 1 s in: it repeats 5 s of it, and begins 2 s into a repeat, so the
  // sound comes round at 14 and 19 s. What the second piece of a stroke cut inside a repeat is.
  const partway = clip({ id: 'p', startSec: 11, durationSec: 9, offsetSec: 1, phaseSec: 2 })

  it('repeats the part from its offset to the sound\'s end, and counts its passes from there', () => {
    expect(passLengthSec(partway)).toBe(5)
    expect(clipPhaseSec(partway)).toBe(2)
    expect(isClipLooping(partway)).toBe(true)
    // Passes across its own length: the drawing lays them from 2 s into the first.
    expect(clipRepeats(partway)).toBeCloseTo(9 / 5, 12)
    expect(soundingPassSec(partway)).toBe(5)
    expect(passSourceStartSec(partway)).toBe(1)
    expect(passSourceStartSec({ ...partway, reversed: true })).toBe(0)
    // Shorter than a pass and still across the top of the sound: it repeats, and plays all of the pass.
    const short = { ...partway, durationSec: 4 }
    expect(isClipLooping(short)).toBe(true)
    expect(clipRepeats(short)).toBeCloseTo(0.8, 12)
    expect(soundingPassSec(short)).toBe(5)
    expect(passSourceStartSec({ ...short, reversed: true })).toBe(0)
    // A stroke with no phase is counted as it always was.
    const plain = clip({ offsetSec: 1, durationSec: 16 })
    expect(clipPhaseSec(plain)).toBe(0)
    expect(clipRepeats(plain)).toBe(16 / 5)
    expect(soundingPassSec(plain)).toBe(5)
    expect(soundingPassSec(clip({ durationSec: 2 }))).toBe(2)
    expect(soundingPassSec(clip({ sourceDurationSec: null }))).toBeNull()
  })

  it('keeps its phase only while it comes round: one that ends before then plays the sound once from where it begins', () => {
    expect(settledPhase(partway)).toBe(partway)
    // 3 s is what is left of its first repeat: a hair over that and it still comes round.
    expect(settledPhase({ ...partway, durationSec: 3.01 })).toMatchObject({ offsetSec: 1, phaseSec: 2 })
    const once = settledPhase({ ...partway, durationSec: 3 })
    expect(once).toMatchObject({ durationSec: 3, offsetSec: 3 })
    expect('phaseSec' in once).toBe(false)
    expect(isClipLooping(once)).toBe(false)
    // A phase of nothing, or of a whole pass, is the top.
    for (const phaseSec of [0, -1, 5, 1e-9, 5 - 1e-9]) {
      const top = settledPhase({ ...partway, phaseSec })
      expect(top, `${phaseSec}`).toMatchObject({ offsetSec: 1, durationSec: 9 })
      expect('phaseSec' in top, `${phaseSec}`).toBe(false)
    }
    // More than a pass is as far into the pass it lands in.
    expect(settledPhase({ ...partway, phaseSec: 7 })).toMatchObject({ offsetSec: 1, phaseSec: 2 })
    // Not decoded yet: there is no telling, and it is left as it is.
    const loading = { ...partway, sourceDurationSec: null }
    expect(settledPhase(loading)).toBe(loading)
    // A stroke without one is given back as it is.
    const plain = clip({ offsetSec: 1 })
    expect(settledPhase(plain)).toBe(plain)
    expect(fromTheTop(plain)).toBe(plain)
    expect('phaseSec' in fromTheTop(partway)).toBe(false)
    // Whatever commits a stroke comes through this.
    expect(heldToSound({ ...partway, durationSec: 2 })).toMatchObject({ durationSec: 2, offsetSec: 3 })
    expect(heldToSound(partway)).toBe(partway)
  })

  it('folds its phase into where it enters when its end is dragged in short of the repeat, and keeps it otherwise', () => {
    expect(trimClipEnd(partway, -2, 60)).toMatchObject({ durationSec: 7, offsetSec: 1, phaseSec: 2 })
    expect(trimClipEnd(partway, 5, 60)).toMatchObject({ durationSec: 14, offsetSec: 1, phaseSec: 2 })
    const short = trimClipEnd(partway, -7, 60)
    expect(short).toMatchObject({ startSec: 11, durationSec: 2, offsetSec: 3 })
    expect('phaseSec' in short).toBe(false)
  })

  it('stays a piece of its repeat when its start is dragged in: it begins later in it, and comes round where it did', () => {
    // 1 s in: 3 s into the repeat, and it still comes round at 14 and 19 s to 1 s into the sound.
    expect(trimClipStart(partway, 1)).toMatchObject({ startSec: 12, durationSec: 8, offsetSec: 1, phaseSec: 3 })
    // Past where it comes round: 4 s in is 1 s into the next repeat.
    expect(trimClipStart(partway, 4)).toMatchObject({ startSec: 15, durationSec: 5, offsetSec: 1, phaseSec: 1 })
    // Onto where it comes round: it begins at the top.
    const top = trimClipStart(partway, 3)
    expect(top).toMatchObject({ startSec: 14, durationSec: 6, offsetSec: 1 })
    expect('phaseSec' in top).toBe(false)
    // In so far that what is left ends before the sound comes round again: it plays once from where it begins.
    const once = trimClipStart(partway, 8.5)
    expect(once.startSec).toBe(19.5)
    expect(once.durationSec).toBe(0.5)
    expect(once.offsetSec).toBeCloseTo(1.5, 12)
    expect('phaseSec' in once).toBe(false)
    // In and out again in two drags, inside one repeat, gives the stroke back.
    const back = trimClipStart(trimClipStart(partway, 1), -1)
    expect(back).toMatchObject({ startSec: 11, durationSec: 9, offsetSec: 1 })
    expect(back.phaseSec).toBeCloseTo(2, 12)
    // In past a repeat and out again in a second drag does not: out past the top of the repeat it begins in now,
    // it enters the sound before the part it repeated, and goes no further than the start of the sound.
    const crossed = trimClipStart(trimClipStart(partway, 4), -4)
    expect(crossed).toMatchObject({ startSec: 13, durationSec: 7, offsetSec: 0 })
    expect('phaseSec' in crossed).toBe(false)
    // A stroke with no phase is trimmed as it always was.
    const plain = clip({ offsetSec: 1, durationSec: 16 })
    expect(trimClipStart(plain, 6)).toMatchObject({ startSec: 10, durationSec: 10, offsetSec: 2 })
    expect(trimClipStart(plain, -0.5)).toMatchObject({ startSec: 3.5, durationSec: 16.5, offsetSec: 0.5 })
  })

  it('does not become a hair of its sound over and over when it began near the end of a repeat and its start is nudged', () => {
    // A stroke of two repeats and a little, turned round, begins a little short of the top (`reverseClip`).
    const turned = reverseClip(clip({ id: 'r', durationSec: 12.1 }))
    expect(turned.phaseSec).toBeCloseTo(5.9, 9)
    const nudged = trimClipStart(turned, 0.04)
    expect(nudged).toMatchObject({ reversed: true, offsetSec: 0, durationSec: 12.06 })
    expect(nudged.phaseSec).toBeCloseTo(5.94, 9)
    expect(passLengthSec(nudged)).toBe(6)
    // The piece after a cut late in a repeat, the same.
    const [, after] = splitClip(clip({ id: 'c', durationSec: 18 }), 4 + 5.9)
    const later = trimClipStart(after, 0.04)
    expect(later.offsetSec).toBe(0)
    expect(later.phaseSec).toBeCloseTo(5.94, 9)
  })

  it('takes back what lay before it in its repeat when its start is dragged out, then enters the sound sooner', () => {
    // 1.5 s out: still inside the repeat, half a second into it.
    expect(trimClipStart(partway, -1.5)).toMatchObject({ startSec: 9.5, durationSec: 10.5, offsetSec: 1 })
    expect(trimClipStart(partway, -1.5).phaseSec).toBeCloseTo(0.5, 12)
    // 2 s out is the top of the repeat.
    const top = trimClipStart(partway, -2)
    expect(top).toMatchObject({ startSec: 9, durationSec: 11, offsetSec: 1 })
    expect('phaseSec' in top).toBe(false)
    // Further out it enters the sound before the part it repeated: 2.5 s out is 0.5 s into the source.
    const sooner = trimClipStart(partway, -2.5)
    expect(sooner).toMatchObject({ startSec: 8.5, durationSec: 11.5, offsetSec: 0.5 })
    expect('phaseSec' in sooner).toBe(false)
    // And no further than the start of the source.
    expect(trimClipStart(partway, -10)).toMatchObject({ startSec: 8, durationSec: 12, offsetSec: 0 })
  })

  it('is erased into pieces of the same repeat: what is left of its start begins where it did, and a piece further on where the sound had got to', () => {
    const [left, right] = eraseSpan(partway, 15, 17)
    // 11..15 s still comes round at 14 s, from 2 s into its repeat.
    expect(left).toMatchObject({ id: 'p', startSec: 11, durationSec: 4, offsetSec: 1, phaseSec: 2 })
    // 17 s is 3 s into the repeat that starts at 14 s, and the piece still comes round at 19 s.
    expect(right).toMatchObject({ startSec: 17, durationSec: 3, offsetSec: 1, phaseSec: 3 })
    // One that ends before the sound comes round plays once from where it enters.
    const [, short] = eraseSpan(partway, 15, 19.5)
    expect(short).toMatchObject({ startSec: 19.5, durationSec: 0.5 })
    expect(short.offsetSec).toBeCloseTo(1.5, 12)
    expect('phaseSec' in short).toBe(false)
    // Erased from before where it first comes round, what is left of the start plays once.
    const [once] = eraseSpan(partway, 13, 20)
    expect(once).toMatchObject({ startSec: 11, durationSec: 2, offsetSec: 3 })
    expect('phaseSec' in once).toBe(false)
  })

  it('turned round twice plays what it played, however close to a repeat it begins', () => {
    // Phases a hair short of the end of the pass, either side of how close counts as on the repeat, on sounds of
    // several lengths. Whichever way each is settled, turned round and back it plays the seconds it played, to
    // within that closeness: the sound's own length round, since it is the whole sound that repeats.
    for (const sourceDurationSec of [2, 6, 7.3, 45]) {
      const hair = sourceDurationSec * 1e-6
      for (const short of [0.5, 0.999, 1, 1.0005, 1.001, 1.0011, 1.5, 3, 40]) {
        for (const durationSec of [0.3, 1, sourceDurationSec + 0.4]) {
          const stroke = settledPhase(clip({ sourceDurationSec, durationSec, phaseSec: sourceDurationSec - short * hair }))
          const twice = reverseClip(reverseClip(stroke))
          expect(twice.reversed).toBe(false)
          for (let sec = 0.011; sec < durationSec; sec += 0.0937) {
            const apart = Math.abs(soundSecAt(twice, sec) - soundSecAt(stroke, sec))
            expect(Math.min(apart, sourceDurationSec - apart), `${sourceDurationSec} s, ${short} hairs short, ${durationSec} s long, at ${sec}`).toBeLessThan(5 * hair)
          }
        }
      }
    }
    // The one a float step outside a bare millionth: 2 s of sound, 2 millionths of a second short of its end.
    const edge = settledPhase(clip({ sourceDurationSec: 2, durationSec: 0.3, phaseSec: 1.999998 }))
    expect('phaseSec' in edge).toBe(false)
    const back = reverseClip(reverseClip(edge))
    expect('phaseSec' in back).toBe(false)
    expect(back.offsetSec).toBeCloseTo(edge.offsetSec, 12)
    expect(back).toMatchObject({ reversed: false, durationSec: 0.3 })
  })

  it('takes a phase within a millionth of a repeat for the repeat, so a stroke that comes round still does when turned round', () => {
    // 3 microseconds short of the end of a 6 s pass: closer than a second pass is told by (`isClipLooping`).
    const hair = settledPhase(clip({ durationSec: 1, phaseSec: 5.999997 }))
    expect('phaseSec' in hair).toBe(false)
    expect(hair.offsetSec).toBe(0)
    // 10 microseconds short is a phase, and the stroke turned round and back is itself.
    const near = settledPhase(clip({ durationSec: 1, phaseSec: 5.99999 }))
    expect(near.phaseSec).toBe(5.99999)
    const turned = reverseClip(near)
    expect(isClipLooping(turned)).toBe(true)
    const back = reverseClip(turned)
    expect(back).toMatchObject({ reversed: false, offsetSec: 0, durationSec: 1 })
    expect(back.phaseSec).toBeCloseTo(5.99999, 9)
  })

  it('turns round to begin where it ended in its repeat, and back again', () => {
    // It ends 1 s into a repeat (2 + 9 s over repeats of 5): played the other way it begins 1 s short of the top.
    const back = reverseClip(partway)
    expect(back).toMatchObject({ reversed: true, offsetSec: 1, phaseSec: 4, durationSec: 9 })
    expect(reverseClip(back)).toEqual(partway)
  })
})

describe('eraseSpan', () => {
  // 4..10 s on the timeline, the whole of a 6 s source.
  const stroke = clip({ id: 'a', fadeInSec: 1, fadeOutSec: 1 })

  it('splits a stroke in two when the middle is erased', () => {
    const pieces = eraseSpan(stroke, 6, 8)
    expect(pieces).toHaveLength(2)
    const [left, right] = pieces
    expect(left).toMatchObject({ id: 'a', startSec: 4, durationSec: 2, offsetSec: 0 })
    expect(right).toMatchObject({ startSec: 8, durationSec: 2, offsetSec: 4 })
    expect(right.id).not.toBe('a')
    // The right-hand piece still ends where the source does.
    expect(right.offsetSec + right.durationSec).toBe(6)
    for (const piece of pieces) {
      expect(piece.sampleId).toBe(stroke.sampleId)
      expect(piece.row).toBe(stroke.row)
      expect(piece.rows).toBe(stroke.rows)
      expect(piece.sourceDurationSec).toBe(6)
      // A piece keeps its length when the sample is decoded again.
      expect(piece.fixedLength).toBe(true)
    }
  })

  it('keeps each fade on the edge it belonged to and cuts the new edges square', () => {
    const [left, right] = eraseSpan(stroke, 6, 8)
    expect(left.fadeInSec).toBe(1)
    expect(left.fadeOutSec).toBe(0)
    expect(right.fadeInSec).toBe(0)
    expect(right.fadeOutSec).toBe(1)
  })

  it('takes the span in either direction', () => {
    const [left, right] = eraseSpan(stroke, 8, 6)
    expect(left).toMatchObject({ startSec: 4, durationSec: 2 })
    expect(right).toMatchObject({ startSec: 8, durationSec: 2, offsetSec: 4 })
  })

  it('trims the end when the erase runs off it', () => {
    const pieces = eraseSpan(stroke, 8, 40)
    expect(pieces).toHaveLength(1)
    expect(pieces[0]).toMatchObject({
      id: 'a',
      startSec: 4,
      durationSec: 4,
      offsetSec: 0,
      fadeInSec: 1,
      fadeOutSec: 0,
    })
  })

  it('trims the start, moving into the source, and the piece keeps the stroke\u2019s id', () => {
    const pieces = eraseSpan(stroke, 0, 6)
    expect(pieces).toHaveLength(1)
    expect(pieces[0]).toMatchObject({
      id: 'a',
      startSec: 6,
      durationSec: 4,
      offsetSec: 2,
      fadeInSec: 0,
      fadeOutSec: 1,
    })
  })

  it('removes the stroke when everything is erased', () => {
    expect(eraseSpan(stroke, 0, LOOP_LENGTH_SEC)).toEqual([])
    expect(eraseSpan(stroke, 4, 10)).toEqual([])
  })

  it('drops a leftover too short to grab', () => {
    expect(eraseSpan(stroke, 4 + MIN_CLIP_SEC / 2, 10)).toEqual([])
    const pieces = eraseSpan(stroke, 4 + MIN_CLIP_SEC / 2, 7)
    expect(pieces).toHaveLength(1)
    expect(pieces[0]).toMatchObject({ id: 'a', startSec: 7, offsetSec: 3 })
  })

  it('leaves a stroke the span does not reach exactly as it was', () => {
    expect(eraseSpan(stroke, 12, 14)).toEqual([stroke])
    expect(eraseSpan(stroke, 12, 14)[0]).toBe(stroke)
    expect(eraseSpan(stroke, 0, 4)[0]).toBe(stroke)
    expect(eraseSpan(stroke, 7, 7)[0]).toBe(stroke)
  })

  it('leaves a stroke the span reaches only a hair into as it was: beats in seconds leave float dust', () => {
    // At 100 bpm a beat is 0.6 s, and no two sums of beats need agree to the last digit.
    const beat = 0.6
    // Painted over beats 3 to 18, a stroke ends at 10.8 s; beat 18 is 10.799999999999999.
    const before = clip({ id: 'a', startSec: 3 * beat, durationSec: 18 * beat - 3 * beat, sourceDurationSec: 12, fadeOutSec: 1 })
    expect(clipEndSec(before)).toBeGreaterThan(18 * beat)
    expect(eraseSpan(before, 18 * beat, 20 * beat)).toEqual([before])
    expect(eraseSpan(before, 18 * beat, 20 * beat)[0]).toBe(before)
    // A copy laid right after a stroke over beats 7 to 21 starts at 12.599999999999998; beat 21 is 12.6.
    const after = clip({ id: 'b', startSec: 7 * beat + (21 * beat - 7 * beat), durationSec: 3, fadeInSec: 1 })
    expect(after.startSec).toBeLessThan(21 * beat)
    expect(eraseSpan(after, 19 * beat, 21 * beat)).toEqual([after])
    expect(eraseSpan(after, 19 * beat, 21 * beat)[0]).toBe(after)
  })

  it('counts the offset from where a trimmed stroke already entered the source', () => {
    const trimmed = clip({ id: 'a', offsetSec: 1, durationSec: 4 })
    const [left, right] = eraseSpan(trimmed, 5, 6)
    expect(left).toMatchObject({ startSec: 4, durationSec: 1, offsetSec: 1 })
    // 2 s into a stroke that entered the source at 1 s.
    expect(right).toMatchObject({ startSec: 6, durationSec: 2, offsetSec: 3 })
  })

  it('leaves every piece at the level the stroke had', () => {
    const quiet = clip({ id: 'a', gainDb: -9.5 })
    // The middle cut out: two pieces. One end cut off: one.
    expect(eraseSpan(quiet, 6, 8).map((piece) => piece.gainDb)).toEqual([-9.5, -9.5])
    expect(eraseSpan(quiet, 2, 6).map((piece) => piece.gainDb)).toEqual([-9.5])
  })

  describe('on a stroke that repeats its source', () => {
    // 0..12 s, entering a 6 s source at 1 s: a 5 s pass played 2.4 times.
    const looping = clip({ id: 'a', startSec: 0, durationSec: 12, offsetSec: 1 })

    it('enters the right-hand piece where the repeat had got to', () => {
      const [left, right] = eraseSpan(looping, 6, 7)
      expect(left).toMatchObject({ startSec: 0, durationSec: 6, offsetSec: 1 })
      expect(isClipLooping(left)).toBe(true)
      // 7 s in is 2 s into the second pass: source second 1 + 2.
      expect(right).toMatchObject({ startSec: 7, durationSec: 5, offsetSec: 3 })
    })

    it('enters at the top of the pass when the cut lands on a repeat', () => {
      const [, right] = eraseSpan(looping, 4, 5)
      expect(right).toMatchObject({ startSec: 5, durationSec: 7, offsetSec: 1 })
      const [, later] = eraseSpan(looping, 9, 10)
      expect(later).toMatchObject({ startSec: 10, durationSec: 2, offsetSec: 1 })
    })

    it('never enters the source past its end', () => {
      for (const to of [1, 2.5, 4.75, 5.25, 8, 11.5]) {
        const pieces = eraseSpan(looping, 0, to)
        expect(pieces).toHaveLength(1)
        expect(pieces[0].offsetSec, `cut at ${to}`).toBeCloseTo(1 + (to % 5), 10)
        expect(pieces[0].offsetSec, `cut at ${to}`).toBeLessThan(6)
      }
    })

    it('enters at the top of the pass when the cut lands a hair short of a repeat: beats in seconds leave float dust', () => {
      // At 100 bpm a beat is 0.6 s: a sound two beats long painted over sixteen, cut on a beat.
      const beat = 0.6
      const twoBeats = clip({ id: 'a', startSec: 0, durationSec: 16 * beat, sourceDurationSec: 2 * beat })
      for (const beats of [6, 12]) {
        const [piece] = eraseSpan(twoBeats, 0, beats * beat)
        expect(piece.offsetSec, `cut at beat ${beats}`).toBe(0)
        expect(passLengthSec(piece), `cut at beat ${beats}`).toBe(2 * beat)
      }
    })

    it('enters at the top of the next pass when less than the shortest pass is left of this one', () => {
      // 4.98 s into a 5 s pass: 20 ms of the source are left, and a pass is never that short.
      const [, right] = eraseSpan(looping, 4, 4.98)
      expect(right).toMatchObject({ startSec: 4.98, offsetSec: 1 })
      expect(passLengthSec(right)).toBe(5)
    })

    it('keeps every pass of a piece inside the source, wherever the cut and whatever the tempo', () => {
      for (const bpm of [70, 90, 100, 110, 140, 174]) {
        const beat = 60 / bpm
        for (const sourceBeats of [1, 2, 4]) {
          const painted = clip({ id: 'a', startSec: 0, durationSec: 16 * beat, sourceDurationSec: sourceBeats * beat })
          for (let beats = 1; beats < 16; beats += 1) {
            const [piece] = eraseSpan(painted, 0, beats * beat)
            const passEnd = piece.offsetSec + (passLengthSec(piece) ?? 0)
            expect(passEnd, `${bpm} bpm, ${sourceBeats} beats of sound, cut at beat ${beats}`).toBeLessThanOrEqual(sourceBeats * beat + 1e-9)
          }
        }
      }
    })
  })

  describe('automation', () => {
    it('gives each piece its part of the line, stretched back over the piece', () => {
      const ramp = clip({
        id: 'a',
        automation: [
          [0, 1],
          [1, 0],
        ],
      })
      // The stroke is 6 s long: 5.5..8.5 s is its second and third quarter.
      const [left, right] = eraseSpan(ramp, 5.5, 8.5)
      expect(left.automation).toEqual([
        [0, 1],
        [1, 0.75],
      ])
      expect(right.automation).toEqual([
        [0, 0.25],
        [1, 0],
      ])
    })

    it('keeps the breakpoints inside a piece at the same seconds', () => {
      const bent = clip({
        id: 'a',
        automation: [
          [0, 1],
          [0.5, 0.2],
          [1, 0],
        ],
      })
      const [piece] = eraseSpan(bent, 8.5, 10)
      expect(piece.durationSec).toBe(4.5)
      expect(piece.automation).toHaveLength(3)
      expect(piece.automation[0]).toEqual([0, 1])
      // 3 s into the stroke, now two thirds of the way along the piece.
      expect(piece.automation[1][0]).toBeCloseTo(3 / 4.5, 10)
      expect(piece.automation[1][1]).toBe(0.2)
      expect(piece.automation[2][0]).toBe(1)
      expect(piece.automation[2][1]).toBeCloseTo(0.1, 10)
    })

    it('stays empty on a stroke that had none', () => {
      const [left, right] = eraseSpan(stroke, 6, 8)
      expect(left.automation).toEqual([])
      expect(right.automation).toEqual([])
    })
  })
})

describe('setClipGain', () => {
  it('sets the stroke\u2019s own level and nothing else', () => {
    const origin = clip({ rows: 4, fadeInSec: 1 })
    expect(setClipGain(origin, -6)).toEqual({ ...origin, gainDb: -6 })
    expect(setClipGain(origin, -6).rows).toBe(4)
  })

  it('keeps the level inside its range, to a tenth of a dB', () => {
    expect(STROKE_GAIN_MIN_DB).toBe(-36)
    expect(STROKE_GAIN_MAX_DB).toBe(6)
    expect(setClipGain(clip(), -90).gainDb).toBe(STROKE_GAIN_MIN_DB)
    expect(setClipGain(clip(), 24).gainDb).toBe(STROKE_GAIN_MAX_DB)
    expect(setClipGain(clip(), -6.04).gainDb).toBe(-6)
    expect(setClipGain(clip(), 0.1 + 0.2).gainDb).toBe(0.3)
    expect(setClipGain(clip(), Number.NaN).gainDb).toBe(0)
    expect(Object.is(setClipGain(clip({ gainDb: -3 }), -0.01).gainDb, 0)).toBe(true)
  })

  it('hands back the same stroke when nothing changed', () => {
    const origin = clip({ gainDb: -6 })
    expect(setClipGain(origin, -6)).toBe(origin)
    expect(setClipGain(origin, -6.04)).toBe(origin)
  })
})

describe('levelWaveScale', () => {
  it('draws the wave at its full height at 0 dB and half of it for every 10 dB down', () => {
    expect(levelWaveScale(0)).toBe(1)
    expect(levelWaveScale(-10)).toBeCloseTo(0.5, 10)
    expect(levelWaveScale(-20)).toBeCloseTo(0.25, 10)
  })

  it('is plainly smaller at −6 dB, and nearly flat but still there at the bottom of the range', () => {
    expect(levelWaveScale(-6)).toBeCloseTo(0.66, 2)
    expect(levelWaveScale(-18)).toBeCloseTo(0.287, 3)
    expect(levelWaveScale(STROKE_GAIN_MIN_DB)).toBeGreaterThan(0.08)
    expect(levelWaveScale(STROKE_GAIN_MIN_DB)).toBeLessThan(0.1)
  })

  it('gets smaller with every step down, and fills out over 0 dB', () => {
    for (let db = STROKE_GAIN_MAX_DB; db > STROKE_GAIN_MIN_DB; db -= 1) {
      expect(levelWaveScale(db - 1), `${db - 1} dB`).toBeLessThan(levelWaveScale(db))
    }
    expect(levelWaveScale(STROKE_GAIN_MAX_DB)).toBeGreaterThan(1)
  })
})

describe('duplicateClip', () => {
  it('places the copy right after the original under a new id', () => {
    const origin = clip({ id: 'a', row: 3, rows: 4, offsetSec: 1, durationSec: 5, muted: true })
    const copy = duplicateClip(origin)
    expect(copy.id).not.toBe('a')
    expect(copy).toEqual({ ...origin, id: copy.id, startSec: 9 })
  })

  it('keeps the stroke\u2019s own level', () => {
    expect(duplicateClip(clip({ gainDb: -12 })).gainDb).toBe(-12)
  })

  it('uses the room up to the very end of the loop', () => {
    const origin = clip({ startSec: LOOP_LENGTH_SEC - 12, durationSec: 6 })
    expect(duplicateClip(origin).startSec).toBe(LOOP_LENGTH_SEC - 6)
  })

  it('takes a copy that ends a hair past the end of the loop as fitting: beats in seconds leave float dust', () => {
    // Sixteen bars at 100 bpm are 38.4 s. The two beats before the last two: 36 + 1.2 + 1.2 is 38.400000000000006.
    const origin = clip({ startSec: 36, durationSec: 1.2 })
    expect(duplicateClip(origin, 38.4).startSec).toBe(37.2)
  })

  it('goes back to the start of the loop when there is no room after the original', () => {
    const origin = clip({ id: 'a', row: 3, startSec: LOOP_LENGTH_SEC - 8, durationSec: 6 })
    const copy = duplicateClip(origin)
    expect(copy.id).not.toBe('a')
    expect(copy.startSec).toBe(0)
    expect(copy.row).toBe(3)
    expect(copy.durationSec).toBe(6)
  })
})

describe('pasteClip', () => {
  it('lays a copy down where it is asked to start, as it was: its rows, its length, its fades and its level', () => {
    const origin = clip({ id: 'a', startSec: 4, row: 3, rows: 4, offsetSec: 1, durationSec: 5, gainDb: -6, muted: true })
    const pasted = pasteClip(origin, 12)
    expect(pasted.id).not.toBe('a')
    expect(pasted).toEqual({ ...origin, id: pasted.id, startSec: 12 })
    // Where the original is, too: a copy on top of it.
    expect(pasteClip(origin, 4)).toEqual({ ...origin, id: expect.any(String), startSec: 4 })
    expect(pasteClip(origin, 4).id).not.toBe('a')
  })

  it('keeps the copy whole inside the loop: asked to start too near the end, it ends on it', () => {
    const origin = clip({ startSec: 2, durationSec: 6 })
    expect(pasteClip(origin, LOOP_LENGTH_SEC - 1).startSec).toBe(LOOP_LENGTH_SEC - 6)
    expect(pasteClip(origin, -3).startSec).toBe(0)
    expect(pasteClip(origin, 10, 12).startSec).toBe(6)
  })
})

describe('cropStrokes', () => {
  it('keeps what fits, leaves out what starts at the new end or past it, and cuts what runs over it', () => {
    const fits = clip({ id: 'fits', startSec: 4, durationSec: 6 })
    const past = clip({ id: 'past', startSec: 12, durationSec: 2 })
    const onEnd = clip({ id: 'on-end', startSec: 10, durationSec: 2 })
    const over = clip({ id: 'over', startSec: 8, durationSec: 6, fadeOutSec: 1 })
    const kept = cropStrokes([fits, past, onEnd, over], 10)
    expect(kept.map((stroke) => stroke.id)).toEqual(['fits', 'over'])
    // A stroke that fits is the stroke it was.
    expect(kept[0]).toBe(fits)
    // One over the end is cut there, as an erase from the end on would cut it.
    expect(kept[1]).toEqual(eraseSpan(over, 10, 14)[0])
    expect(kept[1]).toMatchObject({ startSec: 8, durationSec: 2 })
  })

  it('takes a start or an end a hair off the new end as on it: beats in seconds leave float dust', () => {
    const endSec = 3840 / 98.5
    const upTo = clip({ id: 'up-to', startSec: endSec - 6 + 1e-9, durationSec: 6 })
    const from = clip({ id: 'from', startSec: endSec - 1e-9, durationSec: 6 })
    const kept = cropStrokes([upTo, from], endSec)
    expect(kept).toEqual([upTo])
    expect(kept[0]).toBe(upTo)
  })

  it('leaves a longer piece as it was', () => {
    const strokes = [clip({ id: 'a' }), clip({ id: 'b', startSec: 20 })]
    expect(cropStrokes(strokes, 64)).toEqual(strokes)
  })
})

describe('repeatStrokes', () => {
  it('copies every stroke that far on under a new id, as it stands', () => {
    const first = clip({ id: 'a', startSec: 4, row: 3, rows: 4, gainDb: -6, muted: true, fadeInSec: 0.5 })
    const second = clip({ id: 'b', startSec: 30, durationSec: 6 })
    const copies = repeatStrokes([first, second], 32)
    expect(copies).toHaveLength(2)
    expect(copies[0]).toEqual({ ...first, id: copies[0].id, startSec: 36 })
    // One that rang past the old end rings past the middle of the new piece.
    expect(copies[1]).toEqual({ ...second, id: copies[1].id, startSec: 62 })
    expect(new Set([first.id, second.id, copies[0].id, copies[1].id]).size).toBe(4)
    // The strokes copied from are not touched.
    expect(first.startSec).toBe(4)
  })
})

describe('quantizeClip', () => {
  // A grid of half a second in a piece of 32 seconds: quarter notes at 120.
  const quantized = (overrides: Partial<SampleRegion>, gridSec = 0.5) => quantizeClip(clip(overrides), gridSec, LOOP_LENGTH_SEC)

  it('puts the start on the nearest line and the end on the nearest after it', () => {
    const moved = quantized({ startSec: 4.2, durationSec: 12.1, sourceDurationSec: 20 })
    expect(moved.startSec).toBe(4)
    expect(clipEndSec(moved)).toBe(16.5)
    expect(moved.fixedLength).toBe(true)
  })

  it('rounds to the nearer line either way', () => {
    expect(quantized({ startSec: 4.26, durationSec: 3.5, sourceDurationSec: 20 }).startSec).toBe(4.5)
    expect(quantized({ startSec: 4.24, durationSec: 3.5, sourceDurationSec: 20 }).startSec).toBe(4)
  })

  it('answers the same stroke when it is on the grid already', () => {
    const on = clip({ startSec: 4, durationSec: 6 })
    expect(quantizeClip(on, 0.5, LOOP_LENGTH_SEC)).toBe(on)
  })

  it('leaves a stroke at least one line long', () => {
    const short = quantized({ startSec: 4.1, durationSec: 0.1, sourceDurationSec: 20 })
    expect(short.startSec).toBe(4)
    expect(short.durationSec).toBe(0.5)
  })

  it('keeps a stroke inside the piece', () => {
    const late = quantized({ startSec: 31.9, durationSec: 0.1, sourceDurationSec: 20 })
    expect(late.startSec).toBe(31.5)
    expect(clipEndSec(late)).toBe(LOOP_LENGTH_SEC)
    const early = quantized({ startSec: 0.1, durationSec: 3.95, sourceDurationSec: 20 })
    expect(early.startSec).toBe(0)
    expect(clipEndSec(early)).toBe(4)
  })

  it('moves only the start of a sound that plays once and would have to start over to reach the line', () => {
    // 1.3 s of sound from 4.2: the nearest line after its end is 5.5, past where the sound is over.
    const once = quantized({ startSec: 4.2, durationSec: 1.3, sourceDurationSec: 1.3 })
    expect(once.startSec).toBe(4)
    expect(once.durationSec).toBeCloseTo(1.3, 10)
    expect(isClipLooping(once)).toBe(false)
  })

  it('takes a sound that repeats to the line', () => {
    const looping = quantized({ startSec: 4.2, durationSec: 7.1, sourceDurationSec: 2 })
    expect(looping.startSec).toBe(4)
    expect(clipEndSec(looping)).toBe(11.5)
  })

  it('follows the grid it is given', () => {
    const sixteenths = quantized({ startSec: 4.2, durationSec: 12.1, sourceDurationSec: 20 }, 0.125)
    expect(sixteenths.startSec).toBe(4.25)
    expect(clipEndSec(sixteenths)).toBeCloseTo(16.25, 10)
  })

  it('leaves the stroke alone for a grid of no width', () => {
    const off = clip({ startSec: 4.2 })
    expect(quantizeClip(off, 0, LOOP_LENGTH_SEC)).toBe(off)
  })

  it('puts the stroke at the start for a grid wider than the piece, whose one line that is', () => {
    // A sound that plays once keeps its length there.
    const once = quantizeClip(clip({ startSec: 4.2 }), 64, LOOP_LENGTH_SEC)
    expect(once.startSec).toBe(0)
    expect(once.durationSec).toBe(6)
    // One that repeats runs to the end of the piece, the only line after.
    const looping = quantizeClip(clip({ startSec: 4.2, durationSec: 20, sourceDurationSec: 2 }), 64, LOOP_LENGTH_SEC)
    expect(looping.startSec).toBe(0)
    expect(clipEndSec(looping)).toBe(LOOP_LENGTH_SEC)
  })
})
