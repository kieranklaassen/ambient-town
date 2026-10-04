// @vitest-environment jsdom
//
// The live page's key listening on real key events: where undo and redo
// reach, what a text field and a list keep to themselves, when Copy, Cut and
// Paste are the stroke's, and the keyboard taken for a page inside another.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { ShortcutAction } from '@/pages/live/keymap'
import { useFrameKeyboard, useLiveShortcuts, type LiveShortcutHandlers } from '@/pages/live/use-live-shortcuts'

const realParent = Object.getOwnPropertyDescriptor(window, 'parent')!

afterEach(() => {
  cleanup()
  document.body.replaceChildren()
  window.getSelection()?.removeAllRanges()
  Object.defineProperty(window, 'parent', realParent)
  vi.restoreAllMocks()
})

function listen(handlers: Partial<LiveShortcutHandlers> = {}) {
  const actions: ShortcutAction[] = []
  renderHook(() =>
    useLiveShortcuts({
      onAction: (action) => actions.push(action),
      overlayOpen: false,
      computerKeys: true,
      ...handlers,
    }),
  )
  return actions
}

/** Presses a key on `target`; true when the page kept the key from the browser. */
function press(target: Element, init: KeyboardEventInit): boolean {
  const event = new KeyboardEvent('keydown', { bubbles: true, cancelable: true, ...init })
  target.dispatchEvent(event)
  return event.defaultPrevented
}

function add<K extends keyof HTMLElementTagNameMap>(tag: K, set?: (element: HTMLElementTagNameMap[K]) => void) {
  const element = document.createElement(tag)
  set?.(element)
  document.body.append(element)
  return element
}

const UNDO = { key: 'z', code: 'KeyZ', metaKey: true }
const UNDO_CTRL = { key: 'z', code: 'KeyZ', ctrlKey: true }
const REDO = { key: 'Z', code: 'KeyZ', metaKey: true, shiftKey: true }

describe('undo and redo on the keys', () => {
  it('undo on Cmd+Z and on Ctrl+Z, redo on the shifted key and on Ctrl+Y, and the browser gets none of them', () => {
    const actions = listen()
    expect(press(document.body, UNDO)).toBe(true)
    expect(press(document.body, UNDO_CTRL)).toBe(true)
    expect(press(document.body, REDO)).toBe(true)
    expect(press(document.body, { key: 'y', code: 'KeyY', ctrlKey: true })).toBe(true)
    expect(actions).toEqual(['history.undo', 'history.undo', 'history.redo', 'history.redo'])
  })

  it('steps on while the keys are held, where every other key acts once', () => {
    const actions = listen()
    press(document.body, UNDO)
    press(document.body, { ...UNDO, repeat: true })
    press(document.body, { ...UNDO, repeat: true })
    press(document.body, { key: 'd', code: 'KeyD', metaKey: true, repeat: true })
    expect(actions).toEqual(['history.undo', 'history.undo', 'history.undo'])
  })

  it('works from a button, a slider and a list, which have no undo of their own', () => {
    const actions = listen()
    const button = add('button')
    const slider = add('input', (input) => (input.type = 'range'))
    const list = add('select')
    for (const target of [button, slider, list]) {
      expect(press(target, UNDO), target.tagName).toBe(true)
      expect(press(target, REDO), target.tagName).toBe(true)
    }
    expect(actions).toEqual(Array.from({ length: 3 }, () => ['history.undo', 'history.redo']).flat())
    // The list keeps its letters: Z there picks a row, it does not shift the octave.
    expect(press(list, { key: 'z', code: 'KeyZ' })).toBe(false)
    expect(actions).toHaveLength(6)
  })

  it('leaves a field of text its own undo: what was typed there, not the piece', () => {
    const actions = listen()
    const text = add('input', (input) => (input.type = 'text'))
    const number = add('input', (input) => (input.type = 'number'))
    const area = add('textarea')
    for (const target of [text, number, area]) {
      expect(press(target, UNDO), target.tagName).toBe(false)
      expect(press(target, REDO), target.tagName).toBe(false)
    }
    expect(actions).toEqual([])
  })

  it('lets go of a number field on Return or Escape, so the next undo is the piece’s', () => {
    const actions = listen()
    const number = add('input', (input) => (input.type = 'number'))
    for (const key of ['Enter', 'Escape']) {
      number.focus()
      expect(press(number, UNDO)).toBe(false)
      press(number, { key })
      expect(document.activeElement, key).toBe(document.body)
    }
    expect(press(document.body, UNDO)).toBe(true)
    // Escape is also the page's own key, in a field as anywhere.
    expect(actions).toEqual(['overlay.dismiss', 'history.undo'])

    // A field of words keeps Return for itself.
    const text = add('input', (input) => (input.type = 'text'))
    text.focus()
    press(text, { key: 'Enter' })
    expect(document.activeElement).toBe(text)
  })

  it('leaves a key to the words being composed in a field: Escape there calls off the composing and nothing else', () => {
    const actions = listen()
    const text = add('input', (input) => (input.type = 'text'))
    text.focus()
    // What a browser sends while an input method is putting a word together.
    expect(press(text, { key: 'Escape', isComposing: true })).toBe(false)
    expect(actions).toEqual([])
    press(text, { key: 'Escape' })
    expect(actions).toEqual(['overlay.dismiss'])
  })

  it('waits while an overlay is open', () => {
    const actions = listen({ overlayOpen: true })
    expect(press(document.body, UNDO)).toBe(false)
    expect(actions).toEqual([])
  })
})

