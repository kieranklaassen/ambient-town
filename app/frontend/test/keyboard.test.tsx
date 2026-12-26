// @vitest-environment jsdom
//
// The on-screen keys under fingers, and the cells that lead a small screen's
// one-row top bar.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import HistoryControls from '@/pages/live/history-controls'
import Keyboard from '@/pages/live/keyboard'

beforeEach(() => {
  // jsdom has no pointer capture; a key takes it on the way down.
  HTMLElement.prototype.setPointerCapture = vi.fn<HTMLElement['setPointerCapture']>()
})

afterEach(() => {
  cleanup()
  delete (HTMLElement.prototype as Partial<HTMLElement>).setPointerCapture
})

const key = (letter: string) =>
  screen.getAllByRole('button').find((button) => button.textContent?.startsWith(letter)) as HTMLButtonElement

describe('Keyboard under fingers', () => {
  it('sounds a note for each finger that is down, and lets each go by itself', () => {
    const onNoteOn = vi.fn()
    const onNoteOff = vi.fn()
    render(<Keyboard enabled compact onNoteOn={onNoteOn} onNoteOff={onNoteOff} />)

    fireEvent.pointerDown(key('a'), { pointerId: 1, pointerType: 'touch' })
    fireEvent.pointerDown(key('g'), { pointerId: 2, pointerType: 'touch' })
    expect(onNoteOn.mock.calls.map(([note]) => note)).toEqual([48, 55])
    expect(onNoteOff).not.toHaveBeenCalled()

    fireEvent.pointerUp(key('a'), { pointerId: 1, pointerType: 'touch' })
    expect(onNoteOff.mock.calls.map(([note]) => note)).toEqual([48])
    fireEvent.pointerUp(key('g'), { pointerId: 2, pointerType: 'touch' })
    expect(onNoteOff.mock.calls.map(([note]) => note)).toEqual([48, 55])
  })

  it('lies an octave lower for a bass, and Z and X move it from there', () => {
    const onNoteOn = vi.fn()
    const { rerender } = render(<Keyboard enabled low onNoteOn={onNoteOn} onNoteOff={() => {}} />)
    const press = () => {
      fireEvent.keyDown(window, { key: 'a', code: 'KeyA' })
      fireEvent.keyUp(window, { key: 'a', code: 'KeyA' })
    }
    press()
    fireEvent.keyDown(window, { key: 'x', code: 'KeyX' })
    press()
    // Another instrument under the same keys: only the octave the person asked for is left.
    rerender(<Keyboard enabled onNoteOn={onNoteOn} onNoteOff={() => {}} />)
    press()
    expect(onNoteOn.mock.calls.map(([note]) => note)).toEqual([36, 48, 60])
  })

  it('plays F from the computer\'s F, and nothing from Shift+F: that is full screen', () => {
    const onNoteOn = vi.fn()
    render(<Keyboard enabled onNoteOn={onNoteOn} onNoteOff={() => {}} />)
    fireEvent.keyDown(window, { key: 'F', code: 'KeyF', shiftKey: true })
    fireEvent.keyUp(window, { key: 'F', code: 'KeyF', shiftKey: true })
    expect(onNoteOn).not.toHaveBeenCalled()
    fireEvent.keyDown(window, { key: 'f', code: 'KeyF' })
    expect(onNoteOn.mock.calls.map(([note]) => note)).toEqual([53])
    // Shift with another note letter is still that note.
    fireEvent.keyDown(window, { key: 'G', code: 'KeyG', shiftKey: true })
    expect(onNoteOn.mock.calls.map(([note]) => note)).toEqual([53, 55])
  })

  it('plays by where a key sits on a layout without Latin letters, as the shortcuts read such a layout', () => {
    const onNoteOn = vi.fn()
    const onNoteOff = vi.fn()
    render(<Keyboard enabled onNoteOn={onNoteOn} onNoteOff={onNoteOff} />)
    // A Cyrillic layout: the key where A sits types another letter.
    fireEvent.keyDown(window, { key: 'ф', code: 'KeyA' })
    expect(onNoteOn.mock.calls.map(([note]) => note)).toEqual([48])
    fireEvent.keyUp(window, { key: 'ф', code: 'KeyA' })
    expect(onNoteOff.mock.calls.map(([note]) => note)).toEqual([48])
  })

  it('plays nothing from a sign that sits where a letter does on another Latin layout', () => {
    const onNoteOn = vi.fn()
    const onNoteOff = vi.fn()
    render(<Keyboard enabled onNoteOn={onNoteOn} onNoteOff={onNoteOff} />)
    // Dvorak: the comma and the full stop are where QWERTY has W and E.
    fireEvent.keyDown(window, { key: ',', code: 'KeyW' })
    fireEvent.keyDown(window, { key: '.', code: 'KeyE' })
    expect(onNoteOn).not.toHaveBeenCalled()
  })

  it('does not cut a held note when such a sign comes up beside it', () => {
    const onNoteOn = vi.fn()
    const onNoteOff = vi.fn()
    render(<Keyboard enabled onNoteOn={onNoteOn} onNoteOff={onNoteOff} />)
    // Colemak: P is where QWERTY has R, and the semicolon where QWERTY has P.
    fireEvent.keyDown(window, { key: 'p', code: 'KeyR' })
    fireEvent.keyDown(window, { key: ';', code: 'KeyP' })
    expect(onNoteOn.mock.calls.map(([note]) => note)).toEqual([63])
    // The semicolon comes up with P still down: P's note is not cut.
    fireEvent.keyUp(window, { key: ';', code: 'KeyP' })
    expect(onNoteOff).not.toHaveBeenCalled()
    fireEvent.keyUp(window, { key: 'p', code: 'KeyR' })
    expect(onNoteOff.mock.calls.map(([note]) => note)).toEqual([63])
  })

  it('lets a note go when its key comes up typing something else: a modifier went down while it was held', () => {
    const onNoteOn = vi.fn()
    const onNoteOff = vi.fn()
    render(<Keyboard enabled onNoteOn={onNoteOn} onNoteOff={onNoteOff} />)
    fireEvent.keyDown(window, { key: 'a', code: 'KeyA' })
    // Option on a Mac, held before the key came up: the same key now types another character.
    fireEvent.keyUp(window, { key: 'å', code: 'KeyA', altKey: true })
    expect(onNoteOff.mock.calls.map(([note]) => note)).toEqual([48])
    // The key is free again: the next press of it is a note.
    fireEvent.keyDown(window, { key: 'a', code: 'KeyA' })
    expect(onNoteOn.mock.calls.map(([note]) => note)).toEqual([48, 48])
  })

  it('lets every note of the computer keys go when the window loses the keyboard, where no key-up will come', () => {
    const onNoteOff = vi.fn()
    render(<Keyboard enabled compact onNoteOn={vi.fn()} onNoteOff={onNoteOff} />)
    fireEvent.keyDown(window, { key: 'a', code: 'KeyA' })
    fireEvent.keyDown(window, { key: 'g', code: 'KeyG' })
    // A finger on a key of the screen is not the keyboard's to let go.
    fireEvent.pointerDown(key('d'), { pointerId: 1, pointerType: 'touch' })
    fireEvent.blur(window)
    expect(onNoteOff.mock.calls.map(([note]) => note)).toEqual([48, 55])
  })

  it('lets a note go when its key comes up in a list that opened under it and keeps its key-ups to itself', () => {
    const onNoteOn = vi.fn()
    const onNoteOff = vi.fn()
    render(<Keyboard enabled onNoteOn={onNoteOn} onNoteOff={onNoteOff} />)
    fireEvent.keyDown(window, { key: 'a', code: 'KeyA' })
    // A picker opened with the mouse while the note is held: the keys are in its search, and no key of its own goes on to the page.
    const search = document.createElement('input')
    document.body.append(search)
    search.addEventListener('keyup', (event) => event.stopPropagation())
    fireEvent.keyUp(search, { key: 'a', code: 'KeyA' })
    expect(onNoteOff.mock.calls.map(([note]) => note)).toEqual([48])
    // The key is free again: the next press of it is a note.
    fireEvent.keyDown(window, { key: 'a', code: 'KeyA' })
    expect(onNoteOn.mock.calls.map(([note]) => note)).toEqual([48, 48])
    search.remove()
  })

  it('lets go of a note whose touch the browser took away', () => {
    const onNoteOff = vi.fn()
    render(<Keyboard enabled compact onNoteOn={vi.fn()} onNoteOff={onNoteOff} />)
    fireEvent.pointerDown(key('d'), { pointerId: 1, pointerType: 'touch' })
    fireEvent.pointerCancel(key('d'), { pointerId: 1, pointerType: 'touch' })
    expect(onNoteOff.mock.calls.map(([note]) => note)).toEqual([52])
  })

  it('keeps a held finger on its key: the chain does not scroll under it', () => {
    render(<Keyboard enabled compact onNoteOn={vi.fn()} onNoteOff={vi.fn()} />)
    for (const letter of ['a', 'w', 'l', 'p']) expect(key(letter).className).toContain('touch-none')
  })

  it('is a piano under a finger: white keys side by side, each black key over the line between two', () => {
    render(<Keyboard enabled compact onNoteOn={vi.fn()} onNoteOff={vi.fn()} />)
    const surface = screen.getByRole('group', { name: 'Playing surface' })
    expect(surface.className).toContain('pointer-coarse:items-start')
    expect(surface.className).toContain('pointer-coarse:gap-0')

    const white = key('a').className.split(' ')
    // Under a pointer a white key gives way to fit the frame; under a finger it keeps its 32px.
    expect(white).toContain('w-8')
    expect(white).toContain('pointer-coarse:shrink-0')
    expect(white).not.toContain('pointer-coarse:z-10')

    const black = key('w').className.split(' ')
    // 20px wide and pulled in by half of that on each side: it takes no room of its own in the row.
    expect(black).toContain('pointer-coarse:w-5')
    expect(black).toContain('pointer-coarse:-mx-2.5')
    expect(black).toContain('pointer-coarse:z-10')
    expect(black).toContain('pointer-coarse:shrink-0')
  })

  it("writes a black key's letter in the white key's colour: the dim ink is the panel's, for a key that is pointed at", () => {
    render(<Keyboard enabled onNoteOn={vi.fn()} onNoteOff={vi.fn()} />)
    const black = key('w').className.split(' ')
    expect(black).toContain('bg-al-key-black')
    expect(black).toContain('text-al-key-white/70')
    // The key takes the panel's ground under the pointer, and only there the ink made for it.
    expect(black).not.toContain('text-al-dim')
    expect(black).toContain('hover:bg-al-chrome')
    expect(black).toContain('hover:text-al-dim')
  })
})

describe('HistoryControls in a one-row top bar', () => {
  it('leads the row cell by cell, each as narrow as the row needs', () => {
    render(<HistoryControls canUndo canRedo={false} onUndo={vi.fn()} onRedo={vi.fn()} />)
    const group = screen.getByRole('group', { name: 'Arrangement' })
    // The group is no box of its own there, so redo can go to the menu while undo stays.
    expect(group.className).toContain('in-data-menu:contents')
    expect(group.hasAttribute('data-lead')).toBe(false)
    for (const id of ['undo', 'redo']) {
      const cell = screen.getByTestId(id)
      expect(cell.getAttribute('data-lead')).toBe('')
      expect(cell.className).toContain('in-data-menu:w-[30px]')
    }
  })
})
