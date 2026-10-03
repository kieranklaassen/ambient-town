// The whole screen for the page: the browser's own full screen, asked for and
// left through one small surface so the page and its tests need not know
// which spelling of it a browser has.
//
// A page may only ask for the screen from a press or a key of the person's:
// an ask made any other way (an agent's tool, a timer long after the press)
// is refused, and `set` says so by answering false.

/** The parts of a document full screen is asked of; the WebKit spellings are Safari's. */
interface FullScreenDocument {
  fullscreenEnabled?: boolean
  webkitFullscreenEnabled?: boolean
  fullscreenElement?: Element | null
  webkitFullscreenElement?: Element | null
  exitFullscreen?: () => Promise<void>
  webkitExitFullscreen?: () => Promise<void> | void
  documentElement: {
    requestFullscreen?: () => Promise<void>
    webkitRequestFullscreen?: () => Promise<void> | void
  }
  addEventListener(type: string, listener: () => void): void
  removeEventListener(type: string, listener: () => void): void
}

/** A window that can say whether it is shown full screen some other way (the browser's own key, the desktop app's menu). */
interface FullScreenWindow {
  matchMedia?: (query: string) => { matches: boolean }
}

export interface FullScreen {
  /** Whether this page can ask for the screen at all: not inside a frame that withholds it, nor on a phone's browser. */
  supported(): boolean
  on(): boolean
  /** Asks for the screen, or gives it back. False when the browser refused or there was nothing to do it with. */
  set(on: boolean): Promise<boolean>
  /** Calls `listener` whenever the page enters or leaves full screen, whoever did it. */
  watch(listener: () => void): () => void
}

const EVENTS = ['fullscreenchange', 'webkitfullscreenchange'] as const

export function browserFullScreen(
  doc: FullScreenDocument | null = typeof document === 'undefined' ? null : (document as unknown as FullScreenDocument),
  win: FullScreenWindow | null = typeof window === 'undefined' ? null : window,
): FullScreen {
  const element = () => doc?.fullscreenElement ?? doc?.webkitFullscreenElement ?? null
  const supported = () => {
    if (!doc) return false
    const root = doc.documentElement
    if (!root.requestFullscreen && !root.webkitRequestFullscreen) return false
    return (doc.fullscreenEnabled ?? doc.webkitFullscreenEnabled) === true
  }
  return {
    supported,
    on() {
      if (element() !== null) return true
      // The window itself made full screen (the browser's own key, the desktop app's menu) has no element to show for it.
      try {
        return win?.matchMedia?.('(display-mode: fullscreen)').matches === true
      } catch {
        return false
      }
    },
    async set(on) {
      if (!doc) return false
      try {
        if (on) {
          if (element() !== null) return true
          if (!supported()) return false
          const root = doc.documentElement
          await (root.requestFullscreen ?? root.webkitRequestFullscreen)?.call(root)
          return true
        }
        // A window made full screen some other way is not the page's to give back.
        if (element() === null) return false
        await (doc.exitFullscreen ?? doc.webkitExitFullscreen)?.call(doc)
        return true
      } catch {
        // Refused: no press of the person's behind the ask, or the frame withholds it.
        return false
      }
    },
    watch(listener) {
      if (!doc) return () => {}
      for (const event of EVENTS) doc.addEventListener(event, listener)
      return () => {
        for (const event of EVENTS) doc.removeEventListener(event, listener)
      }
    },
  }
}
