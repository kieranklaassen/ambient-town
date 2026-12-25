// The glass takes every touch for itself: no scroll, no zoom, no selection, no menu, and no gesture of
// the page behind it. And no note is left: a finger that slides off the glass keeps its note until it
// lifts, and one that the system takes, or a page that goes, lets it go.

import { type GlassPointer, glassPointer } from '@kieranklaassen/live-mix'

export interface GlassPointersOptions {
  down: (pointer: GlassPointer) => void
  move: (pointer: GlassPointer) => void
  up: (id: number) => void
  cancel: (id: number) => void
  /** Every finger at once: the page is hidden, or another window has the screen. */
  release: () => void
}

/** What a browser would make of a touch by itself, which on glass is only a touch. */
const NOT_THE_BROWSERS = ['touchstart', 'touchmove', 'touchend', 'contextmenu', 'selectstart', 'dragstart', 'dblclick', 'gesturestart', 'gesturechange'] as const

export function takePointers(glass: HTMLElement, options: GlassPointersOptions): () => void {
  const held = new Set<number>()
  // The corner is read as a finger lands and not at each move: reading it makes the page lay itself out.
  let corner = { left: 0, top: 0 }
  const kept = (event: Event) => {
    event.stopPropagation()
    if (event.cancelable) event.preventDefault()
  }
  const onDown = (event: PointerEvent) => {
    kept(event)
    if (event.pointerType === 'mouse' && event.button !== 0) return
    corner = glass.getBoundingClientRect()
    held.add(event.pointerId)
    try {
      glass.setPointerCapture(event.pointerId)
    } catch {
      // No such pointer to hold: its moves over the glass are enough.
    }
    options.down(glassPointer(event, corner))
  }
  const onMove = (event: PointerEvent) => {
    if (!held.has(event.pointerId)) return
    event.stopPropagation()
    options.move(glassPointer(event, corner))
  }
  const onUp = (event: PointerEvent) => {
    if (!held.delete(event.pointerId)) return
    event.stopPropagation()
    options.up(event.pointerId)
  }
  // Taken by the system, or let go of with no lift told: either way nothing more is heard of it.
  const onLost = (event: PointerEvent) => {
    if (!held.delete(event.pointerId)) return
    event.stopPropagation()
    options.cancel(event.pointerId)
  }
  const releaseAll = () => {
    if (held.size === 0) return
    held.clear()
    options.release()
  }
  const onHidden = () => {
    if (document.visibilityState === 'hidden') releaseAll()
  }

  glass.addEventListener('pointerdown', onDown)
  glass.addEventListener('pointermove', onMove)
  glass.addEventListener('pointerup', onUp)
  glass.addEventListener('pointercancel', onLost)
  glass.addEventListener('lostpointercapture', onLost)
  for (const type of NOT_THE_BROWSERS) glass.addEventListener(type, kept, { passive: false })
  window.addEventListener('blur', releaseAll)
  window.addEventListener('pagehide', releaseAll)
  document.addEventListener('visibilitychange', onHidden)
  return () => {
    releaseAll()
    glass.removeEventListener('pointerdown', onDown)
    glass.removeEventListener('pointermove', onMove)
    glass.removeEventListener('pointerup', onUp)
    glass.removeEventListener('pointercancel', onLost)
    glass.removeEventListener('lostpointercapture', onLost)
    for (const type of NOT_THE_BROWSERS) glass.removeEventListener(type, kept)
    window.removeEventListener('blur', releaseAll)
    window.removeEventListener('pagehide', releaseAll)
    document.removeEventListener('visibilitychange', onHidden)
  }
}
