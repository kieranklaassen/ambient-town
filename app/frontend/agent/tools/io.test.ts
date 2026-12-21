import { describe, expect, it } from 'vitest'

import { MIDI_OMNI, MidiDecoder, type ControlEvent } from '@kieranklaassen/live-mix'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { linkInputId } from '@/audio/link-receive'
import { liveControl, type LiveControlId } from '@/audio/live-controls'
import { takeSampleId, takeUrl } from '@/audio/takes'
import type { LiveEngine } from '@/audio/live-engine'
import { LINK_INPUT_REFUSALS, linkInputNotice } from '@/pages/live/live-input-settings'
import { linkCapture, linkInputDevice } from '@/pages/live/use-live-input'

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

const TAKE = takeSampleId(1)
const OTHER_TAKE = takeSampleId(2)
const take = (id: number, name: string, durationSec = 32) => ({ id, name, url: takeUrl(id), durationSec })

/** A page whose live input comes on when asked, as it does once the person has allowed the microphone. */
function hostWithMicrophone(): TestHost {
  const host = createTestHost({ engine })
  host.enableLiveInput = async () => {
    host.log.push('input on')
    host.page.input = { ...host.page.input, enabled: true, error: null, deviceLabel: 'Built-in Microphone' }
  }
  host.disableLiveInput = () => {
    host.log.push('input off')
    host.page.input = { ...host.page.input, enabled: false, error: null, deviceLabel: null }
  }
  return host
}

/** Another program's master, as it sends it over Link. */
const STUDIO_MAIN = { name: 'Main', peerName: 'Studio' }
const STUDIO_MAIN_ID = linkInputId(STUDIO_MAIN)

/**
 * The desktop app with Link on and a plug-in host that receives: the other
 * program's channels are among the inputs. Switched on, a channel that is in the
 * session plays in, and one that is not is waited for, as on the page.
 */
function hostWithLink(inSession = [STUDIO_MAIN, { name: 'Drums', peerName: 'Studio' }]): TestHost {
  const host = createTestHost({ engine })
  host.page.input = {
    ...host.page.input,
    devices: [{ id: 'a', label: 'Built-in Microphone' }, ...inSession.map(linkInputDevice)],
    linkInputs: 'available',
  }
  host.enableLiveInput = async () => {
    host.log.push('input on')
    const id = host.page.input.deviceId
    const channel = host.page.input.devices.find((device) => device.id === id)?.link
    const wanted = channel ?? STUDIO_MAIN
    const standing = channel
      ? ({ status: 'playing', output: {} as AudioNode, delaySec: 0.0652 } as const)
      : ({ status: 'waiting' } as const)
    const { enabled, busy, error, deviceLabel, channelCount, kind, waiting, notice, linkDelaySec } = linkCapture(wanted, standing)
    host.page.input = { ...host.page.input, enabled, busy, error, deviceLabel, channelCount, kind, waiting, notice, linkDelaySec }
    if (enabled) host.page.input.takeLatency = { sec: 0.0652 + 77 / 48000, source: 'link' }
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
    expect(map.mappings[1]).toMatchObject({ controlId: 'input.monitor', name: 'Live input Hear myself' })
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
      deviceId: null,
      devices: [],
      second: { on: false, deviceId: 'any', channels: 'stereo', level: 1, voiceOver: false },
      channels: 'stereo',
      monitor: true,
      level: 1,
      pan: 0,
      error: null,
      takes: { withEffects: true, layerFadeDb: 0, movedEarlierMs: 50, movedEarlierBy: 'estimated' },
      latency: null,
    })
  })

  it('lists the devices there are to choose from, the one asked for and the channels in use', async () => {
    const host = createTestHost()
    host.page.input = {
      ...host.page.input,
      deviceId: 'b',
      devices: [
        { id: 'a', label: 'Built-in Microphone' },
        { id: 'b', label: 'Scarlett 2i2' },
      ],
      mode: 'left',
      recordWet: false,
      layerFadeDb: 3,
      takeLatency: { sec: 0.0234, source: 'measured' },
    }
    expect(await call(host, 'get_live_input')).toMatchObject({
      deviceId: 'b',
      devices: [
        { deviceId: 'a', name: 'Built-in Microphone' },
        { deviceId: 'b', name: 'Scarlett 2i2' },
      ],
      channels: 'left',
      takes: { withEffects: false, layerFadeDb: 3, movedEarlierMs: 23.4, movedEarlierBy: 'measured' },
    })
  })

  it('follows the panel: the device, monitoring, level and pan', async () => {
    const host = createTestHost()
    host.page.input = { ...host.page.input, enabled: true, error: null, deviceLabel: 'Scarlett 2i2' }
    // The strip's own settings are the arrangement's, as on the page.
    host.setControl('input.monitor', 0)
    host.setControl('input.level', 0.6254)
    host.setControl('input.pan', -0.5)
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
    host.page.input = { ...host.page.input, enabled: false, error: 'Permission denied', deviceLabel: null }
    expect((await call(host, 'get_live_input')).error).toBe('Permission denied')
  })

  it('lists the Link channels after the hardware inputs, marked as what they are', async () => {
    const input = await call(hostWithLink(), 'get_live_input')
    expect(input.devices).toEqual([
      { deviceId: 'a', name: 'Built-in Microphone' },
      { deviceId: 'link:Studio/Main', name: 'Link: Main (Studio)', kind: 'link', channel: 'Main', peerName: 'Studio' },
      { deviceId: 'link:Studio/Drums', name: 'Link: Drums (Studio)', kind: 'link', channel: 'Drums', peerName: 'Studio' },
    ])
    // The input is a device's until a channel is picked: nothing is said of Link.
    expect(input.link).toBeUndefined()
  })

  it('marks the channels the top bar is saying have appeared, and get_state names them', async () => {
    const host = hostWithLink()
    host.page.input = { ...host.page.input, linkOffers: ['link:Studio/Drums'] }
    const input = await call(host, 'get_live_input')
    expect(input.devices).toEqual([
      { deviceId: 'a', name: 'Built-in Microphone' },
      { deviceId: 'link:Studio/Main', name: 'Link: Main (Studio)', kind: 'link', channel: 'Main', peerName: 'Studio' },
      {
        deviceId: 'link:Studio/Drums',
        name: 'Link: Drums (Studio)',
        kind: 'link',
        channel: 'Drums',
        peerName: 'Studio',
        announced: true,
      },
    ])
  })

  it('names what has appeared on Link in the state, as its sender names it, with the id that takes it', async () => {
    const quiet = createTestHost()
    expect((await call(quiet, 'get_state')).liveInput.appearedOnLink).toBeUndefined()
    quiet.page.input = { ...quiet.page.input, linkOffers: ['link:Studio/Drums', STUDIO_MAIN_ID] }
    expect((await call(quiet, 'get_state')).liveInput.appearedOnLink).toEqual([
      { deviceId: 'link:Studio/Drums', name: 'Studio: Drums' },
      { deviceId: 'link:Studio/Main', name: 'Studio: Main' },
    ])
  })

  it('says how a Link input stands: off, playing with its delay, or waiting and what for', async () => {
    const host = hostWithLink()
    await call(host, 'set_input_source', { deviceId: STUDIO_MAIN_ID })
    expect((await call(host, 'get_live_input')).link).toEqual({ channel: 'Main', peerName: 'Studio', state: 'off' })

    await call(host, 'set_live_input', { enabled: true })
    const playing = await call(host, 'get_live_input')
    expect(playing).toMatchObject({ enabled: true, device: 'Main from Studio', deviceId: STUDIO_MAIN_ID })
    expect(playing.link).toEqual({ channel: 'Main', peerName: 'Studio', state: 'playing', delayMs: 65.2 })
    // Placed by the beat Link carries: the channel's delay and the master's 77 samples.
    expect(playing.takes).toMatchObject({ movedEarlierBy: 'link', movedEarlierMs: 66.8 })
    expect(playing.takes.settling).toBeUndefined()

    // Its first audio has not arrived: the delay is not known yet.
    host.page.input = { ...host.page.input, linkDelaySec: null, takeLatency: { sec: 0.0016, source: 'link', settling: true } }
    const settling = await call(host, 'get_live_input')
    expect(settling.link).toMatchObject({ state: 'playing', delayMs: null })
    expect(settling.takes).toMatchObject({ movedEarlierBy: 'link', settling: true })

    // The program was quit: the channel is waited for.
    const gone = linkCapture(STUDIO_MAIN, { status: 'waiting' })
    host.page.input = { ...host.page.input, enabled: gone.enabled, waiting: gone.waiting, notice: gone.notice, linkDelaySec: null }
    expect((await call(host, 'get_live_input')).link).toEqual({
      channel: 'Main',
      peerName: 'Studio',
      state: 'waiting',
      waitingFor: 'Waiting for Main from Studio on Link.',
    })
  })

  it('shows in the session too when a Link channel is waited for', async () => {
    const host = createTestHost()
    expect((await call(host, 'get_state')).liveInput.waitingFor).toBeUndefined()
    const waiting = linkCapture(STUDIO_MAIN, { status: 'waiting' })
    host.page.input = { ...host.page.input, deviceLabel: waiting.deviceLabel, waiting: true, notice: waiting.notice }
    expect((await call(host, 'get_state')).liveInput).toMatchObject({
      enabled: false,
      device: 'Main from Studio',
      waitingFor: 'Waiting for Main from Studio on Link.',
    })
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
      deviceId: null,
      devices: [],
      second: { on: false, deviceId: 'any', channels: 'stereo', level: 1, voiceOver: false },
      channels: 'stereo',
      monitor: true,
      level: 1,
      pan: 0,
      error: null,
      takes: { withEffects: true, layerFadeDb: 0, movedEarlierMs: 50, movedEarlierBy: 'estimated' },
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
      host.page.input = {
        ...host.page.input,
        enabled: false,
        error: 'The microphone is not allowed on this page.',
        deviceLabel: null,
      }
    }
    const error = await refusal(host, 'set_live_input', { enabled: true })
    expect(host.log).toEqual(['input on'])
    expect(error).toContain('The live input did not start: The microphone is not allowed on this page. The person')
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

  it('switches a Link channel on, and it plays in', async () => {
    const host = hostWithLink()
    await call(host, 'set_input_source', { deviceId: STUDIO_MAIN_ID })
    const input = await call(host, 'set_live_input', { enabled: true })
    expect(input).toMatchObject({ enabled: true, device: 'Main from Studio', error: null })
    expect(input.link).toMatchObject({ state: 'playing', delayMs: 65.2 })
    expect(host.log).toEqual(['input on'])
  })

  it('does not fail on a Link channel that is not there yet: it is on, and waited for', async () => {
    // The program is not running, so its channel is not in the session.
    const host = hostWithLink([])
    await call(host, 'set_input_source', { deviceId: STUDIO_MAIN_ID })
    const input = await call(host, 'set_live_input', { enabled: true })
    expect(input).toMatchObject({ enabled: false, device: 'Main from Studio', error: null })
    expect(input.link).toEqual({
      channel: 'Main',
      peerName: 'Studio',
      state: 'waiting',
      waitingFor: linkInputNotice(STUDIO_MAIN, { status: 'waiting' }),
    })
  })

  it('fails on a Link channel that cannot be the input at all, without asking for a microphone', async () => {
    const host = hostWithLink()
    await call(host, 'set_input_source', { deviceId: STUDIO_MAIN_ID })
    host.enableLiveInput = async () => {
      host.page.input = { ...host.page.input, enabled: false, kind: 'link', error: LINK_INPUT_REFUSALS.unsupported }
    }
    const error = await refusal(host, 'set_live_input', { enabled: true })
    expect(error).toBe(`The live input did not start: ${LINK_INPUT_REFUSALS.unsupported.replace(/\.$/, '')}.`)
    expect(error).not.toContain('microphone')
  })
})

