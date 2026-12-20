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

import PlateLookSwitch, { STUDIO_NOT_DRAWN_NOTE } from '@/pages/live/plate-look'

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

  it('says nothing more where the plates are drawn as picked', () => {
    show('studio')
    expect(screen.queryByTestId('plate-look-note')).toBeNull()
    expect((screen.getByTestId('plate-look-studio') as HTMLButtonElement).disabled).toBe(false)
  })

  it('lights Flat, switches Studio off and says why where the browser cannot draw Studio', () => {
    const onLookChange = vi.fn<(look: PlateLook) => void>()
    const { container } = render(<PlateLookSwitch look="studio" drawn="flat" onLookChange={onLookChange} />)
    const studio = screen.getByTestId('plate-look-studio') as HTMLButtonElement
    const flat = screen.getByTestId('plate-look-flat')
    // What is in use is Flat, and the row says so; Studio has nothing to switch here.
    expect(flat.getAttribute('aria-checked')).toBe('true')
    expect(flat.className).toContain('al-panel__option--on')
    expect(studio.getAttribute('aria-checked')).toBe('false')
    expect(studio.className).not.toContain('al-panel__option--on')
    expect(studio.disabled).toBe(true)
    // The word why is on the page, not only in the info view.
    const note = screen.getByTestId('plate-look-note')
    expect(note.textContent).toBe(STUDIO_NOT_DRAWN_NOTE)
    expect(note.textContent).toContain('WebGL')
    expect(note.getAttribute('role')).toBe('status')
    expect(undescribedControls(container)).toEqual([])
    expect(resolveInfo(studio)?.text).toContain('no WebGL')
    expect(resolveInfo(flat)?.text).toContain('because this browser cannot draw Studio')
    // Flat can still be picked for good.
    fireEvent.click(flat)
    expect(onLookChange).toHaveBeenLastCalledWith('flat')
  })

  it('is the plain row again once Flat is picked there', () => {
    render(<PlateLookSwitch look="flat" drawn="flat" onLookChange={() => {}} />)
    expect(screen.queryByTestId('plate-look-note')).toBeNull()
    expect((screen.getByTestId('plate-look-studio') as HTMLButtonElement).disabled).toBe(false)
    expect(screen.getByTestId('plate-look-flat').getAttribute('aria-checked')).toBe('true')
  })
})
