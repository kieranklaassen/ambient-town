import { useEffect, useEffectEvent } from 'react'

import { lastLetGo, proHost } from '../../pro/inner'
import {
  isTextEntryTarget,
  isTypingTarget,
  resolveShortcutAction,
  shouldPreventDefault,
  sliderOf,
  takesArrowKeys,
  type ShortcutAction,
} from './keymap'

export interface LiveShortcutHandlers {
  onAction: (action: ShortcutAction) => void
  overlayOpen: boolean
  /** The computer keyboard plays notes, so its letters are not shortcuts. */
  computerKeys: boolean
  /** A marker is selected: Rename is about it. */
  markerSelected?: boolean
  /** A stroke is selected: Copy and Cut are about it. */
  strokeSelected?: boolean
  /** Whether a stroke was copied or cut, asked at each press: Paste needs one. */
  strokeCopied?: () => boolean
  /** A part of strokes is selected: Crop and Shift with an arrow are about it. */
  rangeSelected?: boolean
  /** The piece is read by tempo, so the field has a grid: its keys are then the grid's. */
  gridShown?: boolean
  /**
   * Asked of every key press before it is a shortcut or a note of the
   * computer keyboard: true when the mapping took it (`use-mapping.ts`).
   */
  takeKey?: (event: KeyboardEvent) => boolean
  /** Told of every key that comes up: a mapped key that holds a button down lets it go (`use-mapping.ts`). */
  liftKey?: (event: KeyboardEvent) => void
}

/** True when text on the page is selected: Copy and Cut are then about that text. */
function hasTextSelected(): boolean {
  const selection = typeof window !== 'undefined' ? window.getSelection?.() : null
  return !!selection && !selection.isCollapsed && selection.toString().length > 0
}

/**
 * Inside another page (the app in a frame), a press on the paint field does
 * not hand this frame the keyboard: the field keeps the press to itself so
 * nothing is dragged or selected, and that is also what would have focused
 * the frame. The keys then go on to the page around it, and no shortcut
 * works until something else in the app is clicked. So every press takes the
 * keyboard for the frame, where the frame does not have it. A mouse may do
 * that as it goes down; a finger or a pen only as it comes up.
 */
export function useFrameKeyboard(): void {
  useEffect(() => {
    if (window.parent === window) return
    const take = () => {
      if (!document.hasFocus()) window.focus()
    }
    window.addEventListener('pointerdown', take, true)
    window.addEventListener('pointerup', take, true)
    return () => {
      window.removeEventListener('pointerdown', take, true)
      window.removeEventListener('pointerup', take, true)
    }
  }, [])
}

/**
 * A number field takes a figure as it is typed and keeps the keyboard, so the
 * undo keys after it are the field's own: they take back a digit, not the
 * change to the piece. Return or Escape lets go of the field, and
 * the next undo is the piece's.
 */
export function useNumberFieldReturn(): void {
  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if ((event.key !== 'Enter' && event.key !== 'Escape') || event.isComposing) return
      const target = event.target
      if (target instanceof HTMLInputElement && target.type === 'number') target.blur()
    }
    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [])
}

/**
 * Puts the knob, fader or dial the keys are on back to its default, or the
 * control of Pro UI a pointer has just let go of. Each of them does that on a
 * double-click, the kit's and the app's own alike, as one step of undo, so
 * the key hands it one. A slider with no default (the end of the loop's
 * brace) hears it and stays where it is. So does a switch of the kit (a knob
 * of two places): a double-click is two presses to it, and nothing here puts
 * it back. A knob, fader or slider of Pro UI is asked by its own call: it
 * takes no double-click a hand did not make. The kit takes Delete and
 * Backspace on its own knobs before the page hears them, and puts a switch
 * back itself.
 */
export function resetFocusedControl(): boolean {
  const control = sliderOf(document.activeElement)
  const host = control ? proHost(control) : lastLetGo()
  if (host && 'reset' in host && typeof host.reset === 'function') {
    host.reset()
    return true
  }
  if (!control) return false
  control.dispatchEvent(new MouseEvent('dblclick', { bubbles: true, cancelable: true }))
  return true
}

/** The key of a press, by its place: what the key types can change while it is held, as Shift goes up or down. */
function heldKey(event: KeyboardEvent): string {
  return event.code || event.key
}

/**
 * Keys that are held down to walk: through the rows of a list, the controls
 * of a panel, the letters of a field. Whoever takes one of these takes each
 * as it comes, and keeps it or leaves it by where the walk then stands.
 */
const WALKING_KEYS = new Set(['Tab', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'PageUp', 'PageDown'])

