import { describe, expect, it } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import { RECORD_MODES } from '@/pages/live/record-modes'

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

describe('set_record_mode', () => {
  it('lists every way of recording and the one that is shown', async () => {
    const result = await call(createTestHost(), 'set_record_mode')
    expect(result.mode).toBe('sing')
    // The panel opens as the list of its ways: no way's controls are up until one is gone into.
    expect(result).toMatchObject({ view: 'list', shows: 'The list of the ways' })
    expect(result.modes.map((mode: Row) => mode.mode)).toEqual(RECORD_MODES.map((mode) => mode.id))
    expect(result.running).toEqual([])
  })

  it('shows each way, and starts nothing by it', async () => {
    const host = createTestHost()
    for (const mode of RECORD_MODES) {
      expect(await call(host, 'set_record_mode', { mode: mode.id })).toMatchObject({ mode: mode.id, view: 'way', shows: mode.label, running: [] })
    }
    expect(host.log).toEqual(RECORD_MODES.map((mode) => `record mode ${mode.id}`))
    expect(await refusal(host, 'set_record_mode', { mode: 'nothing' })).toContain('mode')
  })
})

describe('freeze_moment and keep_frozen', () => {
  it('reports how Freeze stands without changing anything', async () => {
    const host = createTestHost()
    expect(await call(host, 'freeze_moment')).toEqual({ held: false, latch: false, inHandSec: 0 })
    expect(host.log).toEqual([])
  })

  it('needs audio to hold, and not to set the latch', async () => {
    expect(await refusal(createTestHost(), 'freeze_moment', { hold: true })).toBe(AUDIO_OFF)
    expect(await call(createTestHost(), 'freeze_moment', { latch: true })).toMatchObject({ latch: true, held: false })
  })

  it('holds a moment, shows Freeze, and lets go', async () => {
    const host = createTestHost({ engine })
    expect(await call(host, 'freeze_moment', { hold: true })).toMatchObject({ held: true })
    expect(await call(host, 'set_record_mode')).toMatchObject({ mode: 'freeze', view: 'way', running: ['freeze'] })
    expect(await call(host, 'freeze_moment', { hold: false })).toMatchObject({ held: false, inHandSec: 2 })
  })

  it('keeps the last moment as a take named Freeze, once', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'keep_frozen')).toContain('Nothing has been frozen')
    expect((await call(host, 'freeze_moment')).note).toContain('Nothing has been frozen')
    await call(host, 'freeze_moment', { hold: true })
    const kept = await call(host, 'keep_frozen')
    expect(kept.kept).toHaveLength(1)
    expect(kept.kept[0].name).toMatch(/^Freeze \d+$/)
    expect(kept).toMatchObject({ held: false, inHandSec: 0 })
    expect(await refusal(host, 'keep_frozen')).toContain('Nothing has been frozen')
  })

  it('needs audio to keep', async () => {
    expect(await refusal(createTestHost(), 'keep_frozen')).toBe(AUDIO_OFF)
  })
})

describe('open_grains, play_grains and keep_grains', () => {
  const withSound = () => {
    return createTestHost({ engine, library: [{ id: 501, name: 'Rain on tin', url: '/samples/501.wav' }] })
  }

  it('opens a sound by its id, with the spot where it is asked for', async () => {
    const host = withSound()
    const result = await call(host, 'open_grains', { soundId: 501, at: 0.25 })
    expect(result.sound).toMatchObject({ soundId: 501, name: 'Rain on tin' })
    expect(result.spot).toBe(0.25)
    expect(host.state().record.mode).toBe('grains')
  })

  it('refuses a sound that is not there, and an open with nothing in hand', async () => {
    const host = withSound()
    expect(await refusal(host, 'open_grains', { soundId: 999999 })).toMatch(/999999/)
    expect(await refusal(host, 'open_grains')).toMatch(/Nothing is in hand/)
  })

  it('plays from a spot until it is let go, and reports what is in hand', async () => {
    const host = withSound()
    await call(host, 'open_grains', { soundId: 501 })
    const playing = await call(host, 'play_grains', { on: true, at: 0.6, size: 300, spray: 0.4, density: 12, pitch: 67 })
    expect(playing).toMatchObject({ sounding: true, spot: 0.6, sizeMs: 300, spray: 0.4, density: 12, pitch: 67 })
    expect(host.state().record.running).toEqual(['grains'])
    const moved = await call(host, 'play_grains', { at: 0.2 })
    expect(moved.spot).toBe(0.2)
    const rested = await call(host, 'play_grains', { on: false })
    expect(rested.sounding).toBe(false)
    expect(rested.inHandSec).toBe(2)
  })

  it('refuses to play with no sound open, in the panel\'s words', async () => {
    const host = withSound()
    expect(await refusal(host, 'play_grains', { on: true })).toMatch(/No sound is open/)
  })

  it('only reports without arguments, and needs no audio for that', async () => {
    const host = createTestHost()
    const result = await call(host, 'play_grains')
    expect(result).toMatchObject({ sound: null, sounding: false, hold: false, sizeMs: 180, spray: 0.15, density: 8, pitch: 60 })
    expect(host.log.some((line) => line.startsWith('play grains'))).toBe(false)
  })

  it('keeps what was played as a take, and refuses when nothing was', async () => {
    const host = withSound()
    await call(host, 'open_grains', { soundId: 501 })
    expect(await refusal(host, 'keep_grains')).toMatch(/Nothing was played/)
    await call(host, 'play_grains', { on: true })
    const result = await call(host, 'keep_grains')
    expect(result.kept[0].name).toMatch(/^Grains \d+$/)
    expect(result.sounding).toBe(false)
    expect(result.inHandSec).toBe(0)
  })

  it('sets the open sound as the instrument', async () => {
    const host = withSound()
    expect(await refusal(host, 'keep_grains', { as: 'instrument' })).toMatch(/not set/)
    await call(host, 'open_grains', { soundId: 501 })
    const result = await call(host, 'keep_grains', { as: 'instrument' })
    expect(result.instrument).toBe('grain-synth')
  })
})

