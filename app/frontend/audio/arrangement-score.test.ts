import { describe, expect, it } from 'vitest'

import { ScoreDocument, createScore, devices, validateScore } from '@kieranklaassen/live-mix'

import {
  CLIPS_GROUP,
  LOOP_LENGTH_SEC,
  brushLaneId,
  brushSampleId,
  brushTrackName,
  brushTracksOf,
  brushTrimId,
  createArrangementScore,
  isArrangementScore,
  isRenderable,
  repairOps,
  soundMeta,
  soundOps,
} from './arrangement-score'

function withSound(sampleId: number, name = 'Rain') {
  const document = new ScoreDocument(createArrangementScore())
  for (const op of soundOps(document.score, { sampleId, name, url: '/rain.wav', colour: 2 })) {
    document.apply(op)
  }
  return document
}

describe('arrangement score', () => {
  it('starts as a valid score with the clips group and the loop', () => {
    const score = createArrangementScore()
    expect(validateScore(score)).toEqual([])
    expect(score.groups.map((group) => group.id)).toEqual([CLIPS_GROUP])
    expect(score.transport.loop).toEqual({ enabled: true, lengthSec: LOOP_LENGTH_SEC })
    expect(isArrangementScore(score)).toBe(true)
    expect(isArrangementScore(createScore())).toBe(false)
  })

  it('names a sound’s parts after its sample, negative ids included', () => {
    expect(brushTrackName(7)).toBe('brush-7')
    expect(brushTrimId(7)).toBe('brush-7-trim')
    expect(brushLaneId(-3)).toBe('brush--3-level')
    expect(brushSampleId('brush-7')).toBe(7)
    expect(brushSampleId('brush--3')).toBe(-3)
    expect(brushSampleId('brush-7-trim')).toBeNull()
    expect(brushSampleId('synth')).toBeNull()
  })

  it('gives a sound a source, a track into the clips group with a trim, and a lane on the trim', () => {
    const { score } = withSound(7)
    expect(validateScore(score, { devices })).toEqual([])
    expect(score.sources).toEqual([{ id: '7', url: '/rain.wav', meta: { colour: 2, name: 'Rain' } }])
    expect(soundMeta(score.sources[0])).toEqual({ name: 'Rain', colour: 2, local: undefined })
    const [{ sampleId, track }] = brushTracksOf(score)
    expect(sampleId).toBe(7)
    expect(track.destination).toEqual({ kind: 'group', id: CLIPS_GROUP })
    expect(track.lookaheadSec).toBe(0.2)
    expect(track.strip.inserts).toEqual([
      { id: 'brush-7-trim', deviceId: 'utility', params: {}, bypass: false },
    ])
    expect(score.lanes).toEqual([
      {
        id: 'brush-7-level',
        target: { kind: 'device', device: 'brush-7-trim', param: 'gainDb' },
        defaultValue: 0,
        breakpoints: [],
      },
    ])
    expect(soundOps(score, { sampleId: 7, name: 'Rain' })).toEqual([])
  })

  it('marks a local file and keeps no address for it', () => {
    const document = new ScoreDocument(createArrangementScore())
    for (const op of soundOps(document.score, { sampleId: -1, name: 'kick.wav', url: 'blob:x' })) {
      document.apply(op)
    }
    expect(document.score.sources).toEqual([{ id: '-1', meta: { local: true, name: 'kick.wav' } }])
  })

  it('repairs what the registry no longer has, and leaves a sound document alone', () => {
    const document = withSound(7)
    expect(repairOps(document.score, devices)).toEqual([])
    expect(isRenderable(document.score, devices)).toBe(true)

    document.apply({
      type: 'device.add',
      owner: 'brush-7',
      device: { id: 'gone', deviceId: 'no-such-device', params: {}, bypass: false },
    })
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'trim', deviceId: 'utility', preset: 'No Such Preset', params: { pan: 0.5, old: 1 }, bypass: false },
    })
    expect(isRenderable(document.score, devices)).toBe(false)
    for (const op of repairOps(document.score, devices)) document.apply(op)
    expect(isRenderable(document.score, devices)).toBe(true)
    expect(document.score.tracks[0].strip.inserts.map((device) => device.id)).toEqual(['brush-7-trim'])
    expect(document.score.master.inserts).toEqual([
      { id: 'trim', deviceId: 'utility', params: { pan: 0.5 }, bypass: false },
    ])
  })
})
