import { afterEach, describe, expect, it, vi } from 'vitest'

import { chordMoves, chordName, keyChord, soundDegree } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES, VARIANT_SEEDS, soundChordRoot, variantChanges, variantNotes, variantOf, variantOnChord, variantSampleId, variantSoundSampleId } from '@/audio/factory-sounds'

import {
  CHORD_PASS_CHOICES,
  CHORD_STEP_RANGE,
  DEFAULT_CHORD_PASSES,
  MAX_CHORD_PASSES,
  MAX_CHORD_SOUNDS,
  MAX_STROKE_CHORDS,
  chordChoices,
  chordNameOf,
  chordPlays,
  chordSoundsInUse,
  chordStepOnPass,
  chordStepWords,
  chordTurnOnPass,
  chordsLine,
  chordsRefusal,
  chordsShown,
  clampChordPasses,
  cleanChords,
  ownChordStep,
  randomChords,
  sameChords,
  strokeAudioId,
  strokeAudioIds,
  strokeAudioOnPass,
  strokeChordsToJson,
  strokesGivenChords,
  withChords,
  type StrokeChords,
} from './stroke-chords'
import { createSampleRegion, type SampleRegion } from './timeline-model'

// The chords the library stops offering in a test while it still plays them: what a change to how it names the
// chord a sound is on leaves a stroke saved before it. Empty outside the tests that say so.
const dropped = vi.hoisted(() => new Set<number>())
vi.mock('@kieranklaassen/live-mix/dsp', async (original) => {
  const actual = await original<typeof import('@kieranklaassen/live-mix/dsp')>()
  return {
    ...actual,
    chordMoves: (sound: Parameters<typeof actual.chordMoves>[0]) => actual.chordMoves(sound).filter((step) => !dropped.has(step)),
  }
})
// The audio the library leaves where its sound is written in a test, though it is that sound on a said chord: what
// saying a chord the written notes cannot stand on comes to. Empty outside the tests that say so.
const unsaid = vi.hoisted(() => new Set<number>())
vi.mock('@/audio/factory-sounds', async (original) => {
  const actual = await original<typeof import('@/audio/factory-sounds')>()
  return {
    ...actual,
    variantChanges: (sampleId: number) => {
      const changes = actual.variantChanges(sampleId)
      return changes && unsaid.has(sampleId) ? { ...changes, chordSteps: 0 } : changes
    },
  }
})
afterEach(() => {
  dropped.clear()
  unsaid.clear()
})

/** A sound of the bank that can be put on plenty of chords, and one made of another sound's audio if the bank has one. */
const pad = FACTORY_SAMPLES.reduce((best, each) => (chordMoves(each.sound).length > chordMoves(best.sound).length ? each : best))
const moves = chordMoves(pad.sound)
const [first, second, third] = moves

let strokes = 0
function stroke(more: Partial<SampleRegion> = {}, sample = pad): SampleRegion {
  strokes += 1
  return { ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0 }), id: `s${strokes}`, ...more }
}

/** Numbers from 0 up to 1, the same ones every time. */
function numbers(seed = 1): () => number {
  let at = seed
  return () => {
    at = (at * 1103515245 + 12345) % 2147483648
    return at / 2147483648
  }
}

