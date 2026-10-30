// @vitest-environment jsdom
//
// The picture in a window of its own, as the page keeps it: the window it opens, the line it sends down, and
// what it says of whether the picture shows there.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { quietSignals, type VisualFrame, visualPalette, DEFAULT_PALETTE } from '@kieranklaassen/live-mix/visuals'

import { SCREEN_LOOK_MS, SCREEN_SEEK_MS, useVisualScreen, type ScreenWindow } from '@/pages/live/use-visual-screen'
import { SCREEN_FEATURES, SCREEN_PEDALS, SCREEN_WINDOW, screenLineOf } from '@/pages/live/visual-screen'

const frame: VisualFrame = { signals: quietSignals(), layers: [], palette: visualPalette(DEFAULT_PALETTE), grain: 0 }
const frameAt = () => frame

type TestWindow = { -readonly [Key in keyof ScreenWindow]: ScreenWindow[Key] } & { focused: number }

/** A page for the window, loaded: it has the place that is kept for the pedals. */
function loaded(): Document {
  const page = document.implementation.createHTMLDocument('screen')
  const place = page.createElement('div')
  place.id = SCREEN_PEDALS
  page.body.append(place)
  return page
}

/** The browser's windows as the test has them: each one asked for, and whether the browser lets one open. */
function windows() {
  const asked: { address: string; name: string; features: string; window: TestWindow }[] = []
  const state = { blocked: false }
  const open = (address: string, name: string, features: string) => {
    if (state.blocked) return null
    const made: TestWindow = {
      closed: false,
      focused: 0,
      focus() {
        made.focused += 1
      },
      close() {
        made.closed = true
      },
    }
    asked.push({ address, name, features, window: made })
    return made
  }
  return { asked, state, open }
}

/** The lines as the test has them: each sender made, whether a screen listens on it, and whether it was closed. */
function lines() {
  const made: { line: string; frameAt: (nowMs: number) => VisualFrame; watched: boolean; closed: boolean }[] = []
  const send = (line: string, at: (nowMs: number) => VisualFrame) => {
    const sender = { line, frameAt: at, watched: false, closed: false }
    made.push(sender)
    return {
      watched: () => sender.watched,
      close: () => {
        sender.closed = true
      },
    }
  }
  return { made, send }
}

function draw(page = './screen.html') {
  const browser = windows()
  const line = lines()
  const hook = renderHook(() => useVisualScreen({ frameAt, page, open: browser.open, send: line.send }))
  return { browser, line, hook, screen: () => hook.result.current }
}

const look = () => act(() => void vi.advanceTimersByTime(SCREEN_LOOK_MS))

beforeEach(() => {
  vi.useFakeTimers()
})
afterEach(() => {
  cleanup()
  vi.useRealTimers()
})

