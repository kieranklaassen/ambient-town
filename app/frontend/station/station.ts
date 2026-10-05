// One station: everything a page has on the account's line, and what the
// page is among the stations because of it.
//
// A station owns the line's end, the wire and the roster. While it plays it
// also has what a main station needs: the publisher of its piece, its status,
// the commands it runs for its remotes, and the looks of its sounds. While it
// is in control mode it has what a remote needs instead: a follower of the
// main station's piece, the commands it sends, the status and the looks it is
// told. The roster says which of the two it is, and the parts are made and
// closed as that changes.
//
// Going into control mode costs the page its own piece and its engine, so it
// is done late and in one go. A station that is told to be a remote first asks
// the page whether its piece is ready to be put aside (a look at the account
// that began as the page opened has to end first), then asks the main station
// for its piece. Until that piece is whole in hand the page stays as it is:
// its own piece on the field, its own engine, its autosave running. Then, in
// the one turn the piece arrives in:
//
// 1. the page's own piece is put aside with its marks, in memory and in the
//    tab's storage (`OWN_PIECE_KEY`): another tab of the browser shares the
//    autosave, so that is not where it can be read back from;
// 2. the snapshot says `follows`, which is what the autosave and the saved
//    sessions hold still for;
// 3. the page stops what sounds, the snapshot says `engine` no more, and the
//    page takes its engine down;
// 4. the main station's piece goes onto the field, and the page clears what
//    it kept of the piece before.
//
// `follows` and `engine` are two switches. A browser remembered as a remote
// opens with no engine before it follows anything, so that it never builds
// one it would close a second later; and a station whose main station left
// before its piece came is silent on its own piece.
//
// Leaving is the same backwards: the follower lets go, the page's own piece
// comes back with its marks, the snapshot says so, the engine is switched on
// and what was kept in the tab is cleared. A socket the server turns away
// leaves by the same path, and so does closing the station, which is what a
// page does before it signs out.
//
// Nothing here is React. The page reads one snapshot (`snapshot`, `onChange`)
// and is asked for the little the station needs of it (`StationPage`).

import { parseScore, type Operation, type Score, type StorageLike } from '@kieranklaassen/live-mix'

import type { AgentHost } from '@/agent/host'
import { mainStationCheck } from '@/agent/station-routes'
import type { SoundLook } from '@/audio/sound-look'
import type { Arrangement, MainStation } from '@/pages/live/arrangement'
import { keptSessionLink, sessionLinkOf } from '@/pages/live/saved-sessions'
import type { PieceMarks } from '@/pages/live/saved-sessions-contract'
import type { ReadableValue } from '@/pages/live/value-store'
import { StationCable, type Line } from './cable'
import { MainCommands, RemoteCommands, type MainCommandsOptions } from './commands'
import { Follower, type FollowedPiece, type FollowerStatus } from './follower'
import { MainLooks, RemoteLooks } from './looks'
import { Publisher } from './publisher'
import {
  Roster,
  inControlMode,
  type ChooseResult,
  type RosterMove,
  type RosterOptions,
  type RosterSnapshot,
  type StationAbout,
} from './roster'
import type { StationChoice } from './station-storage'
import { MainStatus, RemoteStatus, remoteHistory, type MainStatusOptions } from './status'
import type { Wire } from './wire'

// The piece put aside ----------------------------------------------------------------

/** Where a tab keeps its own piece while it is a remote, in `sessionStorage`: a reload keeps it and another tab does not share it. */
export const OWN_PIECE_KEY = 'ambient-live.station.own'

/** A station's own piece as it was when it went into control mode, with its marks. */
export interface OwnPiece extends PieceMarks {
  /** The piece in its saved form (`Arrangement.serialize`). */
  piece: string
}

/**
 * The piece this tab put aside, or null when it kept none or it cannot be
 * read. A page that finds one opens on it: it is this station's own piece,
 * where the browser's autosave may by now be another tab's.
 */
export function readOwnPiece(session: StorageLike | null): OwnPiece | null {
  try {
    const kept = JSON.parse(session?.getItem(OWN_PIECE_KEY) ?? 'null') as Partial<Record<keyof OwnPiece, unknown>> | null
    if (!kept || typeof kept.piece !== 'string') return null
    // Not a piece this build can open: as good as none.
    parseScore(kept.piece)
    // Read as the link itself is read where the page keeps it.
    return { piece: kept.piece, link: sessionLinkOf(kept.link), saved: kept.saved === true }
  } catch {
    return null
  }
}

