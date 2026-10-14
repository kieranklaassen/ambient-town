// The main station's side on the line the tests keep in memory, with a real
// arrangement behind the publisher. The remotes here are bare wires: what a
// follower would send is sent by hand, and what the publisher says is read as
// it arrives.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { apply as applyOperation, parseScore, serializeScore, type Operation, type Score } from '@kieranklaassen/live-mix'

import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { Arrangement, type StationEdit } from '@/pages/live/arrangement'
import { pieceDigest } from './digest'
import { TEST_BEAT_MS, createTestStations, pieceText, testStroke, type TestMain, type TestStations } from './piece-testing'
import { unpack, type Arrival, type Message, type Op, type Sent, type Unnumbered } from './wire'

/** As the publisher has them: a remote this many entries behind is sent the piece whole, and one not heard this long is taken as gone. */
const CATCH_UP_LIMIT = 500
const REMOTE_QUIET_MS = 30_000

/** A remote that is only a wire: it sends what the test says and keeps what it hears from others. */
function bareRemote(stations: TestStations, station: string, run = `${station}-run`) {
  const wire = stations.line.wire(station, run)
  const heard: Arrival[] = []
  wire.onMessage((arrival) => {
    if (arrival.from !== station) heard.push(arrival)
  })
  const of = <K extends Message['kind']>(kind: K) =>
    heard.flatMap(({ body }) => (body.kind === kind ? [body as Extract<Message, { kind: K }>] : []))
  /** The edits it was told were not applied, without the word that ends each answer to a `need`. */
  const refusals = () => of('no').filter((no) => no.why !== 'settled')
  return { station, run, wire, heard, of, refusals }
}

type BareRemote = ReturnType<typeof bareRemote>

/** Lets the line deliver and what is being packed finish. */
const settle = (ms = 600) => vi.advanceTimersByTimeAsync(ms)

/** The piece a snapshot carries, opened. */
async function pieceOf(snap: Extract<Message, { kind: 'snap' }>): Promise<Score> {
  return parseScore((await unpack(snap.piece)) as object)
}

/** Asks for the piece whole and gives back the snapshot that answers. */
async function attach(remote: BareRemote, main: TestMain) {
  const before = remote.of('snap').length
  remote.wire.send({ kind: 'need', run: remote.run, epoch: null, seq: 0 }, main.station)
  await settle()
  const snaps = remote.of('snap')
  expect(snaps).toHaveLength(before + 1)
  return snaps[snaps.length - 1]
}

/**
 * The edits a remote's arrangement hands over for what `edit` does to it,
 * made on the piece `main` holds now: what a follower would send.
 */
function editsOn(main: TestMain, edit: (remote: Arrangement) => void): StationEdit[] {
  const sent: StationEdit[] = []
  const remote = new Arrangement()
  remote.follow({ canUndo: false, canRedo: false, undo() {}, redo() {}, edited: (made) => void sent.push(made) })
  remote.adopt(parseScore(serializeScore(main.arrangement.score)))
  edit(remote)
  return sent
}

/** Sends one edit as an `op`, made on the piece at `base`. */
function sendOp(
  remote: BareRemote,
  main: TestMain,
  edit: StationEdit,
  base: number,
  more: Partial<Unnumbered<Op>> = {},
): Sent<Unnumbered<Op>> {
  return remote.wire.send(
    {
      kind: 'op',
      epoch: main.publisher.epoch,
      base,
      op: edit.op,
      history: edit.history,
      gesture: edit.gesture === null ? null : `${remote.run}:${edit.gesture}`,
      label: edit.label,
      beats: edit.beats,
      by: edit.by,
      ...more,
    },
    main.station,
  )
}

const ids = (items: readonly { id: string }[]) => items.map((item) => item.id)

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

describe('a main station nobody follows', () => {
  it('puts nothing on the line', async () => {
    const main = stations.main()
    main.arrangement.commit([testStroke('a', 3)], 'Paint')
    main.arrangement.undo()
    main.arrangement.replace()
    await settle()
    expect(stations.line.relayed).toEqual([])
    // Where the piece stands can still be asked.
    expect(main.publisher.stands()).toEqual({
      epoch: main.publisher.epoch,
      seq: main.arrangement.document.log.lastSeq,
      digest: pieceDigest(main.arrangement.score),
    })
  })
})

