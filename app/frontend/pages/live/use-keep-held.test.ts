// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { KeepBuffer, KeepGhost } from '@/audio/keep-buffer'
import type { LiveEngine } from '@/audio/live-engine'
import { setPlayedLoop } from '@/audio/loop-brace'
import { takeSampleId } from '@/audio/takes'
import type { Arrangement } from './arrangement'
import { TAKE_ROWS } from './take-rows'
import { createSampleRegion, type SampleRegion } from './timeline-model'
import { KEEP_SOURCE_KEY, useKeep } from './use-keep'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

afterEach(cleanup)

type OnGhost = (ghosts: readonly KeepGhost[], keeping: number | null) => void

const peaks = { min: new Float32Array(2), max: new Float32Array(2) } as KeepGhost['peaks']

/** A section the buffer holds: `notes` notes struck in it. */
function ghost(section: number, startSec: number, durationSec: number, notes = 0, newest = false): KeepGhost {
  return {
    section,
    startSec,
    durationSec,
    peaks,
    notes: Array.from({ length: notes }, (_, index) => ({ pitch: 60 + index, startSec: index, durationSec: 0.5, gain: 0.8 })),
    newest,
  }
}

/** The hook on an engine whose buffers say what the test tells them to. */
async function keeping({
  source = 'keys',
  strokes = [] as readonly SampleRegion[],
  inputOn = false,
  recording = false,
  earlierSec = undefined as ((from: string) => number) | undefined,
} = {}) {
  let onGhost: OnGhost = () => {}
  let onInputGhost: OnGhost | null = null
  const phrase = (durationSec: number) => ({
    audio: { sampleRate: 48000, channels: [new Float32Array(4800).fill(0.5)] },
    durationSec,
    notes: [],
    layers: [{ startSec: 4, durationSec, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0 }],
  })
  const buffer = { clear: vi.fn(), windowSec: 32, keepAll: vi.fn(async () => [phrase(2)]), keep: vi.fn(async () => phrase(2)) }
  const inputBuffer = { clear: vi.fn(), windowSec: 32, keepAll: vi.fn(async () => [phrase(3)]), keep: vi.fn(async () => phrase(3)) }
  const engine = {
    setKeepSource: vi.fn(),
    holdKeepInput: vi.fn(),
    liveInputEnabled: inputOn,
    keepBuffer: async (options: { onGhost: OnGhost }) => {
      onGhost = options.onGhost
      return buffer as unknown as KeepBuffer
    },
    keepInputBuffer: vi.fn(async (options: { onGhost: OnGhost }) => {
      onInputGhost = options.onGhost
      return inputBuffer as unknown as KeepBuffer
    }),
    adoptSample: vi.fn(async (_id: number, audio: { channels: Float32Array[]; sampleRate: number }) => ({
      durationSec: audio.channels[0]!.length / audio.sampleRate,
      peaks: null,
      analysis: null,
    })),
  } as unknown as LiveEngine
  const engineRef = { current: engine as LiveEngine | null }
  const storage = { getItem: (key: string) => (key === KEEP_SOURCE_KEY ? source : null), setItem: vi.fn() }
  let renders = 0
  const commit = vi.fn()
  const onTake = vi.fn()
  // The numbers the takes have, as the page keeps them: one set, whatever is drawn again.
  const takeIds = { current: new Set<number>() }
  const hook = renderHook(
    ({ strokes, inputOn, recording }) => {
      renders += 1
      return useKeep({
        engineRef,
        started: true,
        arrangement: { strokes, commit } as unknown as Arrangement,
        storage,
        inputLatencySec: () => 0,
        inputOn,
        recording,
        takeIds,
        takesReady: async () => {},
        nextColour: 3,
        ensureSound: vi.fn(),
        onTake,
        pickBrush: vi.fn(),
        earlierSec,
      })
    },
    { initialProps: { strokes, inputOn, recording } },
  )
  // The buffer is made once audio has started.
  await act(async () => {})
  return {
    hook,
    engine: engine as unknown as {
      holdKeepInput: ReturnType<typeof vi.fn>
      keepInputBuffer: ReturnType<typeof vi.fn>
      adoptSample: ReturnType<typeof vi.fn>
    },
    buffer,
    inputBuffer,
    commit,
    onTake,
    takeIds,
    says: (ghosts: readonly KeepGhost[], keeping: number | null = null) => onGhost(ghosts, keeping),
    /** What the live input's own buffer says; throws while it has not been made. */
    inputSays: (ghosts: readonly KeepGhost[], keeping: number | null = null) => {
      if (!onInputGhost) throw new Error('The input has no buffer of its own yet.')
      onInputGhost(ghosts, keeping)
    },
    renders: () => renders,
  }
}

