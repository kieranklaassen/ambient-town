import { plateLayout } from '@kieranklaassen/live-mix/react'
import { describe, expect, it } from 'vitest'

import { MOST_PLATE_ZOOM, UPRIGHT_PLATE_PX, UPRIGHT_PLATE_ROWS, plateZoom, standsUpright } from './upright-plates'
import { DEFAULT_DEVICE_ROWS, DEFAULT_MIX_ROWS, WORKSTATION_CELL, defaultViewRows } from './workstation-layout'

describe('an upright plate', () => {
  it('is as high as the kit draws it, a whole number of cells', () => {
    expect(UPRIGHT_PLATE_PX).toBe(300)
    // The kit lays an upright plate out at that height, with knobs on its face or without.
    expect(plateLayout(4, true, undefined, true).upright?.height).toBe(UPRIGHT_PLATE_PX)
    expect(plateLayout(0, false, undefined, true).upright?.height).toBe(UPRIGHT_PLATE_PX)
    // A plate that lies flat has no such measure.
    expect(plateLayout(4, true).upright).toBeUndefined()
    expect(Number.isInteger(UPRIGHT_PLATE_ROWS)).toBe(true)
    expect(UPRIGHT_PLATE_ROWS * WORKSTATION_CELL).toBe(UPRIGHT_PLATE_PX)
    expect(UPRIGHT_PLATE_ROWS).toBe(15)
  })

  it('stands in the least rows a tall view gives way to in a low window, and in the rows a chain starts with', () => {
    // Fifteen rows are the least a chain's plates stand upright in: no view's own height comes down under them.
    expect(DEFAULT_DEVICE_ROWS).toBe(UPRIGHT_PLATE_ROWS)
    expect(standsUpright(DEFAULT_DEVICE_ROWS)).toBe(true)
    // A chain starts as tall as the mix, which is more.
    expect(standsUpright(defaultViewRows('chain', 0))).toBe(true)
    expect(defaultViewRows('chain', 0)).toBe(DEFAULT_MIX_ROWS)
  })
})

describe('standsUpright', () => {
  it('stands the effects upright from fifteen rows up, and lays them flat under that', () => {
    expect(standsUpright(14)).toBe(false)
    expect(standsUpright(15)).toBe(true)
    expect(standsUpright(16)).toBe(true)
    // A bar at its least, a folded one and one with no rows at all.
    expect(standsUpright(2)).toBe(false)
    expect(standsUpright(1)).toBe(false)
    expect(standsUpright(0)).toBe(false)
  })
})

describe('plateZoom', () => {
  it('leaves a plate that lies flat as the kit draws it', () => {
    expect(plateZoom(14)).toBe(1)
    expect(plateZoom(9)).toBe(1)
    // A bar at its least, a folded one and one with no rows at all.
    expect(plateZoom(2)).toBe(1)
    expect(plateZoom(1)).toBe(1)
    expect(plateZoom(0)).toBe(1)
  })

  it('draws an upright plate as tall as the view\'s rows: its own size at fifteen, a fifth larger in the mix\'s eighteen', () => {
    expect(plateZoom(15)).toBe(1)
    expect(plateZoom(18)).toBe(1.2)
    expect(plateZoom(DEFAULT_MIX_ROWS)).toBe(1.2)
    expect(plateZoom(22)).toBe(22 / 15)
  })

  it('grows a plate no further than half as large again, in a bar dragged taller than that', () => {
    expect(MOST_PLATE_ZOOM).toBe(1.5)
    expect(plateZoom(23)).toBe(1.5)
    expect(plateZoom(24)).toBe(1.5)
    expect(plateZoom(37)).toBe(1.5)
  })

  it('fills the bar a chain starts with from its top to its foot, in a low window and a tall one', () => {
    // Windows 760, 800, 900 and 1080 px high: the view is at its least in the first two, sixteen rows in the third and eighteen in the last.
    for (const shellRows of [38, 40, 45, 54]) {
      const barRows = defaultViewRows('chain', shellRows)
      expect(plateZoom(barRows) * UPRIGHT_PLATE_PX).toBeCloseTo(barRows * WORKSTATION_CELL, 9)
    }
    expect([38, 40, 45, 54].map((shellRows) => defaultViewRows('chain', shellRows))).toEqual([15, 15, 16, 18])
  })
})
