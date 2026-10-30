import { afterEach, describe, expect, it, vi } from 'vitest'

import { KIT_INSTRUMENTS, isKitInstrument } from '@kieranklaassen/live-mix/dsp'

import { CHORD_FEELS, DEFAULT_CHORDS, chordColours, chordRing } from '@/audio/chords'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import type { LiveEngine } from '@/audio/live-engine'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { AUDIO_OFF } from './shared'

type Row = Record<string, any>

// The playing tools only ask that audio has started: the notes go to the test host's log.
const engine = {} as unknown as LiveEngine

const C_MAJOR = { on: false, root: 0, rootName: 'C', scale: 'major', tuning: 'equal' }

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function refusal(host: TestHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused`)
  return outcome.error
}

afterEach(() => {
  vi.useRealTimers()
  vi.restoreAllMocks()
})

describe('note_on', () => {
  it('is refused until audio has started', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'note_on', { notes: [60] })).toBe(AUDIO_OFF)
    expect(host.log).toEqual([])
  })

  it('presses the notes on the instrument and holds them', async () => {
    const host = createTestHost({ engine })
    expect(await call(host, 'note_on', { notes: [64, 60] })).toEqual({
      holding: [60, 64],
      latch: false,
      heldNotes: [],
      scaleLock: C_MAJOR,
      computerKeys: true,
    })
    expect(host.log).toEqual(['note on 64', 'note on 60'])
  })

  it('adds to what is already held', async () => {
    const host = createTestHost({ engine })
    await call(host, 'note_on', { notes: [48] })
    expect((await call(host, 'note_on', { notes: [55, 52] })).holding).toEqual([48, 52, 55])
    expect(host.log).toEqual(['note on 48', 'note on 55', 'note on 52'])
  })

  it('strikes a note again when it is already held', async () => {
    const host = createTestHost({ engine })
    await call(host, 'note_on', { notes: [60] })
    expect((await call(host, 'note_on', { notes: [60] })).holding).toEqual([60])
    expect(host.log).toEqual(['note on 60', 'note off 60', 'note on 60'])
  })

  it("plays at the velocity given, or at the instrument's own key level", async () => {
    const host = createTestHost({ engine })
    const press = vi.spyOn(host.noteRouter, 'press')
    await call(host, 'note_on', { notes: [60, 67], gain: 0.3 })
    await call(host, 'note_on', { notes: [72] })
    expect(press.mock.calls.map(([, note, gain]) => [note, gain])).toEqual([
      [60, 0.3],
      [67, 0.3],
      [72, null],
    ])
  })

  it('plays the nearest note of the scale while the scale lock is on', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_play_tools', { scaleLock: true })
    // C sharp is not in C major: its lower neighbour sounds.
    expect((await call(host, 'note_on', { notes: [61] })).holding).toEqual([61])
    expect(host.log).toEqual(['note on 60'])
    // Letting go of the key ends the note it started.
    await call(host, 'note_off', { notes: [61] })
    expect(host.log).toEqual(['note on 60', 'note off 60'])
  })

  it('shares a voice with a key the person holds on the same pitch', async () => {
    const host = createTestHost({ engine })
    host.noteRouter.press('keys', 60, null)
    await call(host, 'note_on', { notes: [60] })
    expect(host.log).toEqual(['note on 60'])
    await call(host, 'note_off')
    expect(host.log).toEqual(['note on 60'])
    host.noteRouter.release('keys', 60)
    expect(host.log).toEqual(['note on 60', 'note off 60'])
  })

  it('leaves notes sounding after note_off while the latch is on', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_play_tools', { latch: true })
    expect(await call(host, 'note_on', { notes: [48, 55] })).toMatchObject({ latch: true, heldNotes: [48, 55] })

    expect(await call(host, 'note_off')).toMatchObject({ released: 2, holding: [], heldNotes: [48, 55] })
    expect(host.log).toEqual(['note on 48', 'note on 55'])
    expect(host.page.latched).toEqual([48, 55])

    expect((await call(host, 'set_play_tools', { latch: false })).heldNotes).toEqual([])
    expect(host.log).toEqual(['note on 48', 'note on 55', 'note off 48', 'note off 55'])
  })

  it('refuses a call without notes, and notes that are not MIDI numbers', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'note_on', {})).toContain('notes is required')
    for (const args of [
      { notes: [] },
      { notes: [128] },
      { notes: [-1] },
      { notes: [60.5] },
      { notes: ['C4'] },
      { notes: Array.from({ length: 17 }, (_, index) => 40 + index) },
      { notes: [60], gain: 1.5 },
      { notes: [60], gain: -0.1 },
    ]) {
      expect(await refusal(host, 'note_on', args)).toContain('do not fit note_on')
    }
    expect(host.log).toEqual([])
  })
})

describe('note_off', () => {
  it('lets go of the notes named and keeps the rest', async () => {
    const host = createTestHost({ engine })
    await call(host, 'note_on', { notes: [60, 64, 67] })
    expect(await call(host, 'note_off', { notes: [64] })).toMatchObject({ released: 1, holding: [60, 67] })
    expect(host.log.slice(3)).toEqual(['note off 64'])
  })

  it('lets go of everything with no notes named', async () => {
    const host = createTestHost({ engine })
    await call(host, 'note_on', { notes: [60, 64, 67] })
    expect(await call(host, 'note_off')).toEqual({
      released: 3,
      holding: [],
      latch: false,
      heldNotes: [],
      scaleLock: C_MAJOR,
      computerKeys: true,
    })
    expect(host.log.slice(3).sort()).toEqual(['note off 60', 'note off 64', 'note off 67'])
  })

  it('counts only the notes that were held', async () => {
    const host = createTestHost({ engine })
    await call(host, 'note_on', { notes: [60] })
    expect(await call(host, 'note_off', { notes: [60, 72, 72] })).toMatchObject({ released: 1, holding: [] })
    expect(await call(host, 'note_off', { notes: [60] })).toMatchObject({ released: 0, holding: [] })
    expect(host.log).toEqual(['note on 60', 'note off 60'])
  })

  it('counts a note named twice once', async () => {
    const host = createTestHost({ engine })
    await call(host, 'note_on', { notes: [60, 64] })
    expect(await call(host, 'note_off', { notes: [60, 60] })).toMatchObject({ released: 1, holding: [64] })
    expect(host.log.slice(2)).toEqual(['note off 60'])
  })

  it('with an empty list lets go of nothing', async () => {
    const host = createTestHost({ engine })
    await call(host, 'note_on', { notes: [60] })
    expect(await call(host, 'note_off', { notes: [] })).toMatchObject({ released: 0, holding: [60] })
    expect(host.log).toEqual(['note on 60'])
  })

  it('needs no audio: with nothing held there is nothing to release', async () => {
    const host = createTestHost()
    expect(await call(host, 'note_off')).toMatchObject({ released: 0, holding: [] })
    expect(host.log).toEqual([])
  })

  it("leaves the person's own keys down", async () => {
    const host = createTestHost({ engine })
    host.noteRouter.press('keys', 62, null)
    await call(host, 'note_on', { notes: [60] })
    await call(host, 'note_off')
    expect(host.log).toEqual(['note on 62', 'note on 60', 'note off 60'])
  })

  it('no longer counts a note the instrument let go of when it was swapped', async () => {
    const host = createTestHost({ engine })
    await call(host, 'note_on', { notes: [60] })
    // Another instrument takes the keys: the old one let go of every key that was down.
    host.noteRouter.handOver()
    expect((await call(host, 'note_on', { notes: [64] })).holding).toEqual([64])
    expect(await call(host, 'note_off')).toMatchObject({ released: 1, holding: [] })
    expect(host.log).toEqual(['note on 60', 'note on 64', 'note off 64'])
  })

  it('keeps what each page holds apart', async () => {
    const one = createTestHost({ engine })
    const two = createTestHost({ engine })
    await call(one, 'note_on', { notes: [60] })
    expect(await call(two, 'note_off')).toMatchObject({ released: 0 })
    expect((await call(one, 'note_off')).released).toBe(1)
  })
})

describe('play_notes', () => {
  it('is refused until audio has started', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'play_notes', { notes: [{ note: 60, durSec: 1 }] })).toBe(AUDIO_OFF)
    expect(host.log).toEqual([])
  })

  it('plays each note at its time for its length, and answers at once', async () => {
    vi.useFakeTimers()
    const host = createTestHost({ engine })
    const result = await call(host, 'play_notes', {
      notes: [
        { note: 60, durSec: 1 },
        { note: 64, atSec: 0.5, durSec: 1 },
        { note: 67, atSec: 2, durSec: 0.25 },
      ],
    })
    expect(result).toEqual({ playing: 3, lengthSec: 2.25 })
    // Only the note that starts now has started.
    expect(host.log).toEqual(['note on 60'])

    await vi.advanceTimersByTimeAsync(500)
    expect(host.log).toEqual(['note on 60', 'note on 64'])
    await vi.advanceTimersByTimeAsync(500)
    expect(host.log).toEqual(['note on 60', 'note on 64', 'note off 60'])
    await vi.advanceTimersByTimeAsync(500)
    expect(host.log.slice(3)).toEqual(['note off 64'])
    await vi.advanceTimersByTimeAsync(500)
    expect(host.log.slice(4)).toEqual(['note on 67'])
    await vi.advanceTimersByTimeAsync(250)
    expect(host.log.slice(5)).toEqual(['note off 67'])

    await vi.advanceTimersByTimeAsync(10_000)
    expect(host.log).toHaveLength(6)
    expect(vi.getTimerCount()).toBe(0)
  })

  it('holds nothing once the phrase has played out', async () => {
    vi.useFakeTimers()
    const host = createTestHost({ engine })
    await call(host, 'play_notes', { notes: [{ note: 60, durSec: 1 }] })
    await vi.advanceTimersByTimeAsync(1_000)
    expect(await call(host, 'note_off')).toMatchObject({ released: 0, holding: [] })
  })

  it('goes through the scale lock like a held note', async () => {
    vi.useFakeTimers()
    const host = createTestHost({ engine })
    await call(host, 'set_play_tools', { scaleLock: true })
    await call(host, 'play_notes', { notes: [{ note: 61, durSec: 1 }] })
    await vi.advanceTimersByTimeAsync(1_000)
    expect(host.log).toEqual(['note on 60', 'note off 60'])
  })

  it('is stopped by note_off: sounding notes end and the rest never start', async () => {
    vi.useFakeTimers()
    const host = createTestHost({ engine })
    await call(host, 'play_notes', {
      notes: [
        { note: 60, durSec: 4 },
        { note: 64, atSec: 2, durSec: 4 },
      ],
    })
    await vi.advanceTimersByTimeAsync(1_000)
    expect(await call(host, 'note_off')).toMatchObject({ released: 1, holding: [] })
    expect(host.log).toEqual(['note on 60', 'note off 60'])

    await vi.advanceTimersByTimeAsync(10_000)
    expect(host.log).toEqual(['note on 60', 'note off 60'])
    expect(vi.getTimerCount()).toBe(0)
  })

  it('lets a repeated note last its own length, whenever the one before it ends', async () => {
    vi.useFakeTimers()
    const host = createTestHost({ engine })
    await call(host, 'play_notes', {
      notes: [
        { note: 60, durSec: 2 },
        { note: 60, atSec: 1, durSec: 2 },
      ],
    })
    await vi.advanceTimersByTimeAsync(1_000)
    // The second strikes the note again.
    expect(host.log).toEqual(['note on 60', 'note off 60', 'note on 60'])
    // The first ending leaves the second sounding.
    await vi.advanceTimersByTimeAsync(1_000)
    expect(host.log).toHaveLength(3)
    await vi.advanceTimersByTimeAsync(1_000)
    expect(host.log.slice(3)).toEqual(['note off 60'])
    expect(await call(host, 'note_off')).toMatchObject({ released: 0, holding: [] })
  })

  it('keeps a long note sounding past a shorter one on the same pitch', async () => {
    vi.useFakeTimers()
    const host = createTestHost({ engine })
    await call(host, 'play_notes', {
      notes: [
        { note: 60, durSec: 4 },
        { note: 60, durSec: 1 },
      ],
    })
    await vi.advanceTimersByTimeAsync(3_000)
    expect(host.log.filter((line) => line === 'note off 60')).toHaveLength(1) // the second strike only
    expect(host.log.at(-1)).toBe('note on 60')
    await vi.advanceTimersByTimeAsync(1_000)
    expect(host.log.at(-1)).toBe('note off 60')
  })

  it('leaves a held note down when a phrase plays the same note', async () => {
    vi.useFakeTimers()
    const host = createTestHost({ engine })
    await call(host, 'note_on', { notes: [60] })
    await call(host, 'play_notes', { notes: [{ note: 60, durSec: 1 }] })
    await vi.advanceTimersByTimeAsync(5_000)
    expect(host.log).toEqual(['note on 60', 'note off 60', 'note on 60'])
    expect(await call(host, 'note_off', { notes: [60] })).toMatchObject({ released: 1, holding: [] })
    expect(host.log.at(-1)).toBe('note off 60')
  })

  it('does not let go of a note held after the phrase that played it was stopped', async () => {
    vi.useFakeTimers()
    const host = createTestHost({ engine })
    await call(host, 'play_notes', { notes: [{ note: 60, durSec: 4 }] })
    await call(host, 'note_off', { notes: [60] })
    await call(host, 'note_on', { notes: [60] })
    await vi.advanceTimersByTimeAsync(10_000)
    expect(host.log).toEqual(['note on 60', 'note off 60', 'note on 60'])
    expect(await call(host, 'note_off')).toMatchObject({ released: 1, holding: [] })
  })

  it('cuts a phrase off at two minutes', async () => {
    vi.useFakeTimers()
    const host = createTestHost({ engine })
    const result = await call(host, 'play_notes', { notes: [{ note: 60, atSec: 119, durSec: 30 }] })
    expect(result).toEqual({ playing: 1, lengthSec: 120 })
    await vi.advanceTimersByTimeAsync(119_000)
    expect(host.log).toEqual(['note on 60'])
    await vi.advanceTimersByTimeAsync(1_000)
    expect(host.log).toEqual(['note on 60', 'note off 60'])
  })

  it('is not on the timeline and not on the undo history', async () => {
    vi.useFakeTimers()
    const host = createTestHost({ engine })
    await call(host, 'play_notes', { notes: [{ note: 60, durSec: 1 }] })
    await vi.advanceTimersByTimeAsync(1_000)
    expect(host.arrangement.snapshot.strokes).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('refuses a phrase without notes, a note without a length, and times past two minutes', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'play_notes', {})).toContain('notes is required')
    expect(await refusal(host, 'play_notes', { notes: [{ note: 60 }] })).toContain('durSec is required')
    expect(await refusal(host, 'play_notes', { notes: [{ durSec: 1 }] })).toContain('note is required')
    for (const notes of [
      [],
      [{ note: 60, durSec: 0 }],
      [{ note: 60, durSec: -1 }],
      [{ note: 60, durSec: 121 }],
      [{ note: 60, atSec: 121, durSec: 1 }],
      [{ note: 60, atSec: -1, durSec: 1 }],
      [{ note: 128, durSec: 1 }],
      [{ note: 60, durSec: 1, gain: 2 }],
    ]) {
      expect(await refusal(host, 'play_notes', { notes })).toContain('do not fit play_notes')
    }
    expect(host.log).toEqual([])
  })
})

describe('set_play_tools', () => {
  it('turns the latch on and off, before audio has started too', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_play_tools', { latch: true })).toEqual({
      latch: true,
      heldNotes: [],
      scaleLock: C_MAJOR,
      computerKeys: true,
    })
    expect(host.page.latch).toBe(true)
    expect(host.noteRouter.latch).toBe(true)
    expect((await call(host, 'set_play_tools', { latch: false })).latch).toBe(false)
    expect(host.noteRouter.latch).toBe(false)
  })

  it('turns the scale lock on and off', async () => {
    const host = createTestHost()
    expect((await call(host, 'set_play_tools', { scaleLock: true })).scaleLock).toEqual({ ...C_MAJOR, on: true })
    expect(host.page.scaleOn).toBe(true)
    expect(host.noteRouter.lock).toEqual({ root: 0, scale: 'major' })
    expect((await call(host, 'set_play_tools', { scaleLock: false })).scaleLock.on).toBe(false)
    expect(host.noteRouter.lock).toBeNull()
  })

  it('sets the key and the scale, together or one at a time', async () => {
    const host = createTestHost()
    expect((await call(host, 'set_play_tools', { root: 2, scale: 'minor' })).scaleLock).toEqual({
      on: false,
      root: 2,
      rootName: 'D',
      scale: 'minor',
      tuning: 'equal',
    })
    expect((await call(host, 'set_play_tools', { root: 9 })).scaleLock).toMatchObject({ root: 9, rootName: 'A', scale: 'minor' })
    expect((await call(host, 'set_play_tools', { scale: 'dorian' })).scaleLock).toMatchObject({ root: 9, scale: 'dorian' })
    expect(host.page.scale).toEqual({ root: 9, scale: 'dorian' })
  })

  it('sets the key without switching the lock on', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_play_tools', { root: 2, scale: 'minor' })
    expect(host.page.scaleOn).toBe(false)
    await call(host, 'note_on', { notes: [61] })
    expect(host.log).toEqual(['note on 61'])
  })

  it('holds notes to the key it set once the lock is on', async () => {
    const host = createTestHost({ engine })
    expect(await call(host, 'set_play_tools', { latch: false, scaleLock: true, root: 2, scale: 'major' })).toEqual({
      latch: false,
      heldNotes: [],
      scaleLock: { on: true, root: 2, rootName: 'D', scale: 'major', tuning: 'equal' },
      computerKeys: true,
    })
    // C is not in D major; C sharp is.
    await call(host, 'note_on', { notes: [61, 60] })
    expect(host.log).toEqual(['note on 61', 'note on 59'])
  })

  describe('with a kit under the keys', () => {
    it('says the scale lock leaves it alone, while the lock is on and the instrument is a kit', async () => {
      expect(KIT_INSTRUMENTS.length).toBeGreaterThan(0)
      for (const kit of KIT_INSTRUMENTS) {
        const host = createTestHost()
        const other = host.page.instrumentId
        expect(isKitInstrument(other)).toBe(false)
        host.page.instrumentId = kit
        // The lock is still on, for the instrument that comes after the kit: only what it does now is said.
        expect((await call(host, 'set_play_tools', { scaleLock: true })).scaleLock, kit).toEqual({
          ...C_MAJOR,
          on: true,
          skippedFor: 'a kit: its keys are drums',
        })
        // Off, there is nothing it skips.
        expect('skippedFor' in (await call(host, 'set_play_tools', { scaleLock: false })).scaleLock, kit).toBe(false)
        // Nor on any other instrument, where it is on and holds.
        host.page.instrumentId = other
        expect('skippedFor' in (await call(host, 'set_play_tools', { scaleLock: true })).scaleLock, kit).toBe(false)
      }
    })

    it('says it with every answer that names the playing tools', async () => {
      const host = createTestHost({ engine })
      host.page.instrumentId = KIT_INSTRUMENTS[0]
      await call(host, 'set_play_tools', { scaleLock: true })
      const skipped = { on: true, skippedFor: 'a kit: its keys are drums' }
      expect((await call(host, 'note_on', { notes: [61] })).scaleLock).toMatchObject(skipped)
      expect((await call(host, 'note_off')).scaleLock).toMatchObject(skipped)
      // And where the whole session is read, before audio has started too.
      const quiet = createTestHost()
      quiet.page.instrumentId = KIT_INSTRUMENTS[0]
      await call(quiet, 'set_play_tools', { scaleLock: true })
      expect((await call(quiet, 'get_state')).playing.scaleLock).toMatchObject(skipped)
      quiet.page.instrumentId = 'grain-synth'
      expect('skippedFor' in (await call(quiet, 'get_state')).playing.scaleLock).toBe(false)
    })

    it('plays every key of a kit as it is with the lock on: a drum on a key outside the scale can be played', async () => {
      for (const kit of KIT_INSTRUMENTS) {
        const host = createTestHost({ engine })
        const other = host.page.instrumentId
        host.page.instrumentId = kit
        await call(host, 'set_play_tools', { scaleLock: true })
        expect(host.noteRouter.lock, kit).toBeNull()
        // C sharp is not in C major, and is a drum of its own.
        await call(host, 'note_on', { notes: [61] })
        await call(host, 'note_off')
        expect(host.log, kit).toEqual(['note on 61', 'note off 61'])
        // A key set under the kit does not lock it either.
        await call(host, 'set_play_tools', { root: 2, scale: 'minor' })
        expect(host.noteRouter.lock, kit).toBeNull()

        // The lock was on all along: an instrument with pitches for keys is held to the key again once the page is drawn with it.
        host.page.instrumentId = other
        await host.settle()
        expect(host.noteRouter.lock, kit).toEqual({ root: 2, scale: 'minor' })
        host.log.length = 0
        await call(host, 'note_on', { notes: [61] })
        expect(host.log, kit).toEqual(['note on 60'])
        // And a kit put under the keys while the lock is on is let go by it.
        host.page.instrumentId = kit
        await host.settle()
        expect(host.noteRouter.lock, kit).toBeNull()
      }
    })
  })

  it('shows up in get_state', async () => {
    const host = createTestHost()
    await call(host, 'set_play_tools', { latch: true, scaleLock: true, root: 7, scale: 'lydian' })
    expect((await call(host, 'get_state')).playing).toMatchObject({
      latch: true,
      scaleLock: { on: true, root: 7, rootName: 'G', scale: 'lydian' },
    })
  })

  it('wants something to set', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_play_tools')).toBe('Give latch, scaleLock, computerKeys, root, scale or tuning.')
  })

  it('turns the person\'s computer keyboard off and on: its letters are shortcuts, or notes', async () => {
    const host = createTestHost()
    expect((await call(host, 'set_play_tools', { computerKeys: false })).computerKeys).toBe(false)
    expect(host.page.computerKeys).toBe(false)
    expect((await call(host, 'get_state')).playing).toMatchObject({ computerKeys: false })
    expect((await call(host, 'set_play_tools', { computerKeys: true })).computerKeys).toBe(true)
    expect(host.page.computerKeys).toBe(true)
  })

  it('plays the agent\'s notes whichever way the computer keyboard is set', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_play_tools', { computerKeys: false })
    await call(host, 'note_on', { notes: [60] })
    expect(host.log).toEqual(['note on 60'])
  })

  it('refuses a key, a scale or a tuning there is none of', async () => {
    const host = createTestHost()
    for (const args of [
      { root: 12 },
      { root: -1 },
      { root: 1.5 },
      { scale: 'blues' },
      { latch: 'on' },
      { scaleLock: 1 },
      { tuning: 'werckmeister' },
      { tuning: 'Just' },
    ]) {
      expect(await refusal(host, 'set_play_tools', args)).toContain('do not fit set_play_tools')
    }
    expect(host.page.scale).toEqual({ root: 0, scale: 'major' })
    expect(host.page.latch).toBe(false)
    expect(host.arrangement.snapshot.tuning).toBe('equal')
  })

  it('sets the tuning, answers with it beside the root and the scale, and undoes it', async () => {
    const host = createTestHost()
    expect((await call(host, 'set_play_tools', { tuning: 'just' })).scaleLock).toEqual({ ...C_MAJOR, tuning: 'just' })
    expect(host.arrangement.snapshot.tuning).toBe('just')
    // The keys are tuned in it, on the root of the key.
    expect(host.keyTuning()).toEqual({ tuning: 'just', root: 0 })
    expect((await call(host, 'get_state')).playing.scaleLock).toMatchObject({ tuning: 'just' })
    await call(host, 'undo')
    expect(host.arrangement.snapshot.tuning).toBe('equal')
  })

  it('sets a gamelan or maqam tuning\'s own scale, and keeps the root', async () => {
    const host = createTestHost()
    await call(host, 'set_play_tools', { root: 2 })
    expect((await call(host, 'set_play_tools', { tuning: 'slendro' })).scaleLock).toMatchObject({
      root: 2,
      scale: 'major-pentatonic',
      tuning: 'slendro',
    })
    // A root given beside the tuning keeps the scale the tuning brings; a scale given beside it wins.
    expect((await call(host, 'set_play_tools', { tuning: 'bayati', root: 7 })).scaleLock).toMatchObject({
      root: 7,
      scale: 'minor',
      tuning: 'bayati',
    })
    expect((await call(host, 'set_play_tools', { tuning: 'rast', scale: 'dorian' })).scaleLock).toMatchObject({
      root: 7,
      scale: 'dorian',
      tuning: 'rast',
    })
    // Each of those calls was one undo step: tuning, root and scale go back together.
    await call(host, 'undo')
    expect((await call(host, 'get_state')).playing.scaleLock).toMatchObject({ root: 7, scale: 'minor', tuning: 'bayati' })
    await call(host, 'undo')
    expect((await call(host, 'get_state')).playing.scaleLock).toMatchObject({ root: 2, scale: 'major-pentatonic', tuning: 'slendro' })
  })

  it('tunes against the chord the loop plays, and never on a kit', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_play_tools', { tuning: 'by-ear' })
    await call(host, 'set_chords', { degrees: [1, 4, 0, 3], playing: true })
    // The loop is on its first chord, D minor: ii of C.
    expect(host.keyTuning()).toEqual({ tuning: 'by-ear', root: 0, chordRoot: 2 })
    const kit = KIT_INSTRUMENTS[0]
    host.page.instrumentId = kit
    expect(host.keyTuning()).toEqual({ tuning: 'equal', root: 0 })
    // What else sounds is still judged in the piece's tuning, against the loop's chord, kit or not.
    expect(host.soundTuning()).toEqual({ tuning: 'by-ear', root: 0, chordRoot: 2 })
    // A factory sound here plays as written; a sound only uploaded is judged against the piece's root.
    expect(host.soundTuning(FACTORY_SAMPLES[0].id)).toEqual({ tuning: 'equal', root: 0 })
    expect(host.soundTuning(999_999)).toEqual({ tuning: 'by-ear', root: 0 })
    expect((await call(host, 'set_play_tools', { latch: false })).scaleLock).toMatchObject({ tuning: 'by-ear' })
  })
})

/** The four chords as the tools answer them: `{ slot, degree, name, colour }`. */
const degreesOf = (result: Row): number[] => result.chords.map((chord: Row) => chord.degree)
const coloursOf = (result: Row): number[] => result.chords.map((chord: Row) => chord.colour)
// A name is the chord, its bass when it is inverted, and the notes that sound: "F/C: C3 F3 A3".
const rootsOf = (result: Row): string[] =>
  result.chords.map((chord: Row) => chord.name.split(':')[0].split('/')[0])

describe('get_chords', () => {
  it('reads the loop as the panel shows it', async () => {
    const host = createTestHost()
    const result = await call(host, 'get_chords')
    expect(result).toMatchObject({
      playing: false,
      key: 'C major',
      feel: DEFAULT_CHORDS.feel,
      rhythm: DEFAULT_CHORDS.rhythm,
      length: DEFAULT_CHORDS.length,
      octave: DEFAULT_CHORDS.octave,
      sounding: null,
      hold: null,
      target: 0,
      drift: false,
    })
    expect(degreesOf(result)).toEqual([...DEFAULT_CHORDS.degrees])
    expect(coloursOf(result)).toEqual([...DEFAULT_CHORDS.colours])
    expect(result.chords.map((chord: Row) => chord.slot)).toEqual([0, 1, 2, 3])
    expect(result.colours).toEqual(
      chordColours(DEFAULT_CHORDS.feel).map((colour) => ({ id: colour.value, label: colour.label })),
    )
    expect(result.choices).toBeUndefined()
  })

  it('with a place lists the seven chords it could take, in ring order', async () => {
    const host = createTestHost()
    await call(host, 'set_chords', { degrees: [0, 3, 4, 0] })
    const { choices } = await call(host, 'get_chords', { slot: 1 })
    expect(choices.map((choice: Row) => choice.degree)).toEqual([...chordRing(DEFAULT_CHORDS.feel)])
    const current = choices.filter((choice: Row) => choice.current)
    expect(current.map((choice: Row) => choice.degree)).toEqual([3])
    expect(current[0]).toMatchObject({ name: 'F', numeral: 'IV', notes: 'F A C' })
    // The home chord is in the first and the last place, the fifth in the third.
    expect(choices.filter((choice: Row) => choice.usedElsewhere).map((choice: Row) => choice.degree).sort()).toEqual([0, 4])
    // After C, the chord that shares two of its notes is Am, and G shares one.
    const shared = Object.fromEntries(choices.map((choice: Row) => [choice.name, choice.sharedNotes]))
    expect(shared).toMatchObject({ Am: 2, Em: 2, G: 1, C: 3 })
  })

  it('reads the sounding chord and the place edits go to while the chords play', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_chords', { playing: true })
    host.page.chordStep = 2
    expect(await call(host, 'get_chords')).toMatchObject({ playing: true, sounding: 2, target: 2 })
  })

  it('names a held chord with the notes it sounds with, which are not the ones it has in the loop', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_chords', { colour: 2 })
    const looped = await call(host, 'get_chords')
    expect(looped.chords[1].name).toBe('Em7/D: D2 E3 G4 B4')
    const held = await call(host, 'set_chords', { hold: 1 })
    expect(held.hold).toBe(1)
    expect(held.chords[1].name).toBe('Em7/B: B1 E3 G4 D5')
  })

  it('refuses a place that is not one of the four', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'get_chords', { slot: 4 })).toContain('slot')
  })
})

describe('set_chords', () => {
  it('changes what it is given and keeps the rest', async () => {
    const host = createTestHost()
    const result = await call(host, 'set_chords', { rhythm: 2, length: 1, octave: 4, degrees: [0, 3, 4, 0] })
    expect(result).toMatchObject({
      playing: false,
      feel: DEFAULT_CHORDS.feel,
      rhythm: 2,
      length: 1,
      octave: 4,
      key: 'C major',
    })
    expect(degreesOf(result)).toEqual([0, 3, 4, 0])
    expect(coloursOf(result)).toEqual([...DEFAULT_CHORDS.colours])
    expect(host.page.chords).toEqual({ ...DEFAULT_CHORDS, rhythm: 2, length: 1, octave: 4, degrees: [0, 3, 4, 0] })
  })

  it('names the four chords in the key of the scale bar', async () => {
    const host = createTestHost()
    const inC = await call(host, 'set_chords', { degrees: [0, 3, 4, 0] })
    expect(rootsOf(inC)).toEqual(['C', 'F', 'G', 'C'])

    await call(host, 'set_play_tools', { root: 9, scale: 'minor' })
    const inA = await call(host, 'get_chords')
    expect(inA.key).toBe('A minor')
    expect(rootsOf(inA)).toEqual(['Am', 'Dm', 'Em', 'Am'])
  })

  it('puts one colour on all four chords, or one on each', async () => {
    const host = createTestHost()
    const all = await call(host, 'set_chords', { colour: 4 })
    expect(coloursOf(all)).toEqual([4, 4, 4, 4])
    expect(all.colours).toEqual(
      chordColours(DEFAULT_CHORDS.feel).map((colour) => ({ id: colour.value, label: colour.label })),
    )
    const each = await call(host, 'set_chords', { colours: [0, 1, 0, 2] })
    expect(coloursOf(each)).toEqual([0, 1, 0, 2])
    expect(host.page.chords.colours).toEqual([0, 1, 0, 2])
    expect(await refusal(host, 'set_chords', { colour: 0, colours: [0, 0, 0, 0] })).toBe('Give colour or colours, not both.')
    expect(await refusal(host, 'set_chords', { colours: [0, 1] })).toContain('do not fit set_chords')
  })

  it('brings the rhythm and colours of its own with another feel', async () => {
    const host = createTestHost()
    await call(host, 'set_chords', { colours: [4, 0, 4, 0], rhythm: 3 })
    const other = CHORD_FEELS.find((feel) => feel.id !== DEFAULT_CHORDS.feel && !chordColours(feel.id).some((colour) => colour.value === 4))!
    const result = await call(host, 'set_chords', { feel: other.id })
    expect(result.feel).toBe(other.id)
    // A colour this feel does not offer moves to its first, and the rhythm is the feel's own again.
    const offered = result.colours.map((colour: Row) => colour.id)
    for (const colour of coloursOf(result)) expect(offered).toContain(colour)
    expect(coloursOf(result)).not.toContain(4)
    expect(result.rhythm).not.toBe(3)
    expect(host.page.chords).toMatchObject({ feel: other.id, colours: coloursOf(result), rhythm: result.rhythm })
  })

  it('takes a rhythm and a colour given with the feel over the ones it brings', async () => {
    const host = createTestHost()
    const other = CHORD_FEELS.find((feel) => feel.id !== DEFAULT_CHORDS.feel)!
    const colour = chordColours(other.id).slice(-1)[0].value
    const result = await call(host, 'set_chords', { feel: other.id, rhythm: 3, colour })
    expect(result).toMatchObject({ feel: other.id, rhythm: 3 })
    expect(coloursOf(result)).toEqual([colour, colour, colour, colour])
  })

  it('leaves the rhythm alone when the feel named is the one already set', async () => {
    const host = createTestHost()
    await call(host, 'set_chords', { rhythm: 3 })
    expect((await call(host, 'set_chords', { feel: DEFAULT_CHORDS.feel })).rhythm).toBe(3)
  })

  it('refuses a feel, colour, rhythm, length or octave there is none of, and says which there are', async () => {
    const host = createTestHost()
    const feel = await refusal(host, 'set_chords', { feel: 99 })
    expect(feel).toContain('There is no feel 99')
    for (const entry of CHORD_FEELS) expect(feel).toContain(`${entry.id} (${entry.label})`)

    const colour = await refusal(host, 'set_chords', { colour: 99 })
    expect(colour).toContain('That feel has no colour 99')
    for (const entry of chordColours(DEFAULT_CHORDS.feel)) expect(colour).toContain(`${entry.value} (${entry.label})`)

    expect(await refusal(host, 'set_chords', { rhythm: 9 })).toBe('There is no rhythm 9.')
    expect(await refusal(host, 'set_chords', { length: 7 })).toBe('There is no length 7.')
    expect(await refusal(host, 'set_chords', { octave: 9 })).toContain('9 is not one of them')
    expect(host.page.chords).toEqual(DEFAULT_CHORDS)
  })

  it('changes nothing when one of several things it is given cannot be', async () => {
    const host = createTestHost()
    const narrow = CHORD_FEELS.find((feel) => !chordColours(feel.id).some((colour) => colour.value === 4))!
    expect(await refusal(host, 'set_chords', { feel: narrow.id, colour: 4 })).toContain('That feel has no colour 4')
    expect(await refusal(host, 'set_chords', { degrees: [0, 3, 4, 0], octave: 9 })).toContain('9 is not one of them')
    expect(host.page.chords).toEqual(DEFAULT_CHORDS)
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('wants four degrees from 0 to 6', async () => {
    const host = createTestHost()
    for (const degrees of [[0, 1, 2], [0, 1, 2, 3, 4], [0, 1, 2, 7], [0, 1, 2, -1], [0, 1, 2, 2.5]]) {
      expect(await refusal(host, 'set_chords', { degrees })).toContain('do not fit set_chords')
    }
    expect(host.page.chords).toEqual(DEFAULT_CHORDS)
  })

  it('wants something to change', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_chords')).toBe('Give something to change.')
  })

  it('is on the undo history, a step for each kind of change', async () => {
    const host = createTestHost()
    await call(host, 'set_chords', { octave: 4, degrees: [0, 3, 4, 0] })
    expect(host.page.chords).toMatchObject({ octave: 4, degrees: [0, 3, 4, 0] })
    await call(host, 'undo')
    expect(host.page.chords).toMatchObject({ octave: 4, degrees: DEFAULT_CHORDS.degrees })
    await call(host, 'undo')
    expect(host.page.chords).toEqual(DEFAULT_CHORDS)
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('makes no undo step when nothing changes', async () => {
    const host = createTestHost()
    await call(host, 'set_chords', { octave: DEFAULT_CHORDS.octave, degrees: [...DEFAULT_CHORDS.degrees], colour: 0 })
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('starts and stops the chords once there is audio', async () => {
    const host = createTestHost({ engine })
    expect((await call(host, 'set_chords', { playing: true })).playing).toBe(true)
    expect(host.page.chordsPlaying).toBe(true)
    expect(host.page.chords).toEqual(DEFAULT_CHORDS)
    expect((await call(host, 'set_chords', { playing: false })).playing).toBe(false)
    expect(host.page.chordsPlaying).toBe(false)
  })

  it('sets the chords up and starts them in one call', async () => {
    const host = createTestHost({ engine })
    expect(await call(host, 'set_chords', { octave: 4, playing: true })).toMatchObject({ octave: 4, playing: true })
  })

  it('starts them on the chords it set up: the page has drawn those before the loop strikes its first chord', async () => {
    const host = createTestHost({ engine })
    // As the page is: its chord player plays the chords of the last time it was drawn, and a tool that waits has it drawn again.
    let drawn = host.state().chords
    const settle = host.settle
    host.settle = async () => {
      await settle()
      drawn = host.state().chords
    }
    const startedOn: number[][] = []
    const setChordsPlaying = host.setChordsPlaying
    host.setChordsPlaying = (playing) => {
      if (playing) startedOn.push([...drawn.degrees, drawn.octave])
      setChordsPlaying(playing)
    }
    await call(host, 'set_chords', { degrees: [3, 4, 5, 0], octave: 4, playing: true })
    expect(startedOn).toEqual([[3, 4, 5, 0, 4]])
  })

  it('cannot play them before audio has started, and then changes nothing', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_chords', { octave: 4, playing: true })).toBe(AUDIO_OFF)
    expect(host.page.chords).toEqual(DEFAULT_CHORDS)
    expect(host.page.chordsPlaying).toBe(false)
  })

  it('sets them up and stops them without audio', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_chords', { octave: 4, playing: false })).toMatchObject({ octave: 4, playing: false })
    expect(host.page.chords.octave).toBe(4)
  })

  it('holds the loop on a place, moves the hold, and lets it run again', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_chords', { playing: true })
    expect(await call(host, 'set_chords', { hold: 2 })).toMatchObject({ hold: 2, target: 2 })
    expect(await call(host, 'set_chords', { hold: 2 })).toMatchObject({ hold: 2 })
    expect(await call(host, 'set_chords', { hold: 0 })).toMatchObject({ hold: 0, target: 0 })
    expect(await call(host, 'set_chords', { hold: null })).toMatchObject({ hold: null })
    expect(await call(host, 'set_chords', { hold: null })).toMatchObject({ hold: null })
    for (const hold of [4, -1, 1.5, 'first']) {
      expect(await refusal(host, 'set_chords', { hold })).toContain('do not fit set_chords')
    }
  })

  it('holds the place that sounds without picking another', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_chords', { playing: true })
    host.page.chordStep = 3
    const pick = vi.spyOn(host, 'pickChord')
    expect(await call(host, 'set_chords', { hold: 3 })).toMatchObject({ hold: 3 })
    expect(pick).not.toHaveBeenCalled()
  })

  it('turns drift on and off with the chords: saved with them and an undo step, where hold is neither', async () => {
    const host = createTestHost()
    expect((await call(host, 'set_chords', { drift: true })).drift).toBe(true)
    expect(host.arrangement.snapshot.chords.drift).toBe(true)
    // Already on, and a hold: neither is a step.
    expect((await call(host, 'set_chords', { drift: true })).drift).toBe(true)
    expect((await call(host, 'set_chords', { hold: 1 })).drift).toBe(true)
    expect((await call(host, 'set_chords', { drift: false, hold: null })).drift).toBe(false)
    expect(host.arrangement.snapshot.chords.drift).toBeUndefined()
    // On and off were the two steps there are.
    expect(await call(host, 'undo')).toMatchObject({ undone: 1, canUndo: true })
    expect(host.arrangement.snapshot.chords.drift).toBe(true)
    expect(await call(host, 'undo')).toMatchObject({ undone: 1, canUndo: false })
    expect(host.arrangement.snapshot.chords.drift).toBeUndefined()
  })

  it('sets the chords up and turns drift on in one call: the drift starts from what was set', async () => {
    const host = createTestHost()
    const result = await call(host, 'set_chords', { degrees: [0, 3, 4, 5], length: 2, drift: true })
    expect(result).toMatchObject({ drift: true, length: 2 })
    expect(degreesOf(result)).toEqual([0, 3, 4, 5])
    expect(host.arrangement.snapshot.chords).toMatchObject({ degrees: [0, 3, 4, 5], length: 2, drift: true })
  })
})

describe('swap_chord', () => {
  it('puts another chord of the key in one place and leaves the other three', async () => {
    const host = createTestHost()
    const before = [...host.page.chords.degrees]
    const result = await call(host, 'swap_chord', { slot: 2, degree: 6 })
    expect(result.slot).toBe(2)
    expect(degreesOf(result)).toEqual([before[0], before[1], 6, before[3]])
    expect(host.page.chords.degrees).toEqual([before[0], before[1], 6, before[3]])
  })

  it('with no place changes the target: the held chord, else the one that sounds', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_chords', { playing: true })
    host.page.chordStep = 1
    expect((await call(host, 'swap_chord', { degree: 6 })).slot).toBe(1)
    await call(host, 'set_chords', { hold: 3 })
    host.page.chordStep = 0
    expect((await call(host, 'swap_chord', { degree: 6 })).slot).toBe(3)
    expect(host.page.chords.degrees[1]).toBe(6)
    expect(host.page.chords.degrees[3]).toBe(6)
  })

  it('steps a chord one place round the ring, either way, and round its ends', async () => {
    const host = createTestHost()
    const ring = chordRing(DEFAULT_CHORDS.feel)
    await call(host, 'swap_chord', { slot: 0, degree: ring[ring.length - 1] })
    expect(degreesOf(await call(host, 'swap_chord', { slot: 0, step: 1 }))[0]).toBe(ring[0])
    expect(degreesOf(await call(host, 'swap_chord', { slot: 0, step: 1 }))[0]).toBe(ring[1])
    expect(degreesOf(await call(host, 'swap_chord', { slot: 0, step: -1 }))[0]).toBe(ring[0])
    expect(degreesOf(await call(host, 'swap_chord', { slot: 0, step: -1 }))[0]).toBe(ring[ring.length - 1])
  })

  it('is one undo step, and none when the chord is already there', async () => {
    const host = createTestHost()
    await call(host, 'swap_chord', { slot: 1, degree: DEFAULT_CHORDS.degrees[1] })
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    await call(host, 'swap_chord', { slot: 1, degree: 6 })
    await call(host, 'undo')
    expect(host.page.chords).toEqual(DEFAULT_CHORDS)
  })

  it('wants a degree or a step, one of them, and a real place', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'swap_chord', { slot: 1 })).toBe('Give degree or step, one of them.')
    expect(await refusal(host, 'swap_chord', { slot: 1, degree: 2, step: 1 })).toBe('Give degree or step, one of them.')
    for (const args of [{ slot: 4, degree: 0 }, { slot: 0, degree: 7 }, { slot: 0, step: 2 }, { slot: 0, step: 0 }]) {
      expect(await refusal(host, 'swap_chord', args)).toContain('do not fit swap_chord')
    }
    expect(host.page.chords).toEqual(DEFAULT_CHORDS)
  })
})

describe('generate_chords', () => {
  function expectDegrees(degrees: unknown) {
    expect(degrees).toHaveLength(4)
    for (const degree of degrees as number[]) {
      expect(Number.isInteger(degree)).toBe(true)
      expect(degree).toBeGreaterThanOrEqual(0)
      expect(degree).toBeLessThanOrEqual(6)
    }
  }

  it('rolls four chords in the feel and key that are set, before audio has started too', async () => {
    const host = createTestHost()
    await call(host, 'set_play_tools', { root: 2, scale: 'minor' })
    await call(host, 'set_chords', { octave: 4, rhythm: 1 })
    const result = await call(host, 'generate_chords')
    expectDegrees(degreesOf(result))
    expect(result).toMatchObject({
      playing: false,
      feel: DEFAULT_CHORDS.feel,
      rhythm: 1,
      length: DEFAULT_CHORDS.length,
      octave: 4,
      key: 'D minor',
    })
    expect(host.page.chords).toEqual({ ...DEFAULT_CHORDS, octave: 4, rhythm: 1, degrees: degreesOf(result) })
  })

  it('does roll: over many tries the chords are not always the same', async () => {
    const host = createTestHost()
    const seen = new Set<string>()
    for (let roll = 0; roll < 20; roll += 1) {
      const degrees = degreesOf(await call(host, 'generate_chords'))
      expectDegrees(degrees)
      seen.add(degrees.join(' '))
    }
    expect(seen.size).toBeGreaterThan(1)
  })

  it('with replace rolls the chord in that place only', async () => {
    const host = createTestHost()
    for (const replace of [0, 1, 2, 3]) {
      const before = [...host.page.chords.degrees]
      for (let roll = 0; roll < 5; roll += 1) {
        const degrees = degreesOf(await call(host, 'generate_chords', { replace }))
        expectDegrees(degrees)
        const kept = (list: readonly number[]) => list.filter((_, place) => place !== replace)
        expect(kept(degrees)).toEqual(kept(before))
      }
    }
  })

  it('refuses a place that is not one of the four', async () => {
    const host = createTestHost()
    for (const replace of [4, -1, 1.5]) {
      expect(await refusal(host, 'generate_chords', { replace })).toContain('replace')
    }
    expect(host.page.chords).toEqual(DEFAULT_CHORDS)
  })

  it('leaves the chords playing as they were', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_chords', { playing: true })
    expect((await call(host, 'generate_chords')).playing).toBe(true)
  })
})
