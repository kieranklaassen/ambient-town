// A main station and its remotes on the line the tests keep in memory, each
// with a real arrangement: what is pressed on one is read off the others.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { AGENT_AUTHOR, type Operation, type Score, type ScoreAudioTrack } from '@kieranklaassen/live-mix'

import { brushLaneId } from '@/audio/arrangement-score'
import { liveControl, liveControlOf } from '@/audio/live-controls'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import type { Marker } from '@/pages/live/markers'
import { ROOM_ROWS } from '@/pages/live/timeline-model'
import {
  TEST_BEAT_MS,
  createTestStations,
  pieceText,
  testStroke,
  type TestMain,
  type TestRemote,
  type TestStations,
} from './piece-testing'
import { pieceForLine } from './digest'
import { pack, unpack, type Entry, type Packed, type Unnumbered } from './wire'

/** As the follower has them: the least time between two edits sent, and how long it waits before it asks again. */
const OP_GAP_MS = 34
const ASK_AGAIN_MS = 2000
/** As the follower has it: how long a remote makes no edit before its page takes the confirmed piece itself. */
const STILL_MS = 2000

/** Lets the line deliver, what is being packed finish, and what waits its turn be sent. */
const settle = (ms = 600) => vi.advanceTimersByTimeAsync(ms)

const ids = (items: readonly { id: string }[]) => items.map((item) => item.id)

function clips(score: Score): string[] {
  const track = score.tracks.find((candidate): candidate is ScoreAudioTrack => candidate.id === 'brush-7')
  return track ? ids(track.clips) : []
}

function flat(op: Operation): Operation[] {
  return op.type === 'batch' ? op.ops.flatMap(flat) : [op]
}

const paint = (arrangement: Arrangement, id: string, startSec: number) =>
  arrangement.commit([...arrangement.strokes, testStroke(id, startSec)], 'Paint')

const move = (arrangement: Arrangement, id: string, startSec: number) =>
  arrangement.commit(
    arrangement.strokes.map((item) => (item.id === id ? { ...item, startSec } : item)),
    'Move',
  )

const erase = (arrangement: Arrangement, id: string) =>
  arrangement.commit(
    arrangement.strokes.filter((item) => item.id !== id),
    'Erase',
  )

/** Why each edit the main station did not apply was not, without the word that ends each answer to a `need`. */
const refusals = (stations: TestStations) =>
  stations
    .said('no')
    .filter((no) => no.why !== 'settled')
    .map((no) => no.why)

/** The piece of every station given is the main station's, to the byte, and every edit has been answered. */
function expectInStep(main: TestMain, ...remotes: TestRemote[]) {
  for (const remote of remotes) {
    expect(pieceText(remote.arrangement)).toBe(pieceText(main.arrangement))
    expect(remote.follower.status.pending).toBe(0)
  }
}

/** A piece whose stroke `a` aged away and is still in it. */
function agedAwayPiece(): Score {
  const arrangement = new Arrangement()
  arrangement.setAge(4)
  arrangement.commit([testStroke('a', 3, { row: ROOM_ROWS - 2, gainDb: -30 }), testStroke('b', 12, { row: 4 })], 'Paint')
  arrangement.age()
  expect(arrangement.age()).toEqual(['a'])
  return arrangement.score
}

let stations: TestStations

beforeEach(() => {
  vi.useFakeTimers()
  // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
  vi.stubGlobal('CompressionStream', undefined)
  stations = createTestStations()
})

afterEach(() => {
  vi.useRealTimers()
  vi.unstubAllGlobals()
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('a remote that attaches', () => {
  it('gets the piece whole, and holds the piece the main station holds but for what its plug-ins hold', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    main.arrangement.document.apply({ type: 'device.setState', device: 'ambient-limiter-1', state: 'AAAA' }, { history: false })
    const remote = stations.remote('r1', main)
    remote.arrangement.commit([testStroke('own', 5)], 'Paint')
    expect(remote.follower.status.state).toBe('waiting')
    expect(remote.follower.holds()).toEqual({ epoch: null, seq: 0 })

    await settle()
    expect(remote.follower.status).toEqual({ state: 'following', pending: 0, refused: 0, mismatches: 0 })
    expect(remote.follower.holds()).toEqual({ epoch: main.publisher.epoch, seq: main.publisher.stands().seq })
    expect(ids(remote.arrangement.strokes)).toEqual(['a'])
    expectInStep(main, remote)
    expect(remote.arrangement.score.master.inserts[0].state).toBeUndefined()
    // What was painted on it before the piece came was its own piece's, and went nowhere.
    expect(stations.said('op')).toEqual([])
  })

  it('tells whoever listens when what it says of itself changes', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    const states: string[] = []
    const stop = remote.follower.onChange(() => states.push(remote.follower.status.state))
    await settle()
    expect(states).toEqual(['following'])
    const { status } = remote.follower
    expect(remote.follower.status).toBe(status)
    stop()
    remote.arrangement.setAge(2)
    expect(states).toEqual(['following'])
    expect(remote.follower.status.pending).toBe(1)
  })
})

describe('a stroke painted', () => {
  it('on the main station appears on both remotes', async () => {
    const main = stations.main()
    const one = stations.remote('r1', main)
    const two = stations.remote('r2', main)
    await settle()

    const changes: string[] = []
    one.arrangement.document.onChange((change) => changes.push(change.kind))
    paint(main.arrangement, 'a', 3)
    await settle()
    expect(ids(one.arrangement.strokes)).toEqual(['a'])
    expect(ids(two.arrangement.strokes)).toEqual(['a'])
    expectInStep(main, one, two)
    // Each entry is a change to the piece the remote holds, and not another piece in its place.
    expect(changes.length).toBeGreaterThan(0)
    expect(changes).not.toContain('load')
    // It is the main station's history: nothing to undo of the remotes' own.
    expect(one.arrangement.undoSteps).toEqual([])
  })

  it('on a remote shows there at once, and appears on the main station and the other remote', async () => {
    const main = stations.main()
    const one = stations.remote('r1', main)
    const two = stations.remote('r2', main)
    await settle()

    const held = one.follower.holds().seq
    paint(one.arrangement, 'a', 3)
    expect(ids(one.arrangement.strokes)).toEqual(['a'])
    expect(main.arrangement.strokes).toEqual([])
    await settle()
    expect(ids(main.arrangement.strokes)).toEqual(['a'])
    expect(ids(two.arrangement.strokes)).toEqual(['a'])
    expectInStep(main, one, two)
    // One step of the main station's history, in the remote's name, with the step's name made this page load's own.
    expect(main.arrangement.undoSteps).toHaveLength(1)
    const steps = stations.said('op').filter((op) => op.history)
    expect(steps.map((op) => [op.gesture, op.by, op.to])).toEqual([[`${one.run}:step-1`, 'person', 'main']])
    // Each says where the piece stood when it was made; the next was made after another edit landed.
    expect(steps.map((op) => op.base)).toEqual([held])
    paint(one.arrangement, 'b', 12)
    await settle()
    expect(stations.said('op').pop()?.base).toBeGreaterThan(held)
    expect(stations.said('op').pop()?.base).toBe(one.follower.holds().seq - 1)
    expect(main.arrangement.document.history.peekUndo()?.author).toEqual({ id: 'station:r1', kind: 'human' })
  })

  it('by an agent on a remote is the agent’s on the main station', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    remote.arrangement.document.apply({ type: 'score.setMeta', patch: { age: { rows: 2 } } }, { author: AGENT_AUTHOR, label: 'Change age' })
    await settle()
    expect(main.arrangement.snapshot.age).toBe(2)
    expect(main.arrangement.document.history.peekUndo()?.author).toEqual({ id: 'station:r1', kind: 'agent' })
    expectInStep(main, remote)
  })

  it('on two remotes within the same moment lands twice, each stroke on its beat, under a level lane of both', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const one = stations.remote('r1', main)
    const two = stations.remote('r2', main)
    await settle()
    stations.line.set({ delayMs: 50 })

    const automation: [number, number][] = [
      [0, 1],
      [1, 0.25],
    ]
    one.arrangement.commit([...one.arrangement.strokes, testStroke('p', 8, { automation })], 'Paint')
    two.arrangement.commit([...two.arrangement.strokes, testStroke('q', 20, { automation })], 'Paint')
    await settle()

    expect(ids(main.arrangement.strokes)).toEqual(['a', 'p', 'q'])
    expect(main.arrangement.score.meta?.beats).toEqual({ a: 6, p: 16, q: 40 })
    const alone = new Arrangement()
    alone.commit([testStroke('a', 3), testStroke('p', 8, { automation }), testStroke('q', 20, { automation })], 'Paint')
    const lane = (score: Score) => score.lanes.find((candidate) => candidate.id === brushLaneId(7))?.breakpoints
    expect(lane(main.arrangement.score)).toEqual(lane(alone.score))
    expect(lane(main.arrangement.score)?.length).toBeGreaterThan(0)
    expectInStep(main, one, two)
  })
})

