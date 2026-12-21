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

describe('one quiet ink for one ground', () => {
  /** What a custom property is on the part marked `data-it`, set there or handed down to it. */
  const given = (html: string, name: string) => look(html).getPropertyValue(name)
  const ROWS: Record<string, (state: string) => string> = {
    'a row of the browser': (state) => `<div class="al-browser"><div class="al-row" ${state} data-it></div></div>`,
    'a row of a menu': (state) => `<div class="al-context-menu"><button class="al-menu__row" ${state} data-it></button></div>`,
    'a row of a picker': (state) => `<div class="al-pick"><button class="al-pick__row" ${state} data-it></button></div>`,
    'a row of Find': (state) => `<div class="al-palette"><button class="al-palette__row" ${state} data-it></button></div>`,
    'a way': (state) => `<button class="al-ways__row" ${state} data-it></button>`,
    'a line of the settings': (state) => `<div class="al-panel"><button class="al-panel__line" ${state} data-it></button></div>`,
    'a cell': (state) => `<button class="al-cell" ${state} data-it></button>`,
    'a tick': (state) => `<button class="lm-tick" ${state} data-it></button>`,
    'a row of a list': (state) => `<button class="lm-list-row" ${state} data-it></button>`,
  }

  it('has more of the ink on a row the pointer lays a ground on, and is muted where there is none', () => {
    for (const [name, row] of Object.entries(ROWS)) {
      expect(given(row(''), '--pro-muted'), name).toBe('')
      expect(given(row('data-over'), '--pro-muted'), name).toBe('var(--al-press-muted)')
    }
  })

  it('has more of the ink on what is pressed, and the whole of it there under the pointer', () => {
    for (const html of [
      (state: string) => `<button class="lm-plain-action" ${state} data-it></button>`,
      (state: string) => `<div class="al-panel"><button class="al-panel__action" ${state} data-it></button></div>`,
    ]) {
      expect(given(html(''), '--pro-muted')).toBe('var(--al-press-muted)')
      expect(given(html('data-over'), '--pro-muted')).toBe('var(--pro-text)')
      expect(given(html('data-over'), '--al-press-muted')).toBe('var(--pro-text)')
    }
    // The chosen one of a choice is a fill with an ink of its own, so it has nothing given anew.
    const option = (state: string) => `<div class="lm-choice"><button class="lm-choice__option" ${state} data-it></button></div>`
    expect(given(option('aria-pressed="false" data-over'), '--al-press-muted')).toBe('var(--pro-text)')
    expect(given(option('aria-pressed="true" data-over'), '--al-press-muted')).toBe('')
  })

  it('has the letters a search found, on a row under the pointer, in the accent that reads there', () => {
    for (const name of ['a row of the browser', 'a row of a picker', 'a row of Find']) {
      expect(given(ROWS[name](''), '--pro-accent'), name).toBe('')
      expect(given(ROWS[name]('data-over'), '--pro-accent'), name).toBe('var(--al-on-soft)')
    }
  })

  it('has what is out of use in the ink for a sheet on every sheet, and in the ink for a pane elsewhere', () => {
    for (const sheet of ['al-context-menu', 'al-pick', 'al-palette', 'al-sheet', 'al-note-panel', 'al-panel', 'al-sketch-question'])
      expect(given(`<div class="${sheet}" data-it></div>`, '--pro-off'), sheet).toBe('var(--al-off-raised)')
    expect(given('<button class="al-cell" disabled data-it></button>', '--pro-off')).toBe('')
    // A cell that is on and not to be used is lifted, so it has the ground of a sheet.
    expect(given('<button class="al-cell al-cell--on" disabled data-it></button>', '--pro-off')).toBe('var(--al-off-raised)')
  })

  it('has the quiet words of what plays the Keys in the ink that reads there, and in the accent what is on', () => {
    const sheet = (part: string) => look(`<div class="lm-kept-sheet al-inputs">${part}</div>`)
    expect(sheet('<span class="lm-sheet-part__state" data-it>Off</span>').color).toBe('var(--pro-muted)')
    expect(sheet('<span class="lm-sheet-part__state" data-on data-it>Playing the Keys</span>').color).not.toBe('var(--pro-muted)')
  })

  it('has one ground at the fold of a row under the pointer: the row\'s', () => {
    expect(look('<div class="al-row" data-over><button class="al-row__fold" data-it></button></div>').background).toMatch(NO_GROUND)
  })
})

describe('a switch in a group that shares one frame', () => {
  it('has its soft ground on the bar\'s own, so its word reads as on any other switch', () => {
    const loop = look('<div class="al-topbar"><div class="lm-joined al-transport__play"><button class="lm-plain-action" data-on data-testid="transport-loop" data-it>Loop</button></div></div>')
    expect(loop.background).toMatch(/var\(--pro-accent-soft\).*var\(--pro-panel\)/)
  })
})

describe('a strip that is not heard', () => {
  it('keeps what it is found by whole, its sign and its name, and steps back in its meter', () => {
    const strip = (part: string) => look(`<div class="al-strip" data-quiet>${part}</div>`)
    expect(strip('<span class="al-strip__sign"><svg data-it></svg></span>').opacity).toBe('1')
    expect(Number(strip('<div class="al-strip__meters" data-it></div>').opacity)).toBeLessThan(1)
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
    const mark = (holds: string, side = 'inset-block-start') => look(`<div class="al-map-box" ${holds}><span class="al-map-box__source" data-it>5</span></div>`).getPropertyValue(side)
    expect(mark('')).toContain('-10px')
    expect(mark('data-holds="wide"')).toBe('-1px')
    expect(mark('data-holds="dial"')).toBe('-1px')
    // A dial alone has its key at its side, off the line that says where it stands. A wider one has it clear of the box beside it.
    expect(mark('data-holds="dial"', 'inset-inline-end')).toBe('-1px')
    expect(mark('data-holds="wide"', 'inset-inline-end')).toBe('6px')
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
