import { describe, expect, it, vi } from 'vitest'
import { type KeyTuning } from '@kieranklaassen/live-mix/dsp'

import { midiToFrequency } from './midi'
import {
  DEFAULT_SCALE_LOCK,
  NoteRouter,
  SCALES,
  TUNED_NOTE_BASE,
  inScale,
  scaleLockFrom,
  snapToScale,
  type NoteSink,
  type ScaleLock,
} from './play-tools'

const C_MAJOR: ScaleLock = { root: 0, scale: 'major' }
const A_MINOR_PENTATONIC: ScaleLock = { root: 9, scale: 'minor-pentatonic' }

function recorder() {
  const events: string[] = []
  const sink: NoteSink = {
    noteOn: (noteId, frequency, gain, share) => {
      expect(frequency).toBeCloseTo(midiToFrequency(noteId), 9)
      events.push(`on ${noteId} ${gain ?? (share === 1 ? 'key' : `key*${share}`)}`)
    },
    noteOff: (noteId) => events.push(`off ${noteId}`),
  }
  return { events, sink, router: new NoteRouter(sink) }
}

describe('snapToScale', () => {
  it('passes every note through with no lock', () => {
    for (let note = 0; note <= 127; note += 1) expect(snapToScale(note, null)).toBe(note)
  })

  it('leaves scale notes alone and moves the others to the nearest one, down on a tie', () => {
    // C major from C3: the black keys sit between two white ones, so each goes down.
    expect([48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60].map((n) => snapToScale(n, C_MAJOR))).toEqual(
      [48, 48, 50, 50, 52, 53, 53, 55, 55, 57, 57, 59, 60],
    )
    // A minor pentatonic (A C D E G): B is one from C and two from A, so it goes up.
    expect(snapToScale(59, A_MINOR_PENTATONIC)).toBe(60)
    expect(snapToScale(54, A_MINOR_PENTATONIC)).toBe(55)
    expect(snapToScale(53, A_MINOR_PENTATONIC)).toBe(52)
  })

  it('lands in the scale and inside the MIDI range for every note, root and scale', () => {
    for (const { id, steps } of SCALES) {
      expect(steps[0]).toBe(0)
      expect([...steps].sort((a, b) => a - b)).toEqual([...steps])
      for (let root = 0; root < 12; root += 1) {
        const lock: ScaleLock = { root, scale: id }
        let previous = -1
        for (let note = 0; note <= 127; note += 1) {
          const snapped = snapToScale(note, lock)
          expect(inScale(snapped, lock)).toBe(true)
          expect(snapped).toBeGreaterThanOrEqual(0)
          expect(snapped).toBeLessThanOrEqual(127)
          // The widest gap in these scales is four semitones; only the ends of the range reach further.
          expect(Math.abs(snapped - note)).toBeLessThanOrEqual(note < 3 || note > 124 ? 3 : 2)
          // Rising keys never give a falling note.
          expect(snapped).toBeGreaterThanOrEqual(previous)
          previous = snapped
        }
      }
    }
  })
})

