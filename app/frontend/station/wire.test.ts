import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { Line, Relay, Stamped } from './cable'
import { createTestLine } from './testing'
import { MESSAGE_KINDS, ORDERED_KINDS, WIRE_GAP_MS, Wire, pack, unpack, type Arrival, type Gap, type Status } from './wire'

/** A line the test is the server of: it says what arrives, and in which order. */
function bareLine() {
  const listeners = new Set<(message: Stamped) => void>()
  const sent: Relay[] = []
  let at = 1_000
  const line: Line = {
    status: 'on',
    sock: 'sock-own',
    send: (relay) => void sent.push(relay),
    onMessage(listener) {
      listeners.add(listener)
      return () => void listeners.delete(listener)
    },
    onChange: () => () => {},
  }
  /** A message arrives from `from`, stamped a millisecond after the one before unless `when` says otherwise. */
  const arrive = (from: string, body: Record<string, unknown>, when?: number) => {
    at += 1
    for (const listener of [...listeners]) listener({ from, sock: `sock-${from}`, at: when ?? at, body })
  }
  return { line, sent, arrive }
}

function setup(run = 'run-own') {
  const { line, sent, arrive } = bareLine()
  const wire = new Wire({ line, run })
  const heard: Arrival[] = []
  const gaps: Gap[] = []
  wire.onMessage((arrival) => heard.push(arrival))
  wire.onGap((gap) => gaps.push(gap))
  /** What has been delivered, as `station:word`. */
  const words = () => heard.map((arrival) => `${arrival.from}:${(arrival.body as Status).parts.word}`)
  return { wire, sent, arrive, heard, gaps, words }
}

/** An ordered message as another station's wire would have numbered it. */
function status(run: string, n: number, word: string, to?: string): Record<string, unknown> {
  return { kind: 'status', parts: { word }, run, n, ...(to === undefined ? {} : { to }) }
}

beforeEach(() => {
  vi.useFakeTimers()
})

afterEach(() => {
  vi.useRealTimers()
  vi.unstubAllGlobals()
})

describe('the kinds of message', () => {
  it('are these, and these of them are numbered', () => {
    expect([...MESSAGE_KINDS]).toEqual([
      'hello',
      'here',
      'claim',
      'yield',
      'gone',
      'beat',
      'back',
      'snap',
      'entry',
      'need',
      'op',
      'no',
      'call',
      'ack',
      'answer',
      'held',
      'retract',
      'status',
      'look',
    ])
    expect([...ORDERED_KINDS]).toEqual(['snap', 'entry', 'op', 'call', 'held', 'retract', 'status'])
  })
})

describe('Wire, sending', () => {
  it('numbers the ordered kinds from one within its run, and leaves the others as they are', () => {
    const { wire, sent } = setup('run-7')

    const first = wire.send({ kind: 'status', parts: { word: 'a' } })
    wire.send({ kind: 'yield' })
    const second = wire.send({ kind: 'status', parts: { word: 'b' } })

    expect(first).toEqual({ kind: 'status', parts: { word: 'a' }, run: 'run-7', n: 1 })
    expect(second.n).toBe(2)
    expect(sent).toEqual([
      { body: { kind: 'status', parts: { word: 'a' }, run: 'run-7', n: 1 } },
      { body: { kind: 'yield' } },
      { body: { kind: 'status', parts: { word: 'b' }, run: 'run-7', n: 2 } },
    ])
  })

  it('counts what goes to one station apart from what goes to all, since no other station sees it', () => {
    const { wire, sent } = setup('run-7')

    wire.send({ kind: 'status', parts: { word: 'a' } })
    const toB = wire.send({ kind: 'retract', op: 4 }, 'station-b')
    wire.send({ kind: 'retract', op: 5 }, 'station-c')
    wire.send({ kind: 'retract', op: 6 }, 'station-b')
    wire.send({ kind: 'ack', id: 'call-1' }, 'station-b')

    expect(toB).toEqual({ kind: 'retract', op: 4, run: 'run-7', n: 1, to: 'station-b' })
    expect(sent.slice(1)).toEqual([
      { to: 'station-b', body: { kind: 'retract', op: 4, run: 'run-7', n: 1, to: 'station-b' } },
      { to: 'station-c', body: { kind: 'retract', op: 5, run: 'run-7', n: 1, to: 'station-c' } },
      { to: 'station-b', body: { kind: 'retract', op: 6, run: 'run-7', n: 2, to: 'station-b' } },
      { to: 'station-b', body: { kind: 'ack', id: 'call-1' } },
    ])
  })

  it('sends a numbered message again under the number it has', () => {
    const { wire, sent } = setup('run-7')
    const op = wire.send({ kind: 'retract', op: 4 }, 'station-b')
    wire.again(op)
    expect(sent[1]).toEqual(sent[0])
    expect(wire.send({ kind: 'retract', op: 5 }, 'station-b').n).toBe(2)
  })
})

