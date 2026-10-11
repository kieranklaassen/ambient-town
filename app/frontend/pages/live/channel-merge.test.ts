import { describe, expect, it } from 'vitest'

import {
  allDevices,
  parseScore,
  validateScore,
  type Score,
  type ScoreAudioTrack,
  type ScoreDevice,
  type ScoreGroup,
} from '@kieranklaassen/live-mix'

import {
  KEPT_META,
  channelGroupOf,
  channelOf,
  inTheMix,
  keptFor,
  keptParamsOf,
  mergedInto,
  soundStrip,
  soundStripOwner,
  upgradeOps,
} from '@/audio/arrangement-score'

import { memoryStorage } from '@/agent/testing'
import { createLiveControlSurface, followMovedDevices, movedDevices } from '@/audio/live-controls'

import { Arrangement, soundsOf } from './arrangement'
import { afterPluginState, channelChoice, channelEffects, hostsPlugin, mergeOps, splitOps } from './channel-merge'
import { layerFadeOps } from './layer-fade'
import { renumberSounds } from './saved-sessions'
import { createSampleRegion, type SampleRegion } from './timeline-model'
import { channelCommands } from './use-palette-commands'

const RAIN = 7
const PIANO = 8
const WIND = 9

const NAMES: Record<number, string> = { [RAIN]: 'Rain', [PIANO]: 'Piano', [WIND]: 'Wind' }

