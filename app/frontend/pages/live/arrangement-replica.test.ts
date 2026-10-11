// Two arrangements and no line between them: one stands for the main station,
// which plays and orders every change, the others for remotes that follow it.
// What a remote hands over goes through JSON on its way, as the line would
// carry it.

import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  AGENT_AUTHOR,
  ScoreOperationError,
  parseScore,
  serializeScore,
  type Operation,
  type Score,
  type ScoreAudioTrack,
} from '@kieranklaassen/live-mix'

import { brushLaneId } from '@/audio/arrangement-score'
import {
  DEFAULT_BARS,
  DEFAULT_BPM,
  FIELD_BARS,
  TEMPO_BPM,
  setFieldBars,
  setFieldTempo,
} from '@/audio/tempo'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { Arrangement, type MainStation, type StationEdit } from './arrangement'
import { ROOM_ROWS, createSampleRegion, type SampleRegion } from './timeline-model'

// 3..7 s on the timeline, entering a 10 s source at 1.5 s.
function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({
      sampleId: 7,
      name: 'Rain',
      url: '/rain.wav',
      startSec: 3,
      sourceDurationSec: 10,
    }),
    id: 'a',
    offsetSec: 1.5,
    durationSec: 4,
    ...overrides,
  }
}

function track(score: Score, sampleId: number): ScoreAudioTrack {
  const found = score.tracks.find((candidate) => candidate.id === `brush-${sampleId}`)
  if (!found || found.kind !== 'audio') throw new Error(`no brush track for ${sampleId}`)
  return found
}

function lane(score: Score, sampleId: number) {
  return score.lanes.find((candidate) => candidate.id === brushLaneId(sampleId))
}

const ids = (items: readonly { id: string }[]) => items.map((item) => item.id)
const rowsOf = (arrangement: Arrangement) => arrangement.strokes.map((item) => [item.id, item.row])

/** A copy that has been over the line: what crosses it is JSON. */
function wire<T>(value: T): T {
  return JSON.parse(JSON.stringify(value)) as T
}

/** An operation with its batches opened up. */
function flat(op: Operation): Operation[] {
  return op.type === 'batch' ? op.ops.flatMap(flat) : [op]
}

type Station = MainStation & { canUndo: boolean; canRedo: boolean }

/**
 * A remote of `main`: an arrangement that follows it and holds its piece as
 * the line carried it, with the main station as the remote sees it and every
 * edit the remote has handed over.
 */
function remoteOf(main: Arrangement) {
  const sent: StationEdit[] = []
  const station: Station = {
    canUndo: false,
    canRedo: false,
    undo: vi.fn(),
    redo: vi.fn(),
    edited: (edit) => {
      sent.push(wire(edit))
    },
  }
  const remote = new Arrangement()
  remote.follow(station)
  remote.adopt(parseScore(serializeScore(main.score)))
  return { remote, station, sent }
}

/** Gives the main station a remote's edits, in the order they were made. */
function land(main: Arrangement, station: string, edits: readonly StationEdit[], behind = false) {
  return edits.map(({ op, ...how }) => main.applyFrom(station, op, { ...how, behind }))
}

/** A piece whose stroke `a` aged away and is still in it, saved before pieces had a seed. */
function agedAwayPiece(): Score {
  const arrangement = new Arrangement()
  arrangement.setAge(4)
  arrangement.commit(
    [stroke({ row: ROOM_ROWS - 2, gainDb: -30 }), stroke({ id: 'b', startSec: 12, row: 4 })],
    'Paint',
  )
  // The pass they were painted in, and the one `a` fades away on.
  arrangement.age()
  expect(arrangement.age()).toEqual(['a'])
  const transport = { ...arrangement.score.transport }
  delete transport.seed
  return { ...arrangement.score, transport }
}

