import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  emptyPerformSet,
  parseScore,
  serializeScore,
  type JsonObject,
  type PerformDial,
  type PerformSet,
  type Score,
  type ScoreAudioTrack,
} from '@kieranklaassen/live-mix'

import { brushLaneId, createArrangementScore, sampleSourceId, soundMeta, soundOps, tempoOf, upgradeOps } from '@/audio/arrangement-score'
import {
  BEATS_PER_BAR,
  DEFAULT_BARS,
  DEFAULT_BPM,
  DEFAULT_SIGNATURE,
  FIELD_BARS,
  FIELD_BEATS,
  LOOP_LENGTH_SEC,
  MAX_BPM,
  MIN_BPM,
  SIGNATURE,
  SNAP_SEC,
  TEMPO_TURN_MS,
  TIME_BASE,
  defaultGrid,
  setFieldBars,
  setFieldGrid,
  setFieldTempo,
  setFieldTime,
  type TimeBase,
  type TimeSignature,
} from '@/audio/tempo'
import { DEFAULT_CHORDS, withChord } from '@/audio/chords'
import { chordMoves } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES, variantOnChord, variantSampleId } from '@/audio/factory-sounds'
import { defaultLiveControls, liveControl, liveControlsOf } from '@/audio/live-controls'
import { KEYS_TUNED, soundTuned } from '@/audio/own-tuning'
import { DEFAULT_SCALE_LOCK } from '@/audio/play-tools'
import { realignHorizonSec, realignPlan } from '@/audio/realign'
import { takeSampleId } from '@/audio/takes'
import { DEFAULT_VIBE_AMOUNT, NO_VIBE, VIBE_META } from '@/audio/vibes'
import {
  Arrangement,
  CONTROL_TURN_MS,
  arrangementOps,
  depthAmountOf,
  laneOps,
  meetsEverySecOf,
  realignOf,
  settledStrokes,
  soundsOf,
  strokeClip,
  strokesOf,
} from './arrangement'
import { strokePlace } from './paint-depth'
import { playableSet, soundTrack, storableSet } from './perform'
import { automationBreakpoints } from './regions-to-clips'
import { strokeAudioIds } from './stroke-chords'
import { effectiveFades, eraseSpan, reverseClip, strokeGainDb } from './timeline-clips'
import { ROOM_ROWS, createSampleRegion, type SampleRegion } from './timeline-model'

// 3..7 s on the timeline, entering a 10 s source at 1.5 s.
function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({
      sampleId: 7,
      name: 'Rain',
      url: '/rain.wav',
      startSec: 3,
      sourceDurationSec: 10,
    }),
    id: 'a',
    offsetSec: 1.5,
    durationSec: 4,
    ...overrides,
  }
}

function track(score: Score, sampleId: number): ScoreAudioTrack {
  const found = score.tracks.find((candidate) => candidate.id === `brush-${sampleId}`)
  if (!found || found.kind !== 'audio') throw new Error(`no brush track for ${sampleId}`)
  return found
}

function lane(score: Score, sampleId: number) {
  return score.lanes.find((candidate) => candidate.id === brushLaneId(sampleId))
}

describe('strokes in the document', () => {
  it('keeps what the engine plays on the clip and what the field knows in its meta', () => {
    const painted = stroke({
      row: 3,
      rows: 4,
      fadeInSec: 0.25,
      muted: true,
      automation: [
        [0, 1],
        [1, 0.5],
      ],
      fixedLength: true,
    })
    const clip = strokeClip(painted, { fadeInSec: 0.25, fadeOutSec: 1 }, 5)
    expect(clip).toEqual({
      id: 'a',
      sourceId: '7',
      startSec: 3,
      offsetSec: 1.5,
      durationSec: 4,
      fadeInSec: 0.25,
      // The crossfade an overlap adds is played; the stroke's own fade is remembered.
      fadeOutSec: 1,
      fadeCurve: 'linear',
      gainDb: strokeGainDb(4),
      muted: true,
      meta: {
        paint: {
          row: 3,
          rows: 4,
          z: 5,
          fadeIn: 0.25,
          auto: [
            [0, 1],
            [1, 0.5],
          ],
          fixed: true,
          mute: true,
        },
      },
    })
  })

  it('takes other operations into the step a commit makes, and reads a sound\u2019s mixer level', () => {
    const arrangement = new Arrangement()
    expect(arrangement.soundLevel(7)).toBeNull()
    arrangement.commit([stroke()], 'Paint')
    const level = arrangement.soundLevel(7)!
    expect(level).toBeGreaterThan(0)

    arrangement.commit([stroke(), stroke({ id: 'b', startSec: 12 })], 'Record take', [
      { type: 'strip.set', owner: 'brush-7', param: 'level', value: level / 2 },
    ])
    expect(arrangement.strokes).toHaveLength(2)
    expect(arrangement.soundLevel(7)).toBe(level / 2)
    // One step back takes both away.
    arrangement.undo()
    expect(arrangement.strokes).toHaveLength(1)
    expect(arrangement.soundLevel(7)).toBe(level)

    // With no stroke changed, the other operations are still a step.
    arrangement.commit(arrangement.strokes, 'Fade', [
      { type: 'strip.set', owner: 'brush-7', param: 'level', value: 0.25 },
    ])
    expect(arrangement.soundLevel(7)).toBe(0.25)
  })

  it('reads every stroke back exactly as it was written, through a save', () => {
    const arrangement = new Arrangement()
    const strokes = [
      stroke({ fadeInSec: 0.25, fadeOutSec: 0.5, row: 2, rows: 1 }),
      stroke({
        id: 'b',
        startSec: 12,
        muted: true,
        fixedLength: true,
        automation: [
          [0.2, 0.4],
          [0.8, 1],
        ],
      }),
      stroke({ id: 'c', sampleId: 9, name: 'Bell', url: '/bell.wav', startSec: 20, durationSec: 20 }),
    ]
    arrangement.commit(strokes, 'Paint')
    expect(arrangement.strokes).toEqual(strokes)

    const restored = new Arrangement(parseScore(arrangement.serialize()))
    expect(restored.strokes).toEqual(strokes)
    // And nothing needed fixing up on the way in.
    expect(restored.serialize()).toBe(arrangement.serialize())
  })

  it('keeps a stroke\u2019s own level in its meta and plays it on top of its brush size', () => {
    const quiet = stroke({ rows: 4, gainDb: -7.5 })
    const clip = strokeClip(quiet, quiet, 0)
    // What the engine plays, and what a bounce reads off the document.
    expect(clip.gainDb).toBe(strokeGainDb(4) - 7.5)
    expect(clip.meta).toEqual({ paint: { row: 0, rows: 4, z: 0, gain: -7.5 } })
    // A stroke at 0 dB writes none, as every stroke did before they had a level.
    expect(strokeClip(stroke(), stroke(), 0).meta).toEqual({ paint: { row: 0, rows: 2, z: 0 } })
  })

  it('reads a stroke\u2019s own level back as it was written, through a save', () => {
    const arrangement = new Arrangement()
    const strokes = [
      stroke({ gainDb: -18, row: 6 }),
      stroke({ id: 'b', startSec: 12, gainDb: 4.5, rows: 1 }),
      stroke({ id: 'c', startSec: 20 }),
    ]
    arrangement.commit(strokes, 'Paint')
    expect(arrangement.strokes.map((painted) => painted.gainDb)).toEqual([-18, 4.5, 0])

    const restored = new Arrangement(parseScore(arrangement.serialize()))
    expect(restored.strokes).toEqual(strokes)
    expect(restored.snapshot.canUndo).toBe(false)
    expect(restored.serialize()).toBe(arrangement.serialize())
    expect(track(restored.score, 7).clips.map((clip) => clip.gainDb)).toEqual(
      strokes.map((painted) => strokeGainDb(painted.rows) + painted.gainDb + strokePlace(painted).levelDb),
    )
  })

  it('opens an arrangement saved before strokes had a level with every stroke at 0 dB', () => {
    // A saved document from then, as it was written: a painted clip whose meta names no level.
    const saved = parseScore(
      JSON.stringify({
        ...JSON.parse(new Arrangement().serialize()),
        sources: [{ id: '7', url: '/rain.wav', durationSec: 10, meta: { name: 'Rain' } }],
        tracks: [
          {
            kind: 'audio',
            id: 'brush-7',
            name: 'Rain',
            destination: { kind: 'group', id: 'clips' },
            strip: (() => {
              const made = new Arrangement()
              made.commit([stroke()], 'Paint')
              return track(made.score, 7).strip
            })(),
            lookaheadSec: 0.2,
            clips: [
              {
                id: 'a',
                sourceId: '7',
                startSec: 3,
                offsetSec: 1.5,
                durationSec: 4,
                fadeInSec: 0,
                fadeOutSec: 0,
                fadeCurve: 'linear',
                gainDb: strokeGainDb(4),
                meta: { paint: { row: 0, rows: 4, z: 0 } },
              },
            ],
          },
        ],
        lanes: [
          {
            id: 'brush-7-level',
            target: { kind: 'device', device: 'brush-7-trim', param: 'gainDb' },
            defaultValue: 0,
            breakpoints: [],
          },
        ],
      }),
    )
    const opened = new Arrangement(saved)
    expect(opened.strokes).toEqual([stroke({ rows: 4 })])
    expect(opened.strokes[0].gainDb).toBe(0)
    // It plays as it did: nothing but the brush size and its place.
    expect(track(opened.score, 7).clips[0].gainDb).toBe(
      strokeGainDb(4) + strokePlace({ row: 0, rows: 4 }).levelDb,
    )
    expect(track(opened.score, 7).clips[0].meta).toEqual({ paint: { row: 0, rows: 4, z: 0 } })
  })

  it('brings a stroke saved on a row under the room up to the back wall', () => {
    const made = new Arrangement()
    made.commit([stroke(), stroke({ id: 'b', startSec: 12, rows: 1 })], 'Paint')
    const saved = JSON.parse(made.serialize()) as Score
    const [a, b] = track(saved, 7).clips
    // As the field wrote it when it had as many rows as the window was tall.
    a.meta = { paint: { row: 31, rows: 2, z: 0 } }
    b.meta = { paint: { row: ROOM_ROWS, rows: 1, z: 1 } }

    const opened = new Arrangement(saved)
    expect(opened.strokes.map((item) => [item.id, item.row])).toEqual([
      ['a', ROOM_ROWS - 2],
      ['b', ROOM_ROWS - 1],
    ])
    // The document says so too, and plays the stroke where it now is.
    const clip = track(opened.score, 7).clips[0]
    expect(clip.meta).toEqual({ paint: { row: ROOM_ROWS - 2, rows: 2, z: 0 } })
    expect(clip.gainDb).toBe(strokeGainDb(2) + strokePlace({ row: ROOM_ROWS - 2, rows: 2 }).levelDb)
  })

  it('reads a level it cannot make sense of as 0 dB, and one past the range as the end of it', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ gainDb: -6 })], 'Paint')
    const withLevel = (gain: unknown) => {
      const saved = JSON.parse(arrangement.serialize())
      // The instrument's track comes first; the stroke is on its sound's.
      const painted = saved.tracks.find((entry: { id: string }) => entry.id === 'brush-7')
      painted.clips[0].meta.paint.gain = gain
      return new Arrangement(parseScore(JSON.stringify(saved))).strokes[0].gainDb
    }
    expect(withLevel(-6)).toBe(-6)
    expect(withLevel('loud')).toBe(0)
    expect(withLevel(null)).toBe(0)
    expect(withLevel(-400)).toBe(-36)
    expect(withLevel(90)).toBe(6)
  })

  it('writes a changed level onto the clip in one step that undo takes back', () => {
    const arrangement = new Arrangement()
    arrangement.setDepth(0)
    arrangement.commit([stroke()], 'Paint')
    expect(arrangementOps(arrangement.score, [stroke({ gainDb: -12 })])).toEqual([
      {
        type: 'clip.update',
        track: 'brush-7',
        id: 'a',
        patch: { gainDb: -12, meta: { paint: { row: 0, rows: 2, z: 1, gain: -12 } } },
      },
    ])
    arrangement.commit([stroke({ gainDb: -12 })], 'Edit stroke')
    expect(arrangement.strokes[0].gainDb).toBe(-12)
    expect(track(arrangement.score, 7).clips[0].gainDb).toBe(-12)
    arrangement.undo()
    expect(arrangement.strokes[0].gainDb).toBe(0)
    expect(track(arrangement.score, 7).clips[0].gainDb).toBe(0)
    arrangement.redo()
    expect(arrangement.strokes[0].gainDb).toBe(-12)
  })

  it('reads a reversed stroke back as it was written, repeating or not, through a save', () => {
    const arrangement = new Arrangement()
    const strokes = [
      stroke({ reversed: true, fadeInSec: 0.5 }),
      stroke({ id: 'b', reversed: true, startSec: 10, durationSec: 20 }),
      stroke({ id: 'c', reversed: true, startSec: 0, offsetSec: 0, durationSec: 2 }),
    ]
    arrangement.commit(strokes, 'Paint')
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['a', 'b', 'c'])
    expect(arrangement.strokes).toEqual(strokes)
    const [a, b] = track(arrangement.score, 7).clips.filter((clip) => clip.id !== 'c')
    // The clip names source seconds; the stroke's own offset rides in its meta.
    expect(a).toMatchObject({ reversed: true, offsetSec: 4.5 })
    expect(a.meta?.paint).toMatchObject({ off: 1.5 })
    expect(b).toMatchObject({ reversed: true, loop: true, loopStartSec: 0, loopEndSec: 8.5 })

    const restored = new Arrangement(parseScore(arrangement.serialize()))
    expect(restored.strokes).toEqual(strokes)
    expect(restored.serialize()).toBe(arrangement.serialize())
  })

  it('stacks strokes in the order they were laid down, whatever their sound or start', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ id: 'late', startSec: 20 })], 'Paint')
    arrangement.commit(
      [...arrangement.strokes, stroke({ id: 'bell', sampleId: 9, name: 'Bell', startSec: 10 })],
      'Paint',
    )
    arrangement.commit([...arrangement.strokes, stroke({ id: 'early', startSec: 0 })], 'Paint')
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['late', 'bell', 'early'])
    // Moving one keeps its place in the stack: a dragged stroke is not re-ordered under the pointer.
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'late' ? { ...item, startSec: 1 } : item)),
      'Move',
    )
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['late', 'bell', 'early'])
  })

  it('hands back the same stroke objects until their clip or sound changes', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke(), stroke({ id: 'b', startSec: 12 })], 'Paint')
    const [a, b] = arrangement.strokes
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'b' ? { ...item, row: 4 } : item)),
      'Move',
    )
    expect(arrangement.strokes[0]).toBe(a)
    expect(arrangement.strokes[1]).not.toBe(b)
    // A change that touches no stroke leaves the whole list as it was.
    const before = arrangement.strokes
    arrangement.setLoopEnabled(false)
    expect(arrangement.strokes).toBe(before)
  })

  it('places a clip nobody painted on the top rows at the default size, with its own fades', () => {
    const score = createArrangementScore()
    const arrangement = new Arrangement(score)
    arrangement.ensureSound({ sampleId: 7, name: 'Rain', durationSec: 10 })
    arrangement.document.apply({
      type: 'clip.add',
      track: 'brush-7',
      clip: {
        id: 'x',
        sourceId: '7',
        startSec: 2,
        offsetSec: 0,
        durationSec: 4,
        fadeInSec: 0.5,
        fadeOutSec: 0,
        fadeCurve: 'linear',
        gainDb: 0,
      },
    })
    expect(strokesOf(arrangement.score)).toEqual([
      expect.objectContaining({ id: 'x', row: 0, rows: 2, fadeInSec: 0.5, sourceDurationSec: 10 }),
    ])
  })
})

describe('arrangementOps', () => {
  function withSounds(...sampleIds: number[]): Score {
    const arrangement = new Arrangement()
    for (const sampleId of sampleIds) {
      arrangement.ensureSound({ sampleId, name: `Sample ${sampleId}`, durationSec: 10 })
    }
    return arrangement.score
  }

  it('adds, changes and removes only what differs', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke(), stroke({ id: 'b', startSec: 12 })], 'Paint')
    const [a, b] = arrangement.strokes
    expect(arrangementOps(arrangement.score, [a, b])).toEqual([])

    const ops = arrangementOps(arrangement.score, [
      { ...a, startSec: 4 },
      stroke({ id: 'c', startSec: 20 }),
    ])
    expect(ops).toEqual([
      { type: 'clip.remove', track: 'brush-7', id: 'b' },
      { type: 'clip.update', track: 'brush-7', id: 'a', patch: { startSec: 4 } },
      { type: 'clip.add', track: 'brush-7', clip: expect.objectContaining({ id: 'c' }) },
      // The beat each stroke now starts on, beside the clips: 4 s and 20 s at 120 bpm.
      { type: 'score.setMeta', patch: { beats: { a: 8, c: 40 } } },
    ])
  })

  it('writes the crossfade of two overlapping strokes on a shared row onto both clips', () => {
    const score = withSounds(7)
    const strokes = [stroke({ startSec: 0 }), stroke({ id: 'b', startSec: 3 })]
    const fades = effectiveFades(strokes)
    const arrangement = new Arrangement(score)
    arrangement.commit(strokes, 'Paint')
    const clips = track(arrangement.score, 7).clips
    expect(clips.map((clip) => [clip.id, clip.fadeInSec, clip.fadeOutSec])).toEqual([
      ['a', 0, fades.get('a')?.fadeOutSec],
      ['b', fades.get('b')?.fadeInSec, 0],
    ])
    expect(fades.get('a')?.fadeOutSec).toBe(1)
    // The strokes themselves still have no fade of their own.
    expect(arrangement.strokes.map((item) => [item.fadeInSec, item.fadeOutSec])).toEqual([
      [0, 0],
      [0, 0],
    ])

    // Moving the second away takes the crossfade off the first as well.
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'b' ? { ...item, startSec: 12 } : item)),
      'Move',
    )
    expect(track(arrangement.score, 7).clips.map((clip) => clip.fadeOutSec)).toEqual([0, 0])
  })

  it('writes each sound’s level automation to its lane and clears it with the automation', () => {
    const arrangement = new Arrangement()
    const automated = stroke({
      automation: [
        [0, 1],
        [1, 0.5],
      ],
    })
    arrangement.commit([automated, stroke({ id: 'bell', sampleId: 9, name: 'Bell' })], 'Paint')
    const wanted = automationBreakpoints([automated])
    expect(lane(arrangement.score, 7)?.breakpoints.map((point) => point.timeSec)).toEqual(
      [...new Set(wanted.map((point) => point.timeSec))].sort((x, y) => x - y),
    )
    expect(lane(arrangement.score, 9)?.breakpoints).toEqual([])

    arrangement.commit(
      arrangement.strokes.map((item) => ({ ...item, automation: [] })),
      'Clear automation',
    )
    expect(lane(arrangement.score, 7)?.breakpoints).toEqual([])
  })

  it('keeps a muted stroke as a muted clip and takes its automation off the lane', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ automation: [[0.5, 0.2]] })], 'Paint')
    expect(lane(arrangement.score, 7)?.breakpoints.length).toBeGreaterThan(0)
    arrangement.commit(
      arrangement.strokes.map((item) => ({ ...item, muted: true })),
      'Mute',
    )
    expect(track(arrangement.score, 7).clips[0].muted).toBe(true)
    expect(lane(arrangement.score, 7)?.breakpoints).toEqual([])
    expect(arrangement.strokes[0].automation).toEqual([[0.5, 0.2]])
  })

  it('sets loop on a stroke that outlasts its source, and the gain from its brush size', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ durationSec: 20, rows: 4 })], 'Paint')
    const [clip] = track(arrangement.score, 7).clips
    expect(clip.loop).toBe(true)
    // Four rows tall, its middle is a row under where a default stroke's is.
    expect(clip.gainDb).toBe(strokeGainDb(4) + strokePlace({ row: 0, rows: 4 }).levelDb)
    arrangement.commit(
      arrangement.strokes.map((item) => ({ ...item, durationSec: 4, rows: 2 })),
      'Trim',
    )
    const [trimmed] = track(arrangement.score, 7).clips
    expect(trimmed.loop).toBeUndefined()
    expect(trimmed.gainDb).toBe(0)
  })

  it('writes where each stroke sits in depth, and moves the clip with the stroke', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ id: 'top' }), stroke({ id: 'low', startSec: 12, row: 10 })], 'Paint')
    const clips = () => new Map(track(arrangement.score, 7).clips.map((clip) => [clip.id, clip]))
    const place = strokePlace({ row: 10, rows: 2 })
    expect(place.pan).toBeGreaterThan(0.4)
    expect(clips().get('top')).toMatchObject({ gainDb: 0, pan: 0 })
    expect(clips().get('top')).not.toHaveProperty('lowpassHz')
    expect(clips().get('top')).not.toHaveProperty('spaceDb')
    expect(clips().get('low')).toMatchObject({
      gainDb: place.levelDb,
      pan: place.pan,
      lowpassHz: place.lowpassHz,
      spaceDb: place.spaceDb,
    })

    // Dragged to the top, the low stroke comes forward: what set it back is taken off the clip.
    const moved = arrangement.strokes.map((item) => (item.id === 'low' ? { ...item, row: 0 } : item))
    expect(arrangementOps(arrangement.score, moved)).toEqual([
      {
        type: 'clip.update',
        track: 'brush-7',
        id: 'low',
        patch: {
          gainDb: 0,
          pan: 0,
          lowpassHz: null,
          spaceDb: null,
          meta: { paint: { row: 0, rows: 2, z: 2 } },
        },
      },
    ])
    arrangement.commit(moved, 'Move')
    expect(clips().get('low')).toMatchObject({ gainDb: 0, pan: 0 })
    expect(clips().get('low')).not.toHaveProperty('lowpassHz')
    expect(clips().get('low')).not.toHaveProperty('spaceDb')
    arrangement.undo()
    expect(clips().get('low')).toMatchObject({ lowpassHz: place.lowpassHz, spaceDb: place.spaceDb })
  })

  it('leaves out the strokes of a sound that has no track', () => {
    expect(arrangementOps(withSounds(7), [stroke({ sampleId: 9 })])).toEqual([])
  })
})