describe('an edit a remote made that the main station answers otherwise', () => {
  it('is dropped when the main station refuses it, and the edit made after it still lands', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    paint(main.arrangement, 'b', 12)
    const remote = stations.remote('r1', main)
    await settle()
    stations.line.set({ delayMs: 100 })

    // The stroke is erased where the piece plays; the remote, which has not heard, moves it and then paints another.
    erase(main.arrangement, 'a')
    move(remote.arrangement, 'a', 5)
    paint(remote.arrangement, 'c', 20)
    expect(ids(remote.arrangement.strokes)).toEqual(['a', 'b', 'c'])
    expect(remote.follower.status.pending).toBe(2)
    await settle()

    expect(refusals(stations)).toEqual(['fit'])
    expect(ids(remote.arrangement.strokes)).toEqual(['b', 'c'])
    expect(ids(main.arrangement.strokes)).toEqual(['b', 'c'])
    expect(remote.follower.status).toMatchObject({ pending: 0, refused: 1 })
    expectInStep(main, remote)
  })

  it('is replaced by what the main station made of it, when it was made on a piece that had moved on', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const remote = stations.remote('r1', main)
    await settle()
    stations.line.set({ delayMs: 100 })

    paint(main.arrangement, 'q', 20)
    paint(remote.arrangement, 'p', 8)
    // The remote wrote the beats as it saw them, without the stroke it had not heard of.
    expect(remote.arrangement.score.meta?.beats).toEqual({ a: 6, p: 16 })
    await settle()

    const echo = stations.said('entry').find((entry) => entry.echo?.station === 'r1')
    expect(echo?.op).not.toEqual(JSON.parse(JSON.stringify(stations.said('op')[0].op)))
    expect(remote.arrangement.score.meta?.beats).toEqual({ a: 6, p: 16, q: 40 })
    expect(remote.follower.status).toMatchObject({ pending: 0, refused: 0 })
    expectInStep(main, remote)
  })

  it('keeps what the main station did meanwhile when another is made on top of it before it is answered', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const remote = stations.remote('r1', main)
    await settle()
    stations.line.set({ delayMs: 100 })

    paint(main.arrangement, 'q', 20)
    await vi.advanceTimersByTimeAsync(20)
    paint(remote.arrangement, 'p', 8)
    await vi.advanceTimersByTimeAsync(130)
    // The stroke from the main station has come, under the remote's own, which wrote the beats without it.
    expect(ids(remote.arrangement.strokes)).toEqual(['a', 'p', 'q'])
    expect(remote.follower.status.pending).toBe(1)
    paint(remote.arrangement, 'r', 24)
    await settle()

    expect(main.arrangement.score.meta?.beats).toEqual({ a: 6, p: 16, q: 40, r: 48 })
    expect(remote.follower.status).toMatchObject({ pending: 0, refused: 0 })
    expectInStep(main, remote)
  })

  it('is taken off the page when the main station says it did not apply it', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    const { age } = remote.arrangement.snapshot

    // It never arrives; the main station's word on it is written by hand.
    stations.line.set({ drop: 1 })
    remote.arrangement.setAge(2)
    await settle(100)
    stations.line.set({ drop: 0 })
    expect(remote.arrangement.snapshot.age).toBe(2)
    main.wire.send({ kind: 'no', run: remote.run, n: 1, ...main.publisher.stands(), why: 'fit' } as never, 'r1')
    await settle(100)
    expect(remote.follower.status).toMatchObject({ pending: 0, refused: 1 })
    expect(remote.arrangement.snapshot.age).toBe(age)
    expectInStep(main, remote)
  })

  it('is not counted as lost when the main station had nothing left to do for it: two remotes paint a new sound at once', async () => {
    const main = stations.main()
    const one = stations.remote('r1', main)
    const two = stations.remote('r2', main)
    await settle()
    stations.line.set({ delayMs: 100 })

    // Each gives the sound its place in the piece before its stroke, and neither has heard of the other's.
    paint(one.arrangement, 'p', 8)
    paint(two.arrangement, 'q', 20)
    await settle(2000)
    expect(ids(main.arrangement.strokes)).toEqual(['p', 'q'])
    // The place the second one made was made already: the main station says so, and that is no edit gone.
    expect(stations.said('no').flatMap((no) => (no.why === 'settled' ? [] : [no.why]))).toEqual(['gone'])
    expect(one.follower.status).toMatchObject({ pending: 0, refused: 0 })
    expect(two.follower.status).toMatchObject({ pending: 0, refused: 0 })
    expectInStep(main, one)
    expectInStep(main, two)
  })

  it('is not dropped when word that it was dealt with overtakes its entry', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    const { epoch, seq } = main.publisher.stands()

    remote.arrangement.setAge(2)
    // What goes to one station and what goes to all are not ordered against each other: the word
    // that the edit was dealt with, with the piece one entry on, comes before that entry.
    main.wire.send({ kind: 'no', run: remote.run, n: 1, epoch, seq: seq + 1, why: 'settled' }, 'r1')
    await settle()
    expect(remote.follower.status).toMatchObject({ pending: 0, refused: 0 })
    expect(remote.arrangement.snapshot.age).toBe(2)
    expectInStep(main, remote)
  })

  it('does not hide what was done where the piece plays while it is on its way', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    stations.line.set({ delayMs: 100 })

    paint(main.arrangement, 'm', 12)
    remote.arrangement.setAge(2)
    await vi.advanceTimersByTimeAsync(150)
    // The main station's stroke shows under the remote's edit, which is not answered yet.
    expect(remote.follower.status.pending).toBe(1)
    expect(ids(remote.arrangement.strokes)).toEqual(['m'])
    expect(remote.arrangement.snapshot.age).toBe(2)
    await settle()
    expectInStep(main, remote)
  })

  it.each([
    ['of the page before', { station: 'r1', run: 'r1-run-before', n: 1 }],
    ['of another station', { station: 'r2', run: 'r1-run-1', n: 1 }],
  ])('is not taken as answered by an entry that answers an edit %s', async (_whose, echo) => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    expect(remote.run).toBe('r1-run-1')
    await settle()
    stations.line.set({ delayMs: 100 })

    remote.arrangement.setAge(2)
    const { epoch, seq } = main.publisher.stands()
    // Not one the main station has: only what its echo names matters here.
    main.wire.send({
      kind: 'entry',
      epoch,
      seq: seq + 1,
      after: seq,
      op: { type: 'score.setMeta', patch: { age: { rows: 4 } } },
      entryKind: 'apply',
      label: null,
      echo,
    })
    await vi.advanceTimersByTimeAsync(150)
    expect(remote.follower.status.pending).toBe(1)
    // Its own edit still shows on top.
    expect(remote.arrangement.snapshot.age).toBe(2)
  })

  it('is dropped, and counted, when the main station answers a later one and never got it', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const remote = stations.remote('r1', main)
    await settle()

    stations.line.set({ drop: 1 })
    remote.arrangement.setAge(2)
    await settle(100)
    stations.line.set({ drop: 0 })
    paint(remote.arrangement, 'b', 12)
    expect(remote.follower.status.pending).toBe(2)
    await settle()

    // The main station takes a remote's edits in the order they were sent, and does not go back for one.
    expect(ids(main.arrangement.strokes)).toEqual(['a', 'b'])
    expect(main.arrangement.snapshot.age).not.toBe(2)
    expect(remote.arrangement.snapshot.age).not.toBe(2)
    expect(remote.follower.status).toMatchObject({ pending: 0, refused: 1 })
    await settle(ASK_AGAIN_MS * 2)
    expectInStep(main, remote)
  })

  it('leaves the remote holding the main station’s piece itself once nothing is on its way and no pointer is down', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const remote = stations.remote('r1', main)
    await settle()
    stations.line.set({ delayMs: 100 })

    paint(main.arrangement, 'q', 20)
    paint(remote.arrangement, 'p', 8)
    await settle()
    // Its log starts over with the piece, and holds none of the pieces it was made again from on the way.
    expect(remote.arrangement.document.log.entries.map((entry) => entry.op.type)).not.toContain('score.replace')
    expectInStep(main, remote)

    // With the pointer still down the piece is made again where it is, and the gesture goes on as one step.
    remote.arrangement.beginGesture()
    paint(main.arrangement, 'r', 24)
    paint(remote.arrangement, 's', 28)
    await settle()
    expect(remote.arrangement.gestureOpen).toBe(true)
    expect(remote.arrangement.document.log.entries.map((entry) => entry.op.type)).toContain('score.replace')
    move(remote.arrangement, 's', 29)
    remote.arrangement.endGesture()
    await settle()
    expectInStep(main, remote)
    const steps = main.arrangement.undoSteps.length
    main.arrangement.undo()
    expect(main.arrangement.undoSteps).toHaveLength(steps - 1)
    expect(ids(main.arrangement.strokes)).not.toContain('s')
  })

  it('lets go of the pieces its page was made again from when the main station took its edit as it was sent', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const remote = stations.remote('r1', main)
    await settle()
    stations.line.set({ delayMs: 100 })
    const remade = () => remote.arrangement.document.log.entries.filter((entry) => entry.op.type === 'score.replace').length

    // The main station's stroke lands under a knob turned on the remote, which the main station takes as it is.
    paint(main.arrangement, 'q', 20)
    remote.arrangement.setControl('reverb.mix', 0.4)
    await vi.advanceTimersByTimeAsync(300)
    expect(remote.follower.status).toMatchObject({ pending: 0, refused: 0 })
    expect(remade()).toBe(1)

    await settle(STILL_MS)
    expect(remade()).toBe(0)
    expect(remote.arrangement.document.log.length).toBe(0)
    expectInStep(main, remote)
  })

  it('keeps a knob’s turn one undo step on the main station, though the page was made again in the middle of it', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    stations.line.set({ delayMs: 20 })
    const steps = main.arrangement.undoSteps.length
    const mixOf = (arrangement: Arrangement) => liveControlOf(arrangement.score, liveControl('reverb.mix'))
    const mix = mixOf(main.arrangement)

    // Turned for longer than the remote waits before its page takes the confirmed piece, with never half a second
    // between two moves. Something that is no undo step lands on the main station under the second move.
    for (let move = 1; move <= 12; move += 1) {
      if (move === 2) main.arrangement.document.apply({ type: 'score.setMeta', patch: { note: { n: 1 } } }, { history: false })
      remote.arrangement.setControl('reverb.mix', 0.3 + move / 100)
      await vi.advanceTimersByTimeAsync(300)
    }
    expect(main.arrangement.undoSteps).toHaveLength(steps + 1)
    expect(remote.arrangement.document.log.entries.map((entry) => entry.op.type)).toContain('score.replace')
    await settle(STILL_MS)
    expect(remote.arrangement.document.log.length).toBe(0)
    expectInStep(main, remote)
    expect(mixOf(main.arrangement)).toBeCloseTo(0.42)

    // One step back is the knob where it was before the turn.
    main.arrangement.undo()
    expect(mixOf(main.arrangement)).toBeCloseTo(mix)
  })
})

