// A page going into control mode and coming out of it: whole stations on the
// line the tests keep in memory, each with a page behind it (the test host of
// `agent/testing.ts`, its arrangement, and what `index.tsx` keeps beside the
// piece), so what one station does is read off the other.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { parseScore, type StorageLike } from '@kieranklaassen/live-mix'

import { createTestHost, type TestHost } from '@/agent/testing'
import type { LiveEngine } from '@/audio/live-engine'
import type { SoundLook } from '@/audio/sound-look'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import type { SessionLink } from '@/pages/live/saved-sessions'
import { createValueStore, type ValueStore } from '@/pages/live/value-store'
import { earlierSessionLinkOf } from '@/test/earlier-build'
import type { Line, LineStatus } from './cable'
import { pieceText, testStroke } from './piece-testing'
import { CLAIM_KEPT_MS, ROSTER_WAIT_MS } from './roster'
import { OWN_PIECE_KEY, Station, readOwnPiece, type OwnPiece, type StationSnapshot } from './station'
import { STATION_CHOICE_KEY, STATION_PAGE_KEY, type StationChoice } from './station-storage'
import { createTestLine, type TestLine } from './testing'

/** Lets the line deliver, what is being packed finish, and what waits its turn be sent. */
const settle = (ms = 600) => vi.advanceTimersByTimeAsync(ms)

/** Long enough for a station that opened to have come to its first decision, and for what follows from it. */
const decided = () => settle(ROSTER_WAIT_MS + 600)

/** Enough of an engine for the tools that only ask that audio has started; the test host keeps the playhead. */
const STARTED = { context: { sampleRate: 48_000 } } as unknown as LiveEngine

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

/** A session in the account that the piece on a page belongs to, changed since it was saved. */
const LINK: SessionLink = {
  id: 7,
  file: null,
  name: 'Evening',
  edited: true,
  revision: 3,
  behind: false,
  account: '5a3c9e1b7d2f4a60',
  shared: null,
  mark: null,
}

/** A page with a station: what `index.tsx` and its hooks are to the station, kept small. */
interface Page {
  id: string
  station: Station
  host: TestHost
  arrangement: Arrangement
  local: ReturnType<typeof memory>
  session: ReturnType<typeof memory>
  /** The looks of the sounds this page has decoded. */
  looks: ValueStore<ReadonlyMap<number, SoundLook>>
  /** What the page keeps beside the piece and clears when another takes the field. */
  selected: string | null
  proposal: string | null
  /** The session its own piece belongs to, and whether the piece is as it was saved. */
  link: SessionLink | null
  saved: boolean
  /** Whether its timeline runs. */
  playing: boolean
  /** What the page waits for before it lets its piece be put aside: a test holds it open. */
  pull: Promise<void>
  /** Every snapshot the station has shown, the last one last. */
  shown: StationSnapshot[]
  /** The server turns this page's socket away. */
  refuse(): void
  /** The page is gone as at a reload: nothing of it is closed, and what its tab kept stays. */
  gone(): void
  paint(id: string, startSec: number): void
  strokes(): string[]
}

interface OpenOptions {
  /** The choice the browser remembers. */
  choice?: StationChoice
  name?: string
  /** The browser's storage, where two pages share one. */
  local?: ReturnType<typeof memory>
  /** The page's storage, for a page that loads again. */
  session?: ReturnType<typeof memory>
}

let line: TestLine
let open: Page[]

beforeEach(() => {
  vi.useFakeTimers()
  // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
  vi.stubGlobal('CompressionStream', undefined)
  line = createTestLine({ seed: 7 })
  line.set({ delayMs: 5 })
  open = []
})

