// @vitest-environment jsdom
//
// The account's side of the Export panel: the lines under the exported
// files that say whether an export is kept, and the Kept page with what the
// account keeps, each to play, to save here and to delete.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import ExportPanel from '@/pages/live/export-panel'
import type { ExportResult } from '@/pages/live/export-file'
import { DEFAULT_EXPORT_SETTINGS } from '@/pages/live/export-settings'
import { KeepingLines, KeptPage, keepingLine } from '@/pages/live/kept-exports/kept-panel'
import { MEGABYTE, type KeptExport } from '@/pages/live/kept-exports/server'
import { KEEP_SIGNED_OUT, type KeptExports } from '@/pages/live/kept-exports/use-kept-exports'
import { undescribedControls } from './info-coverage'

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

const DUSK: KeptExport = {
  uid: 'made-up-export-0001',
  name: 'Dusk.wav',
  format: 'wav',
  status: 'kept',
  byteSize: 17_300_000,
  bytesReceived: 17_300_000,
  durationSec: 61.5,
  lufs: -16.4,
  peakDb: -1,
  piece: 'Dusk',
  madeOn: 'Mac app',
  keptAt: '2026-10-08T21:30:00Z',
  url: '/exports/made-up-export-0001/audio',
}
const DAWN: KeptExport = { ...DUSK, uid: 'made-up-export-0002', name: 'Dawn.mp3', format: 'mp3', byteSize: 1_400_000, piece: null, madeOn: 'Website', lufs: null }

/** The hook's state, as a page signed in with keeping on and nothing exported has it. */
function kept(patch: Partial<KeptExports> = {}): KeptExports {
  return {
    state: 'ready',
    keeping: true,
    setKeeping: vi.fn(),
    files: [],
    sending: false,
    canKeepLast: false,
    list: null,
    error: null,
    saving: null,
    exported: vi.fn(),
    keepLast: vi.fn(async () => {}),
    refresh: vi.fn(async () => {}),
    save: vi.fn(async () => {}),
    remove: vi.fn(async () => {}),
    forget: vi.fn(),
    ...patch,
  }
}

const LIST = { exports: [DUSK, DAWN], limits: { files: 100, bytes: 5120 * MEGABYTE, fileBytes: 1200 * MEGABYTE }, used: { files: 2, bytes: 18_700_000 } }

const text = (testId: string) => screen.getByTestId(testId).textContent
const button = (testId: string) => screen.getByTestId(testId) as HTMLButtonElement
/** The word at the end of a switch's row, which is what it stands at. */
const stands = (testId: string) => screen.getByTestId(testId).querySelector('.al-panel__says')?.textContent

describe('the lines under the exported files', () => {
  it('say that exports are kept in the account, with a switch that turns it off', () => {
    const state = kept()
    const { container } = render(<KeepingLines kept={state} />)
    expect(text('export-keeping-line')).toBe('Exports are kept in your account')
    expect(button('export-keep-switch').getAttribute('aria-checked')).toBe('true')
    expect(stands('export-keep-switch')).toBe('On')
    expect(screen.queryByTestId('export-keep-now')).toBeNull()
    fireEvent.click(button('export-keep-switch'))
    expect(state.setKeeping).toHaveBeenCalledExactlyOnceWith(false)
    expect(undescribedControls(container)).toEqual([])
  })

  it('say where each file of the export stands, and why one was not kept', () => {
    const { container } = render(
      <KeepingLines
        kept={kept({
          files: [
            { uid: 'a', name: 'Dusk.wav', format: 'wav', state: { kind: 'sending', sentBytes: 4_000_000, totalBytes: 10_000_000 } },
            { uid: 'b', name: 'Dusk.mp3', format: 'mp3', state: { kind: 'failed', error: 'The server could not be reached.' } },
          ],
          sending: true,
          canKeepLast: true,
        })}
      />,
    )
    expect(text('export-keeping-wav')).toBe('WAV Sending to your account, 40%')
    expect(text('export-keeping-mp3')).toBe('MP3 Not kept: The server could not be reached.')
    expect(screen.getByTestId('export-keeping-mp3').getAttribute('role')).toBe('alert')
    expect(undescribedControls(container)).toEqual([])
  })

  it('say each state in words', () => {
    const file = { uid: 'a', name: 'Dusk.wav', format: 'wav' as const }
    expect(keepingLine({ ...file, state: { kind: 'waiting' } })).toBe('Waiting to be sent')
    expect(keepingLine({ ...file, state: { kind: 'kept' } })).toBe('In your account')
    expect(keepingLine({ ...file, state: { kind: 'sending', sentBytes: 0, totalBytes: 0 } })).toBe('Sending to your account, 0%')
  })

  it('offer Keep for an export that did not go, which sends it', () => {
    const state = kept({ state: 'off', keeping: false, canKeepLast: true })
    const { container } = render(<KeepingLines kept={state} />)
    expect(text('export-keeping-line')).toBe('Exports stay on this computer')
    expect(stands('export-keep-switch')).toBe('Off')
    fireEvent.click(button('export-keep-now'))
    expect(state.keepLast).toHaveBeenCalledOnce()
    fireEvent.click(button('export-keep-switch'))
    expect(state.setKeeping).toHaveBeenCalledExactlyOnceWith(true)
    expect(undescribedControls(container)).toEqual([])
  })

  it('say to sign in where nobody is, and are not there at all without a server', () => {
    const signedOut = render(<KeepingLines kept={kept({ state: 'signed-out' })} />)
    // The slide is drawn by it, so it stands where the word does.
    expect(button('export-keep-switch').getAttribute('aria-checked')).toBe('false')
    expect(stands('export-keep-switch')).toBe('Off')
    expect(button('export-keep-switch').disabled).toBe(true)
    // The switch cannot be pressed and its words are in the ink of that: what to do about it is a line of its own.
    expect(text('export-keeping-line')).toBe(KEEP_SIGNED_OUT)
    expect(button('export-keep-switch').contains(screen.getByTestId('export-keeping-line'))).toBe(false)
    expect(screen.getByTestId('export-keeping-line').className).toBe('al-panel__status')
    expect(button('export-keep-switch').querySelector('.al-panel__label')!.textContent).toBe('Keep exports')
    expect(undescribedControls(signedOut.container)).toEqual([])
    signedOut.unmount()

    const none = render(<KeepingLines kept={kept({ state: 'no-server' })} />)
    expect(none.container.innerHTML).toBe('')
  })
})