/**
 * Keys that are held with another. One going down while a key is held does
 * not end that key's repeats (not on a Mac, nor under X11): they come on,
 * with the modifier in them.
 */
const MODIFIER_KEYS = new Set(['Shift', 'Control', 'Alt', 'Meta', 'AltGraph'])

/**
 * A key held down comes again and again, and a shortcut, a list or a picker
 * acts on the first of them only: the ones after it are let through. Left to
 * the browser they do what the first was kept from doing, or worse: Space
 * held with a button in focus presses that button as the key comes up, Mod+R
 * held a moment too long on a marker reloads the page from the field its
 * first press opened, and the Q that opens a list of devices is typed into
 * the list's search. So while a key is held, what its first press was kept
 * from the browser its repeats are kept from too, whoever kept the first and
 * wherever the keys have gone since. Nothing is acted on here, and a key the
 * browser was given (a letter typed in a field) stays the browser's. So do
 * Tab and the arrows, which are held to walk: a panel that brings Tab round
 * from its last control keeps that one, and the next goes on by itself.
 */
export function useHeldKeys(): void {
  useEffect(() => {
    // The last press that was not a repeat. Whether it was kept is asked when a repeat comes: by then everything has heard it.
    let pressed: KeyboardEvent | null = null
    const onKeyDown = (event: KeyboardEvent) => {
      if (!event.repeat) {
        // A modifier that goes down under a held key is not the press its repeats belong to: that one is still remembered.
        if (!MODIFIER_KEYS.has(event.key)) pressed = event
      } else if (!WALKING_KEYS.has(event.key) && pressed?.defaultPrevented && heldKey(pressed) === heldKey(event)) event.preventDefault()
    }
    // In the capture phase: a list or a picker that keeps its keys to itself would never let the repeat come up to here.
    window.addEventListener('keydown', onKeyDown, true)
    return () => window.removeEventListener('keydown', onKeyDown, true)
  }, [])
}

/**
 * The live page's key listening: one listener for the shortcuts, and one
 * ahead of it for the keys a mapping has taken, which are then neither
 * shortcuts nor notes.
 * Cleans up on unmount; uses the latest handlers via useEffectEvent.
 */
export function useLiveShortcuts({
  onAction,
  overlayOpen,
  computerKeys,
  markerSelected = false,
  strokeSelected = false,
  strokeCopied,
  rangeSelected = false,
  gridShown = false,
  takeKey,
  liftKey,
}: LiveShortcutHandlers): void {
  useFrameKeyboard()
  useNumberFieldReturn()
  useHeldKeys()
  const take = useEffectEvent((event: KeyboardEvent) => takeKey?.(event) ?? false)
  const lift = useEffectEvent((event: KeyboardEvent) => liftKey?.(event))
  const copied = useEffectEvent(() => strokeCopied?.() ?? false)

  // In the capture phase, so it is ahead of every other key listener on the page.
  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if (!take(event)) return
      event.preventDefault()
      event.stopPropagation()
    }
    // A key that comes up is nobody's to keep: it is only heard, for the button a mapped key held down.
    const onKeyUp = (event: KeyboardEvent) => lift(event)
    window.addEventListener('keydown', onKeyDown, true)
    window.addEventListener('keyup', onKeyUp, true)
    return () => {
      window.removeEventListener('keydown', onKeyDown, true)
      window.removeEventListener('keyup', onKeyUp, true)
    }
  }, [take, lift])

  const handleAction = useEffectEvent((action: ShortcutAction) => {
    onAction(action)
  })

  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      // A key pressed while an input method puts a word together is the input method's: Escape calls off the word, no more.
      if (event.isComposing) return
      const action = resolveShortcutAction({
        key: event.key,
        code: event.code,
        metaKey: event.metaKey,
        ctrlKey: event.ctrlKey,
        shiftKey: event.shiftKey,
        altKey: event.altKey,
        repeat: event.repeat,
        typing: isTypingTarget(event.target),
        textEntry: isTextEntryTarget(event.target),
        overlayOpen,
        computerKeys,
        arrowsTaken: takesArrowKeys(event.target),
        // A control of Pro UI gives the keys back to the page when a drag of it ends, and Delete is still about it.
        onSlider: sliderOf(event.target) !== null || (event.target === document.body && lastLetGo() !== null),
        markerSelected,
        strokeSelected,
        strokeCopied: copied(),
        rangeSelected,
        gridShown,
        textSelected: hasTextSelected(),
      })
      if (!action) return
      if (shouldPreventDefault(action)) event.preventDefault()
      handleAction(action)
    }

    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [overlayOpen, computerKeys, markerSelected, strokeSelected, rangeSelected, gridShown, copied, handleAction])
}
