import { describe, expect, it } from 'vitest'

import { validateScore, type Score, type ScoreAudioTrack, type ScoreDevice } from '@kieranklaassen/live-mix'

import { isLaidDesk } from '@/audio/desk-strip'
import { desksHere } from '@/audio/desks'
import { Arrangement } from './arrangement'
import { strokePlace } from './paint-depth'
import { automationDb, regionToClip } from './regions-to-clips'
import {
  MERGE_CUT_FADE_SEC,
  MERGE_LIES_OVER,
  MERGE_LOADING,
  MERGE_NEEDS_SOUND,
  MERGE_NEEDS_TWO,
  MERGE_SET_BACK,
  joinOps,
  mergeNote,
  mergedField,
  planMerge,
  sitsClear,
  type MergePlan,
} from './stroke-merge'
import { clipEndSec, effectiveFades } from './timeline-clips'
import { LOOP_LENGTH_SEC, ROOM_ROWS, createSampleRegion, type SampleRegion } from './timeline-model'

const RAIN = 7
const PIANO = 8
const WIND = 9
const TAKE = 3_000_000_001

const NAMES: Record<number, string> = { [RAIN]: 'Rain', [PIANO]: 'Piano', [WIND]: 'Wind', [TAKE]: 'Merged 1' }

/** A stroke of four seconds on row 6, two rows tall, unless `extra` says otherwise. */
function stroke(sampleId: number, id: string, startSec: number, extra: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({
      sampleId,
      name: NAMES[sampleId],
      url: `/${sampleId}.wav`,
      startSec,
      sourceDurationSec: 10,
      row: 6,
    }),
    id,
    durationSec: 4,
    ...extra,
  }
}

function piece(strokes: readonly SampleRegion[]): Arrangement {
  const arrangement = new Arrangement()
  for (const sampleId of new Set(strokes.map((each) => each.sampleId))) {
    arrangement.ensureSound({ sampleId, name: NAMES[sampleId], url: `/${sampleId}.wav`, colour: 1 })
  }
  arrangement.commit(strokes, 'Paint')
  return arrangement
}

function track(score: Score, sampleId: number): ScoreAudioTrack {
  const found = score.tracks.find((candidate) => candidate.id === `brush-${sampleId}`)
  if (!found || found.kind !== 'audio') throw new Error(`no brush track for ${sampleId}`)
  return found
}

const feeds = (score: Score, sampleId: number) => {
  const { destination } = track(score, sampleId)
  return destination.kind === 'group' ? destination.id : 'master'
}

function effect(arrangement: Arrangement, owner: string, device: Partial<ScoreDevice> & { id: string; deviceId: string }) {
  arrangement.document.apply({ type: 'device.add', owner, device: { params: {}, bypass: false, ...device } })
  arrangement.document.endGesture()
}

function set(arrangement: Arrangement, owner: string, param: 'level' | 'pan', value: number) {
  arrangement.document.apply({ type: 'strip.set', owner, param, value })
  arrangement.document.endGesture()
}

interface Asked {
  depth?: number
  /** Channels of each sound's audio; two unless named. */
  channels?: Record<number, number | null>
  /** The ids that are selected; every stroke unless named. */
  ids?: readonly string[]
}

function plan(arrangement: Arrangement, asked: Asked = {}) {
  const wanted = asked.ids ? new Set(asked.ids) : null
  return planMerge({
    selected: arrangement.strokes.filter((each) => !wanted || wanted.has(each.id)),
    strokes: arrangement.strokes,
    score: arrangement.score,
    depth: asked.depth ?? 1,
    channelsOf: (each) => (asked.channels && each.sampleId in asked.channels ? asked.channels[each.sampleId] : 2),
  })
}

function made(arrangement: Arrangement, asked: Asked = {}): MergePlan {
  const outcome = plan(arrangement, asked)
  if (!outcome.ok) throw new Error(outcome.why)
  return outcome
}

const take = (durationSec: number) => ({ sampleId: TAKE, name: NAMES[TAKE], url: 'take:1', durationSec })

