// @vitest-environment jsdom
//
// The whole page as a remote. What is pressed on the page's own controls
// (Play, Stop, the pass, a key, a row's play cell, Return on a row, Undo,
// Scatter) happens on the main station, and the page shows what that
// station says of itself. The main station is a station over the tools'
// test page, and the line between the two is the one the tests keep in
// memory; the page finds it where the desktop app's shell would say its
// cable is. `clip-transport.test.tsx` has the same presses hook by hook,
// with the line cut and the main station gone.
//
// The same page, behind the same shell, with a piece shared with the account:
// which of the top bar's notes about sharing it shows is the page's own doing
// (a remote has none, and the note of a new piece waits for the line that
// says a share ended), so that is tested here, on the page.
// `share-panel.test.tsx` has the notes themselves.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { createTestHost, memoryStorage, type TestHost } from '@/agent/testing'
import type { LiveEngine } from '@/audio/live-engine'
import { LIVE_MIX_REF } from '@/audio/render-stamp'
import type { SoundLook } from '@/audio/sound-look'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { storeArrangement } from '@/pages/live/arrangement-storage'
import Live from '@/pages/live/index'
import { heldPeakDb, notePeak, resetPeaks } from '@/pages/live/peak-holds'
import { storeSessionLink } from '@/pages/live/saved-sessions'
import { emptyRemoteTab, switchedOffLine, takeBackRefusedLine } from '@/pages/live/station-words'
import { createValueStore } from '@/pages/live/value-store'
import { testStroke } from '@/station/piece-testing'
import { Station } from '@/station/station'
import { STATION_CHOICE_KEY, STATION_PAGE_KEY } from '@/station/station-storage'
import { createTestLine, type TestLine } from '@/station/testing'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/take-recorder-processor?worker&url', () => ({ default: '/take-recorder-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

let line: TestLine
// The page opens the line the desktop app's shell points at: here, an end of the line the test keeps.
vi.mock('@/pages/live/use-station', async (original) => ({
  ...(await original<typeof import('@/pages/live/use-station')>()),
  desktopLine: () => async () => ({ join: (as: string) => line.join(as) }),
}))

const MAIN = 'Mac app'

/** Enough of an engine for the tools that only ask that audio has started; the test host keeps the playhead. */
const STARTED = { context: { sampleRate: 48_000 } } as unknown as LiveEngine

/** What the page reads of its surroundings that jsdom does not have. */
class NothingToObserve {
  observe() {}
  unobserve() {}
  disconnect() {}
}

/** Waits for what the line carries: there and back takes a few milliseconds, the main station's clock a few seconds. */
const until = (holds: () => void, timeout = 4000) => waitFor(holds, { timeout, interval: 20 })

/** What the account's server says to a request the shell makes for the page. */
type Answers = (asked: { method: string; path: string }) => { status: number; body: unknown } | null

/**
 * A shell with someone signed in, as the desktop app has: the page is a
 * station of that account. The account's server answers what `answers` says,
 * and an empty list where that says nothing.
 */
function signedInShell(answers: Answers = () => null) {
  const status = { server: 'test', available: true, account: { email: 'someone@example.test' } }
  vi.stubGlobal('ambientLiveDesktop', {
    account: {
      status: async () => status,
      look: async () => status,
      signIn: async () => null,
      signOut: async () => null,
      request: async (asked: { method: string; path: string }) => {
        const { status: answered, body } = answers(asked) ?? { status: 200, body: [] }
        return { status: answered, type: 'application/json', body: new TextEncoder().encode(JSON.stringify(body)) }
      },
      cable: async () => 'ws://test/cable',
    },
  })
}

/** A main station over the tools' test page, on the line the tests keep, saying what changes of its status. */
function startMain(host: TestHost) {
  const session = memoryStorage()
  session.setItem(STATION_PAGE_KEY, JSON.stringify({ id: 'a', claimedAt: null, seenAt: null, choice: null }))
  // The test page's timeline stands where it was put: this runs it on by the clock while it plays, as a transport does.
  let ran: { at: number; from: number } | null = null
  const reading = () => {
    const { transport: state, elapsedSec: placed, pass, tapeSpeed: rate } = host.page
    if (state !== 'playing') {
      ran = null
      return { state, elapsedSec: placed, pass, rate, loop: true }
    }
    if (!ran || ran.from !== placed) ran = { at: Date.now(), from: placed }
    return { state, elapsedSec: placed + ((Date.now() - ran.at) / 1000) * rate, pass, rate, loop: true }
  }
  const main = new Station({
    line: { join: (as) => line.join(as) },
    arrangement: host.arrangement,
    host: () => host,
    looks: createValueStore<ReadonlyMap<number, SoundLook>>(new Map()),
    about: { name: MAIN, kind: 'app', build: LIVE_MIX_REF, engineReady: true, packs: [], library: false },
    local: memoryStorage(),
    session,
    wakes: () => () => {},
    transport: reading,
    page: {
      ready: async () => {},
      own: () => ({ piece: host.arrangement.serialize(), link: null, saved: true }),
      swap: (place) => place(),
      restore: () => {},
    },
  })
  main.start()
  // As a page does after every render: what changed of its status is said.
  const saying = setInterval(() => main.changed(), 20)
  return { main, saying, elapsedSec: () => reading().elapsedSec }
}

