// @vitest-environment jsdom
//
// The Record panel beside Input: the list of its ways and the head inside one,
// Sing's switches, what each says in the info view, and the drawing of what
// was heard.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { SingListener } from '@/audio/sing-listener'
import {
  RECORD_MODES,
  RECORD_MODE_KEY,
  readRecordMode,
  storeRecordMode,
} from '@/pages/live/record-modes'
import { FINGER } from '@/kit'
import RecordPanel, { RECORD_PANEL_PX, RECORD_PANEL_TIGHT_PX, RECORD_TIGHT_UNDER_PX, type RecordTools } from '@/pages/live/record-panel'
import { SING_DRAWN_SEC, singPaths, type SingTools } from '@/pages/live/record-sing'
import { undescribedControls } from './info-coverage'
import { recordTools, singTools, tapeTools } from './record-tools'

afterEach(cleanup)

const RATE = 44100

const tools = singTools

/** The panel inside Sing, and Sing's tools as given. */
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
    expect(screen.getByTestId('sing-status').textContent).toBe('Sing into the Second input')
    expect(text('sing-on')).toContain('Sing listens to that one alone')
    expect(text('sing-on')).toContain('not the instrument on the first')
    expect(undescribedControls(two.container)).toEqual([])
    two.unmount()
    panel(tools({ on: true, second: true, mode: 'hits' }))
    expect(screen.getByTestId('sing-status').textContent).toBe('Boom, ka, tss · Second input')
  })

  it('waits for audio, and for a Keep that is landing', () => {
    panel(tools({ keeping: true }), false)
    expect((screen.getByTestId('sing-on') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('sing-keep') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.getByTestId('sing-keep').textContent).toBe('Keeping')
  })
})

describe('the list of the ways', () => {
  /** The panel as it opens: the list, with Sing the way gone into last. */
  const listed = (change: Partial<RecordTools> = {}) => recordWith(tools(), { inside: false, ...change })

  it('has a row for every way of recording, with its name and what it does in one line, and a press goes into it', () => {
    const record = listed()
    const { container } = render(<RecordPanel enabled instrument="Glass Pad" record={record} />)
    expect(screen.getByTestId('record-body').getAttribute('data-view')).toBe('list')
    for (const mode of RECORD_MODES) {
      const row = screen.getByTestId(`record-mode-${mode.id}`)
      expect(row.textContent).toBe(`${mode.label}${mode.line}`)
      expect(row.hasAttribute('data-marked')).toBe(false)
      expect(text(`record-mode-${mode.id}`)).toContain(mode.info)
      expect(text(`record-mode-${mode.id}`)).toContain('goes into it')
      fireEvent.click(row)
      expect(record.onModeChange).toHaveBeenLastCalledWith(mode.id)
    }
    // No way's controls stand under the list, and nothing leads back from it.
    expect(screen.queryByTestId('sing-on')).toBeNull()
    expect(screen.queryByTestId('record-back')).toBeNull()
    expect(undescribedControls(container)).toEqual([])
  })

  it('says what each way does in one line of plain words', () => {
    for (const mode of RECORD_MODES) {
      expect(mode.line.length).toBeGreaterThan(20)
      expect(mode.line.length).toBeLessThanOrEqual(64)
      expect(mode.line).not.toContain('—')
      expect(mode.line.endsWith('.')).toBe(true)
    }
  })

  it('marks a way that is at work with what it is doing, and says so', () => {
    render(
      <RecordPanel
        enabled
        instrument="Glass Pad"
        record={listed({ running: ['sing', 'tape'], sing: tools({ on: true }), tape: tapeTools({ playing: true, reel: { durationSec: 12, fast: false } }) })}
      />,
    )
    const sing = screen.getByTestId('record-mode-sing')
    expect(sing.hasAttribute('data-running')).toBe(true)
    expect(sing.textContent).toContain('Listening')
    expect(text('record-mode-sing')).toContain('at work now')
    expect(screen.getByTestId('record-mode-tape').textContent).toContain('Playing')
    expect(screen.getByTestId('record-mode-freeze').hasAttribute('data-running')).toBe(false)
  })

  it('marks the tape while it has a reel, at work or not', () => {
    render(<RecordPanel enabled instrument="Glass Pad" record={listed({ tape: tapeTools({ reel: { durationSec: 12, fast: false } }) })} />)
    const tape = screen.getByTestId('record-mode-tape')
    expect(tape.textContent).toContain('Reel 12 s')
    expect(tape.hasAttribute('data-running')).toBe(false)
    expect(text('record-mode-tape')).toContain('Reel 12 s, which the mark on its row says')
  })

  it('is the same list on a narrow screen', () => {
    const { container } = render(<RecordPanel enabled instrument="Glass Pad" narrow record={listed()} />)
    expect(screen.getByTestId('record-body').hasAttribute('data-narrow')).toBe(true)
    for (const mode of RECORD_MODES) expect(screen.getByTestId(`record-mode-${mode.id}`)).toBeTruthy()
    expect(undescribedControls(container)).toEqual([])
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
      matches: tight && query === `(max-width: ${RECORD_TIGHT_UNDER_PX - 1}px)`,
      addEventListener: () => {},
      removeEventListener: () => {},
    })) as unknown as typeof window.matchMedia
    return render(<RecordPanel enabled instrument="Glass Pad" record={recordTools()} />)
  }

  it('gives way where the chain would not fit: narrower, and marked as tight', () => {
    page(true)
    expect(screen.getByTestId('device-record').style.width).toBe(`${RECORD_PANEL_TIGHT_PX}px`)
    expect(screen.getByTestId('record-body').hasAttribute('data-tight')).toBe(true)
  })

  it('gives way under the width its chain asks for, where the strip names one', () => {
    window.matchMedia = ((query: string) => ({
      matches: query === '(max-width: 1575px)',
      addEventListener: () => {},
      removeEventListener: () => {},
    })) as unknown as typeof window.matchMedia
    render(<RecordPanel enabled instrument="Glass Pad" tightUnder={1576} record={recordTools()} />)
    expect(screen.getByTestId('device-record').style.width).toBe(`${RECORD_PANEL_TIGHT_PX}px`)
  })

  it('gives its parts a finger\'s size in a narrow bar, and not beside a side column', () => {
    window.matchMedia = real
    const { rerender } = render(<RecordPanel enabled narrow instrument="Glass Pad" record={recordTools()} />)
    expect(screen.getByTestId('record-body').classList.contains(FINGER)).toBe(true)
    rerender(<RecordPanel enabled instrument="Glass Pad" record={recordTools()} />)
    expect(screen.getByTestId('record-body').classList.contains(FINGER)).toBe(false)
  })

  it('is at its full width on a wider page', () => {
    page(false)
    expect(screen.getByTestId('device-record').style.width).toBe(`${RECORD_PANEL_PX}px`)
    expect(RECORD_PANEL_PX % 20).toBe(0)
    expect(screen.getByTestId('record-body').hasAttribute('data-tight')).toBe(false)
  })

  it('shows a note over the whole of the way under its head, not in the display alone', () => {
    window.matchMedia = real
    render(<RecordPanel enabled instrument="Glass Pad" record={recordTools('sing', { sing: singTools({ note: 'No microphone was found.' }) })} />)
    const note = screen.getByTestId('sing-note')
    expect(screen.getByTestId('sing-note-text').textContent).toBe('No microphone was found.')
    expect(screen.getByTestId('sing-display').contains(note)).toBe(false)
    expect(note.parentElement?.className).toContain('al-way')
    expect(note.parentElement?.contains(screen.getByTestId('sing-on'))).toBe(true)
    // The way back stays in reach over it.
    expect(note.parentElement?.contains(screen.getByTestId('record-back'))).toBe(false)
  })
})

