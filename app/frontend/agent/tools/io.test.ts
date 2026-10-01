import { describe, expect, it } from 'vitest'

import { MIDI_OMNI, MidiDecoder, type ControlEvent } from '@kieranklaassen/live-mix'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { liveControl, type LiveControlId } from '@/audio/live-controls'
import type { LiveEngine } from '@/audio/live-engine'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { AUDIO_OFF } from './shared'

type Row = Record<string, any>

// These tools only ask that audio has started: what they do goes through the host.
const engine = {} as unknown as LiveEngine

const SOUND = FACTORY_SAMPLES[0].id

const decoder = new MidiDecoder({ pair14Bit: false })
/** A controller knob turned, as it arrives from a MIDI port. */
const cc = (controller: number, value: number, channel = 1): ControlEvent =>
  decoder.decode(Uint8Array.from([0xb0 | (channel - 1), controller, value]))[0]

/** A pad hit, as it arrives from a MIDI port. */
const pad = (note: number, velocity = 100, channel = 1): ControlEvent =>
  decoder.decode(Uint8Array.from([0x90 | (channel - 1), note, velocity]))[0]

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

/** What the surface has a control bound to. */
function boundTo(host: TestHost, controlId: LiveControlId) {
  return host.surface.mappingFor(liveControl(controlId).target)?.source
}

function mapped(result: Row): string[] {
  return result.mappings.map((mapping: Row) => mapping.controlId)
}

/** A page whose live input comes on when asked, as it does once the person has allowed the microphone. */
function hostWithMicrophone(): TestHost {
  const host = createTestHost({ engine })
  host.enableLiveInput = async () => {
    host.log.push('input on')
    host.page.input = { enabled: true, busy: false, error: null, deviceLabel: 'Built-in Microphone' }
  }
  host.disableLiveInput = () => {
    host.log.push('input off')
    host.page.input = { enabled: false, busy: false, error: null, deviceLabel: null }
  }
  return host
}

describe('get_midi_map', () => {
  it('is empty until something is mapped, and no control is learning', async () => {
    expect(await call(createTestHost(), 'get_midi_map')).toEqual({ mappings: [], learning: null })
  })

  it('lists each mapping with its control, the name the panel shows and its source', async () => {
    const host = createTestHost()
    await call(host, 'map_midi_control', { controlId: 'reverb.mix', kind: 'cc', number: 74, channel: 1 })
    await call(host, 'map_midi_control', { controlId: 'input.monitor', kind: 'note', number: 36, channel: 10 })
    const map = await call(host, 'get_midi_map')
    expect(map.learning).toBeNull()
    expect(map.mappings).toHaveLength(2)
    expect(map.mappings[0]).toMatchObject({ controlId: 'reverb.mix', name: 'Reverb Mix' })
    expect(map.mappings[0].source).toMatch(/74/)
    expect(map.mappings[1]).toMatchObject({ controlId: 'input.monitor', name: 'Live input Monitor' })
    expect(map.mappings[1].source).toMatch(/36/)
  })

  it('changes nothing', async () => {
    const host = createTestHost()
    await call(host, 'map_midi_control', { controlId: 'reverb.mix', kind: 'cc', number: 74 })
    const table = host.surface.table
    await call(host, 'get_midi_map')
    expect(host.surface.table).toEqual(table)
  })
})

