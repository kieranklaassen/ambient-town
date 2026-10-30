// What a remote knows of the main station besides the piece: whether its
// timeline plays and where it is, what there is to undo, whether its audio
// runs, where the performance stands, which chord sounds, and the session.
//
// The main station says its status in named parts. Each part is said whole,
// to every remote, when it changes; all of them go with a piece sent whole,
// and to a remote that says it missed something (`need`: it is new, its line
// was down, or the wire found a gap). The transport part carries the main
// station's clock at the moment it was read, so a remote can run its playhead
// on from there, and is said again every two seconds while the timeline
// plays, which keeps a remote's playhead on the sound however the two clocks
// drift.
//
// The line hands messages over in no promised order, and a part comes by two
// ways (to all, and to one remote). So everything said carries a count, and a
// remote keeps of each part the one with the highest.
//
// A remote keeps one store for each part, outside React (`value-store.ts`).
// How far the timeline has run by now is worked out when it is asked for, on
// each frame by whoever draws the playhead, and is never a state of the page.
//
// With no remote following, nothing is said: a station on its own would
// otherwise put its transport on the relay every two seconds for nobody.

import type { AgentHost } from '@/agent/host'
import type { Arrangement, MainStation } from '@/pages/live/arrangement'
import type { MainPerformance } from '@/pages/live/perform'
import type { TransportState } from '@/pages/live/transport'
import type { AudioStatus } from '@/pages/live/use-audio-start'
import { createValueStore, type ReadableValue, type ValueStore } from '@/pages/live/value-store'
import { record } from './cable'
import type { RemoteCommands } from './commands'
import type { Arrival, Wire } from './wire'

/** How often the transport part is said again while the timeline plays. */
export const TRANSPORT_AGAIN_MS = 2000

/**
 * How far a playing timeline may be from where the last transport part put
 * it, in seconds, before the part counts as changed: more than this is a
 * seek, less is the grain of two clocks.
 */
const TRANSPORT_GRAIN_SEC = 0.05

/** The main station's timeline, and the moment it was read. */
export interface TransportPart {
  state: TransportState
  /** How long the timeline had run since Stop at `at`, in seconds, every pass of the loop counted in. */
  elapsedSec: number
  /** The counted pass of the loop: 0 the first time through. */
  pass: number
  /** How fast the timeline runs against its own speed: 1 unless a hand rides the tape. */
  rate: number
  /** Whether the loop is on. */
  loop: boolean
  /** The main station's clock when this was read, in milliseconds. */
  at: number
}

/** The timeline as the main station reads it: a transport part before it has its moment. */
export type TransportReading = Omit<TransportPart, 'at'>

/** Whether the one history, which the main station keeps, has a step to take back or to bring back. */
export interface UndoPart {
  canUndo: boolean
  canRedo: boolean
}

/** The main station's audio: `held` is an engine the browser keeps silent until that page is used. */
export interface AudioPart {
  started: boolean
  status: AudioStatus
  error: string | null
}

/** Where the performance stands on the main station, and the beats until what waits lands. The set itself is in the piece. */
export type PerformPart = MainPerformance

/** The chord loop as it sounds: whether it plays, which of the four sounds (-1 for none), and the one it stays on. */
export interface ChordsPart {
  playing: boolean
  step: number
  hold: number | null
}

/** The session on the main station's field: its name (null for one never saved), and whether it has changed since it was saved. */
export interface SessionPart {
  name: string | null
  unsaved: boolean
}

export interface StatusParts {
  transport: TransportPart
  undo: UndoPart
  audio: AudioPart
  perform: PerformPart
  chords: ChordsPart
  session: SessionPart
}

/** The parts there are, in the order they are said. */
const STATUS_PARTS = ['transport', 'undo', 'audio', 'perform', 'chords', 'session'] as const satisfies readonly (keyof StatusParts)[]

type PartName = keyof StatusParts

/**
 * How long the main station's timeline has run at `mainNow`, its clock in
 * milliseconds: what the part said, and while it plays what has run since. A
 * timeline that stands still, and one read without the main station's clock
 * (null), is where the part put it.
 */
export function elapsedAt(part: TransportPart, mainNow: number | null): number {
  if (part.state !== 'playing' || mainNow === null) return part.elapsedSec
  // Never before where it was said to be: this station's reading of that clock is a few milliseconds out.
  return part.elapsedSec + (Math.max(0, mainNow - part.at) / 1000) * part.rate
}

function same(a: unknown, b: unknown): boolean {
  return JSON.stringify(a) === JSON.stringify(b)
}

// The main station's side -----------------------------------------------------------

