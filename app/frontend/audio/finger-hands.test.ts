import type { FingerEvent } from '@kieranklaassen/live-mix'
import { KEY_TUNINGS, tuneKey, type KeyTuning } from '@kieranklaassen/live-mix/dsp'
import { describe, expect, it } from 'vitest'

import { FingerHands } from './finger-hands'
import { FINGER_NOTE_BASE, tunedBend } from './finger-voices'
import { midiToFrequency } from './midi'
import { NoteRouter, type NoteSink } from './play-tools'

/** A router whose sink writes down what reaches the instrument: voices are named by their finger, keys by their number. */
function hands() {
  const events: string[] = []
  const name = (id: number) => (id >= FINGER_NOTE_BASE ? `f${id - FINGER_NOTE_BASE}` : String(id))
  const pitch = (hz: number) => Number((69 + 12 * Math.log2(hz / 440)).toFixed(3))
  let instrument: unknown = 'one'
  const sink: NoteSink = {
    noteOn: (id, frequency, gain, share) => events.push(`on ${name(id)} ${pitch(frequency)} ${gain ?? `key*${Number(share.toFixed(2))}`}`),
    noteOff: (id) => events.push(`off ${name(id)}`),
    noteFinger: (id, axis, value) => events.push(`${axis} ${name(id)} ${Number(value.toFixed(3))}`),
    instrument: () => instrument,
  }
  const router: NoteRouter = new NoteRouter(sink)
  return {
    router,
    glass: new FingerHands(() => router, 'glass'),
    midi: new FingerHands(() => router, 'midi', { level: (velocity) => ({ gain: velocity / 2, share: 1 }) }),
    said: () => events.splice(0),
    swap: (next: unknown) => {
      instrument = next
    },
  }
}

const down = (finger: number, note: number, velocity = 0.7): FingerEvent => ({ type: 'down', finger, note, velocity })
const move = (finger: number, axis: 'bend' | 'press' | 'slide', value: number): FingerEvent => ({ type: 'move', finger, axis, value })
const up = (finger: number): FingerEvent => ({ type: 'up', finger, velocity: 0 })

describe('FingerHands', () => {
  it('gives two fingers on one key a voice each, and bends the one that moves', () => {
    const { glass, said } = hands()
    glass.play([down(1, 60), down(2, 60)])
    glass.play([move(2, 'bend', 1.5), move(1, 'press', 0.4)])
    expect(said()).toEqual(['on f1 60 key*1', 'on f2 60 key*1', 'bend f2 1.5', 'press f1 0.4'])
    glass.play([up(1), move(1, 'press', 0.9), up(2), up(2)])
    expect(said()).toEqual(['off f1', 'off f2'])
  })

  it('plays a plain touch as a key on the screen, a soft one softer, and a controller at the level it says', () => {
    const { glass, midi, said } = hands()
    glass.play([down(1, 60, 0.35), down(2, 62, 1)])
    midi.play([down(3, 64, 1)])
    expect(said()).toEqual(['on f1 60 key*0.5', 'on f2 62 key*1.25', 'on f3 64 0.5'])
  })

  it('keeps to the scale lock, and its voice says the key it was snapped to', () => {
    const { router, glass, said } = hands()
    router.lock = { root: 0, scale: 'major' }
    glass.play([down(1, 61)])
    expect(said()).toEqual(['on f1 60 key*1'])
    expect(router.keyOf(FINGER_NOTE_BASE + 1)).toBe(60)
    glass.play([up(1)])
    expect(router.keyOf(FINGER_NOTE_BASE + 1)).toBeNull()
  })

  it('starts in the tuning, and lands on the next key of the tuning when it slides there', () => {
    const { router, glass, said } = hands()
    const tuning: KeyTuning = { tuning: 'just', root: 0 }
    router.tuning = () => tuning
    glass.play([down(1, 60), move(1, 'bend', 4)])
    const third = tuneKey(64, tuning) - tuneKey(60, tuning)
    expect(third).not.toBeCloseTo(4, 2)
    expect(said()).toEqual([`on f1 ${Number(tuneKey(60, tuning).toFixed(3))} key*1`, `bend f1 ${Number(third.toFixed(3))}`])
  })

  it('latches a key once, moves it while the finger lies on it, and keeps how the finger lay', () => {
    const { router, glass, said, swap } = hands()
    router.latch = true
    glass.play([down(1, 60), move(1, 'bend', 0.5), move(1, 'press', 0.8), up(1)])
    expect(said()).toEqual(['on 60 60 key*1', 'bend 60 0.5', 'press 60 0.8'])
    expect(router.latchedNotes).toEqual([{ note: 60, gain: null, hand: { bend: 0.5, press: 0.8 } }])
    // Another instrument takes the note over as it lay.
    swap('two')
    router.handOver()
    expect(said()).toEqual(['on 60 60 key*1', 'bend 60 0.5', 'press 60 0.8'])
    // A press again lets it go, and that finger moves nothing.
    glass.play([down(2, 60), move(2, 'bend', 1), up(2)])
    expect(said()).toEqual(['off 60'])
    router.press('keys', 60, null)
    expect(router.latchedNotes).toEqual([{ note: 60, gain: null }])
  })

  it('holds a finger\'s note under the pedal until its key is struck again, or the pedal comes up', () => {
    const { router, glass, said } = hands()
    router.pedal('midi', true)
    glass.play([down(1, 60), up(1), down(2, 60), up(2), down(3, 64), up(3)])
    expect(said()).toEqual(['on f1 60 key*1', 'off f1', 'on f2 60 key*1', 'on f3 64 key*1'])
    router.pedal('midi', false)
    expect(said()).toEqual(['off f2', 'off f3'])
  })

  it('lets go of every finger when its surface is gone, past the pedal, and moves nothing after a swap', () => {
    const { router, glass, said, swap } = hands()
    router.pedal('midi', true)
    glass.play([down(1, 60), down(2, 64)])
    said()
    glass.cut()
    expect(said()).toEqual(['off f1', 'off f2'])
    router.pedal('midi', false)
    glass.play([down(3, 60)])
    said()
    swap('two')
    glass.play([move(3, 'bend', 1), up(3)])
    expect(said()).toEqual([])
  })

  it('moves the one voice of a key that a plain keyboard plays', () => {
    const { router, said } = hands()
    expect(router.press('midi', 60, 0.5)).toBe(60)
    router.finger(60, 'bend', 2)
    router.release('midi', 60)
    router.finger(60, 'bend', 1)
    expect(said()).toEqual(['on 60 60 0.5', 'bend 60 2', 'off 60'])
  })
})