describe('Arrangement', () => {
  it('gives a sound its source, track and lane once, with its name, colour and address', () => {
    const arrangement = new Arrangement()
    arrangement.ensureSound({ sampleId: 7, name: 'Rain', url: '/rain.wav', colour: 3 })
    arrangement.ensureSound({ sampleId: 7, name: 'Other', colour: 5 })
    arrangement.ensureSound({ sampleId: -1, name: 'kick.wav', url: 'blob:abc', colour: 1 })
    expect(soundsOf(arrangement.score)).toEqual([
      { sampleId: 7, name: 'Rain', url: '/rain.wav', colour: 3, local: false, durationSec: null, strokes: 0, channel: 7, carries: 0, laneSec: 32 },
      // A local file's object URL means nothing after a reload, so it is not kept.
      { sampleId: -1, name: 'kick.wav', url: '', colour: 1, local: true, durationSec: null, strokes: 0, channel: -1, carries: 0, laneSec: 32 },
    ])
    // After the instrument's own track and the live input's, which every arrangement starts with.
    expect(arrangement.score.tracks.map((item) => item.id)).toEqual(['synth', 'input', 'brush-7', 'brush--1'])
    // Making a sound's track is not an edit to undo.
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('makes the tracks a commit needs from the strokes themselves', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    expect(soundsOf(arrangement.score)).toEqual([
      expect.objectContaining({ sampleId: 7, name: 'Rain', url: '/rain.wav', durationSec: 10, strokes: 1 }),
    ])
  })

  it('takes back the one step made since a point, while it is still the last thing done', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    const before = arrangement.undoSteps
    // Nothing has been done since.
    expect(arrangement.undoSince(before)).toBe(false)

    // A painted stroke: laid and then given its length, in one gesture.
    arrangement.beginGesture()
    arrangement.commit([...arrangement.strokes, stroke({ id: 'b', startSec: 12 })], 'Paint stroke')
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'b' ? { ...item, durationSec: 6 } : item)),
      'Edit stroke',
    )
    arrangement.endGesture()
    expect(arrangement.undoSince(before)).toBe(true)
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['a'])
    // It left no step of its own: the next undo takes back what came before it.
    expect(arrangement.undoSteps).toEqual(before)

    // With something else done after it, it is left alone.
    arrangement.commit([...arrangement.strokes, stroke({ id: 'c', startSec: 12 })], 'Paint stroke')
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'a' ? { ...item, muted: true } : item)),
      'Edit stroke',
    )
    expect(arrangement.undoSince(before)).toBe(false)
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['a', 'c'])
  })

  describe('a figure typed into a field', () => {
    const fadeOut = (arrangement: Arrangement, sec: number) =>
      arrangement.commit(
        arrangement.strokes.map((item) => ({ ...item, fadeOutSec: sec })),
        'Edit stroke',
      )
    /** The keys of "2.25", each handing on what the field reads so far. */
    function type(arrangement: Arrangement) {
      for (const sec of [2, 2.2, 2.25]) {
        arrangement.beginTyping()
        fadeOut(arrangement, sec)
      }
    }

    it('is one undo step from its first key until the field is left, however many keys', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      const before = arrangement.undoSteps
      type(arrangement)
      arrangement.endTyping()
      expect(arrangement.strokes[0].fadeOutSec).toBe(2.25)
      expect(arrangement.undoSteps).toHaveLength(before.length + 1)
      expect(arrangement.undo()).toBe(true)
      expect(arrangement.strokes[0].fadeOutSec).toBe(0)
      expect(arrangement.undoSteps).toEqual(before)

      // The next figure is a step of its own, and so is an edit made after the field was left.
      type(arrangement)
      arrangement.endTyping()
      fadeOut(arrangement, 3)
      fadeOut(arrangement, 1)
      expect(arrangement.undoSteps).toHaveLength(before.length + 3)
    })

    it('leaves no step when Escape gives it up, and puts back what was there', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke({ fadeOutSec: 1 })], 'Paint')
      const before = arrangement.undoSteps
      type(arrangement)
      arrangement.endTyping(false)
      expect(arrangement.strokes[0].fadeOutSec).toBe(1)
      expect(arrangement.undoSteps).toEqual(before)
      expect(arrangement.snapshot.canRedo).toBe(false)
      // Escape in a field nothing was typed into takes nothing back.
      arrangement.endTyping(false)
      expect(arrangement.undoSteps).toEqual(before)
    })

    it('takes an undo made while the field has the keys, and goes on as one step after it', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      const before = arrangement.undoSteps
      type(arrangement)
      expect(arrangement.undo()).toBe(true)
      expect(arrangement.strokes[0].fadeOutSec).toBe(0)
      type(arrangement)
      arrangement.endTyping()
      expect(arrangement.strokes[0].fadeOutSec).toBe(2.25)
      expect(arrangement.undoSteps).toHaveLength(before.length + 1)
      // The field was left: what is done next is not part of the figure.
      fadeOut(arrangement, 3)
      expect(arrangement.undoSteps).toHaveLength(before.length + 2)
    })

    it('leaves a drag begun meanwhile its own step, and does not end it when the field is left', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      const before = arrangement.undoSteps
      type(arrangement)
      // A press on the field begins a drag before the browser takes the keys from the number.
      arrangement.beginGesture()
      arrangement.endTyping()
      for (const startSec of [4, 5, 6]) {
        arrangement.commit(
          arrangement.strokes.map((item) => ({ ...item, startSec })),
          'Edit stroke',
        )
      }
      arrangement.endGesture()
      expect(arrangement.undoSteps).toHaveLength(before.length + 2)
      // Escape after the drag took over is not the drag's to take back.
      arrangement.endTyping(false)
      expect(arrangement.strokes[0].startSec).toBe(6)

      // A figure handed on under a drag that is open (a number dragged) is part of the drag.
      const steps = arrangement.undoSteps.length
      arrangement.beginGesture()
      type(arrangement)
      arrangement.endTyping()
      fadeOut(arrangement, 1)
      arrangement.endGesture()
      expect(arrangement.undoSteps).toHaveLength(steps + 1)
    })
  })

  it('does not bring a step that was taken back for good back with redo', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    const before = arrangement.undoSteps
    arrangement.commit([...arrangement.strokes, stroke({ id: 'b', startSec: 12 })], 'Paint stroke')
    expect(arrangement.undoSince(before)).toBe(true)
    // As if it had not been made: there is nothing to redo.
    expect(arrangement.snapshot.canRedo).toBe(false)
    expect(arrangement.redo()).toBe(false)
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['a'])

    // What is undone after it still comes back, and the step taken back stays gone behind it.
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes).toEqual([])
    expect(arrangement.snapshot.canRedo).toBe(true)
    expect(arrangement.redo()).toBe(true)
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['a'])
    expect(arrangement.snapshot.canRedo).toBe(false)
    expect(arrangement.redo()).toBe(false)

    // An ordinary undo after the next edit is redone as ever.
    arrangement.commit([...arrangement.strokes, stroke({ id: 'c', startSec: 20 })], 'Paint stroke')
    arrangement.undo()
    expect(arrangement.snapshot.canRedo).toBe(true)
    expect(arrangement.redo()).toBe(true)
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['a', 'c'])
  })

  describe('a gesture that ends where it began', () => {
    const pan = (arrangement: Arrangement, value: number, gesture: string) =>
      arrangement.document.apply({ type: 'strip.set', owner: 'brush-7', param: 'pan', value }, { gesture, label: 'Pan' })

    /** A strip's pan on its way and back again, as Escape puts it: the mixer ends its gestures on the document. */
    function calledOff(arrangement: Arrangement, gesture = 'ui:pan#1') {
      const from = track(arrangement.score, 7).strip.pan
      for (const value of [-0.1, -0.26, from]) pan(arrangement, value, gesture)
      arrangement.document.endGesture()
    }

    it('leaves no step, so the next undo takes back what was done before it', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      const before = arrangement.undoSteps
      const { score } = arrangement
      calledOff(arrangement)
      expect(arrangement.score).toEqual(score)
      expect(arrangement.undoSteps).toEqual(before)
      expect(arrangement.snapshot).toMatchObject({ canUndo: true, canRedo: false })
      expect(arrangement.undoLabel).toBe('Paint')
      expect(arrangement.undo()).toBe(true)
      expect(arrangement.strokes).toEqual([])

      // Nothing comes of a redo of it either, and what was undone after it comes back.
      expect(arrangement.redo()).toBe(true)
      expect(arrangement.strokes).toHaveLength(1)
      expect(arrangement.redo()).toBe(false)
    })

    it('leaves the step of one that came to something, however its end is said', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      const before = arrangement.undoSteps
      pan(arrangement, -0.26, 'ui:pan#1')
      arrangement.document.endGesture()
      arrangement.document.endGesture()
      expect(arrangement.undoSteps).toHaveLength(before.length + 1)
      // Called off after it: only its own goes.
      calledOff(arrangement, 'ui:pan#2')
      expect(arrangement.undoSteps).toHaveLength(before.length + 1)
      expect(track(arrangement.score, 7).strip.pan).toBe(-0.26)
      arrangement.undo()
      expect(track(arrangement.score, 7).strip.pan).toBe(0)
      expect(arrangement.undoSteps).toEqual(before)
    })

    it('tells whoever shows the way back, and takes nothing at the end of a gesture nothing was done in', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      const before = arrangement.undoSteps
      for (const value of [-0.26, 0]) pan(arrangement, value, 'ui:pan#1')
      const heard = vi.fn()
      arrangement.onChange(heard)
      arrangement.document.endGesture()
      expect(arrangement.undoSteps).toEqual(before)
      expect(heard).toHaveBeenCalled()
      arrangement.beginGesture()
      arrangement.endGesture()
      expect(arrangement.undoSteps).toEqual(before)
    })

    it('is asked of the step alone: a pass of age that lands meanwhile is no part of it', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke({ row: 3 })], 'Paint')
      arrangement.setAge(1)
      // The pass it sits out for having just been laid.
      arrangement.age()
      const before = arrangement.undoSteps
      pan(arrangement, -0.26, 'ui:pan#1')
      arrangement.age()
      pan(arrangement, 0, 'ui:pan#1')
      arrangement.document.endGesture()
      expect(arrangement.strokes[0].row).toBe(4)
      expect(arrangement.undoSteps).toEqual(before)
    })

    it('is for the controls: a stroke carried out and back keeps its step', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke({ startSec: 4 })], 'Paint')
      const before = arrangement.undoSteps
      arrangement.beginGesture()
      for (const startSec of [5, 6, 4]) arrangement.commit([stroke({ startSec })], 'Move')
      arrangement.endGesture()
      expect(arrangement.strokes[0].startSec).toBe(4)
      expect(arrangement.undoSteps).toHaveLength(before.length + 1)
    })

    it('takes back one step at each undo, whatever a step whose end nobody said has come to', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      // Set there and back with no hand on it: whoever counts the steps takes as many back.
      pan(arrangement, -0.26, 'agent:pan')
      pan(arrangement, 0, 'agent:pan')
      const steps = arrangement.undoSteps.length
      expect(arrangement.undo()).toBe(true)
      expect(arrangement.undoSteps).toHaveLength(steps - 1)
      expect(arrangement.strokes).toHaveLength(1)
      expect(arrangement.redo()).toBe(true)
      expect(arrangement.undoSteps).toHaveLength(steps)
      expect(arrangement.undoSince(arrangement.undoSteps.slice(0, -1))).toBe(true)
      expect(arrangement.strokes).toHaveLength(1)
    })
  })

  describe('a hand on a slider of the page', () => {
    /** Depth taken, moved, and put back where it was. */
    function calledOff(arrangement: Arrangement, meanwhile = () => {}) {
      const { depth } = arrangement.snapshot
      arrangement.beginTurn()
      arrangement.setDepth(0.9)
      meanwhile()
      for (const at of [0.74, depth]) arrangement.setDepth(at)
      return arrangement.endTurn(false)
    }
    const lays = (arrangement: Arrangement, id: string) =>
      arrangement.commit([...arrangement.strokes, stroke({ id, startSec: 20 })], 'Paint stroke')

    it('leaves no step when it is called off, on a piece whose depth was never set too', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke({ row: 12 })], 'Paint')
      for (const set of [null, 0.6]) {
        if (set !== null) arrangement.setDepth(set)
        const { undoSteps: before, score } = arrangement
        expect(calledOff(arrangement)).toBeNull()
        expect(arrangement.score).toEqual(score)
        expect(arrangement.undoSteps).toEqual(before)
        expect(arrangement.snapshot.canRedo).toBe(false)
      }
    })

    it('takes back nothing that anyone else did meanwhile', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      arrangement.setDepth(0.6)
      calledOff(arrangement, () => lays(arrangement, 'b'))
      expect(arrangement.snapshot.depth).toBe(0.6)
      expect(arrangement.strokes.map((item) => item.id)).toEqual(['a', 'b'])
      // Nor where that is the one thing that was done: the hand's own was undone while it held on.
      arrangement.beginTurn()
      arrangement.setDepth(0.9)
      arrangement.undo()
      lays(arrangement, 'c')
      arrangement.endTurn(false)
      expect(arrangement.strokes.map((item) => item.id)).toEqual(['a', 'b', 'c'])
    })

    it('is one step, and leaves a stroke laid and a knob turned meanwhile a step of their own', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      const before = arrangement.undoSteps.length
      arrangement.beginTurn()
      for (const at of [0.9, 0.8]) arrangement.setDepth(at)
      expect(arrangement.undoSteps).toHaveLength(before + 1)
      lays(arrangement, 'b')
      arrangement.setControl('reverb.mix', 0.9)
      arrangement.endTurn()
      expect(arrangement.undoSteps).toHaveLength(before + 3)
      arrangement.undo()
      arrangement.undo()
      expect(arrangement.strokes).toHaveLength(1)
      expect(arrangement.snapshot.depth).toBe(0.8)
    })

    it('keeps the strokes from ageing until it lets go, whatever else begins and ends meanwhile', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke({ row: 3 })], 'Paint')
      arrangement.setAge(1)
      arrangement.age()
      arrangement.beginTurn()
      expect(arrangement.gestureOpen).toBe(true)
      arrangement.age()
      arrangement.beginGesture()
      arrangement.endGesture()
      expect(arrangement.strokes[0].row).toBe(3)
      arrangement.endTurn()
      expect(arrangement.gestureOpen).toBe(false)
      expect(arrangement.strokes[0].row).toBe(4)
    })

    it('ends the figure that was being typed, and cuts no drag that has begun since', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      const before = arrangement.undoSteps.length
      const moves = (startSec: number) => arrangement.commit([stroke({ startSec })], 'Move')
      arrangement.beginTyping()
      moves(5)
      // The slider hears of the press ahead of the field that was typed in.
      arrangement.beginTurn()
      arrangement.endTyping()
      arrangement.setDepth(0.5)
      expect(arrangement.undoSteps).toHaveLength(before + 2)
      // A press on the field while the slider waits for a second click.
      arrangement.beginGesture()
      moves(6)
      arrangement.endTurn()
      moves(7)
      arrangement.endGesture()
      expect(arrangement.undoSteps).toHaveLength(before + 3)
    })
  })

  it('undoes and redoes one edit at a time', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    arrangement.commit([...arrangement.strokes, stroke({ id: 'b', startSec: 12 })], 'Paint')
    arrangement.commit(
      arrangement.strokes.filter((item) => item.id !== 'a'),
      'Delete',
    )
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['b'])
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['a', 'b'])
    arrangement.undo()
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['a'])
    arrangement.undo()
    expect(arrangement.strokes).toEqual([])
    expect(arrangement.undo()).toBe(false)
    expect(arrangement.snapshot.canUndo).toBe(false)

    arrangement.redo()
    arrangement.redo()
    arrangement.redo()
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['b'])
    expect(arrangement.redo()).toBe(false)
  })

  it('reads a stroke that begins partway into a repeat back as it was written, forwards and reversed, through a save', () => {
    const arrangement = new Arrangement()
    // Each repeats 8.5 s of the 10 s sound and begins 3 s into a repeat: the piece after a cut inside one.
    const strokes = [
      stroke({ durationSec: 20, phaseSec: 3, fixedLength: true }),
      stroke({ id: 'b', startSec: 30, durationSec: 20, phaseSec: 3, reversed: true, fixedLength: true }),
      // Shorter than a repeat, across the top of the sound.
      stroke({ id: 'c', startSec: 60, durationSec: 6, phaseSec: 3, fixedLength: true }),
    ]
    arrangement.commit(strokes, 'Split stroke')
    expect(arrangement.strokes).toEqual(strokes)
    const [a, b, c] = track(arrangement.score, 7).clips
    // The clip enters the part it repeats that far in; where the part starts, and the phase, ride in its meta.
    expect(a).toMatchObject({ offsetSec: 4.5, loop: true, loopStartSec: 1.5, loopEndSec: 10 })
    expect(a.meta?.paint).toMatchObject({ off: 1.5, phase: 3 })
    expect(b).toMatchObject({ reversed: true, offsetSec: 3, loop: true, loopStartSec: 0, loopEndSec: 8.5 })
    expect(b.meta?.paint).toMatchObject({ off: 1.5, phase: 3 })
    expect(c).toMatchObject({ offsetSec: 4.5, durationSec: 6, loop: true, loopStartSec: 1.5, loopEndSec: 10 })

    const restored = new Arrangement(parseScore(arrangement.serialize()))
    expect(restored.strokes).toEqual(strokes)
    expect(restored.serialize()).toBe(arrangement.serialize())
    // A clip that says its phase and not where its part starts is read by the part it loops.
    const bare = parseScore(arrangement.serialize())
    delete (track(bare, 7).clips[0].meta!.paint as Record<string, unknown>).off
    expect(new Arrangement(bare).strokes[0]).toMatchObject({ offsetSec: 1.5, phaseSec: 3 })
    // A stroke with no phase carries neither word, as before.
    const plain = new Arrangement()
    plain.commit([stroke({ durationSec: 20 })], 'Paint')
    expect(track(plain.score, 7).clips[0].meta?.paint).not.toHaveProperty('phase')
    expect(track(plain.score, 7).clips[0].meta?.paint).not.toHaveProperty('off')
  })

  it('keeps a phase only on a stroke that comes round: one committed that does not enters the sound there instead', () => {
    const arrangement = new Arrangement()
    // 5.5 s are left of its first repeat: 4 s of stroke end before the sound comes round.
    arrangement.commit([stroke({ durationSec: 4, phaseSec: 3 })], 'Paint')
    expect(arrangement.strokes[0]).toMatchObject({ offsetSec: 4.5, durationSec: 4 })
    expect('phaseSec' in arrangement.strokes[0]).toBe(false)
    const [clip] = track(arrangement.score, 7).clips
    expect(clip).toMatchObject({ offsetSec: 4.5 })
    expect(clip).not.toHaveProperty('loop')
    expect(clip.meta?.paint).not.toHaveProperty('phase')
    // Committing the same stroke again is no step: the phase is part of what a stroke is.
    const repeating = stroke({ durationSec: 20, phaseSec: 3, fixedLength: true })
    arrangement.commit([repeating], 'Split stroke')
    const steps = arrangement.snapshot.canUndo
    arrangement.commit([{ ...repeating }], 'Split stroke')
    expect(arrangement.strokes[0]).toEqual(repeating)
    arrangement.commit([{ ...repeating, phaseSec: 2 }], 'Edit')
    expect(arrangement.strokes[0].phaseSec).toBe(2)
    expect(steps).toBe(true)
    arrangement.undo()
    expect(arrangement.strokes[0].phaseSec).toBe(3)
  })

  it('reversing a stroke is one undo step, and turning it back leaves the clip as it was', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke(), stroke({ id: 'b', startSec: 10, durationSec: 20 })], 'Paint')
    const before = arrangement.serialize()
    arrangement.commit(arrangement.strokes.map(reverseClip), 'Reverse')
    expect(arrangement.strokes.map((item) => item.reversed)).toEqual([true, true])
    const [a, b] = track(arrangement.score, 7).clips
    // The one that plays once keeps its part of the source: seconds 1.5 to 5.5.
    expect(a).toMatchObject({ reversed: true, offsetSec: 1.5 })
    expect(a.meta?.paint).toMatchObject({ off: 4.5 })
    // The one that repeats now cycles over the first 8.5 s instead of the last. It ended 3 s into a repeat
    // (20 s over repeats of 8.5), so it begins 3 s short of the top: 5.5 s into the part, played the other way.
    expect(b).toMatchObject({ reversed: true, offsetSec: 5.5, loopStartSec: 0, loopEndSec: 8.5 })
    expect(b.meta?.paint).toMatchObject({ off: 1.5, phase: 5.5 })

    arrangement.undo()
    expect(arrangement.serialize()).toBe(before)
    arrangement.redo()
    arrangement.commit(arrangement.strokes.map(reverseClip), 'Reverse')
    expect(arrangement.strokes.map((item) => item.reversed)).toEqual([false, false])
    expect(arrangement.strokes.map((item) => item.offsetSec)).toEqual([1.5, 1.5])
    expect(track(arrangement.score, 7).clips[1]).toMatchObject({
      offsetSec: 1.5,
      loopStartSec: 1.5,
      loopEndSec: 10,
    })
    expect(track(arrangement.score, 7).clips[0]).not.toHaveProperty('reversed')
  })

  it('a sound that goes by another name renames its strokes, and that is no undo step', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke(), stroke({ id: 'b', startSec: 9 })], 'Paint')
    const listener = vi.fn()
    arrangement.onChange(listener)

    arrangement.soundRenamed(7, 'Rain in E')
    expect(arrangement.strokes.map((entry) => entry.name)).toEqual(['Rain in E', 'Rain in E'])
    expect(arrangement.snapshot.sounds).toMatchObject([{ sampleId: 7, name: 'Rain in E', url: '/rain.wav' }])
    expect(listener).toHaveBeenCalledTimes(1)
    // The name it has already, or a sound the piece does not use: nothing happens.
    arrangement.soundRenamed(7, 'Rain in E')
    arrangement.soundRenamed(8, 'Wind')
    expect(listener).toHaveBeenCalledTimes(1)

    // Undo takes the strokes back; the name is the sound's, and comes back with them on redo.
    arrangement.undo()
    expect(arrangement.strokes).toEqual([])
    expect(arrangement.snapshot.canUndo).toBe(false)
    arrangement.redo()
    expect(arrangement.strokes.map((entry) => entry.name)).toEqual(['Rain in E', 'Rain in E'])
  })

  it('keeps the folder a local sound’s file is in when the sound is first painted with, and not after', () => {
    const arrangement = new Arrangement()
    // The page says which folder added each local sound is a file of.
    const folders = new Map([[-2, 'Pack two'], [7, 'Pack two']])
    arrangement.placeWith((sampleId) => folders.get(sampleId))
    arrangement.commit([stroke({ sampleId: -2, name: 'Kick.wav', url: '' }), stroke({ id: 'b' })], 'Paint')
    expect(arrangement.snapshot.sounds.find((sound) => sound.sampleId === -2)).toMatchObject({ name: 'Kick.wav', local: true, folder: 'Pack two' })
    expect(arrangement.score.sources.find((source) => source.id === sampleSourceId(-2))?.meta).toMatchObject({ name: 'Kick.wav', local: true, folder: 'Pack two' })
    // A sound that is no local file is in no such folder, whatever the page would say of its number.
    expect(arrangement.snapshot.sounds.find((sound) => sound.sampleId === 7)).not.toHaveProperty('folder')
    // One given its place by itself, as an agent's stroke has it, is asked of the page too.
    folders.set(-5, 'Pack three')
    arrangement.ensureSound({ sampleId: -5, name: 'Hat.wav' })
    expect(arrangement.snapshot.sounds.find((sound) => sound.sampleId === -5)).toMatchObject({ name: 'Hat.wav', local: true, folder: 'Pack three' })

    // Painted with again on a day a file of its name in another folder stands in for it: the folder it was painted from stays its own.
    folders.set(-2, 'Pack one')
    arrangement.commit([...arrangement.strokes, stroke({ id: 'c', sampleId: -2, name: 'Kick.wav', url: '', startSec: 9 })], 'Paint')
    arrangement.ensureSound({ sampleId: -2, name: 'Kick.wav' })
    expect(arrangement.snapshot.sounds.find((sound) => sound.sampleId === -2)?.folder).toBe('Pack two')

    // Undo takes the strokes back and not the sound: its folder is there on redo.
    arrangement.undo()
    arrangement.undo()
    expect(arrangement.strokes).toEqual([])
    arrangement.redo()
    expect(arrangement.snapshot.sounds.find((sound) => sound.sampleId === -2)?.folder).toBe('Pack two')
  })

  it('keeps no folder for a local sound that is in none, or where no page says', () => {
    const arrangement = new Arrangement()
    // A recording of the watched folder, or a file picked by itself: the page knows no folder for it.
    arrangement.placeWith(() => undefined)
    arrangement.ensureSound({ sampleId: -1, name: 'Rain.m4a' })
    expect(arrangement.snapshot.sounds.find((sound) => sound.sampleId === -1)).toMatchObject({ local: true })
    expect(arrangement.snapshot.sounds.find((sound) => sound.sampleId === -1)).not.toHaveProperty('folder')
    // No page at all, as in a test or a bounce.
    arrangement.placeWith(null)
    arrangement.ensureSound({ sampleId: -3, name: 'Kick.wav' })
    expect(arrangement.snapshot.sounds.find((sound) => sound.sampleId === -3)).not.toHaveProperty('folder')
    // What the caller says of a sound's folder is kept as said.
    arrangement.ensureSound({ sampleId: -4, name: 'Snare.wav', folder: 'Pack one' })
    expect(arrangement.snapshot.sounds.find((sound) => sound.sampleId === -4)?.folder).toBe('Pack one')
  })

  it('reads a folder only off a local sound, and only a name', () => {
    expect(soundMeta({ meta: { name: 'Kick.wav', local: true, folder: 'Pack two' } })).toMatchObject({ local: true, folder: 'Pack two' })
    expect(soundMeta({ meta: { name: 'Rain', folder: 'Pack two' } }).folder).toBeUndefined()
    expect(soundMeta({ meta: { name: 'Kick.wav', local: true, folder: '' } }).folder).toBeUndefined()
    expect(soundMeta({ meta: { name: 'Kick.wav', local: true, folder: 3 } }).folder).toBeUndefined()
  })

  it('a reversed stroke laid down before its sound decoded settles once the length arrives', () => {
    const arrangement = new Arrangement()
    arrangement.commit(
      [stroke({ reversed: true, offsetSec: 0, durationSec: 2, sourceDurationSec: null })],
      'Paint',
    )
    arrangement.sourceLoaded(7, 10)
    const [settled] = arrangement.strokes
    expect(settled).toMatchObject({ reversed: true, offsetSec: 0, durationSec: 10 })
    expect(track(arrangement.score, 7).clips[0]).toMatchObject({ reversed: true, offsetSec: 0 })
    // Nothing is left to work out: the next look changes nothing.
    expect(arrangementOps(arrangement.score, settledStrokes(arrangement.score))).toEqual([])
  })

  it('two quick edits of the same kind stay two undo steps', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ automation: [[0.5, 0.5]] })], 'Paint')
    const set = (value: number) =>
      arrangement.commit(
        arrangement.strokes.map((item) => ({ ...item, automation: [[0.5, value] as const] })),
        'Automate',
      )
    set(0.4)
    set(0.3)
    arrangement.undo()
    expect(arrangement.strokes[0].automation).toEqual([[0.5, 0.4]])
  })

  it('a drag is one undo step however many moves it took and whatever it touched', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ startSec: 0 }), stroke({ id: 'b', startSec: 20 })], 'Paint')
    const before = arrangement.serialize()

    arrangement.beginGesture()
    for (const startSec of [16, 12, 8, 3]) {
      // Dragging b over a: b moves, and both pick up a crossfade on the way.
      arrangement.commit(
        arrangement.strokes.map((item) => (item.id === 'b' ? { ...item, startSec } : item)),
        'Move stroke',
      )
    }
    arrangement.endGesture()
    expect(track(arrangement.score, 7).clips.map((clip) => clip.fadeOutSec)).toEqual([1, 0])

    arrangement.undo()
    expect(arrangement.serialize()).toBe(before)
    arrangement.redo()
    expect(arrangement.strokes.find((item) => item.id === 'b')?.startSec).toBe(3)
    expect(track(arrangement.score, 7).clips.map((clip) => clip.fadeOutSec)).toEqual([1, 0])
  })

  it('keeps the rest of a drag one step when undo is pressed with the pointer still down', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ startSec: 0 })], 'Paint')
    const move = (startSec: number) =>
      arrangement.commit(
        arrangement.strokes.map((item) => ({ ...item, startSec })),
        'Move stroke',
      )
    arrangement.beginGesture()
    move(4)
    move(8)
    // Undo, mid-drag: the stroke is back where the drag found it.
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes[0].startSec).toBe(0)
    // The pointer is still down and goes on.
    for (const startSec of [12, 16, 20]) move(startSec)
    arrangement.endGesture()
    // The paint and what the drag did after the undo: not a step for each move.
    expect(arrangement.undoSteps).toHaveLength(2)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes[0].startSec).toBe(0)
    expect(arrangement.redo()).toBe(true)
    expect(arrangement.strokes[0].startSec).toBe(20)

    // And the gesture is over with the pointer up: the next two edits are two steps.
    move(24)
    move(28)
    expect(arrangement.undoSteps).toHaveLength(4)
  })

  it('keeps the rest of a drag one step when redo is pressed with the pointer still down', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ startSec: 0 })], 'Paint')
    const move = (startSec: number) =>
      arrangement.commit(
        arrangement.strokes.map((item) => ({ ...item, startSec })),
        'Move stroke',
      )
    move(4)
    arrangement.undo()
    // A press that has not moved yet, and redo.
    arrangement.beginGesture()
    expect(arrangement.redo()).toBe(true)
    expect(arrangement.strokes[0].startSec).toBe(4)
    for (const startSec of [8, 12, 16]) move(startSec)
    arrangement.endGesture()
    // The paint, the move that came back, the drag.
    expect(arrangement.undoSteps).toHaveLength(3)
    arrangement.undo()
    expect(arrangement.strokes[0].startSec).toBe(4)
  })

  describe('a step the document refuses to replay', () => {
    // Two strokes painted, and the second one's clip gone behind the history's
    // back: the step that painted it can no longer be taken back.
    function refusing() {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint a')
      const before = arrangement.undoSteps
      arrangement.commit([...arrangement.strokes, stroke({ id: 'b', startSec: 12 })], 'Paint b')
      const clip = track(arrangement.score, 7).clips.find((candidate) => candidate.id === 'b')!
      arrangement.document.apply({ type: 'clip.remove', track: 'brush-7', id: 'b' }, { history: false })
      const mend = () =>
        arrangement.document.apply({ type: 'clip.add', track: 'brush-7', clip }, { history: false })
      return { arrangement, before, mend }
    }

    it('leaves a step that could not be taken back as the next to undo, with nothing to redo', () => {
      const { arrangement, mend } = refusing()
      const steps = arrangement.undoSteps
      expect(() => arrangement.undo()).toThrow(/no clip "b"/)
      // Nothing was taken back: the step is where it was, and redo has nothing to bring back.
      expect(arrangement.undoSteps).toEqual(steps)
      expect(arrangement.undoLabel).toBe('Paint b')
      expect(arrangement.snapshot.canRedo).toBe(false)
      expect(arrangement.redo()).toBe(false)
      // Once it fits again it is taken back and brought back as any step.
      mend()
      expect(arrangement.undo()).toBe(true)
      expect(arrangement.strokes.map((item) => item.id)).toEqual(['a'])
      expect(arrangement.redo()).toBe(true)
      expect(arrangement.strokes.map((item) => item.id)).toEqual(['a', 'b'])
    })

    it('leaves a step that could not be brought back as the next to redo', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint a')
      arrangement.commit([...arrangement.strokes, stroke({ id: 'b', startSec: 12 })], 'Paint b')
      const clip = track(arrangement.score, 7).clips.find((candidate) => candidate.id === 'b')!
      arrangement.undo()
      // The clip is there again behind the history's back: the step cannot add it a second time.
      arrangement.document.apply({ type: 'clip.add', track: 'brush-7', clip }, { history: false })
      const steps = arrangement.undoSteps
      expect(() => arrangement.redo()).toThrow()
      expect(arrangement.undoSteps).toEqual(steps)
      expect(arrangement.undoLabel).toBe('Paint a')
      expect(arrangement.redoLabel).toBe('Paint b')
    })

    it('keeps the rest of a drag one step when the undo pressed under it was refused', () => {
      const { arrangement } = refusing()
      const move = (startSec: number) =>
        arrangement.commit(
          arrangement.strokes.map((item) => ({ ...item, startSec })),
          'Move stroke',
        )
      arrangement.beginGesture()
      expect(() => arrangement.undo()).toThrow()
      for (const startSec of [4, 5, 6]) move(startSec)
      arrangement.endGesture()
      // The two paints and the drag: not a step for each move.
      expect(arrangement.undoSteps).toHaveLength(3)
    })

    it('does not count a step as taken back for good when taking it back was refused', () => {
      const { arrangement, before, mend } = refusing()
      expect(() => arrangement.undoSince(before)).toThrow()
      mend()
      // It is still the last thing done, and an ordinary undo of it can be redone.
      expect(arrangement.undo()).toBe(true)
      expect(arrangement.strokes.map((item) => item.id)).toEqual(['a'])
      expect(arrangement.snapshot.canRedo).toBe(true)
      expect(arrangement.redo()).toBe(true)
      expect(arrangement.strokes.map((item) => item.id)).toEqual(['a', 'b'])
    })
  })

  it('a painted stroke is one step: laid down, stretched and let go', () => {
    const arrangement = new Arrangement()
    arrangement.beginGesture()
    arrangement.commit([stroke({ durationSec: 0.5, fixedLength: true })], 'Paint stroke')
    arrangement.commit(
      arrangement.strokes.map((item) => ({ ...item, durationSec: 6 })),
      'Paint stroke',
    )
    arrangement.endGesture()
    // The next edit is its own step.
    arrangement.commit(
      arrangement.strokes.map((item) => ({ ...item, muted: true })),
      'Mute',
    )
    arrangement.undo()
    expect(arrangement.strokes).toEqual([expect.objectContaining({ durationSec: 6, muted: false })])
    arrangement.undo()
    expect(arrangement.strokes).toEqual([])
  })

  it('an erase across several strokes is one step', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ startSec: 0 }), stroke({ id: 'b', startSec: 6, row: 0 })], 'Paint')
    arrangement.beginGesture()
    for (const id of ['a', 'b']) {
      arrangement.commit(
        arrangement.strokes.flatMap((item) => (item.id === id ? eraseSpan(item, 2, 8) : [item])),
        'Erase',
      )
    }
    arrangement.endGesture()
    expect(arrangement.strokes.map((item) => [item.startSec, item.durationSec])).toEqual([
      [0, 2],
      [8, 2],
    ])
    arrangement.undo()
    expect(arrangement.strokes.map((item) => [item.id, item.startSec, item.durationSec])).toEqual([
      ['a', 0, 4],
      ['b', 6, 4],
    ])
  })

  it('a stroke laid down before its sound decoded takes the sound’s length when it arrives', () => {
    const arrangement = new Arrangement()
    const dropped = createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 4 })
    const painted = createSampleRegion({
      sampleId: 7,
      name: 'Rain',
      url: '/rain.wav',
      startSec: 20,
      durationSec: 3,
      fixedLength: true,
    })
    arrangement.commit([dropped, painted], 'Paint')
    expect(arrangement.strokes.map((item) => item.sourceDurationSec)).toEqual([null, null])

    arrangement.sourceLoaded(7, 8)
    expect(arrangement.strokes).toEqual([
      // Dropped whole: it becomes the whole sound.
      expect.objectContaining({ id: dropped.id, durationSec: 8, sourceDurationSec: 8 }),
      // Painted to a length: it keeps it.
      expect.objectContaining({ id: painted.id, durationSec: 3, sourceDurationSec: 8 }),
    ])
    expect(soundsOf(arrangement.score)[0].durationSec).toBe(8)
    // Learning the length is not an edit: one undo takes the strokes off.
    arrangement.undo()
    expect(arrangement.strokes).toEqual([])
    // And bringing them back does not forget what was learned.
    arrangement.redo()
    expect(arrangement.strokes.map((item) => [item.durationSec, item.sourceDurationSec])).toEqual([
      [8, 8],
      [3, 8],
    ])
    expect(settledStrokes(arrangement.score)).toEqual(arrangement.strokes)
  })

  it('ignores a decoded length for a sound it does not hold', () => {
    const arrangement = new Arrangement()
    const listener = vi.fn()
    arrangement.onChange(listener)
    arrangement.sourceLoaded(7, 8)
    expect(listener).not.toHaveBeenCalled()
  })

  it('an undo that brings a neighbour back restores the crossfade with it', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ startSec: 0 })], 'Paint')
    arrangement.commit([...arrangement.strokes, stroke({ id: 'b', startSec: 3 })], 'Paint')
    arrangement.commit(
      arrangement.strokes.filter((item) => item.id !== 'a'),
      'Delete',
    )
    expect(track(arrangement.score, 7).clips.map((clip) => clip.fadeInSec)).toEqual([0])
    arrangement.undo()
    expect(
      track(arrangement.score, 7).clips.map((clip) => [clip.id, clip.fadeInSec, clip.fadeOutSec]),
    ).toEqual([
      ['a', 0, 1],
      ['b', 1, 0],
    ])
  })

  it('remembers the loop switch, and switching it is an undo step', () => {
    const arrangement = new Arrangement()
    expect(arrangement.snapshot.loopEnabled).toBe(true)
    arrangement.setLoopEnabled(false)
    expect(arrangement.snapshot.loopEnabled).toBe(false)
    expect(new Arrangement(parseScore(arrangement.serialize())).snapshot.loopEnabled).toBe(false)

    arrangement.undo()
    expect(arrangement.snapshot.loopEnabled).toBe(true)
    expect(arrangement.snapshot.canUndo).toBe(false)
    arrangement.redo()
    expect(arrangement.snapshot.loopEnabled).toBe(false)

    // Asked for what it already is, it is no step.
    arrangement.undo()
    arrangement.setLoopEnabled(true)
    expect(arrangement.snapshot.canUndo).toBe(false)
    expect(arrangement.snapshot.canRedo).toBe(true)
  })

  it('makes two quick flicks of the loop switch two undo steps', () => {
    const arrangement = new Arrangement()
    arrangement.setLoopEnabled(false)
    arrangement.setLoopEnabled(true)
    arrangement.undo()
    expect(arrangement.snapshot.loopEnabled).toBe(false)
    arrangement.undo()
    expect(arrangement.snapshot.loopEnabled).toBe(true)
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  describe('realign', () => {
    const LOOP = 32
    /** An arrangement with one stroke of each sound, the sounds first used in this order. */
    function painted(...sampleIds: number[]): Arrangement {
      const arrangement = new Arrangement()
      arrangement.commit(
        sampleIds.map((sampleId, index) => stroke({ id: `s${index}`, sampleId, startSec: index * 4 })),
        'Paint',
      )
      return arrangement
    }
    const lanes = (arrangement: Arrangement) =>
      soundsOf(arrangement.score).map((sound) => sound.laneSec)

    it('starts off: every lane is the field, and no track carries a length', () => {
      const arrangement = painted(7, 8, 9)
      expect(arrangement.snapshot.realign).toBe('off')
      expect(arrangement.snapshot.meetsEverySec).toBe(LOOP)
      expect(lanes(arrangement)).toEqual([LOOP, LOOP, LOOP])
      expect(track(arrangement.score, 8).loopLengthSec).toBeUndefined()
    })

    it('gives every sound the lane length the choice asks for, in one undo step', () => {
      const arrangement = painted(7, 8, 9)
      const steps = arrangement.undoSteps.length
      arrangement.setRealign('1h')
      const plan = realignPlan('1h', 3, LOOP)
      expect(arrangement.snapshot.realign).toBe('1h')
      expect(lanes(arrangement)).toEqual(plan.lengthsSec)
      // The first sound keeps the field's loop, so it carries no length of its own.
      expect(track(arrangement.score, 7).loopLengthSec).toBeUndefined()
      expect(track(arrangement.score, 8).loopLengthSec).toBe(plan.lengthsSec[1])
      expect(arrangement.snapshot.meetsEverySec).toBe(realignHorizonSec('1h', LOOP))
      expect(arrangement.undoSteps.length).toBe(steps + 1)

      expect(arrangement.undo()).toBe(true)
      expect(arrangement.snapshot.realign).toBe('off')
      expect(lanes(arrangement)).toEqual([LOOP, LOOP, LOOP])
      expect(arrangement.redo()).toBe(true)
      expect(lanes(arrangement)).toEqual(plan.lengthsSec)
    })

    it('leaves every stroke as it was painted', () => {
      const arrangement = painted(7, 8, 9)
      const before = arrangement.strokes
      arrangement.setRealign('never')
      expect(arrangement.strokes).toEqual(before)
    })

    it('gives a sound first used later its length without moving the others', () => {
      const arrangement = painted(7, 8)
      arrangement.setRealign('8h')
      const two = lanes(arrangement)
      const steps = arrangement.undoSteps.length
      arrangement.ensureSound({ sampleId: 9, name: 'Bells' })
      expect(lanes(arrangement)).toEqual(realignPlan('8h', 3, LOOP).lengthsSec)
      expect(lanes(arrangement).slice(0, 2)).toEqual(two)
      // Not an edit of its own.
      expect(arrangement.undoSteps.length).toBe(steps)
    })

    it('keeps a recorded take on the field\u2019s loop, and out of the count', () => {
      const take = takeSampleId(1)
      const arrangement = painted(7, take, 8)
      arrangement.setRealign('8h')
      const plan = realignPlan('8h', 2, LOOP)
      expect(lanes(arrangement)).toEqual([plan.lengthsSec[0], LOOP, plan.lengthsSec[1]])
      expect(track(arrangement.score, take).loopLengthSec).toBeUndefined()
    })

    it('meets when the painted lanes do: a sound with no strokes left does not count', () => {
      const arrangement = painted(7, 8, 9)
      arrangement.setRealign('never')
      const plan = realignPlan('never', 3, LOOP)
      expect(meetsEverySecOf(arrangement.score)).toBe(plan.meetsEverySec([0, 1, 2]))
      arrangement.commit(
        arrangement.strokes.filter((item) => item.sampleId !== 9),
        'Delete',
      )
      expect(arrangement.snapshot.meetsEverySec).toBe(plan.meetsEverySec([0, 1]))
      // Its lane keeps its length for when it is painted again.
      expect(lanes(arrangement)).toEqual(plan.lengthsSec)
    })

    it('goes back to the field with the loop off, and comes back with it', () => {
      const arrangement = painted(7, 8)
      arrangement.setRealign('10m')
      const lengths = lanes(arrangement)
      arrangement.setLoopEnabled(false)
      expect(lanes(arrangement)).toEqual([LOOP, LOOP])
      expect(arrangement.snapshot.realign).toBe('10m')
      arrangement.setLoopEnabled(true)
      expect(lanes(arrangement)).toEqual(lengths)
    })

    it('is saved with the arrangement, lengths and all', () => {
      const arrangement = painted(7, 8, 9)
      arrangement.setRealign('never')
      const reopened = new Arrangement(parseScore(arrangement.serialize()))
      expect(reopened.snapshot.realign).toBe('never')
      expect(lanes(reopened)).toEqual(lanes(arrangement))
      expect(laneOps(reopened.score)).toEqual([])
    })

    it('settles the lanes of a sound that an undo knew nothing of', () => {
      const arrangement = painted(7, 8)
      arrangement.setRealign('1h')
      arrangement.setRealign('8h')
      arrangement.ensureSound({ sampleId: 9, name: 'Bells' })
      expect(arrangement.undo()).toBe(true)
      expect(arrangement.snapshot.realign).toBe('1h')
      expect(lanes(arrangement)).toEqual(realignPlan('1h', 3, LOOP).lengthsSec)
    })

    it('writes nothing when the choice is what it already was', () => {
      const arrangement = painted(7, 8)
      arrangement.setRealign('1h')
      const steps = arrangement.undoSteps.length
      const score = arrangement.score
      arrangement.setRealign('1h')
      expect(arrangement.score).toBe(score)
      expect(arrangement.undoSteps.length).toBe(steps)
    })

    it('reads an entry it cannot make sense of as off', () => {
      const score = createArrangementScore()
      score.meta = { realign: { every: 'fortnight' } }
      expect(realignOf(score)).toBe('off')
      score.meta = { realign: 'never' }
      expect(realignOf(score)).toBe('off')
    })

    it('comes with a saved session that is opened, and goes with a new one', () => {
      const other = painted(7, 8, 9)
      other.setRealign('8h')
      const saved = parseScore(other.serialize())

      const arrangement = painted(3)
      arrangement.replace(saved)
      expect(arrangement.snapshot.realign).toBe('8h')
      expect(lanes(arrangement)).toEqual(realignPlan('8h', 3, LOOP).lengthsSec)
      expect(arrangement.snapshot.canUndo).toBe(false)

      arrangement.replace()
      expect(arrangement.snapshot.realign).toBe('off')
      expect(arrangement.snapshot.meetsEverySec).toBe(LOOP)
    })

    describe('at another tempo', () => {
      afterEach(() => {
        setFieldTempo(DEFAULT_BPM)
      })

      it('plans the lanes over the field as the tempo makes it, in the change that sets the tempo', () => {
        const arrangement = painted(7, 8, 9)
        arrangement.setRealign('10m')
        const steps = arrangement.undoSteps.length
        // Sixteen bars at 96 bpm are 40 s: fifteen passes of the field in ten minutes.
        arrangement.setTempo(96, 'session')
        expect(LOOP_LENGTH_SEC).toBe(40)
        expect(lanes(arrangement)).toEqual(realignPlan('10m', 3, 40).lengthsSec)
        expect(lanes(arrangement)[0]).toBe(40)
        expect(track(arrangement.score, 7).loopLengthSec).toBeUndefined()
        expect(track(arrangement.score, 8).loopLengthSec).toBeGreaterThan(40)
        expect(arrangement.snapshot.meetsEverySec).toBe(600)
        // A Link session's tempo is not an undo step, and neither is what it did to the lanes.
        expect(arrangement.undoSteps).toHaveLength(steps)
      })

      it('keeps the first lane on the field at a tempo that makes it a length no float holds', () => {
        const arrangement = painted(7, 8, 9)
        arrangement.setRealign('1h')
        for (const bpm of [98.5, 131.07, 77]) {
          arrangement.setTempo(bpm)
          const fieldSec = 3840 / bpm
          expect(LOOP_LENGTH_SEC).toBe(fieldSec)
          expect(track(arrangement.score, 7).loopLengthSec).toBeUndefined()
          expect(lanes(arrangement)).toEqual(realignPlan('1h', 3, fieldSec).lengthsSec)
          expect(arrangement.snapshot.meetsEverySec).toBe(realignHorizonSec('1h', fieldSec))
        }
      })

      it('gives every lane back to the field when the tempo changes with realign off', () => {
        const arrangement = painted(7, 8)
        arrangement.setTempo(60)
        expect(lanes(arrangement)).toEqual([64, 64])
        expect(track(arrangement.score, 8).loopLengthSec).toBeUndefined()
        expect(arrangement.snapshot.meetsEverySec).toBe(64)
      })

      it('puts lanes an undo brings back from a tempo the Link session has left on the field as it is now', () => {
        const arrangement = painted(7, 8, 9)
        arrangement.setRealign('10m')
        arrangement.setRealign('8h')
        arrangement.setTempo(96, 'session')
        // Back to ten minutes, which was set when the field was 32 s.
        expect(arrangement.undo()).toBe(true)
        expect(arrangement.snapshot.realign).toBe('10m')
        expect(lanes(arrangement)).toEqual(realignPlan('10m', 3, 40).lengthsSec)
      })

      it('opens a piece saved at another tempo with its lanes as they were saved', () => {
        const other = painted(7, 8, 9)
        other.setRealign('1h')
        other.setTempo(90)
        const saved = parseScore(other.serialize())
        setFieldTempo(DEFAULT_BPM)
        const reopened = new Arrangement(saved)
        expect(reopened.bpm).toBe(90)
        expect(lanes(reopened)).toEqual(realignPlan('1h', 3, 3840 / 90).lengthsSec)
        expect(lanes(reopened)).toEqual(lanes(other))
      })
    })
  })

  it('starts with all of the depth, and turning it down is one undo step that rewrites every stroke', () => {
    const arrangement = new Arrangement()
    expect(arrangement.snapshot.depth).toBe(1)
    arrangement.commit([stroke({ row: 12 })], 'Paint')
    const clip = () => track(arrangement.score, 7).clips[0]
    const full = clip()
    expect(full.gainDb).toBe(strokePlace({ row: 12, rows: 2 }).levelDb)

    arrangement.setDepth(0.5)
    expect(arrangement.snapshot.depth).toBe(0.5)
    // Beside the marks every piece carries: that it was given its master limiter, that it holds the Master fader,
    // which version of a device, and which pan, its numbers are written for, and that its reverb is on the
    // master's chain (the mix an earlier build would read is 0).
    expect(arrangement.score.meta).toEqual({
      depth: { amount: 0.5 },
      masterLimiter: { given: true },
      mix: { held: true },
      deviceVersions: { compressor: 2, filter: 2 },
      oneChannel: { pan: 2 },
      reverb: { mix: 0 },
      beats: { a: 6 },
    })
    const half = strokePlace({ row: 12, rows: 2 }, 0.5)
    expect(clip()).toMatchObject({
      gainDb: half.levelDb,
      pan: half.pan,
      lowpassHz: half.lowpassHz,
      spaceDb: half.spaceDb,
    })
    // The stroke itself has not moved.
    expect(arrangement.strokes[0].row).toBe(12)

    arrangement.undo()
    expect(arrangement.snapshot.depth).toBe(1)
    expect(clip()).toEqual(full)
    arrangement.redo()
    expect(arrangement.snapshot.depth).toBe(0.5)
    expect(clip().gainDb).toBe(half.levelDb)
  })

  it('a flat field takes every stroke’s place off its clip', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ row: 12 })], 'Paint')
    arrangement.setDepth(0)
    const [clip] = track(arrangement.score, 7).clips
    expect(clip.gainDb).toBe(0)
    expect(clip).not.toHaveProperty('pan')
    expect(clip).not.toHaveProperty('lowpassHz')
    expect(clip).not.toHaveProperty('spaceDb')
    // A stroke painted onto the flat field has none either.
    arrangement.commit([...arrangement.strokes, stroke({ id: 'b', startSec: 12, row: 20 })], 'Paint')
    expect(track(arrangement.score, 7).clips[1]).not.toHaveProperty('pan')
  })

  it('depth changes that follow one another are one undo step, until another edit comes between', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ row: 12 })], 'Paint')
    arrangement.setDepth(0.9)
    arrangement.setDepth(0.8)
    arrangement.setDepth(0.7)
    arrangement.undo()
    expect(arrangement.snapshot.depth).toBe(1)
    expect(arrangement.strokes).toHaveLength(1)
    arrangement.redo()
    expect(arrangement.snapshot.depth).toBe(0.7)

    arrangement.commit([...arrangement.strokes, stroke({ id: 'b', startSec: 12 })], 'Paint')
    arrangement.setDepth(0.6)
    arrangement.undo()
    expect(arrangement.snapshot.depth).toBe(0.7)
    expect(arrangement.strokes).toHaveLength(2)
    // Setting it to what it already is writes nothing.
    const { score } = arrangement
    arrangement.setDepth(0.7)
    expect(arrangement.score).toBe(score)
  })

  it('an edit that follows a depth change is its own undo step', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ row: 12 })], 'Paint')
    arrangement.setDepth(0.5)
    arrangement.commit([{ ...arrangement.strokes[0], muted: true }], 'Mute')
    arrangement.undo()
    expect(arrangement.snapshot.depth).toBe(0.5)
    expect(arrangement.strokes[0].muted).toBe(false)
    arrangement.undo()
    expect(arrangement.snapshot.depth).toBe(1)
    expect(arrangement.strokes).toHaveLength(1)

    // The same on an empty field, where the depth change is a single operation, and across a drag.
    arrangement.setDepth(0.4)
    arrangement.beginGesture()
    arrangement.commit([{ ...arrangement.strokes[0], row: 4 }], 'Move')
    arrangement.commit([{ ...arrangement.strokes[0], row: 2 }], 'Move')
    arrangement.endGesture()
    arrangement.setDepth(0.3)
    arrangement.undo()
    expect(arrangement.snapshot.depth).toBe(0.4)
    expect(arrangement.strokes[0].row).toBe(2)
    arrangement.undo()
    expect(arrangement.snapshot.depth).toBe(0.4)
    expect(arrangement.strokes[0].row).toBe(12)
    arrangement.undo()
    expect(arrangement.snapshot.depth).toBe(1)
  })

  it('saves the depth with the arrangement', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ row: 12 })], 'Paint')
    arrangement.setDepth(0.25)
    const reopened = new Arrangement(parseScore(arrangement.serialize()))
    expect(reopened.snapshot.depth).toBe(0.25)
    expect(reopened.snapshot.canUndo).toBe(false)
    expect(track(reopened.score, 7).clips).toEqual(track(arrangement.score, 7).clips)
  })

  it('gives an arrangement saved before the field had depth its depth when it is opened', () => {
    const flat = new Arrangement()
    flat.setDepth(0)
    flat.commit([stroke({ row: 12 })], 'Paint')
    // As it was saved then: no depth entry, and clips that name no place.
    const saved = parseScore(flat.serialize())
    delete saved.meta
    const opened = new Arrangement(saved)
    expect(opened.snapshot.depth).toBe(1)
    expect(opened.snapshot.canUndo).toBe(false)
    const place = strokePlace({ row: 12, rows: 2 })
    expect(track(opened.score, 7).clips[0]).toMatchObject({
      gainDb: place.levelDb,
      pan: place.pan,
      lowpassHz: place.lowpassHz,
      spaceDb: place.spaceDb,
    })
  })

  it('reads a depth entry it cannot make sense of as all of the depth', () => {
    const score = createArrangementScore()
    score.meta = { depth: 'deep' }
    expect(depthAmountOf(score)).toBe(1)
    score.meta = { depth: { amount: 4 } }
    expect(depthAmountOf(score)).toBe(1)
    score.meta = { depth: { amount: 0.3 } }
    expect(depthAmountOf(score)).toBe(0.3)
  })

  it('keeps one snapshot until something it shows changes', () => {
    const arrangement = new Arrangement()
    const listener = vi.fn()
    arrangement.onChange(listener)
    const empty = arrangement.snapshot
    expect(arrangement.snapshot).toBe(empty)
    arrangement.commit([stroke()], 'Paint')
    expect(listener).toHaveBeenCalled()
    const painted = arrangement.snapshot
    expect(painted).not.toBe(empty)
    expect(painted.canUndo).toBe(true)
    expect(painted.sounds.map((sound) => sound.strokes)).toEqual([1])
    // A change to the document the page does not draw from, such as a fader the mixer moved.
    arrangement.document.apply(
      { type: 'strip.set', owner: 'brush-7', param: 'level', value: 0.5 },
      { history: false },
    )
    expect(arrangement.snapshot).toBe(painted)
  })

  it('keeps the key and the chord loop: saved with the strokes, undone in turn with them', () => {
    const arrangement = new Arrangement()
    expect(arrangement.snapshot.key).toEqual(DEFAULT_SCALE_LOCK)
    expect(arrangement.snapshot.chords).toEqual(DEFAULT_CHORDS)
    // Neither is written until it is set: a new piece's meta says only that it has its master limiter, that it
    // holds the Master fader, which version of a device, and which pan, its numbers are written for, and that
    // its reverb is on the master's chain.
    expect(arrangement.score.meta).toEqual({
      masterLimiter: { given: true },
      mix: { held: true },
      deviceVersions: { compressor: 2, filter: 2 },
      oneChannel: { pan: 2 },
      reverb: { mix: 0 },
    })

    arrangement.setKey({ root: 2, scale: 'dorian' })
    arrangement.commit([stroke()], 'Paint')
    const swapped = withChord(DEFAULT_CHORDS, 1, 4)
    arrangement.setChords(swapped, 'Swap chord')
    arrangement.setChords(withChord(swapped, 3, 6), 'Swap chord')
    expect(arrangement.snapshot.chords.degrees).toEqual([0, 4, 5, 6])

    // A reload reads back what was there.
    const reloaded = new Arrangement(parseScore(arrangement.serialize())).snapshot
    expect(reloaded.key).toEqual({ root: 2, scale: 'dorian' })
    expect(reloaded.chords.degrees).toEqual([0, 4, 5, 6])
    expect(reloaded.strokes).toHaveLength(1)

    // Two quick swaps are two steps; the stroke and the key come off after them.
    arrangement.undo()
    expect(arrangement.snapshot.chords).toEqual(swapped)
    arrangement.undo()
    expect(arrangement.snapshot.chords).toEqual(DEFAULT_CHORDS)
    expect(arrangement.strokes).toHaveLength(1)
    arrangement.undo()
    expect(arrangement.strokes).toHaveLength(0)
    expect(arrangement.snapshot.key).toEqual({ root: 2, scale: 'dorian' })
    arrangement.undo()
    expect(arrangement.snapshot.key).toEqual(DEFAULT_SCALE_LOCK)
    expect(arrangement.snapshot.canUndo).toBe(false)
    arrangement.redo()
    arrangement.redo()
    arrangement.redo()
    arrangement.redo()
    expect(arrangement.snapshot.chords.degrees).toEqual([0, 4, 5, 6])
    expect(arrangement.snapshot.key).toEqual({ root: 2, scale: 'dorian' })
  })

  it('keeps Drift with the chords: saved, and an undo step, while the chords it drifts from stay put', () => {
    const arrangement = new Arrangement()
    const swapped = withChord(DEFAULT_CHORDS, 1, 4)
    arrangement.setChords(swapped, 'Swap chord')
    arrangement.setChords({ ...swapped, drift: true }, 'Drift on')
    expect(arrangement.snapshot.chords).toEqual({ ...swapped, drift: true })
    expect(arrangement.document.history.undoStack).toHaveLength(2)
    const reloaded = new Arrangement(parseScore(arrangement.serialize())).snapshot.chords
    expect(reloaded).toEqual({ ...swapped, drift: true })
    arrangement.undo()
    expect(arrangement.snapshot.chords).toEqual(swapped)
    arrangement.undo()
    expect(arrangement.snapshot.chords).toEqual(DEFAULT_CHORDS)
  })

  it('has a seed: 1 for a new piece and for one saved before there was a seed, and a change is one undo step', () => {
    const arrangement = new Arrangement()
    expect(arrangement.snapshot.seed).toBe(1)
    expect(arrangement.score.transport.seed).toBe(1)
    expect(arrangement.snapshot.canUndo).toBe(false)

    arrangement.setSeed(4242)
    arrangement.setSeed(7)
    expect(arrangement.snapshot.seed).toBe(7)
    expect(arrangement.score.transport.seed).toBe(7)
    // Saved with the piece.
    expect(new Arrangement(parseScore(arrangement.serialize())).snapshot.seed).toBe(7)
    // Two seeds tried one after the other are two steps: the take before is one undo away.
    arrangement.undo()
    expect(arrangement.snapshot.seed).toBe(4242)
    arrangement.undo()
    expect(arrangement.snapshot.seed).toBe(1)
    expect(arrangement.snapshot.canUndo).toBe(false)
    arrangement.redo()
    expect(arrangement.snapshot.seed).toBe(4242)

    // The same seed again writes nothing; one out of range is brought into it.
    const steps = arrangement.document.history.undoStack.length
    arrangement.setSeed(4242)
    expect(arrangement.document.history.undoStack).toHaveLength(steps)
    arrangement.setSeed(123_456)
    expect(arrangement.snapshot.seed).toBe(9999)
    arrangement.setSeed(0)
    expect(arrangement.snapshot.seed).toBe(1)

    // A piece from before the seed: opened, it has the one a new piece starts on, and nothing to undo.
    const old = parseScore(new Arrangement().serialize())
    delete old.transport.seed
    const opened = new Arrangement(old)
    expect(opened.snapshot.seed).toBe(1)
    expect(opened.score.transport.seed).toBe(1)
    expect(opened.snapshot.canUndo).toBe(false)
  })

  it('keeps a stroke’s chance on its clip: saved, read back, and one undo step to change', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke(), stroke({ id: 'b', startSec: 10 })], 'Paint')
    expect(arrangement.strokes.map((painted) => painted.chance)).toEqual([1, 1])
    // Every pass is the absence of a chance: the clip says nothing.
    expect(track(arrangement.score, 7).clips.every((clip) => !('chance' in clip))).toBe(true)

    arrangement.commit(
      arrangement.strokes.map((painted) => (painted.id === 'b' ? { ...painted, chance: 2 / 3 } : painted)),
      'Edit stroke',
    )
    expect(track(arrangement.score, 7).clips.map((clip) => clip.chance)).toEqual([undefined, 2 / 3])
    expect(arrangement.strokes.map((painted) => painted.chance)).toEqual([1, 2 / 3])
    const reloaded = new Arrangement(parseScore(arrangement.serialize()))
    expect(reloaded.strokes.map((painted) => painted.chance)).toEqual([1, 2 / 3])

    arrangement.undo()
    expect(arrangement.strokes.map((painted) => painted.chance)).toEqual([1, 1])
    arrangement.redo()
    // Back to every pass takes the chance off the clip again.
    arrangement.commit(
      arrangement.strokes.map((painted) => ({ ...painted, chance: 1 })),
      'Edit stroke',
    )
    expect(track(arrangement.score, 7).clips.every((clip) => (clip.chance ?? 1) === 1)).toBe(true)
    expect(arrangement.strokes.map((painted) => painted.chance)).toEqual([1, 1])
  })

  it('writes nothing when the key or the chords are what they already were', () => {
    const arrangement = new Arrangement()
    const listener = vi.fn()
    arrangement.onChange(listener)
    arrangement.setKey({ ...DEFAULT_SCALE_LOCK })
    arrangement.setChords({ ...DEFAULT_CHORDS, degrees: [...DEFAULT_CHORDS.degrees] }, 'Swap chord')
    expect(listener).not.toHaveBeenCalled()
    expect(arrangement.snapshot.canUndo).toBe(false)
    // The chords keep their identity while only the key changes, and the other way round.
    const before = arrangement.snapshot
    arrangement.setKey({ root: 7, scale: 'lydian' })
    expect(arrangement.snapshot.chords).toBe(before.chords)
    const keyed = arrangement.snapshot
    arrangement.setChords(withChord(DEFAULT_CHORDS, 0, 5), 'Swap chord')
    expect(arrangement.snapshot.key).toBe(keyed.key)
    expect(arrangement.snapshot.chords).not.toBe(keyed.chords)
  })

  it('reads a key or chords it cannot make sense of as the defaults', () => {
    const score = createArrangementScore()
    score.meta = { key: { root: 14, scale: 'blues' }, chords: 'four of them' }
    const { key, chords } = new Arrangement(score).snapshot
    expect(key).toEqual(DEFAULT_SCALE_LOCK)
    expect(chords).toEqual(DEFAULT_CHORDS)
  })

  it('mixer and effect edits written to the same document undo in turn with the strokes', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    arrangement.document.apply({ type: 'strip.mute', owner: 'brush-7', mute: true })
    arrangement.commit(
      arrangement.strokes.map((item) => ({ ...item, startSec: 9 })),
      'Move',
    )
    arrangement.undo()
    expect(arrangement.strokes[0].startSec).toBe(3)
    expect(track(arrangement.score, 7).strip.mute).toBe(true)
    arrangement.undo()
    expect(track(arrangement.score, 7).strip.mute).toBe(false)
    expect(arrangement.strokes).toHaveLength(1)
  })

  it('takes another arrangement in place of its own, with nothing left to undo back to', () => {
    const other = new Arrangement()
    other.commit([stroke({ id: 'theirs', sampleId: 9, name: 'Bell', url: '/bell.wav' })], 'Paint')
    const saved = parseScore(other.serialize())

    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    arrangement.commit([stroke(), stroke({ id: 'b', startSec: 12 })], 'Paint')
    arrangement.undo()
    const listener = vi.fn()
    arrangement.onChange(listener)

    arrangement.replace(saved)
    expect(listener).toHaveBeenCalled()
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['theirs'])
    expect(soundsOf(arrangement.score).map((sound) => sound.sampleId)).toEqual([9])
    expect(arrangement.snapshot).toMatchObject({ canUndo: false, canRedo: false })
    expect(arrangement.undo()).toBe(false)
    expect(arrangement.redo()).toBe(false)

    // What is painted next is an ordinary step on top of it.
    arrangement.commit([...arrangement.strokes, stroke({ id: 'mine' })], 'Paint')
    arrangement.undo()
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['theirs'])
  })

  it('numbers the steps of a new piece on from the piece before, so no number comes twice', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    arrangement.setDepth(0.5)
    const before = arrangement.undoSteps
    expect(before).toHaveLength(2)

    arrangement.replace()
    expect(arrangement.undoSteps).toEqual([])
    arrangement.commit([stroke({ id: 'b' })], 'Paint')
    arrangement.setDepth(0.25)
    // Whoever kept the number of a step of the piece before does not find it among this one's.
    expect(arrangement.undoSteps).toHaveLength(2)
    expect(arrangement.undoSteps.filter((step) => before.includes(step))).toEqual([])

    // A step taken back for good is still told from the one redo would bring back.
    const mark = arrangement.undoSteps
    arrangement.commit([...arrangement.strokes, stroke({ id: 'c', startSec: 12 })], 'Paint')
    expect(arrangement.undoSince(mark)).toBe(true)
    expect(arrangement.snapshot.canRedo).toBe(false)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.snapshot.canRedo).toBe(true)
  })

  it('numbers the steps on as well when the engine loads an empty piece over one it cannot play', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    arrangement.setDepth(0.5)
    const before = arrangement.undoSteps
    expect(before).toHaveLength(2)

    // Past `replace`, as `makePlayable` does when audio starts on a piece this build cannot render.
    arrangement.document.load(createArrangementScore())
    expect(arrangement.undoSteps).toEqual([])
    arrangement.commit([stroke({ id: 'b' })], 'Paint')
    arrangement.setDepth(0.25)
    expect(arrangement.undoSteps).toHaveLength(2)
    expect(arrangement.undoSteps.filter((step) => before.includes(step))).toEqual([])

    // And a piece opened after that is numbered on from both.
    const second = arrangement.undoSteps
    arrangement.replace()
    arrangement.commit([stroke({ id: 'c' })], 'Paint')
    arrangement.setDepth(0.75)
    expect(arrangement.undoSteps).toHaveLength(2)
    expect(arrangement.undoSteps.filter((step) => before.includes(step) || second.includes(step))).toEqual([])
  })

  it('counts the pieces that take the field, and nothing else', () => {
    const arrangement = new Arrangement()
    const first = arrangement.piece
    arrangement.commit([stroke()], 'Paint')
    arrangement.undo()
    arrangement.redo()
    arrangement.setDepth(0.5)
    expect(arrangement.piece).toBe(first)

    arrangement.replace()
    const second = arrangement.piece
    expect(second).not.toBe(first)
    // Past `replace` as well, as the engine loads an empty piece over one it cannot play.
    arrangement.document.load(createArrangementScore())
    expect(arrangement.piece).not.toBe(second)
    expect(arrangement.piece).not.toBe(first)
  })

  it('is empty again after a new one takes its place, even mid-gesture', () => {
    const arrangement = new Arrangement()
    arrangement.setDepth(0.5)
    arrangement.beginGesture()
    arrangement.commit([stroke()], 'Paint')

    arrangement.replace()
    expect(arrangement.strokes).toEqual([])
    expect(soundsOf(arrangement.score)).toEqual([])
    expect(depthAmountOf(arrangement.score)).toBe(1)
    expect(arrangement.snapshot.canUndo).toBe(false)
    expect(parseScore(arrangement.serialize())).toEqual(parseScore(new Arrangement().serialize()))

    // The gesture it interrupted does not swallow the next two edits.
    arrangement.commit([stroke()], 'Paint')
    arrangement.commit([stroke(), stroke({ id: 'b', startSec: 12 })], 'Paint')
    arrangement.undo()
    expect(arrangement.strokes).toHaveLength(1)
  })

  it('marks each edit, and comes back to the mark when the edit is undone', () => {
    const arrangement = new Arrangement()
    expect(arrangement.editMark).toBe(0)

    arrangement.commit([stroke()], 'Paint')
    const painted = arrangement.editMark
    expect(painted).not.toBe(0)

    arrangement.commit([stroke({ startSec: 9 })], 'Move')
    const moved = arrangement.editMark
    expect(moved).not.toBe(painted)

    arrangement.undo()
    expect(arrangement.editMark).toBe(painted)
    arrangement.redo()
    expect(arrangement.editMark).toBe(moved)
    arrangement.undo()
    arrangement.undo()
    expect(arrangement.editMark).toBe(0)

    // A different edit from the same place is not mistaken for the one undone.
    arrangement.commit([stroke({ startSec: 20 })], 'Paint')
    expect(arrangement.editMark).not.toBe(painted)
    expect(arrangement.editMark).not.toBe(moved)
  })

  it('names the score with a change mark that moves with every change, an undo and another station\'s edit included', () => {
    const arrangement = new Arrangement()
    const empty = arrangement.changeMark
    // Read again with nothing changed, it is the same.
    expect(arrangement.changeMark).toBe(empty)

    arrangement.commit([stroke()], 'Paint')
    const painted = arrangement.changeMark
    expect(painted).not.toBe(empty)

    // Undone, the edit mark comes back and this one goes on: it never names two scores alike.
    arrangement.undo()
    expect(arrangement.editMark).toBe(0)
    const undone = arrangement.changeMark
    expect(undone).not.toBe(painted)
    expect(undone).not.toBe(empty)

    // What another station sends is outside the undo history: the edit mark stays, and this one moves.
    arrangement.applyForeign({ type: 'score.setMeta', patch: { age: { rows: 2 } } })
    expect(arrangement.editMark).toBe(0)
    expect(arrangement.changeMark).not.toBe(undone)
  })

  it('leaves the mark alone for what the app works out itself, and starts it over with a new arrangement', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    const painted = arrangement.editMark

    // The chords drifting is not among them any more: it writes nothing.
    arrangement.sourceLoaded(7, 12)
    expect(arrangement.editMark).toBe(painted)

    // The loop switch is a person's edit: it moves the mark, and undo brings it back.
    arrangement.setLoopEnabled(false)
    expect(arrangement.editMark).not.toBe(painted)
    arrangement.undo()
    expect(arrangement.editMark).toBe(painted)

    arrangement.replace()
    expect(arrangement.editMark).toBe(0)
  })

  it('soundOps is what ensureSound applies', () => {
    const arrangement = new Arrangement()
    expect(soundOps(arrangement.score, { sampleId: 7, name: 'Rain' }).map((op) => op.type)).toEqual([
      'source.add',
      'track.add',
      'lane.add',
    ])
    arrangement.ensureSound({ sampleId: 7, name: 'Rain' })
    expect(soundOps(arrangement.score, { sampleId: 7, name: 'Rain' })).toEqual([])
  })
})

