import { afterEach, describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { LOOP_LENGTH_SEC, type LiveEngine } from '@/audio/live-engine'
import { strokeSounds } from '@/audio/passes'
import { DEFAULT_BARS, DEFAULT_BPM, DEFAULT_SIGNATURE, defaultGrid, setFieldBars, setFieldGrid, setFieldTempo, setFieldTime } from '@/audio/tempo'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { AGENT_TOOLS } from './index'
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
      bpm: 120,
      bars: 16,
      loopLengthSec: LOOP_LENGTH_SEC,
      pass: 1,
      beatSec: 0.5,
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
      bpm: 120,
      bars: 16,
      loopLengthSec: LOOP_LENGTH_SEC,
      pass: 1,
      beatSec: 0.5,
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
      bars: 16,
      loopLengthSec: LOOP_LENGTH_SEC,
      pass: 1,
      bpm: 120,
      beatSec: 0.5,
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
    expect(await refusal(host, 'set_timeline_view', { zoom: 257 })).toContain('zoom')
    expect(host.page.zoom).toBe(1)
  })

  it('zooms in to a sixteenth of the piece, and in a longer piece as far as one bar', async () => {
    const host = createTestHost()
    // Sixteen bars: 32 asks for more than there is to see.
    expect(await call(host, 'set_timeline_view', { zoom: 32 })).toMatchObject({ zoom: 16 })
    await call(host, 'set_length', { bars: 64 })
    expect(await call(host, 'set_timeline_view', { zoom: 200 })).toMatchObject({ zoom: 64, secondsInView: 2 })
    // Made shorter again, the zoom a tool sets is held to what that piece allows.
    await call(host, 'set_length', { bars: 16 })
    expect(await call(host, 'set_timeline_view', { zoom: 64 })).toMatchObject({ zoom: 16 })
  })

  it('works before audio has started', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_timeline_view', { zoom: 2 })).toMatchObject({ zoom: 2 })
  })
})

describe('set_pass', () => {
  it('goes to a pass of the loop, numbered from 1 as the screen numbers them', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_pass', { pass: 14 })).toMatchObject({ state: 'stopped', pass: 14, seed: 1 })
    expect(host.page.pass).toBe(13)
    expect((await call(host, 'get_state')).transport).toMatchObject({ pass: 14, seed: 1 })
    expect(await call(host, 'set_pass', { pass: 1 })).toMatchObject({ pass: 1 })
    expect(host.page.pass).toBe(0)
  })

  it('stays in the pass through a seek and a pause, and goes back to the first on Stop', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_pass', { pass: 5 })
    expect(await call(host, 'seek', { positionSec: 20 })).toMatchObject({ pass: 5 })
    expect(await call(host, 'set_transport', { state: 'playing' })).toMatchObject({ pass: 5 })
    expect(await call(host, 'set_transport', { state: 'paused' })).toMatchObject({ pass: 5 })
    expect(await call(host, 'set_transport', { state: 'stopped' })).toMatchObject({ pass: 1 })
  })

  it('names the strokes left to chance that sit the pass out, the same every time it is asked', async () => {
    const host = createTestHost()
    await call(host, 'add_strokes', {
      strokes: [0, 4, 8, 12].map((startSec) => ({ soundId: SOUND, startSec, durationSec: 2, chance: 0.5 })),
    })
    const ids = host.arrangement.snapshot.strokes.map((stroke) => stroke.id)
    const out = async (pass: number): Promise<string[]> =>
      (await call(host, 'set_pass', { pass })).sittingOutThisPass.map((stroke: { strokeId: string }) => stroke.strokeId)
    const first = [1, 2, 3, 4, 5, 6, 7, 8]
    const heard: string[][] = []
    for (const pass of first) heard.push(await out(pass))
    // On each pass, the ones the seed leaves out of it.
    for (const pass of first) {
      const expected = ids.filter((id) => !strokeSounds({ id, chance: 0.5 }, pass - 1, 1))
      expect([...heard[pass - 1]].sort()).toEqual(expected.sort())
    }
    // Gone back to, a pass is what it was.
    for (const pass of first) expect(await out(pass)).toEqual(heard[pass - 1])
    expect((await call(host, 'set_pass', { pass: 3 })).strokesLeftToChance).toBe(4)
  })

  it('takes whole passes from 1', async () => {
    const host = createTestHost()
    for (const pass of [0, -1, 1.5, 10_000]) {
      expect(await refusal(host, 'set_pass', { pass })).toContain('do not fit set_pass')
    }
    expect(await refusal(host, 'set_pass')).toContain('do not fit set_pass')
  })
})

