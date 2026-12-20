// @vitest-environment jsdom
//
// The info view in the bottom left corner: it names whatever the pointer is
// over inside the shell and says what it does, says what it is itself while
// the pointer is over nothing, and has a cell that hides it.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { infoProps } from '@kieranklaassen/live-mix/react'
import { useRef } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import InfoPane, { INFO_ABOUT, INFO_GROWS, INFO_NEAR_ATTR, underInfo } from '@/pages/live/info-pane'
import { keyLine } from '@/pages/live/info-keys'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

function Shell({ onHide = () => {} }: { onHide?: () => void }) {
  const shell = useRef<HTMLElement>(null)
  return (
    <main ref={shell}>
      <button type="button" data-testid="loop" {...infoProps('Loop', `Plays the field again when it ends.\n${keyLine('transport.home')}`)}>
        Loop
      </button>
      <button type="button" data-testid="bare" title="Old tooltip">
        Bare
      </button>
      <p data-testid="plain">Nothing is said about this line.</p>
      <InfoPane root={shell} onHide={onHide} />
    </main>
  )
}

const title = () => screen.getByTestId('info-view-title').textContent
const paragraphs = () => [...screen.getByTestId('info-view-text').querySelectorAll('p')].map((p) => p.textContent)

describe('the info pane', () => {
  it('says what it is while the pointer is over nothing with an entry', () => {
    render(<Shell />)
    expect(title()).toBe(INFO_ABOUT.title)
    expect(paragraphs()).toEqual(INFO_ABOUT.text.split('\n'))
    fireEvent.pointerOver(screen.getByTestId('plain'))
    expect(title()).toBe('Info')
  })

  it('names the control under the pointer and says what it does, the key on a line of its own', () => {
    render(<Shell />)
    fireEvent.pointerOver(screen.getByTestId('loop'))
    expect(title()).toBe('Loop')
    expect(paragraphs()).toEqual(['Plays the field again when it ends.', 'Key: Home.'])
  })

  it('falls back on a control’s tooltip where no entry was written', () => {
    render(<Shell />)
    fireEvent.pointerOver(screen.getByTestId('bare'))
    expect(title()).toBe('Bare')
    expect(paragraphs()).toEqual(['Old tooltip'])
  })

  it('follows the keyboard focus as it follows the pointer', () => {
    render(<Shell />)
    fireEvent.focusIn(screen.getByTestId('loop'))
    expect(title()).toBe('Loop')
  })

  it('describes itself and its own hide cell, which asks the page to hide it', () => {
    const onHide = vi.fn()
    render(<Shell onHide={onHide} />)
    const hide = screen.getByTestId('info-hide')
    fireEvent.pointerOver(hide)
    expect(title()).toBe('Hide info')
    fireEvent.click(hide)
    expect(onHide).toHaveBeenCalledTimes(1)
    expect(undescribedControls(screen.getByTestId('info-pane'))).toEqual([])
  })
})

describe('a text longer than the corner', () => {
  /** jsdom lays nothing out: where each thing stands is given. The pane is the corner of a window 1000 high. */
  const at = (element: HTMLElement, left: number, top: number, right: number, bottom: number) => {
    element.getBoundingClientRect = () => ({ left, top, right, bottom, x: left, y: top, width: right - left, height: bottom - top, toJSON: () => ({}) })
  }
  const PANE = { left: 0, top: 760, right: 280, bottom: 960 }

  it('may run up over what stands above the pane, and says when that is what is described', () => {
    // A row of the browser's foot, a row of its list, and a control of the field beside it.
    expect(underInfo({ left: 12, top: 720, right: 268, bottom: 744 }, PANE)).toBe(true)
    expect(underInfo({ left: 0, top: 500, right: 280, bottom: 524 }, PANE)).toBe(false)
    expect(underInfo({ left: 280, top: 720, right: 900, bottom: 744 }, PANE)).toBe(false)
    // A control that only reaches down to it counts, and one in the pane itself does not.
    expect(underInfo({ left: 0, top: 400, right: 280, bottom: PANE.top - INFO_GROWS + 1 }, PANE)).toBe(true)
    expect(underInfo({ left: 0, top: PANE.top, right: 280, bottom: PANE.bottom }, PANE)).toBe(false)
  })

  it('keeps to its own rows over a control it would cover, and not over the next', () => {
    render(<Shell />)
    const pane = screen.getByTestId('info-pane')
    at(pane, 0, 760, 280, 960)
    at(screen.getByTestId('loop'), 12, 720, 268, 744)
    at(screen.getByTestId('plain'), 300, 100, 900, 124)
    fireEvent.pointerOver(screen.getByTestId('loop'))
    expect(pane.hasAttribute(INFO_NEAR_ATTR)).toBe(true)
    fireEvent.pointerOver(screen.getByTestId('plain'))
    expect(pane.hasAttribute(INFO_NEAR_ATTR)).toBe(false)
    // The keyboard's place is described as the pointer's is.
    fireEvent.focusIn(screen.getByTestId('loop'))
    expect(pane.hasAttribute(INFO_NEAR_ATTR)).toBe(true)
  })

  it('has the stylesheet let it grow as far as the page reckons with, and no further', () => {
    const look = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/browser.css'), 'utf8')
    expect(look).toContain(`max-block-size: calc(100% + ${INFO_GROWS}px);`)
    expect(look).toMatch(new RegExp(`\\.al-info-pane\\[${INFO_NEAR_ATTR}\\] > \\.lm-info \\{\\s*max-block-size: 100%;`))
  })
})

describe('undescribedControls', () => {
  it('lists the controls with no entry of their own; a tooltip does not count', () => {
    const { container } = render(<Shell />)
    expect(undescribedControls(container)).toEqual(['[data-testid="bare"]'])
  })

  it('takes a control that sits alone in a described element, and not one that shares it', () => {
    const { container } = render(
      <div>
        <label {...infoProps('Level', 'How loud it is.')}>
          Level <input type="range" data-testid="alone" />
        </label>
        <div {...infoProps('Pair', 'Two buttons.')}>
          <button type="button" data-testid="one">One</button>
          <button type="button" data-testid="two">Two</button>
        </div>
        <button type="button" data-testid="empty" {...infoProps('Empty', ' ')}>
          Empty
        </button>
      </div>,
    )
    expect(undescribedControls(container)).toEqual(['[data-testid="one"]', '[data-testid="two"]', '[data-testid="empty"]'])
  })
})