describe('undo and redo', () => {
  it('on the main station after a remote’s edit reach both remotes, and so does a redo a remote asks for', async () => {
    const main = stations.main()
    const one = stations.remote('r1', main)
    const two = stations.remote('r2', main)
    await settle()
    paint(one.arrangement, 'a', 3)
    await settle()

    main.arrangement.undo()
    await settle()
    expect(one.arrangement.strokes).toEqual([])
    expect(two.arrangement.strokes).toEqual([])
    expect(stations.said('entry').map((entry) => entry.entryKind)).toContain('undo')

    // The press goes to the main station (by the commands, which the test stands in for) and comes back as an entry.
    expect(two.arrangement.redo()).toBe(true)
    await settle()
    expect(stations.said('entry').map((entry) => entry.entryKind)).toContain('redo')
    expect(ids(one.arrangement.strokes)).toEqual(['a'])
    expect(ids(two.arrangement.strokes)).toEqual(['a'])
    expectInStep(main, one, two)
  })
})

describe('what a plug-in holds on the main station', () => {
  it('reaches no remote, and the pieces still compare as the same', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    const heard = stations.line.relayed.length

    main.arrangement.document.apply({ type: 'device.setState', device: 'ambient-limiter-1', state: 'AAAA' }, { history: false })
    await settle()
    expect(stations.line.relayed).toHaveLength(heard)

    main.arrangement.setAge(2)
    await settle(TEST_BEAT_MS * 2)
    expect(stations.said('back').length).toBeGreaterThan(0)
    expect(remote.follower.holds().seq).toBe(main.publisher.stands().seq)
    expect(remote.follower.status).toMatchObject({ state: 'following', mismatches: 0 })
    expect(stations.said('snap')).toHaveLength(1)
    expectInStep(main, remote)
  })
})

