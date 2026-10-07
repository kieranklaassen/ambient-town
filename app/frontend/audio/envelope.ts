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

/** How many heights a wave is drawn from. */
export const WAVE_POINTS = 120

/**
 * The wave of `channels`: `points` heights, each the highest any channel
 * goes, either side of zero, in that part of the sound. Silence, and no
 * sound at all, is all zeros. A sound with fewer samples than there are
 * points gives each point the sample it falls on.
 */
export function envelope(channels: readonly Float32Array[], points: number = WAVE_POINTS): number[] {
  const frames = channels.reduce((most, channel) => Math.max(most, channel.length), 0)
  const peaks = new Array<number>(points).fill(0)
  if (frames === 0) return peaks

  for (let point = 0; point < points; point += 1) {
    const start = Math.floor((point * frames) / points)
    // Never an empty part: where the sound is shorter than the wave, a part is one sample.
    const end = Math.min(frames, Math.max(start + 1, Math.floor(((point + 1) * frames) / points)))
    let peak = 0
    for (const channel of channels) {
      const last = Math.min(end, channel.length)
      for (let frame = start; frame < last; frame += 1) {
        const level = Math.abs(channel[frame])
        if (level > peak) peak = level
      }
    }
    peaks[point] = peak
  }

  const loudest = peaks.reduce((most, peak) => Math.max(most, peak), 0)
  if (!(loudest > 0)) return peaks.fill(0)
  return peaks.map((peak) => Math.round((peak / loudest) * 100))
}
