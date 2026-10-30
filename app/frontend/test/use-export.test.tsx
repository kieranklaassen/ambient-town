// @vitest-environment jsdom
//
// The page's export as its hook runs it: one render at a time, the files it
// keeps for the panel, the line the header shows, the MP3 it writes from an
// exported WAV for a place that takes nothing else, and what is left of an
// export once another piece has taken the field. The render here, and the
// writing of that MP3, are stand-ins that end when the test says so.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { NO_NOTES } from '@/audio/bounce-notes'
import type { LiveEngine } from '@/audio/live-engine'
import type { ExportFile, ExportResult, RenderedFile } from '@/pages/live/export-file'
import { DEFAULT_EXPORT_SETTINGS, type ExportSettings } from '@/pages/live/export-settings'
import { NO_FAULTS } from '@/pages/live/sample-faults'
import { NO_EXPORT, useExport } from '@/pages/live/use-export'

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
    autoGainDb: null,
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

/** An MP3 that is being written from an export's WAV. */
interface Writing {
  /** Says how far the writing is, as the encoder does. */
  tell: (fraction: number) => void
  done: () => void
  fail: (error: Error) => void
}

/** The MP3 a writing leaves: smaller than the WAV it was made from. */
const MP3_BLOB = new Blob(['mp3'])

/** What a publish is told while an export, or the writing of an MP3, is under way. */
const RUNNING = 'An export is running. Publish when it is done.'

/**
 * The hook over an engine that is there, with renders, and writings of an
 * MP3, that wait to be told how they end. `ready` is what the page has an
 * export wait for first: its loops rendered at the tempo of the piece.
 * `loading` is what it says of a sound that is on its way.
 */
function mount(
  engine: LiveEngine | null = {} as LiveEngine,
  ready?: () => Promise<void>,
  loading?: (sampleId: number) => boolean,
) {
  const asked: Asked[] = []
  const run = vi.fn(
    (_live: LiveEngine, settings: ExportSettings) =>
      new Promise<ExportResult>((resolve, reject) => {
        asked.push({ settings, done: () => resolve(written(settings)), fail: reject })
      }),
  )
  const writing: Writing[] = []
  const mp3 = vi.fn(
    (_exported: Pick<ExportResult, 'files' | 'at'>, onProgress: (fraction: number) => void = () => {}) =>
      new Promise<ExportFile>((resolve, reject) => {
        writing.push({
          tell: onProgress,
          done: () => resolve({ format: 'mp3', name: 'piece.mp3', blob: MP3_BLOB }),
          fail: reject,
        })
      }),
  )
  const save = vi.fn()
  const exported = vi.fn<(result: ExportResult) => void>()
  const engineRef = { current: engine }
  const hook = renderHook(() =>
    useExport({
      engineRef,
      settings: DEFAULT_EXPORT_SETTINGS,
      notes: () => NO_NOTES,
      faults: NO_FAULTS,
      loading,
      ready,
      run,
      mp3,
      save,
      exported,
    }),
  )
  const page = () => hook.result.current
  /** One export, from the press to its files. */
  async function exportAs(settings?: ExportSettings): Promise<void> {
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio(settings)
    })
    await act(async () => {
      asked[asked.length - 1].done()
      await exported
    })
  }
  return { asked, run, writing, mp3, save, exported, hook, page, exportAs }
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

  it('says each export once its files are saved, for the account to keep, and not one whose piece has left or that failed', async () => {
    const { asked, save, exported, page, exportAs } = mount()
    await exportAs()
    expect(exported).toHaveBeenCalledExactlyOnceWith(page().result)
    // The downloads have the file by then.
    expect(save.mock.invocationCallOrder[0]).toBeLessThan(exported.mock.invocationCallOrder[0])

    // Another piece takes the field while a render runs: its files go to the downloads only.
    let running = Promise.resolve()
    act(() => {
      running = page().exportAudio()
    })
    act(() => page().forget())
    await act(async () => {
      asked[1].done()
      await running
    })
    expect(save).toHaveBeenCalledTimes(2)
    expect(exported).toHaveBeenCalledTimes(1)

    act(() => {
      running = page().exportAudio()
    })
    await act(async () => {
      asked[2].fail(new Error('A sound is still loading. Try again in a moment.'))
      await running
    })
    expect(exported).toHaveBeenCalledTimes(1)
  })
})

