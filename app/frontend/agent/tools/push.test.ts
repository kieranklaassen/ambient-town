// The Push tools on a stand-in Push: an agent connects it, reads what its
// display shows, and sets what its pads and encoders are.

import { afterEach, describe, expect, it } from 'vitest'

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
      display: null,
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
    // The device shows it: Session and Accent are lit.
    expect(push.button('session').color).not.toBe(0)
    expect(push.button('accent').color).not.toBe(0)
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
