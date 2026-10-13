// The loop brace in the graph: the engine is handed the piece as its brace has
// it (`pages/live/played-piece.ts`) beside the arrangement's own document, as
// the page hands it. When the stretch of the piece the loop comes round on
// becomes another, the transport stays where it was on the piece's timeline,
// the Keep buffers let go of what was played against the loop before, and
// `wholePiece` says the piece itself for whatever renders a file. Built like
// `live-engine.test.ts`: the library's recording mocks with the real
// engine.wasm and plate-reverb.wasm.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import { asAudioContext, createMockContext, type MockAudioContext } from '@kieranklaassen/live-mix/testing'
import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'

import { standInFor } from '@/agent/testing-engine'
import { Arrangement } from '@/pages/live/arrangement'
import { playedDocumentOf } from '@/pages/live/played-piece'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'

import { MASTER_LIMITER } from './arrangement-score'
import { LOOP_LENGTH_SEC, type LiveEngine } from './live-engine'
import { playedLoop, setPlayedLoop } from './loop-brace'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('./take-recorder-processor?worker&url', () => ({ default: '/take-recorder.js' }))

const here = dirname(fileURLToPath(import.meta.url))
let engineModule: WebAssembly.Module
let plateModule: WebAssembly.Module

const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(name, options) as unknown as AudioWorkletNode

beforeAll(async () => {
  engineModule = await WebAssembly.compile(await readFile(join(here, 'engine.wasm')))
  plateModule = await WebAssembly.compile(
    await readFile(join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm')),
  )
})

const engines: LiveEngine[] = []

afterEach(async () => {
  for (const live of engines.splice(0)) await live.close()
  // The loop that plays is the module's own: the next test starts on the whole piece.
  setPlayedLoop(null)
})

/** A stroke of a 10 s sound that keeps time: 4 s long, entering the sound at its start, unless told otherwise. */
function stroke(id: string, startSec: number, overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec, sourceDurationSec: 10 }),
    id,
    durationSec: 4,
    ...overrides,
  }
}

const BRACE = { startSec: 8, endSec: 12 }
const takeDevices = { createNode: mockNodeFactory }

/** The page's piece, played under its brace: one stroke across the brace's start, one inside it, one far outside. */
function piece(): Arrangement {
  const arrangement = new Arrangement(undefined, { bracePlays: true })
  arrangement.commit([stroke('a', 6), stroke('b', 9, { durationSec: 1 }), stroke('c', 20)], 'Paint')
  return arrangement
}

/** The engine as the page builds it: the arrangement's document, and the piece as its brace has it to play. `whole` leaves that out. */
async function build(arrangement: Arrangement, whole = false) {
  const { LiveEngine } = await import('./live-engine')
  const ctx = createMockContext({ sampleRate: 48000 })
  const live = await LiveEngine.create(
    asAudioContext(ctx) as AudioContext,
    {
      instrument: { wasm: engineModule, createNode: mockNodeFactory },
      plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
      // Every arrangement has the master's limiter, and node cannot load its module.
      register: (devices) => standInFor(devices, MASTER_LIMITER),
      ...(whole ? {} : { played: playedDocumentOf(arrangement) }),
    },
    arrangement.document,
  )
  engines.push(live)
  await live.whenRendered()
  return { ctx, live, transport: live.engine.transport }
}

/** The strokes of the one sound as the graph has them. */
function inGraph(live: LiveEngine) {
  return (live.brushTrack(7)?.track.clips.all() ?? []).map((clip) => [clip.id, clip.startSec, clip.durationSec, clip.offsetSec ?? 0])
}

/** Where the transport is, to the microsecond: a fold and a subtraction leave float dust. */
const at = (live: LiveEngine) => Math.round(live.engine.transport.position().positionSec * 1e6) / 1e6