describe('set_seed', () => {
  it('reads the seed a new piece has', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_seed')).toEqual({ seed: 1, pass: 1, strokesLeftToChance: 0, sittingOutThisPass: [] })
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('sets the seed as one undo step', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_seed', { seed: 4242 })).toMatchObject({ seed: 4242, was: 1 })
    expect(host.arrangement.snapshot.seed).toBe(4242)
    await call(host, 'undo')
    expect(host.arrangement.snapshot.seed).toBe(1)
    await call(host, 'redo')
    expect(host.arrangement.snapshot.seed).toBe(4242)
  })

  it('picks another seed, never the one it has', async () => {
    const host = createTestHost()
    const seen = new Set<number>([1])
    for (let turn = 0; turn < 20; turn += 1) {
      const before = host.arrangement.snapshot.seed
      const { seed, was } = await call(host, 'set_seed', { another: true })
      expect(was).toBe(before)
      expect(seed).not.toBe(before)
      expect(seed).toBeGreaterThanOrEqual(1)
      expect(seed).toBeLessThanOrEqual(9999)
      seen.add(seed)
    }
    expect(seen.size).toBeGreaterThan(15)
  })

  it('is another take: the same strokes sound on other passes', async () => {
    const host = createTestHost()
    await call(host, 'add_strokes', {
      strokes: [0, 4, 8, 12].map((startSec) => ({ soundId: SOUND, startSec, durationSec: 2, chance: 0.5 })),
    })
    const passes = async () =>
      (await call(host, 'list_strokes')).strokes.map((stroke: { soundsOnPasses: number[] }) => stroke.soundsOnPasses)
    const one = await passes()
    await call(host, 'set_seed', { seed: 2 })
    const two = await passes()
    expect(two).not.toEqual(one)
    await call(host, 'set_seed', { seed: 1 })
    expect(await passes()).toEqual(one)
  })

  it('takes a whole seed from 1 to 9999, or another, not both', async () => {
    const host = createTestHost()
    for (const seed of [0, 10_000, 2.5, '7']) {
      expect(await refusal(host, 'set_seed', { seed })).toContain('do not fit set_seed')
    }
    expect(await refusal(host, 'set_seed', { seed: 5, another: true })).toBe('Give seed or another, not both.')
    expect(host.arrangement.snapshot.seed).toBe(1)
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
      bpm: 120,
      bars: 16,
      loopLengthSec: LOOP_LENGTH_SEC,
      pass: 1,
      beatSec: 0.5,
    })
    expect(host.arrangement.snapshot.loopEnabled).toBe(false)
    expect((await call(host, 'set_loop', { enabled: true })).loop).toBe(true)
    expect(host.arrangement.snapshot.loopEnabled).toBe(true)
  })

  it('is a step on the undo history, and none when the loop is already so', async () => {
    const host = createTestHost()
    await call(host, 'set_loop', { enabled: true })
    expect(await refusal(host, 'undo')).toBe('There is nothing to undo.')
    await call(host, 'set_loop', { enabled: false })
    expect(host.arrangement.snapshot.loopEnabled).toBe(false)
    await call(host, 'undo')
    expect(host.arrangement.snapshot.loopEnabled).toBe(true)
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    await call(host, 'redo')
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
    host.page.pass = 1
    const realign = (await call(host, 'get_state')).realign
    expect(realign).toMatchObject({ ranSec: 40, meetsInSec: 568, meetsIn: '9:28' })
    expect(realign.lanes[0].positionSec).toBe(8)
    expect(realign.lanes[1].positionSec).toBeCloseTo(40 - lanes[1].lengthSec, 2)
    expect(realign.lanes.map((lane: { pass: number }) => lane.pass)).toEqual([2, 2])
    // Just before they meet the field is on its 19th pass and the longer lane on its 16th.
    host.page.elapsedSec = 607
    host.page.playheadSec = 31
    host.page.pass = 18
    const late = (await call(host, 'get_state')).realign
    expect(late.lanes.map((lane: { pass: number }) => lane.pass)).toEqual([19, 16])
  })

  it('draws a stroke left to chance on the pass of its own lane', async () => {
    const host = createTestHost()
    const [first, second] = FACTORY_SAMPLES
    // Four on the lane: a stroke's draws go by its id, which is new each run, and one alone
    // gives the lane's pass and the field's the same answer sixteen times over once in 33,000 runs.
    const { painted } = await call(host, 'add_strokes', {
      strokes: [
        { soundId: first.id, startSec: 0, durationSec: 2, chance: 0.5 },
        ...[4, 8, 12, 16].map((startSec) => ({ soundId: second.id, startSec, durationSec: 2, chance: 0.5 })),
      ],
    })
    const [onField, ...onLane] = painted.map((stroke: { strokeId: string }) => ({ id: stroke.strokeId, chance: 0.5 }))
    const { lanes } = await call(host, 'set_realign', { every: '10m' })
    const laneSec = lanes[1].lengthSec
    const seed = host.arrangement.snapshot.seed
    let told = 0
    host.page.playheadSec = 1
    for (let pass = 0; pass < 16; pass += 1) {
      // Going to a pass takes the run of the timeline there, and with it every lane.
      const { sittingOutThisPass } = await call(host, 'set_pass', { pass: pass + 1 })
      expect(host.page.elapsedSec).toBe(pass * LOOP_LENGTH_SEC + 1)
      const lanePass = Math.floor(host.page.elapsedSec / laneSec)
      const listed = (await call(host, 'list_strokes')).strokes as { strokeId: string; soundsThisPass: boolean }[]
      expect(listed.find((stroke) => stroke.strokeId === onField.id)?.soundsThisPass).toBe(strokeSounds(onField, pass, seed))
      for (const stroke of onLane) {
        expect(listed.find((one) => one.strokeId === stroke.id)?.soundsThisPass).toBe(strokeSounds(stroke, lanePass, seed))
        expect(sittingOutThisPass.some((one: { strokeId: string }) => one.strokeId === stroke.id)).toBe(
          !strokeSounds(stroke, lanePass, seed),
        )
        if (strokeSounds(stroke, lanePass, seed) !== strokeSounds(stroke, pass, seed)) told += 1
      }
    }
    // The lane's pass and the field's gave different answers at least once, so the check tells them apart.
    expect(told).toBeGreaterThan(0)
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

describe('set_tempo', () => {
  afterEach(() => {
    setFieldTempo(DEFAULT_BPM)
  })

  it('sets the tempo: the loop is sixteen bars of it, and strokes stay on their beats', async () => {
    const host = createTestHost()
    await paint(host, 4)
    host.page.playheadSec = 8
    expect(await call(host, 'set_tempo', { bpm: 60 })).toEqual({
      state: 'stopped',
      // The playhead stays on its beat too.
      positionSec: 16,
      placedSec: 0,
      loop: true,
      bpm: 60,
      bars: 16,
      loopLengthSec: 64,
      beatSec: 1,
      pass: 1,
      strokes: 1,
    })
    expect(host.arrangement.strokes[0].startSec).toBe(8)
    expect((await call(host, 'get_state')).transport).toMatchObject({ bpm: 60, loopLengthSec: 64, snapSec: 1 })
    // An undo step of its own, after the stroke's.
    expect(host.arrangement.undoSteps).toHaveLength(2)
    expect(host.arrangement.undoLabel).toBe('Change tempo')
  })

  it('is taken back by undo and brought back by redo: the tempo, the strokes, the playhead and where it was put', async () => {
    const host = createTestHost()
    await paint(host, 4)
    host.page.playheadSec = 8
    host.page.startSec = 2
    await call(host, 'set_tempo', { bpm: 60 })
    expect(host.page.startSec).toBe(4)

    // The step says the tempo it left the piece at, with the loop and the beat there.
    expect(await call(host, 'undo')).toEqual({
      undone: 1,
      strokes: 1,
      canUndo: true,
      canRedo: true,
      bpm: 120,
      loopLengthSec: 32,
      beatSec: 0.5,
    })
    expect(host.arrangement.strokes[0].startSec).toBe(4)
    // What the page holds in seconds went with the beats, as when the tempo was set.
    expect(host.page.playheadSec).toBe(8)
    expect(host.page.startSec).toBe(2)
    expect((await call(host, 'get_state')).transport).toMatchObject({ bpm: 120, loopLengthSec: 32, snapSec: 0.5 })

    expect(await call(host, 'redo')).toMatchObject({ redone: 1, bpm: 60, loopLengthSec: 64, beatSec: 1 })
    expect(host.arrangement.strokes[0].startSec).toBe(8)
    expect(host.page.playheadSec).toBe(16)
    // A step with no tempo in it says nothing of one.
    await call(host, 'undo')
    expect(await call(host, 'undo')).toEqual({ undone: 1, strokes: 0, canUndo: false, canRedo: true })
  })

  it('is a step of its own each time: two tempos set one after the other are taken back one at a time', async () => {
    const host = createTestHost()
    await paint(host, 4)
    const steps = host.arrangement.undoSteps.length
    await call(host, 'set_tempo', { bpm: 100 })
    await call(host, 'set_tempo', { bpm: 90 })
    expect(host.arrangement.undoSteps).toHaveLength(steps + 2)
    expect(await call(host, 'undo')).toMatchObject({ undone: 1, bpm: 100 })
    expect(await call(host, 'undo')).toMatchObject({ undone: 1, bpm: 120 })
  })

  it('keeps the playhead on its beat where the loop gets shorter under it: carried first, folded after', async () => {
    const host = createTestHost()
    await paint(host, 4)
    await call(host, 'set_tempo', { bpm: 60 })
    // Beat 40 and beat 36 of 64, at a second a beat.
    host.page.playheadSec = 40
    host.page.startSec = 36
    await call(host, 'undo')
    // At 120 those are 20 s and 18 s into a loop of 32.
    expect(host.page.playheadSec).toBe(20)
    expect(host.page.startSec).toBe(18)
    host.page.playheadSec = 30
    await call(host, 'set_tempo', { bpm: 240 })
    expect(host.page.playheadSec).toBe(15)
    // Past the end of the loop as it now is, it is folded into it, as the page folds it.
    await call(host, 'set_tempo', { bpm: 120 })
    await call(host, 'set_length', { bars: 8 })
    expect(host.page.playheadSec).toBe(14)
  })

  it('keeps a ghost and a sketch on their beats through an undo of the tempo', async () => {
    const host = createTestHost()
    await paint(host, 4)
    await call(host, 'set_tempo', { bpm: 60 })
    const moved: number[][] = []
    const proposals = host.proposals.tempoChanged.bind(host.proposals)
    host.proposals.tempoChanged = (before, after) => {
      moved.push([before, after])
      proposals(before, after)
    }
    await call(host, 'undo')
    expect(moved).toEqual([[60, 120]])
  })

  it('lets seek reach the end of the loop as long as it now is, and no further', async () => {
    const host = createTestHost({ engine })
    await call(host, 'set_tempo', { bpm: 60 })
    expect((await call(host, 'seek', { positionSec: 50 })).positionSec).toBe(50)
    expect(await refusal(host, 'seek', { positionSec: 70 })).toContain(
      'positionSec 70 is past the end of the loop, which is 64 seconds at 60 bpm',
    )
    await call(host, 'set_tempo', { bpm: 240 })
    expect(await refusal(host, 'seek', { positionSec: 20 })).toContain('16 seconds at 240 bpm')
  })

  it('refuses a tempo the field cannot take', async () => {
    const host = createTestHost()
    for (const bpm of [39, 241, '120']) {
      expect(await refusal(host, 'set_tempo', { bpm })).toContain('bpm')
    }
    expect(host.arrangement.bpm).toBe(120)
  })

  /** A moment in which a call that waits for nothing would have answered. */
  const moment = () => new Promise((resolve) => setTimeout(resolve, 20))

  it('does not answer before the sounds that keep time have followed the tempo, and answers once they have', async () => {
    const host = createTestHost()
    // The page renders its drum loops and pulses again at the tempo, and says when they are under their strokes.
    let follow = () => {}
    const following = new Promise<void>((resolve) => {
      follow = resolve
    })
    let askedAt: number | null = null
    host.tempoFollowed = () => {
      askedAt = host.arrangement.bpm
      return following
    }
    let answered = false
    const setting = call(host, 'set_tempo', { bpm: 60 }).then((answer) => {
      answered = true
      return answer
    })
    await moment()
    // The tempo is the piece's already, and it is that tempo the page is asked to have followed.
    expect(host.arrangement.bpm).toBe(60)
    expect(askedAt).toBe(60)
    expect(answered).toBe(false)
    follow()
    expect(await setting).toMatchObject({ bpm: 60, loopLengthSec: 64 })
    expect(answered).toBe(true)
  })

  it('lets the page be drawn at the new tempo before it asks, and again before it answers', async () => {
    const host = createTestHost()
    const order: string[] = []
    const { setTempo, settle } = host
    host.setTempo = (bpm) => {
      order.push('tempo')
      return setTempo(bpm)
    }
    host.settle = () => {
      order.push('drawn')
      return settle()
    }
    host.tempoFollowed = async () => {
      order.push('followed')
      // The loop went on playing while the renders were waited for.
      host.page.playheadSec = 3
    }
    const answer = await call(host, 'set_tempo', { bpm: 60 })
    // The page hears of the tempo when it is drawn (the wait reads it there), and the answer is read from the page as it is after the wait.
    expect(order.slice(order.indexOf('tempo'))).toEqual(['tempo', 'drawn', 'followed', 'drawn'])
    expect(answer.positionSec).toBe(3)
  })
})

describe('set_length', () => {
  // The field a person sets the length in is Length, in seconds: the description named a Bars field.
  it('names the field a person sees, which is Length and is typed in seconds', () => {
    const { description } = AGENT_TOOLS.find((tool) => tool.name === 'set_length')!
    expect(description).toContain('the Length field in the row over the field, where a person types the length in seconds (in bars, in a piece read by BPM)')
    expect(description).not.toContain('Bars field')
  })

  it('reads the length when called with nothing: sixteen bars on a fresh session', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_length')).toMatchObject({ bars: 16, loopLengthSec: 32, strokes: 0 })
    expect(host.arrangement.undoSteps).toHaveLength(0)
  })

  it('makes the piece longer: the loop runs to the new end and nothing painted moves', async () => {
    const host = createTestHost({ engine })
    await paint(host, 4, 30)
    expect(await call(host, 'set_length', { bars: 32 })).toMatchObject({ bars: 32, loopLengthSec: 64, strokes: 2 })
    expect(starts(host)).toEqual([4, 30])
    // A time past the old end is on the timeline now.
    expect((await call(host, 'seek', { positionSec: 50 })).positionSec).toBe(50)
    expect(await call(host, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 40, durationSec: 2 }] })).toBeTruthy()
    expect(starts(host)).toEqual([4, 30, 40])
  })

  it('makes it shorter: what starts past the new end goes, a stroke over it is cut, and one undo brings all back', async () => {
    const host = createTestHost()
    await paint(host, 4, 7, 20)
    host.page.playheadSec = 21
    host.page.startSec = 20
    const result = await call(host, 'set_length', { bars: 4 })
    expect(result).toMatchObject({ bars: 4, loopLengthSec: 8, strokes: 2, positionSec: 5, placedSec: 0 })
    expect(starts(host)).toEqual([4, 7])
    const cut = host.arrangement.strokes.find((stroke) => stroke.startSec === 7)
    expect(cut?.durationSec).toBe(1)
    await call(host, 'undo')
    expect(host.arrangement.bars).toBe(16)
    expect(starts(host)).toEqual([4, 7, 20])
    expect(host.arrangement.strokes.find((stroke) => stroke.startSec === 7)?.durationSec).toBe(2)
  })

  it('duplicates the loop: twice the bars, and every stroke again in the second half', async () => {
    const host = createTestHost()
    await paint(host, 4, 30)
    const steps = host.arrangement.undoSteps.length
    expect(await call(host, 'set_length', { duplicate: true })).toMatchObject({ bars: 32, loopLengthSec: 64, strokes: 4 })
    expect(starts(host)).toEqual([4, 30, 36, 62])
    expect(host.arrangement.undoSteps).toHaveLength(steps + 1)
    await call(host, 'undo')
    expect(host.arrangement.bars).toBe(16)
    expect(starts(host)).toEqual([4, 30])
  })

  it('goes with the tempo: the bars stay, the seconds follow', async () => {
    const host = createTestHost()
    await call(host, 'set_length', { bars: 8 })
    expect(await call(host, 'set_tempo', { bpm: 60 })).toMatchObject({ bars: 8, loopLengthSec: 32, beatSec: 1 })
    setFieldTempo(DEFAULT_BPM)
  })

  it('plans the lanes of a realign again over the new length', async () => {
    const host = createTestHost()
    const [first, second] = FACTORY_SAMPLES
    await call(host, 'add_strokes', {
      strokes: [
        { soundId: first.id, startSec: 0, durationSec: 2 },
        { soundId: second.id, startSec: 4, durationSec: 2 },
      ],
    })
    await call(host, 'set_realign', { every: '1h' })
    await call(host, 'set_length', { bars: 32 })
    const { realign } = await call(host, 'get_state')
    expect(realign.lanes[0].lengthSec).toBe(64)
    expect(realign.lanes[1].lengthSec).toBeGreaterThan(64)
    expect(realign.lanes[1].lengthSec).toBeLessThanOrEqual(80)
  })

  it('refuses bars and duplicate together, a length a piece cannot be, and a doubling past the longest', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_length', { bars: 8, duplicate: true })).toContain('not both')
    for (const bars of [0, 257, 2.5, '16']) {
      expect(await refusal(host, 'set_length', { bars })).toContain('bars')
    }
    expect(host.arrangement.bars).toBe(16)
    await call(host, 'set_length', { bars: 200 })
    // 200 bars are 400 s a pass: an export of 64 minutes has room for nine.
    expect((await call(host, 'get_state')).export).toMatchObject({ maxPasses: 9 })
    expect(await refusal(host, 'set_length', { duplicate: true })).toContain('past the 256')
    expect(host.arrangement.bars).toBe(200)
  })
})

