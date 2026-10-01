/**
 * Central live-page shortcut map — single source of truth for the handler
 * and the `?` cheat sheet.
 *
 * Synth collision policy (see `keyboard.tsx` KEYS):
 * bare letter keys a/w/s/e/d/f/t/g/y/h/u/j/k drive the sine keyboard.
 * Z/X shift octave (Ableton computer-keyboard convention) and are not note keys.
 * Transport shortcuts therefore never bind those bare letters.
 * Focus-filter uses Mod+F (not bare F) so F3 remains playable.
 */

export type ShortcutAction =
  | 'transport.spaceStop'
  | 'transport.continue'
  | 'transport.home'
  | 'loop.toggle'
  | 'browser.focusFilter'
  | 'keyboard.octaveDown'
  | 'keyboard.octaveUp'
  | 'overlay.shortcuts'
  | 'overlay.dismiss'
  | 'tool.select'
  | 'tool.paint'
  | 'tool.erase'
  | 'tool.automate'
  | 'stroke.delete'
  | 'stroke.mute'
  | 'stroke.reverse'
  | 'stroke.duplicate'
  | 'history.undo'
  | 'history.redo'
  | 'session.save'

/** Offset 0 is the default C3–C4 computer-keyboard range (MIDI 48–60). */
export const KEYBOARD_OCTAVE_MIN = -4
export const KEYBOARD_OCTAVE_MAX = 5

const PITCH_CLASS_NAMES = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'] as const

export interface KeyEventDescriptor {
  key: string
  code: string
  metaKey: boolean
  ctrlKey: boolean
  shiftKey: boolean
  altKey: boolean
  repeat: boolean
  /** True when the event target is an editable field. */
  typing: boolean
  /** Whether a dismissible overlay (e.g. shortcuts sheet) is open. */
  overlayOpen: boolean
}

export interface ShortcutHelpEntry {
  keys: string
  description: string
  deferred?: boolean
  deferredReason?: string
}

/** Active bindings shown in the cheat sheet and handled by resolveShortcutAction. */
export const SHORTCUT_HELP: readonly ShortcutHelpEntry[] = [
  {
    keys: 'Space',
    description: 'Play from start / stop and return to start',
  },
  {
    keys: 'Shift+Space',
    description: 'Continue play / pause at current playhead',
  },
  {
    keys: 'Home or .',
    description: 'Return playhead to start',
  },
  {
    keys: 'L',
    description: 'Toggle arrangement loop',
  },
  {
    keys: '1 / 2 / 3 / 4',
    description: 'Select, paint, erase or automate',
  },
  {
    keys: 'Delete',
    description: 'Remove the selected stroke',
  },
  {
    keys: '0',
    description: 'Mute or unmute the selected stroke',
  },
  {
    keys: '9',
    description: 'Play the selected stroke backwards, or forwards again',
  },
  {
    keys: 'Mod+D',
    description: 'Duplicate the selected stroke',
  },
  {
    keys: 'Alt+drag',
    description: 'Move or trim a stroke off the half-second grid',
  },
  {
    keys: 'Mod+F',
    description: 'Focus sample browser filter (bare F is synth F3)',
  },
  {
    keys: 'Z',
    description: 'Octave down',
  },
  {
    keys: 'X',
    description: 'Octave up',
  },
  {
    keys: '?',
    description: 'Show keyboard shortcuts',
  },
  {
    keys: 'Esc',
    description: 'Dismiss overlays / blur active control',
  },
  {
    keys: 'Mod+Z',
    description: 'Undo the last edit to the arrangement',
  },
  {
    keys: 'Mod+Shift+Z',
    description: 'Redo',
  },
  {
    keys: 'Mod+S',
    description: 'Save the arrangement now (it also saves by itself)',
  },
] as const

export function isMacPlatform(
  userAgent: string = typeof navigator !== 'undefined' ? navigator.userAgent : '',
): boolean {
  return /Mac|iPhone|iPad|iPod/i.test(userAgent)
}

/** Platform modifier glyph/label for cheat-sheet display. */
export function modLabel(isMac: boolean): string {
  return isMac ? '⌘' : 'Ctrl'
}

export function formatShortcutKeys(keys: string, isMac: boolean): string {
  return keys.split('Mod').join(modLabel(isMac))
}

export function isTypingTarget(target: EventTarget | null): boolean {
  // Node/unit tests may lack DOM globals — treat as non-typing.
  if (typeof Element === 'undefined' || typeof HTMLElement === 'undefined') return false
  if (!(target instanceof Element)) return false
  if (typeof HTMLInputElement !== 'undefined' && target instanceof HTMLInputElement) {
    const type = target.type
    // Non-text inputs should not suppress transport shortcuts.
    if (
      type === 'button' ||
      type === 'checkbox' ||
      type === 'radio' ||
      type === 'range' ||
      type === 'file' ||
      type === 'submit' ||
      type === 'reset' ||
      type === 'image' ||
      type === 'color'
    ) {
      return false
    }
    return true
  }
  if (
    (typeof HTMLTextAreaElement !== 'undefined' && target instanceof HTMLTextAreaElement) ||
    (typeof HTMLSelectElement !== 'undefined' && target instanceof HTMLSelectElement)
  ) {
    return true
  }
  if (target instanceof HTMLElement && target.isContentEditable) return true
  return Boolean(target.closest('[contenteditable=""], [contenteditable="true"]'))
}

function hasMod(event: KeyEventDescriptor): boolean {
  return event.metaKey || event.ctrlKey
}

function bareKey(event: KeyEventDescriptor): boolean {
  return !event.metaKey && !event.ctrlKey && !event.altKey
}

