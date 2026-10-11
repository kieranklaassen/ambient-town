// @vitest-environment jsdom
//
// Freeze in the Record panel: the cell that holds a moment, by pointer and by
// key, the latch, Keep, and what each says in the info view.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { FREEZE_HOLD_ACTION, mapTargetFor } from '@/pages/live/map-targets'
import { FREEZE_DRAWN_BINS, freezePath, type FreezeTools } from '@/pages/live/record-freeze'
import RecordPanel from '@/pages/live/record-panel'
import { DEFAULT_FREEZE, FREEZE_BINS, FREEZE_KEY, FREEZE_PARAMS, readFreeze } from '@/pages/live/use-freeze'
import { undescribedControls } from './info-coverage'
import { freezeTools, recordTools } from './record-tools'

afterEach(cleanup)

const panel = (freeze: FreezeTools, enabled = true) =>
  render(<RecordPanel enabled={enabled} instrument="Glass Pad" record={recordTools('freeze', { freeze })} />)

const text = (testId: string) => resolveInfo(screen.getByTestId(testId))?.text ?? ''

describe('Freeze in the Record panel', () => {
  it('says what every control does, in each of its states', () => {
    for (const freeze of [
      freezeTools(),
      freezeTools({ held: true }),
      freezeTools({ held: true, latch: true, inputOn: true }),
      freezeTools({ latch: true, keeping: true }),
      freezeTools({ note: 'Nothing has been frozen.' }),
    ]) {
      const { container, unmount } = panel(freeze)
      expect(undescribedControls(container)).toEqual([])
      unmount()
    }
    const { container } = panel(freezeTools(), false)
    expect(undescribedControls(container)).toEqual([])
    expect(text('freeze-hold')).toContain('audio engine')
  })

  it('holds while the pointer is down on the cell, and lets go when it comes up', () => {
    const freeze = freezeTools()
    panel(freeze)
    const cell = screen.getByTestId('freeze-hold')
    fireEvent.pointerDown(cell, { button: 0, pointerId: 1 })
    expect(freeze.onPress).toHaveBeenLastCalledWith(true)
    fireEvent.pointerUp(cell, { pointerId: 1 })
    expect(freeze.onPress).toHaveBeenLastCalledWith(false)
    fireEvent.pointerDown(cell, { button: 2, pointerId: 1 })
    expect(freeze.onPress).toHaveBeenCalledTimes(2)
  })

  it('holds while Space or Enter is down on the cell, once however long the key repeats', () => {
    const freeze = freezeTools()
    panel(freeze)
    const cell = screen.getByTestId('freeze-hold')
    fireEvent.keyDown(cell, { key: ' ' })
    fireEvent.keyDown(cell, { key: ' ', repeat: true })
    expect(freeze.onPress).toHaveBeenCalledTimes(1)
    fireEvent.keyUp(cell, { key: ' ' })
    expect(freeze.onPress).toHaveBeenLastCalledWith(false)
    fireEvent.keyDown(cell, { key: 'Enter' })
    expect(freeze.onPress).toHaveBeenLastCalledWith(true)
    fireEvent.keyDown(cell, { key: 'a' })
    expect(freeze.onPress).toHaveBeenCalledTimes(3)
  })

  it('is a held action to a key, a pad or a pedal, by a name of its own and not as a click', () => {
    panel(freezeTools())
    const cell = screen.getByTestId('freeze-hold')
    expect(mapTargetFor(cell, null)).toEqual({ target: { kind: 'action', id: FREEZE_HOLD_ACTION }, label: 'Freeze hold' })
    expect(text('freeze-hold')).toContain('sustain pedal')
    // Latch and Keep are pressed: a click on each.
    expect(mapTargetFor(screen.getByTestId('freeze-latch'), null)?.target).toEqual({ kind: 'action', id: 'ui:freeze-latch' })
    expect(mapTargetFor(screen.getByTestId('freeze-keep'), null)?.target).toEqual({ kind: 'action', id: 'ui:freeze-keep' })
  })

  it('lets go of a hold of its own when the cell loses the focus, unless it is latched', () => {
    const held = freezeTools({ held: true })
    const first = panel(held)
    fireEvent.keyDown(screen.getByTestId('freeze-hold'), { key: ' ' })
    fireEvent.blur(screen.getByTestId('freeze-hold'))
    expect(held.onPress).toHaveBeenLastCalledWith(false)
    first.unmount()
    const latched = freezeTools({ held: true, latch: true })
    panel(latched)
    fireEvent.keyDown(screen.getByTestId('freeze-hold'), { key: ' ' })
    fireEvent.blur(screen.getByTestId('freeze-hold'))
    expect(latched.onPress).toHaveBeenCalledTimes(1)
    expect(latched.onPress).toHaveBeenLastCalledWith(true)
  })

  it('keeps a hold that is a pedal’s when the cell loses the focus: the foot holds while the hands work the page', () => {
    const held = freezeTools({ held: true })
    panel(held)
    fireEvent.blur(screen.getByTestId('freeze-hold'))
    expect(held.onPress).not.toHaveBeenCalled()
    // Its own pointer having come up, it holds nothing of its own either.
    fireEvent.pointerDown(screen.getByTestId('freeze-hold'), { button: 0 })
    fireEvent.pointerUp(screen.getByTestId('freeze-hold'))
    fireEvent.blur(screen.getByTestId('freeze-hold'))
    expect(held.onPress.mock.calls).toEqual([[true], [false]])
  })

  it('switches the latch and keeps', () => {
    const freeze = freezeTools()
    panel(freeze)
    fireEvent.click(screen.getByTestId('freeze-latch'))
    expect(freeze.onLatchChange).toHaveBeenCalledWith(true)
    fireEvent.click(screen.getByTestId('freeze-keep'))
    expect(freeze.onKeep).toHaveBeenCalledTimes(1)
  })

  it('says how it stands, and what it listens to', () => {
    const rest = panel(freezeTools())
    expect(screen.getByTestId('freeze-hold').textContent).toContain('Hold to freeze')
    expect(screen.getByTestId('freeze-status').textContent).toContain('The whole pad is the button')
    expect(screen.getByTestId('record-state').textContent).toBe('Nothing held')
    expect(screen.getByTestId('freeze-listens').textContent).toBe('HoldsThe keys')
    rest.unmount()
    panel(freezeTools({ held: true, latch: true, inputOn: true }))
    expect(screen.getByTestId('freeze-hold').textContent).toContain('Holding')
    expect(screen.getByTestId('freeze-status').textContent).toBe('Held, press to let go')
    expect(screen.getByTestId('record-state').textContent).toBe('Holding')
    expect(screen.getByTestId('freeze-listens').textContent).toBe('HoldsThe keys and the live input')
    expect(text('freeze-latch')).toContain('next press')
  })

  it('shows why nothing was kept where the drawing is, until it is shut', () => {
    const freeze = freezeTools({ note: 'Nothing has been frozen.' })
    panel(freeze)
    expect(screen.getByTestId('freeze-note').textContent).toContain('Nothing has been frozen.')
    fireEvent.click(screen.getByTestId('freeze-note-close'))
    expect(freeze.onNoteDismiss).toHaveBeenCalledTimes(1)
  })

  it('waits for audio, and for a Keep that is landing', () => {
    panel(freezeTools({ keeping: true }), false)
    expect((screen.getByTestId('freeze-hold') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.getByTestId('freeze-keep').textContent).toBe('Keeping')
  })
})

describe('freezePath', () => {
  it('draws a bar for each band that sounds, low on the left, taller where it is louder', () => {
    const levels = new Uint8Array(FREEZE_BINS)
    levels[0] = 255
    levels[FREEZE_DRAWN_BINS - 1] = 128
    // Above what is drawn.
    levels[FREEZE_DRAWN_BINS] = 255
    expect(freezePath(levels)).toBe('M0.78 100V4.0M99.22 100V51.8')
    expect(freezePath(new Uint8Array(FREEZE_BINS))).toBe('')
  })
})

describe('what Freeze is set to', () => {
  it('is Sustain in Latch, the held sound alone, with Hold off', () => {
    expect(FREEZE_PARAMS).toMatchObject({ mode: 2, hold: 0, mix: 1 })
  })

  it('remembers the latch in the browser, and nothing else', () => {
    expect(readFreeze(null)).toEqual(DEFAULT_FREEZE)
    expect(readFreeze({ getItem: () => '{"latch":true,"held":true}' })).toEqual({ latch: true })
    expect(readFreeze({ getItem: () => 'not json' })).toEqual(DEFAULT_FREEZE)
    expect(FREEZE_KEY).toBe('ambient-live.freeze')
  })
})