describe('what the keep buffer holds', () => {
  it('is kept in a store: the buffer says it again and again, and the page is not rendered for it', async () => {
    const { hook, says, renders } = await keeping()
    const keep = hook.result.current
    expect(keep.ghosts.get()).toEqual([])
    expect(keep.heldSec.get()).toBe(0)
    expect(keep.sections()).toEqual([])

    const before = renders()
    const heard = vi.fn()
    keep.ghosts.subscribe(heard)
    // A section grows as it is played, every 0.12 s.
    act(() => says([ghost(100, 4, 1, 1, true)]))
    act(() => says([ghost(100, 4, 1.12, 1, true)]))
    act(() => says([ghost(100, 4, 1.24, 2, true)]))
    expect(renders()).toBe(before)
    expect(heard).toHaveBeenCalledTimes(3)

    // Read at the moment it is asked for, as an agent's tool and the Keep button do.
    expect(keep.heldSec.get()).toBe(1.24)
    expect(keep.sections()).toEqual([{ from: 'keys', startSec: 4, durationSec: 1.24, notes: 2, newest: true }])
    expect(keep.ghosts.get()).toMatchObject([
      { key: 'keys-100-0', section: 100, from: 'keys', colour: 3, row: 0, rows: TAKE_ROWS, startSec: 4, durationSec: 1.24, pitches: [60, 61], newest: true, landing: false },
    ])
  })

  it('works the ghosts out once for each thing the buffer says, and marks the one being kept', async () => {
    const { hook, says } = await keeping()
    const { ghosts, heldSec } = hook.result.current
    act(() => says([ghost(100, 4, 2), ghost(200, 10, 3, 0, true)]))
    const drawn = ghosts.get()
    expect(ghosts.get()).toBe(drawn)
    expect(heldSec.get()).toBe(5)
    expect(drawn.map((piece) => piece.landing)).toEqual([false, false])

    act(() => says([ghost(100, 4, 2), ghost(200, 10, 3, 0, true)], 100))
    expect(ghosts.get()).not.toBe(drawn)
    expect(ghosts.get().map((piece) => piece.landing)).toEqual([true, false])
  })

  it('lays the ghosts clear of the strokes on the field, as they are by then', async () => {
    const { hook, says } = await keeping()
    act(() => says([ghost(100, 4, 2)]))
    const before = hook.result.current.ghosts
    expect(before.get()[0]!.row).toBe(0)

    // A stroke painted where the section would land: the section is drawn a line down.
    const stroke = createSampleRegion({ id: 'a', sampleId: 1, name: 'pad', startSec: 3, durationSec: 6, row: 0, rows: TAKE_ROWS })
    hook.rerender({ strokes: [stroke], inputOn: false, recording: false })
    expect(hook.result.current.ghosts).not.toBe(before)
    expect(hook.result.current.ghosts.get()[0]!.row).toBe(TAKE_ROWS)
    // The same store under it: what listened before still hears the buffer.
    const heard = vi.fn()
    before.subscribe(heard)
    act(() => says([ghost(100, 4, 2.12)]))
    expect(heard).toHaveBeenCalledTimes(1)
    expect(hook.result.current.ghosts.get()[0]!.durationSec).toBe(2.12)
  })

  it('draws nothing on the field for a channel that is folded into a brush, and still counts what Keep would keep', async () => {
    const { hook, says } = await keeping({ source: 'mix' })
    act(() => says([ghost(100, 0, 12)]))
    expect(hook.result.current.ghosts.get()).toEqual([])
    expect(hook.result.current.heldSec.get()).toBe(12)
    expect(hook.result.current.sections()).toHaveLength(1)
  })

  it('lets go of what it held when the session is replaced', async () => {
    const { hook, buffer, says } = await keeping()
    act(() => says([ghost(100, 4, 2)]))
    const heard = vi.fn()
    hook.result.current.heldSec.subscribe(heard)
    act(() => hook.result.current.clear())
    expect(buffer.clear).toHaveBeenCalledTimes(1)
    expect(heard).toHaveBeenCalledTimes(1)
    expect(hook.result.current.heldSec.get()).toBe(0)
    expect(hook.result.current.ghosts.get()).toEqual([])
    expect(hook.result.current.sections()).toEqual([])
  })

  it('finds the section drawn at a time from what the buffer holds by then', async () => {
    const { hook, says } = await keeping()
    act(() => says([ghost(100, 4, 2)]))
    // Nothing is drawn at 20 s: it says so, and keeps nothing.
    let outcome: Awaited<ReturnType<typeof hook.result.current.keepAt>> | undefined
    await act(async () => {
      outcome = await hook.result.current.keepAt(20)
    })
    expect(outcome).toEqual({ kept: false, reason: 'No section of what was played is drawn at 20.0 s.' })
  })
})

