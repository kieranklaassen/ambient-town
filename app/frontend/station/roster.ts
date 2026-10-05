// Who is open, who plays, and which one is the main station.
//
// Every open page signed in to the account is a station. No server code
// keeps the list: each station says `hello` when its line is confirmed, the
// others answer `here`, and every station works the same answer out from the
// same messages.
//
// - A station that plays holds a claim, stamped with the server's time. The
//   main station is the playing station with the earliest claim; two of one
//   instant break on the station's id. A station in control mode, a remote,
//   holds none, and neither does one that was remembered as a remote and
//   found no main station: that one sounds on its own piece and says it does
//   not play.
// - A remote stays with the station it attached to, whatever the order of
//   claims says later. It moves only when that station enters control mode
//   itself, or has been gone for thirty seconds.
// - A claim outlives its station by those thirty seconds, here and on the
//   station itself, which keeps its claim's time beside the time it was last
//   on the line (`station-storage.ts`): a page that reloads or loses its line
//   for less comes back as the main station it was, and one that slept for
//   hours claims anew, behind whoever has the remotes now.
// - Nothing takes the sound over by itself. A remote whose main station is
//   gone waits, silent, with the piece on its screen.
//
// The line promises no order, so what a station says of itself carries its
// run and a count (`rev`), and of two things heard out of order the later
// count holds. A `gone` names the socket that closed, and one that names a
// socket the station has since replaced is not about the station.
//
// Liveness: a remote sends its main station a `beat` every four seconds and
// the main station answers `back` from its message handler, which runs in a
// throttled background tab where a timer would not. Three beats unanswered
// and the main station is taken as gone; a remote silent for fifteen seconds
// is dropped by its main station, and asked who it is when it beats again
// after it was forgotten. A main station that is back is beaten at once: its
// page may have loaded again, and knows no remote until one beats. The
// answers also carry the main station's clock, and the best of the last
// eight round trips says how far this station's clock is from it.
//
// Two builds: a station that carries another compatibility number is listed
// and never paired with. Of what it says only what it says of itself is
// heard (the wire drops the rest), it is not beaten, and its beat is not
// answered.

import type { StorageLike } from '@kieranklaassen/live-mix'

import type { Line, LineStatus } from './cable'
import { STATION_COMPAT } from './compat'
import {
  newStationId,
  readBrowserId,
  readStationPage,
  readStoredChoice,
  storeChoice,
  storeStationPage,
  type StationChoice,
  type StationPage,
} from './station-storage'
import { Wire, type Arrival, type Back, type Beat, type StationFacts } from './wire'

/** How long a station waits for `here` answers to its `hello` before it decides what it is. */
export const ROSTER_WAIT_MS = 1500

/** How long a page waits for its line before it plays on its own. */
export const ROSTER_NO_LINE_MS = 3000

/** How long a claim outlives its station: long enough for a reload, a deploy and a short sleep. */
export const CLAIM_KEPT_MS = 30_000

/** How often a remote asks its main station whether it is there. */
export const BEAT_MS = 4000

/** How many beats in a row may go unanswered before the main station is taken as gone. */
const BEATS_UNANSWERED = 3

/** How long a remote may be silent before its main station drops it. */
export const REMOTE_SILENT_MS = 15_000

/** How many round trips the clock offset is taken from. */
const CLOCK_SAMPLES = 8

/**
 * What a station is. `main` and `alone` play and hold a claim, and which of
 * the two a station is changes without anything happening on it.
 * `alone-unclaimed` sounds on its own piece and holds none. `offered` sounds
 * too, with the question up. `remote` and `waiting` are control mode, with
 * its main station there and gone. `signed-out` is a remote the server has
 * turned away. `looking` is before the first decision.
 */
export type StationRole = 'looking' | 'main' | 'offered' | 'remote' | 'waiting' | 'alone' | 'alone-unclaimed' | 'signed-out'

/** Whether a station of this role is in control mode: a remote, with its main station there or gone. */
export function inControlMode(role: StationRole): boolean {
  return role === 'remote' || role === 'waiting'
}

/** What a page says of itself that the roster cannot know: the rest of `hello`. */
export interface StationAbout {
  name: string
  /** What it runs on (`names.ts`). */
  kind: string
  build: string
  engineReady: boolean
  /** The packs it can play, by id. */
  packs: readonly string[]
  /** Whether it can play the Library. */
  library: boolean
}

/** One station as the roster lists it. */
export interface RosterStation {
  id: string
  /** This page. */
  self: boolean
  name: string
  kind: string
  build: string
  compat: number
  /** It holds a claim. */
  plays: boolean
  claimedAt: number | null
  /** It is on the line. False for a station that went less than thirty seconds ago and still has its claim. */
  here: boolean
  /** It is in control mode on this station. Only the station it is attached to knows. */
  remote: boolean
  engineReady: boolean
  packs: readonly string[]
  library: boolean
  /** It carries this station's compatibility number. */
  pairs: boolean
  /** When they do not pair: which of the two has the older build and is to be reloaded or updated. */
  older: 'this' | 'that' | null
}