describe('a remote that asks for the piece', () => {
  it('is sent it whole, as the main station holds it but for what its plug-ins hold', async () => {
    const main = stations.main()
    main.arrangement.commit([testStroke('a', 3), testStroke('b', 12)], 'Paint')
    main.arrangement.document.apply({ type: 'device.setState', device: 'ambient-limiter-1', state: 'AAAA' }, { history: false })
    const remote = bareRemote(stations, 'r1')

    const snap = await attach(remote, main)
    expect(snap.to).toBe('r1')
    expect(snap.epoch).toBe(main.publisher.epoch)
    expect(snap.seq).toBe(main.publisher.stands().seq)
    expect(snap.status).toEqual({})
    const piece = await pieceOf(snap)
    expect(serializeScore(piece)).toBe(pieceText(main.arrangement))
    expect(piece.master.inserts[0].state).toBeUndefined()
    expect(pieceDigest(piece)).toBe(main.publisher.stands().digest)
  })

  it('is sent it made small where the browser can', async () => {
    vi.unstubAllGlobals()
    const main = stations.main()
    main.arrangement.commit([testStroke('a', 3)], 'Paint')
    const remote = bareRemote(stations, 'r1')
    remote.wire.send({ kind: 'need', run: remote.run, epoch: null, seq: 0 }, main.station)
    await vi.waitFor(() => expect(remote.of('snap')).toHaveLength(1))
    const [snap] = remote.of('snap')
    expect(snap.piece.as).toBe('gzip')
    expect(serializeScore(await pieceOf(snap))).toBe(pieceText(main.arrangement))
  })

  it('is sent the status with it, every part', async () => {
    const wire = stations.line.wire('main', 'main-run')
    const arrangement = new Arrangement()
    const { Publisher } = await import('./publisher')
    const publisher = new Publisher({ wire, arrangement, station: 'main', run: 'main-run', status: () => ({ transport: { playing: true } }) })
    const remote = bareRemote(stations, 'r1')
    remote.wire.send({ kind: 'need', run: remote.run, epoch: null, seq: 0 }, 'main')
    await settle()
    expect(remote.of('snap')[0].status).toEqual({ transport: { playing: true } })
    publisher.close()
  })
})

