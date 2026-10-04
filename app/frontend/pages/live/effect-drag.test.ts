// @vitest-environment jsdom

import { renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { EFFECT_DRAG_MIME, edgeScrollStep, useEdgeScroll } from './effect-drag'

afterEach(() => {
  vi.restoreAllMocks()
  vi.unstubAllGlobals()
  document.body.replaceChildren()
})

describe('edgeScrollStep', () => {
  it('is nothing in the middle of the bar and grows toward either edge', () => {
    // A bar from 240 to 1280: the reach is 56 at each end.
    expect(edgeScrollStep(700, 240, 1280)).toBe(0)
    expect(edgeScrollStep(1224, 240, 1280)).toBe(0)
    expect(edgeScrollStep(1252, 240, 1280)).toBe(8)
    expect(edgeScrollStep(1280, 240, 1280)).toBe(16)
    expect(edgeScrollStep(296, 240, 1280)).toBe(0)
    expect(edgeScrollStep(268, 240, 1280)).toBe(-8)
    expect(edgeScrollStep(240, 240, 1280)).toBe(-16)
  })

  it('is no faster past the edge than at it', () => {
    expect(edgeScrollStep(1400, 240, 1280)).toBe(16)
    expect(edgeScrollStep(0, 240, 1280)).toBe(-16)
  })

  it('keeps a middle in a bar narrower than two reaches, and is nothing for a bar with no width', () => {
    // 90 wide: a reach of 30 at each end and 30 between them.
    expect(edgeScrollStep(145, 100, 190)).toBe(0)
    expect(edgeScrollStep(190, 100, 190)).toBe(16)
    expect(edgeScrollStep(100, 100, 190)).toBe(-16)
    expect(edgeScrollStep(100, 100, 100)).toBe(0)
  })
})

describe('useEdgeScroll', () => {
  /** A bar from 240 to 1280 with a chain wider than it, and frames the test runs by hand. */
  function setup() {
    const bar = document.createElement('div')
    document.body.append(bar)
    bar.getBoundingClientRect = () => ({ left: 240, right: 1280, top: 740, bottom: 880, width: 1040, height: 140, x: 240, y: 740, toJSON: () => ({}) })
    let now = 1000
    vi.spyOn(performance, 'now').mockImplementation(() => now)
    const frames: FrameRequestCallback[] = []
    vi.stubGlobal('requestAnimationFrame', (callback: FrameRequestCallback) => frames.push(callback))
    vi.stubGlobal('cancelAnimationFrame', () => frames.splice(0))
    const frame = (later = 16) => {
      now += later
      frames.splice(0).forEach((callback) => callback(now))
    }
    const hook = renderHook(() => useEdgeScroll({ current: bar }))
    const send = (type: string, x: number, types: string[] = [EFFECT_DRAG_MIME], target: EventTarget = bar, relatedTarget: Node | null = null) =>
      target.dispatchEvent(Object.assign(new Event(type, { bubbles: true }), { clientX: x, dataTransfer: { types }, relatedTarget }))
    return { bar, frame, frames, send, hook }
  }

  it('scrolls the chain while an effect is held at the right edge, and stops in the middle', () => {
    const { bar, frame, frames, send } = setup()
    send('dragover', 700)
    expect(frames).toHaveLength(0)
    send('dragover', 1280)
    frame()
    frame()
    expect(bar.scrollLeft).toBe(32)
    // Still there, nearer the middle: slower.
    send('dragover', 1252)
    frame()
    expect(bar.scrollLeft).toBe(40)
    send('dragover', 700)
    frame()
    expect(bar.scrollLeft).toBe(40)
    expect(frames).toHaveLength(0)
  })

  it('scrolls back at the left edge', () => {
    const { bar, frame, send } = setup()
    bar.scrollLeft = 100
    send('dragover', 240)
    frame()
    expect(bar.scrollLeft).toBe(84)
  })

  it('leaves alone what is not an effect: a sample dragged to the field, a file', () => {
    const { bar, frame, frames, send } = setup()
    send('dragover', 1280, ['Files'])
    send('dragover', 1280, ['text/plain'])
    frame()
    expect(frames).toHaveLength(0)
    expect(bar.scrollLeft).toBe(0)
  })

  it('stops when the effect is let go, leaves the bar, or the drag ends anywhere', () => {
    for (const end of ['drop', 'dragleave', 'dragend'] as const) {
      const { bar, frame, send, hook } = setup()
      send('dragover', 1280)
      frame()
      expect(bar.scrollLeft, end).toBe(16)
      send(end, 1280, [EFFECT_DRAG_MIME], end === 'dragend' ? window : bar)
      frame()
      frame()
      expect(bar.scrollLeft, end).toBe(16)
      hook.unmount()
      bar.remove()
    }
  })

  it('keeps going from one block of the chain to the next, which is a leave inside the bar', () => {
    const { bar, frame, send } = setup()
    const plate = document.createElement('div')
    bar.append(plate)
    send('dragover', 1280)
    send('dragleave', 1280, [EFFECT_DRAG_MIME], bar, plate)
    frame()
    expect(bar.scrollLeft).toBe(16)
  })

  it('stops by itself when the drag goes quiet: out of the window, no leave is sent', () => {
    const { bar, frame, send } = setup()
    send('dragover', 1280)
    frame()
    frame(400)
    frame()
    expect(bar.scrollLeft).toBe(16)
  })

  it('lets go of the bar when the strip goes', () => {
    const { bar, frame, send, hook } = setup()
    hook.unmount()
    send('dragover', 1280)
    frame()
    expect(bar.scrollLeft).toBe(0)
  })
})
