// A line between stations kept in memory, for the tests of everything built
// on a wire: the roster, publishing and following the piece, commands and
// status.
//
// It does what the server's channel does and no more. It stamps each message
// with the station and socket it came from and the time by the clock it was
// handed, gives a message sent to all to every station on the line, the
// sender too, and a message sent to one station to that station alone. It
// keeps nothing: a station whose line is cut does not get what it missed.
// Like the real line it promises nothing about order, and it can be told to
// be late, to let messages overtake each other and to lose them, the same
// way every time for the same seed.
//
// Deliveries are on timers, so a test with fake timers moves the line and the
// wires' own waits with one clock. `flush` delivers what is on its way now,
// for a test that has no need of time.

import { seededRandom } from '@kieranklaassen/live-mix'

import type { Line, LineStatus, Relay, Stamped } from './cable'
import { Wire } from './wire'

/** What the channel refuses to relay: a body over this many bytes as JSON. */
export const TEST_LINE_LIMIT_BYTES = 4 * 1024 * 1024

/** The longest a delivery picked for reordering is held back, in milliseconds: well inside a wire's wait for a gap. */
export const TEST_LINE_REORDER_MS = 60

export interface TestLineOptions {
  /** What reordering and dropping are drawn from. The same seed gives the same line. */
  seed?: number
  /** The server's clock, in milliseconds. `Date.now` unless given, which fake timers move. */
  now?: () => number
}

/** What the line does to each delivery, to each station apart. Shares are from 0 to 1. */
export interface LineFaults {
  /** How long every delivery takes, in milliseconds. */
  delayMs?: number
  /** The share of deliveries held back up to `TEST_LINE_REORDER_MS` more, so that later ones overtake them. */
  reorder?: number
  /** The share of deliveries lost. */
  drop?: number
}

/** One message the line took, and the station it was for when it was not for all. */
export interface Relayed {
  to?: string
  message: Stamped
}

export interface TestLine {
  /**
   * A station's end of the line, on at once. A station that joins again is a
   * page that reloaded: its earlier end goes off and hears nothing more.
   */
  join(station: string): Line
  /** A wire for a station, on an end of its own: `join` and `new Wire` in one. */
  wire(station: string, run: string): Wire
  /** Changes what the line does to deliveries from now on; what is not named stays as it was. */
  set(faults: LineFaults): void
  /**
   * The station's socket drops. Its end is `connecting`: it hears nothing,
   * what was on its way to it is lost, and what it sends waits. The server
   * says nothing by itself; `gone` is what it says when it notices.
   */
  cut(station: string): void
  /** The station is back on a new socket, and what it sent meanwhile goes out. */
  restore(station: string): void
  /**
   * The station's computer sleeps: nothing reaches its page from here on, the
   * server's ping neither, and its end still reads `on`, since nothing on the
   * page runs to see otherwise. `cut` is the page finding its socket dead.
   */
  asleep(station: string): void
  /** The server's `gone` for a station's socket: the one named, or the last one the station was on. */
  gone(station: string, sock?: string): void
  /** Delivers everything on its way, and whatever is sent in answer, in the order it was due. Moves no clock. */
  flush(): void
  /** Every message the line has taken, in the order it took them. */
  readonly relayed: readonly Relayed[]
}

class End implements Line {
  status: LineStatus = 'on'
  /** What was sent while the line was cut. */
  waiting: Relay[] = []
  readonly messageListeners = new Set<(message: Stamped) => void>()
  private readonly changeListeners = new Set<() => void>()
  /** When the server stopped being heard on it; null while it is heard, as a socket that is on hears the ping. */
  private quietSince: number | null = null

  constructor(
    readonly station: string,
    /** The socket it is on, or was last on. */
    public socket: string,
    private readonly relay: (end: End, relay: Relay) => void,
    private readonly now: () => number,
  ) {}

  get sock(): string | null {
    return this.status === 'on' ? this.socket : null
  }

  get lastHeardAt(): number {
    return this.quietSince ?? this.now()
  }

  /** Whether anything reaches the page: not while its computer sleeps. */
  get hears(): boolean {
    return this.status === 'on' && this.quietSince === null
  }

  sleep(): void {
    this.quietSince ??= this.now()
  }

  send(relay: Relay): void {
    if (this.status === 'on') this.relay(this, relay)
    else if (this.status === 'connecting') this.waiting.push(relay)
  }

