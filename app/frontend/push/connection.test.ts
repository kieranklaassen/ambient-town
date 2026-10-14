// The connection against a stand-in Push: found among the MIDI ports, opened,
// lit and drawn from the page, its display taken over USB, let go of when the
// cable is pulled and taken up again when it is back. No real Push ran this.

import { afterEach, describe, expect, it } from 'vitest'

import { memoryStorage } from '@/agent/testing'

import { NO_PUSH_FOUND, PUSH_STORAGE_KEY } from './connection'
import { createConnectionRig, type ConnectionRig } from './testing'

const open: ConnectionRig[] = []

async function rig(options: Parameters<typeof createConnectionRig>[0] = {}): Promise<ConnectionRig> {
  const made = await createConnectionRig(options)
  open.push(made)
  return made
}

/** Lets what was started by an event (a release, a reconnect) run to its end. */
const settle = () => new Promise<void>((resolve) => setTimeout(resolve, 60))

afterEach(async () => {
  for (const made of open.splice(0)) {
    await made.connection.dispose()
    expect(made.push.errors).toEqual([])
    await made.engine.close()
  }
})

describe('connecting a Push', () => {
  it('finds it among the MIDI ports, opens it and lights it from the page', async () => {
    const { connection, push, asked, storage } = await rig()
    expect(connection.status()).toMatchObject({ midi: 'off', model: null, midiSupported: true, usbSupported: true })
    await connection.connect()
    expect(asked).toEqual([{ sysex: true }])
    expect(connection.status()).toMatchObject({ midi: 'on', model: 3, port: 'live', ownColors: true, error: null })
    // The bottom-left pad is the root of the key, lit; the Play button is lit too.
    expect(push.pad(0, 0).color).not.toBe(0)
    expect(push.button('play').color).not.toBe(0)
    expect(connection.screen?.title).toContain('Keys')
    expect(JSON.parse(storage.data.get(PUSH_STORAGE_KEY)!)).toMatchObject({ wanted: true })
  })

  it('says so when there is no Push, and takes it up when it is plugged in', async () => {
    const { connection, push } = await rig({ plugged: false })
    await connection.connect()
    expect(connection.status()).toMatchObject({ midi: 'off', error: NO_PUSH_FOUND })
    push.plug()
    await settle()
    expect(connection.status()).toMatchObject({ midi: 'on', model: 3, error: null })
  })

  it('plays without sysex when the browser refuses it, in the device\'s own colours', async () => {
    const { connection, asked, host, push } = await rig({ refuseSysex: true, push: { sysex: false } })
    await connection.connect()
    expect(asked).toEqual([{ sysex: true }, { sysex: false }])
    expect(connection.status()).toMatchObject({ midi: 'on', ownColors: false })
    // The pads play all the same: with the latch on, a tap stays.
    host.noteRouter.latch = true
    push.tapPad(0, 0)
    expect(host.noteRouter.latched).toEqual([36])
  })

  it('lets go when the cable is pulled and comes back with it', async () => {
    const { connection, push } = await rig()
    await connection.connect()
    push.unplug()
    await settle()
    expect(connection.status().midi).toBe('off')
    expect(connection.status().error).toMatch(/unplugged/)
    expect(connection.screen).toBeNull()
    push.plug()
    await settle()
    expect(connection.status()).toMatchObject({ midi: 'on', error: null })
    expect(push.pad(0, 0).color).not.toBe(0)
  })

  it('says it was unplugged when the cable comes out while it is being opened, and takes it up when it is back', async () => {
    const { connection, push } = await rig({ replyTimeoutMs: 20 })
    // Connected once before, so the second time its ports are found at once.
    await connection.connect()
    await connection.disconnect()
    const connecting = connection.connect()
    expect(connection.status().midi).toBe('connecting')
    push.unplug()
    await connecting
    expect(connection.status()).toMatchObject({ midi: 'off', model: null, port: null })
    expect(connection.status().error).toMatch(/unplugged/)
    expect(connection.screen).toBeNull()
    push.plug()
    await settle()
    expect(connection.status()).toMatchObject({ midi: 'on', model: 3, error: null })
    expect(push.pad(0, 0).color).not.toBe(0)
  })

  it('is lit when it is let go of and connected again while it is still being opened', async () => {
    const { connection, push } = await rig()
    // Connected once before, so its ports are found at once.
    await connection.connect()
    await connection.disconnect()
    const first = connection.connect()
    expect(connection.status().midi).toBe('connecting')
    await connection.disconnect()
    // Connected again before the first opening has ended: that one still has its device to close, on the same ports.
    const second = connection.connect()
    expect(connection.status().midi).toBe('connecting')
    await first
    await second
    expect(connection.status()).toMatchObject({ midi: 'on', model: 3, error: null })
    // The device answered this connection, and what it lit is still lit.
    expect(push.pad(0, 0).color).not.toBe(0)
    expect(push.button('play').color).not.toBe(0)
  })

  it('does not take up the ports that are still there while the cable is coming out', async () => {
    const { connection, push, asked } = await rig()
    await connection.connect()
    expect(connection.status().port).toBe('live')
    // A browser says one port at a time that it has gone, in no promised order: here the two the device was on
    // go first, and for a moment the other two are still listed as there.
    const access = push.midiAccess()
    const [liveIn, userIn] = [...access.inputs.values()]
    const [liveOut, userOut] = [...access.outputs.values()]
    const listeners = (push as unknown as { stateListeners: Set<(event: unknown) => void> }).stateListeners
    for (const port of [liveIn, liveOut, userIn, userOut]) {
      ;(port as { state: string }).state = 'disconnected'
      for (const listener of [...listeners]) listener({ port })
    }
    await settle()
    expect(connection.status()).toMatchObject({ midi: 'off', model: null })
    expect(connection.status().error).toMatch(/unplugged/)
    expect(asked).toHaveLength(1)
    // Back in, it is taken up afresh, on the port it had.
    push.plug()
    await settle()
    expect(connection.status()).toMatchObject({ midi: 'on', port: 'live', error: null })
    expect(push.pad(0, 0).color).not.toBe(0)
  })

  it('lets go of a Push that failed while it was taken up, so the next try has it to itself', async () => {
    const { connection, push, host } = await rig()
    const state = host.state
    host.state = () => {
      throw new Error('the page is not ready')
    }
    await connection.connect()
    expect(connection.status()).toMatchObject({ midi: 'off', model: null })
    expect(connection.status().error).toMatch(/did not connect: the page is not ready/)
    expect(connection.screen).toBeNull()
    // Closed like any other: the device has its own pressure mode back.
    expect(push.aftertouchMode).toBe('channel')
    host.state = state
    await connection.connect()
    expect(connection.status()).toMatchObject({ midi: 'on', error: null })
    expect(push.aftertouchMode).toBe('poly')
    expect(push.pad(0, 0).color).not.toBe(0)
  })

  it('darkens the device and stays away once disconnected', async () => {
    const { connection, push, storage } = await rig()
    await connection.connect()
    await connection.disconnect()
    expect(connection.status()).toMatchObject({ midi: 'off', model: null, error: null })
    expect(push.pad(0, 0).color).toBe(0)
    expect(JSON.parse(storage.data.get(PUSH_STORAGE_KEY)!)).toMatchObject({ wanted: false })
    push.unplug()
    push.plug()
    await settle()
    expect(connection.status().midi).toBe('off')
  })
})