describe('the chords a stroke keeps', () => {
  it('are whole steps inside the reach, so many at the most, each lasting a whole number of passes', () => {
    expect(cleanChords({ steps: [0, 2.4, -9, 9], every: 3.6 })).toEqual({ steps: [0, 2, -3, 3], every: 4 })
    expect(cleanChords({ steps: [0, 1], every: 0 })).toEqual({ steps: [0, 1], every: 1 })
    expect(cleanChords({ steps: [0, 1], every: 1000 })).toEqual({ steps: [0, 1], every: MAX_CHORD_PASSES })
    // With nothing said of how long a chord lasts, it lasts a pass.
    expect(cleanChords({ steps: [0, 1] })).toEqual({ steps: [0, 1], every: 1 })
    expect(cleanChords({ steps: [0, 1], every: 'four' })).toEqual({ steps: [0, 1], every: 1 })
    const many = Array.from({ length: 12 }, (_, n) => (n % 2 === 0 ? 0 : 1))
    expect(cleanChords({ steps: many, every: 2 })?.steps).toHaveLength(MAX_STROKE_CHORDS)
    expect(clampChordPasses(Number.NaN)).toBe(1)
    expect(CHORD_PASS_CHOICES).toContain(DEFAULT_CHORD_PASSES)
    expect(CHORD_STEP_RANGE).toEqual([-3, 3])
  })

  it('are one chord held where every turn is the same chord, and how long it lasts says nothing', () => {
    expect(cleanChords({ steps: [2, 2, 2], every: 8 })).toEqual({ steps: [2], every: 1 })
    expect(cleanChords({ steps: [2], every: 4 })).toEqual({ steps: [2], every: 1 })
    // Its own chord said is kept: for a variant that is another chord than the one its seed drew.
    expect(cleanChords({ steps: [0], every: 1 })).toEqual({ steps: [0], every: 1 })
  })

  it('are none for what is not a list of chords', () => {
    for (const given of [undefined, null, 4, 'Am F', [], [0, 1], {}, { steps: [] }, { steps: 'x' }, { steps: [0, '1'] }, { steps: [0, Number.NaN] }, { every: 4 }]) {
      expect(cleanChords(given), JSON.stringify(given)).toBeUndefined()
    }
  })

  it('are written as plain steps and passes, and compared by them', () => {
    const chords: StrokeChords = { steps: [0, 3, -2], every: 4 }
    expect(strokeChordsToJson(chords)).toEqual({ steps: [0, 3, -2], every: 4 })
    expect(strokeChordsToJson(chords).steps).not.toBe(chords.steps)
    expect(cleanChords(JSON.parse(JSON.stringify(strokeChordsToJson(chords))))).toEqual(chords)
    expect(sameChords(chords, { steps: [0, 3, -2], every: 4 })).toBe(true)
    expect(sameChords(chords, { steps: [0, 3, -2], every: 2 })).toBe(false)
    expect(sameChords(chords, { steps: [0, 3], every: 4 })).toBe(false)
    expect(sameChords(chords, { steps: [0, 3, 2], every: 4 })).toBe(false)
    expect(sameChords(undefined, undefined)).toBe(true)
    expect(sameChords(chords, undefined)).toBe(false)
  })
})

describe('a stroke given chords', () => {
  it('keeps them, and is as it was laid when it is held on the chord it is on anyway', () => {
    const plain = stroke()
    const given = withChords(plain, { steps: [0, first], every: 4 })
    expect(given.chords).toEqual({ steps: [0, first], every: 4 })
    expect(given.id).toBe(plain.id)
    expect(withChords(plain, { steps: [first], every: 9 }).chords).toEqual({ steps: [first], every: 1 })
    // Its own chord, and no chords, are the stroke with no word of chords on it.
    expect('chords' in withChords(given, { steps: [0], every: 1 })).toBe(false)
    expect('chords' in withChords(given, undefined)).toBe(false)
    expect('chords' in withChords(given, { steps: [], every: 1 })).toBe(false)
    expect(chordsShown(plain)).toEqual({ steps: [0], every: 1 })
    expect(chordsShown(given)).toBe(given.chords)
  })

  it('that stays on a pass stays on the same turn of its new chords, however long each lasts', () => {
    // Kept on the second of two chords of four passes each: pass 6 of one round of eight.
    const kept = { ...withChords(stroke(), { steps: [0, first], every: 4 }), stay: 5 }
    expect(chordStepOnPass(kept, 0)).toBe(first)
    // Each chord for eight passes, for two or for one: it is still on the second, as far into it as there is room.
    for (const [every, stay] of [
      [8, 9],
      [2, 3],
      [1, 1],
    ]) {
      const now = withChords(kept, { steps: [0, first], every })
      expect(now.stay).toBe(stay)
      expect(chordStepOnPass(now, 0)).toBe(first)
    }
    // Other chords that last as long leave the pass as it is: a longer list has the same turn, a shorter one its last.
    expect(withChords(kept, { steps: [first, 0, first], every: 4 }).stay).toBe(5)
    const third = { ...withChords(stroke(), { steps: [0, first, 0], every: 2 }), stay: 5 }
    expect(withChords(third, { steps: [0, first], every: 2 }).stay).toBe(3)
    // With no chords to take in turn there is one pass to be on.
    expect(withChords(kept, undefined).stay).toBe(0)
    expect(withChords(kept, { steps: [first], every: 4 }).stay).toBe(0)
    // A stroke that does not stay has no word of it.
    expect('stay' in withChords(stroke(), { steps: [0, first], every: 4 })).toBe(false)
  })

  it('that plays a variant is on the chord its seed drew until a chord is said, its own included', () => {
    // A variant whose seed moved it to another chord, and one it left where it was.
    const amounts = { chords: 100 }
    const seeds = Array.from({ length: 200 }, (_, n) => n + 1)
    const movedSeed = seeds.find((seed) => {
      const steps = variantChanges(variantSampleId(pad.sound, seed, amounts))?.chordSteps ?? 0
      return steps !== 0 && Math.abs(steps) <= 3
    })
    const stillSeed = seeds.find((seed) => variantChanges(variantSampleId(pad.sound, seed, amounts))?.chordSteps === 0)
    expect(movedSeed).toBeDefined()
    expect(stillSeed).toBeDefined()
    const moved = stroke({ variant: variantSampleId(pad.sound, movedSeed ?? 1, amounts) })
    const drawn = variantChanges(moved.variant ?? 0)?.chordSteps ?? 0
    expect(ownChordStep(moved)).toBe(drawn)
    expect(chordsShown(moved)).toEqual({ steps: [drawn], every: 1 })
    // Held on the chord the seed drew is nothing said.
    expect('chords' in withChords(moved, { steps: [drawn], every: 1 })).toBe(false)
    // Held on the sound's own chord is something said: the variant's notes on another chord than the seed's.
    expect(withChords(moved, { steps: [0], every: 1 }).chords).toEqual({ steps: [0], every: 1 })
    expect(ownChordStep(stroke({ variant: variantSampleId(pad.sound, stillSeed ?? 1, amounts) }))).toBe(0)
    expect(ownChordStep(stroke())).toBe(0)
  })
})

