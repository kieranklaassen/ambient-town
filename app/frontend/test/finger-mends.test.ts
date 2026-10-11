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