describe('tunedBend', () => {
  it('is the bend as it came in equal temperament, and none where the finger did not move', () => {
    expect(tunedBend(60, 1.37, { tuning: 'equal', root: 0 })).toBe(1.37)
    expect(tunedBend(63, 0, { tuning: 'just', root: 0 })).toBe(0)
  })

  it('goes evenly between two tuned keys, and past the last key as it came', () => {
    const tuning: KeyTuning = { tuning: 'just', root: 0 }
    const step = tuneKey(61, tuning) - tuneKey(60, tuning)
    expect(tunedBend(60, 0.5, tuning)).toBeCloseTo(step / 2, 9)
    expect(tunedBend(127, 3, tuning)).toBeCloseTo(3, 9)
    expect(midiToFrequency(69)).toBe(440)
  })

  it('sets out from the pitch the note was struck at, and is on the tuning of now a key further on', () => {
    const tuning: KeyTuning = { tuning: 'just', root: 0 }
    const struck = 64
    // Nothing jumps as the finger begins to move, and the next key is where the tuning has it.
    expect(tunedBend(64, 0.001, tuning, struck)).toBeCloseTo(0.001, 2)
    expect(struck + tunedBend(64, 1, tuning, struck)).toBeCloseTo(tuneKey(65, tuning), 9)
    expect(struck + tunedBend(64, -4, tuning, struck)).toBeCloseTo(tuneKey(60, tuning), 9)
    // Back in Equal under a note that was struck in Just, the same.
    expect(tuneKey(64, tuning) + tunedBend(64, 2, { tuning: 'equal', root: 0 }, tuneKey(64, tuning))).toBeCloseTo(66, 9)
  })

  it('settles on the tuned key in every tuning there is, from every key', () => {
    for (const tuning of KEY_TUNINGS) {
      for (let key = 60; key < 72; key += 1) {
        const context: KeyTuning = { tuning, root: 2 }
        for (const steps of [-7, -2, -1, 1, 3, 5]) {
          expect(tuneKey(key, context) + tunedBend(key, steps, context)).toBeCloseTo(tuneKey(key + steps, context), 9)
        }
      }
    }
  })
})
