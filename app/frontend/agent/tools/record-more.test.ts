import { describe, expect, it } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { AUDIO_OFF } from './shared'

type Row = Record<string, any>

const engine = {} as unknown as LiveEngine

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

describe('tape_reel, shadow_playing and keep_tape', () => {
  it('reports the reel as it stands, and needs audio to record or play', async () => {
    const host = createTestHost()
    expect(await call(host, 'tape_reel')).toEqual({
      recording: false,
      playing: false,
      reel: null,
      from: 'keys',
      fast: false,
      speed: 1,
      wobble: 0,
      shadow: { on: false, afterSec: 4, kind: 'half' },
      keeps: 'reel',
      inHandSec: { reel: 0, line: 0 },
    })
    expect(host.log).toEqual([])
    expect(await refusal(host, 'tape_reel', { record: true })).toBe(AUDIO_OFF)
    expect(await refusal(host, 'tape_reel', { play: true })).toBe(AUDIO_OFF)
    // The settings are set without it.
    expect(await call(host, 'tape_reel', { from: 'piece', fast: true, wobble: 0.5, speed: -0.5, keeps: 'line' })).toMatchObject({
      from: 'piece',
      fast: true,
      wobble: 0.5,
      speed: -0.5,
      keeps: 'line',
    })
  })

  it('records a reel, plays it and moves its speed', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'tape_reel', { play: true })).toMatch(/not playing: The reel is empty/)
    expect(await refusal(host, 'tape_reel', { record: true, play: true })).toMatch(/not both/)
    expect(await call(host, 'tape_reel', { record: true })).toMatchObject({ recording: true })
    expect(host.state().record).toMatchObject({ mode: 'tape', running: ['tape'] })
    expect(await call(host, 'tape_reel', { record: false })).toMatchObject({ recording: false, reel: { durationSec: 2, recordedFast: false } })
    expect(await call(host, 'tape_reel', { play: true, speed: 0.5 })).toMatchObject({ playing: true, speed: 0.5, inHandSec: { reel: 2 } })
    expect(await call(host, 'tape_reel', { play: false })).toMatchObject({ playing: false })
    expect(host.state().record.running).toEqual([])
    expect(await refusal(host, 'tape_reel', { speed: 3 })).toContain('speed')
    expect(await refusal(host, 'tape_reel', { from: 'moon' })).toContain('from')
  })

  it('keeps the pass of the reel as a take named Tape, once', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'keep_tape', { what: 'reel' })).toMatch(/reel is empty/)
    await call(host, 'tape_reel', { record: true })
    await call(host, 'tape_reel', { record: false })
    expect(await refusal(host, 'keep_tape')).toMatch(/Nothing was played from the reel/)
    await call(host, 'tape_reel', { play: true })
    const kept = await call(host, 'keep_tape')
    expect(kept.kept).toHaveLength(1)
    expect(kept.kept[0].name).toMatch(/^Tape \d+$/)
    expect(kept).toMatchObject({ playing: false, inHandSec: { reel: 0 } })
    expect(await refusal(host, 'keep_tape')).toMatch(/Nothing was played/)
    expect(await refusal(createTestHost(), 'keep_tape')).toBe(AUDIO_OFF)
  })

  it('switches Shadow, which follows what is played, and keeps the line, the shadow or both', async () => {
    const host = createTestHost({ engine })
    expect(await call(host, 'shadow_playing', { afterSec: 6, kind: 'back' })).toMatchObject({ shadow: { on: false, afterSec: 6, kind: 'back' } })
    expect(await refusal(createTestHost(), 'shadow_playing', { on: true })).toBe(AUDIO_OFF)
    expect(await refusal(host, 'keep_tape', { what: 'both' })).toMatch(/Nothing was played under the shadow/)
    await call(host, 'tape_reel', { from: 'piece' })
    expect(await refusal(host, 'shadow_playing', { on: true })).toMatch(/set From to Input or Keys/)
    await call(host, 'tape_reel', { from: 'keys' })
    const on = await call(host, 'shadow_playing', { on: true })
    // Keep is for the shadow once it is on.
    expect(on).toMatchObject({ shadow: { on: true }, keeps: 'both', inHandSec: { line: 2 } })
    expect(host.state().record).toMatchObject({ mode: 'tape', running: ['tape'] })
    const kept = await call(host, 'keep_tape')
    expect(kept.kept.map((take: Row) => take.name.replace(/ \d+$/, ''))).toEqual(['Line', 'Shadow'])
    expect(kept.inHandSec.line).toBe(0)
    expect(await refusal(host, 'shadow_playing', { afterSec: 0.2 })).toContain('afterSec')
    expect(await call(host, 'shadow_playing', { on: false })).toMatchObject({ shadow: { on: false } })
  })
})

describe('scrub_grains', () => {
  it('switches Scrub, and needs audio and an open sound for a drag', async () => {
    const idle = createTestHost()
    expect(await call(idle, 'scrub_grains')).toMatchObject({ scrub: false, inHandSec: 0 })
    expect(await call(idle, 'scrub_grains', { on: true })).toMatchObject({ scrub: true })
    expect(await refusal(idle, 'scrub_grains', { from: 0, to: 1 })).toBe(AUDIO_OFF)
    const host = createTestHost({ engine })
    expect(await refusal(host, 'scrub_grains', { from: 0, to: 1 })).toMatch(/No sound is open/)
    expect(await refusal(host, 'scrub_grains', { from: 0.2 })).toMatch(/both from and to/)
    expect(await refusal(host, 'scrub_grains', { on: false, from: 0, to: 1 })).toMatch(/needs Scrub on/)
    expect(await refusal(host, 'scrub_grains', { from: 0, to: 2 })).toContain('to')
  })

  it('drags across the open sound, and keep_grains keeps the drag as a take named Scrub', async () => {
    const host = createTestHost({ engine })
    const [first] = host.state().sounds
    await call(host, 'open_grains', { soundId: first!.id })
    const dragged = await call(host, 'scrub_grains', { from: 0.1, to: 0.9, seconds: 3 })
    expect(dragged).toMatchObject({ scrub: true, spot: 0.9, inHandSec: 3 })
    expect(host.state().record.mode).toBe('grains')
    const kept = await call(host, 'keep_grains')
    expect(kept.kept[0].name).toMatch(/^Scrub \d+$/)
    expect(kept.inHandSec).toBe(0)
    expect(await refusal(host, 'keep_grains')).toMatch(/Nothing was scrubbed/)
    expect(await call(host, 'scrub_grains', { on: false })).toMatchObject({ scrub: false })
  })
})