describe('another piece put in place on the main station', () => {
  it('replaces every remote’s piece and what they had on its way', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const one = stations.remote('r1', main)
    const two = stations.remote('r2', main)
    await settle()
    stations.line.set({ delayMs: 100 })

    const other = new Arrangement()
    other.commit([testStroke('z', 8)], 'Paint')
    main.arrangement.replace(other.score)
    // Painted on the piece that has just gone.
    paint(one.arrangement, 'late', 20)
    expect(one.follower.status.pending).toBe(1)
    // The piece comes, and the edit goes with the piece it was made on, before the main station's word on it.
    await vi.advanceTimersByTimeAsync(150)
    expect(ids(one.arrangement.strokes)).toEqual(['z'])
    expect(one.follower.status).toMatchObject({ pending: 0, refused: 1 })
    await settle()
    expect(one.follower.status).toMatchObject({ pending: 0, refused: 1 })

    expect(ids(one.arrangement.strokes)).toEqual(['z'])
    expect(ids(two.arrangement.strokes)).toEqual(['z'])
    expect(ids(main.arrangement.strokes)).toEqual(['z'])
    expect(one.follower.holds().epoch).toBe(main.publisher.epoch)
    expectInStep(main, one, two)

    // And edits go both ways in the new epoch.
    paint(one.arrangement, 'y', 12)
    paint(main.arrangement, 'x', 16)
    await settle()
    expect(ids(main.arrangement.strokes).sort()).toEqual(['x', 'y', 'z'])
    expectInStep(main, one, two)
  })
})

describe('a piece that comes whole', () => {
  const pieceWith = (id: string) => {
    const arrangement = new Arrangement()
    arrangement.commit([testStroke(id, 8)], 'Paint')
    return pieceForLine(arrangement.score)
  }
  const plain = (piece: unknown): Packed => ({ as: 'json', data: JSON.stringify(piece) })

  it('is followed by the entries of its epoch that came before it did', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()

    // The entry leaves at once; the piece it follows is still being packed.
    main.arrangement.replace()
    paint(main.arrangement, 'a', 3)
    await settle(100)
    expect(ids(remote.arrangement.strokes)).toEqual(['a'])
    expectInStep(main, remote)
  })

  it('is of another epoch, and what the main station said of the one before is not waited for', async () => {
    const main = stations.main()
    for (const rows of [2, 4, 2, 4] as const) main.arrangement.setAge(rows)
    const remote = stations.remote('r1', main)
    await settle()

    // An entry is lost, and the answer to a beat says the piece is further than the remote holds.
    stations.line.set({ drop: 1 })
    main.arrangement.setAge(2)
    await settle(100)
    stations.line.set({ drop: 0 })
    remote.beat()
    await settle(100)
    expect(remote.follower.holds().seq).toBeLessThan(main.publisher.stands().seq)
    const further = main.publisher.stands().seq

    // Another piece is put in place before the remote has caught up; its numbers start lower.
    main.arrangement.replace()
    await settle()
    expect(main.publisher.stands().seq).toBeLessThan(further)
    expectInStep(main, remote)
    const asked = stations.said('need').length
    await settle(ASK_AGAIN_MS * 4)
    expect(stations.said('need')).toHaveLength(asked)
  })

  it('is taken in the order it came with another, however long each takes to open', async () => {
    vi.unstubAllGlobals()
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await vi.waitFor(() => expect(remote.follower.status.state).toBe('following'))
    const loaded: string[][] = []
    remote.arrangement.document.onChange((change) => {
      if (change.kind === 'load') loaded.push(ids(remote.arrangement.strokes))
    })

    // One that has to be made large again first, and one after it that is ready as it is.
    const slow = await pack(pieceWith('slow'))
    expect(slow.as).toBe('gzip')
    main.wire.send({ kind: 'snap', epoch: 'another:1', seq: 0, piece: slow, status: {} }, 'r1')
    main.wire.send({ kind: 'snap', epoch: 'another:2', seq: 0, piece: plain(pieceWith('quick')), status: {} }, 'r1')
    await vi.waitFor(() => expect(loaded).toHaveLength(2))
    expect(loaded).toEqual([['slow'], ['quick']])
    expect(remote.follower.holds().epoch).toBe('another:2')
  })

  it('is not put in the place of a piece that is the page’s own again by the time it is open', async () => {
    vi.unstubAllGlobals()
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await vi.waitFor(() => expect(remote.follower.status.state).toBe('following'))

    const slow = await pack(pieceWith('slow'))
    main.wire.send({ kind: 'snap', epoch: 'another:1', seq: 0, piece: slow, status: {} }, 'r1')
    await vi.advanceTimersByTimeAsync(0)
    // The follower is let go of while the piece is being made large again.
    remote.follower.close()
    remote.arrangement.replace()
    paint(remote.arrangement, 'own', 5)
    // As long again, twice, as the opening takes.
    await unpack(slow)
    await unpack(slow)
    expect(ids(remote.arrangement.strokes)).toEqual(['own'])
  })

  it('ends the following when it cannot be put in place', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()

    vi.spyOn(remote.arrangement, 'adopt').mockImplementationOnce(() => {
      throw new Error('no room')
    })
    main.wire.send({ kind: 'snap', epoch: 'another:1', seq: 0, piece: plain(pieceWith('first')), status: {} }, 'r1')
    await settle(100)
    expect(remote.follower.status.state).toBe('stopped')
  })

  it('ends the following when it cannot be opened: it is not asked for over and over', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    const asked = stations.said('need').length

    main.wire.send({ kind: 'snap', epoch: 'another:1', seq: 0, piece: { as: 'json', data: '{"format":' }, status: {} }, 'r1')
    await settle(ASK_AGAIN_MS * 3)
    expect(remote.follower.status.state).toBe('stopped')
    expect(stations.said('need')).toHaveLength(asked)
  })
})