export interface RosterSnapshot {
  role: StationRole
  self: RosterStation
  /** Every station, this one too: the playing ones in the order of their claims, then the rest by name. */
  stations: readonly RosterStation[]
  /**
   * The main station as this station has it: the one a remote is attached to,
   * there or gone, and for every other station the earliest claim, which may
   * be its own.
   */
  main: RosterStation | null
  line: LineStatus
  /** The answer in force on this page: its own, or else the one the browser remembers. */
  choice: StationChoice | null
}

/** The main station where that is another station than this one; null where this station is it, and where there is none. */
export function otherMain(snapshot: Pick<RosterSnapshot, 'main'> | null | undefined): RosterStation | null {
  return snapshot?.main && !snapshot.main.self ? snapshot.main : null
}

/** How `choose` came out. `no-main`: no other station plays. `older-build`: the one that does carries another compatibility number. */
export type ChooseResult = { ok: true } | { ok: false; why: 'no-main' | 'older-build' }

/** A remote that now follows another main station. */
export interface RosterMove {
  /** The station it was with; null when that one is no longer listed. */
  from: RosterStation | null
  to: RosterStation
}

export interface RosterOptions {
  /**
   * Opens this page's end of the line as the station named, and closes the
   * end it opened before. Asked once at `start`, and again with another id
   * by a duplicated tab.
   */
  join: (station: string) => Line
  /** Opens the line's socket again now, where the line would wait before it tries. */
  reopen?: () => void
  about: StationAbout
  /** The browser's storage, for the remembered choice and the browser's id. */
  local: StorageLike | null
  /** The page's storage, for the station's id and its claim. */
  session: StorageLike | null
  /** This station's clock, in milliseconds. */
  now?: () => number
  /** This page load's id. */
  run?: string
  /** `STATION_COMPAT`, unless a test says otherwise. */
  compat?: number
  /** What a remote's beat says it holds of the piece: the follower's epoch and sequence. Null, or left out, says it holds none. */
  holds?: () => Pick<Beat, 'epoch' | 'seq'> | null
  /**
   * What a main station's answer to a beat says of the piece: the publisher's
   * epoch, sequence and digest. Null, or left out, answers with an epoch no
   * piece is in, which is enough to say the station is there.
   */
  answers?: () => Pick<Back, 'epoch' | 'seq' | 'digest'> | null
  /** Calls `wake` when the page is shown again and when the browser is back on the network; returns what stops it. */
  wakes?: (wake: () => void) => () => void
}

/** `wake` on `visibilitychange` to visible and on `online`. Nothing where there is no page. */
export function whenPageReturns(wake: () => void): () => void {
  if (typeof document === 'undefined' || typeof window === 'undefined') return () => {}
  const shown = () => {
    if (document.visibilityState === 'visible') wake()
  }
  document.addEventListener('visibilitychange', shown)
  window.addEventListener('online', wake)
  return () => {
    document.removeEventListener('visibilitychange', shown)
    window.removeEventListener('online', wake)
  }
}

const NO_PIECE_HELD: Pick<Beat, 'epoch' | 'seq'> = { epoch: null, seq: 0 }
const NO_PIECE_OUT: Pick<Back, 'epoch' | 'seq' | 'digest'> = { epoch: '', seq: 0, digest: '' }

/** What the roster keeps of another station. */
interface Known {
  id: string
  /** What its last `hello` or `here` said; null for one heard only by its claim so far. */
  facts: StationFacts | null
  run: string | null
  /** The server's time on the first message heard of its run. */
  since: number
  /** The count on the facts held, and on the claim held. */
  factsRev: number
  claimRev: number
  claimedAt: number | null
  /** It plays, and the time of its claim has not been heard yet. */
  claimPending: boolean
  /** The socket it was last heard on, the server's time of that, and the last socket of its that closed. */
  sock: string | null
  sockAt: number
  closedSock: string | null
  here: boolean
  /** When it was last heard, and when it went, by this station's clock. */
  heardAt: number
  goneAt: number | null
  /** It beats this station: it is its remote. */
  remote: boolean
}

/** What this station has decided to be; its role follows from this and from the others. */
type Mode = 'looking' | 'playing' | 'offered' | 'unclaimed' | 'remote'

function text(value: unknown): value is string {
  return typeof value === 'string'
}

function count(value: unknown): value is number {
  return typeof value === 'number' && Number.isFinite(value)
}

/** The facts in a `hello` or `here`, when every one this build reads is there. */
function factsOf(body: Record<string, unknown>): StationFacts | null {
  const { station, run, browser, name, stationKind, compat, build, rev, plays, claimedAt, engineReady, packs, library } = body
  if (!text(station) || !text(run) || !text(browser) || !text(name) || !text(stationKind) || !text(build)) return null
  if (!count(compat) || !count(rev) || typeof plays !== 'boolean') return null
  return {
    station,
    run,
    browser,
    name,
    stationKind,
    compat,
    build,
    rev,
    plays,
    claimedAt: count(claimedAt) ? claimedAt : null,
    engineReady: engineReady === true,
    packs: Array.isArray(packs) ? packs.filter(text) : [],
    library: library === true,
  }
}

/** Whether claim `a` comes before claim `b`: the earlier time, and of two of one instant the lower id. */
function before(a: { id: string; at: number }, b: { id: string; at: number }): boolean {
  return a.at < b.at || (a.at === b.at && a.id < b.id)
}

