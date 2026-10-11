import { describe, expect, it, vi } from 'vitest'

import type { ControlTarget, Mapping, MappingTable } from '@kieranklaassen/live-mix'

import { memoryStorage } from '@/agent/testing'
import { createLiveControlSurface, liveControl } from './live-controls'
import {
  VOICE_EVERY_SEC,
  VOICE_MAP_STORAGE_KEY,
  VOICE_STEP,
  VoiceSender,
  WHOLE_RANGE,
  markGone,
  clearVoiceKnobs,
  giveVoiceKnob,
  rangeFrom,
  setVoiceKnobRange,
  voiceCanMove,
  voiceControlSource,
  voiceEvent,
  voiceMapping,
  voiceMoves,
  voiceOutput,
  voiceRange,
  voiceShare,
  voiceSourceOf,
  withVoiceSemantics,
} from './voice-map'

const FILTER: ControlTarget = { kind: 'device', device: 'filter-1', param: 'frequency' }
const TONE: ControlTarget = { kind: 'macro', macro: 'perform.tone' }
const LEVEL = liveControl('synth.level').target
const BUTTON: ControlTarget = { kind: 'action', id: 'ui:transport-loop' }

const surface = (storage = memoryStorage()) =>
  createLiveControlSurface(() => null, { storage, key: VOICE_MAP_STORAGE_KEY, semantics: withVoiceSemantics })

describe('the two sources of the voice', () => {
  it('are named to the surface as two addresses, and known again by them', () => {
    expect(voiceControlSource('vowel')).toEqual({ kind: 'osc', address: '/voice/vowel', arg: 0 })
    expect(voiceSourceOf(voiceControlSource('loudness'))).toBe('loudness')
    expect(voiceSourceOf({ kind: 'osc', address: '/voice/pitch', arg: 0 })).toBeNull()
    expect(voiceSourceOf({ kind: 'osc', address: '/voice/vowel', arg: 1 })).toBeNull()
    expect(voiceSourceOf({ kind: 'key', code: 'KeyQ' })).toBeNull()
  })

  it('move what has a position: no button, and no switch', () => {
    expect([FILTER, TONE, LEVEL].map(voiceCanMove)).toEqual([true, true, true])
    expect(voiceCanMove(BUTTON)).toBe(false)
    // A switch has two places: a voice would flip it every time it crossed the middle.
    expect(voiceCanMove({ kind: 'strip', track: 'synth', control: 'mute' })).toBe(false)
    expect(voiceCanMove({ kind: 'strip', track: 'synth', control: 'solo' })).toBe(false)
    expect(voiceCanMove(liveControl('input.monitor').target)).toBe(false)
    // One that was stored before is dropped as the table is read.
    const table = surface()
    table.map({ ...voiceMapping('loudness', LEVEL), target: { kind: 'strip', track: 'synth', control: 'mute' } })
    expect(table.table).toEqual([])
  })

  it('says which moves have lost their knob, once it can be asked', () => {
    const moves = [
      { source: 'vowel' as const, target: FILTER },
      { source: 'loudness' as const, target: LEVEL },
      { source: 'loudness' as const, target: TONE },
    ]
    // The filter was removed from the piece: its knob reads as nothing. It is still listed, to be taken off.
    const read = (target: ControlTarget) => (target === FILTER ? null : 0.5)
    expect(markGone(moves, { read }).map((move) => [move.target, move.gone ?? false])).toEqual([
      [FILTER, true],
      [LEVEL, false],
      [TONE, false],
    ])
    // A dial of the performance is no knob of the piece: it is there whatever it reads as.
    expect(markGone(moves, { read: () => null }).map((move) => move.gone ?? false)).toEqual([true, true, false])
  })

  it('stand between 0 and 1, whatever they are told', () => {
    expect(voiceEvent('vowel', 1.4)).toMatchObject({ value: 1 })
    expect(voiceEvent('vowel', -0.2)).toMatchObject({ value: 0 })
  })
})