describe('get_audio_output', () => {
  it('describes the system output on the smallest buffer before audio has started', async () => {
    expect(await call(createTestHost(), 'get_audio_output')).toEqual({
      deviceId: 'system',
      playingOn: 'the system output',
      devices: [{ deviceId: 'system', name: 'System output' }],
      buffer: 'min',
      runningOn: null,
      notes: ['The browser lists no outputs by name until the person has allowed the microphone.'],
    })
  })

  it('says what audio runs on: the rate, the buffer the device gave and the milliseconds out', async () => {
    const host = createTestHost()
    host.page.output = {
      ...host.page.output,
      devices: [{ id: 'interface', label: 'Scarlett 2i2 USB' }],
      systemLabel: 'MacBook Pro Speakers (Built-in)',
      deviceId: 'interface',
      activeId: 'interface',
      activeLabel: 'Scarlett 2i2 USB',
    }
    host.page.latency = { sampleRate: 48000, baseLatencySec: 128 / 48000, outputLatencySec: 0.0045 }
    expect(await call(host, 'get_audio_output')).toEqual({
      deviceId: 'interface',
      playingOn: 'Scarlett 2i2 USB',
      devices: [
        { deviceId: 'system', name: 'System: MacBook Pro Speakers (Built-in)' },
        { deviceId: 'interface', name: 'Scarlett 2i2 USB' },
      ],
      buffer: 'min',
      runningOn: { buffer: 'min', sampleRate: 48000, bufferFrames: 128, bufferMs: 2.7, deviceMs: 4.5, outMs: 7.2 },
    })
  })

  it('says when the output gave another buffer than the one asked for', async () => {
    const host = createTestHost()
    // Chromium on Linux: 10 ms for anything above the smallest.
    host.page.output = { ...host.page.output, devices: [{ id: 'out', label: 'Output' }], buffer: 256, runningBuffer: 256 }
    host.page.latency = { sampleRate: 44100, baseLatencySec: 0.01, outputLatencySec: 0.03 }
    const described = await call(host, 'get_audio_output')
    expect(described.runningOn).toMatchObject({ buffer: '256', bufferFrames: 441 })
    expect(described.notes).toEqual([
      'The output gave 441 frames where 256 were asked for: a device takes only its own sizes.',
    ])
  })

  it('says what stands in the way: call mode, Bluetooth, another rate, a missing device, a waiting buffer', async () => {
    const host = createTestHost()
    host.page.output = {
      ...host.page.output,
      devices: [{ id: 'headset', label: 'HDB 630 (Bluetooth)' }],
      activeLabel: 'HDB 630 (Bluetooth)',
      buffer: 512,
      missing: true,
      error: 'NotFoundError',
    }
    host.page.latency = { sampleRate: 16000, baseLatencySec: 0.008, outputLatencySec: 0.018 }
    const notes = (await call(host, 'get_audio_output')).notes as string[]
    expect(notes).toHaveLength(4)
    expect(notes[0]).toBe('NotFoundError')
    expect(notes[1]).toContain('not connected')
    expect(notes[2]).toContain('call quality')
    expect(notes[3]).toContain('Buffer 512 is taken when the app starts again')

    host.page.output = { ...host.page.output, buffer: 'min', missing: false, error: null, resampledFromHz: 44100 }
    host.page.latency = { sampleRate: 48000, baseLatencySec: 128 / 48000, outputLatencySec: 0.02 }
    const later = (await call(host, 'get_audio_output')).notes as string[]
    expect(later).toHaveLength(2)
    expect(later[0]).toContain('delay of its own')
    expect(later[1]).toContain('44100 Hz')
  })

  it('judges call mode by the rate the output runs at now, not the one the app was started at', async () => {
    const host = createTestHost()
    // The app runs on at 48 kHz; the live input opened the headset's microphone, and the headset now plays at 16.
    host.page.output = {
      ...host.page.output,
      devices: [{ id: 'headset', label: 'HDB 630 (Bluetooth)' }],
      activeLabel: 'HDB 630 (Bluetooth)',
      resampledFromHz: 16000,
    }
    host.page.latency = { sampleRate: 48000, baseLatencySec: 128 / 48000, outputLatencySec: 0.02 }
    const dropped = (await call(host, 'get_audio_output')).notes as string[]
    expect(dropped).toHaveLength(2)
    expect(dropped[0]).toContain('call quality')
    expect(dropped[1]).toContain('16000 Hz')

    // Started on the headset in call mode; the sound has since been moved to speakers that run at 48 kHz.
    host.page.output = { ...host.page.output, activeLabel: 'MacBook Pro Speakers (Built-in)', resampledFromHz: 48000 }
    host.page.latency = { sampleRate: 16000, baseLatencySec: 128 / 16000, outputLatencySec: 0.018 }
    expect((await call(host, 'get_audio_output')).notes).toEqual([
      'The output runs at 48000 Hz and the app at 16000 Hz, converted on the way out, until the app starts again.',
    ])
  })

  it('says so where the browser cannot choose an output', async () => {
    const host = createTestHost()
    host.page.output = { ...host.page.output, supported: false }
    expect((await call(host, 'get_audio_output')).notes).toEqual([
      'This browser plays to the system output and cannot choose another.',
    ])
  })
})

