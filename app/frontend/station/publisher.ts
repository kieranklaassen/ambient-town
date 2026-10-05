// The main station's side of the piece: what its arrangement holds goes out
// to the remotes that follow it, and what they do to the piece comes in.
//
// The main station orders every change. Each one its document makes (an edit
// here, an undo, a redo, what the app writes for itself, a remote's edit
// applied) is a numbered entry of the document's log, and goes out as an
// `entry` under that number. A remote that holds the piece at one number and
// takes the entries after it in order holds the same piece. Another piece put
// in its place (a session opened, a new one) starts the numbers again, so the
// numbers go with an epoch: this page load and its count of pieces. A piece
// put in place goes out whole.
//
// What a plug-in holds besides its knobs stays here (`digest.ts`): those
// entries are not sent, and each entry says which one it follows, so a remote
// can tell a number it was never to get from one it missed.
//
// The line promises a remote nothing it did not hear, so a remote asks: with
// the epoch and the number it holds it is sent the entries since from the
// log, and the piece whole when that is too many or the epoch is another.
// The answer ends with the last of that remote's edits dealt with, so that it
// can send the ones after it again.
//
// A remote's edit is applied as that station's (`Arrangement.applyFrom`) and
// its entry says whose edit it answers. One the piece cannot take is refused,
// and nothing changes.
//
// With no remote following, nothing is sent at all: a station on its own
// would otherwise put every move of a fader on the relay for nobody.

import { isOperation, type LogEntry, type Operation } from '@kieranklaassen/live-mix'

import { stationAuthorId, type Arrangement, type BeatsDelta, type StationEditResult } from '@/pages/live/arrangement'
import { withoutPluginStates } from '@/pages/live/arrangement-storage'
import { pieceDigest, pieceForLine } from './digest'
import { pack, type Arrival, type Back, type Entry, type Need, type NoWhy, type Op, type Unnumbered, type Wire } from './wire'

/** A remote this many entries behind, or more, is sent the piece whole. */
const CATCH_UP_LIMIT = 500

/**
 * A remote not heard for this long is taken as gone. One that follows beats
 * every few seconds, so this is a remote whose socket closed with no word
 * from the server, as every socket does when the server is put down.
 */
const REMOTE_QUIET_MS = 30_000

/** The epochs started on this page so far, by every publisher it has had: no two are alike within a run. */
let epochs = 0

export interface PublisherOptions {
  wire: Wire
  /** The arrangement that plays. */
  arrangement: Arrangement
  /** This station's id, and this page load's. */
  station: string
  run: string
  /** Every part of the status as it stands, for a remote that is sent the piece whole (`status.ts`). */
  status?: () => Record<string, unknown>
}

/** Where the piece stands: what the answer to a beat says of it. */
export type Standing = Pick<Back, 'epoch' | 'seq' | 'digest'>

/** A remote that follows: the socket it was last heard on, and when. */
interface Listener {
  sock: string
  at: number
}

/** The edits of one remote that have been dealt with: the run they were sent under, and the last of them. */
interface Dealt {
  run: string
  last: number
}

type Echo = NonNullable<Entry['echo']>

/** True for an entry that goes to the remotes: every one but what a plug-in holds. */
function shared(entry: LogEntry): boolean {
  return entry.op.type !== 'device.setState'
}

/** What an edit did to the beats, read off the line: nothing that is not of that shape. */
function beatsOf(value: unknown): BeatsDelta | null {
  if (typeof value !== 'object' || value === null) return null
  const { set, removed } = value as { set?: unknown; removed?: unknown }
  if (typeof set !== 'object' || set === null || Array.isArray(set) || !Array.isArray(removed)) return null
  return { set: set as BeatsDelta['set'], removed: removed.filter((id): id is string => typeof id === 'string') }
}

export class Publisher {
  private readonly wire: Wire
  private readonly arrangement: Arrangement
  private readonly station: string
  private readonly run: string
  private readonly status: () => Record<string, unknown>
  private current = ''
  /** The last entry of the log looked at, and the last of those that was one for the remotes. */
  private seen = 0
  private published = 0
  /** Whose edit an entry answers, by the entry's number. */
  private readonly echoes = new Map<number, Echo>()
  private readonly listeners = new Map<string, Listener>()
  private readonly dealt = new Map<string, Dealt>()
  /** The pieces being packed, by the station each is for (the empty name is all), each under its epoch. */
  private readonly packing = new Map<string, string>()
  /** True while a remote's edit is going in: its entries go out once it is known which of them answers the edit. */
  private holding = false
  private digest: Standing | null = null
  private closed = false
  private readonly stops: (() => void)[]