describe('the vibe', () => {
  it('is clean in a new piece and in one saved before there were vibes', () => {
    const arrangement = new Arrangement()
    expect(arrangement.snapshot.vibe).toEqual(NO_VIBE)
    expect(arrangement.score.meta ?? {}).not.toHaveProperty(VIBE_META)
    arrangement.commit([stroke()], 'Paint')
    expect(new Arrangement(parseScore(arrangement.serialize())).snapshot.vibe).toEqual(NO_VIBE)
  })

  it('keeps the vibe in the document, saved with the piece', () => {
    const arrangement = new Arrangement()
    arrangement.setVibe({ id: 'tape' })
    expect(arrangement.snapshot.vibe).toEqual({ id: 'tape', amount: DEFAULT_VIBE_AMOUNT })
    expect(arrangement.score.meta).toMatchObject({ vibe: { id: 'tape', amount: DEFAULT_VIBE_AMOUNT } })
    arrangement.setVibe({ amount: 0.4 })
    const reopened = new Arrangement(parseScore(arrangement.serialize()))
    expect(reopened.snapshot.vibe).toEqual({ id: 'tape', amount: 0.4 })
    expect(reopened.snapshot.canUndo).toBe(false)
  })

  it('leaves the strokes as they are: the vibe is the room and the medium, not their place', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ row: 12 })], 'Paint')
    const before = track(arrangement.score, 7).clips
    arrangement.setVibe({ id: 'fog', amount: 1 })
    expect(track(arrangement.score, 7).clips).toEqual(before)
    expect(arrangement.strokes).toHaveLength(1)
  })

  it('picking another vibe is an undo step of its own each time', () => {
    const arrangement = new Arrangement()
    arrangement.setVibe({ id: 'tape' })
    arrangement.setVibe({ id: 'dust' })
    arrangement.setVibe({ id: 'grit' })
    arrangement.undo()
    expect(arrangement.snapshot.vibe.id).toBe('dust')
    arrangement.undo()
    expect(arrangement.snapshot.vibe.id).toBe('tape')
    arrangement.undo()
    expect(arrangement.snapshot.vibe).toEqual(NO_VIBE)
    arrangement.redo()
    expect(arrangement.snapshot.vibe.id).toBe('tape')
  })

  it('changes of the amount that follow one another are one undo step, until another edit comes between', () => {
    const arrangement = new Arrangement()
    arrangement.setVibe({ id: 'tape' })
    arrangement.setVibe({ amount: 0.6 })
    arrangement.setVibe({ amount: 0.5 })
    arrangement.setVibe({ amount: 0.4 })
    arrangement.undo()
    // Back to the vibe as it was picked, not to no vibe.
    expect(arrangement.snapshot.vibe).toEqual({ id: 'tape', amount: DEFAULT_VIBE_AMOUNT })
    arrangement.redo()
    expect(arrangement.snapshot.vibe.amount).toBe(0.4)

    arrangement.commit([stroke()], 'Paint')
    arrangement.setVibe({ amount: 0.3 })
    arrangement.undo()
    expect(arrangement.snapshot.vibe.amount).toBe(0.4)
    expect(arrangement.strokes).toHaveLength(1)
  })

  it('keeps the amount when the vibe changes, and takes both at once', () => {
    const arrangement = new Arrangement()
    arrangement.setVibe({ id: 'tape', amount: 0.25 })
    expect(arrangement.snapshot.vibe).toEqual({ id: 'tape', amount: 0.25 })
    arrangement.setVibe({ id: 'cassette' })
    expect(arrangement.snapshot.vibe).toEqual({ id: 'cassette', amount: 0.25 })
  })

  it('keeps the amount between none and all in whole percents', () => {
    const arrangement = new Arrangement()
    arrangement.setVibe({ id: 'tape', amount: 7 })
    expect(arrangement.snapshot.vibe.amount).toBe(1)
    arrangement.setVibe({ amount: -2 })
    expect(arrangement.snapshot.vibe.amount).toBe(0)
    arrangement.setVibe({ amount: 0.333 })
    expect(arrangement.snapshot.vibe.amount).toBe(0.33)
  })

  it('writes nothing for what it already is, and refuses a vibe it does not know', () => {
    const arrangement = new Arrangement()
    arrangement.setVibe({ id: 'tape', amount: 0.5 })
    const { score } = arrangement
    arrangement.setVibe({ id: 'tape' })
    arrangement.setVibe({ amount: 0.5 })
    arrangement.setVibe({})
    arrangement.setVibe({ id: 'vaporwave', amount: 1 })
    expect(arrangement.score).toBe(score)
    expect(arrangement.snapshot.vibe).toEqual({ id: 'tape', amount: 0.5 })
  })

  it('tells whoever follows the arrangement', () => {
    const arrangement = new Arrangement()
    const heard = vi.fn()
    arrangement.onChange(heard)
    arrangement.setVibe({ id: 'glass' })
    expect(heard).toHaveBeenCalled()
    expect(arrangement.snapshot.vibe.id).toBe('glass')
  })
})

describe('strokes that age', () => {
  const wall = ROOM_ROWS - 2

  /** An arrangement that ages, with a stroke painted in each of two steps and both left alone since. */
  function aging(rows = 2): Arrangement {
    const arrangement = new Arrangement()
    arrangement.setAge(rows)
    arrangement.commit([stroke()], 'Paint')
    arrangement.commit([...arrangement.strokes, stroke({ id: 'b', startSec: 12, row: 4 })], 'Paint')
    // The loop comes round once: what was just painted sat that pass out.
    arrangement.age()
    return arrangement
  }

  const rowsOf = (arrangement: Arrangement) => arrangement.strokes.map((item) => [item.id, item.row])

  it('keeps every stroke where it was put until the piece is told to age', () => {
    const arrangement = new Arrangement()
    expect(arrangement.snapshot.age).toBe(0)
    arrangement.commit([stroke()], 'Paint')
    arrangement.age()
    expect(arrangement.age(5)).toEqual([])
    expect(rowsOf(arrangement)).toEqual([['a', 0]])
  })

  it('keeps how fast it ages in the document, as an undo step', () => {
    const arrangement = new Arrangement()
    arrangement.setAge(2)
    expect(arrangement.snapshot.age).toBe(2)
    expect(arrangement.score.meta).toMatchObject({ age: { rows: 2 } })
    expect(new Arrangement(parseScore(arrangement.serialize())).snapshot.age).toBe(2)
    arrangement.undo()
    expect(arrangement.snapshot.age).toBe(0)
    // A number that is no setting takes the nearest one.
    arrangement.setAge(3)
    expect(arrangement.snapshot.age).toBe(4)
  })

  it('sinks the strokes left alone a step each time the loop comes round', () => {
    const arrangement = aging()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 0],
      ['b', 4],
    ])
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 2],
      ['b', 6],
    ])
    arrangement.age(2)
    expect(rowsOf(arrangement)).toEqual([
      ['a', 6],
      ['b', 10],
    ])
  })

  it('writes the place a stroke has sunk to onto its clip, so it plays from there', () => {
    const arrangement = aging()
    arrangement.age(3)
    const clip = track(arrangement.score, 7).clips[0]
    const place = strokePlace({ row: 6, rows: 2 })
    expect(clip.meta).toEqual({ paint: { row: 6, rows: 2, z: 1 } })
    expect(clip.gainDb).toBe(strokeGainDb(2) + place.levelDb)
    expect(clip.pan).toBe(place.pan)
    expect(clip.lowpassHz).toBe(place.lowpassHz)
    expect(clip.spaceDb).toBe(place.spaceDb)
  })

  it('lets a stroke that was painted or changed since the loop came round sit the pass out', () => {
    const arrangement = aging()
    arrangement.age()
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'a' ? { ...item, startSec: 5 } : item)),
      'Move',
    )
    arrangement.commit([...arrangement.strokes, stroke({ id: 'c', startSec: 20 })], 'Paint')
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 2],
      ['b', 8],
      ['c', 0],
    ])
    // Left alone again, they go on down with the rest.
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 4],
      ['b', 10],
      ['c', 2],
    ])
  })

  it('counts a change of a stroke’s chance as work on it: it sits the pass out, and so does its undo', () => {
    const arrangement = aging()
    arrangement.age()
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'a' ? { ...item, chance: 0.5 } : item)),
      'Sounds',
    )
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 2],
      ['b', 8],
    ])
    // Taking the chance back is work on the stroke too.
    arrangement.undo()
    expect(arrangement.strokes.map((item) => item.chance)).toEqual([1, 1])
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 2],
      ['b', 10],
    ])
  })

  it('forgets what was touched during a pass the piece kept its strokes through', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    // The loop comes round with nothing ageing, and then the piece is told to age.
    arrangement.age()
    arrangement.setAge(2)
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([['a', 2]])
  })

  it('lets a stroke a copy was dragged off sit out the passes the drag held up, as the copy does', () => {
    const arrangement = aging()
    arrangement.beginGesture()
    // The loop comes round with the pointer down on the stroke.
    expect(arrangement.age()).toEqual([])
    // The copy is laid beside it, and the stroke itself is written back as it was.
    arrangement.commit([...arrangement.strokes], 'Edit stroke')
    arrangement.commit([...arrangement.strokes, stroke({ id: 'c', startSec: 20 })], 'Duplicate stroke')
    arrangement.hold('a')
    arrangement.endGesture()
    // The stroke that was in hand stays where it stood, with its copy; the one left alone sinks.
    expect(rowsOf(arrangement)).toEqual([
      ['a', 0],
      ['b', 6],
      ['c', 0],
    ])
    // It was in hand after the loop came round, so it sits the pass that is playing out too.
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 0],
      ['b', 8],
      ['c', 0],
    ])
    // A stroke that is not on the field is not held.
    arrangement.hold('nobody')
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 2],
      ['b', 10],
      ['c', 2],
    ])
  })

  it('keeps the stroke a copy was dragged off in hand through a step taken mid-drag', () => {
    const arrangement = aging()
    arrangement.beginGesture()
    // The copy is laid beside the stroke it was dragged off.
    arrangement.commit([...arrangement.strokes, stroke({ id: 'c', startSec: 20 })], 'Duplicate stroke')
    arrangement.hold('a')
    // The loop is duplicated from the keys with the pointer still down: the
    // gesture closes for that step and opens again, still holding the two.
    expect(arrangement.duplicateBars()).toBe(true)
    const move = (startSec: number) =>
      arrangement.commit(
        arrangement.strokes.map((item) => (item.id === 'c' ? { ...item, startSec } : item)),
        'Move stroke',
      )
    // The drag goes on, and the loop comes round twice before it is let go.
    move(21)
    arrangement.age()
    move(22)
    arrangement.age()
    arrangement.endGesture()
    const rows = new Map(arrangement.strokes.map((item) => [item.id, item.row]))
    expect(rows.get('a')).toBe(0)
    expect(rows.get('c')).toBe(0)
  })

  it('waits for an open gesture to end before a pass of age lands', () => {
    const arrangement = aging()
    const held = arrangement.strokes[0]
    arrangement.beginGesture()
    // The loop comes round with the pointer down on a stroke it has not moved yet.
    expect(arrangement.age()).toEqual([])
    expect(rowsOf(arrangement)).toEqual([
      ['a', 0],
      ['b', 4],
    ])
    // The drag writes the stroke from where it was picked up: nothing has aged under it.
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'a' ? { ...held, startSec: 5 } : item)),
      'Move',
    )
    arrangement.endGesture()
    // The pass lands: the stroke that was moved stays where it was put, the other sinks once.
    expect(rowsOf(arrangement)).toEqual([
      ['a', 0],
      ['b', 6],
    ])
    // It was moved after the loop came round, so it sits the pass that is playing out too.
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 0],
      ['b', 8],
    ])
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 2],
      ['b', 10],
    ])
    // The drag is one undo step, and the age is none.
    arrangement.undo()
    expect(arrangement.strokes.map((item) => [item.id, item.startSec, item.row])).toEqual([
      ['a', held.startSec, 2],
      ['b', 12, 10],
    ])
  })

  it('keeps a stroke worked on through several passes in front for all of them', () => {
    const arrangement = aging()
    arrangement.beginGesture()
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'a' ? { ...item, startSec: 5 } : item)),
      'Move',
    )
    // The loop comes round twice before the stroke is let go.
    arrangement.age()
    arrangement.age()
    arrangement.endGesture()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 0],
      ['b', 8],
    ])
  })

  it('lets a stroke touched before a long gesture sit out the first of its passes only', () => {
    const arrangement = aging()
    arrangement.commit([...arrangement.strokes, stroke({ id: 'c', startSec: 20 })], 'Paint')
    arrangement.beginGesture()
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'a' ? { ...item, startSec: 5 } : item)),
      'Move',
    )
    arrangement.age()
    arrangement.age()
    arrangement.endGesture()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 0],
      ['b', 8],
      ['c', 2],
    ])
    // Nothing was touched since the loop last came round: all three go on down.
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 2],
      ['b', 10],
      ['c', 4],
    ])
  })

  it('sinks a stroke touched before the hold began for all but the first of the passes', () => {
    const arrangement = aging()
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'b' ? { ...item, startSec: 15 } : item)),
      'Move',
    )
    // The pointer goes down on the other stroke, and the loop comes round twice.
    arrangement.beginGesture()
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'a' ? { ...item, startSec: 5 } : item)),
      'Move',
    )
    arrangement.age()
    arrangement.age()
    arrangement.endGesture()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 0],
      // Touched before the pointer went down: it sat out the first pass, not both.
      ['b', 6],
    ])
  })

  it('ages a stroke that was held and let go without a change', () => {
    const arrangement = aging()
    arrangement.beginGesture()
    arrangement.age(2)
    arrangement.endGesture()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 4],
      ['b', 8],
    ])
    // Nothing is owed twice.
    arrangement.beginGesture()
    arrangement.endGesture()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 4],
      ['b', 8],
    ])
  })

  it('does not take a commit that changes nothing for a touch', () => {
    const arrangement = aging()
    arrangement.commit([...arrangement.strokes], 'Nothing')
    arrangement.commit(
      arrangement.strokes.map((item) => ({ ...item })),
      'Nothing',
    )
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 2],
      ['b', 6],
    ])
  })

  it('is no undo step: undo goes on stepping through what was done by hand', () => {
    const arrangement = aging()
    const steps = arrangement.undoSteps.length
    arrangement.age(3)
    expect(arrangement.undoSteps.length).toBe(steps)
    // Undoing the last stroke painted takes it off; the other stays as old as it has grown.
    arrangement.undo()
    expect(rowsOf(arrangement)).toEqual([['a', 6]])
    // Redo paints it again where it was painted.
    arrangement.redo()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 6],
      ['b', 4],
    ])
  })

  it('leaves what can be redone alone', () => {
    const arrangement = aging()
    arrangement.undo()
    expect(arrangement.snapshot.canRedo).toBe(true)
    arrangement.age(4)
    expect(arrangement.snapshot.canRedo).toBe(true)
    arrangement.redo()
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['a', 'b'])
  })

  it('puts a moved stroke back where the move began when the move is undone, and counts that as a touch', () => {
    const arrangement = aging()
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'a' ? { ...item, row: 10 } : item)),
      'Move',
    )
    arrangement.age(3)
    expect(rowsOf(arrangement)).toEqual([
      ['a', 14],
      ['b', 10],
    ])
    arrangement.undo()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 0],
      ['b', 10],
    ])
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 0],
      ['b', 12],
    ])
  })

  it('fades a stroke at the back wall and takes it off the field when it has faded away', () => {
    const arrangement = aging(4)
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'a' ? { ...item, row: wall } : item)),
      'Move',
    )
    arrangement.age()
    expect(arrangement.age()).toEqual([])
    expect(arrangement.strokes[0]).toMatchObject({ id: 'a', row: wall, gainDb: -12 })
    expect(track(arrangement.score, 7).clips[0].gainDb).toBe(
      strokeGainDb(2) - 12 + strokePlace({ row: wall, rows: 2 }).levelDb,
    )
    arrangement.age(2)
    expect(arrangement.strokes[0].gainDb).toBe(-36)
    expect(arrangement.age()).toEqual(['a'])
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['b'])
    expect(arrangement.snapshot.sounds[0].strokes).toBe(1)
  })

  /** An arrangement whose stroke `a` has aged away, with `b` still on its way down. */
  function agedAway(): Arrangement {
    const arrangement = aging(4)
    arrangement.commit(
      arrangement.strokes.map((item) =>
        item.id === 'a' ? { ...item, row: wall, gainDb: -30 } : item,
      ),
      'Move',
    )
    arrangement.age()
    expect(arrangement.age()).toEqual(['a'])
    return arrangement
  }

  it('keeps the clip of a stroke that aged away in the document, silent, so undo still finds it', () => {
    const arrangement = agedAway()
    const clip = track(arrangement.score, 7).clips.find((item) => item.id === 'a')
    expect(clip).toMatchObject({ muted: true })
    expect(clip?.meta?.paint).toMatchObject({ gone: true })
    // Nothing draws it, and it holds no row for a crossfade or a take.
    expect(strokesOf(arrangement.score).map((item) => item.id)).toEqual(['b'])
    // Age goes on over it.
    expect(arrangement.age()).toEqual([])
    expect(track(arrangement.score, 7).clips.map((item) => item.id)).toEqual(['a', 'b'])
  })

  it('does not take a tempo that is taken back for a touch: every stroke goes on ageing', () => {
    const arrangement = aging()
    arrangement.setTempo(60)
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 2],
      ['b', 6],
    ])
    // The undo moves every stroke to where its beat was, and handles none of them.
    arrangement.undo()
    expect(arrangement.bpm).toBe(120)
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 4],
      ['b', 8],
    ])
    setFieldTempo(DEFAULT_BPM)
  })

  it('brings a stroke that aged away back on its beat when the Link session changed the tempo meanwhile', () => {
    const arrangement = agedAway()
    const [beat] = [arrangement.score.meta?.beats].map((beats) => (beats as { a: number }).a)
    arrangement.setTempo(60, 'session')
    // Its clip is off the field and keeps its beat.
    expect(arrangement.score.meta?.beats).toMatchObject({ a: beat })
    arrangement.undo()
    expect(arrangement.strokes.find((item) => item.id === 'a')?.startSec).toBe(beat)
    expect(track(arrangement.score, 7).clips.find((item) => item.id === 'a')?.startSec).toBe(beat)
    setFieldTempo(DEFAULT_BPM)
  })

  it('takes the beat of a stroke that aged away out with its clip, in the step that undo takes back', () => {
    const arrangement = agedAway()
    const kept = arrangement.strokes
    arrangement.commit([...kept, stroke({ id: 'c', startSec: 20 })], 'Paint')
    expect(track(arrangement.score, 7).clips.map((item) => item.id)).not.toContain('a')
    expect(Object.keys(arrangement.score.meta?.beats ?? {}).sort()).toEqual(['b', 'c'])
    // The same strokes again are no step at all: nothing is left over to tidy.
    const steps = arrangement.undoSteps.length
    arrangement.commit(arrangement.strokes, 'Paint')
    expect(arrangement.undoSteps.length).toBe(steps)
    arrangement.undo()
    expect(track(arrangement.score, 7).clips.map((item) => item.id)).toContain('a')
    expect(Object.keys(arrangement.score.meta?.beats ?? {}).sort()).toEqual(['a', 'b'])
  })

  it('brings a stroke that aged away back when the last thing done to it is undone', () => {
    const arrangement = agedAway()
    arrangement.undo()
    // As it stood before the move, and sounding.
    expect(arrangement.strokes.find((item) => item.id === 'a')).toMatchObject({
      row: 0,
      gainDb: 0,
      muted: false,
    })
    const clip = track(arrangement.score, 7).clips.find((item) => item.id === 'a')
    expect(clip?.muted ?? false).toBe(false)
    expect(clip?.meta?.paint).not.toHaveProperty('gone')
    // And redo sends it back to the wall, where it was moved to.
    arrangement.redo()
    expect(arrangement.strokes.find((item) => item.id === 'a')).toMatchObject({
      row: wall,
      gainDb: -30,
      muted: false,
    })
  })

  it('takes the strokes that aged away out with the next edit made by hand, and undo puts them back unseen', () => {
    const arrangement = agedAway()
    arrangement.commit([...arrangement.strokes, stroke({ id: 'c', startSec: 20 })], 'Paint')
    expect(track(arrangement.score, 7).clips.map((item) => item.id)).toEqual(['b', 'c'])
    arrangement.undo()
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['b'])
    expect(track(arrangement.score, 7).clips.map((item) => item.id).sort()).toEqual(['a', 'b'])
    // Every step before it can still be undone.
    while (arrangement.snapshot.canUndo) arrangement.undo()
    expect(arrangement.strokes).toEqual([])
  })

  it('makes no step of an edit that changes nothing, even with aged strokes to clear out', () => {
    const arrangement = agedAway()
    const steps = arrangement.undoSteps.length
    arrangement.commit([...arrangement.strokes], 'Nothing')
    expect(arrangement.undoSteps.length).toBe(steps)
  })

  it('drops the strokes that aged away when the arrangement is opened again', () => {
    const arrangement = agedAway()
    const opened = new Arrangement(parseScore(arrangement.serialize()))
    expect(opened.strokes.map((item) => item.id)).toEqual(['b'])
    expect(track(opened.score, 7).clips.map((item) => item.id)).toEqual(['b'])
    expect(opened.snapshot.canUndo).toBe(false)
  })

  it('keeps a muted stroke muted, in arrangements saved before and after', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ muted: true }), stroke({ id: 'b', startSec: 12 })], 'Paint')
    expect(track(arrangement.score, 7).clips[0]).toMatchObject({ muted: true })
    expect(track(arrangement.score, 7).clips[0].meta?.paint).toMatchObject({ mute: true })

    // As it was saved before the mute was written with what the field knows.
    const saved = JSON.parse(arrangement.serialize()) as Score
    track(saved, 7).clips[0].meta = { paint: { row: 0, rows: 2, z: 1 } }
    const opened = new Arrangement(saved)
    expect(opened.strokes.map((item) => item.muted)).toEqual([true, false])
    expect(track(opened.score, 7).clips[0].meta?.paint).toMatchObject({ mute: true })

    // Unmuting is the user's to do, and to undo.
    opened.commit(
      opened.strokes.map((item) => ({ ...item, muted: false })),
      'Unmute',
    )
    expect(track(opened.score, 7).clips[0].muted ?? false).toBe(false)
    opened.undo()
    expect(opened.strokes[0].muted).toBe(true)
    expect(track(opened.score, 7).clips[0].muted).toBe(true)
  })

  it('opens a saved session over this one as it would open it fresh', () => {
    const muted = new Arrangement()
    muted.commit([stroke({ muted: true }), stroke({ id: 'b', startSec: 12 })], 'Paint')
    // As a session saved before the mute was written with what the field knows.
    const old = JSON.parse(muted.serialize()) as Score
    track(old, 7).clips[0].meta = { paint: { row: 0, rows: 2, z: 1 } }

    const arrangement = agedAway()
    arrangement.replace(old)
    expect(arrangement.strokes.map((item) => item.muted)).toEqual([true, false])
    expect(track(arrangement.score, 7).clips[0]).toMatchObject({ muted: true })

    // A session saved with a stroke that had aged away opens without it.
    arrangement.replace(parseScore(agedAway().serialize()))
    expect(arrangement.strokes.map((item) => item.id)).toEqual(['b'])
    expect(track(arrangement.score, 7).clips.map((item) => item.id)).toEqual(['b'])
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('starts an opened session with every stroke left alone', () => {
    const arrangement = aging()
    const saved = parseScore(arrangement.serialize())
    // Touched, and with a pass held up by an open gesture, when the session is opened.
    arrangement.beginGesture()
    arrangement.commit(
      arrangement.strokes.map((item) => (item.id === 'a' ? { ...item, startSec: 5 } : item)),
      'Move',
    )
    arrangement.age()
    arrangement.replace(saved)
    arrangement.endGesture()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 0],
      ['b', 4],
    ])
    arrangement.age()
    expect(rowsOf(arrangement)).toEqual([
      ['a', 2],
      ['b', 6],
    ])
  })

  it('ages a muted stroke like any other, and it stays muted', () => {
    const arrangement = new Arrangement()
    arrangement.setAge(1)
    arrangement.commit([stroke({ muted: true })], 'Paint')
    arrangement.age(3)
    expect(arrangement.strokes[0]).toMatchObject({ row: 2, muted: true })
  })
})

