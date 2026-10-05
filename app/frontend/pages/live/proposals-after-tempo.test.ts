// A ghost kept after the tempo was raised. The piece is not made shorter here (set_length is never
// called): a stroke painted before a faster tempo keeps its whole length and rings past the end
// (`Arrangement.setTempo`, and set_tempo's own description), and a ghost of the very same stroke, kept
// after the change, is that stroke too: not cut at the end, and with its fade out.

import { afterEach, describe, expect, it } from 'vitest'

import { DEFAULT_BARS, DEFAULT_BPM, LOOP_LENGTH_SEC, setFieldBars, setFieldTempo } from '@/audio/tempo'

import { Arrangement } from './arrangement'
import { Proposals } from './proposals'
import { createSampleRegion, type SampleRegion } from './timeline-model'

function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 7, name: 'Glass pad', url: '/pad.wav', startSec: 28, row: 2, rows: 2, sourceDurationSec: 8 }),
    durationSec: 4,
    fadeOutSec: 1,
    ...overrides,
  }
}

afterEach(() => {
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('a ghost kept after the tempo was raised (the piece was not made shorter)', () => {
  it('is the stroke a painted one in its place is', () => {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ id: 'painted' })], 'Paint')
    const proposals = new Proposals()
    const [ghost] = proposals.propose([{ stroke: stroke({ id: 'ghost', row: 6 }), note: null }], 'Claude Code')

    // As the page's changeTempo does (pages/live/index.tsx): the arrangement, then the ghosts.
    arrangement.setTempo(240)
    proposals.tempoChanged(120, 240)
    expect(LOOP_LENGTH_SEC).toBe(16)

    // The painted stroke stays whole and rings past the end, by design.
    const painted = arrangement.strokes.find((entry) => entry.id === 'painted')!
    expect(painted).toMatchObject({ startSec: 14, durationSec: 4, fadeOutSec: 1 })

    // The ghost waits whole.
    expect(proposals.snapshot.waiting[0].stroke).toMatchObject({ startSec: 14, durationSec: 4, fadeOutSec: 1 })

    // And is kept whole.
    const [kept] = proposals.keep([ghost.id], 'person', LOOP_LENGTH_SEC)
    expect(kept.stroke).toMatchObject({ startSec: 14, durationSec: 4, fadeOutSec: 1 })
  })

  it('is whole again when a Link session tempo that wobbled up comes back', () => {
    const proposals = new Proposals()
    const [ghost] = proposals.propose([{ stroke: stroke({ id: 'ghost' }), note: null }], 'Claude Code')
    const arrangement = new Arrangement()
    arrangement.setTempo(121)
    proposals.tempoChanged(120, 121)
    const [kept] = proposals.keep([ghost.id], 'person', LOOP_LENGTH_SEC)
    // 4 s from beat 56 of 64 at 121 bpm runs 0.033 s over the end: still the stroke that was proposed.
    expect(kept.stroke.durationSec).toBe(4)
    expect(kept.stroke.fadeOutSec).toBe(1)
  })

  it('keeps the fade out of a ghost that ends on the end of the piece when the tempo went up by a hundredth', () => {
    const proposals = new Proposals()
    // 28 s to 32 s, the last two bars, fading out over its last 2 s: "a swell out of the end".
    const [ghost] = proposals.propose([{ stroke: stroke({ id: 'ghost', fadeOutSec: 2 }), note: null }], 'Claude Code')
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ id: 'painted', row: 6, fadeOutSec: 2 })], 'Paint')
    arrangement.setTempo(120.01)
    proposals.tempoChanged(120, 120.01)
    // The painted twin: whole, with its fade.
    expect(arrangement.strokes[0]).toMatchObject({ durationSec: 4, fadeOutSec: 2 })
    const [kept] = proposals.keep([ghost.id], 'person', LOOP_LENGTH_SEC)
    // Over the end by a third of a millisecond: its 2 s fade out is still its own.
    expect(kept.stroke.fadeOutSec).toBe(2)
  })
})
