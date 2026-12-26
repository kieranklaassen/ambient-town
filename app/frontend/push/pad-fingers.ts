// The pads of a Push where they are keys: each finger has a note of its own, which it presses, and on a
// device that says where a finger lies bends and slides too (docs/fingers.md). They go in through the same
// router as the glass and the keys, so the latch, the scale lock, the pedal and the tuning hold for them.

import { PushFingers, type PushEvent, type PushPadLayoutOptions } from '@kieranklaassen/live-mix'

import { FingerHands } from '@/audio/finger-hands'
import { velocityToGain } from '@/audio/midi'
import type { NoteRouter } from '@/audio/play-tools'

export class PadFingers {
  private readonly fingers = new PushFingers({ layout: { layout: 'in-key', root: 0, steps: [], octave: 3 } })
  private readonly hands: FingerHands
  /** The key each pad that is down plays, by its place from the lowest row up. */
  private readonly held = new Map<number, number>()
  private router: NoteRouter | null = null

  constructor(source: string) {
    this.hands = new FingerHands(() => this.router!, source, {
      level: (velocity) => ({ gain: velocityToGain(velocity * 127), share: 1 }),
    })
  }

  /** The keys that are down. */
  get keys(): Iterable<number> {
    return this.held.values()
  }

  strike(router: NoteRouter, layout: PushPadLayoutOptions, row: number, column: number, velocity: number): void {
    this.router = router
    this.fingers.layout = layout
    const events = this.fingers.read({ type: 'pad', row, column, on: true, velocity })
    this.hands.play(events)
    for (const event of events) if (event.type === 'down') this.held.set(row * 8 + column, event.note)
  }

  /** What a finger on a pad does while it lies there. Nothing for a pad that plays no note. */
  move(event: PushEvent): void {
    if (this.router) this.hands.play(this.fingers.read(event))
  }

  lift(row: number, column: number): void {
    if (!this.held.delete(row * 8 + column) || !this.router) return
    this.hands.play(this.fingers.read({ type: 'pad', row, column, on: false, velocity: 0 }))
  }

  /** Lifts every finger: the device is gone. */
  release(): void {
    this.held.clear()
    if (this.router) this.hands.play(this.fingers.release())
  }
}
