// The wave drawn beside a published piece: how high the sound goes in each
// of a fixed number of equal parts of a render, as whole numbers from 0 to
// 100 with the loudest part at 100. It is measured from the samples a file
// is written from, so nothing has to decode the file again to draw it, and
// it is small enough to send with the piece and to sit in a page's props.
//
// The heights are told apart by eye and no finer, so a whole number each is
// enough. The loudest part is 100 whatever the render's level: a quiet piece
// draws as full a wave as a loud one.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import { SLICE_MS, turn } from './loudness'

/** How many heights a wave is drawn from. */
const WAVE_POINTS = 120

export interface EnvelopeOptions {
  /** Lets the page draw between slices. Default: a turn of the event loop. */
  pause?: () => Promise<void>
  now?: () => number
}

/**
 * The wave of `channels`: so many heights, each the highest any channel
 * goes, either side of zero, in that part of the sound. Silence, and no
 * sound at all, is all zeros. A sound with fewer samples than there are
 * points gives each point the sample it falls on.
 */
export function envelope(channels: readonly Float32Array[]): number[] {
  const frames = framesOf(channels)
  return heights(Array.from({ length: WAVE_POINTS }, (_, point) => peakOf(channels, frames, point)))
}

/**
 * The same wave, measured a slice at a time: a long render is minutes of
 * samples, and read in one go it would hold the page still for as long as
 * that takes. The page gets a turn to draw between slices, as it does while
 * the loudness is measured.
 */
export async function envelopeInTurns(channels: readonly Float32Array[], options: EnvelopeOptions = {}): Promise<number[]> {
  const now = options.now ?? (() => performance.now())
  const pause = options.pause ?? turn
  const frames = framesOf(channels)
  const peaks: number[] = []
  let sliceStart = now()
  for (let point = 0; point < WAVE_POINTS; point += 1) {
    peaks.push(peakOf(channels, frames, point))
    if (now() - sliceStart >= SLICE_MS) {
      await pause()
      sliceStart = now()
    }
  }
  return heights(peaks)
}

const framesOf = (channels: readonly Float32Array[]): number =>
  channels.reduce((most, channel) => Math.max(most, channel.length), 0)

/** The highest any channel goes in part `point` of a sound `frames` long. */
function peakOf(channels: readonly Float32Array[], frames: number, point: number): number {
  const start = Math.floor((point * frames) / WAVE_POINTS)
  // Never an empty part: where the sound is shorter than the wave, a part is one sample.
  const end = Math.min(frames, Math.max(start + 1, Math.floor(((point + 1) * frames) / WAVE_POINTS)))
  let peak = 0
  for (const channel of channels) {
    const last = Math.min(end, channel.length)
    for (let frame = start; frame < last; frame += 1) {
      const level = Math.abs(channel[frame])
      if (level > peak) peak = level
    }
  }
  return peak
}

/** The peaks as whole numbers from 0 to 100, the loudest at 100. */
function heights(peaks: number[]): number[] {
  const loudest = peaks.reduce((most, peak) => Math.max(most, peak), 0)
  if (!(loudest > 0)) return peaks.fill(0)
  return peaks.map((peak) => Math.round((peak / loudest) * 100))
}
