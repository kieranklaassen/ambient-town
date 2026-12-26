// The notes a bounce plays on the instrument: the latch's held from start to
// end, the chords as the chord player would hand them over, both through the
// router the page uses.

import { describe, expect, it } from 'vitest'

import { NO_NOTES, hasNotes, planNotes, type NoteEvent } from './bounce-notes'
import { ChordPlayer } from './chord-player'
import { DEFAULT_CHORDS, chordDrift, chordParameters, chordShare, type ChordSetup } from './chords'
import { voiceChords } from './lilt/music'
import { midiToFrequency } from './midi'
import { MADE_NOTE_BASE } from './note-maker'
import { NoteRouter } from './play-tools'

const C_MAJOR = { root: 0, scale: 'major' } as const
const KEY_GAIN = 0.4

// Two seconds a chord, held for half of it, no strum or velocity variation.
function parameters(setup: Partial<ChordSetup> = {}, extra: Record<string, number> = {}) {
  return {
    ...chordParameters({ ...DEFAULT_CHORDS, length: 0, ...setup }, C_MAJOR),
    strum: 0,
    humanize: 0,
    gate: 50,
    ...extra,
  }
}

const brief = (events: readonly NoteEvent[]) =>
  events.map((event) => `${event.timeSec} ${event.on ? 'on' : 'off'} ${event.noteId}`)

/** What sounds once every event has gone out. */
function sounding(events: readonly NoteEvent[]): number[] {
  const on = new Set<number>()
  for (const event of events) {
    if (event.on) on.add(event.noteId)
    else on.delete(event.noteId)
  }
  return [...on]
}

