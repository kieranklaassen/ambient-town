// What the stations say to each other, and the order it is heard in.
//
// The server passes every message on and promises nothing about order: two
// messages from one station can overtake each other on the way in and again
// on the way out, and what was relayed while a socket was down is never sent
// again. So a station numbers the messages whose order matters, and each
// station that hears them puts them back in order, waits a moment for one
// that is late, and says so when it does not come. What to do about a missing
// message is for whoever listens: ask for the piece again, refuse an edit.
//
// A page counts from one each time it loads, under a `run` id of its own, so
// a station that reloads under the same station id is not read with the
// counters of the page before it. It keeps one count for what it sends to all
// and one for each station it sends to alone, since no station sees what
// another was sent alone and would wait for it for ever.
//
// A station that comes to the line later hears a sender in mid-count. It
// waits the same moment for the numbers just before the first it heard, then
// takes the count up from the lowest it has, and reports nothing: what came
// before was not sent while it listened.
//
// A wire does not join small messages or split big ones. A snapshot of the
// piece is one message, made small with `pack`.

import type { Line, Stamped } from './cable'

/** How long a wire waits for a message that others have overtaken before it goes on without it. */
export const WIRE_GAP_MS = 400

/**
 * Every kind of message: the roster's, then the piece's, the commands', the
 * status and the looks. What two builds can say to each other is part of
 * what `compat.ts` fingerprints: a kind added, renamed or taken away here is
 * a reason to raise that number.
 */
export const MESSAGE_KINDS = [
  'hello',
  'here',
  'claim',
  'yield',
  'gone',
  'beat',
  'back',
  'snap',
  'entry',
  'need',
  'op',
  'no',
  'call',
  'ack',
  'answer',
  'held',
  'retract',
  'status',
  'look',
] as const

/** The kinds a wire numbers and delivers in order. */
export const ORDERED_KINDS = ['snap', 'entry', 'op', 'call', 'held', 'retract', 'status'] as const

export type OrderedKind = (typeof ORDERED_KINDS)[number]

/** What a wire adds to a message of an ordered kind. */
export interface Numbered {
  /** The sender's page load. */
  run: string
  /**
   * The sender's count within its run, from one. What goes to all stations is
   * counted in one row and what goes to one station in a row per station,
   * since no station sees what was sent to another alone.
   */
  n: number
  /** The station it was sent to alone. Absent on what was sent to all. */
  to?: string
}

/**
 * A value made small for the line: its JSON, gzipped and in base64 where the
 * browser can compress, and as it is where it cannot.
 */
export interface Packed {
  as: 'gzip' | 'json'
  data: string
}

/** Who did something on a remote: the person at it, or an agent there. */
export type PressedBy = 'person' | 'agent'

/** What a station says of itself, in `hello` and in the `here` that answers one. */
export interface StationFacts {
  station: string
  run: string
  /** The id the browser keeps for itself across pages. */
  browser: string
  name: string
  /** What kind of station it is (the roster, `roster.ts`, says which there are). Not `kind`, which is the message's. */
  stationKind: string
  /** `STATION_COMPAT` of its build. */
  compat: number
  build: string
  /**
   * How many times it has said something of itself to all, within its run:
   * a `hello`, a `claim` or a `yield`. Each of those carries the count it was
   * given, and a `here` the count of the last, so a station that hears two of
   * them out of order keeps what the later one said.
   */
  rev: number
  plays: boolean
  /**
   * The server's time of the claim it holds. Null when it holds none, and
   * when it plays and has not heard that time yet: a `hello` then takes the
   * server's stamp on itself, as a `claim` does.
   */
  claimedAt: number | null
  engineReady: boolean
  /** The packs it can play, by id. */
  packs: string[]
  /** Whether it can play the Library. */
  library: boolean
}

/** A station that opened, or came back, to all. */
export interface Hello extends StationFacts {
  kind: 'hello'
}

/** Any station's answer to a `hello`, to the one that said it. */
export interface Here extends StationFacts {
  kind: 'here'
}

/** A station that plays, to all. */
export interface Claim {
  kind: 'claim'
  /** Its run, and its count of what it has said of itself, as in `hello`. */
  run: string
  rev: number
  /** The claim time it kept from before, or null to take the server's stamp on this message. */
  claimedAt: number | null
}

