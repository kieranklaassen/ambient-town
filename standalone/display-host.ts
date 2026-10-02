// Draws the static build larger for a finger where the page is shown inside
// another page (the try-it page): there the browser's viewport is the outer
// page's, so the app cannot ask to be scaled (`display-size.ts`).
//
// So the page becomes a host. It shows the app in a frame of its own, laid
// out `100 / size` as wide and as high as the screen, and scales that frame
// up to fill it. The browser maps every touch into the frame, so inside it
// the app is laid out in fewer, larger pixels, just as under a scaled
// viewport, and none of its measures has to know.
//
// Drawing larger is for the person to ask for: the page starts at its own
// size, and the first size above 100 starts it again inside the frame. The
// choice is kept, so the next visit opens in the frame straight away. A frame
// that never comes up (a host that will not have one) is taken away after a
// while, and the page goes on at its own size.
import type { StorageLike } from '@kieranklaassen/live-mix'

import {
  DISPLAY_HOST_KEY,
  isDisplaySize,
  readStoredDisplaySize,
  screenFacts,
  storeDisplaySize,
  type DisplayHost,
  type DisplaySize,
} from '@/pages/live/display-size'

/** The frame's name, which is how the page inside knows where it is: a name crosses any origin. */
export const SCALED_FRAME_NAME = 'ambient-town-scaled'

/** How long the frame has to come up before the page goes on without it. */
export const FRAME_BOOT_MS = 8000

/** Where the frame's page reads the size it was opened at. */
const OPENED_AT = 'data-display-size'

const READY = 'ambient-town:ready'
const SIZE = 'ambient-town:size'

type HostWindow = Window & { [DISPLAY_HOST_KEY]?: DisplayHost }

export interface FrameSource {
  /** What the page's relative addresses are read against. */
  base: string
  /** The module that boots the app: this one's own address. */
  entry: string
  stylesheets: readonly string[]
  /** The size the frame is opened at: the page in it starts from this where no storage holds the choice. */
  size: DisplaySize
}

const attr = (value: string) => value.replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;')

/** The page the frame shows: the same build, booted again from the same files. */
export function frameDocument({ base, entry, stylesheets, size }: FrameSource): string {
  const links = stylesheets.map((href) => `<link rel="stylesheet" crossorigin href="${attr(href)}">`).join('')
  return (
    `<!doctype html><html lang="en" ${OPENED_AT}="${size}"><head><meta charset="utf-8">` +
    `<base href="${attr(base)}"><title>Ambient Town</title>${links}` +
    `<script type="module" crossorigin src="${attr(entry)}"></script>` +
    '</head><body><div id="app"></div></body></html>'
  )
}

/** Where the frame lies: a box `100 / size` of the screen each way, scaled from its top left corner to fill it. */
export function frameStyle(size: DisplaySize): Record<string, string> {
  const scale = size / 100
  const share = `${100 / scale}%`
  return {
    position: 'fixed',
    top: '0',
    left: '0',
    width: share,
    height: share,
    border: '0',
    transformOrigin: '0 0',
    transform: scale === 1 ? 'none' : `scale(${scale})`,
  }
}

/** The stylesheets the page was built with, as whole addresses. */
export function builtStylesheets(doc: Document): string[] {
  return [...doc.querySelectorAll<HTMLLinkElement>('link[rel="stylesheet"][href]')].map((link) => link.href)
}

export interface StartOptions {
  win?: Window
  storage: StorageLike | null
  /** The module that boots the app (`import.meta.url` there). */
  entry: string
  /** Shows the app in this page, and returns what takes it away again. */
  mount: () => () => void
}

/** What the page turned out to be. */
export type Started = 'page' | 'host' | 'framed'

/**
 * Starts the app: in this page, or, where this page is a host whose person
 * chose a larger size, in the frame it scales.
 */