function stroke(sampleId: number, id: string, startSec = 2, extra: Partial<SampleRegion> = {}): SampleRegion {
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

function track(score: Score, sampleId: number): ScoreAudioTrack {
  const found = score.tracks.find((candidate) => candidate.id === `brush-${sampleId}`)
  if (!found || found.kind !== 'audio') throw new Error(`no brush track for ${sampleId}`)
  return found
}

function bus(score: Score, sampleId: number): ScoreGroup {
  const found = score.groups.find((candidate) => candidate.id === `channel-${sampleId}`)
  if (!found) throw new Error(`no bus for ${sampleId}`)
  return found
}

const buses = (score: Score) => score.groups.map((group) => group.id).filter((id) => id.startsWith('channel-'))
const clipIds = (score: Score, sampleId: number) => track(score, sampleId).clips.map((clip) => clip.id)
const effectsOf = (score: Score, sampleId: number) => channelEffects(score, sampleId).map((device) => device.deviceId)
/** What is on a sound's own track besides its level trim. */
const onTrack = (score: Score, sampleId: number) =>
  track(score, sampleId).strip.inserts.slice(1).map((device) => device.deviceId)
const feeds = (score: Score, sampleId: number) => {
  const { destination } = track(score, sampleId)
  return destination.kind === 'group' ? destination.id : 'master'
}
const setting = ({ level, pan, mute, solo }: { level: number; pan: number; mute: boolean; solo: boolean }) => ({
  level,
  pan,
  mute,
  solo,
})
const NOTHING_SET = { level: 1, pan: 0, mute: false, solo: false }

function effect(
  arrangement: Arrangement,
  owner: string,
  device: Partial<ScoreDevice> & { id: string; deviceId: string },
) {
  arrangement.document.apply({
    type: 'device.add',
    owner,
    device: { params: {}, bypass: false, ...device },
  })
  arrangement.document.endGesture()
}

function mix(
  arrangement: Arrangement,
  owner: string,
  to: Partial<{ level: number; pan: number; mute: boolean; solo: boolean }>,
) {
  const { document } = arrangement
  if (to.level !== undefined) document.apply({ type: 'strip.set', owner, param: 'level', value: to.level })
  if (to.pan !== undefined) document.apply({ type: 'strip.set', owner, param: 'pan', value: to.pan })
  if (to.mute !== undefined) document.apply({ type: 'strip.mute', owner, mute: to.mute })
  if (to.solo !== undefined) document.apply({ type: 'strip.solo', owner, solo: to.solo })
  document.endGesture()
}

/** Rain twice, Piano once and Wind once, each sound on a track of its own. */
function piece(): Arrangement {
  const arrangement = new Arrangement()
  for (const sampleId of [RAIN, PIANO, WIND]) {
    arrangement.ensureSound({ sampleId, name: NAMES[sampleId], url: `/${sampleId}.wav`, colour: 1 })
  }
  arrangement.commit(
    [stroke(RAIN, 'r1', 1), stroke(RAIN, 'r2', 9), stroke(PIANO, 'p1', 3), stroke(WIND, 'w1', 5)],
    'Paint',
  )
  return arrangement
}

describe('merging two channels', () => {
  it('routes the tracks of both into one bus, and leaves every stroke on its own sound’s track', () => {
    const arrangement = piece()
    const before = arrangement.score
    expect(arrangement.mergeChannel(RAIN, PIANO)).toBe(true)
    const { score } = arrangement
    expect(buses(score)).toEqual(['channel-8'])
    expect(bus(score, PIANO)).toMatchObject({ name: track(before, PIANO).name, destination: track(before, PIANO).destination })
    expect([feeds(score, RAIN), feeds(score, PIANO), feeds(score, WIND)]).toEqual(['channel-8', 'channel-8', 'clips'])
    expect(validateScore(score)).toEqual([])
    // Nothing a stroke plays by has changed: its track, its clip, its level curve.
    for (const sampleId of [RAIN, PIANO, WIND]) {
      expect(track(score, sampleId).clips).toEqual(track(before, sampleId).clips)
    }
    expect(score.lanes).toEqual(before.lanes)
    expect(arrangement.strokes.map((entry) => [entry.id, entry.sampleId, entry.name]).sort()).toEqual([
      ['p1', PIANO, 'Piano'],
      ['r1', RAIN, 'Rain'],
      ['r2', RAIN, 'Rain'],
      ['w1', WIND, 'Wind'],
    ])
    expect(arrangement.mergedInto(PIANO)).toEqual([RAIN])
    expect([channelOf(score, RAIN), channelOf(score, PIANO), channelOf(score, WIND)]).toEqual([PIANO, PIANO, WIND])
  })

  it('says of each sound which channel it plays through and what its strip carries', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    const sounds = Object.fromEntries(soundsOf(arrangement.score).map((sound) => [sound.sampleId, sound]))
    expect(sounds[RAIN]).toMatchObject({ strokes: 2, carries: 0, channel: PIANO })
    expect(sounds[PIANO]).toMatchObject({ strokes: 1, carries: 3, channel: PIANO })
    expect(sounds[WIND]).toMatchObject({ strokes: 1, carries: 1, channel: WIND })
    expect(soundsOf(arrangement.score).filter(inTheMix).map((sound) => sound.sampleId)).toEqual([PIANO, WIND])
    // The strip of either sound is the bus, with nothing pinned on it; a sound alone has its track and its trim.
    expect(soundStrip(arrangement.score, RAIN)).toEqual({ channel: PIANO, owner: 'channel-8', pinned: 0 })
    expect(soundStrip(arrangement.score, PIANO)).toEqual({ channel: PIANO, owner: 'channel-8', pinned: 0 })
    expect(soundStrip(arrangement.score, WIND)).toEqual({ channel: WIND, owner: 'brush-9', pinned: 1 })
  })

  it('is one step of undo, and one of redo', () => {
    const arrangement = piece()
    const before = arrangement.serialize()
    arrangement.mergeChannel(RAIN, PIANO)
    const merged = arrangement.serialize()
    expect(arrangement.undoLabel).toBe('Merge Rain into Piano')
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.serialize()).toBe(before)
    expect(buses(arrangement.score)).toEqual([])
    expect(arrangement.redo()).toBe(true)
    expect(arrangement.serialize()).toBe(merged)
  })

  it('keeps a stroke painted with either sound later on that sound’s own track', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    arrangement.commit([...arrangement.strokes, stroke(RAIN, 'r3', 14)], 'Paint stroke')
    expect(clipIds(arrangement.score, RAIN).sort()).toEqual(['r1', 'r2', 'r3'])
    expect(clipIds(arrangement.score, PIANO)).toEqual(['p1'])
    expect(soundsOf(arrangement.score).find((sound) => sound.sampleId === PIANO)?.carries).toBe(4)
    arrangement.commit(arrangement.strokes.filter((entry) => entry.id !== 'r1'), 'Delete stroke')
    expect(clipIds(arrangement.score, RAIN).sort()).toEqual(['r2', 'r3'])
    expect(feeds(arrangement.score, RAIN)).toBe('channel-8')
  })

  it('changes no sound’s timing or level curve: under a realign each keeps the length its lane comes round at', () => {
    const arrangement = new Arrangement()
    for (const sampleId of [RAIN, PIANO, WIND]) {
      arrangement.ensureSound({ sampleId, name: NAMES[sampleId], url: `/${sampleId}.wav`, colour: 1 })
    }
    arrangement.commit(
      [
        stroke(RAIN, 'r1', 1, {
          automation: [
            [0, 1],
            [1, 0.2],
          ],
        }),
        stroke(PIANO, 'p1', 3),
        stroke(WIND, 'w1', 5),
      ],
      'Paint',
    )
    arrangement.setRealign('1h')
    const before = arrangement.score
    const lengths = [RAIN, PIANO, WIND].map((sampleId) => track(before, sampleId).loopLengthSec)
    expect(new Set(lengths).size).toBe(3)
    expect(before.lanes.find((lane) => lane.id === 'brush-7-level')?.breakpoints.length).toBeGreaterThan(0)

    arrangement.mergeChannel(RAIN, PIANO)
    const { score } = arrangement
    expect([RAIN, PIANO, WIND].map((sampleId) => track(score, sampleId).loopLengthSec)).toEqual(lengths)
    // The curve drawn on the rain's stroke is on the rain's own trim, where the piano's stroke does not pass.
    expect(score.lanes).toEqual(before.lanes)
    expect(track(score, RAIN).clips).toEqual(track(before, RAIN).clips)
    expect(soundsOf(score).map((sound) => sound.laneSec)).toEqual(soundsOf(before).map((sound) => sound.laneSec))
    // And a realign set afterwards plans every sound still, merged or not.
    arrangement.setRealign('8h')
    expect(new Set(soundsOf(arrangement.score).map((sound) => sound.laneSec)).size).toBe(3)
  })

  it('does nothing for a sound without a track, or two sounds already in one channel', () => {
    const arrangement = piece()
    const before = arrangement.serialize()
    expect(arrangement.mergeChannel(RAIN, 99)).toBe(false)
    expect(arrangement.mergeChannel(99, RAIN)).toBe(false)
    expect(arrangement.mergeChannel(RAIN, RAIN)).toBe(false)
    expect(arrangement.serialize()).toBe(before)
    arrangement.mergeChannel(RAIN, PIANO)
    const merged = arrangement.serialize()
    expect(arrangement.mergeChannel(RAIN, PIANO)).toBe(false)
    expect(arrangement.mergeChannel(PIANO, RAIN)).toBe(false)
    expect(arrangement.serialize()).toBe(merged)
    expect(mergeOps(arrangement.score, RAIN, WIND, 'into')).toEqual([])
  })

  it('adds a third sound to a channel that has a bus already', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    mix(arrangement, 'channel-8', { level: 0.6 })
    arrangement.mergeChannel(WIND, PIANO)
    const { score } = arrangement
    expect(buses(score)).toEqual(['channel-8'])
    expect([RAIN, PIANO, WIND].map((sampleId) => feeds(score, sampleId))).toEqual(['channel-8', 'channel-8', 'channel-8'])
    expect(bus(score, PIANO).strip.level).toBe(0.6)
    expect(arrangement.mergedInto(PIANO)).toEqual([RAIN, WIND])
    expect(validateScore(score)).toEqual([])
  })

  it('takes along the sounds a channel already carries when it is merged on', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    arrangement.mergeChannel(PIANO, WIND)
    const { score } = arrangement
    // The piano's bus is gone: all three feed the wind's.
    expect(buses(score)).toEqual(['channel-9'])
    expect([RAIN, PIANO, WIND].map((sampleId) => feeds(score, sampleId))).toEqual(['channel-9', 'channel-9', 'channel-9'])
    expect(arrangement.mergedInto(WIND)).toEqual([RAIN, PIANO])
    expect(validateScore(score)).toEqual([])
    arrangement.undo()
    expect(buses(arrangement.score)).toEqual(['channel-8'])
    expect(arrangement.mergedInto(PIANO)).toEqual([RAIN])
  })

  it('merges by the channel a sound plays through: a merged sound carried on takes its channel with it', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    // The rain is named, and it is the piano's channel that goes into the wind's.
    expect(channelChoice(arrangement.score, RAIN, WIND)).toMatchObject({
      from: { sampleId: PIANO, name: 'Piano' },
      into: { sampleId: WIND, name: 'Wind' },
    })
    arrangement.mergeChannel(RAIN, WIND)
    expect(arrangement.undoLabel).toBe('Merge Piano into Wind')
    expect(arrangement.mergedInto(WIND)).toEqual([RAIN, PIANO])
    // And dropped onto a merged sound, a channel goes into the one that sound plays through.
    const other = piece()
    other.mergeChannel(RAIN, PIANO)
    other.mergeChannel(WIND, RAIN)
    expect(other.mergedInto(PIANO)).toEqual([RAIN, WIND])
  })
})