describe('map_midi_control', () => {
  it('binds a controller to a control outright, on any channel unless one is given', async () => {
    const host = createTestHost()
    const map = await call(host, 'map_midi_control', { controlId: 'reverb.mix', kind: 'cc', number: 7 })
    expect(mapped(map)).toEqual(['reverb.mix'])
    expect(boundTo(host, 'reverb.mix')).toEqual({ kind: 'cc', channel: MIDI_OMNI, controller: 7 })
  })

  it('binds on one channel when given it', async () => {
    const host = createTestHost()
    await call(host, 'map_midi_control', { controlId: 'master.gain', kind: 'cc', number: 7, channel: 3 })
    expect(boundTo(host, 'master.gain')).toEqual({ kind: 'cc', channel: 3, controller: 7 })
  })

  it('binds a pad by its note number', async () => {
    const host = createTestHost()
    await call(host, 'map_midi_control', { controlId: 'input.monitor', kind: 'note', number: 36, channel: 10 })
    expect(boundTo(host, 'input.monitor')).toEqual({ kind: 'note', channel: 10, note: 36 })
  })

  it('binds pitch bend and aftertouch, which have no number', async () => {
    const host = createTestHost()
    await call(host, 'map_midi_control', { controlId: 'synth.pan', kind: 'pitchbend' })
    const map = await call(host, 'map_midi_control', { controlId: 'synth.level', kind: 'aftertouch', channel: 2 })
    expect(mapped(map)).toEqual(['synth.pan', 'synth.level'])
    expect(boundTo(host, 'synth.pan')).toMatchObject({ kind: 'pitchbend', channel: MIDI_OMNI })
    expect(boundTo(host, 'synth.level')).toMatchObject({ kind: 'aftertouch', channel: 2 })
  })

  it('moves a control to another controller when it is mapped again', async () => {
    const host = createTestHost()
    await call(host, 'map_midi_control', { controlId: 'reverb.mix', kind: 'cc', number: 7 })
    const map = await call(host, 'map_midi_control', { controlId: 'reverb.mix', kind: 'cc', number: 21 })
    expect(mapped(map)).toEqual(['reverb.mix'])
    expect(boundTo(host, 'reverb.mix')).toMatchObject({ controller: 21 })
  })

  it('works before audio has started: the map is there before the engine is', async () => {
    const host = createTestHost()
    expect(host.engine()).toBeNull()
    expect(mapped(await call(host, 'map_midi_control', { controlId: 'clips.level', kind: 'cc', number: 1 }))).toEqual([
      'clips.level',
    ])
  })

  it('wants a message to bind, or learn', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'map_midi_control', { controlId: 'reverb.mix' })).toBe(
      'Give the message to bind (kind, and number for cc or note), or learn: true.',
    )
    expect(await refusal(host, 'map_midi_control', { controlId: 'reverb.mix', number: 7 })).toContain(
      'Give the message to bind',
    )
    expect(host.surface.table).toEqual([])
  })

  it('wants a number for a cc or a note', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'map_midi_control', { controlId: 'reverb.mix', kind: 'cc' })).toBe(
      'A cc mapping needs a number from 0 to 127.',
    )
    expect(await refusal(host, 'map_midi_control', { controlId: 'reverb.mix', kind: 'note' })).toBe(
      'A note mapping needs a number from 0 to 127.',
    )
    expect(host.surface.table).toEqual([])
  })

  it('refuses a control, a kind, a number or a channel there is none of', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'map_midi_control', { kind: 'cc', number: 7 })).toContain('controlId is required')
    for (const args of [
      { controlId: 'reverb.size', kind: 'cc', number: 7 },
      { controlId: 'reverb.mix', kind: 'sysex', number: 7 },
      { controlId: 'reverb.mix', kind: 'cc', number: 128 },
      { controlId: 'reverb.mix', kind: 'cc', number: -1 },
      { controlId: 'reverb.mix', kind: 'cc', number: 7, channel: 17 },
      { controlId: 'reverb.mix', learn: 'yes' },
    ]) {
      expect(await refusal(host, 'map_midi_control', args)).toContain('do not fit map_midi_control')
    }
    expect(host.surface.table).toEqual([])
  })

  it('arms a control to learn, and the next thing moved on the controller binds it', async () => {
    const host = createTestHost()
    const armed = await call(host, 'map_midi_control', { controlId: 'reverb.decay', learn: true })
    expect(armed).toEqual({ mappings: [], learning: 'reverb.decay' })
    expect(host.surface.learning).toEqual(liveControl('reverb.decay').target)

    host.surface.handle(cc(74, 100, 2))
    const map = await call(host, 'get_midi_map')
    expect(map.learning).toBeNull()
    expect(mapped(map)).toEqual(['reverb.decay'])
    expect(boundTo(host, 'reverb.decay')).toMatchObject({ kind: 'cc', controller: 74 })
  })

  it('learns as the panel\'s Learn does: a pad toggles a switch, a knob learned over it sets it', async () => {
    const host = createTestHost()
    const monitor = liveControl('input.monitor').target
    await call(host, 'map_midi_control', { controlId: 'input.monitor', learn: true })
    host.surface.handle(pad(36))
    expect(host.surface.mappingFor(monitor)).toMatchObject({ source: { kind: 'note', note: 36 }, mode: 'toggle' })

    await call(host, 'map_midi_control', { controlId: 'input.monitor', learn: true })
    host.surface.handle(cc(20, 127))
    expect(host.surface.mappingFor(monitor)).toMatchObject({ source: { kind: 'cc', controller: 20 }, mode: 'set' })

    // A pad on a knob sets it from how hard it was hit.
    await call(host, 'map_midi_control', { controlId: 'reverb.decay', learn: true })
    host.surface.handle(pad(40))
    expect(host.surface.mappingFor(liveControl('reverb.decay').target)).toMatchObject({ mode: 'set' })
  })

  it('stops waiting with learn false, and then a moved knob binds nothing', async () => {
    const host = createTestHost()
    await call(host, 'map_midi_control', { controlId: 'reverb.decay', learn: true })
    expect(await call(host, 'map_midi_control', { controlId: 'reverb.decay', learn: false })).toEqual({
      mappings: [],
      learning: null,
    })
    host.surface.handle(cc(74, 100))
    expect(host.surface.table).toEqual([])
  })

  it('arms one control at a time', async () => {
    const host = createTestHost()
    await call(host, 'map_midi_control', { controlId: 'reverb.decay', learn: true })
    expect((await call(host, 'map_midi_control', { controlId: 'master.gain', learn: true })).learning).toBe('master.gain')
    host.surface.handle(cc(7, 64))
    expect(mapped(await call(host, 'get_midi_map'))).toEqual(['master.gain'])
  })

  it('keeps the mappings there are while a control learns', async () => {
    const host = createTestHost()
    await call(host, 'map_midi_control', { controlId: 'reverb.mix', kind: 'cc', number: 7 })
    const armed = await call(host, 'map_midi_control', { controlId: 'reverb.decay', learn: true })
    expect(mapped(armed)).toEqual(['reverb.mix'])
    expect(armed.learning).toBe('reverb.decay')
  })
})

