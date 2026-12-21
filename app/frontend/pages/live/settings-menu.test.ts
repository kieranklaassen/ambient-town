import { describe, expect, it } from 'vitest'

import { panelFit, panelFocusStep, panelPlace, sectionStep, settingsSections } from './settings-menu'

describe('panelPlace', () => {
  it('hangs the panel under the cell with their right edges together', () => {
    // The Settings cell is the header's last: 60 px wide, one 20 px row high.
    // Eight pixels stay between a panel and the window's edge.
    expect(panelPlace({ bottom: 20, right: 1440 }, 1440)).toEqual({ top: 20, right: 8 })
    expect(panelPlace({ bottom: 20, right: 1380 }, 1440)).toEqual({ top: 20, right: 60 })
  })

  it('stays on screen when the cell is cut off by a narrow window', () => {
    expect(panelPlace({ bottom: 20, right: 1300 }, 1280)).toEqual({ top: 20, right: 8 })
    expect(panelPlace({ bottom: -5, right: 100 }, 1280).top).toBe(0)
  })

  it('does not start left of the screen under a cell at the left of a phone\'s menu', () => {
    // A 180 px panel under a cell that ends 60 px in: its left edge is 8 px off the screen's.
    expect(panelPlace({ bottom: 40, right: 60 }, 393, 180)).toEqual({ top: 40, right: 205 })
    // Under a cell far enough in, it still hangs from the cell's right edge.
    expect(panelPlace({ bottom: 40, right: 300 }, 393, 180)).toEqual({ top: 40, right: 93 })
    // A panel wider than the screen starts beside its right edge and is cut to it by panelFit.
    expect(panelPlace({ bottom: 40, right: 60 }, 160, 180)).toEqual({ top: 40, right: 8 })
  })
})

describe('panelFit', () => {
  it('keeps a panel 8 px inside the screen under the bar, and scrolls what does not fit', () => {
    expect(panelFit(20)).toEqual({ maxHeight: 'calc(100dvh - 28px)', maxWidth: 'calc(100vw - 16px)', overflowY: 'auto' })
  })
})

describe('panelFocusStep', () => {
  const rows = 6

  it('walks down with Tab, the down arrow and the right arrow', () => {
    for (const key of ['Tab', 'ArrowDown', 'ArrowRight']) {
      expect(panelFocusStep(key, false, 0, rows), key).toBe(1)
      expect(panelFocusStep(key, false, 4, rows), key).toBe(5)
    }
  })

  it('walks up with Shift+Tab, the up arrow and the left arrow', () => {
    expect(panelFocusStep('Tab', true, 3, rows)).toBe(2)
    expect(panelFocusStep('ArrowUp', false, 3, rows)).toBe(2)
    expect(panelFocusStep('ArrowLeft', false, 3, rows)).toBe(2)
  })

  it('wraps at both ends, so focus never leaves the panel', () => {
    expect(panelFocusStep('Tab', false, rows - 1, rows)).toBe(0)
    expect(panelFocusStep('Tab', true, 0, rows)).toBe(rows - 1)
    expect(panelFocusStep('ArrowDown', false, rows - 1, rows)).toBe(0)
    expect(panelFocusStep('ArrowUp', false, 0, rows)).toBe(rows - 1)
  })

  it('enters at the near end when focus is on none of the rows', () => {
    expect(panelFocusStep('Tab', false, -1, rows)).toBe(0)
    expect(panelFocusStep('Tab', true, -1, rows)).toBe(rows - 1)
  })

  it('leaves every other key alone', () => {
    for (const key of ['Enter', ' ', 'Escape', 'a', 'Home', '1']) {
      expect(panelFocusStep(key, false, 2, rows), key).toBeNull()
    }
  })

  it('moves nothing in a panel with no rows', () => {
    expect(panelFocusStep('Tab', false, -1, 0)).toBeNull()
  })
})

describe('settingsSections', () => {
  it('lists Look, Agent and General anywhere, and the rest where there is something to show in them', () => {
    expect(settingsSections({ audio: false, link: false, files: false, account: false })).toEqual(['look', 'agent', 'general'])
    // A browser tab on the site, signed in.
    expect(settingsSections({ audio: true, link: false, files: false, account: true })).toEqual([
      'look',
      'audio',
      'agent',
      'account',
      'general',
    ])
    // The desktop app, signed in: every section, in the sidebar's order.
    expect(settingsSections({ audio: true, link: true, files: true, account: true })).toEqual([
      'look',
      'audio',
      'link',
      'files',
      'agent',
      'account',
      'general',
    ])
  })

  it('lists Time second, and only where there is a piece to set it on', () => {
    expect(settingsSections({ time: true, audio: false, link: false, files: false, account: false })).toEqual([
      'look',
      'time',
      'agent',
      'general',
    ])
    expect(settingsSections({ time: true, audio: true, link: true, files: true, account: true })).toEqual([
      'look',
      'time',
      'audio',
      'link',
      'files',
      'agent',
      'account',
      'general',
    ])
    // Said to be without one, as where it is not said at all.
    expect(settingsSections({ time: false, audio: true, link: false, files: false, account: false })).toEqual([
      'look',
      'audio',
      'agent',
      'general',
    ])
  })
})

describe('sectionStep', () => {
  it('goes down and up the sidebar and round its ends', () => {
    expect(sectionStep('ArrowDown', 0, 4)).toBe(1)
    expect(sectionStep('ArrowDown', 3, 4)).toBe(0)
    expect(sectionStep('ArrowUp', 0, 4)).toBe(3)
    expect(sectionStep('ArrowUp', 2, 4)).toBe(1)
  })

  it('goes to the two ends with Home and End', () => {
    expect(sectionStep('Home', 2, 4)).toBe(0)
    expect(sectionStep('End', 0, 4)).toBe(3)
  })

  it('leaves every other key to the rows, and has nowhere to go with no sections', () => {
    for (const key of ['ArrowLeft', 'ArrowRight', 'Tab', 'Enter', 'a']) expect(sectionStep(key, 1, 4), key).toBeNull()
    expect(sectionStep('ArrowDown', 0, 0)).toBeNull()
  })
})
