// How a merged channel is written into a saved piece.
//
// Held in the document, the strokes of a sound that was merged into another
// channel sit on that channel's track, since the engine plays a clip through
// the track it is on, and `meta.channels` says which sounds play through
// which (`audio/arrangement-score.ts`).
//
// Saved, every stroke is written on its own sound's track again, and only
// the entry says what is merged. A build from before there were merged
// channels takes a clip for a stroke of the sound whose track it is on: read
// as held, it would turn every merged stroke into the channel's sound the
// first time it settled the piece, and save it so. Read this way it has each
// stroke as the sound it is, on that sound's own strip as it was left, and
// keeps the entry it does not know; this build puts the strokes back on
// their channel when it opens the piece (`Arrangement.settle`).
//
// Pure, and the same object comes back when no clip is off its sound's
// track, so a piece with nothing merged is written exactly as before.

import type { Clip, Score } from '@kieranklaassen/live-mix'

import { brushSampleId } from '@/audio/arrangement-score'
import { clipSoundId, soundIdsOf } from '@/audio/clip-sound'

function inOrder(clips: readonly Clip[]): Clip[] {
  return [...clips].sort((a, b) => a.startSec - b.startSec || a.id.localeCompare(b.id))
}

/**
 * The piece as it is saved: every clip on the track of the sound it is a
 * stroke of. A clip whose id its sound's track already has stays where it
 * is, so no track is left with two clips of one id.
 */
export function withChannelsSaved(score: Score): Score {
  const sounds = soundIdsOf(score)
  const home = new Map<number, Clip[]>()
  const taken = new Map<number, Set<string>>()
  for (const track of score.tracks) {
    const sampleId = track.kind === 'audio' ? brushSampleId(track.id) : null
    if (track.kind !== 'audio' || sampleId === null) continue
    taken.set(sampleId, new Set(track.clips.map((clip) => clip.id)))
  }

  const left = new Map<string, Clip[]>()
  for (const track of score.tracks) {
    const sampleId = track.kind === 'audio' ? brushSampleId(track.id) : null
    if (track.kind !== 'audio' || sampleId === null) continue
    let moved = false
    const stay: Clip[] = []
    for (const clip of track.clips) {
      const sound = clipSoundId(clip, sampleId, sounds)
      const ids = taken.get(sound)
      if (sound === sampleId || !ids || ids.has(clip.id)) {
        stay.push(clip)
        continue
      }
      ids.add(clip.id)
      moved = true
      const list = home.get(sound)
      if (list) list.push(clip)
      else home.set(sound, [clip])
    }
    if (moved) left.set(track.id, stay)
  }
  if (home.size === 0) return score

  const tracks = score.tracks.map((track) => {
    const sampleId = track.kind === 'audio' ? brushSampleId(track.id) : null
    if (track.kind !== 'audio' || sampleId === null) return track
    const back = home.get(sampleId)
    const stay = left.get(track.id)
    if (!back && !stay) return track
    const clips = stay ?? track.clips
    return { ...track, clips: back ? inOrder([...clips, ...back]) : clips }
  })
  return { ...score, tracks }
}
