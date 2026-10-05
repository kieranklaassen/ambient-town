import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'

import type { Line, LineStatus } from './cable'
import { STATION_COMPAT } from './compat'
import {
  BEAT_MS,
  CLAIM_KEPT_MS,
  REMOTE_SILENT_MS,
  ROSTER_NO_LINE_MS,
  ROSTER_WAIT_MS,
  Roster,
  type RosterOptions,
  type RosterStation,
} from './roster'
import {
  STATION_BROWSER_KEY,
  STATION_CHOICE_KEY,
  STATION_PAGE_KEY,
  readBrowserId,
  readStationPage,
  readStoredChoice,
  storeChoice,
  storeStationPage,
} from './station-storage'
import { createTestLine, type TestLine } from './testing'

/** A storage in memory, and what it holds. */
function memory(initial: Record<string, string> = {}): StorageLike & { held: Map<string, string> } {
  const held = new Map(Object.entries(initial))
  return {
    held,
    getItem: (key) => held.get(key) ?? null,
    setItem: (key, value) => void held.set(key, value),
    removeItem: (key) => void held.delete(key),
  }
}

/** A storage the browser has blocked. */
const blocked: StorageLike = {
  getItem: () => {
    throw new Error('blocked')
  },
  setItem: () => {
    throw new Error('blocked')
  },
  removeItem: () => {
    throw new Error('blocked')
  },
}

describe('what a station keeps', () => {
  it('remembers the choice for the browser, and forgets it when told', () => {
    const local = memory()
    expect(readStoredChoice(local)).toBeNull()
    storeChoice(local, 'control')
    expect(local.held.get(STATION_CHOICE_KEY)).toBe('control')
    expect(readStoredChoice(local)).toBe('control')
    storeChoice(local, 'play')
    expect(readStoredChoice(local)).toBe('play')
    storeChoice(local, null)
    expect(local.held.has(STATION_CHOICE_KEY)).toBe(false)
  })

  it('reads a choice it does not know as none', () => {
    expect(readStoredChoice(memory({ [STATION_CHOICE_KEY]: 'both' }))).toBeNull()
  })

  it('gives a browser one id and keeps it', () => {
    const local = memory()
    const id = readBrowserId(local)
    expect(id).toMatch(/^[A-Za-z0-9_-]{1,64}$/)
    expect(local.held.get(STATION_BROWSER_KEY)).toBe(id)
    expect(readBrowserId(local)).toBe(id)
  })

  it('gives a page a station id that a reload finds again, with its claim', () => {
    const session = memory()
    const page = readStationPage(session)
    expect(page.id).toMatch(/^[A-Za-z0-9_-]{1,64}$/)
    expect(page).toMatchObject({ claimedAt: null, seenAt: null, choice: null })
    storeStationPage(session, { ...page, claimedAt: 1000, seenAt: 5000, choice: 'play' })
    expect(readStationPage(session)).toEqual({ id: page.id, claimedAt: 1000, seenAt: 5000, choice: 'play' })
    expect(session.held.has(STATION_PAGE_KEY)).toBe(true)
  })

  it('starts a page over when what it kept cannot be read', () => {
    const session = memory({ [STATION_PAGE_KEY]: '{"id":"not an id!","claimedAt":"soon"}' })
    const page = readStationPage(session)
    expect(page.id).toMatch(/^[A-Za-z0-9_-]{1,64}$/)
    expect(page.claimedAt).toBeNull()
  })

  it('works for this visit only where storage is blocked or missing', () => {
    expect(readStoredChoice(blocked)).toBeNull()
    expect(() => storeChoice(blocked, 'control')).not.toThrow()
    expect(readBrowserId(blocked)).toMatch(/^[A-Za-z0-9_-]{1,64}$/)
    expect(readStationPage(null).id).toMatch(/^[A-Za-z0-9_-]{1,64}$/)
    expect(() => storeStationPage(blocked, readStationPage(blocked))).not.toThrow()
  })
})

// The roster ------------------------------------------------------------------------

/** Long enough for everything on the line to have arrived, late ones and their answers too. */
const SETTLE_MS = 300

/** The first server time of a test. */
const START = 1_700_000_000_000

interface Opened {
  roster: Roster
  local: ReturnType<typeof memory>
  session: ReturnType<typeof memory>
  /** Every move to another main station the roster told of, as the two names. */
  moved: [string | null, string][]
  /** Every remote the roster said it lost. */
  lost: string[]
  /** How often the roster asked for the line to be opened again. */
  reopened: number
  /** Every end of the line the roster opened, the last one last. */
  ends: Line[]
  /** What the page calls when it is shown again. */
  wake: () => void
}

interface OpenOptions extends Partial<Pick<RosterOptions, 'compat' | 'holds' | 'answers'>> {
  /** The choice the browser remembers. */
  choice?: 'control' | 'play'
  name?: string
  build?: string
  /** The browser's storage, where two pages share one. */
  local?: ReturnType<typeof memory>
  /** The page's storage, for a page that loads again. */
  session?: ReturnType<typeof memory>
  /** The line is not confirmed when the page opens. */
  down?: boolean
}

/** What a station that is no roster says of itself, for a test that puts its words on the line by hand. */
function facts(id: string, over: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    station: id,
    run: `run-${id}`,
    browser: `browser-${id}`,
    name: id.toUpperCase(),
    stationKind: 'computer',
    compat: STATION_COMPAT,
    build: 'build-1',
    rev: 1,
    plays: false,
    claimedAt: null,
    engineReady: true,
    packs: [],
    library: false,
    ...over,
  }
}

