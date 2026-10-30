// Maps the paint field's strokes (with their overlap-derived fades) to what
// the engine plays: a stroke's clip, and the level automation of one sample's
// strokes. Pure, so the scheduling contract is provable without audio: what
// the field draws is exactly what the tracks play. `arrangement.ts` writes
// both into the score document.
//
// Where the stroke sits on the field is in the clip too (`paint-depth.ts`):
// further down it plays quieter, duller, to a side and into the room.

import { MAX_CLIP_GAIN_DB, type Breakpoint, type Clip, type ClipTurns } from '@kieranklaassen/live-mix'

import { sampleSourceId } from '@/audio/arrangement-score'
import { endsInTime } from '@/audio/factory-sounds'
import { strokePlace } from './paint-depth'
import {
  AUTOMATION_RANGE_DB,
  automationValueAt,
  clipEndSec,
  clipPhaseSec,
  isClipLooping,
  passLengthSec,
  passSourceStartSec,
  strokeGainDb,
  type ClipFades,
} from './timeline-clips'
import { strokeAudioIds, takesTurns, type Sounding } from './stroke-chords'
import type { AutomationPoint, SampleRegion } from './timeline-model'

/** The level an automation value of 0 stands for; the utility device treats it as silence. */
export const AUTOMATION_FLOOR_DB = -60
/** How long the level takes to return to unity after an automated stroke ends. */
export const AUTOMATION_RELEASE_SEC = 0.02

export { AUTOMATION_RANGE_DB, sampleSourceId }

/**
 * The turns a stroke's clip takes, or undefined for a stroke that plays one
 * audio on every pass. The engine takes them: each chord's audio for `every`
 * passes of the stroke's lane (`stroke-chords.ts`), or each place of a way's
 * order for as many passes as the way holds one (`stroke-ways.ts`). What the
 * field draws of a stroke's passes is read from here too
 * (`stroke-pass-marks.ts`), so a new way for a stroke to change from pass to
 * pass is written here once.
 */
export function strokeTurns(region: Sounding, audio: readonly number[] = strokeAudioIds(region)): ClipTurns | undefined {
  if (audio.length <= 1) return undefined
  // A stroke has chords in turn or a way: whichever gave it more than one audio says how long each lasts.
  const every = takesTurns(region) ? region.chords?.every : region.way?.holds
  if (every === undefined) return undefined
  return { sourceIds: audio.map(sampleSourceId), ...(every > 1 ? { every } : {}) }
}

/**
 * The clip a stroke plays. `depth` is how much its place on the field does to
 * its sound (0..1); at 0 the field is flat and the clip names no place, so it
 * plays straight into its track.
 */
export function regionToClip(region: SampleRegion, fades: ClipFades = region, depth = 0): Clip {
  const place = depth > 0 ? strokePlace(region, depth) : null
  const audio = strokeAudioIds(region)
  const clip: Clip = {
    id: region.id,
    // A stroke that plays a variant of its sound names the variant's audio; it stays on the sound's track.
    // One with chords names the audio of its first, and the others as its turns below.
    sourceId: sampleSourceId(audio[0]),
    startSec: region.startSec,
    // The clip names the part of the source it plays; a reversed stroke
    // counts its offset from the other end (`passSourceStartSec`).
    offsetSec: passSourceStartSec(region) ?? region.offsetSec,
    durationSec: region.durationSec,
    fadeInSec: fades.fadeInSec,
    fadeOutSec: fades.fadeOutSec,
    fadeCurve: 'linear',
    // The brush size, the stroke's own level, and what its place takes off.
    gainDb: strokeGainDb(region.rows) + region.gainDb + (place?.levelDb ?? 0),
  }
  if (place) {
    // A stroke in front names its place as well (the middle, nothing taken
    // off), so the engine can move it back while it sounds.
    clip.pan = place.pan
    if (place.lowpassHz !== null) clip.lowpassHz = place.lowpassHz
    if (place.spaceDb !== null) clip.spaceDb = place.spaceDb
  } else if (Math.abs(clip.gainDb ?? 0) > MAX_CLIP_GAIN_DB) {
    // A clip that names no place has its level held to the range of a
    // loudness trim. One turned further down than that (by hand, or by
    // fading at the back wall) names the middle, so it plays as low as it says.
    clip.pan = 0
  }
  if (region.reversed) clip.reversed = true
  const turns = strokeTurns(region, audio)
  if (turns) clip.turns = turns
  const pass = passLengthSec(region)
  // A sound that keeps time and ends is never repeated, however long its stroke says it is:
  // the piece holds such a stroke to the sound (`heldToSound`), and this is the last word on it.
  if (isClipLooping(region) && pass != null && !endsInTime(region.sampleId)) {
    clip.loop = true
    // The part it repeats, spelled out: forwards that is the offset to the
    // source's end, backwards the source's start to `offsetSec` short of its end.
    clip.loopStartSec = clip.offsetSec
    clip.loopEndSec = clip.offsetSec + pass
    // One that begins partway into its first repeat enters the part that far in, either way round
    // (the engine counts a looping clip's offset into its region as it plays: `mirrorSlice`).
    const phase = clipPhaseSec(region)
    if (phase > 0) clip.offsetSec += phase
  }
  return clip
}

