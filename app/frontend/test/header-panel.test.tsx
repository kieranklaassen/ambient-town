// @vitest-environment jsdom
//
// A cell of a bar and the panel it opens: under the top bar, and over the
// status bar at the foot, which has no room under it.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import HeaderPanel from '@/pages/live/header-panel'

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

/** A window 1280 by 800, with the bar's one row at `top`. */
function windowWithBarAt(top: number) {
  vi.spyOn(document.documentElement, 'clientWidth', 'get').mockReturnValue(1280)
  vi.spyOn(document.documentElement, 'clientHeight', 'get').mockReturnValue(800)
  vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
    const cell = this.tagName === 'BUTTON'
    return new DOMRect(cell ? 1040 : 0, top, cell ? 40 : 1280, 20)
  })
}

/** `more`: the bar has a More, which the cell may be behind. */
function Bar({ panels, more = false }: { panels?: 'up'; more?: boolean }) {
  const [open, setOpen] = useState(false)
  return (
    <main data-lm-theme="graphite" data-testid="shell">
      <div data-panels={panels}>
        <div className="al-bar">
          <HeaderPanel open={open} onOpenChange={setOpen} label="Cell" name="Panel" width={300} align="right" testId="cell">
            <button type="button">In the panel</button>
            <input aria-label="A field of words" data-testid="words" />
          </HeaderPanel>
          {more && <span data-more="" />}
        </div>
      </div>
    </main>
  )
}

