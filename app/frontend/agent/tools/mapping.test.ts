import { describe, expect, it } from 'vitest'

import { MidiDecoder, triggerEvent, type ControlEvent } from '@kieranklaassen/live-mix'

import { KEY_MAP_STORAGE_KEY, MIDI_MAP_STORAGE_KEY } from '@/audio/live-controls'

import { runTool } from '../run'
import { createTestHost, memoryStorage, type TestHost } from '../testing'
import { keyCodeFrom } from './mapping'

type Row = Record<string, any>

const decoder = new MidiDecoder({ pair14Bit: false })
/** A pad hit, as it arrives from a MIDI port. */
const pad = (note: number, velocity = 100, channel = 1): ControlEvent =>
  decoder.decode(Uint8Array.from([0x90 | (channel - 1), note, velocity]))[0]
const cc = (controller: number, value: number, channel = 1): ControlEvent =>
  decoder.decode(Uint8Array.from([0xb0 | (channel - 1), controller, value]))[0]
/** A key of the computer keyboard going down. */
const key = (code: string): ControlEvent => triggerEvent({ kind: 'key', code }, true)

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

const MARKER_3 = 'action:marker.jump.3'

describe('get_map', () => {
  it('starts with nothing mapped and no mode on', async () => {
    expect(await call(createTestHost(), 'get_map')).toEqual({ mode: 'off', picked: null, keys: [], midi: [] })
  })

  it('lists what can be mapped: the markers before there is one, and the workstation’s controls', async () => {
    const { controls } = await call(createTestHost(), 'get_map', { controls: true })
    const ids = controls.map((control: Row) => control.control)
    expect(ids).toContain('action:marker.jump.1')
    expect(ids).toContain('action:marker.jump.9')
    expect(ids).toContain('action:marker.set')
    expect(ids).toContain('action:marker.next')
    expect(controls.find((control: Row) => control.control === MARKER_3)).toEqual({
      control: MARKER_3,
      name: 'Marker 3',
    })
    expect(new Set(ids).size).toBe(ids.length)
  })
})

describe('map_control', () => {
  it('gives a marker a key, and the key then does the jump', async () => {
    const host = createTestHost()
    const result = await call(host, 'map_control', { control: MARKER_3, key: '3' })
    expect(result.keys).toEqual([{ control: MARKER_3, name: 'Marker 3', key: 'Digit3', keyName: '3' }])
    expect(result.midi).toEqual([])
    host.keySurface.handle(key('Digit3'))
    expect(host.log).toContain('action marker.jump.3')
    // The key going up does nothing more.
    host.keySurface.handle(triggerEvent({ kind: 'key', code: 'Digit3' }, false))
    expect(host.log.filter((line) => line === 'action marker.jump.3')).toHaveLength(1)
  })

  it('gives a marker a pad, in the other map', async () => {
    const host = createTestHost()
    const result = await call(host, 'map_control', { control: MARKER_3, kind: 'note', number: 38, channel: 10 })
    expect(result.keys).toEqual([])
    expect(result.midi).toEqual([
      { control: MARKER_3, name: 'Marker 3', source: expect.stringContaining('38') },
    ])
    host.surface.handle(pad(38, 100, 10))
    expect(host.log).toContain('action marker.jump.3')
    // Another channel's pad is not this one.
    host.surface.handle(pad(38, 100, 2))
    expect(host.log.filter((line) => line === 'action marker.jump.3')).toHaveLength(1)
  })

  it('lets a control have a key and a controller at once', async () => {
    const host = createTestHost()
    await call(host, 'map_control', { control: MARKER_3, key: 'q' })
    const both = await call(host, 'map_control', { control: MARKER_3, kind: 'cc', number: 21 })
    expect(both.keys).toHaveLength(1)
    expect(both.midi).toHaveLength(1)
    host.surface.handle(cc(21, 127))
    host.keySurface.handle(key('KeyQ'))
    expect(host.log.filter((line) => line === 'action marker.jump.3')).toHaveLength(2)
  })

  it('moves a control’s key when it is given another, and lets one key do two things', async () => {
    const host = createTestHost()
    await call(host, 'map_control', { control: MARKER_3, key: '3' })
    const moved = await call(host, 'map_control', { control: MARKER_3, key: 'F5' })
    expect(moved.keys.map((entry: Row) => entry.key)).toEqual(['F5'])
    const shared = await call(host, 'map_control', { control: 'action:marker.set', key: 'F5' })
    expect(shared.keys.map((entry: Row) => entry.control).sort()).toEqual(['action:marker.jump.3', 'action:marker.set'])
    host.keySurface.handle(key('F5'))
    expect(host.log).toContain('action marker.jump.3')
    expect(host.log).toContain('action marker.set')
  })

  it('keeps the two maps where the next visit finds them', async () => {
    const storage = memoryStorage()
    const host = createTestHost({ storage })
    await call(host, 'map_control', { control: MARKER_3, key: '3' })
    await call(host, 'map_control', { control: 'action:marker.next', kind: 'note', number: 40 })
    expect(storage.getItem(KEY_MAP_STORAGE_KEY)).toContain('Digit3')
    expect(storage.getItem(MIDI_MAP_STORAGE_KEY)).toContain('marker.next')
    expect(storage.getItem(MIDI_MAP_STORAGE_KEY)).not.toContain('Digit3')
  })

  it('refuses what cannot be a mapping', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'map_control', { control: MARKER_3 })).toMatch(/one of the two/)
    expect(await refusal(host, 'map_control', { control: MARKER_3, key: '3', kind: 'cc', number: 1 })).toMatch(
      /one of the two/,
    )
    expect(await refusal(host, 'map_control', { control: MARKER_3, key: 'Escape' })).toMatch(/not a key that can be mapped/)
    expect(await refusal(host, 'map_control', { control: MARKER_3, key: 'Ctrl+K' })).toMatch(/not a key that can be mapped/)
    // A word that is no key's code would be a mapping no press can reach, and "constructor" one with a function for a name.
    for (const key of ['space', 'f5', 'constructor', 'toString']) {
      expect(await refusal(host, 'map_control', { control: MARKER_3, key })).toMatch(/not a key that can be mapped/)
    }
    expect((await call(host, 'get_map')).keys).toEqual([])
    expect(await refusal(host, 'map_control', { control: MARKER_3, kind: 'cc' })).toMatch(/needs a number/)
    expect(await refusal(host, 'map_control', { control: 'action:ui:nowhere', key: 'q' })).toMatch(
      /No control "action:ui:nowhere"/,
    )
  })

  it('reads a key as a person writes it', () => {
    expect(keyCodeFrom('1')).toBe('Digit1')
    expect(keyCodeFrom('q')).toBe('KeyQ')
    expect(keyCodeFrom('Q')).toBe('KeyQ')
    expect(keyCodeFrom('F5')).toBe('F5')
    expect(keyCodeFrom('Space')).toBe('Space')
  })
})

