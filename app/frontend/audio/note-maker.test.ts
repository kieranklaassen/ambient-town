// The note maker in front of the instrument, as the app holds one: what of it
// a piece keeps, what a hand and a bounce play through it, and what happens to
// held keys when it changes.

import { describe, expect, it } from 'vitest'

import { NOTE_MAKERS, describeMaker, type PatchMaker } from '@kieranklaassen/live-mix'

import { KeysMaker, MADE_NOTE_BASE, madeFrequency, madeKeyNotes, makerEntry, makerFrom, makerKeyOf, makerLevelScale, makerOnPreset, makerValues, makerWithParam, makerWithPart, sameMaker } from './note-maker'
import { INSTRUMENT_KEY_GAIN } from './key-gain'
import { midiToFrequency } from './midi'
import { EQUAL_TUNING, TUNED_NOTE_BASE } from './play-tools'

const C_MAJOR = makerKeyOf({ root: 0, scale: 'major' })
/** The line turned over round the key's mirror note, with nothing late and nothing left to chance. */
const MIRROR: PatchMaker = { makerId: 'mirror-on-d', params: { mode: 1, level: 1, delay: 0, fold: 0 } }

function keys(options: { scale?: number; timerOff?: boolean } = {}) {
  const log: string[] = []
  let now = 0
  const pending: { atMs: number; run: () => void }[] = []
  const maker = new KeysMaker({
    now: () => now,
    tuning: () => EQUAL_TUNING,
    scale: () => options.scale ?? 1,
    timer: {
      set: (run: () => void, ms: number) => {
        const entry = { atMs: now * 1000 + ms, run }
        pending.push(entry)
        return entry
      },
      clear: (entry: unknown) => {
        const index = pending.indexOf(entry as (typeof pending)[number])
        if (index >= 0) pending.splice(index, 1)
      },
    } as never,
    out: {
      noteOn: (id, frequency, gain, part) =>
        log.push(`on ${id >= MADE_NOTE_BASE ? 'made' : id} ${frequency.toFixed(1)} ${gain.toFixed(2)}${part ? ` ${part}` : ''}`),
      noteOff: (id, part) => log.push(`off ${id >= MADE_NOTE_BASE ? 'made' : id}${part ? ` ${part}` : ''}`),
    },
  })
  return { maker, log, at: (sec: number) => (now = sec), take: () => log.splice(0) }
}

const hz = (note: number) => midiToFrequency(note).toFixed(1)

describe('what a piece keeps', () => {
  it('reads what it wrote, without a key, and nothing out of anything else', () => {
    const maker: PatchMaker = {
      makerId: 'mirror-on-d',
      preset: 'Upside down',
      params: { level: 0.5 },
      parts: { mirror: { deviceId: 'choir', params: { volume: 0.4 } } },
      bypass: true,
    }
    expect(makerFrom(makerEntry({ ...maker, key: C_MAJOR }))).toEqual(maker)
    expect(makerEntry({ makerId: 'mirror-on-d', params: {}, parts: {}, bypass: false })).toEqual({ makerId: 'mirror-on-d' })
    expect(makerEntry(null)).toBeNull()
    for (const junk of [null, undefined, 3, 'mirror-on-d', [], {}, { makerId: 4 }]) expect(makerFrom(junk)).toBeNull()
  })

  it('keeps a maker this build does not know as it came', () => {
    const later = { makerId: 'a-later-one', params: { width: 3 } }
    expect(makerFrom(later)).toEqual(later)
    expect(makerValues(makerFrom(later)!)).toEqual({})
  })

  it('tells two that are set alike from two that are not', () => {
    expect(sameMaker(null, null)).toBe(true)
    expect(sameMaker(MIRROR, { ...MIRROR, bypass: false })).toBe(true)
    expect(sameMaker(MIRROR, { params: { fold: 0, delay: 0, level: 1, mode: 1 }, makerId: 'mirror-on-d' })).toBe(true)
    expect(sameMaker(MIRROR, makerWithParam(MIRROR, 'level', 0.2))).toBe(false)
    expect(sameMaker(MIRROR, null)).toBe(false)
  })

  it('counts its steps in the key of the piece', () => {
    expect(makerKeyOf({ root: 9, scale: 'minor' })).toEqual({ root: 9, steps: [0, 2, 3, 5, 7, 8, 10] })
  })
})

