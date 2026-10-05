// Which strokes an edit changed in a way their sounding voices cannot follow.
//
// While the timeline plays, the library keeps a voice sounding through an
// edit as long as its clip stays where it is, and moves its level, pan,
// low-pass and room send with it. Everything else about a clip is fixed when
// its voice starts: where it sits, how long it is, the part of the sound it
// plays, its fades, its direction, whether it sounds on this pass at all,
// and whether it has a place at all: a voice started with only a level
// (Depth at 0) follows its level and nothing else. A stroke changed in one
// of those has to be entered afresh to be heard as it now is
// (`Scheduler.rejoin`). This keeps the last shape seen of every stroke and
// names the ones that differ.

import { isPlacedClip, type Clip, type Score } from '@kieranklaassen/live-mix'

import { brushTracksOf } from './arrangement-score'

/** The parts of a clip its voice is started with, as one comparable value. */
export function clipShape(clip: Clip): string {
  return JSON.stringify([
    clip.sourceId,
    clip.startSec,
    clip.durationSec,
    clip.offsetSec,
    clip.fadeInSec,
    clip.fadeOutSec,
    clip.fadeCurve,
    clip.loop ?? false,
    clip.loopStartSec ?? null,
    clip.loopEndSec ?? null,
    clip.reversed ?? false,
    clip.muted ?? false,
    // Left to chance: the pass it is in may be one it now sits out, or joins.
    clip.chance ?? 1,
    // A voice started without a place has no panner, low-pass or room send to move.
    isPlacedClip(clip),
  ])
}

export interface EditedStroke {
  clipId: string
  sampleId: number
}

export class StrokeEdits {
  private shapes = new Map<string, string>()

  constructor(score: Score) {
    this.changed(score)
  }

  /** The strokes that are new or differently shaped since this was last asked, and takes `score` as seen. */
  changed(score: Score): EditedStroke[] {
    const shapes = new Map<string, string>()
    const edited: EditedStroke[] = []
    for (const { sampleId, track } of brushTracksOf(score)) {
      for (const clip of track.clips) {
        const shape = clipShape(clip)
        shapes.set(clip.id, shape)
        if (this.shapes.get(clip.id) !== shape) edited.push({ clipId: clip.id, sampleId })
      }
    }
    this.shapes = shapes
    return edited
  }
}
