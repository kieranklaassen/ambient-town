// The way a stroke is shown to be played while a person sets it: what was
// last asked for here, until the stroke takes it. The audio of a way's
// passes is made before the stroke takes the way (`giveWay` in index.tsx),
// so for a moment the stroke has less than was asked, and whoever shows the
// way (the Way part of a stroke's menu, `stroke-menu.tsx`, and of Randomize
// in the bottom bar, `randomize-block.tsx`) shows the ask.

import { useState } from 'react'

import {
  DEFAULT_WAY_ORDER,
  anotherWay,
  sameWay,
  wayName,
  type WayAsk,
  type WayChoice,
  type WayOrder,
  type WayShown,
} from './stroke-ways'
import type { SampleRegion } from './timeline-model'

/** What the model says of a stroke's way (`wayShown` in `stroke-ways.ts`), as the page hands it down. */
export interface StrokeWayShown extends WayShown {
  /** How many asks for this stroke's way have ended, whether the stroke took the way or not. */
  asksEnded: number
}

/** What was last asked of the stroke's way here, until the stroke takes it or the ask ends: `id` null is no way. */
export interface WayDraft {
  id: string | null
  far?: number
  order?: WayOrder
  holds?: number
}

/** A stroke's way as it is shown while it is set. */
export interface WayInHand {
  /** The way shown: what was last asked for here, or else the stroke's own. Null is no way. */
  wayId: string | null
  /** The way shown is the stroke's own: How far is read off the notes for that one, and a way just asked for has its own. */
  ownShown: boolean
  order: WayOrder
  holds: number
  /** How far as it was asked for here, in per cent, where it was. */
  askedFar: number | undefined
  /** The ways the stroke can be given, family after family. */
  listed: WayChoice[]
  /** The way Another way would set; undefined where there is no other. */
  next: string | undefined
  /** The stroke's way where the list does not have it: its notes are not here, or the way has nothing different to play on them now. */
  unlisted: string | null
  /** Said beside the heading: the way, and how many different passes it has. */
  aside: string | undefined
  /** Asks for the way to be as it is with `change`: another way starts at its own How far. */
  ask: (change: Partial<WayDraft>) => void
}

/**
 * The way of `stroke` as it is shown while it is set, and the way to ask
 * for another. What was asked here is let go when the stroke's way changes
 * under it, when an ask for it ends, and when it is another stroke.
 */
export function useWayDraft(stroke: Pick<SampleRegion, 'id' | 'way'>, way: StrokeWayShown, seed: number, onWay: (ask: WayAsk) => void): WayInHand {
  const hasWay = stroke.way
  const [draft, setDraft] = useState<WayDraft | null>(null)
  const [seen, setSeen] = useState({ of: stroke.id, has: hasWay, asksEnded: way.asksEnded })
  if (seen.of !== stroke.id || !sameWay(seen.has, hasWay) || seen.asksEnded !== way.asksEnded) {
    setSeen({ of: stroke.id, has: hasWay, asksEnded: way.asksEnded })
    setDraft(null)
  }
  // What was asked of another stroke is not this one's: the state above lets it go on the next render.
  const mine = seen.of === stroke.id ? draft : null
  const wayId = mine ? mine.id : (hasWay?.id ?? null)
  const ownShown = hasWay !== undefined && wayId === hasWay.id
  const listed = way.offered.families.flatMap((family) => family.ways)
  const ask = (change: Partial<WayDraft>) => {
    const from: WayDraft = mine ?? { id: hasWay?.id ?? null }
    // Another way starts at its own How far: what was asked of the one before is not carried to it.
    const to: WayDraft = change.id !== undefined && change.id !== from.id ? { id: change.id, order: from.order, holds: from.holds } : { ...from, ...change }
    setDraft(to)
    if (to.id === null) {
      onWay({ way: null })
      return
    }
    onWay({
      // The way is said where it is another than the stroke has: an order or a length alone is set from the stroke's own word.
      ...(to.id === hasWay?.id ? {} : { way: to.id }),
      ...(to.far === undefined ? {} : { far: to.far }),
      ...(to.order === undefined ? {} : { order: to.order }),
      ...(to.holds === undefined ? {} : { holds: to.holds }),
    })
  }
  return {
    wayId,
    ownShown,
    order: mine?.order ?? hasWay?.order ?? DEFAULT_WAY_ORDER,
    holds: mine?.holds ?? hasWay?.holds ?? 1,
    askedFar: mine?.far,
    listed,
    next: anotherWay(listed.map((each) => each.id), seed, wayId ?? undefined),
    unlisted: wayId !== null && !listed.some((each) => each.id === wayId) ? wayId : null,
    aside: wayId === null ? undefined : ownShown && way.now && way.now.passes >= 2 ? `${wayName(wayId)} · ${way.now.passes} passes` : wayName(wayId),
    ask,
  }
}