describe('what a merge takes', () => {
  it('needs two strokes', () => {
    expect(plan(piece([stroke(RAIN, 'a', 2)]))).toEqual({ ok: false, why: MERGE_NEEDS_TWO })
    expect(plan(piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8)]), { ids: ['a'] })).toEqual({ ok: false, why: MERGE_NEEDS_TWO })
  })

  it('needs two that sound: a muted stroke is not merged', () => {
    const arrangement = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8, { muted: true })])
    expect(plan(arrangement)).toEqual({ ok: false, why: MERGE_NEEDS_SOUND })
  })

  it('waits for the audio of every part', () => {
    const loading = piece([stroke(RAIN, 'a', 2), stroke(PIANO, 'b', 8)])
    expect(plan(loading, { channels: { [PIANO]: null } })).toEqual({ ok: false, why: MERGE_LOADING })
    const undecoded = piece([stroke(RAIN, 'a', 2), stroke(PIANO, 'b', 8, { sourceDurationSec: null })])
    expect(plan(undecoded)).toEqual({ ok: false, why: MERGE_LOADING })
  })

  it('leaves the muted strokes of a selection where they are', () => {
    const arrangement = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'm', 20, { muted: true }), stroke(RAIN, 'b', 8)])
    const merge = made(arrangement)
    expect(merge.parts.map((each) => each.id)).toEqual(['a', 'b'])
    expect(merge.left.map((each) => each.id)).toEqual(['m'])
  })

  it('spans from the start of the first part to the end of the last, whatever order they were picked in', () => {
    const arrangement = piece([stroke(RAIN, 'late', 12, { durationSec: 3 }), stroke(RAIN, 'early', 2, { durationSec: 6 })])
    const merge = made(arrangement)
    expect(merge.parts.map((each) => each.id)).toEqual(['early', 'late'])
    expect(merge.startSec).toBe(2)
    expect(merge.spanSec).toBe(13)
  })
})

describe('strokes of one sound on one line', () => {
  const arrangement = () => piece([stroke(RAIN, 'a', 2, { durationSec: 6 }), stroke(RAIN, 'b', 6, { durationSec: 6, gainDb: -3 })])

  it('keeps the place and the channel live', () => {
    const merge = made(arrangement())
    expect(merge).toMatchObject({ place: 'kept', channel: 'joined', join: RAIN, through: 'nothing', tail: false, anyRow: false })
    expect(merge.lines).toEqual([{ row: 6, rows: 2, gainDb: 0 }])
  })

  it('renders each part dry, in the middle, at its own level, from second 0', () => {
    const merge = made(arrangement())
    expect(merge.sounds).toHaveLength(1)
    const [first, second] = merge.sounds[0].clips
    expect(first).toMatchObject({ id: 'a', startSec: 0, durationSec: 6, pan: 0, gainDb: 0 })
    expect(second).toMatchObject({ id: 'b', startSec: 4, durationSec: 6, pan: 0, gainDb: -3 })
    // No place: nothing taken off the top, nothing sent into the room.
    for (const clip of merge.sounds[0].clips) {
      expect(clip.lowpassHz).toBeUndefined()
      expect(clip.spaceDb).toBeUndefined()
    }
  })

  it('has the cross-fade of the two in the audio', () => {
    const [first, second] = made(arrangement()).sounds[0].clips
    expect(first.fadeOutSec).toBe(2)
    expect(second.fadeInSec).toBe(2)
  })

  it('does not print a size the merged stroke still has', () => {
    const tall = piece([stroke(RAIN, 'a', 2, { rows: 4 }), stroke(RAIN, 'b', 8, { rows: 4 })])
    const merge = made(tall)
    expect(merge.lines).toEqual([{ row: 6, rows: 4, gainDb: 0 }])
    expect(merge.sounds[0].clips.map((clip) => clip.gainDb)).toEqual([0, 0])
  })

  it('is one channel of audio when every part is', () => {
    expect(made(arrangement(), { channels: { [RAIN]: 1 } }).mono).toBe(true)
    expect(made(arrangement()).mono).toBe(false)
  })

  it('plays on every pass and holds the first chord: chance and turns are not in the render', () => {
    const chancy = piece([stroke(RAIN, 'a', 2, { chance: 0.5 }), stroke(RAIN, 'b', 8)])
    const clips = made(chancy).sounds[0].clips
    expect(clips.every((clip) => !('chance' in clip) && !('turns' in clip))).toBe(true)
  })

  it('carries the level lines of the parts on the render\'s clock', () => {
    const drawn = piece([
      stroke(RAIN, 'a', 2, { automation: [[0, 1], [1, 0.5]] }),
      stroke(RAIN, 'b', 8),
    ])
    const { automation } = made(drawn).sounds[0]
    expect(automation.length).toBeGreaterThan(0)
    expect(automation[0].timeSec).toBe(0)
    expect(Math.max(...automation.map((point) => point.timeSec))).toBeLessThanOrEqual(4.1)
  })
})