describe('the effects a merge keeps', () => {
  it('keeps the chain of the channel that stays when the other has none, on the bus both play through', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-8', { id: 'plate-1', deviceId: 'plate', params: { mix: 0.4 } })
    expect(channelChoice(arrangement.score, RAIN, PIANO)).toMatchObject({ keep: 'into', ask: false })
    arrangement.mergeChannel(RAIN, PIANO)
    const { score } = arrangement
    expect(effectsOf(score, PIANO)).toEqual(['plate'])
    expect(effectsOf(score, RAIN)).toEqual(['plate'])
    expect(bus(score, PIANO).strip.inserts).toMatchObject([{ deviceId: 'plate', params: { mix: 0.4 } }])
    // Off the piano's own track, where only the piano would pass it; the trims stay where they are.
    expect(onTrack(score, PIANO)).toEqual([])
    expect(track(score, PIANO).strip.inserts.map((device) => device.id)).toEqual(['brush-8-trim'])
    expect(track(score, RAIN).strip.inserts.map((device) => device.id)).toEqual(['brush-7-trim'])
    expect(allDevices(score).filter(({ device }) => device.deviceId === 'plate')).toHaveLength(1)
  })

  it('moves the chain of the channel that goes when only that one has effects', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-7', { id: 'plate-1', deviceId: 'plate', params: { mix: 0.4 } })
    effect(arrangement, 'brush-7', { id: 'echo-1', deviceId: 'echo', bypass: true, preset: 'Wide' })
    arrangement.document.apply({
      type: 'lane.add',
      lane: {
        id: 'plate-mix',
        target: { kind: 'device', device: 'plate-1', param: 'mix' },
        breakpoints: [{ timeSec: 0, value: 0.1 }],
      },
    })
    arrangement.document.endGesture()
    const before = arrangement.serialize()
    expect(channelChoice(arrangement.score, RAIN, PIANO)).toMatchObject({ keep: 'from', ask: false })

    arrangement.mergeChannel(RAIN, PIANO)
    const { score } = arrangement
    expect(onTrack(score, RAIN)).toEqual([])
    const moved = bus(score, PIANO).strip.inserts
    // In order, with what each was set to; under ids no strip had.
    expect(moved.map((device) => device.deviceId)).toEqual(['plate', 'echo'])
    expect(moved[0]).toMatchObject({ params: { mix: 0.4 }, bypass: false })
    expect(moved[1]).toMatchObject({ bypass: true, preset: 'Wide' })
    expect(moved.map((device) => device.id)).toEqual(['plate-2', 'echo-2'])
    // What was drawn for a device goes with it.
    expect(score.lanes.find((lane) => lane.id === 'plate-mix')).toMatchObject({
      target: { kind: 'device', device: 'plate-2', param: 'mix' },
      breakpoints: [{ timeSec: 0, value: 0.1 }],
    })
    expect(validateScore(score)).toEqual([])

    arrangement.undo()
    expect(arrangement.serialize()).toBe(before)
  })

  it('asks when both have effects, with the channel that stays as the answer marked, and takes the other chain off', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-7', { id: 'plate-1', deviceId: 'plate' })
    effect(arrangement, 'brush-8', { id: 'echo-1', deviceId: 'echo' })
    const before = arrangement.serialize()
    const choice = channelChoice(arrangement.score, RAIN, PIANO)
    expect(choice).toMatchObject({ keep: 'into', ask: true })
    expect(choice?.from.effects.map((device) => device.deviceId)).toEqual(['plate'])
    expect(choice?.into.effects.map((device) => device.deviceId)).toEqual(['echo'])
    const kinds = (score: Score) => allDevices(score).map(({ device }) => device.deviceId)

    // Left unsaid, the chain of the channel that stays. The other is nowhere in the piece: nothing runs unheard.
    arrangement.mergeChannel(RAIN, PIANO)
    expect(effectsOf(arrangement.score, PIANO)).toEqual(['echo'])
    expect(kinds(arrangement.score)).not.toContain('plate')
    expect(onTrack(arrangement.score, RAIN)).toEqual([])
    // Undo is what brings it back.
    arrangement.undo()
    expect(arrangement.serialize()).toBe(before)

    arrangement.mergeChannel(RAIN, PIANO, 'from')
    expect(effectsOf(arrangement.score, PIANO)).toEqual(['plate'])
    expect(kinds(arrangement.score)).not.toContain('echo')
    expect(validateScore(arrangement.score)).toEqual([])
  })

  it('takes which chain to keep as an answer only where there was a question', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-8', { id: 'echo-1', deviceId: 'echo' })
    arrangement.mergeChannel(RAIN, PIANO, 'from')
    expect(effectsOf(arrangement.score, PIANO)).toEqual(['echo'])
  })

  it('counts a bypassed effect as an effect, and never the level trim', () => {
    const arrangement = piece()
    expect(channelEffects(arrangement.score, RAIN)).toEqual([])
    effect(arrangement, 'brush-7', { id: 'plate-1', deviceId: 'plate', bypass: true })
    expect(channelChoice(arrangement.score, RAIN, PIANO)).toMatchObject({ keep: 'from', ask: false })
  })

  it('gives the bus the level, pan, mute and solo of the channel that stays, and leaves both tracks with nothing set', () => {
    const arrangement = piece()
    mix(arrangement, 'brush-7', { level: 0.3, pan: 0.8, mute: true, solo: true })
    mix(arrangement, 'brush-8', { level: 0.7, pan: -0.5, mute: true })
    arrangement.mergeChannel(RAIN, PIANO)
    const { score } = arrangement
    expect(setting(bus(score, PIANO).strip)).toEqual({ level: 0.7, pan: -0.5, mute: true, solo: false })
    // A solo left on a track nobody sees would silence every other strip.
    expect(setting(track(score, RAIN).strip)).toEqual(NOTHING_SET)
    expect(setting(track(score, PIANO).strip)).toEqual(NOTHING_SET)
    expect(soundStripOwner(score, RAIN)).toBe('channel-8')

    // A solo on the channel that stays is the bus's from then on.
    const soloed = piece()
    mix(soloed, 'brush-8', { solo: true })
    soloed.mergeChannel(RAIN, PIANO)
    expect(bus(soloed.score, PIANO).strip.solo).toBe(true)
    expect(track(soloed.score, PIANO).strip.solo).toBe(false)
  })

  it('says when a channel has a hosted plug-in among its effects, on its track or on its bus', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-7', { id: 'echo-1', deviceId: 'echo' })
    effect(arrangement, 'brush-8', { id: 'plug-1', deviceId: 'native:vst3-Tape-1a2b-3c4d' })
    const { score } = arrangement
    expect(hostsPlugin(score, RAIN)).toBe(false)
    expect(hostsPlugin(score, RAIN, WIND)).toBe(false)
    expect(hostsPlugin(score, RAIN, PIANO)).toBe(true)
    // Merged, it is the channel's: asked by either of its sounds.
    arrangement.mergeChannel(WIND, PIANO)
    expect(hostsPlugin(arrangement.score, WIND)).toBe(true)
    expect(bus(arrangement.score, PIANO).strip.inserts.map((device) => device.deviceId)).toEqual([
      'native:vst3-Tape-1a2b-3c4d',
    ])
  })

  it('swaps the chain on a bus that is there already when the one that goes is kept', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-8', { id: 'echo-1', deviceId: 'echo' })
    arrangement.mergeChannel(RAIN, PIANO)
    effect(arrangement, 'brush-9', { id: 'plate-1', deviceId: 'plate', params: { mix: 0.2 } })
    expect(channelChoice(arrangement.score, WIND, RAIN)).toMatchObject({
      ask: true,
      from: { sampleId: WIND },
      into: { sampleId: PIANO },
    })
    arrangement.mergeChannel(WIND, RAIN, 'from')
    const { score } = arrangement
    expect(bus(score, PIANO).strip.inserts).toMatchObject([{ deviceId: 'plate', params: { mix: 0.2 } }])
    expect(onTrack(score, WIND)).toEqual([])
    expect(validateScore(score)).toEqual([])
  })

  it('carries the chain of a merged channel on when that channel goes into another and its chain is kept', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-8', { id: 'echo-1', deviceId: 'echo', params: { time: 0.3 } })
    arrangement.mergeChannel(RAIN, PIANO)
    mix(arrangement, 'brush-9', { level: 0.4 })
    // Only the piano's channel has effects: they are kept, on the wind's new bus, at the wind's level.
    arrangement.mergeChannel(PIANO, WIND)
    const { score } = arrangement
    expect(buses(score)).toEqual(['channel-9'])
    expect(bus(score, WIND).strip.inserts).toMatchObject([{ deviceId: 'echo', params: { time: 0.3 } }])
    expect(bus(score, WIND).strip.level).toBe(0.4)
    expect(validateScore(score)).toEqual([])
  })
})

