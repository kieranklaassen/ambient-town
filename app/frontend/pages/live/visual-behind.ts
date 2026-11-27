// The picture behind the strokes: whether it is drawn there, for how long and how strong. Kept in this browser; it
// is how the page looks, and no part of a piece.

import type { StorageLike } from '@kieranklaassen/live-mix'

import { readStoredSwitch, storeSwitch } from './workstation-layout'

export const BEHIND_STORAGE_KEY = 'ambient-live.visuals-behind'
export const BEHIND_STAYS_STORAGE_KEY = 'ambient-live.visuals-behind-stays'
export const BEHIND_STRENGTH_STORAGE_KEY = 'ambient-live.visuals-behind-strength'

/** How strong the picture is behind the strokes until it is turned: they are read over it without effort. */
export const BEHIND_FIRST = 0.7
/** Never so faint that nothing is seen while it is said to be on. */
export const BEHIND_LEAST = 0.1

export interface BehindSettings {
  /** The picture lies behind the strokes. */
  on: boolean
  /** It stays there when the Visuals tab is put away. */
  stays: boolean
  /** How strong it is, from `BEHIND_LEAST` to 1. */
  strength: number
}

export const behindStrength = (value: number): number =>
  Number.isFinite(value) ? Math.min(1, Math.max(BEHIND_LEAST, Math.round(value * 100) / 100)) : BEHIND_FIRST

export function readBehind(storage: StorageLike | null): BehindSettings {
  let kept: string | null = null
  try {
    kept = storage?.getItem(BEHIND_STRENGTH_STORAGE_KEY) ?? null
  } catch {
    // A browser that lets nothing be read: as on a first visit.
  }
  return {
    on: readStoredSwitch(storage, BEHIND_STORAGE_KEY) ?? true,
    stays: readStoredSwitch(storage, BEHIND_STAYS_STORAGE_KEY) ?? false,
    strength: kept === null || kept.trim() === '' ? BEHIND_FIRST : behindStrength(Number(kept)),
  }
}

export function storeBehind(storage: StorageLike | null, settings: BehindSettings): void {
  storeSwitch(storage, BEHIND_STORAGE_KEY, settings.on)
  storeSwitch(storage, BEHIND_STAYS_STORAGE_KEY, settings.stays)
  try {
    storage?.setItem(BEHIND_STRENGTH_STORAGE_KEY, String(settings.strength))
  } catch {
    // Not kept: it lasts as long as the page.
  }
}

/** Whether the picture is drawn behind the strokes now: there is one to draw, and the tab is open or it stays. */
export function behindShown(settings: BehindSettings, { tab, some, drawn }: { tab: boolean; some: boolean; drawn: boolean }): boolean {
  return settings.on && drawn && some && (tab || settings.stays)
}
