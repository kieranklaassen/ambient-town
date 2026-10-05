import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import {
  CABLE_CONFIRM_MS,
  CABLE_PROTOCOLS,
  CABLE_REOPEN_MS,
  CABLE_STALE_MS,
  STATION_CHANNEL,
  StationCable,
  type CableSocket,
  type Stamped,
} from './cable'

const URL = 'wss://ambient.test/cable'

/** The server's end of one socket, as the page sees it. */
class FakeSocket implements CableSocket {
  /** Every frame the page sent, parsed. */
  readonly sent: Record<string, any>[] = []
  closed = false
  private readonly listeners = new Map<string, ((event: { data?: unknown }) => void)[]>()

  constructor(readonly url: string) {}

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

  /** The socket closes under the page: a deploy, a network that went away. */
  drop(): void {
    for (const listener of this.listeners.get('close') ?? []) listener({})
  }

  /** What the page subscribed with, once it has. */
  get identifier(): string {
    return this.sent.find((frame) => frame.command === 'subscribe')?.identifier
  }

  /** What the page asked the channel to do, in order. */
  get relayed(): unknown[] {
    return this.sent.filter((frame) => frame.command === 'message').map((frame) => JSON.parse(frame.data))
  }

  welcome(): void {
    this.say({ type: 'welcome' })
  }

  confirm(): void {
    this.say({ type: 'confirm_subscription', identifier: this.identifier })
  }

  /** The channel passes a message on to this station. */
  deliver(message: unknown): void {
    this.say({ identifier: this.identifier, message })
  }
}

function setup() {
  const sockets: FakeSocket[] = []
  const cable = new StationCable({
    url: URL,
    station: 'station-a',
    openSocket: (url) => {
      const socket = new FakeSocket(url)
      sockets.push(socket)
      return socket
    },
  })
  const changes: string[] = []
  cable.onChange(() => changes.push(cable.status))
  const heard: Stamped[] = []
  cable.onMessage((message) => heard.push(message))
  return { cable, sockets, changes, heard }
}

/** A cable whose first socket is subscribed and confirmed. */
function confirmed() {
  const rig = setup()
  rig.cable.open()
  rig.sockets[0].welcome()
  rig.sockets[0].confirm()
  return rig
}

beforeEach(() => {
  vi.useFakeTimers()
  // The middle of the spread a wait is drawn from: the wait as it is named.
  vi.spyOn(Math, 'random').mockReturnValue(0.5)
})

afterEach(() => {
  vi.useRealTimers()
  vi.restoreAllMocks()
})

