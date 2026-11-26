import { shallowEqual } from '@kieranklaassen/live-mix/react'

import type { MixChannel } from './mixer'

/** The same list, with each channel the list before already held, and that reads as it did, as the object it was. */
export function channelsCarriedOver(before: readonly MixChannel[], channels: MixChannel[]): MixChannel[] {
  if (before.length === 0) return channels
  const held = new Map(before.map((channel) => [channel.sampleId, channel]))
  return channels.map((channel) => {
    const same = held.get(channel.sampleId)
    return same && sameChannel(same, channel) ? same : channel
  })
}

function sameChannel(a: MixChannel, b: MixChannel): boolean {
  const { merged: mergedA = [], ...restA } = a
  const { merged: mergedB = [], ...restB } = b
  return (
    shallowEqual(restA, restB) &&
    mergedA.length === mergedB.length &&
    mergedA.every((sound, index) => shallowEqual(sound, mergedB[index]))
  )
}