describe('set_time', () => {
  afterEach(() => {
    // How the field is read, its signature, its bars and its grid are the module's own: the next test starts from a new piece's.
    setFieldTime('time', DEFAULT_SIGNATURE)
    setFieldBars(DEFAULT_BARS)
    setFieldTempo(DEFAULT_BPM)
    setFieldGrid(defaultGrid())
  })

  /** What the tool says of the time, without what it says of the loop and the strokes beside it. */
  const timeOf = ({ loopLengthSec: _loop, strokes: _strokes, ...time }: Record<string, any>) => time

  it('reads all of it when called with nothing: a fresh piece is read by time, in four four, with a grid that is not drawn', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_time')).toMatchObject({
      by: 'time',
      signature: '4/4',
      barBeats: 4,
      bars: 16,
      mostBars: 256,
      bpm: 120,
      grid: { step: '1/4', triplets: false, snap: true, label: '1/4', drawn: false },
      // Read by time a stroke lands on the beat, always.
      snapSec: 0.5,
      landsOn: true,
      loopLengthSec: 32,
      strokes: 0,
    })
    expect(host.arrangement.undoSteps).toHaveLength(0)
  })

  it('switches the piece to bpm as one undo step, and undo puts it back', async () => {
    const host = createTestHost()
    await paint(host, 4)
    const steps = host.arrangement.undoSteps.length
    const time = await call(host, 'set_time', { by: 'bpm' })
    expect(time).toMatchObject({ by: 'bpm', signature: '4/4', bars: 16, loopLengthSec: 32, strokes: 1 })
    // The grid is drawn now, and it is what a stroke lands on.
    expect(time.grid).toMatchObject({ step: '1/4', drawn: true })
    expect(host.arrangement.time.by).toBe('bpm')
    expect(host.arrangement.undoSteps).toHaveLength(steps + 1)
    expect(host.arrangement.undoLabel).toBe('Read the piece in bars')
    // Nothing that sounds changed.
    expect(starts(host)).toEqual([4])

    // Asked for again, it is no step.
    await call(host, 'set_time', { by: 'bpm' })
    expect(host.arrangement.undoSteps).toHaveLength(steps + 1)

    expect(await call(host, 'undo')).toMatchObject({ undone: 1, strokes: 1, canUndo: true, canRedo: true })
    expect(host.arrangement.time.by).toBe('time')
    expect(await call(host, 'set_time')).toMatchObject({ by: 'time', grid: { drawn: false } })
    // And back by time is a step of its own.
    await call(host, 'redo')
    expect(await call(host, 'set_time', { by: 'time' })).toMatchObject({ by: 'time', signature: '4/4' })
    expect(host.arrangement.undoLabel).toBe('Read the piece in seconds')
  })

  it('sets a signature on a piece read by time and reads it in bars, both in one undo step', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_time', { signature: '3/4' })).toMatchObject({
      by: 'bpm',
      signature: '3/4',
      barBeats: 3,
      // The count of bars is kept: sixteen of three are 48 beats, 24 s at 120.
      bars: 16,
      mostBars: 341,
      loopLengthSec: 24,
      grid: { drawn: true },
    })
    expect(host.arrangement.time).toEqual({ by: 'bpm', signature: { beats: 3, unit: 4 } })
    expect(host.arrangement.undoSteps).toHaveLength(1)
    expect(await call(host, 'undo')).toEqual({ undone: 1, strokes: 0, canUndo: false, canRedo: true })
    expect(await call(host, 'set_time')).toMatchObject({ by: 'time', signature: '4/4', barBeats: 4, bars: 16, mostBars: 256, loopLengthSec: 32 })
  })

  it('takes as many bars of the new signature as hold what is painted, with every stroke on its beat', async () => {
    const host = createTestHost()
    // The second stroke ends on the end of the piece: beat 64.
    await paint(host, 4, 30)
    const steps = host.arrangement.undoSteps.length
    // Sixteen bars of three would end at beat 48: twenty two hold 64.
    expect(await call(host, 'set_time', { signature: '3/4' })).toMatchObject({ signature: '3/4', bars: 22, loopLengthSec: 33, strokes: 2 })
    expect(starts(host)).toEqual([4, 30])
    expect(host.arrangement.undoSteps).toHaveLength(steps + 1)
    await call(host, 'undo')
    expect(host.arrangement.bars).toBe(16)
    expect(host.arrangement.time).toEqual({ by: 'time', signature: { beats: 4, unit: 4 } })
    expect(starts(host)).toEqual([4, 30])
  })

  it('keeps the piece read by time when by says so with the signature', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_time', { signature: '3/4', by: 'time' })).toMatchObject({
      by: 'time',
      signature: '3/4',
      barBeats: 3,
      mostBars: 341,
      grid: { drawn: false },
      snapSec: 0.5,
      landsOn: true,
    })
    expect(host.arrangement.undoSteps).toHaveLength(1)
  })

  it('reads a piece in bars for the signature it already has, and takes one a list would not offer', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_time', { signature: '4/4' })).toMatchObject({ by: 'bpm', signature: '4/4', bars: 16 })
    expect(host.arrangement.undoSteps).toHaveLength(1)
    // Seven eighths are three and a half beats: 256 bars of four hold 292 of them.
    expect(await call(host, 'set_time', { signature: '7/8' })).toMatchObject({ by: 'bpm', signature: '7/8', barBeats: 3.5, mostBars: 292 })
    expect(await call(host, 'set_time', { signature: '6 8' })).toMatchObject({ signature: '6/8', barBeats: 3 })
  })

  it('refuses a signature the piece cannot take, and says what one is', async () => {
    const host = createTestHost()
    for (const signature of ['5/3', '0/4', '33/4', '32/2', 'waltz', '3', '']) {
      const said = await refusal(host, 'set_time', { signature })
      expect(said, signature).toContain(`"${signature}" is no time signature the piece can take`)
      expect(said, signature).toContain('written as "3/4"')
    }
    expect(await refusal(host, 'set_time', { signature: 34 })).toContain('signature')
    expect(await refusal(host, 'set_time', { by: 'beats' })).toContain('by')
    expect(host.arrangement.time).toEqual({ by: 'time', signature: { beats: 4, unit: 4 } })
    expect(host.arrangement.undoSteps).toHaveLength(0)
  })

  it('refuses the grid while the piece is read by time, and leaves the grid as it was', async () => {
    const host = createTestHost()
    for (const args of [{ grid: '1/16' }, { triplets: true }, { snap: false }, { grid: '1/8', by: 'time' }]) {
      expect(await refusal(host, 'set_time', args), JSON.stringify(args)).toContain('only while the piece is read by bpm')
    }
    expect(host.page.grid).toEqual(defaultGrid())
    // Asked to be read by time in the same call, a piece read by bpm refuses it too, and stays as it is.
    await call(host, 'set_time', { by: 'bpm' })
    expect(await refusal(host, 'set_time', { by: 'time', grid: '1/16' })).toContain('only while the piece is read by bpm')
    expect(host.arrangement.time.by).toBe('bpm')
    expect(host.page.grid).toEqual(defaultGrid())
    expect(await refusal(host, 'set_time', { grid: '1/3' })).toContain('grid')
    expect(await refusal(host, 'set_time', { snap: 'off' })).toContain('snap')
  })

  it('takes the grid together with by "bpm", or with a signature, which reads the piece in bars', async () => {
    const host = createTestHost()
    const time = await call(host, 'set_time', { by: 'bpm', grid: '1/16', triplets: true })
    expect(time).toMatchObject({
      by: 'bpm',
      grid: { step: '1/16', triplets: true, snap: true, label: '1/16T', drawn: true },
      // A sixteenth triplet is a sixth of a beat: a twelfth of a second at 120.
      snapSec: 0.0833,
      landsOn: true,
    })
    expect(host.page.grid).toEqual({ step: '1/16', triplet: true, snap: true })

    const other = createTestHost()
    expect(await call(other, 'set_time', { signature: '6/8', grid: '1/8' })).toMatchObject({
      by: 'bpm',
      signature: '6/8',
      grid: { step: '1/8', triplets: false, snap: true, label: '1/8', drawn: true },
      snapSec: 0.25,
    })
  })

  it('sets the step, the triplets and the snap each on its own, with no undo step for any of them', async () => {
    const host = createTestHost()
    await call(host, 'set_time', { by: 'bpm' })
    const history = { canUndo: host.arrangement.snapshot.canUndo, steps: host.arrangement.undoSteps.length }
    expect(history).toEqual({ canUndo: true, steps: 1 })

    expect((await call(host, 'set_time', { grid: '2 bars' })).grid).toEqual({ step: '2 bars', triplets: false, snap: true, label: '2 bars', drawn: true })
    // Two bars of four are eight beats: four seconds.
    expect(await call(host, 'set_time')).toMatchObject({ snapSec: 4, landsOn: true })
    expect((await call(host, 'set_time', { grid: '1/8' })).grid).toMatchObject({ step: '1/8', triplets: false, snap: true })
    expect((await call(host, 'set_time', { triplets: true })).grid).toMatchObject({ step: '1/8', triplets: true, snap: true, label: '1/8T' })
    // With the snap off the step is still a step, and nothing lands on it.
    expect(await call(host, 'set_time', { snap: false })).toMatchObject({
      grid: { step: '1/8', triplets: true, snap: false, label: '1/8T', drawn: true },
      snapSec: 0.1667,
      landsOn: false,
    })
    expect(host.page.grid).toEqual({ step: '1/8', triplet: true, snap: false })
    expect({ canUndo: host.arrangement.snapshot.canUndo, steps: host.arrangement.undoSteps.length }).toEqual(history)

    // Undo takes back how the piece is read, not the grid: it is this browser's own, like the zoom.
    await call(host, 'undo')
    expect(await call(host, 'set_time')).toMatchObject({
      by: 'time',
      grid: { step: '1/8', triplets: true, snap: false, drawn: false },
      snapSec: 0.5,
      landsOn: true,
    })
  })

  it('says the same of the time as get_state does', async () => {
    const host = createTestHost()
    expect((await call(host, 'get_state')).transport.time).toEqual(timeOf(await call(host, 'set_time')))
    const set = await call(host, 'set_time', { signature: '3/4', grid: '1/8', triplets: true, snap: false })
    const { transport } = await call(host, 'get_state')
    expect(transport.time).toEqual(timeOf(set))
    expect(transport.time).toMatchObject({ by: 'bpm', signature: '3/4', barBeats: 3, mostBars: 341, landsOn: false })
    expect(transport.snapSec).toBe(transport.time.snapSec)
  })

  it('starts each new piece on the grid a browser starts on', async () => {
    const host = createTestHost()
    await call(host, 'set_time', { by: 'bpm', grid: '1/32', snap: false })
    const next = createTestHost()
    expect(next.page.grid).toEqual(defaultGrid())
    expect(await call(next, 'set_time')).toMatchObject({ by: 'time', signature: '4/4', snapSec: 0.5, landsOn: true })
  })
})

