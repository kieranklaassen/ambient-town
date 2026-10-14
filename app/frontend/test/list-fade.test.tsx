// @vitest-environment jsdom
//
// A list in the bottom bar says which of its ends it cuts (`useListFade`), so
// that the stylesheet can fade that end in place of a scroll bar.

import { render } from '@testing-library/react'
import { useRef } from 'react'
import { describe, expect, it } from 'vitest'

import { listCut, useListFade } from '../pages/live/list-fade'

/** A list of `needs` pixels of rows in `room` pixels of bar, scrolled `at` from its top. */
function List({ room, needs, at }: { room: number; needs: number; at: number }) {
  const list = useRef<HTMLDivElement | null>(null)
  useListFade(list)
  return (
    <div
      ref={(element) => {
        // jsdom lays nothing out: the heights a list reads are given here.
        if (element) {
          Object.defineProperty(element, 'clientHeight', { value: room, configurable: true })
          Object.defineProperty(element, 'scrollHeight', { value: needs, configurable: true })
          Object.defineProperty(element, 'scrollTop', { value: at, writable: true, configurable: true })
        }
        list.current = element
      }}
      data-testid="list"
    />
  )
}

/** The list of a render of its own: nothing here clears the one before. */
const listOf = (container: HTMLElement) => container.querySelector<HTMLElement>('[data-testid="list"]')!

describe('listCut', () => {
  it('cuts neither end of a list that stands whole in its room', () => {
    expect(listCut(0, 300, 300)).toBe(null)
    // Measured a pixel out either way, a list that fits is still whole.
    expect(listCut(0, 300, 300.6)).toBe(null)
    expect(listCut(0.4, 300, 300)).toBe(null)
  })

  it('cuts the end of a list longer than its room', () => {
    expect(listCut(0, 132, 520)).toBe('end')
  })

  it('cuts the start of a list scrolled to its last row', () => {
    expect(listCut(388, 132, 520)).toBe('start')
  })

  it('cuts both ends in the middle of it', () => {
    expect(listCut(200, 132, 520)).toBe('both')
  })
})

describe('useListFade', () => {
  it('writes the end it cuts onto a list longer than its room', () => {
    const { container } = render(<List room={132} needs={520} at={0} />)
    expect(listOf(container).dataset.cut).toBe('end')
  })

  it('writes nothing onto a list that stands whole', () => {
    const { container } = render(<List room={520} needs={520} at={0} />)
    expect(listOf(container).dataset.cut).toBe(undefined)
  })

  it('lets go of the list it was reading when it goes', () => {
    const { container, unmount } = render(<List room={132} needs={520} at={0} />)
    const list = listOf(container)
    unmount()
    list.scrollTop = 388
    list.dispatchEvent(new Event('scroll'))
    // Still the end it cut when it was read last: nothing reads it now.
    expect(list.dataset.cut).toBe('end')
  })

  it('reads the ends again as the list is scrolled', () => {
    const { container } = render(<List room={132} needs={520} at={0} />)
    const list = listOf(container)
    list.scrollTop = 200
    list.dispatchEvent(new Event('scroll'))
    expect(list.dataset.cut).toBe('both')
    list.scrollTop = 388
    list.dispatchEvent(new Event('scroll'))
    expect(list.dataset.cut).toBe('start')
  })
})