function storeOwnPiece(session: StorageLike | null, own: OwnPiece | null): void {
  try {
    // The link goes in as it does where the page keeps it: a page of an earlier build may open on this piece.
    if (own) session?.setItem(OWN_PIECE_KEY, JSON.stringify({ ...own, link: own.link && keptSessionLink(own.link) }))
    else session?.removeItem(OWN_PIECE_KEY)
  } catch {
    // Full or blocked: the piece is kept for as long as the page is. One put aside earlier is not this one.
    try {
      session?.removeItem(OWN_PIECE_KEY)
    } catch {
      // Blocked.
    }
  }
}

/**
 * Forgets the piece this tab put aside. For the page, when it has written the
 * piece on its field to the browser: from then on that is the newer of the two.
 */
export function forgetOwnPiece(session: StorageLike | null): void {
  storeOwnPiece(session, null)
}

// What the station is handed ---------------------------------------------------------

/** The account's line as a page opens it: the Rails page's own cable, the one the Mac app's shell names, or the tests' line. */
export interface StationLine {
  /** Opens this page's end of the line as the station named, and closes the end it opened before. */
  join(station: string): Line
  /** Opens the line's socket again now, where the line would wait before it tries. */
  reopen?(): void
  /** Closes the end that is open. */
  close?(): void
}

/** The line on the server's cable at `url` (`wss://…/cable`), on the browser's own socket. */
export function cableLine(url: string): StationLine {
  let cable: StationCable | null = null
  return {
    join(station) {
      cable?.close()
      cable = new StationCable({ url, station })
      cable.open()
      return cable
    },
    reopen() {
      cable?.close()
      cable?.open()
    },
    close() {
      cable?.close()
      cable = null
    },
  }
}

/** What a station asks of its page. Each is called from outside React. */
export interface StationPage {
  /**
   * Resolves once the page's own piece may be put aside: a look at the
   * account that is still out has ended (it may bring another piece), and a
   * take being recorded has been stopped. Asked when the station is told to
   * be a remote, before it asks the main station for its piece.
   */
  ready(): Promise<void>
  /** The page's own piece as it stands, with its marks. What is still owed to the autosave is written first. */
  own(): OwnPiece
  /**
   * Another piece takes the field: the page stops what sounds, runs `place`,
   * which puts the piece there, and then clears what it kept of the piece
   * before (what is selected, what is proposed). Called as the station enters
   * control mode and for each piece the main station sends whole after that.
   */
  swap(place: () => void): void
  /** Puts the page's own piece back on the field with its marks, as opening a session does. Throws when it cannot. */
  restore(own: OwnPiece): void
}

export interface StationOptions extends Pick<RosterOptions, 'about' | 'local' | 'now' | 'run' | 'compat' | 'wakes'> {
  line: StationLine
  /** The page's arrangement. */
  arrangement: Arrangement
  /** The page as the agent's tools have it, for what a remote presses and for the status; null while it is still opening. */
  host: () => AgentHost | null
  page: StationPage
  /** The tab's storage: the station's id and claim, and its own piece while it is a remote. */
  session: StorageLike | null
  /** What each sound this page has decoded looks like, by the sound's id. A station that plays says the ones of its piece to its remotes. */
  looks: ReadableValue<ReadonlyMap<number, SoundLook>>
  /** The timeline as it stands, read off the transport itself (`MainStatusOptions.transport`). */
  transport?: MainStatusOptions['transport']
  /** Whether a tool may be run here for a remote. The routes table's answer (`mainStationCheck`) when left out. */
  check?: MainCommandsOptions['check']
}

/** What a remote has of its main station, for whoever presses, draws and reads on it. */
export interface StationRemote {
  /** Sends what is pressed here to the main station. */
  commands: RemoteCommands
  /** The main station's status, a store for each part. */
  status: RemoteStatus
  /** What each sound of the piece looks like, as the main station said it, by the sound's id. */
  looks: ReadableValue<ReadonlyMap<number, SoundLook>>
  /** The follower of the main station now followed. Another one, in another `StationRemote`, when the main station is another. */
  follower: Follower
}

