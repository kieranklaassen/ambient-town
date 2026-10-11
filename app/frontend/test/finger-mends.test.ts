import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it } from 'vitest'

const here = dirname(fileURLToPath(import.meta.url))
const css = readFileSync(join(here, '../entrypoints/application.css'), 'utf8')
const section = css.slice(css.indexOf('/* --- Small mends after the join (round three) --- */'))

/** The declarations of the rule with this selector, in the section. */
function rule(selector: string): string {
  const at = section.indexOf(`${selector} {`)
  return at < 0 ? '' : section.slice(at, section.indexOf('}', at))
}

describe('what a finger presses, mended at the end of the stylesheet', () => {
  it("gives the Mic strip's switch a press a finger tall under a finger only, and moves nothing of the strip", () => {
    const coarse = section.slice(section.indexOf('@media (pointer: coarse) {'), section.indexOf('Record under a finger'))
    expect(coarse).toContain('.al-mix .al-strip > .al-strip__note:has(> .lm-tick) {\n    position: relative;')
    // 20 px of the name over the row, the row's 19 and the line under it: 40 px.
    expect(coarse).toMatch(/\.al-mix \.al-strip > \.al-strip__note > \.lm-tick::after \{[^}]*inset: -20px 0 -1px;/)
    // The press is laid over the strip: no rule there gives the switch or its row a size.
    expect(coarse).not.toMatch(/block-size|padding|margin/)
  })

  it("makes a row of Sing's with a fader a finger tall, and the fader's track pressed anywhere in it", () => {
    expect(rule('.al-recway__body.lm-finger .lm-block-row:has(> .lm-fader--horizontal)')).toContain(
      'min-block-size: 40px;',
    )
    // The track is 8 px, 6 within its edges: 17 over them and 17 under make the 40.
    expect(rule('.al-recway__body.lm-finger .lm-block-row > .lm-fader--horizontal .lm-fader__track::after')).toContain(
      'inset: -17px 0;',
    )
  })

  it('keeps a row with a fader a line of its own, with its name, in a bar too low for the names of the rows', () => {
    const low = section.slice(section.indexOf('@container record (max-height: 229px) {'), section.indexOf('Focus mode'))
    expect(low).toMatch(
      /\.al-recway__body\.lm-finger \.al-way__rows > \.lm-block-row:has\(> \.lm-fader--horizontal\) \{\s*display: flex;\s*flex: 1 1 100%;/,
    )
    expect(low).toMatch(
      /\.lm-block-row:has\(> \.lm-fader--horizontal\) > \.lm-block-row__name \{\s*display: block;/,
    )
  })

  it("keeps Freeze's pad whole in the lowest bar of a phone, with Latch and Keep scrolling under it", () => {
    const low = section.slice(section.indexOf('@container record (max-height: 149px) {'))
    // The action's row is 51 px of the 91 there, so a row of 40 is whole under it.
    expect(low).toMatch(/\.al-recway__body\.lm-finger \.al-way > \.al-way__acts \{\s*padding-block: 5px 6px;/)
    expect(low).toMatch(/\.al-recway__body\.lm-finger \.al-way > \.al-way__pad \{\s*min-block-size: 42px;/)
    expect(low).toMatch(
      /\.al-recway__body\.lm-finger \.al-way:has\(> \.al-way__pad\) > \.al-way__acts \{\s*position: static;/,
    )
  })
})

describe("what a finger presses in the phone's opened menu, in the settings and in Sing", () => {
  const from = css.indexOf("/* --- Finger sizes for the phone's opened menu and Settings (round five) --- */")
  const next = css.indexOf('\n/* --- ', from + 1)
  const five = css.slice(from, next < 0 ? undefined : next)
  const menu = five.slice(five.indexOf('@media (pointer: coarse) {'), five.indexOf('The settings under a finger'))
  const settings = five.slice(five.indexOf('The settings under a finger'), five.indexOf('Sing in a narrow panel under a finger'))
  const sing = five.slice(five.indexOf('Sing in a narrow panel under a finger'))

  it('sizes the menu and the settings for a finger alone', () => {
    expect(from).toBeGreaterThan(0)
    // Every rule of the menu and of the settings is inside a query for a finger: a mouse has the rows of the module.
    for (const part of [menu, settings]) {
      const outer = part.slice(part.indexOf('@media')).split('\n').filter((line) => /^\S/.test(line))
      expect(outer.filter((line) => !['/*', '*/', '}'].includes(line))).toEqual(['@media (pointer: coarse) {'])
    }
  })

  it('makes the rows under the leading row of the open menu 40 px tall, and leaves the leading row as it is', () => {
    expect(menu).toMatch(
      /\.al-top\[data-menu='open'\] > \.al-topbar > :not\(\[data-lead\]\),\n[^{]*\.al-topbar__cells > \*,\n[^{]*\.al-topbar__end > \* \{\s*block-size: 40px;/,
    )
    // The cells that lead are told apart from the rest by a break of no height after them.
    expect(menu).toMatch(/\.al-top\[data-menu='open'\] > \.al-topbar::before \{\s*flex: 0 0 100%;\s*block-size: 0;/)
    expect(menu).toMatch(/\.al-cell:not\(\[data-lead\]\) \{\s*min-inline-size: 40px;/)
    // Nothing here is said of a menu that is shut, or of a part that leads.
    expect(menu).not.toMatch(/\[data-menu\](?!=)|data-menu='closed'/)
    for (const selector of menu.match(/^ {2}\.al-top[^{]*(?:plain-action|joined|figure)[^{]*\{/gm) ?? []) {
      expect(/:not\(\[data-lead\]\)|\.lm-joined|\.lm-figure > input/.test(selector)).toBe(true)
    }
  })

  it('draws a part of a group 28 px tall in such a row, and lays its press over the 40', () => {
    expect(menu).toMatch(/> :is\(\.lm-plain-action, \.lm-joined, \.lm-figure, \.al-transport__readout\):not\(\[data-lead\]\) \{\s*block-size: 28px;/)
    // 26 px within the part's edges, and 7 over and under them.
    expect(menu).toMatch(/\.lm-bar-group > \.lm-plain-action:not\(\[data-lead\]\)::after \{\s*position: absolute;\s*inset: -7px 0;/)
    expect(menu).toMatch(/\.lm-joined > ::after \{\s*position: absolute;\s*inset: -7px 0;/)
    // A choice cannot have such an area: it is 40 px itself, drawn 6 px inside that.
    expect(menu).toMatch(/\.lm-dropdown \{\s*block-size: 40px;[^}]*border-width: 6px 0;\s*background-clip: padding-box;/)
  })

  it('makes a section, a cell, a field and Close of the settings 40 px tall, and no cell wider than its row lets it be', () => {
    expect(settings).toMatch(/\[data-testid='settings-panel'\] :is\(\.al-tab, \.al-cell, \.al-field\) \{\s*block-size: 40px;\s*\}/)
    expect(settings).toMatch(/> div:last-child > \.al-cell \{\s*inline-size: 40px;/)
    // The window is taller where the screen is, and never taller than the screen.
    expect(settings).toMatch(/\[data-testid='settings-panel'\] \{\s*min-block-size: min\(100%, 480px\);/)
  })

  it('says what Sing listens for between Stop and Keep in a narrow panel, so that switching it on moves nothing', () => {
    expect(sing).toMatch(
      /@container record \(max-width: 299px\) \{\s*\.al-recway__body\.lm-finger \.al-sing \.al-way__acts:has\(> \[aria-pressed='true'\]\) > \.al-way__now \{\s*flex: 1 1 0;\s*order: 0;/,
    )
    // It is not shown again where a low bar hides it: the rule says nothing of whether it shows.
    expect(sing).not.toMatch(/display:/)
  })
})