describe('inside a way', () => {
  it('has a head with the way back, the name of the way and its state in words', () => {
    const record = recordWith(tools())
    const { container, unmount } = render(<RecordPanel enabled instrument="Glass Pad" record={record} />)
    expect(screen.getByTestId('record-body').getAttribute('data-view')).toBe('way')
    expect(screen.getByTestId('record-body').getAttribute('data-mode')).toBe('sing')
    expect(screen.queryByTestId('record-modes')).toBeNull()
    expect(screen.getByTestId('record-head').textContent).toBe('RecordSingNot listening')
    expect(text('record-state')).toContain('nothing is listened to')
    expect(text('record-back')).toContain('Nothing starts or stops')
    fireEvent.click(screen.getByTestId('record-back'))
    expect(record.onList).toHaveBeenCalledTimes(1)
    expect(record.onModeChange).not.toHaveBeenCalled()
    expect(undescribedControls(container)).toEqual([])
    unmount()
    render(<RecordPanel enabled instrument="Glass Pad" record={recordWith(tools({ on: true }), { running: ['sing'] })} />)
    expect(screen.getByTestId('record-state').textContent).toBe('Listening')
    expect(screen.getByTestId('record-state').parentElement?.hasAttribute('data-on')).toBe(true)
  })

  it('says each way\'s state in words while nothing is at work', () => {
    const idle: Record<string, string> = {
      sing: 'Not listening',
      freeze: 'Nothing held',
      grains: 'No sound open',
      answer: 'Off',
      play: 'On the field',
      tape: 'No reel yet',
      instrument: 'No keys yet',
    }
    for (const mode of RECORD_MODES) {
      const { unmount } = render(<RecordPanel enabled instrument="Glass Pad" record={recordTools(mode.id)} />)
      expect(screen.getByTestId('record-head').textContent).toBe(`Record${mode.label}${idle[mode.id]}`)
      unmount()
    }
  })

  it('opens every way with one sentence of what it does', () => {
    for (const mode of RECORD_MODES) {
      const { container, unmount } = render(<RecordPanel enabled instrument="Glass Pad" record={recordTools(mode.id)} />)
      const says = container.querySelectorAll('.lm-says')
      expect(says).toHaveLength(1)
      expect(says[0].textContent?.length).toBeGreaterThan(40)
      expect(says[0].textContent).not.toContain('—')
      unmount()
    }
  })

  it('names in its head the ways at work beside the one shown, whose marks are on the list', () => {
    const { container } = render(<RecordPanel enabled instrument="Glass Pad" record={recordTools('freeze', { running: ['sing', 'tape'] })} />)
    expect(screen.getByTestId('record-others').textContent).toBe('Sing, Tape')
    expect(text('record-others')).toContain('Sing and Tape are at work too')
    expect(undescribedControls(container)).toEqual([])
    cleanup()
    render(<RecordPanel enabled instrument="Glass Pad" record={recordTools('sing', { running: ['sing'] })} />)
    expect(screen.queryByTestId('record-others')).toBeNull()
  })

  it('says that leaving Play this takes its notes off the field', () => {
    render(<RecordPanel enabled instrument="Glass Pad" record={recordTools('play')} />)
    expect(text('record-back')).toContain('The notes Play this drew on the field')
    cleanup()
    render(<RecordPanel enabled instrument="Glass Pad" record={recordTools('play', { inside: false })} />)
    expect(screen.getByTestId('record-mode-play').hasAttribute('data-marked')).toBe(false)
  })
})