describe('the chord of a pass', () => {
  const chords: StrokeChords = { steps: [0, first, second], every: 4 }

  it('is read from the counted pass alone: each chord for so many passes, round and round', () => {
    const turns = Array.from({ length: 26 }, (_, pass) => chordTurnOnPass(chords, pass))
    expect(turns).toEqual([0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 0, 0])
    expect(Array.from({ length: 5 }, (_, pass) => chordTurnOnPass({ steps: [0, 1], every: 1 }, pass))).toEqual([0, 1, 0, 1, 0])
    // What is before the first pass, or part of one, is the pass it is in.
    expect(chordTurnOnPass(chords, -3)).toBe(0)
    expect(chordTurnOnPass(chords, 4.9)).toBe(1)
    const given = stroke({ chords })
    expect(chordStepOnPass(given, 5)).toBe(first)
    expect(chordStepOnPass(given, 11)).toBe(second)
    expect(chordStepOnPass(stroke(), 11)).toBe(0)
  })

  it('has audio of its own: the stroke’s sound, or its variant, on that chord', () => {
    const plain = stroke()
    expect(strokeAudioIds(plain)).toEqual([pad.id])
    const given = stroke({ chords })
    const ids = strokeAudioIds(given)
    // Its own chord of the sound as listed is the sound; the others are the sound moved there.
    expect(ids).toEqual([pad.id, variantOnChord(pad.id, undefined, first), variantOnChord(pad.id, undefined, second)])
    expect(new Set(ids).size).toBe(3)
    for (const id of ids.slice(1)) expect(variantSoundSampleId(id)).toBe(pad.id)
    expect(strokeAudioId(given)).toBe(pad.id)
    expect(strokeAudioOnPass(given, 0)).toBe(ids[0])
    expect(strokeAudioOnPass(given, 6)).toBe(ids[1])
    expect(strokeAudioOnPass(given, 9)).toBe(ids[2])
    expect(strokeAudioOnPass(given, 12)).toBe(ids[0])
    expect(strokeAudioOnPass(plain, 9)).toBe(pad.id)
    // A stroke that varies plays its variant on each chord: the same seed and amounts, the chord said.
    const variant = variantSampleId(pad.sound, 471, { pattern: 35, touch: 25 })
    const varied = stroke({ variant, chords })
    const variedIds = strokeAudioIds(varied)
    expect(variedIds.map((id) => variantOf(id)?.chord)).toEqual([0, first, second])
    for (const id of variedIds) expect(variantOf(id)).toMatchObject({ seed: 471, amounts: { pattern: 35, touch: 25 } })
    expect(variedIds).not.toContain(variant)
    expect(strokeAudioIds(stroke({ variant }))).toEqual([variant])
    // Held on one chord it plays one audio, on every pass.
    const held = stroke({ chords: { steps: [first], every: 1 } })
    expect(strokeAudioIds(held)).toEqual([ids[1]])
    expect(strokeAudioOnPass(held, 7)).toBe(ids[1])
  })

  it('is the sound itself for a stroke of anything but a factory sound, whatever it says of chords', () => {
    const take = { ...stroke({ chords }), sampleId: 12 }
    expect(strokeAudioIds(take)).toEqual([12])
    expect(strokeAudioOnPass(take, 6)).toBe(12)
  })

  it('is shared between strokes that play the same chord of the same sound, and counted once', () => {
    const a = stroke({ chords })
    const b = stroke({ chords: { steps: [first, 0], every: 2 } })
    const c = stroke({ chords: { steps: [third], every: 1 } })
    expect(chordSoundsInUse([stroke()])).toEqual([])
    expect(chordSoundsInUse([a]).sort()).toEqual([...strokeAudioIds(a)].sort())
    expect(chordSoundsInUse([a, b])).toHaveLength(3)
    expect(chordSoundsInUse([a, b, c, stroke()])).toHaveLength(4)
  })
})

