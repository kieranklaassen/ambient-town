import { describe, expect, it } from 'vitest'

import {
  EDGE_ZONE_PX,
  FADE_HANDLE_PX,
  FINGER_REACH_PX,
  LEVEL_DB_PER_PX,
  LEVEL_GRAB_PX,
  LEVEL_GRIP_HALF_PX,
  LEVEL_NAME_GAP_PX,
  LEVEL_PAD_PX,
  applyClipDrag,
  carriesCopy,
  clipDragSnapSec,
  clipHandles,
  clipShape,
  fingerHand,
  gripRoomPx,
  heldStroke,
  levelLineY,
  resolveClipDragTarget,
  secondsPerPixel,
  type ClipDragTarget,
  type ClipShape,
} from './use-clip-drag'
import { trimClipEnd, trimClipStart } from './timeline-clips'
import {
  LOOP_LENGTH_SEC,
  MAX_STROKE_ROWS,
  ROW_PX,
  SNAP_SEC,
  STROKE_GAIN_MAX_DB,
  STROKE_GAIN_MIN_DB,
  createSampleRegion,
  type SampleRegion,
} from './timeline-model'

function hit(overrides: Partial<Parameters<typeof resolveClipDragTarget>[0]> = {}) {
  return {
    offsetXPx: 100,
    offsetYPx: 30,
    widthPx: 200,
    fadeInPx: 0,
    fadeOutPx: 0,
    trimmable: true,
    ...overrides,
  }
}

describe('resolveClipDragTarget', () => {
  it('resolves the edges to trims', () => {
    expect(resolveClipDragTarget(hit({ offsetXPx: 3 }))).toBe('trim-start')
    expect(resolveClipDragTarget(hit({ offsetXPx: 197 }))).toBe('trim-end')
  })

  it('resolves the interior to a move', () => {
    expect(resolveClipDragTarget(hit())).toBe('move')
  })

  it('lets a top-corner fade handle win over the trim strip', () => {
    expect(resolveClipDragTarget(hit({ offsetXPx: 3, offsetYPx: 4 }))).toBe('fade-in')
    expect(resolveClipDragTarget(hit({ offsetXPx: 197, offsetYPx: 4 }))).toBe('fade-out')
  })

  it('follows a fade handle that has been dragged inward', () => {
    expect(resolveClipDragTarget(hit({ offsetXPx: 60, offsetYPx: 4, fadeInPx: 60 }))).toBe('fade-in')
    expect(resolveClipDragTarget(hit({ offsetXPx: 60, offsetYPx: 30, fadeInPx: 60 }))).toBe('move')
  })

  it('puts a short fade handle where the rounded end meets the top edge', () => {
    // Nothing can be pressed in the corner outside a 40 px cap, so a fade at
    // zero is picked up at the cap instead.
    expect(resolveClipDragTarget(hit({ offsetXPx: 40, offsetYPx: 4, capPx: 40 }))).toBe('fade-in')
    expect(resolveClipDragTarget(hit({ offsetXPx: 160, offsetYPx: 4, capPx: 40 }))).toBe('fade-out')
    expect(resolveClipDragTarget(hit({ offsetXPx: 100, offsetYPx: 4, capPx: 40 }))).toBe('move')
    // A fade longer than the cap is grabbed at its own end.
    expect(
      resolveClipDragTarget(hit({ offsetXPx: 70, offsetYPx: 4, fadeInPx: 70, capPx: 40 })),
    ).toBe('fade-in')
  })

  it('takes the nearer of two fade handles that stand within reach of one press', () => {
    // Two fades that all but meet: the knobs are drawn 8 px apart, side by side.
    const close = { fadeInPx: 96, fadeOutPx: 96 }
    expect(clipHandles({ widthPx: 200, ...close })).toMatchObject({ fadeInX: 96, fadeOutX: 104 })
    expect(resolveClipDragTarget(hit({ offsetXPx: 96, offsetYPx: 4, ...close }))).toBe('fade-in')
    expect(resolveClipDragTarget(hit({ offsetXPx: 104, offsetYPx: 4, ...close }))).toBe('fade-out')
    expect(resolveClipDragTarget(hit({ offsetXPx: 99, offsetYPx: 4, ...close }))).toBe('fade-in')
    expect(resolveClipDragTarget(hit({ offsetXPx: 101, offsetYPx: 4, ...close }))).toBe('fade-out')
    expect(resolveClipDragTarget(hit({ offsetXPx: 112, offsetYPx: 4, ...close }))).toBe('fade-out')
    expect(resolveClipDragTarget(hit({ offsetXPx: 88, offsetYPx: 4, ...close }))).toBe('fade-in')
  })

  it('takes either fade on a stroke shorter than its two rounded ends, by the side of the one spot the press is on', () => {
    // Both handles stand in the middle (`clipHandles`): left of it is the fade in, right of it the fade out.
    const short = { widthPx: 30, capPx: 20 }
    expect(clipHandles({ fadeInPx: 0, fadeOutPx: 0, ...short })).toMatchObject({ fadeInX: 15, fadeOutX: 15 })
    expect(resolveClipDragTarget(hit({ offsetXPx: 12, offsetYPx: 4, ...short }))).toBe('fade-in')
    expect(resolveClipDragTarget(hit({ offsetXPx: 15, offsetYPx: 4, ...short }))).toBe('fade-in')
    expect(resolveClipDragTarget(hit({ offsetXPx: 18, offsetYPx: 4, ...short }))).toBe('fade-out')
  })

  it('keeps an interior grab on a clip narrower than the hit zones', () => {
    expect(resolveClipDragTarget(hit({ offsetXPx: 7.5, widthPx: 15 }))).toBe('move')
  })

  it('only moves a clip whose source length is still unknown', () => {
    expect(resolveClipDragTarget(hit({ offsetXPx: 3, trimmable: false }))).toBe('move')
    expect(resolveClipDragTarget(hit({ offsetXPx: 3, offsetYPx: 4, trimmable: false }))).toBe('move')
  })
})

