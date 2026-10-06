// The open window: the input left listening for a long while, of which only
// what stood out from the room's steady level is kept, as short moments.
// A bird, a car door, a voice in the next room: each is a moment with the
// time it happened. The hours between are let go as they pass.
//
//   input ──→ chunks ──→ WindowListener ──→ moments (a few seconds each, capped)
//
// The steady level is followed slowly, so a room that grows louder becomes
// the room and stops standing out. Memory is bounded: a short run-up, the
// moment being made, and at most `WINDOW_MOMENTS_MAX` moments of at most
// `WINDOW_MOMENT_MAX_SEC` each. Pure: what goes in decides what comes out.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

import type { PlanarAudio } from '@kieranklaassen/live-mix'

/** How far above the steady level a sound must rise to stand out, in decibels: what Stand out may be set to. */
export const WINDOW_STAND_OUT_DB = { min: 6, max: 30, step: 1 } as const
export const WINDOW_STAND_OUT_DEFAULT_DB = 12
/** How many moments are held; past it the one that stood out least is let go. */
export const WINDOW_MOMENTS_MAX = 30
/** The longest a moment is, in seconds: one that goes on is cut there. */
export const WINDOW_MOMENT_MAX_SEC = 6
/** How much of what came just before is kept with a moment, in seconds. */
export const WINDOW_LEAD_SEC = 0.3
/** A moment is over once nothing has stood out for this long, in seconds. */
export const WINDOW_HANG_SEC = 0.8
/** The ends of a moment are faded over this, in seconds. */
export const WINDOW_EDGE_SEC = 0.01
/** The level is read in steps this long. */
export const WINDOW_HOP_SEC = 0.02
/** The steady level takes this long to follow the room up, and this long to follow it down (time constants). */
export const WINDOW_RISE_SEC = 10
export const WINDOW_FALL_SEC = 2
/** Under this (−66 dB) nothing counts as the room: a silent input has this for its steady level. */
export const WINDOW_FLOOR = 0.0005
/** The first of the listening sets the steady level and keeps no moment, for this long. */
export const WINDOW_SETTLE_SEC = 1

export function clampStandOut(db: unknown): number {
  if (typeof db !== 'number' || !Number.isFinite(db)) return WINDOW_STAND_OUT_DEFAULT_DB
  return Math.min(WINDOW_STAND_OUT_DB.max, Math.max(WINDOW_STAND_OUT_DB.min, Math.round(db)))
}

/** Something that stood out: when, how long, by how much, and its sound. */
export interface WindowMoment {
  id: number
  /** The frame its sound begins on, counted from when the listening began. */
  fromFrame: number
  durationSec: number
  /** How far its loudest step stood above the steady level, in decibels. */
  byDb: number
  audio: PlanarAudio
}

/** Every channel of these, one after another, with a gap between: the moments as one sound. */
export function joinMoments(moments: readonly WindowMoment[], gapSec = 0.25): PlanarAudio | null {
  const first = moments[0]
  if (!first) return null
  const rate = first.audio.sampleRate
  const count = Math.max(...moments.map((moment) => moment.audio.channels.length))
  const gap = Math.round(gapSec * rate)
  const frames = moments.reduce((sum, moment) => sum + (moment.audio.channels[0]?.length ?? 0), 0) + gap * (moments.length - 1)
  const channels = Array.from({ length: count }, () => new Float32Array(frames))
  let at = 0
  for (const moment of moments) {
    for (let index = 0; index < count; index += 1) {
      const source = moment.audio.channels[Math.min(index, moment.audio.channels.length - 1)]
      if (source) channels[index]!.set(source, at)
    }
    at += (moment.audio.channels[0]?.length ?? 0) + gap
  }
  return { sampleRate: rate, channels }
}

/**
 * Listens. `push` takes what the input heard, chunk after chunk in order;
 * `moments` is what stood out so far, oldest first. Nothing else of what
 * it heard is held.
 */
