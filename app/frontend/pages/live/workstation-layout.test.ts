import { describe, expect, it } from 'vitest'

import {
  AGENT_PANE_STORAGE_KEY,
  BAR_TABS_ROWS,
  BROWSER_STORAGE_KEY,
  DEFAULT_AGENT_COLS,
  DEFAULT_AGENT_PANE,
  DEFAULT_BROWSER_COLS,
  DEFAULT_DEVICE_ROWS,
  DEFAULT_MIX_ROWS,
  DEFAULT_PERFORM_ROWS,
  DEFAULT_STRIP_VIEW,
  DEFAULT_VIEW_ROWS,
  DRAWER_MARGIN_COLS,
  STRIP_VIEWS,
  defaultViewRows,
  FALLBACK_LAYOUT,
  FOCUS_STORAGE_KEY,
  FOLDED_BAR_ROWS,
  FOLDED_DECK_ROWS,
  HEADER_ROWS,
  INFO_STRIP_ROWS,
  MAX_DRAWER_COLS,
  INFO_VIEW_STORAGE_KEY,
  INFO_CORNER_ROWS,
  MAX_INFO_COLS,
  MIN_BAR_COLS,
  MENU_BAR_ROWS,
  MIN_FOCUS_ROWS,
  LOW_VIEW_LEAST_ROWS,
  MIN_TIMELINE_ROWS,
  NARROW_COLS,
  NARROW_FIELD_ROWS,
  SHORT_FIELD_ROWS,
  SHORT_ROWS,
  STATUS_ROWS,
  statusRowsFor,
  STRIP_VIEW_STORAGE_KEY,
  MIN_AGENT_COLS,
  MIN_BROWSER_COLS,
  MIN_BROWSER_PANE_COLS,
  WORKSTATION_CELL,
  agentPaneFits,
  barHeightOf,
  barIsNarrow,
  browserIsLow,
  isAgentPane,
  isStripView,
  layoutWorkstation,
  readStoredAgentPane,
  readStoredInfoView,
  readStoredStripView,
  readStoredSwitch,
  snapCount,
  storeAgentPane,
  storeInfoView,
  storeStripView,
  storeSwitch,
  workstationForm,
} from './workstation-layout'
import { standsUpright } from './upright-plates'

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
  it('sits on the 20px row of the module, two of them to a bar', () => {
    expect(WORKSTATION_CELL).toBe(20)
    expect(HEADER_ROWS * WORKSTATION_CELL).toBe(40)
    expect(BAR_TABS_ROWS * WORKSTATION_CELL).toBe(40)
    expect(DEFAULT_BROWSER_COLS * WORKSTATION_CELL).toBe(280)
    // The least a chain's effects stand upright in: one is 300 px high as the kit draws it.
    expect(DEFAULT_DEVICE_ROWS * WORKSTATION_CELL).toBe(300)
  })
})

