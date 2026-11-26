// Percussion made of a mouth. Sounds like "boom", "ka" and "tss" are found
// as hits, told apart by how bright each is (low, middle, high), and a kept
// phrase of them is chopped: each hit becomes a short slice of the voice at
// that moment, cut hard, with silence between, laid where the hit was or on
// the nearest step of the grid. What comes out is the person's own sound as
// clipped, gated percussion, not a drum kit.
//
// Where the hits are is the library's own onset detection, which finds sharp
// rises and deliberately finds nothing in a swell or a held note. How bright
// a hit is, and the chopping, are here. Pure: raw channel arrays in and out.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import { detectOnsets, type PlanarAudio } from '@kieranklaassen/live-mix'

import type { KeptPhrase } from './keep-buffer'

/** How a hit sounded: a thump, a knock, or a hiss. */
export type HitBand = 'low' | 'mid' | 'high'

export const HIT_BANDS: readonly HitBand[] = ['low', 'mid', 'high']

/** A hit found in a stretch of sound. */
export interface Hit {
  /** Where it begins, in seconds from the start of the stretch. */
  atSec: number
  band: HitBand
  /** How bright it is: the frequency its energy is centred on, in Hz. */
  brightnessHz: number
  /** The loudest sample of its first moment, 0..1. */
  peak: number
}

/** Under this a hit is a thump ("boom"); from `HIT_HIGH_HZ` up a hiss ("tss"); between them a knock ("ka"). */
export const HIT_LOW_HZ = 800
export const HIT_HIGH_HZ = 3200
/** How much of a hit is listened to for its brightness: past the click of the lips, into the body of the sound. */
export const HIT_LISTEN_SEC = 0.08
/** A hit quieter than this (−40 dB) is the room, not a hit. */
export const HIT_GATE_PEAK = 0.01
/** And one this much quieter than the loudest hit beside it is a breath between two hits. */
export const HIT_GATE_SHARE = 0.1
/** Two hits are at least this far apart. */
export const HIT_MIN_GAP_SEC = 0.07

/** How long a slice of each kind is, at most: a thump rings, a hiss is a tick. */
export const SLICE_SEC: Record<HitBand, number> = { low: 0.18, mid: 0.11, high: 0.06 }
/** A slice begins this far ahead of its hit, so the attack is whole. */
export const SLICE_LEAD_SEC = 0.004
/** A slice is never shorter than this, however soon the next hit comes. */
export const SLICE_MIN_SEC = 0.02
/** The fade a slice begins with, and the share of its length it ends with: cut hard, without a click. */
export const SLICE_FADE_IN_SEC = 0.002
export const SLICE_FADE_OUT_SHARE = 0.35

/**
 * How bright a stretch of sound is, in Hz: the frequency a pure tone would
 * have to be at to change from sample to sample as much as this does (the
 * root of its mean squared frequency). Noise reads high, a low vowel low. 0
 * for silence.
 */
export function brightnessHz(samples: Float32Array, sampleRate: number): number {
  let energy = 0
  let change = 0
  for (let index = 1; index < samples.length; index += 1) {
    const value = samples[index]!
    const step = value - samples[index - 1]!
    energy += value * value
    change += step * step
  }
  if (!(energy > 0)) return 0
  // For a sine at f the ratio is 4 sin²(πf / rate).
  const ratio = Math.min(4, change / energy)
  return (sampleRate / Math.PI) * Math.asin(Math.sqrt(ratio) / 2)
}

export function hitBand(hz: number): HitBand {
  return hz < HIT_LOW_HZ ? 'low' : hz < HIT_HIGH_HZ ? 'mid' : 'high'
}

function mixDown(channels: readonly Float32Array[]): Float32Array {
  if (channels.length === 1) return channels[0]!
  const frames = Math.min(...channels.map((channel) => channel.length))
  const mono = new Float32Array(frames)
  for (const channel of channels) for (let index = 0; index < frames; index += 1) mono[index]! += channel[index]! / channels.length
  return mono
}

/**
 * The hits in a stretch of sound, in order: where each begins, how bright it
 * is and how loud. A held note, a swell and steady noise have none.
 */
export function findHits(channels: readonly Float32Array[], sampleRate: number): Hit[] {
  if (channels.length === 0 || !(sampleRate > 0)) return []
  const mono = mixDown(channels)
  const listen = Math.round(HIT_LISTEN_SEC * sampleRate)
  const found: Hit[] = []
  for (const atSec of detectOnsets([mono], sampleRate, { minGapSec: HIT_MIN_GAP_SEC })) {
    const from = Math.max(0, Math.round(atSec * sampleRate))
    const body = mono.subarray(from, Math.min(mono.length, from + listen))
    let peak = 0
    for (let index = 0; index < body.length; index += 1) peak = Math.max(peak, Math.abs(body[index]!))
    if (peak < HIT_GATE_PEAK) continue
    const hz = brightnessHz(body, sampleRate)
    found.push({ atSec, band: hitBand(hz), brightnessHz: hz, peak })
  }
  const loudest = found.reduce((most, hit) => Math.max(most, hit.peak), 0)
  return found.filter((hit) => hit.peak >= loudest * HIT_GATE_SHARE)
}

