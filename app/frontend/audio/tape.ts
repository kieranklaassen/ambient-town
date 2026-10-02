// A hand on the tape. The timeline is played as tape is: held, it can be
// pushed and pulled, and what is on it sounds a little higher and sooner, or
// lower and later. This is how far a drag pushes, and how the speed gets
// there: a reel has weight, so it glides rather than jumps. Pure.

/** The most a hand slows the tape down or speeds it up: six in a hundred, about a semitone either way. */
export const TAPE_MAX_DRIFT = 0.06

/** How far to the side, in pixels, the hand has gone when it pushes that hard. */
export const TAPE_THROW_PX = 180

/**
 * Small movements stay small: the push grows with the drag to this power, so
 * the first third of the throw is a drift of one in a hundred and the fine
 * end of the control is where the hand starts.
 */
export const TAPE_CURVE = 1.6

/** How long the speed takes to follow a hand that is on the tape (a time constant). */
export const TAPE_PULL_SEC = 0.09

/** How long it takes to come back up to speed when the hand lets go. */
export const TAPE_RELEASE_SEC = 0.22

/** Closer to where it is going than this, the speed is there: under a fifth of a cent. */
export const TAPE_SETTLED = 0.0001

/** A speed held to what a hand can do. Anything that is not a number is the tape's own speed. */
export function clampTapeSpeed(speed: number): number {
  if (!Number.isFinite(speed)) return 1
  return Math.min(1 + TAPE_MAX_DRIFT, Math.max(1 - TAPE_MAX_DRIFT, speed))
}

/** The speed a drag of `dragPx` asks for: to the right is faster, to the left slower. */
export function tapeSpeedFor(dragPx: number): number {
  if (!Number.isFinite(dragPx) || dragPx === 0) return 1
  const reach = Math.min(1, Math.abs(dragPx) / TAPE_THROW_PX)
  return 1 + Math.sign(dragPx) * TAPE_MAX_DRIFT * reach ** TAPE_CURVE
}

/**
 * Where the speed has got to `elapsedSec` after it was `speed`, on its way to
 * `target`: most of the way in one `timeConstantSec`, and exactly there once
 * it is close enough not to be heard.
 */
export function glideTape(
  speed: number,
  target: number,
  elapsedSec: number,
  timeConstantSec: number,
): number {
  if (timeConstantSec <= 0 || elapsedSec < 0) return target
  const next = target + (speed - target) * Math.exp(-elapsedSec / timeConstantSec)
  return Math.abs(next - target) < TAPE_SETTLED ? target : next
}

/** How far off pitch a speed plays what is on the tape, in cents. */
export function tapeCents(speed: number): number {
  return 1200 * Math.log2(speed)
}

/** The drift as it is read out: "+1.2%", "−0.4%", and "0.0%" at the tape's own speed. */
export function tapeLabel(speed: number): string {
  const percent = Math.round((speed - 1) * 1000) / 10
  if (percent === 0) return '0.0%'
  return `${percent > 0 ? '+' : '−'}${Math.abs(percent).toFixed(1)}%`
}

/** How far along the throw a speed sits, −1 (slowest) to 1 (fastest): what the mark under the button shows. */
export function tapeReach(speed: number): number {
  return Math.min(1, Math.max(-1, (speed - 1) / TAPE_MAX_DRIFT))
}