describe('markers in the arrangement', () => {
  const INTRO = { id: 'm1', sec: 4, name: 'Intro' }
  const LATER = { id: 'm2', sec: 12, name: '' }

  it('keeps the markers in the document, in order, and brings them back with it', () => {
    const arrangement = new Arrangement()
    expect(arrangement.snapshot.markers).toEqual([])
    arrangement.setMarkers([LATER, INTRO], 'Set marker')
    expect(arrangement.snapshot.markers).toEqual([INTRO, LATER])
    expect(arrangement.score.meta).toMatchObject({
      markers: { list: [{ id: 'm1', sec: 4, name: 'Intro' }, { id: 'm2', sec: 12 }] },
    })
    expect(new Arrangement(parseScore(arrangement.serialize())).snapshot.markers).toEqual([INTRO, LATER])
  })

  it('makes each change to them an undo step, and none of a change that changes nothing', () => {
    const arrangement = new Arrangement()
    arrangement.setMarkers([INTRO], 'Set marker')
    arrangement.setMarkers([INTRO, LATER], 'Set marker')
    arrangement.setMarkers([INTRO, LATER], 'Set marker')
    arrangement.undo()
    expect(arrangement.snapshot.markers).toEqual([INTRO])
    arrangement.undo()
    expect(arrangement.snapshot.markers).toEqual([])
    expect(arrangement.snapshot.canUndo).toBe(false)
    arrangement.redo()
    expect(arrangement.snapshot.markers).toEqual([INTRO])
  })

  it('makes one step of a marker dragged along the lane', () => {
    const arrangement = new Arrangement()
    arrangement.setMarkers([INTRO], 'Set marker')
    arrangement.beginGesture()
    for (const sec of [5, 6, 7]) arrangement.setMarkers([{ ...INTRO, sec }], 'Move marker')
    arrangement.endGesture()
    expect(arrangement.snapshot.markers[0].sec).toBe(7)
    arrangement.undo()
    expect(arrangement.snapshot.markers).toEqual([INTRO])
  })

  it('leaves the strokes as they were, and the markers alone when a stroke is painted', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    const before = arrangement.snapshot
    arrangement.setMarkers([INTRO], 'Set marker')
    expect(arrangement.snapshot.strokes).toBe(before.strokes)
    const marked = arrangement.snapshot.markers
    arrangement.commit([stroke(), stroke({ id: 'b', startSec: 9 })], 'Paint')
    expect(arrangement.snapshot.markers).toBe(marked)
    expect(arrangement.snapshot.strokes).toHaveLength(2)
  })
})

describe('the workstation’s own controls', () => {
  it('start where the workstation always started, and are read from the document', () => {
    const arrangement = new Arrangement()
    expect(arrangement.snapshot.controls).toEqual(defaultLiveControls())
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('keeps one set of them until a control changes: an edit of the strokes hands the same one back', () => {
    const arrangement = new Arrangement()
    const controls = arrangement.snapshot.controls
    arrangement.commit([stroke()], 'Paint')
    expect(arrangement.snapshot.controls).toBe(controls)
    arrangement.setControl('master.gain', 0.5)
    expect(arrangement.snapshot.controls).not.toBe(controls)
    expect(arrangement.snapshot.controls).toEqual({ ...controls, 'master.gain': 0.5 })
  })

  it('makes one undo step of a fader’s whole turn, and another of the next fader', () => {
    const arrangement = new Arrangement()
    for (const [index, level] of [0.7, 0.6, 0.5].entries()) arrangement.setControl('master.gain', level, 1000 + index * 16)
    arrangement.setControl('synth.pan', -0.5, 1100)
    arrangement.setControl('synth.pan', -1, 1116)
    expect(arrangement.snapshot.controls).toMatchObject({ 'master.gain': 0.5, 'synth.pan': -1 })

    arrangement.undo()
    expect(arrangement.snapshot.controls).toMatchObject({ 'master.gain': 0.5, 'synth.pan': 0 })
    arrangement.undo()
    expect(arrangement.snapshot.controls).toMatchObject({ 'master.gain': 0.8, 'synth.pan': 0 })
    expect(arrangement.snapshot.canUndo).toBe(false)
    arrangement.redo()
    arrangement.redo()
    expect(arrangement.snapshot.controls).toMatchObject({ 'master.gain': 0.5, 'synth.pan': -1 })
  })

  it('makes one undo step of what a hand turns until it lets go, however long it rests on the way', () => {
    const arrangement = new Arrangement()
    for (const id of ['synth.pan', 'reverb.mix'] as const) {
      const before = arrangement.undoSteps.length
      const from = arrangement.snapshot.controls[id]
      arrangement.takeControl(id)
      for (const [at, value] of [[1000, 0.1], [9000, 0.6]]) arrangement.setControl(id, value, at)
      arrangement.letGoOfControl(id)
      // Taken again at once: a step of its own.
      arrangement.takeControl(id)
      arrangement.setControl(id, 0.8, 9010)
      arrangement.letGoOfControl(id)
      expect(arrangement.undoSteps).toHaveLength(before + 2)
      arrangement.undo()
      expect(arrangement.snapshot.controls[id]).toBe(0.6)
      arrangement.undo()
      expect(arrangement.snapshot.controls[id]).toBe(from)
      arrangement.redo()
    }
  })

  it('makes none of a control a hand puts back where it was, and leaves what was done meanwhile', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    for (const id of ['synth.level', 'synth.pan', 'input.level', 'input.pan', 'master.gain'] as const) {
      const { undoSteps: before, score } = arrangement
      arrangement.takeControl(id)
      for (const value of [0.4, 0.3, liveControl(id).default]) arrangement.setControl(id, value)
      arrangement.letGoOfControl(id)
      expect(arrangement.undoSteps).toEqual(before)
      expect(arrangement.score).toEqual(score)
      expect(arrangement.snapshot.canRedo).toBe(false)
    }
    // A figure is still open to be typed as the hand takes the pan: it is no part of its step.
    arrangement.beginTyping()
    arrangement.commit([stroke({ startSec: 3 })], 'Move')
    const before = arrangement.undoSteps.length
    arrangement.takeControl('synth.pan')
    arrangement.setControl('synth.pan', 0.4)
    arrangement.commit([...arrangement.strokes, stroke({ id: 'b', startSec: 9 })], 'Paint')
    arrangement.setControl('master.gain', 0.5)
    arrangement.letGoOfControl('synth.pan')
    expect(arrangement.undoSteps).toHaveLength(before + 3)
  })

  it('makes one undo step of a reverb knob’s whole turn, another of the next knob, and another after a pause', () => {
    const arrangement = new Arrangement()
    let now = 1000
    for (const mix of [0.4, 0.5, 0.6]) arrangement.setControl('reverb.mix', mix, (now += 16))
    for (const decay of [0.8, 0.9]) arrangement.setControl('reverb.decay', decay, (now += 16))
    // The same knob again after the hand rested: a turn of its own.
    arrangement.setControl('reverb.decay', 0.5, (now += CONTROL_TURN_MS + 1))
    expect(arrangement.snapshot.controls).toMatchObject({ 'reverb.mix': 0.6, 'reverb.decay': 0.5 })

    arrangement.undo()
    expect(arrangement.snapshot.controls).toMatchObject({ 'reverb.mix': 0.6, 'reverb.decay': 0.9 })
    arrangement.undo()
    expect(arrangement.snapshot.controls).toMatchObject({ 'reverb.mix': 0.6, 'reverb.decay': 0.7 })
    arrangement.undo()
    expect(arrangement.snapshot.controls).toEqual(defaultLiveControls())
    expect(arrangement.snapshot.canUndo).toBe(false)
    arrangement.redo()
    expect(arrangement.snapshot.controls).toMatchObject({ 'reverb.mix': 0.6, 'reverb.decay': 0.7 })
  })

  it('starts a new step with a knob turned again straight after an undo', () => {
    const arrangement = new Arrangement()
    arrangement.setControl('reverb.mix', 0.5, 1000)
    arrangement.setControl('reverb.mix', 0.6, 1016)
    arrangement.undo()
    arrangement.setControl('reverb.mix', 0.9, 1032)
    arrangement.undo()
    expect(arrangement.snapshot.controls['reverb.mix']).toBe(0.35)
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('makes a step of each press of the monitor switch', () => {
    const arrangement = new Arrangement()
    arrangement.setControl('input.monitor', 0)
    arrangement.setControl('input.monitor', 1)
    arrangement.undo()
    expect(arrangement.snapshot.controls['input.monitor']).toBe(0)
    arrangement.undo()
    expect(arrangement.snapshot.controls['input.monitor']).toBe(1)
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('keeps a control inside its range, and writes nothing for the value it already has', () => {
    const arrangement = new Arrangement()
    arrangement.setControl('reverb.decay', 0.7)
    arrangement.setControl('master.gain', 0.8)
    arrangement.setControl('input.monitor', 1)
    // Nearer on than off is on, where the switch is.
    arrangement.setControl('input.monitor', 0.7)
    expect(arrangement.snapshot.canUndo).toBe(false)
    arrangement.setControl('reverb.decay', 4)
    arrangement.setControl('clips.pan', -3, Date.now() + CONTROL_TURN_MS * 4)
    expect(arrangement.snapshot.controls).toMatchObject({ 'reverb.decay': 0.99, 'clips.pan': -1 })
  })

  it('are saved with the piece, and an undo step among the strokes’', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    arrangement.setControl('reverb.mix', 0.6)
    arrangement.setControl('clips.level', 0.5)
    arrangement.setControl('input.monitor', 0)
    const reopened = new Arrangement(parseScore(arrangement.serialize()))
    expect(reopened.snapshot.controls).toEqual({
      ...defaultLiveControls(),
      'reverb.mix': 0.6,
      'clips.level': 0.5,
      'input.monitor': 0,
    })
    expect(liveControlsOf(reopened.score)).toEqual(reopened.snapshot.controls)
    // Opening is nothing to undo.
    expect(reopened.snapshot.canUndo).toBe(false)

    arrangement.undo()
    arrangement.undo()
    arrangement.undo()
    expect(arrangement.snapshot.controls).toEqual(defaultLiveControls())
    expect(arrangement.strokes).toHaveLength(1)
    arrangement.undo()
    expect(arrangement.strokes).toHaveLength(0)
  })

  it('moves the edit mark, so a turned knob is a change to save', () => {
    const arrangement = new Arrangement()
    const mark = arrangement.editMark
    arrangement.setControl('reverb.damping', 0.6)
    expect(arrangement.editMark).not.toBe(mark)
    arrangement.undo()
    expect(arrangement.editMark).toBe(mark)
  })

  it('opens a piece saved before the document kept them on the defaults, the Master where the app played it', () => {
    const saved = () => {
      const old = parseScore(new Arrangement().serialize())
      old.tracks = old.tracks.filter((track) => track.id !== 'input')
      old.master.level = 1
      delete old.meta!.mix
      return old
    }
    const arrangement = new Arrangement(saved())
    expect(arrangement.snapshot.controls).toEqual(defaultLiveControls())
    expect(arrangement.score.tracks.map((track) => track.id)).toEqual(['synth', 'input'])
    expect(arrangement.score.master.level).toBe(0.8)
    expect(arrangement.snapshot.canUndo).toBe(false)

    // Its strips are there before the audio is, so a fader turned by then is kept: nothing is left for the engine to write in.
    arrangement.setControl('master.gain', 0.6)
    arrangement.setControl('input.level', 0.4)
    expect(upgradeOps(arrangement.score).map((op) => op.type)).not.toContain('strip.set')
    expect(arrangement.snapshot.controls).toMatchObject({ 'master.gain': 0.6, 'input.level': 0.4 })

    // The same for one opened over what is there.
    arrangement.replace(saved())
    expect(arrangement.snapshot.controls).toEqual(defaultLiveControls())
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('opens a piece saved before the master’s plate was an effect with the plate on the master’s chain, on the knobs it kept', () => {
    const saved = () => {
      const old = parseScore(new Arrangement().serialize())
      old.master.inserts = old.master.inserts.filter((device) => device.id !== 'reverb')
      old.meta = { ...old.meta, reverb: { mix: 0.6, decay: 0.8 } }
      return old
    }
    const arrangement = new Arrangement(saved())
    expect(arrangement.score.master.inserts).toEqual([
      { id: 'reverb', deviceId: 'plate-reverb', params: { mix: 0.6, decay: 0.8, damping: 0.3, predelayMs: 20 }, bypass: false },
      expect.objectContaining({ id: 'ambient-limiter-1' }),
    ])
    expect(arrangement.snapshot.controls).toEqual({ ...defaultLiveControls(), 'reverb.mix': 0.6, 'reverb.decay': 0.8 })
    // The entry it was kept in says there is nothing left to carry, and the earlier build's own plate is all the way down.
    expect(arrangement.score.meta?.reverb).toEqual({ mix: 0, decay: 0.8 })
    expect(arrangement.snapshot.canUndo).toBe(false)
    // The plate is there before the audio is: nothing is left for the engine to carry, and a knob turned by then turns it.
    expect(upgradeOps(arrangement.score)).toEqual([])
    arrangement.setControl('reverb.mix', 0.2)
    expect(arrangement.score.master.inserts[0].params).toEqual({ mix: 0.2, decay: 0.8, damping: 0.3, predelayMs: 20 })
    expect(arrangement.score.meta?.reverb).toEqual({ mix: 0, decay: 0.8 })

    // The same for one opened over what is there.
    arrangement.replace(saved())
    expect(arrangement.snapshot.controls).toEqual({ ...defaultLiveControls(), 'reverb.mix': 0.6, 'reverb.decay': 0.8 })
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('puts the plate back when the reverb’s Mix is turned up on a piece without it, the whole turn one undo step', () => {
    const bare = createArrangementScore()
    bare.master.inserts = bare.master.inserts.filter((device) => device.id !== 'reverb')
    const arrangement = new Arrangement(bare)
    const masterIds = () => arrangement.score.master.inserts.map((device) => device.id)
    // Taken off, it is not carried in again, and reads as no reverb.
    expect(masterIds()).toEqual(['ambient-limiter-1'])
    expect(arrangement.snapshot.controls).toEqual({ ...defaultLiveControls(), 'reverb.mix': 0 })
    // No other knob has a plate to turn.
    let now = 1000
    arrangement.setControl('reverb.decay', 0.9, (now += 16))
    expect(arrangement.snapshot.canUndo).toBe(false)

    for (const mix of [0.2, 0.4, 0.6]) arrangement.setControl('reverb.mix', mix, (now += 16))
    expect(masterIds()).toEqual(['reverb', 'ambient-limiter-1'])
    expect(arrangement.snapshot.controls).toEqual({ ...defaultLiveControls(), 'reverb.mix': 0.6 })
    arrangement.undo()
    expect(masterIds()).toEqual(['ambient-limiter-1'])
    expect(arrangement.snapshot.controls['reverb.mix']).toBe(0)
    expect(arrangement.snapshot.canUndo).toBe(false)
    arrangement.redo()
    expect(masterIds()).toEqual(['reverb', 'ambient-limiter-1'])
    expect(arrangement.snapshot.controls['reverb.mix']).toBe(0.6)

    // Turned all the way down again, the plate stays on the chain at 0, and is saved so.
    arrangement.setControl('reverb.mix', 0, (now += CONTROL_TURN_MS + 1))
    const reopened = new Arrangement(parseScore(arrangement.serialize()))
    expect(reopened.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'ambient-limiter-1'])
    expect(reopened.snapshot.controls['reverb.mix']).toBe(0)
  })
})

describe('tempo', () => {
  afterEach(() => {
    setFieldTempo(DEFAULT_BPM)
  })

  it('keeps a marker on its bar and beat when the tempo changes', () => {
    const arrangement = new Arrangement()
    arrangement.setMarkers([{ id: 'm1', sec: 4, name: 'Intro' }, { id: 'm2', sec: 12.25, name: '' }], 'Set marker')
    arrangement.setTempo(60, 'session')
    // Bar 3 and a half-beat into bar 7, where they stood: twice as far along in seconds.
    expect(arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([8, 24.5])
    expect(arrangement.snapshot.markers[0].name).toBe('Intro')
    arrangement.setTempo(97, 'session')
    arrangement.setTempo(120, 'session')
    expect(arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([4, 12.25])
    // A Link session's tempo is not an undo step, and neither is what it did to the markers.
    arrangement.undo()
    expect(arrangement.snapshot.markers).toEqual([])
  })

  it('puts markers that undo brings back from a tempo the Link session has left on their beats', () => {
    const arrangement = new Arrangement()
    const intro = { id: 'm1', sec: 4, name: 'Intro' }
    arrangement.setMarkers([intro], 'Set marker')
    arrangement.setMarkers([intro, { id: 'm2', sec: 12, name: '' }], 'Set marker')
    arrangement.setTempo(60, 'session')
    arrangement.undo()
    expect(arrangement.snapshot.markers).toEqual([{ id: 'm1', sec: 8, name: 'Intro' }])
    arrangement.redo()
    expect(arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([8, 24])
    // A saved session opens with them where they are.
    const reopened = new Arrangement(parseScore(arrangement.serialize()))
    expect(reopened.snapshot.bpm).toBe(60)
    expect(reopened.snapshot.markers.map((marker) => marker.sec)).toEqual([8, 24])
  })

  it('is 120 until it is set, with the loop the 32 seconds it always was', () => {
    const arrangement = new Arrangement()
    expect(arrangement.bpm).toBe(120)
    expect(arrangement.snapshot.bpm).toBe(120)
    expect(arrangement.score.transport.loop.lengthSec).toBe(32)
    expect(LOOP_LENGTH_SEC).toBe(32)
    expect(SNAP_SEC).toBe(0.5)
  })

  it('keeps every stroke on its beat and at its own length when it changes', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke(), stroke({ id: 'b', startSec: 12, durationSec: 2 })], 'Paint')
    expect(arrangement.setTempo(60)).toBe(60)

    // Beat 6 and beat 24 are twice as many seconds in at half the tempo.
    expect(arrangement.strokes.map((item) => [item.id, item.startSec, item.durationSec])).toEqual([
      ['a', 6, 4],
      ['b', 24, 2],
    ])
    const clips = track(arrangement.score, 7).clips
    expect(clips.map((clip) => clip.startSec)).toEqual([6, 24])
    // Their beats are what they were: only the seconds moved.
    expect(arrangement.score.meta?.beats).toEqual({ a: 6, b: 24 })
    // The document says the tempo, and the loop is still sixteen bars of it.
    expect(tempoOf(arrangement.score)).toBe(60)
    expect(arrangement.score.tempo).toEqual([{ atSec: 0, bpm: 60 }])
    expect(arrangement.score.transport.loop.lengthSec).toBe(64)
    expect(arrangement.snapshot.bpm).toBe(60)
    // And so does everything that reads the field in seconds.
    expect(LOOP_LENGTH_SEC).toBe(64)
    expect(SNAP_SEC).toBe(1)
  })

  it('takes the tempo of an arrangement put in its place, and 120 for one saved before there was a tempo', () => {
    const saved = new Arrangement()
    saved.commit([stroke()], 'Paint')
    saved.setTempo(90)
    const score = structuredClone(saved.score)
    setFieldTempo(DEFAULT_BPM)

    const arrangement = new Arrangement()
    arrangement.replace(score)
    expect(arrangement.bpm).toBe(90)
    expect(LOOP_LENGTH_SEC).toBeCloseTo(3840 / 90, 9)
    expect(arrangement.strokes[0].startSec).toBeCloseTo(4, 9)

    arrangement.replace({ ...structuredClone(score), tempo: [] })
    expect(arrangement.bpm).toBe(120)
    expect(arrangement.score.transport.loop.lengthSec).toBe(32)
    expect(LOOP_LENGTH_SEC).toBe(32)
    // Beat 6 again, at the tempo it is read at now.
    expect(arrangement.strokes[0].startSec).toBe(3)
  })

  it('shows the markers of a slower piece where they were saved, to whoever reads it as it opens', () => {
    const saved = new Arrangement()
    saved.setTempo(60)
    // 50 s into the 64 s the piece is long at 60: past the end of one at 120.
    saved.setMarkers([{ id: 'm1', sec: 50, name: 'Late' }], 'Set marker')
    const score = parseScore(saved.serialize())

    const arrangement = new Arrangement()
    expect(LOOP_LENGTH_SEC).toBe(32)
    // The page reads the snapshot the moment the document says it changed.
    const seen: number[][] = []
    arrangement.onChange(() => seen.push(arrangement.snapshot.markers.map((marker) => marker.sec)))
    arrangement.replace(score)
    expect(seen[0]).toEqual([50])
    expect(arrangement.snapshot.markers).toEqual([{ id: 'm1', sec: 50, name: 'Late' }])
  })

  it('reads the field at the tempo of a piece loaded past it, as the engine loads an empty one over a piece it cannot play', () => {
    const arrangement = new Arrangement()
    arrangement.setTempo(90)
    expect(LOOP_LENGTH_SEC).toBeCloseTo((16 * 4 * 60) / 90, 6)
    // What `makePlayable` does to the page's own document (`audio/live-engine.ts`).
    arrangement.document.load(createArrangementScore())
    expect(arrangement.bpm).toBe(DEFAULT_BPM)
    // The field is as long as the piece that is on it, and snaps to its beat.
    expect(LOOP_LENGTH_SEC).toBe(32)
    expect(SNAP_SEC).toBe(0.5)
  })

  it('is an edit when it comes from a Link session, though not one undo takes back', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    const mark = arrangement.editMark
    arrangement.setTempo(100, 'session')
    expect(arrangement.editMark).not.toBe(mark)
    const changed = arrangement.editMark
    arrangement.setTempo(100, 'session')
    expect(arrangement.editMark).toBe(changed)
    // The stroke's undo step is still the one it was.
    arrangement.undo()
    expect(arrangement.strokes).toEqual([])
    expect(arrangement.bpm).toBe(100)
    // Another arrangement starts over.
    arrangement.replace()
    expect(arrangement.editMark).toBe(0)
  })

  it('moves the level line with the stroke it is drawn on', () => {
    const arrangement = new Arrangement()
    const drawn = stroke({
      automation: [
        [0, 1],
        [1, 0.5],
      ],
    })
    arrangement.commit([drawn], 'Paint')
    const before = lane(arrangement.score, 7)?.breakpoints ?? []
    expect(before.length).toBeGreaterThan(0)
    arrangement.setTempo(60)
    // The stroke went from 3 s to 6 s and is as long as it was: its line went
    // with it, all but the hold at the very start of the timeline.
    expect(lane(arrangement.score, 7)?.breakpoints).toEqual(
      before.map((point) => (point.timeSec === 0 ? point : { ...point, timeSec: point.timeSec + 3 })),
    )
  })

  it('comes back to exactly where it was, a stroke off the grid too', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ startSec: 1.3 }), stroke({ id: 'b', startSec: 12 })], 'Paint')
    arrangement.setTempo(98.5)
    expect(arrangement.strokes[0].startSec).toBeCloseTo((1.3 * 120) / 98.5, 9)
    arrangement.setTempo(131.07)
    arrangement.setTempo(120)
    expect(arrangement.strokes.map((item) => item.startSec)).toEqual([1.3, 12])
  })

  it('is not an undo step when it comes from a Link session, and an undo across it puts the stroke on its beat', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    arrangement.commit([stroke({ startSec: 8 })], 'Move')
    const steps = arrangement.undoSteps.length

    arrangement.setTempo(60, 'session')
    expect(arrangement.undoSteps).toHaveLength(steps)
    expect(arrangement.strokes[0].startSec).toBe(16)

    // The move is taken back: beat 16 goes back to beat 6, which is 6 s at 60 bpm.
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.bpm).toBe(60)
    expect(arrangement.strokes[0].startSec).toBe(6)
    expect(track(arrangement.score, 7).clips[0].startSec).toBe(6)
    expect(arrangement.redo()).toBe(true)
    expect(arrangement.strokes[0].startSec).toBe(16)
    // The stroke itself is brought back the same way.
    arrangement.undo()
    arrangement.undo()
    expect(arrangement.strokes).toEqual([])
    arrangement.redo()
    expect(arrangement.strokes[0].startSec).toBe(6)
  })

  describe('set here', () => {
    const intro = { id: 'm1', sec: 4, name: 'Intro' }
    /** A stroke on beat 6 and a marker on beat 8, at 120. */
    function piece(): Arrangement {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      arrangement.setMarkers([intro], 'Set marker')
      return arrangement
    }

    it('is one undo step: taking it back puts the tempo, the loop, every stroke and every marker where they were', () => {
      const arrangement = piece()
      const steps = arrangement.undoSteps
      const mark = arrangement.editMark
      const was = structuredClone(arrangement.score)

      expect(arrangement.setTempo(60)).toBe(60)
      expect(arrangement.undoSteps).toHaveLength(steps.length + 1)
      expect(arrangement.undoLabel).toBe('Change tempo')
      expect(arrangement.editMark).not.toBe(mark)
      expect(arrangement.strokes[0].startSec).toBe(6)
      expect(arrangement.snapshot.markers[0].sec).toBe(8)
      expect(LOOP_LENGTH_SEC).toBe(64)

      expect(arrangement.undo()).toBe(true)
      expect(arrangement.bpm).toBe(120)
      // The field is read at it too: the loop and the beat strokes snap to.
      expect(LOOP_LENGTH_SEC).toBe(32)
      expect(SNAP_SEC).toBe(0.5)
      expect(arrangement.strokes).toEqual([stroke()])
      expect(arrangement.snapshot.markers).toEqual([intro])
      // The whole document is as it was, and so is what there is to undo: the mark says nothing was changed.
      expect(arrangement.score).toEqual(was)
      expect(arrangement.undoSteps).toEqual(steps)
      expect(arrangement.editMark).toBe(mark)
      expect(arrangement.redoLabel).toBe('Change tempo')

      expect(arrangement.redo()).toBe(true)
      expect(arrangement.bpm).toBe(60)
      expect(LOOP_LENGTH_SEC).toBe(64)
      expect(arrangement.strokes[0].startSec).toBe(6)
      expect(track(arrangement.score, 7).clips[0].startSec).toBe(6)
      expect(arrangement.snapshot.markers[0].sec).toBe(8)
    })

    it('is what the first undo after it takes back, and the stroke painted before it is the second', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      arrangement.setTempo(96)
      arrangement.undo()
      expect(arrangement.bpm).toBe(120)
      expect(arrangement.strokes).toEqual([stroke()])
      arrangement.undo()
      expect(arrangement.strokes).toEqual([])
      expect(arrangement.snapshot.canUndo).toBe(false)
    })

    it('writes nothing, and makes no step, when the tempo is what it already was', () => {
      const arrangement = piece()
      const steps = arrangement.undoSteps
      const score = arrangement.score
      expect(arrangement.setTempo(120)).toBe(120)
      expect(arrangement.score).toBe(score)
      expect(arrangement.undoSteps).toEqual(steps)
    })

    it('is a step of its own each time it is set, however close two are: two tempos typed in Find are two steps', () => {
      const arrangement = piece()
      const steps = arrangement.undoSteps.length
      arrangement.setTempo(100, 'here', 0, 1000)
      arrangement.setTempo(90, 'here', 0, 1001)
      expect(arrangement.undoSteps).toHaveLength(steps + 2)
      arrangement.undo()
      expect(arrangement.bpm).toBe(100)
      arrangement.undo()
      expect(arrangement.bpm).toBe(120)
      // Nor does it join a run that was going on, or a run that starts after it.
      arrangement.setTempo(119, 'here', TEMPO_TURN_MS, 2000)
      arrangement.setTempo(100, 'here', 0, 2001)
      arrangement.setTempo(99, 'here', TEMPO_TURN_MS, 2002)
      expect(arrangement.undoSteps).toHaveLength(steps + 3)
      arrangement.undo()
      expect(arrangement.bpm).toBe(100)
    })

    it('makes one step of the tempos of a run, as a knob’s turn is one: an encoder’s clicks, each within the time a turn is given', () => {
      const arrangement = piece()
      const steps = arrangement.undoSteps.length
      arrangement.setTempo(119, 'here', TEMPO_TURN_MS, 1000)
      arrangement.setTempo(118, 'here', TEMPO_TURN_MS, 1000 + TEMPO_TURN_MS)
      arrangement.setTempo(117, 'here', TEMPO_TURN_MS, 1000 + 2 * TEMPO_TURN_MS)
      expect(arrangement.undoSteps).toHaveLength(steps + 1)
      // Left alone for longer than that, the next one is a step of its own.
      arrangement.setTempo(90, 'here', TEMPO_TURN_MS, 1001 + 3 * TEMPO_TURN_MS)
      expect(arrangement.undoSteps).toHaveLength(steps + 2)

      arrangement.undo()
      expect(arrangement.bpm).toBe(117)
      arrangement.undo()
      expect(arrangement.bpm).toBe(120)
      expect(arrangement.strokes).toEqual([stroke()])
      arrangement.redo()
      expect(arrangement.bpm).toBe(117)
      expect(arrangement.strokes[0].startSec).toBeCloseTo((6 * 60) / 117, 12)
      arrangement.redo()
      expect(arrangement.bpm).toBe(90)
    })

    it('makes one step of a tempo that is tapped, however slowly: a run is as long as the control that makes it says', () => {
      const arrangement = piece()
      const steps = arrangement.undoSteps.length
      const gap = 2000
      // Taps at 50 a minute, each well over an encoder's time after the last, settling on a figure.
      arrangement.setTempo(52, 'here', gap, 1000)
      arrangement.setTempo(50, 'here', gap, 2200)
      // One that leaves the figure where it is writes nothing, and the run goes on from it…
      const score = arrangement.score
      arrangement.setTempo(50, 'here', gap, 3400)
      expect(arrangement.score).toBe(score)
      // …so the next is within its gap, which it would not be of the last tap that moved the figure.
      arrangement.setTempo(51, 'here', gap, 4600)
      expect(arrangement.undoSteps).toHaveLength(steps + 1)
      arrangement.undo()
      expect(arrangement.bpm).toBe(120)
      arrangement.redo()
      expect(arrangement.bpm).toBe(51)
      // Tapped again after the gap: another tempo, another step.
      arrangement.setTempo(70, 'here', gap, 4600 + gap + 1)
      expect(arrangement.undoSteps).toHaveLength(steps + 2)
    })

    it('does not join a run across another edit, or across an undo, however close the two are', () => {
      const arrangement = piece()
      const steps = arrangement.undoSteps.length
      arrangement.setTempo(100, 'here', TEMPO_TURN_MS, 1000)
      arrangement.setKey({ root: 2, scale: 'minor' })
      arrangement.setTempo(90, 'here', TEMPO_TURN_MS, 1010)
      expect(arrangement.undoSteps).toHaveLength(steps + 3)
      arrangement.undo()
      expect(arrangement.bpm).toBe(100)
      // Set again straight after the undo: its own step, not more of the one before the key.
      arrangement.setTempo(80, 'here', TEMPO_TURN_MS, 1020)
      expect(arrangement.undoSteps).toHaveLength(steps + 3)
      arrangement.undo()
      expect(arrangement.bpm).toBe(100)
    })

    it('is a step of its own under a gesture that is open, and what the gesture goes on to do is another', () => {
      const arrangement = piece()
      const steps = arrangement.undoSteps.length
      arrangement.beginGesture()
      arrangement.commit([stroke({ startSec: 8 })], 'Move')
      arrangement.commit([stroke({ startSec: 9 })], 'Move')
      arrangement.setTempo(60)
      // Beat 18 at 120, so 18 s at 60.
      expect(arrangement.strokes[0].startSec).toBe(18)
      arrangement.commit([stroke({ startSec: 20 })], 'Move')
      arrangement.commit([stroke({ startSec: 21 })], 'Move')
      arrangement.endGesture()
      // The drag up to the tempo, the tempo, and the drag from there on.
      expect(arrangement.undoSteps).toHaveLength(steps + 3)
      arrangement.undo()
      expect(arrangement.bpm).toBe(60)
      expect(arrangement.strokes[0].startSec).toBe(18)
      arrangement.undo()
      expect(arrangement.bpm).toBe(120)
      expect(arrangement.strokes[0].startSec).toBe(9)
      arrangement.undo()
      expect(arrangement.strokes).toEqual([stroke()])
      arrangement.redo()
      arrangement.redo()
      arrangement.redo()
      expect(arrangement.bpm).toBe(60)
      expect(arrangement.strokes[0].startSec).toBe(21)
    })

    it('is not taken back with a figure being typed when Escape takes the figure back', () => {
      const arrangement = piece()
      // The figure and nothing else: Escape takes it back and leaves no step.
      arrangement.beginTyping()
      arrangement.commit([stroke({ startSec: 8 })], 'Type start')
      arrangement.endTyping(false)
      expect(arrangement.strokes).toEqual([stroke()])
      // A tempo set meanwhile (the agent's, a controller's) is not the field's to take back.
      arrangement.beginTyping()
      arrangement.commit([stroke({ startSec: 8 })], 'Type start')
      arrangement.setTempo(60)
      arrangement.endTyping(false)
      expect(arrangement.bpm).toBe(60)
      // More was done since the first key than the figure: it stays, a step that undo takes back after the tempo.
      expect(arrangement.strokes[0].startSec).toBe(16)
      arrangement.undo()
      expect(arrangement.bpm).toBe(120)
      expect(arrangement.snapshot.canRedo).toBe(true)
      arrangement.undo()
      expect(arrangement.strokes).toEqual([stroke()])
    })

    it('leaves a stroke that an undo brings back sitting the next pass of age out, where a tempo was set under the same gesture', () => {
      const arrangement = new Arrangement()
      arrangement.setAge(2)
      arrangement.commit([stroke(), stroke({ id: 'b', startSec: 12, row: 4 })], 'Paint')
      arrangement.age()
      arrangement.beginGesture()
      arrangement.commit([stroke()], 'Erase')
      arrangement.setTempo(60)
      arrangement.endGesture()
      arrangement.undo()
      arrangement.age()
      const rows = () => arrangement.strokes.map((item) => [item.id, item.row])
      expect(rows()).toEqual([['a', 2]])
      // The erased stroke is back in hand, and sits the pass after out.
      arrangement.undo()
      expect(rows()).toEqual([
        ['a', 2],
        ['b', 4],
      ])
      arrangement.age()
      expect(rows()).toEqual([
        ['a', 4],
        ['b', 4],
      ])
    })

    it('goes back to the tempo before it when a Link session has moved the tempo since, strokes on their beats', () => {
      const arrangement = piece()
      arrangement.setTempo(90)
      arrangement.setTempo(100, 'session')
      // Painted at 100, on beat 20.
      arrangement.commit([...arrangement.strokes, stroke({ id: 'b', startSec: 12 })], 'Paint')
      arrangement.undo()
      expect(arrangement.bpm).toBe(100)
      // The step set 90 over 120, and 120 is what it leaves: not the 90 it made, nor the session's 100.
      arrangement.undo()
      expect(arrangement.bpm).toBe(120)
      expect(arrangement.strokes).toEqual([stroke()])
      expect(arrangement.snapshot.markers).toEqual([intro])
      arrangement.redo()
      expect(arrangement.bpm).toBe(90)
      expect(arrangement.strokes[0].startSec).toBe(4)
      // The stroke painted at the session's tempo comes back on its beat at this one.
      arrangement.redo()
      expect(arrangement.strokes.find((item) => item.id === 'b')?.startSec).toBeCloseTo((20 * 60) / 90, 12)
    })

    it('leaves the session’s tempo an edit that undo steps over, beside it', () => {
      const arrangement = piece()
      const steps = arrangement.undoSteps
      arrangement.setTempo(100, 'session')
      expect(arrangement.undoSteps).toEqual(steps)
      // The next undo is the marker, and the tempo stays the session's.
      arrangement.undo()
      expect(arrangement.snapshot.markers).toEqual([])
      expect(arrangement.bpm).toBe(100)
    })

    it('plans the lanes of a realign again over the field an undo brings back', () => {
      const arrangement = new Arrangement()
      arrangement.commit(
        [7, 8, 9].map((sampleId, index) => stroke({ id: `s${index}`, sampleId, startSec: index * 4 })),
        'Paint',
      )
      arrangement.setRealign('10m')
      const lanes = () => soundsOf(arrangement.score).map((sound) => sound.laneSec)
      const at120 = lanes()
      arrangement.setTempo(96)
      expect(lanes()).toEqual(realignPlan('10m', 3, 40).lengthsSec)
      arrangement.undo()
      expect(lanes()).toEqual(at120)
      expect(arrangement.snapshot.meetsEverySec).toBe(realignHorizonSec('10m', 32))
      arrangement.redo()
      expect(lanes()).toEqual(realignPlan('10m', 3, 40).lengthsSec)
    })

    it('hands a tempo an undo or a redo brings back to the page, and the field is at it before the document says it changed', () => {
      const arrangement = piece()
      arrangement.setTempo(60)
      const carried: number[][] = []
      const heardAt: number[] = []
      arrangement.document.onChange(() => heardAt.push(SNAP_SEC))
      arrangement.onTempoReplayed((from, to, change) => {
        expect(arrangement.bpm).toBe(from)
        change()
        expect(arrangement.bpm).toBe(to)
        carried.push([from, to])
      })

      arrangement.undo()
      expect(carried).toEqual([[60, 120]])
      // Whoever heard the document change, at the step or as it settled, read the field at 120 already.
      expect(heardAt.length).toBeGreaterThan(0)
      expect(new Set(heardAt)).toEqual(new Set([0.5]))
      arrangement.redo()
      expect(carried).toEqual([
        [60, 120],
        [120, 60],
      ])
      // A step with no tempo in it is taken without the page, and so is a tempo that is set.
      arrangement.undo()
      arrangement.undo()
      expect(arrangement.snapshot.markers).toEqual([])
      arrangement.setTempo(96)
      expect(carried).toHaveLength(3)
      // With the page's word taken away the step is taken alone.
      arrangement.onTempoReplayed(null)
      arrangement.undo()
      expect(arrangement.bpm).toBe(120)
      expect(carried).toHaveLength(3)
    })

    it('leaves the field at the tempo the document has when the step could not be taken back', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke(), stroke({ id: 'b', startSec: 12 })], 'Paint')
      arrangement.setTempo(60)
      // The second stroke's clip goes behind the history's back: the step that moved it cannot be taken back.
      arrangement.document.apply({ type: 'clip.remove', track: 'brush-7', id: 'b' }, { history: false })
      const carried: number[][] = []
      arrangement.onTempoReplayed((from, to, change) => {
        change()
        carried.push([from, to])
      })
      expect(() => arrangement.undo()).toThrow(/no clip "b"/)
      expect(arrangement.bpm).toBe(60)
      expect(SNAP_SEC).toBe(1)
      expect(LOOP_LENGTH_SEC).toBe(64)
      // The page was not told a tempo had come back, and the step is still the next to undo.
      expect(carried).toEqual([])
      expect(arrangement.undoLabel).toBe('Change tempo')
      expect(arrangement.snapshot.canRedo).toBe(false)
    })
  })

  it('is saved with the arrangement, and the field is read at it when the save is opened', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    arrangement.setTempo(90)
    const saved = arrangement.serialize()
    setFieldTempo(DEFAULT_BPM)

    const opened = new Arrangement(parseScore(saved))
    expect(opened.bpm).toBe(90)
    expect(LOOP_LENGTH_SEC).toBeCloseTo(3840 / 90, 12)
    expect(opened.strokes[0].startSec).toBe(4)
    expect(opened.strokes).toEqual(arrangement.strokes)
  })

  it('reads an arrangement saved before the field had a tempo at 120, strokes where they were', () => {
    const earlier = new Arrangement()
    earlier.ensureSound({ sampleId: 7, name: 'Rain', durationSec: 10 })
    const score = structuredClone(earlier.score)
    track(score, 7).clips.push({
      ...strokeClip(stroke(), stroke(), 0),
      meta: { paint: { row: 0, rows: 2, z: 0 } },
    })
    const opened = new Arrangement(score)
    expect(opened.bpm).toBe(120)
    expect(opened.strokes[0].startSec).toBe(3)
    // It learns its beat as it is read, and what the field knows about the clip is left as it was.
    expect(opened.score.meta?.beats).toEqual({ a: 6 })
    expect(track(opened.score, 7).clips[0].meta).toEqual({ paint: { row: 0, rows: 2, z: 0 } })
  })

  it('keeps a stroke\u2019s beat beside its clip, so a move changes the start and nothing the field knows', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    expect(arrangementOps(arrangement.score, [stroke({ startSec: 5 })])).toEqual([
      { type: 'clip.update', track: 'brush-7', id: 'a', patch: { startSec: 5 } },
      { type: 'score.setMeta', patch: { beats: { a: 10 } } },
    ])
    arrangement.commit([stroke({ startSec: 5 })], 'Move')
    expect(arrangement.score.meta?.beats).toEqual({ a: 10 })
    arrangement.undo()
    expect(arrangement.score.meta?.beats).toEqual({ a: 6 })
    // With the stroke gone the entry is as it was before there was one.
    arrangement.undo()
    expect(arrangement.score.meta?.beats).toBeUndefined()
  })

  it('stays inside what the field can take, to a hundredth, and does nothing when nothing changes', () => {
    const arrangement = new Arrangement()
    const seen = vi.fn()
    arrangement.onChange(seen)
    expect(arrangement.setTempo(120)).toBe(120)
    expect(seen).not.toHaveBeenCalled()
    expect(arrangement.setTempo(5)).toBe(MIN_BPM)
    expect(arrangement.setTempo(900)).toBe(MAX_BPM)
    expect(arrangement.setTempo(98.456)).toBe(98.46)
    expect(arrangement.setTempo(Number.NaN)).toBe(120)
  })

  it('lets a stroke near the end ring past it when the loop gets shorter', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ startSec: 28, durationSec: 4 })], 'Paint')
    arrangement.setTempo(240)
    const [late] = arrangement.strokes
    expect(late.startSec).toBe(14)
    expect(late.durationSec).toBe(4)
    expect(LOOP_LENGTH_SEC).toBe(16)
  })
})

