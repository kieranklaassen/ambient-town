// The fingers on the glass, from its pointers: the engine reads bend, slide and what a screen feels
// (`GlassFingers`), and this adds the press of a screen that feels nothing, which is how far the finger
// has moved up from where it landed. Pure: the surface hands over its pointers and draws `held`.

import { type FingerEvent, GlassFingers, type GlassFinger, type GlassKeys, type GlassPointer } from '@kieranklaassen/live-mix'

/** A finger that rolls this far has not moved. */
const ROLL_PX = 6
/** How far up is pressed all the way: the height of the key, but no less and no more than this. */
const REACH_MIN_PX = 72
const REACH_MAX_PX = 140

export interface GlassTouchOptions {
  keys: GlassKeys
  width: number
  height: number
  settle: boolean
  /** Whether moving up is the press of a finger that lands now, asked once the screen has said what it feels. */
  byMoving: () => boolean
  /** Told the first time the screen says a finger's size or pressure. */
  onFelt: () => void
}

interface Lift {
  finger: number
  /** Where it landed, from the top. */
  landed: number
  reach: number
  press: number
}

/** Whether a pointer says anything of how it lies on the glass. A pen always does; a mouse has nothing to say. */
export function feels({ kind, pressure, width = 0, height = 0 }: GlassPointer): boolean {
  if (kind === 'mouse') return false
  if (kind === 'pen') return true
  return Math.max(width, height) > 1 || (pressure !== undefined && pressure !== 0 && pressure !== 0.5 && pressure !== 1)
}

/** A pointer that lies on the glass and says no more: the engine then reads no press off it. */
const unfelt = ({ id, x, y, timeMs, kind }: GlassPointer): GlassPointer => ({ id, x, y, timeMs, ...(kind ? { kind } : {}) })

export class GlassTouch {
  private fingers: GlassFingers
  private readonly lifts = new Map<number, Lift>()
  private felt = false

  constructor(private readonly options: GlassTouchOptions) {
    const { keys, width, height, settle } = options
    this.fingers = new GlassFingers({ keys, width, height, settle })
  }

  get held(): readonly GlassFinger[] {
    return this.fingers.held.map((finger) => {
      const lift = this.lifts.get(finger.pointer)
      return lift ? { ...finger, press: lift.press } : finger
    })
  }

  get size(): number {
    return this.fingers.held.length
  }

  down(pointer: GlassPointer): FingerEvent[] {
    if (!this.felt && pointer.kind === 'touch' && feels(pointer)) {
      this.felt = true
      this.options.onFelt()
    }
    this.lifts.delete(pointer.id)
    const byMoving = pointer.kind !== 'pen' && this.options.byMoving()
    // How large the finger is still says how hard it landed.
    const { pressure: _pressure, ...rest } = pointer
    const events = this.fingers.down(byMoving ? rest : pointer)
    const down = events.find((event) => event.type === 'down')
    if (byMoving && down) {
      const { height, keys } = this.options
      const reach = Math.min(REACH_MAX_PX, Math.max(REACH_MIN_PX, height / keys.rows))
      this.lifts.set(pointer.id, { finger: down.finger, landed: pointer.y, reach, press: 0 })
    }
    return events
  }

  move(pointer: GlassPointer): FingerEvent[] {
    const lift = this.lifts.get(pointer.id)
    if (!lift) return this.fingers.move(pointer)
    const events = this.fingers.move(unfelt(pointer))
    const press = Math.min(1, Math.max(0, (lift.landed - pointer.y - ROLL_PX) / (lift.reach - ROLL_PX)))
    if (press === lift.press) return events
    lift.press = press
    return [...events, { type: 'move', finger: lift.finger, axis: 'press', value: press }]
  }

  up(id: number): FingerEvent[] {
    this.lifts.delete(id)
    return this.fingers.up({ id })
  }

  cancel(id: number): FingerEvent[] {
    this.lifts.delete(id)
    return this.fingers.cancel({ id })
  }

  /** Every finger is lifted: the page went, or the glass did. */
  release(): FingerEvent[] {
    this.lifts.clear()
    return this.fingers.release()
  }

  tick(timeMs: number): FingerEvent[] {
    return this.fingers.tick(timeMs)
  }
}