describe('Wire, receiving', () => {
  it('hands on the kinds that are not numbered as they come, with the server’s stamp', () => {
    const { arrive, heard } = setup()
    arrive('station-b', { kind: 'yield' })
    arrive('station-b', { kind: 'gone' })
    arrive('station-b', { kind: 'not a kind this build knows' })
    arrive('station-b', { kind: 'status', parts: {}, run: 'b-1' })
    expect(heard).toEqual([
      { from: 'station-b', sock: 'sock-station-b', at: 1_001, body: { kind: 'yield' } },
      { from: 'station-b', sock: 'sock-station-b', at: 1_002, body: { kind: 'gone' } },
    ])
  })

  it('delivers one sender’s 1, 3, 2 as 1, 2, 3', () => {
    const { arrive, words, gaps } = setup()
    arrive('station-b', status('b-1', 1, 'one'))
    arrive('station-b', status('b-1', 3, 'three'))
    expect(words()).toEqual(['station-b:one'])
    arrive('station-b', status('b-1', 2, 'two'))
    expect(words()).toEqual(['station-b:one', 'station-b:two', 'station-b:three'])

    vi.advanceTimersByTime(WIRE_GAP_MS * 2)
    expect(gaps).toEqual([])
  })

  it('does not hold one sender up for another', () => {
    const { arrive, words } = setup()
    arrive('station-b', status('b-1', 1, 'one'))
    arrive('station-b', status('b-1', 3, 'three'))
    arrive('station-c', status('c-1', 1, 'one'))
    arrive('station-c', status('c-1', 2, 'two'))
    expect(words()).toEqual(['station-b:one', 'station-c:one', 'station-c:two'])
  })

  it('does not hold what a station sends to all up for what it sends to this station alone', () => {
    const { arrive, words } = setup()
    arrive('station-b', status('b-1', 1, 'all one'))
    arrive('station-b', status('b-1', 2, 'mine two', 'station-own'))
    arrive('station-b', status('b-1', 2, 'all two'))
    expect(words()).toEqual(['station-b:all one', 'station-b:all two'])
    arrive('station-b', status('b-1', 1, 'mine one', 'station-own'))
    expect(words().slice(2)).toEqual(['station-b:mine one', 'station-b:mine two'])
  })

  it('delivers a message that came twice once', () => {
    const { arrive, words } = setup()
    arrive('station-b', status('b-1', 1, 'one'))
    arrive('station-b', status('b-1', 1, 'one'))
    arrive('station-b', status('b-1', 3, 'three'))
    arrive('station-b', status('b-1', 3, 'three'))
    arrive('station-b', status('b-1', 2, 'two'))
    arrive('station-b', status('b-1', 2, 'two'))
    expect(words()).toEqual(['station-b:one', 'station-b:two', 'station-b:three'])
  })

  it('reports a gap that does not fill in 400 ms once, with the sender and the missing number, and goes on', () => {
    const { arrive, words, gaps } = setup()
    arrive('station-b', status('b-1', 1, 'one'))
    arrive('station-b', status('b-1', 3, 'three'))
    vi.advanceTimersByTime(WIRE_GAP_MS - 1)
    arrive('station-b', status('b-1', 4, 'four'))
    expect(words()).toEqual(['station-b:one'])
    expect(gaps).toEqual([])

    vi.advanceTimersByTime(1)
    expect(gaps).toEqual([{ station: 'station-b', run: 'b-1', direct: false, n: 2, next: 3 }])
    expect(words()).toEqual(['station-b:one', 'station-b:three', 'station-b:four'])

    // The one given up on is not delivered out of its place when it does come.
    arrive('station-b', status('b-1', 2, 'two'))
    arrive('station-b', status('b-1', 5, 'five'))
    vi.advanceTimersByTime(WIRE_GAP_MS * 2)
    expect(words()).toEqual(['station-b:one', 'station-b:three', 'station-b:four', 'station-b:five'])
    expect(gaps).toHaveLength(1)
  })

  it('waits its 400 ms anew for the next gap', () => {
    const { arrive, words, gaps } = setup()
    arrive('station-b', status('b-1', 1, 'one'))
    arrive('station-b', status('b-1', 3, 'three'))
    arrive('station-b', status('b-1', 5, 'five'))
    vi.advanceTimersByTime(WIRE_GAP_MS - 100)
    arrive('station-b', status('b-1', 2, 'two'))
    expect(words()).toEqual(['station-b:one', 'station-b:two', 'station-b:three'])

    vi.advanceTimersByTime(WIRE_GAP_MS - 1)
    expect(gaps).toEqual([])
    vi.advanceTimersByTime(1)
    expect(gaps).toEqual([{ station: 'station-b', run: 'b-1', direct: false, n: 4, next: 5 }])
    expect(words()).toEqual(['station-b:one', 'station-b:two', 'station-b:three', 'station-b:five'])
  })

  it('delivers a sender that starts again at 1 under a new run from 1, and drops what it held of the earlier run', () => {
    const { arrive, words, gaps } = setup()
    arrive('station-b', status('b-1', 1, 'old one'))
    arrive('station-b', status('b-1', 3, 'old three'))

    arrive('station-b', status('b-2', 1, 'new one'))
    arrive('station-b', status('b-2', 2, 'new two'))
    expect(words()).toEqual(['station-b:old one', 'station-b:new one', 'station-b:new two'])

    // A straggler of the page that is gone, stamped before the new one spoke, is not a third run.
    arrive('station-b', status('b-1', 2, 'old two'), 1_000)
    arrive('station-b', status('b-2', 3, 'new three'))
    vi.advanceTimersByTime(WIRE_GAP_MS * 2)
    expect(words()).toEqual(['station-b:old one', 'station-b:new one', 'station-b:new two', 'station-b:new three'])
    expect(gaps).toEqual([])
  })

  it('takes a hello under a new run as the reload it is, and does not hear the page before it again', () => {
    const { arrive, heard, gaps } = setup()
    arrive('station-b', status('b-1', 1, 'old one'))
    arrive('station-b', status('b-1', 3, 'old three'))
    arrive('station-b', { kind: 'hello', station: 'station-b', run: 'b-2' })
    arrive('station-b', { kind: 'hello', station: 'station-b', run: 'b-1' }, 1_000)
    vi.advanceTimersByTime(WIRE_GAP_MS * 2)
    expect(heard.map((arrival) => [arrival.body.kind, (arrival.body as Status).run])).toEqual([
      ['status', 'b-1'],
      ['hello', 'b-2'],
    ])
    expect(gaps).toEqual([])
  })

  it('takes up a sender it first hears in mid-count where it is, after waiting for the ones just before', () => {
    const { arrive, words, gaps } = setup()
    arrive('station-b', status('b-1', 41, 'forty-one'))
    expect(words()).toEqual([])
    arrive('station-b', status('b-1', 40, 'forty'))
    vi.advanceTimersByTime(WIRE_GAP_MS)
    expect(words()).toEqual(['station-b:forty', 'station-b:forty-one'])
    // It was not on the line for the ones before: nothing is known to be missing.
    expect(gaps).toEqual([])

    arrive('station-b', status('b-1', 43, 'forty-three'))
    vi.advanceTimersByTime(WIRE_GAP_MS)
    expect(gaps).toEqual([{ station: 'station-b', run: 'b-1', direct: false, n: 42, next: 43 }])
  })

  it('says the last number of what a station sent it alone that it is done with, handed on or given up on', () => {
    const { wire, arrive } = setup()
    expect(wire.passed('station-b', 'b-1')).toBe(0)
    arrive('station-b', status('b-1', 1, 'one', 'station-own'))
    // What it sent to all is counted apart, and says nothing of this.
    arrive('station-b', status('b-1', 1, 'all one'))
    arrive('station-b', status('b-1', 2, 'all two'))
    expect(wire.passed('station-b', 'b-1')).toBe(1)

    // Three is held for two, which is still waited for.
    arrive('station-b', status('b-1', 3, 'three', 'station-own'))
    expect(wire.passed('station-b', 'b-1')).toBe(1)
    vi.advanceTimersByTime(WIRE_GAP_MS)
    // Given up on: two sent again from here on is dropped, and whoever is asked knows.
    expect(wire.passed('station-b', 'b-1')).toBe(3)
    expect(wire.passed('station-b', 'another-run')).toBe(0)
    expect(wire.passed('station-c', 'c-1')).toBe(0)
  })

  it('hears of a station with another compatibility number only what it says of itself', () => {
    const { line, arrive } = bareLine()
    const apart = new Set<string>()
    const wire = new Wire({ line, run: 'run-own', apart: (station) => apart.has(station) })
    const heard: string[] = []
    wire.onMessage((arrival) => heard.push(`${arrival.from}:${arrival.body.kind}`))

    arrive('station-b', { kind: 'beat', clock: 1, epoch: null, seq: 0 })
    apart.add('station-b')
    arrive('station-b', { kind: 'hello', station: 'station-b', run: 'b-1' })
    arrive('station-b', { kind: 'here', station: 'station-b', run: 'b-1' })
    arrive('station-b', { kind: 'claim', run: 'b-1', rev: 2, claimedAt: null })
    arrive('station-b', { kind: 'yield', run: 'b-1', rev: 3 })
    arrive('station-b', { kind: 'beat', clock: 2, epoch: null, seq: 0 })
    arrive('station-b', { kind: 'back', clock: 2, mainClock: 3, epoch: 'e', seq: 0, digest: '' })
    arrive('station-b', { kind: 'need', run: 'b-1', epoch: null, seq: 0 })
    arrive('station-b', { kind: 'look', epoch: 'e', sampleId: 7 })
    arrive('station-b', status('b-1', 1, 'one'))
    arrive('station-b', status('b-1', 1, 'mine one', 'station-own'))
    arrive('station-c', status('c-1', 1, 'one'))
    arrive('station-b', { kind: 'gone' })
    vi.advanceTimersByTime(WIRE_GAP_MS * 2)
    expect(heard).toEqual([
      'station-b:beat',
      'station-b:hello',
      'station-b:here',
      'station-b:claim',
      'station-b:yield',
      'station-c:status',
      'station-b:gone',
    ])
    // Nothing of it was numbered: it pairs again from one when it carries this station's number.
    expect(wire.passed('station-b', 'b-1')).toBe(0)
    apart.delete('station-b')
    arrive('station-b', status('b-1', 1, 'mine one', 'station-own'))
    expect(heard.at(-1)).toBe('station-b:status')
  })

  it('hears nothing more once it is closed', () => {
    const { wire, arrive, heard, gaps } = setup()
    arrive('station-b', status('b-1', 1, 'one'))
    arrive('station-b', status('b-1', 3, 'three'))
    wire.close()
    arrive('station-b', status('b-1', 2, 'two'))
    vi.advanceTimersByTime(WIRE_GAP_MS * 2)
    expect(heard).toHaveLength(1)
    expect(gaps).toEqual([])
  })
})

