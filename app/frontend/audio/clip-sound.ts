// Which sound a clip is a stroke of.
//
// A stroke's clip sits on a brush track and names the audio it plays as its
// source. On its sound's own track that is the sound itself, or a variant of
// it (`factory-sounds.ts`). On the track of a channel its sound was merged
// into (`arrangement-score.ts`, `meta.channels`) it still names its own
// sound, or a variant of that one: the track says which strip it plays
// through, the source says what it is.

import type { Clip, Score } from '@kieranklaassen/live-mix'

import { brushTracksOf, sampleSourceId } from './arrangement-score'
import { variantSoundSampleId } from './factory-sounds'

/** The sample ids of every sound the document has a track for. */
export function soundIdsOf(score: Score): Set<number> {
  return new Set(brushTracksOf(score).map(({ sampleId }) => sampleId))
}

/**
 * The sound a clip on the track of `trackSampleId` is a stroke of: the
 * track's own, unless its source is another of the document's `sounds` or a
 * variant of one. A source that is neither (a variant this build cannot
 * read, a sound the document no longer has) leaves the clip its track's.
 */
export function clipSoundId(
  clip: Pick<Clip, 'sourceId'>,
  trackSampleId: number,
  sounds: ReadonlySet<number>,
): number {
  if (clip.sourceId === sampleSourceId(trackSampleId)) return trackSampleId
  const named = Number(clip.sourceId)
  if (!Number.isSafeInteger(named) || sampleSourceId(named) !== clip.sourceId) return trackSampleId
  if (sounds.has(named)) return named
  const varied = variantSoundSampleId(named)
  return varied !== null && varied !== trackSampleId && sounds.has(varied) ? varied : trackSampleId
}
