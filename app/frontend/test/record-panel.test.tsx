// @vitest-environment jsdom
//
// The Record panel beside Input: Sing's switches, what each says in the info
// view, and the drawing of what was heard.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { SingListener } from '@/audio/sing-listener'
import {
  RECORD_ROW_CELLS,
  RECORD_MODES,
  RECORD_MODE_KEY,
  readRecordMode,
  storeRecordMode,
} from '@/pages/live/record-modes'
import RecordPanel, { RECORD_PANEL_PX, RECORD_PANEL_TIGHT_PX, RECORD_TIGHT_QUERY, type RecordTools } from '@/pages/live/record-panel'
import { SING_DRAWN_SEC, singPaths, type SingTools } from '@/pages/live/record-sing'
import { undescribedControls } from './info-coverage'
import { recordTools, singTools } from './record-tools'

afterEach(cleanup)

const RATE = 44100

const tools = singTools

/** The panel with Sing shown, and Sing's tools as given. */
function recordWith(sing: SingTools, change: Partial<RecordTools> = {}): RecordTools {
  return recordTools('sing', { sing, ...change })
}

const panel = (sing: SingTools, enabled = true, narrow = false) =>
  render(<RecordPanel enabled={enabled} instrument="Glass Pad" narrow={narrow} record={recordWith(sing)} />)

const text = (testId: string) => resolveInfo(screen.getByTestId(testId))?.text ?? ''

