// Fingers tapped together on the paint field, as in a drawing app: two take
// the last step back, three bring it again. A tap is fingers that land
// together, stay where they landed and are all gone again within a moment.
// Anything else two fingers do is a pinch, or a hand at rest. The rule is
// pure, so it is testable without a screen; the field's handlers in
// `timeline.tsx` tell it what the fingers do.

/** The third finger of a tap lands within this long of the first: the measure two fingers have for landing together. */
export const FINGER_TAP_LAND_MS = 250
/** Every finger of a tap is gone again within this long of the first landing. A hand laid on the field stays longer. */
export const FINGER_TAP_MS = 400
/** A finger that taps stays within this far of where it landed, in px. */
export const FINGER_TAP_SLOP_PX = 10

/** What a tap asks for: two fingers undo, three redo. */
export type FingerTapAction = 'undo' | 'redo'

/** Fingers that landed together and may yet turn out to be a tap. */
export interface FingerTap {
  /** When the first of them landed. */
  at: number
  /** The ones still on the screen. */
  down: Set<number>
  /** How many landed in all. */
  fingers: number
  /** It is no tap any more: one moved, came late or was taken back, or the pen came down. */
  broken: boolean
}

/** Two fingers have landed together, the first of them at `at`. */
export function startFingerTap(at: number, first: number, second: number): FingerTap {
  return { at, down: new Set([first, second]), fingers: 2, broken: false }
}

/**
 * Another finger lands. With the two, in time, it makes the tap one of three;
 * a fourth, or one that comes late or after one of them has lifted, makes it
 * no tap at all.
 */
export function joinFingerTap(tap: FingerTap, id: number, now: number): void {
  if (tap.down.has(id)) return
  const whole = tap.down.size === tap.fingers
  if (!whole || tap.fingers >= 3 || now - tap.at > FINGER_TAP_LAND_MS) tap.broken = true
  tap.down.add(id)
  tap.fingers += 1
}

/** A finger of the tap is this far from where it landed: too far, and it is no tap. */
export function strayFingerTap(tap: FingerTap, id: number, travelPx: number): void {
  if (tap.down.has(id) && travelPx > FINGER_TAP_SLOP_PX) tap.broken = true
}

/**
 * A finger lifts, or the system takes it back. What the tap asks for once the
 * last one is gone, or null: while one is still down, and when it was no tap.
 */
export function liftFingerTap(tap: FingerTap, id: number, now: number, cancelled = false): FingerTapAction | null {
  if (!tap.down.delete(id)) return null
  if (cancelled) tap.broken = true
  if (tap.down.size > 0 || tap.broken) return null
  if (now - tap.at > FINGER_TAP_MS) return null
  return tap.fingers === 2 ? 'undo' : 'redo'
}

/** Every finger of it has lifted: there is nothing more to wait for. */
export function fingerTapOver(tap: FingerTap): boolean {
  return tap.down.size === 0
}
