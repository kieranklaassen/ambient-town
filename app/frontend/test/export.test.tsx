// @vitest-environment jsdom
//
// The header's Export cell and its panel, the choices an export is given,
// one export from the render to its files, and what the page does with them.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { MASTER_OWNER, ScoreDocument } from '@kieranklaassen/live-mix'

import { BOUNCE_FADE_MAX_SEC, BOUNCE_FADE_SEC, type BounceOptions, type Rendered } from '@/audio/bounce'
import { SYNTH_TRACK, createArrangementScore, soundOps } from '@/audio/arrangement-score'
import { NO_NOTES } from '@/audio/bounce-notes'
import { FADE_IN_MAX_SEC, FADE_IN_SEC } from '@/audio/fade-in'
import type { LiveEngine } from '@/audio/live-engine'
import { MAX_EXPORT_PASSES } from '@/audio/passes'
import { realignPlan } from '@/audio/realign'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import {
  bounceFileName,
  exportDoneNote,
  exportFileName,
  exportWarning,
  formatDb,
  formatDuration,
  formatFileSize,
  formatLufs,
  formatTook,
  levelWarning,
  overFullScaleDb,
  renderedFile,
  saveBlob,
  saveFile,
  summarizeExport,
  type ExportFile,
  type ExportResult,
} from '@/pages/live/export-file'
import { arrangementOps } from '@/pages/live/arrangement'
import { runExport, type ExportProgress } from '@/pages/live/export-job'
import ExportPanel, {
  fadeInLine,
  formatLine,
  lengthLine,
  progressLine,
  resultLine,
  shapeLine,
} from '@/pages/live/export-panel'
import { formatShortcutKeys, isMacPlatform, shortcutKeys } from '@/pages/live/keymap'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import {
  DEFAULT_EXPORT_SETTINGS,
  comesRoundAt,
  exportLengthSec,
  exportShapeWords,
  fadeInFor,
  fadeInSecFor,
  formatFiles,
  passesToComeRound,
  readStoredExportChoices,
  steppedFadeInSec,
  steppedFadeSec,
  storeExportChoices,
  type ExportSettings,
} from '@/pages/live/export-settings'

import { undescribedControls } from './info-coverage'

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
  vi.useRealTimers()
})

function file(format: 'wav' | 'mp3', bytes: number): ExportFile {
  return {
    format,
    name: `ambient-town-2026-10-02-0712.${format}`,
    blob: new Blob([new Uint8Array(bytes)], { type: format === 'wav' ? 'audio/wav' : 'audio/mpeg' }),
  }
}

function result(overrides: Partial<ExportResult> = {}): ExportResult {
  return {
    files: [file('wav', 2_400_000), file('mp3', 240_000)],
    settings: { format: 'both', shape: 'one-shot', passes: 2, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 },
    durationSec: 71.4,
    fadeInLayers: 0,
    peak: 0.7,
    truePeak: 0.71,
    integratedLufs: -18.24,
    autoGainDb: null,
    tookMs: 6240,
    at: new Date(2026, 9, 2, 7, 12),
    silentNote: null,
    listenNote: null,
    ...overrides,
  }
}

type PanelProps = ComponentProps<typeof ExportPanel>

/** The panel under its cell, in a shell that gives it somewhere to hang. */
function panel(props: Partial<PanelProps> = {}) {
  const handlers = {
    onOpenChange: vi.fn(),
    onSettingsChange: vi.fn(),
    onExport: vi.fn(),
    onSave: vi.fn(),
  }
  const all: PanelProps = {
    open: true,
    enabled: true,
    settings: DEFAULT_EXPORT_SETTINGS,
    progress: null,
    startedAt: null,
    result: null,
    error: null,
    sampleRate: 48000,
    ...handlers,
    ...props,
  }
  const view = render(
    <div data-lm-theme="graphite">
      <div className="al-bar">
        <ExportPanel {...all} />
      </div>
    </div>,
  )
  return { ...handlers, view, props: all }
}

const text = (testId: string) => screen.getByTestId(testId).textContent
const button = (testId: string) => screen.getByTestId(testId) as HTMLButtonElement

