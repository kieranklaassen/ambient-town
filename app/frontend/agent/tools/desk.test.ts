// The desk tool: the mix put on a desk and taken off it, its amount and its
// hiss, the desk before held against it, and one channel off it alone. Each
// is an edit of the arrangement, read from the document the real engine
// follows.

import { afterEach, describe, expect, it, vi } from 'vitest'

import { MASTER_OWNER } from '@kieranklaassen/live-mix'

import { SYNTH_TRACK } from '@/audio/arrangement-score'
import { desksHere } from '@/audio/desks'
import { laidDesk } from '@/audio/desk-strip'
import { brushTrackName, type LiveEngine } from '@/audio/live-engine'

import type { AgentHost } from '../host'
import { runTool } from '../run'
import { createTestHost } from '../testing'
import { createAudioTestHost, standIn } from '../testing-engine'
import { DIRECT_TOOLS } from '../window-tools'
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
const [FIRST, SECOND] = desksHere()

const engines: LiveEngine[] = []

/** A town with two sounds painted, and stand-ins for every desk the engine has. */
async function painted() {
  const town = await createAudioTestHost({ library: [RAIN, SEA], bareMaster: true })
  engines.push(town.engine)
  for (const desk of desksHere()) standIn(town.engine, town.context, desk)
  for (const sound of [RAIN, SEA]) {
    await ok(town.host, 'add_strokes', { strokes: [{ soundId: sound.id, startSec: 0, row: 3 }] })
  }
  return town
}

afterEach(async () => {
  vi.restoreAllMocks()
  for (const engine of engines.splice(0)) await engine.close()
})

