import { afterEach, describe, expect, it, vi } from 'vitest'

import type { Score } from '@kieranklaassen/live-mix'
import { WAYS } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES, NO_VARY, variantOf, variantOnChord, variantUrl } from '@/audio/factory-sounds'
import { factoryShift } from '@/audio/generated-sounds'
import { LOOP_LENGTH_SEC, type LiveEngine } from '@/audio/live-engine'
import { soundingPasses } from '@/audio/passes'
import { DEFAULT_BPM, MAX_LOOP_LENGTH_SEC, setFieldTempo } from '@/audio/tempo'
import { DEFAULT_VIBE_AMOUNT, VIBES } from '@/audio/vibes'
import { Arrangement } from '@/pages/live/arrangement'
import { strokePlace } from '@/pages/live/paint-depth'
import { MAX_CHORD_SOUNDS, chordChoices, chordNameOf, chordStepWords, strokeAudioIds, withChords } from '@/pages/live/stroke-chords'
import { marksOnPass } from '@/pages/live/stroke-pass-marks'
import { stayOf, withStay } from '@/pages/live/stroke-passes'
import {
  MAX_WAY_PASSES,
  WAY_HOLD_CHOICES,
  WAY_ORDERS,
  strokesGivenWay,
  wayPassWord,
  wayPassesInUse,
  wayPlaces,
  wayRecounted,
  waysOffered,
  type StrokeWay,
} from '@/pages/live/stroke-ways'
import { MIN_CLIP_SEC } from '@/pages/live/timeline-clips'
import {
  DEFAULT_STROKE_ROWS,
  MAX_STROKE_ROWS,
  ROOM_ROWS,
  SNAP_SEC,
  type SampleRegion,
} from '@/pages/live/timeline-model'

import { runTool } from '../run'
import { AGENT_TOOLS } from '.'
import { createTestHost, type TestHost, type TestHostOptions } from '../testing'
import { AUDIO_OFF, NOTHING_SOUNDS } from './shared'

// The chords the library stops offering in a test while it still plays them: what a change to how it names the
// chord a sound is on leaves a stroke saved before it. Empty outside the tests that say so.
const dropped = vi.hoisted(() => new Set<number>())
vi.mock('@kieranklaassen/live-mix/dsp', async (original) => {
  const actual = await original<typeof import('@kieranklaassen/live-mix/dsp')>()
  return {
    ...actual,
    chordMoves: (sound: Parameters<typeof actual.chordMoves>[0]) => actual.chordMoves(sound).filter((step) => !dropped.has(step)),
  }
})
afterEach(() => dropped.clear())

