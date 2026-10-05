import { describe, expect, it } from 'vitest'

import {
  parseScore,
  validateScore,
  type Clip,
  type Score,
  type ScoreAudioTrack,
  type ScoreDevice,
} from '@kieranklaassen/live-mix'

import { CHANNELS_META, channelOf, channelsOf, inTheMix } from '@/audio/arrangement-score'
import { playedVariants, undecodedSamples, type MixState } from '@/audio/bounce'
import { clipSoundId } from '@/audio/clip-sound'
import { FACTORY_SAMPLES, variantSampleId } from '@/audio/factory-sounds'
import { StrokeEdits } from '@/audio/stroke-edits'

import { Arrangement, soundsOf, strokesOf } from './arrangement'
import { channelChoice, keptChainOps, mergedInto, trackEffects } from './channel-merge'
import { layerFadeOps } from './layer-fade'
import { withChannelsSaved } from './saved-channels'
import { renumberSounds } from './saved-sessions'
import { createSampleRegion, type SampleRegion } from './timeline-model'
import { channelCommands } from './use-palette-commands'

const RAIN = 7
const PIANO = 8
const WIND = 9

const NAMES: Record<number, string> = { [RAIN]: 'Rain', [PIANO]: 'Piano', [WIND]: 'Wind' }

function stroke(sampleId: number, id: string, startSec = 2): SampleRegion {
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

function track(score: Score, sampleId: number): ScoreAudioTrack {
  const found = score.tracks.find((candidate) => candidate.id === `brush-${sampleId}`)
  if (!found || found.kind !== 'audio') throw new Error(`no brush track for ${sampleId}`)
  return found
}

const clipIds = (score: Score, sampleId: number) => track(score, sampleId).clips.map((clip) => clip.id)
const effectsOf = (score: Score, sampleId: number) => trackEffects(score, sampleId).map((device) => device.deviceId)

function effect(arrangement: Arrangement, sampleId: number, device: Partial<ScoreDevice> & { id: string; deviceId: string }) {
  arrangement.document.apply({
    type: 'device.add',
    owner: `brush-${sampleId}`,
    device: { params: {}, bypass: false, ...device },
  })
  arrangement.document.endGesture()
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
  it('moves every stroke of the one onto the track of the other, each still the sound it was', () => {
    const arrangement = piece()
    expect(arrangement.mergeChannel(RAIN, PIANO)).toBe(true)
    const { score } = arrangement
    expect(clipIds(score, RAIN)).toEqual([])
    expect(clipIds(score, PIANO).sort()).toEqual(['p1', 'r1', 'r2'])
    expect(score.meta?.[CHANNELS_META]).toEqual({ 'brush-7': 'brush-8' })
    expect(validateScore(score)).toEqual([])
    // The strokes are what they were: sound, place and length.
    expect(arrangement.strokes.map((entry) => [entry.id, entry.sampleId, entry.name]).sort()).toEqual([
      ['p1', PIANO, 'Piano'],
      ['r1', RAIN, 'Rain'],
      ['r2', RAIN, 'Rain'],
      ['w1', WIND, 'Wind'],
    ])
    // The level lane of the channel follows what is on its track; the one that gave up its strokes is empty.
    expect(score.lanes.find((lane) => lane.id === 'brush-7-level')?.breakpoints).toEqual([])
    expect(arrangement.mergedInto(PIANO)).toEqual([RAIN])
  })

  it('says of each sound which channel it plays through and what its own track carries', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    const sounds = Object.fromEntries(soundsOf(arrangement.score).map((sound) => [sound.sampleId, sound]))
    expect(sounds[RAIN]).toMatchObject({ strokes: 2, carries: 0, channel: PIANO })
    expect(sounds[PIANO]).toMatchObject({ strokes: 1, carries: 3, channel: PIANO })
    expect(sounds[WIND]).toMatchObject({ strokes: 1, carries: 1, channel: WIND })
    expect(soundsOf(arrangement.score).filter(inTheMix).map((sound) => sound.sampleId)).toEqual([PIANO, WIND])
  })

  it('is one step of undo, and one of redo', () => {
    const arrangement = piece()
    const before = arrangement.serialize()
    arrangement.mergeChannel(RAIN, PIANO)
    expect(arrangement.undoLabel).toBe('Merge Rain into Piano')
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.serialize()).toBe(before)
    expect(clipIds(arrangement.score, RAIN).sort()).toEqual(['r1', 'r2'])
    expect(arrangement.redo()).toBe(true)
    expect(clipIds(arrangement.score, PIANO).sort()).toEqual(['p1', 'r1', 'r2'])
    expect(clipIds(arrangement.score, RAIN)).toEqual([])
  })

  it('puts a stroke painted with the merged sound later on the channel it went into', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    arrangement.commit([...arrangement.strokes, stroke(RAIN, 'r3', 14)], 'Paint stroke')
    expect(clipIds(arrangement.score, RAIN)).toEqual([])
    expect(clipIds(arrangement.score, PIANO)).toContain('r3')
    expect(arrangement.strokes.find((entry) => entry.id === 'r3')?.sampleId).toBe(RAIN)
    // And one taken away again leaves the others where they are.
    arrangement.commit(arrangement.strokes.filter((entry) => entry.id !== 'r1'), 'Delete stroke')
    expect(clipIds(arrangement.score, PIANO).sort()).toEqual(['p1', 'r2', 'r3'])
  })

  it('keeps a stroke on the variant of its sound it plays', () => {
    const sound = FACTORY_SAMPLES[0]
    const other = FACTORY_SAMPLES[1]
    const variant = variantSampleId(sound.sound, 471, { chords: 10, touch: 25 })
    const arrangement = new Arrangement()
    for (const sample of [sound, other]) {
      arrangement.ensureSound({ sampleId: sample.id, name: sample.name, url: sample.url, colour: 1 })
    }
    const region = (sampleId: number, name: string, url: string, id: string): SampleRegion => ({
      ...createSampleRegion({ sampleId, name, url, startSec: 2, sourceDurationSec: 10 }),
      id,
      durationSec: 4,
    })
    arrangement.commit(
      [
        { ...region(sound.id, sound.name, sound.url, 'v'), variant },
        region(other.id, other.name, other.url, 'o'),
      ],
      'Paint',
    )
    arrangement.mergeChannel(sound.id, other.id)
    const moved = track(arrangement.score, other.id).clips.find((clip) => clip.id === 'v')
    expect(moved?.sourceId).toBe(String(variant))
    expect(arrangement.strokes.find((entry) => entry.id === 'v')).toMatchObject({ sampleId: sound.id, variant })
    // Saved and opened again it is the same stroke, on the same channel.
    const opened = new Arrangement(parseScore(arrangement.serialize()))
    expect(opened.strokes.find((entry) => entry.id === 'v')).toMatchObject({ sampleId: sound.id, variant })
    expect(track(opened.score, other.id).clips.map((clip) => clip.id).sort()).toEqual(['o', 'v'])
  })

  it('does nothing for a sound without a track, or two sounds already in one channel', () => {
    const arrangement = piece()
    expect(arrangement.mergeChannel(RAIN, 99)).toBe(false)
    expect(arrangement.mergeChannel(RAIN, RAIN)).toBe(false)
    arrangement.mergeChannel(RAIN, PIANO)
    const merged = arrangement.serialize()
    expect(arrangement.mergeChannel(RAIN, PIANO)).toBe(false)
    expect(arrangement.mergeChannel(PIANO, RAIN)).toBe(false)
    expect(arrangement.serialize()).toBe(merged)
  })

  it('takes along the sounds a channel already carries when it is merged on', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    arrangement.mergeChannel(PIANO, WIND)
    const { score } = arrangement
    expect(clipIds(score, WIND).sort()).toEqual(['p1', 'r1', 'r2', 'w1'])
    expect(clipIds(score, PIANO)).toEqual([])
    expect(channelOf(score, RAIN)).toBe(WIND)
    expect(channelOf(score, PIANO)).toBe(WIND)
    expect(mergedInto(score, WIND)).toEqual([RAIN, PIANO])
  })

  it('merges by the channel a sound plays through: a merged sound carried on takes its channel with it', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    // Rain plays through Piano's channel, so it is that channel that goes into Wind's.
    expect(channelChoice(arrangement.score, RAIN, WIND)).toMatchObject({
      from: { sampleId: PIANO },
      into: { sampleId: WIND },
    })
    arrangement.mergeChannel(RAIN, WIND)
    expect(clipIds(arrangement.score, WIND).sort()).toEqual(['p1', 'r1', 'r2', 'w1'])
  })
})

