// @vitest-environment jsdom
//
// The screen's page: which line it listens on, what it says over the picture, and what it does when its address
// changes or its window goes. The line and the canvas are the test's: nothing is drawn here.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

interface Listened {
  line: string
  live: boolean
  closed: boolean
}

const listened: Listened[] = []
const shown = { drawn: true, options: null as { always?: boolean; still?: () => boolean } | null }

vi.mock('@kieranklaassen/live-mix/visuals', () => ({
  VISUALS_NOT_DRAWN_NOTE: 'No picture here.',
  receiveVisuals: (line: string) => {
    const one: Listened = { line, live: false, closed: false }
    listened.push(one)
    return {
      frameAt: () => ({}),
      live: () => one.live,
      close: () => {
        one.closed = true
      },
    }
  },
  showVisuals: (_canvas: unknown, _frameAt: unknown, options: { always?: boolean; still?: () => boolean }) => {
    shown.options = options
    return shown.drawn ? () => {} : null
  },
}))

const said = () => document.getElementById('say')!.textContent
const standing = () => document.body.dataset.standing
const look = () => vi.advanceTimersByTime(500)

/** The page as `screen.html` has it, at an address that ends in `hash`, with its script run. */
async function open(hash: string) {
  // The address is set without a word to the page: what it hears of a change is the test's to say.
  window.history.replaceState({}, '', `/screen.html${hash}`)
  document.body.innerHTML = '<canvas id="picture"></canvas><div id="say"></div><div id="hint"></div>'
  document.body.dataset.rest = ''
  vi.resetModules()
  await import('./screen')
}

// What the page listens for is taken away again after each test: the next one is a page of its own.
let listening: [EventTarget, string, EventListenerOrEventListenerObject][] = []

beforeEach(() => {
  vi.useFakeTimers()
  listened.length = 0
  shown.drawn = true
  shown.options = null
  listening = []
  for (const target of [window, document]) {
    const add = target.addEventListener.bind(target)
    vi.spyOn(target, 'addEventListener').mockImplementation(
      (type: string, listener: EventListenerOrEventListenerObject, options?: boolean | AddEventListenerOptions) => {
        listening.push([target, type, listener])
        add(type, listener, options)
      },
    )
  }
})
afterEach(() => {
  for (const [target, type, listener] of listening) target.removeEventListener(type, listener)
  vi.restoreAllMocks()
  vi.useRealTimers()
  document.body.replaceChildren()
  window.history.replaceState({}, '', '/')
})

describe('the screen page', () => {
  it('listens on the line its address names, and waits for the piece', async () => {
    await open('#abcdefgh1234')
    expect(listened.map((one) => one.line)).toEqual(['ambient-town.visuals.abcdefgh1234'])
    expect(said()).toBe('Waiting for the piece.')
    expect(standing()).toBe('waiting')
    // Painted whatever the system says of motion, and only while there is a line.
    expect(shown.options?.always).toBe(true)
    expect(shown.options?.still?.()).toBe(false)
  })

  it('says nothing over the picture while it comes, and says so when it stops coming', async () => {
    await open('#abcdefgh1234')
    listened[0].live = true
    look()
    expect(said()).toBe('')
    expect(standing()).toBe('live')
    listened[0].live = false
    look()
    expect(said()).toMatch(/closed or was loaded again/)
    expect(standing()).toBe('lost')
    // It comes back as it went.
    listened[0].live = true
    look()
    expect(said()).toBe('')
  })

  it('says where it is opened from when its address names no line', async () => {
    await open('')
    expect(listened).toEqual([])
    expect(said()).toMatch(/Visuals tab of the browser, Screen/)
    expect(standing()).toBe('unnamed')
    expect(shown.options?.still?.()).toBe(true)
  })

  it('takes nothing but a name for a name', async () => {
    await open('#line=<script>')
    expect(listened).toEqual([])
    expect(standing()).toBe('unnamed')
  })

  it('listens on the new line when it is asked for with another name', async () => {
    await open('#abcdefgh1234')
    listened[0].live = true
    look()
    window.history.replaceState({}, '', '/screen.html#zyxwvuts9876')
    window.dispatchEvent(new Event('hashchange'))
    expect(listened[0].closed).toBe(true)
    expect(listened[1].line).toBe('ambient-town.visuals.zyxwvuts9876')
    // Nothing came on this line yet: it waits, and has not lost anything.
    expect(said()).toBe('Waiting for the piece.')
  })

  it('says it is gone when its window goes, and listens again when the browser brings it back', async () => {
    await open('#abcdefgh1234')
    window.dispatchEvent(new Event('pagehide'))
    expect(listened[0].closed).toBe(true)
    window.dispatchEvent(Object.assign(new Event('pageshow'), { persisted: false }))
    expect(listened).toHaveLength(1)
    window.dispatchEvent(Object.assign(new Event('pageshow'), { persisted: true }))
    expect(listened).toHaveLength(2)
    expect(listened[1].closed).toBe(false)
  })

  it('says so where this browser cannot draw the picture', async () => {
    shown.drawn = false
    await open('#abcdefgh1234')
    expect(said()).toBe('No picture here.')
    expect(standing()).toBe('undrawn')
  })

  it('shows the pointer while it moves, and puts it away when it rests', async () => {
    await open('#abcdefgh1234')
    expect(document.body.dataset.rest).toBe('')
    window.dispatchEvent(new Event('pointermove'))
    expect(document.body.dataset.rest).toBeUndefined()
    vi.advanceTimersByTime(2499)
    expect(document.body.dataset.rest).toBeUndefined()
    vi.advanceTimersByTime(1)
    expect(document.body.dataset.rest).toBe('')
  })

  it('fills the screen on F and on a double click where the browser gives it, and leaves it the same way', async () => {
    await open('#abcdefgh1234')
    const hint = () => document.getElementById('hint')!.textContent
    // jsdom has no full screen: nothing is offered, and the keys do nothing.
    expect(hint()).toBe('')
    window.dispatchEvent(new KeyboardEvent('keydown', { key: 'f' }))

    const asked = { fill: 0, leave: 0 }
    Object.defineProperty(document, 'fullscreenEnabled', { configurable: true, value: true })
    let element: Element | null = null
    Object.defineProperty(document, 'fullscreenElement', { configurable: true, get: () => element })
    document.documentElement.requestFullscreen = async () => {
      asked.fill += 1
      element = document.documentElement
    }
    document.exitFullscreen = async () => {
      asked.leave += 1
      element = null
    }
    try {
      document.dispatchEvent(new Event('fullscreenchange'))
      expect(hint()).toBe('A double click or F fills the screen')
      window.dispatchEvent(new KeyboardEvent('keydown', { key: 'f' }))
      expect(asked).toEqual({ fill: 1, leave: 0 })
      document.dispatchEvent(new Event('fullscreenchange'))
      expect(hint()).toBe('F or Escape leaves the full screen')
      window.dispatchEvent(new Event('dblclick'))
      expect(asked).toEqual({ fill: 1, leave: 1 })
      // A key held with Command or Control is the browser's own.
      window.dispatchEvent(new KeyboardEvent('keydown', { key: 'f', metaKey: true }))
      window.dispatchEvent(new KeyboardEvent('keydown', { key: 'f', ctrlKey: true }))
      expect(asked).toEqual({ fill: 1, leave: 1 })
    } finally {
      delete (document as { fullscreenEnabled?: boolean }).fullscreenEnabled
      delete (document as { fullscreenElement?: Element | null }).fullscreenElement
    }
  })
})
