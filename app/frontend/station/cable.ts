// The page's end of the line between stations: one WebSocket to the Rails
// app, speaking Action Cable's protocol for the one subscription the page
// needs, `StationChannel`.
//
// The protocol is small enough to speak here: the server says `welcome`,
// `ping` every three seconds, `confirm_subscription` or `reject_subscription`,
// `disconnect`, and each relayed message under the subscription's identifier;
// the page says `subscribe` and `message`. A client of its own takes its
// socket as a parameter (the tests hand in a stand-in, and so can the Mac app's
// shell), opens again on its own schedule after the drop every deploy brings,
// and stays quiet on a server that has no such channel: that server does not
// answer the subscribe at all.
//
// The server keeps nothing and replays nothing. What was relayed while the
// socket was down is gone, and the stations make up for it themselves
// (`wire.ts` and what is built on it).

import { newStationId } from './station-storage'

/** The subprotocols Action Cable answers to. */
export const CABLE_PROTOCOLS = ['actioncable-v1-json', 'actioncable-unsupported']

export const STATION_CHANNEL = 'StationChannel'

/** The server pings every 3 s; a socket silent for this long is counted as dead. */
export const CABLE_STALE_MS = 7000

/** How long the server has to confirm the subscription before the page takes it that there are no stations there. */
export const CABLE_CONFIRM_MS = 5000

/**
 * The wait before the first socket after a close; it doubles for each one the
 * server did not confirm. Each wait is taken at random between half of this
 * and half as much again: a deploy closes every station's socket in the same
 * millisecond, with no word of why, and they are not to come back in one too.
 */
export const CABLE_REOPEN_MS = 500

const CABLE_REOPEN_MAX_MS = 8000

/**
 * `connecting` is open and not yet confirmed, also between two sockets. `none`
 * is a server that did not take the subscription: an older one, which has no
 * stations. `refused` is a server that turned the page away as not signed in,
 * after which no socket is opened.
 */
export type LineStatus = 'off' | 'connecting' | 'on' | 'none' | 'refused'

/** What a station asks the server to pass on: to the station named, or to every station of the account, itself included. */
export interface Relay {
  to?: string
  body: Record<string, unknown>
}

/** A relayed message as it arrives: the server says which station and socket sent it, and when by its own clock, in milliseconds. */
export interface Stamped {
  from: string
  sock: string
  at: number
  body: Record<string, unknown>
}

/** What a wire is laid on: the cable here, or the line the tests keep in memory (`testing.ts`). */
export interface Line {
  readonly status: LineStatus
  /** The id of the socket the line is confirmed on, which the server stamps on what this station sends. Null while it is not on. */
  readonly sock: string | null
  /**
   * When the server was last heard on the line, by this page's clock; null
   * before it was. A page whose computer slept reads its socket as on until
   * it looks, and this is how long ago it really was. Left out by a line that
   * cannot say.
   */
  readonly lastHeardAt?: number | null
  /** Sent now when the line is on, and once it is confirmed again when it is between sockets. Dropped when it is off, refused or has no stations. */
  send(relay: Relay): void
  onMessage(listener: (message: Stamped) => void): () => void
  /** Calls `listener` after every change of `status`. */
  onChange(listener: () => void): () => void
}

/** The slice of `WebSocket` the cable uses. */
export interface CableSocket {
  addEventListener(type: string, listener: (event: { data?: unknown }) => void): void
  send(data: string): void
  close(): void
}

export interface CableOptions {
  /** Where the server's cable is, as `wss://…/cable`. */
  url: string
  /** This page's station id. */
  station: string
  /** Replaces `new WebSocket(url, CABLE_PROTOCOLS)` (tests, a socket held by the Mac app's shell). */
  openSocket?: (url: string) => CableSocket
}

/** What is an object and no list, as a record; null for anything else. */
export function record(value: unknown): Record<string, unknown> | null {
  return typeof value === 'object' && value !== null && !Array.isArray(value) ? (value as Record<string, unknown>) : null
}

function parse(data: unknown): Record<string, unknown> | null {
  if (typeof data !== 'string') return null
  try {
    return record(JSON.parse(data))
  } catch {
    return null
  }
}

function stamped(value: unknown): Stamped | null {
  const message = record(value)
  const body = record(message?.body)
  if (!message || !body) return null
  const { from, sock, at } = message
  return typeof from === 'string' && typeof sock === 'string' && typeof at === 'number' ? { from, sock, at, body } : null
}

/** One socket and what the page subscribed with on it. */
interface Open {
  socket: CableSocket
  sock: string
  identifier: string
}

/**
 * The page's subscription to its account's line. `open` starts it and it
 * keeps itself up until `close`, or until the server refuses the page.
 */
export class StationCable implements Line {
  private current: LineStatus = 'off'
  private live: Open | null = null
  /** What was sent between two sockets, for the next one that is confirmed. */
  private queue: Relay[] = []
  /** How many sockets in a row the server has not confirmed. */
  private unconfirmed = 0
  private reopen: ReturnType<typeof setTimeout> | null = null
  private stale: ReturnType<typeof setTimeout> | null = null
  private confirm: ReturnType<typeof setTimeout> | null = null
  private heardAt: number | null = null
  private readonly changeListeners = new Set<() => void>()
  private readonly messageListeners = new Set<(message: Stamped) => void>()
  private readonly url: string
  private readonly station: string
  private readonly openSocket: (url: string) => CableSocket