describe('ExportPanel', () => {
  it('is a cell of the header that opens the panel, also when there is nothing to export yet', () => {
    const { onOpenChange } = panel({ open: false, enabled: false })
    const cell = button('export')
    expect(cell.textContent).toBe('Export')
    expect(cell.disabled).toBe(false)
    expect(screen.queryByTestId('export-panel')).toBeNull()
    fireEvent.click(cell)
    expect(onOpenChange).toHaveBeenCalledWith(true)
  })

  it('offers a WAV, an MP3 or both, and says what each is made of', () => {
    const { onSettingsChange, view, props } = panel()
    expect(button('export-format-wav').getAttribute('aria-checked')).toBe('true')
    expect(button('export-format-mp3').getAttribute('aria-checked')).toBe('false')
    expect(text('export-format-line')).toBe('24-bit, 48 kHz')
    expect(text('export-run')).toBe('Export WAV')
    fireEvent.click(button('export-format-both'))
    expect(onSettingsChange).toHaveBeenLastCalledWith({ format: 'both' })

    view.rerender(
      <div data-lm-theme="graphite">
        <div className="al-bar">
          <ExportPanel {...props} settings={{ ...props.settings, format: 'both' }} />
        </div>
      </div>,
    )
    expect(text('export-format-line')).toBe('24-bit and 320 kbps, 48 kHz')
    expect(text('export-run')).toBe('Export WAV and MP3')
  })

  it('says what an MP3 of a render at a higher rate comes down to', () => {
    expect(formatLine('wav', 96000)).toBe('24-bit, 96 kHz')
    expect(formatLine('mp3', 96000)).toBe('320 kbps, 48 kHz')
    expect(formatLine('mp3', 44100)).toBe('320 kbps, 44.1 kHz')
    expect(formatLine('both', 96000)).toBe('24-bit, 96 kHz and 320 kbps, 48 kHz')
    // Before the audio runs there is no rate to name.
    expect(formatLine('both', null)).toBe('24-bit and 320 kbps')
  })

  // An output device in call mode runs at 16 or 24 kHz, where an MP3 holds half the bit rate: the line said 320.
  it('says the bit rate an MP3 of a render under 32 kHz is written at', () => {
    expect(formatLine('mp3', 32000)).toBe('320 kbps, 32 kHz')
    expect(formatLine('mp3', 24000)).toBe('160 kbps, 24 kHz')
    expect(formatLine('mp3', 16000)).toBe('160 kbps, 16 kHz')
    expect(formatLine('mp3', 8000)).toBe('64 kbps, 8 kHz')
    expect(formatLine('both', 24000)).toBe('24-bit and 160 kbps, 24 kHz')
  })

  it('offers a one shot or a loop, and says what each does with the ends', () => {
    const { onSettingsChange } = panel()
    expect(button('export-shape-one-shot').getAttribute('aria-checked')).toBe('true')
    expect(text('export-shape-line')).toBe(shapeLine('one-shot'))
    expect(shapeLine('one-shot')).toContain('rings out')
    expect(shapeLine('loop')).toContain('repeats without a gap')
    fireEvent.click(button('export-shape-loop'))
    expect(onSettingsChange).toHaveBeenLastCalledWith({ shape: 'loop' })
  })

  it('offers a fade-out, which says how its file ends and how long that makes it', () => {
    const { onSettingsChange, view, props } = panel({ settings: { ...DEFAULT_EXPORT_SETTINGS, passes: 5 } })
    // A fade has nothing to set until the shape is chosen.
    expect(screen.queryByTestId('export-fade')).toBeNull()
    fireEvent.click(button('export-shape-fade-out'))
    expect(onSettingsChange).toHaveBeenLastCalledWith({ shape: 'fade-out' })

    view.rerender(
      <div data-lm-theme="graphite">
        <div className="al-bar">
          <ExportPanel {...props} settings={{ ...props.settings, shape: 'fade-out' }} />
        </div>
      </div>,
    )
    expect(button('export-shape-fade-out').getAttribute('aria-checked')).toBe('true')
    expect(text('export-shape-line')).toBe(shapeLine('fade-out', 5, undefined, BOUNCE_FADE_SEC))
    expect(text('export-shape-line')).toContain('plays on and fades to silence over 20 seconds')
    // Five passes of 32 s, heard whole, and the fade after them.
    expect(text('export-length-line')).toBe('2:40 + 0:20 fade')
    expect(lengthLine({ shape: 'fade-out', passes: 1, fadeSec: 90 })).toBe('0:32 + 1:30 fade')
    expect(button('export-run').getAttribute('data-lm-info')).toContain('Renders 2:40 + 0:20 fade of the piece')
    expect(exportShapeWords('fade-out')).toBe('fade out')
    expect(exportShapeWords('one-shot')).toBe('one shot')
  })

  it('takes a fade in whole seconds, and steps it by five', () => {
    const fading = (fadeSec: number): ExportSettings => ({ ...DEFAULT_EXPORT_SETTINGS, shape: 'fade-out', passes: 2, fadeSec })
    const { onSettingsChange, view, props } = panel({ settings: fading(20) })
    const field = screen.getByTestId('export-fade') as HTMLInputElement
    expect(field.value).toBe('20')
    expect(field.max).toBe(String(BOUNCE_FADE_MAX_SEC))
    fireEvent.click(button('export-fade-longer'))
    expect(onSettingsChange).toHaveBeenLastCalledWith({ fadeSec: 25 })
    fireEvent.click(button('export-fade-shorter'))
    expect(onSettingsChange).toHaveBeenLastCalledWith({ fadeSec: 15 })
    fireEvent.change(field, { target: { value: '42' } })
    expect(onSettingsChange).toHaveBeenLastCalledWith({ fadeSec: 42 })
    const calls = onSettingsChange.mock.calls.length
    for (const typed of ['', '0', String(BOUNCE_FADE_MAX_SEC + 1), '2.5']) {
      fireEvent.change(field, { target: { value: typed } })
    }
    expect(onSettingsChange).toHaveBeenCalledTimes(calls)
    fireEvent.blur(field)
    expect(field.value).toBe('20')

    // A typed length steps onto the fives, and stops at the ends.
    expect(steppedFadeSec(42, 1)).toBe(45)
    expect(steppedFadeSec(42, -1)).toBe(40)
    expect(steppedFadeSec(3, -1)).toBe(1)
    expect(steppedFadeSec(1, 1)).toBe(5)
    expect(steppedFadeSec(BOUNCE_FADE_MAX_SEC, 1)).toBe(BOUNCE_FADE_MAX_SEC)
    const shell = (settings: ExportSettings) => (
      <div data-lm-theme="graphite">
        <div className="al-bar">
          <ExportPanel {...props} settings={settings} />
        </div>
      </div>
    )
    view.rerender(shell(fading(1)))
    expect(text('export-shape-line')).toContain('over 1 second,')
    expect(button('export-fade-shorter').disabled).toBe(true)
    view.rerender(shell(fading(BOUNCE_FADE_MAX_SEC)))
    expect(button('export-fade-longer').disabled).toBe(true)
    expect(text('export-length-line')).toBe('1:04 + 2:00 fade')
  })

  it('has room for fewer passes of a long piece, and says so', () => {
    // 256 bars at 120 bpm are 512 s: seven of them fit the 64 minutes an export holds.
    setFieldBars(256)
    try {
      const { onSettingsChange } = panel({ settings: { ...DEFAULT_EXPORT_SETTINGS, passes: 7 } })
      const field = screen.getByTestId('export-passes') as HTMLInputElement
      expect(field.max).toBe('7')
      expect((button('export-passes-more') as HTMLButtonElement).disabled).toBe(true)
      fireEvent.change(field, { target: { value: '8' } })
      expect(onSettingsChange).not.toHaveBeenCalled()
      fireEvent.change(field, { target: { value: '6' } })
      expect(onSettingsChange).toHaveBeenLastCalledWith({ passes: 6 })
      expect(exportLengthSec(40)).toBe(7 * 512)
    } finally {
      setFieldBars(DEFAULT_BARS)
    }
  })

  it('takes a whole number of passes up to the most there may be, and says how long that is', () => {
    const { onSettingsChange, view, props } = panel({ settings: { ...DEFAULT_EXPORT_SETTINGS, passes: 4 } })
    const field = screen.getByTestId('export-passes') as HTMLInputElement
    expect(field.value).toBe('4')
    expect(field.max).toBe(String(MAX_EXPORT_PASSES))
    // Four passes of 32 s, and a one shot's tail on top.
    expect(text('export-length-line')).toBe('2:08 + tail')
    fireEvent.click(button('export-passes-more'))
    expect(onSettingsChange).toHaveBeenLastCalledWith({ passes: 5 })
    fireEvent.click(button('export-passes-fewer'))
    expect(onSettingsChange).toHaveBeenLastCalledWith({ passes: 3 })
    fireEvent.change(field, { target: { value: '10' } })
    expect(onSettingsChange).toHaveBeenLastCalledWith({ passes: 10 })
    const calls = onSettingsChange.mock.calls.length
    for (const typed of ['', '0', String(MAX_EXPORT_PASSES + 1), '1.5']) {
      fireEvent.change(field, { target: { value: typed } })
    }
    expect(onSettingsChange).toHaveBeenCalledTimes(calls)
    fireEvent.blur(field)
    expect(field.value).toBe('4')

    view.rerender(
      <div data-lm-theme="graphite">
        <div className="al-bar">
          <ExportPanel {...props} settings={{ format: 'wav', shape: 'loop', passes: 1, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 }} />
        </div>
      </div>,
    )
    // A loop is its passes and no more.
    expect(text('export-length-line')).toBe('0:32')
    expect(button('export-passes-fewer').disabled).toBe(true)
    expect(lengthLine({ shape: 'loop', passes: MAX_EXPORT_PASSES })).toBe('21:20')
  })

  it('lets go of what was typed in a field and never taken when the panel shuts or an export begins, though the field was not left', () => {
    const settings: ExportSettings = { format: 'wav', shape: 'fade-out', passes: 4, fadeSec: 20, fadeIn: 'whole', fadeInSec: 30 }
    const { view, props, onSettingsChange } = panel({ settings })
    const shell = (over: Partial<PanelProps>) => (
      <div data-lm-theme="graphite">
        <div className="al-bar">
          <ExportPanel {...props} {...over} />
        </div>
      </div>
    )
    const fields = () =>
      ['export-passes', 'export-fade', 'export-fade-in-sec'].map((id) => screen.getByTestId(id) as HTMLInputElement)
    // No number the file can have: it stands in the field as typed, and the export is set as it was.
    const typeNought = () => {
      for (const field of fields()) fireEvent.change(field, { target: { value: '0' } })
      expect(fields().map((field) => field.value)).toEqual(['0', '0', '0'])
    }

    // Escape shuts the panel with the focus in a field: a field taken off the page hears no blur.
    typeNought()
    view.rerender(shell({ open: false }))
    view.rerender(shell({ open: true }))
    expect(fields().map((field) => field.value)).toEqual(['4', '20', '30'])

    // The key that exports is pressed from a field: a field that is held hears none either.
    typeNought()
    view.rerender(shell({ progress: { phase: 'rendering', fraction: 0.1, renderedSec: 1, totalSec: 10 }, startedAt: Date.now() }))
    expect(fields().map((field) => field.value)).toEqual(['4', '20', '30'])
    view.rerender(shell({}))
    expect(fields().map((field) => field.value)).toEqual(['4', '20', '30'])
    expect(onSettingsChange).not.toHaveBeenCalled()
  })

  it('says how long the passes are at the tempo the field has', () => {
    try {
      // Sixteen bars at 60 bpm are 64 s.
      setFieldTempo(60)
      expect(exportLengthSec(1)).toBe(64)
      expect(lengthLine({ shape: 'loop', passes: 3 })).toBe('3:12')
      panel({ settings: { format: 'wav', shape: 'one-shot', passes: 2, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 } })
      expect(text('export-length-line')).toBe('2:08 + tail')
    } finally {
      setFieldTempo(DEFAULT_BPM)
    }
    expect(exportLengthSec(1)).toBe(32)
  })

  it('with Realign on, says whether a loop ends where the sounds are back together, and offers the length where it does', () => {
    const shell = (props: PanelProps) => (
      <div data-lm-theme="graphite">
        <div className="al-bar">
          <ExportPanel {...props} />
        </div>
      </div>
    )
    const loop = (passes: number): ExportSettings => ({ format: 'wav', shape: 'loop', passes })
    const { onSettingsChange, view, props } = panel({ settings: loop(3), comesRound: 19 })
    expect(text('export-shape-line')).toBe(shapeLine('loop', 3, 19))
    expect(shapeLine('loop', 3, 19)).toContain('the sounds are apart at the end')
    expect(shapeLine('loop', 3, 19)).toContain('They meet after 19 passes.')
    expect(button('export-passes-round').textContent).toBe('Meets at 19')
    expect(button('export-passes-round').getAttribute('data-lm-info')).toContain('19 passes, 10:08')
    fireEvent.click(button('export-passes-round'))
    expect(onSettingsChange).toHaveBeenLastCalledWith({ passes: 19 })

    // There, and at twice round, the file comes round as the piece does.
    view.rerender(shell({ ...props, settings: loop(19) }))
    expect(text('export-shape-line')).toContain('back together at the end')
    expect(screen.queryByTestId('export-passes-round')).toBeNull()
    expect(shapeLine('loop', 38, 19)).toBe(shapeLine('loop', 19, 19))

    // Lanes that do not meet within an export: nothing to offer.
    view.rerender(shell({ ...props, settings: loop(3), comesRound: null }))
    expect(text('export-shape-line')).toContain('They do not meet within an export.')
    expect(screen.queryByTestId('export-passes-round')).toBeNull()

    // A one shot is the piece from its start either way; the length is still on offer.
    view.rerender(shell({ ...props, settings: { ...loop(3), shape: 'one-shot' }, comesRound: 19 }))
    expect(text('export-shape-line')).toBe(shapeLine('one-shot'))
    expect(button('export-passes-round').disabled).toBe(false)

    // Every lane the field's length: a loop of any length comes round, and says only what it always did.
    view.rerender(shell({ ...props, settings: loop(3), comesRound: undefined }))
    expect(text('export-shape-line')).toBe(shapeLine('loop'))
    expect(screen.queryByTestId('export-passes-round')).toBeNull()

    // Not while an export runs.
    view.rerender(
      shell({
        ...props,
        settings: loop(3),
        comesRound: 19,
        startedAt: 0,
        progress: { phase: 'rendering', fraction: 0.2, renderedSec: 20, totalSec: 128 },
      }),
    )
    expect(button('export-passes-round').disabled).toBe(true)
  })

  it('exports on the big cell, which is off until there is something to render', () => {
    const { onExport } = panel()
    fireEvent.click(button('export-run'))
    expect(onExport).toHaveBeenCalledTimes(1)
    cleanup()
    const off = panel({ enabled: false })
    expect(button('export-run').disabled).toBe(true)
    fireEvent.click(button('export-run'))
    expect(off.onExport).not.toHaveBeenCalled()
  })

  it('shows how far a running export is, in the cell and in the panel, and how long it has taken', () => {
    vi.useFakeTimers()
    vi.setSystemTime(new Date(2026, 9, 2, 7, 12, 0))
    const startedAt = Date.now() - 7_400
    panel({
      startedAt,
      progress: { phase: 'rendering', fraction: 0.414, renderedSec: 80, totalSec: 160 },
    })
    const cell = button('export')
    expect(text('export-percent')).toBe('41%')
    expect(cell.getAttribute('aria-busy')).toBe('true')
    const bar = screen.getByTestId('export-progress')
    expect(bar.getAttribute('role')).toBe('progressbar')
    expect(bar.getAttribute('aria-valuenow')).toBe('41')
    expect(text('export-progress-line')).toBe('Rendering 1:20 of 2:40')
    expect(text('export-elapsed')).toBe('0:07')
    // The clock runs on while the export does.
    act(() => {
      vi.advanceTimersByTime(3_000)
    })
    expect(text('export-elapsed')).toBe('0:10')
    // Nothing is changed or started a second time meanwhile.
    expect(screen.queryByTestId('export-run')).toBeNull()
    for (const id of ['export-format-mp3', 'export-shape-loop', 'export-passes-more']) {
      expect(button(id).disabled).toBe(true)
    }
    expect((screen.getByTestId('export-passes') as HTMLInputElement).disabled).toBe(true)
  })

  it('names each step of an export on the bar', () => {
    const at = (phase: ExportProgress['phase'], renderedSec = 0, totalSec = 0) =>
      progressLine({ phase, fraction: 0.5, renderedSec, totalSec })
    // Before the render has a length to count against.
    expect(at('rendering')).toBe('Rendering')
    expect(at('rendering', 12.4, 64)).toBe('Rendering 0:12 of 1:04')
    expect(at('measuring', 64, 64)).toBe('Measuring')
    expect(at('encoding', 64, 64)).toBe('Writing the MP3')
  })

  it('lists the files of the last export with their size, to save again', () => {
    const last = result()
    const { onSave } = panel({ result: last })
    const rows = screen.getAllByTestId('export-file')
    expect(rows.map((row) => row.textContent)).toEqual([
      'WAVambient-town-2026-10-02-0712.wav2.4 MBPlaySave',
      'MP3ambient-town-2026-10-02-0712.mp3240 KBPlaySave',
    ])
    fireEvent.click(button('export-save-mp3'))
    expect(onSave).toHaveBeenCalledWith(last.files[1])
    expect(text('export-result-line')).toBe('1:11 · -18.2 LUFS · peak -3.0 dB · took 6.2 s')
    expect(resultLine(last)).toBe(text('export-result-line'))
    expect(screen.queryByTestId('export-warning')).toBeNull()
    // The export can be run again from the same panel.
    expect(button('export-run').disabled).toBe(false)
  })

  it('says so when the files clip, or when an MP3 is likely to', () => {
    panel({ result: result({ peak: 1.26, truePeak: 1.3 }) })
    expect(text('export-warning')).toBe('Clips by 2.0 dB: lower the master and export again.')
    cleanup()
    panel({ result: result({ peak: 0.97, truePeak: 0.99 }) })
    expect(text('export-warning')).toBe('Peaks reach -0.1 dB: the MP3 may clip. Lower the master a little.')
    cleanup()
    // The same level in a WAV alone is fine.
    panel({ result: result({ peak: 0.97, truePeak: 0.99, files: [file('wav', 1000)] }) })
    expect(screen.queryByTestId('export-warning')).toBeNull()
  })

  it('says which sounds are silent in the files, in the same place', () => {
    const silentNote = '“Take 1” is silent here: This take is no longer kept in this browser.'
    panel({ result: result({ silentNote }) })
    expect(text('export-warning')).toBe(silentNote)
  })

  it('says where the files hold only what an effect takes away, in the same place', () => {
    const listenNote =
      'Listen is on in the Tamer on the Master: this export holds only what the Tamer takes away there. For the sound itself, turn Listen off and export again.'
    panel({ result: result({ listenNote }) })
    expect(text('export-warning')).toBe(listenNote)
  })

  it('plays a written file back, one at a time, and a loop round and round', () => {
    const play = vi.spyOn(HTMLMediaElement.prototype, 'play').mockResolvedValue(undefined)
    const pause = vi.spyOn(HTMLMediaElement.prototype, 'pause').mockImplementation(() => {})
    const created: Blob[] = []
    Object.assign(URL, {
      createObjectURL: vi.fn((blob: Blob) => {
        created.push(blob)
        return `blob:file-${created.length}`
      }),
      revokeObjectURL: vi.fn(),
    })
    const last = result({ settings: { format: 'both', shape: 'loop', passes: 1, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 } })
    panel({ result: last })

    fireEvent.click(button('export-play-wav'))
    expect(play).toHaveBeenCalledTimes(1)
    expect(created).toEqual([last.files[0].blob])
    expect((play.mock.contexts[0] as HTMLAudioElement).loop).toBe(true)
    expect(button('export-play-wav').textContent).toBe('Stop')
    expect(button('export-play-wav').getAttribute('aria-pressed')).toBe('true')
    // The info view says what the cell does now, not what it did.
    expect(button('export-play-wav').getAttribute('data-lm-info-title')).toBe('Stop the file')
    expect(button('export-play-mp3').getAttribute('data-lm-info-title')).toBe('Play the file')
    expect(undescribedControls(document.body)).toEqual([])

    // The other file takes over: the first stops and lets its URL go.
    fireEvent.click(button('export-play-mp3'))
    expect(pause).toHaveBeenCalledTimes(1)
    expect(URL.revokeObjectURL).toHaveBeenCalledWith('blob:file-1')
    expect(button('export-play-wav').textContent).toBe('Play')
    expect(button('export-play-mp3').textContent).toBe('Stop')

    fireEvent.click(button('export-play-mp3'))
    expect(pause).toHaveBeenCalledTimes(2)
    expect(button('export-play-mp3').textContent).toBe('Play')
    expect(play).toHaveBeenCalledTimes(2)
  })

  it('stops a playing file when its Stop cell goes: the panel closes, an export starts, the files are let go', () => {
    vi.spyOn(HTMLMediaElement.prototype, 'play').mockResolvedValue(undefined)
    const pause = vi.spyOn(HTMLMediaElement.prototype, 'pause').mockImplementation(() => {})
    Object.assign(URL, { createObjectURL: vi.fn(() => 'blob:file'), revokeObjectURL: vi.fn() })
    const last = result({ settings: { format: 'both', shape: 'loop', passes: 1, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 } })
    const { view, props } = panel({ result: last })
    const show = (next: Partial<PanelProps>) =>
      view.rerender(
        <div data-lm-theme="graphite">
          <div className="al-bar">
            <ExportPanel {...props} {...next} />
          </div>
        </div>,
      )
    const playing = () => button('export-play-wav').textContent === 'Stop'

    fireEvent.click(button('export-play-wav'))
    expect(playing()).toBe(true)
    show({ open: false })
    expect(pause).toHaveBeenCalledTimes(1)
    expect(URL.revokeObjectURL).toHaveBeenCalledTimes(1)
    show({ open: true })
    expect(playing()).toBe(false)

    fireEvent.click(button('export-play-wav'))
    expect(playing()).toBe(true)
    show({ startedAt: 0, progress: { phase: 'rendering', fraction: 0, renderedSec: 0, totalSec: 0 } })
    expect(pause).toHaveBeenCalledTimes(2)
    show({})
    expect(playing()).toBe(false)

    fireEvent.click(button('export-play-wav'))
    expect(playing()).toBe(true)
    // A new session lets the last export's files go.
    show({ result: null })
    expect(pause).toHaveBeenCalledTimes(3)
    show({})
    expect(playing()).toBe(false)
  })

  it('plays a one shot once', () => {
    const play = vi.spyOn(HTMLMediaElement.prototype, 'play').mockResolvedValue(undefined)
    vi.spyOn(HTMLMediaElement.prototype, 'pause').mockImplementation(() => {})
    Object.assign(URL, { createObjectURL: vi.fn(() => 'blob:file'), revokeObjectURL: vi.fn() })
    panel({ result: result() })
    fireEvent.click(button('export-play-wav'))
    expect((play.mock.contexts[0] as HTMLAudioElement).loop).toBe(false)
  })

  it('says why an export wrote nothing', () => {
    panel({ error: 'A sound is still loading. Try again in a moment.' })
    expect(text('export-error')).toBe('A sound is still loading. Try again in a moment.')
    expect(screen.getByTestId('export-error').getAttribute('role')).toBe('alert')
  })

  it('leaves room beside a file for something else to do with it', () => {
    const last = result()
    panel({
      result: last,
      fileActions: (written, whole) => (
        <button type="button" data-testid={`upload-${written.format}`} data-lm-info="Sends the file on.">
          {whole.files.length} to send
        </button>
      ),
    })
    expect(text('upload-wav')).toBe('2 to send')
    expect(text('upload-mp3')).toBe('2 to send')
  })

  it('offers a fade in: off, the whole piece or by layer, with its seconds once it is on', () => {
    const { onSettingsChange, view, props } = panel()
    expect(button('export-fade-in-off').getAttribute('aria-checked')).toBe('true')
    expect(['off', 'whole', 'layers'].map((value) => text(`export-fade-in-${value}`))).toEqual([
      'Off',
      'Whole piece',
      'By layer',
    ])
    // Off: the file starts as the piece does, and there is nothing to set.
    expect(screen.queryByTestId('export-fade-in-sec')).toBeNull()
    expect(screen.queryByTestId('export-fade-in-line')).toBeNull()
    fireEvent.click(button('export-fade-in-layers'))
    expect(onSettingsChange).toHaveBeenLastCalledWith({ fadeIn: 'layers' })
    expect(button('export-fade-in-layers').getAttribute('data-lm-info')).toContain('cut in three by height')

    view.rerender(
      <div data-lm-theme="graphite">
        <div className="al-bar">
          <ExportPanel {...props} settings={{ ...DEFAULT_EXPORT_SETTINGS, fadeIn: 'layers' }} />
        </div>
      </div>,
    )
    expect(button('export-fade-in-layers').getAttribute('aria-checked')).toBe('true')
    const field = screen.getByTestId('export-fade-in-sec') as HTMLInputElement
    expect(field.value).toBe(String(FADE_IN_SEC))
    expect(field.max).toBe(String(FADE_IN_MAX_SEC))
    expect(text('export-fade-in-line')).toBe(
      'The back of the field comes in first, then the front, then the middle, each on a slow fade. All of it is there after 30 seconds.',
    )
    // Coming in adds nothing to the file's length.
    expect(text('export-length-line')).toBe('0:32 + tail')
    fireEvent.click(button('export-fade-in-longer'))
    expect(onSettingsChange).toHaveBeenLastCalledWith({ fadeInSec: 35 })
    fireEvent.click(button('export-fade-in-shorter'))
    expect(onSettingsChange).toHaveBeenLastCalledWith({ fadeInSec: 25 })
    fireEvent.change(field, { target: { value: '42' } })
    expect(onSettingsChange).toHaveBeenLastCalledWith({ fadeInSec: 42 })
    const calls = onSettingsChange.mock.calls.length
    for (const typed of ['', '0', String(FADE_IN_MAX_SEC + 1), '2.5']) {
      fireEvent.change(field, { target: { value: typed } })
    }
    expect(onSettingsChange).toHaveBeenCalledTimes(calls)
  })

  it('says what a fade in does to the start of the file', () => {
    const settings = { ...DEFAULT_EXPORT_SETTINGS, passes: 2 }
    expect(fadeInLine(settings)).toBeNull()
    expect(fadeInLine({ ...settings, fadeIn: 'whole', fadeInSec: 20 })).toBe(
      'The whole file comes up from silence over 20 seconds.',
    )
    expect(fadeInLine({ ...settings, fadeIn: 'whole', fadeInSec: 1 })).toContain('over 1 second.')
    // Never longer than the passes: one pass is 32 s.
    expect(fadeInLine({ ...settings, passes: 1, fadeIn: 'layers', fadeInSec: 120 })).toContain('after 32 seconds.')
    expect(fadeInLine({ ...settings, shape: 'fade-out', fadeIn: 'layers', fadeInSec: 120 })).toContain(
      'after 64 seconds.',
    )
  })

  it('has no fade in for a loop, and says why', () => {
    panel({ settings: { ...DEFAULT_EXPORT_SETTINGS, shape: 'loop', fadeIn: 'layers' } })
    // The choice is kept for the other shapes, and cannot be turned here.
    expect(button('export-fade-in-layers').getAttribute('aria-checked')).toBe('true')
    expect(['off', 'whole', 'layers'].every((value) => button(`export-fade-in-${value}`).disabled)).toBe(true)
    expect(screen.queryByTestId('export-fade-in-sec')).toBeNull()
    expect(text('export-fade-in-line')).toBe('A loop has no fade in: its start follows its end.')
    expect(button('export-fade-in-layers').getAttribute('data-lm-info')).toContain('A loop has no fade in')
    cleanup()
    // With the fade in off there is nothing to say about it.
    panel({ settings: { ...DEFAULT_EXPORT_SETTINGS, shape: 'loop' } })
    expect(screen.queryByTestId('export-fade-in-line')).toBeNull()
  })

  it('says in the info view what every control does, in every state', () => {
    const states: Partial<PanelProps>[] = [
      {},
      { enabled: false },
      { open: false },
      { settings: { format: 'both', shape: 'loop', passes: 3, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 } },
      { settings: { format: 'wav', shape: 'loop', passes: 3, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 }, comesRound: 19 },
      { settings: { format: 'mp3', shape: 'fade-out', passes: 5, fadeSec: 45, fadeIn: 'off', fadeInSec: 30 } },
      { settings: { ...DEFAULT_EXPORT_SETTINGS, fadeIn: 'whole' } },
      { settings: { ...DEFAULT_EXPORT_SETTINGS, shape: 'fade-out', fadeIn: 'layers', fadeInSec: 90 } },
      { settings: { ...DEFAULT_EXPORT_SETTINGS, shape: 'loop', fadeIn: 'layers' } },
      {
        settings: { format: 'wav', shape: 'fade-out', passes: 2, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 },
        startedAt: 0,
        progress: { phase: 'rendering', fraction: 0.2, renderedSec: 12, totalSec: 84 },
      },
      { startedAt: 0, progress: { phase: 'encoding', fraction: 0.9, renderedSec: 64, totalSec: 64 } },
      { result: result() },
      { result: result({ settings: { format: 'both', shape: 'loop', passes: 1, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 } }), error: 'It failed.' },
    ]
    for (const state of states) {
      const { view } = panel(state)
      // The panel hangs from the shell, outside the bar its cell is in.
      expect(undescribedControls(view.baseElement), JSON.stringify(Object.keys(state))).toEqual([])
      for (const described of view.baseElement.querySelectorAll('[data-lm-info]')) {
        expect(described.getAttribute('data-lm-info')?.length, described.outerHTML.slice(0, 120)).toBeLessThan(420)
      }
      cleanup()
    }
  })

  it('names the keys that export on the cell and on the export itself', () => {
    panel()
    const keys = formatShortcutKeys(shortcutKeys('session.export'), isMacPlatform())
    expect(button('export').getAttribute('data-lm-info')).toContain(`Key: ${keys}.`)
    expect(button('export-run').getAttribute('data-lm-info')).toContain(`Key: ${keys}.`)
  })
})

