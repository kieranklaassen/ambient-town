import { describe, expect, it } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import { WALK_PART_BYTES, toBase64, walkParts } from '@/audio/walk-catch'
import { WALK_AGENT_MIC, WALK_MAIN_NO_AUDIO, WALK_NOT_RECORDING, WALK_NOT_REMOTE } from '@/pages/live/use-walk'

import { runTool } from '../run'
import { mainStationCheck, toolRoute } from '../station-routes'
import { createTestHost, type TestHost } from '../testing'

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

const file = (length: number) => Uint8Array.from({ length }, (_, index) => (index * 13) & 255)

describe('walk_catch', () => {
  it('reports, and is refused on a station that plays', async () => {
    const host = createTestHost({ engine })
    expect(await call(host, 'walk_catch')).toEqual({ remote: false, phase: 'idle', autoPlace: false, microphoneOpenedByPerson: false, maxSec: 30 })
    expect(await refusal(host, 'walk_catch', { on: true })).toBe(WALK_NOT_REMOTE)
    // Auto place is this browser's own, wherever it is set.
    expect((await call(host, 'walk_catch', { autoPlace: true })).autoPlace).toBe(true)
  })

  it('on a remote: never opens the microphone unasked; then starts, and ends with what the main station kept', async () => {
    const host = createTestHost()
    host.page.walk = { ...host.page.walk, remote: true }
    expect(await refusal(host, 'walk_catch', { on: true })).toBe(WALK_AGENT_MIC)
    expect(await refusal(host, 'walk_catch', { on: false })).toBe(WALK_NOT_RECORDING)
    host.page.walk = { ...host.page.walk, allowed: true }
    expect(await call(host, 'walk_catch', { on: true, autoPlace: true })).toMatchObject({ remote: true, phase: 'recording', recordedSec: 0, autoPlace: true })
    const ended = await call(host, 'walk_catch', { on: false })
    expect(ended).toMatchObject({ phase: 'idle', kept: { name: 'Walk 1', durationSec: 3, placed: true }, lastCatch: { name: 'Walk 1', placed: true } })
  })

  it('runs on the remote itself, and take_catch on the main station', () => {
    expect(toolRoute('walk_catch', {})).toEqual({ route: 'here' })
    expect(toolRoute('take_catch', {})).toEqual({ route: 'main' })
    expect(mainStationCheck('take_catch')).toBeNull()
    expect(mainStationCheck('walk_catch')).toMatch(/does not run walk_catch for another station/)
  })
})

describe('take_catch', () => {
  it('counts the parts until the last is in, then keeps the catch as a take', async () => {
    const host = createTestHost({ engine })
    const parts = walkParts(file(WALK_PART_BYTES + 500), { catchId: 'w1-1-abc', mime: 'audio/webm;codecs=opus', name: 'River', autoPlace: true })
    expect(await call(host, 'take_catch', parts[0])).toEqual({ partsIn: 1, parts: 2 })
    const kept = await call(host, 'take_catch', parts[1])
    expect(kept).toEqual({ kept: { soundId: expect.any(Number), name: 'River 1', durationSec: 9.05, placed: true } })
    expect(host.state().sounds.find((sound) => sound.id === kept.kept.soundId)).toMatchObject({ source: 'take', name: 'River 1' })
  })

  it('refuses what is no part, and a catch where audio has not started', async () => {
    const host = createTestHost({ engine })
    const data = toBase64(file(30))
    expect(await refusal(host, 'take_catch', { catchId: 'has space', part: 1, parts: 1, data })).toBe('A catch is named by letters, digits, - and _, 64 at most.')
    expect(await refusal(host, 'take_catch', { catchId: 'a', part: 2, parts: 1, data })).toBe('Part 2 is not one of 1.')
    expect(await refusal(host, 'take_catch', { catchId: 'a', part: 1, parts: 1, data: 'no!!' })).toMatch(/was not readable/)
    expect(await refusal(host, 'take_catch', { catchId: 'a', part: 1, parts: 1 })).toMatch(/data/)
    expect(await refusal(host, 'take_catch', { catchId: 'a', part: 1, parts: 99, data })).toMatch(/parts/)
    expect(await refusal(createTestHost(), 'take_catch', { catchId: 'a', part: 1, parts: 1, data })).toBe(WALK_MAIN_NO_AUDIO)
  })
})