describe('the range a knob is moved over', () => {
  it('is a part of its travel, and comes back out of the mapping as it went in', () => {
    const mapping = voiceMapping('vowel', FILTER, { from: 0.4, to: 0.8 })
    expect(mapping).toMatchObject({ mode: 'set', input: { min: 0, max: 1 }, output: { min: 0.4, max: 0.8 }, pickup: false })
    expect(voiceRange(mapping as Mapping)).toEqual({ from: 0.4, to: 0.8 })
    // The other way round, the knob turns against the voice.
    const turned = voiceMapping('loudness', FILTER, { from: 1, to: 0.25 })
    expect(turned.output).toEqual({ min: 1, max: 0.25 })
    expect(voiceRange(turned as Mapping)).toEqual({ from: 1, to: 0.25 })
    expect(voiceMapping('vowel', FILTER).output).toEqual({ min: 0, max: 1 })
  })

  it('is a share of the travel a workstation knob has, which may stop short of its target’s', () => {
    const { min, max } = voiceOutput(LEVEL, WHOLE_RANGE)
    const half = voiceOutput(LEVEL, { from: 0.5, to: 1 })
    expect(half.min).toBeCloseTo((min + max) / 2, 9)
    expect(half.max).toBeCloseTo(max, 9)
    expect(voiceRange({ target: LEVEL, output: half })).toEqual({ from: 0.5, to: 1 })
    expect(voiceShare(LEVEL, (min + max) / 2)).toBeCloseTo(0.5, 9)
    expect(voiceShare(FILTER, 0.3)).toBe(0.3)
  })

  it('starts where the knob stands, so the knob is set to the closed sound and the voice opens it from there', () => {
    expect(rangeFrom(0.432)).toEqual({ from: 0.43, to: 1 })
    expect(rangeFrom(0)).toEqual({ from: 0, to: 1 })
    // A knob at its top has nowhere to go: all of its travel.
    expect(rangeFrom(0.95)).toEqual(WHOLE_RANGE)
    expect(rangeFrom(null)).toEqual(WHOLE_RANGE)
    expect(rangeFrom(Number.NaN)).toEqual(WHOLE_RANGE)
  })
})

describe('the voice’s map on a surface', () => {
  it('gives a source a knob, lists it, sets its range and takes it off', () => {
    const map = surface()
    expect(giveVoiceKnob(map, 'vowel', FILTER, { from: 0.4, to: 0.8 })).toBe(true)
    expect(giveVoiceKnob(map, 'loudness', TONE)).toBe(true)
    expect(giveVoiceKnob(map, 'loudness', BUTTON)).toBe(false)
    expect(voiceMoves(map.table)).toEqual([
      { source: 'vowel', target: FILTER, key: 'device:filter-1:frequency', range: { from: 0.4, to: 0.8 } },
      // Nothing to read where it stands: all of its travel.
      { source: 'loudness', target: TONE, key: 'macro:perform.tone', range: WHOLE_RANGE },
    ])
    expect(setVoiceKnobRange(map, FILTER, { from: 0.1, to: 0.2 })).toBe(true)
    expect(setVoiceKnobRange(map, LEVEL, { from: 0.1, to: 0.2 })).toBe(false)
    expect(voiceMoves(map.table)[0]!.range).toEqual({ from: 0.1, to: 0.2 })
    // A knob has one source: given to the other, it leaves the first.
    giveVoiceKnob(map, 'loudness', FILTER)
    expect(voiceMoves(map.table).map((move) => [move.source, move.key])).toEqual([
      ['loudness', 'macro:perform.tone'],
      ['loudness', 'device:filter-1:frequency'],
    ])
    giveVoiceKnob(map, 'vowel', LEVEL, WHOLE_RANGE)
    clearVoiceKnobs(map, 'loudness')
    expect(voiceMoves(map.table).map((move) => move.source)).toEqual(['vowel'])
    clearVoiceKnobs(map)
    expect(map.table).toEqual([])
  })

  it('is kept in the browser under its own key, and read again as it was', () => {
    const storage = memoryStorage()
    giveVoiceKnob(surface(storage), 'vowel', FILTER, { from: 0.4, to: 0.8 })
    expect(storage.getItem(VOICE_MAP_STORAGE_KEY)).toContain('/voice/vowel')
    expect(voiceMoves(surface(storage).table)).toEqual([
      { source: 'vowel', target: FILTER, key: 'device:filter-1:frequency', range: { from: 0.4, to: 0.8 } },
    ])
  })

  it('holds only what the voice can move, as a position that sets a knob', () => {
    const table = [
      { ...voiceMapping('vowel', FILTER, { from: 0.4, to: 0.8 }), mode: 'toggle', pickup: true },
      { ...voiceMapping('vowel', BUTTON), mode: 'trigger' },
      { ...voiceMapping('vowel', TONE), source: { kind: 'cc', channel: 0, controller: 1 } },
    ] as unknown as MappingTable
    const made = withVoiceSemantics(table)
    expect(made).toHaveLength(1)
    expect(made[0]).toMatchObject({ target: FILTER, mode: 'set', pickup: false, output: { min: 0.4, max: 0.8 } })
    // What is as it should be is handed back as it came.
    expect(withVoiceSemantics(made)).toBe(made)
  })
})

