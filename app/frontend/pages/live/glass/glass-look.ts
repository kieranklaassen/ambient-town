// What the glass is drawn in, read off the page: the theme's ink, the light of the instrument, the app's
// own face, and whether the person asked for less motion. The stylesheet says the two colours as colours
// of the elements, so a theme that mixes its own is read like any other.

import type { DeviceSkin } from '@kieranklaassen/live-mix/react'

import { type Rgb, lightness, soundLight } from './glass-colour'
import type { GlassLook } from './glass-paint'

const CALM = '(prefers-reduced-motion: reduce)'
const INK: Rgb = [230, 236, 232]

/** A colour of the page as numbers, however the stylesheet wrote it. */
function readColour(value: string, otherwise: Rgb): Rgb {
  const plain = /^rgba?\(\s*(\d+)[ ,]+(\d+)[ ,]+(\d+)/.exec(value)
  if (plain) return [Number(plain[1]), Number(plain[2]), Number(plain[3])]
  const canvas = document.createElement('canvas')
  canvas.width = canvas.height = 1
  const context = canvas.getContext('2d', { willReadFrequently: true })
  if (!context || value === '') return otherwise
  context.fillStyle = value
  context.fillRect(0, 0, 1, 1)
  const [red = 0, green = 0, blue = 0, alpha = 0] = context.getImageData(0, 0, 1, 1).data
  return alpha === 0 ? otherwise : [red, green, blue]
}

export function readLook(glass: HTMLElement, canvas: HTMLElement, skin: Pick<DeviceSkin, 'plate' | 'accent'> | null): GlassLook {
  const style = getComputedStyle(glass)
  const ink = readColour(style.color, INK)
  // Light ink is what a dark theme writes in.
  const dark = lightness(ink) > 0.5
  return {
    ink,
    light: soundLight(skin, readColour(getComputedStyle(canvas).color, INK), dark),
    dark,
    font: style.fontFamily || 'sans-serif',
    calm: typeof matchMedia === 'function' && matchMedia(CALM).matches,
  }
}

/** Calls `changed` when the theme, the person's wish for less motion, or the sharpness of the screen changes. */
export function watchLook(glass: HTMLElement, changed: () => void): () => void {
  const shell = glass.closest('[data-lm-theme]')
  const seen = shell && typeof MutationObserver === 'function' ? new MutationObserver(changed) : null
  if (shell) seen?.observe(shell, { attributes: true, attributeFilter: ['data-lm-theme', 'data-pro-scheme'] })
  const calm = typeof matchMedia === 'function' ? matchMedia(CALM) : null
  calm?.addEventListener?.('change', changed)
  // The faces of the page may come after the glass is drawn.
  let there = true
  void document.fonts?.ready?.then(() => {
    if (there) changed()
  })
  return () => {
    there = false
    seen?.disconnect()
    calm?.removeEventListener?.('change', changed)
  }
}
