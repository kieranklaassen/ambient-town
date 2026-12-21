// @vitest-environment jsdom
//
// The live page's key listening on real key events: where undo and redo
// reach, what a text field and a list keep to themselves, when Copy, Cut and
// Paste are the stroke's, and the keyboard taken for a page inside another.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { Fader, Knob } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, renderHook, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { ShortcutAction } from '@/pages/live/keymap'
import {
  resetFocusedControl,
  useFrameKeyboard,
  useLiveShortcuts,
  type LiveShortcutHandlers,
} from '@/pages/live/use-live-shortcuts'
import { Fader as ProFader } from '@/pro'

import { drawn, pulls, sliderPart } from './pro-hand'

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

describe('a key that comes up', () => {
  it('is told to the mapping, wherever the keys are by then, and is nobody\'s to keep', () => {
    const lifted: string[] = []
    listen({ liftKey: (event) => void lifted.push(event.code) })
    const field = add('input')
    const up = (target: Element, code: string) => {
      const event = new KeyboardEvent('keyup', { code, bubbles: true, cancelable: true })
      target.dispatchEvent(event)
      return event.defaultPrevented
    }
    expect(up(document.body, 'KeyF')).toBe(false)
    expect(up(field, 'KeyF')).toBe(false)
    expect(lifted).toEqual(['KeyF', 'KeyF'])
  })
})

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

