import { describe, expect, it } from 'vitest'

import { INSTRUMENT_SKINS } from '../instrument-skins'
import { type Rgb, hexRgb, lightness, mixed, soundLight } from './glass-colour'

const OTHER: Rgb = [190, 130, 220]

describe('the light of a sound', () => {
  it('is bright on dark glass and deeper on pale, for every instrument there is a plate of', () => {
    for (const skin of Object.values(INSTRUMENT_SKINS)) {
      if (!skin) continue
      const [onDark, onPale] = [soundLight(skin, OTHER, true), soundLight(skin, OTHER, false)]
      expect(Math.max(...onDark)).toBeGreaterThan(165)
      expect(Math.min(...onPale)).toBeLessThan(150)
    }
  })

  it('is the plate\'s own colour, and the accent\'s where the plate has none', () => {
    const [red, green, blue] = soundLight({ plate: '#1d4fa8', accent: '#ffcc00' }, OTHER, true)
    expect(blue).toBeGreaterThan(red)
    expect(blue).toBeGreaterThan(green)
    const cream = soundLight({ plate: '#efe9dc', accent: '#d8432f' }, OTHER, true)
    expect(cream[0]).toBeGreaterThan(cream[2])
  })

  it('is the light of the Keys where there is no plate', () => {
    const [red, green, blue] = soundLight(null, OTHER, true)
    expect(blue).toBeGreaterThan(green)
    expect(red).toBeGreaterThan(green)
  })

  it('reads and mixes colours', () => {
    expect(hexRgb('#ff8000')).toEqual([255, 128, 0])
    expect(hexRgb('red')).toBeNull()
    expect(mixed([0, 0, 0], [200, 100, 50], 0.5)).toEqual([100, 50, 25])
    expect(lightness([255, 255, 255])).toBeCloseTo(1)
  })
})
