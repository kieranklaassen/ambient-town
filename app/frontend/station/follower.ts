// A remote's side of the piece: it holds the main station's piece, shows what
// is done here at once, and ends on what the main station made of it.
//
// The follower keeps the piece the main station has confirmed (the piece it
// was sent whole and every entry since, in the main station's order) and the
// edits made here that the main station has not answered yet. What the page
// shows is the confirmed piece with those edits on top. An entry that answers
// the oldest of them as it was sent changes nothing here. Anything else under
// unanswered edits (another station's entry, an answer that is not what was
// sent, a refusal) and the piece on the page is made again from the confirmed
// one and the edits still on their way (`Arrangement.rebuild`).
//
// Edits leave at most thirty times a second. What was made since the last one
// left goes as one operation: the edits in order, a value written twice
// written once. One operation is one undo step's worth at most, so two steps
// go one after the other and not together.
//
// The line promises nothing it did not deliver. An entry says which one it
// follows, so one that does not follow what is held here is kept and the
// missing ones are asked for; the main station answers from its log, or with
// the piece whole, and ends its answer with the last of this station's edits
// it has dealt with.
//
// After the line was down the follower asks at once and sends nothing more
// until that answer has come: every socket drops at once when the server is
// put down, and the main station may not be back yet. Then the edits the main
// station never got go again under the numbers they had, in order, and the
// ones made meanwhile after them. An edit that goes long unanswered is dealt
// with the same way. So the main station gets a remote's edits in the order
// they were made, each once, or not at all.
//
// Every answer to a beat carries a digest of the main station's piece
// (`digest.ts`): when the piece held here at the same sequence gives another,
// it is taken again whole.

import {
  apply as applyOperation,
  coalesceKey,
  isOperation,
  parseScore,
  sameJson,
  type JsonValue,
  type Operation,
  type Score,
} from '@kieranklaassen/live-mix'

import type { Arrangement, BeatsDelta, MainStation, StationEdit } from '@/pages/live/arrangement'
import { pieceDigest } from './digest'
import { unpack, type Arrival, type Back, type Beat, type Entry, type No, type Op, type Sent, type Snap, type Unnumbered, type Wire } from './wire'

/** The least time between two edits sent: at most thirty leave in a second. */
const OP_GAP_MS = 34

/**
 * How long something asked for may not come, or an edit sent go unanswered,
 * before the main station is asked again: for what is missing, or which edits
 * it has. It is looked at this often too, so the wait is between this and
 * twice this.
 */
const ASK_AGAIN_MS = 2000

/** Two asks for the same thing closer together than this are one. */
const ASK_GAP_MS = 1000

/**
 * How long a remote makes no edit before its page takes the confirmed piece
 * itself. Longer than an undo step waits for the next edit to join it: a
 * knob's turn and a fader's moves fold while half a second or less passes
 * between two of them.
 */
const STILL_MS = 2000

/**
 * `waiting` has no piece yet. `differs` follows, but has stopped comparing
 * its piece with the main station's: the two still differed after the piece
 * was taken whole. `stopped` follows no more: an entry or a piece came that
 * this build could not take, and only loading the page again helps.
 */
export type FollowerState = 'waiting' | 'following' | 'differs' | 'stopped'

/** What a follower says of itself. A new object only when one of these changed. */
export interface FollowerStatus {
  state: FollowerState
  /** The edits made here that the main station has not answered yet. */
  pending: number
  /** The edits made here that the main station did not take: refused, or made on a piece it then put another in place of. */
  refused: number
  /** How many times the piece held here was found to differ from the main station's. */
  mismatches: number
}

/**
 * What a follower does to the page's arrangement: the arrangement itself, or
 * whoever stands before it and says when the piece may be taken (`station.ts`).
 */
export type FollowedPiece = Pick<Arrangement, 'follow' | 'adopt' | 'applyForeign' | 'rebuild' | 'gestureOpen'>

export interface FollowerOptions {
  wire: Wire
  /** The arrangement of this page. It follows the main station from here on, until `close`. */
  arrangement: FollowedPiece
  /** This station's id, and this page load's. */
  station: string
  run: string
  /** The station that plays. */
  main: string
  /**
   * The main station's one history as this station knows it and asks for it:
   * what the status says there is to undo, and the presses sent as commands.
   * Nothing to undo and nothing sent when left out.
   */
  history?: Pick<MainStation, 'canUndo' | 'canRedo' | 'undo' | 'redo'>
}

