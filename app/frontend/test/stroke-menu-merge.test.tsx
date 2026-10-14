// @vitest-environment jsdom
//
// The menu of a stroke with several strokes selected (`pages/live/stroke-menu.tsx`):
// Reverse, Mute and Delete are then about all of them, and Merge makes one
// stroke of them. The rest of the menu is in stroke-menu.test.tsx.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { shortcutLabel } from '@/pages/live/keymap'
import { MERGE_NEEDS_TWO } from '@/pages/live/stroke-merge'
import StrokeMenu from '@/pages/live/stroke-menu'
import { DEFAULT_VARY } from '@/pages/live/stroke-variants'
import { wayShown } from '@/pages/live/stroke-ways'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const [pad] = FACTORY_SAMPLES

function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return { ...createSampleRegion({ sampleId: pad.id, name: pad.name, url: pad.url, startSec: 0 }), id: 's1', ...overrides }
}

function setup({ several, of = stroke(), merge = true, byTempo = false }: { several?: number; of?: SampleRegion; merge?: boolean; byTempo?: boolean } = {}) {
  const spies = {
    onAgain: vi.fn(),
    onVary: vi.fn(),
    onChance: vi.fn(),
    onReverse: vi.fn(),
    onQuantize: vi.fn(),
    onMute: vi.fn(),
    onDelete: vi.fn(),
    onMerge: vi.fn(),
    onHearPass: vi.fn(),
    onStay: vi.fn(),
    onChords: vi.fn(),
    onRandom: vi.fn(() => undefined),
    onClose: vi.fn(),
  }
  const { onMerge, ...rest } = spies
  const view = render(
    <div data-lm-theme="graphite">
      <StrokeMenu at={{ x: 100, y: 50 }} stroke={of} way={{ ...wayShown(of, { seed: 0 }), asksEnded: 0 }} onWay={() => {}} shift={0} seed={0} pass={0} several={several} byTempo={byTempo} vary={DEFAULT_VARY} {...rest} onMerge={merge ? onMerge : undefined} />
    </div>,
  )
  return { spies, view }
}

const cell = (id: string) => screen.getByTestId(`stroke-menu-${id}`) as HTMLButtonElement
const infoOf = (id: string) => resolveInfo(cell(id))

describe('the menu of a stroke, with several strokes selected', () => {
  it('merges them: the row says how many, shows the key, and asks for the merge once', () => {
    const { spies } = setup({ several: 3 })
    const merge = cell('merge')
    expect(merge.textContent).toContain('Merge 3 strokes')
    expect(merge.textContent).toContain(shortcutLabel('stroke.merge'))
    expect(merge.disabled).toBe(false)
    fireEvent.click(merge)
    expect(spies.onMerge).toHaveBeenCalledTimes(1)
    // A row that does a thing shuts the menu.
    expect(spies.onClose).toHaveBeenCalledTimes(1)
  })

  it('holds Merge with one stroke selected, and says how to select another', () => {
    const { spies } = setup()
    const merge = cell('merge')
    expect(merge.textContent).toContain('Merge')
    expect(merge.textContent).not.toContain('strokes')
    expect(merge.disabled).toBe(true)
    expect(merge.title).toBe(MERGE_NEEDS_TWO)
    expect(infoOf('merge')).toMatchObject({ title: 'Merge', text: MERGE_NEEDS_TWO })
    fireEvent.click(merge)
    expect(spies.onMerge).not.toHaveBeenCalled()
  })

  it('says in the info view what a merge keeps and what it prints, in about 300 characters', () => {
    setup({ several: 2 })
    const info = infoOf('merge')
    expect(info?.title).toBe('Merge')
    expect(info?.text).toMatch(/one piece of audio/)
    expect(info?.text).toMatch(/stays live/)
    expect(info?.text).toMatch(/One undo step/)
    expect(info?.text.length).toBeLessThanOrEqual(300)
  })

  it('sits above Delete, the last of the rows before Randomize', () => {
    setup({ several: 2 })
    const rows = [...screen.getByTestId('stroke-menu').querySelectorAll('[role="menuitem"]')].map((row) => row.getAttribute('data-testid'))
    expect(rows.indexOf('stroke-menu-merge')).toBeGreaterThan(rows.indexOf('stroke-menu-mute'))
    expect(rows.indexOf('stroke-menu-merge')).toBe(rows.indexOf('stroke-menu-delete') - 1)
    // Again is under Randomize, after the rows that are about every selected stroke.
    expect(rows.indexOf('stroke-menu-again')).toBeGreaterThan(rows.indexOf('stroke-menu-delete'))
  })

  it('has no Merge where the page gives it none', () => {
    setup({ several: 2, merge: false })
    expect(screen.queryByTestId('stroke-menu-merge')).toBeNull()
  })

  it('names how many strokes Reverse, Mute and Delete are about', () => {
    const { spies } = setup({ several: 4 })
    expect(cell('reverse').textContent).toContain('Reverse 4 strokes')
    expect(cell('mute').textContent).toContain('Mute 4 strokes')
    expect(cell('delete').textContent).toContain('Delete 4 strokes')
    expect(infoOf('reverse')?.text).toMatch(/each of the 4 strokes/)
    expect(infoOf('mute')?.text).toMatch(/4 strokes selected out of playback/)
    expect(infoOf('delete')?.text).toMatch(/4 strokes selected off the field/)
    fireEvent.click(cell('delete'))
    expect(spies.onDelete).toHaveBeenCalledTimes(1)
  })

  it('names how many strokes Quantize is about, in a piece read by BPM', () => {
    const { spies } = setup({ several: 3, byTempo: true })
    expect(cell('quantize').textContent).toContain('Quantize 3 strokes')
    expect(cell('quantize').textContent).toContain(shortcutLabel('stroke.quantize'))
    expect(infoOf('quantize')?.text).toMatch(/each of the 3 strokes selected on the grid/)
    fireEvent.click(cell('quantize'))
    expect(spies.onQuantize).toHaveBeenCalledTimes(1)
    cleanup()
    // One stroke by itself is told what it always was.
    setup({ byTempo: true })
    expect(cell('quantize').textContent).not.toContain('strokes')
    expect(infoOf('quantize')?.text).toMatch(/^Puts this stroke on the grid/)
    cleanup()
    // Read by time there is no such row, however many are selected.
    setup({ several: 3 })
    expect(screen.queryByTestId('stroke-menu-quantize')).toBeNull()
  })

  it('goes by the stroke that was pressed for Mute or Unmute', () => {
    setup({ several: 2, of: stroke({ muted: true }) })
    expect(cell('mute').textContent).toContain('Unmute 2 strokes')
    expect(infoOf('mute')?.text).toMatch(/sound again/)
  })

  it('says what one stroke is told when it is selected by itself', () => {
    setup()
    expect(cell('reverse').textContent).toContain('Reverse')
    expect(cell('reverse').textContent).not.toContain('strokes')
    expect(cell('delete').textContent).not.toContain('strokes')
  })

  it('describes every control in the info view', () => {
    const { view } = setup({ several: 2 })
    expect(undescribedControls(view.container)).toEqual([])
  })
})