describe('LiveEngine, the piece it plays under a loop brace', () => {
  it('plays the piece as it stands while its loop is the whole of it, and has no other piece to say', async () => {
    const { live, transport } = await build(piece())
    expect(live.wholePiece).toBeNull()
    expect(transport.loop).toEqual({ enabled: true, lengthSec: LOOP_LENGTH_SEC })
    expect(inGraph(live)).toEqual([
      ['a', 6, 4, 0],
      ['b', 9, 1, 0],
      ['c', 20, 4, 0],
    ])
  })

  it('plays the piece its brace leaves, on a loop as long as the brace, and says the piece itself for a file', async () => {
    const arrangement = piece()
    const { live, transport } = await build(arrangement)
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    expect(transport.loop).toEqual({ enabled: true, lengthSec: 4 })
    // The strokes cut at the brace's two ends and laid from 0; the one outside it is not in the graph.
    expect(inGraph(live)).toEqual([
      ['a', 0, 2, 2],
      ['b', 1, 1, 0],
    ])
    // The piece's own score: every stroke whole, where it was painted, on the loop of the whole piece.
    expect(live.wholePiece).toBe(arrangement.document.score)
    expect(live.wholePiece?.transport.loop.lengthSec).toBe(LOOP_LENGTH_SEC)
    expect(live.document).toBe(arrangement.document)

    // One undo takes the brace back: the graph is the piece as it stands again.
    arrangement.undo()
    await live.whenRendered()
    expect(live.wholePiece).toBeNull()
    expect(transport.loop).toEqual({ enabled: true, lengthSec: LOOP_LENGTH_SEC })
    expect(inGraph(live).map(([id]) => id)).toEqual(['a', 'b', 'c'])
  })

  it('opens on a piece saved with a brace already playing it', async () => {
    const saved = piece()
    saved.loopAround(8, 12)
    const arrangement = new Arrangement(saved.document.score, { bracePlays: true })
    expect(playedLoop()).toEqual(BRACE)
    const { live, transport } = await build(arrangement)
    expect(transport.loop).toEqual({ enabled: true, lengthSec: 4 })
    expect(inGraph(live).map(([id]) => id)).toEqual(['a', 'b'])
    expect(live.wholePiece).toBe(arrangement.document.score)
  })

  it('has no other piece to say while a brace waits with the loop off: the timeline plays through', async () => {
    const arrangement = piece()
    const { live, transport } = await build(arrangement)
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    arrangement.setLoopEnabled(false)
    await live.whenRendered()
    expect(arrangement.brace).toEqual(BRACE)
    expect(live.wholePiece).toBeNull()
    expect(transport.loop).toEqual({ enabled: false, lengthSec: LOOP_LENGTH_SEC })
    expect(inGraph(live).map(([id]) => id)).toEqual(['a', 'b', 'c'])
    arrangement.setLoopEnabled(true)
    await live.whenRendered()
    expect(live.wholePiece).toBe(arrangement.document.score)
    expect(transport.loop).toEqual({ enabled: true, lengthSec: 4 })
  })

  it('plays the piece whole, whatever its brace, where it is handed the arrangement alone', async () => {
    const arrangement = piece()
    const { live, transport } = await build(arrangement, true)
    transport.seek(9.5)
    const sought = vi.spyOn(transport, 'seek')
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    expect(live.wholePiece).toBeNull()
    expect(transport.loop).toEqual({ enabled: true, lengthSec: LOOP_LENGTH_SEC })
    expect(inGraph(live).map(([id]) => id)).toEqual(['a', 'b', 'c'])
    expect(sought).not.toHaveBeenCalled()
    expect(at(live)).toBe(9.5)
  })
})

