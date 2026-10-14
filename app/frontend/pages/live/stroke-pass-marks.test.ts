import { afterEach, describe, expect, it, vi } from 'vitest'

import { chordMoves, soundDegree, waysFor } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES, FACTORY_SAMPLE_ID_BASE, variantNotes, variantOnChord, variantSampleId } from '@/audio/factory-sounds'

import { regionToClip, strokeTurns } from './regions-to-clips'
import { strokeAudioIds } from './stroke-chords'
import { passKey, playedFromNotes, soundCanMove, soundTakesChords, roundOnPass, marksOnPass, strokeRound } from './stroke-pass-marks'
import { withStay } from './stroke-passes'
import { createSampleRegion, type SampleRegion } from './timeline-model'

// Audio the library is made to play the same notes on in a test, though it is another chord of its sound: what
// saying a chord the written notes cannot stand on comes to. And audio whose notes it does not know yet, as
// before a pack has arrived. And sounds the library does not have yet, as before their pack has arrived. All
// empty outside the tests that say so.
const alike = vi.hoisted(() => new Map<number, number>())
const unknown = vi.hoisted(() => new Set<number>())
const arriving = vi.hoisted(() => new Set<number>())
const asked = vi.hoisted(() => ({ count: 0 }))
vi.mock('@/audio/factory-sounds', async (original) => {
  const actual = await original<typeof import('@/audio/factory-sounds')>()
  return {
    ...actual,
    factorySample: (sampleId: number) => (arriving.has(sampleId) ? undefined : actual.factorySample(sampleId)),
    variantNotes: (sampleId: number) => {
      asked.count += 1
      if (unknown.has(sampleId)) return null
      return actual.variantNotes(alike.get(sampleId) ?? sampleId)
    },
  }
})
afterEach(() => {
  alike.clear()
  unknown.clear()
  arriving.clear()
})

/** A sound of the bank that plays other notes on each of three chords beside its own. */
const pad = (() => {
  for (const each of FACTORY_SAMPLES) {
    const moves = chordMoves(each.sound)
    for (const a of moves) {
      for (const b of moves) {
        if (a === b) continue
        const notes = [each.id, variantOnChord(each.id, undefined, a), variantOnChord(each.id, undefined, b)].map((id) => (id === null ? null : variantNotes(id)))
        if (notes.every((text) => text !== null) && new Set(notes).size === 3) return { sample: each, a, b }
      }
    }
  }
  throw new Error('The bank has no sound that plays other notes on two chords beside its own: this file needs one.')
})()

let strokes = 0
function stroke(more: Partial<SampleRegion> = {}, sample: { id: number; name: string; url: string } = pad.sample): SampleRegion {
  strokes += 1
  return { ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0 }), id: `p${strokes}`, ...more }
}

/** What a stroke shows on a counted pass, counted as the pips stand: from 1. */
function shown(of: SampleRegion, pass: number) {
  const at = marksOnPass(of, pass)
  return at && { count: at.count, sounding: at.on + 1, next: at.next === null ? null : at.next + 1 }
}

describe('what a stroke is', () => {
  it('a file, a take and a made sound are recordings: no round, and nothing to show', () => {
    for (const sampleId of [7, 3_000_000_005, 2_000_000_123]) {
      const recorded = stroke({}, { id: sampleId, name: 'Take', url: `/audio/${sampleId}.wav` })
      expect(playedFromNotes(sampleId), String(sampleId)).toBe(false)
      expect(strokeRound(recorded)).toBeNull()
      expect(marksOnPass(recorded, 3)).toBeNull()
      // Chords on what is no factory sound are not read.
      expect(strokeRound({ ...recorded, chords: { steps: [0, 2], every: 1 } })).toBeNull()
    }
  })

  it('a factory sound with no chords, or held on one, plays the same every pass', () => {
    const plain = stroke()
    expect(strokeRound(plain)).toEqual({ count: 1, turns: null, each: [0] })
    expect(marksOnPass(plain, 9)).toEqual({ count: 1, on: 0, next: null, audio: pad.sample.id, nextAudio: null })
    const held = stroke({ chords: { steps: [pad.a], every: 1 } })
    expect(marksOnPass(held, 9)).toEqual({ count: 1, on: 0, next: null, audio: variantOnChord(pad.sample.id, undefined, pad.a), nextAudio: null })
  })

  it('a factory sound is played from notes by its id, before its pack has arrived', () => {
    // An id in the factory sounds' range that no sound of the bank has: a pack's, still on its way.
    const arriving = FACTORY_SAMPLE_ID_BASE + 800_000
    expect(FACTORY_SAMPLES.some((each) => each.id === arriving)).toBe(false)
    expect(playedFromNotes(arriving)).toBe(true)
    const laid = stroke({}, { id: arriving, name: 'Arriving', url: 'factory:arriving' })
    expect(strokeRound(laid)).toEqual({ count: 1, turns: null, each: [0] })
    // Its chords are told apart by their audio until its notes are known.
    const turning = { ...laid, chords: { steps: [0, 2, 0, 3], every: 1 } }
    expect(new Set(strokeAudioIds(turning)).size).toBe(3)
    expect(strokeRound(turning)).toMatchObject({ count: 3, each: [0, 1, 0, 2] })
  })
})