describe('the length of the piece', () => {
  afterEach(() => {
    setFieldTempo(DEFAULT_BPM)
    setFieldBars(DEFAULT_BARS)
  })

  /** A stroke per start time, each 4 s of one sound. */
  function painted(...starts: number[]): Arrangement {
    const arrangement = new Arrangement()
    arrangement.commit(
      starts.map((startSec, index) => stroke({ id: `s${index}`, startSec })),
      'Paint',
    )
    return arrangement
  }
  const spans = (arrangement: Arrangement) =>
    arrangement.strokes.map((kept) => [kept.startSec, kept.durationSec])

  it('is sixteen bars until it is changed, and a piece saved before it had a length is too', () => {
    const arrangement = new Arrangement()
    expect(arrangement.bars).toBe(16)
    expect(arrangement.snapshot.bars).toBe(16)
    expect(FIELD_BARS).toBe(16)
    expect(arrangement.score.meta?.length).toBeUndefined()
    expect(arrangement.score.transport.loop).toMatchObject({ lengthSec: 32 })
  })

  it('made longer, has empty bars at its end: the loop, the field and the document all run to it', () => {
    const arrangement = painted(3, 20)
    const steps = arrangement.undoSteps.length
    expect(arrangement.setBars(32)).toBe(32)
    expect(arrangement.bars).toBe(32)
    expect(arrangement.snapshot.bars).toBe(32)
    expect(FIELD_BARS).toBe(32)
    expect(FIELD_BEATS).toBe(128)
    expect(LOOP_LENGTH_SEC).toBe(64)
    expect(arrangement.score.transport.loop).toMatchObject({ lengthSec: 64 })
    expect(arrangement.score.meta?.length).toEqual({ bars: 32 })
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [20, 4],
    ])
    // One undo step, which takes the length back with it.
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.bars).toBe(16)
    expect(LOOP_LENGTH_SEC).toBe(32)
    expect(arrangement.score.transport.loop).toMatchObject({ lengthSec: 32 })
  })

  it('holds a length to whole bars between one and 256', () => {
    const arrangement = new Arrangement()
    expect(arrangement.setBars(0)).toBe(1)
    expect(LOOP_LENGTH_SEC).toBe(2)
    expect(arrangement.setBars(1000)).toBe(256)
    expect(LOOP_LENGTH_SEC).toBe(512)
    expect(arrangement.setBars(23.6)).toBe(24)
    const steps = arrangement.undoSteps.length
    // The length it has is no edit.
    expect(arrangement.setBars(24)).toBe(24)
    expect(arrangement.undoSteps).toHaveLength(steps)
  })

  it('made shorter, loses what starts past the new end and cuts what runs over it, in one step', () => {
    const arrangement = painted(3, 14, 20)
    arrangement.setMarkers(
      [
        { id: 'm1', sec: 4, name: 'In' },
        { id: 'm2', sec: 16, name: 'At the end' },
        { id: 'm3', sec: 24, name: 'Late' },
      ],
      'Set markers',
    )
    const steps = arrangement.undoSteps.length
    // Eight bars are 16 s: the stroke at 14 runs 2 s over, the one at 20 starts past it.
    arrangement.setBars(8)
    expect(LOOP_LENGTH_SEC).toBe(16)
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [14, 2],
    ])
    // A marker on the new end has no place either: the loop comes round there.
    expect(arrangement.snapshot.markers.map((marker) => marker.id)).toEqual(['m1'])
    expect(arrangement.undoSteps).toHaveLength(steps + 1)

    expect(arrangement.undo()).toBe(true)
    expect(arrangement.bars).toBe(16)
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [14, 4],
      [20, 4],
    ])
    expect(arrangement.snapshot.markers.map((marker) => marker.id)).toEqual(['m1', 'm2', 'm3'])
    expect(arrangement.redo()).toBe(true)
    expect(arrangement.bars).toBe(8)
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [14, 2],
    ])
  })

  it('dragged in and back out in one gesture, loses nothing and is one undo step', () => {
    const arrangement = painted(3, 14, 20)
    const steps = arrangement.undoSteps.length
    arrangement.beginGesture()
    for (const bars of [12, 8, 4, 2, 6, 11, 16, 20]) arrangement.setBars(bars)
    arrangement.endGesture()
    expect(arrangement.bars).toBe(20)
    // Cut from the piece as the drag found it, not from what the shortest length left.
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [14, 4],
      [20, 4],
    ])
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.bars).toBe(16)

    // Let go while it is short, the cut is what stays.
    arrangement.beginGesture()
    for (const bars of [12, 8, 4]) arrangement.setBars(bars)
    arrangement.endGesture()
    expect(spans(arrangement)).toEqual([[3, 4]])
    // And the next drag starts from that: what was cut does not come back by itself.
    arrangement.beginGesture()
    arrangement.setBars(16)
    arrangement.endGesture()
    expect(spans(arrangement)).toEqual([[3, 4]])
  })

  it('keeps what was edited while the end was held: the next length is cut from the piece as that left it', () => {
    const arrangement = painted(3, 14, 20)
    const steps = arrangement.undoSteps.length
    arrangement.beginGesture()
    arrangement.setBars(8)
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [14, 2],
    ])
    // With the end still held, a stroke is deleted from the keys, another is laid and a marker is set.
    arrangement.commit(
      [...arrangement.strokes.filter((kept) => kept.id !== 's0'), stroke({ id: 'laid', startSec: 8 })],
      'Edit strokes',
    )
    arrangement.setMarkers([{ id: 'm1', sec: 2, name: '' }], 'Set marker')
    arrangement.setBars(12)
    arrangement.endGesture()
    // The deleted stroke stays deleted, and the one laid (on top) and the marker stay.
    expect(arrangement.strokes.map((kept) => kept.id)).toEqual(['s1', 'laid'])
    expect(arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([2])
    // Still the one step, which undo takes back whole.
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    arrangement.undo()
    expect(arrangement.bars).toBe(16)
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [14, 4],
      [20, 4],
    ])
    expect(arrangement.snapshot.markers).toEqual([])
  })

  it('still gives back what the drag cut after a commit under it that changed nothing', () => {
    const arrangement = painted(3, 14, 20)
    arrangement.beginGesture()
    arrangement.setBars(8)
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [14, 2],
    ])
    // With the end still held, the strokes are committed exactly as they stand: no edit was made.
    arrangement.commit([...arrangement.strokes], 'Edit strokes')
    arrangement.setBars(16)
    arrangement.endGesture()
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [14, 4],
      [20, 4],
    ])
  })

  it('keeps what a drag cut off through a tempo change under it, on its beats', () => {
    const arrangement = painted(3, 14, 20)
    arrangement.setMarkers([{ id: 'm', sec: 24, name: '' }], 'Set marker')
    arrangement.beginGesture()
    arrangement.setBars(4)
    expect(spans(arrangement)).toEqual([[3, 4]])
    // A Link session moves the tempo while the end of the brace is held.
    arrangement.setTempo(60)
    arrangement.setBars(16)
    arrangement.endGesture()
    // Back at sixteen bars everything is there again, where its beat now is.
    expect(spans(arrangement)).toEqual([
      [6, 4],
      [28, 4],
      [40, 4],
    ])
    expect(arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([48])
  })

  it('keeps the length a sound decoded to while the end was held, and gives back all of it', () => {
    const arrangement = new Arrangement()
    // Laid before their sound was decoded: two seconds each, for now. The second starts at bar 10.
    const waiting = { sourceDurationSec: null, offsetSec: 0, durationSec: 2 }
    arrangement.commit(
      [stroke({ id: 'near', startSec: 3, ...waiting }), stroke({ id: 'far', startSec: 18, ...waiting })],
      'Paint',
    )
    arrangement.beginGesture()
    arrangement.setBars(8)
    expect(spans(arrangement)).toEqual([[3, 2]])
    // The sound arrives with the end still held: ten seconds of it.
    arrangement.sourceLoaded(7, 10)
    expect(spans(arrangement)).toEqual([[3, 10]])
    arrangement.setBars(12)
    // The next length does not write the stroke back as it was before its sound arrived.
    expect(arrangement.strokes.map((kept) => [kept.id, kept.durationSec, kept.sourceDurationSec])).toEqual([
      ['near', 10, 10],
      // Cut at the new end, bar 12: six seconds of its ten.
      ['far', 6, 10],
    ])
    arrangement.setBars(16)
    arrangement.endGesture()
    // Back at sixteen bars each has the length it would have taken had the end not been held.
    expect(spans(arrangement)).toEqual([
      [3, 10],
      [18, 10],
    ])
    expect(arrangementOps(arrangement.score, settledStrokes(arrangement.score))).toEqual([])
  })

  it('duplicates the strokes as a pass that came round under the pointer left them', () => {
    const arrangement = new Arrangement()
    arrangement.setAge(2)
    arrangement.commit([stroke({ id: 'a', startSec: 4 })], 'Paint')
    // The pass it was painted in, which it sits out.
    arrangement.age()
    arrangement.beginGesture()
    // The loop comes round with the pointer down: the stroke is owed two rows.
    arrangement.age()
    expect(arrangement.duplicateBars()).toBe(true)
    expect(arrangement.strokes.map((kept) => [kept.startSec, kept.row])).toEqual([
      [4, 2],
      [36, 2],
    ])
    // The duplicate is still a step of its own: one undo leaves the stroke aged and alone.
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes.map((kept) => [kept.startSec, kept.row])).toEqual([[4, 2]])
  })

  it('leaves a drag that was open when the loop was duplicated one step for what it does after', () => {
    const arrangement = painted(3)
    arrangement.setMarkers([{ id: 'm1', sec: 4, name: '' }], 'Set marker')
    const steps = arrangement.undoSteps.length
    const move = (sec: number) => arrangement.setMarkers([{ id: 'm1', sec, name: '' }], 'Move marker')
    // A marker is held, nothing is selected, and the loop is duplicated from the keys.
    arrangement.beginGesture()
    move(5)
    expect(arrangement.duplicateBars()).toBe(true)
    for (const sec of [6, 7, 8]) move(sec)
    arrangement.endGesture()
    // The move before it, the duplicate, the move after it.
    expect(arrangement.undoSteps).toHaveLength(steps + 3)
    arrangement.undo()
    expect(arrangement.snapshot.markers[0].sec).toBe(5)
    expect(arrangement.bars).toBe(32)
    arrangement.undo()
    expect(arrangement.bars).toBe(16)
  })

  it('duplicates the loop: twice the bars, with every stroke painted again in the second half', () => {
    const arrangement = painted(3, 14)
    arrangement.setMarkers([{ id: 'm1', sec: 4, name: 'In' }], 'Set markers')
    const steps = arrangement.undoSteps.length
    expect(arrangement.duplicateBars()).toBe(true)
    expect(arrangement.bars).toBe(32)
    expect(LOOP_LENGTH_SEC).toBe(64)
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [14, 4],
      [35, 4],
      [46, 4],
    ])
    // Copies are strokes of their own, and markers are not copied.
    expect(new Set(arrangement.strokes.map((kept) => kept.id)).size).toBe(4)
    expect(arrangement.snapshot.markers.map((marker) => marker.sec)).toEqual([4])
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.bars).toBe(16)
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [14, 4],
    ])
  })

  it('copies a stroke as it is: its row, its fades, its level line and where in its sound it starts', () => {
    const arrangement = new Arrangement()
    arrangement.commit(
      [stroke({ row: 5, rows: 3, fadeInSec: 0.5, fadeOutSec: 1, gainDb: -6, automation: [[0.25, 0.4]] })],
      'Paint',
    )
    arrangement.duplicateBars()
    const [first, copy] = arrangement.strokes
    expect(copy).toMatchObject({ ...first, id: copy.id, startSec: first.startSec + 32 })
    expect(copy.id).not.toBe(first.id)
  })

  it('does not duplicate a piece that would be longer than 256 bars', () => {
    const arrangement = painted(3)
    arrangement.setBars(128)
    expect(arrangement.duplicateBars()).toBe(true)
    expect(arrangement.bars).toBe(256)
    const steps = arrangement.undoSteps.length
    expect(arrangement.duplicateBars()).toBe(false)
    expect(arrangement.bars).toBe(256)
    expect(arrangement.undoSteps).toHaveLength(steps)
  })

  it('keeps its bars when the tempo changes, and an undo across a Link session’s tempo change brings bars back, not seconds', () => {
    const arrangement = painted(3)
    arrangement.setBars(8)
    arrangement.setTempo(60, 'session')
    expect(arrangement.bars).toBe(8)
    expect(LOOP_LENGTH_SEC).toBe(32)
    expect(arrangement.score.transport.loop).toMatchObject({ lengthSec: 32 })
    arrangement.setBars(24)
    expect(LOOP_LENGTH_SEC).toBe(96)
    arrangement.setTempo(120, 'session')
    expect(LOOP_LENGTH_SEC).toBe(48)
    // Back to eight bars, which were set at another tempo: 16 s at this one.
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.bars).toBe(8)
    expect(LOOP_LENGTH_SEC).toBe(16)
    expect(arrangement.score.transport.loop).toMatchObject({ lengthSec: 16 })
  })

  it('is saved with the piece and read back by whoever opens it', () => {
    const other = painted(3, 40)
    other.setBars(40)
    other.setTempo(96)
    const saved = parseScore(other.serialize())
    setFieldTempo(DEFAULT_BPM)
    setFieldBars(DEFAULT_BARS)
    const reopened = new Arrangement(saved)
    expect(reopened.bars).toBe(40)
    expect(FIELD_BARS).toBe(40)
    expect(LOOP_LENGTH_SEC).toBe(100)
    expect(reopened.strokes.map((kept) => kept.startSec)).toEqual(other.strokes.map((kept) => kept.startSec))

    // Another piece put in its place is read at its own length.
    reopened.replace()
    expect(reopened.bars).toBe(16)
    expect(FIELD_BARS).toBe(16)
    expect(LOOP_LENGTH_SEC).toBe(32)
  })

  it('plans the lanes of a realign again over the new length, in the same step', () => {
    const arrangement = new Arrangement()
    arrangement.commit(
      [7, 8, 9].map((sampleId, index) => stroke({ id: `s${index}`, sampleId, startSec: index * 4 })),
      'Paint',
    )
    arrangement.setRealign('10m')
    const lanes = () => soundsOf(arrangement.score).map((sound) => sound.laneSec)
    expect(lanes()).toEqual(realignPlan('10m', 3, 32).lengthsSec)

    arrangement.duplicateBars()
    expect(lanes()).toEqual(realignPlan('10m', 3, 64).lengthsSec)
    expect(lanes()[0]).toBe(64)
    expect(arrangement.snapshot.meetsEverySec).toBe(realignHorizonSec('10m', 64))

    arrangement.setBars(8)
    expect(lanes()).toEqual(realignPlan('10m', 3, 16).lengthsSec)

    expect(arrangement.undo()).toBe(true)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.bars).toBe(16)
    expect(lanes()).toEqual(realignPlan('10m', 3, 32).lengthsSec)
  })

  it('tells whoever listens after the field already has the new length', () => {
    const arrangement = painted(3)
    const seen: number[] = []
    arrangement.onChange(() => seen.push(LOOP_LENGTH_SEC))
    arrangement.setBars(4)
    arrangement.undo()
    expect(seen.length).toBeGreaterThan(0)
    expect(seen[0]).toBe(8)
    expect(seen[seen.length - 1]).toBe(32)
  })
})

