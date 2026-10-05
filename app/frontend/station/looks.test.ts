// Waveforms on a remote: a main station and its remotes on the line the tests
// keep in memory, each with a real arrangement, the main one saying what the
// sounds of its piece look like.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { Score, SoundKind } from '@kieranklaassen/live-mix'

import type { SoundLook } from '@/audio/sound-look'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { Follower } from './follower'
import { MainLooks, RemoteLooks } from './looks'
import { TEST_BEAT_MS, createTestStations, testStroke, type TestMain, type TestRemote, type TestStations } from './piece-testing'
import { Publisher } from './publisher'
import type { Look } from './wire'

/** Lets the line deliver, what is being packed finish, and what waits its turn be said. */
const settle = (ms = 600) => vi.advanceTimersByTimeAsync(ms)

/** One of the 255 steps a bucket's byte counts between -1 and 1. */
const STEP = 1 / 127

/** A look with a waveform of its own for each `seed`, of the 512 buckets the engine keeps. */
function lookOf(seed: number, kind: SoundKind = 'pad', durationSec = 10): SoundLook {
  const min = new Float32Array(512)
  const max = new Float32Array(512)
  for (let bucket = 0; bucket < 512; bucket += 1) {
    const swing = Math.abs(Math.sin((bucket + 1) * seed * 0.37))
    max[bucket] = swing
    min[bucket] = -0.8 * swing
  }
  return { peaks: { min, max }, analysis: { kind, onsetsSec: [0.5, 1], tempo: null, loop: false }, durationSec }
}

let strokes = 0

/** Lays a stroke of a sound, which takes the sound into the piece. */
function paint(arrangement: Arrangement, sampleId: number): void {
  strokes += 1
  const stroke = testStroke(`stroke-${strokes}`, strokes, { sampleId, name: `Sound ${sampleId}`, url: `/sound-${sampleId}.wav` })
  arrangement.commit([...arrangement.strokes, stroke], 'Paint')
}

/** A station that plays, with the sounds it has decoded: what the page hands its looks. */
interface Playing {
  main: TestMain
  looks: MainLooks
  /** The looks of the sounds it has decoded, in the piece or not. */
  decoded: Map<number, SoundLook>
  /** A sound finished decoding, and the page says so. */
  decode(sampleId: number, look?: SoundLook): void
  paint(sampleId: number): void
  /** Whether the stations list a remote of it. */
  followed: boolean
}

/** A station that plays a new piece, or the one its page came back with. */
function playing(piece?: Score): Playing {
  const main = stations.main('main', undefined, piece)
  const decoded = new Map<number, SoundLook>()
  const ready = new Set<() => void>()
  const side: Playing = {
    main,
    decoded,
    followed: false,
    looks: new MainLooks({
      wire: main.wire,
      station: main.station,
      epoch: () => main.publisher.epoch,
      sounds: () =>
        main.arrangement.score.sources.flatMap((source) => {
          const look = decoded.get(Number(source.id))
          return look ? [{ sampleId: Number(source.id), look }] : []
        }),
      watch(listener) {
        ready.add(listener)
        const off = main.arrangement.onChange(listener)
        return () => {
          off()
          ready.delete(listener)
        }
      },
      followed: () => side.followed,
    }),
    decode(sampleId, look = lookOf(sampleId)) {
      decoded.set(sampleId, look)
      for (const listener of [...ready]) listener()
    },
    paint: (sampleId) => paint(main.arrangement, sampleId),
  }
  return side
}

/** A station that has played by itself for a while: these sounds in its piece, and these decoded. */
async function playingWith(inPiece: readonly number[], decoded: readonly number[] = inPiece): Promise<Playing> {
  const side = playing()
  for (const sampleId of inPiece) side.paint(sampleId)
  for (const sampleId of decoded) side.decode(sampleId)
  await settle()
  return side
}

