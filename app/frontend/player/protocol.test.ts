// The set player's protocol: what a call, an answer and an event look like on
// the channel, how each side reads them back, and how a host names a scene
// and a line.

import { describe, expect, it } from 'vitest'

import {
  PLAYER_CALLS,
  PLAYER_EVENTS,
  PLAYER_TAG,
  PLAYER_VERSION,
  answer,
  eventMessage,
  named,
  readAnswer,
  readEvent,
  readLine,
  readRequest,
  readStranger,
  refusal,
  request,
  type PlayerState,
} from './protocol'

const CLOSED: PlayerState = {
  open: false,
  name: null,
  sound: false,
  playing: false,
  bpm: 0,
  scenes: [],
  cues: [],
  dials: [],
  sounds: [],
  scene: null,
  queued: null,
  following: false,
  performing: false,
  volume: 1,
  silent: [],
}

/** A message with the player's tag on it. */
const tagged = (rest: Record<string, unknown>, version: unknown = PLAYER_VERSION) => ({ [PLAYER_TAG]: version, ...rest })

describe('what is said on the channel', () => {
  it('carries the player’s tag with the protocol’s version', () => {
    expect(PLAYER_TAG).toBe('ambientTownPlayer')
    expect(PLAYER_VERSION).toBe(1)
    expect(request(3, 'go', { scene: 'Dusk' })).toEqual({ ambientTownPlayer: 1, id: 3, call: 'go', args: { scene: 'Dusk' } })
    expect(answer(3, CLOSED)).toEqual({ ambientTownPlayer: 1, id: 3, ok: true, result: CLOSED })
    expect(refusal(3, 'No.')).toEqual({ ambientTownPlayer: 1, id: 3, ok: false, error: 'No.' })
    expect(eventMessage('ready', { version: 1 })).toEqual({ ambientTownPlayer: 1, event: 'ready', data: { version: 1 } })
  })

  it('has eleven calls and seven events', () => {
    expect([...PLAYER_CALLS].sort()).toEqual(
      ['cue', 'dial', 'follow', 'go', 'open', 'play', 'reset', 'sound', 'state', 'stop', 'volume'],
    )
    expect([...PLAYER_EVENTS].sort()).toEqual(['bar', 'beat', 'cue', 'queue', 'ready', 'scene', 'state'])
  })
})

describe('a call as the player reads it', () => {
  it('is read back as it was made', () => {
    for (const call of PLAYER_CALLS) {
      const asked = tagged({ id: 7, call, args: {} })
      expect(readRequest(asked)).toEqual(asked)
    }
    const go = request(8, 'go', { scene: 'Dusk', on: 'bar', over: 2 })
    expect(readRequest(go)).toEqual(go)
    const file = new ArrayBuffer(4)
    expect(readRequest(request(1, 'open', { file }))?.args).toEqual({ file })
  })

  it('has no arguments when none were sent', () => {
    expect(readRequest(tagged({ id: 2, call: 'stop' }))).toEqual(tagged({ id: 2, call: 'stop', args: {} }))
  })

  it('keeps the version it was tagged with', () => {
    expect(readRequest(tagged({ id: 2, call: 'stop' }, 2))?.[PLAYER_TAG]).toBe(2)
  })

  it('is nothing without the tag, a number to answer by, a call it knows and arguments by name', () => {
    expect(readRequest({ id: 1, call: 'stop', args: {} })).toBeNull()
    expect(readRequest(tagged({ id: 1, call: 'stop' }, 'one'))).toBeNull()
    expect(readRequest(tagged({ call: 'stop' }))).toBeNull()
    expect(readRequest(tagged({ id: '1', call: 'stop' }))).toBeNull()
    expect(readRequest(tagged({ id: Number.NaN, call: 'stop' }))).toBeNull()
    expect(readRequest(tagged({ id: Number.POSITIVE_INFINITY, call: 'stop' }))).toBeNull()
    expect(readRequest(tagged({ id: 1, call: 'dance' }))).toBeNull()
    expect(readRequest(tagged({ id: 1 }))).toBeNull()
    expect(readRequest(tagged({ id: 1, call: 'stop', args: [] }))).toBeNull()
    expect(readRequest(tagged({ id: 1, call: 'stop', args: 'now' }))).toBeNull()
    expect(readRequest(tagged({ id: 1, call: 'stop', args: null }))).toBeNull()
  })

  it('is nothing for what is no object at all', () => {
    for (const value of [null, undefined, 'stop', 7, true, [tagged({ id: 1, call: 'stop' })]]) {
      expect(readRequest(value)).toBeNull()
      expect(readStranger(value)).toBeNull()
      expect(readAnswer(value)).toBeNull()
      expect(readEvent(value)).toBeNull()
    }
  })
})

describe('a call by a name this build does not know', () => {
  it('is read as far as it takes to refuse it', () => {
    expect(readStranger(tagged({ id: 9, call: 'dance', args: { fast: true } }))).toEqual({ id: 9, call: 'dance' })
    // Arguments nobody can read make a call a stranger too.
    expect(readStranger(tagged({ id: 9, call: 'stop', args: [] }))).toEqual({ id: 9, call: 'stop' })
  })

  it('is not one the player knows, nor an answer, an event or something untagged', () => {
    expect(readStranger(request(1, 'stop', {}))).toBeNull()
    expect(readStranger(answer(1, CLOSED))).toBeNull()
    expect(readStranger(eventMessage('ready', { version: 1 }))).toBeNull()
    expect(readStranger({ id: 9, call: 'dance' })).toBeNull()
    expect(readStranger(tagged({ id: Number.NaN, call: 'dance' }))).toBeNull()
    expect(readStranger(tagged({ id: 9, call: 4 }))).toBeNull()
  })
})

