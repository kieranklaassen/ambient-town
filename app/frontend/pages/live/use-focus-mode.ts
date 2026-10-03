import { useCallback, useEffect, useRef, useState, useSyncExternalStore } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import { createFocusKeys, type FocusKeys } from './focus-keys'
import { browserFullScreen, type FullScreen } from './full-screen'
import { FOCUS_STORAGE_KEY, readStoredSwitch, storeSwitch } from './workstation-layout'

/**
 * Focus mode and the full screen, as the page holds them.
 *
 * Focus mode is the field alone with the hand under it. Until it is switched
 * by hand it is on where the screen is touched (a phone, an iPad) and off
 * where it is pointed at; once it has been switched, the choice is kept in
 * this browser like the other panes'.
 */
export interface FocusMode {
  on: boolean
  /** Switches the mode, and keeps the choice. Leaving a mode the key entered gives the window back. */
  set: (on: boolean) => void
  fullScreen: boolean
  /** Whether this page can have the whole screen: not inside another page's frame, nor on a phone's browser. */
  canFullScreen: boolean
  /** Asks for the whole screen, or gives it back. Resolves false where the browser refuses. */
  setFullScreen: (on: boolean) => Promise<boolean>
  /** Resolves once the browser has done whatever the screen was last asked to do. */
  settled: () => Promise<void>
  /** The key was pressed: once is full screen, twice quickly is focus mode (`focus-keys.ts`). */
  pressKey: () => void
}

/** The screen is worked with a finger: its main pointer is coarse. */
function touchScreen(): boolean {
  try {
    return typeof window !== 'undefined' && window.matchMedia?.('(pointer: coarse)').matches === true
  } catch {
    return false
  }
}

export function useFocusMode(storage: StorageLike | null, screen?: FullScreen): FocusMode {
  // One for the page's life: the browser's own, unless a test hands one over.
  const [fullScreen] = useState(() => screen ?? browserFullScreen())
  const [on, setOn] = useState(() => readStoredSwitch(storage, FOCUS_STORAGE_KEY) ?? touchScreen())
  // Read by the key between two renders: the second press of a double press comes before the first has drawn.
  const onRef = useRef(on)
  // What the screen was last asked to be, until the browser has answered: the same reason.
  const askedRef = useRef<boolean | null>(null)
  // The ask the browser is still doing. Entering takes it a moment (an animation, on a Mac), and it will not
  // give the screen back while it is still taking it: the next ask waits for this one.
  const pendingRef = useRef<Promise<boolean> | null>(null)

  const isFullScreen = useSyncExternalStore(
    useCallback((listener: () => void) => fullScreen.watch(listener), [fullScreen]),
    () => fullScreen.on(),
    () => false,
  )

  const setFullScreen = useCallback(
    (next: boolean) => {
      askedRef.current = next
      const before = pendingRef.current
      // With nothing under way it is asked at once, inside the press that asks: a browser wants that.
      const ask: Promise<boolean> = (before ? before.then(() => fullScreen.set(next)) : fullScreen.set(next)).catch(
        () => false,
      )
      pendingRef.current = ask
      return ask.finally(() => {
        if (pendingRef.current !== ask) return
        pendingRef.current = null
        askedRef.current = null
      })
    },
    [fullScreen],
  )
  const settled = useCallback(async () => {
    while (pendingRef.current) await pendingRef.current
  }, [])

  const keep = useCallback(
    (next: boolean) => {
      onRef.current = next
      setOn(next)
      storeSwitch(storage, FOCUS_STORAGE_KEY, next)
    },
    [storage],
  )

  const keysRef = useRef<FocusKeys | null>(null)
  keysRef.current ??= createFocusKeys({
    now: () => performance.now(),
    canFullScreen: () => fullScreen.supported(),
    fullScreen: () => askedRef.current ?? fullScreen.on(),
    focus: () => onRef.current,
    setFullScreen: (next) => void setFullScreen(next),
    setFocus: keep,
    later: (run, ms) => {
      const timer = setTimeout(run, ms)
      return () => clearTimeout(timer)
    },
  })
  useEffect(() => () => keysRef.current?.cancel(), [])

  const set = useCallback(
    (next: boolean) => {
      if (onRef.current === next) return
      keep(next)
      // A press still waiting out its second would otherwise switch the screen after the mode was switched this way.
      if (next) keysRef.current?.cancel()
      else keysRef.current?.leave()
    },
    [keep],
  )

  return {
    on,
    set,
    fullScreen: isFullScreen,
    canFullScreen: fullScreen.supported(),
    setFullScreen,
    settled,
    pressKey: useCallback(() => keysRef.current?.press(), []),
  }
}
