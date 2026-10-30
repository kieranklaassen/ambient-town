// The picture in a window of its own, as the page keeps it (`visual-screen.ts`): the window it opened, and the
// line the picture goes down.
//
// The picture itself the window paints from the frames it is sent. What lies on the picture as a plate of the
// instrument (a pedal, `visual-pedal-layer.tsx`) is drawn into the window by this page: the window it opened is
// of this site, so the page reaches the place in it that is kept for them (`layer`), and renders there with that
// window's own frames (`frame`). A window this page did not open shows the picture and no pedals.
//
// Nothing is sent, and no line is opened, until a screen is first asked for. From then on the frames go down
// this page's line while a screen listens there, for the rest of the visit: a window that is closed and opened
// again finds the picture where it left it. They go thirty times a second whether or not this page is seen:
// neither their pace (`steady-timer.ts`) nor the playhead they are worked out for (`use-visuals.ts`) waits for
// this page's own frames.

import { useCallback, useEffect, useRef, useState } from 'react'

import type { FrameScheduler } from '@kieranklaassen/live-mix/react'
import { sendVisuals, type VisualFrame, type VisualSender } from '@kieranklaassen/live-mix/visuals'

import { steadily } from './steady-timer'
import { newScreenId, SCREEN_FEATURES, SCREEN_PEDALS, SCREEN_WINDOW, screenAddress, screenLine } from './visual-screen'

/** How often the page looks whether a screen still shows the picture, in milliseconds. */
export const SCREEN_LOOK_MS = 1000
/** How often it looks for the place its pedals go in a window that is still loading, in milliseconds, and for how long. */
export const SCREEN_SEEK_MS = 150
const SCREEN_SEEK_FOR_MS = 8000

/** A window as far as the page handles the one it opened. */
export interface ScreenWindow {
  readonly closed: boolean
  focus(): void
  close(): void
  /** The window's page, where this page can reach it: one of this site, loaded. */
  readonly document?: Pick<Document, 'getElementById'>
  requestAnimationFrame?(callback: (timeMs: number) => void): number
  cancelAnimationFrame?(handle: number): void
}

/** The place in the window that is kept for the pedals; null while its page is not loaded, or is not this site's. */
function layerOf(screen: ScreenWindow | null): HTMLElement | null {
  if (!screen || screen.closed) return null
  try {
    return screen.document?.getElementById(SCREEN_PEDALS) ?? null
  } catch {
    // The window went to a page of another site: nothing of it can be reached.
    return null
  }
}

/** The window's own frames: it paints at its screen's pace, and goes on while the page that opened it is covered. */
function framesOf(screen: ScreenWindow): FrameScheduler | undefined {
  if (typeof screen.requestAnimationFrame !== 'function' || typeof screen.cancelAnimationFrame !== 'function') return undefined
  return {
    request: (callback) => screen.requestAnimationFrame!(callback),
    cancel: (handle) => {
      if (typeof handle === 'number') screen.cancelAnimationFrame!(handle)
    },
  }
}

interface ScreenPlace {
  layer: HTMLElement
  frame: FrameScheduler | undefined
}

export interface UseVisualScreenOptions {
  /** The frame a screen shows at a time in milliseconds that only ever grows: the piece's own picture. */
  frameAt: (nowMs: number) => VisualFrame
  /** Where the screen's page stands, as seen from this one. */
  page: string
  /** Opens a window: the browser's own `window.open` where nothing is said. Null where it lets none open. */
  open?: (address: string, name: string, features: string) => ScreenWindow | null
  /** Sends the frames down a line: live-mix's `sendVisuals`, at a pace a covered page keeps, where nothing is said. */
  send?: (line: string, frameAt: (nowMs: number) => VisualFrame) => VisualSender
}

/**
 * The frames go at a pace that is kept in a worker (`steady-timer.ts`): the page with the piece is often covered by
 * the very window it sends to, and a browser then gives its own timers one turn a second.
 */
const sendSteadily = (line: string, frameAt: (nowMs: number) => VisualFrame): VisualSender => sendVisuals(line, frameAt, { every: steadily })