describe('changing one', () => {
  it('keeps a control that is turned, and takes it off the list where it is turned back', () => {
    const plain: PatchMaker = { makerId: 'mirror-on-d' }
    const at = makerValues(plain).level
    const turned = makerWithParam(plain, 'level', 0.25)
    expect(turned.params).toEqual({ level: 0.25 })
    expect(makerValues(turned).level).toBe(0.25)
    expect(makerEntry(makerWithParam(turned, 'level', at))).toEqual({ makerId: 'mirror-on-d' })
  })

  it('a preset takes the turned controls off, and leaves the voices their instruments', () => {
    const maker = makerWithPart(makerWithParam({ makerId: 'mirror-on-d' }, 'level', 0.25), 'mirror', { deviceId: 'choir' })
    const on = makerOnPreset(maker, 'Upside down')
    expect(on).toEqual({ makerId: 'mirror-on-d', preset: 'Upside down', parts: { mirror: { deviceId: 'choir' } } })
    expect(makerEntry(makerWithPart(on, 'mirror', null))).toEqual({ makerId: 'mirror-on-d', preset: 'Upside down' })
  })
})

describe('under a hand', () => {
  it('passes the notes on exactly as they came with no maker, a bypassed one, one it does not know, and on a kit', () => {
    for (const [maker, off] of [
      [null, false],
      [{ ...MIRROR, bypass: true }, false],
      [{ makerId: 'a-later-one' }, false],
      [MIRROR, true],
    ] as const) {
      const { maker: keysMaker, log } = keys()
      keysMaker.set(maker, C_MAJOR, [], off)
      keysMaker.noteOn(60, 261.63, 0.4)
      keysMaker.noteOff(60)
      expect(log).toEqual(['on 60 261.6 0.40', 'off 60'])
      expect(keysMaker.playing).toBeNull()
    }
  })

  it('lets go of a key it never saw go down', () => {
    const { maker, log } = keys()
    maker.noteOff(60)
    expect(log).toEqual(['off 60'])
  })

  it('plays what the maker writes: in C, the line and its mirror round D', () => {
    const { maker, take } = keys()
    maker.set(MIRROR, C_MAJOR, [])
    expect(maker.playing?.id).toBe('mirror-on-d')
    maker.noteOn(65, midiToFrequency(65), 0.5)
    expect(take().sort()).toEqual([`on made ${hz(65)} 0.50`, `on made ${hz(59)} 0.50`].sort())
    maker.noteOff(65)
    expect(take()).toEqual(['off made', 'off made'])
  })

  it('sends a voice that has an instrument of its own there, at its own level, and the rest back at the instrument\'s', () => {
    const { maker, take } = keys({ scale: 2 })
    maker.set(MIRROR, C_MAJOR, ['mirror'])
    maker.noteOn(65, midiToFrequency(65), 0.25)
    expect(take().sort()).toEqual([`on made ${hz(65)} 0.25`, `on made ${hz(59)} 0.50 mirror`].sort())
    maker.noteOff(65)
    expect(take().sort()).toEqual(['off made', 'off made mirror'])
  })

  it('takes held keys along when a maker is put in, taken out, and changed for another', () => {
    const { maker, take } = keys()
    maker.noteOn(65, midiToFrequency(65), 0.5)
    expect(take()).toEqual([`on 65 ${hz(65)} 0.50`])
    maker.set(MIRROR, C_MAJOR, [])
    expect(take()[0]).toBe('off 65')
    maker.set(null, C_MAJOR, [])
    const out = take()
    expect(out.slice(0, 2)).toEqual(['off made', 'off made'])
    expect(out[2]).toBe(`on 65 ${hz(65)} 0.50`)
    maker.noteOff(65)
    expect(take()).toEqual(['off 65'])
  })

  it('forgets what was down when the instrument is swapped, and a late release says nothing', () => {
    const { maker, take } = keys()
    maker.set(MIRROR, C_MAJOR, [])
    maker.noteOn(65, midiToFrequency(65), 0.5)
    take()
    maker.forget()
    take()
    maker.noteOff(65)
    expect(take()).toEqual([])
  })

  it('reads a note between two keys off its pitch', () => {
    const { maker, take } = keys()
    maker.set({ ...MIRROR, params: { ...MIRROR.params, mode: 0 } }, C_MAJOR, [])
    maker.noteOn(TUNED_NOTE_BASE + 3, midiToFrequency(65.2), 0.5)
    expect(take().length).toBeGreaterThan(0)
    maker.noteOff(TUNED_NOTE_BASE + 3)
    expect(take().every((line) => line.startsWith('off'))).toBe(true)
  })

  it('lets go of everything when it is taken down', () => {
    const { maker, take } = keys()
    maker.set(MIRROR, C_MAJOR, [])
    maker.noteOn(65, midiToFrequency(65), 0.5)
    take()
    maker.dispose()
    expect(take()).toEqual(['off made', 'off made'])
  })
})

