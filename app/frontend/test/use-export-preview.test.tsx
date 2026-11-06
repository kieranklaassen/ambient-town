// @vitest-environment jsdom
//
// The loop the page renders for an agent's preview (render_audio_preview):
// the exported loop as the panel would export it, with the panel's passes and
// whatever its shape, of the whole mix or of one sound's channel, and nothing
// of the export changed by it. The render is a stand-in that says what it was
// asked.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { BounceOptions, Rendered } from '@/audio/bounce'
import { NO_NOTES } from '@/audio/bounce-notes'
import type { LiveEngine } from '@/audio/live-engine'
import { LOSSY_PEAK_CEILING_DB } from '@/audio/loudness'
import type { ExportResult } from '@/pages/live/export-file'
import { DEFAULT_EXPORT_SETTINGS, type ExportSettings } from '@/pages/live/export-settings'
import { NO_FAULTS } from '@/pages/live/sample-faults'
import { useExport } from '@/pages/live/use-export'

const bounce = vi.hoisted(() => ({ asked: [] as unknown[] }))

vi.mock('@/audio/bounce', async (actual) => ({
  ...(await actual<typeof import('@/audio/bounce')>()),
  renderBounce: vi.fn(async (_live: unknown, options: unknown) => {
    bounce.asked.push(options)
    return { passes: (options as BounceOptions).passes } as unknown as Rendered
  }),
}))

beforeEach(() => {
  bounce.asked.length = 0
})
afterEach(cleanup)

function mount(settings: ExportSettings, engine: LiveEngine | null = {} as LiveEngine) {
  const exports: { done: () => void }[] = []
  const run = vi.fn(
    () =>
      new Promise<ExportResult>((_resolve, reject) => {
        exports.push({ done: () => reject(new Error('stopped')) })
      }),
  )
  const save = vi.fn()
  const ready = vi.fn(async () => {})
  const hook = renderHook(() =>
    useExport({
      engineRef: { current: engine },
      settings,
      notes: () => NO_NOTES,
      faults: NO_FAULTS,
      ready,
      run,
      save,
    }),
  )
  return { hook, page: () => hook.result.current, run, save, ready, exports }
}

const asked = () => bounce.asked as BounceOptions[]

describe('the loop the page renders for a preview', () => {
  it('is the exported loop with the panel’s passes, whatever the panel’s shape, of the whole mix', async () => {
    const { page, ready } = mount({ ...DEFAULT_EXPORT_SETTINGS, shape: 'fade-out', passes: 3 })
    const rendered = await page().previewLoop()
    expect(rendered.passes).toBe(3)
    expect(asked()).toHaveLength(1)
    expect(asked()[0]).toMatchObject({ passes: 3, shape: 'loop', notes: NO_NOTES })
    expect(asked()[0].channelOf).toBeUndefined()
    expect(asked()[0].ceilingDb).toBeUndefined()
    expect(ready).toHaveBeenCalledTimes(1)
  })

  it('is one sound’s channel when asked for one', async () => {
    const { page } = mount(DEFAULT_EXPORT_SETTINGS)
    await page().previewLoop({ soundId: 7 })
    expect(asked()[0]).toMatchObject({ shape: 'loop', channelOf: 7 })
  })

  it('is held under the ceiling an export of the loop is held under when the panel writes an MP3', async () => {
    const { page } = mount({ ...DEFAULT_EXPORT_SETTINGS, format: 'both' })
    await page().previewLoop()
    expect(asked()[0].ceilingDb).toBe(LOSSY_PEAK_CEILING_DB)
  })

  it('changes nothing of the export: no file, no line, nothing saved and nothing running', async () => {
    const { page, run, save } = mount(DEFAULT_EXPORT_SETTINGS)
    await act(async () => {
      await page().previewLoop()
    })
    expect(page().exporting).toBe(false)
    expect(page().result).toBeNull()
    expect(page().note).toBeNull()
    expect(run).not.toHaveBeenCalled()
    expect(save).not.toHaveBeenCalled()
  })

  it('is refused while an export renders, and without the sound on', async () => {
    const { page, exports } = mount(DEFAULT_EXPORT_SETTINGS)
    act(() => {
      void page()
        .exportAudio()
        .catch(() => {})
    })
    await expect(page().previewLoop()).rejects.toThrow('An export is rendering')
    expect(asked()).toHaveLength(0)
    await act(async () => exports[0]?.done())

    const off = mount(DEFAULT_EXPORT_SETTINGS, null)
    await expect(off.page().previewLoop()).rejects.toThrow('The audio engine is not there yet.')
  })
})
