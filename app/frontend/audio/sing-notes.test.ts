import { describe, expect, it } from 'vitest'

import type { ScaleLock } from './play-tools'
import { NoteSettler, SING_RELEASE_WINDOWS, SING_SETTLE_WINDOWS, pulledNote, stepWait, sungNote, type SingEvent } from './sing-notes'

const C_MAJOR: ScaleLock = { root: 0, scale: 'major' }

/** Runs a line of pitches through a settler, one a window, and lists what began and ended. */
function follow(line: readonly (number | null)[], lock: ScaleLock | null = C_MAJOR): SingEvent[] {
  const settler = new NoteSettler({ snap: (midi) => sungNote(midi, lock) })
  return line.flatMap((midi, window) => settler.push(midi, window))
}

const held = (midi: number | null, windows: number) => Array.from({ length: windows }, () => midi)
const brief = (events: readonly SingEvent[]) => events.map((event) => (event.type === 'on' ? `on ${event.pitch} @${event.window}` : `off @${event.window}`))

describe('sungNote', () => {
  it('takes the nearest key, and with a lock the nearest note of the key', () => {
    expect(sungNote(60.4, null)).toBe(60)
    expect(sungNote(60.6, null)).toBe(61)
    expect(sungNote(60.6, C_MAJOR)).toBe(60)
    expect(sungNote(63.2, C_MAJOR)).toBe(62)
    expect(sungNote(66, { root: 9, scale: 'minor-pentatonic' })).toBe(67)
  })

  it('stays on the keyboard', () => {
    expect(sungNote(3, null)).toBe(24)
    expect(sungNote(140, null)).toBe(108)
  })
})

describe('NoteSettler', () => {
  it('begins a note once the pitch has stayed put, from where it first was there', () => {
    const events = follow([...held(null, 3), ...held(64.1, 12), ...held(null, 10)])
    expect(brief(events)).toEqual(['on 64 @3', `off @15`])
    // It is known a few windows after it began.
    expect(SING_SETTLE_WINDOWS).toBeGreaterThan(2)
  })

  it('sings through vibrato and drift as one note', () => {
    // Half a semitone either way, six times a second, coming in as a voice's does once the note stands: wide for a voice.
    const wobble = Array.from({ length: 200 }, (_, index) => 67.2 + 0.5 * Math.min(1, index / 25) * Math.sin(index / 2.5))
    for (const lock of [C_MAJOR, null]) {
      const events = follow(wobble, lock)
      expect(events.map((event) => event.type)).toEqual(['on'])
      expect(events[0]).toMatchObject({ pitch: 67 })
    }
  })

  it('takes a slow slide that never leaves the note for the notes it passes', () => {
    // Three and a half semitones over three seconds.
    const slide = Array.from({ length: 260 }, (_, index) => 60 + (3.5 * index) / 259)
    const events = follow(slide, null).filter((event) => event.type === 'on')
    expect(events.map((event) => (event as { pitch: number }).pitch)).toEqual([60, 61, 62, 63])
  })

  it('makes a slide between two notes nobody\'s note', () => {
    const slide = Array.from({ length: 6 }, (_, index) => 60 + ((index + 1) * 7) / 7)
    const events = follow([...held(60, 10), ...slide, ...held(67, 10)])
    expect(brief(events)).toEqual(['on 60 @0', 'off @16', 'on 67 @16'])
  })

  it('snaps to the key, and takes a pitch between two keys for the one the snap says', () => {
    // E flat in C major goes down to D.
    expect(brief(follow(held(63.1, 8)))).toEqual(['on 62 @0'])
    // With no lock it is the nearest key.
    expect(brief(follow(held(63.1, 8), null))).toEqual(['on 63 @0'])
  })

  it('does not strike the same note again when the voice settles a little off it', () => {
    // 60.2, then 61.2: in C major both are C.
    const events = follow([...held(60.2, 8), ...held(61.2, 8), ...held(62.3, 8)])
    expect(brief(events)).toEqual(['on 60 @0', 'off @16', 'on 62 @16'])
  })

  it('sings through a gap shorter than the release, and ends on a longer one', () => {
    const short = follow([...held(65, 8), ...held(null, SING_RELEASE_WINDOWS - 1), ...held(65, 8)])
    expect(brief(short)).toEqual(['on 65 @0'])
    const long = follow([...held(65, 8), ...held(null, SING_RELEASE_WINDOWS), ...held(65, 8)])
    expect(brief(long)).toEqual(['on 65 @0', 'off @8', `on 65 @${8 + SING_RELEASE_WINDOWS}`])
  })

  it('takes no note from a pitch that never stays put', () => {
    const jumpy = Array.from({ length: 40 }, (_, index) => 55 + (index % 4) * 3)
    expect(follow(jumpy)).toEqual([])
  })

  it('ends what sounds when it is told the listening is over', () => {
    const settler = new NoteSettler({ snap: (midi) => sungNote(midi, null) })
    held(70, 6).forEach((midi, window) => settler.push(midi, window))
    expect(settler.sounding).toBe(true)
    expect(settler.end(6)).toEqual([{ type: 'off', window: 6 }])
    expect(settler.sounding).toBe(false)
    expect(settler.end(7)).toEqual([])
  })
})