export interface MainStatusOptions {
  wire: Wire
  /** This station's id. */
  station: string
  /** The page as the agent's tools have it; null while it is still opening. */
  host: () => AgentHost | null
  /** Whether any remote follows this station. Nothing is said to all while none does. Always, when left out. */
  followed?: () => boolean
  /**
   * The timeline as it stands now, read off the transport itself. Left out,
   * it is read off the page's state, whose playhead is drawn frame by frame
   * and stands still in a tab the browser has put in the background: a main
   * station that is to be right while it is out of sight hands this in.
   */
  transport?: () => TransportReading
  /** This station's clock, in milliseconds: the one its answers to a remote's beat carry. */
  now?: () => number
}

/** The main station's side: reads its status off the page and says it to its remotes. */
export class MainStatus {
  private readonly options: MainStatusOptions
  private readonly now: () => number
  /** Each part as it was when it was last looked at for all: what every remote that follows has been told. */
  private readonly said = new Map<PartName, unknown>()
  /** The text each of those is compared by, so that a look at a part writes out only what the page has now. The timeline is compared by more than its text and has none. */
  private readonly saidText = new Map<PartName, string>()
  /** The count on what was said last. */
  private rev = 0
  private timer: ReturnType<typeof setTimeout> | null = null
  private closed = false
  private readonly stops: (() => void)[]

  constructor(options: MainStatusOptions) {
    this.options = options
    this.now = options.now ?? (() => Date.now())
    this.stops = [
      options.wire.onMessage((arrival) => this.read(arrival)),
      // The line is back: what was said while it was down, or as it went, may not have arrived.
      options.wire.line.onChange(() => {
        if (options.wire.line.status === 'on') this.say(null)
      }),
    ]
  }

  /**
   * The page says that something of its status may have changed. Each part
   * that did is said to every remote. Called as often as the page likes: a
   * part that says the same is not said again, and neither is a timeline that
   * has only run on as its last part said it would.
   */
  changed(): void {
    const parts = this.parts()
    if (!parts) return
    const changed: Partial<StatusParts> = {}
    for (const name of STATUS_PARTS) {
      if (this.stands(name, parts)) continue
      this.keep(name, parts)
      Object.assign(changed, { [name]: parts[name] })
    }
    this.again(parts)
    if (Object.keys(changed).length > 0 && this.heard()) this.send(changed)
  }

  /** Every part as it stands, with its count: what goes with a piece sent whole (the publisher's `status`). */
  all(): Record<string, unknown> {
    const parts = this.parts()
    if (!parts) return {}
    this.told(parts)
    this.again(parts)
    return { rev: (this.rev += 1), parts }
  }

  /** Lets go of the wire. Nothing is said after this. */
  close(): void {
    this.closed = true
    for (const stop of this.stops) stop()
    if (this.timer !== null) clearTimeout(this.timer)
    this.timer = null
  }

  private read({ from, body }: Arrival): void {
    // A remote says what it holds of the piece because it missed something: it may have missed a part too.
    if (body.kind === 'need' && from !== this.options.station) this.say(from)
  }

  /** Every part as the page has it now; null while there is no page to read. */
  private parts(): StatusParts | null {
    const host = this.closed ? null : this.options.host()
    if (!host) return null
    const state = host.state()
    const { canUndo, canRedo, loopEnabled } = host.arrangement.snapshot
    const { set: _inThePiece, ...perform } = host.perform.snapshot
    const transport: TransportReading = this.options.transport?.() ?? {
      state: state.transport,
      elapsedSec: state.elapsedSec,
      pass: state.pass,
      rate: state.tapeSpeed,
      loop: loopEnabled,
    }
    return {
      transport: { ...transport, at: this.now() },
      undo: { canUndo, canRedo },
      audio: { started: state.audio.started, status: state.audio.status, error: state.audio.error },
      perform: { ...perform, clock: host.perform.clock.get() },
      chords: { playing: state.chordsPlaying, step: state.chordStep, hold: state.chordHold },
      session: { name: state.session.current?.name ?? null, unsaved: state.session.unsaved },
    }
  }

  /** Whether a part says what it said when it was last looked at. */
  private stands(name: PartName, parts: StatusParts): boolean {
    if (!this.said.has(name)) return false
    if (name !== 'transport') return this.saidText.get(name) === JSON.stringify(parts[name])
    const { at: saidAt, elapsedSec: saidSec, ...was } = this.said.get(name) as TransportPart
    const { at, elapsedSec, ...is } = parts.transport
    if (!same(was, is)) return false
    if (is.state !== 'playing') return elapsedSec === saidSec
    // Every reading of a timeline that plays is another: it stands when it is where the last one put it by now.
    const expected = elapsedAt({ ...was, at: saidAt, elapsedSec: saidSec }, at)
    return Math.abs(elapsedSec - expected) <= TRANSPORT_GRAIN_SEC
  }

