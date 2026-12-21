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
      <button type="button" data-testid="long" {...infoProps('Kept', 'Lists what you made. It is kept here, and goes with the piece.\nA press opens it.')}>
        Long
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

  it('sets the first sentence apart from what follows it, and leaves a sentence alone as it is', async () => {
    render(<Shell />)
    const parts = (at: number) => [...screen.getByTestId('info-view-text').querySelectorAll('p')[at].children].map((part) => part.textContent)
    fireEvent.pointerOver(screen.getByTestId('long'))
    await waitFor(() => expect(parts(0)).toEqual(['Lists what you made.', ' It is kept here, and goes with the piece.']))
    expect(paragraphs()).toEqual(['Lists what you made. It is kept here, and goes with the piece.', 'A press opens it.'])
    expect(parts(1)).toEqual([])
    // The next entry is written over both.
    fireEvent.pointerOver(screen.getByTestId('loop'))
    await waitFor(() => expect(parts(0)).toEqual([]))
    expect(paragraphs()[0]).toBe('Plays the field again when it ends.')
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

  it('stays where it is read while the words of the same control change, and says that it goes on', async () => {
    render(<Shell />)
    const text = tall(204, 132)
    const loop = screen.getByTestId('loop')
    fireEvent.pointerOver(loop)
    await waitFor(() => expect(goesOn()).toBe(true))
    text.scrollTop = 30
    fireEvent.scroll(text)
    // As a figure in an entry does that is on show: the load, a level, the place of the playhead.
    for (const [attr, value] of Object.entries(infoProps('Loop', 'Plays the field again when it ends: 3 passes now.'))) loop.setAttribute(attr, value)
    await waitFor(() => expect(paragraphs()).toEqual(['Plays the field again when it ends: 3 passes now.']))
    // What watches the words has had its turn too.
    await new Promise((done) => setTimeout(done, 0))
    expect(text.scrollTop).toBe(30)
    expect(goesOn()).toBe(true)
    // Another control's text is read from its top all the same.
    fireEvent.pointerOver(screen.getByTestId('bare'))
    await waitFor(() => expect(title()).toBe('Bare'))
    await waitFor(() => expect(text.scrollTop).toBe(0))
  })

  it('shows as many whole lines as the corner has room for', async () => {
    // Lines of 17 px: a sentence of one, one of three, and a paragraph of two, 4 px apart.
    const boxes: Record<string, [top: number, height: number]> = { 'Lists what': [30, 17], ' It is kept': [51, 51], 'A press': [106, 34] }
    const look = document.head.appendChild(Object.assign(document.createElement('style'), { textContent: 'p, span { line-height: 17px }' }))
    let foot = 200
    const boxOf = vi.spyOn(Element.prototype, 'getBoundingClientRect').mockImplementation(function (this: Element) {
      if (this === screen.queryByTestId('info-pane')) return new DOMRect(0, 0, 260, foot)
      const [top, height] = Object.entries(boxes).find(([words]) => this.textContent!.startsWith(words))?.[1] ?? [30, 0]
      return new DOMRect(0, this === screen.queryByTestId('info-view-text') ? 30 : top, 240, height)
    })
    try {
      render(<Shell />)
      const text = tall(110, 90)
      const shows = async (px: string) => {
        fireEvent.pointerOver(screen.getByTestId('bare'))
        await waitFor(() => expect(title()).toBe('Bare'))
        fireEvent.pointerOver(screen.getByTestId('long'))
        await waitFor(() => expect(text.style.maxBlockSize).toBe(px))
      }
      await shows('110px')
      // Room for the first sentence and two lines of the next, not for the third.
      foot = 101
      await shows('55px')
      // The third too, and none of the paragraph under it.
      foot = 120
      await shows('72px')
    } finally {
      boxOf.mockRestore()
      look.remove()
    }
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