describe('export settings', () => {
  function memory(): Storage & { data: Map<string, string> } {
    const data = new Map<string, string>()
    return {
      data,
      getItem: (key: string) => data.get(key) ?? null,
      setItem: (key: string, value: string) => void data.set(key, value),
    } as unknown as Storage & { data: Map<string, string> }
  }

  it('starts as a WAV of one pass, played once', () => {
    expect(DEFAULT_EXPORT_SETTINGS).toEqual({
      format: 'wav',
      shape: 'one-shot',
      passes: 1,
      fadeSec: 20,
      fadeIn: 'off',
      fadeInSec: 30,
    })
    expect(readStoredExportChoices(null)).toEqual({ format: 'wav', shape: 'one-shot', fadeSec: 20, fadeIn: 'off', fadeInSec: 30 })
  })

  it('keeps the format, the shape and the fade in the browser', () => {
    const storage = memory()
    storeExportChoices(storage, { format: 'both', shape: 'loop', fadeSec: 20, fadeIn: 'off', fadeInSec: 30 })
    expect(readStoredExportChoices(storage)).toEqual({ format: 'both', shape: 'loop', fadeSec: 20, fadeIn: 'off', fadeInSec: 30 })
    expect([...storage.data.keys()]).toEqual(['ambient-live.export'])
    storeExportChoices(storage, { format: 'mp3', shape: 'fade-out', fadeSec: 45, fadeIn: 'off', fadeInSec: 30 })
    expect(readStoredExportChoices(storage)).toEqual({ format: 'mp3', shape: 'fade-out', fadeSec: 45, fadeIn: 'off', fadeInSec: 30 })
  })

  it('keeps how an export comes in, and for how long', () => {
    const storage = memory()
    const choices = { format: 'wav', shape: 'fade-out', fadeSec: 20, fadeIn: 'layers', fadeInSec: 45 } as const
    storeExportChoices(storage, choices)
    expect(readStoredExportChoices(storage)).toEqual(choices)
    // Choices kept before there was a fade in, and ones it does not know, are the default: off, thirty seconds.
    storage.setItem('ambient-live.export', JSON.stringify({ format: 'wav', shape: 'fade-out', fadeSec: 20, fadeIn: 'off', fadeInSec: 30 }))
    expect(readStoredExportChoices(storage)).toMatchObject({ fadeIn: 'off', fadeInSec: FADE_IN_SEC })
    storage.setItem('ambient-live.export', JSON.stringify({ fadeIn: 'sideways', fadeInSec: '12' }))
    expect(readStoredExportChoices(storage)).toMatchObject({ fadeIn: 'off', fadeInSec: FADE_IN_SEC })
    storage.setItem('ambient-live.export', JSON.stringify({ fadeIn: 'whole', fadeInSec: 900 }))
    expect(readStoredExportChoices(storage)).toMatchObject({ fadeIn: 'whole', fadeInSec: FADE_IN_MAX_SEC })
    // Its − and + move on the fives, within its own bounds.
    expect(steppedFadeInSec(30, 1)).toBe(35)
    expect(steppedFadeInSec(32, -1)).toBe(30)
    expect(steppedFadeInSec(FADE_IN_MAX_SEC, 1)).toBe(FADE_IN_MAX_SEC)
    expect(steppedFadeInSec(3, -1)).toBe(1)
    // A loop has none, and one is never longer than the passes.
    expect(fadeInFor({ shape: 'loop', fadeIn: 'layers' })).toBe('off')
    expect(fadeInFor({ shape: 'fade-out', fadeIn: 'layers' })).toBe('layers')
    expect(fadeInSecFor({ passes: 1, fadeInSec: 120 })).toBe(32)
    expect(fadeInSecFor({ passes: 5, fadeInSec: 120 })).toBe(120)
  })

  it('reads choices kept before there was a fade, and a fade that is none, as the default fade', () => {
    const storage = memory()
    storage.setItem('ambient-live.export', JSON.stringify({ format: 'both', shape: 'loop' }))
    expect(readStoredExportChoices(storage)).toEqual({ format: 'both', shape: 'loop', fadeSec: 20, fadeIn: 'off', fadeInSec: 30 })
    storage.setItem('ambient-live.export', JSON.stringify({ format: 'wav', shape: 'fade-out', fadeSec: '30' }))
    expect(readStoredExportChoices(storage)).toEqual({ format: 'wav', shape: 'fade-out', fadeSec: 20, fadeIn: 'off', fadeInSec: 30 })
    // One out of bounds is brought inside them.
    storage.setItem('ambient-live.export', JSON.stringify({ format: 'wav', shape: 'fade-out', fadeSec: 900, fadeIn: 'off', fadeInSec: 30 }))
    expect(readStoredExportChoices(storage).fadeSec).toBe(BOUNCE_FADE_MAX_SEC)
    storage.setItem('ambient-live.export', JSON.stringify({ format: 'wav', shape: 'fade-out', fadeSec: 0.2 }))
    expect(readStoredExportChoices(storage).fadeSec).toBe(1)
  })

  it('reads what it does not know as the default', () => {
    const storage = memory()
    storage.setItem('ambient-live.export', JSON.stringify({ format: 'flac', shape: 'loop' }))
    expect(readStoredExportChoices(storage)).toEqual({ format: 'wav', shape: 'loop', fadeSec: 20, fadeIn: 'off', fadeInSec: 30 })
    storage.setItem('ambient-live.export', 'not json')
    expect(readStoredExportChoices(storage)).toEqual({ format: 'wav', shape: 'one-shot', fadeSec: 20, fadeIn: 'off', fadeInSec: 30 })
    storage.setItem('ambient-live.export', 'null')
    expect(readStoredExportChoices(storage)).toEqual({ format: 'wav', shape: 'one-shot', fadeSec: 20, fadeIn: 'off', fadeInSec: 30 })
    const broken = {
      getItem: () => {
        throw new Error('no storage')
      },
      setItem: () => {
        throw new Error('no storage')
      },
    }
    expect(readStoredExportChoices(broken)).toEqual({ format: 'wav', shape: 'one-shot', fadeSec: 20, fadeIn: 'off', fadeInSec: 30 })
    expect(() => storeExportChoices(broken, { format: 'mp3', shape: 'loop', fadeSec: 20, fadeIn: 'off', fadeInSec: 30 })).not.toThrow()
  })

  it('knows the files of a format and the length of its passes', () => {
    expect(formatFiles('wav')).toEqual(['wav'])
    expect(formatFiles('mp3')).toEqual(['mp3'])
    expect(formatFiles('both')).toEqual(['wav', 'mp3'])
    expect(exportLengthSec(1)).toBe(32)
    expect(exportLengthSec(10)).toBe(320)
    expect(exportLengthSec(1000)).toBe(MAX_EXPORT_PASSES * 32)
  })

  it('finds the fewest passes after which lanes of their own length are back together', () => {
    // Every lane the field's: nothing to find, any length comes round.
    expect(passesToComeRound([])).toBeUndefined()
    expect(passesToComeRound([32, 32])).toBeUndefined()
    expect(comesRoundAt(7, undefined)).toBe(true)
    // What Realign's 10 minutes gives two sounds at 120 bpm: 19 passes of the field hold 16 of the second lane.
    const plan = realignPlan('10m', 3, 32)
    expect(passesToComeRound(plan.lengthsSec.slice(0, 2))).toBe(19)
    expect(passesToComeRound(plan.lengthsSec)).toBe(19)
    expect(comesRoundAt(19, 19)).toBe(true)
    expect(comesRoundAt(38, 19)).toBe(true)
    expect(comesRoundAt(20, 19)).toBe(false)
    // At another tempo the field and its lanes are other lengths, and it is still the plan's passes.
    for (const loopSec of [16, 25.6, 96]) {
      const at = realignPlan('10m', 3, loopSec)
      expect(passesToComeRound(at.lengthsSec, loopSec), String(loopSec)).toBe(
        Math.round(at.meetsEverySec([0, 1, 2]) / loopSec),
      )
    }
    // A long piece has room for fewer passes: lanes of 960 and 1,200 s meet after five, and four fit.
    expect(passesToComeRound([960, 1200], 960)).toBeNull()
    expect(passesToComeRound([480, 600], 480)).toBe(5)
    // An hour is more passes than an export holds, and Never never meets.
    expect(passesToComeRound(realignPlan('1h', 2, 32).lengthsSec)).toBeNull()
    expect(passesToComeRound(realignPlan('never', 2, 32).lengthsSec)).toBeNull()
    expect(comesRoundAt(40, null)).toBe(false)
  })
})