describe('pulledNote', () => {
  it('goes all the way to its note, part of the way, or stays where it was sung', () => {
    expect(pulledNote(60.4, 60, 1)).toBe(60)
    expect(pulledNote(60.4, 60, 0.5)).toBe(60.2)
    expect(pulledNote(60.4, 60, 0)).toBe(60.4)
    expect(pulledNote(63.2, 62, 0.25)).toBe(62.9)
  })

  it('is a pitch to the cent, on the keyboard, whatever the amount', () => {
    expect(pulledNote(60.123456, 60, 0)).toBe(60.12)
    expect(pulledNote(3, 24, 0)).toBe(24)
    expect(pulledNote(60.4, 60, 7)).toBe(60)
    expect(pulledNote(60.4, 60, -1)).toBe(60.4)
  })
})

describe('stepWait', () => {
  const grid = 0.125
  const base = { gridSec: grid, amount: 1, earlierSec: 0.08 }

  it('holds a note sung ahead of its step until it lands on it', () => {
    // Sung 30 ms before the step at 1 s, found 80 ms after it was sung: it sounds 30 ms later, and lands 80 ms earlier than that.
    expect(stepWait({ ...base, sungSec: 0.97, nowSec: 1.05 })).toBeCloseTo(0.03, 6)
  })

  it('plays a note sung after its step at once', () => {
    expect(stepWait({ ...base, sungSec: 1.03, nowSec: 1.11 })).toBe(0)
    expect(stepWait({ ...base, sungSec: 1, nowSec: 1.08 })).toBe(0)
  })

  it('goes part of the way with less of it, and nowhere with none', () => {
    expect(stepWait({ ...base, amount: 0.5, sungSec: 0.97, nowSec: 1.05 })).toBeCloseTo(0.015, 6)
    expect(stepWait({ ...base, amount: 0, sungSec: 0.97, nowSec: 1.05 })).toBe(0)
    expect(stepWait({ ...base, gridSec: 0, sungSec: 0.97, nowSec: 1.05 })).toBe(0)
  })

  it('takes up what this note took longer or shorter to be found than notes do', () => {
    // Found 20 ms sooner than the 80 ms a note takes: it waits those 20 ms more, to land where the rest do.
    expect(stepWait({ ...base, sungSec: 0.97, nowSec: 1.03 })).toBeCloseTo(0.05, 6)
    // Found so late that its step has gone by: at once.
    expect(stepWait({ ...base, sungSec: 0.97, nowSec: 1.2 })).toBe(0)
  })

  it('never waits longer than a step, and not at all on a clock it cannot read', () => {
    expect(stepWait({ ...base, sungSec: 0.94, nowSec: 0.2 })).toBe(grid)
    expect(stepWait({ ...base, sungSec: Number.NaN, nowSec: 1 })).toBe(0)
  })
})

describe('NoteSettler, with a feel', () => {
  it('holds a note through a wider wobble when it is told to', () => {
    const wobble = [...held(62, 6), 62.95, 62.95, 62.95, 61.05, 61.05, 61.05, ...held(62, 6)]
    const plain = new NoteSettler({ snap: (midi) => sungNote(midi, null), settleWindows: 3 })
    const wide = new NoteSettler({ snap: (midi) => sungNote(midi, null), settleWindows: 3, holdSemitones: 1.3 })
    expect(wobble.flatMap((midi, window) => plain.push(midi, window)).filter((event) => event.type === 'on').length).toBeGreaterThan(1)
    expect(wobble.flatMap((midi, window) => wide.push(midi, window)).filter((event) => event.type === 'on').length).toBe(1)
  })

  it('settles on a pitch that wobbles more when it is given more spread', () => {
    const wobbly = [62.4, 61.7, 62.5, 61.6, 62.3, 61.8, 62.4, 61.7]
    const narrow = new NoteSettler({ snap: (midi) => sungNote(midi, null) })
    const broad = new NoteSettler({ snap: (midi) => sungNote(midi, null), spreadSemitones: 1 })
    expect(wobbly.flatMap((midi, window) => narrow.push(midi, window))).toEqual([])
    expect(brief(wobbly.flatMap((midi, window) => broad.push(midi, window)))).toEqual(['on 62 @0'])
  })
})
