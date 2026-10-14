// @vitest-environment jsdom
//
// A stroke on the field shows its passes (pages/live/stroke-pass-marks.ts): pips
// on its lower edge for a sound played from notes, the lit one the pass that
// sounds, the wave of that pass, and the next behind it as a thin line. A
// stroke of a recording is drawn as it always was.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, render, screen } from '@testing-library/react'
import { createElement, type ComponentProps } from 'react'
import { renderToStaticMarkup } from 'react-dom/server'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { createPlayheadStore } from '@/pages/live/playhead-store'
import type { StrokePass } from '@/pages/live/stroke-pass-marks'
import Timeline from '@/pages/live/timeline'
import TimelineClip, { PLAYS_THE_SAME, passesDiffer, strokeNotes } from '@/pages/live/timeline-clip'
import { ROW_PX, createSampleRegion } from '@/pages/live/timeline-model'

import { FIELD_MARKUP_AS_IT_WAS } from './field-stroke-as-it-was'
import { FIELD_STROKES_AS_THEY_WERE } from './field-stroke-as-it-was.states'
import { undescribedControls } from './info-coverage'

// How many times the kit's stroke has been drawn: once for each stroke on the field that was rendered again.
const drawn = vi.hoisted(() => ({ times: 0 }))
vi.mock('@kieranklaassen/live-mix/react', async (importOriginal) => {
  const actual = await importOriginal<typeof import('@kieranklaassen/live-mix/react')>()
  const react = await import('react')
  const Stroke = actual.Stroke
  return {
    ...actual,
    Stroke: react.forwardRef<HTMLDivElement, ComponentProps<typeof Stroke>>((props, ref) => {
      drawn.times += 1
      return react.createElement(Stroke, { ...props, ref })
    }),
  }
})

const PANE_PX = 800