describe('the page’s export of a piece whose variants are on their way', () => {
  it('hands the render what the page says is loading, so it waits for a variant a stroke plays', async () => {
    const loading = (sampleId: number) => sampleId === 900
    const { run, exportAs } = mount(undefined, undefined, loading)
    await exportAs()
    expect(run.mock.calls[0][6]).toBe(loading)
  })

  it('says a render that was refused for one failed, in the render’s words', async () => {
    const { asked, save, page } = mount(undefined, undefined, () => true)
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio()
    })
    await act(async () => {
      asked[0].fail(new Error('A sound is still loading. Try again in a moment.'))
      await exported
    })
    expect(save).not.toHaveBeenCalled()
    expect(page().note).toEqual({ kind: 'error', text: 'A sound is still loading. Try again in a moment.' })
    expect(page().exporting).toBe(false)
  })
})

describe('the page’s export of a piece whose sounds are following its tempo', () => {
  /** A wait the test ends: the page's loops being rendered again at the tempo of the piece. */
  function waiting() {
    const waits: Array<{ done: () => void; fail: (error: Error) => void }> = []
    const ready = vi.fn(
      () =>
        new Promise<void>((resolve, reject) => {
          waits.push({ done: resolve, fail: reject })
        }),
    )
    return { waits, ready }
  }

  it('renders nothing before the sounds have followed, and renders once they have', async () => {
    const { waits, ready } = waiting()
    const { asked, run, save, page } = mount(undefined, ready)
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio()
    })
    expect(ready).toHaveBeenCalledTimes(1)
    // A render begun now would have the loops of the tempo before under strokes as long as the new one makes them.
    await act(async () => {
      await new Promise((resolve) => setTimeout(resolve, 20))
    })
    expect(run).not.toHaveBeenCalled()

    await act(async () => {
      waits[0].done()
      await Promise.resolve()
    })
    expect(run).toHaveBeenCalledTimes(1)
    expect(asked[0].settings).toEqual(DEFAULT_EXPORT_SETTINGS)
    await act(async () => {
      asked[0].done()
      await exported
    })
    expect(save.mock.calls.map(([, name]) => name)).toEqual(['piece.wav'])
    expect(page().note).toEqual({ kind: 'done', text: 'Saved piece.wav (0:12)' })
    expect(page()).toMatchObject({ exporting: false, progress: null, startedAt: null })
  })

  it('is an export under way while it waits: the header says so, and a second ask in that moment runs none', async () => {
    const { waits, ready } = waiting()
    const { asked, run, save, page } = mount(undefined, ready)
    let first = Promise.resolve()
    let second = Promise.resolve()
    act(() => {
      const drawn = page()
      first = drawn.exportAudio()
      // Asked in the same tick, of the page as it was drawn: it is told as it is.
      expect(drawn.running()).toBe(true)
      second = drawn.exportAudio()
    })
    expect(page()).toMatchObject({ exporting: true, writingMp3: false })
    expect(page().progress).toMatchObject({ phase: 'rendering', fraction: 0 })
    expect(page().startedAt).not.toBeNull()
    // And one asked once the page has drawn the wait, as a press on the header's button is.
    let third = Promise.resolve()
    act(() => {
      third = page().exportAudio()
    })
    // Nor is anything of the export before handed on to a publish meanwhile.
    await expect(page().writeMp3()).rejects.toThrow(NO_EXPORT)
    expect(ready).toHaveBeenCalledTimes(1)
    expect(run).not.toHaveBeenCalled()

    await act(async () => {
      waits[0].done()
      await Promise.resolve()
    })
    expect(run).toHaveBeenCalledTimes(1)
    await act(async () => {
      asked[0].done()
      await Promise.all([first, second, third])
    })
    expect(run).toHaveBeenCalledTimes(1)
    expect(save).toHaveBeenCalledTimes(1)
    expect(page().running()).toBe(false)
  })

  it('renders all the same when the wait fails: the piece is exported as it then is', async () => {
    const { waits, ready } = waiting()
    const { asked, run, save, page } = mount(undefined, ready)
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio()
    })
    await act(async () => {
      waits[0].fail(new Error('The renders were lost.'))
      await Promise.resolve()
    })
    expect(run).toHaveBeenCalledTimes(1)
    await act(async () => {
      asked[0].done()
      await exported
    })
    expect(save.mock.calls.map(([, name]) => name)).toEqual(['piece.wav'])
    // Nothing is said of the wait: the file is there.
    expect(page().note).toEqual({ kind: 'done', text: 'Saved piece.wav (0:12)' })
    expect(page().exporting).toBe(false)
  })

  it('waits again for every export, and for none that does not begin', async () => {
    const { waits, ready } = waiting()
    const { asked, run, page } = mount(undefined, ready)
    for (const round of [0, 1]) {
      let exported = Promise.resolve()
      act(() => {
        exported = page().exportAudio()
      })
      expect(ready).toHaveBeenCalledTimes(round + 1)
      await act(async () => {
        waits[round].done()
        await Promise.resolve()
      })
      await act(async () => {
        asked[round].done()
        await exported
      })
    }
    expect(run).toHaveBeenCalledTimes(2)

    // With the sound off there is nothing to export, and nothing to wait for.
    const off = waiting()
    const silent = mount(null, off.ready)
    await act(async () => {
      await silent.page().exportAudio()
    })
    expect(off.ready).not.toHaveBeenCalled()
    expect(silent.run).not.toHaveBeenCalled()
  })

  it('begins the render in the tick it was asked in where the page has nothing to wait for', async () => {
    const { asked, run, page } = mount()
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio()
      // Before anything else gets a turn: a tool that asks for an export and reads the page next finds the render begun.
      expect(run).toHaveBeenCalledTimes(1)
    })
    await act(async () => {
      asked[0].done()
      await exported
    })
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav'])
  })
})