afterEach(() => {
  for (const page of open) page.station.close()
  vi.useRealTimers()
  vi.unstubAllGlobals()
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

/** A line's end whose socket the server can turn away, as it does a page that is signed in no longer. */
function refusable(end: Line): { line: Line; refuse(): void } {
  let refused = false
  const listeners = new Set<() => void>()
  return {
    line: {
      get status(): LineStatus {
        return refused ? 'refused' : end.status
      },
      get sock() {
        return refused ? null : end.sock
      },
      send: (relay) => {
        if (!refused) end.send(relay)
      },
      onMessage: (listener) => end.onMessage((message) => !refused && listener(message)),
      onChange: (listener) => {
        listeners.add(listener)
        const off = end.onChange(listener)
        return () => {
          listeners.delete(listener)
          off()
        }
      },
    },
    refuse() {
      refused = true
      for (const listener of [...listeners]) listener()
    },
  }
}

/** A page that opens as the station named: on the piece its tab put aside, when it kept one, as the page does. */
function page(id: string, options: OpenOptions = {}): Page {
  const local = options.local ?? memory()
  if (options.choice) local.held.set(STATION_CHOICE_KEY, options.choice)
  const session =
    options.session ?? memory({ [STATION_PAGE_KEY]: JSON.stringify({ id, claimedAt: null, seenAt: null, choice: null }) })
  const host = createTestHost({ engine: STARTED })
  const { arrangement } = host
  const kept = readOwnPiece(session)
  if (kept) arrangement.replace(parseScore(kept.piece))
  const looks = createValueStore<ReadonlyMap<number, SoundLook>>(new Map())
  let end: ReturnType<typeof refusable> | null = null
  const opened: Page = {
    id,
    host,
    arrangement,
    local,
    session,
    looks,
    selected: null,
    proposal: null,
    link: kept ? kept.link : null,
    saved: kept ? kept.saved : true,
    playing: false,
    pull: Promise.resolve(),
    shown: [],
    refuse: () => end?.refuse(),
    gone: () => {
      open = open.filter((other) => other !== opened)
    },
    paint: (stroke, startSec) => void arrangement.commit([...arrangement.strokes, testStroke(stroke, startSec)], 'Paint'),
    strokes: () => arrangement.strokes.map((stroke) => stroke.id),
    station: null as unknown as Station,
  }
  opened.station = new Station({
    line: {
      join: (as) => {
        end = refusable(line.join(as))
        return end.line
      },
    },
    arrangement,
    host: () => host,
    looks,
    about: { name: options.name ?? id.toUpperCase(), kind: 'computer', build: 'build-1', engineReady: true, packs: [], library: false },
    local,
    session,
    wakes: () => () => {},
    page: {
      ready: () => opened.pull,
      own: (): OwnPiece => ({ piece: arrangement.serialize(), link: opened.link, saved: opened.saved }),
      swap: (place) => {
        opened.playing = false
        place()
        opened.selected = null
        opened.proposal = null
      },
      restore: (own) => {
        arrangement.replace(parseScore(own.piece))
        opened.link = own.link
        opened.saved = own.saved
      },
    },
  })
  opened.station.onChange(() => opened.shown.push(opened.station.snapshot))
  opened.station.start()
  open.push(opened)
  return opened
}

/** The first station to open, which plays: the main station once it has decided. */
async function playing(id = 'a', options: OpenOptions = {}): Promise<Page> {
  const opened = page(id, options)
  await decided()
  return opened
}

/** A second station with a piece of its own, in control mode on the first and holding its piece. */
async function pair(link: SessionLink = LINK): Promise<{ a: Page; b: Page; own: string }> {
  const a = await playing('a')
  a.paint('theirs', 1)
  const b = page('b')
  b.paint('mine', 2)
  b.link = link
  b.saved = false
  await decided()
  const own = b.arrangement.serialize()
  expect(b.station.choose('control')).toEqual({ ok: true })
  await settle()
  return { a, b, own }
}

const role = (opened: Page) => opened.station.snapshot.role
const aside = (opened: Page) => opened.session.held.get(OWN_PIECE_KEY)
/** Every message of one kind a station has put on the line. */
const said = (id: string, kind: string) => line.relayed.filter(({ message }) => message.from === id && message.body.kind === kind)

describe('a station that plays', () => {
  it('has an engine and its own piece, and follows nobody', async () => {
    const a = await playing('a')
    expect(role(a)).toBe('main')
    expect(a.station.snapshot).toMatchObject({ follows: false, engine: true, piece: null, remote: null })
    expect(aside(a)).toBeUndefined()
  })

  it('is offered control mode beside another, and plays on with its own piece until it is answered', async () => {
    await playing('a')
    const b = page('b')
    b.paint('mine', 2)
    await decided()
    expect(role(b)).toBe('offered')
    expect(b.station.snapshot).toMatchObject({ follows: false, engine: true })
    expect(b.strokes()).toEqual(['mine'])
  })

  it('refuses Control mode when no other station plays, and stays as it is', async () => {
    const a = await playing('a')
    expect(a.station.choose('control')).toEqual({ ok: false, why: 'no-main' })
    await settle()
    expect(a.station.snapshot).toMatchObject({ role: 'main', follows: false, engine: true })
  })
})

describe('entering control mode', () => {
  it('shows the main station\'s piece, has no engine, and keeps its own piece aside in memory and in the tab', async () => {
    const { a, b, own } = await pair()
    expect(role(b)).toBe('remote')
    expect(b.station.snapshot).toMatchObject({ follows: true, engine: false })
    expect(b.station.snapshot.piece?.state).toBe('following')
    expect(pieceText(b.arrangement)).toBe(pieceText(a.arrangement))
    expect(b.strokes()).toEqual(['theirs'])
    expect(readOwnPiece(b.session)).toEqual({ piece: own, link: LINK, saved: false })
    // The main station plays on as it did.
    expect(a.station.snapshot).toMatchObject({ role: 'main', follows: false, engine: true })
  })

  it('stays on its own piece, with its engine, until the main station\'s piece is whole in hand', async () => {
    const a = await playing('a')
    a.paint('theirs', 1)
    const b = page('b')
    b.paint('mine', 2)
    await decided()
    // The piece is a while on its way.
    line.set({ delayMs: 400 })
    b.station.choose('control')
    await settle(300)
    expect(role(b)).toBe('remote')
    expect(b.station.snapshot).toMatchObject({ follows: false, engine: true })
    expect(b.station.snapshot.piece?.state).toBe('waiting')
    expect(b.strokes()).toEqual(['mine'])
    expect(aside(b)).toBeUndefined()
    await settle(1200)
    expect(b.station.snapshot).toMatchObject({ follows: true, engine: false })
    expect(b.strokes()).toEqual(['theirs'])
  })

  it('stops what plays and takes its engine down before the main station\'s piece is on the field', async () => {
    const a = await playing('a')
    a.paint('theirs', 1)
    const b = page('b')
    b.paint('mine', 2)
    await decided()
    b.playing = true
    /** What the page saw at each change: whether it still had an engine, and whose piece was on its field. */
    const seen: string[] = []
    b.station.onChange(() => {
      const { follows, engine } = b.station.snapshot
      seen.push(`${follows ? 'follows' : 'own'} ${engine ? 'engine' : 'silent'} ${b.playing ? 'playing' : 'stopped'} ${b.strokes().join()}`)
    })
    b.station.choose('control')
    await settle()
    const entering = seen.filter((line) => line.startsWith('follows'))
    // Frozen first, with its own piece still there; then silent, still on its own piece; only then the other piece.
    expect(entering[0]).toBe('follows engine playing mine')
    expect(entering[1]).toBe('follows silent stopped mine')
    expect(seen[seen.length - 1]).toBe('follows silent stopped theirs')
  })

  it('puts aside a stroke painted between the press on Control mode and the piece arriving', async () => {
    const a = await playing('a')
    const b = page('b')
    b.paint('mine', 2)
    await decided()
    line.set({ delayMs: 200 })
    b.station.choose('control')
    await settle(100)
    b.paint('late', 6)
    await settle(1500)
    expect(b.station.snapshot.follows).toBe(true)
    expect(b.strokes()).toEqual([])
    // Nothing of this station's own went to the main station.
    expect(a.strokes()).toEqual([])
    b.station.choose('play')
    await settle(1500)
    expect(b.strokes()).toEqual(['mine', 'late'])
  })

  it('waits for the page to say its piece is ready, and puts aside what is on the field then', async () => {
    await playing('a')
    const b = page('b')
    b.paint('mine', 2)
    await decided()
    // The page-start look at the account is still out, and brings another piece.
    let arrived = () => {}
    b.pull = new Promise((resolve) => {
      arrived = resolve
    })
    b.station.choose('control')
    await settle(2000)
    expect(b.station.snapshot).toMatchObject({ role: 'remote', follows: false, engine: true })
    expect(aside(b)).toBeUndefined()
    b.arrangement.replace()
    b.paint('pulled', 3)
    const pulled = b.arrangement.serialize()
    arrived()
    await settle()
    expect(b.station.snapshot.follows).toBe(true)
    expect(readOwnPiece(b.session)?.piece).toBe(pulled)
  })

  it('puts nothing aside when the main station goes before its piece has come', async () => {
    const a = await playing('a')
    const b = page('b')
    b.paint('mine', 2)
    await decided()
    line.cut('a')
    b.station.choose('control')
    await settle()
    line.gone('a')
    await settle()
    expect(role(b)).toBe('waiting')
    expect(b.station.snapshot.follows).toBe(false)
    expect(aside(b)).toBeUndefined()
    expect(b.strokes()).toEqual(['mine'])
    // Play here is the way out, and its piece never left.
    b.station.choose('play')
    await settle()
    expect(b.station.snapshot).toMatchObject({ follows: false, engine: true })
    expect(b.strokes()).toEqual(['mine'])
    expect(a.strokes()).toEqual([])
  })
})

describe('a browser remembered as a remote', () => {
  it('starts no engine before its first decision, and starts one when it finds no main station', async () => {
    const b = page('b', { choice: 'control' })
    expect(b.station.snapshot).toMatchObject({ role: 'looking', engine: false })
    await settle(ROSTER_WAIT_MS - 100)
    expect(b.station.snapshot).toMatchObject({ role: 'looking', engine: false })
    await settle(700)
    expect(b.station.snapshot).toMatchObject({ role: 'alone-unclaimed', engine: true, follows: false })
  })

  it('never has an engine when it finds a main station and goes into control mode by itself', async () => {
    const a = await playing('a')
    a.paint('theirs', 1)
    const b = page('b', { choice: 'control' })
    await decided()
    expect(b.station.snapshot).toMatchObject({ role: 'remote', follows: true, engine: false })
    expect(b.shown.every((snapshot) => !snapshot.engine)).toBe(true)
    expect(b.strokes()).toEqual(['theirs'])
  })
})

describe('leaving control mode', () => {
  it('gives the station its own piece back byte for byte, with its marks, and its engine', async () => {
    const { a, b, own } = await pair()
    // Worked on the main station's piece for a while.
    b.paint('added', 5)
    await settle()
    expect(a.strokes()).toEqual(['theirs', 'added'])
    b.link = null
    b.saved = true
    expect(b.station.choose('play')).toEqual({ ok: true })
    await settle()
    expect(role(b)).toBe('alone')
    expect(b.station.snapshot).toMatchObject({ follows: false, engine: true, piece: null, remote: null })
    expect(b.arrangement.serialize()).toBe(own)
    expect(b.link).toEqual(LINK)
    expect(b.saved).toBe(false)
    expect(aside(b)).toBeUndefined()
    // The main station keeps the piece that was worked on, and what is done here now stays here.
    b.paint('after', 8)
    await settle()
    expect(a.strokes()).toEqual(['theirs', 'added'])
    expect(b.strokes()).toEqual(['mine', 'after'])
  })

  it('has its own history again, and none of the main station\'s', async () => {
    const { b } = await pair()
    b.station.choose('play')
    await settle()
    b.paint('after', 8)
    expect(b.arrangement.snapshot.canUndo).toBe(true)
    b.arrangement.undo()
    expect(b.strokes()).toEqual(['mine'])
  })

  it('comes back from the tab\'s storage after the remote was loaded again', async () => {
    const { a, b, own } = await pair()
    // The page loads again: a new page with what the tab kept.
    b.gone()
    const again = page('b', { session: b.session, local: b.local })
    // It opens on its own piece, not on the main station's.
    expect(again.arrangement.serialize()).toBe(own)
    expect(again.link).toEqual(LINK)
    await decided()
    // It was a remote, so it is one again without being asked.
    expect(again.station.snapshot).toMatchObject({ role: 'remote', follows: true, engine: false })
    expect(pieceText(again.arrangement)).toBe(pieceText(a.arrangement))
    again.station.choose('play')
    await settle()
    expect(again.arrangement.serialize()).toBe(own)
    expect(again.link).toEqual(LINK)
    expect(again.saved).toBe(false)
    expect(aside(again)).toBeUndefined()
  })

  it('leaves first when the station is closed, as it is for signing out, so its own piece is what remains', async () => {
    const { a, b, own } = await pair()
    b.station.close()
    expect(b.station.snapshot).toMatchObject({ follows: false, engine: true })
    expect(b.arrangement.serialize()).toBe(own)
    expect(b.link).toEqual(LINK)
    expect(aside(b)).toBeUndefined()
    // It follows nothing from here on.
    a.paint('later', 9)
    await settle()
    expect(b.strokes()).toEqual(['mine'])
  })

  it('restores its own piece and says it is signed out when the server turns its socket away', async () => {
    const { b, own } = await pair()
    b.refuse()
    await settle()
    expect(role(b)).toBe('signed-out')
    expect(b.station.snapshot).toMatchObject({ follows: false, engine: true, line: 'refused' })
    expect(b.arrangement.serialize()).toBe(own)
    expect(b.link).toEqual(LINK)
    expect(aside(b)).toBeUndefined()
  })
})

describe('a remote', () => {
  it('clears what the page keeps of a piece when the main station sends another whole', async () => {
    const { a, b } = await pair()
    b.selected = 'theirs'
    b.proposal = 'proposal-1'
    // An edit of the same piece clears nothing.
    a.paint('more', 4)
    await settle()
    expect(b.strokes()).toEqual(['theirs', 'more'])
    expect([b.selected, b.proposal]).toEqual(['theirs', 'proposal-1'])
    // The main station's page loads again, and comes back with its piece.
    a.gone()
    const again = page('a', { session: a.session, local: a.local })
    again.paint('reloaded', 7)
    await decided()
    await settle(5000)
    expect(role(again)).toBe('main')
    expect(role(b)).toBe('remote')
    expect(b.strokes()).toEqual(['reloaded'])
    expect([b.selected, b.proposal]).toEqual([null, null])
    expect(b.station.snapshot).toMatchObject({ follows: true, engine: false })
  })

  it('is on the same piece to whoever waited on it when the main station\'s piece is put in place again, and on another when that station has another', async () => {
    const { a, b } = await pair()
    const piece = b.arrangement.piece
    const adopt = vi.spyOn(b.arrangement, 'adopt')
    // Both paint in the same moment: the remote's page is made again around the main station's stroke,
    // and holds that station's piece itself once nothing of its own is on its way.
    a.paint('on-main', 4)
    b.paint('on-remote', 6)
    await settle(2000)
    expect(pieceText(b.arrangement)).toBe(pieceText(a.arrangement))
    expect(adopt).toHaveBeenCalled()
    expect(b.arrangement.piece).toBe(piece)
    // Another piece of the main station's is another piece here.
    a.arrangement.replace(parseScore(pieceText(new Arrangement())))
    await settle(2000)
    expect(pieceText(b.arrangement)).toBe(pieceText(a.arrangement))
    expect(b.arrangement.piece).toBeGreaterThan(piece)
  })

  it('sends what is pressed to the main station, and knows its status and the looks of its sounds', async () => {
    const { a, b } = await pair()
    const remote = b.station.snapshot.remote!
    let outcome: unknown
    void remote.commands.call('set_transport', { state: 'playing' }).then((answered) => {
      outcome = answered
    })
    await settle()
    expect(outcome).toMatchObject({ ok: true })
    expect(a.host.page.transport).toBe('playing')
    expect(b.host.page.transport).toBe('stopped')
    a.station.changed()
    await settle()
    expect(remote.status.transport.get()?.state).toBe('playing')
    // The sound of the stroke finishes decoding on the main station.
    const look: SoundLook = { peaks: { min: new Float32Array([-0.5, -1]), max: new Float32Array([0.5, 1]) }, analysis: null, durationSec: 10 }
    a.looks.set(new Map([[7, look]]))
    await settle()
    expect(remote.looks.get().get(7)?.durationSec).toBe(10)
    expect(remote.follower.status.state).toBe('following')
  })

  it('has undo done on the main station, whose history is the one there is', async () => {
    const { a, b } = await pair()
    b.paint('added', 5)
    await settle()
    a.station.changed()
    await settle()
    expect(b.arrangement.snapshot.canUndo).toBe(true)
    b.arrangement.undo()
    await settle()
    expect(a.strokes()).toEqual(['theirs'])
    expect(b.strokes()).toEqual(['theirs'])
  })

  it('does not run a tool for a station that is not its remote', async () => {
    const a = await playing('a')
    const b = page('b')
    await decided()
    // A station that plays beside it says a call all the same.
    const calls = said('a', 'ack').length
    b.station.wire?.send({ kind: 'call', id: 'b-run:1', tool: 'set_transport', args: { state: 'playing' }, pressedAt: Date.now(), by: 'person' }, 'a')
    await settle()
    expect(said('a', 'ack')).toHaveLength(calls)
    expect(a.host.page.transport).toBe('stopped')
  })

  it('keeps the piece and takes no edit while its main station is gone', async () => {
    const { a, b } = await pair()
    const held = pieceText(b.arrangement)
    line.cut('a')
    line.gone('a')
    await settle()
    expect(role(b)).toBe('waiting')
    expect(b.station.snapshot).toMatchObject({ follows: true, engine: false })
    const ops = said('b', 'op').length
    b.paint('refused', 6)
    await settle()
    expect(pieceText(b.arrangement)).toBe(held)
    expect(b.strokes()).toEqual(['theirs'])
    // The main station is back: the remote is one again by itself, and the edit is nowhere.
    line.restore('a')
    await settle(6000)
    expect(role(b)).toBe('remote')
    expect(said('b', 'op')).toHaveLength(ops)
    expect(a.strokes()).toEqual(['theirs'])
    expect(b.strokes()).toEqual(['theirs'])
    // From here on its edits are taken again.
    b.paint('taken', 6)
    await settle()
    expect(a.strokes()).toEqual(['theirs', 'taken'])
  })

  it('follows the next station that plays when its main station goes into control mode, and takes that one\'s piece', async () => {
    const { a, b } = await pair()
    const c = page('c', { choice: 'play' })
    c.paint('third', 3)
    await decided()
    expect(role(c)).toBe('alone')
    b.selected = 'theirs'
    expect(a.station.choose('control')).toEqual({ ok: true })
    await settle(6000)
    expect(role(c)).toBe('main')
    expect(b.station.snapshot.main?.id).toBe('c')
    expect(b.station.snapshot).toMatchObject({ role: 'remote', follows: true, engine: false })
    expect(b.strokes()).toEqual(['third'])
    expect(b.selected).toBeNull()
    expect(a.station.snapshot).toMatchObject({ role: 'remote', follows: true, engine: false })
    expect(a.strokes()).toEqual(['third'])
    // Each has its own piece aside still.
    expect(readOwnPiece(a.session)?.piece).toContain('theirs')
    expect(readOwnPiece(b.session)?.piece).toContain('mine')
  })

  it('is not shown anew for an edit of its own that the main station takes as it was sent', async () => {
    const { a, b } = await pair()
    const before = b.station.snapshot
    const shown = b.shown.length
    b.paint('on-remote', 6)
    // Sent, and not answered yet: the follower counts it, and the station's picture is the one it was.
    expect(b.station.snapshot.remote?.follower.status.pending).toBe(1)
    expect(b.station.snapshot).toBe(before)
    await settle()
    expect(a.strokes()).toEqual(['theirs', 'on-remote'])
    expect(b.station.snapshot.remote?.follower.status).toMatchObject({ state: 'following', pending: 0, refused: 0 })
    expect(b.station.snapshot).toBe(before)
    expect(b.shown).toHaveLength(shown)
  })
})

describe('a deploy, which drops every station\'s line at once', () => {
  it('ends with the remote attached and in step, its own piece still put aside', async () => {
    const { a, b, own } = await pair()
    b.selected = 'theirs'
    const snaps = said('a', 'snap').length
    for (const id of ['a', 'b']) line.cut(id)
    // Both go on working while the server is away.
    a.paint('on-main', 4)
    b.paint('on-remote', 6)
    await settle(800)
    line.restore('b')
    await settle(150)
    line.restore('a')
    await settle(CLAIM_KEPT_MS / 3)
    expect(role(a)).toBe('main')
    expect(role(b)).toBe('remote')
    expect(b.station.snapshot).toMatchObject({ follows: true, engine: false, line: 'on' })
    expect(b.station.snapshot.remote?.follower.status).toMatchObject({ state: 'following', pending: 0 })
    expect(pieceText(b.arrangement)).toBe(pieceText(a.arrangement))
    expect(a.strokes()).toEqual(['theirs', 'on-main', 'on-remote'])
    // It caught up from where it was: the piece was not sent whole again, and the page kept what it had selected.
    expect(said('a', 'snap')).toHaveLength(snaps)
    expect(b.selected).toBe('theirs')
    expect(readOwnPiece(b.session)).toEqual({ piece: own, link: LINK, saved: false })
    b.station.choose('play')
    await settle()
    expect(b.arrangement.serialize()).toBe(own)
  })
})

describe('the piece a tab keeps aside', () => {
  it('is nothing where none was kept, or what was kept cannot be read', () => {
    expect(readOwnPiece(null)).toBeNull()
    expect(readOwnPiece(memory())).toBeNull()
    expect(readOwnPiece(memory({ [OWN_PIECE_KEY]: 'not json' }))).toBeNull()
    expect(readOwnPiece(memory({ [OWN_PIECE_KEY]: '{"piece":"{}","link":null,"saved":true}' }))).toBeNull()
  })

  it('is read back as it was put aside, with a link only where it had one', async () => {
    const { b, own } = await pair()
    expect(readOwnPiece(b.session)).toEqual({ piece: own, link: LINK, saved: false })
    const a2 = page('d')
    a2.paint('plain', 1)
    await decided()
    const plain = a2.arrangement.serialize()
    a2.station.choose('control')
    await settle()
    expect(readOwnPiece(a2.session)).toEqual({ piece: plain, link: null, saved: true })
  })

  it('keeps a link to someone else\'s piece where a page of the build before reads none', async () => {
    const shared: SessionLink = { ...LINK, shared: { by: 'Robin' }, mark: 'mark-1' }
    const { b, own } = await pair(shared)
    const kept = JSON.parse(aside(b) ?? 'null') as { link: unknown }
    // To that build the piece is saved nowhere: it would otherwise save it over its owner's by its own rules.
    expect(earlierSessionLinkOf(kept.link)).toBeNull()
    expect(readOwnPiece(b.session)).toEqual({ piece: own, link: shared, saved: false })
    // Back out of control mode, the page has the link as it gave it.
    b.station.choose('play')
    await settle()
    expect(b.link).toEqual(shared)
  })
})
