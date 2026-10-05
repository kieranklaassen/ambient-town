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

  it('is the default theme before any is chosen', () => {
    expect(css).toContain(`:root,\n[data-lm-theme='${DEFAULT_SCHEME}'] {`)
  })
})
