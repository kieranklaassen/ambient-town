// The light of a sound on the glass: its own colour, which is that of the instrument's plate, brought to
// where it is seen as light on dark glass and on pale. Pure arithmetic on red, green and blue from 0 to 255.

export type Rgb = readonly [red: number, green: number, blue: number]

/** A hue, how strong it is and how light, the last two 0..1. */
type Hsl = readonly [hue: number, strength: number, light: number]

export function hexRgb(hex: string): Rgb | null {
  const found = /^#([0-9a-f]{6})$/i.exec(hex.trim())
  if (!found) return null
  const value = Number.parseInt(found[1]!, 16)
  return [(value >> 16) & 255, (value >> 8) & 255, value & 255]
}

function hslOf([red, green, blue]: Rgb): Hsl {
  const [r, g, b] = [red / 255, green / 255, blue / 255]
  const most = Math.max(r, g, b)
  const least = Math.min(r, g, b)
  const light = (most + least) / 2
  const span = most - least
  if (span === 0) return [0, 0, light]
  const strength = span / (1 - Math.abs(2 * light - 1))
  const hue = most === r ? ((g - b) / span + 6) % 6 : most === g ? (b - r) / span + 2 : (r - g) / span + 4
  return [hue * 60, strength, light]
}

function rgbOf([hue, strength, light]: Hsl): Rgb {
  const part = (offset: number) => {
    const at = (offset + hue / 30) % 12
    return Math.round(255 * (light - strength * Math.min(light, 1 - light) * Math.max(-1, Math.min(at - 3, 9 - at, 1))))
  }
  return [part(0), part(8), part(4)]
}

/** How light a colour looks, 0..1. */
export const lightness = ([red, green, blue]: Rgb): number => (0.2126 * red + 0.7152 * green + 0.0722 * blue) / 255

const between = (value: number, least: number, most: number) => Math.min(most, Math.max(least, value))

/** A plate with less colour in it than this is cream, grey or black: its accent is what it is known by. */
const COLOURED = 0.28

/**
 * The light of an instrument by the colours of its plate; `other` is the light of one with no plate. On
 * dark glass it is bright enough to be seen as light, on pale glass a tint of it round a white heart.
 */
export function soundLight(skin: { plate: string; accent: string } | null | undefined, other: Rgb, dark: boolean): Rgb {
  const plate = skin ? hexRgb(skin.plate) : null
  const accent = skin ? hexRgb(skin.accent) : null
  // How much colour there is to see: a strong hue that is nearly white or nearly black shows none.
  const shown = (colour: Rgb | null) => (colour ? (Math.max(...colour) - Math.min(...colour)) / 255 : 0)
  const own = shown(plate) >= COLOURED ? plate : shown(accent) >= shown(plate) ? accent : plate
  const [hue, strength, light] = hslOf(own ?? other)
  return dark ? rgbOf([hue, between(strength, 0.35, 0.9), between(light, 0.64, 0.76)]) : rgbOf([hue, between(strength, 0.5, 0.8), between(light, 0.56, 0.64)])
}

export const rgba = ([red, green, blue]: Rgb, alpha: number): string => `rgb(${red} ${green} ${blue} / ${alpha})`

export const mixed = (from: Rgb, to: Rgb, share: number): Rgb =>
  [0, 1, 2].map((at) => Math.round(from[at]! + (to[at]! - from[at]!) * share)) as unknown as Rgb