/**
 * How the follower stands, as the station's picture has it: without the
 * count of edits not answered yet (`FollowerStatus.pending`), which moves
 * with every edit and its answer and is read off the follower itself.
 */
export type PieceStatus = Omit<FollowerStatus, 'pending'>

/** One page's view of the stations and of itself among them. A new object only when something in it changed. */
export interface StationSnapshot extends RosterSnapshot {
  /**
   * The field holds the main station's piece, and this station's own is put
   * aside. From the turn it turns true to the turn it turns false, nothing
   * writes the autosave and nothing reads or writes the saved sessions.
   */
  follows: boolean
  /** The page is to have an audio engine. False on a remote, and on a browser remembered as one until it has decided what it is. */
  engine: boolean
  /** How the follower stands, from the moment the main station is asked for its piece; null on a station that plays. */
  piece: PieceStatus | null
  /** What a remote works with. Null until the main station's piece is on the field. */
  remote: StationRemote | null
}

/** The parts of a station that plays. */
interface Playing {
  publisher: Publisher
  status: MainStatus
  commands: MainCommands
  looks: MainLooks
}

/** The parts of a station in control mode. */
interface Controlling {
  wire: Wire
  /** What the snapshot shows of them. */
  remote: StationRemote
  looks: RemoteLooks
  /** The id of the station the follower follows. */
  main: string
  stop: () => void
}

/** One page's station. `start` opens the line; `close` leaves control mode and lets go of everything. */
export class Station {
  private readonly options: StationOptions
  private readonly roster: Roster
  private readonly arrangement: Arrangement
  private readonly listeners = new Set<() => void>()
  private stops: (() => void)[] = []
  /** The wire the parts are on. */
  private on: Wire | null = null
  private playing: Playing | null = null
  private controlling: Controlling | null = null
  /** The page has been asked whether its piece is ready to be put aside, and has not answered. */
  private asking = false
  private follows = false
  private engine: boolean
  /** This station's own piece while the main station's is on the field. */
  private own: OwnPiece | null = null
  /** The main station the follower hands its edits to, as the follower gave it. */
  private followed: MainStation | null = null
  /** The epoch of the main station's piece on the field: one of another epoch is another piece. */
  private epoch: string | null = null
  /** True while what the main station made of the piece is being put on the field: that is no edit made here. */
  private arriving = false
  /** The piece as it was before the first edit made here while the main station was gone, until it is put back. */
  private before: Score | null = null
  private current: StationSnapshot
  /** The piece status last shown and the follower it is of: another object only for another follower, or when something it says has changed. */
  private pieceShown: { follower: Follower; status: PieceStatus } | null = null
  /** The roster's snapshot the one shown was made from. */
  private shown: RosterSnapshot | null = null
  private closed = false

  /**
   * What the follower is given in place of the arrangement. It says when the
   * main station's piece is first whole in hand, which is when this station
   * enters control mode, and it is where the arrangement starts and stops
   * following.
   */
  private readonly piece: FollowedPiece

  constructor(options: StationOptions) {
    this.options = options
    this.arrangement = options.arrangement
    this.roster = new Roster({
      join: (station) => options.line.join(station),
      reopen: () => options.line.reopen?.(),
      about: options.about,
      local: options.local,
      session: options.session,
      holds: () => this.controlling?.remote.follower.holds() ?? null,
      answers: () => this.playing?.publisher.stands() ?? null,
      now: options.now,
      ...(options.run ? { run: options.run } : {}),
      compat: options.compat,
      wakes: options.wakes,
    })
    // A browser remembered as a remote builds no engine before it knows what it is.
    this.engine = this.roster.snapshot.choice !== 'control'
    const { arrangement } = this
    this.piece = {
      follow: (main) => {
        this.followed = main && this.whileThere(main)
        if (this.follows) arrangement.follow(this.followed)
      },
      adopt: (score) => this.adopt(score),
      applyForeign: (op: Operation) => this.arrive(() => arrangement.applyForeign(op)),
      rebuild: (confirmed, pending) => this.arrive(() => arrangement.rebuild(confirmed, pending)),
      get gestureOpen() {
        return arrangement.gestureOpen
      },
    }
    this.current = this.picture()
  }

  /** The wire this station talks on, for what else a page says to the other stations. Null before `start`. */
  get wire(): Wire | null {
    return this.roster.wire
  }