describe('a finger on a stroke', () => {
  const finger = fingerHand(true)

  it('only moves a stroke that is not selected, wherever it lands on it', () => {
    const unselected = fingerHand(false)
    expect(resolveClipDragTarget(hit({ offsetXPx: 3, ...unselected }))).toBe('move')
    expect(resolveClipDragTarget(hit({ offsetXPx: 197, ...unselected }))).toBe('move')
    expect(resolveClipDragTarget(hit({ offsetXPx: 3, offsetYPx: 4, ...unselected }))).toBe('move')
    expect(
      resolveClipDragTarget(hit({ offsetXPx: 100, offsetYPx: 15, heightPx: 40, gainDb: 0, ...unselected })),
    ).toBe('move')
  })

  it('reaches further than a mouse for the ends of the selected stroke', () => {
    expect(finger).toEqual({ reachPx: FINGER_REACH_PX })
    const inside = EDGE_ZONE_PX + FINGER_REACH_PX - 1
    expect(resolveClipDragTarget(hit({ offsetXPx: inside }))).toBe('move')
    expect(resolveClipDragTarget(hit({ offsetXPx: inside, ...finger }))).toBe('trim-start')
    expect(resolveClipDragTarget(hit({ offsetXPx: 200 - inside, ...finger }))).toBe('trim-end')
    expect(resolveClipDragTarget(hit({ offsetXPx: 100, ...finger }))).toBe('move')
  })

  it('reaches further for the fades and the level grip', () => {
    const below = FADE_HANDLE_PX + FINGER_REACH_PX - 1
    expect(resolveClipDragTarget(hit({ offsetXPx: 60, offsetYPx: below, fadeInPx: 60 }))).toBe('move')
    expect(resolveClipDragTarget(hit({ offsetXPx: 60, offsetYPx: below, fadeInPx: 60, ...finger }))).toBe('fade-in')
    // The level line of a stroke 60 px tall, at 0 dB: the grip is in its middle.
    const tall = { heightPx: 60, gainDb: 0 }
    const { level } = clipHandles({ widthPx: 200, fadeInPx: 0, fadeOutPx: 0, ...tall })
    const off = { offsetXPx: (level?.x ?? 0) + 12, offsetYPx: (level?.y ?? 0) + 10 }
    expect(resolveClipDragTarget(hit({ ...off, ...tall }))).toBe('move')
    expect(resolveClipDragTarget(hit({ ...off, ...tall, ...finger }))).toBe('gain')
  })

  it('takes the nearest of two handles it reaches', () => {
    // A stroke two rows tall: the level line runs just under the band of the fades.
    const low = { heightPx: 40, gainDb: 0, fadeInPx: 80 }
    const { level, fadeInX } = clipHandles({ widthPx: 200, fadeOutPx: 0, ...low })
    expect(level?.grip).toBe(true)
    // Between the fade knob on the top edge and the grip: right under the knob it is the fade,
    expect(resolveClipDragTarget(hit({ offsetXPx: fadeInX + 2, offsetYPx: 3, ...low, ...finger }))).toBe('fade-in')
    // and down on the line beside the grip it is the level.
    expect(
      resolveClipDragTarget(hit({ offsetXPx: (level?.x ?? 0) - 4, offsetYPx: level?.y ?? 0, ...low, ...finger })),
    ).toBe('gain')
  })

  it('takes either fade of a short stroke whose handles stand on one spot, as a mouse does', () => {
    const short = { widthPx: 30, capPx: 20 }
    expect(resolveClipDragTarget(hit({ offsetXPx: 12, offsetYPx: 4, ...short, ...finger }))).toBe('fade-in')
    expect(resolveClipDragTarget(hit({ offsetXPx: 18, offsetYPx: 4, ...short, ...finger }))).toBe('fade-out')
  })

  it('leaves a third of a short stroke to move it by', () => {
    expect(resolveClipDragTarget(hit({ offsetXPx: 15, widthPx: 30, ...finger }))).toBe('move')
    expect(resolveClipDragTarget(hit({ offsetXPx: 9, widthPx: 30, ...finger }))).toBe('trim-start')
  })
})