describe('the MP3 of the page’s export', () => {
  const BOTH: ExportSettings = { ...DEFAULT_EXPORT_SETTINGS, format: 'both' }

  it('has none to hand back before anything is exported', async () => {
    const { mp3, save, page } = mount()
    await expect(page().writeMp3()).rejects.toThrow(NO_EXPORT)
    expect(NO_EXPORT).toBe('Nothing is exported yet. Export the piece first.')
    expect(mp3).not.toHaveBeenCalled()
    expect(save).not.toHaveBeenCalled()
    expect(page()).toMatchObject({ exporting: false, progress: null, startedAt: null })
  })

  it('hands back the MP3 the export wrote, and writes nothing', async () => {
    const { mp3, save, page, exportAs } = mount()
    await exportAs(BOTH)
    const exported = page().result
    let handed: RenderedFile | null = null
    await act(async () => {
      handed = await page().writeMp3()
    })
    // The export's own file, with what was measured of the sound the two files share.
    expect(handed).toEqual({
      blob: exported?.files[1].blob,
      name: 'piece.mp3',
      durationSec: 12,
      peak: 0.5,
      wave: WAVE,
    })
    expect(mp3).not.toHaveBeenCalled()
    // Only the export saved anything, and what it left is as it was.
    expect(save.mock.calls.map(([, name]) => name)).toEqual(['piece.wav', 'piece.mp3'])
    expect(page().result).toBe(exported)
    expect(page().exporting).toBe(false)
  })

  it('writes the MP3 of an export that is only a WAV from that export, once, keeps it with its files and saves nothing', async () => {
    const { run, writing, mp3, save, page, exportAs } = mount()
    await exportAs()
    const exported = page().result
    let handed: Promise<RenderedFile | null> = Promise.resolve(null)
    act(() => {
      handed = page().writeMp3()
    })
    // From the export that is in the panel: nothing is rendered again.
    expect(mp3).toHaveBeenCalledTimes(1)
    expect(mp3.mock.calls[0][0]).toBe(exported)
    expect(run).toHaveBeenCalledTimes(1)
    // The panel shows it as it shows an export that is writing its MP3, and says that it is not one:
    // the export's files stay as they are, to be sent on.
    expect(page().exporting).toBe(true)
    expect(page().writingMp3).toBe(true)
    expect(page().running()).toBe(true)
    expect(page().progress).toEqual({ phase: 'encoding', fraction: 0, renderedSec: 0, totalSec: 0 })
    expect(page().startedAt).not.toBeNull()
    act(() => writing[0].tell(0.4))
    expect(page().progress).toEqual({ phase: 'encoding', fraction: 0.4, renderedSec: 0, totalSec: 0 })
    expect(page().exporting).toBe(true)
    // Until it is written, the export is the WAV alone.
    expect(page().result).toBe(exported)

    await act(async () => {
      writing[0].done()
      await handed
    })
    await expect(handed).resolves.toEqual({
      blob: MP3_BLOB,
      name: 'piece.mp3',
      durationSec: 12,
      peak: 0.5,
      wave: WAVE,
    })
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav', 'piece.mp3'])
    expect(page().result?.files[0]).toBe(exported?.files[0])
    expect(page().result?.files[1].blob).toBe(MP3_BLOB)
    // It goes where it is published, not to the downloads: the export saved its WAV and that is all.
    expect(save.mock.calls.map(([, name]) => name)).toEqual(['piece.wav'])
    expect(page().note).toEqual({ kind: 'done', text: 'Saved piece.wav (0:12)' })
    expect(page()).toMatchObject({ exporting: false, writingMp3: false, progress: null, startedAt: null })
    expect(page().running()).toBe(false)

    // Asked again, it is the file that was written: nothing is written twice.
    let again: RenderedFile | null = null
    await act(async () => {
      again = await page().writeMp3()
    })
    expect(again).toMatchObject({ blob: MP3_BLOB, name: 'piece.mp3' })
    expect(mp3).toHaveBeenCalledTimes(1)
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav', 'piece.mp3'])
    expect(save).toHaveBeenCalledTimes(1)
  })

  it('tells a publish that an export is running, also one asked for in the same moment', async () => {
    const { asked, run, mp3, page, exportAs } = mount()
    await exportAs()
    let exported = Promise.resolve()
    let handed: Promise<unknown> = Promise.resolve()
    act(() => {
      // Both from the page as it is drawn now, as a press and a tool's call side by side are.
      const drawn = page()
      exported = drawn.exportAudio()
      handed = drawn.writeMp3()
      handed.catch(() => {})
    })
    await expect(handed).rejects.toThrow(RUNNING)
    // And once the page has drawn the export.
    await expect(page().writeMp3()).rejects.toThrow(RUNNING)
    expect(mp3).not.toHaveBeenCalled()
    expect(run).toHaveBeenCalledTimes(2)
    await act(async () => {
      asked[1].done()
      await exported
    })
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav'])
  })

  it('hands on nothing of the last export while the next one renders, its own MP3 included', async () => {
    const { asked, mp3, page, exportAs } = mount()
    await exportAs({ ...DEFAULT_EXPORT_SETTINGS, format: 'both' })
    let exported = Promise.resolve()
    act(() => {
      exported = page().exportAudio()
    })
    // An export, not the writing of an MP3: what it leaves replaces the files that are there.
    expect(page()).toMatchObject({ exporting: true, writingMp3: false })
    // The MP3 from before is still in the panel, and is not the one to publish.
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav', 'piece.mp3'])
    await expect(page().writeMp3()).rejects.toThrow(RUNNING)
    expect(mp3).not.toHaveBeenCalled()
    await act(async () => {
      asked[1].done()
      await exported
    })
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav'])
  })

  it('runs no export, and no second writing, while the MP3 is written', async () => {
    const { run, writing, mp3, save, page, exportAs } = mount()
    await exportAs()
    let handed: Promise<unknown> = Promise.resolve()
    act(() => {
      handed = page().writeMp3()
    })
    await act(async () => {
      await page().exportAudio()
      await page().exportAudio({ ...DEFAULT_EXPORT_SETTINGS, format: 'both' })
    })
    expect(run).toHaveBeenCalledTimes(1)
    // The line about the export that is there stays: no other was begun.
    expect(page().note).toEqual({ kind: 'done', text: 'Saved piece.wav (0:12)' })
    expect(page().progress).toMatchObject({ phase: 'encoding' })
    await expect(page().writeMp3()).rejects.toThrow(RUNNING)
    expect(mp3).toHaveBeenCalledTimes(1)

    await act(async () => {
      writing[0].done()
      await handed
    })
    await expect(handed).resolves.toMatchObject({ name: 'piece.mp3' })
    expect(save).toHaveBeenCalledTimes(1)
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav', 'piece.mp3'])
  })

  it('still hands back the MP3 it was writing when the piece has left, and keeps nothing of it in the panel', async () => {
    const { writing, save, page, exportAs } = mount()
    await exportAs()
    let handed: Promise<unknown> = Promise.resolve()
    act(() => {
      handed = page().writeMp3()
    })
    // Another session is opened while the MP3 is written.
    act(() => page().forget())
    await act(async () => {
      writing[0].done()
      await handed
    })
    await expect(handed).resolves.toEqual({
      blob: MP3_BLOB,
      name: 'piece.mp3',
      durationSec: 12,
      peak: 0.5,
      wave: WAVE,
    })
    // The panel is the new piece's: nothing there to play back, or to send up under its title.
    expect(page().result).toBeNull()
    expect(page().note).toBeNull()
    expect(page()).toMatchObject({ exporting: false, progress: null, startedAt: null })
    expect(save).toHaveBeenCalledTimes(1)
    // And nothing to write an MP3 from, until that piece is exported.
    await expect(page().writeMp3()).rejects.toThrow(NO_EXPORT)
  })

  it('passes on why the MP3 could not be written, and leaves the export as it was', async () => {
    const { writing, mp3, page, exportAs } = mount()
    await exportAs()
    const exported = page().result
    let handed: Promise<unknown> = Promise.resolve()
    act(() => {
      handed = page().writeMp3()
      handed.catch(() => {})
    })
    expect(page().exporting).toBe(true)
    await act(async () => {
      writing[0].fail(new Error('The encoder stopped.'))
      await handed.catch(() => {})
    })
    await expect(handed).rejects.toThrow('The encoder stopped.')
    expect(page()).toMatchObject({ exporting: false, progress: null, startedAt: null })
    expect(page().running()).toBe(false)
    // What was exported stays, and so does the line about it: whoever asked for the MP3 says what became of it.
    expect(page().result).toBe(exported)
    expect(page().note).toEqual({ kind: 'done', text: 'Saved piece.wav (0:12)' })

    // It can be asked for again.
    let again: Promise<unknown> = Promise.resolve()
    act(() => {
      again = page().writeMp3()
    })
    await act(async () => {
      writing[1].done()
      await again
    })
    await expect(again).resolves.toMatchObject({ name: 'piece.mp3' })
    expect(mp3).toHaveBeenCalledTimes(2)
    expect(page().result?.files.map((file) => file.name)).toEqual(['piece.wav', 'piece.mp3'])
  })
})
