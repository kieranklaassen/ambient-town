import { describe, expect, it } from 'vitest'

import type { ScaleLock } from './play-tools'
import { NoteSettler, SING_RELEASE_WINDOWS, SING_SETTLE_WINDOWS, sungNote, type SingEvent } from './sing-notes'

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
