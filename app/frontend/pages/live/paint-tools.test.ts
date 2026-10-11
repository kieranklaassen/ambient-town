import { describe, expect, it } from 'vitest'

import { automationPositions } from '@kieranklaassen/live-mix/react'

import { resolveShortcutAction } from './keymap'
import {
  AUTOMATION_GRAB_PX,
  PAINT_TOOLS,
  TOOL_HINTS,
  automationAt,
  automationNodeAt,
  dragAutomationPoint,
  fadeFieldValue,
  fadeReadout,
  levelFieldValue,
  levelReadout,
  paintRow,
  paintedSpan,
  strokeCursor,
  strokesUnderErase,
  toolHint,
  type PaintTool,
  type StrokeHover,
} from './paint-tools'
import {
  LOOP_LENGTH_SEC,
  ROOM_ROWS,
  ROW_PX,
  createSampleRegion,
  type AutomationPoint,
  type SampleRegion,
} from './timeline-model'

function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4 }),
    durationSec: 6,
    sourceDurationSec: 6,
    ...overrides,
  }
}

describe('PAINT_TOOLS', () => {
  it('lists select, paint, erase, automate and sketch on the keys the keymap gives them', () => {
    expect(PAINT_TOOLS.map((entry) => entry.tool)).toEqual(['select', 'paint', 'erase', 'automate', 'sketch'])
    for (const { tool, key } of PAINT_TOOLS) {
      const pressed = {
        key,
        code: `Digit${key}`,
        metaKey: false,
        ctrlKey: false,
        shiftKey: false,
        altKey: false,
        repeat: false,
        typing: false,
        overlayOpen: false,
        computerKeys: true,
        arrowsTaken: false,
      }
      expect(resolveShortcutAction(pressed), tool).toBe(`tool.${tool}`)
    }
  })

  it('names the letter Ableton Live has for the two modes it shares', () => {
    const liveKey = (tool: string) => PAINT_TOOLS.find((entry) => entry.tool === tool)?.liveKey
    expect(liveKey('paint')).toBe('B')
    expect(liveKey('automate')).toContain('A')
    expect(liveKey('select')).toBeUndefined()
    expect(liveKey('erase')).toBeUndefined()
    const pressed = {
      metaKey: false,
      ctrlKey: false,
      shiftKey: false,
      altKey: false,
      repeat: false,
      typing: false,
      overlayOpen: false,
      arrowsTaken: false,
    }
    expect(resolveShortcutAction({ ...pressed, key: 'b', code: 'KeyB', computerKeys: true })).toBe('tool.drawMode')
    expect(resolveShortcutAction({ ...pressed, key: 'a', code: 'KeyA', computerKeys: false })).toBe(
      'tool.automationMode',
    )
  })
})

describe('paintRow', () => {
  const y = (row: number) => row * ROW_PX + ROW_PX / 2

  it('puts the default two-row brush with its top row under the pointer', () => {
    expect(paintRow(y(0), 2)).toBe(0)
    expect(paintRow(y(3), 2)).toBe(3)
    expect(paintRow(3 * ROW_PX, 2)).toBe(3)
    expect(paintRow(3 * ROW_PX - 1, 2)).toBe(2)
  })

  it('centres taller brushes on the pointer', () => {
    expect(paintRow(y(3), 1)).toBe(3)
    expect(paintRow(y(3), 3)).toBe(2)
    expect(paintRow(y(3), 4)).toBe(2)
  })

  it('keeps the whole stroke inside the room', () => {
    const last = ROOM_ROWS - 1
    expect(paintRow(y(0), 4)).toBe(0)
    expect(paintRow(-30, 2)).toBe(0)
    expect(paintRow(y(last), 2)).toBe(ROOM_ROWS - 2)
    expect(paintRow(y(last), 4)).toBe(ROOM_ROWS - 4)
    expect(paintRow(y(40), 1)).toBe(last)
  })

  it('reads the pointer against rows as tall as they are drawn', () => {
    // The room fitted into a short pane: rows 12 px tall.
    expect(paintRow(3 * 12 + 6, 2, 12)).toBe(3)
    expect(paintRow(ROOM_ROWS * 12 - 1, 2, 12)).toBe(ROOM_ROWS - 2)
    // And into a tall one.
    expect(paintRow(3 * 30 + 15, 1, 30)).toBe(3)
  })

  it('treats the brush size the way the stroke will be clamped', () => {
    expect(paintRow(y(7), 9)).toBe(paintRow(y(7), 4))
    expect(paintRow(y(7), 0)).toBe(paintRow(y(7), 1))
  })
})

