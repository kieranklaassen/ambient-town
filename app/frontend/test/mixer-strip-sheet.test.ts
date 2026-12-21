import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it } from 'vitest'

import { FLAT_UNDER_ROWS, LOW_UNDER_ROWS, LOW_VIEW_LEAST_ROWS } from '@/pages/live/workstation-layout'

/*
  A strip of the Mix is laid out by the stylesheet: where the meter stands beside the fader, and
  what the strip leaves out as the bar gets lower. jsdom lays nothing out, so the tests of the
  strip itself (`device-strip.test.tsx`) cannot see any of it. These read the rules.
*/
const css = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/bar.css'), 'utf8')
const SHELL = '.workstation-shell.sg-grid '

/** What stands between the braces of the block that begins with `head`. */
function block(head: string, text = css): string {
  const start = text.indexOf(head)
  if (start < 0) throw new Error(`No rule begins ${head}`)
  const open = text.indexOf('{', start)
  let depth = 0
  for (let at = open; at < text.length; at++) {
    if (text[at] === '{') depth++
    if (text[at] === '}' && --depth === 0) return text.slice(open + 1, at)
  }
  throw new Error(`The rule that begins ${head} does not end`)
}

/** A length in px that the rule for `selector` gives `property`. */
function px(selector: string, property: string): number {
  const found = new RegExp(`(?:^|\\s)${property}: (\\d+)px`).exec(block(`${SHELL}${selector} {`))
  if (!found) throw new Error(`${selector} has no ${property} in px`)
  return Number(found[1])
}