describe('edits made faster than the line takes them', () => {
  const marker = (sec: number): Marker[] => [{ id: 'm1', sec, name: '' }]

  it('go as at most thirty a second, each answered, and a drag is still one step', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const remote = stations.remote('r1', main)
    await settle()
    const steps = main.arrangement.undoSteps.length

    // Forty moves of a marker within a second, under one pointer.
    remote.arrangement.beginGesture()
    for (let turn = 0; turn < 40; turn += 1) {
      remote.arrangement.setMarkers(marker(1 + turn / 10), 'Move marker')
      await vi.advanceTimersByTimeAsync(25)
    }
    remote.arrangement.endGesture()
    const markerOps = stations.said('op')
    expect(markerOps.length).toBeLessThanOrEqual(30)
    expect(markerOps.length).toBeGreaterThan(10)
    // Each carries the marker as it stood when it was sent: one write, the last of those made since.
    expect(markerOps.every((op) => (op.op as Operation).type === 'score.setMeta')).toBe(true)
    await settle()
    expect(main.arrangement.snapshot.markers).toEqual(marker(1 + 39 / 10))
    expect(main.arrangement.undoSteps).toHaveLength(steps + 1)

    // Forty moves of a stroke within a second.
    remote.arrangement.beginGesture()
    for (let turn = 0; turn < 40; turn += 1) {
      move(remote.arrangement, 'a', 3 + turn / 10)
      await vi.advanceTimersByTimeAsync(25)
    }
    remote.arrangement.endGesture()
    const strokeOps = stations.said('op').slice(markerOps.length)
    expect(strokeOps.length).toBeLessThanOrEqual(30)
    await settle()
    expect(main.arrangement.strokes[0].startSec).toBe(3 + 39 / 10)
    expect(main.arrangement.undoSteps).toHaveLength(steps + 2)

    // Every one was answered by an entry, and none is left on its way.
    const answered = stations
      .said('entry')
      .flatMap((entry) => (entry.echo?.station === 'r1' ? [entry.echo.n] : []))
      .sort((a, b) => a - b)
    expect(answered).toEqual(stations.said('op').map((op) => op.n))
    expect(refusals(stations)).toEqual([])
    expectInStep(main, remote)
    main.arrangement.undo()
    expect(main.arrangement.strokes[0].startSec).toBe(3)
  })

  it('never has two within the gap, however many steps were made at once', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    const sentAt: number[] = []
    main.wire.onMessage(({ body, at }) => {
      if (body.kind === 'op') sentAt.push(at)
    })

    // A stroke of a new sound is its track, which is no step, and then the stroke; and four more steps after it.
    paint(remote.arrangement, 'a', 3)
    for (const rows of [2, 4, 2, 4] as const) remote.arrangement.setAge(rows)
    await settle()
    expect(sentAt.length).toBe(6)
    expect(sentAt.slice(1).every((at, index) => at - sentAt[index] >= OP_GAP_MS)).toBe(true)
    expect(Math.floor(1000 / OP_GAP_MS)).toBeLessThanOrEqual(30)
    expect(main.arrangement.snapshot.age).toBe(4)
    expectInStep(main, remote)
  })

  it('merges what the edits of one batch did to the beats', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    paint(main.arrangement, 'b', 12)
    const remote = stations.remote('r1', main)
    await settle()

    remote.arrangement.beginGesture()
    paint(remote.arrangement, 'c', 20)
    move(remote.arrangement, 'c', 21)
    erase(remote.arrangement, 'a')
    remote.arrangement.endGesture()
    await settle()
    const [op] = stations.said('op')
    expect(stations.said('op')).toHaveLength(1)
    expect(op.beats).toEqual({ set: { c: 42 }, removed: ['a'] })
    // Named as the step is named where it was made: by the last of its edits.
    expect(op.label).toBe('Erase')
    // The beats were written three times, and go once.
    expect(flat(op.op as Operation).filter((inner) => inner.type === 'score.setMeta')).toHaveLength(1)
    expectInStep(main, remote)
  })
})

describe('the clips of strokes that aged away', () => {
  it('are taken out once when two remotes each paint a stroke, and both strokes land', async () => {
    const main = stations.main('main', undefined, agedAwayPiece())
    // Opening the piece cleared them out; they age away again here.
    main.arrangement.adopt(agedAwayPiece())
    const one = stations.remote('r1', main)
    const two = stations.remote('r2', main)
    await settle()
    expect(clips(one.arrangement.score)).toEqual(['a', 'b'])
    stations.line.set({ delayMs: 50 })

    paint(one.arrangement, 'p', 8)
    paint(two.arrangement, 'q', 20)
    await settle()

    expect(clips(main.arrangement.score)).toEqual(['p', 'b', 'q'])
    const removals = stations
      .said('entry')
      .flatMap((entry) => flat(entry.op as Operation))
      .filter((op) => op.type === 'clip.remove')
    expect(removals).toEqual([{ type: 'clip.remove', track: 'brush-7', id: 'a' }])
    expectInStep(main, one, two)
  })
})

describe('a station whose page is loaded again under the same id', () => {
  it('is in step again when it is the remote, and its edits land under its new run', async () => {
    const main = stations.main()
    const first = stations.remote('r1', main)
    await settle()
    paint(first.arrangement, 'a', 3)
    paint(first.arrangement, 'b', 12)
    await settle()
    first.close()

    const again = stations.remote('r1', main)
    expect(again.run).not.toBe(first.run)
    await settle()
    expect(ids(again.arrangement.strokes)).toEqual(['a', 'b'])
    // Its count starts again at one, and is not taken for the edits of the page before.
    paint(again.arrangement, 'c', 20)
    paint(main.arrangement, 'd', 24)
    await settle()
    expect(ids(main.arrangement.strokes)).toEqual(['a', 'b', 'c', 'd'])
    expectInStep(main, again)

    // Nor is the main station's word on the edits of the page before taken for word on its own.
    stations.line.set({ delayMs: 100 })
    const { epoch, seq } = main.publisher.stands()
    paint(again.arrangement, 'e', 28)
    main.wire.send({ kind: 'no', run: first.run, n: 99, epoch, seq, why: 'settled' }, 'r1')
    await settle()
    expect(ids(main.arrangement.strokes)).toEqual(['a', 'b', 'c', 'd', 'e'])
    expect(again.follower.status).toMatchObject({ pending: 0, refused: 0 })
    expectInStep(main, again)
  })

  it('is followed again when it is the main station, with the piece it has now', async () => {
    const first = stations.main()
    paint(first.arrangement, 'a', 3)
    const remote = stations.remote('r1', first)
    await settle()
    const saved = first.arrangement.score
    first.close()

    // The page comes back with its saved piece, and knows nobody. The remote's next beat names the piece before.
    const main = stations.main('main', undefined, saved)
    paint(main.arrangement, 'b', 12)
    await settle()
    expect(remote.follower.holds().epoch).not.toBe(main.publisher.epoch)
    await settle(TEST_BEAT_MS)

    expect(remote.follower.holds().epoch).toBe(main.publisher.epoch)
    expect(ids(remote.arrangement.strokes)).toEqual(['a', 'b'])
    paint(remote.arrangement, 'c', 20)
    paint(main.arrangement, 'd', 24)
    await settle()
    expect(ids(main.arrangement.strokes)).toEqual(['a', 'b', 'c', 'd'])
    expectInStep(main, remote)
  })

  it('takes the main station’s new piece at once when an edit of its own is refused for the piece before', async () => {
    const first = stations.main()
    paint(first.arrangement, 'a', 3)
    const remote = stations.remote('r1', first)
    await settle()
    const saved = first.arrangement.score
    first.close()
    const main = stations.main('main', undefined, saved)
    paint(main.arrangement, 'b', 12)

    // What the remote does before it has heard is on the piece of the page before, and is dropped.
    paint(remote.arrangement, 'lost', 20)
    await settle()
    expect(stations.said('no').map((no) => no.why)).toContain('epoch')
    expect(remote.follower.holds().epoch).toBe(main.publisher.epoch)
    expect(ids(remote.arrangement.strokes)).toEqual(['a', 'b'])
    expect(remote.follower.status).toMatchObject({ pending: 0, refused: 1 })
    expectInStep(main, remote)
  })
})