/**
 * One page's view of the account's stations, and what the page itself is
 * among them. `start` opens the line; `snapshot` and `onChange` are what the
 * page reads; `choose`, `pressed`, `tell` and `wake` are what it is told.
 */
export class Roster {
  /** This page load's id: what the wire numbers under, and what `hello` carries. */
  readonly run: string
  private readonly options: RosterOptions
  private readonly now: () => number
  private readonly compat: number
  private readonly browser: string
  private about: StationAbout
  private page: StationPage
  /** The choice the browser remembers. */
  private remembered: StationChoice | null
  private line: Line | null = null
  private live: Wire | null = null
  private leave: (() => void)[] = []
  private mode: Mode = 'looking'
  /** The claim this station holds: its time, `pending` when the server's stamp has not come back, null for none. */
  private claim: number | 'pending' | null = null
  /** The count of what this station has said of itself to all. */
  private rev = 0
  /** The count on the message whose stamp the pending claim takes. */
  private stampRev = -1
  /** A `here` went out while the claim was pending: its time is owed to whoever got it. */
  private owed = false
  /** The station a remote is attached to; null for a remote that waits for any main station. */
  private attachedTo: string | null = null
  private readonly known = new Map<string, Known>()
  /** Playing on its own because no line came: the first decision is still to be made. */
  private undecided = false
  /** It plays because no main station was found, not because anyone chose it. */
  private byDefault = false
  /** It was offered control mode once after an earlier claim came late. */
  private askedLate = false
  private wasPressed = false
  /** Another page said `hello` under this station's id: a duplicated tab, which will take an id of its own. */
  private shadowed = false
  private subscribed = false
  private lineStatus: LineStatus = 'off'
  /** When the line was last on, and when it was last confirmed, by this station's clock. */
  private lastOnAt: number | null = null
  private confirmedAt = 0
  private helloAt = 0
  private unanswered = 0
  /** Round trips to the main station: how long each took and the offset it gave, the newest last. */
  private samples: { tripMs: number; offsetMs: number }[] = []
  private waitTimer: ReturnType<typeof setTimeout> | null = null
  private noLineTimer: ReturnType<typeof setTimeout> | null = null
  private beatTimer: ReturnType<typeof setInterval> | null = null
  private sweepTimer: ReturnType<typeof setTimeout> | null = null
  private stopWakes: (() => void) | null = null
  private current: RosterSnapshot
  private shown = ''
  private closed = false
  /** What listeners are to be told once the roster has settled. */
  private events: (() => void)[] = []
  private readonly changeListeners = new Set<() => void>()
  private readonly moveListeners = new Set<(move: RosterMove) => void>()
  private readonly lostListeners = new Set<(station: string) => void>()

  constructor(options: RosterOptions) {
    this.options = options
    this.now = options.now ?? (() => Date.now())
    this.compat = options.compat ?? STATION_COMPAT
    this.run = options.run ?? newStationId()
    this.about = { ...options.about, packs: [...options.about.packs] }
    this.browser = readBrowserId(options.local)
    this.remembered = readStoredChoice(options.local)
    this.page = readStationPage(options.session)
    this.current = this.picture()
    this.shown = JSON.stringify(this.current)
  }

  /** This station's id. A duplicated tab's changes once, before its first decision. */
  get station(): string {
    return this.page.id
  }

  /**
   * The wire this station talks on, for what else the page says to the other
   * stations. Null before `start`. A duplicated tab gets a new one with its
   * new id, while its role is still `looking`.
   */
  get wire(): Wire | null {
    return this.live
  }

  get snapshot(): RosterSnapshot {
    return this.current
  }

  onChange(listener: () => void): () => void {
    this.changeListeners.add(listener)
    return () => {
      this.changeListeners.delete(listener)
    }
  }

  /** Calls `listener` when this remote starts following another main station than the one it was with. */
  onMoved(listener: (move: RosterMove) => void): () => void {
    this.moveListeners.add(listener)
    return () => {
      this.moveListeners.delete(listener)
    }
  }

  /**
   * Calls `listener` with a station's id when it stops being this station's
   * remote: it went, fell silent, or plays again. What was held for it is to
   * be let go of.
   */
  onRemoteLost(listener: (station: string) => void): () => void {
    this.lostListeners.add(listener)
    return () => {
      this.lostListeners.delete(listener)
    }
  }

  /** Opens the line and begins. */
  start(): void {
    if (this.line || this.closed) return
    this.awaitLine()
    this.beatTimer = setInterval(() => this.tick(), BEAT_MS)
    this.stopWakes = (this.options.wakes ?? whenPageReturns)(() => this.wake())
    this.connect()
    this.changed()
  }

  /**
   * Lets go of the wire and of every timer. Says nothing: the server tells
   * the others when the socket closes, and closing it is for whoever `join`
   * got the line from.
   */
  close(): void {
    this.closed = true
    for (const timer of [this.waitTimer, this.noLineTimer, this.sweepTimer]) if (timer !== null) clearTimeout(timer)
    if (this.beatTimer !== null) clearInterval(this.beatTimer)
    this.waitTimer = this.noLineTimer = this.sweepTimer = this.beatTimer = null
    this.stopWakes?.()
    this.stopWakes = null
    this.disconnect()
  }

