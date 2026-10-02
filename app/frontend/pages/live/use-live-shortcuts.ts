import { useEffect, useEffectEvent } from 'react'

import {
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
  /**
   * Asked of every key press before it is a shortcut or a note of the
   * computer keyboard: true when the mapping took it (`use-mapping.ts`).
   */
  takeKey?: (event: KeyboardEvent) => boolean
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
  takeKey,
}: LiveShortcutHandlers): void {
  const take = useEffectEvent((event: KeyboardEvent) => takeKey?.(event) ?? false)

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
      const action = resolveShortcutAction({
        key: event.key,
        code: event.code,
        metaKey: event.metaKey,
        ctrlKey: event.ctrlKey,
        shiftKey: event.shiftKey,
        altKey: event.altKey,
        repeat: event.repeat,
        typing: isTypingTarget(event.target),
        overlayOpen,
        computerKeys,
        arrowsTaken: takesArrowKeys(event.target),
        markerSelected,
      })
      if (!action) return
      if (shouldPreventDefault(action)) event.preventDefault()
      handleAction(action)
    }

    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [overlayOpen, computerKeys, markerSelected, handleAction])
}