describe('set_length, in bars of another signature', () => {
  afterEach(() => {
    setFieldTime('time', DEFAULT_SIGNATURE)
    setFieldBars(DEFAULT_BARS)
    setFieldGrid(defaultGrid())
  })

  it('takes as many bars of three as come to 1024 quarter notes, and refuses one more', async () => {
    const host = createTestHost()
    await call(host, 'set_time', { signature: '3/4' })
    // 1024 beats in threes: 341 bars, 511.5 s at 120.
    expect(await call(host, 'set_length', { bars: 341 })).toMatchObject({ bars: 341, loopLengthSec: 511.5 })
    expect(await refusal(host, 'set_length', { bars: 342 })).toBe('A piece in 3/4 can be 341 bars at most: bars was 342.')
    expect(host.arrangement.bars).toBe(341)
    // More than four four allows is a length here.
    expect(await call(host, 'set_length', { bars: 300 })).toMatchObject({ bars: 300, loopLengthSec: 450 })
  })

  it('refuses in four four what only a shorter bar has room for', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_length', { bars: 300 })).toBe('A piece in 4/4 can be 256 bars at most: bars was 300.')
    expect(host.arrangement.bars).toBe(16)
  })

  it('doubles a piece of three four up to its own most, and says that most when it refuses', async () => {
    const host = createTestHost()
    await call(host, 'set_time', { signature: '3/4' })
    await call(host, 'set_length', { bars: 170 })
    expect(await call(host, 'set_length', { duplicate: true })).toMatchObject({ bars: 340 })
    expect(await refusal(host, 'set_length', { duplicate: true })).toContain('past the 341')
    expect(host.arrangement.bars).toBe(340)
  })
})

