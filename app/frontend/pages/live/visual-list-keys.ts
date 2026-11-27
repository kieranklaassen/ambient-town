// The keys of the lists of the Visuals tab, and the row a press is on.

import type { KeyboardEvent } from 'react'

/**
 * A list's keys, but for a bare Space on the list itself. In the other lists Space plays the picked row; nothing
 * here is heard, so the key stays the transport's and the music can be started while a picture is looked at.
 */
export function keysButSpace(onKeyDown: (event: KeyboardEvent<HTMLElement>) => void) {
  return (event: KeyboardEvent<HTMLElement>) => {
    if (event.key === ' ' && event.target === event.currentTarget) return
    onKeyDown(event)
  }
}

/** The row a press is on, by its key: a row here is one button, pressed anywhere on it. */
export const rowPressed = (target: Element) => target.closest<HTMLElement>('[data-row-key]')?.dataset.rowKey ?? null
