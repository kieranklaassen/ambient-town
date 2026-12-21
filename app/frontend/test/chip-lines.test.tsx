// @vitest-environment jsdom
//
// Chips on as many lines as they need, cut where there is no room for all of
// them: under a whole line, with how many are left said below. jsdom lays
// nothing out, so where the chips stand is given here.

import { cleanup, createEvent, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import ChipLines, { cutLines } from '@/pages/live/chip-lines'

import { undescribedControls } from './info-coverage'

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

/** Four lines of two chips, 22 px high and 4 px apart. */
const lines = [0, 26, 52, 78].flatMap((top) => [{ bottom: top + 22 }, { bottom: top + 22 }])

describe('where the lines of chips are cut', () => {
  it('is nowhere while all of them fit', () => {
    expect(cutLines(lines, 100)).toBeNull()
    expect(cutLines([], 0)).toBeNull()
  })

  it('is under a whole line, which leaves room to say how many are left', () => {
    expect(cutLines(lines, 99)).toEqual({ height: 74, below: 2 })
    expect(cutLines(lines, 90)).toEqual({ height: 48, below: 4 })
    // The chips of a line that is only half there are among those that are left.
    expect(cutLines(lines, 60)).toEqual({ height: 22, below: 6 })
  })

  it('is under the first line at the least, whatever the room', () => {
    expect(cutLines(lines, 10)).toEqual({ height: 22, below: 6 })
  })

  it('counts what is still below as the list is scrolled, down to none', () => {
    expect(cutLines(lines, 70, 26)).toEqual({ height: 48, below: 2 })
    expect(cutLines(lines, 70, 52)).toEqual({ height: 48, below: 0 })
  })
})

describe('a list of chips', () => {
  const chips = (room: number) => {
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(room)
    vi.spyOn(HTMLElement.prototype, 'offsetHeight', 'get').mockReturnValue(22)
    vi.spyOn(HTMLElement.prototype, 'offsetTop', 'get').mockImplementation(function (this: HTMLElement) {
      return 26 * [...(this.parentElement?.children ?? [])].indexOf(this)
    })
    render(
      <ChipLines as="ul" aria-label="Presets">
        {['One', 'Two', 'Three', 'Four'].map((name) => (
          <li key={name}>{name}</li>
        ))}
      </ChipLines>,
    )
    return screen.getByRole('list', { name: 'Presets' })
  }

  it('is as tall as its whole lines and says how many more there are', () => {
    const list = chips(70)
    expect(list.style.blockSize).toBe('48px')
    expect(list.parentElement?.textContent).toContain('2 more below')
    // A reader has all of them in the list, and no use for the count.
    expect(screen.getAllByRole('listitem')).toHaveLength(4)
    expect(screen.getByText('2 more below').getAttribute('aria-hidden')).toBe('true')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('brings the next lines with a press on the count, and the first again from the last', () => {
    const list = chips(70)
    const more = () => list.parentElement!.querySelector<HTMLButtonElement>('.al-chip-lines__more')!
    fireEvent.click(more())
    expect(list.scrollTop).toBe(52)
    fireEvent.scroll(list)
    expect(more().textContent).toBe('The last of them')
    fireEvent.click(more())
    expect(list.scrollTop).toBe(0)
    // It is the pointer's: the keys go from chip to chip, and a press leaves the focus where it was.
    expect(more().tabIndex).toBe(-1)
    const down = createEvent.mouseDown(more())
    fireEvent(more(), down)
    expect(down.defaultPrevented).toBe(true)
  })

  it('says nothing of the kind while they all fit', () => {
    const list = chips(200)
    expect(list.style.blockSize).toBe('')
    expect(list.parentElement?.textContent).toBe('OneTwoThreeFour')
  })
})