describe('paintedSpan', () => {
  it('starts as the one grid cell the press landed in', () => {
    expect(paintedSpan(3.2, 3.2)).toEqual({ startSec: 3, durationSec: 0.5 })
    expect(paintedSpan(3.5, 3.5)).toEqual({ startSec: 3.5, durationSec: 0.5 })
    expect(paintedSpan(3.99, 3.99)).toEqual({ startSec: 3.5, durationSec: 0.5 })
  })

  it('grows forward to the end of the cell under the pointer', () => {
    expect(paintedSpan(3.2, 5.1)).toEqual({ startSec: 3, durationSec: 2.5 })
    expect(paintedSpan(3.2, 5.5)).toEqual({ startSec: 3, durationSec: 2.5 })
    expect(paintedSpan(3.2, 5.51)).toEqual({ startSec: 3, durationSec: 3 })
  })

  it('grows backward from the pointer’s cell, keeping the cell of the press', () => {
    expect(paintedSpan(3.2, 1.3)).toEqual({ startSec: 1, durationSec: 2.5 })
    expect(paintedSpan(3.2, 2.9)).toEqual({ startSec: 2.5, durationSec: 1 })
    // Still inside the pressed cell, left of the press: nothing more than the cell.
    expect(paintedSpan(3.4, 3.1)).toEqual({ startSec: 3, durationSec: 0.5 })
  })

  it('stays inside the loop', () => {
    expect(paintedSpan(30.2, 40)).toEqual({ startSec: 30, durationSec: 2 })
    expect(paintedSpan(3.2, -5)).toEqual({ startSec: 0, durationSec: 3.5 })
    // A press on the very end still paints the last cell.
    expect(paintedSpan(LOOP_LENGTH_SEC, LOOP_LENGTH_SEC)).toEqual({
      startSec: LOOP_LENGTH_SEC - 0.5,
      durationSec: 0.5,
    })
    expect(paintedSpan(-2, -2)).toEqual({ startSec: 0, durationSec: 0.5 })
  })

  it('follows another grid step and loop length', () => {
    expect(paintedSpan(3.2, 5.1, 1)).toEqual({ startSec: 3, durationSec: 3 })
    expect(paintedSpan(7.2, 20, 0.5, 8)).toEqual({ startSec: 7, durationSec: 1 })
  })

  it('stops growing at the longest the brush’s sound lets a stroke be, against the cell of the press', () => {
    // A fill two seconds long: forward the stroke ends with it, however far the pointer goes on.
    expect(paintedSpan(4.2, 5.1, 0.5, LOOP_LENGTH_SEC, 2)).toEqual({ startSec: 4, durationSec: 1.5 })
    expect(paintedSpan(4.2, 5.9, 0.5, LOOP_LENGTH_SEC, 2)).toEqual({ startSec: 4, durationSec: 2 })
    expect(paintedSpan(4.2, 6.3, 0.5, LOOP_LENGTH_SEC, 2)).toEqual({ startSec: 4, durationSec: 2 })
    expect(paintedSpan(4.2, 30, 0.5, LOOP_LENGTH_SEC, 2)).toEqual({ startSec: 4, durationSec: 2 })
    // Backward it starts no earlier than its length before the end of the pressed cell.
    expect(paintedSpan(4.2, 3.1, 0.5, LOOP_LENGTH_SEC, 2)).toEqual({ startSec: 3, durationSec: 1.5 })
    expect(paintedSpan(4.2, 2.6, 0.5, LOOP_LENGTH_SEC, 2)).toEqual({ startSec: 2.5, durationSec: 2 })
    expect(paintedSpan(4.2, 0.3, 0.5, LOOP_LENGTH_SEC, 2)).toEqual({ startSec: 2.5, durationSec: 2 })
    // A sound with no such end (any other: no limit is given) is painted as far as the pointer goes.
    expect(paintedSpan(4.2, 30, 0.5, LOOP_LENGTH_SEC, Infinity)).toEqual(paintedSpan(4.2, 30, 0.5))
    // Float dust under a beat in seconds is no reason to cut: the span as painted.
    expect(paintedSpan(4.2, 5.9, 0.5, LOOP_LENGTH_SEC, 2 - 1e-9)).toEqual({ startSec: 4, durationSec: 2 })
  })

  it('paints freely with a step of 0, never shorter than a grabbable stroke', () => {
    const free = paintedSpan(3.2, 5.13, 0)
    expect(free.startSec).toBe(3.2)
    expect(free.durationSec).toBeCloseTo(1.93, 10)
    const back = paintedSpan(3.2, 1.3, 0)
    expect(back.startSec).toBe(1.3)
    expect(back.startSec + back.durationSec).toBeCloseTo(3.25, 10)
    const tap = paintedSpan(3.2, 3.2, 0)
    expect(tap.startSec).toBe(3.2)
    expect(tap.durationSec).toBeCloseTo(0.05, 10)
  })
})

