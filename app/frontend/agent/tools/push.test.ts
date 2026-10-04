// The Push tools on a stand-in Push: an agent connects it, reads what its
// display shows, and sets what its pads and encoders are.

import { afterEach, describe, expect, it } from 'vitest'

import { createSampleRegion } from '@/pages/live/timeline-model'
import { PUSH_LED_COLORS } from '@/push/colors'
import { NO_PUSH_FOUND } from '@/push/connection'
import { createConnectionRig, type ConnectionRig } from '@/push/testing'

import type { AgentHost } from '../host'
import { runTool } from '../run'
import { createTestHost } from '../testing'

// A tool's result is plain JSON; a test reads into it where it asserts.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Result = Record<string, any>

async function ok(host: AgentHost, name: string, args: unknown = {}): Promise<Result> {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Result
}

async function refused(host: AgentHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused: ${JSON.stringify(outcome.result)}`)
  return outcome.error
}

const rigs: ConnectionRig[] = []

async function rig(options: Parameters<typeof createConnectionRig>[0] = {}): Promise<ConnectionRig> {
  const made = await createConnectionRig(options)
  rigs.push(made)
  return made
}

afterEach(async () => {
  for (const made of rigs.splice(0)) {
    await made.connection.dispose()
    expect(made.push.errors).toEqual([])
    await made.engine.close()
  }
})

describe('get_push', () => {
  it('says what there is before a Push is connected', async () => {
    const { host } = await rig()
    expect(await ok(host, 'get_push')).toEqual({
      supported: { midi: true, screen: true },
      connected: false,
      model: null,
      screen: false,
      ownPadColours: null,
      error: null,
      screenError: null,
      pads: 'notes',
      page: 'device',
      layout: 'in-key',
      octave: 2,
      accent: false,
      beatLight: false,
      display: null,
      buttons: [],
    })
  })

  it('says a page without MIDI cannot have one', async () => {
    // The plain test host is a page under Node: no Web MIDI, no WebUSB.
    const host = createTestHost()
    expect((await ok(host, 'get_push')).supported).toEqual({ midi: false, screen: false })
    expect(await refused(host, 'set_push', { connected: true })).toMatch(/no Web MIDI/)
  })

  it('reads the display as the page stands, without waiting for the next frame', async () => {
    const { host } = await rig()
    await ok(host, 'set_push', { connected: true })
    host.setControl('synth.level', 0.5)
    const { display } = await ok(host, 'get_push')
    expect(display.title).toBe('Keys · Sine')
    expect(display.upperButtons.slice(0, 2)).toEqual(['Sine', 'Out'])
    expect(display.lowerButtons.slice(0, 4)).toEqual(['Keys', 'Strokes', 'Mic', 'Master'])
    // Out is the second device of the Keys channel: its level is the one just set.
    await ok(host, 'set_push', { page: 'mix' })
    expect((await ok(host, 'get_push')).display.title).toMatch(/^Mix/)
  })
})

describe('set_push', () => {
  it('connects the Push and lets go of it', async () => {
    const { host, push } = await rig()
    const connected = await ok(host, 'set_push', { connected: true })
    expect(connected).toMatchObject({ connected: true, model: 'Push 3', screen: false, ownPadColours: true })
    expect(push.pad(0, 0).rgb).toEqual(PUSH_LED_COLORS.root)
    const gone = await ok(host, 'set_push', { connected: false })
    expect(gone).toMatchObject({ connected: false, model: null, display: null })
    expect(push.pad(0, 0).color).toBe(0)
  })

  it('waits for a connection that is already under way, and answers with how it ended', async () => {
    const { host, connection } = await rig()
    // The person presses Connect, or the page takes the Push up again as it opens, and an agent asks in the same moment.
    const connecting = connection.connect()
    expect(connection.status().midi).toBe('connecting')
    expect(await ok(host, 'set_push', { connected: true })).toMatchObject({ connected: true, model: 'Push 3' })
    await connecting
  })

  it('waits for a screen that is already being taken', async () => {
    const { host, connection } = await rig()
    await ok(host, 'set_push', { connected: true })
    // The person's click, once; then the display is let go of and taken again.
    await connection.connectScreen(true)
    await connection.disconnectScreen()
    const taking = connection.connectScreen(false)
    expect(connection.status().screen).toBe('connecting')
    expect((await ok(host, 'set_push', { screen: true })).screen).toBe(true)
    await taking
  })

  it('says so when no Push is plugged in', async () => {
    const { host } = await rig({ plugged: false })
    expect(await refused(host, 'set_push', { connected: true })).toBe(NO_PUSH_FOUND)
  })

  it('sets pads, page, layout, octave and accent, connected or not', async () => {
    const { host, push } = await rig()
    expect(await ok(host, 'set_push', { layout: 'chromatic', octave: 3 })).toMatchObject({
      connected: false,
      layout: 'chromatic',
      octave: 3,
    })
    const set = await ok(host, 'set_push', { connected: true, pads: 'chords', page: 'chords', accent: true })
    expect(set).toMatchObject({ connected: true, pads: 'chords', page: 'chords', layout: 'chromatic', octave: 3, accent: true })
    expect(set.display.title).toMatch(/^Chords/)
    // The device shows it: Note and Accent are lit.
    expect(push.button('note').color).toBe(127)
    expect(push.button('accent').color).toBe(127)
  })

  it('puts the paint field on the pads and shows any page of the display', async () => {
    const { host, push } = await rig()
    const set = await ok(host, 'set_push', { connected: true, pads: 'field', page: 'piece', beat: true })
    expect(set).toMatchObject({ pads: 'field', page: 'piece', beatLight: true })
    expect(set.display.title).toMatch(/^Piece · 120 bpm · 16 bars/)
    expect(set.display.encoders[0]).toEqual({ name: 'Tempo', value: '120 bpm' })
    expect(push.button('session').color).toBe(127)
    // The field is empty and the playhead at the start: no pad is lit.
    expect(push.pad(0, 0).color).toBe(0)
    for (const page of ['stroke', 'perform', 'browse', 'setup', 'sets', 'export'] as const) {
      const shown = await ok(host, 'set_push', { page })
      expect(shown.page).toBe(page)
      expect(shown.display.title.length).toBeGreaterThan(0)
    }
    // A list shows its rows where the encoders' values are.
    const browse = await ok(host, 'set_push', { page: 'browse' })
    expect(browse.display.title).toMatch(/^Sounds · Factory/)
    expect(browse.display.encoders[0].value.length).toBeGreaterThan(0)
  })

  it('lays the performance out on the pads and the display, and shows there what an agent performs', async () => {
    const { host, push } = await rig()
    const rain = createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 0, durationSec: 8, row: 0, rows: 2 })
    host.ensureSound(rain.sampleId, rain.name, rain.url)
    host.arrangement.commit([rain], 'Paint stroke')
    await ok(host, 'capture_scene', { name: 'Dawn' })
    await ok(host, 'reset_performance')
    const set = await ok(host, 'set_push', { connected: true, pads: 'perform', page: 'perform' })
    expect(set).toMatchObject({ pads: 'perform', page: 'perform' })
    expect(set.display.title).toBe('Perform · As composed')
    expect(set.display.upperButtons.slice(0, 6)).toEqual(['Dials', 'Sounds', 'Follow', 'Capture', 'Update', 'Reset'])
    expect(set.display.lowerButtons.slice(0, 3)).toEqual(['Rain', 'Keys', ''])
    expect(set.display.encoders.slice(0, 3)).toEqual([
      { name: 'Energy', value: '100 %' },
      { name: 'Space', value: '50 %' },
      { name: 'Tone', value: '50 %' },
    ])
    // The scene is on the far row with the rain in, and Session is lit.
    expect(push.pad(7, 0).rgb).toEqual(PUSH_LED_COLORS.brush1)
    expect(push.button('session').color).toBe(127)
    expect(set.buttons.find((button: Result) => button.name === 'Scene 1').does).toMatch(/^Goes to scene 1, Dawn, on the next bar/)
    expect(set.buttons.find((button: Result) => button.name === 'Scene 8')).toMatchObject({ lit: false })
    // What the agent performs with its own tools is what the device shows.
    await ok(host, 'go_to_scene', { scene: 'Dawn' })
    const { display, buttons } = await ok(host, 'get_push')
    expect(display.title).toBe('Perform · Dawn')
    expect(buttons.find((button: Result) => button.name === 'Scene 8')).toMatchObject({ lit: true })
    expect(push.button('scene1').rgb).toEqual(PUSH_LED_COLORS.play)
  })

  it('dims the lights of the device', async () => {
    const { host, push, tick } = await rig()
    await ok(host, 'set_push', { connected: true })
    const full = push.ledBrightness
    await ok(host, 'set_push', { ledBrightness: 0.3, displayBrightness: 0.5 })
    tick()
    expect(full).toBe(127)
    expect(push.ledBrightness).toBe(38)
    expect(push.displayBrightness).toBe(128)
    expect(await refused(host, 'set_push', { ledBrightness: 4 })).toMatch(/ledBrightness/)
  })

  it('reads what every button of the device does as the page stands, and whether it is lit', async () => {
    const { host } = await rig()
    const { buttons } = await ok(host, 'set_push', { connected: true })
    const play = buttons.find((button: Result) => button.name === 'Play')
    expect(play).toEqual({
      name: 'Play',
      does: 'Plays and stops. With Shift, pauses and goes on from where it is',
      lit: true,
    })
    // A Push 3: its own buttons are among them, and each says something.
    expect(buttons.map((button: Result) => button.name)).toEqual(
      expect.arrayContaining(['Capture', 'Sets', 'Save', 'Learn', 'Lock', 'Jog press', 'Scene 8', 'Upper 1']),
    )
    expect(buttons.every((button: Result) => button.does.length > 12)).toBe(true)
    // Nothing is selected: Quantize has nothing to move, and its light is off.
    expect(buttons.find((button: Result) => button.name === 'Quantize').lit).toBe(false)
    // What a button does follows the page: with the field on the pads the Octave buttons move a stroke.
    const field = await ok(host, 'set_push', { pads: 'field' })
    expect(field.buttons.find((button: Result) => button.name === 'Octave up').does).toBe(
      'Moves the selected stroke a row nearer the front of the room',
    )
  })

  it('takes the screen only once the person has allowed the device', async () => {
    const { host, connection } = await rig()
    expect(await refused(host, 'set_push', { screen: true })).toMatch(/Connect the Push first/)
    await ok(host, 'set_push', { connected: true })
    expect(await refused(host, 'set_push', { screen: true })).toMatch(/clicks Connect screen/)
    // The person's click, once.
    await connection.connectScreen(true)
    expect((await ok(host, 'set_push', { screen: false })).screen).toBe(false)
    expect((await ok(host, 'set_push', { screen: true })).screen).toBe(true)
  })

  it('wants something to set, and only values there are', async () => {
    const { host } = await rig()
    expect(await refused(host, 'set_push', {})).toMatch(/Give connected, screen, pads/)
    expect(await refused(host, 'set_push', { page: 'clips' })).toMatch(/page/)
    expect(await refused(host, 'set_push', { octave: 12 })).toMatch(/octave/)
  })
})
