// The way fingers go in: what a reader of the engine says of them (`FingerEvent`s of the glass, of a
// controller with a channel for each finger, of the pads of a Push) becomes presses of the app's one
// note router, each finger with a voice of its own. So the scale lock, the tuning, the latch, the pedal
// and everything that listens to the keys hold for a finger as they do for a key (docs/fingers.md).

import type { FingerEvent } from '@kieranklaassen/live-mix'

import { FINGER_NOTE_BASE } from './finger-voices'
import type { NoteRouter } from './play-tools'

/** How hard a finger lands where a surface cannot tell: such a touch plays as a key on the screen does. */
export const FINGER_PLAIN_VELOCITY = 0.7
/** The most a hard touch adds to the level of a key. */
const SHARE_MAX = 1.25
const SHARE_MIN = 0.12

export interface FingerHandsOptions {
  /**
   * The level a finger lands with: null is the instrument's own key level, times `share`. Left out, a
   * finger that lands as a plain touch does plays at the key level, and a softer or harder one beside it.
   */
  level?: (velocity: number) => { gain: number | null; share: number }
}

const keyLevel = (velocity: number) => ({
  gain: null,
  share: Math.min(SHARE_MAX, Math.max(SHARE_MIN, velocity / FINGER_PLAIN_VELOCITY)),
})

interface Finger {
  key: number
  /** The note it moves; null where its press let a latched note go. */
  sounds: number | null
}

export class FingerHands {
  private readonly fingers = new Map<number, Finger>()

  constructor(
    private readonly router: () => NoteRouter,
    /** Names the input: two of them can hold one key. */
    private readonly source: string,
    private readonly options: FingerHandsOptions = {},
  ) {}

  play(events: Iterable<FingerEvent>): void {
    const router = this.router()
    for (const event of events) {
      if (event.type === 'down') {
        const key = Math.min(127, Math.max(0, Math.round(event.note)))
        const { gain, share } = (this.options.level ?? keyLevel)(event.velocity)
        const sounds = router.press(this.name(event.finger), key, gain, FINGER_NOTE_BASE + event.finger, share)
        this.fingers.set(event.finger, { key, sounds })
        continue
      }
      const finger = this.fingers.get(event.finger)
      if (!finger) continue
      if (event.type === 'move') {
        if (finger.sounds !== null) router.finger(finger.sounds, event.axis, event.value)
        continue
      }
      this.fingers.delete(event.finger)
      router.release(this.name(event.finger), finger.key)
    }
  }

  /** Lets go of every finger at once, past any pedal: what they lay on is gone. */
  cut(): void {
    const router = this.router()
    for (const [finger, { key }] of this.fingers) router.cut(this.name(finger), key)
    this.fingers.clear()
  }

  /** The key a finger is on, as it was struck. */
  keyOf(finger: number): number | null {
    return this.fingers.get(finger)?.key ?? null
  }

  private name(finger: number): string {
    return `${this.source}:${finger}`
  }
}