/** An automation value (0..1) in dB: unity at the top, silence at the bottom. */
export function automationDb(value: number): number {
  if (value <= 0) return AUTOMATION_FLOOR_DB
  return (Math.min(1, value) - 1) * AUTOMATION_RANGE_DB
}

/** The level an automated stroke asks for at a timeline second, or null when it is not sounding then. */
function strokeLevelDb(region: SampleRegion, timeSec: number): number | null {
  if (timeSec < region.startSec || timeSec > clipEndSec(region)) return null
  const along = region.durationSec > 0 ? (timeSec - region.startSec) / region.durationSec : 0
  return automationDb(automationValueAt(region.automation, along))
}

/**
 * The level lane of one sample's track: each automated stroke's line placed at
 * its seconds, returning to unity when the stroke ends. Strokes without
 * automation add nothing, so an empty result leaves the track at unity.
 *
 * The sample has one lane for all of its strokes, so where two automated ones
 * overlap the louder line wins: neither stroke is pulled under its own line,
 * and no stroke's release can silence one that is still sounding.
 *
 * With `fromSec` the lane is the part of it from that second on, for a render
 * that starts there (a merge, `stroke-merge.ts`): it opens on the level the
 * lane has at that second, and the bends before it are left out.
 */
export function automationBreakpoints(regions: readonly SampleRegion[], fromSec = 0): Breakpoint[] {
  const automated = regions
    .filter((region) => !region.muted && region.automation.length > 0 && clipEndSec(region) + AUTOMATION_RELEASE_SEC > fromSec)
    .sort((a, b) => a.startSec - b.startSec)
  if (automated.length === 0) return []

  // Every second the merged lane can bend at: each stroke's edges, the seconds
  // of its own breakpoints, and its release.
  let bends: { timeSec: number; curve: Breakpoint['curve'] }[] = []
  // A lane reads its first breakpoint's value before it, so without this the
  // strokes ahead of the first automated one would play at that stroke's level.
  if (automated[0].startSec > fromSec) bends.push({ timeSec: fromSec, curve: 'step' })
  // A stroke already sounding there: the lane opens part of the way along its line.
  else if (automated[0].startSec < fromSec) bends.push({ timeSec: fromSec, curve: 'linear' })
  for (const region of automated) {
    const at = ([t]: AutomationPoint): number => region.startSec + t * region.durationSec
    const end = clipEndSec(region)
    // Hold unity up to the stroke, then enter at the line's first level.
    bends.push({ timeSec: region.startSec, curve: 'linear' })
    for (const point of region.automation) bends.push({ timeSec: at(point), curve: 'linear' })
    bends.push({ timeSec: end, curve: 'linear' })
    bends.push({ timeSec: end + AUTOMATION_RELEASE_SEC, curve: 'step' })
  }
  bends = bends.filter((bend) => bend.timeSec >= fromSec).sort((a, b) => a.timeSec - b.timeSec)

  return bends.map(({ timeSec, curve }) => {
    const levels = automated
      .map((region) => strokeLevelDb(region, timeSec))
      .filter((level): level is number => level != null)
    // Only a return to unity holds flat; while another stroke plays on, the
    // lane keeps following its line.
    return {
      timeSec,
      value: levels.length > 0 ? Math.max(...levels) : 0,
      curve: curve === 'step' && levels.length > 0 ? 'linear' : curve,
    }
  })
}
