// Scatter: the hand thrown onto the field. Each sound of the hand lands as a
// few strokes whose place is drawn by lot, and whose shape is its kind's: a
// drone lies long at the back, a pad and a texture across some bars in the
// middle, a hit and a phrase near the front at their own length, more than
// once, and not on every pass. It is a first sketch to listen to and paint
// over, not a piece.
//
// Everything is counted in beats and bars of the piece as it is now, so a
// throw fits a slow piece and a fast one alike, and a short loop as well as a
// long one. Nothing lands on a stroke that is there: a throw that finds no
// room for one of its strokes leaves that one out.

import { endsInTime } from '@/audio/factory-sounds'
import { CHANCE_CHOICES } from '@/audio/passes'
import { BEATS_PER_BAR } from '@/audio/tempo'
import { seededRandom } from '@kieranklaassen/live-mix'

import { HAND_KINDS, type HandKind, type HandSound } from './focus-hand'
import { MIN_CLIP_SEC, clipEndSec, rowLimit } from './timeline-clips'
import { ROOM_ROWS, createSampleRegion, type SampleRegion } from './timeline-model'

/** How a kind falls. Lengths are in bars; `own` is the sound's own length, up to that many bars. */
interface Fall {
  /** How many strokes, least and most. */
  count: readonly [number, number]
  /** How long: so many bars, least and most; a share of the loop, least and most; or the sound's own length, up to so many bars. */
  length: { bars: readonly [number, number] } | { share: readonly [number, number] } | { own: number }
  /** The rows its top row is drawn from, first and last: 0 is in front, the last row the back wall. */
  rows: readonly [number, number]
  /** How tall, least and most: a stroke's height is how loud it plays. */
  tall: readonly [number, number]
  /** Where it may start: on a bar, or on any beat. */
  on: 'bar' | 'beat'
  /** A long stroke comes in and goes out over this share of its length, at most a bar. */
  fade: number
  /** Strokes after the first sound on a share of the passes, drawn from these. */
  chances: readonly number[]
}

const EVERY_PASS = [1] as const
const SOME_PASSES = CHANCE_CHOICES.map((choice) => choice.value).filter((value) => value >= 1 / 2)

/** The back wall for the tallest stroke a throw lays. */
const BACK = ROOM_ROWS - 2

export const FALLS: Readonly<Record<HandKind, Fall>> = {
  drone: { count: [1, 1], length: { share: [1 / 2, 1] }, rows: [15, BACK], tall: [2, 2], on: 'bar', fade: 1 / 4, chances: EVERY_PASS },
  pad: { count: [1, 2], length: { bars: [2, 6] }, rows: [7, 14], tall: [2, 2], on: 'bar', fade: 1 / 4, chances: EVERY_PASS },
  texture: { count: [1, 2], length: { bars: [3, 8] }, rows: [11, 20], tall: [1, 2], on: 'bar', fade: 1 / 4, chances: EVERY_PASS },
  oneshot: { count: [2, 4], length: { own: 2 }, rows: [0, 8], tall: [1, 2], on: 'beat', fade: 0, chances: SOME_PASSES },
  melodic: { count: [1, 3], length: { own: 4 }, rows: [2, 9], tall: [2, 2], on: 'beat', fade: 0, chances: SOME_PASSES },
}

export interface ScatterInput {
  /**
   * The hand's sounds, slot by slot; an empty slot is left out. A sound falls
   * as its slot's kind does, whatever its own: a sound put in the drone's
   * slot lies long at the back.
   */
  sounds: readonly (HandSound | null)[]
  /** What is on the field: nothing lands on it. */
  strokes: readonly SampleRegion[]
  /** The hand's seed, and which throw of it this is: each throw falls another way, the same every time. */
  seed: number
  throw: number
  loopSec: number
  beatSec: number
  /** A sound's length once it has been read, in seconds; null before. */
  decodedSec: (soundId: number) => number | null
}

function overlaps(a: Pick<SampleRegion, 'startSec' | 'durationSec' | 'row' | 'rows'>, b: SampleRegion): boolean {
  const inTime = a.startSec < clipEndSec(b) - 1e-6 && a.startSec + a.durationSec > b.startSec + 1e-6
  const inRows = a.row < b.row + b.rows && a.row + a.rows > b.row
  return inTime && inRows
}

/** How often a throw tries another place for a stroke before it leaves the stroke out. */
const TRIES = 12

/**
 * The strokes one throw of the hand lays, in the order of the hand's slots.
 * They are new strokes only: what is on the field is not in the answer.
 */
