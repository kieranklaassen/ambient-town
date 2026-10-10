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
// A stroke with chords (`stroke-chords.ts`) is held the same way, several
// times over: the clip names the audio of its first chord, its `turns` name
// the audio of each, and each has a source. All of that is the engine's
// reading of what the stroke's paint says (`chords`), so none of it is
// saved: the clip is written on its sound, without turns, with the variant
// it varies by in its paint where it has one, and the sources of the chords
// are left out. A build from before there were chords plays such a stroke on
// the one chord its variant or its sound is on, pass after pass, and reads
// nothing it cannot find; this one makes the turns again from the paint.
//
// Pure, and the same object comes back when nothing plays a variant, so a
// piece with none is written and read exactly as before.

import { sameTurns, type Clip, type ClipTurns, type JsonObject, type Score, type ScoreSource } from '@kieranklaassen/live-mix'

import { sampleSourceId } from '@/audio/arrangement-score'
import { isFactorySampleId, variantOf, variantSoundSampleId, variantUrl, variantWithoutChord } from '@/audio/factory-sounds'

import { cleanChords, strokeAudioIds } from './stroke-chords'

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
 * The piece as it is saved: every clip on its sound, the variant it varies
 * by in its paint, no turns, and no source for a variant or for a chord. A
 * clip is left on its variant only where the piece has no source for the
 * sound to name instead, and then the variant's source stays with it.
 */
export function withVariantsSaved(score: Score): Score {
  const sounds = new Set(score.sources.map((source) => source.id))
  const tracks = score.tracks.map((track) => {
    if (track.kind !== 'audio') return track
    let written = false
    const clips = track.clips.map((clip) => {
      const named = variantNamed(clip.sourceId)
      const sound = named === null ? null : variantSoundSampleId(named)
      // The turns are never saved: they name the audio of chords, which is not saved either.
      const { turns, ...plain } = clip
      if (named === null || sound === null || !sounds.has(sampleSourceId(sound))) {
        // A stroke whose first chord is its sound as listed is on its sound already.
        if (!turns) return clip
        written = true
        return plain
      }
      written = true
      // What the stroke varies by: the variant under its chord, or none where the sound as listed was put there.
      const variant = variantWithoutChord(named)
      const paint: JsonObject = { ...paintOf(clip) }
      if (variant != null) paint[PAINT_VARIANT] = sampleSourceId(variant)
      return { ...plain, sourceId: sampleSourceId(sound), meta: { ...clip.meta, paint } }
    })
    return written ? { ...track, clips } : track
  })
  const played = new Set(tracks.flatMap((track) => (track.kind === 'audio' ? track.clips.map((clip) => clip.sourceId) : [])))
  const sources = score.sources.filter((source) => played.has(source.id) || variantNamed(source.id) === null)
  const same = sources.length === score.sources.length && tracks.every((track, index) => track === score.tracks[index])
  return same ? score : { ...score, sources, tracks }
}

/**
 * A saved piece as the document holds it: a clip whose paint names a variant
 * of the sound it is on plays that variant's audio, and the variant has its
 * source; one whose paint says chords plays the audio of its first and takes
 * the others in turn, each with its source. A variant of another sound, or
 * one this build cannot read (an amount in a place it has no kind for), is
 * left out: the stroke plays its sound as listed. Chords on anything but a
 * factory sound are not read.
 */
export function withVariantsHeld(score: Score): Score {
  const sources: ScoreSource[] = [...score.sources]
  const known = new Set(sources.map((source) => source.id))
  const tracks = score.tracks.map((track) => {
    if (track.kind !== 'audio') return track
    let read = false
    const clips = track.clips.map((clip) => {
      const paint = paintOf(clip)
      const chords = paint ? cleanChords(paint.chords) : undefined
      if (!paint || !(PAINT_VARIANT in paint || chords)) return clip
      const sound = score.sources.find((source) => source.id === clip.sourceId)
      const soundId = Number(clip.sourceId)
      const { [PAINT_VARIANT]: named, ...rest } = paint
      const plain: Clip = PAINT_VARIANT in paint ? { ...clip, meta: { ...clip.meta, paint: rest } } : clip
      const sampleId = variantNamed(named)
      const of = sampleId === null ? null : variantOf(sampleId)
      // The variant it varies by: one of the sound the clip is on, with its chord left to the seed.
      const variant =
        sampleId !== null && of && of.chord === undefined && sampleSourceId(variantSoundSampleId(sampleId) ?? NaN) === clip.sourceId
          ? sampleId
          : undefined
      if (!sound?.url || (variant === undefined && !(chords && isFactorySampleId(soundId)))) {
        if (plain !== clip) read = true
        return plain
      }
      const audio = strokeAudioIds({
        sampleId: soundId,
        ...(variant === undefined ? {} : { variant }),
        ...(chords && isFactorySampleId(soundId) ? { chords } : {}),
      })
      for (const each of audio) {
        const id = sampleSourceId(each)
        const played = each === soundId ? null : variantOf(each)
        if (!played || known.has(id)) continue
        known.add(id)
        sources.push({
          id,
          url: variantUrl(sound.url, played),
          ...(sound.durationSec != null ? { durationSec: sound.durationSec } : {}),
          meta: { of: soundId },
        })
      }
      const sourceId = sampleSourceId(audio[0])
      const turns: ClipTurns | undefined =
        chords && audio.length > 1 ? { sourceIds: audio.map(sampleSourceId), ...(chords.every > 1 ? { every: chords.every } : {}) } : undefined
      // A piece that is held already is read as it is.
      if (plain === clip && sourceId === clip.sourceId && sameTurns(clip.turns, turns)) return clip
      read = true
      const { turns: _was, ...held } = plain
      return turns ? { ...held, sourceId, turns } : { ...held, sourceId }
    })
    return read ? { ...track, clips } : track
  })
  const same = sources.length === score.sources.length && tracks.every((track, index) => track === score.tracks[index])
  return same ? score : { ...score, sources, tracks }
}