describe('what a build keeps beside an effect, through a merge and a split', () => {
  /** As a build keeps the settings of a later one that its own effect has no knob for (`repairOps`). */
  const keep = (arrangement: Arrangement, id: string, deviceId: string) =>
    arrangement.document.apply(
      { type: 'score.setMeta', patch: { [KEPT_META]: { params: { [id]: { deviceId, params: { later: 2 } } } } } },
      { history: false },
    )

  it('goes with the effect to the id it is given on the bus, back with it on a split, and back by undo', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-7', { id: 'plate-1', deviceId: 'plate', params: { mix: 0.4 } })
    keep(arrangement, 'plate-1', 'plate')
    arrangement.document.endGesture()
    const before = arrangement.serialize()

    arrangement.mergeChannel(RAIN, PIANO)
    const [moved] = bus(arrangement.score, PIANO).strip.inserts
    expect(moved.id).not.toBe('plate-1')
    expect(keptParamsOf(arrangement.score)).toEqual({ [moved.id]: { deviceId: 'plate', params: { later: 2 } } })
    expect(keptFor(keptParamsOf(arrangement.score), moved)?.params).toEqual({ later: 2 })

    arrangement.splitChannel(RAIN)
    const back = track(arrangement.score, PIANO).strip.inserts.find((device) => device.deviceId === 'plate')!
    expect(keptFor(keptParamsOf(arrangement.score), back)?.params).toEqual({ later: 2 })
    expect(Object.keys(keptParamsOf(arrangement.score))).toEqual([back.id])

    arrangement.undo()
    arrangement.undo()
    expect(arrangement.serialize()).toBe(before)
  })

  it('gives no effect moved by a merge the id that another one’s settings are kept under', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-7', { id: 'plate-5', deviceId: 'plate' })
    // Kept for a plate that has left the piece: its id is free in the document, and is not this one's to take.
    keep(arrangement, 'plate-1', 'plate')
    arrangement.mergeChannel(RAIN, PIANO)
    const [moved] = bus(arrangement.score, PIANO).strip.inserts
    expect(moved.id).toBe('plate-2')
    expect(keptFor(keptParamsOf(arrangement.score), moved)).toBeNull()
    expect(Object.keys(keptParamsOf(arrangement.score))).toEqual(['plate-1'])
  })
})