describe('a level line on a stroke of the sound that is not merged', () => {
  it('is in the render where it lies over the parts: a sound has one lane for all its strokes', () => {
    // `x` is not selected. Its line holds the rain at half from second 0 to second 4, and `a` starts under it.
    const drawn = piece([
      stroke(RAIN, 'x', 0, { row: 12, automation: [[0, 0.5], [1, 0.5]] }),
      stroke(RAIN, 'a', 2),
      stroke(RAIN, 'b', 8),
    ])
    const { automation } = made(drawn, { ids: ['a', 'b'] }).sounds[0]
    // The render starts at second 2, part of the way along the line: it opens on the line's level there,
    expect(automation[0]).toEqual({ timeSec: 0, value: automationDb(0.5), curve: 'linear' })
    // holds it for the two seconds `x` has left, and is back at unity once `x` is over.
    expect(automation.at(-2)).toMatchObject({ timeSec: 2, value: automationDb(0.5) })
    expect(automation.at(-1)).toMatchObject({ value: 0, curve: 'step' })
    expect(automation.at(-1)!.timeSec).toBeCloseTo(2.02, 9)
  })

  it('is no part of it once it is over before the merge starts, or lies on another sound', () => {
    const over = piece([
      stroke(RAIN, 'x', 0, { row: 12, durationSec: 1, automation: [[0, 0.5], [1, 0.5]] }),
      stroke(WIND, 'w', 2, { row: 14, automation: [[0, 0.2], [1, 0.2]] }),
      stroke(RAIN, 'a', 2),
      stroke(RAIN, 'b', 8),
    ])
    expect(made(over, { ids: ['a', 'b'] }).sounds[0].automation).toEqual([])
  })
})

describe('strokes on two lines', () => {
  const arrangement = () => piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8, { row: 14 })])

  it('prints each place and puts the merged stroke in front', () => {
    const merge = made(arrangement())
    expect(merge).toMatchObject({ place: 'printed', channel: 'joined', through: 'nothing', tail: true, mono: false })
    expect(merge.lines).toEqual([
      { row: 0, rows: 2, gainDb: 0 },
      { row: 0, rows: 1, gainDb: 6 },
    ])
  })

  it('renders each part as the field plays it', () => {
    const field = arrangement()
    const merge = made(field)
    const [a, b] = field.strokes
    expect(merge.sounds[0].clips).toEqual([
      { ...regionToClip(a, a, 1), startSec: 0 },
      { ...regionToClip(b, b, 1), startSec: 6 },
    ])
    expect(merge.sounds[0].clips[1].lowpassHz).toBe(strokePlace(b, 1).lowpassHz)
  })

  it('counts two sizes on one row as two lines', () => {
    const sizes = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8, { rows: 4 })])
    expect(made(sizes).place).toBe('printed')
  })

  it('is one channel never: a place spreads the parts', () => {
    expect(made(arrangement(), { channels: { [RAIN]: 1 } }).mono).toBe(false)
  })
})

