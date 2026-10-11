// A piece saved with its Depth at 0, before a pan took one channel as it
// takes two, listens for its sounds as the arrangement takes it in
// (`audio/one-channel.ts`): a sound in one channel has its fader turned down
// when its audio arrives, once, outside the history, and never on a station
// that follows another.

import { afterEach, describe, expect, it } from 'vitest'

import { parseScore, serializeScore, type Score } from '@kieranklaassen/live-mix'

import { DEPTH_META, ONE_CHANNEL_META, brushTrackName } from '@/audio/arrangement-score'
import { unheardSounds, withPanOfToday } from '@/audio/one-channel'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement, depthAmountOf } from './arrangement'
import { renumberSounds } from './saved-sessions'
import { createSampleRegion, type SampleRegion } from './timeline-model'

function stroke(sampleId: number, id: string, more: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId, name: `Sound ${sampleId}`, url: `/${sampleId}.wav`, startSec: 3, sourceDurationSec: 10 }),
    id,
    durationSec: 4,
    ...more,
  }
}

/** A piece with strokes of two sounds, as a build from before saved it at this Depth: nothing said of the pan. */
function earlierPiece(depth: number): Score {
  const made = new Arrangement()
  made.commit([stroke(7, 'a'), stroke(8, 'b', { startSec: 12, row: 9 })], 'Paint')
  made.setDepth(depth)
  const score = parseScore(made.serialize())
  const { [ONE_CHANNEL_META]: _said, ...meta } = score.meta ?? {}
  return parseScore(serializeScore({ ...score, meta }))
}

const level = (arrangement: Arrangement, sampleId: number) => arrangement.soundLevel(sampleId)
const said = (arrangement: Arrangement) => arrangement.score.meta?.[ONE_CHANNEL_META]

