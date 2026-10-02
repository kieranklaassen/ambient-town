import { describe, expect, it } from 'vitest'

import {
  applyKeyboardOctave,
  chordPickDegree,
  isChordPick,
  formatShortcutKeys,
  isTypingTarget,
  keyboardNoteLabel,
  KEYBOARD_OCTAVE_MAX,
  KEYBOARD_OCTAVE_MIN,
  resolveShortcutAction,
  SHORTCUT_HELP,
  shouldPreventDefault,
  shiftKeyboardOctave,
  type KeyEventDescriptor,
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

  it('maps a bare R to record, and leaves it alone with a modifier', () => {
    expect(resolveShortcutAction(event({ key: 'r', code: 'KeyR' }))).toBe('transport.record')
    expect(resolveShortcutAction(event({ key: 'R', code: 'KeyR' }))).toBe('transport.record')
    expect(resolveShortcutAction(event({ key: 'r', code: 'KeyR', metaKey: true }))).not.toBe(
      'transport.record',
    )
    expect(resolveShortcutAction(event({ key: 'r', code: 'KeyR', ctrlKey: true }))).not.toBe(
      'transport.record',
    )
    expect(shouldPreventDefault('transport.record')).toBe(true)
  })

  it('maps Home and period to transport.home', () => {
    expect(resolveShortcutAction(event({ key: 'Home', code: 'Home' }))).toBe('transport.home')
    expect(resolveShortcutAction(event({ key: '.', code: 'Period' }))).toBe('transport.home')
  })

  it('maps L to loop.toggle and ignores bare F (synth collision)', () => {
    expect(resolveShortcutAction(event({ key: 'l', code: 'KeyL' }))).toBe('loop.toggle')
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF' }))).toBeNull()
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
    // Bare S and Y stay with the synth keys, and a text field keeps its own undo.
    expect(resolveShortcutAction(event({ key: 's', code: 'KeyS' }))).toBeNull()
    expect(
      resolveShortcutAction(event({ key: 'z', code: 'KeyZ', metaKey: true, typing: true })),
    ).toBeNull()
    for (const action of ['history.undo', 'history.redo', 'session.save'] as const) {
      expect(shouldPreventDefault(action)).toBe(true)
    }
  })

  it('maps Mod+Shift+F and Alt+Shift+F to view.follow, and leaves Mod+F the filter', () => {
    expect(resolveShortcutAction(event({ key: 'F', code: 'KeyF', ctrlKey: true, shiftKey: true }))).toBe('view.follow')
    expect(resolveShortcutAction(event({ key: 'F', code: 'KeyF', metaKey: true, shiftKey: true }))).toBe('view.follow')
    expect(resolveShortcutAction(event({ key: 'Ï', code: 'KeyF', altKey: true, shiftKey: true }))).toBe('view.follow')
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF', ctrlKey: true }))).toBe('browser.focusFilter')
    // Bare and shifted F stay the synth's.
    expect(resolveShortcutAction(event({ key: 'f', code: 'KeyF' }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'F', code: 'KeyF', shiftKey: true }))).toBeNull()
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

  it('maps ? and Shift+/ to overlay.shortcuts', () => {
    expect(resolveShortcutAction(event({ key: '?', code: 'Slash', shiftKey: true }))).toBe(
      'overlay.shortcuts',
    )
    expect(resolveShortcutAction(event({ key: '?', code: 'Slash' }))).toBe('overlay.shortcuts')
  })

  it('maps I to view.info, bare only', () => {
    expect(resolveShortcutAction(event({ key: 'i', code: 'KeyI' }))).toBe('view.info')
    expect(resolveShortcutAction(event({ key: 'I', code: 'KeyI' }))).toBe('view.info')
    expect(resolveShortcutAction(event({ key: 'i', code: 'KeyI', metaKey: true }))).not.toBe('view.info')
    expect(resolveShortcutAction(event({ key: 'I', code: 'KeyI', shiftKey: true }))).not.toBe('view.info')
    expect(resolveShortcutAction(event({ key: 'i', code: 'KeyI', typing: true }))).toBeNull()
    expect(resolveShortcutAction(event({ key: 'i', code: 'KeyI', overlayOpen: true }))).toBeNull()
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

  it('ignores key repeat', () => {
    expect(resolveShortcutAction(event({ key: ' ', code: 'Space', repeat: true }))).toBeNull()
  })

  it('maps the digits 1-4 to the paint tools', () => {
    expect(resolveShortcutAction(event({ key: '1', code: 'Digit1' }))).toBe('tool.select')
    expect(resolveShortcutAction(event({ key: '2', code: 'Digit2' }))).toBe('tool.paint')
    expect(resolveShortcutAction(event({ key: '3', code: 'Digit3' }))).toBe('tool.erase')
    expect(resolveShortcutAction(event({ key: '4', code: 'Digit4' }))).toBe('tool.automate')
    expect(resolveShortcutAction(event({ key: '5', code: 'Digit5' }))).toBeNull()
  })

  it('reads the digit row by position, whatever the layout prints on it', () => {
    // AZERTY: the unshifted second digit key types "é".
    expect(resolveShortcutAction(event({ key: 'é', code: 'Digit2' }))).toBe('tool.paint')
  })

  it('maps 0 to stroke.mute and Delete / Backspace to stroke.delete', () => {
    expect(resolveShortcutAction(event({ key: '0', code: 'Digit0' }))).toBe('stroke.mute')
    expect(resolveShortcutAction(event({ key: '9', code: 'Digit9' }))).toBe('stroke.reverse')
    expect(resolveShortcutAction(event({ key: 'Delete', code: 'Delete' }))).toBe('stroke.delete')
    expect(resolveShortcutAction(event({ key: 'Backspace', code: 'Backspace' }))).toBe(
      'stroke.delete',
    )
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

  it('maps Mod+D to stroke.duplicate and leaves bare D to the synth', () => {
    expect(resolveShortcutAction(event({ key: 'd', code: 'KeyD', metaKey: true }))).toBe(
      'stroke.duplicate',
    )
    expect(resolveShortcutAction(event({ key: 'd', code: 'KeyD', ctrlKey: true }))).toBe(
      'stroke.duplicate',
    )
    expect(resolveShortcutAction(event({ key: 'd', code: 'KeyD' }))).toBeNull()
    expect(
      resolveShortcutAction(event({ key: 'D', code: 'KeyD', metaKey: true, shiftKey: true })),
    ).toBeNull()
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

  it('leaves the tool and stroke keys their default', () => {
    for (const action of [
      'view.info',
      'tool.select',
      'tool.paint',
      'tool.erase',
      'tool.automate',
      'stroke.delete',
      'stroke.mute',
      'stroke.reverse',
    ] as const) {
      expect(shouldPreventDefault(action), action).toBe(false)
    }
  })
})

describe('SHORTCUT_HELP', () => {
  const entry = (keys: string) => SHORTCUT_HELP.find((help) => help.keys === keys)

  it('lists the tool keys', () => {
    expect(entry('1 / 2 / 3 / 4')?.description).toBe('Select, paint, erase or automate')
  })

  it('lists the stroke keys as active bindings', () => {
    expect(entry('Delete')?.description).toBe('Remove the selected stroke')
    expect(entry('0')?.description).toBe('Mute or unmute the selected stroke')
    expect(entry('Mod+D')?.description).toBe('Duplicate the selected stroke')
    expect(entry('Alt+drag')?.description).toBe('Move or trim a stroke off the half-second grid')
    for (const keys of ['1 / 2 / 3 / 4', 'Delete', '0', 'Mod+D', 'Alt+drag']) {
      expect(entry(keys)?.deferred, keys).toBeUndefined()
    }
  })

  it('lists the info view key', () => {
    expect(entry('I')?.description).toContain('info view')
    expect(entry('I')?.deferred).toBeUndefined()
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
  })

  it('treats null / non-elements as non-typing', () => {
    expect(isTypingTarget(null)).toBe(false)
  })
})