describe('the effects a merge keeps', () => {
  it('keeps the chain of the channel that stays when the other has none', () => {
    const arrangement = piece()
    effect(arrangement, PIANO, { id: 'plate-1', deviceId: 'plate' })
    expect(channelChoice(arrangement.score, RAIN, PIANO)).toMatchObject({ keep: 'into', ask: false })
    arrangement.mergeChannel(RAIN, PIANO)
    expect(effectsOf(arrangement.score, PIANO)).toEqual(['plate'])
    expect(trackEffects(arrangement.score, PIANO)[0].id).toBe('plate-1')
  })

  it('moves the chain of the channel that goes when only that one has effects', () => {
    const arrangement = piece()
    effect(arrangement, RAIN, { id: 'plate-1', deviceId: 'plate', params: { mix: 0.4 } })
    effect(arrangement, RAIN, { id: 'echo-1', deviceId: 'echo', bypass: true, preset: 'Wide' })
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
    expect(effectsOf(score, RAIN)).toEqual([])
    const moved = trackEffects(score, PIANO)
    expect(moved.map((device) => device.deviceId)).toEqual(['plate', 'echo'])
    // After the trim, in order, with what each was set to; under ids no strip had.
    expect(track(score, PIANO).strip.inserts[0].id).toBe('brush-8-trim')
    expect(moved[0]).toMatchObject({ params: { mix: 0.4 }, bypass: false })
    expect(moved[1]).toMatchObject({ bypass: true, preset: 'Wide' })
    expect(moved.map((device) => device.id)).toEqual(['plate-2', 'echo-2'])
    // What was drawn for a device goes with it.
    expect(score.lanes.find((lane) => lane.id === 'plate-mix')?.target).toEqual({
      kind: 'device',
      device: 'plate-2',
      param: 'mix',
    })
    expect(validateScore(score)).toEqual([])

    arrangement.undo()
    expect(arrangement.serialize()).toBe(before)
  })

  it('asks when both have effects, with the channel that stays as the answer marked', () => {
    const arrangement = piece()
    effect(arrangement, RAIN, { id: 'plate-1', deviceId: 'plate' })
    effect(arrangement, PIANO, { id: 'echo-1', deviceId: 'echo' })
    const choice = channelChoice(arrangement.score, RAIN, PIANO)
    expect(choice).toMatchObject({ keep: 'into', ask: true })
    expect(choice?.from.effects.map((device) => device.deviceId)).toEqual(['plate'])
    expect(choice?.into.effects.map((device) => device.deviceId)).toEqual(['echo'])

    // Left unsaid, the chain of the channel that stays.
    arrangement.mergeChannel(RAIN, PIANO)
    expect(effectsOf(arrangement.score, PIANO)).toEqual(['echo'])
    // The other chain is where it was, on a track nothing plays through, for a split to bring back.
    expect(effectsOf(arrangement.score, RAIN)).toEqual(['plate'])
    arrangement.undo()

    arrangement.mergeChannel(RAIN, PIANO, 'from')
    expect(effectsOf(arrangement.score, PIANO)).toEqual(['plate'])
    expect(effectsOf(arrangement.score, RAIN)).toEqual([])
    expect(validateScore(arrangement.score)).toEqual([])
  })

  it('counts a bypassed effect as an effect, and never the level trim', () => {
    const arrangement = piece()
    expect(trackEffects(arrangement.score, RAIN)).toEqual([])
    effect(arrangement, RAIN, { id: 'plate-1', deviceId: 'plate', bypass: true })
    expect(channelChoice(arrangement.score, RAIN, PIANO)).toMatchObject({ keep: 'from', ask: false })
  })

  it('leaves the level, pan and mute of the channel that stays, and takes a solo off the one that goes', () => {
    const arrangement = piece()
    const set = (owner: string, param: 'level' | 'pan', value: number) =>
      arrangement.document.apply({ type: 'strip.set', owner, param, value })
    set('brush-7', 'level', 0.3)
    set('brush-8', 'level', 0.7)
    set('brush-8', 'pan', -0.5)
    arrangement.document.apply({ type: 'strip.mute', owner: 'brush-8', mute: true })
    arrangement.document.apply({ type: 'strip.solo', owner: 'brush-7', solo: true })
    arrangement.document.endGesture()
    arrangement.mergeChannel(RAIN, PIANO)
    expect(track(arrangement.score, PIANO).strip).toMatchObject({ level: 0.7, pan: -0.5, mute: true, solo: false })
    // A solo left on a strip nobody sees would silence every other.
    expect(track(arrangement.score, RAIN).strip.solo).toBe(false)
    expect(arrangement.soundLevel(RAIN)).toBe(0.7)
    expect(arrangement.soundOwner(RAIN)).toBe('brush-8')
  })

  it('writes nothing about effects for a merge that keeps the chain in place', () => {
    const arrangement = piece()
    effect(arrangement, PIANO, { id: 'plate-1', deviceId: 'plate' })
    expect(keptChainOps(arrangement.score, RAIN, PIANO, 'into')).toEqual([])
  })
})