describe('clipHandles', () => {
  const shape = (overrides: Partial<Parameters<typeof clipHandles>[0]> = {}) => ({
    widthPx: 200,
    fadeInPx: 0,
    fadeOutPx: 0,
    capPx: 20,
    ...overrides,
  })

  it('puts a fade at zero where the rounded end meets the top edge', () => {
    expect(clipHandles(shape())).toEqual({
      fadeInX: 20,
      fadeOutX: 180,
      edgePx: EDGE_ZONE_PX,
      // A stroke of no known height has no level line.
      level: null,
    })
    // A square-ended stroke has its handles in the corners.
    expect(clipHandles(shape({ capPx: 0 }))).toMatchObject({ fadeInX: 0, fadeOutX: 200 })
    expect(clipHandles({ widthPx: 200, fadeInPx: 0, fadeOutPx: 0 })).toMatchObject({
      fadeInX: 0,
      fadeOutX: 200,
    })
  })

  it('follows a fade longer than the rounded end to where it stops', () => {
    expect(clipHandles(shape({ fadeInPx: 70 })).fadeInX).toBe(70)
    expect(clipHandles(shape({ fadeOutPx: 70 })).fadeOutX).toBe(130)
    // Shorter than the end: still at the end.
    expect(clipHandles(shape({ fadeInPx: 12, fadeOutPx: 5 }))).toMatchObject({
      fadeInX: 20,
      fadeOutX: 180,
    })
  })

  it('brings both handles to the middle of a stroke shorter than its two ends', () => {
    expect(clipHandles(shape({ widthPx: 30 }))).toMatchObject({ fadeInX: 15, fadeOutX: 15 })
  })

  it('shrinks the trim strips on a narrow stroke so a third of it still moves it', () => {
    expect(clipHandles(shape({ widthPx: 15 })).edgePx).toBe(5)
    expect(clipHandles(shape({ widthPx: 3 * EDGE_ZONE_PX })).edgePx).toBe(EDGE_ZONE_PX)
  })

  it('is where a press is tested: on a handle it takes hold of that fade', () => {
    for (const fades of [{}, { fadeInPx: 64 }, { fadeOutPx: 90 }, { fadeInPx: 50, fadeOutPx: 50 }]) {
      const drawn = shape(fades)
      const { fadeInX, fadeOutX, edgePx } = clipHandles(drawn)
      const press = (offsetXPx: number, offsetYPx: number) =>
        resolveClipDragTarget({ ...drawn, trimmable: true, offsetXPx, offsetYPx })
      expect(press(fadeInX, 3.5)).toBe('fade-in')
      expect(press(fadeOutX, 3.5)).toBe('fade-out')
      // Just below the band the same x is the body or a trim, never a fade.
      expect(press(fadeInX, FADE_HANDLE_PX + 1)).not.toBe('fade-in')
      // The trim strips at mid height, as wide as the geometry says.
      expect(press(edgePx, 20)).toBe('trim-start')
      expect(press(edgePx + 1, 20)).toBe('move')
      expect(press(drawn.widthPx - edgePx, 20)).toBe('trim-end')
      expect(press(drawn.widthPx - edgePx - 1, 20)).toBe('move')
    }
  })
})

describe('clipShape', () => {
  const clip: SampleRegion = {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4 }),
    durationSec: 8,
    sourceDurationSec: 8,
    fadeInSec: 1,
    fadeOutSec: 0,
  }

  it('measures the fades it is given in px and the rounded end as half the height', () => {
    // 25 px a second: the stroke is 200 px long.
    expect(clipShape(clip, { fadeInSec: 1, fadeOutSec: 2 }, 200, 40, 0.04)).toEqual({
      widthPx: 200,
      fadeInPx: 25,
      fadeOutPx: 50,
      trimmable: true,
      capPx: 20,
      heightPx: 40,
      gainDb: 0,
    })
  })

  it('carries the stroke\u2019s height and its own level, which is where its level line is', () => {
    const quiet = { ...clip, gainDb: -12 }
    expect(clipShape(quiet, quiet, 200, 80, 0.04)).toMatchObject({ heightPx: 80, gainDb: -12 })
  })

  it('carries where the stroke\u2019s name is when it is told, and nothing about it otherwise', () => {
    expect(clipShape(clip, clip, 200, 40, 0.04, { endPx: 120, topPx: 12, bottomPx: 28 })).toMatchObject({ nameEndPx: 120, nameTopPx: 12, nameBottomPx: 28 })
    expect(clipShape(clip, clip, 200, 40, 0.04)).not.toHaveProperty('nameEndPx')
  })

  it('takes the drawn fades, not the stroke\u2019s own, so a crossfade moves the handle', () => {
    expect(clipShape(clip, { fadeInSec: 3, fadeOutSec: 0 }, 200, 40, 0.04).fadeInPx).toBe(75)
  })

  it('marks a stroke that has not decoded as one that only moves', () => {
    const waiting = { ...clip, sourceDurationSec: null }
    expect(clipShape(waiting, waiting, 200, 40, 0.04).trimmable).toBe(false)
  })

  it('has no fades to draw on a field with no width', () => {
    expect(clipShape(clip, clip, 8, 40, 0)).toMatchObject({ fadeInPx: 0, fadeOutPx: 0 })
  })
})

describe('levelLineY', () => {
  const heights = Array.from({ length: MAX_STROKE_ROWS }, (_, index) => (index + 1) * ROW_PX)

  it('goes down as the level does, from near the top to just above the bottom edge', () => {
    for (const height of heights) {
      let last = -Infinity
      for (let db = STROKE_GAIN_MAX_DB; db >= STROKE_GAIN_MIN_DB; db -= 0.5) {
        const y = levelLineY(height, db)
        expect(y, `${height} px at ${db} dB`).toBeGreaterThan(last)
        last = y
      }
      expect(levelLineY(height, STROKE_GAIN_MAX_DB)).toBeGreaterThanOrEqual(LEVEL_PAD_PX)
      expect(levelLineY(height, STROKE_GAIN_MIN_DB)).toBe(height - LEVEL_PAD_PX)
    }
  })

  it('puts 0 dB under the fade band on every stroke taller than a row', () => {
    // One row has nothing under the band: its line starts near the top.
    expect(levelLineY(ROW_PX, 0)).toBe(6)
    expect(levelLineY(2 * ROW_PX, 0)).toBe(15)
    // A tall stroke has its name along the top: the line starts under it.
    expect(levelLineY(3 * ROW_PX, 0)).toBe(22)
    expect(levelLineY(4 * ROW_PX, 0)).toBe(22)
    for (const height of heights.slice(1)) {
      expect(levelLineY(height, 0) - LEVEL_GRAB_PX).toBeGreaterThan(FADE_HANDLE_PX)
    }
  })

  it('stays on the stroke for a level outside the range', () => {
    expect(levelLineY(40, 60)).toBe(LEVEL_PAD_PX)
    expect(levelLineY(40, -90)).toBe(40 - LEVEL_PAD_PX)
  })
})

