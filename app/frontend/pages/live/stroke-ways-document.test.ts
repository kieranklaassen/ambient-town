// A stroke played a way, through the document: the clip it is, the piece
// that is held, the piece that is saved, and the copies an edit makes of it.

import { describe, expect, it } from 'vitest'

import { parseScore, serializeScore, type JsonObject, type Score, type ScoreAudioTrack } from '@kieranklaassen/live-mix'
import { chordMoves } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLE_ID_BASE, FACTORY_SAMPLES, factorySample, variantOnChord, variantOf, variantSampleId, variantUrl } from '@/audio/factory-sounds'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import { isWayTakeSampleId, readWayTakeUrl, wayTakeBaseOf, wayTakeSampleId, wayTakeUrl } from '@/audio/way-takes'

import { Arrangement } from './arrangement'
import { regionToClip, strokeTurns } from './regions-to-clips'
import { renumberSounds } from './saved-sessions'
import { withVariantsHeld, withVariantsSaved } from './saved-variants'
import { chordSoundsInUse, strokeAudioId, strokeAudioIds, strokeAudioOnPass } from './stroke-chords'
import { strokesGivenWay, wayPlaces, waysOffered, type StrokeWay } from './stroke-ways'
import { splitClip } from './timeline-clips'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const SEED = 7
const listedOn = (stroke: SampleRegion): string[] => waysOffered(stroke, { seed: SEED }).families.flatMap((family) => family.ways.map((way) => way.id))

function strokeOf(sample: { id: number; name: string; url: string; sound: { durationSec: number } }, over: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0, sourceDurationSec: sample.sound.durationSec }),
    id: 'a',
    offsetSec: 0,
    durationSec: 4,
    ...over,
  }
}

const variantOn = (sample: (typeof FACTORY_SAMPLES)[number]): number => variantSampleId(sample.sound, 471, { pattern: 35, touch: 25 })
// A sound with ways to play it as it is listed, as a variant, and on another chord.
const bank = FACTORY_SAMPLES.find((each) => {
  const [chord] = chordMoves(each.sound)
  if (chord === undefined || listedOn(strokeOf(each)).length < 2) return false
  const chords = { steps: [chord], every: 1 }
  return [{ variant: variantOn(each) }, { chords }, { variant: variantOn(each), chords }].every((over) => listedOn(strokeOf(each, over)).length > 0)
})!
const [step] = chordMoves(bank.sound)
const variant = variantOn(bank)
const laid = (over: Partial<SampleRegion> = {}): SampleRegion => strokeOf(bank, over)

/** The stroke as the model gives it a way: the first it lists there, unless one is named. */
function played(stroke: SampleRegion, ask: Parameters<typeof strokesGivenWay>[2] = {}): SampleRegion {
  const { given, refused } = strokesGivenWay([stroke], [stroke.id], { way: listedOn(stroke)[0], ...ask }, { seed: SEED })
  if (given.length !== 1) throw new Error(refused[0]?.why ?? 'no way was given')
  return given[0]
}

function painted(strokes: SampleRegion[]): Arrangement {
  const arrangement = new Arrangement()
  arrangement.ensureSound({ sampleId: bank.id, name: bank.name, url: bank.url })
  arrangement.commit(strokes, 'Paint')
  return arrangement
}

const lane = (score: Score, sampleId = bank.id) => score.tracks.find((track): track is ScoreAudioTrack => track.id === `brush-${sampleId}`)!
const paintOf = (score: Score, n: number) => lane(score).clips[n].meta?.paint as JsonObject
const through = (score: Score) => parseScore(serializeScore(score))
/** The urls of the passes a way's order names, place by place, from the audio at `baseUrl`. */
const passUrls = (baseUrl: string, way: StrokeWay): string[] =>
  wayPlaces(way)!.map((take) => wayTakeUrl(baseUrl, { way: way.id, seed: way.seed, far: way.far, take }))
const idsOf = (urls: string[]): string[] => urls.map((url) => String(wayTakeSampleId(url)))