describe('copy, cut and paste on the keys', () => {
  const COPY = { key: 'c', code: 'KeyC', metaKey: true }
  const CUT = { key: 'x', code: 'KeyX', metaKey: true }
  const PASTE = { key: 'v', code: 'KeyV', metaKey: true }

  it('are the selected stroke’s, and the browser’s when no stroke is selected or copied', () => {
    const none = listen()
    expect(press(document.body, COPY)).toBe(false)
    expect(press(document.body, CUT)).toBe(false)
    expect(press(document.body, PASTE)).toBe(false)
    expect(none).toEqual([])
    cleanup()

    const actions = listen({ strokeSelected: true, strokeCopied: () => true })
    expect(press(document.body, COPY)).toBe(true)
    expect(press(document.body, CUT)).toBe(true)
    expect(press(document.body, PASTE)).toBe(true)
    expect(actions).toEqual(['stroke.copy', 'stroke.cut', 'stroke.paste'])
  })

  it('asks whether there is a stroke to paste at each press', () => {
    let copied = false
    const actions = listen({ strokeCopied: () => copied })
    expect(press(document.body, PASTE)).toBe(false)
    copied = true
    expect(press(document.body, PASTE)).toBe(true)
    expect(actions).toEqual(['stroke.paste'])
  })

  it('leave text selected on the page to the browser: Copy copies the text', () => {
    const actions = listen({ strokeSelected: true })
    const words = add('p', (p) => (p.textContent = 'What the agent said'))
    const range = document.createRange()
    range.selectNodeContents(words)
    window.getSelection()!.addRange(range)
    expect(press(document.body, COPY)).toBe(false)
    expect(press(document.body, CUT)).toBe(false)
    expect(actions).toEqual([])
    window.getSelection()!.removeAllRanges()
    expect(press(document.body, COPY)).toBe(true)
    expect(actions).toEqual(['stroke.copy'])
  })

  it('stay the field’s inside a field of text', () => {
    const actions = listen({ strokeSelected: true, strokeCopied: () => true })
    const text = add('input', (input) => (input.type = 'text'))
    expect(press(text, COPY)).toBe(false)
    expect(press(text, PASTE)).toBe(false)
    expect(actions).toEqual([])
  })
})

describe('the keyboard of a page inside another page', () => {
  /** A press as the paint field takes it: kept to itself, so the browser focuses nothing. */
  function pressField(type: 'pointerdown' | 'pointerup') {
    const field = add('div')
    field.addEventListener(type, (event) => event.preventDefault())
    field.dispatchEvent(new Event(type, { bubbles: true, cancelable: true }))
  }

  it('is taken at a press when the page does not have it', () => {
    Object.defineProperty(window, 'parent', { configurable: true, get: () => ({}) })
    const hasFocus = vi.spyOn(document, 'hasFocus').mockReturnValue(false)
    const focus = vi.spyOn(window, 'focus').mockImplementation(() => {})
    renderHook(() => useFrameKeyboard())

    // A mouse as it goes down; a finger or a pen as it comes up.
    pressField('pointerdown')
    expect(focus).toHaveBeenCalledTimes(1)
    pressField('pointerup')
    expect(focus).toHaveBeenCalledTimes(2)

    // With the keyboard already here nothing is asked for.
    hasFocus.mockReturnValue(true)
    pressField('pointerdown')
    expect(focus).toHaveBeenCalledTimes(2)
  })

  it('is left alone where the page is the whole tab, and after the page has gone', () => {
    vi.spyOn(document, 'hasFocus').mockReturnValue(false)
    const focus = vi.spyOn(window, 'focus').mockImplementation(() => {})
    renderHook(() => useFrameKeyboard())
    pressField('pointerdown')
    expect(focus).not.toHaveBeenCalled()

    Object.defineProperty(window, 'parent', { configurable: true, get: () => ({}) })
    const { unmount } = renderHook(() => useFrameKeyboard())
    unmount()
    pressField('pointerdown')
    expect(focus).not.toHaveBeenCalled()
  })

  it('comes with the page’s own key listening', () => {
    Object.defineProperty(window, 'parent', { configurable: true, get: () => ({}) })
    vi.spyOn(document, 'hasFocus').mockReturnValue(false)
    const focus = vi.spyOn(window, 'focus').mockImplementation(() => {})
    listen()
    pressField('pointerdown')
    expect(focus).toHaveBeenCalledTimes(1)
  })
})
