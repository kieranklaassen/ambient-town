import { describe, expect, it } from 'vitest'

import {
  applyKeyboardOctave,
  chordPickDegree,
  COMPUTER_KEYS,
  dragCopies,
  dragCopyLabel,
  dragFreeLabel,
  dragMovesFree,
  entryKeys,
  isChordPick,
  isMixerMute,
  isNoteKey,
  formatShortcutKeys,
  isTypingTarget,
  keyboardNoteLabel,
  KEYBOARD_OCTAVE_MAX,
  KEYBOARD_OCTAVE_MIN,
  mixerMuteIndex,
  resolveShortcutAction,
  SHORTCUT_HELP,
  SHORTCUT_SECTIONS,
  shortcutKeys,
  shortcutLabel,
  shouldPreventDefault,
  shiftKeyboardOctave,
  takesArrowKeys,
  type KeyEventDescriptor,
  type ShortcutAction,
} from './keymap'

function event(partial: Partial<KeyEventDescriptor>): KeyEventDescriptor {
  return {
    key: '',
    code: '',
    metaKey: false,
    ctrlKey: false,
    shiftKey: false,
    altKey: false,
    repeat: false,
    typing: false,
    overlayOpen: false,
    computerKeys: true,
    arrowsTaken: false,
    ...partial,
  }
}