describe('the set a piece is performed with', () => {
  const BED = soundTrack(7)
  const BELL = soundTrack(8)
  /** A dial of another name than the three every piece has, as a game or an agent gives a piece one. */
  const GLOW: PerformDial = { id: 'glow', name: 'Glow', value: 0.2, targets: [{ kind: 'host', id: 'glow' }] }

  function twoScenes(): PerformSet {
    return {
      ...emptyPerformSet(),
      scenes: [
        { id: 'dawn', name: 'Dawn', rides: { [BED]: 1, [BELL]: 0 }, dials: { energy: 0.4 }, morphBars: 4 },
        {
          id: 'night',
          name: 'Night',
          rides: { [BED]: 0.5, [BELL]: 1 },
          dials: {},
          follow: { a: 'next', b: { scene: 'dawn' }, chance: 0.7, after: { unit: 'bars', value: 8 } },
        },
      ],
      cues: [{ id: 'bell', name: 'Bell', sample: '8', gainDb: -6, quantize: 'none' }],
    }
  }

  /** What the piece keeps under `meta.perform`, as it is written. */
  const stored = (arrangement: Arrangement) => (arrangement.score.meta ?? {}).perform as unknown as PerformSet

  /** A piece saved with `perform` under `meta.perform`, opened again. */
  function opened(perform: unknown): Arrangement {
    const score = createArrangementScore()
    score.meta = { ...score.meta, perform: perform as never }
    return new Arrangement(score)
  }

  afterEach(() => {
    setFieldTempo(DEFAULT_BPM)
  })

  it('is the empty one in a new piece, and the piece keeps nothing for it', () => {
    const arrangement = new Arrangement()
    expect(arrangement.snapshot.perform).toEqual(emptyPerformSet())
    expect(arrangement.score.meta ?? {}).not.toHaveProperty('perform')
    arrangement.commit([stroke()], 'Paint')
    const reopened = new Arrangement(parseScore(arrangement.serialize()))
    expect(reopened.snapshot.perform).toEqual(emptyPerformSet())
    expect(reopened.score.meta ?? {}).not.toHaveProperty('perform')
  })

  it('keeps the set in the document: scenes, cues and how they are played', () => {
    const arrangement = new Arrangement()
    const set: PerformSet = { ...twoScenes(), quantize: 4, cueQuantize: 'bar', morphBars: 1, follow: true }
    arrangement.setPerform(set, 'Add scenes')
    expect(arrangement.snapshot.perform).toEqual(set)
    expect(arrangement.score.meta).toMatchObject({
      perform: {
        version: 1,
        scenes: [
          { id: 'dawn', name: 'Dawn', rides: { [BED]: 1, [BELL]: 0 }, dials: { energy: 0.4 }, morphBars: 4 },
          { id: 'night' },
        ],
        cues: [{ id: 'bell', name: 'Bell', sample: '8', gainDb: -6, quantize: 'none' }],
        dials: [],
        quantize: 4,
        cueQuantize: 'bar',
        morphBars: 1,
        follow: true,
      },
    })
  })

  it('brings the set back with the piece, exactly as it was, with nothing to undo', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    arrangement.setPerform({ ...twoScenes(), dials: [GLOW], follow: true }, 'Add scenes')
    const reopened = new Arrangement(parseScore(arrangement.serialize()))
    expect(reopened.snapshot.perform).toEqual({ ...twoScenes(), dials: [GLOW], follow: true })
    expect(reopened.snapshot.canUndo).toBe(false)
    expect(reopened.strokes).toHaveLength(1)
    // And a second save of what was read is the same save.
    expect(stored(new Arrangement(parseScore(reopened.serialize())))).toEqual(stored(arrangement))
  })

  it('makes each change an undo step under its own name, and none of a change that changes nothing', () => {
    const arrangement = new Arrangement()
    const first = twoScenes()
    const second = { ...twoScenes(), follow: true }
    arrangement.setPerform(first, 'Add scenes')
    arrangement.setPerform(second, 'Follow rules')
    const { score } = arrangement
    const steps = arrangement.undoSteps.length
    // The same set again, and the same set made anew.
    arrangement.setPerform(second, 'Follow rules')
    arrangement.setPerform({ ...twoScenes(), follow: true }, 'Follow rules')
    expect(arrangement.score).toBe(score)
    expect(arrangement.undoSteps).toHaveLength(steps)

    expect(arrangement.undoLabel).toBe('Follow rules')
    arrangement.undo()
    expect(arrangement.snapshot.perform).toEqual(first)
    expect(arrangement.undoLabel).toBe('Add scenes')
    arrangement.undo()
    expect(arrangement.snapshot.perform).toEqual(emptyPerformSet())
    expect(arrangement.score.meta ?? {}).not.toHaveProperty('perform')
    expect(arrangement.snapshot.canUndo).toBe(false)

    arrangement.redo()
    expect(arrangement.snapshot.perform).toEqual(first)
    arrangement.redo()
    expect(arrangement.snapshot.perform).toEqual(second)
    expect(arrangement.snapshot.canRedo).toBe(false)
  })

  it('undoes in turn with the strokes', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    arrangement.setPerform(twoScenes(), 'Add scenes')
    arrangement.commit([stroke(), stroke({ id: 'b', startSec: 12 })], 'Paint')
    arrangement.undo()
    expect(arrangement.strokes).toHaveLength(1)
    expect(arrangement.snapshot.perform.scenes).toHaveLength(2)
    arrangement.undo()
    expect(arrangement.strokes).toHaveLength(1)
    expect(arrangement.snapshot.perform.scenes).toEqual([])
  })

  it('makes one step of a gesture that changes it more than once', () => {
    const arrangement = new Arrangement()
    arrangement.setPerform(twoScenes(), 'Add scenes')
    arrangement.beginGesture()
    for (const morphBars of [1, 4, 8]) arrangement.setPerform({ ...twoScenes(), morphBars }, 'Morph over')
    arrangement.endGesture()
    expect(arrangement.snapshot.perform.morphBars).toBe(8)
    arrangement.undo()
    expect(arrangement.snapshot.perform).toEqual(twoScenes())
  })

  it('keeps nothing once the set is the one every piece starts with again, and undo brings it back', () => {
    const arrangement = new Arrangement()
    arrangement.setPerform(twoScenes(), 'Add scenes')
    expect(arrangement.serialize()).toContain('"perform"')
    arrangement.setPerform(emptyPerformSet(), 'Delete scenes')
    expect(arrangement.snapshot.perform).toEqual(emptyPerformSet())
    expect(arrangement.score.meta ?? {}).not.toHaveProperty('perform')
    expect(arrangement.serialize()).not.toContain('"perform"')
    arrangement.undo()
    expect(arrangement.snapshot.perform).toEqual(twoScenes())
    // Only how it is played changed: that is something to keep.
    const plain = new Arrangement()
    plain.setPerform({ ...emptyPerformSet(), quantize: 'beat' }, 'Go on')
    expect(stored(plain)).toMatchObject({ quantize: 'beat', scenes: [] })
  })

  it('writes nothing for the empty set in a piece that has none', () => {
    const arrangement = new Arrangement()
    const { score } = arrangement
    arrangement.setPerform(emptyPerformSet(), 'Delete scenes')
    expect(arrangement.score).toBe(score)
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('does not keep the three dials every piece has, as the deck and the tools write it', () => {
    const arrangement = new Arrangement()
    // The set as it plays: Energy, Space and Tone worked out from the piece's sounds, then the piece's own.
    const playing = playableSet({ ...twoScenes(), dials: [GLOW] }, [BED, BELL])
    expect(playing.dials.map((dial) => dial.id)).toEqual(['energy', 'space', 'tone', 'glow'])
    arrangement.setPerform(storableSet(playing), 'Add scenes')
    expect(stored(arrangement).dials).toEqual([GLOW])
    expect(arrangement.snapshot.perform.dials).toEqual([GLOW])
    // Where a scene has one of the three is the scene's to keep.
    expect(stored(arrangement).scenes[0].dials).toEqual({ energy: 0.4 })
    expect(arrangement.serialize()).toContain('"id": "glow"')
    expect(arrangement.serialize()).not.toContain('"id": "energy"')

    // A set that is the three dials and nothing more is nothing to keep, and no step.
    const bare = new Arrangement()
    bare.setPerform(storableSet(playableSet(emptyPerformSet(), [BED, BELL])), 'Turn a dial')
    expect(bare.score.meta ?? {}).not.toHaveProperty('perform')
    expect(bare.snapshot.canUndo).toBe(false)
  })

  it('brings what it is handed into range, and keeps one of every id', () => {
    const arrangement = new Arrangement()
    arrangement.setPerform(
      {
        ...emptyPerformSet(),
        scenes: [
          { id: 'loud', name: 'Loud', rides: { [BED]: 5, [BELL]: -1 }, dials: { energy: 3 }, morphBars: 999 },
          { id: 'loud', name: 'Loud again', rides: {}, dials: {} },
        ],
        morphBars: -2,
      },
      'Add scene',
    )
    expect(arrangement.snapshot.perform).toMatchObject({
      scenes: [{ id: 'loud', name: 'Loud', rides: { [BED]: 2, [BELL]: 0 }, dials: { energy: 1 }, morphBars: 64 }],
      morphBars: 0,
    })
  })

  it('reads a stored set it cannot make sense of as none', () => {
    for (const nonsense of ['nonsense', 7, true, [], [twoScenes()], { scenes: 'many', cues: 3, dials: null }]) {
      const arrangement = opened(nonsense)
      expect(arrangement.snapshot.perform, JSON.stringify(nonsense)).toEqual(emptyPerformSet())
      // Opening it is no edit.
      expect(arrangement.snapshot.canUndo).toBe(false)
    }
  })

  it('keeps what it can read of a stored set that is broken in places', () => {
    const arrangement = opened({
      version: 9,
      scenes: [
        { id: 'dawn', rides: { [BED]: 9, [BELL]: 'loud' }, dials: 'up', follow: { a: 'sideways' } },
        { name: 'A scene with no id' },
        'not a scene',
      ],
      dials: [{ name: 'A dial with no id' }, { id: 'glow', targets: [{ kind: 'ride' }, { kind: 'host', id: 'glow' }] }],
      cues: [{ id: 'bell' }, { id: 'bowl', sample: '8', pan: -4 }],
      quantize: 'sideways',
      cueQuantize: 2,
      morphBars: 'slow',
      follow: 'yes',
    })
    expect(arrangement.snapshot.perform).toEqual({
      ...emptyPerformSet(),
      scenes: [{ id: 'dawn', name: 'dawn', rides: { [BED]: 2 }, dials: {} }],
      dials: [{ id: 'glow', name: 'glow', value: 0, targets: [{ kind: 'host', id: 'glow' }] }],
      cues: [{ id: 'bowl', name: 'bowl', sample: '8', pan: -1 }],
      cueQuantize: 2,
    })
    // A set read that way can be edited like any other.
    arrangement.setPerform({ ...arrangement.snapshot.perform, follow: true }, 'Follow rules')
    expect(stored(arrangement)).toMatchObject({ version: 1, follow: true, quantize: 'bar', morphBars: 2 })
    arrangement.undo()
    expect(arrangement.snapshot.perform.follow).toBe(false)
  })

  it('hands back the same set until it changes, whatever else does', () => {
    const arrangement = new Arrangement()
    arrangement.setPerform(twoScenes(), 'Add scenes')
    const kept = arrangement.snapshot.perform
    arrangement.commit([stroke()], 'Paint')
    arrangement.setMarkers([{ id: 'm1', sec: 4, name: 'Intro' }], 'Set marker')
    // It is in bars and beats: a change of tempo leaves it as it is.
    arrangement.setTempo(90)
    expect(arrangement.snapshot.perform).toBe(kept)
    arrangement.setPerform({ ...twoScenes(), follow: true }, 'Follow rules')
    expect(arrangement.snapshot.perform).not.toBe(kept)
    expect(kept.follow).toBe(false)
  })

  it('leaves the strokes as they were, and tells whoever follows the arrangement', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    const before = arrangement.snapshot
    const clips = track(arrangement.score, 7).clips
    const heard = vi.fn()
    arrangement.onChange(heard)
    arrangement.setPerform(twoScenes(), 'Add scenes')
    expect(heard).toHaveBeenCalledTimes(1)
    expect(arrangement.snapshot.strokes).toBe(before.strokes)
    expect(arrangement.snapshot.sounds).toBe(before.sounds)
    expect(track(arrangement.score, 7).clips).toBe(clips)
  })

  it('moves the edit mark, so a changed set is a change to save', () => {
    const arrangement = new Arrangement()
    const mark = arrangement.editMark
    arrangement.setPerform(twoScenes(), 'Add scenes')
    expect(arrangement.editMark).not.toBe(mark)
    arrangement.undo()
    expect(arrangement.editMark).toBe(mark)
  })

  it('goes with the piece when another takes its place, and comes with the one that is opened', () => {
    const other = new Arrangement()
    const noon = { id: 'noon', name: 'Noon', rides: {}, dials: {} }
    other.setPerform({ ...emptyPerformSet(), scenes: [noon] }, 'Add scene')
    const saved = parseScore(other.serialize())

    const arrangement = new Arrangement()
    arrangement.setPerform(twoScenes(), 'Add scenes')
    arrangement.replace(saved)
    expect(arrangement.snapshot.perform.scenes.map((scene) => scene.id)).toEqual(['noon'])
    expect(arrangement.snapshot.canUndo).toBe(false)
    arrangement.replace()
    expect(arrangement.snapshot.perform).toEqual(emptyPerformSet())
  })
})

describe('a stroke that plays a variant of its sound', () => {
  const bank = FACTORY_SAMPLES[0]
  const variant = variantSampleId(bank.sound, 471, { chords: 10, touch: 25 })
  const sound = { sampleId: bank.id, name: bank.name, url: bank.url }
  const varied = (overrides: Partial<SampleRegion> = {}) =>
    stroke({ ...sound, sourceDurationSec: bank.sound.durationSec, offsetSec: 0, durationSec: 4, ...overrides })

  function painted(strokes: SampleRegion[]): Arrangement {
    const arrangement = new Arrangement()
    arrangement.ensureSound(sound)
    arrangement.commit(strokes, 'Paint')
    return arrangement
  }

  it('stays on its sound\u2019s track and names the variant as the audio it plays', () => {
    const arrangement = painted([varied({ id: 'plain' }), varied({ id: 'varied', startSec: 8, variant })])
    const clips = track(arrangement.score, bank.id).clips
    expect(clips.map((clip) => [clip.id, clip.sourceId])).toEqual([
      ['plain', String(bank.id)],
      ['varied', String(variant)],
    ])
    // One track, one sound on the mixer: a variant is not a sound of its own.
    expect(arrangement.snapshot.sounds.map((each) => each.sampleId)).toEqual([bank.id])
    expect(arrangement.snapshot.sounds[0].strokes).toBe(2)
    expect(arrangement.strokes.map((each) => each.variant)).toEqual([undefined, variant])
  })

  it('has a source that says where its audio comes from again, written once and without an undo step', () => {
    const arrangement = painted([varied({ id: 'a', variant }), varied({ id: 'b', startSec: 8, variant })])
    const sources = arrangement.score.sources.filter((source) => source.id === String(variant))
    expect(sources).toEqual([
      {
        id: String(variant),
        url: `${bank.url}~471~10-0-0-25`,
        durationSec: bank.sound.durationSec,
        meta: { of: bank.id },
      },
    ])
    // Painting was the one step: undone, the strokes go and the source stays for a redo to find.
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes).toEqual([])
    expect(arrangement.snapshot.canUndo).toBe(false)
    expect(arrangement.score.sources.some((source) => source.id === String(variant))).toBe(true)
    expect(arrangement.redo()).toBe(true)
    expect(arrangement.strokes.map((each) => each.variant)).toEqual([variant, variant])
  })

  const other = variantSampleId(bank.sound, 9, { speed: 60, pattern: 30 })
  const three = () => [varied({ id: 'a', variant }), varied({ id: 'b', startSec: 8 }), varied({ id: 'c', startSec: 16, variant: other })]

  it('comes back through a save exactly as it was, and plays the same variant', () => {
    const strokes = three()
    const arrangement = painted(strokes)
    expect(arrangement.strokes).toEqual(strokes)
    const restored = new Arrangement(parseScore(arrangement.serialize()))
    expect(restored.strokes).toEqual(strokes)
    expect(restored.score).toEqual(arrangement.score)
    expect(restored.serialize()).toBe(arrangement.serialize())
    // And put in place of another piece, as a saved session opened is.
    const opened = painted([varied({ id: 'z' })])
    opened.replace(parseScore(arrangement.serialize()))
    expect(opened.strokes).toEqual(strokes)
    expect(opened.serialize()).toBe(arrangement.serialize())
  })

  it('is saved on its sound, with the variant in its paint and no source of its own', () => {
    const arrangement = painted(three())
    const saved = parseScore(arrangement.serialize())
    expect(saved.sources.map((source) => source.id)).toEqual([String(bank.id)])
    const clips = track(saved, bank.id).clips
    expect(clips.map((clip) => [clip.id, clip.sourceId, (clip.meta?.paint as JsonObject).variant])).toEqual([
      ['a', String(bank.id), String(variant)],
      ['b', String(bank.id), undefined],
      ['c', String(bank.id), String(other)],
    ])
    // Nothing else about a clip is written differently for playing a variant.
    const { variant: _, ...paint } = clips[0].meta?.paint as JsonObject
    expect({ ...clips[0], meta: { paint } }).toEqual({ ...track(arrangement.score, bank.id).clips[0], sourceId: String(bank.id) })
    // The document itself is left as it plays: saving is not an edit.
    expect(track(arrangement.score, bank.id).clips.map((clip) => clip.sourceId)).toEqual([String(variant), String(bank.id), String(other)])
    expect(arrangement.snapshot.canUndo).toBe(true)
    expect(arrangement.undo()).toBe(true)
    // With its strokes undone a variant's source stays in the document for a redo, and is not saved.
    expect(arrangement.score.sources.map((source) => source.id)).toContain(String(variant))
    expect(parseScore(arrangement.serialize()).sources.map((source) => source.id)).toEqual([String(bank.id)])
  })

  it('is a stroke of its sound to a build from before there were variants, which plays, exports and saves the piece', () => {
    const saved = parseScore(painted(three()).serialize())
    // What such a build takes for a recording of the person's: any sample id from the first take's on.
    // It cannot find one it did not record, refuses to export the piece and gives the source another number when it saves.
    const takenForATake = (id: string) => Number.isInteger(Number(id)) && Number(id) - takeSampleId(1) >= 0
    expect(takenForATake(String(variant))).toBe(true)
    expect(saved.sources.filter((source) => takenForATake(source.id))).toEqual([])
    // Every clip plays a source the piece has, and one that build knows how to fetch.
    const known = new Map(saved.sources.map((source) => [source.id, source.url]))
    for (const clip of track(saved, bank.id).clips) expect(known.get(clip.sourceId)).toBe(bank.url)
    // It reads its strokes by the words of the paint it knows, and those say what they said before.
    const { variant: _, ...paint } = track(saved, bank.id).clips[0].meta?.paint as JsonObject
    expect(paint).toEqual(track(parseScore(painted([varied({ id: 'a' })]).serialize()), bank.id).clips[0].meta?.paint)
  })

  it('opens on its sound as listed when its paint names what is no variant of that sound', () => {
    const elsewhere = variantSampleId(FACTORY_SAMPLES[1].sound, 471, { chords: 10, touch: 25 })
    for (const named of [String(elsewhere), '12', String(bank.id), variant, null, `${variant}.5`, `-${variant}`]) {
      const saved = JSON.parse(painted([varied({ id: 'a', variant })]).serialize())
      const paint = track(saved, bank.id).clips[0].meta?.paint as JsonObject
      expect(paint.variant).toBe(String(variant))
      paint.variant = named
      const opened = new Arrangement(parseScore(saved))
      expect(opened.strokes).toEqual([varied({ id: 'a' })])
      expect(opened.score.sources.map((source) => source.id)).toEqual([String(bank.id)])
      expect(opened.serialize()).not.toContain('variant')
    }
  })

  it('opens a piece that was saved as the document holds it, and saves it on its sound', () => {
    const arrangement = painted(three())
    const held = serializeScore(arrangement.score)
    expect(parseScore(held).sources.map((source) => source.id)).toEqual([String(bank.id), String(variant), String(other)])
    const opened = new Arrangement(parseScore(held))
    expect(opened.strokes).toEqual(three())
    expect(opened.serialize()).toBe(arrangement.serialize())
  })

  it('can be given another variant, or the sound as it is listed, by an edit', () => {
    const arrangement = painted([varied({ id: 'a', variant })])
    arrangement.commit([varied({ id: 'a', variant: other })], 'Edit')
    expect(track(arrangement.score, bank.id).clips[0].sourceId).toBe(String(other))
    expect(arrangement.score.sources.map((source) => source.id)).toContain(String(other))
    arrangement.commit([varied({ id: 'a' })], 'Edit')
    expect(track(arrangement.score, bank.id).clips[0].sourceId).toBe(String(bank.id))
    expect(arrangement.strokes[0].variant).toBeUndefined()
  })

  it('leaves a piece with none exactly as it was saved before there were variants', () => {
    const arrangement = painted([varied({ id: 'a' }), varied({ id: 'b', startSec: 8 })])
    expect(arrangement.score.sources.map((source) => source.id)).toEqual([String(bank.id)])
    expect(arrangement.strokes.every((each) => !('variant' in each))).toBe(true)
    const saved = arrangement.serialize()
    expect(saved).not.toContain('variant')
    expect(saved).toBe(serializeScore(arrangement.score))
    expect(new Arrangement(parseScore(saved)).serialize()).toBe(saved)
  })
})

describe('strokes of a sound that keeps time and ends', () => {
  afterEach(() => {
    setFieldTempo(DEFAULT_BPM)
    setFieldBars(DEFAULT_BARS)
  })

  const banked = (number: number) => FACTORY_SAMPLES.find((sample) => sample.sound.number === number)!
  /** A stroke of a sound of the bank from the start of the piece, on rows of its own, with the sound as long as it is at 120. */
  const of = (number: number, id: string, row: number, overrides: Partial<SampleRegion> = {}): SampleRegion => {
    const sample = banked(number)
    return stroke({ sampleId: sample.id, name: sample.name, url: sample.url, id, row, startSec: 0, offsetSec: 0, sourceDurationSec: sample.sound.durationSec, durationSec: sample.sound.durationSec, fadeInSec: 0, fadeOutSec: 0, ...overrides })
  }
  const byId = (arrangement: Arrangement, id: string) => arrangement.strokes.find((each) => each.id === id)!
  const clipOf = (arrangement: Arrangement, number: number, id: string) => track(arrangement.score, banked(number).id).clips.find((clip) => clip.id === id)!
  /** A fill of one bar, a rise of eight, a groove of two that comes round, and a single hit. */
  const [FILL, RISE, GROOVE, HIT] = [437, 474, 401, 451]

  it('end with the sound however long they were laid: a rise painted for sixteen bars plays once and stops', () => {
    const arrangement = new Arrangement()
    arrangement.commit([of(FILL, 'f', 0, { durationSec: 16 }), of(RISE, 'r', 4, { durationSec: 32 }), of(GROOVE, 'g', 8, { durationSec: 16 }), of(HIT, 'h', 12, { durationSec: 16 })], 'Paint')
    // The fill is one bar and the rise eight, as the sounds are: neither starts again.
    expect(byId(arrangement, 'f')).toMatchObject({ startSec: 0, durationSec: 2, sourceDurationSec: 2 })
    expect(byId(arrangement, 'r')).toMatchObject({ startSec: 0, durationSec: 16, sourceDurationSec: 16 })
    expect(clipOf(arrangement, FILL, 'f')).toMatchObject({ startSec: 0, durationSec: 2, offsetSec: 0 })
    expect(clipOf(arrangement, FILL, 'f').loop ?? false).toBe(false)
    expect(clipOf(arrangement, RISE, 'r').loop ?? false).toBe(false)
    // The groove comes round under them for as long as it was painted, and a single hit is still repeated as any sound is.
    expect(byId(arrangement, 'g').durationSec).toBe(16)
    expect(clipOf(arrangement, GROOVE, 'g')).toMatchObject({ loop: true, loopStartSec: 0, loopEndSec: 4 })
    expect(byId(arrangement, 'h').durationSec).toBe(16)
    expect(clipOf(arrangement, HIT, 'h')).toMatchObject({ loop: true })
  })

  it('stay as many beats long at any tempo, and still end with the sound there', () => {
    const arrangement = new Arrangement()
    arrangement.commit([of(FILL, 'f', 0, { startSec: 6 }), of(RISE, 'r', 4), of(GROOVE, 'g', 8, { durationSec: 16 })], 'Paint')
    const before = arrangement.strokes
    for (const bpm of [96, 126, 60, 174]) {
      arrangement.setTempo(bpm)
      const beat = 60 / bpm
      const fill = byId(arrangement, 'f')
      const rise = byId(arrangement, 'r')
      // A bar and eight bars, from beat twelve and from the start, with the sound as long as the stroke.
      expect(fill.startSec / beat, String(bpm)).toBeCloseTo(12, 9)
      expect(fill.durationSec / beat, String(bpm)).toBeCloseTo(4, 9)
      expect(rise.durationSec / beat, String(bpm)).toBeCloseTo(32, 9)
      expect(fill.sourceDurationSec, String(bpm)).toBeCloseTo(fill.durationSec, 9)
      expect(rise.sourceDurationSec, String(bpm)).toBeCloseTo(rise.durationSec, 9)
      expect(clipOf(arrangement, FILL, 'f').loop ?? false, String(bpm)).toBe(false)
      expect(clipOf(arrangement, RISE, 'r').loop ?? false, String(bpm)).toBe(false)
      // The groove is still eight bars of a loop of two.
      expect(byId(arrangement, 'g').durationSec / beat, String(bpm)).toBeCloseTo(32, 9)
      expect(clipOf(arrangement, GROOVE, 'g').loop, String(bpm)).toBe(true)
      // Another stroke painted at this tempo is a step that writes every stroke: the fill is not cut by the float dust of its beats.
      arrangement.commit([...arrangement.strokes, stroke({ id: `n${bpm}`, row: 16 })], 'Paint')
      expect(byId(arrangement, 'f'), String(bpm)).toEqual(fill)
      expect(byId(arrangement, 'r'), String(bpm)).toEqual(rise)
      arrangement.undo()
    }
    // Made longer at 96, the fill ends with the sound as it is there: a bar of 2.5 seconds.
    arrangement.setTempo(96)
    arrangement.commit(arrangement.strokes.map((each) => (each.id === 'f' ? { ...each, durationSec: 10 } : each)), 'Trim')
    expect(byId(arrangement, 'f').durationSec).toBeCloseTo(2.5, 9)
    arrangement.undo()
    arrangement.setTempo(120)
    expect(arrangement.strokes).toEqual(before)
  })

  it('laid before the sound was rendered end with it once it is', () => {
    const arrangement = new Arrangement()
    const sample = banked(FILL)
    arrangement.ensureSound({ sampleId: sample.id, name: sample.name, url: sample.url })
    arrangement.commit([of(FILL, 'f', 0, { sourceDurationSec: null, durationSec: 16, fixedLength: true })], 'Paint')
    // Nothing to hold it to yet: it lies as it was painted.
    expect(byId(arrangement, 'f').durationSec).toBe(16)
    arrangement.sourceLoaded(sample.id, 2)
    expect(byId(arrangement, 'f')).toMatchObject({ durationSec: 2, sourceDurationSec: 2 })
    expect(clipOf(arrangement, FILL, 'f').loop ?? false).toBe(false)
  })

  /** A piece as another hand wrote it: the fill's clip seven bars long and repeating its one bar, as the groove's clip does its two. */
  const writtenLong = (): Score => {
    const arrangement = new Arrangement()
    arrangement.commit([of(FILL, 'f', 0, { startSec: 2 }), of(GROOVE, 'g', 8, { durationSec: 16 })], 'Paint')
    const score = structuredClone(arrangement.score)
    const clip = track(score, banked(FILL).id).clips.find((each) => each.id === 'f')!
    Object.assign(clip, { durationSec: 14, loop: true, loopStartSec: 0, loopEndSec: 2 })
    return score
  }

  it('end with the sound in a piece that is opened, which no step here wrote: the clip is not left repeating', () => {
    // As the page finds it when it loads, and as a session file, a town piece or a saved one comes in.
    const loaded = new Arrangement(writtenLong())
    const opened = new Arrangement()
    opened.replace(writtenLong())
    for (const arrangement of [loaded, opened]) {
      expect(byId(arrangement, 'f')).toMatchObject({ startSec: 2, durationSec: 2, sourceDurationSec: 2 })
      expect(clipOf(arrangement, FILL, 'f')).toMatchObject({ startSec: 2, durationSec: 2, offsetSec: 0 })
      expect(clipOf(arrangement, FILL, 'f').loop ?? false).toBe(false)
      // The groove beside it comes round as it was written to.
      expect(byId(arrangement, 'g').durationSec).toBe(16)
      expect(clipOf(arrangement, GROOVE, 'g')).toMatchObject({ loop: true, loopStartSec: 0, loopEndSec: 4 })
      // Opening is no step: there is nothing to undo, and the piece opened whole is the same piece again.
      expect(arrangement.snapshot.canUndo).toBe(false)
      const again = new Arrangement(structuredClone(arrangement.score))
      expect(again.strokes).toEqual(arrangement.strokes)
    }
  })

  it('are held again by an undo that brings back a step where one was longer', () => {
    const arrangement = new Arrangement(writtenLong())
    arrangement.commit([...arrangement.strokes, stroke({ id: 'n', row: 16 })], 'Paint')
    arrangement.undo()
    expect(byId(arrangement, 'f').durationSec).toBe(2)
    expect(clipOf(arrangement, FILL, 'f').loop ?? false).toBe(false)
    arrangement.redo()
    expect(byId(arrangement, 'f').durationSec).toBe(2)
    expect(clipOf(arrangement, FILL, 'f').loop ?? false).toBe(false)
  })

  it('leave every other sound as it was laid: an upload, a made sound, a take and a pack\u2019s sound repeat under a longer stroke', () => {
    // A file of the library, a made sound, a take, and a number in a pack's range (no pack is fetched here).
    const others = [41, 2_000_000_003, 3_000_000_001, 1_000_001_001]
    const long = others.map((sampleId, index) =>
      stroke({ sampleId, name: `Other ${sampleId}`, url: `/other-${sampleId}.wav`, id: `o${index}`, row: index * 2, startSec: 0, offsetSec: 0, sourceDurationSec: 2, durationSec: 16, fadeInSec: 0, fadeOutSec: 0 }),
    )
    const arrangement = new Arrangement()
    arrangement.commit(long, 'Paint')
    const reopened = new Arrangement(structuredClone(arrangement.score))
    for (const each of [arrangement, reopened]) {
      for (const [index, sampleId] of others.entries()) {
        expect(byId(each, `o${index}`), String(sampleId)).toMatchObject({ durationSec: 16, sourceDurationSec: 2 })
        expect(track(each.score, sampleId).clips[0], String(sampleId)).toMatchObject({ durationSec: 16, loop: true, loopStartSec: 0, loopEndSec: 2 })
      }
    }
  })
})