describe('HeaderPanel', () => {
  it('hangs its panel under a cell of the top bar, right edges together', () => {
    windowWithBarAt(0)
    render(<Bar />)
    fireEvent.click(screen.getByTestId('cell'))
    const panel = screen.getByTestId('cell-panel')
    // In the shell, not in the bar, which clips what hangs out of it.
    expect(panel.parentElement).toBe(screen.getByTestId('shell'))
    // It hangs 4 px off the bar, and keeps 8 px between itself and the foot of the window.
    expect(panel.style.top).toBe('24px')
    expect(panel.style.bottom).toBe('')
    expect(panel.style.left).toBe('780px')
    expect(panel.style.maxHeight).toBe('calc(100dvh - 32px)')
  })

  it('hangs its panel from the bar’s More while its cell is behind it and has no place of its own', () => {
    windowWithBarAt(0)
    const laidOut = vi.spyOn(HTMLElement.prototype, 'getClientRects')
    const boxes = (of: HTMLElement) => (of.dataset.testid === 'cell' ? [] : [new DOMRect(1240, 0, 32, 20)]) as unknown as DOMRectList
    laidOut.mockImplementation(function (this: HTMLElement) {
      return boxes(this)
    })
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      if (this.dataset.testid === 'cell') return new DOMRect(0, 0, 0, 0)
      return this.hasAttribute('data-more') ? new DOMRect(1240, 0, 32, 20) : new DOMRect(0, 0, 1280, 20)
    })
    render(<Bar more />)
    // Opened from the keyboard or by the agent: the cell itself is not to be pressed.
    fireEvent.click(screen.getByTestId('cell'))
    const panel = screen.getByTestId('cell-panel')
    expect(panel.style.top).toBe('24px')
    expect(panel.style.left).toBe('972px')
  })

  it('gives its first control the keyboard without scrolling to it, so it opens at its top', () => {
    windowWithBarAt(0)
    const focus = vi.spyOn(HTMLElement.prototype, 'focus')
    render(<Bar />)
    fireEvent.click(screen.getByTestId('cell'))
    expect(document.activeElement?.textContent).toBe('In the panel')
    expect(focus.mock.lastCall).toEqual([{ preventScroll: true }])
  })

  it('opens upward from a cell of the status bar at the foot', () => {
    windowWithBarAt(780)
    render(<Bar panels="up" />)
    fireEvent.click(screen.getByTestId('cell'))
    const panel = screen.getByTestId('cell-panel')
    // Its foot is 4 px over the bar's top, and it is no taller than the screen over the bar.
    expect(panel.style.bottom).toBe('24px')
    expect(panel.style.top).toBe('')
    expect(panel.style.left).toBe('780px')
    expect(panel.style.maxHeight).toBe('calc(100dvh - 32px)')
  })

  it('stays open on an Escape that only calls off a word being composed in one of its fields', () => {
    windowWithBarAt(0)
    render(<Bar />)
    fireEvent.click(screen.getByTestId('cell'))
    const words = screen.getByTestId('words')
    words.focus()
    // What a browser sends while an input method is putting a word together.
    fireEvent.keyDown(words, { key: 'Escape', isComposing: true })
    expect(screen.queryByTestId('cell-panel')).not.toBeNull()
    fireEvent.keyDown(words, { key: 'Escape' })
    expect(screen.queryByTestId('cell-panel')).toBeNull()
  })

  it('shuts on Escape when the focus has gone to the body: a button of the panel that is held while it works loses it', () => {
    windowWithBarAt(0)
    render(<Bar />)
    const cell = screen.getByTestId('cell')
    fireEvent.click(cell)
    const inside = screen.getByText('In the panel') as HTMLButtonElement
    expect(document.activeElement).toBe(inside)
    // What a browser does when the button in focus is disabled.
    inside.blur()
    expect(document.activeElement).toBe(document.body)
    fireEvent.keyDown(document.body, { key: 'Escape', isComposing: true })
    expect(screen.queryByTestId('cell-panel')).not.toBeNull()
    expect(fireEvent.keyDown(document.body, { key: 'Escape' })).toBe(false)
    expect(screen.queryByTestId('cell-panel')).toBeNull()
    expect(document.activeElement).toBe(cell)
    // Shut, it takes no Escape from the page.
    expect(fireEvent.keyDown(document.body, { key: 'Escape' })).toBe(true)
  })

  it('leaves an Escape pressed with the focus on something outside it to that thing', () => {
    windowWithBarAt(0)
    render(
      <>
        <Bar />
        <input data-testid="elsewhere" />
      </>,
    )
    fireEvent.click(screen.getByTestId('cell'))
    const elsewhere = screen.getByTestId('elsewhere')
    elsewhere.focus()
    expect(fireEvent.keyDown(elsewhere, { key: 'Escape' })).toBe(true)
    expect(screen.queryByTestId('cell-panel')).not.toBeNull()
  })

  it('lets Return held down press no button in it: it is still the press that opened the panel, or that brought the next thing into it', () => {
    windowWithBarAt(0)
    render(<Bar />)
    fireEvent.click(screen.getByTestId('cell'))
    // The focus is on the panel's first button as it opens: where the answer to a question stands.
    const inside = screen.getByText('In the panel')
    expect(document.activeElement).toBe(inside)
    // Kept from the browser, which presses a button once for each of them.
    expect(fireEvent.keyDown(inside, { key: 'Enter', repeat: true })).toBe(false)
    // Let go and pressed, Return is the button's own press.
    expect(fireEvent.keyDown(inside, { key: 'Enter' })).toBe(true)
    // A field of words keeps its Return, held or not.
    expect(fireEvent.keyDown(screen.getByTestId('words'), { key: 'Enter', repeat: true })).toBe(true)
  })

  it('lets Return held down not press the cell either: held on a line that shuts the panel, it is the cell the keys come back to', () => {
    windowWithBarAt(0)
    render(<Bar />)
    const cell = screen.getByTestId('cell')
    fireEvent.click(cell)
    // A line of the panel did its work and shut it: the focus is back on the cell, and the key is still down.
    fireEvent.keyDown(screen.getByText('In the panel'), { key: 'Escape' })
    expect(screen.queryByTestId('cell-panel')).toBeNull()
    expect(document.activeElement).toBe(cell)
    // Kept from the browser, which would press the cell and have the panel open again.
    expect(fireEvent.keyDown(cell, { key: 'Enter', repeat: true })).toBe(false)
    // Let go and pressed, Return opens it; Space held is the browser's, which presses once as it comes up.
    expect(fireEvent.keyDown(cell, { key: 'Enter' })).toBe(true)
    expect(fireEvent.keyDown(cell, { key: ' ', repeat: true })).toBe(true)
  })
})