describe('coming back to the page', () => {
  it('takes the Push up again when the browser still allows MIDI', async () => {
    const storage = memoryStorage()
    const first = await rig({ storage })
    await first.connection.connect()
    first.connection.set({ pads: 'chords', page: 'chords', octave: 4 })
    await first.connection.dispose()

    const second = await rig({ storage })
    expect(second.connection.status().settings).toMatchObject({ pads: 'chords', page: 'chords', octave: 4 })
    await second.connection.resume()
    expect(second.connection.status().midi).toBe('on')
    expect(second.connection.screen?.title).toContain('Chords')
  })

  it('does not ask for MIDI by itself', async () => {
    const storage = memoryStorage()
    const first = await rig({ storage })
    await first.connection.connect()
    await first.connection.dispose()

    const second = await rig({ storage, allowed: false })
    await second.connection.resume()
    expect(second.asked).toEqual([])
    expect(second.connection.status().midi).toBe('off')
  })

  it('is not taken up for a page that left while the browser was asked whether MIDI is allowed', async () => {
    const storage = memoryStorage()
    const first = await rig({ storage })
    await first.connection.connect()
    await first.connection.dispose()

    const second = await rig({ storage })
    // The page opens and is left again before the browser has answered.
    const resuming = second.connection.resume()
    await second.connection.dispose()
    await resuming
    expect(second.asked).toEqual([])
    expect(second.connection.status().midi).toBe('off')
    expect(second.push.pad(0, 0).color).toBe(0)
    // Shown again, it is taken up.
    await second.connection.resume()
    expect(second.connection.status().midi).toBe('on')
  })

  it('leaves a Push alone that was never connected or was disconnected', async () => {
    const { connection, asked } = await rig()
    await connection.resume()
    expect(asked).toEqual([])
  })
})

