import { describe, expect, it } from 'vitest'

import { asideTarget, moreAside, type AsideSpan } from './perform-aside'

/** Blocks of these widths in a row, 4px between them, as the deck lays them. */
function row(...widths: number[]): { spans: AsideSpan[]; full: number } {
  const spans: AsideSpan[] = []
  let at = 0
  for (const width of widths) {
    spans.push({ start: at, end: at + width })
    at += width + 4
  }
  return { spans, full: at - 4 }
}

// A scene in Edit on a touch screen 1180 wide: the scenes, the scene, the sounds it sets, the dials it sets,
// what follows, the cues. The bar shows 892px of the 1,872.
const EDIT = row(180, 556, 180, 336, 480, 120)

/** Presses the arrow `way` until the row stops, and says where it stood after each press. */
function pages({ spans, full }: { spans: AsideSpan[]; full: number }, size: number, from: number, way: 1 | -1): number[] {
  const stops: number[] = []
  let at = from
  for (let press = 0; press < 12; press += 1) {
    const to = asideTarget(spans, { at, size, full }, way)
    if (to === at) break
    stops.push(to)
    at = to
  }
  return stops
}

describe('whether the row has more to the side', () => {
  it('has more after it at its start, more both ways in between, and more before it at its end', () => {
    expect(moreAside({ at: 0, size: 892, full: 1872 })).toEqual({ before: false, after: true })
    expect(moreAside({ at: 744, size: 892, full: 1872 })).toEqual({ before: true, after: true })
    expect(moreAside({ at: 980, size: 892, full: 1872 })).toEqual({ before: true, after: false })
  })

  it('has none where the row fits, and a pixel of rounding is not more', () => {
    expect(moreAside({ at: 0, size: 940, full: 940 })).toEqual({ before: false, after: false })
    expect(moreAside({ at: 0.5, size: 940, full: 941 })).toEqual({ before: false, after: false })
  })
})

describe('where a press on an arrow goes', () => {
  it('starts the next page with the first block that is cut or out of sight, and ends at the end of the row', () => {
    expect(EDIT.full).toBe(1872)
    // The sounds are cut at 892: they start the next page, and the dials are whole beside them.
    expect(asideTarget(EDIT.spans, { at: 0, size: 892, full: 1872 }, 1)).toBe(744)
    expect(pages(EDIT, 892, 0, 1)).toEqual([744, 980])
  })

  it('comes back the same way: the page before ends with the block that is cut at the start', () => {
    // At the end the dials are cut at the start: they end the page before, which then begins 372 in.
    expect(pages(EDIT, 892, 980, -1)).toEqual([372, 0])
  })

  it('does not stop a gap short of either end', () => {
    // In a bar 736 wide the way back from 528 would begin 4px in, with nothing but the gap before it.
    expect(pages(EDIT, 736, 0, 1)).toEqual([184, 744, 1136])
    expect(pages(EDIT, 736, 1136, -1)).toEqual([528, 0])
  })

  it('goes through a block wider than the bar a view at a time', () => {
    const wide = row(300, 1196)
    expect(wide.full).toBe(1500)
    expect(pages(wide, 400, 0, 1)).toEqual([304, 704, 1100])
    expect(pages(wide, 400, 1100, -1)).toEqual([700, 300, 0])
  })

  it('stays where it is with nothing more that way', () => {
    expect(asideTarget(EDIT.spans, { at: 980, size: 892, full: 1872 }, 1)).toBe(980)
    expect(asideTarget(EDIT.spans, { at: 0, size: 892, full: 1872 }, -1)).toBe(0)
    const fits = row(300, 240, 224, 120)
    expect(asideTarget(fits.spans, { at: 0, size: fits.full, full: fits.full }, 1)).toBe(0)
    expect(asideTarget(fits.spans, { at: 0, size: fits.full, full: fits.full }, -1)).toBe(0)
  })
})