describe('splitting a merged channel', () => {
  it('gives a merged sound a strip of its own at the channel’s level, and the channel its effects', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-7', { id: 'plate-1', deviceId: 'plate' })
    effect(arrangement, 'brush-8', { id: 'echo-1', deviceId: 'echo', params: { time: 0.3 } })
    mix(arrangement, 'brush-8', { level: 0.7, pan: -0.5 })
    arrangement.mergeChannel(RAIN, PIANO, 'into')
    mix(arrangement, 'channel-8', { mute: true, solo: true })
    const merged = arrangement.serialize()

    expect(arrangement.splitChannel(RAIN)).toEqual([RAIN])
    const { score } = arrangement
    // The piano is a channel of one sound again: no bus, its level and its effects back on its own track.
    expect(buses(score)).toEqual([])
    expect([feeds(score, RAIN), feeds(score, PIANO)]).toEqual(['clips', 'clips'])
    expect(setting(track(score, PIANO).strip)).toEqual({ level: 0.7, pan: -0.5, mute: true, solo: true })
    expect(track(score, PIANO).strip.inserts).toMatchObject([
      { id: 'brush-8-trim' },
      { deviceId: 'echo', params: { time: 0.3 } },
    ])
    // The rain is as loud and as far left as it was heard, without the effects, and soloed as the channel it leaves.
    expect(setting(track(score, RAIN).strip)).toEqual({ level: 0.7, pan: -0.5, mute: true, solo: true })
    expect(onTrack(score, RAIN)).toEqual([])
    expect(clipIds(score, RAIN).sort()).toEqual(['r1', 'r2'])
    expect(validateScore(score)).toEqual([])
    expect(arrangement.undoLabel).toBe('Split Rain from Piano')
    arrangement.undo()
    expect(arrangement.serialize()).toBe(merged)
  })

  it('takes what was drawn for an effect of the bus back to the track with it', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-8', { id: 'echo-1', deviceId: 'echo' })
    arrangement.mergeChannel(RAIN, PIANO)
    const [echo] = bus(arrangement.score, PIANO).strip.inserts
    arrangement.document.apply({
      type: 'lane.add',
      lane: {
        id: 'echo-time',
        target: { kind: 'device', device: echo.id, param: 'time' },
        breakpoints: [{ timeSec: 0, value: 0.1 }],
      },
    })
    arrangement.document.endGesture()
    arrangement.splitChannel(PIANO)
    const { score } = arrangement
    const [, back] = track(score, PIANO).strip.inserts
    expect(back.deviceId).toBe('echo')
    expect(score.lanes.find((lane) => lane.id === 'echo-time')?.target).toEqual({
      kind: 'device',
      device: back.id,
      param: 'time',
    })
    expect(validateScore(score)).toEqual([])
  })

  it('splits every sound off a channel asked by its own sound', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, WIND)
    arrangement.mergeChannel(PIANO, WIND)
    mix(arrangement, 'channel-9', { level: 0.5 })
    expect(arrangement.splitChannel(WIND)).toEqual([RAIN, PIANO])
    const { score } = arrangement
    expect(buses(score)).toEqual([])
    expect([RAIN, PIANO, WIND].map((sampleId) => track(score, sampleId).strip.level)).toEqual([0.5, 0.5, 0.5])
    expect(arrangement.undoLabel).toBe('Split the sounds of Wind')
  })

  it('splits one of several and leaves the rest merged, with the bus as it was', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-9', { id: 'echo-1', deviceId: 'echo' })
    arrangement.mergeChannel(RAIN, WIND)
    arrangement.mergeChannel(PIANO, WIND)
    mix(arrangement, 'channel-9', { level: 0.5, pan: 0.25 })
    const chain = bus(arrangement.score, WIND).strip.inserts
    arrangement.splitChannel(PIANO)
    const { score } = arrangement
    expect(buses(score)).toEqual(['channel-9'])
    expect(bus(score, WIND).strip.inserts).toEqual(chain)
    expect([feeds(score, RAIN), feeds(score, PIANO), feeds(score, WIND)]).toEqual(['channel-9', 'clips', 'channel-9'])
    expect(setting(track(score, PIANO).strip)).toEqual({ level: 0.5, pan: 0.25, mute: false, solo: false })
    expect(onTrack(score, PIANO)).toEqual([])
    expect(arrangement.mergedInto(WIND)).toEqual([RAIN])
    expect(validateScore(score)).toEqual([])
  })

  it('leaves a soloed channel soloed: a sound split off it is still heard, the rest of the channel too', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, WIND)
    arrangement.mergeChannel(PIANO, WIND)
    mix(arrangement, 'channel-9', { solo: true })
    arrangement.splitChannel(PIANO)
    const { score } = arrangement
    expect(bus(score, WIND).strip.solo).toBe(true)
    expect(track(score, PIANO).strip.solo).toBe(true)
    // Under the bus a track has no solo of its own, before the split or after it.
    expect([track(score, RAIN).strip.solo, track(score, WIND).strip.solo]).toEqual([false, false])
  })

  it('keeps a take that was turned down under the bus turned down by as much', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    mix(arrangement, 'channel-8', { level: 0.5 })
    // A layer that lands on top turns the earlier takes down on their own tracks (`layer-fade.ts`).
    const [fade] = layerFadeOps(arrangement, [RAIN], 6)
    expect(fade).toMatchObject({ type: 'strip.set', owner: 'brush-7', param: 'level' })
    arrangement.document.apply(fade)
    arrangement.document.endGesture()
    const down = track(arrangement.score, RAIN).strip.level
    expect(down).toBeCloseTo(10 ** (-6 / 20), 6)
    arrangement.splitChannel(RAIN)
    expect(track(arrangement.score, RAIN).strip.level).toBeCloseTo(down * 0.5, 6)
    expect(track(arrangement.score, PIANO).strip.level).toBe(0.5)
  })

  it('has nothing to split for a sound alone in its channel', () => {
    const arrangement = piece()
    const before = arrangement.serialize()
    expect(arrangement.splitChannel(RAIN)).toEqual([])
    expect(arrangement.serialize()).toBe(before)
    expect(splitOps(arrangement.score, RAIN)).toBeNull()
    expect(splitOps(arrangement.score, 99)).toBeNull()
  })
})

