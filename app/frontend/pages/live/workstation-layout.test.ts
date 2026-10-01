import { describe, expect, it } from 'vitest'

import {
  DEFAULT_BROWSER_COLS,
  DEFAULT_DEVICE_ROWS,
  FALLBACK_LAYOUT,
  HEADER_ROWS,
  WORKSTATION_CELL,
  layoutWorkstation,
  snapCount,
} from './workstation-layout'

describe('defaults', () => {
  it('sits on the 20px row of the module with a one-row header', () => {
    expect(WORKSTATION_CELL).toBe(20)
    expect(HEADER_ROWS).toBe(1)
    expect(DEFAULT_BROWSER_COLS * WORKSTATION_CELL).toBe(240)
    expect(DEFAULT_DEVICE_ROWS * WORKSTATION_CELL).toBe(140)
  })
})

describe('snapCount', () => {
  it('rounds to the nearest cell', () => {
    expect(snapCount(36, 24)).toBe(2)
    expect(snapCount(35, 24)).toBe(1)
    expect(snapCount(0, 72)).toBe(1)
  })
})

describe('layoutWorkstation', () => {
  it('consumes every complete viewport row', () => {
    const layout = layoutWorkstation(
      { widthPx: 1440, heightPx: 900, cellPx: 20 },
      { browserCols: 12, deviceRows: 6 },
    )
    expect(layout.rowCount).toBe(45)
    expect(layout.headerRows + layout.contentRows + layout.deviceRows).toBe(45)
    expect(layout.deviceStart + layout.deviceRows - 1).toBe(45)
    expect(layout.timelineCol).toBe(13)
  })

  it('clamps the browser so the timeline keeps a minimum span', () => {
    const layout = layoutWorkstation(
      { widthPx: 600, heightPx: 800, cellPx: 20 },
      { browserCols: 40, deviceRows: 6 },
    )
    expect(layout.colCount).toBe(30)
    expect(layout.browserCols).toBe(18)
    expect(layout.timelineCol).toBe(19)
  })

  it('clamps the device strip so the timeline keeps a minimum height', () => {
    const layout = layoutWorkstation(
      { widthPx: 1440, heightPx: 900, cellPx: 20 },
      { browserCols: 12, deviceRows: 60 },
    )
    expect(layout.deviceRows).toBe(38)
    expect(layout.contentRows).toBe(6)
  })

  it('falls back when the shell has not been measured', () => {
    expect(layoutWorkstation({ widthPx: 0, heightPx: 0, cellPx: 20 }, { browserCols: 12, deviceRows: 6 })).toEqual(
      FALLBACK_LAYOUT,
    )
  })
})
