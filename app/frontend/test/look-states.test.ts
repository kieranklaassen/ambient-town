// @vitest-environment jsdom
//
// What a part looks like where two states meet in it: on and not to be used, on and under the pointer, a small
// word on the ground the pointer gives it. Each state has a rule of its own, and which of two rules wins is a
// matter of their weights, that nobody sees in either rule. jsdom lays nothing out, but it does say which wins.
import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { afterAll, beforeAll, describe, expect, it } from 'vitest'

const here = dirname(fileURLToPath(import.meta.url))
const LOOK = join(here, '../pro/look')
const style = document.createElement('style')

/** The rules with one selector each. Of a list a browser weighs the selector that matches, and jsdom the heaviest there is. */
const apart = (css: string) =>
  css.replace(/([^{}]+)\{([^{}]*)\}/g, (_, list: string, sets: string) => {
    let depth = 0
    const names = [...list].map((char) => ((depth += char === '(' ? 1 : char === ')' ? -1 : 0), char === ',' && depth === 0 ? '\n' : char === '\n' ? ' ' : char)).join('')
    return names.split('\n').map((name) => `${name} {${sets}}`).join('\n')
  })

beforeAll(() => {
  // In the order the page has them: of two rules of one weight the later wins.
  const css = [...readFileSync(join(LOOK, 'index.css'), 'utf8').matchAll(/@import '(\.\/[^']+)'/g)]
    .map(([, name]) => readFileSync(join(LOOK, name), 'utf8').replace(/\/\*[\s\S]*?\*\//g, ''))
    .join('\n')
  // No pointer is over anything here, so `data-over` stands for it: an attribute weighs what `:hover` does.
  style.textContent = apart(css).replaceAll(':hover', '[data-over]')
  document.head.append(style)
})
afterAll(() => style.remove())

const NO_GROUND = /^(?:transparent|rgba\(0, 0, 0, 0\))$/

/** The look of the part marked `data-it` in this piece of the page. A colour comes back as the token it is written with. */
function look(html: string): CSSStyleDeclaration {
  document.body.innerHTML = `<div class="workstation-shell sg-grid">${html}</div>`
  return getComputedStyle(document.querySelector('[data-it]')!)
}

describe('a part that is on and not to be used now', () => {
  it('has a tick that says it is on and does not shine: its box lifted, its sign off as its word is', () => {
    const tick = (state: string) => look(`<button class="lm-tick" ${state}><i data-it></i>Hear myself</button>`)
    // The box is in `--pro-accent` and the sign in it in `--pro-on-accent`, whatever they are on it.
    const box = (state: string) => ['--pro-accent', '--pro-on-accent'].map((token) => tick(state).getPropertyValue(token))
    expect(tick('aria-pressed="true"').background).toContain('var(--pro-accent)')
    expect(box('aria-pressed="true"')).toEqual(['', ''])
    expect(tick('aria-pressed="true" disabled').background).toContain('var(--pro-accent)')
    expect(box('aria-pressed="true" disabled')).toEqual(['var(--al-press-chosen)', 'var(--pro-off)'])
    // One that is not on has an empty box, to be used or not.
    expect(box('aria-pressed="false" disabled')).toEqual(['', ''])
  })

  it('has a cell with no accent in it: lifted, and off in its words', () => {
    const cell = (more: string) => look(`<button class="al-cell al-cell--on" aria-pressed="true" ${more} data-it>EQ</button>`)
    expect(cell('').background).toMatch(/soft/)
    expect([cell('disabled').background, cell('disabled').color]).toEqual(['var(--pro-raised)', 'var(--pro-off)'])
    // A switch of the view has no ground while it is on, so it has none then either.
    expect(cell('data-view-switch disabled').color).toBe('var(--pro-off)')
    expect(cell('data-view-switch disabled').background).toMatch(NO_GROUND)
  })

  it('has Hear on a row that is off, but in the row in hand, where that ink is lost on the fill', () => {
    const hear = (row: string) =>
      look(`<div class="al-row ${row}"><button class="al-cell al-cell--on" aria-pressed="true" data-row-play disabled data-it></button></div>`)
    expect(hear('').color).toBe('var(--pro-off)')
    expect(hear('al-row--chosen').color).not.toBe('var(--pro-off)')
    // Neither has a ground of its own: the row is the ground.
    for (const row of ['', 'al-row--chosen']) expect(hear(row).background).toMatch(NO_GROUND)
  })
})

describe('a part that stands where it stands by itself', () => {
  it('is quiet wherever it is: a list in its word, a line in its fill and its figure', () => {
    for (const place of ['al-toolbar', 'al-chain', 'al-browser']) {
      const list = (state: string) => look(`<div class="${place}"><select class="lm-dropdown" ${state} data-it><option>Any</option></select></div>`).color
      expect(list('data-usual'), place).toBe('var(--al-press-muted)')
      expect(list(''), place).not.toBe('var(--al-press-muted)')
      expect(list('data-usual data-over'), place).not.toBe('var(--al-press-muted)')
      const line = (state: string) => look(`<div class="${place}"><pro-slider ${state} data-it></pro-slider></div>`)
      for (const token of ['--pro-accent', '--pro-text']) {
        expect(line('data-usual').getPropertyValue(token), place).toBe('var(--pro-muted)')
        expect(line('').getPropertyValue(token), place).toBe('')
      }
    }
  })

  it('keeps the colour of its sound in the lines of Randomize, a step under one that was moved', () => {
    const line = (state: string) => look(`<div class="al-chain"><div class="al-randomize__amounts"><pro-slider ${state} data-it></pro-slider></div></div>`)
    expect(line('').getPropertyValue('--pro-accent')).toContain('var(--al-sound-hue')
    expect(line('data-usual').getPropertyValue('--pro-accent')).toContain('var(--al-sound-hue')
    expect(line('data-usual').getPropertyValue('--pro-accent')).not.toBe(line('').getPropertyValue('--pro-accent'))
    // Its figure is quiet as any other.
    expect(line('data-usual').getPropertyValue('--pro-text')).toBe('var(--pro-muted)')
  })
})

describe('a part under the pointer', () => {
  it('stays on where it is on: Hear before and Hear after in the Clean window', () => {
    const action = (state: string) => look(`<button class="al-panel__action" ${state} data-it>Stop</button>`).background
    const on = action('aria-pressed="true"')
    expect(on).toMatch(/soft/)
    expect(action('aria-pressed="true" data-over')).toBe(on)
    expect(action('aria-pressed="false" data-over')).toBe('var(--al-press-over)')
  })

  it('has its small words in an ink that reads on the pointer\'s ground', () => {
    // `--pro-quiet-over` is lighter than any ground a muted word is measured on (`pro-tokens.test.ts`).
    expect(look('<div class="al-statusbar"><button class="al-cell" data-over>Find <span class="al-statusbar__key" data-it>K</span></button></div>').color).toBe('var(--pro-text)')
    expect(look('<div class="al-statusbar"><button class="al-cell al-load" data-over data-it><span class="al-load__name">CPU</span></button></div>').background).toBe('var(--pro-raised)')
    const line = (state: string) => look(`<button class="lm-list-row" ${state}><span class="lm-list-row__line" data-it>Play a sound from any spot</span></button>`).color
    expect([line(''), line('data-over')]).toEqual(['var(--pro-muted)', 'var(--pro-text)'])
  })
})

describe('the words of a chord', () => {
  it('are the ink a second word has on a pressed ground, for that is what they stand on', () => {
    for (const part of ['al-chord-card__place', 'al-chord-card__state', 'al-chord-card__numeral', 'al-chord-card__notes', 'al-chord__numeral'])
      expect(look(`<span class="${part}" data-it>iii</span>`).color, part).toBe('var(--al-press-muted)')
  })

  it('are whole on the fill of the swap that is chosen, the numeral told from the name by its weight', () => {
    const numeral = (state: string) =>
      look(`<div class="al-chords__swaps" style="color: rgb(1, 2, 3)"><button class="lm-choice__option" ${state} style="color: rgb(4, 5, 6)"><span class="al-chord"><span class="al-chord__numeral" data-it>iii</span></span></button></div>`)
    for (const state of ['aria-pressed="true"', 'aria-pressed="false" data-over']) {
      expect(numeral(state).color, state).toBe('rgb(4, 5, 6)')
      expect(numeral(state).fontWeight, state).toBe('400')
    }
    // Nothing makes it fainter than the name: at eight tenths it was under 4.5 to 1 in five themes.
    const page = readFileSync(join(here, '../entrypoints/application.css'), 'utf8')
    for (const [, selector, body] of page.matchAll(/([^{}]*al-chord__numeral[^{}]*)\{([^{}]*)\}/g)) expect(body, selector).not.toContain('opacity')
  })
})

describe('the key on a box of a map mode', () => {
  it('stands on the edge of a cell, and inside the corner of what says that it holds it', () => {
    const mark = (tall: string) => look(`<div class="al-map-box" ${tall}><span class="al-map-box__source" data-it>5</span></div>`).getPropertyValue('inset-block-start')
    expect(mark('')).toContain('-10px')
    expect(mark('data-holds="true"')).toBe('-1px')
  })
})