/** One slice of a chopped phrase. */
export interface Slice {
  band: HitBand
  /** Where it was cut from, in seconds of the phrase. */
  fromSec: number
  /** Where it lies in what came out. */
  atSec: number
  durationSec: number
}

export interface ChopOptions {
  /**
   * Hits are moved to the nearest step of a grid: `gridSec` apart, counted
   * from the timeline's start, with the phrase's own start at `originSec` on
   * the timeline. With `amount` under 1 each goes that share of the way to
   * its step and no further. Left out, each stays where it was.
   */
  snap?: { gridSec: number; originSec: number; amount?: number } | null
  /** Silence put ahead of the phrase, so a first hit that snaps earlier has somewhere to go. */
  leadSec?: number
}

/**
 * A phrase with only its hits left in it: each a short slice of the sound at
 * that moment, as long as its kind allows or until the next hit, faded in
 * over a moment and out over the last third, with nothing between them.
 */
export function chopHits(
  audio: PlanarAudio,
  hits: readonly Hit[],
  options: ChopOptions = {},
): { audio: PlanarAudio; slices: Slice[] } {
  const rate = audio.sampleRate
  const frames = audio.channels[0]?.length ?? 0
  const lead = Math.max(0, options.leadSec ?? 0)
  const snap = options.snap && options.snap.gridSec > 0 ? options.snap : null
  const amount = Math.max(0, Math.min(1, snap?.amount ?? 1))
  const slices: Slice[] = hits.map((hit, index) => {
    const fromSec = Math.max(0, hit.atSec - SLICE_LEAD_SEC)
    const next = hits[index + 1]
    const room = Math.min(next ? next.atSec - SLICE_LEAD_SEC - fromSec : Infinity, frames / rate - fromSec)
    const durationSec = Math.max(Math.min(SLICE_MIN_SEC, frames / rate - fromSec), Math.min(SLICE_SEC[hit.band], room))
    const step = snap
      ? Math.round((snap.originSec + hit.atSec) / snap.gridSec) * snap.gridSec - snap.originSec
      : hit.atSec
    const target = hit.atSec + (step - hit.atSec) * amount
    return { band: hit.band, fromSec, atSec: Math.max(0, target - (hit.atSec - fromSec) + lead), durationSec }
  })
  const end = slices.reduce((most, slice) => Math.max(most, slice.atSec + slice.durationSec), 0)
  const length = Math.max(frames + Math.round(lead * rate), Math.ceil(end * rate))
  const channels = audio.channels.map(() => new Float32Array(length))
  for (const slice of slices) {
    const from = Math.round(slice.fromSec * rate)
    const to = Math.round(slice.atSec * rate)
    const count = Math.min(Math.round(slice.durationSec * rate), frames - from, length - to)
    const fadeIn = Math.min(Math.round(SLICE_FADE_IN_SEC * rate), count >> 1)
    const fadeOut = Math.max(1, Math.round(count * SLICE_FADE_OUT_SHARE))
    audio.channels.forEach((source, channel) => {
      const target = channels[channel]!
      for (let index = 0; index < count; index += 1) {
        const gain = Math.min(1, fadeIn > 0 ? (index + 1) / fadeIn : 1, (count - index) / fadeOut)
        target[to + index]! += source[from + index]! * gain
      }
    })
  }
  return { audio: { sampleRate: rate, channels }, slices }
}

/**
 * A kept phrase of the live input, chopped to its hits. `gridSec` snaps each
 * hit to the nearest step of the timeline's grid, all the way or `amount` of
 * it; null leaves them where they were. Null when there is no hit in it: a
 * hum, a word, a breath.
 */
export function chopPhrase(
  phrase: KeptPhrase,
  gridSec: number | null,
  amount = 1,
): { phrase: KeptPhrase; slices: Slice[] } | null {
  const hits = findHits(phrase.audio.channels, phrase.audio.sampleRate)
  const first = phrase.layers[0]
  if (hits.length === 0 || !first) return null
  const snap = gridSec !== null && gridSec > 0 && amount > 0
  // Half a step is as far as a hit can move; the field has no room before its start.
  const leadSec = snap ? Math.min(gridSec / 2, first.startSec) : 0
  const { audio, slices } = chopHits(phrase.audio, hits, {
    snap: snap ? { gridSec, originSec: first.startSec - first.offsetSec, amount } : null,
    leadSec,
  })
  const durationSec = (audio.channels[0]?.length ?? 0) / audio.sampleRate
  // A last slice that snapped later may run past where the phrase ended; the strokes are as long as the sound, to the frame.
  const tailSec = durationSec - leadSec - phrase.durationSec
  const last = phrase.layers.length - 1
  return {
    slices,
    phrase: {
      audio,
      durationSec,
      notes: [],
      layers: phrase.layers.map((layer, index) => ({
        startSec: index === 0 ? layer.startSec - leadSec : layer.startSec,
        durationSec: layer.durationSec + (index === 0 ? leadSec : 0) + (index === last ? tailSec : 0),
        offsetSec: index === 0 ? layer.offsetSec : layer.offsetSec + leadSec,
        // Every slice has its own fades; the stroke needs none.
        fadeInSec: 0,
        fadeOutSec: 0,
      })),
    },
  }
}
