// The sounds a piece's cues play, in a session that is saved and opened: a
// cue's sound need not be on the field, and still its recipe or its take goes
// with the session, and the cue stays on its sound where the sound moves.

import { describe, expect, it } from 'vitest'

import { PERFORM_META_KEY, emptyPerformSet, parseScore, type PerformCue, type Score } from '@kieranklaassen/live-mix'

import { MADE_SAMPLE_ID_BASE, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'
import { takeSampleId, takeUrl } from '@/audio/takes'

import { Arrangement } from './arrangement'
import { MadeLibrary } from './made-library'
import {
  cueSoundIds,
  madeSoundsIn,
  packSession,
  takesIn,
  takesNamedBy,
  unpackSession,
  type SavedTake,
} from './saved-sessions'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const MADE = MADE_SAMPLE_ID_BASE
const TAKE = takeSampleId(1)

function sound(sampleId: number, overrides: Partial<MadeSound> = {}): MadeSound {
  const name = `Sound ${sampleId - MADE}`
  return {
    sampleId,
    name,
    kind: 'pad',
    description: 'A held sine.',
    patch: {
      id: 'sound',
      name,
      category: 'made',
      description: '',
      instrument: { deviceId: 'sine' },
      effects: [],
    },
    notes: [{ note: 60, atSec: 0, durSec: 2, gain: 0.7 }],
    source: null,
    durationSec: 4,
    skipSec: 0,
    loopCrossfadeSec: 1,
    fadeOutSec: 0.05,
    peakDb: -6,
    ...overrides,
  }
}

function urlOf(sampleId: number): string {
  if (sampleId >= takeSampleId(1)) return takeUrl(sampleId)
  return sampleId >= MADE ? madeSoundUrl(sampleId) : `/sample-${sampleId}.wav`
}

function stroke(sampleId: number, id: string): SampleRegion {
  return {
    ...createSampleRegion({
      sampleId,
      name: `Sound ${sampleId}`,
      url: urlOf(sampleId),
      startSec: 2,
      sourceDurationSec: 4,
    }),
    id,
  }
}

/** A cue that plays this sound. */
function cue(id: string, sampleId: number): PerformCue {
  return { id, name: id, sample: String(sampleId) }
}

/** An arrangement with a stroke of each of `strokes`, and a cue for each of `cues`. */
function arrangementOf(strokes: readonly number[], cues: readonly PerformCue[]): Arrangement {
  const arrangement = new Arrangement()
  arrangement.commit(
    strokes.map((sampleId, index) => stroke(sampleId, `s${index}`)),
    'Paint',
  )
  arrangement.setPerform({ ...emptyPerformSet(), cues: [...cues] }, 'Add cues')
  return arrangement
}

function scoreOf(arrangement: Arrangement): Score {
  return parseScore(arrangement.serialize())
}

/** A session as it comes back from where it was saved: plain JSON. */
function saved(arrangement: Arrangement, made: MadeLibrary, takes: readonly SavedTake[] = []) {
  return JSON.parse(JSON.stringify(packSession(arrangement.serialize(), made, takes))) as {
    score: unknown
    made: unknown[]
    takes: unknown[]
  }
}

/** The sound each cue of an opened session plays. */
function cueSounds(score: Score): [string, string][] {
  return new Arrangement(score).snapshot.perform.cues.map((entry) => [entry.id, entry.sample])
}

/** A score that keeps this as its set. */
const withSet = (set: unknown) => ({ meta: { [PERFORM_META_KEY]: set } })

describe('the sounds a piece’s cues play', () => {
  it('are the ones a cue names by its number, in the order of the cues', () => {
    const cues = [{ sample: '7' }, { sample: String(MADE) }, { sample: '-3' }, { sample: String(TAKE) }, { sample: '0' }]
    expect(cueSoundIds(withSet({ cues }))).toEqual([7, MADE, -3, TAKE, 0])
    expect(cueSoundIds(withSet({ cues: [{ sample: String(Number.MAX_SAFE_INTEGER) }] }))).toEqual([Number.MAX_SAFE_INTEGER])
  })

  it('leave out a cue that names its sound another way, or names none', () => {
    const cues = [
      { sample: 'bell.wav' },
      { sample: '' },
      { sample: '7.5' },
      { sample: ' 7' },
      { sample: '7 ' },
      { sample: '+7' },
      { sample: '1e3' },
      // Too long a number to be told from its neighbours.
      { sample: '9007199254740993' },
      { sample: '-9007199254740993' },
      { sample: '1'.repeat(400) },
      { sample: 'take:1' },
      { sample: 7 },
      { sample: null },
      { id: 'bell', name: 'Bell' },
      null,
      'bell',
      ['7'],
      { sample: '8' },
    ]
    expect(cueSoundIds(withSet({ cues }))).toEqual([8])
  })

  it('are none in a piece with no set, or a set that cannot be read', () => {
    expect(cueSoundIds({})).toEqual([])
    expect(cueSoundIds({ meta: {} })).toEqual([])
    for (const set of [null, undefined, 'bell', 7, [], [{ sample: '7' }], {}, { cues: null }, { cues: 'bell' }, { cues: { sample: '7' } }]) {
      expect(cueSoundIds(withSet(set))).toEqual([])
    }
  })

  it('are read from a score as the arrangement saves it', () => {
    const arrangement = arrangementOf([7], [cue('bell', MADE), cue('gong', 9)])
    expect(cueSoundIds(scoreOf(arrangement))).toEqual([MADE, 9])
    // A piece nobody gave a cue keeps no set at all.
    expect(cueSoundIds(scoreOf(arrangementOf([7], [])))).toEqual([])
  })
})

describe('what a session carries for its cues', () => {
  it('is the recipe of a made sound that only a cue plays, with what it is made from first', () => {
    const made = new MadeLibrary()
    made.saveSound(sound(MADE))
    made.saveSound(sound(MADE + 1, { source: MADE }))
    made.saveSound(sound(MADE + 2))

    const score = scoreOf(arrangementOf([7], [cue('bell', MADE + 1)]))
    expect(madeSoundsIn(score, made).map((entry) => entry.sampleId)).toEqual([MADE, MADE + 1])
    expect(packSession(arrangementOf([7], [cue('bell', MADE + 1)]).serialize(), made).made).toEqual([
      sound(MADE),
      sound(MADE + 1, { source: MADE }),
    ])
  })

  it('is each recipe once, however many strokes and cues play the sound', () => {
    const made = new MadeLibrary()
    made.saveSound(sound(MADE))
    made.saveSound(sound(MADE + 1))

    const score = scoreOf(arrangementOf([MADE, 7], [cue('bell', MADE), cue('bell-2', MADE), cue('gong', MADE + 1)]))
    // The sounds on the field first, then the ones only a cue plays.
    expect(madeSoundsIn(score, made).map((entry) => entry.sampleId)).toEqual([MADE, MADE + 1])
  })

  it('is nothing for a cue whose recipe this browser no longer has, or that plays no made sound', () => {
    const made = new MadeLibrary()
    made.saveSound(sound(MADE))
    const score = scoreOf(arrangementOf([7], [cue('bell', MADE + 5), cue('gong', 7), cue('rain', 8)]))
    expect(madeSoundsIn(score, made)).toEqual([])
  })

  it('names the take a cue plays, and the take a cue’s made sound is made from, each once', () => {
    const made = new MadeLibrary()
    made.saveSound(sound(MADE, { source: takeSampleId(2) }))
    made.saveSound(sound(MADE + 1, { source: takeSampleId(3) }))

    const arrangement = arrangementOf([7, TAKE], [cue('clap', TAKE), cue('bell', MADE), cue('knock', takeSampleId(4))])
    expect(takesIn(scoreOf(arrangement), made)).toEqual([TAKE, takeSampleId(4), takeSampleId(2)])
    // The same is read from the session as it was saved, from its own recipes.
    expect(takesNamedBy(saved(arrangement, made))).toEqual([TAKE, takeSampleId(4), takeSampleId(2)])
    expect(takesIn(scoreOf(arrangementOf([7], [cue('bell', 8)])), made)).toEqual([])
  })
})

describe('opening a session whose cue plays a sound that is not on the field', () => {
  it('has the cue’s made sound in a browser that has never seen it', () => {
    const theirs = new MadeLibrary()
    theirs.saveSound(sound(MADE, { name: 'Glass' }))
    const session = saved(arrangementOf([7], [cue('bell', MADE)]), theirs)

    const mine = new MadeLibrary()
    const opened = unpackSession(session, mine)
    expect(mine.sound(MADE)).toEqual(sound(MADE, { name: 'Glass' }))
    expect(cueSounds(opened)).toEqual([['bell', String(MADE)]])
  })

  it('moves the cue with its sound where this browser made a different sound under the same number', () => {
    const theirs = new MadeLibrary()
    theirs.saveSound(sound(MADE, { name: 'Glass' }))
    theirs.saveSound(sound(MADE + 1, { name: 'Glass, slowed', source: MADE }))
    const session = saved(arrangementOf([7], [cue('bell', MADE + 1), cue('rain', 7)]), theirs)

    const mine = new MadeLibrary()
    mine.saveSound(sound(MADE, { name: 'Made here' }))
    mine.saveSound(sound(MADE + 1, { name: 'Also made here' }))
    const opened = unpackSession(session, mine)

    expect(mine.sound(MADE)?.name).toBe('Made here')
    expect(mine.sound(MADE + 1)?.name).toBe('Also made here')
    expect(mine.sound(MADE + 2)).toMatchObject({ name: 'Glass', source: null })
    expect(mine.sound(MADE + 3)).toMatchObject({ name: 'Glass, slowed', source: MADE + 2 })
    // The cue plays the sound it was saved with, and a cue of another sound is left alone.
    expect(cueSounds(opened)).toEqual([
      ['bell', String(MADE + 3)],
      ['rain', '7'],
    ])
    expect(cueSoundIds(opened)).toEqual([MADE + 3, 7])

    // Opened a second time, the recipes are found where they were put.
    expect(cueSounds(unpackSession(session, mine))).toEqual([
      ['bell', String(MADE + 3)],
      ['rain', '7'],
    ])
    expect(mine.snapshot.sounds).toHaveLength(4)
  })

  it('moves a cue that plays a take, or a sound made from one, to where the take went', () => {
    const theirs = new MadeLibrary()
    theirs.saveSound(sound(MADE, { source: TAKE }))
    const take: SavedTake = {
      sampleId: TAKE,
      uid: 'uid-a',
      name: 'Take 1',
      durationSec: 1,
      channelCount: 1,
      sampleRate: 48_000,
      createdAt: 1_001,
    }
    const session = saved(arrangementOf([7], [cue('clap', TAKE), cue('bell', MADE)]), theirs, [take])
    expect(session.made).toEqual([sound(MADE, { source: TAKE })])

    // This browser has a Take 1 of its own: the session's went under the next number.
    const moved = new Map([[TAKE, takeSampleId(2)]])
    const mine = new MadeLibrary()
    const opened = unpackSession(session, mine, moved)
    expect(cueSounds(opened)).toEqual([
      ['clap', String(takeSampleId(2))],
      ['bell', String(MADE)],
    ])
    expect(mine.sound(MADE)?.source).toBe(takeSampleId(2))
  })
})