  constructor(options: CableOptions) {
    this.url = options.url
    this.station = options.station
    this.openSocket = options.openSocket ?? ((url) => new WebSocket(url, CABLE_PROTOCOLS))
  }

  get status(): LineStatus {
    return this.current
  }

  get sock(): string | null {
    return this.current === 'on' && this.live ? this.live.sock : null
  }

  get lastHeardAt(): number | null {
    return this.heardAt
  }

  onChange(listener: () => void): () => void {
    this.changeListeners.add(listener)
    return () => {
      this.changeListeners.delete(listener)
    }
  }

  onMessage(listener: (message: Stamped) => void): () => void {
    this.messageListeners.add(listener)
    return () => {
      this.messageListeners.delete(listener)
    }
  }

  open(): void {
    if (this.current !== 'off') return
    this.set('connecting')
    this.connect()
  }

  close(): void {
    this.letGo()
    this.queue = []
    this.unconfirmed = 0
    this.set('off')
  }

  send(relay: Relay): void {
    if (this.current === 'on' && this.live) this.say(this.live, relay)
    else if (this.current === 'connecting') this.queue.push(relay)
  }

  private connect(): void {
    // An id for this one socket, in the letters the channel takes.
    const sock = newStationId()
    const identifier = JSON.stringify({ channel: STATION_CHANNEL, station: this.station, sock })
    let socket: CableSocket
    try {
      socket = this.openSocket(this.url)
    } catch {
      // No WebSocket here, or an address it will not take: the same as one that closed at once.
      this.lost()
      return
    }
    const open: Open = { socket, sock, identifier }
    this.live = open
    this.heard()
    // A socket the cable has let go of still has its say: a late frame, its own close.
    const mine = () => this.live === open
    socket.addEventListener('message', (event) => {
      const frame = parse(event.data)
      if (mine() && frame) this.read(open, frame)
    })
    socket.addEventListener('close', () => {
      if (mine()) this.lost()
    })
  }

  private read(open: Open, frame: Record<string, unknown>): void {
    this.heardAt = Date.now()
    this.heard()
    switch (frame.type) {
      case 'welcome':
        open.socket.send(JSON.stringify({ command: 'subscribe', identifier: open.identifier }))
        this.confirm = setTimeout(() => {
          this.confirm = null
          this.unanswered()
        }, CABLE_CONFIRM_MS)
        return
      case 'confirm_subscription':
        if (frame.identifier === open.identifier) this.confirmed(open)
        return
      case 'reject_subscription':
        if (frame.identifier === open.identifier) this.unanswered()
        return
      case 'disconnect':
        if (frame.reconnect === false) {
          this.letGo()
          this.queue = []
          this.set('refused')
        } else {
          this.lost()
        }
        return
      case 'ping':
        return
      default: {
        const message = frame.identifier === open.identifier ? stamped(frame.message) : null
        if (message) for (const listener of [...this.messageListeners]) listener(message)
      }
    }
  }

  private confirmed(open: Open): void {
    if (this.confirm !== null) clearTimeout(this.confirm)
    this.confirm = null
    this.unconfirmed = 0
    this.set('on')
    const queued = this.queue
    this.queue = []
    for (const relay of queued) this.say(open, relay)
  }

  /** The server did not take the subscription. The socket stays, and nothing more is asked on it. */
  private unanswered(): void {
    if (this.confirm !== null) clearTimeout(this.confirm)
    this.confirm = null
    this.queue = []
    this.set('none')
  }

  /** Any frame shows the socket is alive; the server's ping comes every three seconds when nothing else does. */
  private heard(): void {
    if (this.stale !== null) clearTimeout(this.stale)
    this.stale = setTimeout(() => {
      this.stale = null
      this.lost()
    }, CABLE_STALE_MS)
  }

  /** The socket closed, was told to, or went silent: another is opened after a wait. */
  private lost(): void {
    this.letGo()
    this.set('connecting')
    const wait = Math.min(CABLE_REOPEN_MS * 2 ** this.unconfirmed, CABLE_REOPEN_MAX_MS) * (0.5 + Math.random())
    this.unconfirmed += 1
    this.reopen = setTimeout(() => {
      this.reopen = null
      this.connect()
    }, wait)
  }

  private letGo(): void {
    for (const timer of [this.reopen, this.stale, this.confirm]) if (timer !== null) clearTimeout(timer)
    this.reopen = this.stale = this.confirm = null
    const open = this.live
    this.live = null
    // Closing a socket that is already closed does nothing.
    open?.socket.close()
  }

  private say(open: Open, relay: Relay): void {
    const data = JSON.stringify({ action: 'relay', to: relay.to, body: relay.body })
    open.socket.send(JSON.stringify({ command: 'message', identifier: open.identifier, data }))
  }

  private set(next: LineStatus): void {
    if (next === this.current) return
    this.current = next
    for (const listener of [...this.changeListeners]) listener()
  }
}
