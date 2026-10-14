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
// A stroke that stays on a pass (`stroke-passes.ts`) is held as what it
// plays: the clip names the audio of that pass alone, takes no turns, and
// says no chance, so the engine sounds it on every pass; the chance the
// stroke has when it moves waits in its paint, beside `stay`. Saved, it is
// the stroke as it moves and one word more: the clip on its sound with its
// chance on it, its chords in its paint, and `stay`. A build from before
// there was Stay plays the stroke as it moves, with the chance it has, and a
// stroke it rewrites comes back without the word; this one puts the clip on
// the kept pass again.
//
// A stroke played a way (`stroke-ways.ts`) is held like a stroke with
// chords: the clip names the audio of the first place of the way's order,
// its `turns` name the audio of every place, and each pass of the way has a
// source whose url says what it is. That too is the engine's reading of the
// paint (`way`), so none of it is saved: the clip is written on its sound,
// without turns, with the variant the way reads in its paint where there is
// one, and the sources of the passes are left out. A build from before
// there were ways plays such a stroke as it is written, pass after pass,
// and a stroke it rewrites comes back without the word; this one makes the
// turns again from the paint.
//
// Pure, and the same object comes back when nothing plays a variant, stays
// or is played a way, so a piece with none is written and read exactly as
// before.

import { sameTurns, type Clip, type ClipTurns, type JsonObject, type Score, type ScoreSource } from '@kieranklaassen/live-mix'

import { sampleSourceId } from '@/audio/arrangement-score'
import { isFactorySampleId, variantOf, variantSoundSampleId, variantWithoutChord } from '@/audio/factory-sounds'
import { isMadeSampleId } from '@/audio/made-sounds'
import { isWayTakeSampleId, readWayTakeUrl, strokeAudio, wayTakeBaseOf } from '@/audio/way-takes'

import { strokeTurns } from './regions-to-clips'
import { cleanChords, strokeAudioIds } from './stroke-chords'
import { cleanStay } from './stroke-passes'
import { cleanWay } from './stroke-ways'

/** What a clip's paint says of its variant in a saved piece. */
const PAINT_VARIANT = 'variant'
/** What a clip's paint says of the pass its stroke stays on, held and saved alike. */
const PAINT_STAY = 'stay'
/** Beside it in the document that is held: the stroke's own chance, which its clip does not say while it stays. */
const PAINT_CHANCE = 'chance'
/** What a clip's paint says of the way its stroke is played, held and saved alike. */
const PAINT_WAY = 'way'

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

/** Whether a source is a pass of a way: its id is one a pass may have, and its url says which pass. */
function isPassSource(source: ScoreSource): boolean {
  return /^\d+$/.test(source.id) && isWayTakeSampleId(Number(source.id)) && readWayTakeUrl(source.url ?? '') !== null
}

/**
 * The pass of a way a source id names: the sound it is a pass of, and the
 * audio it plays another way (that sound, or a variant of it), as sample
 * ids. Its source says both. Null for any other source.
 */
function passNamed(id: unknown, sources: readonly ScoreSource[]): { sound: number; audio: number } | null {
  if (typeof id !== 'string' || !/^\d+$/.test(id) || !isWayTakeSampleId(Number(id))) return null
  const source = sources.find((each) => each.id === id)
  const sound = source?.meta?.of
  if (!source?.url || typeof sound !== 'number') return null
  const audio = wayTakeBaseOf(sound, source.url)
  return audio === null ? null : { sound, audio }
}

/** A sound a way may be on, by its sample id: a factory sound, or a made sound (a generated one has notes a way reads, stroke-ways.ts). */
function hasNotes(sampleId: number): boolean {
  return isFactorySampleId(sampleId) || isMadeSampleId(sampleId)
}

/** A chance a stroke is left to: a number under 1, every pass. Null for anything else. */
function chanceSaid(value: unknown): number | null {
  return typeof value === 'number' && value >= 0 && value < 1 ? value : null
}

/** The clip of a stroke that stays, as it is saved: the chance its paint held is back on the clip. */
function withChanceSaved(clip: Clip): Clip {
  const paint = paintOf(clip)
  if (!paint || !(PAINT_CHANCE in paint)) return clip
  const { [PAINT_CHANCE]: said, ...rest } = paint
  const chance = chanceSaid(said)
  // Before its meta, where the clip of a stroke that moves says its chance.
  const { meta, ...played } = clip
  return { ...played, ...(chance === null ? {} : { chance }), meta: { ...meta, paint: rest } }
}

/** The clip of a stroke that stays, as the document holds it: it says no chance, and its paint keeps the one it has. */
function withChanceHeld(clip: Clip): Clip {
  const paint = paintOf(clip)
  const chance = chanceSaid(clip.chance)
  if (!paint || chance === null || cleanStay(paint[PAINT_STAY]) === undefined) return clip
  const { chance: _moved, ...played } = clip
  return { ...played, meta: { ...clip.meta, paint: { ...paint, [PAINT_CHANCE]: chanceSaid(paint[PAINT_CHANCE]) ?? chance } } }
}

