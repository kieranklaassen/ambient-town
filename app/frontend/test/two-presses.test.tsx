// @vitest-environment jsdom
//
// A press that takes something away for good: at once with a pointer, which
// had to hover over the row to find it, and twice with a finger.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { ARMED_MS, needsSecondPress, useTwoPresses } from '@/pages/live/use-two-presses'

afterEach(() => {
  cleanup()
  vi.useRealTimers()
})

function Rows({ twice, onDelete }: { twice: boolean; onDelete: (id: string) => void }) {
  const twoPresses = useTwoPresses(twice)
  return (
    <ul>
      {['a', 'b'].map((id) => (
        <li key={id}>
          <button
            type="button"
            data-testid={`delete-${id}`}
            data-armed={twoPresses.armed === id ? '' : undefined}
            onClick={() => twoPresses.press(id, () => onDelete(id))}
          >
            ×
          </button>
        </li>
      ))}
    </ul>
  )
}

describe('needsSecondPress', () => {
  it('is a screen with nothing to hover with', () => {
    expect(needsSecondPress({ matchMedia: (query: string) => ({ matches: query === '(hover: none)' }) as MediaQueryList })).toBe(true)
    expect(needsSecondPress({ matchMedia: () => ({ matches: false }) as MediaQueryList })).toBe(false)
    // Where the browser cannot say, a press is a press.
    expect(needsSecondPress(null)).toBe(false)
    expect(needsSecondPress({} as Pick<Window, 'matchMedia'>)).toBe(false)
  })
})

describe('useTwoPresses', () => {
  it('runs at once for a pointer', () => {
    const onDelete = vi.fn()
    render(<Rows twice={false} onDelete={onDelete} />)
    fireEvent.click(screen.getByTestId('delete-a'))
    expect(onDelete).toHaveBeenCalledWith('a')
    expect(screen.getByTestId('delete-a').hasAttribute('data-armed')).toBe(false)
  })

  it('arms on a finger\'s first press and runs on the second', () => {
    const onDelete = vi.fn()
    render(<Rows twice onDelete={onDelete} />)
    fireEvent.click(screen.getByTestId('delete-a'))
    expect(onDelete).not.toHaveBeenCalled()
    expect(screen.getByTestId('delete-a').hasAttribute('data-armed')).toBe(true)
    fireEvent.click(screen.getByTestId('delete-a'))
    expect(onDelete).toHaveBeenCalledTimes(1)
    expect(onDelete).toHaveBeenCalledWith('a')
    expect(screen.getByTestId('delete-a').hasAttribute('data-armed')).toBe(false)
  })

  it('counts the second press only on the same control', () => {
    const onDelete = vi.fn()
    render(<Rows twice onDelete={onDelete} />)
    fireEvent.click(screen.getByTestId('delete-a'))
    fireEvent.click(screen.getByTestId('delete-b'))
    expect(onDelete).not.toHaveBeenCalled()
    // The first is let go of: only the last one pressed is waiting.
    expect(screen.getByTestId('delete-a').hasAttribute('data-armed')).toBe(false)
    expect(screen.getByTestId('delete-b').hasAttribute('data-armed')).toBe(true)
    fireEvent.click(screen.getByTestId('delete-b'))
    expect(onDelete).toHaveBeenCalledWith('b')
  })

  it('forgets a first press that is not followed up', () => {
    vi.useFakeTimers()
    const onDelete = vi.fn()
    render(<Rows twice onDelete={onDelete} />)
    fireEvent.click(screen.getByTestId('delete-a'))
    act(() => {
      vi.advanceTimersByTime(ARMED_MS)
    })
    expect(screen.getByTestId('delete-a').hasAttribute('data-armed')).toBe(false)
    fireEvent.click(screen.getByTestId('delete-a'))
    expect(onDelete).not.toHaveBeenCalled()
    expect(screen.getByTestId('delete-a').hasAttribute('data-armed')).toBe(true)
  })
})