describe('NoteRouter', () => {
  it('shares one voice between two inputs holding the same pitch', () => {
    const { events, router } = recorder()
    router.press('keys', 60, null)
    router.press('midi', 60, 0.5)
    router.release('keys', 60)
    expect(events).toEqual(['on 60 key'])
    router.release('midi', 60)
    expect(events).toEqual(['on 60 key', 'off 60'])
    router.release('midi', 60)
    expect(events).toHaveLength(2)
  })

  it('snaps to the lock, and two keys landing on one note share it', () => {
    const { events, router } = recorder()
    router.lock = C_MAJOR
    router.press('keys', 49, null)
    router.press('keys', 48, null)
    expect(events).toEqual(['on 48 key'])
    router.release('keys', 48)
    expect(events).toEqual(['on 48 key'])
    router.release('keys', 49)
    expect(events).toEqual(['on 48 key', 'off 48'])
  })

  it('ends the note a key started even if the scale changed while it was down', () => {
    const { events, router } = recorder()
    router.lock = C_MAJOR
    router.press('keys', 49, null)
    router.lock = { root: 1, scale: 'major' }
    router.press('midi', 49, 0.3)
    router.lock = null
    router.release('keys', 49)
    router.release('midi', 49)
    expect(events).toEqual(['on 48 key', 'on 49 0.3', 'off 48', 'off 49'])
  })

  it('latches: a press toggles its note and the release does nothing', () => {
    const { events, router } = recorder()
    const changed = vi.fn()
    router.onLatchedChange(changed)
    router.latch = true
    router.press('keys', 48, null)
    router.release('keys', 48)
    router.press('midi', 55, 0.6)
    router.release('midi', 55)
    expect(events).toEqual(['on 48 key', 'on 55 0.6'])
    expect(router.latched).toEqual([48, 55])
    router.press('keys', 48, null)
    router.release('keys', 48)
    expect(events).toEqual(['on 48 key', 'on 55 0.6', 'off 48'])
    expect(router.latched).toEqual([55])
    expect(changed).toHaveBeenCalledTimes(3)
  })

  it('latches the snapped note, so a neighbouring key lets go of it', () => {
    const { events, router } = recorder()
    router.lock = C_MAJOR
    router.latch = true
    router.press('keys', 48, null)
    router.release('keys', 48)
    router.press('keys', 49, null)
    router.release('keys', 49)
    expect(events).toEqual(['on 48 key', 'off 48'])
    expect(router.latched).toEqual([])
  })

  it('lists what the latch holds with the level each was played at, lowest first', () => {
    const { router } = recorder()
    router.latch = true
    router.press('midi', 55, 0.9)
    router.press('keys', 48, null)
    expect(router.latchedNotes).toEqual([
      { note: 48, gain: null },
      { note: 55, gain: 0.9 },
    ])
    router.press('keys', 48, null)
    expect(router.latchedNotes).toEqual([{ note: 55, gain: 0.9 }])
  })

  it('lets go of a note latched before the scale moved away from it, from its own key', () => {
    const { events, router } = recorder()
    router.lock = C_MAJOR
    router.latch = true
    router.press('keys', 52, null)
    router.release('keys', 52)
    // C minor has E flat, not E: the E key now plays 51, and 52 is no key's note.
    router.lock = { root: 0, scale: 'minor' }
    expect(router.latched).toEqual([52])
    router.press('keys', 52, null)
    router.release('keys', 52)
    expect(events).toEqual(['on 52 key', 'off 52'])
    expect(router.latched).toEqual([])
    // With nothing of its own to let go, the same key latches the note it plays.
    router.press('keys', 52, null)
    router.release('keys', 52)
    expect(events).toEqual(['on 52 key', 'off 52', 'on 51 key'])
    expect(router.latched).toEqual([51])
    // Its own pitch still comes first when both are held.
    router.lock = null
    router.press('midi', 52, 0.5)
    router.lock = { root: 0, scale: 'minor' }
    router.press('keys', 52, null)
    expect(router.latched).toEqual([51])
    router.press('keys', 52, null)
    expect(router.latched).toEqual([])
  })

  it('keeps a latched note sounding while a key held from before is let go', () => {
    const { events, router } = recorder()
    router.press('keys', 60, null)
    router.latch = true
    router.press('midi', 60, 0.5)
    router.release('midi', 60)
    router.release('keys', 60)
    expect(events).toEqual(['on 60 key'])
    router.latch = false
    expect(events).toEqual(['on 60 key', 'off 60'])
    expect(router.latched).toEqual([])
  })

  it('turning the latch off releases what it holds and tells listeners once', () => {
    const { events, router } = recorder()
    router.latch = true
    router.press('keys', 48, null)
    router.press('keys', 52, null)
    const changed = vi.fn()
    const stop = router.onLatchedChange(changed)
    router.latch = false
    expect(events.slice(2)).toEqual(['off 48', 'off 52'])
    expect(changed).toHaveBeenCalledTimes(1)
    router.latch = false
    router.releaseLatched()
    expect(changed).toHaveBeenCalledTimes(1)
    stop()
    router.latch = true
    router.press('keys', 48, null)
    expect(changed).toHaveBeenCalledTimes(1)
  })

  it('hands latched notes to a new instrument and forgets keys that were down', () => {
    const { events, router } = recorder()
    router.press('keys', 50, null)
    router.latch = true
    router.press('keys', 48, null)
    router.press('midi', 55, 0.6)
    events.length = 0
    router.handOver()
    expect(events).toEqual(['on 48 key', 'on 55 0.6'])
    // The key held across the swap has nothing left to end.
    router.release('keys', 50)
    router.release('keys', 48)
    expect(events).toHaveLength(2)
    router.press('keys', 48, null)
    expect(events).toEqual(['on 48 key', 'on 55 0.6', 'off 48'])
    router.latch = false
    expect(events).toEqual(['on 48 key', 'on 55 0.6', 'off 48', 'off 55'])
  })

  it('plays the app\'s own notes past the lock and the latch, sharing voices with the keys', () => {
    const { events, router } = recorder()
    router.lock = C_MAJOR
    router.latch = true
    router.start(49, 0.3)
    router.start(49, 0.9)
    expect(events).toEqual(['on 49 key*0.3'])
    expect(router.latched).toEqual([])
    router.stop(49)
    router.stop(49)
    expect(events).toEqual(['on 49 key*0.3', 'off 49'])
    // A latched note and a chord note on one pitch: either may go first.
    router.press('keys', 48, null)
    router.start(48, 0.3)
    router.press('keys', 48, null)
    expect(events).toEqual(['on 49 key*0.3', 'off 49', 'on 48 key'])
    router.stop(48)
    expect(events).toEqual(['on 49 key*0.3', 'off 49', 'on 48 key', 'off 48'])
    // Ending a note the app never started leaves a key's note alone.
    router.latch = false
    router.press('keys', 52, null)
    router.stop(52)
    expect(events).toHaveLength(5)
  })

  it('lets two players of one note each hold it: neither ends the other\'s', () => {
    const { events, router } = recorder()
    // A chord holds its C and a voice sings the same C: the sung note ends, the chord's rings on.
    router.start(60, 0.3)
    router.start(60, 0.8, 60, 'sing')
    expect(events).toEqual(['on 60 key*0.3'])
    router.stop(60, 'sing')
    expect(events).toEqual(['on 60 key*0.3'])
    router.stop(60)
    expect(events).toEqual(['on 60 key*0.3', 'off 60'])
    // The other way round: the chord moves on under a note the voice still holds.
    events.length = 0
    router.start(62, 0.8, 62, 'sing')
    router.start(62, 0.3)
    router.stop(62)
    expect(events).toEqual(['on 62 key*0.8'])
    // Ended twice by the one who ended it already: the other's is left alone.
    router.stop(62)
    expect(events).toEqual(['on 62 key*0.8'])
    router.stop(62, 'sing')
    expect(events).toEqual(['on 62 key*0.8', 'off 62'])
    // Both are handed to a new instrument and both still have to end.
    events.length = 0
    router.start(64, 0.3)
    router.start(64, 0.8, 64, 'sing')
    events.length = 0
    router.handOver()
    expect(events).toEqual(['on 64 key*0.3'])
    router.stop(64)
    expect(events).toEqual(['on 64 key*0.3'])
    router.stop(64, 'sing')
    expect(events).toEqual(['on 64 key*0.3', 'off 64'])
  })

  it('plays a note between two keys at its own pitch, under a name no key has', () => {
    const heard: string[] = []
    const router = new NoteRouter({
      noteOn: (noteId, frequency) => heard.push(`on ${noteId} ${frequency.toFixed(1)}`),
      noteOff: (noteId) => heard.push(`off ${noteId}`),
    })
    // A quarter tone over the A of 440: beside the key itself, each on a voice of its own.
    router.press('keys', 69, null)
    router.start(TUNED_NOTE_BASE, 1, 69.5)
    expect(heard).toEqual(['on 69 440.0', `on ${TUNED_NOTE_BASE} ${(440 * 2 ** (0.5 / 12)).toFixed(1)}`])
    // A new instrument is given it where it was.
    router.handOver()
    router.stop(TUNED_NOTE_BASE)
    expect(heard.at(-1)).toBe(`off ${TUNED_NOTE_BASE}`)
    // The name is free again, for another pitch.
    router.start(TUNED_NOTE_BASE, 1, 61.25)
    expect(heard.at(-1)).toBe(`on ${TUNED_NOTE_BASE} ${(440 * 2 ** ((61.25 - 69) / 12)).toFixed(1)}`)
    // With no pitch given a note is its own, as it always was.
    router.start(64, 1)
    expect(heard.at(-1)).toBe(`on 64 ${(440 * 2 ** ((64 - 69) / 12)).toFixed(1)}`)
  })

  it('hands the app\'s own notes to a new instrument, once each, at their share of its level', () => {
    const { events, router } = recorder()
    router.latch = true
    router.press('keys', 48, null)
    router.start(48, 0.3)
    router.start(55, 0.4)
    events.length = 0
    router.handOver()
    // Not a gain worked out for the instrument that left: the sink sets the level anew.
    expect(events).toEqual(['on 48 key', 'on 55 key*0.4'])
    router.stop(55)
    router.stop(48)
    expect(events).toEqual(['on 48 key', 'on 55 key*0.4', 'off 55'])
    router.latch = false
    expect(events).toEqual(['on 48 key', 'on 55 key*0.4', 'off 55', 'off 48'])
  })
})

