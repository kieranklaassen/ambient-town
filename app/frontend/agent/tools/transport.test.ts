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
      placedSec: 0,
      loop: true,
      loopLengthSec: LOOP_LENGTH_SEC,
    })
    expect(host.page.transport).toBe('playing')
  })

  it('plays from the start with from "start"', async () => {
    const host = createTestHost({ engine })
    host.page.playheadSec = 6
    const transport = await call(host, 'set_transport', { state: 'playing', from: 'start' })
    expect(transport).toMatchObject({ state: 'playing', positionSec: 0, placedSec: 0 })
    expect(host.page.playheadSec).toBe(0)
  })

  it('plays from where the playhead was last put with from "placed", as Space does', async () => {
    const host = createTestHost({ engine })
    await call(host, 'seek', { positionSec: 8 })
    // It has run on, and been paused, since.
    host.page.playheadSec = 13.25
    host.page.transport = 'paused'
    expect(await call(host, 'set_transport', { state: 'playing', from: 'placed' })).toMatchObject({
      state: 'playing',
      positionSec: 8,
      placedSec: 8,
    })
  })

  it('pauses with the playhead held where it is, whatever from says', async () => {
    const host = createTestHost({ engine })
    host.page.transport = 'playing'
    host.page.playheadSec = 11.5
    expect(await call(host, 'set_transport', { state: 'paused', from: 'start' })).toMatchObject({
      state: 'paused',
      positionSec: 11.5,
    })
    expect(host.page.transport).toBe('paused')
  })

  it('stops and returns to where the playhead was put, and from there to the start', async () => {
    const host = createTestHost({ engine })
    await call(host, 'seek', { positionSec: 8 })
    host.page.transport = 'playing'
    host.page.playheadSec = 11.5
    expect(await call(host, 'set_transport', { state: 'stopped' })).toMatchObject({
      state: 'stopped',
      positionSec: 8,
      placedSec: 8,
    })
    expect(host.page.transport).toBe('stopped')
    expect(await call(host, 'set_transport', { state: 'stopped' })).toMatchObject({
      state: 'stopped',
      positionSec: 0,
      placedSec: 0,
    })
  })

  it('refuses a place to play from that it does not know', async () => {
    const host = createTestHost({ engine })
    expect(await refusal(host, 'set_transport', { state: 'playing', from: 'end' })).toContain('from')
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
      placedSec: 12.5,
      loop: true,
      loopLengthSec: LOOP_LENGTH_SEC,
    })
    host.page.transport = 'playing'
    expect(await call(host, 'seek', { positionSec: 3 })).toMatchObject({
      state: 'playing',
      positionSec: 3,
      placedSec: 3,
    })
    expect(host.page.playheadSec).toBe(3)
  })

  it('lets a view that was waiting follow again', async () => {
    const host = createTestHost({ engine })
    host.page.follow = 'held'
    await call(host, 'seek', { positionSec: 20 })
    expect(host.page.follow).toBe('on')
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

describe('set_tape_speed', () => {
  it('pushes the tape and says how far off pitch that plays it', async () => {
    const host = createTestHost({ engine })
    host.page.transport = 'playing'
    host.page.playheadSec = 4
    expect(await call(host, 'set_tape_speed', { speed: 1.03 })).toEqual({
      state: 'playing',
      positionSec: 4,
      placedSec: 0,
      loop: true,
      loopLengthSec: LOOP_LENGTH_SEC,
      tapeSpeed: 1.03,
      cents: 51.2,
    })
    expect(host.page.tapeSpeed).toBe(1.03)
  })

  it('pulls it, as far as a hand can, and lets it go again with 1', async () => {
    const host = createTestHost({ engine })
    expect(await call(host, 'set_tape_speed', { speed: 0.94 })).toMatchObject({ tapeSpeed: 0.94, cents: -107.1 })
    expect(host.page.tapeSpeed).toBeCloseTo(0.94, 12)
    expect(await call(host, 'set_tape_speed', { speed: 1 })).toMatchObject({ tapeSpeed: 1, cents: 0 })
    expect(host.page.tapeSpeed).toBe(1)
  })

  it('holds the speed while the timeline is stopped, for when it plays', async () => {
    const host = createTestHost({ engine })
    expect(await call(host, 'set_tape_speed', { speed: 1.06 })).toMatchObject({ state: 'stopped', tapeSpeed: 1.06 })
    expect(host.page.tapeSpeed).toBe(1.06)
  })

  it('refuses more than a hand can do instead of clamping it unheard', async () => {
    const host = createTestHost({ engine })
    for (const speed of [0.5, 0.93, 1.07, 2, 0, -1]) {
      expect(await refusal(host, 'set_tape_speed', { speed })).toContain('speed')
    }
    expect(await refusal(host, 'set_tape_speed', {})).toContain('speed')
    expect(await refusal(host, 'set_tape_speed', { speed: 'fast' })).toContain('speed')
    expect(host.page.tapeSpeed).toBe(1)
  })

  it('leaves the tape at its own speed while a take is recorded, and says what to do', async () => {
    const host = createTestHost({ engine })
    host.page.recording = { state: 'recording', error: null }
    const said = await refusal(host, 'set_tape_speed', { speed: 1.02 })
    expect(said).toContain('while a take is being recorded')
    expect(said).toContain('Stop the recording')
    expect(host.page.tapeSpeed).toBe(1)
    // Back to its own speed is never refused.
    expect(await call(host, 'set_tape_speed', { speed: 1 })).toMatchObject({ tapeSpeed: 1 })
  })

  it('needs audio', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_tape_speed', { speed: 1.02 })).toBe(AUDIO_OFF)
    expect(host.page.tapeSpeed).toBe(1)
  })
})

describe('set_timeline_view', () => {
  it('reads the view when it is given nothing', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_timeline_view')).toEqual({ follow: 'on', zoom: 1, secondsInView: LOOP_LENGTH_SEC })
  })

  it('turns following off and on', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_timeline_view', { follow: false })).toMatchObject({ follow: 'off' })
    expect(await call(host, 'set_timeline_view', { follow: true })).toMatchObject({ follow: 'on' })
  })

  it('follows again when following was waiting', async () => {
    const host = createTestHost()
    host.page.follow = 'held'
    expect(await call(host, 'set_timeline_view', { follow: true })).toMatchObject({ follow: 'on' })
  })

  it('zooms in, and says how much of the loop is in view', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_timeline_view', { zoom: 4 })).toEqual({ follow: 'on', zoom: 4, secondsInView: 8 })
    expect(await call(host, 'set_timeline_view', { zoom: 2.5, follow: false })).toEqual({
      follow: 'off',
      zoom: 2.5,
      secondsInView: 12.8,
    })
  })

  it('refuses a zoom past either end', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_timeline_view', { zoom: 0.5 })).toContain('zoom')
    expect(await refusal(host, 'set_timeline_view', { zoom: 32 })).toContain('zoom')
    expect(host.page.zoom).toBe(1)
  })

  it('works before audio has started', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_timeline_view', { zoom: 2 })).toMatchObject({ zoom: 2 })
  })
})

