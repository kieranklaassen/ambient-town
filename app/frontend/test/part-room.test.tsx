// @vitest-environment jsdom
//
// A part of the bottom bar reads how wide it is inside (`useRoom`), so that
// what it draws is drawn at the room it really has.

import { render } from '@testing-library/react'
import { useRef } from 'react'
import { describe, expect, it } from 'vitest'

import { useRoom } from '../pages/live/part-room'

/** A part `wide` pixels wide inside, saying the room it was read at. */
function Part({ wide }: { wide: number }) {
  const part = useRef<HTMLDivElement | null>(null)
  const room = useRoom(part)
  return (
    <div
      ref={(element) => {
        // jsdom lays nothing out: the width a part reads is given here.
        if (element) Object.defineProperty(element, 'clientWidth', { value: wide, configurable: true })
        part.current = element
      }}
      data-testid="part"
    >
      {room === null ? 'not measured' : String(room)}
    </div>
  )
}

const partOf = (container: HTMLElement) => container.querySelector<HTMLElement>('[data-testid="part"]')!

describe('useRoom', () => {
  it('says how wide the part is inside', () => {
    const { container } = render(<Part wide={228} />)
    expect(partOf(container).textContent).toBe('228')
  })

  it('says nothing of a part that is not laid out, so that what it draws falls back', () => {
    const { container } = render(<Part wide={0} />)
    expect(partOf(container).textContent).toBe('not measured')
  })
})
