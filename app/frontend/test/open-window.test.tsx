// @vitest-environment jsdom
//
// The open window's cell in the header and the panel under it: the switch,
// Stand out by, the moments with their clock times, each to hear, keep or
// let go, All to Grains and Clear, and what each says in the info view.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import OpenWindowCell, { type OpenWindowTools } from '@/pages/live/open-window'
import { WINDOW_KEY, clockTime, readStandOut } from '@/pages/live/use-open-window'
import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const since = new Date(2026, 0, 5, 14, 2, 0).getTime()
const moments = [
  { id: 1, atMs: since + 82000, durationSec: 1.84, byDb: 15.2 },
  { id: 2, atMs: since + 3600000, durationSec: 6, byDb: 22 },
]

function windowTools(change: Partial<OpenWindowTools> = {}): OpenWindowTools {
  return {
    listening: false,
    sinceMs: null,
    moments: [],
    standOut: 12,
    hearing: null,
    busy: false,
    keeping: false,
    note: null,
    onListeningChange: vi.fn(),
    onStandOutChange: vi.fn(),
    onHear: vi.fn(),
    onKeep: vi.fn(),
    onDrop: vi.fn(),
    onToGrains: vi.fn(),
    onClear: vi.fn(),
    ...change,
  }
}

function show(tools: OpenWindowTools, enabled = true) {
  const result = render(
    <div data-lm-theme="graphite">
      <div className="al-bar">
        <OpenWindowCell enabled={enabled} tools={tools} />
      </div>
    </div>,
  )
  return result
}
const open = () => fireEvent.click(screen.getByTestId('open-window'))
const text = (testId: string) => resolveInfo(screen.getByTestId(testId))?.text ?? ''