/** A station entering control mode, to all: it gives its claim up. */
export interface Yield {
  kind: 'yield'
  /** Its run, and its count of what it has said of itself, as in `hello`. */
  run: string
  rev: number
}

/** The server, to all: the socket this message is stamped with closed. The station and the socket are the stamp's `from` and `sock`. */
export interface Gone {
  kind: 'gone'
}

/** A remote to its main station, every few seconds. */
export interface Beat {
  kind: 'beat'
  /** The remote's clock, in milliseconds. */
  clock: number
  /** The epoch and sequence of the piece it holds; null and 0 when it holds none. */
  epoch: string | null
  seq: number
}

/** The main station's answer to a beat. */
export interface Back {
  kind: 'back'
  /** The remote's clock as its beat gave it, and the main station's own. */
  clock: number
  mainClock: number
  epoch: string
  seq: number
  /** Of the serialized piece at `seq` (`digest.ts`). */
  digest: string
}

/** The piece whole, from the main station to one remote or to all. */
export interface Snap extends Numbered {
  kind: 'snap'
  epoch: string
  seq: number
  /** The serialized piece, through `pack`. */
  piece: Packed
  /** Every part of the status, as in `status`: its `rev` and its `parts`. */
  status: Record<string, unknown>
}

/** One change to the piece, from the main station to all. */
export interface Entry extends Numbered {
  kind: 'entry'
  epoch: string
  seq: number
  /**
   * The sequence the piece is at before this entry. It is not always `seq`
   * less one: what the main station keeps to itself (a plug-in's state) has a
   * number too. An entry applies to a piece held at `after` and to no other.
   */
  after: number
  /** The operation, as the arrangement applies it. The publisher and follower say what it is. */
  op: unknown
  /** What kind of entry it is in the history. Not `kind`, which is the message's. */
  entryKind: string
  label: string | null
  /** The remote's operation this entry is the answer to, by its station, its run and the `n` it sent it under. */
  echo: { station: string; run: string; n: number } | null
}

/**
 * A remote to its main station: what it holds, when it knows it has missed
 * something or does not know which of its edits arrived. The answer is what
 * it has not got, and then a `no` for the last of its run's operations dealt
 * with (0 for none).
 */
export interface Need {
  kind: 'need'
  /** The run it asks under: the `no` that ends the answer names it. */
  run: string
  epoch: string | null
  seq: number
}

/** An edit made on a remote, to its main station. Its `n` is the name `no`, `retract` and an entry's `echo` know it by. */
export interface Op extends Numbered {
  kind: 'op'
  epoch: string
  /** The sequence the remote held when it made the edit. */
  base: number
  /** The operation, as in `entry`. */
  op: unknown
  /** Whether it is a step of the history. */
  history: boolean
  /** The gesture it is part of. The follower says what names one. */
  gesture: string | null
  label: string | null
  /**
   * What the edit did to the beats of the piece: the entries it set and the
   * ones it took out, or null when it left them alone. The main station
   * merges these into its own when the edit was made on an older piece.
   */
  beats: { set: Record<string, unknown>; removed: string[] } | null
  /** Whether a person or an agent made it, as in `call`. */
  by: PressedBy
}

/**
 * Why the main station says `no`. `settled` ends the answer to a `need` and
 * refuses nothing. `epoch`: the edit was made on another piece. `shape`: it is
 * no operation. `gone`: nothing of it was left to apply. `fit`: the piece
 * could not take it.
 */
export type NoWhy = 'settled' | 'epoch' | 'shape' | 'gone' | 'fit'

/**
 * The main station to one remote: an operation it did not apply. It deals
 * with a remote's operations in the order they were sent, so this also says
 * that nothing sent before `n` is still on its way: what has not come back as
 * an entry by `seq` did not land. The answer to a `need` ends with one for
 * the last operation dealt with, so a remote can tell which of its edits to
 * send again after its line was down.
 */
export interface No {
  kind: 'no'
  /** The run of the remote the `op` was sent under, and its `n`. */
  run: string
  n: number
  /** The epoch and the sequence the piece was at when this was said. */
  epoch: string
  seq: number
  /** One of `NoWhy` from this build. Another build may say another word: whoever reads it takes it as any text. */
  why: NoWhy | (string & {})
}