/** What a remote's page hands its looks: the main station it is with, and the piece it holds. */
function looksOf(remote: TestRemote, main: TestMain, follower: () => Follower = () => remote.follower): RemoteLooks {
  return new RemoteLooks({
    wire: remote.wire,
    main: () => main.station,
    has: (sampleId) => remote.arrangement.score.sources.some((source) => source.id === String(sampleId)),
    epoch: () => follower().holds().epoch,
    watch: (listener) => remote.arrangement.onChange(listener),
  })
}

/** A station enters control mode with the main station. */
function attach(station: string, side: Playing): { remote: TestRemote; looks: RemoteLooks } {
  side.followed = true
  const remote = stations.remote(station, side.main)
  return { remote, looks: looksOf(remote, side.main) }
}

/** The sounds a remote has a look to draw for. */
const shown = (looks: RemoteLooks) => [...looks.looks.get().keys()].sort((a, b) => a - b)

/** Every look the line has taken, in the order it took them: the sound, and the station it went to alone. */
const saidLooks = () =>
  stations.line.relayed.flatMap(({ to, message }) =>
    message.body.kind === 'look' ? [{ to: to ?? 'all', id: message.body.id as string }] : [],
  )

let stations: TestStations

beforeEach(() => {
  vi.useFakeTimers()
  // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
  vi.stubGlobal('CompressionStream', undefined)
  stations = createTestStations()
  strokes = 0
})