/** Edits made here that leave as one operation: of one undo step, or all of no step, and of one maker. */
interface Batch {
  epoch: string
  /** The sequence held when the oldest of them was made: the page showed everything up to it. */
  base: number
  history: boolean
  gesture: string | null
  by: StationEdit['by']
  label: string | null
  beats: BeatsDelta | null
  ops: Operation[]
}

/** An operation sent and not answered yet. */
interface Unanswered {
  op: Operation
  message: Sent<Unnumbered<Op>>
  /** When it was last sent. */
  at: number
}

function flat(op: Operation): Operation[] {
  return op.type === 'batch' ? op.ops.flatMap(flat) : [op]
}

/**
 * The edits of a batch as one operation: in order, and of those that write
 * the same value (a fader's level, the markers, the beats) only the last.
 */
function batchOp(batch: Batch): Operation {
  const ops = batch.ops.flatMap(flat)
  const last = new Map<string, number>()
  ops.forEach((op, index) => {
    const key = coalesceKey(op)
    if (key !== null) last.set(key, index)
  })
  const kept = ops.filter((op, index) => {
    const key = coalesceKey(op)
    return key === null || last.get(key) === index
  })
  return kept.length === 1 ? kept[0] : { type: 'batch', ops: kept, ...(batch.label === null ? {} : { label: batch.label }) }
}

/** What two edits, one after the other, did to the beats together. */
function mergedBeats(first: BeatsDelta | null, then: BeatsDelta | null): BeatsDelta | null {
  if (!first || !then) return first ?? then
  const set = { ...first.set }
  const removed = new Set(first.removed)
  for (const id of then.removed) {
    delete set[id]
    removed.add(id)
  }
  for (const [id, beat] of Object.entries(then.set)) {
    set[id] = beat
    removed.delete(id)
  }
  return { set, removed: [...removed] }
}

function sameStatus(a: FollowerStatus, b: FollowerStatus): boolean {
  return a.state === b.state && a.pending === b.pending && a.refused === b.refused && a.mismatches === b.mismatches
}

export class Follower {
  private readonly wire: Wire
  private readonly arrangement: FollowedPiece
  private readonly station: string
  private readonly run: string
  private readonly main: string
  /** The main station's piece as far as it is confirmed here, and where that is. */
  private confirmed: Score | null = null
  private epoch: string | null = null
  private seq = 0
  /** The digest of a piece confirmed here and the piece it is of, so that a beat hashes the piece only when it has moved. */
  private hashed: { score: Score; digest: string } | null = null
  /** The edits sent and not answered, oldest first, and the ones made since the last was sent. */
  private pending: Unanswered[] = []
  private unsent: Batch[] = []
  /** The number the last undo step made here was sent under; null when none was, on the piece held now. */
  private stepSent: number | null = null
  /** Entries that do not follow the piece held here: of an epoch not held, or after ones that have not come. */
  private ahead: Entry[] = []
  /** The main station's last word on which edits it has dealt with, held until the piece here is as far as it was then. */
  private dealt: Pick<No, 'n' | 'epoch' | 'seq'> | null = null
  /** The numbers of the edits the main station had nothing left to do for: what they did was in its piece already. */
  private done = new Set<number>()
  /** The furthest the main station has said its piece stands, in this epoch. */
  private mainSeq = 0
  /** The piece has been asked for whole and has not come. */
  private whole = false
  /**
   * The main station has been asked which edits it has, and has not said: the
   * line was down, or one went long unanswered. Nothing is sent meanwhile.
   */
  private settling = false
  /** Whether a piece that differed has been asked for again, and whether that one has come. */
  private repair: 'none' | 'asked' | 'fetched' = 'none'
  private comparing = true
  private stopped = false
  private closed = false
  private refused = 0
  private mismatches = 0
  private askedAt = Number.NEGATIVE_INFINITY
  private sentAt = Number.NEGATIVE_INFINITY
  private sendTimer: ReturnType<typeof setTimeout> | null = null
  private againTimer: ReturnType<typeof setTimeout> | null = null
  /** The page's piece has been made again since it last took the confirmed one itself. */
  private remade = false
  private editedAt = Number.NEGATIVE_INFINITY
  private stillTimer: ReturnType<typeof setTimeout> | null = null
  /** The pieces that came whole are opened one after the other. */
  private taking: Promise<void> = Promise.resolve()
  private current: FollowerStatus = { state: 'waiting', pending: 0, refused: 0, mismatches: 0 }
  private readonly listeners = new Set<() => void>()
  private readonly stops: (() => void)[]

