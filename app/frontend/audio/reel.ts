// A reel: a stretch of sound and a head that reads it. The head is moved by
// a motor (Tape: a speed that glides and wobbles, forwards or backwards) or
// by a hand (Scrub: it chases the spot under the pointer), and what it reads
// is what is heard, as on a machine: pitch follows speed.
//
//   the reel ──→ head (reel-processor.ts, in the audio thread) ──→ master
//                  └→ where the head was at the start of each block ──→ the path
//
// The head's path is all there is to a pass: where it stood at the start of
// each block of `REEL_BLOCK` frames. Within a block it moves in a straight
// line, and a head that hardly moves is faded out, so a still head is silent
// and not a held sample. `renderReelPath` reads a path offline by the same
// rule the processor plays by, so a pass that is kept is the pass that was
// heard, speed moves and all. Pure.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import type { PlanarAudio } from '@kieranklaassen/live-mix'

/** Registered name of the head's processor (reel-processor.ts). */
export const REEL_PROCESSOR_NAME = 'ambient-reel'
/** Frames in a block: the render quantum. The head moves in a straight line across one. */
export const REEL_BLOCK = 128
/** A head slower than this many reel frames a frame is fading out: at a standstill it is silent. */
export const REEL_STILL = 0.02
/** How long the motor takes to follow a new speed (a time constant): a reel has weight. */
export const REEL_GLIDE_SEC = 0.08
/** How long a head that follows a hand takes to catch it up: the time constant of each of its two stages. Two, so the steps a pointer moves in are smoothed out of the speed. */
export const REEL_FOLLOW_SEC = 0.03
/** Wobble at 1: a slow wow of this share of the speed, and a quick flutter of this share. */
export const REEL_WOW_HZ = 0.6
export const REEL_WOW_DEPTH = 0.03
export const REEL_FLUTTER_HZ = 6.3
export const REEL_FLUTTER_DEPTH = 0.006
/** The fastest the motor runs, either way. */
export const REEL_SPEED_MAX = 2
/** The longest reel, in seconds: recording stops there. */
export const REEL_MAX_SEC = 60
/** How many blocks of a pass the processor hands over at a time. */
export const REEL_PATH_BLOCKS = 8
/** The ends of a reel are faded over this, so the loop's seam does not click. */
export const REEL_EDGE_SEC = 0.005

export type ReelMessage =
  /** The sound the head reads. `loop`: past either end it comes round; else there is silence there. */
  | { type: 'load'; channels: Float32Array[]; loop: boolean }
  /** The motor starts: a new pass, from `at` (reel frames) at `speed` (reel frames a frame; below 0 is backwards). */
  | { type: 'play'; run: number; at: number; speed: number; wobble: number }
  /** A hand takes the head: a new pass, from `at`, and the head chases `target` from there. */
  | { type: 'follow'; run: number; at: number }
  | { type: 'set'; speed?: number; wobble?: number; target?: number }
  /** The head stands still from the next block; the pass is over. */
  | { type: 'stop'; id: number }

export type ReelHostMessage =
  /** Where the head stood at the start of each block of pass `run`, from the block that began on `frame`. */
  | { type: 'path'; run: number; frame: number; positions: Float64Array }
  /** The pass is over: every block has been handed over, and the head came to rest on `end`. */
  | { type: 'stopped'; id: number; run: number; end: number; frame: number }

/** How much of a head moving `speed` reel frames a frame is heard: nothing at a standstill, all of it above `REEL_STILL`. */
export function stillGain(speed: number): number {
  const fast = Math.abs(speed) / REEL_STILL
  return fast >= 1 ? 1 : fast
}

/** The reel at a place between its frames. Past its ends it comes round, or is silent. */
export function reelAt(channel: Float32Array, length: number, at: number, loop: boolean): number {
  if (length === 0) return 0
  let place = at
  if (loop) {
    place %= length
    if (place < 0) place += length
  } else if (place < 0 || place > length - 1) return 0
  const whole = Math.floor(place)
  const next = whole + 1 < length ? whole + 1 : loop ? 0 : whole
  const part = place - whole
  return channel[whole]! * (1 - part) + channel[next]! * part
}

