import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it } from 'vitest'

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
/** How high a view of this many rows is, less the rule over the row of tabs. */
const viewOf = (rows: number) => rows * 20 - 1

describe('the stylesheet of a mixer strip', () => {
  it('draws the meter and the reduction beside the fader on the fader\'s own scale, from its 0 dB down', () => {
    // `--scale-top` and `--scale-bottom` are what the fader says of where its line begins and ends, and
    // `--al-fader-over` is how much of that line lies over 0 dB, where a channel is full and its meter ends.
    const bars = block(`${SHELL}:is(.al-strip__meter, .al-strip__gr) {`)
    const line = '(100% - var(--scale-top) - var(--scale-bottom))'
    expect(bars).toContain(`block-size: calc(100% - var(--scale-top) - var(--scale-bottom) - ${line} * var(--al-fader-over));`)
    // They stand on the foot of the line, so what is left out is at the top.
    expect(bars).toContain('margin-block: auto var(--scale-bottom);')
  })

  it('leaves one thing out at a time as the view gets lower, tallest step first', () => {
    expect(STEPS).toEqual([279, 239, 199, 149, 129, 88, 64, 59])
    // The pan keeps its knob and loses its number.
    expect(step(279)).toMatch(/\.al-strip__pan \{\s*block-size: 32px;\s*overflow: clip;/)
    expect(step(239)).toMatch(/\.al-strip:not\(\.al-strip--wide\) > \.al-strip__foot,[^{]*\{\s*display: none;/)
    expect(step(199)).toMatch(/:is\(\.al-strip__pan, \.al-strip__readings\) \{\s*display: none;/)
    expect(step(149)).toMatch(/\.al-strip:not\(\.al-strip--side\) > \.al-strip__fader \{\s*display: none;/)
    expect(step(129)).toMatch(/\.al-strip--side > \.al-strip__fader \{\s*display: none;/)
    expect(step(88)).toMatch(/\.al-strip__head \{\s*display: none;/)
    expect(step(59)).toMatch(/\.al-strip \{\s*flex-direction: row;/)
  })

  it('leaves mute, solo and the name in the lowest view', () => {
    for (const height of STEPS) {
      for (const rule of step(height).matchAll(/([^{}]+)\{([^{}]*)\}/g)) {
        if (/display: none/.test(rule[2])) expect(rule[1]).not.toMatch(/al-strip__(?:switches|switch|name)\b/)
      }
    }
  })

  it('keeps near 60 px of fader down to the height it goes at', () => {
    const head = px('.al-strip__head', 'block-size')
    const switches = px(':is(.al-strip__switches, .al-strip__foot)', 'block-size') + px(':is(.al-strip__switches, .al-strip__foot)', 'margin-block-start')
    const name = px('.al-strip__name', 'block-size') + /margin: (\d+)px 0 0/.exec(block(`${SHELL}.al-strip__name {`))!.map(Number)[1]
    const edge = /padding: (\d+)px 0 0/.exec(block(`${SHELL}.al-strip {`))!.map(Number)[1] + px('.al-strip__fader', 'margin-block-start')
    /** The knob with its number under it is 52 px high (`Knob`), and 32 without. */
    const fader = (view: number) => {
      const has = (height: number) => view > height
      return view - edge - head - switches - name - (has(279) ? 52 : has(199) ? 32 : 0) - (has(239) ? switches : 0)
    }
    // At each step the layout before it has its last whole pixel.
    for (const height of [279, 239, 199, 149]) expect(fader(height + 1)).toBeGreaterThanOrEqual(59)
    // So a bar of its usual sixteen, fifteen or eighteen rows takes no step that takes a control away.
    for (const rows of [15, 16, 18]) expect(viewOf(rows)).toBeGreaterThan(239)
  })
})