describe('a flat field', () => {
  it('keeps the place live on any lines, with each size in the audio', () => {
    const arrangement = piece([stroke(RAIN, 'a', 2, { row: 9, rows: 4 }), stroke(RAIN, 'b', 8, { row: 3 })])
    const merge = made(arrangement, { depth: 0 })
    expect(merge).toMatchObject({ place: 'kept', tail: false, anyRow: true })
    expect(merge.lines).toEqual([{ row: 3, rows: 2, gainDb: 0 }])
    expect(merge.sounds[0].clips.map((clip) => [clip.id, clip.gainDb, clip.pan])).toEqual([
      ['a', 6, 0],
      ['b', 0, 0],
    ])
  })

  it('is no lower than a stroke of the usual size has room for: parts on the last row are merged onto the last two', () => {
    const last = ROOM_ROWS - 1
    const field = piece([stroke(RAIN, 'a', 2, { row: last, rows: 1 }), stroke(PIANO, 'b', 8, { row: last, rows: 1 })])
    // A pan on one channel: the channels are printed and the sizes are in the audio, so the stroke is two rows tall.
    set(field, 'brush-8', 'pan', -0.4)
    const merge = made(field, { depth: 0 })
    expect(merge.lines).toEqual([{ row: ROOM_ROWS - 2, rows: 2, gainDb: 0 }])
    const written = mergedField(merge, take(40), field.strokes, LOOP_LENGTH_SEC)
    expect(written.stroke.row + written.stroke.rows).toBeLessThanOrEqual(ROOM_ROWS)
    // The field holds it where it was put: nothing moves it as it is written.
    field.commit(written.strokes, 'Merge strokes')
    expect(field.strokes.find((each) => each.id === written.stroke.id)).toMatchObject({ row: written.stroke.row, rows: written.stroke.rows })
  })

  it('stays on the line of its parts where they share one', () => {
    const arrangement = piece([stroke(RAIN, 'a', 2, { rows: 4 }), stroke(RAIN, 'b', 8, { rows: 4 })])
    const merge = made(arrangement, { depth: 0 })
    expect(merge.lines).toEqual([{ row: 6, rows: 4, gainDb: 0 }])
    expect(merge.sounds[0].clips.map((clip) => clip.gainDb)).toEqual([0, 0])
  })
})

describe('strokes of two sounds', () => {
  const arrangement = () => piece([stroke(RAIN, 'a', 2), stroke(PIANO, 'b', 8)])

  it('prints the channels, and keeps the place where they only set levels', () => {
    const field = arrangement()
    set(field, 'brush-7', 'level', 0.5)
    const merge = made(field)
    expect(merge).toMatchObject({ place: 'kept', channel: 'printed', join: null, through: 'channel', tail: false })
    expect(merge.sounds.map((sound) => sound.sampleId)).toEqual([RAIN, PIANO])
  })

  it('prints the place too once a channel has a pan', () => {
    const field = arrangement()
    set(field, 'brush-8', 'pan', -0.4)
    expect(made(field)).toMatchObject({ place: 'printed', channel: 'printed', tail: true })
  })

  it('prints the place too once a channel has an effect that is on', () => {
    const field = arrangement()
    effect(field, 'brush-7', { id: 'fx', deviceId: 'lowpass' })
    expect(made(field).place).toBe('printed')
    const bypassed = arrangement()
    effect(bypassed, 'brush-7', { id: 'fx', deviceId: 'lowpass', bypass: true })
    expect(made(bypassed).place).toBe('kept')
  })

  it('takes the strip of the desk the mix is on for no effect: it is not in the audio, and the merged stroke has its own', () => {
    const field = arrangement()
    field.setDesk(desksHere()[0])
    expect(track(field.score, RAIN).strip.inserts.filter(isLaidDesk)).toHaveLength(1)
    expect(made(field)).toMatchObject({ place: 'kept', channel: 'printed', tail: false })
  })

  it('pans one channel and two by different laws, so prints a place off the middle that has both', () => {
    const field = arrangement()
    expect(strokePlace(field.strokes[0], 1).pan).not.toBe(0)
    expect(made(field, { channels: { [RAIN]: 1 } }).place).toBe('printed')
    expect(made(field, { channels: { [RAIN]: 1, [PIANO]: 1 } })).toMatchObject({ place: 'kept', mono: true })
    // In front a stroke sits in the middle, and there the two laws agree.
    const front = piece([stroke(RAIN, 'a', 2, { row: 0 }), stroke(PIANO, 'b', 8, { row: 0 })])
    expect(strokePlace(front.strokes[0], 1).pan).toBe(0)
    expect(made(front, { channels: { [RAIN]: 1 } })).toMatchObject({ place: 'kept', mono: false })
  })

  it('keeps one channel live when the two sounds were merged into one', () => {
    const field = arrangement()
    expect(field.mergeChannel(RAIN, PIANO)).toBe(true)
    effect(field, 'channel-8', { id: 'fx', deviceId: 'lowpass' })
    const merge = made(field)
    // Each sound's own track is rendered; the bus they feed stays on the mixer, effect and all.
    expect(merge).toMatchObject({ place: 'kept', channel: 'joined', join: PIANO, through: 'track' })
  })
})

