// The picture in a window of its own, as the page keeps it (`visual-screen.ts`): the window it opened, and the
// line the picture goes down.
//
// Nothing is sent, and no line is opened, until a screen is first asked for. From then on the frames go down
// this page's line while a screen listens there, for the rest of the visit: a window that is closed and opened
// again finds the picture where it left it.

import { useCallback, useEffect, useRef, useState } from 'react'

import { sendVisuals, type VisualFrame, type VisualSender } from '@kieranklaassen/live-mix/visuals'

import { newScreenId, SCREEN_FEATURES, SCREEN_WINDOW, screenAddress, screenLine } from './visual-screen'

/** How often the page looks whether a screen still shows the picture, in milliseconds. */
export const SCREEN_LOOK_MS = 1000

/** A window as far as the page handles the one it opened. */
export interface ScreenWindow {
  readonly closed: boolean
  focus(): void
  close(): void
}

export interface UseVisualScreenOptions {
  /** The frame a screen shows at a time in milliseconds that only ever grows: the piece's own picture. */
  frameAt: (nowMs: number) => VisualFrame
  /** Where the screen's page stands, as seen from this one. */
  page: string
  /** Opens a window: the browser's own `window.open` where nothing is said. Null where it lets none open. */
  open?: (address: string, name: string, features: string) => ScreenWindow | null
  /** Sends the frames down a line: live-mix's `sendVisuals` where nothing is said. */
  send?: (line: string, frameAt: (nowMs: number) => VisualFrame) => VisualSender
}

export interface VisualScreen {
  /** Whether the picture shows in a window of its own: one this page opened and that is still there, or one that listens now. */
  shown: boolean
  /** Whether the browser let no window open the last time one was asked for. */
  refused: boolean
  /** Opens the window, or brings the one that is open forward. False where the browser let none open. */
  open(): boolean
  /** Closes the window this page opened. */
  close(): void
}

const openWindow = (address: string, name: string, features: string): ScreenWindow | null => window.open(address, name, features)

export function useVisualScreen({ frameAt, page, open = openWindow, send = sendVisuals }: UseVisualScreenOptions): VisualScreen {
  // This page's name on the line: made when a screen is first asked for, and kept for the visit.
  const [id, setId] = useState<string | null>(null)
  const opened = useRef<ScreenWindow | null>(null)
  const sender = useRef<VisualSender | null>(null)
  const [shown, setShown] = useState(false)
  const [refused, setRefused] = useState(false)
  const shownNow = useCallback(() => {
    if (opened.current?.closed) opened.current = null
    return opened.current !== null || sender.current?.watched() === true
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
    const timer = window.setInterval(() => setShown(shownNow()), SCREEN_LOOK_MS)
    return () => {
      window.clearInterval(timer)
      sender.current = null
      made?.close()
    }
  }, [id, frameAt, send, shownNow])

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
    return true
  }, [id, page, open])
  const closeScreen = useCallback(() => {
    opened.current?.close()
    opened.current = null
    // The window says it is gone a moment after it is closed; another that still listens shows at the next look.
    setShown(false)
  }, [])

  return { shown, refused, open: openScreen, close: closeScreen }
}