/**
 * One block as the head reads it: from `from` to `to` in a straight line,
 * its level from `gainFrom` to `gainTo`, written into `outs` from `at`.
 */
export function readReelBlock(
  reel: readonly Float32Array[],
  loop: boolean,
  from: number,
  to: number,
  gainFrom: number,
  gainTo: number,
  outs: readonly Float32Array[],
  at: number,
  frames: number,
): void {
  const length = reel[0]?.length ?? 0
  for (let channel = 0; channel < outs.length; channel += 1) {
    const out = outs[channel]!
    const source = reel[Math.min(channel, reel.length - 1)]
    if (!source || (gainFrom === 0 && gainTo === 0)) {
      out.fill(0, at, at + frames)
      continue
    }
    for (let index = 0; index < frames; index += 1) {
      const share = index / frames
      out[at + index] = reelAt(source, length, from + (to - from) * share, loop) * (gainFrom + (gainTo - gainFrom) * share)
    }
  }
}

/** A pass of the head: where it stood at the start of each block, and where it came to rest. */
export interface ReelPass {
  /** Block starts, then the place the last block ended on: one more than there are blocks. */
  positions: Float64Array
  /** The frame of the audio clock the first block began on. */
  frame: number
}

/**
 * Reads a pass offline, as the processor played it: `channelCount` channels,
 * a block for each step of the path. `fromBlock` and `toBlock` cut a stretch
 * out of it; the level it comes in at is what the block before left.
 */
export function renderReelPath(
  reel: readonly Float32Array[],
  positions: ArrayLike<number>,
  loop: boolean,
  channelCount = Math.max(1, reel.length),
  fromBlock = 0,
  toBlock = positions.length - 1,
): Float32Array[] {
  const first = Math.max(0, fromBlock)
  const blocks = Math.max(0, Math.min(toBlock, positions.length - 1) - first)
  const outs = Array.from({ length: channelCount }, () => new Float32Array(blocks * REEL_BLOCK))
  let gain = first > 0 ? stillGain((positions[first]! - positions[first - 1]!) / REEL_BLOCK) : 0
  for (let block = 0; block < blocks; block += 1) {
    const from = positions[first + block]!
    const to = positions[first + block + 1]!
    const next = stillGain((to - from) / REEL_BLOCK)
    readReelBlock(reel, loop, from, to, gain, next, outs, block * REEL_BLOCK, REEL_BLOCK)
    gain = next
  }
  return outs
}

/** The first and last blocks of a pass in which the head moved; null when it never did. */
export function movingBlocks(positions: ArrayLike<number>, still = 0): { from: number; to: number } | null {
  let from = -1
  let to = -1
  for (let block = 0; block + 1 < positions.length; block += 1) {
    // `still` is a speed, in reel frames a frame: a head that creeps slower than it is not heard, and counts as standing.
    if (Math.abs(positions[block + 1]! - positions[block]!) <= still * REEL_BLOCK) continue
    if (from < 0) from = block
    to = block + 1
  }
  // One block more: the head's level falls away across the block after it stops.
  return from < 0 ? null : { from, to: Math.min(positions.length - 1, to + 1) }
}

/** Fades the two ends of a reel in place, so that coming round from one to the other does not click. */
export function softenReelEnds(audio: PlanarAudio): PlanarAudio {
  const frames = audio.channels[0]?.length ?? 0
  const fade = Math.min(Math.round(REEL_EDGE_SEC * audio.sampleRate), Math.floor(frames / 2))
  for (const channel of audio.channels) {
    for (let index = 0; index < fade; index += 1) {
      const share = index / fade
      channel[index]! *= share
      channel[frames - 1 - index]! *= share
    }
  }
  return audio
}

/** The speed a hand may ask of the motor: between twice backwards and twice forwards, 1 for anything that is not a number. */
export function clampReelSpeed(speed: number): number {
  if (!Number.isFinite(speed)) return 1
  return Math.min(REEL_SPEED_MAX, Math.max(-REEL_SPEED_MAX, speed))
}

/** How far a speed is from the reel's own pitch, in semitones; null at a standstill. */
export function speedSemitones(speed: number): number | null {
  return speed === 0 ? null : 12 * Math.log2(Math.abs(speed))
}
