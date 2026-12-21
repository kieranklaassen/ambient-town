// The colours a scheme gives the live page, worked out from the sheets as a
// browser would: the kit's `--lm-*` for the scheme, then the page's own
// tokens over them. It reads what the tokens are written in (a hex colour, an
// rgb(), a var(), a color-mix() in sRGB) and throws on anything else, so a
// token written another way fails here and is not passed over.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const here = dirname(fileURLToPath(import.meta.url))
const KIT = join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/react/styles.css')
const PAGE = [join(here, '../entrypoints/application.css'), join(here, '../pro/tokens.css')]

/** Red, green, blue and how solid it is, each from 0 to 1. */
export type Colour = readonly [number, number, number, number]

const bare = (css: string) => css.replace(/\/\*[\s\S]*?\*\//g, '')

/** Every rule outside a query, in order: its selectors and what it declares of custom properties. */
function rulesOf(css: string): { selectors: string[]; tokens: [string, string][] }[] {
  const rules: { selectors: string[]; tokens: [string, string][] }[] = []
  for (const [, selector, body] of bare(css).matchAll(/(?:^|[}\n;])\s*([^{}@;]+)\{([^{}]*)\}/g)) {
    const tokens = [...body.matchAll(/(--[a-z0-9-]+)\s*:\s*([^;]+);?/g)].map(([, name, value]): [string, string] => [
      name,
      value.trim(),
    ])
    if (tokens.length > 0) rules.push({ selectors: splitTop(selector, ','), tokens })
  }
  return rules
}

/** Splits at a mark that is not inside brackets. */
export function splitTop(text: string, mark: string): string[] {
  const parts: string[] = []
  let depth = 0
  let from = 0
  for (let i = 0; i < text.length; i++) {
    if (text[i] === '(') depth++
    else if (text[i] === ')') depth--
    else if (text[i] === mark && depth === 0) {
      parts.push(text.slice(from, i).trim())
      from = i + 1
    }
  }
  parts.push(text.slice(from).trim())
  return parts
}

const kitRules = rulesOf(readFileSync(KIT, 'utf8'))
const pageRules = PAGE.flatMap((path) => rulesOf(readFileSync(path, 'utf8')))

/** Whether a selector is the shell itself in this scheme, and not something inside it. */
function isShell(selector: string, scheme: string, light: boolean): boolean {
  if (/[\s>+~]/.test(selector.replace(/\([^)]*\)/g, ''))) return false
  const named = [...selector.matchAll(/data-lm-theme='([a-z]+)'/g)].map(([, name]) => name)
  if (named.length > 0 && !named.includes(scheme)) return false
  const kind = /data-pro-scheme='([a-z-]+)'/.exec(selector)?.[1]
  if (kind !== undefined && kind !== (light ? 'own-light' : 'own')) return false
  return /^\.workstation-shell/.test(selector) || /^\[data-lm-theme/.test(selector)
}

/** What the scheme's custom properties are on the shell, as they are written. */
export function tokensOf(scheme: string, light: boolean): Map<string, string> {
  const tokens = new Map<string, string>()
  for (const rule of [...kitRules, ...pageRules]) {
    if (rule.selectors.some((selector) => isShell(selector, scheme, light))) {
      for (const [name, value] of rule.tokens) tokens.set(name, value)
    }
  }
  return tokens
}

/** The colour a written value comes to with these tokens. */
export function colourOf(value: string, tokens: ReadonlyMap<string, string>): Colour {
  const text = value.trim()
  if (text === 'black') return [0, 0, 0, 1]
  if (text === 'white') return [1, 1, 1, 1]
  if (text === 'transparent') return [0, 0, 0, 0]
  const hex = /^#([0-9a-f]{3,8})$/i.exec(text)?.[1]
  if (hex) {
    const full = hex.length <= 4 ? [...hex].map((digit) => digit + digit).join('') : hex
    const at = (i: number) => Number.parseInt(full.slice(i, i + 2), 16) / 255
    return [at(0), at(2), at(4), full.length === 8 ? at(6) : 1]
  }
  const call = /^([a-z-]+)\(([\s\S]*)\)$/.exec(text)
  if (!call) throw new Error(`not a colour this reads: ${text}`)
  const [, name, inside] = call
  if (name === 'var') {
    const [token, ...rest] = splitTop(inside, ',')
    const held = tokens.get(token)
    if (held !== undefined) return colourOf(held, tokens)
    if (rest.length === 0) throw new Error(`no ${token}`)
    return colourOf(rest.join(','), tokens)
  }
  if (name === 'rgb' || name === 'rgba') {
    const [r, g, b, a = '1'] = inside.split(/[\s,/]+/).filter(Boolean)
    return [Number(r) / 255, Number(g) / 255, Number(b) / 255, a.endsWith('%') ? Number.parseFloat(a) / 100 : Number(a)]
  }
  if (name === 'color-mix') {
    const [space, first, second] = splitTop(inside, ',')
    if (space !== 'in srgb') throw new Error(`mixed ${space}`)
    const one = shared(first, tokens)
    const two = shared(second, tokens)
    const share = one.share ?? (two.share === null ? 0.5 : 1 - two.share)
    const [a, b] = [colourOf(one.colour, tokens), colourOf(two.colour, tokens)]
    const alpha = a[3] * share + b[3] * (1 - share)
    const channel = (i: number) => (alpha === 0 ? 0 : (a[i] * a[3] * share + b[i] * b[3] * (1 - share)) / alpha)
    return [channel(0), channel(1), channel(2), alpha]
  }
  throw new Error(`not a colour this reads: ${text}`)
}

/** A colour of a mix and the share it has, where one is given. */
function shared(text: string, tokens: ReadonlyMap<string, string>): { colour: string; share: number | null } {
  const spelled = text.replace(/\s+var\((--[a-z0-9-]+)\)$/, (whole, token: string) => {
    const value = tokens.get(token)
    return value?.endsWith('%') ? ` ${value}` : whole
  })
  const match = /^([\s\S]*?)\s+([\d.]+)%$/.exec(spelled)
  return match ? { colour: match[1], share: Number(match[2]) / 100 } : { colour: spelled, share: null }
}

/** A colour laid over a ground. */
export function over(top: Colour, ground: Colour): Colour {
  const mix = (i: number) => top[i] * top[3] + ground[i] * (1 - top[3])
  return [mix(0), mix(1), mix(2), 1]
}

const linear = (part: number) => (part <= 0.04045 ? part / 12.92 : ((part + 0.055) / 1.055) ** 2.4)

/** The contrast of two solid colours, from 1 to 21, as WCAG 2 works it out. */
export function contrast(a: Colour, b: Colour): number {
  const light = ([r, g, bl]: Colour) => 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(bl)
  const [high, low] = [light(a), light(b)].sort((x, y) => y - x)
  return (high + 0.05) / (low + 0.05)
}

/** How far apart two colours are to the eye: their distance in OKLab, times a hundred. */
export function apart(a: Colour, b: Colour): number {
  const lab = ([red, green, blue]: Colour) => {
    const [r, g, bl] = [linear(red), linear(green), linear(blue)]
    const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * bl)
    const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * bl)
    const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * bl)
    return [
      0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s,
      1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s,
      0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s,
    ]
  }
  const [p, q] = [lab(a), lab(b)]
  return 100 * Math.hypot(p[0] - q[0], p[1] - q[1], p[2] - q[2])
}
