// What is pressed on a remote, run on the main station: two stations with a
// page each on the line the tests keep in memory, the main one with the tools
// behind it.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { onToolActivity, type ToolActivity } from '@/agent/run'
import type { ToolOutcome } from '@/agent/tool'
import { agentTool } from '@/agent/tools'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { WALK_PART_BYTES, walkParts } from '@/audio/walk-catch'
import { ACK_WAIT_MS, HELD_AGAIN_MS, PRESS_LIFE_MS } from './commands'
import { createTestPages, type TestPages, type TestMainPage, type TestRemotePage } from './page-testing'
import { testStroke } from './piece-testing'

/** Lets the line deliver, what is being packed finish and the tools run. */
const settle = (ms = 600) => vi.advanceTimersByTimeAsync(ms)

/** A promise's outcome once it has one: `value` stays undefined until then. */
function watch<T>(promise: Promise<T>): { value: T | undefined } {
  const seen: { value: T | undefined } = { value: undefined }
  void promise.then((value) => {
    seen.value = value
  })
  return seen
}

function refusal(outcome: ToolOutcome | undefined): string {
  if (!outcome || outcome.ok) throw new Error('the call was not refused')
  return outcome.error
}

function result(outcome: ToolOutcome | undefined): Record<string, any> {
  if (!outcome) throw new Error('the call has not been answered')
  if (!outcome.ok) throw new Error(`the call was refused: ${outcome.error}`)
  return outcome.result as Record<string, any>
}

/** A main station and one remote of it, attached and in step. */
async function pair(options: Parameters<TestPages['main']>[0] = {}): Promise<{ main: TestMainPage; remote: TestRemotePage }> {
  const main = stations.main(options)
  const remote = stations.remote('phone', main)
  await settle()
  return { main, remote }
}

/** Makes a tool take `ms` on whatever host runs it, and answer `{ slow: true }`. */
function slow(name: string, ms: number): void {
  vi.spyOn(agentTool(name)!, 'run').mockImplementation(
    () => new Promise((resolve) => setTimeout(() => resolve({ slow: true }), ms)),
  )
}

let stations: TestPages

beforeEach(() => {
  vi.useFakeTimers()
  // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
  vi.stubGlobal('CompressionStream', undefined)
  stations = createTestPages()
})

