// @vitest-environment jsdom
//
// The picture behind the strokes (`pages/live/visual-behind.ts`, `visual-behind-picture.tsx`): what is kept of it, when
// it is there, and that it copies the tab's picture rather than painting one of its own beside it.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as a page.

import { cleanup, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  BEHIND_FIRST,
  BEHIND_LEAST,
  BEHIND_STAYS_STORAGE_KEY,
  BEHIND_STORAGE_KEY,
  BEHIND_STRENGTH_STORAGE_KEY,
  behindShown,
  behindStrength,
  readBehind,
  storeBehind,
} from '@/pages/live/visual-behind'
import VisualBehindPicture, { BehindPicture } from '@/pages/live/visual-behind-picture'

function storage(kept: Record<string, string> = {}) {
  const values = new Map(Object.entries(kept))
  return {
    values,
    getItem: (key: string) => values.get(key) ?? null,
    setItem: (key: string, value: string) => void values.set(key, value),
    removeItem: (key: string) => void values.delete(key),
  }
}

afterEach(cleanup)

describe('what is kept of it', () => {
  it('is on, a preview and at its first strength on a first visit, and without a storage', () => {
    const first = { on: true, stays: false, strength: BEHIND_FIRST }
    expect(readBehind(storage())).toEqual(first)
    expect(readBehind(null)).toEqual(first)
    const refused = { ...storage(), getItem: () => { throw new Error('refused') } }
    expect(readBehind(refused)).toEqual(first)
  })

  it('comes back as it was set', () => {
    const kept = storage()
    storeBehind(kept, { on: false, stays: true, strength: 0.45 })
    expect([...kept.values.keys()].sort()).toEqual([BEHIND_STORAGE_KEY, BEHIND_STAYS_STORAGE_KEY, BEHIND_STRENGTH_STORAGE_KEY].sort())
    expect(readBehind(kept)).toEqual({ on: false, stays: true, strength: 0.45 })
  })

  it('brings a strength into its range, and takes what is no number as none', () => {
    expect(behindStrength(0)).toBe(BEHIND_LEAST)
    expect(behindStrength(7)).toBe(1)
    expect(behindStrength(Number.NaN)).toBe(BEHIND_FIRST)
    expect(readBehind(storage({ [BEHIND_STRENGTH_STORAGE_KEY]: 'strong' })).strength).toBe(BEHIND_FIRST)
    expect(readBehind(storage({ [BEHIND_STRENGTH_STORAGE_KEY]: '' })).strength).toBe(BEHIND_FIRST)
  })
})

describe('when it is there', () => {
  const on = { on: true, stays: false, strength: 0.7 }
  it('is there while the tab is open and there is something to draw', () => {
    expect(behindShown(on, { tab: true, some: true, drawn: true })).toBe(true)
    expect(behindShown(on, { tab: true, some: false, drawn: true })).toBe(false)
    expect(behindShown(on, { tab: true, some: true, drawn: false })).toBe(false)
    expect(behindShown({ ...on, on: false, stays: true }, { tab: true, some: true, drawn: true })).toBe(false)
  })

  it('stays with the tab put away only where it is told to', () => {
    expect(behindShown(on, { tab: false, some: true, drawn: true })).toBe(false)
    expect(behindShown({ ...on, stays: true }, { tab: false, some: true, drawn: true })).toBe(true)
  })
})

describe('the copy', () => {
  function canvas(width: number, height: number) {
    const pen = { canvas: null as unknown as HTMLCanvasElement, setTransform: vi.fn(), drawImage: vi.fn(), globalAlpha: 1, globalCompositeOperation: 'source-over' }
    const made = document.createElement('canvas')
    made.width = width
    made.height = height
    pen.canvas = made
    made.getContext = (() => pen) as unknown as HTMLCanvasElement['getContext']
    return { canvas: made, pen }
  }

  it('takes the picture over at its own size, and says it is kept up to date for a moment', () => {
    const picture = new BehindPicture()
    const from = canvas(800, 450)
    const to = canvas(640, 360)
    // Nothing to draw on: nothing is copied.
    picture.copy(from.canvas)
    expect(picture.copied(performance.now())).toBe(false)

    picture.put(to.canvas)
    picture.copy(from.canvas)
    expect(to.pen.drawImage).toHaveBeenCalledWith(from.canvas, 0, 0, 800, 450)
    expect([to.canvas.width, to.canvas.height]).toEqual([800, 450])
    expect(to.pen.globalCompositeOperation).toBe('source-over')
    const now = performance.now()
    expect(picture.copied(now)).toBe(true)
    expect(picture.copied(now + 1000)).toBe(false)

    // A picture that is not laid out yet is not taken over.
    picture.copy(canvas(0, 0).canvas)
    expect(to.pen.drawImage).toHaveBeenCalledTimes(1)

    picture.put(null)
    picture.copy(from.canvas)
    expect(to.pen.drawImage).toHaveBeenCalledTimes(1)
  })

  it('lies under the ruler, at its strength, and is nothing to a screen reader', () => {
    render(<VisualBehindPicture picture={new BehindPicture()} frameAt={() => { throw new Error('not here') }} strength={0.4} top={30} />)
    const shown = screen.getByTestId('visual-behind-picture')
    expect(shown.getAttribute('aria-hidden')).toBe('true')
    expect(shown.style.top).toBe('30px')
    expect(shown.style.getPropertyValue('--al-behind')).toBe('0.4')
  })
})
