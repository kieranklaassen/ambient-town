// @vitest-environment jsdom

import { infoProps } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useRef } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { MoreCell, ranksAway, shownAt, useBarFold, type FoldableRow } from '@/pro/bar-row'

import { MAP_SKIP } from '@/pages/live/map-targets'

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

  it('is the same from wherever the row stands, and takes out no cell that stays to find it', () => {
    const cells = { 1: 20, 2: 30, 4: 60, 5: 100, 7: 40, 9: 80 }
    const ranks = Object.keys(cells).map(Number)
    for (let has = 420; has <= 760; has += 5) {
      const row = rowOf(cells, 400, has)
      const away = ranksAway(row)
      expect(row.needs(away) <= has || away.length === ranks.length, String(has)).toBe(true)
      for (const last of [0, ...ranks]) {
        const asked = vi.fn(row.needs)
        expect(ranksAway({ ...row, needs: asked }, last), `${has} from ${last}`).toEqual(away)
        const stays = ranks.filter((rank) => rank > last && !away.includes(rank))
        expect(asked.mock.calls.flatMap(([out]) => out.filter((rank) => stays.includes(rank))), `${has} from ${last}`).toEqual([])
      }
    }
  })

  it('is as few as counting up gives where one rank asks for more room as it goes', () => {
    const cells = { 2: 30, 4: 60, 6: 50, 7: 40, 8: 90, 9: 80 }
    const ranks = Object.keys(cells).map(Number)
    for (let has = 420; has <= 760; has += 2) {
      const row = rowOf(cells, 400, has)
      // The seventh is 40 wide, and a short name is drawn 54 wider once it is gone.
      const needs = (away: readonly number[]) => row.needs(away) + (away.includes(7) ? 54 : 0)
      const fewest = ranks.map((_, count) => ranks.slice(0, count)).find((away) => needs(away) <= has) ?? ranks
      for (const last of [0, ...ranks]) expect(ranksAway({ ...row, needs }, last), `${has} from ${last}`).toEqual(fewest)
    }
  })
})

describe('what a row shows by its width alone', () => {
  const from = { answers: 400, names: 900, keys: 1500 }

  it('is each part from the width it is given room at', () => {
    expect(shownAt(399, from)).toBe('')
    expect(shownAt(400, from)).toBe('answers')
    expect(shownAt(1499, from)).toBe('answers names')
    expect(shownAt(1500, from)).toBe('answers names keys')
  })
})

/** `panel`: Pick has a panel, and it is open. */
function Bar({ on = true, onPick = () => {}, panel = false, words = 'Seed', onField, onPlay }: BarProps) {
  const row = useRef<HTMLDivElement>(null)
  const fold = useBarFold(row, on)
  return (
    <>
      <div ref={row} className="al-fold" data-testid="row">
        <span data-rank="2">{words}</span>
        <button type="button" data-rank="1" onClick={onPick} data-testid="pick" aria-haspopup={panel ? 'dialog' : undefined} aria-expanded={panel || undefined}>
          Pick
        </button>
        <input data-rank="1" aria-label="Fade" data-testid="typed" {...infoProps('Fade', 'How long it takes to come in.')} />
        <MoreCell fold={fold} of="tools" testId="more" />
      </div>
      {panel && (
        <div role="dialog" aria-label="Pick">
          <span data-testid="in-panel" />
        </div>
      )}
      <div data-testid="field" data-painted-on="" onPointerDown={onField} onClick={onField} onContextMenu={onField} />
      <button type="button" data-testid="play" onPointerDown={onPlay} onClick={onPlay}>
        Play
      </button>
    </>
  )
}

