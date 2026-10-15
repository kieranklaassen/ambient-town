// @vitest-environment jsdom
//
// A part of the bottom bar reads how wide it is inside (`useRoom`), so that
// what it draws is drawn at the room it really has.

import { act, cleanup, render } from '@testing-library/react'
import { useRef } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { useRoom } from '../pages/live/part-room'

/** The widths given to a part, and what is asked of the observer it is read by: jsdom lays nothing out and reports no resize. */
const widths = new Map<Element, number>()
const observed: { watch: () => void; parts: Element[]; let_go: number } = { watch: () => {}, parts: [], let_go: 0 }

/** A resize as the browser reports one: the part is given a new width and whoever reads it is told. */
const resize = (part: Element, wide: number) =>
  act(() => {
    widths.set(part, wide)
    observed.watch()
  })

class SaysWhenResized {
  constructor(watch: () => void) {
    observed.watch = watch
  }
  observe(part: Element) {
    observed.parts.push(part)
  }
  unobserve() {}
  disconnect() {
    observed.let_go += 1
  }
}

/** A part `wide` pixels wide inside, saying the room it was read at. */
function Part({ wide }: { wide: number }) {
  const part = useRef<HTMLDivElement | null>(null)
  const room = useRoom(part)
  return (
    <div
      ref={(element) => {
        if (element) {
          // React detaches and reattaches a ref of its own on every commit: the width given stands until a resize.
          if (!widths.has(element)) widths.set(element, wide)
          Object.defineProperty(element, 'clientWidth', { configurable: true, get: () => widths.get(element) ?? 0 })
        }
        part.current = element
      }}
      data-testid="part"
    >
      {room === null ? 'not measured' : String(room)}
    </div>
  )
}

const partOf = (container: HTMLElement) => container.querySelector<HTMLElement>('[data-testid="part"]')!

afterEach(() => {
  cleanup()
  vi.unstubAllGlobals()
  widths.clear()
  observed.watch = () => {}
  observed.parts = []
  observed.let_go = 0
})

describe('useRoom', () => {
  it('says how wide the part is inside', () => {
    const { container } = render(<Part wide={228} />)
    expect(partOf(container).textContent).toBe('228')
  })

  it('says nothing of a part that is not laid out, so that what it draws falls back', () => {
    const { container } = render(<Part wide={0} />)
    expect(partOf(container).textContent).toBe('not measured')
  })

  it('says the new width as the part is resized, and lets the part go with it', async () => {
    vi.stubGlobal('ResizeObserver', SaysWhenResized)
    const { container, unmount } = render(<Part wide={250} />)
    const part = partOf(container)
    expect(part.textContent).toBe('250')
    expect(observed.parts).toEqual([part])
    // The block gives its width to the chain: the part narrows under the picture it is drawn with.
    await resize(part, 161)
    expect(part.textContent).toBe('161')
    // A part laid out to nothing, as one in a screen that is put away is, keeps the width it was read at.
    await resize(part, 0)
    expect(part.textContent).toBe('161')
    expect(observed.let_go).toBe(0)
    unmount()
    expect(observed.let_go).toBe(1)
  })
})