describe('the roster', () => {
  let line: TestLine
  let open: Opened[]

  beforeEach(() => {
    vi.useFakeTimers()
    vi.setSystemTime(START)
    line = createTestLine({ seed: 7 })
    // Late and out of order, as the real line may be.
    line.set({ delayMs: 5, reorder: 0.5 })
    open = []
  })

  afterEach(() => {
    for (const { roster } of open) roster.close()
    vi.useRealTimers()
  })

  const after = (ms: number) => vi.advanceTimersByTime(ms)

  /** A page that opens as the station named: its storages, and a roster started on the line. */
  function station(id: string, options: OpenOptions = {}): Opened {
    const local = options.local ?? memory()
    if (options.choice) local.held.set(STATION_CHOICE_KEY, options.choice)
    const session =
      options.session ?? memory({ [STATION_PAGE_KEY]: JSON.stringify({ id, claimedAt: null, seenAt: null, choice: null }) })
    const opened: Opened = {
      roster: null as unknown as Roster,
      local,
      session,
      moved: [],
      lost: [],
      reopened: 0,
      ends: [],
      wake: () => {},
    }
    let joinedAs: string | null = null
    opened.roster = new Roster({
      join: (as) => {
        // The end it had is closed, and the server says so.
        if (joinedAs !== null) line.gone(joinedAs)
        joinedAs = as
        const end = line.join(as)
        if (options.down) line.cut(as)
        opened.ends.push(end)
        return end
      },
      reopen: () => {
        opened.reopened += 1
      },
      about: {
        name: options.name ?? id.toUpperCase(),
        kind: 'computer',
        build: options.build ?? 'build-1',
        engineReady: true,
        packs: [],
        library: false,
      },
      local,
      session,
      wakes: (wake) => {
        opened.wake = wake
        return () => {}
      },
      ...(options.compat === undefined ? {} : { compat: options.compat }),
      ...(options.holds ? { holds: options.holds } : {}),
      ...(options.answers ? { answers: options.answers } : {}),
    })
    opened.roster.onMoved(({ from, to }) => opened.moved.push([from?.name ?? null, to.name]))
    opened.roster.onRemoteLost((lost) => opened.lost.push(lost))
    opened.roster.start()
    open.push(opened)
    return opened
  }

  /** A station that has opened and come to its first decision. */
  function settled(id: string, options: OpenOptions = {}): Opened {
    const opened = station(id, options)
    after(ROSTER_WAIT_MS + SETTLE_MS)
    return opened
  }

  const role = (opened: Opened) => opened.roster.snapshot.role
  const mainOf = (opened: Opened) => opened.roster.snapshot.main?.id ?? null
  const listed = (opened: Opened) => opened.roster.snapshot.stations.map((entry: RosterStation) => entry.id)
  /** What a station has said to all since `from`, by kind. */
  const said = (id: string, from = 0) =>
    line.relayed.slice(from).filter((sent) => sent.message.from === id && sent.to === undefined).map((sent) => sent.message.body.kind)

  describe('opening', () => {
    it('makes one station alone the main station after the wait, and offers the second one control mode', () => {
      const a = station('a')
      after(ROSTER_WAIT_MS - 10)
      expect(role(a)).toBe('looking')
      after(10 + SETTLE_MS)
      expect(role(a)).toBe('main')
      expect(a.roster.snapshot.main?.self).toBe(true)

      const b = settled('b')
      expect(role(b)).toBe('offered')
      expect(b.roster.snapshot.main).toMatchObject({ id: 'a', name: 'A', self: false, plays: true, here: true })
      expect(role(a)).toBe('main')
      expect(listed(a)).toEqual(['a', 'b'])
      expect(listed(b)).toEqual(['a', 'b'])
      expect(a.roster.snapshot.stations[1]).toMatchObject({ id: 'b', name: 'B', plays: false, self: false })
    })

    it('makes the earlier of two that open together the main station on both', () => {
      // Neither hears the other's claim before it has made its own.
      line.set({ delayMs: 40, reorder: 0 })
      const b = station('b')
      after(1)
      const a = station('a')
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect(role(b)).toBe('main')
      expect(mainOf(a)).toBe('b')
      expect(role(a)).toBe('offered')
      expect(b.roster.snapshot.stations.find((entry) => entry.id === 'a')?.plays).toBe(false)
    })

    it('breaks a tie between two claims of one instant on the station id', () => {
      line.set({ delayMs: 40, reorder: 0 })
      const b = station('b')
      const a = station('a')
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect(role(a)).toBe('main')
      expect(mainOf(b)).toBe('a')
      expect(role(b)).toBe('offered')
    })

    it('lets a browser remembered as a remote work alone while no main station is open, and attaches it when one appears', () => {
      const phone = settled('phone', { choice: 'control' })
      expect(role(phone)).toBe('alone-unclaimed')
      expect(phone.roster.snapshot.main).toBeNull()
      expect(phone.roster.snapshot.self.plays).toBe(false)

      const mac = settled('mac')
      expect(role(mac)).toBe('main')
      expect(role(phone)).toBe('remote')
      expect(mainOf(phone)).toBe('mac')
      expect(mac.roster.snapshot.stations.find((entry) => entry.id === 'phone')).toMatchObject({ plays: false, remote: true })
    })

    it('opens a browser remembered as playing here on its own, and makes it the main station when the other has left', () => {
      const a = settled('a')
      const b = settled('b', { choice: 'play' })
      expect(role(b)).toBe('alone')
      expect(mainOf(b)).toBe('a')
      expect(role(a)).toBe('main')

      const from = line.relayed.length
      a.roster.close()
      line.gone('a')
      after(CLAIM_KEPT_MS - 1000)
      expect(role(b)).toBe('alone')
      after(1000 + SETTLE_MS)
      expect(role(b)).toBe('main')
      expect(listed(b)).toEqual(['b'])
      // Its claim was made when it opened; being the main station now took no word from it.
      expect(said('b', from)).toEqual([])
    })

    it('gives the main role to the next claim on every station when the main station enters control mode', () => {
      const a = settled('a')
      const b = settled('b', { choice: 'play' })
      const c = settled('c')
      c.roster.choose('control', { remember: true })
      after(SETTLE_MS)
      expect([role(a), role(b), role(c)]).toEqual(['main', 'alone', 'remote'])

      const from = line.relayed.length
      expect(a.roster.choose('control', { remember: true })).toEqual({ ok: true })
      after(SETTLE_MS)
      expect(said('a', from)).toEqual(['yield'])
      expect([role(a), role(b), role(c)]).toEqual(['remote', 'main', 'remote'])
      expect([mainOf(a), mainOf(b), mainOf(c)]).toEqual(['b', 'b', 'b'])
      // The remote that was with the first main station is told it follows another.
      expect(c.moved).toEqual([['A', 'B']])
    })
  })

  /** The page closes, and the server says so. */
  function shut(opened: Opened): void {
    opened.roster.close()
    line.gone(opened.roster.station)
  }

  /** The same page loaded again: a new roster on what the page and the browser kept. */
  const again = (opened: Opened) => station(opened.roster.station, { session: opened.session, local: opened.local })

  describe('a main station that goes', () => {
    it('takes its remotes to waiting after three beats unanswered, and only its own return brings them back', () => {
      const a = settled('a')
      const b = settled('b', { choice: 'play' })
      const r = settled('r', { choice: 'control' })
      expect([role(a), role(b), role(r)]).toEqual(['main', 'alone', 'remote'])

      // The main station's line drops and the server has not noticed.
      line.cut('a')
      after(2 * BEAT_MS + 3000)
      expect(role(r)).toBe('remote')
      after(BEAT_MS + 1500)
      expect(role(r)).toBe('waiting')
      expect(mainOf(r)).toBe('a')
      expect(r.roster.snapshot.main?.here).toBe(false)

      // Another playing station says it is there. It is not the one this remote follows.
      line.cut('b')
      line.restore('b')
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect(said('b').filter((kind) => kind === 'hello')).toHaveLength(2)
      expect(role(r)).toBe('waiting')
      expect(mainOf(r)).toBe('a')

      line.restore('a')
      after(SETTLE_MS)
      expect(role(r)).toBe('remote')
      expect(mainOf(r)).toBe('a')
      expect(r.moved).toEqual([])
    })

    it('takes its remotes to waiting at once when the server says it is gone', () => {
      const a = settled('a')
      const r = settled('r', { choice: 'control' })
      expect(role(r)).toBe('remote')
      shut(a)
      after(SETTLE_MS)
      expect(role(r)).toBe('waiting')
      // Nothing takes the sound over by itself.
      after(5 * 60_000)
      expect(role(r)).toBe('waiting')
      expect(r.roster.snapshot.self.plays).toBe(false)
      expect(r.roster.snapshot.main).toBeNull()

      // A station that opens later and plays is the next main station, and the remote says it follows it.
      const b = settled('b')
      expect(role(b)).toBe('main')
      expect([role(r), mainOf(r)]).toEqual(['remote', 'b'])
      expect(r.moved).toEqual([[null, 'B']])
    })

    it('is the main station again after a reconnect, over a station that claimed in the gap', () => {
      const a = settled('a')
      const claimed = a.roster.snapshot.self.claimedAt
      line.cut('a')
      const b = settled('b')
      expect(role(b)).toBe('main')
      after(10_000)

      line.restore('a')
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect(role(a)).toBe('main')
      expect(a.roster.snapshot.self.claimedAt).toBe(claimed)
      expect(mainOf(b)).toBe('a')
      // It was the main station only because nobody answered: now it is asked.
      expect(role(b)).toBe('offered')
    })

    it('keeps a remote through its reload, with another playing station open, and never shows it the other', () => {
      const a = settled('a')
      const b = settled('b', { choice: 'play' })
      const r = settled('r', { choice: 'control' })
      const mains: (string | null)[] = []
      r.roster.onChange(() => mains.push(mainOf(r)))

      shut(a)
      after(5000)
      expect(role(r)).toBe('waiting')
      const back = again(a)
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect(role(back)).toBe('main')
      expect(role(b)).toBe('alone')
      expect(role(r)).toBe('remote')
      expect(mains.length).toBeGreaterThan(0)
      expect(new Set(mains)).toEqual(new Set(['a']))
      expect(r.moved).toEqual([])
    })

    it('hands its remotes to the next main station once it has been gone for thirty seconds', () => {
      const a = settled('a')
      const b = settled('b', { choice: 'play' })
      const r = settled('r', { choice: 'control' })
      shut(a)
      after(CLAIM_KEPT_MS - 1000)
      expect([role(r), mainOf(r)]).toEqual(['waiting', 'a'])
      after(1000 + SETTLE_MS)
      expect([role(r), mainOf(r)]).toEqual(['remote', 'b'])
      expect(role(b)).toBe('main')
      expect(r.moved).toEqual([[null, 'B']])
      expect(b.roster.snapshot.stations.find((entry) => entry.id === 'r')?.remote).toBe(true)
    })

    it('is the main station again on both after a reload beside a station that plays on its own', () => {
      const a = settled('a')
      const b = settled('b', { choice: 'play' })
      shut(a)
      after(3000)
      const back = again(a)
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect(role(back)).toBe('main')
      expect([role(b), mainOf(b)]).toEqual(['alone', 'a'])
    })

    it('claims anew when it was away for five minutes, behind the station that became the main one', () => {
      const a = settled('a')
      const b = settled('b', { choice: 'play' })
      line.cut('a')
      line.gone('a')
      after(5 * 60_000)
      expect(role(b)).toBe('main')
      const kept = b.roster.snapshot.self.claimedAt

      line.restore('a')
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect([role(a), mainOf(a)]).toEqual(['alone', 'b'])
      expect([role(b), mainOf(b)]).toEqual(['main', 'b'])
      expect(a.roster.snapshot.self.claimedAt).toBeGreaterThan(kept!)
      expect(b.roster.snapshot.stations.map((entry) => [entry.id, entry.plays])).toEqual([
        ['b', true],
        ['a', true],
      ])
    })

    it('claims anew when its page slept for five minutes and never saw its line drop', () => {
      const a = settled('a')
      const b = settled('b', { choice: 'play' })
      // The computer sleeps. Nothing on the page runs, so nothing on it sees the socket die; the server does.
      line.asleep('a')
      line.gone('a')
      after(5 * 60_000)
      expect(role(b)).toBe('main')
      const kept = b.roster.snapshot.self.claimedAt

      // Awake: the page finds its socket dead only now, and opens another.
      line.cut('a')
      line.restore('a')
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect([role(a), mainOf(a)]).toEqual(['alone', 'b'])
      expect([role(b), mainOf(b)]).toEqual(['main', 'b'])
      expect(a.roster.snapshot.self.claimedAt).toBeGreaterThan(kept!)
    })

    it('is beaten by its remote the moment it is back, so that what is pressed on the remote next is run', () => {
      const a = settled('a')
      const r = settled('r', { choice: 'control' })
      // Away from the remote's next beat on its timer, which is the one that would have found it before.
      after(200)
      shut(a)
      after(500)
      const back = again(a)
      after(SETTLE_MS)
      expect(back.roster.snapshot.stations.find((entry) => entry.id === 'r')).toMatchObject({ here: true, remote: true })
      expect(role(r)).toBe('remote')
    })

    it('is a station that has just opened when its page loads again after five minutes', () => {
      const a = settled('a')
      const b = settled('b', { choice: 'play' })
      shut(a)
      after(5 * 60_000)
      expect(role(b)).toBe('main')
      const back = again(a)
      after(ROSTER_WAIT_MS + SETTLE_MS)
      // The claim the page kept is too old to be its claim still: it is asked, as any station that opens beside a main one.
      expect([role(back), mainOf(back)]).toEqual(['offered', 'b'])
      expect(readStationPage(back.session).claimedAt).toBeNull()
      expect(role(b)).toBe('main')
    })

    it('makes a station that was offered control mode the main station when it goes before the answer', () => {
      const a = settled('a')
      const b = settled('b')
      expect(role(b)).toBe('offered')
      shut(a)
      after(CLAIM_KEPT_MS + SETTLE_MS)
      expect(role(b)).toBe('main')
      expect(b.roster.snapshot.choice).toBeNull()
    })
  })

  describe('a deploy', () => {
    /** What a station shows of the roster: its role, its main station and every station it lists. */
    const picture = (opened: Opened) => {
      const { role, main, stations, choice } = opened.roster.snapshot
      return {
        role,
        choice,
        main: main?.id ?? null,
        stations: stations.map(({ id, plays, claimedAt, here, remote }) => ({ id, plays, claimedAt, here, remote })),
      }
    }

    /** The socket each station was last heard on. */
    const sockets = (ids: readonly string[]) =>
      ids.map((id) => [id, line.relayed.filter((sent) => sent.message.from === id).at(-1)!.message.sock] as const)

    it('closes every socket at once and leaves every station what it was', () => {
      const a = settled('a')
      const b = settled('b', { choice: 'play' })
      const r = settled('r', { choice: 'control' })
      const phone = settled('phone', { choice: 'control' })
      const o = settled('o')
      const all = [a, b, r, phone, o]
      expect(all.map(role)).toEqual(['main', 'alone', 'remote', 'remote', 'offered'])
      // A while later, so that every beat has been answered and the roster is at rest.
      after(60_000)
      const before = all.map(picture)
      const old = sockets(['a', 'b', 'r', 'phone', 'o'])
      const changes: string[] = []
      for (const opened of all) opened.roster.onChange(() => changes.push(`${opened.roster.station}: ${role(opened)}`))

      // Every socket closes in the same millisecond, with no word from the server.
      for (const [id] of old) line.cut(id)
      after(250)
      for (const [id] of [...old].reverse()) line.restore(id)
      after(700)
      // The server notices the sockets that closed only now, when every station is on its next one.
      for (const [id, sock] of old) line.gone(id, sock)
      after(ROSTER_WAIT_MS + CLAIM_KEPT_MS + SETTLE_MS)

      expect(all.map(picture)).toEqual(before)
      expect(all.flatMap((opened) => opened.moved)).toEqual([])
      expect(all.flatMap((opened) => opened.lost)).toEqual([])
      // Nobody was another thing in between: no offer shown again, no remote waiting, nobody counted gone.
      expect(changes.filter((change) => !/: (main|alone|remote|offered)$/.test(change))).toEqual([])
      expect(new Set(changes.filter((change) => change.startsWith('o:')))).toEqual(new Set(['o: offered']))
      expect(new Set(changes.filter((change) => /^(r|phone):/.test(change)))).toEqual(new Set(['r: remote', 'phone: remote']))
      expect(new Set(changes.filter((change) => change.startsWith('a:')))).toEqual(new Set(['a: main']))
      expect(new Set(changes.filter((change) => change.startsWith('b:')))).toEqual(new Set(['b: alone']))
    })

    it('leaves every station what it was when the word of a closed socket comes before the station is back', () => {
      const a = settled('a')
      const r = settled('r', { choice: 'control' })
      const o = settled('o')
      after(60_000)
      const all = [a, r, o]
      const before = all.map(picture)
      const old = sockets(['a', 'r', 'o'])

      for (const [id] of old) line.cut(id)
      after(250)
      // The remote and the offered station are back first, and hear that the main station's socket closed.
      line.restore('r')
      line.restore('o')
      after(100)
      line.gone('a', old[0][1])
      after(400)
      expect([role(r), role(o)]).toEqual(['waiting', 'offered'])
      line.restore('a')
      for (const [id, sock] of old.slice(1)) line.gone(id, sock)
      after(ROSTER_WAIT_MS + CLAIM_KEPT_MS + SETTLE_MS)
      expect(all.map(picture)).toEqual(before)
      expect(all.flatMap((opened) => opened.moved)).toEqual([])
    })
  })

  describe('a main station and its remotes', () => {
    it('drops a remote that has been silent for fifteen seconds, and says so once', () => {
      const a = settled('a')
      settled('r', { choice: 'control' })
      expect(a.roster.snapshot.stations.find((entry) => entry.id === 'r')?.remote).toBe(true)
      // The remote's line drops and the server has not noticed.
      line.cut('r')
      after(REMOTE_SILENT_MS - BEAT_MS - 1000)
      expect(listed(a)).toEqual(['a', 'r'])
      expect(a.lost).toEqual([])
      after(BEAT_MS + 1000 + SETTLE_MS)
      expect(listed(a)).toEqual(['a'])
      expect(a.lost).toEqual(['r'])
    })

    it('lists a remote again that beats after it was forgotten, its socket open all the while', () => {
      const a = settled('a')
      // A remote that is no roster: a page whose timers the browser stopped, on a socket that stayed open.
      const r = line.join('r')
      r.onMessage((message) => {
        if (message.from !== 'r' && message.body.kind === 'hello') r.send({ to: message.from, body: { kind: 'here', ...facts('r') } })
      })
      const beat = () => r.send({ to: 'a', body: { kind: 'beat', clock: Date.now(), epoch: null, seq: 0 } })
      r.send({ body: { kind: 'hello', ...facts('r') } })
      beat()
      after(SETTLE_MS)
      expect(a.roster.snapshot.stations[1]).toMatchObject({ id: 'r', name: 'R', remote: true })

      after(REMOTE_SILENT_MS + CLAIM_KEPT_MS + SETTLE_MS)
      expect(listed(a)).toEqual(['a'])
      expect(a.lost).toEqual(['r'])

      // The page is shown again, and beats as if nothing had been.
      beat()
      after(SETTLE_MS)
      expect(a.roster.snapshot.stations[1]).toMatchObject({ id: 'r', name: 'R', here: true, remote: true })
      // Asked who it is once, and not again for each beat that follows.
      const hellos = said('a').filter((kind) => kind === 'hello').length
      beat()
      after(SETTLE_MS)
      expect(said('a').filter((kind) => kind === 'hello')).toHaveLength(hellos)
    })

    it('keeps a remote whose first socket closes after its second one said hello', () => {
      const a = settled('a')
      const r = settled('r', { choice: 'control' })
      const first = line.relayed.find((sent) => sent.message.from === 'r')!.message.sock
      line.cut('r')
      line.restore('r')
      after(SETTLE_MS)
      // The server notices the first socket only now.
      line.gone('r', first)
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect(listed(a)).toEqual(['a', 'r'])
      expect(a.roster.snapshot.stations[1]).toMatchObject({ id: 'r', here: true, remote: true })
      expect(a.lost).toEqual([])
      expect(role(r)).toBe('remote')
    })

    it('lets go of a remote that plays here again', () => {
      const a = settled('a')
      const r = settled('r', { choice: 'control' })
      expect(r.roster.choose('play', { remember: true })).toEqual({ ok: true })
      after(SETTLE_MS)
      expect([role(a), role(r)]).toEqual(['main', 'alone'])
      expect(a.lost).toEqual(['r'])
      expect(a.roster.snapshot.stations[1]).toMatchObject({ id: 'r', plays: true, remote: false })
    })
  })

  describe('what was chosen', () => {
    it('asks a fresh main station once when an earlier claim comes late, and not a second time', () => {
      const b = settled('b')
      expect(role(b)).toBe('main')
      // A station that was there all along; its answer took longer than the wait.
      const old = line.join('old')
      old.send({ to: 'b', body: { kind: 'here', ...facts('old', { plays: true, claimedAt: START - 60_000 }) } })
      after(SETTLE_MS)
      expect([role(b), mainOf(b)]).toEqual(['offered', 'old'])
      expect(b.roster.snapshot.self.plays).toBe(false)

      line.gone('old')
      after(CLAIM_KEPT_MS + SETTLE_MS)
      expect(role(b)).toBe('main')
      const older = line.join('older')
      older.send({ to: 'b', body: { kind: 'here', ...facts('older', { plays: true, claimedAt: START - 120_000 }) } })
      after(SETTLE_MS)
      expect([role(b), mainOf(b)]).toEqual(['alone', 'older'])
    })

    it('shows the offer to a browser remembered as a remote when something was pressed on it before a main station appeared', () => {
      const phone = settled('phone', { choice: 'control' })
      expect(role(phone)).toBe('alone-unclaimed')
      phone.roster.pressed()
      settled('mac')
      expect([role(phone), mainOf(phone)]).toEqual(['offered', 'mac'])
      expect(phone.roster.choose('control', { remember: true })).toEqual({ ok: true })
      after(SETTLE_MS)
      expect(role(phone)).toBe('remote')
    })

    it('lets a browser remembered as a remote work alone again when the main station goes before the offer is answered', () => {
      const phone = settled('phone', { choice: 'control' })
      phone.roster.pressed()
      const mac = settled('mac')
      expect(role(phone)).toBe('offered')
      shut(mac)
      after(CLAIM_KEPT_MS + SETTLE_MS)
      expect(role(phone)).toBe('alone-unclaimed')
      expect(phone.roster.snapshot).toMatchObject({ main: null, self: { plays: false } })
    })

    it('refuses control mode on a main station while no other station plays, and it stays the main station', () => {
      const a = settled('a')
      const from = line.relayed.length
      expect(a.roster.choose('control', { remember: true })).toEqual({ ok: false, why: 'no-main' })
      after(SETTLE_MS)
      expect(role(a)).toBe('main')
      expect(said('a', from)).toEqual([])
      expect(a.local.held.has(STATION_CHOICE_KEY)).toBe(false)
    })

    it('does not count a station that works alone unclaimed as one that plays', () => {
      const a = settled('a')
      // Remembered as a remote and not able to pair with the main station: it works on its own piece.
      const phone = settled('phone', { choice: 'control', compat: STATION_COMPAT + 1 })
      expect(role(phone)).toBe('alone-unclaimed')
      const hello = line.relayed.find((sent) => sent.message.from === 'phone' && sent.message.body.kind === 'hello')!
      expect(hello.message.body).toMatchObject({ plays: false, claimedAt: null })
      expect(a.roster.snapshot.stations[1]).toMatchObject({ id: 'phone', plays: false })
      expect(a.roster.choose('control', { remember: true })).toEqual({ ok: false, why: 'no-main' })
      expect(role(a)).toBe('main')
    })

    it('keeps an answer for the page only when the main station is another tab of the same browser', () => {
      const a = settled('a')
      const b = settled('b', { local: a.local })
      expect(role(b)).toBe('offered')
      expect(b.roster.choose('control', { remember: true })).toEqual({ ok: true })
      after(SETTLE_MS)
      expect(role(b)).toBe('remote')
      expect(b.local.held.has(STATION_CHOICE_KEY)).toBe(false)
      expect(b.roster.snapshot.choice).toBe('control')

      // The page loaded again is still that page: it is a remote without being asked.
      shut(b)
      const back = again(b)
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect(role(back)).toBe('remote')
      // A new tab of the browser is asked.
      expect(role(settled('c', { local: a.local }))).toBe('offered')
    })

    it('remembers an answer to the offer for the browser when the main station is on another', () => {
      settled('a')
      const b = settled('b')
      b.roster.choose('control', { remember: true })
      expect(b.local.held.get(STATION_CHOICE_KEY)).toBe('control')
      b.roster.choose('play', { remember: true })
      expect(b.local.held.get(STATION_CHOICE_KEY)).toBe('play')
      // A press that is not an answer to keep is not kept.
      b.roster.choose('control')
      expect(b.local.held.get(STATION_CHOICE_KEY)).toBe('play')
      expect(role(b)).toBe('remote')
    })

    it('does not remember Play here pressed while waiting for a main station', () => {
      const a = settled('a')
      const r = settled('r', { choice: 'control' })
      shut(a)
      after(SETTLE_MS)
      expect(role(r)).toBe('waiting')
      expect(r.roster.choose('play', { remember: true })).toEqual({ ok: true })
      after(SETTLE_MS)
      expect(role(r)).toBe('alone')
      expect(r.local.held.get(STATION_CHOICE_KEY)).toBe('control')
      after(CLAIM_KEPT_MS)
      expect(role(r)).toBe('main')
    })
  })

  describe('two builds', () => {
    it('pairs two builds that carry the same compatibility number, and shows each the other build', () => {
      const a = settled('a', { build: 'engine-1f3' })
      const b = settled('b', { build: 'engine-9c0', choice: 'control' })
      expect(role(b)).toBe('remote')
      expect(b.roster.snapshot.main).toMatchObject({ build: 'engine-1f3', pairs: true, older: null })
      expect(a.roster.snapshot.stations[1]).toMatchObject({ id: 'b', build: 'engine-9c0', pairs: true, older: null })
    })

    it('lists a station with another number, does not attach to it, and names the older of the two', () => {
      const a = settled('a', { build: 'before' })
      const b = settled('b', { build: 'after', compat: STATION_COMPAT + 1, choice: 'control' })
      expect(role(b)).toBe('alone-unclaimed')
      expect(b.roster.snapshot.main).toMatchObject({ id: 'a', build: 'before', pairs: false, older: 'that' })
      expect(a.roster.snapshot.stations[1]).toMatchObject({ id: 'b', build: 'after', pairs: false, older: 'this' })
      expect(b.roster.choose('control', { remember: true })).toEqual({ ok: false, why: 'older-build' })
      expect(role(a)).toBe('main')
      expect(a.lost).toEqual([])

      // One that was never asked plays on its own: there is no control mode to offer.
      const c = settled('c', { compat: STATION_COMPAT + 1 })
      expect(role(c)).toBe('alone')
      expect(c.roster.snapshot.main).toMatchObject({ id: 'a', pairs: false, older: 'that' })
    })

    it('leaves a remote waiting when its main station comes back with a newer number, and says this page is the older', () => {
      const a = settled('a')
      const r = settled('r', { choice: 'control' })
      shut(a)
      after(3000)
      station('a', { session: a.session, local: a.local, compat: STATION_COMPAT + 1, build: 'after' })
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect(role(r)).toBe('waiting')
      expect(r.roster.snapshot.main).toMatchObject({ id: 'a', here: true, build: 'after', pairs: false, older: 'this' })
      expect(r.roster.snapshot.self.plays).toBe(false)
    })
    it('does not beat a main station that came back with another number, and is not taken for its remote', () => {
      const a = settled('a')
      const r = settled('r', { choice: 'control' })
      shut(a)
      after(3000)
      const back = station('a', { session: a.session, local: a.local, compat: STATION_COMPAT + 1, build: 'after' })
      after(ROSTER_WAIT_MS + SETTLE_MS)
      const from = line.relayed.length
      after(4 * BEAT_MS)
      const kinds = line.relayed.slice(from).map((sent) => sent.message.body.kind)
      expect(kinds.filter((kind) => kind === 'beat' || kind === 'back')).toEqual([])
      expect(back.roster.snapshot.stations.find((entry) => entry.id === 'r')).toMatchObject({ here: true, remote: false, pairs: false })
      expect(back.lost).toEqual([])
      // It is not counted gone for not being asked: it is there, and the row says which of the two is to be loaded again.
      expect(role(r)).toBe('waiting')
      expect(r.roster.snapshot.main).toMatchObject({ id: 'a', here: true, pairs: false, older: 'this' })
    })

    it('hears nothing of the piece or of what is pressed from a station with another number', () => {
      const a = settled('a')
      const b = settled('b', { compat: STATION_COMPAT + 1 })
      const heard: string[] = []
      a.roster.wire!.onMessage((arrival) => {
        if (arrival.from === 'b') heard.push(arrival.body.kind)
      })
      // By hand, as a build that did not hold itself to the number would: it says it plays no more, and then speaks as a remote.
      const [end] = b.ends
      const { run } = b.roster
      end.send({ body: { kind: 'yield', run, rev: 99 } })
      after(SETTLE_MS)
      expect(a.roster.snapshot.stations[1]).toMatchObject({ id: 'b', plays: false })
      end.send({ to: 'a', body: { kind: 'beat', clock: Date.now(), epoch: null, seq: 0 } })
      end.send({ to: 'a', body: { kind: 'need', run, epoch: null, seq: 0 } })
      end.send({ to: 'a', body: { kind: 'call', run, n: 1, to: 'a', id: 'c1', tool: 'play', args: {}, by: 'person', at: Date.now() } })
      after(SETTLE_MS + 400)
      expect(heard).toEqual(['yield'])
      expect(a.roster.snapshot.stations[1]).toMatchObject({ id: 'b', remote: false })
    })
  })

  describe('the line', () => {
    it('plays on its own when no line is confirmed within three seconds, and starts from hello when one is', () => {
      const a = settled('a')
      const b = station('b', { down: true })
      after(ROSTER_NO_LINE_MS - 100)
      expect(role(b)).toBe('looking')
      after(100)
      expect(role(b)).toBe('alone')
      expect(b.roster.snapshot).toMatchObject({ line: 'connecting', self: { plays: false } })
      expect(said('b')).toEqual([])

      after(20_000)
      line.restore('b')
      after(SETTLE_MS)
      expect(said('b')).toEqual(['hello'])
      expect(role(b)).toBe('alone')
      after(ROSTER_WAIT_MS)
      expect([role(b), mainOf(b)]).toEqual(['offered', 'a'])
      expect(role(a)).toBe('main')
    })

    it('makes a station whose line came late the main station when nobody else is there', () => {
      const b = station('b', { down: true })
      after(ROSTER_NO_LINE_MS + 5000)
      line.restore('b')
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect(role(b)).toBe('main')
    })

    it('sends a beat at once when the page is shown again, and measures the clock anew', () => {
      const a = settled('a')
      const r = settled('r', { choice: 'control' })
      after(60_000)
      expect(r.roster.clockOffset()).not.toBeNull()
      const beats = () => line.relayed.filter((sent) => sent.message.from === 'r' && sent.message.body.kind === 'beat').length
      const before = beats()

      r.wake()
      expect(beats()).toBe(before + 1)
      expect(line.relayed.at(-1)).toMatchObject({ to: 'a', message: { body: { kind: 'beat' } } })
      expect(r.roster.clockOffset()).toBeNull()
      expect(r.roster.mainNow()).toBeNull()
      after(SETTLE_MS)
      expect(r.roster.clockOffset()).not.toBeNull()
      expect(r.reopened).toBe(0)
      expect(role(a)).toBe('main')
    })

    it('opens the line again at once when the page is shown and the line is between two sockets', () => {
      settled('a')
      const r = settled('r', { choice: 'control' })
      line.cut('r')
      const from = line.relayed.length
      r.wake()
      expect(r.reopened).toBe(1)
      // Nothing is put on a line that is not confirmed.
      after(3 * BEAT_MS)
      line.restore('r')
      expect(line.relayed.slice(from).filter((sent) => sent.message.from === 'r').map((sent) => sent.message.body.kind)).toEqual([
        'hello',
        'beat',
      ])
    })

    it('takes the clock offset from the quickest of the last eight round trips', () => {
      line.set({ delayMs: 0, reorder: 0 })
      // A main station answered by hand: each answer after a wait of its own, and with a clock of its own.
      const trips = [20, 80, 30]
      const ahead = [5000, 6000, 7000]
      const main = line.join('m')
      let beats = 0
      main.onMessage((message) => {
        const { kind, clock } = message.body
        if (kind === 'hello') {
          main.send({ to: message.from, body: { kind: 'here', ...facts('m', { plays: true, claimedAt: START - 1000 }) } })
        }
        if (kind !== 'beat') return
        const nth = beats++
        setTimeout(
          () => {
            const mainClock = Date.now() + (ahead[nth] ?? 9000)
            main.send({ to: message.from, body: { kind: 'back', clock, mainClock, epoch: 'e', seq: 0, digest: '' } })
          },
          trips[nth] ?? 50,
        )
      })

      const r = station('r', { choice: 'control' })
      after(ROSTER_WAIT_MS + 100)
      // Sent and answered 20 ms apart, the main station's clock 5000 ms ahead when it answered.
      expect(r.roster.clockOffset()).toBe(5010)
      expect(r.roster.mainNow()).toBe(Date.now() + 5010)
      after(BEAT_MS)
      expect(beats).toBe(2)
      expect(r.roster.clockOffset()).toBe(5010)
      after(BEAT_MS)
      expect(beats).toBe(3)
      expect(r.roster.clockOffset()).toBe(5010)
      // Seven more, each 50 ms: the 20 ms trip is no longer among the last eight, the 30 ms one is.
      after(7 * BEAT_MS)
      expect(beats).toBe(10)
      expect(r.roster.clockOffset()).toBe(7015)
      after(BEAT_MS)
      expect(r.roster.clockOffset()).toBe(9025)
    })

    it('answers a beat with what the main station holds of the piece, and a beat says what the remote holds', () => {
      settled('a', { answers: () => ({ epoch: 'run-a:1', seq: 42, digest: 'abc' }) })
      settled('r', { choice: 'control', holds: () => ({ epoch: 'run-a:1', seq: 40 }) })
      const last = (kind: string) => line.relayed.filter((sent) => sent.message.body.kind === kind).at(-1)
      expect(last('beat')).toMatchObject({ to: 'a', message: { from: 'r', body: { epoch: 'run-a:1', seq: 40 } } })
      expect(last('back')).toMatchObject({ to: 'r', message: { from: 'a', body: { epoch: 'run-a:1', seq: 42, digest: 'abc' } } })
    })

    it('says hello again when what the page can play changes, and not when it does not', () => {
      const a = settled('a')
      const b = settled('b')
      const from = line.relayed.length
      a.roster.tell({ engineReady: true })
      expect(said('a', from)).toEqual([])
      a.roster.tell({ engineReady: false, packs: ['strings'], library: true })
      after(SETTLE_MS)
      expect(said('a', from)).toEqual(['hello'])
      expect(b.roster.snapshot.main).toMatchObject({ id: 'a', engineReady: false, packs: ['strings'], library: true })
      expect(a.roster.snapshot.self).toMatchObject({ engineReady: false, packs: ['strings'], library: true })
      expect([role(a), role(b)]).toEqual(['main', 'offered'])
    })

    it('claims when its line is back, for a remote that was switched to Play here while the line was down', () => {
      const a = settled('a')
      const r = settled('r', { choice: 'control' })
      line.cut('r')
      expect(r.roster.choose('play', { remember: true })).toEqual({ ok: true })
      expect(r.roster.snapshot).toMatchObject({ role: 'alone', line: 'connecting', self: { plays: false } })
      after(5000)
      line.restore('r')
      after(ROSTER_WAIT_MS + SETTLE_MS)
      expect(r.roster.snapshot).toMatchObject({ role: 'alone', line: 'on', self: { plays: true } })
      expect(mainOf(r)).toBe('a')
      expect(a.roster.snapshot.stations[1]).toMatchObject({ id: 'r', plays: true, remote: false })
      expect(a.lost).toEqual(['r'])
    })

    it('says a remote is signed out when the server turns its socket away, until it plays here', () => {
      settled('a')
      const r = settled('r', { choice: 'control' })
      ;(r.ends[0] as unknown as { set(status: LineStatus): void }).set('refused')
      expect(role(r)).toBe('signed-out')
      expect(r.roster.snapshot.line).toBe('refused')
      expect(r.roster.choose('play')).toEqual({ ok: true })
      expect(role(r)).toBe('alone')
    })
  })

  describe('a duplicated tab', () => {
    it('takes a station id of its own when its id answers under another run, and is listed as a second station', () => {
      const c = settled('c', { choice: 'play' })
      // A copy of the page that is station a: its id, and the claim it holds.
      const kept = { id: 'a', claimedAt: START - 5000, seenAt: START, choice: null }
      const copy = station('a', { session: memory({ [STATION_PAGE_KEY]: JSON.stringify(kept) }) })
      // The page it is a copy of answers its hello.
      copy.ends[0].send({ to: 'a', body: { kind: 'here', ...facts('a', { run: 'the-first-page', plays: true, claimedAt: START - 5000 }) } })
      after(ROSTER_WAIT_MS + SETTLE_MS)

      const id = copy.roster.station
      expect(id).not.toBe('a')
      expect(id).toMatch(/^[A-Za-z0-9_-]{1,64}$/)
      expect(readStationPage(copy.session)).toMatchObject({ id, claimedAt: null })
      expect(copy.ends).toHaveLength(2)
      expect(copy.roster.snapshot.self).toMatchObject({ id, plays: false })
      expect(listed(c)).toContain(id)
      expect(c.roster.snapshot.stations.find((entry) => entry.id === id)).toMatchObject({ here: true, plays: false })
      expect(said(id)).toContain('hello')
      // It is a station that has just opened: the one that plays is offered to it.
      expect(role(copy)).toBe('offered')
    })

    it('has the first page say hello again once the copy has let go of its id', () => {
      const a = settled('a')
      const c = settled('c', { choice: 'play' })
      const claimedAt = a.roster.snapshot.self.claimedAt
      const own = (kind: string, to?: string) =>
        line.relayed.filter(({ to: sentTo, message }) => {
          return sentTo === to && message.from === 'a' && message.body.kind === kind && message.body.run === a.roster.run
        })
      const hellos = () => own('hello').length
      expect(hellos()).toBe(1)
      // The copy says hello under the first page's id, and the first page answers it.
      a.ends[0].send({ body: { kind: 'hello', ...facts('a', { run: 'the-copy', plays: true, claimedAt }) } })
      after(SETTLE_MS)
      expect(own('here', 'a')).toHaveLength(1)
      expect(a.roster.station).toBe('a')
      // The copy takes another id and closes the socket it had under this one.
      line.gone('a', 'the-copy-socket')
      after(SETTLE_MS)
      expect(hellos()).toBe(2)
      expect([role(a), role(c), mainOf(c)]).toEqual(['main', 'alone', 'a'])
      expect(c.roster.snapshot.main?.here).toBe(true)
    })
  })
})
