import { Transport } from '@kieranklaassen/live-mix'
import { describe, expect, it } from 'vitest'

import { ChordPlayer, timelineSeconds } from './chord-player'
import { DEFAULT_CHORDS, chordParameters, type ChordSetup } from './chords'
import { voiceChords } from './lilt/music'
import { DEFAULT_BPM, setFieldTempo } from './tempo'

const C_MAJOR = { root: 0, scale: 'major' } as const

// Two seconds a chord, no strum or velocity variation: easy to read off.
function parameters(setup: Partial<ChordSetup> = {}) {
  return { ...chordParameters({ ...DEFAULT_CHORDS, length: 0, ...setup }, C_MAJOR), strum: 0, humanize: 0, gate: 50 }
}

function rig(p = parameters(), parametersAt?: (round: number) => ReturnType<typeof parameters>) {
  const state = { clock: 100, timeline: null as number | null, ticking: 0, speed: 1 }
  const events: string[] = []
  const steps: number[] = []
  const rounds: number[] = []
  let callback: (() => void) | null = null
  const player = new ChordPlayer(p, {
    now: () => state.clock,
    timeline: () => state.timeline,
    speed: () => state.speed,
    noteOn: (note, velocity) => events.push(`on ${note} ${velocity}`),
    noteOff: (note) => events.push(`off ${note}`),
    onStep: (step) => steps.push(step),
    onRound: (round) => rounds.push(round),
    parametersAt,
    timer: {
      set: (fn) => {
        callback = fn
        state.ticking += 1
        return 'timer'
      },
      clear: (handle) => {
        expect(handle).toBe('timer')
        callback = null
        state.ticking -= 1
      },
    },
  })
  /** Moves the clock (and the timeline, if it runs) on and lets the timer fire. */
  const advance = (seconds: number, step = 0.005) => {
    const end = state.clock + seconds
    while (state.clock < end - 1e-9) {
      const delta = Math.min(step, end - state.clock)
      state.clock += delta
      if (state.timeline !== null) state.timeline += delta * state.speed
      callback?.()
    }
  }
  return { state, events, steps, rounds, player, advance }
}

const ons = (chord: number[], velocity = 76) => chord.map((note) => `on ${note} ${velocity}`)
const offs = (chord: number[]) => chord.map((note) => `off ${note}`)

