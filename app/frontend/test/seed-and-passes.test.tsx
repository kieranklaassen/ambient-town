// @vitest-environment jsdom
//
// The controls of the seed and the counted passes: the Seed field and New seed in
// the header, the pass count in the transport, Sounds in the paint toolbar,
// and a stroke drawn faint on a pass it sits out. The passes of an export
// are in the export panel (export.test.tsx).
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { CHANCE_CHOICES } from '@/audio/passes'
import { NO_VIBE } from '@/audio/vibes'
import PaintToolbar from '@/pages/live/paint-toolbar'
import { TOOL_HINTS } from '@/pages/live/paint-tools'
import { SeedControl } from '@/pages/live/seed-control'
import TimelineClip, { SITS_OUT_OPACITY, strokeNotes } from '@/pages/live/timeline-clip'
import { ROW_PX, createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import Transport, { passTitle } from '@/pages/live/transport'

afterEach(cleanup)

const field = (testId: string) => screen.getByTestId(testId) as HTMLInputElement

describe('SeedControl', () => {
  function seedControl(seed = 1) {
    const onSeedChange = vi.fn()
    const onNewSeed = vi.fn()
    const view = render(<SeedControl seed={seed} onSeedChange={onSeedChange} onNewSeed={onNewSeed} />)
    const show = (next: number) =>
      view.rerender(<SeedControl seed={next} onSeedChange={onSeedChange} onNewSeed={onNewSeed} />)
    return { onSeedChange, onNewSeed, show }
  }

  it('shows the piece’s seed and takes a whole number from 1 to 9999', () => {
    const { onSeedChange } = seedControl(7)
    expect(field('seed-field').value).toBe('7')
    fireEvent.change(field('seed-field'), { target: { value: '4242' } })
    expect(onSeedChange).toHaveBeenLastCalledWith(4242)
    fireEvent.change(field('seed-field'), { target: { value: '9999' } })
    expect(onSeedChange).toHaveBeenLastCalledWith(9999)
    expect(onSeedChange).toHaveBeenCalledTimes(2)
  })

  it('waits while what is typed is not a seed yet, and shows the seed again when the field is left', () => {
    const { onSeedChange } = seedControl(7)
    for (const typed of ['', '0', '12000', '2.5']) {
      fireEvent.change(field('seed-field'), { target: { value: typed } })
      expect(field('seed-field').value).toBe(typed)
    }
    expect(onSeedChange).not.toHaveBeenCalled()
    fireEvent.blur(field('seed-field'))
    expect(field('seed-field').value).toBe('7')
  })

  it('asks for another seed on New seed, and shows the one the piece then has', () => {
    const { onSeedChange, onNewSeed, show } = seedControl(7)
    fireEvent.change(field('seed-field'), { target: { value: '' } })
    fireEvent.click(screen.getByTestId('seed-new'))
    expect(onNewSeed).toHaveBeenCalledTimes(1)
    expect(onSeedChange).not.toHaveBeenCalled()
    show(3105)
    expect(field('seed-field').value).toBe('3105')
  })
})

describe('the pass count in the transport', () => {
  function transport(pass: number | undefined, onPassChange = vi.fn()) {
    render(
      <Transport
        transport="stopped"
        playhead={createPlayheadStore()}
        loopEnabled
        onTransportChange={() => {}}
        onLoopEnabledChange={() => {}}
        pass={pass}
        onPassChange={pass === undefined ? undefined : onPassChange}
      />,
    )
    return onPassChange
  }
  const button = (testId: string) => screen.getByTestId(testId) as HTMLButtonElement

  it('numbers the passes from 1 and steps back and on', () => {
    const onPassChange = transport(4)
    // The count's word is the name of its group.
    expect(button('pass-readout').textContent).toBe('5')
    expect(within(screen.getByRole('group', { name: 'Pass' })).getByTestId('pass-readout')).toBe(button('pass-readout'))
    expect(button('pass-readout').dataset.pass).toBe('5')
    fireEvent.click(button('pass-back'))
    expect(onPassChange).toHaveBeenLastCalledWith(3)
    fireEvent.click(button('pass-forward'))
    expect(onPassChange).toHaveBeenLastCalledWith(5)
    // A click on the count goes back to the first pass.
    fireEvent.click(button('pass-readout'))
    expect(onPassChange).toHaveBeenLastCalledWith(0)
    expect(button('pass-readout').title).toBe(passTitle(4))
    expect(passTitle(4)).toContain('Click to go back to pass 1.')
  })

  it('has no pass before the first', () => {
    const onPassChange = transport(0)
    expect(button('pass-readout').textContent).toBe('1')
    expect(button('pass-back').disabled).toBe(true)
    fireEvent.click(button('pass-back'))
    expect(onPassChange).not.toHaveBeenCalled()
    expect(passTitle(0)).not.toContain('Click to go back')
  })

  it('is left out of a transport that is given no pass', () => {
    transport(undefined)
    expect(screen.queryByTestId('pass-readout')).toBeNull()
    expect(screen.queryByTestId('pass-back')).toBeNull()
  })
})

function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4, row: 3 }),
    durationSec: 8,
    sourceDurationSec: 8,
    ...overrides,
  }
}