describe('a remote whose line was cut', () => {
  it('catches up from the main station’s log, and sends nothing again that the main station has', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const remote = stations.remote('r1', main)
    const other = stations.remote('r2', main)
    await settle()
    stations.line.set({ delayMs: 100 })

    // Three edits leave the remote; the line drops before anything comes back.
    for (const [id, startSec] of [
      ['p', 8],
      ['q', 12],
      ['r', 16],
    ] as const) {
      paint(remote.arrangement, id, startSec)
      await vi.advanceTimersByTimeAsync(OP_GAP_MS)
    }
    expect(stations.said('op').filter((op) => op.history)).toHaveLength(3)
    stations.line.cut('r1')
    const snaps = stations.said('snap').length

    // Twenty entries are made meanwhile, which it does not hear; and it sends nothing into the line that is down.
    await settle(300)
    for (let turn = 0; turn < 20; turn += 1) main.arrangement.setAge(turn % 2 === 0 ? 2 : 0)
    await settle(ASK_AGAIN_MS * 2)
    expect(main.arrangement.document.log.lastSeq - remote.follower.holds().seq).toBeGreaterThanOrEqual(20)
    expect(remote.follower.status.pending).toBe(3)
    const sent = stations.said('op').length

    const asked = stations.said('need').length
    stations.line.restore('r1')
    await settle()
    expect(stations.said('snap')).toHaveLength(snaps)
    expect(stations.said('need').slice(asked)).toEqual([
      { kind: 'need', run: remote.run, epoch: main.publisher.epoch, seq: remote.follower.holds().seq - 23 },
    ])
    // The three had arrived, and came back as entries from the log: none went out again.
    expect(stations.said('op').slice(sent)).toEqual([])
    expect(ids(main.arrangement.strokes)).toEqual(['a', 'p', 'q', 'r'])
    expect(main.arrangement.undoSteps).toHaveLength(1 + 3 + 20)
    expect(refusals(stations)).toEqual([])
    expectInStep(main, remote, other)
  })

  it('sends again the edits the main station never got, in order and before any made since, once it knows which', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const remote = stations.remote('r1', main)
    await settle()

    paint(remote.arrangement, 'p', 8)
    await settle(100)
    // Every socket drops, as when the server is put down, with two edits on their way.
    stations.line.set({ delayMs: 100 })
    paint(remote.arrangement, 'q', 12)
    await vi.advanceTimersByTimeAsync(OP_GAP_MS)
    paint(remote.arrangement, 'r', 16)
    await vi.advanceTimersByTimeAsync(OP_GAP_MS)
    stations.line.cut('main')
    stations.line.cut('r1')
    await settle(100)
    expect(ids(main.arrangement.strokes)).toEqual(['a', 'p'])
    expect(remote.follower.status.pending).toBe(2)
    const sent = stations.said('op').length

    // The remote is back first, and what it asks goes to nobody. It paints on, and sends nothing yet.
    stations.line.restore('r1')
    await settle(100)
    paint(remote.arrangement, 's', 20)
    await settle(100)
    expect(stations.said('op')).toHaveLength(sent)
    expect(remote.follower.status.pending).toBe(3)

    stations.line.restore('main')
    await settle(ASK_AGAIN_MS * 2)
    // The two went again under the numbers they had, and then the one made since.
    const numbers = stations.said('op').map((op) => op.n)
    expect(numbers.slice(sent)).toEqual([...numbers.slice(sent - 2, sent), numbers[sent - 1] + 1])
    expect(ids(main.arrangement.strokes)).toEqual(['a', 'p', 'q', 'r', 's'])
    expect(main.arrangement.undoSteps).toHaveLength(1 + 4)
    expect(refusals(stations)).toEqual([])
    expect(remote.follower.status).toMatchObject({ pending: 0, refused: 0 })
    expectInStep(main, remote)
  })

  it('goes on asking until the main station is back, with nothing of its own on its way', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    stations.line.cut('main')
    stations.line.cut('r1')
    await settle(100)

    stations.line.restore('r1')
    await settle(100)
    remote.arrangement.setAge(2)
    await settle(ASK_AGAIN_MS * 2)
    expect(stations.said('op')).toEqual([])

    stations.line.restore('main')
    await settle(ASK_AGAIN_MS)
    expect(main.arrangement.snapshot.age).toBe(2)
    expectInStep(main, remote)
  })

  it('keeps what is done on it meanwhile off the line, and sends it as it stands when the line is back', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    stations.line.cut('r1')
    const before = stations.line.relayed.length

    remote.arrangement.beginGesture()
    for (let turn = 0; turn < 40; turn += 1) {
      remote.arrangement.setMarkers([{ id: 'm1', sec: 1 + turn / 10, name: '' }], 'Move marker')
      await vi.advanceTimersByTimeAsync(50)
    }
    remote.arrangement.endGesture()
    await settle(ASK_AGAIN_MS * 2)
    stations.line.restore('r1')
    await settle()

    const kinds = stations.line.relayed.slice(before).map(({ message }) => message.body.kind)
    expect(kinds.filter((kind) => kind === 'op')).toHaveLength(1)
    expect(kinds.filter((kind) => kind === 'need')).toHaveLength(1)
    expect(main.arrangement.snapshot.markers).toEqual([{ id: 'm1', sec: 1 + 39 / 10, name: '' }])
    expectInStep(main, remote)
  })

  it('keeps an edit made the moment the line went with what is made after it', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    const before = stations.said('op').length

    remote.arrangement.beginGesture()
    remote.arrangement.setMarkers([{ id: 'm1', sec: 1, name: '' }], 'Move marker')
    // Before its turn to be sent has come.
    stations.line.cut('r1')
    await settle(100)
    remote.arrangement.setMarkers([{ id: 'm1', sec: 2, name: '' }], 'Move marker')
    remote.arrangement.endGesture()
    await settle(100)
    stations.line.restore('r1')
    await settle()

    expect(stations.said('op').slice(before)).toHaveLength(1)
    expect(main.arrangement.snapshot.markers).toEqual([{ id: 'm1', sec: 2, name: '' }])
    expect(main.arrangement.undoSteps).toHaveLength(1)
    expectInStep(main, remote)
  })

  it('drops an edit that was refused while it was away, though it never heard so', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const remote = stations.remote('r1', main)
    await settle()
    stations.line.set({ delayMs: 100 })

    erase(main.arrangement, 'a')
    move(remote.arrangement, 'a', 5)
    await vi.advanceTimersByTimeAsync(50)
    stations.line.cut('r1')
    await settle()
    // Refused, and the word of it went to a socket that was gone.
    expect(refusals(stations)).toEqual(['fit'])
    expect(ids(remote.arrangement.strokes)).toEqual(['a'])

    stations.line.restore('r1')
    await settle()
    expect(remote.arrangement.strokes).toEqual([])
    expect(remote.follower.status).toMatchObject({ pending: 0, refused: 1 })
    expectInStep(main, remote)
  })
})

