// @vitest-environment jsdom
//
// In MIDI Map the picked control waits again whoever takes its controller off: not only the list's ×
// and Clear all, which go through the mapping model, but a tool that goes to the surface itself
// (unmap_midi_control) and another tab of the app, whose table this one takes up.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { MidiDecoder, type ControlEvent, type ControlTarget } from '@kieranklaassen/live-mix'

import { memoryStorage } from '@/agent/testing'
import { KEY_MAP_STORAGE_KEY, createLiveControlSurface } from '@/audio/live-controls'
import { mapHint } from '@/pages/live/map-panel'
import { mappingFor, useMapping } from '@/pages/live/use-mapping'

afterEach(cleanup)

const decoder = new MidiDecoder({ pair14Bit: false })
const pad = (note: number, velocity = 100): ControlEvent =>
  decoder.decode(Uint8Array.from([0x90, note, velocity]))[0]
const action = (id: string): ControlTarget => ({ kind: 'action', id })
const LOOP = { target: action('ui:transport-loop'), label: 'Loop' }

function setup() {
  const storage = memoryStorage()
  const keys = createLiveControlSurface(() => null, { storage, key: KEY_MAP_STORAGE_KEY })
  const midi = createLiveControlSurface(() => null, { storage })
  const hook = renderHook(() => useMapping({ keys, midi, storage, blocked: false }))
  return { midi, model: () => hook.result.current }
}

describe('MIDI Map: the picked control after its controller is taken off past the list', () => {
  it.each([
    ['a tool that takes it off the surface (unmap_midi_control with its id)', (midi: ReturnType<typeof setup>['midi']) => midi.unmap(LOOP.target)],
    ['a tool that clears the surface (unmap_midi_control with no id)', (midi: ReturnType<typeof setup>['midi']) => midi.clear()],
    ['another tab of the app, whose table is taken up', (midi: ReturnType<typeof setup>['midi']) => midi.replace([])],
  ])('waits again after %s', (_name, takeOff) => {
    const { model, midi } = setup()
    act(() => model().toggle('midi'))
    act(() => model().select(LOOP))
    act(() => void midi.handle(pad(40)))
    expect(model().waiting).toBe(false)
    act(() => takeOff(midi))
    expect(midi.table).toEqual([])
    // The row of the picked control shows the mark of one that waits, and the line over the list says so:
    const picked = model().selected!
    expect(mappingFor(model().midiTable, picked.key)).toBeUndefined()
    expect(mapHint('midi', picked.label, model().waiting)).toBe(
      'Loop: move a knob or fader, or hit a pad. Delete takes its controller away.',
    )
    // And the next pad is given to it.
    act(() => void midi.handle(pad(41)))
    expect(midi.table).toMatchObject([{ source: { kind: 'note', note: 41 }, target: LOOP.target }])
  })
})