describe('ChordPlayer', () => {
  it('starts with the first chord at once and walks the four on the clock', () => {
    const p = parameters()
    const chords = voiceChords(p)
    const { events, steps, player, advance, state } = rig(p)
    expect(player.playing).toBe(false)
    player.start()
    expect(player.playing).toBe(true)
    expect(events).toEqual(ons(chords[0]))
    expect(steps).toEqual([0])
    advance(0.99)
    expect(events).toEqual(ons(chords[0]))
    advance(0.02)
    expect(events).toEqual([...ons(chords[0]), ...offs(chords[0])])
    advance(7)
    expect(events).toEqual(chords.flatMap((chord) => [...ons(chord), ...offs(chord)]).concat(ons(chords[0])))
    expect(steps).toEqual([0, 1, 2, 3, 0])
    expect(state.ticking).toBe(1)
  })

  it('says how far the chord that sounds is through its length', () => {
    const { player, advance, state } = rig()
    expect(player.progress).toBe(0)
    player.start()
    expect(player.progress).toBeCloseTo(0, 3)
    advance(0.5)
    expect(player.progress).toBeCloseTo(0.25, 3)
    // The second chord begins from nothing again.
    advance(1.6)
    expect(player.progress).toBeCloseTo(0.05, 3)
    // On the timeline it is the timeline's place that counts: 7.5 s in, three quarters through the fourth.
    state.timeline = 7.5
    advance(0.005)
    expect(player.progress).toBeCloseTo(0.7525, 3)
    // A chord four times as long is a quarter as far.
    player.parameters = parameters({ length: 2 })
    advance(0.005)
    expect(player.progress).toBeCloseTo(7.51 / 8, 3)
    player.stop()
    expect(player.progress).toBe(0)
  })

  it('stops by ending what sounds, and starts again from the first chord', () => {
    const p = parameters()
    const chords = voiceChords(p)
    const { events, steps, player, advance, state } = rig(p)
    player.start()
    player.start()
    advance(2.5)
    events.length = 0
    player.stop()
    expect(events).toEqual(offs(chords[1]))
    expect(steps).toEqual([0, 1, -1])
    expect(state.ticking).toBe(0)
    player.stop()
    player.tick()
    expect(events).toHaveLength(3)
    advance(3)
    player.start()
    expect(events.slice(3)).toEqual(ons(chords[0]))
    expect(steps).toEqual([0, 1, -1, 0])
  })

  it('is late by no more than a tick, however coarse the timer', () => {
    const p = parameters()
    const chords = voiceChords(p)
    const { events, player, advance } = rig(p)
    player.start()
    // A timer firing every 0.3 s still plays every event, in order.
    advance(8.1, 0.3)
    expect(events).toEqual(chords.flatMap((chord) => [...ons(chord), ...offs(chord)]).concat(ons(chords[0])))
  })

  it('joins the timeline where it is, follows it, and picks a jump up where it lands', () => {
    const p = parameters({ length: 2 })
    const chords = voiceChords(p)
    const { events, steps, player, advance, state } = rig({ ...p, gate: 90 })
    // 11 s into the first pass: three seconds into the second 8-second chord.
    state.timeline = 11
    player.start()
    expect(events).toEqual(ons(chords[1]))
    expect(steps).toEqual([1])
    advance(5.01)
    expect(events).toEqual([...ons(chords[1]), ...offs(chords[1]), ...ons(chords[2])])
    // A jump of one whole loop lands in the same place in the chords, and strikes that chord again.
    events.length = 0
    state.timeline += 32
    advance(0.01)
    expect(events).toEqual([...offs(chords[2]), ...ons(chords[2])])
    expect(steps).toEqual([1, 2])
  })

  it('carries on by the clock when the timeline stops, and jumps to it when it starts', () => {
    const p = { ...parameters({ length: 2 }), gate: 90 }
    const chords = voiceChords(p)
    const { events, steps, player, advance, state } = rig(p)
    state.timeline = 0
    player.start()
    advance(3)
    // Stop on the timeline: the first chord holds, and the second arrives on time.
    state.timeline = null
    advance(4.5)
    expect(events).toEqual([...ons(chords[0]), ...offs(chords[0])])
    advance(0.6)
    expect(events).toEqual([...ons(chords[0]), ...offs(chords[0]), ...ons(chords[1])])
    // Play from the top: the timeline's first chord, now.
    events.length = 0
    state.timeline = 0
    advance(0.005)
    expect(events).toEqual([...offs(chords[1]), ...ons(chords[0])])
    expect(steps).toEqual([0, 1, 0])
  })

  it('follows a timeline that runs fast or slow, as tape pushed by hand does, without striking a chord twice', () => {
    const p = { ...parameters({ length: 2 }), gate: 90 }
    const chords = voiceChords(p)
    const { events, steps, rounds, player, advance, state } = rig(p)
    state.timeline = 0
    player.start()
    state.speed = 1.06
    // Eight seconds of timeline a chord: the second comes sooner on the clock.
    advance(8 / 1.06 - 0.01)
    expect(events).toEqual([...ons(chords[0]), ...offs(chords[0])])
    advance(0.02)
    expect(events).toEqual([...ons(chords[0]), ...offs(chords[0]), ...ons(chords[1])])
    state.speed = 0.94
    advance(8 / 0.94 + 0.02)
    expect(steps).toEqual([0, 1, 2])
    // Played through at whatever speed, the four come round to their second round once.
    state.speed = 1.03
    advance(16 / 1.03 + 0.05)
    expect(steps).toEqual([0, 1, 2, 3, 0])
    expect(rounds).toEqual([0, 1])
  })

  it('takes a speed on its way from one to another for no jump, however coarse the timer', () => {
    const p = { ...parameters({ length: 2 }), gate: 90 }
    const chords = voiceChords(p)
    const { events, player, advance, state } = rig(p)
    state.timeline = 0
    player.start()
    advance(1)
    // The hand pushes between two ticks a third of a second apart: the timeline
    // has run at something between the two speeds, here halfway.
    state.clock += 0.3
    state.timeline += 0.3 * 1.03
    state.speed = 1.06
    player.tick()
    advance(1, 0.3)
    state.clock += 0.3
    state.timeline += 0.3 * 0.99
    state.speed = 0.94
    player.tick()
    advance(1, 0.3)
    expect(events).toEqual(ons(chords[0]))
  })

  it('still takes a move of the timeline for one while the tape drifts', () => {
    const p = { ...parameters({ length: 2 }), gate: 90 }
    const chords = voiceChords(p)
    const { events, player, advance, state } = rig(p)
    state.timeline = 0
    player.start()
    state.speed = 1.05
    advance(2)
    events.length = 0
    // Moved on by a tenth of a second: more than any drift makes of one tick.
    state.timeline! += 0.1
    advance(0.005)
    expect(events).toEqual([...offs(chords[0]), ...ons(chords[0])])
    // And back to the top.
    events.length = 0
    state.timeline = 0
    advance(0.005)
    expect(events).toEqual([...offs(chords[0]), ...ons(chords[0])])
  })

  it('goes by the clock alone once the timeline stops, whatever speed it was at', () => {
    const p = { ...parameters({ length: 2 }), gate: 90 }
    const chords = voiceChords(p)
    const { events, player, advance, state } = rig(p)
    state.timeline = 0
    player.start()
    state.speed = 1.06
    advance(3)
    // 3.18 s in. Stopped: the speed means nothing off the timeline, and the
    // second chord is due 4.82 s later by the clock.
    state.timeline = null
    advance(4.7)
    expect(events).toEqual([...ons(chords[0]), ...offs(chords[0])])
    advance(0.2)
    expect(events).toEqual([...ons(chords[0]), ...offs(chords[0]), ...ons(chords[1])])
  })

  it('plays a change of chords: at once on a held chord, on the next hit of a pulse', () => {
    const held = { ...parameters({ length: 2 }), gate: 90 }
    const { events, player, advance } = rig(held)
    player.start()
    advance(1)
    events.length = 0
    const next = { ...held, degree1: 3 }
    player.parameters = next
    advance(0.005)
    expect(events).toEqual([...offs(voiceChords(held)[0]), ...ons(voiceChords(next)[0])])

    const pulsed = parameters({ rhythm: 2 })
    const pulse = rig(pulsed)
    pulse.player.start()
    pulse.advance(0.3)
    pulse.events.length = 0
    const changed = { ...pulsed, degree1: 3 }
    pulse.player.parameters = changed
    pulse.advance(0.1)
    expect(pulse.events).toEqual([])
    pulse.advance(0.11)
    expect(pulse.events).toEqual(ons(voiceChords(changed)[0]))
  })

  it('says which round of the four chords is playing, counted from the start of the piece', () => {
    const { state, steps, rounds, player, advance } = rig()
    expect(rounds).toEqual([])
    player.start()
    expect(rounds).toEqual([0])
    advance(7.99)
    expect(rounds).toEqual([0])
    advance(0.02)
    expect(steps).toEqual([0, 1, 2, 3, 0])
    expect(rounds).toEqual([0, 1])
    // Once a time round, not once a tick.
    advance(8)
    expect(rounds).toEqual([0, 1, 2])
    // The timeline says where the piece is: 100 seconds in is the thirteenth time round.
    state.timeline = 100
    advance(0.01)
    expect(rounds.at(-1)).toBe(12)
    expect(player.roundWith(parameters())).toBe(12)
    // Chords four times as long have come round a quarter as often.
    expect(player.roundWith(parameters({ length: 2 }))).toBe(3)
    // Moved back, the round is the one that place had.
    state.timeline = 9
    advance(0.01)
    expect(rounds.at(-1)).toBe(1)
    player.stop()
    expect(rounds.at(-1)).toBe(-1)
    expect(player.roundWith(parameters())).toBe(0)
  })

  it('plays each round as it is given for it, each side of where the four come round', () => {
    const home = { ...parameters(), gate: 90 }
    const moved = { ...home, degree1: 3 }
    const asked: number[] = []
    const { events, player, advance, state } = rig(home, (round) => {
      asked.push(round)
      return round % 2 === 0 ? home : moved
    })
    player.start()
    expect(events).toEqual(ons(voiceChords(home)[0]))
    advance(7.7)
    events.length = 0
    // One coarse step over the end of the round: its last chord ends as the round had it, the next starts as its own.
    advance(0.4, 0.4)
    expect(events).toEqual([...offs(voiceChords(home)[3]), ...ons(voiceChords(moved)[0])])
    expect(new Set(asked)).toEqual(new Set([0, 1]))
    // The same round again plays the same chords: it is asked for by its number.
    events.length = 0
    state.timeline = 16.5
    advance(0.01)
    expect(events).toEqual([...offs(voiceChords(moved)[0]), ...ons(voiceChords(home)[0])])
    expect(asked.at(-1)).toBe(2)
  })

  it('keeps its beat off the timeline when the tempo moves, as the timeline does', () => {
    const p = { ...parameters(), gate: 90 }
    const chords = voiceChords(p)
    const { events, steps, rounds, player, advance } = rig(p)
    try {
      player.start()
      // Three seconds at 120: six beats, half way through the second chord.
      advance(3)
      expect(events).toEqual([...ons(chords[0]), ...offs(chords[0]), ...ons(chords[1])])
      // Half the tempo: the chord goes on sounding, and has two beats left, at a second each.
      setFieldTempo(60)
      advance(1.5)
      expect(events).toEqual([...ons(chords[0]), ...offs(chords[0]), ...ons(chords[1])])
      expect(player.progress).toBeCloseTo(0.875, 2)
      advance(0.6)
      expect(events.slice(-chords[2].length)).toEqual(ons(chords[2]))
      expect(steps).toEqual([0, 1, 2])
      // A little faster, as a Link session nudges it: nothing is struck again.
      events.length = 0
      setFieldTempo(61)
      advance(0.1)
      expect(events).toEqual([])
      expect(rounds).toEqual([0])
    } finally {
      setFieldTempo(DEFAULT_BPM)
    }
  })

  it('does not replay what it missed after the page slept', () => {
    const p = parameters({ rhythm: 3 })
    const { events, player, advance, state } = rig(p)
    player.start()
    advance(0.1)
    events.length = 0
    // A minute with no timer: 240 eighth-note hits that must not all fire now.
    state.clock += 60
    player.tick()
    expect(events.length).toBeLessThanOrEqual(6)
  })
})

