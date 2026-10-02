import { describe, expect, it } from 'vitest'

import {
  AGENT_PANE_STORAGE_KEY,
  DEFAULT_AGENT_COLS,
  DEFAULT_AGENT_PANE,
  DEFAULT_BROWSER_COLS,
  DEFAULT_DEVICE_ROWS,
  DEFAULT_MIX_ROWS,
  DEFAULT_STRIP_VIEW,
  DEFAULT_VIEW_ROWS,
  FALLBACK_LAYOUT,
  HEADER_ROWS,
  MAX_HEADER_ROWS,
  INFO_VIEW_STORAGE_KEY,
  MAX_INFO_COLS,
  STRIP_VIEW_STORAGE_KEY,
  MIN_AGENT_COLS,
  WORKSTATION_CELL,
  agentPaneFits,
  isAgentPane,
  isStripView,
  layoutWorkstation,
  readStoredAgentPane,
  readStoredInfoView,
  readStoredStripView,
  snapCount,
  storeAgentPane,
  storeInfoView,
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
  it('starts on the mix with room for a long fader, and keeps the chain at its height', () => {
    expect(DEFAULT_STRIP_VIEW).toBe('mix')
    expect(DEFAULT_VIEW_ROWS).toEqual({ chain: DEFAULT_DEVICE_ROWS, mix: DEFAULT_MIX_ROWS })
    expect(DEFAULT_MIX_ROWS * WORKSTATION_CELL).toBe(260)
  })

  it('knows a view from anything else', () => {
    expect(['chain', 'mix'].every(isStripView)).toBe(true)
    expect([null, undefined, '', 'Mix', 'mixer', 1].some(isStripView)).toBe(false)
  })

  it('is kept in the browser\'s storage and read back on the next visit', () => {
    const kept = storage()
    expect(readStoredStripView(kept)).toBe('mix')
    storeStripView(kept, 'chain')
    expect(kept.items.get(STRIP_VIEW_STORAGE_KEY)).toBe('chain')
    expect(readStoredStripView(kept)).toBe('chain')
    storeStripView(kept, 'mix')
    expect(readStoredStripView(kept)).toBe('mix')
  })

  it('falls back to the mix on a value it does not know, and without storage', () => {
    expect(readStoredStripView(storage({ [STRIP_VIEW_STORAGE_KEY]: 'grid' }))).toBe('mix')
    expect(readStoredStripView(null)).toBe('mix')
    expect(readStoredStripView(storage({ [STRIP_VIEW_STORAGE_KEY]: 'chain' }, true))).toBe('mix')
    expect(() => storeStripView(storage({}, true), 'mix')).not.toThrow()
    expect(() => storeStripView(null, 'mix')).not.toThrow()
  })
})

describe('the agent\'s place', () => {
  it('is docked until it is floated, at a width a suggestion fits on one row of', () => {
    expect(DEFAULT_AGENT_PANE).toBe('docked')
    expect(DEFAULT_AGENT_COLS * WORKSTATION_CELL).toBe(380)
    expect(['docked', 'floating'].every(isAgentPane)).toBe(true)
    expect([null, undefined, '', 'dock', 'Docked', 0].some(isAgentPane)).toBe(false)
  })

  it('is kept in the browser\'s storage and read back on the next visit', () => {
    const kept = storage()
    expect(readStoredAgentPane(kept)).toBe('docked')
    storeAgentPane(kept, 'floating')
    expect(kept.items.get(AGENT_PANE_STORAGE_KEY)).toBe('floating')
    expect(readStoredAgentPane(kept)).toBe('floating')
    storeAgentPane(kept, 'docked')
    expect(readStoredAgentPane(kept)).toBe('docked')
  })

  it('falls back to docked on a value it does not know, and without storage', () => {
    expect(readStoredAgentPane(storage({ [AGENT_PANE_STORAGE_KEY]: 'left' }))).toBe('docked')
    expect(readStoredAgentPane(null)).toBe('docked')
    expect(readStoredAgentPane(storage({ [AGENT_PANE_STORAGE_KEY]: 'floating' }, true))).toBe('docked')
    expect(() => storeAgentPane(storage({}, true), 'floating')).not.toThrow()
    expect(() => storeAgentPane(null, 'floating')).not.toThrow()
  })

  it('fits a shell that leaves the browser and the field their least beside it', () => {
    expect(agentPaneFits(30)).toBe(true)
    expect(agentPaneFits(29)).toBe(false)
  })
})