export function scatterHand(input: ScatterInput): SampleRegion[] {
  const { loopSec, beatSec } = input
  if (!(loopSec > 0) || !(beatSec > 0)) return []
  const random = seededRandom(input.seed, 'scatter', input.throw)
  const whole = (least: number, most: number) => least + Math.floor(random() * (most - least + 1))
  const barSec = beatSec * BEATS_PER_BAR
  const loopBars = Math.max(1, Math.round(loopSec / barSec))
  const laid: SampleRegion[] = []

  for (const [slot, sound] of input.sounds.entries()) {
    if (!sound || slot >= HAND_KINDS.length) continue
    const fall = FALLS[HAND_KINDS[slot]]
    // A short loop has room for fewer: at most one stroke of a sound to every two bars.
    const most = Math.max(1, Math.min(fall.count[1], Math.ceil(loopBars / 2)))
    const count = whole(Math.min(fall.count[0], most), most)
    const decodedSec = input.decodedSec(sound.id)
    const ownSec = decodedSec ?? sound.durationSec ?? null
    // A sound that keeps time and ends (a rise, a sweep) falls whole, once, from a bar line, whatever its slot:
    // it is whole bars played once, so it is not laid over more bars than it has, nor faded where it ends.
    const once = ownSec !== null && endsInTime(sound.id)

    for (let nth = 0; nth < count; nth += 1) {
      const tall = whole(fall.tall[0], fall.tall[1])
      let durationSec: number
      let fixedLength = true
      if (once) {
        durationSec = Math.max(MIN_CLIP_SEC, Math.min(ownSec, loopSec))
        fixedLength = durationSec < ownSec - 1e-6
      } else if ('bars' in fall.length) {
        durationSec = Math.min(loopBars, whole(fall.length.bars[0], fall.length.bars[1])) * barSec
      } else if ('share' in fall.length) {
        const least = Math.max(1, Math.round(loopBars * fall.length.share[0]))
        durationSec = whole(least, Math.max(least, Math.round(loopBars * fall.length.share[1]))) * barSec
      } else {
        // Its own length, where that is known; a bar until it is.
        durationSec = Math.max(MIN_CLIP_SEC, Math.min(ownSec ?? barSec, fall.length.own * barSec, loopSec))
        fixedLength = ownSec === null ? false : durationSec < ownSec - 1e-6
      }
      const stepSec = once || fall.on === 'bar' ? barSec : beatSec
      const steps = Math.max(0, Math.floor((loopSec - durationSec) / stepSec + 1e-6))
      const lastRow = Math.min(fall.rows[1], rowLimit(tall))
      const firstRow = Math.min(fall.rows[0], lastRow)
      const chance = nth === 0 ? 1 : fall.chances[whole(0, fall.chances.length - 1)]

      for (let attempt = 0; attempt < TRIES; attempt += 1) {
        const place = {
          startSec: whole(0, steps) * stepSec,
          durationSec,
          row: whole(firstRow, lastRow),
          rows: tall,
        }
        if (input.strokes.some((stroke) => overlaps(place, stroke)) || laid.some((stroke) => overlaps(place, stroke))) {
          continue
        }
        const fadeSec = fall.fade > 0 && !once ? Math.min(barSec, durationSec * fall.fade) : 0
        laid.push({
          ...createSampleRegion({
            sampleId: sound.id,
            name: sound.name,
            url: sound.url,
            ...place,
            ...(decodedSec == null ? {} : { sourceDurationSec: decodedSec }),
            fixedLength,
          }),
          fadeInSec: fadeSec,
          fadeOutSec: fadeSec,
          chance,
        })
        break
      }
    }
  }
  return laid
}

/** What a throw did, in a line: how many strokes, of how many sounds. */
export function scatterLine(laid: readonly SampleRegion[], again: boolean): string {
  if (laid.length === 0) return 'Nothing scattered: the field has no room left, or the hand is empty'
  const sounds = new Set(laid.map((stroke) => stroke.sampleId)).size
  const strokes = `${laid.length} ${laid.length === 1 ? 'stroke' : 'strokes'}`
  const of = `${sounds} ${sounds === 1 ? 'sound' : 'sounds'}`
  return again ? `Thrown again: ${strokes} of ${of}` : `Scattered ${strokes} of ${of}. Scatter again throws them another way`
}

/** The last undo step of a list of them: a throw knows its own step by it. */
export function lastOf(steps: readonly number[]): number | undefined {
  return steps[steps.length - 1]
}
