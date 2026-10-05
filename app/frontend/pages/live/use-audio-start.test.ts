import { describe, expect, it } from 'vitest'

import { HELD_AFTER_MS, WAKE_EVENTS, audioStatus, type AudioProgress } from './use-audio-start'

function progress(overrides: Partial<AudioProgress> = {}): AudioProgress {
  return { built: false, contextState: null, failed: false, waited: false, ...overrides }
}

describe('audioStatus', () => {
  it('is starting until there is a context, and while the engine is built on a running one', () => {
    expect(audioStatus(progress())).toBe('starting')
    expect(audioStatus(progress({ contextState: 'running' }))).toBe('starting')
  })

  it('is live only once the engine exists and its context runs', () => {
    expect(audioStatus(progress({ built: true, contextState: 'running' }))).toBe('live')
    expect(audioStatus(progress({ built: true, contextState: 'suspended' }))).not.toBe('live')
    expect(audioStatus(progress({ built: false, contextState: 'running', waited: true }))).not.toBe(
      'live',
    )
  })

  it('gives a context that opens suspended a moment before calling it held', () => {
    // Every context opens suspended, and runs a moment later where the browser lets it.
    expect(audioStatus(progress({ contextState: 'suspended' }))).toBe('starting')
    expect(audioStatus(progress({ contextState: 'suspended', waited: true }))).toBe('held')
    expect(HELD_AFTER_MS).toBeGreaterThan(0)
  })

  it('is held as soon as the engine stands on a context that does not run', () => {
    expect(audioStatus(progress({ built: true, contextState: 'suspended' }))).toBe('held')
    // The system took the output away (a call, another app): the same remedy.
    const interrupted = 'interrupted' as AudioContextState
    expect(audioStatus(progress({ built: true, contextState: interrupted }))).toBe('held')
  })

  it('is failed whenever starting threw, whatever else is known', () => {
    expect(audioStatus(progress({ failed: true }))).toBe('failed')
    expect(audioStatus(progress({ failed: true, contextState: 'suspended', waited: true }))).toBe(
      'failed',
    )
    expect(audioStatus(progress({ failed: true, built: true, contextState: 'running' }))).toBe(
      'failed',
    )
  })
})

describe('audioStatus, switched off', () => {
  it('is remote whatever is left of the last engine, and whatever failed before', () => {
    expect(audioStatus(progress({ off: true }))).toBe('remote')
    // The engine that was switched off is still closing its context.
    expect(audioStatus(progress({ off: true, built: true, contextState: 'running' }))).toBe('remote')
    expect(audioStatus(progress({ off: true, contextState: 'suspended', waited: true }))).toBe('remote')
    expect(audioStatus(progress({ off: true, failed: true }))).toBe('remote')
  })

  it('is what it would have been once the switch is on again', () => {
    expect(audioStatus(progress({ off: false }))).toBe('starting')
    expect(audioStatus(progress({ off: false, built: true, contextState: 'running' }))).toBe('live')
  })
})

describe('WAKE_EVENTS', () => {
  it('covers a mouse press, a finished touch and a key', () => {
    // A touch counts as using the page when the finger lifts, not when it lands,
    // and Safari on a phone is only sure to count it by touchend and click.
    expect([...WAKE_EVENTS]).toEqual(['pointerdown', 'pointerup', 'touchend', 'click', 'keydown'])
  })
})