export function startApp({ win = window, storage, entry, mount }: StartOptions): Started {
  // Inside the host's frame: sizes go to the host, which scales the frame.
  if (win.name === SCALED_FRAME_NAME && win.parent !== win) {
    const host = win.parent
    const opened = Number(win.document.documentElement.getAttribute(OPENED_AT))
    ;(win as HostWindow)[DISPLAY_HOST_KEY] = {
      setSize: (size) => host.postMessage({ type: SIZE, size }, '*'),
      ...(isDisplaySize(opened) ? { size: opened } : {}),
    }
    host.postMessage({ type: READY }, '*')
    mount()
    return 'framed'
  }

  const facts = screenFacts(win)
  // A whole tab has its viewport, and a pointer has no need.
  if (!facts.embedded || !facts.coarse) {
    mount()
    return 'page'
  }

  const doc = win.document
  let size: DisplaySize = 100
  let frame: HTMLIFrameElement | null = null
  let unmount: (() => void) | null = null
  let opening = false
  let watchdog = 0

  const lay = () => {
    if (frame) Object.assign(frame.style, frameStyle(size))
  }

  const onMessage = (event: MessageEvent) => {
    if (!frame || event.source !== frame.contentWindow) return
    const data = event.data as { type?: unknown; size?: unknown } | null
    if (data?.type === READY) win.clearTimeout(watchdog)
    if (data?.type === SIZE && isDisplaySize(data.size)) {
      size = data.size
      lay()
    }
  }

  /** The frame never came up: the page goes on at its own size, with no Size to pick. */
  const giveUp = () => {
    frame?.remove()
    frame = null
    win.removeEventListener('message', onMessage)
    delete (win as HostWindow)[DISPLAY_HOST_KEY]
    storeDisplaySize(storage, 100)
    unmount = mount()
  }

  const open = () => {
    unmount?.()
    unmount = null
    host.restarts = false
    frame = doc.createElement('iframe')
    frame.name = SCALED_FRAME_NAME
    frame.title = 'Ambient Town'
    frame.srcdoc = frameDocument({ base: doc.baseURI, entry, stylesheets: builtStylesheets(doc), size })
    // Keys go to the app without a press on it first.
    frame.addEventListener('load', () => frame?.contentWindow?.focus())
    lay()
    doc.body.append(frame)
    watchdog = win.setTimeout(giveUp, FRAME_BOOT_MS)
  }

  const host: DisplayHost = {
    restarts: true,
    setSize: (next) => {
      size = next
      if (frame) lay()
      else if (next > 100 && !opening) {
        opening = true
        // After the turn that asked: the app is taken away, and it is the app that asked.
        win.setTimeout(open, 0)
      }
    },
  }
  ;(win as HostWindow)[DISPLAY_HOST_KEY] = host
  win.addEventListener('message', onMessage)

  const stored = readStoredDisplaySize(storage)
  if (stored !== null && stored > 100) {
    size = stored
    opening = true
    open()
  } else {
    unmount = mount()
  }
  return 'host'
}

interface HostedDownloads {
  save(request: { filename: string; data: Blob }): Promise<unknown>
}

interface ClaudeHost {
  use(name: 'downloads'): Promise<HostedDownloads | null>
}

type ClaudeWindow = Window & { claude?: ClaudeHost; Blob?: typeof Blob }

/**
 * The frame has none of what the page around it was given, so it borrows the
 * host page's save capability. A file made in the frame is handed over as one
 * of the host page's own blobs, which is what the capability was written for.
 */
export function adoptHostCapabilities(win: Window = window): void {
  if (win.name !== SCALED_FRAME_NAME) return
  try {
    const own = win as ClaudeWindow
    const parent = win.parent as ClaudeWindow
    const claude = parent.claude
    if (own.claude || !claude?.use) return
    const HostBlob = parent.Blob ?? Blob
    own.claude = {
      use: async (name) => {
        const downloads = await claude.use(name)
        if (!downloads) return null
        return {
          save: ({ filename, data }) =>
            downloads.save({ filename, data: new HostBlob([data], { type: data.type }) }),
        }
      },
    }
  } catch {
    // The page around the frame is not ours to read: saving goes the plain way.
  }
}