export class WindowListener {
  readonly sampleRate: number
  private standOut: number
  private readonly hop: number
  // The run-up: the last `lead` frames heard, a ring per channel.
  private readonly lead: number
  private rings: Float32Array[] = []
  private ringAt = 0
  private ringFilled = 0
  // The step being measured.
  private sum = 0
  private counted = 0
  // The steady level, and how many frames have been heard.
  private steady = WINDOW_FLOOR
  private heard = 0
  // The moment being made: its chunks, where it began, how long since anything stood out, and its loudest step.
  private making: { chunks: Float32Array[][]; fromFrame: number; frames: number; quiet: number; by: number } | null = null
  private kept: WindowMoment[] = []
  private nextId = 1
  private changed = false

  /** `firstId` is the id its first moment gets: one above any that is still held from a listening before. */
  constructor(sampleRate: number, standOutDb = WINDOW_STAND_OUT_DEFAULT_DB, firstId = 1) {
    this.nextId = firstId
    this.sampleRate = sampleRate
    this.standOut = clampStandOut(standOutDb)
    this.hop = Math.max(1, Math.round(WINDOW_HOP_SEC * sampleRate))
    this.lead = Math.round(WINDOW_LEAD_SEC * sampleRate)
  }

  setStandOut(db: number): void {
    this.standOut = clampStandOut(db)
  }

  /** The steady level of the room now, in decibels full scale. */
  get steadyDb(): number {
    return 20 * Math.log10(this.steady)
  }

  /** How long it has listened, in seconds. */
  get heardSec(): number {
    return this.heard / this.sampleRate
  }

  /** A moment is being made right now: something stands out. */
  get hearing(): boolean {
    return this.making !== null
  }

  /** What stood out so far, oldest first. */
  get moments(): readonly WindowMoment[] {
    return this.kept
  }

  /** Whether the moments changed since this was last asked. */
  takeChanged(): boolean {
    const was = this.changed
    this.changed = false
    return was
  }

  /** How many seconds of sound the moments hold. */
  get heldSec(): number {
    return this.kept.reduce((sum, moment) => sum + moment.durationSec, 0)
  }

  drop(id: number): boolean {
    const before = this.kept.length
    this.kept = this.kept.filter((moment) => moment.id !== id)
    return this.kept.length !== before
  }

  clear(): void {
    this.kept = []
  }

  /** What the input heard next: every channel as long as the first. */
  push(channels: readonly Float32Array[]): void {
    const frames = channels[0]?.length ?? 0
    if (frames === 0) return
    if (this.rings.length !== channels.length) {
      this.rings = channels.map(() => new Float32Array(Math.max(1, this.lead)))
      this.ringAt = 0
      this.ringFilled = 0
    }
    let from = 0
    while (from < frames) {
      const take = Math.min(frames - from, this.hop - this.counted)
      for (const channel of channels) {
        for (let index = from; index < from + take; index += 1) this.sum += channel[index]! * channel[index]!
      }
      this.counted += take
      const part = channels.map((channel) => channel.subarray(from, from + take))
      if (this.making) {
        this.making.chunks.push(part.map((one) => one.slice()))
        this.making.frames += take
      }
      this.remember(part)
      this.heard += take
      from += take
      if (this.counted === this.hop) this.step()
    }
  }

  /** The run-up ring takes what was just heard. */
  private remember(part: readonly Float32Array[]): void {
    const size = this.rings[0]?.length ?? 0
    if (size === 0) return
    const frames = part[0]?.length ?? 0
    for (let index = 0; index < frames; index += 1) {
      for (let channel = 0; channel < this.rings.length; channel += 1) this.rings[channel]![this.ringAt] = part[channel]![index]!
      this.ringAt = (this.ringAt + 1) % size
    }
    this.ringFilled = Math.min(size, this.ringFilled + frames)
  }

  /** The run-up as it stands, oldest first, less the last `less` frames. */
  private runUp(less: number): Float32Array[] {
    const size = this.rings[0]?.length ?? 0
    const length = Math.max(0, this.ringFilled - less)
    return this.rings.map((ring) => {
      const out = new Float32Array(length)
      const start = (this.ringAt - this.ringFilled + size * 2) % size
      for (let index = 0; index < length; index += 1) out[index] = ring[(start + index) % size]!
      return out
    })
  }

