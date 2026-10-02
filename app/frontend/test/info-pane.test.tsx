// @vitest-environment jsdom
//
// The info view in the bottom left corner: it names whatever the pointer is
// over inside the shell and says what it does, says what it is itself while
// the pointer is over nothing, and has a cell that hides it.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { infoProps } from '@kieranklaassen/live-mix/react'
import { useRef } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import InfoPane, { INFO_ABOUT } from '@/pages/live/info-pane'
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