describe('the picture in a window of its own', () => {
  it('opens no line and no window until a screen is asked for', () => {
    const { browser, line, screen } = draw()
    look()
    expect(screen().shown).toBe(false)
    expect(browser.asked).toEqual([])
    expect(line.made).toEqual([])
  })

  it('opens the screen beside the page, and sends the picture down the line its address names', () => {
    const { browser, line, screen } = draw()
    let opened = false
    act(() => {
      opened = screen().open()
    })
    expect(opened).toBe(true)
    expect(screen().shown).toBe(true)
    expect(browser.asked).toHaveLength(1)
    const [asked] = browser.asked
    expect(asked.name).toBe(SCREEN_WINDOW)
    expect(asked.features).toBe(SCREEN_FEATURES)
    const address = new URL(asked.address)
    expect(address.pathname).toBe(new URL('./screen.html', window.location.href).pathname)
    expect(line.made).toHaveLength(1)
    expect(line.made[0].line).toBe(screenLineOf(address.hash))
    expect(line.made[0].frameAt(0)).toBe(frame)
  })

  it('opens it at the root of the site where the site names it so', () => {
    const { browser, screen } = draw('/screen.html')
    act(() => void screen().open())
    expect(new URL(browser.asked[0].address).pathname).toBe('/screen.html')
  })

  it('brings the window that is open forward, and opens no second one', () => {
    const { browser, line, screen } = draw()
    act(() => void screen().open())
    act(() => void screen().open())
    expect(browser.asked).toHaveLength(1)
    expect(browser.asked[0].window.focused).toBe(1)
    expect(line.made).toHaveLength(1)
  })

  it('says so where the browser lets no window open, and sends nothing', () => {
    const { browser, line, screen } = draw()
    browser.state.blocked = true
    let opened = true
    act(() => {
      opened = screen().open()
    })
    expect(opened).toBe(false)
    expect(screen().shown).toBe(false)
    expect(screen().refused).toBe(true)
    expect(line.made).toEqual([])
    // Allowed after all: the next press opens it, and nothing is said of the refusal any more.
    browser.state.blocked = false
    act(() => void screen().open())
    expect(screen().shown).toBe(true)
    expect(screen().refused).toBe(false)
  })

  it('sees that the person closed the window', () => {
    const { browser, screen } = draw()
    act(() => void screen().open())
    look()
    expect(screen().shown).toBe(true)
    browser.asked[0].window.close()
    look()
    expect(screen().shown).toBe(false)
  })

  it('closes the window it opened, and opens it again on the same line', () => {
    const { browser, line, screen } = draw()
    act(() => void screen().open())
    act(() => screen().close())
    expect(browser.asked[0].window.closed).toBe(true)
    expect(screen().shown).toBe(false)
    // The line stays for the visit: the next window is told the same name.
    expect(line.made[0].closed).toBe(false)
    act(() => void screen().open())
    expect(browser.asked).toHaveLength(2)
    expect(browser.asked[1].address).toBe(browser.asked[0].address)
    expect(line.made).toHaveLength(1)
    expect(screen().shown).toBe(true)
  })

  it('shows as open while a screen listens, whoever opened it', () => {
    const { browser, line, screen } = draw()
    act(() => void screen().open())
    line.made[0].watched = true
    act(() => screen().close())
    // The window this page opened is gone, and another still listens (the same address in a second window): it
    // shows at the next look.
    expect(browser.asked[0].window.closed).toBe(true)
    expect(screen().shown).toBe(false)
    look()
    expect(screen().shown).toBe(true)
    line.made[0].watched = false
    look()
    expect(screen().shown).toBe(false)
  })

  it('stops sending when the page goes', () => {
    const { line, hook, screen } = draw()
    act(() => void screen().open())
    hook.unmount()
    expect(line.made[0].closed).toBe(true)
  })

  it('still opens the window where nothing can carry the frames', () => {
    const browser = windows()
    const quiet = vi.spyOn(console, 'error').mockImplementation(() => {})
    const hook = renderHook(() =>
      useVisualScreen({
        frameAt,
        page: './screen.html',
        open: browser.open,
        send: () => {
          throw new Error('no line')
        },
      }),
    )
    act(() => void hook.result.current.open())
    expect(hook.result.current.shown).toBe(true)
    browser.asked[0].window.close()
    look()
    expect(hook.result.current.shown).toBe(false)
    quiet.mockRestore()
  })

  describe('the place for the pedals in the window', () => {
    const seek = () => act(() => void vi.advanceTimersByTime(SCREEN_SEEK_MS))

    it('has none until a window is opened, and none while that window\'s page is still loading', () => {
      const { screen } = draw()
      expect(screen().layer).toBeNull()
      act(() => void screen().open())
      seek()
      expect(screen().layer).toBeNull()
      expect(screen().frame).toBeUndefined()
    })

    it('finds it once the page is there, soon after the window opened', () => {
      const { browser, screen } = draw()
      act(() => void screen().open())
      seek()
      const page = loaded()
      browser.asked[0].window.document = page
      seek()
      expect(screen().layer).toBe(page.getElementById(SCREEN_PEDALS))
    })

    it('draws there with the window\'s own frames', () => {
      const { browser, screen } = draw()
      act(() => void screen().open())
      const asked: unknown[] = []
      const dropped: number[] = []
      Object.assign(browser.asked[0].window, {
        document: loaded(),
        requestAnimationFrame: (callback: (timeMs: number) => void) => asked.push(callback) + 40,
        cancelAnimationFrame: (handle: number) => void dropped.push(handle),
      })
      seek()
      const tick = () => {}
      const handle = screen().frame!.request(tick)
      expect(asked).toEqual([tick])
      screen().frame!.cancel(handle)
      expect(dropped).toEqual([41])
    })

    it('empties what a page that is gone left there', () => {
      const { browser, screen } = draw()
      act(() => void screen().open())
      const page = loaded()
      page.getElementById(SCREEN_PEDALS)!.append(page.createElement('p'))
      browser.asked[0].window.document = page
      seek()
      expect(screen().layer!.childElementCount).toBe(0)
    })

    it('finds the new place when the window\'s page is loaded again', () => {
      const { browser, screen } = draw()
      act(() => void screen().open())
      browser.asked[0].window.document = loaded()
      seek()
      const first = screen().layer
      const again = loaded()
      browser.asked[0].window.document = again
      look()
      expect(screen().layer).toBe(again.getElementById(SCREEN_PEDALS))
      expect(screen().layer).not.toBe(first)
    })

    it('has none once the window is closed, by the page or by the person', () => {
      const { browser, screen } = draw()
      act(() => void screen().open())
      browser.asked[0].window.document = loaded()
      seek()
      act(() => screen().close())
      expect(screen().layer).toBeNull()

      act(() => void screen().open())
      browser.asked[1].window.document = loaded()
      seek()
      expect(screen().layer).not.toBeNull()
      browser.asked[1].window.close()
      look()
      expect(screen().layer).toBeNull()
    })

    it('has none in a window that went to another site, whose page cannot be reached', () => {
      const { browser, screen } = draw()
      act(() => void screen().open())
      Object.defineProperty(browser.asked[0].window, 'document', {
        get() {
          throw new DOMException('Blocked a frame from accessing a cross-origin frame.', 'SecurityError')
        },
      })
      seek()
      look()
      expect(screen().layer).toBeNull()
      expect(screen().shown).toBe(true)
    })

    it('takes what it drew there with it when the page is left', () => {
      const { browser, screen } = draw()
      act(() => void screen().open())
      browser.asked[0].window.document = loaded()
      seek()
      const layer = screen().layer!
      layer.append(layer.ownerDocument.createElement('p'))
      window.dispatchEvent(new Event('pagehide'))
      expect(layer.childElementCount).toBe(0)
    })
  })
})
