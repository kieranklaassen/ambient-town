import { describe, expect, it } from 'vitest'

import { parseScore, serializeScore, type Score, type ScoreAudioTrack } from '@kieranklaassen/live-mix'

import { chordMoves } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES, variantOf, variantOnChord, variantSampleId } from '@/audio/factory-sounds'
import { Arrangement } from './arrangement'
import { withVariantsHeld, withVariantsSaved } from './saved-variants'
import { strokeAudioIds, type StrokeChords } from './stroke-chords'
import { createSampleRegion, type SampleRegion } from './timeline-model'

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

describe('how a stroke’s chords are written into a saved piece', () => {
  // A sound with chords to move to, and two of them.
  const wide = FACTORY_SAMPLES.find((each) => chordMoves(each.sound).length >= 2) ?? bank
  const [one, two] = chordMoves(wide.sound)
  const base = variantSampleId(wide.sound, 471, { pattern: 35, touch: 25 })

  /** A piece as the document holds it: one stroke of the sound for each of `strokes`. */
  function piece(strokes: { variant?: number; chords?: StrokeChords }[]): { score: Score; regions: SampleRegion[] } {
    const arrangement = new Arrangement()
    arrangement.ensureSound({ sampleId: wide.id, name: wide.name, url: wide.url })
    const regions = strokes.map((each, n) => ({
      ...createSampleRegion({ sampleId: wide.id, name: wide.name, url: wide.url, startSec: n * 8, sourceDurationSec: wide.sound.durationSec }),
      id: `stroke-${n}`,
      ...each,
    }))
    arrangement.commit(regions, 'Paint')
    return { score: arrangement.score, regions }
  }

  const clipsOf = (score: Score) => score.tracks.find((track): track is ScoreAudioTrack => track.id === `brush-${wide.id}`)!.clips
  const paintOf = (score: Score, n: number) => clipsOf(score)[n].meta?.paint as Record<string, unknown>
  const through = (score: Score) => parseScore(serializeScore(score))

  /** Every id a saved piece names, wherever a reader would meet it. */
  function idsNamed(score: Score): string[] {
    const clips = score.tracks.flatMap((track) => (track.kind === 'audio' ? track.clips : []))
    return [
      ...score.sources.map((source) => source.id),
      ...clips.map((clip) => clip.sourceId),
      ...clips.flatMap((clip) => (typeof (clip.meta?.paint as Record<string, unknown>)?.variant === 'string' ? [(clip.meta?.paint as Record<string, string>).variant] : [])),
    ]
  }

  it('holds a clip that takes turns, with a source for the audio of every chord', () => {
    const chords = { steps: [0, one, two], every: 4 }
    const { score, regions } = piece([{ chords }])
    const audio = strokeAudioIds(regions[0]).map(String)
    expect(audio).toHaveLength(3)
    const [clip] = clipsOf(score)
    expect(clip.sourceId).toBe(String(wide.id))
    expect(clip.turns).toEqual({ sourceIds: audio, every: 4 })
    expect(paintOf(score, 0).chords).toEqual(chords)
    for (const id of audio) expect(score.sources.map((source) => source.id)).toContain(id)
    // Every pass, no word of how long: the engine's own default.
    expect(clipsOf(piece([{ chords: { steps: [0, one], every: 1 } }]).score)[0].turns).toEqual({ sourceIds: audio.slice(0, 2) })
  })

  it('writes the clip on its sound with its chords in its paint: no turns, and no source for a chord', () => {
    const chords = { steps: [0, one, two], every: 4 }
    const { score } = piece([{ chords }, {}])
    const saved = withVariantsSaved(score)
    expect(saved.sources.map((source) => source.id)).toEqual([String(wide.id)])
    expect(clipsOf(saved).map((clip) => clip.sourceId)).toEqual([String(wide.id), String(wide.id)])
    for (const clip of clipsOf(saved)) expect('turns' in clip).toBe(false)
    expect(paintOf(saved, 0).chords).toEqual(chords)
    // It varies by nothing, so its paint names no variant; the stroke beside it is written as it was.
    expect('variant' in paintOf(saved, 0)).toBe(false)
    expect(clipsOf(saved)[1]).toBe(clipsOf(score)[1])
    // Through text, as a save goes, and back: the turns and the sources are made again from the paint.
    expect(withVariantsHeld(through(saved))).toEqual(through(score))
    // A piece that is held already is read as it is.
    expect(withVariantsHeld(score)).toBe(score)
  })

  it('writes a stroke that starts on another chord, or is held on one, on its sound all the same', () => {
    const { score, regions } = piece([{ chords: { steps: [one, 0], every: 2 } }, { chords: { steps: [two], every: 1 } }])
    const [turning, held] = clipsOf(score)
    // Held, each plays the audio of its first chord, and one chord takes no turns.
    expect(turning.sourceId).toBe(String(variantOnChord(wide.id, undefined, one)))
    expect(turning.turns).toEqual({ sourceIds: strokeAudioIds(regions[0]).map(String), every: 2 })
    expect(held.sourceId).toBe(String(variantOnChord(wide.id, undefined, two)))
    expect('turns' in held).toBe(false)
    const saved = withVariantsSaved(score)
    expect(saved.sources.map((source) => source.id)).toEqual([String(wide.id)])
    expect(clipsOf(saved).map((clip) => clip.sourceId)).toEqual([String(wide.id), String(wide.id)])
    expect(clipsOf(saved).some((clip) => 'turns' in clip)).toBe(false)
    expect(paintOf(saved, 0)).toMatchObject({ chords: { steps: [one, 0], every: 2 } })
    expect(paintOf(saved, 1)).toMatchObject({ chords: { steps: [two], every: 1 } })
    expect('variant' in paintOf(saved, 0)).toBe(false)
    expect('variant' in paintOf(saved, 1)).toBe(false)
    expect(withVariantsHeld(through(saved))).toEqual(through(score))
    expect(withVariantsHeld(score)).toBe(score)
  })

  it('writes the variant a stroke varies by beside its chords, and reads both back', () => {
    const chords = { steps: [0, one], every: 8 }
    const { score, regions } = piece([{ variant: base, chords }, { variant: base }])
    const audio = strokeAudioIds(regions[0])
    // The variant on each chord, its own included: never the variant whose seed drew its chord.
    expect(audio.map((id) => variantOf(id)?.chord)).toEqual([0, one])
    expect(clipsOf(score)[0].sourceId).toBe(String(audio[0]))
    expect(clipsOf(score)[1].sourceId).toBe(String(base))
    const saved = withVariantsSaved(score)
    expect(saved.sources.map((source) => source.id)).toEqual([String(wide.id)])
    expect(paintOf(saved, 0)).toMatchObject({ variant: String(base), chords })
    expect(paintOf(saved, 1).variant).toBe(String(base))
    expect('chords' in paintOf(saved, 1)).toBe(false)
    expect(withVariantsHeld(through(saved))).toEqual(through(score))
  })

  it('names nothing in a saved piece that a build from before there were chords cannot read', () => {
    const { score } = piece([
      { chords: { steps: [0, one, two], every: 4 } },
      { chords: { steps: [one, 0], every: 2 } },
      { chords: { steps: [two], every: 1 } },
      { variant: base, chords: { steps: [0, one], every: 8 } },
      { variant: base },
      {},
    ])
    // Held, the document does name the audio of chords.
    expect(idsNamed(score).some((id) => variantOf(Number(id))?.chord !== undefined)).toBe(true)
    const saved = through(withVariantsSaved(score))
    // Saved, every id is a sound's or a variant's as they were: nothing says a chord, and no clip takes turns.
    for (const id of idsNamed(saved)) expect(variantOf(Number(id))?.chord, id).toBeUndefined()
    expect(serializeScore(saved)).not.toContain('"turns"')
    // What such a build makes of it: each stroke on its sound, or on the variant it varies by.
    const before = saved.tracks.flatMap((track) => (track.kind === 'audio' ? track.clips : [])).map((clip) => (clip.meta?.paint as Record<string, unknown>).variant ?? clip.sourceId)
    expect(before).toEqual([String(wide.id), String(wide.id), String(wide.id), String(base), String(base), String(wide.id)])
  })

  it('reads no chords for a stroke of what is no factory sound, and none from what is no list of chords', () => {
    const { score } = piece([{}])
    const withPaint = (chords: unknown, sourceId = String(wide.id)): Score => ({
      ...score,
      sources: sourceId === String(wide.id) ? score.sources : [...score.sources, { id: sourceId, url: '/takes/12.wav' }],
      tracks: score.tracks.map((track) =>
        track.kind === 'audio' && track.clips.length > 0
          ? { ...track, clips: track.clips.map((clip) => ({ ...clip, sourceId, meta: { ...clip.meta, paint: { ...(clip.meta?.paint as object), chords } } })) }
          : track,
      ),
    })
    const take = withPaint({ steps: [0, one], every: 4 }, '12')
    expect(withVariantsHeld(take)).toBe(take)
    for (const chords of [null, 4, [], { steps: [] }, { steps: ['a'] }]) {
      const odd = withPaint(chords)
      expect(withVariantsHeld(odd), JSON.stringify(chords)).toBe(odd)
    }
    // The same chords on the factory sound are read.
    const read = withVariantsHeld(withPaint({ steps: [0, one], every: 4 }))
    expect(clipsOf(read)[0].turns).toEqual({ sourceIds: [String(wide.id), String(variantOnChord(wide.id, undefined, one))], every: 4 })
    expect(read.sources.map((source) => source.id)).toContain(String(variantOnChord(wide.id, undefined, one)))
  })
})
