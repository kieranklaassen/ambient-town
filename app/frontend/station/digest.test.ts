import { afterEach, describe, expect, it, vi } from 'vitest'

import { normaliseScore, parseScore, serializeScore, type Score, type ScoreAudioTrack } from '@kieranklaassen/live-mix'

import { masterLimiterOf } from '@/audio/arrangement-score'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { pieceDigest, pieceForLine } from './digest'

function stroke(id: string, startSec: number): SampleRegion {
  return { ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec, sourceDurationSec: 10 }), id }
}

// The library as it is, with the one function the digest starts from open to being told what to give back.
vi.mock(import('@kieranklaassen/live-mix'), async (original) => {
  const actual = await original()
  return { ...actual, normaliseScore: vi.fn(actual.normaliseScore) }
})

/** A piece with two strokes that start together, and a plug-in on the Master that holds something of its own. */
function piece(): Arrangement {
  const arrangement = new Arrangement()
  arrangement.commit([stroke('a', 4), stroke('B', 4), stroke('c', 9)], 'Paint')
  return arrangement
}

/** The same score with the keys of every object in the opposite order. */
function keysReversed<T>(value: T): T {
  if (Array.isArray(value)) return value.map(keysReversed) as T
  if (typeof value !== 'object' || value === null) return value
  return Object.fromEntries(
    Object.entries(value)
      .reverse()
      .map(([key, inner]) => [key, keysReversed(inner)]),
  ) as T
}

function brushTrack(score: Score): ScoreAudioTrack {
  const track = score.tracks.find((candidate) => candidate.id === 'brush-7')
  if (!track || track.kind !== 'audio') throw new Error('no brush track')
  return track
}

afterEach(() => {
  vi.restoreAllMocks()
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('the digest of a piece', () => {
  it('is the same for the same piece however its objects were put together', () => {
    const { score } = piece()
    const digest = pieceDigest(score)
    expect(digest).toMatch(/^[0-9a-z]{1,11}$/)
    expect(pieceDigest(parseScore(serializeScore(score)))).toBe(digest)
    expect(pieceDigest(keysReversed(score))).toBe(digest)

    // Nor does it lean on the order the library writes a piece's fields in, which another build's may not share.
    const normal = normaliseScore(score)
    vi.mocked(normaliseScore).mockReturnValueOnce(keysReversed(normal))
    expect(pieceDigest(score)).toBe(digest)
  })

  it('is another once anything of the piece is another', () => {
    const arrangement = piece()
    const digest = pieceDigest(arrangement.score)
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'c' ? { ...item, startSec: 9.5 } : item)),
      'Move',
    )
    expect(pieceDigest(arrangement.score)).not.toBe(digest)
  })

  it('leaves out what a plug-in holds besides its knobs', () => {
    const arrangement = piece()
    const digest = pieceDigest(arrangement.score)
    arrangement.document.apply({ type: 'device.setState', device: 'ambient-limiter-1', state: 'AAAA' }, { history: false })
    expect(masterLimiterOf(arrangement.score)?.state).toBe('AAAA')
    expect(pieceDigest(arrangement.score)).toBe(digest)
    // A knob of the same plug-in is in it.
    arrangement.document.apply({ type: 'device.setParam', device: 'ambient-limiter-1', param: 'ceiling', value: -3 })
    expect(pieceDigest(arrangement.score)).not.toBe(digest)
  })

  it('is the same where a language puts the ids of strokes that start together in another order', () => {
    const { score } = piece()
    const track = brushTrack(score)
    expect(track.clips.filter((clip) => clip.startSec === 4).map((clip) => clip.id).sort()).toEqual(['B', 'a'])
    const digest = pieceDigest(score)

    // A station whose language puts capitals first, and the clips as it holds and serializes them.
    vi.spyOn(String.prototype, 'localeCompare').mockImplementation(function (this: string, other: string) {
      return this < other ? -1 : this > other ? 1 : 0
    })
    const elsewhere: Score = {
      ...score,
      tracks: score.tracks.map((candidate) => (candidate === track ? { ...track, clips: [...track.clips].reverse() } : candidate)),
    }
    expect(pieceDigest(score)).toBe(digest)
    expect(pieceDigest(elsewhere)).toBe(digest)
  })
})

describe('the piece as it goes on the line', () => {
  it('is the piece without what its plug-ins hold, and opens as a piece', () => {
    const arrangement = piece()
    arrangement.document.apply({ type: 'device.setState', device: 'ambient-limiter-1', state: 'AAAA' }, { history: false })
    const sent = JSON.parse(JSON.stringify(pieceForLine(arrangement.score))) as Score
    // The limiter as the piece has it, whatever a new piece's is set to, less what the plug-in holds.
    const at = arrangement.score.master.inserts.findIndex((insert) => insert.id === 'ambient-limiter-1')
    const { state: held, ...limiter } = arrangement.score.master.inserts[at]
    expect(held).toBe('AAAA')
    expect(limiter).toMatchObject({ id: 'ambient-limiter-1', deviceId: 'ambient-limiter', bypass: false })
    expect(sent.master.inserts[at]).toEqual(JSON.parse(JSON.stringify(limiter)))
    const opened = parseScore(sent)
    expect(pieceDigest(opened)).toBe(pieceDigest(arrangement.score))
    expect(brushTrack(opened).clips.map((clip) => clip.id).sort()).toEqual(['B', 'a', 'c'])
  })
})
