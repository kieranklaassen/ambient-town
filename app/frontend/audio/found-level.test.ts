import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { LIMITER_AUTO_GAIN } from './arrangement-score'
import {
  FIRST_READINGS_MS,
  FoundLevel,
  GIVE_UP_MS,
  QUIET_OUTPUT,
  QUIET_POLL_MS,
  RINGING_MS,
  type ListeningLimiter,
} from './found-level'
import { LIMITER_LIFT_METER } from './strip-tools'

/** A limiter as the graph has one: what it was told, and a gain that reads 0 until it is watched, as the real one's does. */
class Limiter implements ListeningLimiter {
  setting = 12
  lift = 12
  watchers = 0
  readonly told: number[] = []

  getParam(name: string): number {
    expect(name).toBe(LIMITER_AUTO_GAIN)
    return this.setting
  }

  setParam(name: string, value: number): void {
    expect(name).toBe(LIMITER_AUTO_GAIN)
    this.told.push(value)
    // Turned off and on with nothing sounding, the device stands at its setting again.
    if (value > 0) this.lift = value
    this.setting = value
  }

  meter(name: string): number {
    expect(name).toBe(LIMITER_LIFT_METER)
    return this.watchers > 0 ? this.lift : 0
  }

  watchMeters(): () => void {
    this.watchers += 1
    return () => {
      this.watchers -= 1
    }
  }

  /** How many times it was told to listen again. */
  get listenedAgain(): number {
    expect(this.told).toEqual(this.told.map((_, index) => (index % 2 === 0 ? 0 : 12)))
    return this.told.length / 2
  }
}

function rig() {
  const limiter = new Limiter()
  const state = { output: 0, playing: false }
  const found = new FoundLevel({
    limiters: () => [limiter],
    outputLevel: () => state.output,
    playing: () => state.playing,
  })
  return { limiter, state, found }
}

const AFTER_FIRST_READINGS = FIRST_READINGS_MS[FIRST_READINGS_MS.length - 1] + 1

beforeEach(() => {
  vi.useFakeTimers()
})

afterEach(() => {
  vi.useRealTimers()
})

describe('another piece takes the field', () => {
  it('has the limiter listen again at once when nothing sounds', () => {
    const { limiter, found } = rig()
    limiter.lift = 0.1
    found.anotherPiece()
    expect(limiter.told).toEqual([0, 12])
    expect(limiter.lift).toBe(12)
    expect(found.owing).toBe(false)
    vi.advanceTimersByTime(GIVE_UP_MS * 2)
    expect(limiter.listenedAgain).toBe(1)
  })

  it('waits for the last piece to ring out, and tells it then', () => {
    const { limiter, state, found } = rig()
    state.output = 0.2
    found.anotherPiece()
    expect(limiter.told).toEqual([])
    expect(found.owing).toBe(true)
    vi.advanceTimersByTime(QUIET_POLL_MS * 20)
    expect(limiter.told).toEqual([])
    state.output = QUIET_OUTPUT / 2
    vi.advanceTimersByTime(QUIET_POLL_MS)
    expect(limiter.listenedAgain).toBe(1)
    expect(found.owing).toBe(false)
  })

  it('tells it when the piece starts to play, whatever still rings, and once more when it has stopped and all is quiet', () => {
    const { limiter, state, found } = rig()
    state.output = 0.2
    found.anotherPiece()
    state.playing = true
    found.played()
    expect(limiter.listenedAgain).toBe(1)
    expect(found.owing).toBe(true)
    // Not in the middle of what it plays, however long that is and whatever gap it has.
    vi.advanceTimersByTime(GIVE_UP_MS * 2)
    state.output = 0
    vi.advanceTimersByTime(GIVE_UP_MS)
    expect(limiter.listenedAgain).toBe(1)
    // Stopped, with its tail still in the air.
    state.playing = false
    state.output = 0.1
    found.stopped()
    vi.advanceTimersByTime(QUIET_POLL_MS * 5)
    expect(limiter.listenedAgain).toBe(1)
    state.output = 0
    vi.advanceTimersByTime(QUIET_POLL_MS)
    expect(limiter.listenedAgain).toBe(2)
    expect(found.owing).toBe(false)
    // And a stop after that is only a stop.
    found.stopped()
    vi.advanceTimersByTime(GIVE_UP_MS)
    expect(limiter.listenedAgain).toBe(2)
  })

  it('is told once when the piece plays after everything had rung out', () => {
    const { limiter, state, found } = rig()
    state.output = 0.2
    found.anotherPiece()
    state.output = 0
    vi.advanceTimersByTime(QUIET_POLL_MS)
    state.playing = true
    state.output = 0.5
    found.played()
    vi.advanceTimersByTime(GIVE_UP_MS)
    expect(limiter.listenedAgain).toBe(1)
  })

  it('tells it over a sound that does not end, and once more when it has', () => {
    const { limiter, state, found } = rig()
    state.output = 0.2
    found.anotherPiece()
    vi.advanceTimersByTime(RINGING_MS - QUIET_POLL_MS)
    expect(limiter.told).toEqual([])
    vi.advanceTimersByTime(QUIET_POLL_MS)
    expect(limiter.listenedAgain).toBe(1)
    expect(found.owing).toBe(true)
    state.output = 0
    vi.advanceTimersByTime(QUIET_POLL_MS)
    expect(limiter.listenedAgain).toBe(2)
    expect(found.owing).toBe(false)
  })

  it('gives up on quiet after a while', () => {
    const { limiter, state, found } = rig()
    state.output = 0.2
    found.anotherPiece()
    vi.advanceTimersByTime(GIVE_UP_MS + QUIET_POLL_MS)
    expect(found.owing).toBe(false)
    state.output = 0
    vi.advanceTimersByTime(GIVE_UP_MS)
    found.stopped()
    expect(limiter.listenedAgain).toBe(1)
  })

  it('does nothing when playing starts and nothing is owed', () => {
    const { limiter, found } = rig()
    found.played()
    expect(limiter.told).toEqual([])
  })
})