  /** Whether saying something to all reaches anyone. */
  private heard(): boolean {
    return this.options.wire.line.status === 'on' && (this.options.followed?.() ?? true)
  }

  private send(parts: Partial<StatusParts>, to?: string): void {
    this.options.wire.send({ kind: 'status', rev: (this.rev += 1), parts }, to)
  }

  /** Says every part: to one remote that asked, or with null to all. */
  private say(to: string | null): void {
    const parts = this.parts()
    if (!parts || this.options.wire.line.status !== 'on') return
    if (to !== null) {
      this.told(parts)
      this.send(parts, to)
    } else if (this.heard()) {
      for (const name of STATUS_PARTS) this.keep(name, parts)
      this.send(parts)
    }
    this.again(parts)
  }

  /**
   * A remote has been told every part. A part that was never looked at for
   * all is from here on what that remote was told: a change the page reports
   * later is one against this.
   */
  private told(parts: StatusParts): void {
    for (const name of STATUS_PARTS) if (!this.said.has(name)) this.keep(name, parts)
  }

  /** A part is from here on what was said of it. */
  private keep(name: PartName, parts: StatusParts): void {
    this.said.set(name, parts[name])
    if (name !== 'transport') this.saidText.set(name, JSON.stringify(parts[name]))
  }

  /** While the timeline plays and somebody follows, its part is said again in a while. */
  private again(parts: StatusParts): void {
    const due = parts.transport.state === 'playing' && (this.options.followed?.() ?? true)
    if (!due) {
      if (this.timer !== null) clearTimeout(this.timer)
      this.timer = null
      return
    }
    if (this.timer !== null) return
    this.timer = setTimeout(() => {
      this.timer = null
      const now = this.parts()
      if (!now) return
      if (now.transport.state === 'playing' && this.heard()) {
        this.said.set('transport', now.transport)
        this.send({ transport: now.transport })
      }
      this.again(now)
    }, TRANSPORT_AGAIN_MS)
  }
}

// A remote's side -------------------------------------------------------------------

function finite(value: unknown): value is number {
  return typeof value === 'number' && Number.isFinite(value)
}

function textOrNull(value: unknown): string | null {
  return typeof value === 'string' ? value : null
}

/** A record of numbers, as rides and dials are; what is not a number is left out. */
function amounts(value: unknown): Record<string, number> {
  return Object.fromEntries(Object.entries(record(value) ?? {}).filter((entry): entry is [string, number] => finite(entry[1])))
}

/** Each part as it is read off the line: null for what is not of its shape, which is then not taken. */
const READ: { [Name in PartName]: (value: unknown) => StatusParts[Name] | null } = {
  transport(value) {
    const { state, elapsedSec, pass, rate, loop, at } = record(value) ?? {}
    if (state !== 'playing' && state !== 'paused' && state !== 'stopped') return null
    if (!finite(elapsedSec) || !finite(pass) || !finite(rate) || !finite(at)) return null
    return { state, elapsedSec, pass, rate, loop: loop === true, at }
  },
  undo(value) {
    const part = record(value)
    return part && { canUndo: part.canUndo === true, canRedo: part.canRedo === true }
  },
  audio(value) {
    const { started, status, error } = record(value) ?? {}
    if (status !== 'starting' && status !== 'held' && status !== 'live' && status !== 'failed') return null
    return { started: started === true, status, error: textOrNull(error) }
  },
  perform(value) {
    const part = record(value)
    if (!part) return null
    const clock = record(part.clock) ?? {}
    return {
      scene: textOrNull(part.scene),
      queued: textOrNull(part.queued),
      rides: amounts(part.rides),
      queuedRides: amounts(part.queuedRides),
      dials: amounts(part.dials),
      following: part.following === true,
      performing: part.performing === true,
      live: part.live === true,
      clock: {
        queuedInBeats: finite(clock.queuedInBeats) ? clock.queuedInBeats : null,
        followInBeats: finite(clock.followInBeats) ? clock.followInBeats : null,
      },
    }
  },
  chords(value) {
    const { playing, step, hold } = record(value) ?? {}
    if (!finite(step)) return null
    return { playing: playing === true, step, hold: finite(hold) ? hold : null }
  },
  session(value) {
    const part = record(value)
    return part && { name: textOrNull(part.name), unsaved: part.unsaved === true }
  },
}

export interface RemoteStatusOptions {
  wire: Wire
  /** The id of the main station this remote is with; null while there is none. Only what that station says is heard. */
  main: () => string | null
  /**
   * How far the main station's clock is ahead of this station's, in
   * milliseconds; null while it is not known (the roster's `clockOffset`).
   * The last one known is held meanwhile.
   */
  clockOffset: () => number | null
  /** This remote's arrangement: told when what there is to undo on the main station changes, so its snapshot says so. */
  arrangement?: Pick<Arrangement, 'historyMoved'>
  /** This station's clock, in milliseconds. */
  now?: () => number
}

