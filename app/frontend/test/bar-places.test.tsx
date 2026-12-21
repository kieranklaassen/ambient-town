// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import BarPlaces, { inputPlaceNote } from '../pages/live/bar-places'
import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const NOTES = { mix: '2', sound: 'Choir pad', instrument: 'Sine', plugins: '4' }
const LEVELS = { sound: null, instrument: null, input: null, master: null }

describe('the Mic tab and the ways of Record', () => {
  it('says whether the input is on while no way is at work', () => {
    expect(inputPlaceNote(false, [])).toBe('Off')
    expect(inputPlaceNote(true, [])).toBe('On')
  })

  it('says a moment is held, which way is at work, or how many', () => {
    expect(inputPlaceNote(false, ['freeze'])).toBe('Holding')
    expect(inputPlaceNote(true, ['tape'])).toBe('Tape at work')
    expect(inputPlaceNote(true, ['freeze', 'grains'])).toBe('2 ways at work')
  })

  it('lights the note and a lamp on the Mic tab alone while a way is at work', () => {
    const { rerender } = render(
      <BarPlaces here="mix" notes={{ ...NOTES, input: inputPlaceNote(false, ['freeze']) }} levels={LEVELS} atWork onShow={() => {}} />,
    )
    expect(screen.getByTestId('bar-place-input-note').textContent).toBe('Holding')
    expect(screen.getByTestId('bar-place-input-note').hasAttribute('data-at-work')).toBe(true)
    expect(screen.getByTestId('bar-place-input').hasAttribute('data-at-work')).toBe(true)
    // Where the note is not shown, the place's title says it.
    expect(screen.getByTestId('bar-place-input').title).toBe('The chain of the live input: Holding')
    expect(screen.getByTestId('bar-place-input-note').querySelector('.al-bar-tab__rest')).toBeNull()
    expect(screen.getByTestId('bar-place-instrument').hasAttribute('data-at-work')).toBe(false)
    expect(screen.getByTestId('bar-place-sound-note').hasAttribute('data-at-work')).toBe(false)

    // A way's note has its last words apart, which a place too narrow for the whole of it leaves off.
    rerender(<BarPlaces here="mix" notes={{ ...NOTES, input: inputPlaceNote(true, ['tape']) }} levels={LEVELS} atWork onShow={() => {}} />)
    expect(screen.getByTestId('bar-place-input-note').textContent).toBe('Tape at work')
    expect(screen.getByTestId('bar-place-input-note').querySelector('.al-bar-tab__rest')?.textContent).toBe(' at work')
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

describe('the tabs of the bottom bar', () => {
  const notes = { ...NOTES, input: 'Off' }
  const names = () => [...screen.getByTestId('bar-places').children].map((tab) => tab.querySelector('.al-bar-tab__name')!.textContent)
  const pressed = () => screen.getAllByRole('button', { pressed: true }).map((tab) => tab.dataset.testid)

  it('has a tab for the Master and for the plug-ins only while they show', () => {
    const { rerender } = render(<BarPlaces here="mix" notes={notes} levels={LEVELS} onShow={() => {}} />)
    expect(names()).toEqual(['Mix', 'Sound', 'Keys', 'Mic'])
    expect(pressed()).toEqual(['strip-view-mix'])
    rerender(<BarPlaces here="master" notes={notes} levels={LEVELS} onShow={() => {}} />)
    expect(names()).toEqual(['Mix', 'Sound', 'Keys', 'Mic', 'Master'])
    expect(pressed()).toEqual(['bar-place-master'])
    rerender(<BarPlaces here="plugins" notes={notes} levels={LEVELS} onShow={() => {}} />)
    expect(names()).toEqual(['Mix', 'Sound', 'Keys', 'Mic', 'Plug-ins'])
    expect(pressed()).toEqual(['bar-place-plugins'])
    expect(screen.getByTestId('bar-place-plugins-note').textContent).toBe('4')
  })

  it('marks such a tab, which a row too narrow for all of them leaves out: the list beside it says the same', () => {
    render(<BarPlaces here="master" notes={notes} levels={LEVELS} onShow={() => {}} />)
    const passing = [...screen.getByTestId('bar-places').children].filter((tab) => tab.hasAttribute('data-passing'))
    expect(passing.map((tab) => (tab as HTMLElement).dataset.testid)).toEqual(['bar-place-master'])
  })

  it('underlines none while the bar is folded, and says which was pressed all the same', () => {
    const onShow = vi.fn()
    render(<BarPlaces here="instrument" folded notes={notes} levels={LEVELS} onShow={onShow} />)
    expect(screen.queryAllByRole('button', { pressed: true })).toEqual([])
    fireEvent.click(screen.getByTestId('bar-place-instrument'))
    fireEvent.click(screen.getByTestId('strip-view-mix'))
    expect(onShow.mock.calls).toEqual([['instrument'], ['mix']])
  })

  it('is in the colour of what it opens, with the level of it, and the Mix has neither', () => {
    const { container } = render(
      <BarPlaces here="mix" notes={notes} levels={LEVELS} sound={{ name: 'Choir pad', hue: 'var(--lm-brush-3)' }} onShow={() => {}} />,
    )
    const tabs = [...screen.getByTestId('bar-places').children] as HTMLElement[]
    expect(tabs.map((tab) => tab.style.getPropertyValue('--al-tab-hue'))).toEqual(['', 'var(--lm-brush-3)', 'var(--al-ch-keys)', 'var(--al-ch-mic)'])
    expect(tabs.map((tab) => tab.querySelector('[role="meter"]')?.getAttribute('aria-label') ?? null)).toEqual([null, 'Sound level', 'Keys level', 'Mic level'])
    expect(undescribedControls(container)).toEqual([])
  })

  it('wears the sign its strip has in the Mix: that of the kind of the sound, and a dot where the kind is not known', () => {
    const sign = (id: string) => screen.getByTestId(`bar-place-${id}`).querySelector('.al-bar-tab__sign')!.firstElementChild!
    const sound = { name: 'Choir pad', hue: 'var(--lm-brush-3)' }
    const { container, rerender } = render(<BarPlaces here="master" notes={notes} levels={LEVELS} sound={{ ...sound, kind: 'pad' }} onShow={() => {}} />)
    expect(['sound', 'instrument', 'input', 'master'].map((id) => sign(id).tagName)).toEqual(['svg', 'svg', 'svg', 'svg'])
    expect(screen.getByTestId('strip-view-mix').querySelector('.al-bar-tab__sign')).toBeNull()
    rerender(<BarPlaces here="mix" notes={notes} levels={LEVELS} sound={sound} onShow={() => {}} />)
    expect(sign('sound').tagName).toBe('I')
    expect(undescribedControls(container)).toEqual([])
  })
})
