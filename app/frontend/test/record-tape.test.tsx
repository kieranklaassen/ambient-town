// @vitest-environment jsdom
//
// Tape in the Record panel: Rec, From, Fast and Play; the speed as presses
// and as a strip that is dragged; Wobble; Shadow with After and its kind;
// Keep and what it keeps; and what each says in the info view.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import RecordPanel from '@/pages/live/record-panel'
import { TAPE_KEY_STEP, speedFigure, speedWords, type TapeTools } from '@/pages/live/record-tape'
import { DEFAULT_TAPE, TAPE_KEY, readTape } from '@/pages/live/use-reel'
import { createValueStore } from '@/pages/live/value-store'
import { undescribedControls } from './info-coverage'
import { recordTools, tapeTools } from './record-tools'

afterEach(cleanup)

const panel = (tape: TapeTools, enabled = true) =>
  render(<RecordPanel enabled={enabled} instrument="Glass Pad" record={recordTools('tape', { tape })} />)

const text = (testId: string) => resolveInfo(screen.getByTestId(testId))?.text ?? ''
const reel = { durationSec: 4, fast: false }

/** The speed strip, laid out 200 wide from the left edge. */
function strip(): HTMLElement {
  const element = screen.getByTestId('tape-speed')
  element.getBoundingClientRect = () => ({ left: 0, top: 0, width: 200, height: 20, right: 200, bottom: 20, x: 0, y: 0, toJSON: () => ({}) })
  return element
}