describe('NoteRouter with a sustain pedal', () => {
  it('keeps the notes of keys that come up while the pedal is down, and ends them when it comes up', () => {
    const { events, router } = recorder()
    router.pedal('midi', true)
    router.press('midi', 60, 0.5)
    router.press('midi', 64, 0.5)
    router.release('midi', 60)
    router.release('midi', 64)
    expect(events).toEqual(['on 60 0.5', 'on 64 0.5'])
    router.pedal('midi', false)
    expect(events).toEqual(['on 60 0.5', 'on 64 0.5', 'off 60', 'off 64'])
  })

  it('leaves a key that is still down sounding when the pedal comes up', () => {
    const { events, router } = recorder()
    router.press('midi', 60, 0.5)
    router.pedal('midi', true)
    router.press('midi', 64, 0.5)
    router.release('midi', 64)
    router.pedal('midi', false)
    expect(events).toEqual(['on 60 0.5', 'on 64 0.5', 'off 64'])
    router.release('midi', 60)
    expect(events.at(-1)).toBe('off 60')
  })

  it('sounds a key again that is struck again under the pedal', () => {
    const { events, router } = recorder()
    router.pedal('midi', true)
    router.press('midi', 60, 0.4)
    router.release('midi', 60)
    router.press('midi', 60, 0.9)
    expect(events).toEqual(['on 60 0.4', 'off 60', 'on 60 0.9'])
    router.release('midi', 60)
    router.pedal('midi', false)
    expect(events).toEqual(['on 60 0.4', 'off 60', 'on 60 0.9', 'off 60'])
  })

  it('holds for every input, and leaves latched notes and the app\'s own alone', () => {
    const { events, router } = recorder()
    router.start(48, 0.5)
    router.pedal('midi', true)
    router.press('keys', 60, null)
    router.release('keys', 60)
    router.press('push', 62, 0.7)
    router.release('push', 62)
    router.pedal('midi', false)
    expect(events).toEqual(['on 48 key*0.5', 'on 60 key', 'on 62 0.7', 'off 60', 'off 62'])

    // With the latch on a release does nothing, pedal or no pedal.
    router.latch = true
    router.pedal('midi', true)
    router.press('keys', 65, null)
    router.release('keys', 65)
    router.pedal('midi', false)
    expect(router.latched).toEqual([65])
    expect(events.at(-1)).toBe('on 65 key')
  })

  it('holds until the last of two pedals comes up', () => {
    const { events, router } = recorder()
    router.pedal('midi', true)
    router.pedal('push', true)
    router.press('midi', 60, 0.5)
    router.release('midi', 60)
    // The keyboard's pedal comes up while the Push's is still down: the note stays.
    router.pedal('midi', false)
    expect(router.sustain).toBe(true)
    expect(events).toEqual(['on 60 0.5'])
    router.pedal('push', false)
    expect(router.sustain).toBe(false)
    expect(events).toEqual(['on 60 0.5', 'off 60'])
    // A pedal that comes up without having gone down ends nothing.
    router.pedal('midi', false)
    expect(events).toEqual(['on 60 0.5', 'off 60'])
  })

  it('ends a cut press at once, pedal or no pedal, and leaves the rest held', () => {
    const { events, router } = recorder()
    router.pedal('push', true)
    router.press('midi', 60, 0.5)
    router.press('midi', 64, 0.5)
    // One key came up under the pedal; the other is still down when its keyboard is pulled.
    router.release('midi', 60)
    router.cut('midi', 64)
    expect(events).toEqual(['on 60 0.5', 'on 64 0.5', 'off 64'])
    // Nothing is left to end for a key that was cut.
    router.cut('midi', 64)
    router.release('midi', 64)
    router.pedal('push', false)
    expect(events).toEqual(['on 60 0.5', 'on 64 0.5', 'off 64', 'off 60'])
  })

  it('forgets what the pedal held when the instrument is swapped', () => {
    const { events, router } = recorder()
    router.pedal('midi', true)
    router.press('midi', 60, 0.5)
    router.release('midi', 60)
    router.handOver()
    router.pedal('midi', false)
    // The old instrument let go of its notes itself: nothing is ended twice.
    expect(events).toEqual(['on 60 0.5'])
  })
})