describe('what is done to the piece where it plays', () => {
  it('goes out to all as one entry each, in order, each saying what it follows', async () => {
    const main = stations.main()
    main.arrangement.commit([testStroke('a', 3)], 'Paint')
    const remote = bareRemote(stations, 'r1')
    const snap = await attach(remote, main)

    main.arrangement.commit([...main.arrangement.strokes, testStroke('b', 12)], 'Paint')
    main.arrangement.setAge(2)
    main.arrangement.undo()
    main.arrangement.redo()
    main.arrangement.age(2)
    await settle()

    const entries = remote.of('entry')
    expect(entries.length).toBeGreaterThanOrEqual(5)
    expect(entries.every((entry) => entry.to === undefined && entry.epoch === snap.epoch && entry.echo === null)).toBe(true)
    // Each follows the one before, from the snapshot on.
    expect(entries.map((entry) => entry.after)).toEqual([snap.seq, ...entries.slice(0, -1).map((entry) => entry.seq)])
    expect(entries[entries.length - 1].seq).toBe(main.arrangement.document.log.lastSeq)
    const kinds = entries.map((entry) => entry.entryKind)
    expect(kinds).toContain('undo')
    expect(kinds).toContain('redo')
    expect(entries.map((entry) => entry.label)).toEqual(expect.arrayContaining(['Paint', 'Change age', 'Age']))

    // Applied in that order to the piece as it was sent, they give the piece that plays.
    let piece = await pieceOf(snap)
    for (const entry of entries) piece = applyOperation(piece, entry.op as Operation)
    expect(serializeScore(piece)).toBe(pieceText(main.arrangement))
  })

  it('stays there when it is what a plug-in holds, and changes neither the digest nor the sequence', async () => {
    const main = stations.main()
    const remote = bareRemote(stations, 'r1')
    await attach(remote, main)
    main.arrangement.commit([testStroke('a', 3)], 'Paint')
    await settle()
    const stood = main.publisher.stands()
    const heard = remote.heard.length

    main.arrangement.document.apply({ type: 'device.setState', device: 'ambient-limiter-1', state: 'AAAA' }, { history: false })
    await settle()
    expect(remote.heard).toHaveLength(heard)
    expect(main.publisher.stands()).toEqual(stood)

    // The next change says it follows the last one that was published.
    main.arrangement.setAge(2)
    await settle()
    const entries = remote.of('entry')
    const last = entries[entries.length - 1]
    expect(last.after).toBe(stood.seq)
    expect(last.seq).toBe(stood.seq + 2)
    expect(main.publisher.stands().seq).toBe(last.seq)
  })

  it('goes out without what a plug-in holds where it declares a device, as a chain made again on another strip does', async () => {
    const main = stations.main()
    const remote = bareRemote(stations, 'r1')
    await attach(remote, main)
    const held = 'A'.repeat(4096)
    main.arrangement.document.apply(
      {
        type: 'device.add',
        owner: 'master',
        device: { id: 'hosted-1', deviceId: 'hosted', params: { gain: 0 }, bypass: false, state: held },
      },
      { history: false },
    )
    await settle()
    const entries = remote.of('entry')
    const last = entries[entries.length - 1]
    expect(last.op).toEqual({
      type: 'device.add',
      owner: 'master',
      device: { id: 'hosted-1', deviceId: 'hosted', params: { gain: 0 }, bypass: false },
    })
    expect(JSON.stringify(last)).not.toContain(held)
    // The main station keeps it, and the two still agree on where the piece stands.
    expect(main.arrangement.score.master.inserts.find((device) => device.id === 'hosted-1')?.state).toBe(held)
    expect(main.publisher.stands().seq).toBe(last.seq)
  })

  it('starts a new epoch when another piece is put in its place, and sends that whole to all', async () => {
    const main = stations.main()
    main.arrangement.commit([testStroke('a', 3)], 'Paint')
    const remote = bareRemote(stations, 'r1')
    const first = await attach(remote, main)

    const other = new Arrangement()
    other.commit([testStroke('z', 8)], 'Paint')
    main.arrangement.replace(other.score)
    await settle()

    const snaps = remote.of('snap')
    expect(snaps).toHaveLength(2)
    expect(snaps[1].to).toBeUndefined()
    expect(snaps[1].epoch).not.toBe(first.epoch)
    expect(main.publisher.epoch).toBe(snaps[1].epoch)
    // What was written as the piece was opened follows it as entries of the new epoch.
    let piece = await pieceOf(snaps[1])
    for (const entry of remote.of('entry').filter((entry) => entry.epoch === snaps[1].epoch)) {
      piece = applyOperation(piece, entry.op as Operation)
    }
    expect(serializeScore(piece)).toBe(pieceText(main.arrangement))
    expect(ids(main.arrangement.strokes)).toEqual(['z'])
  })
})