describe('a line that loses messages', () => {
  it('is made up for: an entry that never came is asked for when the next one shows the hole', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()

    stations.line.set({ drop: 1 })
    paint(main.arrangement, 'a', 3)
    await settle(100)
    stations.line.set({ drop: 0 })
    main.arrangement.setAge(2)
    await settle(ASK_AGAIN_MS)
    expect(ids(remote.arrangement.strokes)).toEqual(['a'])
    expect(stations.said('snap')).toHaveLength(1)
    expectInStep(main, remote)
  })

  it('is made up for at once when an entry does not follow what is held: what the main station sent nobody is asked for', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()

    // The main station takes the remote for gone, and publishes to nobody.
    stations.line.gone('r1')
    await settle(100)
    paint(main.arrangement, 'a', 3)
    await settle(100)
    expect(stations.said('entry')).toEqual([])
    // It is heard again, and the next entry says it follows one the remote never got.
    remote.beat()
    await settle(100)
    const asked = stations.said('need').length
    for (const rows of [2, 4, 2] as const) main.arrangement.setAge(rows)
    await settle(100)
    expect(ids(remote.arrangement.strokes)).toEqual(['a'])
    expect(stations.said('snap')).toHaveLength(1)
    // Asked once, though three entries came that did not follow.
    expect(stations.said('need')).toHaveLength(asked + 1)
    expectInStep(main, remote)
  })

  it('is made up for when nothing follows the one that was lost: the answer to a beat says where the piece stands', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()

    stations.line.set({ drop: 1 })
    paint(main.arrangement, 'a', 3)
    await settle(100)
    stations.line.set({ drop: 0 })
    await settle(TEST_BEAT_MS + ASK_AGAIN_MS + 600)
    expect(ids(remote.arrangement.strokes)).toEqual(['a'])
    expectInStep(main, remote)
  })

  it('is made up for when the wire finds a number of the main station’s missing, whatever it was', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    main.arrangement.setAge(2)
    await settle()

    stations.line.set({ drop: 1 })
    paint(main.arrangement, 'a', 3)
    await settle(100)
    stations.line.set({ drop: 0 })
    // No entry follows the lost ones; something else the main station numbers does.
    main.wire.send({ kind: 'status', parts: {} })
    await settle()
    expect(ids(remote.arrangement.strokes)).toEqual(['a'])
    expectInStep(main, remote)
  })

  it('asks for nothing while its own line is down, though it has found something missing', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    const asked = stations.said('need').length

    stations.line.set({ drop: 1 })
    paint(main.arrangement, 'a', 3)
    await settle(100)
    stations.line.set({ drop: 0 })
    // The next entry comes, and the line drops while the wire still waits for the ones before it.
    main.arrangement.setAge(2)
    await settle(100)
    stations.line.cut('r1')
    await settle(ASK_AGAIN_MS * 2)
    expect(stations.said('need')).toHaveLength(asked)

    stations.line.restore('r1')
    await settle()
    expect(stations.said('need')).toHaveLength(asked + 1)
    expectInStep(main, remote)
  })

  it('is made up for when an edit of the remote’s is lost on the way: it is sent again', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()

    stations.line.set({ drop: 1 })
    paint(remote.arrangement, 'a', 3)
    await settle(200)
    stations.line.set({ drop: 0 })
    expect(main.arrangement.strokes).toEqual([])
    await settle(2 * ASK_AGAIN_MS)
    expect(ids(main.arrangement.strokes)).toEqual(['a'])
    expect(main.arrangement.undoSteps).toHaveLength(1)
    expectInStep(main, remote)
  })

  it('is taken back, and counted, when an edit of the remote’s is lost and what it numbered next got there: the main station no longer waits for it', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()

    stations.line.set({ drop: 1 })
    remote.arrangement.setAge(2)
    await settle(200)
    stations.line.set({ drop: 0 })
    expect(remote.arrangement.snapshot.age).toBe(2)
    // No edit follows the lost one. Something else the remote numbers for its main station does: a key it let go of.
    remote.wire.send({ kind: 'held', id: 'h1', notes: [], audition: false, rides: [] }, main.station)
    await settle(3 * ASK_AGAIN_MS)

    // The wire gave the edit's number up for the one after it, and drops it however often it is sent again.
    expect(main.arrangement.snapshot.age).not.toBe(2)
    expect(remote.arrangement.snapshot.age).not.toBe(2)
    expect(remote.follower.status).toMatchObject({ pending: 0, refused: 1 })
    expectInStep(main, remote)
    // And it is not asked about for ever.
    const asked = stations.said('need').length
    await settle(3 * ASK_AGAIN_MS)
    expect(stations.said('need')).toHaveLength(asked)

    // The next edit lands as any does.
    paint(remote.arrangement, 'a', 3)
    await settle()
    expect(ids(main.arrangement.strokes)).toEqual(['a'])
    expectInStep(main, remote)
  })
})

describe('what comes to a remote that is not for it', () => {
  it('is left alone when it is from a station it does not follow', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    const other = stations.main('other')
    const otherRemote = stations.remote('r2', other)
    await settle()
    const asked = stations.said('need').length

    paint(other.arrangement, 'theirs', 3)
    await settle(ASK_AGAIN_MS * 3)
    expect(ids(otherRemote.arrangement.strokes)).toEqual(['theirs'])
    expect(remote.arrangement.strokes).toEqual([])
    expect(stations.said('need')).toHaveLength(asked)

    // Nor does it ask its own main station for what that one lost on the way.
    const from = (station: string) =>
      stations.line.relayed.filter(({ message }) => message.from === station && message.body.kind === 'need').length
    const own = from('r1')
    stations.line.set({ drop: 1 })
    other.arrangement.setAge(2)
    await settle(100)
    stations.line.set({ drop: 0 })
    other.arrangement.setAge(4)
    await settle()
    expect(from('r2')).toBeGreaterThan(0)
    expect(from('r1')).toBe(own)
    expectInStep(main, remote)
    expectInStep(other, otherRemote)
  })

  it('is left alone when it is not of the shape this build knows', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    const held = remote.follower.holds()
    const op = { type: 'score.setMeta', patch: { age: { rows: 4 } } }

    main.wire.send({ kind: 'entry', epoch: held.epoch, after: held.seq, op, entryKind: 'apply', label: null, echo: null } as never)
    main.wire.send({ kind: 'entry', epoch: null, seq: held.seq + 1, after: held.seq, op, entryKind: 'apply', label: null, echo: null } as never)
    main.wire.send({ kind: 'snap', epoch: null, seq: 0, piece: { as: 'json', data: '{}' }, status: {} } as never, 'r1')
    main.wire.send({ kind: 'snap', epoch: 'another:1', piece: { as: 'json', data: '{}' }, status: {} } as never, 'r1')
    await settle(ASK_AGAIN_MS * 3)

    expect(remote.follower.status.state).toBe('following')
    expect(remote.follower.holds()).toEqual(held)
    expect(remote.arrangement.snapshot.age).not.toBe(4)
    expect(stations.said('need')).toHaveLength(1)
    main.arrangement.setAge(2)
    await settle()
    expectInStep(main, remote)
  })
})

