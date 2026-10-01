import { describe, expect, it } from 'vitest'

import { panelFocusStep, panelPlace } from './settings-menu'

describe('panelPlace', () => {
  it('hangs the panel under the cell with their right edges together', () => {
    // The Settings cell is the header's last: 60 px wide, one 20 px row high.
    expect(panelPlace({ bottom: 20, right: 1440 }, 1440)).toEqual({ top: 20, right: 0 })
    expect(panelPlace({ bottom: 20, right: 1380 }, 1440)).toEqual({ top: 20, right: 60 })
  })

  it('stays on screen when the cell is cut off by a narrow window', () => {
    expect(panelPlace({ bottom: 20, right: 1300 }, 1280)).toEqual({ top: 20, right: 0 })
    expect(panelPlace({ bottom: -5, right: 100 }, 1280).top).toBe(0)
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
