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
import RecordPanel, { SING_DRAWN_SEC, singPaths, type RecordTools } from '@/pages/live/record-panel'
import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const RATE = 44100

function tools(change: Partial<RecordTools> = {}): RecordTools {
  return {
    on: false,
    busy: false,
    mode: 'voice',
    snap: true,
    voice: false,
    note: null,
    keeping: false,
    keyName: 'D minor',
    gridSec: 0.125,
    view: { read: () => null },
    onChange: vi.fn(),
    onModeChange: vi.fn(),
    onSnapChange: vi.fn(),
    onVoiceChange: vi.fn(),
    onKeep: vi.fn(),
    onNoteDismiss: vi.fn(),
    ...change,
  }
}

const panel = (record: RecordTools, enabled = true) =>
  render(<RecordPanel enabled={enabled} instrument="Glass Pad" {...record} />)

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

  it('waits for audio, and for a Keep that is landing', () => {
    panel(tools({ keeping: true }), false)
    expect((screen.getByTestId('sing-on') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('sing-keep') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.getByTestId('sing-keep').textContent).toBe('Keeping')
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
