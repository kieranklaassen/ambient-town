// Colours for the cover: the theme hands them over as hex, and a ground that
// fades from one to another, or a pool of colour that thins out to nothing,
// needs them mixed and given an alpha. Mixing is done in OKLab, where halfway
// between two colours looks halfway: a teal faded into a warm grey passes
// through no mud on the way.
//
// A colour that is not hex (a theme may one day name one another way) is left
// as it is: it is used whole where it would have been mixed, so a cover is
// always drawn. So is one that is no colour at all: a sound whose brush the
// theme has no colour for.

/** Red, green and blue, each 0 to 1, as the screen has them (sRGB). */
export type Rgb = readonly [number, number, number]

const HEX = /^#([0-9a-f]{3}|[0-9a-f]{6})$/i

/** A hex colour as red, green and blue; null for anything else. */
export function rgbOf(color: string): Rgb | null {
  if (typeof color !== 'string') return null
  const match = HEX.exec(color.trim())
  if (!match) return null
  const digits = match[1].length === 3 ? [...match[1]].map((digit) => digit + digit).join('') : match[1]
  const channel = (at: number) => parseInt(digits.slice(at, at + 2), 16) / 255
  return [channel(0), channel(2), channel(4)]
}

function hexOf(rgb: Rgb): string {
  const channel = (value: number) =>
    Math.round(Math.min(1, Math.max(0, value)) * 255)
      .toString(16)
      .padStart(2, '0')
  return `#${channel(rgb[0])}${channel(rgb[1])}${channel(rgb[2])}`
}

const toLinear = (value: number) => (value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4)
const toScreen = (value: number) => (value <= 0.0031308 ? value * 12.92 : 1.055 * value ** (1 / 2.4) - 0.055)

/** OKLab's lightness and its two colour axes. */
function labOf([red, green, blue]: Rgb): Rgb {
  const r = toLinear(red)
  const g = toLinear(green)
  const b = toLinear(blue)
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
  return [
    0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s,
  ]
}

function rgbOfLab([lightness, a, b]: Rgb): Rgb {
  const l = (lightness + 0.3963377774 * a + 0.2158037573 * b) ** 3
  const m = (lightness - 0.1055613458 * a - 0.0638541728 * b) ** 3
  const s = (lightness - 0.0894841775 * a - 1.291485548 * b) ** 3
  return [
    toScreen(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
    toScreen(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
    toScreen(-0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s),
  ]
}

/**
 * `from` with `share` of `to` mixed in: 0 is `from`, 1 is `to`. Where either
 * is not a hex colour nothing is mixed, and the nearer of the two is given.
 */
export function mix(from: string, to: string, share: number): string {
  const first = rgbOf(from)
  const second = rgbOf(to)
  if (!first || !second) return share < 0.5 ? from : to
  const a = labOf(first)
  const b = labOf(second)
  const at = Math.min(1, Math.max(0, share))
  return hexOf(rgbOfLab([a[0] + (b[0] - a[0]) * at, a[1] + (b[1] - a[1]) * at, a[2] + (b[2] - a[2]) * at]))
}

/** How much of a colour's lightness a tinted ground takes, against all of its hue. */
const TINT_LIGHTNESS = 0.22

/**
 * A ground taking on a colour: `share` of the colour's hue and strength, and
 * well under half as much of its lightness, so a dark ground becomes a deep
 * shade of the colour and a light one a pale shade, and what is drawn on it
 * in the colour itself still stands out. Where either is not a hex colour
 * the ground is given back as it is.
 */
export function tint(ground: string, color: string, share: number): string {
  const first = rgbOf(ground)
  const second = rgbOf(color)
  if (!first || !second) return ground
  const a = labOf(first)
  const b = labOf(second)
  const at = Math.min(1, Math.max(0, share))
  return hexOf(
    rgbOfLab([a[0] + (b[0] - a[0]) * at * TINT_LIGHTNESS, a[1] + (b[1] - a[1]) * at, a[2] + (b[2] - a[2]) * at]),
  )
}

/** How light a colour looks, 0 for black to 1 for white; a colour that is not hex counts as a mid grey. */
export function lightnessOf(color: string): number {
  const rgb = rgbOf(color)
  return rgb ? labOf(rgb)[0] : 0.5
}

/**
 * The colour at an alpha, as a canvas takes it. A gradient that thins a colour
 * out has to end on that same colour at no alpha: ending on plain
 * `transparent` would pass through grey on the way. A colour that is not hex
 * is given back whole, and ends on `transparent` all the same, so its pool is
 * still soft.
 */
export function withAlpha(color: string, alpha: number): string {
  const rgb = rgbOf(color)
  if (!rgb) return alpha <= 0 ? 'transparent' : color
  const channel = (value: number) => Math.round(value * 255)
  return `rgba(${channel(rgb[0])}, ${channel(rgb[1])}, ${channel(rgb[2])}, ${Math.min(1, Math.max(0, alpha)).toFixed(3)})`
}