/** Something pressed on a remote, for the main station to do. */
export interface Call extends Numbered {
  kind: 'call'
  id: string
  tool: string
  /** The tool's arguments, which the tool checks. */
  args: unknown
  /**
   * When it was pressed, in the main station's clock. Null from a remote that
   * has not measured that clock yet: the main station then cannot tell how
   * old the press is, and does not judge it.
   */
  pressedAt: number | null
  by: PressedBy
}

/** The main station to one remote: it has taken the call, or heard the `held`, with this id. */
export interface Ack {
  kind: 'ack'
  id: string
}

/** The main station to one remote: how the call or the `retract` with this id came out. */
export interface Answer {
  kind: 'answer'
  id: string
  /** What `runTool` answered. `commands.ts` says what that is. */
  outcome: unknown
  /** The undo steps the call left in the main station's history, by their numbers there. Left out when it left none. */
  steps?: number[]
}

/**
 * A remote to its main station: what it still holds down there. Sent when its
 * line is confirmed again, and whenever a letting go may not have arrived,
 * until an `ack` with its id comes back. `commands.ts` says what each is.
 */
export interface Held extends Numbered {
  kind: 'held'
  id: string
  /** The notes, by MIDI number. */
  notes: number[]
  /** Whether a sound or a patch it asked to hear is still its to stop. */
  audition: boolean
  /** What it rides by holding on, each by its name. */
  rides: string[]
}

/** A remote to its main station: take back the operation it sent under this number. Answered with an `answer` under `id`. */
export interface Retract extends Numbered {
  kind: 'retract'
  id: string
  /** The `n` of its own `op`. */
  op: number
}

/** The main station to all: one or more named parts of its status, each whole. `status.ts` says which there are. */
export interface Status extends Numbered {
  kind: 'status'
  /**
   * Its count of what it has said of its status, within its run. A piece sent
   * whole carries one too, and of two that say the same part the higher count
   * holds: the line may hand them over in either order.
   */
  rev: number
  parts: Record<string, unknown>
}

/** The main station to all, or to one remote that has not been told: what one sound of the piece looks like. `looks.ts` says how it is made and read. */
export interface Look {
  kind: 'look'
  /** The epoch of the piece it was said for, as in `snap`. */
  epoch: string
  /** The sound's id: its source's in the piece. */
  id: string
  /** What kind of sound it is; empty when that was never worked out. Not `kind`, which is the message's. */
  soundKind: string
  seconds: number
  /** The waveform: every bucket's lowest and then every bucket's highest, a byte each, in base64. Empty for none. */
  buckets: string
}

export type Message =
  | Hello
  | Here
  | Claim
  | Yield
  | Gone
  | Beat
  | Back
  | Snap
  | Entry
  | Need
  | Op
  | No
  | Call
  | Ack
  | Answer
  | Held
  | Retract
  | Status
  | Look

/** A message before the wire has numbered it: what `send` takes. */
export type Unnumbered<M extends Message = Message> = M extends Numbered ? Omit<M, keyof Numbered> : M

/** What `send` hands back for what it was given: the message as it went on the line. */
export type Sent<U extends Unnumbered> = U extends { kind: OrderedKind } ? U & Numbered : U

/** A message as a wire delivers it, with the server's stamp: who sent it, on which socket, and when by the server's clock. */
export interface Arrival<M extends Message = Message> {
  from: string
  sock: string
  at: number
  body: M
}

/** Messages a sender numbered that did not come in time. The wire has gone on without them. */
export interface Gap {
  /** The sender, and its run. */
  station: string
  run: string
  /** Whether they were sent to this station alone, or to all. */
  direct: boolean
  /** The first number missing, and the number delivered next: everything from `n` up to `next` is missing. */
  n: number
  next: number
}

export interface WireOptions {
  /** The cable, or the line the tests keep in memory. */
  line: Line
  /** This page load's id, made new each time the page loads. */
  run: string
  /**
   * Whether the station named carries another compatibility number
   * (`compat.ts`). Of such a station only what it says of itself is heard:
   * the rest was written for a build that reads it otherwise.
   */
  apart?: (station: string) => boolean
}

const KINDS: ReadonlySet<string> = new Set(MESSAGE_KINDS)
const ORDERED: ReadonlySet<string> = new Set(ORDERED_KINDS)
/** What a station says of itself, and what the server says of its socket: heard from every station, whatever number it carries. */
const OF_ITSELF: ReadonlySet<string> = new Set(['hello', 'here', 'claim', 'yield', 'gone'])