describe('unmap_midi_control', () => {
  async function three() {
    const host = createTestHost()
    await call(host, 'map_midi_control', { controlId: 'reverb.mix', kind: 'cc', number: 1 })
    await call(host, 'map_midi_control', { controlId: 'master.gain', kind: 'cc', number: 2 })
    await call(host, 'map_midi_control', { controlId: 'synth.level', kind: 'cc', number: 3 })
    return host
  }

  it('takes the controller off one control and leaves the others', async () => {
    const host = await three()
    const map = await call(host, 'unmap_midi_control', { controlId: 'master.gain' })
    expect(mapped(map)).toEqual(['reverb.mix', 'synth.level'])
    expect(boundTo(host, 'master.gain')).toBeUndefined()
    expect(boundTo(host, 'reverb.mix')).toMatchObject({ controller: 1 })
  })

  it('clears the whole map with no control named', async () => {
    const host = await three()
    expect(await call(host, 'unmap_midi_control')).toEqual({ mappings: [], learning: null })
    expect(host.surface.table).toEqual([])
  })

  it('does nothing for a control that is not mapped', async () => {
    const host = await three()
    expect(mapped(await call(host, 'unmap_midi_control', { controlId: 'clips.pan' }))).toEqual([
      'reverb.mix',
      'master.gain',
      'synth.level',
    ])
  })

  it('refuses a control there is none of, and clears nothing', async () => {
    const host = await three()
    expect(await refusal(host, 'unmap_midi_control', { controlId: 'reverb.size' })).toContain('controlId')
    expect(host.surface.table).toHaveLength(3)
  })
})