describe('the info view', () => {
  it('is shown until it is hidden, and that is kept for the next visit', () => {
    const store = storage()
    expect(readStoredInfoView(store)).toBe(true)
    storeInfoView(store, false)
    expect(store.items.get(INFO_VIEW_STORAGE_KEY)).toBe('off')
    expect(readStoredInfoView(store)).toBe(false)
    storeInfoView(store, true)
    expect(readStoredInfoView(store)).toBe(true)
  })

  it('is shown on a value it does not know, and without storage', () => {
    expect(readStoredInfoView(storage({ [INFO_VIEW_STORAGE_KEY]: 'sideways' }))).toBe(true)
    expect(readStoredInfoView(storage({}, true))).toBe(true)
    expect(readStoredInfoView(null)).toBe(true)
    expect(() => storeInfoView(storage({}, true), false)).not.toThrow()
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
  it('gives the top bar the rows its cells wrap onto, and takes them from the field', () => {
    const size = { widthPx: 1440, heightPx: 900, cellPx: 20 }
    const one = layoutWorkstation(size, { browserCols: 12, deviceRows: 6 })
    const two = layoutWorkstation(size, { browserCols: 12, deviceRows: 6, headerRows: 2 })
    expect(one.headerRows).toBe(1)
    expect(two.headerRows).toBe(2)
    expect(two.contentStart).toBe(3)
    expect(two.contentRows).toBe(one.contentRows - 1)
    expect(two.deviceRows).toBe(one.deviceRows)
    expect(two.headerRows + two.contentRows + two.deviceRows).toBe(45)
    // Never fewer than one, never more than four, and never the field's least rows.
    expect(layoutWorkstation(size, { browserCols: 12, deviceRows: 6, headerRows: 0 }).headerRows).toBe(1)
    expect(layoutWorkstation(size, { browserCols: 12, deviceRows: 6, headerRows: 9 }).headerRows).toBe(MAX_HEADER_ROWS)
    const low = layoutWorkstation({ ...size, heightPx: 200 }, { browserCols: 12, deviceRows: 2, headerRows: 4 })
    expect(low.headerRows).toBe(2)
    expect(low.contentRows).toBe(6)
  })

  it('consumes every complete viewport row', () => {
    const layout = layoutWorkstation(
      { widthPx: 1440, heightPx: 900, cellPx: 20 },
      { browserCols: 12, deviceRows: 6 },
    )
    expect(layout.rowCount).toBe(45)
    expect(layout.headerRows + layout.contentRows + layout.deviceRows).toBe(45)
    expect(layout.deviceStart + layout.deviceRows - 1).toBe(45)
    expect(layout.timelineCol).toBe(13)
    // No agent pane: the field runs to the shell's edge.
    expect(layout.agentCols).toBe(0)
    expect(layout.timelineCols).toBe(60)
  })

  it('docks the agent pane at the right of the field, which gives up its columns', () => {
    const layout = layoutWorkstation(
      { widthPx: 1440, heightPx: 900, cellPx: 20 },
      { browserCols: 12, deviceRows: 6, agentCols: 19 },
    )
    expect(layout.agentCols).toBe(19)
    expect(layout.timelineCols).toBe(41)
    expect(layout.browserCols + layout.timelineCols + layout.agentCols).toBe(layout.colCount)
    // The pane starts on the column after the field's last.
    expect(layout.timelineCol + layout.timelineCols).toBe(54)
  })

  it('keeps the docked agent pane between its least and what the field can give', () => {
    const size = { widthPx: 1280, heightPx: 800, cellPx: 20 }
    expect(layoutWorkstation(size, { browserCols: 12, deviceRows: 6, agentCols: 3 }).agentCols).toBe(MIN_AGENT_COLS)
    const wide = layoutWorkstation(size, { browserCols: 12, deviceRows: 6, agentCols: 200 })
    expect(wide.agentCols).toBe(40)
    expect(wide.timelineCols).toBe(12)
    // The browser is sized first and leaves the pane its least.
    const both = layoutWorkstation(size, { browserCols: 200, deviceRows: 6, agentCols: 200 })
    expect(both).toMatchObject({ browserCols: 40, timelineCols: 12, agentCols: MIN_AGENT_COLS })
  })

  it('does not dock the agent pane in a shell too narrow for it', () => {
    const layout = layoutWorkstation(
      { widthPx: 580, heightPx: 800, cellPx: 20 },
      { browserCols: 12, deviceRows: 6, agentCols: 19 },
    )
    expect(layout.colCount).toBe(29)
    expect(layout.agentCols).toBe(0)
    expect(layout.timelineCols).toBe(17)
  })

  it('gives the info view the corner under the browser, as wide as the browser up to its most', () => {
    const size = { widthPx: 1440, heightPx: 900, cellPx: 20 }
    // Hidden unless asked for: the bottom bar starts at the shell's edge.
    expect(layoutWorkstation(size, { browserCols: 12, deviceRows: 6 }).infoCols).toBe(0)
    const shown = layoutWorkstation(size, { browserCols: 12, deviceRows: 6, infoView: true })
    expect(shown.infoCols).toBe(12)
    // Nothing else moves: the corner is taken from the bottom bar alone.
    expect({ ...shown, infoCols: 0 }).toEqual(layoutWorkstation(size, { browserCols: 12, deviceRows: 6 }))
    expect(layoutWorkstation(size, { browserCols: 30, deviceRows: 6, infoView: true }).infoCols).toBe(MAX_INFO_COLS)
    // A browser clamped by a narrow shell takes the info view with it.
    const narrow = layoutWorkstation({ widthPx: 600, heightPx: 800, cellPx: 20 }, { browserCols: 8, deviceRows: 6, infoView: true })
    expect(narrow.infoCols).toBe(narrow.browserCols)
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

  it('keeps the info view in the fallback, so the first render already has it', () => {
    const unmeasured = { widthPx: 0, heightPx: 0, cellPx: 20 }
    expect(layoutWorkstation(unmeasured, { browserCols: 12, deviceRows: 6, infoView: true })).toEqual({
      ...FALLBACK_LAYOUT,
      infoCols: 12,
    })
    expect(FALLBACK_LAYOUT.infoCols).toBe(0)
  })

  it('keeps a docked agent pane in the fallback, so the first render already has it', () => {
    const unmeasured = { widthPx: 0, heightPx: 0, cellPx: 20 }
    const layout = layoutWorkstation(unmeasured, { browserCols: 12, deviceRows: 6, agentCols: 19 })
    expect(layout).toEqual({ ...FALLBACK_LAYOUT, agentCols: 19, timelineCols: 17 })
    expect(layoutWorkstation(unmeasured, { browserCols: 12, deviceRows: 6, agentCols: 200 }).timelineCols).toBe(12)
  })
})
