// @vitest-environment jsdom
//
// The pip on a row of the sound list: a stroke of that sound can be played a
// way (pages/live/stroke-pass-marks.ts), so its passes differ. It is the bar
// a stroke draws for each of its different passes, beside the sound's kind,
// so the mark is met in the list before it is met on the field, and a sound
// with it has a way to pick under Randomize.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, render, screen, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { waysFor } from '@kieranklaassen/live-mix/dsp'
import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { FACTORY_SAMPLE_ITEMS } from '@/pages/live/factory-browser'
import SampleBrowser, { PASS_PIP_WORDS, type BrowserView } from '@/pages/live/sample-browser'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(() => {
  cleanup()
  window.localStorage.clear()
})

type Props = ComponentProps<typeof SampleBrowser>

/** A sound of the bank a way can play, a drone of one held note, and a sound no way has anything to play on. */
const moving = FACTORY_SAMPLES.find((each) => !each.sound.loopCrossfadeSec && waysFor(each.sound).length > 0)
const drone = FACTORY_SAMPLES.find((each) => each.sound.loopCrossfadeSec && each.sound.phrase.notes.length === 1 && !each.sound.kit && each.sound.source === undefined)
const still = FACTORY_SAMPLES.find((each) => waysFor(each.sound).length === 0)
if (!moving || !drone || !still) throw new Error('The bank has no phrase a way can play, no drone of one note, or no sound without a way: this file needs all three.')
const item = (id: number) => FACTORY_SAMPLE_ITEMS.find((each) => each.id === id)!
const FILE = { id: 7, name: 'Rain.wav', url: '/samples/rain.wav' }

function show(view: BrowserView, overrides: Partial<Props> = {}) {
  const props = {
    samples: [FILE],
    factorySamples: [item(moving!.id), item(drone!.id), item(still!.id)],
    localSamples: [],
    view,
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<Props['onPlay']>(),
    onStop: vi.fn<Props['onStop']>(),
    brushSampleId: null,
    onPickBrush: vi.fn<Props['onPickBrush']>(),
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
    ...overrides,
  } satisfies Props
  return render(<SampleBrowser {...props} />)
}

const rowOf = (name: string) => screen.getByText(name).closest('[data-testid="sample-row"]') as HTMLElement
const pipOf = (name: string) => within(rowOf(name)).queryByTestId('sample-pass-pip')

describe('the pip on a row of the sound list', () => {
  it('stands right after the kind of a sound whose strokes can be played a way, and the row says what it is', () => {
    show({ mode: 'samples', tab: 'factory' })
    const pip = pipOf(moving.name)
    expect(pip).not.toBeNull()
    expect(pip?.getAttribute('aria-hidden')).toBe('true')
    expect(pip?.previousElementSibling?.classList.contains('lm-sound-icon')).toBe(true)
    expect(pip?.nextElementSibling?.textContent).toBe(moving.name)
    expect(resolveInfo(rowOf(moving.name))!.text).toContain(PASS_PIP_WORDS)
  })

  it('is on a drone of one held note: a way lends it a chord to play', () => {
    show({ mode: 'samples', tab: 'factory' })
    expect(pipOf(drone.name)).not.toBeNull()
    expect(resolveInfo(rowOf(drone.name))!.text).toContain(PASS_PIP_WORDS)
  })

  it('is not on a sound no way has anything to play on, and that row says what it said', () => {
    show({ mode: 'samples', tab: 'factory' })
    expect(pipOf(still.name)).toBeNull()
    expect(resolveInfo(rowOf(still.name))!.text).not.toMatch(/pip/)
  })

  it('is not on a file: a recording has nothing to play another way', () => {
    show({ mode: 'samples', tab: 'library' })
    expect(pipOf(FILE.name)).toBeNull()
    expect(resolveInfo(rowOf(FILE.name))!.text).not.toMatch(/pip/)
  })

  it('leaves every control of the list described', () => {
    const { container } = show({ mode: 'samples', tab: 'factory' })
    expect(undescribedControls(container)).toEqual([])
  })
})
