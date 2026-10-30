// A sound in one channel, and the pan it meets.
//
// A browser pans one channel with a law of its own: in the middle each side
// gets it 3.01 dB down, where two channels pass the middle as they came. Until
// live-mix #171 the pan of a strip, and the pan inside the `utility` every
// sound's track starts with (its level trim), panned by whichever law fitted
// what it was handed. From #171 it takes two channels whatever it is handed,
// so a sound in one channel plays as loud as the same sound in two.
//
// In what a piece plays, that changes one thing. A stroke with a place on the
// field (`pages/live/paint-depth.ts`: any Depth above 0) has a pan of its own
// in the engine, which made the level up for one channel before and after, and
// hands the track two. With the Depth at 0 a stroke names no place: the
// sound's own channels reach the trim, and a sound in one channel (a take
// from one microphone, a file in one channel) came out 3.01 dB under the same
// sound in two. From #171 it does not.
//
// So a piece saved before, with its Depth at 0, would open with each such
// sound 3.01 dB louder against the rest. The piece cannot say which sounds
// they are: it keeps a sound's name and where its audio is, not how many
// channels the audio has. What is here carries it in two steps:
//
//   as the piece comes in    it says which pan its levels are written for
//                            (`ONE_CHANNEL_META`), and, when its Depth is 0,
//                            which of its sounds are still to be heard:
//                            those with a stroke that names no place, but
//                            for the factory sounds, which are rendered in two
//   as a sound's audio       a sound still to be heard that has one channel
//   arrives                  has its fader turned down by those 3.01 dB, and
//                            is to be heard no longer; one with two channels
//                            is only struck off
//
// A clip of a sound with no audio is not played, so the fader is down before
// the sound is heard at all. A sound whose audio never arrives stays on the
// list, which is saved with the piece, until it does.
//
// A sound is listed by its track's name: its number is another where the piece
// is opened in another browser, from a file or by the player, and a sound is
// renamed there by its names. And the page says a Local sound's audio is here
// only for a file that is that sound (`isLocalFileOf`): a folder added under
// Local is listed whatever piece is open, and may list another file under the
// sound's number.
//
// Not carried: a stroke turned past 12 dB names the middle whatever the Depth
// and never was under, so on a sound whose fader is turned down here it is
// 3.01 dB lower than it was. And the piece is carried as it was saved: with
// the Depth turned up afterwards a sound turned down here stays down, where
// the build before brought it back up.

import {
  findTrack,
  type JsonObject,
  type Operation,
  type Score,
} from '@kieranklaassen/live-mix'

import {
  DEPTH_META,
  ONE_CHANNEL_META,
  ONE_CHANNEL_PAN,
  brushSampleId,
  brushTrackName,
  brushTracksOf,
} from './arrangement-score'
import { isFactorySampleId } from './factory-sounds'

/** What a pan handed one channel took off each side in the middle, as a gain: the square root of a half, 3.01 dB. */
export const ONE_CHANNEL_GAIN = Math.SQRT1_2

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

/** True for a piece that says which pan its levels are written for: one from today, or one carried over already. */
function saysItsPan(score: Score): boolean {
  const entry = score.meta?.[ONE_CHANNEL_META]
  return isRecord(entry) && typeof entry.pan === 'number' && entry.pan >= ONE_CHANNEL_PAN
}

/** True when the piece's Depth is 0: no stroke has a place, as `depthAmountOf` reads the entry (`pages/live/arrangement.ts`). */
function isFlat(score: Score): boolean {
  const entry = score.meta?.[DEPTH_META]
  if (!isRecord(entry)) return false
  return typeof entry.amount === 'number' && Number.isFinite(entry.amount) && entry.amount <= 0
}

/**
 * The sounds of a piece whose audio has not been looked at since the piece
 * was carried over: the ones that may have one channel and be due their
 * fader's turn down. None for a piece from today.
 *
 * The piece names each by its track (`brush-7`), as it names everything else
 * it keeps for a sound: a piece's sounds are given other numbers where it is
 * opened in another browser, from a file or by the player
 * (`renumberSounds`, `soundsAsTakes`), and those rename a sound by its names.
 */
export function unheardSounds(score: Score): number[] {
  const entry = score.meta?.[ONE_CHANNEL_META]
  if (!isRecord(entry) || !Array.isArray(entry.unheard)) return []
  const sounds: number[] = []
  for (const name of entry.unheard) {
    const sampleId = typeof name === 'string' ? brushSampleId(name) : null
    if (sampleId !== null && !sounds.includes(sampleId)) sounds.push(sampleId)
  }
  return sounds
}

function entryWith(unheard: readonly number[]): JsonObject {
  return unheard.length > 0
    ? { pan: ONE_CHANNEL_PAN, unheard: unheard.map(brushTrackName) }
    : { pan: ONE_CHANNEL_PAN }
}

/**
 * A piece that says which pan its levels are written for. One saved before
 * says so from here on, and with its Depth at 0 names the sounds that are
 * still to be heard (`heardOps`): those with a stroke that names no place,
 * the factory sounds left out.
 * It is not looked over again, here or by a build that does not know the
 * entry and saves it back. The same object for a piece that says it already.
 */
export function withPanOfToday(score: Score): Score {
  if (saysItsPan(score)) return score
  const unheard = isFlat(score)
    ? brushTracksOf(score)
        // A factory sound is rendered in two channels, and its strokes may all play variants: its own audio need never arrive.
        .filter(({ sampleId, track }) => !isFactorySampleId(sampleId) && track.clips.some((clip) => clip.pan === undefined))
        .map(({ sampleId }) => sampleId)
    : []
  return { ...score, meta: { ...score.meta, [ONE_CHANNEL_META]: entryWith(unheard) } as JsonObject }
}

/** A fader turned down by what the pan took off one channel, to six places. */
export function carriedLevel(level: number): number {
  return Number((level * ONE_CHANNEL_GAIN).toFixed(6))
}

/**
 * What it takes to carry a sound over now that its audio is here, with as
 * many channels as `channels` says: its fader turned down when it has one,
 * and its name off the list of those still to be heard. Nothing for a sound
 * that is not on the list, and nothing while the count is not known.
 */
export function heardOps(score: Score, sampleId: number, channels: number): Operation[] {
  if (!Number.isFinite(channels) || channels < 1) return []
  const unheard = unheardSounds(score)
  if (!unheard.includes(sampleId)) return []
  const ops: Operation[] = []
  const track = findTrack(score, brushTrackName(sampleId))
  if (track && channels === 1) {
    const level = carriedLevel(track.strip.level)
    if (level !== track.strip.level) ops.push({ type: 'strip.set', owner: track.id, param: 'level', value: level })
  }
  ops.push({
    type: 'score.setMeta',
    patch: { [ONE_CHANNEL_META]: entryWith(unheard.filter((id) => id !== sampleId)) },
  })
  return ops
}
