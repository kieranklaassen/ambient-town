// A cue of a sound whose audio file a piece carries: the sound becomes a
// take where the piece is opened, and the player takes the cue along.

import { describe, expect, it } from 'vitest'

import { PERFORM_META_KEY, emptyPerformSet, type PerformCue, type PlanarAudio } from '@kieranklaassen/live-mix'

import { isTakeSampleId } from '@/audio/takes'
import { Arrangement } from '@/pages/live/arrangement'
import { MadeLibrary } from '@/pages/live/made-library'
import { packSession, unpackSession } from '@/pages/live/saved-sessions'
import { adoptSoundFiles, type SavedSoundFile } from '@/pages/live/session-audio-files'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { memoryTakeShelf, tone } from '@/test/take-shelf'

import { cuesWithTheirSounds, renumberedSounds } from './carried-cues'

const LOCAL = -1
const LIBRARY = 7
const FACTORY = 9

function stroke(id: string, sampleId: number, name: string, url: string): SampleRegion {
  return { ...createSampleRegion({ sampleId, name, url, startSec: 2, sourceDurationSec: 4 }), id }
}

const cue = (id: string, sampleId: number): PerformCue => ({ id, name: id, sample: String(sampleId) })

const entry = (sampleId: number, uid: string, name: string): SavedSoundFile => ({
  sampleId,
  uid,
  name,
  file: `audio/files/${uid}.mp3`,
  type: 'audio/mpeg',
})

const decode = async (bytes: ArrayBuffer): Promise<PlanarAudio> =>
  tone(...Array.from(new Uint8Array(bytes), (byte) => byte / 256))

/** A Local kick and a Library rain on the field with a file each, and these cues. */
function carried(cues: PerformCue[]) {
  const arrangement = new Arrangement()
  arrangement.commit(
    [
      stroke('kick', LOCAL, 'drums/kick.wav', 'blob:kick'),
      stroke('rain', LIBRARY, 'Rain', '/rails/active_storage/blobs/redirect/abc/rain.mp3'),
    ],
    'Paint',
  )
  arrangement.setPerform({ ...emptyPerformSet(), cues }, 'Add cues')
  const audio: Record<string, Uint8Array> = { 'kick-uid': Uint8Array.from([16, 8]), 'rain-uid': Uint8Array.from([64, 128, 32]) }
  return {
    ...packSession(arrangement.serialize(), new MadeLibrary()),
    takes: [],
    files: [entry(LOCAL, 'kick-uid', 'drums/kick.wav'), entry(LIBRARY, 'rain-uid', 'Rain')],
    soundFile: (uid: string) => audio[uid]?.slice().buffer ?? null,
  }
}

const withSet = (sources: string[], cues: unknown) => ({
  sources: sources.map((id) => ({ id })),
  meta: { [PERFORM_META_KEY]: { scenes: [], cues } },
})

describe('where the sounds of a saved score went', () => {
  it('is each sound that has another number in the same place', () => {
    const saved = withSet(['-1', '7', '9'], [])
    const brought = withSet(['3000000001', '3000000002', '9'], [])
    expect([...renumberedSounds(saved, brought)]).toEqual([
      ['-1', '3000000001'],
      ['7', '3000000002'],
    ])
  })

  it('is nowhere when the scores do not line up, or are no scores', () => {
    expect(renumberedSounds(withSet(['-1'], []), withSet(['3000000001', '7'], [])).size).toBe(0)
    expect(renumberedSounds(null, undefined).size).toBe(0)
    expect(renumberedSounds({ sources: 'none' }, { sources: [{ id: 4 }] }).size).toBe(0)
  })
})

describe('a cue of a sound that became a take', () => {
  it('plays the take, as the sound’s strokes do, once a piece with carried files is opened', async () => {
    const file = carried([cue('thud', LOCAL), cue('drops', LIBRARY), cue('gong', FACTORY)])
    const brought = await adoptSoundFiles(file, memoryTakeShelf([], 'mine').shelf, decode)
    const score = cuesWithTheirSounds(file.score, brought.score)
    const opened = new Arrangement(unpackSession({ ...brought, score }, new MadeLibrary(), brought.moved))

    const [kick, rain] = opened.strokes.map((region) => region.sampleId)
    expect(isTakeSampleId(kick)).toBe(true)
    expect(isTakeSampleId(rain)).toBe(true)
    expect(opened.snapshot.perform.cues.map((entry) => [entry.id, entry.sample])).toEqual([
      ['thud', String(kick)],
      ['drops', String(rain)],
      ['gong', String(FACTORY)],
    ])
  })

  it('keeps everything else of the cue and of the set', () => {
    const cues = [{ id: 'thud', name: 'Thud', sample: '-1', gain: 0.5 }, { id: 'odd' }, 'not a cue']
    const saved = withSet(['-1'], cues)
    const brought = withSet(['3000000001'], cues)
    expect(cuesWithTheirSounds(saved, brought)).toEqual(
      withSet(['3000000001'], [{ id: 'thud', name: 'Thud', sample: '3000000001', gain: 0.5 }, { id: 'odd' }, 'not a cue']),
    )
  })

  it('is left alone when it is already on the take', () => {
    const saved = withSet(['-1'], [{ id: 'thud', sample: '-1' }])
    const brought = withSet(['3000000001'], [{ id: 'thud', sample: '3000000001' }])
    expect(cuesWithTheirSounds(saved, brought)).toEqual(brought)
  })

  it('hands the score on as it is when no sound moved, or it keeps no set', () => {
    const same = withSet(['-1'], [{ id: 'thud', sample: '-1' }])
    expect(cuesWithTheirSounds(same, same)).toBe(same)
    const bare = { sources: [{ id: '3000000001' }] }
    expect(cuesWithTheirSounds({ sources: [{ id: '-1' }] }, bare)).toBe(bare)
    const unread = { sources: [{ id: '3000000001' }], meta: { [PERFORM_META_KEY]: 'broken' } }
    expect(cuesWithTheirSounds({ sources: [{ id: '-1' }] }, unread)).toBe(unread)
  })
})