describe('VoiceSender', () => {
  it('says where a source stands when it has moved a step and a moment has passed, and no more often', () => {
    let now = 0
    const send = vi.fn()
    const sender = new VoiceSender(send, () => now)
    sender.push('vowel', 0.5)
    expect(send.mock.calls).toEqual([['vowel', 0.5]])
    // The same again, a hair's breadth, and a step too soon: nothing.
    sender.push('vowel', 0.5)
    sender.push('vowel', 0.5 + VOICE_STEP / 2)
    expect(sender.waits).toBe(false)
    sender.push('vowel', 0.6)
    expect(send).toHaveBeenCalledTimes(1)
    now += VOICE_EVERY_SEC
    sender.push('vowel', 0.6)
    expect(send.mock.calls.at(-1)).toEqual(['vowel', 0.6])
    // The other source has a clock of its own.
    sender.push('loudness', 0.2)
    expect(send.mock.calls.at(-1)).toEqual(['loudness', 0.2])
  })

  it('says an end at once, so a knob is never left a step short of where the voice went', () => {
    let now = 0
    const send = vi.fn()
    const sender = new VoiceSender(send, () => now)
    sender.push('loudness', 0.004)
    sender.push('loudness', 0)
    sender.push('loudness', 0)
    expect(send.mock.calls).toEqual([['loudness', 0.004], ['loudness', 0]])
    now += 1
    sender.push('loudness', 0.999)
    sender.push('loudness', 1.3)
    expect(send.mock.calls.slice(2)).toEqual([['loudness', 0.999], ['loudness', 1]])
  })

  it('keeps a position that came too soon, and says it once its time has come: the voice may stop right there', () => {
    let now = 0
    const send = vi.fn()
    const sender = new VoiceSender(send, () => now)
    sender.push('vowel', 0.2)
    // The mouth opens fast and the note ends: the last positions come within a moment, and no more follow.
    now += VOICE_EVERY_SEC / 3
    sender.push('vowel', 0.5)
    now += VOICE_EVERY_SEC / 3
    sender.push('vowel', 0.7)
    expect(send).toHaveBeenCalledTimes(1)
    expect(sender.waits).toBe(true)
    // Too soon still: it waits on.
    sender.flush()
    expect(send).toHaveBeenCalledTimes(1)
    now += VOICE_EVERY_SEC
    sender.flush()
    expect(send.mock.calls.at(-1)).toEqual(['vowel', 0.7])
    expect(sender.waits).toBe(false)
    sender.flush()
    expect(send).toHaveBeenCalledTimes(2)
    // Back to within a step of where the knob stands: nothing waits any more.
    now += VOICE_EVERY_SEC / 3
    sender.push('vowel', 0.9)
    sender.push('vowel', 0.7 + VOICE_STEP / 2)
    expect(sender.waits).toBe(false)
    // A reset forgets what waited as well.
    sender.push('vowel', 0.9)
    sender.reset()
    expect(sender.waits).toBe(false)
  })

  it('says a position again after a reset, whatever it last said', () => {
    const send = vi.fn()
    const sender = new VoiceSender(send, () => 0)
    sender.push('vowel', 0.5)
    sender.push('vowel', 0.5)
    sender.reset()
    sender.push('vowel', 0.5)
    expect(send).toHaveBeenCalledTimes(2)
  })
})
