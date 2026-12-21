// @vitest-environment jsdom
//
// The Record panel beside Input: the list of its ways and the head inside one,
// Sing's switches, what each says in the info view, and the drawing of what
// was heard.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { FINGER, resolveInfo } from '@kieranklaassen/live-mix/react'

import { SingListener } from '@/audio/sing-listener'
import {
  RECORD_MODES,
  RECORD_MODE_KEY,
  readRecordMode,
  storeRecordMode,
} from '@/pages/live/record-modes'
import RecordPanel, { RECORD_PANEL_PX, RECORD_PANEL_TIGHT_PX, RECORD_TIGHT_UNDER_PX, type RecordTools } from '@/pages/live/record-panel'
import { SING_DRAWN_SEC, rangeSteps, singPaths, type SingTools } from '@/pages/live/record-sing'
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
  it('says what every control does, in each of its states and on each of its sides', () => {
    const filter = { kind: 'device', device: 'filter-1', param: 'frequency' } as const
    const moved = { source: 'vowel', target: filter, key: 'device:filter-1:frequency', range: { from: 0.4, to: 0.8 }, label: 'Filter Frequency' } as const
    for (const record of [
      tools(),
      tools({ on: true }),
      tools({ on: true, mode: 'hits', hitGrid: 0 }),
      tools({ voice: true, keeping: true }),
      tools({ pitch: 'free', grid: 2, notes: false, feel: 'steady' }),
      tools({ on: true, moves: [moved], picking: 'loudness', learning: 'to', vowelFrom: { f1: 400, f2: 900 } }),
      tools({ note: 'Sing listens to the live input. No microphone was found.' }),
    ]) {
      const { container, unmount } = panel(record)
      for (const side of ['notes', 'feel', 'moves'] as const) {
        fireEvent.click(screen.getByTestId(`sing-side-${side}`))
        expect(undescribedControls(container), side).toEqual([])
      }
      unmount()
    }
    const { container } = panel(tools(), false)
    expect(undescribedControls(container)).toEqual([])
    expect(text('sing-on')).toContain('audio engine')
  })

  it('switches Sing, the mode, what a note is pulled to and the voice, and keeps', () => {
    const record = tools()
    panel(record)
    fireEvent.click(screen.getByTestId('sing-on'))
    expect(record.onChange).toHaveBeenCalledWith(true)
    fireEvent.click(screen.getByTestId('sing-hits-mode'))
    expect(record.onSet).toHaveBeenLastCalledWith({ mode: 'hits' })
    // Key is what the snap was: it is the one that is lit as the panel comes.
    expect(screen.getByTestId('sing-snap').getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(screen.getByTestId('sing-pitch-keys'))
    expect(record.onSet).toHaveBeenLastCalledWith({ pitch: 'keys' })
    fireEvent.click(screen.getByTestId('sing-pitch-free'))
    expect(record.onSet).toHaveBeenLastCalledWith({ pitch: 'free' })
    fireEvent.click(screen.getByTestId('sing-keep-voice'))
    expect(record.onSet).toHaveBeenLastCalledWith({ voice: true })
    fireEvent.click(screen.getByTestId('sing-keep'))
    expect(record.onKeep).toHaveBeenCalledTimes(1)
  })

  it('says what it plays: the instrument in the key, or slices on the grid', () => {
    const voice = panel(tools())
    expect(screen.getByTestId('sing-plays').textContent).toBe('PlaysGlass Pad, in D minor')
    expect(screen.getByTestId('sing-voice').getAttribute('aria-pressed')).toBe('true')
    expect(text('sing-snap')).toContain('D minor')
    voice.unmount()
    const keys = panel(tools({ pitch: 'keys' }))
    expect(screen.getByTestId('sing-plays').textContent).toBe('PlaysGlass Pad, any key')
    keys.unmount()
    const free = panel(tools({ pitch: 'free' }))
    expect(screen.getByTestId('sing-plays').textContent).toBe('PlaysGlass Pad, where you sing')
    free.unmount()
    const silent = panel(tools({ notes: false }))
    expect(screen.getByTestId('sing-plays').textContent).toBe('PlaysNo notes: your voice moves its knobs')
    silent.unmount()
    const hits = panel(tools({ mode: 'hits' }))
    expect(screen.getByTestId('sing-plays').textContent).toContain('Slices of your voice, on the grid')
    expect(text('sing-snap')).toContain('grid')
    // What a step is stands on one line beside the choices.
    expect(screen.getByText(/^Moves to a step of \d/)).toBeTruthy()
    // In Hits the snap is the finest grid, lit while that is the one.
    expect(screen.getByTestId('sing-snap').getAttribute('aria-pressed')).toBe('true')
    // The voice is what Hits is made of: there is nothing more to keep of it.
    expect((screen.getByTestId('sing-keep-voice') as HTMLButtonElement).disabled).toBe(true)
    hits.unmount()
    const loose = tools({ mode: 'hits', hitGrid: 0 })
    panel(loose)
    expect(screen.getByTestId('sing-plays').textContent).toBe('PlaysSlices of your voice, where they fell')
    fireEvent.click(screen.getByTestId('sing-hit-grid-2'))
    expect(loose.onSet).toHaveBeenLastCalledWith({ hitGrid: 2 })
  })

  it('sets how far a note is pulled, the step it waits for, how it follows the voice and how much its loudness counts', () => {
    const record = tools({ pull: 0.5, grid: 2, tight: 0.6, dynamics: 0.25 })
    panel(record)
    fireEvent.click(screen.getByTestId('sing-side-feel'))
    // The settings of the Notes side give their room to these.
    expect(screen.queryByTestId('sing-voice')).toBeNull()
    const slider = (testId: string) => {
      const fader = screen.getByTestId(testId)
      return fader.getAttribute('role') === 'slider' ? fader : fader.querySelector<HTMLElement>('[role="slider"]')!
    }
    expect(slider('sing-pull').getAttribute('aria-valuetext') ?? slider('sing-pull').getAttribute('aria-valuenow')).toMatch(/50|0\.5/)
    expect(text('sing-pull')).toContain('D minor')
    for (const [testId, key] of [
      ['sing-pull', 'pull'],
      ['sing-tight', 'tight'],
      ['sing-dynamics', 'dynamics'],
    ] as const) {
      fireEvent.keyDown(slider(testId), { key: 'ArrowUp' })
      const last = (record.onSet as ReturnType<typeof vi.fn>).mock.calls.at(-1)![0] as Record<string, number>
      expect(Object.keys(last), testId).toEqual([key])
      expect(last[key], testId).toBeGreaterThan(record[key])
    }
    fireEvent.click(screen.getByTestId('sing-grid-4'))
    expect(record.onSet).toHaveBeenLastCalledWith({ grid: 4 })
    expect(screen.getByTestId('sing-grid-2').getAttribute('aria-pressed')).toBe('true')
    // The narrow block has no room for four cells a finger can press: there a list picks the step.
    const list = screen.getByTestId('sing-grid') as HTMLSelectElement
    expect(list.value).toBe('2')
    expect([...list.options].map((option) => option.textContent)).toEqual(['Free', '1/4', '1/8', '1/16'])
    fireEvent.change(list, { target: { value: '1' } })
    expect(record.onSet).toHaveBeenLastCalledWith({ grid: 1 })
    fireEvent.click(screen.getByTestId('sing-feel-steady'))
    expect(record.onSet).toHaveBeenLastCalledWith({ feel: 'steady' })
    // In a bar six rows low (a phone on its side) the three cells of Follows have no line of their own: a list picks one there.
    const follows = screen.getByTestId('sing-feel') as HTMLSelectElement
    expect(follows.value).toBe(record.feel)
    expect([...follows.options].map((option) => option.textContent)).toEqual(['Quick', 'Even', 'Steady'])
    fireEvent.change(follows, { target: { value: 'quick' } })
    expect(record.onSet).toHaveBeenLastCalledWith({ feel: 'quick' })
    expect(text('sing-dynamics')).toContain('24 dB')
  })

  it('locks what has nothing to work on: Pull with free notes, Tight with no grid', () => {
    const free = panel(tools({ pitch: 'free', grid: 0 }))
    fireEvent.click(screen.getByTestId('sing-side-feel'))
    expect(text('sing-pull')).toContain('Locked')
    expect(text('sing-tight')).toContain('Locked')
    free.unmount()
    // In Hits only Tight is left on this side, for the hits' own grid.
    panel(tools({ mode: 'hits' }))
    fireEvent.click(screen.getByTestId('sing-side-feel'))
    expect(screen.queryByTestId('sing-pull')).toBeNull()
    expect(screen.queryByTestId('sing-feel-even')).toBeNull()
    expect(text('sing-tight')).not.toContain('Locked')
  })

  it('gives the vowel and the loudness a knob each, with a range, and takes it off', () => {
    const filter = { kind: 'device', device: 'filter-1', param: 'frequency' } as const
    const moved = { source: 'vowel', target: filter, key: 'device:filter-1:frequency', range: { from: 0.4, to: 0.8 }, label: 'Filter Frequency' } as const
    const empty = tools()
    const first = panel(empty)
    fireEvent.click(screen.getByTestId('sing-side-moves'))
    expect(screen.getByTestId('sing-move-vowel').textContent).toBe('Pick a knob')
    fireEvent.click(screen.getByTestId('sing-move-vowel'))
    expect(empty.onPick).toHaveBeenLastCalledWith('vowel')
    fireEvent.click(screen.getByTestId('sing-move-loudness'))
    expect(empty.onPick).toHaveBeenLastCalledWith('loudness')
    // Its name is whole in the page: where a line has room for one word only, the first two are hidden, not left out.
    expect(screen.getByTestId('sing-filter').textContent).toBe('Add a filter')
    fireEvent.click(screen.getByTestId('sing-filter'))
    expect(empty.onFilter).toHaveBeenCalledTimes(1)
    expect(screen.queryByTestId('sing-move-vowel-clear')).toBeNull()
    first.unmount()

    const record = tools({ moves: [moved], picking: 'loudness' })
    panel(record)
    fireEvent.click(screen.getByTestId('sing-side-moves'))
    // The vowel has its knob, by name, with the range it is moved over; the filter is not offered twice.
    expect(screen.getByTestId('sing-move-vowel').textContent).toBe('Filter Frequency')
    expect(screen.queryByTestId('sing-filter')).toBeNull()
    expect((screen.getByTestId('sing-move-vowel-from') as HTMLSelectElement).value).toBe('0.4')
    expect((screen.getByTestId('sing-move-vowel-to') as HTMLSelectElement).value).toBe('0.8')
    fireEvent.change(screen.getByTestId('sing-move-vowel-to'), { target: { value: '1' } })
    expect(record.onRange).toHaveBeenLastCalledWith(moved, { from: 0.4, to: 1 })
    fireEvent.click(screen.getByTestId('sing-move-vowel-clear'))
    expect(record.onUnmove).toHaveBeenLastCalledWith('vowel')
    // The loudness is being given one: its button waits, and a press leaves the picking.
    expect(screen.getByTestId('sing-move-loudness').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('sing-move-loudness').textContent).toBe('Click a knob')
    fireEvent.click(screen.getByTestId('sing-move-loudness'))
    expect(record.onPick).toHaveBeenLastCalledWith(null)
  })

  it('shows a range that is no tenth as it is, and locks Add a filter until audio has started', () => {
    // Every tenth, and the value now among them once, to the last digit.
    expect(rangeSteps(0.3)).toEqual([0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1])
    expect(rangeSteps(0.304)).toEqual([0, 0.1, 0.2, 0.3, 0.304, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1])
    // A value that reads as a tenth does without being it (a level kept in fewer digits) is listed once.
    const nearly = Math.fround(0.8)
    expect(nearly).not.toBe(0.8)
    expect(rangeSteps(nearly)).toEqual([0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, nearly, 0.9, 1])
    const filter = { kind: 'device', device: 'filter-1', param: 'frequency' } as const
    const moved = { source: 'vowel', target: filter, key: 'device:filter-1:frequency', range: { from: 0.304, to: 0.8 }, label: 'Filter Frequency' } as const
    const first = panel(tools({ moves: [moved] }))
    fireEvent.click(screen.getByTestId('sing-side-moves'))
    // A list whose value is none of its options would show its first: 0%.
    const from = screen.getByTestId('sing-move-vowel-from') as HTMLSelectElement
    expect(from.value).toBe('0.304')
    expect(from.selectedOptions[0]!.textContent).toBe('30.4%')
    expect([...from.options].map((option) => option.textContent)).toContain('30%')
    first.unmount()

    const silent = tools()
    panel(silent, false)
    fireEvent.click(screen.getByTestId('sing-side-moves'))
    const add = screen.getByTestId('sing-filter') as HTMLButtonElement
    expect(add.disabled).toBe(true)
    expect(add.title).toContain('Audio has not started')
    fireEvent.click(add)
    expect(silent.onFilter).not.toHaveBeenCalled()
  })

  it('says that a knob is gone, offers the filter again, and forgets the knob at a press', () => {
    const filter = { kind: 'device', device: 'filter-1', param: 'frequency' } as const
    const gone = { source: 'vowel', target: filter, key: 'device:filter-1:frequency', range: { from: 0.3, to: 0.8 }, label: 'Filter Frequency', gone: true } as const
    const record = tools({ moves: [gone] })
    panel(record)
    fireEvent.click(screen.getByTestId('sing-side-moves'))
    // The row reads as it does with no knob: nothing is moved.
    expect(screen.getByTestId('sing-move-vowel').textContent).toBe('Pick a knob')
    expect(screen.queryByTestId('sing-move-vowel-from')).toBeNull()
    expect(screen.getByTestId('sing-filter')).toBeTruthy()
    expect(screen.getByTestId('sing-body').textContent).toContain('Filter Frequency is gone')
    const forget = screen.getByTestId('sing-move-vowel-clear')
    expect(forget.getAttribute('aria-label')).toBe('Forget Filter Frequency, which is gone')
    fireEvent.click(forget)
    expect(record.onUnmove).toHaveBeenLastCalledWith('vowel')
    // The other source has nothing that waits: no × beside it.
    expect(screen.queryByTestId('sing-move-loudness-clear')).toBeNull()
  })

  it('picks the two vowels, learns them from the voice, and plays notes or not', () => {
    const record = tools()
    const first = panel(record)
    fireEvent.click(screen.getByTestId('sing-side-moves'))
    expect((screen.getByTestId('sing-vowel-from') as HTMLSelectElement).value).toBe('oh')
    fireEvent.change(screen.getByTestId('sing-vowel-to'), { target: { value: 'ee' } })
    expect(record.onSet).toHaveBeenLastCalledWith({ vowelTo: 'ee' })
    fireEvent.click(screen.getByTestId('sing-learn'))
    expect(record.onLearn).toHaveBeenCalledTimes(1)
    fireEvent.click(screen.getByTestId('sing-notes-play'))
    expect(record.onSet).toHaveBeenLastCalledWith({ notes: false })
    first.unmount()

    // While it learns, the two lists wait and the button stops it; a learned vowel is called Yours.
    const learning = tools({ on: true, learning: 'to', vowelFrom: { f1: 400, f2: 900 } })
    panel(learning)
    fireEvent.click(screen.getByTestId('sing-side-moves'))
    const from = screen.getByTestId('sing-vowel-from') as HTMLSelectElement
    expect(from.disabled).toBe(true)
    expect(from.selectedOptions[0]!.textContent).toBe('Yours')
    expect(text('sing-vowel-from')).toContain('400')
    expect(text('sing-learn')).toContain('Waiting for the second')
    fireEvent.click(screen.getByTestId('sing-learn'))
    expect(learning.onLearnCancel).toHaveBeenCalledTimes(1)
    expect(learning.onLearn).not.toHaveBeenCalled()
  })

  it('shows how loud the voice is and where its vowel stands, drawn from what the listener holds', async () => {
    const listener = new SingListener({ sampleRate: RATE, snap: Math.round, onNoteOn: () => {}, onNoteOff: () => {} })
    listener.expression.loudness = 0.5
    listener.expression.vowel = 0.25
    const view = { read: () => ({ listener, nowFrame: 0, sampleRate: RATE }) }
    const frames: FrameRequestCallback[] = []
    vi.stubGlobal('requestAnimationFrame', (draw: FrameRequestCallback) => frames.push(draw))
    vi.stubGlobal('cancelAnimationFrame', () => {})
    try {
      panel(tools({ on: true, view }))
      fireEvent.click(screen.getByTestId('sing-side-moves'))
      expect(screen.getByTestId('sing-vowel-meter').dataset.value).toBe('0.25')
      expect(screen.getByTestId('sing-loudness-meter').dataset.value).toBe('0.50')
      listener.expression.vowel = 0.9
      for (const draw of frames.splice(0)) draw(0)
      expect(screen.getByTestId('sing-vowel-meter').dataset.value).toBe('0.90')
      expect(screen.getByTestId('sing-vowel-meter').style.getPropertyValue('--al-gauge')).toBe('0.9')
    } finally {
      vi.unstubAllGlobals()
    }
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

  it('says what each way does in a few plain words, which a row has room for on its one line', () => {
    for (const mode of RECORD_MODES) {
      expect(mode.line.length).toBeGreaterThan(20)
      expect(mode.line.length).toBeLessThanOrEqual(30)
      expect(mode.line).not.toContain('—')
      expect(mode.line.endsWith('.')).toBe(false)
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
  const page = (tight: boolean, inside = false) => {
    window.matchMedia = ((query: string) => ({
      matches: tight && query === `(max-width: ${RECORD_TIGHT_UNDER_PX - 1}px)`,
      addEventListener: () => {},
      removeEventListener: () => {},
    })) as unknown as typeof window.matchMedia
    return render(<RecordPanel enabled instrument="Glass Pad" record={recordTools('grains', { inside })} />)
  }

  it('gives way with its list where the chain would not fit: narrower, and marked as tight', () => {
    page(true)
    expect(screen.getByTestId('device-record').style.width).toBe(`${RECORD_PANEL_TIGHT_PX}px`)
    expect(screen.getByTestId('record-body').hasAttribute('data-tight')).toBe(true)
  })

  describe('in a bar with no room for a way beside the input', () => {
    // jsdom lays nothing out, so this does: a bar, Input at the chain's start, the panel after it and what comes after that.
    const INPUT_PX = { tall: 380, low: 572 }
    const AFTER_PX = 160
    /** What `.al-recway--inside` lets a way be wide in a bar of so many pixels: `max(220px, (100% - 379px) * 999)`. */
    const wayPx = (bar: number) => Math.max(RECORD_PANEL_TIGHT_PX, (bar - (RECORD_PANEL_PX - 1)) * 999)
    let room = 888
    let input = INPUT_PX.low
    let sized: (() => void)[] = []
    const tellSize = () => act(() => sized.forEach((tell) => tell()))

    beforeEach(() => {
      room = 888
      input = INPUT_PX.low
      sized = []
      window.matchMedia = (() => ({ matches: true, addEventListener: () => {}, removeEventListener: () => {} })) as unknown as typeof window.matchMedia
      vi.stubGlobal(
        'ResizeObserver',
        class {
          constructor(private readonly told: () => void) {}
          observe(element: HTMLElement) {
            if (element.dataset.testid === 'device-chain') sized.push(this.told)
          }
          disconnect() {
            sized = sized.filter((tell) => tell !== this.told)
          }
        },
      )
      const isBar = (element: Element) => (element as HTMLElement).dataset.testid === 'device-chain'
      // The sheet holds a way at the width of the list in a bar under its own width.
      const panelPx = () => {
        const set = parseFloat(screen.queryByTestId('device-record')?.style.width ?? '0')
        return screen.queryByTestId('device-record')?.classList.contains('al-recway--inside') ? Math.min(set, wayPx(room)) : set
      }
      const needs = () => Math.max(room, input + panelPx() + AFTER_PX)
      const at = new WeakMap<Element, number>()
      const scrolled = (element: Element) => Math.min(at.get(element) ?? 0, needs() - room)
      vi.spyOn(Element.prototype, 'clientWidth', 'get').mockImplementation(function (this: Element) {
        return isBar(this) ? room : 0
      })
      vi.spyOn(Element.prototype, 'scrollWidth', 'get').mockImplementation(function (this: Element) {
        return isBar(this) ? needs() : 0
      })
      vi.spyOn(Element.prototype, 'scrollLeft', 'get').mockImplementation(function (this: Element) {
        return isBar(this) ? scrolled(this) : 0
      })
      vi.spyOn(Element.prototype, 'scrollLeft', 'set').mockImplementation(function (this: Element, to: number) {
        at.set(this, Math.max(0, Math.min(to, needs() - room)))
      })
      vi.spyOn(Element.prototype, 'getBoundingClientRect').mockImplementation(function (this: Element) {
        if (isBar(this)) return new DOMRect(0, 0, room, 200)
        return new DOMRect(input - (screen.queryByTestId('device-chain')?.scrollLeft ?? 0), 0, panelPx(), 200)
      })
      Element.prototype.scrollIntoView = function (this: Element) {
        const bar = screen.getByTestId('device-chain')
        const { left, right } = this.getBoundingClientRect()
        bar.scrollLeft += right > room ? right - room : Math.min(left, 0)
      }
    })
    afterEach(() => {
      vi.restoreAllMocks()
      vi.unstubAllGlobals()
      Reflect.deleteProperty(Element.prototype, 'scrollIntoView')
    })

    const chain = (inside: boolean, tightUnder = 1552) => (
      <div data-testid="device-chain">
        <RecordPanel enabled instrument="Glass Pad" tightUnder={tightUnder} record={recordTools('grains', { inside })} />
      </div>
    )
    /** The bar with the Mic's chain in it, or with none while the Mix shows. */
    const tab = (mic: boolean) => <div data-testid="device-chain">{mic && <RecordPanel enabled instrument="Glass Pad" tightUnder={1552} record={recordTools('grains')} />}</div>
    const bar = () => screen.getByTestId('device-chain')
    /** How far the bar goes for the whole of a way beside the low input. */
    const WHOLE = INPUT_PX.low + RECORD_PANEL_PX - 888

    it('has its full width once it is gone into and comes into view whole, and the bar goes back with Record', () => {
      const { rerender } = render(chain(false))
      tellSize()
      expect(bar().scrollLeft).toBe(0)
      rerender(chain(true))
      expect(screen.getByTestId('device-record').style.width).toBe(`${RECORD_PANEL_PX}px`)
      expect(screen.getByTestId('record-body').hasAttribute('data-tight')).toBe(false)
      expect(bar().scrollLeft).toBe(WHOLE)
      rerender(chain(false))
      expect(bar().scrollLeft).toBe(0)
    })

    it('follows Input as that gets wider and narrower beside it with the height of the bar', () => {
      input = INPUT_PX.tall
      const { rerender } = render(chain(false, 1360))
      rerender(chain(true, 1360))
      expect(bar().scrollLeft).toBe(0)
      input = INPUT_PX.low
      rerender(chain(true, 1552))
      expect(bar().scrollLeft).toBe(WHOLE)
      input = INPUT_PX.tall
      rerender(chain(true, 1360))
      expect(bar().scrollLeft).toBe(0)
    })

    it('leaves the bar where a hand has moved it', () => {
      const { rerender } = render(chain(false))
      rerender(chain(true))
      bar().scrollLeft = 20
      tellSize()
      expect(bar().scrollLeft).toBe(20)
      rerender(chain(false))
      expect(bar().scrollLeft).toBe(20)
    })

    it('is whole as the Mic comes up with a way open, and the bar still goes back with Record', () => {
      const { rerender } = render(tab(true))
      tellSize()
      expect(bar().scrollLeft).toBe(WHOLE)
      rerender(tab(false))
      rerender(tab(true))
      tellSize()
      expect(bar().scrollLeft).toBe(WHOLE)
      fireEvent.click(screen.getByTestId('record-back'))
      rerender(chain(false))
      expect(bar().scrollLeft).toBe(0)
    })

    it('leaves the bar at an effect that was brought into view as the Mic came up', () => {
      render(tab(true))
      bar().scrollLeft = 200
      tellSize()
      expect(bar().scrollLeft).toBe(200)
    })

    it('stays whole as the bar gets narrower and wider, and comes up whole as the bar is unfolded', () => {
      const { rerender } = render(chain(false))
      rerender(chain(true))
      tellSize()
      room = 788
      tellSize()
      expect(bar().scrollLeft).toBe(WHOLE + 100)
      room = 888
      tellSize()
      expect(bar().scrollLeft).toBe(WHOLE)
      room = 0
      tellSize()
      room = 888
      bar().scrollLeft = 0
      tellSize()
      expect(bar().scrollLeft).toBe(WHOLE)
    })

    it('is held by the sheet to the width of the list in a bar that is under its own, and is whole there as it is gone into', () => {
      const sheet = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../entrypoints/application.css'), 'utf8')
      expect(sheet).toMatch(/\.al-recway--inside \{\s*max-inline-size: max\(220px, \(100% - 379px\) \* 999\);\s*\}/)
      expect([RECORD_PANEL_TIGHT_PX, RECORD_PANEL_PX - 1]).toEqual([220, 379])
      expect([351, 379, 380, 888].map((width) => Math.min(RECORD_PANEL_PX, wayPx(width)))).toEqual([220, 220, 380, 380])
      room = 351
      input = INPUT_PX.tall
      const { rerender } = render(chain(false))
      // A press on a row of the list has brought the list whole into the bar.
      bar().scrollLeft = INPUT_PX.tall + RECORD_PANEL_TIGHT_PX - room
      rerender(chain(true))
      expect(bar().scrollLeft).toBe(249)
      expect(screen.getByTestId('device-record').getBoundingClientRect().right).toBeLessThanOrEqual(room)
    })

    it('stays whole where the bar gets narrower than its width, as the info view opens beside it', () => {
      room = 655
      input = INPUT_PX.tall
      const { rerender } = render(chain(false))
      rerender(chain(true))
      expect(bar().scrollLeft).toBe(INPUT_PX.tall + RECORD_PANEL_PX - 655)
      room = 375
      tellSize()
      expect(bar().scrollLeft).toBe(INPUT_PX.tall + RECORD_PANEL_TIGHT_PX - 375)
    })
  })

  it('stays narrow with a way open in a narrow bar', () => {
    window.matchMedia = (() => ({ matches: true, addEventListener: () => {}, removeEventListener: () => {} })) as unknown as typeof window.matchMedia
    render(<RecordPanel enabled narrow instrument="Glass Pad" record={recordTools('grains')} />)
    expect(screen.getByTestId('device-record').style.width).toBe(`${RECORD_PANEL_TIGHT_PX}px`)
  })

  it.each(RECORD_MODES.map((mode) => mode.id))('says at which end %s goes on, where the bar is too low for its controls', async (mode) => {
    window.matchMedia = real
    const height = vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(210)
    const needs = vi.spyOn(HTMLElement.prototype, 'scrollHeight', 'get').mockReturnValue(263)
    try {
      render(<RecordPanel enabled instrument="Glass Pad" record={recordTools(mode)} />)
      const way = screen.getByTestId('record-body').querySelector<HTMLElement>('.al-way')!
      expect(way.dataset.cut).toBe('end')
      way.scrollTop = 53
      fireEvent.scroll(way)
      expect(way.dataset.cut).toBe('start')
    } finally {
      height.mockRestore()
      needs.mockRestore()
    }
  })

  it('says each way in the same words there', () => {
    window.matchMedia = ((query: string) => ({
      matches: query === `(max-width: ${RECORD_TIGHT_UNDER_PX - 1}px)`,
      addEventListener: () => {},
      removeEventListener: () => {},
    })) as unknown as typeof window.matchMedia
    render(<RecordPanel enabled instrument="Glass Pad" record={recordWith(tools(), { inside: false })} />)
    for (const mode of RECORD_MODES) expect(screen.getByTestId(`record-mode-${mode.id}`).textContent).toBe(`${mode.label}${mode.line}`)
  })

  it('gives way under the width its chain asks for, where the strip names one', () => {
    window.matchMedia = ((query: string) => ({
      matches: query === '(max-width: 1575px)',
      addEventListener: () => {},
      removeEventListener: () => {},
    })) as unknown as typeof window.matchMedia
    render(<RecordPanel enabled instrument="Glass Pad" tightUnder={1576} record={recordTools('sing', { inside: false })} />)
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
