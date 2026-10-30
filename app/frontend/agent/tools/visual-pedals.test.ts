// The pedal tools: an effect of the piece laid on the picture of its visuals, moved there and taken off. The engine
// is the real one over stand-in devices (see testing-engine.ts), so an effect is found the way the page finds it:
// by its channel and its place in the chain, and kept by the id the piece knows it by.

import { afterEach, describe, expect, it } from 'vitest'

import { PEDAL_FIRST_SIZE, VISUAL_PEDALS_MAX } from '@kieranklaassen/live-mix/visuals'

import type { LiveEngine } from '@/audio/live-engine'

import type { AgentHost } from '../host'
import { runTool } from '../run'
import { createTestHost } from '../testing'
import { createAudioTestHost, standIn } from '../testing-engine'
import { AUDIO_OFF } from './shared'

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

const RAIN = { id: 7, name: 'Rain', url: '/rain.wav' }
const SEA = { id: 8, name: 'Sea', url: '/sea.wav' }

const engines: LiveEngine[] = []

/** A host whose audio runs, with nothing on the master and stand-ins for the effects these tests lay. */
async function audioHost() {
  const made = await createAudioTestHost({ library: [RAIN, SEA], bareMaster: true })
  engines.push(made.engine)
  for (const deviceId of ['tape-echo', 'plate-reverb', 'chorus']) standIn(made.engine, made.context, deviceId)
  return made
}

afterEach(async () => {
  for (const engine of engines.splice(0)) await engine.close()
})

const stored = (host: AgentHost) => host.arrangement.snapshot.visuals.pedals

/** A master with an echo and a plate on it, in that order. */
async function echoAndPlate() {
  const made = await audioHost()
  await ok(made.host, 'add_effect', { channel: 'master', deviceId: 'tape-echo' })
  await ok(made.host, 'add_effect', { channel: 'master', deviceId: 'plate-reverb' })
  return made
}

