// @vitest-environment jsdom
//
// The tempo a stroke says. A stroke of a sound with a tempo found in its
// audio has it as a tag, and its Info text says what the tag is. A stroke of
// a sound that keeps time (a drum loop, a pulse) has none: that sound is at
// the tempo of the piece whatever that is, and nothing on the page says the
// piece's tempo (time-text.ts).
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import type { SoundAnalysis } from '@kieranklaassen/live-mix'
import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, render } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES, variantSampleId } from '@/audio/factory-sounds'
import TimelineClip from '@/pages/live/timeline-clip'
import { ROW_PX, createSampleRegion } from '@/pages/live/timeline-model'

afterEach(cleanup)

/** What the page reads in a loop of beats at 96. */
const FOUND: SoundAnalysis = {
  kind: 'beat',
  onsetsSec: [0, 0.625, 1.25, 1.875],
  tempo: { bpm: 95.9, confidence: 0.9, beatSec: 0.625 },
  loop: true,
}

const TIMED = FACTORY_SAMPLES.find((sample) => sample.sound.bpm !== undefined)!
const PLAIN = FACTORY_SAMPLES.find((sample) => sample.sound.bpm === undefined)!

function stroke(sampleId: number, analysis: SoundAnalysis | null = FOUND): HTMLElement {
  const region = createSampleRegion({ sampleId, name: 'Loop', url: '/u', startSec: 0, durationSec: 10, row: 2, sourceDurationSec: 2.5 })
  const { container } = render(
    <TimelineClip
      clip={region}
      fades={region}
      crossfade={false}
      peaks={null}
      analysis={analysis}
      brush={1}
      pxPerSec={20}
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

describe('the tempo a stroke says', () => {
  it('is the one found in its sound, with what the tag means in its Info text', () => {
    for (const sampleId of [42, PLAIN.id]) {
      const there = stroke(sampleId)
      expect(there.textContent).toContain('96 bpm')
      expect(resolveInfo(there)?.text).toContain('96 bpm is the tempo found in its sound.')
      cleanup()
    }
  })

  it('is left out where none was found', () => {
    const there = stroke(42, { ...FOUND, tempo: null })
    expect(there.textContent).not.toContain('bpm')
    expect(resolveInfo(there)?.text ?? '').not.toContain('bpm')
  })

  it('is left out for a sound that keeps time, and for a variant of one', () => {
    for (const sampleId of [TIMED.id, variantSampleId(TIMED.sound, 7, { touch: 25 })]) {
      const there = stroke(sampleId)
      expect(there.textContent).not.toContain('bpm')
      expect(resolveInfo(there)?.text ?? '').not.toContain('bpm')
      cleanup()
    }
  })
})
