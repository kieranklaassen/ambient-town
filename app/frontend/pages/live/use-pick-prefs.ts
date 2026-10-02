import { useSyncExternalStore } from 'react'

import { pickPrefs, type PickPrefs, type PickPrefsSnapshot } from './pick-prefs'

/** The page's stars and recent picks, and the store to change them through. */
export function usePickPrefs(): PickPrefsSnapshot & { prefs: PickPrefs } {
  const prefs = pickPrefs()
  const snapshot = useSyncExternalStore(prefs.subscribe, prefs.getSnapshot, prefs.getSnapshot)
  return { ...snapshot, prefs }
}
