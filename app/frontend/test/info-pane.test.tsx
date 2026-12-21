// @vitest-environment jsdom
//
// The info view in the bottom left corner: it names whatever the pointer is
// over inside the shell and says what it does, says what it is itself while
// the pointer is over nothing, and has a cell that hides it.

import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { infoProps } from '@kieranklaassen/live-mix/react'
import { useRef } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import InfoPane, { firstSentenceEnd, INFO_ABOUT, INFO_MORE_ATTR } from '@/pages/live/info-pane'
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
      <button type="button" data-testid="goes-on" {...infoProps('Loop', `Plays the field again.\n${keyLine('transport.home')}\nWith a stroke selected, the key loops that.`)}>
        Goes on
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

  it('shows that key as a key beside the name, and none for a control that has no key', async () => {
    render(<Shell />)
    const key = () => screen.getByTestId('info-key')
    fireEvent.pointerOver(screen.getByTestId('loop'))
    await waitFor(() => expect(key().textContent).toBe('Home'))
    expect(key().hidden).toBe(false)
    // The line it was read from is not shown twice; what a control does is never taken for its key.
    const lines = () => [...screen.getByTestId('info-view-text').querySelectorAll('p')]
    expect(lines().map((line) => line.hasAttribute('data-key'))).toEqual([false, true])
    // So does one whose text goes on after its key.
    fireEvent.pointerOver(screen.getByTestId('goes-on'))
    await waitFor(() => expect(lines().map((line) => line.hasAttribute('data-key'))).toEqual([false, true, false]))
    expect(key().textContent).toBe('Home')
    fireEvent.pointerOver(screen.getByTestId('bare'))
    await waitFor(() => expect(key().hidden).toBe(true))
    expect(key().textContent).toBe('')
    expect(lines().some((line) => line.hasAttribute('data-key'))).toBe(false)
  })

  it('knows where the first sentence of a text ends', () => {
    const first = (text: string) => text.slice(0, firstSentenceEnd(text))
    expect(first('Lists what you made. It is kept here.')).toBe('Lists what you made.')
    expect(first('Sets it from 0.5 to 2.0. Double-click puts it back.')).toBe('Sets it from 0.5 to 2.0.')
    expect(first('One sentence alone.')).toBe('One sentence alone.')
    expect(first('It stops (at once). “Loop” starts it.')).toBe('It stops (at once).')
    expect(first('Names, e.g. a pad, and a bell.')).toBe('Names, e.g. a pad, and a bell.')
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
  /** jsdom lays nothing out: how tall the text is and how much of it the corner shows is given. */
  const tall = (whole: number, shown: number) => {
    const text = screen.getByTestId('info-view-text')
    Object.defineProperty(text, 'scrollHeight', { configurable: true, value: whole })
    Object.defineProperty(text, 'clientHeight', { configurable: true, value: shown })
    return text
  }
  const goesOn = () => screen.getByTestId('info-pane').hasAttribute(INFO_MORE_ATTR)

  it('says that it goes on, and no longer at its end', async () => {
    render(<Shell />)
    const text = tall(204, 132)
    fireEvent.pointerOver(screen.getByTestId('loop'))
    await waitFor(() => expect(goesOn()).toBe(true))
    text.scrollTop = 72
    fireEvent.scroll(text)
    expect(goesOn()).toBe(false)
    // Another text is read from its top.
    fireEvent.pointerOver(screen.getByTestId('bare'))
    await waitFor(() => expect(goesOn()).toBe(true))
    expect(text.scrollTop).toBe(0)
  })

  it('says nothing of the kind of one that fits', async () => {
    render(<Shell />)
    // Its last line shows whole: what is out of sight is the room under it.
    tall(136, 132)
    fireEvent.pointerOver(screen.getByTestId('loop'))
    await waitFor(() => expect(title()).toBe('Loop'))
    expect(goesOn()).toBe(false)
  })

  it('stays while the pointer is over its words, to be read on and scrolled', () => {
    render(<Shell />)
    fireEvent.pointerOver(screen.getByTestId('loop'))
    fireEvent.pointerOver(screen.getByTestId('info-view-text').querySelector('p')!)
    expect(title()).toBe('Loop')
    fireEvent.pointerOver(screen.getByTestId('info-view-title'))
    expect(title()).toBe('Loop')
    // Its one control speaks for itself all the same.
    fireEvent.pointerOver(screen.getByTestId('info-hide'))
    expect(title()).toBe('Hide info')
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
