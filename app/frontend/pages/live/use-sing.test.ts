// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { KeptPhrase } from '@/audio/keep-buffer'
import type { LiveEngine } from '@/audio/live-engine'
import type { ScaleLock } from '@/audio/play-tools'
import type { KeepHow, KeepSource } from './use-keep'
import { DEFAULT_SING, SING_KEY, noteName, readSing, singGridSec, useSing } from './use-sing'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

afterEach(cleanup)

const RATE = 44100
const CHUNK = 512
const hz = (midi: number) => 440 * 2 ** ((midi - 69) / 12)

/** A steady tone with a harmonic, as a voice holding a note. */
function tone(midi: number, seconds: number): Float32Array {
  return Float32Array.from({ length: Math.round(seconds * RATE) }, (_, index) => {
    const phase = (2 * Math.PI * hz(midi) * index) / RATE
    return 0.2 * (Math.sin(phase) + 0.5 * Math.sin(2 * phase))
  })
}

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
  const engine = { context, singRecorder: vi.fn(async () => recorder) } as unknown as LiveEngine
  const engineRef = { current: engine as LiveEngine | null }
  const storage = { getItem: (key: string) => (key === SING_KEY ? stored : null), setItem: vi.fn() }
  const noteOn = vi.fn()
  const noteOff = vi.fn()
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
  return { hook, engine, engineRef, recorder, storage, noteOn, noteOff, keep, ensureInput, hear, listeners }
}

describe('readSing', () => {
  it('reads what was stored, and falls back to Voice with the snap on', () => {
    expect(readSing(null)).toEqual(DEFAULT_SING)
    expect(readSing({ getItem: () => '{"mode":"hits","snap":false,"voice":true}' })).toEqual({ mode: 'hits', snap: false, voice: true })
    expect(readSing({ getItem: () => '{"mode":"drums","snap":"yes"}' })).toEqual(DEFAULT_SING)
    expect(readSing({ getItem: () => 'not json' })).toEqual(DEFAULT_SING)
  })

  it('names notes, and reads the grid off the tempo', () => {
    expect([60, 63, 46].map(noteName)).toEqual(['C4', 'E♭4', 'B♭2'])
    // A quarter of a beat: at 120 bpm an eighth of a second.
    expect(singGridSec()).toBeCloseTo(0.125, 6)
  })
})

describe('useSing', () => {
  it('is off until it is switched on, and then listens to the input', async () => {
    const { hook, recorder, ensureInput, listeners } = await singing()
    expect(hook.result.current).toMatchObject({ on: false, mode: 'voice', snap: true, voice: false, note: null })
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
    const { hook, noteOn, noteOff, hear, recorder } = await singing()
    await act(async () => void (await hook.result.current.setOn(true)))
    // E flat, then G: in C major the first goes to D.
    act(() => hear(tone(63, 0.6)))
    expect(noteOn.mock.calls).toEqual([[62]])
    act(() => hear(tone(67, 0.6)))
    expect(noteOn.mock.calls).toEqual([[62], [67]])
    expect(noteOff.mock.calls).toEqual([[62]])
    act(() => hear(new Float32Array(RATE / 2)))
    expect(noteOff.mock.calls).toEqual([[62], [67]])
    // What was heard is let go of: nothing is cut out of this capture.
    expect(recorder.release).toHaveBeenCalled()
    const heard = hook.result.current.heard()
    expect(heard.notes.map((sung) => [sung.pitch, sung.name])).toEqual([[62, 'D4'], [67, 'G4']])
    expect(heard.notes[1]!.durationSec).toBeGreaterThan(0.4)
    expect(hook.result.current.view.read()?.listener.notes.length).toBe(2)
  })

  it('follows the key as it is now, and takes the nearest key with the snap off', async () => {
    const { hook, noteOn, hear } = await singing()
    await act(async () => void (await hook.result.current.setOn(true)))
    hook.rerender({ started: true, inputOn: true, scale: { root: 3, scale: 'major' } })
    act(() => hear(tone(63, 0.5)))
    act(() => hear(new Float32Array(RATE / 4)))
    act(() => hook.result.current.setSnap(false))
    act(() => hear(tone(61, 0.5)))
    expect(noteOn.mock.calls).toEqual([[63], [61]])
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
      expect(noteOff.mock.calls, end).toEqual([[60]])
      expect(hook.result.current.on, end).toBe(false)
    }
  })

  it('remembers the mode, the snap and the voice, and plays no notes in Hits', async () => {
    const { hook, storage, noteOn, hear } = await singing({ stored: '{"mode":"voice","snap":true,"voice":false}' })
    act(() => hook.result.current.setMode('hits'))
    act(() => hook.result.current.setVoice(true))
    expect(hook.result.current).toMatchObject({ mode: 'hits', voice: true })
    expect(JSON.parse(storage.setItem.mock.calls.at(-1)![1] as string)).toEqual({ mode: 'hits', snap: true, voice: true })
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
  })
})
