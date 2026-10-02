// @vitest-environment jsdom
//
// The static build drawn larger inside another page: what the host's frame
// shows and where it lies, which of the three ways a page starts, and what
// the page in the frame borrows from the page around it.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import {
  DISPLAY_HOST_KEY,
  DISPLAY_SIZE_STORAGE_KEY,
  findDisplayHost,
  type DisplayHost,
} from '@/pages/live/display-size'

import {
  FRAME_BOOT_MS,
  SCALED_FRAME_NAME,
  adoptHostCapabilities,
  builtStylesheets,
  frameDocument,
  frameStyle,
  startApp,
} from './display-host'

const ENTRY = 'https://town.example/assets/index-abc.js'

function storage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  return {
    items,
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

/** The app, as far as starting it goes: how often it was shown and taken away. */
function app() {
  const unmount = vi.fn()
  const mount = vi.fn(() => unmount)
  return { mount, unmount }
}

const realTop = Object.getOwnPropertyDescriptor(window, 'top')!
const realMatchMedia = window.matchMedia

/** The page as a phone would have it: worked with a finger, and inside another page or not. */
function screenIs({ coarse, embedded }: { coarse: boolean; embedded: boolean }): void {
  window.matchMedia = ((query: string) => ({ matches: coarse && query === '(pointer: coarse)' })) as typeof window.matchMedia
  Object.defineProperty(window, 'top', { configurable: true, get: () => (embedded ? {} : window) })
}

const frame = () => document.querySelector('iframe')
const host = () => (window as unknown as Record<string, DisplayHost | undefined>)[DISPLAY_HOST_KEY]

/** What the page in the frame posts to its host. */
function fromFrame(data: unknown, source: unknown = frame()?.contentWindow): void {
  window.dispatchEvent(new MessageEvent('message', { data, source: source as MessageEventSource }))
}

beforeEach(() => {
  vi.useFakeTimers()
  // jsdom has no focus for a frame's window, and says so each time the host gives the frame the keys.
  const error = console.error
  vi.spyOn(console, 'error').mockImplementation((...args: unknown[]) => {
    if (!String(args[0]).includes("Window's focus()")) error(...args)
  })
  document.head.innerHTML = '<link rel="stylesheet" href="https://town.example/assets/index-abc.css">'
  document.body.innerHTML = '<div id="app"></div>'
})

afterEach(() => {
  vi.useRealTimers()
  window.matchMedia = realMatchMedia
  Object.defineProperty(window, 'top', realTop)
  window.name = ''
  delete (window as unknown as Record<string, unknown>)[DISPLAY_HOST_KEY]
  delete (window as { claude?: unknown }).claude
  vi.restoreAllMocks()
})

describe('the frame', () => {
  it('shows the same build again: its stylesheets and the module that boots it, read against the page\'s base', () => {
    const html = frameDocument({
      base: 'https://town.example/try/',
      entry: ENTRY,
      stylesheets: ['https://town.example/assets/index-abc.css'],
      size: 125,
    })
    expect(html).toContain('<html lang="en" data-display-size="125">')
    expect(html).toContain('<base href="https://town.example/try/">')
    expect(html).toContain('<link rel="stylesheet" crossorigin href="https://town.example/assets/index-abc.css">')
    expect(html).toContain(`<script type="module" crossorigin src="${ENTRY}"></script>`)
    expect(html).toContain('<div id="app"></div>')
    // The base comes before anything that is read against it.
    expect(html.indexOf('<base')).toBeLessThan(html.indexOf('<link'))
  })

  it('keeps an address from closing its attribute', () => {
    const html = frameDocument({ base: 'https://town.example/?a="b"&c=<d>', entry: ENTRY, stylesheets: [], size: 150 })
    expect(html).toContain('<base href="https://town.example/?a=&quot;b&quot;&amp;c=&lt;d>">')
  })

  it('lies in a box the size\'s share of the screen, scaled up from its corner to fill it', () => {
    expect(frameStyle(125)).toMatchObject({ width: '80%', height: '80%', transform: 'scale(1.25)', transformOrigin: '0 0' })
    expect(frameStyle(150).transform).toBe('scale(1.5)')
    expect(Number.parseFloat(frameStyle(150).width)).toBeCloseTo(66.667, 2)
    // At the page's own size the frame is the screen, with nothing to blur it.
    expect(frameStyle(100)).toMatchObject({ width: '100%', height: '100%', transform: 'none' })
    expect(frameStyle(125)).toMatchObject({ position: 'fixed', top: '0', left: '0', border: '0' })
  })

  it('reads the stylesheets the page was built with as whole addresses', () => {
    expect(builtStylesheets(document)).toEqual(['https://town.example/assets/index-abc.css'])
  })
})

describe('startApp', () => {
  it('shows the app in the page where the page is the whole tab, or is worked with a pointer', () => {
    for (const screen of [
      { coarse: true, embedded: false },
      { coarse: false, embedded: true },
    ]) {
      screenIs(screen)
      const { mount } = app()
      expect(startApp({ storage: storage({ [DISPLAY_SIZE_STORAGE_KEY]: '125' }), entry: ENTRY, mount })).toBe('page')
      expect(mount).toHaveBeenCalledTimes(1)
      expect(host()).toBeUndefined()
      expect(frame()).toBeNull()
    }
  })

  it('is a host inside another page on a touch screen, and starts at the page\'s own size', () => {
    screenIs({ coarse: true, embedded: true })
    const { mount, unmount } = app()
    expect(startApp({ storage: storage(), entry: ENTRY, mount })).toBe('host')
    expect(mount).toHaveBeenCalledTimes(1)
    expect(frame()).toBeNull()
    expect(findDisplayHost()).toBe(host())
    expect(host()?.restarts).toBe(true)

    // The page's own size starts nothing again.
    host()?.setSize(100)
    vi.runOnlyPendingTimers()
    expect(unmount).not.toHaveBeenCalled()
    expect(frame()).toBeNull()
  })

  it('starts the app again in a scaled frame at the first larger size, after the turn that asked', () => {
    screenIs({ coarse: true, embedded: true })
    const { mount, unmount } = app()
    startApp({ storage: storage(), entry: ENTRY, mount })

    host()?.setSize(125)
    // The app asked from inside one of its own effects: it is still there for the rest of the turn.
    expect(unmount).not.toHaveBeenCalled()
    // Asked twice (an effect run again) is one frame.
    host()?.setSize(125)
    vi.advanceTimersByTime(0)

    expect(unmount).toHaveBeenCalledTimes(1)
    expect(document.querySelectorAll('iframe')).toHaveLength(1)
    expect(frame()?.name).toBe(SCALED_FRAME_NAME)
    expect(frame()?.title).toBe('Ambient Town')
    expect(frame()?.srcdoc).toContain(`src="${ENTRY}"`)
    expect(frame()?.srcdoc).toContain('index-abc.css')
    expect(frame()?.srcdoc).toContain('data-display-size="125"')
    expect(frame()?.style.transform).toBe('scale(1.25)')
    expect(frame()?.style.width).toBe('80%')
    expect(host()?.restarts).toBe(false)
    expect(mount).toHaveBeenCalledTimes(1)
  })

  it('opens straight in the frame where a larger size was chosen before', () => {
    screenIs({ coarse: true, embedded: true })
    const { mount } = app()
    expect(startApp({ storage: storage({ [DISPLAY_SIZE_STORAGE_KEY]: '150' }), entry: ENTRY, mount })).toBe('host')
    expect(mount).not.toHaveBeenCalled()
    expect(frame()?.style.transform).toBe('scale(1.5)')
    expect(host()?.restarts).toBe(false)
  })

  it('scales the frame to each size its page asks for, and keeps the frame at 100', () => {
    screenIs({ coarse: true, embedded: true })
    const { mount } = app()
    startApp({ storage: storage({ [DISPLAY_SIZE_STORAGE_KEY]: '125' }), entry: ENTRY, mount })
    fromFrame({ type: 'ambient-town:ready' })

    fromFrame({ type: 'ambient-town:size', size: 150 })
    expect(frame()?.style.transform).toBe('scale(1.5)')
    fromFrame({ type: 'ambient-town:size', size: 100 })
    expect(frame()?.style.transform).toBe('none')
    expect(frame()?.style.width).toBe('100%')
    expect(document.querySelectorAll('iframe')).toHaveLength(1)

    // Not a size, and not from the frame: nothing moves.
    fromFrame({ type: 'ambient-town:size', size: 300 })
    fromFrame({ type: 'ambient-town:size', size: 150 }, window)
    expect(frame()?.style.transform).toBe('none')
    expect(mount).not.toHaveBeenCalled()
  })

  it('keeps the frame once its page has said it is up', () => {
    screenIs({ coarse: true, embedded: true })
    const { mount } = app()
    startApp({ storage: storage({ [DISPLAY_SIZE_STORAGE_KEY]: '125' }), entry: ENTRY, mount })
    vi.advanceTimersByTime(FRAME_BOOT_MS - 1)
    fromFrame({ type: 'ambient-town:ready' })
    vi.advanceTimersByTime(FRAME_BOOT_MS)
    expect(frame()).not.toBeNull()
    expect(mount).not.toHaveBeenCalled()
  })

  it('goes on at the page\'s own size when the frame never comes up, and offers no size after', () => {
    screenIs({ coarse: true, embedded: true })
    const { mount } = app()
    const kept = storage({ [DISPLAY_SIZE_STORAGE_KEY]: '125' })
    startApp({ storage: kept, entry: ENTRY, mount })
    // A message that is not the frame's does not count as its page coming up.
    fromFrame({ type: 'ambient-town:ready' }, window)

    vi.advanceTimersByTime(FRAME_BOOT_MS)
    expect(frame()).toBeNull()
    expect(mount).toHaveBeenCalledTimes(1)
    expect(findDisplayHost()).toBeNull()
    // The next visit does not wait on a frame again.
    expect(kept.items.get(DISPLAY_SIZE_STORAGE_KEY)).toBe('100')
  })

  it('in the frame, shows the app, tells the host it is up and sends it every size', () => {
    const parent = { postMessage: vi.fn() }
    window.name = SCALED_FRAME_NAME
    vi.spyOn(window, 'parent', 'get').mockReturnValue(parent as unknown as Window)
    const { mount } = app()

    expect(startApp({ storage: storage({ [DISPLAY_SIZE_STORAGE_KEY]: '125' }), entry: ENTRY, mount })).toBe('framed')
    expect(mount).toHaveBeenCalledTimes(1)
    expect(frame()).toBeNull()
    expect(parent.postMessage).toHaveBeenCalledWith({ type: 'ambient-town:ready' }, '*')

    // No size starts the page again from here: the host only scales.
    expect(findDisplayHost()?.restarts).toBeUndefined()
    expect(findDisplayHost()?.size).toBeUndefined()
    findDisplayHost()?.setSize(150)
    expect(parent.postMessage).toHaveBeenLastCalledWith({ type: 'ambient-town:size', size: 150 }, '*')
  })
})

describe('startApp in a frame whose page has no storage', () => {
  it('starts from the size the frame was opened at', () => {
    window.name = SCALED_FRAME_NAME
    vi.spyOn(window, 'parent', 'get').mockReturnValue({ postMessage: vi.fn() } as unknown as Window)
    document.documentElement.setAttribute('data-display-size', '150')
    try {
      startApp({ storage: null, entry: ENTRY, mount: app().mount })
      expect(findDisplayHost()?.size).toBe(150)
    } finally {
      document.documentElement.removeAttribute('data-display-size')
    }
  })
})

describe('adoptHostCapabilities', () => {
  it('borrows the host page\'s save, and hands a file over as one of that page\'s own blobs', async () => {
    class HostBlob extends Blob {}
    const save = vi.fn(async (_request: { filename: string; data: Blob }) => undefined)
    const use = vi.fn(async (_name: string) => ({ save }))
    window.name = SCALED_FRAME_NAME
    vi.spyOn(window, 'parent', 'get').mockReturnValue({ claude: { use }, Blob: HostBlob } as unknown as Window)

    adoptHostCapabilities()
    const claude = (window as unknown as { claude: { use: (name: string) => Promise<{ save: typeof save } | null> } }).claude
    const downloads = await claude.use('downloads')
    await downloads?.save({ filename: 'piece.zip', data: new Blob(['PK'], { type: 'application/zip' }) })

    expect(use).toHaveBeenCalledWith('downloads')
    const [[request]] = save.mock.calls
    expect(request.filename).toBe('piece.zip')
    expect(request.data).toBeInstanceOf(HostBlob)
    expect(request.data.type).toBe('application/zip')
    expect(request.data.size).toBe(2)
  })

  it('has nothing to borrow where the host page was given no save', async () => {
    window.name = SCALED_FRAME_NAME
    vi.spyOn(window, 'parent', 'get').mockReturnValue({ claude: { use: async () => null } } as unknown as Window)
    adoptHostCapabilities()
    const claude = (window as unknown as { claude: { use: (name: string) => Promise<unknown> } }).claude
    expect(await claude.use('downloads')).toBeNull()
  })

  it('leaves a page alone that is not in the frame, or whose host is not its to read', () => {
    vi.spyOn(window, 'parent', 'get').mockReturnValue({ claude: { use: async () => null } } as unknown as Window)
    adoptHostCapabilities()
    expect((window as { claude?: unknown }).claude).toBeUndefined()

    window.name = SCALED_FRAME_NAME
    vi.spyOn(window, 'parent', 'get').mockImplementation(() => {
      throw new Error('cross-origin')
    })
    expect(() => adoptHostCapabilities()).not.toThrow()
    expect((window as { claude?: unknown }).claude).toBeUndefined()
  })
})
