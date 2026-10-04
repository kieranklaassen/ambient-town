// How an export comes in: at once, as one slow fade over the whole piece, or
// layer by layer, so the piece builds up.
//
// A layer is a band of the paint field. The field has depth (`paint-depth.ts`
// on the page): a stroke at the top is in front, one at the bottom is at the
// back. What is painted is cut in three by height, from its topmost stroke to
// its lowest: the back comes in first, quiet and far off and in the room, then
// the front over it, then the middle between them. Each band comes in on a
// slow fade of its own and the next starts half-way through it, so the piece
// is never standing still on the way in, and all of it is there when the time
// is up.
//
// A band's fade is put on its strokes ahead of their effects, where a sound's
// own level lane is: a second trim on the track with a lane of its own. One
// sound painted at several heights is in several bands at once, and a track
// has one level, so for the render such a sound is laid on a track for each
// band it comes in with: the same sound, the same effects and the same mixer
// row, playing only that band's strokes. Strokes that start once their band
// is in stay where they were, at full level.
//
// Pure: `bounce.ts` builds the render from what this lays out.

import { type Breakpoint, type Clip } from '@kieranklaassen/live-mix'

import { sampleSourceId } from './arrangement-score'
import type { BrushState } from './bounce'

/** How an export comes in: as the piece is, as one fade, or band by band of the field. */
export type FadeIn = 'off' | 'whole' | 'layers'

export const FADE_INS: readonly FadeIn[] = ['off', 'whole', 'layers']

/** How long a fade in takes when nothing else is asked: most of a first pass at the usual tempo. */
export const FADE_IN_SEC = 30
export const FADE_IN_MIN_SEC = 1
export const FADE_IN_MAX_SEC = 120

export function isFadeIn(value: unknown): value is FadeIn {
  return FADE_INS.includes(value as FadeIn)
}

/** A fade in's length in seconds, from anything typed: a whole number of them, within what it may be. */
export function clampFadeInSec(fadeInSec: number): number {
  if (!Number.isFinite(fadeInSec)) return FADE_IN_SEC
  return Math.min(FADE_IN_MAX_SEC, Math.max(FADE_IN_MIN_SEC, Math.round(fadeInSec)))
}

/**
 * How loud a fade in is `position` of the way through it, 0 to 1: the
 * fade-out's raised cosine the other way round. It leaves silence slowly and
 * arrives at full level slowly.
 */
export function fadeInGain(position: number): number {
  if (position <= 0) return 0
  if (position >= 1) return 1
  return 0.5 * (1 - Math.cos(Math.PI * position))
}

/** A band of the field's height. */
export type FieldBand = 'back' | 'front' | 'middle'

/** The order the bands come in: the back as a bed, the front over it, the middle between them. */
export const BAND_ORDER: readonly FieldBand[] = ['back', 'front', 'middle']

/**
 * The band a stroke is in: `height` is its middle in rows from the top of the
 * field, `top` and `bottom` those of the topmost and the lowest stroke. The
 * top third of that is the front and the bottom third the back. Strokes all
 * at one height are one band.
 */
export function bandOf(height: number, top: number, bottom: number): FieldBand {
  const span = bottom - top
  if (!(span > 0)) return 'back'
  const thirds = ((height - top) / span) * 3
  if (thirds < 1) return 'front'
  return thirds >= 2 ? 'back' : 'middle'
}

/** When a band comes in: silent before `fromSec`, all there from `toSec`. */
export interface FadeWindow {
  fromSec: number
  toSec: number
}

/**
 * The fades of `count` bands over `sec` seconds, in the order they come in.
 * Every fade is as long as the others, each starts half-way through the one
 * before, and the last ends when the time is up. One band takes all of it.
 */
export function layerWindows(count: number, sec: number): FadeWindow[] {
  const bands = Math.max(1, Math.floor(count))
  const step = sec / (bands + 1)
  return Array.from({ length: bands }, (_, band) => ({
    fromSec: band * step,
    // The last one ends on the time itself, whatever the steps add up to in floats.
    toSec: band === bands - 1 ? sec : (band + 2) * step,
  }))
}

/** The trim's lowest setting, which it plays as silence. */
export const FADE_IN_SILENT_DB = -60
/** How many straight pieces a fade's curve is written as. The trim ramps its gain between them, so these follow it closely. */
export const FADE_IN_LANE_STEPS = 32

/**
 * A fade as the level lane of a trim, in dB: silence up to the window, the
 * raised cosine across it, unity from its end.
 */
export function fadeInLane(window: FadeWindow, steps: number = FADE_IN_LANE_STEPS): Breakpoint[] {
  const { fromSec, toSec } = window
  const span = toSec - fromSec
  if (!(span > 0)) return [{ timeSec: Math.max(0, toSec), value: 0 }]
  return Array.from({ length: steps + 1 }, (_, step) => {
    const gain = fadeInGain(step / steps)
    const db = gain > 0 ? 20 * Math.log10(gain) : FADE_IN_SILENT_DB
    return {
      timeSec: fromSec + (span * step) / steps,
      value: step === steps ? 0 : Math.max(FADE_IN_SILENT_DB, db),
    }
  })
}

