import { describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { LOOP_LENGTH_SEC, type LiveEngine } from '@/audio/live-engine'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { AUDIO_OFF } from './shared'

// The transport tools only ask that audio has started; the test host keeps the playhead.
const engine = {} as unknown as LiveEngine

const SOUND = FACTORY_SAMPLES[0].id

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Record<string, any>
}

async function refusal(host: TestHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused`)
  return outcome.error
}

/** Paints one stroke per start time, each its own undo step. */
async function paint(host: TestHost, ...starts: number[]) {
  for (const startSec of starts) {
    await call(host, 'add_strokes', { strokes: [{ soundId: SOUND, startSec, durationSec: 2 }] })
  }
}

function starts(host: TestHost): number[] {
  return host.arrangement.snapshot.strokes.map((stroke) => stroke.startSec).sort((a, b) => a - b)
}

describe('set_transport', () => {
  it('plays from where the playhead is', async () => {
    const host = createTestHost({ engine })
    host.page.playheadSec = 6
    expect(await call(host, 'set_transport', { state: 'playing' })).toEqual({
      state: 'playing',
      positionSec: 6,
      loop: true,
      loopLengthSec: LOOP_LENGTH_SEC,
    })
    expect(host.page.transport).toBe('playing')
  })

  it('plays from the start with fromStart', async () => {
    const host = createTestHost({ engine })
    host.page.playheadSec = 6
    const transport = await call(host, 'set_transport', { state: 'playing', fromStart: true })
    expect(transport).toMatchObject({ state: 'playing', positionSec: 0 })
    expect(host.page.playheadSec).toBe(0)
  })

  it('pauses with the playhead held where it is, fromStart or not', async () => {
    const host = createTestHost({ engine })
    host.page.transport = 'playing'
    host.page.playheadSec = 11.5
    expect(await call(host, 'set_transport', { state: 'paused', fromStart: true })).toMatchObject({
      state: 'paused',
      positionSec: 11.5,
    })
    expect(host.page.transport).toBe('paused')
  })

  it('stops and returns to the start', async () => {
    const host = createTestHost({ engine })
    host.page.transport = 'playing'
    host.page.playheadSec = 11.5
    expect(await call(host, 'set_transport', { state: 'stopped' })).toMatchObject({
      state: 'stopped',
      positionSec: 0,
    })
    expect(host.page.transport).toBe('stopped')
  })

  it('reports the loop switch as it stands', async () => {
    const host = createTestHost({ engine })
    host.arrangement.setLoopEnabled(false)
    expect((await call(host, 'set_transport', { state: 'playing' })).loop).toBe(false)
  })

  it('refuses a state the transport does not have, and a call without one', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'set_transport', { state: 'recording' })).toContain('state')
    expect(await refusal(host, 'set_transport', {})).toContain('state is required')
    expect(host.page.transport).toBe('stopped')
  })

  it('needs audio', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_transport', { state: 'playing' })).toBe(AUDIO_OFF)
    expect(host.page.transport).toBe('stopped')
  })
})

describe('seek', () => {
  it('moves the playhead, stopped or playing', async () => {
    const host = createTestHost({ engine })
    expect(await call(host, 'seek', { positionSec: 12.5 })).toEqual({
      state: 'stopped',
      positionSec: 12.5,
      loop: true,
      loopLengthSec: LOOP_LENGTH_SEC,
    })
    host.page.transport = 'playing'
    expect(await call(host, 'seek', { positionSec: 3 })).toMatchObject({ state: 'playing', positionSec: 3 })
    expect(host.page.playheadSec).toBe(3)
  })

  it('goes anywhere on the timeline, off the grid too', async () => {
    const host = createTestHost({ engine })
    await call(host, 'seek', { positionSec: 7.3337 })
    expect(host.page.playheadSec).toBe(7.3337)
    expect((await call(host, 'seek', { positionSec: 7.3337 })).positionSec).toBe(7.33)
  })

  it('reaches both ends of the timeline', async () => {
    const host = createTestHost({ engine })
    expect((await call(host, 'seek', { positionSec: LOOP_LENGTH_SEC })).positionSec).toBe(LOOP_LENGTH_SEC)
    expect((await call(host, 'seek', { positionSec: 0 })).positionSec).toBe(0)
  })

  it('refuses a time off the timeline instead of moving the playhead', async () => {
    const host = createTestHost({ engine })
    host.page.playheadSec = 5
    for (const positionSec of [-0.5, LOOP_LENGTH_SEC + 0.5, 1e9]) {
      expect(await refusal(host, 'seek', { positionSec })).toContain('positionSec')
    }
    expect(await refusal(host, 'seek', { positionSec: '4' })).toContain('positionSec')
    expect(host.page.playheadSec).toBe(5)
  })

  it('needs audio', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'seek', { positionSec: 4 })).toBe(AUDIO_OFF)
    expect(host.page.playheadSec).toBe(0)
  })
})

describe('set_loop', () => {
  it('turns the loop off and on, before audio has started too', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_loop', { enabled: false })).toEqual({
      state: 'stopped',
      positionSec: 0,
      loop: false,
      loopLengthSec: LOOP_LENGTH_SEC,
    })
    expect(host.arrangement.snapshot.loopEnabled).toBe(false)
    expect((await call(host, 'set_loop', { enabled: true })).loop).toBe(true)
    expect(host.arrangement.snapshot.loopEnabled).toBe(true)
  })

  it('is not a step on the undo history', async () => {
    const host = createTestHost()
    await call(host, 'set_loop', { enabled: false })
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    expect(await refusal(host, 'undo')).toBe('There is nothing to undo.')
    expect(host.arrangement.snapshot.loopEnabled).toBe(false)
  })

  it('wants to be told on or off', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_loop', {})).toContain('enabled is required')
    expect(await refusal(host, 'set_loop', { enabled: 'off' })).toContain('enabled')
    expect(host.arrangement.snapshot.loopEnabled).toBe(true)
  })
})

describe('undo', () => {
  it('takes back the last edit', async () => {
    const host = createTestHost()
    await paint(host, 0, 4, 8)
    expect(await call(host, 'undo')).toEqual({ undone: 1, strokes: 2, canUndo: true, canRedo: true })
    expect(starts(host)).toEqual([0, 4])
  })

  it('takes back several edits with steps', async () => {
    const host = createTestHost()
    await paint(host, 0, 4, 8)
    expect(await call(host, 'undo', { steps: 2 })).toEqual({ undone: 2, strokes: 1, canUndo: true, canRedo: true })
    expect(starts(host)).toEqual([0])
  })

  it('stops at the start of the history and says how far it got', async () => {
    const host = createTestHost()
    await paint(host, 0, 4)
    expect(await call(host, 'undo', { steps: 10 })).toEqual({ undone: 2, strokes: 0, canUndo: false, canRedo: true })
  })

  it('fails when there is nothing to undo', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'undo')).toBe('There is nothing to undo.')
    await paint(host, 0)
    await call(host, 'undo')
    expect(await refusal(host, 'undo', { steps: 3 })).toBe('There is nothing to undo.')
  })

  it("takes back the person's edits as well: the history is shared", async () => {
    const host = createTestHost()
    await paint(host, 0)
    const [stroke] = host.arrangement.strokes
    host.arrangement.commit([{ ...stroke, startSec: 10 }], 'Move stroke')
    expect(starts(host)).toEqual([10])
    await call(host, 'undo')
    expect(starts(host)).toEqual([0])
  })

  it('refuses a step count that is not a whole number from 1 to 50', async () => {
    const host = createTestHost()
    await paint(host, 0)
    for (const steps of [0, -1, 51, 1.5]) {
      expect(await refusal(host, 'undo', { steps })).toContain('steps')
    }
    expect(starts(host)).toEqual([0])
  })
})

describe('redo', () => {
  it('brings back what undo took away', async () => {
    const host = createTestHost()
    await paint(host, 0, 4)
    await call(host, 'undo')
    expect(await call(host, 'redo')).toEqual({ redone: 1, strokes: 2, canUndo: true, canRedo: false })
    expect(starts(host)).toEqual([0, 4])
  })

  it('brings back several edits with steps, and stops when there are no more', async () => {
    const host = createTestHost()
    await paint(host, 0, 4, 8)
    await call(host, 'undo', { steps: 3 })
    expect(await call(host, 'redo', { steps: 2 })).toEqual({ redone: 2, strokes: 2, canUndo: true, canRedo: true })
    expect(await call(host, 'redo', { steps: 5 })).toEqual({ redone: 1, strokes: 3, canUndo: true, canRedo: false })
    expect(starts(host)).toEqual([0, 4, 8])
  })

  it('fails when there is nothing to redo', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'redo')).toBe('There is nothing to redo.')
    await paint(host, 0)
    expect(await refusal(host, 'redo')).toBe('There is nothing to redo.')
  })

  it('has nothing to bring back once a new edit was made after an undo', async () => {
    const host = createTestHost()
    await paint(host, 0, 4)
    await call(host, 'undo')
    await paint(host, 12)
    expect(await refusal(host, 'redo')).toBe('There is nothing to redo.')
    expect(starts(host)).toEqual([0, 12])
  })
})
