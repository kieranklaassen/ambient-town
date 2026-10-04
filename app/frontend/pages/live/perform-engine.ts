// What a performance plays on, made from the app's engine: the strip each
// track of the set rides, what the Space and Tone dials move, and where cues
// sound. `perform.ts` knows none of this, so its rig can be made and tested
// with no engine at all.

import { SYNTH_TRACK, brushSampleId } from '@/audio/arrangement-score'
import type { LiveEngine } from '@/audio/live-engine'

import { SPACE_DIAL, TONE_DIAL, type RigEngine } from './perform'

export function rigEngineOf(live: LiveEngine): RigEngine {
  return {
    engine: live.engine,
    strip: (track) => {
      if (track === SYNTH_TRACK) return live.synth.strip
      const sampleId = brushSampleId(track)
      // A sound has its track a moment after it is first used: until then there is nothing to ride.
      return sampleId === null ? null : (live.brushTrack(sampleId)?.track.strip ?? null)
    },
    host: (id, value, glide) => {
      if (id === SPACE_DIAL) live.setPerformSpace(value, glide)
      else if (id === TONE_DIAL) live.toneStage.set(value, glide)
    },
    // With the painted sounds: a cue has their level and effects, and goes through the master's.
    cueDestination: live.clips.input,
  }
}
