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
    expect(result.modes.map((mode: Row) => mode.mode)).toEqual(RECORD_MODES.map((mode) => mode.id))
    expect(result.running).toEqual([])
  })

  it('shows each way, and starts nothing by it', async () => {
    const host = createTestHost()
    for (const mode of RECORD_MODES) {
      expect(await call(host, 'set_record_mode', { mode: mode.id })).toMatchObject({ mode: mode.id, shows: mode.label, running: [] })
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
    expect(await call(host, 'set_record_mode')).toMatchObject({ mode: 'freeze', running: ['freeze'] })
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