  /**
   * The answer to the offer, or the switch: Control mode or Play here.
   * `remember` keeps it for the browser, as an answer to the offer and the
   * switch in the station cell are kept.
   */
  choose(choice: StationChoice, how: { remember?: boolean } = {}): ChooseResult {
    const remember = how.remember === true
    const mine = this.attached()
    if (choice === 'control') {
      if (this.mode === 'remote') {
        this.keep(choice, remember && !this.beside(mine))
        return { ok: true }
      }
      const target = this.otherMain()
      if (!target) return { ok: false, why: 'no-main' }
      if (!this.pairs(target)) return { ok: false, why: 'older-build' }
      this.keep(choice, remember && !this.beside(target))
      this.giveUp()
      this.attach(target)
    } else {
      // Pressed while waiting it is a way out for now, not what the browser is to be from here on.
      const waiting = this.role() === 'waiting'
      this.keep(choice, remember && !waiting && !this.beside(mine ?? this.otherMain()))
      if (this.mode !== 'playing' || this.undecided) this.play(false)
    }
    this.settle()
    return { ok: true }
  }

  /** The page says that something was pressed on it. A browser remembered as a remote is then asked before its piece is put aside. */
  pressed(): void {
    this.wasPressed = true
  }

  /** The page says what has changed of what it told at the start: its engine, the packs and the Library it can play. */
  tell(about: Partial<StationAbout>): void {
    const next: StationAbout = { ...this.about, ...about, packs: [...(about.packs ?? this.about.packs)] }
    if (JSON.stringify(next) === JSON.stringify(this.about)) return
    this.about = next
    this.announce()
    this.settle()
  }

  /**
   * How far the main station's clock is ahead of this station's, in
   * milliseconds, from the quickest of the last round trips. Null on a
   * station that is not a remote, and on a remote until its main station has
   * answered since it attached, came back or was shown again.
   */
  clockOffset(): number | null {
    let best: { tripMs: number; offsetMs: number } | null = null
    for (const sample of this.samples) if (!best || sample.tripMs < best.tripMs) best = sample
    return best ? best.offsetMs : null
  }

  /** The main station's clock now, as near as this station knows it. */
  mainNow(): number | null {
    const offset = this.clockOffset()
    return offset === null ? null : this.now() + offset
  }

  /** The answer in force on this page: its own, or else the one the browser remembers. */
  private get choice(): StationChoice | null {
    return this.page.choice ?? this.remembered
  }

  /** The time of the claim this station holds; null while it holds none, and while the server's stamp has not come back. */
  private get claimedAt(): number | null {
    return typeof this.claim === 'number' ? this.claim : null
  }

  /**
   * When the line was last known to be on: when the server was last heard on
   * it, where the line can say. A page whose computer slept still reads its
   * socket as on when it wakes, and has not been on the line since it slept.
   */
  private lastHeardAt(): number {
    return this.line?.lastHeardAt ?? this.now()
  }

  /** The wire while the line is on; null while there is nothing to say anything on. */
  private get onLine(): Wire | null {
    return this.lineStatus === 'on' ? this.live : null
  }

  /** The station this remote is attached to, as it is known here; null on a station that is no remote, and for one that waits for any. */
  private attached(): Known | null {
    return this.mode === 'remote' && this.attachedTo !== null ? (this.known.get(this.attachedTo) ?? null) : null
  }

  /** Whether a station holds a claim, stamped or not yet. */
  private plays(other: Known): boolean {
    return other.claimedAt !== null || other.claimPending
  }

  /** Whether a station is another page of this browser: an answer about it holds for this page only. */
  private beside(other: Known | null): boolean {
    return other?.facts?.browser === this.browser
  }

  private keep(choice: StationChoice, remember: boolean): void {
    this.page.choice = choice
    this.persist()
    if (!remember) return
    this.remembered = choice
    storeChoice(this.options.local, choice)
  }

  // The line ------------------------------------------------------------------------

  private connect(): void {
    const line = this.options.join(this.page.id)
    const wire = new Wire({
      line,
      run: this.run,
      apart: (station) => {
        const other = this.known.get(station)
        return other !== undefined && this.apart(other)
      },
    })
    this.line = line
    this.live = wire
    this.lineStatus = line.status
    this.leave = [wire.onMessage((arrival) => this.hear(arrival)), line.onChange(() => this.lineChanged())]
    if (line.status === 'on') this.confirmed()
  }

  private disconnect(): void {
    for (const stop of this.leave) stop()
    this.leave = []
    this.live?.close()
    this.live = null
    this.line = null
  }

  private lineChanged(): void {
    if (!this.line || this.closed) return
    const was = this.lineStatus
    this.lineStatus = this.line.status
    if (this.lineStatus === 'on' && was !== 'on') this.confirmed()
    if (this.lineStatus !== 'on' && was === 'on') {
      this.lastOnAt = this.lastHeardAt()
      this.unanswered = 0
      this.persist()
    }
    this.settle()
  }

