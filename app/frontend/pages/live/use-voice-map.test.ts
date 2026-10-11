// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { controlTargetKey, type ControlTarget } from '@kieranklaassen/live-mix'

import { memoryStorage } from '@/agent/testing'
import { createLiveControlSurface } from '@/audio/live-controls'
import { VOICE_MAP_STORAGE_KEY, VOICE_EVERY_SEC, voiceControlSource, withVoiceSemantics } from '@/audio/voice-map'

import { fallbackTargetLabel } from './map-targets'
import { movesLine, useVoiceMap } from './use-voice-map'

afterEach(cleanup)

const FILTER: ControlTarget = { kind: 'device', device: 'filter-1', param: 'frequency' }
const TONE: ControlTarget = { kind: 'macro', macro: 'perform.tone' }
const BUTTON: ControlTarget = { kind: 'action', id: 'ui:transport-loop' }

function mapped() {
  const surface = createLiveControlSurface(() => null, {
    storage: memoryStorage(),
    key: VOICE_MAP_STORAGE_KEY,
    semantics: withVoiceSemantics,
  })
  const handled = vi.spyOn(surface, 'handle')
  const labels = new Map<string, string>()
  const remember = vi.fn((target: { target: ControlTarget; label: string }) => void labels.set(controlTargetKey(target.target), target.label))
  const clock = { sec: 0 }
  const hook = renderHook(() =>
    useVoiceMap({
      surface,
      labelFor: (target) => labels.get(controlTargetKey(target)) ?? fallbackTargetLabel(target),
      remember,
      nowSec: () => clock.sec,
    }),
  )
  return { surface, handled, hook, remember, clock }
}

describe('useVoiceMap', () => {
  it('gives the knob that is clicked to the source that is being given one, and stops picking', () => {
    const { hook, remember } = mapped()
    expect(hook.result.current).toMatchObject({ moves: [], picking: null })
    // A click with nothing being picked gives nothing.
    act(() => hook.result.current.choose({ target: FILTER, label: 'Filter Frequency' }))
    expect(hook.result.current.moves).toEqual([])
    act(() => hook.result.current.pick('vowel'))
    expect(hook.result.current.picking).toBe('vowel')
    act(() => hook.result.current.choose({ target: FILTER, label: 'Filter Frequency' }))
    expect(hook.result.current.picking).toBeNull()
    expect(hook.result.current.moves).toEqual([
      { source: 'vowel', target: FILTER, key: 'device:filter-1:frequency', range: { from: 0, to: 1 }, label: 'Filter Frequency' },
    ])
    expect(remember).toHaveBeenCalledWith({ target: FILTER, label: 'Filter Frequency' })
    expect(hook.result.current.table[0]!.source).toEqual(voiceControlSource('vowel'))
  })

  it('takes no button, and leaves the picking with Esc before anything else hears of it', () => {
    const { hook } = mapped()
    act(() => hook.result.current.pick('loudness'))
    act(() => hook.result.current.choose({ target: BUTTON, label: 'Loop' }))
    expect(hook.result.current.moves).toEqual([])
    expect(hook.result.current.takes(BUTTON)).toBe(false)
    expect(hook.result.current.takes(TONE)).toBe(true)

    act(() => hook.result.current.pick('loudness'))
    const elsewhere = vi.fn()
    window.addEventListener('keydown', elsewhere)
    const esc = new KeyboardEvent('keydown', { key: 'Escape', bubbles: true, cancelable: true })
    act(() => void document.body.dispatchEvent(esc))
    expect(hook.result.current.picking).toBeNull()
    expect(esc.defaultPrevented).toBe(true)
    expect(elsewhere).not.toHaveBeenCalled()
    // With nothing being picked Esc is whoever's it was.
    act(() => void document.body.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true })))
    expect(elsewhere).toHaveBeenCalledTimes(1)
    window.removeEventListener('keydown', elsewhere)
  })

  it('sets a knob’s range, takes a knob off, and clears a source or both', () => {
    const { hook } = mapped()
    act(() => hook.result.current.map('vowel', { target: FILTER, label: 'Filter Frequency' }, { from: 0.4, to: 0.8 }))
    act(() => hook.result.current.map('loudness', { target: TONE, label: 'Tone' }))
    expect(hook.result.current.moves.map((move) => [move.source, move.label, move.range])).toEqual([
      ['vowel', 'Filter Frequency', { from: 0.4, to: 0.8 }],
      ['loudness', 'Tone', { from: 0, to: 1 }],
    ])
    act(() => hook.result.current.setRange(FILTER, { from: 1, to: 0 }))
    expect(hook.result.current.moves[0]!.range).toEqual({ from: 1, to: 0 })
    act(() => hook.result.current.clear('loudness'))
    expect(hook.result.current.moves.map((move) => move.source)).toEqual(['vowel'])
    act(() => hook.result.current.unmap(FILTER))
    expect(hook.result.current.moves).toEqual([])
    act(() => hook.result.current.map('vowel', { target: FILTER, label: 'Filter Frequency' }))
    act(() => hook.result.current.map('loudness', { target: TONE, label: 'Tone' }))
    act(() => hook.result.current.clear())
    expect(hook.result.current.moves).toEqual([])
  })

  it('hands on where a source stands, no more often than a knob needs, and again once a knob is given', () => {
    const { hook, handled, clock } = mapped()
    act(() => hook.result.current.send('vowel', 0.5))
    act(() => hook.result.current.send('vowel', 0.5))
    expect(handled).toHaveBeenCalledTimes(1)
    expect(handled.mock.calls[0]![0]).toMatchObject({ source: voiceControlSource('vowel'), value: 0.5 })
    // A knob that is given now hears where the voice stands at its next move, though it has not moved.
    act(() => hook.result.current.map('vowel', { target: FILTER, label: 'Filter Frequency' }))
    act(() => hook.result.current.send('vowel', 0.5))
    expect(handled).toHaveBeenCalledTimes(2)
    clock.sec += VOICE_EVERY_SEC
    act(() => hook.result.current.send('vowel', 0.7))
    expect(handled).toHaveBeenCalledTimes(3)
  })

  it('names what a source moves in a line', () => {
    const move = (source: 'vowel' | 'loudness', label: string) => ({ source, target: FILTER, key: label, range: { from: 0, to: 1 }, label })
    expect(movesLine([], 'vowel')).toBeNull()
    expect(movesLine([move('vowel', 'Filter Frequency'), move('loudness', 'Tone')], 'vowel')).toBe('Filter Frequency')
    expect(movesLine([move('vowel', 'Filter Frequency'), move('vowel', 'Tone'), move('vowel', 'Decay')], 'vowel')).toBe('Filter Frequency and 2 more')
  })
})
