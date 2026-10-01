import { useCallback, useEffect, useRef, useState, useSyncExternalStore } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import { Arrangement, type ArrangementSnapshot } from './arrangement'
import {
  SAVE_DELAY_MS,
  readStoredArrangement,
  storeArrangement,
  type SaveState,
} from './arrangement-storage'

interface UseArrangement extends ArrangementSnapshot {
  arrangement: Arrangement
  saveState: SaveState
  /** Writes the save now instead of a moment after the last change. */
  saveNow: () => void
}

/**
 * The arrangement for the page's life: read from the browser's storage when
 * the page opens, redrawn on every change, and written back a moment after
 * each one.
 */
export function useArrangement(storage: StorageLike | null): UseArrangement {
  const [arrangement] = useState(() => new Arrangement(readStoredArrangement(storage) ?? undefined))
  const subscribe = useCallback(
    (listener: () => void) => arrangement.onChange(listener),
    [arrangement],
  )
  const getSnapshot = useCallback(() => arrangement.snapshot, [arrangement])
  const snapshot = useSyncExternalStore(subscribe, getSnapshot, getSnapshot)

  const [saveState, setSaveState] = useState<SaveState>('saved')
  const timerRef = useRef<ReturnType<typeof setTimeout> | null>(null)
  const dirtyRef = useRef(false)

  const saveNow = useCallback(() => {
    if (timerRef.current !== null) clearTimeout(timerRef.current)
    timerRef.current = null
    if (!dirtyRef.current) return
    dirtyRef.current = false
    setSaveState(storeArrangement(storage, arrangement.serialize()) ? 'saved' : 'failed')
  }, [arrangement, storage])

  useEffect(() => {
    const unsubscribe = arrangement.onChange(() => {
      dirtyRef.current = true
      setSaveState('saving')
      if (timerRef.current !== null) clearTimeout(timerRef.current)
      timerRef.current = setTimeout(saveNow, SAVE_DELAY_MS)
    })
    // A tab that is closed or put away inside the delay still gets its save.
    const flush = () => saveNow()
    const onVisibility = () => {
      if (document.visibilityState === 'hidden') saveNow()
    }
    window.addEventListener('pagehide', flush)
    document.addEventListener('visibilitychange', onVisibility)
    return () => {
      unsubscribe()
      window.removeEventListener('pagehide', flush)
      document.removeEventListener('visibilitychange', onVisibility)
      saveNow()
    }
  }, [arrangement, saveNow])

  return { arrangement, ...snapshot, saveState, saveNow }
}
