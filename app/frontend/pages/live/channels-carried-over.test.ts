import type { ChannelStrip } from '@kieranklaassen/live-mix'
import { describe, expect, it } from 'vitest'

import { channelsCarriedOver } from './channels-carried-over'
import type { MixChannel } from './mixer'

const strip = {} as ChannelStrip

const channel = (sampleId: number, more: Partial<MixChannel> = {}): MixChannel => ({
  sampleId,
  name: `Sound ${sampleId}`,
  colour: 1,
  kind: null,
  strokes: 2,
  strip,
  pinned: 1,
  behind: false,
  merged: [],
  ...more,
})

describe('channelsCarriedOver', () => {
  it('hands on a channel that reads as it did as the object it was', () => {
    const before = [channel(1), channel(2, { merged: [{ sampleId: 3, name: 'Third', colour: 2, strokes: 1 }] })]
    const after = channelsCarriedOver(before, [
      channel(2, { merged: [{ sampleId: 3, name: 'Third', colour: 2, strokes: 1 }] }),
      channel(1),
    ])
    expect(after[0]).toBe(before[1])
    expect(after[1]).toBe(before[0])
  })

  it('takes the new object of a channel that reads otherwise', () => {
    const merged = { sampleId: 3, name: 'Third', colour: 2, strokes: 1 }
    const before = [channel(1, { merged: [merged] })]
    for (const more of [
      { strokes: 3 },
      { strip: {} as ChannelStrip },
      { behind: true },
      { merged: [] },
      { merged: undefined },
      { merged: [{ ...merged, strokes: 2 }] },
      { merged: [{ ...merged, sampleId: 4 }] },
    ] satisfies Partial<MixChannel>[]) {
      const now = channel(1, { merged: [merged], ...more })
      expect(channelsCarriedOver(before, [now])[0]).toBe(now)
    }
  })

  it('drops a channel that left, and takes one that came', () => {
    const before = [channel(1), channel(2)]
    const came = channel(4)
    expect(channelsCarriedOver(before, [channel(2), came])).toEqual([before[1], came])
    expect(channelsCarriedOver([], [came])).toEqual([came])
  })
})