describe('splitting a merged channel', () => {
  it('gives a merged sound its own strip back as it was left', () => {
    const arrangement = piece()
    effect(arrangement, RAIN, { id: 'plate-1', deviceId: 'plate' })
    effect(arrangement, PIANO, { id: 'echo-1', deviceId: 'echo' })
    arrangement.mergeChannel(RAIN, PIANO, 'into')
    expect(arrangement.splitChannel(RAIN)).toEqual([RAIN])
    const { score } = arrangement
    expect(clipIds(score, RAIN).sort()).toEqual(['r1', 'r2'])
    expect(clipIds(score, PIANO)).toEqual(['p1'])
    expect(effectsOf(score, RAIN)).toEqual(['plate'])
    expect(score.meta?.[CHANNELS_META]).toBeUndefined()
    expect(arrangement.undoLabel).toBe('Split Rain from Piano')
    arrangement.undo()
    expect(clipIds(arrangement.score, PIANO).sort()).toEqual(['p1', 'r1', 'r2'])
  })

  it('splits every sound off a channel asked by its own sound', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, WIND)
    arrangement.mergeChannel(PIANO, WIND)
    expect(arrangement.splitChannel(WIND)).toEqual([RAIN, PIANO])
    expect(clipIds(arrangement.score, WIND)).toEqual(['w1'])
    expect(arrangement.undoLabel).toBe('Split the sounds of Wind')
  })

  it('splits one of several and leaves the rest merged', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, WIND)
    arrangement.mergeChannel(PIANO, WIND)
    arrangement.splitChannel(PIANO)
    expect(clipIds(arrangement.score, WIND).sort()).toEqual(['r1', 'r2', 'w1'])
    expect(clipIds(arrangement.score, PIANO)).toEqual(['p1'])
    expect(arrangement.mergedInto(WIND)).toEqual([RAIN])
  })

  it('has nothing to split for a sound alone in its channel', () => {
    const arrangement = piece()
    const before = arrangement.serialize()
    expect(arrangement.splitChannel(RAIN)).toEqual([])
    expect(arrangement.serialize()).toBe(before)
    expect(arrangement.snapshot.canUndo).toBe(true)
  })
})