  /** The line is confirmed, for the first time or again: the station says who it is. */
  private confirmed(): void {
    const now = this.now()
    const first = !this.subscribed
    this.subscribed = true
    if (this.noLineTimer !== null) clearTimeout(this.noLineTimer)
    this.noLineTimer = null
    const lastOn = first ? this.page.seenAt : this.lastOnAt
    const kept = lastOn !== null && now - lastOn <= CLAIM_KEPT_MS
    if (first) {
      // The page before this one played. Back in time, this one plays on with the claim it had.
      if (this.page.claimedAt !== null && kept && (this.mode === 'looking' || this.mode === 'playing')) {
        this.claim = this.page.claimedAt
        this.mode = 'playing'
        this.undecided = false
      }
    } else if (typeof this.claim === 'number' && !kept) {
      // Away too long: the others have let its claim go.
      this.claim = null
    }
    if (this.mode === 'playing' && !this.undecided && this.claim === null) {
      // It plays and holds no claim: the `hello` below is the claim, and takes the server's stamp.
      this.claim = 'pending'
      // Whoever claimed meanwhile was there first, and is not a claim that came late.
      this.byDefault = false
    }
    this.confirmedAt = now
    this.lastOnAt = now
    this.unanswered = 0
    this.samples = []
    this.persist()
    this.announce()
    this.beat()
  }

  /** Says `hello` to all, and waits for who answers. */
  private announce(): void {
    const wire = this.onLine
    if (!wire) return
    this.rev += 1
    if (this.claim === 'pending') this.stampRev = this.rev
    wire.send({ kind: 'hello', ...this.facts() })
    this.helloAt = this.now()
    if (this.waitTimer !== null) clearTimeout(this.waitTimer)
    this.waitTimer = setTimeout(() => {
      this.waitTimer = null
      this.waited()
    }, ROSTER_WAIT_MS)
  }

  private facts(): StationFacts {
    return {
      station: this.page.id,
      run: this.run,
      browser: this.browser,
      name: this.about.name,
      stationKind: this.about.kind,
      compat: this.compat,
      build: this.about.build,
      rev: this.rev,
      plays: this.claim !== null,
      claimedAt: this.claimedAt,
      engineReady: this.about.engineReady,
      packs: [...this.about.packs],
      library: this.about.library,
    }
  }

  /** The wait for answers is over: a station that did not answer is not there, and a station still looking decides. */
  private waited(): void {
    for (const other of this.known.values()) {
      if (other.here && other.heardAt < this.helloAt) this.went(other)
    }
    if (this.mode === 'looking' || this.undecided) this.decide()
    this.settle()
  }

  /** The first decision: what this station is, from who answered and what was chosen before. */
  private decide(): void {
    this.undecided = false
    const main = this.otherMain()
    const choice = this.choice
    if (main && this.pairs(main)) {
      if (choice === 'play') this.play(false)
      else if (choice === 'control' && !this.wasPressed) this.attach(main)
      else this.mode = 'offered'
    } else if (choice === 'control') {
      this.mode = 'unclaimed'
    } else {
      this.play(choice === null)
    }
  }

  // What is heard ---------------------------------------------------------------------

  private hear(arrival: Arrival): void {
    if (this.closed) return
    // Most of what is on the line is the piece and what is pressed, from stations already known to be there.
    const told = arrival.from === this.page.id ? this.hearSelf(arrival) : this.hearOther(arrival)
    if (told) this.settle()
  }

  /**
   * What is stamped with this station's own id. Its own words come back with
   * the server's stamp, which is the time of a claim made without one. Words
   * under another run are a duplicated tab's.
   */
  private hearSelf(arrival: Arrival): boolean {
    const body = arrival.body
    if ((body.kind === 'hello' || body.kind === 'here') && body.run !== this.run) {
      // Another page under this station's id. The one that said `hello` is the copy, and the answer tells it so.
      if (body.kind === 'here') {
        this.rename()
      } else {
        this.shadowed = true
        this.answer(this.page.id)
      }
      return true
    }
    if (body.kind === 'gone') {
      // The copy's socket closed under this id, and the others took the station as gone with it.
      if (!this.shadowed || arrival.sock === this.line?.sock) return false
      this.shadowed = false
      this.announce()
      return true
    }
    if (body.kind !== 'hello' && body.kind !== 'claim') return false
    if (body.run !== this.run || body.rev !== this.stampRev || this.claim !== 'pending') return false
    this.claim = arrival.at
    this.persist()
    if (this.owed) this.live?.send({ kind: 'claim', run: this.run, rev: this.stampRev, claimedAt: this.claim })
    this.owed = false
    return true
  }

  /** What another station said. Answers whether it may have changed anything the roster shows. */
  private hearOther(arrival: Arrival): boolean {
    const { from, sock, at, body } = arrival
    const met = this.known.get(from)
    const other = met ?? this.meet(from)
    if (body.kind === 'gone') {
      // A socket the station has since replaced closed: the station is still there.
      if (other.sock !== null && sock !== other.sock) return false
      other.closedSock = sock
      this.went(other)
      return true
    }
    // A late word from a socket that has closed says nothing about now.
    if (sock === other.closedSock) return false
    if (at >= other.sockAt) {
      other.sock = sock
      other.sockAt = at
    }
    const back = !met || !other.here
    const mainBack = !other.here && from === this.attachedTo
    other.here = true
    other.goneAt = null
    other.heardAt = this.now()
    const told = this.take(other, arrival)
    if (mainBack) {
      // A main station that was gone is back: the clock is measured anew. Its page may have loaded again and
      // know no remote yet, so it is beaten now and not on the timer: what is pressed here next is to be run.
      this.samples = []
      this.unanswered = 0
      this.beat()
    }
    return told || back
  }