describe('strokes that are not merged', () => {
  it('have their cross-fades with the parts in the audio, and keep their own side of them', () => {
    // The wind comes in under the first rain and is over before the second ends.
    const field = piece([stroke(RAIN, 'a', 2, { durationSec: 6 }), stroke(RAIN, 'b', 12), stroke(WIND, 'w', 6)])
    const merge = made(field, { ids: ['a', 'b'] })
    expect(merge.sounds[0].clips[0].fadeOutSec).toBe(2)
    expect(merge.held).toEqual(new Map([['w', { fadeInSec: 2, fadeOutSec: 0 }]]))
    // It lies inside the span, so the merged stroke cross-fades with nothing on the line.
    expect(merge.place).toBe('kept')
    const written = mergedField(merge, take(14.005), field.strokes, LOOP_LENGTH_SEC)
    expect(written.strokes.find((each) => each.id === 'w')).toMatchObject({ fadeInSec: 2, fadeOutSec: 0 })
    expect(effectiveFades(written.strokes).get(written.stroke.id)).toEqual({ fadeInSec: 0, fadeOutSec: 0 })
    expect(written).toMatchObject({ back: 0, over: false })
  })

  it('keep a cross-fade with another stroke that stays as the field\'s to give: only the end a part faded is written', () => {
    // On one row: the first rain, the wind `s` over its end, and the wind `t` over the end of `s`. The second rain is elsewhere.
    const field = piece([
      stroke(RAIN, 'a', 0),
      stroke(WIND, 's', 3, { durationSec: 6 }),
      stroke(WIND, 't', 8),
      stroke(RAIN, 'b', 20, { row: 12 }),
    ])
    // `s` comes in over one second of `a`, and goes out over one second of `t`.
    expect(effectiveFades(field.strokes).get('s')).toEqual({ fadeInSec: 1, fadeOutSec: 1 })
    const merge = made(field, { ids: ['a', 'b'] })
    // Its fade in was from a part, and is held. Its fade out is from `t`, which stays, and is not written.
    expect(merge.held).toEqual(new Map([['s', { fadeInSec: 1, fadeOutSec: 0 }]]))
    const written = mergedField(merge, take(30), field.strokes, LOOP_LENGTH_SEC)
    const kept = written.strokes.find((each) => each.id === 's')!
    expect(kept).toMatchObject({ fadeInSec: 1, fadeOutSec: 0 })
    // It sounds as it did,
    expect(effectiveFades(written.strokes).get('s')).toEqual({ fadeInSec: 1, fadeOutSec: 1 })
    // and with `t` taken away later it ends as it is, with no fade left behind.
    expect(effectiveFades(written.strokes.filter((each) => each.id !== 't')).get('s')).toEqual({ fadeInSec: 1, fadeOutSec: 0 })
    // `t` had no fade from a part.
    expect(written.strokes.find((each) => each.id === 't')).toBe(field.strokes.find((each) => each.id === 't'))
  })

  it('keep a fade of their own that is longer than the one a part gave them', () => {
    const field = piece([stroke(RAIN, 'a', 0), stroke(WIND, 's', 3, { durationSec: 6, fadeOutSec: 2.5 }), stroke(RAIN, 'b', 20, { row: 12 })])
    const merge = made(field, { ids: ['a', 'b'] })
    expect(merge.held).toEqual(new Map([['s', { fadeInSec: 1, fadeOutSec: 2.5 }]]))
    const written = mergedField(merge, take(30), field.strokes, LOOP_LENGTH_SEC)
    expect(written.strokes.find((each) => each.id === 's')).toMatchObject({ fadeInSec: 1, fadeOutSec: 2.5 })
  })

  it('send the merged stroke to the front when one of them crosses the end of the line', () => {
    const field = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 12), stroke(WIND, 'w', 14, { durationSec: 6 })])
    const merge = made(field, { ids: ['a', 'b'] })
    expect(merge.place).toBe('printed')
    expect(merge.sounds[0].clips[1].fadeOutSec).toBe(2)
    expect(merge.held.get('w')).toEqual({ fadeInSec: 2, fadeOutSec: 0 })
  })

  it('count when they are muted: the field cross-fades with a muted stroke too', () => {
    const field = piece([stroke(RAIN, 'a', 2, { durationSec: 6 }), stroke(RAIN, 'm', 6, { muted: true }), stroke(RAIN, 'b', 16)])
    const merge = made(field)
    expect(merge.sounds[0].clips[0].fadeOutSec).toBe(2)
    expect(merge.place).toBe('kept')
  })

  it('are left as they are when no part gave them a fade', () => {
    const field = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 12), stroke(WIND, 'w', 20, { row: 12 })])
    const merge = made(field, { ids: ['a', 'b'] })
    expect(merge.held.size).toBe(0)
    const written = mergedField(merge, take(14.005), field.strokes, LOOP_LENGTH_SEC)
    expect(written.strokes.find((each) => each.id === 'w')).toBe(field.strokes.find((each) => each.id === 'w'))
  })
})