describe('an answer as the client reads it', () => {
  it('is the state when the call was done', () => {
    expect(readAnswer(answer(4, CLOSED))).toEqual({ ambientTownPlayer: 1, id: 4, ok: true, result: CLOSED })
  })

  it('is the reason when it was refused, and says so when none was given', () => {
    expect(readAnswer(refusal(4, 'No piece is open.'))).toEqual({ ambientTownPlayer: 1, id: 4, ok: false, error: 'No piece is open.' })
    expect(readAnswer(tagged({ id: 4, ok: false }))).toMatchObject({ ok: false, error: 'The player gave no reason.' })
    expect(readAnswer(tagged({ id: 4, ok: false, error: 12 }))).toMatchObject({ error: 'The player gave no reason.' })
  })

  it('is nothing without the tag, a number, a yes or no, or a state to go with a yes', () => {
    expect(readAnswer({ id: 4, ok: true, result: CLOSED })).toBeNull()
    expect(readAnswer(tagged({ ok: true, result: CLOSED }))).toBeNull()
    expect(readAnswer(tagged({ id: '4', ok: true, result: CLOSED }))).toBeNull()
    expect(readAnswer(tagged({ id: Number.NaN, ok: true, result: CLOSED }))).toBeNull()
    expect(readAnswer(tagged({ id: Number.POSITIVE_INFINITY, ok: false, error: 'No.' }))).toBeNull()
    expect(readAnswer(tagged({ id: 4, ok: 'yes', result: CLOSED }))).toBeNull()
    expect(readAnswer(tagged({ id: 4, ok: true }))).toBeNull()
    expect(readAnswer(tagged({ id: 4, ok: true, result: [] }))).toBeNull()
    expect(readAnswer(request(4, 'stop', {}))).toBeNull()
    expect(readAnswer(eventMessage('ready', { version: 1 }))).toBeNull()
  })
})

describe('an event as the client reads it', () => {
  it('is read back as it was made', () => {
    const bar = eventMessage('bar', { bar: 2, pass: 1, time: 12, now: 11.9 })
    expect(readEvent(bar)).toEqual(bar)
    expect(readEvent(eventMessage('state', CLOSED))).toEqual({ ambientTownPlayer: 1, event: 'state', data: CLOSED })
  })

  it('is nothing without the tag, an event it knows and something told', () => {
    expect(readEvent({ event: 'ready', data: { version: 1 } })).toBeNull()
    expect(readEvent(tagged({ event: 'applause', data: {} }))).toBeNull()
    expect(readEvent(tagged({ event: 'ready' }))).toBeNull()
    expect(readEvent(tagged({ event: 'ready', data: 1 }))).toBeNull()
    expect(readEvent(tagged({ event: 'ready', data: [1] }))).toBeNull()
    expect(readEvent(request(1, 'stop', {}))).toBeNull()
    expect(readEvent(answer(1, CLOSED))).toBeNull()
  })
})

describe('what a host means by a name', () => {
  const scenes = [
    { id: 'scene-1', name: 'Dawn' },
    { id: 'scene-2', name: 'Dusk' },
    { id: 'dawn', name: 'Night' },
    { id: 'scene-4', name: 'dusk' },
  ]

  it('is the one with that id, or that name', () => {
    expect(named(scenes, 'scene-2')).toBe(scenes[1])
    expect(named(scenes, 'Dawn')).toBe(scenes[0])
  })

  it('is matched without regard to case, and without the room around it', () => {
    expect(named(scenes, 'NIGHT')).toBe(scenes[2])
    expect(named(scenes, '  night ')).toBe(scenes[2])
  })

  it('is the id before a name, and the name as written before the same in another case', () => {
    // "dawn" is the id of Night and, but for its case, the name of Dawn.
    expect(named(scenes, 'dawn')).toBe(scenes[2])
    expect(named(scenes, 'dusk')).toBe(scenes[3])
    expect(named(scenes, 'Dusk')).toBe(scenes[1])
    expect(named(scenes, 'DUSK')).toBe(scenes[1])
  })

  it('is nobody when the piece has none of that name', () => {
    expect(named(scenes, 'Noon')).toBeNull()
    expect(named(scenes, '')).toBeNull()
    expect(named([], 'Dawn')).toBeNull()
    // An id is as it is written.
    expect(named(scenes, 'SCENE-2')).toBeNull()
  })
})

describe('the line a move waits for', () => {
  it('is left to the piece when the host says none', () => {
    expect(readLine(undefined)).toBeUndefined()
    expect(readLine(null)).toBeUndefined()
  })

  it('is now, the beat, the bar, or a whole number of bars from 1 to 64', () => {
    expect(['now', 'beat', 'bar', 1, 4, 64].map(readLine)).toEqual(['now', 'beat', 'bar', 1, 4, 64])
  })

  it('is refused as anything else, with what it can be', () => {
    for (const value of [0, 65, -1, 1.5, Number.NaN, Number.POSITIVE_INFINITY, 'soon', '4', 'Bar', true, {}]) {
      expect(() => readLine(value)).toThrow(/"now", "beat", "bar" or a whole number of bars from 1 to 64/)
    }
  })
})