describe('everything played', () => {
  it('gives the live input a buffer of its own once the input is on, and not before', async () => {
    const { hook, engine } = await keeping({ source: 'played' })
    expect(engine.keepInputBuffer).not.toHaveBeenCalled()
    hook.rerender({ strokes: [], inputOn: true, recording: false })
    await act(async () => {})
    expect(engine.keepInputBuffer).toHaveBeenCalledTimes(1)
  })

  it('leaves the input to the one buffer while Keep listens to one channel', async () => {
    const { engine } = await keeping({ source: 'keys', inputOn: true })
    expect(engine.keepInputBuffer).not.toHaveBeenCalled()
  })

  it('holds the input in that same buffer when it is the only thing listened to', async () => {
    const { hook, engine, inputBuffer, inputSays } = await keeping({ source: 'input', inputOn: true })
    expect(engine.keepInputBuffer).toHaveBeenCalledTimes(1)
    act(() => inputSays([ghost(100, 4, 2, 0, true)]))
    expect(hook.result.current.sections()).toEqual([
      { from: 'input', startSec: 4, durationSec: 2, notes: 0, newest: true },
    ])
    await act(async () => {
      await hook.result.current.keep(100, 'input')
    })
    expect(inputBuffer.keep).toHaveBeenCalledExactlyOnceWith(100)
  })

  it('draws the keys and the input side by side, each section named by its channel', async () => {
    const { hook, says, inputSays } = await keeping({ source: 'played', inputOn: true })
    // Both begin on the same frame of the audio clock.
    act(() => says([ghost(100, 4, 2, 3)]))
    act(() => inputSays([ghost(100, 4.5, 3, 0, true)], 100))
    const keep = hook.result.current
    expect(keep.heldSec.get()).toBe(5)
    expect(keep.sections()).toEqual([
      { from: 'keys', startSec: 4, durationSec: 2, notes: 3, newest: false },
      { from: 'input', startSec: 4.5, durationSec: 3, notes: 0, newest: true },
    ])
    expect(keep.ghosts.get().map((piece) => [piece.from, piece.section, piece.row, piece.landing])).toEqual([
      ['keys', 100, 0, false],
      ['input', 100, TAKE_ROWS, true],
    ])
    // The keys go on saying what they hold: the input's sections stay.
    act(() => says([ghost(100, 4, 2.12, 3)]))
    expect(keep.ghosts.get()).toHaveLength(2)
  })

  it('keeps the notes of a take of the keys with it, and what the fingers did on them', async () => {
    const { hook, buffer, onTake } = await keeping()
    const fingers = { bend: [[0, 0], [0.3, 1]] } as const
    const phrase = await buffer.keep()
    buffer.keepAll.mockResolvedValue([{ ...phrase, notes: [{ pitch: 60, startSec: 0.5, durationSec: 1, gain: 0.6, fingers }] }] as never)
    await act(async () => void (await hook.result.current.keep()))
    expect(onTake.mock.calls[0]![0].notes).toEqual([{ note: 60, atSec: 0.5, durSec: 1, gain: 0.6, fingers }])
  })

  it('keeps everything from both, the keys as Keys and the input as Input, in one step', async () => {
    const { hook, buffer, inputBuffer, commit, onTake } = await keeping({ source: 'played', inputOn: true })
    let outcome: Awaited<ReturnType<typeof hook.result.current.keep>> | undefined
    await act(async () => {
      outcome = await hook.result.current.keep()
    })
    expect(buffer.keepAll).toHaveBeenCalledTimes(1)
    expect(inputBuffer.keepAll).toHaveBeenCalledTimes(1)
    expect(outcome?.kept && outcome.takes.map((take) => take.name)).toEqual(['Keys 1', 'Input 2'])
    expect(onTake).toHaveBeenCalledTimes(2)
    expect(commit).toHaveBeenCalledTimes(1)
    const [laid] = commit.mock.calls[0]! as [SampleRegion[]]
    // The same stretch of the loop: the input's stroke lies a line under the keys'.
    expect(laid.map((stroke) => [stroke.name, stroke.row])).toEqual([
      ['Keys 1', 0],
      ['Input 2', TAKE_ROWS],
    ])
  })

  it('keeps the pressed section from the buffer of the channel it was played on', async () => {
    const { hook, buffer, inputBuffer, says, inputSays } = await keeping({ source: 'played', inputOn: true })
    act(() => says([ghost(100, 4, 2, 3)]))
    act(() => inputSays([ghost(100, 4.5, 3)]))
    await act(async () => {
      await hook.result.current.keep(100, 'input')
    })
    expect(inputBuffer.keep).toHaveBeenCalledExactlyOnceWith(100)
    expect(buffer.keep).not.toHaveBeenCalled()
    // And by time, of the channel that is named.
    await act(async () => {
      await hook.result.current.keepAt(5, 'keys')
    })
    expect(buffer.keep).toHaveBeenCalledExactlyOnceWith(100)
  })

  it('keeps the keys alone while the input has never been on', async () => {
    const { hook, inputBuffer } = await keeping({ source: 'played' })
    let outcome: Awaited<ReturnType<typeof hook.result.current.keep>> | undefined
    await act(async () => {
      outcome = await hook.result.current.keep()
    })
    expect(inputBuffer.keepAll).not.toHaveBeenCalled()
    expect(outcome?.kept && outcome.takes.map((take) => take.name)).toEqual(['Keys 1'])
  })

  it('holds the input out of Keep while a take is being recorded, and lets it back in after', async () => {
    const { hook, engine } = await keeping({ source: 'played', inputOn: true })
    expect(engine.holdKeepInput).toHaveBeenLastCalledWith(false)
    hook.rerender({ strokes: [], inputOn: true, recording: true })
    expect(engine.holdKeepInput).toHaveBeenLastCalledWith(true)
    hook.rerender({ strokes: [], inputOn: true, recording: false })
    expect(engine.holdKeepInput).toHaveBeenLastCalledWith(false)
  })

  it('lets go of both buffers when the session is replaced', async () => {
    const { hook, buffer, inputBuffer, says, inputSays } = await keeping({ source: 'played', inputOn: true })
    act(() => says([ghost(100, 4, 2)]))
    act(() => inputSays([ghost(300, 9, 2)]))
    act(() => hook.result.current.clear())
    expect(buffer.clear).toHaveBeenCalledTimes(1)
    expect(inputBuffer.clear).toHaveBeenCalledTimes(1)
    expect(hook.result.current.sections()).toEqual([])
  })
})