describe('the open window', () => {
  it('says what every control does, shut and open, in each of its states', () => {
    for (const tools of [
      windowTools(),
      windowTools({ listening: true, sinceMs: since }),
      windowTools({ listening: true, sinceMs: since, moments, hearing: 2, keeping: true }),
      windowTools({ moments, busy: true, note: 'No microphone was found.' }),
    ]) {
      const { container, unmount } = show(tools)
      expect(undescribedControls(container)).toEqual([])
      open()
      expect(undescribedControls(container)).toEqual([])
      unmount()
    }
    const { container } = show(windowTools({ moments }), false)
    open()
    expect(undescribedControls(container)).toEqual([])
    expect(text('open-window-switch')).toContain('audio engine')
  })

  it('shows plainly that it is listening: the cell is lit and says since when', () => {
    const off = show(windowTools())
    const cell = screen.getByTestId('open-window')
    expect(cell.classList.contains('al-cell--on')).toBe(false)
    expect(cell.getAttribute('aria-label')).toBe('Open window')
    expect(text('open-window')).toContain('listens to nothing until it is switched on')
    off.unmount()
    show(windowTools({ listening: true, sinceMs: since, moments }))
    const lit = screen.getByTestId('open-window')
    expect(lit.classList.contains('al-cell--on')).toBe(true)
    expect(lit.hasAttribute('data-listening')).toBe(true)
    expect(lit.getAttribute('aria-label')).toBe('Open window: listening')
    expect(text('open-window')).toContain('since 14:02:00')
    expect(text('open-window')).toContain('2 moments have stood out')
    open()
    expect(screen.getByTestId('open-window-switch').textContent).toContain('Listening since 14:02:00')
  })

  it('says a background tab may sleep and that nothing leaves the computer', () => {
    show(windowTools())
    expect(text('open-window')).toContain('put a tab in the background to sleep')
    expect(text('open-window')).toContain('Mac app')
    open()
    expect(text('open-window-switch')).toContain('Nothing leaves this computer')
    expect(text('open-window-switch')).toContain('At most 30 moments of at most 6 s')
    expect(text('open-window-switch')).toContain('the browser may ask for the microphone')
    expect(screen.getByTestId('open-window-words').textContent).toContain('Nothing leaves this computer')
  })

  it('opens and shuts the window only on a press of its switch', () => {
    const tools = windowTools()
    const first = show(tools)
    open()
    // Showing the panel listens to nothing.
    expect(tools.onListeningChange).not.toHaveBeenCalled()
    fireEvent.click(screen.getByTestId('open-window-switch'))
    expect(tools.onListeningChange).toHaveBeenLastCalledWith(true)
    first.unmount()
    const on = windowTools({ listening: true, sinceMs: since })
    show(on)
    open()
    fireEvent.click(screen.getByTestId('open-window-switch'))
    expect(on.onListeningChange).toHaveBeenLastCalledWith(false)
    expect(screen.getByTestId('open-window-empty').textContent).toBe('Nothing has stood out yet')
  })

  it('sets Stand out by, within its range', () => {
    const tools = windowTools()
    show(tools)
    open()
    fireEvent.change(screen.getByTestId('open-window-stand-out'), { target: { value: '18' } })
    expect(tools.onStandOutChange).toHaveBeenLastCalledWith(18)
    fireEvent.change(screen.getByTestId('open-window-stand-out'), { target: { value: '80' } })
    expect(tools.onStandOutChange).toHaveBeenCalledTimes(1)
  })

  it('lists each moment with its clock time, its length in seconds and by how much it stood out', () => {
    show(windowTools({ moments }))
    open()
    const rows = screen.getAllByTestId('open-window-moment')
    expect(rows.map((row) => row.textContent)).toEqual(['14:03:221.8 s+15 dBPlayKeep', '15:02:006 s+22 dBPlayKeep'])
    expect(screen.getAllByTestId('open-window-time').map((cell) => cell.textContent)).toEqual(['14:03:22', '15:02:00'])
  })

  it('hears, keeps and lets go of a moment, hands all to Grains and clears', () => {
    const tools = windowTools({ moments, hearing: 2 })
    show(tools)
    open()
    const [hearFirst, hearSecond] = screen.getAllByTestId('open-window-hear')
    fireEvent.click(hearFirst!)
    expect(tools.onHear).toHaveBeenLastCalledWith(1)
    expect(hearSecond!.getAttribute('aria-pressed')).toBe('true')
    expect(hearSecond!.textContent).toBe('Stop')
    expect(hearFirst!.textContent).toBe('Play')
    fireEvent.click(screen.getAllByTestId('open-window-keep')[1]!)
    expect(tools.onKeep).toHaveBeenLastCalledWith(2)
    fireEvent.click(screen.getAllByTestId('open-window-drop')[0]!)
    expect(tools.onDrop).toHaveBeenLastCalledWith(1)
    fireEvent.click(screen.getByTestId('open-window-to-grains'))
    expect(tools.onToGrains).toHaveBeenCalledTimes(1)
    fireEvent.click(screen.getByTestId('open-window-clear'))
    expect(tools.onClear).toHaveBeenCalledTimes(1)
  })

  it('holds All to Grains and Clear with no moments, and shows why it did not open', () => {
    show(windowTools({ note: 'No microphone was found.' }))
    open()
    expect((screen.getByTestId('open-window-to-grains') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('open-window-clear') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.getByTestId('open-window-note').textContent).toBe('No microphone was found.')
    expect(screen.getByTestId('open-window-empty').textContent).toBe('No moments')
  })
})

describe('what the open window remembers', () => {
  it('reads Stand out by from the browser, held to its range, and writes a clock time', () => {
    const stored = (value: string) => readStandOut({ getItem: (key) => (key === WINDOW_KEY ? value : null) })
    expect(readStandOut(null)).toBe(12)
    expect(stored('{"standOut":20}')).toBe(20)
    expect(stored('{"standOut":99}')).toBe(30)
    expect(stored('{"standOut":"x"}')).toBe(12)
    expect(stored('nope')).toBe(12)
    expect(clockTime(new Date(2026, 0, 5, 9, 5, 7).getTime())).toBe('09:05:07')
  })
})