describe('a key held down', () => {
  const SPACE = { key: ' ', code: 'Space' }
  const held = (init: KeyboardEventInit) => ({ ...init, repeat: true })

  it('is kept from the browser for as long as it is held, and acts once: Space held on a button does not press the button', () => {
    const actions = listen()
    const button = add('button')
    expect(press(button, SPACE)).toBe(true)
    // What comes while the key stays down: left to the browser, the button would be pressed as the key comes up.
    expect(press(button, held(SPACE))).toBe(true)
    expect(press(button, held(SPACE))).toBe(true)
    // A function key and the save key: the browser's reload and its own save dialog stay away.
    const F5 = { key: 'F5', code: 'F5' }
    const SAVE = { key: 's', code: 'KeyS', ctrlKey: true }
    expect(press(document.body, F5)).toBe(true)
    expect(press(document.body, held(F5))).toBe(true)
    expect(press(document.body, SAVE)).toBe(true)
    expect(press(document.body, held(SAVE))).toBe(true)
    expect(actions).toEqual(['transport.spaceStop', 'mixer.mute.5', 'session.save'])
  })

  it('stays kept when a modifier goes down while it is held: its repeats come on, and are still its own', () => {
    const actions = listen()
    const button = add('button')
    expect(press(button, SPACE)).toBe(true)
    expect(press(button, held(SPACE))).toBe(true)
    // Shift goes down under the held key. On a Mac and under X11 the held key goes on repeating, shifted now.
    expect(press(button, { key: 'Shift', code: 'ShiftLeft', shiftKey: true })).toBe(false)
    expect(press(button, held({ ...SPACE, shiftKey: true }))).toBe(true)
    // The same for Q, which opened a list with a search: no "Q" is typed there once Shift is down.
    const SWAP = { key: 'q', code: 'KeyQ' }
    expect(press(document.body, SWAP)).toBe(true)
    const search = add('input', (input) => (input.type = 'text'))
    search.addEventListener('keydown', (event) => event.stopPropagation())
    for (const modifier of [
      { key: 'Shift', code: 'ShiftRight', shiftKey: true },
      { key: 'Control', code: 'ControlLeft', ctrlKey: true },
      { key: 'Alt', code: 'AltLeft', altKey: true },
      { key: 'Meta', code: 'MetaLeft', metaKey: true },
    ]) {
      expect(press(search, modifier)).toBe(false)
      expect(press(search, held({ ...SWAP, key: 'Q', shiftKey: true }))).toBe(true)
    }
    // A modifier held down comes again and again itself where the system repeats it: that is no repeat of the key kept.
    expect(press(search, held({ key: 'Shift', code: 'ShiftLeft', shiftKey: true }))).toBe(false)
    expect(actions).toEqual(['transport.spaceStop', 'device.swap'])
  })

  it('stays kept where its first press sent the keys: the rename key is not the reload of the field it opened, nor Q a letter in the list it opened', () => {
    const actions = listen({ markerSelected: true })
    const RENAME = { key: 'r', code: 'KeyR', ctrlKey: true }
    const SWAP = { key: 'q', code: 'KeyQ' }
    expect(press(document.body, RENAME)).toBe(true)
    // The first press opened a field of text and the keys are there now.
    const name = add('input', (input) => (input.type = 'text'))
    expect(press(name, held(RENAME))).toBe(true)
    expect(press(document.body, SWAP)).toBe(true)
    // A picker's search, which lets no key out to the page.
    const search = add('input', (input) => (input.type = 'text'))
    search.addEventListener('keydown', (event) => event.stopPropagation())
    expect(press(search, held(SWAP))).toBe(true)
    expect(actions).toEqual(['marker.rename', 'device.swap'])
    // Let go and pressed again in the field, the key is the field's: typed, and typed on while it is held.
    expect(press(search, SWAP)).toBe(false)
    expect(press(search, held(SWAP))).toBe(false)
  })

  it('is kept whoever kept its first press: a list or a picker that lets no key out to the page', () => {
    listen()
    const list = add('div', (div) => (div.tabIndex = 0))
    // As the browser's lists and Find do: the first press acts and is kept, what comes after it is let through.
    list.addEventListener('keydown', (event) => {
      event.stopPropagation()
      if (!event.repeat) event.preventDefault()
    })
    const FIND = { key: 'k', code: 'KeyK', ctrlKey: true }
    expect(press(list, FIND)).toBe(true)
    expect(press(list, held(FIND))).toBe(true)
  })

  it('does not press the cell the keys go back to: Return held in a list that closes on it', () => {
    listen()
    const cell = add('button')
    const search = add('input', (input) => (input.type = 'text'))
    // As a picker and Find do: Return picks, the list closes, and what had the keys before has them again.
    search.addEventListener('keydown', (event) => {
      event.stopPropagation()
      if (event.key !== 'Enter') return
      event.preventDefault()
      cell.focus()
    })
    const RETURN = { key: 'Enter', code: 'Enter' }
    expect(press(search, RETURN)).toBe(true)
    expect(document.activeElement).toBe(cell)
    // Left to the browser, each of these presses the cell: the list opens again, and the one after picks from it again.
    expect(press(cell, held(RETURN))).toBe(true)
    expect(press(cell, held(RETURN))).toBe(true)
    // Let go and pressed on the cell, Return is the cell's own press.
    expect(press(cell, RETURN)).toBe(false)
  })

  it('stays the browser’s where its first press was: a letter typed in a field, a shortcut that keeps nothing, and another key than the one kept', () => {
    const actions = listen({ computerKeys: false })
    const text = add('input', (input) => (input.type = 'text'))
    expect(press(text, { key: 'a', code: 'KeyA' })).toBe(false)
    expect(press(text, held({ key: 'a', code: 'KeyA' }))).toBe(false)
    // B changes the tool and takes nothing from the browser, held or not.
    expect(press(document.body, { key: 'b', code: 'KeyB' })).toBe(false)
    expect(press(document.body, held({ key: 'b', code: 'KeyB' }))).toBe(false)
    // Space was kept; a repeat of some other key is not its repeat.
    expect(press(document.body, SPACE)).toBe(true)
    expect(press(text, held({ key: 'a', code: 'KeyA' }))).toBe(false)
    expect(actions).toEqual(['tool.drawMode', 'transport.spaceStop'])
  })

  it('leaves Tab and the arrows to whoever takes each as it comes: they are held down to walk', () => {
    listen()
    const first = add('button')
    const last = add('button')
    // As a picker's panel does: Tab past its last control comes round to the first, and between two controls it goes on by itself.
    last.addEventListener('keydown', (event) => {
      if (event.key !== 'Tab') return
      event.preventDefault()
      first.focus()
    })
    const TAB = { key: 'Tab', code: 'Tab' }
    expect(press(last, TAB)).toBe(true)
    expect(document.activeElement).toBe(first)
    // Still held: from the first control the browser moves the focus on, as for any Tab there.
    expect(press(first, held(TAB))).toBe(false)
    // An arrow that nudged, with the keys since gone into a field: there it moves the caret.
    const RIGHT = { key: 'ArrowRight', code: 'ArrowRight' }
    expect(press(document.body, RIGHT)).toBe(true)
    const text = add('input', (input) => (input.type = 'text'))
    expect(press(text, held(RIGHT))).toBe(false)
  })

  it('still steps undo on, and still acts once for every other key', () => {
    const actions = listen()
    expect(press(document.body, UNDO)).toBe(true)
    expect(press(document.body, held(UNDO))).toBe(true)
    expect(press(document.body, SPACE)).toBe(true)
    expect(press(document.body, held(SPACE))).toBe(true)
    expect(actions).toEqual(['history.undo', 'history.undo', 'transport.spaceStop'])
  })
})