describe('get_live_input', () => {
  it('describes an input that is off', async () => {
    expect(await call(createTestHost(), 'get_live_input')).toEqual({
      enabled: false,
      device: null,
      monitor: true,
      level: 1,
      pan: 0,
      error: null,
      latency: null,
    })
  })

  it('follows the panel: the device, monitoring, level and pan', async () => {
    const host = createTestHost()
    host.page.input = { enabled: true, busy: false, error: null, deviceLabel: 'Scarlett 2i2' }
    host.page.controls = { ...host.page.controls, 'input.monitor': 0, 'input.level': 0.6254, 'input.pan': -0.5 }
    expect(await call(host, 'get_live_input')).toMatchObject({
      enabled: true,
      device: 'Scarlett 2i2',
      monitor: false,
      level: 0.625,
      pan: -0.5,
    })
  })

  it('gives the latency figures in milliseconds, the measured round trip once there is one', async () => {
    const host = createTestHost()
    const context = { sampleRate: 48_000, baseLatencySec: 0.00267, outputLatencySec: 0.0123 }
    host.page.latency = context
    expect((await call(host, 'get_live_input')).latency).toEqual({
      baseMs: 2.7,
      outputMs: 12.3,
      measuredRoundTripMs: null,
    })
    host.page.measurement = { roundTripSec: 0.0234, passes: [], context }
    expect((await call(host, 'get_live_input')).latency.measuredRoundTripMs).toBe(23.4)
  })

  it('carries the error the panel shows', async () => {
    const host = createTestHost()
    host.page.input = { enabled: false, busy: false, error: 'Permission denied', deviceLabel: null }
    expect((await call(host, 'get_live_input')).error).toBe('Permission denied')
  })
})

describe('set_live_input', () => {
  it('is refused until audio has started, and asks the page for nothing', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_live_input', { enabled: true })).toBe(AUDIO_OFF)
    expect(await refusal(host, 'set_live_input', { enabled: false })).toBe(AUDIO_OFF)
    expect(host.log).toEqual([])
  })

  it('turns the input on through the page and answers with it as it then is', async () => {
    const host = hostWithMicrophone()
    expect(await call(host, 'set_live_input', { enabled: true })).toEqual({
      enabled: true,
      device: 'Built-in Microphone',
      monitor: true,
      level: 1,
      pan: 0,
      error: null,
      latency: null,
    })
    expect(host.log).toEqual(['input on'])
  })

  it('turns the input off', async () => {
    const host = hostWithMicrophone()
    await call(host, 'set_live_input', { enabled: true })
    expect(await call(host, 'set_live_input', { enabled: false })).toMatchObject({ enabled: false, device: null })
    expect(host.log).toEqual(['input on', 'input off'])
  })

  it('fails when the input did not come on, with the reason the page has', async () => {
    const host = createTestHost({ engine })
    host.enableLiveInput = async () => {
      host.log.push('input on')
      host.page.input = { enabled: false, busy: false, error: 'Permission denied', deviceLabel: null }
    }
    const error = await refusal(host, 'set_live_input', { enabled: true })
    expect(host.log).toEqual(['input on'])
    expect(error).toContain('The live input did not start: Permission denied')
    expect(error).toContain('allow the microphone')
  })

  it('fails when the input did not come on and the page has no reason', async () => {
    // The test host has no microphone: it is asked, and the input stays off.
    const host = createTestHost({ engine })
    const error = await refusal(host, 'set_live_input', { enabled: true })
    expect(host.log).toEqual(['input on'])
    expect(error).toContain('the browser did not give a microphone')
  })

  it('wants to be told on or off', async () => {
    const host = hostWithMicrophone()
    expect(await refusal(host, 'set_live_input', {})).toContain('enabled is required')
    expect(await refusal(host, 'set_live_input', { enabled: 'on' })).toContain('enabled')
    expect(host.log).toEqual([])
  })
})