describe('Freeze, held', () => {
  const FREEZE = 'action:freeze.hold'

  it('is listed whatever the Record panel shows', async () => {
    const { controls } = await call(createTestHost(), 'get_map', { controls: true })
    expect(controls.find((entry: Row) => entry.control === FREEZE)).toEqual({ control: FREEZE, name: 'Freeze hold' })
  })

  it('is held by a sustain pedal for as long as the pedal is down', async () => {
    const host = createTestHost()
    const mapped = await call(host, 'map_control', { control: FREEZE, kind: 'cc', number: 64 })
    expect(mapped.midi).toEqual([{ control: FREEZE, name: 'Freeze hold', source: expect.stringContaining('64') }])
    host.surface.handle(cc(64, 127))
    expect(await call(host, 'freeze_moment')).toMatchObject({ held: true })
    // A pedal that sends its travel is one hold, and half way up it is still down.
    host.surface.handle(cc(64, 90))
    expect(await call(host, 'freeze_moment')).toMatchObject({ held: true })
    host.surface.handle(cc(64, 0))
    expect(await call(host, 'freeze_moment')).toMatchObject({ held: false })
    // The foot does not bring the panel up: the hands are playing.
    expect(host.page.record.mode).not.toBe('freeze')
  })

  it('is held by a pad and by a key while each is down', async () => {
    const host = createTestHost()
    await call(host, 'map_control', { control: FREEZE, kind: 'note', number: 40 })
    await call(host, 'map_control', { control: FREEZE, key: 'f' })
    host.surface.handle(pad(40))
    expect(await call(host, 'freeze_moment')).toMatchObject({ held: true })
    host.surface.handle(decoder.decode(Uint8Array.from([0x80, 40, 0]))[0])
    expect(await call(host, 'freeze_moment')).toMatchObject({ held: false })
    host.keySurface.handle(key('KeyF'))
    expect(await call(host, 'freeze_moment')).toMatchObject({ held: true })
    host.keySurface.handle(triggerEvent({ kind: 'key', code: 'KeyF' }, false))
    expect(await call(host, 'freeze_moment')).toMatchObject({ held: false })
  })

  it('with the latch, holds from one press of the pedal to the next', async () => {
    const host = createTestHost()
    await call(host, 'freeze_moment', { latch: true })
    await call(host, 'map_control', { control: FREEZE, kind: 'cc', number: 64 })
    host.surface.handle(cc(64, 127))
    host.surface.handle(cc(64, 0))
    expect(await call(host, 'freeze_moment')).toMatchObject({ held: true, latch: true })
    host.surface.handle(cc(64, 127))
    host.surface.handle(cc(64, 0))
    expect(await call(host, 'freeze_moment')).toMatchObject({ held: false })
  })

  it('is let go when the pedal is taken off it while it is down', async () => {
    const host = createTestHost()
    await call(host, 'map_control', { control: FREEZE, kind: 'cc', number: 64 })
    host.surface.handle(cc(64, 127))
    await call(host, 'unmap_control', { map: 'midi', control: FREEZE })
    expect(await call(host, 'freeze_moment')).toMatchObject({ held: false })
  })
})

