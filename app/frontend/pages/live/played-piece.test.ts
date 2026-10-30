import { describe, expect, it } from 'vitest'

import type { Score, ScoreAudioTrack } from '@kieranklaassen/live-mix'

import { brushLaneId } from '@/audio/arrangement-score'
import { loopFromSec, loopSpanSec, playedLoop } from '@/audio/loop-brace'
import { LOOP_LENGTH_SEC } from '@/audio/tempo'

import { Arrangement } from './arrangement'
import { pieceId, playedDocumentOf, playedScore, strokesUnderBrace } from './played-piece'
import { automationHeardAt } from './timeline-clips'
import { createSampleRegion, type AutomationPoint, type SampleRegion } from './timeline-model'

/** A stroke of a 10 s sound that keeps time: 4 s long, entering the sound at its start, unless told otherwise. */
function stroke(id: string, startSec: number, overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec, sourceDurationSec: 10 }),
    id,
    durationSec: 4,
    ...overrides,
  }
}

function clips(score: Score, sampleId = 7) {
  const track = score.tracks.find((candidate) => candidate.id === `brush-${sampleId}`) as ScoreAudioTrack | undefined
  return (track?.clips ?? []).map((clip) => ({ id: clip.id, startSec: clip.startSec, durationSec: clip.durationSec, offsetSec: clip.offsetSec ?? 0 }))
}

const BRACE = { startSec: 8, endSec: 12 }

describe('strokesUnderBrace', () => {
  it('leaves out what lies outside the brace, a stroke that only touches it included', () => {
    const field = [stroke('before', 2), stroke('touching', 4), stroke('after', 12), stroke('far', 20)]
    expect(strokesUnderBrace(field, BRACE)).toEqual([])
  })

  it('moves a stroke wholly inside the brace to where it is from the brace\'s start, and changes nothing else of it', () => {
    const inside = stroke('in', 9, { durationSec: 2, offsetSec: 1.5, row: 5 })
    expect(strokesUnderBrace([inside], BRACE)).toEqual([{ ...inside, startSec: 1 }])
  })

  it('cuts a stroke that starts before the brace: what is left plays the part of the sound it had', () => {
    const [left, ...more] = strokesUnderBrace([stroke('a', 6)], BRACE)
    expect(more).toEqual([])
    expect(left.id).toBe('a')
    expect(left.startSec).toBe(0)
    expect(left.durationSec).toBeCloseTo(2)
    expect(left.offsetSec).toBeCloseTo(2)
  })

  it('cuts a stroke that runs past the brace off at its end', () => {
    const [left, ...more] = strokesUnderBrace([stroke('a', 10)], BRACE)
    expect(more).toEqual([])
    expect(left.id).toBe('a')
    expect(left.startSec).toBe(2)
    expect(left.durationSec).toBeCloseTo(2)
    expect(left.offsetSec ?? 0).toBe(0)
  })

  it('cuts a stroke that covers the brace at both ends', () => {
    const [left, ...more] = strokesUnderBrace([stroke('a', 4, { durationSec: 10 })], BRACE)
    expect(more).toEqual([])
    expect(left.startSec).toBe(0)
    expect(left.durationSec).toBeCloseTo(4)
    expect(left.offsetSec).toBeCloseTo(4)
  })

  it('cuts a stroke that repeats its sound inside a repeat: one piece, which goes on from there and comes round to the top', () => {
    // Three rounds of a 10 s sound from 0 s. The brace starts 4 s into the second.
    const [left, ...more] = strokesUnderBrace([stroke('a', 0, { durationSec: 30 })], { startSec: 14, endSec: 22 })
    expect(more).toEqual([])
    expect(left).toMatchObject({ id: 'a', startSec: 0, durationSec: 8, offsetSec: 0, phaseSec: 4 })
  })

  it('cuts a stroke that repeats its sound a hair after it starts: it goes on repeating all of the sound', () => {
    // A 2 s sound repeated for 20 s from 7.97 s. The brace starts 30 ms into it, nearer its start than Split cuts.
    const [left, ...more] = strokesUnderBrace([stroke('a', 7.97, { sourceDurationSec: 2, durationSec: 20 })], { startSec: 8, endSec: 24 })
    expect(more).toEqual([])
    expect(left).toMatchObject({ id: 'a', startSec: 0, offsetSec: 0 })
    expect(left.durationSec).toBeCloseTo(16, 9)
    expect(left.phaseSec).toBeCloseTo(0.03, 9)
  })

  it('cuts a level line at the brace\'s two ends at the level that was heard there', () => {
    const line: AutomationPoint[] = [[0, 1], [1, 0.5]]
    // 10..14 s, cut at the brace's end, and 6..10 s, cut at its start: each halfway along the line.
    const [ending] = strokesUnderBrace([stroke('a', 10, { automation: line })], BRACE)
    expect(ending.automation).toEqual([[0, 1], [1, automationHeardAt(line, 0.5)]])
    const [starting] = strokesUnderBrace([stroke('a', 6, { automation: line })], BRACE)
    expect(starting.automation).toEqual([[0, automationHeardAt(line, 0.5)], [1, 0.5]])
    // Louder than the picture halfway between two points far apart, which is what played there.
    expect(automationHeardAt(line, 0.5)).toBeGreaterThan(0.8)
  })

  it('leaves a fade that a cut falls inside off what is left, and keeps one that lies inside the brace', () => {
    const [cut] = strokesUnderBrace([stroke('a', 6, { durationSec: 8, fadeInSec: 3, fadeOutSec: 3 })], BRACE)
    expect(cut).toMatchObject({ startSec: 0, fadeInSec: 0, fadeOutSec: 0 })
    const [kept] = strokesUnderBrace([stroke('a', 6, { fadeInSec: 1, fadeOutSec: 1 })], BRACE)
    expect(kept).toMatchObject({ startSec: 0, fadeInSec: 0, fadeOutSec: 1 })
  })

  it('leaves out a stroke with less inside the brace than the shortest stroke is long', () => {
    expect(strokesUnderBrace([stroke('a', 4.02), stroke('b', 11.98)], BRACE)).toEqual([])
  })

  it('cuts a stroke whose sound is not decoded yet where it lies: what it plays there is not known', () => {
    const [left, ...more] = strokesUnderBrace([stroke('a', 6, { sourceDurationSec: null, durationSec: 10 })], BRACE)
    expect(more).toEqual([])
    expect(left).toMatchObject({ id: 'a', startSec: 0 })
    expect(left.durationSec).toBeCloseTo(4, 9)
  })

  it('gives the pieces of one stroke the same ids every time', () => {
    expect(pieceId('a', 0)).toBe('a')
    expect(pieceId('a', 1)).toBe('a~1')
    const field = [stroke('a', 6), stroke('b', 9, { durationSec: 1 })]
    expect(strokesUnderBrace(field, BRACE).map((each) => each.id)).toEqual(strokesUnderBrace(field, BRACE).map((each) => each.id))
  })

  it('leaves the strokes it was given as they were', () => {
    const field = [stroke('a', 6), stroke('b', 10)]
    const before = JSON.stringify(field)
    strokesUnderBrace(field, BRACE)
    expect(JSON.stringify(field)).toBe(before)
  })
})