describe('lay_pedal', () => {
  it('lays an effect at the first free spot of the table, and answers with the pedals as get_visuals has them', async () => {
    const { host } = await echoAndPlate()

    const laid = await ok(host, 'lay_pedal', { channel: 'master', index: 1 })

    expect(laid.pedal).toBe(1)
    expect(laid.pedals).toEqual([
      { pedal: 1, channel: 'master', index: 1, deviceId: 'plate-reverb', name: 'Plate Reverb', x: 0.2, y: 0.7, size: PEDAL_FIRST_SIZE, turn: -2, selected: true },
    ])
    expect((await ok(host, 'get_visuals')).pedals).toEqual(laid.pedals)
    expect(stored(host)).toHaveLength(1)
  })

  it('lays it where it is told, as large and as far turned as it is told', async () => {
    const { host } = await echoAndPlate()

    const { pedals } = await ok(host, 'lay_pedal', { channel: 'master', index: 0, x: 0.5, y: 0.25, size: 0.6, turn: 10 })

    expect(pedals[0]).toMatchObject({ deviceId: 'tape-echo', x: 0.5, y: 0.25, size: 0.6, turn: 10 })
  })

  it('names a sound\'s effect by the sound', async () => {
    const { host } = await audioHost()
    await ok(host, 'add_effect', { channel: 'sound', soundId: SEA.id, deviceId: 'chorus' })

    const { pedals } = await ok(host, 'lay_pedal', { channel: 'sound', soundId: SEA.id, index: 0 })

    expect(pedals[0]).toMatchObject({ pedal: 1, channel: 'sound', soundId: SEA.id, sound: 'Sea', index: 0, deviceId: 'chorus' })
  })

  it('moves the pedal that lies there: what is given changes, the rest stays, and it comes to lie over the others', async () => {
    const { host } = await echoAndPlate()
    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })
    await ok(host, 'lay_pedal', { channel: 'master', index: 1 })

    const moved = await ok(host, 'lay_pedal', { channel: 'master', index: 0, x: 0.9 })

    expect(moved.pedal).toBe(2)
    expect(moved.pedals.map((pedal: Result) => [pedal.deviceId, pedal.x, pedal.y])).toEqual([
      ['plate-reverb', 0.4, 0.7],
      ['tape-echo', 0.9, 0.7],
    ])
  })

  it('is one undo step a call, and the undo takes the pedal off again', async () => {
    const { host } = await echoAndPlate()
    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })
    await ok(host, 'lay_pedal', { channel: 'master', index: 0, x: 0.5, turn: 5 })

    await ok(host, 'undo')
    expect(stored(host)).toMatchObject([{ x: 0.2, turn: -2 }])
    await ok(host, 'undo')
    expect(stored(host)).toEqual([])
  })

  it('only picks a pedal that lies there when nothing else is given: no write, and no step', async () => {
    const { host } = await echoAndPlate()
    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })
    await ok(host, 'lay_pedal', { channel: 'master', index: 1 })
    const before = host.arrangement.snapshot.visuals

    const picked = await ok(host, 'lay_pedal', { channel: 'master', index: 0 })

    expect(host.arrangement.snapshot.visuals).toBe(before)
    expect(picked.pedal).toBe(1)
    expect(picked.pedals.map((pedal: Result) => pedal.selected ?? false)).toEqual([true, false])
  })

  it('takes the pedal of an effect that went from the piece off when a new one is laid', async () => {
    const { host } = await echoAndPlate()
    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })
    await ok(host, 'remove_effect', { channel: 'master', index: 0 })
    // It is kept while nothing new is laid, so that an undo of the removal shows it again.
    expect((await ok(host, 'get_visuals')).pedals).toEqual([{ pedal: 1, gone: true, x: 0.2, y: 0.7, size: PEDAL_FIRST_SIZE, turn: -2 }])

    const { pedals } = await ok(host, 'lay_pedal', { channel: 'master', index: 0 })

    expect(pedals.map((pedal: Result) => pedal.deviceId)).toEqual(['plate-reverb'])
    expect(stored(host)).toHaveLength(1)
  })

  it('does not come to lie on a new effect of the kind that left: the new one takes another id, and an undo brings the old one back with its pedal', async () => {
    const { host, engine } = await echoAndPlate()
    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })
    const [left] = engine.effectDeviceIds('master')
    await ok(host, 'remove_effect', { channel: 'master', index: 0 })

    await ok(host, 'add_effect', { channel: 'master', deviceId: 'tape-echo' })

    // The plate, then the new echo: under an id of its own, with no pedal on it.
    expect(engine.effectIds('master')).toEqual(['plate-reverb', 'tape-echo'])
    expect(engine.effectDeviceIds('master')).not.toContain(left)
    expect((await ok(host, 'get_visuals')).pedals).toEqual([{ pedal: 1, gone: true, x: 0.2, y: 0.7, size: PEDAL_FIRST_SIZE, turn: -2 }])

    // Back past the new echo and the removal: the echo that was laid is there again, and so is its pedal.
    await ok(host, 'undo', { steps: 2 })
    await engine.whenRendered()
    expect(engine.effectDeviceIds('master')).toEqual([left, expect.any(String)])
    expect((await ok(host, 'get_visuals')).pedals.map((pedal: Result) => [pedal.deviceId, pedal.index, pedal.gone ?? false])).toEqual([['tape-echo', 0, false]])
  })

  it('follows an effect that is moved along its chain', async () => {
    const { host } = await echoAndPlate()
    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })

    await ok(host, 'move_effect', { channel: 'master', index: 0, toIndex: 1 })

    expect((await ok(host, 'get_visuals')).pedals[0]).toMatchObject({ deviceId: 'tape-echo', index: 1 })
  })

  it('refuses a ninth pedal, and says how to make room', async () => {
    const { host } = await audioHost()
    for (let index = 0; index <= VISUAL_PEDALS_MAX; index++) await ok(host, 'add_effect', { channel: 'master', deviceId: index % 2 ? 'chorus' : 'tape-echo' })
    for (let index = 0; index < VISUAL_PEDALS_MAX; index++) await ok(host, 'lay_pedal', { channel: 'master', index })

    expect(await refused(host, 'lay_pedal', { channel: 'master', index: VISUAL_PEDALS_MAX })).toBe(
      `The picture holds ${VISUAL_PEDALS_MAX} pedals and has them: lift_pedal takes one off.`,
    )
    expect(stored(host)).toHaveLength(VISUAL_PEDALS_MAX)
  })

  it('refuses an effect there is not, a channel with none, and a sound channel with no sound', async () => {
    const { host } = await echoAndPlate()

    expect(await refused(host, 'lay_pedal', { channel: 'master', index: 2 })).toBe('There is no effect 2: the chain has 2 (0 to 1; get_channel lists them).')
    expect(await refused(host, 'lay_pedal', { channel: 'instrument', index: 0 })).toBe(
      'That channel has no effects: add_effect puts one on it, and get_channel lists the ones there are.',
    )
    expect(await refused(host, 'lay_pedal', { channel: 'sound', soundId: RAIN.id, index: 0 })).toBe(
      '"Rain" has no effects: add_effect puts one on it, and get_channel lists the ones there are.',
    )
    expect(await refused(host, 'lay_pedal', { channel: 'sound', index: 0 })).toBe('The "sound" channel needs a soundId: which sound\'s strokes?')
    expect(stored(host)).toEqual([])
  })

  it('gives no track to a sound that was only asked about', async () => {
    const { host, engine } = await audioHost()

    await refused(host, 'lay_pedal', { channel: 'sound', soundId: RAIN.id, index: 0 })

    expect(engine.brushTrack(RAIN.id)).toBeNull()
  })

  it('refuses a place off the picture, a size and a turn past their ends', async () => {
    const { host } = await echoAndPlate()

    expect(await refused(host, 'lay_pedal', { channel: 'master', index: 0, x: 1.2 })).toContain('x')
    expect(await refused(host, 'lay_pedal', { channel: 'master', index: 0, size: 2 })).toContain('size')
    expect(await refused(host, 'lay_pedal', { channel: 'master', index: 0, turn: 90 })).toContain('turn')
  })

  it('needs the audio: an effect is found in the engine', async () => {
    expect(await refused(createTestHost(), 'lay_pedal', { channel: 'master', index: 0 })).toBe(AUDIO_OFF)
  })
})