describe('automationAt', () => {
  // A 200 × 40 px stroke: the line is drawn 6 px in from each end and 5 px
  // in from the top and bottom.
  it('reads position across the stroke and level up it', () => {
    expect(automationAt(100, 20, 200, 40)).toEqual([0.5, 0.5])
    expect(automationAt(6, 5, 200, 40)).toEqual([0, 1])
    expect(automationAt(194, 35, 200, 40)).toEqual([1, 0])
    const [t, value] = automationAt(53, 12.5, 200, 40)
    expect(t).toBeCloseTo(0.25, 10)
    expect(value).toBeCloseTo(0.75, 10)
  })

  it('clamps a point outside the drawn area', () => {
    expect(automationAt(-20, -20, 200, 40)).toEqual([0, 1])
    expect(automationAt(500, 500, 200, 40)).toEqual([1, 0])
    expect(automationAt(0, 40, 200, 40)).toEqual([0, 0])
  })

  it('stays finite on a stroke too small to draw a line in', () => {
    for (const value of automationAt(1, 1, 2, 8)) expect(Number.isFinite(value)).toBe(true)
    for (const value of automationAt(0, 0, 0, 0)) expect(Number.isFinite(value)).toBe(true)
  })

  // The kit rounds a node to whole pixels, and pulls the ones under the round
  // caps of a stroke in from the corners; clear of the caps a press on a node
  // reads back the value it was drawn from, to within that pixel.
  it('is the inverse of where the kit draws a node', () => {
    const points: AutomationPoint[] = [
      [0.25, 0.2],
      [0.5, 0.5],
      [0.8, 0.9],
    ]
    for (const [width, height] of [
      [200, 40],
      [480, 80],
      [90, 20],
    ]) {
      const drawn = automationPositions(points, width, height)
      points.forEach(([t, value], index) => {
        const [x, y] = drawn[index]
        const [readT, readValue] = automationAt(x, y, width, height)
        expect(Math.abs(readT - t) * width, `t of node ${index} at ${width} px`).toBeLessThan(1)
        expect(Math.abs(readValue - value) * height, `value of node ${index} at ${height} px`).toBeLessThan(1)
      })
    }
  })

  it('reads a point that draws back at the pixel that was pressed', () => {
    for (const [x, y] of [
      [53, 29],
      [100, 20],
      [156, 8],
      [31, 12],
      [170, 33],
    ]) {
      expect(automationPositions([automationAt(x, y, 200, 40)], 200, 40)).toEqual([[x, y]])
    }
  })
})

describe('automationNodeAt', () => {
  // Drawn on a 200 × 40 px stroke at (6, 11), (100, 20) and (194, 29).
  const automated = stroke({
    automation: [
      [0, 1],
      [0.5, 0.5],
      [1, 0],
    ],
  })

  it('finds the node under the press', () => {
    expect(automationPositions(automated.automation, 200, 40)).toEqual([
      [6, 11],
      [100, 20],
      [194, 29],
    ])
    expect(automationNodeAt(automated, 6, 11, 200, 40)).toBe(0)
    expect(automationNodeAt(automated, 102, 22, 200, 40)).toBe(1)
    expect(automationNodeAt(automated, 190, 32, 200, 40)).toBe(2)
  })

  it('grabs within the grab radius and no further', () => {
    expect(AUTOMATION_GRAB_PX).toBe(7)
    expect(automationNodeAt(automated, 107, 20, 200, 40)).toBe(1)
    expect(automationNodeAt(automated, 108, 20, 200, 40)).toBe(-1)
    expect(automationNodeAt(automated, 100, 28, 200, 40)).toBe(-1)
    // On the line between two nodes, away from both.
    expect(automationNodeAt(automated, 50, 15, 200, 40)).toBe(-1)
  })

  it('picks the nearer of two nodes within reach', () => {
    // Drawn at x = 100 and x = 104, both at y = 20.
    const close = stroke({
      automation: [
        [0.5, 0.5],
        [0.52, 0.5],
      ],
    })
    expect(automationNodeAt(close, 101, 20, 200, 40)).toBe(0)
    expect(automationNodeAt(close, 103, 20, 200, 40)).toBe(1)
    expect(automationNodeAt(close, 96, 20, 200, 40)).toBe(0)
    expect(automationNodeAt(close, 109, 20, 200, 40)).toBe(1)
  })

  it('finds nothing on a stroke without automation', () => {
    expect(automationNodeAt(stroke(), 100, 20, 200, 40)).toBe(-1)
  })
})