/** Bytes as base64. `btoa` takes text with one character per byte. */
export function toBase64(bytes: Uint8Array): string {
  let binary = ''
  // In pieces: a whole piece, or a long waveform, is more arguments than one call takes.
  for (let at = 0; at < bytes.length; at += 0x8000) binary += String.fromCharCode(...bytes.subarray(at, at + 0x8000))
  return btoa(binary)
}

/** The bytes `toBase64` was given. Throws for what is not base64. */
export function fromBase64(text: string): Uint8Array<ArrayBuffer> {
  const binary = atob(text)
  const bytes = new Uint8Array(binary.length)
  for (let at = 0; at < binary.length; at += 1) bytes[at] = binary.charCodeAt(at)
  return bytes
}

async function through(bytes: Uint8Array<ArrayBuffer>, stream: CompressionStream | DecompressionStream): Promise<Uint8Array<ArrayBuffer>> {
  return new Uint8Array(await new Response(new Blob([bytes]).stream().pipeThrough(stream)).arrayBuffer())
}

/** Makes a value small for the line. A piece is mostly repeated words, and goes to a fraction of its size. */
export async function pack(value: unknown): Promise<Packed> {
  const json = JSON.stringify(value)
  if (typeof CompressionStream === 'undefined') return { as: 'json', data: json }
  return { as: 'gzip', data: toBase64(await through(new TextEncoder().encode(json), new CompressionStream('gzip'))) }
}

/**
 * The value `pack` was given. Rejects when what it is handed is not what
 * `pack` made, and in a browser that cannot decompress what another could
 * compress.
 */
export async function unpack(packed: Packed): Promise<unknown> {
  if (packed.as === 'json') return JSON.parse(packed.data)
  return JSON.parse(new TextDecoder().decode(await through(fromBase64(packed.data), new DecompressionStream('gzip'))))
}

/** One row of a sender's numbered messages, on their way through. */
interface Row {
  /** The number delivered next. */
  next: number
  /** Whether any of the row has been delivered. Until one has, this station may have come to the line in mid-count. */
  begun: boolean
  /** What came ahead of its turn, by number. */
  held: Map<number, Arrival>
  /** Runs while something is held, for the one it is held behind. */
  timer: ReturnType<typeof setTimeout> | null
}

/** What a wire keeps of one other station: its run, and that run's rows. */
interface Sender {
  run: string
  /** The server's time on the first message heard of this run. */
  since: number
  /** What it sent to all, and what it sent to this station alone. */
  rows: { all?: Row; direct?: Row }
}

/**
 * One station's end of the talk between stations. It numbers what this
 * station sends and puts what the others send back in order.
 */
export class Wire {
  readonly line: Line
  private readonly run: string
  private readonly apart: (station: string) => boolean
  /** The last number given out, by the station sent to; what goes to all is under the empty name. */
  private readonly counts = new Map<string, number>()
  private readonly senders = new Map<string, Sender>()
  private closed = false
  private readonly messageListeners = new Set<(arrival: Arrival) => void>()
  private readonly gapListeners = new Set<(gap: Gap) => void>()
  private readonly stop: () => void

  constructor(options: WireOptions) {
    this.line = options.line
    this.run = options.run
    this.apart = options.apart ?? (() => false)
    this.stop = this.line.onMessage((message) => this.read(message))
  }

  /**
   * Sends a message to the station named, or to all. One of an ordered kind
   * is numbered first, and comes back as it went.
   */
  send<U extends Unnumbered>(message: U, to?: string): Sent<U> {
    let body: Record<string, unknown> = { ...message }
    if (ORDERED.has(message.kind)) {
      const n = (this.counts.get(to ?? '') ?? 0) + 1
      this.counts.set(to ?? '', n)
      body = { ...body, run: this.run, n }
      if (to !== undefined) body.to = to
    }
    this.line.send(to === undefined ? { body } : { to, body })
    return body as Sent<U>
  }

  /**
   * Sends a numbered message once more, as it is, to where it went. A station
   * that has it already drops it, so this is safe after a line that was down.
   */
  again(message: Message & Numbered): void {
    const body = { ...message } as Record<string, unknown>
    this.line.send(message.to === undefined ? { body } : { to: message.to, body })
  }