describe('sitting clear of the other strokes', () => {
  const others = [stroke(WIND, 'w', 10)]

  it('is so on other rows, apart in time, and inside or around a stroke', () => {
    expect(sitsClear(others, stroke(RAIN, 'x', 12, { row: 10 }))).toBe(true)
    expect(sitsClear(others, stroke(RAIN, 'x', 20))).toBe(true)
    expect(sitsClear(others, stroke(RAIN, 'x', 11, { durationSec: 2 }))).toBe(true)
    expect(sitsClear(others, stroke(RAIN, 'x', 8, { durationSec: 10 }))).toBe(true)
  })

  it('is not so across the start or the end of a stroke on its rows', () => {
    expect(sitsClear(others, stroke(RAIN, 'x', 12))).toBe(false)
    expect(sitsClear(others, stroke(RAIN, 'x', 8))).toBe(false)
    expect(sitsClear(others, stroke(RAIN, 'x', 12, { row: 7 }))).toBe(false)
  })
})

describe('the field once a merge is written', () => {
  it('has one stroke of the take where the parts were, exactly as long as they were', () => {
    const field = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8), stroke(WIND, 'w', 20, { row: 12 })])
    const merge = made(field, { ids: ['a', 'b'] })
    const written = mergedField(merge, take(10.005), field.strokes, LOOP_LENGTH_SEC)
    expect(written.strokes.map((each) => each.id)).toEqual(['w', written.stroke.id])
    expect(written.stroke).toMatchObject({
      sampleId: TAKE,
      name: 'Merged 1',
      startSec: 2,
      durationSec: 10,
      sourceDurationSec: 10.005,
      row: 6,
      rows: 2,
      gainDb: 0,
      fadeInSec: 0,
      fadeOutSec: 0,
      fixedLength: true,
    })
  })

  it('is as long as the take with its tail where the place is printed', () => {
    const field = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8, { row: 14 })])
    const written = mergedField(made(field), take(13.2), field.strokes, LOOP_LENGTH_SEC)
    expect(written.stroke).toMatchObject({ startSec: 2, durationSec: 13.2, row: 0, rows: 2, gainDb: 0, fadeOutSec: 0 })
  })

  it('cuts a tail at the end of the loop, on a fade', () => {
    const field = piece([stroke(RAIN, 'a', 20), stroke(RAIN, 'b', 26, { row: 14 })])
    const merge = made(field)
    expect(merge.spanSec).toBe(10)
    const short = mergedField(merge, take(10.5), field.strokes, 31).stroke
    expect(short.durationSec).toBe(10.5)
    expect(short.fadeOutSec).toBe(0)
    const cut = mergedField(merge, take(16), field.strokes, 31).stroke
    expect(clipEndSec(cut)).toBe(31)
    expect(cut.fadeOutSec).toBe(1)
    const long = mergedField(merge, take(40), field.strokes, 40).stroke
    expect(long.fadeOutSec).toBe(MERGE_CUT_FADE_SEC)
  })

  it('sits one row tall in front, its level made up, when the usual two rows are not clear', () => {
    // On the second row, and still sounding when the merged stroke has ended.
    const field = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8, { row: 14 }), stroke(WIND, 'w', 10, { row: 1, rows: 1, durationSec: 10 })])
    const written = mergedField(made(field, { ids: ['a', 'b'] }), take(12), field.strokes, LOOP_LENGTH_SEC)
    expect(written.stroke).toMatchObject({ row: 0, rows: 1, gainDb: 6 })
    expect(written).toMatchObject({ back: 0, over: false })
  })

  it('sits on the first open line behind the front, its level made up, when the front is taken', () => {
    const field = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8, { row: 14 }), stroke(WIND, 'w', 10, { row: 0, durationSec: 10 })])
    const written = mergedField(made(field, { ids: ['a', 'b'] }), take(12), field.strokes, LOOP_LENGTH_SEC)
    expect(written.stroke).toMatchObject({ row: 2, rows: 2 })
    expect(written.stroke.gainDb).toBeCloseTo(-strokePlace({ row: 2, rows: 2 }, 1).levelDb, 5)
    expect(written).toMatchObject({ back: 2, over: false })
    // What the engine is told comes to the level in the audio, as in front.
    expect(regionToClip(written.stroke, written.stroke, 1).gainDb).toBeCloseTo(0, 5)
  })

  it('lies over what is there when no line is open, and says so', () => {
    const wall = Array.from({ length: ROOM_ROWS / 2 }, (_, index) => stroke(WIND, `w${index}`, 10, { row: index * 2, durationSec: 10 }))
    const field = piece([stroke(RAIN, 'a', 2, { row: 0 }), stroke(RAIN, 'b', 4, { row: 2 }), ...wall])
    const merge = made(field, { ids: ['a', 'b'] })
    const written = mergedField(merge, take(12), field.strokes, LOOP_LENGTH_SEC)
    expect(written.stroke).toMatchObject({ row: 0, rows: 2, gainDb: 0 })
    expect(written).toMatchObject({ back: 0, over: true })
  })

  it('takes any open row in a flat field', () => {
    const field = piece([
      stroke(RAIN, 'a', 2, { row: 0 }),
      stroke(RAIN, 'b', 8, { row: 4 }),
      stroke(WIND, 'w', 10, { row: 0, durationSec: 10 }),
    ])
    const merge = made(field, { ids: ['a', 'b'], depth: 0 })
    const written = mergedField(merge, take(10.005), field.strokes, LOOP_LENGTH_SEC)
    expect(written.stroke).toMatchObject({ row: 2, rows: 2, gainDb: 0 })
    expect(written).toMatchObject({ back: 0, over: false })
  })

  it('goes by the field as it stands when it is written', () => {
    const field = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8)])
    const merge = made(field)
    // Painted while the audio was being made.
    const later = [...field.strokes, stroke(WIND, 'new', 20, { row: 12 })]
    const written = mergedField(merge, take(10.005), later, LOOP_LENGTH_SEC)
    expect(written.strokes.map((each) => each.id)).toEqual(['new', written.stroke.id])
  })
})

