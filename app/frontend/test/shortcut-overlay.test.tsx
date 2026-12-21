// @vitest-environment jsdom
//
// The sheet of shortcuts: a key that is out of reach is faded, and the line
// that says why is not.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { SHORTCUT_HELP } from '@/pages/live/keymap'
import ShortcutOverlay, { lineParts } from '@/pages/live/shortcut-overlay'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

/** Whether the element or anything it stands in steps back, as what is out of reach does. */
function faded(element: Element): boolean {
  return element.closest('.al-sheet__off, [class*="opacity-"]') !== null
}

describe('ShortcutOverlay', () => {
  it('fades a letter the computer keyboard is playing, and says why once, at full strength', () => {
    render(<ShortcutOverlay open onClose={() => {}} computerKeys />)
    const rows = [...screen.getByTestId('shortcut-overlay').querySelectorAll('li[data-asleep]')]
    expect(rows.length).toBeGreaterThan(0)
    for (const row of rows) {
      expect(faded(row.querySelector('p')!)).toBe(true)
      expect(faded(row.querySelector('kbd')!)).toBe(true)
      // Each of them leads to the one line that says why, for who hears the list read.
      const reason = document.getElementById(row.querySelector('[aria-describedby]')!.getAttribute('aria-describedby')!)!
      expect(faded(reason)).toBe(false)
      expect(reason.textContent).toBe('A dim letter plays a note while the computer keyboard is on: N turns it off.')
    }
    expect(screen.getAllByTestId('shortcut-overlay-asleep')).toHaveLength(1)
  })

  it('fades nothing of those letters while the computer keyboard is off', () => {
    render(<ShortcutOverlay open onClose={() => {}} computerKeys={false} />)
    const sheet = screen.getByTestId('shortcut-overlay')
    expect(sheet.querySelector('li[data-asleep]')).toBeNull()
    expect(screen.queryByTestId('shortcut-overlay-asleep')).toBeNull()
  })

  it('says what each key does in a line, and the rest of it once Details is pressed', () => {
    const { container } = render(<ShortcutOverlay open onClose={() => {}} computerKeys={false} />)
    const sheet = screen.getByTestId('shortcut-overlay')
    const line = (does: string) => [...sheet.querySelectorAll('li')].find((each) => each.querySelector('p')?.textContent === does)!
    expect(sheet.querySelectorAll('li')).toHaveLength(SHORTCUT_HELP.length)
    expect(line('Duplicate the loop').querySelectorAll('p')).toHaveLength(1)
    expect(undescribedControls(container)).toEqual([])

    const details = screen.getByTestId('shortcut-overlay-details')
    expect(details.getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(details)
    expect(details.getAttribute('aria-pressed')).toBe('true')
    expect([...line('Duplicate the loop').querySelectorAll('p')].map((each) => each.textContent)).toEqual([
      'Duplicate the loop',
      'The piece is twice as long, with everything painted again in its second half',
    ])
    // The keys the app chose for itself say so there too.
    expect(line('Select, paint, erase, automate or sketch').textContent).toContain('The app\'s own key')
    expect(undescribedControls(container)).toEqual([])
  })

  it('leaves nothing of a line out between its two parts', () => {
    for (const { description } of SHORTCUT_HELP) {
      const { does, more } = lineParts(description)
      const words = (text: string) => text.toLowerCase().match(/[^\s.;:]+/g)
      expect(words(`${does} ${more}`)).toEqual(words(description))
      // A line is one that is taken in at a glance.
      expect(does.length, does).toBeLessThan(140)
    }
    expect(lineParts('With Select: select a part. The box takes the rest')).toEqual({ does: 'With Select: select a part', more: 'The box takes the rest' })
    expect(lineParts('Start again (a tab keeps this key: use File)')).toEqual({ does: 'Start again (a tab keeps this key: use File)', more: '' })
  })

  it('draws each key as a cap, and a gesture in words', () => {
    render(<ShortcutOverlay open onClose={() => {}} computerKeys={false} />)
    const keysOf = (does: string) => {
      const line = [...screen.getByTestId('shortcut-overlay').querySelectorAll('li')].find((each) => each.querySelector('p')?.textContent === does)!
      const keys = line.querySelector('kbd')!
      return { text: keys.textContent, caps: [...keys.querySelectorAll('.al-keycap')].map((cap) => cap.textContent) }
    }
    expect(keysOf('Merge the selected strokes into one stroke of one new sound, rendered to audio')).toEqual({ text: 'Ctrl+J', caps: ['Ctrl', 'J'] })
    expect(keysOf('Zoom the timeline in or out (Ctrl+wheel zooms where the pointer is)')).toEqual({ text: '+ / -', caps: ['+', '-'] })
    expect(keysOf('Open the settings')).toEqual({ text: 'Ctrl+,', caps: ['Ctrl', ','] })
    expect(keysOf('With Select: add the stroke to the selection, or take it out')).toEqual({ text: 'Shift+click a stroke', caps: ['Shift'] })
    expect(keysOf('Open the effects of its sound in the bottom bar')).toEqual({ text: 'Double-click a stroke', caps: [] })
    expect(keysOf('Black keys').caps).toEqual(['W', 'E', 'T', 'Y', 'U', 'O', 'P'])
  })
})