describe('set_audio_output', () => {
  const devices = [
    { id: 'speakers', label: 'MacBook Pro Speakers (Built-in)' },
    { id: 'interface', label: 'Scarlett 2i2 USB' },
  ]

  it('moves the sound to a device the browser lists, and back to the system output', async () => {
    const host = createTestHost()
    host.page.output = { ...host.page.output, devices, systemLabel: 'MacBook Pro Speakers (Built-in)' }
    expect(await call(host, 'set_audio_output', { deviceId: 'interface' })).toMatchObject({
      deviceId: 'interface',
      playingOn: 'Scarlett 2i2 USB',
    })
    expect(host.page.output).toMatchObject({ deviceId: 'interface', activeId: 'interface' })
    expect(await call(host, 'set_audio_output', { deviceId: 'system' })).toMatchObject({
      deviceId: 'system',
      playingOn: 'MacBook Pro Speakers (Built-in)',
    })
    expect(host.page.output.deviceId).toBeNull()
  })

  it('keeps a buffer for the next start and says that it waits', async () => {
    const host = createTestHost()
    const answer = await call(host, 'set_audio_output', { buffer: '512' })
    expect(answer.buffer).toBe('512')
    expect(answer.notes).toContain(
      'Buffer 512 is taken when the app starts again; the person starts it again in Settings, Audio.',
    )
    expect(host.page.output).toMatchObject({ buffer: 512, runningBuffer: 'min' })
    // Back to the one that runs: nothing waits.
    expect((await call(host, 'set_audio_output', { buffer: 'min' })).notes ?? []).not.toContain(
      'Buffer 512 is taken when the app starts again; the person starts it again in Settings, Audio.',
    )
  })

  it('changes only what is given', async () => {
    const host = createTestHost()
    host.page.output = { ...host.page.output, devices, deviceId: 'interface', activeId: 'interface', buffer: 256 }
    expect(await call(host, 'set_audio_output', {})).toMatchObject({ deviceId: 'interface', buffer: '256' })
    expect(await call(host, 'set_audio_output', { buffer: '1024' })).toMatchObject({ deviceId: 'interface', buffer: '1024' })
  })

  it('refuses a device the browser does not list and a buffer that is not offered, and changes nothing', async () => {
    const host = createTestHost()
    host.page.output = { ...host.page.output, devices }
    expect(await refusal(host, 'set_audio_output', { deviceId: 'apollo', buffer: '512' })).toContain(
      'There is no output device "apollo"',
    )
    expect(await refusal(host, 'set_audio_output', { buffer: '300' })).toContain('buffer')
    expect(await refusal(host, 'set_audio_output', { buffer: 512 })).toContain('buffer')
    expect(host.page.output).toMatchObject({ deviceId: null, buffer: 'min' })
  })

  it('refuses a device where the browser cannot choose one, and still takes the system output and a buffer', async () => {
    const host = createTestHost()
    host.page.output = { ...host.page.output, supported: false, devices }
    expect(await refusal(host, 'set_audio_output', { deviceId: 'interface' })).toContain('cannot choose another')
    expect((await call(host, 'set_audio_output', { deviceId: 'system', buffer: '256' })).buffer).toBe('256')
  })

  it('says why when the browser would not move the sound', async () => {
    const host = createTestHost()
    host.page.output = { ...host.page.output, devices }
    host.setOutputDevice = async () => {
      host.page.output = { ...host.page.output, error: 'NotAllowedError' }
      return false
    }
    expect(await refusal(host, 'set_audio_output', { deviceId: 'interface' })).toContain('NotAllowedError')
  })
})

describe('set_second_input', () => {
  const devices = [
    { id: 'default', label: 'Default - USB microphone', groupId: 'usb' },
    { id: 'usb', label: 'USB microphone', groupId: 'usb' },
    { id: 'rack', label: 'Audio interface', groupId: 'rack' },
    { id: 'link:Studio/Main', label: 'Link: Main (Studio)', link: { name: 'Main', peerName: 'Studio' } },
  ]
  /** The first input open on the system's choice, which is the USB microphone. */
  function hostOnUsb() {
    const host = createTestHost()
    host.page.input = { ...host.page.input, enabled: true, devices, second: { ...host.page.input.second, firstDeviceId: 'default' } }
    return host
  }

  it('switches a second device on, on the first other one there is, and answers with the input as it then is', async () => {
    const host = hostOnUsb()
    const input = await call(host, 'set_second_input', { on: true })
    // It is the page that opens it: here nothing has, so it is waited for.
    expect(input.second).toEqual({ on: true, deviceId: 'any', channels: 'stereo', level: 1, voiceOver: false, state: 'waiting' })
    expect(host.page.input.second).toMatchObject({ on: true, deviceId: null })
  })

  it('picks its device, its channels and its own level, and changes only what is given', async () => {
    const host = hostOnUsb()
    expect((await call(host, 'set_second_input', { on: true, deviceId: 'rack', channels: 'left', level: 0.5 })).second).toMatchObject({
      on: true,
      deviceId: 'rack',
      channels: 'left',
      level: 0.5,
    })
    expect((await call(host, 'set_second_input', { level: 1.5 })).second).toMatchObject({ on: true, deviceId: 'rack', channels: 'left', level: 1.5 })
    expect((await call(host, 'set_second_input', { deviceId: 'any' })).second.deviceId).toBe('any')
    expect(host.page.input.second.deviceId).toBeNull()
    expect((await call(host, 'set_second_input', { on: false })).second).toEqual({ on: false, deviceId: 'any', channels: 'left', level: 1.5, voiceOver: false })
    // A voice over: the same device, sent past the effects.
    expect((await call(host, 'set_second_input', { on: true, voiceOver: true })).second).toMatchObject({ on: true, voiceOver: true, level: 1.5 })
    expect(host.page.input.second.voiceOver).toBe(true)
    expect((await call(host, 'set_second_input', { voiceOver: false })).second.voiceOver).toBe(false)
  })

  it('says how it stands while it is on: the device it plays from, or why not', async () => {
    const host = hostOnUsb()
    host.page.input = {
      ...host.page.input,
      second: { ...host.page.input.second, on: true, enabled: true, deviceLabel: 'Audio interface' },
    }
    expect((await call(host, 'get_live_input')).second).toEqual({
      on: true,
      deviceId: 'any',
      channels: 'stereo',
      level: 1,
      voiceOver: false,
      state: 'playing',
      device: 'Audio interface',
    })
    host.page.input = {
      ...host.page.input,
      second: { ...host.page.input.second, enabled: false, deviceLabel: null, error: 'The microphone is in use elsewhere or could not be started.' },
    }
    expect((await call(host, 'get_live_input')).second).toMatchObject({ state: 'refused', error: 'The microphone is in use elsewhere or could not be started.' })
    host.page.input = {
      ...host.page.input,
      second: { ...host.page.input.second, error: null, notice: 'Plays in once the input is on.' },
    }
    expect((await call(host, 'get_live_input')).second).toMatchObject({ state: 'waiting', waitingFor: 'Plays in once the input is on.' })
    host.page.input = { ...host.page.input, second: { ...host.page.input.second, notice: null, busy: true } }
    expect((await call(host, 'get_live_input')).second.state).toBe('opening')
  })

  it('refuses the device the first input is on, under whichever of its names, and changes nothing', async () => {
    const host = hostOnUsb()
    // The USB microphone is what the system's choice stands for: the same device as the first.
    expect(await refusal(host, 'set_second_input', { on: true, deviceId: 'usb' })).toContain('"USB microphone" is the device the first input is on')
    expect(await refusal(host, 'set_second_input', { deviceId: 'default' })).toContain('is the device the first input is on')
    expect(host.page.input.second).toMatchObject({ on: false, deviceId: null })
  })

  it('refuses a device that is not listed, a Link channel, and a level its knob does not have', async () => {
    const host = hostOnUsb()
    expect(await refusal(host, 'set_second_input', { deviceId: 'gone' })).toContain('There is no input device "gone"')
    expect(await refusal(host, 'set_second_input', { deviceId: 'link:Studio/Main' })).toContain('A Link channel cannot be the second input')
    expect(await refusal(host, 'set_second_input', { level: 3 })).toContain('level')
    expect(await refusal(host, 'set_second_input', { channels: 'both' })).toContain('channels')
    expect(host.page.input.second).toMatchObject({ on: false, deviceId: null, mode: 'stereo', gain: 1 })
  })
})

