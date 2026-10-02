// @vitest-environment jsdom
//
// The header's Export cell and what the page does with a finished bounce.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import ExportButton from '@/pages/live/export-button'
import {
  bounceFileName,
  exportDoneNote,
  formatDuration,
  overFullScaleDb,
  saveFile,
} from '@/pages/live/export-file'

import { undescribedControls } from './info-coverage'

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
  vi.useRealTimers()
})

describe('ExportButton', () => {
  it('exports on click when there is something to render', () => {
    const onExport = vi.fn()
    render(<ExportButton enabled exporting={false} onExport={onExport} />)
    const button = screen.getByTestId('export-wav')
    expect(button.textContent).toBe('Export')
    expect(button).toHaveProperty('disabled', false)
    fireEvent.click(button)
    expect(onExport).toHaveBeenCalledTimes(1)
  })

  it('is off until audio runs and a stroke is painted', () => {
    const onExport = vi.fn()
    render(<ExportButton enabled={false} exporting={false} onExport={onExport} />)
    const button = screen.getByTestId('export-wav')
    expect(button).toHaveProperty('disabled', true)
    fireEvent.click(button)
    expect(onExport).not.toHaveBeenCalled()
  })

  it('says it is rendering and takes no second click meanwhile', () => {
    const onExport = vi.fn()
    render(<ExportButton enabled exporting onExport={onExport} />)
    const button = screen.getByTestId('export-wav')
    expect(button.textContent).toBe('Exporting…')
    expect(button.getAttribute('aria-busy')).toBe('true')
    expect(button).toHaveProperty('disabled', true)
  })

  it('says in the info view what every control does', () => {
    const states = [
      { enabled: true, exporting: false },
      { enabled: false, exporting: false },
      { enabled: true, exporting: true },
    ]
    for (const state of states) {
      const { container, unmount } = render(<ExportButton {...state} onExport={vi.fn()} />)
      expect(undescribedControls(container), JSON.stringify(state)).toEqual([])
      unmount()
    }
  })
})

describe('export file', () => {
  it('names the file after the local date and time', () => {
    expect(bounceFileName(new Date(2026, 9, 1, 14, 54))).toBe('ambient-town-2026-10-01-1454.wav')
    expect(bounceFileName(new Date(2027, 0, 9, 7, 5))).toBe('ambient-town-2027-01-09-0705.wav')
  })

  it('prints a length as minutes and seconds', () => {
    expect(formatDuration(0)).toBe('0:00')
    expect(formatDuration(46.6)).toBe('0:47')
    expect(formatDuration(62)).toBe('1:02')
    expect(formatDuration(600)).toBe('10:00')
  })

  it('reports how far a file is over full scale, and nothing when it is under', () => {
    expect(overFullScaleDb(0.5)).toBe(0)
    expect(overFullScaleDb(1)).toBe(0)
    expect(overFullScaleDb(2)).toBeCloseTo(6.02, 2)
  })

  it('says what was saved, and that it clips when it does', () => {
    expect(exportDoneNote('take.wav', { durationSec: 47, peak: 0.6 })).toEqual({
      kind: 'done',
      text: 'Saved take.wav (0:47)',
    })
    expect(exportDoneNote('take.wav', { durationSec: 47, peak: 1.26 }).text).toBe(
      'Saved take.wav (0:47, clips by 2.0 dB: lower the master)',
    )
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
  })
})
