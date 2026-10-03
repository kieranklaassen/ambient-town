// The stage on the master the Tone dial of a performance moves: one filter
// over the whole mix, after the plate and the vibe's medium and ahead of
// whatever effects the arrangement puts on the master, so a limiter added
// there still comes last.
//
//   vibe stage ─► input ─┬──────────────────────────────► × direct ──┬─► output ─► master effects
//                        └─► low-pass ─► high-pass ─► × through ─────┘
//
// One dial, both ways from the middle: turned down, the low-pass closes over
// the mix until only its floor is left; turned up, the high-pass takes the
// low end away until it is thin and bright. In the middle the mix goes
// straight across and the filters are not in its way at all, so a piece that
// is not being performed sounds exactly as it did before there was a stage.
// The filters are not even made until the dial first leaves the middle: a
// bounce, whose stage nobody moves, renders two gains and nothing more.
//
// The stage is one of the master's pinned inserts and is always there, as
// the vibe's stage is. It belongs to a performance and to nothing that is
// saved: a bounce makes its own engine, whose stage is never moved.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import type { Device, ParamSpec } from '@kieranklaassen/live-mix'

/** The id the stage answers to among the master's inserts. It is no registry device. */
export const TONE_STAGE_ID = 'tone-stage'
/** Where the dial rests: the mix straight across. */
export const TONE_REST = 0.5
/** This far either side of the rest is still the rest, so a hand that lets go near the middle is out of the filter. */
export const TONE_DEAD = 0.02
/** How long the mix takes to cross between the straight path and the filters, in seconds. */
export const TONE_CROSSFADE_SEC = 0.04
/** How long the filters take to follow the dial when nobody says, in seconds. */
export const TONE_GLIDE_SEC = 0.08

/** The low-pass with the dial just under the middle, and with it all the way down. */
export const TONE_OPEN_HZ = 18_000
export const TONE_CLOSED_HZ = 180
/** The high-pass with the dial just over the middle, and with it all the way up. */
export const TONE_FLOOR_HZ = 20
export const TONE_THIN_HZ = 2_400
/** A little edge at the corner, so a sweep is heard to move. */
export const TONE_Q = 1

export interface ToneFilters {
  /** False at rest: the mix goes straight across. */
  through: boolean
  lowpassHz: number
  highpassHz: number
}

function clamp01(value: number): number {
  return Math.min(1, Math.max(0, Number.isFinite(value) ? value : TONE_REST))
}

/** Where the two filters stand for a dial at `tone` (0 … 1). Each moves by octaves, as the ear hears a sweep. */
export function toneFilters(tone: number): ToneFilters {
  const value = clamp01(tone)
  const reach = TONE_REST - TONE_DEAD
  if (value < TONE_REST - TONE_DEAD) {
    const open = value / reach
    return {
      through: true,
      lowpassHz: TONE_CLOSED_HZ * (TONE_OPEN_HZ / TONE_CLOSED_HZ) ** open,
      highpassHz: TONE_FLOOR_HZ,
    }
  }
  if (value > TONE_REST + TONE_DEAD) {
    const up = (value - TONE_REST - TONE_DEAD) / reach
    return {
      through: true,
      lowpassHz: TONE_OPEN_HZ,
      highpassHz: TONE_FLOOR_HZ * (TONE_THIN_HZ / TONE_FLOOR_HZ) ** up,
    }
  }
  return { through: false, lowpassHz: TONE_OPEN_HZ, highpassHz: TONE_FLOOR_HZ }
}

export class ToneStage implements Device {
  readonly id = TONE_STAGE_ID
  readonly input: GainNode
  readonly output: GainNode
  readonly params: Readonly<Record<string, ParamSpec>> = {}
  /** The stage has no bypass of its own: the dial at rest is the straight path. */
  bypass = false
  readonly latencySec = 0
  private readonly direct: GainNode
  /** The filtered path, made the first time the dial leaves the middle. */
  private path: { lowpass: BiquadFilterNode; highpass: BiquadFilterNode; through: GainNode } | null = null
  private toneValue = TONE_REST
  private disposed = false

  constructor(private readonly context: BaseAudioContext) {
    this.input = context.createGain()
    this.output = context.createGain()
    this.direct = context.createGain()
    this.input.connect(this.direct)
    this.direct.connect(this.output)
  }

  /** The filtered path beside the straight one: open and silent until the mix is crossed into it. */
  private filteredPath() {
    if (this.path) return this.path
    const { context } = this
    const through = context.createGain()
    through.gain.value = 0
    const lowpass = context.createBiquadFilter()
    lowpass.type = 'lowpass'
    lowpass.frequency.value = TONE_OPEN_HZ
    lowpass.Q.value = TONE_Q
    const highpass = context.createBiquadFilter()
    highpass.type = 'highpass'
    highpass.frequency.value = TONE_FLOOR_HZ
    highpass.Q.value = TONE_Q
    this.input.connect(lowpass)
    lowpass.connect(highpass)
    highpass.connect(through)
    through.connect(this.output)
    this.path = { lowpass, highpass, through }
    return this.path
  }

  /** Where the dial was last put. */
  get tone(): number {
    return this.toneValue
  }

  /** Whether the mix runs through the filters, or is on its way there. */
  get filtering(): boolean {
    return toneFilters(this.toneValue).through
  }

  setParam(): void {
    // The stage has no parameters of its own; `set` is the dial.
  }

  getParam(): number {
    return 0
  }

  /**
   * Puts the dial at `tone` (0 … 1, 0.5 the rest), the filters gliding there
   * from `at` on the audio clock over `seconds`. Coming to rest, the filters
   * open first and the mix then crosses back to the straight path.
   */
  set(tone: number, glide: { at?: number; seconds?: number } = {}): void {
    if (this.disposed) return
    const value = clamp01(tone)
    this.toneValue = value
    const now = this.context.currentTime
    const at = Math.max(now, glide.at ?? now)
    const seconds = Math.max(0, glide.seconds ?? TONE_GLIDE_SEC)
    const filters = toneFilters(value)
    // At rest and never moved: the mix is on the straight path already.
    if (!filters.through && !this.path) return
    const { lowpass, highpass, through } = this.filteredPath()
    const follow = Math.max(0.005, seconds / 4)
    for (const [param, hz] of [
      [lowpass.frequency, filters.lowpassHz],
      [highpass.frequency, filters.highpassHz],
    ] as const) {
      param.cancelScheduledValues(now)
      param.setTargetAtTime(hz, at, follow)
    }
    // Into the filters at once, while they are still open; out of them once they have opened again.
    const cross = filters.through ? at : at + seconds
    const fade = TONE_CROSSFADE_SEC / 4
    through.gain.cancelScheduledValues(now)
    through.gain.setTargetAtTime(filters.through ? 1 : 0, cross, fade)
    this.direct.gain.cancelScheduledValues(now)
    this.direct.gain.setTargetAtTime(filters.through ? 0 : 1, cross, fade)
  }

  dispose(): void {
    if (this.disposed) return
    this.disposed = true
    const { path } = this
    const made = path ? [path.lowpass, path.highpass, path.through] : []
    for (const node of [this.input, this.direct, ...made, this.output]) {
      try {
        node.disconnect()
      } catch {
        // Context may already be closed; ignore.
      }
    }
  }
}
