// The landing page carries none of the instrument's stylesheet, so the handful of each kit
// theme's colours it uses are copied into its own (entrypoints/welcome.css). They are held
// here against the kit: a theme retuned there fails here until it is copied again.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it } from 'vitest'

import { themes, type LiveMixToken } from '@kieranklaassen/live-mix/react'

import { DEFAULT_SCHEME, SCHEMES } from '../pages/live/scheme-switch'

const here = dirname(fileURLToPath(import.meta.url))
const css = readFileSync(join(here, '../entrypoints/welcome.css'), 'utf8')

/** The kit tokens one theme's block sets, by name without the `--lm-`. */
function copied(scheme: string): Map<string, string> {
  const match = new RegExp(`\\[data-lm-theme='${scheme}'\\] \\{([^}]*--lm-bg[^}]*)\\}`).exec(css)
  if (!match) throw new Error(`welcome.css has no block of colours for ${scheme}`)
  return new Map([...match[1].matchAll(/--lm-([a-z0-9-]+):\s*([^;]+);/g)].map(([, token, value]) => [token, value.trim()]))
}

const read = new Set([...css.matchAll(/var\(--lm-([a-z0-9-]+)[,)]/g)].map(([, token]) => token))

describe('welcome.css', () => {
  it.each(SCHEMES.map((entry) => entry.scheme))('carries the %s theme as the kit has it', (scheme) => {
    const tokens = copied(scheme)
    expect(tokens.size).toBeGreaterThan(0)
    for (const [token, value] of tokens) {
      expect(value.toLowerCase(), `--lm-${token} in ${scheme}`).toBe(themes[scheme][token as LiveMixToken].toLowerCase())
    }
  })

  it('sets the same tokens in every theme, and every one the page reads', () => {
    const first = [...copied(DEFAULT_SCHEME).keys()]
    for (const { scheme } of SCHEMES) expect([...copied(scheme).keys()], scheme).toEqual(first)
    expect([...read].filter((token) => !first.includes(token))).toEqual([])
  })

  it('tells the browser which themes are light, and the rule for all of them does not undo it', () => {
    // Every rule here that sets color-scheme matches the root element with the same weight
    // (`:root`, or one attribute), so for a theme the last one that names it decides.
    const rules = [...css.matchAll(/([^{}]+)\{[^{}]*color-scheme:\s*(light|dark)[^{}]*\}/g)].map(([, selectors, scheme]) => ({
      selectors: selectors.replace(/\/\*[\s\S]*?\*\//g, '').split(',').map((selector) => selector.trim()),
      scheme,
    }))
    const told = (scheme: string) => rules.filter((rule) => rule.selectors.some((selector) => selector === ':root' || selector === `[data-lm-theme='${scheme}']`)).at(-1)?.scheme
    // A theme is light when its page is: the kit's own background says which.
    const light = (scheme: (typeof SCHEMES)[number]['scheme']) => {
      const [red, green, blue] = [1, 3, 5].map((at) => parseInt(themes[scheme].bg.slice(at, at + 2), 16))
      return 0.2126 * red + 0.7152 * green + 0.0722 * blue > 128
    }

    for (const { scheme } of SCHEMES) expect(told(scheme), scheme).toBe(light(scheme) ? 'light' : 'dark')
    expect(SCHEMES.filter(({ scheme }) => light(scheme)).length).toBeGreaterThan(0)
  })

  it('is the default theme before any is chosen', () => {
    expect(css).toContain(`:root,\n[data-lm-theme='${DEFAULT_SCHEME}'] {`)
  })
})
