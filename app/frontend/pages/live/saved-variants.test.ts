import { describe, expect, it } from 'vitest'

import { parseScore, serializeScore, type Score, type ScoreAudioTrack } from '@kieranklaassen/live-mix'

import { FACTORY_SAMPLES, variantSampleId } from '@/audio/factory-sounds'
import { Arrangement } from './arrangement'
import { withVariantsHeld, withVariantsSaved } from './saved-variants'
import { createSampleRegion } from './timeline-model'

const bank = FACTORY_SAMPLES[0]
const variant = variantSampleId(bank.sound, 471, { chords: 10, touch: 25 })

/** A piece as the document holds it: two strokes of one factory sound, the second on a variant unless told otherwise. */
function held(variants: (number | undefined)[] = [undefined, variant]): Score {
  const arrangement = new Arrangement()
  arrangement.ensureSound({ sampleId: bank.id, name: bank.name, url: bank.url })
  arrangement.commit(
    variants.map((each, n) => ({
      ...createSampleRegion({ sampleId: bank.id, name: bank.name, url: bank.url, startSec: n * 8, sourceDurationSec: bank.sound.durationSec }),
      id: `stroke-${n}`,
      ...(each === undefined ? {} : { variant: each }),
    })),
    'Paint',
  )
  return arrangement.score
}

const lane = (score: Score) => score.tracks.find((track): track is ScoreAudioTrack => track.id === `brush-${bank.id}`)!

describe('how a variant is written into a saved piece', () => {
  it('hands back the piece itself when no stroke plays a variant, written or read', () => {
    const score = held([undefined, undefined])
    expect(withVariantsSaved(score)).toBe(score)
    expect(withVariantsHeld(score)).toBe(score)
    // And a piece that is already as it is held, with a variant in it.
    const varied = held()
    expect(withVariantsHeld(varied)).toBe(varied)
  })

  it('writes the clip on its sound and reads it back onto the variant, leaving every other track as it was', () => {
    const score = held()
    const saved = withVariantsSaved(score)
    expect(saved.sources.map((source) => source.id)).toEqual([String(bank.id)])
    expect(lane(saved).clips.map((clip) => clip.sourceId)).toEqual([String(bank.id), String(bank.id)])
    for (const [index, track] of score.tracks.entries()) {
      if (track.id !== lane(score).id) expect(saved.tracks[index]).toBe(track)
    }
    // Through text, as a save goes, and back.
    const read = withVariantsHeld(parseScore(serializeScore(saved)))
    expect(read).toEqual(parseScore(serializeScore(score)))
  })

  it('does not write a source for a variant no stroke plays any more', () => {
    const score = held()
    const unplayed: Score = { ...score, tracks: score.tracks.map((track) => (track.kind === 'audio' ? { ...track, clips: track.clips.slice(0, 1) } : track)) }
    expect(unplayed.sources.map((source) => source.id)).toContain(String(variant))
    const saved = withVariantsSaved(unplayed)
    expect(saved.sources.map((source) => source.id)).toEqual([String(bank.id)])
    expect(saved.tracks).toEqual(unplayed.tracks)
  })

  it('leaves a clip on its variant, with the variant’s source, where the piece has no source for the sound', () => {
    const score = held()
    const soundless: Score = { ...score, sources: score.sources.filter((source) => source.id !== String(bank.id)) }
    expect(withVariantsSaved(soundless)).toBe(soundless)
  })
})