describe('the number of a take that Keep could not make', () => {
  it('goes back when the audio would not load, as a recorded layer\'s does: the next take is the first', async () => {
    const { hook, engine, onTake, takeIds } = await keeping()
    engine.adoptSample.mockRejectedValueOnce(new Error('Out of memory'))
    let outcome: Awaited<ReturnType<typeof hook.result.current.keep>> | undefined
    await act(async () => {
      outcome = await hook.result.current.keep()
    })
    expect(outcome).toEqual({ kept: false, reason: 'Out of memory' })
    expect(onTake).not.toHaveBeenCalled()
    expect([...takeIds.current]).toEqual([])
    await act(async () => {
      outcome = await hook.result.current.keep()
    })
    expect(outcome?.kept && outcome.takes.map((take) => take.name)).toEqual(['Keys 1'])
    expect([...takeIds.current]).toEqual([takeSampleId(1)])
  })

  it('goes back when the session is replaced while the audio loads', async () => {
    const { hook, engine, onTake, takeIds } = await keeping()
    engine.adoptSample.mockImplementationOnce(async () => {
      // New is pressed while the engine reads what was played.
      hook.result.current.clear()
      return { durationSec: 0.1, peaks: null, analysis: null }
    })
    let outcome: Awaited<ReturnType<typeof hook.result.current.keep>> | undefined
    await act(async () => {
      outcome = await hook.result.current.keep()
    })
    expect(outcome).toEqual({ kept: false, reason: 'The session was replaced, so nothing was kept.' })
    expect(onTake).not.toHaveBeenCalled()
    expect([...takeIds.current]).toEqual([])
  })

  it('stays with a take that was made, though a later one of the same Keep was not', async () => {
    const { hook, engine, onTake, takeIds } = await keeping({ source: 'played', inputOn: true })
    engine.adoptSample.mockResolvedValueOnce({ durationSec: 0.1, peaks: null, analysis: null })
    engine.adoptSample.mockRejectedValueOnce(new Error('Out of memory'))
    await act(async () => {
      await hook.result.current.keep()
    })
    expect(onTake).toHaveBeenCalledTimes(1)
    expect([...takeIds.current]).toEqual([takeSampleId(1)])
  })
})