describe('in a bounce', () => {
  const played = (note: number, atSec: number, durSec = 1) => ({ atSec, durSec, noteId: note, frequency: midiToFrequency(note), gain: 0.5, tuning: EQUAL_TUNING })

  it('writes what it writes under a hand, at the same times', () => {
    for (const { id } of NOTE_MAKERS) {
      const maker: PatchMaker = { makerId: id }
      const notes = [played(60, 0.5), played(64, 2), played(67, 3)]
      const made = madeKeyNotes(notes, maker, C_MAJOR, [], 1, 12)
      expect(made.length, id).toBeGreaterThan(0)
      for (const note of made) {
        expect(note.noteId).toBeGreaterThanOrEqual(MADE_NOTE_BASE)
        expect(note.atSec, id).toBeGreaterThanOrEqual(0.5)
        expect(note.gain, id).toBeLessThanOrEqual(1)
        expect(note.gain, id).toBeGreaterThanOrEqual(0)
      }
      expect(madeKeyNotes(notes, maker, C_MAJOR, [], 1, 12), id).toEqual(made)
    }
  })

  it('leaves the notes alone with a maker that is off or not known here', () => {
    const notes = [played(60, 0)]
    for (const maker of [{ ...MIRROR, bypass: true }, { makerId: 'a-later-one' }]) {
      expect(madeKeyNotes(notes, maker, C_MAJOR, [], 1, 4)).toEqual(notes)
    }
  })

  it('names the voice only where that voice has its own instrument', () => {
    const own = madeKeyNotes([played(65, 0)], MIRROR, C_MAJOR, ['mirror'], 1, 4)
    expect(own.map((note) => note.part).sort()).toEqual(['mirror', undefined])
    const shared = madeKeyNotes([played(65, 0)], MIRROR, C_MAJOR, [], 1, 4)
    expect(shared.every((note) => note.part === undefined)).toBe(true)
  })

  it('counts a level as the makers do whatever the instrument is played at', () => {
    expect(makerLevelScale(INSTRUMENT_KEY_GAIN)).toBe(1)
    const at = (scale: number) =>
      madeKeyNotes([{ ...played(65, 0), gain: 0.5 / scale }], MIRROR, C_MAJOR, [], scale, 4).map((note) => note.gain * scale)
    expect(at(4)[0]).toBeCloseTo(at(1)[0], 10)
  })
})

describe('a written note', () => {
  it('is tuned as a key is, and left where it is between two keys', () => {
    expect(madeFrequency(69, EQUAL_TUNING)).toBe(440)
    expect(madeFrequency(69.5, EQUAL_TUNING)).toBe(midiToFrequency(69.5))
    const just = madeFrequency(64, { tuning: 'just', root: 0 })
    expect(just / midiToFrequency(60)).toBeCloseTo(5 / 4, 3)
  })

  it('has a maker to be written by', () => {
    expect(describeMaker('mirror-on-d')?.parts.map(({ id }) => id)).toEqual(['mirror'])
  })
})
