// @vitest-environment jsdom
//
// Answer in the Record panel: the switch, where the call comes from, its
// length in seconds, Lead, Keep, the round as it is drawn, and what each
// says in the info view.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { BEAT_SEC } from '@/audio/tempo'
import type { AnswerTools } from '@/pages/live/record-answer'
import RecordMarks, { NO_MARKS, createMarksStore, markNoteTop } from '@/pages/live/record-marks'
import RecordPanel from '@/pages/live/record-panel'
import { secondsShort } from '@/pages/live/time-text'
import { ANSWER_KEY, DEFAULT_ANSWER, answerLengthSec, readAnswer } from '@/pages/live/use-answer'
import { undescribedControls } from './info-coverage'
import { answerTools, recordTools } from './record-tools'

afterEach(cleanup)

const panel = (answer: AnswerTools, enabled = true) =>
  render(<RecordPanel enabled={enabled} instrument="Glass Pad" record={recordTools('answer', { answer })} />)

const text = (testId: string) => resolveInfo(screen.getByTestId(testId))?.text ?? ''

describe('Answer in the Record panel', () => {
  it('says what every control does, in each of its states', () => {
    for (const answer of [
      answerTools(),
      answerTools({ on: true, phase: 'call', round: 1, chordName: 'Am' }),
      answerTools({ on: true, phase: 'answer', round: 2, from: 'stroke', strokeName: 'Low drone D', lead: true }),
      answerTools({ from: 'stroke', keeping: true }),
      answerTools({ note: 'No stroke is selected to call from.' }),
    ]) {
      const { container, unmount } = panel(answer)
      expect(undescribedControls(container)).toEqual([])
      unmount()
    }
    const { container } = panel(answerTools(), false)
    expect(undescribedControls(container)).toEqual([])
    expect(text('answer-on')).toContain('audio engine')
  })

  it('switches on and off', () => {
    const answer = answerTools()
    const first = panel(answer)
    fireEvent.click(screen.getByTestId('answer-on'))
    expect(answer.onChange).toHaveBeenLastCalledWith(true)
    first.unmount()
    const running = answerTools({ on: true, phase: 'call', round: 1 })
    panel(running)
    fireEvent.click(screen.getByTestId('answer-on'))
    expect(running.onChange).toHaveBeenLastCalledWith(false)
  })

  it('says which half of the round it is in', () => {
    const first = panel(answerTools({ on: true, phase: 'call', round: 3 }))
    expect(screen.getByTestId('answer-status').textContent).toBe('Round 3 · the call')
    first.unmount()
    panel(answerTools({ on: true, phase: 'answer', round: 3 }))
    expect(screen.getByTestId('answer-status').textContent).toBe('Round 3 · your turn')
    expect(text('answer-status')).toContain('Play now')
  })

  it('picks where the call comes from, and names what it calls with', () => {
    const answer = answerTools({ chordName: 'F' })
    const first = panel(answer)
    expect(screen.getByTestId('answer-calls').textContent).toBe('CallsF, in D minor')
    fireEvent.click(screen.getByTestId('answer-from-stroke'))
    expect(answer.onFromChange).toHaveBeenLastCalledWith('stroke')
    first.unmount()
    const second = panel(answerTools({ from: 'stroke' }))
    expect(screen.getByTestId('answer-calls').textContent).toContain('No stroke selected')
    expect(text('answer-from-stroke')).toContain('No stroke is selected')
    second.unmount()
    panel(answerTools({ from: 'stroke', strokeName: 'Low drone D' }))
    expect(screen.getByTestId('answer-calls').textContent).toContain('The start of Low drone D')
  })

  it('shows the lengths in seconds, never in beats', () => {
    const answer = answerTools()
    panel(answer)
    for (const beats of [2, 4, 8] as const) {
      expect(screen.getByTestId(`answer-beats-${beats}`).textContent).toBe(secondsShort(beats * BEAT_SEC))
    }
    expect(screen.getByTestId('answer-beats-4').getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(screen.getByTestId('answer-beats-8'))
    expect(answer.onBeatsChange).toHaveBeenLastCalledWith(8)
    expect(answerLengthSec(4)).toBe(4 * BEAT_SEC)
  })

  it('switches Lead and keeps', () => {
    const answer = answerTools()
    panel(answer)
    fireEvent.click(screen.getByTestId('answer-lead'))
    expect(answer.onLeadChange).toHaveBeenLastCalledWith(true)
    fireEvent.click(screen.getByTestId('answer-keep'))
    expect(answer.onKeep).toHaveBeenCalledTimes(1)
    expect(text('answer-keep')).toContain('The call is not in them')
  })

  it('draws where the round is, and nothing while off', () => {
    const first = panel(answerTools())
    expect(screen.getByTestId('answer-line').style.display).toBe('none')
    first.unmount()
    panel(answerTools({ on: true, phase: 'answer', round: 1, view: { read: () => 0.75 } }))
    expect(screen.getByTestId('answer-line').style.left).toBe('75%')
    expect(screen.getByTestId('answer-display').getAttribute('data-phase')).toBe('answer')
  })

  it('shows a note and shuts it', () => {
    const answer = answerTools({ note: 'No stroke is selected to call from.' })
    panel(answer)
    expect(screen.getByTestId('answer-note-text').textContent).toBe('No stroke is selected to call from.')
    fireEvent.click(screen.getByTestId('answer-note-close'))
    expect(answer.onNoteDismiss).toHaveBeenCalledTimes(1)
  })
})

describe('what Answer is set to', () => {
  it('reads what the browser kept, and falls back on what it ships with', () => {
    expect(readAnswer(null)).toEqual(DEFAULT_ANSWER)
    expect(DEFAULT_ANSWER).toEqual({ from: 'key', beats: 4, lead: false })
    const stored = (value: string) => readAnswer({ getItem: (key) => (key === ANSWER_KEY ? value : null) })
    expect(stored('{"from":"stroke","beats":8,"lead":true}')).toEqual({ from: 'stroke', beats: 8, lead: true })
    expect(stored('{"from":"sky","beats":3,"lead":"yes"}')).toEqual(DEFAULT_ANSWER)
    expect(stored('not json')).toEqual(DEFAULT_ANSWER)
  })
})

describe('the marks a way of recording leaves on the field', () => {
  it('draws a stretch left empty at the timeline\'s scale, and nothing with no marks', () => {
    const marks = createMarksStore()
    const { container } = render(<RecordMarks marks={marks} pxPerSec={10} />)
    expect(container.children.length).toBe(0)
    act(() => marks.set({ gaps: [{ startSec: 4, durationSec: 2 }], notes: [], title: 'Room for the answer', info: 'Play now.' }))
    const gap = screen.getByTestId('record-gap')
    expect(gap.style.left).toBe('40px')
    expect(gap.style.width).toBe('20px')
    expect(resolveInfo(gap)?.text).toBe('Play now.')
    act(() => marks.set(NO_MARKS))
    expect(screen.queryByTestId('record-gap')).toBeNull()
  })

  it('draws notes to play where they lie, higher notes higher', () => {
    const marks = createMarksStore()
    const notes = [
      { note: 60, startSec: 1, durationSec: 0.5 },
      { note: 67, startSec: 2, durationSec: 1 },
    ]
    marks.set({ gaps: [], notes, title: 'Play this', info: 'Notes to play.' })
    render(<RecordMarks marks={marks} pxPerSec={10} />)
    const drawn = screen.getAllByTestId('record-note')
    expect(drawn.map((one) => one.style.left)).toEqual(['10px', '20px'])
    expect(drawn[1]!.style.width).toBe('10px')
    expect(markNoteTop(67, notes)).toBeLessThan(markNoteTop(60, notes))
    expect(markNoteTop(60, [{ note: 60 }])).toBe(0.5)
  })
})