describe('the Record panel', () => {
  it('says what every control does, in each of its states', () => {
    for (const record of [
      tools(),
      tools({ on: true }),
      tools({ on: true, mode: 'hits', snap: false }),
      tools({ voice: true, keeping: true }),
      tools({ note: 'Sing listens to the live input. No microphone was found.' }),
    ]) {
      const { container, unmount } = panel(record)
      expect(undescribedControls(container)).toEqual([])
      unmount()
    }
    const { container } = panel(tools(), false)
    expect(undescribedControls(container)).toEqual([])
    expect(text('sing-on')).toContain('audio engine')
  })

  it('switches Sing, the mode, the snap and the voice, and keeps', () => {
    const record = tools()
    panel(record)
    fireEvent.click(screen.getByTestId('sing-on'))
    expect(record.onChange).toHaveBeenCalledWith(true)
    fireEvent.click(screen.getByTestId('sing-hits-mode'))
    expect(record.onModeChange).toHaveBeenCalledWith('hits')
    fireEvent.click(screen.getByTestId('sing-snap'))
    expect(record.onSnapChange).toHaveBeenCalledWith(false)
    fireEvent.click(screen.getByTestId('sing-keep-voice'))
    expect(record.onVoiceChange).toHaveBeenCalledWith(true)
    fireEvent.click(screen.getByTestId('sing-keep'))
    expect(record.onKeep).toHaveBeenCalledTimes(1)
  })

  it('says what it plays: the instrument in the key, or slices on the grid', () => {
    const voice = panel(tools())
    expect(screen.getByTestId('sing-plays').textContent).toBe('PlaysGlass Pad, in D minor')
    expect(screen.getByTestId('sing-voice').getAttribute('aria-pressed')).toBe('true')
    expect(text('sing-snap')).toContain('D minor')
    voice.unmount()
    const free = panel(tools({ snap: false }))
    expect(screen.getByTestId('sing-plays').textContent).toBe('PlaysGlass Pad, any key')
    free.unmount()
    panel(tools({ mode: 'hits' }))
    expect(screen.getByTestId('sing-plays').textContent).toContain('Slices of your voice, on the grid')
    expect(text('sing-snap')).toContain('grid')
    // The voice is what Hits is made of: there is nothing more to keep of it.
    expect((screen.getByTestId('sing-keep-voice') as HTMLButtonElement).disabled).toBe(true)
  })

  it('shows why Sing did not switch on where the drawing is, until it is shut', () => {
    const record = tools({ note: 'Sing listens to the live input. No microphone was found.' })
    panel(record)
    expect(screen.getByTestId('sing-note').textContent).toContain('No microphone was found.')
    fireEvent.click(screen.getByTestId('sing-note-close'))
    expect(record.onNoteDismiss).toHaveBeenCalledTimes(1)
  })

  it('says it listens to the second input device while one plays in', () => {
    const one = panel(tools({ on: true }))
    expect(screen.getByTestId('sing-status').textContent).toBe('Hum, sing or whistle')
    expect(text('sing-on')).toContain('With a second input device on')
    one.unmount()
    const two = panel(tools({ on: true, second: true }))
    expect(screen.getByTestId('sing-status').textContent).toBe('Sing into the 2nd input')
    expect(text('sing-on')).toContain('Sing listens to that one alone')
    expect(text('sing-on')).toContain('not the instrument on the first')
    expect(undescribedControls(two.container)).toEqual([])
    two.unmount()
    panel(tools({ on: true, second: true, mode: 'hits' }))
    expect(screen.getByTestId('sing-status').textContent).toBe('Boom, ka, tss · 2nd input')
  })

  it('waits for audio, and for a Keep that is landing', () => {
    panel(tools({ keeping: true }), false)
    expect((screen.getByTestId('sing-on') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('sing-keep') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.getByTestId('sing-keep').textContent).toBe('Keeping')
  })
})

describe('the mode cells', () => {
  it('has a cell for every way of recording, the one shown lit, and a press picks another', () => {
    const record = recordWith(tools())
    const { container } = render(<RecordPanel enabled instrument="Glass Pad" record={record} />)
    for (const mode of RECORD_MODES) {
      const cell = screen.getByTestId(`record-mode-${mode.id}`)
      expect(cell.textContent).toBe(mode.label)
      expect(cell.getAttribute('aria-pressed')).toBe(String(mode.id === 'sing'))
      expect(text(`record-mode-${mode.id}`)).toContain(mode.info)
      fireEvent.click(cell)
      expect(record.onModeChange).toHaveBeenLastCalledWith(mode.id)
    }
    expect(screen.getByTestId('record-body').getAttribute('data-mode')).toBe('sing')
    expect(undescribedControls(container)).toEqual([])
  })

  it('marks a way that is at work, and says so', () => {
    render(<RecordPanel enabled instrument="Glass Pad" record={recordWith(tools({ on: true }), { running: ['sing'] })} />)
    expect(screen.getByTestId('record-mode-sing').hasAttribute('data-running')).toBe(true)
    expect(text('record-mode-sing')).toContain('at work now')
  })

  it('is one picker on a narrow screen', () => {
    const record = recordWith(tools())
    const { container } = render(<RecordPanel enabled instrument="Glass Pad" narrow record={record} />)
    expect(screen.queryByTestId('record-modes')).toBeNull()
    const picker = screen.getByTestId('record-mode-picker') as HTMLSelectElement
    expect([...picker.options].map((option) => option.value)).toEqual(RECORD_MODES.map((mode) => mode.id))
    fireEvent.change(picker, { target: { value: RECORD_MODES.at(-1)!.id } })
    expect(record.onModeChange).toHaveBeenCalledWith(RECORD_MODES.at(-1)!.id)
    expect(undescribedControls(container)).toEqual([])
  })

  it('lays the cells in one row on the 20px grid, in a panel as wide as they are', () => {
    expect(RECORD_PANEL_PX).toBe(RECORD_ROW_CELLS * 20)
    expect(RECORD_MODES.reduce((cells, mode) => cells + mode.cells, 0)).toBe(RECORD_ROW_CELLS)
    render(<RecordPanel enabled instrument="Glass Pad" record={recordWith(tools())} />)
    for (const mode of RECORD_MODES) {
      expect(screen.getByTestId(`record-mode-${mode.id}`).style.flex).toBe(`0 0 ${(mode.cells / RECORD_ROW_CELLS) * 100}%`)
    }
  })

  it('remembers the way that was shown, and falls back to the first for one it does not know', () => {
    const kept = new Map<string, string>()
    const storage = { getItem: (key: string) => kept.get(key) ?? null, setItem: (key: string, value: string) => void kept.set(key, value) }
    expect(readRecordMode(storage)).toBe('sing')
    storeRecordMode(storage, RECORD_MODES.at(-1)!.id)
    expect(readRecordMode(storage)).toBe(RECORD_MODES.at(-1)!.id)
    kept.set(RECORD_MODE_KEY, 'no such way')
    expect(readRecordMode(storage)).toBe('sing')
    expect(readRecordMode(null)).toBe('sing')
  })
})

describe('singPaths', () => {
  const listener = () =>
    new SingListener({ sampleRate: RATE, snap: Math.round, onNoteOn: () => {}, onNoteOff: () => {} })

  it('draws the pitch as a line broken where there was none, and each note as a bar at its pitch', () => {
    const heard = listener()
    const now = 10 * RATE
    heard.track.push(
      { frame: now - 3 * RATE, midi: 60 },
      { frame: now - 2.9 * RATE, midi: 60.5 },
      { frame: now - 2.8 * RATE, midi: Number.NaN },
      { frame: now - 2 * RATE, midi: 64 },
    )
    heard.notes.push(
      { id: 1, pitch: 60, sung: 60.2, fromFrame: now - 3 * RATE, toFrame: now - 2.8 * RATE },
      { id: 2, pitch: 64, sung: 64, fromFrame: now - 2 * RATE, toFrame: null },
    )
    const { line, notes, hits } = singPaths(heard, now, RATE)
    expect(line.match(/M/g)?.length).toBe(2)
    expect(line.match(/L/g)?.length).toBe(1)
    // Half the drawing is three seconds; a note that sounds runs to the right edge.
    expect(notes).toBe('M50.00 75.0H53.33M66.67 25.0H100.00')
    expect(hits).toBe('')
  })

  it('leaves out what has run off the left, and draws nothing from nothing', () => {
    const heard = listener()
    const now = 20 * RATE
    heard.track.push({ frame: now - (SING_DRAWN_SEC + 1) * RATE, midi: 60 })
    heard.notes.push({ id: 1, pitch: 60, sung: 60, fromFrame: now - 9 * RATE, toFrame: now - 8 * RATE })
    expect(singPaths(heard, now, RATE)).toEqual({ line: '', notes: '', hits: '' })
  })

  it('draws hits as ticks in three lanes, the brightest on top', () => {
    const heard = listener()
    heard.setMode('hits')
    const now = 6 * RATE
    heard.hits.push(
      { frame: now - 3 * RATE, band: 'low', peak: 0.5 },
      { frame: now - 1.5 * RATE, band: 'high', peak: 0.5 },
    )
    const { hits, line } = singPaths(heard, now, RATE)
    expect(hits).toBe('M50.00 73.3V93.3M75.00 6.7V26.7')
    expect(line).toBe('')
  })
})

describe('the Record panel on a tight page', () => {
  const real = window.matchMedia
  afterEach(() => {
    window.matchMedia = real
  })
  const page = (tight: boolean) => {
    window.matchMedia = ((query: string) => ({
      matches: tight && query === RECORD_TIGHT_QUERY,
      addEventListener: () => {},
      removeEventListener: () => {},
    })) as unknown as typeof window.matchMedia
    return render(<RecordPanel enabled instrument="Glass Pad" record={recordTools()} />)
  }

  it('gives way where the chain would not fit: narrower, with the mode cells as one picker', () => {
    page(true)
    expect(screen.getByTestId('device-record').style.width).toBe(`${RECORD_PANEL_TIGHT_PX}px`)
    expect(screen.queryByTestId('record-modes')).toBeNull()
    expect(screen.getByTestId('record-mode-picker')).toBeTruthy()
  })

  it('is at its full width with its cells on a wider page', () => {
    page(false)
    expect(screen.getByTestId('device-record').style.width).toBe(`${RECORD_PANEL_PX}px`)
    expect(screen.getByTestId('record-modes')).toBeTruthy()
  })

  it('shows a note over the whole of the controls under the cells, not in the display alone', () => {
    window.matchMedia = real
    render(<RecordPanel enabled instrument="Glass Pad" record={recordTools('sing', { sing: singTools({ note: 'No microphone was found.' }) })} />)
    const note = screen.getByTestId('sing-note')
    expect(screen.getByTestId('sing-note-text').textContent).toBe('No microphone was found.')
    expect(screen.getByTestId('sing-display').contains(note)).toBe(false)
    expect(note.parentElement?.className).toContain('relative')
    expect(note.parentElement?.contains(screen.getByTestId('sing-on'))).toBe(true)
  })
})