describe('runExport', () => {
  const SAMPLE_RATE = 48000
  const live = { document: new ScoreDocument(createArrangementScore()) } as unknown as LiveEngine
  const audio = {
    channels: [new Float32Array(SAMPLE_RATE).fill(0.25), new Float32Array(SAMPLE_RATE).fill(0.25)],
    sampleRate: SAMPLE_RATE,
  }

  function deps(settings: ExportSettings) {
    const asked: unknown[] = []
    let clock = 1000
    return {
      asked,
      deps: {
        render: async (_live: LiveEngine, options: BounceOptions) => {
          asked.push({
            passes: options.passes,
            shape: options.shape,
            ...(options.shape === 'fade-out' ? { fadeSec: options.fadeSec } : {}),
            ...(options.fadeIn === 'off' ? {} : { fadeIn: options.fadeIn, fadeInSec: options.fadeInSec }),
            ...(options.heights ? { heights: [...options.heights] } : {}),
            ...(options.ceilingDb === undefined ? {} : { ceilingDb: options.ceilingDb }),
            notes: options.notes,
          })
          options.onProgress?.({ renderedSec: 0, totalSec: 64 })
          options.onProgress?.({ renderedSec: 32, totalSec: 64 })
          options.onProgress?.({ renderedSec: 64, totalSec: 64 })
          const rendered: Rendered = {
            audio,
            durationSec: 1,
            arrangementSec: 1,
            passSec: 1,
            passes: settings.passes,
            shape: settings.shape,
            // The render keeps a fade within what a fade may be.
            fadeSec: settings.shape === 'fade-out' ? Math.min(BOUNCE_FADE_MAX_SEC, settings.fadeSec) : 0,
            // The render gives a loop no fade in, and keeps one within the passes.
            fadeIn: options.fadeIn ?? 'off',
            fadeInSec: options.fadeIn === 'off' ? 0 : Math.min(settings.fadeInSec, settings.passes * 32),
            fadeInLayers: options.fadeIn === 'layers' ? 2 : 0,
            peak: 0.25,
            // What the Master limiter's Auto gain turned the render up by.
            autoGainDb: 4.5,
            silent: [],
          }
          return rendered
        },
        measure: async (_audio: unknown, options: { onProgress: (fraction: number) => void }) => {
          options.onProgress(0.5)
          return { integratedLufs: -12.5, truePeak: 0.26 }
        },
        mp3: async (_audio: unknown, options: { onProgress: (fraction: number) => void }) => {
          options.onProgress(0.5)
          options.onProgress(1)
          return new Uint8Array([0xff, 0xfb, 0xe4, 0]).buffer
        },
        now: () => (clock += 500),
        date: () => new Date(2026, 9, 2, 7, 12),
      },
    }
  }

  it('renders once and writes the WAV and the MP3 from that render, under one name', async () => {
    const settings: ExportSettings = { format: 'both', shape: 'loop', passes: 2, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 }
    const { deps: with_, asked } = deps(settings)
    const told: ExportProgress[] = []
    const done = await runExport(live, settings, NO_NOTES, (progress) => told.push(progress), with_)

    // One render for both files, held where the MP3 needs it.
    expect(asked).toEqual([{ passes: 2, shape: 'loop', ceilingDb: -1, notes: NO_NOTES }])
    expect(done.files.map((written) => [written.format, written.name, written.blob.type])).toEqual([
      ['wav', 'ambient-town-2026-10-02-0712.wav', 'audio/wav'],
      ['mp3', 'ambient-town-2026-10-02-0712.mp3', 'audio/mpeg'],
    ])
    // A 24-bit stereo second and its header; the MP3 is what the encoder gave.
    expect(done.files[0].blob.size).toBe(44 + SAMPLE_RATE * 2 * 3)
    expect(done.files[1].blob.size).toBe(4)
    expect(done).toMatchObject({
      settings,
      durationSec: 1,
      peak: 0.25,
      truePeak: 0.26,
      integratedLufs: -12.5,
      // The render's own word on its auto gain, carried to the result.
      autoGainDb: 4.5,
      at: new Date(2026, 9, 2, 7, 12),
    })
    expect(done.tookMs).toBe(500)

    // The bar only ever moves forward, through each step in turn, to the end.
    expect(told.map((progress) => progress.phase).filter((phase, at, all) => phase !== all[at - 1])).toEqual([
      'rendering',
      'measuring',
      'encoding',
    ])
    const fractions = told.map((progress) => progress.fraction)
    expect(fractions).toEqual([...fractions].sort((a, b) => a - b))
    expect(fractions[0]).toBe(0)
    expect(fractions[fractions.length - 1]).toBe(1)
    expect(told.find((progress) => progress.renderedSec === 32)).toMatchObject({
      phase: 'rendering',
      totalSec: 64,
      fraction: 0.35,
    })
  })

  it('writes only the file that is asked for', async () => {
    const wav = deps({ format: 'wav', shape: 'one-shot', passes: 1, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 })
    const mp3Called = vi.spyOn(wav.deps, 'mp3')
    const told: ExportProgress[] = []
    const only = await runExport(
      live,
      { format: 'wav', shape: 'one-shot', passes: 1, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 },
      NO_NOTES,
      (progress) => told.push(progress),
      wav.deps,
    )
    expect(only.files.map((written) => written.format)).toEqual(['wav'])
    expect(mp3Called).not.toHaveBeenCalled()
    // Without an MP3 to write, the render is nearly the whole bar.
    expect(told.find((progress) => progress.renderedSec === 32)?.fraction).toBe(0.45)
    expect(told[told.length - 1].fraction).toBe(1)

    const mp3 = deps({ format: 'mp3', shape: 'one-shot', passes: 1, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 })
    const lossy = await runExport(live, { format: 'mp3', shape: 'one-shot', passes: 1, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 }, NO_NOTES, undefined, mp3.deps)
    expect(lossy.files.map((written) => written.name)).toEqual(['ambient-town-2026-10-02-0712.mp3'])
    // A render that will be an MP3 is asked to leave the encoding its decibel; a WAV alone is not.
    expect(mp3.asked).toEqual([{ passes: 1, shape: 'one-shot', ceilingDb: -1, notes: NO_NOTES }])
    expect(wav.asked).toEqual([{ passes: 1, shape: 'one-shot', notes: NO_NOTES }])
  })

  it('measures the wave of the sound it writes, and a file made from the export carries it', async () => {
    const settings: ExportSettings = { format: 'both', shape: 'one-shot', passes: 1, fadeSec: 20, fadeIn: 'off', fadeInSec: 30 }
    const { deps: with_ } = deps(settings)
    // A second that is half as loud in its second half.
    const stepped = new Float32Array(SAMPLE_RATE).fill(0.5)
    stepped.fill(0.25, SAMPLE_RATE / 2)
    const done = await runExport(live, settings, NO_NOTES, undefined, {
      ...with_,
      render: async (engine: LiveEngine, options: BounceOptions) => ({
        ...(await with_.render(engine, options)),
        audio: { channels: [stepped, stepped], sampleRate: SAMPLE_RATE },
      }),
    })

    expect(done.wave).toHaveLength(120)
    expect(done.wave.slice(0, 60)).toEqual(new Array(60).fill(100))
    expect(done.wave.slice(60)).toEqual(new Array(60).fill(50))

    // Whichever file is sent on, it is the same sound: the wave goes with it.
    const [wav, mp3] = done.files
    expect(renderedFile(done, mp3)).toEqual({ blob: mp3.blob, name: mp3.name, durationSec: 1, peak: 0.25, wave: done.wave })
    expect(renderedFile(done, wav).wave).toHaveLength(120)
  })

  it('asks a fade-out for its fade, and says of the files how long the fade was', async () => {
    const settings: ExportSettings = { format: 'wav', shape: 'fade-out', passes: 5, fadeSec: 45, fadeIn: 'off', fadeInSec: 30 }
    const { deps: with_, asked } = deps(settings)
    const done = await runExport(live, settings, NO_NOTES, undefined, with_)
    expect(asked).toEqual([{ passes: 5, shape: 'fade-out', fadeSec: 45, notes: NO_NOTES }])
    expect(done.settings).toEqual(settings)

    // A fade asked for past its bounds is rendered within them, and the files say which.
    const long: ExportSettings = { ...settings, fadeSec: 900 }
    const longer = deps(long)
    expect((await runExport(live, long, NO_NOTES, undefined, longer.deps)).settings.fadeSec).toBe(BOUNCE_FADE_MAX_SEC)

    // Another shape has no fade; the one the panel keeps for later stays as it is.
    const loop: ExportSettings = { format: 'wav', shape: 'loop', passes: 2, fadeSec: 45, fadeIn: 'off', fadeInSec: 30 }
    const looped = deps(loop)
    expect((await runExport(live, loop, NO_NOTES, undefined, looped.deps)).settings).toEqual(loop)
  })

  it('asks for the fade in, hands a build by layer the height of every stroke, and says what the file got', async () => {
    const whole: ExportSettings = { ...DEFAULT_EXPORT_SETTINGS, fadeIn: 'whole', fadeInSec: 45 }
    const first = deps(whole)
    const done = await runExport(live, whole, NO_NOTES, undefined, first.deps)
    // One fade over the whole file needs no heights.
    expect(first.asked).toEqual([{ passes: 1, shape: 'one-shot', fadeIn: 'whole', fadeInSec: 45, notes: NO_NOTES }])
    // One pass is 32 s: the fade in is held to it, and the files say so.
    expect(done.settings).toEqual({ ...whole, fadeInSec: 32 })
    expect(done.fadeInLayers).toBe(0)
    expect(summarizeExport(done).fadeIn).toEqual({ how: 'whole', sec: 32 })

    // By layer: where each stroke sits on the field goes with it, read off the piece.
    const document = new ScoreDocument(createArrangementScore())
    const stroke = (id: string, row: number, rows: number): SampleRegion => ({
      ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 0, sourceDurationSec: 10 }),
      id,
      row,
      rows,
    })
    document.apply({ type: 'batch', ops: soundOps(document.score, { sampleId: 7, name: 'Rain' }) })
    document.apply({
      type: 'batch',
      ops: arrangementOps(document.score, [stroke('top', 0, 2), stroke('low', 20, 4)]),
    })
    const painted = { document } as unknown as LiveEngine
    const layers: ExportSettings = { ...DEFAULT_EXPORT_SETTINGS, passes: 2, fadeIn: 'layers', fadeInSec: 40 }
    const second = deps(layers)
    const built = await runExport(painted, layers, NO_NOTES, undefined, second.deps)
    expect(second.asked).toEqual([
      {
        passes: 2,
        shape: 'one-shot',
        fadeIn: 'layers',
        fadeInSec: 40,
        // The middle of each stroke, in rows from the top.
        heights: [
          ['top', 1],
          ['low', 22],
        ],
        notes: NO_NOTES,
      },
    ])
    expect(built.settings).toEqual(layers)
    expect(built.fadeInLayers).toBe(2)
    expect(summarizeExport(built).fadeIn).toEqual({ how: 'layers', sec: 40, layers: 2 })

    // A loop is asked for none; the choice the panel keeps for the other shapes stays as it is.
    const loop: ExportSettings = { ...layers, shape: 'loop' }
    const third = deps(loop)
    const looped = await runExport(painted, loop, NO_NOTES, undefined, third.deps)
    expect(third.asked).toEqual([{ passes: 2, shape: 'loop', notes: NO_NOTES }])
    expect(looped.settings).toEqual(loop)
    expect(summarizeExport(looped)).not.toHaveProperty('fadeIn')
  })

  it('does not wait for a sound that could not be read, and says which is silent in the files and why', async () => {
    const document = new ScoreDocument(createArrangementScore())
    document.apply({ type: 'batch', ops: soundOps(document.score, { sampleId: 7, name: 'Take 1' }) })
    const painted = { document } as unknown as LiveEngine
    const why = 'This take is no longer kept in this browser.'
    const { deps: with_ } = deps(DEFAULT_EXPORT_SETTINGS)
    const render = with_.render
    const gone: boolean[] = []
    with_.render = async (live, options) => {
      // The render is told which of the sounds without audio will never have any.
      gone.push(options.gone?.(7) === true, options.gone?.(9) === true)
      return { ...(await render(live, options)), silent: [7] }
    }
    const done = await runExport(painted, DEFAULT_EXPORT_SETTINGS, NO_NOTES, undefined, with_, new Map([[7, why]]))
    expect(gone).toEqual([true, false])
    expect(done.silentNote).toBe(`“Take 1” is silent here: ${why}`)
    expect(summarizeExport(done).warning).toBe(done.silentNote)

    // Nothing is known to be unreadable: every sound without audio is waited for, and none is silent.
    const { deps: plain } = deps(DEFAULT_EXPORT_SETTINGS)
    const waited = plain.render
    plain.render = async (live, options) => {
      gone.push(options.gone?.(7) === true)
      return waited(live, options)
    }
    expect((await runExport(painted, DEFAULT_EXPORT_SETTINGS, NO_NOTES, undefined, plain)).silentNote).toBeNull()
    expect(gone).toEqual([true, false, false])
  })

  it('names a silent sound as the piece that was exported has it, though another piece is open by the end', async () => {
    const document = new ScoreDocument(createArrangementScore())
    document.apply({ type: 'batch', ops: soundOps(document.score, { sampleId: 7, name: 'Take 1' }) })
    const painted = { document } as unknown as LiveEngine
    const why = 'This take is no longer kept in this browser.'
    const { deps: with_ } = deps(DEFAULT_EXPORT_SETTINGS)
    const render = with_.render
    with_.render = async (live, options) => {
      const rendered = await render(live, options)
      // A new session is started while the file is made.
      document.load(createArrangementScore())
      return { ...rendered, silent: [7] }
    }
    const done = await runExport(painted, DEFAULT_EXPORT_SETTINGS, NO_NOTES, undefined, with_, new Map([[7, why]]))
    expect(done.silentNote).toBe(`“Take 1” is silent here: ${why}`)
  })

  it('says where a Tamer left on Listen is all the files hold, and of the keys only when notes play them', async () => {
    const document = new ScoreDocument(createArrangementScore())
    const painted = { document } as unknown as LiveEngine
    const exported = async (notes = NO_NOTES) =>
      runExport(painted, DEFAULT_EXPORT_SETTINGS, notes, undefined, deps(DEFAULT_EXPORT_SETTINGS).deps)
    const tamer = (id: string, listen: number) => ({ id, deviceId: 'tamer', params: { listen }, bypass: false })
    const said = (where: string) =>
      `Listen is on in the Tamer on ${where}: this export holds only what the Tamer takes away there. For the sound itself, turn Listen off and export again.`

    // No Tamer, then one that is not on Listen: nothing to say.
    expect((await exported()).listenNote).toBeNull()
    document.apply({ type: 'device.add', owner: MASTER_OWNER, device: tamer('tamer-1', 0) })
    expect((await exported()).listenNote).toBeNull()

    // Listen is a knob of the piece like any other: the export is made as it stands, and says so.
    document.apply({ type: 'device.setParams', device: 'tamer-1', params: { listen: 1 } })
    const done = await exported()
    expect(done.listenNote).toBe(said('the Master'))
    expect(summarizeExport(done).warning).toBe(done.listenNote)

    // The keys are in a file only for the notes the latch holds and the chords.
    document.apply({ type: 'device.add', owner: SYNTH_TRACK, device: tamer('tamer-2', 1) })
    expect((await exported()).listenNote).toBe(said('the Master'))
    const held = { held: [{ note: 60, gain: 1 }], chords: null }
    expect((await exported(held)).listenNote).toBe(said('Keys and the Master'))
  })

  it('says of the piece as it stood when the render began: what is changed while the files are made is not in them', async () => {
    const document = new ScoreDocument(createArrangementScore())
    document.apply({ type: 'batch', ops: soundOps(document.score, { sampleId: 7, name: 'Take 1' }) })
    document.apply({
      type: 'device.add',
      owner: MASTER_OWNER,
      device: { id: 'tamer-1', deviceId: 'tamer', params: { listen: 1 }, bypass: false },
    })
    const painted = { document } as unknown as LiveEngine
    const why = 'This take is no longer kept in this browser.'
    /** An export during whose render `change` is made to the piece. */
    const exported = async (change: () => void) => {
      const { deps: with_ } = deps(DEFAULT_EXPORT_SETTINGS)
      const render = with_.render
      with_.render = async (live, options) => {
        const rendered = await render(live, options)
        change()
        return { ...rendered, silent: [7] }
      }
      return runExport(painted, DEFAULT_EXPORT_SETTINGS, NO_NOTES, undefined, with_, new Map([[7, why]]))
    }

    // Listen switched off while the render runs: the files were begun with it on, and still say so.
    const off = await exported(() =>
      document.apply({ type: 'device.setParams', device: 'tamer-1', params: { listen: 0 } }),
    )
    expect(off.listenNote).toContain('Listen is on in the Tamer on the Master')

    // Switched on while it runs: these files hold the sound itself.
    const on = await exported(() =>
      document.apply({ type: 'device.setParams', device: 'tamer-1', params: { listen: 1 } }),
    )
    expect(on.listenNote).toBeNull()

    // Another piece on the field by the time the files are written: the silent sound keeps the name it had in this one.
    const left = await exported(() => document.load(createArrangementScore()))
    expect(left.silentNote).toBe(`“Take 1” is silent here: ${why}`)
    expect(left.listenNote).toContain('Listen is on in the Tamer on the Master')
  })

  it('fails as the render does, with nothing written', async () => {
    const { deps: with_ } = deps(DEFAULT_EXPORT_SETTINGS)
    with_.render = async () => {
      throw new Error('Nothing to export: paint a stroke first.')
    }
    await expect(runExport(live, DEFAULT_EXPORT_SETTINGS, NO_NOTES, undefined, with_)).rejects.toThrow(
      'Nothing to export: paint a stroke first.',
    )
  })
})