describe('StationCable', () => {
  it('names the two protocols Action Cable answers to', () => {
    expect(CABLE_PROTOCOLS).toEqual(['actioncable-v1-json', 'actioncable-unsupported'])
  })

  it('subscribes with the station id after the welcome, and is on only once the server confirms', () => {
    const { cable, sockets, changes } = setup()
    expect(cable.status).toBe('off')

    cable.open()
    expect(cable.status).toBe('connecting')
    expect(sockets.map((socket) => socket.url)).toEqual([URL])
    expect(sockets[0].sent).toEqual([])

    sockets[0].welcome()
    expect(sockets[0].sent).toHaveLength(1)
    expect(sockets[0].sent[0].command).toBe('subscribe')
    const identifier = JSON.parse(sockets[0].identifier)
    expect(identifier).toEqual({ channel: STATION_CHANNEL, station: 'station-a', sock: expect.any(String) })
    // What the channel holds a socket's id to.
    expect(identifier.sock).toMatch(/^[A-Za-z0-9_-]{1,64}$/)
    expect(cable.status).toBe('connecting')
    expect(cable.sock).toBeNull()

    sockets[0].confirm()
    expect(cable.status).toBe('on')
    expect(cable.sock).toBe(identifier.sock)
    expect(changes).toEqual(['connecting', 'on'])
  })

  it('hands on what the channel relays, and asks the channel to relay what it is given', () => {
    const { cable, sockets, heard } = confirmed()

    const message = { from: 'station-b', sock: 'sock-b', at: 1_000, body: { kind: 'yield' } }
    sockets[0].deliver(message)
    // Another subscription's message, and one that is not stamped, are not for the page.
    sockets[0].say({ identifier: '{"channel":"OtherChannel"}', message })
    sockets[0].deliver({ body: { kind: 'yield' } })
    expect(heard).toEqual([message])

    cable.send({ body: { kind: 'yield' } })
    cable.send({ to: 'station-b', body: { kind: 'ack', id: 'c1' } })
    expect(sockets[0].sent.slice(1).map((frame) => [frame.command, frame.identifier])).toEqual([
      ['message', sockets[0].identifier],
      ['message', sockets[0].identifier],
    ])
    expect(sockets[0].relayed).toEqual([
      { action: 'relay', body: { kind: 'yield' } },
      { action: 'relay', to: 'station-b', body: { kind: 'ack', id: 'c1' } },
    ])
  })

  it('is refused by a disconnect that says not to come back, and opens no further socket', () => {
    const { cable, sockets } = setup()
    cable.open()
    sockets[0].say({ type: 'disconnect', reason: 'unauthorized', reconnect: false })
    expect(cable.status).toBe('refused')
    expect(sockets[0].closed).toBe(true)

    sockets[0].drop()
    vi.advanceTimersByTime(60_000)
    expect(sockets).toHaveLength(1)
    expect(cable.status).toBe('refused')
  })

  it('opens again after a disconnect that allows it', () => {
    const { cable, sockets } = confirmed()
    sockets[0].say({ type: 'disconnect', reason: 'server_restart', reconnect: true })
    expect(cable.status).toBe('connecting')
    expect(sockets[0].closed).toBe(true)

    vi.advanceTimersByTime(CABLE_REOPEN_MS)
    expect(sockets).toHaveLength(2)
  })

  it('opens again after a close, under a new socket id, and sends what was queued once that is confirmed', () => {
    const { cable, sockets, changes } = confirmed()
    const first = cable.sock

    sockets[0].drop()
    expect(cable.status).toBe('connecting')
    expect(cable.sock).toBeNull()
    cable.send({ body: { kind: 'yield' } })
    cable.send({ to: 'station-b', body: { kind: 'need', epoch: 'r1:1', seq: 4 } })
    expect(sockets[0].relayed).toEqual([])

    vi.advanceTimersByTime(CABLE_REOPEN_MS - 1)
    expect(sockets).toHaveLength(1)
    vi.advanceTimersByTime(1)
    expect(sockets).toHaveLength(2)

    sockets[1].welcome()
    expect(sockets[1].relayed).toEqual([])
    sockets[1].confirm()
    expect(cable.status).toBe('on')
    expect(sockets[1].relayed).toEqual([
      { action: 'relay', body: { kind: 'yield' } },
      { action: 'relay', to: 'station-b', body: { kind: 'need', epoch: 'r1:1', seq: 4 } },
    ])
    expect(cable.sock).not.toBe(first)
    expect(JSON.parse(sockets[1].identifier).sock).toBe(cable.sock)
    expect(changes).toEqual(['connecting', 'on', 'connecting', 'on'])
  })

  it('spreads the wait, so that stations a deploy dropped together do not come back together', () => {
    const early = setup()
    vi.mocked(Math.random).mockReturnValue(0)
    early.cable.open()
    early.sockets[0].drop()
    vi.advanceTimersByTime(CABLE_REOPEN_MS / 2 - 1)
    expect(early.sockets).toHaveLength(1)
    vi.advanceTimersByTime(1)
    expect(early.sockets).toHaveLength(2)

    const late = setup()
    vi.mocked(Math.random).mockReturnValue(0.99)
    late.cable.open()
    late.sockets[0].drop()
    vi.advanceTimersByTime(CABLE_REOPEN_MS)
    expect(late.sockets).toHaveLength(1)
    vi.advanceTimersByTime(CABLE_REOPEN_MS / 2)
    expect(late.sockets).toHaveLength(2)
  })

  it('waits longer before each socket that follows one the server never confirmed', () => {
    const { cable, sockets } = setup()
    cable.open()
    const waits: number[] = []
    for (let attempt = 0; attempt < 6; attempt += 1) {
      sockets[sockets.length - 1].drop()
      const opened = sockets.length
      let waited = 0
      while (sockets.length === opened) {
        vi.advanceTimersByTime(CABLE_REOPEN_MS)
        waited += CABLE_REOPEN_MS
      }
      waits.push(waited)
    }
    expect(waits).toEqual([500, 1000, 2000, 4000, 8000, 8000])

    // A confirmed socket starts the count again.
    sockets[sockets.length - 1].welcome()
    sockets[sockets.length - 1].confirm()
    sockets[sockets.length - 1].drop()
    const opened = sockets.length
    vi.advanceTimersByTime(CABLE_REOPEN_MS)
    expect(sockets).toHaveLength(opened + 1)
  })

  it('counts a socket with no ping for seven seconds as dead: closes it and opens another', () => {
    const { cable, sockets } = confirmed()
    for (let second = 0; second < 12; second += 3) {
      vi.advanceTimersByTime(3_000)
      sockets[0].say({ type: 'ping', message: second })
    }
    expect(cable.status).toBe('on')
    expect(sockets).toHaveLength(1)

    vi.advanceTimersByTime(CABLE_STALE_MS - 1)
    expect(sockets[0].closed).toBe(false)
    vi.advanceTimersByTime(1)
    expect(sockets[0].closed).toBe(true)
    expect(cable.status).toBe('connecting')

    vi.advanceTimersByTime(CABLE_REOPEN_MS)
    expect(sockets).toHaveLength(2)
    // The dead socket's own close, when it comes, opens nothing more.
    sockets[0].drop()
    vi.advanceTimersByTime(CABLE_REOPEN_MS)
    expect(sockets).toHaveLength(2)
  })

  it('says when the server was last heard, which a page that slept reads when it finds its socket dead', () => {
    const { cable, sockets } = setup()
    expect(cable.lastHeardAt).toBeNull()
    cable.open()
    // A socket opened is not a server heard.
    expect(cable.lastHeardAt).toBeNull()
    sockets[0].welcome()
    sockets[0].confirm()
    const confirmedAt = Date.now()
    expect(cable.lastHeardAt).toBe(confirmedAt)
    vi.advanceTimersByTime(3_000)
    sockets[0].say({ type: 'ping', message: 1 })
    expect(cable.lastHeardAt).toBe(confirmedAt + 3_000)

    // The computer sleeps for an hour: no timer runs, and the first to run finds the socket silent.
    vi.setSystemTime(Date.now() + 3_600_000)
    vi.advanceTimersByTime(CABLE_STALE_MS)
    expect(cable.status).toBe('connecting')
    expect(cable.lastHeardAt).toBe(confirmedAt + 3_000)
    vi.advanceTimersByTime(CABLE_REOPEN_MS)
    sockets[1].welcome()
    expect(cable.lastHeardAt).toBe(Date.now())
  })

  it('reports none when the server confirms nothing in five seconds, and asks again only on the next socket', () => {
    const { cable, sockets } = setup()
    cable.open()
    sockets[0].welcome()
    vi.advanceTimersByTime(3_000)
    sockets[0].say({ type: 'ping', message: 1 })
    vi.advanceTimersByTime(CABLE_CONFIRM_MS - 3_000 - 1)
    expect(cable.status).toBe('connecting')
    vi.advanceTimersByTime(1)
    expect(cable.status).toBe('none')

    // The socket stays as long as the server pings it, and nothing more is asked on it.
    for (let second = 0; second < 30; second += 3) {
      sockets[0].say({ type: 'ping', message: second })
      vi.advanceTimersByTime(3_000)
    }
    expect(sockets).toHaveLength(1)
    expect(sockets[0].sent).toHaveLength(1)
    expect(cable.status).toBe('none')

    sockets[0].drop()
    expect(cable.status).toBe('connecting')
    vi.advanceTimersByTime(CABLE_REOPEN_MS)
    sockets[1].welcome()
    expect(sockets[1].sent.map((frame) => frame.command)).toEqual(['subscribe'])
    sockets[1].confirm()
    expect(cable.status).toBe('on')
  })

  it('reports none when the server rejects the subscription', () => {
    const { cable, sockets } = setup()
    cable.open()
    sockets[0].welcome()
    sockets[0].say({ type: 'reject_subscription', identifier: sockets[0].identifier })
    expect(cable.status).toBe('none')
    vi.advanceTimersByTime(CABLE_CONFIRM_MS)
    expect(cable.status).toBe('none')
    expect(sockets[0].sent).toHaveLength(1)
  })

  it('closes for good when the page closes it', () => {
    const { cable, sockets } = confirmed()
    cable.close()
    expect(cable.status).toBe('off')
    expect(sockets[0].closed).toBe(true)
    sockets[0].drop()
    vi.advanceTimersByTime(60_000)
    expect(sockets).toHaveLength(1)
  })
})