describe('a merge made while something else is in hand', () => {
  it('is its own step: the drag that was going on is one step before it and goes on after it', () => {
    const arrangement = piece()
    const steps = arrangement.undoSteps.length
    arrangement.beginGesture()
    arrangement.commit(
      arrangement.strokes.map((entry) => (entry.id === 'w1' ? { ...entry, startSec: 6 } : entry)),
      'Move stroke',
    )
    arrangement.mergeChannel(RAIN, PIANO)
    arrangement.commit(
      arrangement.strokes.map((entry) => (entry.id === 'w1' ? { ...entry, startSec: 7 } : entry)),
      'Move stroke',
    )
    arrangement.endGesture()
    expect(arrangement.undoSteps.length).toBe(steps + 3)
    arrangement.undo()
    expect(arrangement.strokes.find((entry) => entry.id === 'w1')?.startSec).toBe(6)
    expect(buses(arrangement.score)).toEqual(['channel-8'])
    arrangement.undo()
    expect(buses(arrangement.score)).toEqual([])
    expect(arrangement.strokes.find((entry) => entry.id === 'w1')?.startSec).toBe(6)
  })
})

describe('a key or a controller mapped to an effect that changes strip', () => {
  const knob = (surface: ReturnType<typeof createLiveControlSurface>) =>
    surface.table.map(({ target }) => (target.kind === 'device' ? `${target.device}.${target.param}` : target.kind))

  it('follows the effect onto the bus, back on an undo, and again on a redo', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-8', { id: 'echo-1', deviceId: 'echo', params: { time: 0.3 } })
    const storage = memoryStorage()
    const surface = createLiveControlSurface(() => null, { storage })
    const stop = followMovedDevices(arrangement.document, [surface])
    surface.map({ source: { kind: 'cc', channel: 1, controller: 21 }, target: { kind: 'device', device: 'echo-1', param: 'time' } })
    surface.map({ source: { kind: 'cc', channel: 1, controller: 22 }, target: { kind: 'master', control: 'level' } })

    const before = arrangement.score
    arrangement.mergeChannel(RAIN, PIANO)
    const onBus = bus(arrangement.score, PIANO).strip.inserts[0].id
    expect(onBus).not.toBe('echo-1')
    expect(movedDevices(before, arrangement.score)).toEqual(new Map([['echo-1', [onBus]]]))
    expect(knob(surface)).toEqual([`${onBus}.time`, 'master'])
    // It is the table that is kept, so the next visit finds the knob where the effect is.
    expect(createLiveControlSurface(() => null, { storage }).table).toEqual(surface.table)

    arrangement.undo()
    expect(knob(surface)).toEqual(['echo-1.time', 'master'])
    arrangement.redo()
    expect(knob(surface)).toEqual([`${onBus}.time`, 'master'])

    // Split again, the chain goes back to the piano's own track under another id still.
    arrangement.splitChannel(RAIN)
    const onTrackId = track(arrangement.score, PIANO).strip.inserts[1].id
    expect(knob(surface)).toEqual([`${onTrackId}.time`, 'master'])

    stop()
    arrangement.undo()
    expect(knob(surface)).toEqual([`${onTrackId}.time`, 'master'])
  })

  it('keeps a chain of several effects in its order, each mapping on the effect it was on', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-8', { id: 'echo-1', deviceId: 'echo', params: { time: 0.3 } })
    effect(arrangement, 'brush-8', { id: 'echo-2', deviceId: 'echo', params: { time: 0.3 } })
    const surface = createLiveControlSurface(() => null, { storage: memoryStorage() })
    followMovedDevices(arrangement.document, [surface])
    surface.map({ source: { kind: 'cc', channel: 1, controller: 22 }, target: { kind: 'device', device: 'echo-2', param: 'time' } })
    arrangement.mergeChannel(RAIN, PIANO)
    const [, second] = bus(arrangement.score, PIANO).strip.inserts
    expect(knob(surface)).toEqual([`${second.id}.time`])
  })

  it('leaves a mapping alone where no effect moved: one taken off, one turned, another piece opened', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-8', { id: 'echo-1', deviceId: 'echo', params: { time: 0.3 } })
    effect(arrangement, 'brush-7', { id: 'plate-1', deviceId: 'plate', params: {} })
    const surface = createLiveControlSurface(() => null, { storage: memoryStorage() })
    followMovedDevices(arrangement.document, [surface])
    surface.map({ source: { kind: 'cc', channel: 1, controller: 21 }, target: { kind: 'device', device: 'echo-1', param: 'time' } })
    surface.map({ source: { kind: 'cc', channel: 1, controller: 23 }, target: { kind: 'device', device: 'plate-1', param: 'mix' } })

    // The rain's plate is not kept: it has not gone anywhere, and its mapping stays on the id it had.
    arrangement.mergeChannel(RAIN, PIANO, 'into')
    const kept = bus(arrangement.score, PIANO).strip.inserts[0].id
    expect(knob(surface)).toEqual([`${kept}.time`, 'plate-1.mix'])
    const merged = surface.table

    arrangement.document.apply({ type: 'device.setParams', device: kept, params: { time: 0.5 } })
    arrangement.document.endGesture()
    expect(surface.table).toBe(merged)

    // Another piece with an echo of its own under another id: the mapping is not carried onto it.
    const other = piece()
    effect(other, 'brush-9', { id: 'echo-7', deviceId: 'echo', params: { time: 0.5 } })
    arrangement.document.load(other.score)
    expect(surface.table).toBe(merged)
  })

  it('follows onto the one effect kept of two alike, whichever channel the mapped one was on', () => {
    // Both channels have the same echo, as two sounds given one preset do, and the merge keeps one of them.
    for (const keep of ['into', 'from'] as const) {
      const arrangement = piece()
      effect(arrangement, 'brush-7', { id: 'echo-2', deviceId: 'echo', params: { time: 0.3 } })
      effect(arrangement, 'brush-8', { id: 'echo-1', deviceId: 'echo', params: { time: 0.3 } })
      const surface = createLiveControlSurface(() => null, { storage: memoryStorage() })
      followMovedDevices(arrangement.document, [surface])
      surface.map({ source: { kind: 'cc', channel: 1, controller: 21 }, target: { kind: 'device', device: 'echo-1', param: 'time' } })
      arrangement.mergeChannel(RAIN, PIANO, keep)
      const [kept] = bus(arrangement.score, PIANO).strip.inserts
      expect(knob(surface)).toEqual([`${kept.id}.time`])
      // Two knobs that would land on one: the first keeps it, and the other stays where it was.
      arrangement.undo()
      surface.map({ source: { kind: 'cc', channel: 1, controller: 22 }, target: { kind: 'device', device: 'echo-2', param: 'time' } })
      arrangement.redo()
      expect(knob(surface)).toEqual([`${kept.id}.time`, 'echo-2.time'])
    }
  })
})