describe('strokes of a sound that keeps time', () => {
  afterEach(() => {
    setFieldTempo(DEFAULT_BPM)
    setFieldBars(DEFAULT_BARS)
  })

  // Found by what it is: the bank's sounds that keep time (a pulse, a drum loop) are still being written.
  const pulse = FACTORY_SAMPLES.find((sample) => sample.sound.bpm !== undefined)!
  /** How long the pulse is at the tempo it is written at, which is the tempo of a new piece. */
  const LENGTH = pulse.sound.durationSec
  const sound = { sampleId: pulse.id, name: pulse.name, url: pulse.url }
  /** From beat 6, half the pulse from a quarter of the way in, with fades of its own: every length a stroke holds in seconds. */
  const timed = (overrides: Partial<SampleRegion> = {}): SampleRegion =>
    stroke({
      ...sound,
      id: 'p',
      // On rows of its own: a stroke that lies over another takes a fade from it, and these are the stroke's own.
      row: 12,
      sourceDurationSec: LENGTH,
      offsetSec: LENGTH / 4,
      durationSec: LENGTH / 2,
      fadeInSec: LENGTH / 16,
      fadeOutSec: LENGTH / 8,
      ...overrides,
    })
  /** The same stroke as it is `by` times slower: as many beats long, from the same beat. */
  const slower = (painted: SampleRegion, by: number): SampleRegion => ({
    ...painted,
    startSec: painted.startSec * by,
    durationSec: painted.durationSec * by,
    offsetSec: painted.offsetSec * by,
    fadeInSec: painted.fadeInSec * by,
    fadeOutSec: painted.fadeOutSec * by,
    sourceDurationSec: painted.sourceDurationSec! * by,
  })
  const byId = (arrangement: Arrangement, id: string) => arrangement.strokes.find((each) => each.id === id)!
  const clipOf = (arrangement: Arrangement, sampleId: number, id: string) =>
    track(arrangement.score, sampleId).clips.find((clip) => clip.id === id)!
  const sourceSec = (arrangement: Arrangement, sampleId: number) =>
    arrangement.score.sources.find((source) => source.id === String(sampleId))?.durationSec

  it('are as many beats long at any tempo: length, place in the sound and fades go with it, and so does the sound’s length', () => {
    expect(pulse.sound.bpm).toBe(DEFAULT_BPM)
    const arrangement = new Arrangement()
    arrangement.commit([timed(), stroke()], 'Paint')
    const before = arrangement.strokes
    const saved = arrangement.serialize()
    expect(byId(arrangement, 'p')).toEqual(timed())
    // Its clip says which tempo its seconds are at; the clip of a sound with no beat to it says nothing, as it always did.
    expect(clipOf(arrangement, pulse.id, 'p').meta?.paint).toMatchObject({ bpm: 120 })
    expect(clipOf(arrangement, 7, 'a').meta?.paint).toEqual({ row: 0, rows: 2, z: expect.any(Number) })

    expect(arrangement.setTempo(60)).toBe(60)
    // Beat 6 is twice as many seconds in, and everything the stroke holds in seconds is twice what it was.
    expect(byId(arrangement, 'p')).toEqual(slower(timed(), 2))
    expect(sourceSec(arrangement, pulse.id)).toBe(2 * LENGTH)
    // What the engine plays says the same, and still plays the sound through once.
    expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({
      startSec: 6,
      durationSec: LENGTH,
      offsetSec: LENGTH / 2,
      fadeInSec: LENGTH / 8,
      fadeOutSec: LENGTH / 4,
      meta: { paint: { bpm: 60, fadeIn: LENGTH / 8, fadeOut: LENGTH / 4 } },
    })
    expect(clipOf(arrangement, pulse.id, 'p').loop ?? false).toBe(false)
    // The stroke beside it plays a sound at its own speed: on its beat, and as long in seconds as it was.
    expect(byId(arrangement, 'a')).toEqual(stroke({ startSec: 6 }))
    expect(sourceSec(arrangement, 7)).toBe(10)
    expect(clipOf(arrangement, 7, 'a').meta?.paint).toEqual({ row: 0, rows: 2, z: expect.any(Number) })
    expect(arrangement.score.meta?.beats).toEqual({ p: 6, a: 6 })

    // Back where it was, everything is exactly what it was: the strokes, and the document down to the last figure.
    arrangement.setTempo(120)
    expect(arrangement.strokes).toEqual(before)
    expect(arrangement.serialize()).toBe(saved)
  })

  it('go faster as well as slower, and by way of tempos in between', () => {
    const arrangement = new Arrangement()
    arrangement.commit([timed()], 'Paint')
    arrangement.setTempo(240)
    expect(byId(arrangement, 'p')).toEqual(slower(timed(), 0.5))
    expect(sourceSec(arrangement, pulse.id)).toBe(LENGTH / 2)
    arrangement.setTempo(96)
    const at96 = byId(arrangement, 'p')
    expect(at96.durationSec).toBeCloseTo((LENGTH / 2) * (120 / 96), 9)
    expect(at96.offsetSec).toBeCloseTo((LENGTH / 4) * (120 / 96), 9)
    expect(at96.sourceDurationSec).toBeCloseTo(LENGTH * (120 / 96), 9)
    expect(at96.startSec).toBeCloseTo(3 * (120 / 96), 9)
  })

  it('repeat their sound as many times as they did: the part a looping clip repeats is the sound at its new length', () => {
    const arrangement = new Arrangement()
    // Two and a half times round the pulse, and a rain that goes round its ten seconds two and a half times too.
    arrangement.commit(
      [
        timed({ offsetSec: 0, durationSec: 2.5 * LENGTH, fadeInSec: 0, fadeOutSec: 0 }),
        stroke({ offsetSec: 0, durationSec: 25 }),
      ],
      'Paint',
    )
    expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({ loop: true, loopStartSec: 0, loopEndSec: LENGTH })
    arrangement.setTempo(60)
    expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({
      durationSec: 5 * LENGTH,
      loop: true,
      loopStartSec: 0,
      loopEndSec: 2 * LENGTH,
    })
    // The rain is ten seconds at any tempo, and its stroke repeats the same ten.
    expect(clipOf(arrangement, 7, 'a')).toMatchObject({ durationSec: 25, loop: true, loopStartSec: 0, loopEndSec: 10 })
  })

  it('keep the part they play when they are reversed', () => {
    const arrangement = new Arrangement()
    arrangement.commit([timed({ reversed: true })], 'Paint')
    const before = clipOf(arrangement, pulse.id, 'p')
    // A reversed stroke counts its offset from the sound's end: the clip names the part by where it starts.
    expect(before.offsetSec).toBe(LENGTH - LENGTH / 4 - LENGTH / 2)
    arrangement.setTempo(60)
    expect(byId(arrangement, 'p')).toEqual(slower(timed({ reversed: true }), 2))
    expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({
      reversed: true,
      offsetSec: 2 * before.offsetSec,
      durationSec: LENGTH,
      meta: { paint: { off: LENGTH / 2, bpm: 60 } },
    })
  })

  it('take a phase along with the tempo, as they take an offset', () => {
    const arrangement = new Arrangement()
    arrangement.ensureSound(sound)
    // Twice round the last three quarters of the pulse, beginning a quarter of it into a repeat.
    const round = timed({ durationSec: 2 * LENGTH, phaseSec: LENGTH / 4, fadeInSec: 0, fadeOutSec: 0 })
    arrangement.commit([round], 'Split stroke')
    expect(byId(arrangement, 'p')).toEqual(round)
    arrangement.setTempo(60)
    expect(byId(arrangement, 'p')).toEqual({ ...slower(round, 2), phaseSec: LENGTH / 2 })
    expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({
      offsetSec: LENGTH,
      loopStartSec: LENGTH / 2,
      loopEndSec: 2 * LENGTH,
      meta: { paint: { off: LENGTH / 2, phase: LENGTH / 2, bpm: 60 } },
    })
    const restored = new Arrangement(parseScore(arrangement.serialize()))
    expect(restored.strokes.find((each) => each.id === 'p')).toEqual({ ...slower(round, 2), phaseSec: LENGTH / 2 })
  })

  it('take every variant of the sound along: its length goes with the tempo as the sound’s does', () => {
    const variant = variantSampleId(pulse.sound, 471, { touch: 25 })
    const arrangement = new Arrangement()
    arrangement.ensureSound(sound)
    arrangement.commit([timed({ variant })], 'Paint')
    expect(sourceSec(arrangement, variant)).toBe(LENGTH)
    arrangement.setTempo(60)
    expect(sourceSec(arrangement, variant)).toBe(2 * LENGTH)
    expect(sourceSec(arrangement, pulse.id)).toBe(2 * LENGTH)
    expect(byId(arrangement, 'p')).toEqual(slower(timed({ variant }), 2))
    expect(clipOf(arrangement, pulse.id, 'p').sourceId).toBe(String(variant))
  })

  it('are as they were, and so is the sound’s length, when a tempo set here is taken back', () => {
    const arrangement = new Arrangement()
    arrangement.commit([timed(), stroke()], 'Paint')
    const was = arrangement.strokes
    arrangement.setTempo(60)
    expect(byId(arrangement, 'p')).toEqual(slower(timed(), 2))
    // The page renders the sound at the tempo of the piece and says how long it came out.
    arrangement.sourceLoaded(pulse.id, 2 * LENGTH)
    expect(sourceSec(arrangement, pulse.id)).toBe(2 * LENGTH)

    expect(arrangement.undo()).toBe(true)
    expect(arrangement.bpm).toBe(120)
    expect(arrangement.strokes).toEqual(was)
    // The sound is as long as it is at 120 again, which the page renders it at next, and the clip says its tempo.
    expect(sourceSec(arrangement, pulse.id)).toBe(LENGTH)
    expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({
      startSec: 3,
      durationSec: LENGTH / 2,
      meta: { paint: { bpm: 120 } },
    })
    expect(arrangement.redo()).toBe(true)
    expect(byId(arrangement, 'p')).toEqual(slower(timed(), 2))
    expect(sourceSec(arrangement, pulse.id)).toBe(2 * LENGTH)
    expect(clipOf(arrangement, pulse.id, 'p').meta?.paint).toMatchObject({ bpm: 60 })
  })

  it('are as old as they had grown when a tempo is taken back or brought back, as every other stroke is', () => {
    const arrangement = new Arrangement()
    arrangement.setAge(2)
    arrangement.commit([timed({ row: 2 }), stroke({ id: 'n', startSec: 12, row: 2 })], 'Paint')
    arrangement.age()
    const rows = () => arrangement.strokes.map((each) => [each.id, each.row])
    arrangement.setTempo(60)
    arrangement.age(3)
    expect(rows()).toEqual([
      ['p', 8],
      ['n', 8],
    ])
    // The step wrote the stroke whole, with the row it was on then: the stroke keeps the one it has sunk to.
    arrangement.undo()
    expect(arrangement.bpm).toBe(120)
    expect(rows()).toEqual([
      ['p', 8],
      ['n', 8],
    ])
    expect(byId(arrangement, 'p')).toEqual(timed({ row: 8 }))
    // And it was not handled: it sinks with the next pass, as the other does.
    arrangement.age()
    expect(rows()).toEqual([
      ['p', 10],
      ['n', 10],
    ])
    arrangement.redo()
    expect(arrangement.bpm).toBe(60)
    expect(rows()).toEqual([
      ['p', 10],
      ['n', 10],
    ])
    expect(byId(arrangement, 'p')).toEqual(slower(timed({ row: 10 }), 2))
    expect(clipOf(arrangement, pulse.id, 'p').meta?.paint).toMatchObject({ bpm: 60, row: 10 })
  })

  it('keep what they have faded by at the back wall when a tempo is taken back or brought back', () => {
    const wall = ROOM_ROWS - 2
    const arrangement = new Arrangement()
    arrangement.setAge(4)
    arrangement.commit([timed({ row: wall })], 'Paint')
    arrangement.age()
    arrangement.setTempo(60)
    arrangement.age()
    expect(byId(arrangement, 'p')).toMatchObject({ row: wall, gainDb: -12 })
    const level = clipOf(arrangement, pulse.id, 'p').gainDb
    arrangement.undo()
    expect(byId(arrangement, 'p')).toEqual(timed({ row: wall, gainDb: -12 }))
    expect(clipOf(arrangement, pulse.id, 'p').gainDb).toBe(level)
    arrangement.age()
    expect(byId(arrangement, 'p').gainDb).toBe(-24)
    arrangement.redo()
    expect(byId(arrangement, 'p')).toEqual(slower(timed({ row: wall, gainDb: -24 }), 2))
  })

  it('stay off the field when they aged away after a tempo that is then taken back, and when it is brought back', () => {
    const arrangement = new Arrangement()
    arrangement.setAge(4)
    arrangement.commit([timed({ row: 2 }), stroke({ id: 'n', startSec: 12, row: 2 })], 'Paint')
    arrangement.age()
    arrangement.setTempo(60)
    arrangement.age(40)
    expect(arrangement.strokes).toEqual([])
    arrangement.undo()
    expect(arrangement.bpm).toBe(120)
    expect(arrangement.strokes).toEqual([])
    // Its clip is as `age` left it: silent, marked, and in seconds of the tempo it names.
    expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({
      muted: true,
      durationSec: LENGTH / 2,
      meta: { paint: { gone: true, bpm: 120 } },
    })
    arrangement.redo()
    expect(arrangement.bpm).toBe(60)
    expect(arrangement.strokes).toEqual([])
    expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({
      muted: true,
      meta: { paint: { gone: true, bpm: 60 } },
    })
    // The step before it still finds both: the strokes it painted go.
    arrangement.undo()
    arrangement.undo()
    expect(track(arrangement.score, pulse.id).clips).toEqual([])
    expect(track(arrangement.score, 7).clips).toEqual([])
  })

  it('take the length their sound has at the tempo of the piece when it was decoded after a tempo that is then taken back', () => {
    const arrangement = new Arrangement()
    arrangement.ensureSound(sound)
    // Laid down before its sound was rendered: the document does not know how long the sound is.
    const waiting = timed({ sourceDurationSec: null, offsetSec: 0, durationSec: 2, fadeInSec: 0, fadeOutSec: 0 })
    arrangement.commit([waiting], 'Paint')
    expect(sourceSec(arrangement, pulse.id)).toBeUndefined()
    arrangement.setTempo(60)
    // The page renders it at 60, and says how long it came out.
    arrangement.sourceLoaded(pulse.id, 2 * LENGTH)
    expect(byId(arrangement, 'p').sourceDurationSec).toBe(2 * LENGTH)
    const at60 = byId(arrangement, 'p')

    // The step gave the sound no length, having none to go by: it is as long at 120 as it is rendered there.
    arrangement.undo()
    expect(arrangement.bpm).toBe(120)
    expect(sourceSec(arrangement, pulse.id)).toBe(LENGTH)
    expect(byId(arrangement, 'p')).toMatchObject({
      startSec: 3,
      sourceDurationSec: LENGTH,
      durationSec: at60.durationSec / 2,
    })
    // Which is what the page's render at 120 says too, to the sample.
    arrangement.sourceLoaded(pulse.id, LENGTH)
    expect(byId(arrangement, 'p').sourceDurationSec).toBe(LENGTH)
    arrangement.redo()
    expect(arrangement.bpm).toBe(60)
    expect(sourceSec(arrangement, pulse.id)).toBe(2 * LENGTH)
    expect(byId(arrangement, 'p')).toEqual(at60)
  })

  it('find their sound as long as it is at the tempo of the piece when it was first used after a tempo that is then taken back', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    arrangement.setTempo(60)
    arrangement.ensureSound(sound)
    arrangement.commit([...arrangement.strokes, slower(timed(), 2)], 'Paint')
    expect(sourceSec(arrangement, pulse.id)).toBe(2 * LENGTH)
    arrangement.undo()
    arrangement.undo()
    expect(arrangement.bpm).toBe(120)
    // The sound stays in the piece with no stroke of it, and a stroke painted now reads its length off it.
    expect(sourceSec(arrangement, pulse.id)).toBe(LENGTH)
    expect(arrangement.snapshot.sounds.find((each) => each.sampleId === pulse.id)?.durationSec).toBe(LENGTH)
    arrangement.redo()
    expect(sourceSec(arrangement, pulse.id)).toBe(2 * LENGTH)
    arrangement.redo()
    expect(byId(arrangement, 'p')).toEqual(slower(timed(), 2))
  })

  describe('and undo across a change of tempo that a Link session made', () => {
    /** Painted and then cut to half its length at 120: two steps, the second of which changes nothing but lengths. */
    function paintedAndCut(): Arrangement {
      const arrangement = new Arrangement()
      arrangement.commit([timed({ fixedLength: true }), stroke()], 'Paint')
      arrangement.commit([timed({ fixedLength: true, durationSec: LENGTH / 4 }), stroke()], 'Trim')
      return arrangement
    }
    const whole = timed({ fixedLength: true })
    const cut = timed({ fixedLength: true, durationSec: LENGTH / 4 })

    it('bring a stroke back as many beats long as it was, at the tempo the piece has now', () => {
      const arrangement = paintedAndCut()
      arrangement.setTempo(60, 'session')
      expect(byId(arrangement, 'p')).toEqual(slower(cut, 2))

      // The cut is taken back: the stroke was half the pulse then, which is twice as many seconds at 60.
      expect(arrangement.undo()).toBe(true)
      expect(arrangement.bpm).toBe(60)
      expect(byId(arrangement, 'p')).toEqual(slower(whole, 2))
      // The document is brought in line: its clip is in seconds of the tempo the piece has now.
      expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({
        startSec: 6,
        durationSec: LENGTH,
        offsetSec: LENGTH / 2,
        meta: { paint: { bpm: 60 } },
      })
      expect(arrangement.redo()).toBe(true)
      expect(byId(arrangement, 'p')).toEqual(slower(cut, 2))
      expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({ durationSec: LENGTH / 2, meta: { paint: { bpm: 60 } } })
      // The rain beside it was never touched by any of it.
      expect(byId(arrangement, 'a')).toEqual(stroke({ startSec: 6 }))
    })

    it('bring a stroke back whole when the step changed nothing it holds in seconds: its level, its row, its start', () => {
      for (const change of [{ gainDb: -6 }, { row: 5 }, { muted: true }, { startSec: 8 }] as Partial<SampleRegion>[]) {
        const arrangement = new Arrangement()
        arrangement.commit([whole, stroke()], 'Paint')
        arrangement.commit([{ ...whole, ...change }, stroke()], 'Edit')
        arrangement.setTempo(60, 'session')
        const edited = slower({ ...whole, ...change }, 2)
        expect(byId(arrangement, 'p'), JSON.stringify(change)).toEqual(edited)
        // Taken back, the stroke is what it was before the edit, as long in beats as it is now: nothing is stretched twice.
        arrangement.undo()
        expect(byId(arrangement, 'p'), JSON.stringify(change)).toEqual(slower(whole, 2))
        expect(clipOf(arrangement, pulse.id, 'p'), JSON.stringify(change)).toMatchObject({
          durationSec: LENGTH,
          offsetSec: LENGTH / 2,
          meta: { paint: { bpm: 60, fadeIn: LENGTH / 8, fadeOut: LENGTH / 4 } },
        })
        arrangement.redo()
        expect(byId(arrangement, 'p'), JSON.stringify(change)).toEqual(edited)
        // And back at the tempo it was all done at, it is as it was then.
        arrangement.setTempo(120, 'session')
        expect(byId(arrangement, 'p'), JSON.stringify(change)).toEqual({ ...whole, ...change })
      }
    })

    it('bring a stroke back when only where it starts in its sound changed, or only a fade', () => {
      for (const change of [{ offsetSec: LENGTH / 8 }, { fadeInSec: LENGTH / 32 }, { fadeOutSec: 0 }] as Partial<SampleRegion>[]) {
        const arrangement = new Arrangement()
        arrangement.commit([whole, stroke()], 'Paint')
        arrangement.commit([{ ...whole, ...change }, stroke()], 'Edit')
        arrangement.setTempo(60, 'session')
        arrangement.undo()
        expect(byId(arrangement, 'p'), JSON.stringify(change)).toEqual(slower(whole, 2))
        arrangement.redo()
        expect(byId(arrangement, 'p'), JSON.stringify(change)).toEqual(slower({ ...whole, ...change }, 2))
      }
    })

    it('redo a step taken back before the tempo changed', () => {
      const arrangement = paintedAndCut()
      arrangement.undo()
      expect(byId(arrangement, 'p')).toEqual(whole)
      arrangement.setTempo(60, 'session')
      expect(byId(arrangement, 'p')).toEqual(slower(whole, 2))
      // The cut is made again: a quarter of the pulse at 120, which is twice as many seconds at 60.
      expect(arrangement.redo()).toBe(true)
      expect(byId(arrangement, 'p')).toEqual(slower(cut, 2))
      expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({ durationSec: LENGTH / 2, meta: { paint: { bpm: 60 } } })
      expect(arrangement.undo()).toBe(true)
      expect(byId(arrangement, 'p')).toEqual(slower(whole, 2))
    })

    it('bring back a stroke that was painted, and one that was erased, at another tempo', () => {
      const arrangement = paintedAndCut()
      arrangement.commit([stroke()], 'Erase')
      arrangement.setTempo(60, 'session')
      expect(arrangement.strokes.map((each) => each.id)).toEqual(['a'])
      // The erased stroke comes back as its clip was written at 120, and is read at 60.
      arrangement.undo()
      expect(byId(arrangement, 'p')).toEqual(slower(cut, 2))
      expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({ durationSec: LENGTH / 2, meta: { paint: { bpm: 60 } } })
      // All the way back to nothing, and forward again to the stroke as it was first painted.
      arrangement.undo()
      arrangement.undo()
      expect(arrangement.strokes).toEqual([])
      arrangement.redo()
      expect(byId(arrangement, 'p')).toEqual(slower(whole, 2))
      expect(sourceSec(arrangement, pulse.id)).toBe(2 * LENGTH)
    })

    it('go the other way too: steps made at a slower tempo, taken back and made again at a faster one', () => {
      const arrangement = new Arrangement()
      arrangement.setTempo(60, 'session')
      // Painted at 60, where the pulse is twice as long as it is written.
      const wholeAt60 = slower(whole, 2)
      const cutAt60 = slower(cut, 2)
      arrangement.commit([wholeAt60], 'Paint')
      // The page learns the sound's length when it is rendered at the tempo of the piece.
      expect(sourceSec(arrangement, pulse.id)).toBe(2 * LENGTH)
      arrangement.commit([cutAt60], 'Trim')
      arrangement.setTempo(120, 'session')
      expect(byId(arrangement, 'p')).toEqual(cut)
      arrangement.undo()
      expect(byId(arrangement, 'p')).toEqual(whole)
      expect(clipOf(arrangement, pulse.id, 'p')).toMatchObject({ durationSec: LENGTH / 2, meta: { paint: { bpm: 120 } } })
      arrangement.redo()
      expect(byId(arrangement, 'p')).toEqual(cut)
      arrangement.setTempo(60, 'session')
      expect(byId(arrangement, 'p')).toEqual(cutAt60)
    })

    it('leave a stroke of a sound with no beat to it as long in seconds as the step it goes back to left it', () => {
      const arrangement = new Arrangement()
      arrangement.commit([stroke()], 'Paint')
      arrangement.commit([stroke({ durationSec: 2 })], 'Trim')
      arrangement.setTempo(60, 'session')
      arrangement.undo()
      expect(byId(arrangement, 'a')).toEqual(stroke({ startSec: 6 }))
      arrangement.redo()
      expect(byId(arrangement, 'a')).toEqual(stroke({ startSec: 6, durationSec: 2 }))
    })
  })

  it('come back through a save at a tempo of its own exactly as they were', () => {
    const arrangement = new Arrangement()
    arrangement.commit([timed(), stroke()], 'Paint')
    arrangement.setTempo(90)
    // And one painted at 90, in seconds of 90.
    const at90 = slower(timed({ id: 'q', startSec: 6 }), 120 / 90)
    arrangement.commit([...arrangement.strokes, at90], 'Paint')
    const strokes = arrangement.strokes
    expect(byId(arrangement, 'q')).toEqual(at90)
    const saved = arrangement.serialize()
    setFieldTempo(DEFAULT_BPM)

    const opened = new Arrangement(parseScore(saved))
    expect(opened.bpm).toBe(90)
    expect(opened.strokes).toEqual(strokes)
    // Nothing needed fixing up on the way in, and it has nothing to undo.
    expect(opened.serialize()).toBe(saved)
    expect(opened.snapshot.canUndo).toBe(false)

    // Put in the place of another piece, as the page opens a saved one, it is the same again.
    setFieldTempo(DEFAULT_BPM)
    const other = new Arrangement()
    other.replace(parseScore(saved))
    expect(other.strokes).toEqual(strokes)
    expect(other.serialize()).toBe(saved)
  })

  it('read a clip that says no tempo exactly as it is written: every piece saved before sounds kept time', () => {
    const arrangement = new Arrangement()
    arrangement.commit([timed(), stroke()], 'Paint')
    arrangement.setTempo(90)
    const strokes = arrangement.strokes
    // The piece as a build before this one would have saved it: no clip says which tempo its seconds are at.
    const saved = JSON.parse(arrangement.serialize()) as Score
    for (const each of saved.tracks) {
      if (each.kind !== 'audio') continue
      for (const clip of each.clips) {
        const paint = clip.meta?.paint as JsonObject | undefined
        if (paint) delete paint.bpm
      }
    }
    expect(JSON.stringify(saved.tracks)).not.toContain('"bpm"')
    setFieldTempo(DEFAULT_BPM)

    const opened = new Arrangement(parseScore(JSON.stringify(saved)))
    // Its seconds are taken as seconds of the tempo the piece has: nothing is stretched.
    expect(opened.strokes).toEqual(strokes)
    // From here on the pulse's clip says its tempo, and the rain's still says none.
    expect(clipOf(opened, pulse.id, 'p').meta?.paint).toMatchObject({ bpm: 90 })
    expect(clipOf(opened, 7, 'a').meta?.paint).not.toHaveProperty('bpm')
    expect(opened.serialize()).toBe(arrangement.serialize())
  })

  it('leave a piece with none exactly as it was saved before sounds kept time, at any tempo', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke(), stroke({ id: 'b', startSec: 12, fadeInSec: 0.25 })], 'Paint')
    arrangement.setTempo(90)
    arrangement.commit([...arrangement.strokes, stroke({ id: 'c', startSec: 20 })], 'Paint')
    const saved = arrangement.serialize()
    // The tempo of the piece is the document's own; no clip carries one.
    expect(JSON.stringify(parseScore(saved).tracks)).not.toContain('"bpm"')
    setFieldTempo(DEFAULT_BPM)
    expect(new Arrangement(parseScore(saved)).serialize()).toBe(saved)
  })

  it('keep what a length drag cut off through a tempo change under it, as many beats long as it was', () => {
    const arrangement = new Arrangement()
    // The pulse at bar 8, past the four bars the piece is about to be cut to; the rain at bar 2.
    arrangement.commit([timed({ startSec: 14 }), stroke()], 'Paint')
    arrangement.beginGesture()
    arrangement.setBars(4)
    expect(arrangement.strokes.map((each) => each.id)).toEqual(['a'])
    // A Link session moves the tempo while the end of the brace is held.
    arrangement.setTempo(60)
    arrangement.setBars(16)
    arrangement.endGesture()
    expect(byId(arrangement, 'p')).toEqual(slower(timed({ startSec: 14 }), 2))
    expect(byId(arrangement, 'a')).toEqual(stroke({ startSec: 6 }))
    expect(clipOf(arrangement, pulse.id, 'p').loop ?? false).toBe(false)
  })
})

describe('a stroke that takes chords in turn', () => {
  const bank = FACTORY_SAMPLES.find((each) => chordMoves(each.sound).length >= 3) ?? FACTORY_SAMPLES[0]
  const [one, two, three] = chordMoves(bank.sound)
  const variant = variantSampleId(bank.sound, 471, { pattern: 35, touch: 25 })
  const sound = { sampleId: bank.id, name: bank.name, url: bank.url }
  const laid = (overrides: Partial<SampleRegion> = {}) =>
    stroke({ ...sound, sourceDurationSec: bank.sound.durationSec, offsetSec: 0, durationSec: 4, ...overrides })
  const chords = { steps: [0, one, two], every: 4 }
  const onChord = (step: number, of?: number) => String(variantOnChord(bank.id, of, step))

  function painted(strokes: SampleRegion[]): Arrangement {
    const arrangement = new Arrangement()
    arrangement.ensureSound(sound)
    arrangement.commit(strokes, 'Paint')
    return arrangement
  }

  it('stays one clip on its sound\u2019s track, which names the audio of each chord and has a source for each', () => {
    const arrangement = painted([laid({ id: 'plain' }), laid({ id: 'turning', startSec: 8, chords })])
    const [plain, turning] = track(arrangement.score, bank.id).clips
    expect('turns' in plain).toBe(false)
    expect((plain.meta?.paint as JsonObject).chords).toBeUndefined()
    expect(turning.sourceId).toBe(String(bank.id))
    expect(turning.turns).toEqual({ sourceIds: [String(bank.id), onChord(one), onChord(two)], every: 4 })
    expect((turning.meta?.paint as JsonObject).chords).toEqual(chords)
    // One track, one sound on the mixer: a chord is not a sound of its own.
    expect(arrangement.score.tracks.filter((each) => each.kind === 'audio' && each.clips.length > 0)).toHaveLength(1)
    const sources = arrangement.score.sources.filter((source) => [onChord(one), onChord(two)].includes(source.id))
    expect(sources.map((source) => source.url)).toEqual([`${bank.url}~1~0-0-0-0~${one}`, `${bank.url}~1~0-0-0-0~${two}`])
    for (const source of sources) expect(source.meta).toEqual({ of: bank.id })
    expect(arrangement.strokes.map((each) => each.chords)).toEqual([undefined, chords])
  })

  it('is given chords, other chords and none by an edit: one step back each, and the clip is the same clip', () => {
    const arrangement = painted([laid({ id: 'a' })])
    const clipOf = () => track(arrangement.score, bank.id).clips[0]
    arrangement.commit([laid({ id: 'a', chords })], 'Set chords')
    expect(clipOf().id).toBe('a')
    expect(clipOf().turns?.sourceIds).toHaveLength(3)
    // How long a chord lasts, and which chords: the turns follow the paint.
    arrangement.commit([laid({ id: 'a', chords: { steps: [0, one, two], every: 2 } })], 'Set chords')
    expect(clipOf().turns).toEqual({ sourceIds: [String(bank.id), onChord(one), onChord(two)], every: 2 })
    arrangement.commit([laid({ id: 'a', chords: { steps: [three, 0], every: 1 } })], 'Set chords')
    expect(clipOf().sourceId).toBe(onChord(three))
    expect(clipOf().turns).toEqual({ sourceIds: [onChord(three), String(bank.id)] })
    expect(arrangement.score.sources.map((source) => source.id)).toContain(onChord(three))
    // Held on one chord it plays that chord's audio and takes no turns.
    arrangement.commit([laid({ id: 'a', chords: { steps: [two], every: 1 } })], 'Set chords')
    expect(clipOf().sourceId).toBe(onChord(two))
    expect('turns' in clipOf()).toBe(false)
    expect(arrangement.strokes[0].chords).toEqual({ steps: [two], every: 1 })
    arrangement.commit([laid({ id: 'a' })], 'Take chords off')
    expect(clipOf().sourceId).toBe(String(bank.id))
    expect('turns' in clipOf()).toBe(false)
    expect((clipOf().meta?.paint as JsonObject).chords).toBeUndefined()
    expect(arrangement.strokes).toEqual([laid({ id: 'a' })])
    // Back through every step, and forward again.
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes[0].chords).toEqual({ steps: [two], every: 1 })
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes[0].chords).toEqual({ steps: [three, 0], every: 1 })
    expect(clipOf().turns).toEqual({ sourceIds: [onChord(three), String(bank.id)] })
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes[0].chords).toEqual(chords)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes).toEqual([laid({ id: 'a' })])
    expect('turns' in clipOf()).toBe(false)
    expect(arrangement.redo()).toBe(true)
    expect(clipOf().turns).toEqual({ sourceIds: [String(bank.id), onChord(one), onChord(two)], every: 4 })
  })

  it('that varies plays its variant on each chord, and keeps its chords when it is given another variant', () => {
    const arrangement = painted([laid({ id: 'a', variant, chords })])
    const clipOf = () => track(arrangement.score, bank.id).clips[0]
    expect(clipOf().turns?.sourceIds).toEqual([onChord(0, variant), onChord(one, variant), onChord(two, variant)])
    expect(clipOf().sourceId).toBe(onChord(0, variant))
    expect(arrangement.strokes).toEqual([laid({ id: 'a', variant, chords })])
    const other = variantSampleId(bank.sound, 9, { speed: 60, pattern: 30 })
    arrangement.commit([laid({ id: 'a', variant: other, chords })], 'Again')
    expect(clipOf().turns?.sourceIds).toEqual([onChord(0, other), onChord(one, other), onChord(two, other)])
    expect(arrangement.strokes).toEqual([laid({ id: 'a', variant: other, chords })])
    for (const id of strokeAudioIds(arrangement.strokes[0])) expect(arrangement.score.sources.map((source) => source.id)).toContain(String(id))
  })

  it('comes back through a save exactly as it was, saved on its sound with no turns and no source for a chord', () => {
    const strokes = [
      laid({ id: 'a', chords }),
      laid({ id: 'b', startSec: 8, variant, chords: { steps: [one, 0], every: 2 } }),
      laid({ id: 'c', startSec: 16, chords: { steps: [two], every: 1 } }),
      laid({ id: 'd', startSec: 24, variant }),
      laid({ id: 'e', startSec: 32 }),
    ]
    const arrangement = painted(strokes)
    expect(arrangement.strokes).toEqual(strokes)
    const text = arrangement.serialize()
    const saved = parseScore(text)
    expect(saved.sources.map((source) => source.id)).toEqual([String(bank.id)])
    expect(text).not.toContain('"turns"')
    expect(track(saved, bank.id).clips.map((clip) => [clip.id, clip.sourceId, (clip.meta?.paint as JsonObject).variant, (clip.meta?.paint as JsonObject).chords])).toEqual([
      ['a', String(bank.id), undefined, chords],
      ['b', String(bank.id), String(variant), { steps: [one, 0], every: 2 }],
      ['c', String(bank.id), undefined, { steps: [two], every: 1 }],
      ['d', String(bank.id), String(variant), undefined],
      ['e', String(bank.id), undefined, undefined],
    ])
    const restored = new Arrangement(parseScore(text))
    expect(restored.strokes).toEqual(strokes)
    expect(restored.score).toEqual(arrangement.score)
    expect(restored.serialize()).toBe(text)
    // And put in place of another piece, as a saved session opened is.
    const opened = painted([laid({ id: 'z' })])
    opened.replace(parseScore(text))
    expect(opened.strokes).toEqual(strokes)
    expect(opened.serialize()).toBe(text)
    // A piece saved as the document holds it opens the same, and is saved on its sound.
    const held = new Arrangement(parseScore(serializeScore(arrangement.score)))
    expect(held.strokes).toEqual(strokes)
    expect(held.serialize()).toBe(text)
  })

  it('is a stroke of its sound, or of its variant, to a build from before there were chords', () => {
    const saved = parseScore(
      painted([laid({ id: 'a', chords }), laid({ id: 'b', startSec: 8, variant, chords: { steps: [one, 0], every: 2 } })]).serialize(),
    )
    // Such a build reads a stroke by the words of the paint it knows: without the chords they say what they said before.
    const plain = parseScore(painted([laid({ id: 'a' }), laid({ id: 'b', startSec: 8, variant })]).serialize())
    const without = (score: Score) =>
      track(score, bank.id).clips.map((clip) => {
        const { chords: _, ...paint } = clip.meta?.paint as JsonObject
        return { ...clip, meta: { ...clip.meta, paint } }
      })
    expect(without(saved)).toEqual(track(plain, bank.id).clips)
    expect(saved.sources).toEqual(plain.sources)
    // And the piece it saves again has lost nothing but the chords it never read.
    expect(new Arrangement(plain).strokes).toEqual([laid({ id: 'a' }), laid({ id: 'b', startSec: 8, variant })])
  })

  it('reads no chords on a stroke of what is no factory sound, and none it cannot keep', () => {
    const take = new Arrangement()
    take.ensureSound({ sampleId: 7, name: 'Rain', url: '/rain.wav' })
    take.commit([{ ...stroke({ id: 'r' }), chords }], 'Paint')
    expect('turns' in track(take.score, 7).clips[0]).toBe(false)
    expect(take.strokes[0].chords).toBeUndefined()
    const saved = JSON.parse(painted([laid({ id: 'a', chords })]).serialize())
    for (const odd of [null, 4, [], { steps: [] }, { steps: ['a', 1] }]) {
      ;(track(saved, bank.id).clips[0].meta?.paint as JsonObject).chords = odd as never
      const opened = new Arrangement(parseScore(saved))
      expect(opened.strokes, JSON.stringify(odd)).toEqual([laid({ id: 'a' })])
      expect(opened.score.sources.map((source) => source.id)).toEqual([String(bank.id)])
    }
    // Steps out of reach are kept inside it, as the stroke would keep them.
    ;(track(saved, bank.id).clips[0].meta?.paint as JsonObject).chords = { steps: [0, 40], every: 500 }
    expect(new Arrangement(parseScore(saved)).strokes[0].chords).toEqual({ steps: [0, 3], every: 64 })
  })

  it('of a sound that keeps time keeps its chords across a tempo change, and the audio of each chord is as long as the sound is there', () => {
    const pulse = FACTORY_SAMPLES.find((each) => each.sound.bpm !== undefined && !each.sound.kit && chordMoves(each.sound).length >= 2)!
    const [up, down] = chordMoves(pulse.sound)
    const LENGTH = pulse.sound.durationSec
    const turns = { steps: [0, up, down], every: 2 }
    const arrangement = new Arrangement()
    arrangement.ensureSound({ sampleId: pulse.id, name: pulse.name, url: pulse.url })
    // Twice round the pulse, from the top of the piece.
    arrangement.commit(
      [stroke({ sampleId: pulse.id, name: pulse.name, url: pulse.url, id: 'p', startSec: 0, sourceDurationSec: LENGTH, offsetSec: 0, durationSec: 2 * LENGTH, chords: turns })],
      'Paint',
    )
    const ids = [String(pulse.id), String(variantOnChord(pulse.id, undefined, up)), String(variantOnChord(pulse.id, undefined, down))]
    const lengths = () => ids.map((id) => arrangement.score.sources.find((source) => source.id === id)?.durationSec)
    const clipOf = () => track(arrangement.score, pulse.id).clips[0]
    expect(lengths()).toEqual([LENGTH, LENGTH, LENGTH])
    expect(clipOf().turns).toEqual({ sourceIds: ids, every: 2 })
    const saved = arrangement.serialize()

    arrangement.setTempo(60)
    // The same chords in the same turns, twice round a sound that is twice as long, and every chord's audio with it.
    expect(clipOf().turns).toEqual({ sourceIds: ids, every: 2 })
    expect(clipOf()).toMatchObject({ durationSec: 4 * LENGTH, loop: true, loopEndSec: 2 * LENGTH, meta: { paint: { bpm: 60, chords: turns } } })
    expect(lengths()).toEqual([2 * LENGTH, 2 * LENGTH, 2 * LENGTH])
    expect(arrangement.strokes[0]).toMatchObject({ chords: turns, durationSec: 4 * LENGTH, sourceDurationSec: 2 * LENGTH })

    arrangement.setTempo(120)
    expect(arrangement.serialize()).toBe(saved)
  })

  it('leaves a piece with none exactly as it was saved before there were chords', () => {
    const arrangement = painted([laid({ id: 'a' }), laid({ id: 'b', startSec: 8 })])
    const saved = arrangement.serialize()
    expect(saved).not.toContain('chords":{"steps')
    expect(saved).not.toContain('"turns"')
    expect(saved).toBe(serializeScore(arrangement.score))
    expect(arrangement.strokes.every((each) => !('chords' in each))).toBe(true)
  })
})

describe('a stroke that stays on a pass', () => {
  const bank = FACTORY_SAMPLES.find((each) => chordMoves(each.sound).length >= 3) ?? FACTORY_SAMPLES[0]
  const [one, two] = chordMoves(bank.sound)
  const variant = variantSampleId(bank.sound, 471, { pattern: 35, touch: 25 })
  const sound = { sampleId: bank.id, name: bank.name, url: bank.url }
  const laid = (overrides: Partial<SampleRegion> = {}) =>
    stroke({ ...sound, sourceDurationSec: bank.sound.durationSec, offsetSec: 0, durationSec: 4, ...overrides })
  const chords = { steps: [0, one, two], every: 4 }
  const onChord = (step: number, of?: number) => String(variantOnChord(bank.id, of, step))
  const paintOf = (clip: { meta?: JsonObject }) => clip.meta?.paint as JsonObject

  function painted(strokes: SampleRegion[]): Arrangement {
    const arrangement = new Arrangement()
    arrangement.ensureSound(sound)
    arrangement.ensureSound({ sampleId: 7, name: 'Rain', url: '/rain.wav' })
    arrangement.commit(strokes, 'Paint')
    return arrangement
  }

  it('is held as a clip that plays the kept pass alone: its audio, no turns and no chance, with its chance in its paint', () => {
    // Pass 5 is on the second chord, pass 9 on the third.
    const arrangement = painted([
      laid({ id: 'a', chords, stay: 5 }),
      laid({ id: 'b', startSec: 8, variant, chords, chance: 0.5, stay: 9 }),
      stroke({ id: 'r', chance: 0.25, stay: 0 }),
    ])
    const [a, b] = track(arrangement.score, bank.id).clips
    expect(a.sourceId).toBe(onChord(one))
    expect('turns' in a).toBe(false)
    expect(paintOf(a)).toMatchObject({ chords, stay: 5 })
    expect('chance' in paintOf(a)).toBe(false)
    expect(b.sourceId).toBe(onChord(two, variant))
    expect('turns' in b).toBe(false)
    expect('chance' in b).toBe(false)
    expect(paintOf(b)).toMatchObject({ chords, stay: 9, chance: 0.5 })
    // A stroke of a take that is left to chance: it has one audio, and now sounds on every pass.
    const [r] = track(arrangement.score, 7).clips
    expect(r.sourceId).toBe('7')
    expect('chance' in r).toBe(false)
    expect(paintOf(r)).toMatchObject({ stay: 0, chance: 0.25 })
    // The strokes are what was laid, their chance and their chords with them.
    expect(arrangement.strokes).toEqual([
      laid({ id: 'a', chords, stay: 5 }),
      laid({ id: 'b', startSec: 8, variant, chords, chance: 0.5, stay: 9 }),
      stroke({ id: 'r', chance: 0.25, stay: 0 }),
    ])
    // The piece has a source for the audio each plays, and none for the chords they would take in turn.
    const sources = arrangement.score.sources.map((each) => each.id)
    expect(sources).toEqual(expect.arrayContaining([onChord(one), onChord(two, variant)]))
    expect(sources).not.toContain(onChord(two))
    expect(sources).not.toContain(onChord(one, variant))
  })

  it('is kept, kept elsewhere and let move by an edit: one step back each, and the clip is the same clip', () => {
    const arrangement = painted([laid({ id: 'a', chords, chance: 0.5 })])
    const clipOf = () => track(arrangement.score, bank.id).clips[0]
    const moving = { sourceIds: [String(bank.id), onChord(one), onChord(two)], every: 4 }
    expect(clipOf().turns).toEqual(moving)
    expect(clipOf().chance).toBe(0.5)
    const steps = arrangement.undoSteps.length
    arrangement.commit([laid({ id: 'a', chords, chance: 0.5, stay: 5 })], 'Stay')
    expect(arrangement.undoSteps.length).toBe(steps + 1)
    expect(clipOf().id).toBe('a')
    expect(clipOf().sourceId).toBe(onChord(one))
    expect(clipOf().turns).toBeUndefined()
    // Every pass: the engine is told no chance, or that of every pass.
    expect(clipOf().chance ?? 1).toBe(1)
    // The same again is no step.
    arrangement.commit([laid({ id: 'a', chords, chance: 0.5, stay: 5 })], 'Stay')
    expect(arrangement.undoSteps.length).toBe(steps + 1)
    arrangement.commit([laid({ id: 'a', chords, chance: 0.5, stay: 9 })], 'Stay')
    expect(clipOf().sourceId).toBe(onChord(two))
    expect(arrangement.strokes[0].stay).toBe(9)
    arrangement.commit([laid({ id: 'a', chords, chance: 0.5 })], 'Let it move')
    expect(clipOf().turns).toEqual(moving)
    expect(clipOf().sourceId).toBe(String(bank.id))
    expect(clipOf().chance).toBe(0.5)
    expect('stay' in paintOf(clipOf())).toBe(false)
    expect('chance' in paintOf(clipOf())).toBe(false)
    expect(arrangement.strokes).toEqual([laid({ id: 'a', chords, chance: 0.5 })])
    // Back through every step, and forward again.
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes[0].stay).toBe(9)
    expect(clipOf().sourceId).toBe(onChord(two))
    expect(clipOf().turns).toBeUndefined()
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes[0]).toEqual(laid({ id: 'a', chords, chance: 0.5, stay: 5 }))
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes).toEqual([laid({ id: 'a', chords, chance: 0.5 })])
    expect(clipOf().turns).toEqual(moving)
    expect(clipOf().chance).toBe(0.5)
    expect(arrangement.redo()).toBe(true)
    expect(arrangement.strokes[0].stay).toBe(5)
    expect(clipOf().sourceId).toBe(onChord(one))
  })

  it('keeps its stay through another variant and other chords, and loses it once nothing about it moves', () => {
    const arrangement = painted([laid({ id: 'a', chords, stay: 5 })])
    const clipOf = () => track(arrangement.score, bank.id).clips[0]
    arrangement.commit([laid({ id: 'a', variant, chords, stay: 5 })], 'Again')
    expect(clipOf().sourceId).toBe(onChord(one, variant))
    expect(arrangement.strokes[0]).toEqual(laid({ id: 'a', variant, chords, stay: 5 }))
    // Other chords: the pass kept is on whatever chord those have there.
    arrangement.commit([laid({ id: 'a', variant, chords: { steps: [two, 0], every: 4 }, stay: 5 })], 'Set chords')
    expect(clipOf().sourceId).toBe(onChord(0, variant))
    expect(arrangement.strokes[0].stay).toBe(5)
    // Held on one chord it has no pass to stay on: the word goes with the edit.
    arrangement.commit([laid({ id: 'a', variant, chords: { steps: [two], every: 1 }, stay: 5 })], 'Set chords')
    expect('stay' in paintOf(clipOf())).toBe(false)
    expect('stay' in arrangement.strokes[0]).toBe(false)
    expect(arrangement.strokes[0]).toEqual(laid({ id: 'a', variant, chords: { steps: [two], every: 1 } }))
    // And a stroke left to chance alone, once it is asked to sound on every pass.
    const take = painted([stroke({ id: 'r', chance: 0.25, stay: 0 })])
    take.commit([stroke({ id: 'r', chance: 1, stay: 0 })], 'Chance')
    expect(take.strokes).toEqual([stroke({ id: 'r' })])
    expect(Object.keys(paintOf(track(take.score, 7).clips[0])).sort()).toEqual(['row', 'rows', 'z'])
    // A stroke that never moved takes no stay at all.
    const still = painted([stroke({ id: 'r', stay: 3 }), laid({ id: 'a', stay: 3 })])
    expect(still.strokes).toEqual([laid({ id: 'a' }), stroke({ id: 'r' })])
    expect(still.serialize()).not.toContain('"stay"')
  })

  it('is saved as the stroke that moves and one word more, and comes back through a save exactly as it was', () => {
    const strokes = [
      laid({ id: 'a', chords, stay: 5 }),
      laid({ id: 'b', startSec: 8, variant, chords, chance: 0.5, stay: 9 }),
      laid({ id: 'c', startSec: 16, chance: 0.75, stay: 0 }),
      laid({ id: 'd', startSec: 24, chords }),
      stroke({ id: 'r', chance: 0.25, stay: 0 }),
    ]
    const arrangement = painted(strokes)
    expect(arrangement.strokes).toEqual(strokes)
    const text = arrangement.serialize()
    const saved = parseScore(text)
    // Every clip on its sound, with its chance, no turns, and no source for a chord.
    expect(saved.sources.map((source) => source.id).sort()).toEqual(['7', String(bank.id)].sort())
    expect(text).not.toContain('"turns"')
    expect(track(saved, bank.id).clips.map((clip) => [clip.id, clip.sourceId, clip.chance, paintOf(clip).variant, paintOf(clip).chords, paintOf(clip).stay])).toEqual([
      ['a', String(bank.id), undefined, undefined, chords, 5],
      ['b', String(bank.id), 0.5, String(variant), chords, 9],
      ['c', String(bank.id), 0.75, undefined, undefined, 0],
      ['d', String(bank.id), undefined, undefined, chords, undefined],
    ])
    expect(track(saved, 7).clips.map((clip) => [clip.sourceId, clip.chance, paintOf(clip).stay])).toEqual([['7', 0.25, 0]])
    // The chance is the clip's in a saved piece, never the paint's.
    for (const each of [...track(saved, bank.id).clips, ...track(saved, 7).clips]) expect('chance' in paintOf(each)).toBe(false)
    const restored = new Arrangement(parseScore(text))
    expect(restored.strokes).toEqual(strokes)
    expect(restored.score).toEqual(arrangement.score)
    expect(restored.serialize()).toBe(text)
    // And put in place of another piece, as a saved session opened is.
    const opened = painted([laid({ id: 'z' })])
    opened.replace(parseScore(text))
    expect(opened.strokes).toEqual(strokes)
    expect(opened.serialize()).toBe(text)
    // A piece saved as the document holds it opens the same, and is saved the same.
    const held = new Arrangement(parseScore(serializeScore(arrangement.score)))
    expect(held.strokes).toEqual(strokes)
    expect(held.score).toEqual(arrangement.score)
    expect(held.serialize()).toBe(text)
  })

  it('is the stroke as it moves to a build from before there was Stay', () => {
    const kept = [
      laid({ id: 'a', chords, stay: 5 }),
      laid({ id: 'b', startSec: 8, variant, chords, chance: 0.5, stay: 9 }),
      laid({ id: 'c', startSec: 16, chance: 0.75, stay: 0 }),
      stroke({ id: 'r', chance: 0.25, stay: 0 }),
    ]
    const free = kept.map(({ stay: _stay, ...each }) => each)
    const saved = parseScore(painted(kept).serialize())
    // Such a build reads a stroke by the words it knows: without the one it does not, the piece is the one saved with no Stay.
    const plain = parseScore(painted(free).serialize())
    const without = (score: Score, sampleId: number) =>
      track(score, sampleId).clips.map((clip) => {
        const { stay: _, ...paint } = paintOf(clip)
        return { ...clip, meta: { ...clip.meta, paint } }
      })
    expect(without(saved, bank.id)).toEqual(track(plain, bank.id).clips)
    expect(without(saved, 7)).toEqual(track(plain, 7).clips)
    expect(saved.sources).toEqual(plain.sources)
    // And the piece it saves again has lost nothing but the word it never read: the strokes move, with their chance.
    expect(new Arrangement(plain).strokes).toEqual(free)
  })

  it('reads a pass it cannot keep as none, and leaves the stroke as it moves', () => {
    const saved = JSON.parse(painted([laid({ id: 'a', chords, chance: 0.5, stay: 5 })]).serialize())
    const clip = track(saved, bank.id).clips[0]
    for (const odd of [null, -1, 1.5, '5', [], {}]) {
      ;(clip.meta?.paint as JsonObject).stay = odd as never
      const opened = new Arrangement(parseScore(saved))
      expect(opened.strokes, JSON.stringify(odd)).toEqual([laid({ id: 'a', chords, chance: 0.5 })])
      const read = track(opened.score, bank.id).clips[0]
      expect(read.turns?.sourceIds).toHaveLength(3)
      expect(read.chance).toBe(0.5)
    }
    // A pass far past the round is on the chord that pass is on.
    ;(clip.meta?.paint as JsonObject).stay = 4 + 12 * 50
    const far = new Arrangement(parseScore(saved))
    expect(track(far.score, bank.id).clips[0].sourceId).toBe(onChord(one))
    expect(far.strokes[0].chance).toBe(0.5)
  })

  it('leaves a piece with none exactly as it was saved before there was Stay', () => {
    const arrangement = painted([
      laid({ id: 'a', chords }),
      laid({ id: 'b', startSec: 8, variant, chance: 0.5 }),
      laid({ id: 'c', startSec: 16 }),
      stroke({ id: 'r', chance: 0.25 }),
    ])
    const saved = arrangement.serialize()
    expect(saved).not.toContain('"stay"')
    // A chance is the clip's own word, as it was: no paint says one.
    for (const each of [...track(parseScore(saved), bank.id).clips, ...track(parseScore(saved), 7).clips]) expect('chance' in paintOf(each)).toBe(false)
    expect(track(parseScore(saved), bank.id).clips[1].chance).toBe(0.5)
    expect(arrangement.strokes.every((each) => !('stay' in each))).toBe(true)
    // Read and written again it is the same text.
    expect(new Arrangement(parseScore(saved)).serialize()).toBe(saved)
  })
})

