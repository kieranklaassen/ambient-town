// The shape of one stroke on the cover, along the loop: it comes in a little
// before the stroke starts, is fullest early, and thins out past its end as
// the sound rings on. Brush paints that shape as it is (`cover-art.ts`), and
// every other style reads it (`cover-styles.ts`): how thick a cloud of grains
// is at a place, how tall a ridge, how wide a stream. One shape for all of
// them, so a piece is the same piece in every style.

import type { CoverBand } from './cover-art'

/** A band comes in over this much of its height before its stroke starts. */
export const BAND_LEAD = 0.5
/** It is fullest this far along its stroke. */
export const BAND_FULLEST = 0.38
/** How its outline swells to there and thins out after: under 1 is blunt, over 1 is drawn out. */
export const BAND_RISE = 0.7
export const BAND_FALL = 1.5

type Along = Pick<CoverBand, 'x' | 'width' | 'height' | 'tail'>

/** Where a band's mark starts, where it is fullest and where its tail ends, as fractions of the side. */
export function bandSpan(band: Along): { left: number; fullest: number; right: number } {
  return {
    left: band.x - BAND_LEAD * band.height,
    fullest: band.x + band.width * BAND_FULLEST,
    right: band.x + band.width + band.tail,
  }
}

/** How full a band is at `x`: nothing before it comes in, 1 where it is fullest, nothing where its tail ends. */
export function bandFullness(band: Along, x: number): number {
  const { left, fullest, right } = bandSpan(band)
  if (x <= left || x >= right) return 0
  if (x < fullest) return Math.sin(((Math.PI / 2) * (x - left)) / (fullest - left)) ** BAND_RISE
  return Math.cos(((Math.PI / 2) * (x - fullest)) / (right - fullest)) ** BAND_FALL
}

/** The middle of a band down the square: how far back in the room its stroke is, 0 in front to 1 at the back wall. */
export function bandMiddle(band: Pick<CoverBand, 'y' | 'height'>): number {
  return band.y + band.height / 2
}
