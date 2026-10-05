// What a station keeps of the other stations on the account's line.
//
// The roster (`roster.ts`) decides what this station is among the others and
// says so on the line. This is what it decides from: every other station it
// has heard of, with what that one last said of itself, the socket it was
// heard on, whether it is there, the claim it holds, and whether it is this
// station's remote. Nothing here sends a message, waits for anything, or
// knows what this station has decided to be. When to take a silent station
// as gone and when to forget one that went are the roster's to say; what
// changes in the record then is here.
//
// The line promises no order, so what a station says of itself carries its
// run and a count (`rev`), and of two things heard out of order the later
// count holds. A `gone` names the socket that closed, and one that names a
// socket the station has since replaced is not about the station.
//
// A station is this one's remote from the beat the roster takes from it
// (`gain`) until it goes, plays again or turns out to carry another
// compatibility number. Whoever made the record is told of each one lost,
// at the moment it is lost (`lost`).

import type { Arrival, StationFacts } from './wire'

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

/** What the roster keeps of another station. */
export interface Known {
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

/**
 * What hearing a word from another station came to. Where the station is
 * there and the word is to be read, `other` is the station: `away` says it
 * had gone and is back, and `back` that it had gone or was not known before,
 * which may change what the roster shows whatever the word says. Where there
 * is nothing more in the word, a `gone` or a late word from a socket that
 * has closed, `other` is null and `changed` says whether a station went by
 * it.
 */
export type Heard = { other: Known; back: boolean; away: boolean } | { other: null; changed: boolean }

export interface KnownStationsOptions {
  /** This station's clock, in milliseconds. */
  now: () => number
  /** This station's compatibility number. */
  compat: number
  /** Called with a station's id when it stops being this station's remote: it went, or it plays or carries another number by what it now says. */
  lost: (station: string) => void
}

function text(value: unknown): value is string {
  return typeof value === 'string'
}

export function count(value: unknown): value is number {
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
export function before(a: { id: string; at: number }, b: { id: string; at: number }): boolean {
  return a.at < b.at || (a.at === b.at && a.id < b.id)
}

/**
 * The other stations as one page knows them. `heard` and `read` take what
 * comes off the line; `went`, `gain`, `dropRemotes`, `forget` and `clear`
 * are what the roster has found or decided; the rest is what it asks.
 */
export class KnownStations {
  private readonly now: () => number
  private readonly compat: number
  private readonly lost: (station: string) => void
  private readonly stations = new Map<string, Known>()

  constructor(options: KnownStationsOptions) {
    this.now = options.now
    this.compat = options.compat
    this.lost = options.lost
  }

  get(id: string): Known | undefined {
    return this.stations.get(id)
  }

  /** Every station kept: the ones that are there, and the ones that went and are not forgotten yet. */
  values(): Iterable<Known> {
    return this.stations.values()
  }

  // What is heard ---------------------------------------------------------------------

  /**
   * A word from another station came off the line: which socket it is on,
   * and that the station is there. A station not heard of before is met.
   */
  heard({ from, sock, at, body }: Arrival): Heard {
    const met = this.stations.get(from)
    const other = met ?? this.meet(from)
    if (body.kind === 'gone') {
      // A socket the station has since replaced closed: the station is still there.
      if (other.sock !== null && sock !== other.sock) return { other: null, changed: false }
      other.closedSock = sock
      this.went(other)
      return { other: null, changed: true }
    }
    // A late word from a socket that has closed says nothing about now.
    if (sock === other.closedSock) return { other: null, changed: false }
    if (at >= other.sockAt) {
      other.sock = sock
      other.sockAt = at
    }
    const away = !other.here
    const back = !met || away
    other.here = true
    other.goneAt = null
    other.heardAt = this.now()
    return { other, back, away }
  }

  /**
   * Reads what a station that is there said of itself, in a `hello`, a
   * `here`, a `claim` or a `yield`, and takes it. False for any other word,
   * and for one of these without what this build reads in it.
   */
  read(other: Known, { at, body }: Arrival): boolean {
    switch (body.kind) {
      case 'hello':
      case 'here': {
        const facts = factsOf(body as unknown as Record<string, unknown>)
        if (!facts) return false
        this.learn(other, at, facts, facts, body.kind === 'hello')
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
    this.stations.set(id, other)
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

  // What the roster finds, and decides ------------------------------------------------

  /** A station is not on the line any more. What it claimed is kept for thirty seconds. */
  went(other: Known): void {
    if (!other.here) return
    other.here = false
    other.goneAt = this.now()
    this.lose(other)
  }

  /** A station beat this one: it is its remote. */
  gain(other: Known): void {
    other.remote = true
  }

  /** A station is this one's remote no longer. */
  private lose(other: Known): void {
    if (!other.remote) return
    other.remote = false
    this.lost(other.id)
  }

  /** No station is this one's remote any more: its remotes follow another station from here on. None is handed to `lost`. */
  dropRemotes(): void {
    for (const other of this.stations.values()) other.remote = false
  }

  /** What was kept of a station that went is let go of. */
  forget(other: Known): void {
    this.stations.delete(other.id)
  }

  /** Nothing is known of any station: the page starts over as a station of its own. */
  clear(): void {
    this.stations.clear()
  }

  // What the roster asks --------------------------------------------------------------

  /** Whether a station holds a claim, stamped or not yet. */
  plays(other: Known): boolean {
    return other.claimedAt !== null || other.claimPending
  }

  pairs(other: Known): boolean {
    return other.facts !== null && other.facts.compat === this.compat
  }

  /** Whether a station has said it carries another compatibility number. One that has not said who it is yet is not known to. */
  apart(other: Known): boolean {
    return other.facts !== null && other.facts.compat !== this.compat
  }

  /** Every claim held, the earliest first: the others', and `own`, this station's, when it holds one that is stamped. */
  claims(own: { id: string; at: number } | null): { id: string; at: number }[] {
    const claims: { id: string; at: number }[] = []
    if (own) claims.push(own)
    for (const other of this.stations.values()) if (other.claimedAt !== null) claims.push({ id: other.id, at: other.claimedAt })
    return claims.sort((a, b) => (before(a, b) ? -1 : 1))
  }

  /** The playing station with the earliest claim, of the others: this station's own claim is not among them. */
  otherMain(): Known | null {
    const first = this.claims(null)[0]
    return first ? (this.stations.get(first.id) ?? null) : null
  }

  entry(other: Known): RosterStation {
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

  /** The others as they are listed. A station is listed once it has said who it is, for as long as it is there or its claim is kept. */
  listed(): RosterStation[] {
    return [...this.stations.values()]
      .filter((other) => other.facts !== null && (other.here || other.claimedAt !== null))
      .map((other) => this.entry(other))
  }
}
