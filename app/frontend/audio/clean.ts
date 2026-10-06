// Clean: a sound with the sudden loud parts taken out of it. A slammed
// door, a cough, a knock on the microphone stand: found by where the level
// jumps well above what is steady around it, shown to the person, and cut
// only where they say. What is left is joined over a short crossfade.
//
//   the sound ──→ findLoudParts ──→ parts, ringed on the wave
//   the sound + the parts picked ──→ cleanCuts ──→ a cleaned copy
//
// It finds loud and sudden, nothing else: it does not know a voice from a
// door, and a quiet voice under music is not found at all. Pure: the same
// sound and the same cuts make the same copy.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import { detectOnsets, type PlanarAudio } from '@kieranklaassen/live-mix'

/** A stretch of a sound, in seconds from its start. */
export interface CleanSpan {
  fromSec: number
  toSec: number
}

/** How what is left is joined where a part was cut. */
export type CleanJoin = 'close' | 'fill'
export const CLEAN_JOINS: readonly CleanJoin[] = ['close', 'fill']
export const CLEAN_JOIN_LABELS: Record<CleanJoin, string> = { close: 'Close up', fill: 'Fill' }

/** The crossfade at a join, in milliseconds: what Fade may be set to. */
export const CLEAN_FADE_MS = { min: 2, max: 500, step: 1 } as const
export const CLEAN_FADE_DEFAULT_MS = 30
/** The longest sound that is opened to be cleaned, in seconds. */
export const CLEAN_MAX_SEC = 600
/** A part cut by hand where none was found is this long to begin with, in seconds. */
export const CLEAN_HAND_SEC = 0.25
/** No part is shorter than this, in seconds. */
export const CLEAN_MIN_SEC = 0.01

/** The level is read in steps this long. */
const HOP_SEC = 0.005
/** What is steady is the median level over this long either side. */
const STEADY_REACH_SEC = 1
/** The steady level is worked out this often, and held between. */
const STEADY_EVERY_SEC = 0.05
/** Under this (−50 dB) nothing counts as steady: a part in silence stands out from here. */
const STEADY_FLOOR = 0.003
/** A part is this many times the steady level (+12 dB) or more. */
export const CLEAN_RISE = 4
/** It has ended once the level is back within this many times the steady level (+4 dB). */
const SETTLED = 1.6
/** Two loud stretches closer than this are one part. */
const BRIDGE_SEC = 0.04
/** A part gets there fast: from near the steady level to loud within this. */
const SUDDEN_SEC = 0.04
/** A loud stretch longer than this is not a part: it is what the sound is. */
export const CLEAN_PART_MAX_SEC = 1.5
/** The ring of a part is followed for at most this long past where it stopped being loud. */
const TAIL_MAX_SEC = 0.5
/** A part begins this long ahead of its rise, and ends this long after it has settled. */
const LEAD_SEC = 0.012
const TRAIL_SEC = 0.02

export function clampCleanFade(ms: unknown): number {
  if (typeof ms !== 'number' || !Number.isFinite(ms)) return CLEAN_FADE_DEFAULT_MS
  return Math.min(CLEAN_FADE_MS.max, Math.max(CLEAN_FADE_MS.min, Math.round(ms)))
}

/** The level of every step: the root mean square of the loudest channel. */
function levels(audio: PlanarAudio, hop: number): Float32Array {
  const frames = audio.channels[0]?.length ?? 0
  const out = new Float32Array(Math.ceil(frames / hop))
  for (const channel of audio.channels) {
    for (let step = 0; step < out.length; step += 1) {
      const end = Math.min(frames, (step + 1) * hop)
      let sum = 0
      for (let index = step * hop; index < end; index += 1) sum += channel[index]! * channel[index]!
      const level = Math.sqrt(sum / Math.max(1, end - step * hop))
      if (level > out[step]!) out[step] = level
    }
  }
  return out
}

/** What is steady around every step: the median of the levels either side of it. */
function steadyLevels(level: Float32Array, hopSec: number): Float32Array {
  const reach = Math.round(STEADY_REACH_SEC / hopSec)
  const every = Math.max(1, Math.round(STEADY_EVERY_SEC / hopSec))
  const out = new Float32Array(level.length)
  for (let at = 0; at < level.length; at += every) {
    const window = Array.from(level.subarray(Math.max(0, at - reach), Math.min(level.length, at + reach + 1))).sort((a, b) => a - b)
    const median = Math.max(STEADY_FLOOR, window[window.length >> 1] ?? 0)
    out.fill(median, at, Math.min(level.length, at + every))
  }
  return out
}