describe('lift_pedal', () => {
  it('takes one pedal off by its number, and the ones after it count one lower', async () => {
    const { host } = await echoAndPlate()
    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })
    await ok(host, 'lay_pedal', { channel: 'master', index: 1 })

    const { pedals } = await ok(host, 'lift_pedal', { pedal: 1 })

    expect(pedals.map((pedal: Result) => [pedal.pedal, pedal.deviceId])).toEqual([[1, 'plate-reverb']])
    // The effect itself stays on its channel.
    expect((await ok(host, 'get_channel', { channel: 'master' })).effects).toHaveLength(2)
  })

  it('lets go of the pedal that was picked when it is the one taken off', async () => {
    const { host } = await echoAndPlate()
    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })
    await ok(host, 'lay_pedal', { channel: 'master', index: 1 })

    await ok(host, 'lift_pedal', { pedal: 2 })

    expect(host.state().visuals.pedal).toBeNull()
  })

  it('takes all of them off in one step, which an undo brings back', async () => {
    const { host } = await echoAndPlate()
    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })
    await ok(host, 'lay_pedal', { channel: 'master', index: 1 })

    expect((await ok(host, 'lift_pedal', { all: true })).pedals).toEqual([])
    await ok(host, 'undo')
    expect(stored(host)).toHaveLength(2)
  })

  it('takes off one whose effect went from the piece', async () => {
    const { host } = await echoAndPlate()
    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })
    await ok(host, 'remove_effect', { channel: 'master', index: 0 })

    expect((await ok(host, 'lift_pedal', { pedal: 1 })).pedals).toEqual([])
  })

  it('refuses a number no pedal has, both of pedal and all, and neither', async () => {
    const { host } = await echoAndPlate()

    expect(await refused(host, 'lift_pedal', { pedal: 1 })).toBe('No pedal lies on the picture: lay_pedal lays one.')
    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })
    expect(await refused(host, 'lift_pedal', { pedal: 2 })).toBe('There is no pedal 2: one pedal lies on the picture (get_visuals).')
    await ok(host, 'lay_pedal', { channel: 'master', index: 1 })
    expect(await refused(host, 'lift_pedal', { pedal: 3 })).toBe('There is no pedal 3: pedals 1 to 2 lie on the picture (get_visuals).')
    expect(await refused(host, 'lift_pedal', { pedal: 1, all: true })).toBe('Give pedal or all, not both.')
    expect(await refused(host, 'lift_pedal')).toBe('Say which pedal to take off (pedal, its number in get_visuals), or all: true.')
  })

  it('works on the piece with no audio: all of them, and one by its number', async () => {
    const host = createTestHost()

    expect((await ok(host, 'lift_pedal', { all: true })).pedals).toEqual([])
  })
})

describe('the pedals among the visuals', () => {
  it('are counted in the line of get_state once one lies on the picture', async () => {
    const { host } = await echoAndPlate()
    expect((await ok(host, 'get_state')).visuals).toBeUndefined()

    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })

    expect((await ok(host, 'get_state')).visuals).toMatchObject({ count: 0, pedals: 1 })
  })

  it('stay when every visual is removed', async () => {
    const { host } = await echoAndPlate()
    await ok(host, 'add_visual', { kind: 'table' })
    await ok(host, 'lay_pedal', { channel: 'master', index: 0 })

    const { visuals, pedals } = await ok(host, 'remove_visual', { all: true })

    expect(visuals).toEqual([])
    expect(pedals).toHaveLength(1)
  })
})
