// @vitest-environment jsdom
//
// The set player's page, opened by itself: what it says over the field while
// a piece is dropped on it, opens, or cannot be opened. The piece is the
// test: each one that is asked for opens, or fails, when the test says so.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { request } from '@/player/protocol'

interface Asked {
  opens(name: string): void
  fails(why: string): void
}

const asked: Asked[] = []

/** A piece as far as the page and the bridge read it: nothing in it, standing still. */
function piece(name: string) {
  const rig = {
    snapshot: {
      set: { scenes: [], cues: [], dials: [] },
      dials: {},
      scene: null,
      queued: null,
      following: false,
      performing: false,
    },
    subscribe: () => () => {},
    onEvent: () => () => {},
    headingOf: () => 1,
  }
  const played = {
    name,
    rig,
    silent: [],
    bpm: () => 90,
    sounds: () => [],
    now: () => 0,
    soundOn: () => true,
    resume: async () => {},
    onSound: () => () => {},
    transport: { state: 'stopped', start() {}, stop() {}, onChange: () => () => {} },
    setVolume() {},
    close: async () => {},
  }
  return { name, rig, played, arrangement: { snapshot: { bars: 4 } } }
}

vi.mock('@/player/piece', () => ({
  openPiece: () =>
    new Promise((resolve, reject) => {
      asked.push({ opens: (name) => resolve(piece(name)), fails: (why) => reject(new Error(why)) })
    }),
  playedPiece: (opened: ReturnType<typeof piece>) => opened.played,
}))

vi.mock('@/player/view', () => ({ fieldMarks: () => [], fieldSeconds: () => 0, paintField: () => {} }))

/** Lets everything that is waiting on a promise run. */
const settle = () => new Promise((resolve) => setTimeout(resolve, 0))

/** A file is dropped on the page. */
function drop() {
  const file = { arrayBuffer: async () => new ArrayBuffer(4) }
  window.dispatchEvent(Object.assign(new Event('drop'), { dataTransfer: { files: [file] } }))
}

/** The words over the field: not the label of the button that may stand under them. */
const said = () =>
  [...(document.getElementById('say')?.childNodes ?? [])]
    .filter((node) => node.nodeType === Node.TEXT_NODE)
    .map((node) => node.textContent)
    .join('')

// What the page listens for is taken away again after each test: the next one is a page of its own.
let listening: [EventTarget, string, EventListenerOrEventListenerObject][] = []

beforeEach(async () => {
  asked.length = 0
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
  // jsdom has no canvas to draw on, and says so each time it is asked.
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
  Object.defineProperty(document, 'visibilityState', { value: 'visible', configurable: true })
  document.body.innerHTML = `
    <div class="field"><canvas id="field"></canvas><div id="say" role="status"></div></div>
    <button id="play" type="button" disabled>Play</button>
    <span id="name"></span><span id="standing"></span>
    <div id="scenes"></div>
    <input id="file" type="file">`
  vi.resetModules()
})

afterEach(() => {
  for (const [target, type, listener] of listening) target.removeEventListener(type, listener)
  vi.unstubAllGlobals()
  vi.restoreAllMocks()
  document.body.replaceChildren()
  window.history.replaceState({}, '', '/')
})

/** The page, opened by itself. */
const page = () => import('./player')

/** The page in a frame of another page's, which is the test: it asks as that page would. */
async function held(address: string) {
  const host = { postMessage: vi.fn() }
  vi.spyOn(window, 'parent', 'get').mockReturnValue(host as unknown as Window)
  window.history.replaceState({}, '', address)
  await import('./player')
  let id = 0
  return {
    ask(call: 'open', args: { file: ArrayBuffer }) {
      id += 1
      const message = new MessageEvent('message', { data: request(id, call, args), origin: 'https://game.example' })
      Object.defineProperty(message, 'source', { value: host })
      window.dispatchEvent(message)
    },
  }
}

describe('what the player’s page says over its field', () => {
  it('asks for a piece while none is open, and says a piece is opening once one is dropped', async () => {
    await page()
    expect(said()).toContain('Drop a piece saved from Ambient Town here.')
    drop()
    await settle()
    expect(said()).toBe('Opening the piece.')
    asked[0]!.opens('Town')
    await settle()
    expect(said()).toBe('')
    expect(document.getElementById('name')?.textContent).toBe('Town')
  })

  it('says why a file could not be opened', async () => {
    await page()
    drop()
    await settle()
    asked[0]!.fails('This file is not a piece this player can read.')
    await settle()
    expect(said()).toBe('This file is not a piece this player can read.')
  })

  it('still offers to open a piece under why the last file could not be opened, which a touch screen has no other way past', async () => {
    await page()
    drop()
    await settle()
    asked[0]!.fails('This file is not a piece this player can read.')
    await settle()
    expect(said()).toBe('This file is not a piece this player can read.')
    const open = document.querySelector<HTMLButtonElement>('#say button')
    expect(open?.textContent).toBe('Open a piece')
    const picker = vi.spyOn(document.getElementById('file') as HTMLInputElement, 'click').mockImplementation(() => {})
    open?.click()
    expect(picker).toHaveBeenCalledTimes(1)
  })

  it('offers no piece to open in a frame of another page, whose piece could not be fetched', async () => {
    vi.stubGlobal('fetch', vi.fn(async () => new Response(null, { status: 404 })))
    await held('/player.html?piece=gone.ambient')
    await settle()
    expect(said()).toMatch(/gone\.ambient could not be fetched \(404\)\.$/)
    expect(document.querySelector('#say button')).toBeNull()
  })

  it('says the next piece is opening, not why the last file could not be opened', async () => {
    await page()
    drop()
    await settle()
    asked[0]!.fails('This file is not a piece this player can read.')
    await settle()
    drop()
    await settle()
    expect(said()).toBe('Opening the piece.')
    asked[1]!.opens('Town')
    await settle()
    expect(said()).toBe('')
  })

  it('goes on saying a piece is opening while a second one dropped after it still opens', async () => {
    await page()
    drop()
    drop()
    await settle()
    expect(said()).toBe('Opening the piece.')
    asked[0]!.opens('First')
    await settle()
    // The first is closed for the second, which is not open yet.
    expect(asked).toHaveLength(2)
    expect(said()).toBe('Opening the piece.')
    asked[1]!.opens('Second')
    await settle()
    expect(said()).toBe('')
    expect(document.getElementById('name')?.textContent).toBe('Second')
  })

  it('no longer says why a file could not be opened once the one dropped after it is open', async () => {
    await page()
    drop()
    drop()
    await settle()
    asked[0]!.fails('This file is not a piece this player can read.')
    await settle()
    expect(said()).toBe('This file is not a piece this player can read.')
    asked[1]!.opens('Town')
    await settle()
    expect(document.getElementById('name')?.textContent).toBe('Town')
    expect(said()).toBe('')
  })

  it('no longer says its own piece could not be fetched once the page that holds it has opened another', async () => {
    vi.stubGlobal('fetch', vi.fn(async () => new Response(null, { status: 404 })))
    const host = await held('/player.html?piece=gone.ambient')
    await settle()
    expect(said()).toMatch(/gone\.ambient could not be fetched \(404\)\.$/)
    host.ask('open', { file: new ArrayBuffer(4) })
    await settle()
    asked[0]!.opens('Town')
    await settle()
    expect(document.getElementById('name')?.textContent).toBe('Town')
    expect(said()).toBe('')
  })
})
