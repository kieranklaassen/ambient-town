// @vitest-environment jsdom
// A tall stroke's name is in its top row, where the kit puts it by the
// stroke's height alone. On a stroke not much longer than it is tall the round
// end cuts that row short, so the stylesheet measures the stroke and sets the
// name a little lower and further left, where the row is longer.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { render } from '@testing-library/react'
import { describe, expect, it } from 'vitest'

import { Stroke } from '@kieranklaassen/live-mix/react'

const here = dirname(fileURLToPath(import.meta.url))
const css = readFileSync(join(here, '../entrypoints/application.css'), 'utf8')

describe("a stroke's name on a stroke not much longer than it is tall", () => {
  it('is placed by the kit by the height alone, in the top row however narrow the stroke', () => {
    const tagOf = (width: number) =>
      render(<Stroke width={width} height={88} name="Low drone D" />).container.querySelector<HTMLElement>(
        '.lm-stroke__tag',
      )
    for (const width of [73, 400]) {
      expect(tagOf(width)?.style.top).toBe('4px')
      // Past the round end of a long stroke: on a narrow one this is past its middle.
      expect(tagOf(width)?.style.left).toBe('38px')
    }
  })

  it('is measured by the stylesheet and set lower and further left, clear of the round end and of the middle', () => {
    expect(/\n {2}\.lm-stroke \{([^}]*)\}/.exec(css)?.[1]).toMatch(/container: stroke \/ size;/)
    const [, tag, name] =
      /@container stroke \(min-height: 60px\) and \(aspect-ratio < 9 \/ 4\) \{\s*\.lm-stroke__tag \{([^}]*)\}\s*\/\*[^*]*\*\/\s*\.lm-stroke__name \{([^}]*)\}/.exec(
        css,
      ) ?? []
    // The kit's places are written on the element, which only an important rule passes.
    expect(tag).toMatch(/top: 8px !important;/)
    expect(tag).toMatch(/left: var\(--al-name-inset\) !important;/)
    // A line at half level runs through the middle of the stroke: the name stays out of it.
    expect(tag).not.toMatch(/50%/)
    // As wide as the ring leaves at that depth, the same in from both ends.
    expect(tag).toMatch(/max-inline-size: calc\(100cqw - 2 \* var\(--al-name-inset\)\);/)
    // A readout that does not fit goes to a second row, which the tag cuts off whole.
    expect(tag).toMatch(/flex-wrap: wrap;/)
    expect(tag).toMatch(/overflow: hidden;/)
    expect(name).toMatch(/text-overflow: ellipsis;/)
  })
})