describe('the clip of a stroke played a way', () => {
  it('names the pass of the first place and takes the passes of every place in turn, each for as long as the way holds one', () => {
    const stroke = played(laid())
    const way = stroke.way!
    const ids = idsOf(passUrls(bank.url, way))
    expect(strokeAudioIds(stroke).map(String)).toEqual(ids)
    expect(strokeAudioId(stroke)).toBe(Number(ids[0]))
    const clip = regionToClip(stroke)
    expect(clip.sourceId).toBe(ids[0])
    // One pass each: no word of how long, the engine's own default.
    expect(clip.turns).toEqual({ sourceIds: ids })
    expect(regionToClip(played(laid(), { holds: 4 })).turns).toEqual({ sourceIds: ids, every: 4 })
    expect(strokeTurns(stroke)).toEqual(clip.turns)
    // Without the way it is the clip it was.
    const { way: _off, ...bare } = stroke
    expect(regionToClip(bare)).toEqual(regionToClip(laid()))
    expect('turns' in regionToClip(laid())).toBe(false)
  })

  it('plays the place its order is on at a counted pass of its lane', () => {
    const stroke = played(laid(), { holds: 2 })
    const ids = strokeAudioIds(stroke)
    for (const pass of [0, 1, 2, 3, 7, ids.length * 2, ids.length * 2 + 5]) {
      expect(strokeAudioOnPass(stroke, pass)).toBe(ids[Math.floor(pass / 2) % ids.length])
    }
    // Kept on a pass it plays that place alone.
    expect(strokeAudioIds({ ...stroke, stay: 5 })).toEqual([ids[2 % ids.length]])
    expect(strokeAudioOnPass({ ...stroke, stay: 5 }, 0)).toBe(ids[2 % ids.length])
  })

  it('is played from the variant the stroke varies by and from the one chord it is held on', () => {
    const varied = played(laid({ variant }))
    expect(strokeAudioIds(varied).map(String)).toEqual(idsOf(passUrls(factorySample(variant)!.url, varied.way!)))
    const chords = { steps: [step], every: 1 }
    const onChord = variantOnChord(bank.id, variant, step)!
    const held = played(laid({ variant, chords }))
    expect(strokeAudioIds(held).map(String)).toEqual(idsOf(passUrls(variantUrl(bank.url, variantOf(onChord)!), held.way!)))
    // The chord the way reads is the one chord of a sound the stroke counts for; its passes are not chords.
    expect(chordSoundsInUse([held])).toEqual([onChord])
    expect(chordSoundsInUse([varied])).toEqual([])
  })

  it('takes its chords in turn where it has more than one, whatever it says of a way', () => {
    const chords = { steps: [0, step], every: 4 }
    const stroke = { ...laid({ chords }), way: played(laid()).way! }
    expect(strokeAudioIds(stroke)).toEqual([bank.id, variantOnChord(bank.id, undefined, step)])
    expect(regionToClip(stroke).turns).toEqual({ sourceIds: [String(bank.id), String(variantOnChord(bank.id, undefined, step))], every: 4 })
  })
})

