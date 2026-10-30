// @vitest-environment jsdom
//
// Merge as the page makes it (`use-stroke-merge.ts`): the render is stood in
// for, since what is checked here is what is written to the piece and when
// nothing is. What a merge comes to is in `stroke-merge.test.ts`, the render
// in `audio/merge-render.test.ts`.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { LoadedSample, PlanarAudio } from '@kieranklaassen/live-mix'

import type { LiveEngine } from '@/audio/live-engine'
import type { renderMerge } from '@/audio/merge-render'
import { takeNumber, takeSampleId, takeUrl } from '@/audio/takes'

import { Arrangement } from './arrangement'
import { MERGE_NEEDS_TWO } from './stroke-merge'
import { effectiveFades } from './timeline-clips'
import { createSampleRegion, type SampleRegion } from './timeline-model'
import { MERGE_BUSY, MERGE_MOVED, MERGE_NO_AUDIO, useStrokeMerge, type StrokeMergeOutcome } from './use-stroke-merge'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

afterEach(cleanup)

const RAIN = 7
const WIND = 9
const NAMES: Record<number, string> = { [RAIN]: 'Rain', [WIND]: 'Wind' }

/** A stroke of four seconds on row 6, two rows tall, unless `extra` says otherwise. */
function stroke(sampleId: number, id: string, startSec: number, extra: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId, name: NAMES[sampleId], url: `/${sampleId}.wav`, startSec, sourceDurationSec: 10, row: 6 }),
    id,
    durationSec: 4,
    ...extra,
  }
}

function piece(strokes: readonly SampleRegion[]): Arrangement {
  const arrangement = new Arrangement()
  for (const sampleId of new Set(strokes.map((each) => each.sampleId))) {
    arrangement.ensureSound({ sampleId, name: NAMES[sampleId], url: `/${sampleId}.wav`, colour: 1 })
  }
  arrangement.commit(strokes, 'Paint')
  return arrangement
}

/** A render the test lets finish when it chooses: what it was asked for, and the audio it then gives. */
function heldRender() {
  const asked: Parameters<typeof renderMerge>[1][] = []
  let finish: (audio: PlanarAudio) => void = () => {}
  let fail: (failure: Error) => void = () => {}
  const render: typeof renderMerge = (_engine, options) => {
    asked.push(options)
    return new Promise<PlanarAudio>((resolve, reject) => {
      finish = resolve
      fail = reject
    })
  }
  return {
    render,
    asked,
    /** Eight seconds of two channels, or what the test gives. */
    finish: (audio: PlanarAudio = { sampleRate: 100, channels: [new Float32Array(800), new Float32Array(800)] }) => finish(audio),
    fail: (failure: Error) => fail(failure),
  }
}

function setup(strokes: readonly SampleRegion[], { audio = true, adopt }: { audio?: boolean; adopt?: () => Promise<LoadedSample> } = {}) {
  const arrangement = piece(strokes)
  const adopted: number[] = []
  const forgotten: number[] = []
  const engine = {
    sample: () => ({ buffer: { numberOfChannels: 2 } }),
    adoptSample: (sampleId: number, given: PlanarAudio) => {
      adopted.push(sampleId)
      if (adopt) return adopt()
      return Promise.resolve({ durationSec: given.channels[0].length / given.sampleRate } as LoadedSample)
    },
    forgetSample: (sampleId: number) => void forgotten.push(sampleId),
    capturePluginState: () => Promise.resolve(0),
  } as unknown as LiveEngine
  const held = heldRender()
  const takeIds = { current: new Set<number>() }
  const onTake = vi.fn()
  const ensureSound = vi.fn((sampleId: number, name: string, url: string) =>
    arrangement.ensureSound({ sampleId, name, url, colour: 1 }),
  )
  const hook = renderHook(() =>
    useStrokeMerge({
      engineRef: { current: audio ? engine : null },
      arrangement,
      takeIds,
      takesReady: () => Promise.resolve(),
      ensureSound,
      onTake,
      render: held.render,
    }),
  )
  /** Asks for a merge and leaves the render waiting. */
  const ask = (ids: readonly string[]) => {
    let outcome: Promise<StrokeMergeOutcome> = Promise.resolve({ merged: false, reason: 'not asked' })
    act(() => {
      outcome = hook.result.current.merge(ids)
    })
    return outcome
  }
  /** Lets the render finish and waits for what the merge came to. */
  const done = async (outcome: Promise<StrokeMergeOutcome>, give?: PlanarAudio) => {
    let came!: StrokeMergeOutcome
    await act(async () => {
      held.finish(give)
      came = await outcome
    })
    return came
  }
  return { arrangement, hook, held, takeIds, onTake, ensureSound, adopted, forgotten, ask, done }
}