describe('the channel a merged take plays through', () => {
  const merged = (field: Arrangement, asked: Asked = {}) => {
    const merge = made(field, asked)
    field.ensureSound({ sampleId: TAKE, name: NAMES[TAKE], url: 'take:1', colour: 2 })
    const written = mergedField(merge, take(10.005), field.strokes, LOOP_LENGTH_SEC)
    field.commit(written.strokes, 'Merge strokes', joinOps(field.score, merge, TAKE))
    return merge
  }

  it('is a channel of its own where the channels are printed', () => {
    const field = piece([stroke(RAIN, 'a', 2), stroke(PIANO, 'b', 8)])
    const merge = made(field)
    field.ensureSound({ sampleId: TAKE, name: NAMES[TAKE], url: 'take:1', colour: 2 })
    expect(joinOps(field.score, merge, TAKE)).toEqual([])
  })

  it('is the one channel its parts shared: the two sounds feed a bus that has the strip', () => {
    const field = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8)])
    set(field, 'brush-7', 'level', 0.5)
    effect(field, 'brush-7', { id: 'fx', deviceId: 'lowpass' })
    merged(field)
    const { score } = field
    expect(validateScore(score)).toEqual([])
    expect([feeds(score, RAIN), feeds(score, TAKE)]).toEqual(['channel-7', 'channel-7'])
    const bus = score.groups.find((group) => group.id === 'channel-7')
    expect(bus?.strip.level).toBe(0.5)
    expect(bus?.strip.inserts.map((device) => device.deviceId)).toContain('lowpass')
    expect(field.strokes.map((each) => each.sampleId)).toEqual([TAKE])
  })

  it('joins a channel that is merged already', () => {
    const field = piece([stroke(RAIN, 'a', 2), stroke(PIANO, 'b', 8)])
    expect(field.mergeChannel(RAIN, PIANO)).toBe(true)
    merged(field)
    const { score } = field
    expect(validateScore(score)).toEqual([])
    expect([feeds(score, RAIN), feeds(score, PIANO), feeds(score, TAKE)]).toEqual(['channel-8', 'channel-8', 'channel-8'])
  })

  it('is one step to take back, strokes and channel together', () => {
    const field = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8), stroke(WIND, 'w', 4)])
    const before = field.score
    merged(field, { ids: ['a', 'b'] })
    expect(field.strokes.map((each) => each.id)).toHaveLength(2)
    expect(field.undo()).toBe(true)
    expect(field.strokes.map((each) => each.id)).toEqual(['a', 'b', 'w'])
    expect(field.strokes.find((each) => each.id === 'w')).toMatchObject({ fadeInSec: 0, fadeOutSec: 0 })
    expect(feeds(field.score, RAIN)).toBe(feeds(before, RAIN))
    expect(field.score.groups.map((group) => group.id)).toEqual(before.groups.map((group) => group.id))
  })
})

