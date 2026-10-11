import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it } from 'vitest'

/*
  A strip of the Mix is laid out by the stylesheet: where the meter starts beside the fader, and
  what the column of controls becomes as the bar gets lower. jsdom lays nothing out, so the tests
  of the strip itself (`device-strip.test.tsx`) cannot see any of it. These read the rules.
*/
const css = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../entrypoints/application.css'), 'utf8')

/** What stands between the braces of the block that begins with `head`. */
function block(head: string): string {
  const start = css.indexOf(head)
  if (start < 0) throw new Error(`No rule begins ${head}`)
  const open = css.indexOf('{', start)
  let depth = 0
  for (let at = open; at < css.length; at++) {
    if (css[at] === '{') depth++
    if (css[at] === '}' && --depth === 0) return css.slice(open + 1, at)
  }
  throw new Error(`The rule that begins ${head} does not end`)
}

/** The heights at which the body of a strip changes its layout, as the stylesheet has them, tallest first. */
const HEIGHTS = [...css.matchAll(/@container strip-body \(max-height: ([\d.]+)px\) \{/g)].map((found) => Number(found[1]))
/** The body of a strip in a bar of this many rows: the bar's rows less the strip's four, its border and its padding. */
const bodyOf = (rows: number) => rows * 20 - 89

describe('the stylesheet of a mixer strip', () => {
  it('starts the meter, its scale and the reduction bar at the fader\'s 0 dB, on a whole pixel', () => {
    // 0 dB is measured in the lane the cap travels, inside the track's 1px border, and rounded to a pixel:
    // the cap is drawn on whole pixels, and the bars start at the middle of its line.
    expect(block('.al-strip__level {\n  --al-zero-row')).toContain(
      '--al-zero-row: round(calc(1px + (100cqb - 2px) * var(--al-fader-over, 0)), 1px);',
    )
    // The three start there, and end a pixel short of the foot, where the cap's travel does.
    expect(block('.al-strip__level > :is(.al-strip__meter, .al-strip__marks, .al-strip__gr) {\n  margin-block: var')).toContain(
      'margin-block: var(--al-zero-row) 1px;',
    )
    // The line across the fader's slot is that pixel too.
    expect(block('.al-strip__unity {')).toContain('inset-block-start: var(--al-zero-row);')
  })

  it('changes the column over at heights where the layout before still fits', () => {
    expect(HEIGHTS).toEqual([147, 106, 86, 69.9, 45])
    /** How many of the stylesheet's changes of layout a bar of this many rows has taken. */
    const taken = (rows: number) => HEIGHTS.filter((height) => bodyOf(rows) <= height).length
    // Ten rows (111px of body) have the first change only, and nine (91px) the second too: the fader's
    // number is still there, with the switches in a row.
    expect(taken(10)).toBe(1)
    expect(taken(9)).toBe(2)
    // One column wants 70px for the peak, the knob, the two switches in a row and the fader's number
    // (16 + 22 + 16 + 10 and three gaps of 2): eight rows leave 71, so the column is still one, drawn closer.
    expect(taken(8)).toBe(3)
    // Two columns want 43px (the knob over the switches, 22 + 3 + 18): seven rows leave 51, so they fit.
    expect(taken(7)).toBe(4)
    // One row wants 31px, which is what six rows, the lowest bar, leave.
    expect(taken(6)).toBe(5)
  })

  it('takes the fader out at the very height the column becomes two, and gives the bars the whole well', () => {
    // A bar is not always a whole number of rows high: with the fader left in at a height where the
    // column was already two, its cap was cut and the meter pushed out of the well.
    const two = block('@container strip-body (max-height: 69.9px) {')
    expect(two).toMatch(/\.al-strip__level > \.al-strip__fader \{\s*display: none;/)
    expect(two).toMatch(/\.al-strip__level > :is\(\.al-strip__meter, \.al-strip__marks, \.al-strip__gr\) \{\s*margin-block: 0;/)
    expect(two).toMatch(/\.al-strip__ctl:has\(\.al-strip__switches\) \{\s*display: grid;[^}]*grid-template-columns: 34px 32px;/)
    // In the two columns: the knob over the switches, the held peak over where the fader stands.
    expect(two).toMatch(/> \.lm-peak-readout \{\s*grid-area: 1 \/ 2;/)
    expect(two).toMatch(/> \.al-strip__stands \{\s*grid-area: 2 \/ 2;/)
    // No rule under it hides the two numbers again, but for a strip of a phone's width.
    for (const height of ['69.9', '45']) {
      const low = block(`@container strip-body (max-height: ${height}px) {`)
      expect(low).not.toMatch(/\.lm-peak-readout[^{]*\{\s*display: none/)
      expect(low).not.toMatch(/\.al-strip__db[^{]*\{\s*display: none/)
    }
    expect(block('@container strip-body (max-height: 69.9px) and (max-width: 85.9px) {')).toMatch(
      /:is\(\.lm-peak-readout, \.al-strip__stands\) \{\s*display: none;/,
    )
  })

  it('keeps the fader\'s number in the column from nine rows down to eight', () => {
    // The number itself, alone or in a list of selectors; the "dB" under it does go, at the first change.
    const hidesTheNumber = /\.al-strip__db\s*(?:,[^{]*)?\{\s*display: none/
    expect('.al-strip__stands > .al-strip__db,\n  .al-strip__reading > span {\n    display: none;').toMatch(hidesTheNumber)
    expect('.al-strip__db > small {\n    display: none;').not.toMatch(hidesTheNumber)
    for (const height of ['147', '106', '86']) {
      expect(block(`@container strip-body (max-height: ${height}px) {`)).not.toMatch(hidesTheNumber)
    }
  })

  it('draws Reset as a sign across a phone\'s head, and in words where the row holds all three lines', () => {
    expect(block('.al-mix-across > [data-line=\'peaks\'] [data-word] {')).toContain('display: none;')
    const wide = block('@container mixacross (min-width: 272px) {')
    expect(wide).toMatch(/\[data-word\] \{\s*display: inline;/)
    expect(wide).toMatch(/\[data-line='peaks'\] svg \{\s*display: none;/)
    // The count of sounds gives way first, where the solo count, Clear and the sign need the row.
    expect(block('@container mixacross (max-width: 208px) {')).toMatch(/\[data-line='sounds'\] \{\s*display: none;/)
  })
})