type Stores = { [Name in PartName]: ValueStore<StatusParts[Name] | null> }

/** A remote's side: one store for each part of the main station's status, null until that part has been heard. */
export class RemoteStatus {
  readonly transport: ReadableValue<TransportPart | null>
  readonly undo: ReadableValue<UndoPart | null>
  readonly audio: ReadableValue<AudioPart | null>
  readonly perform: ReadableValue<PerformPart | null>
  readonly chords: ReadableValue<ChordsPart | null>
  readonly session: ReadableValue<SessionPart | null>

  private readonly options: RemoteStatusOptions
  private readonly now: () => number
  private readonly stores: Stores = {
    transport: createValueStore<TransportPart | null>(null),
    undo: createValueStore<UndoPart | null>(null),
    audio: createValueStore<AudioPart | null>(null),
    perform: createValueStore<PerformPart | null>(null),
    chords: createValueStore<ChordsPart | null>(null),
    session: createValueStore<SessionPart | null>(null),
  }
  /** The station and the page load the parts held were said by. */
  private source: { station: string; run: string } | null = null
  /** The count each part held was said under. */
  private readonly revs = new Map<PartName, number>()
  /** The last offset of the main station's clock that was known. */
  private offset: number | null = null
  private closed = false
  private readonly stops: (() => void)[]

  constructor(options: RemoteStatusOptions) {
    this.options = options
    this.now = options.now ?? (() => Date.now())
    this.transport = this.stores.transport
    this.undo = this.stores.undo
    this.audio = this.stores.audio
    this.perform = this.stores.perform
    this.chords = this.stores.chords
    this.session = this.stores.session
    this.stops = [
      options.wire.onMessage((arrival) => this.read(arrival)),
      this.stores.undo.subscribe(() => options.arrangement?.historyMoved()),
    ]
  }

  /**
   * How long the main station's timeline has run by now, in seconds, every
   * pass counted in: for whoever draws the playhead, on each frame. While
   * the timeline plays it runs on from the last transport part by the main
   * station's clock. It stands where that part put it while the main
   * station's audio does not run (a playhead must not run ahead of a sound
   * that is not there), and while that clock has not been measured. Null
   * before any transport part has come.
   */
  elapsedSec(): number | null {
    const part = this.stores.transport.get()
    if (!part) return null
    const audio = this.stores.audio.get()
    return elapsedAt(part, audio && audio.status !== 'live' ? null : this.mainNow())
  }

  /** Lets go of the wire. The stores keep what they hold. */
  close(): void {
    this.closed = true
    for (const stop of this.stops) stop()
  }

  /** The main station's clock now, as near as this station knows it; null while it never has. */
  private mainNow(): number | null {
    this.offset = this.options.clockOffset() ?? this.offset
    return this.offset === null ? null : this.now() + this.offset
  }

  private read({ from, body }: Arrival): void {
    if (this.closed || from !== this.options.main()) return
    if (body.kind === 'status') {
      this.take(from, body.run, body.rev, body.parts)
    } else if (body.kind === 'snap') {
      const status = record(body.status)
      if (status) this.take(from, body.run, status.rev, status.parts)
    }
  }

  private take(station: string, run: string, rev: unknown, said: unknown): void {
    const parts = record(said)
    if (!finite(rev) || !parts) return
    if (this.source?.station !== station || this.source.run !== run) {
      // Another main station, or its page loaded again: what was held is not its status, and it counts from one.
      this.source = { station, run }
      this.revs.clear()
      this.offset = null
      for (const name of STATUS_PARTS) this.stores[name].set(null)
    }
    for (const name of STATUS_PARTS) {
      if (!(name in parts) || (this.revs.get(name) ?? 0) > rev) continue
      const part = READ[name](parts[name])
      if (!part) continue
      this.revs.set(name, rev)
      const store = this.stores[name] as ValueStore<unknown>
      // The same value for as long as it says the same: what draws from it is not drawn again.
      if (!same(store.get(), part)) store.set(part)
    }
  }
}

/**
 * The main station's one history as a remote has it: whether there is a step
 * to take back or bring back, from the status, and undo and redo pressed
 * here, sent as calls. What a follower's `history` takes.
 */
export function remoteHistory(
  status: Pick<RemoteStatus, 'undo'>,
  commands: Pick<RemoteCommands, 'call'>,
): Pick<MainStation, 'canUndo' | 'canRedo' | 'undo' | 'redo'> {
  return {
    get canUndo() {
      return status.undo.get()?.canUndo ?? false
    },
    get canRedo() {
      return status.undo.get()?.canRedo ?? false
    },
    undo: () => void commands.call('undo', {}),
    redo: () => void commands.call('redo', {}),
  }
}