describe('planNotes', () => {
  it('has nothing to play without a held note or the chords', () => {
    expect(hasNotes(NO_NOTES)).toBe(false)
    expect(hasNotes({ held: [{ note: 60, gain: null }], chords: null })).toBe(true)
    expect(hasNotes({ held: [], chords: parameters() })).toBe(true)
    expect(planNotes(NO_NOTES, 32, KEY_GAIN)).toEqual([])
  })

  it('holds the latched notes from the start and lets go at the end of the pass', () => {
    const events = planNotes(
      { held: [{ note: 48, gain: null }, { note: 55, gain: 0.9 }], chords: null },
      32,
      KEY_GAIN,
    )
    expect(events).toEqual([
      // A key without velocity takes the instrument's key level, a MIDI note its own.
      { timeSec: 0, on: true, noteId: 48, frequency: midiToFrequency(48), gain: KEY_GAIN },
      { timeSec: 0, on: true, noteId: 55, frequency: midiToFrequency(55), gain: 0.9 },
      { timeSec: 32, on: false, noteId: 48, frequency: 0, gain: 0 },
      { timeSec: 32, on: false, noteId: 55, frequency: 0, gain: 0 },
    ])
  })

  it('holds a latched note as its finger lay on it, the bend in the piece’s tuning', () => {
    const hand = { bend: 2, press: 0.6 }
    const [on, off] = planNotes({ held: [{ note: 48, gain: null, hand }], chords: null }, 32, KEY_GAIN)
    expect(on).toMatchObject({ on: true, noteId: 48, hand })
    expect(off).toMatchObject({ on: false, noteId: 48 })
    // Untouched, it is the event it always was.
    expect(planNotes({ held: [{ note: 48, gain: null }], chords: null }, 32, KEY_GAIN)[0]).not.toHaveProperty('hand')
  })

  it('plays the chords from the first one, on the timeline’s half-second beat', () => {
    const p = parameters()
    const chords = voiceChords(p)
    const events = planNotes({ held: [], chords: p }, 8, KEY_GAIN)
    // Four chords of two seconds, each held for one.
    const expected = chords.flatMap((chord, step) => [
      ...chord.map((note) => `${step * 2} on ${note}`),
      ...chord.map((note) => `${step * 2 + 1} off ${note}`),
    ])
    expect(brief(events)).toEqual(expected)
    const first = events[0]
    expect(first.frequency).toBe(midiToFrequency(chords[0][0]))
    // A chord note is a share of a key press, by its velocity.
    expect(first.gain).toBeCloseTo(KEY_GAIN * chordShare(p.velocity), 12)
    expect(first.gain).toBeLessThan(KEY_GAIN)
  })

  it('lets go of a chord still held where the pass ends', () => {
    const p = parameters({}, { gate: 100 })
    const chords = voiceChords(p)
    const events = planNotes({ held: [], chords: p }, 3, KEY_GAIN)
    expect(sounding(events)).toEqual([])
    // The second chord started at 2 s and is cut at 3 s, not at its own end.
    expect(brief(events).slice(-chords[1].length)).toEqual(chords[1].map((note) => `3 off ${note}`))
    expect(events.every((event) => event.timeSec <= 3)).toBe(true)
  })

  it('shares a voice between a latched note and a chord note of the same pitch', () => {
    const p = parameters()
    const [first] = voiceChords(p)
    const shared = first[0]
    const events = planNotes({ held: [{ note: shared, gain: null }], chords: p }, 8, KEY_GAIN)
    const ofShared = events.filter((event) => event.noteId === shared)
    // Started once by the latch at its level, and not ended by the chord letting go.
    expect(ofShared[0]).toMatchObject({ timeSec: 0, on: true, gain: KEY_GAIN })
    expect(ofShared.filter((event) => event.on && event.timeSec === 0)).toHaveLength(1)
    expect(ofShared.find((event) => !event.on)?.timeSec).toBe(8)
    expect(sounding(events)).toEqual([])
  })

  it('keeps events in time order, strum and velocity variation included', () => {
    const p = { ...chordParameters(DEFAULT_CHORDS, C_MAJOR) }
    const events = planNotes({ held: [{ note: 36, gain: null }], chords: p }, 32, KEY_GAIN)
    const times = events.map((event) => event.timeSec)
    expect(times).toEqual([...times].sort((a, b) => a - b))
    expect(events.every((event) => !event.on || (event.gain > 0 && event.gain <= KEY_GAIN))).toBe(true)
    expect(sounding(events)).toEqual([])
  })

  it('hands over the notes the chord player does live, in the same order, never later than it', () => {
    const p = { ...chordParameters(DEFAULT_CHORDS, C_MAJOR) }
    const seconds = 64
    // The page's wiring: chord player into a router into the instrument.
    const state = { clock: 0 }
    const live: { timeSec: number; on: boolean; noteId: number; gain: number }[] = []
    const router = new NoteRouter({
      noteOn: (noteId, _frequency, gain, share) =>
        live.push({ timeSec: state.clock, on: true, noteId, gain: gain ?? KEY_GAIN * share }),
      noteOff: (noteId) => live.push({ timeSec: state.clock, on: false, noteId, gain: 0 }),
    })
    let tick: (() => void) | null = null
    const player = new ChordPlayer(p, {
      now: () => state.clock,
      timeline: () => state.clock,
      noteOn: (note, velocity) => router.start(note, chordShare(velocity)),
      noteOff: (note) => router.stop(note),
      timer: { set: (fn) => ((tick = fn), 'timer'), clear: () => (tick = null) },
    })
    const step = 0.005
    player.start()
    for (let i = 1; i * step < seconds - 1e-9; i += 1) {
      state.clock = i * step
      tick?.()
    }

    const planned = planNotes({ held: [], chords: p }, seconds, KEY_GAIN).filter(
      (event) => event.timeSec < seconds - step,
    )
    const heard = live.filter((event) => event.timeSec < seconds - step)
    expect(heard.length).toBeGreaterThan(20)
    expect(planned.map(({ on, noteId }) => [on, noteId])).toEqual(
      heard.map(({ on, noteId }) => [on, noteId]),
    )
    planned.forEach((event, index) => {
      expect(event.gain).toBeCloseTo(heard[index].gain, 12)
      // Live, a note waits for the timer's next tick; in a file it is on its beat.
      expect(heard[index].timeSec - event.timeSec).toBeGreaterThanOrEqual(-1e-9)
      expect(heard[index].timeSec - event.timeSec).toBeLessThanOrEqual(step + 1e-9)
    })
  })

  it('tunes the chords as live playing does, each against the chord it starts in, and a note struck again keeps its pitch', () => {
    // The feel's own gate, which ends each chord before the next.
    const p = { ...chordParameters({ ...DEFAULT_CHORDS, degrees: [0, 3, 1, 4] }, C_MAJOR), strum: 0 }
    expect(p.gate).toBeLessThan(100)
    const seconds = 32
    const state = { clock: 0 }
    const live: [number, number][] = []
    const struck: boolean[] = []
    const router = new NoteRouter({
      noteOn: (noteId, frequency) => live.push([noteId, frequency]),
      noteOff: () => {},
    })
    let tick: (() => void) | null = null
    const player = new ChordPlayer(p, {
      now: () => state.clock,
      timeline: () => state.clock,
      noteOn: (note, velocity, again) => {
        struck.push(again === true)
        router.start(note, chordShare(velocity), note, 'app', again)
      },
      noteOff: (note) => router.stop(note),
      timer: { set: (fn) => ((tick = fn), 'timer'), clear: () => (tick = null) },
    })
    router.tuning = () => ({ tuning: 'by-ear', root: 0, chordRoot: player.chordRoot ?? undefined })
    player.start()
    for (let i = 1; i * 0.005 < seconds - 0.01; i += 1) {
      state.clock = i * 0.005
      tick?.()
    }
    const planned = planNotes({ held: [], chords: p, tuning: { tuning: 'by-ear', root: 0 } }, seconds, KEY_GAIN)
      .filter((event) => event.on)
      .slice(0, live.length)
      .map((event): [number, number] => [event.noteId, event.frequency])
    expect(live.length).toBeGreaterThanOrEqual(12)
    expect(planned).toEqual(live)
    // Not Equal: some chord note is off its equal pitch.
    expect(live.some(([note, frequency]) => Math.abs(frequency - midiToFrequency(note)) > 0.1)).toBe(true)
    // A note the chord before struck too sounds at the pitch it had there, not tuned against the new chord.
    const kept = live.flatMap(([note, frequency], index) => {
      if (!struck[index]) return []
      const before = live.slice(0, index).findLast((event) => event[0] === note)
      return [[before?.[1], frequency]]
    })
    expect(kept.length).toBeGreaterThan(0)
    for (const [before, frequency] of kept) expect(frequency).toBe(before)
  })

  it('gives each round of the four chords the chords the plan has for it', () => {
    const home = parameters()
    const moved = parameters({ degrees: [0, 5, 3, 4] })
    const asked: number[] = []
    // Four chords of two seconds: a round is eight seconds.
    const events = planNotes(
      {
        held: [],
        chords: (round) => {
          asked.push(round)
          return round === 1 ? moved : home
        },
      },
      24,
      KEY_GAIN,
    )
    const round = (chords: number[][], from: number) =>
      chords.flatMap((chord, step) => [
        ...chord.map((note) => `${from + step * 2} on ${note}`),
        ...chord.map((note) => `${from + step * 2 + 1} off ${note}`),
      ])
    expect(brief(events)).toEqual([
      ...round(voiceChords(home), 0),
      ...round(voiceChords(moved), 8),
      ...round(voiceChords(home), 16),
    ])
    expect(new Set(asked)).toEqual(new Set([0, 1, 2]))
    expect(sounding(events)).toEqual([])
  })

  it('plans drifting chords the same every time, and as the chord player plays them live', () => {
    const scale = C_MAJOR
    const setup: ChordSetup = { ...DEFAULT_CHORDS, length: 0, drift: true }
    const drift = chordDrift(setup, scale, 7)
    const plan = (at: number) => chordParameters(drift(at), scale)
    const seconds = 48
    const planned = planNotes({ held: [], chords: plan }, seconds, KEY_GAIN)
    expect(planNotes({ held: [], chords: plan }, seconds, KEY_GAIN)).toEqual(planned)
    // Another seed is another plan.
    const other = chordDrift(setup, scale, 8)
    expect(planNotes({ held: [], chords: (at) => chordParameters(other(at), scale) }, seconds, KEY_GAIN)).not.toEqual(
      planned,
    )

    // Live: the player asks for each round as the timeline reaches it.
    const state = { clock: 0 }
    const live: { on: boolean; noteId: number }[] = []
    const router = new NoteRouter({
      noteOn: (noteId) => live.push({ on: true, noteId }),
      noteOff: (noteId) => live.push({ on: false, noteId }),
    })
    let tick: (() => void) | null = null
    const player = new ChordPlayer(plan(0), {
      now: () => state.clock,
      timeline: () => state.clock,
      parametersAt: plan,
      noteOn: (note, velocity) => router.start(note, chordShare(velocity)),
      noteOff: (note) => router.stop(note),
      timer: { set: (fn) => ((tick = fn), 'timer'), clear: () => (tick = null) },
    })
    const step = 0.005
    player.start()
    for (let i = 1; i * step < seconds - 1e-9; i += 1) {
      state.clock = i * step
      tick?.()
    }
    const before = planned.filter((event) => event.timeSec < seconds - step)
    expect(live.length).toBeGreaterThan(40)
    expect(before.map(({ on, noteId }) => [on, noteId])).toEqual(live.slice(0, before.length).map(({ on, noteId }) => [on, noteId]))
  })
})