describe('the Kept page', () => {
  it('lists what the account keeps, newest first, with how much room it takes', () => {
    const { container } = render(<KeptPage kept={kept({ list: LIST })} shown />)
    expect(text('kept-room')).toBe('2 of 100 files, 18.7 MB of 5.4 GB')
    const rows = screen.getAllByTestId('kept-export')
    expect(rows.map((row) => row.getAttribute('data-uid'))).toEqual([DUSK.uid, DAWN.uid])
    expect(rows[0].textContent).toBe('WAVDusk.wav1:0217.3 MBPlaySave')
    expect(rows[1].textContent).toBe('MP3Dawn.mp31:021.4 MBPlaySave')
    // Which piece, which machine and when are said of the row where it is pointed at.
    expect(rows[0].querySelector('[title]')!.getAttribute('title')).toBe('Dusk.wav. An export of Dusk made in the Mac app on 8 Oct 2026.')
    expect(rows[1].querySelector('[title]')!.getAttribute('title')).toBe('Dawn.mp3. An export made in the website on 8 Oct 2026.')
    expect(undescribedControls(container)).toEqual([])
  })

  it('says it is reading, that nothing is kept yet, or why the list could not be read', () => {
    const reading = render(<KeptPage kept={kept()} shown />)
    expect(text('kept-reading')).toBe('Reading what your account keeps.')
    reading.unmount()

    const none = render(<KeptPage kept={kept({ list: { ...LIST, exports: [], used: { files: 0, bytes: 0 } } })} shown />)
    expect(text('kept-none')).toContain('Nothing is kept yet.')
    expect(undescribedControls(none.container)).toEqual([])
    none.unmount()

    render(<KeptPage kept={kept({ error: 'The server could not be reached.' })} shown />)
    expect(text('kept-error')).toBe('The server could not be reached.')
    expect(screen.queryByTestId('kept-reading')).toBeNull()
  })

  it('says to sign in where nobody is', () => {
    render(<KeptPage kept={kept({ state: 'signed-out' })} shown />)
    expect(text('kept-signed-out')).toBe(KEEP_SIGNED_OUT)
    expect(screen.queryByTestId('kept-refresh')).toBeNull()
  })

  it('saves a kept export here, shows how far the fetch is, and reads the list again when asked', () => {
    const state = kept({ list: LIST })
    const view = render(<KeptPage kept={state} shown />)
    fireEvent.click(screen.getAllByTestId('kept-save')[1])
    expect(state.save).toHaveBeenCalledExactlyOnceWith(DAWN.uid)
    fireEvent.click(button('kept-refresh'))
    expect(state.refresh).toHaveBeenCalledOnce()

    view.rerender(<KeptPage kept={kept({ list: LIST, saving: { uid: DAWN.uid, fraction: 0.42 } })} shown />)
    const saves = screen.getAllByTestId('kept-save') as HTMLButtonElement[]
    expect(saves.map((save) => save.textContent)).toEqual(['Save', '42%'])
    // One file is fetched at a time.
    expect(saves.every((save) => save.disabled)).toBe(true)
  })

  it('deletes a kept export at the second press of its ×', () => {
    const state = kept({ list: LIST })
    render(<KeptPage kept={state} shown />)
    const cross = screen.getAllByTestId('kept-delete')[0]
    fireEvent.click(cross)
    expect(state.remove).not.toHaveBeenCalled()
    expect(cross.getAttribute('aria-label')).toBe('Delete Dusk.wav: press again')
    fireEvent.click(cross)
    expect(state.remove).toHaveBeenCalledExactlyOnceWith(DUSK.uid)
  })

  it('plays a kept export from its address in the account, one at a time, and stops when the page is put away', () => {
    const play = vi.spyOn(HTMLMediaElement.prototype, 'play').mockResolvedValue(undefined)
    const pause = vi.spyOn(HTMLMediaElement.prototype, 'pause').mockImplementation(() => {})
    const state = kept({ list: LIST })
    const view = render(<KeptPage kept={state} shown />)
    const plays = () => screen.getAllByTestId('kept-play')
    fireEvent.click(plays()[0])
    expect((play.mock.contexts[0] as HTMLAudioElement).src).toContain(DUSK.url)
    expect(plays().map((cell) => cell.textContent)).toEqual(['Stop', 'Play'])
    expect(plays()[0].getAttribute('aria-pressed')).toBe('true')

    fireEvent.click(plays()[1])
    expect(pause).toHaveBeenCalledTimes(1)
    expect((play.mock.contexts[1] as HTMLAudioElement).src).toContain(DAWN.url)
    expect(plays().map((cell) => cell.textContent)).toEqual(['Play', 'Stop'])

    view.rerender(<KeptPage kept={state} shown={false} />)
    expect(pause).toHaveBeenCalledTimes(2)
    expect(plays().map((cell) => cell.textContent)).toEqual(['Play', 'Play'])
  })
})