type Row = Record<string, any>

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function refusal(host: TestHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused`)
  return outcome.error
}

/**
 * A page with the factory sounds as list_sounds gives them: `long` outlasts
 * every stroke these tests paint with it, `short` is a few seconds.
 */
async function setup(options: TestHostOptions = {}) {
  const host = createTestHost(options)
  const { sounds } = await call(host, 'list_sounds', { source: 'factory' })
  const long = (sounds as Row[]).find((sound) => sound.durationSec >= 16)
  const short = (sounds as Row[]).find((sound) => sound.durationSec <= 4)
  const other = (sounds as Row[]).find((sound) => sound.durationSec >= 16 && sound !== long)
  if (!long || !short || !other) throw new Error('the factory bank has no sound of the lengths these tests paint with')
  return { host, long, short, other }
}

async function paint(host: TestHost, strokes: Row[], extra: Row = {}): Promise<Row[]> {
  return (await call(host, 'add_strokes', { strokes, ...extra })).painted
}

/** The stroke as the arrangement holds it. */
function stored(host: TestHost, strokeId: string) {
  const found = host.arrangement.snapshot.strokes.find((stroke) => stroke.id === strokeId)
  if (!found) throw new Error(`no stroke ${strokeId} in the arrangement`)
  return found
}

function storedIds(host: TestHost): string[] {
  return host.arrangement.snapshot.strokes.map((stroke) => stroke.id).sort()
}

async function update(host: TestHost, strokeId: string, fields: Row, extra: Row = {}): Promise<Row> {
  const { strokes } = await call(host, 'update_strokes', { updates: [{ strokeId, ...fields }], ...extra })
  return strokes[0]
}

// A test that changes the field's tempo leaves it as it found it.
afterEach(() => {
  setFieldTempo(DEFAULT_BPM)
})

describe('add_strokes', () => {
  it('paints one pass of a sound from list_sounds where it was asked', async () => {
    const { host, long } = await setup()
    const result = await call(host, 'add_strokes', { strokes: [{ soundId: long.soundId, startSec: 4 }] })
    expect(result.total).toBe(1)
    expect(result.painted).toHaveLength(1)
    const [stroke] = result.painted
    expect(stroke).toEqual({
      strokeId: stroke.strokeId,
      soundId: long.soundId,
      name: long.name,
      startSec: 4,
      durationSec: long.durationSec,
      endSec: 4 + long.durationSec,
      row: 0,
      rows: DEFAULT_STROKE_ROWS,
      // A factory sound with no chords plays the same every pass: the one pip the field draws on it.
      differentPasses: { count: 1 },
    })
    expect(stored(host, stroke.strokeId)).toMatchObject({
      sampleId: long.soundId,
      name: long.name,
      startSec: 4,
      durationSec: long.durationSec,
      offsetSec: 0,
      muted: false,
      reversed: false,
      automation: [],
    })
  })

  it('gives the sound its mixer row with the first stroke', async () => {
    const { host, long } = await setup()
    expect(host.arrangement.snapshot.sounds).toEqual([])
    await paint(host, [{ soundId: long.soundId, startSec: 0 }])
    await paint(host, [{ soundId: long.soundId, startSec: 16 }])
    expect(host.arrangement.snapshot.sounds).toHaveLength(1)
    expect(host.arrangement.snapshot.sounds[0]).toMatchObject({ sampleId: long.soundId, name: long.name, strokes: 2 })
  })

  it('snaps the start and the length to the grid', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 1.2, durationSec: 2.8 }])
    expect(stroke).toMatchObject({ startSec: 1, durationSec: 3, endSec: 4 })
    expect(stored(host, stroke.strokeId)).toMatchObject({ startSec: 1, durationSec: 3 })
  })

  it('never snaps a length to nothing: one grid step is the least', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 2, durationSec: 0.1 }])
    expect(stroke.durationSec).toBe(SNAP_SEC)
  })

  it('leaves the start and the length where they were put with snap off', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 1.23, durationSec: 0.77 }], { snap: false })
    expect(stroke).toMatchObject({ startSec: 1.23, durationSec: 0.77, endSec: 2 })
    expect(stored(host, stroke.strokeId)).toMatchObject({ startSec: 1.23, durationSec: 0.77 })
  })

  it('repeats the sound in a stroke longer than it, and says so', async () => {
    const { host, short } = await setup()
    const [stroke] = await paint(host, [{ soundId: short.soundId, startSec: 0, durationSec: short.durationSec * 3 }])
    expect(stroke).toMatchObject({ durationSec: short.durationSec * 3, repeats: true })
    const [once] = await paint(host, [{ soundId: short.soundId, startSec: 16 }])
    expect(once.durationSec).toBe(short.durationSec)
    expect(once.repeats).toBeUndefined()
  })

  it('ends a stroke of a sound that keeps time and ends with the sound, however long it was asked for', async () => {
    const { host } = await setup()
    const banked = (number: number) => FACTORY_SAMPLES.find((sample) => sample.sound.number === number)!
    // A fill of one bar, a rise of eight, and a groove of two bars that comes round.
    const [fill, rise, groove] = [437, 474, 401].map(banked)
    const [filled, risen, round] = await paint(host, [
      { soundId: fill.id, startSec: 0, durationSec: 16 },
      { soundId: rise.id, startSec: 0, durationSec: 32 },
      { soundId: groove.id, startSec: 0, durationSec: 16 },
    ])
    // The fill and the rise come back as long as their sounds and say nothing of repeating; the groove goes round four times.
    expect(filled).toMatchObject({ startSec: 0, durationSec: 2, endSec: 2 })
    expect(risen).toMatchObject({ startSec: 0, durationSec: 16, endSec: 16 })
    expect(filled.repeats ?? risen.repeats).toBeUndefined()
    expect(round).toMatchObject({ durationSec: 16, repeats: true })
    expect(stored(host, filled.strokeId)).toMatchObject({ durationSec: 2, sourceDurationSec: 2 })
    // Made longer afterwards, it ends where the sound does; made shorter, it is cut as any stroke is.
    const longer = await update(host, filled.strokeId, { durationSec: 8 })
    expect(longer.durationSec).toBe(2)
    expect(longer.repeats).toBeUndefined()
    expect(stored(host, filled.strokeId).durationSec).toBe(2)
    expect((await update(host, filled.strokeId, { durationSec: 1 })).durationSec).toBe(1)
    // Entered half a second in, what is left of the sound is a second and a half.
    const [late] = await paint(host, [{ soundId: fill.id, startSec: 8, offsetSec: 0.5, durationSec: 6 }])
    expect(late).toMatchObject({ startSec: 8, durationSec: 1.5 })
    expect(late.repeats).toBeUndefined()
  })

  it('puts a stroke on the row it names, at the brush size it names', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0, row: 7, rows: 3 }])
    expect(stroke).toMatchObject({ row: 7, rows: 3 })
    expect(stored(host, stroke.strokeId)).toMatchObject({ row: 7, rows: 3 })
  })

  it('finds the first free row for a stroke left without one', async () => {
    const { host, long } = await setup()
    const [first] = await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 8 }])
    const [under] = await paint(host, [{ soundId: long.soundId, startSec: 4, durationSec: 8, rows: 3 }])
    const [beside] = await paint(host, [{ soundId: long.soundId, startSec: 12, durationSec: 4 }])
    const [later] = await paint(host, [{ soundId: long.soundId, startSec: 20, durationSec: 4 }])
    expect(first.row).toBe(0)
    // It overlaps the first in time, so it goes under it.
    expect(under.row).toBe(DEFAULT_STROKE_ROWS)
    // The first has ended by now; the second has not.
    expect(beside.row).toBe(0)
    expect(later.row).toBe(0)
  })

  it('keeps the strokes of one call off each other too', async () => {
    const { host, long, other } = await setup()
    const painted = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 8 },
      { soundId: other.soundId, startSec: 0, durationSec: 8 },
      { soundId: long.soundId, startSec: 2, durationSec: 2, rows: 1 },
    ])
    expect(painted.map((stroke) => stroke.row)).toEqual([0, 2, 4])
  })

  it('answers with the strokes in the order they were asked for', async () => {
    const { host, long, other } = await setup()
    const painted = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 2 },
      { soundId: other.soundId, startSec: 4, durationSec: 2 },
      { soundId: long.soundId, startSec: 8, durationSec: 2 },
      { soundId: other.soundId, startSec: 12, durationSec: 2 },
    ])
    expect(painted.map((stroke) => [stroke.soundId, stroke.startSec])).toEqual([
      [long.soundId, 0],
      [other.soundId, 4],
      [long.soundId, 8],
      [other.soundId, 12],
    ])
  })

  it('keeps a stroke on the field when its row is past the last one', async () => {
    const { host, long } = await setup()
    const painted = await paint(host, [
      { soundId: long.soundId, startSec: 0, row: 99, rows: 4 },
      { soundId: long.soundId, startSec: 0, row: ROOM_ROWS - 1, rows: 1 },
      { soundId: long.soundId, startSec: 0, row: ROOM_ROWS - 1 },
    ])
    expect(painted.map((stroke) => stroke.row)).toEqual([ROOM_ROWS - 4, ROOM_ROWS - 1, ROOM_ROWS - 2])
    for (const stroke of painted) expect(stroke.row + stroke.rows).toBeLessThanOrEqual(ROOM_ROWS)
  })

  it('refuses a brush size outside 1 to the largest, and a row above the top', async () => {
    const { host, long } = await setup()
    for (const fields of [{ rows: 0 }, { rows: MAX_STROKE_ROWS + 1 }, { rows: 1.5 }, { row: -1 }]) {
      expect(await refusal(host, 'add_strokes', { strokes: [{ soundId: long.soundId, startSec: 0, ...fields }] })).toContain(
        'do not fit add_strokes',
      )
    }
    expect(host.arrangement.snapshot.strokes).toEqual([])
  })

  it('cuts a stroke that runs past the end of the loop', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: LOOP_LENGTH_SEC - 2 }])
    expect(stroke).toMatchObject({ startSec: LOOP_LENGTH_SEC - 2, durationSec: 2, endSec: LOOP_LENGTH_SEC })
    const [asked] = await paint(host, [{ soundId: long.soundId, startSec: LOOP_LENGTH_SEC - 4, durationSec: 10 }])
    expect(asked).toMatchObject({ startSec: LOOP_LENGTH_SEC - 4, durationSec: 4, endSec: LOOP_LENGTH_SEC })
    expect(stored(host, asked.strokeId).durationSec).toBe(4)
  })

  it('pulls a stroke that starts at the very end back to the last grid step', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: LOOP_LENGTH_SEC }])
    expect(stroke).toMatchObject({
      startSec: LOOP_LENGTH_SEC - SNAP_SEC,
      durationSec: SNAP_SEC,
      endSec: LOOP_LENGTH_SEC,
    })
  })

  it('leaves a short stroke near the end of the loop where it was put with snap off', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 31.9, durationSec: MIN_CLIP_SEC }], {
      snap: false,
    })
    expect(stroke).toMatchObject({ startSec: 31.9, durationSec: MIN_CLIP_SEC })
    const [cut] = await paint(host, [{ soundId: long.soundId, startSec: 31.8, durationSec: 5 }], { snap: false })
    expect(cut.startSec).toBe(31.8)
    expect(cut.endSec).toBe(LOOP_LENGTH_SEC)
    expect(stored(host, cut.strokeId).durationSec).toBeCloseTo(0.2, 9)
  })

  it('refuses a start or a length off the timeline', async () => {
    const { host, long } = await setup()
    for (const fields of [
      { startSec: -1 },
      { startSec: 0, durationSec: 0 },
      // Past the longest the loop ever is, at the slowest tempo.
      { startSec: MAX_LOOP_LENGTH_SEC + 1 },
    ]) {
      expect(await refusal(host, 'add_strokes', { strokes: [{ soundId: long.soundId, ...fields }] })).toContain(
        'do not fit add_strokes',
      )
    }
    // Past the loop as long as it is at this tempo: the tool says how long that is.
    for (const fields of [{ startSec: LOOP_LENGTH_SEC + 1 }, { startSec: 0, durationSec: LOOP_LENGTH_SEC + 1 }]) {
      expect(await refusal(host, 'add_strokes', { strokes: [{ soundId: long.soundId, ...fields }] })).toContain(
        'past the end of the loop, which is 32 seconds at 120 bpm',
      )
    }
    expect(host.arrangement.snapshot.strokes).toEqual([])
  })

  it('takes a start that only fits the loop at the tempo the field has', async () => {
    const { host, long } = await setup()
    host.setTempo(60)
    const [late] = await paint(host, [{ soundId: long.soundId, startSec: 40, durationSec: 2 }])
    expect(late.startSec).toBe(40)
    expect(await refusal(host, 'add_strokes', { strokes: [{ soundId: long.soundId, startSec: 65 }] })).toContain(
      'past the end of the loop, which is 64 seconds at 60 bpm',
    )
  })

  it('paints a stroke with its fades, mute and level line already set', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [
      {
        soundId: long.soundId,
        startSec: 0,
        durationSec: 8,
        offsetSec: 2,
        fadeInSec: 1,
        fadeOutSec: 2.5,
        muted: true,
        automation: [
          [0, 0],
          [0.5, 1],
          [1, 0.25],
        ],
      },
    ])
    expect(stroke).toMatchObject({
      offsetSec: 2,
      fadeInSec: 1,
      fadeOutSec: 2.5,
      muted: true,
      automation: [
        [0, 0],
        [0.5, 1],
        [1, 0.25],
      ],
    })
    expect(stored(host, stroke.strokeId)).toMatchObject({
      offsetSec: 2,
      fadeInSec: 1,
      fadeOutSec: 2.5,
      muted: true,
      reversed: false,
      automation: [
        [0, 0],
        [0.5, 1],
        [1, 0.25],
      ],
    })
  })

  it('paints a stroke at the level it is given, and at 0 dB when it is given none', async () => {
    const { host, long } = await setup()
    const [quiet, plain] = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 4, gainDb: -12 },
      { soundId: long.soundId, startSec: 8, durationSec: 4 },
    ])
    expect(quiet.gainDb).toBe(-12)
    expect(stored(host, quiet.strokeId).gainDb).toBe(-12)
    // A stroke at its sound's own level says nothing about it.
    expect(plain).not.toHaveProperty('gainDb')
    expect(stored(host, plain.strokeId).gainDb).toBe(0)
  })

  it('refuses a level outside the range a stroke has', async () => {
    const { host, long } = await setup()
    for (const gainDb of [-36.5, 7, 'loud']) {
      const error = await refusal(host, 'add_strokes', {
        strokes: [{ soundId: long.soundId, startSec: 0, gainDb }],
      })
      expect(error, String(gainDb)).toContain('gainDb')
    }
    expect(host.arrangement.snapshot.strokes).toEqual([])
    const [edge] = await paint(host, [{ soundId: long.soundId, startSec: 0, gainDb: -36 }])
    expect(edge.gainDb).toBe(-36)
  })

  it('paints a stroke that plays backwards', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0, reversed: true }])
    expect(stroke.reversed).toBe(true)
    expect(stored(host, stroke.strokeId).reversed).toBe(true)
  })

  it('keeps the fades of a new stroke inside it', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 4, fadeInSec: 3, fadeOutSec: 3 },
    ])
    expect(stroke.fadeInSec).toBe(3)
    expect(stroke.fadeOutSec).toBe(1)
  })

  it('refuses a sound id that is not there', async () => {
    const { host } = await setup()
    expect(await refusal(host, 'add_strokes', { strokes: [{ soundId: 12345, startSec: 0 }] })).toBe(
      'There is no sound 12345. Call list_sounds for the ids there are.',
    )
    expect(host.arrangement.snapshot.strokes).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('paints nothing of a call in which one stroke is refused', async () => {
    const { host, long, other } = await setup()
    await paint(host, [{ soundId: long.soundId, startSec: 0 }])
    const before = host.arrangement.snapshot
    const error = await refusal(host, 'add_strokes', {
      strokes: [
        { soundId: other.soundId, startSec: 4 },
        { soundId: 12345, startSec: 8 },
      ],
    })
    expect(error).toContain('There is no sound 12345')
    expect(host.arrangement.snapshot.strokes).toEqual(before.strokes)
    // The good stroke's sound was not given a mixer row for a stroke that was never painted.
    expect(host.arrangement.snapshot.sounds.map((sound) => sound.sampleId)).toEqual([long.soundId])
  })

  it('refuses an offset past the end of the sound', async () => {
    const { host, short } = await setup()
    const error = await refusal(host, 'add_strokes', {
      strokes: [{ soundId: short.soundId, startSec: 0, offsetSec: short.durationSec + 1 }],
    })
    expect(error).toContain('past the end')
    expect(error).toContain(short.name)
    expect(host.arrangement.snapshot.strokes).toEqual([])
  })

  it('refuses a call with no strokes, or a stroke without a sound or a start', async () => {
    const { host, long } = await setup()
    expect(await refusal(host, 'add_strokes', { strokes: [] })).toContain('strokes')
    expect(await refusal(host, 'add_strokes', {})).toContain('strokes is required')
    expect(await refusal(host, 'add_strokes', { strokes: [{ soundId: long.soundId }] })).toContain('startSec is required')
    expect(await refusal(host, 'add_strokes', { strokes: [{ startSec: 0 }] })).toContain('soundId is required')
    expect(host.arrangement.snapshot.strokes).toEqual([])
  })

  it('makes all the strokes of one call one undo step', async () => {
    const { host, long, other } = await setup()
    const painted = await paint(host, [
      { soundId: long.soundId, startSec: 0 },
      { soundId: other.soundId, startSec: 4 },
      { soundId: long.soundId, startSec: 16 },
    ])
    expect(painted).toHaveLength(3)
    expect(storedIds(host)).toEqual(painted.map((stroke) => stroke.strokeId).sort())

    expect(await call(host, 'undo')).toMatchObject({ undone: 1, strokes: 0, canUndo: false })
    expect(host.arrangement.snapshot.strokes).toEqual([])

    expect(await call(host, 'redo')).toMatchObject({ redone: 1, strokes: 3 })
    expect(storedIds(host)).toEqual(painted.map((stroke) => stroke.strokeId).sort())
  })

  it('makes each call its own undo step', async () => {
    const { host, long } = await setup()
    const [first] = await paint(host, [{ soundId: long.soundId, startSec: 0 }])
    await paint(host, [{ soundId: long.soundId, startSec: 16 }])
    await call(host, 'undo')
    expect(storedIds(host)).toEqual([first.strokeId])
  })

  it('selects the last stroke painted when asked, and leaves the selection alone otherwise', async () => {
    const { host, long } = await setup()
    await paint(host, [{ soundId: long.soundId, startSec: 0 }])
    expect(host.page.selectedId).toBeNull()
    const painted = await paint(
      host,
      [
        { soundId: long.soundId, startSec: 4 },
        { soundId: long.soundId, startSec: 8 },
      ],
      { select: true },
    )
    expect(host.page.selectedId).toBe(painted[1].strokeId)
  })

  it('says nothing sounds yet while there is no engine, and nothing of the kind once there is', async () => {
    const { host, long } = await setup()
    const silent = await call(host, 'add_strokes', { strokes: [{ soundId: long.soundId, startSec: 0 }] })
    expect(silent.note).toContain('start_audio')

    // An engine that has decoded nothing: the sound's length still comes from its recipe.
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    const live = await call(host, 'add_strokes', { strokes: [{ soundId: long.soundId, startSec: 16 }] })
    expect(live.note).toBeUndefined()
    expect(live.painted[0].durationSec).toBe(long.durationSec)
  })

  it('paints a sound whose length is not known yet at a placeholder length', async () => {
    const { host } = await setup({ library: [{ id: 7, name: 'Rain', url: '/samples/rain.wav' }] })
    const [stroke] = await paint(host, [{ soundId: 7, startSec: 2 }])
    expect(stroke).toMatchObject({ soundId: 7, name: 'Rain', startSec: 2, soundNotDecodedYet: true })
    expect(stroke.durationSec).toBeGreaterThan(0)
    expect(stored(host, stroke.strokeId).sourceDurationSec).toBeNull()
  })

  it('paints one pass of a sound the page has already decoded', async () => {
    const { host } = await setup({ library: [{ id: 7, name: 'Rain', url: '/samples/rain.wav' }] })
    host.page.sampleInfo = new Map([[7, { peaks: null, analysis: null, durationSec: 5.5 }]])
    const [stroke] = await paint(host, [{ soundId: 7, startSec: 2 }])
    expect(stroke).toMatchObject({ durationSec: 5.5, endSec: 7.5 })
    expect(stroke.soundNotDecodedYet).toBeUndefined()
  })

  describe('with a sound that keeps time', () => {
    // Found by what they are: the bank's sounds that keep time are still being written.
    const TIMED = FACTORY_SAMPLES.find((sample) => sample.sound.bpm !== undefined)!
    const PLAIN = FACTORY_SAMPLES.find((sample) => sample.sound.bpm === undefined)!

    /** The page lists `soundId` with this length: for a sound that keeps time, its length at the tempo the piece has now. */
    function listedAt(host: TestHost, soundId: number, durationSec: number | undefined): void {
      const state = host.state
      host.state = () => {
        const now = state()
        return { ...now, sounds: now.sounds.map((sound) => (sound.id === soundId ? { ...sound, durationSec } : sound)) }
      }
    }

    /** An engine that has decoded nothing, on a page that says which sounds were loaded to be measured. */
    function loads(host: TestHost): number[] {
      const asked: number[] = []
      host.attach({ sample: () => undefined } as unknown as LiveEngine)
      host.loadSample = async (id) => {
        asked.push(id)
        return null
      }
      return asked
    }

    it('paints one pass at the length the sound is listed with, not the length of the audio the page has loaded', async () => {
      const { host } = await setup()
      // The tempo has just moved: the list has the pulse at its new length, and the page still the render for the tempo before.
      const listed = TIMED.sound.durationSec * 1.5
      listedAt(host, TIMED.id, listed)
      host.page.sampleInfo = new Map([[TIMED.id, { peaks: null, analysis: null, durationSec: TIMED.sound.durationSec }]])
      const [stroke] = await paint(host, [{ soundId: TIMED.id, startSec: 2 }], { snap: false })
      expect(stroke.durationSec).toBeCloseTo(listed, 6)
      expect(stored(host, stroke.strokeId).sourceDurationSec).toBe(listed)
    })

    it('reads that length from the list without loading the sound', async () => {
      const { host } = await setup()
      const asked = loads(host)
      const listed = TIMED.sound.durationSec * 1.5
      listedAt(host, TIMED.id, listed)
      const [stroke] = await paint(host, [{ soundId: TIMED.id, startSec: 2 }], { snap: false })
      expect(stored(host, stroke.strokeId).sourceDurationSec).toBe(listed)
      // What would be loaded now could be the render for the tempo before, and a wait for nothing.
      expect(asked).toEqual([])
    })

    it('goes by the audio the page has loaded where the list has no length for it', async () => {
      const { host } = await setup()
      listedAt(host, TIMED.id, undefined)
      host.page.sampleInfo = new Map([[TIMED.id, { peaks: null, analysis: null, durationSec: 5.5 }]])
      const [stroke] = await paint(host, [{ soundId: TIMED.id, startSec: 2 }], { snap: false })
      expect(stored(host, stroke.strokeId).sourceDurationSec).toBe(5.5)
    })

    it('still paints a sound with no beat to it at the length of its audio, loading it to know', async () => {
      const { host } = await setup()
      expect(PLAIN.sound.durationSec).not.toBe(9.5)
      host.page.sampleInfo = new Map([[PLAIN.id, { peaks: null, analysis: null, durationSec: 9.5 }]])
      const [decoded] = await paint(host, [{ soundId: PLAIN.id, startSec: 2 }], { snap: false })
      expect(stored(host, decoded.strokeId).sourceDurationSec).toBe(9.5)
      // One the page has not decoded is loaded for its length, as it always was.
      host.page.sampleInfo = new Map()
      const asked = loads(host)
      await paint(host, [{ soundId: PLAIN.id, startSec: 16 }], { snap: false })
      expect(asked).toEqual([PLAIN.id])
    })
  })

  it('gives two calls made at once a free row each', async () => {
    const { host, long } = await setup()
    await call(host, 'set_brush', { vary: { chords: 20, touch: 30 } })
    const stroke = { soundId: long.soundId, startSec: 0, durationSec: 4 }
    const outcomes = await Promise.all([
      runTool(host, 'add_strokes', { strokes: [stroke] }, 'script'),
      runTool(host, 'add_strokes', { strokes: [stroke] }, 'script'),
    ])
    const painted = outcomes.map((outcome) => (outcome.ok ? (outcome.result as Row).painted[0] : outcome.error))
    // Each finds its row after its last wait, on the field as the other left it: side by side both took row 0.
    // (Their variants are chosen before that wait, as they always were, so two calls made at once may share one.)
    expect(painted.map((entry) => entry.row)).toEqual([0, DEFAULT_STROKE_ROWS])
    expect(host.arrangement.strokes).toHaveLength(2)
  })

  it('paints nothing on a piece that took the field while its sound was read', async () => {
    const { host, long } = await setup()
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    // The sound's length is being read, and stays so until the test lets it go.
    let read = () => {}
    const reading = new Promise<void>((resolve) => {
      read = resolve
    })
    host.loadSample = async () => {
      await reading
      return null
    }
    const painting = runTool(host, 'add_strokes', { strokes: [{ soundId: long.soundId, startSec: 0 }] }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    host.newSession()
    read()
    const outcome = await painting
    expect(outcome).toEqual({ ok: false, error: 'Another piece took the field while this was read, so nothing was painted.' })
    // The new piece is as it was started: no stroke, and no mixer strip for a sound it never asked for.
    expect(host.arrangement.snapshot.strokes).toEqual([])
    expect(host.arrangement.snapshot.sounds).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    // The next call is not held up by the one that was refused.
    expect(await paint(host, [{ soundId: long.soundId, startSec: 0 }])).toHaveLength(1)
  })

  it('takes the first row that is free when it lays its strokes, not one that was free before it waited', async () => {
    const { host, long } = await setup()
    await call(host, 'set_brush', { vary: { chords: 20, touch: 30 } })
    const [far] = await paint(host, [{ soundId: long.soundId, startSec: 16, durationSec: 4 }])
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    // The variant the new stroke plays is being rendered, and stays so until the test lets it go.
    let rendered = () => {}
    const rendering = new Promise<void>((resolve) => {
      rendered = resolve
    })
    host.loadSample = async (id) => {
      if (id !== long.soundId) await rendering
      return null
    }
    const stroke = { soundId: long.soundId, startSec: 0, durationSec: 4 }
    const painting = runTool(host, 'add_strokes', { strokes: [stroke, { ...stroke, row: 0 }] }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    // Meanwhile the person paints one of their own in the same bars, on the top row.
    const own = { ...stored(host, far.strokeId), id: 'the-persons-own', startSec: 0 }
    host.arrangement.commit([...host.arrangement.strokes, own], 'Paint stroke')
    rendered()
    const outcome = await painting
    if (!outcome.ok) throw new Error(outcome.error)
    const [free, given] = (outcome.result as Row).painted
    // The row was free when the call began and is the person's now: the stroke goes under theirs, not onto it.
    expect(free.row).toBe(DEFAULT_STROKE_ROWS)
    // A row the call names is the row it gets, as ever.
    expect(given.row).toBe(0)
    expect(stored(host, 'the-persons-own').row).toBe(0)
  })
})

describe('list_strokes', () => {
  it('describes an empty field', async () => {
    const { host } = await setup()
    expect(await call(host, 'list_strokes')).toEqual({
      bpm: 120,
      bars: 16,
      loopLengthSec: LOOP_LENGTH_SEC,
      snapSec: SNAP_SEC,
      fieldRows: ROOM_ROWS,
      depth: 1,
      seed: 1,
      pass: 1,
      ageRows: 0,
      total: 0,
      selectedStrokeId: null,
      strokes: [],
    })
  })

  it('says where a stroke’s row puts it in the depth of the field, and nothing for one in front', async () => {
    const { host, long } = await setup()
    const [front, back] = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 4, row: 0 },
      { soundId: long.soundId, startSec: 8, durationSec: 4, row: 10 },
    ])
    expect(front).not.toHaveProperty('place')
    const place = strokePlace({ row: 10, rows: DEFAULT_STROKE_ROWS })
    expect(back.place).toEqual({
      levelDb: place.levelDb,
      pan: place.pan,
      lowpassHz: place.lowpassHz,
      roomSendDb: place.spaceDb,
    })
    expect(back.place.levelDb).toBeLessThan(0)
    expect((await call(host, 'list_strokes')).strokes).toEqual([front, back])
    // Moved to the top row it comes to the front.
    expect(await update(host, back.strokeId, { row: 0 })).not.toHaveProperty('place')
  })

  it('lists every stroke as add_strokes described it', async () => {
    const { host, long, other } = await setup()
    const painted = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 4, fadeInSec: 1, muted: true },
      { soundId: other.soundId, startSec: 8, durationSec: 4, row: 5, rows: 1, reversed: true },
    ])
    const listed = await call(host, 'list_strokes')
    expect(listed.total).toBe(2)
    expect(listed.strokes).toEqual(painted)
  })

  it('leaves out of a description what a stroke does not have', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0 }])
    // A factory sound is played from notes, so it says how many different passes it has: the one, as laid.
    expect(Object.keys(stroke).sort()).toEqual(
      ['differentPasses', 'durationSec', 'endSec', 'name', 'row', 'rows', 'soundId', 'startSec', 'strokeId'].sort(),
    )
    expect(stroke.differentPasses).toEqual({ count: 1 })
  })

  it('filters by sound', async () => {
    const { host, long, other } = await setup()
    await paint(host, [
      { soundId: long.soundId, startSec: 0 },
      { soundId: other.soundId, startSec: 4 },
      { soundId: long.soundId, startSec: 16 },
    ])
    const listed = await call(host, 'list_strokes', { soundId: other.soundId })
    expect(listed.total).toBe(1)
    expect(listed.strokes.map((stroke: Row) => stroke.soundId)).toEqual([other.soundId])
    expect((await call(host, 'list_strokes', { soundId: 12345 })).strokes).toEqual([])
  })

  it('filters by time span: the strokes that sound in it', async () => {
    const { host, long } = await setup()
    await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 4 },
      { soundId: long.soundId, startSec: 4, durationSec: 4 },
      { soundId: long.soundId, startSec: 8, durationSec: 4 },
    ])
    const startsOf = async (args: Row) =>
      (await call(host, 'list_strokes', args)).strokes.map((stroke: Row) => stroke.startSec).sort()

    // A stroke that ends where the span begins, or begins where it ends, does not sound in it.
    expect(await startsOf({ fromSec: 4 })).toEqual([4, 8])
    expect(await startsOf({ toSec: 8 })).toEqual([0, 4])
    expect(await startsOf({ fromSec: 4, toSec: 8 })).toEqual([4])
    expect(await startsOf({ fromSec: 3.5, toSec: 8.5 })).toEqual([0, 4, 8])
    expect(await startsOf({ fromSec: 12 })).toEqual([])
  })

  it('counts the strokes that passed the filters', async () => {
    const { host, long, other } = await setup()
    await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 4 },
      { soundId: other.soundId, startSec: 0, durationSec: 4 },
      { soundId: long.soundId, startSec: 8, durationSec: 4 },
    ])
    expect((await call(host, 'list_strokes', { soundId: long.soundId, toSec: 4 })).total).toBe(1)
  })

  it('names the selected stroke', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0 }], { select: true })
    expect((await call(host, 'list_strokes')).selectedStrokeId).toBe(stroke.strokeId)
  })

  it('changes nothing', async () => {
    const { host, long } = await setup()
    await paint(host, [{ soundId: long.soundId, startSec: 0 }])
    const before = host.arrangement.snapshot
    await call(host, 'list_strokes', { fromSec: 2 })
    expect(host.arrangement.snapshot).toBe(before)
  })
})

describe('update_strokes', () => {
  /** One stroke of the long sound, 8 to 12 s on rows 4 and 5. */
  async function one() {
    const context = await setup()
    const [stroke] = await paint(context.host, [
      { soundId: context.long.soundId, startSec: 8, durationSec: 4, row: 4 },
    ])
    return { ...context, id: stroke.strokeId as string }
  }

  it('leaves a stroke to chance, and says which passes it sounds on', async () => {
    const { host, id } = await one()
    // Every pass, a stroke has nothing to say about chance.
    expect((await call(host, 'list_strokes')).strokes[0]).not.toHaveProperty('chance')
    const left = await update(host, id, { chance: 0.5 })
    expect(left.chance).toBe(0.5)
    expect(stored(host, id).chance).toBe(0.5)
    // Of the first sixteen passes the ones the seed gives it, numbered from 1 and in order.
    const passes = left.soundsOnPasses as number[]
    expect(passes).toEqual(soundingPasses({ id, chance: 0.5 }, host.arrangement.snapshot.seed, 16))
    expect(passes.every((pass) => Number.isInteger(pass) && pass >= 1 && pass <= 16)).toBe(true)
    // The pass that is playing is one of them or it is not, and the answer follows the pass.
    for (const pass of [1, 2, 3, 4, 5, 6]) {
      await call(host, 'set_pass', { pass })
      const [stroke] = (await call(host, 'list_strokes')).strokes
      expect(stroke.soundsThisPass).toBe(passes.includes(pass))
    }
    // A greater chance only adds passes: the ones it had stay.
    const more = (await update(host, id, { chance: 0.75 })).soundsOnPasses as number[]
    for (const pass of passes) expect(more).toContain(pass)
    // Back to every pass.
    const every = await update(host, id, { chance: 1 })
    expect(every).not.toHaveProperty('chance')
    expect(stored(host, id).chance).toBe(1)
  })

  it('is one undo step for a chance, and takes one from 0.05 to 1', async () => {
    const { host, id } = await one()
    await update(host, id, { chance: 0.25 })
    await call(host, 'undo')
    expect(stored(host, id).chance).toBe(1)
    for (const chance of [0, 0.01, 1.5, -1, 'half']) {
      expect(await refusal(host, 'update_strokes', { updates: [{ strokeId: id, chance }] })).toContain(
        'do not fit update_strokes',
      )
    }
  })

  it('moves a stroke in time and to another row', async () => {
    const { host, id } = await one()
    const moved = await update(host, id, { startSec: 20, row: 9 })
    expect(moved).toMatchObject({ strokeId: id, startSec: 20, durationSec: 4, endSec: 24, row: 9, rows: 2 })
    expect(stored(host, id)).toMatchObject({ startSec: 20, durationSec: 4, row: 9, rows: 2 })
  })

  it('snaps a move to the grid unless snap is off', async () => {
    const { host, id } = await one()
    expect((await update(host, id, { startSec: 10.3 })).startSec).toBe(10.5)
    expect((await update(host, id, { startSec: 10.3 }, { snap: false })).startSec).toBe(10.3)
    expect(stored(host, id).startSec).toBe(10.3)
  })

  it('resizes a stroke: its length and its brush size', async () => {
    const { host, id } = await one()
    const resized = await update(host, id, { durationSec: 6.2, rows: 4 })
    expect(resized).toMatchObject({ startSec: 8, durationSec: 6, endSec: 14, row: 4, rows: 4 })
    expect(stored(host, id)).toMatchObject({ durationSec: 6, rows: 4 })
  })

  it('keeps a length the sound does not have when the sound is decoded later', async () => {
    const { host, id } = await one()
    await update(host, id, { durationSec: 6 })
    expect(stored(host, id).fixedLength).toBe(true)
  })

  it('keeps a stroke on the field when it is moved or grown past the last row', async () => {
    const { host, id } = await one()
    expect((await update(host, id, { row: 50 })).row).toBe(ROOM_ROWS - 2)
    expect(await update(host, id, { rows: 4 })).toMatchObject({ row: ROOM_ROWS - 4, rows: 4 })
  })

  it('keeps a moved stroke inside the loop', async () => {
    const { host, id } = await one()
    const moved = await update(host, id, { startSec: LOOP_LENGTH_SEC - 1 })
    expect(moved.startSec).toBe(LOOP_LENGTH_SEC - 1)
    expect(moved.endSec).toBe(LOOP_LENGTH_SEC)
    expect(stored(host, id).durationSec).toBe(1)
  })

  it('leaves a stroke off the grid in the last beat where it is when the call gives no start', async () => {
    const { host, long } = await setup()
    const startSec = LOOP_LENGTH_SEC - 0.2
    const [late] = await paint(host, [{ soundId: long.soundId, startSec, durationSec: 0.1 }], { snap: false })
    const id = late.strokeId
    expect(late.startSec).toBe(startSec)
    // Muting it is no move, with snap left on as it is by default.
    expect(await update(host, id, { muted: true })).toMatchObject({ startSec, durationSec: 0.1, muted: true })
    expect(await update(host, id, { gainDb: -6, row: 9 })).toMatchObject({ startSec, durationSec: 0.1, row: 9 })
    expect(stored(host, id).startSec).toBe(startSec)
    // A new length is one from where the stroke starts, as the handle at its end gives.
    const longer = await update(host, id, { durationSec: 2 })
    expect(longer.startSec).toBe(startSec)
    expect(longer.endSec).toBe(LOOP_LENGTH_SEC)
    // A start the call gives is still snapped and kept a beat inside the loop.
    expect((await update(host, id, { startSec })).startSec).toBe(LOOP_LENGTH_SEC - SNAP_SEC)
  })

  it('sets a stroke\u2019s own level, and puts it back with zero', async () => {
    const { host, id } = await one()
    const quiet = await update(host, id, { gainDb: -6 })
    expect(quiet).toMatchObject({ strokeId: id, gainDb: -6, startSec: 8, durationSec: 4, rows: 2 })
    expect(stored(host, id).gainDb).toBe(-6)
    // list_strokes says the same.
    const listed = await call(host, 'list_strokes')
    expect(listed.strokes[0].gainDb).toBe(-6)

    // Something else changed: the level stays.
    expect((await update(host, id, { startSec: 12 })).gainDb).toBe(-6)
    expect(await update(host, id, { gainDb: 0 })).not.toHaveProperty('gainDb')
    expect(stored(host, id).gainDb).toBe(0)
    expect(await refusal(host, 'update_strokes', { updates: [{ strokeId: id, gainDb: -50 }] })).toContain(
      'gainDb',
    )
  })

  it('makes a change of level one undo step', async () => {
    const { host, id } = await one()
    await update(host, id, { gainDb: -18 })
    await call(host, 'undo')
    expect(stored(host, id).gainDb).toBe(0)
    await call(host, 'redo')
    expect(stored(host, id).gainDb).toBe(-18)
  })

  it('fades a stroke in and out', async () => {
    const { host, id } = await one()
    expect(await update(host, id, { fadeInSec: 1.5, fadeOutSec: 0.5 })).toMatchObject({
      fadeInSec: 1.5,
      fadeOutSec: 0.5,
    })
    expect(stored(host, id)).toMatchObject({ fadeInSec: 1.5, fadeOutSec: 0.5 })
  })

  it('changes one fade and keeps the other', async () => {
    const { host, id } = await one()
    await update(host, id, { fadeInSec: 1, fadeOutSec: 2 })
    expect(await update(host, id, { fadeInSec: 0.5 })).toMatchObject({ fadeInSec: 0.5, fadeOutSec: 2 })
  })

  it("clamps a fade to the stroke's length", async () => {
    const { host, id } = await one()
    const faded = await update(host, id, { fadeInSec: 10 })
    expect(faded.fadeInSec).toBe(4)
    expect(stored(host, id).fadeInSec).toBe(4)

    const out = await update(host, id, { fadeInSec: 0, fadeOutSec: 10 })
    expect(out.fadeOutSec).toBe(4)
    expect(out.fadeInSec).toBeUndefined()
    expect(stored(host, id)).toMatchObject({ fadeInSec: 0, fadeOutSec: 4 })
  })

  it('never lets the two fades overlap', async () => {
    const { host, id } = await one()
    expect(await update(host, id, { fadeInSec: 1, fadeOutSec: 10 })).toMatchObject({ fadeInSec: 1, fadeOutSec: 3 })
    // A swap of the two is clamped against each other, not against what was there before.
    expect(await update(host, id, { fadeInSec: 3, fadeOutSec: 1 })).toMatchObject({ fadeInSec: 3, fadeOutSec: 1 })
  })

  it('keeps the fades inside a stroke that is made shorter, the fade in first', async () => {
    const { host, id } = await one()
    await update(host, id, { fadeInSec: 1.5, fadeOutSec: 2 })
    await update(host, id, { durationSec: 3 })
    expect(stored(host, id)).toMatchObject({ durationSec: 3, fadeInSec: 1.5, fadeOutSec: 1.5 })
    await update(host, id, { durationSec: 1 })
    expect(stored(host, id)).toMatchObject({ durationSec: 1, fadeInSec: 1, fadeOutSec: 0 })
  })

  it('answers with the strokes in the order they were named', async () => {
    const { host, long } = await setup()
    const [first, second] = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 2, row: 0 },
      { soundId: long.soundId, startSec: 4, durationSec: 2, row: 0 },
    ])
    const outcome = await runTool(
      host,
      'update_strokes',
      {
        updates: [
          { strokeId: second.strokeId, muted: true },
          { strokeId: first.strokeId, muted: true },
        ],
      },
      'script',
    )
    expect(outcome.ok).toBe(true)
    const { strokes } = (outcome as { result: { strokes: { strokeId: string }[] } }).result
    expect(strokes.map((stroke) => stroke.strokeId)).toEqual([second.strokeId, first.strokeId])
  })

  it('takes a fade off with zero', async () => {
    const { host, id } = await one()
    await update(host, id, { fadeInSec: 1, fadeOutSec: 1 })
    const cleared = await update(host, id, { fadeInSec: 0, fadeOutSec: 0 })
    expect(cleared.fadeInSec).toBeUndefined()
    expect(cleared.fadeOutSec).toBeUndefined()
    expect(stored(host, id)).toMatchObject({ fadeInSec: 0, fadeOutSec: 0 })
  })

  it('mutes and unmutes a stroke', async () => {
    const { host, id } = await one()
    expect((await update(host, id, { muted: true })).muted).toBe(true)
    expect(stored(host, id).muted).toBe(true)
    expect((await update(host, id, { muted: false })).muted).toBeUndefined()
    expect(stored(host, id).muted).toBe(false)
  })

  it('turns a stroke round and back, on the same part of the sound', async () => {
    const { host, id } = await one()
    await update(host, id, { offsetSec: 2 })
    const reversed = await update(host, id, { reversed: true })
    expect(reversed).toMatchObject({ reversed: true, startSec: 8, durationSec: 4 })
    expect(stored(host, id).reversed).toBe(true)

    const again = await update(host, id, { reversed: true })
    expect(again).toEqual(reversed)

    const forwards = await update(host, id, { reversed: false })
    expect(forwards.reversed).toBeUndefined()
    expect(stored(host, id)).toMatchObject({ reversed: false, offsetSec: 2 })
  })

  it('draws a level line and takes it away again', async () => {
    const { host, id } = await one()
    const points = [
      [0, 0],
      [0.25, 1],
      [1, 0.5],
    ]
    expect((await update(host, id, { automation: points })).automation).toEqual(points)
    expect(stored(host, id).automation).toEqual(points)

    const flat = await update(host, id, { automation: [] })
    expect(flat.automation).toBeUndefined()
    expect(stored(host, id).automation).toEqual([])
  })

  it('refuses a level line that folds back on itself', async () => {
    const { host, id } = await one()
    const error = await refusal(host, 'update_strokes', {
      updates: [{ strokeId: id, automation: [[0.5, 1], [0.2, 0]] }],
    })
    expect(error).toBe('Automation points have to be in ascending order of position.')
    expect(stored(host, id).automation).toEqual([])
  })

  it('refuses level points off the stroke or out of range', async () => {
    const { host, id } = await one()
    for (const automation of [[[0.5, 2]], [[1.5, 1]], [[-0.1, 0.5]], [[0.5]], [[0.5, 1, 0]], [0.5, 1]]) {
      expect(await refusal(host, 'update_strokes', { updates: [{ strokeId: id, automation }] })).toContain(
        'do not fit update_strokes',
      )
    }
    expect(stored(host, id).automation).toEqual([])
  })

  it('enters the sound later with offsetSec, but not past its end', async () => {
    const { host, id, long } = await one()
    expect((await update(host, id, { offsetSec: 3 })).offsetSec).toBe(3)
    expect(stored(host, id).offsetSec).toBe(3)
    const error = await refusal(host, 'update_strokes', { updates: [{ strokeId: id, offsetSec: long.durationSec }] })
    expect(error).toContain('past the end')
    expect(stored(host, id).offsetSec).toBe(3)
  })

  it('changes only what it was given', async () => {
    const { host, id } = await one()
    await update(host, id, { fadeInSec: 1, muted: true, automation: [[0, 1], [1, 0]] })
    const before = stored(host, id)
    await update(host, id, { row: 10 })
    expect(stored(host, id)).toEqual({ ...before, row: 10 })
  })

  it('refuses a stroke id that is not there', async () => {
    const { host } = await one()
    expect(await refusal(host, 'update_strokes', { updates: [{ strokeId: 'region-none', muted: true }] })).toBe(
      'There is no stroke "region-none". Call list_strokes for the ids there are.',
    )
  })

  it('changes nothing of a call in which one stroke is not there', async () => {
    const { host, id } = await one()
    const before = host.arrangement.snapshot
    await refusal(host, 'update_strokes', {
      updates: [
        { strokeId: id, muted: true },
        { strokeId: 'region-none', muted: true },
      ],
    })
    expect(host.arrangement.snapshot).toBe(before)
    expect(stored(host, id).muted).toBe(false)
  })

  it('edits several strokes in one undo step, and answers with the ones it edited', async () => {
    const { host, long } = await setup()
    const [a, b, c] = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 4 },
      { soundId: long.soundId, startSec: 8, durationSec: 4 },
      { soundId: long.soundId, startSec: 16, durationSec: 4 },
    ])
    const { strokes } = await call(host, 'update_strokes', {
      updates: [
        { strokeId: a.strokeId, muted: true },
        { strokeId: c.strokeId, startSec: 24 },
      ],
    })
    expect(strokes.map((stroke: Row) => stroke.strokeId).sort()).toEqual([a.strokeId, c.strokeId].sort())
    expect(stored(host, a.strokeId).muted).toBe(true)
    expect(stored(host, c.strokeId).startSec).toBe(24)

    await call(host, 'undo')
    expect(stored(host, a.strokeId).muted).toBe(false)
    expect(stored(host, b.strokeId).startSec).toBe(8)
    expect(stored(host, c.strokeId).startSec).toBe(16)
    // The painting is the step before it.
    expect((await call(host, 'undo')).strokes).toBe(0)
  })

  it('applies two entries for one stroke one after the other', async () => {
    const { host, id } = await one()
    const { strokes } = await call(host, 'update_strokes', {
      updates: [
        { strokeId: id, startSec: 2 },
        { strokeId: id, muted: true },
      ],
    })
    expect(strokes).toHaveLength(1)
    expect(strokes[0]).toMatchObject({ startSec: 2, muted: true })
  })

  it('is taken back by undo and brought back by redo', async () => {
    const { host, id } = await one()
    const before = stored(host, id)
    await update(host, id, { startSec: 20, rows: 1, fadeInSec: 1, muted: true, reversed: true, automation: [[0, 1], [1, 0]] })
    const edited = stored(host, id)
    expect(edited).not.toEqual(before)

    await call(host, 'undo')
    expect(stored(host, id)).toEqual(before)
    await call(host, 'redo')
    expect(stored(host, id)).toEqual(edited)
  })

  it('adds no undo step when nothing changes', async () => {
    const { host, id } = await one()
    const moved = await update(host, id, { startSec: 8 })
    expect(moved.startSec).toBe(8)
    await call(host, 'undo')
    // The only step there was is the painting.
    expect(host.arrangement.snapshot.strokes).toEqual([])
  })

  it('wants at least one stroke to edit', async () => {
    const { host } = await one()
    expect(await refusal(host, 'update_strokes', { updates: [] })).toContain('updates')
    expect(await refusal(host, 'update_strokes', { updates: [{ muted: true }] })).toContain('strokeId is required')
  })
})

describe('duplicate_strokes', () => {
  it('puts the copy right after its original and selects it', async () => {
    const { host, long } = await setup()
    const [original] = await paint(host, [
      { soundId: long.soundId, startSec: 2, durationSec: 4, row: 3, rows: 3, fadeInSec: 1, muted: true },
    ])
    const { copies, total } = await call(host, 'duplicate_strokes', { strokeIds: [original.strokeId] })
    expect(total).toBe(2)
    expect(copies).toHaveLength(1)
    expect(copies[0].strokeId).not.toBe(original.strokeId)
    expect(copies[0]).toEqual({ ...original, strokeId: copies[0].strokeId, startSec: 6, endSec: 10 })
    expect(stored(host, copies[0].strokeId)).toMatchObject({ startSec: 6, durationSec: 4, row: 3, rows: 3, muted: true })
    expect(stored(host, original.strokeId).startSec).toBe(2)
    expect(host.page.selectedId).toBe(copies[0].strokeId)
  })

  it('puts the copy at the start of its rows when there is no room after the original', async () => {
    const { host, long } = await setup()
    const [original] = await paint(host, [{ soundId: long.soundId, startSec: 20, durationSec: 12, row: 6 }])
    const { copies } = await call(host, 'duplicate_strokes', { strokeIds: [original.strokeId] })
    expect(copies[0]).toMatchObject({ startSec: 0, durationSec: 12, row: 6 })
  })

  it('places each copy shiftSec after its original, or before it', async () => {
    const { host, long } = await setup()
    const [a, b] = await paint(host, [
      { soundId: long.soundId, startSec: 8, durationSec: 4 },
      { soundId: long.soundId, startSec: 14, durationSec: 2 },
    ])
    const later = await call(host, 'duplicate_strokes', { strokeIds: [a.strokeId, b.strokeId], shiftSec: 10 })
    expect(later.copies.map((copy: Row) => copy.startSec)).toEqual([18, 24])
    expect(later.total).toBe(4)

    const earlier = await call(host, 'duplicate_strokes', { strokeIds: [a.strokeId], shiftSec: -6 })
    expect(earlier.copies[0]).toMatchObject({ startSec: 2, durationSec: 4 })
  })

  it('places each copy shiftRows away as well, and leaves the original where it is: a drag with the copy key', async () => {
    const { host, long } = await setup()
    const [original] = await paint(host, [
      { soundId: long.soundId, startSec: 8, durationSec: 4, row: 3, rows: 2, fadeOutSec: 1, gainDb: -6 },
    ])
    const { copies } = await call(host, 'duplicate_strokes', {
      strokeIds: [original.strokeId],
      shiftSec: 4,
      shiftRows: 5,
    })
    expect(stored(host, copies[0].strokeId)).toMatchObject({
      sampleId: long.soundId,
      startSec: 12,
      durationSec: 4,
      row: 8,
      rows: 2,
      fadeOutSec: 1,
      gainDb: -6,
    })
    expect(stored(host, original.strokeId)).toMatchObject({ startSec: 8, row: 3 })

    // Rows alone: the same time, nearer or further away, and never off the field.
    const up = await call(host, 'duplicate_strokes', { strokeIds: [original.strokeId], shiftRows: -2 })
    expect(stored(host, up.copies[0].strokeId)).toMatchObject({ startSec: 8, row: 1 })
    const off = await call(host, 'duplicate_strokes', { strokeIds: [original.strokeId], shiftRows: -20 })
    expect(stored(host, off.copies[0].strokeId)).toMatchObject({ startSec: 8, row: 0 })

    await call(host, 'undo')
    await call(host, 'undo')
    await call(host, 'undo')
    expect(storedIds(host)).toEqual([original.strokeId])
  })

  it('keeps a shifted copy whole and inside the loop', async () => {
    const { host, long } = await setup()
    const [original] = await paint(host, [{ soundId: long.soundId, startSec: 8, durationSec: 4 }])
    const late = await call(host, 'duplicate_strokes', { strokeIds: [original.strokeId], shiftSec: 30 })
    expect(late.copies[0]).toMatchObject({ startSec: LOOP_LENGTH_SEC - 4, durationSec: 4, endSec: LOOP_LENGTH_SEC })
    const early = await call(host, 'duplicate_strokes', { strokeIds: [original.strokeId], shiftSec: -30 })
    expect(early.copies[0]).toMatchObject({ startSec: 0, durationSec: 4 })
  })

  it('copies several strokes in one undo step', async () => {
    const { host, long } = await setup()
    const painted = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 2 },
      { soundId: long.soundId, startSec: 8, durationSec: 2 },
    ])
    const { copies } = await call(host, 'duplicate_strokes', { strokeIds: painted.map((stroke) => stroke.strokeId) })
    expect(host.arrangement.snapshot.strokes).toHaveLength(4)
    expect(host.page.selectedId).toBe(copies[1].strokeId)

    await call(host, 'undo')
    expect(storedIds(host)).toEqual(painted.map((stroke) => stroke.strokeId).sort())
  })

  it('refuses a stroke id that is not there and copies nothing', async () => {
    const { host, long } = await setup()
    const [original] = await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 2 }])
    const error = await refusal(host, 'duplicate_strokes', { strokeIds: [original.strokeId, 'region-none'] })
    expect(error).toContain('There is no stroke "region-none"')
    expect(storedIds(host)).toEqual([original.strokeId])
    expect(host.page.selectedId).toBeNull()
  })

  it('refuses a shift longer than the loop', async () => {
    const { host, long } = await setup()
    const [original] = await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 2 }])
    expect(
      await refusal(host, 'duplicate_strokes', { strokeIds: [original.strokeId], shiftSec: LOOP_LENGTH_SEC + 1 }),
    ).toContain('shiftSec')
    expect(storedIds(host)).toEqual([original.strokeId])
  })
})

describe('remove_strokes', () => {
  it('takes strokes off the timeline', async () => {
    const { host, long } = await setup()
    const [a, b, c] = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 2 },
      { soundId: long.soundId, startSec: 4, durationSec: 2 },
      { soundId: long.soundId, startSec: 8, durationSec: 2 },
    ])
    expect(await call(host, 'remove_strokes', { strokeIds: [a.strokeId, c.strokeId] })).toEqual({ removed: 2, total: 1 })
    expect(storedIds(host)).toEqual([b.strokeId])
  })

  it('is one undo step, and undo brings the strokes back as they were', async () => {
    const { host, long } = await setup()
    const painted = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 2, fadeInSec: 1 },
      { soundId: long.soundId, startSec: 4, durationSec: 2, muted: true },
    ])
    const before = [...host.arrangement.snapshot.strokes]
    await call(host, 'remove_strokes', { strokeIds: painted.map((stroke) => stroke.strokeId) })
    expect(host.arrangement.snapshot.strokes).toEqual([])
    await call(host, 'undo')
    expect(host.arrangement.snapshot.strokes).toEqual(before)
  })

  it('drops the selection when the selected stroke goes, and keeps it otherwise', async () => {
    const { host, long } = await setup()
    const [a, b] = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 2 },
      { soundId: long.soundId, startSec: 4, durationSec: 2 },
    ])
    await call(host, 'select_stroke', { strokeId: b.strokeId })
    await call(host, 'remove_strokes', { strokeIds: [a.strokeId] })
    expect(host.page.selectedId).toBe(b.strokeId)
    await call(host, 'remove_strokes', { strokeIds: [b.strokeId] })
    expect(host.page.selectedId).toBeNull()
  })

  it('counts a stroke named twice once', async () => {
    const { host, long } = await setup()
    const [a] = await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 2 }])
    expect(await call(host, 'remove_strokes', { strokeIds: [a.strokeId, a.strokeId] })).toEqual({ removed: 1, total: 0 })
  })

  it('refuses a stroke id that is not there and removes nothing', async () => {
    const { host, long } = await setup()
    const [a] = await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 2 }])
    const error = await refusal(host, 'remove_strokes', { strokeIds: [a.strokeId, 'region-none'] })
    expect(error).toContain('There is no stroke "region-none"')
    expect(storedIds(host)).toEqual([a.strokeId])
    expect(await refusal(host, 'remove_strokes', { strokeIds: [] })).toContain('strokeIds')
  })

  it('leaves the sound its mixer row', async () => {
    const { host, long } = await setup()
    const [a] = await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 2 }])
    await call(host, 'remove_strokes', { strokeIds: [a.strokeId] })
    expect(host.arrangement.snapshot.sounds).toHaveLength(1)
    expect(host.arrangement.snapshot.sounds[0]).toMatchObject({ sampleId: long.soundId, strokes: 0 })
  })
})

describe('erase_span', () => {
  /** One stroke of the long sound, 4 to 16 s. */
  async function one() {
    const context = await setup()
    const [stroke] = await paint(context.host, [{ soundId: context.long.soundId, startSec: 4, durationSec: 12 }])
    return { ...context, id: stroke.strokeId as string }
  }

  it('leaves both pieces of a split stroke, and a copy of it, at the stroke\u2019s level', async () => {
    const { host, id } = await one()
    await update(host, id, { gainDb: -9 })
    const { copies } = await call(host, 'duplicate_strokes', { strokeIds: [id] })
    expect(copies[0].gainDb).toBe(-9)
    const result = await call(host, 'erase_span', { fromSec: 8, toSec: 10, strokeIds: [id] })
    expect(result.changed[0].gainDb).toBe(-9)
    expect(result.split[0].gainDb).toBe(-9)
  })

  it('splits a stroke that spans the erased part in two', async () => {
    const { host, id } = await one()
    const result = await call(host, 'erase_span', { fromSec: 8, toSec: 10 })
    expect(result.removed).toBe(0)
    expect(result.total).toBe(2)
    expect(result.changed).toHaveLength(1)
    expect(result.changed[0]).toMatchObject({ strokeId: id, startSec: 4, durationSec: 4, endSec: 8 })
    expect(result.split).toHaveLength(1)
    expect(result.split[0]).toMatchObject({ startSec: 10, durationSec: 6, endSec: 16 })
    expect(result.split[0].strokeId).not.toBe(id)
    // The second piece goes on playing the part of the sound it played before.
    expect(result.split[0].offsetSec).toBe(6)
    expect(storedIds(host)).toEqual([id, result.split[0].strokeId].sort())
  })

  it('shortens a stroke that crosses an edge of the erased part', async () => {
    const { host, id } = await one()
    const end = await call(host, 'erase_span', { fromSec: 12, toSec: 20 })
    expect(end).toMatchObject({ removed: 0, split: [], total: 1 })
    expect(end.changed[0]).toMatchObject({ strokeId: id, startSec: 4, durationSec: 8 })

    const start = await call(host, 'erase_span', { fromSec: 0, toSec: 6 })
    expect(start).toMatchObject({ removed: 0, split: [], total: 1 })
    expect(start.changed[0]).toMatchObject({ strokeId: id, startSec: 6, durationSec: 6, offsetSec: 2 })
    expect(stored(host, id)).toMatchObject({ startSec: 6, durationSec: 6 })
  })

  it('removes a stroke that lies inside the erased part', async () => {
    const { host } = await one()
    expect(await call(host, 'erase_span', { fromSec: 2, toSec: 18 })).toEqual({
      erased: '2 to 18 s',
      removed: 1,
      changed: [],
      split: [],
      total: 0,
    })
    expect(host.arrangement.snapshot.strokes).toEqual([])
  })

  it('leaves strokes outside the erased part alone', async () => {
    const { host, id } = await one()
    const before = stored(host, id)
    expect(await call(host, 'erase_span', { fromSec: 20, toSec: 24 })).toMatchObject({
      removed: 0,
      changed: [],
      split: [],
      total: 1,
    })
    expect(stored(host, id)).toEqual(before)
  })

  it('erases only the strokes it is limited to', async () => {
    const { host, long } = await setup()
    const [a, b] = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 8, row: 0 },
      { soundId: long.soundId, startSec: 0, durationSec: 8, row: 4 },
    ])
    const result = await call(host, 'erase_span', { fromSec: 4, toSec: 8, strokeIds: [b.strokeId] })
    expect(result.changed.map((stroke: Row) => stroke.strokeId)).toEqual([b.strokeId])
    expect(stored(host, a.strokeId).durationSec).toBe(8)
    expect(stored(host, b.strokeId).durationSec).toBe(4)
  })

  it('erases only the strokes of one sound', async () => {
    const { host, long, other } = await setup()
    const [a, b] = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 8 },
      { soundId: other.soundId, startSec: 0, durationSec: 8 },
    ])
    const result = await call(host, 'erase_span', { fromSec: 0, toSec: 8, soundId: other.soundId })
    expect(result).toMatchObject({ removed: 1, total: 1 })
    expect(storedIds(host)).toEqual([a.strokeId])
    expect(storedIds(host)).not.toContain(b.strokeId)
  })

  it('is one undo step however many strokes it cut', async () => {
    const { host, long, other } = await setup()
    await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 12 },
      { soundId: other.soundId, startSec: 2, durationSec: 12 },
      { soundId: long.soundId, startSec: 5, durationSec: 2 },
    ])
    const before = [...host.arrangement.snapshot.strokes]
    const result = await call(host, 'erase_span', { fromSec: 4, toSec: 8 })
    expect(result).toMatchObject({ removed: 1, total: 4 })
    expect(result.changed).toHaveLength(2)
    expect(result.split).toHaveLength(2)

    await call(host, 'undo')
    expect(host.arrangement.snapshot.strokes).toEqual(before)
  })

  it('drops the selection when the selected stroke was erased, and keeps it on a piece that stays', async () => {
    const { host, id } = await one()
    await call(host, 'select_stroke', { strokeId: id })
    await call(host, 'erase_span', { fromSec: 8, toSec: 10 })
    expect(host.page.selectedId).toBe(id)
    await call(host, 'erase_span', { fromSec: 0, toSec: 9 })
    expect(host.page.selectedId).toBeNull()
  })

  it('wants the end after the start', async () => {
    const { host, id } = await one()
    const before = stored(host, id)
    expect(await refusal(host, 'erase_span', { fromSec: 10, toSec: 8 })).toBe('toSec has to be after fromSec.')
    expect(await refusal(host, 'erase_span', { fromSec: 8, toSec: 8 })).toBe('toSec has to be after fromSec.')
    expect(await refusal(host, 'erase_span', { fromSec: 8 })).toContain('toSec is required')
    expect(stored(host, id)).toEqual(before)
  })

  it('refuses a stroke id that is not there and erases nothing', async () => {
    const { host, id } = await one()
    const before = stored(host, id)
    const error = await refusal(host, 'erase_span', { fromSec: 8, toSec: 10, strokeIds: [id, 'region-none'] })
    expect(error).toContain('There is no stroke "region-none"')
    expect(stored(host, id)).toEqual(before)
  })
})

describe('split_strokes', () => {
  /** Two strokes of the long sound over each other, 4 to 16 s and 8 to 20 s, and one of another sound from 24 s. */
  async function field() {
    const context = await setup()
    const [a, b, c] = await paint(context.host, [
      { soundId: context.long.soundId, startSec: 4, durationSec: 12, row: 2 },
      { soundId: context.long.soundId, startSec: 8, durationSec: 12, row: 8 },
      { soundId: context.other.soundId, startSec: 24, durationSec: 4, row: 14 },
    ])
    return { ...context, a: a.strokeId as string, b: b.strokeId as string, c: c.strokeId as string }
  }

  it('cuts a stroke in two that lie end to end and play what it played, the first under its id', async () => {
    const { host, a, b, c } = await field()
    const result = await call(host, 'split_strokes', { atSec: 6.3, strokeIds: [a] })
    expect(result.total).toBe(4)
    expect(result.split).toHaveLength(1)
    expect(result.split[0]).toMatchObject({ strokeId: a, splitAtSec: 6.3 })
    const [left, right] = result.split[0].pieces
    expect(left).toMatchObject({ strokeId: a, startSec: 4, durationSec: 2.3, endSec: 6.3 })
    expect(right).toMatchObject({ startSec: 6.3, durationSec: 9.7, endSec: 16, offsetSec: 2.3 })
    expect(right.strokeId).not.toBe(a)
    expect(stored(host, a).offsetSec).toBe(0)
    expect(result.unchanged).toEqual([])
    expect(result.heard).toBeUndefined()
    expect(storedIds(host)).toEqual([a, b, c, right.strokeId].sort())
    // Everything else about the piece is the stroke's.
    expect(stored(host, right.strokeId)).toMatchObject({ row: 2, sampleId: stored(host, a).sampleId, gainDb: stored(host, a).gainDb })
    // The agent's cut leaves what the person has selected as it is.
    expect(host.page.selectedId).toBeNull()
  })

  it('is one undo step, and redo cuts again under the same ids', async () => {
    const { host, a } = await field()
    const before = host.arrangement.snapshot.strokes
    const result = await call(host, 'split_strokes', { atSec: 10, strokeIds: [a] })
    const after = host.arrangement.snapshot.strokes
    expect(after).toHaveLength(4)
    await call(host, 'undo')
    expect(host.arrangement.snapshot.strokes).toEqual(before)
    await call(host, 'redo')
    expect(host.arrangement.snapshot.strokes).toEqual(after)
    expect(storedIds(host)).toContain(result.split[0].pieces[1].strokeId)
  })

  it('cuts every stroke that sounds across the place when none is named, whatever its row', async () => {
    const { host, a, b, c } = await field()
    const result = await call(host, 'split_strokes', { atSec: 12 })
    expect(result.split.map((each: Row) => each.strokeId).sort()).toEqual([a, b].sort())
    expect(result.total).toBe(5)
    // With none named, a stroke the place does not lie on was not asked about.
    expect(result).not.toHaveProperty('unchanged')
    expect(stored(host, c)).toMatchObject({ startSec: 24, durationSec: 4 })
  })

  it('cuts only the strokes of one sound, where one is named', async () => {
    const { host, other } = await field()
    const [d] = await paint(host, [{ soundId: other.soundId, startSec: 10, durationSec: 4, row: 20 }])
    const result = await call(host, 'split_strokes', { atSec: 12, soundId: other.soundId })
    expect(result.split.map((each: Row) => each.strokeId)).toEqual([d.strokeId])
    expect(result.total).toBe(5)
  })

  it('lists a named stroke the place does not lie on as unchanged, with why, and cuts the others', async () => {
    const { host, a, b, c } = await field()
    // 5 s is on `a` alone.
    const result = await call(host, 'split_strokes', { atSec: 5, strokeIds: [a, b, c] })
    expect(result.split.map((each: Row) => each.strokeId)).toEqual([a])
    expect(result.unchanged.map((each: Row) => each.strokeId)).toEqual([b, c])
    expect(result.unchanged[0].why).toBe('It does not sound across 5 s: it runs from 8 to 20 s.')
    expect(stored(host, b)).toMatchObject({ startSec: 8, durationSec: 12 })
  })

  it('refuses a cut that would change nothing, and says why: no stroke there, or the very end of one', async () => {
    const { host, a } = await field()
    const before = host.arrangement.snapshot.strokes
    expect(await refusal(host, 'split_strokes', { atSec: 22 })).toMatch(/Nothing was split: none of the strokes on the field sounds across 22 s/)
    expect(await refusal(host, 'split_strokes', { atSec: 22, strokeIds: [a] })).toMatch(/none of those strokes sounds across 22 s/)
    expect(await refusal(host, 'split_strokes', { atSec: 4.02, strokeIds: [a] })).toMatch(/4\.02 s is within 50 ms of one of its ends \(4 to 16 s\)/)
    expect(await refusal(host, 'split_strokes', { atSec: 4, strokeIds: [a] })).toMatch(/none of those strokes sounds across 4 s/)
    expect(await refusal(host, 'split_strokes', { atSec: 6, strokeIds: ['nobody'] })).toMatch(/nobody/)
    expect(await refusal(host, 'split_strokes', { atSec: LOOP_LENGTH_SEC + 1 })).toMatch(/atSec/)
    // Nothing on the field moved, and undo has nothing of it to take back.
    expect(host.arrangement.snapshot.strokes).toEqual(before)
  })

  it('cuts a stroke that repeats its sound once, inside a repeat as on one: the second piece begins partway into the repeat', async () => {
    const { host, short } = await setup()
    const length = short.durationSec as number
    const [stroke] = await paint(host, [{ soundId: short.soundId, startSec: 0, durationSec: length * 3 }])
    expect(stroke.repeats).toBe(true)
    // Halfway through the second time round.
    const inside = await call(host, 'split_strokes', { atSec: length * 1.5, strokeIds: [stroke.strokeId] })
    const pieces = inside.split[0].pieces as Row[]
    const places = (rows: Row[]) =>
      rows.map((piece) => stored(host, piece.strokeId)).map((piece) => [piece.startSec, piece.durationSec, piece.offsetSec, piece.phaseSec ?? 0])
    expect(inside.split[0].splitAtSec).toBe(length * 1.5)
    expect(places(pieces)).toEqual([
      [0, length * 1.5, 0, 0],
      [length * 1.5, length * 1.5, 0, length * 0.5],
    ])
    // Both still come round, and the second says how far into its first repeat it begins.
    expect(pieces.map((piece) => piece.repeats === true)).toEqual([true, true])
    expect(pieces.map((piece) => piece.phaseSec)).toEqual([undefined, length * 0.5])
    expect(inside.total).toBe(2)
    // list_strokes says the same.
    const listed = (await call(host, 'list_strokes')).strokes as Row[]
    expect(listed.find((row) => row.strokeId === pieces[1].strokeId)).toMatchObject({ phaseSec: length * 0.5, repeats: true })
    // On the repeat: two again, and both go on from the top of the sound.
    const on = await call(host, 'split_strokes', { atSec: length, strokeIds: [stroke.strokeId] })
    expect(places(on.split[0].pieces)).toEqual([
      [0, length, 0, 0],
      [length, length * 0.5, 0, 0],
    ])
    expect(on.total).toBe(3)
    // The piece that begins partway, cut before its sound comes round: its first plays the sound once from there.
    const again = await call(host, 'split_strokes', { atSec: length * 1.75, strokeIds: [pieces[1].strokeId] })
    expect(places(again.split[0].pieces)).toEqual([
      [length * 1.5, length * 0.25, length * 0.5, 0],
      [length * 1.75, length * 1.25, 0, length * 0.75],
    ])
    // One undo for each cut puts the stroke back whole.
    for (let cuts = 0; cuts < 3; cuts += 1) await call(host, 'undo')
    expect(host.arrangement.snapshot.strokes).toHaveLength(1)
    expect(stored(host, stroke.strokeId)).toMatchObject({ startSec: 0, durationSec: length * 3, offsetSec: 0 })
    expect('phaseSec' in stored(host, stroke.strokeId)).toBe(false)
  })

  it('makes a cut a hair before a repeat where it was asked for', async () => {
    const { host, short } = await setup()
    const length = short.durationSec as number
    const [stroke] = await paint(host, [{ soundId: short.soundId, startSec: 0, durationSec: length * 2 }])
    const atSec = length - MIN_CLIP_SEC / 2
    const result = await call(host, 'split_strokes', { atSec, strokeIds: [stroke.strokeId] })
    expect(result.split[0].splitAtSec).toBeCloseTo(atSec, 3)
    expect(result.split[0].pieces).toHaveLength(2)
    expect(stored(host, result.split[0].pieces[1].strokeId)).toMatchObject({ startSec: atSec, offsetSec: 0 })
    expect(stored(host, result.split[0].pieces[1].strokeId).phaseSec).toBeCloseTo(length - MIN_CLIP_SEC / 2, 9)
  })

  it('takes a phase on a stroke that repeats, and folds or refuses one that cannot be', async () => {
    const { host, short } = await setup()
    const length = short.durationSec as number
    const [stroke] = await paint(host, [{ soundId: short.soundId, startSec: 0, durationSec: length * 2 }])
    const id = stroke.strokeId
    await update(host, id, { phaseSec: length * 0.25 })
    expect(stored(host, id)).toMatchObject({ offsetSec: 0, phaseSec: length * 0.25, durationSec: length * 2 })
    // Back to the top.
    await update(host, id, { phaseSec: 0 })
    expect('phaseSec' in stored(host, id)).toBe(false)
    // Not inside the part it repeats.
    expect(await refusal(host, 'update_strokes', { updates: [{ strokeId: id, phaseSec: length }] })).toMatch(/phaseSec .* is not inside the part of/)
    // An offset set by itself is where the stroke begins: the phase goes.
    await update(host, id, { phaseSec: length * 0.25 })
    await update(host, id, { offsetSec: length * 0.5 })
    expect(stored(host, id)).toMatchObject({ offsetSec: length * 0.5 })
    expect('phaseSec' in stored(host, id)).toBe(false)
    // On a stroke that ends before its sound comes round it is where the sound is entered.
    await update(host, id, { offsetSec: 0, durationSec: length * 0.5, phaseSec: length * 0.25 })
    expect(stored(host, id)).toMatchObject({ offsetSec: length * 0.25, durationSec: length * 0.5 })
    expect('phaseSec' in stored(host, id)).toBe(false)
  })

  it('takes a new length and a new phase in one call as it takes them in two: the phase it had is not folded in on the way', async () => {
    const { host, short } = await setup()
    const length = short.durationSec as number
    const [stroke] = await paint(host, [{ soundId: short.soundId, startSec: 0, durationSec: length * 3 }])
    const id = stroke.strokeId
    await update(host, id, { phaseSec: length * 0.25 })
    // Shorter than what was left of its first repeat, with a phase from which it still comes round.
    await update(host, id, { durationSec: length * 0.5, phaseSec: length * 0.625 })
    expect(stored(host, id)).toMatchObject({ offsetSec: 0, durationSec: length * 0.5, phaseSec: length * 0.625 })
    // And a phase near the end of the sound is inside the part it repeats: the whole sound, as before.
    await update(host, id, { durationSec: length * 0.5, phaseSec: length * 0.875 })
    expect(stored(host, id)).toMatchObject({ offsetSec: 0, durationSec: length * 0.5, phaseSec: length * 0.875 })
    // An offset and a way round in one call: it begins at that offset, with no phase of its own making.
    await update(host, id, { durationSec: length * 2.5, phaseSec: 0 })
    await update(host, id, { reversed: true, offsetSec: 0 })
    expect(stored(host, id)).toMatchObject({ reversed: true, offsetSec: 0, durationSec: length * 2.5 })
    expect('phaseSec' in stored(host, id)).toBe(false)
  })

  it('turns a stroke that repeats round to play what it played the other way, and back', async () => {
    const { host, short } = await setup()
    const length = short.durationSec as number
    const [stroke] = await paint(host, [{ soundId: short.soundId, startSec: 0, durationSec: length * 2.5 }])
    const id = stroke.strokeId
    // It ended halfway through its sound: backwards it begins halfway.
    const turned = await update(host, id, { reversed: true })
    expect(turned).toMatchObject({ reversed: true, phaseSec: length * 0.5, repeats: true })
    expect(stored(host, id)).toMatchObject({ reversed: true, offsetSec: 0, phaseSec: length * 0.5 })
    await update(host, id, { reversed: false })
    expect(stored(host, id)).toMatchObject({ reversed: false, offsetSec: 0, durationSec: length * 2.5 })
    expect('phaseSec' in stored(host, id)).toBe(false)
  })

  it('leaves the fade in on the first piece and the fade out on the last, and says so of a fade the cut fell inside', async () => {
    const { host, a } = await field()
    await update(host, a, { fadeInSec: 3, fadeOutSec: 2 })
    // 10 s is clear of both fades.
    const clear = await call(host, 'split_strokes', { atSec: 10, strokeIds: [a] })
    const [left, right] = clear.split[0].pieces
    expect(stored(host, left.strokeId)).toMatchObject({ fadeInSec: 3, fadeOutSec: 0 })
    expect(stored(host, right.strokeId)).toMatchObject({ fadeInSec: 0, fadeOutSec: 2 })
    expect(clear.heard).toBeUndefined()
    // 5 s is 1 s into the 3 s fade in.
    const inside = await call(host, 'split_strokes', { atSec: 5, strokeIds: [a] })
    expect(stored(host, a)).toMatchObject({ durationSec: 1, fadeInSec: 1, fadeOutSec: 0 })
    expect(inside.heard).toEqual(['A fade the cut fell inside ends at the cut now.'])
  })

  it('says that each piece of a stroke left to chance is drawn by itself', async () => {
    const { host, a } = await field()
    await update(host, a, { chance: 0.5 })
    const result = await call(host, 'split_strokes', { atSec: 10, strokeIds: [a] })
    expect(result.heard).toEqual(['Each piece is left to chance by itself.'])
    for (const piece of result.split[0].pieces as Row[]) expect(stored(host, piece.strokeId).chance).toBe(0.5)
  })

  it('says that strokes on a row cross-fade with the pieces otherwise, for a cut inside a cross-fade', async () => {
    const { host, a, b } = await field()
    // On one row the two cross-fade from 8 to 16 s.
    await update(host, b, { row: 2 })
    const clear = await call(host, 'split_strokes', { atSec: 6, strokeIds: [a] })
    expect(clear.heard).toBeUndefined()
    const inside = await call(host, 'split_strokes', { atSec: 12 })
    expect(inside.split).toHaveLength(2)
    expect(inside.heard).toEqual(['The pieces cross-fade with the strokes on their rows otherwise than the stroke did.'])
  })

  it('cuts level automation at the level that played at the cut, over the line as it is drawn', async () => {
    const { host, a } = await field()
    await update(host, a, { automation: [[0, 0.3], [1, 0.9]] })
    const result = await call(host, 'split_strokes', { atSec: 10, strokeIds: [a] })
    const [left, right] = result.split[0].pieces as Row[]
    // Halfway from −28 dB to −4 dB plays at −9.5 dB (a straight line in gain), where the picture has −16 dB (0.6).
    const atCut = stored(host, left.strokeId).automation[1][1]
    expect((atCut - 1) * 40).toBeCloseTo(-9.49, 2)
    expect(stored(host, left.strokeId).automation).toEqual([[0, 0.3], [1, atCut]])
    expect(stored(host, right.strokeId).automation).toEqual([[0, atCut], [1, 0.9]])
    expect(result.heard).toBeUndefined()
  })

  it('keeps the pieces as the piece is saved and read again', async () => {
    const { host, a } = await field()
    await call(host, 'split_strokes', { atSec: 9.1, strokeIds: [a] })
    const held = host.arrangement.snapshot.strokes
    const read = new Arrangement()
    read.adopt(JSON.parse(host.arrangement.serialize()) as Score)
    const kept = (strokes: readonly SampleRegion[]) =>
      strokes.map(({ id, startSec, durationSec, offsetSec, fadeInSec, fadeOutSec, fixedLength, row }) => ({ id, startSec, durationSec, offsetSec, fadeInSec, fadeOutSec, fixedLength, row }))
    expect(kept(read.strokes)).toEqual(kept(held))
    expect(read.strokes).toHaveLength(4)
  })
})

describe('select_span and edit_span', () => {
  /** Two strokes of the long sound over each other, 4 to 16 s and 8 to 20 s, and one of another sound from 24 s. */
  async function field() {
    const context = await setup()
    const [a, b, c] = await paint(context.host, [
      { soundId: context.long.soundId, startSec: 4, durationSec: 12, row: 2 },
      { soundId: context.long.soundId, startSec: 8, durationSec: 12, row: 8 },
      { soundId: context.other.soundId, startSec: 24, durationSec: 4, row: 14 },
    ])
    return { ...context, a: a.strokeId as string, b: b.strokeId as string, c: c.strokeId as string }
  }
  /** Every stroke as where it starts, how long it is and where in its sound it starts, in the order they play. */
  const places = (host: TestHost) =>
    [...host.arrangement.snapshot.strokes]
      .sort((one, other) => one.startSec - other.startSec || one.row - other.row)
      .map((stroke) => [stroke.startSec, stroke.durationSec, stroke.offsetSec, stroke.row])

  it('selects the part between two times on the strokes that lie there, and says where it is on each', async () => {
    const { host, a, b } = await field()
    const result = await call(host, 'select_span', { fromSec: 6, toSec: 10 })
    expect(result.selectedPart).toEqual({
      fromSec: 6,
      toSec: 10,
      parts: [
        { strokeId: a, fromSec: 6, toSec: 10 },
        { strokeId: b, fromSec: 8, toSec: 10 },
      ],
    })
    expect([...result.selectedStrokeIds].sort()).toEqual([a, b].sort())
    expect(host.state().selectedPart).toMatchObject({ fromSec: 6, toSec: 10 })
    // get_state and list_strokes name the part while it is selected.
    const told = { fromSec: 6, toSec: 10, strokeIds: [a, b] }
    expect((await call(host, 'get_state')).painting.selectedPart).toEqual(told)
    expect((await call(host, 'list_strokes')).selectedPart).toEqual(told)
    // Nothing on the field changed: selecting cuts nothing.
    expect(host.arrangement.snapshot.strokes).toHaveLength(3)
    // A stroke of it that is moved lets go of the part: it would lie over other audio.
    await update(host, a, { startSec: 5 })
    expect(host.state().selectedPart).toBeNull()
    expect((await call(host, 'get_state')).painting).not.toHaveProperty('selectedPart')
    // For good, as on the page: undone, the stroke is where it was and no part is selected.
    await call(host, 'undo')
    expect(host.state().selectedPart).toBeNull()
    // Selecting anything else lets go of a part.
    await call(host, 'select_span', { fromSec: 6, toSec: 10 })
    expect(host.state().selectedPart).toMatchObject({ fromSec: 6, toSec: 10 })
    await call(host, 'select_stroke', { strokeId: a })
    expect(host.state().selectedPart).toBeNull()
    expect((await call(host, 'get_state')).painting).not.toHaveProperty('selectedPart')
    expect(await call(host, 'list_strokes')).not.toHaveProperty('selectedPart')
  })

  it('selects by stroke or by sound, the strokes themselves where the times take in all of each, and refuses a part no stroke has', async () => {
    const { host, a, b, c, other } = await field()
    const one = await call(host, 'select_span', { fromSec: 9, toSec: 12, strokeIds: [b] })
    expect(one.selectedPart.parts).toEqual([{ strokeId: b, fromSec: 9, toSec: 12 }])
    expect(one.selectedStrokeIds).toEqual([b])
    const bySound = await call(host, 'select_span', { fromSec: 0, toSec: 26, soundId: other.soundId })
    expect(bySound.selectedPart.parts).toEqual([{ strokeId: c, fromSec: 24, toSec: 26 }])
    // All of `a`: the stroke is selected, and there is no part.
    const whole = await call(host, 'select_span', { fromSec: 2, toSec: 17, strokeIds: [a] })
    expect(whole.selectedPart).toBeUndefined()
    expect(whole.whole).toMatch(/no part/)
    expect(whole.selectedStrokeIds).toEqual([a])
    expect(host.state().selectedPart).toBeNull()
    expect(await refusal(host, 'select_span', { fromSec: 21, toSec: 23 })).toMatch(/None of the strokes on the field has 50 ms or more between 21 and 23 s/)
    expect(await refusal(host, 'select_span', { fromSec: 21, toSec: 23, strokeIds: [a] })).toMatch(/None of those strokes/)
    expect(await refusal(host, 'select_span', { fromSec: 10, toSec: 10 })).toMatch(/toSec has to be after fromSec/)
    expect(await refusal(host, 'select_span', { fromSec: 6, toSec: 8, strokeIds: ['nobody'] })).toMatch(/nobody/)
  })

  it('deletes a part and leaves a gap: what is left of a stroke plays what it played, and the stroke keeps its id', async () => {
    const { host, a, b } = await field()
    const result = await call(host, 'edit_span', { action: 'delete', fromSec: 6, toSec: 10, strokeIds: [a] })
    expect(result).toMatchObject({ action: 'delete', part: '6 to 10 s', of: [a], removed: 1, strokes: [], total: 4 })
    expect(places(host)).toEqual([
      [4, 2, 0, 2],
      [8, 12, 0, 8],
      [10, 6, 6, 2],
      [24, 4, 0, 14],
    ])
    expect(stored(host, a)).toMatchObject({ startSec: 4, durationSec: 2 })
    expect(stored(host, b)).toMatchObject({ startSec: 8, durationSec: 12 })
    // One undo step.
    await call(host, 'undo')
    expect(places(host)).toEqual([
      [4, 12, 0, 2],
      [8, 12, 0, 8],
      [24, 4, 0, 14],
    ])
  })

  it('crops strokes to the part under their own ids, and splits at both ends without taking anything off', async () => {
    const { host, a, b } = await field()
    const cropped = await call(host, 'edit_span', { action: 'crop', fromSec: 9, toSec: 12, strokeIds: [a, b] })
    expect(cropped.strokes.map((each: Row) => [each.strokeId, each.startSec, each.durationSec, each.offsetSec])).toEqual([
      [a, 9, 3, 5],
      [b, 9, 3, 1],
    ])
    expect(cropped.total).toBe(3)
    expect(await refusal(host, 'edit_span', { action: 'crop', fromSec: 9, toSec: 12, strokeIds: [a] })).toMatch(/Nothing was cropped/)
    await call(host, 'undo')

    const split = await call(host, 'edit_span', { action: 'split', fromSec: 6, toSec: 10, strokeIds: [a] })
    expect(split.strokes).toHaveLength(1)
    expect(split.strokes[0]).toMatchObject({ startSec: 6, durationSec: 4, offsetSec: 2 })
    expect(split.total).toBe(5)
    expect(stored(host, a)).toMatchObject({ startSec: 4, durationSec: 2 })
    expect(await refusal(host, 'edit_span', { action: 'split', fromSec: 6, toSec: 10, strokeIds: [split.strokes[0].strokeId] })).toMatch(/Nothing was split/)
  })

  it('mutes, unmutes and reverses the part alone', async () => {
    const { host, a } = await field()
    const muted = await call(host, 'edit_span', { action: 'mute', fromSec: 6, toSec: 10, strokeIds: [a] })
    expect(muted.strokes).toHaveLength(1)
    const piece = muted.strokes[0].strokeId as string
    expect(stored(host, piece)).toMatchObject({ startSec: 6, durationSec: 4, muted: true })
    expect(host.arrangement.snapshot.strokes.filter((stroke) => stroke.muted)).toHaveLength(1)
    // The piece is all of the part now: no cut is made, and it sounds again.
    const unmuted = await call(host, 'edit_span', { action: 'unmute', fromSec: 6, toSec: 10, strokeIds: [piece] })
    expect(unmuted.total).toBe(muted.total)
    expect(stored(host, piece).muted).toBe(false)

    const reversed = await call(host, 'edit_span', { action: 'reverse', fromSec: 6, toSec: 10, strokeIds: [piece] })
    expect(reversed.strokes[0]).toMatchObject({ strokeId: piece, reversed: true })
    expect(host.arrangement.snapshot.strokes.filter((stroke) => stroke.reversed)).toHaveLength(1)
  })

  it('duplicates the part right after itself, in place of what its sound had there on the rows it shares', async () => {
    const { host, a, b } = await field()
    const result = await call(host, 'edit_span', { action: 'duplicate', fromSec: 6, toSec: 10, strokeIds: [a] })
    expect(result).toMatchObject({ action: 'duplicate', laidFromSec: 10, laidToSec: 14 })
    // What the copy took the place of: those four seconds of `a` itself, and nothing of `b` on its other rows.
    expect(result.tookThePlaceOf).toEqual([{ soundId: stored(host, a).sampleId, name: stored(host, a).name, row: 2, fromSec: 10, toSec: 14 }])
    expect(result.strokes).toHaveLength(1)
    expect(result.strokes[0]).toMatchObject({ startSec: 10, durationSec: 4, offsetSec: 2, row: 2 })
    // `a` up to the end of the part, the part again, and what `a` had after that; `b`, on other rows, is whole.
    expect(places(host)).toEqual([
      [4, 6, 0, 2],
      [8, 12, 0, 8],
      [10, 4, 2, 2],
      [14, 2, 10, 2],
      [24, 4, 0, 14],
    ])
    expect(stored(host, b)).toMatchObject({ startSec: 8, durationSec: 12 })
    // At the end of the piece there is no room for another.
    const [last] = await paint(host, [{ soundId: stored(host, a).sampleId, startSec: LOOP_LENGTH_SEC - 4, durationSec: 4, row: 20 }])
    expect(await refusal(host, 'edit_span', { action: 'duplicate', fromSec: LOOP_LENGTH_SEC - 2, toSec: LOOP_LENGTH_SEC, strokeIds: [last.strokeId] })).toMatch(
      /the part ends where the piece does/,
    )
  })

  it('moves the part out of its stroke, and copies it with the stroke left whole, no further than the field goes', async () => {
    const { host, a } = await field()
    const moved = await call(host, 'edit_span', { action: 'move', fromSec: 6, toSec: 10, strokeIds: [a], shiftSec: 14, shiftRows: 4 })
    expect(moved).toMatchObject({ action: 'move', wentSec: 14, wentRows: 4 })
    expect(moved.strokes[0]).toMatchObject({ startSec: 20, durationSec: 4, offsetSec: 2, row: 6 })
    // Rows 6 to 7 from 20 s had nothing of its sound.
    expect(moved).not.toHaveProperty('tookThePlaceOf')
    expect(places(host)).toEqual([
      [4, 2, 0, 2],
      [8, 12, 0, 8],
      [10, 6, 6, 2],
      [20, 4, 2, 6],
      [24, 4, 0, 14],
    ])
    await call(host, 'undo')

    const copied = await call(host, 'edit_span', { action: 'copy', fromSec: 6, toSec: 10, strokeIds: [a], shiftSec: LOOP_LENGTH_SEC })
    // Asked to go the length of the piece on, it goes as far as keeps all of it inside.
    expect(copied.wentSec).toBe(LOOP_LENGTH_SEC - 10)
    expect(copied.strokes[0]).toMatchObject({ startSec: LOOP_LENGTH_SEC - 4, durationSec: 4, offsetSec: 2 })
    expect(copied.heard).toBeUndefined()
    // The stroke it came from is whole.
    expect(stored(host, a)).toMatchObject({ startSec: 4, durationSec: 12 })
    expect(copied.total).toBe(4)

    expect(await refusal(host, 'edit_span', { action: 'move', fromSec: 6, toSec: 10, strokeIds: [a] })).toMatch(/Give shiftSec, shiftRows or both/)
    expect(await refusal(host, 'edit_span', { action: 'delete', fromSec: 6, toSec: 10, strokeIds: [a], shiftSec: 2 })).toMatch(/shiftSec and shiftRows are for move and copy/)
    // Asked to go further up than the field goes, it goes to the top row; from there it has nowhere further to go.
    const up = await call(host, 'edit_span', { action: 'move', fromSec: 6, toSec: 10, strokeIds: [a], shiftRows: -ROOM_ROWS })
    expect(up.wentRows).toBe(-2)
    expect(up.strokes[0]).toMatchObject({ startSec: 6, durationSec: 4, row: 0 })
    expect(await refusal(host, 'edit_span', { action: 'move', fromSec: 6, toSec: 10, strokeIds: [up.strokes[0].strokeId], shiftRows: -1 })).toMatch(
      /Nothing was moved: the part has no room to go that way/,
    )
  })

  it('says what a part that was laid took the place of, and what the cuts made for it change, of a copy too', async () => {
    const { host, long } = await setup()
    // One stroke, 4 to 16 s, fading out over its last 4 s.
    const [{ strokeId: a }] = await paint(host, [{ soundId: long.soundId, startSec: 4, durationSec: 12, row: 2, fadeOutSec: 4 }])
    const gone = (fromSec: number, toSec: number) => [{ soundId: long.soundId, name: stored(host, a).name, row: 2, fromSec, toSec }]
    // A copy of 6 to 8 s laid 7 s on, inside the fade: the stroke gives 13 to 15 s up, and its fade ends at the cut.
    const copied = await call(host, 'edit_span', { action: 'copy', fromSec: 6, toSec: 8, strokeIds: [a], shiftSec: 7 })
    expect(copied.tookThePlaceOf).toEqual(gone(13, 15))
    expect(copied.heard).toEqual(['A fade the cut fell inside ends at the cut now.'])
    expect(places(host)).toEqual([
      [4, 9, 0, 2],
      [13, 2, 2, 2],
      [15, 1, 11, 2],
    ])
    await call(host, 'undo')
    // Laid before the fade, the copy still takes the place of what was there, and nothing else changes.
    const early = await call(host, 'edit_span', { action: 'copy', fromSec: 6, toSec: 8, strokeIds: [a], shiftSec: 3 })
    expect(early.tookThePlaceOf).toEqual(gone(9, 11))
    expect(early).not.toHaveProperty('heard')
    await call(host, 'undo')
    // Moved along its own stroke it says the same, and duplicated into the fade too.
    const moved = await call(host, 'edit_span', { action: 'move', fromSec: 6, toSec: 8, strokeIds: [a], shiftSec: 7 })
    expect(moved.tookThePlaceOf).toEqual(gone(13, 15))
    expect(moved.heard).toEqual(['A fade the cut fell inside ends at the cut now.'])
    await call(host, 'undo')
    const again = await call(host, 'edit_span', { action: 'duplicate', fromSec: 11, toSec: 13, strokeIds: [a] })
    expect(again.tookThePlaceOf).toEqual(gone(13, 15))
    expect(again.heard).toEqual(['A fade the cut fell inside ends at the cut now.'])
  })

  it('edits a part across a repeat of the sound as one piece, however little of it lies either side', async () => {
    const { host, short } = await setup()
    // A short sound three times over: its first repeat starts where the sound is once through.
    const [{ strokeId: id }] = await paint(host, [{ soundId: short.soundId, startSec: 4, durationSec: short.durationSec * 3, row: 2 }])
    const seam = 4 + short.durationSec
    const muted = await call(host, 'edit_span', { action: 'mute', fromSec: seam - 0.04, toSec: seam + 0.04, strokeIds: [id] })
    expect(muted.of).toEqual([id])
    expect(muted.strokes).toHaveLength(1)
    expect(muted.leftOut).toBeUndefined()
    const part = stored(host, muted.strokes[0].strokeId)
    expect(part).toMatchObject({ muted: true, offsetSec: 0 })
    expect(part.startSec).toBeCloseTo(seam - 0.04, 9)
    expect(part.durationSec).toBeCloseTo(0.08, 9)
    // It begins 40 ms before the end of the sound and comes round to its top.
    expect(part.phaseSec).toBeCloseTo(short.durationSec - 0.04, 9)
    expect(host.arrangement.snapshot.strokes).toHaveLength(3)
  })

  it('leaves what the person has selected as it is, unless the stroke selected went', async () => {
    const { host, a, c } = await field()
    await call(host, 'select_stroke', { strokeId: c })
    await call(host, 'edit_span', { action: 'delete', fromSec: 6, toSec: 10, strokeIds: [a] })
    expect(host.page.selectedId).toBe(c)
    // All of `c` deleted as a part: the stroke is gone, and nothing is selected.
    await call(host, 'edit_span', { action: 'delete', fromSec: 24, toSec: 28, strokeIds: [c] })
    expect(storedIds(host)).not.toContain(c)
    expect(host.page.selectedId).toBeNull()
  })
})

describe('clear_strokes', () => {
  it('takes every stroke off and keeps the sounds their mixer rows', async () => {
    const { host, long, other } = await setup()
    await paint(host, [
      { soundId: long.soundId, startSec: 0 },
      { soundId: other.soundId, startSec: 4 },
      { soundId: long.soundId, startSec: 16 },
    ])
    expect(await call(host, 'clear_strokes')).toEqual({ removed: 3, total: 0 })
    expect(host.arrangement.snapshot.strokes).toEqual([])
    expect(host.arrangement.snapshot.sounds.map((sound) => sound.sampleId)).toEqual([long.soundId, other.soundId])
  })

  it('is one undo step: undo brings everything back', async () => {
    const { host, long } = await setup()
    await paint(host, [{ soundId: long.soundId, startSec: 0 }])
    await paint(host, [{ soundId: long.soundId, startSec: 16 }])
    const before = [...host.arrangement.snapshot.strokes]
    await call(host, 'clear_strokes')
    expect(await call(host, 'undo')).toMatchObject({ undone: 1, strokes: 2 })
    expect(host.arrangement.snapshot.strokes).toEqual(before)
  })

  it('drops the selection', async () => {
    const { host, long } = await setup()
    await paint(host, [{ soundId: long.soundId, startSec: 0 }], { select: true })
    await call(host, 'clear_strokes')
    expect(host.page.selectedId).toBeNull()
  })

  it('on an empty field removes nothing and adds no undo step', async () => {
    const { host } = await setup()
    expect(await call(host, 'clear_strokes')).toEqual({ removed: 0, total: 0 })
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })
})

describe('set_age', () => {
  it('sets how fast the strokes age, as Age in the toolbar does, and says how long each has', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 4, row: 0 }])
    expect(stroke).not.toHaveProperty('passesLeft')
    expect((await call(host, 'list_strokes')).ageRows).toBe(0)

    const aged = await call(host, 'set_age', { rows: 2 })
    expect(aged.ageRows).toBe(2)
    expect(host.arrangement.snapshot.age).toBe(2)
    // 11 passes down to the wall, 6 fading there, and the one that takes it away.
    expect(aged.strokes[0].passesLeft).toBe(18)
    expect((await call(host, 'list_strokes')).ageRows).toBe(2)
    expect((await call(host, 'get_state')).timeline.ageRows).toBe(2)
    // Setting it moves nothing: strokes age as the loop plays.
    expect(stored(host, stroke.strokeId).row).toBe(0)
  })

  it('tells of a stroke further on that it has less time left', async () => {
    const { host, long } = await setup()
    await call(host, 'set_age', { rows: 4 })
    await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 4, row: 0 }])
    // The loop comes round three times; what was just painted sat the first out.
    host.arrangement.age(3)
    const [stroke] = (await call(host, 'list_strokes')).strokes
    expect(stroke.row).toBe(8)
    expect(stroke.passesLeft).toBe(7)
  })

  it('is an undo step, and 0 keeps the strokes again', async () => {
    const { host } = await setup()
    await call(host, 'set_age', { rows: 1 })
    await call(host, 'undo')
    expect(host.arrangement.snapshot.age).toBe(0)
    await call(host, 'redo')
    expect(host.arrangement.snapshot.age).toBe(1)
    expect((await call(host, 'set_age', { rows: 0 })).ageRows).toBe(0)
  })

  it('refuses a speed there is no setting for, and a call without one', async () => {
    const { host } = await setup()
    expect(await refusal(host, 'set_age', { rows: 3 })).toMatch(/rows/)
    expect(await refusal(host, 'set_age', {})).toMatch(/rows/)
    expect(host.arrangement.snapshot.age).toBe(0)
  })
})

describe('set_vibe', () => {
  it('picks the vibe of the piece and how much of it, as Vibe in the toolbar does', async () => {
    const { host } = await setup()
    expect((await call(host, 'get_state')).timeline.vibe).toEqual({
      id: 'clean',
      name: 'Clean',
      amount: DEFAULT_VIBE_AMOUNT,
      heard: false,
      medium: null,
    })

    const tape = await call(host, 'set_vibe', { id: 'tape' })
    expect(tape).toEqual({ id: 'tape', name: 'Tape', amount: DEFAULT_VIBE_AMOUNT, heard: true, medium: 'Reel' })
    expect(host.arrangement.snapshot.vibe).toEqual({ id: 'tape', amount: DEFAULT_VIBE_AMOUNT })

    // What is left out stays.
    expect((await call(host, 'set_vibe', { amount: 0.25 })).id).toBe('tape')
    expect(host.arrangement.snapshot.vibe).toEqual({ id: 'tape', amount: 0.25 })
    const fog = await call(host, 'set_vibe', { id: 'fog', amount: 1 })
    expect(fog).toEqual({ id: 'fog', name: 'Fog', amount: 1, heard: true, medium: null })
    expect((await call(host, 'get_state')).timeline.vibe).toEqual(fog)
  })

  it('says a vibe is not heard at nothing, and never while the piece is clean', async () => {
    const { host } = await setup()
    expect((await call(host, 'set_vibe', { id: 'grit', amount: 0 })).heard).toBe(false)
    expect((await call(host, 'set_vibe', { id: 'clean', amount: 1 })).heard).toBe(false)
  })

  it('leaves the strokes where they are', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 4, row: 12 }])
    await call(host, 'set_vibe', { id: 'cassette', amount: 1 })
    expect((await call(host, 'list_strokes')).strokes[0]).toEqual(stroke)
  })

  it('is an undo step for each vibe picked, and one for an amount stepped to where it sounds right', async () => {
    const { host } = await setup()
    await call(host, 'set_vibe', { id: 'tape' })
    await call(host, 'set_vibe', { amount: 0.5 })
    await call(host, 'set_vibe', { amount: 0.3 })
    await call(host, 'set_vibe', { id: 'dust' })
    await call(host, 'undo')
    expect(host.arrangement.snapshot.vibe).toEqual({ id: 'tape', amount: 0.3 })
    await call(host, 'undo')
    expect(host.arrangement.snapshot.vibe).toEqual({ id: 'tape', amount: DEFAULT_VIBE_AMOUNT })
    await call(host, 'undo')
    expect(host.arrangement.snapshot.vibe.id).toBe('clean')
    await call(host, 'redo')
    expect(host.arrangement.snapshot.vibe.id).toBe('tape')
  })

  it('names every vibe it can be set to', () => {
    const tool = AGENT_TOOLS.find((candidate) => candidate.name === 'set_vibe')!
    for (const vibe of VIBES) expect(tool.description, vibe.id).toContain(`"${vibe.id}"`)
  })

  it('refuses a vibe there is none of, an amount out of range, and a call with neither', async () => {
    const { host } = await setup()
    expect(await refusal(host, 'set_vibe', { id: 'vaporwave' })).toMatch(/id/)
    expect(await refusal(host, 'set_vibe', { amount: 1.5 })).toMatch(/amount/)
    expect(await refusal(host, 'set_vibe', {})).toMatch(/id, amount or both/)
    expect(host.arrangement.snapshot.vibe.id).toBe('clean')
  })
})

describe('set_depth', () => {
  it('scales what a row does to the sound, as Depth in the toolbar does', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 4, row: 12 }])
    expect(stroke.place.levelDb).toBe(strokePlace({ row: 12, rows: DEFAULT_STROKE_ROWS }).levelDb)

    const half = await call(host, 'set_depth', { amount: 0.5 })
    expect(half.depth).toBe(0.5)
    expect(host.arrangement.snapshot.depth).toBe(0.5)
    expect(half.strokes).toHaveLength(1)
    expect(half.strokes[0].place.levelDb).toBe(strokePlace({ row: 12, rows: DEFAULT_STROKE_ROWS }, 0.5).levelDb)
    expect((await call(host, 'list_strokes')).depth).toBe(0.5)
    expect((await call(host, 'get_state')).timeline.depth).toBe(0.5)
    // The stroke has not moved.
    expect(stored(host, stroke.strokeId).row).toBe(12)
  })

  it('makes every row sound the same at 0: no stroke has a place', async () => {
    const { host, long } = await setup()
    await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 4, row: 12 }])
    const flat = await call(host, 'set_depth', { amount: 0 })
    expect(flat.depth).toBe(0)
    expect(flat.strokes[0]).not.toHaveProperty('place')
    const [painted] = await paint(host, [{ soundId: long.soundId, startSec: 8, durationSec: 4, row: 18 }])
    expect(painted).not.toHaveProperty('place')
  })

  it('is one undo step, shared with the person', async () => {
    const { host, long } = await setup()
    await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 4, row: 12 }])
    await call(host, 'set_depth', { amount: 0.8 })
    await call(host, 'set_depth', { amount: 0.3 })
    await call(host, 'undo')
    expect(host.arrangement.snapshot.depth).toBe(1)
    expect(host.arrangement.snapshot.strokes).toHaveLength(1)
    await call(host, 'redo')
    expect(host.arrangement.snapshot.depth).toBe(0.3)
  })

  it('refuses an amount outside 0 to 1, and a call without one', async () => {
    const { host } = await setup()
    expect(await refusal(host, 'set_depth', { amount: 1.5 })).toMatch(/amount/)
    expect(await refusal(host, 'set_depth', { amount: -0.1 })).toMatch(/amount/)
    expect(await refusal(host, 'set_depth', {})).toMatch(/amount/)
    expect(host.arrangement.snapshot.depth).toBe(1)
  })
})

describe('select_stroke', () => {
  it('selects a stroke, and nothing with null', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0 }])
    expect(await call(host, 'select_stroke', { strokeId: stroke.strokeId })).toEqual({ selectedStrokeId: stroke.strokeId })
    expect(host.page.selectedId).toBe(stroke.strokeId)
    expect(await call(host, 'select_stroke', { strokeId: null })).toEqual({ selectedStrokeId: null })
    expect(host.page.selectedId).toBeNull()
  })

  it('refuses a stroke that is not there and keeps the selection', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0 }], { select: true })
    expect(await refusal(host, 'select_stroke', { strokeId: 'region-none' })).toContain('There is no stroke "region-none"')
    expect(await refusal(host, 'select_stroke', {})).toContain('strokeId is required')
    expect(await refusal(host, 'select_stroke', { strokeId: 4 })).toContain('strokeId')
    expect(host.page.selectedId).toBe(stroke.strokeId)
  })

  it('is no edit: there is nothing to undo', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0 }])
    const before = host.arrangement.snapshot
    await call(host, 'select_stroke', { strokeId: stroke.strokeId })
    expect(host.arrangement.snapshot).toBe(before)
  })

  it('adds a stroke to what is selected with add, and names them all in the order picked', async () => {
    const { host, long } = await setup()
    const [a, b, c] = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 2 },
      { soundId: long.soundId, startSec: 4, durationSec: 2 },
      { soundId: long.soundId, startSec: 8, durationSec: 2 },
    ])
    await call(host, 'select_stroke', { strokeId: a.strokeId })
    expect(await call(host, 'select_stroke', { strokeId: c.strokeId, add: true })).toEqual({
      selectedStrokeId: c.strokeId,
      selectedStrokeIds: [a.strokeId, c.strokeId],
    })
    expect(await call(host, 'select_stroke', { strokeId: b.strokeId, add: true })).toEqual({
      selectedStrokeId: b.strokeId,
      selectedStrokeIds: [a.strokeId, c.strokeId, b.strokeId],
    })
    // One that is selected already is then the one picked last, and is there once.
    expect(await call(host, 'select_stroke', { strokeId: a.strokeId, add: true })).toEqual({
      selectedStrokeId: a.strokeId,
      selectedStrokeIds: [c.strokeId, b.strokeId, a.strokeId],
    })
    expect((await call(host, 'list_strokes')).selectedStrokeIds).toEqual([c.strokeId, b.strokeId, a.strokeId])
    expect((await call(host, 'get_state')).painting).toMatchObject({
      selectedStrokeId: a.strokeId,
      selectedStrokeIds: [c.strokeId, b.strokeId, a.strokeId],
    })
  })

  it('lets the others go when a stroke is selected by itself', async () => {
    const { host, long } = await setup()
    const [a, b] = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 2 },
      { soundId: long.soundId, startSec: 4, durationSec: 2 },
    ])
    await call(host, 'select_stroke', { strokeId: a.strokeId })
    await call(host, 'select_stroke', { strokeId: b.strokeId, add: true })
    expect(await call(host, 'select_stroke', { strokeId: a.strokeId })).toEqual({ selectedStrokeId: a.strokeId })
    expect((await call(host, 'list_strokes')).selectedStrokeIds).toBeUndefined()
    // Added to nothing, a stroke is selected by itself.
    await call(host, 'select_stroke', { strokeId: null })
    expect(await call(host, 'select_stroke', { strokeId: b.strokeId, add: true })).toEqual({ selectedStrokeId: b.strokeId })
  })
})

describe('merge_strokes', () => {
  async function three(audio = true) {
    const set = await setup()
    const strokes = await paint(set.host, [
      { soundId: set.long.soundId, startSec: 2, durationSec: 4, row: 6 },
      { soundId: set.long.soundId, startSec: 8, durationSec: 4, row: 6 },
      { soundId: set.other.soundId, startSec: 20, durationSec: 2, row: 12 },
    ])
    // Audio has started. The host's merge renders nothing, so the engine is asked nothing.
    if (audio) set.host.attach({ sample: () => undefined } as unknown as LiveEngine)
    return { ...set, strokes }
  }

  it('makes one stroke of a take where the strokes were, and selects it', async () => {
    const { host, strokes } = await three()
    const [a, b, c] = strokes
    const outcome = await call(host, 'merge_strokes', { strokeIds: [a.strokeId, b.strokeId] })
    expect(outcome).toMatchObject({ merged: 2, place: 'kept', channel: 'joined', total: 2 })
    expect(outcome.stroke).toMatchObject({ startSec: 2, durationSec: 10, row: 6, rows: 2 })
    expect(storedIds(host)).toEqual([c.strokeId, outcome.stroke.strokeId].sort())
    expect(host.page.selectedId).toBe(outcome.stroke.strokeId)
    expect(host.log).toContain(`merge ${a.strokeId} ${b.strokeId}`)
    // The take is a sound of its own, listed with the takes.
    const { sounds } = await call(host, 'list_sounds', { source: 'take' })
    expect((sounds as Row[]).map((sound) => [sound.soundId, sound.name])).toEqual([[outcome.stroke.soundId, 'Merged 1']])
  })

  it('says what of the strokes is in the audio', async () => {
    const { host, strokes } = await three()
    const [a, , c] = strokes
    const outcome = await call(host, 'merge_strokes', { strokeIds: [a.strokeId, c.strokeId] })
    // Two sounds on two lines: each place and each channel is printed, and the merged stroke sits in front.
    expect(outcome).toMatchObject({ merged: 2, place: 'printed', channel: 'printed' })
    expect(outcome.stroke).toMatchObject({ startSec: 2, row: 0, rows: 2 })
    expect(outcome.setBack).toBeUndefined()
    expect(outcome.liesOver).toBeUndefined()
  })

  it('is one undo step', async () => {
    const { host, strokes } = await three()
    const before = storedIds(host)
    await call(host, 'merge_strokes', { strokeIds: strokes.map((stroke) => stroke.strokeId) })
    expect(storedIds(host)).toHaveLength(1)
    await call(host, 'undo')
    expect(storedIds(host)).toEqual(before)
  })

  it('leaves a muted stroke where it is, and says how many stayed', async () => {
    const { host, strokes } = await three()
    const [a, b, c] = strokes
    await update(host, c.strokeId, { muted: true })
    const outcome = await call(host, 'merge_strokes', { strokeIds: [a.strokeId, b.strokeId, c.strokeId] })
    expect(outcome).toMatchObject({ merged: 2, leftMuted: 1, total: 2 })
    expect(storedIds(host)).toContain(c.strokeId)
  })

  it('names each stroke once', async () => {
    const { host, strokes } = await three()
    const [a, b] = strokes
    const outcome = await call(host, 'merge_strokes', { strokeIds: [a.strokeId, b.strokeId, a.strokeId] })
    expect(outcome.merged).toBe(2)
  })

  it('refuses fewer than two strokes that sound, and a stroke that is not there', async () => {
    const { host, strokes } = await three()
    const [a, b] = strokes
    const before = host.arrangement.snapshot
    expect(await refusal(host, 'merge_strokes', { strokeIds: [a.strokeId] })).toContain('strokeIds')
    expect(await refusal(host, 'merge_strokes', {})).toContain('strokeIds is required')
    expect(await refusal(host, 'merge_strokes', { strokeIds: [a.strokeId, 'region-none'] })).toContain('There is no stroke "region-none"')
    // The same stroke twice is one stroke.
    expect(await refusal(host, 'merge_strokes', { strokeIds: [a.strokeId, a.strokeId] })).toContain('Merge takes two strokes or more')
    expect(host.arrangement.snapshot).toBe(before)
    await update(host, b.strokeId, { muted: true })
    expect(await refusal(host, 'merge_strokes', { strokeIds: [a.strokeId, b.strokeId] })).toContain('a muted stroke is not merged')
    expect(storedIds(host)).toHaveLength(3)
  })

  it('needs audio: before it has started nothing is merged', async () => {
    const { host, strokes } = await three(false)
    expect(await refusal(host, 'merge_strokes', { strokeIds: strokes.map((stroke) => stroke.strokeId) })).toContain('start_audio')
    expect(storedIds(host)).toHaveLength(3)
  })
})

describe('set_paint_tool', () => {
  it('picks each of the tools', async () => {
    const { host } = await setup()
    for (const tool of ['paint', 'erase', 'automate', 'select']) {
      expect(await call(host, 'set_paint_tool', { tool })).toEqual({ tool })
      expect(host.page.tool).toBe(tool)
    }
  })

  it('refuses a tool the field does not have', async () => {
    const { host } = await setup()
    expect(await refusal(host, 'set_paint_tool', { tool: 'scissors' })).toContain('tool')
    expect(await refusal(host, 'set_paint_tool', {})).toBe('Give a tool, pencil, or both.')
    expect(host.page.tool).toBe('select')
  })

  it('turns the pencil on and off, and says whether a pen has been seen', async () => {
    const { host } = await setup()
    expect((await call(host, 'get_state')).painting.pencil).toEqual({ on: false, penSeen: false })
    expect(await call(host, 'set_paint_tool', { pencil: true })).toEqual({
      tool: 'select',
      pencil: { on: true, penSeen: false },
    })
    expect(host.page.pencil.on).toBe(true)
    expect(await call(host, 'set_paint_tool', { tool: 'erase', pencil: false })).toEqual({
      tool: 'erase',
      pencil: { on: false, penSeen: false },
    })
    expect((await call(host, 'get_state')).painting.pencil).toEqual({ on: false, penSeen: false })
  })
})

describe('set_brush', () => {
  it('makes a sound the brush and picks the paint tool', async () => {
    const { host, long } = await setup()
    expect(await call(host, 'set_brush', { soundId: long.soundId })).toEqual({
      brush: { soundId: long.soundId, name: long.name },
      brushRows: DEFAULT_STROKE_ROWS,
      vary: NO_VARY,
      tool: 'paint',
    })
    expect(host.page.brush).toMatchObject({ id: long.soundId, name: long.name })
    expect(host.page.tool).toBe('paint')
  })

  it('sets the brush size alone and leaves the brush and the tool', async () => {
    const { host } = await setup()
    expect(await call(host, 'set_brush', { rows: 4 })).toEqual({ brush: null, brushRows: 4, vary: NO_VARY, tool: 'select' })
    expect(host.page.brushRows).toBe(4)
  })

  it('sets both at once', async () => {
    const { host, other } = await setup()
    expect(await call(host, 'set_brush', { soundId: other.soundId, rows: 1 })).toEqual({
      brush: { soundId: other.soundId, name: other.name },
      brushRows: 1,
      vary: NO_VARY,
      tool: 'paint',
    })
  })

  it('marks the brush in list_sounds', async () => {
    const { host, long } = await setup()
    await call(host, 'set_brush', { soundId: long.soundId })
    const { sounds } = await call(host, 'list_sounds', { source: 'factory' })
    expect(sounds.filter((sound: Row) => sound.brush).map((sound: Row) => sound.soundId)).toEqual([long.soundId])
  })

  it('wants a sound, a size, how far strokes vary, or any of them together', async () => {
    const { host } = await setup()
    expect(await refusal(host, 'set_brush')).toBe('Give a soundId, rows, vary, or any of them together.')
  })

  it('refuses a sound that is not there, and changes nothing', async () => {
    const { host } = await setup()
    expect(await refusal(host, 'set_brush', { soundId: 12345, rows: 4 })).toContain('There is no sound 12345')
    expect(host.page.brush).toBeNull()
    expect(host.page.brushRows).toBe(DEFAULT_STROKE_ROWS)
    expect(host.page.tool).toBe('select')
  })

  it('refuses a brush size outside 1 to the largest', async () => {
    const { host } = await setup()
    for (const rows of [0, MAX_STROKE_ROWS + 1, 2.5]) {
      expect(await refusal(host, 'set_brush', { rows })).toContain('rows')
    }
    expect(host.page.brushRows).toBe(DEFAULT_STROKE_ROWS)
  })

  it('paints nothing', async () => {
    const { host, long } = await setup()
    await call(host, 'set_brush', { soundId: long.soundId, rows: 3 })
    expect(host.arrangement.snapshot.strokes).toEqual([])
    expect(host.arrangement.snapshot.sounds).toEqual([])
  })
})

describe('strokes that vary from their sound', () => {
  it('lays every sound as it is listed while every kind of Vary is at 0', async () => {
    const { host, long } = await setup()
    expect(host.state().vary).toEqual(NO_VARY)
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 4 }])
    expect(stroke.variant).toBeUndefined()
    expect(stored(host, stroke.strokeId).variant).toBeUndefined()
  })

  it('set_brush sets how far a new stroke is from its sound kind by kind, alone or with the brush', async () => {
    const { host, long } = await setup()
    expect((await call(host, 'set_brush', { vary: { touch: 40 } })).vary).toEqual({ ...NO_VARY, touch: 40 })
    // A kind left out stays where it is.
    expect((await call(host, 'set_brush', { vary: { chords: 30, speed: 5 } })).vary).toEqual({ chords: 30, speed: 5, pattern: 0, touch: 40 })
    expect(host.state().vary).toEqual({ chords: 30, speed: 5, pattern: 0, touch: 40 })
    expect(host.state().brush).toBeNull()
    // An amount is a step of five.
    expect((await call(host, 'set_brush', { vary: { pattern: 12 } })).vary.pattern).toBe(10)
    const picked = await call(host, 'set_brush', { soundId: long.soundId, vary: { chords: 0, speed: 0, pattern: 0, touch: 0 } })
    expect(picked.vary).toEqual(NO_VARY)
    expect(picked.brush.soundId).toBe(long.soundId)
    expect(await refusal(host, 'set_brush', {})).toContain('Give a soundId, rows, vary')
    expect(await refusal(host, 'set_brush', { vary: {} })).toContain('Give a soundId, rows, vary')
    expect(await refusal(host, 'set_brush', { vary: { touch: 101 } })).toContain('touch')
    expect(await refusal(host, 'set_brush', { vary: { loudness: 10 } })).toContain('loudness')
    expect(await refusal(host, 'set_brush', { vary: 40 })).toContain('vary')
  })

  it('gives each stroke of a factory sound a variant of its own, named by seed and per cent of each kind, and keeps it', async () => {
    const { host, long, other } = await setup()
    await call(host, 'set_brush', { vary: { chords: 20, touch: 30 } })
    const painted = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 4 },
      { soundId: long.soundId, startSec: 8, durationSec: 4 },
      { soundId: other.soundId, startSec: 16, durationSec: 4 },
    ])
    for (const stroke of painted) {
      expect(stroke.variant).toMatchObject({ chords: 20, speed: 0, pattern: 0, touch: 30 })
      expect(stroke.variant.seed).toBeGreaterThanOrEqual(1)
    }
    expect(painted[0].variant.seed).not.toBe(painted[1].variant.seed)
    // The stroke is its sound's: the sound it names is the one asked for, and the mixer has one strip for it.
    expect(painted.map((stroke) => stroke.soundId)).toEqual([long.soundId, long.soundId, other.soundId])
    expect(host.arrangement.snapshot.sounds.map((sound) => sound.sampleId).sort()).toEqual(
      [long.soundId, other.soundId].sort(),
    )
    const { strokes } = await call(host, 'list_strokes')
    expect((strokes as Row[]).map((stroke) => stroke.variant)).toEqual(painted.map((stroke) => stroke.variant))
    // An edit leaves the variant where it is.
    const moved = await update(host, painted[0].strokeId, { startSec: 2 })
    expect(moved.variant).toEqual(painted[0].variant)
    // Vary turned down: what is there stays, what comes is the sound as listed.
    await call(host, 'set_brush', { vary: { chords: 0, touch: 0 } })
    const [plain] = await paint(host, [{ soundId: long.soundId, startSec: 24, durationSec: 4 }])
    expect(plain.variant).toBeUndefined()
    expect(stored(host, painted[0].strokeId).variant).toBeDefined()
  })

  it('says what a variant plays where it plays something else: another chord, another speed, rests', async () => {
    const { host } = await setup()
    const { sounds } = await call(host, 'list_sounds', { source: 'factory' })
    await call(host, 'set_brush', { vary: { chords: 100, speed: 100, pattern: 100, touch: 100 } })
    const painted = await paint(
      host,
      (sounds as Row[]).slice(0, 12).map((sound, index) => ({ soundId: sound.soundId, startSec: index * 2, durationSec: 2 })),
    )
    const told = painted.map((stroke) => stroke.variant.plays).filter((plays) => plays !== undefined)
    // Of twelve sounds as far from themselves as they go, some play another chord or speed or rest a note, and say so in numbers.
    expect(told.length).toBeGreaterThan(0)
    const known = ['chordSteps', 'notesAnOctaveAway', 'speed', 'rests', 'notesSwapped', 'takenUpLaterSec']
    for (const plays of told) {
      expect(Object.keys(plays).length).toBeGreaterThan(0)
      for (const [name, value] of Object.entries(plays)) {
        expect(known).toContain(name)
        expect(typeof value).toBe('number')
      }
    }
  })

  it('is the same variants for the same piece, whoever asks', async () => {
    const lay = async () => {
      const { host, long } = await setup()
      host.arrangement.setSeed(20261004)
      await call(host, 'set_brush', { vary: { pattern: 25, touch: 25 } })
      const painted = await paint(host, [
        { soundId: long.soundId, startSec: 0, durationSec: 4 },
        { soundId: long.soundId, startSec: 8, durationSec: 4 },
      ])
      return painted.map((stroke) => stroke.variant)
    }
    expect(await lay()).toEqual(await lay())
  })

  it('vary_strokes gives strokes another variant of their sound, in one undo step, and says what each plays', async () => {
    const { host, long, other } = await setup({ library: [{ id: 7, name: 'Rain', url: '/samples/rain.wav' }] })
    await call(host, 'set_brush', { vary: { chords: 40, speed: 25, pattern: 50, touch: 50 } })
    const painted = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 4 },
      { soundId: long.soundId, startSec: 8, durationSec: 4 },
      { soundId: other.soundId, startSec: 16, durationSec: 4 },
      { soundId: 7, startSec: 24, durationSec: 4 },
    ])
    const [first, second, third, rain] = painted.map((stroke) => stroke.strokeId)
    const before = painted.map((stroke) => stored(host, stroke.strokeId).variant)
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'vary_strokes', { strokeIds: [first, third, rain, first] })
    // In the order they were named, each once; the file plays as it is and says why.
    expect((result.varied as Row[]).map((stroke) => stroke.strokeId)).toEqual([first, third])
    expect(result.unchanged).toEqual([{ strokeId: rain, name: 'Rain', why: 'It is not of a factory sound: a made sound, a file or a take plays as it is.' }])
    for (const stroke of result.varied as Row[]) expect(stroke.variant).toMatchObject({ chords: 40, speed: 25, pattern: 50, touch: 50 })
    expect(stored(host, first).variant).not.toBe(before[0])
    expect(stored(host, third).variant).not.toBe(before[2])
    // Never the one another stroke of the sound plays, and the stroke left out keeps its own.
    expect(stored(host, first).variant).not.toBe(before[1])
    expect(stored(host, second).variant).toBe(before[1])
    expect(stored(host, rain).variant).toBeUndefined()
    // One step, however many strokes: undo puts every one back.
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    expect(host.arrangement.undoLabel).toBe('Vary again')
    await call(host, 'undo')
    expect(painted.map((stroke) => stored(host, stroke.strokeId).variant)).toEqual(before)
    // Asked again and again, a stroke goes on to the next: never one it had.
    const through = new Set([before[0]])
    for (let n = 0; n < 6; n += 1) {
      await call(host, 'vary_strokes', { strokeIds: [first] })
      through.add(stored(host, first).variant)
    }
    expect(through.size).toBe(7)
    expect(await refusal(host, 'vary_strokes', { strokeIds: ['nothing'] })).toContain('There is no stroke "nothing"')
    expect(await refusal(host, 'vary_strokes', { strokeIds: [] })).toContain('strokeIds')
  })

  it('vary_strokes varies a stroke laid as listed, at the amounts Vary opens at while Vary is at 0', async () => {
    const { host, long } = await setup()
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 4 }])
    expect(stroke.variant).toBeUndefined()
    const { varied } = await call(host, 'vary_strokes', { strokeIds: [stroke.strokeId] })
    expect(varied[0].variant).toMatchObject({ chords: 40, speed: 25, pattern: 50, touch: 50 })
    // Nothing that only a file is: no step is taken where no stroke took a variant.
    const steps = host.arrangement.undoSteps.length
    host.arrangement.commit(
      host.arrangement.strokes.map((each) => ({ ...each, sampleId: 7 })),
      'Edit stroke',
    )
    const none = await call(host, 'vary_strokes', { strokeIds: [stroke.strokeId] })
    expect(none.varied).toEqual([])
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
  })

  it('vary_strokes renders the variant before the stroke takes it, and leaves a stroke changed meanwhile as it is', async () => {
    const { host, long } = await setup()
    await call(host, 'set_brush', { vary: { chords: 40, touch: 50 } })
    const [stroke, second] = await paint(host, [
      { soundId: long.soundId, startSec: 0, durationSec: 4 },
      { soundId: long.soundId, startSec: 8, durationSec: 4 },
    ])
    const before = stored(host, stroke.strokeId).variant
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    let rendered = () => {}
    const rendering = new Promise<void>((resolve) => {
      rendered = resolve
    })
    const asked: number[] = []
    host.loadSample = async (id) => {
      asked.push(id)
      await rendering
      return null
    }
    const varying = runTool(host, 'vary_strokes', { strokeIds: [stroke.strokeId, second.strokeId] }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    // Still what it played: the audio is not there yet.
    expect(stored(host, stroke.strokeId).variant).toBe(before)
    expect(asked).toHaveLength(2)
    // Meanwhile the person takes the second stroke off.
    host.arrangement.commit(
      host.arrangement.strokes.filter((each) => each.id !== second.strokeId),
      'Delete stroke',
    )
    rendered()
    const outcome = await varying
    if (!outcome.ok) throw new Error(outcome.error)
    const result = outcome.result as Row
    expect((result.varied as Row[]).map((each) => each.strokeId)).toEqual([stroke.strokeId])
    expect(asked).toContain(stored(host, stroke.strokeId).variant)
    expect(result.unchanged).toEqual([
      { strokeId: second.strokeId, name: second.name, why: 'It was changed or taken off the field while its variant was rendered.' },
    ])
  })

  it('never takes a variant for a sound: a variant is laid, not asked for by id', async () => {
    const { host, long } = await setup()
    await call(host, 'set_brush', { vary: { touch: 30 } })
    const [stroke] = await paint(host, [{ soundId: long.soundId, startSec: 0, durationSec: 4 }])
    const variant = stored(host, stroke.strokeId).variant
    expect(variant).toBeDefined()
    expect(await refusal(host, 'add_strokes', { strokes: [{ soundId: variant, startSec: 8 }] })).toContain('There is no sound')
    expect(await refusal(host, 'set_brush', { soundId: variant })).toContain('There is no sound')
  })
})

describe('strokes that take chords in turn', () => {
  /** Every chord a step can say: three either way of the sound's own. */
  const REACH = [-3, -2, -1, 0, 1, 2, 3]

  /** Whether a sound can be put on each of these chords, as steps from its own. */
  function takes(sound: Row, steps: number[]): boolean {
    return steps.every((step) => chordChoices(sound.soundId).includes(step))
  }

  /**
   * A page for chords. `pad` and `other` are factory sounds that can each be
   * put a third up (2), a fourth up (3) and a fourth down (-3); `out` is a
   * chord in reach that `pad` cannot be put on and `other` can. `fixed` is a
   * factory sound made of another sound's audio, which has no chord to move,
   * and sound 7 is a file, Rain, which has none either.
   */
  async function chordSetup() {
    const host = createTestHost({ library: [{ id: 7, name: 'Rain', url: '/samples/rain.wav' }] })
    const sounds = (await call(host, 'list_sounds', { source: 'factory' })).sounds as Row[]
    const pad = sounds.find((sound) => takes(sound, [-3, 2, 3]) && !takes(sound, REACH))
    const out = pad && REACH.find((step) => !takes(pad, [step]))
    const other = sounds.find((sound) => sound !== pad && out !== undefined && takes(sound, [-3, 2, 3, out]))
    const fixed = sounds.find((sound) => chordChoices(sound.soundId).length === 0)
    if (!pad || out === undefined || !other || !fixed) throw new Error('the factory bank has no sounds of the chords these tests set')
    return { host, sounds, pad, other, fixed, out }
  }

  /** One stroke of the pad, 0 to 4 s. */
  async function one() {
    const context = await chordSetup()
    const [stroke] = await paint(context.host, [{ soundId: context.pad.soundId, startSec: 0, durationSec: 4 }])
    return { ...context, id: stroke.strokeId as string }
  }

  /** The chords of a sound by name in the key the piece is in, as the tools say them. */
  function named(host: TestHost, sound: Row, steps: number[]): string[] {
    return steps.map((step) => chordNameOf(sound.soundId, step, factoryShift(host.state().scale)) as string)
  }

  /** Sets chords on one stroke and gives back how the answer describes them. */
  async function set(host: TestHost, strokeId: string, args: Row): Promise<Row> {
    const result = await call(host, 'set_stroke_chords', { strokeIds: [strokeId], ...args })
    expect(result.unchanged).toEqual([])
    return result.strokes[0].chords
  }

  it('set_stroke_chords gives strokes chords to take in turn, in one undo step, and says what each plays', async () => {
    const { host, pad, other } = await chordSetup()
    const painted = await paint(host, [
      { soundId: pad.soundId, startSec: 0, durationSec: 4 },
      { soundId: pad.soundId, startSec: 8, durationSec: 4 },
      { soundId: other.soundId, startSec: 16, durationSec: 4 },
    ])
    const [first, second, third] = painted.map((stroke) => stroke.strokeId)
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'set_stroke_chords', { strokeIds: [third, first, third], steps: [0, 2, 3], every: 2 })
    // In the order they were named, each once.
    expect((result.strokes as Row[]).map((stroke) => stroke.strokeId)).toEqual([third, first])
    expect(result.unchanged).toEqual([])
    // Each says its chords as steps and by name in the piece's key, how many passes each lasts, and the one this pass is on.
    const [ofOther, ofPad] = (result.strokes as Row[]).map((stroke) => stroke.chords)
    expect(ofOther).toEqual({ steps: [0, 2, 3], names: named(host, other, [0, 2, 3]), everyPasses: 2, onThisPass: named(host, other, [0])[0] })
    expect(ofPad).toEqual({ steps: [0, 2, 3], names: named(host, pad, [0, 2, 3]), everyPasses: 2, onThisPass: named(host, pad, [0])[0] })
    // A name is a chord of the key (Dm, F, G), not the step in words, and three chords are three of them.
    for (const name of ofPad.names) expect(name).toMatch(/^[A-G]/)
    expect(new Set(ofPad.names).size).toBe(3)
    // The stroke keeps them as steps and passes, and is otherwise as it was laid; the one left out has none.
    expect(stored(host, first).chords).toEqual({ steps: [0, 2, 3], every: 2 })
    expect(stored(host, third).chords).toEqual({ steps: [0, 2, 3], every: 2 })
    expect(stored(host, first)).toMatchObject({ sampleId: pad.soundId, startSec: 0, durationSec: 4 })
    expect(stored(host, first).variant).toBeUndefined()
    expect(stored(host, second).chords).toBeUndefined()
    // One step, however many strokes: undo puts every one back.
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    expect(host.arrangement.undoLabel).toBe('Set chords')
    await call(host, 'undo')
    expect(painted.map((stroke) => stored(host, stroke.strokeId).chords)).toEqual([undefined, undefined, undefined])
    await call(host, 'redo')
    expect(stored(host, first).chords).toEqual({ steps: [0, 2, 3], every: 2 })
  })

  it('set_stroke_chords lasts each chord four passes unless it is told how many', async () => {
    const { host, id } = await one()
    expect((await set(host, id, { steps: [0, 2] })).everyPasses).toBe(4)
    expect(stored(host, id).chords).toEqual({ steps: [0, 2], every: 4 })
    // Any whole number of passes from 1 to 64, not only the ones the menu offers.
    for (const every of [1, 3, 64]) {
      expect((await set(host, id, { steps: [0, 2], every })).everyPasses).toBe(every)
      expect(stored(host, id).chords).toEqual({ steps: [0, 2], every })
    }
    // Up to eight chords, and one may come back among them.
    const eight = [0, 2, 0, 3, 0, 2, 0, -3]
    expect((await set(host, id, { steps: eight })).steps).toEqual(eight)
    expect(stored(host, id).chords).toEqual({ steps: eight, every: 4 })
  })

  it('set_stroke_chords holds a stroke on one chord: one step, or the same step all through', async () => {
    const { host, pad, id } = await one()
    // Held, there are no passes to count: the answer names the chord and no more.
    expect(await set(host, id, { steps: [2] })).toEqual({ steps: [2], names: named(host, pad, [2]) })
    expect(stored(host, id).chords).toEqual({ steps: [2], every: 1 })
    expect(host.arrangement.undoLabel).toBe('Set chords')
    // How many passes says nothing of one chord.
    await set(host, id, { steps: [3], every: 8 })
    expect(stored(host, id).chords).toEqual({ steps: [3], every: 1 })
    // The same chord all through is that chord held.
    expect(await set(host, id, { steps: [-3, -3, -3], every: 8 })).toEqual({ steps: [-3], names: named(host, pad, [-3]) })
    expect(stored(host, id).chords).toEqual({ steps: [-3], every: 1 })
  })

  it('set_stroke_chords takes the chords off: with the sound’s own chord alone, with no steps, or with neither steps nor random', async () => {
    const { host, id } = await one()
    for (const off of [{ steps: [0] }, { steps: [0, 0], every: 2 }, { steps: [] }, {}, { random: false }]) {
      await set(host, id, { steps: [0, 2, 3] })
      expect(stored(host, id).chords).toEqual({ steps: [0, 2, 3], every: 4 })
      const steps = host.arrangement.undoSteps.length
      const result = await call(host, 'set_stroke_chords', { strokeIds: [id], ...off })
      // The stroke is back on its one chord, and says nothing of chords.
      expect(stored(host, id).chords).toBeUndefined()
      expect((result.strokes as Row[]).map((stroke) => stroke.strokeId)).toEqual([id])
      expect(result.strokes[0]).not.toHaveProperty('chords')
      expect(result.unchanged).toEqual([])
      expect(host.arrangement.undoSteps.length).toBe(steps + 1)
      expect(host.arrangement.undoLabel).toBe('Take chords off')
    }
    // A stroke that has none loses nothing: no step is taken.
    const steps = host.arrangement.undoSteps.length
    await call(host, 'set_stroke_chords', { strokeIds: [id] })
    await call(host, 'set_stroke_chords', { strokeIds: [id], steps: [0] })
    expect(host.arrangement.undoSteps.length).toBe(steps)
    // Undo brings back the chords that were taken off.
    await call(host, 'undo')
    expect(stored(host, id).chords).toEqual({ steps: [0, 2, 3], every: 4 })
  })

  it('set_stroke_chords counts the steps from the sound’s own chord for a stroke whose variant is on another', async () => {
    const { host, pad } = await chordSetup()
    // Vary at its most in chords: a stroke is laid on a chord its seed drew.
    await call(host, 'set_brush', { vary: { chords: 100, touch: 50 } })
    const painted = await paint(
      host,
      Array.from({ length: 6 }, (_, index) => ({ soundId: pad.soundId, startSec: index * 4, durationSec: 4 })),
    )
    const moved = painted.find((stroke) => stroke.variant.plays?.chordSteps)
    if (!moved) throw new Error('of six variants at the most of chords none is on another chord')
    const id = moved.strokeId as string
    const variant = stored(host, id).variant
    // Step 0 is the sound's chord, which this stroke is not on: it is held there.
    expect(await set(host, id, { steps: [0] })).toEqual({ steps: [0], names: named(host, pad, [0]) })
    expect(stored(host, id).chords).toEqual({ steps: [0], every: 1 })
    // The chord its variant drew is the one it is on anyway: held there is no chords at all.
    const result = await call(host, 'set_stroke_chords', { strokeIds: [id], steps: [moved.variant.plays.chordSteps] })
    expect(result.unchanged).toEqual([])
    expect(stored(host, id).chords).toBeUndefined()
    // Chords are said beside the variant, which the stroke keeps all the while.
    await set(host, id, { steps: [0, 2] })
    expect(stored(host, id).variant).toBe(variant)
    expect(strokeAudioIds(stored(host, id)).map((sampleId) => variantOf(sampleId)?.chord)).toEqual([0, 2])
  })

  it('set_stroke_chords with random draws four chords nobody chose, from the sound’s own, the same for the same seed and stroke', async () => {
    const { host, pad, id } = await one()
    const draw = async (extra: Row = {}) => {
      const said = await set(host, id, { random: true, ...extra })
      const kept = stored(host, id).chords as { steps: number[]; every: number }
      expect(said.steps).toEqual(kept.steps)
      return kept
    }
    const first = await draw()
    expect(first.steps).toHaveLength(4)
    expect(first.every).toBe(4)
    // It comes in as it was laid, on chords its sound can be put on, never one twice running, and comes round to its start by another.
    expect(first.steps[0]).toBe(0)
    expect(takes(pad, first.steps)).toBe(true)
    first.steps.forEach((step, index) => expect(step).not.toBe(first.steps[(index + 1) % first.steps.length]))
    expect(host.arrangement.undoLabel).toBe('Set chords')
    // Asked again it is drawn from the seed, the stroke and the chords it now takes: the same presses draw the same chords.
    const second = await draw()
    await call(host, 'set_stroke_chords', { strokeIds: [id] })
    expect(await draw()).toEqual(first)
    expect(await draw()).toEqual(second)
    // Each lasts as many passes as the call says.
    expect((await draw({ every: 2 })).every).toBe(2)
    // Another seed is another draw: eight seeds do not all draw one pattern.
    const drawn = new Set<string>()
    for (const seed of [1, 2, 3, 4, 5, 6, 7, 8]) {
      await call(host, 'set_seed', { seed })
      await call(host, 'set_stroke_chords', { strokeIds: [id] })
      drawn.add((await draw()).steps.join(' '))
    }
    expect(drawn.size).toBeGreaterThan(1)
  })

  it('set_stroke_chords with random never draws the chords a stroke has: asked again, it takes others', async () => {
    const { host, id } = await one()
    // A stroke of a known id, so that what is drawn is the same on every run. A draw is seeded by the chords the
    // stroke has: left on a draw that came out as those very chords, it would draw them on every call after.
    // With each of these seeds the first draw of the second press is the chords of the first, and is drawn again.
    host.arrangement.commit(
      host.arrangement.strokes.map((stroke) => (stroke.id === id ? { ...stroke, id: 'drone' } : stroke)),
      'Paint stroke',
    )
    for (const seed of [262, 293, 321, 508, 703]) {
      await call(host, 'set_seed', { seed })
      await call(host, 'set_stroke_chords', { strokeIds: ['drone'] })
      for (let press = 1; press <= 12; press += 1) {
        const had = stored(host, 'drone').chords
        const steps = host.arrangement.undoSteps.length
        await call(host, 'set_stroke_chords', { strokeIds: ['drone'], random: true })
        expect(stored(host, 'drone').chords, `seed ${seed}, press ${press}`).not.toEqual(had)
        expect(host.arrangement.undoSteps.length, `seed ${seed}, press ${press}`).toBe(steps + 1)
      }
    }
  })

  it('set_stroke_chords leaves a stroke whose sound has no chord to move as it is, says why, and gives the others theirs', async () => {
    const { host, pad, fixed } = await chordSetup()
    const painted = await paint(host, [
      { soundId: 7, startSec: 0, durationSec: 4 },
      { soundId: pad.soundId, startSec: 8, durationSec: 4 },
      { soundId: fixed.soundId, startSec: 16, durationSec: 4 },
    ])
    const [rain, first, made] = painted.map((stroke) => stroke.strokeId)
    const unchanged = [
      { strokeId: rain, name: 'Rain', why: '"Rain" is audio: only factory sounds have chords to change.' },
      { strokeId: made, name: fixed.name, why: `"${fixed.name}" is made of another sound's audio and has no chord to move.` },
    ]
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'set_stroke_chords', { strokeIds: [rain, first, made], steps: [0, 2] })
    expect((result.strokes as Row[]).map((stroke) => stroke.strokeId)).toEqual([first])
    expect(result.unchanged).toEqual(unchanged)
    expect(stored(host, first).chords).toEqual({ steps: [0, 2], every: 4 })
    expect(stored(host, rain).chords).toBeUndefined()
    expect(stored(host, made).chords).toBeUndefined()
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    // Random has nothing to draw from for them either, and says the same.
    const drawn = await call(host, 'set_stroke_chords', { strokeIds: [rain, first, made], random: true })
    expect((drawn.strokes as Row[]).map((stroke) => stroke.strokeId)).toEqual([first])
    expect(drawn.strokes[0].chords.steps).toHaveLength(4)
    expect(drawn.unchanged).toEqual(unchanged)
    // No step is taken where no stroke took chords.
    const before = host.arrangement.undoSteps.length
    const none = await call(host, 'set_stroke_chords', { strokeIds: [rain, made], steps: [2] })
    expect(none.strokes).toEqual([])
    expect(none.unchanged).toEqual(unchanged)
    expect(host.arrangement.undoSteps.length).toBe(before)
  })

  it('set_stroke_chords leaves a stroke off a chord its sound cannot be put on, and names the ones it can take', async () => {
    const { host, pad, other, out } = await chordSetup()
    const [stroke, second] = await paint(host, [
      { soundId: pad.soundId, startSec: 0, durationSec: 4 },
      { soundId: other.soundId, startSec: 8, durationSec: 4 },
    ])
    const result = await call(host, 'set_stroke_chords', { strokeIds: [stroke.strokeId, second.strokeId], steps: [0, out] })
    // The other sound can be put there, and is.
    expect((result.strokes as Row[]).map((each) => each.strokeId)).toEqual([second.strokeId])
    expect(stored(host, second.strokeId).chords).toEqual({ steps: [0, out], every: 4 })
    // The pad takes none of the chords asked, and is told each chord it can take, as a step and by name.
    const can = chordChoices(pad.soundId)
    const canTake = can.map((step, index) => `${step} (${named(host, pad, can)[index]})`).join(', ')
    expect(result.unchanged).toEqual([
      {
        strokeId: stroke.strokeId,
        name: pad.name,
        why: `"${pad.name}" cannot be put ${chordStepWords(out)} (${out}): its sound can take ${canTake}.`,
      },
    ])
    expect(can).not.toContain(out)
    expect(can.length).toBeGreaterThan(1)
    expect(stored(host, stroke.strokeId).chords).toBeUndefined()
    // Any of those it takes.
    await set(host, stroke.strokeId, { steps: can })
    expect(stored(host, stroke.strokeId).chords).toEqual({ steps: can, every: 4 })
  })

  it('set_stroke_chords lets a stroke keep a chord its sound is no longer offered where the library still plays it, and changes its other turns', async () => {
    const { host, pad } = await chordSetup()
    const [stroke, beside] = await paint(host, [
      { soundId: pad.soundId, startSec: 0, durationSec: 4 },
      { soundId: pad.soundId, startSec: 8, durationSec: 4 },
    ])
    // The stroke is put a fourth up while its sound is offered that, and then the library offers it no more.
    await set(host, stroke.strokeId, { steps: [3, 2] })
    dropped.add(3)
    expect(chordChoices(pad.soundId)).not.toContain(3)
    const result = await call(host, 'set_stroke_chords', { strokeIds: [stroke.strokeId, beside.strokeId], steps: [-3, 3, 2, 3], every: 2 })
    // The stroke that is on it keeps it, by name, on whichever turns, and takes the turns around it.
    expect((result.strokes as Row[]).map((each) => each.strokeId)).toEqual([stroke.strokeId])
    expect(result.strokes[0].chords).toMatchObject({ steps: [-3, 3, 2, 3], names: named(host, pad, [-3, 3, 2, 3]), everyPasses: 2 })
    expect(stored(host, stroke.strokeId).chords).toEqual({ steps: [-3, 3, 2, 3], every: 2 })
    // The stroke of the same sound beside it is not on it, and is not given it.
    expect((result.unchanged as Row[]).map((each) => each.strokeId)).toEqual([beside.strokeId])
    expect(result.unchanged[0].why).toContain(`cannot be put ${chordStepWords(3)} (3)`)
    expect(stored(host, beside.strokeId).chords).toBeUndefined()
    // Once none of its turns is on it, it is not given it again.
    await set(host, stroke.strokeId, { steps: [2, -3] })
    const back = await call(host, 'set_stroke_chords', { strokeIds: [stroke.strokeId], steps: [3, -3] })
    expect(back.strokes).toEqual([])
    expect(back.unchanged[0].why).toContain(`cannot be put ${chordStepWords(3)} (3)`)
    expect(stored(host, stroke.strokeId).chords).toEqual({ steps: [2, -3], every: 4 })
    // An undo brings it back.
    await call(host, 'undo', {})
    expect(stored(host, stroke.strokeId).chords).toEqual({ steps: [-3, 3, 2, 3], every: 2 })
  })

  it('set_stroke_chords leaves a stroke as it is where a chord it is on is one the library cannot put its sound on', async () => {
    const { host, pad, out } = await chordSetup()
    const [stroke] = await paint(host, [{ soundId: pad.soundId, startSec: 0, durationSec: 4 }])
    // As a piece written by hand has it: that turn plays the sound's own chord under another name.
    host.arrangement.commit(
      host.arrangement.strokes.map((each) => (each.id === stroke.strokeId ? { ...each, chords: { steps: [out, 2], every: 4 } } : each)),
      'Open a saved piece',
    )
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'set_stroke_chords', { strokeIds: [stroke.strokeId], steps: [out, 3] })
    expect(result.strokes).toEqual([])
    expect(result.unchanged[0].why).toContain(`cannot be put ${chordStepWords(out)} (${out})`)
    expect(stored(host, stroke.strokeId).chords).toEqual({ steps: [out, 2], every: 4 })
    expect(host.arrangement.undoSteps.length).toBe(steps)
    // With that turn on a chord the sound is offered, it takes them.
    await set(host, stroke.strokeId, { steps: [-3, 3] })
    expect(stored(host, stroke.strokeId).chords).toEqual({ steps: [-3, 3], every: 4 })
  })

  it('set_stroke_chords gives the strokes asked first theirs where the piece would hold more chords of sounds than it may', async () => {
    const { host, sounds } = await chordSetup()
    // Four chords are four sounds to hold, the sound's own among them: a stroke more than the piece has room for.
    const pads = sounds.filter((sound) => takes(sound, [-3, 2, 3])).slice(0, MAX_CHORD_SOUNDS / 4 + 1)
    expect(pads).toHaveLength(MAX_CHORD_SOUNDS / 4 + 1)
    const painted = await paint(
      host,
      pads.map((sound, index) => ({ soundId: sound.soundId, startSec: index * 2, durationSec: 2 })),
    )
    const ids = painted.map((stroke) => stroke.strokeId as string)
    const last = ids[ids.length - 1]
    const result = await call(host, 'set_stroke_chords', { strokeIds: ids, steps: [0, 2, 3, -3] })
    expect((result.strokes as Row[]).map((stroke) => stroke.strokeId)).toEqual(ids.slice(0, -1))
    expect(result.unchanged).toEqual([
      {
        strokeId: last,
        name: pads[pads.length - 1].name,
        why: `The piece holds as many chords of sounds as it may (${MAX_CHORD_SOUNDS}): take chords off another stroke first.`,
      },
    ])
    expect(stored(host, last).chords).toBeUndefined()
    // With the chords off another stroke there is room for its own.
    await call(host, 'set_stroke_chords', { strokeIds: [ids[0]] })
    await set(host, last, { steps: [0, 2, 3, -3] })
    expect(stored(host, last).chords).toEqual({ steps: [0, 2, 3, -3], every: 4 })
  })

  it('set_stroke_chords refuses what it cannot set, and sets nothing', async () => {
    const { host, id } = await one()
    const steps = host.arrangement.undoSteps.length
    const refused = (args: Row) => refusal(host, 'set_stroke_chords', args)
    expect(await refused({ strokeIds: ['nothing'], steps: [0, 2] })).toContain('There is no stroke "nothing"')
    // One stroke that is not there refuses the call for the ones that are.
    expect(await refused({ strokeIds: [id, 'nothing'], steps: [0, 2] })).toContain('There is no stroke "nothing"')
    expect(await refused({ strokeIds: [], steps: [0, 2] })).toContain('strokeIds')
    expect(await refused({ steps: [0, 2] })).toContain('strokeIds')
    // A step is a whole number from a fourth down to a fourth up.
    for (const step of [4, -4, 1.5, 'up']) {
      const error = await refused({ strokeIds: [id], steps: [0, step] })
      expect(error).toContain('do not fit set_stroke_chords')
      expect(error).toContain('steps[1]')
    }
    // Eight chords at the most.
    expect(await refused({ strokeIds: [id], steps: [0, 2, 0, 2, 0, 2, 0, 2, 0] })).toContain('steps expected at most 8 items')
    // A chord lasts a whole number of passes, 1 to 64.
    for (const every of [0, 65, 2.5, -4]) {
      const error = await refused({ strokeIds: [id], steps: [0, 2], every })
      expect(error).toContain('do not fit set_stroke_chords')
      expect(error).toContain('every')
    }
    // Chords are said or drawn.
    expect(await refused({ strokeIds: [id], steps: [0, 2], random: true })).toBe('Give steps or random, not both.')
    expect(stored(host, id).chords).toBeUndefined()
    expect(host.arrangement.undoSteps.length).toBe(steps)
  })

  it('set_stroke_chords renders the audio of each chord before the stroke takes them, and leaves a stroke changed meanwhile as it is', async () => {
    const { host, pad, other } = await chordSetup()
    const [stroke, second] = await paint(host, [
      { soundId: pad.soundId, startSec: 0, durationSec: 4 },
      { soundId: other.soundId, startSec: 8, durationSec: 4 },
    ])
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    let rendered = () => {}
    const rendering = new Promise<void>((resolve) => {
      rendered = resolve
    })
    const asked: number[] = []
    host.loadSample = async (sampleId) => {
      asked.push(sampleId)
      await rendering
      return null
    }
    const setting = runTool(host, 'set_stroke_chords', { strokeIds: [stroke.strokeId, second.strokeId], steps: [0, 2, 3] }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    // Still on its one chord: the audio is not there yet.
    expect(stored(host, stroke.strokeId).chords).toBeUndefined()
    // A chord is audio of its own, the sound put on that chord. The sound's own chord is the sound, which is there.
    expect(asked).toEqual([
      variantOnChord(pad.soundId, undefined, 2),
      variantOnChord(pad.soundId, undefined, 3),
      variantOnChord(other.soundId, undefined, 2),
      variantOnChord(other.soundId, undefined, 3),
    ])
    expect(asked.map((sampleId) => variantOf(sampleId)?.chord)).toEqual([2, 3, 2, 3])
    // Meanwhile the person takes the second stroke off.
    host.arrangement.commit(
      host.arrangement.strokes.filter((each) => each.id !== second.strokeId),
      'Delete stroke',
    )
    rendered()
    const outcome = await setting
    if (!outcome.ok) throw new Error(outcome.error)
    const result = outcome.result as Row
    expect((result.strokes as Row[]).map((each) => each.strokeId)).toEqual([stroke.strokeId])
    expect(stored(host, stroke.strokeId).chords).toEqual({ steps: [0, 2, 3], every: 4 })
    // What was rendered is what the stroke now plays.
    expect(strokeAudioIds(stored(host, stroke.strokeId))).toEqual([pad.soundId, asked[0], asked[1]])
    expect(result.unchanged).toEqual([
      {
        strokeId: second.strokeId,
        name: second.name,
        why: 'It was changed or taken off the field while the audio of its chords was rendered.',
      },
    ])
  })

  it('set_stroke_chords sets none on a piece that took the field while the chords were rendered', async () => {
    const { host, id } = await one()
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    let rendered = () => {}
    const rendering = new Promise<void>((resolve) => {
      rendered = resolve
    })
    host.loadSample = async () => {
      await rendering
      return null
    }
    const setting = runTool(host, 'set_stroke_chords', { strokeIds: [id], steps: [0, 2] }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    host.newSession()
    rendered()
    expect(await setting).toEqual({ ok: false, error: 'Another piece took the field while this was read, so no chords were set.' })
    // The new piece is as it was started.
    expect(host.arrangement.snapshot.strokes).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('list_strokes says the chords a stroke takes in turn and the one the pass is on, and nothing of chords for a stroke that has none', async () => {
    const { host, pad } = await chordSetup()
    const [stroke, plain] = await paint(host, [
      { soundId: pad.soundId, startSec: 0, durationSec: 4 },
      { soundId: pad.soundId, startSec: 8, durationSec: 4 },
    ])
    const listed = async (strokeId: string) =>
      ((await call(host, 'list_strokes')).strokes as Row[]).find((each) => each.strokeId === strokeId) as Row
    expect(await listed(stroke.strokeId)).not.toHaveProperty('chords')
    await set(host, stroke.strokeId, { steps: [0, 2, 3], every: 2 })
    const names = named(host, pad, [0, 2, 3])
    expect((await listed(stroke.strokeId)).chords).toEqual({ steps: [0, 2, 3], names, everyPasses: 2, onThisPass: names[0] })
    expect(await listed(plain.strokeId)).not.toHaveProperty('chords')
    // Two passes on each chord, round and round: the seventh pass is back on the first.
    const turns = [0, 0, 1, 1, 2, 2, 0, 0, 1, 1]
    for (const [index, turn] of turns.entries()) {
      await call(host, 'set_pass', { pass: index + 1 })
      expect((await listed(stroke.strokeId)).chords.onThisPass, `pass ${index + 1}`).toBe(names[turn])
    }
    // An edit leaves the chords where they are.
    const moved = await update(host, stroke.strokeId, { startSec: 2, reversed: true })
    expect(moved.chords.steps).toEqual([0, 2, 3])
    expect(stored(host, stroke.strokeId).chords).toEqual({ steps: [0, 2, 3], every: 2 })
    // Held on one chord it names that chord, and has no passes to count.
    await set(host, stroke.strokeId, { steps: [3] })
    expect((await listed(stroke.strokeId)).chords).toEqual({ steps: [3], names: [names[2]] })
    // With the chords off it says nothing of them again.
    await call(host, 'set_stroke_chords', { strokeIds: [stroke.strokeId] })
    expect(await listed(stroke.strokeId)).not.toHaveProperty('chords')
  })

  it('list_strokes names a stroke’s chords in the key the piece is in', async () => {
    const { host, pad, id } = await one()
    const inC = (await set(host, id, { steps: [0, 2, 3] })).names
    expect(inC).toEqual(named(host, pad, [0, 2, 3]))
    // The key moved up a tone: the steps stay, and every chord is the one a tone above.
    await call(host, 'set_play_tools', { root: 2 })
    const [stroke] = (await call(host, 'list_strokes')).strokes
    expect(stroke.chords.steps).toEqual([0, 2, 3])
    expect(stroke.chords.names).toEqual(named(host, pad, [0, 2, 3]))
    expect(stroke.chords.onThisPass).toBe(stroke.chords.names[0])
    inC.forEach((name: string, index: number) => expect(stroke.chords.names[index]).not.toBe(name))
  })

  it('list_strokes counts the passes of the sound’s own lane where Realign gave it one', async () => {
    const { host, pad, other } = await chordSetup()
    const [, stroke] = await paint(host, [
      { soundId: pad.soundId, startSec: 0, durationSec: 4 },
      { soundId: other.soundId, startSec: 8, durationSec: 4 },
    ])
    await set(host, stroke.strokeId, { steps: [0, 2], every: 1 })
    const names = named(host, other, [0, 2])
    // The second sound used is given a lane longer than the field, so it falls behind the field's passes.
    await call(host, 'set_realign', { every: 'never' })
    const apart: number[] = []
    for (let pass = 1; pass <= 12; pass += 1) {
      await call(host, 'set_pass', { pass })
      const lanes = (await call(host, 'get_state')).realign.lanes as Row[]
      const lane = lanes.find((each) => each.soundId === other.soundId) as Row
      const [, listed] = (await call(host, 'list_strokes')).strokes
      // A chord a pass: the odd passes of its lane on the first, the even ones on the second.
      expect(listed.chords.onThisPass, `pass ${pass}, its lane's pass ${lane.pass}`).toBe(names[(lane.pass - 1) % 2])
      if ((pass - lane.pass) % 2 !== 0) apart.push(pass)
    }
    // On some of those passes the field's own count would have said the other chord.
    expect(apart.length).toBeGreaterThan(0)
  })

  it('every stroke tool says what the field draws of a stroke’s passes: none for a recording, one for a sound that stays, and which sounds where they differ', async () => {
    const { host, pad } = await chordSetup()
    const [stroke, plain, rain] = await paint(host, [
      { soundId: pad.soundId, startSec: 0, durationSec: 4 },
      { soundId: pad.soundId, startSec: 8, durationSec: 4 },
      { soundId: 7, startSec: 16, durationSec: 4 },
    ])
    // A file is a recording and says nothing of passes; a factory sound as laid has the one.
    expect(rain).not.toHaveProperty('differentPasses')
    expect(plain.differentPasses).toEqual({ count: 1 })
    // Four turns and three different passes: the sound's own chord comes twice. The answer of the tool that set them says so.
    const set = await call(host, 'set_stroke_chords', { strokeIds: [stroke.strokeId], steps: [0, 2, 0, 3], every: 2 })
    expect(set.strokes[0].differentPasses).toEqual({ count: 3, sounding: 1, next: 2 })
    const listed = async () => (await call(host, 'list_strokes')).strokes as Row[]
    const of = async (strokeId: string) => (await listed()).find((each) => each.strokeId === strokeId) as Row
    // Counted from 1 as the pips stand: the fifth pass is on the third turn, the first chord again, with the third next.
    for (const [pass, sounding, next] of [[1, 1, 2], [2, 1, 2], [3, 2, 1], [5, 1, 3], [7, 3, 1], [9, 1, 2]]) {
      await call(host, 'set_pass', { pass })
      const told = await of(stroke.strokeId)
      expect(told.differentPasses, `pass ${pass}`).toEqual({ count: 3, sounding, next })
      // The chord its tag names is the one that sounds.
      expect(told.chords.onThisPass, `pass ${pass}`).toBe(told.chords.names[[0, 0, 1, 1, 2, 2, 3, 3][(pass - 1) % 8]])
      // What the field draws is asked of the same function, for every stroke there is.
      for (const each of host.arrangement.snapshot.strokes) {
        const shown = marksOnPass(each, pass - 1)
        expect((await of(each.id)).differentPasses?.count, each.name).toBe(shown?.count)
      }
    }
    // An edit answers with the same words, and held on one chord the stroke plays the same every pass.
    expect((await update(host, stroke.strokeId, { startSec: 2 })).differentPasses).toEqual({ count: 3, sounding: 1, next: 2 })
    await call(host, 'set_stroke_chords', { strokeIds: [stroke.strokeId], steps: [3] })
    expect((await of(stroke.strokeId)).differentPasses).toEqual({ count: 1 })
  })

  it('list_strokes counts a stroke’s different passes on its sound’s own lane where Realign gave it one', async () => {
    const { host, pad, other } = await chordSetup()
    const [, stroke] = await paint(host, [
      { soundId: pad.soundId, startSec: 0, durationSec: 4 },
      { soundId: other.soundId, startSec: 8, durationSec: 4 },
    ])
    await call(host, 'set_stroke_chords', { strokeIds: [stroke.strokeId], steps: [0, 2], every: 1 })
    await call(host, 'set_realign', { every: 'never' })
    const apart: number[] = []
    for (let pass = 1; pass <= 12; pass += 1) {
      await call(host, 'set_pass', { pass })
      const lanes = (await call(host, 'get_state')).realign.lanes as Row[]
      const lane = lanes.find((each) => each.soundId === other.soundId) as Row
      const [, listed] = (await call(host, 'list_strokes')).strokes
      const sounding = ((lane.pass - 1) % 2) + 1
      expect(listed.differentPasses, `pass ${pass}, its lane's pass ${lane.pass}`).toEqual({ count: 2, sounding, next: 3 - sounding })
      if ((pass - lane.pass) % 2 !== 0) apart.push(pass)
    }
    expect(apart.length).toBeGreaterThan(0)
  })

  it('vary_strokes keeps the chords of a stroke, and renders each of them on its new variant', async () => {
    const { host, pad, id } = await one()
    await set(host, id, { steps: [0, 2, 3], every: 2 })
    const names = named(host, pad, [0, 2, 3])
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    const asked: number[] = []
    host.loadSample = async (sampleId) => {
      asked.push(sampleId)
      return null
    }
    const { varied, unchanged } = await call(host, 'vary_strokes', { strokeIds: [id] })
    expect(unchanged).toEqual([])
    // Another variant of the sound, on the chords the stroke had.
    const variant = stored(host, id).variant
    expect(variant).toBeDefined()
    expect(stored(host, id).chords).toEqual({ steps: [0, 2, 3], every: 2 })
    expect(varied[0].variant).toMatchObject({ chords: 40, speed: 25, pattern: 50, touch: 50 })
    expect(varied[0].chords).toEqual({ steps: [0, 2, 3], names, everyPasses: 2, onThisPass: names[0] })
    // Each chord is the new variant put on it, and all three were rendered before the stroke took the variant.
    const audio = strokeAudioIds(stored(host, id))
    expect(audio).toEqual([0, 2, 3].map((step) => variantOnChord(pad.soundId, variant, step)))
    expect(audio.map((sampleId) => variantOf(sampleId)?.chord)).toEqual([0, 2, 3])
    expect([...asked].sort()).toEqual([...audio].sort())
    // Asked again it goes on to the next variant, and still has its chords.
    await call(host, 'vary_strokes', { strokeIds: [id] })
    expect(stored(host, id).variant).not.toBe(variant)
    expect(stored(host, id).chords).toEqual({ steps: [0, 2, 3], every: 2 })
    // With the chords off, the variant stays.
    const again = stored(host, id).variant
    await call(host, 'set_stroke_chords', { strokeIds: [id] })
    expect(stored(host, id).chords).toBeUndefined()
    expect(stored(host, id).variant).toBe(again)
  })

  it('set_stroke_chords leaves a stroke whose chords changed while the audio was rendered: an undo meanwhile is not written back', async () => {
    const { host, id } = await one()
    await set(host, id, { steps: [0, 3], every: 2 })
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    let rendered = () => {}
    const rendering = new Promise<void>((resolve) => {
      rendered = resolve
    })
    host.loadSample = async () => {
      await rendering
      return null
    }
    const setting = runTool(host, 'set_stroke_chords', { strokeIds: [id], steps: [0, 3, 2], every: 2 }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    // Meanwhile the person undoes the chords the stroke had: it is on its own chord again.
    host.arrangement.undo()
    expect(stored(host, id).chords).toBeUndefined()
    const steps = host.arrangement.undoSteps.length
    rendered()
    const outcome = await setting
    if (!outcome.ok) throw new Error(outcome.error)
    const result = outcome.result as Row
    expect(result.strokes).toEqual([])
    expect(result.unchanged).toEqual([
      { strokeId: id, name: stored(host, id).name, why: 'It was changed or taken off the field while the audio of its chords was rendered.' },
    ])
    // The undo stands: nothing was written over it, and no step was added.
    expect(stored(host, id).chords).toBeUndefined()
    expect(host.arrangement.undoSteps.length).toBe(steps)
  })

  it('set_stroke_chords still gives a stroke its chords when only another stroke changed meanwhile', async () => {
    const { host, id, pad } = await one()
    const [other] = await paint(host, [{ soundId: pad.soundId, startSec: 8, durationSec: 4 }])
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    let rendered = () => {}
    const rendering = new Promise<void>((resolve) => {
      rendered = resolve
    })
    host.loadSample = async () => {
      await rendering
      return null
    }
    const setting = runTool(host, 'set_stroke_chords', { strokeIds: [id], steps: [0, 3], every: 2 }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    host.arrangement.commit(
      host.arrangement.strokes.filter((each) => each.id !== (other.strokeId as string)),
      'Delete stroke',
    )
    rendered()
    const outcome = await setting
    if (!outcome.ok) throw new Error(outcome.error)
    expect(stored(host, id).chords).toEqual({ steps: [0, 3], every: 2 })
  })

  it('vary_strokes leaves a stroke that was given other chords while its variant was rendered: the variant on those was never made', async () => {
    const { host, id } = await one()
    await set(host, id, { steps: [0, 3], every: 2 })
    const before = stored(host, id).variant
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    let rendered = () => {}
    const rendering = new Promise<void>((resolve) => {
      rendered = resolve
    })
    const asked: number[] = []
    host.loadSample = async (sampleId) => {
      asked.push(sampleId)
      await rendering
      return null
    }
    const varying = runTool(host, 'vary_strokes', { strokeIds: [id] }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(asked.map((sampleId) => variantOf(sampleId)?.chord)).toEqual([0, 3])
    // Meanwhile the person puts the second turn on another chord.
    host.arrangement.commit(
      host.arrangement.strokes.map((each) => (each.id === id ? withChords(each, { steps: [0, 2], every: 2 }) : each)),
      'Set chords',
    )
    const steps = host.arrangement.undoSteps.length
    rendered()
    const outcome = await varying
    if (!outcome.ok) throw new Error(outcome.error)
    const result = outcome.result as Row
    expect(result.varied).toEqual([])
    expect(result.unchanged).toEqual([
      { strokeId: id, name: stored(host, id).name, why: 'It was changed or taken off the field while its variant was rendered.' },
    ])
    // It plays what it played, on the chords it was given: all of that audio is there.
    expect(stored(host, id).variant).toBe(before)
    expect(stored(host, id).chords).toEqual({ steps: [0, 2], every: 2 })
    expect(host.arrangement.undoSteps.length).toBe(steps)
  })
})

describe('strokes played a way', () => {
  /** The ways the model lists for a stroke of the piece, in the order it lists them. */
  function listed(host: TestHost, strokeId: string) {
    return waysOffered(stored(host, strokeId), { seed: host.arrangement.snapshot.seed }).families.flatMap((family) => family.ways)
  }

  /**
   * A page for ways. `phrase` is a factory sound of many notes, with ten
   * ways or more to be played, so that a variant that rests a note or two
   * still has ways; sound 7 is a file, Rain, which is audio and has none.
   */
  async function waySetup() {
    const host = createTestHost({ library: [{ id: 7, name: 'Rain', url: '/samples/rain.wav' }] })
    const seed = host.arrangement.snapshot.seed
    const bank = FACTORY_SAMPLES.find((each) => {
      const stroke = { sampleId: each.id, name: each.name, url: each.url }
      return waysOffered(stroke, { seed }).families.flatMap((family) => family.ways).length >= 10 && chordChoices(each.id).length >= 3
    })
    if (!bank) throw new Error('no sound of the bank has ten ways to be played and three chords to stand on')
    const phrase = { soundId: bank.id, name: bank.name }
    return { host, phrase, bank }
  }

  /** One stroke of the phrase, 0 to 4 s, and the first way listed for it. */
  async function one() {
    const context = await waySetup()
    const [stroke] = await paint(context.host, [{ soundId: context.phrase.soundId, startSec: 0, durationSec: 4 }])
    const id = stroke.strokeId as string
    const [first, second] = listed(context.host, id)
    return { ...context, id, first, second }
  }

  /** A word that says a way has `takes` passes, whatever the way has: what a stroke of a saved piece may carry. */
  const word = (id: string, seed: number, takes = 8): StrokeWay => ({ id, seed, far: 50, order: 'in-turn', holds: 1, takes, round: Array.from({ length: takes }, (_, take) => take) })

  /** Strokes of the phrase put on the field as a piece holds them, with whatever each says. */
  function lay(host: TestHost, phrase: Row, strokes: Partial<SampleRegion>[]) {
    const model = stored(host, host.arrangement.strokes[0].id)
    host.arrangement.commit(
      [...host.arrangement.strokes, ...strokes.map((says, n) => ({ ...model, id: `laid-${n}`, startSec: 8 + n, ...says }))],
      'Paint',
    )
    expect(phrase.soundId).toBe(model.sampleId)
  }

  it('list_stroke_ways lists the ways with two different passes or more, family by family, and the orders', async () => {
    const { host, id } = await one()
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'list_stroke_ways', { strokeId: id })
    const ways = (result.families as Row[]).flatMap((family) => family.ways as Row[])
    const model = listed(host, id)
    expect(ways.map((way) => way.way)).toEqual(model.map((way) => way.id))
    expect(ways.length).toBeGreaterThanOrEqual(3)
    for (const [n, way] of ways.entries()) {
      // How many different passes it has here, and where its round does not lead back into its first pass.
      expect(way).toEqual({
        way: model[n].id,
        name: model[n].name,
        words: model[n].words,
        farWords: model[n].farWords,
        far: model[n].far / 100,
        passes: model[n].passes,
        ...(model[n].cut ? { comesRound: false } : {}),
      })
      expect(way.passes).toBeGreaterThanOrEqual(2)
      expect(way.passes).toBeLessThanOrEqual(8)
    }
    for (const family of result.families as Row[]) {
      expect(family.name).toEqual(expect.any(String))
      expect((family.ways as Row[]).length).toBeGreaterThan(0)
    }
    expect(result.why).toBeUndefined()
    expect(result.way).toBeUndefined()
    // The ways with nothing to play on these notes are named too, each with what it needs and why: with the listed ones, the whole table.
    const held = (result.held ?? []) as Row[]
    expect(new Set([...ways.map((way) => way.way), ...held.map((way) => way.way)])).toEqual(new Set(WAYS.map((way) => way.id)))
    expect(ways.length + held.length).toBe(WAYS.length)
    for (const way of held) {
      const row = WAYS.find((each) => each.id === way.way)!
      expect(way).toEqual({ way: row.id, name: row.name, family: row.family, words: row.words, needs: row.needs, why: expect.any(String) })
      expect(way.why as string).not.toMatch(/\btakes?\b/i)
    }
    expect((result.orders as Row[]).map((order) => order.order)).toEqual(WAY_ORDERS.map((order) => order.id))
    expect(result.holds).toEqual([...WAY_HOLD_CHOICES])
    // Nothing changed.
    expect(host.arrangement.undoSteps.length).toBe(steps)
  })

  it('list_stroke_ways lists the ways of a held chord for a drone of one held note, and says how many notes it is lent', async () => {
    const host = createTestHost()
    const drone = FACTORY_SAMPLES.find((each) => each.sound.loopCrossfadeSec && each.sound.phrase.notes.length === 1 && !each.sound.kit && each.sound.source === undefined)!
    const [stroke] = await paint(host, [{ soundId: drone.id, startSec: 0, durationSec: 4 }])
    const result = await call(host, 'list_stroke_ways', { strokeId: stroke.strokeId })
    expect((result.families as Row[]).flatMap((family) => (family.ways as Row[]).map((way) => way.way))).toEqual(['rising', 'there-and-back', 'outside-in', 'staggered-entries', 'voices-come-and-go', 'unequal-rounds'])
    expect(result.lent).toBe(3)
    expect(result.why).toBeUndefined()
    // A sound with notes of its own to deal is lent none, and the answer leaves the word out.
    const { host: other, id } = await one()
    expect((await call(other, 'list_stroke_ways', { strokeId: id })).lent).toBeUndefined()
  })

  it('list_stroke_ways answers no families and why for a stroke of audio and for one that takes chords in turn', async () => {
    const { host, id, phrase } = await one()
    const [rain] = await paint(host, [{ soundId: 7, startSec: 8, durationSec: 4 }])
    const ofRain = await call(host, 'list_stroke_ways', { strokeId: rain.strokeId })
    expect(ofRain.families).toEqual([])
    expect(ofRain.why).toBe('"Rain" is audio: only a sound with notes of its own can be played a way.')
    // One reason for them all is said once.
    expect(ofRain.held).toBeUndefined()
    const [second, third] = chordChoices(phrase.soundId).filter((step) => step !== 0)
    await call(host, 'set_stroke_chords', { strokeIds: [id], steps: [0, second, third] })
    const ofChords = await call(host, 'list_stroke_ways', { strokeId: id })
    expect(ofChords.families).toEqual([])
    expect(ofChords.why).toBe(`"${phrase.name}" has chords in turn: a stroke has chords in turn or a way. Put it on one chord first.`)
    expect(ofChords.held).toBeUndefined()
    expect(await refusal(host, 'list_stroke_ways', { strokeId: 'nope' })).toContain('There is no stroke "nope"')
  })

  it('set_stroke_way gives strokes a way in one undo step, renders nothing twice, and says the way of each', async () => {
    const { host, phrase, id, first } = await one()
    const [beside, rain] = await paint(host, [
      { soundId: phrase.soundId, startSec: 8, durationSec: 4 },
      { soundId: 7, startSec: 16, durationSec: 4 },
    ])
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'set_stroke_way', { strokeIds: [beside.strokeId, id, rain.strokeId, id], way: first.id })
    // In the order they were named, each once.
    expect((result.strokes as Row[]).map((stroke) => stroke.strokeId)).toEqual([beside.strokeId, id])
    const seed = host.arrangement.snapshot.seed
    for (const stroke of result.strokes as Row[]) {
      expect(stroke.way).toEqual({ way: first.id, name: first.name, seed, far: first.far / 100, order: 'in-turn', holdsPasses: 1, passes: first.passes })
    }
    expect(result.unchanged).toEqual([{ strokeId: rain.strokeId, name: 'Rain', why: '"Rain" is audio: only a sound with notes of its own can be played a way.' }])
    // With no audio engine the way is taken, and the answer says nothing sounds.
    expect(result.note).toBe(NOTHING_SOUNDS)
    // The stroke keeps the word, and plays a pass for each place of the order.
    const kept = stored(host, id)
    expect(kept.way).toMatchObject({ id: first.id, seed, far: first.far, order: 'in-turn', holds: 1, takes: first.passes })
    expect(strokeAudioIds(kept).length).toBeGreaterThan(1)
    expect(strokeAudioIds(kept)).not.toContain(phrase.soundId)
    // One step, however many strokes: undo takes the way off every one.
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    expect(host.arrangement.undoLabel).toBe('Set way')
    await call(host, 'undo')
    expect([id, beside.strokeId].map((each) => stored(host, each).way)).toEqual([undefined, undefined])
    await call(host, 'redo')
    expect(stored(host, id).way).toEqual(kept.way)
    // list_strokes says the same of it, and nothing of a way for a stroke with none.
    const { strokes } = await call(host, 'list_strokes')
    expect((strokes as Row[]).map((stroke) => stroke.way?.way)).toEqual([first.id, first.id, undefined])
    // And list_stroke_ways says how many different passes that way has on the notes the stroke plays now.
    const now = await call(host, 'list_stroke_ways', { strokeId: id })
    expect(now.way).toEqual((result.strokes as Row[])[1].way)
    expect(now.nowPasses).toBe(first.passes)
  })

  it('set_stroke_way changes how far, the order and the length of a place of the way a stroke has, and the seed', async () => {
    const { host, id, first } = await one()
    const set = await call(host, 'set_stroke_way', { strokeIds: [id], way: first.id })
    // The answer says the stroke's pips: one for each different pass, the first sounding and the second next.
    expect(set.strokes[0].differentPasses).toEqual({ count: first.passes, sounding: 1, next: 2 })
    const laidOut = await call(host, 'set_stroke_way', { strokeIds: [id], order: 'dealt', holds: 4 })
    expect(laidOut.unchanged).toEqual([])
    // Dealt out, each pass has the number of the pip that is lit on it: the cells of its passes and the pips say one number.
    const dealt = stored(host, id)
    expect(laidOut.strokes[0].differentPasses).toMatchObject({ count: marksOnPass(dealt, 0)?.count, sounding: 1 })
    for (const cell of (await call(host, 'list_stroke_passes', { strokeId: id })).cells as Row[]) {
      expect(cell.differentPass, `pass ${cell.fromPass}`).toBe(marksOnPass(dealt, cell.fromPass - 1)!.on + 1)
    }
    expect(laidOut.strokes[0].way).toMatchObject({ way: first.id, order: 'dealt', holdsPasses: 4, passes: first.passes })
    expect(stored(host, id).way).toMatchObject({ order: 'dealt', holds: 4 })
    // Another seed is another drawing of the same way: the passes are counted anew.
    const seeded = await call(host, 'set_stroke_way', { strokeIds: [id], seed: 4242 })
    const drawn = [...seeded.strokes, ...seeded.unchanged][0] as Row
    if (seeded.strokes.length > 0) expect(drawn.way).toMatchObject({ way: first.id, seed: 4242, order: 'dealt', holdsPasses: 4 })
    else expect(drawn.why).toContain('nothing different to play')
    // How far is kept to hundredths, and one that is the stroke's own already changes nothing.
    const far = stored(host, id).way!.far
    const same = await call(host, 'set_stroke_way', { strokeIds: [id], far: far / 100 + 0.004 })
    expect(same.strokes).toEqual([])
    expect(same.unchanged[0].why).toBe(`"${stored(host, id).name}" is played that way already.`)
  })

  it('set_stroke_way with "another" gives the next of the listed ways, never the one a stroke has', async () => {
    const { host, id } = await one()
    const ids = listed(host, id).map((way) => way.id)
    const seen: string[] = []
    for (let press = 0; press < ids.length; press += 1) {
      const result = await call(host, 'set_stroke_way', { strokeIds: [id], way: 'another' })
      expect(result.unchanged).toEqual([])
      seen.push(result.strokes[0].way.way)
    }
    // Asked as many times as there are ways, it has been through every one.
    expect([...seen].sort()).toEqual([...ids].sort())
  })

  it('set_stroke_way leaves a stroke with no way as it is for far, order, holds, seed and "none", and makes no undo step', async () => {
    const { host, id, phrase } = await one()
    const steps = host.arrangement.undoSteps.length
    for (const args of [{ far: 0.5 }, { order: 'grows' }, { holds: 2 }, { seed: 9 }]) {
      const result = await call(host, 'set_stroke_way', { strokeIds: [id], ...args })
      expect(result.strokes).toEqual([])
      expect(result.unchanged).toEqual([{ strokeId: id, name: phrase.name, why: `"${phrase.name}" has no way yet: say which way first.` }])
    }
    const off = await call(host, 'set_stroke_way', { strokeIds: [id], way: 'none' })
    expect(off.strokes).toEqual([])
    expect(off.unchanged).toEqual([{ strokeId: id, name: phrase.name, why: `"${phrase.name}" has no way on it.` }])
    const unknown = await call(host, 'set_stroke_way', { strokeIds: [id], way: 'no-such-way' })
    expect(unknown.unchanged[0].why).toBe('There is no way "no-such-way".')
    expect(host.arrangement.undoSteps.length).toBe(steps)
    expect(stored(host, id).way).toBeUndefined()
  })

  it('set_stroke_way takes the way off with "none", in one undo step', async () => {
    const { host, id, first } = await one()
    await call(host, 'set_stroke_way', { strokeIds: [id], way: first.id })
    const steps = host.arrangement.undoSteps.length
    const off = await call(host, 'set_stroke_way', { strokeIds: [id], way: 'none' })
    expect(off.unchanged).toEqual([])
    expect(off.strokes[0].way).toBeUndefined()
    expect(stored(host, id).way).toBeUndefined()
    expect(strokeAudioIds(stored(host, id))).toEqual([stored(host, id).sampleId])
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    expect(host.arrangement.undoLabel).toBe('Take way off')
    await call(host, 'undo')
    expect(stored(host, id).way?.id).toBe(first.id)
  })

  it('set_stroke_way refuses what it cannot set, and sets nothing', async () => {
    const { host, id, first } = await one()
    const steps = host.arrangement.undoSteps.length
    expect(await refusal(host, 'set_stroke_way', { strokeIds: [id] })).toContain('Say a way, or far, order, holds or seed')
    expect(await refusal(host, 'set_stroke_way', { strokeIds: [id], way: 'none', holds: 2 })).toContain('Give "none" alone')
    expect(await refusal(host, 'set_stroke_way', { strokeIds: ['nope'], way: first.id })).toContain('There is no stroke "nope"')
    for (const bad of [{ far: 1.5 }, { holds: 0 }, { holds: 65 }, { order: 'backwards' }, { seed: -1 }, { way: '' }]) {
      expect(await refusal(host, 'set_stroke_way', { strokeIds: [id], way: first.id, ...bad })).toContain('do not fit set_stroke_way')
    }
    expect(host.arrangement.undoSteps.length).toBe(steps)
  })

  it('set_stroke_way gives the strokes asked first theirs where the piece would hold more passes of ways than it may', async () => {
    const { host, phrase, id, first, second } = await one()
    // Strokes that say they hold passes of ways until the piece has room for the first way's and no more.
    const full = Math.floor((MAX_WAY_PASSES - first.passes) / 8)
    const rest = MAX_WAY_PASSES - first.passes - full * 8
    lay(host, phrase, [
      ...Array.from({ length: full }, (_, n) => ({ way: word(second.id, 3000 + n) })),
      ...(rest >= 2 ? [{ way: word(second.id, 3900, rest) }] : []),
      {},
    ])
    const room = MAX_WAY_PASSES - wayPassesInUse(host.arrangement.strokes)
    expect(room).toBeGreaterThanOrEqual(first.passes)
    expect(room).toBeLessThan(first.passes + 2)
    const beside = host.arrangement.strokes[host.arrangement.strokes.length - 1].id
    const steps = host.arrangement.undoSteps.length
    // The second stroke asks for the same way at another seed: passes of its own, which the piece has no room for.
    const given = await call(host, 'set_stroke_way', { strokeIds: [id], way: first.id })
    expect(given.unchanged).toEqual([])
    const over = await call(host, 'set_stroke_way', { strokeIds: [beside], way: first.id, seed: 77 })
    expect(over.strokes).toEqual([])
    expect(over.unchanged).toEqual([
      { strokeId: beside, name: phrase.name, why: `The piece holds as many passes of ways as it may (${MAX_WAY_PASSES}): remove a way from another stroke first.` },
    ])
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    // The same way at the same seed shares the first stroke's passes, and costs nothing more.
    const shared = await call(host, 'set_stroke_way', { strokeIds: [beside], way: first.id })
    expect(shared.unchanged).toEqual([])
  })

  it('set_stroke_way renders the audio of each pass before the stroke takes the way, and leaves a stroke changed meanwhile as it is', async () => {
    const { host, phrase, id, first } = await one()
    const [second] = await paint(host, [{ soundId: phrase.soundId, startSec: 8, durationSec: 4 }])
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    let rendered = () => {}
    const rendering = new Promise<void>((resolve) => {
      rendered = resolve
    })
    const asked: number[] = []
    host.loadSample = async (sampleId) => {
      asked.push(sampleId)
      await rendering
      return null
    }
    const setting = runTool(host, 'set_stroke_way', { strokeIds: [id, second.strokeId], way: first.id }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    // Still as written: the audio is not there yet.
    expect(stored(host, id).way).toBeUndefined()
    // Each different pass once, though two strokes play them: what the model says the stroke will play.
    const { given } = strokesGivenWay(host.arrangement.strokes, [id], { way: first.id }, { seed: host.arrangement.snapshot.seed })
    expect(asked).toEqual([...new Set(strokeAudioIds(given[0]))])
    expect(asked.length).toBeGreaterThan(1)
    // Meanwhile the person holds the second stroke on another chord: other notes than the passes were counted on.
    const [chord] = chordChoices(phrase.soundId).filter((step) => step !== 0)
    host.arrangement.commit(
      host.arrangement.strokes.map((each) => (each.id === second.strokeId ? withChords(each, { steps: [chord], every: 1 }) : each)),
      'Set chords',
    )
    rendered()
    const outcome = await setting
    if (!outcome.ok) throw new Error(outcome.error)
    const result = outcome.result as Row
    expect((result.strokes as Row[]).map((each) => each.strokeId)).toEqual([id])
    expect(result.note).toBeUndefined()
    // What was rendered is what the stroke now plays.
    expect([...new Set(strokeAudioIds(stored(host, id)))]).toEqual(asked)
    expect(result.unchanged).toEqual([
      { strokeId: second.strokeId, name: phrase.name, why: 'It was changed or taken off the field while the audio of its passes was rendered.' },
    ])
    expect(stored(host, second.strokeId).way).toBeUndefined()
  })

  it('set_stroke_way sets none on a piece that took the field while the passes were rendered', async () => {
    const { host, id, first } = await one()
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    let rendered = () => {}
    const rendering = new Promise<void>((resolve) => {
      rendered = resolve
    })
    host.loadSample = async () => {
      await rendering
      return null
    }
    const setting = runTool(host, 'set_stroke_way', { strokeIds: [id], way: first.id }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    host.newSession()
    rendered()
    expect(await setting).toEqual({ ok: false, error: 'Another piece took the field while this was read, so no way was set.' })
    expect(host.arrangement.snapshot.strokes).toEqual([])
  })

  /** The variant Again gives a stroke as it is, with the stroke left as it was. */
  async function againGives(host: TestHost, id: string): Promise<number> {
    const was = stored(host, id).variant
    await call(host, 'vary_strokes', { strokeIds: [id] })
    const variant = stored(host, id).variant
    await call(host, 'undo')
    expect(stored(host, id).variant).toBe(was)
    if (variant === undefined) throw new Error('Again gave the stroke no variant')
    return variant
  }

  /** A way listed for the stroke that still has two different passes or more on the notes of `variant`. */
  function waySurviving(host: TestHost, id: string, variant: number) {
    const seed = host.arrangement.snapshot.seed
    const way = listed(host, id).find((each) => {
      const { given } = strokesGivenWay(host.arrangement.strokes, [id], { way: each.id }, { seed })
      return given.length === 1 && wayRecounted({ ...given[0], variant }).stroke.way !== undefined
    })
    if (!way) throw new Error('no listed way has two different passes on that variant')
    return way
  }

  it('vary_strokes keeps a stroke’s way and counts its passes anew on the new variant', async () => {
    const { host, id } = await one()
    const variant = await againGives(host, id)
    const way = waySurviving(host, id, variant)
    await call(host, 'set_stroke_way', { strokeIds: [id], way: way.id, order: 'dealt', holds: 2 })
    const before = stored(host, id)
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'vary_strokes', { strokeIds: [id] })
    expect(result.unchanged).toEqual([])
    const after = stored(host, id)
    expect(after.variant).toBe(variant)
    // What the model counts on the notes of that variant: the same way, seed, How far, order and length of a place.
    expect(after.way).toEqual(wayRecounted({ ...before, variant }).stroke.way)
    expect(after.way).toMatchObject({ id: way.id, seed: before.way!.seed, far: before.way!.far, order: 'dealt', holds: 2 })
    expect(result.varied[0].way.passes).toBe(after.way!.takes)
    expect(result.varied[0].wayTakenOff).toBeUndefined()
    // The passes are of the new variant, not of the sound as it was played.
    expect(strokeAudioIds(after).some((audio) => strokeAudioIds(before).includes(audio))).toBe(false)
    // One step: undo puts the variant and the way back together.
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    await call(host, 'undo')
    expect(stored(host, id).variant).toBe(before.variant)
    expect(stored(host, id).way).toEqual(before.way)
  })

  it('vary_strokes takes the way off, and says so, where the new variant leaves it fewer than two different passes', async () => {
    const { host, id } = await one()
    // The variant Again gives this stroke, and a way that has nothing to play on its notes.
    const variant = await againGives(host, id)
    const seed = host.arrangement.snapshot.seed
    const nothing = WAYS.find((way) => wayRecounted({ ...stored(host, id), variant, way: word(way.id, seed, 2) }).off !== null)
    if (!nothing) throw new Error('every way has two different passes on that variant')
    host.arrangement.commit(
      host.arrangement.strokes.map((each) => (each.id === id ? { ...each, way: word(nothing.id, seed, 2) } : each)),
      'Set way',
    )
    expect(stored(host, id).way?.id).toBe(nothing.id)
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'vary_strokes', { strokeIds: [id] })
    expect(result.unchanged).toEqual([])
    expect(stored(host, id).variant).toBe(variant)
    expect(stored(host, id).way).toBeUndefined()
    expect(result.varied[0].way).toBeUndefined()
    expect(result.varied[0].wayTakenOff).toBe(`"${stored(host, id).name}" is no longer played ${nothing.name}: on its new notes the way has fewer than two different passes.`)
    // The variant and the way taken off are one step.
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    await call(host, 'undo')
    expect(stored(host, id).way?.id).toBe(nothing.id)
    expect(stored(host, id).variant).toBeUndefined()
  })

  it('vary_strokes leaves a stroke with a way as it is where the piece has no room for the passes of its new variant', async () => {
    const { host, phrase, id } = await one()
    const surviving = waySurviving(host, id, await againGives(host, id))
    const other = listed(host, id).find((each) => each.id !== surviving.id)!
    await call(host, 'set_stroke_way', { strokeIds: [id], way: surviving.id })
    const way = stored(host, id).way!
    // A stroke that shares the passes, so that a change frees none, and strokes that say they hold the rest of the room.
    const full = Math.ceil((MAX_WAY_PASSES - way.takes) / 8)
    lay(host, phrase, [{ way }, ...Array.from({ length: full }, (_, n) => ({ way: word(other.id, 5000 + n) }))])
    expect(wayPassesInUse(host.arrangement.strokes)).toBeGreaterThanOrEqual(MAX_WAY_PASSES)
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'vary_strokes', { strokeIds: [id] })
    expect(result.varied).toEqual([])
    expect(result.unchanged).toEqual([
      { strokeId: id, name: phrase.name, why: `The piece holds as many passes of ways as it may (${MAX_WAY_PASSES}): remove a way from another stroke first.` },
    ])
    expect(stored(host, id).variant).toBeUndefined()
    expect(stored(host, id).way).toEqual(way)
    expect(host.arrangement.undoSteps.length).toBe(steps)
  })

  it('set_stroke_chords leaves a stroke with a way off chords in turn and off random, and says why', async () => {
    const { host, phrase, id, first } = await one()
    await call(host, 'set_stroke_way', { strokeIds: [id], way: first.id })
    const [second] = chordChoices(phrase.soundId).filter((step) => step !== 0)
    const steps = host.arrangement.undoSteps.length
    const why = `"${phrase.name}" is played ${first.name}: a stroke has a way or chords in turn. It can be put on one chord.`
    for (const args of [{ steps: [0, second] }, { random: true }]) {
      const result = await call(host, 'set_stroke_chords', { strokeIds: [id], ...args })
      expect(result.strokes).toEqual([])
      expect(result.unchanged).toEqual([{ strokeId: id, name: phrase.name, why }])
    }
    expect(host.arrangement.undoSteps.length).toBe(steps)
    expect(stored(host, id).chords).toBeUndefined()
    expect(stored(host, id).way?.id).toBe(first.id)
  })

  it('set_stroke_chords holds a stroke with a way on one chord, and counts the way anew on those notes', async () => {
    const { host, phrase, id, first } = await one()
    await call(host, 'set_stroke_way', { strokeIds: [id], way: first.id })
    const before = stored(host, id)
    const [chord] = chordChoices(phrase.soundId).filter((step) => step !== 0)
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'set_stroke_chords', { strokeIds: [id], steps: [chord] })
    expect(result.unchanged).toEqual([])
    const after = stored(host, id)
    expect(after.chords).toEqual({ steps: [chord], every: 1 })
    const counted = wayRecounted(withChords(before, { steps: [chord], every: 1 }))
    expect(after.way).toEqual(counted.stroke.way)
    if (after.way) {
      expect(result.strokes[0].way.passes).toBe(after.way.takes)
      // The passes are of the sound on that chord.
      expect(strokeAudioIds(after).some((audio) => strokeAudioIds(before).includes(audio))).toBe(false)
    } else {
      expect(result.strokes[0].wayTakenOff).toBe(counted.off)
    }
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    await call(host, 'undo')
    expect(stored(host, id).way).toEqual(before.way)
    expect(stored(host, id).chords).toBeUndefined()
  })

  it('list_stroke_passes and set_stroke_stay read the passes of a way, and another order keeps the pass a stroke stays on', async () => {
    const { host, id, first } = await one()
    await call(host, 'set_stroke_way', { strokeIds: [id], way: first.id })
    const moving = stored(host, id)
    const places = wayPlaces(moving.way!)!
    expect(places[1]).not.toBe(places[0])
    const passes = await call(host, 'list_stroke_passes', { strokeId: id })
    expect(passes.moves).toBe(true)
    const cells = passes.cells as Row[]
    expect(cells[0]).toMatchObject({ fromPass: 1, toPass: 1, sounds: true, plays: wayPassWord(places[0]), differentPass: places[0] + 1 })
    expect(cells[1]).toMatchObject({ fromPass: 2, plays: wayPassWord(places[1]), differentPass: places[1] + 1 })
    expect(cells[0].says).toBe(`On pass 1 the stroke plays the ${wayPassWord(places[0])} of the different passes its way gives it.`)
    expect(cells[0].chordSteps).toBeUndefined()

    // Kept on the second pass of its lane: the one audio of that place, in one step.
    const steps = host.arrangement.undoSteps.length
    const kept = await call(host, 'set_stroke_stay', { strokeIds: [id], pass: 2 })
    expect(kept.unchanged).toEqual([])
    expect(kept.strokes[0].stays).toEqual({ pass: 2, plays: wayPassWord(places[1]), says: STAYS })
    expect(kept.strokes[0].way.way).toBe(first.id)
    expect(strokeAudioIds(stored(host, id))).toEqual([strokeAudioIds(moving)[1]])
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    const while_ = await call(host, 'list_stroke_passes', { strokeId: id })
    expect(while_.moves).toBe(false)
    expect((while_.cells as Row[]).filter((cell) => cell.kept).every((cell) => cell.differentPass === places[1] + 1)).toBe(true)
    expect((while_.cells as Row[]).some((cell) => cell.kept)).toBe(true)

    // Another order: the same one of its different passes sounds.
    const dealt = await call(host, 'set_stroke_way', { strokeIds: [id], order: 'dealt' })
    expect(dealt.unchanged).toEqual([])
    expect(strokeAudioIds(stored(host, id))).toEqual([strokeAudioIds(moving)[1]])
    // It says the pass by the number its pip has under the new order: where the dealt list first comes to it.
    const dealtAs = [...new Set(wayPlaces(stored(host, id).way!)!)].indexOf(places[1])
    expect(dealt.strokes[0].stays.plays).toBe(wayPassWord(dealtAs))

    // The way taken off: nothing moves the stroke, and it no longer stays.
    const off = await call(host, 'set_stroke_way', { strokeIds: [id], way: 'none' })
    expect(off.strokes[0].stays).toBeUndefined()
    expect(stayOf(stored(host, id))).toBeUndefined()
    const still = await call(host, 'list_stroke_passes', { strokeId: id })
    expect(still.moves).toBe(false)
    expect(still.stays).toBeUndefined()
    expect((still.cells as Row[]).map((cell) => cell.plays)).toEqual(['every pass'])
  })
})

/** What a stroke that stays says of itself, and what one left to chance adds of the chance it still tells. */
const STAYS = 'It plays this on every pass and sits none out.'
const STAYS_OF_CHANCE = 'chance and soundsOnPasses are what it does once it moves again (set_stroke_stay with stay false).'

describe('the passes of a stroke, and Stay', () => {
  /**
   * A page for passes. `pad` is a factory sound that can be put a third up
   * (2), a fourth up (3) and a fourth down (-3), and sound 7 is a file, Rain,
   * which has no chords.
   */
  async function passSetup() {
    const host = createTestHost({ library: [{ id: 7, name: 'Rain', url: '/samples/rain.wav' }] })
    const sounds = (await call(host, 'list_sounds', { source: 'factory' })).sounds as Row[]
    const pad = sounds.find((sound) => [-3, 2, 3].every((step) => chordChoices(sound.soundId).includes(step)))
    if (!pad) throw new Error('the factory bank has no sound of the chords these tests set')
    return { host, pad }
  }

  /** One stroke of the pad, 0 to 4 s, on these chords in turn. */
  async function turning(steps: number[] = [0, 2, 3], every = 4) {
    const { host, pad } = await passSetup()
    const [stroke] = await paint(host, [{ soundId: pad.soundId, startSec: 0, durationSec: 4 }])
    const id = stroke.strokeId as string
    await call(host, 'set_stroke_chords', { strokeIds: [id], steps, every })
    const names = steps.map((step) => chordNameOf(pad.soundId, step, factoryShift(host.state().scale)) as string)
    return { host, pad, id, names }
  }

  /** How many passes a stroke left to chance is looked at for one it sounds on and one it sits out. */
  const LOOKED = 16

  /**
   * One stroke of Rain, 0 to 4 s, left to chance: it sounds on about one pass
   * in two. Its id and the seed are said, so that which passes those are is
   * the same on every run: `sounds` is the first pass it sounds on and `sits`
   * the first it sits out, as the screen numbers them.
   */
  async function chancy() {
    const { host, pad } = await passSetup()
    const [stroke] = await paint(host, [{ soundId: 7, startSec: 0, durationSec: 4, chance: 0.5 }])
    host.arrangement.commit(
      host.arrangement.strokes.map((each) => (each.id === stroke.strokeId ? { ...each, id: 'rain' } : each)),
      'Paint stroke',
    )
    await call(host, 'set_seed', { seed: 7 })
    const on = soundingPasses({ id: 'rain', chance: 0.5 }, 7, LOOKED)
    const sounds = on[0]
    const sits = Array.from({ length: LOOKED }, (_, index) => index + 1).find((pass) => !on.includes(pass))
    if (sounds === undefined || sits === undefined) throw new Error('with this seed the stroke sounds on every pass looked at, or on none')
    return { host, pad, id: 'rain', on, sounds, sits }
  }

  /** The stroke as list_strokes says it. */
  async function listed(host: TestHost, strokeId: string): Promise<Row> {
    return ((await call(host, 'list_strokes')).strokes as Row[]).find((each) => each.strokeId === strokeId) as Row
  }

  /** Audio starts, and nothing is rendered until `rendered` is called: `asked` is the audio that was asked for. */
  function stalled(host: TestHost) {
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    let rendered = () => {}
    const rendering = new Promise<void>((resolve) => {
      rendered = resolve
    })
    const asked: number[] = []
    host.loadSample = async (sampleId) => {
      asked.push(sampleId)
      await rendering
      return null
    }
    return { asked, rendered: () => rendered() }
  }

  it('list_stroke_passes says what a stroke that takes chords in turn plays on the passes it is coming to, a cell for each turn', async () => {
    const { host, pad, id, names } = await turning([0, 2, 3])
    const passes = await call(host, 'list_stroke_passes', { strokeId: id })
    expect(passes).toMatchObject({ strokeId: id, name: pad.name, pass: 1, moves: true })
    expect(passes).not.toHaveProperty('stays')
    // Four passes on each chord: three cells, each with its passes as the screen numbers them, its chord by name and as steps.
    expect(passes.cells).toEqual([
      { fromPass: 1, toPass: 4, sounds: true, plays: names[0], chordSteps: 0, says: `On passes 1 to 4 the stroke plays ${names[0]}, the chord its sound is written on.` },
      { fromPass: 5, toPass: 8, sounds: true, plays: names[1], chordSteps: 2, says: `On passes 5 to 8 the stroke plays ${names[1]}, a third up from the chord its sound is written on.` },
      { fromPass: 9, toPass: 12, sounds: true, plays: names[2], chordSteps: 3, says: `On passes 9 to 12 the stroke plays ${names[2]}, a fourth up from the chord its sound is written on.` },
    ])
    // Four chords are four cells.
    await call(host, 'set_stroke_chords', { strokeIds: [id], steps: [0, 2, 3, -3], every: 4 })
    const four = (await call(host, 'list_stroke_passes', { strokeId: id })).cells as Row[]
    expect(four.map((cell) => [cell.fromPass, cell.toPass, cell.chordSteps])).toEqual([
      [1, 4, 0],
      [5, 8, 2],
      [9, 12, 3],
      [13, 16, -3],
    ])
    // A chord that lasts one pass is a cell of one pass.
    await call(host, 'set_stroke_chords', { strokeIds: [id], steps: [0, 2], every: 1 })
    const single = (await call(host, 'list_stroke_passes', { strokeId: id })).cells as Row[]
    expect(single.map((cell) => [cell.fromPass, cell.toPass, cell.says])).toEqual([
      [1, 1, `On pass 1 the stroke plays ${names[0]}, the chord its sound is written on.`],
      [2, 2, `On pass 2 the stroke plays ${names[1]}, a third up from the chord its sound is written on.`],
    ])
  })

  it('list_stroke_passes starts at the pass the stroke’s lane is on: the turn it is in from where it is, then the others', async () => {
    const { host, id, names } = await turning([0, 2, 3, -3])
    await call(host, 'set_pass', { pass: 7 })
    const passes = await call(host, 'list_stroke_passes', { strokeId: id })
    expect(passes.pass).toBe(7)
    expect((passes.cells as Row[]).map((cell) => [cell.fromPass, cell.toPass, cell.plays])).toEqual([
      [7, 8, names[1]],
      [9, 12, names[2]],
      [13, 16, names[3]],
      [17, 20, names[0]],
    ])
  })

  it('list_stroke_passes has one cell for a stroke that plays the same on every pass, and the passes a stroke left to chance sits out', async () => {
    const { host, pad, id, on } = await chancy()
    const [plain] = await paint(host, [{ soundId: pad.soundId, startSec: 8, durationSec: 4 }])
    expect(await call(host, 'list_stroke_passes', { strokeId: plain.strokeId })).toEqual({
      strokeId: plain.strokeId,
      name: pad.name,
      pass: 1,
      moves: false,
      cells: [{ fromPass: 1, toPass: 1, sounds: true, plays: 'every pass', says: 'On every pass the stroke plays the same.' }],
    })
    // Left to chance: passes in a row that sound, or that sit out, are one cell, eight cells at the most, from pass 1 on.
    const passes = await call(host, 'list_stroke_passes', { strokeId: id })
    expect(passes).toMatchObject({ strokeId: id, name: 'Rain', pass: 1, moves: true })
    const cells = passes.cells as Row[]
    expect(cells.length).toBeGreaterThan(1)
    expect(cells.length).toBeLessThanOrEqual(8)
    let next = 1
    for (const [index, cell] of cells.entries()) {
      expect(cell.fromPass).toBe(next)
      next = cell.toPass + 1
      // A cell ends where the next pass plays otherwise.
      if (index > 0) expect(cell.sounds).toBe(!cells[index - 1].sounds)
      expect(cell.plays).toBe(cell.sounds ? 'plays' : 'sits out')
      expect(cell).not.toHaveProperty('chordSteps')
      for (let pass = cell.fromPass; pass <= Math.min(cell.toPass, LOOKED); pass += 1) expect(on.includes(pass), `pass ${pass}`).toBe(cell.sounds)
    }
    const out = cells.find((cell) => !cell.sounds) as Row
    const these = out.fromPass === out.toPass ? `On pass ${out.fromPass}` : `On passes ${out.fromPass} to ${out.toPass}`
    expect(out.says).toBe(`${these} the stroke sits out: it is left to chance, and the seed leaves it silent there.`)
    // It reads, and changes nothing.
    expect(await refusal(host, 'list_stroke_passes', { strokeId: 'nothing' })).toContain('There is no stroke "nothing"')
    expect(await refusal(host, 'list_stroke_passes', {})).toContain('strokeId')
  })

  it('set_stroke_stay keeps a stroke on a pass in one undo step, and says on which pass and what it plays', async () => {
    const { host, id, names } = await turning([0, 2, 3])
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'set_stroke_stay', { strokeIds: [id], pass: 6 })
    expect(result.unchanged).toEqual([])
    // Pass 6 is on the second chord: the stroke is on it on every pass, the first one too.
    expect((result.strokes as Row[]).map((stroke) => stroke.strokeId)).toEqual([id])
    expect(result.strokes[0].stays).toEqual({ pass: 6, plays: names[1], says: STAYS })
    expect(result.strokes[0].chords).toMatchObject({ steps: [0, 2, 3], everyPasses: 4, onThisPass: names[1] })
    // No engine here, so the answer says that nothing sounds yet.
    expect(result.note).toBe(NOTHING_SOUNDS)
    // The stroke keeps the pass as a number, counted from 0, beside the chords it had.
    expect(stored(host, id).stay).toBe(5)
    expect(stored(host, id).chords).toEqual({ steps: [0, 2, 3], every: 4 })
    expect(strokeAudioIds(stored(host, id))).toEqual([variantOnChord(stored(host, id).sampleId, undefined, 2)])
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    expect(host.arrangement.undoLabel).toBe('Stay')
    // list_strokes says so, on whichever pass the piece is.
    for (const pass of [1, 9]) {
      await call(host, 'set_pass', { pass })
      const stroke = await listed(host, id)
      expect(stroke.stays).toEqual({ pass: 6, plays: names[1], says: STAYS })
      expect(stroke.chords.onThisPass).toBe(names[1])
    }
    // Its passes are still the ones it would play if it moved, and the cell it stays on is marked.
    await call(host, 'set_pass', { pass: 1 })
    const passes = await call(host, 'list_stroke_passes', { strokeId: id })
    expect(passes).toMatchObject({ moves: false, stays: { pass: 6, plays: names[1] } })
    expect((passes.cells as Row[]).map((cell) => [cell.fromPass, cell.plays, cell.kept])).toEqual([
      [1, names[0], undefined],
      [5, names[1], true],
      [9, names[2], undefined],
    ])
    // A pass is kept inside one round of the chords: pass 22 is the same turn as pass 10.
    expect((await call(host, 'set_stroke_stay', { strokeIds: [id], pass: 22 })).strokes[0].stays).toEqual({ pass: 10, plays: names[2], says: STAYS })
    expect(stored(host, id).stay).toBe(9)
    // Undo lets it move as it did.
    await call(host, 'undo')
    expect(stored(host, id).stay).toBe(5)
    await call(host, 'undo')
    expect(stored(host, id).stay).toBeUndefined()
    expect(await listed(host, id)).not.toHaveProperty('stays')
    expect((await listed(host, id)).chords.onThisPass).toBe(names[0])
  })

  it('set_stroke_stay keeps the pass that sounds now where none is said, and lets a stroke move again with stay false', async () => {
    const { host, pad, id, names } = await turning([0, 2, 3])
    const [second] = await paint(host, [{ soundId: pad.soundId, startSec: 8, durationSec: 4 }])
    await call(host, 'set_stroke_chords', { strokeIds: [second.strokeId], steps: [0, 3], every: 1 })
    await call(host, 'set_pass', { pass: 10 })
    const steps = host.arrangement.undoSteps.length
    // In the order they were named, each once, in one step: each on the pass its own lane is on.
    const kept = await call(host, 'set_stroke_stay', { strokeIds: [second.strokeId, id, second.strokeId] })
    expect((kept.strokes as Row[]).map((stroke) => [stroke.strokeId, stroke.stays])).toEqual([
      [second.strokeId, { pass: 2, plays: names[2], says: STAYS }],
      [id, { pass: 10, plays: names[2], says: STAYS }],
    ])
    expect(stored(host, id).stay).toBe(9)
    expect(stored(host, second.strokeId).stay).toBe(1)
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    expect(host.arrangement.undoLabel).toBe('Stay')
    // On what the pass plays already there is nothing to keep: no step is taken.
    const again = await call(host, 'set_stroke_stay', { strokeIds: [id], stay: true })
    expect(again.strokes).toEqual([])
    expect(again.unchanged).toEqual([{ strokeId: id, name: pad.name, why: `"${pad.name}" stays on what that pass plays already.` }])
    expect(host.arrangement.undoSteps.length).toBe(steps + 1)
    // stay false lets them move again: each takes its chords in turn as before.
    const moved = await call(host, 'set_stroke_stay', { strokeIds: [id, second.strokeId], stay: false })
    expect(moved.unchanged).toEqual([])
    expect((moved.strokes as Row[]).map((stroke) => stroke.strokeId)).toEqual([id, second.strokeId])
    for (const stroke of moved.strokes as Row[]) expect(stroke).not.toHaveProperty('stays')
    expect(stored(host, id).stay).toBeUndefined()
    expect(stored(host, id).chords).toEqual({ steps: [0, 2, 3], every: 4 })
    expect(strokeAudioIds(stored(host, id))).toHaveLength(3)
    expect(host.arrangement.undoSteps.length).toBe(steps + 2)
    expect(host.arrangement.undoLabel).toBe('Let it move')
    // A stroke that moves has nothing to be let go of.
    const free = await call(host, 'set_stroke_stay', { strokeIds: [id], stay: false })
    expect(free.strokes).toEqual([])
    expect(free.unchanged).toEqual([{ strokeId: id, name: pad.name, why: `"${pad.name}" does not stay on a pass: it moves as it is.` }])
    expect(host.arrangement.undoSteps.length).toBe(steps + 2)
    // Undo puts both back on their passes.
    await call(host, 'undo')
    expect([stored(host, id).stay, stored(host, second.strokeId).stay]).toEqual([9, 1])
  })

  it('set_stroke_stay keeps Stay through Again and other chords, and a stroke that stops moving no longer stays', async () => {
    const { host, id, names } = await turning([0, 2, 3])
    await call(host, 'set_stroke_stay', { strokeIds: [id], pass: 6 })
    // Again: another variant of the sound, on the pass it stays on.
    const { varied } = await call(host, 'vary_strokes', { strokeIds: [id] })
    expect(varied[0].stays).toEqual({ pass: 6, plays: names[1], says: STAYS })
    expect(stored(host, id).stay).toBe(5)
    // Other chords: it stays on the same pass, which now plays another chord.
    const set = await call(host, 'set_stroke_chords', { strokeIds: [id], steps: [0, 3], every: 4 })
    expect(set.strokes[0].stays).toEqual({ pass: 6, plays: names[2], says: STAYS })
    expect(stored(host, id).stay).toBe(5)
    // Each chord for eight passes: it is still on the chord it was on, counted in the longer round.
    const longer = await call(host, 'set_stroke_chords', { strokeIds: [id], steps: [0, 3], every: 8 })
    expect(longer.strokes[0].stays).toEqual({ pass: 10, plays: names[2], says: STAYS })
    expect(stored(host, id).stay).toBe(9)
    // With the chords off nothing about the stroke moves, and it says nothing of staying.
    const off = await call(host, 'set_stroke_chords', { strokeIds: [id] })
    expect(off.strokes[0]).not.toHaveProperty('stays')
    expect(stored(host, id).stay).toBeUndefined()
  })

  it('set_stroke_stay leaves a stroke where nothing moves, and one asked to stay on a pass it sits out, as they are, and says why', async () => {
    const { host, pad, id, sits } = await chancy()
    const [plain] = await paint(host, [{ soundId: pad.soundId, startSec: 8, durationSec: 4 }])
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'set_stroke_stay', { strokeIds: [plain.strokeId, id], pass: sits })
    expect(result.strokes).toEqual([])
    expect(result.unchanged).toEqual([
      { strokeId: plain.strokeId, name: pad.name, why: `"${pad.name}" plays the same on every pass: it has no pass to stay on.` },
      { strokeId: id, name: 'Rain', why: `"Rain" sits pass ${sits} out: Stay keeps a pass it sounds on.` },
    ])
    // Nothing is written, and no step is taken.
    expect(stored(host, plain.strokeId).stay).toBeUndefined()
    expect(stored(host, id).stay).toBeUndefined()
    expect(host.arrangement.undoSteps.length).toBe(steps)
    // The pass that sounds now is the one meant where none is said: on a pass the stroke sits out it is refused the same.
    await call(host, 'set_pass', { pass: sits })
    const now = await call(host, 'set_stroke_stay', { strokeIds: [id] })
    expect(now.unchanged).toEqual([{ strokeId: id, name: 'Rain', why: `"Rain" sits pass ${sits} out: Stay keeps a pass it sounds on.` }])
    expect(host.arrangement.undoSteps.length).toBe(steps)
  })

  it('set_stroke_stay refuses what it cannot set, and sets nothing', async () => {
    const { host, id } = await turning([0, 2, 3])
    const steps = host.arrangement.undoSteps.length
    const refused = (args: Row) => refusal(host, 'set_stroke_stay', args)
    // A pass is kept, or the strokes are let move.
    expect(await refused({ strokeIds: [id], pass: 6, stay: false })).toBe('Give pass to keep the strokes on it, or stay false to let them move, not both.')
    expect(await refused({ strokeIds: ['nothing'], pass: 6 })).toContain('There is no stroke "nothing"')
    // One stroke that is not there refuses the call for the ones that are.
    expect(await refused({ strokeIds: [id, 'nothing'] })).toContain('There is no stroke "nothing"')
    expect(await refused({ strokeIds: [] })).toContain('strokeIds')
    expect(await refused({ pass: 6 })).toContain('strokeIds')
    // A pass is a whole number from 1, as the screen numbers it.
    for (const pass of [0, -1, 2.5, 10000, 'next']) {
      const error = await refused({ strokeIds: [id], pass })
      expect(error).toContain('do not fit set_stroke_stay')
      expect(error).toContain('pass')
    }
    expect(stored(host, id).stay).toBeUndefined()
    expect(host.arrangement.undoSteps.length).toBe(steps)
  })

  it('a stroke left to chance that stays sounds on every pass, and sits out its passes again once it moves', async () => {
    const { host, id, on, sounds, sits } = await chancy()
    // As it moves it sits the pass out, and the transport says so.
    const before = await call(host, 'set_pass', { pass: sits })
    expect(before.strokesLeftToChance).toBe(1)
    expect((before.sittingOutThisPass as Row[]).map((stroke) => stroke.strokeId)).toEqual([id])
    expect(await listed(host, id)).toMatchObject({ chance: 0.5, soundsThisPass: false, soundsOnPasses: on })
    // Kept on a pass it sounds on. It has no chords, so it stays on what it plays and has no pass to name.
    const kept = await call(host, 'set_stroke_stay', { strokeIds: [id], pass: sounds })
    expect(kept.unchanged).toEqual([])
    expect(kept.strokes[0].stays).toEqual({ plays: 'plays', says: `${STAYS} ${STAYS_OF_CHANCE}` })
    expect(host.arrangement.undoLabel).toBe('Stay')
    expect(stored(host, id).stay).toBe(0)
    // It keeps its chance, and the passes it would sound on if it moved, and sounds on the pass its seed would have it sit out.
    expect(stored(host, id).chance).toBe(0.5)
    expect(await listed(host, id)).toMatchObject({ chance: 0.5, soundsThisPass: true, soundsOnPasses: on, stays: { plays: 'plays' } })
    for (const answer of [await call(host, 'set_pass', { pass: sits }), await call(host, 'set_seed')]) {
      expect(answer.strokesLeftToChance).toBe(1)
      expect(answer.sittingOutThisPass).toEqual([])
    }
    // Its cells are the passes it would play, and the ones that sound are what it stays on.
    const passes = await call(host, 'list_stroke_passes', { strokeId: id })
    expect(passes).toMatchObject({ pass: sits, moves: false, stays: { plays: 'plays' } })
    for (const cell of passes.cells as Row[]) expect(cell.kept).toBe(cell.sounds ? true : undefined)
    // Any pass it sounds on plays the same, so there is no other to keep; one it sits out is still not kept.
    const other = await call(host, 'set_stroke_stay', { strokeIds: [id], pass: sounds })
    expect(other.unchanged).toEqual([{ strokeId: id, name: 'Rain', why: '"Rain" stays on what that pass plays already.' }])
    const out = await call(host, 'set_stroke_stay', { strokeIds: [id], pass: sits })
    expect(out.unchanged).toEqual([{ strokeId: id, name: 'Rain', why: `"Rain" sits pass ${sits} out: Stay keeps a pass it sounds on.` }])
    // Let move, it sits the same passes out as before.
    const moved = await call(host, 'set_stroke_stay', { strokeIds: [id], stay: false })
    expect(moved.strokes[0]).toMatchObject({ chance: 0.5, soundsThisPass: false, soundsOnPasses: on })
    expect(moved.strokes[0]).not.toHaveProperty('stays')
    expect(host.arrangement.undoLabel).toBe('Let it move')
    expect(((await call(host, 'set_pass', { pass: sits })).sittingOutThisPass as Row[]).map((stroke) => stroke.strokeId)).toEqual([id])
  })

  it('play_stroke_pass plays the audio of the pass asked for once, beside the piece, and changes nothing', async () => {
    const { host, pad, id, names } = await turning([0, 2, 3])
    // Until audio has started there is nothing to hear it with.
    expect(await refusal(host, 'play_stroke_pass', { strokeId: id, pass: 6 })).toBe(AUDIO_OFF)
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    const played: Row[] = []
    const play = host.playSample
    host.playSample = async (sample, fromSec) => {
      played.push({ ...sample, fromSec })
      await play(sample, fromSec)
    }
    const before = host.arrangement.serialize()
    const steps = host.arrangement.undoSteps.length
    const url = stored(host, id).url
    // Pass 6 is on the second chord: its audio is the sound put a third up, under the stroke's name.
    const third = variantOnChord(pad.soundId, undefined, 2) as number
    expect(await call(host, 'play_stroke_pass', { strokeId: id, pass: 6 })).toEqual({
      playing: pad.name,
      strokeId: id,
      pass: 6,
      plays: names[1],
      says: `On pass 6 the stroke plays ${names[1]}, a third up from the chord its sound is written on.`,
    })
    expect(played).toEqual([{ id: third, name: pad.name, url: variantUrl(url, variantOf(third)!), fromSec: 0 }])
    expect(host.page.playingSampleId).toBe(third)
    // The sound's own chord is the sound itself.
    expect((await call(host, 'play_stroke_pass', { strokeId: id, pass: 1 })).plays).toBe(names[0])
    expect(played[1]).toEqual({ id: pad.soundId, name: pad.name, url, fromSec: 0 })
    // With no pass said it is the pass the stroke's lane is on now.
    await call(host, 'set_pass', { pass: 10 })
    const fourth = variantOnChord(pad.soundId, undefined, 3) as number
    expect(await call(host, 'play_stroke_pass', { strokeId: id })).toMatchObject({ pass: 10, plays: names[2] })
    expect(played[2].id).toBe(fourth)
    expect(host.page.playingSampleId).toBe(fourth)
    // Nothing in the piece changed, and the transport stands where it stood.
    expect(host.arrangement.serialize()).toBe(before)
    expect(host.arrangement.undoSteps.length).toBe(steps)
    expect(host.page.transport).toBe('stopped')
    expect(host.page.pass).toBe(9)
    // A stroke that stays is still heard on the passes it would move to.
    await call(host, 'set_stroke_stay', { strokeIds: [id], pass: 6 })
    expect((await call(host, 'play_stroke_pass', { strokeId: id, pass: 10 })).plays).toBe(names[2])
    expect(played[3].id).toBe(fourth)
    // It is heard from where the stroke enters its sound; a stroke that plays backwards, from the top.
    await update(host, id, { offsetSec: 0.5 })
    expect((await call(host, 'play_stroke_pass', { strokeId: id, pass: 1 })).fromSec).toBe(0.5)
    expect(played[4]).toMatchObject({ id: pad.soundId, fromSec: 0.5 })
    await update(host, id, { reversed: true })
    expect(await call(host, 'play_stroke_pass', { strokeId: id, pass: 1 })).not.toHaveProperty('fromSec')
    expect(played[5]).toMatchObject({ id: pad.soundId, fromSec: 0 })
  })

  it('play_stroke_pass refuses a pass the stroke sits out, a pass that is none, and audio that did not start', async () => {
    const { host, id, sounds, sits } = await chancy()
    host.attach({ sample: () => undefined } as unknown as LiveEngine)
    expect(await refusal(host, 'play_stroke_pass', { strokeId: id, pass: sits })).toBe(
      `"Rain" sits pass ${sits} out: it is left to chance, and the seed leaves it silent there. list_stroke_passes says which passes it sounds on.`,
    )
    expect(host.page.playingSampleId).toBeNull()
    // A pass it sounds on plays: a file has one audio, its own.
    expect(await call(host, 'play_stroke_pass', { strokeId: id, pass: sounds })).toEqual({
      playing: 'Rain',
      strokeId: id,
      pass: sounds,
      plays: 'plays',
      says: `On pass ${sounds} the stroke plays.`,
    })
    expect(host.page.playingSampleId).toBe(7)
    expect(await refusal(host, 'play_stroke_pass', { strokeId: 'nothing' })).toContain('There is no stroke "nothing"')
    for (const pass of [0, 2.5, 10000]) {
      expect(await refusal(host, 'play_stroke_pass', { strokeId: id, pass })).toContain('do not fit play_stroke_pass')
    }
    host.stopSample()
    host.playSample = async () => {}
    expect(await refusal(host, 'play_stroke_pass', { strokeId: id, pass: sounds })).toBe(`Pass ${sounds} of "Rain" could not be loaded to play.`)
  })

  it('set_stroke_stay renders the audio of the pass before the stroke takes it, and of every chord before a stroke moves again', async () => {
    const { host, pad, id, names } = await turning([0, 2, 3])
    await call(host, 'set_stroke_stay', { strokeIds: [id], pass: 6 })
    const third = variantOnChord(pad.soundId, undefined, 2) as number
    const fourth = variantOnChord(pad.soundId, undefined, 3) as number
    const keeping = stalled(host)
    const setting = runTool(host, 'set_stroke_stay', { strokeIds: [id], pass: 10 }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    // Still on the pass it had: the audio of the other is not there yet.
    expect(stored(host, id).stay).toBe(5)
    expect(strokeAudioIds(stored(host, id))).toEqual([third])
    expect(keeping.asked).toEqual([fourth])
    keeping.rendered()
    const outcome = await setting
    if (!outcome.ok) throw new Error(outcome.error)
    const result = outcome.result as Row
    expect(result.unchanged).toEqual([])
    expect(result.strokes[0].stays).toEqual({ pass: 10, plays: names[2], says: STAYS })
    // With an engine there the answer has no note that nothing sounds.
    expect(result).not.toHaveProperty('note')
    expect(stored(host, id).stay).toBe(9)
    // What was rendered is what the stroke now plays.
    expect(strokeAudioIds(stored(host, id))).toEqual([fourth])
    // Let move, it plays every chord again: each is rendered first. The sound's own chord is the sound, which is there.
    const moving = stalled(host)
    const letting = runTool(host, 'set_stroke_stay', { strokeIds: [id], stay: false }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(stored(host, id).stay).toBe(9)
    expect(moving.asked).toEqual([third, fourth])
    moving.rendered()
    expect((await letting).ok).toBe(true)
    expect(stored(host, id).stay).toBeUndefined()
    expect(strokeAudioIds(stored(host, id))).toEqual([pad.soundId, third, fourth])
  })

  it('set_stroke_stay leaves a stroke changed while its audio was rendered as it is, and writes nothing on another piece', async () => {
    const { host, pad, id } = await turning([0, 2, 3])
    await call(host, 'set_stroke_stay', { strokeIds: [id], pass: 6 })
    const keeping = stalled(host)
    const setting = runTool(host, 'set_stroke_stay', { strokeIds: [id], pass: 10 }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    // Meanwhile the person lets the stroke move again.
    host.arrangement.commit(
      host.arrangement.strokes.map((each) => (each.id === id ? withStay(each, undefined) : each)),
      'Let it move',
    )
    const steps = host.arrangement.undoSteps.length
    keeping.rendered()
    const outcome = await setting
    if (!outcome.ok) throw new Error(outcome.error)
    const result = outcome.result as Row
    expect(result.strokes).toEqual([])
    expect(result.unchanged).toEqual([
      { strokeId: id, name: pad.name, why: 'It was changed or taken off the field while the audio of its pass was rendered.' },
    ])
    // What the person did stands: nothing was written over it, and no step was added.
    expect(stored(host, id).stay).toBeUndefined()
    expect(host.arrangement.undoSteps.length).toBe(steps)
    // A piece that took the field meanwhile is not written on.
    const again = stalled(host)
    const late = runTool(host, 'set_stroke_stay', { strokeIds: [id], pass: 6 }, 'script')
    await new Promise((resolve) => setTimeout(resolve, 0))
    host.newSession()
    again.rendered()
    expect(await late).toEqual({ ok: false, error: 'Another piece took the field while this was read, so no stroke was kept on a pass.' })
    expect(host.arrangement.snapshot.strokes).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })
})
