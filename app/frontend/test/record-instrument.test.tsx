// @vitest-environment jsdom
//
// Instrument in the Record panel: Record and Stop, what a key played again
// does, Next key, the keyboard with what is sampled, the name, the memory
// line, and what each says in the info view.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import type { InstrumentTools } from '@/pages/live/record-instrument'
import RecordPanel from '@/pages/live/record-panel'
import type { SampledKey } from '@/pages/live/use-sample-instrument'
import { undescribedControls } from './info-coverage'
import { instrumentTools, recordTools } from './record-tools'

afterEach(cleanup)

const panel = (instrument: InstrumentTools, enabled = true) =>
  render(<RecordPanel enabled={enabled} instrument="Glass Pad" record={recordTools('instrument', { instrument })} />)

const text = (testId: string) => resolveInfo(screen.getByTestId(testId))?.text ?? ''

const KEYS: SampledKey[] = [
  { key: 36, name: 'C2', takes: 1, layers: 1, lo: 0, hi: 41 },
  { key: 48, name: 'C3', takes: 2, layers: 2, lo: 42, hi: 127 },
]
const LAST = { id: 3, key: 48, name: 'C3', cents: -7, durationSec: 1.84, levelDb: -11.6 }

describe('Instrument in the Record panel', () => {
  it('says what every control does, in each of its states', () => {
    for (const instrument of [
      instrumentTools(),
      instrumentTools({ recording: true }),
      instrumentTools({ recording: true, keys: KEYS, last: LAST, asked: 60, skipped: 2, again: 'round-robin', usedBytes: 3_400_000 }),
      instrumentTools({ keys: KEYS, last: LAST, busy: true }),
      instrumentTools({ note: 'No note was heard.' }),
    ]) {
      const { container, unmount } = panel(instrument)
      expect(undescribedControls(container)).toEqual([])
      unmount()
    }
    const { container } = panel(instrumentTools(), false)
    expect(undescribedControls(container)).toEqual([])
    expect(text('instrument-record')).toContain('audio engine')
    expect((screen.getByTestId('instrument-record') as HTMLButtonElement).disabled).toBe(true)
  })

  it('has its row among the ways of recording', () => {
    render(<RecordPanel enabled instrument="Glass Pad" record={recordTools('instrument', { inside: false })} />)
    const row = screen.getByTestId('record-mode-instrument')
    expect(row.textContent).toContain('Instrument')
    expect(resolveInfo(row)?.text).toContain('one at a time')
  })

  it('records with one press and stops with the next', () => {
    const idle = instrumentTools()
    panel(idle)
    expect(screen.getByTestId('instrument-record').textContent).toBe('Record notes')
    expect(screen.getByTestId('instrument-status').textContent).toBe('Nothing caught')
    fireEvent.click(screen.getByTestId('instrument-record'))
    expect(idle.onRecord).toHaveBeenCalledTimes(1)
    expect(idle.onStop).not.toHaveBeenCalled()
    cleanup()
    const running = instrumentTools({ recording: true })
    panel(running)
    const cell = screen.getByTestId('instrument-record')
    expect(cell.textContent).toBe('Stop and make it')
    expect(cell.getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('instrument-status').textContent).toBe('Play a note')
    expect(text('instrument-record')).toContain('Nothing has been caught yet')
    fireEvent.click(cell)
    expect(running.onStop).toHaveBeenCalledTimes(1)
  })

  it('names the last note caught, how far off it was and how many keys there are, and lets it go', () => {
    const instrument = instrumentTools({ recording: true, keys: KEYS, last: LAST })
    panel(instrument)
    expect(screen.getByTestId('instrument-status').textContent).toBe('C3 −7 cents2 keys')
    expect(text('instrument-status')).toContain('C3, −7 cents, 1.8 s long and -12 dB')
    expect(text('instrument-status')).toContain('2 keys are sampled, in 3 takes')
    fireEvent.click(screen.getByTestId('instrument-drop-last'))
    expect(instrument.onDropLast).toHaveBeenCalledTimes(1)
    cleanup()
    panel(instrumentTools())
    expect((screen.getByTestId('instrument-drop-last') as HTMLButtonElement).disabled).toBe(true)
  })

  it('switches what a key played again does', () => {
    const instrument = instrumentTools()
    panel(instrument)
    expect(screen.getByTestId('instrument-again-replace').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('instrument-again-round-robin').getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(screen.getByTestId('instrument-again-round-robin'))
    expect(instrument.onAgainChange).toHaveBeenCalledWith('round-robin')
    expect(text('instrument-again-round-robin')).toContain('take turns')
    expect(text('instrument-again-replace')).toContain('soft and a loud layer')
  })

  it('asks for a key only at a press on Next key, and then names it and rings it on the keyboard', () => {
    const instrument = instrumentTools({ recording: true, keys: KEYS })
    panel(instrument)
    expect(screen.getByTestId('instrument-next').textContent).toBe('Next key')
    expect(screen.queryByTestId('instrument-asked')).toBeNull()
    expect(text('instrument-next')).toContain('Nothing is asked for unless this is pressed')
    fireEvent.click(screen.getByTestId('instrument-next'))
    expect(instrument.onNext).toHaveBeenCalledTimes(1)
    cleanup()
    panel(instrumentTools({ recording: true, keys: KEYS, asked: 60 }))
    expect(screen.getByTestId('instrument-next').textContent).toBe('Play C4')
    expect(screen.getByTestId('instrument-asked').getAttribute('data-key')).toBe('60')
    expect(text('instrument-strip')).toContain('C4 is ringed')
  })

  it('lights the keys that were sampled and shows how far each reaches', () => {
    panel(instrumentTools({ keys: KEYS }))
    expect(screen.getAllByTestId('instrument-key').map((key) => key.getAttribute('data-key'))).toEqual(['36', '48'])
    const reach = screen.getAllByTestId('instrument-reach')
    expect(reach.map((one) => [one.getAttribute('data-lo'), one.getAttribute('data-hi')])).toEqual([
      ['0', '41'],
      ['42', '127'],
    ])
    // Drawn from C1 to C7: the first band runs from the left edge to F♯2's far side, the second on to the right edge.
    expect(reach.map((one) => [one.getAttribute('x'), one.getAttribute('width')])).toEqual([
      ['0', '18'],
      ['18', '55'],
    ])
    expect(screen.getByTestId('instrument-strip').getAttribute('aria-label')).toBe('The keyboard: sampled C2, C3')
    expect(text('instrument-strip')).toContain('Sampled: C2, C3 (2 takes).')
  })

  it('takes a name, and shows the memory used of the budget', () => {
    const instrument = instrumentTools({ keys: KEYS, usedBytes: 3_355_443, skipped: 1 })
    panel(instrument)
    fireEvent.change(screen.getByTestId('instrument-name'), { target: { value: 'Felt' } })
    expect(instrument.onNameChange).toHaveBeenCalledWith('Felt')
    expect(screen.getByTestId('instrument-memory').textContent).toBe('3.2 of 61.0 MB')
    expect(text('instrument-memory')).toContain('1 sound without a steady pitch was let go')
  })

  it('shows why it did nothing over its controls, with a cell that shuts it', () => {
    const instrument = instrumentTools({ note: 'No note was heard.' })
    panel(instrument)
    expect(screen.getByTestId('instrument-note-text').textContent).toBe('No note was heard.')
    fireEvent.click(screen.getByTestId('instrument-note-close'))
    expect(instrument.onNoteDismiss).toHaveBeenCalledTimes(1)
  })
})