describe('the chords a sound can be put on', () => {
  it('are the library’s moves for it and its own, lowest first, and none for what has no chord to move', () => {
    const choices = chordChoices(pad.id)
    expect(choices).toEqual([...moves, 0].sort((a, b) => a - b))
    expect(choices).toContain(0)
    expect(choices.length).toBeGreaterThan(2)
    // A variant's own id is not a sound to ask of, nor a take's.
    expect(chordChoices(12)).toEqual([])
    expect(chordChoices(pad.id + 20_000)).toEqual([])
    expect(chordsRefusal(stroke())).toBeNull()
    expect(chordsRefusal({ sampleId: 12, name: 'Take 1' })).toBe('"Take 1" is audio: only factory sounds have chords to change.')
    expect(chordsRefusal({ sampleId: pad.id + 20_000, name: 'Far pad' })).toBe('"Far pad" is still arriving: its chords can be changed once it is here.')
    const borrowed = FACTORY_SAMPLES.find((each) => each.sound.source !== undefined)
    if (borrowed) {
      expect(chordChoices(borrowed.id)).toEqual([])
      expect(chordsRefusal({ sampleId: borrowed.id, name: borrowed.name })).toBe(`"${borrowed.name}" is made of another sound's audio and has no chord to move.`)
    }
  })

  it('are none for a loop played on a kit, whose keys are drums, and the line says so', () => {
    const kits = FACTORY_SAMPLES.filter((each) => each.sound.kit)
    expect(kits.length).toBeGreaterThan(0)
    for (const loop of kits) {
      expect(chordChoices(loop.id)).toEqual([])
      expect(chordsRefusal({ sampleId: loop.id, name: loop.name })).toBe(`"${loop.name}" is played on a kit: its keys are drums, so it has no chord to change.`)
      expect(randomChords(loop.id, numbers())).toBeUndefined()
    }
    // A pulse on a pitched instrument keeps time too, and has chords like any other sound of notes.
    const pulse = FACTORY_SAMPLES.find((each) => each.sound.bpm !== undefined && !each.sound.kit && chordMoves(each.sound).length > 0)!
    expect(chordsRefusal({ sampleId: pulse.id, name: pulse.name })).toBeNull()
    expect(chordChoices(pulse.id)).toContain(0)
  })

  it('are named in the key the piece plays the sound in, by the note the sound is written on', () => {
    const degree = soundDegree(pad.sound) ?? 0
    expect(chordNameOf(pad.id, 0, 0)).toBe(chordName(keyChord({ root: 0, mode: 'major' }, degree)))
    expect(chordNameOf(pad.id, first, 0)).toBe(chordName(keyChord({ root: 0, mode: 'major' }, degree + first)))
    // Moved two semitones up, and seven down: every chord moves with the key.
    expect(chordNameOf(pad.id, first, 2)).toBe(chordName(keyChord({ root: 2, mode: 'major' }, degree + first)))
    expect(chordNameOf(pad.id, first, -7)).toBe(chordName(keyChord({ root: 5, mode: 'major' }, degree + first)))
    expect(chordNameOf(pad.id, 0, 0)).not.toBe(chordNameOf(pad.id, first, 0))
    expect(chordNameOf(12, 0, 0)).toBeNull()
    expect(chordStepWords(0)).toBe('its own chord')
    expect(chordStepWords(3)).toBe('a fourth up')
    expect(chordStepWords(-2)).toBe('a third down')
    expect(chordStepWords(40)).toBe('a fourth up')
  })

  it('stand on the root By ear tunes a stroke\u2019s audio against: the chord it is named by, wherever the key puts it', () => {
    const degree = soundDegree(pad.sound)!
    for (const shift of [0, 2, -7]) {
      const key = { root: ((shift % 12) + 12) % 12, mode: 'major' as const }
      for (const step of [0, first, second]) {
        const audio = variantOnChord(pad.id, undefined, step)!
        const chord = keyChord(key, degree + step)
        expect(soundChordRoot(audio, shift)).toBe(chord.root)
        expect(chordNameOf(pad.id, step, shift)).toBe(chordName(chord))
      }
    }
    // A variant whose seed drew the chord stands on the chord it drew.
    const drawn = variantSampleId(pad.sound, 4, { chords: 100 })
    const steps = variantChanges(drawn)!.chordSteps
    expect(soundChordRoot(drawn, 0)).toBe(keyChord({ root: 0, mode: 'major' }, degree + steps).root)
    // A kit has no chord, and neither has a sample that is no factory sound.
    expect(soundChordRoot(FACTORY_SAMPLES.find((each) => each.sound.kit)!.id, 0)).toBeNull()
    expect(soundChordRoot(12, 0)).toBeNull()
  })

  it('are said in a line that passes', () => {
    const name = (step: number) => chordNameOf(pad.id, step, 0)
    expect(chordsLine(stroke(), 0)).toBe('its own chord')
    expect(chordsLine(stroke({ chords: { steps: [first], every: 1 } }), 0)).toBe(`held on ${name(first)}`)
    expect(chordsLine(stroke({ chords: { steps: [0, first], every: 4 } }), 0)).toBe(`${name(0)}, ${name(first)}, changing every 4 passes`)
    expect(chordsLine(stroke({ chords: { steps: [0, first], every: 1 } }), 0)).toBe(`${name(0)}, ${name(first)}, changing every pass`)
  })
})