afterEach(() => {
  vi.useRealTimers()
  vi.unstubAllGlobals()
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('a look on the line', () => {
  it('carries the waveform as base64 bytes, and gives a remote the same buckets to within one step of 255', async () => {
    const side = await playingWith([7], [])
    // Silence, full scale each way, what lies between two steps, and a sample past full scale.
    const min = Float32Array.from([0, -1, -0.5, -0.123456, 0.2, -1.6, -0.004, -0.996])
    const max = Float32Array.from([0, 1, 0.5, 0.654321, 0.9, 1.6, 0.004, 0.996])
    side.decode(7, { peaks: { min, max }, analysis: { kind: 'beat', onsetsSec: [0, 0.5], tempo: null, loop: true }, durationSec: 12.5 })
    await settle()
    const { looks } = attach('phone', side)
    await settle()

    const [message] = stations.said('look')
    expect(message).toMatchObject({ kind: 'look', epoch: side.main.publisher.epoch, id: '7', soundKind: 'beat', seconds: 12.5 })
    // Two bytes a bucket, its lowest and its highest, in base64.
    expect(message.buckets).toMatch(/^[A-Za-z0-9+/]+={0,2}$/)
    expect(atob(message.buckets)).toHaveLength(16)

    const look = looks.looks.get().get(7)
    expect(look?.durationSec).toBe(12.5)
    expect(look?.analysis?.kind).toBe('beat')
    expect(look?.peaks?.min).toHaveLength(8)
    expect(look?.peaks?.max).toHaveLength(8)
    const within = (value: number) => Math.max(-1, Math.min(1, value))
    for (let bucket = 0; bucket < 8; bucket += 1) {
      expect(Math.abs(look!.peaks!.min[bucket] - within(min[bucket]))).toBeLessThanOrEqual(STEP)
      expect(Math.abs(look!.peaks!.max[bucket] - within(max[bucket]))).toBeLessThanOrEqual(STEP)
    }
    // Silence stays silence, and full scale full scale.
    expect([look!.peaks!.min[0], look!.peaks!.max[0]]).toEqual([0, 0])
    expect([look!.peaks!.min[1], look!.peaks!.max[1]]).toEqual([-1, 1])
  })

  it('is a small message for a waveform as the engine keeps it', async () => {
    const side = await playingWith([7], [])
    const said = lookOf(7)
    side.decode(7, said)
    await settle()
    const { looks } = attach('phone', side)
    await settle()

    const [message] = stations.said('look')
    expect(JSON.stringify(message).length).toBeLessThan(1500)
    const look = looks.looks.get().get(7)!
    expect(look.peaks!.max).toHaveLength(512)
    const furthest = Math.max(
      ...Array.from(look.peaks!.max, (value, bucket) => Math.abs(value - said.peaks!.max[bucket])),
      ...Array.from(look.peaks!.min, (value, bucket) => Math.abs(value - said.peaks!.min[bucket])),
    )
    expect(furthest).toBeLessThanOrEqual(STEP)
  })

  it('says the length of a sound whose waveform and kind were never worked out', async () => {
    const side = await playingWith([7], [])
    side.decode(7, { peaks: null, analysis: null, durationSec: 3 })
    await settle()
    const { looks } = attach('phone', side)
    await settle()
    expect(looks.looks.get().get(7)).toEqual({ peaks: null, analysis: null, durationSec: 3 })
  })
})

describe('a remote that attaches', () => {
  it('gets one look for each sound of the piece the main station has decoded, and one more when a sound decodes later', async () => {
    // Sound 11 is in the piece and still decoding; sound 20 is decoded for the list of sounds, and not in the piece.
    const side = await playingWith([7, 9, 11], [7, 9, 20])
    await settle(5000)
    // Nobody followed: nothing was put on the line for nobody.
    expect(saidLooks()).toEqual([])

    const { looks } = attach('phone', side)
    await settle()
    expect(saidLooks()).toEqual([
      { to: 'phone', id: '7' },
      { to: 'phone', id: '9' },
    ])
    expect(shown(looks)).toEqual([7, 9])

    side.decode(11)
    await settle()
    expect(saidLooks().slice(2)).toEqual([{ to: 'all', id: '11' }])
    expect(shown(looks)).toEqual([7, 9, 11])
    expect(looks.looks.get().get(11)?.analysis?.kind).toBe('pad')
  })

  it('gets the look of a sound decoded long ago when the piece takes that sound in', async () => {
    const side = await playingWith([7], [7, 20])
    const { looks } = attach('phone', side)
    await settle()
    expect(shown(looks)).toEqual([7])

    side.paint(20)
    await settle()
    expect(saidLooks().slice(1)).toEqual([{ to: 'all', id: '20' }])
    expect(shown(looks)).toEqual([7, 20])
  })

  it('is not sent a look a second time, whatever is done to the piece and however often it says what it holds', async () => {
    const side = await playingWith([7, 9])
    const { remote } = attach('phone', side)
    await settle()
    expect(saidLooks()).toHaveLength(2)

    side.paint(7)
    side.paint(9)
    paint(remote.arrangement, 7)
    // The page says a sound is ready that was ready before.
    side.decode(9, side.decoded.get(9))
    // Decoded once more, as after the engine let its audio go: other buffers that draw the same.
    side.decode(7, lookOf(7))
    await settle(TEST_BEAT_MS * 3)
    // It asks for what it missed of the piece, on the socket it was told everything on.
    remote.wire.send({ kind: 'need', run: remote.run, ...remote.follower.holds() }, side.main.station)
    await settle()
    expect(saidLooks()).toHaveLength(2)
  })

  it('is not told every look twice when the piece changes between its being listed as a remote and its first word', async () => {
    const side = await playingWith([7, 9])
    // The stations list the phone as a remote; its ask for the piece is still on its way.
    side.followed = true
    side.paint(7)
    await settle()
    expect(saidLooks()).toEqual([])

    const { looks } = attach('phone', side)
    await settle()
    expect(saidLooks()).toEqual([
      { to: 'phone', id: '7' },
      { to: 'phone', id: '9' },
    ])
    expect(shown(looks)).toEqual([7, 9])
  })

  it('is sent a sound once more when its audio was made again and looks another way', async () => {
    const side = await playingWith([7])
    const { looks } = attach('phone', side)
    await settle()
    const before = looks.looks.get().get(7)!

    side.decode(7, lookOf(70, 'drone', 4))
    await settle()
    expect(saidLooks()).toEqual([
      { to: 'phone', id: '7' },
      { to: 'all', id: '7' },
    ])
    const after = looks.looks.get().get(7)!
    expect(after.analysis?.kind).toBe('drone')
    expect(after.durationSec).toBe(4)
    expect(after.peaks!.max[3]).not.toBeCloseTo(before.peaks!.max[3], 2)
  })

  it('gets them all again when it enters control mode a second time on the same socket', async () => {
    const side = await playingWith([7, 9])
    const { remote, looks } = attach('phone', side)
    await settle()
    expect(shown(looks)).toEqual([7, 9])

    // Play here, and Control mode again: the page lets go of what it followed with and starts over.
    looks.close()
    remote.follower.close()
    const follower = new Follower({ wire: remote.wire, arrangement: remote.arrangement, station: remote.station, run: remote.run, main: side.main.station })
    const again = looksOf(remote, side.main, () => follower)
    await settle()
    expect(shown(again)).toEqual([7, 9])
    expect(saidLooks().slice(2)).toEqual([
      { to: 'phone', id: '7' },
      { to: 'phone', id: '9' },
    ])
    follower.close()
  })

  it('leaves the remote that was there before it with nothing said again', async () => {
    const side = await playingWith([7, 9])
    const phone = attach('phone', side)
    await settle()
    const tablet = attach('tablet', side)
    await settle(TEST_BEAT_MS * 2)
    expect(saidLooks()).toEqual([
      { to: 'phone', id: '7' },
      { to: 'phone', id: '9' },
      { to: 'tablet', id: '7' },
      { to: 'tablet', id: '9' },
    ])
    expect(shown(phone.looks)).toEqual([7, 9])
    expect(shown(tablet.looks)).toEqual([7, 9])
  })
})

describe('a look for a sound the piece does not have', () => {
  /** A look said by hand, as the main station says one. */
  const said = (side: Playing, id: string): Look => ({
    kind: 'look',
    epoch: side.main.publisher.epoch,
    id,
    soundKind: 'pad',
    seconds: 4,
    buckets: btoa(String.fromCharCode(0, 0, 100, 100)),
  })

  it('is not shown when the piece no longer has the sound', async () => {
    const side = await playingWith([7])
    const { looks } = attach('phone', side)
    await settle()
    let told = 0
    looks.looks.subscribe(() => (told += 1))

    side.main.wire.send(said(side, '99'))
    await settle(100)
    expect(shown(looks)).toEqual([7])
    expect(told).toBe(0)
  })

  it('waits out of sight for an entry that is still on its way, and is shown when the piece has the sound', async () => {
    const side = await playingWith([7])
    const { looks } = attach('phone', side)
    await settle()

    // Looks are not numbered and entries are: this one overtook the entry that brings its sound.
    side.main.wire.send(said(side, '99'))
    await settle(100)
    expect(shown(looks)).toEqual([7])
    side.paint(99)
    await settle()
    expect(shown(looks)).toEqual([7, 99])
    expect(looks.looks.get().get(99)?.durationSec).toBe(4)
  })

  it('is not heard at all from a station that is not the main station', async () => {
    const side = await playingWith([7])
    const { looks } = attach('phone', side)
    await settle()
    const before = looks.looks.get()

    const other = stations.line.wire('other', 'other-run-1')
    other.send({ ...said(side, '7'), seconds: 99 })
    await settle(100)
    expect(looks.looks.get()).toBe(before)
    expect(looks.looks.get().get(7)?.durationSec).toBe(10)
  })
})

describe('a piece put in place of another on the main station', () => {
  it('has its looks said for it once, and a remote forgets the looks of the piece before', async () => {
    const side = await playingWith([7, 9])
    const first = side.main.arrangement.score
    const { looks } = attach('phone', side)
    await settle()
    expect(shown(looks)).toEqual([7, 9])
    const said = saidLooks().length

    // A session is opened: it has one sound of the piece before and one that piece had not.
    const other = new Arrangement()
    paint(other, 9)
    paint(other, 30)
    side.decoded.set(30, lookOf(30))
    side.main.arrangement.replace(other.score)
    // Long enough for the remote to beat with the piece before, and with this one.
    await settle(TEST_BEAT_MS * 2)
    expect(shown(looks)).toEqual([9, 30])
    expect(saidLooks().slice(said)).toEqual([
      { to: 'all', id: '9' },
      { to: 'all', id: '30' },
    ])

    // The first piece again, when the main station has sound 7 decoded no longer: the look
    // the remote had of it went with the piece it was said for.
    side.decoded.delete(7)
    side.main.arrangement.replace(first)
    await settle()
    expect(shown(looks)).toEqual([9])
  })

  it('has its looks said for it and not for the piece before, though the looks hear of it before the publisher does', async () => {
    // A page that made its looks before its publisher: the arrangement tells them of a piece put in place first.
    const wire = stations.line.wire('main', 'main-run-1')
    const arrangement = new Arrangement()
    const decoded = new Map([[9, lookOf(9)]])
    const publishing: { publisher: Publisher | null } = { publisher: null }
    const said = new MainLooks({
      wire,
      station: 'main',
      epoch: () => publishing.publisher!.epoch,
      sounds: () => arrangement.score.sources.flatMap((source) => (decoded.has(Number(source.id)) ? [{ sampleId: Number(source.id), look: decoded.get(Number(source.id))! }] : [])),
      watch: (listener) => arrangement.onChange(listener),
    })
    const publisher = (publishing.publisher = new Publisher({ wire, arrangement, station: 'main', run: 'main-run-1' }))
    const main: TestMain = { station: 'main', run: 'main-run-1', wire, arrangement, publisher, close: () => publisher.close() }
    paint(arrangement, 7)
    const remote = stations.remote('phone', main)
    const looks = looksOf(remote, main)
    await settle()
    expect(shown(looks)).toEqual([])

    const other = new Arrangement()
    paint(other, 9)
    arrangement.replace(other.score)
    await settle()
    expect(stations.said('look').map((look) => look.epoch)).toEqual([publisher.epoch])
    expect(shown(looks)).toEqual([9])
    said.close()
  })
})

describe('after a line was down', () => {
  it('a remote that is back is sent every look once more, the one it missed among them, and none after that', async () => {
    const side = await playingWith([7, 9, 11], [7, 9])
    const { remote, looks } = attach('phone', side)
    await settle()
    expect(saidLooks()).toHaveLength(2)

    stations.line.cut('phone')
    // Said to all while the phone's line is down, and lost to it.
    side.decode(11)
    await settle(1000)
    expect(saidLooks()).toHaveLength(3)
    expect(shown(looks)).toEqual([7, 9])
    const held = looks.looks.get().get(7)

    stations.line.restore('phone')
    await settle()
    expect(shown(looks)).toEqual([7, 9, 11])
    expect(saidLooks().slice(3)).toEqual([
      { to: 'phone', id: '7' },
      { to: 'phone', id: '9' },
      { to: 'phone', id: '11' },
    ])
    // A look that says what it said is the same value: what draws from it is not drawn again.
    expect(looks.looks.get().get(7)).toBe(held)

    // Its beats, and what it asks for on the socket it is on now, bring no more.
    await settle(TEST_BEAT_MS * 5)
    remote.wire.send({ kind: 'need', run: remote.run, ...remote.follower.holds() }, side.main.station)
    await settle()
    expect(saidLooks()).toHaveLength(6)
  })

  it('a remote the stations stopped listing, its socket still open, is told what became ready meanwhile when it beats again', async () => {
    const side = await playingWith([7, 9, 11], [7, 9])
    const { looks } = attach('phone', side)
    await settle()
    expect(shown(looks)).toEqual([7, 9])

    // Its page went to sleep: no beat comes, and the stations list no remote. What becomes ready is said to nobody.
    side.followed = false
    side.decode(11)
    await settle(1000)
    expect(saidLooks()).toHaveLength(2)

    // Awake again on the socket it was on, holding the piece it held.
    side.followed = true
    await settle(TEST_BEAT_MS * 2)
    expect(shown(looks)).toEqual([7, 9, 11])
  })

  it('every station dropped at once, as at a deploy, leaves each remote with every look, sent to it once', async () => {
    const side = await playingWith([7, 9, 11], [7, 9])
    const phone = attach('phone', side)
    const tablet = attach('tablet', side)
    await settle()
    const before = saidLooks().length
    expect(before).toBe(4)

    for (const station of ['main', 'phone', 'tablet']) stations.line.cut(station)
    // Ready while the main station's own line is down: not put on a line that is not there.
    side.decode(11)
    // The phone is back before the main station, and asks into nothing.
    stations.line.restore('phone')
    await settle(1500)
    expect(saidLooks()).toHaveLength(before)

    stations.line.restore('main')
    await settle(100)
    stations.line.restore('tablet')
    await settle(20_000)
    expect(shown(phone.looks)).toEqual([7, 9, 11])
    expect(shown(tablet.looks)).toEqual([7, 9, 11])
    const since = saidLooks().slice(before)
    // What became ready while the line was down is said once to all, and each remote is told everything once.
    expect(since.filter((look) => look.to === 'all')).toEqual([{ to: 'all', id: '11' }])
    expect(since.filter((look) => look.to === 'phone').map((look) => look.id)).toEqual(['7', '9', '11'])
    expect(since.filter((look) => look.to === 'tablet').map((look) => look.id)).toEqual(['7', '9', '11'])
  })

  it('the main station says what became ready while its own line was down, once it is back', async () => {
    const side = await playingWith([7, 11], [7])
    const { looks } = attach('phone', side)
    await settle()

    stations.line.cut('main')
    side.decode(11)
    await settle(3000)
    expect(saidLooks()).toHaveLength(1)

    stations.line.restore('main')
    await settle(TEST_BEAT_MS * 2)
    expect(saidLooks().slice(1)).toEqual([{ to: 'all', id: '11' }])
    expect(shown(looks)).toEqual([7, 11])
  })

  it('a remote whose page loaded again is sent them all', async () => {
    const side = await playingWith([7, 9])
    const first = attach('phone', side)
    await settle()
    first.looks.close()
    first.remote.close()

    const again = attach('phone', side)
    await settle(1000)
    expect(shown(again.looks)).toEqual([7, 9])
    expect(saidLooks().slice(2)).toEqual([
      { to: 'phone', id: '7' },
      { to: 'phone', id: '9' },
    ])
  })

  it('a main station whose page loaded again says them to the remote that stayed, when that remote beats', async () => {
    const side = await playingWith([7, 9])
    const { remote, looks } = attach('phone', side)
    await settle()
    expect(saidLooks()).toHaveLength(2)

    // The page comes back with its piece and decodes its sounds, before the stations have told it of the phone.
    side.looks.close()
    side.main.close()
    const again = playing(side.main.arrangement.score)
    again.decode(7)
    again.decode(9, lookOf(90))
    await settle(100)
    expect(saidLooks()).toHaveLength(2)

    // The phone never asks for the piece: its beat names the piece of the page before, and it is sent this one whole.
    again.followed = true
    remote.beat()
    await settle()
    expect(saidLooks().slice(2)).toEqual([
      { to: 'phone', id: '7' },
      { to: 'phone', id: '9' },
    ])
    expect(shown(looks)).toEqual([7, 9])
    expect(looks.looks.get().get(9)?.peaks?.max[3]).toBeCloseTo(lookOf(90).peaks!.max[3], 2)
    await settle(TEST_BEAT_MS * 3)
    expect(saidLooks()).toHaveLength(4)
  })
})
