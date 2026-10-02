// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { KeepBuffer, KeepGhost } from '@/audio/keep-buffer'
import type { LiveEngine } from '@/audio/live-engine'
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

/** The hook on an engine whose buffer says what the test tells it to. */
async function keeping({ source = 'keys', strokes = [] as readonly SampleRegion[] } = {}) {
  let onGhost: OnGhost = () => {}
  const buffer = { clear: vi.fn() } as unknown as KeepBuffer
  const engine = {
    setKeepSource: vi.fn(),
    keepBuffer: async (options: { onGhost: OnGhost }) => {
      onGhost = options.onGhost
      return buffer
    },
  } as unknown as LiveEngine
  const engineRef = { current: engine as LiveEngine | null }
  const storage = { getItem: (key: string) => (key === KEEP_SOURCE_KEY ? source : null), setItem: vi.fn() }
  let renders = 0
  const hook = renderHook(
    ({ strokes }) => {
      renders += 1
      return useKeep({
        engineRef,
        started: true,
        arrangement: { strokes, commit: vi.fn() } as unknown as Arrangement,
        storage,
        inputLatencySec: () => 0,
        takeIds: { current: new Set<number>() },
        takesReady: async () => {},
        nextColour: 3,
        ensureSound: vi.fn(),
        onTake: vi.fn(),
        pickBrush: vi.fn(),
      })
    },
    { initialProps: { strokes } },
  )
  // The buffer is made once audio has started.
  await act(async () => {})
  return { hook, buffer, says: (ghosts: readonly KeepGhost[], keeping: number | null = null) => onGhost(ghosts, keeping), renders: () => renders }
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
    expect(keep.sections()).toEqual([{ startSec: 4, durationSec: 1.24, notes: 2, newest: true }])
    expect(keep.ghosts.get()).toMatchObject([
      { key: '100-0', section: 100, colour: 3, row: 0, rows: TAKE_ROWS, startSec: 4, durationSec: 1.24, pitches: [60, 61], newest: true, landing: false },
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
    hook.rerender({ strokes: [stroke] })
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
