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

describe('clean_sound, set_clean and keep_cleaned', () => {
  it('opens a sound with its loud parts found, none of them cut, and closes', async () => {
    const idle = createTestHost()
    expect(await call(idle, 'clean_sound')).toEqual({ open: false })
    expect(await refusal(idle, 'clean_sound', { soundId: 1 })).toBe(AUDIO_OFF)
    const host = createTestHost({ engine })
    const [first] = host.state().sounds
    expect(await refusal(host, 'clean_sound', { inHand: true })).toMatch(/Nothing is in hand/)
    expect(await refusal(host, 'clean_sound', { soundId: 987654 })).toBeTruthy()
    const opened = await call(host, 'clean_sound', { soundId: first!.id })
    expect(opened).toMatchObject({ open: true, sound: { soundId: first!.id }, join: 'close', fadeMs: 30, hearing: null })
    expect(opened.parts).toHaveLength(2)
    expect(opened.parts.every((part: Row) => part.found && !part.cut)).toBe(true)
    expect(await refusal(host, 'clean_sound', { soundId: first!.id, close: true })).toMatch(/not both/)
    expect(await call(host, 'clean_sound', { close: true })).toEqual({ open: false })
  })

  it('cuts, restores, marks by hand, moves edges, joins and hears', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'set_clean', { cut: [1] })).toMatch(/No sound is open/)
    expect(await call(host, 'set_clean')).toEqual({ open: false })
    const [first] = host.state().sounds
    const opened = await call(host, 'clean_sound', { soundId: first!.id })
    const long = opened.sound.durationSec
    expect(await refusal(host, 'set_clean', { cut: [9] })).toMatch(/No part has the id 9: the parts are 1, 2/)
    const cut = await call(host, 'set_clean', { cut: [1] })
    expect(cut.parts[0]).toMatchObject({ id: 1, cut: true })
    expect(cut.afterSec).toBeCloseTo(long - 0.1, 2)
    expect((await call(host, 'set_clean', { join: 'fill', fadeMs: 80 })).afterSec).toBe(long)
    const added = await call(host, 'set_clean', { add: { fromSec: 0.01, toSec: 0.05 } })
    expect(added.parts[0]).toMatchObject({ fromSec: 0.01, toSec: 0.05, cut: true, found: false })
    expect((await call(host, 'set_clean', { restore: [added.parts[0].id] })).parts).toHaveLength(2)
    expect((await call(host, 'set_clean', { edges: { id: 2, fromSec: 0.3, toSec: 0.6 } })).parts.find((part: Row) => part.id === 2)).toMatchObject({ fromSec: 0.3, toSec: 0.6 })
    expect(await refusal(host, 'set_clean', { add: { fromSec: 2, toSec: 1 } })).toMatch(/later toSec/)
    expect(await refusal(host, 'set_clean', { fadeMs: 9000 })).toContain('fadeMs')
    expect((await call(host, 'set_clean', { hear: 'after' })).hearing).toBe('after')
    expect((await call(host, 'set_clean', { hear: 'stop' })).hearing).toBeNull()
  })

  it('keeps the cleaned copy as a take named after the sound, and shuts the window', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'keep_cleaned')).toMatch(/No sound is open/)
    const [first] = host.state().sounds
    await call(host, 'clean_sound', { soundId: first!.id })
    expect(await refusal(host, 'keep_cleaned')).toMatch(/Nothing is cut yet/)
    await call(host, 'set_clean', { cut: [2] })
    const kept = await call(host, 'keep_cleaned')
    expect(kept.kept[0].name).toBe(`${first!.name} clean ${kept.kept[0].name.split(' ').at(-1)}`)
    expect(kept.open).toBe(false)
    expect(await refusal(createTestHost(), 'keep_cleaned')).toBe(AUDIO_OFF)
  })
})

describe('open_window and keep_moment', () => {
  it('reports the window shut, and does not open the microphone for an agent', async () => {
    const idle = createTestHost()
    expect(await call(idle, 'open_window')).toEqual({
      listening: false,
      since: null,
      listenedSec: 0,
      standOutDb: 12,
      moments: [],
      holdsAtMost: { moments: 30, secondsEach: 6 },
      hearing: null,
    })
    expect(await refusal(idle, 'open_window', { on: true })).toBe(AUDIO_OFF)
    const host = createTestHost({ engine })
    expect(await refusal(host, 'open_window', { on: true })).toMatch(/does not open the microphone for you/)
    expect(host.state().input.enabled).toBe(false)
    expect(host.log.some((line) => line.startsWith('open window'))).toBe(false)
    // How far a sound must stand out is set without it.
    expect(await call(host, 'open_window', { standOutDb: 20 })).toMatchObject({ standOutDb: 20, listening: false })
    expect(await refusal(host, 'open_window', { standOutDb: 2 })).toContain('standOutDb')
  })

  it('opens over an input that is on, lists what stood out by the clock, hears and lets go', async () => {
    const host = createTestHost({ engine })
    // The person has the live input on.
    host.page.input = { ...host.page.input, enabled: true }
    const opened = await call(host, 'open_window', { on: true })
    expect(opened).toMatchObject({ listening: true, since: '14:30:00', listenedSec: 60 })
    expect(opened.moments).toEqual([
      { id: 1, at: '14:30:12', durationSec: 1.5, byDb: 18 },
      { id: 2, at: '14:30:41', durationSec: 2.5, byDb: 14 },
    ])
    expect((await call(host, 'open_window', { hear: 2 })).hearing).toBe(2)
    expect((await call(host, 'open_window', { hear: 0 })).hearing).toBeNull()
    expect(await refusal(host, 'open_window', { hear: 9 })).toMatch(/No moment has the id 9: the moments are 1, 2/)
    expect((await call(host, 'open_window', { drop: 1 })).moments.map((moment: Row) => moment.id)).toEqual([2])
    // Shut, what stood out stays.
    expect(await call(host, 'open_window', { on: false })).toMatchObject({ listening: false, since: null, moments: [{ id: 2 }] })
    expect((await call(host, 'open_window', { clear: true })).moments).toEqual([])
  })

  it('keeps a moment as a take, or hands them all to Grains', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'keep_moment')).toMatch(/not both/)
    expect(await refusal(host, 'keep_moment', { id: 1, toGrains: true })).toMatch(/not both/)
    expect(await refusal(host, 'keep_moment', { toGrains: true })).toMatch(/Nothing has stood out yet/)
    expect(await refusal(host, 'keep_moment', { id: 1 })).toMatch(/no longer held/)
    // The person has the live input on.
    host.page.input = { ...host.page.input, enabled: true }
    await call(host, 'open_window', { on: true })
    const kept = await call(host, 'keep_moment', { id: 1 })
    expect(kept.kept[0].name).toMatch(/^Moment \d+$/)
    expect(kept.moments.map((moment: Row) => moment.id)).toEqual([2])
    const all = await call(host, 'keep_moment', { toGrains: true })
    expect(all.kept[0].name).toMatch(/^Moments \d+$/)
    expect(all.grains.sound.name).toBe(all.kept[0].name)
    expect(all.moments).toHaveLength(1)
    expect(host.state().record.mode).toBe('grains')
    expect(await refusal(createTestHost(), 'keep_moment', { id: 1 })).toBe(AUDIO_OFF)
  })
})

