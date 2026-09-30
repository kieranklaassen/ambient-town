import { describe, expect, it } from 'vitest'

import { applyClipDrag, resolveClipDragTarget, secondsPerPixel } from './use-clip-drag'
import { LOOP_LENGTH_SEC, createSampleRegion, type SampleRegion } from './timeline-model'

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

  it('keeps an interior grab on a clip narrower than the hit zones', () => {
    expect(resolveClipDragTarget(hit({ offsetXPx: 7.5, widthPx: 15 }))).toBe('move')
  })

  it('only moves a clip whose source length is still unknown', () => {
    expect(resolveClipDragTarget(hit({ offsetXPx: 3, trimmable: false }))).toBe('move')
    expect(resolveClipDragTarget(hit({ offsetXPx: 3, offsetYPx: 4, trimmable: false }))).toBe('move')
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

    it('only a move follows the rows', () => {
      const options = { deltaRows: 3, fieldRows: 8 }
      for (const target of ['trim-start', 'trim-end', 'fade-in', 'fade-out'] as const) {
        expect(applyClipDrag(clip, target, 1, LOOP_LENGTH_SEC, options).row, target).toBe(clip.row)
      }
    })
  })
})