describe('chords nobody chose', () => {
  it('start on the sound’s own chord, never stay on a chord, and come round to the start by another one', () => {
    const choices = chordChoices(pad.id)
    for (let seed = 1; seed <= 60; seed += 1) {
      const drawn = randomChords(pad.id, numbers(seed))
      expect(drawn?.every).toBe(DEFAULT_CHORD_PASSES)
      const steps = drawn?.steps ?? []
      expect(steps).toHaveLength(4)
      expect(steps[0]).toBe(0)
      for (const [index, step] of steps.entries()) {
        expect(choices).toContain(step)
        expect(step).not.toBe(steps[(index + 1) % steps.length])
      }
    }
  })

  it('are the same for the same numbers and others for others, as long and as slow as asked', () => {
    expect(randomChords(pad.id, numbers(7))).toEqual(randomChords(pad.id, numbers(7)))
    const patterns = new Set(Array.from({ length: 40 }, (_, seed) => JSON.stringify(randomChords(pad.id, numbers(seed + 1))?.steps)))
    expect(patterns.size).toBeGreaterThan(3)
    expect(randomChords(pad.id, numbers(3), 6, 2)).toMatchObject({ every: 2 })
    expect(randomChords(pad.id, numbers(3), 6, 2)?.steps).toHaveLength(6)
    expect(randomChords(pad.id, numbers(3), 40)?.steps).toHaveLength(MAX_STROKE_CHORDS)
    expect(randomChords(pad.id, numbers(3), 1)?.steps).toHaveLength(2)
    // A number at the very top of the range is still one of the choices.
    expect(randomChords(pad.id, () => 1)?.steps).toHaveLength(4)
  })

  it('are none for a sound with no chord to move', () => {
    expect(randomChords(12, numbers())).toBeUndefined()
    expect(randomChords(pad.id + 20_000, numbers())).toBeUndefined()
  })
})

