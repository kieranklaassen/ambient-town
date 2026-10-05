import { describe, expect, it } from 'vitest'

import { MASTER_OWNER, type ScoreDevice } from '@kieranklaassen/live-mix'

import { INPUT_TRACK, SYNTH_TRACK, soundStripOwner } from '@/audio/arrangement-score'

import { Arrangement } from './arrangement'
import { listenNote } from './listen-note'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const RAIN = 7
const PIANO = 8
const WIND = 9

const NAMES: Record<number, string> = { [RAIN]: 'Rain', [PIANO]: 'Piano', [WIND]: 'Wind' }

function stroke(sampleId: number, id: string, startSec: number): SampleRegion {
  return {
    ...createSampleRegion({
      sampleId,
      name: NAMES[sampleId],
      url: `/${sampleId}.wav`,
      startSec,
      sourceDurationSec: 10,
    }),
    id,
    durationSec: 4,
  }
}

/** Rain and Piano with a stroke each, and Wind with a track and no stroke. */
function piece(): Arrangement {
  const arrangement = new Arrangement()
  for (const sampleId of [RAIN, PIANO, WIND]) {
    arrangement.ensureSound({ sampleId, name: NAMES[sampleId], url: `/${sampleId}.wav`, colour: 1 })
  }
  arrangement.commit([stroke(RAIN, 'r1', 1), stroke(PIANO, 'p1', 3)], 'Paint')
  return arrangement
}

let made = 0

function effect(arrangement: Arrangement, owner: string, device: Partial<ScoreDevice> & { deviceId: string }) {
  made += 1
  arrangement.document.apply({
    type: 'device.add',
    owner,
    device: { id: `${device.deviceId}-test-${made}`, params: {}, bypass: false, ...device },
  })
  arrangement.document.endGesture()
}

const tamer = (listen: number, extra: Partial<ScoreDevice> = {}) => ({
  deviceId: 'tamer',
  params: { depth: 0.5, listen },
  ...extra,
})

const REMEDY = 'For the sound itself, turn Listen off and export again.'
const said = (where: string) =>
  `Listen is on in the Tamer on ${where}: this export holds only what the Tamer takes away there. ${REMEDY}`

describe('listenNote', () => {
  it('says nothing of a piece with no Tamer, or with one whose Listen is off or never set', () => {
    const arrangement = piece()
    expect(listenNote(arrangement.score)).toBeNull()
    effect(arrangement, MASTER_OWNER, tamer(0))
    effect(arrangement, soundStripOwner(arrangement.score, RAIN), { deviceId: 'tamer' })
    expect(listenNote(arrangement.score)).toBeNull()
  })

  it('names the Master, and a sound by the name the piece has it by', () => {
    const master = piece()
    effect(master, MASTER_OWNER, tamer(1))
    expect(listenNote(master.score)).toBe(said('the Master'))

    const sound = piece()
    effect(sound, soundStripOwner(sound.score, RAIN), tamer(1))
    expect(listenNote(sound.score)).toBe(said('“Rain”'))
  })

  it('says every place once, in one line', () => {
    const arrangement = piece()
    effect(arrangement, soundStripOwner(arrangement.score, RAIN), tamer(1))
    effect(arrangement, soundStripOwner(arrangement.score, RAIN), tamer(1))
    effect(arrangement, MASTER_OWNER, tamer(1))
    expect(listenNote(arrangement.score)).toBe(said('“Rain” and the Master'))
    effect(arrangement, soundStripOwner(arrangement.score, PIANO), tamer(1))
    expect(listenNote(arrangement.score)).toBe(said('“Rain”, “Piano” and the Master'))
  })

  it('leaves out a bypassed Tamer, and another effect that happens to have a listen value', () => {
    const arrangement = piece()
    effect(arrangement, MASTER_OWNER, tamer(1, { bypass: true }))
    effect(arrangement, MASTER_OWNER, { deviceId: 'reverb', params: { listen: 1 } })
    expect(listenNote(arrangement.score)).toBeNull()
  })

  it('leaves out a sound no stroke plays through', () => {
    const arrangement = piece()
    effect(arrangement, soundStripOwner(arrangement.score, WIND), tamer(1))
    expect(listenNote(arrangement.score)).toBeNull()
  })

  it('names every sound of a merged channel that has strokes', () => {
    const arrangement = piece()
    expect(arrangement.mergeChannel(RAIN, PIANO)).toBe(true)
    expect(arrangement.mergeChannel(WIND, PIANO)).toBe(true)
    effect(arrangement, soundStripOwner(arrangement.score, RAIN), tamer(1))
    expect(soundStripOwner(arrangement.score, RAIN)).toBe(soundStripOwner(arrangement.score, PIANO))
    expect(listenNote(arrangement.score)).toBe(said('“Rain” and “Piano”'))
  })

  it('names the keys only when something plays them into the file, and never the mic', () => {
    const arrangement = piece()
    expect(arrangement.score.tracks.map((track) => track.id)).toEqual(
      expect.arrayContaining([SYNTH_TRACK, INPUT_TRACK]),
    )
    effect(arrangement, SYNTH_TRACK, tamer(1))
    effect(arrangement, INPUT_TRACK, tamer(1))
    expect(listenNote(arrangement.score)).toBeNull()
    expect(listenNote(arrangement.score, { keysInFile: false })).toBeNull()
    expect(listenNote(arrangement.score, { keysInFile: true })).toBe(said('Keys'))
  })
})