  onMessage(listener: (message: Stamped) => void): () => void {
    this.messageListeners.add(listener)
    return () => {
      this.messageListeners.delete(listener)
    }
  }

  onChange(listener: () => void): () => void {
    this.changeListeners.add(listener)
    return () => {
      this.changeListeners.delete(listener)
    }
  }

  set(status: LineStatus): void {
    if (status === this.status) return
    // Heard until the moment it dropped, and again from the moment it is back.
    if (status === 'on') this.quietSince = null
    else this.quietSince ??= this.now()
    this.status = status
    for (const listener of [...this.changeListeners]) listener()
  }
}

/** One message on its way to one station. */
interface Delivery {
  due: number
  /** The order it was put on the line in, which decides between two due at once. */
  order: number
  timer: ReturnType<typeof setTimeout>
  arrive: () => void
}

export function createTestLine(options: TestLineOptions = {}): TestLine {
  const now = options.now ?? (() => Date.now())
  const random = seededRandom(options.seed ?? 1, 'line')
  const ends = new Map<string, End>()
  const relayed: Relayed[] = []
  let faults: Required<LineFaults> = { delayMs: 0, reorder: 0, drop: 0 }
  let onTheWay: Delivery[] = []
  let sockets = 0
  let deliveries = 0

  const newSocket = () => `sock-${(sockets += 1)}`

  const arrived = (delivery: Delivery) => {
    onTheWay = onTheWay.filter((other) => other !== delivery)
    delivery.arrive()
  }

  /** Puts one message on its way to the stations it is for, each as a copy of its own, as text off a socket is. */
  const pass = (text: string, to: string | undefined) => {
    const copy = () => JSON.parse(text) as Stamped
    relayed.push(to === undefined ? { message: copy() } : { to, message: copy() })
    for (const end of to === undefined ? [...ends.values()] : [ends.get(to)]) {
      if (!end || end.status !== 'on') continue
      if (faults.drop > 0 && random() < faults.drop) continue
      const held = faults.reorder > 0 && random() < faults.reorder ? 1 + Math.floor(random() * TEST_LINE_REORDER_MS) : 0
      const wait = faults.delayMs + held
      // The socket it was relayed to: a station that has dropped since is not handed it on its next one.
      const socket = end.socket
      const delivery: Delivery = {
        due: now() + wait,
        order: (deliveries += 1),
        timer: setTimeout(() => arrived(delivery), wait),
        arrive() {
          if (!end.hears || end.socket !== socket) return
          const message = copy()
          for (const listener of [...end.messageListeners]) listener(message)
        },
      }
      onTheWay.push(delivery)
    }
  }

  const relay = (end: End, { to, body }: Relay) => {
    const text = JSON.stringify(body)
    if (new TextEncoder().encode(text).length > TEST_LINE_LIMIT_BYTES) return
    pass(`{"from":${JSON.stringify(end.station)},"sock":${JSON.stringify(end.socket)},"at":${now()},"body":${text}}`, to)
  }

  const join = (station: string): End => {
    ends.get(station)?.set('off')
    const end = new End(station, newSocket(), relay, now)
    ends.set(station, end)
    return end
  }

  const joined = (station: string): End => {
    const end = ends.get(station)
    if (!end) throw new Error(`No station "${station}" is on the line.`)
    return end
  }

  return {
    relayed,
    join,
    wire: (station, run) => new Wire({ line: join(station), run }),
    set(next) {
      faults = { ...faults, ...next }
    },
    cut(station) {
      joined(station).set('connecting')
    },
    restore(station) {
      const end = joined(station)
      if (end.status !== 'connecting') return
      end.socket = newSocket()
      end.set('on')
      const waiting = end.waiting
      end.waiting = []
      for (const sent of waiting) relay(end, sent)
    },
    asleep(station) {
      joined(station).sleep()
    },
    gone(station, sock) {
      pass(JSON.stringify({ from: station, sock: sock ?? joined(station).socket, at: now(), body: { kind: 'gone' } }), undefined)
    },
    flush() {
      while (onTheWay.length > 0) {
        const [next] = [...onTheWay].sort((a, b) => a.due - b.due || a.order - b.order)
        clearTimeout(next.timer)
        arrived(next)
      }
    },
  }
}