describe('the folder a local sound was painted from', () => {
  /** A stroke of a file of a folder added under Local: a sound with an id below zero and an address that means nothing elsewhere. */
  const localStroke = (id: string, startSec: number, sampleId: number, name: string) =>
    testStroke(id, startSec, { sampleId, name, url: `blob:${name}` })
  const folders = (main: TestMain) => main.arrangement.snapshot.sounds.map((sound) => sound.folder)

  it('stays on the main station: the piece that goes whole and every entry are without it', async () => {
    const main = stations.main()
    main.arrangement.placeWith((sampleId) => (sampleId === -1 ? 'Pack two' : 'Pack three'))
    main.arrangement.commit([localStroke('a', 0, -1, 'Kick.wav')], 'Paint')
    expect(folders(main)).toEqual(['Pack two'])

    const remote = bareRemote(stations, 'r1')
    const snap = await attach(remote, main)
    expect(JSON.stringify(await unpack(snap.piece))).not.toContain('Pack two')
    expect((await pieceOf(snap)).sources.map((source) => source.meta)).toEqual([{ name: 'Kick.wav', local: true }])

    // Another one painted with while it is followed, which then goes by another name, is taken away and is put back.
    main.arrangement.commit([...main.arrangement.strokes, localStroke('b', 4, -2, 'Snare.wav')], 'Paint')
    main.arrangement.soundRenamed(-2, 'Snare 2.wav')
    main.arrangement.commit(
      main.arrangement.strokes.filter((item) => item.id !== 'b'),
      'Erase',
    )
    main.arrangement.undo()
    await settle()
    const entries = remote.of('entry')
    // What says something of a sound among them, also inside a batch: the sound given its place, its new name, and its place again.
    const inside = (op: Operation): Operation[] => (op.type === 'batch' ? op.ops.flatMap(inside) : [op])
    const kinds = entries.flatMap((entry) => inside(entry.op as Operation)).map((op) => op.type)
    expect(kinds.filter((kind) => kind === 'source.add').length).toBeGreaterThanOrEqual(1)
    expect(kinds).toContain('source.update')
    expect(JSON.stringify(entries)).not.toContain('Pack')
    // The main station keeps each, and the entries make the piece it sends whole.
    expect(folders(main)).toEqual(['Pack two', 'Pack three'])
    let piece = await pieceOf(snap)
    for (const entry of entries) piece = applyOperation(piece, entry.op as Operation)
    expect(serializeScore(piece)).toBe(pieceText(main.arrangement))
  })

  it('is left out of the digest the main station gives, so a remote that follows holds the same piece and asks for nothing', async () => {
    const main = stations.main()
    main.arrangement.placeWith(() => 'Pack two')
    main.arrangement.commit([localStroke('a', 0, -1, 'Kick.wav')], 'Paint')
    const remote = stations.remote('r1', main)
    await settle(TEST_BEAT_MS * 2)
    main.arrangement.commit([...main.arrangement.strokes, localStroke('b', 4, -2, 'Snare.wav')], 'Paint')
    await settle(TEST_BEAT_MS * 2)

    expect(folders(main)).toEqual(['Pack two', 'Pack two'])
    expect(JSON.stringify(remote.arrangement.score)).not.toContain('Pack two')
    expect(remote.follower.holds().seq).toBe(main.publisher.stands().seq)
    // The main station's own piece says the folder, and the digest it gives is the one of what it sent.
    expect(pieceDigest(main.arrangement.score)).not.toBe(main.publisher.stands().digest)
    expect(pieceDigest(remote.arrangement.score)).toBe(main.publisher.stands().digest)

    const asked = stations.said('need').length
    await settle(TEST_BEAT_MS * 4)
    expect(stations.said('need')).toHaveLength(asked)
    expect(remote.follower.status).toMatchObject({ state: 'following', mismatches: 0 })
    remote.close()
  })
})

describe('a remote that says what it holds', () => {
  it('is sent the entries it has not got, alone, from the main station’s log', async () => {
    const main = stations.main()
    const remote = bareRemote(stations, 'r1')
    const snap = await attach(remote, main)
    const late = bareRemote(stations, 'r2')
    await attach(late, main)

    main.arrangement.commit([testStroke('a', 3)], 'Paint')
    main.arrangement.document.apply({ type: 'device.setState', device: 'ambient-limiter-1', state: 'AAAA' }, { history: false })
    main.arrangement.setAge(2)
    await settle()
    const live = remote.of('entry')

    late.heard.length = 0
    late.wire.send({ kind: 'need', run: late.run, epoch: snap.epoch, seq: snap.seq }, main.station)
    await settle()
    expect(late.of('snap')).toEqual([])
    const again = late.of('entry')
    expect(again.every((entry) => entry.to === 'r2')).toBe(true)
    expect(again.map(({ seq, after, op, entryKind, label }) => ({ seq, after, op, entryKind, label }))).toEqual(
      live.map(({ seq, after, op, entryKind, label }) => ({ seq, after, op, entryKind, label })),
    )

    // One that holds all of it is sent no entry: only the word that ends every answer, with none of its edits to name.
    late.heard.length = 0
    late.wire.send({ kind: 'need', run: late.run, epoch: snap.epoch, seq: main.publisher.stands().seq }, main.station)
    await settle()
    expect(late.heard.map(({ body }) => body)).toEqual([
      { kind: 'no', run: late.run, n: 0, epoch: snap.epoch, seq: main.publisher.stands().seq, why: 'settled' },
    ])
  })

  it('is sent the piece whole when it is too far behind', async () => {
    const main = stations.main()
    const remote = bareRemote(stations, 'r1')
    const snap = await attach(remote, main)
    for (let turn = 0; turn < CATCH_UP_LIMIT / 2; turn += 1) {
      main.arrangement.setAge(2)
      main.arrangement.setAge(0)
    }
    await settle()

    remote.heard.length = 0
    remote.wire.send({ kind: 'need', run: remote.run, epoch: snap.epoch, seq: snap.seq }, main.station)
    await settle()
    expect(remote.of('entry')).toEqual([])
    expect(remote.of('snap')).toHaveLength(1)
    expect(remote.of('snap')[0].seq).toBe(main.publisher.stands().seq)
  })

  it('is sent the piece whole when it names another epoch, in a need or in a beat', async () => {
    const main = stations.main()
    const remote = bareRemote(stations, 'r1')
    await attach(remote, main)

    remote.heard.length = 0
    remote.wire.send({ kind: 'need', run: remote.run, epoch: 'another:1', seq: 3 }, main.station)
    await settle()
    expect(remote.of('snap')).toHaveLength(1)

    remote.wire.send({ kind: 'beat', clock: 1, epoch: 'another:1', seq: 3 }, main.station)
    await settle()
    expect(remote.of('snap')).toHaveLength(2)
    expect(remote.of('snap')[1].epoch).toBe(main.publisher.epoch)

    // A beat that names the epoch it is in is not answered with the piece.
    remote.wire.send({ kind: 'beat', clock: 2, epoch: main.publisher.epoch, seq: 0 }, main.station)
    await settle()
    expect(remote.of('snap')).toHaveLength(2)
  })
})