  constructor(options: PublisherOptions) {
    this.wire = options.wire
    this.arrangement = options.arrangement
    this.station = options.station
    this.run = options.run
    this.status = options.status ?? (() => ({}))
    this.begin()
    this.stops = [
      this.arrangement.document.onChange((change) => {
        if (change.kind === 'load') {
          this.begin()
          if (this.followed()) this.send()
        } else if (!this.holding) {
          this.publish()
        }
      }),
      this.wire.onMessage((arrival) => this.read(arrival)),
    ]
  }

  /** The epoch the piece is in: this page load and its count of pieces. Nothing to read anything out of. */
  get epoch(): string {
    return this.current
  }

  /**
   * Where the piece stands, for the answer to a remote's beat. The digest is
   * worked out again only when the piece has moved since it was last asked for.
   */
  stands(): Standing {
    const { current: epoch, published: seq } = this
    if (!this.digest || this.digest.epoch !== epoch || this.digest.seq !== seq) {
      this.digest = { epoch, seq, digest: pieceDigest(this.arrangement.score) }
    }
    return { ...this.digest }
  }

  /**
   * Takes back the edit a remote sent under `n` in its `run`, as if it had
   * not been made: the step goes and leaves nothing to redo. Only while that
   * edit is still the last step of the history. False, with nothing changed,
   * when anything was done since, here or on another station, and when the
   * edit never landed.
   */
  retract(station: string, run: string, n: number): boolean {
    const top = this.arrangement.document.history.peekUndo()
    if (this.closed || !top || top.author.id !== stationAuthorId(station)) return false
    // A step holds every edit of its gesture: the one named is any of them.
    let named = false
    for (let seq = top.seq; seq <= top.lastSeq && !named; seq += 1) {
      const echo = this.echoes.get(seq)
      named = echo?.station === station && echo.run === run && echo.n === n
    }
    return named && this.arrangement.undoSince(this.arrangement.undoSteps.slice(0, -1))
  }

  /** Lets go of the arrangement and the wire. Nothing is published after this. */
  close(): void {
    this.closed = true
    for (const stop of this.stops) stop()
  }

  private get log() {
    return this.arrangement.document.log
  }

  /** A piece is in place: a new epoch, counted from where its log stands. */
  private begin(): void {
    epochs += 1
    this.current = `${this.run}:${epochs}`
    this.seen = this.published = this.log.lastSeq
    this.echoes.clear()
    this.digest = null
  }

  /** Whether any remote follows: one heard not long ago whose socket has not been said to be closed. */
  private followed(): boolean {
    const now = Date.now()
    for (const [station, listener] of this.listeners) {
      if (now - listener.at <= REMOTE_QUIET_MS) return true
      this.listeners.delete(station)
    }
    return false
  }

  private entryOf(entry: LogEntry, after: number): Unnumbered<Entry> {
    return {
      kind: 'entry',
      epoch: this.current,
      seq: entry.seq,
      after,
      // A chain made again on another strip (a merge, a split) declares its devices with what their plug-ins
      // hold: megabytes at times, which the line drops and no remote uses. The piece that goes whole leaves it out too.
      op: withoutPluginStates(entry.op) as Operation,
      entryKind: entry.kind,
      label: entry.label ?? null,
      echo: this.echoes.get(entry.seq) ?? null,
    }
  }

  /**
   * Sends what the log has taken since it was last looked at, in the log's
   * order. Read off the log and not off the change that was heard: a change
   * made in answer to another is heard before it.
   */
  private publish(): void {
    const followed = this.followed()
    for (const entry of this.log.since(this.seen)) {
      this.seen = entry.seq
      if (!shared(entry)) continue
      const after = this.published
      this.published = entry.seq
      if (followed) this.wire.send(this.entryOf(entry, after))
    }
  }