describe('set_input_source', () => {
  const devices = [
    { id: 'a', label: 'Built-in Microphone' },
    { id: 'b', label: 'Scarlett 2i2' },
  ]

  it('picks the device, the channels and how takes are recorded, and answers with the input as it then is', async () => {
    const host = createTestHost()
    host.page.input = { ...host.page.input, devices }
    expect(
      await call(host, 'set_input_source', { deviceId: 'b', channels: 'mono', recordWithEffects: false, layerFadeDb: 1.5 }),
    ).toMatchObject({
      deviceId: 'b',
      channels: 'mono',
      takes: { withEffects: false, layerFadeDb: 1.5 },
    })
  })

  it('changes only what is given', async () => {
    const host = createTestHost()
    host.page.input = { ...host.page.input, devices, deviceId: 'b', mode: 'left', recordWet: false, layerFadeDb: 6 }
    expect(await call(host, 'set_input_source', { channels: 'right' })).toMatchObject({
      deviceId: 'b',
      channels: 'right',
      takes: { withEffects: false, layerFadeDb: 6 },
    })
    expect(await call(host, 'set_input_source', {})).toMatchObject({ deviceId: 'b', channels: 'right' })
  })

  it('goes back to whatever the browser offers first with "default"', async () => {
    const host = createTestHost()
    host.page.input = { ...host.page.input, devices, deviceId: 'b' }
    expect((await call(host, 'set_input_source', { deviceId: 'default' })).deviceId).toBeNull()
  })

  it('refuses a device the browser does not list, and changes nothing', async () => {
    const host = createTestHost()
    host.page.input = { ...host.page.input, devices }
    const error = await refusal(host, 'set_input_source', { deviceId: 'c', channels: 'mono' })
    expect(error).toContain('There is no input device "c"')
    expect(host.page.input).toMatchObject({ deviceId: null, mode: 'stereo' })
  })

  it('refuses channels and fades the panel does not have', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_input_source', { channels: 'both' })).toContain('channels')
    expect(await refusal(host, 'set_input_source', { layerFadeDb: 2 })).toContain('layerFadeDb')
    expect(host.page.input).toMatchObject({ mode: 'stereo', layerFadeDb: 0 })
  })

  it('takes a Link channel\'s id as the device, with its channels and how takes are recorded', async () => {
    const host = hostWithLink()
    const input = await call(host, 'set_input_source', { deviceId: 'link:Studio/Drums', channels: 'left' })
    expect(input).toMatchObject({ deviceId: 'link:Studio/Drums', channels: 'left' })
    expect(input.link).toEqual({ channel: 'Drums', peerName: 'Studio', state: 'off' })
    expect(host.page.input.deviceId).toBe('link:Studio/Drums')
  })

  it('takes a Link channel that is not in the session now: its id is the same in the next one', async () => {
    const host = hostWithLink([])
    expect((await call(host, 'set_input_source', { deviceId: STUDIO_MAIN_ID })).deviceId).toBe(STUDIO_MAIN_ID)
    // An id that names no channel is a device nobody lists.
    expect(await refusal(host, 'set_input_source', { deviceId: 'link:Studio' })).toContain('There is no input device "link:Studio"')
  })

  it('refuses a Link channel where none can come in, and says what stands in the way', async () => {
    // A browser tab has no plug-in host to hear Link through.
    const tab = createTestHost()
    expect(await refusal(tab, 'set_input_source', { deviceId: STUDIO_MAIN_ID })).toBe(LINK_INPUT_REFUSALS.browser)
    expect(tab.page.input.deviceId).toBeNull()

    // The desktop app, with a plug-in host built before it could receive.
    const old = createTestHost()
    old.page.input = { ...old.page.input, linkInputs: 'unsupported' }
    const error = await refusal(old, 'set_input_source', { deviceId: STUDIO_MAIN_ID })
    expect(error).toContain('npm run desktop:host')
    expect(old.page.input.deviceId).toBeNull()
  })
})

describe('set_recording', () => {
  it('is refused until audio has started, and asks the page for nothing', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_recording', { recording: true })).toBe(AUDIO_OFF)
    expect(host.log).toEqual([])
  })

  it('starts recording with the loop running, and lists the takes there are', async () => {
    const host = createTestHost({ engine, takes: [take(TAKE, 'Take 1')] })
    host.page.input = { ...host.page.input, enabled: true }
    expect(await call(host, 'set_recording', { recording: true })).toEqual({
      recording: true,
      records: 'the live input',
      transport: 'playing',
      playheadSec: 0,
      takes: [{ soundId: TAKE, name: 'Take 1', durationSec: 32, onField: false }],
    })
    expect(host.log).toEqual(['record'])
  })

  it('says a take is of what the voice plays while a voice plays the Keys and is not kept too', async () => {
    const host = createTestHost({ engine })
    host.page.input = { ...host.page.input, enabled: true }
    await call(host, 'set_sing', { on: true })
    expect((await call(host, 'set_recording', { recording: true })).records).toBe('what the voice plays on the Keys')
    // The voice asked for too, the notes off, hits, or Sing off: the live input, as ever.
    await call(host, 'set_sing', { keepVoice: true })
    expect((await call(host, 'set_recording', { recording: true })).records).toBe('the live input')
    await call(host, 'set_sing', { keepVoice: false, playNotes: false })
    expect((await call(host, 'set_recording', { recording: true })).records).toBe('the live input')
    await call(host, 'set_sing', { playNotes: true, mode: 'hits' })
    expect((await call(host, 'set_recording', { recording: true })).records).toBe('the live input')
    await call(host, 'set_sing', { mode: 'voice', on: false })
    expect((await call(host, 'set_recording', { recording: true })).records).toBe('the live input')
    // Sung into a second device beside a first: the first is recorded, without it.
    await call(host, 'set_sing', { on: true })
    host.page.input = { ...host.page.input, second: { ...host.page.input.second, on: true, enabled: true } }
    expect((await call(host, 'set_recording', { recording: true })).records).toBe('the live input')
  })

  it('stops recording and leaves the loop playing', async () => {
    const host = createTestHost({ engine })
    host.page.input = { ...host.page.input, enabled: true }
    await call(host, 'set_recording', { recording: true })
    expect(await call(host, 'set_recording', { recording: false })).toMatchObject({
      recording: false,
      transport: 'playing',
    })
    expect(host.log).toEqual(['record', 'stop recording'])
  })

  it('counts a last take still being cut as recording', async () => {
    const host = createTestHost({ engine })
    host.stopRecording = async () => {
      host.page.recording = { state: 'finishing', error: null }
    }
    expect((await call(host, 'set_recording', { recording: false })).recording).toBe(true)
  })

  it('fails with the reason when recording did not start', async () => {
    // The test host has no microphone: the input stays off, and so does recording.
    const host = createTestHost({ engine })
    const error = await refusal(host, 'set_recording', { recording: true })
    expect(error).toBe('Recording did not start: The live input could not be opened. The Mic tab says why.')
    expect(host.page.transport).toBe('stopped')
  })

  it('says what is in the way when the take before is still being cut, or a start is under way', async () => {
    const host = createTestHost({ engine })
    host.page.input = { ...host.page.input, enabled: true }
    // The record button does nothing in either state, as on the page.
    host.startRecording = async () => {}
    host.page.recording = { state: 'finishing', error: null }
    expect(await refusal(host, 'set_recording', { recording: true })).toBe(
      'Recording did not start: the take before it is still being put on the timeline. Ask again in a moment.',
    )
    host.page.recording = { state: 'arming', error: null }
    expect(await refusal(host, 'set_recording', { recording: true })).toBe(
      'Recording did not start: it is already being started. Ask again in a moment.',
    )
  })

  it('says when this browser keeps takes only until the page closes', async () => {
    const host = createTestHost({ engine })
    host.page.takesPersistent = false
    expect((await call(host, 'set_recording', { recording: false })).note).toContain('until the page closes')
  })

  it('wants to be told which', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'set_recording', {})).toContain('recording is required')
  })
})