  /** A step of the level has been heard: the steady level follows, and a moment begins, goes on or ends. */
  private step(): void {
    const level = Math.sqrt(this.sum / (this.counted * Math.max(1, this.rings.length)))
    this.sum = 0
    this.counted = 0
    const hopSec = this.hop / this.sampleRate
    const settling = this.heard <= WINDOW_SETTLE_SEC * this.sampleRate
    if (settling) {
      // The first of it is the room: the steady level goes straight to what is heard.
      this.steady = Math.max(WINDOW_FLOOR, this.heard <= this.hop ? level : this.steady + (level - this.steady) * 0.2)
      return
    }
    const ratio = level / this.steady
    const stands = ratio >= 10 ** (this.standOut / 20)
    // While something stands out the room is followed up only slowly: a sound that stays becomes the room.
    // Followed in decibels, so that one loud call barely moves it and the quiet after it is still the room.
    const toward = Math.max(WINDOW_FLOOR, level)
    const over = toward > this.steady ? WINDOW_RISE_SEC : WINDOW_FALL_SEC
    this.steady *= (toward / this.steady) ** (1 - Math.exp(-hopSec / over))
    const by = 20 * Math.log10(Math.max(ratio, 1e-9))
    if (!this.making) {
      if (!stands) return
      // It begins a little before it stood out: the run-up, less the step that was just heard, then that step.
      const lead = this.runUp(this.hop)
      const last = this.rings.map((_, channel) => this.runUp(0)[channel]!.subarray(Math.max(0, this.ringFilled - this.hop)))
      this.making = {
        chunks: [lead, last.map((one) => one.slice())],
        fromFrame: this.heard - (lead[0]?.length ?? 0) - (last[0]?.length ?? 0),
        frames: (lead[0]?.length ?? 0) + (last[0]?.length ?? 0),
        quiet: 0,
        by,
      }
      return
    }
    const making = this.making
    if (stands) {
      making.quiet = 0
      making.by = Math.max(making.by, by)
    } else {
      making.quiet += this.hop
    }
    const hang = Math.round(WINDOW_HANG_SEC * this.sampleRate)
    const most = Math.round(WINDOW_MOMENT_MAX_SEC * this.sampleRate)
    if (making.quiet >= hang || making.frames >= most) this.finish(Math.min(making.quiet, hang))
  }

  /** The moment being made is over: it is kept, less most of the quiet at its end. */
  private finish(quiet: number): void {
    const making = this.making
    this.making = null
    if (!making) return
    // A fifth of a second of the quiet after it stays, so its end is not clipped.
    const trim = Math.max(0, quiet - Math.round(0.2 * this.sampleRate))
    const frames = Math.min(making.frames - trim, Math.round(WINDOW_MOMENT_MAX_SEC * this.sampleRate))
    if (frames <= 0) return
    const count = making.chunks[0]?.length ?? 0
    const channels = Array.from({ length: count }, () => new Float32Array(frames))
    let at = 0
    for (const chunk of making.chunks) {
      const size = Math.min(chunk[0]?.length ?? 0, frames - at)
      if (size <= 0) break
      for (let channel = 0; channel < count; channel += 1) channels[channel]!.set(chunk[channel]!.subarray(0, size), at)
      at += size
    }
    const fade = Math.min(Math.round(WINDOW_EDGE_SEC * this.sampleRate), frames >> 1)
    for (const channel of channels) {
      for (let index = 0; index < fade; index += 1) {
        channel[index]! *= index / fade
        channel[frames - 1 - index]! *= index / fade
      }
    }
    this.kept.push({
      id: this.nextId++,
      fromFrame: making.fromFrame,
      durationSec: frames / this.sampleRate,
      byDb: Math.round(making.by * 10) / 10,
      audio: { sampleRate: this.sampleRate, channels },
    })
    // Past what it may hold, the one that stood out least goes.
    while (this.kept.length > WINDOW_MOMENTS_MAX) {
      let least = 0
      for (let index = 1; index < this.kept.length; index += 1) {
        if (this.kept[index]!.byDb < this.kept[least]!.byDb) least = index
      }
      this.kept.splice(least, 1)
    }
    this.changed = true
  }

  /** The listening ends: a moment still being made is kept as far as it got. */
  end(): void {
    if (this.making) this.finish(this.making.quiet)
  }
}