describe('answer_piece and keep_answer', () => {
  it('starts calling, on the settings it is given, and reports the round', async () => {
    const host = createTestHost({ engine })
    const result = await call(host, 'answer_piece', { on: true, beats: 8, lead: true })
    expect(result).toMatchObject({ on: true, phase: 'call', round: 1, from: 'key', beats: 8, lead: true })
    expect(result.lengthSec).toBe(4)
    expect(host.state().record).toMatchObject({ mode: 'answer', running: ['answer'] })
    const stopped = await call(host, 'answer_piece', { on: false })
    expect(stopped.on).toBe(false)
    expect(stopped.phase).toBeUndefined()
  })

  it('refuses a call from a stroke with none selected, in the panel\'s words', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'answer_piece', { on: true, from: 'stroke' })).toMatch(/No stroke is selected/)
  })

  it('only reports without arguments, and needs no audio for that', async () => {
    const host = createTestHost()
    expect(await call(host, 'answer_piece')).toEqual({ on: false, from: 'key', beats: 4, lengthSec: 2, lead: false })
    expect(await refusal(host, 'answer_piece', { on: true })).toBe(AUDIO_OFF)
  })

  it('keeps what was played in answer, and refuses when nothing was', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'keep_answer')).toMatch(/Nothing was played in answer/)
    await call(host, 'answer_piece', { on: true })
    const result = await call(host, 'keep_answer')
    expect(result.kept[0].name).toMatch(/^Answer \d+$/)
    expect(result.on).toBe(false)
  })
})

describe('show_prompt', () => {
  it('reports the prompt as it stands, without showing it', async () => {
    const host = createTestHost()
    const result = await call(host, 'show_prompt')
    expect(result).toMatchObject({ shown: false, kind: 'chord', name: 'Still water', lengthSec: 2 })
    expect(result.words).toMatch(/Three notes/)
    expect(result.notes).toEqual([
      { note: 48, atSec: 0, durSec: 2 },
      { note: 52, atSec: 0, durSec: 2 },
      { note: 55, atSec: 0, durSec: 2 },
    ])
    expect(result.shapes.length).toBeGreaterThanOrEqual(12)
    expect(host.state().record.mode).toBe('sing')
  })

  it('picks a kind, another of it, and a shape by name, and shows the panel', async () => {
    const host = createTestHost()
    const pattern = await call(host, 'show_prompt', { kind: 'pattern' })
    expect(pattern).toMatchObject({ shown: true, kind: 'pattern', name: 'Steady rain' })
    expect(host.state().record.mode).toBe('play')
    const next = await call(host, 'show_prompt', { another: true })
    expect(next.kind).toBe('pattern')
    expect(next.name).not.toBe('Steady rain')
    const named = await call(host, 'show_prompt', { kind: 'phrase', shape: 'paper boat' })
    expect(named.name).toBe('Paper boat')
  })

  it('refuses a name no shape has, and lists the ones there are', async () => {
    const refused = await refusal(createTestHost(), 'show_prompt', { kind: 'chord', shape: 'Thunder' })
    expect(refused).toMatch(/No chord is called "Thunder"/)
    expect(refused).toMatch(/Still water/)
  })
})