describe('what the engine holds of a kept take', () => {
  /** A phrase heard on two channels, as the keys are. */
  const heard = (left: Float32Array, right: Float32Array) => ({
    audio: { sampleRate: 48000, channels: [left, right] },
    durationSec: 2,
    notes: [],
    layers: [{ startSec: 4, durationSec: 2, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0 }],
  })

  it('is the take as it is stored, so its strokes sound in this session as they will after a reload', async () => {
    const { hook, engine, buffer, onTake } = await keeping()
    // Both sides the same sample for sample: such a take is stored as one channel, and a stroke
    // off the middle is panned by another law for one channel than for two.
    const side = new Float32Array(4800).fill(0.5)
    buffer.keepAll.mockResolvedValueOnce([heard(side, Float32Array.from(side))] as never)
    await act(async () => {
      await hook.result.current.keep()
    })
    const held = engine.adoptSample.mock.calls[0][1] as { channels: Float32Array[] }
    expect(held.channels).toHaveLength(1)
    expect(held).toBe(onTake.mock.calls[0][1])
  })

  it('is both channels of a take whose sides differ', async () => {
    const { hook, engine, buffer, onTake } = await keeping()
    buffer.keepAll.mockResolvedValueOnce([heard(new Float32Array(4800).fill(0.5), new Float32Array(4800).fill(0.25))] as never)
    await act(async () => {
      await hook.result.current.keep()
    })
    const held = engine.adoptSample.mock.calls[0][1] as { channels: Float32Array[] }
    expect(held.channels).toHaveLength(2)
    expect(held).toBe(onTake.mock.calls[0][1])
  })
})

describe('a Keep that is not the plain one', () => {
  it('keeps only the channels it names', async () => {
    const { hook, buffer, inputBuffer, commit } = await keeping({ source: 'played', inputOn: true })
    await act(async () => {
      await hook.result.current.keep(undefined, undefined, { only: ['input'] })
    })
    expect(buffer.keepAll).not.toHaveBeenCalled()
    expect(inputBuffer.keepAll).toHaveBeenCalledTimes(1)
    expect((commit.mock.calls[0]![0] as SampleRegion[]).map((stroke) => stroke.name)).toEqual(['Input 1'])
    await act(async () => {
      await hook.result.current.keep(undefined, undefined, { only: ['keys'] })
    })
    expect(buffer.keepAll).toHaveBeenCalledTimes(1)
    expect(inputBuffer.keepAll).toHaveBeenCalledTimes(1)
  })

  it('makes of a section what it is told to, under the name it is given, and drops one there is nothing to make of', async () => {
    const { hook, engine, commit } = await keeping({ source: 'played', inputOn: true })
    let outcome: Awaited<ReturnType<typeof hook.result.current.keep>> | undefined
    await act(async () => {
      outcome = await hook.result.current.keep(undefined, undefined, {
        shape: (phrase, from) =>
          from === 'keys'
            ? null
            : {
                ...phrase,
                audio: { sampleRate: 48000, channels: [new Float32Array(9600).fill(0.25)] },
                durationSec: 0.2,
                layers: [{ startSec: 3.5, durationSec: 0.2, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0 }],
              },
        label: () => 'Hits',
      })
    })
    expect(outcome).toMatchObject({ kept: true, takes: [{ name: 'Hits 1', durationSec: 0.2 }] })
    expect(engine.adoptSample).toHaveBeenCalledTimes(1)
    const [stroke] = commit.mock.calls[0]![0] as SampleRegion[]
    expect(stroke).toMatchObject({ name: 'Hits 1', startSec: 3.5, durationSec: 0.2 })
  })

  it('says what it was told to say when nothing is left to keep', async () => {
    const { hook, commit } = await keeping({ source: 'played' })
    let outcome: Awaited<ReturnType<typeof hook.result.current.keep>> | undefined
    await act(async () => {
      outcome = await hook.result.current.keep(undefined, undefined, {
        shape: () => null,
        nothing: (window) => `No hits were heard in the last ${window} seconds.`,
      })
    })
    expect(outcome).toEqual({ kept: false, reason: 'No hits were heard in the last 32 seconds.' })
    expect(commit).not.toHaveBeenCalled()
    expect(hook.result.current.note?.text).toBe('No hits were heard in the last 32 seconds.')
  })

  it('lands a channel earlier than it sounded where the page says so, and no further than the start of the field', async () => {
    const early = await keeping({ source: 'played', inputOn: true, earlierSec: (from) => (from === 'keys' ? 0.09 : 0) })
    await act(async () => {
      await early.hook.result.current.keep()
    })
    const strokes = early.commit.mock.calls[0]![0] as SampleRegion[]
    expect(strokes.map((stroke) => [stroke.name, +stroke.startSec.toFixed(3)])).toEqual([
      ['Keys 1', 3.91],
      ['Input 2', 4],
    ])
    const far = await keeping({ source: 'keys', earlierSec: () => 9 })
    await act(async () => {
      await far.hook.result.current.keep()
    })
    expect((far.commit.mock.calls[0]![0] as SampleRegion[])[0]!.startSec).toBe(0)
  })
})