describe('an edit a remote made', () => {
  it('is applied as that station’s, as it came, and its entry says whose it answers', async () => {
    const main = stations.main()
    main.arrangement.commit([testStroke('a', 3)], 'Paint')
    const remote = bareRemote(stations, 'r1')
    const snap = await attach(remote, main)

    const [edit] = editsOn(main, (arrangement) => arrangement.commit([...arrangement.strokes, testStroke('b', 12)], 'Paint'))
    const sent = sendOp(remote, main, edit, snap.seq)
    await settle()

    expect(ids(main.arrangement.strokes)).toEqual(['a', 'b'])
    const [entry] = remote.of('entry')
    expect(entry.echo).toEqual({ station: 'r1', run: remote.run, n: sent.n })
    expect(entry.op).toEqual(JSON.parse(JSON.stringify(edit.op)))
    expect(entry.label).toBe('Paint')
    const step = main.arrangement.document.history.peekUndo()
    expect(step?.author).toEqual({ id: 'station:r1', kind: 'human' })
    expect(remote.refusals()).toEqual([])
  })

  it('is applied as an agent’s when an agent made it', async () => {
    const main = stations.main()
    const remote = bareRemote(stations, 'r1')
    const snap = await attach(remote, main)
    const [edit] = editsOn(main, (arrangement) => arrangement.setAge(2))
    sendOp(remote, main, edit, snap.seq, { by: 'agent' })
    await settle()
    expect(main.arrangement.snapshot.age).toBe(2)
    expect(main.arrangement.document.history.peekUndo()?.author).toEqual({ id: 'station:r1', kind: 'agent' })
  })

  it('is one undo step with the others of its gesture, and a step of its own otherwise', async () => {
    const main = stations.main()
    const remote = bareRemote(stations, 'r1')
    const snap = await attach(remote, main)
    const edits = editsOn(main, (arrangement) => {
      arrangement.beginGesture()
      arrangement.commit([testStroke('a', 3)], 'Paint stroke')
      arrangement.commit([testStroke('a', 3, { durationSec: 6 })], 'Edit stroke')
      arrangement.endGesture()
      arrangement.setAge(2)
    })
    // The sound's track first, which is no step; then the gesture's two edits and a step after them.
    for (const edit of edits) sendOp(remote, main, edit, snap.seq)
    await settle()

    expect(main.arrangement.undoSteps).toHaveLength(2)
    main.arrangement.undo()
    main.arrangement.undo()
    expect(main.arrangement.strokes).toEqual([])
    await settle()
    expect(remote.of('entry').filter((entry) => entry.entryKind === 'undo')).toHaveLength(2)
  })

  it('is applied once when it is sent again', async () => {
    const main = stations.main()
    const remote = bareRemote(stations, 'r1')
    const snap = await attach(remote, main)
    const [edit] = editsOn(main, (arrangement) => arrangement.setAge(2))
    const sent = sendOp(remote, main, edit, snap.seq)
    await settle()
    remote.wire.again(sent)
    remote.wire.again(sent)
    await settle()
    expect(remote.of('entry')).toHaveLength(1)
    expect(main.arrangement.undoSteps).toHaveLength(1)
  })

  it('is put right when something else landed since the piece it was made on', async () => {
    const main = stations.main()
    main.arrangement.commit([testStroke('a', 3)], 'Paint')
    const one = bareRemote(stations, 'r1')
    const two = bareRemote(stations, 'r2')
    const snap = await attach(one, main)
    await attach(two, main)

    // Two remotes each paint a stroke of the same sound on the piece as it stood.
    const [first] = editsOn(main, (arrangement) => arrangement.commit([...arrangement.strokes, testStroke('p', 8)], 'Paint'))
    const [second] = editsOn(main, (arrangement) => arrangement.commit([...arrangement.strokes, testStroke('q', 20)], 'Paint'))
    sendOp(one, main, first, snap.seq)
    const sent = sendOp(two, main, second, snap.seq)
    await settle()

    expect(ids(main.arrangement.strokes)).toEqual(['a', 'p', 'q'])
    expect(main.arrangement.score.meta?.beats).toEqual({ a: 6, p: 16, q: 40 })
    const entries = two.of('entry')
    // The first went in as it came. The second was given the beats of both, and is not what was sent.
    expect(entries[0].op).toEqual(JSON.parse(JSON.stringify(first.op)))
    const echo = entries.find((entry) => entry.echo?.station === 'r2')
    expect(echo?.echo).toEqual({ station: 'r2', run: two.run, n: sent.n })
    expect(echo?.op).not.toEqual(JSON.parse(JSON.stringify(second.op)))

    // A remote's own edit landing in between does not put its next one behind: that one is taken
    // as it came, and erasing what is not there does not fit. For the other remote the same
    // erasing is behind, and is skipped.
    const [third] = editsOn(main, (arrangement) => arrangement.commit([...arrangement.strokes, testStroke('r', 24)], 'Paint'))
    const before = main.publisher.stands().seq
    const erase: StationEdit = { ...third, op: { type: 'clip.remove', track: 'brush-7', id: 'x' }, beats: null }
    sendOp(one, main, third, before)
    const own = sendOp(one, main, erase, before)
    const other = sendOp(two, main, erase, before)
    await settle()
    expect(ids(main.arrangement.strokes)).toEqual(['a', 'p', 'q', 'r'])
    expect(one.refusals().map((no) => [no.n, no.why])).toEqual([[own.n, 'fit']])
    expect(two.refusals().map((no) => [no.n, no.why])).toEqual([[other.n, 'gone']])

    // Nor does what a plug-in was given to keep meanwhile, which no remote is told of.
    const held = main.publisher.stands().seq
    main.arrangement.document.apply({ type: 'device.setState', device: 'ambient-limiter-1', state: 'AAAA' }, { history: false })
    const next = sendOp(two, main, erase, held)
    await settle()
    expect(two.refusals().map((no) => [no.n, no.why])).toEqual([
      [other.n, 'gone'],
      [next.n, 'fit'],
    ])

    // An edit that does not say what it was made on is taken as behind.
    const odd = sendOp(two, main, erase, 'somewhere' as never)
    const far = sendOp(two, main, erase, main.arrangement.document.log.lastSeq + 1)
    await settle()
    expect(two.refusals().slice(2).map((no) => [no.n, no.why])).toEqual([
      [odd.n, 'gone'],
      [far.n, 'gone'],
    ])
  })

  it('is refused when it no longer fits the piece, and the remote is told which and where the piece stood', async () => {
    const main = stations.main()
    main.arrangement.commit([testStroke('a', 3), testStroke('b', 12)], 'Paint')
    const remote = bareRemote(stations, 'r1')
    const snap = await attach(remote, main)

    // The remote moves a stroke that is erased where the piece plays a moment before.
    const [move] = editsOn(main, (arrangement) =>
      arrangement.commit(
        arrangement.strokes.map((item) => (item.id === 'a' ? { ...item, startSec: 5 } : item)),
        'Move',
      ),
    )
    main.arrangement.commit(
      main.arrangement.strokes.filter((item) => item.id !== 'a'),
      'Erase',
    )
    const score = main.arrangement.score
    const sent = sendOp(remote, main, move, snap.seq)
    await settle()

    expect(main.arrangement.score).toBe(score)
    expect(remote.refusals()).toEqual([
      { kind: 'no', run: remote.run, n: sent.n, epoch: snap.epoch, seq: main.publisher.stands().seq, why: 'fit' },
    ])
    expect(remote.of('entry').every((entry) => entry.echo === null)).toBe(true)

    // The edit after it still lands.
    const [paint] = editsOn(main, (arrangement) => arrangement.commit([...arrangement.strokes, testStroke('c', 20)], 'Paint'))
    sendOp(remote, main, paint, main.publisher.stands().seq)
    await settle()
    expect(ids(main.arrangement.strokes)).toEqual(['b', 'c'])
  })

  it('is refused when it names another epoch, or is no operation, or left nothing to apply', async () => {
    const main = stations.main()
    main.arrangement.commit([testStroke('a', 3)], 'Paint')
    const remote = bareRemote(stations, 'r1')
    const snap = await attach(remote, main)
    const [edit] = editsOn(main, (arrangement) => arrangement.setAge(2))

    sendOp(remote, main, edit, snap.seq, { epoch: 'another:1' })
    sendOp(remote, main, { ...edit, op: { type: 'no.such' } as unknown as Operation }, snap.seq)
    // All it did was erase a stroke that is gone already, on a piece that has moved on.
    main.arrangement.setAge(4)
    sendOp(remote, main, { ...edit, op: { type: 'clip.remove', track: 'brush-7', id: 'x' } }, snap.seq)
    await settle()

    // Nothing but what was done where the piece plays.
    expect(main.arrangement.snapshot.age).toBe(4)
    expect(remote.of('entry').map((entry) => entry.echo)).toEqual([null])
    expect(remote.refusals().map((no) => [no.n, no.why])).toEqual([
      [1, 'epoch'],
      [2, 'shape'],
      [3, 'gone'],
    ])
  })

  it('is told of once more, by the last one dealt with, when the remote asks what it missed', async () => {
    const main = stations.main()
    const remote = bareRemote(stations, 'r1')
    const snap = await attach(remote, main)
    const [edit] = editsOn(main, (arrangement) => arrangement.setAge(2))
    sendOp(remote, main, edit, snap.seq)
    sendOp(remote, main, edit, snap.seq, { epoch: 'another:1' })
    await settle()

    remote.heard.length = 0
    remote.wire.send({ kind: 'need', run: remote.run, epoch: snap.epoch, seq: main.publisher.stands().seq }, main.station)
    await settle()
    expect(remote.of('no')).toEqual([
      { kind: 'no', run: remote.run, n: 2, epoch: snap.epoch, seq: main.publisher.stands().seq, why: 'settled' },
    ])

    // Its page loaded again counts from one: none of that run's edits has been dealt with.
    remote.heard.length = 0
    remote.wire.send({ kind: 'need', run: 'r1-run-after', epoch: snap.epoch, seq: main.publisher.stands().seq }, main.station)
    await settle()
    expect(remote.of('no')).toEqual([
      { kind: 'no', run: 'r1-run-after', n: 0, epoch: snap.epoch, seq: main.publisher.stands().seq, why: 'settled' },
    ])
  })
})

