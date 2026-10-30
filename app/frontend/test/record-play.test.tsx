// @vitest-environment jsdom
//
// Play this in the Record panel: the three kinds and Another, the prompt's
// name, its stave and its line of words, Keep, the keys it marks, and what
// each says in the info view.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { PROMPT_KINDS, PROMPT_SHAPES, makePrompt, shapeNamed } from '@/audio/prompts'
import { BEAT_SEC } from '@/audio/tempo'
import Keyboard from '@/pages/live/keyboard'
import RecordPanel from '@/pages/live/record-panel'
import type { PlayThisTools } from '@/pages/live/record-play'
import { DEFAULT_PROMPT, PROMPT_KEY, promptOnField, readPrompt } from '@/pages/live/use-prompt'
import { undescribedControls } from './info-coverage'
import { playTools, recordTools } from './record-tools'

afterEach(cleanup)

const C_MAJOR = { root: 0, scale: 'major' } as const

const panel = (play: PlayThisTools, enabled = true) =>
  render(<RecordPanel enabled={enabled} instrument="Glass Pad" record={recordTools('play', { play })} />)

const text = (testId: string) => resolveInfo(screen.getByTestId(testId))?.text ?? ''

describe('Play this in the Record panel', () => {
  it('says what every control does, for every kind', () => {
    for (const kind of PROMPT_KINDS) {
      const { container, unmount } = panel(playTools({ prompt: makePrompt(kind, 3, C_MAJOR, 0), chordName: 'F', keeping: kind === 'phrase' }))
      expect(undescribedControls(container)).toEqual([])
      unmount()
    }
    const { container } = panel(playTools(), false)
    expect(undescribedControls(container)).toEqual([])
  })

  it('picks a kind, and asks for another', () => {
    const play = playTools()
    panel(play)
    expect(screen.getByTestId('play-kind-chord').getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(screen.getByTestId('play-kind-phrase'))
    expect(play.onKindChange).toHaveBeenLastCalledWith('phrase')
    fireEvent.click(screen.getByTestId('play-another'))
    expect(play.onAnother).toHaveBeenCalledTimes(1)
    expect(text('play-another')).toContain(`${PROMPT_SHAPES.chord.length}`)
  })

  it('names the prompt with its length in seconds, and gives its one line of words', () => {
    const prompt = makePrompt('chord', 0, C_MAJOR, 0)
    panel(playTools({ prompt }))
    expect(screen.getByTestId('play-name').textContent).toBe(`Still water${4 * BEAT_SEC} s`)
    expect(screen.getByTestId('play-words').textContent).toBe('Three notes close together, held without moving.')
    expect(text('play-name')).toContain('C3, E3, G3')
    expect(text('play-name')).toContain('suggestion')
  })

  it('draws each note on the stave where it stands, in time from left to right', () => {
    const prompt = makePrompt('phrase', shapeNamed('phrase', 'Path uphill'), C_MAJOR, 0)
    panel(playTools({ prompt }))
    const notes = screen.getAllByTestId('play-stave-note')
    expect(notes.map((note) => note.getAttribute('data-note'))).toEqual(['48', '50', '52', '53', '55'])
    // C3 is the second space of the bass stave, and each step up is a line or a space higher.
    expect(notes.map((note) => note.getAttribute('data-step'))).toEqual(['3', '4', '5', '6', '7'])
    const xs = notes.map((note) => Number(note.querySelector('ellipse')!.getAttribute('cx')))
    expect([...xs].sort((a, b) => a - b)).toEqual(xs)
    const ys = notes.map((note) => Number(note.querySelector('ellipse')!.getAttribute('cy')))
    expect(ys[4]).toBeLessThan(ys[0]!)
  })

  it('gives middle C a short line of its own, and a sharp its sign', () => {
    const prompt = { ...makePrompt('chord', 0, C_MAJOR, 0), notes: [{ note: 60, atBeat: 0, beats: 4 }, { note: 54, atBeat: 0, beats: 4 }] }
    panel(playTools({ prompt }))
    const [high, sharp] = screen.getAllByTestId('play-stave-note')
    expect(high!.querySelectorAll('path').length).toBe(2)
    expect(sharp!.querySelector('text')?.textContent).toBe('♯')
  })

  it('keeps what was played, as Keep does', () => {
    const play = playTools()
    panel(play)
    fireEvent.click(screen.getByTestId('play-keep'))
    expect(play.onKeep).toHaveBeenCalledTimes(1)
    expect(text('play-keep')).toContain('The prompt is not in it')
  })
})

describe('the keys a prompt marks', () => {
  it('rings the key of each suggested note, and presses nothing', () => {
    const onNoteOn = vi.fn()
    const { container } = render(<Keyboard enabled onNoteOn={onNoteOn} onNoteOff={vi.fn()} shown={[48, 52, 55]} />)
    const marked = [...container.querySelectorAll('[data-shown]')]
    expect(marked.map((key) => key.getAttribute('data-note'))).toEqual(['48', '52', '55'])
    expect(marked.every((key) => key.className.includes('al-key--shown'))).toBe(true)
    expect(resolveInfo(marked[0] as HTMLElement)?.text).toContain('Play this')
    expect(onNoteOn).not.toHaveBeenCalled()
  })

  it('marks none with no prompt shown', () => {
    const { container } = render(<Keyboard enabled onNoteOn={vi.fn()} onNoteOff={vi.fn()} />)
    expect(container.querySelectorAll('[data-shown]').length).toBe(0)
  })
})

describe('what Play this is set to', () => {
  it('reads what the browser kept, and falls back on what it ships with', () => {
    expect(readPrompt(null)).toEqual(DEFAULT_PROMPT)
    expect(DEFAULT_PROMPT.kind).toBe('chord')
    const stored = (value: string) => readPrompt({ getItem: (key) => (key === PROMPT_KEY ? value : null) })
    expect(stored('{"kind":"phrase","index":{"chord":2,"pattern":11,"phrase":99}}')).toEqual({ kind: 'phrase', index: { chord: 2, pattern: 11, phrase: 0 } })
    expect(stored('{"kind":"song"}')).toEqual(DEFAULT_PROMPT)
    expect(stored('not json')).toEqual(DEFAULT_PROMPT)
  })

  it('lays the notes on the field from where the playhead was, inside the loop', () => {
    const notes = [
      { note: 48, atBeat: 0, beats: 4 },
      { note: 52, atBeat: 2, beats: 2 },
    ]
    expect(promptOnField(notes, 4, 32)).toEqual([
      { note: 48, startSec: 4, durationSec: 4 * BEAT_SEC },
      { note: 52, startSec: 4 + 2 * BEAT_SEC, durationSec: 2 * BEAT_SEC },
    ])
    const late = promptOnField(notes, 31.5, 32)
    expect(late[0]).toEqual({ note: 48, startSec: 31.5, durationSec: 0.5 })
    expect(late[1]!.startSec).toBeCloseTo(31.5 + 2 * BEAT_SEC - 32, 6)
  })
})