describe('LiveEngine, the playhead when the loop becomes another stretch of the piece', () => {
  it('stays where it is on the piece when a brace comes around it while it plays', async () => {
    const arrangement = piece()
    const { ctx, live, transport } = await build(arrangement)
    transport.seek(9.5)
    transport.start()
    const sought = vi.spyOn(transport, 'seek')
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    // 9.5 s on the piece is a second and a half into a brace that starts at 8 s.
    expect(sought).toHaveBeenCalledTimes(1)
    expect(sought.mock.calls[0]![0]).toBeCloseTo(1.5, 9)
    expect(at(live)).toBe(1.5)
    expect(transport.state).toBe('playing')
    expect(transport.loop.lengthSec).toBe(4)

    // And from wherever the audio clock has carried it by the time the brace moves.
    ctx.currentTime += 1.25
    const onPiece = BRACE.startSec + transport.position().positionSec
    expect(onPiece).toBeGreaterThan(10)
    expect(onPiece).toBeLessThan(11)
    arrangement.loopAround(9, 13)
    await live.whenRendered()
    expect(sought.mock.calls.at(-1)![0]).toBeCloseTo(onPiece - 9, 9)
    expect(transport.state).toBe('playing')
  })

  it('stays where it is on the piece while it stands, too', async () => {
    const arrangement = piece()
    const { live, transport } = await build(arrangement)
    // 10 s, in a brace of 3 s from 8 s: folded into the new loop alone it would be 1 s, a second early.
    transport.seek(10)
    arrangement.loopAround(8, 11)
    await live.whenRendered()
    expect(at(live)).toBe(2)
    expect(transport.state).toBe('stopped')
  })

  it('goes to the brace\'s start when the brace comes and it is outside it', async () => {
    const arrangement = piece()
    const { live, transport } = await build(arrangement)
    transport.seek(20)
    transport.start()
    const sought = vi.spyOn(transport, 'seek')
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    expect(sought).toHaveBeenCalledExactlyOnceWith(0)
    expect(at(live)).toBe(0)

    // Before the brace is as much outside it as after: 3 s on the piece is not 3 s into the brace.
    arrangement.loopWhole()
    await live.whenRendered()
    transport.seek(3)
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    expect(at(live)).toBe(0)
  })

  it('stays where it is on the piece when the brace is taken off, by a double-click or by undo', async () => {
    const arrangement = piece()
    const { live, transport } = await build(arrangement)
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    transport.seek(2.5)
    transport.start()
    arrangement.loopWhole()
    await live.whenRendered()
    // Two and a half seconds into the brace was 10.5 s on the piece.
    expect(at(live)).toBe(10.5)
    expect(transport.loop.lengthSec).toBe(LOOP_LENGTH_SEC)
    expect(transport.state).toBe('playing')

    // Undo brings the brace back, around where the playhead is; redo takes it off again.
    arrangement.undo()
    await live.whenRendered()
    expect(arrangement.brace).toEqual(BRACE)
    expect(at(live)).toBe(2.5)
    arrangement.redo()
    await live.whenRendered()
    expect(at(live)).toBe(10.5)
  })

  it('stays in a brace that moves while it is still inside, and goes to the start of one that left it behind', async () => {
    const arrangement = piece()
    const { live, transport } = await build(arrangement)
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    transport.seek(3)
    // 11 s on the piece: a second into a brace from 10 to 14 s.
    arrangement.loopAround(10, 14)
    await live.whenRendered()
    expect(at(live)).toBe(1)
    arrangement.loopAround(20, 24)
    await live.whenRendered()
    expect(at(live)).toBe(0)
  })

  it('keeps the place it had on the piece through two changes the graph took as one', async () => {
    const arrangement = piece()
    const { live, transport } = await build(arrangement)
    transport.seek(11)
    // A brace, and another before the graph has the first: the transport still counted in the whole piece.
    arrangement.loopAround(8, 12)
    arrangement.loopAround(10, 14)
    await live.whenRendered()
    expect(transport.loop.lengthSec).toBe(4)
    expect(at(live)).toBe(1)

    // A brace put on and taken straight back leaves the playhead where it was.
    arrangement.loopAround(20, 24)
    arrangement.undo()
    await live.whenRendered()
    expect(arrangement.brace).toEqual({ startSec: 10, endSec: 14 })
    expect(at(live)).toBe(1)
  })

  it('stays where it is on the piece when the loop is switched off under a brace, and comes back into the brace when it is on again', async () => {
    const arrangement = piece()
    const { live, transport } = await build(arrangement)
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    transport.seek(1.5)
    arrangement.setLoopEnabled(false)
    await live.whenRendered()
    // The timeline plays through from end to end: 9.5 s of it.
    expect(transport.loop).toEqual({ enabled: false, lengthSec: LOOP_LENGTH_SEC })
    expect(at(live)).toBe(9.5)
    arrangement.setLoopEnabled(true)
    await live.whenRendered()
    expect(at(live)).toBe(1.5)
    // Outside the brace when the loop comes on, it goes to the brace's start.
    arrangement.setLoopEnabled(false)
    await live.whenRendered()
    transport.seek(20)
    arrangement.setLoopEnabled(true)
    await live.whenRendered()
    expect(at(live)).toBe(0)
  })

  it('is not moved by an edit that leaves the loop the stretch it was', async () => {
    const arrangement = piece()
    const { live, transport } = await build(arrangement)
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    transport.seek(2.5)
    const sought = vi.spyOn(transport, 'seek')
    // A stroke painted outside the brace, and the brace asked for again where it is.
    arrangement.commit([...arrangement.strokes, stroke('d', 26)], 'Paint')
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    expect(sought).not.toHaveBeenCalled()
    expect(at(live)).toBe(2.5)
  })
})

describe('LiveEngine, what Keep holds when the loop becomes another', () => {
  it('lets go of what both buffers hold: it was played against the loop that was', async () => {
    const arrangement = piece()
    const { live } = await build(arrangement)
    const keys = await live.keepBuffer({}, takeDevices)
    const input = await live.keepInputBuffer({}, takeDevices)
    const told = [vi.spyOn(keys, 'anotherLoop'), vi.spyOn(input, 'anotherLoop')]
    const cleared = [vi.spyOn(keys, 'clear'), vi.spyOn(input, 'clear')]

    arrangement.loopAround(8, 12)
    await live.whenRendered()
    for (const each of [...told, ...cleared]) expect(each).toHaveBeenCalledTimes(1)
    // Moved, and taken off: each is another loop.
    arrangement.loopAround(10, 14)
    await live.whenRendered()
    arrangement.loopWhole()
    await live.whenRendered()
    for (const each of [...told, ...cleared]) expect(each).toHaveBeenCalledTimes(3)
  })

  it('leaves a buffer that is held as it is, and clears the other', async () => {
    const arrangement = piece()
    const { live } = await build(arrangement)
    const keys = await live.keepBuffer({}, takeDevices)
    const input = await live.keepInputBuffer({}, takeDevices)
    // A take is being recorded from the input: its buffer hears nothing, and holds nothing to let go of.
    input.hold(true)
    const cleared = { keys: vi.spyOn(keys, 'clear'), input: vi.spyOn(input, 'clear') }
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    expect(cleared.keys).toHaveBeenCalledTimes(1)
    expect(cleared.input).not.toHaveBeenCalled()
  })

  it('holds what it has through an edit that leaves the loop the stretch it was', async () => {
    const arrangement = piece()
    const { live } = await build(arrangement)
    arrangement.loopAround(8, 12)
    await live.whenRendered()
    const keys = await live.keepBuffer({}, takeDevices)
    const told = vi.spyOn(keys, 'anotherLoop')
    arrangement.commit([...arrangement.strokes, stroke('d', 9, { row: 6 })], 'Paint')
    await live.whenRendered()
    expect(told).not.toHaveBeenCalled()
  })
})