  constructor(options: FollowerOptions) {
    this.wire = options.wire
    this.arrangement = options.arrangement
    this.station = options.station
    this.run = options.run
    this.main = options.main
    const { history } = options
    this.arrangement.follow({
      get canUndo() {
        return history?.canUndo ?? false
      },
      get canRedo() {
        return history?.canRedo ?? false
      },
      undo: () => history?.undo(),
      redo: () => history?.redo(),
      edited: (edit) => this.edited(edit),
    })
    this.stops = [
      this.wire.onMessage((arrival) => this.read(arrival)),
      // Something the main station numbered did not come: an entry, perhaps.
      this.wire.onGap((gap) => {
        if (gap.station === this.main) this.ask(false)
      }),
      this.wire.line.onChange(() => this.lineChanged()),
    ]
    this.ask(true, true)
    this.arm()
  }

  /** Stable between changes, so it can back `useSyncExternalStore`. */
  get status(): FollowerStatus {
    return this.current
  }

  onChange(listener: () => void): () => void {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  /** What this remote's beat says it holds of the piece: null and 0 while it holds none. */
  holds(): Pick<Beat, 'epoch' | 'seq'> {
    return { epoch: this.epoch, seq: this.seq }
  }

  /**
   * The number the last undo step made here went to the main station under:
   * what a `retract` names to have that step taken back (`commands.ts`). Null
   * while that step has not left yet, and when none was made on the piece
   * held now.
   */
  lastStep(): number | null {
    return this.unsent.some((batch) => batch.history) ? null : this.stepSent
  }

  /**
   * Lets go of the wire and of the arrangement, which follows nobody from
   * here on and keeps the piece it holds: put this station's own in its place.
   */
  close(): void {
    if (this.closed) return
    this.closed = true
    for (const stop of this.stops) stop()
    if (this.sendTimer !== null) clearTimeout(this.sendTimer)
    if (this.againTimer !== null) clearTimeout(this.againTimer)
    if (this.stillTimer !== null) clearTimeout(this.stillTimer)
    this.sendTimer = this.againTimer = this.stillTimer = null
    this.arrangement.follow(null)
  }

  // Edits made here -------------------------------------------------------------

  /** An edit was made on this page, and is in its piece already. */
  private edited(edit: StationEdit): void {
    // With no piece of the main station's here yet, the edit was to the piece that is about to go.
    if (this.closed || this.stopped || !this.confirmed || this.epoch === null) return
    this.editedAt = Date.now()
    // The step's name is only this arrangement's own: with the run it is this page load's.
    const gesture = edit.gesture === null ? null : `${this.run}:${edit.gesture}`
    const last = this.unsent[this.unsent.length - 1]
    if (last && last.gesture === gesture && last.history === edit.history && last.by === edit.by) {
      last.ops.push(edit.op)
      last.label = edit.label ?? last.label
      last.beats = mergedBeats(last.beats, edit.beats)
    } else {
      this.unsent.push({
        epoch: this.epoch,
        base: this.seq,
        history: edit.history,
        gesture,
        by: edit.by,
        label: edit.label,
        beats: edit.beats,
        ops: [edit.op],
      })
    }
    this.sendSoon()
    this.changed()
  }

  /** Sends the oldest of what is unsent when its turn comes: at once, when nothing was sent for a while. */
  private sendSoon(): void {
    if (this.sendTimer !== null || this.unsent.length === 0) return
    // On a timer even when it is its turn already: what is written in the same turn goes with it.
    const wait = Math.max(0, this.sentAt + OP_GAP_MS - Date.now())
    this.sendTimer = setTimeout(() => {
      this.sendTimer = null
      this.send()
    }, wait)
  }

  private send(): void {
    // Off the line, or with the main station not known to be there, it stays here, where what is
    // made meanwhile joins it.
    if (this.closed || this.stopped || this.settling || this.wire.line.status !== 'on') return
    const batch = this.unsent.shift()
    if (!batch) return
    const op = batchOp(batch)
    const message = this.wire.send(
      {
        kind: 'op',
        epoch: batch.epoch,
        base: batch.base,
        op,
        history: batch.history,
        gesture: batch.gesture,
        label: batch.label,
        beats: batch.beats,
        by: batch.by,
      },
      this.main,
    )
    this.sentAt = Date.now()
    if (batch.history) this.stepSent = message.n
    this.pending.push({ op, message, at: this.sentAt })
    this.sendSoon()
    this.arm()
  }

  // What the main station says ----------------------------------------------------

  private read({ from, body }: Arrival): void {
    if (this.closed || this.stopped || from !== this.main) return
    switch (body.kind) {
      case 'entry':
        this.heard(body)
        return
      case 'snap':
        // One after the other, in the order they came. One that cannot be put in place ends the following.
        this.taking = this.taking.then(() => this.take(body)).catch(() => this.stop())
        return
      case 'no':
        this.told(body)
        return
      case 'back':
        this.stands(body)
        return
      default:
    }
  }

  private heard(entry: Entry): void {
    if (typeof entry.epoch !== 'string' || !Number.isInteger(entry.seq) || !Number.isInteger(entry.after)) return
    // One it has: sent again in answer to an ask, or come by both ways.
    if (entry.epoch === this.epoch && entry.seq <= this.seq) return
    if (this.confirmed && entry.epoch === this.epoch && entry.after === this.seq) {
      this.apply(entry)
      this.drain()
    } else {
      this.ahead.push(entry)
      // Of the piece held here, and not the next: the ones between are missing.
      if (entry.epoch === this.epoch) this.ask(false)
      // Of another epoch: its piece is on its way, and is asked for if it does not come.
    }
    this.arm()
    this.changed()
  }

  /** Applies the entries kept that now follow, for as long as one does. */
  private drain(): void {
    for (;;) {
      if (this.stopped || !this.confirmed) return
      const index = this.ahead.findIndex((entry) => entry.epoch === this.epoch && entry.after === this.seq)
      if (index < 0) break
      const [next] = this.ahead.splice(index, 1)
      this.apply(next)
    }
    this.ahead = this.ahead.filter((entry) => entry.epoch !== this.epoch || entry.seq > this.seq)
  }

  /** One entry that follows the piece held here: into the confirmed piece, and onto the page. */
  private apply(entry: Entry): void {
    const { op, echo } = entry
    let next: Score
    try {
      if (!isOperation(op)) throw new Error('not an operation')
      next = applyOperation(this.confirmed!, op)
    } catch {
      // The piece held here is not the one the entry was made on.
      this.differs(true)
      return
    }
    this.confirmed = next
    this.seq = entry.seq
    const answered =
      echo && echo.station === this.station && echo.run === this.run
        ? this.pending.findIndex((sent) => sent.message.n === echo.n)
        : -1
    if (answered >= 0) {
      // The main station takes a remote's edits in order: the ones sent before this one did not land.
      const [sent] = this.pending.splice(0, answered + 1).slice(-1)
      this.refused += answered
      // Applied as it was sent, it is in the piece on the page already.
      if (answered > 0 || !sameJson(sent.op as unknown as JsonValue, op as unknown as JsonValue)) this.show()
    } else if (this.pending.length === 0 && this.unsent.length === 0) {
      try {
        this.arrangement.applyForeign(op)
      } catch {
        this.show()
      }
    } else {
      this.show()
    }
    this.dismiss()
  }

  /**
   * Makes the piece on the page the confirmed one with the edits still on
   * their way on top. With none, and no pointer down, the page takes the
   * confirmed piece itself, which also empties the arrangement's log of the
   * pieces it was made again from.
   */
  private show(): void {
    const ops = [...this.pending.map((sent) => sent.op), ...this.unsent.map(batchOp)]
    if (ops.length === 0 && !this.arrangement.gestureOpen) {
      this.hold()
      return
    }
    this.arrangement.rebuild(this.confirmed!, ops)
    this.remade = true
    this.holdWhenStill()
  }

  /** The page takes the confirmed piece itself. */
  private hold(): void {
    this.arrangement.adopt(this.confirmed!)
    this.remade = false
  }

  /**
   * Has the page take the confirmed piece itself once this remote is still.
   * The edits of a page made again are usually answered as they were sent,
   * and nothing shows the piece then: the log would keep every piece the page
   * was made again from for as long as the station follows. Taking the piece
   * starts the arrangement's history over, so it waits until no edit could
   * join an undo step that is open here.
   */
  private holdWhenStill(): void {
    if (this.stillTimer !== null || !this.remade || this.closed) return
    const wait = this.editedAt + STILL_MS - Date.now()
    this.stillTimer = setTimeout(
      () => {
        this.stillTimer = null
        if (this.closed || this.stopped || !this.confirmed || !this.remade) return
        const still =
          this.pending.length === 0 &&
          this.unsent.length === 0 &&
          !this.arrangement.gestureOpen &&
          Date.now() - this.editedAt >= STILL_MS
        if (still) this.hold()
        else this.holdWhenStill()
      },
      wait > 0 ? wait : STILL_MS,
    )
  }

  /** The main station sent the piece whole. */
  private async take(snap: Snap): Promise<void> {
    if (!this.wants(snap)) return
    let score: Score
    try {
      score = parseScore((await unpack(snap.piece)) as object)
    } catch {
      // Not a piece this build can open.
      if (!this.closed) this.stop()
      return
    }
    if (!this.wants(snap)) return
    const another = snap.epoch !== this.epoch
    this.confirmed = score
    this.epoch = snap.epoch
    this.seq = snap.seq
    this.whole = false
    // What was asked for has come: the next thing found missing is asked for at once.
    this.askedAt = Number.NEGATIVE_INFINITY
    if (another) {
      // What was on its way was made on the piece before, which the main station no longer has.
      this.refused += this.pending.length + this.unsent.length
      this.pending = []
      this.unsent = []
      this.stepSent = null
      this.mainSeq = 0
      this.comparing = true
      this.repair = 'none'
    } else if (this.repair === 'asked') {
      this.repair = 'fetched'
    }
    if (another) this.hold()
    else this.show()
    this.dismiss()
    this.drain()
    this.arm()
    this.changed()
  }

  /** Whether a piece that came whole is to be taken: of another epoch, asked for, or further than the one held. */
  private wants(snap: Snap): boolean {
    if (this.closed || this.stopped) return false
    if (typeof snap.epoch !== 'string' || !Number.isInteger(snap.seq)) return false
    return snap.epoch !== this.epoch || this.whole || snap.seq > this.seq
  }

  /** The main station's word on which of this station's edits it has dealt with. */
  private told(no: No): void {
    if (no.run !== this.run || !Number.isInteger(no.n)) return
    this.dealt = { n: no.n, epoch: no.epoch, seq: no.seq }
    if (no.why === 'gone') this.done.add(no.n)
    this.dismiss()
    // It is on another piece than the one held here.
    if (no.epoch !== this.epoch) this.ask(true)
    this.changed()
  }

  /**
   * Drops the edits the main station has dealt with and that did not land,
   * once the piece here is as far as the main station's was when it said so:
   * until then the entry of one that did land may still be on its way. The
   * ones sent after those it never got: if they were held back for its word,
   * they go again now, and what was made meanwhile after them.
   */
  private dismiss(): void {
    const dealt = this.dealt
    if (!dealt || (dealt.epoch === this.epoch && dealt.seq > this.seq)) return
    this.dealt = null
    const kept = this.pending.filter((sent) => sent.message.n > dealt.n)
    const dropped = this.pending.length - kept.length
    // One the main station had nothing left to do for is not lost: the piece is as that edit would have it.
    this.refused += this.pending.filter((sent) => sent.message.n <= dealt.n && !this.done.has(sent.message.n)).length
    for (const n of this.done) if (n <= dealt.n) this.done.delete(n)
    this.pending = kept
    if (dropped > 0 && this.confirmed) this.show()
    if (!this.settling) return
    this.settling = false
    const now = Date.now()
    for (const sent of this.pending) {
      this.wire.again(sent.message)
      sent.at = now
    }
    this.sendSoon()
  }

  /** The main station's answer to a beat: where its piece stands, and the digest of it. */
  private stands(back: Back): void {
    // On another epoch its piece comes with the same answer (the publisher sends it to a beat that names another).
    if (!this.confirmed || back.epoch !== this.epoch || !Number.isInteger(back.seq)) return
    if (back.seq > this.seq) {
      // Further than here: what is missing may only be late. Asked for if it has not come in a while.
      this.mainSeq = Math.max(this.mainSeq, back.seq)
      this.arm()
      return
    }
    if (!this.comparing || back.seq !== this.seq || typeof back.digest !== 'string') return
    if (this.hashed?.score !== this.confirmed) this.hashed = { score: this.confirmed, digest: pieceDigest(this.confirmed) }
    if (this.hashed.digest === back.digest) {
      this.repair = 'none'
      return
    }
    this.mismatches += 1
    this.differs(false)
    this.changed()
  }

  /**
   * The piece held here is not the main station's. It is taken again whole,
   * once: when it still differs after that, asking again would go round for
   * ever, so the comparing stops and the status says so. An entry that does
   * not fit after that ends the following.
   */
  private differs(unfit: boolean): void {
    if (this.repair === 'fetched') {
      if (unfit) this.stop()
      else this.comparing = false
      return
    }
    if (this.repair === 'none') {
      this.repair = 'asked'
      this.ahead = []
      this.ask(true, true)
    }
  }

  private stop(): void {
    this.stopped = true
    this.ahead = []
    this.changed()
  }

  // Asking ----------------------------------------------------------------------

  /**
   * Says what is held here, for the main station to send what is missing; or
   * asks for the piece whole. Not twice within a moment, unless told to.
   */
  private ask(whole: boolean, anyway = false): void {
    if (this.closed || this.stopped) return
    const all = whole || !this.confirmed
    if (all) this.whole = true
    if (this.wire.line.status !== 'on') return
    const now = Date.now()
    if (!anyway && now - this.askedAt < ASK_GAP_MS) return
    this.askedAt = now
    this.wire.send({ kind: 'need', run: this.run, epoch: all ? null : this.epoch, seq: all ? 0 : this.seq }, this.main)
    this.arm()
  }

  /** Whether anything is still expected of the main station. */
  private waits(): boolean {
    return (
      !this.confirmed ||
      this.whole ||
      this.settling ||
      this.ahead.length > 0 ||
      this.pending.length > 0 ||
      this.seq < this.mainSeq
    )
  }

  /** Looks again in a while, for as long as something is expected. */
  private arm(): void {
    if (this.againTimer !== null || this.closed || this.stopped || !this.waits()) return
    this.againTimer = setTimeout(() => {
      this.againTimer = null
      this.again()
      this.arm()
    }, ASK_AGAIN_MS)
  }

  /** What was asked for and has not come is asked for again, and so is which edits arrived when one is long unanswered. */
  private again(): void {
    // Not while the line is down: it is all asked for the moment it is back.
    if (this.wire.line.status !== 'on') return
    // The oldest long unanswered: it may never have arrived, and a later one must not land before it.
    if (this.pending.length > 0 && Date.now() - this.pending[0].at >= ASK_AGAIN_MS) this.settling = true
    if (!this.confirmed || this.whole) this.ask(true, true)
    else if (this.ahead.length > 0 || this.seq < this.mainSeq || this.settling) this.ask(false, true)
    // Entries of an epoch that never came were of a piece before this one.
    this.ahead = this.ahead.filter((entry) => entry.epoch === this.epoch)
  }

  /**
   * The line is back. What was missed is asked for, and nothing is sent until
   * the answer says which edits the main station has: it may not be back itself.
   */
  private lineChanged(): void {
    if (this.closed || this.stopped || this.wire.line.status !== 'on') return
    this.settling = true
    this.ask(this.whole, true)
    this.arm()
  }

  // Status ----------------------------------------------------------------------

  private state(): FollowerState {
    if (this.stopped) return 'stopped'
    if (!this.confirmed) return 'waiting'
    return this.comparing ? 'following' : 'differs'
  }

  private changed(): void {
    const next: FollowerStatus = {
      state: this.state(),
      pending: this.pending.length + this.unsent.length,
      refused: this.refused,
      mismatches: this.mismatches,
    }
    if (sameStatus(next, this.current)) return
    this.current = next
    for (const listener of [...this.listeners]) listener()
  }
}
