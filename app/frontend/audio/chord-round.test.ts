// One round of the piece's chords written out as notes, and the render of an
// instrument playing them: it has to come round without a seam, since the
// stroke it is laid as repeats it. The render runs the real committed modules.

import { describe, expect, it } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { compileFromDisk } from '@/agent/testing'

import { CHORD_LEAD_MAX_SEC, chordRound } from './chord-round'
import { DEFAULT_CHORDS, chordParameters, chordShare, type ChordSetup } from './chords'
import { PRESETS } from './factory'
import { MADE_DEFAULT_PEAK_DB, renderMadeSound } from './made-render'
import { MADE_SAMPLE_ID_BASE, type MadeSound } from './made-sounds'

const C_MAJOR = { root: 0, scale: 'major' as const }
const LIMITS = { bpm: 120, maxSec: 60, maxNotes: 256 }
const round = (setup: Partial<ChordSetup> = {}, limits: Partial<typeof LIMITS> = {}, hold: number | null = null) =>
  chordRound(chordParameters({ ...DEFAULT_CHORDS, ...setup }, C_MAJOR, hold), { ...LIMITS, ...limits })
/** The pitches that start inside a stretch of seconds, low to high. */
const pitches = (notes: readonly { note: number; atSec: number }[], from: number, to: number) =>
  notes
    .filter((note) => note.atSec >= from - 1e-9 && note.atSec < to - 1e-9)
    .map((note) => note.note)
    .sort((a, b) => a - b)

describe('chordRound', () => {
  it('is the four chords, eight seconds each at 120, after eight seconds of the last one', () => {
    const { notes, leadSec, durationSec, chords } = round()
    expect({ leadSec, durationSec, chords }).toEqual({ leadSec: 8, durationSec: 32, chords: 4 })
    // C, Em, Am, F in the default loop: each chord is other notes than the one before.
    const each = [0, 1, 2, 3].map((chord) => pitches(notes, leadSec + chord * 8, leadSec + (chord + 1) * 8))
    for (const chord of each) expect(chord.length).toBeGreaterThanOrEqual(3)
    expect(new Set(each.map((chord) => chord.join())).size).toBe(4)
    // The lead-in is the last chord: what rings on when the round comes back to its start.
    expect(pitches(notes, 0, leadSec)).toEqual(each[3])
  })

  it('holds each sustained chord for its whole length and no further', () => {
    const { notes, leadSec, durationSec } = round()
    for (const note of notes) {
      expect(note.durSec).toBeGreaterThan(0)
      expect(note.atSec + note.durSec).toBeLessThanOrEqual(leadSec + durationSec + 1e-9)
      expect(note.atSec).toBeLessThan(leadSec + durationSec)
    }
    // Nothing of the lead-in is still held when the round starts.
    for (const note of notes.filter((one) => one.atSec < leadSec - 1e-9)) {
      expect(note.atSec + note.durSec).toBeLessThanOrEqual(leadSec + 1e-9)
    }
  })

  it('gives each note the share of a key press the chords have when they play live', () => {
    const p = chordParameters(DEFAULT_CHORDS, C_MAJOR)
    const { notes } = round()
    const spread = Math.max(1, p.humanize ?? 0)
    for (const note of notes) {
      expect(note.gain).toBeGreaterThan(0)
      expect(note.gain).toBeLessThanOrEqual(1)
      expect(Math.abs(note.gain! - chordShare(p.velocity))).toBeLessThanOrEqual(chordShare(spread) + 1e-9)
    }
  })

  it('follows the tempo: the same chords take twice as long at 60', () => {
    const slow = round({ length: 1 }, { bpm: 60 })
    expect(slow).toMatchObject({ durationSec: 32, leadSec: 8, chords: 4 })
  })

  it('stops at the last whole chord that fits, and leads in with that one', () => {
    const { notes, leadSec, durationSec, chords } = round({}, { maxSec: 16 })
    expect({ leadSec, durationSec, chords }).toEqual({ leadSec: 8, durationSec: 16, chords: 2 })
    const whole = round()
    const second = pitches(whole.notes, whole.leadSec + 8, whole.leadSec + 16)
    expect(pitches(notes, 0, leadSec)).toEqual(second)
    // Room for less than one chord is still one chord: the stroke cuts it where the piece ends.
    expect(round({}, { maxSec: 3 })).toMatchObject({ durationSec: 8, chords: 1 })
  })

  it('leads in with no more than the end of a long chord', () => {
    const { notes, leadSec, durationSec, chords } = round({ length: 3 }, { maxSec: 60 })
    // Sixteen seconds a chord: three fit in a minute.
    expect({ leadSec, durationSec, chords }).toEqual({ leadSec: CHORD_LEAD_MAX_SEC, durationSec: 48, chords: 3 })
    const lead = notes.filter((note) => note.atSec < leadSec - 1e-9)
    expect(lead.length).toBeGreaterThanOrEqual(3)
    for (const note of lead) {
      expect(note.atSec).toBe(0)
      expect(note.durSec).toBeLessThanOrEqual(CHORD_LEAD_MAX_SEC + 1e-9)
    }
  })

  it('plays the rhythm the Chords device has: a hit on every beat in quarters', () => {
    const sustained = round()
    const quarters = round({ rhythm: 2 })
    expect(quarters).toMatchObject({ leadSec: 8, durationSec: 32, chords: 4 })
    // A beat is half a second at 120: sixteen hits a chord where sustained has one.
    expect(quarters.notes.length).toBe(sustained.notes.length * 16)
    const beats = new Set(quarters.notes.map((note) => Math.floor(note.atSec / 0.5 + 1e-6)))
    expect(beats.size).toBe(80)
    // A hit ends before the next one starts.
    for (const note of quarters.notes) expect(note.durSec).toBeLessThanOrEqual(0.5 + 1e-9)
  })

  it('keeps to the number of notes a made sound may hold, by leaving chords off the end', () => {
    const eighths = round({ rhythm: 3 }, { maxNotes: 256 })
    expect(eighths.notes.length).toBeLessThanOrEqual(256)
    expect(eighths.chords).toBeLessThan(4)
    expect(eighths.durationSec).toBe(eighths.chords * 8)
    // However few are allowed, the first chord is there.
    const one = round({ rhythm: 3 }, { maxNotes: 1 })
    expect(one).toMatchObject({ chords: 1, durationSec: 8 })
  })

  it('stays on the held chord in all four places while Hold is on', () => {
    const { notes, leadSec } = round({}, {}, 2)
    const each = [0, 1, 2, 3].map((chord) => pitches(notes, leadSec + chord * 8, leadSec + (chord + 1) * 8))
    expect(new Set(each.map((chord) => chord.join())).size).toBe(1)
    expect(each[0]).toEqual(pitches(round().notes, 8 + 16, 8 + 24))
  })
})