describe('the Export panel with an account', () => {
  type PanelProps = ComponentProps<typeof ExportPanel>

  function result(): ExportResult {
    return {
      files: [{ format: 'wav', name: 'Dusk.wav', blob: new Blob([new Uint8Array(2_400)], { type: 'audio/wav' }) }],
      settings: DEFAULT_EXPORT_SETTINGS,
      durationSec: 71.4,
      fadeInLayers: 0,
      peak: 0.7,
      truePeak: 0.71,
      integratedLufs: -18.24,
      wave: [],
      autoGainDb: null,
      tookMs: 6240,
      at: new Date(2026, 9, 2, 7, 12),
      silentNote: null,
      listenNote: null,
    }
  }

  function panel(props: Partial<PanelProps> = {}) {
    const all: PanelProps = {
      open: true,
      enabled: true,
      settings: DEFAULT_EXPORT_SETTINGS,
      progress: null,
      startedAt: null,
      result: null,
      error: null,
      sampleRate: 48000,
      onOpenChange: vi.fn(),
      onSettingsChange: vi.fn(),
      onExport: vi.fn(),
      onSave: vi.fn(),
      ...props,
    }
    return render(
      <div data-lm-theme="graphite">
        <div className="al-bar">
          <ExportPanel {...all} />
        </div>
      </div>,
    )
  }

  it('has a Kept page beside Export where it is handed the account’s exports, and turns to it when told', () => {
    const onPageChange = vi.fn()
    const page = <KeptPage kept={kept({ list: LIST })} shown />
    const view = panel({ kept: page, onPageChange })
    expect(text('export-page-export')).toBe('Export')
    expect(text('export-page-kept')).toBe('Kept')
    // Nothing to publish with was handed over: no such page.
    expect(screen.queryByTestId('export-page-publish')).toBeNull()
    expect(screen.queryByTestId('kept-exports')).toBeNull()
    fireEvent.click(button('export-page-kept'))
    expect(onPageChange).toHaveBeenLastCalledWith('kept')
    view.unmount()

    const turned = panel({ kept: page, page: 'kept', publish: <p>Where the file goes.</p> })
    expect(['export', 'publish', 'kept'].map((each) => button(`export-page-${each}`).getAttribute('aria-checked'))).toEqual(['false', 'false', 'true'])
    expect(screen.getAllByTestId('kept-export')).toHaveLength(2)
    // The export's own controls are on its page.
    expect(screen.queryByTestId('export-run')).toBeNull()
    expect(undescribedControls(turned.container)).toEqual([])
  })

  it('is the Export page when asked for a Kept page it was handed nothing for', () => {
    panel({ page: 'kept' })
    expect(screen.queryByTestId('export-page-kept')).toBeNull()
    expect(button('export-run')).toBeTruthy()
  })

  it('says under the exported files whether they are kept, and nothing there before an export', () => {
    const lines = <KeepingLines kept={kept({ files: [{ uid: 'a', name: 'Dusk.wav', format: 'wav', state: { kind: 'kept' } }] })} />
    const before = panel({ keeping: lines })
    expect(screen.queryByTestId('export-keeping')).toBeNull()
    before.unmount()

    const after = panel({ keeping: lines, result: result() })
    expect(text('export-keeping-wav')).toBe('WAV In your account')
    const files = screen.getByTestId('export-files')
    const keeping = screen.getByTestId('export-keeping')
    expect(files.compareDocumentPosition(keeping) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(undescribedControls(after.container)).toEqual([])
  })
})