describe('Delete with the keys on a knob', () => {
  const slider = (set?: (element: HTMLButtonElement) => void) =>
    add('button', (element) => {
      element.setAttribute('role', 'slider')
      set?.(element)
    })

  it('is the knob’s, not the selected stroke’s: on the knob and on anything inside it', () => {
    const actions = listen({ strokeSelected: true })
    const knob = slider()
    const cap = document.createElement('span')
    knob.append(cap)
    press(knob, { key: 'Delete', code: 'Delete' })
    press(cap, { key: 'Backspace', code: 'Backspace' })
    press(document.body, { key: 'Delete', code: 'Delete' })
    press(add('button'), { key: 'Delete', code: 'Delete' })
    expect(actions).toEqual(['control.reset', 'control.reset', 'stroke.delete', 'stroke.delete'])
  })

  it('hands the knob that has the keys the double-click it goes back to its default on', () => {
    const heard: string[] = []
    const knob = slider((element) => element.addEventListener('dblclick', () => heard.push('knob')))
    slider((element) => element.addEventListener('dblclick', () => heard.push('other')))
    // The page hears it on its way up, as React does at its root.
    document.body.addEventListener('dblclick', () => heard.push('page'), { once: true })
    knob.focus()
    expect(resetFocusedControl()).toBe(true)
    expect(heard).toEqual(['knob', 'page'])
  })

  it('does nothing with the keys anywhere else', () => {
    const heard = vi.fn()
    slider((element) => element.addEventListener('dblclick', heard))
    add('button').focus()
    expect(resetFocusedControl()).toBe(false)
    ;(document.activeElement as HTMLElement).blur()
    expect(resetFocusedControl()).toBe(false)
    expect(heard).not.toHaveBeenCalled()
  })

  it.each(['Delete', 'Backspace'])('%s is still the control’s after a drag of it, when the keyboard is back on the page', async (key) => {
    const heard: string[] = []
    listen({
      onAction: (action) => {
        heard.push(action)
        if (action === 'control.reset') resetFocusedControl()
      },
      strokeSelected: true,
    })
    render(
      <ProFader
        label="Level"
        value={-12}
        min={-60}
        max={6}
        step={0.1}
        usual={0}
        taper="db"
        data-testid="level"
        onGrab={() => heard.push('start')}
        onMove={() => {}}
        onDone={(value) => heard.push(`level ${value}`)}
        onRelease={() => heard.push('end')}
      />,
    )
    await drawn()
    const fader = screen.getByTestId('level')
    const drags = async () => {
      pulls(fader, { y: -40 })
      act(() => sliderPart(fader).focus())
      fireEvent.pointerUp(sliderPart(fader), { pointerId: 1, pointerType: 'mouse', isPrimary: true })
      await drawn()
      expect(document.activeElement).toBe(document.body)
      heard.length = 0
    }
    await drags()
    await act(async () => void press(document.body, { key, code: key }))
    expect(heard).toEqual(['control.reset', 'start', 'level 0', 'end'])

    // Any other key says that the hand has gone on, and so does a press anywhere: Delete is the stroke's again.
    await drags()
    press(document.body, { key: ' ', code: 'Space' })
    press(document.body, { key, code: key })
    expect(heard).toEqual(['transport.spaceStop', 'stroke.delete'])
    await drags()
    fireEvent.pointerDown(document.body)
    press(document.body, { key, code: key })
    expect(heard).toEqual(['stroke.delete'])
    // On something else that has the keys it is about that, whatever a pointer let go of before.
    await drags()
    press(add('button'), { key, code: key })
    expect(heard).toEqual(['stroke.delete'])
  })

  // The kit's own knob and fader, which may take the key themselves before the page hears it.
  // Whoever takes it, it is one move to the default: started once, one value, ended once.
  it.each(['Delete', 'Backspace'])('%s puts the kit’s knob and fader back in one move each', (key) => {
    const heard: string[] = []
    listen({ onAction: (action) => void (action === 'control.reset' && resetFocusedControl()), strokeSelected: true })
    const hears = (name: string) => ({
      onChangeStart: () => heard.push('start'),
      onChange: (value: number) => heard.push(`${name} ${value}`),
      onChangeEnd: () => heard.push('end'),
    })
    render(
      <>
        <Knob label="Mix" value={0.8} min={0} max={1} step={0.01} defaultValue={0.35} {...hears('knob')} />
        <Fader label="Level" value={-12} min={-60} max={6} step={0.1} defaultValue={0} {...hears('fader')} />
      </>,
    )
    for (const control of screen.getAllByRole('slider')) {
      control.focus()
      fireEvent.keyDown(control, { key, code: key })
    }
    expect(heard).toEqual(['start', 'knob 0.35', 'end', 'start', 'fader 0', 'end'])
  })

  // A knob of two places (an effect's switch) does not go back on a double-click: that is two presses to
  // it. So the page's own way back, which hands the knob a double-click, must never be what Delete comes to
  // on one: the kit takes the key first, and the page is told of none.
  it.each(['Delete', 'Backspace'])('%s on the kit’s switch is the kit’s own: the page is not asked to put it back', (key) => {
    const heard: string[] = []
    const actions = listen({ strokeSelected: true })
    render(
      <Knob
        label="Lamp"
        value={1}
        defaultValue={0}
        min={0}
        max={1}
        step={1}
        wholeSteps
        onChangeStart={() => heard.push('start')}
        onChange={(value: number) => heard.push(`lamp ${value}`)}
        onChangeEnd={() => heard.push('end')}
      />,
    )
    const lamp = screen.getByRole('slider', { name: 'Lamp' })
    lamp.focus()
    fireEvent.keyDown(lamp, { key, code: key })
    expect(heard).toEqual(['start', 'lamp 0', 'end'])
    expect(actions).toEqual([])
    // What the page's way would do if it were ever reached: nothing, on a switch.
    expect(resetFocusedControl()).toBe(true)
    expect(heard).toEqual(['start', 'lamp 0', 'end'])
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
