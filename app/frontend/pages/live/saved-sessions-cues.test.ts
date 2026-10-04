// The sounds a piece's cues play, read from its score: a cue's sound need not
// be on the field, and the set player makes those ready as well.

import { describe, expect, it } from 'vitest'

import { PERFORM_META_KEY, emptyPerformSet, parseScore, type PerformCue, type Score } from '@kieranklaassen/live-mix'

import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import { takeSampleId, takeUrl } from '@/audio/takes'

import { Arrangement } from './arrangement'
import { cueSoundIds } from './saved-sessions'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const MADE = MADE_SAMPLE_ID_BASE
const TAKE = takeSampleId(1)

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
