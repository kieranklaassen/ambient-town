// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { KeptPhrase } from '@/audio/keep-buffer'
import type { LiveEngine } from '@/audio/live-engine'
import type { ScaleLock } from '@/audio/play-tools'
import type { KeepHow, KeepSource } from './use-keep'
import { MADE_VOWELS, madeVowel } from '@/test/made-voice'
import type { VoiceSource } from '@/audio/voice-map'
import { SING_SETTLE_SEC } from '@/audio/sing-listener'
import { DEFAULT_SING, SING_KEY, changedSing, noteName, readSing, singGridSec, singSnap, sungPitch, useSing } from './use-sing'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

afterEach(() => {
  cleanup()
  vi.useRealTimers()
})

const RATE = 44100
const CHUNK = 512
const hz = (midi: number) => 440 * 2 ** ((midi - 69) / 12)

/** A steady tone with a harmonic, as a voice holding a note. */
function tone(midi: number, seconds: number, level = 0.2): Float32Array {
  return Float32Array.from({ length: Math.round(seconds * RATE) }, (_, index) => {
    const phase = (2 * Math.PI * hz(midi) * index) / RATE
    return level * (Math.sin(phase) + 0.5 * Math.sin(2 * phase))
  })
}

/** A made vowel held on a note, as a voice holding it. */
const vowel = (name: keyof typeof MADE_VOWELS, seconds: number) =>
  madeVowel({ pitchHz: 130, formants: MADE_VOWELS[name], durationSec: seconds, sampleRate: RATE })