describe('a merged channel in a saved piece', () => {
  it('is written with every stroke on its own sound, and only the entry saying what is merged', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    const saved = parseScore(arrangement.serialize())
    expect(clipIds(saved, RAIN).sort()).toEqual(['r1', 'r2'])
    expect(clipIds(saved, PIANO)).toEqual(['p1'])
    expect(saved.meta?.[CHANNELS_META]).toEqual({ 'brush-7': 'brush-8' })
    expect(validateScore(saved)).toEqual([])
    // Read as it is, as a build that knows nothing of merged channels reads it: each stroke is the sound it was.
    const { [CHANNELS_META]: _unknown, ...meta } = saved.meta ?? {}
    expect(strokesOf({ ...saved, meta }).map((entry) => [entry.id, entry.sampleId]).sort()).toEqual([
      ['p1', PIANO],
      ['r1', RAIN],
      ['r2', RAIN],
      ['w1', WIND],
    ])
  })

  it('opens with the strokes back on their channel, and saves the same again', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    const saved = arrangement.serialize()
    const opened = new Arrangement(parseScore(saved))
    expect(clipIds(opened.score, RAIN)).toEqual([])
    expect(clipIds(opened.score, PIANO).sort()).toEqual(['p1', 'r1', 'r2'])
    expect(opened.strokes.map((entry) => [entry.id, entry.sampleId]).sort()).toEqual(
      arrangement.strokes.map((entry) => [entry.id, entry.sampleId]).sort(),
    )
    expect(opened.serialize()).toBe(saved)
    // Opening it is not an edit to undo.
    expect(opened.snapshot.canUndo).toBe(false)
    const replaced = new Arrangement()
    replaced.replace(parseScore(saved))
    expect(clipIds(replaced.score, PIANO).sort()).toEqual(['p1', 'r1', 'r2'])
  })

  it('keeps the merge when a session gives a sound another id, since the entry names tracks', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    const saved = parseScore(arrangement.serialize())
    // Opened where 7 and 8 are taken by other sounds: the session's own are renumbered.
    const renumbered = parseScore(
      renumberSounds(saved, new Map([
        [RAIN, 70],
        [PIANO, 80],
      ])),
    )
    expect(renumbered.meta?.[CHANNELS_META]).toEqual({ 'brush-70': 'brush-80' })
    const opened = new Arrangement(renumbered)
    expect(channelOf(opened.score, 70)).toBe(80)
    expect(clipIds(opened.score, 80).sort()).toEqual(['p1', 'r1', 'r2'])
    expect(opened.strokes.map((entry) => [entry.id, entry.sampleId]).sort()).toEqual([
      ['p1', 80],
      ['r1', 70],
      ['r2', 70],
      ['w1', WIND],
    ])
  })

  it('writes a piece with nothing merged exactly as before', () => {
    const arrangement = piece()
    expect(withChannelsSaved(arrangement.score)).toBe(arrangement.score)
  })

  it('leaves a clip where it is when its sound has no track to go back to', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    const score = arrangement.score
    const without: Score = { ...score, tracks: score.tracks.filter((entry) => entry.id !== 'brush-7') }
    expect(clipIds(withChannelsSaved(without), PIANO).sort()).toEqual(['p1', 'r1', 'r2'])
  })
})

