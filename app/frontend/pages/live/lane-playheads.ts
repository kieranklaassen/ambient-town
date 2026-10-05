// A playhead per sound.
//
// With a realign set (`audio/realign.ts`) each sound's lane loops at a length
// of its own, so where the main playhead is says nothing about where a sound
// is in its lane. Each such sound gets a playhead of its own on the field, in
// its brush colour: its strokes sound as that line crosses them. A lane is
// never shorter than the field, so while a lane is in the blank tape after
// the field's end its playhead is off the field and is not drawn.

import { inTheMix } from '@/audio/arrangement-score'

import { LOOP_LENGTH_SEC } from './timeline-model'

/** What a lane's playhead needs to know of a sound. */
export interface LaneSound {
  sampleId: number
  strokes: number
  /** The strokes on its own track, with those of sounds merged into it: none for a sound merged into another, whose lane is that one's. */
  carries?: number
  /** How long the sound's lane is, in seconds. */
  laneSec: number
}

/** Where one sound's lane is, on the field. */
export interface LanePlayhead {
  sampleId: number
  /** Brush colour of the sound, 1 … 6. */
  colour: number
  positionSec: number
}

/** Where a lane `laneSec` long is, `elapsedSec` after the lanes started together. */
export function lanePositionSec(laneSec: number, elapsedSec: number): number {
  if (!(laneSec > 0)) return 0
  const into = elapsedSec % laneSec
  return into < 0 ? into + laneSec : into
}

/**
 * The playheads to draw beside the main one: one for each painted sound
 * whose lane has a length of its own and is on the field just now.
 */
export function lanePlayheads(
  sounds: readonly LaneSound[],
  colours: ReadonlyMap<number, number>,
  elapsedSec: number,
): LanePlayhead[] {
  const heads: LanePlayhead[] = []
  for (const sound of sounds) {
    if (!inTheMix(sound) || sound.laneSec === LOOP_LENGTH_SEC) continue
    const positionSec = lanePositionSec(sound.laneSec, elapsedSec)
    if (positionSec >= LOOP_LENGTH_SEC) continue
    heads.push({ sampleId: sound.sampleId, colour: colours.get(sound.sampleId) ?? 1, positionSec })
  }
  return heads
}