describe('the different passes of a stroke that takes chords in turn', () => {
  it('counts a chord that comes twice once, and lights the pass its lane is on', () => {
    const turning = stroke({ chords: { steps: [0, pad.a, 0, pad.b], every: 2 } })
    expect(strokeRound(turning)).toMatchObject({ count: 3, each: [0, 1, 0, 2] })
    // Four turns of two passes each: passes 0 and 1 are the sound's own chord, 2 and 3 the first other, and so on round.
    expect(shown(turning, 0)).toEqual({ count: 3, sounding: 1, next: 2 })
    expect(shown(turning, 1)).toEqual({ count: 3, sounding: 1, next: 2 })
    expect(shown(turning, 2)).toEqual({ count: 3, sounding: 2, next: 1 })
    expect(shown(turning, 4)).toEqual({ count: 3, sounding: 1, next: 3 })
    expect(shown(turning, 6)).toEqual({ count: 3, sounding: 3, next: 1 })
    expect(shown(turning, 8)).toEqual({ count: 3, sounding: 1, next: 2 })
  })

  it('names the audio that sounds and the audio that is next: the ones the clip plays on that pass', () => {
    const turning = stroke({ chords: { steps: [0, pad.a, 0, pad.b], every: 2 } })
    const round = strokeRound(turning)!
    const ids = strokeAudioIds(turning)
    expect(regionToClip(turning).turns).toEqual(strokeTurns(turning))
    for (const [pass, turn, next] of [[0, 0, 1], [3, 1, 2], [4, 2, 3], [7, 3, 0]] as const) {
      expect(roundOnPass(turning, round, pass)).toMatchObject({ audio: ids[turn], nextAudio: ids[next] })
    }
  })

  it('a stroke that stays on a pass plays the same every pass: one pass, the audio of the pass it stays on', () => {
    const turning = stroke({ chords: { steps: [0, pad.a, 0, pad.b], every: 2 } })
    // Kept on its second turn (stroke-passes.ts): the clip takes no turns, and neither do the marks.
    const kept = withStay(turning, 2)
    expect(regionToClip(kept).turns).toBeUndefined()
    expect(strokeRound(kept)).toEqual({ count: 1, turns: null, each: [0] })
    for (const pass of [0, 2, 5, 9]) {
      expect(marksOnPass(kept, pass), `pass ${pass}`).toEqual({ count: 1, on: 0, next: null, audio: variantOnChord(pad.sample.id, undefined, pad.a), nextAudio: null })
    }
    // Let move again, it has its passes back.
    expect(shown(withStay(kept, undefined), 2)).toEqual({ count: 3, sounding: 2, next: 1 })
  })

  it('a stroke left to chance has no more passes for it: a pass it sits out is the pass it would play', () => {
    const turning = stroke({ chance: 0.5, chords: { steps: [0, pad.a], every: 1 } })
    expect(shown(turning, 0)).toEqual({ count: 2, sounding: 1, next: 2 })
    expect(shown(turning, 1)).toEqual({ count: 2, sounding: 2, next: 1 })
    expect(shown(stroke({ chance: 0.5 }), 3)).toEqual({ count: 1, sounding: 1, next: null })
  })

  // The notes of an audio are kept once known, so each of these tests has audio of its own: the pad as another
  // variant of itself, which is other audio on every chord.
  const varied = (seed: number) => {
    const variant = variantSampleId(pad.sample.sound, seed, { touch: 40 })
    return { variant, on: (step: number) => variantOnChord(pad.sample.id, variant, step)! }
  }

  it('two chords the sound plays the same notes on are one pass, though they are audio of their own', () => {
    const { variant, on } = varied(311)
    alike.set(on(pad.a), on(0))
    const turning = stroke({ variant, chords: { steps: [0, pad.a], every: 1 } })
    expect(new Set(strokeAudioIds(turning)).size).toBe(2)
    expect(strokeRound(turning)).toMatchObject({ count: 1, each: [0, 0] })
    expect(shown(turning, 0)).toEqual({ count: 1, sounding: 1, next: null })
    expect(shown(turning, 1)).toEqual({ count: 1, sounding: 1, next: null })
    // With a third that differs, the next passes over the one that plays the same.
    const three = stroke({ variant, chords: { steps: [0, pad.a, pad.b], every: 1 } })
    expect(strokeRound(three)).toMatchObject({ count: 2, each: [0, 0, 1] })
    expect(marksOnPass(three, 0)).toMatchObject({ on: 0, next: 1, nextAudio: on(pad.b) })
  })

  it('the bank itself has a chord some sound plays its own notes on', () => {
    // The same case as above with nothing made up, where the bank has it: a chord a sound can be said to be on
    // that leaves its notes where they are written.
    for (const each of FACTORY_SAMPLES) {
      for (const step of [-3, -2, -1, 1, 2, 3]) {
        const audio = variantOnChord(each.id, undefined, step)
        if (audio === null || audio === each.id || variantNotes(audio) !== variantNotes(each.id)) continue
        const turning = stroke({ chords: { steps: [0, step], every: 1 } }, each)
        expect(strokeRound(turning), `${each.name} on ${step}`).toMatchObject({ count: 1, each: [0, 0] })
        return
      }
    }
    throw new Error('The bank has no chord a sound plays its own notes on: the case above stands alone, and this test needs another.')
  })

  it('reads the notes of an audio again until they are known, and then keeps them', () => {
    const other = varied(312).on(pad.b)
    const notes = variantNotes(other)
    unknown.add(other)
    // Not known: the audio stands for itself, and nothing is kept.
    expect(passKey(String(other))).toBe(`audio ${other}`)
    expect(passKey(String(other))).toBe(`audio ${other}`)
    unknown.clear()
    expect(passKey(String(other))).toBe(`notes ${notes}`)
    // Known now: nothing is asked again.
    const before = asked.count
    expect(passKey(String(other))).toBe(`notes ${notes}`)
    expect(asked.count).toBe(before)
  })
})

