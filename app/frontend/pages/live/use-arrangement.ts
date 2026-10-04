import { useCallback, useEffect, useRef, useState, useSyncExternalStore } from 'react'

import type { Score, StorageLike } from '@kieranklaassen/live-mix'

import { isUntouchedStart, newPieceScore } from '@/audio/piece-start'

import { Arrangement, type ArrangementSnapshot } from './arrangement'
import {
  SAVE_DELAY_MS,
  readStoredArrangement,
  storeArrangement,
  type SaveState,
} from './arrangement-storage'
import { readSessionLink, storeSessionLink } from './saved-sessions'

interface UseArrangement extends ArrangementSnapshot {
  arrangement: Arrangement
  saveState: SaveState
  /** Writes the save now instead of a moment after the last change. */
  saveNow: () => void
  /** The piece was made as the page opened, on a start drawn then, and not read back from the browser. */
  drawnAtOpen: boolean
}

/**
 * What the page opens on: the piece the browser kept, or a new one on a start
 * of its own (`audio/piece-start.ts`) when it kept none. A kept piece that is
 * still exactly the start it was given is nobody's work yet, so another is
 * drawn in its place: every time the app opens on nothing, it opens on
 * something else. One that belongs to a saved session is left as it is; a
 * saved session whose piece did not come back is let go of.
 * `drawn` says the piece was made now and not read back.
 */
export function openingScore(storage: StorageLike | null): { score: Score; drawn: boolean } {
  const stored = readStoredArrangement(storage)
  const link = readSessionLink(storage)
  if (stored && (link || !isUntouchedStart(stored))) {
    return { score: stored, drawn: false }
  }
  // The piece a saved session was on could not be read back: what opens in its place is that
  // session's no longer, or Save would write the new piece over it.
  if (!stored && link) storeSessionLink(storage, null)
  return { score: newPieceScore(), drawn: true }
}

/**
 * The arrangement for the page's life: read from the browser's storage when
 * the page opens, redrawn on every change, and written back a moment after
 * each one.
 */
export function useArrangement(storage: StorageLike | null): UseArrangement {
  const [{ arrangement, drawnAtOpen }] = useState(() => {
    const { score, drawn } = openingScore(storage)
    return { arrangement: new Arrangement(score), drawnAtOpen: drawn }
  })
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
    const stored = storeArrangement(storage, arrangement.serialize())
    // A save the browser refused is still owed: the next ask tries it again.
    if (!stored) dirtyRef.current = true
    setSaveState(stored ? 'saved' : 'failed')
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

  return { arrangement, ...snapshot, saveState, saveNow, drawnAtOpen }
}