describe('the level grip', () => {
  /** A stroke `rows` tall as the field draws it: rounded ends of half its height. */
  const drawn = (rows: number, widthPx: number, overrides: Partial<ClipShape> = {}): ClipShape => ({
    widthPx,
    fadeInPx: 0,
    fadeOutPx: 0,
    trimmable: true,
    capPx: (rows * ROW_PX) / 2,
    heightPx: rows * ROW_PX,
    gainDb: 0,
    ...overrides,
  })
  const press = (shape: ClipShape, offsetXPx: number, offsetYPx: number) =>
    resolveClipDragTarget({ ...shape, offsetXPx, offsetYPx })
  /** Every part of a stroke some px of it answers to. */
  const parts = (shape: ClipShape): Set<ClipDragTarget> => {
    const found = new Set<ClipDragTarget>()
    for (let x = 0; x <= shape.widthPx; x += 1) {
      for (let y = 0; y <= (shape.heightPx ?? 0); y += 1) found.add(press(shape, x, y))
    }
    return found
  }

  it('sits on the level line, in the middle of a stroke that shows no name', () => {
    expect(clipHandles(drawn(2, 200)).level).toEqual({ x: 100, y: 15, grip: true })
    expect(clipHandles(drawn(2, 200, { gainDb: -36 })).level).toEqual({ x: 100, y: 36, grip: true })
    expect(clipHandles(drawn(4, 300, { gainDb: -18 })).level).toEqual({ x: 150, y: 49, grip: true })
  })

  it('stands beside the stroke\u2019s name and never over it', () => {
    const beside = (nameEndPx: number) => nameEndPx + LEVEL_NAME_GAP_PX + LEVEL_GRIP_HALF_PX
    // A name that ends short of the middle, and one that runs past it.
    expect(clipHandles(drawn(2, 300, { nameEndPx: 90 })).level).toEqual({ x: beside(90), y: 15, grip: true })
    expect(clipHandles(drawn(2, 300, { nameEndPx: 220 })).level?.x).toBe(beside(220))
    const named = drawn(2, 300, { nameEndPx: 220 })
    expect(press(named, beside(220), 15)).toBe('gain')
    expect(press(named, 150, 15)).toBe('move')
    // As far as the trim strip: a name that ends later leaves it no place, and it is not there.
    expect(clipHandles(drawn(2, 300, { nameEndPx: 272 })).level).toMatchObject({ x: beside(272), grip: true })
    expect(clipHandles(drawn(2, 300, { nameEndPx: 273 })).level?.grip).toBe(false)
    expect(clipHandles(drawn(2, 100, { nameEndPx: 96 })).level?.grip).toBe(false)
    // A rounded end that is further in than the strip at the height of the line is kept clear of as well.
    expect(clipHandles(drawn(4, 300, { nameEndPx: 260, gainDb: STROKE_GAIN_MIN_DB })).level?.grip).toBe(false)
  })

  it('stands in the middle over or under a name whose rows it does not touch', () => {
    const named = { nameEndPx: 280, nameTopPx: 1, nameBottomPx: 17 }
    expect(clipHandles(drawn(4, 300, { ...named, gainDb: 0 })).level).toMatchObject({ x: 150, grip: true })
    expect(clipHandles(drawn(4, 300, { ...named, nameBottomPx: 24 })).level?.grip).toBe(false)
    expect(clipHandles(drawn(2, 300, { nameEndPx: 280, nameTopPx: 12, nameBottomPx: 28, gainDb: STROKE_GAIN_MIN_DB })).level).toMatchObject({ x: 150, grip: true })
  })

  it('goes past a fade handle that stands beside the name', () => {
    // One row: the line is in the fade band, and a fade out ends right where the name does.
    const faded = drawn(1, 300, { nameEndPx: 190, fadeOutPx: 100 })
    const { level } = clipHandles(faded)
    expect(level?.grip).toBe(true)
    expect(level!.x - LEVEL_GRIP_HALF_PX).toBeGreaterThan(200)
    expect(press(faded, 200, 4)).toBe('fade-out')
    expect(press(faded, level!.x, 6)).toBe('gain')
  })

  it('is left its place by the name of a picked stroke, or the whole stroke where the two do not fit', () => {
    let both = 0
    for (let rows = 1; rows <= MAX_STROKE_ROWS; rows += 1) {
      for (let widthPx = 60; widthPx <= 400; widthPx += 7) {
        for (const over of [{}, { gainDb: 6 }, { gainDb: -12 }, { fadeOutPx: widthPx / 4 }, { fadeInPx: widthPx / 4 }]) {
          const shape = drawn(rows, widthPx, over)
          const room = gripRoomPx(shape)
          const where = `${rows} rows, ${widthPx} px, ${JSON.stringify(over)}`
          // With no name in its way a grip that has a place has it.
          if (room === null) {
            expect(clipHandles(shape).level?.grip, where).toBe(true)
            continue
          }
          if (room === 0) continue
          both += 1
          // The longest name there can be: it ends where the room begins.
          expect(clipHandles({ ...shape, nameEndPx: widthPx - Math.ceil(room) }).level?.grip, where).toBe(true)
          // And a shorter one has the grip closer.
          expect(widthPx - room, where).toBeGreaterThanOrEqual(44)
        }
      }
    }
    expect(both).toBeGreaterThan(200)
  })

  it('is taken by a press on it, and a press beside, above or under it moves the stroke', () => {
    for (let rows = 1; rows <= MAX_STROKE_ROWS; rows += 1) {
      for (const gainDb of [STROKE_GAIN_MAX_DB, 0, -6, -18, STROKE_GAIN_MIN_DB]) {
        const shape = drawn(rows, 200, { gainDb })
        const { level } = clipHandles(shape)
        if (!level) throw new Error('a stroke with a height has a level line')
        const where = `${rows} rows at ${gainDb} dB`
        expect(level.grip, where).toBe(true)
        expect(press(shape, level.x, level.y), where).toBe('gain')
        // Out to its corners, less a hair for the line standing between two px.
        const reach = LEVEL_GRAB_PX - 0.01
        expect(press(shape, level.x - LEVEL_GRIP_HALF_PX, level.y + reach), where).toBe('gain')
        expect(press(shape, level.x + LEVEL_GRIP_HALF_PX, level.y - reach), where).toBe('gain')
        // The line itself is not a handle: only its grip is.
        expect(press(shape, level.x - LEVEL_GRIP_HALF_PX - 1, level.y), where).toBe('move')
        expect(press(shape, level.x + LEVEL_GRIP_HALF_PX + 1, level.y), where).toBe('move')
        expect(press(shape, level.x, level.y - LEVEL_GRAB_PX - 1), where).toBe('move')
        // Everything else is still there to press.
        expect(parts(shape), where).toEqual(
          new Set(['move', 'trim-start', 'trim-end', 'fade-in', 'fade-out', 'gain']),
        )
      }
    }
  })

  it('never takes a press a fade handle or a trim strip would take', () => {
    const fades = [
      {},
      { fadeInPx: 40 },
      { fadeOutPx: 60 },
      // Fades that meet in the middle of the stroke.
      { fadeInPx: 0.5, fadeOutPx: 0.5 },
    ]
    for (let rows = 1; rows <= MAX_STROKE_ROWS; rows += 1) {
      for (const widthPx of [8, 15, 24, 34, 40, 54, 56, 76, 120, 200]) {
        for (const fade of fades) {
          for (const gainDb of [STROKE_GAIN_MAX_DB, 0, -6, STROKE_GAIN_MIN_DB]) {
            const shape = drawn(rows, widthPx, {
              gainDb,
              // A stroke long enough to show its name has one, ending past its middle.
              ...(widthPx >= 76 ? { nameEndPx: widthPx * 0.6 } : {}),
              fadeInPx: (fade.fadeInPx ?? 0) <= 1 ? (fade.fadeInPx ?? 0) * widthPx : fade.fadeInPx,
              fadeOutPx: (fade.fadeOutPx ?? 0) <= 1 ? (fade.fadeOutPx ?? 0) * widthPx : fade.fadeOutPx,
            })
            // The same stroke as it was before strokes had a level line.
            const { heightPx: _height, gainDb: _gain, nameEndPx: _name, ...without } = shape
            const taken: string[] = []
            for (let x = 0; x <= widthPx; x += 1) {
              for (let y = 0; y <= rows * ROW_PX; y += 1) {
                const was = resolveClipDragTarget({ ...without, offsetXPx: x, offsetYPx: y })
                if (was !== 'move' && press(shape, x, y) !== was) taken.push(`${was} at ${x},${y}`)
              }
            }
            expect(taken, `${rows} rows, ${widthPx} px, ${gainDb} dB`).toEqual([])
            // And the stroke can still be moved by its body.
            expect(parts(shape).has('move'), `${rows} rows, ${widthPx} px`).toBe(true)
          }
        }
      }
    }
  })

  it('is not there on a stroke too short to hold it between its trim strips', () => {
    // Two rows: the grip is under the fade band, so only the trim strips are in its way.
    expect(clipHandles(drawn(2, 36)).level?.grip).toBe(true)
    expect(parts(drawn(2, 36)).has('gain')).toBe(true)
    expect(clipHandles(drawn(2, 34)).level?.grip).toBe(false)
    expect(parts(drawn(2, 34)).has('gain')).toBe(false)
    // The line is still drawn at the stroke's level.
    expect(clipHandles(drawn(2, 34, { gainDb: -36 })).level).toMatchObject({ y: 36, grip: false })
  })

  it('gives way to the fade handles where its line is in their band', () => {
    // One row: the line at 0 dB is in the band, and the handles stand at the rounded ends.
    expect(clipHandles(drawn(1, 56)).level?.grip).toBe(true)
    expect(clipHandles(drawn(1, 54)).level?.grip).toBe(false)
    // A fade that ends in the middle has its handle where the grip would be.
    expect(clipHandles(drawn(1, 200, { fadeInPx: 100 })).level?.grip).toBe(false)
    expect(clipHandles(drawn(1, 200, { fadeOutPx: 90 })).level?.grip).toBe(false)
    expect(clipHandles(drawn(1, 200, { fadeInPx: 60 })).level?.grip).toBe(true)
    expect(press(drawn(1, 200, { fadeInPx: 100 }), 100, 6)).toBe('fade-in')
    // Two rows and up, the same fade leaves the grip alone: it is under the band.
    expect(clipHandles(drawn(2, 200, { fadeInPx: 100 })).level?.grip).toBe(true)
    expect(press(drawn(2, 200, { fadeInPx: 100 }), 100, 15)).toBe('gain')
    expect(press(drawn(2, 200, { fadeInPx: 100 }), 100, 4)).toBe('fade-in')
    // Turned up into the band, it gives way there too.
    const boosted = drawn(4, 200, { fadeInPx: 100, gainDb: STROKE_GAIN_MAX_DB })
    expect(clipHandles(boosted).level?.grip).toBe(false)
    expect(clipHandles({ ...boosted, gainDb: 0 }).level?.grip).toBe(true)
  })

  it('is not there on a stroke that can only be moved', () => {
    const waiting = drawn(2, 200, { trimmable: false })
    expect(press(waiting, 100, 15)).toBe('move')
  })
})