const TWO = [stroke(RAIN, 'a', 0), stroke(RAIN, 'b', 4)]
const ids = (arrangement: Arrangement) => arrangement.strokes.map((each) => each.id)

describe('useStrokeMerge', () => {
  it('renders the strokes, keeps the render as a take, and puts one stroke of it where they were, as one undo step', async () => {
    const { arrangement, hook, held, takeIds, onTake, ensureSound, adopted, forgotten, ask, done } = setup(TWO)
    const before = arrangement.undoSteps
    const outcome = ask(['a', 'b'])
    expect(hook.result.current.merging).toBe(true)
    // Asked for the two strokes' eight seconds; one sound on one line, so nothing rings on past them.
    expect(held.asked).toHaveLength(1)
    expect(held.asked[0]).toMatchObject({ spanSec: 8, tail: false, mono: false })
    // Nothing is written while the render is out.
    expect(ids(arrangement)).toEqual(['a', 'b'])

    const came = await done(outcome)
    expect(hook.result.current.merging).toBe(false)
    if (!came.merged) throw new Error(came.reason)
    const sampleId = takeSampleId(1)
    expect(adopted).toEqual([sampleId])
    expect([...takeIds.current]).toEqual([sampleId])
    expect(came).toMatchObject({ parts: 2, left: 0, place: 'kept', channel: 'joined', back: 0, over: false })
    expect(came.note).toMatch(/Merged 1/)
    expect(arrangement.strokes).toEqual([came.stroke])
    expect(came.stroke).toMatchObject({
      sampleId,
      name: 'Merged 1',
      url: takeUrl(sampleId),
      startSec: 0,
      durationSec: 8,
      row: 6,
      rows: 2,
    })
    // The page is told of the take once, with its audio: it lists it, keeps it and draws it.
    expect(onTake).toHaveBeenCalledTimes(1)
    expect(onTake.mock.calls[0][0]).toMatchObject({ id: sampleId, name: 'Merged 1', durationSec: 8, channelCount: 2, sampleRate: 100 })
    expect(ensureSound).toHaveBeenCalledExactlyOnceWith(sampleId, 'Merged 1', takeUrl(sampleId))

    // One step: undo gives back the two strokes, and redo the merged one.
    expect(arrangement.undoSteps).toHaveLength(before.length + 1)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes).toEqual(TWO)
    // Undo leaves the take, as it leaves a recorded one: its number stays taken and its audio is not let go,
    // since redo puts back a stroke that plays it.
    expect([...takeIds.current]).toEqual([sampleId])
    expect(forgotten).toEqual([])
    expect(arrangement.redo()).toBe(true)
    expect(ids(arrangement)).toEqual([came.stroke.id])
    expect(arrangement.strokes[0].sampleId).toBe(sampleId)
  })

  it('takes the next number that is free for its take', async () => {
    const { takeIds, ask, done } = setup(TWO)
    takeIds.current.add(takeSampleId(4))
    const came = await done(ask(['a', 'b']))
    if (!came.merged) throw new Error(came.reason)
    expect(takeNumber(came.stroke.sampleId)).toBe(5)
    expect(came.stroke.name).toBe('Merged 5')
  })

  it('leaves a muted stroke of the selection where it is, and says how many were left', async () => {
    const { arrangement, ask, done } = setup([...TWO, stroke(RAIN, 'm', 12, { muted: true })])
    const came = await done(ask(['a', 'b', 'm']))
    if (!came.merged) throw new Error(came.reason)
    expect(came).toMatchObject({ parts: 2, left: 1 })
    expect(ids(arrangement)).toEqual(['m', came.stroke.id])
  })

  it('merges nothing, and renders nothing, of fewer than two strokes that sound', async () => {
    const { arrangement, hook, held, ask } = setup(TWO)
    expect(await ask(['a'])).toEqual({ merged: false, reason: MERGE_NEEDS_TWO })
    expect(await ask(['a', 'gone'])).toEqual({ merged: false, reason: MERGE_NEEDS_TWO })
    expect(held.asked).toHaveLength(0)
    expect(hook.result.current.merging).toBe(false)
    expect(ids(arrangement)).toEqual(['a', 'b'])
  })

  it('says so before the audio has started', async () => {
    const { held, ask } = setup(TWO, { audio: false })
    expect(await ask(['a', 'b'])).toEqual({ merged: false, reason: MERGE_NO_AUDIO })
    expect(held.asked).toHaveLength(0)
  })

  it('makes one merge at a time: a second ask while the first renders is told to wait, and the first is made', async () => {
    const { arrangement, held, ask, done } = setup([...TWO, stroke(WIND, 'c', 12), stroke(WIND, 'd', 16)])
    const first = ask(['a', 'b'])
    expect(await ask(['c', 'd'])).toEqual({ merged: false, reason: MERGE_BUSY })
    expect(held.asked).toHaveLength(1)
    const came = await done(first)
    expect(came.merged).toBe(true)
    expect(arrangement.strokes).toHaveLength(3)
    // And it is free again.
    const second = ask(['c', 'd'])
    expect(held.asked).toHaveLength(2)
    expect((await done(second)).merged).toBe(true)
    expect(arrangement.strokes).toHaveLength(2)
  })

  it('writes nothing where one of the strokes changed while they were rendered, and makes no take of it', async () => {
    const { arrangement, takeIds, onTake, adopted, ask, done } = setup(TWO)
    const outcome = ask(['a', 'b'])
    const moved = arrangement.strokes.map((each) => (each.id === 'b' ? { ...each, startSec: 5 } : each))
    act(() => arrangement.commit(moved, 'Edit stroke'))
    expect(await done(outcome)).toEqual({ merged: false, reason: MERGE_MOVED })
    expect(arrangement.strokes).toEqual(moved)
    expect(adopted).toEqual([])
    expect([...takeIds.current]).toEqual([])
    expect(onTake).not.toHaveBeenCalled()
  })

  it('writes nothing where one of the strokes was taken off the field meanwhile', async () => {
    const { arrangement, onTake, ask, done } = setup([...TWO, stroke(WIND, 'c', 20)])
    const outcome = ask(['a', 'b'])
    act(() => arrangement.commit(arrangement.strokes.filter((each) => each.id !== 'a'), 'Delete stroke'))
    expect(await done(outcome)).toEqual({ merged: false, reason: MERGE_MOVED })
    expect(ids(arrangement)).toEqual(['b', 'c'])
    expect(onTake).not.toHaveBeenCalled()
  })

  it('is made all the same where a stroke that is no part of it changed meanwhile, and that stroke stays as it was left', async () => {
    const { arrangement, ask, done } = setup([...TWO, stroke(WIND, 'c', 20)])
    const outcome = ask(['a', 'b'])
    act(() =>
      arrangement.commit(
        arrangement.strokes.map((each) => (each.id === 'c' ? { ...each, startSec: 24 } : each)),
        'Edit stroke',
      ),
    )
    const came = await done(outcome)
    if (!came.merged) throw new Error(came.reason)
    expect(arrangement.strokes.find((each) => each.id === 'c')?.startSec).toBe(24)
    expect(ids(arrangement)).toEqual(['c', came.stroke.id])
  })

  it('writes nothing where the depth of the field was turned meanwhile: the parts no longer sound as they were rendered', async () => {
    // Two lines of a flat field: the place stays live, and each part was rendered with no place.
    const flat = setup([stroke(RAIN, 'a', 0, { row: 2 }), stroke(RAIN, 'b', 4, { row: 10 })])
    flat.arrangement.setDepth(0)
    const outcome = flat.ask(['a', 'b'])
    expect(flat.held.asked).toHaveLength(1)
    act(() => flat.arrangement.setDepth(1))
    expect(await flat.done(outcome)).toEqual({ merged: false, reason: MERGE_MOVED })
    expect(ids(flat.arrangement)).toEqual(['a', 'b'])
    expect(flat.onTake).not.toHaveBeenCalled()
  })

  it('writes nothing where the channel the take was to join was merged into another meanwhile', async () => {
    const { arrangement, onTake, ask, done } = setup([...TWO, stroke(WIND, 'c', 20, { row: 12 })])
    const outcome = ask(['a', 'b'])
    act(() => void arrangement.mergeChannel(RAIN, WIND))
    expect(await done(outcome)).toEqual({ merged: false, reason: MERGE_MOVED })
    expect(ids(arrangement)).toEqual(['a', 'b', 'c'])
    expect(onTake).not.toHaveBeenCalled()
  })

  it('writes nothing where a level line was drawn meanwhile on a stroke of the sound that lies over the parts', async () => {
    const { arrangement, ask, done } = setup([...TWO, stroke(RAIN, 'x', 1, { row: 12 })])
    const outcome = ask(['a', 'b'])
    act(() =>
      arrangement.commit(
        arrangement.strokes.map((each) => (each.id === 'x' ? { ...each, automation: [[0, 0.5], [1, 0.5]] as SampleRegion['automation'] } : each)),
        'Draw level',
      ),
    )
    expect(await done(outcome)).toEqual({ merged: false, reason: MERGE_MOVED })
    expect(ids(arrangement)).toEqual(['a', 'b', 'x'])
  })

  it('is an undo step of its own when it lands under a drag of another stroke: the drag goes on after it', async () => {
    const { arrangement, ask, done } = setup([...TWO, stroke(WIND, 'c', 20, { row: 12 })])
    const move = (startSec: number) =>
      arrangement.commit(
        arrangement.strokes.map((each) => (each.id === 'c' ? { ...each, startSec } : each)),
        'Edit stroke',
      )
    const where = () => arrangement.strokes.find((each) => each.id === 'c')?.startSec
    const outcome = ask(['a', 'b'])
    // The pointer comes down on `c` while the two are rendered, and has moved it once when the render is back.
    act(() => {
      arrangement.beginGesture()
      move(22)
    })
    const came = await done(outcome)
    if (!came.merged) throw new Error(came.reason)
    // The drag goes on, and ends.
    act(() => {
      move(24)
      arrangement.endGesture()
    })
    expect(where()).toBe(24)
    expect(ids(arrangement)).toEqual(['c', came.stroke.id])

    // Undo takes back the rest of the drag, then the merge by itself, then the first of the drag.
    expect(arrangement.undo()).toBe(true)
    expect(where()).toBe(22)
    expect(ids(arrangement)).toEqual(['c', came.stroke.id])
    expect(arrangement.undo()).toBe(true)
    expect(where()).toBe(22)
    expect([...ids(arrangement)].sort()).toEqual(['a', 'b', 'c'])
    expect(arrangement.undo()).toBe(true)
    expect(where()).toBe(20)
  })

  it('writes nothing to another piece that took the field meanwhile', async () => {
    const { arrangement, onTake, ask, done } = setup(TWO)
    const outcome = ask(['a', 'b'])
    act(() => arrangement.replace())
    expect(await done(outcome)).toEqual({ merged: false, reason: MERGE_MOVED })
    expect(arrangement.strokes).toEqual([])
    expect(onTake).not.toHaveBeenCalled()
  })

  it('gives the take its number back, and lets go of its audio, where the strokes changed while the take was read in', async () => {
    let read: (loaded: LoadedSample) => void = () => {}
    const { arrangement, takeIds, onTake, adopted, forgotten, held, ask } = setup(TWO, {
      adopt: () => new Promise<LoadedSample>((resolve) => (read = resolve)),
    })
    const outcome = ask(['a', 'b'])
    await act(async () => {
      held.finish()
      // Past the render and the takes' list: the take is being read in.
      await Promise.resolve()
      await Promise.resolve()
      await Promise.resolve()
    })
    expect(adopted).toEqual([takeSampleId(1)])
    expect([...takeIds.current]).toEqual([takeSampleId(1)])
    act(() => arrangement.commit(arrangement.strokes.map((each) => (each.id === 'a' ? { ...each, muted: true } : each)), 'Mute stroke'))
    let came!: StrokeMergeOutcome
    await act(async () => {
      read({ durationSec: 8 } as LoadedSample)
      came = await outcome
    })
    expect(came).toEqual({ merged: false, reason: MERGE_MOVED })
    expect([...takeIds.current]).toEqual([])
    expect(forgotten).toEqual([takeSampleId(1)])
    expect(onTake).not.toHaveBeenCalled()
    expect(ids(arrangement)).toEqual(['a', 'b'])
  })

  it('gives the number back where the take cannot be read in, and says what went wrong', async () => {
    const { arrangement, hook, takeIds, ask, done } = setup(TWO, { adopt: () => Promise.reject(new Error('no room for it')) })
    expect(await done(ask(['a', 'b']))).toEqual({ merged: false, reason: 'no room for it' })
    expect([...takeIds.current]).toEqual([])
    expect(hook.result.current.merging).toBe(false)
    expect(ids(arrangement)).toEqual(['a', 'b'])
  })

  it('says what went wrong with a render that fails, writes nothing, and is free for the next', async () => {
    const { arrangement, hook, held, adopted, ask, done } = setup(TWO)
    const outcome = ask(['a', 'b'])
    let came!: StrokeMergeOutcome
    await act(async () => {
      held.fail(new Error('the render ran out of memory'))
      came = await outcome
    })
    expect(came).toEqual({ merged: false, reason: 'the render ran out of memory' })
    expect(adopted).toEqual([])
    expect(hook.result.current.merging).toBe(false)
    expect(ids(arrangement)).toEqual(['a', 'b'])
    expect((await done(ask(['a', 'b']))).merged).toBe(true)
  })

  it('writes into a stroke that stays the fade it had from one that is merged, and watches that stroke too', async () => {
    // `c` lies over the end of `b` on their row: the field cross-fades the two.
    const three = [...TWO, stroke(WIND, 'c', 7)]
    const first = setup(three)
    const crossfade = effectiveFades(first.arrangement.strokes).get('c')?.fadeInSec ?? 0
    expect(crossfade).toBeGreaterThan(0)
    expect(first.arrangement.strokes.find((each) => each.id === 'c')?.fadeInSec).toBe(0)
    const came = await first.done(first.ask(['a', 'b']))
    if (!came.merged) throw new Error(came.reason)
    // The fade is now `c`'s own, so it sounds as it did beside a stroke that has gone.
    expect(first.arrangement.strokes.find((each) => each.id === 'c')?.fadeInSec).toBeCloseTo(crossfade, 9)

    // And where `c` changes while the two are rendered, the fade worked out for it is no longer its fade.
    const second = setup(three)
    const outcome = second.ask(['a', 'b'])
    act(() =>
      second.arrangement.commit(
        second.arrangement.strokes.map((each) => (each.id === 'c' ? { ...each, startSec: 6 } : each)),
        'Edit stroke',
      ),
    )
    expect(await second.done(outcome)).toEqual({ merged: false, reason: MERGE_MOVED })
  })
})
