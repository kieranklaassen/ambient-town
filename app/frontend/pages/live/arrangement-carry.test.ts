// A piece saved before a device changed what its numbers mean is carried
// over as the arrangement takes it in (`audio/device-versions.ts`): once,
// outside the history, and never for a piece another station holds.

import { afterEach, describe, expect, it } from 'vitest'

import {
  MASTER_OWNER,
  apply as applyOperation,
  parseScore,
  serializeScore,
  type Score,
  type ScoreDevice,
} from '@kieranklaassen/live-mix'

import { DEVICE_VERSIONS_META } from '@/audio/device-versions'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement } from './arrangement'

const COMPRESSOR: ScoreDevice = {
  id: 'compressor-1',
  deviceId: 'compressor',
  params: { threshold: -30, makeupDb: 6 },
  bypass: false,
}
const CUT: ScoreDevice = { id: 'filter-1', deviceId: 'filter', preset: 'Low-pass gentle', params: {}, bypass: true }

/** A piece as a build from before saved it: a compressor and a low-pass on the master, and nothing said of versions. */
function earlierPiece(): Score {
  let score = new Arrangement().score
  for (const [index, device] of [COMPRESSOR, CUT].entries()) {
    score = applyOperation(score, { type: 'device.add', owner: MASTER_OWNER, device, index })
  }
  const { [DEVICE_VERSIONS_META]: _versions, ...meta } = score.meta ?? {}
  return parseScore(serializeScore({ ...score, meta }))
}

const device = (score: Score, id: string) => score.master.inserts.find((insert) => insert.id === id)

afterEach(() => {
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('a piece from before the compressor and the filter changed what their numbers mean', () => {
  it('is carried over as the page opens on it, with nothing to undo', () => {
    const arrangement = new Arrangement(earlierPiece())
    // 6 dB and the 6.55 the node added under a threshold of -30 dB.
    expect(device(arrangement.score, 'compressor-1')?.params).toEqual({ threshold: -30, makeupDb: 12.55 })
    // Switched off or not: the numbers are what it plays on when it is switched on.
    expect(device(arrangement.score, 'filter-1')).toEqual({ ...CUT, params: { q: 1.0593 } })
    expect(arrangement.score.meta?.[DEVICE_VERSIONS_META]).toEqual({ compressor: 2, filter: 2 })
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('is carried over when it is opened over another, and not again when it is saved and opened', () => {
    const arrangement = new Arrangement()
    arrangement.replace(earlierPiece())
    expect(device(arrangement.score, 'compressor-1')?.params.makeupDb).toBe(12.55)
    const saved = arrangement.serialize()
    const again = new Arrangement(parseScore(saved))
    expect(device(again.score, 'compressor-1')?.params.makeupDb).toBe(12.55)
    expect(device(again.score, 'filter-1')?.params.q).toBe(1.0593)
    again.replace(parseScore(saved))
    expect(device(again.score, 'compressor-1')?.params.makeupDb).toBe(12.55)
  })

  it('is left as the main station holds it: that station has carried it, or plays it as it is', () => {
    const piece = earlierPiece()
    const remote = new Arrangement()
    remote.adopt(piece)
    expect(device(remote.score, 'compressor-1')).toEqual(COMPRESSOR)
    expect(remote.score.meta?.[DEVICE_VERSIONS_META]).toBeUndefined()
  })
})

describe('a new piece', () => {
  it('says it is written for the devices of today, so a compressor put on it is never carried', () => {
    const arrangement = new Arrangement()
    expect(arrangement.score.meta?.[DEVICE_VERSIONS_META]).toEqual({ compressor: 2, filter: 2 })
    const score = applyOperation(arrangement.score, { type: 'device.add', owner: MASTER_OWNER, device: COMPRESSOR, index: 0 })
    const opened = new Arrangement(parseScore(serializeScore(score)))
    expect(device(opened.score, 'compressor-1')).toEqual(COMPRESSOR)
  })
})
