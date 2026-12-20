// @vitest-environment jsdom

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useRef } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { MoreCell, ranksAway, useBarFold, type FoldableRow } from '@/pro/bar-row'

import { undescribedControls } from './info-coverage'

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

/** A row of cells of these widths by rank, beside `fixed` px that never go, with More taking 32 while one is away. */
function rowOf(widths: Record<number, number>, fixed: number, has: number): FoldableRow {
  const ranks = Object.keys(widths).map(Number)
  return {
    ranks: () => ranks,
    has: () => has,
    needs: (away) => fixed + (away.length > 0 ? 32 : 0) + ranks.filter((rank) => !away.includes(rank)).reduce((sum, rank) => sum + widths[rank], 0),
  }
}

describe('what goes behind More', () => {
  const widths = { 1: 100, 2: 50, 3: 200 }

  it('is nothing where everything has room', () => {
    expect(ranksAway(rowOf(widths, 400, 750))).toEqual([])
  })

  it('goes by rank, and only as far as it must', () => {
    expect(ranksAway(rowOf(widths, 400, 749))).toEqual([1])
    expect(ranksAway(rowOf(widths, 400, 640))).toEqual([1, 2])
  })

  it('is every rank and never more where even that is too wide', () => {
    expect(ranksAway(rowOf(widths, 400, 300))).toEqual([1, 2, 3])
  })

  it('is nothing before the row is laid out', () => {
    expect(ranksAway(rowOf(widths, 400, 0))).toEqual([])
  })
})

function Bar({ on = true, onPick = () => {} }: { on?: boolean; onPick?: () => void }) {
  const row = useRef<HTMLDivElement>(null)
  const fold = useBarFold(row, on)
  return (
    <>
      <div ref={row} className="al-fold" data-testid="row">
        <span data-rank="2">Seed</span>
        <button type="button" data-rank="1" onClick={onPick} data-testid="pick">
          Pick
        </button>
        <MoreCell fold={fold} of="tools" testId="more" />
      </div>
      <p data-testid="field" />
    </>
  )
}

/** jsdom lays nothing out: the row says it is `has` px wide, and that each cell it shows takes 100. */
function laidOut(has: number) {
  vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(has)
  vi.spyOn(HTMLElement.prototype, 'scrollWidth', 'get').mockImplementation(function (this: HTMLElement) {
    const away = (this.dataset.away ?? '').split(' ').filter(Boolean)
    return 100 * (2 - away.length) + (away.length > 0 ? 32 : 0)
  })
}

describe('a bar of one row', () => {
  it('writes on itself which ranks are away, before it is painted', () => {
    laidOut(150)
    render(<Bar />)
    expect(screen.getByTestId('row').dataset.away).toBe('1')
  })

  it('is let be where the bar has a menu of its own', () => {
    laidOut(150)
    render(<Bar on={false} />)
    expect(screen.getByTestId('row').dataset.away).toBeUndefined()
  })

  it('opens from More, and shuts by Escape with the keyboard back on More', () => {
    laidOut(150)
    render(<Bar />)
    const more = screen.getByTestId('more')
    fireEvent.click(more)
    expect(more.getAttribute('aria-expanded')).toBe('true')
    expect(screen.getByTestId('row').hasAttribute('data-open')).toBe(true)
    // What was away is still marked so: it stands in the second line.
    expect(screen.getByTestId('row').dataset.away).toBe('1')
    fireEvent.keyDown(document.body, { key: 'Escape' })
    expect(more.getAttribute('aria-expanded')).toBe('false')
    expect(document.activeElement).toBe(more)
  })

  it('stays open for a press inside it, and shuts for one outside', () => {
    laidOut(150)
    const picked = vi.fn()
    render(<Bar onPick={picked} />)
    fireEvent.click(screen.getByTestId('more'))
    fireEvent.pointerDown(screen.getByTestId('pick'))
    fireEvent.click(screen.getByTestId('pick'))
    expect(picked).toHaveBeenCalledOnce()
    expect(screen.getByTestId('more').getAttribute('aria-expanded')).toBe('true')
    act(() => void fireEvent.pointerDown(screen.getByTestId('field')))
    expect(screen.getByTestId('more').getAttribute('aria-expanded')).toBe('false')
  })

  it('has a sentence for More, open and shut', () => {
    laidOut(150)
    render(<Bar />)
    const more = screen.getByTestId('more')
    expect(undescribedControls(more.parentElement!)).toEqual(['[data-testid="pick"]'])
    fireEvent.click(more)
    expect(undescribedControls(more.parentElement!)).toEqual(['[data-testid="pick"]'])
  })
})