describe('keep_played', () => {
  const holding = (heldSec: number) => {
    const host = createTestHost({ engine })
    host.page.keep = {
      ...host.page.keep,
      heldSec,
      sections: heldSec > 0 ? [{ from: 'keys', startSec: 4, durationSec: heldSec, notes: 3, newest: true }] : [],
    }
    return host
  }

  it('is refused until audio has started, and asks the page for nothing', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'keep_played')).toBe(AUDIO_OFF)
    expect(host.log).toEqual([])
  })

  it('keeps what is held as a take, and says what the buffer holds afterwards', async () => {
    const host = holding(3.456)
    const result = await call(host, 'keep_played')
    expect(result.kept).toEqual([{ soundId: TAKE, name: 'Keys 1', durationSec: 3.46, notes: 3, strokes: [] }])
    expect(result).toMatchObject({ from: 'played', keeping: false, heldSec: 0, sections: [] })
    expect(host.log).toEqual(['keep'])
    expect((await call(host, 'list_sounds', { source: 'take' })).total).toBe(1)
  })

  it('keeps every section that is drawn, each as a take of its own', async () => {
    const host = createTestHost({ engine })
    host.page.keep = {
      ...host.page.keep,
      heldSec: 5,
      sections: [
        { from: 'keys', startSec: 4, durationSec: 3, notes: 5, newest: false },
        { from: 'keys', startSec: 12, durationSec: 2, notes: 1, newest: true },
      ],
    }
    const result = await call(host, 'keep_played')
    expect(result.kept.map((take: Row) => [take.name, take.durationSec, take.notes])).toEqual([
      ['Keys 1', 3, 5],
      ['Keys 2', 2, 1],
    ])
    expect(result).toMatchObject({ heldSec: 0, sections: [] })
  })

  it('keeps the section drawn at a time on the loop, and leaves the others', async () => {
    const host = createTestHost({ engine })
    host.page.keep = {
      ...host.page.keep,
      heldSec: 5,
      sections: [
        { from: 'keys', startSec: 4, durationSec: 3, notes: 5, newest: false },
        { from: 'keys', startSec: 12, durationSec: 2, notes: 1, newest: true },
      ],
    }
    const result = await call(host, 'keep_played', { at: 5 })
    expect(result.kept).toHaveLength(1)
    expect(result.kept[0]).toMatchObject({ durationSec: 3, notes: 5 })
    expect(result.sections).toEqual([{ from: 'keys', startSec: 12, durationSec: 2, notes: 1, newest: true }])
    expect(result.heldSec).toBe(2)
    expect(host.log).toEqual(['keep at 5'])
  })

  it('keeps the input\'s section where the keys have one at the same time, when asked for it', async () => {
    const host = createTestHost({ engine })
    host.page.keep = {
      ...host.page.keep,
      heldSec: 5,
      sections: [
        { from: 'keys', startSec: 4, durationSec: 3, notes: 5, newest: false },
        { from: 'input', startSec: 4.5, durationSec: 2, notes: 0, newest: true },
      ],
    }
    const result = await call(host, 'keep_played', { at: 5, from: 'input' })
    expect(result.kept.map((take: Row) => [take.name, take.durationSec])).toEqual([['Input 1', 2]])
    expect(result.sections).toEqual([{ from: 'keys', startSec: 4, durationSec: 3, notes: 5 }])
    expect(host.log).toEqual(['keep at 5 from input'])
    expect(await refusal(host, 'keep_played', { at: 5, from: 'mix' })).toContain('from')
  })

  it('names what was played into the input after it', async () => {
    const host = createTestHost({ engine })
    host.page.keep = {
      ...host.page.keep,
      heldSec: 5,
      sections: [
        { from: 'keys', startSec: 4, durationSec: 3, notes: 5, newest: false },
        { from: 'input', startSec: 12, durationSec: 2, notes: 0, newest: true },
      ],
    }
    const result = await call(host, 'keep_played')
    expect(result.kept.map((take: Row) => take.name)).toEqual(['Keys 1', 'Input 2'])
  })

  it('fails when no section is drawn at that time', async () => {
    const host = holding(2)
    expect(await refusal(host, 'keep_played', { at: 20 })).toBe('No section of what was played is drawn at 20.0 s.')
    expect(await refusal(host, 'keep_played', { at: -1 })).toContain('at')
  })

  it('fails with the reason when nothing sounded', async () => {
    expect(await refusal(holding(0), 'keep_played')).toBe('Nothing was played in the last 32 seconds.')
  })

  it('says when this browser keeps takes only until the page closes', async () => {
    const host = holding(1)
    host.page.takesPersistent = false
    expect((await call(host, 'keep_played')).note).toContain('until the page closes')
  })
})

describe('set_keep_source', () => {
  it('reports the channel, what is held and what a kept section becomes', async () => {
    const host = createTestHost()
    host.page.keep = {
      ...host.page.keep,
      heldSec: 1.234,
      sections: [{ from: 'input', startSec: 4.004, durationSec: 1.234, notes: 0, newest: true }],
    }
    expect(await call(host, 'set_keep_source')).toEqual({
      from: 'played',
      keeping: false,
      heldSec: 1.23,
      sections: [{ from: 'input', startSec: 4, durationSec: 1.23, notes: 0, newest: true }],
      becomes: 'a take with its strokes on the timeline, where it was played',
    })
  })

  it('points the buffer at another channel, which empties it', async () => {
    const host = createTestHost()
    host.page.keep = { ...host.page.keep, heldSec: 4 }
    expect(await call(host, 'set_keep_source', { from: 'mix' })).toEqual({
      from: 'mix',
      keeping: false,
      heldSec: 0,
      sections: [],
      becomes: 'a take that is made the brush',
    })
  })

  it('takes only a channel there is', async () => {
    expect(await refusal(createTestHost(), 'set_keep_source', { from: 'tape' })).toContain('from')
  })
})