describe('set_loop', () => {
  it('turns the loop off and on, before audio has started too', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_loop', { enabled: false })).toEqual({
      state: 'stopped',
      positionSec: 0,
      placedSec: 0,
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

describe('set_realign', () => {
  async function paintTwo(host: TestHost) {
    const [first, second] = FACTORY_SAMPLES
    await call(host, 'add_strokes', {
      strokes: [
        { soundId: first.id, startSec: 0, durationSec: 2 },
        { soundId: second.id, startSec: 4, durationSec: 2 },
      ],
    })
    return [first.id, second.id]
  }

  it('reads as off on a fresh session: every lane is the field', async () => {
    const host = createTestHost()
    const [first, second] = await paintTwo(host)
    const { realign } = await call(host, 'get_state')
    expect(realign).toMatchObject({
      every: 'off',
      inForce: false,
      ranSec: 0,
      meetsEverySec: LOOP_LENGTH_SEC,
      meetsInSec: LOOP_LENGTH_SEC,
    })
    expect(realign.lanes.map((lane: { soundId: number; lengthSec: number }) => [lane.soundId, lane.lengthSec])).toEqual([
      [first, LOOP_LENGTH_SEC],
      [second, LOOP_LENGTH_SEC],
    ])
  })

  it('gives each painted sound a lane of its own length that all meet at the time asked for', async () => {
    const host = createTestHost()
    const [first, second] = await paintTwo(host)
    const realign = await call(host, 'set_realign', { every: '10m' })
    expect(realign).toMatchObject({ every: '10m', inForce: true, meetsEverySec: 608, meetsInSec: 608, meetsIn: '10:08' })
    expect(realign.lanes).toHaveLength(2)
    expect(realign.lanes[0]).toMatchObject({ soundId: first, lengthSec: LOOP_LENGTH_SEC, positionSec: 0 })
    expect(realign.lanes[1].soundId).toBe(second)
    expect(realign.lanes[1].lengthSec).toBeGreaterThan(LOOP_LENGTH_SEC)
    expect(realign.lanes[1].lengthSec).toBeLessThanOrEqual(40)
    expect(host.arrangement.snapshot.realign).toBe('10m')
    expect((await call(host, 'get_state')).realign).toEqual(realign)
  })

  it('says where each lane is and when they next meet, from how long the timeline has run', async () => {
    const host = createTestHost()
    await paintTwo(host)
    const { lanes } = await call(host, 'set_realign', { every: '10m' })
    // 40 s since stop: 8 s into the field's second pass.
    host.page.elapsedSec = 40
    host.page.playheadSec = 8
    const realign = (await call(host, 'get_state')).realign
    expect(realign).toMatchObject({ ranSec: 40, meetsInSec: 568, meetsIn: '9:28' })
    expect(realign.lanes[0].positionSec).toBe(8)
    expect(realign.lanes[1].positionSec).toBeCloseTo(40 - lanes[1].lengthSec, 2)
  })

  it('is one step on the undo history', async () => {
    const host = createTestHost()
    await paintTwo(host)
    await call(host, 'set_realign', { every: 'never' })
    await call(host, 'undo')
    expect(host.arrangement.snapshot.realign).toBe('off')
    expect(host.arrangement.snapshot.strokes).toHaveLength(2)
  })

  it('wants the loop on, and one of its choices', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_realign', {})).toContain('every is required')
    expect(await refusal(host, 'set_realign', { every: '2h' })).toContain('every')
    await call(host, 'set_loop', { enabled: false })
    expect(await refusal(host, 'set_realign', { every: '1h' })).toContain('set_loop')
    expect(host.arrangement.snapshot.realign).toBe('off')
    // Off is always there to go back to.
    expect((await call(host, 'set_realign', { every: 'off' })).every).toBe('off')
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
