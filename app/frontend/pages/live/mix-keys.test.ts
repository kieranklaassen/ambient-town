// The mixer from the keyboard: F1 to F8 and S flip a strip's mute and solo
// through the same document the strip's own M and S cells write to, on the
// real engine.

import { afterEach, describe, expect, it } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import type { AgentHost } from '@/agent/host'
import { runTool } from '@/agent/run'
import { createAudioTestHost } from '@/agent/testing-engine'
import { soundStripOwner } from '@/audio/arrangement-score'

import { mergeOps } from './channel-merge'

import { toggleStrip } from './mix-keys'

// A tool's result is plain JSON; a test reads into it where it asserts.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Result = Record<string, any>

async function ok(host: AgentHost, name: string, args: unknown = {}): Promise<Result> {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Result
}

const RAIN = { id: 7, name: 'Rain', url: '/rain.wav' }
const SEA = { id: 9, name: 'Sea', url: '/sea.wav' }

const engines: LiveEngine[] = []

async function audioHost() {
  const made = await createAudioTestHost({ library: [RAIN, SEA] })
  engines.push(made.engine)
  return made
}

afterEach(async () => {
  for (const engine of engines.splice(0)) await engine.close()
})

describe('toggleStrip', () => {
  it('mutes and unmutes a painted sound as an edit of the arrangement, one undo step each', async () => {
    const { host, engine } = await audioHost()
    // The sound gets its strip, as painting its first stroke gives it one.
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 1 })
    const strip = engine.brushTrack(RAIN.id)!.track.strip

    toggleStrip(engine, strip, 'mute')
    await engine.whenRendered()
    expect((await ok(host, 'get_mix')).sounds[0]).toMatchObject({ soundId: RAIN.id, mute: true, solo: false })
    expect(strip.mute).toBe(true)

    toggleStrip(engine, strip, 'mute')
    await engine.whenRendered()
    expect((await ok(host, 'get_mix')).sounds[0].mute).toBe(false)

    // Undo walks back through the two presses.
    await ok(host, 'undo')
    expect((await ok(host, 'get_mix')).sounds[0].mute).toBe(true)
    await ok(host, 'undo')
    expect((await ok(host, 'get_mix')).sounds[0].mute).toBe(false)
  })

  it('solos a painted sound and leaves its mute alone', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 1 })
    toggleStrip(engine, engine.brushTrack(RAIN.id)!.track.strip, 'solo')
    await engine.whenRendered()
    expect((await ok(host, 'get_mix')).sounds[0]).toMatchObject({ mute: false, solo: true })
  })

  it('reads the press off the document, so two presses before the engine catches up still cancel out', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 1 })
    const strip = engine.brushTrack(RAIN.id)!.track.strip
    toggleStrip(engine, strip, 'mute')
    toggleStrip(engine, strip, 'mute')
    await engine.whenRendered()
    expect((await ok(host, 'get_mix')).sounds[0].mute).toBe(false)
  })

  it('goes to the strip the arrangement names: a press right after a merge mutes the channel, not the track from before', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, level: 1 })
    await ok(host, 'set_sound_mix', { soundId: SEA.id, level: 1 })
    const before = engine.channelStrip(SEA.id)!.strip
    // The merge is in the arrangement and the engine has not built its bus: the strip at hand is the sea's track's.
    engine.document.apply({ type: 'batch', ops: mergeOps(engine.document.score, RAIN.id, SEA.id, 'into'), label: 'Merge' })
    expect(engine.channelStrip(SEA.id)!.strip).toBe(before)
    const owner = soundStripOwner(engine.arbiter.score, SEA.id)
    expect([before.name, owner]).toEqual(['brush-9', 'channel-9'])

    toggleStrip(engine, before, 'mute', owner)
    await engine.whenRendered()
    const strips = Object.fromEntries(
      [...engine.document.score.tracks, ...engine.document.score.groups].map((host) => [host.id, host.strip.mute]),
    )
    expect(strips).toMatchObject({ 'channel-9': true, 'brush-9': false, 'brush-7': false })
    expect(engine.channelStrip(SEA.id)!.strip.mute).toBe(true)
    expect((await ok(host, 'get_mix')).sounds.map((sound: Result) => sound.mute)).toEqual([true, true])
  })

  it('mutes the keys and solos the mic through the arrangement too, each press one undo step', async () => {
    const { host, engine } = await audioHost()
    toggleStrip(engine, engine.synth.strip, 'mute')
    toggleStrip(engine, engine.input.strip, 'solo')
    await engine.whenRendered()
    expect((await ok(host, 'get_mix')).channels).toMatchObject([
      { channel: 'instrument', name: 'Keys', mute: true, solo: false },
      { channel: 'input', name: 'Mic', mute: false, solo: true },
    ])
    expect(engine.input.strip.solo).toBe(true)

    await ok(host, 'undo')
    await engine.whenRendered()
    expect(engine.input.strip.solo).toBe(false)
    expect(engine.synth.strip.mute).toBe(true)
    await ok(host, 'undo')
    await engine.whenRendered()
    expect(engine.synth.strip.mute).toBe(false)
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })
})
