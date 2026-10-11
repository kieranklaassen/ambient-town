// @vitest-environment jsdom
//
// The whole page with Randomize folded at the head of a sound's chain: a
// double-click on a stroke looks for the stroke's settings there, so the chain
// comes up with the block open, and the browser keeps it open.
//
// The block's fold is in randomize.test.tsx, its place in the chain in
// device-strip.test.tsx, and what brings the chain up in shown-channel.test.tsx.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { Arrangement } from '@/pages/live/arrangement'
import { readStoredArrangement, storeArrangement } from '@/pages/live/arrangement-storage'
import Live from '@/pages/live/index'
import { ROW_PX } from '@/pages/live/timeline-model'
import { RANDOMIZE_STORAGE_KEY } from '@/pages/live/workstation-layout'
import { testStroke } from '@/station/piece-testing'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/take-recorder-processor?worker&url', () => ({ default: '/take-recorder-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

/** What the page reads of its surroundings that jsdom does not have. */
class NothingToObserve {
  observe() {}
  unobserve() {}
  disconnect() {}
}

const until = (holds: () => void, timeout = 4000) => waitFor(holds, { timeout, interval: 20 })

const FIELD = { width: 800, height: 24 * ROW_PX }
const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }
const AT = { clientX: 60, clientY: 10 }

describe('the page with Randomize folded', () => {
  beforeEach(() => {
    vi.stubGlobal('ResizeObserver', NothingToObserve)
    vi.stubGlobal('CompressionStream', undefined)
    Object.assign(HTMLElement.prototype, {
      setPointerCapture: () => {},
      releasePointerCapture: () => {},
      hasPointerCapture: () => false,
    })
    // jsdom lays nothing out: the field is 800 px wide for its 32 s, and 24 rows of 20 px tall.
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(FIELD.width)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(FIELD.height)
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      const box =
        this.dataset.testid === 'timeline-view' || this.dataset.testid === 'timeline-surface'
          ? { left: 0, top: 0, ...FIELD }
          : { left: 0, top: 0, width: 0, height: 0 }
      return { ...box, right: box.left + box.width, bottom: box.top + box.height } as DOMRect
    })
    // The browser kept a piece with one stroke on its field, and Randomize folded.
    const kept = new Arrangement()
    kept.ensureSound({ sampleId: 7, name: 'Rain', url: '/rain.wav', colour: 1 })
    kept.commit([testStroke('a', 2)], 'Paint')
    storeArrangement(window.localStorage, kept.serialize())
    window.localStorage.setItem(RANDOMIZE_STORAGE_KEY, 'off')
  })

  afterEach(() => {
    cleanup()
    window.localStorage.clear()
    window.sessionStorage.clear()
    vi.unstubAllGlobals()
    vi.restoreAllMocks()
  })

  const stroke = () => {
    const clip = document.querySelector<HTMLElement>('[data-testid="timeline-clip"][data-region="a"]')
    if (!clip) throw new Error('no stroke on the field')
    return clip
  }
  const block = () => document.querySelector<HTMLElement>('[data-testid="device-randomize"]')

  it('opens it on a double-click on a stroke, at the head of that sound’s chain, and changes nothing of the piece', async () => {
    render(<Live samples={[]} />)
    await until(() => expect(document.querySelector('[data-testid="timeline-clip"]')).toBeTruthy(), 8000)
    const piece = JSON.stringify(readStoredArrangement(window.localStorage))

    // Two presses in the same place, and the double-click the browser makes of them.
    await act(async () => {
      for (let press = 0; press < 2; press += 1) {
        fireEvent.pointerDown(stroke(), { ...MOUSE, ...AT })
        fireEvent.pointerUp(stroke(), { ...MOUSE, buttons: 0, ...AT })
      }
      fireEvent.doubleClick(stroke(), AT)
    })

    await until(() => expect(block()).toBeTruthy())
    expect(block()!.hasAttribute('data-folded')).toBe(false)
    expect(block()!.querySelector('[data-testid="randomize-vary"]')).toBeTruthy()
    expect(document.querySelector('[data-testid="device-chain"]')?.getAttribute('data-channel')).toBe('sound')
    // Kept as the browser's own setting, beside the piece and not in it.
    expect(window.localStorage.getItem(RANDOMIZE_STORAGE_KEY)).toBe('on')
    expect(JSON.stringify(readStoredArrangement(window.localStorage))).toBe(piece)

    // Folded again on its cell, it is the spine, and the browser keeps that.
    await act(async () => void fireEvent.click(block()!.querySelector('[data-testid="randomize-fold"]')!))
    expect(block()!.hasAttribute('data-folded')).toBe(true)
    expect(block()!.querySelector('[data-testid="randomize-spine"]')).toBeTruthy()
    expect(window.localStorage.getItem(RANDOMIZE_STORAGE_KEY)).toBe('off')
  }, 60_000)
})
