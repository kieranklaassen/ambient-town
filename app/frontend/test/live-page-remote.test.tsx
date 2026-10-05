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
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { createTestHost, memoryStorage, type TestHost } from '@/agent/testing'
import type { LiveEngine } from '@/audio/live-engine'
import { LIVE_MIX_REF } from '@/audio/render-stamp'
import type { SoundLook } from '@/audio/sound-look'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import Live from '@/pages/live/index'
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

describe('the page as a remote', () => {
  let host: TestHost
  let main: Station
  let saying: ReturnType<typeof setInterval>
  let container: HTMLElement
  /** How far the main station's timeline has run by now. */
  let elapsedSec: () => number

  const byId = <T extends HTMLElement = HTMLElement>(id: string) => container.querySelector<T>(`[data-testid="${id}"]`)!
  const press = (id: string) => act(async () => void fireEvent.click(byId(id)))
  /** Waits for what the line carries: there and back takes a few milliseconds, the main station's clock a few seconds. */
  const until = (holds: () => void, timeout = 4000) => waitFor(holds, { timeout, interval: 20 })
  const rows = () => [...container.querySelectorAll<HTMLElement>('[data-testid="sample-row"]')]

  beforeEach(async () => {
    vi.stubGlobal('ResizeObserver', NothingToObserve)
    // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
    vi.stubGlobal('CompressionStream', undefined)
    // A shell with someone signed in, as the desktop app has: the page is a station of that account.
    const status = { server: 'test', available: true, account: { email: 'someone@example.test' } }
    vi.stubGlobal('ambientLiveDesktop', {
      account: {
        status: async () => status,
        look: async () => status,
        signIn: async () => null,
        signOut: async () => null,
        request: async () => ({ status: 200, type: 'application/json', body: new TextEncoder().encode('[]') }),
        cable: async () => 'ws://test/cable',
      },
    })
    // This browser was made a remote before: it is one again as soon as it sees a main station.
    window.localStorage.setItem(STATION_CHOICE_KEY, 'control')

    line = createTestLine({ seed: 7 })
    line.set({ delayMs: 5 })
    host = createTestHost({ engine: STARTED })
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
    elapsedSec = () => reading().elapsedSec
    main = new Station({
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
    saying = setInterval(() => main.changed(), 20)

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
    const readout = () => Number.parseFloat(byId('playhead-readout').textContent ?? '')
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