describe('the display', () => {
  it('is taken by a click and gets a picture, then only pictures that changed', async () => {
    const { connection, push, tick, texts, host } = await rig()
    await connection.connect()
    // Not allowed yet: nothing is taken without the person.
    expect(connection.status().screen).toBe('off')
    await connection.connectScreen(true)
    expect(connection.status()).toMatchObject({ screen: 'on', screenError: null })
    tick()
    await settle()
    expect(push.frames).toBe(1)
    expect(texts().some((text) => text.startsWith('C Major'))).toBe(true)
    tick()
    tick()
    await settle()
    expect(push.frames).toBe(1)
    host.setScale({ ...host.arrangement.snapshot.key, root: 2 })
    tick()
    await settle()
    expect(push.frames).toBe(2)
  })

  it('comes by itself once the browser knows the device', async () => {
    const storage = memoryStorage()
    const first = await rig({ storage })
    await first.connection.connect()
    await first.connection.connectScreen(true)
    await first.connection.disconnect()
    expect(first.connection.status().screen).toBe('off')
    await first.connection.connect()
    expect(first.connection.status().screen).toBe('on')
  })

  it('stays off when it is switched off while it is still being taken', async () => {
    const { connection, push, tick } = await rig()
    await connection.connect()
    const taking = connection.connectScreen(true)
    expect(connection.status().screen).toBe('connecting')
    await connection.disconnectScreen()
    expect(connection.status().screen).toBe('off')
    await taking
    expect(connection.status()).toMatchObject({ screen: 'off', screenError: null })
    // And nothing is sent to it.
    tick()
    await settle()
    expect(push.frames).toBe(0)
  })

  it('is on, and drawn, when it is switched off and on again while it is still being taken', async () => {
    const { connection, push, tick } = await rig()
    await connection.connect()
    const first = connection.connectScreen(true)
    await connection.disconnectScreen()
    // On again before the first taking has ended: that one still has the device to let go of.
    const second = connection.connectScreen(true)
    expect(connection.status().screen).toBe('connecting')
    await first
    await second
    expect(connection.status()).toMatchObject({ screen: 'on', screenError: null })
    // It is the display's still: a frame goes to it.
    tick()
    await settle()
    expect(connection.status()).toMatchObject({ screen: 'on', screenError: null })
    expect(push.frames).toBe(1)
  })

  it('says another program holds it when one does', async () => {
    const { connection } = await rig({ push: { displayBusy: true } })
    await connection.connect()
    await connection.connectScreen(true)
    expect(connection.status().screen).toBe('off')
    expect(connection.status().screenError).toMatch(/Quit the Push's own software/)
  })

  it('is left out where there is no WebUSB', async () => {
    const { connection } = await rig({ usb: false })
    await connection.connect()
    expect(connection.status()).toMatchObject({ midi: 'on', usbSupported: false, screen: 'off' })
    await connection.connectScreen(true)
    expect(connection.status().screen).toBe('off')
  })
})

describe('settings', () => {
  it('are kept without a Push and reach the script when one connects', async () => {
    const { connection, push, storage } = await rig()
    connection.set({ layout: 'chromatic', octave: 99 })
    expect(connection.status().settings).toMatchObject({ layout: 'chromatic', octave: 7 })
    expect(JSON.parse(storage.data.get(PUSH_STORAGE_KEY)!).settings).toMatchObject({ layout: 'chromatic' })
    await connection.connect()
    push.tap('layout')
    expect(connection.status().settings.layout).toBe('in-key')
  })
})

describe('leaving the page', () => {
  it('gives the device back its colours before anything is waited for', async () => {
    const { connection, push } = await rig()
    await connection.connect()
    await connection.connectScreen(true)
    expect(push.pad(0, 0).color).not.toBe(0)
    // Not awaited: a closing tab runs no more than this.
    void connection.dispose()
    expect(push.pad(0, 0).color).toBe(0)
    expect(push.aftertouchMode).toBe('channel')
    expect(connection.status().midi).toBe('off')
  })

  it('works before audio has started: the device is lit and the pads wait', async () => {
    const { connection, push, host } = await rig()
    // The page as it is while the engine is still being built.
    const engine = host.engine
    host.engine = () => null
    await connection.connect()
    expect(connection.status().midi).toBe('on')
    expect(connection.screen?.title).toBeTruthy()
    push.tapPad(0, 0)
    push.turn('track1', 8)
    push.tap('mix')
    push.tap('device')
    host.engine = engine
  })
})
