// Maps the paint field's strokes (with their overlap-derived fades) to what
// the engine plays: per sample, the clips of its track and the automation of
// its level. Pure, so the scheduling contract is provable without audio: what
// the field draws is exactly what the tracks play.

import type { Breakpoint, Clip } from '@kieranklaassen/live-mix'

import {
  clipEndSec,
  isClipLooping,
  strokeGainDb,
  type ClipFades,
} from './timeline-clips'
import type { AutomationPoint, SampleRegion } from './timeline-model'

/** The level an automation value of 0 stands for; the utility device treats it as silence. */
export const AUTOMATION_FLOOR_DB = -60
/** The dB an automation line spans below unity, so halfway down the stroke is −20 dB. */
export const AUTOMATION_RANGE_DB = 40
/** How long the level takes to return to unity after an automated stroke ends. */
export const AUTOMATION_RELEASE_SEC = 0.02

export function sampleSourceId(sampleId: number): string {
  return String(sampleId)
}

export function regionToClip(region: SampleRegion, fades: ClipFades = region): Clip {
  const clip: Clip = {
    id: region.id,
    sourceId: sampleSourceId(region.sampleId),
    startSec: region.startSec,
    offsetSec: region.offsetSec,
    durationSec: region.durationSec,
    fadeInSec: fades.fadeInSec,
    fadeOutSec: fades.fadeOutSec,
    fadeCurve: 'linear',
    gainDb: strokeGainDb(region.rows),
  }
  if (isClipLooping(region)) clip.loop = true
  return clip
}

/** Every sounding stroke as a clip; muted strokes are left out. */
export function regionsToClips(
  regions: readonly SampleRegion[],
  clipFades: ReadonlyMap<string, ClipFades>,
): Clip[] {
  return regions
    .filter((region) => !region.muted)
    .map((region) => regionToClip(region, clipFades.get(region.id)))
}

/** An automation value (0..1) in dB: unity at the top, silence at the bottom. */
export function automationDb(value: number): number {
  if (value <= 0) return AUTOMATION_FLOOR_DB
  return (Math.min(1, value) - 1) * AUTOMATION_RANGE_DB
}

/**
 * The level lane of one sample's track: each automated stroke's line placed at
 * its seconds, returning to unity when the stroke ends. Strokes without
 * automation add nothing, so an empty result leaves the track at unity.
 */
export function automationBreakpoints(regions: readonly SampleRegion[]): Breakpoint[] {
  const breakpoints: Breakpoint[] = []
  const automated = regions
    .filter((region) => !region.muted && region.automation.length > 0)
    .sort((a, b) => a.startSec - b.startSec)
  // A lane reads its first breakpoint's value before it, so without this the
  // strokes ahead of the first automated one would play at that stroke's level.
  if (automated.length > 0 && automated[0].startSec > 0) {
    breakpoints.push({ timeSec: 0, value: 0, curve: 'step' })
  }
  for (const region of automated) {
    const at = ([t]: AutomationPoint): number => region.startSec + t * region.durationSec
    const points = region.automation
    const first = points[0]
    const last = points[points.length - 1]
    // Hold unity up to the stroke, then enter at the line's first level.
    breakpoints.push({ timeSec: region.startSec, value: automationDb(first[1]), curve: 'linear' })
    for (const point of points) {
      breakpoints.push({ timeSec: at(point), value: automationDb(point[1]), curve: 'linear' })
    }
    const end = clipEndSec(region)
    breakpoints.push({ timeSec: end, value: automationDb(last[1]), curve: 'linear' })
    breakpoints.push({ timeSec: end + AUTOMATION_RELEASE_SEC, value: 0, curve: 'step' })
  }
  return breakpoints
}

export interface SampleArrangement {
  sampleId: number
  clips: Clip[]
  automation: Breakpoint[]
}

/** The arrangement split per sample, in the order the samples first appear. */
export function arrangeBySample(
  regions: readonly SampleRegion[],
  clipFades: ReadonlyMap<string, ClipFades>,
): SampleArrangement[] {
  const bySample = new Map<number, SampleRegion[]>()
  for (const region of regions) {
    const list = bySample.get(region.sampleId)
    if (list) list.push(region)
    else bySample.set(region.sampleId, [region])
  }
  return [...bySample].map(([sampleId, list]) => ({
    sampleId,
    clips: regionsToClips(list, clipFades),
    automation: automationBreakpoints(list),
  }))
}