  /** Sends the piece whole as it stands now, to one station or to all. */
  private send(to?: string): void {
    const epoch = this.current
    // One on its way to all reaches this station too.
    if (this.packing.get(to ?? '') === epoch || this.packing.get('') === epoch) return
    this.packing.set(to ?? '', epoch)
    const seq = this.published
    const done = () => {
      if (this.packing.get(to ?? '') === epoch) this.packing.delete(to ?? '')
    }
    pack(pieceForLine(this.arrangement.score)).then(
      (piece) => {
        done()
        // Another piece has been put in its place meanwhile, and has gone out itself.
        if (this.closed || epoch !== this.current) return
        this.wire.send({ kind: 'snap', epoch, seq, piece, status: this.status() }, to)
      },
      // Not packed, not sent: a remote that has no piece asks again.
      done,
    )
  }

  private read({ from, sock, body }: Arrival): void {
    // What this station sent to all comes back to it too.
    if (this.closed || from === this.station) return
    switch (body.kind) {
      case 'need':
        this.hear(from, sock)
        this.answer(from, body)
        return
      case 'beat':
        this.hear(from, sock)
        // It holds a piece from before this one, or none: this page was loaded again, or its piece was lost on the way.
        if (body.epoch !== this.current) this.send(from)
        return
      case 'op':
        if (body.to !== this.station) return
        this.hear(from, sock)
        this.take(from, body)
        return
      case 'gone':
        // A station back on another socket before the server noticed the first one close is still there.
        if (this.listeners.get(from)?.sock === sock) this.listeners.delete(from)
        return
      default:
    }
  }

  private hear(station: string, sock: string): void {
    this.listeners.set(station, { sock, at: Date.now() })
  }

  /** A remote says what it holds: it is sent what it has not got. */
  private answer(from: string, need: Need): void {
    const { epoch, seq } = need
    const held = epoch === this.current && Number.isInteger(seq) && seq >= 0 && seq <= this.published
    if (held && this.log.lastSeq - seq < CATCH_UP_LIMIT) {
      let after = seq
      for (const entry of this.log.since(seq)) {
        if (!shared(entry)) continue
        this.wire.send(this.entryOf(entry, after), from)
        after = entry.seq
      }
    } else {
      this.send(from)
    }
    // And the last of its edits dealt with, none being 0: the ones it sent after that never came,
    // and it sends them again. This is also how it knows the main station is there to take them.
    // One whose number the wire gave up on for a later one is dealt with too: sent again, it is dropped.
    const dealt = this.dealt.get(from)
    const last = Math.max(dealt?.run === need.run ? dealt.last : 0, this.wire.passed(from, need.run))
    this.refuse(from, need.run, last, 'settled')
  }

  private refuse(to: string, run: string, n: number, why: NoWhy): void {
    this.wire.send({ kind: 'no', run, n, epoch: this.current, seq: this.published, why }, to)
  }

  /**
   * Whether anything a remote had not seen landed since `base`: an entry for
   * the remotes that does not answer an edit of its own.
   */
  private behind(station: string, base: unknown): boolean {
    const last = this.log.lastSeq
    // A base that is no sequence of this piece says nothing of what the remote had seen.
    if (typeof base !== 'number' || !Number.isInteger(base) || base < 0 || base > last) return true
    for (let seq = base + 1; seq <= last; seq += 1) {
      const entry = this.log.entry(seq)
      if (entry && shared(entry) && this.echoes.get(seq)?.station !== station) return true
    }
    return false
  }

  /** An edit a remote made: applied as that station's, or refused. */
  private take(from: string, op: Op): void {
    // The wire hands over each number of a run once, in order: this is the last one dealt with.
    this.dealt.set(from, { run: op.run, last: op.n })
    let why: NoWhy | null = null
    let result: StationEditResult | null = null
    if (op.epoch !== this.current) {
      why = 'epoch'
    } else if (!isOperation(op.op)) {
      why = 'shape'
    } else {
      this.holding = true
      try {
        result = this.arrangement.applyFrom(from, op.op, {
          history: op.history === true,
          gesture: typeof op.gesture === 'string' ? op.gesture : null,
          label: typeof op.label === 'string' ? op.label : null,
          beats: beatsOf(op.beats),
          by: op.by === 'agent' ? 'agent' : 'person',
          behind: this.behind(from, op.base),
        })
        // Nothing of it was left to apply: what it erased was gone already.
        if (!result.entry) why = 'gone'
      } catch {
        // It no longer fits the piece, and nothing has changed.
        why = 'fit'
      } finally {
        this.holding = false
      }
    }
    if (result?.entry) this.echoes.set(result.entry.seq, { station: from, run: op.run, n: op.n })
    this.publish()
    if (why !== null) this.refuse(from, op.run, op.n, why)
  }
}