describe('secondsPerPixel', () => {
  it('maps the surface width onto the loop length', () => {
    expect(secondsPerPixel(800, 32)).toBeCloseTo(0.04, 5)
    expect(secondsPerPixel(0, 32)).toBe(0)
  })
})

describe('applyClipDrag', () => {
  const clip: SampleRegion = {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4 }),
    durationSec: 6,
    sourceDurationSec: 6,
  }

  it('routes each target to its edit', () => {
    expect(applyClipDrag(clip, 'move', 2, LOOP_LENGTH_SEC).startSec).toBeCloseTo(6, 5)
    expect(applyClipDrag(clip, 'trim-start', 2, LOOP_LENGTH_SEC).offsetSec).toBeCloseTo(2, 5)
    expect(applyClipDrag(clip, 'trim-end', -2, LOOP_LENGTH_SEC).durationSec).toBeCloseTo(4, 5)
    expect(applyClipDrag(clip, 'fade-in', 1.5, LOOP_LENGTH_SEC).fadeInSec).toBeCloseTo(1.5, 5)
    expect(applyClipDrag(clip, 'fade-out', -1.5, LOOP_LENGTH_SEC).fadeOutSec).toBeCloseTo(1.5, 5)
  })

  it('re-applies from the origin so a clamped edge does not drift', () => {
    const pinned = applyClipDrag(clip, 'move', -100, LOOP_LENGTH_SEC)
    expect(pinned.startSec).toBe(0)
    expect(applyClipDrag(clip, 'move', 1, LOOP_LENGTH_SEC).startSec).toBeCloseTo(5, 5)
  })

  it('moves freely and stays on its rows when no options are given', () => {
    const moved = applyClipDrag(clip, 'move', 1.3, LOOP_LENGTH_SEC)
    expect(moved.startSec).toBeCloseTo(5.3, 5)
    expect(moved.row).toBe(clip.row)
  })

  describe('snapping', () => {
    const snap = { snapStepSec: 0.5 }

    it('lands a move on the half-second grid', () => {
      expect(applyClipDrag(clip, 'move', 1.3, LOOP_LENGTH_SEC, snap).startSec).toBe(5.5)
      expect(applyClipDrag(clip, 'move', 1.2, LOOP_LENGTH_SEC, snap).startSec).toBe(5)
      expect(applyClipDrag(clip, 'move', -0.8, LOOP_LENGTH_SEC, snap).startSec).toBe(3)
      // Less than half a step is not a move at all.
      expect(applyClipDrag(clip, 'move', 0.2, LOOP_LENGTH_SEC, snap)).toBe(clip)
    })

    it('pulls a stroke that stood off the grid onto it', () => {
      const off = { ...clip, startSec: 4.2 }
      expect(applyClipDrag(off, 'move', 0.1, LOOP_LENGTH_SEC, snap).startSec).toBe(4.5)
      expect(applyClipDrag(off, 'move', 0, LOOP_LENGTH_SEC, snap).startSec).toBe(4)
    })

    it('moves freely with a step of 0', () => {
      const free = applyClipDrag(clip, 'move', 1.3, LOOP_LENGTH_SEC, { snapStepSec: 0 })
      expect(free.startSec).toBeCloseTo(5.3, 5)
      const trimmed = applyClipDrag(clip, 'trim-end', -1.8, LOOP_LENGTH_SEC, { snapStepSec: 0 })
      expect(trimmed.durationSec).toBeCloseTo(4.2, 5)
    })

    it('lands the edge a trim carries on the grid', () => {
      const start = applyClipDrag(clip, 'trim-start', 1.2, LOOP_LENGTH_SEC, snap)
      expect(start.startSec).toBe(5)
      expect(start.offsetSec).toBe(1)
      expect(start.durationSec).toBe(5)
      // The end edge stood at 10 s: 8.2 s snaps to 8, 10.7 s to 10.5 (and repeats the source).
      expect(applyClipDrag(clip, 'trim-end', -1.8, LOOP_LENGTH_SEC, snap).durationSec).toBe(4)
      expect(applyClipDrag(clip, 'trim-end', 0.7, LOOP_LENGTH_SEC, snap).durationSec).toBe(6.5)
    })

    it('leaves fades free', () => {
      expect(applyClipDrag(clip, 'fade-in', 1.3, LOOP_LENGTH_SEC, snap).fadeInSec).toBeCloseTo(1.3, 5)
      expect(applyClipDrag(clip, 'fade-out', -0.7, LOOP_LENGTH_SEC, snap).fadeOutSec).toBeCloseTo(0.7, 5)
    })

    it('still clamps a snapped move to the loop', () => {
      const pinned = applyClipDrag(clip, 'move', 100, LOOP_LENGTH_SEC, snap)
      expect(pinned.startSec).toBe(LOOP_LENGTH_SEC - 6)
    })
  })

  describe('rows', () => {
    it('carries a move to other rows along with its seconds', () => {
      const moved = applyClipDrag(clip, 'move', 2, LOOP_LENGTH_SEC, { deltaRows: 3, fieldRows: 8 })
      expect(moved.row).toBe(3)
      expect(moved.startSec).toBeCloseTo(6, 5)
      expect(moved.rows).toBe(clip.rows)
    })

    it('clamps the rows to the field', () => {
      const options = (deltaRows: number) => ({ deltaRows, fieldRows: 8 })
      // Two rows tall in an eight-row field: row 6 is the lowest it fits.
      expect(applyClipDrag(clip, 'move', 0, LOOP_LENGTH_SEC, options(10)).row).toBe(6)
      expect(applyClipDrag(clip, 'move', 0, LOOP_LENGTH_SEC, options(-4)).row).toBe(0)
      const tall = { ...clip, row: 2, rows: 4 }
      expect(applyClipDrag(tall, 'move', 0, LOOP_LENGTH_SEC, options(10)).row).toBe(4)
      expect(applyClipDrag(tall, 'move', 0, LOOP_LENGTH_SEC, options(-10)).row).toBe(0)
    })

    it('re-applies the rows from the origin too', () => {
      const origin = { ...clip, row: 2 }
      const options = (deltaRows: number) => ({ deltaRows, fieldRows: 8 })
      expect(applyClipDrag(origin, 'move', 0, LOOP_LENGTH_SEC, options(-100)).row).toBe(0)
      expect(applyClipDrag(origin, 'move', 0, LOOP_LENGTH_SEC, options(1)).row).toBe(3)
    })

    it('never moves the level', () => {
      const quiet = { ...clip, gainDb: -6 }
      const moved = applyClipDrag(quiet, 'move', 2, LOOP_LENGTH_SEC, {
        deltaRows: 3,
        deltaYPx: 60,
        fieldRows: 8,
      })
      expect(moved.gainDb).toBe(-6)
    })

    it('only a move follows the rows', () => {
      const options = { deltaRows: 3, fieldRows: 8 }
      for (const target of ['trim-start', 'trim-end', 'fade-in', 'fade-out', 'gain'] as const) {
        expect(applyClipDrag(clip, target, 1, LOOP_LENGTH_SEC, options).row, target).toBe(clip.row)
      }
    })
  })

  describe('the level grip', () => {
    const drag = (origin: SampleRegion, deltaYPx: number, deltaSec = 0) =>
      applyClipDrag(origin, 'gain', deltaSec, LOOP_LENGTH_SEC, { deltaYPx, snapStepSec: 0.5 })

    it('turns the stroke down as it is dragged down, half a dB a px', () => {
      expect(LEVEL_DB_PER_PX).toBe(0.5)
      expect(drag(clip, 12).gainDb).toBe(-6)
      expect(drag(clip, 1).gainDb).toBe(-0.5)
      expect(drag(clip, 36).gainDb).toBe(-18)
      expect(drag({ ...clip, gainDb: -6 }, -12).gainDb).toBe(0)
      expect(drag(clip, -4).gainDb).toBe(2)
    })

    it('stops at the ends of the range', () => {
      expect(drag(clip, 500).gainDb).toBe(STROKE_GAIN_MIN_DB)
      expect(drag(clip, -500).gainDb).toBe(STROKE_GAIN_MAX_DB)
    })

    it('re-applies from the origin, so a drag past the end comes straight back', () => {
      const origin = { ...clip, gainDb: -30 }
      expect(drag(origin, 400).gainDb).toBe(STROKE_GAIN_MIN_DB)
      expect(drag(origin, 2).gainDb).toBe(-31)
      expect(drag(origin, 0)).toBe(origin)
    })

    it('changes nothing else, however far the pointer strays sideways', () => {
      const origin = { ...clip, gainDb: -3, fadeInSec: 1 }
      expect(drag(origin, 10, 7)).toEqual({ ...origin, gainDb: -8 })
    })

    it('keeps a level typed between the steps and moves on from it', () => {
      expect(drag({ ...clip, gainDb: -6.3 }, 2).gainDb).toBe(-7.3)
    })
  })
})

