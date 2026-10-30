// Two strokes of recordings as the field draws them (`TimelineClip`): a take
// as it is laid, and one with everything a stroke can carry that has nothing
// to do with passes. `field-stroke-as-it-was.ts` holds the markup each
// rendered to before a stroke showed its passes.

import type { ComponentProps } from 'react'

import type TimelineClip from '@/pages/live/timeline-clip'
import { ROW_PX, createSampleRegion } from '@/pages/live/timeline-model'

const peaks = {
  min: Float32Array.from({ length: 48 }, (_, index) => -Math.abs(Math.sin(index / 4))),
  max: Float32Array.from({ length: 48 }, (_, index) => Math.abs(Math.sin(index / 4))),
}

const nothing = () => {}
const handlers = { onPointerDown: nothing, onPointerMove: nothing, onPointerUp: nothing, onDoubleClick: nothing }

export const FIELD_STROKES_AS_THEY_WERE: Record<'take' | 'dressed', ComponentProps<typeof TimelineClip>> = {
  take: {
    clip: createSampleRegion({ id: 'take', sampleId: 7, name: 'Take 1', url: 'blob:take', startSec: 2, durationSec: 4, row: 3, sourceDurationSec: 6 }),
    fades: { fadeInSec: 0, fadeOutSec: 0 },
    crossfade: false,
    peaks,
    analysis: null,
    brush: 2,
    pxPerSec: 25,
    rowPx: ROW_PX,
    selected: false,
    cursor: 'default',
    ...handlers,
  },
  dressed: {
    clip: {
      ...createSampleRegion({ id: 'dressed', sampleId: 9, name: 'Rain', url: 'blob:rain', startSec: 1, durationSec: 10, row: 1, sourceDurationSec: 4 }),
      reversed: true,
      gainDb: -3,
      chance: 0.5,
      automation: [
        [0, 0.2],
        [1, 0.9],
      ],
    },
    fades: { fadeInSec: 1, fadeOutSec: 0.5 },
    crossfade: true,
    peaks,
    analysis: null,
    brush: 5,
    pxPerSec: 25,
    rowPx: ROW_PX,
    selected: true,
    sitsOut: true,
    cursor: 'grab',
    ...handlers,
  },
}