describe('a stroke played a way in the document', () => {
  it('stays one clip on its sound’s track, with its way in its paint and a source for each pass that says what it is', () => {
    const stroke = played(laid({ id: 'moving', startSec: 8 }), { holds: 2 })
    const way = stroke.way!
    const arrangement = painted([laid({ id: 'plain' }), stroke])
    const [plain, moving] = lane(arrangement.score).clips
    expect('turns' in plain).toBe(false)
    expect((plain.meta?.paint as JsonObject).way).toBeUndefined()
    const urls = passUrls(bank.url, way)
    expect(moving.sourceId).toBe(idsOf(urls)[0])
    expect(moving.turns).toEqual({ sourceIds: idsOf(urls), every: 2 })
    expect((moving.meta?.paint as JsonObject).way).toEqual({ id: way.id, seed: SEED, far: way.far, order: 'in-turn', holds: 2, takes: way.takes, round: way.round })
    expect(arrangement.score.tracks.filter((each) => each.kind === 'audio' && each.clips.length > 0)).toHaveLength(1)
    // As many sources as the way has different passes, each at its url, each of the sound.
    const passes = arrangement.score.sources.filter((source) => isWayTakeSampleId(Number(source.id)))
    expect(passes).toHaveLength(way.takes)
    expect(new Set(passes.map((source) => source.url))).toEqual(new Set(urls))
    for (const source of passes) {
      expect(source.id).toBe(String(wayTakeSampleId(source.url!)))
      expect(source.meta).toEqual({ of: bank.id })
      expect(source.durationSec).toBe(bank.sound.durationSec)
    }
    expect(arrangement.strokes).toEqual([laid({ id: 'plain' }), stroke])
  })

  it('is given a way, another order and none by an edit: one step back each, and the clip is the same clip', () => {
    const arrangement = painted([laid()])
    const clipOf = () => lane(arrangement.score).clips[0]
    const first = played(laid())
    arrangement.commit([first], 'Set way')
    expect(clipOf().id).toBe('a')
    expect(clipOf().turns?.sourceIds).toEqual(strokeAudioIds(first).map(String))
    const dealt = played(first, { way: undefined, order: 'dealt', holds: 8 })
    expect(dealt.way).toEqual({ ...first.way!, order: 'dealt', holds: 8 })
    arrangement.commit([dealt], 'Set way')
    expect(clipOf().turns).toEqual({ sourceIds: strokeAudioIds(dealt).map(String), every: 8 })
    expect(arrangement.strokes).toEqual([dealt])
    arrangement.commit([laid()], 'Take way off')
    expect(clipOf().sourceId).toBe(String(bank.id))
    expect('turns' in clipOf()).toBe(false)
    expect((clipOf().meta?.paint as JsonObject).way).toBeUndefined()
    expect(arrangement.strokes).toEqual([laid()])
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes).toEqual([dealt])
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes).toEqual([first])
    expect(clipOf().turns).toEqual({ sourceIds: strokeAudioIds(first).map(String) })
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.strokes).toEqual([laid()])
    expect(arrangement.redo()).toBe(true)
    expect(arrangement.strokes).toEqual([first])
  })

  it('tells two strokes apart that differ in their order alone: the edit is written', () => {
    const first = played(laid())
    const arrangement = painted([first])
    const before = arrangement.score
    arrangement.commit([{ ...first, way: { ...first.way!, order: 'grows' } }], 'Set way')
    expect(arrangement.score).not.toBe(before)
    expect(arrangement.strokes[0].way!.order).toBe('grows')
    // And the same word again writes nothing.
    const after = arrangement.score
    arrangement.commit([{ ...first, way: { ...first.way!, order: 'grows', round: [...first.way!.round] } }], 'Set way')
    expect(arrangement.score).toBe(after)
  })

  it('names the same sources for two strokes with the same audio, way, seed and How far', () => {
    const first = played(laid())
    const second = { ...played(laid({ id: 'b', startSec: 8 })), way: { ...first.way!, order: 'dealt' as const, holds: 4 } }
    const arrangement = painted([first, second])
    const passes = arrangement.score.sources.filter((source) => isWayTakeSampleId(Number(source.id)))
    expect(passes).toHaveLength(first.way!.takes)
    const [a, b] = lane(arrangement.score).clips
    expect(new Set(b.turns!.sourceIds)).toEqual(new Set(a.turns!.sourceIds))
  })
})