describe('strokesUnderErase', () => {
  // a: rows 0-1, 4..10 s. b: rows 2-3, 4..10 s. c: rows 0-1, 12..18 s.
  const a = stroke({ id: 'a' })
  const b = stroke({ id: 'b', row: 2 })
  const c = stroke({ id: 'c', startSec: 12 })
  const field = [a, b, c]
  const ids = (found: SampleRegion[]) => found.map((region) => region.id)

  it('takes the strokes on the dragged row that the span crosses', () => {
    expect(ids(strokesUnderErase(field, 0, 5, 7))).toEqual(['a'])
    expect(ids(strokesUnderErase(field, 1, 5, 7))).toEqual(['a'])
    expect(ids(strokesUnderErase(field, 2, 5, 7))).toEqual(['b'])
    expect(ids(strokesUnderErase(field, 3, 5, 7))).toEqual(['b'])
    expect(ids(strokesUnderErase(field, 0, 8, 14))).toEqual(['a', 'c'])
  })

  it('leaves rows without a stroke alone', () => {
    expect(strokesUnderErase(field, 4, 0, LOOP_LENGTH_SEC)).toEqual([])
  })

  it('takes the span in either direction', () => {
    expect(ids(strokesUnderErase(field, 0, 14, 8))).toEqual(['a', 'c'])
  })

  it('does not take a stroke the span only touches', () => {
    expect(strokesUnderErase(field, 0, 10, 12)).toEqual([])
    expect(strokesUnderErase(field, 0, 0, 4)).toEqual([])
    expect(ids(strokesUnderErase(field, 0, 9.99, 12.01))).toEqual(['a', 'c'])
  })

  it('does not take a stroke that lies only a hair into the span: beats in seconds leave float dust', () => {
    // At 100 bpm a beat is 0.6 s, and no two sums of beats need agree to the last digit.
    const beat = 0.6
    // Painted over beats 3 to 18, a stroke ends at 10.8 s; beat 18 is 10.799999999999999.
    const before = stroke({ id: 'before', startSec: 3 * beat, durationSec: 18 * beat - 3 * beat })
    expect(before.startSec + before.durationSec).toBeGreaterThan(18 * beat)
    expect(strokesUnderErase([before], 0, 18 * beat, 20 * beat)).toEqual([])
    // A copy laid right after a stroke over beats 7 to 21 starts at 12.599999999999998; beat 21 is 12.6.
    const after = stroke({ id: 'after', startSec: 7 * beat + (21 * beat - 7 * beat) })
    expect(after.startSec).toBeLessThan(21 * beat)
    expect(strokesUnderErase([after], 0, 19 * beat, 21 * beat)).toEqual([])
    // A hundredth of a second into either is paint to take.
    expect(ids(strokesUnderErase([before, after], 0, 18 * beat - 0.01, 21 * beat + 0.01))).toEqual(['before', 'after'])
  })

  it('takes a tall stroke from any of its rows', () => {
    const tall = stroke({ id: 'tall', row: 1, rows: 4 })
    for (const row of [1, 2, 3, 4]) expect(ids(strokesUnderErase([tall], row, 5, 6))).toEqual(['tall'])
    expect(strokesUnderErase([tall], 0, 5, 6)).toEqual([])
    expect(strokesUnderErase([tall], 5, 5, 6)).toEqual([])
  })

  it('returns the strokes themselves, muted ones included', () => {
    const muted = stroke({ id: 'm', muted: true })
    expect(strokesUnderErase([muted], 0, 5, 6)[0]).toBe(muted)
  })
})