/** Where each stroke sits on the field, by its clip's id: rows from the top to its middle. */
export type StrokeHeights = ReadonlyMap<string, number>

/** The stroke a clip of an unrolled render is a pass of: its id without the pass (`passClipId`). */
export function strokeIdOf(clipId: string): string {
  return clipId.replace(/@\d+$/, '')
}

/** A stroke this close under a window's end starts on it, worked out with another rounding. */
const EDGE_SEC = 1e-6

export interface Layered {
  /** The sounds as the render plays them: a band that comes in has its fade, on the sound's track or one of its own. */
  brushes: BrushState[]
  /** The bands that come in, in order, and when. */
  layers: { band: FieldBand; window: FadeWindow }[]
  /** The first fade: what is not painted (the instrument) comes in with it. */
  first: FadeWindow
}

/**
 * The sounds of a render that comes in by layer over `sec` seconds. `brushes`
 * are laid out on the render's timeline already (`unrollPasses`). A band
 * comes in when one of its strokes starts before the time is up; a stroke
 * whose height is not known counts as at the back.
 *
 * A sound whose strokes there all come in with one band keeps its track, with
 * the fade on it. One with strokes in several bands keeps the first of them
 * when nothing else on the track would be turned down with it, and gets a
 * track for each of the others, named by a sound id nothing has (`taken` are
 * ids in use besides the sounds' own).
 */
export function inLayers(
  brushes: readonly BrushState[],
  heights: StrokeHeights,
  sec: number,
  taken: readonly number[] = [],
): Layered {
  const sounding = brushes.flatMap((brush) => brush.clips.filter((clip) => !clip.muted))
  // The painted part of the field: from the middle of its topmost stroke to that of its lowest.
  let top = Infinity
  let bottom = -Infinity
  for (const clip of sounding) {
    const height = heights.get(strokeIdOf(clip.id))
    if (height === undefined) continue
    top = Math.min(top, height)
    bottom = Math.max(bottom, height)
  }
  const bandOfClip = (clipId: string): FieldBand => {
    const height = heights.get(strokeIdOf(clipId))
    return height === undefined ? 'back' : bandOf(height, top, bottom)
  }

  const early = new Set(
    sounding.filter((clip) => clip.startSec < sec - EDGE_SEC).map((clip) => bandOfClip(clip.id)),
  )
  const bands = BAND_ORDER.filter((band) => early.has(band))
  const windows = layerWindows(bands.length, sec)
  const layers = bands.map((band, index) => ({ band, window: windows[index] }))

  let fresh = Math.max(0, ...taken, ...brushes.map((brush) => brush.sampleId))
  const out: BrushState[] = []
  for (const brush of brushes) {
    // The strokes that start before their band is in, by the band's place in the order.
    const fading = new Map<number, Clip[]>()
    const rest: Clip[] = []
    for (const clip of brush.clips) {
      const layer = clip.muted ? -1 : bands.indexOf(bandOfClip(clip.id))
      if (layer < 0 || clip.startSec >= windows[layer].toSec - EDGE_SEC) rest.push(clip)
      else if (fading.has(layer)) fading.get(layer)?.push(clip)
      else fading.set(layer, [clip])
    }
    if (fading.size === 0) {
      out.push(brush)
      continue
    }
    const [home, ...others] = [...fading.keys()].sort((a, b) => a - b)
    // The track's own fade turns down everything on it until it is over.
    const homeEndSec = windows[home].toSec
    const alone = rest.every((clip) => clip.muted || clip.startSec >= homeEndSec - EDGE_SEC)
    const kept = new Set(alone ? [...(fading.get(home) ?? []), ...rest] : rest)
    const moved = alone ? others : [home, ...others]
    out.push({
      ...brush,
      // In the order they were, so the render is laid out the same way every time.
      clips: brush.clips.filter((clip) => kept.has(clip)),
      ...(alone ? { fadeIn: windows[home] } : {}),
    })
    for (const layer of moved) {
      fresh += 1
      const sourceId = sampleSourceId(fresh)
      const own = sampleSourceId(brush.sampleId)
      out.push({
        ...brush,
        sampleId: fresh,
        // A stroke that plays a variant of the sound keeps its variant's audio; the track's own is the sound's.
        clips: (fading.get(layer) ?? []).map((clip) => (clip.sourceId === own ? { ...clip, sourceId } : clip)),
        fadeIn: windows[layer],
      })
    }
  }
  return { brushes: out, layers, first: windows[0] }
}

/**
 * Turns the start of a render up from nothing where it lies: the first
 * `fadeSec` seconds, on the raised cosine. The first frame is silence.
 */
export function fadeInto<Audio extends { channels: readonly Float32Array[]; sampleRate: number }>(
  audio: Audio,
  fadeSec: number,
): Audio {
  const frames = audio.channels[0]?.length ?? 0
  const fade = Math.min(frames, Math.round(fadeSec * audio.sampleRate))
  for (let i = 0; i < fade; i += 1) {
    const gain = fadeInGain(i / fade)
    for (const channel of audio.channels) channel[i] *= gain
  }
  return audio
}