/**
 * The piece as it is saved: every clip on its sound, the variant it varies
 * by in its paint, no turns, and no source for a variant, for a chord or for
 * a pass of a way. A clip is left on its variant only where the piece has no
 * source for the sound to name instead, and then the variant's source stays
 * with it; a clip on a pass of a way is always written on its sound. The
 * clip of a stroke that stays says the stroke's chance again.
 */
export function withVariantsSaved(score: Score): Score {
  const sounds = new Set(score.sources.map((source) => source.id))
  const tracks = score.tracks.map((track) => {
    if (track.kind !== 'audio') return track
    let written = false
    const clips = track.clips.map((held) => {
      const clip = withChanceSaved(held)
      if (clip !== held) written = true
      // Under a pass of a way: the audio the way reads, which is what the stroke plays without it.
      const pass = passNamed(clip.sourceId, score.sources)
      const named = pass ? (pass.audio === pass.sound ? null : variantNamed(sampleSourceId(pass.audio))) : variantNamed(clip.sourceId)
      const sound = pass ? pass.sound : named === null ? null : variantSoundSampleId(named)
      // The turns are never saved: they name the audio of chords and of passes, which is not saved either.
      const { turns, ...plain } = clip
      if (pass) {
        written = true
        const variant = named === null ? undefined : variantWithoutChord(named)
        const paint: JsonObject = { ...paintOf(clip) }
        if (variant != null) paint[PAINT_VARIANT] = sampleSourceId(variant)
        return { ...plain, sourceId: sampleSourceId(pass.sound), meta: { ...clip.meta, paint } }
      }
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
  const sources = score.sources.filter((source) => played.has(source.id) || (variantNamed(source.id) === null && !isPassSource(source)))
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
 * factory sound are not read. A clip whose paint says a pass to stay on
 * plays the audio of that pass alone, and its chance moves into its paint.
 * A clip whose paint says a way plays the audio of the first place of the
 * way's order and takes the others in turn, each pass with its source; a
 * way on anything but a factory sound or a made sound, and one beside chords
 * in turn, is not read.
 */
export function withVariantsHeld(score: Score): Score {
  const sources: ScoreSource[] = [...score.sources]
  const known = new Set(sources.map((source) => source.id))
  const tracks = score.tracks.map((track) => {
    if (track.kind !== 'audio') return track
    let read = false
    const clips = track.clips.map((saved) => {
      const clip = withChanceHeld(saved)
      if (clip !== saved) read = true
      const paint = paintOf(clip)
      const chords = paint ? cleanChords(paint.chords) : undefined
      const stay = paint ? cleanStay(paint[PAINT_STAY]) : undefined
      const soundId = Number(clip.sourceId)
      const way = paint && paint[PAINT_WAY] !== undefined && hasNotes(soundId) ? cleanWay(paint[PAINT_WAY], chords) : undefined
      if (!paint || !(PAINT_VARIANT in paint || chords || way)) return clip
      const sound = score.sources.find((source) => source.id === clip.sourceId)
      const { [PAINT_VARIANT]: named, ...rest } = paint
      const plain: Clip = PAINT_VARIANT in paint ? { ...clip, meta: { ...clip.meta, paint: rest } } : clip
      const sampleId = variantNamed(named)
      const of = sampleId === null ? null : variantOf(sampleId)
      // The variant it varies by: one of the sound the clip is on, with its chord left to the seed.
      const variant =
        sampleId !== null && of && of.chord === undefined && sampleSourceId(variantSoundSampleId(sampleId) ?? NaN) === clip.sourceId
          ? sampleId
          : undefined
      if (!sound?.url || (variant === undefined && !(chords && isFactorySampleId(soundId)) && !way)) {
        if (plain !== clip) read = true
        return plain
      }
      const stroke = {
        sampleId: soundId,
        url: sound.url,
        ...(variant === undefined ? {} : { variant }),
        ...(chords && isFactorySampleId(soundId) ? { chords } : {}),
        ...(stay === undefined ? {} : { stay }),
        ...(way ? { way } : {}),
      }
      const audio = strokeAudioIds(stroke)
      for (const each of audio) {
        const id = sampleSourceId(each)
        const played = each === soundId || known.has(id) ? null : strokeAudio(stroke, each)
        if (!played) continue
        known.add(id)
        sources.push({
          id,
          url: played.url,
          ...(sound.durationSec != null ? { durationSec: sound.durationSec } : {}),
          meta: { of: soundId },
        })
      }
      const sourceId = sampleSourceId(audio[0])
      const turns: ClipTurns | undefined = strokeTurns(stroke, audio)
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