  /** What a station that is there said of itself, or asked. False for a word that is not the roster's. */
  private take(other: Known, { from, at, body }: Arrival): boolean {
    switch (body.kind) {
      case 'hello':
      case 'here': {
        const facts = factsOf(body as unknown as Record<string, unknown>)
        if (!facts) return false
        this.learn(other, at, facts, facts, body.kind === 'hello')
        if (body.kind === 'hello') this.answer(from)
        return true
      }
      case 'claim':
        if (!text(body.run) || !count(body.rev)) return false
        this.learn(other, at, { ...body, plays: true, claimedAt: count(body.claimedAt) ? body.claimedAt : null }, null, true)
        return true
      case 'yield':
        if (!text(body.run) || !count(body.rev)) return false
        this.learn(other, at, { ...body, plays: false, claimedAt: null }, null, true)
        return true
      case 'beat':
        // Only a station's remote beats it, and only a station that plays has remotes: a beat that
        // finds either of the two playing or in control mode by now is from before.
        if (this.mode !== 'playing' || this.claim === null || this.plays(other) || this.apart(other)) return false
        other.remote = true
        // One the stations stopped listing while its socket stayed open (its page slept) has not said who it
        // is since: it is asked, as every station is, once.
        if (other.facts === null && this.waitTimer === null) this.announce()
        // Answered from here and not on a timer: a main station in a background tab still answers.
        if (this.live && this.lineStatus === 'on') {
          const piece = this.options.answers?.() ?? NO_PIECE_OUT
          this.live.send({ kind: 'back', clock: count(body.clock) ? body.clock : 0, mainClock: this.now(), ...piece }, from)
        }
        return true
      case 'back': {
        if (from !== this.attachedTo) return false
        this.unanswered = 0
        const tripMs = count(body.clock) ? this.now() - body.clock : -1
        if (tripMs < 0 || !count(body.mainClock)) return false
        // The answer was made halfway through the trip, as near as can be known.
        this.samples = [...this.samples, { tripMs, offsetMs: body.mainClock - (body.clock + tripMs / 2) }].slice(-CLOCK_SAMPLES)
        return false
      }
      default:
        return false
    }
  }

  private meet(id: string): Known {
    const other: Known = {
      id,
      facts: null,
      run: null,
      since: 0,
      factsRev: -1,
      claimRev: -1,
      claimedAt: null,
      claimPending: false,
      sock: null,
      sockAt: 0,
      closedSock: null,
      here: true,
      heardAt: this.now(),
      goneAt: null,
      remote: false,
    }
    this.known.set(id, other)
    return other
  }

  /**
   * Takes what a station said of itself. Of two things heard out of order the
   * later count holds; what a run before this one said late is not heard.
   * `toAll` is a message every station got, whose stamp is the time of a
   * claim made without one.
   */
  private learn(
    other: Known,
    at: number,
    said: Pick<StationFacts, 'run' | 'rev' | 'plays' | 'claimedAt'>,
    facts: StationFacts | null,
    toAll: boolean,
  ): void {
    if (said.run !== other.run) {
      if (other.run !== null && at < other.since) return
      other.run = said.run
      other.since = at
      other.factsRev = -1
      other.claimRev = -1
    }
    if (facts && said.rev >= other.factsRev) {
      other.facts = facts
      other.factsRev = said.rev
    }
    if (said.rev > other.claimRev) {
      other.claimRev = said.rev
      other.claimedAt = !said.plays ? null : (said.claimedAt ?? (toAll ? at : null))
      other.claimPending = said.plays && other.claimedAt === null
    } else if (said.rev === other.claimRev && other.claimPending && said.plays && said.claimedAt !== null) {
      other.claimedAt = said.claimedAt
      other.claimPending = false
    }
    if (this.plays(other) || this.apart(other)) this.lose(other)
  }

  /** `here`, to the station that said `hello`. */
  private answer(to: string): void {
    const wire = this.onLine
    if (!wire) return
    if (this.claim === 'pending') this.owed = true
    wire.send({ kind: 'here', ...this.facts() }, to)
  }

  /** A station is not on the line any more. What it claimed is kept for thirty seconds. */
  private went(other: Known): void {
    if (!other.here) return
    other.here = false
    other.goneAt = this.now()
    this.lose(other)
  }

  /** A station is this one's remote no longer. */
  private lose(other: Known): void {
    if (!other.remote) return
    other.remote = false
    this.events.push(() => {
      for (const listener of [...this.lostListeners]) listener(other.id)
    })
  }

  // What follows ----------------------------------------------------------------------

  /** Every claim held, this station's too, the earliest first. */
  private claims(): { id: string; at: number }[] {
    const claims: { id: string; at: number }[] = []
    if (typeof this.claim === 'number') claims.push({ id: this.page.id, at: this.claim })
    for (const other of this.known.values()) if (other.claimedAt !== null) claims.push({ id: other.id, at: other.claimedAt })
    return claims.sort((a, b) => (before(a, b) ? -1 : 1))
  }

  /** The playing station with the earliest claim that is not this one. */
  private otherMain(): Known | null {
    const first = this.claims().find((claim) => claim.id !== this.page.id)
    return first ? (this.known.get(first.id) ?? null) : null
  }