describe('Tape in the Record panel', () => {
  it('says what every control does, in each of its states', () => {
    for (const tape of [
      tapeTools(),
      tapeTools({ recording: true, from: 'input', fast: true }),
      tapeTools({ reel, playing: true, speed: createValueStore(-0.5), wobble: 0.4 }),
      tapeTools({ reel: { durationSec: 8, fast: true }, shadow: true, kind: 'back', keeps: 'both', keeping: true }),
      tapeTools({ from: 'piece', kind: 'octave', keeps: 'line', busy: true, speed: createValueStore(0) }),
      tapeTools({ keeps: 'shadow', note: 'The reel is empty.' }),
    ]) {
      const { container, unmount } = panel(tape)
      expect(undescribedControls(container)).toEqual([])
      unmount()
    }
    const { container } = panel(tapeTools(), false)
    expect(undescribedControls(container)).toEqual([])
    expect(text('tape-record')).toContain('audio engine')
  })

  it('records and stops, from what the picker says, fast or not', () => {
    const tape = tapeTools()
    const first = panel(tape)
    fireEvent.click(screen.getByTestId('tape-record'))
    expect(tape.onRecord).toHaveBeenLastCalledWith(true)
    expect(screen.getByTestId('tape-from').getAttribute('data-value')).toBe('keys')
    expect(screen.getByTestId('tape-from-keys').getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(screen.getByTestId('tape-from-piece'))
    expect(tape.onFromChange).toHaveBeenLastCalledWith('piece')
    fireEvent.click(screen.getByTestId('tape-fast'))
    expect(tape.onFastChange).toHaveBeenLastCalledWith(true)
    // With no reel there is nothing to play.
    expect((screen.getByTestId('tape-play') as HTMLButtonElement).disabled).toBe(true)
    expect(text('tape-play')).toContain('Waits for a reel')
    first.unmount()
    const recording = tapeTools({ recording: true })
    panel(recording)
    expect(screen.getByTestId('tape-record').textContent).toBe('Stop')
    fireEvent.click(screen.getByTestId('tape-record'))
    expect(recording.onRecord).toHaveBeenLastCalledWith(false)
    // What it records from and how fast are held while it records.
    for (const from of ['input', 'keys', 'piece']) expect((screen.getByTestId(`tape-from-${from}`) as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('tape-fast') as HTMLButtonElement).disabled).toBe(true)
  })

  it('plays and stops the reel', () => {
    const tape = tapeTools({ reel })
    const first = panel(tape)
    fireEvent.click(screen.getByTestId('tape-play'))
    expect(tape.onPlay).toHaveBeenLastCalledWith(true)
    first.unmount()
    const playing = tapeTools({ reel, playing: true })
    panel(playing)
    expect(screen.getByTestId('tape-play').textContent).toBe('Stop')
    fireEvent.click(screen.getByTestId('tape-play'))
    expect(playing.onPlay).toHaveBeenLastCalledWith(false)
  })

  it('sets the speed by its presses, and shows which one it is on', () => {
    const speed = createValueStore(1)
    const tape = tapeTools({ reel, speed })
    panel(tape)
    expect(screen.getByTestId('tape-normal').getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(screen.getByTestId('tape-half'))
    expect(tape.onPace).toHaveBeenLastCalledWith(0.5)
    fireEvent.click(screen.getByTestId('tape-double'))
    expect(tape.onPace).toHaveBeenLastCalledWith(2)
    fireEvent.click(screen.getByTestId('tape-reverse'))
    expect(tape.onReverse).toHaveBeenCalledTimes(1)
    // The speed moved under the hand: only the speed cells are drawn again.
    act(() => speed.set(-2))
    expect(screen.getByTestId('tape-double').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('tape-reverse').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('tape-speed-figure').textContent).toBe('−2.00×')
    expect(text('tape-speed')).toContain('backwards')
    expect(screen.getByTestId('tape-speed-mark').getAttribute('d')).toBe('M0.00 0V100')
  })

  it('drags the speed along the strip: still in the middle, twice as fast at the ends', () => {
    const tape = tapeTools({ reel })
    panel(tape)
    const element = strip()
    fireEvent.pointerDown(element, { button: 0, pointerId: 1, clientX: 150 })
    expect(tape.onSpeed).toHaveBeenLastCalledWith(1)
    fireEvent.pointerMove(element, { pointerId: 1, clientX: 100 })
    expect(tape.onSpeed).toHaveBeenLastCalledWith(0)
    fireEvent.pointerMove(element, { pointerId: 1, clientX: 900 })
    expect(tape.onSpeed).toHaveBeenLastCalledWith(2)
    fireEvent.pointerMove(element, { pointerId: 1, clientX: -50 })
    expect(tape.onSpeed).toHaveBeenLastCalledWith(-2)
    fireEvent.pointerUp(element, { pointerId: 1 })
    // A pointer that only passes over moves nothing.
    fireEvent.pointerMove(element, { pointerId: 1, clientX: 20 })
    expect(tape.onSpeed).toHaveBeenCalledTimes(4)
    fireEvent.doubleClick(element)
    expect(tape.onSpeed).toHaveBeenLastCalledWith(1)
  })

  it('moves the speed from the keyboard with the strip in focus', () => {
    const tape = tapeTools({ reel })
    panel(tape)
    const element = strip()
    fireEvent.keyDown(element, { key: 'ArrowRight' })
    expect(tape.onSpeed).toHaveBeenLastCalledWith(1 + TAPE_KEY_STEP)
    fireEvent.keyDown(element, { key: 'ArrowLeft' })
    expect(tape.onSpeed).toHaveBeenLastCalledWith(1 - TAPE_KEY_STEP)
    fireEvent.keyDown(element, { key: 'Home' })
    expect(tape.onSpeed).toHaveBeenLastCalledWith(1)
    fireEvent.keyDown(element, { key: 'a' })
    expect(tape.onSpeed).toHaveBeenCalledTimes(3)
  })

  it('sets Wobble and After within their ranges, and nothing outside them', () => {
    const tape = tapeTools()
    panel(tape)
    fireEvent.change(screen.getByTestId('tape-wobble'), { target: { value: '0.5' } })
    expect(tape.onWobble).toHaveBeenLastCalledWith(0.5)
    fireEvent.change(screen.getByTestId('tape-wobble'), { target: { value: '3' } })
    expect(tape.onWobble).toHaveBeenCalledTimes(1)
    fireEvent.change(screen.getByTestId('tape-after'), { target: { value: '6' } })
    expect(tape.onAfterChange).toHaveBeenLastCalledWith(6)
    fireEvent.change(screen.getByTestId('tape-after'), { target: { value: '40' } })
    expect(tape.onAfterChange).toHaveBeenCalledTimes(1)
  })

  it('switches Shadow, picks how it comes back and what Keep keeps, and keeps', () => {
    const tape = tapeTools({ reel })
    panel(tape)
    fireEvent.click(screen.getByTestId('tape-shadow'))
    expect(tape.onShadowChange).toHaveBeenLastCalledWith(true)
    expect(text('tape-shadow')).toContain('4 s later')
    fireEvent.change(screen.getByTestId('tape-kind'), { target: { value: 'back' } })
    expect(tape.onKindChange).toHaveBeenLastCalledWith('back')
    expect(screen.getByTestId('tape-keeps-reel').getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(screen.getByTestId('tape-keeps-both'))
    expect(tape.onKeepsChange).toHaveBeenLastCalledWith('both')
    expect(text('tape-keeps-both')).toContain('two takes')
    fireEvent.click(screen.getByTestId('tape-keep'))
    expect(tape.onKeep).toHaveBeenCalledTimes(1)
    expect(text('tape-keep')).toContain('speed moves')
  })

  it('says the shadow needs something played when the reel records the piece', () => {
    panel(tapeTools({ from: 'piece' }))
    expect(text('tape-shadow')).toContain('set From to Input or Keys')
  })

  it('reads where the head stands, the recording as it grows, or that there is no reel', () => {
    const none = panel(tapeTools())
    expect(screen.getByTestId('tape-readout').textContent).toBe('No reel')
    none.unmount()
    const standing = panel(tapeTools({ reel, view: { read: () => ({ reelSec: 4, headSec: 1.25, recordingSec: 0 }) } }))
    expect(screen.getByTestId('tape-readout').textContent).toBe('1.3 / 4.0 s')
    expect(text('tape-readout')).toContain('4 s long')
    standing.unmount()
    panel(tapeTools({ recording: true, view: { read: () => ({ reelSec: 0, headSec: 0, recordingSec: 2.04 }) } }))
    expect(screen.getByTestId('tape-readout').textContent).toBe('Rec 2.0 s')
  })

  it('shows why nothing happened over its controls, until it is shut', () => {
    const tape = tapeTools({ note: 'The reel is empty.' })
    panel(tape)
    expect(screen.getByTestId('tape-note').textContent).toContain('The reel is empty.')
    fireEvent.click(screen.getByTestId('tape-note-close'))
    expect(tape.onNoteDismiss).toHaveBeenCalledTimes(1)
  })

  it('writes a speed as a figure and in words', () => {
    expect(speedFigure(1)).toBe('1.00×')
    expect(speedFigure(-0.5)).toBe('−0.50×')
    expect(speedWords(0)).toContain('stands still')
    expect(speedWords(1)).toContain('at its own pitch')
    expect(speedWords(0.5)).toContain('12.0 semitones below')
    expect(speedWords(-2)).toContain('backwards, 12.0 semitones above')
  })
})

describe('what Tape remembers', () => {
  it('reads its settings from the browser, and holds each to what it may be', () => {
    const kept = new Map<string, string>()
    const storage = { getItem: (key: string) => kept.get(key) ?? null }
    expect(readTape(storage)).toEqual(DEFAULT_TAPE)
    expect(readTape(null)).toEqual(DEFAULT_TAPE)
    kept.set(TAPE_KEY, JSON.stringify({ from: 'input', fast: true, wobble: 7, after: 2.3, kind: 'back', keeps: 'both' }))
    expect(readTape(storage)).toEqual({ from: 'input', fast: true, wobble: 1, after: 2.5, kind: 'back', keeps: 'both' })
    kept.set(TAPE_KEY, JSON.stringify({ from: 'moon', kind: 'sideways', keeps: 7, after: 'x' }))
    expect(readTape(storage)).toEqual(DEFAULT_TAPE)
    kept.set(TAPE_KEY, 'not json')
    expect(readTape(storage)).toEqual(DEFAULT_TAPE)
  })
})