describe('a merge or a split with nothing to do', () => {
  it('leaves what is in hand alone: the drag it was asked in the middle of stays one step', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    const steps = arrangement.undoSteps.length
    const move = (startSec: number) =>
      arrangement.commit(
        arrangement.strokes.map((entry) => (entry.id === 'w1' ? { ...entry, startSec } : entry)),
        'Move stroke',
      )
    arrangement.beginGesture()
    move(6)
    // One channel already, a sound alone in its channel, a sound with no track: none of them is an edit.
    expect(arrangement.mergeChannel(RAIN, PIANO)).toBe(false)
    expect(arrangement.mergeChannel(WIND, 99)).toBe(false)
    expect(arrangement.splitChannel(WIND)).toEqual([])
    move(7)
    arrangement.endGesture()
    expect(arrangement.undoSteps.length).toBe(steps + 1)
    arrangement.undo()
    expect(arrangement.strokes.find((entry) => entry.id === 'w1')?.startSec).toBe(5)
  })
})

describe('a merge or a split that reads a hosted plug-in first', () => {
  /** An engine whose reading of the plug-ins lasts until `read` is called, or fails when `fail` is. */
  function slowEngine() {
    let read = () => {}
    let fail = () => {}
    let asked = 0
    const reading = new Promise<void>((resolve, reject) => {
      read = resolve
      fail = () => reject(new Error('the host went away'))
    })
    return {
      engine: {
        capturePluginState: () => {
          asked += 1
          return reading
        },
      },
      read: async () => {
        read()
        await reading
        await Promise.resolve()
      },
      fail: async () => {
        fail()
        await reading.catch(() => {})
        await Promise.resolve()
      },
      asked: () => asked,
    }
  }

  /** The piece with a hosted plug-in on Piano's channel. */
  function hosting(): Arrangement {
    const arrangement = piece()
    effect(arrangement, 'brush-8', { id: 'plug-1', deviceId: 'native:vst3-Tape-1a2b-3c4d' })
    return arrangement
  }

  it('makes the edit at once where no plug-in is hosted, or there is no engine to read one from', () => {
    const plain = piece()
    const { engine, asked } = slowEngine()
    afterPluginState(plain, engine, [RAIN, PIANO], () => plain.mergeChannel(RAIN, PIANO))
    expect(buses(plain.score)).toEqual(['channel-8'])
    expect(asked()).toBe(0)

    const silent = hosting()
    afterPluginState(silent, null, [RAIN, PIANO], () => silent.mergeChannel(RAIN, PIANO))
    expect(buses(silent.score)).toEqual(['channel-8'])
  })

  it('makes it once the plug-ins are read, and also when they could not be', async () => {
    const arrangement = hosting()
    const first = slowEngine()
    afterPluginState(arrangement, first.engine, [RAIN, PIANO], () => arrangement.mergeChannel(RAIN, PIANO))
    expect(first.asked()).toBe(1)
    expect(buses(arrangement.score)).toEqual([])
    await first.read()
    expect(buses(arrangement.score)).toEqual(['channel-8'])

    const second = slowEngine()
    afterPluginState(arrangement, second.engine, [RAIN], () => arrangement.splitChannel(RAIN))
    await second.fail()
    expect(buses(arrangement.score)).toEqual([])
  })

  it('merges nothing into a piece that took the field while the plug-ins were read', async () => {
    const arrangement = hosting()
    // The same sounds, apart, as a session saved earlier has them.
    const saved = arrangement.score
    const { engine, read } = slowEngine()
    afterPluginState(arrangement, engine, [RAIN, PIANO], () => arrangement.mergeChannel(RAIN, PIANO))
    arrangement.replace(saved)
    await read()
    expect(buses(arrangement.score)).toEqual([])
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('splits nothing in a piece that took the field while the plug-ins were read', async () => {
    const arrangement = hosting()
    arrangement.mergeChannel(RAIN, PIANO)
    // The same sounds, merged, as a session saved earlier has them.
    const saved = arrangement.score
    const { engine, fail } = slowEngine()
    afterPluginState(arrangement, engine, [RAIN], () => arrangement.splitChannel(RAIN))
    arrangement.replace(saved)
    await fail()
    expect(buses(arrangement.score)).toEqual(['channel-8'])
    expect(arrangement.snapshot.canUndo).toBe(false)
  })
})

describe('a merged channel in a saved piece', () => {
  it('is the score’s own bus and routes: it opens as it was saved, and saves the same again', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-8', { id: 'echo-1', deviceId: 'echo' })
    arrangement.mergeChannel(RAIN, PIANO)
    mix(arrangement, 'channel-8', { level: 0.6 })
    const saved = arrangement.serialize()
    const parsed = parseScore(saved)
    expect(validateScore(parsed)).toEqual([])
    // Nothing of the merge is outside what any build reads: every stroke on its own sound's track, a group, two routes.
    expect(parsed.meta?.channels).toBeUndefined()
    expect(clipIds(parsed, RAIN).sort()).toEqual(['r1', 'r2'])
    expect(clipIds(parsed, PIANO)).toEqual(['p1'])

    const opened = new Arrangement(parsed)
    expect(opened.serialize()).toBe(saved)
    expect(opened.mergedInto(PIANO)).toEqual([RAIN])
    expect(bus(opened.score, PIANO).strip.level).toBe(0.6)
    expect(effectsOf(opened.score, RAIN)).toEqual(['echo'])
    expect(opened.splitChannel(RAIN)).toEqual([RAIN])
  })

  it('keeps the merge when a session gives its sounds other ids: the bus is renamed with them', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    const saved = parseScore(arrangement.serialize())
    // Opened where 7 and 8 are taken by other sounds: the session's own are renumbered.
    const renumbered = parseScore(
      renumberSounds(
        saved,
        new Map([
          [RAIN, 70],
          [PIANO, 80],
        ]),
      ),
    )
    expect(validateScore(renumbered)).toEqual([])
    expect(buses(renumbered)).toEqual(['channel-80'])
    const opened = new Arrangement(renumbered)
    expect(channelOf(opened.score, 70)).toBe(80)
    expect(feeds(opened.score, 70)).toBe('channel-80')
    expect(opened.mergedInto(80)).toEqual([70])
    expect(opened.strokes.map((entry) => [entry.id, entry.sampleId]).sort()).toEqual([
      ['p1', 80],
      ['r1', 70],
      ['r2', 70],
      ['w1', WIND],
    ])
  })

  it('mends a bus an earlier build left under a number no sound has: it is named after the first sound that feeds it', () => {
    const arrangement = piece()
    effect(arrangement, 'brush-8', { id: 'echo-1', deviceId: 'echo', params: { time: 0.3 } })
    arrangement.mergeChannel(RAIN, PIANO)
    mix(arrangement, 'channel-8', { level: 0.6, mute: true })
    const echo = bus(arrangement.score, PIANO).strip.inserts[0].id
    arrangement.document.apply({
      type: 'lane.add',
      lane: { id: 'echo-time', target: { kind: 'device', device: echo, param: 'time' }, breakpoints: [] },
    })
    const renumbered = parseScore(
      renumberSounds(
        parseScore(arrangement.serialize()),
        new Map([
          [RAIN, 70],
          [PIANO, 80],
        ]),
      ),
    )
    // As a build from before merged channels leaves it: the sounds under new numbers, the bus under the old one.
    const stray = parseScore(JSON.parse(JSON.stringify(renumbered).replaceAll('channel-80', 'channel-8')))
    expect(validateScore(stray)).toEqual([])
    // No sound is in a channel with another, and the bus still mutes both with no strip to say so.
    expect([channelOf(stray, 70), channelOf(stray, 80)]).toEqual([70, 80])
    expect(splitOps(stray, 70)).toBeNull()

    const opened = new Arrangement(stray)
    opened.document.apply({ type: 'batch', ops: upgradeOps(stray), label: 'Bring up to this build' }, { history: false })
    const { score } = opened
    expect(validateScore(score)).toEqual([])
    expect(buses(score)).toEqual(['channel-70'])
    expect([feeds(score, 70), feeds(score, 80), feeds(score, WIND)]).toEqual(['channel-70', 'channel-70', 'clips'])
    expect(opened.mergedInto(70)).toEqual([80])
    expect(setting(bus(score, 70).strip)).toEqual({ level: 0.6, pan: 0, mute: true, solo: false })
    expect(bus(score, 70).strip.inserts).toEqual(bus(stray, PIANO).strip.inserts)
    expect(score.lanes.find((lane) => lane.id === 'echo-time')).toEqual(stray.lanes.find((lane) => lane.id === 'echo-time'))
    expect(upgradeOps(score)).toEqual([])
    // It is a channel again: a sound can be split off it.
    expect(opened.splitChannel(80)).toEqual([80])
    expect(buses(opened.score)).toEqual([])
  })

  it('takes away a stray bus that nothing feeds', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    arrangement.document.apply({ type: 'group.add', group: { ...bus(arrangement.score, PIANO), id: 'channel-5' } })
    expect(upgradeOps(arrangement.score)).toEqual([{ type: 'group.remove', id: 'channel-5' }])
  })

  it('writes a piece with nothing merged exactly as before, and one merged and split again too', () => {
    const arrangement = piece()
    const before = arrangement.serialize()
    arrangement.mergeChannel(RAIN, PIANO)
    arrangement.splitChannel(RAIN)
    expect(arrangement.serialize()).toBe(before)
  })
})

