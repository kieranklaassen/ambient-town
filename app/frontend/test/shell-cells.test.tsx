// @vitest-environment jsdom
//
// The cells that put a pane away and bring it back: the top bar's menu on a
// small screen, the browser's switch, and the bottom bar's fold.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { shortcutLabel } from '@/pages/live/keymap'
import { BarFoldCell, BrowserCell, MenuCell } from '@/pages/live/shell-cells'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const infoOf = (testId: string) => resolveInfo(screen.getByTestId(testId), document.body)

describe('MenuCell', () => {
  it('opens the rest of the top bar and closes it again', () => {
    const onOpenChange = vi.fn()
    const { rerender, container } = render(<MenuCell open={false} onOpenChange={onOpenChange} />)
    const cell = screen.getByTestId('menu-toggle')
    expect(cell.getAttribute('aria-label')).toBe('Menu')
    expect(cell.getAttribute('aria-expanded')).toBe('false')
    expect(cell.getAttribute('aria-controls')).toBe('top-bar-cells')
    // It leads the one row, before everything else in the bar.
    expect(cell.getAttribute('data-lead')).toBe('first')
    expect(infoOf('menu-toggle')?.text).toContain('Opens the rest of the top bar')
    fireEvent.click(cell)
    expect(onOpenChange).toHaveBeenLastCalledWith(true)

    rerender(<MenuCell open onOpenChange={onOpenChange} />)
    expect(cell.getAttribute('aria-expanded')).toBe('true')
    expect(cell.className).toContain('al-cell--on')
    expect(infoOf('menu-toggle')?.text).toContain('Closes the menu')
    fireEvent.click(cell)
    expect(onOpenChange).toHaveBeenLastCalledWith(false)
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('BrowserCell', () => {
  it('puts the pane away and shows it again, and says its key', () => {
    const onShownChange = vi.fn()
    const { rerender, container } = render(<BrowserCell place="pane" narrow={false} onShownChange={onShownChange} />)
    const cell = screen.getByTestId('browser-toggle')
    expect(cell.getAttribute('aria-pressed')).toBe('true')
    expect(cell.getAttribute('data-browser')).toBe('pane')
    expect(cell.title).toContain(shortcutLabel('view.browser'))
    expect(infoOf('browser-toggle')?.text).toContain('gives its columns to the field')
    fireEvent.click(cell)
    expect(onShownChange).toHaveBeenLastCalledWith(false)

    rerender(<BrowserCell place="hidden" narrow={false} onShownChange={onShownChange} />)
    expect(cell.getAttribute('aria-pressed')).toBe('false')
    expect(cell.className).not.toContain('al-cell--on')
    expect(infoOf('browser-toggle')?.text).toContain('at the left of the field')
    fireEvent.click(cell)
    expect(onShownChange).toHaveBeenLastCalledWith(true)
    expect(undescribedControls(container)).toEqual([])
  })

  it('speaks of a drawer over the field in a narrow shell', () => {
    const { rerender } = render(<BrowserCell place="hidden" narrow onShownChange={() => {}} />)
    expect(infoOf('browser-toggle')?.text).toContain('Opens the browser over the field')
    rerender(<BrowserCell place="drawer" narrow onShownChange={() => {}} />)
    expect(screen.getByTestId('browser-toggle').getAttribute('data-browser')).toBe('drawer')
    expect(infoOf('browser-toggle')?.text).toContain('lies over the field')
  })
})

describe('BarFoldCell', () => {
  it('folds the bottom bar and opens it, and says its key', () => {
    const onOpenChange = vi.fn()
    const { rerender, container } = render(<BarFoldCell open onOpenChange={onOpenChange} />)
    const cell = screen.getByTestId('bar-fold')
    expect(cell.getAttribute('aria-label')).toBe('Fold the bottom bar')
    expect(cell.getAttribute('aria-expanded')).toBe('true')
    expect(cell.title).toContain(shortcutLabel('view.detail'))
    expect(infoOf('bar-fold')?.title).toBe('Fold the bottom bar')
    fireEvent.click(cell)
    expect(onOpenChange).toHaveBeenLastCalledWith(false)

    rerender(<BarFoldCell open={false} onOpenChange={onOpenChange} />)
    expect(cell.getAttribute('aria-label')).toBe('Open the bottom bar')
    expect(cell.getAttribute('aria-expanded')).toBe('false')
    expect(infoOf('bar-fold')?.text).toContain('at the height it had')
    fireEvent.click(cell)
    expect(onOpenChange).toHaveBeenLastCalledWith(true)
    expect(undescribedControls(container)).toEqual([])
  })

  it('puts the mixer away whole in focus mode, and names the mixer\'s key', () => {
    const onOpenChange = vi.fn()
    const { container } = render(<BarFoldCell open away onOpenChange={onOpenChange} />)
    const cell = screen.getByTestId('bar-fold')
    expect(cell.getAttribute('aria-label')).toBe('Put the mixer away')
    // No row is left behind there, so the key that brings it back is the mixer's, not the fold's.
    expect(cell.title).toBe(`Put the mixer away (${shortcutLabel('view.mixer')})`)
    expect(infoOf('bar-fold')?.title).toBe('Put the mixer away')
    expect(infoOf('bar-fold')?.text).toContain('focus mode is as it was')
    expect(infoOf('bar-fold')?.text).toContain(`Key: ${shortcutLabel('view.mixer')}.`)
    fireEvent.click(cell)
    expect(onOpenChange).toHaveBeenLastCalledWith(false)
    expect(undescribedControls(container)).toEqual([])
  })
})