describe('planNotes for a loop', () => {
  it('holds the latched notes through the join and lets go only at the end', () => {
    const events = planNotes({ held: [{ note: 48, gain: null }], chords: null }, 64, KEY_GAIN, 32)
    expect(brief(events)).toEqual(['0 on 48', '96 off 48'])
  })

  it('plays the end of the piece first, then the piece from its first chord', () => {
    const p = parameters()
    const chords = voiceChords(p)
    // Four chords of two seconds make the piece; its last two seconds lead in.
    const events = planNotes({ held: [], chords: p }, 8, KEY_GAIN, 2)
    const lead = [
      ...chords[3].map((note) => `0 on ${note}`),
      ...chords[3].map((note) => `1 off ${note}`),
    ]
    const piece = chords.flatMap((chord, step) => [
      ...chord.map((note) => `${2 + step * 2} on ${note}`),
      ...chord.map((note) => `${2 + step * 2 + 1} off ${note}`),
    ])
    expect(brief(events)).toEqual([...lead, ...piece])
    expect(sounding(events)).toEqual([])
  })

  it('lets go of a chord that sounds at the join, where the first chord starts', () => {
    // A full gate: each chord is held until the next.
    const p = parameters({}, { gate: 100 })
    const chords = voiceChords(p)
    const events = planNotes({ held: [], chords: p }, 8, KEY_GAIN, 2)
    const atJoin = brief(events).filter((line) => line.startsWith('2 '))
    for (const note of chords[3]) {
      if (!chords[0].includes(note)) expect(atJoin).toContain(`2 off ${note}`)
    }
    for (const note of chords[0]) expect(atJoin).toContain(`2 on ${note}`)
    // What a chord leaves ringing is let go before the next one starts.
    const firstOn = atJoin.findIndex((line) => line.includes(' on '))
    expect(atJoin.slice(firstOn).every((line) => line.includes(' on '))).toBe(true)
  })

  it('leads in with the round the drift is on at the end of the piece', () => {
    const first = parameters()
    const second = parameters({ degrees: [0, 5, 3, 4] })
    // Rounds of eight seconds; the piece is two of them, so the lead-in is from the second.
    const events = planNotes(
      { held: [], chords: (round) => (round === 0 ? first : second) },
      16,
      KEY_GAIN,
      8,
    )
    const leadOns = events.filter((event) => event.on && event.timeSec < 8).map((event) => event.noteId)
    expect(leadOns).toEqual(voiceChords(second).flat())
    const pieceOns = events
      .filter((event) => event.on && event.timeSec >= 8 && event.timeSec < 16)
      .map((event) => event.noteId)
    expect(pieceOns).toEqual(voiceChords(first).flat())
  })

  it('is the piece itself without a lead-in', () => {
    const p = parameters()
    expect(planNotes({ held: [], chords: p }, 8, KEY_GAIN, 0)).toEqual(
      planNotes({ held: [], chords: p }, 8, KEY_GAIN),
    )
  })
})


