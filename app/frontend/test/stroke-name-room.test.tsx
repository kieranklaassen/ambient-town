// @vitest-environment jsdom
// A tall stroke's name is in its top row, where the kit puts it by the
// stroke's height alone. On a stroke not much longer than it is tall the round
// end cuts that row short, so the stylesheet measures the stroke and sets the
// name a little lower and further left, where the row is longer.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { cleanup, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { Stroke } from '@kieranklaassen/live-mix/react'

import TimelineClip from '@/pages/live/timeline-clip'
import { createSampleRegion } from '@/pages/live/timeline-model'

import { FIELD_STROKES_AS_THEY_WERE } from './field-stroke-as-it-was.states'

afterEach(cleanup)

const here = dirname(fileURLToPath(import.meta.url))
const css = readFileSync(join(here, '../entrypoints/application.css'), 'utf8')
const look = readFileSync(join(here, '../pro/look/tools.css'), 'utf8')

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
    const short = '@container stroke \\(min-height: 60px\\) and \\(aspect-ratio < 9 / 4\\) \\{\\s*'
    const tag = new RegExp(`${short}\\.lm-stroke__tag \\{([^}]*)\\}`).exec(css)?.[1]
    // The kit's places are written on the element, which only an important rule passes.
    expect(tag).toMatch(/top: 8px !important;/)
    expect(tag).toMatch(/left: var\(--al-name-inset\) !important;/)
    // A line at half level runs through the middle of the stroke: the name stays out of it.
    expect(tag).not.toMatch(/50%/)
    // As wide as the ring leaves at that depth, the same in from both ends, and more where the grip needs it.
    expect(new RegExp(`${short}\\S+ \\.lm-stroke__tag \\{([^}]*)\\}`).exec(look)?.[1]).toMatch(
      /max-inline-size: calc\(100cqw - var\(--al-name-inset\) - max\(var\(--al-name-inset\), var\(--al-grip-room, 0px\)\)\);/,
    )
    // A readout that does not fit goes to a second row, which the tag cuts off whole.
    const every = (part: string) => new RegExp(`\\n\\S+ \\.${part} \\{([^}]*)\\}`).exec(look)?.[1]
    expect(every('lm-stroke__tag')).toMatch(/flex-wrap: wrap;/)
    expect(every('lm-stroke__tag')).toMatch(/overflow-y: clip;/)
    expect(every('lm-stroke__name')).toMatch(/overflow: hidden;/)
    expect(every('lm-stroke__name')).toMatch(/text-overflow: ellipsis;/)
  })
})

describe("a picked stroke's name and the grip on its level", () => {
  /** Two rows high, `width` px long at 20 px a second. */
  function drawnStroke(width: number, selected: boolean, gainDb = 0): HTMLElement {
    const clip = { ...createSampleRegion({ sampleId: 1, name: 'Low drone D', url: '/u', startSec: 4, row: 3 }), durationSec: width / 20, sourceDurationSec: 60, gainDb }
    const fades = { fadeInSec: 0, fadeOutSec: 0 }
    render(<TimelineClip {...FIELD_STROKES_AS_THEY_WERE.dressed} clip={clip} pxPerSec={20} fades={fades} selected={selected} />)
    return screen.getByTestId('timeline-clip')
  }

  it('have a place each: the name ends where the grip has room', () => {
    const stroke = drawnStroke(200, true)
    expect(stroke.querySelector('.lm-stroke__name')?.textContent).toBe('Low drone D')
    expect(parseInt(stroke.style.getPropertyValue('--al-grip-room'))).toBeGreaterThan(0)
    cleanup()
    expect(drawnStroke(200, false).style.getPropertyValue('--al-grip-room')).toBe('')
    expect(look).toMatch(/\.lm-stroke__tag \{[^}]*max-inline-size: [^;]*var\(--al-grip-room, 0px\)/)
  })

  it('leave the stroke to the grip where there is room for one of them', () => {
    // At its loudest the line is up between the two handles of the fades.
    expect(drawnStroke(80, true, 6).querySelector('.lm-stroke__name')).toBeNull()
    cleanup()
    // Let go of, it says its name again.
    expect(drawnStroke(80, false, 6).querySelector('.lm-stroke__name')?.textContent).toBe('Low drone D')
  })
})