describe('what comes to a remote that it has already, or is past', () => {
  it('is left alone when it is an entry it has: nothing is asked for', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    main.arrangement.setAge(2)
    main.arrangement.setAge(4)
    await settle()
    const asked = stations.said('need').length

    const [{ n: _n, run: _run, ...entry }] = stations.said('entry')
    main.wire.send(entry)
    await settle(ASK_AGAIN_MS * 3)
    expect(remote.arrangement.snapshot.age).toBe(4)
    expect(stations.said('need')).toHaveLength(asked)
    expectInStep(main, remote)
  })

  it('is left alone when it is the piece whole from before where the remote is now', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    const [{ n: _n, run: _run, to: _to, ...snap }] = stations.said('snap')
    paint(main.arrangement, 'a', 3)
    await settle()

    main.wire.send(snap, 'r1')
    await settle(100)
    expect(ids(remote.arrangement.strokes)).toEqual(['a'])
    expect(remote.follower.holds().seq).toBe(main.publisher.stands().seq)
  })

  it('is not compared when it is where a piece of another epoch stands', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    const { seq } = remote.follower.holds()

    main.wire.send({ kind: 'back', clock: 0, mainClock: 0, epoch: 'before:1', seq, digest: 'another' }, 'r1')
    main.wire.send({ kind: 'back', clock: 0, mainClock: 0, epoch: 'before:1', seq: seq + 5, digest: 'another' }, 'r1')
    await settle(ASK_AGAIN_MS * 3)
    expect(remote.follower.status).toEqual({ state: 'following', pending: 0, refused: 0, mismatches: 0 })
    expect(stations.said('need')).toHaveLength(1)
  })

  it('is asked about once and then let go when it is an entry of an epoch whose piece never comes', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    main.arrangement.setAge(2)
    await settle()
    const asked = stations.said('need').length

    const [{ n: _n, run: _run, ...entry }] = stations.said('entry')
    main.wire.send({ ...entry, epoch: 'before:1' })
    await settle(ASK_AGAIN_MS * 2)
    // It says what it holds, in case the main station has moved on to that piece; it has not.
    expect(stations.said('need').slice(asked)).toEqual([
      { kind: 'need', run: remote.run, epoch: main.publisher.epoch, seq: remote.follower.holds().seq },
    ])
    await settle(ASK_AGAIN_MS * 4)
    expect(stations.said('need')).toHaveLength(asked + 1)
    expectInStep(main, remote)
  })
})

describe('a remote whose piece is not the main station’s', () => {
  /** An entry only the remotes are told of: the main station's own piece does not have it. */
  function forged(main: TestMain, op: Operation): Unnumbered<Entry> {
    const { epoch, seq } = main.publisher.stands()
    return { kind: 'entry', epoch, seq: seq + 1, after: seq, op, entryKind: 'apply', label: null, echo: null }
  }

  it('is caught by the digest on the next answer to a beat, and takes the piece whole', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const remote = stations.remote('r1', main)
    await settle()

    main.wire.send(forged(main, { type: 'score.setMeta', patch: { age: { rows: 4 } } }))
    main.arrangement.setAge(2)
    await settle()
    expect(remote.arrangement.snapshot.age).toBe(4)
    expect(remote.follower.holds().seq).toBe(main.publisher.stands().seq)

    await settle(TEST_BEAT_MS)
    expect(remote.arrangement.snapshot.age).toBe(2)
    expect(remote.follower.status).toMatchObject({ state: 'following', mismatches: 1 })
    expect(stations.said('snap')).toHaveLength(2)
    // The next answer finds the two the same, and nothing more is asked for.
    await settle(TEST_BEAT_MS * 2)
    expect(remote.follower.status).toMatchObject({ state: 'following', mismatches: 1 })
    expect(stations.said('snap')).toHaveLength(2)
    expectInStep(main, remote)

    // A piece that differs again after the two were the same is taken whole again.
    main.wire.send(forged(main, { type: 'score.setMeta', patch: { age: { rows: 4 } } }))
    main.arrangement.setAge(0)
    await settle(TEST_BEAT_MS * 2)
    expect(remote.follower.status).toMatchObject({ state: 'following', mismatches: 2 })
    expect(stations.said('snap')).toHaveLength(3)
    expectInStep(main, remote)
  })

  it('stops comparing and says so when the piece still differs after it was taken whole, and does not ask again', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const remote = stations.remote('r1', main)
    await settle()
    const states: string[] = []
    remote.follower.onChange(() => states.push(remote.follower.status.state))
    /** An answer to a beat whose digest is of some other piece. */
    const wrong = () =>
      main.wire.send({ kind: 'back', clock: 0, mainClock: 0, ...main.publisher.stands(), digest: 'another' }, 'r1')

    wrong()
    await settle()
    expect(remote.follower.status).toMatchObject({ state: 'following', mismatches: 1 })
    expect(stations.said('snap')).toHaveLength(2)

    wrong()
    await settle()
    expect(remote.follower.status).toMatchObject({ state: 'differs', mismatches: 2 })
    expect(states).toContain('differs')
    wrong()
    wrong()
    await settle(ASK_AGAIN_MS * 3)
    expect(remote.follower.status).toMatchObject({ state: 'differs', mismatches: 2 })
    expect(stations.said('snap')).toHaveLength(2)
    expect(stations.said('need')).toHaveLength(2)

    // It goes on following all the same.
    paint(main.arrangement, 'b', 12)
    paint(remote.arrangement, 'c', 20)
    await settle()
    expect(ids(main.arrangement.strokes)).toEqual(['a', 'b', 'c'])
    expectInStep(main, remote)

    // Another piece is another epoch, and is compared again.
    main.arrangement.replace()
    await settle()
    expect(remote.follower.status.state).toBe('following')
  })

  it('takes the piece whole when an entry does not fit the piece it holds, and stops following when that does not help', async () => {
    const main = stations.main()
    paint(main.arrangement, 'a', 3)
    const remote = stations.remote('r1', main)
    await settle()

    main.wire.send(forged(main, { type: 'clip.remove', track: 'brush-7', id: 'nothing' }))
    await settle()
    expect(remote.follower.status.state).toBe('following')
    expect(stations.said('snap')).toHaveLength(2)
    expectInStep(main, remote)

    main.wire.send(forged(main, { type: 'clip.remove', track: 'brush-7', id: 'nothing' }))
    await settle()
    expect(remote.follower.status.state).toBe('stopped')
    // Nothing more is taken in or sent.
    paint(main.arrangement, 'b', 12)
    paint(remote.arrangement, 'c', 20)
    await settle(ASK_AGAIN_MS * 2)
    expect(ids(main.arrangement.strokes)).toEqual(['a', 'b'])
    expect(stations.said('op')).toEqual([])
  })
})

describe('a follower that is let go of', () => {
  it('hands the arrangement back: its edits are its own again and nothing more is sent', async () => {
    const main = stations.main()
    const remote = stations.remote('r1', main)
    await settle()
    remote.close()
    const relayed = stations.line.relayed.length

    remote.arrangement.replace()
    paint(remote.arrangement, 'own', 3)
    paint(main.arrangement, 'a', 3)
    await settle(ASK_AGAIN_MS * 2)
    expect(ids(remote.arrangement.strokes)).toEqual(['own'])
    expect(stations.line.relayed.slice(relayed).map(({ message }) => message.body.kind)).not.toContain('op')
    // Undo is its own too, and is not asked of the main station.
    expect(remote.arrangement.undo()).toBe(true)
    expect(remote.arrangement.strokes).toEqual([])
    expect(ids(main.arrangement.strokes)).toEqual(['a'])
  })
})
