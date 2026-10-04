// How a stroke's variant is written into a saved piece, and read out of it.
//
// Held in the document, a clip that plays a variant of its sound names the
// variant's audio as its source, since the engine plays what a clip names,
// and the variant has a source of its own that says where the audio comes
// from again (`arrangement.ts`).
//
// Saved, it is written so that a build from before there were variants reads
// a piece it can use: the clip names its sound, as every stroke of that sound
// does, and says which variant in its paint (`variant`, the variant's sample
// id in digits, as a source's id is), and the variant has no source. Such a
// build ignores the word it does
// not know: it plays the sound as it is listed, exports the piece and saves
// it again; a stroke it rewrites comes back without the word, as a stroke of
// the sound as listed. A variant's own source would be a recording to it,
// one it cannot find: it would refuse to export the piece, and give the
// source another number when it saved.
//
// Pure, and the same object comes back when nothing plays a variant, so a
// piece with none is written and read exactly as before.

import type { Clip, JsonObject, Score, ScoreSource } from '@kieranklaassen/live-mix'

import { sampleSourceId } from '@/audio/arrangement-score'
import { variantOf, variantSoundSampleId, variantUrl } from '@/audio/factory-sounds'

/** What a clip's paint says of its variant in a saved piece. */
const PAINT_VARIANT = 'variant'

function paintOf(clip: Clip): JsonObject | null {
  const paint = clip.meta?.paint
  return typeof paint === 'object' && paint !== null && !Array.isArray(paint) ? paint : null
}

/** The variant a source id names, as its sample id; null for any other source, and for what is no id. */
function variantNamed(id: unknown): number | null {
  if (typeof id !== 'string' || !/^\d+$/.test(id)) return null
  const sampleId = Number(id)
  return variantOf(sampleId) === null ? null : sampleId
}

/**
 * The piece as it is saved: every clip on its sound, the variant it plays in
 * its paint, and no source for a variant.
 */
export function withVariantsSaved(score: Score): Score {
  const playsVariant = score.tracks.some((track) => track.kind === 'audio' && track.clips.some((clip) => variantNamed(clip.sourceId) !== null))
  if (!playsVariant && !score.sources.some((source) => variantNamed(source.id) !== null)) return score
  return {
    ...score,
    sources: score.sources.filter((source) => variantNamed(source.id) === null),
    tracks: score.tracks.map((track) => {
      if (track.kind !== 'audio') return track
      return {
        ...track,
        clips: track.clips.map((clip) => {
          const variant = variantNamed(clip.sourceId)
          const sound = variant === null ? null : variantSoundSampleId(variant)
          if (variant === null || sound === null) return clip
          return {
            ...clip,
            sourceId: sampleSourceId(sound),
            meta: { ...clip.meta, paint: { ...paintOf(clip), [PAINT_VARIANT]: sampleSourceId(variant) } },
          }
        }),
      }
    }),
  }
}

/**
 * A saved piece as the document holds it: a clip whose paint names a variant
 * of the sound it is on plays that variant's audio, and the variant has its
 * source. A variant of another sound, or one this build cannot read (an
 * amount in a place it has no kind for), is left out: the stroke plays its
 * sound as listed.
 */
export function withVariantsHeld(score: Score): Score {
  let changed = false
  const sources: ScoreSource[] = [...score.sources]
  const known = new Set(sources.map((source) => source.id))
  const tracks = score.tracks.map((track) => {
    if (track.kind !== 'audio') return track
    const clips = track.clips.map((clip) => {
      const paint = paintOf(clip)
      if (!paint || !(PAINT_VARIANT in paint)) return clip
      changed = true
      const { [PAINT_VARIANT]: named, ...rest } = paint
      const plain: Clip = { ...clip, meta: { ...clip.meta, paint: rest } }
      const sampleId = variantNamed(named)
      const variant = sampleId === null ? null : variantOf(sampleId)
      const sound = score.sources.find((source) => source.id === clip.sourceId)
      if (sampleId === null || !variant || !sound?.url || sampleSourceId(variantSoundSampleId(sampleId) ?? NaN) !== clip.sourceId) {
        return plain
      }
      const id = sampleSourceId(sampleId)
      if (!known.has(id)) {
        known.add(id)
        sources.push({
          id,
          url: variantUrl(sound.url, variant),
          ...(sound.durationSec != null ? { durationSec: sound.durationSec } : {}),
          meta: { of: Number(clip.sourceId) },
        })
      }
      return { ...plain, sourceId: id }
    })
    return { ...track, clips }
  })
  return changed ? { ...score, sources, tracks } : score
}