describe('an instrument rendered playing the round', () => {
  const RATE = 48_000
  const context = { sampleRate: RATE, compile: compileFromDisk }
  const rms = (audio: PlanarAudio, from: number, to: number) => {
    const samples = audio.channels[0].subarray(Math.round(from * RATE), Math.round(to * RATE))
    return Math.sqrt(samples.reduce((sum, value) => sum + value * value, 0) / samples.length)
  }
  const largestStep = (samples: Float32Array) => {
    let largest = 0
    for (let i = 1; i < samples.length; i += 1) largest = Math.max(largest, Math.abs(samples[i] - samples[i - 1]))
    return largest
  }

  function recipe(presetId: string, over: Partial<MadeSound> = {}): MadeSound {
    const preset = PRESETS.find((one) => one.id === presetId)!
    // Two-second chords, so the render is short: 4 s of lead-in at most would be the whole chord.
    const played = chordRound(chordParameters({ ...DEFAULT_CHORDS, length: 0 }, C_MAJOR), LIMITS)
    return {
      sampleId: MADE_SAMPLE_ID_BASE,
      name: preset.name,
      kind: 'pad',
      description: '',
      patch: { id: 'sound', name: preset.name, category: 'made', description: '', instrument: preset.instrument, effects: preset.effects },
      notes: played.notes,
      source: null,
      durationSec: played.durationSec,
      skipSec: played.leadSec,
      loopCrossfadeSec: 0.1,
      fadeOutSec: 0,
      peakDb: MADE_DEFAULT_PEAK_DB,
      ...over,
    }
  }

  it('comes round without a step, and starts with the last chord still ringing', async () => {
    const sound = recipe('sine-concert-hall')
    const audio = await renderMadeSound(sound, context)
    expect(audio.channels[0]).toHaveLength(sound.durationSec * RATE)
    const samples = audio.channels[0]
    // From the last sample back to the first is no bigger a step than any inside the sound.
    expect(Math.abs(samples[0] - samples.at(-1)!)).toBeLessThanOrEqual(largestStep(samples))
    // The end is not faded away: the stroke repeats it, and the next round starts on top of its tail.
    expect(rms(audio, sound.durationSec - 0.05, sound.durationSec)).toBeGreaterThan(rms(audio, 3, 4) / 20)
    // The lead-in alone, with nothing played in the round: what is kept starts with the
    // last chord ringing in the hall and dies away from there.
    const tail = await renderMadeSound({ ...sound, notes: sound.notes.filter((note) => note.atSec < sound.skipSec - 1e-9), loopCrossfadeSec: 0 }, context)
    expect(rms(tail, 0, 0.3)).toBeGreaterThan(0)
    expect(rms(tail, 0, 0.3)).toBeGreaterThan(rms(tail, 2, 2.3) * 3)
  }, 60_000)
})
