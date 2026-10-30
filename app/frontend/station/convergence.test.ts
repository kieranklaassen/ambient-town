// A main station and two remotes, each with a real arrangement, doing a great
// many things at once over a line that is late and lets messages overtake
// each other: they must end holding the same piece, to the byte. And the same
// after every socket has dropped at once in the middle of it, as happens each
// time the server is put down.
//
// What each station does is drawn from a seed, and so is what the line does,
// so a seed that fails fails the same way again.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { seededRandom } from '@kieranklaassen/live-mix'

import { masterLimiterOf } from '@/audio/arrangement-score'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import type { Arrangement } from '@/pages/live/arrangement'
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

const SEEDS = [1, 2, 3, 4]

/** As the follower has it: how long it waits before it asks its main station again. */
const ASK_AGAIN_MS = 2000

/** The sounds painted: three lanes, each with its track, its level lane and its length. */
const SOUNDS = [
  { sampleId: 7, name: 'Rain', url: '/rain.wav' },
  { sampleId: 8, name: 'Wind', url: '/wind.wav' },
  { sampleId: 9, name: 'Bell', url: '/bell.wav' },
]

const ids = (items: readonly { id: string }[]) => items.map((item) => item.id)

/** One station's hands: its arrangement, and the stroke it is dragging, with the moves the drag has left. */
interface Hands {
  name: string
  arrangement: Arrangement
  drag: { id: string; left: number } | null
  painted: number
}

function hands(name: string, arrangement: Arrangement): Hands {
  return { name, arrangement, drag: null, painted: 0 }
}

const pick = <T>(random: () => number, items: readonly T[]): T => items[Math.floor(random() * items.length)]

/** A place on the timeline, on the half second. */
const place = (random: () => number) => Math.floor(random() * 120) / 2

function move(arrangement: Arrangement, id: string, startSec: number, label = 'Move') {
  arrangement.commit(
    arrangement.strokes.map((item) => (item.id === id ? { ...item, startSec } : item)),
    label,
  )
}

/** One thing a person might do next at a station, drawn from `random`. */
function act(who: Hands, random: () => number): void {
  const { arrangement } = who
  if (who.drag) {
    // The pointer is down on a stroke: it moves, until it is let go or the stroke is gone from under it.
    const held = arrangement.strokes.some((item) => item.id === who.drag!.id)
    if (held && who.drag.left > 0) {
      who.drag.left -= 1
      move(arrangement, who.drag.id, place(random), 'Drag')
      return
    }
    arrangement.endGesture()
    who.drag = null
    return
  }
  const strokes = arrangement.strokes
  const roll = random()
  if (roll < 0.3 || strokes.length === 0) {
    who.painted += 1
    const stroke = testStroke(`${who.name}-${who.painted}`, place(random), {
      ...pick(random, SOUNDS),
      row: Math.floor(random() * (ROOM_ROWS - 2)),
      durationSec: 1 + Math.floor(random() * 6),
    })
    arrangement.commit([...strokes, stroke], 'Paint')
  } else if (roll < 0.48) {
    move(arrangement, pick(random, strokes).id, place(random))
  } else if (roll < 0.56) {
    const gone = pick(random, strokes).id
    arrangement.commit(
      strokes.filter((item) => item.id !== gone),
      'Erase',
    )
  } else if (roll < 0.66) {
    arrangement.beginGesture()
    who.drag = { id: pick(random, strokes).id, left: 2 + Math.floor(random() * 8) }
  } else if (roll < 0.74) {
    arrangement.setAge(pick(random, [0, 2, 4]))
  } else if (roll < 0.84) {
    const count = Math.floor(random() * 3)
    arrangement.setMarkers(
      Array.from({ length: count }, (_, index) => ({ id: `m${index}`, sec: place(random), name: '' })),
      'Move marker',
    )
  } else if (roll < 0.93) {
    arrangement.undo()
  } else {
    arrangement.redo()
  }
}

/** Every station holds the main station's piece to the byte, with nothing on its way and nothing found to differ. */
function expectSame(stations: TestStations, main: TestMain, remotes: TestRemote[]) {
  const piece = pieceText(main.arrangement)
  for (const remote of remotes) {
    expect(pieceText(remote.arrangement)).toBe(piece)
    expect(remote.follower.status).toMatchObject({ state: 'following', pending: 0, mismatches: 0 })
    expect(remote.follower.holds()).toEqual({ epoch: main.publisher.epoch, seq: main.publisher.stands().seq })
  }
  // Each came by the entries alone: the piece went out whole once to each remote, when it attached.
  expect(stations.said('snap')).toHaveLength(remotes.length)
}