describe('measure_latency', () => {
  it('is refused until audio has started', async () => {
    const host = createTestHost()
    host.page.input = { ...host.page.input, enabled: true }
    expect(await refusal(host, 'measure_latency')).toBe(AUDIO_OFF)
    expect(host.log).toEqual([])
  })

  it('wants the live input on first', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'measure_latency')).toBe('Turn the live input on first (set_live_input).')
    expect(host.log).toEqual([])
  })

  it('measures through the page and answers in milliseconds', async () => {
    const host = hostWithMicrophone()
    await call(host, 'set_live_input', { enabled: true })
    host.measureLatency = async () => {
      host.log.push('measure')
      host.page.measurement = {
        roundTripSec: 0.02345,
        passes: [],
        context: { sampleRate: 48_000, baseLatencySec: 0.003, outputLatencySec: 0.01 },
      }
    }
    expect(await call(host, 'measure_latency')).toEqual({ roundTripMs: 23.5 })
    expect(host.log).toEqual(['input on', 'measure'])
  })

  it('says no loopback was heard when the chirp did not come back', async () => {
    const host = hostWithMicrophone()
    await call(host, 'set_live_input', { enabled: true })
    const result = await call(host, 'measure_latency')
    expect(host.log).toEqual(['input on', 'measure'])
    expect(result.roundTripMs).toBeNull()
    expect(result.note).toContain('No loopback was heard')
  })

  it('fails with the reason when the measurement failed', async () => {
    const host = hostWithMicrophone()
    await call(host, 'set_live_input', { enabled: true })
    host.measureLatency = async () => {
      host.page.measureError = 'The probe could not be loaded.'
    }
    expect(await refusal(host, 'measure_latency')).toBe('The measurement failed: The probe could not be loaded.')
  })
})

describe('export_wav', () => {
  /** A page that writes the file when asked, as the Export button does. */
  function hostThatExports(): TestHost {
    const host = createTestHost({ engine })
    host.exportWav = async () => {
      host.log.push('export')
      host.page.exportNote = { kind: 'done', text: 'Saved ambient-live-2026-10-01-1454.wav (0:38)' }
    }
    return host
  }

  async function paint(host: TestHost, fields: Row = {}) {
    const { painted } = await call(host, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0, ...fields }] })
    return painted[0].strokeId as string
  }

  it('is refused until audio has started', async () => {
    const host = createTestHost()
    await paint(host)
    expect(await refusal(host, 'export_wav')).toBe(AUDIO_OFF)
    expect(host.log).toEqual([])
  })

  it('exports through the page and answers with the file that was written', async () => {
    const host = hostThatExports()
    await paint(host)
    expect(await call(host, 'export_wav')).toEqual({
      exported: 'Saved ambient-live-2026-10-01-1454.wav (0:38)',
      where: "The person's downloads",
    })
    expect(host.log).toEqual(['export'])
  })

  it('has nothing to export from an empty timeline with nothing held', async () => {
    const host = hostThatExports()
    expect(await refusal(host, 'export_wav')).toContain('There is nothing to export')
    expect(host.log).toEqual([])
  })

  it('does not count muted strokes as something to export', async () => {
    const host = hostThatExports()
    await paint(host, { muted: true })
    expect(await refusal(host, 'export_wav')).toContain('There is nothing to export')
    await paint(host, { startSec: 16 })
    expect((await call(host, 'export_wav')).exported).toContain('Saved')
  })

  it('exports held notes and playing chords without a stroke', async () => {
    const held = hostThatExports()
    await call(held, 'set_play_tools', { latch: true })
    await call(held, 'note_on', { notes: [48] })
    expect((await call(held, 'export_wav')).exported).toContain('Saved')

    const chords = hostThatExports()
    await call(chords, 'set_chords', { playing: true })
    expect((await call(chords, 'export_wav')).exported).toContain('Saved')
  })

  it('does not start a second export while one is rendering', async () => {
    const host = hostThatExports()
    await paint(host)
    host.page.exporting = true
    expect(await refusal(host, 'export_wav')).toBe('An export is already rendering.')
    expect(host.log).toEqual([])
  })

  it('fails with the reason when the export failed', async () => {
    const host = createTestHost({ engine })
    await paint(host)
    host.exportWav = async () => {
      host.page.exportNote = { kind: 'error', text: 'The render ran out of memory.' }
    }
    expect(await refusal(host, 'export_wav')).toBe('The export failed: The render ran out of memory.')
  })

  it('fails when the page wrote nothing', async () => {
    // The test host is asked and leaves no note of a file.
    const host = createTestHost({ engine })
    await paint(host)
    expect(await refusal(host, 'export_wav')).toBe('The export did not finish.')
    expect(host.log).toEqual(['export'])
  })

  it('leaves the timeline as it was', async () => {
    const host = hostThatExports()
    await paint(host)
    const before = host.arrangement.snapshot
    await call(host, 'export_wav')
    expect(host.arrangement.snapshot).toBe(before)
  })
})
