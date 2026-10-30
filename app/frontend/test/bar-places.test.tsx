// @vitest-environment jsdom
import { cleanup, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import BarPlaces, { inputPlaceNote } from '../pages/live/bar-places'

afterEach(cleanup)

const NOTES = { mix: '2 sounds', sound: 'Choir pad', instrument: 'Sine' }
const LEVELS = { sound: null, instrument: null, input: null }

describe('the Mic place and the ways of Record', () => {
  it('says whether the input is on while no way is at work', () => {
    expect(inputPlaceNote(false, [])).toBe('Off')
    expect(inputPlaceNote(true, [])).toBe('On')
  })

  it('says a moment is held, which way is at work, or how many', () => {
    expect(inputPlaceNote(false, ['freeze'])).toBe('Holding')
    expect(inputPlaceNote(true, ['tape'])).toBe('Tape at work')
    expect(inputPlaceNote(true, ['freeze', 'grains'])).toBe('2 ways at work')
  })

  it('lights the note and a lamp on the Mic place alone while a way is at work', () => {
    const { rerender } = render(
      <BarPlaces here="mix" notes={{ ...NOTES, input: inputPlaceNote(false, ['freeze']) }} levels={LEVELS} atWork onShow={() => {}} />,
    )
    expect(screen.getByTestId('bar-place-input-note').textContent).toBe('Holding')
    expect(screen.getByTestId('bar-place-input-note').hasAttribute('data-at-work')).toBe(true)
    expect(screen.getByTestId('bar-place-input').hasAttribute('data-at-work')).toBe(true)
    // Where the note is not shown, the place's title says it.
    expect(screen.getByTestId('bar-place-input').title).toBe('The chain of the live input: Holding')
    expect(screen.getByTestId('bar-place-input-note').querySelector('.al-places__rest')).toBeNull()
    expect(screen.getByTestId('bar-place-instrument').hasAttribute('data-at-work')).toBe(false)
    expect(screen.getByTestId('bar-place-sound-note').hasAttribute('data-at-work')).toBe(false)

    // A way's note has its last words apart, which a place too narrow for the whole of it leaves off.
    rerender(<BarPlaces here="mix" notes={{ ...NOTES, input: inputPlaceNote(true, ['tape']) }} levels={LEVELS} atWork onShow={() => {}} />)
    expect(screen.getByTestId('bar-place-input-note').textContent).toBe('Tape at work')
    expect(screen.getByTestId('bar-place-input-note').querySelector('.al-places__rest')?.textContent).toBe(' at work')
    rerender(
      <BarPlaces here="mix" notes={{ ...NOTES, input: inputPlaceNote(true, ['freeze', 'grains']) }} levels={LEVELS} atWork onShow={() => {}} />,
    )
    expect(screen.getByTestId('bar-place-input-note').firstChild?.textContent).toBe('2 ways')

    rerender(<BarPlaces here="mix" notes={{ ...NOTES, input: inputPlaceNote(false, []) }} levels={LEVELS} onShow={() => {}} />)
    expect(screen.getByTestId('bar-place-input-note').textContent).toBe('Off')
    expect(screen.getByTestId('bar-place-input').hasAttribute('data-at-work')).toBe(false)
    expect(screen.getByTestId('bar-place-input').title).toBe('The chain of the live input')
  })
})