describe('planNotes through a note maker', () => {
  const MIRROR = { makerId: 'mirror-on-d', params: { mode: 1, level: 1, delay: 0, fold: 0 } }
  const made = (maker: typeof MIRROR & { bypass?: boolean }, parts: string[] = []) => ({ maker, key: { root: 0, steps: [0, 2, 4, 5, 7, 9, 11] }, parts })
  const held = { held: [{ note: 65, gain: 0.5 }], chords: null }

  it('plays what the maker writes of the latched notes, and lets it all go at the end', () => {
    const events = planNotes(held, 32, KEY_GAIN, 0, made(MIRROR))
    const ons = events.filter((event) => event.on)
    expect(ons.map((event) => event.frequency).sort((a, b) => a - b)).toEqual([midiToFrequency(59), midiToFrequency(65)])
    expect(ons.every((event) => event.noteId >= MADE_NOTE_BASE && event.timeSec === 0 && event.part === undefined)).toBe(true)
    expect(sounding(events)).toEqual([])
    expect(events.filter((event) => !event.on).every((event) => event.timeSec === 32)).toBe(true)
  })

  it('names the voice of a note whose voice has an instrument of its own, on and off alike', () => {
    const events = planNotes(held, 4, KEY_GAIN, 0, made(MIRROR, ['mirror']))
    const own = events.filter((event) => event.part === 'mirror')
    expect(own.map((event) => event.on)).toEqual([true, false])
    expect(new Set(own.map((event) => event.noteId)).size).toBe(1)
  })

  it('tunes a written note as the key that came before it', () => {
    const tuning = { tuning: 'just', root: 0 } as const
    const events = planNotes({ ...held, tuning }, 4, KEY_GAIN, 0, made(MIRROR))
    const lowest = Math.min(...events.filter((event) => event.on).map((event) => event.frequency))
    expect(lowest).not.toBeCloseTo(midiToFrequency(59), 3)
    expect(lowest / midiToFrequency(48)).toBeCloseTo(15 / 8, 3)
  })

  it('goes on through a lead-in, and is the notes as they are with a maker that is off', () => {
    const events = planNotes(held, 4, KEY_GAIN, 2, made(MIRROR))
    expect(events.filter((event) => event.on).every((event) => event.timeSec === 0)).toBe(true)
    expect(Math.max(...events.map((event) => event.timeSec))).toBe(6)
    const off = planNotes(held, 4, KEY_GAIN, 0, made({ ...MIRROR, bypass: true }))
    expect(off.filter((event) => event.on).map((event) => event.noteId)).toEqual([65])
  })
})