describe('reading the merged channels', () => {
  it('takes a bus for a channel only while the sound it is named after feeds it', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    // The piano's own track routed away by something else: the bus is no channel of the piano's any more.
    arrangement.document.apply({
      type: 'strip.route',
      id: 'brush-8',
      destination: bus(arrangement.score, PIANO).destination,
    })
    const { score } = arrangement
    expect(channelOf(score, PIANO)).toBe(PIANO)
    expect(channelOf(score, RAIN)).toBe(RAIN)
    expect(channelGroupOf(score, RAIN)).toBeNull()
    expect(mergedInto(score, PIANO)).toEqual([])
    expect(soundStripOwner(score, RAIN)).toBe('brush-7')
  })

  it('reads a sound with no track as its own channel, with nothing merged', () => {
    const { score } = piece()
    expect(channelOf(score, 99)).toBe(99)
    expect(mergedInto(score, 99)).toEqual([])
    expect(soundStrip(score, 99)).toEqual({ channel: 99, owner: 'brush-99', pinned: 1 })
  })
})

describe('the rows of Find that merge and split', () => {
  const channels = [
    { sampleId: RAIN, name: 'Rain', merged: [] },
    { sampleId: PIANO, name: 'Piano', merged: [{ sampleId: WIND, name: 'Wind' }] },
  ]

  it('carries the channel in hand into each of the others, and splits each merged sound off', () => {
    const done: string[] = []
    const rows = channelCommands(
      channels,
      RAIN,
      (from, into) => done.push(`merge ${from} ${into}`),
      (sampleId) => done.push(`split ${sampleId}`),
    )
    expect(rows.map((row) => row.title)).toEqual(['Merge Rain into Piano', 'Split Wind off Piano'])
    expect(rows.every((row) => row.group === 'Mix' && !row.disabled)).toBe(true)
    for (const row of rows) row.run()
    expect(done).toEqual(['merge 7 8', 'split 9'])
  })

  it('says what is missing where there is nothing to merge', () => {
    const none = () => {}
    expect(channelCommands(channels, null, none, none)[0]).toMatchObject({
      title: 'Merge channels: pick the sound to merge first',
      disabled: true,
    })
    expect(channelCommands([channels[0]], RAIN, none, none)).toMatchObject([
      { title: 'Merge channels: the mix needs two sounds', disabled: true },
    ])
  })
})