async function singing({
  stored = null as string | null,
  input = true as boolean | 'throws',
  source = 'played' as KeepSource,
  scale = { root: 0, scale: 'major' } as ScaleLock,
} = {}) {
  type Listener = (chunk: { startFrame: number; channels: Float32Array[] }) => void
  const listeners = new Set<Listener>()
  const recorder = {
    onChunk: (listener: Listener) => {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
    start: vi.fn(),
    stop: vi.fn(async () => 0),
    release: vi.fn(),
  }
  const context = { sampleRate: RATE, currentTime: 0 }
  // The piece stands still unless a test plays it; while it plays the playhead is `playhead.aheadSec` past the clock.
  // The tape runs at `playhead.rate` of its own speed.
  const playhead = { state: 'stopped' as 'stopped' | 'playing', aheadSec: 0, rate: 1 }
  const engine = {
    context,
    singRecorder: vi.fn(async () => recorder),
    setVoiceOnly: vi.fn(),
    engine: {
      transport: {
        get state() {
          return playhead.state
        },
      },
    },
    placeAt: (when: number) => ({ positionSec: when + playhead.aheadSec }),
    get speed() {
      return playhead.rate
    },
  } as unknown as LiveEngine
  const engineRef = { current: engine as LiveEngine | null }
  const storage = { getItem: (key: string) => (key === SING_KEY ? stored : null), setItem: vi.fn() }
  const noteOn = vi.fn()
  const noteOff = vi.fn()
  const said: [VoiceSource, number][] = []
  const keep = {
    source,
    setSource: vi.fn((next: KeepSource) => {
      keep.source = next
    }),
    keep: vi.fn(async (_section?: number, _from?: unknown, _how?: KeepHow) => ({ kept: true as const, takes: [] })),
  }
  const ensureInput = vi.fn(async () => {
    if (input === 'throws') throw new Error('Nothing to record yet. The channel is not in the session.')
    return input
  })
  const hook = renderHook(
    ({ started, inputOn, scale }) =>
      useSing({
        engineRef,
        started,
        storage,
        scale,
        inputOn,
        ensureInput,
        inputRefusal: () => 'Sing listens to the live input. No microphone was found.',
        inputLatencySec: () => 0.02,
        noteOn,
        noteOff,
        onExpression: (source, value) => said.push([source, value]),
        keep,
      }),
    { initialProps: { started: true, inputOn: input === true, scale } },
  )
  let frame = 0
  /** Plays samples into the capture, a chunk at a time, the clock a little ahead of each. */
  const hear = (samples: Float32Array) => {
    for (let from = 0; from < samples.length; from += CHUNK) {
      context.currentTime = (frame + CHUNK + 256) / RATE
      const chunk = { startFrame: frame, channels: [samples.slice(from, from + CHUNK)] }
      for (const listener of [...listeners]) listener(chunk)
      frame += CHUNK
    }
  }
  /** The notes that were played, as the pitch each sounded at. */
  const played = () => noteOn.mock.calls.map((call) => call[2] as number)
  /** What was last said of a source of the voice. */
  const last = (source: VoiceSource) => said.findLast((one) => one[0] === source)?.[1] ?? null
  return { hook, engine, engineRef, recorder, storage, noteOn, noteOff, keep, ensureInput, hear, listeners, playhead, played, said, last }
}

describe('readSing', () => {
  it('reads what was stored, and falls back to Voice pulled all the way into the key', () => {
    expect(readSing(null)).toEqual(DEFAULT_SING)
    expect(DEFAULT_SING).toMatchObject({ mode: 'voice', pitch: 'key', pull: 1, grid: 0, hitGrid: 4, tight: 1, feel: 'even', notes: true })
    expect(readSing({ getItem: () => '{"mode":"drums","snap":"yes","pull":7,"feel":"wild","grid":3}' })).toEqual({
      ...DEFAULT_SING,
      // An amount past its end stops at it; what is not one of the choices is as it comes.
      pull: 1,
    })
    expect(readSing({ getItem: () => 'not json' })).toEqual(DEFAULT_SING)
    expect(
      readSing({
        getItem: () => '{"mode":"hits","pitch":"free","pull":0.4,"grid":2,"hitGrid":2,"tight":0.5,"feel":"steady","dynamics":1,"notes":false,"voice":true,"vowelFrom":"oo","vowelTo":{"f1":700,"f2":1100}}',
      }),
    ).toEqual({
      mode: 'hits',
      pitch: 'free',
      pull: 0.4,
      grid: 2,
      hitGrid: 2,
      tight: 0.5,
      feel: 'steady',
      dynamics: 1,
      notes: false,
      voice: true,
      vowelFrom: 'oo',
      vowelTo: { f1: 700, f2: 1100 },
    })
  })

  it('reads what was stored while the snap was one switch as it was meant', () => {
    // On: the piece's key and the grid, as they come.
    expect(readSing({ getItem: () => '{"mode":"voice","snap":true,"voice":false}' })).toEqual(DEFAULT_SING)
    // Off: the nearest key, and hits where they fell.
    expect(readSing({ getItem: () => '{"mode":"hits","snap":false,"voice":true}' })).toEqual({
      ...DEFAULT_SING,
      mode: 'hits',
      pitch: 'keys',
      hitGrid: 0,
      voice: true,
    })
  })

  it('names notes, to the cent between two keys, and reads the grid off the tempo', () => {
    expect([60, 63, 46].map(noteName)).toEqual(['C4', 'E♭4', 'B♭2'])
    expect([60.2, 62.5, 59.71].map(noteName)).toEqual(['C4 +20', 'E♭4 −50', 'C4 −29'])
    // A quarter of a beat: at 120 bpm an eighth of a second; half a beat, a quarter of one.
    expect(singGridSec()).toBeCloseTo(0.125, 6)
    expect(singGridSec(2)).toBeCloseTo(0.25, 6)
    expect(singGridSec(1)).toBeCloseTo(0.5, 6)
  })
})

describe('changedSing', () => {
  it('takes each part that is one it can be, and leaves the rest', () => {
    const next = changedSing(DEFAULT_SING, { pitch: 'free', pull: 0.25, grid: 2, feel: 'quick', dynamics: 2, vowelTo: 'ee' })
    expect(next).toEqual({ ...DEFAULT_SING, pitch: 'free', pull: 0.25, grid: 2, feel: 'quick', dynamics: 1, vowelTo: 'ee' })
    const odd = { pitch: 'sharp', grid: 3, hitGrid: 1, feel: 'wild', pull: Number.NaN, vowelFrom: 'uh' } as unknown as Parameters<typeof changedSing>[1]
    expect(changedSing(next, odd)).toEqual(next)
  })

  it('keeps the two vowels apart: one set to the other\'s turns them round, and both set to one changes neither', () => {
    expect(changedSing(DEFAULT_SING, { vowelFrom: 'ah' })).toMatchObject({ vowelFrom: 'ah', vowelTo: 'oh' })
    expect(changedSing(DEFAULT_SING, { vowelTo: 'oh' })).toMatchObject({ vowelFrom: 'ah', vowelTo: 'oh' })
    expect(changedSing(DEFAULT_SING, { vowelFrom: 'ee', vowelTo: 'ee' })).toMatchObject({ vowelFrom: 'oh', vowelTo: 'ah' })
    expect(changedSing(DEFAULT_SING, { vowelFrom: 'oo', vowelTo: 'ee' })).toMatchObject({ vowelFrom: 'oo', vowelTo: 'ee' })
    // A learned end is a sound of its own: it changes places as a named one does.
    const own = { f1: 400, f2: 900 }
    expect(changedSing({ ...DEFAULT_SING, vowelFrom: own }, { vowelFrom: 'ah' })).toMatchObject({ vowelFrom: 'ah', vowelTo: own })
  })

  it('still has the one switch the snap was: the key or the keys in Voice, the grid or none in Hits', () => {
    expect(singSnap(DEFAULT_SING)).toBe(true)
    const keys = changedSing(DEFAULT_SING, { snap: false })
    expect(keys.pitch).toBe('keys')
    expect(singSnap(keys)).toBe(false)
    expect(changedSing(keys, { snap: true }).pitch).toBe('key')
    // Free is neither: off leaves it, on is the key.
    const free = changedSing(DEFAULT_SING, { pitch: 'free' })
    expect(changedSing(free, { snap: false }).pitch).toBe('free')
    expect(changedSing(free, { snap: true }).pitch).toBe('key')
    // In Hits it is the grid, and it comes back to the step it had.
    const hits = changedSing(DEFAULT_SING, { mode: 'hits', hitGrid: 2 })
    const off = changedSing(hits, { snap: false })
    expect([off.hitGrid, off.pitch, singSnap(off)]).toEqual([0, 'key', false])
    expect(changedSing(off, { snap: true }).hitGrid).toBe(4)
    // What is said outright wins over the switch.
    expect(changedSing(DEFAULT_SING, { snap: false, pitch: 'free' }).pitch).toBe('free')
  })
})

describe('sungPitch', () => {
  const major: ScaleLock = { root: 0, scale: 'major' }

  it('pulls a note to the key, to the nearest key, or nowhere, as far as it is told', () => {
    // A little over E flat: in C major the nearest note is D or E; on the keyboard it is E flat.
    expect(sungPitch(63.2, { pitch: 'keys', pull: 1 }, major)).toBe(63)
    expect([62, 64]).toContain(sungPitch(63.2, { pitch: 'key', pull: 1 }, major))
    expect(sungPitch(63.2, { pitch: 'free', pull: 1 }, major)).toBe(63.2)
    // Half way keeps half of how it was sung; none at all keeps all of it.
    expect(sungPitch(63.2, { pitch: 'keys', pull: 0.5 }, major)).toBe(63.1)
    expect(sungPitch(63.2, { pitch: 'keys', pull: 0 }, major)).toBe(63.2)
    const inKey = sungPitch(63.2, { pitch: 'key', pull: 1 }, major)
    expect(sungPitch(63.2, { pitch: 'key', pull: 0.5 }, major)).toBeCloseTo((63.2 + inKey) / 2, 2)
  })
})

describe('useSing', () => {
  it('is off until it is switched on, and then listens to the input', async () => {
    const { hook, recorder, ensureInput, listeners } = await singing()
    expect(hook.result.current).toMatchObject({ on: false, mode: 'voice', snap: true, pitch: 'key', voice: false, learning: null, note: null })
    expect(ensureInput).not.toHaveBeenCalled()
    let on = false
    await act(async () => {
      on = await hook.result.current.setOn(true)
    })
    expect(on).toBe(true)
    expect(hook.result.current.on).toBe(true)
    expect(recorder.start).toHaveBeenCalledTimes(1)
    expect(listeners.size).toBe(1)
    await act(async () => void (await hook.result.current.setOn(false)))
    expect(hook.result.current.on).toBe(false)
    expect(recorder.stop).toHaveBeenCalledTimes(1)
    expect(listeners.size).toBe(0)
  })

  it('says why when there is no input, as Record does, and stays off', async () => {
    const none = await singing({ input: false })
    await act(async () => void (await none.hook.result.current.setOn(true)))
    expect(none.hook.result.current.on).toBe(false)
    expect(none.hook.result.current.note).toBe('Sing listens to the live input. No microphone was found.')
    expect(none.engine.singRecorder).not.toHaveBeenCalled()
    act(() => none.hook.result.current.clearNote())
    expect(none.hook.result.current.note).toBeNull()

    const waiting = await singing({ input: 'throws' })
    await act(async () => void (await waiting.hook.result.current.setOn(true)))
    expect(waiting.hook.result.current.note).toContain('not in the session')

    const silent = await singing()
    silent.engineRef.current = null
    await act(async () => void (await silent.hook.result.current.setOn(true)))
    expect(silent.hook.result.current.note).toContain('Audio has not started')
    expect(silent.ensureInput).not.toHaveBeenCalled()
  })

  it('plays what is sung on the instrument, snapped to the key of the piece', async () => {
    const { hook, noteOn, noteOff, played, hear, recorder } = await singing()
    await act(async () => void (await hook.result.current.setOn(true)))
    // E flat, then G: in C major the first goes to D.
    act(() => hear(tone(63, 0.6)))
    expect(played()).toEqual([62])
    act(() => hear(tone(67, 0.6)))
    expect(played()).toEqual([62, 67])
    // Each stands on a key and is played under that key's name, as a press of it is, and let go of by it:
    // a key held down or latched at the same pitch shares its voice with the sung note.
    const ids = noteOn.mock.calls.map((call) => call[0] as number)
    expect(ids).toEqual([62, 67])
    expect(noteOff.mock.calls).toEqual([[ids[0]]])
    act(() => hear(new Float32Array(RATE / 2)))
    expect(noteOff.mock.calls).toEqual([[ids[0]], [ids[1]]])
    // What was heard is let go of: nothing is cut out of this capture.
    expect(recorder.release).toHaveBeenCalled()
    const heard = hook.result.current.heard()
    expect(heard.notes.map((sung) => [sung.pitch, sung.name])).toEqual([[62, 'D4'], [67, 'G4']])
    expect(heard.notes[1]!.durationSec).toBeGreaterThan(0.4)
    expect(hook.result.current.view.read()?.listener.notes.length).toBe(2)
  })

  it('follows the key as it is now, and takes the nearest key with the snap off', async () => {
    const { hook, played, hear } = await singing()
    await act(async () => void (await hook.result.current.setOn(true)))
    hook.rerender({ started: true, inputOn: true, scale: { root: 3, scale: 'major' } })
    act(() => hear(tone(63, 0.5)))
    act(() => hear(new Float32Array(RATE / 4)))
    act(() => hook.result.current.setSnap(false))
    act(() => hear(tone(61, 0.5)))
    expect(played()).toEqual([63, 61])
  })

  it('pulls a note part of the way, and not at all when the notes are free', async () => {
    const { hook, noteOn, played, hear } = await singing()
    await act(async () => void (await hook.result.current.setOn(true)))
    const gap = () => act(() => hear(new Float32Array(RATE / 4)))
    // A third of a semitone over C: all the way it is C, half way a sixth over, free where it was sung.
    act(() => hear(tone(60.3, 0.5)))
    gap()
    act(() => hook.result.current.change({ pull: 0.5 }))
    act(() => hear(tone(60.3, 0.5)))
    gap()
    act(() => hook.result.current.change({ pitch: 'free' }))
    act(() => hear(tone(60.3, 0.5)))
    const [whole, half, free] = played()
    expect(whole).toBe(60)
    expect(half).toBeGreaterThan(60.1)
    expect(half).toBeLessThan(60.2)
    expect(free).toBeGreaterThan(60.25)
    expect(free).toBeLessThan(60.35)
    expect(hook.result.current.heard().notes.at(-1)!.name).toMatch(/^C4 \+\d+$/)
    // On a key a note has the key's name; between two keys it has one no key has, and its own.
    const names = noteOn.mock.calls.map((call) => call[0] as number)
    expect(names[0]).toBe(60)
    expect(names[1]).toBeGreaterThanOrEqual(1000)
    expect(names[2]).toBeGreaterThanOrEqual(1000)
    expect(names[1]).not.toBe(names[2])
  })

  it('plays a softly sung note softer, as much as the dynamics say', async () => {
    const { hook, noteOn, hear } = await singing()
    await act(async () => void (await hook.result.current.setOn(true)))
    const gap = () => act(() => hear(new Float32Array(RATE / 4)))
    const shares = () => noteOn.mock.calls.map((call) => call[1] as number)
    // The first note is as loud as the voice has been: a whole key press.
    act(() => hear(tone(60, 0.8)))
    gap()
    // 20 dB under it: softer, and softer still with the dynamics all the way up.
    act(() => hear(tone(64, 0.5, 0.02)))
    gap()
    act(() => hook.result.current.change({ dynamics: 1 }))
    act(() => hear(tone(67, 0.5, 0.02)))
    gap()
    // With none, every note is a whole key press again.
    act(() => hook.result.current.change({ dynamics: 0 }))
    act(() => hear(tone(64, 0.5, 0.02)))
    const [loud, soft, softer, level] = shares()
    expect(loud).toBe(1)
    expect(soft).toBeGreaterThan(0.25)
    expect(soft).toBeLessThan(0.7)
    expect(softer).toBeLessThan(soft! * 0.6)
    expect(level).toBe(1)
    expect(hook.result.current.heard().notes.map((sung) => sung.loud >= 0.99)).toEqual([true, false, false, false])
  })

  it('says how loud the voice is and where its vowel stands as they move, and holds the vowel through a breath', async () => {
    const { hook, hear, said, last } = await singing({ stored: '{"vowelFrom":"oh","vowelTo":"ah"}' })
    await act(async () => void (await hook.result.current.setOn(true)))
    act(() => hear(vowel('oh', 0.6)))
    expect(last('loudness')).toBeGreaterThan(0.8)
    expect(last('vowel')).toBeLessThan(0.25)
    act(() => hear(vowel('ah', 0.6)))
    expect(last('vowel')).toBeGreaterThan(0.75)
    const heard = hook.result.current.heard()
    expect(heard.vowel).toBeGreaterThan(0.75)
    expect(heard.formants!.f1).toBeGreaterThan(600)
    // A breath: the loudness falls to nothing, and the vowel stays where it was.
    const held = last('vowel')!
    act(() => hear(new Float32Array(RATE / 2)))
    expect(last('loudness')).toBe(0)
    // As the voice dies away a last window may still be read; after it nothing moves.
    expect(Math.abs(last('vowel')! - held)).toBeLessThan(0.05)
    expect(hook.result.current.heard().formants).toBeNull()
  })

  it('plays no notes with them switched off, and still follows the voice', async () => {
    const { hook, noteOn, noteOff, hear, last } = await singing({ stored: '{"notes":false}' })
    await act(async () => void (await hook.result.current.setOn(true)))
    act(() => hear(tone(60, 0.5)))
    expect(noteOn).not.toHaveBeenCalled()
    expect(last('loudness')).toBeGreaterThan(0.8)
    // The note is drawn all the same.
    expect(hook.result.current.heard().notes.map((sung) => sung.pitch)).toEqual([60])
    // Switched off while a note sounds, that note is let go of.
    act(() => hook.result.current.change({ notes: true }))
    act(() => hear(new Float32Array(RATE / 4)))
    act(() => hear(tone(62, 0.5)))
    expect(noteOn).toHaveBeenCalledTimes(1)
    act(() => hook.result.current.change({ notes: false }))
    expect(noteOff).toHaveBeenCalledTimes(1)
  })

  it('has a note sung ahead of a step wait for it while the piece plays, and plays one sung after it at once', async () => {
    // A step each beat: half a second at this tempo.
    const { hook, noteOn, noteOff, hear, playhead } = await singing({ stored: '{"grid":1}' })
    await act(async () => void (await hook.result.current.setOn(true)))
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
    playhead.state = 'playing'
    // The note is sung at about 0.3 s on the timeline: ahead of the step at 0.5.
    playhead.aheadSec = 0.3
    act(() => hear(tone(60, 0.5)))
    expect(noteOn).not.toHaveBeenCalled()
    act(() => vi.advanceTimersByTime(100))
    expect(noteOn).not.toHaveBeenCalled()
    act(() => vi.advanceTimersByTime(200))
    expect(noteOn).toHaveBeenCalledTimes(1)
    // It is as long as it was sung: its end waits as its start did.
    act(() => hear(new Float32Array(RATE / 4)))
    expect(noteOff).not.toHaveBeenCalled()
    act(() => vi.advanceTimersByTime(300))
    expect(noteOff.mock.calls).toEqual([[noteOn.mock.calls[0]![0]]])

    // Sung a little after a step, it plays at once: what was sung cannot be moved back.
    playhead.aheadSec = 0.55 - 0.75
    act(() => hear(tone(62, 0.5)))
    expect(noteOn).toHaveBeenCalledTimes(2)
    act(() => hear(new Float32Array(RATE / 4)))
    expect(noteOff).toHaveBeenCalledTimes(2)

    // A short note that ended while it still waited, and Sing switched off: it never sounds.
    playhead.aheadSec = 0.3 - 1.5
    act(() => hear(tone(64, 0.15)))
    act(() => hear(new Float32Array(RATE / 8)))
    expect(noteOn).toHaveBeenCalledTimes(2)
    await act(async () => void (await hook.result.current.setOn(false)))
    act(() => vi.advanceTimersByTime(1000))
    expect(noteOn).toHaveBeenCalledTimes(2)
    expect(noteOff).toHaveBeenCalledTimes(2)
  })

  it('ends a note that still rings out its wait as the same note is sung again, and the new one sounds', async () => {
    const { hook, noteOn, noteOff, hear, playhead } = await singing({ stored: '{"grid":1}' })
    await act(async () => void (await hook.result.current.setOn(true)))
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
    playhead.state = 'playing'
    playhead.aheadSec = 0.3
    act(() => hear(tone(60, 0.5)))
    act(() => vi.advanceTimersByTime(300))
    expect(noteOn).toHaveBeenCalledTimes(1)
    // Let go of: its end waits as long as its start did.
    act(() => hear(new Float32Array(RATE / 4)))
    expect(noteOff).not.toHaveBeenCalled()
    // The same note again, a little after a step: it plays at once, while the first still rings.
    playhead.aheadSec = 0.55 - 0.75
    act(() => hear(tone(60, 0.5)))
    expect(noteOn.mock.calls.map((call) => call[0])).toEqual([60, 60])
    expect(noteOff.mock.calls).toEqual([[60]])
    // The first ended before the second began, so the instrument was struck again.
    expect(noteOff.mock.invocationCallOrder[0]!).toBeLessThan(noteOn.mock.invocationCallOrder[1]!)
    // The end the first one waited for never comes: it would take the second with it.
    act(() => vi.advanceTimersByTime(1000))
    expect(noteOff).toHaveBeenCalledTimes(1)
    act(() => hear(new Float32Array(RATE / 4)))
    expect(noteOff.mock.calls).toEqual([[60], [60]])
  })

  it('plays one note for a step two were sung into: the later one', async () => {
    const { hook, noteOn, played, hear, playhead } = await singing({ stored: '{"grid":1}' })
    await act(async () => void (await hook.result.current.setOn(true)))
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
    playhead.state = 'playing'
    // Both are sung in the half of the beat that leads to the step at 0.5.
    playhead.aheadSec = 0.26
    act(() => hear(tone(60, 0.13)))
    act(() => hear(tone(64, 0.3)))
    expect(noteOn).not.toHaveBeenCalled()
    act(() => vi.advanceTimersByTime(1000))
    expect(played()).toEqual([64])
  })

  it('waits by the tape as it runs: a step is twice as far off at half speed', async () => {
    const { hook, noteOn, hear, playhead } = await singing({ stored: '{"grid":1}' })
    await act(async () => void (await hook.result.current.setOn(true)))
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
    playhead.state = 'playing'
    playhead.rate = 0.5
    // Found a tenth of the timeline short of the step: at half speed that is a fifth of a second away,
    // and the time the pitch took to settle on top, where at full speed it sounds within 200 ms.
    playhead.aheadSec = 0.3
    act(() => hear(tone(60, 0.5)))
    act(() => vi.advanceTimersByTime(230))
    expect(noteOn).not.toHaveBeenCalled()
    act(() => vi.advanceTimersByTime(170))
    expect(noteOn).toHaveBeenCalledTimes(1)
    // A tape that stands still has no step to wait for.
    playhead.rate = 0
    act(() => hear(new Float32Array(RATE / 4)))
    act(() => vi.advanceTimersByTime(1000))
    noteOn.mockClear()
    act(() => hear(tone(62, 0.5)))
    expect(noteOn).toHaveBeenCalledTimes(1)
  })

  it('drops a note that waits for its step when the mode or the feel changes', async () => {
    for (const change of [{ feel: 'quick' }, { mode: 'hits' }] as const) {
      const { hook, noteOn, noteOff, hear, playhead } = await singing({ stored: '{"grid":1}' })
      await act(async () => void (await hook.result.current.setOn(true)))
      vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
      playhead.state = 'playing'
      playhead.aheadSec = 0.3
      act(() => hear(tone(60, 0.5)))
      expect(noteOn).not.toHaveBeenCalled()
      act(() => hook.result.current.change(change))
      act(() => vi.advanceTimersByTime(1000))
      expect(noteOn, JSON.stringify(change)).not.toHaveBeenCalled()
      expect(noteOff, JSON.stringify(change)).not.toHaveBeenCalled()
      vi.useRealTimers()
      cleanup()
    }
  })

  it('waits for no step while the piece stands still, or with Tight at nothing', async () => {
    const still = await singing({ stored: '{"grid":4}' })
    await act(async () => void (await still.hook.result.current.setOn(true)))
    still.playhead.aheadSec = 0.1
    act(() => still.hear(tone(60, 0.5)))
    expect(still.noteOn).toHaveBeenCalledTimes(1)

    const loose = await singing({ stored: '{"grid":4,"tight":0}' })
    await act(async () => void (await loose.hook.result.current.setOn(true)))
    loose.playhead.state = 'playing'
    loose.playhead.aheadSec = 0.1
    act(() => loose.hear(tone(60, 0.5)))
    expect(loose.noteOn).toHaveBeenCalledTimes(1)
  })

  it('learns the two vowels from the voice: hold one, then the other', async () => {
    const { hook, hear, storage } = await singing()
    // Not listening: there is no voice to learn from, and it says so.
    let began = true
    act(() => {
      began = hook.result.current.learn()
    })
    expect(began).toBe(false)
    expect(hook.result.current.note).toContain('switch Sing on')
    await act(async () => void (await hook.result.current.setOn(true)))
    vi.useFakeTimers({ toFake: ['setInterval', 'clearInterval'] })
    /** Sings, with the clock that Learn looks at the mouth by running beside it. */
    const sing = (samples: Float32Array) => {
      const step = Math.round(RATE * 0.05)
      for (let from = 0; from < samples.length; from += step) {
        act(() => hear(samples.slice(from, from + step)))
        act(() => vi.advanceTimersByTime(50))
      }
    }
    act(() => {
      began = hook.result.current.learn()
    })
    expect(began).toBe(true)
    expect(hook.result.current.learning).toBe('from')
    sing(vowel('oo', 0.9))
    expect(hook.result.current.learning).toBe('to')
    // The same vowel held on is not the other one.
    sing(vowel('oo', 0.6))
    expect(hook.result.current.learning).toBe('to')
    sing(vowel('eh', 0.9))
    expect(hook.result.current.learning).toBeNull()
    const { vowelFrom, vowelTo } = hook.result.current
    expect(vowelFrom).toMatchObject({ f1: expect.any(Number), f2: expect.any(Number) })
    const from = vowelFrom as { f1: number; f2: number }
    const to = vowelTo as { f1: number; f2: number }
    // OO sits low and back, E higher and to the front: the second resonance is far higher.
    expect(from.f2).toBeLessThan(1200)
    expect(to.f2).toBeGreaterThan(1500)
    expect(JSON.parse(storage.setItem.mock.calls.at(-1)![1] as string).vowelTo).toEqual(vowelTo)
  })

  it('gives up on a vowel that is never held, and stops learning when Sing stops', async () => {
    const { hook, hear } = await singing()
    await act(async () => void (await hook.result.current.setOn(true)))
    vi.useFakeTimers({ toFake: ['setInterval', 'clearInterval'] })
    act(() => void hook.result.current.learn())
    act(() => hear(new Float32Array(RATE / 4)))
    act(() => vi.advanceTimersByTime(11_000))
    expect(hook.result.current.learning).toBeNull()
    expect(hook.result.current.note).toContain('no vowel held long enough')
    expect(hook.result.current.vowelFrom).toBe('oh')

    act(() => void hook.result.current.learn())
    expect(hook.result.current.learning).toBe('from')
    act(() => hook.result.current.cancelLearn())
    expect(hook.result.current.learning).toBeNull()
    act(() => void hook.result.current.learn())
    await act(async () => void (await hook.result.current.setOn(false)))
    expect(hook.result.current.learning).toBeNull()
  })

  it('stops learning when Sing is set to Hits: there is no vowel in a hit', async () => {
    const { hook } = await singing()
    await act(async () => void (await hook.result.current.setOn(true)))
    act(() => void hook.result.current.learn())
    expect(hook.result.current.learning).toBe('from')
    act(() => hook.result.current.setMode('hits'))
    expect(hook.result.current.learning).toBeNull()
  })

  it('does not learn a vowel from the tail of a note: what it takes is being sung', async () => {
    const { hook, hear } = await singing()
    await act(async () => void (await hook.result.current.setOn(true)))
    vi.useFakeTimers({ toFake: ['setInterval', 'clearInterval'] })
    // A vowel too short to be held, then the hiss of a room, which is no voice: the mouth is not read
    // from it, and the vowel that was last read is not taken for one that is held. Whole chunks, so
    // that nothing is missing between them.
    act(() => hear(vowel('oo', 0.3).slice(0, CHUNK * 22)))
    expect(hook.result.current.heard().formants).not.toBeNull()
    act(() => void hook.result.current.learn())
    const room = Float32Array.from({ length: CHUNK * 80 }, () => 0.2 * (Math.random() - 0.5))
    for (let from = 0; from < room.length; from += CHUNK * 4) {
      act(() => hear(room.slice(from, from + CHUNK * 4)))
      act(() => vi.advanceTimersByTime(50))
    }
    // The vowel itself holds where it was, as a hand left on a wheel: only what asks what is sung now hears none.
    expect(hook.result.current.view.read()?.listener.vowelNow).not.toBeNull()
    expect(hook.result.current.learning).toBe('from')
    expect(hook.result.current.heard().formants).toBeNull()
  })

  it('lets go of the note that sounds when Sing is switched off, the input goes, or audio stops', async () => {
    for (const end of ['off', 'input', 'audio'] as const) {
      const { hook, noteOn, noteOff, hear } = await singing()
      await act(async () => void (await hook.result.current.setOn(true)))
      act(() => hear(tone(60, 0.5)))
      expect(noteOn).toHaveBeenCalledTimes(1)
      expect(noteOff).not.toHaveBeenCalled()
      if (end === 'off') await act(async () => void (await hook.result.current.setOn(false)))
      if (end === 'input') hook.rerender({ started: true, inputOn: false, scale: { root: 0, scale: 'major' } })
      if (end === 'audio') hook.rerender({ started: false, inputOn: true, scale: { root: 0, scale: 'major' } })
      expect(noteOff.mock.calls, end).toEqual([[noteOn.mock.calls[0]![0]]])
      expect(hook.result.current.on, end).toBe(false)
    }
  })

  it('remembers what it is set to, and plays no notes in Hits', async () => {
    const { hook, storage, noteOn, hear } = await singing({ stored: '{"mode":"voice","snap":true,"voice":false}' })
    act(() => hook.result.current.setMode('hits'))
    act(() => hook.result.current.setVoice(true))
    act(() => hook.result.current.change({ feel: 'steady', tight: 0.5 }))
    expect(hook.result.current).toMatchObject({ mode: 'hits', voice: true, feel: 'steady', tight: 0.5 })
    expect(JSON.parse(storage.setItem.mock.calls.at(-1)![1] as string)).toEqual({
      ...DEFAULT_SING,
      mode: 'hits',
      voice: true,
      feel: 'steady',
      tight: 0.5,
    })
    // A change that changes nothing is not stored again.
    const stored = storage.setItem.mock.calls.length
    act(() => hook.result.current.change({ feel: 'steady' }))
    expect(storage.setItem.mock.calls.length).toBe(stored)
    await act(async () => void (await hook.result.current.setOn(true)))
    act(() => hear(tone(60, 0.5)))
    expect(noteOn).not.toHaveBeenCalled()
  })

  it('points Keep at everything played when it is not listening to what Sing makes', async () => {
    const { hook, keep } = await singing({ source: 'strokes' })
    await act(async () => void (await hook.result.current.setOn(true)))
    expect(keep.setSource).toHaveBeenCalledWith('played')
    // Keys alone holds the sung notes, but not the voice Hits is cut from.
    const keys = await singing({ source: 'keys' })
    await act(async () => void (await keys.hook.result.current.setOn(true)))
    expect(keys.keep.setSource).not.toHaveBeenCalled()
    act(() => keys.hook.result.current.setMode('hits'))
    expect(keys.keep.setSource).toHaveBeenCalledWith('played')
  })

  it('keeps sung notes from the keys, and the voice beside them only when asked', async () => {
    const { hook, keep } = await singing()
    await act(async () => void (await hook.result.current.keepSung()))
    expect(keep.keep.mock.calls[0]![2]!.only).toEqual(['keys'])
    expect(keep.keep.mock.calls[0]![2]!.nothing!(32)).toBe('Nothing was sung into notes in the last 32 seconds.')
    act(() => hook.result.current.setVoice(true))
    await act(async () => void (await hook.result.current.keepSung()))
    expect(keep.keep.mock.calls[1]![2]!.only).toEqual(['keys', 'input'])
  })

  it('keeps hits from the input, chopped and named, on the grid while the snap is on', async () => {
    const { hook, keep } = await singing({ stored: '{"mode":"hits"}' })
    await act(async () => void (await hook.result.current.keepSung()))
    const how = keep.keep.mock.calls[0]![2]!
    expect(how.only).toEqual(['input'])
    expect(how.label!('input')).toBe('Hits')
    expect(how.nothing!(32)).toBe('No hits were heard in the last 32 seconds.')
    // A phrase with no hit in it is nothing to keep; one with a click in it is chopped to that.
    const phrase = (samples: Float32Array): KeptPhrase => ({
      audio: { sampleRate: RATE, channels: [samples] },
      durationSec: samples.length / RATE,
      notes: [],
      layers: [{ startSec: 2.03, durationSec: samples.length / RATE, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0 }],
    })
    expect(how.shape!(phrase(new Float32Array(RATE)), 'input')).toBeNull()
    const click = new Float32Array(RATE)
    for (let index = 0; index < 2000; index += 1) click[RATE / 2 + index] = 0.5 * Math.sin(index * 0.9) * Math.exp(-index / 400)
    const chopped = how.shape!(phrase(click), 'input')!
    // 2.53 s on the timeline goes to 2.5: the stroke starts half a step early to make the room.
    expect(chopped.layers[0]!.startSec).toBeCloseTo(2.03 - 0.0625, 6)
    act(() => hook.result.current.setSnap(false))
    await act(async () => void (await hook.result.current.keepSung()))
    expect(keep.keep.mock.calls[1]![2]!.shape!(phrase(click), 'input')!.layers[0]!.startSec).toBe(2.03)
    // With Tight at nothing the grid moves nothing either.
    act(() => hook.result.current.change({ snap: true, tight: 0 }))
    await act(async () => void (await hook.result.current.keepSung()))
    expect(keep.keep.mock.calls[2]![2]!.shape!(phrase(click), 'input')!.layers[0]!.startSec).toBe(2.03)
  })

  it('does not keep from a Keep that holds nothing sung: it points it at Played and says so', async () => {
    const { hook, keep } = await singing({ source: 'mix' })
    let outcome: unknown
    await act(async () => {
      outcome = await hook.result.current.keepSung()
    })
    expect(outcome).toMatchObject({ kept: false })
    expect(keep.keep).not.toHaveBeenCalled()
    expect(keep.setSource).toHaveBeenCalledWith('played')
    expect(hook.result.current.note).toContain('Mix')
  })

  it('says how much earlier sung notes land: the time the pitch took to settle, and the way in', async () => {
    const { hook, hear } = await singing()
    expect(hook.result.current.earlierSec('keys')).toBe(0)
    await act(async () => void (await hook.result.current.setOn(true)))
    act(() => hear(tone(60, 0.5)))
    const earlier = hook.result.current.earlierSec('keys')
    expect(earlier).toBeGreaterThan(0.06)
    expect(earlier).toBeLessThan(0.2)
    // The voice itself is moved by its round trip already.
    expect(hook.result.current.earlierSec('input')).toBe(0)
    // A take of what the voice plays is placed by the same.
    expect(hook.result.current.lagSec()).toBe(earlier)
  })

  it('places a take that begins before the first note by the lag it expects', async () => {
    const { hook, hear } = await singing()
    // Sing has not listened yet: there is nothing a note would be late by.
    expect(hook.result.current.lagSec()).toBe(0)
    await act(async () => void (await hook.result.current.setOn(true)))
    // No note yet, and nothing has come in: the time the pitch takes to settle and half a window, and the way in.
    expect(hook.result.current.lagSec()).toBeCloseTo(SING_SETTLE_SEC + 1024 / RATE + 0.02, 6)
    // Silence comes in, a chunk at a time: a chunk is waited for too.
    act(() => hear(new Float32Array(CHUNK * 4)))
    const expected = hook.result.current.lagSec()
    expect(expected).toBeCloseTo(SING_SETTLE_SEC + (1024 + CHUNK) / RATE + 0.02, 6)
    // Nothing sung can be in Keep's buffer yet: Keep moves nothing.
    expect(hook.result.current.earlierSec('keys')).toBe(0)
    // A slower feel settles later.
    act(() => hook.result.current.change({ feel: 'steady' }))
    expect(hook.result.current.lagSec()).toBeGreaterThan(expected)
  })

  it('plays the Keys with the voice from one switch: Sing on, hearing a voice, its notes playing', async () => {
    // Left on Hits with the notes off: Voice in the Play block asks for the voice to play, whatever Sing was set to.
    const { hook, engine, recorder, played, hear } = await singing({ stored: JSON.stringify({ mode: 'hits', notes: false }) })
    expect(hook.result.current.plays).toBe(false)
    let plays = false
    await act(async () => {
      plays = await hook.result.current.play(true)
    })
    expect(plays).toBe(true)
    expect(hook.result.current).toMatchObject({ on: true, mode: 'voice', notes: true, plays: true })
    expect(recorder.start).toHaveBeenCalledTimes(1)
    act(() => hear(tone(60, 0.5)))
    expect(played()).toEqual([60])
    // The microphone is in no take while it only plays the Keys.
    expect(engine.setVoiceOnly).toHaveBeenLastCalledWith(true)

    // Sing's own switches are the same ones: no notes, or hits, and the voice does not play the Keys.
    act(() => hook.result.current.change({ notes: false }))
    expect(hook.result.current).toMatchObject({ on: true, plays: false })
    expect(engine.setVoiceOnly).toHaveBeenLastCalledWith(false)
    act(() => hook.result.current.change({ notes: true }))
    expect(hook.result.current.plays).toBe(true)
    act(() => hook.result.current.setMode('hits'))
    expect(hook.result.current).toMatchObject({ on: true, plays: false })

    // Off is Sing off.
    await act(async () => void (await hook.result.current.play(true)))
    await act(async () => {
      plays = await hook.result.current.play(false)
    })
    expect(plays).toBe(false)
    expect(hook.result.current).toMatchObject({ on: false, plays: false })
    expect(recorder.stop).toHaveBeenCalledTimes(1)
    expect(engine.setVoiceOnly).toHaveBeenLastCalledWith(false)
  })

  it('leaves the microphone in the takes once the voice is asked for too', async () => {
    const { hook, engine } = await singing()
    await act(async () => void (await hook.result.current.play(true)))
    expect(engine.setVoiceOnly).toHaveBeenLastCalledWith(true)
    act(() => hook.result.current.setVoice(true))
    expect(hook.result.current.plays).toBe(true)
    expect(engine.setVoiceOnly).toHaveBeenLastCalledWith(false)
    act(() => hook.result.current.setVoice(false))
    expect(engine.setVoiceOnly).toHaveBeenLastCalledWith(true)
  })

  it('says why the voice does not play when there is no input, and stays off', async () => {
    const none = await singing({ input: false })
    let plays = true
    await act(async () => {
      plays = await none.hook.result.current.play(true)
    })
    expect(plays).toBe(false)
    expect(none.hook.result.current).toMatchObject({ on: false, plays: false })
    expect(none.hook.result.current.note).toBe('Sing listens to the live input. No microphone was found.')
    expect(none.engine.setVoiceOnly).not.toHaveBeenCalledWith(true)
  })
})
