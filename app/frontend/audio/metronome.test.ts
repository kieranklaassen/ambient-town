import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import {
  CLICK_AHEAD_SEC,
  CLICK_BAR_HZ,
  CLICK_HZ,
  CLICK_TIMER_MS,
  Metronome,
  clicksDue,
  fieldClickGrid,
  type ClickGrid,
  type ClickTransport,
} from './metronome'
import { DEFAULT_SIGNATURE, setFieldBars, setFieldTempo, setFieldTime } from './tempo'

/**
 * A transport that started at `startedAt` on the audio clock from the start
 * of the piece, at its own speed, as the engine's reads: a position and a
 * pass for a time, and a time for a position of a pass.
 */
function transport(over: { state?: string; lengthSec?: number; loop?: boolean; startedAt?: number; rate?: number } = {}) {
  const lengthSec = over.lengthSec ?? 32
  const looping = over.loop ?? true
  const startedAt = over.startedAt ?? 0
  const rate = over.rate ?? 1
  const listeners = new Set<(change: unknown) => void>()
  const made: ClickTransport & { state: string; change: () => void; listeners: Set<(change: unknown) => void> } = {
    state: over.state ?? 'playing',
    loop: { enabled: looping, lengthSec },
    position(contextTime = 0) {
      const ran = Math.max(0, (contextTime - startedAt) * rate)
      if (!looping) return { positionSec: Math.min(ran, lengthSec), iteration: 0, finished: ran >= lengthSec }
      const iteration = Math.floor(ran / lengthSec)
      return { positionSec: ran - iteration * lengthSec, iteration, finished: false }
    },
    contextTimeAt(positionSec, iteration = 0) {
      return startedAt + ((looping ? iteration * lengthSec : 0) + positionSec) / rate
    },
    onChange(listener) {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
    change: () => listeners.forEach((listener) => listener({ reason: 'seek' })),
    listeners,
  }
  return made
}

/** Four four at 120: a count every half second, four to the bar, a piece of 32 seconds. */
const FOUR: ClickGrid = { stepSec: 0.5, barSteps: 4, endSec: 32 }

const times = (due: readonly { time: number }[]) => due.map((click) => Math.round(click.time * 1000) / 1000)
const bars = (due: readonly { bar: boolean }[]) => due.map((click) => (click.bar ? 'B' : '.')).join('')

describe('clicksDue', () => {
  it('puts a tick on every count from the playhead on, the first of each bar marked', () => {
    const due = clicksDue(transport(), 0, 2.01, FOUR)
    expect(times(due)).toEqual([0, 0.5, 1, 1.5, 2])
    expect(bars(due)).toBe('B...B')
  })

  it('leaves out the end of the stretch, which the next look starts at', () => {
    expect(times(clicksDue(transport(), 0, 1, FOUR))).toEqual([0, 0.5])
    expect(times(clicksDue(transport(), 1, 2, FOUR))).toEqual([1, 1.5])
  })

  it('starts on the next count when the playhead is between two', () => {
    expect(times(clicksDue(transport(), 0.2, 1.3, FOUR))).toEqual([0.5, 1])
  })

  it('takes a count a hair behind the playhead as the one it is on, and plays none late', () => {
    // The clock is a float: half a second can read as a hair over it.
    expect(times(clicksDue(transport(), 0.5000000001, 1.2, FOUR))).toEqual([1])
    expect(times(clicksDue(transport(), 0.4999999999, 1.2, FOUR))).toEqual([0.5, 1])
  })

  it('says nothing while the transport does not play', () => {
    expect(clicksDue(transport({ state: 'paused' }), 0, 4, FOUR)).toEqual([])
    expect(clicksDue(transport({ state: 'stopped' }), 0, 4, FOUR)).toEqual([])
  })

  it('goes on over the end of the loop into the next pass, on a bar', () => {
    const due = clicksDue(transport(), 31.2, 33.1, FOUR)
    expect(times(due)).toEqual([31.5, 32, 32.5, 33])
    expect(bars(due)).toBe('.B..')
  })

  it('stops at the end of a piece that plays through once', () => {
    const once = transport({ loop: false })
    expect(times(clicksDue(once, 31.2, 34, FOUR))).toEqual([31.5])
    expect(clicksDue(once, 32.5, 34, FOUR)).toEqual([])
  })

  it('counts three to the bar in three four, and six eighths in six eight', () => {
    expect(bars(clicksDue(transport({ lengthSec: 24 }), 0, 3.3, { stepSec: 0.5, barSteps: 3, endSec: 24 }))).toBe('B..B..B')
    const eighths = clicksDue(transport({ lengthSec: 24 }), 0, 1.6, { stepSec: 0.25, barSteps: 6, endSec: 24 })
    expect(times(eighths)).toEqual([0, 0.25, 0.5, 0.75, 1, 1.25, 1.5])
    expect(bars(eighths)).toBe('B.....B')
  })

  it('follows a transport that started late, or runs off its own speed', () => {
    expect(times(clicksDue(transport({ startedAt: 10.1 }), 10, 11.2, FOUR))).toEqual([10.1, 10.6, 11.1])
    // The tape at double speed: a count takes half as long on the clock.
    expect(times(clicksDue(transport({ rate: 2 }), 0, 0.6, FOUR))).toEqual([0, 0.25, 0.5])
  })

  it('answers nothing for a count of no length or a stretch of none', () => {
    expect(clicksDue(transport(), 0, 4, { ...FOUR, stepSec: 0 })).toEqual([])
    expect(clicksDue(transport(), 4, 4, FOUR)).toEqual([])
  })
})

describe('fieldClickGrid', () => {
  afterEach(() => {
    setFieldTime('time', DEFAULT_SIGNATURE)
    setFieldTempo(120)
    setFieldBars(16)
  })

  it('counts quarter notes in four four', () => {
    expect(fieldClickGrid()).toEqual({ stepSec: 0.5, barSteps: 4, endSec: 32 })
  })

  it('counts the eighths of six eight, at the tempo the field has', () => {
    setFieldTime('bpm', { beats: 6, unit: 8 })
    setFieldTempo(100)
    setFieldBars(8)
    const grid = fieldClickGrid()
    expect(grid.stepSec).toBeCloseTo(0.3, 10)
    expect(grid.barSteps).toBe(6)
    // Eight bars of three quarter notes at 100 bpm.
    expect(grid.endSec).toBeCloseTo(14.4, 10)
  })
})

/** An audio context as far as the click uses one: a clock, and oscillators and gains that remember what they were told. */
function context() {
  const started: { time: number; hz: number; stopped: boolean }[] = []
  const made = {
    currentTime: 0,
    destination: {},
    createOscillator() {
      const tick = { time: -1, hz: 0, stopped: false }
      return {
        type: 'sine',
        frequency: {
          get value() {
            return tick.hz
          },
          set value(hz: number) {
            tick.hz = hz
          },
        },
        onended: null,
        connect() {},
        disconnect() {},
        start(time: number) {
          tick.time = time
          started.push(tick)
        },
        // The click stops each tick at its end as it puts it down; with no time, it takes the tick back.
        stop(time?: number) {
          if (time === undefined) tick.stopped = true
        },
      }
    },
    createGain() {
      const ramp = () => {}
      return { gain: { setValueAtTime: ramp, linearRampToValueAtTime: ramp, exponentialRampToValueAtTime: ramp }, connect() {}, disconnect() {} }
    },
    started,
  }
  return made
}

describe('Metronome', () => {
  beforeEach(() => vi.useFakeTimers())
  afterEach(() => vi.useRealTimers())

  const heard = (audio: ReturnType<typeof context>) => audio.started.filter((tick) => !tick.stopped)

  function click(audio: ReturnType<typeof context>, playing: ReturnType<typeof transport>) {
    return new Metronome(audio as unknown as BaseAudioContext, playing, () => FOUR, () => false)
  }

  it('puts each tick down once, a little ahead of the clock, as the clock goes on', () => {
    const audio = context()
    const metronome = click(audio, transport())
    metronome.start()
    expect(metronome.running).toBe(true)
    // The first look: the count at the start, which is inside the stretch ahead.
    expect(heard(audio).map((tick) => tick.time)).toEqual([0])
    for (let turn = 0; turn < 80; turn += 1) {
      audio.currentTime += CLICK_TIMER_MS / 1000
      vi.advanceTimersByTime(CLICK_TIMER_MS)
    }
    // Two seconds on, and the stretch ahead of that: every half second once.
    expect(heard(audio).map((tick) => tick.time)).toEqual([0, 0.5, 1, 1.5, 2])
    expect(heard(audio).map((tick) => tick.hz)).toEqual([CLICK_BAR_HZ, CLICK_HZ, CLICK_HZ, CLICK_HZ, CLICK_BAR_HZ])
    expect(2 + CLICK_AHEAD_SEC).toBeLessThan(2.5)
    metronome.stop()
  })

  it('takes back the ticks to come when the transport moves, and puts them down again from where it is', () => {
    const audio = context()
    audio.currentTime = 0.4
    const playing = transport()
    const metronome = click(audio, playing)
    metronome.start()
    expect(heard(audio).map((tick) => tick.time)).toEqual([0.5])
    // A seek: the transport now reads as one that started a little later.
    const later = transport({ startedAt: 0.43 })
    playing.position = later.position
    playing.contextTimeAt = later.contextTimeAt
    playing.change()
    expect(audio.started.map((tick) => tick.stopped)).toEqual([true, false])
    expect(heard(audio).map((tick) => tick.time)).toEqual([0.43])
    metronome.stop()
  })

  it('is silent once stopped, and lets go of the transport', () => {
    const audio = context()
    audio.currentTime = 0.4
    const playing = transport()
    const metronome = click(audio, playing)
    metronome.start()
    expect(heard(audio).map((tick) => tick.time)).toEqual([0.5])
    metronome.stop()
    expect(metronome.running).toBe(false)
    expect(playing.listeners.size).toBe(0)
    audio.currentTime = 3
    vi.advanceTimersByTime(3000)
    // The one put down and not yet heard is taken back, and none follows.
    expect(heard(audio)).toEqual([])
  })

  it('lets a tick that is sounding finish when it is stopped', () => {
    const audio = context()
    const metronome = click(audio, transport())
    metronome.start()
    metronome.stop()
    expect(heard(audio).map((tick) => tick.time)).toEqual([0])
  })

  it('sounds a count once when the transport is eased back with no word of it, as Link eases it, and moves the tick with its beat', () => {
    const audio = context()
    audio.currentTime = 0.4
    const playing = transport()
    const metronome = click(audio, playing)
    metronome.start()
    expect(heard(audio).map((tick) => tick.time)).toEqual([0.5])
    // Twenty milliseconds back: the count that was at 0.5 is now at 0.52, and it is the same count.
    const eased = transport({ startedAt: 0.02 })
    playing.position = eased.position
    playing.contextTimeAt = eased.contextTimeAt
    audio.currentTime += CLICK_TIMER_MS / 1000
    vi.advanceTimersByTime(CLICK_TIMER_MS)
    // One tick still, where the beat now is: the one put down at 0.5 was taken back.
    expect(heard(audio).map((tick) => tick.time)).toEqual([0.52])
    expect(audio.started.length).toBe(2)
    // No further off than a millisecond it is left where it is, and one that is sounding is never moved.
    const hair = transport({ startedAt: 0.0205 })
    playing.position = hair.position
    playing.contextTimeAt = hair.contextTimeAt
    audio.currentTime += CLICK_TIMER_MS / 1000
    vi.advanceTimersByTime(CLICK_TIMER_MS)
    expect(audio.started.length).toBe(2)
    audio.currentTime = 0.53
    const late = transport({ startedAt: 0.05 })
    playing.position = late.position
    playing.contextTimeAt = late.contextTimeAt
    vi.advanceTimersByTime(CLICK_TIMER_MS)
    expect(heard(audio).map((tick) => tick.time)).toEqual([0.52])
    metronome.stop()
  })

  it('asks nothing of the engine for the master while the piece does not play', () => {
    const audio = context()
    const stopped = transport({ state: 'stopped' })
    const asked = vi.fn(() => 0.01)
    const metronome = new Metronome(audio as unknown as BaseAudioContext, stopped, () => FOUR, () => false, asked)
    metronome.start()
    for (let turn = 0; turn < 8; turn += 1) vi.advanceTimersByTime(CLICK_TIMER_MS)
    expect(asked).not.toHaveBeenCalled()
    expect(audio.started).toEqual([])
    stopped.state = 'playing'
    vi.advanceTimersByTime(CLICK_TIMER_MS)
    expect(asked).toHaveBeenCalled()
    expect(heard(audio).map((tick) => tick.time)).toEqual([0.01])
    metronome.stop()
  })

  it('does not lose the tick a transport is eased past', () => {
    const audio = context()
    // The count at 0.5 is the last thing inside the stretch looked at from here, which ends at 0.5.
    audio.currentTime = 0.2
    const playing = transport()
    const metronome = click(audio, playing)
    metronome.start()
    // The stretch ahead ends at the count, which is left to the next look: nothing yet.
    expect(heard(audio)).toEqual([])
    // Thirty milliseconds on, with no word of it: that count is now at 0.47, inside what was looked at already.
    const eased = transport({ startedAt: -0.03 })
    playing.position = eased.position
    playing.contextTimeAt = eased.contextTimeAt
    for (let turn = 0; turn < 16; turn += 1) {
      audio.currentTime += CLICK_TIMER_MS / 1000
      vi.advanceTimersByTime(CLICK_TIMER_MS)
    }
    expect(heard(audio).map((tick) => Math.round(tick.time * 1000) / 1000)).toEqual([0.47])
    metronome.stop()
  })

  it('sounds a count once when the transport says twice in an instant that it moved', () => {
    const audio = context()
    const playing = transport()
    const metronome = click(audio, playing)
    metronome.start()
    // The count at 0 is sounding: it is not taken back, and not put down again.
    playing.change()
    playing.change()
    expect(audio.started.map((tick) => tick.time)).toEqual([0])
    metronome.stop()
  })

  it('sounds the same count again after the transport was put back to it', () => {
    const audio = context()
    const playing = transport()
    const metronome = click(audio, playing)
    metronome.start()
    for (let turn = 0; turn < 44; turn += 1) {
      audio.currentTime += CLICK_TIMER_MS / 1000
      vi.advanceTimersByTime(CLICK_TIMER_MS)
    }
    expect(heard(audio).map((tick) => tick.time)).toEqual([0, 0.5, 1])
    // Put back to the start at 1.1 s on the clock: the count that was at 1.5 goes, and the first count comes again.
    const again = transport({ startedAt: audio.currentTime })
    playing.position = again.position
    playing.contextTimeAt = again.contextTimeAt
    playing.change()
    expect(heard(audio).map((tick) => Math.round(tick.time * 1000) / 1000)).toEqual([0, 0.5, 1, 1.1])
    metronome.stop()
  })

  it('waits as long as the mix takes through the master, so the tick is on the beat as it is heard', () => {
    const audio = context()
    const metronome = new Metronome(audio as unknown as BaseAudioContext, transport(), () => FOUR, () => false, () => 0.02)
    metronome.start()
    for (let turn = 0; turn < 20; turn += 1) {
      audio.currentTime += CLICK_TIMER_MS / 1000
      vi.advanceTimersByTime(CLICK_TIMER_MS)
    }
    expect(heard(audio).map((tick) => Math.round(tick.time * 1000) / 1000)).toEqual([0.02, 0.52])
    metronome.stop()
  })

  it('looks further ahead in a tab nobody is looking at, where its timer runs seldom', () => {
    const audio = context()
    const metronome = new Metronome(audio as unknown as BaseAudioContext, transport(), () => FOUR, () => true)
    metronome.start()
    expect(heard(audio).map((tick) => tick.time)).toEqual([0, 0.5, 1])
    metronome.stop()
  })
})
