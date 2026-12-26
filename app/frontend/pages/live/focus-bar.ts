// Which bar focus mode has under the field, kept between visits: the hand to draw with, the perform bar,
// or the glass to play on. It was one switch while there were two bars, and that is still read and
// written, so a browser that opens an earlier page again finds the bar it knows.

import type { StorageLike } from '@kieranklaassen/live-mix'

import { FOCUS_PERFORM_STORAGE_KEY, type FocusBar } from './perform-strip'
import { readStoredSwitch, storeSwitch } from './workstation-layout'

export const FOCUS_BARS: readonly FocusBar[] = ['hand', 'perform', 'play']
export const FOCUS_BAR_STORAGE_KEY = 'ambient-live.focus-bar'

export function readFocusBar(storage: StorageLike | null): FocusBar {
  let kept: string | null = null
  try {
    kept = storage?.getItem(FOCUS_BAR_STORAGE_KEY) ?? null
  } catch {
    // Storage that cannot be read holds nothing.
  }
  const perform = readStoredSwitch(storage, FOCUS_PERFORM_STORAGE_KEY) === true
  // The switch is the later word where the two do not agree: an earlier page wrote it.
  if (kept === 'play' && !perform) return 'play'
  return perform ? 'perform' : 'hand'
}

export function storeFocusBar(storage: StorageLike | null, bar: FocusBar): void {
  storeSwitch(storage, FOCUS_PERFORM_STORAGE_KEY, bar === 'perform')
  try {
    storage?.setItem(FOCUS_BAR_STORAGE_KEY, bar)
  } catch {
    // No room, or none given: the choice holds for this visit.
  }
}