describe('toolHint', () => {
  const tools: PaintTool[] = ['select', 'paint', 'erase', 'automate']
  const parts: StrokeHover[] = [
    'move',
    'trim-start',
    'trim-end',
    'fade-in',
    'fade-out',
    'gain',
    'point',
    'level',
  ]

  it('says what each tool does while the pointer is over no stroke', () => {
    for (const tool of tools) {
      expect(toolHint(tool), tool).toBe(TOOL_HINTS[tool])
      expect(toolHint(tool, null), tool).toBe(TOOL_HINTS[tool])
    }
    expect(TOOL_HINTS.select).toBe(
      'Drag a stroke to move it. Ends trim or loop, top corners fade, the line sets its level.',
    )
    expect(TOOL_HINTS.automate).toContain('Alt-click removes one')
  })

  it('says what a press would do to the part of a stroke under the select tool', () => {
    expect(toolHint('select', 'fade-in')).toBe('Drag to fade in. Double-click resets.')
    expect(toolHint('select', 'fade-out')).toBe('Drag to fade out. Double-click resets.')
    expect(toolHint('select', 'gain')).toBe('Drag to set level. Double-click resets.')
    expect(toolHint('select', 'trim-start')).toBe('Drag to trim the start.')
    expect(toolHint('select', 'trim-end')).toBe('Drag to trim. Pull out to loop.')
    expect(toolHint('select', 'move')).toBe('Drag to move, or with Ctrl to copy.')
    const lines = (['move', 'trim-start', 'trim-end', 'fade-in', 'fade-out'] as const).map((part) =>
      toolHint('select', part),
    )
    expect(new Set([...lines, TOOL_HINTS.select]).size).toBe(6)
  })

  it('tells a level point from the stroke around it under the automate tool', () => {
    expect(toolHint('automate', 'point')).toBe('Drag to set the level. Alt-click removes.')
    expect(toolHint('automate', 'level')).toBe('Click to add a level point.')
  })

  it('keeps the tool\u2019s own line over a part that tool does not use', () => {
    for (const part of parts) {
      expect(toolHint('paint', part), part).toBe(TOOL_HINTS.paint)
      expect(toolHint('erase', part), part).toBe(TOOL_HINTS.erase)
    }
    expect(toolHint('select', 'point')).toBe(TOOL_HINTS.select)
    expect(toolHint('select', 'level')).toBe(TOOL_HINTS.select)
    expect(toolHint('automate', 'fade-in')).toBe(TOOL_HINTS.automate)
  })

  it('asks for a brush when the paint tool has none', () => {
    expect(toolHint('paint', null, { hasBrush: false })).toContain('Pick a sound')
    expect(toolHint('paint', null, { hasBrush: true })).toBe(TOOL_HINTS.paint)
    // Only painting needs one.
    expect(toolHint('select', null, { hasBrush: false })).toBe(TOOL_HINTS.select)
  })

  it('keeps what it says about a part of a stroke short, for the room a selection leaves', () => {
    for (const tool of tools) {
      for (const part of parts) {
        const line = toolHint(tool, part)
        if (line !== TOOL_HINTS[tool]) expect(line.length, line).toBeLessThanOrEqual(42)
      }
    }
  })

  it('is written plainly: sentences, no dashes, short enough for one row', () => {
    const lines = [
      ...tools.map((tool) => toolHint(tool)),
      ...tools.flatMap((tool) => parts.map((part) => toolHint(tool, part))),
      toolHint('paint', null, { hasBrush: false }),
    ]
    for (const line of lines) {
      expect(line, line).toMatch(/^[A-Z].*\.$/)
      expect(line, line).not.toMatch(/[\u2013\u2014;]/)
      expect(line.length, line).toBeLessThanOrEqual(90)
    }
  })
})

describe('strokeCursor', () => {
  it('shows what a press would drag under the select tool', () => {
    expect(strokeCursor('select', null)).toBe('grab')
    expect(strokeCursor('select', 'move')).toBe('grab')
    expect(strokeCursor('select', 'trim-start')).toBe('ew-resize')
    expect(strokeCursor('select', 'trim-end')).toBe('ew-resize')
    expect(strokeCursor('select', 'fade-in')).toBe('nwse-resize')
    expect(strokeCursor('select', 'fade-out')).toBe('nesw-resize')
    expect(strokeCursor('select', 'gain')).toBe('ns-resize')
  })

  it('keeps the cursor of a drag in flight wherever the pointer has got to', () => {
    expect(strokeCursor('select', 'move', 'move')).toBe('grabbing')
    expect(strokeCursor('select', null, 'move')).toBe('grabbing')
    expect(strokeCursor('select', 'move', 'trim-end')).toBe('ew-resize')
    expect(strokeCursor('select', 'trim-start', 'fade-in')).toBe('nwse-resize')
    expect(strokeCursor('select', 'move', 'fade-out')).toBe('nesw-resize')
    // The grip lags the pointer on a low stroke: the cursor stays what the drag is.
    expect(strokeCursor('select', 'move', 'gain')).toBe('ns-resize')
  })

  it('leaves the other tools their own cursors', () => {
    expect(strokeCursor('paint', 'fade-in')).toBe('crosshair')
    expect(strokeCursor('erase', 'trim-end')).toBe('cell')
    expect(strokeCursor('automate', 'level')).toBe('crosshair')
    expect(strokeCursor('automate', null)).toBe('crosshair')
    expect(strokeCursor('automate', 'point')).toBe('pointer')
  })
})