afterEach(() => {
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('a piece taken from the main station', () => {
  it('is held exactly as it was given, where opening the same piece tidies it', () => {
    const piece = agedAwayPiece()
    const follower = new Arrangement()
    follower.adopt(piece)
    expect(follower.score).toBe(piece)
    expect(ids(track(follower.score, 7).clips)).toEqual(['a', 'b'])
    expect(follower.score.transport.seed).toBeUndefined()
    // The stroke that aged away is off the field here as it is there.
    expect(ids(follower.strokes)).toEqual(['b'])

    const opened = new Arrangement()
    opened.replace(piece)
    expect(ids(track(opened.score, 7).clips)).toEqual(['b'])
    expect(opened.score.transport.seed).toBeDefined()
  })

  it('gives the field its tempo and its length, and leaves nothing of the piece before it to undo', () => {
    const main = new Arrangement()
    main.setTempo(90)
    main.setBars(8)
    const piece = parseScore(serializeScore(main.score))

    const follower = new Arrangement()
    follower.commit([stroke()], 'Paint')
    expect([TEMPO_BPM, FIELD_BARS]).toEqual([DEFAULT_BPM, DEFAULT_BARS])
    follower.adopt(piece)
    expect([TEMPO_BPM, FIELD_BARS]).toEqual([90, 8])
    expect(follower.undoSteps).toEqual([])
    expect(follower.strokes).toEqual([])
  })

  it('counts as another piece on the field, but not when it is the followed piece sent whole once more', () => {
    const piece = agedAwayPiece()
    const follower = new Arrangement()
    const first = follower.piece
    follower.adopt(piece)
    expect(follower.piece).toBe(first + 1)
    // The line was down, or the two had come apart: whoever waited on something for this piece still writes to it.
    follower.adopt(parseScore(serializeScore(piece)), true)
    expect(follower.piece).toBe(first + 1)
    // Another piece of the main station's.
    follower.adopt(piece)
    expect(follower.piece).toBe(first + 2)
  })

  it('never gives a step the number of one made before the piece came, however often it comes', () => {
    const follower = new Arrangement()
    follower.commit([stroke()], 'Paint')
    const [made] = follower.undoSteps
    follower.adopt(agedAwayPiece())
    follower.adopt(agedAwayPiece(), true)
    follower.commit([stroke()], 'Paint')
    expect(follower.undoSteps).toHaveLength(1)
    expect(follower.undoSteps[0]).toBeGreaterThan(made)
  })
})

describe('an arrangement that follows the main station', () => {
  it('hands over every edit made on it: the operation, whether it is a step, its name and what it did to the beats', () => {
    const main = new Arrangement()
    main.commit([stroke()], 'Paint')
    const { remote, sent } = remoteOf(main)

    // A stroke of a sound the piece has not got yet: the sound's track first, which is no step.
    remote.commit(
      [...remote.strokes, stroke({ id: 'n', sampleId: 9, name: 'Wind', url: '/wind.wav', startSec: 12 })],
      'Paint',
    )
    expect(sent.map((edit) => [edit.label, edit.history, edit.gesture === null])).toEqual([
      ['Add sound', false, true],
      ['Paint', true, false],
    ])
    expect(flat(sent[1].op).map((op) => op.type)).toContain('clip.add')
    // Second 12 at 120 is beat 24. Only what changed, not the whole map.
    expect(sent[0].beats).toBeNull()
    expect(sent[1].beats).toEqual({ set: { n: 24 }, removed: [] })

    sent.length = 0
    remote.commit(
      remote.strokes.filter((item) => item.id !== 'a').map((item) => ({ ...item, startSec: 13 })),
      'Erase',
    )
    expect(sent).toHaveLength(1)
    expect(sent[0].beats).toEqual({ set: { n: 26 }, removed: ['a'] })

    // An edit that is no stroke's leaves the beats alone.
    remote.setAge(2)
    expect(sent[1]).toMatchObject({ label: 'Change age', history: true, beats: null })
    expect(sent[1].op).toEqual({ type: 'score.setMeta', patch: { age: { rows: 2 } } })
  })

  it('says whether a person or an agent made each edit, as the edit was applied here', () => {
    const main = new Arrangement()
    main.commit([stroke()], 'Paint')
    const { remote, sent } = remoteOf(main)

    remote.setAge(2)
    // The agent's edits of the mix go into the document in its own name.
    remote.document.apply(
      { type: 'score.setMeta', patch: { age: { rows: 4 } } },
      { author: AGENT_AUTHOR, label: 'Change age' },
    )
    expect(sent.map((edit) => edit.by)).toEqual(['person', 'agent'])
  })

  it('names the step each edit belongs to, and no two steps alike', () => {
    const main = new Arrangement()
    main.commit([stroke()], 'Paint')
    const { remote, sent } = remoteOf(main)

    // One gesture: a stroke laid, then given its length.
    remote.beginGesture()
    remote.commit([...remote.strokes, stroke({ id: 'b', startSec: 12 })], 'Paint stroke')
    remote.commit(
      remote.strokes.map((item) => (item.id === 'b' ? { ...item, durationSec: 6 } : item)),
      'Edit stroke',
    )
    remote.endGesture()
    remote.commit([...remote.strokes, stroke({ id: 'c', startSec: 20 })], 'Paint stroke')
    expect(sent).toHaveLength(3)
    expect(sent[1].gesture).toBe(sent[0].gesture)
    expect(sent[2].gesture).not.toBe(sent[0].gesture)

    // A fader's whole turn is one step here, so its moves say the same step.
    remote.setControl('master.gain', 0.7, 1000)
    remote.setControl('master.gain', 0.6, 1016)
    expect(sent[4].gesture).toBe(sent[3].gesture)
    expect(sent[3].gesture).not.toBe(sent[2].gesture)

    // The piece given again: the steps after it are still not the ones before.
    const before = sent.map((edit) => edit.gesture)
    remote.adopt(parseScore(serializeScore(main.score)))
    remote.commit([...remote.strokes, stroke({ id: 'd', startSec: 24 })], 'Paint stroke')
    expect(before).not.toContain(sent[5].gesture)
  })

  it('leaves the clips of strokes that aged away where they are: taking them out is the main station’s', () => {
    const piece = agedAwayPiece()
    const paint = (arrangement: Arrangement) =>
      arrangement.commit([...arrangement.strokes, stroke({ id: 'c', startSec: 20 })], 'Paint')

    const main = new Arrangement()
    main.adopt(piece)
    const { remote, sent } = remoteOf(main)
    paint(remote)
    expect(ids(track(remote.score, 7).clips)).toEqual(['a', 'b', 'c'])
    expect(sent.flatMap((edit) => flat(edit.op)).map((op) => op.type)).not.toContain('clip.remove')
    expect(sent[0].beats).toEqual({ set: { c: 40 }, removed: [] })

    // The same edit made where the piece plays takes them out.
    paint(main)
    expect(ids(track(main.score, 7).clips)).toEqual(['b', 'c'])
  })

  it('sends undo and redo to the main station and leaves its own document alone', () => {
    const main = new Arrangement()
    main.commit([stroke()], 'Paint')
    const { remote, station } = remoteOf(main)
    remote.commit([...remote.strokes, stroke({ id: 'b', startSec: 12 })], 'Paint')
    const score = remote.score
    const last = remote.document.log.lastSeq

    expect(remote.undo()).toBe(true)
    expect(station.undo).toHaveBeenCalledTimes(1)
    expect(station.redo).not.toHaveBeenCalled()
    expect(remote.redo()).toBe(true)
    expect(station.redo).toHaveBeenCalledTimes(1)
    expect(remote.score).toBe(score)
    expect(remote.document.log.lastSeq).toBe(last)
  })

  it('says there is something to undo or redo when the main station does, and tells whoever draws it', () => {
    const main = new Arrangement()
    const { remote, station } = remoteOf(main)
    const heard = vi.fn()
    remote.onChange(heard)
    // A stroke painted here is a step of the main station's history once it lands there, not before.
    remote.commit([stroke()], 'Paint')
    expect(remote.snapshot).toMatchObject({ canUndo: false, canRedo: false })

    heard.mockClear()
    station.canUndo = true
    remote.historyMoved()
    expect(heard).toHaveBeenCalledTimes(1)
    expect(remote.snapshot).toMatchObject({ canUndo: true, canRedo: false })
    station.canUndo = false
    station.canRedo = true
    remote.historyMoved()
    expect(remote.snapshot).toMatchObject({ canUndo: false, canRedo: true })
  })

  it('does not age its strokes: the main station does, and the change comes from there', () => {
    const main = new Arrangement()
    main.setAge(2)
    main.commit([stroke(), stroke({ id: 'b', startSec: 12, row: 4 })], 'Paint')
    main.age()
    const { remote, sent } = remoteOf(main)
    const score = remote.score

    expect(remote.age(1)).toEqual([])
    expect(remote.score).toBe(score)
    expect(sent).toEqual([])
    // Where the piece plays, the same pass moves them.
    main.age(1)
    expect(rowsOf(main)).toEqual([
      ['a', 2],
      ['b', 6],
    ])
  })

  it('writes nothing of its own when a sound is decoded or renamed', () => {
    const main = new Arrangement()
    main.commit([stroke({ sourceDurationSec: null })], 'Paint')
    const { remote, sent } = remoteOf(main)
    const score = remote.score

    remote.sourceLoaded(7, 10)
    remote.soundRenamed(7, 'Storm')
    expect(remote.score).toBe(score)
    expect(sent).toEqual([])
    // Where the piece plays, both are written.
    main.sourceLoaded(7, 10)
    main.soundRenamed(7, 'Storm')
    expect(main.snapshot.sounds[0]).toMatchObject({ name: 'Storm', durationSec: 10 })
  })

  it('takes what the main station did as it comes, outside its own history, and hands none of it back', () => {
    const main = new Arrangement()
    main.commit([stroke()], 'Paint')
    const { remote, sent } = remoteOf(main)
    const ops: Operation[] = []
    main.document.onChange((change) => {
      if (change.entry) ops.push(wire(change.entry.op))
    })

    main.setAge(2)
    main.commit([...main.strokes, stroke({ id: 'b', startSec: 12, row: 4 })], 'Paint')
    main.age(2)
    main.undo()
    main.redo()
    main.setLoopEnabled(false)
    for (const op of ops) remote.applyForeign(op)

    expect(serializeScore(remote.score)).toBe(serializeScore(main.score))
    expect(rowsOf(remote)).toEqual(rowsOf(main))
    expect(remote.undoSteps).toEqual([])
    expect(sent).toEqual([])
  })

  it('moves the field to a tempo that came from the main station before anyone hears of the change', () => {
    const main = new Arrangement()
    main.commit([stroke()], 'Paint')
    const { remote } = remoteOf(main)
    const ops: Operation[] = []
    main.document.onChange((change) => {
      if (change.entry) ops.push(wire(change.entry.op))
    })
    main.setTempo(60)
    // The remote is another page: its field is still at the tempo it had.
    setFieldTempo(DEFAULT_BPM)

    const heard: number[] = []
    remote.onChange(() => heard.push(TEMPO_BPM))
    for (const op of ops) remote.applyForeign(op)
    expect(ops.length).toBeGreaterThan(0)
    expect(heard).toEqual(ops.map(() => 60))
    expect(remote.bpm).toBe(60)
    // The stroke is on its beat: beat 6 is second 6 now.
    expect(remote.strokes[0].startSec).toBe(6)
  })

  it('is made again from the piece the main station confirmed and the edits still on their way, in one amendment', () => {
    const main = new Arrangement()
    main.commit([stroke()], 'Paint')
    const { remote, sent } = remoteOf(main)
    remote.commit([...remote.strokes, stroke({ id: 'p', startSec: 8 })], 'Paint')
    const pending = sent.map((edit) => edit.op)
    // Meanwhile another station's stroke landed where the piece plays.
    main.commit([...main.strokes, stroke({ id: 'q', startSec: 20 })], 'Paint')
    const confirmed = parseScore(serializeScore(main.score))

    const last = remote.document.log.lastSeq
    const steps = remote.undoSteps
    remote.rebuild(confirmed, pending)
    expect(ids(remote.strokes).sort()).toEqual(['a', 'p', 'q'])
    expect(remote.document.log.since(last).map((entry) => entry.op.type)).toEqual(['score.replace'])
    expect(remote.undoSteps).toEqual(steps)
    // Its own edits were handed over when they were made, and not again.
    expect(sent).toHaveLength(pending.length)

    // With nothing on its way it is the confirmed piece.
    remote.rebuild(confirmed, [])
    expect(serializeScore(remote.score)).toBe(serializeScore(confirmed))
  })

  it('leaves out an edit on its way that no longer fits the confirmed piece, and keeps the others', () => {
    const main = new Arrangement()
    main.commit([stroke(), stroke({ id: 'b', startSec: 12 })], 'Paint')
    const { remote, sent } = remoteOf(main)
    remote.commit(
      remote.strokes.map((item) => (item.id === 'a' ? { ...item, row: 6 } : item)),
      'Move',
    )
    remote.commit([...remote.strokes, stroke({ id: 'p', startSec: 20 })], 'Paint')
    // The stroke the remote moved was erased where the piece plays a moment before.
    main.commit(
      main.strokes.filter((item) => item.id !== 'a'),
      'Erase',
    )

    remote.rebuild(
      parseScore(serializeScore(main.score)),
      sent.map((edit) => edit.op),
    )
    expect(ids(remote.strokes).sort()).toEqual(['b', 'p'])
  })

  it('cuts the next length of a held end from the piece as the main station’s edit left it, and hands no erasing over', () => {
    const main = new Arrangement()
    main.commit([stroke(), stroke({ id: 'far', startSec: 28 })], 'Paint')
    const { remote, sent } = remoteOf(main)
    const ops: Operation[] = []
    main.document.onChange((change) => {
      if (change.entry) ops.push(wire(change.entry.op))
    })

    remote.beginGesture()
    remote.setBars(8)
    expect(ids(remote.strokes)).toEqual(['a'])
    // A stroke painted where the piece plays arrives with the end still in hand.
    main.commit([...main.strokes, stroke({ id: 'b', startSec: 12 })], 'Paint')
    for (const op of ops) remote.applyForeign(op)
    expect(ids(remote.strokes)).toContain('b')

    sent.length = 0
    remote.setBars(12)
    expect(ids(remote.strokes)).toContain('b')
    expect(sent.flatMap((edit) => flat(edit.op)).filter((op) => op.type === 'clip.remove')).toEqual([])

    // And one that came in a piece made again: the main station's, which is still its full length.
    main.commit([...main.strokes, stroke({ id: 'c', startSec: 14 })], 'Paint')
    remote.rebuild(parseScore(serializeScore(main.score)), [])
    sent.length = 0
    remote.setBars(10)
    remote.endGesture()
    expect(ids(remote.strokes).sort()).toEqual(['a', 'b', 'c'])
    // Only the stroke past the new end goes.
    expect(
      sent.flatMap((edit) => flat(edit.op)).flatMap((op) => (op.type === 'clip.remove' ? [op.id] : [])),
    ).toEqual(['far'])
  })

  it('goes on cutting from the piece as the gesture found it when what arrived changed no stroke and no marker', () => {
    const main = new Arrangement()
    main.commit([stroke(), stroke({ id: 'far', startSec: 28 })], 'Paint')
    const { remote } = remoteOf(main)

    remote.beginGesture()
    remote.setBars(8)
    expect(ids(remote.strokes)).toEqual(['a'])
    // The age is set where the piece plays: no stroke of the piece is another for it.
    remote.applyForeign({ type: 'score.setMeta', patch: { age: { rows: 2 } } })
    remote.setBars(16)
    remote.endGesture()
    // Dragged back out, the stroke the drag had cut off is there again.
    expect(ids(remote.strokes)).toEqual(['a', 'far'])
  })

  it('numbers its own steps on past the ones it made before it followed, however short the followed piece was', () => {
    const own = new Arrangement()
    own.commit([stroke()], 'Paint')
    own.setDepth(0.5)
    own.commit([stroke(), stroke({ id: 'b', startSec: 12 })], 'Paint')
    const before = own.undoSteps
    expect(before).toHaveLength(3)

    // Into control mode on a piece with nothing done in it, and out again.
    own.adopt(parseScore(serializeScore(new Arrangement().score)))
    own.follow(null)
    own.replace()
    own.commit([stroke({ id: 'c' })], 'Paint')
    own.setDepth(0.25)
    own.commit([stroke({ id: 'c' }), stroke({ id: 'd', startSec: 12 })], 'Paint')
    // Whoever kept the number of a step made before control mode does not find it among these.
    expect(own.undoSteps).toHaveLength(3)
    expect(own.undoSteps.filter((step) => before.includes(step))).toEqual([])
  })

  it('keeps its own history again once it follows nobody', () => {
    const main = new Arrangement()
    const { remote, station, sent } = remoteOf(main)
    remote.follow(null)
    remote.replace()
    remote.commit([stroke()], 'Paint')
    expect(sent).toEqual([])
    expect(remote.snapshot.canUndo).toBe(true)
    expect(remote.undo()).toBe(true)
    expect(station.undo).not.toHaveBeenCalled()
    expect(remote.strokes).toEqual([])
  })
})

describe('the main station taking a remote’s edits', () => {
  it('ends on the same piece as the remote, to the byte', () => {
    const main = new Arrangement()
    main.commit([stroke()], 'Paint')
    const { remote, sent } = remoteOf(main)

    // A stroke of a new sound with a level line, laid and lengthened in one gesture; then one moved and one muted.
    remote.beginGesture()
    remote.commit(
      [
        ...remote.strokes,
        stroke({
          id: 'n',
          sampleId: 9,
          name: 'Wind',
          url: '/wind.wav',
          startSec: 5,
          row: 3,
          automation: [
            [0, 1],
            [1, 0.25],
          ],
        }),
      ],
      'Paint stroke',
    )
    remote.commit(
      remote.strokes.map((item) => (item.id === 'n' ? { ...item, durationSec: 6 } : item)),
      'Edit stroke',
    )
    remote.endGesture()
    remote.commit(
      remote.strokes.map((item) => (item.id === 'a' ? { ...item, startSec: 4.5, muted: true } : item)),
      'Edit stroke',
    )
    remote.setControl('master.gain', 0.5)

    land(main, 'r1', sent)
    expect(serializeScore(main.score)).toBe(serializeScore(remote.score))
    expect(main.strokes).toEqual(remote.strokes)
  })

  it('makes one undo step of a remote’s stroke, the remote’s own, and takes the stroke back when it is undone', () => {
    const main = new Arrangement()
    const { remote, sent } = remoteOf(main)
    remote.commit([stroke()], 'Paint')
    const results = land(main, 'r1', sent)

    expect(ids(main.strokes)).toEqual(['a'])
    const steps = main.document.history.undoStack
    expect(steps).toHaveLength(1)
    expect(steps[0].author).toEqual({ id: 'station:r1', kind: 'human' })
    expect(steps[0].label).toBe('Paint')
    // Each edit is one entry of the document, and that is what it says came of it.
    expect(results.map((result) => result.entry?.seq)).toEqual(
      main.document.log.entries.slice(-sent.length).map((entry) => entry.seq),
    )
    expect(results.every((result) => result.settled.length === 0)).toBe(true)

    expect(main.undo()).toBe(true)
    expect(main.strokes).toEqual([])
    expect(main.snapshot.canUndo).toBe(false)
  })

  it('applies an agent’s edit as an agent’s, under the remote’s station', () => {
    const main = new Arrangement()
    const how = { history: true, gesture: 'step-1', label: 'Change age', beats: null, behind: false }
    main.applyFrom('r1', { type: 'score.setMeta', patch: { age: { rows: 1 } } }, { ...how, by: 'agent' })
    main.applyFrom(
      'r1',
      { type: 'score.setMeta', patch: { realign: { every: 'off' } } },
      { ...how, gesture: 'step-2', by: 'person' },
    )
    expect(main.document.history.undoStack.map((step) => step.author)).toEqual([
      { id: 'station:r1', kind: 'agent' },
      { id: 'station:r1', kind: 'human' },
    ])
  })

  it('keeps two steps a remote made two, and a gesture of its one', () => {
    const main = new Arrangement()
    main.commit([stroke()], 'Paint')
    const { remote, sent } = remoteOf(main)
    const before = main.undoSteps.length

    // Two settings of the age, one after the other: the same kind of edit, and still two steps.
    remote.setAge(2)
    remote.setAge(4)
    land(main, 'r1', sent.splice(0))
    expect(main.undoSteps.length).toBe(before + 2)
    main.undo()
    expect(main.snapshot.age).toBe(2)

    // A stroke laid and lengthened under one pointer, and a fader's turn: a step each.
    remote.beginGesture()
    remote.commit([...remote.strokes, stroke({ id: 'b', startSec: 12 })], 'Paint stroke')
    remote.commit(
      remote.strokes.map((item) => (item.id === 'b' ? { ...item, durationSec: 6 } : item)),
      'Edit stroke',
    )
    remote.endGesture()
    for (const [index, level] of [0.7, 0.6, 0.5].entries()) {
      remote.setControl('master.gain', level, 1000 + index * 16)
    }
    const steps = main.undoSteps.length
    land(main, 'r1', sent.splice(0))
    expect(main.undoSteps.length).toBe(steps + 2)
    main.undo()
    expect(main.snapshot.controls['master.gain']).toBe(0.8)
    main.undo()
    expect(ids(main.strokes)).toEqual(['a'])
  })

  it('gives a step that came with no gesture one of its own', () => {
    const main = new Arrangement()
    const how = { history: true, gesture: null, label: 'Change age', beats: null, by: 'person' as const, behind: false }
    main.applyFrom('r1', { type: 'score.setMeta', patch: { age: { rows: 1 } } }, how)
    main.applyFrom('r1', { type: 'score.setMeta', patch: { age: { rows: 2 } } }, how)
    expect(main.undoSteps).toHaveLength(2)
    // And one that came as no step is none.
    main.applyFrom('r1', { type: 'score.setMeta', patch: { age: { rows: 4 } } }, { ...how, history: false })
    expect(main.undoSteps).toHaveLength(2)
    expect(main.snapshot.age).toBe(4)
  })

  it('goes on holding what its own open gesture holds when a remote’s step lands under it', () => {
    const main = new Arrangement()
    main.setAge(2)
    main.beginGesture()
    main.commit([stroke()], 'Paint stroke')
    const { remote, sent } = remoteOf(main)
    remote.commit([...remote.strokes, stroke({ id: 'b', startSec: 12, row: 4 })], 'Paint')
    land(main, 'r1', sent)
    // The loop comes round twice with the pointer still down.
    main.age()
    main.age()
    main.endGesture()
    // What the pointer holds sat both passes out. The remote's stroke is not in
    // that hand: it sat out the pass it was painted in and sank on the next.
    expect(rowsOf(main)).toEqual([
      ['a', 0],
      ['b', 6],
    ])
  })

  it('lets a stroke a remote painted or changed sit the next pass of age out', () => {
    const main = new Arrangement()
    main.setAge(2)
    main.commit([stroke(), stroke({ id: 'c', startSec: 20, row: 8 })], 'Paint')
    main.age()
    const { remote, sent } = remoteOf(main)
    remote.commit(
      [
        ...remote.strokes.map((item) => (item.id === 'a' ? { ...item, startSec: 5 } : item)),
        stroke({ id: 'b', startSec: 12, row: 4 }),
      ],
      'Paint',
    )
    land(main, 'r1', sent)

    main.age(1)
    expect(rowsOf(main)).toEqual([
      ['a', 0],
      ['c', 10],
      ['b', 4],
    ])
    // Left alone again, they go down with the rest.
    main.age(1)
    expect(rowsOf(main)).toEqual([
      ['a', 2],
      ['c', 12],
      ['b', 6],
    ])
  })

  describe('with the clips of strokes that aged away still in the piece', () => {
    const paint = (arrangement: Arrangement, id = 'c', startSec = 20) =>
      arrangement.commit([...arrangement.strokes, stroke({ id, startSec })], 'Paint')

    it('takes them out after a remote’s stroke, as its own entry of the same step', () => {
      const main = new Arrangement()
      main.adopt(agedAwayPiece())
      const { remote, sent } = remoteOf(main)
      paint(remote)

      const [result] = land(main, 'r1', sent)
      expect(ids(track(main.score, 7).clips)).toEqual(['b', 'c'])
      expect(main.score.meta?.beats).toEqual({ b: 24, c: 40 })
      // The remote hears its own edit back as it sent it, and the clearing out as the main station’s.
      expect(wire(result.entry!.op)).toEqual(sent[0].op)
      expect(result.settled.flatMap((entry) => flat(entry.op))).toEqual([
        { type: 'clip.remove', track: 'brush-7', id: 'a' },
        { type: 'score.setMeta', patch: { beats: { b: 24, c: 40 } } },
      ])
      for (const entry of result.settled) remote.applyForeign(wire(entry.op))
      expect(serializeScore(remote.score)).toBe(serializeScore(main.score))

      // One step, and one undo takes the stroke back and puts the clips back.
      expect(main.undoSteps).toHaveLength(1)
      expect(main.undoLabel).toBe('Paint')
      expect(main.undo()).toBe(true)
      expect(ids(track(main.score, 7).clips)).toEqual(['a', 'b'])
      expect(ids(main.strokes)).toEqual(['b'])
      expect(main.snapshot.canUndo).toBe(false)
      expect(main.redo()).toBe(true)
      expect(ids(track(main.score, 7).clips)).toEqual(['b', 'c'])
    })

    it('takes them out once when two remotes each paint a stroke', () => {
      const main = new Arrangement()
      main.adopt(agedAwayPiece())
      const one = remoteOf(main)
      const two = remoteOf(main)
      paint(one.remote, 'p', 8)
      paint(two.remote, 'q', 20)

      const [first] = land(main, 'one', one.sent)
      const [second] = land(main, 'two', two.sent, true)
      expect(ids(track(main.score, 7).clips)).toEqual(['p', 'b', 'q'])
      expect(main.score.meta?.beats).toEqual({ b: 24, p: 16, q: 40 })
      const removals = [first, second].flatMap((result) =>
        [...(result.entry ? [result.entry] : []), ...result.settled]
          .flatMap((entry) => flat(entry.op))
          .filter((op) => op.type === 'clip.remove'),
      )
      expect(removals).toEqual([{ type: 'clip.remove', track: 'brush-7', id: 'a' }])
    })

    it('leaves them for an edit that changed no stroke, and for one that is no step', () => {
      const main = new Arrangement()
      main.adopt(agedAwayPiece())
      const { remote, sent } = remoteOf(main)
      remote.setAge(2)
      const [result] = land(main, 'r1', sent.splice(0))
      expect(result.settled).toEqual([])
      expect(ids(track(main.score, 7).clips)).toEqual(['a', 'b'])

      paint(remote)
      const [unstepped] = land(
        main,
        'r1',
        sent.map((edit) => ({ ...edit, history: false, gesture: null })),
      )
      expect(unstepped.settled).toEqual([])
      expect(ids(track(main.score, 7).clips)).toEqual(['a', 'b', 'c'])
    })
  })

  it('cuts the next length of a held end from the piece as a remote’s edit left it', () => {
    const main = new Arrangement()
    main.commit([stroke(), stroke({ id: 'far', startSec: 28 })], 'Paint')
    main.beginGesture()
    main.setBars(8)
    expect(ids(main.strokes)).toEqual(['a'])
    const { remote, sent } = remoteOf(main)
    remote.commit([...remote.strokes, stroke({ id: 'b', startSec: 12 })], 'Paint')
    land(main, 'r1', sent)

    main.setBars(16)
    main.endGesture()
    expect(ids(main.strokes)).toContain('b')
  })

  it('throws what the document throws for an edit that no longer fits, and changes nothing', () => {
    const main = new Arrangement()
    main.commit([stroke(), stroke({ id: 'b', startSec: 12 })], 'Paint')
    const { remote, sent } = remoteOf(main)
    // The stroke is erased where the piece plays; the remote, a moment behind, moves it.
    main.commit(
      main.strokes.filter((item) => item.id !== 'a'),
      'Erase',
    )
    remote.commit(
      remote.strokes.map((item) => (item.id === 'a' ? { ...item, startSec: 5 } : item)),
      'Move',
    )
    expect(flat(sent[0].op).map((op) => op.type)).toContain('clip.update')

    const score = main.score
    const last = main.document.log.lastSeq
    const steps = main.undoSteps
    expect(() => land(main, 'r1', sent, true)).toThrow(ScoreOperationError)
    expect(main.score).toBe(score)
    expect(main.document.log.lastSeq).toBe(last)
    expect(main.undoSteps).toEqual(steps)
  })

  it('holds a fill a remote sent longer than it is: the edit lands as sent, and is put right for every station', () => {
    const fill = FACTORY_SAMPLES.find((sample) => sample.sound.number === 437)!
    const main = new Arrangement()
    main.commit(
      [stroke({ sampleId: fill.id, name: fill.name, url: fill.url, id: 'f', startSec: 2, offsetSec: 0, sourceDurationSec: 2, durationSec: 2, fadeInSec: 0, fadeOutSec: 0 }), stroke()],
      'Paint',
    )
    const last = main.document.log.lastSeq
    // As a remote of a build that repeats any sound would write its end pulled out: seven bars of the one bar.
    const result = main.applyFrom(
      'r1',
      { type: 'clip.update', track: `brush-${fill.id}`, id: 'f', patch: { durationSec: 14, loop: true, loopStartSec: 0, loopEndSec: 2 } },
      { history: true, gesture: 'step-1', label: 'Trim', beats: null, by: 'person', behind: false },
    )
    expect(result.entry).not.toBeNull()
    const held = main.strokes.find((each) => each.id === 'f')!
    expect(held).toMatchObject({ startSec: 2, durationSec: 2, sourceDurationSec: 2 })
    const clip = track(main.score, fill.id).clips.find((each) => each.id === 'f')!
    expect(clip.durationSec).toBe(2)
    expect(clip.loop ?? false).toBe(false)
    // What put it right is in the log after the edit, so it goes out to the remotes with it.
    expect(result.settled.length).toBeGreaterThan(0)
    expect(result.settled.map((entry) => entry.seq)).toEqual(main.document.log.since(result.entry!.seq).map((entry) => entry.seq))
    expect(main.document.log.since(last).length).toBeGreaterThan(1)
    // An edit that leaves no such stroke is followed by nothing, as before.
    const plain = main.applyFrom(
      'r1',
      { type: 'clip.update', track: 'brush-7', id: 'a', patch: { durationSec: 20, loop: true, loopStartSec: 1.5, loopEndSec: 10 } },
      { history: true, gesture: 'step-2', label: 'Trim', beats: null, by: 'person', behind: false },
    )
    expect(plain.settled).toEqual([])
    expect(main.strokes.find((each) => each.id === 'a')!.durationSec).toBe(20)
    // One undo takes the remote's step back, and the fill is one bar either way.
    main.undo()
    main.undo()
    expect(main.strokes.find((each) => each.id === 'f')!.durationSec).toBe(2)
    expect(track(main.score, fill.id).clips.find((each) => each.id === 'f')!.loop ?? false).toBe(false)
  })

  describe('when the remote made it on a piece older than the one that plays', () => {
    const p = stroke({
      id: 'p',
      startSec: 8,
      automation: [
        [0, 1],
        [1, 0.25],
      ],
    })
    const q = stroke({
      id: 'q',
      startSec: 20,
      automation: [
        [0, 0.5],
        [1, 1],
      ],
    })

    it('keeps both of two strokes painted at once of a sound new to the piece: its place is made once', () => {
      const main = new Arrangement()
      const one = remoteOf(main)
      const two = remoteOf(main)
      one.remote.commit([p], 'Paint')
      two.remote.commit([q], 'Paint')
      // Each remote made the sound its source, its track and its level lane, and neither had seen the other's.
      const made = (sent: readonly StationEdit[]) =>
        sent.flatMap(({ op }) => flat(op)).flatMap((op) => (/^(source|track|lane)\.add$/.test(op.type) ? [op.type] : []))
      expect(made(one.sent)).toEqual(['source.add', 'track.add', 'lane.add'])
      expect(made(two.sent)).toEqual(made(one.sent))

      land(main, 'one', one.sent)
      const landed = land(main, 'two', two.sent, true)
      expect(ids(main.strokes)).toEqual(['p', 'q'])
      expect(main.score.tracks.filter((candidate) => candidate.id === 'brush-7')).toHaveLength(1)
      expect(main.score.sources.filter((source) => source.id === main.score.sources[0].id)).toHaveLength(1)
      // What the second remote sent to give the sound its place had nothing left to do, and its stroke landed.
      expect(landed.some((result) => result.entry !== null)).toBe(true)
      const alone = new Arrangement()
      alone.commit([p, q], 'Paint')
      expect(lane(main.score, 7)?.breakpoints).toEqual(lane(alone.score, 7)?.breakpoints)
      expect(main.score.meta?.beats).toEqual(alone.score.meta?.beats)
    })

    it('keeps both of two strokes painted at once on one sound, each on its beat, under a level lane made of both', () => {
      const main = new Arrangement()
      main.commit([stroke()], 'Paint')
      const one = remoteOf(main)
      const two = remoteOf(main)
      one.remote.commit([...one.remote.strokes, p], 'Paint')
      two.remote.commit([...two.remote.strokes, q], 'Paint')

      const [first] = land(main, 'one', one.sent)
      const [second] = land(main, 'two', two.sent, true)
      expect(ids(main.strokes)).toEqual(['a', 'p', 'q'])
      expect(main.score.meta?.beats).toEqual({ a: 6, p: 16, q: 40 })
      // As if all three had been painted here.
      const alone = new Arrangement()
      alone.commit([stroke(), p, q], 'Paint')
      expect(lane(main.score, 7)?.breakpoints).toEqual(lane(alone.score, 7)?.breakpoints)
      expect(lane(main.score, 7)?.breakpoints.length).toBeGreaterThan(0)

      // The first was made on the piece as it stood: it went in as it came, and nothing had to be put right after it.
      expect(first.entry?.op).toEqual(one.sent[0].op)
      expect(first.settled).toEqual([])
      // The second went in with the beats of both, and what is derived from the strokes was written after it.
      expect(main.document.log.scoreAt(second.entry!.seq).meta?.beats).toEqual({ a: 6, p: 16, q: 40 })
      expect(second.settled.length).toBeGreaterThan(0)
      expect([second.entry!, ...second.settled].map((entry) => entry.seq)).toEqual(
        main.document.log.since(first.entry!.seq).map((entry) => entry.seq),
      )

      // Each remote ends on the same piece from what the main station wrote. The
      // first heard its own edit back as it sent it, and takes the rest as it comes.
      for (const entry of main.document.log.since(first.entry!.seq)) {
        one.remote.applyForeign(wire(entry.op))
      }
      expect(serializeScore(one.remote.score)).toBe(serializeScore(main.score))
      // The second did not, and is made again from the piece the main station holds.
      expect(wire(second.entry!.op)).not.toEqual(two.sent[0].op)
      two.remote.rebuild(parseScore(serializeScore(main.score)), [])
      expect(serializeScore(two.remote.score)).toBe(serializeScore(main.score))
    })

    it('skips the erasing of a stroke that is gone already and takes the rest of the edit', () => {
      const main = new Arrangement()
      main.commit([stroke(), stroke({ id: 'b', startSec: 12 })], 'Paint')
      const { remote, sent } = remoteOf(main)
      main.commit(
        main.strokes.filter((item) => item.id !== 'a'),
        'Erase',
      )
      remote.commit([], 'Erase')
      expect(sent[0].beats).toEqual({ set: {}, removed: ['a', 'b'] })

      const [result] = land(main, 'r1', sent, true)
      expect(main.strokes).toEqual([])
      expect(track(main.score, 7).clips).toEqual([])
      expect(Object.keys(main.score.meta?.beats ?? {})).toEqual([])
      const removed = flat(result.entry!.op).flatMap((op) => (op.type === 'clip.remove' ? [op.id] : []))
      expect(removed).toEqual(['b'])
    })

    it('has nothing to apply when all an edit did was erase what is gone', () => {
      const main = new Arrangement()
      main.commit([stroke()], 'Paint')
      const last = main.document.log.lastSeq
      const result = main.applyFrom(
        'r1',
        { type: 'clip.remove', track: 'brush-7', id: 'x' },
        { history: true, gesture: 'step-1', label: 'Erase', beats: null, by: 'person', behind: true },
      )
      expect(result.entry).toBeNull()
      expect(main.undoSteps).toHaveLength(1)
      expect(result.settled.map((entry) => entry.seq)).toEqual(
        main.document.log.since(last).map((entry) => entry.seq),
      )
    })
  })
})
