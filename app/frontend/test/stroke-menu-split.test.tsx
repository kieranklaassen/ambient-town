// @vitest-environment jsdom
//
// Split in the menu of a stroke (`pages/live/stroke-menu.tsx`): Split here
// where the menu was asked for at a place on the stroke, Split at the
// playhead where it was not. What the row cuts is the page's
// (`stroke-split.ts`, live-page-split.test.tsx).
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { dragFreeLabel, shortcutLabel } from '@/pages/live/keymap'
import StrokeMenu from '@/pages/live/stroke-menu'
import { DEFAULT_VARY } from '@/pages/live/stroke-variants'
import { wayShown } from '@/pages/live/stroke-ways'
import { createSampleRegion } from '@/pages/live/timeline-model'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const [pad] = FACTORY_SAMPLES
const stroke = { ...createSampleRegion({ sampleId: pad.id, name: pad.name, url: pad.url, startSec: 0 }), id: 's1' }

function setup({ several, here = true, split = true, byTempo = false }: { several?: number; here?: boolean; split?: boolean; byTempo?: boolean } = {}) {
  const spies = {
    onAgain: vi.fn(),
    onVary: vi.fn(),
    onChance: vi.fn(),
    onReverse: vi.fn(),
    onQuantize: vi.fn(),
    onMute: vi.fn(),
    onDelete: vi.fn(),
    onMerge: vi.fn(),
    onSplit: vi.fn(),
    onHearPass: vi.fn(),
    onStay: vi.fn(),
    onChords: vi.fn(),
    onRandom: vi.fn(() => undefined),
    onClose: vi.fn(),
  }
  const { onSplit, ...rest } = spies
  const view = render(
    <div data-lm-theme="graphite">
      <StrokeMenu at={{ x: 100, y: 50 }} stroke={stroke} way={{ ...wayShown(stroke, { seed: 0 }), asksEnded: 0 }} onWay={() => {}} shift={0} seed={0} pass={0} several={several} byTempo={byTempo} vary={DEFAULT_VARY} {...rest} onSplit={split ? onSplit : undefined} splitHere={here} />
    </div>,
  )
  return { spies, view }
}

const row = () => screen.getByTestId('stroke-menu-split') as HTMLButtonElement
const info = () => resolveInfo(row())

describe('Split in the menu of a stroke', () => {
  it('cuts where the menu was asked for: the row says here, shows no key, and asks for the cut once', () => {
    const { spies } = setup()
    expect(row().textContent).toContain('Split here')
    // The key cuts at the playhead, which is somewhere else: it is in the info view, not beside the row.
    expect(row().textContent).not.toContain(shortcutLabel('stroke.split'))
    expect(row().disabled).toBe(false)
    fireEvent.click(row())
    expect(spies.onSplit).toHaveBeenCalledTimes(1)
    // A row that does a thing shuts the menu.
    expect(spies.onClose).toHaveBeenCalledTimes(1)
  })

  it('cuts at the playhead where the menu was asked for at no place on the stroke, and shows the key', () => {
    setup({ here: false })
    expect(row().textContent).toContain('Split at the playhead')
    expect(row().textContent).toContain(shortcutLabel('stroke.split'))
    expect(info()?.text).toMatch(/^Cuts this stroke in two at the playhead\./)
  })

  it('says in the info view what a cut leaves, where it lands and what the key does, in about 300 characters', () => {
    setup()
    expect(info()?.title).toBe('Split')
    expect(info()?.text).toMatch(/^Cuts this stroke in two at the place the menu was asked for\./)
    expect(info()?.text).toMatch(/each plays the part of the sound it had/)
    expect(info()?.text).toMatch(/One undo step/)
    expect(info()?.text).toContain(`At the playhead: ${shortcutLabel('stroke.split')}.`)
    expect(info()?.text.length).toBeLessThanOrEqual(300)
    cleanup()
    // In a piece read by BPM the cut goes to the grid, and the key that lets go of it is said.
    setup({ byTempo: true })
    expect(info()?.text).toContain(`on the nearest grid line (right under the pointer with ${dragFreeLabel()} held or the snap off)`)
    expect(info()?.text.length).toBeLessThanOrEqual(320)
  })

  it('is about every selected stroke that lies there, with several selected', () => {
    setup({ several: 3 })
    // The row does not count them: how many of the three lie under the place is not the menu's to know.
    expect(row().textContent).toContain('Split here')
    expect(info()?.text).toMatch(/^Cuts each of the 3 strokes selected that lies under the place the menu was asked for\./)
    cleanup()
    setup({ several: 2, here: false })
    expect(info()?.text).toMatch(/^Cuts each of the 2 strokes selected that lies under the playhead\./)
  })

  it('heads the rows about where the stroke lies, after Mute and before Merge', () => {
    setup({ several: 2 })
    const rows = [...screen.getByTestId('stroke-menu').querySelectorAll('[role="menuitem"]')].map((each) => each.getAttribute('data-testid'))
    expect(rows.slice(0, rows.indexOf('stroke-menu-split'))).toEqual(['stroke-menu-reverse', 'stroke-menu-mute', 'stroke-menu-again'])
    expect(rows.indexOf('stroke-menu-split')).toBe(rows.indexOf('stroke-menu-merge') - 1)
  })

  it('has no Split where the page gives it none', () => {
    setup({ split: false })
    expect(screen.queryByTestId('stroke-menu-split')).toBeNull()
  })

  it('describes every control in the info view', () => {
    const { view } = setup()
    expect(undescribedControls(view.container)).toEqual([])
  })
})