describe('playedScore', () => {
  function piece(): Arrangement {
    const arrangement = new Arrangement(undefined, { bracePlays: true })
    arrangement.commit([stroke('a', 6), stroke('b', 9, { durationSec: 1 }), stroke('c', 20)], 'Paint')
    return arrangement
  }

  it('is the piece itself, the same object, while the loop is the whole of it', () => {
    const arrangement = piece()
    expect(playedScore(arrangement.document.score)).toBe(arrangement.document.score)
  })

  it('is the piece the brace leaves, as long as the brace, while the loop is on around a part', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    const whole = arrangement.document.score
    const played = playedScore(whole)
    expect(played).not.toBe(whole)
    expect(played.transport.loop).toEqual({ enabled: true, lengthSec: 4 })
    expect(clips(played)).toEqual([
      { id: 'a', startSec: 0, durationSec: 2, offsetSec: 2 },
      { id: 'b', startSec: 1, durationSec: 1, offsetSec: 0 },
    ])
    // The piece itself holds every stroke whole, where it was.
    expect(whole.transport.loop.lengthSec).toBe(LOOP_LENGTH_SEC)
    expect(clips(whole).map((clip) => [clip.id, clip.startSec, clip.durationSec])).toEqual([
      ['a', 6, 4],
      ['b', 9, 1],
      ['c', 20, 4],
    ])
    // Asked again, it is the same score: the engine has nothing new to render.
    expect(playedScore(whole)).toBe(played)
  })

  it('is the whole piece again with the loop off, and the brace waits', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    arrangement.setLoopEnabled(false)
    expect(arrangement.brace).toEqual(BRACE)
    expect(playedScore(arrangement.document.score)).toBe(arrangement.document.score)
    arrangement.setLoopEnabled(true)
    expect(playedScore(arrangement.document.score).transport.loop.lengthSec).toBe(4)
  })

  it('puts every lane on the brace\'s loop: a realign is a length of the whole piece', () => {
    const arrangement = new Arrangement(undefined, { bracePlays: true })
    arrangement.commit([stroke('a', 6), stroke('z', 9, { sampleId: 8, name: 'Bell' })], 'Paint')
    arrangement.setRealign('never')
    const laned = arrangement.document.score.tracks.filter((track) => track.kind === 'audio' && (track.loopLengthSec ?? null) !== null)
    expect(laned.length).toBeGreaterThan(0)
    arrangement.loopAround(8, 12)
    const played = playedScore(arrangement.document.score)
    expect(played.tracks.filter((track) => track.kind === 'audio' && (track.loopLengthSec ?? null) !== null)).toEqual([])
  })

  it('plays a repeating stroke cut inside a repeat from where the cut fell, round the whole of what it repeats', () => {
    const arrangement = new Arrangement(undefined, { bracePlays: true })
    arrangement.commit([stroke('a', 0, { durationSec: 30 })], 'Paint')
    arrangement.loopAround(14, 22)
    const track = playedScore(arrangement.document.score).tracks.find((candidate) => candidate.id === 'brush-7') as ScoreAudioTrack
    // One clip, entering the sound 4 s in and repeating all 10 s of it.
    expect(track.clips.map((clip) => [clip.id, clip.startSec, clip.durationSec, clip.offsetSec, clip.loopStartSec, clip.loopEndSec])).toEqual([['a', 0, 8, 4, 0, 10]])
  })

  it('carries a stroke\'s level line into what is left of it', () => {
    const arrangement = new Arrangement(undefined, { bracePlays: true })
    arrangement.commit([stroke('a', 6, { automation: [[0, 1], [1, 0]] })], 'Paint')
    arrangement.loopAround(8, 12)
    const played = playedScore(arrangement.document.score)
    const lane = played.lanes.find((candidate) => candidate.id === brushLaneId(7))
    expect(lane?.breakpoints.length).toBeGreaterThan(0)
    // Nothing of it lies past the loop that plays.
    for (const point of lane?.breakpoints ?? []) expect(point.timeSec).toBeLessThanOrEqual(4 + 1e-6)
  })
})