describe('NoteRouter told late that the instrument was swapped', () => {
  /** A sink that says which instrument plays, as the page's does: the engine swaps it before the page hears. */
  function named() {
    const state = { instrument: 'first' as string | null }
    const made = recorder()
    const router = new NoteRouter({ ...made.sink, instrument: () => state.instrument })
    return { events: made.events, router, state }
  }

  it('ends a key that was pressed on the new instrument before the hand-over', () => {
    const { events, router, state } = named()
    router.press('keys', 60, null)
    // The engine swaps, and the first instrument lets go of its notes itself.
    state.instrument = 'second'
    router.press('keys', 64, null)
    router.handOver()
    router.release('keys', 64)
    expect(events).toEqual(['on 60 key', 'on 64 key', 'off 64'])
    // The key held across the swap has nothing left to end.
    router.release('keys', 60)
    expect(events).toHaveLength(3)
  })

  it('starts what the latch and the app hold when it is told, once each, whatever came through before', () => {
    const { events, router, state } = named()
    router.latch = true
    router.press('keys', 48, null)
    router.start(55, 0.4)
    events.length = 0
    state.instrument = 'second'
    // A chord's next note comes before the page has heard of the swap.
    router.start(57, 0.4)
    expect(events).toEqual(['on 57 key*0.4'])
    router.handOver()
    expect(events).toEqual(['on 57 key*0.4', 'on 48 key', 'on 55 key*0.4'])
    router.handOver()
    expect(events).toHaveLength(3)
    router.stop(55)
    router.stop(57)
    router.latch = false
    expect(events.slice(3)).toEqual(['off 55', 'off 57', 'off 48'])
  })

  it('does not start or end on the new instrument a note that ended before it was told', () => {
    const { events, router, state } = named()
    router.press('midi', 60, 0.5)
    router.latch = true
    router.press('keys', 50, null)
    router.start(55, 0.4)
    events.length = 0
    state.instrument = 'second'
    // The chord's note ends, the held key comes up and the latched note is let go.
    router.stop(55)
    router.release('midi', 60)
    router.press('keys', 50, null)
    router.handOver()
    expect(events).toEqual([])
    expect(router.latched).toEqual([])
  })

  it('leaves a key its note when the app ends the same note it never started on the new instrument', () => {
    const { events, router, state } = named()
    router.start(55, 0.4)
    events.length = 0
    state.instrument = 'second'
    router.press('keys', 55, null)
    router.stop(55)
    router.handOver()
    expect(events).toEqual(['on 55 key'])
    router.release('keys', 55)
    expect(events).toEqual(['on 55 key', 'off 55'])
  })

  it('hands over when it is told, where no note has been through since the swap', () => {
    const { events, router, state } = named()
    router.latch = true
    router.press('keys', 48, null)
    events.length = 0
    state.instrument = 'second'
    router.handOver()
    router.handOver()
    expect(events).toEqual(['on 48 key'])
  })
})