// The buffers count with the transport, from the start of the loop that plays. Under a loop brace that is the
// brace's start (`audio/loop-brace.ts`), and what they say comes onto the field that much further along.
describe('under a loop brace', () => {
  afterEach(() => setPlayedLoop(null))

  it('lays a kept section on the piece\'s timeline: the brace\'s start further on than where the buffer heard it in the loop', async () => {
    setPlayedLoop({ startSec: 8, endSec: 16 })
    const { hook, commit } = await keeping({ source: 'played', inputOn: true })
    await act(async () => {
      await hook.result.current.keep()
    })
    // The buffers hand over 2 s and 3 s of playing, each heard 4 s into the loop.
    const laid = commit.mock.calls[0]![0] as SampleRegion[]
    expect(laid.map((stroke) => [stroke.name, stroke.startSec, stroke.durationSec])).toEqual([
      ['Keys 1', 12, 2],
      ['Input 2', 12, 3],
    ])
  })

  it('cuts a kept section off at the brace\'s end, and lands one no earlier than the brace\'s start', async () => {
    // The brace ends a second after the section starts on the piece.
    setPlayedLoop({ startSec: 8, endSec: 13 })
    const short = await keeping({ source: 'keys' })
    await act(async () => {
      await short.hook.result.current.keep()
    })
    expect((short.commit.mock.calls[0]![0] as SampleRegion[])[0]).toMatchObject({ startSec: 12, durationSec: 1 })
    // Moved earlier than it sounded by more than it has room for: as far as the brace's start, not the piece's.
    const far = await keeping({ source: 'keys', earlierSec: () => 9 })
    await act(async () => {
      await far.hook.result.current.keep()
    })
    expect((far.commit.mock.calls[0]![0] as SampleRegion[])[0]!.startSec).toBe(8)
  })

  it('draws what the buffers hold where it would land on the piece, and finds a section by a time on the piece', async () => {
    setPlayedLoop({ startSec: 8, endSec: 16 })
    const { hook, buffer, says, inputSays } = await keeping({ source: 'played', inputOn: true })
    act(() => says([ghost(100, 1, 2, 1, true)]))
    act(() => inputSays([ghost(300, 5, 2)]))
    expect(hook.result.current.ghosts.get().map((piece) => [piece.from, piece.startSec, piece.durationSec])).toEqual([
      ['keys', 9, 2],
      ['input', 13, 2],
    ])
    expect(hook.result.current.sections().map((section) => [section.from, section.startSec])).toEqual([
      ['keys', 9],
      ['input', 13],
    ])
    // 10 s on the piece is in the section the keys played a second into the brace; 2 s is before the brace, where nothing is drawn.
    let outcome: Awaited<ReturnType<typeof hook.result.current.keepAt>> | undefined
    await act(async () => {
      outcome = await hook.result.current.keepAt(2)
    })
    expect(outcome).toMatchObject({ kept: false })
    expect(buffer.keep).not.toHaveBeenCalled()
    await act(async () => {
      await hook.result.current.keepAt(10, 'keys')
    })
    expect(buffer.keep).toHaveBeenCalledExactlyOnceWith(100)
  })
})