/**
 * The edits of one remote as the main station answered them: the number each
 * was sent under, in the order the main station applied them. An entry sent
 * again to a remote that asked is the same entry.
 */
function answered(stations: TestStations, station: string): number[] {
  const bySeq = new Map<number, number>()
  for (const entry of stations.said('entry')) {
    if (entry.echo?.station === station) bySeq.set(entry.seq, entry.echo.n)
  }
  return [...bySeq.entries()].sort(([a], [b]) => a - b).map(([, n]) => n)
}

/** The numbers of the edits one remote sent, each once however often it went. */
function sent(stations: TestStations, station: string): number[] {
  const numbers = new Set<number>()
  for (const { message } of stations.line.relayed) {
    if (message.from === station && message.body.kind === 'op') numbers.add(message.body.n as number)
  }
  return [...numbers].sort((a, b) => a - b)
}

beforeEach(() => {
  vi.useFakeTimers()
  // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
  vi.stubGlobal('CompressionStream', undefined)
})

afterEach(() => {
  vi.useRealTimers()
  vi.unstubAllGlobals()
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe.each(SEEDS)('a main station and two remotes, seed %i', (seed) => {
  it('end on the same piece after a thousand things done at once over a line that is late and out of order', async () => {
    const random = seededRandom(seed, 'hands')
    const stations = createTestStations({ seed })
    const main = stations.main()
    const one = stations.remote('r1', main)
    const two = stations.remote('r2', main)
    await vi.advanceTimersByTimeAsync(600)
    stations.line.set({ delayMs: 20, reorder: 0.3 })

    const all = [hands('main', main.arrangement), hands('r1', one.arrangement), hands('r2', two.arrangement)]
    for (let turn = 0; turn < 1000; turn += 1) {
      act(pick(random, all), random)
      // The loop comes round where the piece plays, and the strokes left alone grow older.
      if (turn % 40 === 39) main.arrangement.age()
      // A plug-in there has something new to keep: an entry of the log that no remote is sent.
      if (turn % 25 === 24) {
        main.arrangement.document.apply(
          { type: 'device.setState', device: 'ambient-limiter-1', state: `state-${turn}` },
          { history: false },
        )
      }
      await vi.advanceTimersByTimeAsync(Math.floor(random() * 40))
    }
    for (const who of all) if (who.drag) who.arrangement.endGesture()
    await vi.advanceTimersByTimeAsync(TEST_BEAT_MS * 3)

    expectSame(stations, main, [one, two])
    // Nothing went missing on this line, so nothing was asked for but the piece, once each.
    expect(stations.said('need')).toHaveLength(2)
    // Something was made of it all, and the answers to the beats compared the pieces on the way.
    expect(main.arrangement.document.log.lastSeq).toBeGreaterThan(500)
    expect(masterLimiterOf(main.arrangement.score)?.state).toBe('state-999')
    expect(stations.said('back').length).toBeGreaterThan(8)
    // No edit was applied twice: each number a remote sent was answered by at most one entry, in the order sent.
    for (const station of ['r1', 'r2']) {
      const numbers = answered(stations, station)
      expect(numbers).toEqual([...new Set(numbers)].sort((a, b) => a - b))
    }
  })

  /**
   * One remote drags a stroke, the other paints, strokes are painted where
   * the piece plays too, and in the middle of it the server is put down:
   * every socket closes in the same millisecond with edits on their way, and
   * each station is back by itself in an order the seed picks.
   */
  async function throughACut(faults: { delayMs: number; reorder: number }) {
    const random = seededRandom(seed, 'cut')
    const stations = createTestStations({ seed })
    const main = stations.main()
    main.arrangement.commit([testStroke('a', 3), testStroke('b', 12)], 'Paint')
    const one = stations.remote('r1', main)
    const two = stations.remote('r2', main)
    await vi.advanceTimersByTimeAsync(600)
    stations.line.set(faults)

    const painted = ['a', 'b']
    let turns = 0
    let at = 3
    const turn = async () => {
      turns += 1
      at = 3 + turns / 4
      move(one.arrangement, 'a', at, 'Drag')
      if (turns % 4 === 0) {
        painted.push(`two-${turns}`)
        two.arrangement.commit([...two.arrangement.strokes, testStroke(`two-${turns}`, 30 + turns)], 'Paint')
      }
      if (turns % 6 === 0) {
        painted.push(`main-${turns}`)
        main.arrangement.commit([...main.arrangement.strokes, testStroke(`main-${turns}`, 70 + turns)], 'Paint')
      }
      await vi.advanceTimersByTimeAsync(20)
    }
    one.arrangement.beginGesture()
    for (let count = 0; count < 12; count += 1) await turn()

    const before = ['main', 'r1', 'r2'].map((station, index) => [station, [main, one, two][index].wire.line.sock] as const)
    for (const [station] of before) stations.line.cut(station)
    for (let count = 0; count < 12; count += 1) await turn()

    const order = before.map(([station]) => station).sort(() => random() - 0.5)
    for (const station of order) {
      stations.line.restore(station)
      for (let count = 0; count < 1 + Math.floor(random() * 4); count += 1) await turn()
    }
    // The server's word that the sockets from before are gone comes when it comes.
    for (const [station, sock] of before) stations.line.gone(station, sock!)
    for (let count = 0; count < 12; count += 1) await turn()
    one.arrangement.endGesture()
    await vi.advanceTimersByTimeAsync(ASK_AGAIN_MS * 3 + TEST_BEAT_MS * 2)
    return { stations, main, one, two, painted, at }
  }

  it('end on the same piece after every socket dropped at the same moment in the middle of it, with no edit lost or applied twice', async () => {
    // Late, and in order: what was on its way when the sockets closed is the last of what each station sent.
    const { stations, main, one, two, painted, at } = await throughACut({ delayMs: 20, reorder: 0 })

    expectSame(stations, main, [one, two])
    // Nothing was lost: every stroke painted anywhere is there, once, and the drag ended where the pointer did.
    expect(ids(main.arrangement.strokes).sort()).toEqual([...painted].sort())
    expect(main.arrangement.strokes.find((item) => item.id === 'a')?.startSec).toBe(at)
    for (const remote of [one, two]) expect(remote.follower.status.refused).toBe(0)
    // Nothing was applied twice, or out of its order: every edit a remote sent was answered by one entry.
    for (const station of ['r1', 'r2']) expect(answered(stations, station)).toEqual(sent(stations, station))
  })

  it('end on the same piece after every socket dropped while messages were overtaking each other, each edit applied once or dropped and counted', async () => {
    // An edit the line held back can be lost with the socket while one sent after it had arrived:
    // the main station does not go back for it, and the remote drops it and says so.
    const { stations, main, one, two, painted, at } = await throughACut({ delayMs: 20, reorder: 0.3 })

    expectSame(stations, main, [one, two])
    expect(main.arrangement.strokes.find((item) => item.id === 'a')?.startSec).toBe(at)
    for (const remote of [one, two]) {
      const numbers = answered(stations, remote.station)
      expect(numbers).toEqual([...new Set(numbers)].sort((a, b) => a - b))
      expect(numbers.length + remote.follower.status.refused).toBe(sent(stations, remote.station).length)
    }
    // No stroke is there twice, and the only ones missing are the remote's that were dropped.
    const there = ids(main.arrangement.strokes)
    expect(new Set(there).size).toBe(there.length)
    const missing = painted.filter((id) => !there.includes(id))
    expect(missing.every((id) => id.startsWith('two-'))).toBe(true)
    expect(missing.length).toBeLessThanOrEqual(two.follower.status.refused)
  })
})

describe('a drag on a remote while every socket drops', () => {
  it('is one step of the main station’s history, applied in order, and one undo takes all of it back', async () => {
    const stations = createTestStations()
    const main = stations.main()
    main.arrangement.commit([testStroke('a', 3)], 'Paint')
    const remote = stations.remote('r1', main)
    await vi.advanceTimersByTimeAsync(600)
    stations.line.set({ delayMs: 20 })
    const steps = main.arrangement.undoSteps.length

    let at = 3
    const drag = async (moves: number) => {
      for (let count = 0; count < moves; count += 1) {
        at += 0.25
        move(remote.arrangement, 'a', at, 'Drag')
        await vi.advanceTimersByTimeAsync(20)
      }
    }
    remote.arrangement.beginGesture()
    await drag(10)
    stations.line.cut('main')
    stations.line.cut('r1')
    await drag(12)
    // The remote is back before the main station is.
    stations.line.restore('r1')
    await drag(5)
    stations.line.restore('main')
    await drag(10)
    remote.arrangement.endGesture()
    await vi.advanceTimersByTimeAsync(ASK_AGAIN_MS * 3)

    expectSame(stations, main, [remote])
    expect(main.arrangement.strokes[0].startSec).toBe(at)
    expect(remote.follower.status.refused).toBe(0)
    expect(answered(stations, 'r1')).toEqual(sent(stations, 'r1'))
    expect(main.arrangement.undoSteps).toHaveLength(steps + 1)
    main.arrangement.undo()
    expect(main.arrangement.strokes[0].startSec).toBe(3)
  })
})