describe('reading the merged channels', () => {
  const withChannels = (channels: unknown): Score => {
    const arrangement = piece()
    return { ...arrangement.score, meta: { ...arrangement.score.meta, [CHANNELS_META]: channels as never } }
  }

  it('follows a chain to its end and drops a ring', () => {
    expect([...channelsOf(withChannels({ 'brush-7': 'brush-8', 'brush-8': 'brush-9' }))]).toEqual([
      [RAIN, WIND],
      [PIANO, WIND],
    ])
    expect([...channelsOf(withChannels({ 'brush-7': 'brush-8', 'brush-8': 'brush-7' }))]).toEqual([])
  })

  it('reads nothing from what is no list of tracks', () => {
    expect([...channelsOf(withChannels(['brush-7']))]).toEqual([])
    expect([...channelsOf(withChannels({ 'brush-7': 3, synth: 'brush-8', 'brush-9': 'input' }))]).toEqual([])
  })

  it('leaves a sound on its own track when the channel it names is not there', () => {
    const score = withChannels({ 'brush-7': 'brush-404' })
    expect(channelOf(score, RAIN)).toBe(RAIN)
    const arrangement = new Arrangement(score)
    expect(clipIds(arrangement.score, RAIN).sort()).toEqual(['r1', 'r2'])
  })

  it('tells the sound of a clip from the audio it names', () => {
    const sounds = new Set([RAIN, PIANO])
    expect(clipSoundId({ sourceId: '8' }, PIANO, sounds)).toBe(PIANO)
    expect(clipSoundId({ sourceId: '7' }, PIANO, sounds)).toBe(RAIN)
    // A sound the piece has no track for, and what is no sample id, stay the track's.
    expect(clipSoundId({ sourceId: '9' }, PIANO, sounds)).toBe(PIANO)
    expect(clipSoundId({ sourceId: 'take' }, PIANO, sounds)).toBe(PIANO)
  })
})