/**
 * The sudden loud parts of a sound, in order. A part is a stretch that
 * rises fast to well above what is steady around it (a rise the engine's
 * onset finder hears too, or one that gets there within a few
 * hundredths of a second) and is over soon: a sound that is loud all
 * along has none. Each runs from just ahead of its rise to where its ring
 * has settled.
 */
export function findLoudParts(audio: PlanarAudio): CleanSpan[] {
  const frames = audio.channels[0]?.length ?? 0
  const rate = audio.sampleRate
  if (frames === 0 || !(rate > 0)) return []
  const hop = Math.max(1, Math.round(HOP_SEC * rate))
  const hopSec = hop / rate
  const level = levels(audio, hop)
  const steady = steadyLevels(level, hopSec)
  const onsets = detectOnsets(audio.channels, rate)
  const bridge = Math.round(BRIDGE_SEC / hopSec)
  const sudden = Math.max(1, Math.round(SUDDEN_SEC / hopSec))
  const parts: CleanSpan[] = []
  let step = 0
  while (step < level.length) {
    if (level[step]! < steady[step]! * CLEAN_RISE) {
      step += 1
      continue
    }
    // A loud stretch: it runs on while it is loud, over gaps too short to be an end.
    const from = step
    let last = step
    for (let at = step + 1; at < level.length && at - last <= bridge; at += 1) {
      if (level[at]! >= steady[at]! * CLEAN_RISE) last = at
    }
    step = last + 1
    if ((last + 1 - from) * hopSec > CLEAN_PART_MAX_SEC) continue
    // Sudden: it was near the steady level a moment before (or the sound begins with it), or the onset finder heard it.
    const before = Math.max(0, from - sudden)
    let calm = from === 0
    for (let at = before; at < from; at += 1) {
      if (level[at]! < steady[at]! * SETTLED) calm = true
    }
    const fromSec = from * hopSec
    const heard = onsets.some((onset) => Math.abs(onset - fromSec) <= SUDDEN_SEC + hopSec)
    if (!calm && !heard) continue
    // Its ring: on until the level has settled.
    let end = last + 1
    const most = Math.min(level.length, end + Math.round(TAIL_MAX_SEC / hopSec))
    while (end < most && level[end]! >= steady[end]! * SETTLED) end += 1
    step = Math.max(step, end)
    const part = { fromSec: Math.max(0, fromSec - LEAD_SEC), toSec: Math.min(frames / rate, end * hopSec + TRAIL_SEC) }
    const prior = parts[parts.length - 1]
    if (prior && part.fromSec <= prior.toSec) prior.toSec = Math.max(prior.toSec, part.toSec)
    else parts.push(part)
  }
  return parts
}

/** The cuts in order, held inside the sound, with those that touch made one; in frames. */
export function cleanCutFrames(cuts: readonly CleanSpan[], frames: number, sampleRate: number): { from: number; to: number }[] {
  const sorted = cuts
    .map((cut) => ({
      from: Math.min(frames, Math.max(0, Math.round(Math.min(cut.fromSec, cut.toSec) * sampleRate))),
      to: Math.min(frames, Math.max(0, Math.round(Math.max(cut.fromSec, cut.toSec) * sampleRate))),
    }))
    .filter((cut) => cut.to > cut.from)
    .sort((a, b) => a.from - b.from)
  const out: { from: number; to: number }[] = []
  for (const cut of sorted) {
    const prior = out[out.length - 1]
    if (prior && cut.from <= prior.to) prior.to = Math.max(prior.to, cut.to)
    else out.push({ ...cut })
  }
  return out
}

/** An equal-power crossfade: how much of what goes and of what comes, `share` of the way across. */
const going = (share: number) => Math.cos((share * Math.PI) / 2)
const coming = (share: number) => Math.sin((share * Math.PI) / 2)

/**
 * Close up: the cuts are taken out and what is left is moved together, so
 * the copy is shorter. At each join what goes fades out as what comes fades
 * in, over the fade, both taken from what is kept: nothing of a cut part is
 * in the copy.
 */
