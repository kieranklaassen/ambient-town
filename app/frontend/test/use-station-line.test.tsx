// @vitest-environment jsdom
//
// The way to the account's line (`pageLine`, `desktopLine`) and the line a
// page is handed by it (`cableLine`), on the browser's own `WebSocket`. Every
// other test of a station hands in a line kept in memory, or a cable a socket
// of its own, so this is where the address a page opens is run, and the
// opening, opening again and closing of its socket. The global `WebSocket` is
// a stand-in that keeps what each socket was opened with and whether the page
// closed it.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { DesktopAccount } from '@/pages/live/session-account'
import { desktopLine, pageLine } from '@/pages/live/use-station'
import { CABLE_PROTOCOLS, CABLE_REOPEN_MS, STATION_CHANNEL, type CableSocket } from '@/station/cable'

/** Every socket the page opened, in order. */
let sockets: StandInSocket[] = []

/** The browser's socket as far as the cable uses one, with what it was opened with. */
class StandInSocket implements CableSocket {
  /** Every frame the page sent, parsed. */
  readonly sent: Record<string, any>[] = []
  closed = false
  private readonly listeners = new Map<string, ((event: { data?: unknown }) => void)[]>()

  constructor(
    readonly url: string,
    readonly protocols?: string | string[],
  ) {
    sockets.push(this)
  }

  addEventListener(type: string, listener: (event: { data?: unknown }) => void): void {
    this.listeners.set(type, [...(this.listeners.get(type) ?? []), listener])
  }

  send(data: string): void {
    this.sent.push(JSON.parse(data))
  }

  close(): void {
    this.closed = true
  }

  /** The server sends a frame. */
  say(frame: unknown): void {
    for (const listener of this.listeners.get('message') ?? []) listener({ data: JSON.stringify(frame) })
  }

  /** The socket's own close arrives, as it does a moment after the page closed it. */
  drop(): void {
    for (const listener of this.listeners.get('close') ?? []) listener({})
  }
}

/** Where each socket was opened, and whether it is still open. */
const opened = () => sockets.map(({ url, closed }) => ({ url, closed }))

const HERE = window.location.href

/** Puts the page at another address, as the browser has it when the server there served the page. */
function pageAt(url: string): void {
  ;(globalThis as unknown as { jsdom: { reconfigure(settings: { url: string }): void } }).jsdom.reconfigure({ url })
}

/** The desktop app's shell, as far as the line asks it: where it says the cable is. */
const shell = (cable: string | null) => ({ cable: async () => cable }) as DesktopAccount

beforeEach(() => {
  vi.useFakeTimers()
  // The middle of the spread a wait is drawn from: the wait as it is named.
  vi.spyOn(Math, 'random').mockReturnValue(0.5)
  sockets = []
  vi.stubGlobal('WebSocket', StandInSocket)
})

afterEach(() => {
  pageAt(HERE)
  vi.unstubAllGlobals()
  vi.useRealTimers()
  vi.restoreAllMocks()
})

describe('the line of a page the Rails app served', () => {
  it('opens one socket at the cable of the page\'s own server, and subscribes there as the station named', async () => {
    pageAt('http://studio.test:3000/live')
    const line = await pageLine()()
    const end = line!.join('st-a')
    expect(opened()).toEqual([{ url: 'ws://studio.test:3000/cable', closed: false }])
    expect(sockets[0].protocols).toEqual(CABLE_PROTOCOLS)

    sockets[0].say({ type: 'welcome' })
    const [subscribe] = sockets[0].sent
    expect(JSON.parse(subscribe.identifier)).toMatchObject({ channel: STATION_CHANNEL, station: 'st-a' })
    sockets[0].say({ type: 'confirm_subscription', identifier: subscribe.identifier })
    expect(end.status).toBe('on')
  })

  it('opens it at wss when the page is on https', async () => {
    pageAt('https://ambient.test/live')
    const line = await pageLine()()
    line!.join('st-a')
    expect(opened()).toEqual([{ url: 'wss://ambient.test/cable', closed: false }])
    expect(sockets[0].protocols).toEqual(CABLE_PROTOCOLS)
  })

  it('opened again, closes its socket and opens a second at the same address', async () => {
    pageAt('https://ambient.test/live')
    const line = await pageLine()()
    const end = line!.join('st-a')
    line!.reopen!()
    expect(opened()).toEqual([
      { url: 'wss://ambient.test/cable', closed: true },
      { url: 'wss://ambient.test/cable', closed: false },
    ])
    // The same end of the line, on its second socket.
    sockets[1].say({ type: 'welcome' })
    sockets[1].say({ type: 'confirm_subscription', identifier: sockets[1].sent[0].identifier })
    expect(end.status).toBe('on')
  })

  it('joined a second time, closes the cable it opened first', async () => {
    pageAt('https://ambient.test/live')
    const line = await pageLine()()
    const first = line!.join('st-a')
    const second = line!.join('st-b')
    expect(opened()).toEqual([
      { url: 'wss://ambient.test/cable', closed: true },
      { url: 'wss://ambient.test/cable', closed: false },
    ])
    expect(first.status).toBe('off')
    expect(second.status).toBe('connecting')
    // The first socket's own close, when it comes, opens nothing more.
    sockets[0].drop()
    vi.advanceTimersByTime(CABLE_REOPEN_MS * 2)
    expect(sockets).toHaveLength(2)
  })

  it('closed, leaves no socket open and opens none after', async () => {
    pageAt('https://ambient.test/live')
    const line = await pageLine()()
    const end = line!.join('st-a')
    line!.close!()
    expect(opened()).toEqual([{ url: 'wss://ambient.test/cable', closed: true }])
    expect(end.status).toBe('off')
    sockets[0].drop()
    vi.advanceTimersByTime(60_000)
    expect(sockets).toHaveLength(1)
  })
})

describe('the line of the desktop app', () => {
  it('is none when the shell names no cable: nobody is signed in', async () => {
    expect(await desktopLine(shell(null))()).toBeNull()
    expect(sockets).toEqual([])
  })

  it('opens its socket where the shell says the cable is', async () => {
    const line = await desktopLine(shell('wss://account.test/cable'))()
    line!.join('st-a')
    expect(opened()).toEqual([{ url: 'wss://account.test/cable', closed: false }])
    expect(sockets[0].protocols).toEqual(CABLE_PROTOCOLS)
  })
})