describe('takes', () => {
  const twoTakes = () => createTestHost({ takes: [take(TAKE, 'Take 1'), take(OTHER_TAKE, 'Take 2', 12.345)] })

  it('are sounds like any other: listed, and painted with', async () => {
    const host = twoTakes()
    const listed = await call(host, 'list_sounds', { source: 'take' })
    expect(listed.total).toBe(2)
    expect(listed.sounds.map((sound: Row) => sound.soundId)).toEqual([TAKE, OTHER_TAKE])
    const { painted } = await call(host, 'add_strokes', { strokes: [{ soundId: TAKE, startSec: 4 }] })
    expect(painted).toHaveLength(1)
    expect((await call(host, 'list_sounds', { source: 'take', onTimeline: true })).total).toBe(1)
  })

  it('are saved as a WAV file through the page', async () => {
    const host = twoTakes()
    expect(await call(host, 'save_take', { soundId: OTHER_TAKE })).toEqual({
      saved: 'Take 2.wav',
      where: "The person's downloads",
    })
    expect(host.log).toEqual([`save take ${OTHER_TAKE}`])
  })

  it('cannot be saved once the audio is gone', async () => {
    const host = twoTakes()
    host.saveTake = async () => false
    expect(await refusal(host, 'save_take', { soundId: TAKE })).toContain('no longer kept in this browser')
  })

  it('are deleted from the list', async () => {
    const host = twoTakes()
    expect(await call(host, 'delete_take', { soundId: TAKE })).toEqual({
      deleted: 'Take 1',
      takes: [{ soundId: OTHER_TAKE, name: 'Take 2', durationSec: 12.35, onField: false }],
    })
  })

  it('stay while they have strokes on the timeline', async () => {
    const host = twoTakes()
    await call(host, 'add_strokes', { strokes: [{ soundId: TAKE, startSec: 0 }] })
    expect(await refusal(host, 'delete_take', { soundId: TAKE })).toContain('"Take 1" is in use')
    expect((await call(host, 'list_sounds', { source: 'take' })).total).toBe(2)
  })

  it('only a take is saved or deleted as one', async () => {
    const host = twoTakes()
    expect(await refusal(host, 'save_take', { soundId: SOUND })).toContain('is a factory sound, not a take')
    expect(await refusal(host, 'delete_take', { soundId: SOUND })).toContain('is a factory sound, not a take')
    expect(await refusal(host, 'delete_take', { soundId: takeSampleId(9) })).toContain('There is no sound')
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

  it('does not measure a Link channel, and says what places its takes', async () => {
    const host = hostWithLink()
    await call(host, 'set_input_source', { deviceId: STUDIO_MAIN_ID })
    await call(host, 'set_live_input', { enabled: true })
    const error = await refusal(host, 'measure_latency')
    expect(error).toContain('no round trip to measure')
    expect(error).toContain('the beat Link carries')
    expect(host.log).toEqual(['input on'])
  })
})

describe('export_audio', () => {
  /** A page that writes the file when asked, as the Export button does. */
  function hostThatExports(): TestHost {
    const host = createTestHost({ engine })
    const exportAudio = host.exportAudio
    host.exportAudio = async (settings) => {
      await exportAudio(settings)
      host.page.exportNote = { kind: 'done', text: 'Saved ambient-town-2026-10-01-1454.wav (0:38)' }
      host.page.lastExport = {
        files: [{ name: 'ambient-town-2026-10-01-1454.wav', bytes: 10_944_044 }],
        lengthSec: 38,
        loudnessLufs: -18.2,
        truePeakDb: -3.1,
        warning: null,
        tookSec: 2.4,
      }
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
    expect(await refusal(host, 'export_audio')).toBe(AUDIO_OFF)
    expect(host.log).toEqual([])
  })

  it('exports through the page and answers with the file that was written', async () => {
    const host = hostThatExports()
    await paint(host)
    expect(await call(host, 'export_audio')).toEqual({
      exported: 'Saved ambient-town-2026-10-01-1454.wav (0:38)',
      format: 'wav',
      shape: 'one-shot',
      passes: 1,
      seed: 1,
      files: [{ name: 'ambient-town-2026-10-01-1454.wav', bytes: 10_944_044 }],
      lengthSec: 38,
      loudnessLufs: -18.2,
      truePeakDb: -3.1,
      warning: null,
      tookSec: 2.4,
      where: "The person's downloads",
    })
    expect(host.log).toEqual(['export'])
  })

  it('answers with the seed the file was made on, though the seed is another by the time it is written', async () => {
    const host = hostThatExports()
    await paint(host)
    await call(host, 'set_seed', { seed: 42 })
    const exportAudio = host.exportAudio
    host.exportAudio = async (settings) => {
      await exportAudio(settings)
      // The person draws another seed while the file is made.
      host.arrangement.setSeed(7)
    }
    expect(await call(host, 'export_audio')).toMatchObject({ seed: 42 })
  })

  it('refuses more passes than an export of a long piece has room for, and says how many there is', async () => {
    const host = hostThatExports()
    await paint(host)
    try {
      // 256 bars at 120 bpm are 512 s a pass: seven fit the 64 minutes an export holds.
      await call(host, 'set_length', { bars: 256 })
      expect(await refusal(host, 'export_audio', { passes: 8 })).toContain('has room for: 7')
      expect(host.log).toEqual([])
      expect(await call(host, 'export_audio', { passes: 7 })).toMatchObject({ passes: 7 })
    } finally {
      await call(host, 'set_length', { bars: 16 })
    }
  })

  it('exports the format and the shape it is given, which the panel then shows', async () => {
    const host = hostThatExports()
    await paint(host)
    expect(await call(host, 'export_audio', { format: 'both', shape: 'loop', passes: 2 })).toMatchObject({
      format: 'both',
      shape: 'loop',
      passes: 2,
    })
    expect(host.page).toMatchObject({ exportFormat: 'both', exportShape: 'loop', exportPasses: 2 })
    // Left out, the panel's choices stand.
    expect(await call(host, 'export_audio', { format: 'mp3' })).toMatchObject({
      format: 'mp3',
      shape: 'loop',
      passes: 2,
    })
    expect(host.log).toEqual(['export both loop 2 passes', 'export mp3 loop 2 passes'])
    expect(await refusal(host, 'export_audio', { format: 'flac' })).toContain('do not fit export_audio')
    expect(await refusal(host, 'export_audio', { shape: 'tail' })).toContain('do not fit export_audio')
  })

  it('exports a fade-out with the fade it is given, which the Fade field then shows', async () => {
    const host = hostThatExports()
    await paint(host)
    expect(await call(host, 'export_audio', { shape: 'fade-out', passes: 5, fadeSec: 45 })).toMatchObject({
      shape: 'fade-out',
      passes: 5,
      fadeSec: 45,
    })
    expect(host.page).toMatchObject({ exportShape: 'fade-out', exportPasses: 5, exportFadeSec: 45 })
    // Left out, the field's seconds stand.
    expect(await call(host, 'export_audio')).toMatchObject({ shape: 'fade-out', fadeSec: 45 })
    // A shape without a fade answers without one, and the field keeps its seconds for the next fade-out.
    expect(await call(host, 'export_audio', { shape: 'one-shot' })).not.toHaveProperty('fadeSec')
    expect(host.page.exportFadeSec).toBe(45)
    expect(host.log).toEqual(['export fade 45 s 5 passes', 'export fade 45 s 5 passes', 'export 5 passes'])
    for (const fadeSec of [0, 121, 2.5]) {
      expect(await refusal(host, 'export_audio', { fadeSec })).toContain('do not fit export_audio')
    }
  })

  it('exports with the fade in it is given, which the Fade in row then shows', async () => {
    const host = hostThatExports()
    await paint(host)
    await call(host, 'export_audio', { fadeIn: 'layers', fadeInSec: 45 })
    expect(host.page).toMatchObject({ exportFadeIn: 'layers', exportFadeInSec: 45 })
    // Left out, the row's choice and its seconds stand; with a fade-out the file has both.
    await call(host, 'export_audio', { shape: 'fade-out', fadeSec: 10 })
    await call(host, 'export_audio', { fadeIn: 'whole' })
    expect(host.page).toMatchObject({ exportShape: 'fade-out', exportFadeIn: 'whole', exportFadeInSec: 45 })
    // A loop has none, and the answer says so; the choice is kept for the next file that can.
    expect(await call(host, 'export_audio', { shape: 'loop' })).toMatchObject({
      shape: 'loop',
      note: 'A loop has no fade in: the file starts where its end leaves off.',
    })
    expect(host.page.exportFadeIn).toBe('whole')
    expect(await call(host, 'export_audio', { shape: 'one-shot', fadeIn: 'off' })).not.toHaveProperty('note')
    expect(host.log).toEqual([
      'export in by layer 45 s',
      'export fade 10 s in by layer 45 s',
      'export fade 10 s in 45 s',
      'export loop',
      'export',
    ])
    for (const fadeInSec of [0, 121, 2.5]) {
      expect(await refusal(host, 'export_audio', { fadeInSec })).toContain('do not fit export_audio')
    }
    expect(await refusal(host, 'export_audio', { fadeIn: 'layer' })).toContain('do not fit export_audio')
  })

  it('exports as many passes as it is given, which the Passes field then shows', async () => {
    const host = hostThatExports()
    await paint(host)
    await call(host, 'set_seed', { seed: 7 })
    expect(await call(host, 'export_audio', { passes: 10 })).toMatchObject({ passes: 10, seed: 7 })
    expect(host.page.exportPasses).toBe(10)
    // Left out, the field's number stands.
    expect(await call(host, 'export_audio')).toMatchObject({ passes: 10 })
    expect(host.log).toEqual(['export 10 passes', 'export 10 passes'])
    for (const passes of [0, 41, 2.5]) {
      expect(await refusal(host, 'export_audio', { passes })).toContain('do not fit export_audio')
    }
  })

  it('has nothing to export from an empty timeline with nothing held', async () => {
    const host = hostThatExports()
    expect(await refusal(host, 'export_audio')).toContain('There is nothing to export')
    expect(host.log).toEqual([])
  })

  it('does not count muted strokes as something to export', async () => {
    const host = hostThatExports()
    await paint(host, { muted: true })
    expect(await refusal(host, 'export_audio')).toContain('There is nothing to export')
    await paint(host, { startSec: 16 })
    expect((await call(host, 'export_audio')).exported).toContain('Saved')
  })

  it('exports held notes and playing chords without a stroke', async () => {
    const held = hostThatExports()
    await call(held, 'set_play_tools', { latch: true })
    await call(held, 'note_on', { notes: [48] })
    expect((await call(held, 'export_audio')).exported).toContain('Saved')

    const chords = hostThatExports()
    await call(chords, 'set_chords', { playing: true })
    expect((await call(chords, 'export_audio')).exported).toContain('Saved')
  })

  it('does not start a second export while one is rendering', async () => {
    const host = hostThatExports()
    await paint(host)
    host.page.exporting = true
    expect(await refusal(host, 'export_audio')).toBe('An export is already rendering.')
    expect(host.log).toEqual([])
  })

  it('fails with the reason when the export failed', async () => {
    const host = createTestHost({ engine })
    await paint(host)
    host.exportAudio = async () => {
      host.page.exportNote = { kind: 'error', text: 'The render ran out of memory.' }
    }
    expect(await refusal(host, 'export_audio')).toBe('The export failed: The render ran out of memory.')
  })

  it('fails when the page wrote nothing', async () => {
    // The test host is asked and leaves no note of a file.
    const host = createTestHost({ engine })
    await paint(host)
    expect(await refusal(host, 'export_audio')).toBe('The export did not finish.')
    expect(host.log).toEqual(['export'])
  })

  it('leaves the timeline as it was', async () => {
    const host = hostThatExports()
    await paint(host)
    const before = host.arrangement.snapshot
    await call(host, 'export_audio')
    expect(host.arrangement.snapshot).toBe(before)
  })
})

describe('set_sing and keep_sung', () => {
  it('reports how Sing stands and what it heard, without changing anything', async () => {
    const host = createTestHost()
    host.page.sing = {
      ...host.page.sing,
      heard: {
        notes: [
          { pitch: 60, name: 'C4', agoSec: 3.214, durationSec: 0.5, loud: 1 },
          { pitch: 64.2, name: 'E4 +20', agoSec: 0.4, durationSec: null, loud: 0.4567 },
        ],
        hits: [{ band: 'low', agoSec: 1.234 }],
        loudness: 0.6123,
        vowel: 0.251,
        formants: { f1: 512.4, f2: 901.7 },
      },
    }
    const result = await call(host, 'set_sing')
    expect(result).toMatchObject({ on: false, mode: 'voice', snap: true, keepVoice: false, keepFrom: 'played', listensTo: 'live input' })
    // A second device playing in is the voice's microphone: Sing listens to that one.
    host.page.input = { ...host.page.input, second: { ...host.page.input.second, on: true, enabled: true } }
    expect((await call(host, 'set_sing')).listensTo).toBe('second input')
    host.page.input = { ...host.page.input, second: { ...host.page.input.second, enabled: false } }
    expect((await call(host, 'set_sing')).listensTo).toBe('live input')
    expect(result.heard).toEqual({
      notes: [
        { note: 60, name: 'C4', agoSec: 3.21, durationSec: 0.5, loud: 1 },
        { note: 64.2, name: 'E4 +20', agoSec: 0.4, sounding: true, loud: 0.46 },
      ],
      hits: [{ sound: 'low', agoSec: 1.23 }],
      loudness: 0.61,
      vowel: 0.25,
      formants: { f1Hz: 512, f2Hz: 902 },
    })
    expect(result.plays).toContain('instrument')
    // How it stands as it comes: pulled all the way into the piece's key, no grid, the loudness half in.
    expect(result).toMatchObject({
      pitch: 'key',
      pull: 1,
      grid: 0,
      hitGrid: 4,
      tight: 1,
      feel: 'even',
      dynamics: 0.5,
      playNotes: true,
      vowelFrom: 'oh',
      vowelTo: 'ah',
      moves: [],
    })
    expect(result.learning).toBeUndefined()
    expect(result.picking).toBeUndefined()
    expect(host.log).toEqual([])
  })

  it('says whether the voice plays the Keys, and what Keep and Record take of the microphone while it does', async () => {
    const host = createTestHost({ engine })
    // Off: nothing plays the Keys, and how the microphone would stand is said all the same.
    expect(await call(host, 'set_sing')).toMatchObject({ on: false, playsKeys: false, microphone: expect.stringContaining('in no take') })
    // The switch Voice in the Play block of the Keys is: Sing on, hearing a voice, its notes playing.
    const playing = await call(host, 'set_sing', { on: true, mode: 'voice', playNotes: true })
    expect(playing).toMatchObject({ on: true, playsKeys: true, keepVoice: false })
    expect(playing.microphone).toBe(
      'in no take while the voice plays the Keys: keep_played keeps the notes the instrument played, and set_recording records them',
    )
    expect(await call(host, 'set_sing', { keepVoice: true })).toMatchObject({
      playsKeys: true,
      microphone: 'kept and recorded as ever, beside the notes',
    })
    // Sung into a second device beside a first: that one is out of the channel, and the first is taken without it.
    host.page.input = { ...host.page.input, second: { ...host.page.input.second, on: true, enabled: true } }
    expect((await call(host, 'set_sing', { keepVoice: false })).microphone).toContain('the first input is kept and recorded without it')
    // As a voice over it is out of the channel whether the voice is asked for or not.
    host.page.input = { ...host.page.input, second: { ...host.page.input.second, voiceOver: true } }
    expect((await call(host, 'set_sing', { keepVoice: true })).microphone).toContain('the first input is kept and recorded without it')
    host.page.input = { ...host.page.input, second: { ...host.page.input.second, enabled: false, voiceOver: false } }
    // No notes, or hits: the voice does not play the Keys, and nothing is said of a microphone that is kept as ever.
    const knobs = await call(host, 'set_sing', { keepVoice: false, playNotes: false })
    expect(knobs).toMatchObject({ on: true, playsKeys: false })
    expect(knobs.microphone).toBeUndefined()
    const hits = await call(host, 'set_sing', { playNotes: true, mode: 'hits' })
    expect(hits).toMatchObject({ on: true, playsKeys: false })
    expect(hits.microphone).toBeUndefined()
    expect(await call(host, 'set_sing', { mode: 'voice', on: false })).toMatchObject({ on: false, playsKeys: false })
  })

  it('sets how much is quantized: what a note is pulled to and how far, and the step it waits for', async () => {
    const host = createTestHost()
    const result = await call(host, 'set_sing', { pitch: 'keys', pull: 0.5, grid: 2, tight: 0.75 })
    expect(result).toMatchObject({ pitch: 'keys', pull: 0.5, grid: 2, tight: 0.75, snap: false })
    expect(result.plays).toBe('the instrument under the keys, each note taken 50% of the way to the nearest key')
    expect((await call(host, 'set_sing', { pitch: 'key' })).plays).toBe(
      "the instrument under the keys, each note taken 50% of the way to the piece's key",
    )
    expect((await call(host, 'set_sing', { pitch: 'free' })).plays).toBe('the instrument under the keys, each note where it was sung')
    // The one switch still works, and the piece's key is what it switches to.
    expect(await call(host, 'set_sing', { snap: true })).toMatchObject({ pitch: 'key', snap: true })
    expect(await call(host, 'set_sing', { snap: false })).toMatchObject({ pitch: 'keys', snap: false })
    // In Hits the grid is the hits' own, and Tight says how far they go to it.
    const hits = await call(host, 'set_sing', { mode: 'hits', hitGrid: 2, tight: 0.5 })
    expect(hits.plays).toBe('slices of the voice, each moved 50% of the way to the nearest step of 0.25 s')
  })

  it('sets the feel, the dynamics, whether notes play and the two vowels', async () => {
    const host = createTestHost()
    const result = await call(host, 'set_sing', { feel: 'steady', dynamics: 1, playNotes: false, vowelFrom: 'oo', vowelTo: 'ee' })
    expect(result).toMatchObject({ feel: 'steady', dynamics: 1, playNotes: false, vowelFrom: 'oo', vowelTo: 'ee' })
    expect(result.plays).toBe('no notes: the voice only moves its knobs')
    expect(await refusal(host, 'set_sing', { feel: 'wild' })).toContain('feel')
    expect(await refusal(host, 'set_sing', { pull: 2 })).toContain('pull')
    expect(await refusal(host, 'set_sing', { grid: 3 })).toContain('grid')
    expect(await refusal(host, 'set_sing', { vowelFrom: 'uh' })).toContain('vowelFrom')
  })

  it('learns the two vowels only while Sing listens for a voice, and stops when told', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'set_sing', { learn: true })).toContain('give on true')
    // What cannot be done is said before anything is changed: Sing is not switched on for a Learn that cannot begin.
    expect(await refusal(host, 'set_sing', { learn: true, on: false })).toContain('switched off')
    expect(await refusal(host, 'set_sing', { learn: true, on: true, mode: 'hits', pull: 0.2 })).toContain('mode "voice"')
    expect(await call(host, 'set_sing')).toMatchObject({ on: false, mode: 'voice', pull: 1 })
    expect(host.log).not.toContain('input on')
    expect(await call(host, 'set_sing', { on: true, learn: true })).toMatchObject({ on: true, learning: 'waiting for the first vowel' })
    expect((await call(host, 'set_sing', { learn: false })).learning).toBeUndefined()
    // A vowel that was learned is said as its two resonances.
    host.page.sing = { ...host.page.sing, vowelFrom: { f1: 402.3, f2: 911.8 } }
    expect((await call(host, 'set_sing')).vowelFrom).toEqual({ learned: true, f1Hz: 402, f2Hz: 912 })
  })

  it('has two different vowels for the ends: one set to the other\'s turns the two round', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_sing')).toMatchObject({ vowelFrom: 'oh', vowelTo: 'ah' })
    expect(await refusal(host, 'set_sing', { vowelFrom: 'ee', vowelTo: 'ee' })).toContain('same vowel')
    expect(await call(host, 'set_sing', { vowelFrom: 'ah' })).toMatchObject({ vowelFrom: 'ah', vowelTo: 'oh' })
    expect(await call(host, 'set_sing', { vowelTo: 'ah' })).toMatchObject({ vowelFrom: 'oh', vowelTo: 'ah' })
    expect(await call(host, 'set_sing', { vowelFrom: 'oo', vowelTo: 'ee' })).toMatchObject({ vowelFrom: 'oo', vowelTo: 'ee' })
  })

  it('sets the mode, the snap and whether the voice is kept, with audio off too', async () => {
    const host = createTestHost()
    const result = await call(host, 'set_sing', { mode: 'hits', snap: false, keepVoice: true })
    expect(result).toMatchObject({ on: false, mode: 'hits', snap: false, keepVoice: true })
    expect(result.plays).toBe('slices of the voice, where they fell')
    expect((await call(host, 'set_sing', { snap: true })).plays).toBe('slices of the voice, each moved to the nearest step of 0.125 s')
  })

  it('switches Sing on by opening the live input, and needs audio for that', async () => {
    expect(await refusal(createTestHost(), 'set_sing', { on: true })).toBe(AUDIO_OFF)
    const host = createTestHost({ engine })
    expect(await call(host, 'set_sing', { on: true })).toMatchObject({ on: true, mode: 'voice' })
    expect(host.log).toContain('input on')
    expect(await call(host, 'set_sing', { on: false })).toMatchObject({ on: false })
  })

  it('fails with the reason when the input cannot be opened', async () => {
    const host = createTestHost({ engine })
    host.page.input = { ...host.page.input, error: 'No microphone was found.' }
    expect(await refusal(host, 'set_sing', { on: true })).toBe(
      'Sing was not switched on: Sing listens to the live input. No microphone was found.',
    )
    expect((await call(host, 'set_sing')).note).toContain('No microphone was found.')
  })

  it('refuses a mode it does not have', async () => {
    expect(await refusal(createTestHost(), 'set_sing', { mode: 'drums' })).toContain('mode')
  })
})