beforeEach(() => {
  drawn.times = 0
  vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(PANE_PX)
  vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(24 * ROW_PX)
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

/** A wave that is not another's: `lean` says where it is loudest. */
const wave = (lean: number) => ({
  min: Float32Array.from({ length: 64 }, (_, index) => -Math.abs(Math.sin(index / (3 + lean)))),
  max: Float32Array.from({ length: 64 }, (_, index) => Math.abs(Math.sin(index / (3 + lean)))),
})
const OWN = wave(0)
const FIRST = wave(1)
const SOUNDING = wave(2)
const NEXT = wave(3)

// A stroke of sound 1, 100 px long and two rows high, whose first turn is audio 10, and on this pass sounds audio
// 11 with audio 12 next. The field is told that much and no more: which sound is which is the page's to say.
const PAD = createSampleRegion({ id: 'pad', sampleId: 1, name: 'Pad', startSec: 2, durationSec: 4, row: 3, sourceDurationSec: 8 })
const TAKE = createSampleRegion({ id: 'take', sampleId: 2, name: 'Take', startSec: 10, durationSec: 4, row: 3, sourceDurationSec: 8 })
const ON_SECOND: StrokePass = { count: 3, on: 1, next: 2, audio: 11, nextAudio: 12 }

type Props = ComponentProps<typeof Timeline>
const info = (peaks: ReturnType<typeof wave> | null) => ({ peaks, analysis: null, durationSec: 8 })

function timeline(overrides: Partial<Props> = {}) {
  const props: Props = {
    regions: [PAD, TAKE],
    clipFades: new Map(),
    sampleInfo: new Map([
      [1, info(OWN)],
      [2, info(OWN)],
      [11, info(SOUNDING)],
      [12, info(NEXT)],
    ]),
    brushColours: new Map(),
    tool: 'select',
    brush: null,
    selectedId: null,
    depth: 1,
    playhead: createPlayheadStore(),
    startSec: 0,
    onSeek: vi.fn(),
    zoom: 1,
    onZoomChange: vi.fn(),
    follow: false,
    playing: false,
    onFollowHold: vi.fn(),
    onDropSample: vi.fn(),
    onClipAdd: vi.fn(),
    onClipChange: vi.fn(),
    onClipRemove: vi.fn(),
    onErase: vi.fn(),
    onGestureStart: vi.fn(),
    onGestureEnd: vi.fn(),
    onSelect: vi.fn(),
    onPaintStart: vi.fn(),
    onPaintEnd: vi.fn(),
    strokePasses: new Map([['pad', ON_SECOND]]),
    ...overrides,
  }
  const view = render(<Timeline {...props} />)
  return { ...view, again: (next: Partial<Props>) => view.rerender(<Timeline {...props} {...next} />) }
}

const stroke = (id: string) => screen.getAllByTestId('timeline-clip').find((each) => each.dataset.region === id)!
const pips = (id: string) => [...stroke(id).querySelectorAll('.lm-stroke__pip')].map((pip) => pip.classList.contains('lm-stroke__pip--lit'))
const path = (id: string, layer: string) => stroke(id).querySelector(`.lm-stroke__${layer}`)?.getAttribute('d') ?? null

describe('a stroke on the field and its passes', () => {
  it('draws a pip for each different pass with the sounding one lit, and the wave of the audio that sounds', () => {
    timeline()
    expect(pips('pad')).toEqual([false, true, false])
    expect(stroke('pad').dataset.passes).toBe('3')
    expect(stroke('pad').dataset.pass).toBe('2')
    const sounding = path('pad', 'wave')
    cleanup()
    // The wave is the one a stroke of that audio alone would draw, and not its sound's own.
    timeline({ strokePasses: undefined, sampleInfo: new Map([[1, info(SOUNDING)], [2, info(OWN)]]) })
    expect(path('pad', 'wave')).toBe(sounding)
    cleanup()
    timeline({ strokePasses: undefined })
    expect(path('pad', 'wave')).not.toBe(sounding)
  })

  it('draws the next different pass behind the wave: a line that is the wave of that audio', () => {
    timeline()
    const line = path('pad', 'next')
    expect(line).not.toBeNull()
    expect(stroke('pad').querySelector('.lm-stroke__svg')?.firstElementChild?.classList.contains('lm-stroke__next')).toBe(true)
    cleanup()
    timeline({ strokePasses: undefined, sampleInfo: new Map([[1, info(NEXT)], [2, info(OWN)]]) })
    expect(path('pad', 'wave')).toBe(line)
  })

  it('before any turn’s audio is read, draws its sound’s own wave, its pips, and no line', () => {
    const view = timeline({ sampleInfo: new Map([[1, info(OWN)], [2, info(OWN)]]) })
    expect(pips('pad')).toEqual([false, true, false])
    expect(path('pad', 'next')).toBeNull()
    const own = path('take', 'wave')
    expect(path('pad', 'wave')).toBe(own)
    // The audio it starts on is read: that wave stands in for the sounding one until it is read too.
    view.again({ sampleInfo: new Map([[1, info(OWN)], [2, info(OWN)], [10, info(FIRST)]]), regions: [{ ...PAD, variant: 10 }, TAKE] })
    expect(path('pad', 'wave')).not.toBe(own)
    expect(path('pad', 'next')).toBeNull()
    // The next's audio is read: the line is there on the next render.
    view.again({ sampleInfo: new Map([[1, info(OWN)], [2, info(OWN)], [12, info(NEXT)]]) })
    expect(path('pad', 'next')).not.toBeNull()
  })

  it('draws one lit pip and no line on a stroke that plays the same every pass', () => {
    timeline({ strokePasses: new Map([['pad', { count: 1, on: 0, next: null, audio: 1, nextAudio: null }]]) })
    expect(pips('pad')).toEqual([true])
    expect(path('pad', 'next')).toBeNull()
    expect(stroke('pad').dataset.passes).toBe('1')
    expect(stroke('pad').dataset.pass).toBeUndefined()
  })

  it('leaves a stroke of a recording with no pips, no line and no word of passes', () => {
    timeline()
    expect(pips('take')).toEqual([])
    expect(path('take', 'next')).toBeNull()
    expect(stroke('take').dataset.passes).toBeUndefined()
    expect(resolveInfo(stroke('take'))!.text).not.toMatch(/pip|pass/)
  })

  it.each(Object.keys(FIELD_STROKES_AS_THEY_WERE) as (keyof typeof FIELD_STROKES_AS_THEY_WERE)[])(
    'draws a %s stroke of a recording as the markup it always was',
    (state) => {
      expect(renderToStaticMarkup(createElement(TimelineClip, FIELD_STROKES_AS_THEY_WERE[state]))).toBe(FIELD_MARKUP_AS_IT_WAS[state])
    },
  )

  it('draws a stroke again when its pass changes, and not when the pass moves on and leaves it on its turn', () => {
    const view = timeline()
    const before = drawn.times
    // The lane's pass moved on: the page hands over what each stroke shows anew, and this one shows the same.
    view.again({ strokePasses: new Map([['pad', { ...ON_SECOND }]]) })
    expect(drawn.times).toBe(before)
    // Its turn came: only the stroke that takes turns is drawn again.
    view.again({ strokePasses: new Map([['pad', { ...ON_SECOND, on: 2, next: 0 }]]) })
    expect(drawn.times).toBe(before + 1)
    expect(pips('pad')).toEqual([false, false, true])
  })

  it('describes every control of a field with all three kinds of stroke', () => {
    const same = createSampleRegion({ id: 'same', sampleId: 3, name: 'Bowl', startSec: 18, durationSec: 4, row: 3, sourceDurationSec: 8 })
    const { container } = timeline({
      regions: [PAD, TAKE, same],
      strokePasses: new Map<string, StrokePass>([
        ['pad', ON_SECOND],
        ['same', { count: 1, on: 0, next: null, audio: 3, nextAudio: null }],
      ]),
    })
    expect(undescribedControls(container)).toEqual([])
    expect(resolveInfo(stroke('same'))!.text).toContain(PLAYS_THE_SAME)
    expect(resolveInfo(stroke('pad'))!.text).toContain(passesDiffer(3))
  })
})

describe('what a stroke says of its passes in the info view', () => {
  const take = createSampleRegion({ sampleId: 2, name: 'Take', startSec: 0 })

  it('says nothing for a recording, one sentence for a sound that plays the same, and the count where they differ', () => {
    expect(strokeNotes(take)).toBe('')
    expect(strokeNotes(take, { passes: 1 })).toBe(PLAYS_THE_SAME)
    expect(strokeNotes(take, { passes: 3 })).toBe('It has 3 different passes: the lit pip is the one sounding, the thin line the next.')
    // Beside its other notes it is one more sentence, and they are what they were.
    const muted = { ...take, muted: true, reversed: true }
    expect(strokeNotes(muted, { passes: 3 })).toBe(`${strokeNotes(muted)} ${passesDiffer(3)}`)
  })

  it('keeps each to a sentence short enough to read beside the rest of a stroke’s entry', () => {
    expect(PLAYS_THE_SAME.length).toBeLessThanOrEqual(40)
    expect(PLAYS_THE_SAME.match(/[.!?]/g)).toHaveLength(1)
    for (const count of [2, 8, 64]) {
      expect(passesDiffer(count).length).toBeLessThanOrEqual(100)
      expect(passesDiffer(count).match(/[.!?]/g)).toHaveLength(1)
    }
  })
})
