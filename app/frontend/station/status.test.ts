// What a remote knows of the main station besides the piece: two stations
// with a page each on the line the tests keep in memory, the main one saying
// where it stands.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { createTestPages, type TestPages, type TestMainPage, type TestRemotePage } from './page-testing'
import { TRANSPORT_AGAIN_MS, elapsedAt, type TransportPart } from './status'

/** Lets the line deliver and what is being packed finish. */
const settle = (ms = 600) => vi.advanceTimersByTimeAsync(ms)

/** A main station and one remote of it, attached and in step. */
async function pair(options: Parameters<TestPages['main']>[0] = {}): Promise<{ main: TestMainPage; remote: TestRemotePage }> {
  const main = stations.main(options)
  const remote = stations.remote('phone', main)
  await settle()
  return { main, remote }
}

/** The main station's timeline plays, and has run this long. */
function playing(main: TestMainPage, elapsedSec: number): void {
  main.host.page.transport = 'playing'
  main.host.page.elapsedSec = elapsedSec
  main.status.changed()
}

let stations: TestPages

beforeEach(() => {
  vi.useFakeTimers()
  // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
  vi.stubGlobal('CompressionStream', undefined)
  stations = createTestPages()
})

afterEach(() => {
  vi.useRealTimers()
  vi.unstubAllGlobals()
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('how long the main station\'s timeline has run, read on a remote', () => {
  const part: TransportPart = { state: 'playing', elapsedSec: 4, pass: 0, rate: 1, loop: true, at: 1_000_000 }

  it('is what was said plus what has run since, by the main station\'s clock', () => {
    expect(elapsedAt(part, 1_000_500)).toBeCloseTo(4.5, 6)
    expect(elapsedAt({ ...part, rate: 1.04 }, 1_002_000)).toBeCloseTo(4 + 2 * 1.04, 6)
  })

  it('is what was said while the timeline stands still, whatever the clock says', () => {
    expect(elapsedAt({ ...part, state: 'paused' }, 1_090_000)).toBe(4)
    expect(elapsedAt({ ...part, state: 'stopped' }, 1_090_000)).toBe(4)
  })

  it('is never before what was said, when this station\'s reading of the clock is a little behind', () => {
    expect(elapsedAt(part, 999_900)).toBe(4)
  })

  it('runs on a remote whose clock is a minute from the main station\'s, once that is measured', async () => {
    // The main station's clock is a minute ahead of the remote's.
    const { main, remote } = await pair({ now: () => Date.now() + 60_000 })
    remote.offsetMs = 60_000
    playing(main, 4)
    await settle(500)
    expect(remote.status.transport.get()).toMatchObject({ state: 'playing', elapsedSec: 4, pass: 0, rate: 1, loop: true })
    expect(remote.status.elapsedSec()).toBeCloseTo(4.5, 6)

    main.host.page.transport = 'paused'
    main.status.changed()
    await settle(3000)
    expect(remote.status.transport.get()?.state).toBe('paused')
    expect(remote.status.elapsedSec()).toBe(4)
  })

  it('holds the last offset known while the clock is being measured again, and stands still before it is known at all', async () => {
    const { main, remote } = await pair({ now: () => Date.now() + 60_000 })
    remote.offsetMs = null
    playing(main, 4)
    await settle(500)
    // Never measured: the two clocks may be anywhere from each other.
    expect(remote.status.elapsedSec()).toBe(4)

    remote.offsetMs = 60_000
    expect(remote.status.elapsedSec()).toBeCloseTo(4.5, 6)
    // The phone woke: the roster measures again.
    remote.offsetMs = null
    await settle(100)
    expect(remote.status.elapsedSec()).toBeCloseTo(4.6, 6)
  })

  it('does not run ahead of a sound that is not there: the main station\'s audio waits for a press', async () => {
    const { main, remote } = await pair()
    main.host.page.audio = { started: true, status: 'held', error: null }
    playing(main, 4)
    await settle(1500)
    expect(remote.status.audio.get()).toEqual({ started: true, status: 'held', error: null })
    expect(remote.status.elapsedSec()).toBe(4)
  })

  it('is null before the main station has said anything', () => {
    const main = stations.main()
    const remote = stations.remote('phone', main)
    expect(remote.status.transport.get()).toBeNull()
    expect(remote.status.elapsedSec()).toBeNull()
  })
})

describe('the transport part', () => {
  it('is said again every two seconds while the timeline plays, as it stands then', async () => {
    const { main, remote } = await pair()
    playing(main, 4)
    await settle(100)
    const said = stations.said('status').length
    main.host.page.elapsedSec = 9
    main.host.page.pass = 1
    await settle(TRANSPORT_AGAIN_MS)
    expect(stations.said('status')).toHaveLength(said + 1)
    expect(remote.status.transport.get()).toMatchObject({ elapsedSec: 9, pass: 1 })
    await settle(TRANSPORT_AGAIN_MS * 2)
    expect(stations.said('status')).toHaveLength(said + 3)

    main.host.page.transport = 'stopped'
    main.host.page.elapsedSec = 0
    main.status.changed()
    await settle(100)
    const stopped = stations.said('status').length
    await settle(TRANSPORT_AGAIN_MS * 3)
    expect(stations.said('status')).toHaveLength(stopped)
    expect(remote.status.transport.get()).toMatchObject({ state: 'stopped', elapsedSec: 0 })
  })

  it('is not said again for a timeline that has only run on as it was said to', async () => {
    const began = Date.now()
    const { main } = await pair({
      // A timeline that runs: four seconds in at the start, and on with the clock.
      transport: () => ({ state: 'playing', elapsedSec: 4 + (Date.now() - began) / 1000, pass: 0, rate: 1, loop: true }),
    })
    main.status.changed()
    await settle(100)
    const said = stations.said('status').length
    await settle(700)
    main.status.changed()
    main.status.changed()
    await settle(100)
    expect(stations.said('status')).toHaveLength(said)
  })

  it('is not put on the line while the line is down, and everything is said when it is back', async () => {
    const { main, remote } = await pair()
    playing(main, 4)
    await settle(100)
    const said = stations.said('status').length
    stations.line.cut('main')
    main.host.page.transport = 'paused'
    main.status.changed()
    await settle(TRANSPORT_AGAIN_MS * 3)
    expect(stations.said('status')).toHaveLength(said)

    stations.line.restore('main')
    await settle(100)
    expect(stations.said('status')).toHaveLength(said + 1)
    expect(Object.keys(stations.said('status')[said].parts).sort()).toEqual(['audio', 'chords', 'perform', 'session', 'transport', 'undo'])
    expect(remote.status.transport.get()?.state).toBe('paused')
  })
})

describe('the parts of the status', () => {
  it('reach a remote that attached after they last changed', async () => {
    const main = stations.main()
    main.host.arrangement.setAge(2)
    main.host.page.audio = { started: true, status: 'held', error: null }
    main.host.page.session = {
      ...main.host.page.session,
      current: { id: 4, file: null, name: 'Evening', edited: false, revision: 0, behind: false },
    }
    main.status.changed()
    await settle(5000)
    // Nobody followed: nothing was put on the line for nobody.
    expect(stations.said('status')).toEqual([])

    const remote = stations.remote('phone', main)
    await settle()
    expect(remote.status.undo.get()).toEqual({ canUndo: true, canRedo: false })
    expect(remote.status.audio.get()).toEqual({ started: true, status: 'held', error: null })
    expect(remote.status.session.get()).toEqual({ name: 'Evening', unsaved: true })
    expect(remote.status.transport.get()).toMatchObject({ state: 'stopped', elapsedSec: 0 })
    expect(remote.status.chords.get()).toEqual({ playing: false, step: -1, hold: null })
    expect(remote.status.perform.get()).toMatchObject({ scene: null, performing: false, clock: { queuedInBeats: null, followInBeats: null } })
  })

  it('are each said whole when they change, and not otherwise', async () => {
    const { main, remote } = await pair()
    const said = stations.said('status').length
    main.status.changed()
    await settle(100)
    expect(stations.said('status')).toHaveLength(said)

    main.host.page.chordsPlaying = true
    main.host.page.chordStep = 2
    main.status.changed()
    await settle(100)
    expect(stations.said('status')).toHaveLength(said + 1)
    expect(stations.said('status')[said].parts).toEqual({ chords: { playing: true, step: 2, hold: null } })
    expect(remote.status.chords.get()).toEqual({ playing: true, step: 2, hold: null })

    main.host.perform.dial('energy', 0.4)
    main.status.changed()
    await settle(100)
    expect(Object.keys(stations.said('status')[said + 1].parts)).toEqual(['perform'])
    expect(remote.status.perform.get()).toMatchObject({ dials: { energy: 0.4 }, performing: true })
  })

  it('keep the same value for as long as they say the same, and tell whoever listens when they do not', async () => {
    const { main, remote } = await pair()
    const audio = remote.status.audio.get()
    let told = 0
    const stop = remote.status.audio.subscribe(() => (told += 1))
    main.host.page.chordsPlaying = true
    main.status.changed()
    await settle(100)
    expect(remote.status.audio.get()).toBe(audio)
    expect(told).toBe(0)

    main.host.page.audio = { started: false, status: 'failed', error: 'No audio here.' }
    main.status.changed()
    await settle(100)
    expect(told).toBe(1)
    expect(remote.status.audio.get()).toEqual({ started: false, status: 'failed', error: 'No audio here.' })
    stop()
  })

  it('reach a remote again whole when it says it missed something', async () => {
    const { main, remote } = await pair()
    // The remote's line drops, and what is said meanwhile is lost to it.
    stations.line.cut('phone')
    main.host.page.transport = 'paused'
    main.host.page.elapsedSec = 12
    main.status.changed()
    await settle(1000)
    expect(remote.status.transport.get()?.state).toBe('stopped')

    stations.line.restore('phone')
    await settle()
    expect(remote.status.transport.get()).toMatchObject({ state: 'paused', elapsedSec: 12 })
  })
})

describe('two things said of one part, heard out of order', () => {
  it('leave the later one standing', async () => {
    const { main, remote } = await pair()
    const session = (name: string) => ({ session: { name, unsaved: false } })
    main.wire.send({ kind: 'status', rev: 90, parts: session('Later') })
    main.wire.send({ kind: 'status', rev: 89, parts: { ...session('Earlier'), chords: { playing: true, step: 1, hold: null } } })
    await settle(100)
    expect(remote.status.session.get()).toEqual({ name: 'Later', unsaved: false })
    // A part the later one did not say is taken from the earlier.
    expect(remote.status.chords.get()).toEqual({ playing: true, step: 1, hold: null })
  })

  it('start over with a main station whose page loaded again', async () => {
    const { main, remote } = await pair()
    main.wire.send({ kind: 'status', rev: 90, parts: { session: { name: 'Before', unsaved: false } } })
    await settle(100)
    main.close()

    const again = stations.main({ run: 'main-run-2' })
    again.host.page.chordsPlaying = true
    // In the app the remote's beat finds the page loaded again; here it asks by hand.
    remote.wire.send({ kind: 'need', run: remote.run, epoch: null, seq: 0 }, again.station)
    await settle()
    expect(remote.status.chords.get()).toEqual({ playing: true, step: -1, hold: null })
    expect(remote.status.session.get()).toEqual({ name: null, unsaved: false })
  })

  it('are not heard at all from a station that is not the main station', async () => {
    const { main, remote } = await pair()
    const other = stations.line.wire('other', 'other-run-1')
    other.send({ kind: 'status', rev: 900, parts: { session: { name: 'Stranger', unsaved: true } } })
    await settle(100)
    expect(remote.status.session.get()).toEqual({ name: null, unsaved: false })
    expect(main.station).toBe('main')
  })
})