describe('what follows the channel a sound plays through', () => {
  it('fades the fader of a channel once for all the layers merged into it', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    const ops = layerFadeOps(arrangement, [RAIN, PIANO, WIND], 6)
    expect(ops.map((op) => (op.type === 'strip.set' ? op.owner : op.type))).toEqual(['brush-8', 'brush-9'])
  })

  it('enters a stroke afresh when it changes track', () => {
    const arrangement = piece()
    const edits = new StrokeEdits(arrangement.score)
    arrangement.mergeChannel(RAIN, PIANO)
    expect(edits.changed(arrangement.score).sort((a, b) => a.clipId.localeCompare(b.clipId))).toEqual([
      { clipId: 'r1', sampleId: RAIN },
      { clipId: 'r2', sampleId: RAIN },
    ])
    expect(edits.changed(arrangement.score)).toEqual([])
  })

  it('renders the strokes of a merged sound with its own audio, and says when it has none', () => {
    const arrangement = piece()
    arrangement.mergeChannel(RAIN, PIANO)
    const clips = track(arrangement.score, PIANO).clips as Clip[]
    const sounds = new Set([RAIN, PIANO, WIND])
    const soundOf = (clip: Clip) => clipSoundId(clip, PIANO, sounds)
    const buffer = {} as AudioBuffer

    const loaded = playedVariants(PIANO, clips, (sampleId) => (sampleId === RAIN ? buffer : null), soundOf)
    expect(loaded.clips.map((clip) => [clip.id, clip.sourceId]).sort()).toEqual([
      ['p1', '8'],
      ['r1', '7'],
      ['r2', '7'],
    ])
    expect(loaded.variants).toEqual([{ sampleId: RAIN, buffer }])
    expect(loaded.missing).toEqual([])

    // Not decoded: its strokes still name it, and are not played as the channel's own sound.
    const waiting = playedVariants(PIANO, clips, () => null, soundOf)
    expect(waiting.clips.find((clip) => clip.id === 'r1')?.sourceId).toBe('7')
    expect(waiting.missing).toEqual([RAIN])
    const brush = (sampleId: number, part: Partial<MixState['brushes'][number]>) =>
      ({ sampleId, buffer, clips: [], automation: [], effects: [], ...part }) as MixState['brushes'][number]
    const mix = {
      brushes: [brush(RAIN, { buffer: null }), brush(PIANO, { clips: waiting.clips, missing: waiting.missing })],
    } as MixState
    expect(undecodedSamples(mix)).toEqual([RAIN])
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