describe('fadeReadout and fadeFieldValue', () => {
  it('reads a fade out in tenths of a second', () => {
    expect(fadeReadout(1.5)).toBe('1.5 s')
    expect(fadeReadout(0)).toBe('0.0 s')
    expect(fadeReadout(2.04)).toBe('2.0 s')
    expect(fadeReadout(0.26)).toBe('0.3 s')
    expect(fadeReadout(-1)).toBe('0.0 s')
  })

  it('fills the number field with hundredths at most and no trailing zeros', () => {
    expect(fadeFieldValue(0)).toBe('0')
    expect(fadeFieldValue(1.5)).toBe('1.5')
    expect(fadeFieldValue(2)).toBe('2')
    expect(fadeFieldValue(1.23456)).toBe('1.23')
    expect(fadeFieldValue(0.1 + 0.2)).toBe('0.3')
    expect(fadeFieldValue(-0.5)).toBe('0')
  })
})

describe('levelReadout and levelFieldValue', () => {
  it('reads a level out to a tenth of a dB with its sign', () => {
    expect(levelReadout(-6)).toBe('\u22126.0 dB')
    expect(levelReadout(-17.5)).toBe('\u221217.5 dB')
    expect(levelReadout(3)).toBe('+3.0 dB')
    expect(levelReadout(0)).toBe('0.0 dB')
    expect(levelReadout(-0.04)).toBe('0.0 dB')
  })

  it('shows a level in its field as a number a field can take', () => {
    expect(levelFieldValue(0)).toBe('0')
    expect(levelFieldValue(-6)).toBe('-6')
    expect(levelFieldValue(-6.5)).toBe('-6.5')
    expect(levelFieldValue(2.26)).toBe('2.3')
    expect(levelFieldValue(-0.04)).toBe('0')
  })
})

describe('dragAutomationPoint', () => {
  it('leaves the point where it was while the pointer has not moved', () => {
    // An end node is drawn pulled in from the rounded end, so a press on it
    // reads as another level than the point holds.
    const origin: AutomationPoint = [0, 1]
    const grab: AutomationPoint = [0.02, 0.62]
    expect(dragAutomationPoint(origin, grab, grab)).toEqual(origin)
  })

  it('moves the point as far as the pointer moved from where it took hold', () => {
    const moved = dragAutomationPoint([0.5, 0.5], [0.52, 0.45], [0.62, 0.25])
    expect(moved[0]).toBeCloseTo(0.6, 9)
    expect(moved[1]).toBeCloseTo(0.3, 9)
  })

  it('follows the pointer itself for a point added where it was pressed', () => {
    const pressed: AutomationPoint = [0.3, 0.7]
    expect(dragAutomationPoint(pressed, pressed, [0.4, 0.2])).toEqual([0.4, 0.2])
  })

  it('stays between 0 and 1 both ways', () => {
    expect(dragAutomationPoint([0.9, 0.9], [0.5, 0.5], [1, 1])).toEqual([1, 1])
    expect(dragAutomationPoint([0.1, 0.1], [0.5, 0.5], [0, 0])).toEqual([0, 0])
  })

  it('does not jump when an end node of a real stroke is pressed without moving', () => {
    const width = 240
    const height = 40
    const clip = stroke({ automation: [[0, 1], [1, 0]] })
    const [first, last] = automationPositions(clip.automation, width, height)
    for (const [index, node] of [first, last].entries()) {
      // The press finds the node where the kit drew it, pulled in from the end.
      expect(automationNodeAt(clip, node[0], node[1], width, height)).toBe(index)
      const pressed = automationAt(node[0], node[1], width, height)
      expect(pressed[1]).not.toBe(clip.automation[index][1])
      expect(dragAutomationPoint(clip.automation[index], pressed, pressed)).toEqual(
        clip.automation[index],
      )
    }
  })
})
