import { describe, expect, it } from 'vitest'

import {
  DEFAULT_BROWSER_COLS,
  DEFAULT_DEVICE_ROWS,
  DEFAULT_MIX_ROWS,
  DEFAULT_STRIP_VIEW,
  DEFAULT_VIEW_ROWS,
  FALLBACK_LAYOUT,
  HEADER_ROWS,
  STRIP_VIEW_STORAGE_KEY,
  WORKSTATION_CELL,
  isStripView,
  layoutWorkstation,
  readStoredStripView,
  snapCount,
  storeStripView,
} from './workstation-layout'

/** A `localStorage` that holds what it is given, or refuses the way a blocked one does. */
function storage(initial: Record<string, string> = {}, blocked = false) {
  const items = new Map(Object.entries(initial))
  const refuse = () => {
    throw new Error('blocked')
  }
  return {
    items,
    getItem: (key: string) => (blocked ? refuse() : (items.get(key) ?? null)),
    setItem: (key: string, value: string) => {
      if (blocked) refuse()
      items.set(key, value)
    },
    removeItem: (key: string) => void items.delete(key),
  }
}

describe('defaults', () => {
  it('sits on the 20px row of the module with a one-row header', () => {
    expect(WORKSTATION_CELL).toBe(20)
    expect(HEADER_ROWS).toBe(1)
    expect(DEFAULT_BROWSER_COLS * WORKSTATION_CELL).toBe(240)
    expect(DEFAULT_DEVICE_ROWS * WORKSTATION_CELL).toBe(140)
  })
})

describe('the bottom bar\'s view', () => {
  it('starts on the chain at its height, and gives the mix room for a long fader', () => {
    expect(DEFAULT_STRIP_VIEW).toBe('chain')
    expect(DEFAULT_VIEW_ROWS).toEqual({ chain: DEFAULT_DEVICE_ROWS, mix: DEFAULT_MIX_ROWS })
    expect(DEFAULT_MIX_ROWS * WORKSTATION_CELL).toBe(240)
  })

  it('knows a view from anything else', () => {
    expect(['chain', 'mix'].every(isStripView)).toBe(true)
    expect([null, undefined, '', 'Mix', 'mixer', 1].some(isStripView)).toBe(false)
  })

  it('is kept in the browser\'s storage and read back on the next visit', () => {
    const kept = storage()
    expect(readStoredStripView(kept)).toBe('chain')
    storeStripView(kept, 'mix')
    expect(kept.items.get(STRIP_VIEW_STORAGE_KEY)).toBe('mix')
    expect(readStoredStripView(kept)).toBe('mix')
    storeStripView(kept, 'chain')
    expect(readStoredStripView(kept)).toBe('chain')
  })

  it('falls back to the chain on a value it does not know, and without storage', () => {
    expect(readStoredStripView(storage({ [STRIP_VIEW_STORAGE_KEY]: 'grid' }))).toBe('chain')
    expect(readStoredStripView(null)).toBe('chain')
    expect(readStoredStripView(storage({ [STRIP_VIEW_STORAGE_KEY]: 'mix' }, true))).toBe('chain')
    expect(() => storeStripView(storage({}, true), 'mix')).not.toThrow()
    expect(() => storeStripView(null, 'mix')).not.toThrow()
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