describe('the bottom bar\'s view', () => {
  it('starts on the mix with room for a long fader, and a chain is as tall as the mix', () => {
    expect(DEFAULT_STRIP_VIEW).toBe('mix')
    expect(DEFAULT_VIEW_ROWS).toEqual({
      chain: DEFAULT_MIX_ROWS,
      mix: DEFAULT_MIX_ROWS,
      perform: DEFAULT_PERFORM_ROWS,
    })
    // From the mix to a chain and back the bar does not jump, and a chain's effects stand upright in it.
    expect(DEFAULT_VIEW_ROWS.chain).toBe(DEFAULT_VIEW_ROWS.mix)
    expect(DEFAULT_VIEW_ROWS.chain).toBeGreaterThanOrEqual(DEFAULT_DEVICE_ROWS)
    // The mix: the lines of a strip around a long fader.
    expect(DEFAULT_MIX_ROWS * WORKSTATION_CELL).toBe(360)
    // The perform deck: a head row, a row of labels, and eighteen rows for larger pads and more of them (`perform-size.ts`).
    expect(DEFAULT_PERFORM_ROWS * WORKSTATION_CELL).toBe(400)
  })

  it('gives a tall view way in a low window, down to the rows a chain\'s effects stand upright in and no further', () => {
    // 1000 px and up: the chain and the mix have their eighteen, and the bar is twenty with its tabs.
    expect(STRIP_VIEWS.map((view) => defaultViewRows(view, 50))).toEqual([18, 18, 20])
    expect(STRIP_VIEWS.map((view) => defaultViewRows(view, 60))).toEqual([18, 18, 20])
    // 900 px: sixteen, so the bar is eighteen with its tabs; the perform deck has its twenty.
    expect(STRIP_VIEWS.map((view) => defaultViewRows(view, 45))).toEqual([16, 16, 20])
    // 800 px: the chain and the mix are at their least, the perform deck comes down to eighteen.
    expect(STRIP_VIEWS.map((view) => defaultViewRows(view, 40))).toEqual([15, 15, 18])
    // Fifteen is the floor, so a chain's effects stand upright wherever the shell has the rows.
    expect(STRIP_VIEWS.map((view) => defaultViewRows(view, 30))).toEqual([15, 15, 15])
    expect(DEFAULT_DEVICE_ROWS).toBe(15)
    // Before the shell is measured.
    expect(STRIP_VIEWS.map((view) => defaultViewRows(view, 0))).toEqual([18, 18, 20])
  })

  it('gives the chain and the mix one height in a window of any height, so the bar does not jump between them', () => {
    for (let rows = 0; rows <= 80; rows++) {
      expect(defaultViewRows('chain', rows)).toBe(defaultViewRows('mix', rows))
    }
    // The height is kept for the two of them between them, and for the perform deck on its own.
    expect(STRIP_VIEWS.map(barHeightOf)).toEqual(['bar', 'bar', 'perform'])
  })

  it('knows a view from anything else', () => {
    expect(['chain', 'mix', 'perform'].every(isStripView)).toBe(true)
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
    // Left on the perform deck, the next visit opens on it.
    storeStripView(kept, 'perform')
    expect(readStoredStripView(kept)).toBe('perform')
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

describe('a switch that is kept', () => {
  it('is nothing until it is thrown, so each kind of screen starts its own way', () => {
    const store = storage()
    expect(readStoredSwitch(store, BROWSER_STORAGE_KEY)).toBeNull()
    storeSwitch(store, BROWSER_STORAGE_KEY, false)
    expect(store.items.get(BROWSER_STORAGE_KEY)).toBe('off')
    expect(readStoredSwitch(store, BROWSER_STORAGE_KEY)).toBe(false)
    storeSwitch(store, BROWSER_STORAGE_KEY, true)
    expect(readStoredSwitch(store, BROWSER_STORAGE_KEY)).toBe(true)
  })

  it('is nothing on a value it does not know, and without storage', () => {
    expect(readStoredSwitch(storage({ [BROWSER_STORAGE_KEY]: 'ajar' }), BROWSER_STORAGE_KEY)).toBeNull()
    expect(readStoredSwitch(storage({ [BROWSER_STORAGE_KEY]: 'on' }, true), BROWSER_STORAGE_KEY)).toBeNull()
    expect(readStoredSwitch(null, BROWSER_STORAGE_KEY)).toBeNull()
    expect(() => storeSwitch(storage({}, true), BROWSER_STORAGE_KEY, true)).not.toThrow()
    expect(() => storeSwitch(null, BROWSER_STORAGE_KEY, true)).not.toThrow()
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
  it('gives the top bar two rows of the module, and one where it is a menu', () => {
    const wide = layoutWorkstation({ widthPx: 1440, heightPx: 900, cellPx: 20 }, { browserCols: 12, deviceRows: 6 })
    expect(wide).toMatchObject({ headerRows: HEADER_ROWS, contentStart: HEADER_ROWS + 1 })
    // The least shell that is not short still leaves the field its rows under it.
    const least = layoutWorkstation({ widthPx: 1440, heightPx: SHORT_ROWS * 20, cellPx: 20 }, { browserCols: 12, deviceRows: 60 })
    expect(least).toMatchObject({ headerRows: HEADER_ROWS, contentRows: MIN_TIMELINE_ROWS })
    expect(least.deviceRows).toBe(SHORT_ROWS - HEADER_ROWS - MIN_TIMELINE_ROWS - STATUS_ROWS)
  })

  it('stands the bar\'s tabs over its view, which keeps the rows it was given', () => {
    const size = { widthPx: 1440, heightPx: 900, cellPx: 20 }
    const bar = layoutWorkstation(size, { browserCols: 12, deviceRows: 16 })
    expect(bar).toMatchObject({ barTabsRows: BAR_TABS_ROWS, deviceRows: 16 + BAR_TABS_ROWS })
    // The perform deck has a head of its own: no tabs over it.
    expect(layoutWorkstation(size, { browserCols: 12, deviceRows: 16, deck: true })).toMatchObject({ barTabsRows: 0, deviceRows: 16 })
    // Folded, the bar is its tabs, and the deck its one row.
    const folded = { browserCols: 12, deviceRows: 16, barOpen: false }
    expect(layoutWorkstation(size, folded)).toMatchObject({ barTabsRows: 0, deviceRows: FOLDED_BAR_ROWS })
    expect(layoutWorkstation(size, { ...folded, deck: true })).toMatchObject({ barTabsRows: 0, deviceRows: FOLDED_DECK_ROWS })
  })

  it('consumes every complete viewport row', () => {
    const layout = layoutWorkstation(
      { widthPx: 1440, heightPx: 900, cellPx: 20 },
      { browserCols: 12, deviceRows: 6 },
    )
    expect(layout.rowCount).toBe(45)
    expect(layout.headerRows + layout.contentRows + layout.deviceRows + layout.statusRows).toBe(45)
    // The status bar has the last row, under the bottom bar.
    expect(layout.statusRows).toBe(STATUS_ROWS)
    expect(layout.deviceStart + layout.deviceRows).toBe(layout.statusStart)
    expect(layout.statusStart).toBe(45)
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
    // Nor is the browser beside the field there: the field has every column.
    expect(layout.timelineCols).toBe(29)
  })

  it('gives the info view the corner under the browser, as wide as the browser up to its most', () => {
    const size = { widthPx: 1440, heightPx: 900, cellPx: 20 }
    // Hidden unless asked for: the bottom bar starts at the shell's edge.
    expect(layoutWorkstation(size, { browserCols: 12, deviceRows: 6 }).infoCols).toBe(0)
    const shown = layoutWorkstation(size, { browserCols: 12, deviceRows: 6, infoView: true })
    expect(shown.infoCols).toBe(12)
    // Nothing else moves: the corner is taken from the bottom bar alone.
    expect(shown).toMatchObject({ infoCornerRows: 8, browserRows: shown.contentRows })
    expect({ ...shown, infoCols: 0, infoCornerRows: 0 }).toEqual(layoutWorkstation(size, { browserCols: 12, deviceRows: 6 }))
    // It goes along with a browser dragged wide while the bar beside it keeps its least,
    const most = 72 - MIN_BAR_COLS
    for (const browserCols of [DEFAULT_BROWSER_COLS + 1, MAX_INFO_COLS, 30, most]) {
      expect(layoutWorkstation(size, { browserCols, deviceRows: 6, infoView: true }).infoCols).toBe(browserCols)
    }
    expect(layoutWorkstation(size, { browserCols: most + 4, deviceRows: 6, infoView: true }).infoCols).toBe(most)
    // and in a shell with no such room up to its most.
    const tight = { widthPx: 1000, heightPx: 900, cellPx: 20 }
    expect(layoutWorkstation(tight, { browserCols: 24, deviceRows: 6, infoView: true }).infoCols).toBe(MAX_INFO_COLS)
    // A narrower browser takes the info view with it.
    const slim = layoutWorkstation({ widthPx: 720, heightPx: 800, cellPx: 20 }, { browserCols: 11, deviceRows: 6, infoView: true })
    expect(slim.infoCols).toBe(11)
    // With the browser put away the corner keeps the browser's usual width,
    expect(layoutWorkstation(size, { browserCols: 30, deviceRows: 6, infoView: true, browser: false }).infoCols).toBe(
      DEFAULT_BROWSER_COLS,
    )
    // and beside a folded bar there is no corner to speak of.
    expect(layoutWorkstation(size, { browserCols: 12, deviceRows: 6, infoView: true, barOpen: false }).infoCols).toBe(0)
  })

  it('brings the browser down beside a tall bar to an info view of its own rows', () => {
    const size = { widthPx: 1440, heightPx: 900, cellPx: 20 }
    const tall = layoutWorkstation(size, { browserCols: 12, deviceRows: 16, infoView: true })
    // The info view keeps the bar's last eight rows; the ten over them are the browser's.
    expect(tall).toMatchObject({ infoCols: 12, infoCornerRows: INFO_CORNER_ROWS, deviceRows: 18 })
    expect(tall.browserRows).toBe(tall.contentRows + 10)
    // The field and the bar are where they were.
    expect({ ...tall, infoCols: 0, infoCornerRows: 0, browserRows: tall.contentRows }).toEqual(
      layoutWorkstation(size, { browserCols: 12, deviceRows: 16 }),
    )
    // A browser wider than the info view's most does not come down: the corner is as tall as the bar.
    const wide = layoutWorkstation(size, { browserCols: 40, deviceRows: 16, infoView: true })
    expect(wide).toMatchObject({ infoCols: 72 - MIN_BAR_COLS, infoCornerRows: 18, browserRows: wide.contentRows })
    // Up to there it keeps its rows, one step wider and ten.
    for (const browserCols of [DEFAULT_BROWSER_COLS, DEFAULT_BROWSER_COLS + 1, 24]) {
      expect(layoutWorkstation(size, { browserCols, deviceRows: 16, infoView: true }).browserRows).toBe(tall.browserRows)
    }
    // So it is with the browser put away,
    const away = layoutWorkstation(size, { browserCols: 12, deviceRows: 16, infoView: true, browser: false })
    expect(away).toMatchObject({ infoCols: DEFAULT_BROWSER_COLS, infoCornerRows: 18, browserRows: away.contentRows })
    // and without the info view the browser ends where the field does.
    const plain = layoutWorkstation(size, { browserCols: 12, deviceRows: 16 })
    expect(plain).toMatchObject({ infoCornerRows: 0, browserRows: plain.contentRows })
  })

  it('clamps the browser so the timeline keeps a minimum span', () => {
    const layout = layoutWorkstation(
      { widthPx: 800, heightPx: 800, cellPx: 20 },
      { browserCols: 40, deviceRows: 6 },
    )
    expect(layout.colCount).toBe(40)
    expect(layout.browserCols).toBe(28)
    expect(layout.timelineCol).toBe(29)
  })

  it('keeps the browser as a pane wide enough for the words of its tabs', () => {
    const size = { widthPx: 1280, heightPx: 800, cellPx: 20 }
    expect(layoutWorkstation(size, { browserCols: 1, deviceRows: 6 }).browserCols).toBe(MIN_BROWSER_PANE_COLS)
    // A width asked for under the least (dragged, or from the agent) comes up to it, and the field has the rest.
    const least = layoutWorkstation(size, { browserCols: 6, deviceRows: 6 })
    expect(least).toMatchObject({ browserCols: 11, timelineCol: 12, timelineCols: 53 })
    // A drawer lies over the field and keeps its own least.
    expect(layoutWorkstation({ widthPx: 390, heightPx: 844, cellPx: 20 }, { browserCols: 1, deviceRows: 6 }).browserCols).toBe(
      MIN_BROWSER_COLS,
    )
  })

  it('clamps the device strip so the timeline keeps a minimum height', () => {
    const layout = layoutWorkstation(
      { widthPx: 1440, heightPx: 900, cellPx: 20 },
      { browserCols: 12, deviceRows: 60 },
    )
    expect(layout.deviceRows).toBe(35)
    expect(layout.contentRows).toBe(MIN_TIMELINE_ROWS)
  })

  it('gives a chain of fifteen rows its rows down to a window 27 rows high, and fewer in a lower one, where its effects lie flat', () => {
    const chain = { browserCols: 12, deviceRows: DEFAULT_DEVICE_ROWS }
    const viewOf = (layout: ReturnType<typeof layoutWorkstation>) => layout.deviceRows - layout.barTabsRows
    // 28 rows: the least a window has with a status bar.
    const desk = layoutWorkstation({ widthPx: 1280, heightPx: 560, cellPx: 20 }, chain)
    expect(desk).toMatchObject({ short: false, statusRows: 1, deviceRows: 17, contentRows: 8 })
    expect(standsUpright(viewOf(desk))).toBe(true)
    // 27 rows, a short window with no status bar: one for the top bar, nine for the field, two for the tabs, fifteen for the view.
    const fits = layoutWorkstation({ widthPx: 1280, heightPx: 540, cellPx: 20 }, chain)
    expect(fits).toMatchObject({ short: true, statusRows: 0, deviceRows: 17, contentRows: SHORT_FIELD_ROWS })
    expect(standsUpright(viewOf(fits))).toBe(true)
    // One row lower the view is clamped to fourteen, and a plate 300 px high no longer stands in it.
    const low = layoutWorkstation({ widthPx: 1280, heightPx: 520, cellPx: 20 }, chain)
    expect(low).toMatchObject({ barOpen: true, deviceRows: 16, contentRows: SHORT_FIELD_ROWS })
    expect(standsUpright(viewOf(low))).toBe(false)
    expect(low.headerRows + low.contentRows + low.deviceRows + low.statusRows).toBe(low.rowCount)
    // A narrow shell leaves the field fifteen, for its tools have more lines there: 33 rows for the same view.
    expect(viewOf(layoutWorkstation({ widthPx: 393, heightPx: 660, cellPx: 20 }, chain))).toBe(15)
    expect(viewOf(layoutWorkstation({ widthPx: 393, heightPx: 640, cellPx: 20 }, chain))).toBe(14)
    // The info view's strip takes four rows more from what the bar can have.
    const withStrip = layoutWorkstation({ widthPx: 393, heightPx: 720, cellPx: 20 }, { ...chain, infoView: true })
    expect(withStrip).toMatchObject({ infoRows: INFO_STRIP_ROWS, deviceRows: 16, contentRows: NARROW_FIELD_ROWS })
    expect(standsUpright(viewOf(withStrip))).toBe(false)
  })

  it('leaves the field of a small screen rows to paint on over the open bar, and the bar gives way first', () => {
    const open = (widthPx: number, heightPx: number, more = {}) =>
      layoutWorkstation({ widthPx, heightPx, cellPx: 20 }, { browserCols: 12, deviceRows: DEFAULT_MIX_ROWS, ...more })
    const viewOf = (layout: ReturnType<typeof layoutWorkstation>) => layout.deviceRows - layout.barTabsRows
    // Phones upright, as large as they are drawn there: 390 by 844, 360 by 740 and 375 by 667.
    expect(open(312, 676)).toMatchObject({ contentRows: NARROW_FIELD_ROWS })
    expect(open(288, 592)).toMatchObject({ contentRows: NARROW_FIELD_ROWS })
    expect(viewOf(open(288, 592))).toBe(11)
    expect(open(300, 533)).toMatchObject({ contentRows: NARROW_FIELD_ROWS })
    // On their side: 844 by 390, 812 by 375 and 932 by 430. The view keeps three rows, and the field has the rest up to nine.
    for (const [widthPx, heightPx, view] of [[675, 312, 3], [650, 300, 3], [745, 344, 5]]) {
      expect(open(widthPx, heightPx)).toMatchObject({ barOpen: true, contentRows: SHORT_FIELD_ROWS })
      expect(viewOf(open(widthPx, heightPx))).toBe(view)
    }
    // Lower still the view keeps its three rows, and the field no less than its least.
    expect(open(650, 280)).toMatchObject({ barOpen: true, contentRows: SHORT_FIELD_ROWS - 1 })
    expect(viewOf(open(650, 280))).toBe(LOW_VIEW_LEAST_ROWS)
    // The perform deck is what is played while it stands there: over it the field has its least and no more.
    expect(open(288, 592, { deviceRows: 60, deck: true })).toMatchObject({ contentRows: MIN_TIMELINE_ROWS })
    // A desktop's bar is as tall as it is dragged.
    expect(open(1440, 900, { deviceRows: 60 })).toMatchObject({ contentRows: MIN_TIMELINE_ROWS })
  })

  it('has no status bar on a small screen, where the top bar\'s menu holds its cells', () => {
    const phone = layoutWorkstation({ widthPx: 390, heightPx: 844, cellPx: 20 }, { browserCols: 12, deviceRows: 6 })
    expect(phone.menuBar).toBe(true)
    expect(phone.statusRows).toBe(0)
    expect(phone.headerRows + phone.contentRows + phone.infoRows + phone.deviceRows).toBe(phone.rowCount)
    expect(phone.statusStart).toBe(phone.rowCount + 1)
    expect(statusRowsFor({ narrow: false, short: true })).toBe(0)
    expect(statusRowsFor({ narrow: false, short: false })).toBe(STATUS_ROWS)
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
      infoCols: 14,
      // As tall as the fallback's bar, or the corner would be a hole beside it until the shell is measured.
      infoCornerRows: FALLBACK_LAYOUT.deviceRows,
    })
    expect(FALLBACK_LAYOUT.infoCols).toBe(0)
    expect(FALLBACK_LAYOUT.infoCornerRows).toBe(0)
  })

  it('keeps a docked agent pane in the fallback, so the first render already has it', () => {
    const unmeasured = { widthPx: 0, heightPx: 0, cellPx: 20 }
    const layout = layoutWorkstation(unmeasured, { browserCols: 12, deviceRows: 6, agentCols: 19 })
    expect(layout).toEqual({ ...FALLBACK_LAYOUT, agentCols: 19, timelineCols: 15 })
    expect(layoutWorkstation(unmeasured, { browserCols: 12, deviceRows: 6, agentCols: 200 }).timelineCols).toBe(12)
  })
})


describe('a small screen', () => {
  const phone = { widthPx: 393, heightPx: 740, cellPx: 20 }
  const phoneOnItsSide = { widthPx: 852, heightPx: 360, cellPx: 20 }
  const ipad = { widthPx: 820, heightPx: 1106, cellPx: 20 }
  const ipadOnItsSide = { widthPx: 1180, heightPx: 746, cellPx: 20 }
  const ipadShared = { widthPx: 590, heightPx: 746, cellPx: 20 }

  it('is narrow under 36 cells across and short under 28 rows down', () => {
    expect(workstationForm(phone)).toEqual({ narrow: true, short: false })
    expect(workstationForm(phoneOnItsSide)).toEqual({ narrow: false, short: true })
    expect(workstationForm(ipad)).toEqual({ narrow: false, short: false })
    expect(workstationForm(ipadOnItsSide)).toEqual({ narrow: false, short: false })
    expect(workstationForm(ipadShared)).toEqual({ narrow: true, short: false })
    expect(workstationForm({ widthPx: NARROW_COLS * 20, heightPx: SHORT_ROWS * 20, cellPx: 20 })).toEqual({
      narrow: false,
      short: false,
    })
    expect(workstationForm({ widthPx: NARROW_COLS * 20 - 1, heightPx: SHORT_ROWS * 20 - 1, cellPx: 20 })).toEqual({
      narrow: true,
      short: true,
    })
    // Before the shell is measured it is neither: the first render is the desktop's.
    expect(workstationForm({ widthPx: 0, heightPx: 0, cellPx: 20 })).toEqual({ narrow: false, short: false })
  })

  it('leaves an iPad the desktop shell, upright and on its side', () => {
    for (const size of [ipad, ipadOnItsSide]) {
      const layout = layoutWorkstation(size, { browserCols: 12, deviceRows: 13, infoView: true })
      expect(layout).toMatchObject({ menuBar: false, browser: 'pane', barOpen: true, headerRows: 2 })
      expect(layout.timelineCol).toBe(13)
      expect(layout.infoCols).toBe(12)
      expect(layout.infoRows).toBe(0)
    }
  })

  it('keeps the top bar to one row with a menu', () => {
    for (const size of [phone, phoneOnItsSide, ipadShared]) {
      const layout = layoutWorkstation(size, { browserCols: 12, deviceRows: 6 })
      expect(layout.menuBar).toBe(true)
      expect(layout.headerRows).toBe(MENU_BAR_ROWS)
      expect(layout.contentStart).toBe(MENU_BAR_ROWS + 1)
    }
  })

  it('lays the browser over the field in a narrow shell, and takes no column from it', () => {
    const open = layoutWorkstation(phone, { browserCols: 12, deviceRows: 6 })
    expect(open.colCount).toBe(19)
    expect(open.browser).toBe('drawer')
    expect(open.browserCols).toBe(12)
    expect(open.timelineCol).toBe(1)
    expect(open.timelineCols).toBe(19)
    // The drawer leaves some of the field showing beside it, to press and close it,
    expect(layoutWorkstation(phone, { browserCols: 40, deviceRows: 6 }).browserCols).toBe(16)
    expect(layoutWorkstation({ ...phone, widthPx: 320 }, { browserCols: 40, deviceRows: 6 }).browserCols).toBe(16 - DRAWER_MARGIN_COLS)
    // and on an iPad sharing its screen it is no wider than its most.
    expect(layoutWorkstation(ipadShared, { browserCols: 40, deviceRows: 6 }).browserCols).toBe(MAX_DRAWER_COLS)
  })

  it('has the drawer of a phone, and a pane with few rows, give way to its list', () => {
    const low = (size: typeof phone, intent = {}) => browserIsLow(layoutWorkstation(size, { browserCols: 12, deviceRows: 13, infoView: true, ...intent }))
    expect(low(phone)).toBe(true)
    expect(low(phoneOnItsSide)).toBe(true)
    // An iPad has the rows for all that stands round the list, a low window of a desktop does not.
    expect(low(ipad)).toBe(false)
    expect(low({ widthPx: 1440, heightPx: 900, cellPx: 20 })).toBe(false)
    expect(low({ widthPx: 1280, heightPx: 620, cellPx: 20 })).toBe(true)
    // Put away there is nothing to give way.
    expect(low(phone, { browser: false })).toBe(false)
  })

  it('gives the field the browser\'s columns when it is put away, on any screen', () => {
    const wide = layoutWorkstation(ipadOnItsSide, { browserCols: 12, deviceRows: 6, browser: false })
    expect(wide.browser).toBe('hidden')
    expect(wide.timelineCol).toBe(1)
    expect(wide.timelineCols).toBe(wide.colCount)
    // The width it had is kept for when it comes back.
    expect(wide.browserCols).toBe(12)
    const docked = layoutWorkstation(ipadOnItsSide, { browserCols: 12, deviceRows: 6, browser: false, agentCols: 19 })
    expect(docked.timelineCols + docked.agentCols).toBe(docked.colCount)
    expect(layoutWorkstation(phone, { browserCols: 12, deviceRows: 6, browser: false }).browser).toBe('hidden')
  })

  it('folds the bottom bar to its tabs and gives its rows to the field', () => {
    const open = layoutWorkstation(phoneOnItsSide, { browserCols: 12, deviceRows: 13 })
    const folded = layoutWorkstation(phoneOnItsSide, { browserCols: 12, deviceRows: 13, barOpen: false })
    expect(open.rowCount).toBe(18)
    // Open, the bar is as tall as the field's rows let it be.
    expect(open).toMatchObject({ barOpen: true, deviceRows: 8, contentRows: SHORT_FIELD_ROWS })
    expect(folded).toMatchObject({ barOpen: false, deviceRows: FOLDED_BAR_ROWS, contentRows: 15, deviceStart: 17 })
    expect(folded.headerRows + folded.contentRows + folded.deviceRows).toBe(folded.rowCount)
    // A shell with no rows for an open bar under the field's least keeps it folded whatever is asked.
    const low = layoutWorkstation({ ...phoneOnItsSide, heightPx: 230 }, { browserCols: 12, deviceRows: 6, barOpen: true })
    expect(low).toMatchObject({ rowCount: 11, barOpen: false, deviceRows: FOLDED_BAR_ROWS, contentRows: 8 })
  })

  it('shows the info view as a strip above the bottom bar in a narrow shell', () => {
    const hidden = layoutWorkstation(phone, { browserCols: 12, deviceRows: 13 })
    const shown = layoutWorkstation(phone, { browserCols: 12, deviceRows: 13, infoView: true })
    expect(hidden.infoRows).toBe(0)
    expect(shown.infoRows).toBe(INFO_STRIP_ROWS)
    // No corner: the bar keeps the shell's whole width, and the strip's rows come from the field.
    expect(shown.infoCols).toBe(0)
    expect(shown.deviceRows).toBe(hidden.deviceRows)
    expect(shown.contentRows).toBe(hidden.contentRows - INFO_STRIP_ROWS)
    expect(shown.deviceStart).toBe(hidden.deviceStart)
    expect(shown.headerRows + shown.contentRows + shown.infoRows + shown.deviceRows).toBe(shown.rowCount)
    // A wide shell has its corner, never the strip, even when it is short.
    expect(layoutWorkstation(phoneOnItsSide, { browserCols: 12, deviceRows: 6, infoView: true }).infoRows).toBe(0)
    // No strip where it would leave the field less than its least.
    const low = layoutWorkstation({ ...phone, heightPx: 260 }, { browserCols: 12, deviceRows: 2, infoView: true })
    expect(low.infoRows).toBe(0)
    expect(low.contentRows).toBeGreaterThanOrEqual(MIN_TIMELINE_ROWS)
  })

  it('stands the bar\'s tabs over its view on a phone and an iPad as on a desktop', () => {
    for (const size of [phone, ipad, ipadOnItsSide, ipadShared]) {
      const chain = layoutWorkstation(size, { browserCols: 12, deviceRows: DEFAULT_DEVICE_ROWS })
      expect(chain.barTabsRows).toBe(BAR_TABS_ROWS)
      expect(chain.deviceRows - chain.barTabsRows).toBe(DEFAULT_DEVICE_ROWS)
      expect(chain.headerRows + chain.contentRows + chain.infoRows + chain.deviceRows + chain.statusRows).toBe(chain.rowCount)
      const folded = layoutWorkstation(size, { browserCols: 12, deviceRows: DEFAULT_DEVICE_ROWS, barOpen: false })
      expect(folded).toMatchObject({ deviceRows: FOLDED_BAR_ROWS, barTabsRows: 0 })
    }
    // Across a phone the perform deck's head takes a row of its own over the deck.
    const deck = { browserCols: 12, deviceRows: DEFAULT_PERFORM_ROWS, deck: true }
    expect(layoutWorkstation(phone, deck)).toMatchObject({ barTabsRows: 1, deviceRows: DEFAULT_PERFORM_ROWS + 1 })
    expect(layoutWorkstation(ipad, deck)).toMatchObject({ barTabsRows: 0, deviceRows: DEFAULT_PERFORM_ROWS })
    // A phone on its side is 18 rows down: under the top bar's row the field keeps its nine, and the bar has the eight left.
    const low = layoutWorkstation(phoneOnItsSide, { browserCols: 12, deviceRows: DEFAULT_DEVICE_ROWS })
    expect(low).toMatchObject({ barTabsRows: BAR_TABS_ROWS, deviceRows: 8, contentRows: SHORT_FIELD_ROWS })
    expect(low.headerRows + low.contentRows + low.deviceRows).toBe(low.rowCount)

    // The field keeps its rows whatever is asked for.
    const tall = layoutWorkstation(phone, { browserCols: 12, deviceRows: 400 })
    expect(tall.contentRows).toBe(NARROW_FIELD_ROWS)
    expect(tall.headerRows + tall.contentRows + tall.deviceRows).toBe(tall.rowCount)
  })

  it('says the bottom bar is narrow by the bar\'s own width: the info view beside it takes from it', () => {
    const panes = { browserCols: 12, deviceRows: 10 }
    // A narrow shell: the bar is as wide as the shell, and the info view is a strip over it.
    expect(barIsNarrow(layoutWorkstation(phone, panes))).toBe(true)
    expect(barIsNarrow(layoutWorkstation(phone, { ...panes, infoView: true }))).toBe(true)
    expect(barIsNarrow(layoutWorkstation(ipadShared, panes))).toBe(true)
    // An upright iPad has the desktop shell: 41 cells for the bar alone, 29 beside the info view.
    expect(barIsNarrow(layoutWorkstation(ipad, panes))).toBe(false)
    expect(barIsNarrow(layoutWorkstation(ipad, { ...panes, infoView: true }))).toBe(true)
    // On its side, and on a desktop, the bar has its 36 cells either way.
    expect(barIsNarrow(layoutWorkstation(ipadOnItsSide, { ...panes, infoView: true }))).toBe(false)
    expect(barIsNarrow(layoutWorkstation({ widthPx: 1280, heightPx: 800, cellPx: 20 }, { ...panes, infoView: true }))).toBe(false)
    // The line itself: 36 cells are not narrow, 35 are.
    expect(barIsNarrow({ colCount: NARROW_COLS + 12, infoCols: 12 })).toBe(false)
    expect(barIsNarrow({ colCount: NARROW_COLS + 11, infoCols: 12 })).toBe(true)
  })

  it('falls back with the browser put away when the shell has not been measured', () => {
    const layout = layoutWorkstation({ widthPx: 0, heightPx: 0, cellPx: 20 }, { browserCols: 12, deviceRows: 6, browser: false })
    expect(layout).toEqual({ ...FALLBACK_LAYOUT, browser: 'hidden', timelineCol: 1, timelineCols: FALLBACK_LAYOUT.colCount })
  })
})

describe('focus mode', () => {
  const screens = {
    desktop: { widthPx: 1440, heightPx: 900, cellPx: 20 },
    ipad: { widthPx: 1180, heightPx: 820, cellPx: 20 },
    phone: { widthPx: 393, heightPx: 740, cellPx: 20 },
    phoneOnItsSide: { widthPx: 852, heightPx: 360, cellPx: 20 },
  }

  it('gives the field the whole shell on any screen: no top bar, browser, agent, bottom bar or status bar', () => {
    for (const [name, size] of Object.entries(screens)) {
      const layout = layoutWorkstation(size, {
        browserCols: 12,
        deviceRows: DEFAULT_DEVICE_ROWS,
        agentCols: DEFAULT_AGENT_COLS,
        infoView: true,
        focus: true,
      })
      expect(layout.focus, name).toBe(true)
      expect(layout, name).toMatchObject({
        headerRows: 0,
        statusRows: 0,
        deviceRows: 0,
        barTabsRows: 0,
        infoRows: 0,
        infoCols: 0,
        agentCols: 0,
        browser: 'hidden',
        barOpen: false,
        timelineCol: 1,
        contentStart: 1,
      })
      expect(layout.timelineCols, name).toBe(layout.colCount)
      expect(layout.contentRows, name).toBe(layout.rowCount)
      // What is put away starts past the last row, so nothing of it is on the grid.
      expect(layout.deviceStart, name).toBe(layout.rowCount + 1)
      expect(layout.statusStart, name).toBe(layout.rowCount + 1)
    }
  })

  it('gives the mixer its rows under the field when it is brought up, and nothing else a row or a column', () => {
    const intent = {
      browserCols: 12,
      deviceRows: DEFAULT_MIX_ROWS,
      agentCols: DEFAULT_AGENT_COLS,
      infoView: true,
      focus: true,
      focusMixer: true,
    }
    const layout = layoutWorkstation(screens.desktop, intent)
    expect(layout).toMatchObject({
      focus: true,
      headerRows: 0,
      statusRows: 0,
      infoRows: 0,
      infoCols: 0,
      agentCols: 0,
      browser: 'hidden',
      barOpen: true,
      barTabsRows: BAR_TABS_ROWS,
      deviceRows: DEFAULT_MIX_ROWS + BAR_TABS_ROWS,
      contentStart: 1,
      timelineCol: 1,
    })
    // The field keeps every column and the rows over the mixer; the mixer runs to the last row.
    expect(layout.timelineCols).toBe(layout.colCount)
    expect(layout.contentRows).toBe(layout.rowCount - DEFAULT_MIX_ROWS - BAR_TABS_ROWS)
    expect(layout.deviceStart).toBe(layout.contentRows + 1)
    expect(layout.deviceStart + layout.deviceRows - 1).toBe(layout.rowCount)

    // Away again, the layout is the field alone, as if the mixer had never been asked for.
    const { focusMixer: _mixer, ...alone } = intent
    expect(layoutWorkstation(screens.desktop, { ...intent, focusMixer: false })).toEqual(
      layoutWorkstation(screens.desktop, alone),
    )
    // Out of focus mode the switch says nothing.
    expect(layoutWorkstation(screens.desktop, { ...intent, focus: false })).toEqual(
      layoutWorkstation(screens.desktop, { ...alone, focus: false }),
    )
  })

  it('leaves the field and the bar on its foot their rows over the mixer, and gives the mixer none where they would not have them', () => {
    // An iPad on its side has 41 rows: a mixer asked 40 tall is cut to what the field can spare.
    const tall = layoutWorkstation(screens.ipad, { browserCols: 12, deviceRows: 40, focus: true, focusMixer: true })
    expect(tall.contentRows).toBe(MIN_FOCUS_ROWS)
    expect(tall.deviceRows).toBe(tall.rowCount - MIN_FOCUS_ROWS)
    // The tabs lie over the strips on a phone too.
    const phone = layoutWorkstation(screens.phone, { browserCols: 12, deviceRows: DEFAULT_MIX_ROWS, focus: true, focusMixer: true })
    expect(phone).toMatchObject({ narrow: true, barOpen: true, barTabsRows: BAR_TABS_ROWS, deviceRows: DEFAULT_MIX_ROWS + BAR_TABS_ROWS })
    // A phone on its side has 18 rows: eight for the mixer, less than it asks.
    const low = layoutWorkstation(screens.phoneOnItsSide, { browserCols: 12, deviceRows: DEFAULT_MIX_ROWS, focus: true, focusMixer: true })
    expect(low).toMatchObject({ barOpen: true, deviceRows: 18 - MIN_FOCUS_ROWS, contentRows: MIN_FOCUS_ROWS })
    // Too low for the field, its bar, the tabs and two rows of mixer: the field keeps the shell.
    const tiny = layoutWorkstation({ widthPx: 600, heightPx: 220, cellPx: 20 }, { browserCols: 12, deviceRows: DEFAULT_MIX_ROWS, focus: true, focusMixer: true })
    expect(tiny).toMatchObject({ focus: true, barOpen: false, deviceRows: 0, contentRows: 11 })
    expect(tiny.deviceStart).toBe(tiny.rowCount + 1)
  })

  it('still says what kind of screen it is, for the bar under the field', () => {
    const intent = { browserCols: 12, deviceRows: 6, focus: true }
    expect(layoutWorkstation(screens.desktop, intent)).toMatchObject({ narrow: false, short: false })
    expect(layoutWorkstation(screens.phone, intent)).toMatchObject({ narrow: true, short: false })
    expect(layoutWorkstation(screens.phoneOnItsSide, intent)).toMatchObject({ narrow: false, short: true })
  })

  it('fits a shell too small for the full layout', () => {
    const tiny = { widthPx: 300, heightPx: 120, cellPx: 20 }
    expect(layoutWorkstation(tiny, { browserCols: 12, deviceRows: 6 }).focus).toBe(false)
    const focused = layoutWorkstation(tiny, { browserCols: 12, deviceRows: 6, focus: true })
    expect(focused.focus).toBe(true)
    expect(focused.contentRows).toBe(6)
  })

  it('is off unless asked for, and the layout is what it was', () => {
    const size = screens.desktop
    const plain = layoutWorkstation(size, { browserCols: 12, deviceRows: 6 })
    expect(plain.focus).toBe(false)
    expect(layoutWorkstation(size, { browserCols: 12, deviceRows: 6, focus: false })).toEqual(plain)
    expect(FALLBACK_LAYOUT.focus).toBe(false)
  })

  it('falls back, still in focus, before the shell is measured', () => {
    const layout = layoutWorkstation({ widthPx: 0, heightPx: 0, cellPx: 20 }, { browserCols: 12, deviceRows: 6, focus: true })
    expect(layout.focus).toBe(true)
    expect(layout.headerRows).toBe(0)
    expect(layout.browser).toBe('hidden')
  })

  it('is kept as a switch of its own, unset until it has been switched by hand', () => {
    const kept = storage()
    expect(readStoredSwitch(kept, FOCUS_STORAGE_KEY)).toBeNull()
    storeSwitch(kept, FOCUS_STORAGE_KEY, true)
    expect(kept.items.get('ambient-live.focus')).toBe('on')
    expect(readStoredSwitch(kept, FOCUS_STORAGE_KEY)).toBe(true)
    storeSwitch(kept, FOCUS_STORAGE_KEY, false)
    expect(kept.items.get('ambient-live.focus')).toBe('off')
    expect(readStoredSwitch(kept, FOCUS_STORAGE_KEY)).toBe(false)
  })
})
