// @vitest-environment jsdom
//
// The panel the bottom bar's pickers share (`picker.tsx`), by itself: which
// keys it takes for the list and the search, and which it leaves to the cell
// the focus is on.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useRef } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { PlayCell } from '@/pages/live/browser-list'
import { Chip, PickerPanel } from '@/pages/live/picker'

afterEach(cleanup)

function open() {
  const onType = vi.fn()
  const onEnter = vi.fn()
  const onPlay = vi.fn()
  function Panel() {
    const cellRef = useRef<HTMLButtonElement>(null)
    const searchRef = useRef<HTMLInputElement>(null)
    return (
      <>
        <button type="button" ref={cellRef}>
          Sound
        </button>
        <PickerPanel
          open
          anchorRef={cellRef}
          onClose={() => {}}
          label="Sounds"
          id="sounds"
          width={300}
          height={200}
          searchRef={searchRef}
          onType={onType}
          onMove={() => {}}
          onEnter={onEnter}
          testId="panel"
        >
          <input ref={searchRef} aria-label="Search" data-testid="search" />
          <Chip label="All" on onClick={() => {}} title="Every row" testId="chip" />
          <PlayCell playing={false} onClick={onPlay} label="Play the row" testId="play" info="Plays the row." />
        </PickerPanel>
      </>
    )
  }
  render(<Panel />)
  return { onType, onEnter, onPlay }
}

describe('PickerPanel, a key pressed on a play cell', () => {
  it('leaves Space to the cell, which plays and stops', () => {
    const { onType } = open()
    const play = screen.getByTestId('play')
    play.focus()
    // Not kept from the cell: true says nothing prevented what the key does by itself, a press of the button.
    expect(fireEvent.keyDown(play, { key: ' ' })).toBe(true)
    expect(onType).not.toHaveBeenCalled()
    expect(document.activeElement).toBe(play)
  })

  it('takes Return for the list, and a letter for the search', () => {
    const { onType, onEnter } = open()
    const play = screen.getByTestId('play')
    play.focus()
    expect(fireEvent.keyDown(play, { key: 'Enter' })).toBe(false)
    expect(onEnter).toHaveBeenCalledWith(false)
    play.focus()
    expect(fireEvent.keyDown(play, { key: 'e' })).toBe(false)
    expect(onType).toHaveBeenCalledWith('e')
    expect(document.activeElement).toBe(screen.getByTestId('search'))
  })

  it('leaves Space and Return on a chip to the chip', () => {
    const { onType, onEnter } = open()
    const chip = screen.getByTestId('chip')
    chip.focus()
    expect(fireEvent.keyDown(chip, { key: ' ' })).toBe(true)
    expect(fireEvent.keyDown(chip, { key: 'Enter' })).toBe(true)
    expect(onType).not.toHaveBeenCalled()
    expect(onEnter).not.toHaveBeenCalled()
    expect(document.activeElement).toBe(chip)
  })
})