describe('a sound whose strokes can be played a way', () => {
  it('is one a way has two different passes on, a held note among them, and no file or take', () => {
    expect(soundCanMove(pad.sample.id)).toBe(true)
    // A drone of one held note: it is lent a chord of its key, and the ways of a held chord play it.
    const drone = FACTORY_SAMPLES.find((each) => each.sound.loopCrossfadeSec && each.sound.phrase.notes.length === 1 && !each.sound.kit && each.sound.source === undefined)
    if (!drone) throw new Error('The bank has no sound of one held note: this test needs one.')
    expect(soundCanMove(drone.id)).toBe(true)
    // A sound no way has anything to play on.
    const still = FACTORY_SAMPLES.find((each) => waysFor(each.sound).length === 0)
    if (!still) throw new Error('Every sound of the bank has a way: this test needs one without.')
    expect(soundCanMove(still.id)).toBe(false)
    expect(soundCanMove(7)).toBe(false)
    // A pack's sound that is not here yet cannot, and is asked again when it is: a "no" is not kept.
    expect(soundCanMove(FACTORY_SAMPLE_ID_BASE + 800_000)).toBe(false)
    const late = FACTORY_SAMPLES.find((each) => each !== pad.sample && each !== drone && waysFor(each.sound).length > 0)
    if (!late) throw new Error('The bank has two sounds with a way: this test needs three.')
    arriving.add(late.id)
    expect(soundCanMove(late.id)).toBe(false)
    arriving.clear()
    expect(soundCanMove(late.id)).toBe(true)
    // Through the whole bank: it can where the library lists a way for the sound as written.
    for (const each of FACTORY_SAMPLES) {
      expect(soundCanMove(each.id), each.name).toBe(waysFor(each.sound).length > 0)
    }
  })
})

describe('a sound whose strokes can take chords in turn', () => {
  it('is one with two or more chords to stand on, and no kit, file or take', () => {
    expect(soundTakesChords(pad.sample.id)).toBe(true)
    const kit = FACTORY_SAMPLES.find((each) => each.sound.kit)
    if (!kit) throw new Error('The bank has no sound played on a kit: this test needs one.')
    expect(soundTakesChords(kit.id)).toBe(false)
    expect(soundTakesChords(7)).toBe(false)
    expect(soundTakesChords(FACTORY_SAMPLE_ID_BASE + 800_000)).toBe(false)
    const late = FACTORY_SAMPLES.find((each) => each !== pad.sample && soundDegree(each.sound) !== null && chordMoves(each.sound).length >= 1)
    if (!late) throw new Error('The bank has one sound that takes chords: this test needs two.')
    arriving.add(late.id)
    expect(soundTakesChords(late.id)).toBe(false)
    arriving.clear()
    expect(soundTakesChords(late.id)).toBe(true)
    // Through the whole bank: it can where the library names its chord and has another to move it to.
    for (const each of FACTORY_SAMPLES) {
      expect(soundTakesChords(each.id), each.name).toBe(soundDegree(each.sound) !== null && chordMoves(each.sound).length >= 1)
    }
  })
})
