// @vitest-environment jsdom
//
// The sheet of shortcuts: a key that is out of reach is faded, and the line
// under it that says why is not.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import ShortcutOverlay from '@/pages/live/shortcut-overlay'

afterEach(cleanup)

/** Whether the element or anything it stands in is faded. */
function faded(element: Element): boolean {
  return element.closest('[class*="opacity-"]') !== null
}

describe('ShortcutOverlay', () => {
  it('fades a letter the computer keyboard is playing, and leaves the line that says so at full strength', () => {
    render(<ShortcutOverlay open onClose={() => {}} computerKeys />)
    const rows = [...screen.getByTestId('shortcut-overlay').querySelectorAll('li[data-asleep]')]
    expect(rows.length).toBeGreaterThan(0)
    for (const row of rows) {
      const [description, ...reasons] = row.querySelectorAll('p')
      expect(faded(description)).toBe(true)
      expect(faded(row.querySelector('kbd')!)).toBe(true)
      expect(reasons.length).toBeGreaterThan(0)
      for (const reason of reasons) expect(faded(reason)).toBe(false)
      expect(reasons[0].textContent).toMatch(/it is on, so this letter plays a note$/)
    }
  })

  it('fades nothing of those letters while the computer keyboard is off', () => {
    render(<ShortcutOverlay open onClose={() => {}} computerKeys={false} />)
    const sheet = screen.getByTestId('shortcut-overlay')
    expect(sheet.querySelector('li[data-asleep]')).toBeNull()
  })
})