describe('scaleLockFrom', () => {
  it('reads a saved key, and takes the default for anything else', () => {
    expect(scaleLockFrom({ root: 9, scale: 'minor-pentatonic' })).toEqual(A_MINOR_PENTATONIC)
    expect(scaleLockFrom({ root: 11, scale: 'whole-tone', extra: true })).toEqual({
      root: 11,
      scale: 'whole-tone',
    })
    for (const broken of [
      undefined,
      null,
      'C major',
      {},
      { root: 12, scale: 'major' },
      { root: -1, scale: 'major' },
      { root: 1.5, scale: 'major' },
      { root: 0, scale: 'blues' },
    ]) {
      expect(scaleLockFrom(broken)).toBe(DEFAULT_SCALE_LOCK)
    }
  })
})

describe('NoteRouter in a tuning', () => {
  const hertz = (cents: number, from = midiToFrequency(60)) => from * 2 ** (cents / 1200)
  const ratio = (r: number) => 1200 * Math.log2(r)

  function tuned(tuning: () => KeyTuning) {
    const on = new Map<number, number>()
    const sounding = new Map<number, number>()
    const sink: NoteSink = {
      noteOn: (noteId, frequency) => {
        on.set(noteId, frequency)
        sounding.set(noteId, (sounding.get(noteId) ?? 0) + 1)
      },
      noteOff: (noteId) => sounding.set(noteId, (sounding.get(noteId) ?? 0) - 1),
    }
    const router = new NoteRouter(sink)
    router.tuning = tuning
    return { router, on, sounding }
  }

  it('sends the hertz it always sent in Equal', () => {
    const { router, on } = tuned(() => ({ tuning: 'equal', root: 3 }))
    for (let note = 0; note <= 127; note += 1) {
      router.press('keys', note, null)
      expect(on.get(note)).toBe(midiToFrequency(note))
      router.release('keys', note)
    }
  })

  it('sends a pure third over the root in Just', () => {
    const { router, on } = tuned(() => ({ tuning: 'just', root: 0 }))
    router.press('keys', 64, null)
    expect(on.get(64)).toBeCloseTo(hertz(ratio(5 / 4)), 6)
  })

  it('in By ear, keeps a held note where it is when the chord changes, and tunes it to the new chord when struck again', () => {
    let chordRoot = 0
    const { router, on } = tuned(() => ({ tuning: 'by-ear', root: 0, chordRoot }))
    router.press('keys', 69, null)
    const overC = on.get(69)!
    expect(overC).toBeCloseTo(hertz(ratio(5 / 3)), 6)
    chordRoot = 2
    router.press('midi', 69, null)
    expect(on.get(69)).toBe(overC)
    router.release('keys', 69)
    router.release('midi', 69)
    router.press('keys', 69, null)
    expect(on.get(69)).toBeCloseTo(hertz(ratio(27 / 16)), 6)
  })

  it('in By ear, plays the root at its own pitch over any chord, and with no chord as Just does', () => {
    let chordRoot: number | undefined = 2
    const { router, on } = tuned(() => ({ tuning: 'by-ear', root: 0, chordRoot }))
    router.press('keys', 60, null)
    expect(on.get(60)).toBe(midiToFrequency(60))
    chordRoot = undefined
    router.press('keys', 64, null)
    expect(on.get(64)).toBeCloseTo(hertz(ratio(5 / 4)), 6)
  })

  it('in By ear, keeps the pitch of a note the chords end and strike again at the next chord', () => {
    let chordRoot = 5
    const { router, on } = tuned(() => ({ tuning: 'by-ear', root: 0, chordRoot }))
    // IV: F A C. A is a major third over F.
    for (const note of [65, 69, 72]) router.start(note, 0.5)
    const a = on.get(69)!
    chordRoot = 2
    for (const note of [65, 69, 72]) router.stop(note)
    // ii: D F A. F and A were sounding a moment ago.
    router.start(62, 0.5)
    router.start(65, 0.5, 65, 'app', true)
    router.start(69, 0.5, 69, 'app', true)
    expect(on.get(69)).toBe(a)
    // Struck fresh on ii, A is a pure fifth over D.
    router.stop(69)
    router.start(69, 0.5)
    expect(on.get(69)).toBeCloseTo(hertz(ratio(27 / 16)), 6)
  })

  it('tunes a note struck again afresh once the tuning or its root has changed since it last sounded', () => {
    let tuning: KeyTuning = { tuning: 'by-ear', root: 0, chordRoot: 5 }
    const { router, on } = tuned(() => tuning)
    router.start(69, 0.5)
    router.stop(69)
    tuning = { tuning: 'equal', root: 0 }
    router.start(69, 0.5, 69, 'app', true)
    expect(on.get(69)).toBe(midiToFrequency(69))
    router.stop(69)
    tuning = { tuning: 'just', root: 2 }
    router.start(69, 0.5, 69, 'app', true)
    // A pure fifth over D, the new root.
    expect(on.get(69)).toBeCloseTo(midiToFrequency(62) * 1.5, 6)
  })

  it('passes a sung pitch between the keys through as it is', () => {
    const { router, on } = tuned(() => ({ tuning: 'just', root: 0 }))
    router.start(TUNED_NOTE_BASE, 1, 64.3, 'sing')
    expect(on.get(TUNED_NOTE_BASE)).toBe(midiToFrequency(64.3))
  })

  it('leaves no voice sounding after a key is struck at one pitch, another and the first again', () => {
    let chordRoot = 0
    const { router, on, sounding } = tuned(() => ({ tuning: 'by-ear', root: 0, chordRoot }))
    const pitches: number[] = []
    for (const root of [0, 2, 0]) {
      chordRoot = root
      router.press('keys', 69, null)
      pitches.push(on.get(69)!)
      router.release('keys', 69)
    }
    expect(pitches[1]).not.toBe(pitches[0])
    expect(pitches[2]).toBe(pitches[0])
    expect(sounding.get(69)).toBe(0)
  })
})
