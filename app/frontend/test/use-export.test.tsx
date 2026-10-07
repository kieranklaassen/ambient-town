// @vitest-environment jsdom
//
// The page's export as its hook runs it: one render at a time, the files it
// keeps for the panel, the line the header shows, and what is left of an
// export once another piece has taken the field. The render here is a
// stand-in that ends when the test says so.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { NO_NOTES } from '@/audio/bounce-notes'
import type { LiveEngine } from '@/audio/live-engine'
import type { ExportResult } from '@/pages/live/export-file'
import { DEFAULT_EXPORT_SETTINGS, type ExportSettings } from '@/pages/live/export-settings'
import { NO_FAULTS } from '@/pages/live/sample-faults'
import { useExport } from '@/pages/live/use-export'

afterEach(cleanup)

/** The wave a render is measured to have: 120 heights. */
const WAVE = Array.from({ length: 120 }, (_, point) => point % 101)

/** What a render of twelve seconds leaves: one file per kind asked for. */
function written(settings: ExportSettings): ExportResult {
  const kinds = settings.format === 'both' ? (['wav', 'mp3'] as const) : ([settings.format] as const)
  return {
    files: kinds.map((format) => ({ format, name: `piece.${format}`, blob: new Blob(['sound']) })),
    settings,
    durationSec: 12,
    fadeInLayers: 0,
    peak: 0.5,
    truePeak: 0.5,
    integratedLufs: -20,
    wave: WAVE,
    tookMs: 100,
    at: new Date(2026, 9, 5, 7, 12),
    silentNote: null,
    listenNote: null,
  }
}

interface Asked {
  settings: ExportSettings
  done: () => void
  fail: (error: Error) => void
}

/** The hook over an engine that is there, with renders that wait to be told how they end. */
function mount(engine: LiveEngine | null = {} as LiveEngine) {
  const asked: Asked[] = []
  const run = vi.fn(
    (_live: LiveEngine, settings: ExportSettings) =>
      new Promise<ExportResult>((resolve, reject) => {
        asked.push({ settings, done: () => resolve(written(settings)), fail: reject })
      }),
  )
  const save = vi.fn()
  const engineRef = { current: engine }
  const hook = renderHook(() =>
    useExport({
      engineRef,
      settings: DEFAULT_EXPORT_SETTINGS,
      notes: () => NO_NOTES,
      faults: NO_FAULTS,
      run,
      save,
    }),
  )
  return { asked, run, save, hook, page: () => hook.result.current }
}