describe('set_desk', () => {
  it('is found and run with use_tool, and is not sent to the model with every message', async () => {
    expect(DIRECT_TOOLS).not.toContain('set_desk')
    const { matches, tools } = await ok(createTestHost(), 'find_tools', { query: 'put the mix on a desk' })
    expect(JSON.stringify(matches ?? tools)).toContain('set_desk')
  })

  it('needs the audio engine', async () => {
    expect(await refused(createTestHost(), 'set_desk', { desk: FIRST })).toBe(AUDIO_OFF)
  })

  it('puts every channel and the master on the desk in one undo step, and get_mix says so', async () => {
    const { host, engine } = await painted()
    expect((await ok(host, 'get_mix')).desk).toBeUndefined()
    const answer = await ok(host, 'set_desk', { desk: FIRST, amount: 1.5 })
    expect(answer.desk).toMatchObject({ desk: FIRST, amount: 1.5, hiss: 0, channelsOnIt: 4 })
    expect(answer.desks.map((desk: Result) => desk.desk)).toEqual(desksHere())
    expect(answer.compareGoesTo).toEqual({ desk: 'none' })
    const { score } = engine.arbiter
    for (const owner of [SYNTH_TRACK, brushTrackName(RAIN.id), brushTrackName(SEA.id), MASTER_OWNER]) {
      expect(laidDesk(score, owner)?.deviceId, owner).toBe(FIRST)
    }
    const mix = await ok(host, 'get_mix')
    expect(mix.desk).toEqual(answer.desk)
    // The strip is the desk's, not one of the sound's own effects.
    expect(mix.sounds[0].effects).toEqual([])
    await ok(host, 'undo')
    expect((await ok(host, 'get_mix')).desk).toBeUndefined()
  })

  it('changes amount and hiss alone, and says when the mix stood like that already', async () => {
    const { host } = await painted()
    await ok(host, 'set_desk', { desk: FIRST })
    expect((await ok(host, 'set_desk', { hiss: 0.25 })).desk).toMatchObject({ amount: 1, hiss: 0.25 })
    expect((await ok(host, 'set_desk', { hiss: 0.25 })).note).toBe('The mix stood like that already: nothing was changed.')
    expect((await ok(host, 'set_desk', { desk: SECOND })).desk).toMatchObject({ desk: SECOND, hiss: 0.25 })
  })

  it('compares with the desk before, to and fro', async () => {
    const { host } = await painted()
    await ok(host, 'set_desk', { desk: FIRST })
    await ok(host, 'set_desk', { desk: SECOND })
    const there = await ok(host, 'set_desk', { compare: true })
    expect([there.desk.desk, there.compareGoesTo.desk]).toEqual([FIRST, SECOND])
    const back = await ok(host, 'set_desk', { compare: true })
    expect([back.desk.desk, back.compareGoesTo.desk]).toEqual([SECOND, FIRST])
  })

  it('takes one channel off the desk, names it, and puts it back', async () => {
    const { host, engine } = await painted()
    await ok(host, 'set_desk', { desk: FIRST })
    const off = await ok(host, 'set_desk', { onDesk: false, channel: 'sound', soundId: SEA.id })
    expect(off.desk).toMatchObject({ channelsOnIt: 3, offTheDesk: [{ channel: 'sound', soundId: SEA.id, name: 'Sea' }] })
    expect(laidDesk(engine.arbiter.score, brushTrackName(SEA.id))).toBeNull()
    const back = await ok(host, 'set_desk', { onDesk: true })
    expect(back.desk.offTheDesk).toBeUndefined()
    expect(back.desk.channelsOnIt).toBe(4)
  })

  it('marks the strip in get_channel, takes it out with remove_effect, and does not swap it alone', async () => {
    const { host } = await painted()
    await ok(host, 'set_desk', { desk: FIRST })
    const { effects } = await ok(host, 'get_channel', { channel: 'sound', soundId: RAIN.id })
    expect(effects).toMatchObject([{ index: 0, deviceId: FIRST, deskOfTheMix: true }])
    expect(await refused(host, 'replace_effect', { channel: 'sound', soundId: RAIN.id, index: 0, deviceId: SECOND })).toContain('set_desk')
    await ok(host, 'remove_effect', { channel: 'sound', soundId: RAIN.id, index: 0 })
    expect((await ok(host, 'get_mix')).desk.offTheDesk).toEqual([{ channel: 'sound', soundId: RAIN.id, name: 'Rain' }])
  })

  it('adds an effect in front of the strip', async () => {
    const { host, engine, context } = await painted()
    standIn(engine, context, 'tape-echo')
    await ok(host, 'set_desk', { desk: FIRST })
    const { effects } = await ok(host, 'add_effect', { channel: 'sound', soundId: RAIN.id, deviceId: 'tape-echo' })
    expect(effects.map((effect: Result) => effect.deviceId)).toEqual(['tape-echo', FIRST])
  })

  it('says what a call lacks, and changes nothing', async () => {
    const { host, engine } = await painted()
    const before = engine.arbiter.score
    expect(await refused(host, 'set_desk')).toBe('Give desk, amount or hiss; or compare: true; or onDesk.')
    expect(await refused(host, 'set_desk', { desk: FIRST, compare: true })).toContain('Give one at a time')
    expect(await refused(host, 'set_desk', { amount: 1 })).toContain('the mix is on none')
    expect(await refused(host, 'set_desk', { compare: true })).toContain('no desk before this one')
    expect(await refused(host, 'set_desk', { onDesk: true })).toContain('on no desk')
    expect(await refused(host, 'set_desk', { desk: FIRST, channel: 'input' })).toContain('go with onDesk')
    expect(await refused(host, 'set_desk', { desk: 'no-such-desk' })).toContain('desk')
    expect(engine.arbiter.score).toBe(before)
    await ok(host, 'set_desk', { desk: FIRST })
    expect(await refused(host, 'set_desk', { onDesk: false })).toContain('Give the channel')
    expect(await refused(host, 'set_desk', { onDesk: false, channel: 'sound' })).toContain('Give the soundId')
    expect(await refused(host, 'set_desk', { onDesk: false, channel: 'master', soundId: 7 })).toContain('soundId goes with')
  })

  it('says of a desk that could not be loaded that it is written and silent', async () => {
    const { host, engine } = await painted()
    const create = () => {
      throw new Error('The module did not load.')
    }
    engine.engine.devices.register({ ...engine.engine.devices.describe(FIRST), create }, { replace: true })
    // The engine says so on the console, and only there.
    for (const level of ['error', 'warn'] as const) vi.spyOn(console, level).mockImplementation(() => {})
    expect(await refused(host, 'set_desk', { desk: FIRST })).toContain('could not be loaded here')
    await ok(host, 'undo')
    expect((await ok(host, 'get_mix')).desk).toBeUndefined()
  })
})