describe('an audition while the piece stands still', () => {
  it('that brought the gain down has the limiter listen again', () => {
    const { limiter, found } = rig()
    found.auditionBegan()
    expect(limiter.watchers).toBe(1)
    vi.advanceTimersByTime(AFTER_FIRST_READINGS)
    limiter.lift = 10.2
    found.auditionOver()
    expect(limiter.watchers).toBe(0)
    expect(limiter.listenedAgain).toBe(1)
  })

  it('leaves a level the piece had found, when the audition did not move it', () => {
    const { limiter, found } = rig()
    limiter.lift = 6.4
    found.auditionBegan()
    vi.advanceTimersByTime(3000)
    found.auditionOver()
    expect(limiter.told).toEqual([])
    expect(limiter.watchers).toBe(0)
  })

  it('that brought a found level down has it found again', () => {
    const { limiter, found } = rig()
    limiter.lift = 6.4
    found.auditionBegan()
    vi.advanceTimersByTime(AFTER_FIRST_READINGS)
    limiter.lift = 3
    found.auditionOver()
    expect(limiter.listenedAgain).toBe(1)
  })

  it('takes where the gain stood from its first readings: the first is 0 until a report has come', () => {
    const { limiter, found } = rig()
    limiter.lift = 6.4
    // The meters were not watched, so the reading taken as it begins is 0.
    found.auditionBegan()
    vi.advanceTimersByTime(FIRST_READINGS_MS[0])
    limiter.lift = 5
    vi.advanceTimersByTime(AFTER_FIRST_READINGS)
    found.auditionOver()
    expect(limiter.listenedAgain).toBe(1)
  })

  it('has a limiter that stood at its setting listen again: it may have spent its listening on the audition', () => {
    const { limiter, found } = rig()
    found.auditionBegan()
    vi.advanceTimersByTime(3000)
    found.auditionOver()
    expect(limiter.listenedAgain).toBe(1)
  })

  it('that was over before any reading came changes nothing', () => {
    const { limiter, found } = rig()
    limiter.lift = 6.4
    limiter.meter = () => 0
    found.auditionBegan()
    found.auditionOver()
    expect(limiter.told).toEqual([])
  })

  it('waits for its tail before the limiter is told', () => {
    const { limiter, state, found } = rig()
    found.auditionBegan()
    limiter.lift = 10.2
    state.output = 0.3
    found.auditionOver()
    expect(limiter.told).toEqual([])
    state.output = 0
    vi.advanceTimersByTime(QUIET_POLL_MS)
    expect(limiter.listenedAgain).toBe(1)
  })

  it('that follows another before the limiter was told counts as one that moved it', () => {
    const { limiter, state, found } = rig()
    found.auditionBegan()
    limiter.lift = 10.2
    state.output = 0.3
    found.auditionOver()
    // The next row's Play, with the first still ringing: the gain reads 10.2 before and after.
    found.auditionBegan()
    vi.advanceTimersByTime(RINGING_MS + QUIET_POLL_MS)
    expect(limiter.told).toEqual([])
    state.output = 0
    found.auditionOver()
    expect(limiter.listenedAgain).toBe(1)
  })

  it('is one audition while one thing after another sounds', () => {
    const { limiter, found } = rig()
    found.auditionBegan()
    found.auditionBegan()
    expect(limiter.watchers).toBe(1)
    found.auditionOver()
    found.auditionOver()
    expect(limiter.watchers).toBe(0)
  })

  it('beside a piece that plays is no audition of this kind', () => {
    const { limiter, state, found } = rig()
    state.playing = true
    found.auditionBegan()
    expect(limiter.watchers).toBe(0)
    limiter.lift = 4
    found.auditionOver()
    expect(limiter.told).toEqual([])
  })

  it('begun beside the piece and begun again as the piece stops is watched from there', () => {
    const { limiter, state, found } = rig()
    limiter.lift = 6.4
    state.playing = true
    found.auditionBegan()
    limiter.lift = 5
    // The piece stops and the sound goes on alone: where the gain stood then is what it is held to.
    state.playing = false
    found.stopped()
    found.auditionBegan()
    expect(limiter.watchers).toBe(1)
    vi.advanceTimersByTime(AFTER_FIRST_READINGS)
    found.auditionOver()
    expect(limiter.told).toEqual([])
    // And one that brought it down after the stop has it found again.
    state.playing = true
    found.played()
    found.auditionBegan()
    state.playing = false
    found.stopped()
    found.auditionBegan()
    vi.advanceTimersByTime(AFTER_FIRST_READINGS)
    limiter.lift = 3
    found.auditionOver()
    expect(limiter.listenedAgain).toBe(1)
    expect(limiter.watchers).toBe(0)
  })

  it('begun again as the piece stops with the limiter still owed the telling has it told when the sound has ended', () => {
    const { limiter, state, found } = rig()
    state.output = 0.2
    found.anotherPiece()
    state.playing = true
    found.played()
    expect(limiter.listenedAgain).toBe(1)
    found.auditionBegan()
    state.playing = false
    found.stopped()
    found.auditionBegan()
    // Not while the sound goes on, however long.
    vi.advanceTimersByTime(GIVE_UP_MS * 2)
    expect(limiter.listenedAgain).toBe(1)
    state.output = 0
    found.auditionOver()
    expect(limiter.listenedAgain).toBe(2)
    expect(found.owing).toBe(false)
  })

  it('is judged when the piece starts to play, and the limiter told at once', () => {
    const { limiter, state, found } = rig()
    found.auditionBegan()
    vi.advanceTimersByTime(AFTER_FIRST_READINGS)
    limiter.lift = 9
    state.output = 0.3
    state.playing = true
    found.played()
    expect(limiter.watchers).toBe(0)
    expect(limiter.listenedAgain).toBe(1)
  })

  it('ends when another piece comes, with nothing read from it', () => {
    const { limiter, found } = rig()
    limiter.lift = 6.4
    found.auditionBegan()
    found.anotherPiece()
    expect(limiter.watchers).toBe(0)
    expect(limiter.listenedAgain).toBe(1)
  })
})

describe('dispose', () => {
  it('stops watching and waiting', () => {
    const { limiter, state, found } = rig()
    state.output = 0.3
    found.anotherPiece()
    found.auditionBegan()
    found.dispose()
    expect(limiter.watchers).toBe(0)
    state.output = 0
    vi.advanceTimersByTime(GIVE_UP_MS)
    expect(limiter.told).toEqual([])
  })
})