interface BarProps {
  on?: boolean
  onPick?: () => void
  panel?: boolean
  words?: string
  /** A press on what is painted on, and one on another control of the page. */
  onField?: () => void
  onPlay?: () => void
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
    const { rerender } = render(<Bar on={false} />)
    expect(screen.getByTestId('row').dataset.away).toBeUndefined()
    // Nor is it asked how wide it is each time the page renders.
    const asked = vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get')
    const once = asked.mock.calls.length
    rerender(<Bar on={false} words="Seed of the piece" />)
    expect(asked.mock.calls.length).toBe(once)
    rerender(<Bar />)
    expect(screen.getByTestId('row').dataset.away).toBe('1')
    rerender(<Bar on={false} />)
    expect(screen.getByTestId('row').dataset.away).toBeUndefined()
  })

  it('is laid out again when what it holds changes, and not for every render', () => {
    laidOut(150)
    const asked = vi.spyOn(HTMLElement.prototype, 'scrollWidth', 'get')
    const { rerender } = render(<Bar words="Seed 1" />)
    const once = asked.mock.calls.length
    expect(once).toBeGreaterThan(0)
    rerender(<Bar words="Seed 1" />)
    rerender(<Bar words="Seed 2" />)
    expect(asked.mock.calls.length).toBe(once)
    rerender(<Bar words="Seed of the piece" />)
    expect(asked.mock.calls.length).toBeGreaterThan(once)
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

  it('leaves Escape to a figure being typed in it, and is shut by the next', () => {
    laidOut(150)
    render(<Bar />)
    const more = screen.getByTestId('more')
    const typed = screen.getByTestId('typed')
    fireEvent.click(more)
    typed.focus()
    // It comes to the field as it was pressed: what was typed is put back there.
    expect(fireEvent.keyDown(typed, { key: 'Escape' })).toBe(true)
    expect(more.getAttribute('aria-expanded')).toBe('true')
    typed.blur()
    fireEvent.keyDown(document.body, { key: 'Escape' })
    expect(more.getAttribute('aria-expanded')).toBe('false')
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

  it('is shut by a press on the field that does nothing else there', () => {
    laidOut(150)
    const onField = vi.fn()
    render(<Bar onField={onField} />)
    const field = screen.getByTestId('field')
    fireEvent.click(screen.getByTestId('more'))
    // Neither the press nor the click after it is heard: a tool in hand lays no stroke.
    fireEvent.pointerDown(field)
    fireEvent.click(field, { detail: 1 })
    expect(screen.getByTestId('more').getAttribute('aria-expanded')).toBe('false')
    expect(onField).not.toHaveBeenCalled()
    fireEvent.pointerDown(field)
    fireEvent.click(field, { detail: 1 })
    expect(onField).toHaveBeenCalledTimes(2)
  })

  it('is shut by a right press on the field that asks for no menu there', () => {
    laidOut(150)
    const onField = vi.fn()
    render(<Bar onField={onField} />)
    const field = screen.getByTestId('field')
    fireEvent.click(screen.getByTestId('more'))
    fireEvent.pointerDown(field, { button: 2 })
    // The browser's own menu is not asked for either.
    expect(fireEvent.contextMenu(field)).toBe(false)
    expect(screen.getByTestId('more').getAttribute('aria-expanded')).toBe('false')
    expect(onField).not.toHaveBeenCalled()
    fireEvent.pointerDown(field, { button: 2 })
    fireEvent.contextMenu(field)
    expect(onField).toHaveBeenCalledTimes(2)
  })

  it('takes no click but that of the press that shut it', () => {
    laidOut(150)
    const onPlay = vi.fn()
    render(<Bar onPlay={onPlay} />)
    fireEvent.click(screen.getByTestId('more'))
    // The press ends as a drag, with no click of its own; Play is then pressed by a key, which is no pointer's click.
    fireEvent.pointerDown(screen.getByTestId('field'))
    fireEvent.click(screen.getByTestId('play'), { detail: 0 })
    expect(onPlay).toHaveBeenCalledOnce()
  })

  it('is shut by a press on another control that does what it says as well', () => {
    laidOut(150)
    const onPlay = vi.fn()
    render(<Bar onPlay={onPlay} />)
    fireEvent.click(screen.getByTestId('more'))
    fireEvent.pointerDown(screen.getByTestId('play'))
    fireEvent.click(screen.getByTestId('play'))
    expect(screen.getByTestId('more').getAttribute('aria-expanded')).toBe('false')
    expect(onPlay).toHaveBeenCalledTimes(2)
  })

  it('has a ground under what More let down for as long as it is open', () => {
    laidOut(150)
    render(<Bar />)
    const ground = () => screen.getByTestId('row').querySelector('[data-more-sheet]')
    expect(ground()).toBeNull()
    fireEvent.click(screen.getByTestId('more'))
    expect(ground()?.getAttribute('aria-hidden')).toBe('true')
    fireEvent.click(screen.getByTestId('more'))
    expect(ground()).toBeNull()
  })

  it('lets the panel of one of its cells be worked and shut first', () => {
    laidOut(150)
    render(<Bar panel />)
    const more = screen.getByTestId('more')
    fireEvent.click(more)
    // In the panel, which hangs beside the row and not in it.
    fireEvent.pointerDown(screen.getByTestId('in-panel'))
    expect(more.getAttribute('aria-expanded')).toBe('true')
    // Escape is the panel's: the row lets it through and stays.
    expect(fireEvent.keyDown(screen.getByTestId('in-panel'), { key: 'Escape' })).toBe(true)
    expect(more.getAttribute('aria-expanded')).toBe('true')
    // Anywhere else is still outside, panel or no panel.
    act(() => void fireEvent.pointerDown(screen.getByTestId('field')))
    expect(more.getAttribute('aria-expanded')).toBe('false')
  })

  it('leaves Escape to a panel in front of it that no cell of it opened, and is shut by the next', () => {
    laidOut(150)
    const panels = (['dialog', 'menu', 'listbox'] as const).map((role) => (
      <div key={role} role={role} aria-label={role} data-testid={role} />
    ))
    for (const panel of panels) {
      // Opened by its key, or from a cell that says nothing of it: the keyboard is still on the row.
      const { rerender, unmount } = render(<Bar />)
      const more = screen.getByTestId('more')
      fireEvent.click(more)
      more.focus()
      rerender(<><Bar />{panel}</>)
      expect(screen.getByTestId('more'), 'the same row').toBe(more)
      expect(fireEvent.keyDown(more, { key: 'Escape' })).toBe(true)
      expect(more.getAttribute('aria-expanded')).toBe('true')
      rerender(<><Bar /></>)
      expect(fireEvent.keyDown(more, { key: 'Escape' })).toBe(false)
      expect(more.getAttribute('aria-expanded')).toBe('false')
      unmount()
    }
  })

  it('takes Escape beside the agent’s window, which stands open and is not shut by it', () => {
    laidOut(150)
    render(
      <>
        <Bar />
        <section role="dialog" aria-label="Agent" className="al-agent" />
        {/* Kept on the page while it is shut. */}
        <div role="dialog" aria-label="Shut" ref={(panel) => void (panel && Object.assign(panel, { checkVisibility: () => false }))} />
      </>,
    )
    const more = screen.getByTestId('more')
    fireEvent.click(more)
    expect(fireEvent.keyDown(document.body, { key: 'Escape' })).toBe(false)
    expect(more.getAttribute('aria-expanded')).toBe('false')
  })

  describe('when More goes out of sight while it is open', () => {
    let resized = () => {}
    /** The row has another width. More is drawn as `look/base.css` draws it: with something away. */
    function widens(to: number) {
      vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(to)
      act(() => resized())
    }
    function opened(sheet = '') {
      vi.stubGlobal(
        'ResizeObserver',
        class {
          constructor(told: () => void) {
            resized = told
          }
          observe() {}
          disconnect() {}
        },
      )
      laidOut(150)
      const onField = vi.fn()
      const { rerender } = render(
        <>
          <style>{`.al-fold > .al-more { display: none } .al-fold[data-away] > .al-more { display: inline-flex } ${sheet}`}</style>
          <Bar onField={onField} />
        </>,
      )
      fireEvent.click(screen.getByTestId('more'))
      expect(screen.getByTestId('row').hasAttribute('data-open')).toBe(true)
      return { onField, rerender }
    }
    /** It is shut, and neither the next press on the field nor the next Escape is for it. */
    function isShut(onField: ReturnType<typeof vi.fn>) {
      expect(screen.getByTestId('more').getAttribute('aria-expanded')).toBe('false')
      expect(screen.getByTestId('row').hasAttribute('data-open')).toBe(false)
      expect(screen.getByTestId('row').querySelector('[data-more-sheet]')).toBeNull()
      expect(fireEvent.keyDown(document.body, { key: 'Escape' })).toBe(true)
      fireEvent.pointerDown(screen.getByTestId('field'))
      expect(onField).toHaveBeenCalledOnce()
    }
    afterEach(() => void vi.unstubAllGlobals())

    it('is shut with it in a window wide enough for every cell', () => {
      const { onField } = opened()
      widens(500)
      expect(screen.getByTestId('row').dataset.away).toBeUndefined()
      isShut(onField)
      // It does not come back open by itself.
      widens(150)
      expect(screen.getByTestId('row').dataset.away).toBe('1')
      expect(screen.getByTestId('more').getAttribute('aria-expanded')).toBe('false')
    })

    it('is shut with it when the whole bar is put away, as in focus mode', () => {
      const { onField } = opened()
      widens(0)
      isShut(onField)
    })

    it('is shut with it where what is away is let go of and not put behind it', () => {
      // Of the tools the first rank is only words: More does not stand for them (`look/tools.css`).
      const { onField } = opened(`.al-fold[data-away='1'] > .al-more { display: none }`)
      widens(140)
      expect(screen.getByTestId('row').dataset.away).toBe('1')
      isShut(onField)
    })

    it('stays open while more or fewer cells are behind it', () => {
      opened()
      widens(40)
      expect(screen.getByTestId('row').dataset.away).toBe('1 2')
      expect(screen.getByTestId('row').hasAttribute('data-open')).toBe(true)
      expect(screen.getByTestId('more').getAttribute('aria-expanded')).toBe('true')
    })

    it('is shut with it where the bar goes over to a menu of its own', () => {
      laidOut(150)
      const { rerender } = render(<Bar />)
      fireEvent.click(screen.getByTestId('more'))
      rerender(<Bar on={false} />)
      rerender(<Bar />)
      expect(screen.getByTestId('more').getAttribute('aria-expanded')).toBe('false')
      expect(screen.getByTestId('row').hasAttribute('data-open')).toBe(false)
    })
  })

  it('has More at hand while controls are being given keys and knobs', () => {
    laidOut(150)
    render(<Bar />)
    expect(screen.getByTestId('more').hasAttribute(MAP_SKIP)).toBe(true)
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