describe('set_link', () => {
  it('says Link is not there in a browser tab, and refuses to switch it', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_link')).toEqual({ link: { status: 'absent' }, bpm: 120 })
    expect(await refusal(host, 'set_link', { enabled: true })).toContain('desktop app')
  })

  it('says so when the desktop app has no Link to offer', async () => {
    const host = createTestHost()
    host.page.link.status = 'unavailable'
    expect(await refusal(host, 'set_link', { audio: true })).toContain('built without Link')
  })

  it('joins the session, flips its two switches, and reports how it stands', async () => {
    const host = createTestHost()
    host.page.link.status = 'off'
    expect(await call(host, 'set_link', { enabled: true, startStopSync: true })).toEqual({
      link: { status: 'on', peers: 0, sessionBpm: 120, startStopSync: true, audio: 'off' },
      bpm: 120,
    })
    expect((await call(host, 'set_link', { audio: true })).link).toMatchObject({ audio: 'waiting' })
    // What the header's cell shows is in the report when there is something to say.
    Object.assign(host.page.link, { peers: 2, unfollowedBpm: 300, offsetBeats: -0.25, waiting: true })
    expect((await call(host, 'set_link')).link).toMatchObject({
      peers: 2,
      notFollowingBpm: 300,
      beatsAheadOfTheBar: -0.25,
      waitingForTheBar: true,
    })
    // A program is named only once it sends under a name: none named, no list.
    expect((await call(host, 'set_link')).link).not.toHaveProperty('programs')
    Object.assign(host.page.link, { named: ['Studio'] })
    expect((await call(host, 'set_link')).link).toMatchObject({ peers: 2, programs: ['Studio'] })
    expect((await call(host, 'set_link', { enabled: false })).link).toMatchObject({ status: 'off' })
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

describe('answer_loop_offer', () => {
  afterEach(() => {
    setFieldTime('time', DEFAULT_SIGNATURE)
    setFieldBars(DEFAULT_BARS)
    setFieldTempo(DEFAULT_BPM)
  })

  /** A host whose library has Rain, 45 seconds long, and Rain laid whole at `startSec` by add_strokes. */
  async function dropped(startSec = 0, soundSec = 45) {
    const host = createTestHost({ library: [{ id: 7, name: 'Rain', url: '/samples/rain.wav' }] })
    host.page.sampleInfo = new Map([[7, { peaks: null, analysis: null, durationSec: soundSec }]])
    const laid = await call(host, 'add_strokes', { strokes: [{ soundId: 7, startSec }] })
    return { host, laid, strokeId: laid.painted[0].strokeId as string }
  }
  const span = (host: TestHost, strokeId: string) => {
    const stroke = host.arrangement.strokes.find((each) => each.id === strokeId)
    return stroke && [stroke.startSec, stroke.durationSec]
  }

  it('has a title short enough for the guide and says whose the answer is', () => {
    const tool = AGENT_TOOLS.find((each) => each.name === 'answer_loop_offer')!
    expect(tool.title.length).toBeLessThanOrEqual(50)
    expect(tool.description).toContain('The answer is the person\'s')
    expect(tool.description).toContain('Extend the loop, or Keep the loop')
  })

  it('is raised by a stroke laid whole that runs past the end of the loop, and told with the stroke', async () => {
    const { host, laid, strokeId } = await dropped()
    // The stroke is cut at the end of the loop, as a drop leaves it.
    expect(span(host, strokeId)).toEqual([0, 32])
    expect(laid.loopOffer).toEqual({
      strokeId,
      soundId: 7,
      name: 'Rain',
      soundSec: 45,
      bars: 16,
      loopLengthSec: 32,
      extendedBars: 23,
      extendedLoopLengthSec: 46,
    })
    expect(laid.ask).toContain('answer_loop_offer')
    // The person sees the same offer in the top bar, and get_state has it.
    expect(host.loopOffers.strokeId).toBe(strokeId)
    const state = await call(host, 'get_state')
    expect(state.timeline.loopOffer).toEqual(laid.loopOffer)
    expect(state.hints.join(' ')).toContain('answer_loop_offer')
  })

  it('is raised by a sound that fits in the loop and is laid where it runs past its end', async () => {
    // Twenty seconds from 16 end at 36: eighteen bars.
    const { host, laid, strokeId } = await dropped(16, 20)
    expect(span(host, strokeId)).toEqual([16, 16])
    expect(laid.loopOffer).toMatchObject({ soundSec: 20, bars: 16, extendedBars: 18, extendedLoopLengthSec: 36 })
    expect(await call(host, 'answer_loop_offer', { extend: true })).toMatchObject({ answered: 'extended', bars: 18 })
    expect(span(host, strokeId)).toEqual([16, 20])
  })

  it('is not raised by a stroke painted to a length, nor by a sound the loop has room for', async () => {
    const host = createTestHost({ library: [{ id: 7, name: 'Rain', url: '/samples/rain.wav' }] })
    host.page.sampleInfo = new Map([[7, { peaks: null, analysis: null, durationSec: 45 }]])
    const painted = await call(host, 'add_strokes', { strokes: [{ soundId: 7, startSec: 0, durationSec: 32 }] })
    expect(painted.loopOffer).toBeUndefined()
    expect(host.loopOffers.strokeId).toBeNull()
    const { host: short, laid } = await dropped(0, 8)
    expect(laid.loopOffer).toBeUndefined()
    expect(short.loopOffers.strokeId).toBeNull()
    const state = await call(short, 'get_state')
    expect(state.timeline.loopOffer).toBeUndefined()
    expect(state.hints.join(' ')).not.toContain('answer_loop_offer')
  })

  it('extends the loop: the piece holds the whole sound, the stroke is as long as it, and one undo takes both back', async () => {
    const { host, strokeId } = await dropped(8)
    const steps = host.arrangement.undoSteps.length
    const result = await call(host, 'answer_loop_offer', { extend: true })
    // 45 seconds from 8 end at 53: twenty seven bars.
    expect(result).toMatchObject({
      answered: 'extended',
      bars: 27,
      loopLengthSec: 54,
      offer: { strokeId, bars: 16, loopLengthSec: 32, extendedBars: 27, extendedLoopLengthSec: 54 },
      stroke: { strokeId, startSec: 8, durationSec: 45 },
      strokes: 1,
    })
    expect(host.arrangement.bars).toBe(27)
    expect(span(host, strokeId)).toEqual([8, 45])
    expect(host.arrangement.undoSteps).toHaveLength(steps + 1)
    // The note is gone, for the person and for get_state alike.
    expect(host.loopOffers.strokeId).toBeNull()
    expect((await call(host, 'get_state')).timeline.loopOffer).toBeUndefined()
    await call(host, 'undo')
    expect(host.arrangement.bars).toBe(16)
    expect(span(host, strokeId)).toEqual([8, 24])
    expect((await call(host, 'get_state')).timeline.loopOffer).toBeUndefined()
  })

  it('keeps the loop: nothing changes, and the note goes', async () => {
    const { host, strokeId } = await dropped()
    const steps = host.arrangement.undoSteps.length
    expect(await call(host, 'answer_loop_offer', { extend: false })).toMatchObject({
      answered: 'kept',
      bars: 16,
      loopLengthSec: 32,
      stroke: { strokeId, startSec: 0, durationSec: 32 },
    })
    expect(host.arrangement.undoSteps).toHaveLength(steps)
    expect(host.loopOffers.strokeId).toBeNull()
  })

  it('says a sound longer than the longest piece is still cut at its end', async () => {
    const { host, laid, strokeId } = await dropped(0, 600)
    expect(laid.loopOffer).toMatchObject({ extendedBars: 256, extendedLoopLengthSec: 512, stillCutAtEnd: true })
    expect(await call(host, 'answer_loop_offer', { extend: true })).toMatchObject({ bars: 256, stroke: { durationSec: 512 } })
    expect(span(host, strokeId)).toEqual([0, 512])
  })

  it('is refused in a sentence when no offer is up, and once the stroke was given its length by hand', async () => {
    const fresh = createTestHost()
    expect(await refusal(fresh, 'answer_loop_offer', { extend: true })).toContain('No offer to extend the loop is up')
    const { host, strokeId } = await dropped()
    await call(host, 'update_strokes', { updates: [{ strokeId, durationSec: 16 }] })
    expect((await call(host, 'get_state')).timeline.loopOffer).toBeUndefined()
    expect(await refusal(host, 'answer_loop_offer', { extend: true })).toContain('set_length makes the piece longer')
    expect(host.arrangement.bars).toBe(16)
  })

  it('needs an answer: extend is not left out', async () => {
    const { host } = await dropped()
    expect(await refusal(host, 'answer_loop_offer')).toContain('extend')
    expect(host.loopOffers.strokeId).not.toBeNull()
  })

  it('asks about the last of several strokes laid whole in one call', async () => {
    const host = createTestHost({
      library: [
        { id: 7, name: 'Rain', url: '/samples/rain.wav' },
        { id: 8, name: 'Sea', url: '/samples/sea.wav' },
      ],
    })
    host.page.sampleInfo = new Map([
      [7, { peaks: null, analysis: null, durationSec: 45 }],
      [8, { peaks: null, analysis: null, durationSec: 70 }],
    ])
    const laid = await call(host, 'add_strokes', {
      strokes: [
        { soundId: 8, startSec: 0 },
        { soundId: 7, startSec: 0 },
        { soundId: 7, startSec: 4, durationSec: 2 },
      ],
    })
    expect(laid.loopOffer).toMatchObject({ soundId: 7, strokeId: laid.painted[1].strokeId, extendedBars: 23 })
  })
})