describe('how the piece is read, and its time signature', () => {
  afterEach(() => {
    // The signature first: the bars are counted in bars of it.
    setFieldTime('time', DEFAULT_SIGNATURE)
    setFieldGrid(defaultGrid())
    setFieldTempo(DEFAULT_BPM)
    setFieldBars(DEFAULT_BARS)
  })

  const THREE_FOUR: TimeSignature = { beats: 3, unit: 4 }

  /** A stroke per start time, each 4 s of one sound. */
  function painted(...starts: number[]): Arrangement {
    const arrangement = new Arrangement()
    arrangement.commit(
      starts.map((startSec, index) => stroke({ id: `s${index}`, startSec })),
      'Paint',
    )
    return arrangement
  }
  const spans = (arrangement: Arrangement) =>
    arrangement.strokes.map((kept) => [kept.startSec, kept.durationSec])
  /** Everything of the piece that sounds, and how long it is. */
  const sounding = (arrangement: Arrangement) => ({
    bpm: arrangement.bpm,
    bars: arrangement.bars,
    loop: arrangement.score.transport.loop,
    fieldSec: LOOP_LENGTH_SEC,
    strokes: arrangement.strokes,
    markers: arrangement.snapshot.markers,
    tracks: arrangement.score.tracks,
    lanes: arrangement.score.lanes,
  })

  it('is by time and in four four until it is told otherwise, and is saved with no word of either', () => {
    const arrangement = new Arrangement()
    expect(arrangement.time).toEqual({ by: 'time', signature: { beats: 4, unit: 4 } })
    expect(arrangement.snapshot.time).toBe(arrangement.time)
    expect(TIME_BASE).toBe('time')
    expect(BEATS_PER_BAR).toBe(4)
    // An ordinary edit or two later it still says nothing of how it is read.
    arrangement.commit([stroke()], 'Paint')
    arrangement.setBars(24)
    arrangement.setTempo(96)
    expect(arrangement.score.meta).not.toHaveProperty('time')
    expect(parseScore(arrangement.serialize()).meta).not.toHaveProperty('time')
    expect(arrangement.serialize()).not.toContain('"time"')
  })

  it('read by tempo and then by time again, is saved exactly as it was before', () => {
    const arrangement = painted(3, 14)
    arrangement.setMarkers([{ id: 'm1', sec: 4, name: 'In' }], 'Set marker')
    const saved = arrangement.serialize()

    arrangement.setTimeBase('bpm')
    expect(arrangement.score.meta?.time).toEqual({ by: 'bpm' })
    expect(arrangement.serialize()).not.toBe(saved)
    expect(parseScore(arrangement.serialize()).meta?.time).toEqual({ by: 'bpm' })

    arrangement.setTimeBase('time')
    expect(arrangement.score.meta).not.toHaveProperty('time')
    expect(arrangement.serialize()).toBe(saved)
  })

  it('is saved exactly as it was when the change is undone, of the reading and of the signature', () => {
    const arrangement = painted(3, 14)
    arrangement.setMarkers([{ id: 'm1', sec: 4, name: 'In' }], 'Set marker')
    const saved = arrangement.serialize()

    arrangement.setTimeBase('bpm')
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.serialize()).toBe(saved)

    arrangement.setSignature(THREE_FOUR, 'bpm')
    expect(arrangement.serialize()).not.toBe(saved)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.serialize()).toBe(saved)
    expect(arrangement.score.meta).not.toHaveProperty('time')
    expect(arrangement.score.meta).not.toHaveProperty('length')
  })

  it('is read by tempo in one undo step that changes nothing that sounds', () => {
    const arrangement = painted(3, 14)
    arrangement.setMarkers([{ id: 'm1', sec: 4, name: 'In' }], 'Set marker')
    arrangement.setBars(24)
    arrangement.setTempo(60)
    const before = sounding(arrangement)
    expect(before).toMatchObject({ bpm: 60, bars: 24, fieldSec: 96 })
    const steps = arrangement.undoSteps.length

    expect(arrangement.setTimeBase('bpm')).toBe('bpm')
    expect(arrangement.time).toEqual({ by: 'bpm', signature: { beats: 4, unit: 4 } })
    expect(TIME_BASE).toBe('bpm')
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(arrangement.undoLabel).toBe('Read the piece in bars')
    // The tempo, the bars, the loop and every stroke, marker, clip and lane are what they were.
    expect(sounding(arrangement)).toEqual(before)
    expect(arrangement.score.meta?.length).toEqual({ bars: 24 })

    expect(arrangement.undo()).toBe(true)
    expect(arrangement.time.by).toBe('time')
    expect(TIME_BASE).toBe('time')
    expect(sounding(arrangement)).toEqual(before)
    expect(arrangement.redo()).toBe(true)
    expect(arrangement.time.by).toBe('bpm')
    expect(TIME_BASE).toBe('bpm')

    // And back by time, a step of its own.
    expect(arrangement.setTimeBase('time')).toBe('time')
    expect(arrangement.undoSteps).toHaveLength(steps + 2)
    expect(arrangement.undoLabel).toBe('Read the piece in seconds')
    expect(sounding(arrangement)).toEqual(before)
  })

  it('adds no step when it is told to be read the way it already is, or a way there is none of', () => {
    const arrangement = painted(3)
    const listener = vi.fn()
    arrangement.onChange(listener)
    const steps = arrangement.undoSteps.length
    expect(arrangement.setTimeBase('time')).toBe('time')
    expect(arrangement.setTimeBase('bars' as TimeBase)).toBe('time')
    expect(arrangement.undoSteps).toHaveLength(steps)
    expect(listener).not.toHaveBeenCalled()
    arrangement.setTimeBase('bpm')
    expect(arrangement.setTimeBase('bpm')).toBe('bpm')
    expect(arrangement.setTimeBase('bars' as TimeBase)).toBe('bpm')
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
  })

  it('keeps its sixteen bars in three four when nothing is painted: 24 seconds at 120, and one undo brings four four back', () => {
    const arrangement = new Arrangement()
    const steps = arrangement.undoSteps.length
    expect(arrangement.setSignature(THREE_FOUR)).toEqual({ beats: 3, unit: 4 })
    expect(arrangement.time).toEqual({ by: 'time', signature: { beats: 3, unit: 4 } })
    expect(arrangement.bars).toBe(16)
    expect(arrangement.snapshot.bars).toBe(16)
    expect(arrangement.score.transport.loop).toMatchObject({ lengthSec: 24 })
    // The field is read in the new bars at once.
    expect(SIGNATURE).toEqual({ beats: 3, unit: 4 })
    expect(BEATS_PER_BAR).toBe(3)
    expect(FIELD_BARS).toBe(16)
    expect(FIELD_BEATS).toBe(48)
    expect(LOOP_LENGTH_SEC).toBe(24)
    // Written so a build from before signatures comes to the same 24 s: twelve bars of four.
    expect(arrangement.score.meta?.length).toEqual({ bars: 12 })
    expect(arrangement.score.meta?.time).toEqual({ beats: 3, unit: 4 })
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(arrangement.undoLabel).toBe('Change time signature')

    expect(arrangement.undo()).toBe(true)
    expect(arrangement.time).toEqual({ by: 'time', signature: { beats: 4, unit: 4 } })
    expect(arrangement.bars).toBe(16)
    expect(arrangement.score.transport.loop).toMatchObject({ lengthSec: 32 })
    expect(BEATS_PER_BAR).toBe(4)
    expect(FIELD_BEATS).toBe(64)
    expect(LOOP_LENGTH_SEC).toBe(32)
    expect(arrangement.undoSteps).toHaveLength(steps)

    expect(arrangement.redo()).toBe(true)
    expect(arrangement.time.signature).toEqual({ beats: 3, unit: 4 })
    expect(arrangement.bars).toBe(16)
    expect(BEATS_PER_BAR).toBe(3)
    expect(LOOP_LENGTH_SEC).toBe(24)
  })

  it('keeps its count of bars where that cuts nothing off', () => {
    // The last stroke ends at 24 s, beat 48: just what sixteen bars of three hold.
    const arrangement = painted(3, 20)
    arrangement.setSignature(THREE_FOUR)
    expect(arrangement.bars).toBe(16)
    expect(LOOP_LENGTH_SEC).toBe(24)
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [20, 4],
    ])
    // Longer bars leave room to spare: sixteen of six beats are 48 s.
    arrangement.setSignature({ beats: 12, unit: 8 })
    expect(arrangement.bars).toBe(16)
    expect(LOOP_LENGTH_SEC).toBe(48)
    expect(arrangement.score.meta?.length).toEqual({ bars: 24 })
    // And back in four four it is the sixteen bars it started as.
    arrangement.setSignature({ beats: 4, unit: 4 })
    expect(arrangement.bars).toBe(16)
    expect(LOOP_LENGTH_SEC).toBe(32)
    expect(arrangement.score.meta?.length).toEqual({ bars: 16 })
    expect(arrangement.score.meta).not.toHaveProperty('time')
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [20, 4],
    ])
  })

  it('takes as many bars as hold what is painted, where its own count of them would end sooner', () => {
    // The last stroke ends at 30 s, beat 60: twenty bars of three, where sixteen hold only 48 beats.
    const arrangement = painted(3, 26)
    const steps = arrangement.undoSteps.length
    arrangement.setSignature(THREE_FOUR)
    expect(arrangement.bars).toBe(20)
    expect(FIELD_BARS).toBe(20)
    expect(LOOP_LENGTH_SEC).toBe(30)
    expect(arrangement.score.transport.loop).toMatchObject({ lengthSec: 30 })
    expect(arrangement.score.meta?.length).toEqual({ bars: 15 })
    // Every stroke stays where it is and as long as it is.
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [26, 4],
    ])
    // The signature and the length are the one step.
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.bars).toBe(16)
    expect(LOOP_LENGTH_SEC).toBe(32)
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [26, 4],
    ])
  })

  it('takes a bar more for a stroke that ends part of the way into one', () => {
    // Ends at 25 s, beat 50: sixteen bars of three and two beats, so seventeen.
    const arrangement = painted(21)
    arrangement.setSignature(THREE_FOUR)
    expect(arrangement.bars).toBe(17)
    expect(LOOP_LENGTH_SEC).toBe(25.5)
    expect(spans(arrangement)).toEqual([[21, 4]])
  })

  it('counts a marker as it counts a stroke', () => {
    const arrangement = new Arrangement()
    // At 28 s, beat 56: in the nineteenth bar of three.
    arrangement.setMarkers([{ id: 'm1', sec: 28, name: 'Late' }], 'Set marker')
    arrangement.setSignature(THREE_FOUR)
    expect(arrangement.bars).toBe(19)
    expect(LOOP_LENGTH_SEC).toBe(28.5)
    expect(arrangement.snapshot.markers).toEqual([{ id: 'm1', sec: 28, name: 'Late' }])
  })

  it('takes the signature and the reading in one undo step when it is handed both', () => {
    const arrangement = painted(3)
    const steps = arrangement.undoSteps.length
    expect(arrangement.setSignature(THREE_FOUR, 'bpm')).toEqual({ beats: 3, unit: 4 })
    expect(arrangement.time).toEqual({ by: 'bpm', signature: { beats: 3, unit: 4 } })
    expect(arrangement.score.meta?.time).toEqual({ by: 'bpm', beats: 3, unit: 4 })
    expect(TIME_BASE).toBe('bpm')
    expect(BEATS_PER_BAR).toBe(3)
    expect(arrangement.undoSteps).toHaveLength(steps + 1)

    expect(arrangement.undo()).toBe(true)
    expect(arrangement.time).toEqual({ by: 'time', signature: { beats: 4, unit: 4 } })
    expect(TIME_BASE).toBe('time')
    expect(BEATS_PER_BAR).toBe(4)
    expect(LOOP_LENGTH_SEC).toBe(32)
  })

  it('keeps how it is read when it is handed a signature alone', () => {
    const arrangement = new Arrangement()
    arrangement.setTimeBase('bpm')
    arrangement.setSignature({ beats: 6, unit: 8 })
    expect(arrangement.time).toEqual({ by: 'bpm', signature: { beats: 6, unit: 8 } })
    arrangement.setSignature({ beats: 5, unit: 4 }, 'time')
    expect(arrangement.time).toEqual({ by: 'time', signature: { beats: 5, unit: 4 } })
    expect(arrangement.score.meta?.time).toEqual({ beats: 5, unit: 4 })
  })

  it('only changes how it is read when it is handed the signature it has', () => {
    const arrangement = painted(3)
    arrangement.setSignature(THREE_FOUR)
    const before = sounding(arrangement)
    const steps = arrangement.undoSteps.length
    expect(arrangement.setSignature({ beats: 3, unit: 4 }, 'bpm')).toEqual({ beats: 3, unit: 4 })
    expect(arrangement.time).toEqual({ by: 'bpm', signature: { beats: 3, unit: 4 } })
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(arrangement.undoLabel).toBe('Read the piece in bars')
    expect(sounding(arrangement)).toEqual(before)
    // The signature and the reading it has: no step at all.
    arrangement.setSignature({ beats: 3, unit: 4 }, 'bpm')
    arrangement.setSignature({ beats: 3, unit: 4 })
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
  })

  it('changes nothing for a signature the field cannot be in, not even how it is read', () => {
    const arrangement = painted(3)
    const saved = arrangement.serialize()
    const steps = arrangement.undoSteps.length
    for (const signature of [
      { beats: 0, unit: 4 },
      { beats: 3, unit: 3 },
      { beats: 3.5, unit: 4 },
      { beats: 33, unit: 16 },
      { beats: 17, unit: 4 },
    ]) {
      expect(arrangement.setSignature(signature, 'bpm')).toEqual({ beats: 4, unit: 4 })
    }
    expect(arrangement.time).toEqual({ by: 'time', signature: { beats: 4, unit: 4 } })
    expect(arrangement.undoSteps).toHaveLength(steps)
    expect(arrangement.serialize()).toBe(saved)
    expect(BEATS_PER_BAR).toBe(4)
    expect(TIME_BASE).toBe('time')
  })

  it('is made longer and shorter in bars of its signature, up to the most of them it can hold', () => {
    const arrangement = painted(3, 14)
    arrangement.setSignature(THREE_FOUR)
    // Eight bars of three are 12 s: the stroke at 14 starts past the end.
    expect(arrangement.setBars(8)).toBe(8)
    expect(LOOP_LENGTH_SEC).toBe(12)
    expect(arrangement.score.meta?.length).toEqual({ bars: 6 })
    expect(spans(arrangement)).toEqual([[3, 4]])
    // 341 bars of three are 1023 beats: 511.5 s at 120.
    expect(arrangement.setBars(1000)).toBe(341)
    expect(arrangement.bars).toBe(341)
    expect(FIELD_BARS).toBe(341)
    expect(LOOP_LENGTH_SEC).toBe(511.5)
    expect(arrangement.score.meta?.length).toEqual({ bars: 255.75 })
    expect(arrangement.setBars(0)).toBe(1)
    expect(LOOP_LENGTH_SEC).toBe(1.5)
  })

  it('does not duplicate a piece in three four past the 341 bars it can hold', () => {
    const arrangement = painted(3)
    arrangement.setSignature(THREE_FOUR)
    arrangement.setBars(171)
    const steps = arrangement.undoSteps.length
    // Twice 171 is one bar too many.
    expect(arrangement.duplicateBars()).toBe(false)
    expect(arrangement.bars).toBe(171)
    expect(arrangement.undoSteps).toHaveLength(steps)

    arrangement.setBars(170)
    expect(arrangement.duplicateBars()).toBe(true)
    expect(arrangement.bars).toBe(340)
    expect(LOOP_LENGTH_SEC).toBe(510)
    // The copy stands one length of the piece later: 170 bars of three are 255 s.
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [258, 4],
    ])
    expect(arrangement.duplicateBars()).toBe(false)
  })

  it('duplicates a piece in four four that one in three four could not: its bars are counted, not the field’s before', () => {
    const arrangement = painted(3)
    arrangement.setBars(128)
    expect(arrangement.duplicateBars()).toBe(true)
    expect(arrangement.bars).toBe(256)
    expect(arrangement.duplicateBars()).toBe(false)
  })

  it('is cut only where it is already as long as a piece can be', () => {
    const arrangement = painted(3)
    arrangement.setBars(256)
    // The last four of its 512 seconds.
    arrangement.commit([...arrangement.strokes, stroke({ id: 'late', startSec: 508 })], 'Paint')
    const steps = arrangement.undoSteps.length
    // 256 bars of six beats would be 1536 beats; a piece holds 1024, so 170 bars: 510 s.
    arrangement.setSignature({ beats: 12, unit: 8 })
    expect(arrangement.bars).toBe(170)
    expect(LOOP_LENGTH_SEC).toBe(510)
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [508, 2],
    ])
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.bars).toBe(256)
    expect(spans(arrangement)).toEqual([
      [3, 4],
      [508, 4],
    ])
  })

  it('keeps its bars of three when the tempo changes, with every stroke on its beat', () => {
    const arrangement = painted(3)
    arrangement.setSignature(THREE_FOUR)
    arrangement.setTempo(60)
    expect(arrangement.bars).toBe(16)
    expect(arrangement.time.signature).toEqual({ beats: 3, unit: 4 })
    expect(LOOP_LENGTH_SEC).toBe(48)
    expect(arrangement.score.transport.loop).toMatchObject({ lengthSec: 48 })
    expect(arrangement.score.meta?.length).toEqual({ bars: 12 })
    // Beat 6 is at 6 s now.
    expect(spans(arrangement)).toEqual([[6, 4]])
  })

  it('hands the same snapshot entry back until how it is read or its signature changes', () => {
    const arrangement = new Arrangement()
    arrangement.setSignature(THREE_FOUR, 'bpm')
    const time = arrangement.snapshot.time
    expect(arrangement.time).toBe(time)
    arrangement.commit([stroke()], 'Paint')
    arrangement.setBars(8)
    arrangement.setTempo(96)
    arrangement.setMarkers([{ id: 'm1', sec: 2, name: '' }], 'Set marker')
    expect(arrangement.snapshot.time).toBe(time)
    arrangement.setTimeBase('time')
    expect(arrangement.snapshot.time).not.toBe(time)
    expect(arrangement.snapshot.time).toEqual({ by: 'time', signature: { beats: 3, unit: 4 } })
    // Back as it was, the entry is the one that came with the change.
    arrangement.undo()
    expect(arrangement.snapshot.time).toEqual(time)
  })

  it('gives a new snapshot when only how the piece is read changed', () => {
    const arrangement = new Arrangement()
    const before = arrangement.snapshot
    arrangement.setTimeBase('bpm')
    const after = arrangement.snapshot
    expect(after).not.toBe(before)
    expect(after.time).toEqual({ by: 'bpm', signature: { beats: 4, unit: 4 } })
    expect(after.strokes).toBe(before.strokes)
    expect(after.bars).toBe(before.bars)
    expect(after.bpm).toBe(before.bpm)
  })

  it('is saved with the piece and read back by whoever opens it', () => {
    const other = painted(3)
    other.setSignature(THREE_FOUR, 'bpm')
    other.setBars(20)
    const saved = parseScore(other.serialize())
    setFieldTime('time', DEFAULT_SIGNATURE)
    setFieldBars(DEFAULT_BARS)

    const reopened = new Arrangement(saved)
    expect(reopened.time).toEqual({ by: 'bpm', signature: { beats: 3, unit: 4 } })
    expect(reopened.bars).toBe(20)
    expect(TIME_BASE).toBe('bpm')
    expect(BEATS_PER_BAR).toBe(3)
    expect(FIELD_BARS).toBe(20)
    expect(LOOP_LENGTH_SEC).toBe(30)
    expect(spans(reopened)).toEqual([[3, 4]])
    // Opening it wrote nothing: it is saved as it was.
    expect(reopened.serialize()).toBe(other.serialize())

    // Another piece put in its place is read by time, in four four.
    reopened.replace()
    expect(reopened.time).toEqual({ by: 'time', signature: { beats: 4, unit: 4 } })
    expect(reopened.bars).toBe(16)
    expect(TIME_BASE).toBe('time')
    expect(BEATS_PER_BAR).toBe(4)
    expect(LOOP_LENGTH_SEC).toBe(32)
    expect(reopened.score.transport.loop).toMatchObject({ lengthSec: 32 })
  })

  it('tells whoever listens after the field already has the new bars', () => {
    const arrangement = painted(3)
    const seen: [number, number][] = []
    arrangement.onChange(() => seen.push([BEATS_PER_BAR, LOOP_LENGTH_SEC]))
    arrangement.setSignature(THREE_FOUR)
    arrangement.undo()
    expect(seen.length).toBeGreaterThan(0)
    expect(seen[0]).toEqual([3, 24])
    expect(seen[seen.length - 1]).toEqual([4, 32])
  })

  it('takes a bar more for a marker that would stand on the new end, where a marker never stands', () => {
    const arrangement = new Arrangement()
    arrangement.setMarkers([{ id: 'm1', sec: 24, name: 'Out' }], 'Set marker')
    arrangement.setSignature(THREE_FOUR)
    // Sixteen bars of three end at 24 s, on the marker: seventeen have it inside them.
    expect(arrangement.bars).toBe(17)
    expect(LOOP_LENGTH_SEC).toBe(25.5)
    expect(arrangement.snapshot.markers).toEqual([{ id: 'm1', sec: 24, name: 'Out' }])
    // Saved and opened again it is on the same beat.
    const saved = parseScore(arrangement.serialize())
    expect(new Arrangement(saved).snapshot.markers).toEqual([{ id: 'm1', sec: 24, name: 'Out' }])

    arrangement.undo()
    expect(arrangement.bars).toBe(16)
    expect(arrangement.time.signature).toEqual({ beats: 4, unit: 4 })
    expect(arrangement.snapshot.markers).toEqual([{ id: 'm1', sec: 24, name: 'Out' }])
  })

  it('keeps its bars for a marker that is inside them, and takes as many as hold one further on', () => {
    const inside = new Arrangement()
    inside.setMarkers([{ id: 'm1', sec: 23.5, name: '' }], 'Set marker')
    inside.setSignature(THREE_FOUR)
    expect(inside.bars).toBe(16)

    setFieldTime('time', DEFAULT_SIGNATURE)
    setFieldBars(DEFAULT_BARS)
    const further = new Arrangement()
    further.setMarkers([{ id: 'm1', sec: 30, name: '' }], 'Set marker')
    further.setSignature(THREE_FOUR)
    // Beat 60 is the first of bar 21.
    expect(further.bars).toBe(21)
    expect(LOOP_LENGTH_SEC).toBe(31.5)
  })

  it('takes no bars for the part of a stroke that hangs over the end as the piece stands', () => {
    // A stroke of two seconds from 30 s; at twice the tempo it starts at 15 s of 16 and keeps its length.
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ id: 's0', startSec: 30, durationSec: 2 })], 'Paint')
    arrangement.setTempo(240)
    expect(spans(arrangement)).toEqual([[15, 2]])
    expect(LOOP_LENGTH_SEC).toBe(16)
    // Eight eighths are a bar as long as four quarters: nothing about the length changes.
    arrangement.setSignature({ beats: 8, unit: 8 })
    expect(arrangement.bars).toBe(16)
    expect(LOOP_LENGTH_SEC).toBe(16)
    // Two four: twice the bars hold what is painted up to the end, and none are added for what hangs over it.
    arrangement.setSignature({ beats: 2, unit: 4 })
    expect(arrangement.bars).toBe(32)
    expect(LOOP_LENGTH_SEC).toBe(16)
    // The stroke is whole through all of it, the part past the end too: back at the tempo it was laid at it is as it was.
    expect(spans(arrangement)).toEqual([[15, 2]])
    arrangement.setTempo(120)
    expect(spans(arrangement)).toEqual([[30, 2]])
  })
})

describe('the tuning the keys play in', () => {
  it('is Equal until it is told otherwise, and a piece in Equal is saved as it always was', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint')
    arrangement.setKey({ root: 2, scale: 'minor' })
    const saved = arrangement.serialize()
    expect(arrangement.snapshot.tuning).toBe('equal')
    expect(saved).not.toContain('"tuning"')

    // Opened and saved again, it is the same file.
    const opened = new Arrangement(parseScore(saved))
    expect(opened.snapshot.tuning).toBe('equal')
    expect(opened.serialize()).toBe(saved)

    arrangement.setTuning('just')
    expect(arrangement.score.meta?.tuning).toEqual({ name: 'just' })
    expect(new Arrangement(parseScore(arrangement.serialize())).snapshot.tuning).toBe('just')
    arrangement.setTuning('equal')
    expect(arrangement.score.meta).not.toHaveProperty('tuning')
    expect(arrangement.serialize()).toBe(saved)
  })

  it('reads a tuning it does not know as Equal', () => {
    const arrangement = new Arrangement()
    const saved = JSON.parse(arrangement.serialize())
    saved.meta.tuning = { name: 'nineteen-equal' }
    expect(new Arrangement(parseScore(JSON.stringify(saved))).snapshot.tuning).toBe('equal')
  })

  it('leaves the scale where it is for a tuning that fixes all twelve keys', () => {
    const arrangement = new Arrangement()
    arrangement.setKey({ root: 9, scale: 'dorian' })
    arrangement.setTuning('just')
    expect(arrangement.snapshot.key).toEqual({ root: 9, scale: 'dorian' })
  })

  it('puts the key in the scale a gamelan tuning is laid on, in the one step an undo takes back', () => {
    const arrangement = new Arrangement()
    arrangement.setKey({ root: 0, scale: 'minor' })
    arrangement.setTuning('slendro')
    expect(arrangement.snapshot.key).toEqual({ root: 0, scale: 'major-pentatonic' })
    expect(arrangement.snapshot.tuning).toBe('slendro')

    expect(arrangement.undo()).toBe(true)
    expect(arrangement.snapshot.key).toEqual({ root: 0, scale: 'minor' })
    expect(arrangement.snapshot.tuning).toBe('equal')
  })

  it('names the scale each maqam and gamelan tuning sets', () => {
    const arrangement = new Arrangement()
    arrangement.setKey({ root: 2, scale: 'lydian' })
    arrangement.setTuning('pelog')
    expect(arrangement.snapshot.key).toEqual({ root: 2, scale: 'minor' })
    arrangement.setTuning('rast')
    expect(arrangement.snapshot.key).toEqual({ root: 2, scale: 'major' })
    arrangement.setTuning('bayati')
    expect(arrangement.snapshot.key).toEqual({ root: 2, scale: 'minor' })
  })

  it('is set on a root of its own, in one step, and on the key\'s again', () => {
    const arrangement = new Arrangement()
    arrangement.setKey({ root: 9, scale: 'dorian' })
    arrangement.setTuning('rast')
    arrangement.setKey({ root: 9, scale: 'dorian' })
    arrangement.setTuning('rast', undefined, 2)
    expect(arrangement.score.meta?.tuning).toEqual({ name: 'rast', root: 2 })
    // A root alone is no pick of the tuning: the scale is where it was put since.
    expect(arrangement.snapshot).toMatchObject({ tuningRoot: 2, key: { root: 9, scale: 'dorian' } })
    // Another tuning stays on that root.
    arrangement.setTuning('just')
    expect(arrangement.score.meta?.tuning).toEqual({ name: 'just', root: 2 })
    arrangement.setTuning('just', undefined, null)
    expect(arrangement.score.meta?.tuning).toEqual({ name: 'just' })
    arrangement.undo()
    expect(arrangement.snapshot.tuningRoot).toBe(2)
    // Equal has no root.
    arrangement.setTuning('equal', undefined, 4)
    expect(arrangement.score.meta).not.toHaveProperty('tuning')
  })

  it('has tunings of their own beside it, each set and taken back in one step', () => {
    const arrangement = new Arrangement()
    arrangement.setKey({ root: 0, scale: 'minor' })
    const saved = arrangement.serialize()
    expect(arrangement.snapshot.ownTunings).toEqual({})
    arrangement.setOwnTuning(KEYS_TUNED, { tuning: 'slendro' })
    // The key stays where it is: it is the piece's, and this is not.
    expect(arrangement.snapshot).toMatchObject({ tuning: 'equal', key: { root: 0, scale: 'minor' } })
    arrangement.setOwnTuning(soundTuned(7), { tuning: 'equal', root: 3 })
    expect(arrangement.score.meta?.tunings).toEqual({ synth: { name: 'slendro' }, 'brush-7': { name: 'equal', root: 3 } })
    const opened = new Arrangement(parseScore(arrangement.serialize()))
    expect(opened.snapshot.ownTunings).toEqual({ synth: { tuning: 'slendro' }, 'brush-7': { tuning: 'equal', root: 3 } })
    arrangement.undo()
    expect(arrangement.snapshot.ownTunings).toEqual({ synth: { tuning: 'slendro' } })
    // The same again is no step.
    arrangement.setOwnTuning(KEYS_TUNED, { tuning: 'slendro' })
    arrangement.setOwnTuning(KEYS_TUNED, null)
    expect(arrangement.serialize()).toBe(saved)
  })

  it('leaves alone an own tuning that a later build wrote and this one does not know', () => {
    const arrangement = new Arrangement()
    const saved = JSON.parse(arrangement.serialize())
    saved.meta.tunings = { synth: { name: 'nineteen-equal', root: 4 }, 'brush-7': { name: 'just' } }
    const opened = new Arrangement(parseScore(JSON.stringify(saved)))
    expect(opened.snapshot.ownTunings).toEqual({ 'brush-7': { tuning: 'just' } })
    opened.setOwnTuning(soundTuned(7), null)
    expect(opened.score.meta?.tunings).toEqual({ synth: { name: 'nineteen-equal', root: 4 } })
  })

  it('keeps its tuning when another scale is picked under it', () => {
    const arrangement = new Arrangement()
    arrangement.setTuning('pelog')
    arrangement.setKey({ root: 0, scale: 'dorian' })
    expect(arrangement.snapshot.tuning).toBe('pelog')
  })
})