describe('the keys held with a drag', () => {
  const clip: SampleRegion = {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4, row: 3 }),
    durationSec: 6,
    sourceDurationSec: 6,
  }
  const none = { altKey: false, metaKey: false, ctrlKey: false }
  const elsewhere = { ...clip, startSec: 8 }

  it('carries a copy only on a move, with the copy key of the platform', () => {
    expect(carriesCopy('move', clip, elsewhere, { ...none, altKey: true }, true)).toBe(true)
    expect(carriesCopy('move', clip, elsewhere, { ...none, ctrlKey: true }, false)).toBe(true)
    expect(carriesCopy('move', clip, elsewhere, { ...none, altKey: true }, false)).toBe(false)
    expect(carriesCopy('move', clip, elsewhere, none, true)).toBe(false)
    for (const target of ['trim-start', 'trim-end', 'fade-in', 'fade-out', 'gain'] as const) {
      expect(carriesCopy(target, clip, elsewhere, { ...none, altKey: true }, true), target).toBe(false)
    }
  })

  it('carries none until the drag has gone somewhere: not a copy laid right over the stroke', () => {
    expect(carriesCopy('move', clip, clip, { ...none, altKey: true }, true)).toBe(false)
    expect(carriesCopy('move', clip, { ...clip }, { ...none, altKey: true }, true)).toBe(false)
    // Another row is somewhere else, at the same time.
    expect(carriesCopy('move', clip, { ...clip, row: 5 }, { ...none, altKey: true }, true)).toBe(true)
  })

  it('keeps a copy on the grid on a Mac, where Option is the copy and Cmd lets go of the grid', () => {
    expect(clipDragSnapSec('move', { ...none, altKey: true }, true)).toBe(SNAP_SEC)
    expect(clipDragSnapSec('move', { ...none, metaKey: true }, true)).toBe(0)
    expect(clipDragSnapSec('move', { ...none, altKey: true, metaKey: true }, true)).toBe(0)
    expect(clipDragSnapSec('move', none, true)).toBe(SNAP_SEC)
  })

  it('lets a move go of the grid with Alt elsewhere, and keeps a Ctrl copy on it', () => {
    expect(clipDragSnapSec('move', { ...none, altKey: true }, false)).toBe(0)
    expect(clipDragSnapSec('move', { ...none, ctrlKey: true }, false)).toBe(SNAP_SEC)
  })

  it('leaves every other part dragged as before: Alt or Cmd off the grid on any platform', () => {
    for (const target of ['trim-start', 'trim-end', 'fade-in', 'fade-out', 'gain'] as const) {
      expect(clipDragSnapSec(target, { ...none, altKey: true }, true), target).toBe(0)
      expect(clipDragSnapSec(target, { ...none, metaKey: true }, false), target).toBe(0)
      expect(clipDragSnapSec(target, none, true), target).toBe(SNAP_SEC)
    }
  })
})