describe('timelineSeconds through a change of speed', () => {
  it('goes on counting passes from Stop, not from where the transport was pinned again', () => {
    let now = 0
    const transport = new Transport({ now: () => now, loop: { enabled: true, lengthSec: 32 } })
    transport.start()
    const since = transport.anchor!.iteration
    now = 40
    expect(timelineSeconds(transport, now)).toBe(40)
    // A hand on the tape: the transport is pinned again, on its second pass.
    transport.setRate(1.05)
    expect(transport.anchor!.iteration).toBe(since + 1)
    expect(timelineSeconds(transport, now)).toBeCloseTo(40, 9)
    now = 50
    expect(timelineSeconds(transport, now)).toBeCloseTo(40 + 10 * 1.05, 9)
  })
})

describe('timelineSeconds', () => {
  it('is null unless the timeline plays, and counts the passes gone by since Stop', () => {
    let now = 10
    const transport = new Transport({ now: () => now, loop: { enabled: true, lengthSec: 32 } })
    expect(timelineSeconds(transport, now)).toBeNull()
    transport.start()
    expect(timelineSeconds(transport, now)).toBe(0)
    expect(timelineSeconds(transport, 13.5)).toBe(3.5)
    // Round the loop: the second pass carries on at 32.
    expect(timelineSeconds(transport, 10 + 35)).toBe(35)
    expect(timelineSeconds(transport, 10 + 70)).toBe(70)
    now = 45
    transport.pause()
    expect(timelineSeconds(transport, now)).toBeNull()
    // Starting again and moving stay in the pass: 3 s into the second, then 20 s into it.
    now = 60
    transport.start()
    expect(timelineSeconds(transport, 61)).toBe(36)
    now = 61
    transport.seek(20)
    expect(timelineSeconds(transport, 63)).toBe(32 + 22)
    expect(timelineSeconds(transport, 63 + 32)).toBe(64 + 22)
    // A pass gone to by hand is where the piece is.
    now = 63
    transport.setPass(9)
    expect(timelineSeconds(transport, 64)).toBe(9 * 32 + 23)
    // Stop goes back to the first pass.
    transport.stop()
    expect(timelineSeconds(transport, 64)).toBeNull()
    transport.start()
    expect(timelineSeconds(transport, now)).toBe(0)
  })

  it('stops counting where a timeline with its loop off ends', () => {
    let now = 0
    const transport = new Transport({ now: () => now, loop: { enabled: false, lengthSec: 32 } })
    transport.start()
    expect(timelineSeconds(transport, 31)).toBe(31)
    expect(timelineSeconds(transport, 33)).toBeNull()
    const endless = new Transport({ now: () => now, loop: { enabled: true, lengthSec: Infinity } })
    endless.start()
    now = 500
    expect(timelineSeconds(endless, now)).toBe(500)
  })
})