  private pairs(other: Known): boolean {
    return other.facts !== null && other.facts.compat === this.compat
  }

  /** Whether a station has said it carries another compatibility number. One that has not said who it is yet is not known to. */
  private apart(other: Known): boolean {
    return other.facts !== null && other.facts.compat !== this.compat
  }

  /** Plays, with a claim: said to all, and stamped by the server on its way back. */
  private play(byDefault: boolean): void {
    this.mode = 'playing'
    this.undecided = false
    this.byDefault = byDefault
    this.attachedTo = null
    if (this.claim !== null) return
    const wire = this.onLine
    if (!wire) return
    this.claim = 'pending'
    this.rev += 1
    this.stampRev = this.rev
    wire.send({ kind: 'claim', run: this.run, rev: this.rev, claimedAt: null })
  }

  /** Gives the claim up, when one is held. */
  private giveUp(): void {
    if (this.claim === null) return
    this.claim = null
    this.owed = false
    // Its remotes follow another station from here on.
    for (const other of this.known.values()) other.remote = false
    this.persist()
    const wire = this.onLine
    if (!wire) return
    this.rev += 1
    wire.send({ kind: 'yield', run: this.run, rev: this.rev })
  }

  private attach(main: Known): void {
    this.mode = 'remote'
    this.undecided = false
    this.attachedTo = main.id
    this.unanswered = 0
    this.samples = []
    this.beat()
  }

  /** Asks the main station whether it is there, and says what this station holds of the piece. */
  private beat(): void {
    const wire = this.onLine
    const mine = this.attached()
    // A main station that came back with another number is not this station's to follow, and is not asked.
    if (this.mode !== 'remote' || this.attachedTo === null || !wire || (mine && this.apart(mine))) return
    const holds = this.options.holds?.() ?? NO_PIECE_HELD
    wire.send({ kind: 'beat', clock: this.now(), epoch: holds.epoch, seq: holds.seq }, this.attachedTo)
    this.unanswered += 1
  }

  /** Brings this station in line with what it now knows, and tells whoever listens. */
  private settle(): void {
    if (this.closed) return
    const now = this.now()
    for (const other of [...this.known.values()]) {
      if (other.here && other.remote && now >= this.silentAt(other)) this.went(other)
      if (!other.here && other.goneAt !== null && now - other.goneAt >= CLAIM_KEPT_MS) this.known.delete(other.id)
    }
    const main = this.otherMain()
    const paired = main && this.pairs(main) ? main : null
    if (this.mode === 'offered' && !paired) {
      // The main station went before the answer. A browser remembered as a remote goes on without one, and any other plays.
      if (this.choice === 'control') this.mode = 'unclaimed'
      else this.play(true)
    } else if (this.mode === 'unclaimed' && paired) {
      // It was told to be a remote, and takes the main station's piece unasked only if nothing was done on its own.
      if (this.wasPressed) this.mode = 'offered'
      else this.attach(paired)
    } else if (this.mode === 'playing' && paired && this.cameLate(paired)) {
      // It took the main role because nobody answered in time. Someone was there: the question it was not asked, once.
      this.askedLate = true
      this.giveUp()
      this.mode = 'offered'
    } else if (this.mode === 'remote') {
      const mine = this.attached()
      if (!mine || !this.plays(mine)) {
        // Its main station entered control mode, or has been gone too long: the next one, when there is one.
        const from = mine ? this.entry(mine) : null
        this.attachedTo = null
        if (paired) {
          this.attach(paired)
          const move: RosterMove = { from, to: this.entry(paired) }
          this.events.push(() => {
            for (const listener of [...this.moveListeners]) listener(move)
          })
        }
      }
    }
    this.sweepLater()
    this.changed()
    // Told last, so that a listener reads the roster as it now is.
    const events = this.events
    this.events = []
    for (const tell of events) tell()
  }

  /** When a remote that says nothing more is dropped. A station whose own line is down hears nobody, and drops nobody for it. */
  private silentAt(remote: Known): number {
    return this.lineStatus === 'on' ? Math.max(remote.heardAt, this.confirmedAt) + REMOTE_SILENT_MS : Infinity
  }

  /** Whether this station plays by default and has not been asked, and `main` claimed before it. */
  private cameLate(main: Known): boolean {
    if (!this.byDefault || this.askedLate || typeof this.claim !== 'number' || main.claimedAt === null) return false
    return before({ id: main.id, at: main.claimedAt }, { id: this.page.id, at: this.claim })
  }

  /** Looks again when the next claim kept for a station that went runs out, or the next silent remote is due to be dropped. */
  private sweepLater(): void {
    if (this.sweepTimer !== null) clearTimeout(this.sweepTimer)
    this.sweepTimer = null
    let next = Infinity
    for (const other of this.known.values()) {
      if (!other.here && other.goneAt !== null) next = Math.min(next, other.goneAt + CLAIM_KEPT_MS)
      if (other.here && other.remote) next = Math.min(next, this.silentAt(other))
    }
    if (next === Infinity) return
    this.sweepTimer = setTimeout(() => {
      this.sweepTimer = null
      this.settle()
    }, Math.max(0, next - this.now()))
  }

