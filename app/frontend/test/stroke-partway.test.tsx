// @vitest-environment jsdom
//
// A stroke that begins partway into a repeat of its sound: the piece after a
// cut inside a repeat (`splitClip`, `phaseSec`). It is drawn as it plays: the
// seams stand where the sound comes round, and the stroke names itself as one
// that repeats, though it may be shorter than its sound.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, render } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import TimelineClip, { strokeNotes } from '@/pages/live/timeline-clip'
import { splitClip } from '@/pages/live/timeline-clips'
import { ROW_PX, createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'

afterEach(cleanup)

const PX_PER_SEC = 20

function drawn(clip: SampleRegion): HTMLElement {
  const { container } = render(
    <TimelineClip
      clip={clip}
      fades={clip}
      crossfade={false}
      peaks={null}
      analysis={null}
      brush={1}
      pxPerSec={PX_PER_SEC}
      rowPx={ROW_PX}
      selected={false}
      cursor="default"
      onPointerDown={() => {}}
      onPointerMove={() => {}}
      onPointerUp={() => {}}
      onDoubleClick={() => {}}
    />,
  )
  return container.firstElementChild as HTMLElement
}

/** Where each seam stands, in seconds from the stroke's start. */
function seamsSec(there: HTMLElement): number[] {
  return [...there.querySelectorAll('.lm-stroke__seam-line')].map((line) => {
    const x = Number(/^M([\d.]+)/.exec(line.getAttribute('d') ?? '')?.[1])
    return Math.round(((x - 0.5) / PX_PER_SEC) * 1000) / 1000
  })
}

describe('a stroke that begins partway into a repeat', () => {
  // 4..20 s of a 5 s sound: it comes round at 9, 14 and 19 s.
  const whole: SampleRegion = {
    ...createSampleRegion({ sampleId: 42, name: 'Loop', url: '/u', startSec: 4, row: 2, sourceDurationSec: 5 }),
    durationSec: 16,
  }

  it('has its seams where the whole stroke had them, on either side of a cut inside a repeat', () => {
    expect(seamsSec(drawn(whole))).toEqual([5, 10, 15])
    cleanup()
    // Cut at 11 s, 2 s into the second repeat.
    const [first, second] = splitClip(whole, 11)
    expect(seamsSec(drawn(first))).toEqual([5])
    cleanup()
    // The second begins at 11 s: the sound comes round at 14 and 19 s, 3 and 8 s into it.
    expect(second.phaseSec).toBe(2)
    expect(seamsSec(drawn(second))).toEqual([3, 8])
  })

  it('is drawn as one that repeats where it is shorter than its sound and still comes round', () => {
    const [, second] = splitClip(whole, 11)
    // 11..15 s: 3 s to the end of the sound, and 1 s from its top.
    const short = { ...second, durationSec: 4 }
    const there = drawn(short)
    expect(seamsSec(there)).toEqual([3])
    expect(there.querySelector('.lm-stroke__repeat')).not.toBeNull()
    cleanup()
    // One of that length from the top of the sound does not repeat, and has no seam.
    const plain = drawn({ ...whole, durationSec: 4 })
    expect(seamsSec(plain)).toEqual([])
    expect(plain.querySelector('.lm-stroke__repeat')).toBeNull()
  })

  it('says in its Info text that it begins partway and comes round, where a whole one says it is longer than its sound', () => {
    const [first, second] = splitClip(whole, 11)
    expect(strokeNotes(whole)).toBe('It is longer than its sound, so it repeats it.')
    expect(strokeNotes(first)).toBe('It is longer than its sound, so it repeats it.')
    expect(strokeNotes(second)).toBe('It begins partway into a repeat of its sound, where a cut fell, and comes round to the top of it.')
    expect(resolveInfo(drawn(second))?.text).toContain('It begins partway into a repeat of its sound')
    // Shorter than its sound it says the same, and not that it is longer.
    expect(strokeNotes({ ...second, durationSec: 4 })).not.toContain('longer than its sound')
  })
})
