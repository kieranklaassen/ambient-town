// @vitest-environment jsdom
//
// A page that goes into control mode and comes out of it, as its hooks see
// it: the autosave and the saved sessions hold still while the field holds a
// main station's piece, and the page gets its own piece back with its marks.
// The stations are on the line the tests keep in memory, the account is a
// server in memory, and the engine is a stand-in.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, render, renderHook, waitFor } from '@testing-library/react'
import { useCallback, useMemo, useRef, useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { parseScore, type Score } from '@kieranklaassen/live-mix'

import { createTestHost, memoryStorage } from '@/agent/testing'
import { LiveEngine } from '@/audio/live-engine'
import { LIVE_MIX_REF } from '@/audio/render-stamp'
import type { SoundLook } from '@/audio/sound-look'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { ARRANGEMENT_STORAGE_KEY, SAVE_DELAY_MS, readStoredArrangement, storeArrangement } from '@/pages/live/arrangement-storage'
import { MadeLibrary } from '@/pages/live/made-library'
import {
  SESSION_LINK_KEY,
  ServerError,
  SessionConflict,
  packSession,
  readSessionLink,
  storeSessionLink,
  type SavedSession,
  type SessionDraft,
  type SessionLink,
  type SessionServer,
} from '@/pages/live/saved-sessions'
import type { SoundFileHost } from '@/pages/live/session-audio-files'
import { SIGNED_OUT_NOTE } from '@/pages/live/station-words'
import { useArrangement } from '@/pages/live/use-arrangement'
import { useAudioStart, type AudioStatus } from '@/pages/live/use-audio-start'
import { useSavedSessions } from '@/pages/live/use-saved-sessions'
import { useStation, useStationSwitches, type PageStation } from '@/pages/live/use-station'
import { createValueStore, useValue } from '@/pages/live/value-store'
import type { Line, LineStatus } from '@/station/cable'
import { pieceText, testStroke } from '@/station/piece-testing'
import { ROSTER_WAIT_MS } from '@/station/roster'
import { OWN_PIECE_KEY, Station, readOwnPiece, type OwnPiece, type StationLine } from '@/station/station'
import { STATION_CHOICE_KEY, STATION_PAGE_KEY } from '@/station/station-storage'
import { createTestLine, type TestLine } from '@/station/testing'

import { memoryTakeShelf } from './take-shelf'

afterEach(() => {
  cleanup()
  vi.useRealTimers()
  vi.restoreAllMocks()
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

const OWNER = { email: 'kieran@example.com' }

const ids = (arrangement: Arrangement) => arrangement.strokes.map((stroke) => stroke.id)
const paint = (arrangement: Arrangement, id: string, startSec = 2) =>
  void arrangement.commit([...arrangement.strokes, testStroke(id, startSec)], 'Paint')

/** A piece with one stroke under the id given, as another station or another tab would hold it. */
function pieceWith(id: string): Arrangement {
  const arrangement = new Arrangement()
  paint(arrangement, id)
  return arrangement
}

/** The account as the Rails app keeps it: sessions by id with a count of their saves, and every request it was sent. */
function fakeAccount() {
  const kept = new Map<number, SavedSession>()
  const calls: string[] = []
  /** A request named here waits until `release` is called. */
  const held = new Map<string, Promise<void>>()
  let lastId = 0
  let clock = 0
  const state = { signedIn: true }
  const asked = async (call: string) => {
    calls.push(call)
    if (!state.signedIn) throw new ServerError('Sign in to save sessions and open them again.', 401)
    await held.get(call.split(' ')[0])
  }
  const summary = ({ id, name, updatedAt, revision }: SavedSession) => ({ id, name, updatedAt, revision })
  const server: SessionServer = {
    async signIn() {
      state.signedIn = true
      return OWNER
    },
    async signOut() {
      calls.push('signOut')
      state.signedIn = false
    },
    async list() {
      await asked('list')
      return { own: [...kept.values()].map(summary), shared: null, account: null }
    },
    async open(id) {
      await asked(`open ${id}`)
      const saved = kept.get(id)
      if (!saved) throw new ServerError('That saved session is gone.', 404)
      return JSON.parse(JSON.stringify(saved)) as SavedSession
    },
    async save({ id, revision, name, score, made, takes, files = [] }: SessionDraft) {
      await asked(id === undefined ? 'create' : `update ${id}`)
      const before = id === undefined ? undefined : kept.get(id)
      if (before && revision !== undefined && revision !== before.revision) {
        throw new SessionConflict('This session was saved from somewhere else since it was opened here.', summary(before))
      }
      const saved = JSON.parse(
        JSON.stringify({
          id: id ?? ++lastId,
          name,
          updatedAt: new Date(Date.UTC(2026, 9, 4, 4, 0, ++clock)).toISOString(),
          revision: before ? (before.revision ?? 0) + 1 : 0,
          score,
          made,
          takes,
          files,
        }),
      ) as SavedSession
      kept.set(saved.id, saved)
      return summary(saved)
    },
    async remove(id) {
      await asked(`remove ${id}`)
      kept.delete(id)
    },
    takes: async () => [],
    async uploadTake() {},
    async takeAudio() {
      throw new ServerError('The audio of that take is not in your account.', 404)
    },
    soundFiles: async () => [],
    async uploadSoundFile() {},
    async soundFile() {
      throw new ServerError("That sound's file is not in your account.", 404)
    },
  }
  return {
    server,
    kept,
    calls,
    state,
    /** Holds every request of one kind (`open`, `list`) until what this returns is called. */
    hold(kind: string): () => void {
      let release = () => {}
      held.set(
        kind,
        new Promise((resolve) => {
          release = () => {
            held.delete(kind)
            resolve()
          }
        }),
      )
      return release
    },
    /** Saves the session again as another machine would: over what the account has, with a stroke more. */
    async savedElsewhere(id: number, stroke: string): Promise<void> {
      const theirs = kept.get(id)!
      const arrangement = new Arrangement(theirs.score as Score)
      paint(arrangement, stroke, 9)
      await server.save({ id, revision: theirs.revision ?? undefined, name: theirs.name, ...packSession(arrangement.serialize(), new MadeLibrary()) })
    },
    /** The strokes of the account's copy of a session. */
    strokes(id: number): string[] {
      return ids(new Arrangement(kept.get(id)!.score as Score))
    },
  }
}

/** A browser that reaches no audio file: the sounds of these pieces are carried by name alone. */
const NO_FILES: SoundFileHost = {
  listed: () => null,
  async fetch() {
    throw new Error('Sound fetch failed (404)')
  },
  async decode() {
    throw new Error('Unable to decode audio data')
  },
}

const MAIN = 'Mac app'

/** The saved sessions of a page, with the switch its station turns. */
function sessionsPage({
  account = fakeAccount(),
  arrangement = new Arrangement(),
  storage = memoryStorage(),
  own = null,
}: {
  account?: ReturnType<typeof fakeAccount>
  arrangement?: Arrangement
  storage?: ReturnType<typeof memoryStorage>
  own?: Pick<OwnPiece, 'link' | 'saved'> | null
} = {}) {
  const follows = createValueStore(false)
  const made = new MadeLibrary()
  const takes = memoryTakeShelf().shelf
  const hook = renderHook(() =>
    useSavedSessions({
      server: account.server,
      account: OWNER,
      arrangement,
      made,
      takes,
      storage,
      swap: (score) => arrangement.replace(score ?? undefined),
      soundFiles: NO_FILES,
      station: { follows, main: () => MAIN, own },
    }),
  )
  return {
    account,
    arrangement,
    storage,
    follows,
    get sessions() {
      return hook.result.current
    },
    /** Lets what the page asked of the account be answered. */
    settle: () => act(async () => void (await hook.result.current.settled())),
  }
}

/** A page whose piece is saved to the account as "Evening", with one stroke. */
async function linked() {
  const page = sessionsPage()
  await page.settle()
  paint(page.arrangement, 'mine')
  await act(async () => void (await page.sessions.save('Evening')))
  expect(page.sessions.current).toMatchObject({ id: 1, name: 'Evening', edited: false })
  return page
}

/** The station goes into control mode: the main station's piece takes the field. */
function enter(page: { follows: { set(value: boolean): void }; arrangement: Arrangement }, theirs = pieceWith('theirs')): void {
  act(() => {
    page.follows.set(true)
    page.arrangement.adopt(theirs.score)
  })
}

/** And leaves it: its own piece is put back, and then the switch says so. */
function leave(page: { follows: { set(value: boolean): void }; arrangement: Arrangement }, own: Score): void {
  act(() => {
    page.arrangement.replace(own)
    page.follows.set(false)
  })
}

describe('the saved sessions while the station is a remote', () => {
  it('ask the account nothing and leave the link alone, whatever happens to the piece on the field', async () => {
    const page = await linked()
    const link = readSessionLink(page.storage)
    enter(page)
    page.account.calls.length = 0
    act(() => paint(page.arrangement, 'on the main station', 6))

    // The window comes back to the front, and the page would look at the account.
    let did: unknown = 'not asked'
    await act(async () => void (did = await page.sessions.sync({ pull: true })))
    expect(did).toBeNull()
    expect(page.account.calls).toEqual([])
    expect(page.sessions.current).toEqual(link)
    expect(readSessionLink(page.storage)).toEqual(link)
    expect(page.sessions.unsaved).toBe(false)
  })

  it('refuse to save, open or start a session, in the line that names the main station', async () => {
    const page = await linked()
    enter(page)
    page.account.calls.length = 0
    const line = 'Sessions are opened and saved on the main station, Mac app. Or press Play here.'
    await expect(page.sessions.save()).rejects.toThrow(line)
    await expect(page.sessions.save('Copy', { copy: true })).rejects.toThrow(line)
    await expect(page.sessions.open(1)).rejects.toThrow(line)
    await expect(page.sessions.remove(1)).rejects.toThrow(line)
    await expect(page.sessions.saveFile()).rejects.toThrow(line)
    await expect(page.sessions.openFile()).rejects.toThrow(line)
    await expect(page.sessions.settle('mine')).rejects.toThrow(line)
    expect(() => page.sessions.startNew()).toThrow(line)
    expect(page.account.calls).toEqual([])
    // The main station's piece is still on the field, and the account's copy is this station's own.
    expect(ids(page.arrangement)).toEqual(['theirs'])
    expect(page.account.strokes(1)).toEqual(['mine'])
  })

  it('does not let a look at the account that was under way put a session on the field', async () => {
    const page = await linked()
    await page.account.savedElsewhere(1, 'elsewhere')
    const answer = page.account.hold('open')
    let did: Promise<unknown> = Promise.resolve()
    act(() => {
      did = page.sessions.sync({ pull: true })
    })
    await waitFor(() => expect(page.account.calls).toContain('open 1'))
    enter(page)
    await act(async () => {
      answer()
      await did
    })
    expect(ids(page.arrangement)).toEqual(['theirs'])
  })

  it('save nothing of the main station\'s piece for a save that waited its turn as the station became one', async () => {
    const page = await linked()
    page.account.calls.length = 0
    act(() => paint(page.arrangement, 'more', 3))
    const answer = page.account.hold('update')
    let first: Promise<unknown> = Promise.resolve()
    let second: Promise<unknown> = Promise.resolve()
    act(() => {
      first = page.sessions.save()
      // An agent asks for a copy while that save is out: it waits its turn.
      second = page.sessions.save('Night', { copy: true }).then(
        () => null,
        (error: unknown) => error,
      )
    })
    await waitFor(() => expect(page.account.calls).toContain('update 1'))
    enter(page)
    let said: unknown = null
    await act(async () => {
      answer()
      await first
      said = await second
    })
    // The copy was asked of this station's own piece: the main station's is not saved under its name,
    // and the line says where sessions are saved now.
    expect(said).toMatchObject({ message: 'Sessions are opened and saved on the main station, Mac app. Or press Play here.' })
    expect(page.account.calls).not.toContain('create')
    expect([...page.account.kept.values()].map((saved) => saved.name)).toEqual(['Evening'])
    // The save that was out had this station's own piece in hand, and the account has it.
    expect(page.account.strokes(1)).toEqual(['mine', 'more'])
    expect(ids(page.arrangement)).toEqual(['theirs'])
  })
})

describe('the saved sessions when the station plays again', () => {
  it('have a piece that was as it was saved marked so still, and mark the next edit', async () => {
    const page = await linked()
    const own = page.arrangement.score
    enter(page)
    act(() => paint(page.arrangement, 'on the main station', 6))
    leave(page, own)
    expect(page.sessions.current).toMatchObject({ id: 1, edited: false })
    expect(page.sessions.unsaved).toBe(false)
    act(() => paint(page.arrangement, 'after', 8))
    expect(page.sessions.current).toMatchObject({ id: 1, edited: true })
    expect(readSessionLink(page.storage)).toMatchObject({ id: 1, edited: true })
  })

  it('have a piece that had changed since its save marked so still, and the next save goes over the account\'s copy', async () => {
    const page = await linked()
    act(() => paint(page.arrangement, 'unsaved', 5))
    expect(page.sessions.current).toMatchObject({ id: 1, edited: true, revision: 0 })
    const own = page.arrangement.score
    enter(page)
    // Another tab of the browser wrote its own link meanwhile.
    storeSessionLink(page.storage, { id: 9, file: null, name: 'Another tab', edited: false, revision: 4, behind: false })
    leave(page, own)
    expect(page.sessions.current).toMatchObject({ id: 1, name: 'Evening', edited: true, revision: 0 })
    expect(page.sessions.unsaved).toBe(true)
    expect(readSessionLink(page.storage)).toMatchObject({ id: 1, name: 'Evening', edited: true })

    // A look at the account, allowed to bring a newer save by itself, leaves the piece where it is.
    let did: unknown
    await act(async () => void (did = await page.sessions.sync({ pull: true })))
    expect(did).toBeNull()
    expect(ids(page.arrangement)).toEqual(['mine', 'unsaved'])
    // And Save puts it over the account's copy: the same session, not refused, not another one.
    await act(async () => void (await page.sessions.save()))
    expect(page.account.strokes(1)).toEqual(['mine', 'unsaved'])
    expect([...page.account.kept.keys()]).toEqual([1])
    expect(page.sessions.current).toMatchObject({ id: 1, edited: false, revision: 1 })
  })

  it('ask which save stays when the account has a newer one than a piece that had changed, and do not take it', async () => {
    const page = await linked()
    act(() => paint(page.arrangement, 'unsaved', 5))
    const own = page.arrangement.score
    enter(page)
    await page.account.savedElsewhere(1, 'elsewhere')
    leave(page, own)
    let did: unknown
    await act(async () => void (did = await page.sessions.sync({ pull: true })))
    expect(did).toBe('newer')
    expect(page.sessions.newer).toMatchObject({ mine: true })
    expect(ids(page.arrangement)).toEqual(['mine', 'unsaved'])
  })
})

describe('what the saved sessions tell the station', () => {
  it('says the piece is ready only once the look at the account made as the page opened has ended', async () => {
    const account = fakeAccount()
    const first = sessionsPage({ account })
    await first.settle()
    paint(first.arrangement, 'mine')
    await act(async () => void (await first.sessions.save('Evening')))
    await account.savedElsewhere(1, 'elsewhere')

    // The page opens again on what the browser kept, and the account has a newer save.
    const answer = account.hold('open')
    const page = sessionsPage({ account, arrangement: new Arrangement(first.arrangement.score), storage: first.storage })
    let ready = false
    void page.sessions.settled().then(() => {
      ready = true
    })
    await waitFor(() => expect(account.calls).toContain('open 1'))
    expect(ready).toBe(false)
    expect(ids(page.arrangement)).toEqual(['mine'])
    await act(async () => answer())
    await waitFor(() => expect(ready).toBe(true))
    expect(ids(page.arrangement)).toEqual(['mine', 'elsewhere'])
    expect(page.sessions.marks()).toMatchObject({ link: { id: 1, edited: false, revision: 1 }, saved: true })
  })

  it('says the marks of the piece: its link, and whether it is as it was saved', async () => {
    const page = await linked()
    expect(page.sessions.marks()).toEqual({ link: page.sessions.current, saved: true })
    act(() => paint(page.arrangement, 'unsaved', 5))
    expect(page.sessions.marks()).toMatchObject({ link: { id: 1, edited: true }, saved: false })
    // A piece that belongs to no session and has something on it would be lost: it is not as saved.
    const loose = sessionsPage()
    await loose.settle()
    act(() => paint(loose.arrangement, 'mine'))
    expect(loose.sessions.marks()).toEqual({ link: null, saved: false })
  })
})

describe('a page that opens on the piece its tab put aside', () => {
  const LINK: SessionLink = { id: 1, file: null, name: 'Evening', edited: true, revision: 0, behind: false }

  it('has the link that was put aside with it, not the one another tab left in the browser', async () => {
    const storage = memoryStorage()
    storeSessionLink(storage, { id: 9, file: null, name: 'Another tab', edited: false, revision: 4, behind: false })
    const page = sessionsPage({ storage, arrangement: pieceWith('mine'), own: { link: LINK, saved: false } })
    await page.settle()
    expect(page.sessions.current).toEqual(LINK)
    expect(page.sessions.unsaved).toBe(true)
  })

  it('counts a piece that was as it was saved as saved, until it is edited', async () => {
    const page = sessionsPage({ arrangement: pieceWith('mine'), own: { link: { ...LINK, edited: false }, saved: true } })
    await page.settle()
    expect(page.sessions.unsaved).toBe(false)
    act(() => paint(page.arrangement, 'after', 8))
    expect(page.sessions.current).toMatchObject({ id: 1, edited: true })
  })
})

describe('the autosave of a page with a station', () => {
  /** The autosave of a page, with the switch its station turns. */
  function autosave(storage = memoryStorage(), own: string | null = null) {
    const follows = createValueStore(false)
    const stored = vi.fn()
    const hook = renderHook(() => useArrangement(storage, { follows, own, onStored: stored }))
    return { storage, follows, stored, arrangement: hook.result.current.arrangement, hook }
  }
  const keptIds = (storage: ReturnType<typeof memoryStorage>) => {
    const kept = readStoredArrangement(storage)
    return kept ? ids(new Arrangement(kept)) : null
  }

  it('opens on the piece the tab put aside, not on what the browser kept', () => {
    vi.useFakeTimers()
    // Another tab of the browser wrote its piece to the autosave they share.
    const other = autosave()
    act(() => paint(other.arrangement, 'the other tab'))
    act(() => void vi.advanceTimersByTime(SAVE_DELAY_MS))
    expect(keptIds(other.storage)).toEqual(['the other tab'])
    other.hook.unmount()

    const page = autosave(other.storage, pieceWith('mine').serialize())
    expect(ids(page.arrangement)).toEqual(['mine'])
    expect(page.hook.result.current.drawnAtOpen).toBe(false)
    // Opening wrote nothing: the other tab's piece is still what the browser has.
    expect(keptIds(page.storage)).toEqual(['the other tab'])
  })

  it('writes nothing while the field holds a main station\'s piece, and its own piece at once when that is back', () => {
    vi.useFakeTimers()
    const page = autosave()
    act(() => paint(page.arrangement, 'mine'))
    act(() => void vi.advanceTimersByTime(SAVE_DELAY_MS))
    const own = page.arrangement.score
    const before = page.storage.data.get(ARRANGEMENT_STORAGE_KEY)

    enter(page)
    act(() => paint(page.arrangement, 'on the main station', 6))
    act(() => void vi.advanceTimersByTime(SAVE_DELAY_MS * 3))
    // The page is put away, which writes a save that is owed.
    act(() => void window.dispatchEvent(new Event('pagehide')))
    expect(page.storage.data.get(ARRANGEMENT_STORAGE_KEY)).toBe(before)
    expect(page.hook.result.current.saveState).toBe('saved')

    // Another tab wrote the autosave meanwhile.
    page.storage.data.set(ARRANGEMENT_STORAGE_KEY, 'another tab')
    leave(page, own)
    expect(keptIds(page.storage)).toEqual(['mine'])
    // From here every change is saved again.
    act(() => paint(page.arrangement, 'after', 8))
    act(() => void vi.advanceTimersByTime(SAVE_DELAY_MS))
    expect(keptIds(page.storage)).toEqual(['mine', 'after'])
  })

  it('says when the piece on the field has been written, and not for a main station\'s piece', () => {
    vi.useFakeTimers()
    const page = autosave()
    act(() => paint(page.arrangement, 'mine'))
    expect(page.stored).not.toHaveBeenCalled()
    act(() => void vi.advanceTimersByTime(SAVE_DELAY_MS))
    expect(page.stored).toHaveBeenCalledTimes(1)
    enter(page)
    act(() => paint(page.arrangement, 'on the main station', 6))
    act(() => void vi.advanceTimersByTime(SAVE_DELAY_MS * 3))
    expect(page.stored).toHaveBeenCalledTimes(1)
  })
})

// A whole page ------------------------------------------------------------------------

/** Enough of an engine for the tools that only ask that audio has started; the test host keeps the playhead. */
const STARTED = { context: { sampleRate: 48_000 } } as unknown as LiveEngine

/** A context as far as the audio start reads one. */
class FakeContext extends EventTarget {
  state: AudioContextState = 'running'
  async close(): Promise<void> {
    this.state = 'closed'
    this.dispatchEvent(new Event('statechange'))
  }
  async resume(): Promise<void> {}
}

/** What a page is opened with: what its browser and its tab kept, its account, and the line. */
interface Opening {
  /** The station's id; left out where the tab's storage already says. */
  id?: string
  /** The browser's storage, which two tabs share: the autosave, the session link, the remembered choice. */
  local?: ReturnType<typeof memoryStorage>
  /** The tab's storage. */
  session?: ReturnType<typeof memoryStorage>
  account?: ReturnType<typeof fakeAccount>
  /** Whether the server found somebody signed in as it served the page. */
  signedIn?: boolean
  /**
   * How asking for the line comes out: it opens, unless a test says. `none`
   * is the desktop app's shell with nobody signed in, which names no cable;
   * `fails` is a shell that cannot be asked.
   */
  line?: 'opens' | 'none' | 'fails'
}

/** A page as its hooks are put together in `index.tsx`, with what the tests read off it. */
interface OpenPage {
  local: ReturnType<typeof memoryStorage>
  session: ReturnType<typeof memoryStorage>
  account: ReturnType<typeof fakeAccount>
  /** What happened on this page, in order: its engines, and each time other strokes were on its field. */
  log: string[]
  /** How often the page was asked to look at its account again. */
  asked: number
  /** The server turns this page's socket away from here on. */
  refuse(): void
  /** The page asks for its line again, as the desktop app does when its shell says who is signed in. */
  askAgain(): void
  /** The hooks' results as the last render had them. */
  now: {
    arrangement: Arrangement
    saved: ReturnType<typeof useSavedSessions>
    station: PageStation
    status: AudioStatus
    selected: string | null
    select: (id: string | null) => void
    playing: boolean
    play: () => void
  }
  unmount(): void
}

describe('a page with a station', () => {
  let line: TestLine
  let mains: Station[]
  let contexts: FakeContext[]

  /** Lets the line deliver, the account answer, and every render that follows be made. */
  const settle = (ms = 600) => act(async () => void (await vi.advanceTimersByTimeAsync(ms)))
  /** Long enough for a station that opened to have come to its first decision. */
  const decided = () => settle(ROSTER_WAIT_MS + 600)

  beforeEach(() => {
    vi.useFakeTimers()
    // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
    vi.stubGlobal('CompressionStream', undefined)
    line = createTestLine({ seed: 7 })
    line.set({ delayMs: 5 })
    mains = []
    contexts = []
  })

  afterEach(() => {
    cleanup()
    for (const station of mains) station.close()
    vi.unstubAllGlobals()
  })

  /** Another station of the account, which plays: no page of hooks, only what the line needs of one. */
  function otherStation(id: string, name = MAIN) {
    const host = createTestHost({ engine: STARTED })
    const session = memoryStorage()
    session.setItem(STATION_PAGE_KEY, JSON.stringify({ id, claimedAt: null, seenAt: null, choice: null }))
    const station = new Station({
      line: { join: (as) => line.join(as) },
      arrangement: host.arrangement,
      host: () => host,
      looks: createValueStore<ReadonlyMap<number, SoundLook>>(new Map()),
      about: { name, kind: 'app', build: LIVE_MIX_REF, engineReady: true, packs: [], library: false },
      local: memoryStorage(),
      session,
      wakes: () => () => {},
      page: {
        ready: async () => {},
        own: () => ({ piece: host.arrangement.serialize(), link: null, saved: true }),
        swap: (place) => place(),
        restore: () => {},
      },
    })
    station.start()
    mains.push(station)
    return { station, arrangement: host.arrangement }
  }

  /** A line's end whose socket the server can turn away, as it does a page that is signed in no longer. */
  function refusable(end: Line, refused: () => boolean, listeners: Set<() => void>): Line {
    return {
      get status(): LineStatus {
        return refused() ? 'refused' : end.status
      },
      get sock() {
        return refused() ? null : end.sock
      },
      send: (relay) => {
        if (!refused()) end.send(relay)
      },
      onMessage: (listener) => end.onMessage((message) => !refused() && listener(message)),
      onChange: (listener) => {
        listeners.add(listener)
        const off = end.onChange(listener)
        return () => {
          listeners.delete(listener)
          off()
        }
      },
    }
  }

  function open({
    id,
    local = memoryStorage(),
    session = memoryStorage(),
    account = fakeAccount(),
    signedIn: served = true,
    line: answer = 'opens',
  }: Opening = {}): OpenPage {
    if (id) session.setItem(STATION_PAGE_KEY, JSON.stringify({ id, claimedAt: null, seenAt: null, choice: null }))
    const made = new MadeLibrary()
    const takes = memoryTakeShelf().shelf
    const looks: ReadonlyMap<number, SoundLook> = new Map()
    let refused = false
    const listeners = new Set<() => void>()
    let engines = 0
    const page: OpenPage = {
      local,
      session,
      account,
      log: [],
      asked: 0,
      refuse: () => {
        refused = true
        for (const listener of [...listeners]) listener()
      },
      askAgain: () => {},
      now: null as unknown as OpenPage['now'],
      unmount: () => rendered.unmount(),
    }
    // The line is a moment in coming, as it is where a shell is asked for it.
    const opener = async (): Promise<StationLine | null> => {
      await new Promise((resolve) => setTimeout(resolve, 20))
      if (answer === 'none') return null
      if (answer === 'fails') throw new Error('The shell could not be asked.')
      return { join: (as) => refusable(line.join(as), () => refused, listeners) }
    }

    function Page() {
      const switches = useStationSwitches({ account: true, local, session })
      const { arrangement, saveNow } = useArrangement(local, switches.arrangement)
      const [selected, select] = useState<string | null>(null)
      const [playing, setPlaying] = useState(false)
      // What `swapArrangement` does around the piece it puts on the field.
      const changeField = useCallback((place: () => void) => {
        setPlaying(false)
        place()
        select(null)
      }, [])
      const swap = useCallback(
        (score: Score | null) => changeField(() => arrangement.replace(score ?? undefined)),
        [arrangement, changeField],
      )
      // Whoever is signed in; a page that looked again after its socket was refused finds nobody.
      const [signedIn, setSignedIn] = useState(served)
      const [asks, setAsks] = useState(0)
      page.askAgain = () => setAsks((count) => count + 1)
      const saved = useSavedSessions({
        server: account.server,
        account: signedIn ? OWNER : null,
        arrangement,
        made,
        takes,
        storage: local,
        swap,
        soundFiles: NO_FILES,
        station: switches.sessions,
      })
      const engineRef = useRef<LiveEngine | null>(null)
      const audio = useAudioStart({
        engineRef,
        document: arrangement.document,
        on: useValue(switches.engine),
        onEngine: (engine) => page.log.push(`${(engine as unknown as { name: string }).name} built`),
        onEngineGone: (engine) => page.log.push(`${(engine as unknown as { name: string }).name} given up`),
      })
      const station = useStation(switches, {
        // Another opener each time the line is asked for again.
        line: useMemo(() => (saved.account ? () => opener() : null), [saved.account, asks]),
        arrangement,
        host: () => null,
        looks,
        sessions: saved,
        saveNow,
        stopRecording: async () => {},
        changeField,
        restore: swap,
        started: audio.started,
        library: false,
        transport: () => ({ state: playing ? 'playing' : 'stopped', elapsedSec: 0, pass: 0, rate: 1, loop: true }),
        onRefused: async () => {
          page.asked += 1
          setSignedIn(false)
        },
      })
      page.now = { arrangement, saved, station, status: audio.status, selected, select, playing, play: () => setPlaying(true) }
      return null
    }

    vi.spyOn(LiveEngine, 'openContext').mockImplementation(() => {
      const context = new FakeContext()
      contexts.push(context)
      return context as unknown as AudioContext
    })
    vi.spyOn(LiveEngine, 'start').mockImplementation(async (_document, _devices, context) => {
      const name = `engine ${(engines += 1)}`
      return {
        name,
        context,
        close: async () => {
          page.log.push(`${name} closed`)
          await context.close()
        },
      } as unknown as LiveEngine
    })
    const rendered = render(<Page />)
    let shown = ids(page.now.arrangement).join()
    page.now.arrangement.onChange(() => {
      const now = ids(page.now.arrangement).join()
      if (now !== shown) page.log.push(`field ${now}`)
      shown = now
    })
    return page
  }

  const role = (page: OpenPage) => page.now.station.snapshot?.role
  const strokes = (page: OpenPage) => ids(page.now.arrangement)
  const keptIds = (storage: ReturnType<typeof memoryStorage>) => {
    const kept = readStoredArrangement(storage)
    return kept ? ids(new Arrangement(kept)) : null
  }
  const choose = (page: OpenPage, choice: 'control' | 'play') => {
    let did: unknown
    act(() => {
      did = page.now.station.station!.choose(choice)
    })
    return did
  }

  /** The main station with a piece of one stroke, and a page beside it with a piece of its own that plays. */
  async function beside(opening: Opening = {}) {
    const a = otherStation('a')
    await decided()
    paint(a.arrangement, 'theirs', 1)
    const b = open({ id: 'b', ...opening })
    await decided()
    return { a, b }
  }

  /** The same, with the page's piece saved to its account as "Evening" and changed since. */
  async function besideLinked() {
    const { a, b } = await beside()
    act(() => paint(b.now.arrangement, 'mine'))
    await act(async () => void (await b.now.saved.save('Evening')))
    act(() => paint(b.now.arrangement, 'unsaved', 5))
    await settle(SAVE_DELAY_MS)
    expect(b.now.saved.current).toMatchObject({ id: 1, edited: true, revision: 0 })
    return { a, b, own: b.now.arrangement.serialize() }
  }

  it('plays beside the main station with its own piece and engine until Control mode is chosen', async () => {
    const { b } = await beside()
    expect(role(b)).toBe('offered')
    expect(b.now.status).toBe('live')
    expect(b.now.station.note).toBeNull()
    expect(b.session.getItem(OWN_PIECE_KEY)).toBeNull()
  })

  it('in control mode shows the main station\'s piece and has no engine, and its own piece is put aside in the tab', async () => {
    const { a, b, own } = await besideLinked()
    expect(choose(b, 'control')).toEqual({ ok: true })
    await settle()
    expect(role(b)).toBe('remote')
    expect(b.now.station.snapshot).toMatchObject({ follows: true, engine: false })
    expect(pieceText(b.now.arrangement)).toBe(pieceText(a.arrangement))
    expect(b.now.status).toBe('remote')
    expect(contexts.map((context) => context.state)).toEqual(['closed'])
    expect(readOwnPiece(b.session)).toEqual({ piece: own, link: b.now.saved.current, saved: false })
    expect(b.now.station.note).toBeNull()
  })

  it('stops what plays and lets its engine go before the main station\'s piece is on its field, and clears what was selected', async () => {
    const { b } = await beside()
    act(() => {
      paint(b.now.arrangement, 'mine')
      b.now.select('mine')
      b.now.play()
    })
    b.log.length = 0
    choose(b, 'control')
    await settle()
    expect(b.log).toEqual(['engine 1 given up', 'engine 1 closed', 'field theirs'])
    expect(b.now.selected).toBeNull()
    expect(b.now.playing).toBe(false)
  })

  it('keeps its own piece and its autosave until the main station\'s is whole in hand', async () => {
    const { b } = await beside()
    // The piece is a while on its way.
    line.set({ delayMs: 400 })
    choose(b, 'control')
    await settle(300)
    expect(role(b)).toBe('remote')
    expect(b.now.station.snapshot).toMatchObject({ follows: false, engine: true })
    expect(b.now.status).toBe('live')
    // A stroke painted meanwhile is this station's own, and is saved as one.
    act(() => paint(b.now.arrangement, 'late', 6))
    await settle(SAVE_DELAY_MS)
    expect(keptIds(b.local)).toEqual(['late'])
    await settle(1500)
    expect(b.now.station.snapshot).toMatchObject({ follows: true, engine: false })
    expect(b.now.station.note).toBeNull()
    expect(strokes(b)).toEqual(['theirs'])
    expect(ids(new Arrangement(parseScore(readOwnPiece(b.session)!.piece)))).toEqual(['late'])
  })

  it('waits for the look at the account made as the page opened, and puts aside the piece that brought', async () => {
    // The browser kept a session's piece, and the account has a newer save of it.
    const account = fakeAccount()
    const earlier = sessionsPage({ account })
    await earlier.settle()
    paint(earlier.arrangement, 'mine')
    await act(async () => void (await earlier.sessions.save('Evening')))
    const local = earlier.storage
    storeArrangement(local, earlier.arrangement.serialize())
    await account.savedElsewhere(1, 'elsewhere')
    cleanup()

    const a = otherStation('a')
    await decided()
    paint(a.arrangement, 'theirs', 1)
    const answer = account.hold('open')
    const b = open({ id: 'b', local, account })
    await decided()
    expect(account.calls).toContain('open 1')
    expect(choose(b, 'control')).toEqual({ ok: true })
    await settle(2000)
    // The main station's piece could be here by now: the page still waits for its own.
    expect(b.now.station.snapshot).toMatchObject({ role: 'remote', follows: false, engine: true })
    expect(strokes(b)).toEqual(['mine'])
    expect(b.session.getItem(OWN_PIECE_KEY)).toBeNull()

    await act(async () => answer())
    await settle()
    expect(b.now.station.snapshot).toMatchObject({ follows: true, engine: false })
    expect(strokes(b)).toEqual(['theirs'])
    const aside = readOwnPiece(b.session)!
    expect(ids(new Arrangement(parseScore(aside.piece)))).toEqual(['mine', 'elsewhere'])
    expect(aside).toMatchObject({ link: { id: 1, edited: false, revision: 1 }, saved: true })
  })

  it('writes nothing to the autosave and asks its account nothing while it is a remote', async () => {
    const { a, b } = await besideLinked()
    choose(b, 'control')
    await settle()
    const autosave = b.local.getItem(ARRANGEMENT_STORAGE_KEY)
    const link = b.local.getItem(SESSION_LINK_KEY)
    b.account.calls.length = 0
    paint(a.arrangement, 'more', 3)
    await settle(SAVE_DELAY_MS * 3)
    expect(strokes(b)).toEqual(['theirs', 'more'])
    // The window comes back to the front, and the page is put away.
    let did: unknown = 'not asked'
    await act(async () => void (did = await b.now.saved.sync({ pull: true })))
    act(() => void window.dispatchEvent(new Event('pagehide')))
    expect(did).toBeNull()
    expect(b.account.calls).toEqual([])
    expect(b.local.getItem(ARRANGEMENT_STORAGE_KEY)).toBe(autosave)
    expect(b.local.getItem(SESSION_LINK_KEY)).toBe(link)
  })

  it('gets its own piece back byte for byte with Play here, still marked as changed, and a new engine', async () => {
    const { a, b, own } = await besideLinked()
    choose(b, 'control')
    await settle()
    paint(a.arrangement, 'more', 3)
    await settle()
    b.log.length = 0
    expect(choose(b, 'play')).toEqual({ ok: true })
    await settle()
    expect(b.now.station.snapshot).toMatchObject({ follows: false, engine: true })
    expect(b.now.arrangement.serialize()).toBe(own)
    expect(b.now.saved.current).toMatchObject({ id: 1, name: 'Evening', edited: true, revision: 0 })
    expect(b.now.saved.unsaved).toBe(true)
    expect(b.session.getItem(OWN_PIECE_KEY)).toBeNull()
    expect(keptIds(b.local)).toEqual(['mine', 'unsaved'])
    expect(b.now.status).toBe('live')
    expect(contexts.map((context) => context.state)).toEqual(['closed', 'running'])
    expect(b.log).toEqual(['field mine,unsaved', 'engine 2 built'])
    // Nothing of the main station's piece changed for it.
    expect(ids(a.arrangement)).toEqual(['theirs', 'more'])

    // A look at the account that may bring a newer save by itself leaves the piece, and Save goes over the account's copy.
    b.account.calls.length = 0
    await act(async () => void (await b.now.saved.sync({ pull: true })))
    expect(b.account.calls).toEqual(['list'])
    expect(b.now.arrangement.serialize()).toBe(own)
    await act(async () => void (await b.now.saved.save()))
    expect(b.account.strokes(1)).toEqual(['mine', 'unsaved'])
    expect(b.now.saved.current).toMatchObject({ id: 1, edited: false, revision: 1 })
  })

  it('gets its own piece back where another tab of the browser wrote the autosave meanwhile', async () => {
    // Two tabs of one browser: they share the autosave, and each has a station of its own.
    const local = memoryStorage()
    const first = open({ id: 'a', local })
    await decided()
    act(() => paint(first.now.arrangement, 'first', 1))
    await settle(SAVE_DELAY_MS)
    const second = open({ id: 'b', local, account: first.account })
    await decided()
    act(() => paint(second.now.arrangement, 'second', 2))
    await settle(SAVE_DELAY_MS)
    const own = second.now.arrangement.serialize()

    expect(choose(second, 'control')).toEqual({ ok: true })
    await settle()
    expect(second.now.station.snapshot).toMatchObject({ role: 'remote', follows: true })
    act(() => paint(first.now.arrangement, 'more', 3))
    await settle(SAVE_DELAY_MS)
    expect(keptIds(local)).toEqual(['first', 'more'])

    choose(second, 'play')
    await settle()
    expect(second.now.arrangement.serialize()).toBe(own)
    expect(strokes(first)).toEqual(['first', 'more'])
  })

  it('loaded again as a remote, has its own piece from the tab, and Play here brings it back with its marks', async () => {
    const { a, b, own } = await besideLinked()
    choose(b, 'control')
    await settle()
    // Another tab of the browser writes its own piece and link meanwhile.
    storeArrangement(b.local, pieceWith('another tab').serialize())
    storeSessionLink(b.local, { id: 9, file: null, name: 'Another tab', edited: false, revision: 4, behind: false })
    // The page is loaded again: the tab keeps what it kept, and nothing of the page before is closed.
    const local = memoryStorage()
    const session = memoryStorage()
    for (const [key, value] of b.local.data) local.setItem(key, value)
    for (const [key, value] of b.session.data) session.setItem(key, value)
    line.gone('b')
    b.unmount()

    contexts.length = 0
    const again = open({ local, session, account: b.account })
    // Before it knows what it is among the stations: its own piece, and no engine.
    expect(strokes(again)).toEqual(['mine', 'unsaved'])
    expect(again.now.saved.current).toMatchObject({ id: 1, name: 'Evening', edited: true })
    await decided()
    expect(again.now.station.snapshot).toMatchObject({ role: 'remote', follows: true, engine: false })
    expect(strokes(again)).toEqual(ids(a.arrangement))
    expect(contexts).toHaveLength(0)
    expect(readOwnPiece(again.session)?.piece).toBe(own)

    choose(again, 'play')
    await settle()
    expect(again.now.arrangement.serialize()).toBe(own)
    expect(again.now.saved.current).toMatchObject({ id: 1, name: 'Evening', edited: true, revision: 0 })
    expect(again.now.status).toBe('live')
    expect(again.session.getItem(OWN_PIECE_KEY)).toBeNull()
  })

  it('loaded again as a station that plays, opens on the piece its tab put aside and keeps it until that piece is saved', async () => {
    const { b, own } = await besideLinked()
    choose(b, 'control')
    await settle()
    // Another tab of the browser writes its own piece meanwhile.
    storeArrangement(b.local, pieceWith('another tab').serialize())
    // The page is loaded again, and its tab says Play here by now.
    const local = memoryStorage()
    const session = memoryStorage()
    for (const [key, value] of b.local.data) local.setItem(key, value)
    for (const [key, value] of b.session.data) session.setItem(key, value)
    session.setItem(STATION_PAGE_KEY, JSON.stringify({ ...JSON.parse(session.getItem(STATION_PAGE_KEY)!), choice: 'play' }))
    line.gone('b')
    b.unmount()

    const again = open({ local, session, account: b.account })
    await decided()
    expect(again.now.station.snapshot).toMatchObject({ follows: false, engine: true })
    expect(again.now.arrangement.serialize()).toBe(own)
    expect(again.now.saved.current).toMatchObject({ id: 1, name: 'Evening', edited: true })
    expect(again.now.status).toBe('live')
    // Nothing was written yet, so the tab still has what it kept; the next save of the piece lets it go.
    expect(readOwnPiece(again.session)?.piece).toBe(own)
    act(() => paint(again.now.arrangement, 'after', 8))
    await settle(SAVE_DELAY_MS)
    expect(keptIds(again.local)).toEqual(['mine', 'unsaved', 'after'])
    expect(again.session.getItem(OWN_PIECE_KEY)).toBeNull()
  })

  it('clears what was selected when the main station puts another piece on its field', async () => {
    const { a, b } = await beside()
    choose(b, 'control')
    await settle()
    act(() => b.now.select('theirs'))
    act(() => a.arrangement.replace(pieceWith('another').score))
    await settle()
    expect(strokes(b)).toEqual(['another'])
    expect(b.now.selected).toBeNull()
  })

  it('whose socket the server turns away leaves control mode with its own piece, says it was signed out, and looks at its account', async () => {
    const { b, own } = await besideLinked()
    choose(b, 'control')
    await settle()
    act(() => b.refuse())
    await settle()
    expect(b.now.arrangement.serialize()).toBe(own)
    expect(b.now.saved.current).toMatchObject({ id: 1, edited: true })
    expect(b.session.getItem(OWN_PIECE_KEY)).toBeNull()
    expect(b.now.station.note).toEqual(SIGNED_OUT_NOTE)
    expect(b.asked).toBe(1)
    expect(b.now.status).toBe('live')
    // Nobody is signed in: the page has no station, and plays on.
    expect(b.now.station.station).toBeNull()
    await settle(5000)
    expect(b.now.status).toBe('live')
    expect(b.now.station.note).toEqual(SIGNED_OUT_NOTE)
  })

  it('signed out while a remote, leaves control mode first: its own piece is what stays', async () => {
    const { a, b, own } = await besideLinked()
    choose(b, 'control')
    await settle()
    let fieldAtSignOut: string | null = null
    await act(async () => {
      await b.now.station.signOut(async () => {
        fieldAtSignOut = b.now.arrangement.serialize()
        await b.now.saved.signOut()
      })
    })
    await settle()
    expect(fieldAtSignOut).toBe(own)
    expect(b.account.calls).toContain('signOut')
    expect(b.now.arrangement.serialize()).toBe(own)
    expect(b.session.getItem(OWN_PIECE_KEY)).toBeNull()
    expect(keptIds(b.local)).toEqual(['mine', 'unsaved'])
    expect(b.now.station.station).toBeNull()
    expect(b.now.status).toBe('live')
    // The main station is told nothing of it but that its remote is gone.
    expect(ids(a.arrangement)).toEqual(['theirs'])
  })

  it('whose sign-out fails while a remote, is still signed in and a remote again, with its own piece put aside as it was', async () => {
    const { a, b, own } = await besideLinked()
    choose(b, 'control')
    await settle()
    // The server cannot be reached: the request to sign out rejects.
    vi.spyOn(b.account.server, 'signOut').mockRejectedValue(new ServerError('The server could not be reached.', 0))
    let said: unknown = null
    await act(async () => {
      await b.now.station.signOut(() => b.now.saved.signOut()).catch((error: unknown) => {
        said = error
      })
    })
    // Whoever asked is told. The station was closed for the attempt, so its own piece is on the field.
    expect(said).toMatchObject({ message: 'The server could not be reached.' })
    expect(b.now.station.station).toBeNull()
    expect(b.now.arrangement.serialize()).toBe(own)

    await decided()
    // Still signed in, and among the stations again: a remote as before, by the choice its tab kept.
    expect(b.now.saved.account).toEqual(OWNER)
    expect(b.now.station.station).not.toBeNull()
    expect(b.now.station.snapshot).toMatchObject({ role: 'remote', follows: true, engine: false })
    expect(b.now.station.note).toBeNull()
    expect(a.station.snapshot.stations.map(({ id, remote, here }) => ({ id, remote, here }))).toEqual([
      { id: 'a', remote: false, here: true },
      { id: 'b', remote: true, here: true },
    ])
    // Its own piece is put aside with its marks, as it was the first time. The autosave and the account's copy are what they were.
    expect(strokes(b)).toEqual(['theirs'])
    expect(readOwnPiece(b.session)).toEqual({ piece: own, link: b.now.saved.current, saved: false })
    expect(keptIds(b.local)).toEqual(['mine', 'unsaved'])
    expect([...b.account.kept.keys()]).toEqual([1])
    expect(b.account.strokes(1)).toEqual(['mine'])
    expect(ids(a.arrangement)).toEqual(['theirs'])

    // Play here brings it back byte for byte, still marked as changed.
    choose(b, 'play')
    await settle()
    expect(b.now.arrangement.serialize()).toBe(own)
    expect(b.now.saved.current).toMatchObject({ id: 1, name: 'Evening', edited: true, revision: 0 })
    expect(b.now.saved.unsaved).toBe(true)
    expect(b.session.getItem(OWN_PIECE_KEY)).toBeNull()
  })

  it('remembered as a remote, opens no audio context before it knows what it is, and starts its engine when no main station is there', async () => {
    const local = memoryStorage()
    local.setItem(STATION_CHOICE_KEY, 'control')
    const b = open({ id: 'b', local })
    await settle(ROSTER_WAIT_MS - 200)
    expect(role(b)).toBe('looking')
    expect(contexts).toHaveLength(0)
    expect(b.now.status).toBe('remote')
    await settle(800)
    expect(role(b)).toBe('alone-unclaimed')
    expect(b.now.status).toBe('live')
    expect(contexts).toHaveLength(1)
  })

  it('remembered as a remote, opens no context when its line is asked for again before it knows what it is', async () => {
    const local = memoryStorage()
    local.setItem(STATION_CHOICE_KEY, 'control')
    const b = open({ id: 'b', local })
    await settle(300)
    act(() => b.askAgain())
    await settle(300)
    expect(role(b)).toBe('looking')
    expect(contexts).toHaveLength(0)
    expect(b.now.status).toBe('remote')
    await decided()
    expect(role(b)).toBe('alone-unclaimed')
    expect(b.now.status).toBe('live')
  })

  it('remembered as a remote with a main station there, goes into control mode without ever opening a context', async () => {
    const a = otherStation('a')
    await decided()
    paint(a.arrangement, 'theirs', 1)
    const local = memoryStorage()
    local.setItem(STATION_CHOICE_KEY, 'control')
    const b = open({ id: 'b', local })
    await decided()
    expect(b.now.station.snapshot).toMatchObject({ role: 'remote', follows: true, engine: false })
    expect(strokes(b)).toEqual(['theirs'])
    expect(contexts).toHaveLength(0)
    expect(b.log.filter((entry) => entry.startsWith('engine'))).toEqual([])
  })

  it('with nobody signed in opens no line and plays as a page with no station does', async () => {
    otherStation('a')
    const local = memoryStorage()
    local.setItem(STATION_CHOICE_KEY, 'control')
    const b = open({ id: 'b', local, signedIn: false })
    await decided()
    expect(b.now.station.station).toBeNull()
    expect(b.now.station.note).toBeNull()
    // The engine a browser remembered as a remote holds back starts: no station comes to decide.
    expect(b.now.status).toBe('live')
    expect([...new Set(line.relayed.map(({ message }) => message.from))]).toEqual(['a'])
  })

  it.each([
    ['is answered that there is none', 'none'],
    ['finds the asking failed', 'fails'],
  ] as const)('remembered as a remote, that asks for its line and %s, has no station and plays on its own', async (_how, answer) => {
    otherStation('a')
    const local = memoryStorage()
    local.setItem(STATION_CHOICE_KEY, 'control')
    const b = open({ id: 'b', local, line: answer })
    // Until it knows, it holds its engine back, as a browser remembered as a remote does.
    await settle(10)
    expect(b.now.status).toBe('remote')
    expect(contexts).toHaveLength(0)
    await decided()
    expect(b.now.station.station).toBeNull()
    expect(b.now.station.note).toBeNull()
    // No station comes to decide: the engine starts, once.
    expect(b.now.status).toBe('live')
    expect(contexts.map((context) => context.state)).toEqual(['running'])
    expect([...new Set(line.relayed.map(({ message }) => message.from))]).toEqual(['a'])
  })
})