describe('the controls of the performance', () => {
  it('are listed whatever the bottom bar shows: scenes and cues by place, Reset, and the three dials', async () => {
    const { controls } = await call(createTestHost(), 'get_map', { controls: true })
    const named = (control: string) => controls.find((entry: Row) => entry.control === control)
    expect(named('action:perform.scene.1')).toEqual({ control: 'action:perform.scene.1', name: 'Scene 1' })
    expect(named('action:perform.scene.8')).toEqual({ control: 'action:perform.scene.8', name: 'Scene 8' })
    expect(named('action:perform.cue.1')).toEqual({ control: 'action:perform.cue.1', name: 'Cue 1' })
    expect(named('action:perform.cue.8')).toEqual({ control: 'action:perform.cue.8', name: 'Cue 8' })
    expect(named('action:perform.reset')).toEqual({ control: 'action:perform.reset', name: 'Reset the performance' })
    expect(named('macro:perform.energy')).toEqual({ control: 'macro:perform.energy', name: 'Energy dial' })
    expect(named('macro:perform.space')).toEqual({ control: 'macro:perform.space', name: 'Space dial' })
    expect(named('macro:perform.tone')).toEqual({ control: 'macro:perform.tone', name: 'Tone dial' })
    // The list names the first eight places; a place up to sixteen is still mapped by its id.
    expect(named('action:perform.scene.9')).toBeUndefined()
    const ids = controls.map((entry: Row) => entry.control)
    expect(new Set(ids).size).toBe(ids.length)
  })

  it('gives a scene, a cue and Reset a key or a pad, and the press is that action', async () => {
    const host = createTestHost()
    await call(host, 'capture_scene', { name: 'Verse' })
    await call(host, 'capture_scene', { name: 'Chorus' })
    await call(host, 'go_to_scene', { scene: 'Verse' })
    host.setTransport('stopped')

    const scene = await call(host, 'map_control', { control: 'action:perform.scene.2', key: 'w' })
    expect(scene.keys).toEqual([{ control: 'action:perform.scene.2', name: 'Scene 2', key: 'KeyW', keyName: 'W' }])
    // The key goes to whichever scene is second, and a piece that stands still starts.
    host.keySurface.handle(key('KeyW'))
    expect(host.log).toContain('action perform.scene.2')
    expect(host.perform.snapshot.scene).toBe('chorus')
    expect(host.page.transport).toBe('playing')
    await call(host, 'edit_scene', { scene: 'Verse', moveTo: 2 })
    host.keySurface.handle(key('KeyW'))
    expect(host.perform.snapshot.scene).toBe('verse')

    // A place with nothing in it does nothing.
    const more = await call(host, 'map_control', { control: 'action:perform.cue.16', kind: 'note', number: 44 })
    expect(more.midi).toEqual([
      { control: 'action:perform.cue.16', name: 'Cue 16', source: expect.stringContaining('44') },
    ])
    host.surface.handle(pad(44))
    expect(host.log).toContain('action perform.cue.16')

    const reset = await call(host, 'map_control', { control: 'action:perform.reset', key: 'F9' })
    expect(reset.keys.map((entry: Row) => entry.name)).toEqual(['Scene 2', 'Reset the performance'])
    expect(host.perform.snapshot.performing).toBe(true)
    host.keySurface.handle(key('F9'))
    expect(host.log).toContain('action perform.reset')
    expect(host.perform.snapshot).toMatchObject({ performing: false, scene: null })

    // A place past the last one, and anything else under the name, is no control.
    expect(await refusal(host, 'map_control', { control: 'action:perform.scene.17', key: 'e' })).toMatch(
      /No control "action:perform.scene.17"/,
    )
    expect(await refusal(host, 'map_control', { control: 'action:perform.scene.0', key: 'e' })).toMatch(/No control/)
    expect(await refusal(host, 'map_control', { control: 'macro:perform.warmth', kind: 'cc', number: 3 })).toMatch(
      /scenes, cues, Reset and dials of the performance/,
    )

    const off = await call(host, 'unmap_control', { map: 'key', control: 'action:perform.scene.2' })
    expect(off.keys.map((entry: Row) => entry.control)).toEqual(['action:perform.reset'])
  })

  it('gives a dial a knob of a controller, and the knob turns the dial', async () => {
    const host = createTestHost()
    const result = await call(host, 'map_control', { control: 'macro:perform.energy', kind: 'cc', number: 21 })
    expect(result.midi).toEqual([
      { control: 'macro:perform.energy', name: 'Energy dial', source: expect.stringContaining('21') },
    ])
    host.surface.handle(cc(21, 0))
    expect(host.perform.snapshot.dials.energy).toBe(0)
    expect((await call(host, 'get_perform')).dials[0]).toMatchObject({ dial: 'energy', value: 0 })
    host.surface.handle(cc(21, 127))
    expect(host.perform.snapshot.dials.energy).toBe(1)
    // The dial is the performance's: the knob wrote nothing into the piece.
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('picks one in a map mode for the person to give their own key', async () => {
    const host = createTestHost()
    const picking = await call(host, 'set_map_mode', { mode: 'key', pick: 'action:perform.scene.3' })
    expect(picking.picked).toEqual({ control: 'action:perform.scene.3', name: 'Scene 3' })
    // A place the list does not name is picked by its id, and has its name all the same.
    const later = await call(host, 'set_map_mode', { mode: 'key', pick: 'action:perform.cue.12' })
    expect(later.picked).toEqual({ control: 'action:perform.cue.12', name: 'Cue 12' })
  })
})

describe('unmap_control', () => {
  it('takes the key off one control and leaves its controller', async () => {
    const host = createTestHost()
    await call(host, 'map_control', { control: MARKER_3, key: '3' })
    await call(host, 'map_control', { control: MARKER_3, kind: 'note', number: 38 })
    const result = await call(host, 'unmap_control', { map: 'key', control: MARKER_3 })
    expect(result.keys).toEqual([])
    expect(result.midi).toHaveLength(1)
    host.keySurface.handle(key('Digit3'))
    expect(host.log).not.toContain('action marker.jump.3')
  })

  it('clears a whole map with no control named', async () => {
    const host = createTestHost()
    await call(host, 'map_control', { control: MARKER_3, key: '3' })
    await call(host, 'map_control', { control: 'action:marker.set', key: 's' })
    await call(host, 'map_control', { control: MARKER_3, kind: 'note', number: 38 })
    const result = await call(host, 'unmap_control', { map: 'key' })
    expect(result.keys).toEqual([])
    expect(result.midi).toHaveLength(1)
  })

  it('says when there is nothing to take off', async () => {
    expect(await refusal(createTestHost(), 'unmap_control', { map: 'midi', control: MARKER_3 })).toMatch(
      /no controller to take off/,
    )
  })
})

describe('set_map_mode', () => {
  it('turns a mode on and off', async () => {
    const host = createTestHost()
    expect((await call(host, 'set_map_mode', { mode: 'key' })).mode).toBe('key')
    expect((await call(host, 'set_map_mode', { mode: 'midi' })).mode).toBe('midi')
    expect((await call(host, 'set_map_mode', { mode: 'off' })).mode).toBe('off')
  })

  it('picks a control for the person, whose next pad is then that control’s', async () => {
    const host = createTestHost()
    const waiting = await call(host, 'set_map_mode', { mode: 'midi', pick: MARKER_3 })
    expect(waiting).toMatchObject({
      mode: 'midi',
      picked: { control: MARKER_3, name: 'Marker 3' },
      waitingForController: true,
    })
    host.surface.handle(pad(36))
    const learned = await call(host, 'get_map')
    expect(learned.midi).toHaveLength(1)
    expect(learned.midi[0].control).toBe(MARKER_3)
    // The pad that was learned from is not also played as the mapping.
    expect(host.log).not.toContain('action marker.jump.3')
    host.surface.handle(pad(36))
    expect(host.log).toContain('action marker.jump.3')
  })

  it('stops waiting for the controller when the mode goes off', async () => {
    const host = createTestHost()
    await call(host, 'set_map_mode', { mode: 'midi', pick: MARKER_3 })
    await call(host, 'set_map_mode', { mode: 'off' })
    host.surface.handle(pad(36))
    expect((await call(host, 'get_map')).midi).toEqual([])
  })

  it('needs a mode to pick in, and a control that is there', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_map_mode', { mode: 'off', pick: MARKER_3 })).toMatch(/needs a mode/)
    expect(await refusal(host, 'set_map_mode', { mode: 'key', pick: 'action:ui:nowhere' })).toMatch(/No control/)
  })
})