  onMessage(listener: (arrival: Arrival) => void): () => void {
    this.messageListeners.add(listener)
    return () => {
      this.messageListeners.delete(listener)
    }
  }

  /**
   * The last number of what `station` sent this station alone under `run`
   * that the wire is done with: handed on, or no longer waited for. One sent
   * again under a number up to this is dropped. 0 when it is done with none.
   */
  passed(station: string, run: string): number {
    const sender = this.senders.get(station)
    const row = sender?.run === run ? sender.rows.direct : undefined
    return row ? row.next - 1 : 0
  }

  /** Calls `listener` once for each run of numbers that did not come within `WIRE_GAP_MS`. */
  onGap(listener: (gap: Gap) => void): () => void {
    this.gapListeners.add(listener)
    return () => {
      this.gapListeners.delete(listener)
    }
  }

  /** Lets go of the line. Nothing is delivered after this. */
  close(): void {
    this.closed = true
    this.stop()
    for (const sender of this.senders.values()) this.forget(sender)
    this.senders.clear()
  }

  private read(message: Stamped): void {
    const { kind, run, n, to } = message.body
    // A kind this build does not know is a newer build's, and not for it.
    if (typeof kind !== 'string' || !KINDS.has(kind)) return
    if (!OF_ITSELF.has(kind) && this.apart(message.from)) return
    const arrival = message as unknown as Arrival
    const ordered = ORDERED.has(kind)
    if (ordered && !(typeof run === 'string' && typeof n === 'number' && Number.isInteger(n) && n >= 1)) return
    // The ordered kinds say which run they are of, and so do `hello` and `here`.
    if (typeof run === 'string' && (ordered || kind === 'hello' || kind === 'here')) {
      if (!this.follow(message.from, run, message.at)) return
    }
    if (!ordered) {
      this.deliver(arrival)
      return
    }
    const sender = this.senders.get(message.from)!
    const direct = to !== undefined
    const row = (sender.rows[direct ? 'direct' : 'all'] ??= { next: 1, begun: false, held: new Map(), timer: null })
    // One that came before, or that the wire has stopped waiting for.
    if ((n as number) < row.next || row.held.has(n as number)) return
    row.held.set(n as number, arrival)
    this.drain(message.from, sender, direct, row)
  }

  /**
   * Whether a message of this run is to be heard. A station heard under a new
   * run has reloaded: what was kept of its last run is dropped. A straggler
   * of the run before, stamped earlier than the new one was first heard, is
   * not heard.
   */
  private follow(station: string, run: string, at: number): boolean {
    const sender = this.senders.get(station)
    if (sender?.run === run) return true
    if (sender) {
      if (at < sender.since) return false
      this.forget(sender)
    }
    this.senders.set(station, { run, since: at, rows: {} })
    return true
  }

  private forget(sender: Sender): void {
    for (const row of [sender.rows.all, sender.rows.direct]) {
      if (row && row.timer !== null) clearTimeout(row.timer)
    }
    sender.rows = {}
  }

  /** Delivers what is next in the row for as long as it is there, and waits for what is not. */
  private drain(station: string, sender: Sender, direct: boolean, row: Row): void {
    const before = row.next
    for (let arrival = row.held.get(row.next); arrival && !this.closed; arrival = row.held.get(row.next)) {
      row.held.delete(row.next)
      row.next += 1
      row.begun = true
      this.deliver(arrival)
    }
    // A listener may have closed the wire, or the sender may have been heard under a new run.
    if (this.closed || sender.rows[direct ? 'direct' : 'all'] !== row) return
    if (row.held.size > 0 && row.timer !== null && row.next === before) return
    if (row.timer !== null) clearTimeout(row.timer)
    row.timer = null
    if (row.held.size === 0) return
    row.timer = setTimeout(() => {
      row.timer = null
      const lowest = Math.min(...row.held.keys())
      // Of a row not yet begun nothing is known to be missing: the ones before were sent before this station listened.
      if (row.begun) {
        const gap: Gap = { station, run: sender.run, direct, n: row.next, next: lowest }
        for (const listener of [...this.gapListeners]) listener(gap)
      }
      row.next = lowest
      this.drain(station, sender, direct, row)
    }, WIRE_GAP_MS)
  }

  private deliver(arrival: Arrival): void {
    for (const listener of [...this.messageListeners]) listener(arrival)
  }
}