describe('resolveShortcutAction', () => {
  it('maps Space / Shift+Space to Ableton transport actions', () => {
    expect(resolveShortcutAction(event({ key: ' ', code: 'Space' }))).toBe('transport.spaceStop')
    expect(resolveShortcutAction(event({ key: ' ', code: 'Space', shiftKey: true }))).toBe(
      'transport.continue',
    )
  })

  it('records on F9, as Live does, and reverses on R', () => {
    expect(resolveShortcutAction(event({ key: 'F9', code: 'F9' }))).toBe('transport.record')
    expect(resolveShortcutAction(event({ key: 'F9', code: 'F9', shiftKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'F9', code: 'F9', metaKey: true }))).toBeNull()
    expect(shouldPreventDefault('transport.record')).toBe(true)
    // R is Live's Reverse, and no note key: it works whatever the computer keyboard does.
    for (const computerKeys of [true, false]) {
      expect(resolveShortcutAction(event({ key: 'r', code: 'KeyR', computerKeys }))).toBe('stroke.reverse')
      expect(resolveShortcutAction(event({ key: 'R', code: 'KeyR', computerKeys }))).toBe('stroke.reverse')
    }
    expect(resolveShortcutAction(event({ key: 'r', code: 'KeyR', metaKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'r', code: 'KeyR', ctrlKey: true }))).toBeNull()
    // V is the app's own, Again, and no note key either. With a modifier it is not Again (Mod+V is still Paste), and with Shift nothing.
    for (const computerKeys of [true, false]) {
      expect(resolveShortcutAction(event({ key: 'v', code: 'KeyV', computerKeys }))).toBe('stroke.vary')
      expect(resolveShortcutAction(event({ key: 'V', code: 'KeyV', computerKeys }))).toBe('stroke.vary')
    }
    expect(resolveShortcutAction(event({ key: 'v', code: 'KeyV', metaKey: true }))).not.toBe('stroke.vary')
    expect(resolveShortcutAction(event({ key: 'v', code: 'KeyV', ctrlKey: true }))).not.toBe('stroke.vary')
    expect(resolveShortcutAction(event({ key: 'v', code: 'KeyV', altKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'V', code: 'KeyV', shiftKey: true }))).toBeNull()
    expect(shortcutLabel('stroke.vary')).toBe('V')
    expect(SHORTCUT_HELP.find((help) => help.keys === 'V')).toMatchObject({ own: true })
    // The digit that used to reverse is free again.
    expect(resolveShortcutAction(event({ key: '9', code: 'Digit9' }))).toBeNull()
  })

  it('maps Home to transport.home, and no longer the period', () => {
    expect(resolveShortcutAction(event({ key: 'Home', code: 'Home' }))).toBe('transport.home')
    expect(resolveShortcutAction(event({ key: '.', code: 'Period' }))).not.toBe('transport.home')
  })

  it('mutes the selected stroke on 0, as Live does, on the top row and on the number pad', () => {
    // Whatever the computer keyboard is doing: a digit is no note.
    for (const computerKeys of [true, false]) {
      expect(resolveShortcutAction(event({ key: '0', code: 'Digit0', computerKeys }))).toBe('stroke.mute')
      expect(resolveShortcutAction(event({ key: '0', code: 'Numpad0', computerKeys }))).toBe('stroke.mute')
    }
    // The top row is read by place: AZERTY types "à" there.
    expect(resolveShortcutAction(event({ key: 'à', code: 'Digit0' }))).toBe('stroke.mute')
    // With Num Lock off the number pad's key is Insert, and no figure.
    expect(resolveShortcutAction(event({ key: 'Insert', code: 'Numpad0' }))).toBeNull()
    // A figure typed into a field is the field's, and a held key is one press.
    for (const blocked of [{ typing: true }, { overlayOpen: true }, { repeat: true }]) {
      expect(resolveShortcutAction(event({ key: '0', code: 'Digit0', ...blocked }))).toBeNull()
      expect(resolveShortcutAction(event({ key: '0', code: 'Numpad0', ...blocked }))).toBeNull()
    }
    for (const modifier of [{ metaKey: true }, { ctrlKey: true }, { altKey: true }, { shiftKey: true }]) {
      expect(resolveShortcutAction(event({ key: '0', code: 'Digit0', ...modifier }))).toBeNull()
      expect(resolveShortcutAction(event({ key: '0', code: 'Numpad0', ...modifier }))).toBeNull()
    }
    expect(shortcutKeys('stroke.mute')).toBe('0')
    // The start of the piece is on Live's key for it, and 0 is not the transport's.
    expect(shortcutKeys('transport.home')).toBe('Home')
    expect(shouldPreventDefault('transport.home')).toBe(true)
  })

  it('sets a marker on Shift+M and steps between markers on , and .', () => {
    expect(resolveShortcutAction(event({ key: 'M', code: 'KeyM', shiftKey: true }))).toBe('marker.set')
    expect(resolveShortcutAction(event({ key: ',', code: 'Comma' }))).toBe('marker.previous')
    expect(resolveShortcutAction(event({ key: '.', code: 'Period' }))).toBe('marker.next')
    // By where the keys sit, so they are the same two keys on every layout.
    expect(resolveShortcutAction(event({ key: ';', code: 'Comma' }))).toBe('marker.previous')
    // Shifted they are < and >, and with a modifier something else's.
    expect(resolveShortcutAction(event({ key: '<', code: 'Comma', shiftKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '.', code: 'Period', altKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'M', code: 'KeyM', shiftKey: true, typing: true }))).toBeNull()
    for (const action of ['marker.set', 'marker.previous', 'marker.next'] as const) {
      expect(shouldPreventDefault(action), action).toBe(false)
    }
  })

  it('renames on Mod+R only while a marker is selected, so the key stays the browser\'s reload otherwise', () => {
    expect(resolveShortcutAction(event({ key: 'r', code: 'KeyR', metaKey: true }))).toBeNull()
    expect(
      resolveShortcutAction(event({ key: 'r', code: 'KeyR', metaKey: true, markerSelected: true })),
    ).toBe('marker.rename')
    expect(
      resolveShortcutAction(event({ key: 'r', code: 'KeyR', ctrlKey: true, markerSelected: true })),
    ).toBe('marker.rename')
    // Export keeps its key, and a bare R still reverses.
    expect(
      resolveShortcutAction(
        event({ key: 'R', code: 'KeyR', metaKey: true, shiftKey: true, markerSelected: true }),
      ),
    ).toBe('session.export')
    expect(resolveShortcutAction(event({ key: 'r', code: 'KeyR', markerSelected: true }))).toBe('stroke.reverse')
    expect(shouldPreventDefault('marker.rename')).toBe(true)
  })

  it('opens Key Map on Mod+Shift+K: Live\'s Mod+K is Find here', () => {
    expect(resolveShortcutAction(event({ key: 'K', code: 'KeyK', metaKey: true, shiftKey: true }))).toBe('view.keyMap')
    expect(resolveShortcutAction(event({ key: 'K', code: 'KeyK', ctrlKey: true, shiftKey: true }))).toBe('view.keyMap')
    // A bare K is a note, or nothing.
    expect(resolveShortcutAction(event({ key: 'k', code: 'KeyK' }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'K', code: 'KeyK', shiftKey: true }))).toBeNull()
    expect(shortcutKeys('view.keyMap')).toBe('Mod+Shift+K')
    expect(shouldPreventDefault('view.keyMap')).toBe(true)
  })

  it('opens Find on Mod+K, the app\'s own key for it', () => {
    expect(resolveShortcutAction(event({ key: 'k', code: 'KeyK', metaKey: true }))).toBe('overlay.palette')
    expect(resolveShortcutAction(event({ key: 'k', code: 'KeyK', ctrlKey: true }))).toBe('overlay.palette')
    expect(resolveShortcutAction(event({ key: 'k', code: 'KeyK', ctrlKey: true, altKey: true }))).toBeNull()
    // It types nothing, so it opens from a field of text or a list too: Find is reached from anywhere.
    expect(resolveShortcutAction(event({ key: 'k', code: 'KeyK', ctrlKey: true, typing: true }))).toBe('overlay.palette')
    expect(resolveShortcutAction(event({ key: 'k', code: 'KeyK', metaKey: true, typing: true, textEntry: false }))).toBe(
      'overlay.palette',
    )
    // The field still keeps the letter itself, and Key Map's chord.
    expect(resolveShortcutAction(event({ key: 'k', code: 'KeyK', typing: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'K', code: 'KeyK', ctrlKey: true, shiftKey: true, typing: true }))).toBeNull()
    // A sheet that is open keeps the key, Find among them: its own field closes it.
    expect(resolveShortcutAction(event({ key: 'k', code: 'KeyK', ctrlKey: true, overlayOpen: true }))).toBeNull()
    expect(
      resolveShortcutAction(event({ key: 'k', code: 'KeyK', ctrlKey: true, typing: true, overlayOpen: true })),
    ).toBeNull()
    expect(shortcutKeys('overlay.palette')).toBe('Mod+K')
    // The browser has a search of its own on this key.
    expect(shouldPreventDefault('overlay.palette')).toBe(true)
    expect(SHORTCUT_HELP.find((help) => help.keys === 'Mod+K')).toMatchObject({ own: true })
  })

  it('keeps what was just played on Live\'s Capture MIDI, and on the key left of 1', () => {
    expect(
      resolveShortcutAction(event({ key: 'C', code: 'KeyC', metaKey: true, shiftKey: true })),
    ).toBe('transport.keep')
    expect(
      resolveShortcutAction(event({ key: 'C', code: 'KeyC', ctrlKey: true, shiftKey: true })),
    ).toBe('transport.keep')
    // One key, by its place on the keyboard, whatever the computer keyboard plays.
    for (const computerKeys of [true, false]) {
      expect(resolveShortcutAction(event({ key: '`', code: 'Backquote', computerKeys }))).toBe('transport.keep')
    }
    expect(resolveShortcutAction(event({ key: '§', code: 'Backquote' }))).toBe('transport.keep')
    // Copy stays the browser's, and a tilde is not Keep.
    expect(resolveShortcutAction(event({ key: 'c', code: 'KeyC', metaKey: true }))).not.toBe('transport.keep')
    expect(resolveShortcutAction(event({ key: '~', code: 'Backquote', shiftKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '`', code: 'Backquote', typing: true }))).toBeNull()
    expect(shouldPreventDefault('transport.keep')).toBe(true)
    expect(shortcutLabel('transport.keep', true)).toBe('⌘+Shift+C')
  })

  it('loops on Mod+L, and leaves a bare L and F to the notes', () => {
    expect(resolveShortcutAction(event({ key: 'l', code: 'KeyL', metaKey: true }))).toBe('loop.toggle')
    expect(resolveShortcutAction(event({ key: 'l', code: 'KeyL', ctrlKey: true }))).toBe('loop.toggle')
    expect(resolveShortcutAction(event({ key: 'l', code: 'KeyL' }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'l', code: 'KeyL', computerKeys: false }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF' }))).toBeNull()
    expect(shouldPreventDefault('loop.toggle')).toBe(true)
  })

  it('mutes the first eight strips on F1 to F8', () => {
    const actions = [1, 2, 3, 4, 5, 6, 7, 8].map((n) =>
      resolveShortcutAction(event({ key: `F${n}`, code: `F${n}` })),
    )
    expect(actions).toEqual([1, 2, 3, 4, 5, 6, 7, 8].map((n) => `mixer.mute.${n}`))
    for (const [index, action] of actions.entries()) {
      if (!action || !isMixerMute(action)) throw new Error(`no mute for F${index + 1}`)
      expect(mixerMuteIndex(action)).toBe(index)
      // F1, F3 and F5 are the browser's own unless they are kept from it.
      expect(shouldPreventDefault(action)).toBe(true)
      expect(shortcutKeys(action)).toBe(`F${index + 1}`)
    }
    expect(isMixerMute('stroke.mute')).toBe(false)
    expect(resolveShortcutAction(event({ key: 'F10', code: 'F10' }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'F12', code: 'F12' }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'F5', code: 'F5', ctrlKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'F2', code: 'F2', typing: true }))).toBeNull()
  })

  it('shows the mixer on a bare M, whatever the computer keyboard does', () => {
    for (const computerKeys of [true, false]) {
      expect(resolveShortcutAction(event({ key: 'm', code: 'KeyM', computerKeys }))).toBe('view.mixer')
    }
    // By its place on a layout that prints another letter there.
    expect(resolveShortcutAction(event({ key: 'ь', code: 'KeyM' }))).toBe('view.mixer')
    // Shifted, it is the markers' key and never the mixer.
    expect(resolveShortcutAction(event({ key: 'M', code: 'KeyM', shiftKey: true }))).toBe('marker.set')
    // A field of text keeps the letter, a list keeps it to jump by, and the sheet keeps the page still.
    expect(resolveShortcutAction(event({ key: 'm', code: 'KeyM', typing: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'm', code: 'KeyM', typing: true, textEntry: false }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'm', code: 'KeyM', overlayOpen: true }))).toBeNull()
    // Held, it is one press: the mixer does not flicker.
    expect(resolveShortcutAction(event({ key: 'm', code: 'KeyM', repeat: true }))).toBeNull()
    // Its key is the one the sheet, the Mix cell and the info view name; Live's own still does the same.
    expect(shortcutKeys('view.mixer')).toBe('M')
    expect(resolveShortcutAction(event({ key: 'm', code: 'KeyM', ctrlKey: true, altKey: true }))).toBe('view.mixer')
  })

  it('switches the computer keyboard on N, either way round: Live\'s M, moved for the mixer', () => {
    for (const computerKeys of [true, false]) {
      expect(resolveShortcutAction(event({ key: 'n', code: 'KeyN', computerKeys }))).toBe('keyboard.toggle')
    }
    expect(shortcutKeys('keyboard.toggle')).toBe('N')
    // N is no note key, so nothing played is lost to the switch.
    expect(isNoteKey('n')).toBe(false)
    expect(isNoteKey('m')).toBe(false)
    expect(resolveShortcutAction(event({ key: 'N', code: 'KeyN', shiftKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'n', code: 'KeyN', typing: true }))).toBeNull()
    // New Live Set keeps its key.
    expect(resolveShortcutAction(event({ key: 'n', code: 'KeyN', metaKey: true }))).toBe('session.new')
  })

  it("swaps an effect on Q, either way round: Live's Hot-Swap key", () => {
    for (const computerKeys of [true, false]) {
      expect(resolveShortcutAction(event({ key: 'q', code: 'KeyQ', computerKeys }))).toBe('device.swap')
    }
    expect(shortcutKeys('device.swap')).toBe('Q')
    // Q is no note key, so nothing played is lost to it.
    expect(isNoteKey('q')).toBe(false)
    // The list it opens has a search field, which the letter must not land in.
    expect(shouldPreventDefault('device.swap')).toBe(true)
    // Typed into a field it is a letter, and under a dialog it is nothing.
    expect(resolveShortcutAction(event({ key: 'q', code: 'KeyQ', typing: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'q', code: 'KeyQ', overlayOpen: true }))).toBeNull()
    // Quit stays the browser's and the desktop app's.
    expect(resolveShortcutAction(event({ key: 'q', code: 'KeyQ', metaKey: true }))).toBeNull()
  })

  it('takes B for draw mode whatever the computer keyboard does', () => {
    for (const computerKeys of [true, false]) {
      expect(resolveShortcutAction(event({ key: 'b', code: 'KeyB', computerKeys }))).toBe('tool.drawMode')
    }
    expect(resolveShortcutAction(event({ key: 'b', code: 'KeyB', metaKey: true }))).toBeNull()
  })

  it('gives the note letters to shortcuts only while the computer keyboard is off', () => {
    const off = { computerKeys: false }
    expect(resolveShortcutAction(event({ key: 'a', code: 'KeyA', ...off }))).toBe('tool.automationMode')
    expect(resolveShortcutAction(event({ key: 's', code: 'KeyS', ...off }))).toBe('mixer.solo')
    expect(resolveShortcutAction(event({ key: 'w', code: 'KeyW', ...off }))).toBe('view.zoomAll')
    // On, every one of them is a note, and so is each key of the layout.
    for (const { key } of COMPUTER_KEYS) {
      expect(isNoteKey(key)).toBe(true)
      expect(resolveShortcutAction(event({ key, code: `Key${key.toUpperCase()}` })), key).toBeNull()
    }
    // Off, the octave keys do nothing: Live zooms on them, which the app does not do.
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', ...off }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'x', code: 'KeyX', ...off }))).toBeNull()
    // The letters that are no shortcut stay quiet.
    expect(resolveShortcutAction(event({ key: 'd', code: 'KeyD', ...off }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'a', code: 'KeyA', typing: true, ...off }))).toBeNull()
  })

  it('lays the computer keyboard out as Live does', () => {
    expect(COMPUTER_KEYS.filter((entry) => !entry.black).map((entry) => entry.key).join('')).toBe('asdfghjkl')
    expect(COMPUTER_KEYS.filter((entry) => entry.black).map((entry) => entry.key).join('')).toBe('wetyuop')
    // Chromatic from C3: every key a semitone above the last.
    expect(COMPUTER_KEYS.map((entry) => entry.note)).toEqual(
      Array.from({ length: COMPUTER_KEYS.length }, (_, index) => 48 + index),
    )
    expect(isNoteKey('L')).toBe(true)
    for (const key of ['b', 'm', 'r', 'z', 'x', 'q']) expect(isNoteKey(key), key).toBe(false)
  })

  it('nudges on the left and right arrows, unless a control is using them', () => {
    expect(resolveShortcutAction(event({ key: 'ArrowLeft', code: 'ArrowLeft' }))).toBe('nudge.left')
    expect(resolveShortcutAction(event({ key: 'ArrowRight', code: 'ArrowRight' }))).toBe('nudge.right')
    expect(
      resolveShortcutAction(event({ key: 'ArrowLeft', code: 'ArrowLeft', arrowsTaken: true })),
    ).toBeNull()
    expect(resolveShortcutAction(event({ key: 'ArrowRight', code: 'ArrowRight', shiftKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'ArrowRight', code: 'ArrowRight', altKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'ArrowUp', code: 'ArrowUp' }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'ArrowLeft', code: 'ArrowLeft', typing: true }))).toBeNull()
    // The page would scroll sideways otherwise.
    expect(shouldPreventDefault('nudge.left')).toBe(true)
  })

  it('opens the mixer, the settings, the MIDI map and the export where Live has them', () => {
    expect(
      resolveShortcutAction(event({ key: 'µ', code: 'KeyM', metaKey: true, altKey: true })),
    ).toBe('view.mixer')
    expect(
      resolveShortcutAction(event({ key: 'm', code: 'KeyM', ctrlKey: true, altKey: true })),
    ).toBe('view.mixer')
    expect(resolveShortcutAction(event({ key: 'm', code: 'KeyM', metaKey: true }))).toBe('view.midiMap')
    expect(resolveShortcutAction(event({ key: ',', code: 'Comma', metaKey: true }))).toBe('view.settings')
    expect(resolveShortcutAction(event({ key: ',', code: 'Comma', ctrlKey: true }))).toBe('view.settings')
    expect(resolveShortcutAction(event({ key: ',', code: 'Comma' }))).not.toBe('view.settings')
    expect(
      resolveShortcutAction(event({ key: 'R', code: 'KeyR', metaKey: true, shiftKey: true })),
    ).toBe('session.export')
    expect(
      resolveShortcutAction(event({ key: 'R', code: 'KeyR', ctrlKey: true, shiftKey: true })),
    ).toBe('session.export')
    expect(
      resolveShortcutAction(event({ key: '∫', code: 'KeyB', metaKey: true, altKey: true })),
    ).toBe('view.browser')
    expect(
      resolveShortcutAction(event({ key: 'b', code: 'KeyB', ctrlKey: true, altKey: true })),
    ).toBe('view.browser')
    expect(
      resolveShortcutAction(event({ key: '¬', code: 'KeyL', metaKey: true, altKey: true })),
    ).toBe('view.detail')
    expect(
      resolveShortcutAction(event({ key: 'l', code: 'KeyL', ctrlKey: true, altKey: true })),
    ).toBe('view.detail')
    // Mod+L alone stays the loop, and B alone the pencil.
    expect(resolveShortcutAction(event({ key: 'l', code: 'KeyL', metaKey: true }))).toBe('loop.toggle')
    expect(resolveShortcutAction(event({ key: 'b', code: 'KeyB' }))).toBe('tool.drawMode')
    for (const action of ['view.mixer', 'view.browser', 'view.detail', 'view.settings', 'view.midiMap', 'session.export'] as const) {
      // Each is something the browser does too: minimise, its own settings, a hard reload.
      expect(shouldPreventDefault(action), action).toBe(true)
    }
  })

  it('maps Z/X to octave down/up and leaves Mod+Z to undo', () => {
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ' }))).toBe('keyboard.octaveDown')
    expect(resolveShortcutAction(event({ key: 'Z', code: 'KeyZ' }))).toBe('keyboard.octaveDown')
    expect(resolveShortcutAction(event({ key: 'x', code: 'KeyX' }))).toBe('keyboard.octaveUp')
    expect(resolveShortcutAction(event({ key: 'X', code: 'KeyX' }))).toBe('keyboard.octaveUp')
    expect(resolveShortcutAction(event({ key: 'x', code: 'KeyX', ctrlKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', shiftKey: true }))).toBeNull()
  })

  it('maps Mod+Z to undo, Mod+Shift+Z and Ctrl+Y to redo, and Mod+S to save', () => {
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', metaKey: true }))).toBe(
      'history.undo',
    )
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', ctrlKey: true }))).toBe(
      'history.undo',
    )
    expect(
      resolveShortcutAction(event({ key: 'Z', code: 'KeyZ', metaKey: true, shiftKey: true })),
    ).toBe('history.redo')
    expect(resolveShortcutAction(event({ key: 'y', code: 'KeyY', ctrlKey: true }))).toBe(
      'history.redo',
    )
    expect(resolveShortcutAction(event({ key: 's', code: 'KeyS', metaKey: true }))).toBe(
      'session.save',
    )
    expect(
      resolveShortcutAction(event({ key: 'S', code: 'KeyS', metaKey: true, shiftKey: true })),
    ).toBe('session.saveAs')
    // New, Open and Save are where Live has them.
    expect(resolveShortcutAction(event({ key: 'n', code: 'KeyN', metaKey: true }))).toBe(
      'session.new',
    )
    expect(resolveShortcutAction(event({ key: 'o', code: 'KeyO', ctrlKey: true }))).toBe(
      'session.open',
    )
    // A bare N is the computer keyboard's switch, not a new session.
    expect(resolveShortcutAction(event({ key: 'n', code: 'KeyN' }))).toBe('keyboard.toggle')
    // Bare S and Y stay with the synth keys, and a text field keeps its own undo.
    expect(resolveShortcutAction(event({ key: 's', code: 'KeyS' }))).toBeNull()
    expect(
      resolveShortcutAction(event({ key: 'z', code: 'KeyZ', metaKey: true, typing: true })),
    ).toBeNull()
    for (const action of [
      'history.undo',
      'history.redo',
      'session.new',
      'session.open',
      'session.save',
      'session.saveAs',
    ] as const) {
      expect(shouldPreventDefault(action)).toBe(true)
    }
  })

  it('maps Mod+Shift+F and Alt+Shift+F to view.follow, and leaves Mod+F the filter', () => {
    expect(resolveShortcutAction(event({ key: 'F', code: 'KeyF', ctrlKey: true, shiftKey: true }))).toBe('view.follow')
    expect(resolveShortcutAction(event({ key: 'F', code: 'KeyF', metaKey: true, shiftKey: true }))).toBe('view.follow')
    expect(resolveShortcutAction(event({ key: 'Ï', code: 'KeyF', altKey: true, shiftKey: true }))).toBe('view.follow')
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF', ctrlKey: true }))).toBe('browser.focusFilter')
    // Bare F stays the synth's while the computer keyboard is on.
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF' }))).toBeNull()
  })

  it('maps Shift+F to view.fullScreen always, and bare F only with the computer keyboard off', () => {
    for (const computerKeys of [true, false]) {
      expect(resolveShortcutAction(event({ key: 'F', code: 'KeyF', shiftKey: true, computerKeys }))).toBe('view.fullScreen')
    }
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF', computerKeys: false }))).toBe('view.fullScreen')
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF', computerKeys: true }))).toBeNull()
    // In a field of text the letter is typed.
    expect(resolveShortcutAction(event({ key: 'F', code: 'KeyF', shiftKey: true, typing: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF', computerKeys: false, typing: true }))).toBeNull()
    // While a sheet or the list is open only Escape acts.
    expect(resolveShortcutAction(event({ key: 'F', code: 'KeyF', shiftKey: true, overlayOpen: true }))).toBeNull()
    // The browser's own full screen is left to it: a second press has to reach the page.
    expect(shouldPreventDefault('view.fullScreen')).toBe(false)
    expect(shortcutKeys('view.fullScreen')).toBe('Shift+F')
  })

  it('maps Shift+P to view.perform always, and leaves a bare P the note it is', () => {
    for (const computerKeys of [true, false]) {
      expect(resolveShortcutAction(event({ key: 'P', code: 'KeyP', shiftKey: true, computerKeys }))).toBe('view.perform')
    }
    expect(resolveShortcutAction(event({ key: 'p', code: 'KeyP', computerKeys: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'p', code: 'KeyP', computerKeys: false }))).not.toBe('view.perform')
    // With Mod or Alt it is somebody else's: the browser's print, a letter of another layout.
    expect(resolveShortcutAction(event({ key: 'P', code: 'KeyP', shiftKey: true, metaKey: true }))).not.toBe('view.perform')
    expect(resolveShortcutAction(event({ key: 'P', code: 'KeyP', shiftKey: true, ctrlKey: true }))).not.toBe('view.perform')
    expect(resolveShortcutAction(event({ key: 'P', code: 'KeyP', shiftKey: true, altKey: true }))).not.toBe('view.perform')
    // In a field of text the letter is typed, and while a sheet or the list is open only Escape acts.
    expect(resolveShortcutAction(event({ key: 'P', code: 'KeyP', shiftKey: true, typing: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'P', code: 'KeyP', shiftKey: true, overlayOpen: true }))).toBeNull()
    expect(shouldPreventDefault('view.perform')).toBe(false)
    expect(shortcutKeys('view.perform')).toBe('Shift+P')
  })

  it('zooms the timeline on + and -, shifted or not, and on the numpad', () => {
    expect(resolveShortcutAction(event({ key: '=', code: 'Equal' }))).toBe('view.zoomIn')
    expect(resolveShortcutAction(event({ key: '+', code: 'Equal', shiftKey: true }))).toBe('view.zoomIn')
    expect(resolveShortcutAction(event({ key: '+', code: 'NumpadAdd' }))).toBe('view.zoomIn')
    expect(resolveShortcutAction(event({ key: '-', code: 'Minus' }))).toBe('view.zoomOut')
    expect(resolveShortcutAction(event({ key: '-', code: 'NumpadSubtract' }))).toBe('view.zoomOut')
    // The browser's own page zoom is left alone.
    expect(resolveShortcutAction(event({ key: '=', code: 'Equal', ctrlKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '-', code: 'Minus', metaKey: true }))).toBeNull()
    // A + that sits on a bracket (as on a German keyboard) stays the chords'.
    expect(resolveShortcutAction(event({ key: '+', code: 'BracketRight' }))).toBe('chord.nudgeUp')
    expect(shouldPreventDefault('view.follow')).toBe(true)
    expect(shouldPreventDefault('view.zoomIn')).toBe(false)
  })

  it('maps Mod+F to browser.focusFilter on both Cmd and Ctrl', () => {
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF', metaKey: true }))).toBe(
      'browser.focusFilter',
    )
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF', ctrlKey: true }))).toBe(
      'browser.focusFilter',
    )
  })

  it('maps ? and Shift+/ to view.info, as Live shows and hides its Info View', () => {
    expect(resolveShortcutAction(event({ key: '?', code: 'Slash', shiftKey: true }))).toBe('view.info')
    expect(resolveShortcutAction(event({ key: '?', code: 'Slash' }))).toBe('view.info')
    expect(resolveShortcutAction(event({ key: '?', code: 'Slash', shiftKey: true, typing: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '?', code: 'Slash', shiftKey: true, overlayOpen: true }))).toBeNull()
  })

  it('leaves Ctrl and Cmd held together alone: the pair is no Mod, and on a Mac Ctrl+Cmd+F is the window’s full screen', () => {
    const both = { metaKey: true, ctrlKey: true }
    expect(resolveShortcutAction(event({ ...both, key: 'f', code: 'KeyF' }))).toBeNull()
    // Nor any other key Mod has: with something selected and something copied, in a list, in a field, or on the page.
    const about = { strokeSelected: true, markerSelected: true, strokeCopied: true }
    const taken: string[] = []
    for (const letter of 'abcdefghijklmnopqrstuvwxyz') {
      for (const held of [{}, { shiftKey: true }, { altKey: true }, { shiftKey: true, altKey: true }]) {
        for (const where of [{}, { typing: true }, { typing: true, textEntry: false }]) {
          const pressed = event({ ...both, ...about, ...held, ...where, key: letter, code: `Key${letter.toUpperCase()}` })
          const action = resolveShortcutAction(pressed)
          if (action !== null) taken.push(`${letter}: ${action}`)
        }
      }
    }
    expect(taken).toEqual([])
    expect(resolveShortcutAction(event({ ...both, key: ',', code: 'Comma' }))).toBeNull()
    expect(resolveShortcutAction(event({ ...both, key: '/', code: 'Slash' }))).toBeNull()
    // Each of the two alone is Mod, as before, and Escape closes whatever is held with it.
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF', metaKey: true }))).toBe('browser.focusFilter')
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF', ctrlKey: true }))).toBe('browser.focusFilter')
    expect(resolveShortcutAction(event({ ...both, key: 'Escape', code: 'Escape' }))).toBe('overlay.dismiss')
  })

  it('maps Mod+/ to overlay.shortcuts, the app\'s own key for the sheet', () => {
    expect(resolveShortcutAction(event({ key: '/', code: 'Slash', metaKey: true }))).toBe('overlay.shortcuts')
    expect(resolveShortcutAction(event({ key: '/', code: 'Slash', ctrlKey: true }))).toBe('overlay.shortcuts')
    expect(resolveShortcutAction(event({ key: '/', code: 'Slash' }))).not.toBe('overlay.shortcuts')
    expect(resolveShortcutAction(event({ key: '?', code: 'Slash', ctrlKey: true, shiftKey: true }))).not.toBe(
      'overlay.shortcuts',
    )
    // German and the layouts like it type "/" on Shift+7.
    expect(resolveShortcutAction(event({ key: '/', code: 'Digit7', ctrlKey: true, shiftKey: true }))).toBe(
      'overlay.shortcuts',
    )
  })

  it('leaves Mod+- to the browser on a layout that has the minus where the slash is on a US board', () => {
    // German, the Nordic ones, Italian, Spanish: the key right of the full stop types "-", and Mod with it zooms the page out.
    expect(resolveShortcutAction(event({ key: '-', code: 'Slash', ctrlKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '-', code: 'Slash', metaKey: true }))).toBeNull()
    // A key there that the browser has no use for still opens the sheet by its place.
    expect(resolveShortcutAction(event({ key: '.', code: 'Slash', ctrlKey: true }))).toBe('overlay.shortcuts')
  })

  it('suppresses shortcuts while typing except Escape', () => {
    expect(resolveShortcutAction(event({ key: ' ', code: 'Space', typing: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'l', code: 'KeyL', typing: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', typing: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'x', code: 'KeyX', typing: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'Escape', typing: true }))).toBe('overlay.dismiss')
  })

  it('suppresses shortcuts while overlay is open except Escape', () => {
    expect(resolveShortcutAction(event({ key: ' ', code: 'Space', overlayOpen: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'l', code: 'KeyL', overlayOpen: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'Home', code: 'Home', overlayOpen: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '?', code: 'Slash', overlayOpen: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', overlayOpen: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'x', code: 'KeyX', overlayOpen: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'Escape', overlayOpen: true }))).toBe('overlay.dismiss')
  })

  it('ignores key repeat, except for undo and redo and the nudge, which step on while their keys are held', () => {
    expect(resolveShortcutAction(event({ key: ' ', code: 'Space', repeat: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'ArrowLeft', code: 'ArrowLeft', repeat: true }))).toBe('nudge.left')
    expect(resolveShortcutAction(event({ key: 'ArrowRight', code: 'ArrowRight', repeat: true }))).toBe('nudge.right')
    expect(resolveShortcutAction(event({ key: 'Escape', repeat: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'd', code: 'KeyD', metaKey: true, repeat: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', metaKey: true, repeat: true }))).toBe(
      'history.undo',
    )
    expect(
      resolveShortcutAction(event({ key: 'Z', code: 'KeyZ', ctrlKey: true, shiftKey: true, repeat: true })),
    ).toBe('history.redo')
    expect(resolveShortcutAction(event({ key: 'y', code: 'KeyY', ctrlKey: true, repeat: true }))).toBe(
      'history.redo',
    )
    // Held with the computer keyboard on, bare Z does not run down the octaves.
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', repeat: true }))).toBeNull()
  })

  it('keeps undo and redo on their keys in a list, which has no undo of its own, and leaves a text field its own', () => {
    const list = { typing: true, textEntry: false }
    const field = { typing: true, textEntry: true }
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', metaKey: true, ...list }))).toBe('history.undo')
    expect(resolveShortcutAction(event({ key: 'Z', code: 'KeyZ', ctrlKey: true, shiftKey: true, ...list }))).toBe(
      'history.redo',
    )
    expect(resolveShortcutAction(event({ key: 'y', code: 'KeyY', ctrlKey: true, ...list }))).toBe('history.redo')
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', metaKey: true, ...field }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'Z', code: 'KeyZ', metaKey: true, shiftKey: true, ...field }))).toBeNull()
    // A typing target that does not say is taken to hold text.
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', ctrlKey: true, typing: true }))).toBeNull()
    // Nothing else gets through to the list: its letters pick a row, its arrows move through it.
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', ...list }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'd', code: 'KeyD', metaKey: true, ...list }))).toBeNull()
    expect(resolveShortcutAction(event({ key: ' ', code: 'Space', ...list }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'z', code: 'KeyZ', metaKey: true, altKey: true, ...list }))).toBeNull()
    // Under an open overlay undo waits, in a list as anywhere.
    expect(
      resolveShortcutAction(event({ key: 'z', code: 'KeyZ', metaKey: true, overlayOpen: true, ...list })),
    ).toBeNull()
  })

  it('maps Mod+C, Mod+X and Mod+V to the selected stroke, and leaves them the browser’s without one', () => {
    const copy = { key: 'c', code: 'KeyC', metaKey: true }
    const cut = { key: 'x', code: 'KeyX', ctrlKey: true }
    const paste = { key: 'v', code: 'KeyV', metaKey: true }
    expect(resolveShortcutAction(event({ ...copy, strokeSelected: true }))).toBe('stroke.copy')
    expect(resolveShortcutAction(event({ ...cut, strokeSelected: true }))).toBe('stroke.cut')
    expect(resolveShortcutAction(event({ ...paste, strokeCopied: true }))).toBe('stroke.paste')
    // No stroke to copy, none copied: the keys do what the browser does with them.
    expect(resolveShortcutAction(event(copy))).toBeNull()
    expect(resolveShortcutAction(event(cut))).toBeNull()
    expect(resolveShortcutAction(event(paste))).toBeNull()
    expect(resolveShortcutAction(event({ ...paste, strokeSelected: true }))).toBeNull()
    // Text selected on the page is what Copy and Cut are about; Paste still lays the stroke down.
    expect(resolveShortcutAction(event({ ...copy, strokeSelected: true, textSelected: true }))).toBeNull()
    expect(resolveShortcutAction(event({ ...cut, strokeSelected: true, textSelected: true }))).toBeNull()
    expect(resolveShortcutAction(event({ ...paste, strokeCopied: true, textSelected: true }))).toBe('stroke.paste')
    // A text field keeps all three, and a held key acts once.
    for (const keys of [copy, cut, paste]) {
      const ready = { strokeSelected: true, strokeCopied: true }
      expect(resolveShortcutAction(event({ ...keys, ...ready, typing: true }))).toBeNull()
      expect(resolveShortcutAction(event({ ...keys, ...ready, repeat: true }))).toBeNull()
      expect(resolveShortcutAction(event({ ...keys, ...ready, overlayOpen: true }))).toBeNull()
    }
    // Mod+Shift+C is still Keep, with or without a stroke selected.
    expect(resolveShortcutAction(event({ ...copy, shiftKey: true, strokeSelected: true }))).toBe('transport.keep')
    // Bare X and Z are the octave keys, a stroke selected or not.
    expect(resolveShortcutAction(event({ key: 'x', code: 'KeyX', strokeSelected: true }))).toBe('keyboard.octaveUp')
    for (const action of ['stroke.copy', 'stroke.cut', 'stroke.paste'] as const) {
      expect(shouldPreventDefault(action)).toBe(true)
      expect(shortcutKeys(action)).toMatch(/^Mod\+[CXV]$/)
    }
  })

  it('maps Mod+A to every stroke and Mod+J to merging the selected ones, as Live selects all and consolidates', () => {
    const all = { key: 'a', code: 'KeyA', metaKey: true }
    const merge = { key: 'j', code: 'KeyJ', ctrlKey: true }
    expect(resolveShortcutAction(event(all))).toBe('stroke.selectAll')
    expect(resolveShortcutAction(event({ ...all, strokeSelected: true }))).toBe('stroke.selectAll')
    expect(resolveShortcutAction(event({ ...merge, strokeSelected: true }))).toBe('stroke.merge')
    // Nothing selected, nothing to merge: the key is the browser's.
    expect(resolveShortcutAction(event(merge))).toBeNull()
    // Text selected on the page is what Select All goes on from.
    expect(resolveShortcutAction(event({ ...all, textSelected: true }))).toBeNull()
    // A text field keeps both, and a held key acts once.
    for (const keys of [all, merge]) {
      expect(resolveShortcutAction(event({ ...keys, strokeSelected: true, typing: true }))).toBeNull()
      expect(resolveShortcutAction(event({ ...keys, strokeSelected: true, repeat: true }))).toBeNull()
      expect(resolveShortcutAction(event({ ...keys, strokeSelected: true, overlayOpen: true }))).toBeNull()
    }
    // Bare A and J are notes of the computer keyboard, a stroke selected or not.
    expect(resolveShortcutAction(event({ key: 'j', code: 'KeyJ', strokeSelected: true }))).not.toBe('stroke.merge')
    expect(resolveShortcutAction(event({ key: 'a', code: 'KeyA' }))).not.toBe('stroke.selectAll')
    // The browser would select the whole page, or open its downloads.
    for (const action of ['stroke.selectAll', 'stroke.merge'] as const) expect(shouldPreventDefault(action)).toBe(true)
    expect(shortcutKeys('stroke.selectAll')).toBe('Mod+A')
    expect(shortcutKeys('stroke.merge')).toBe('Mod+J')
  })

  it('maps Mod+E to Split at the playhead, with a stroke selected or with none, as Live splits a clip', () => {
    const split = { key: 'e', code: 'KeyE', metaKey: true }
    // With none selected it is every stroke under the playhead: the key is the app's either way.
    expect(resolveShortcutAction(event(split))).toBe('stroke.split')
    expect(resolveShortcutAction(event({ ...split, strokeSelected: true }))).toBe('stroke.split')
    expect(resolveShortcutAction(event({ key: 'e', code: 'KeyE', ctrlKey: true }))).toBe('stroke.split')
    // Text selected on the page is what a Mac's Cmd+E takes to its search.
    expect(resolveShortcutAction(event({ ...split, textSelected: true }))).toBeNull()
    // A text field keeps it, an open overlay too, and a held key cuts once.
    for (const held of [{ typing: true }, { overlayOpen: true }, { repeat: true }]) {
      expect(resolveShortcutAction(event({ ...split, strokeSelected: true, ...held })), Object.keys(held)[0]).toBeNull()
    }
    // With Shift or Alt it is not Split.
    expect(resolveShortcutAction(event({ ...split, shiftKey: true }))).not.toBe('stroke.split')
    expect(resolveShortcutAction(event({ ...split, altKey: true }))).not.toBe('stroke.split')
    // A bare E is a note of the computer keyboard.
    expect(resolveShortcutAction(event({ key: 'e', code: 'KeyE', strokeSelected: true }))).not.toBe('stroke.split')
    // The browser would put its address bar's search there.
    expect(shouldPreventDefault('stroke.split')).toBe(true)
    expect(shortcutKeys('stroke.split')).toBe('Mod+E')
  })

  it('maps Mod+Shift+J to Crop only while a part is selected, as Live crops a clip to its selection', () => {
    const crop = { key: 'J', code: 'KeyJ', metaKey: true, shiftKey: true }
    expect(resolveShortcutAction(event({ ...crop, strokeSelected: true, rangeSelected: true }))).toBe('stroke.crop')
    expect(resolveShortcutAction(event({ key: 'J', code: 'KeyJ', ctrlKey: true, shiftKey: true, rangeSelected: true }))).toBe('stroke.crop')
    // With no part selected the key is the browser's: its downloads, or its console.
    expect(resolveShortcutAction(event({ ...crop, strokeSelected: true }))).toBeNull()
    expect(resolveShortcutAction(event(crop))).toBeNull()
    // Without Shift it is Merge, part or no part.
    expect(resolveShortcutAction(event({ key: 'j', code: 'KeyJ', metaKey: true, strokeSelected: true, rangeSelected: true }))).toBe('stroke.merge')
    for (const held of [{ typing: true }, { overlayOpen: true }, { repeat: true }]) {
      expect(resolveShortcutAction(event({ ...crop, rangeSelected: true, ...held })), Object.keys(held)[0]).toBeNull()
    }
    expect(shouldPreventDefault('stroke.crop')).toBe(true)
    expect(shortcutKeys('stroke.crop')).toBe('Mod+Shift+J')
  })

  it('maps Shift and an arrow to the end of the selected part, and to nothing without one', () => {
    const left = { key: 'ArrowLeft', code: 'ArrowLeft', shiftKey: true }
    const right = { key: 'ArrowRight', code: 'ArrowRight', shiftKey: true }
    expect(resolveShortcutAction(event({ ...left, strokeSelected: true, rangeSelected: true }))).toBe('range.shorter')
    expect(resolveShortcutAction(event({ ...right, strokeSelected: true, rangeSelected: true }))).toBe('range.longer')
    // Held, the end walks on.
    expect(resolveShortcutAction(event({ ...right, rangeSelected: true, repeat: true }))).toBe('range.longer')
    // With no part selected they are nobody's: a stroke is not nudged by them.
    expect(resolveShortcutAction(event({ ...left, strokeSelected: true }))).toBeNull()
    expect(resolveShortcutAction(event({ ...right, strokeSelected: true }))).toBeNull()
    // A text field keeps them for its own selection, and so does a control that takes the arrows.
    expect(resolveShortcutAction(event({ ...left, rangeSelected: true, typing: true }))).toBeNull()
    expect(resolveShortcutAction(event({ ...left, rangeSelected: true, arrowsTaken: true }))).toBeNull()
    // With the platform key as well they are not the part's.
    expect(resolveShortcutAction(event({ ...left, rangeSelected: true, metaKey: true }))).not.toBe('range.shorter')
    // Without Shift the arrows nudge, part or no part.
    expect(resolveShortcutAction(event({ key: 'ArrowLeft', code: 'ArrowLeft', strokeSelected: true, rangeSelected: true }))).toBe('nudge.left')
    for (const action of ['range.shorter', 'range.longer'] as const) expect(shouldPreventDefault(action)).toBe(true)
    expect(shortcutKeys('range.longer')).toBe('Shift+→')
  })

  it('lists the part with the editing keys: how it is selected, stretched, cropped and carried', () => {
    const editing = SHORTCUT_SECTIONS.find((section) => section.entries.some((entry) => entry.keys === 'Mod+J'))
    const keys = editing?.entries.map((each) => each.keys) ?? []
    for (const each of ['Drag from the open field', 'Shift+drag along a stroke', 'Shift+← / Shift+→', 'Mod+Shift+J', 'Drag a selected part']) {
      expect(keys, each).toContain(each)
    }
    expect(editing?.entries.find((each) => each.keys === 'Mod+Shift+J')?.description).toMatch(/^With a part selected: Crop\./)
    expect(editing?.entries.find((each) => each.keys === 'Mod+C')?.description).toBe('Copy the selected strokes, or the selected part')
  })

  it('lists Split with the editing keys, beside Merge', () => {
    const editing = SHORTCUT_SECTIONS.find((section) => section.entries.some((entry) => entry.keys === 'Mod+J'))
    const entry = editing?.entries.find((each) => each.keys === 'Mod+E')
    expect(entry?.description).toMatch(/split/i)
    expect(entry?.description).toMatch(/playhead/)
  })

  it('lists Shift and a click, Select All and Merge with the editing keys', () => {
    const editing = SHORTCUT_SECTIONS.find((section) => section.entries.some((entry) => entry.keys === 'Mod+J'))
    expect(editing?.entries.find((entry) => entry.keys === 'Shift+click a stroke')?.description).toMatch(/add the stroke to the selection/)
    expect(editing?.entries.find((entry) => entry.keys === 'Mod+A')?.description).toMatch(/every stroke/i)
    expect(editing?.entries.find((entry) => entry.keys === 'Mod+J')?.description).toMatch(/merge/i)
  })

  it('maps the digits 1-5 to the paint tools', () => {
    expect(resolveShortcutAction(event({ key: '1', code: 'Digit1' }))).toBe('tool.select')
    expect(resolveShortcutAction(event({ key: '2', code: 'Digit2' }))).toBe('tool.paint')
    expect(resolveShortcutAction(event({ key: '3', code: 'Digit3' }))).toBe('tool.erase')
    expect(resolveShortcutAction(event({ key: '4', code: 'Digit4' }))).toBe('tool.automate')
    expect(resolveShortcutAction(event({ key: '5', code: 'Digit5' }))).toBe('tool.sketch')
    expect(resolveShortcutAction(event({ key: '6', code: 'Digit6' }))).toBeNull()
  })

  it('reads the digit row by position, whatever the layout prints on it', () => {
    // AZERTY: the unshifted second digit key types "é".
    expect(resolveShortcutAction(event({ key: 'é', code: 'Digit2' }))).toBe('tool.paint')
  })

  it('maps 0 to stroke.mute and Delete / Backspace to stroke.delete', () => {
    expect(resolveShortcutAction(event({ key: '0', code: 'Digit0' }))).toBe('stroke.mute')
    expect(resolveShortcutAction(event({ key: 'Delete', code: 'Delete' }))).toBe('stroke.delete')
    expect(resolveShortcutAction(event({ key: 'Backspace', code: 'Backspace' }))).toBe(
      'stroke.delete',
    )
  })

  it('puts a knob back to its default on Delete while the keys are on it, as Live does, and leaves the stroke', () => {
    for (const key of ['Delete', 'Backspace']) {
      expect(resolveShortcutAction(event({ key, code: key, onSlider: true }))).toBe('control.reset')
      // Whatever is selected on the field: the key is the knob's.
      expect(resolveShortcutAction(event({ key, code: key, onSlider: true, strokeSelected: true }))).toBe('control.reset')
      expect(resolveShortcutAction(event({ key, code: key, onSlider: true, markerSelected: true }))).toBe('control.reset')
      // One press, one way back; and a modifier makes it another key.
      expect(resolveShortcutAction(event({ key, code: key, onSlider: true, repeat: true }))).toBeNull()
      expect(resolveShortcutAction(event({ key, code: key, onSlider: true, shiftKey: true }))).toBeNull()
      expect(resolveShortcutAction(event({ key, code: key, onSlider: true, metaKey: true }))).toBeNull()
      expect(resolveShortcutAction(event({ key, code: key, onSlider: true, overlayOpen: true }))).toBeNull()
      expect(resolveShortcutAction(event({ key, code: key, onSlider: false }))).toBe('stroke.delete')
    }
    expect(shortcutKeys('control.reset')).toBe('Delete')
    expect(shouldPreventDefault('control.reset')).toBe(false)
    expect(SHORTCUT_HELP.find((help) => help.keys === 'Delete, on a knob or fader')?.own).toBeUndefined()
  })

  it('takes the number pad’s Del for Delete while Num Lock is off, as it takes the pad’s Home', () => {
    // With Num Lock off the pad's point is Delete and its 7 is Home: the key says so, the place does not.
    const padDel = { key: 'Delete', code: 'NumpadDecimal' }
    expect(resolveShortcutAction(event({ key: 'Home', code: 'Numpad7' }))).toBe('transport.home')
    expect(resolveShortcutAction(event(padDel))).toBe('stroke.delete')
    expect(resolveShortcutAction(event({ ...padDel, onSlider: true }))).toBe('control.reset')
    // The same key as the other Delete: once a press, bare, and a field's own while typing.
    for (const blocked of [{ repeat: true }, { typing: true }, { overlayOpen: true }, { shiftKey: true }, { ctrlKey: true }]) {
      expect(resolveShortcutAction(event({ ...padDel, ...blocked }))).toBeNull()
    }
    // With Num Lock on it types the point, and is no key of the app's.
    expect(resolveShortcutAction(event({ key: '.', code: 'NumpadDecimal' }))).toBeNull()
    expect(resolveShortcutAction(event({ key: ',', code: 'NumpadDecimal' }))).toBeNull()
  })

  it('swaps the chord that plays with the brackets and the shifted digits', () => {
    expect(resolveShortcutAction(event({ key: '[', code: 'BracketLeft' }))).toBe('chord.nudgeDown')
    expect(resolveShortcutAction(event({ key: ']', code: 'BracketRight' }))).toBe('chord.nudgeUp')
    expect(resolveShortcutAction(event({ key: '{', code: 'BracketLeft', shiftKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '[', code: 'BracketLeft', metaKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '[', code: 'BracketLeft', typing: true }))).toBeNull()
    // Whatever the layout prints on a shifted digit, the key's place names the chord.
    const picks = ['!', '@', '#', '$', '%', '^', '&'].map((key, index) =>
      resolveShortcutAction(event({ key, code: `Digit${index + 1}`, shiftKey: true })),
    )
    expect(picks).toEqual([0, 1, 2, 3, 4, 5, 6].map((degree) => `chord.pick.${degree}`))
    for (const [degree, action] of picks.entries()) {
      if (!action || !isChordPick(action)) throw new Error(`no pick for ${degree}`)
      expect(chordPickDegree(action)).toBe(degree)
      expect(shouldPreventDefault(action)).toBe(true)
    }
    expect(isChordPick('chord.nudgeUp')).toBe(false)
    expect(shouldPreventDefault('chord.nudgeUp')).toBe(true)
    expect(resolveShortcutAction(event({ key: '*', code: 'Digit8', shiftKey: true }))).toBeNull()
    // The tools keep the bare digits.
    expect(resolveShortcutAction(event({ key: '1', code: 'Digit1' }))).toBe('tool.select')
  })

  it('leaves modified digits and delete keys to the browser', () => {
    expect(resolveShortcutAction(event({ key: '(', code: 'Digit9', shiftKey: true }))).toBeNull()
    expect(
      resolveShortcutAction(event({ key: '!', code: 'Digit1', shiftKey: true, altKey: true })),
    ).toBeNull()
    expect(resolveShortcutAction(event({ key: '1', code: 'Digit1', metaKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '2', code: 'Digit2', ctrlKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '3', code: 'Digit3', altKey: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '0', code: 'Digit0', metaKey: true }))).toBeNull()
    expect(
      resolveShortcutAction(event({ key: 'Backspace', code: 'Backspace', metaKey: true })),
    ).toBeNull()
    expect(
      resolveShortcutAction(event({ key: 'Delete', code: 'Delete', shiftKey: true })),
    ).toBeNull()
  })

  it('maps Mod+1 to Mod+4 to the grid while the piece has one, on Cmd and on Ctrl', () => {
    const keys = [
      ['1', 'Digit1', 'grid.narrow'],
      ['2', 'Digit2', 'grid.widen'],
      ['3', 'Digit3', 'grid.triplet'],
      ['4', 'Digit4', 'grid.snap'],
    ] as const
    for (const [key, code, action] of keys) {
      expect(resolveShortcutAction(event({ key, code, metaKey: true, gridShown: true })), code).toBe(action)
      expect(resolveShortcutAction(event({ key, code, ctrlKey: true, gridShown: true })), code).toBe(action)
      // Whatever the computer keyboard does: a figure is no note.
      expect(resolveShortcutAction(event({ key, code, ctrlKey: true, gridShown: true, computerKeys: false })), code).toBe(action)
    }
    // The next figure along is nobody's, and the number pad's are not the row's.
    expect(resolveShortcutAction(event({ key: '5', code: 'Digit5', metaKey: true, gridShown: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '0', code: 'Digit0', metaKey: true, gridShown: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: '1', code: 'Numpad1', metaKey: true, gridShown: true }))).toBeNull()
    // Bare, the same keys are still the tools.
    expect(resolveShortcutAction(event({ key: '1', code: 'Digit1', gridShown: true }))).toBe('tool.select')
    expect(resolveShortcutAction(event({ key: '4', code: 'Digit4', gridShown: true }))).toBe('tool.automate')
  })

  it('reads the grid keys by position, whatever the layout prints on the digit row', () => {
    // A French board types these on the row unshifted.
    expect(resolveShortcutAction(event({ key: '&', code: 'Digit1', ctrlKey: true, gridShown: true }))).toBe('grid.narrow')
    expect(resolveShortcutAction(event({ key: 'é', code: 'Digit2', ctrlKey: true, gridShown: true }))).toBe('grid.widen')
    expect(resolveShortcutAction(event({ key: '"', code: 'Digit3', metaKey: true, gridShown: true }))).toBe('grid.triplet')
    expect(resolveShortcutAction(event({ key: "'", code: 'Digit4', metaKey: true, gridShown: true }))).toBe('grid.snap')
  })

  it('leaves Mod+1 to Mod+4 the browser\'s in a piece read by time, which has no grid', () => {
    for (const code of ['Digit1', 'Digit2', 'Digit3', 'Digit4']) {
      const key = code.slice(-1)
      expect(resolveShortcutAction(event({ key, code, metaKey: true })), code).toBeNull()
      expect(resolveShortcutAction(event({ key, code, ctrlKey: true, gridShown: false })), code).toBeNull()
    }
  })

  it('takes Mod+U for Quantize with a stroke selected in a piece read by BPM, and leaves it the browser\'s otherwise', () => {
    const press = { key: 'u', code: 'KeyU' }
    expect(resolveShortcutAction(event({ ...press, metaKey: true, strokeSelected: true, gridShown: true }))).toBe('stroke.quantize')
    expect(resolveShortcutAction(event({ ...press, ctrlKey: true, strokeSelected: true, gridShown: true }))).toBe('stroke.quantize')
    // A piece read by time has no grid to put a stroke on, and with no stroke there is nothing to put.
    expect(resolveShortcutAction(event({ ...press, metaKey: true, strokeSelected: true }))).toBeNull()
    expect(resolveShortcutAction(event({ ...press, ctrlKey: true, strokeSelected: true, gridShown: false }))).toBeNull()
    expect(resolveShortcutAction(event({ ...press, metaKey: true, gridShown: true }))).toBeNull()
  })

  it('keeps the grid keys to Mod alone, and out of text fields, lists and from under the overlay', () => {
    for (const code of ['Digit1', 'Digit2', 'Digit3', 'Digit4']) {
      const press = { key: code.slice(-1), code, gridShown: true }
      // With Shift or Alt they are other keys: Shift and a figure names a chord, bare.
      expect(resolveShortcutAction(event({ ...press, metaKey: true, shiftKey: true })), code).toBeNull()
      expect(resolveShortcutAction(event({ ...press, ctrlKey: true, shiftKey: true })), code).toBeNull()
      expect(resolveShortcutAction(event({ ...press, metaKey: true, altKey: true })), code).toBeNull()
      expect(resolveShortcutAction(event({ ...press, ctrlKey: true, altKey: true })), code).toBeNull()
      expect(resolveShortcutAction(event({ ...press, altKey: true })), code).toBeNull()
      // Ctrl and Cmd together are neither platform's Mod.
      expect(resolveShortcutAction(event({ ...press, metaKey: true, ctrlKey: true })), code).toBeNull()
      // A field of text keeps every key, and so does a list: only undo and redo reach the page from one.
      expect(resolveShortcutAction(event({ ...press, metaKey: true, typing: true })), code).toBeNull()
      expect(resolveShortcutAction(event({ ...press, ctrlKey: true, typing: true, textEntry: true })), code).toBeNull()
      expect(resolveShortcutAction(event({ ...press, ctrlKey: true, typing: true, textEntry: false })), code).toBeNull()
      expect(resolveShortcutAction(event({ ...press, metaKey: true, overlayOpen: true })), code).toBeNull()
      // Held, the grid does not run on down its steps.
      expect(resolveShortcutAction(event({ ...press, metaKey: true, repeat: true })), code).toBeNull()
    }
  })

  it('maps Mod+D to stroke.duplicate and leaves bare D to the synth', () => {
    expect(resolveShortcutAction(event({ key: 'd', code: 'KeyD', metaKey: true }))).toBe(
      'stroke.duplicate',
    )
    expect(resolveShortcutAction(event({ key: 'd', code: 'KeyD', ctrlKey: true }))).toBe(
      'stroke.duplicate',
    )
    expect(resolveShortcutAction(event({ key: 'd', code: 'KeyD' }))).toBeNull()
    // With Shift it is the loop that is duplicated, a stroke selected or not.
    expect(
      resolveShortcutAction(event({ key: 'D', code: 'KeyD', metaKey: true, shiftKey: true })),
    ).toBe('loop.duplicate')
    expect(
      resolveShortcutAction(event({ key: 'D', code: 'KeyD', ctrlKey: true, shiftKey: true })),
    ).toBe('loop.duplicate')
    expect(
      resolveShortcutAction(event({ key: 'd', code: 'KeyD', ctrlKey: true, altKey: true })),
    ).toBeNull()
  })

  it('keeps the tool and stroke keys out of text fields and from under the overlay', () => {
    for (const blocked of [{ typing: true }, { overlayOpen: true }, { repeat: true }]) {
      expect(resolveShortcutAction(event({ key: '2', code: 'Digit2', ...blocked }))).toBeNull()
      expect(resolveShortcutAction(event({ key: '0', code: 'Digit0', ...blocked }))).toBeNull()
      expect(
        resolveShortcutAction(event({ key: 'Backspace', code: 'Backspace', ...blocked })),
      ).toBeNull()
      expect(resolveShortcutAction(event({ key: 'Delete', code: 'Delete', ...blocked }))).toBeNull()
      expect(
        resolveShortcutAction(event({ key: 'd', code: 'KeyD', metaKey: true, ...blocked })),
      ).toBeNull()
    }
  })
})

describe('shouldPreventDefault', () => {
  it('prevents default for Space actions', () => {
    expect(shouldPreventDefault('transport.spaceStop')).toBe(true)
    expect(shouldPreventDefault('transport.continue')).toBe(true)
  })

  it('prevents default for octave actions', () => {
    expect(shouldPreventDefault('keyboard.octaveDown')).toBe(true)
    expect(shouldPreventDefault('keyboard.octaveUp')).toBe(true)
  })

  it('prevents default for Mod+D, which the browser would take as a bookmark', () => {
    expect(shouldPreventDefault('stroke.duplicate')).toBe(true)
  })

  it('prevents default for the grid keys, which the browser would take as a tab', () => {
    for (const action of ['grid.narrow', 'grid.widen', 'grid.triplet', 'grid.snap'] as const) {
      expect(shouldPreventDefault(action), action).toBe(true)
    }
  })

  it('prevents default for Mod+U, which some browsers take as the page’s source', () => {
    expect(shouldPreventDefault('stroke.quantize')).toBe(true)
  })

  it('leaves the tool and stroke keys their default', () => {
    for (const action of [
      'view.info',
      'tool.select',
      'tool.paint',
      'tool.erase',
      'tool.automate',
      'tool.sketch',
      'tool.drawMode',
      'tool.automationMode',
      'stroke.delete',
      'stroke.mute',
      'stroke.reverse',
      'stroke.vary',
      'mixer.solo',
      'keyboard.toggle',
    ] as const) {
      expect(shouldPreventDefault(action), action).toBe(false)
    }
  })
})

describe('SHORTCUT_HELP', () => {
  const entry = (keys: string) => SHORTCUT_HELP.find((help) => help.keys === keys)

  it('lists the tool keys', () => {
    expect(entry('1 / 2 / 3 / 4 / 5')?.description).toBe('Select, paint, erase, automate or sketch')
    // Live has no key for these five: the sheet says they are the app's own.
    expect(entry('1 / 2 / 3 / 4 / 5')?.own).toBe(true)
    // Nor for a sound drawn before it exists: the sketch key is the app's own too.
    expect(entry('Mod+drag on the field')?.description).toMatch(/sketch a sound to be made/)
    expect(entry('Mod+drag on the field')?.own).toBe(true)
    expect(entry('B')?.own).toBeUndefined()
  })

  it('lists Live\'s key for everything it resolves', () => {
    const listed = SHORTCUT_HELP.map((help) => help.keys).join(' | ')
    const actions: ShortcutAction[] = [
      'transport.spaceStop',
      'transport.continue',
      'transport.home',
      'transport.record',
      'transport.keep',
      'loop.toggle',
      'view.follow',
      'view.zoomAll',
      'view.mixer',
      'view.browser',
      'view.detail',
      'view.settings',
      'view.midiMap',
      'view.keyMap',
      'marker.set',
      'marker.rename',
      'browser.focusFilter',
      'keyboard.toggle',
      'keyboard.octaveDown',
      'keyboard.octaveUp',
      'overlay.shortcuts',
      'overlay.palette',
      'overlay.dismiss',
      'tool.drawMode',
      'tool.automationMode',
      'stroke.delete',
      'stroke.mute',
      'stroke.reverse',
      'stroke.duplicate',
      'stroke.copy',
      'stroke.cut',
      'stroke.paste',
      'nudge.left',
      'nudge.right',
      'mixer.solo',
      'device.swap',
      'history.undo',
      'history.redo',
      'session.new',
      'session.open',
      'session.save',
      'session.saveAs',
      'session.export',
    ]
    for (const action of actions) {
      expect(shortcutKeys(action), action).not.toBe('')
      expect(listed, action).toContain(shortcutKeys(action))
    }
  })

  it('marks the letters that need the computer keyboard off', () => {
    const asleep = SHORTCUT_HELP.filter((help) => help.keysOff).map((help) => help.keys)
    expect(asleep).toEqual(['A', 'F', 'W', 'S'])
    for (const keys of asleep) expect(isNoteKey(keys), keys).toBe(true)
  })

  it('groups the sheet under headings, each key in one group', () => {
    expect(SHORTCUT_SECTIONS.map((section) => section.title)).toEqual([
      'Transport',
      'Markers',
      'Editing',
      'Session',
      'Tools',
      'View',
      'Mixer and MIDI',
      'Playing',
    ])
    expect(SHORTCUT_SECTIONS.flatMap((section) => section.entries)).toEqual(SHORTCUT_HELP)
  })

  it('lists the stroke keys as active bindings', () => {
    expect(entry('Delete')?.description).toBe('Remove the selected strokes or marker; with a part selected, the part, which leaves a gap')
    expect(entry('0')?.description).toBe(
      'Mute or unmute the selected stroke, on the top row or the number pad; with a part selected, the part alone',
    )
    // 0 is Live's own key, and so is Home for the start of the piece.
    expect(entry('0')?.own).toBeUndefined()
    expect(entry('Shift+0')).toBeUndefined()
    expect(entry('Home')?.description).toMatch(/^Put the playhead at the start of the piece/)
    expect(entry('Home')?.own).toBeUndefined()
    expect(entry('Mod+D')?.description).toBe(
      'Duplicate the selected stroke, or the selected strokes together after the last of them; with a part selected, the part again right after itself; with none selected, the whole loop',
    )
    expect(entry('Mod+Shift+D')?.description).toMatch(/^Duplicate the loop: the piece is twice as long/)
    expect(shortcutKeys('loop.duplicate')).toBe('Mod+Shift+D')
    expect(entry('Alt+drag')?.description).toBe('Move or trim a stroke freely, off the snap')
    for (const keys of ['1 / 2 / 3 / 4', 'Delete', '0', 'Mod+D', 'Alt+drag']) {
      expect(entry(keys)?.deferred, keys).toBeUndefined()
    }
  })

  it('lists the info view on ?, and the sheet on a key of the app\'s own', () => {
    expect(entry('?')?.description).toContain('info view')
    expect(entry('?')?.own).toBeUndefined()
    expect(entry('Mod+/')).toMatchObject({ description: 'Show keyboard shortcuts', own: true })
    expect(shortcutKeys('view.info')).toBe('?')
    expect(shortcutKeys('overlay.shortcuts')).toBe('Mod+/')
  })

  it('shows Mod+D with the platform modifier', () => {
    expect(formatShortcutKeys(entry('Mod+D')!.keys, true)).toBe('⌘+D')
    expect(formatShortcutKeys(entry('Mod+D')!.keys, false)).toBe('Ctrl+D')
  })

  it('lists each binding once', () => {
    const keys = SHORTCUT_HELP.map((help) => help.keys)
    expect(new Set(keys).size).toBe(keys.length)
  })
})

describe('keyboard octave', () => {
  it('shifts offset by one octave and clamps to the MIDI-safe range', () => {
    expect(shiftKeyboardOctave(0, -1)).toBe(-1)
    expect(shiftKeyboardOctave(0, 1)).toBe(1)
    expect(shiftKeyboardOctave(KEYBOARD_OCTAVE_MIN, -1)).toBe(KEYBOARD_OCTAVE_MIN)
    expect(shiftKeyboardOctave(KEYBOARD_OCTAVE_MAX, 1)).toBe(KEYBOARD_OCTAVE_MAX)
  })

  it('transposes layout notes by 12 semitones per offset', () => {
    expect(applyKeyboardOctave(48, 0)).toBe(48)
    expect(applyKeyboardOctave(48, 1)).toBe(60)
    expect(applyKeyboardOctave(60, -1)).toBe(48)
    expect(applyKeyboardOctave(48, KEYBOARD_OCTAVE_MIN)).toBe(0)
    expect(applyKeyboardOctave(60, KEYBOARD_OCTAVE_MAX)).toBe(120)
  })

  it('labels MIDI notes with C4 = 60', () => {
    expect(keyboardNoteLabel(48)).toBe('C3')
    expect(keyboardNoteLabel(49)).toBe('C#3')
    expect(keyboardNoteLabel(60)).toBe('C4')
    expect(keyboardNoteLabel(applyKeyboardOctave(48, 1))).toBe('C4')
  })
})

describe('formatShortcutKeys / isTypingTarget', () => {
  it('substitutes Mod for the platform', () => {
    expect(formatShortcutKeys('Mod+F', true)).toBe('⌘+F')
    expect(formatShortcutKeys('Mod+F', false)).toBe('Ctrl+F')
    expect(formatShortcutKeys('Mod+Alt+M', true)).toBe('⌘+⌥+M')
    expect(formatShortcutKeys('Mod+Alt+M', false)).toBe('Ctrl+Alt+M')
  })

  it('labels an action with its keys on this platform', () => {
    expect(shortcutLabel('loop.toggle', true)).toBe('⌘+L')
    expect(shortcutLabel('loop.toggle', false)).toBe('Ctrl+L')
    expect(shortcutLabel('transport.record', true)).toBe('F9')
    expect(shortcutLabel('chord.pick.2', false)).toBe('Shift+3')
  })

  it('names the grid keys Mod+1 to Mod+4, as the platform prints them', () => {
    expect((['grid.narrow', 'grid.widen', 'grid.triplet', 'grid.snap'] as const).map(shortcutKeys)).toEqual([
      'Mod+1',
      'Mod+2',
      'Mod+3',
      'Mod+4',
    ])
    expect(shortcutLabel('grid.narrow', true)).toBe('⌘+1')
    expect(shortcutLabel('grid.narrow', false)).toBe('Ctrl+1')
    expect(shortcutLabel('grid.widen', true)).toBe('⌘+2')
    expect(shortcutLabel('grid.triplet', false)).toBe('Ctrl+3')
    expect(shortcutLabel('grid.snap', true)).toBe('⌘+4')
    // The sheet lists them under the view, and says they are for a piece read by BPM.
    const listed = SHORTCUT_HELP.filter((help) => /^Mod\+[1-4]/.test(help.keys))
    expect(listed.map((help) => help.keys)).toEqual(['Mod+1 / Mod+2', 'Mod+3', 'Mod+4'])
    expect(listed.every((help) => help.description.startsWith('In a piece read by BPM'))).toBe(true)
  })

  it('leaves the arrows to nothing that is not an element', () => {
    expect(takesArrowKeys(null)).toBe(false)
  })

  it('treats null / non-elements as non-typing', () => {
    expect(isTypingTarget(null)).toBe(false)
  })
})

describe('the keys held with a drag of a stroke', () => {
  const none = { altKey: false, metaKey: false, ctrlKey: false }

  it('carries a copy with Option on a Mac and with Ctrl elsewhere, as Live does', () => {
    expect(dragCopies({ ...none, altKey: true }, true)).toBe(true)
    expect(dragCopies({ ...none, ctrlKey: true }, true)).toBe(false)
    expect(dragCopies({ ...none, metaKey: true }, true)).toBe(false)
    expect(dragCopies({ ...none, ctrlKey: true }, false)).toBe(true)
    expect(dragCopies({ ...none, altKey: true }, false)).toBe(false)
    expect(dragCopies(none, true)).toBe(false)
    expect(dragCopies(none, false)).toBe(false)
    // A pointer event that says nothing of Ctrl holds none.
    expect(dragCopies({ altKey: false }, false)).toBe(false)
  })

  it('lets go of the grid with Cmd on a Mac and with Alt elsewhere', () => {
    expect(dragMovesFree({ ...none, metaKey: true }, true)).toBe(true)
    // Option is the copy on a Mac: the copy still lands on the beat.
    expect(dragMovesFree({ ...none, altKey: true }, true)).toBe(false)
    expect(dragMovesFree({ ...none, altKey: true, metaKey: true }, true)).toBe(true)
    expect(dragMovesFree({ ...none, altKey: true }, false)).toBe(true)
    expect(dragMovesFree({ ...none, ctrlKey: true }, false)).toBe(false)
    expect(dragMovesFree(none, true)).toBe(false)
  })

  it('names each key as the platform does', () => {
    expect(dragCopyLabel(true)).toBe('⌥')
    expect(dragCopyLabel(false)).toBe('Ctrl')
    expect(dragFreeLabel(true)).toBe('⌘')
    expect(dragFreeLabel(false)).toBe('Alt')
  })

  it('lists both in the sheet with the keys of the platform it is opened on', () => {
    const entry = (description: RegExp) => SHORTCUT_HELP.find((help) => description.test(help.description))!
    const copy = entry(/^Drag a copy of a stroke/)
    const free = entry(/^Move or trim a stroke freely, off the snap/)
    expect(formatShortcutKeys(entryKeys(copy, true), true)).toBe('⌥+drag')
    expect(formatShortcutKeys(entryKeys(copy, false), false)).toBe('Ctrl+drag')
    expect(formatShortcutKeys(entryKeys(free, true), true)).toBe('⌘+drag')
    expect(formatShortcutKeys(entryKeys(free, false), false)).toBe('Alt+drag')
    // An entry with one set of keys has them on both.
    const duplicate = SHORTCUT_HELP.find((help) => help.keys === 'Mod+D')!
    expect(entryKeys(duplicate, true)).toBe('Mod+D')
    expect(SHORTCUT_HELP.find((help) => help.keys === 'Double-click a stroke')?.description).toBe(
      'Open the effects of its sound in the bottom bar',
    )
  })
})