  private awaitLine(): void {
    if (this.noLineTimer !== null) clearTimeout(this.noLineTimer)
    this.noLineTimer = setTimeout(() => {
      this.noLineTimer = null
      this.noLine()
    }, ROSTER_NO_LINE_MS)
  }

  /** No line in time: the page plays on its own, as it would with no stations. What it is among them waits for the line. */
  private noLine(): void {
    if (this.subscribed || this.mode !== 'looking') return
    this.mode = 'playing'
    this.undecided = true
    this.settle()
  }

  /** Every four seconds: the page notes that it is on the line, and a remote asks after its main station. */
  private tick(): void {
    if (this.closed) return
    if (this.lineStatus === 'on') {
      this.lastOnAt = this.lastHeardAt()
      this.persist()
      const mine = this.attached()
      if (mine && this.unanswered >= BEATS_UNANSWERED) this.went(mine)
      this.beat()
    }
    this.settle()
  }

  /** The page is shown again, or the browser is back on the network. */
  private wake(): void {
    if (this.closed || !this.line) return
    if (this.lineStatus === 'connecting') this.options.reopen?.()
    // A phone that slept measured its clock before it did.
    this.samples = []
    this.unanswered = 0
    this.beat()
  }

  /**
   * This page is a copy of another: a duplicated tab starts with the first
   * page's id and claim. It becomes a station of its own, with nothing kept,
   * and starts over on a line of its own.
   */
  private rename(): void {
    this.disconnect()
    if (this.waitTimer !== null) clearTimeout(this.waitTimer)
    this.waitTimer = null
    this.page = { id: newStationId(), claimedAt: null, seenAt: null, choice: null }
    storeStationPage(this.options.session, this.page)
    this.mode = 'looking'
    this.claim = null
    this.owed = false
    this.attachedTo = null
    this.undecided = false
    this.byDefault = false
    this.subscribed = false
    this.lastOnAt = null
    this.unanswered = 0
    this.samples = []
    this.known.clear()
    this.awaitLine()
    this.connect()
  }

  private persist(): void {
    // Until the line is confirmed the page still holds what the page before it kept.
    if (this.subscribed) {
      this.page.claimedAt = this.claimedAt
      this.page.seenAt = this.lastOnAt
    }
    storeStationPage(this.options.session, this.page)
  }

  // What the page reads -----------------------------------------------------------------

  private role(): StationRole {
    switch (this.mode) {
      case 'looking':
        return 'looking'
      case 'offered':
        return 'offered'
      case 'unclaimed':
        return 'alone-unclaimed'
      case 'playing': {
        if (this.claim === null) return 'alone'
        const first = this.claims()[0]
        if (this.claim === 'pending') return first ? 'alone' : 'main'
        return first.id === this.page.id ? 'main' : 'alone'
      }
      case 'remote': {
        if (this.lineStatus === 'refused') return 'signed-out'
        const mine = this.attached()
        return mine && mine.here && this.pairs(mine) ? 'remote' : 'waiting'
      }
    }
  }

  private entry(other: Known): RosterStation {
    const facts = other.facts
    const pairs = this.pairs(other)
    return {
      id: other.id,
      self: false,
      name: facts?.name ?? '',
      kind: facts?.stationKind ?? '',
      build: facts?.build ?? '',
      compat: facts?.compat ?? 0,
      plays: this.plays(other),
      claimedAt: other.claimedAt,
      here: other.here,
      remote: other.remote,
      engineReady: facts?.engineReady ?? false,
      packs: facts?.packs ?? [],
      library: facts?.library ?? false,
      pairs,
      older: pairs || !facts ? null : facts.compat < this.compat ? 'that' : 'this',
    }
  }

  private picture(): RosterSnapshot {
    const self: RosterStation = {
      id: this.page.id,
      self: true,
      name: this.about.name,
      kind: this.about.kind,
      build: this.about.build,
      compat: this.compat,
      plays: this.claim !== null,
      claimedAt: this.claimedAt,
      here: this.lineStatus === 'on',
      remote: false,
      engineReady: this.about.engineReady,
      packs: this.about.packs,
      library: this.about.library,
      pairs: true,
      older: null,
    }
    // A station is listed once it has said who it is, for as long as it is there or its claim is kept.
    const others = [...this.known.values()]
      .filter((other) => other.facts !== null && (other.here || other.claimedAt !== null))
      .map((other) => this.entry(other))
    const order = this.claims().map((claim) => claim.id)
    const place = (entry: RosterStation) => (order.includes(entry.id) ? order.indexOf(entry.id) : order.length)
    const stations = [self, ...others].sort(
      (a, b) => place(a) - place(b) || a.name.localeCompare(b.name) || (a.id < b.id ? -1 : a.id > b.id ? 1 : 0),
    )
    const mainId = this.mode === 'remote' ? this.attachedTo : (order[0] ?? null)
    return {
      role: this.role(),
      self,
      stations,
      main: stations.find((entry) => entry.id === mainId) ?? null,
      line: this.lineStatus,
      choice: this.choice,
    }
  }

  private changed(): void {
    const next = this.picture()
    const shown = JSON.stringify(next)
    if (shown === this.shown) return
    this.shown = shown
    this.current = next
    for (const listener of [...this.changeListeners]) listener()
  }
}
