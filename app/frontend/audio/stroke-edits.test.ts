import { describe, expect, it } from 'vitest'

import { ScoreDocument, type Clip, type Score } from '@kieranklaassen/live-mix'

import { createArrangementScore, soundOps } from './arrangement-score'
import { StrokeEdits, clipShape } from './stroke-edits'

function clip(id: string, extra: Partial<Clip> = {}): Clip {
  return {
    id,
    sourceId: '7',
    startSec: 2,
    offsetSec: 0,
    durationSec: 8,
    fadeInSec: 0,
    fadeOutSec: 0,
    fadeCurve: 'linear',
    gainDb: 0,
    ...extra,
  }
}

function documentWith(clips: Clip[]): ScoreDocument {
  const document = new ScoreDocument(createArrangementScore())
  document.apply({
    type: 'batch',
    ops: [
      ...soundOps(document.score, { sampleId: 7, name: 'Pad' }),
      ...clips.map((item) => ({ type: 'clip.add' as const, track: 'brush-7', clip: item })),
    ],
  })
  return document
}

const ids = (score: Score, edits: StrokeEdits) => edits.changed(score).map((edit) => edit.clipId)

describe('clipShape', () => {
  it('is the same for a clip that only moved in level or place', () => {
    const before = clip('a', { pan: 0 })
    expect(clipShape({ ...before, gainDb: -6, pan: 0.3, lowpassHz: 4000, spaceDb: -12 })).toBe(
      clipShape(before),
    )
    expect(clipShape({ ...before, meta: { paint: { row: 4 } } })).toBe(clipShape(before))
    // Without a place (Depth at 0) the level is all that moves, and it is followed.
    expect(clipShape(clip('a', { gainDb: -9 }))).toBe(clipShape(clip('a')))
  })

  it('differs when a clip without a place comes to have one, or loses it', () => {
    // Its voice was started with a level and nothing to pan, dull or send with.
    const plain = clipShape(clip('a'))
    expect(clipShape(clip('a', { pan: 0 }))).not.toBe(plain)
    expect(clipShape(clip('a', { lowpassHz: 4000 }))).not.toBe(plain)
    expect(clipShape(clip('a', { spaceDb: -12 }))).not.toBe(plain)
  })

  it('differs when where it sits, its slice, its fades or its direction change', () => {
    const before = clipShape(clip('a'))
    for (const change of [
      { startSec: 2.5 },
      { durationSec: 4 },
      { offsetSec: 1 },
      { fadeInSec: 0.5 },
      { fadeOutSec: 0.5 },
      { loop: true },
      { loop: true, loopStartSec: 0, loopEndSec: 2 },
      { reversed: true },
      { muted: true },
      { sourceId: '8' },
      // Left to chance, it may sit this pass out: the scheduler is asked again.
      { chance: 0.5 },
    ] satisfies Partial<Clip>[]) {
      expect(clipShape(clip('a', change))).not.toBe(before)
    }
    // Every pass, said or unsaid, is the same shape.
    expect(clipShape(clip('a', { chance: 1 }))).toBe(before)
    expect(clipShape(clip('a', { chance: 0.25 }))).not.toBe(clipShape(clip('a', { chance: 0.5 })))
  })
})

describe('StrokeEdits', () => {
  it('starts knowing the strokes already there, and names none until something changes', () => {
    const document = documentWith([clip('a'), clip('b', { startSec: 12 })])
    const edits = new StrokeEdits(document.score)
    expect(edits.changed(document.score)).toEqual([])
  })

  it('names a new stroke, a moved one and a refaded one, once each, with its sound', () => {
    const document = documentWith([clip('a'), clip('b', { startSec: 12 })])
    const edits = new StrokeEdits(document.score)
    document.apply({
      type: 'batch',
      ops: [
        { type: 'clip.add', track: 'brush-7', clip: clip('c', { startSec: 20 }) },
        { type: 'clip.move', track: 'brush-7', id: 'a', startSec: 4 },
        { type: 'clip.update', track: 'brush-7', id: 'b', patch: { fadeOutSec: 2 } },
      ],
    })
    expect(edits.changed(document.score)).toEqual([
      { clipId: 'a', sampleId: 7 },
      { clipId: 'b', sampleId: 7 },
      { clipId: 'c', sampleId: 7 },
    ])
    expect(edits.changed(document.score)).toEqual([])
  })

  it('leaves alone a stroke that only changed level or place, and forgets one that left', () => {
    const document = documentWith([clip('a', { pan: 0 }), clip('b', { startSec: 12 })])
    const edits = new StrokeEdits(document.score)
    document.apply({
      type: 'batch',
      ops: [
        { type: 'clip.update', track: 'brush-7', id: 'a', patch: { gainDb: -9, pan: -0.4 } },
        { type: 'clip.remove', track: 'brush-7', id: 'b' },
      ],
    })
    expect(ids(document.score, edits)).toEqual([])
    // Undone, it is back on the field and has to be entered again.
    document.undo()
    expect(ids(document.score, edits)).toEqual(['b'])
  })

  it('names a stroke that was given a place it had none of (Depth raised from 0)', () => {
    const document = documentWith([clip('a'), clip('b', { startSec: 12, pan: 0 })])
    const edits = new StrokeEdits(document.score)
    document.apply({
      type: 'batch',
      ops: [
        { type: 'clip.update', track: 'brush-7', id: 'a', patch: { pan: 0.2, spaceDb: -9 } },
        { type: 'clip.update', track: 'brush-7', id: 'b', patch: { pan: 0.2, spaceDb: -9 } },
      ],
    })
    expect(ids(document.score, edits)).toEqual(['a'])
  })
})