/**
 * Resolve a key event descriptor to a shortcut action, or null if ignored.
 * Pure: no DOM, no side effects — unit-tested.
 */
export function resolveShortcutAction(event: KeyEventDescriptor): ShortcutAction | null {
  if (event.repeat) return null

  // Esc dismisses even from typing contexts (leave a field / close sheet).
  if (event.key === 'Escape') {
    return 'overlay.dismiss'
  }

  if (event.typing) return null

  // While a dismissible overlay is open, only Escape acts — avoid transport /
  // loop / seek firing while the user reads the cheat sheet.
  if (event.overlayOpen) return null

  // "?" can arrive as Shift+/ depending on layout — accept both key and code.
  if (bareKey(event) && (event.key === '?' || (event.code === 'Slash' && event.shiftKey))) {
    return 'overlay.shortcuts'
  }

  if (event.code === 'Space' || event.key === ' ') {
    if (event.altKey || hasMod(event)) return null
    return event.shiftKey ? 'transport.continue' : 'transport.spaceStop'
  }

  if (bareKey(event) && !event.shiftKey && (event.key === 'Home' || event.code === 'Home')) {
    return 'transport.home'
  }

  // Period as Home alternative on compact keyboards.
  if (bareKey(event) && !event.shiftKey && (event.key === '.' || event.code === 'Period')) {
    return 'transport.home'
  }

  if (
    bareKey(event) &&
    !event.shiftKey &&
    (event.key === 'l' || event.key === 'L' || event.code === 'KeyL')
  ) {
    return 'loop.toggle'
  }

  // Tools sit on the digits, which no synth key uses.
  if (bareKey(event) && !event.shiftKey) {
    switch (event.code) {
      case 'Digit1':
        return 'tool.select'
      case 'Digit2':
        return 'tool.paint'
      case 'Digit3':
        return 'tool.erase'
      case 'Digit4':
        return 'tool.automate'
      case 'Digit0':
        return 'stroke.mute'
      case 'Digit9':
        return 'stroke.reverse'
      case 'Delete':
      case 'Backspace':
        return 'stroke.delete'
    }
  }

  // Mod+D only: bare D is a synth key.
  if (hasMod(event) && !event.altKey && !event.shiftKey && event.code === 'KeyD') {
    return 'stroke.duplicate'
  }

  // Mod+F only — bare F is the synth F3 key.
  if (
    hasMod(event) &&
    !event.altKey &&
    !event.shiftKey &&
    (event.key === 'f' || event.key === 'F' || event.code === 'KeyF')
  ) {
    return 'browser.focusFilter'
  }

  // Undo and redo: Mod+Z, Mod+Shift+Z, and Ctrl+Y where that is the habit.
  if (hasMod(event) && !event.altKey && event.code === 'KeyZ') {
    return event.shiftKey ? 'history.redo' : 'history.undo'
  }
  if (event.ctrlKey && !event.metaKey && !event.altKey && !event.shiftKey && event.code === 'KeyY') {
    return 'history.redo'
  }

  // The arrangement saves by itself; Mod+S writes it now and keeps the browser's own save dialog away.
  if (hasMod(event) && !event.altKey && !event.shiftKey && event.code === 'KeyS') {
    return 'session.save'
  }

  // Bare Z/X — Mod+Z is undo, not octave.
  if (
    bareKey(event) &&
    !event.shiftKey &&
    (event.key === 'z' || event.key === 'Z' || event.code === 'KeyZ')
  ) {
    return 'keyboard.octaveDown'
  }
  if (
    bareKey(event) &&
    !event.shiftKey &&
    (event.key === 'x' || event.key === 'X' || event.code === 'KeyX')
  ) {
    return 'keyboard.octaveUp'
  }

  return null
}

/** Shift the computer-keyboard octave offset, clamped to the playable MIDI range. */
export function shiftKeyboardOctave(offset: number, delta: number): number {
  return Math.min(KEYBOARD_OCTAVE_MAX, Math.max(KEYBOARD_OCTAVE_MIN, offset + delta))
}

/** MIDI note for a layout key at the given octave offset, clamped to 0–127. */
export function applyKeyboardOctave(baseNote: number, octaveOffset: number): number {
  return Math.min(127, Math.max(0, baseNote + octaveOffset * 12))
}

/** Display name for a MIDI note (MIDI 60 = C4). */
export function keyboardNoteLabel(midiNote: number): string {
  const clamped = Math.min(127, Math.max(0, Math.round(midiNote)))
  const pitchClass = clamped % 12
  const octave = Math.floor(clamped / 12) - 1
  return `${PITCH_CLASS_NAMES[pitchClass]}${octave}`
}

/** Whether the resolved action should call preventDefault (Space scroll, etc.). */
export function shouldPreventDefault(action: ShortcutAction): boolean {
  switch (action) {
    case 'transport.spaceStop':
    case 'transport.continue':
    case 'transport.home':
    case 'loop.toggle':
    case 'browser.focusFilter':
    case 'keyboard.octaveDown':
    case 'keyboard.octaveUp':
    case 'overlay.shortcuts':
    case 'overlay.dismiss':
    case 'stroke.duplicate':
    case 'history.undo':
    case 'history.redo':
    case 'session.save':
      return true
    case 'tool.select':
    case 'tool.paint':
    case 'tool.erase':
    case 'tool.automate':
    case 'stroke.delete':
    case 'stroke.mute':
    case 'stroke.reverse':
      return false
    default: {
      const _exhaustive: never = action
      return _exhaustive
    }
  }
}