describe('what is said of a merge', () => {
  it('says how many strokes went into what', () => {
    const field = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8)])
    expect(mergeNote(made(field), 'Merged 1')).toBe('Merged 2 strokes into "Merged 1".')
  })

  it('says what of them is in the audio', () => {
    const lines = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8, { row: 14 })])
    expect(mergeNote(made(lines), 'Merged 1')).toBe('Merged 2 strokes into "Merged 1". Their places on the field are in its audio.')
    const sounds = piece([stroke(RAIN, 'a', 2), stroke(PIANO, 'b', 8)])
    expect(mergeNote(made(sounds), 'Merged 1')).toBe('Merged 2 strokes into "Merged 1". Their channels are in its audio.')
    const both = piece([stroke(RAIN, 'a', 2), stroke(PIANO, 'b', 8, { row: 14 })])
    expect(mergeNote(made(both), 'Merged 1')).toBe(
      'Merged 2 strokes into "Merged 1". Their places on the field and their channels are in its audio.',
    )
  })

  it('says which strokes stayed, and where the merged one is not quite its parts', () => {
    const field = piece([stroke(RAIN, 'a', 2), stroke(RAIN, 'b', 8), stroke(RAIN, 'm', 20, { muted: true })])
    const merge = made(field)
    expect(mergeNote(merge, 'Merged 1')).toBe('Merged 2 strokes into "Merged 1". The muted stroke stayed.')
    expect(mergeNote(merge, 'Merged 1', { back: 2, over: false })).toBe(
      `Merged 2 strokes into "Merged 1". The muted stroke stayed. ${MERGE_SET_BACK}`,
    )
    expect(mergeNote(merge, 'Merged 1', { back: 0, over: true })).toBe(
      `Merged 2 strokes into "Merged 1". The muted stroke stayed. ${MERGE_LIES_OVER}`,
    )
  })
})
