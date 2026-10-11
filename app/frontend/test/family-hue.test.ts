// The colour of a factory bass, drum loop or glitch loop: the class its glyph
// wears, and the stylesheet's colour for it, which is its chip's.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { describe, expect, it } from 'vitest'

import { SOUND_FAMILIES, soundFamily } from '@/audio/families'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { familyHueClass } from '@/pages/live/family-hue'

const css = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../entrypoints/application.css'), 'utf8')

describe('the colour of a family of factory sounds', () => {
  it('gives the glyph of a sound of a family that family’s class, and any other sound none', () => {
    for (const family of SOUND_FAMILIES) {
      const one = FACTORY_SAMPLES.find((sample) => soundFamily(sample.id) === family)
      expect(one, family).toBeDefined()
      expect(familyHueClass(one!.id)).toBe(`al-family--${family}`)
    }
    const plain = FACTORY_SAMPLES.find((sample) => soundFamily(sample.id) === undefined)!
    expect(familyHueClass(plain.id)).toBe('')
    // A sample of the library, a take: not a factory sound at all.
    expect(familyHueClass(7)).toBe('')
  })

  it('has one colour for each family in the stylesheet, on its chip and on its glyph, made of the theme’s tokens', () => {
    for (const family of SOUND_FAMILIES) {
      const made = css.match(new RegExp(`--al-kind-${family}: (color-mix\\([^;]+);`))
      expect(made, family).not.toBeNull()
      expect(made![1]).not.toMatch(/#[0-9a-f]{3,8}\b/i)
      expect(css).toContain(`[data-testid^='sample-kind-'][data-testid$='-${family}'] { --al-kind: var(--al-kind-${family}); }`)
      expect(css).toContain(`.workstation-shell .al-family--${family} { color: var(--al-kind-${family}); }`)
    }
  })
})