describe('map_voice and unmap_voice', () => {
  const LEVEL = 'strip:synth:level'
  const TONE = 'macro:perform.tone'

  it('gives a fader to the vowel, from where it stands to the top unless a range is said', async () => {
    const host = createTestHost()
    expect((await call(host, 'map_voice', { source: 'vowel' })).moves).toEqual([])
    const result = await call(host, 'map_voice', { source: 'vowel', control: TONE, from: 0.2, to: 0.9 })
    expect(result.moves).toEqual([{ source: 'vowel', control: TONE, name: expect.any(String), from: 0.2, to: 0.9 }])
    // Given again with no range it keeps the one it has; with one end said the other stays.
    expect((await call(host, 'map_voice', { source: 'vowel', control: TONE })).moves[0]).toMatchObject({ from: 0.2, to: 0.9 })
    expect((await call(host, 'map_voice', { source: 'vowel', control: TONE, to: 0.5 })).moves[0]).toMatchObject({ from: 0.2, to: 0.5 })
    // The other way round turns the knob over.
    expect((await call(host, 'map_voice', { source: 'vowel', control: TONE, from: 1, to: 0 })).moves[0]).toMatchObject({ from: 1, to: 0 })
  })

  it('gives each source its own knobs: a source may have several, a knob has one source', async () => {
    const host = createTestHost()
    await call(host, 'map_voice', { source: 'vowel', control: TONE, from: 0, to: 1 })
    await call(host, 'map_voice', { source: 'loudness', control: LEVEL, from: 0.3, to: 0.6 })
    const both = await call(host, 'map_voice', { source: 'loudness', control: 'macro:perform.space', from: 0, to: 1 })
    expect(both.moves.map((move: Row) => [move.source, move.control])).toEqual([
      ['vowel', TONE],
      ['loudness', LEVEL],
      ['loudness', 'macro:perform.space'],
    ])
    // The fader's range is a share of its travel, whatever its own ends are.
    expect(both.moves[1]).toMatchObject({ from: 0.3, to: 0.6 })
    // Given to the other source, a knob leaves the one it had.
    const moved = await call(host, 'map_voice', { source: 'loudness', control: TONE, from: 0, to: 1 })
    expect(moved.moves.filter((move: Row) => move.control === TONE).map((move: Row) => move.source)).toEqual(['loudness'])
    // The keys' and the controllers' maps are their own: nothing of the voice is in them.
    expect((await call(host, 'get_map')).midi).toEqual([])
  })

  it('refuses a button, a control there is none of, and a range with no knob', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'map_voice', { source: 'vowel', control: 'action:perform.reset' })).toContain('button')
    // A switch has two places and no travel between them: a voice would flip it each time it crossed the middle.
    expect(await refusal(host, 'map_voice', { source: 'loudness', control: 'strip:input:mute' })).toContain('switch')
    // The filter comes with a range of its own, and picking has none yet.
    expect(await refusal(host, 'map_voice', { source: 'vowel', filter: true, from: 0.2 })).toContain('range of a knob that is named')
    expect(await refusal(host, 'map_voice', { source: 'vowel', pick: true, to: 0.5 })).toContain('control')
    expect(await refusal(host, 'map_voice', { source: 'vowel', control: 'strip:nope:level' })).toContain('No control')
    expect(await refusal(host, 'map_voice', { source: 'vowel', from: 0.2 })).toContain('control')
    expect(await refusal(host, 'map_voice', { source: 'vowel', control: TONE, pick: true })).toContain('one of the three')
    expect(await refusal(host, 'map_voice', { source: 'loudness', filter: true })).toContain('vowel')
    expect(await refusal(host, 'map_voice', { control: TONE })).toContain('source')
    expect((await call(host, 'set_sing')).moves).toEqual([])
  })

  it('starts Pick a knob for the person, and leaves it; a map mode and the picking put each other away', async () => {
    const host = createTestHost()
    expect((await call(host, 'map_voice', { source: 'loudness', pick: true })).picking).toBe('loudness')
    await call(host, 'set_map_mode', { mode: 'midi' })
    expect((await call(host, 'set_sing')).picking).toBeUndefined()
    await call(host, 'map_voice', { source: 'vowel', pick: true })
    expect((await call(host, 'get_map')).mode).toBe('off')
    expect((await call(host, 'map_voice', { source: 'vowel', pick: false })).picking).toBeUndefined()
    // Hits follows no voice: there is nothing to pick a knob for, though leaving the picking is always done.
    await call(host, 'set_sing', { mode: 'hits' })
    expect(await refusal(host, 'map_voice', { source: 'vowel', pick: true })).toContain('for Voice')
    expect((await call(host, 'map_voice', { source: 'vowel', pick: false })).picking).toBeUndefined()
  })

  it('takes one knob off, every knob of a source, or all of them', async () => {
    const host = createTestHost()
    const give = async () => {
      await call(host, 'map_voice', { source: 'vowel', control: TONE, from: 0, to: 1 })
      await call(host, 'map_voice', { source: 'loudness', control: LEVEL, from: 0, to: 1 })
      await call(host, 'map_voice', { source: 'loudness', control: 'macro:perform.space', from: 0, to: 1 })
    }
    await give()
    expect((await call(host, 'unmap_voice', { control: LEVEL })).moves.map((move: Row) => move.control)).toEqual([TONE, 'macro:perform.space'])
    expect((await call(host, 'unmap_voice', { source: 'loudness' })).moves.map((move: Row) => move.control)).toEqual([TONE])
    await give()
    expect((await call(host, 'unmap_voice')).moves).toEqual([])
    // A knob the voice does not move, or not by that source, is said so.
    await give()
    expect(await refusal(host, 'unmap_voice', { control: 'strip:synth:pan' })).toContain('does not move')
    expect(await refusal(host, 'unmap_voice', { source: 'vowel', control: LEVEL })).toContain('by its vowel')
  })

  it('needs audio for the filter, and says what to do where it cannot be added', async () => {
    expect(await refusal(createTestHost(), 'map_voice', { source: 'vowel', filter: true })).toBe(AUDIO_OFF)
    // A bare engine has no chain to put it on.
    expect(await refusal(createTestHost({ engine }), 'map_voice', { source: 'vowel', filter: true })).toContain('could not be added')
  })

  it('keeps sung notes as the instrument played them, and the voice only when asked', async () => {
    const host = createTestHost({ engine })
    const sections = [
      { from: 'keys' as const, startSec: 4, durationSec: 3, notes: 5, newest: false },
      { from: 'input' as const, startSec: 4, durationSec: 3.2, notes: 0, newest: true },
    ]
    host.page.keep = { ...host.page.keep, heldSec: 6.2, sections }
    const result = await call(host, 'keep_sung')
    expect(result.kept.map((take: Row) => [take.name, take.notes])).toEqual([['Keys 1', 5]])
    expect(result).toMatchObject({ mode: 'voice' })
    expect(host.page.keep.sections.map((section) => section.from)).toEqual(['input'])

    host.page.keep = { ...host.page.keep, heldSec: 6.2, sections }
    await call(host, 'set_sing', { keepVoice: true })
    const both = await call(host, 'keep_sung')
    expect(both.kept.map((take: Row) => take.name)).toEqual(['Keys 2', 'Input 3'])
  })

  it('keeps hits as takes of slices, named after what they are', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_sing', { mode: 'hits' })
    host.page.keep = {
      ...host.page.keep,
      heldSec: 2,
      sections: [{ from: 'input', startSec: 8, durationSec: 2, notes: 0, newest: true }],
    }
    const result = await call(host, 'keep_sung')
    expect(result.kept).toEqual([{ soundId: TAKE, name: 'Hits 1', durationSec: 2, notes: 0, strokes: [] }])
    expect((await call(host, 'list_sounds', { source: 'take' })).total).toBe(1)
  })

  it('is refused with audio off, and says so when nothing was sung', async () => {
    expect(await refusal(createTestHost(), 'keep_sung')).toBe(AUDIO_OFF)
    const host = createTestHost({ engine })
    expect(await refusal(host, 'keep_sung')).toBe('Nothing was sung into notes in the last 32 seconds.')
    await call(host, 'set_sing', { mode: 'hits' })
    expect(await refusal(host, 'keep_sung')).toBe('No hits were heard in the last 32 seconds.')
  })
})
