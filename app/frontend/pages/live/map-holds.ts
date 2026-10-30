// Buttons that are held. Most of what a key, a pad or a pedal is given to is
// pressed: the press does what a click does, and its coming up means nothing.
// A few work while they are down, as the Freeze cell does under the pointer:
// down holds, up lets go. For those the coming up has to be heard too.
//
// The control surface fires an action on a press and says nothing of the
// release, so this listens beside it: it notes which source went down on a
// held action, and when that source comes up (a key or a pad let go, a pedal
// back under the middle of its travel) it lets the action go.
//
// Pure apart from the surfaces it listens to; no React, no DOM.

import {
  normalizeInput,
  sourceKey,
  sourceMatches,
  type ControlEvent,
  type ControlSurface,
  type Mapping,
  type MappingTable,
} from '@kieranklaassen/live-mix'

/** What a held action does as the thing it was given goes down, and as the last of them comes up. */
export interface HeldAction {
  press: () => void
  release: () => void
}

export interface HeldActions {
  /**
   * Lets go of everything that is held down, or of what one surface's
   * sources hold: the keys, when the window stops hearing them.
   */
  liftAll(surface?: ControlSurface): void
  /** Stops listening. Nothing is let go: the page that asks is going, and lets go of its own. */
  stop(): void
}

/**
 * Whether an event is its source coming up: a key or a pad let go, or a pedal,
 * a knob or a fader back under the middle of the travel its mapping reads.
 */
export function isLift(mapping: Mapping, event: ControlEvent): boolean {
  if (event.kind === 'trigger') return !event.on
  return normalizeInput(mapping.input, event.value) < 0.5
}

/**
 * Follows the surfaces for the held actions among what they are mapped to.
 * `held` answers for an action id that is held, and for no other: asked at
 * every press and release, so it acts on the page as it is then.
 *
 * A held action may have a key and a controller both, and is down while
 * either is: it is let go when the last of them comes up. A source that is
 * taken off its action while it is down can no longer say when it comes up,
 * so it lets go then.
 */
export function followHeldActions(
  surfaces: readonly ControlSurface[],
  held: (id: string) => HeldAction | undefined,
): HeldActions {
  // By action id, the sources that are down on it: `<surface>:<source>`.
  const down = new Map<string, Set<string>>()
  const holder = (surface: number, mapping: Mapping) => `${surface}:${sourceKey(mapping.source)}`

  const lift = (id: string, by: string) => {
    const holders = down.get(id)
    if (!holders?.delete(by) || holders.size > 0) return
    down.delete(id)
    held(id)?.release()
  }

  const liftGone = (surface: number, table: MappingTable) => {
    const still = new Set<string>()
    for (const mapping of table) {
      if (mapping.target.kind === 'action') still.add(`${mapping.target.id}\n${holder(surface, mapping)}`)
    }
    for (const [id, holders] of [...down]) {
      for (const by of [...holders]) {
        if (by.startsWith(`${surface}:`) && !still.has(`${id}\n${by}`)) lift(id, by)
      }
    }
  }

  const stops = surfaces.map((surface, index) =>
    surface.onChange((change) => {
      switch (change.type) {
        case 'applied': {
          // The press itself is the action's own (`press`, through the surface): here it is only noted who made it.
          const { target, mapping } = change.change
          if (change.change.kind !== 'trigger' || target.kind !== 'action' || !held(target.id)) return
          const holders = down.get(target.id) ?? new Set<string>()
          holders.add(holder(index, mapping))
          down.set(target.id, holders)
          return
        }
        case 'event': {
          if (down.size === 0) return
          for (const mapping of surface.table) {
            const { target } = mapping
            if (target.kind !== 'action' || !down.has(target.id)) continue
            if (!sourceMatches(mapping.source, change.event.source) || !isLift(mapping, change.event)) continue
            lift(target.id, holder(index, mapping))
          }
          return
        }
        case 'table':
          if (down.size > 0) liftGone(index, change.table)
          return
        default:
          return
      }
    }),
  )

  return {
    liftAll(surface) {
      const index = surface ? surfaces.indexOf(surface) : -1
      if (surface && index < 0) return
      for (const [id, holders] of [...down]) {
        for (const by of [...holders]) {
          if (!surface || by.startsWith(`${index}:`)) lift(id, by)
        }
      }
    },
    stop() {
      for (const stop of stops) stop()
      down.clear()
    },
  }
}
