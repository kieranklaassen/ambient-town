// @vitest-environment jsdom
//
// The row in Settings, Look, that picks how the effects and the instruments
// are drawn: Studio (the default) or Flat.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo, type PlateLook } from '@kieranklaassen/live-mix/react'

import PlateLookSwitch from '@/pages/live/plate-look'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

function show(look: PlateLook) {
  const onLookChange = vi.fn<(look: PlateLook) => void>()
  const view = render(<PlateLookSwitch look={look} onLookChange={onLookChange} />)
  return { ...view, onLookChange }
}

describe('the plate look row', () => {
  it('shows the two looks as one choice, with the one in use lit', () => {
    show('studio')
    const cells = screen.getAllByRole('radio')
    expect(cells.map((cell) => cell.textContent)).toEqual(['Studio', 'Flat'])
    expect(screen.getByRole('radiogroup', { name: 'Effects and instruments' }).contains(cells[0])).toBe(true)
    expect(screen.getByTestId('plate-look-studio').getAttribute('aria-checked')).toBe('true')
    expect(screen.getByTestId('plate-look-flat').getAttribute('aria-checked')).toBe('false')
  })

  it('asks for the look that is pressed', () => {
    const { onLookChange, rerender } = show('studio')
    fireEvent.click(screen.getByTestId('plate-look-flat'))
    expect(onLookChange).toHaveBeenLastCalledWith('flat')
    rerender(<PlateLookSwitch look="flat" onLookChange={onLookChange} />)
    expect(screen.getByTestId('plate-look-flat').getAttribute('aria-checked')).toBe('true')
    fireEvent.click(screen.getByTestId('plate-look-studio'))
    expect(onLookChange).toHaveBeenLastCalledWith('studio')
  })

  it('says in the info view what each look is, and which is in use', () => {
    const { container } = show('flat')
    expect(undescribedControls(container)).toEqual([])
    const studio = resolveInfo(screen.getByTestId('plate-look-studio'))
    expect(studio?.title).toBe('Studio')
    expect(studio?.text).toContain('photographed from above')
    expect(studio?.text).not.toContain('In use now')
    expect(resolveInfo(screen.getByTestId('plate-look-flat'))?.text).toContain('In use now')
  })
})
