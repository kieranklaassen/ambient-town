// What moves the picture at this moment, for whatever shows it: the levels of the music as the visuals follow them,
// where a knob that follows one stands now, and how much of a visual shows.
//
// Read on frames and never in a render. It reads the frame that was last made for a picture; while none is being
// painted it has one made, at no more than `STALE_MS` apart.

import {
  knobNow,
  presenceOf,
  sourceNow,
  type Visual,
  type VisualKnob,
  type VisualSignals,
  type VisualSource,
} from '@kieranklaassen/live-mix/visuals'

const STALE_MS = 60

/** Where the piece is as the live readings need it. */
export interface LivePlace {
  beat: number
  /** How loud a stroke is now, 0 to 1. */
  strokeLevel(strokeId: string): number
}

export class VisualLive {
  private signals: VisualSignals | null = null
  private at = -Infinity

  /** `make` has a frame made for the piece; `place` says where it is. */
  constructor(
    private readonly make: (nowMs: number) => VisualSignals,
    private readonly place: () => LivePlace,
    private readonly clock: () => number = () => performance.now(),
  ) {}

  /** A frame was made for a picture. */
  told(signals: VisualSignals): void {
    this.signals = signals
    this.at = this.clock()
  }

  private now(): VisualSignals {
    const at = this.clock()
    if (this.signals === null || at - this.at > STALE_MS) this.told(this.make(at))
    return this.signals!
  }

  /** What a source reads now, 0 to 1. For a visual's own stroke, the stroke it is linked to. */
  source(source: VisualSource, strokeId: string | null): number {
    return sourceNow(source, this.now(), source === 'stroke' && strokeId !== null ? this.place().strokeLevel(strokeId) : 0)
  }

  /** Where a knob of a visual stands now, 0 to 1. */
  knob(visual: Visual, knob: VisualKnob): number {
    return knobNow(knob, this.now(), visual.stroke === null ? 0 : this.place().strokeLevel(visual.stroke))
  }

  /** How much of a visual shows now, 0 to 1: its presence and its Level. Read before a performance thins the piece out. */
  shows(visual: Visual): number {
    const place = this.place()
    const stroke = visual.stroke === null ? 0 : place.strokeLevel(visual.stroke)
    const here = presenceOf(visual, place.beat, stroke)
    const level = visual.knobs.level
    return level === undefined ? here : here * knobNow(level, this.now(), stroke)
  }
}

/** How far a knob that follows `follows` goes to either side of where it was put, as shares of its travel. */
export function knobReach({ value, follows }: VisualKnob): { below: number; above: number } {
  if (follows === null) return { below: 0, above: 0 }
  // The two ends of what `knobNow` makes of a source at rest and full.
  if (follows === 'place') return { below: value, above: 0 }
  return { below: value * 0.85, above: Math.min(1, value * 1.5) - value }
}