describe('pack and unpack', () => {
  const piece = { tracks: Array.from({ length: 200 }, (_, index) => ({ id: `track-${index}`, name: 'Pad', notes: [] })) }

  it('make a value small for the line and bring it back', async () => {
    vi.useRealTimers()
    const packed = await pack(piece)
    expect(packed.as).toBe('gzip')
    expect(packed.data.length).toBeLessThan(JSON.stringify(piece).length / 4)
    expect(await unpack(packed)).toEqual(piece)
  })

  it('send it as it is where the browser cannot compress', async () => {
    vi.useRealTimers()
    vi.stubGlobal('CompressionStream', undefined)
    const packed = await pack(piece)
    expect(packed).toEqual({ as: 'json', data: JSON.stringify(piece) })
    expect(await unpack(packed)).toEqual(piece)
  })
})

describe('the line in memory', () => {
  /** Three stations on one account, each with what its wire delivered. */
  function three(options: Parameters<typeof createTestLine>[0] = {}) {
    let clock = 5_000
    const line = createTestLine({ now: () => clock, ...options })
    const stations = ['station-a', 'station-b', 'station-c'].map((station) => {
      const wire = line.wire(station, `run-${station}`)
      const heard: Arrival[] = []
      const gaps: Gap[] = []
      wire.onMessage((arrival) => heard.push(arrival))
      wire.onGap((gap) => gaps.push(gap))
      return { station, wire, heard, gaps }
    })
    return { line, stations, tick: (ms: number) => void (clock += ms) }
  }

  it('gives what is sent to all to every station, the sender too, stamped as the server stamps it', () => {
    const { line, stations, tick } = three()
    const [a, b, c] = stations
    a.wire.send({ kind: 'yield' })
    expect(b.heard).toEqual([])
    line.flush()
    const stamp = { from: 'station-a', sock: a.wire.line.sock, at: 5_000, body: { kind: 'yield' } }
    expect(a.wire.line.sock).toEqual(expect.any(String))
    expect([a.heard, b.heard, c.heard]).toEqual([[stamp], [stamp], [stamp]])

    tick(250)
    b.wire.send({ kind: 'ack', id: 'call-1' }, 'station-c')
    line.flush()
    expect(c.heard[1]).toEqual({ from: 'station-b', sock: b.wire.line.sock, at: 5_250, body: { kind: 'ack', id: 'call-1' } })
    expect([a.heard.length, b.heard.length, c.heard.length]).toEqual([1, 1, 2])
    expect(line.relayed.map((relayed) => relayed.to)).toEqual([undefined, 'station-c'])
  })

  it('delivers on timers when nothing flushes it, later by the delay it is told', () => {
    const { line, stations } = three()
    const [a, b] = stations
    a.wire.send({ kind: 'yield' })
    vi.advanceTimersByTime(0)
    expect(b.heard).toHaveLength(1)

    line.set({ delayMs: 80 })
    a.wire.send({ kind: 'yield' })
    vi.advanceTimersByTime(79)
    expect(b.heard).toHaveLength(1)
    vi.advanceTimersByTime(1)
    expect(b.heard).toHaveLength(2)
  })

  it('hands each station its own copy, as text off a socket would be', () => {
    const { line, stations } = three()
    const [a, b, c] = stations
    const parts = { word: 'one', nothing: undefined }
    a.wire.send({ kind: 'status', parts })
    line.flush()
    const [atB, atC] = [b.heard[0].body as Status, c.heard[0].body as Status]
    expect(atB.parts).toEqual({ word: 'one' })
    expect('nothing' in atB.parts).toBe(false)
    expect(atB.parts).not.toBe(parts)
    expect(atB.parts).not.toBe(atC.parts)
  })

  it('runs three stations with reordering on, and each hears every other in order', () => {
    const { line, stations } = three({ seed: 7 })
    line.set({ delayMs: 20, reorder: 0.5 })
    // A fourth station with no wire, to see the order things arrive in.
    const arrived: unknown[] = []
    line.join('station-d').onMessage((message) => {
      if (message.from === 'station-a') arrived.push(message.body.n)
    })
    for (let count = 1; count <= 40; count += 1) {
      for (const { wire, station } of stations) wire.send({ kind: 'status', parts: { word: `${station} ${count}` } })
      vi.advanceTimersByTime(10)
    }
    vi.advanceTimersByTime(2_000)

    const inOrder = Array.from({ length: 40 }, (_, index) => index + 1)
    expect(arrived).toHaveLength(40)
    expect(arrived).not.toEqual(inOrder)
    for (const { heard, gaps } of stations) {
      expect(gaps).toEqual([])
      for (const sender of stations) {
        const numbers = heard.filter((arrival) => arrival.from === sender.station).map((arrival) => (arrival.body as Status).n)
        expect(numbers).toEqual(inOrder)
      }
    }
  })

  it('reorders and drops the same way for the same seed', () => {
    const order = (seed: number) => {
      const line = createTestLine({ seed })
      line.set({ reorder: 0.5, drop: 0.2 })
      const a = line.join('station-a')
      const b = line.join('station-b')
      const arrived: unknown[] = []
      b.onMessage((message) => arrived.push(message.body.word))
      for (let word = 0; word < 30; word += 1) a.send({ body: { kind: 'yield', word } })
      vi.advanceTimersByTime(1_000)
      return arrived
    }
    const first = order(3)
    expect(order(3)).toEqual(first)
    expect(order(4)).not.toEqual(first)
    expect(first.length).toBeLessThan(30)
    expect(first.length).toBeGreaterThan(10)
    expect([...first].sort((a, b) => Number(a) - Number(b))).not.toEqual(first)
  })

  it('reports a message the line dropped as a gap', () => {
    const { line, stations } = three()
    const [a, b] = stations
    a.wire.send({ kind: 'status', parts: { word: 'one' } })
    line.set({ drop: 1 })
    a.wire.send({ kind: 'status', parts: { word: 'two' } })
    line.set({ drop: 0 })
    a.wire.send({ kind: 'status', parts: { word: 'three' } })
    line.flush()
    vi.advanceTimersByTime(WIRE_GAP_MS)
    expect(b.gaps).toEqual([{ station: 'station-a', run: 'run-station-a', direct: false, n: 2, next: 3 }])
    expect(b.heard).toHaveLength(2)
  })

  it('cuts one station’s line and restores it: nothing is replayed, and what it sent meanwhile goes once it is back', () => {
    const { line, stations } = three()
    const [a, b] = stations
    const end = b.wire.line
    const statuses: string[] = []
    end.onChange(() => statuses.push(end.status))
    const before = end.sock
    a.wire.send({ kind: 'status', parts: { word: 'before' } })
    line.flush()

    a.wire.send({ kind: 'status', parts: { word: 'in flight' } })
    line.cut('station-b')
    expect(end.status).toBe('connecting')
    expect(end.sock).toBeNull()
    a.wire.send({ kind: 'status', parts: { word: 'missed' } })
    b.wire.send({ kind: 'yield' })
    line.flush()
    expect(b.heard).toHaveLength(1)
    expect(a.heard.map((arrival) => arrival.body.kind)).toEqual(['status', 'status', 'status'])

    line.restore('station-b')
    expect(end.status).toBe('on')
    expect(end.sock).not.toBe(before)
    expect(statuses).toEqual(['connecting', 'on'])
    a.wire.send({ kind: 'status', parts: { word: 'after' } })
    line.flush()
    expect(a.heard.map((arrival) => arrival.body.kind)).toEqual(['status', 'status', 'status', 'yield', 'status'])
    expect(a.heard[3]).toMatchObject({ from: 'station-b', sock: end.sock })
    // Its wire knows where the sender was: the two it did not hear are a gap.
    vi.advanceTimersByTime(WIRE_GAP_MS)
    expect(b.gaps).toEqual([{ station: 'station-a', run: 'run-station-a', direct: false, n: 2, next: 4 }])
    expect(b.heard.map((arrival) => arrival.body.kind)).toEqual(['status', 'yield', 'status'])
  })

  it('says a station’s socket is gone, as the server does', () => {
    const { line, stations } = three()
    const [a, b] = stations
    const sock = b.wire.line.sock
    line.cut('station-b')
    line.gone('station-b')
    line.flush()
    expect(a.heard).toEqual([{ from: 'station-b', sock, at: 5_000, body: { kind: 'gone' } }])
    expect(b.heard).toEqual([])
  })

  it('carries a 300 KB payload whole, as one message', async () => {
    vi.useRealTimers()
    const { line, stations } = three()
    const [a, b] = stations
    // Noise does not compress: what goes on the line is no smaller than what went in.
    let seed = 1
    const noise = Array.from({ length: 300 * 1024 }, () => {
      seed ^= seed << 13
      seed ^= seed >>> 17
      seed ^= seed << 5
      return String.fromCharCode(33 + ((seed >>> 0) % 90))
    }).join('')
    const piece = { noise }

    a.wire.send({ kind: 'snap', epoch: 'run-station-a:1', seq: 12, piece: await pack(piece), status: {} }, 'station-b')
    line.flush()

    expect(line.relayed).toHaveLength(1)
    expect(JSON.stringify(line.relayed[0].message.body).length).toBeGreaterThan(200 * 1024)
    expect(b.heard).toHaveLength(1)
    const snap = b.heard[0].body
    if (snap.kind !== 'snap') throw new Error('not a snapshot')
    expect(snap).toMatchObject({ epoch: 'run-station-a:1', seq: 12, n: 1, to: 'station-b' })
    expect(await unpack(snap.piece)).toEqual(piece)
  })
})