function closeUp(channel: Float32Array, cuts: readonly { from: number; to: number }[], fade: number): Float32Array {
  const frames = channel.length
  const kept: { from: number; to: number }[] = []
  let at = 0
  for (const cut of cuts) {
    if (cut.from > at) kept.push({ from: at, to: cut.from })
    at = cut.to
  }
  if (at < frames) kept.push({ from: at, to: frames })
  const out = new Float32Array(kept.reduce((sum, part) => sum + part.to - part.from, 0))
  let length = 0
  kept.forEach((part, index) => {
    const size = part.to - part.from
    // The first part of a sound that begins with a cut fades in from nothing; every later one crosses with the end of what is there.
    const first = index === 0
    const over = first ? (part.from > 0 ? Math.min(fade, size) : 0) : Math.min(fade, size, length)
    const start = first ? 0 : length - over
    for (let frame = 0; frame < size; frame += 1) {
      const sample = channel[part.from + frame]!
      if (frame >= over) out[start + frame] = sample
      else if (first) out[start + frame] = sample * coming((frame + 0.5) / over)
      else out[start + frame] = out[start + frame]! * going((frame + 0.5) / over) + sample * coming((frame + 0.5) / over)
    }
    length = start + size
  })
  // A sound that ends with a cut fades out to nothing.
  const lastCut = cuts[cuts.length - 1]
  if (lastCut && lastCut.to >= frames) {
    const over = Math.min(fade, length)
    for (let frame = 0; frame < over; frame += 1) out[length - over + frame]! *= going((frame + 0.5) / over)
  }
  return out.subarray(0, length)
}

/**
 * Fill: the copy is as long as the sound. Each cut is filled with what is
 * beside it: the sound just before it, turned round so it carries on from
 * the join without a step, and the sound just after it, turned round the
 * same way, with the one crossing to the other in the middle over the fade.
 */
function fill(channel: Float32Array, cuts: readonly { from: number; to: number }[], fade: number): Float32Array {
  const frames = channel.length
  const out = channel.slice()
  const inCut = (frame: number) => cuts.some((cut) => frame >= cut.from && frame < cut.to)
  /** What lies beside the cut at this mirrored place; nothing where that is outside the sound or in a cut itself. */
  const beside = (frame: number) => (frame < 0 || frame >= frames || inCut(frame) ? 0 : channel[frame]!)
  for (const cut of cuts) {
    const size = cut.to - cut.from
    const over = Math.max(1, Math.min(fade, size))
    const crossFrom = (size - over) / 2
    // With nothing on one side, the other fills the whole of it.
    const hasBefore = cut.from > 0
    const hasAfter = cut.to < frames
    for (let frame = 0; frame < size; frame += 1) {
      const before = beside(cut.from - 1 - frame)
      const after = beside(cut.to + (size - 1 - frame))
      const share = !hasBefore ? 1 : !hasAfter ? 0 : Math.min(1, Math.max(0, (frame + 0.5 - crossFrom) / over))
      out[cut.from + frame] = before * going(share) + after * coming(share)
    }
  }
  return out
}

/**
 * The sound with these parts cut out of it and joined: a copy, the sound
 * itself is left as it is. `fadeSec` is the crossfade at a join.
 */
export function cleanCuts(audio: PlanarAudio, cuts: readonly CleanSpan[], join: CleanJoin, fadeSec: number): PlanarAudio {
  const frames = audio.channels[0]?.length ?? 0
  const spans = cleanCutFrames(cuts, frames, audio.sampleRate)
  const fade = Math.max(1, Math.round(fadeSec * audio.sampleRate))
  return {
    sampleRate: audio.sampleRate,
    channels: audio.channels.map((channel) => (spans.length === 0 ? channel.slice() : join === 'close' ? closeUp(channel, spans, fade).slice() : fill(channel, spans, fade))),
  }
}

/** How long the cleaned copy is, in seconds. */
export function cleanedSec(durationSec: number, cuts: readonly CleanSpan[], join: CleanJoin, fadeSec: number, sampleRate: number): number {
  if (join === 'fill') return durationSec
  const frames = Math.round(durationSec * sampleRate)
  const copy = cleanCuts({ sampleRate, channels: [new Float32Array(frames)] }, cuts, 'close', fadeSec)
  return copy.channels[0]!.length / sampleRate
}

/** Where a place in the sound is in the cleaned copy, in seconds: for a place ahead of the first cut it is the same place. */
export function cleanedPlace(sec: number, cuts: readonly CleanSpan[], join: CleanJoin): number {
  if (join === 'fill') return sec
  let gone = 0
  for (const cut of cuts) {
    const from = Math.min(cut.fromSec, cut.toSec)
    const to = Math.max(cut.fromSec, cut.toSec)
    if (sec >= to) gone += to - from
    else if (sec > from) gone += sec - from
  }
  return Math.max(0, sec - gone)
}