describe('playedDocumentOf', () => {
  it('is the arrangement\'s own document where the piece is heard whole', () => {
    const arrangement = new Arrangement()
    expect(arrangement.bracePlays).toBe(false)
    expect(playedDocumentOf(arrangement)).toBe(arrangement.document)
    arrangement.loopAround(8, 12)
    // The brace is kept, and nothing counts its seconds from it.
    expect(arrangement.brace).toEqual(BRACE)
    expect(playedLoop()).toBeNull()
  })

  it('follows the arrangement through its brace, and tells its listeners when the arrangement changes', () => {
    const arrangement = new Arrangement(undefined, { bracePlays: true })
    arrangement.commit([stroke('a', 6)], 'Paint')
    const played = playedDocumentOf(arrangement)
    expect(played).not.toBe(arrangement.document)
    expect(played.score).toBe(arrangement.document.score)

    let told = 0
    const stop = played.onChange(() => {
      told += 1
    })
    arrangement.loopAround(8, 12)
    expect(told).toBeGreaterThan(0)
    expect(played.score.transport.loop.lengthSec).toBe(4)
    expect(clips(played.score)).toEqual([{ id: 'a', startSec: 0, durationSec: 2, offsetSec: 2 }])
    expect(loopFromSec()).toBe(8)
    expect(loopSpanSec()).toBe(4)

    // One undo takes the brace back, and with it the loop that plays.
    arrangement.undo()
    expect(arrangement.brace).toBeNull()
    expect(played.score).toBe(arrangement.document.score)
    expect(playedLoop()).toBeNull()
    expect(clips(played.score)).toEqual([{ id: 'a', startSec: 6, durationSec: 4, offsetSec: 0 }])

    stop()
    const before = told
    arrangement.redo()
    expect(told).toBe(before)
  })
})
