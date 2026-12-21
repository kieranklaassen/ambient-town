// What the live page is drawn from reads in all nine schemes: words at 4.5 to
// 1 on every ground they stand on, the edge of a control at 3 to 1, and the
// four fills with a meaning far enough apart to be told by eye.

import { readdirSync, readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it } from 'vitest'

import { SCHEMES, isLightScheme } from '../pages/live/scheme-switch'
import { apart, colourOf, contrast, over, splitTop, tokensOf } from './scheme-colours'

const here = dirname(fileURLToPath(import.meta.url))
const LOOK = join(here, '../pro/look')

const GROUNDS = ['--pro-ground', '--pro-panel', '--pro-raised', '--pro-sunken'] as const
const WORDS = [
  '--pro-text',
  '--pro-muted',
  '--pro-accent',
  '--pro-danger',
  '--pro-warn',
  '--pro-solo',
  '--pro-mute',
  '--pro-automation',
  '--pro-note',
] as const
/** What is written on a fill, and the fill. */
const ON_FILLS = [
  ['--pro-on-accent', '--al-accent-fill'],
  ['--pro-on-record', '--pro-record'],
  ['--pro-on-mute', '--pro-mute-fill'],
  ['--pro-on-solo-fill', '--pro-solo-fill'],
] as const

describe.each(SCHEMES.map(({ scheme }) => scheme))('the tokens in %s', (scheme) => {
  const tokens = tokensOf(scheme, isLightScheme(scheme))
  const colour = (token: string) => colourOf(`var(${token})`, tokens)

  it('has words that read on every ground', () => {
    for (const word of WORDS) {
      for (const ground of GROUNDS) {
        expect(contrast(colour(word), colour(ground)), `${word} on ${ground}`).toBeGreaterThanOrEqual(4.5)
      }
    }
  })

  it('has an edge round a control that shows on every ground', () => {
    for (const ground of GROUNDS) {
      expect(contrast(colour('--pro-edge'), colour(ground)), `on ${ground}`).toBeGreaterThanOrEqual(3)
    }
  })

  it('has an accent that reads under the pointer, where a switch of the view has a ground too', () => {
    // `--pro-quiet-over` is a tenth of the ink it is under, which is then the ink of a switch that is on.
    const [r, g, b] = colour('--al-on-soft')
    expect(contrast([r, g, b, 1], over([r, g, b, 0.1], colour('--pro-panel')))).toBeGreaterThanOrEqual(4.5)
  })

  it('has words that read on what is pressed, under the pointer and chosen too', () => {
    for (const ground of ['--pro-ground', '--pro-panel', '--pro-raised']) {
      for (const press of ['--al-press', '--al-press-over', '--al-press-chosen']) {
        const under = over(colour(press), colour(ground))
        expect(contrast(colour('--pro-text'), under), `${press} on ${ground}`).toBeGreaterThanOrEqual(4.5)
        if (press === '--al-press') {
          expect(contrast(colour('--al-press-muted'), under), `a second word on ${ground}`).toBeGreaterThanOrEqual(4.5)
          // It has no edge, so the ground itself has to be seen.
          expect(contrast(under, colour(ground)), `the ground on ${ground}`).toBeGreaterThanOrEqual(1.14)
        }
      }
    }
  })

  it('has a ring on Record at rest that shows on the bar and in the frame round it', () => {
    for (const ground of ['--pro-ground', '--pro-panel']) {
      expect(contrast(colour('--al-record-ring'), colour(ground)), `on ${ground}`).toBeGreaterThanOrEqual(3)
    }
  })

  it('has words that read on a fill, and on the soft ground of a switch that is on', () => {
    for (const [word, fill] of ON_FILLS) {
      expect(contrast(colour(word), colour(fill)), `${word} on ${fill}`).toBeGreaterThanOrEqual(4.5)
    }
    for (const ground of ['--pro-panel', '--pro-raised', '--pro-sunken']) {
      const soft = over(colour('--pro-accent-soft'), colour(ground))
      expect(contrast(colour('--al-on-soft'), soft), `a switch on ${ground}`).toBeGreaterThanOrEqual(4.5)
    }
  })

  it('has fills that are told apart: chosen, solo, mute and record', () => {
    const fills = ['--al-accent-fill', '--pro-solo-fill', '--pro-mute-fill', '--pro-record']
    for (const [i, one] of fills.entries()) {
      for (const other of fills.slice(i + 1)) {
        expect(apart(colour(one), colour(other)), `${one} and ${other}`).toBeGreaterThanOrEqual(9.5)
      }
    }
  })
})

describe('the sheets of the look', () => {
  const sheets = readdirSync(LOOK)
    .filter((name) => name.endsWith('.css'))
    .map((name) => ({ name, css: readFileSync(join(LOOK, name), 'utf8').replace(/\/\*[\s\S]*?\*\//g, '') }))

  /** The selectors of every rule of a sheet, those in a query too. The steps of a `@keyframes` are none. */
  const selectorsOf = (css: string) =>
    [...css.replace(/@keyframes[^{]*\{(?:[^{}]*\{[^{}]*\})*\s*\}/g, '').matchAll(/([^{};]+)\{[^{}]*\}/g)].flatMap(([, selector]) =>
      splitTop(selector, ','),
    )

  it('is all under the shell, so nothing of it reaches another page', () => {
    expect(sheets.flatMap(({ css }) => selectorsOf(css)).length).toBeGreaterThan(1000)
    for (const { name, css } of sheets) {
      expect(selectorsOf(css).filter((one) => !/^\.workstation-shell\.sg-grid(?![\w-])/.test(one)), name).toEqual([])
    }
  })

  it('is in no layer, so a rule of it decides over the utilities a cell is written with', () => {
    for (const { name, css } of sheets) expect(css, name).not.toMatch(/@layer|@import[^;]*\blayer\b/)
  })

  it('writes nothing under 11 px', () => {
    expect(sheets.length).toBeGreaterThan(1)
    for (const { name, css } of sheets) {
      const small = [...css.matchAll(/font(?:-size)?:[^;]*?\b(\d+(?:\.\d+)?)px/g)].filter(([, px]) => Number(px) < 11)
      expect(small.map(([rule]) => rule), name).toEqual([])
    }
  })

  it('writes down no colour of a scheme: every one is a token', () => {
    for (const { name, css } of sheets) {
      const written = [...css.matchAll(/(?:^|[\s:,(])(#[0-9a-f]{3,8})\b/gi)].map(([, hex]) => hex)
      expect(written, name).toEqual([])
      // browser.css lays black and white over pictures, which are of no scheme.
      if (name !== 'browser.css') expect(css, name).not.toMatch(/\b(?:rgba?|hsla?)\(/i)
    }
  })
})