  /** Stable between changes, so it can back `useSyncExternalStore`. */
  get snapshot(): StationSnapshot {
    return this.current
  }

  onChange(listener: () => void): () => void {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  /** Calls `listener` when this remote starts following another main station than the one it was with. */
  onMoved(listener: (move: RosterMove) => void): () => void {
    return this.roster.onMoved(listener)
  }

  /** Opens the line and begins. */
  start(): void {
    if (this.closed || this.stops.length > 0) return
    this.stops = [
      this.roster.onChange(() => this.settle()),
      this.arrangement.document.onChange((change) => this.edited(change.previous)),
    ]
    this.roster.start()
    this.settle()
  }

  /**
   * Leaves control mode when the station is in it, so that the page has its
   * own piece and its engine, and lets go of the line and of every part. What
   * the browser remembers of the choice stays: a page that signs in again
   * finds the main station as before.
   */
  close(): void {
    if (this.closed) return
    this.endPlaying()
    this.endControlling()
    if (this.follows) this.comeBack()
    this.closed = true
    for (const stop of this.stops) stop()
    this.stops = []
    this.roster.close()
    this.options.line.close?.()
  }

  /** The answer to the offer, or the switch: Control mode or Play here (the roster's `choose`). */
  choose(choice: StationChoice, how: { remember?: boolean } = {}): ChooseResult {
    return this.roster.choose(choice, how)
  }

  /** The page says that something was pressed on it. A browser remembered as a remote is then asked before its piece is put aside. */
  pressed(): void {
    this.roster.pressed()
  }

  /** The page says what has changed of what it told at the start: its engine, the packs and the Library it can play. */
  tell(about: Partial<StationAbout>): void {
    this.roster.tell(about)
  }

  /**
   * The page says that something of its status may have changed: its state,
   * its arrangement, its performance. A main station says each part that did
   * to its remotes. Called as often as the page likes.
   */
  changed(): void {
    this.playing?.status.changed()
  }

  // What the station is --------------------------------------------------------------

  /** Brings the parts, the piece and the switches in line with what the roster now says. */
  private settle(): void {
    if (this.closed) return
    const { role } = this.roster.snapshot
    const wire = this.roster.wire
    if (wire !== this.on) {
      // A duplicated tab took an id of its own, and a wire with it: nothing made on the first one hears anything more.
      this.endPlaying()
      this.endControlling()
      this.on = wire
    }
    if (inControlMode(role)) {
      this.endPlaying()
      this.control()
    } else {
      this.endControlling()
      if (this.follows) this.comeBack()
      // Still looking, it is whatever it was: a browser remembered as a remote has no engine yet.
      if (role !== 'looking') {
        this.engine = true
        // A station the server turned away has nobody to play for.
        if (role !== 'signed-out') this.play()
      }
    }
    this.publish()
  }

  /** Makes what a station that plays has on the line, when it has none of it. */
  private play(): void {
    const { on: wire, roster, arrangement, options } = this
    if (!wire || this.playing) return
    const station = roster.station
    const followed = () => roster.snapshot.stations.some((other) => other.remote)
    const status = new MainStatus({
      wire,
      station,
      host: options.host,
      followed,
      ...(options.transport ? { transport: options.transport } : {}),
      now: options.now,
    })
    const publisher = new Publisher({ wire, arrangement, station, run: roster.run, status: () => status.all() })
    const commands = new MainCommands({
      wire,
      station,
      host: options.host,
      // Only a station that is on the line and is this one's remote has anything run here.
      name: (id) => {
        const other = roster.snapshot.stations.find((entry) => entry.id === id)
        return other && other.here && other.remote ? other.name : null
      },
      onRemoteLost: (listener) => roster.onRemoteLost(listener),
      retract: (from, run, n) => publisher.retract(from, run, n),
      check: options.check ?? mainStationCheck,
      now: options.now,
    })
    const looks = new MainLooks({
      wire,
      station,
      epoch: () => publisher.epoch,
      sounds: () =>
        arrangement.score.sources.flatMap((source) => {
          const sampleId = Number(source.id)
          const look = options.looks.get().get(sampleId)
          return look ? [{ sampleId, look }] : []
        }),
      watch: (listener) => {
        const decoded = options.looks.subscribe(listener)
        const piece = arrangement.onChange(listener)
        return () => {
          decoded()
          piece()
        }
      },
      followed,
    })
    this.playing = { publisher, status, commands, looks }
  }

  private endPlaying(): void {
    const playing = this.playing
    if (!playing) return
    this.playing = null
    playing.commands.close()
    playing.looks.close()
    playing.status.close()
    playing.publisher.close()
  }

  /** Makes what a remote has on the line, once the page says its piece is ready to be put aside. */
  private control(): void {
    const { controlling } = this
    if (controlling) {
      // It follows another station now: that one's piece is asked for, and the one on the field stays until it comes.
      // With no main station at all the piece held stays too.
      const main = this.roster.snapshot.main?.id ?? controlling.main
      if (main !== controlling.main) this.attach(controlling, main)
      return
    }
    if (this.asking) return
    this.asking = true
    const ready = () => {
      this.asking = false
      if (this.closed) return
      const { role, main } = this.roster.snapshot
      const wire = this.roster.wire
      // It plays again, or its main station is gone for good, by now: the next change of the roster asks again.
      if (!inControlMode(role) || !main || !wire || this.controlling) return
      this.begin(wire, main.id)
      this.publish()
    }
    void this.options.page.ready().then(ready, ready)
  }

  private begin(wire: Wire, main: string): void {
    const { roster, arrangement, options } = this
    /** The main station this remote is with, there or gone. */
    const mine = () => {
      const { role, main } = roster.snapshot
      return inControlMode(role) && main ? main : null
    }
    const commands = new RemoteCommands({
      wire,
      run: roster.run,
      // A main station that is gone is sent nothing.
      main: () => {
        const { role, main } = roster.snapshot
        return role === 'remote' && main ? { id: main.id, name: main.name } : null
      },
      watch: (listener) => roster.onChange(listener),
      clockOffset: () => roster.clockOffset(),
      now: options.now,
    })
    const status = new RemoteStatus({
      wire,
      main: () => mine()?.id ?? null,
      clockOffset: () => roster.clockOffset(),
      arrangement,
      now: options.now,
    })
    // The ids of the piece's sources, listed again only when the piece has other sources: every look is asked about on every change.
    let listed: { sources: Score['sources']; ids: ReadonlySet<string> } | null = null
    const has = (sampleId: number): boolean => {
      const { sources } = arrangement.score
      if (listed?.sources !== sources) listed = { sources, ids: new Set(sources.map((source) => source.id)) }
      return listed.ids.has(String(sampleId))
    }
    // No later than the follower: the looks are sent in answer to the follower's first word.
    const looks = new RemoteLooks({
      wire,
      main: () => mine()?.id ?? null,
      has,
      epoch: () => this.controlling?.remote.follower.holds().epoch ?? null,
      watch: (listener) => arrangement.onChange(listener),
    })
    const follower = this.newFollower(wire, main, status, commands)
    this.controlling = {
      wire,
      looks,
      remote: { commands, status, looks: looks.looks, follower },
      main,
      stop: follower.onChange(() => this.publish()),
    }
  }

  /** A follower of the main station named, on what this remote already has of the line. */
  private newFollower(wire: Wire, main: string, status: RemoteStatus, commands: RemoteCommands): Follower {
    const { roster } = this
    return new Follower({
      wire,
      arrangement: this.piece,
      station: roster.station,
      run: roster.run,
      main,
      history: remoteHistory(status, commands),
    })
  }

  /** Follows the main station named: with a follower of its own, in place of the one there was. */
  private attach(controlling: Controlling, main: string): void {
    const { commands, status } = controlling.remote
    controlling.stop()
    controlling.remote.follower.close()
    const follower = this.newFollower(controlling.wire, main, status, commands)
    controlling.main = main
    // Another object for another follower: whoever reads the snapshot is told.
    controlling.remote = { ...controlling.remote, follower }
    controlling.stop = follower.onChange(() => this.publish())
  }

  private endControlling(): void {
    const controlling = this.controlling
    if (!controlling) return
    this.controlling = null
    this.pieceShown = null
    controlling.stop()
    controlling.remote.commands.close()
    controlling.remote.status.close()
    controlling.looks.close()
    // The arrangement follows nobody from here on.
    controlling.remote.follower.close()
  }

  // The piece ------------------------------------------------------------------------

  /** The follower has the main station's piece whole. */
  private adopt(score: Score): void {
    const epoch = this.controlling?.remote.follower.holds().epoch ?? null
    const place = () => this.arrangement.adopt(score)
    if (!this.follows) {
      this.enter(place)
    } else if (epoch === this.epoch) {
      // The piece that is on the field, made again as the main station has it.
      this.arrive(() => this.arrangement.adopt(score, true))
    } else {
      // Another piece of the main station's (its page loaded again, it opened a session) or another main station's.
      this.before = null
      this.arrive(() => this.options.page.swap(place))
    }
    this.epoch = epoch
  }

  /** Runs what puts a piece on the field that is no edit made here: the main station's word, or this station's own piece coming back. */
  private arrive(place: () => void): void {
    const was = this.arriving
    this.arriving = true
    try {
      place()
    } finally {
      this.arriving = was
    }
  }

  /** Whether this remote's main station is gone: it then keeps the piece as it is. */
  private waiting(): boolean {
    return this.follows && this.roster.snapshot.role === 'waiting'
  }

  /**
   * The main station as the arrangement follows it. While it is gone nothing
   * made here is handed to the follower, which would keep it and send it when
   * the main station is back: a remote that waits takes no edits.
   */
  private whileThere(main: MainStation): MainStation {
    const waiting = () => this.waiting()
    return {
      get canUndo() {
        return main.canUndo
      },
      get canRedo() {
        return main.canRedo
      },
      undo: () => main.undo(),
      redo: () => main.redo(),
      edited: (edit) => {
        if (!waiting()) main.edited(edit)
      },
    }
  }

  /**
   * The piece on the field changed. An edit made here while the main station
   * is gone is taken out again at the end of the turn, when whoever made it
   * has finished: one press can be several edits, each made on the one before.
   */
  private edited(previous: Score): void {
    if (this.arriving || this.before || !this.waiting()) return
    this.before = previous
    queueMicrotask(() => {
      const before = this.before
      this.before = null
      if (before && this.follows) this.arrive(() => this.arrangement.rebuild(before, []))
    })
  }

  /** The main station's piece is whole in hand for the first time: this station's own is put aside, and that one takes the field. */
  private enter(place: () => void): void {
    const { page, session } = this.options
    const own = page.own()
    this.own = own
    storeOwnPiece(session, own)
    // From here the autosave and the saved sessions hold still.
    this.follows = true
    this.publish()
    this.arrive(() =>
      page.swap(() => {
        // With what sounds stopped, the engine goes: none of its own amendments to the piece can reach the main station's.
        this.engine = false
        this.publish()
        this.arrangement.follow(this.followed)
        place()
      }),
    )
  }

  /** Out of control mode: this station's own piece is back on the field as it was, and its engine is switched on. */
  private comeBack(): void {
    const own = this.own
    this.epoch = null
    this.before = null
    // Still held still: neither the autosave nor the saved sessions take the piece coming back for a change.
    if (own) this.arrive(() => this.options.page.restore(own))
    this.own = null
    this.follows = false
    this.engine = true
    this.publish()
    storeOwnPiece(this.options.session, null)
  }

  // What the page reads --------------------------------------------------------------

  private picture(): StationSnapshot {
    const controlling = this.controlling
    return {
      ...this.roster.snapshot,
      follows: this.follows,
      engine: this.engine,
      piece: controlling ? this.pieceStatus(controlling.remote.follower) : null,
      remote: controlling && this.follows ? controlling.remote : null,
    }
  }

  private pieceStatus(follower: Follower): PieceStatus {
    const { state, refused, mismatches } = follower.status
    const was = this.pieceShown
    if (was?.follower === follower && was.status.state === state && was.status.refused === refused && was.status.mismatches === mismatches) {
      return was.status
    }
    this.pieceShown = { follower, status: { state, refused, mismatches } }
    return this.pieceShown.status
  }

  private publish(): void {
    const next = this.picture()
    const was = this.current
    const roster = this.roster.snapshot
    if (
      this.shown === roster &&
      next.follows === was.follows &&
      next.engine === was.engine &&
      next.piece === was.piece &&
      next.remote === was.remote
    ) {
      return
    }
    this.shown = roster
    this.current = next
    for (const listener of [...this.listeners]) listener()
  }
}