describe('export file', () => {
  it('names the files after the local date and time', () => {
    expect(bounceFileName(new Date(2026, 9, 1, 14, 54))).toBe('ambient-town-2026-10-01-1454.wav')
    expect(bounceFileName(new Date(2027, 0, 9, 7, 5))).toBe('ambient-town-2027-01-09-0705.wav')
    expect(exportFileName(new Date(2026, 9, 1, 14, 54), 'mp3')).toBe('ambient-town-2026-10-01-1454.mp3')
  })

  it('prints a length as minutes and seconds', () => {
    expect(formatDuration(0)).toBe('0:00')
    expect(formatDuration(46.6)).toBe('0:47')
    expect(formatDuration(62)).toBe('1:02')
    expect(formatDuration(600)).toBe('10:00')
  })

  it('prints sizes, times and levels the way a person reads them', () => {
    expect(formatFileSize(812)).toBe('812 B')
    expect(formatFileSize(240_000)).toBe('240 KB')
    expect(formatFileSize(999_600)).toBe('1.0 MB')
    expect(formatFileSize(17_280_044)).toBe('17.3 MB')
    expect(formatFileSize(340_000_000)).toBe('340 MB')
    expect(formatTook(840)).toBe('0.8 s')
    expect(formatTook(12_400)).toBe('12 s')
    expect(formatTook(125_000)).toBe('2:05')
    expect(formatDb(-3.14)).toBe('-3.1 dB')
    expect(formatDb(0.42)).toBe('+0.4 dB')
    expect(formatDb(-Infinity)).toBe('-∞ dB')
    expect(formatLufs(-16.27)).toBe('-16.3 LUFS')
    expect(formatLufs(-Infinity)).toBe('too quiet to measure')
  })

  it('reports how far a file is over full scale, and nothing when it is under', () => {
    expect(overFullScaleDb(0.5)).toBe(0)
    expect(overFullScaleDb(1)).toBe(0)
    expect(overFullScaleDb(2)).toBeCloseTo(6.02, 2)
  })

  it('warns about a level only when something will be heard of it', () => {
    const wav = [file('wav', 10)]
    const both = [file('wav', 10), file('mp3', 10)]
    expect(levelWarning({ peak: 0.5, truePeak: 0.5, files: both })).toBeNull()
    expect(levelWarning({ peak: 0.95, truePeak: 0.99, files: wav })).toBeNull()
    expect(levelWarning({ peak: 0.95, truePeak: 0.99, files: both })).toContain('the MP3 may clip')
    // A piece resting on the master's limiter sits at -1 dB, give or take a meter: that is where it should be.
    const ceiling = 10 ** (-1 / 20)
    expect(levelWarning({ peak: 0.88, truePeak: ceiling, files: both })).toBeNull()
    expect(levelWarning({ peak: 0.88, truePeak: ceiling * 10 ** (0.05 / 20), files: both })).toBeNull()
    expect(levelWarning({ peak: 0.88, truePeak: ceiling * 10 ** (0.2 / 20), files: both })).toContain('the MP3 may clip')
    // Clipping is the louder problem, and is said alone.
    expect(levelWarning({ peak: 1.5, truePeak: 1.6, files: both })).toBe(
      'Clips by 3.5 dB: lower the master and export again.',
    )
  })

  it('says how far the limiter\'s Auto gain turned the file up, in the line and to whoever asks', () => {
    const plain = result()
    expect(resultLine(plain)).toBe('1:11 · -18.2 LUFS · peak -3.0 dB · took 6.2 s')
    expect(summarizeExport(plain)).not.toHaveProperty('autoGainDb')
    const lifted = result({ autoGainDb: 5.234 })
    expect(resultLine(lifted)).toBe('1:11 · -18.2 LUFS · peak -3.0 dB · auto gain +5.2 dB · took 6.2 s')
    expect(summarizeExport(lifted).autoGainDb).toBe(5.2)
    // On, with nothing to add: said, so a file at the ceiling already is not a puzzle.
    expect(resultLine(result({ autoGainDb: 0 }))).toContain('auto gain 0.0 dB')
    expect(summarizeExport(result({ autoGainDb: 0 })).autoGainDb).toBe(0)
  })

  it('warns of the sounds that are silent in a file beside what it says of its level', () => {
    const files = [file('wav', 10)]
    const silentNote = '“Take 1” is silent here: This take is no longer kept in this browser.'
    const listenNote = null
    expect(exportWarning({ peak: 0.5, truePeak: 0.5, files, silentNote: null, listenNote })).toBeNull()
    expect(exportWarning({ peak: 0.5, truePeak: 0.5, files, silentNote, listenNote })).toBe(silentNote)
    expect(exportWarning({ peak: 1.5, truePeak: 1.6, files, silentNote, listenNote })).toBe(
      `Clips by 3.5 dB: lower the master and export again. ${silentNote}`,
    )
  })

  it('warns where a file holds only what an effect takes away, after the rest', () => {
    const files = [file('wav', 10)]
    const silentNote = '“Take 1” is silent here: This take is no longer kept in this browser.'
    const listenNote = 'Listen is on in the Tamer on the Master.'
    expect(exportWarning({ peak: 0.5, truePeak: 0.5, files, silentNote: null, listenNote })).toBe(listenNote)
    expect(exportWarning({ peak: 1.5, truePeak: 1.6, files, silentNote, listenNote })).toBe(
      `Clips by 3.5 dB: lower the master and export again. ${silentNote} ${listenNote}`,
    )
  })

  it('says what was saved, and that it clips when it does', () => {
    expect(exportDoneNote('take.wav', { durationSec: 47, peak: 0.6 })).toEqual({
      kind: 'done',
      text: 'Saved take.wav (0:47)',
    })
    expect(exportDoneNote('take.wav', { durationSec: 47, peak: 1.26 }).text).toBe(
      'Saved take.wav (0:47, clips by 2.0 dB: lower the master)',
    )
    expect(exportDoneNote([{ name: 'take.wav' }, { name: 'take.mp3' }], { durationSec: 64, peak: 0.6 }).text).toBe(
      'Saved take.wav and take.mp3 (1:04)',
    )
  })

  it('sums an export up in plain numbers', () => {
    expect(summarizeExport(result())).toEqual({
      files: [
        { name: 'ambient-town-2026-10-02-0712.wav', bytes: 2_400_000 },
        { name: 'ambient-town-2026-10-02-0712.mp3', bytes: 240_000 },
      ],
      lengthSec: 71.4,
      loudnessLufs: -18.2,
      truePeakDb: -3,
      warning: null,
      tookSec: 6.2,
    })
    expect(summarizeExport(result({ integratedLufs: -Infinity, truePeak: 0, peak: 0 }))).toMatchObject({
      loudnessLufs: null,
      truePeakDb: null,
    })
  })

  it('hands the bytes to the browser as a named download and lets the URL go afterwards', () => {
    vi.useFakeTimers()
    const blobs: Blob[] = []
    const create = vi.fn((blob: Blob) => {
      blobs.push(blob)
      return 'blob:take'
    })
    const revoke = vi.fn()
    Object.assign(URL, { createObjectURL: create, revokeObjectURL: revoke })
    const clicked: { href: string; download: string }[] = []
    vi.spyOn(HTMLAnchorElement.prototype, 'click').mockImplementation(function (
      this: HTMLAnchorElement,
    ) {
      clicked.push({ href: this.href, download: this.download })
    })

    saveFile(new ArrayBuffer(44), 'take.wav', 'audio/wav')
    expect(clicked).toEqual([{ href: 'blob:take', download: 'take.wav' }])
    expect(blobs[0].size).toBe(44)
    expect(blobs[0].type).toBe('audio/wav')
    // The link does not stay in the page.
    expect(document.querySelector('a[download]')).toBeNull()
    expect(revoke).not.toHaveBeenCalled()
    vi.advanceTimersByTime(60_000)
    expect(revoke).toHaveBeenCalledWith('blob:take')

    // A file that was written keeps its bytes, and is handed over as it is.
    const kept = new Blob([new Uint8Array(8)], { type: 'audio/mpeg' })
    saveBlob(kept, 'take.mp3')
    expect(blobs[1]).toBe(kept)
    expect(clicked[1]).toEqual({ href: 'blob:take', download: 'take.mp3' })
  })
})
