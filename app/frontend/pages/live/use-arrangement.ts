import { useCallback, useEffect, useRef, useState, useSyncExternalStore } from 'react'

import { parseScore, type Score, type StorageLike } from '@kieranklaassen/live-mix'

import { isUntouchedStart, newPieceScore } from '@/audio/piece-start'

import { Arrangement, type ArrangementSnapshot } from './arrangement'
import {
  SAVE_DELAY_MS,
  readStoredArrangement,
  storeArrangement,
  type SaveState,
} from './arrangement-storage'
import { readSessionLink, storeSessionLink } from './saved-sessions'
import type { ReadableValue } from './value-store'

interface UseArrangement extends ArrangementSnapshot {
  arrangement: Arrangement
  saveState: SaveState
  /** Writes the save now instead of a moment after the last change. */
  saveNow: () => void
  /**
   * Says which link the piece on the field goes with: the mark of a link to
   * someone else's piece (`SessionLink.mark`), or null for any other piece.
   * Every write from then on carries it (`storeArrangement`), and with `now`
   * the piece is written at once: a link that has just been given its mark
   * is not left beside a piece that lacks it, nor one that has just dropped
   * its mark beside a piece that still carries it. The next start would take
   * either for a piece that is not the link's.
   */
  setStoredMark: (mark: string | null, now?: boolean) => void
  /** The piece was made as the page opened, on a start drawn then, and not read back from the browser. */
  drawnAtOpen: boolean
}

/** What the page's station says to the autosave (`use-station.ts`). */
export interface ArrangementStation {
  /**
   * True while the field holds a main station's piece: this station is a
   * remote, and nothing of that piece is written to the browser. When it
   * turns false this station's own piece is back, and is written at once.
   */
  follows: ReadableValue<boolean>
  /**
   * This station's own piece in its saved form, as its tab put it aside when
   * it became a remote (`readOwnPiece` in `station/station.ts`); null when it
   * kept none. The page opens on it.
   */
  own: string | null
  /** Called when the piece on the field has been written to the browser: what the tab kept aside is behind it from then on. */
  onStored: () => void
}

/**
 * What the page opens on: the piece the browser kept, or a new one on a start
 * of its own (`audio/piece-start.ts`) when it kept none. A kept piece that is
 * still exactly the start it was given is nobody's work yet, so another is
 * drawn in its place: every time the app opens on nothing, it opens on
 * something else. One that belongs to a saved session is left as it is; a
 * saved session whose piece did not come back is let go of.
 * `drawn` says the piece was made now and not read back.
 *
 * `own` is the piece a tab put aside when its station became a remote, and
 * comes before all of that: the page was loaded again as a remote, and what
 * the browser kept may by now be the piece of another tab, which shares it.
 */
export function openingScore(storage: StorageLike | null, own: string | null = null): { score: Score; drawn: boolean } {
  if (own !== null) return { score: parseScore(own), drawn: false }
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
export function useArrangement(storage: StorageLike | null, station: ArrangementStation | null = null): UseArrangement {
  const [{ arrangement, drawnAtOpen }] = useState(() => {
    const { score, drawn } = openingScore(storage, station?.own ?? null)
    // The page's piece is played under its loop brace (`played-piece.ts`).
    return { arrangement: new Arrangement(score, { bracePlays: true }), drawnAtOpen: drawn }
  })
  const follows = station?.follows ?? null
  const onStoredRef = useRef(station?.onStored)
  onStoredRef.current = station?.onStored
  const subscribe = useCallback(
    (listener: () => void) => arrangement.onChange(listener),
    [arrangement],
  )
  const getSnapshot = useCallback(() => arrangement.snapshot, [arrangement])
  const snapshot = useSyncExternalStore(subscribe, getSnapshot, getSnapshot)

  const [saveState, setSaveState] = useState<SaveState>('saved')
  const timerRef = useRef<ReturnType<typeof setTimeout> | null>(null)
  const dirtyRef = useRef(false)
  // The mark of the link to someone else's piece, while the field holds one: held here and not read from
  // the browser, where the link may by now be another tab's.
  const markRef = useRef<string | null>(null)

  const saveNow = useCallback(() => {
    if (timerRef.current !== null) clearTimeout(timerRef.current)
    timerRef.current = null
    // The piece on the field is a main station's: none of it goes to the browser, a save still owed included.
    if (follows?.get()) return
    if (!dirtyRef.current) return
    dirtyRef.current = false
    const stored = storeArrangement(storage, arrangement.serialize(), undefined, markRef.current)
    // A save the browser refused is still owed: the next ask tries it again.
    if (!stored) dirtyRef.current = true
    setSaveState(stored ? 'saved' : 'failed')
    if (stored) onStoredRef.current?.()
  }, [arrangement, follows, storage])

  const setStoredMark = useCallback(
    (mark: string | null, now = false) => {
      markRef.current = mark
      if (!now) return
      dirtyRef.current = true
      saveNow()
    },
    [saveNow],
  )

  // This station's own piece is back on the field. The browser may have another tab's piece by
  // now, and the tab is about to forget the one it kept aside: it is written at once.
  useEffect(
    () =>
      follows?.subscribe(() => {
        if (follows.get()) return
        dirtyRef.current = true
        saveNow()
      }),
    [follows, saveNow],
  )

  useEffect(() => {
    const unsubscribe = arrangement.onChange(() => {
      if (follows?.get()) return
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
  }, [arrangement, follows, saveNow])

  return { arrangement, ...snapshot, saveState, saveNow, setStoredMark, drawnAtOpen }
}