describe('the page as a remote', () => {
  let host: TestHost
  let main: Station
  let saying: ReturnType<typeof setInterval>
  let container: HTMLElement
  /** How far the main station's timeline has run by now. */
  let elapsedSec: () => number

  const byId = <T extends HTMLElement = HTMLElement>(id: string) => container.querySelector<T>(`[data-testid="${id}"]`)!
  const press = (id: string) => act(async () => void fireEvent.click(byId(id)))
  const rows = () => [...container.querySelectorAll<HTMLElement>('[data-testid="sample-row"]')]

  beforeEach(async () => {
    vi.stubGlobal('ResizeObserver', NothingToObserve)
    // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
    vi.stubGlobal('CompressionStream', undefined)
    signedInShell()
    // This browser was made a remote before: it is one again as soon as it sees a main station.
    window.localStorage.setItem(STATION_CHOICE_KEY, 'control')

    line = createTestLine({ seed: 7 })
    line.set({ delayMs: 5 })
    host = createTestHost({ engine: STARTED })
    ;({ main, saying, elapsedSec } = startMain(host))

    container = render(<Live samples={[]} />).container
    // The page is a remote once its browser says where sounds are kept: it has the main station's piece and a way to it.
    await until(() => expect(byId('sounds-on-main')).not.toBeNull(), 8000)
    expect(byId('sounds-on-main').textContent).toBe(switchedOffLine('sounds', MAIN))
    expect(main.snapshot.stations.filter((station) => station.remote)).toHaveLength(1)
  })

  afterEach(() => {
    cleanup()
    clearInterval(saying)
    main.close()
    window.localStorage.clear()
    window.sessionStorage.clear()
    vi.unstubAllGlobals()
    setFieldTempo(DEFAULT_BPM)
    setFieldBars(DEFAULT_BARS)
  })

  it('plays, stops and moves the pass of the main station, and shows that station\'s playhead', async () => {
    const readout = () => {
      const [minutes, seconds] = (byId('playhead-readout').textContent ?? '').split(':')
      return Number(minutes) * 60 + Number.parseFloat(seconds)
    }
    await press('transport-play-pause')
    await until(() => expect(host.page.transport).toBe('playing'))
    // The playhead here runs on the main station's clock, once that has been measured.
    await until(() => expect(readout()).toBeGreaterThan(1), 9000)
    await until(() => expect(Math.abs(readout() - elapsedSec())).toBeLessThan(0.25))

    await press('pass-forward')
    await until(() => expect(host.page.pass).toBe(1))
    await until(() => expect(byId('pass-readout').textContent).toContain('2'))

    await press('transport-stop')
    await until(() => expect(host.page.transport).toBe('stopped'))
    await until(() => expect(readout()).toBe(0))
  }, 60_000)

  it('plays a key and a sound of the list on the main station', async () => {
    await act(async () => void fireEvent.keyDown(window, { key: 'k' }))
    await until(() => expect(host.log).toContain('note on 60'))
    await act(async () => void fireEvent.keyUp(window, { key: 'k' }))
    await until(() => expect(host.log).toContain('note off 60'))

    // The first factory row's play cell: the sound is heard there, and stopped there.
    const cell = () => rows()[0].querySelector<HTMLElement>('button')!
    await act(async () => void fireEvent.click(cell()))
    await until(() => expect(host.page.playingSampleId).not.toBeNull())
    await until(() => expect(cell().getAttribute('aria-label')).toMatch(/^Stop/))
    await act(async () => void fireEvent.click(cell()))
    await until(() => expect(host.page.playingSampleId).toBeNull())
  }, 60_000)

  it('lays a stroke as the sound is listed, and steps the main station\'s history with Undo and Redo', async () => {
    await act(async () => void fireEvent.click(rows()[0]))
    await act(async () => void fireEvent.keyDown(byId('sample-keys'), { key: 'Enter' }))
    await until(() => expect(host.arrangement.strokes).toHaveLength(1))
    // Whatever Vary is at, a stroke laid on a remote is of the plain sound.
    expect(host.arrangement.strokes[0].variant).toBeUndefined()
    expect(host.arrangement.undoSteps).toHaveLength(1)

    await until(() => expect(byId<HTMLButtonElement>('undo').disabled).toBe(false))
    await press('undo')
    await until(() => expect(host.arrangement.strokes).toHaveLength(0))
    await until(() => expect(byId<HTMLButtonElement>('redo').disabled).toBe(false))
    await press('redo')
    await until(() => expect(host.arrangement.strokes).toHaveLength(1))
  }, 60_000)

  it('scatters the hand as one step of the main station, and takes a throw back only while it is that station\'s last', async () => {
    await press('focus-toggle')
    await press('hand-scatter')
    await until(() => expect(host.arrangement.strokes.length).toBeGreaterThan(0))
    const first = host.arrangement.strokes.map((stroke) => stroke.id)
    expect(host.arrangement.undoSteps).toHaveLength(1)
    expect(host.arrangement.undoLabel).toBe('Scatter the hand')
    expect(host.arrangement.strokes.every((stroke) => stroke.variant === undefined)).toBe(true)
    // The loop starts for a throw, there.
    await until(() => expect(host.page.transport).toBe('playing'))

    // Again: the first throw is taken out of that station's history, and another lands in its place.
    await press('hand-scatter')
    await until(() => {
      expect(host.arrangement.strokes.length).toBeGreaterThan(0)
      expect(host.arrangement.strokes.some((stroke) => first.includes(stroke.id))).toBe(false)
    })
    const second = host.arrangement.strokes.map((stroke) => stroke.id)
    expect(host.arrangement.undoSteps).toHaveLength(1)
    expect(host.arrangement.redoLabel).toBeNull()

    // The main station paints a stroke of its own: the throw is no longer its last step, and stays.
    act(() => host.arrangement.commit([...host.arrangement.strokes, testStroke('theirs', 1, { row: 14 })], 'Paint'))
    await press('hand-scatter')
    await until(() => expect(container.textContent).toContain(takeBackRefusedLine(MAIN)))
    expect(host.arrangement.strokes.map((stroke) => stroke.id)).toEqual([...second, 'theirs'])
    expect(host.arrangement.undoSteps).toHaveLength(2)
  }, 60_000)

  it('sets the tempo on the main station, and lists that station\'s sounds in place of its own', async () => {
    // Find and the agent set the tempo through the page: on a remote it is the main station's to set,
    // which keeps its own playhead on its beat. An edit of the piece alone would leave that at 8 seconds.
    const before = host.arrangement.bpm
    host.page.playheadSec = 8
    await act(async () => void (await window.ambientLive!.call('set_tempo', { bpm: 96 })))
    await until(() => expect(host.arrangement.bpm).toBe(96))
    expect(host.page.playheadSec).toBeCloseTo((8 * before) / 96, 6)

    for (const tab of ['made', 'local', 'takes'] as const) {
      await press(`browser-tab-${tab}`)
      expect(container.textContent).toContain(emptyRemoteTab(tab, MAIN).text)
    }
    await press('browser-tab-library')
    expect(byId('sample-upload-form')).toBeNull()
    expect(byId('sounds-on-main').textContent).toBe(switchedOffLine('sounds', MAIN))
  }, 60_000)
})