describe('how a stroke’s way is written into a saved piece', () => {
  const chords = { steps: [step], every: 1 }

  it('comes back through a save exactly as it was, saved on its sound with no turns and no source for a pass', () => {
    const strokes = [
      played(laid({ id: 'a' })),
      played(laid({ id: 'b', startSec: 8, variant }), { order: 'dealt', holds: 2 }),
      played(laid({ id: 'c', startSec: 16, chords })),
      played(laid({ id: 'd', startSec: 24, variant, chords }), { order: 'grows' }),
      laid({ id: 'e', startSec: 32, variant }),
      laid({ id: 'f', startSec: 40 }),
    ]
    const arrangement = painted(strokes)
    expect(arrangement.strokes).toEqual(strokes)
    const text = arrangement.serialize()
    const saved = parseScore(text)
    expect(saved.sources.map((source) => source.id)).toEqual([String(bank.id)])
    expect(text).not.toContain('"turns"')
    expect(text).not.toContain('@')
    expect(lane(saved).clips.map((clip) => [clip.id, clip.sourceId, (clip.meta?.paint as JsonObject).variant, (clip.meta?.paint as JsonObject).chords])).toEqual([
      ['a', String(bank.id), undefined, undefined],
      ['b', String(bank.id), String(variant), undefined],
      ['c', String(bank.id), undefined, chords],
      ['d', String(bank.id), String(variant), chords],
      ['e', String(bank.id), String(variant), undefined],
      ['f', String(bank.id), undefined, undefined],
    ])
    expect([0, 1, 2, 3].map((n) => paintOf(saved, n).way)).toEqual(strokes.slice(0, 4).map((stroke) => ({ ...stroke.way, round: [...stroke.way!.round] })))
    expect(paintOf(saved, 4).way).toBeUndefined()
    // Opened again it is the piece that was held, and the strokes that were laid.
    const opened = new Arrangement(saved)
    expect(opened.strokes).toEqual(strokes)
    expect(through(opened.score)).toEqual(through(arrangement.score))
    expect(opened.serialize()).toBe(text)
    // A piece that is held already is read as it is.
    expect(withVariantsHeld(arrangement.score)).toBe(arrangement.score)
  })

  it('hands back the piece itself when no stroke is played a way, written or read', () => {
    const score = painted([laid(), laid({ id: 'b', startSec: 8 })]).score
    expect(withVariantsSaved(score)).toBe(score)
    expect(withVariantsHeld(score)).toBe(score)
  })

  it('does not write a source for a pass no stroke plays any more', () => {
    const arrangement = painted([played(laid())])
    arrangement.commit([laid()], 'Take way off')
    expect(arrangement.score.sources.some((source) => isWayTakeSampleId(Number(source.id)))).toBe(true)
    const saved = withVariantsSaved(arrangement.score)
    expect(saved.sources.map((source) => source.id)).toEqual([String(bank.id)])
  })

  it('names nothing in a saved piece that a build from before there were ways cannot read', () => {
    const score = painted([played(laid({ id: 'a' })), played(laid({ id: 'b', startSec: 8, variant }))]).score
    const saved = through(withVariantsSaved(score))
    const clips = lane(saved).clips
    // Every id is a sound's or a variant's as they were: such a build plays each stroke as it is written.
    for (const id of [...saved.sources.map((source) => source.id), ...clips.map((clip) => clip.sourceId)]) expect(id).toBe(String(bank.id))
    expect(clips.map((clip) => (clip.meta?.paint as JsonObject).variant)).toEqual([undefined, String(variant)])
    expect(clips.some((clip) => 'turns' in clip)).toBe(false)
    // A stroke such a build rewrites comes back without the word it does not know: this build then plays it as written.
    const rewritten: Score = {
      ...saved,
      tracks: saved.tracks.map((track) =>
        track.kind === 'audio'
          ? { ...track, clips: track.clips.map((clip) => {
              const { way: _unknown, ...paint } = clip.meta?.paint as JsonObject
              return { ...clip, meta: { ...clip.meta, paint } }
            }) }
          : track,
      ),
    }
    const opened = new Arrangement(rewritten)
    expect(opened.strokes.map((stroke) => [stroke.variant, stroke.way])).toEqual([[undefined, undefined], [variant, undefined]])
    expect(opened.serialize()).not.toContain('"way"')
  })

  it('reads a paint with chords in turn and a way as the chords and no way, and a way on audio as none', () => {
    const score = painted([laid()]).score
    const way = played(laid()).way!
    const withPaint = (paint: JsonObject, sourceId = String(bank.id)): Score => ({
      ...score,
      sources: sourceId === String(bank.id) ? score.sources : [...score.sources, { id: sourceId, url: '/takes/12.wav' }],
      tracks: score.tracks.map((track) =>
        track.kind === 'audio' && track.clips.length > 0
          ? { ...track, clips: track.clips.map((clip) => ({ ...clip, sourceId, meta: { ...clip.meta, paint: { ...(clip.meta?.paint as object), ...paint } } })) }
          : track,
      ),
    })
    const both = withVariantsHeld(withPaint({ way: { ...way, round: [...way.round] }, chords: { steps: [0, step], every: 4 } }))
    expect(lane(both).clips[0].turns).toEqual({ sourceIds: [String(bank.id), String(variantOnChord(bank.id, undefined, step))], every: 4 })
    const stroke = new Arrangement(both).strokes[0]
    expect(stroke.chords).toEqual({ steps: [0, step], every: 4 })
    expect(stroke.way).toBeUndefined()
    // On audio the word is not read.
    const take = withPaint({ way: { ...way, round: [...way.round] } }, '12')
    expect(withVariantsHeld(take)).toBe(take)
    // Nor is what is no way: an id this build does not have, a count no way gives.
    for (const odd of [null, 3, 'rising', { ...way, id: 'no-such-way' }, { ...way, takes: 1 }] as JsonObject[]) {
      const piece = withPaint({ way: odd })
      expect(withVariantsHeld(piece), JSON.stringify(odd)).toBe(piece)
      expect(new Arrangement(piece).strokes[0].way).toBeUndefined()
    }
    // Read leniently otherwise (`cleanWay`): the stroke has the way as this build keeps it.
    const lenient = new Arrangement(withPaint({ way: { ...way, order: 'sideways', holds: 0, far: 140, seed: 3.6, round: [...way.round] } })).strokes[0].way
    expect(lenient).toEqual({ ...way, order: 'in-turn', holds: 1, far: 100, seed: 4 })
  })

  it('lays the same turns for a sound it knows nothing of: a pack’s sound held before its pack has arrived', () => {
    const unknown = { id: FACTORY_SAMPLE_ID_BASE + 4_242, name: 'Not here yet', url: 'factory:not-here-yet', sound: { durationSec: 6 } }
    expect(factorySample(unknown.id)).toBeUndefined()
    const way = played(laid()).way!
    const far = variantSampleId({ number: 4_242 }, 12, { pattern: 35, touch: 25 })
    const strokes = [strokeOf(unknown, { id: 'a', way }), strokeOf(unknown, { id: 'b', startSec: 8, variant: far, way })]
    const arrangement = new Arrangement()
    arrangement.ensureSound({ sampleId: unknown.id, name: unknown.name, url: unknown.url })
    arrangement.commit(strokes, 'Paint')
    const [plain, varied] = lane(arrangement.score, unknown.id).clips
    expect(plain.turns?.sourceIds).toEqual(idsOf(passUrls(unknown.url, way)))
    expect(varied.turns?.sourceIds).toEqual(idsOf(passUrls(variantUrl(unknown.url, variantOf(far)!), way)))
    // The variant under a pass is read from the pass's url and the sound's number alone.
    expect(arrangement.strokes).toEqual(strokes)
    const opened = new Arrangement(parseScore(arrangement.serialize()))
    expect(opened.strokes).toEqual(strokes)
    expect(through(opened.score)).toEqual(through(arrangement.score))
    const source = arrangement.score.sources.find((each) => each.id === varied.sourceId)!
    expect(wayTakeBaseOf(unknown.id, source.url!)).toBe(far)
    expect(readWayTakeUrl(source.url!)!.baseUrl).toBe(variantUrl(unknown.url, variantOf(far)!))
  })

  it('holds and saves a way on a made sound as on a factory sound, and its passes follow the sound to another number', () => {
    const madeId = MADE_SAMPLE_ID_BASE + 3
    const sound = { id: madeId, name: 'Generated line', url: madeSoundUrl(madeId), sound: { durationSec: 8 } }
    // The turns are laid from the word alone, so any way's word will do.
    const way = played(laid()).way!
    const stroke = strokeOf(sound, { way })
    const arrangement = new Arrangement()
    arrangement.ensureSound({ sampleId: madeId, name: sound.name, url: sound.url })
    arrangement.commit([stroke], 'Paint')
    const urls = passUrls(sound.url, way)
    const [clip] = lane(arrangement.score, madeId).clips
    expect(clip.sourceId).toBe(idsOf(urls)[0])
    expect(clip.turns?.sourceIds).toEqual(idsOf(urls))
    for (const url of new Set(urls)) {
      expect(url.startsWith(`made:${madeId}@`)).toBe(true)
      const source = arrangement.score.sources.find((each) => each.id === String(wayTakeSampleId(url)))!
      expect(source).toMatchObject({ url, meta: { of: madeId } })
      expect(wayTakeBaseOf(madeId, source.url!)).toBe(madeId)
    }
    expect(arrangement.strokes).toEqual([stroke])
    // Saved on its sound, with the word, and nothing a pass is named by.
    const text = arrangement.serialize()
    const saved = parseScore(text)
    expect(saved.sources.map((source) => source.id)).toEqual([String(madeId)])
    expect(text).not.toContain('"turns"')
    expect(text).not.toContain('@')
    expect(lane(saved, madeId).clips[0].sourceId).toBe(String(madeId))
    expect((lane(saved, madeId).clips[0].meta?.paint as JsonObject).way).toEqual({ ...way, round: [...way.round] })
    const opened = new Arrangement(saved)
    expect(opened.strokes).toEqual([stroke])
    expect(opened.serialize()).toBe(text)
    // Opened where another sound has its number, the sound is given another: the passes are named from where it is then.
    const moved = madeId + 5
    const elsewhere = new Arrangement(parseScore(renumberSounds(JSON.parse(text), new Map([[madeId, moved]]))))
    expect(elsewhere.strokes).toEqual([{ ...stroke, sampleId: moved, url: madeSoundUrl(moved) }])
    expect(lane(elsewhere.score, moved).clips[0].turns?.sourceIds).toEqual(idsOf(passUrls(madeSoundUrl(moved), way)))
  })
})

describe('copies of a stroke played a way', () => {
  it('carry the way: every piece of a split has it', () => {
    const stroke = played(laid({ durationSec: 12 }))
    const pieces = splitClip(stroke, 6)
    expect(pieces).toHaveLength(2)
    for (const piece of pieces) expect(piece.way).toEqual(stroke.way)
  })

  it('is not given to a stroke that is newly made', () => {
    expect('way' in createSampleRegion({ sampleId: bank.id, name: bank.name, url: bank.url, startSec: 0, sourceDurationSec: 4 })).toBe(false)
  })
})
