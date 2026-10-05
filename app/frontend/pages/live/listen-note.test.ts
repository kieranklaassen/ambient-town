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

function stroke(sampleId: number, id: string, startSec: number, extra: Partial<SampleRegion> = {}): SampleRegion {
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
    ...extra,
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

function mix(arrangement: Arrangement, owner: string, to: { mute?: boolean; solo?: boolean }) {
  const { document } = arrangement
  if (to.mute !== undefined) document.apply({ type: 'strip.mute', owner, mute: to.mute })
  if (to.solo !== undefined) document.apply({ type: 'strip.solo', owner, solo: to.solo })
  document.endGesture()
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

  it('leaves out a sound whose strokes are all muted', () => {
    const arrangement = new Arrangement()
    for (const sampleId of [RAIN, PIANO]) {
      arrangement.ensureSound({ sampleId, name: NAMES[sampleId], url: `/${sampleId}.wav`, colour: 1 })
    }
    arrangement.commit(
      [stroke(RAIN, 'r1', 1, { muted: true }), stroke(PIANO, 'p1', 3, { muted: true }), stroke(PIANO, 'p2', 9)],
      'Paint',
    )
    effect(arrangement, soundStripOwner(arrangement.score, RAIN), tamer(1))
    expect(listenNote(arrangement.score)).toBeNull()
    // One stroke that plays is enough.
    effect(arrangement, soundStripOwner(arrangement.score, PIANO), tamer(1))
    expect(listenNote(arrangement.score)).toBe(said('“Piano”'))
  })

  it('leaves out a muted channel, and still names the Master', () => {
    const arrangement = piece()
    const rain = soundStripOwner(arrangement.score, RAIN)
    effect(arrangement, rain, tamer(1))
    mix(arrangement, rain, { mute: true })
    expect(listenNote(arrangement.score)).toBeNull()
    effect(arrangement, MASTER_OWNER, tamer(1))
    expect(listenNote(arrangement.score)).toBe(said('the Master'))
    mix(arrangement, rain, { mute: false })
    expect(listenNote(arrangement.score)).toBe(said('“Rain” and the Master'))
  })

  it('leaves out a channel that another channel’s solo silences', () => {
    const arrangement = piece()
    const rain = soundStripOwner(arrangement.score, RAIN)
    const piano = soundStripOwner(arrangement.score, PIANO)
    effect(arrangement, rain, tamer(1))
    mix(arrangement, piano, { solo: true })
    expect(listenNote(arrangement.score)).toBeNull()
    // Soloed beside it, Rain is in the file again; a mute still wins over its solo.
    mix(arrangement, rain, { solo: true })
    expect(listenNote(arrangement.score)).toBe(said('“Rain”'))
    mix(arrangement, rain, { mute: true })
    expect(listenNote(arrangement.score)).toBeNull()
  })

  it('follows a solo through a merged channel: the bus, and one sound of it', () => {
    const arrangement = piece()
    arrangement.commit([...arrangement.strokes, stroke(WIND, 'w1', 5)], 'Paint')
    expect(arrangement.mergeChannel(RAIN, PIANO)).toBe(true)
    const bus = soundStripOwner(arrangement.score, PIANO)
    const wind = soundStripOwner(arrangement.score, WIND)
    effect(arrangement, bus, tamer(1))
    effect(arrangement, wind, tamer(1))
    // In the order the document has the strips: the tracks, then the buses.
    expect(listenNote(arrangement.score)).toBe(said('“Wind”, “Rain” and “Piano”'))

    // The merged channel soloed: both its sounds play through it, and Wind is silenced.
    mix(arrangement, bus, { solo: true })
    expect(listenNote(arrangement.score)).toBe(said('“Rain” and “Piano”'))
    // Wind soloed instead: nothing of the merged channel is in the file.
    mix(arrangement, bus, { solo: false })
    mix(arrangement, wind, { solo: true })
    expect(listenNote(arrangement.score)).toBe(said('“Wind”'))
    // One sound's own track soloed: its bus passes it through, the other sound of the bus is silent.
    mix(arrangement, wind, { solo: false })
    mix(arrangement, 'brush-7', { solo: true })
    expect(listenNote(arrangement.score)).toBe(said('“Rain”'))
    // The bus muted: neither sound is in the file, whatever is soloed under it.
    mix(arrangement, bus, { mute: true })
    expect(listenNote(arrangement.score)).toBeNull()
  })

  it('counts a solo on the mic or the keys only where the render carries that strip', () => {
    const arrangement = piece()
    effect(arrangement, soundStripOwner(arrangement.score, RAIN), tamer(1))
    effect(arrangement, SYNTH_TRACK, tamer(1))
    // The mic is never in a render, and the keys only with notes: their solos silence nothing there.
    mix(arrangement, INPUT_TRACK, { solo: true })
    mix(arrangement, SYNTH_TRACK, { solo: true })
    expect(listenNote(arrangement.score)).toBe(said('“Rain”'))
    // With notes in the file the keys' strip is there, soloed: the sounds are silenced.
    expect(listenNote(arrangement.score, { keysInFile: true })).toBe(said('Keys'))
    // And muted keys are in no file.
    mix(arrangement, SYNTH_TRACK, { solo: false, mute: true })
    expect(listenNote(arrangement.score, { keysInFile: true })).toBe(said('“Rain”'))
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