describe('the page and what is shared with the account', () => {
  /** The account that is signed in, as its server names it where the address must not go. */
  const ACCOUNT = '2f6b1c9a4e7d3058'
  /** What the link to someone else's piece and the piece the browser keeps beside it are both written with. */
  const MARK = 'mark-1'

  /** A piece another person shares with the account, as the Rails app lists it. */
  const sharedRow = (id: number, name: string, opened: boolean) => ({
    id,
    name,
    updated_at: '2026-10-02T04:00:00.000Z',
    revision: 1,
    by: 'Robin',
    saved_by: { name: 'Robin', you: false },
    opened,
  })
  /** What the account's server lists as shared with the account. */
  let shared: ReturnType<typeof sharedRow>[]
  /** The pieces that are shared with it no longer: whatever is asked of one is refused as the Rails app refuses it. */
  let ended: number[]
  /** Closes the main station a test started. */
  let stopMain: () => void

  const shown = (id: string) => document.querySelector<HTMLElement>(`[data-testid="${id}"]`)
  const press = (id: string) => act(async () => void fireEvent.click(shown(id)!))

  beforeEach(() => {
    vi.stubGlobal('ResizeObserver', NothingToObserve)
    vi.stubGlobal('CompressionStream', undefined)
    shared = [sharedRow(8, 'Dusk', false)]
    ended = []
    stopMain = () => {}
    signedInShell(({ method, path }) => {
      const piece = /^\/arrangements\/(\d+)/.exec(path)
      if (piece && ended.includes(Number(piece[1]))) {
        return { status: 403, body: { error: 'This piece is no longer shared with you.', share: 'ended' } }
      }
      if (method === 'GET' && path === '/arrangements') {
        return { status: 200, body: { arrangements: [], shared, account: ACCOUNT } }
      }
      return null
    })
    line = createTestLine({ seed: 7 })
    line.set({ delayMs: 5 })
  })

  afterEach(() => {
    cleanup()
    stopMain()
    window.localStorage.clear()
    window.sessionStorage.clear()
    vi.unstubAllGlobals()
  })

  it('says that a piece was shared with the account and has not been opened', async () => {
    render(<Live samples={[]} />)
    await until(() => expect(shown('shared-note')).not.toBeNull(), 8000)
    expect(shown('shared-note')!.textContent).toContain('Robin shared “Dusk” with you')
    expect(shown('share-ended-note')).toBeNull()
  }, 60_000)

  it('says nothing of it while it is a remote, and has the note again once it plays here', async () => {
    // This browser was made a remote before: it is one again as soon as it sees a main station.
    window.localStorage.setItem(STATION_CHOICE_KEY, 'control')
    render(<Live samples={[]} />)
    // There is no main station yet: the page is its own, and has the note.
    await until(() => expect(shown('shared-note')).not.toBeNull(), 8000)

    const { main, saying } = startMain(createTestHost({ engine: STARTED }))
    stopMain = () => {
      clearInterval(saying)
      main.close()
    }
    await until(() => expect(shown('sounds-on-main')).not.toBeNull(), 8000)
    expect(shown('shared-note')).toBeNull()

    // Play here: the note was put by for as long as the page was a remote, and is still about the same piece.
    await press('station-cell')
    await press('station-play')
    await until(() => expect(shown('shared-note')).not.toBeNull())
    expect(shown('sounds-on-main')).toBeNull()
  }, 60_000)

  it('gives its room to the line that says the share of the piece on the field ended', async () => {
    // The browser kept a piece Robin shares with the account, as it was opened here before.
    shared = [sharedRow(7, 'Evening', true), sharedRow(8, 'Dusk', false)]
    storeArrangement(window.localStorage, new Arrangement().serialize(), new Date(), MARK)
    storeSessionLink(window.localStorage, {
      id: 7,
      file: null,
      name: 'Evening',
      edited: false,
      revision: 1,
      behind: false,
      account: ACCOUNT,
      shared: { by: 'Robin' },
      mark: MARK,
    })
    render(<Live samples={[]} />)
    await until(() => expect(shown('shared-note')).not.toBeNull(), 8000)
    expect(shown('share-ended-note')).toBeNull()

    // Robin ends the share. The page learns of it from its next save, which is refused.
    shared = [sharedRow(8, 'Dusk', false)]
    ended = [7]
    await act(async () => void fireEvent.keyDown(window, { key: 's', metaKey: true }))
    await until(() => expect(shown('share-ended-note')).not.toBeNull())
    expect(shown('share-ended-note')!.textContent).toContain('Evening')
    expect(shown('shared-note')).toBeNull()
  }, 60_000)

  it('lets go of the peaks the strips hold when another piece takes the field, and not for an edit of the one there', async () => {
    render(<Live samples={[]} />)
    await until(() => expect(window.ambientLive).toBeDefined(), 8000)
    try {
      // As the page's watch would have read them off the meters.
      act(() => {
        notePeak('master', -3)
        notePeak('instrument', -9)
      })
      await act(async () => void (await window.ambientLive!.call('set_tempo', { bpm: 96 })))
      expect([heldPeakDb('master'), heldPeakDb('instrument')]).toEqual([-3, -9])
      await act(async () => void (await window.ambientLive!.call('new_session')))
      await until(() => expect([heldPeakDb('master'), heldPeakDb('instrument')]).toEqual([-Infinity, -Infinity]))
    } finally {
      resetPeaks()
    }
  }, 60_000)
})
