// @vitest-environment jsdom
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { cleanup, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import Grit, { SURFACES } from '@/pages/live/grit'
import { SCHEMES } from '@/pages/live/scheme-switch'

afterEach(cleanup)

describe('Grit', () => {
  it('has a surface for every theme, each one faint', () => {
    for (const { scheme } of SCHEMES) {
      const surface = SURFACES[scheme]
      expect(surface, scheme).toBeDefined()
      expect(surface.grain, scheme).toBeGreaterThan(0)
      expect(surface.grain, scheme).toBeLessThanOrEqual(0.1)
      if (surface.sheet) expect(surface.sheet.strength, scheme).toBeLessThanOrEqual(0.12)
    }
  })

  it('lies over the field as a still picture that nothing can press or read', () => {
    render(<Grit scheme="paper" topPx={40} />)
    const grit = screen.getByTestId('grit')
    expect(grit.getAttribute('aria-hidden')).toBe('true')
    expect(grit.dataset.scheme).toBe('paper')
    // It begins where the field does: the ruler and the markers over it are read, and stay clear.
    expect(grit.style.insetBlockStart || grit.style.getPropertyValue('inset-block-start')).toBe('40px')
    const layers = [...grit.querySelectorAll('i')]
    expect(layers).toHaveLength(2)
    for (const layer of layers) {
      expect(layer.style.backgroundImage).toContain('data:image/svg+xml')
      // Plain transparency: a blend mode would have the browser redraw under it on every frame.
      expect(layer.style.mixBlendMode).toBe('')
    }
  })

  it('leaves night nearly bare: grain and no sheet', () => {
    render(<Grit scheme="night" />)
    expect(screen.getByTestId('grit').querySelectorAll('i')).toHaveLength(1)
  })
})
