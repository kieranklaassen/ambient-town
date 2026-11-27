// @vitest-environment jsdom
//
// The presets of a style as the page asks for them (`pages/live/visual-presets.ts`), where they cannot be fetched at
// first, as on a line that dropped.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

const here = vi.hoisted(() => ({ fails: false, loaded: false }))

vi.mock('@kieranklaassen/live-mix/visuals', async (original) => {
  const visuals = await original<typeof import('@kieranklaassen/live-mix/visuals')>()
  return {
    ...visuals,
    loadVisualPresets: (kind: string) => {
      if (here.fails) return Promise.reject(new Error('no line'))
      here.loaded = true
      return visuals.loadVisualPresets(kind)
    },
    visualPresetsNow: (kind: string) => (here.loaded ? visuals.visualPresetsNow(kind) : here.fails ? [] : undefined),
    visualPresetNow: (kind: string, id: string) => (here.loaded ? visuals.visualPresetNow(kind, id) : here.fails ? null : undefined),
  }
})

const { loadVisualPresets } = await vi.importActual<typeof import('@kieranklaassen/live-mix/visuals')>('@kieranklaassen/live-mix/visuals')
const { useStylePresets, withPreset } = await import('@/pages/live/visual-presets')
const [melted] = await loadVisualPresets('melt')

beforeEach(() => {
  here.fails = true
  here.loaded = false
  vi.useFakeTimers()
})
afterEach(() => {
  cleanup()
  vi.useRealTimers()
})

describe('presets that could not be fetched', () => {
  it('are chosen all the same: the id and the variation are kept', async () => {
    const then = vi.fn()
    withPreset('melt', melted.id, melted.variation, then)
    await act(async () => {})
    expect(then).toHaveBeenCalledOnce()
    expect(then.mock.calls[0][0]).toMatchObject({ id: melted.id, name: melted.name, variation: melted.variation })
  })

  it('are not said to be none, and are asked for again', async () => {
    const { result } = renderHook(() => useStylePresets('melt'))
    await act(async () => {})
    expect(result.current).toBeNull()
    here.fails = false
    await act(async () => {
      await vi.advanceTimersByTimeAsync(7000)
    })
    expect(result.current?.[0].id).toBe(melted.id)
  })

  it('are none for a style of a later version once that was asked', async () => {
    here.fails = false
    const { result } = renderHook(() => useStylePresets('of-a-later-day'))
    await act(async () => {
      await vi.advanceTimersByTimeAsync(1)
    })
    expect(result.current).toEqual([])
    const then = vi.fn()
    withPreset('melt', 'of-a-later-day', 0, then)
    await act(async () => {})
    expect(then).toHaveBeenCalledWith(null)
  })
})
