// The grid of a piece read by tempo, as this browser keeps it: how far apart
// its lines are, whether they are triplets, and whether what is placed lands
// on them (`audio/tempo.ts`). It is a way of looking at the piece and of
// working on it, like the zoom, so it is kept beside the zoom and not in the
// piece: a piece opened elsewhere has that place's grid, and changing the
// grid is no undo step.

import type { StorageLike } from '@kieranklaassen/live-mix'

import { GRID_STEPS, defaultGrid, type FieldGrid, type GridStep } from '@/audio/tempo'

export const GRID_STORAGE_KEY = 'ambient-live.grid'

/** A grid out of anything that was kept: what it does not say, or says wrongly, is the grid's own. */
export function gridFrom(value: unknown): FieldGrid {
  const grid = defaultGrid()
  if (typeof value !== 'object' || value === null) return grid
  const kept = value as { step?: unknown; triplet?: unknown; snap?: unknown }
  return {
    step: GRID_STEPS.includes(kept.step as GridStep) ? (kept.step as GridStep) : grid.step,
    triplet: typeof kept.triplet === 'boolean' ? kept.triplet : grid.triplet,
    snap: typeof kept.snap === 'boolean' ? kept.snap : grid.snap,
  }
}

export function readStoredGrid(storage: StorageLike | null): FieldGrid {
  try {
    const kept = storage?.getItem(GRID_STORAGE_KEY)
    return kept ? gridFrom(JSON.parse(kept)) : defaultGrid()
  } catch {
    return defaultGrid()
  }
}

export function storeGrid(storage: StorageLike | null, grid: FieldGrid): void {
  try {
    storage?.setItem(GRID_STORAGE_KEY, JSON.stringify({ step: grid.step, triplet: grid.triplet, snap: grid.snap }))
  } catch {
    // Storage can be blocked or full; the grid still works for this visit.
  }
}

/** Whether the click is on, kept beside the grid: a way of working, this browser's own, and off until it is switched on. */
export const CLICK_STORAGE_KEY = 'ambient-live.click'

export function readStoredClick(storage: StorageLike | null): boolean {
  try {
    return storage?.getItem(CLICK_STORAGE_KEY) === 'on'
  } catch {
    return false
  }
}

export function storeClick(storage: StorageLike | null, on: boolean): void {
  try {
    storage?.setItem(CLICK_STORAGE_KEY, on ? 'on' : 'off')
  } catch {
    // Storage can be blocked or full; the click still works for this visit.
  }
}
