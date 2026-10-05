// Layers that sink back, like a tape loop with its feedback turned down: while
// a recording runs on round the loop, every pass that lands lowers the layers
// recorded before it. What was played first is still there some passes later,
// further off each time.
//
// Every take is a sound with a track of its own, so a layer's level is that
// track's fader in the mixer: the fade is seen there, can be pushed back up
// there, and is ramped by the mixer like any fader move, so lowering a layer
// while it plays does not click.

import type { Operation } from '@kieranklaassen/live-mix'

import { brushTrackName } from '@/audio/arrangement-score'

/** How many dB the earlier layers of a recording drop each time a new one lands; 0 leaves them. */
export const LAYER_FADES_DB = [0, 1.5, 3, 6] as const
export type LayerFadeDb = (typeof LAYER_FADES_DB)[number]

/** A fader this far down (−60 dB) is taken the rest of the way: the layer is gone. */
export const LAYER_SILENT_LEVEL = 0.001

export function isLayerFade(value: unknown): value is LayerFadeDb {
  return LAYER_FADES_DB.includes(value as LayerFadeDb)
}

/** A fader level (1 is unity) `db` lower. */
export function fadedLevel(level: number, db: number): number {
  if (!(db > 0)) return level
  const next = level * 10 ** (-db / 20)
  return next < LAYER_SILENT_LEVEL ? 0 : next
}

/**
 * What the fade reads of the arrangement: the mixer level of the channel a
 * sound plays through, null when the sound has no track, and the track that
 * channel is (the sound's own where the arrangement does not say).
 */
export interface LayerLevels {
  soundLevel(sampleId: number): number | null
  soundOwner?(sampleId: number): string | null
}

/**
 * The operations that lower the sounds in `layers` by `db`: one fader move
 * each, to go into the same step as the layer that lands on top of them.
 */
export function layerFadeOps(
  levels: LayerLevels,
  layers: Iterable<number>,
  db: number,
): Operation[] {
  if (!(db > 0)) return []
  const ops: Operation[] = []
  const faded = new Set<string>()
  for (const sampleId of layers) {
    const level = levels.soundLevel(sampleId)
    // No track: the take was deleted while the recording ran on.
    if (level === null || level === 0) continue
    const owner = levels.soundOwner?.(sampleId) ?? brushTrackName(sampleId)
    // Layers merged into one channel share its fader: it drops once for them all.
    if (faded.has(owner)) continue
    faded.add(owner)
    ops.push({ type: 'strip.set', owner, param: 'level', value: fadedLevel(level, db) })
  }
  return ops
}
