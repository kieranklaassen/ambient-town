// The colour of a factory bass, drum loop or glitch loop: the class its glyph
// wears, and the stylesheet's colour for it, which is its chip's.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { describe, expect, it } from 'vitest'

import { SOUND_FAMILIES, soundFamily } from '@/audio/families'
import { FACTORY_SAMPLES, endsInTime } from '@/audio/factory-sounds'
import { familyHueClass, kindHue, soundKindLabel } from '@/pages/live/family-hue'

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

  it('names the colour a sound is known by before it is painted: its family\u2019s, or its kind\u2019s', () => {
    for (const family of SOUND_FAMILIES) {
      const one = FACTORY_SAMPLES.find((sample) => soundFamily(sample.id) === family)!
      expect(kindHue(one.sound.kind, one.id)).toBe(`var(--al-kind-${family})`)
    }
    // Every kind the bank has is given a colour of its own by the stylesheet.
    for (const kind of new Set(FACTORY_SAMPLES.map((sample) => sample.sound.kind))) {
      expect(kindHue(kind, null)).toBe(`var(--al-kind-${kind})`)
      expect(css, kind).toContain(`--al-kind-${kind}:`)
    }
  })

  it('calls a beat that keeps time and ends a fill, and every other sound by its kind', () => {
    const fills = FACTORY_SAMPLES.filter((sample) => sample.sound.kind === 'beat' && endsInTime(sample.id))
    expect(fills.map((sample) => sample.sound.number)).toEqual([437, 438, 439, 440, 441, 442])
    for (const fill of fills) expect(soundKindLabel('beat', fill.id), fill.name).toBe('Fill')
    // A groove comes round, and is a loop; a rise ends too, and is of a kind that was never called a loop.
    const numbered = (number: number) => FACTORY_SAMPLES.find((sample) => sample.sound.number === number)!
    expect(soundKindLabel('beat', numbered(401).id)).toBe('Beat loop')
    expect(soundKindLabel('texture', numbered(472).id)).toBe('Texture')
    expect(soundKindLabel('oneshot', numbered(476).id)).toBe('One-shot')
    // A sound of the library, and what has no sample at all.
    expect(soundKindLabel('beat', 7)).toBe('Beat loop')
    expect(soundKindLabel('beat', null)).toBe('Beat loop')
  })
})