/** The heights of the view at which a strip changes its layout, as the sheet has them. */
const STEPS = [...css.matchAll(/@container al-strips \(max-height: (\d+)px\) \{/g)].map((found) => Number(found[1]))
const step = (height: number) => block(`@container al-strips (max-height: ${height}px) {`)
/** How high a view of this many rows is. On a phone on its side the bar has up to a row less a pixel more: what the rows leave of the screen. */
const viewOf = (rows: number) => rows * 20

describe('the stylesheet of a mixer strip', () => {
  it('draws the meter and the reduction beside the fader on the fader\'s own scale, from its 0 dB down', () => {
    // `--scale-top` and `--scale-bottom` are what the fader says of where its line begins and ends, and
    // `--al-fader-over` is how much of that line lies over 0 dB, where a channel is full and its meter ends.
    const bars = block(`${SHELL}.al-strip__meter,\n${SHELL}.al-strip__gr {`)
    const line = '(100% - var(--scale-top) - var(--scale-bottom))'
    expect(bars).toContain(`block-size: calc(100% - var(--scale-top) - var(--scale-bottom) - ${line} * var(--al-fader-over));`)
    // They stand on the foot of the line, so what is left out is at the top.
    expect(bars).toContain('margin-block: auto var(--scale-bottom);')
  })

  it('leaves one thing out at a time as the view gets lower, tallest step first', () => {
    // A step is at the last pixel of a number of rows, with what a phone's screen leaves over them.
    expect(STEPS).toEqual([259, 202, 119, 79, 59])
    // The line under EQ and Comp closes up to its count and an arrow after them.
    expect(step(259)).toMatch(/\.al-strip__plates,[^{]*\.al-strip__effects \{\s*display: none;/)
    expect(step(259)).toMatch(/\.al-strip__count \{\s*display: block;/)
    expect(step(202)).toMatch(/\.al-strip__readings > \.al-strip__reading \{\s*display: none;/)
    // Mute and solo then stand side by side, after the pan.
    expect(step(202)).toMatch(/\.al-strip__switches \{\s*grid-template-columns: 1fr 1fr;/)
    // The head is one line, and what stood on its second goes with EQ and Comp. So does the count of effects:
    // beside the level it would read as one figure with it.
    expect(step(119)).toMatch(/\.al-strip__place,[^{]*\.al-strip__count,[^{]*\.al-strip__foot > \.al-strip__tools \{\s*display: none;/)
    expect(step(119)).toContain("grid-template: 'name name name' auto 'pan switches chain' auto 'fader fader fader' auto")
    expect(step(59)).toMatch(/\.al-strip__fader,[^{]*\.al-strip__chain \{\s*display: none;/)
  })

  it('keeps the pan of every strip down to three rows, as a dial in the line of mute and solo', () => {
    // The rows the page draws the smaller dial for are those of the step that gives it a column of that width.
    expect(viewOf(LOW_UNDER_ROWS - 1)).toBeLessThanOrEqual(202)
    expect(viewOf(LOW_UNDER_ROWS)).toBeGreaterThan(202)
    expect(block(`${SHELL}.al-strip__balance {`, step(202))).toContain('grid-template-columns: 28px 1fr;')
    expect(block(`${SHELL}.al-strip__pan {`, step(119))).toContain('grid-area: pan;')
    // Beside a chain a strip has no name and no way into the chain, and the pan is there all the same.
    expect(block(`${SHELL}.al-strip--side {`, step(119))).toContain("grid-template: 'pan switches' auto 'fader fader' auto")
    for (const height of STEPS.filter((height) => height >= viewOf(LOW_VIEW_LEAST_ROWS))) {
      expect(step(height)).not.toMatch(/\.al-strip__pan\b[^{}]*\{\s*display: none;/)
    }
  })

  it('leaves the edge of mute and solo to them, where the pan\'s box reaches over it', () => {
    const switches = block(`${SHELL}.al-strip__switches {`)
    expect(switches).toContain('position: relative;')
    expect(switches).toContain('z-index: 1;')
  })

  it('lays the lowest view out in one line: its rule weighs as much as the one for two lines before it', () => {
    const laid = `${SHELL}.al-strip[data-flat]:not(.al-strip--side) {`
    expect(block(laid, step(79))).toContain("grid-template: 'name pan switches switches' 1fr 'fader fader fader chain' 1fr")
    expect(block(laid, step(59))).toContain("grid-template: 'name switches' 1fr /")
  })

  it('leaves mute, solo and the name in the lowest view, and the level with the way into the chain down to three rows', () => {
    for (const height of STEPS) {
      // The parts a name has for its two lines are not the name: see below for what stands in their place.
      const kept = height >= viewOf(LOW_VIEW_LEAST_ROWS) + 19 ? /al-strip__(?:switches|switch|name(?!-part)|fader|chain)\b/ : /al-strip__(?:switches|switch|name(?!-part))\b/
      for (const rule of step(height).matchAll(/([^{}]+)\{([^{}]*)\}/g)) {
        if (/display: none/.test(rule[2])) expect(rule[1]).not.toMatch(kept)
      }
      // Where a view hides them, the words that were in them are drawn in one piece, and only with a last part to draw them.
      if (/al-strip__name-part[^{]*\{\s*display: none/.test(step(height))) {
        expect(block(`${SHELL}.al-strip__name-part--last::before {`, step(height))).toContain("content: attr(data-begin) ' '")
        expect(step(height)).toMatch(/\.al-strip__name-part:not\(:last-child\),[^{,]*\.al-strip__name-part--last > \.truncate \{\s*display: none;/)
      }
    }
  })

  it('keeps near 60 px of fader down to the height it lies flat at', () => {
    const row = Number(/--al-strip-row: (\d+)px/.exec(block(`${SHELL}.al-strip {`))![1])
    const head = px('.al-strip__head', 'block-size')
    const cell = Number(/block-size: (\d+)px/.exec(block(`${SHELL}:is(.al-strip__foot, .al-strip__tools) > .al-cell {`))![1])
    const [, over, under] = /padding: (\d+)px 0 (\d+)px/.exec(block(`${SHELL}.al-strip {`))!.map(Number)
    const air = px('.al-strip__balance,\n' + SHELL + '.al-strip__readings', 'margin-block-start')
    const edge = over + under + air + px('.al-strip__fade', 'margin-block-start') + px('.al-strip__foot', 'margin-block-start')
    /**
     * What a view of this height leaves the fader: mute stands over solo, two switches high, until they stand in one line,
     * and the way into the chain has a line of its own until it closes up. Beside its chain a strip has no such way.
     */
    const fader = (view: number, beside = false) =>
      view - edge - head - cell * (view > 259 && !beside ? 2 : 1) - (view > 202 ? 2 * row + 4 : row)
    for (const least of [260, 203, viewOf(FLAT_UNDER_ROWS)]) expect(fader(least)).toBeGreaterThanOrEqual(59)
    // A bar of its usual rows takes no step: it has every control of a strip, and the fader has more than half of its height.
    const clear = px('.al-bar-view:not([data-low]) > .al-chain-side', 'padding-block-start')
    for (const rows of [15, 16, 18]) {
      expect(viewOf(rows) - clear).toBeGreaterThan(259)
      expect(fader(viewOf(rows))).toBeGreaterThan(viewOf(rows) / 2)
      expect(fader(viewOf(rows) - clear, true)).toBeGreaterThan((viewOf(rows) - clear) / 2)
    }
  })

  it('leaves a switch that is on its colour under the pointer, and its edge', () => {
    // The hover rule outweighs the one for what is pressed, so it leaves that out.
    expect(css).toContain(`${SHELL}.al-strip__switch:hover:not(:disabled, [aria-pressed='true']) {`)
    expect(css).not.toMatch(/\.al-strip__switch:hover:not\(:disabled\) \{/)
    expect(block(`${SHELL}.al-strip__switch[aria-pressed='true'] {`)).not.toContain('border')
  })

  it('keeps what is read of a strip that is not heard: only its colour, its meter and the cap step back', () => {
    const stepped = [...css.matchAll(/([^{}]*\.al-strip\[data-quiet\][^{]*)\{([^{}]*)\}/g)].filter(([, , body]) => /opacity/.test(body))
    // The colour at its head, and the meter with the sign of its kind.
    expect(stepped).toHaveLength(2)
    for (const [, selector] of stepped) expect(selector).toMatch(/::before|al-strip__meters/)
  })
})
