import { plateLayout } from '@kieranklaassen/live-mix/react'
import { describe, expect, it } from 'vitest'

import { UPRIGHT_PLATE_PX, UPRIGHT_PLATE_ROWS, standsUpright } from './upright-plates'
import { DEFAULT_DEVICE_ROWS, WORKSTATION_CELL } from './workstation-layout'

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

  it('is what the chain\'s bar starts with the rows for', () => {
    expect(DEFAULT_DEVICE_ROWS).toBe(UPRIGHT_PLATE_ROWS)
    expect(standsUpright(DEFAULT_DEVICE_ROWS)).toBe(true)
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