// On a small screen, where the selected stroke has a row of its own. A wide one has it under Randomize, in the
// stroke's menu and at the head of its sound's chain (randomize.test.tsx, stroke-menu.test.tsx).
describe('Sounds in the paint toolbar', () => {
  function toolbar(selected: SampleRegion | null, compact = true) {
    const onChanceSelected = vi.fn()
    const props: ComponentProps<typeof PaintToolbar> = {
      compact,
      tool: 'select',
      onToolChange: vi.fn(),
      brushName: 'pad',
      brushColour: 1,
      brushKind: null,
      brushRows: 2,
      onBrushRowsChange: vi.fn(),
      selected,
      onMuteSelected: vi.fn(),
      onReverseSelected: vi.fn(),
      onDuplicateSelected: vi.fn(),
      onDeleteSelected: vi.fn(),
      onClearAutomation: vi.fn(),
      onFadeInSelected: vi.fn(),
      onFadeOutSelected: vi.fn(),
      onLevelSelected: vi.fn(),
      onChanceSelected,
      onAutomateSelected: vi.fn(),
      depth: 1,
      onDepthChange: vi.fn(),
      vibe: NO_VIBE,
      onVibeChange: vi.fn(),
    }
    render(<PaintToolbar {...props} />)
    return onChanceSelected
  }
  const select = () => screen.getByTestId('stroke-chance') as HTMLSelectElement

  it('offers every pass and five shares of them for the selected stroke', () => {
    const onChanceSelected = toolbar(stroke())
    expect([...select().options].map((option) => option.textContent)).toEqual([
      'Every pass',
      '3 in 4',
      '2 in 3',
      '1 in 2',
      '1 in 3',
      '1 in 4',
    ])
    expect(select().selectedOptions[0].textContent).toBe('Every pass')
    fireEvent.change(select(), { target: { value: String(2 / 3) } })
    expect(onChanceSelected).toHaveBeenLastCalledWith(2 / 3)
    fireEvent.change(select(), { target: { value: '1' } })
    expect(onChanceSelected).toHaveBeenLastCalledWith(1)
  })

  it('shows the chance the stroke has, and the nearest choice for one in between', () => {
    toolbar(stroke({ chance: 1 / 3 }))
    expect(select().selectedOptions[0].textContent).toBe('1 in 3')
    cleanup()
    toolbar(stroke({ chance: 0.6 }))
    expect(select().selectedOptions[0].textContent).toBe('2 in 3')
    expect(CHANCE_CHOICES.map((choice) => choice.value)).toContain(2 / 3)
  })

  it('is not there without a selected stroke', () => {
    toolbar(null)
    expect(screen.queryByTestId('stroke-chance')).toBeNull()
  })

  it('is not in the one row of a wide screen: the stroke\'s menu and its sound\'s chain have it', () => {
    toolbar(stroke({ chance: 1 / 3 }), false)
    expect(screen.queryByTestId('stroke-chance')).toBeNull()
  })
})

describe('a stroke left to chance on the field', () => {
  function clip(region: SampleRegion, sitsOut: boolean, chord?: string): HTMLElement {
    const { container } = render(
      <TimelineClip
        clip={region}
        fades={region}
        crossfade={false}
        peaks={null}
        analysis={null}
        brush={1}
        pxPerSec={20}
        rowPx={ROW_PX}
        selected={false}
        sitsOut={sitsOut}
        chord={chord}
        cursor="default"
        onPointerDown={() => {}}
        onPointerMove={() => {}}
        onPointerUp={() => {}}
        onDoubleClick={() => {}}
      />,
    )
    return container.firstElementChild as HTMLElement
  }

  it('is drawn faint on a pass it sits out, and says so', () => {
    const out = clip(stroke({ chance: 0.5 }), true)
    expect(out.dataset.sitsOut).toBe('true')
    expect(out.style.opacity).toBe(String(SITS_OUT_OPACITY))
    expect(out.title).toContain('sounds 1 in 2, sits this pass out')
    expect(out.textContent).toContain('1 in 2')
  })

  it('is drawn whole on a pass it sounds on, with how often it does', () => {
    const sounding = clip(stroke({ chance: 2 / 3 }), false)
    expect(sounding.dataset.sitsOut).toBeUndefined()
    expect(sounding.style.opacity).toBe('')
    expect(sounding.title).toContain('sounds 2 in 3')
    expect(sounding.title).not.toContain('sits this pass out')
    expect(sounding.textContent).toContain('2 in 3')
  })

  it('says nothing of chance when it sounds on every pass', () => {
    const every = clip(stroke(), false)
    expect(every.title).not.toContain('sounds')
    expect(every.dataset.sitsOut).toBeUndefined()
  })

  it('says that it stays, and not how often it sounds, while it is kept on a pass', () => {
    // The page hands a staying stroke its tag, and never says it sits a pass out (index.tsx).
    const kept = clip(stroke({ chance: 0.5, stay: 0 }), false, 'stays')
    expect(kept.style.opacity).toBe('')
    expect(kept.title).toContain(' · stays')
    expect(kept.title).not.toContain('sounds 1 in 2')
    expect(kept.textContent).toContain('stays')
    expect(kept.textContent).not.toContain('1 in 2')
    expect(strokeNotes(stroke({ chance: 0.5, stay: 0 }))).toContain('It is left to chance and stays: it sounds on every pass.')
    // One that takes chords in turn says the chord it stays on.
    const chords = { steps: [0, 2], every: 4 }
    expect(clip(stroke({ chords, stay: 5 }), false, 'F stays').title).toContain(' · F stays')
    expect(strokeNotes(stroke({ chords, stay: 5 }))).toContain('It has 2 chords to take in turn and stays on one of them, on every pass; its tag says which.')
    // A stay on a stroke that has nothing to move is no stay: it reads as it always did.
    expect(strokeNotes(stroke({ stay: 0 }))).toBe(strokeNotes(stroke()))
    expect(strokeNotes(stroke({ chords }))).toContain('It takes 2 chords in turn, a new one every 4 passes')
  })
})