afterEach(() => {
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('a piece saved with its Depth at 0, from before a pan took one channel as it takes two', () => {
  it('listens for its sounds as the page opens on it, and turns down the one that has one channel', () => {
    const arrangement = new Arrangement(earlierPiece(0))
    expect(said(arrangement)).toEqual({ pan: 2, unheard: ['brush-7', 'brush-8'] })
    expect(level(arrangement, 7)).toBe(1)

    arrangement.heard(7, 1)
    expect(level(arrangement, 7)).toBe(0.707107)
    expect(said(arrangement)).toEqual({ pan: 2, unheard: ['brush-8'] })
    arrangement.heard(8, 2)
    expect(level(arrangement, 8)).toBe(1)
    expect(said(arrangement)).toEqual({ pan: 2 })

    // Nothing to undo, and nothing the second time its audio arrives (the page was switched off and on).
    expect(arrangement.snapshot.canUndo).toBe(false)
    arrangement.heard(7, 1)
    expect(level(arrangement, 7)).toBe(0.707107)
  })

  it('is carried at once for a sound whose audio the page has already', () => {
    const arrangement = new Arrangement()
    arrangement.listenWith((sampleId) => (sampleId === 7 ? 1 : undefined))
    arrangement.replace(earlierPiece(0))
    expect(level(arrangement, 7)).toBe(0.707107)
    expect(said(arrangement)).toEqual({ pan: 2, unheard: ['brush-8'] })
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('is asked about again when the page starts to listen', () => {
    const arrangement = new Arrangement(earlierPiece(0))
    arrangement.listenWith((sampleId) => (sampleId === 8 ? 1 : 2))
    expect(level(arrangement, 7)).toBe(1)
    expect(level(arrangement, 8)).toBe(0.707107)
    expect(said(arrangement)).toEqual({ pan: 2 })
  })

  it('is not carried again when it is saved and opened, before or after its sounds were heard', () => {
    const first = new Arrangement(earlierPiece(0))
    first.heard(7, 1)
    const again = new Arrangement(parseScore(first.serialize()))
    expect(said(again)).toEqual({ pan: 2, unheard: ['brush-8'] })
    again.heard(7, 1)
    expect(level(again, 7)).toBe(0.707107)
    again.heard(8, 1)
    expect(level(again, 8)).toBe(0.707107)
    const last = new Arrangement(parseScore(again.serialize()))
    last.heard(7, 1)
    last.heard(8, 1)
    expect([level(last, 7), level(last, 8)]).toEqual([0.707107, 0.707107])
  })

  it('keeps a sound turned down when the Depth is turned up afterwards: it is carried as it was saved', () => {
    const arrangement = new Arrangement(earlierPiece(0))
    arrangement.heard(7, 1)
    arrangement.setDepth(1)
    expect(level(arrangement, 7)).toBe(0.707107)
    arrangement.undo()
    expect(level(arrangement, 7)).toBe(0.707107)
  })

  it('is left as the main station holds it: that station listens for its sounds', () => {
    const piece = earlierPiece(0)
    const remote = new Arrangement()
    remote.listenWith(() => 1)
    remote.follow({ edited: () => {} } as unknown as Parameters<Arrangement['follow']>[0])
    remote.adopt(withPanOfToday(piece))
    remote.heard(7, 1)
    expect(level(remote, 7)).toBe(1)
    expect(unheardSounds(remote.score)).toEqual([7, 8])
  })
})

describe('a piece saved before its sounds were heard, opened where they have other numbers', () => {
  it('goes on listening for each under the number it has there', () => {
    // Saved by this build with both sounds still to hear: the engine did not start, or a file was not there.
    const saved = parseScore(new Arrangement(earlierPiece(0)).serialize())
    expect(saved.meta?.[ONE_CHANNEL_META]).toEqual({ pan: 2, unheard: ['brush-7', 'brush-8'] })
    // Another browser, a session file, the player: 7 is 21 there, and 8 is what 7 was.
    const moved = parseScore(
      renumberSounds(
        saved,
        new Map([
          [7, 21],
          [8, 7],
        ]),
      ),
    )
    const arrangement = new Arrangement(moved)
    expect(said(arrangement)).toEqual({ pan: 2, unheard: ['brush-21', 'brush-7'] })

    // What was sound 8 has two channels, and is sound 7 here: it is not the one turned down.
    arrangement.heard(7, 2)
    expect(level(arrangement, 7)).toBe(1)
    arrangement.heard(21, 1)
    expect(level(arrangement, 21)).toBe(0.707107)
    expect(said(arrangement)).toEqual({ pan: 2 })
  })
})

describe('a piece from before with its Depth above 0', () => {
  it('only says which pan it is written for: every stroke has a place, and nothing of it moved', () => {
    for (const depth of [1, 0.5]) {
      const arrangement = new Arrangement(earlierPiece(depth))
      expect(said(arrangement)).toEqual({ pan: 2 })
      arrangement.heard(7, 1)
      expect(level(arrangement, 7)).toBe(1)
    }
  })
})

describe('a new piece', () => {
  it('says which pan it is written for, so a sound in one channel painted on it at Depth 0 is left where it is', () => {
    const arrangement = new Arrangement()
    expect(said(arrangement)).toEqual({ pan: 2 })
    arrangement.setDepth(0)
    arrangement.commit([stroke(7, 'a')], 'Paint')
    arrangement.heard(7, 1)
    expect(level(arrangement, 7)).toBe(1)
    const opened = new Arrangement(parseScore(arrangement.serialize()))
    opened.heard(7, 1)
    expect(level(opened, 7)).toBe(1)
  })
})

describe('the Depth a piece is read at', () => {
  it('is 0 for the carry exactly where it is 0 for the field', () => {
    for (const amount of [0, -1, 0.001, 0.5, 1, 2, Number.NaN, Number.NEGATIVE_INFINITY, '0', null]) {
      const piece = earlierPiece(1)
      const odd = { ...piece, meta: { ...piece.meta, [DEPTH_META]: { amount } } } as unknown as Score
      const flat = depthAmountOf(odd) === 0
      // A stroke with no place, as a piece at Depth 0 holds it.
      const track = odd.tracks.find((candidate) => candidate.id === brushTrackName(7))
      if (track?.kind === 'audio') track.clips = track.clips.map(({ pan: _pan, ...clip }) => clip)
      expect(unheardSounds(withPanOfToday(odd)).includes(7)).toBe(flat)
    }
  })
})
