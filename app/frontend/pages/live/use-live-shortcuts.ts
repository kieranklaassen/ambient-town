import { useEffect, useEffectEvent } from 'react'

import {
  isTextEntryTarget,
  isTypingTarget,
  resolveShortcutAction,
  shouldPreventDefault,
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
  /**
   * Asked of every key press before it is a shortcut or a note of the
   * computer keyboard: true when the mapping took it (`use-mapping.ts`).
   */
  takeKey?: (event: KeyboardEvent) => boolean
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
 * change to the piece. Return or Escape lets go of the field, as in Live, and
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
  takeKey,
}: LiveShortcutHandlers): void {
  useFrameKeyboard()
  useNumberFieldReturn()
  const take = useEffectEvent((event: KeyboardEvent) => takeKey?.(event) ?? false)
  const copied = useEffectEvent(() => strokeCopied?.() ?? false)

  // In the capture phase, so it is ahead of every other key listener on the page.
  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if (!take(event)) return
      event.preventDefault()
      event.stopPropagation()
    }
    window.addEventListener('keydown', onKeyDown, true)
    return () => window.removeEventListener('keydown', onKeyDown, true)
  }, [take])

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
        markerSelected,
        strokeSelected,
        strokeCopied: copied(),
        textSelected: hasTextSelected(),
      })
      if (!action) return
      if (shouldPreventDefault(action)) event.preventDefault()
      handleAction(action)
    }

    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [overlayOpen, computerKeys, markerSelected, strokeSelected, copied, handleAction])
}
