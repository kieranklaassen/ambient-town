import { describe, expect, it, vi } from 'vitest'

import { browserFullScreen } from './full-screen'

/** A document as a browser hands it over, with only what full screen needs. */
function fakeDocument({ enabled = true, webkit = false, refuses = false, arrives = 0 } = {}) {
  const listeners = new Map<string, Set<() => void>>()
  // A browser sends the event under its own spelling only.
  const fire = () => {
    for (const listener of listeners.get(webkit ? 'webkitfullscreenchange' : 'fullscreenchange') ?? []) listener()
  }
  const root = {} as Record<string, unknown>
  const doc: Record<string, unknown> = {
    documentElement: root,
    addEventListener: (type: string, listener: () => void) => {
      if (!listeners.has(type)) listeners.set(type, new Set())
      listeners.get(type)?.add(listener)
    },
    removeEventListener: (type: string, listener: () => void) => listeners.get(type)?.delete(listener),
  }
  const elementKey = webkit ? 'webkitFullscreenElement' : 'fullscreenElement'
  doc[webkit ? 'webkitFullscreenEnabled' : 'fullscreenEnabled'] = enabled
  doc[elementKey] = null
  const enter = () => {
    doc[elementKey] = root
    fire()
  }
  root[webkit ? 'webkitRequestFullscreen' : 'requestFullscreen'] = vi.fn(async () => {
    if (refuses) throw new TypeError('Permissions check failed')
    // Safari's own ask answers before the screen has changed: it arrives `arrives` ms after.
    if (arrives > 0) return void setTimeout(enter, arrives)
    enter()
  })
  doc[webkit ? 'webkitExitFullscreen' : 'exitFullscreen'] = vi.fn(async () => {
    doc[elementKey] = null
    fire()
  })
  return doc as never
}

describe('browserFullScreen', () => {
  it('asks for the screen and gives it back', async () => {
    const screen = browserFullScreen(fakeDocument(), null)
    expect(screen.supported()).toBe(true)
    expect(screen.on()).toBe(false)
    expect(await screen.set(true)).toBe(true)
    expect(screen.on()).toBe(true)
    expect(await screen.set(false)).toBe(true)
    expect(screen.on()).toBe(false)
  })

  it('speaks Safari\'s spelling of it', async () => {
    const screen = browserFullScreen(fakeDocument({ webkit: true }), null)
    expect(screen.supported()).toBe(true)
    expect(await screen.set(true)).toBe(true)
    expect(screen.on()).toBe(true)
  })

  it('waits for the screen to arrive, though the ask answered before it had', async () => {
    const screen = browserFullScreen(fakeDocument({ webkit: true, arrives: 10 }), null)
    const asking = screen.set(true)
    expect(screen.on()).toBe(false)
    expect(await asking).toBe(true)
    expect(screen.on()).toBe(true)
    // So the give-back that waited for that ask has a screen to give back.
    expect(await screen.set(false)).toBe(true)
    expect(screen.on()).toBe(false)
  })

  it('is not supported where the frame withholds it, and asks for nothing there', async () => {
    const doc = fakeDocument({ enabled: false })
    const screen = browserFullScreen(doc, null)
    expect(screen.supported()).toBe(false)
    expect(await screen.set(true)).toBe(false)
    expect(screen.on()).toBe(false)
  })

  it('says so when the browser refuses: an ask with no press behind it', async () => {
    const screen = browserFullScreen(fakeDocument({ refuses: true }), null)
    expect(await screen.set(true)).toBe(false)
    expect(screen.on()).toBe(false)
  })

  it('tells whoever watches of every change, until they stop', async () => {
    const screen = browserFullScreen(fakeDocument(), null)
    const seen = vi.fn()
    const stop = screen.watch(seen)
    await screen.set(true)
    expect(seen).toHaveBeenCalledTimes(1)
    stop()
    await screen.set(false)
    expect(seen).toHaveBeenCalledTimes(1)
  })

  it('counts a window made full screen by the browser itself, and leaves that one alone', async () => {
    const screen = browserFullScreen(fakeDocument(), { matchMedia: () => ({ matches: true }) })
    expect(screen.on()).toBe(true)
    // Nothing of the page's to give back.
    expect(await screen.set(false)).toBe(false)
  })

  it('has nothing to offer with no document at all', async () => {
    const screen = browserFullScreen(null, null)
    expect(screen.supported()).toBe(false)
    expect(await screen.set(true)).toBe(false)
    expect(screen.watch(() => {})).toBeTypeOf('function')
  })
})