describe('chords asked for strokes of a piece', () => {
  it('are given to each stroke that can take them, as it then is', () => {
    const a = stroke()
    const b = stroke({ chords: { steps: [0, first], every: 2 } })
    const { given, refused } = strokesGivenChords(
      [a, b],
      [
        { id: a.id, chords: { steps: [0, first, 0, second], every: 4 } },
        { id: b.id, chords: undefined },
        { id: 'nobody', chords: { steps: [0, first], every: 1 } },
      ],
      0,
    )
    expect(refused).toEqual([])
    expect(given.map((each) => each.id)).toEqual([a.id, b.id])
    expect(given[0].chords).toEqual({ steps: [0, first, 0, second], every: 4 })
    expect('chords' in given[1]).toBe(false)
  })

  it('are refused for a sound with no chord to move and for a chord the sound cannot take, with why', () => {
    const take = { ...stroke(), sampleId: 12, name: 'Take 1' }
    const a = stroke()
    const asked = [
      { id: take.id, chords: { steps: [0, 1], every: 4 } },
      { id: a.id, chords: { steps: [0, first], every: 4 } },
    ]
    const { given, refused } = strokesGivenChords([take, a], asked, 0)
    expect(given.map((each) => each.id)).toEqual([a.id])
    expect(refused).toEqual([{ strokeId: take.id, name: 'Take 1', why: chordsRefusal(take) }])
    // Chords taken off a take are nothing to refuse.
    expect(strokesGivenChords([take], [{ id: take.id, chords: undefined }], 0).refused).toEqual([])
    // A chord the sound cannot take, asked of a sound that has one in reach: the bank's richest may have none.
    const b = stroke({}, narrow)
    const far = strokesGivenChords([b], [{ id: b.id, chords: { steps: [0, never], every: 4 } }], 0)
    expect(far.given).toEqual([])
    expect(far.refused[0].why).toContain(`cannot be put ${chordStepWords(never)} (${never})`)
    expect(far.refused[0].why).toContain(`0 (${chordNameOf(narrow.id, 0, 0)})`)
  })

  const REACH = [-3, -2, -1, 1, 2, 3]
  /** A sound that is offered five chords, and a sixth in reach that the library cannot put it on. */
  const narrow = FACTORY_SAMPLES.find(
    (each) => chordMoves(each.sound).length === 5 && REACH.some((step) => !chordPlays({ sampleId: each.id, variant: undefined }, step)),
  )!
  const [one, two, gone, also] = chordMoves(narrow.sound)
  const never = REACH.find((step) => !chordPlays({ sampleId: narrow.id, variant: undefined }, step)) as number
  /** Vary as it is until somebody moves it, in per cent. */
  const VARY = { chords: 40, speed: 25, pattern: 50, touch: 50 }
  /**
   * The first variant of a sound of `sounds` whose seed, of the first `seeds`, drew a chord that passes `test`: the
   * sample, the variant and the chord. Null where no seed tried drew one.
   */
  function drawn(test: (sample: (typeof FACTORY_SAMPLES)[number], drew: number, variant: number) => boolean, seeds = 120, sounds = FACTORY_SAMPLES) {
    for (const sample of sounds) {
      if (chordMoves(sample.sound).length < 3) continue
      for (let seed = 1; seed <= seeds; seed += 1) {
        const variant = variantSampleId(sample.sound, seed, VARY)
        const drew = variantChanges(variant)?.chordSteps ?? 0
        if (drew !== 0 && Math.abs(drew) <= 3 && test(sample, drew, variant)) return { sample, variant, drew }
      }
    }
    return null
  }

  it('leave a stroke on a chord its sound is no longer offered where the library still plays it, and change its other turns', () => {
    const on = stroke({ chords: { steps: [gone, one], every: 4 } }, narrow)
    const held = stroke({ chords: { steps: [gone], every: 1 } }, narrow)
    const plain = stroke({}, narrow)
    // The library stops offering two chords the sound still plays: the one the stroke is on, and another.
    dropped.add(gone).add(also)
    expect(chordChoices(narrow.id)).not.toContain(gone)
    expect(chordChoices(narrow.id)).not.toContain(also)
    expect([gone, also, one, two].map((step) => chordPlays(on, step))).toEqual([true, true, true, true])
    // Another turn changed, a turn added on it again, another length: all given, the chord kept.
    const changed = strokesGivenChords([on], [{ id: on.id, chords: { steps: [gone, two, gone], every: 2 } }], 0)
    expect(changed.refused).toEqual([])
    expect(changed.given.map((each) => each.chords)).toEqual([{ steps: [gone, two, gone], every: 2 }])
    // The rule is the stroke's, not the turn's: the chord may go to another of its turns.
    expect(strokesGivenChords([on], [{ id: on.id, chords: { steps: [two, gone], every: 4 } }], 0).refused).toEqual([])
    // Held on it alone, it takes a second turn.
    const more = strokesGivenChords([held], [{ id: held.id, chords: { steps: [gone, one], every: 4 } }], 0)
    expect(more.refused).toEqual([])
    expect(more.given[0].chords).toEqual({ steps: [gone, one], every: 4 })
    // Once none of its turns is on it, it is not given the chord again.
    const [left] = strokesGivenChords([on], [{ id: on.id, chords: { steps: [two, one], every: 4 } }], 0).given
    expect(left.chords).toEqual({ steps: [two, one], every: 4 })
    const back = strokesGivenChords([left], [{ id: left.id, chords: { steps: [gone, one], every: 4 } }], 0)
    expect(back.given).toEqual([])
    expect(back.refused[0].why).toContain(`cannot be put ${chordStepWords(gone)} (${gone})`)
    // The same within one call: what is asked second is asked of the stroke as the first ask left it.
    const twice = strokesGivenChords(
      [on],
      [
        { id: on.id, chords: { steps: [two, one], every: 4 } },
        { id: on.id, chords: { steps: [gone, one], every: 4 } },
      ],
      0,
    )
    expect(twice.given.map((each) => each.chords)).toEqual([{ steps: [two, one], every: 4 }])
    expect(twice.refused).toHaveLength(1)
    // A stroke of the same sound that is not on it is refused it as ever, beside the one that is.
    const others = strokesGivenChords([on, plain], [{ id: plain.id, chords: { steps: [0, gone], every: 4 } }], 0)
    expect(others.given).toEqual([])
    expect(others.refused.map((each) => each.strokeId)).toEqual([plain.id])
    // It keeps no chord but the ones it is on: another the sound still plays and is not offered is refused,
    const other = strokesGivenChords([on], [{ id: on.id, chords: { steps: [gone, also], every: 4 } }], 0)
    expect(other.given).toEqual([])
    expect(other.refused[0].why).toContain(`cannot be put ${chordStepWords(also)} (${also})`)
    // and so is one the library cannot put the sound on.
    const far = strokesGivenChords([on], [{ id: on.id, chords: { steps: [gone, never], every: 4 } }], 0)
    expect(far.given).toEqual([])
    expect(far.refused[0].why).toContain(`cannot be put ${chordStepWords(never)} (${never})`)
  })

  it('refuse a chord the stroke is on already where the library cannot put its sound there: said, it is the sound\'s own', () => {
    // As a piece written by hand has it. The turn is the sound's own chord under another name.
    const edited = stroke({ chords: { steps: [never, one], every: 4 } }, narrow)
    expect(chordPlays(edited, never)).toBe(false)
    expect(variantNotes(strokeAudioIds(edited)[0])).toBe(variantNotes(narrow.id))
    const asked = strokesGivenChords([edited], [{ id: edited.id, chords: { steps: [never, two], every: 4 } }], 0)
    expect(asked.given).toEqual([])
    expect(asked.refused[0].why).toContain(`cannot be put ${chordStepWords(never)} (${never})`)
    // The turn put on a chord the sound is offered, the stroke takes it.
    expect(strokesGivenChords([edited], [{ id: edited.id, chords: { steps: [two, one], every: 4 } }], 0).refused).toEqual([])
  })

  it('keep the chord a variant drew that its sound is no longer offered, where saying it plays what the variant plays', () => {
    const found = drawn((each, step) => chordMoves(each.sound).includes(step))
    if (!found) throw new Error('no variant of the bank drew a chord its sound is offered')
    const { sample, variant, drew } = found
    const laid = stroke({ variant }, sample)
    const next = chordMoves(sample.sound).find((step) => step !== drew) as number
    expect(ownChordStep(laid)).toBe(drew)
    dropped.add(drew)
    expect(chordChoices(sample.id)).not.toContain(drew)
    expect(chordPlays(laid, drew)).toBe(true)
    const { given, refused } = strokesGivenChords([laid], [{ id: laid.id, chords: { steps: [drew, next], every: 4 } }], 0)
    expect(refused).toEqual([])
    expect(given[0].chords).toEqual({ steps: [drew, next], every: 4 })
    // Its first turn is the variant as it was laid, note for note.
    expect(variantNotes(strokeAudioIds(given[0])[0])).toBe(variantNotes(variant))
  })

  it('refuse the chord a variant drew where the library cannot put the sound there by name', () => {
    // A seed's draw is tried on the notes as Speed and Pattern left them, a chord said on the notes as written:
    // some seeds land where the written notes cannot stand, and saying that chord would play the sound's own.
    // Stood for here without a sound of the bank that has such a seed: the variant of the test above, its drawn
    // chord no longer offered and left unsaid.
    const found = drawn((each, step) => chordMoves(each.sound).includes(step))
    if (!found) throw new Error('no variant of the bank drew a chord its sound is offered')
    const { sample, variant, drew } = found
    const laid = stroke({ variant }, sample)
    const next = chordMoves(sample.sound).find((step) => step !== drew) as number
    dropped.add(drew)
    unsaid.add(variantOnChord(sample.id, variant, drew) as number)
    expect(ownChordStep(laid)).toBe(drew)
    expect(chordPlays(laid, drew)).toBe(false)
    const { given, refused } = strokesGivenChords([laid], [{ id: laid.id, chords: { steps: [drew, next], every: 4 } }], 0)
    expect(given).toEqual([])
    expect(refused[0].why).toContain(`cannot be put ${chordStepWords(drew)} (${drew})`)
  })

  it('refuse it of a variant of the bank whose seed drew such a chord, where the bank has one', (context) => {
    // Chosen by what plays, not by what is offered: the library may offer a sound fewer chords than it plays.
    // Whether a chord can be said is asked of the notes as written, the same for every seed: so the sounds tried
    // are the ones with a chord in reach they cannot be put on, over every seed there is.
    const stuck = FACTORY_SAMPLES.filter((each) => REACH.some((step) => !chordPlays({ sampleId: each.id, variant: undefined }, step)))
    const found = drawn((each, step, of) => !chordPlays({ sampleId: each.id, variant: of }, step), VARIANT_SEEDS, stuck)
    // A bank none of whose seeds draws such a chord has nothing of its own to refuse, and this test says it was
    // skipped rather than pass on nothing. The case is found by `chordPlays` itself, so one that said yes to every
    // chord would skip here too: the test above is the one that fails then.
    if (!found) return context.skip()
    const { sample, variant, drew } = found
    const laid = stroke({ variant }, sample)
    const next = chordMoves(sample.sound).find((step) => step !== drew) as number
    expect(ownChordStep(laid)).toBe(drew)
    expect(chordChoices(sample.id)).not.toContain(drew)
    expect(chordPlays(laid, drew)).toBe(false)
    const { given, refused } = strokesGivenChords([laid], [{ id: laid.id, chords: { steps: [drew, next], every: 4 } }], 0)
    expect(given).toEqual([])
    expect(refused[0].why).toContain(`cannot be put ${chordStepWords(drew)} (${drew})`)
  })

  it('stop at as many chords of sounds as a piece may hold, the ones asked first given first', () => {
    // Strokes of other sounds, each wanting two chords of sounds of its own.
    const wide = FACTORY_SAMPLES.filter((each) => chordMoves(each.sound).length >= 2).slice(0, MAX_CHORD_SOUNDS / 2 + 1)
    expect(wide.length).toBe(MAX_CHORD_SOUNDS / 2 + 1)
    const all = wide.map((sample) => stroke({}, sample))
    const asked = all.map((each, index) => {
      const [one, two] = chordMoves(wide[index].sound)
      return { id: each.id, chords: { steps: [one, two], every: 4 } }
    })
    const { given, refused } = strokesGivenChords(all, asked, 0)
    expect(given).toHaveLength(MAX_CHORD_SOUNDS / 2)
    expect(chordSoundsInUse(given)).toHaveLength(MAX_CHORD_SOUNDS)
    expect(refused).toEqual([{ strokeId: all[all.length - 1].id, name: all[all.length - 1].name, why: expect.stringContaining(`as many chords of sounds as it may (${MAX_CHORD_SOUNDS})`) }])
    // A piece that is full still lets a stroke change to chords it holds no more audio for, and take chords off.
    const full = given
    const last = full[full.length - 1]
    const fewer = strokesGivenChords(full, [{ id: last.id, chords: { steps: [last.chords?.steps[0] ?? 0], every: 1 } }], 0)
    expect(fewer.refused).toEqual([])
    expect(strokesGivenChords(full, [{ id: last.id, chords: undefined }], 0).refused).toEqual([])
  })
})