describe('heldStroke', () => {
  const origin: SampleRegion = {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4, row: 3 }),
    durationSec: 6,
    sourceDurationSec: 6,
  }
  // The stroke some way into a drag, and then everything of it changed from outside the drag.
  const now: SampleRegion = {
    ...origin,
    name: 'pad 2',
    startSec: 9,
    durationSec: 2,
    offsetSec: 1,
    sourceDurationSec: 12,
    fadeInSec: 0.5,
    fadeOutSec: 0.25,
    row: 7,
    gainDb: -3,
    muted: true,
    reversed: true,
    chance: 0.5,
    automation: [[0.5, 0.4]],
  }
  /** What the drag still has of the stroke as it was pressed, by name. */
  const held = (target: ClipDragTarget) => {
    const stroke = heldStroke(now, origin, target)
    return (Object.keys(origin) as (keyof SampleRegion)[]).filter((key) => stroke[key] !== now[key]).sort()
  }

  it('is the stroke as it is now, but for the part the drag has hold of', () => {
    expect(held('move')).toEqual(['row', 'startSec'])
    expect(held('trim-end')).toEqual(['durationSec', 'fadeInSec', 'fadeOutSec'])
    expect(held('fade-in')).toEqual(['fadeInSec'])
    expect(held('fade-out')).toEqual(['fadeOutSec'])
    expect(held('gain')).toEqual(['gainDb'])
  })

  it('holds the way round with the start of a stroke: where it enters its sound is counted that way round', () => {
    expect(held('trim-start')).toEqual(['durationSec', 'fadeInSec', 'fadeOutSec', 'offsetSec', 'reversed', 'startSec'])
  })

  it('is the stroke as it is when nothing has changed under the drag', () => {
    for (const target of ['move', 'trim-start', 'trim-end', 'fade-in', 'fade-out', 'gain'] as const) {
      expect(heldStroke(origin, origin, target), target).toEqual(origin)
    }
  })

  it('holds where a stroke began in its repeat with either end: an end dragged in short of the repeat gives it back dragged out again', () => {
    // 4..13 s of the 6 s sound entered 1 s in, beginning 2 s into a repeat: it comes round at 7 and 12 s.
    const partway: SampleRegion = { ...origin, durationSec: 9, offsetSec: 1, phaseSec: 2 }
    // Its end dragged in to 6 s: it plays the sound once from 3 s in, and has no phase.
    const short = trimClipEnd(partway, -7, 60)
    expect(short).toMatchObject({ durationSec: 2, offsetSec: 3 })
    expect('phaseSec' in short).toBe(false)
    // The next move starts from the stroke as it was pressed, whatever the field made of it meanwhile.
    expect(heldStroke({ ...short, muted: true }, partway, 'trim-end')).toEqual({ ...partway, muted: true })
    expect(trimClipEnd(heldStroke(short, partway, 'trim-end'), -1, 60)).toMatchObject({ durationSec: 8, offsetSec: 1, phaseSec: 2 })
    // Its start dragged in begins later in the repeat (`trimClipStart`), and the press has where it began back.
    const later = trimClipStart(partway, 1)
    expect(later).toMatchObject({ startSec: 5, durationSec: 8, offsetSec: 1, phaseSec: 3 })
    expect(heldStroke(later, partway, 'trim-start')).toEqual(partway)
    // Dragged in to where nothing of it comes round any more, it has no phase, and the press has that back too.
    const last = trimClipStart(partway, 8.5)
    expect('phaseSec' in last).toBe(false)
    expect(heldStroke(last, partway, 'trim-start')).toEqual(partway)
    // A stroke that had none takes none from a stroke that has one now.
    const plain: SampleRegion = { ...origin, durationSec: 9, offsetSec: 1 }
    expect('phaseSec' in heldStroke(partway, plain, 'trim-start')).toBe(false)
    expect(heldStroke(partway, plain, 'trim-start')).toEqual(plain)
    // The other parts of a drag leave a phase as it is on the field.
    for (const target of ['move', 'fade-in', 'fade-out', 'gain'] as const) {
      expect(heldStroke(partway, plain, target).phaseSec, target).toBe(2)
    }
  })
})