export interface VisualScreen {
  /** Whether the picture shows in a window of its own: one this page opened and that is still there, or one that listens now. */
  shown: boolean
  /** Whether the browser let no window open the last time one was asked for. */
  refused: boolean
  /** Opens the window, or brings the one that is open forward. False where the browser let none open. */
  open(): boolean
  /** Closes the window this page opened. */
  close(): void
  /** Where this page draws what lies on the picture, in the window it opened; null while there is no such place. */
  layer: HTMLElement | null
  /** That window's frames, for what is drawn there. */
  frame: FrameScheduler | undefined
}

const openWindow = (address: string, name: string, features: string): ScreenWindow | null => window.open(address, name, features)

export function useVisualScreen({ frameAt, page, open = openWindow, send = sendSteadily }: UseVisualScreenOptions): VisualScreen {
  // This page's name on the line: made when a screen is first asked for, and kept for the visit.
  const [id, setId] = useState<string | null>(null)
  const opened = useRef<ScreenWindow | null>(null)
  const sender = useRef<VisualSender | null>(null)
  const [shown, setShown] = useState(false)
  const [refused, setRefused] = useState(false)
  const [place, setPlace] = useState<ScreenPlace | null>(null)
  const shownNow = useCallback(() => {
    if (opened.current?.closed) opened.current = null
    return opened.current !== null || sender.current?.watched() === true
  }, [])
  /** Finds the place for the pedals in the window as it is now: another one after the window was loaded again. */
  const seek = useCallback(() => {
    const layer = layerOf(opened.current)
    setPlace((was) => {
      if (was?.layer === layer) return was
      if (!layer || !opened.current) return null
      // Whatever a page that is gone left there is not this page's to keep up.
      layer.replaceChildren()
      return { layer, frame: framesOf(opened.current) }
    })
    return layer !== null
  }, [])

  useEffect(() => {
    if (id === null) return
    let made: VisualSender | null = null
    try {
      made = send(screenLine(id), frameAt)
    } catch (error) {
      // A browser with nothing to carry the frames: the window stays dark and says it waits.
      console.error('Ambient Town: the picture cannot be sent to a screen', error)
    }
    sender.current = made
    const timer = window.setInterval(() => {
      setShown(shownNow())
      seek()
    }, SCREEN_LOOK_MS)
    return () => {
      window.clearInterval(timer)
      sender.current = null
      made?.close()
    }
  }, [id, frameAt, send, shownNow, seek])

  // A window that was just opened is still loading: its place for the pedals is looked for until it is there.
  const seeking = useRef(0)
  const seekSoon = useCallback(() => {
    window.clearInterval(seeking.current)
    const until = Date.now() + SCREEN_SEEK_FOR_MS
    seeking.current = window.setInterval(() => {
      if (seek() || Date.now() > until) window.clearInterval(seeking.current)
    }, SCREEN_SEEK_MS)
  }, [seek])
  useEffect(() => () => window.clearInterval(seeking.current), [])
  // This page is left (closed, loaded again): what it drew into the window goes with it, where nothing would move it.
  const placeNow = useRef(place)
  placeNow.current = place
  useEffect(() => {
    const leave = () => {
      try {
        placeNow.current?.layer.replaceChildren()
      } catch {
        // The window is gone, or no longer this site's.
      }
    }
    window.addEventListener('pagehide', leave)
    return () => window.removeEventListener('pagehide', leave)
  }, [])

  const openScreen = useCallback(() => {
    const standing = opened.current
    if (standing && !standing.closed) {
      standing.focus()
      return true
    }
    const name = id ?? newScreenId()
    const made = open(screenAddress(page, name, window.location.href), SCREEN_WINDOW, SCREEN_FEATURES)
    setRefused(!made)
    if (!made) return false
    opened.current = made
    setId(name)
    setShown(true)
    seekSoon()
    return true
  }, [id, page, open, seekSoon])
  const closeScreen = useCallback(() => {
    opened.current?.close()
    opened.current = null
    // The window says it is gone a moment after it is closed; another that still listens shows at the next look.
    setShown(false)
    setPlace(null)
  }, [])

  return { shown, refused, open: openScreen, close: closeScreen, layer: place?.layer ?? null, frame: place?.frame }
}