describe('the page’s export', () => {
  it('renders the piece as the panel is set, hands the files to the browser and keeps them for the panel', async () => {
    const { asked, run, save, page } = mount()
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio()
    })
    expect(run).toHaveBeenCalledTimes(1)
    expect(asked[0].settings).toEqual(DEFAULT_EXPORT_SETTINGS)
    expect(page().exporting).toBe(true)
    expect(page().progress).toMatchObject({ phase: 'rendering', fraction: 0 })
    expect(page().startedAt).not.toBeNull()

    await act(async () => {
      asked[0].done()
      await exported
    })
    expect(save.mock.calls.map(([, name]) => name)).toEqual(['piece.wav'])
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav'])
    expect(page().note).toEqual({ kind: 'done', text: 'Saved piece.wav (0:12)' })
    expect(page()).toMatchObject({ exporting: false, progress: null, startedAt: null })
  })

  it('exports as it is told to, whatever the panel is set to', async () => {
    const { asked, save, page } = mount()
    const both: ExportSettings = { ...DEFAULT_EXPORT_SETTINGS, format: 'both', shape: 'loop', passes: 2 }
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio(both)
    })
    await act(async () => {
      asked[0].done()
      await exported
    })
    expect(asked[0].settings).toEqual(both)
    expect(save.mock.calls.map(([, name]) => name)).toEqual(['piece.wav', 'piece.mp3'])
    expect(page().note?.text).toBe('Saved piece.wav and piece.mp3 (0:12)')
  })

  it('says why an export stopped, and keeps no files of it or of the one before', async () => {
    const { asked, save, page } = mount()
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio()
    })
    await act(async () => {
      asked[0].done()
      await exported
    })
    act(() => {
      exported = page().exportAudio()
    })
    // The line about the one before goes as the next begins.
    expect(page().note).toBeNull()
    await act(async () => {
      asked[1].fail(new Error('Rain is still loading.'))
      await exported
    })
    expect(save).toHaveBeenCalledTimes(1)
    expect(page().result).toBeNull()
    expect(page().note).toEqual({ kind: 'error', text: 'Rain is still loading.' })
    expect(page().exporting).toBe(false)
  })

  it('does nothing while the sound is off', async () => {
    const { run, page } = mount(null)
    await act(async () => {
      await page().exportAudio()
    })
    expect(run).not.toHaveBeenCalled()
    expect(page().note).toBeNull()
    await expect(page().renderForUpload()).rejects.toThrow('The sound is off: start it to render the piece.')
  })

  it('renders for an upload as the panel is set, keeps the file in the panel and saves nothing', async () => {
    const { asked, save, page } = mount()
    let rendered: Promise<unknown> = Promise.resolve()
    act(() => {
      rendered = page().renderForUpload()
    })
    await act(async () => {
      asked[0].done()
      await rendered
    })
    await expect(rendered).resolves.toMatchObject({ name: 'piece.wav', durationSec: 12, peak: 0.5 })
    expect(save).not.toHaveBeenCalled()
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav'])
    expect(page().note).toBeNull()
  })

  it('renders for an upload in the format it is asked for, whatever the panel is set to', async () => {
    const { asked, save, page } = mount()
    // The panel is set to a WAV: what is published is an MP3 all the same.
    let rendered: Promise<unknown> = Promise.resolve()
    act(() => {
      rendered = page().renderForUpload('mp3')
    })
    await act(async () => {
      asked[0].done()
      await rendered
    })
    expect(asked[0].settings).toEqual({ ...DEFAULT_EXPORT_SETTINGS, format: 'mp3' })
    await expect(rendered).resolves.toMatchObject({ name: 'piece.mp3', durationSec: 12, peak: 0.5, wave: WAVE })
    expect(save).not.toHaveBeenCalled()
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.mp3'])

    // Asked for nothing, it is the panel's own: the SoundCloud side's.
    act(() => {
      rendered = page().renderForUpload()
    })
    await act(async () => {
      asked[1].done()
      await rendered
    })
    expect(asked[1].settings).toEqual(DEFAULT_EXPORT_SETTINGS)
    await expect(rendered).resolves.toMatchObject({ name: 'piece.wav', wave: WAVE })
  })

  it('tells an upload that an export is running, and keeps what an upload’s render that failed left alone', async () => {
    const { asked, run, page } = mount()
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio()
    })
    await expect(page().renderForUpload()).rejects.toThrow('An export is running. Upload when it is done.')
    expect(run).toHaveBeenCalledTimes(1)
    await act(async () => {
      asked[0].done()
      await exported
    })

    let rendered: Promise<unknown> = Promise.resolve()
    act(() => {
      rendered = page().renderForUpload()
      rendered.catch(() => {})
    })
    await act(async () => {
      asked[1].fail(new Error('Rain is still loading.'))
      await rendered.catch(() => {})
    })
    await expect(rendered).rejects.toThrow('Rain is still loading.')
    // What was exported stays, and so does the line about it: the Upload panel says what its render did.
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav'])
    expect(page().note).toEqual({ kind: 'done', text: 'Saved piece.wav (0:12)' })
  })

  it('forgets the files and the line about them when another piece takes the field', async () => {
    const { asked, page } = mount()
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio()
    })
    await act(async () => {
      asked[0].done()
      await exported
    })
    act(() => page().forget())
    expect(page().result).toBeNull()
    expect(page().note).toBeNull()
  })

  it('runs one export when two are asked for in the same moment', async () => {
    const { asked, run, save, page } = mount()
    const loop: ExportSettings = { ...DEFAULT_EXPORT_SETTINGS, shape: 'loop', passes: 2 }
    let first = Promise.resolve()
    let second = Promise.resolve()
    act(() => {
      // Both from the page as it is drawn now, as two tool calls side by side are, or a press as a tool's call arrives.
      const drawn = page()
      first = drawn.exportAudio()
      second = drawn.exportAudio(loop)
    })
    expect(run).toHaveBeenCalledTimes(1)
    await act(async () => {
      for (const each of asked) each.done()
      await Promise.all([first, second])
    })
    expect(asked.map((each) => each.settings.shape)).toEqual(['one-shot'])
    expect(save).toHaveBeenCalledTimes(1)
  })

  it('tells an upload asked for in the same moment as an export that one is running', async () => {
    const { asked, run, page } = mount()
    let exported = Promise.resolve()
    let rendered: Promise<unknown> = Promise.resolve()
    act(() => {
      const drawn = page()
      exported = drawn.exportAudio()
      rendered = drawn.renderForUpload()
      rendered.catch(() => {})
    })
    expect(run).toHaveBeenCalledTimes(1)
    await act(async () => {
      for (const each of asked) each.done()
      await exported
      await rendered.catch(() => {})
    })
    await expect(rendered).rejects.toThrow('An export is running. Upload when it is done.')
  })

  it('knows an export is running before the page has drawn it', async () => {
    const { asked, page } = mount()
    let exported = Promise.resolve()
    act(() => {
      const drawn = page()
      expect(drawn.running()).toBe(false)
      exported = drawn.exportAudio()
      // What is drawn is a render behind; whoever asks in the same tick is told as it is.
      expect(drawn.exporting).toBe(false)
      expect(drawn.running()).toBe(true)
    })
    expect(page().running()).toBe(true)
    await act(async () => {
      asked[0].done()
      await exported
    })
    expect(page().running()).toBe(false)
  })

  it('keeps the files of a piece that has left out of the next one’s panel, and hands them to the browser all the same', async () => {
    const { asked, save, page } = mount()
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio()
    })
    // Another session is opened while the render runs.
    act(() => page().forget())
    await act(async () => {
      asked[0].done()
      await exported
    })
    expect(save.mock.calls.map(([, name]) => name)).toEqual(['piece.wav'])
    // The panel is the new piece's: nothing there to play back, or to send up under its title.
    expect(page().result).toBeNull()
    expect(page().note).toEqual({ kind: 'done', text: 'Saved piece.wav (0:12)' })
    expect(page().exporting).toBe(false)

    // The next export, of the piece that is there now, is kept as ever.
    act(() => {
      exported = page().exportAudio()
    })
    await act(async () => {
      asked[1].done()
      await exported
    })
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav'])
  })

  it('still hands an upload the render it asked for when the piece has left, and keeps it out of the panel', async () => {
    const { asked, page } = mount()
    let rendered: Promise<unknown> = Promise.resolve()
    act(() => {
      rendered = page().renderForUpload()
    })
    act(() => page().forget())
    await act(async () => {
      asked[0].done()
      await rendered
    })
    await expect(rendered).resolves.toMatchObject({ name: 'piece.wav' })
    expect(page().result).toBeNull()
  })

  it('drops the line about a failed export once a render for an upload has worked', async () => {
    const { asked, page } = mount()
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio()
    })
    await act(async () => {
      asked[0].fail(new Error('Rain is still loading.'))
      await exported
    })
    expect(page().note).toEqual({ kind: 'error', text: 'Rain is still loading.' })

    let rendered: Promise<unknown> = Promise.resolve()
    act(() => {
      rendered = page().renderForUpload()
    })
    await act(async () => {
      asked[1].done()
      await rendered
    })
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav'])
    // "Rain is still loading" over the files of a render that worked would be about another render.
    expect(page().note).toBeNull()
  })
})
