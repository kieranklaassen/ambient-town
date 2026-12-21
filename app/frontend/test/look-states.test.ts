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
  it('has a tick whose box is off, as its word is', () => {
    const tick = (state: string) => look(`<button class="lm-tick" aria-pressed="true" ${state}><i data-it></i>Hear myself</button>`)
    // The box and its edge are both in `--pro-accent`, whatever that is on it.
    expect(tick('').background).toContain('var(--pro-accent)')
    expect(tick('').getPropertyValue('--pro-accent')).toBe('')
    expect(tick('disabled').background).toContain('var(--pro-accent)')
    expect(tick('disabled').getPropertyValue('--pro-accent')).toBe('var(--pro-off)')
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

describe('a name that is picked by', () => {
  const page = readFileSync(join(here, '../entrypoints/application.css'), 'utf8')
  const bar = readFileSync(join(LOOK, 'bar.css'), 'utf8')

  it('has its dots under it on a swap of a chord, in a bar of any height', () => {
    const swaps = [...page.matchAll(/\n *\.al-chord \{([^}]*)\}/g)].map(([, sets]) => sets)
    expect(swaps[0]).toMatch(/flex-direction: column;/)
    // Beside the name they would lie on the name of the next chord.
    for (const sets of swaps.slice(1)) expect(sets).not.toMatch(/flex-direction/)
    expect(bar).not.toMatch(/\.al-chord \{[^}]*flex-direction/)
  })

  it('is whole for a scale where the tuning stands beside it, which gives way', () => {
    const lowest = bar.slice(bar.indexOf('@container play (max-height: 130px) {'))
    expect(lowest).toMatch(/\.al-play__scale \{\s*flex: 1 0 auto;/)
    expect(lowest).toMatch(/\.al-play__tuning \{\s*flex: 0 1 auto;\s*min-inline-size: 0;/)
  })
})