describe('a remote that has gone', () => {
  it('is not published to once the server says its socket closed', async () => {
    const main = stations.main()
    const remote = bareRemote(stations, 'r1')
    await attach(remote, main)
    main.arrangement.setAge(2)
    await settle()
    const relayed = stations.line.relayed.length

    stations.line.gone('r1')
    await settle()
    main.arrangement.setAge(4)
    await settle()
    // Only the server's own word is new on the line.
    expect(stations.line.relayed.slice(relayed).map(({ message }) => message.body.kind)).toEqual(['gone'])
  })

  it('is not published to after it has not been heard for a while, and is again when it is', async () => {
    const main = stations.main()
    const remote = bareRemote(stations, 'r1')
    const snap = await attach(remote, main)
    await settle(REMOTE_QUIET_MS)

    main.arrangement.setAge(2)
    await settle()
    expect(remote.of('entry')).toEqual([])

    remote.wire.send({ kind: 'beat', clock: 1, epoch: snap.epoch, seq: snap.seq }, main.station)
    await settle()
    main.arrangement.setAge(4)
    await settle()
    // The one it missed is not sent by itself; the next says what it follows, and the remote asks.
    const [entry] = remote.of('entry')
    expect(entry.after).toBeGreaterThan(snap.seq)
    expect(entry.seq).toBe(main.publisher.stands().seq)
  })
})