afterEach(() => {
  vi.restoreAllMocks()
  vi.useRealTimers()
  vi.unstubAllGlobals()
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('a call from a remote', () => {
  it('runs on the main station and comes back with what the tool answered', async () => {
    const { main, remote } = await pair()
    const answered = watch(remote.commands.call('set_transport', { state: 'playing' }))
    await settle()
    expect(result(answered.value)).toMatchObject({ state: 'playing', positionSec: 0, loop: true })
    expect(main.host.page.transport).toBe('playing')
    // Nothing ran here: the remote's own page stands as it stood.
    expect(remote.host.page.transport).toBe('stopped')
    expect(stations.said('ack')).toHaveLength(1)
  })

  it('hands back a refusal of the tool as the tool worded it', async () => {
    const { remote } = await pair()
    const answered = watch(remote.commands.call('undo', {}))
    await settle()
    expect(answered.value).toEqual({ ok: false, error: 'There is nothing to undo.' })
  })

  it('says which undo steps it left in the main station\'s history', async () => {
    const { main, remote } = await pair()
    const answered = watch(remote.commands.call('set_seed', { seed: 41 }, 'agent'))
    await settle()
    expect(result(answered.value)).toMatchObject({ seed: 41 })
    expect(answered.value?.steps).toEqual(main.host.arrangement.undoSteps)
    expect(answered.value?.steps).toHaveLength(1)
  })

  it('runs after the one sent before it when the line hands them over the other way round', async () => {
    const { main, remote } = await pair()
    stations.line.set({ delayMs: 50 })
    const first = watch(remote.commands.call('note_on', { notes: [60] }))
    stations.line.set({ delayMs: 0 })
    const second = watch(remote.commands.call('note_on', { notes: [62] }))
    await settle()
    expect(main.host.log.filter((line) => line.startsWith('note on'))).toEqual(['note on 60', 'note on 62'])
    // Each is answered for itself; neither waited for the other to end.
    expect(result(first.value).holding).toContain(60)
    expect(result(second.value).holding).toEqual([60, 62])
  })

  it('is refused by the check it is held against, and runs nothing', async () => {
    const line = 'Saving is done on the main station itself.'
    const { main, remote } = await pair({ check: (tool) => (tool === 'save_now' ? line : null) })
    const answered = watch(remote.commands.call('save_now', {}))
    await settle()
    expect(answered.value).toEqual({ ok: false, error: line })
    expect(main.host.log).not.toContain('save')
    // What the check lets through runs.
    const allowed = watch(remote.commands.call('set_theme', { theme: 'paper' }))
    await settle()
    expect(result(allowed.value)).toEqual({ theme: 'paper' })
  })

  it('is acknowledged at once and answered when the tool ends, however long that takes', async () => {
    const { remote } = await pair()
    slow('save_now', 12_000)
    const answered = watch(remote.commands.call('save_now', {}))
    await settle(100)
    expect(stations.said('ack')).toHaveLength(1)
    await settle(11_000)
    expect(answered.value).toBeUndefined()
    await settle(1500)
    expect(answered.value).toEqual({ ok: true, result: { slow: true } })
  })

  it('is run once when its id comes a second time', async () => {
    const { main, remote } = await pair()
    for (let time = 0; time < 2; time += 1) {
      remote.wire.send(
        { kind: 'call', id: 'phone-run-1:by-hand', tool: 'note_on', args: { notes: [60] }, pressedAt: Date.now(), by: 'person' },
        main.station,
      )
    }
    await settle()
    expect(main.host.log.filter((line) => line === 'note on 60')).toHaveLength(1)
  })
})

describe('who the main station tells of a call', () => {
  let heard: ToolActivity[]
  let stop: () => void

  beforeEach(() => {
    heard = []
    stop = onToolActivity((activity) => heard.push(activity))
  })

  afterEach(() => stop())

  it('lists an agent\'s call under the name of the station it came from', async () => {
    const { remote } = await pair()
    remote.commands.call('set_theme', { theme: 'paper' }, 'agent')
    await settle()
    expect(heard).toHaveLength(1)
    expect(heard[0]).toMatchObject({
      caller: 'station',
      agent: 'iPhone',
      tool: 'set_theme',
      arguments: { theme: 'paper' },
      outcome: { ok: true, result: { theme: 'paper' } },
    })
  })

  it('does not list what a person pressed', async () => {
    const { main, remote } = await pair()
    remote.commands.call('set_theme', { theme: 'paper' })
    await settle()
    expect(main.host.page.scheme).toBe('paper')
    expect(heard).toEqual([])
  })
})

describe('a call that cannot reach the main station', () => {
  it('ends at once, in a sentence, when there is no main station', async () => {
    const { main, remote } = await pair()
    remote.attachedTo = null
    const answered = watch(remote.commands.call('set_transport', { state: 'playing' }))
    await settle(0)
    expect(refusal(answered.value)).toContain('The main station is not there')
    expect(refusal(answered.value)).toContain('set_transport')
    expect(stations.said('call')).toEqual([])
    expect(main.host.page.transport).toBe('stopped')
  })

  it('ends in a sentence that names the main station when it is never acknowledged', async () => {
    const { main, remote } = await pair()
    main.close()
    const answered = watch(remote.commands.call('set_transport', { state: 'playing' }))
    await settle(ACK_WAIT_MS - 100)
    expect(answered.value).toBeUndefined()
    await settle(200)
    expect(refusal(answered.value)).toContain('Chrome on Mac')
    expect(refusal(answered.value)).toContain('8 seconds')
  })

  it('is not sent while the line is down, and does not happen when the line is back', async () => {
    const { main, remote } = await pair()
    stations.line.cut('phone')
    await settle(5000)
    const answered = watch(remote.commands.call('set_transport', { state: 'playing' }))
    await settle(0)
    expect(refusal(answered.value)).toContain('line')
    stations.line.restore('phone')
    await settle(3000)
    expect(stations.said('call')).toEqual([])
    expect(main.host.page.transport).toBe('stopped')
  })

  it('ends in a sentence when the line drops before the answer', async () => {
    const { remote } = await pair()
    slow('save_now', 12_000)
    const answered = watch(remote.commands.call('save_now', {}))
    await settle(1000)
    stations.line.cut('phone')
    await settle(0)
    expect(refusal(answered.value)).toContain('Chrome on Mac')
    expect(refusal(answered.value)).toContain('may have run')
  })

  it('ends in a sentence when the main station goes before the answer', async () => {
    const { remote } = await pair()
    slow('save_now', 12_000)
    const answered = watch(remote.commands.call('save_now', {}))
    await settle(1000)
    remote.attachedTo = null
    remote.moved()
    await settle(0)
    expect(refusal(answered.value)).toContain('Chrome on Mac')
    expect(refusal(answered.value)).toContain('went')
  })

  it('is not answered once its station has left', async () => {
    const { main, remote } = await pair()
    slow('save_now', 12_000)
    remote.commands.call('save_now', {})
    await settle(1000)
    main.lose('phone')
    await settle(12_000)
    expect(stations.said('answer')).toEqual([])
  })
})

describe('a press that arrives late', () => {
  it('is refused and does not happen', async () => {
    const { main, remote } = await pair()
    stations.line.set({ delayMs: 5000 })
    const answered = watch(remote.commands.call('note_on', { notes: [60] }))
    stations.line.set({ delayMs: 0 })
    await settle(5100)
    expect(refusal(answered.value)).toContain('too late')
    expect(main.host.log).not.toContain('note on 60')
    expect(PRESS_LIFE_MS).toBe(1500)
  })

  it('is run all the same when an agent called it: an agent waits for its answer', async () => {
    const { main, remote } = await pair()
    stations.line.set({ delayMs: 5000 })
    const answered = watch(remote.commands.call('note_on', { notes: [60] }, 'agent'))
    stations.line.set({ delayMs: 0 })
    await settle(5100)
    expect(main.host.log).toContain('note on 60')
    expect(answered.value).toMatchObject({ ok: true })
  })

  it('is run all the same when it carries part of a catch: a file\'s part starts nothing sounding', async () => {
    const { main, remote } = await pair()
    const file = Uint8Array.from({ length: WALK_PART_BYTES + 400 }, (_, index) => (index * 7) & 255)
    const parts = walkParts(file, { catchId: 'w1', mime: 'audio/webm', autoPlace: true })
    stations.line.set({ delayMs: 5000 })
    const first = watch(remote.commands.call('take_catch', parts[0]))
    stations.line.set({ delayMs: 0 })
    await settle(5100)
    expect(result(first.value)).toEqual({ partsIn: 1, parts: 2 })
    stations.line.set({ delayMs: 5000 })
    const second = watch(remote.commands.call('take_catch', parts[1]))
    stations.line.set({ delayMs: 0 })
    await settle(5100)
    // The whole catch is a take on the main station, and the remote is told which.
    expect(result(second.value)).toMatchObject({ kept: { name: 'Walk 1', placed: true } })
    expect(main.host.log).toEqual(expect.arrayContaining(['take catch w1 1/2', 'take catch w1 2/2']))
    expect(main.host.state().sounds.some((sound) => sound.source === 'take' && sound.name === 'Walk 1')).toBe(true)
    // A part is a thirtieth of what the line carries in one message.
    expect(JSON.stringify(parts[0]).length).toBeLessThan((4 * 1024 * 1024) / 30)
  })

  it('is run all the same when all it does is let go', async () => {
    const { main, remote } = await pair()
    remote.commands.call('note_on', { notes: [60] })
    await settle()
    // As a remote's own, pressed five seconds before it arrives.
    remote.wire.send(
      { kind: 'call', id: 'phone-run-1:late', tool: 'note_off', args: { notes: [60] }, pressedAt: Date.now() - 5000, by: 'person' },
      main.station,
    )
    await settle()
    expect(main.host.log).toContain('note off 60')
    const answer = stations.said('answer').find((each) => each.id === 'phone-run-1:late')
    expect(answer?.outcome).toMatchObject({ ok: true, result: { released: 1, holding: [] } })
  })

  it('is judged by the main station\'s clock, which the remote\'s may be far from', async () => {
    // The main station's clock is a minute ahead of the remote's, and the roster has measured it.
    const { remote } = await pair({ now: () => Date.now() + 60_000 })
    remote.offsetMs = 60_000
    const answered = watch(remote.commands.call('note_on', { notes: [60] }))
    await settle()
    expect(result(answered.value).holding).toEqual([60])
  })

  it('is not judged at all while the remote does not know the main station\'s clock yet', async () => {
    const { remote } = await pair({ now: () => Date.now() + 60_000 })
    remote.offsetMs = null
    const answered = watch(remote.commands.call('note_on', { notes: [60] }))
    await settle()
    expect(stations.said('call')[0].pressedAt).toBeNull()
    expect(result(answered.value).holding).toEqual([60])
  })
})

describe('what a remote holds on the main station', () => {
  it('is let go of when the main station loses the remote', async () => {
    const { main, remote } = await pair()
    const sound = main.host.state().sounds[0]
    remote.commands.call('note_on', { notes: [60, 64] })
    remote.commands.call('set_tape_speed', { speed: 1.04 })
    remote.commands.call('audition_sound', { soundId: sound.id })
    await settle()
    expect(main.host.page.tapeSpeed).toBe(1.04)
    expect(main.host.page.playingSampleId).toBe(sound.id)

    main.lose('phone')
    await settle()
    expect(main.host.log).toEqual(expect.arrayContaining(['note off 60', 'note off 64']))
    expect(main.host.page.tapeSpeed).toBe(1)
    expect(main.host.page.playingSampleId).toBeNull()
  })

  it('is left as it is when another remote goes', async () => {
    const { main, remote } = await pair()
    stations.remote('tablet', main, 'iPad')
    await settle()
    remote.commands.call('note_on', { notes: [60] })
    await settle()
    main.lose('tablet')
    await settle()
    expect(main.host.log).not.toContain('note off 60')
  })

  it('is let go of beyond what the remote says it still holds', async () => {
    const { main, remote } = await pair()
    remote.commands.call('note_on', { notes: [60, 64] })
    remote.commands.call('set_tape_speed', { speed: 1.04 })
    await settle()
    remote.wire.send({ kind: 'held', id: 'by-hand', notes: [60], audition: false, rides: [] }, main.station)
    await settle()
    expect(main.host.log).toContain('note off 64')
    expect(main.host.log).not.toContain('note off 60')
    expect(main.host.page.tapeSpeed).toBe(1)
    expect(stations.said('ack').map((ack) => ack.id)).toContain('by-hand')
  })

  it('is said first when the line is back, before the letting go that waited', async () => {
    const { main, remote } = await pair()
    remote.commands.call('note_on', { notes: [60, 64] })
    await settle()
    stations.line.cut('phone')
    await settle(5000)
    const answered = watch(remote.commands.call('note_off', { notes: [64] }))
    await settle(1000)
    expect(answered.value).toBeUndefined()

    stations.line.restore('phone')
    await settle()
    expect(stations.said('held')).toHaveLength(1)
    expect(stations.said('held')[0]).toMatchObject({ notes: [60], audition: false, rides: [] })
    const order = stations.line.relayed
      .filter(({ message }) => message.from === 'phone' && (message.body.kind === 'held' || message.body.kind === 'call'))
      .map(({ message }) => `${message.body.kind} ${String(message.body.tool ?? '')}`.trim())
    expect(order).toEqual(['call note_on', 'held', 'call note_off'])
    expect(main.host.log).toContain('note off 64')
    expect(main.host.log).not.toContain('note off 60')
    // Six seconds after it was pressed, and run: a letting go is never too late.
    expect(result(answered.value)).toMatchObject({ holding: [60] })
  })

  it('is said again until the main station has it, when a letting go went unacknowledged', async () => {
    const { main, remote } = await pair()
    remote.commands.call('note_on', { notes: [60] })
    await settle()
    // The main station's own line drops: what is sent to it meanwhile is lost.
    stations.line.cut('main')
    remote.commands.call('note_off', { notes: [60] })
    await settle(HELD_AGAIN_MS * 2 + 500)
    expect(stations.said('held').length).toBeGreaterThanOrEqual(2)
    expect(main.host.log).not.toContain('note off 60')

    stations.line.restore('main')
    await settle(HELD_AGAIN_MS + 500)
    expect(main.host.log).toContain('note off 60')
    const said = stations.said('held').length
    await settle(HELD_AGAIN_MS * 3)
    expect(stations.said('held')).toHaveLength(said)
  })
})

describe('taking back the edit just made', () => {
  /** Paints one stroke on the remote and lets it reach the main station. */
  async function paint(remote: TestRemotePage, id: string, startSec: number) {
    remote.host.arrangement.commit([...remote.host.arrangement.strokes, testStroke(id, startSec)], 'Paint stroke')
    await settle()
  }

  const ids = (station: TestMainPage | TestRemotePage) => station.host.arrangement.strokes.map((stroke) => stroke.id)

  it('undoes it on the main station while it is the last step, and leaves nothing to redo', async () => {
    const { main, remote } = await pair()
    await paint(remote, 'a', 0)
    const before = main.host.arrangement.undoSteps
    await paint(remote, 'b', 6)
    expect(ids(main)).toEqual(['a', 'b'])

    const taken = watch(remote.commands.retract(remote.follower.lastStep()!))
    await settle()
    expect(taken.value).toEqual({ ok: true, result: null })
    expect(ids(main)).toEqual(['a'])
    expect(ids(remote)).toEqual(['a'])
    expect(main.host.arrangement.undoSteps).toEqual(before)
    expect(main.host.arrangement.snapshot.canRedo).toBe(false)
  })

  it('is refused when something else was done on the main station since', async () => {
    const { main, remote } = await pair()
    await paint(remote, 'a', 0)
    const n = remote.follower.lastStep()!
    main.host.arrangement.setAge(2)
    await settle()

    const taken = watch(remote.commands.retract(n))
    await settle()
    expect(refusal(taken.value)).toContain('no longer the last')
    expect(ids(main)).toEqual(['a'])
    expect(main.host.arrangement.snapshot.age).toBe(2)
  })

  it('names no step while the last one made here has not left yet', async () => {
    const { remote } = await pair()
    expect(remote.follower.lastStep()).toBeNull()
    remote.host.arrangement.commit([testStroke('a', 0)], 'Paint stroke')
    expect(remote.follower.lastStep()).toBeNull()
    await settle()
    expect(remote.follower.lastStep()).toEqual(expect.any(Number))
  })

  it('is refused at once while the line is down', async () => {
    const { remote } = await pair()
    await paint(remote, 'a', 0)
    stations.line.cut('phone')
    const taken = watch(remote.commands.retract(remote.follower.lastStep()!))
    await settle(0)
    expect(refusal(taken.value)).toContain('line')
    expect(stations.said('retract')).toEqual([])
  })
})

describe('undo and redo pressed on a remote', () => {
  it('step the main station\'s one history, and the remote\'s arrangement says what there is to undo there', async () => {
    const { main, remote } = await pair()
    expect(remote.host.arrangement.snapshot.canUndo).toBe(false)
    main.host.arrangement.setAge(2)
    main.status.changed()
    await settle()
    expect(remote.host.arrangement.snapshot.canUndo).toBe(true)
    expect(remote.host.arrangement.snapshot.canRedo).toBe(false)

    remote.host.arrangement.undo()
    await settle()
    main.status.changed()
    await settle()
    expect(main.host.arrangement.snapshot.age).toBe(0)
    expect(remote.host.arrangement.snapshot.age).toBe(0)
    expect(remote.host.arrangement.snapshot.canUndo).toBe(false)
    expect(remote.host.arrangement.snapshot.canRedo).toBe(true)

    remote.host.arrangement.redo()
    await settle()
    expect(main.host.arrangement.snapshot.age).toBe(2)
    expect(remote.host.arrangement.snapshot.age).toBe(2)
  })
})
