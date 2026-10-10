import { describe, expect, it } from 'vitest'

import { lightnessOf, mix, rgbOf, tint, withAlpha } from './cover-colour'

describe('the colours of the cover', () => {
  it('reads a hex colour, short or long, and nothing else', () => {
    expect(rgbOf('#ffffff')).toEqual([1, 1, 1])
    expect(rgbOf('#000')).toEqual([0, 0, 0])
    expect(rgbOf(' #FF0000 ')).toEqual([1, 0, 0])
    expect(rgbOf('rgb(255, 0, 0)')).toBeNull()
    expect(rgbOf('teal')).toBeNull()
    expect(rgbOf('#12345')).toBeNull()
  })

  it('mixes from one colour to the other, each end exactly itself', () => {
    expect(mix('#232826', '#5fb3a6', 0)).toBe('#232826')
    expect(mix('#232826', '#5fb3a6', 1)).toBe('#5fb3a6')
    // Out of range is the nearer end.
    expect(mix('#232826', '#5fb3a6', -1)).toBe('#232826')
    expect(mix('#232826', '#5fb3a6', 2)).toBe('#5fb3a6')
  })

  it('mixes where halfway looks halfway: a grey between black and white that is neither dark nor light', () => {
    const grey = mix('#000000', '#ffffff', 0.5)
    const [red, green, blue] = rgbOf(grey)!
    expect(red).toBe(green)
    expect(green).toBe(blue)
    // Halfway in plain numbers is #808080; halfway to the eye is darker than that.
    expect(red).toBeGreaterThan(0.3)
    expect(red).toBeLessThan(0.5)
    expect(lightnessOf(grey)).toBeCloseTo(0.5, 1)
  })

  it('says how light a colour looks', () => {
    expect(lightnessOf('#000000')).toBeCloseTo(0)
    expect(lightnessOf('#ffffff')).toBeCloseTo(1)
    expect(lightnessOf('#232826')).toBeLessThan(0.5)
    expect(lightnessOf('#fbfbf8')).toBeGreaterThan(0.5)
  })

  it('tints a ground with a colour: its hue, and little of its lightness', () => {
    const deep = tint('#232826', '#5fb3a6', 0.85)
    // A dark ground stays well under the colour itself, so a mark in the colour stands on it.
    expect(lightnessOf(deep)).toBeGreaterThan(lightnessOf('#232826'))
    expect(lightnessOf(deep)).toBeLessThan(lightnessOf('#5fb3a6') - 0.2)
    // It is the colour's hue: more green and blue than red, as the teal is.
    const [red, green, blue] = rgbOf(deep)!
    expect(green).toBeGreaterThan(red)
    expect(blue).toBeGreaterThan(red)
    // A light ground stays light.
    expect(lightnessOf(tint('#fbfbf8', '#7bbab8', 0.85))).toBeGreaterThan(0.85)
    expect(tint('#232826', '#5fb3a6', 0)).toBe('#232826')
  })

  it('gives a colour an alpha, and the same colour at none for a pool to thin out to', () => {
    expect(withAlpha('#5fb3a6', 0.5)).toBe('rgba(95, 179, 166, 0.500)')
    expect(withAlpha('#5fb3a6', 0)).toBe('rgba(95, 179, 166, 0.000)')
    expect(withAlpha('#5fb3a6', 3)).toBe('rgba(95, 179, 166, 1.000)')
  })

  it('leaves a colour that is not hex as it is, so a cover is drawn all the same', () => {
    expect(mix('teal', '#ffffff', 0.2)).toBe('teal')
    expect(mix('teal', '#ffffff', 0.8)).toBe('#ffffff')
    expect(tint('teal', '#ffffff', 0.5)).toBe('teal')
    expect(lightnessOf('teal')).toBe(0.5)
    expect(withAlpha('teal', 0.4)).toBe('teal')
    // Its pool still thins out to nothing.
    expect(withAlpha('teal', 0)).toBe('transparent')
  })
})
