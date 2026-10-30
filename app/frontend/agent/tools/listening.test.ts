// listen: the agent's ears in numbers. The real engine on the library's
// stand-in context makes no sound, so each ear the tool opens is handed, by
// hand, the chunks its worklet would post: a tone of a known pitch and level,
// and the tool is held to what it says of it.

import { afterEach, describe, expect, it, vi } from 'vitest'

import type { MeteredDevice } from '@kieranklaassen/live-mix'
import type { MockAudioWorkletNode } from '@kieranklaassen/live-mix/testing'

import { MASTER_LIMITER } from '@/audio/arrangement-score'
import type { ChannelEars, EffectChannel, LiveEngine } from '@/audio/live-engine'
import { LIMITER_LIFT_METER } from '@/audio/strip-tools'
import type { TakeRecorder } from '@/audio/take-recorder'
import { LOOP_LENGTH_SEC } from '@/audio/tempo'

import type { AgentHost } from '../host'
import { runTool } from '../run'
import { round, type ToolOutcome } from '../tool'
import { createTestHost } from '../testing'
import { createAudioTestHost, standIn, type AudioTestHost } from '../testing-engine'
import { agentTool } from './index'
import { AUDIO_HELD, AUDIO_OFF } from './shared'

// A tool's result is plain JSON; a test reads into it where it asserts.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Result = Record<string, any>

async function ok(host: AgentHost, name: string, args: unknown = {}): Promise<Result> {
  return answer(await runTool(host, name, args, 'script'))
}

function answer(outcome: ToolOutcome): Result {
  if (!outcome.ok) throw new Error(`The tool was refused: ${outcome.error}`)
  return outcome.result as Result
}

async function refused(host: AgentHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused: ${JSON.stringify(outcome.result)}`)
  return outcome.error
}

const RAIN = { id: 7, name: 'Rain', url: '/rain.wav' }
const SEA = { id: 8, name: 'Sea', url: '/sea.wav' }
const RATE = 48_000
const CHUNK = 4096

const engines: LiveEngine[] = []

async function audioHost(): Promise<AudioTestHost> {
  const made = await createAudioTestHost({ library: [RAIN, SEA], bareMaster: true })
  engines.push(made.engine)
  standIn(made.engine, made.context, 'tape-echo')
  return made
}

/** A host whose master is as a new piece has it: its plate first, its limiter last. */
async function platedHost(): Promise<AudioTestHost> {
  const made = await createAudioTestHost({ library: [RAIN, SEA] })
  engines.push(made.engine)
  return made
}

afterEach(async () => {
  vi.useRealTimers()
  vi.restoreAllMocks()
  for (const engine of engines.splice(0)) await engine.close()
})

/** What an ear is handed: the two sides at a frame. */
type Signal = (frame: number) => [number, number]

const amplitude = (db: number) => 10 ** (db / 20)
/** A sine on both sides alike, at a peak level in dBFS. */
const tone = (hz: number, db: number): Signal => {
  const peak = amplitude(db)
  return (frame) => {
    const value = peak * Math.sin((2 * Math.PI * hz * frame) / RATE)
    return [value, value]
  }
}
const SILENCE: Signal = () => [0, 0]

/** Hands an ear a stretch of signal in the chunks its worklet would post, from `fromSec` of the audio clock. */
function hand(ear: TakeRecorder, signal: Signal, seconds: number, fromSec = 0): void {
  const node = ear.node as unknown as MockAudioWorkletNode
  const first = Math.round(fromSec * RATE)
  const end = first + Math.round(seconds * RATE)
  for (let start = first; start < end; start += CHUNK) {
    const length = Math.min(CHUNK, end - start)
    const left = new Float32Array(length)
    const right = new Float32Array(length)
    for (let index = 0; index < length; index += 1) [left[index], right[index]] = signal(start + index)
    node.port.receive({ type: 'chunk', startFrame: start, channels: [left, right] })
  }
}

/**
 * Pins the timeline to the audio clock as a start or a jump would. The test host does not drive the
 * engine's transport, so a test says where the playhead landed: these tests hold the tool to what it does
 * with a pin, and the browser check to a seek and a start landing there. A listen that plays into its
 * place is pinned a lead-in before it.
 */
function pin(made: AudioTestHost, positionSec: number, contextTime = 0) {
  return vi.spyOn(made.engine.engine.transport, 'anchor', 'get').mockReturnValue({ contextTime, positionSec, iteration: 0 })
}

/** Every number in what the tool hands back is one: a level of silence is null, never minus infinity. */
function numbersAreNumbers(value: unknown, path = 'result'): void {
  if (typeof value === 'number') expect(Number.isFinite(value), path).toBe(true)
  else if (Array.isArray(value)) value.forEach((entry, index) => numbersAreNumbers(entry, `${path}[${index}]`))
  else if (value && typeof value === 'object') for (const [key, entry] of Object.entries(value)) numbersAreNumbers(entry, `${path}.${key}`)
}

interface Opened {
  channel: EffectChannel
  soundId: number | null
  ears: ChannelEars
}

/**
 * Starts a listen and waits until its ears are open and capturing. `sounds`
 * is then called for what each hears, the listened channel's own `out` last:
 * the tool answers once that has heard the whole stretch.
 */
async function listen(
  made: AudioTestHost,
  args: Result,
  sounds: (opened: Opened[]) => void | Promise<void>,
  { early = false }: { early?: boolean } = {},
): Promise<{ outcome: ToolOutcome; opened: Opened[] }> {
  const opened: Opened[] = []
  const open = made.engine.openEars.bind(made.engine)
  vi.spyOn(made.engine, 'openEars').mockImplementation(async (channel, sampleId, options) => {
    const ears = await open(channel, sampleId, options)
    if (ears) opened.push({ channel, soundId: sampleId ?? null, ears })
    return ears
  })
  // What the handler itself hands back, before the runner writes it as JSON.
  const handler = vi.spyOn(agentTool('listen')!, 'run')
  // Where it reads the timeline's place, its stretch begins: the ears have run a moment by then.
  const begun = vi.spyOn(made.engine, 'placeAt')
  const running = runTool(made.host, 'listen', args, 'script')
  // `early` hands the sound as soon as the ears run, before the stretch is begun.
  await vi.waitFor(() => (early ? expect(opened[0]?.ears.out.recording).toBe(true) : expect(begun).toHaveBeenCalled()))
  if (early) expect(begun).not.toHaveBeenCalled()
  begun.mockRestore()
  expect(opened[0]?.ears.out.recording).toBe(true)
  await sounds(opened)
  const outcome = await running
  numbersAreNumbers(await Promise.resolve(handler.mock.results.at(-1)?.value).catch(() => null))
  handler.mockRestore()
  vi.mocked(made.engine.openEars).mockRestore()
  return { outcome, opened }
}

/** A listen in which only the listened channel's output sounds; `lead` is how long it plays into its place first. */
async function hear(made: AudioTestHost, args: Result, signal: Signal, seconds = 1, lead = 0): Promise<Result> {
  const { outcome } = await listen(made, { seconds, ...args }, ([first]) => hand(first.ears.out, signal, seconds + lead))
  return answer(outcome)
}

describe('listen', () => {
  it('needs the audio engine', async () => {
    expect(await refused(createTestHost(), 'listen')).toBe(AUDIO_OFF)
  })

  it('says so when the browser is holding the sound back', async () => {
    const { host } = await audioHost()
    host.page.audio = { started: true, status: 'held', error: null }
    expect(await refused(host, 'listen')).toBe(AUDIO_HELD)
  })

  it('plays the piece, measures what goes out, and puts the timeline back', async () => {
    const made = await audioHost()
    const { host } = made
    expect(host.state().transport).toBe('stopped')
    let during = ''
    const { outcome, opened } = await listen(made, { seconds: 1 }, ([master]) => {
      during = host.state().transport
      hand(master.ears.out, tone(440, -12), 1)
    })
    const heard = answer(outcome)
    expect(during).toBe('playing')
    expect(host.state().transport).toBe('stopped')
    expect(heard).toMatchObject({
      heard: 'master',
      seconds: 1,
      timeline: { played: true },
      level: { peakDb: -12, averageDb: -15 },
      spectrum: { mostIn: 'lowMid', tones: [{ note: 'A4', cents: 0, inKey: expect.any(Boolean) }] },
      stereo: { widthDb: null, correlation: 1, balanceDb: 0 },
      notes: ['The timeline was played for this and is stopped again where it stood.'],
    })
    expect(heard.spectrum.tones[0].hz).toBeCloseTo(440, 0)
    expect(heard.spectrum.lowMid).toBeCloseTo(-15, 0)
    expect(heard.spectrum.brightnessHz).toBeGreaterThan(400)
    expect(heard.spectrum.brightnessHz).toBeLessThan(480)
    expect(heard.level.lufs).toBeGreaterThan(-20)
    expect(heard.level.lufs).toBeLessThan(-10)
    expect(heard.overTime.db.length).toBeGreaterThan(0)
    // Nothing is left on the channel: every ear is taken off and ended.
    for (const { ears } of opened) {
      expect(ears.out.recording).toBe(false)
      expect(ears.out.node.port.onmessage).toBeNull()
    }
  })

  it('leaves the timeline alone when it already plays, and when asked not to play it', async () => {
    const made = await audioHost()
    const { host } = made
    const still = await hear(made, { play: false }, tone(440, -12))
    expect(host.state().transport).toBe('stopped')
    expect(still.timeline).toEqual({ played: false })
    expect(still.notes).toBeUndefined()

    host.setTransport('playing')
    const playing = await hear(made, {}, tone(440, -12))
    expect(host.state().transport).toBe('playing')
    expect(playing.timeline.played).toBe(true)
    expect(playing.notes).toBeUndefined()
  })

  it('plays into the place it is told to listen from, and puts the playhead back where it stood', async () => {
    const made = await audioHost()
    const { host } = made
    host.seek(2)
    host.setTransport('paused')
    // It is played from a second before the place, and the stretch begins where the timeline reaches it.
    pin(made, 5)
    let during = -1
    const loudThenSoft: Signal = (frame) => (frame < RATE ? tone(440, -6)(frame) : tone(440, -30)(frame))
    const { outcome } = await listen(made, { seconds: 1, fromSec: 6 }, ([master]) => {
      during = host.state().playheadSec
      hand(master.ears.out, loudThenSoft, 2)
    })
    const heard = answer(outcome)
    expect(during).toBe(5)
    // Nothing of the lead-in is in what it measures.
    expect(heard.level.peakDb).toBe(-30)
    expect(heard.seconds).toBe(1)
    expect(heard.timeline).toEqual({ played: true, fromSec: 6, toSec: 7, leadInSec: 1, loopLengthSec: round(LOOP_LENGTH_SEC, 2) })
    expect(heard.notes).toEqual(['The timeline was played for this and is paused again where it stood.'])
    expect(host.state()).toMatchObject({ transport: 'paused', playheadSec: 2 })
  })

  it('puts the playhead nowhere where it is given no place: it plays from where the timeline stands', async () => {
    const made = await audioHost()
    const { host } = made
    host.seek(3)
    const seek = vi.spyOn(host, 'seek')
    pin(made, 3)
    const heard = await hear(made, {}, tone(440, -12))
    expect(seek).not.toHaveBeenCalled()
    expect(heard.timeline).toEqual({ played: true, fromSec: 3, toSec: 4, loopLengthSec: round(LOOP_LENGTH_SEC, 2) })
    expect(host.state()).toMatchObject({ transport: 'stopped', playheadSec: 3, startSec: 3 })
    // So whoever stops it meanwhile, once, has it where it stood.
    const { outcome } = await listen(made, { seconds: 1 }, ([master]) => {
      host.setTransport('stopped')
      hand(master.ears.out, tone(440, -12), 1)
    })
    expect(answer(outcome).notes[0]).toMatch(/^The timeline was played for this and was stopped by someone else meanwhile/)
    expect(host.state()).toMatchObject({ transport: 'stopped', playheadSec: 3, startSec: 3 })
    // Of a paused piece the place Stop comes back to stays theirs as well.
    host.setTransport('playing')
    host.setTransport('paused')
    await listen(made, { seconds: 1 }, ([master]) => {
      host.setTransport('stopped')
      hand(master.ears.out, tone(440, -12), 1)
    })
    expect(seek).not.toHaveBeenCalled()
    expect(host.state()).toMatchObject({ transport: 'stopped', startSec: 3 })
  })

  it('leads in no further than the loop has before the place, and not at all at its start or its end', async () => {
    const made = await audioHost()
    const { host } = made
    const seek = vi.spyOn(host, 'seek')
    // At the loop's start the pass before is other music, or none: it starts there as a Play does.
    pin(made, 0)
    const start = await hear(made, { fromSec: 0 }, tone(440, -12))
    expect(seek.mock.calls).toEqual([[0], [0]])
    expect(start.timeline).toEqual({ played: true, fromSec: 0, toSec: 1, loopLengthSec: round(LOOP_LENGTH_SEC, 2) })
    // Less than a second in, it plays from the start.
    seek.mockClear()
    const near = await hear(made, { fromSec: 0.4 }, tone(440, -12), 1, 0.4)
    expect(seek.mock.calls).toEqual([[0], [0]])
    expect(near.timeline).toMatchObject({ fromSec: 0.4, toSec: 1.4, leadInSec: 0.4 })
    // The loop's end is its start again.
    seek.mockClear()
    const end = await hear(made, { fromSec: LOOP_LENGTH_SEC }, tone(440, -12))
    expect(seek.mock.calls[0]).toEqual([LOOP_LENGTH_SEC])
    expect(end.timeline.leadInSec).toBeUndefined()
  })

  it('says where one listen was played into its place and the other started the timeline on it', async () => {
    const made = await audioHost()
    const { host, engine } = made
    host.seek(6)
    const pinned = pin(made, 6)
    // Started on the place from standing still, twice: like with like.
    await hear(made, {}, tone(440, -12))
    expect((await hear(made, {}, tone(440, -12))).change).toEqual({ sinceSec: expect.any(Number), same: true })
    // Played into the same place, it has what rang on from before it, and a sound that is new there has come in.
    pinned.mockReturnValue({ contextTime: 0, positionSec: 5, iteration: 0 })
    const led = await hear(made, { fromSec: 6 }, tone(440, -12), 1, 1)
    expect(led.timeline).toMatchObject({ fromSec: 6, toSec: 7, leadInSec: 1 })
    expect(led.change.note).toBe(
      'The last listen started the timeline on this place from standing still and this one did not: there the timeline was played into the place, or was already playing. So what rings on from before the place is in one and not in the other, and some of this is not what you changed. To compare like with like, give the same fromSec both times with the piece stopped.',
    )
    // Played into it both times, nothing is said.
    expect((await hear(made, { fromSec: 6 }, tone(440, -12), 1, 1)).change).toEqual({ sinceSec: expect.any(Number), same: true })
    // A piece that already plays has come to the place by playing: that is played into it as well.
    host.setTransport('playing')
    vi.spyOn(engine, 'placeAt').mockReturnValue({ positionSec: 6, loopSec: engine.placeAt(0).loopSec })
    const running = await hear(made, {}, tone(440, -12))
    expect(running.timeline).toMatchObject({ played: true, fromSec: 6, toSec: 7 })
    expect(running.change.note).toBeUndefined()
    // And started on the place again from standing still, it is said the other way round.
    host.setTransport('stopped')
    pinned.mockReturnValue({ contextTime: 0, positionSec: 6, iteration: 0 })
    expect((await hear(made, {}, tone(440, -12))).change.note).toBe(
      'This listen started the timeline on this place from standing still and the last one did not: there the timeline was played into the place, or was already playing. So what rings on from before the place is in one and not in the other, and some of this is not what you changed. To compare like with like, give the same fromSec both times with the piece stopped.',
    )
    // At the loop's start nothing leads in: started there from standing still twice is like with like,
    // and a piece that already plays and jumps there is not.
    host.seek(0)
    pinned.mockReturnValue({ contextTime: 0, positionSec: 0, iteration: 0 })
    await hear(made, { fromSec: 0 }, tone(440, -12))
    expect((await hear(made, { fromSec: 0 }, tone(440, -12))).change).toEqual({ sinceSec: expect.any(Number), same: true })
    host.setTransport('playing')
    const jumped = await hear(made, { fromSec: 0 }, tone(440, -12))
    expect(jumped.timeline.leadInSec).toBeUndefined()
    expect(jumped.change.note).toMatch(/^The last listen started the timeline on this place from standing still and this one did not: /)
  })

  it('leads into no place of a loop the timeline does not hold', async () => {
    const made = await audioHost()
    const { host, engine } = made
    // The transport still holds a loop of 4 s: a playhead put at 6 s lands where that loop has it, at its 2 s.
    engine.engine.transport.setLoop({ lengthSec: 4 })
    pin(made, 2)
    let during = -1
    const { outcome } = await listen(made, { seconds: 1, fromSec: 6 }, ([master]) => {
      during = host.state().playheadSec
      hand(master.ears.out, tone(440, -12), 1)
    })
    // It is put at the place itself: a second before it is another place of that loop.
    expect(during).toBe(6)
    expect(answer(outcome).timeline).toMatchObject({ fromSec: 2, toSec: 3 })
    expect(answer(outcome).timeline.leadInSec).toBeUndefined()
  })

  it('leaves the timeline to whoever stopped it meanwhile', async () => {
    const made = await audioHost()
    const { host } = made
    host.seek(3)
    const { outcome } = await listen(made, { seconds: 1, fromSec: 6 }, ([master]) => {
      // The person presses Stop twice while it listens: the playhead is theirs now.
      host.setTransport('stopped')
      host.setTransport('stopped')
      hand(master.ears.out, tone(440, -12), 1)
    })
    expect(host.state()).toMatchObject({ transport: 'stopped', playheadSec: 0 })
    expect(answer(outcome).notes).toEqual([
      'The timeline was played for this and was stopped by someone else meanwhile, so it is left as they have it. That was before the listen ended: the rest of the stretch is of the timeline standing still.',
    ])
    // One Stop comes back to where this put the playhead to play into its place. It is theirs there as
    // well: nothing is moved for them, and the answer says where the playhead was put and where it was.
    host.seek(3)
    const seek = vi.spyOn(host, 'seek')
    const once = await listen(made, { seconds: 1, fromSec: 6 }, ([master]) => {
      expect(host.state().playheadSec).toBe(5)
      host.setTransport('stopped')
      hand(master.ears.out, tone(440, -12), 1)
    })
    expect(seek.mock.calls).toEqual([[5]])
    expect(host.state()).toMatchObject({ transport: 'stopped', playheadSec: 5, startSec: 5 })
    expect(answer(once.outcome).notes).toEqual([
      'The timeline was played for this and was stopped by someone else meanwhile, so it is left as they have it. That was before the listen ended: the rest of the stretch is of the timeline standing still. This listen put the playhead at 5 s; before, it was last put at 3 s.',
    ])
    // Two Stops go to the start, and stay there where the listen had played from the start itself.
    host.seek(3)
    seek.mockClear()
    const twice = await listen(made, { seconds: 1, fromSec: 0.5 }, ([master]) => {
      host.setTransport('stopped')
      host.setTransport('stopped')
      hand(master.ears.out, tone(440, -12), 1)
    })
    expect(seek.mock.calls).toEqual([[0]])
    expect(host.state()).toMatchObject({ transport: 'stopped', playheadSec: 0, startSec: 0 })
    expect(answer(twice.outcome).notes[0]).toMatch(/so it is left as they have it\..* This listen put the playhead at 0 s; before, it was last put at 3 s\.$/)
    // Paused, the playhead is theirs where it stands, and the answer says the same.
    host.seek(3)
    const paused = await listen(made, { seconds: 1, fromSec: 6 }, ([master]) => {
      host.setTransport('paused')
      hand(master.ears.out, tone(440, -12), 1)
    })
    expect(host.state()).toMatchObject({ transport: 'paused', startSec: 5 })
    expect(answer(paused.outcome).notes).toEqual([
      'The timeline was played for this and was paused by someone else meanwhile, so it is left as they have it. That was before the listen ended: the rest of the stretch is of the timeline standing still. This listen put the playhead at 5 s; before, it was last put at 3 s.',
    ])
    // Where the playhead was put is where it stood, to the hundredth of a second, there is nothing to say.
    host.setTransport('stopped')
    host.seek(5.004)
    const near = await listen(made, { seconds: 1, fromSec: 6 }, ([master]) => {
      host.setTransport('stopped')
      hand(master.ears.out, tone(440, -12), 1)
    })
    expect(answer(near.outcome).notes).toEqual([
      'The timeline was played for this and was stopped by someone else meanwhile, so it is left as they have it. That was before the listen ended: the rest of the stretch is of the timeline standing still.',
    ])
  })

  it('lets the timeline play on for a take that began while it listened', async () => {
    const made = await audioHost()
    const { host } = made
    const { outcome } = await listen(made, { seconds: 1 }, ([master]) => {
      host.page.recording = { state: 'recording', error: null }
      hand(master.ears.out, tone(440, -12), 1)
    })
    expect(host.state().transport).toBe('playing')
    expect(answer(outcome).notes).toEqual(['The timeline was played for this, and a take began while it listened: it plays on for the take.'])
    // Played into a place it was given, the playhead was last put where this put it: that is said.
    const again = await audioHost()
    again.host.seek(3)
    const led = await listen(again, { seconds: 1, fromSec: 6 }, ([master]) => {
      again.host.page.recording = { state: 'recording', error: null }
      hand(master.ears.out, tone(440, -12), 1)
    })
    expect(again.host.state()).toMatchObject({ transport: 'playing', startSec: 5 })
    expect(answer(led.outcome).notes).toEqual([
      'The timeline was played for this, and a take began while it listened: it plays on for the take. This listen put the playhead at 5 s; before, it was last put at 3 s.',
    ])
  })

  it('leaves the timeline to a take that began while the ears were opened', async () => {
    const made = await audioHost()
    const { host } = made
    // With no place asked for it listens to what sounds, and does not answer the take's Record.
    const heard = await listen(
      made,
      { seconds: 1 },
      ([master]) => {
        host.page.recording = { state: 'arming', error: null }
        hand(master.ears.out, tone(440, -12), 1)
      },
      { early: true },
    )
    expect(answer(heard.outcome).timeline).toEqual({ played: false })
    expect(host.state().transport).toBe('stopped')
    // With a place asked for, the playhead stays under the take and the answer says so.
    host.page.recording = { state: 'idle', error: null }
    const seek = vi.spyOn(host, 'seek')
    const { outcome, opened } = await listen(
      made,
      { seconds: 1, fromSec: 2 },
      () => {
        host.page.recording = { state: 'recording', error: null }
      },
      { early: true },
    )
    expect(outcome).toMatchObject({ ok: false, error: expect.stringMatching(/^A take is being recorded/) })
    expect(seek).not.toHaveBeenCalled()
    expect(host.state().transport).toBe('stopped')
    // The ears are off, and the next listen is not held up by this one.
    for (const { ears } of opened) expect(ears.out.recording).toBe(false)
    host.page.recording = { state: 'idle', error: null }
    expect(await hear(made, {}, tone(440, -12))).toMatchObject({ seconds: 1 })
  })

  it('moves the playhead of a piece that plays, and says so', async () => {
    const made = await audioHost()
    const { host } = made
    host.setTransport('playing')
    // It jumps to a second before the place and plays into it.
    const pinned = pin(made, 5)
    const heard = await hear(made, { fromSec: 6 }, tone(440, -12), 1, 1)
    expect(host.state()).toMatchObject({ transport: 'playing', playheadSec: 5 })
    expect(heard.timeline).toMatchObject({ fromSec: 6, toSec: 7, leadInSec: 1 })
    expect(heard.notes).toEqual(['The piece was playing, so the playhead was moved to 5 s for this and plays on from there.'])
    // What sounded before the jump is another place of the piece: none of it is read with the stretch.
    // At the loop's start nothing leads in, and the stretch begins on the jump itself.
    pinned.mockReturnValue({ contextTime: 0.1, positionSec: 0, iteration: 0 })
    const from = Math.round(0.1 * RATE)
    const jump: Signal = (frame) => (frame < from ? tone(1000, -6)(frame) : tone(220, -12)(frame))
    // As in the page, the ears have what sounded before the jump in hand when the stretch is begun.
    const { outcome } = await listen(made, { seconds: 1, fromSec: 0 }, ([master]) => hand(master.ears.out, jump, 1.2), { early: true })
    expect(answer(outcome).spectrum.tones.map((each: { note: string }) => each.note)).toEqual(['A3'])
    // Led into its place, what the timeline played on the way there is what sounded before the stretch:
    // a tone that was going through the lead-in does not begin with a click.
    pinned.mockReturnValue({ contextTime: 0.1, positionSec: 5, iteration: 0 })
    const led = await listen(made, { seconds: 1, fromSec: 6 }, ([master]) => hand(master.ears.out, jump, 2.2), { early: true })
    expect(answer(led.outcome).timeline).toMatchObject({ fromSec: 6, toSec: 7, leadInSec: 1 })
    expect(answer(led.outcome).spectrum.tones.map((each: { note: string }) => each.note)).toEqual(['A3'])
    expect(answer(led.outcome).spectrum.high).toBe(-100)
    // A lead-in shorter than what is read as sounding before the stretch: that is read from the jump on,
    // with nothing of the other place and all of the lead-in.
    pinned.mockReturnValue({ contextTime: 0.1, positionSec: 0, iteration: 0 })
    const short = await listen(made, { seconds: 1, fromSec: 0.05 }, ([master]) => hand(master.ears.out, jump, 1.3), { early: true })
    expect(answer(short.outcome).timeline).toMatchObject({ fromSec: 0.05, toSec: 1.05, leadInSec: 0.05 })
    expect(answer(short.outcome).spectrum.tones.map((each: { note: string }) => each.note)).toEqual(['A3'])
    expect(answer(short.outcome).spectrum.high).toBe(-100)
    // A lead-in too short to say is not said.
    const least = await listen(made, { seconds: 1, fromSec: 0.004 }, ([master]) => hand(master.ears.out, jump, 1.2), { early: true })
    expect(answer(least.outcome).timeline).toMatchObject({ fromSec: 0, toSec: 1 })
    expect(answer(least.outcome).timeline.leadInSec).toBeUndefined()
  })

  it('keeps what the live input sounded before a jump: the input plays on through it', async () => {
    const made = await audioHost()
    const { host } = made
    host.setTransport('playing')
    // A jump to the loop's start, where nothing leads in: the stretch begins on the jump.
    pin(made, 0, 0.1)
    // A tone that was going before the jump and goes on after it is not read as beginning with a click.
    const { outcome } = await listen(made, { seconds: 1, fromSec: 0, channel: 'input' }, ([input]) => hand(input.ears.out, tone(100, -12), 1.2), { early: true })
    expect(answer(outcome).spectrum.high).toBe(-100)
  })

  it('leaves a timeline the person started while the ears were opened to the person', async () => {
    const made = await audioHost()
    const { host } = made
    const { outcome } = await listen(
      made,
      { seconds: 1 },
      ([master]) => {
        host.setTransport('playing')
        hand(master.ears.out, tone(440, -12), 1)
      },
      { early: true },
    )
    // It listened to the piece as it played, and did not take the Play for its own to stop.
    expect(answer(outcome).timeline.played).toBe(true)
    expect(answer(outcome).notes).toBeUndefined()
    expect(host.state().transport).toBe('playing')
  })

  it('plays nothing of a piece that took the field while the ears were opened', async () => {
    const made = await audioHost()
    const { host } = made
    const { outcome, opened } = await listen(made, { seconds: 1 }, () => host.newSession(), { early: true })
    expect(outcome).toEqual({ ok: false, error: 'Another piece took the field as this began to listen, so nothing was played: listen again.' })
    expect(host.state().transport).toBe('stopped')
    for (const { ears } of opened) expect(ears.out.recording).toBe(false)
  })

  it('reads what the ears caught before the stretch was begun', async () => {
    const made = await audioHost()
    const heard = await listen(made, { seconds: 1 }, ([master]) => hand(master.ears.out, tone(440, -12), 1), { early: true })
    expect(answer(heard.outcome)).toMatchObject({ seconds: 1, level: { peakDb: -12, averageDb: -15 } })
  })

  it('reads a hit on the first frame in full when it listens to what sounds now, as when it plays the timeline', async () => {
    const made = await audioHost()
    const { engine } = made
    // The ears have run for a tenth of a second when the stretch begins, and a tone begins there at its peak.
    ;(engine.context as unknown as { currentTime: number }).currentTime = 0.1
    const from = Math.round(0.1 * RATE)
    const begins: Signal = (frame) => (frame < from ? [0, 0] : tone(100, -12)(frame - from + RATE / 400))
    const now = await listen(made, { seconds: 1, play: false }, ([master]) => hand(master.ears.out, begins, 1.2))
    vi.spyOn(engine.engine.transport, 'anchor', 'get').mockReturnValue({ contextTime: 0.1, positionSec: 0, iteration: 0 })
    const played = await listen(made, { seconds: 1 }, ([master]) => hand(master.ears.out, begins, 1.2))
    const high = answer(now.outcome).spectrum.high
    expect(high).toBeGreaterThan(-90)
    expect(Math.abs(high - answer(played.outcome).spectrum.high)).toBeLessThan(0.5)
  })

  it('begins the stretch where the timeline was pinned to the audio clock, to the frame', async () => {
    const made = await audioHost()
    const { engine } = made
    // The timeline starts half a second after the ears: what they caught before is not of the stretch.
    const pinned = pin(made, 0, 0.5)
    const loudThenSoft = (at: number): Signal => (frame) => (frame < RATE * at ? tone(440, -6)(frame) : tone(440, -30)(frame))
    const { outcome } = await listen(made, { seconds: 1 }, ([master]) => hand(master.ears.out, loudThenSoft(0.5), 1.5))
    const heard = answer(outcome)
    expect(heard.level.peakDb).toBe(-30)
    expect(heard.seconds).toBe(1)
    expect(heard.timeline).toMatchObject({ played: true, fromSec: 0, toSec: 1 })
    // Played into its place, the stretch begins a lead-in after the pin, at the speed the tape runs at.
    pinned.mockReturnValue({ contextTime: 0.5, positionSec: 5, iteration: 0 })
    const led = await listen(made, { seconds: 1, fromSec: 6 }, ([master]) => hand(master.ears.out, loudThenSoft(1.5), 2.5))
    expect(answer(led.outcome).level.peakDb).toBe(-30)
    expect(answer(led.outcome).timeline).toMatchObject({ played: true, fromSec: 6, toSec: 7, leadInSec: 1 })
    engine.engine.transport.setRate(2)
    const fast = await listen(made, { seconds: 1, fromSec: 6 }, ([master]) => hand(master.ears.out, loudThenSoft(1), 2))
    expect(answer(fast.outcome).level.peakDb).toBe(-30)
    expect(answer(fast.outcome).timeline).toMatchObject({ fromSec: 6, leadInSec: 1 })
  })

  it('says where it was played from when a loop the timeline holds does not reach fromSec', async () => {
    const made = await audioHost()
    // Put a second before 6 s to play into it, the playhead landed elsewhere: it is read from where it landed.
    pin(made, 4)
    const heard = await hear(made, { fromSec: 6 }, tone(440, -12))
    expect(heard.timeline).toMatchObject({ played: true, fromSec: 4, toSec: 5 })
    expect(heard.timeline.leadInSec).toBeUndefined()
    expect(heard.notes).toEqual([
      'fromSec 6 is outside the loop the timeline holds, so this was played from 4 s.',
      'The timeline was played for this and is stopped again where it stood.',
    ])
  })

  it('says the stretch in the piece\'s seconds while the loop is around a part of it', async () => {
    const made = await audioHost()
    const { host, engine } = made
    await ok(host, 'set_loop_brace', { fromSec: 8, toSec: 12 })
    await engine.whenRendered()
    // The engine counts from the brace's start: played into 9 s from the brace's start at 8 s, it is pinned at its 0 s.
    const pinned = pin(made, 0)
    let during = -1
    const { outcome } = await listen(made, { seconds: 1, fromSec: 9 }, ([master]) => {
      during = host.state().playheadSec
      hand(master.ears.out, tone(440, -12), 2)
    })
    const heard = answer(outcome)
    expect(during).toBe(8)
    expect(heard.timeline).toEqual({
      played: true,
      fromSec: 9,
      toSec: 10,
      leadInSec: 1,
      loopLengthSec: round(LOOP_LENGTH_SEC, 2),
      loopBrace: { fromSec: 8, toSec: 12, lengthSec: 4 },
    })
    expect(heard.notes).toEqual(['The timeline was played for this and is stopped again where it stood.'])

    // A stretch that runs over the brace's end comes round to the brace's start, not to 0.
    pinned.mockReturnValue({ contextTime: 0, positionSec: 2, iteration: 0 })
    const over = await hear(made, { fromSec: 11 }, tone(440, -12), 2, 1)
    expect(over.timeline).toMatchObject({ fromSec: 11, toSec: 9, leadInSec: 1 })
    expect(over.notes).toEqual(['The timeline was played for this and is stopped again where it stood.'])

    // Half a second into the brace it is led into from the brace's start, not from before it.
    pinned.mockReturnValue({ contextTime: 0, positionSec: 0, iteration: 0 })
    const seek = vi.spyOn(host, 'seek')
    const near = await hear(made, { fromSec: 8.5 }, tone(440, -12), 1, 0.5)
    expect(seek.mock.calls[0]).toEqual([8])
    expect(near.timeline).toMatchObject({ fromSec: 8.5, toSec: 9.5, leadInSec: 0.5 })
    // And at the brace's start not at all.
    seek.mockClear()
    const first = await hear(made, { fromSec: 8 }, tone(440, -12))
    expect(seek.mock.calls[0]).toEqual([8])
    expect(first.timeline).toMatchObject({ fromSec: 8, toSec: 9 })
    expect(first.timeline.leadInSec).toBeUndefined()
  })

  it('plays from the brace\'s start when fromSec lies outside the brace, and says so', async () => {
    const made = await audioHost()
    const { host, engine } = made
    await ok(host, 'set_loop_brace', { fromSec: 8, toSec: 12 })
    await engine.whenRendered()
    // 4 s is as far from the brace's start as the brace is long: that is not the loop's own end.
    // Nothing leads into a place outside the brace.
    const pinned = pin(made, 0)
    let during = -1
    const { outcome } = await listen(made, { seconds: 1, fromSec: 4 }, ([master]) => {
      during = host.state().playheadSec
      hand(master.ears.out, tone(440, -12), 1)
    })
    const heard = answer(outcome)
    expect(during).toBe(8)
    expect(heard.timeline).toMatchObject({ played: true, fromSec: 8, toSec: 9, loopBrace: { fromSec: 8, toSec: 12, lengthSec: 4 } })
    expect(heard.timeline.leadInSec).toBeUndefined()
    expect(heard.notes).toEqual([
      'fromSec 4 is outside the loop brace (8 to 12 s), so this was played from 8 s. set_loop_brace with whole true loops the whole piece again.',
      'The timeline was played for this and is stopped again where it stood.',
    ])

    // With no brace the result names none, and the engine's seconds are the piece's.
    await ok(host, 'set_loop_brace', { whole: true })
    await engine.whenRendered()
    pinned.mockReturnValue({ contextTime: 0, positionSec: 3, iteration: 0 })
    const whole = await hear(made, { fromSec: 4 }, tone(440, -12), 1, 1)
    expect(whole.timeline).toEqual({ played: true, fromSec: 4, toSec: 5, leadInSec: 1, loopLengthSec: round(LOOP_LENGTH_SEC, 2) })
  })

  it('says that a sound outside the brace is not heard, where one is silent under a brace', async () => {
    const made = await audioHost()
    const { host, engine } = made
    await ok(host, 'add_strokes', { strokes: [{ soundId: RAIN.id, startSec: 20, durationSec: 2, row: 4 }] })
    await ok(host, 'set_loop_brace', { fromSec: 8, toSec: 12 })
    await engine.whenRendered()
    const heard = await hear(made, { channel: 'sound', soundId: RAIN.id }, SILENCE)
    expect(heard.silent).toBe(true)
    expect(heard.notes[0]).toContain('The loop is around a part of the piece (timeline.loopBrace), and a stroke outside it is not heard')
  })

  it('says that the last listen was under another loop, where the same seconds were listened to', async () => {
    const made = await audioHost()
    const { host, engine } = made
    // The whole piece from 9 s, and then the same seconds with the loop around 8 to 12 s: each is played
    // into from a second before, which under the brace is the brace's start.
    const pinned = pin(made, 8)
    const whole = await hear(made, { fromSec: 9 }, tone(440, -18), 1, 1)
    expect(whole.change).toBeUndefined()
    await ok(host, 'set_loop_brace', { fromSec: 8, toSec: 12 })
    await engine.whenRendered()
    pinned.mockReturnValue({ contextTime: 0, positionSec: 0, iteration: 0 })
    const braced = await hear(made, { fromSec: 9 }, tone(440, -18), 1, 1)
    expect(braced.timeline).toMatchObject({ fromSec: 9, toSec: 10 })
    expect(braced.change).toMatchObject({ same: true })
    expect(braced.change.note).toBe(
      'The loop was the whole piece at the last listen and is around 8 to 12 s now, so some of this is the music and not what you changed. Listen twice under the same loop to compare like with like.',
    )
    // Under the same loop again it is like with like.
    const again = await hear(made, { fromSec: 9 }, tone(440, -18), 1, 1)
    expect(again.change).toMatchObject({ same: true })
    expect(again.change.note).toBeUndefined()
    // A listen with the timeline standing still is of no loop: the brace does not make it another stretch.
    await hear(made, { channel: 'instrument', play: false }, tone(440, -18))
    await ok(host, 'set_loop_brace', { whole: true })
    await engine.whenRendered()
    const still = await hear(made, { channel: 'instrument', play: false }, tone(440, -18))
    expect(still.change.note).toBeUndefined()
  })

  it('says that Stop comes back to where a paused piece stands', async () => {
    const made = await audioHost()
    const { host } = made
    host.seek(2)
    host.setTransport('paused')
    const state = host.state.bind(host)
    // Paused at 3 of a piece that began at 2.
    vi.spyOn(host, 'state').mockImplementation(() => {
      const now = state()
      return now.transport === 'paused' ? { ...now, playheadSec: 3 } : now
    })
    const heard = await hear(made, {}, tone(440, -12))
    expect(heard.notes).toEqual(['The timeline was played for this and is paused again where it stood. Stop now comes back to there, not to 2 s where it began.'])
    vi.mocked(host.state).mockRestore()
    expect(host.state()).toMatchObject({ transport: 'paused', playheadSec: 3, startSec: 3 })
  })

  it('puts a stopped piece back in the pass it stood in', async () => {
    const made = await audioHost()
    const { host } = made
    await ok(host, 'set_pass', { pass: 4 })
    const stood = host.state()
    expect(stood).toMatchObject({ transport: 'stopped', pass: 3 })
    const heard = await hear(made, { fromSec: 6 }, tone(440, -12))
    expect(host.state()).toMatchObject({ transport: 'stopped', pass: 3, playheadSec: stood.playheadSec, startSec: stood.startSec, elapsedSec: stood.elapsedSec })
    expect(heard.notes).toEqual(['The timeline was played for this and is stopped again where it stood.'])
  })

  it('puts back a piece that ran into its end with the loop off, and says where it ended', async () => {
    const made = await audioHost()
    const { host } = made
    await ok(host, 'set_loop', { enabled: false })
    // Played into its place from a second before: the end comes 0.4 s after the stretch begins.
    pin(made, LOOP_LENGTH_SEC - 1.4)
    const state = host.state.bind(host)
    const { outcome } = await listen(made, { seconds: 1, fromSec: LOOP_LENGTH_SEC - 0.4 }, ([master]) => {
      // The timeline reaches its end and pauses there by itself.
      host.setTransport('paused')
      vi.spyOn(host, 'state').mockImplementation(() => {
        const now = state()
        return now.transport === 'paused' ? { ...now, playheadSec: LOOP_LENGTH_SEC } : now
      })
      hand(master.ears.out, tone(440, -12), 2)
    })
    vi.mocked(host.state).mockRestore()
    const heard = answer(outcome)
    expect(host.state()).toMatchObject({ transport: 'stopped', playheadSec: 0, startSec: 0 })
    expect(heard.timeline).toMatchObject({ played: true, fromSec: round(LOOP_LENGTH_SEC - 0.4, 2), toSec: round(LOOP_LENGTH_SEC, 2), leadInSec: 1 })
    expect(heard.notes).toEqual([
      'The loop is off and the piece ended 0.4 s into the listen: the rest of the stretch is of the timeline standing still. It is stopped again where it stood.',
    ])
    // Standing at its end, it has nothing to play: the refusal says what to give.
    host.seek(LOOP_LENGTH_SEC)
    vi.spyOn(host, 'setTransport').mockImplementation(() => {})
    expect(await refused(host, 'listen', { seconds: 1 })).toMatch(/^The piece stands at its end and the loop is off/)
    vi.mocked(host.setTransport).mockRestore()
  })

  it('leaves the playhead where someone put it while it listened, and says the stretch is not one', async () => {
    const made = await audioHost()
    const { host } = made
    host.seek(3)
    const { outcome } = await listen(made, { seconds: 1, fromSec: 6 }, ([master]) => {
      host.seek(9)
      hand(master.ears.out, tone(440, -12), 1)
    })
    expect(host.state()).toMatchObject({ transport: 'stopped', playheadSec: 9, startSec: 9 })
    expect(answer(outcome).notes).toEqual([
      'Someone moved the playhead while this listened, so the stretch is not one stretch of the timeline: listen again. The timeline is stopped again, where they put it.',
    ])
    // It stood in a later pass, and is in that pass again where they put it.
    await ok(host, 'set_pass', { pass: 4 })
    await listen(made, { seconds: 1 }, ([master]) => {
      host.seek(5)
      hand(master.ears.out, tone(440, -12), 1)
    })
    expect(host.state()).toMatchObject({ transport: 'stopped', pass: 3, playheadSec: 5, startSec: 5 })
  })

  it('waits for the other ears\' last chunk once the output has its stretch', async () => {
    const made = await audioHost()
    const { host } = made
    await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'tape-echo' })
    const { outcome } = await listen(made, { channel: 'instrument', play: false, seconds: 1 }, async ([keys]) => {
      hand(keys.ears.out, tone(440, -12), 1)
      // The same chunks of the other ears come in a moment later.
      await new Promise((done) => setTimeout(done, 20))
      hand(keys.ears.into!, tone(440, -18), 1)
      for (const { ear } of keys.ears.after) hand(ear, tone(440, -12), 1)
    })
    const heard = answer(outcome)
    expect(heard.chain.in).toMatchObject({ levelDb: -21 })
    expect(heard.chain.effects[0]).toMatchObject({ levelDb: -15, changeDb: 6 })
  })

  it('does not take what was sounding before the stretch for a sound that begins', async () => {
    const made = await audioHost()
    const { engine } = made
    // The timeline is pinned a tenth of a second after the ears began, and a low tone was going all along.
    vi.spyOn(engine.engine.transport, 'anchor', 'get').mockReturnValue({ contextTime: 0.1, positionSec: 0, iteration: 0 })
    const { outcome } = await listen(made, { seconds: 1 }, ([master]) => hand(master.ears.out, tone(100, -12), 1.2))
    const going = answer(outcome).spectrum
    // And the same tone out of silence: it begins on the frame the stretch does, at its peak.
    const from = Math.round(0.1 * RATE)
    const begins: Signal = (frame) => (frame < from ? [0, 0] : tone(100, -12)(frame - from + RATE / 400))
    const { outcome: second } = await listen(made, { seconds: 1 }, ([master]) => hand(master.ears.out, begins, 1.2))
    const begun = answer(second).spectrum
    expect(going.high).toBe(-100)
    expect(begun.high).toBeGreaterThan(-90)
    // A faint tail before it does not make a hit a sound that was going: it reads as it does out of silence.
    const afterTail: Signal = (frame) => (frame < from ? tone(100, -66)(frame) : tone(100, -12)(frame - from + RATE / 400))
    const { outcome: third } = await listen(made, { seconds: 1 }, ([master]) => hand(master.ears.out, afterTail, 1.2))
    const hit = answer(third)
    expect(Math.abs(hit.spectrum.high - begun.high)).toBeLessThan(1)
    expect(hit.change).toMatchObject({ same: true })
  })

  it('reads a phrase as beginning where it is played, wherever in the first chunk it sounds', async () => {
    const made = await audioHost()
    const { engine } = made
    const reads: number[] = []
    vi.useFakeTimers()
    // The ears have run for a tenth of a second when the phrase is played: the stretch begins there.
    ;(engine.context as unknown as { currentTime: number }).currentTime = 0.1
    const from = Math.round(0.1 * RATE)
    for (const late of [0, 63, 64, 500]) {
      // Silence, then a tone that begins at its peak `late` frames into the stretch.
      const begins: Signal = (frame) => (frame < from + late ? [0, 0] : tone(100, -12)(frame - from - late + RATE / 400))
      const { outcome } = await listen(made, { notes: [{ note: 43, durSec: 0.5 }], seconds: 1 }, async ([keys]) => {
        hand(keys.ears.out, begins, 1.2)
        await vi.advanceTimersByTimeAsync(400)
      })
      await vi.runOnlyPendingTimersAsync()
      reads.push(answer(outcome).spectrum.high)
    }
    for (const high of reads) {
      expect(high).toBeGreaterThan(-90)
      expect(Math.abs(high - reads[0])).toBeLessThan(1)
    }
    // And one that was ringing before the phrase is not read as beginning with it.
    const { outcome } = await listen(made, { notes: [{ note: 43, durSec: 0.5 }], seconds: 1 }, async ([keys]) => {
      hand(keys.ears.out, tone(100, -12), 1.2)
      await vi.advanceTimersByTimeAsync(400)
    })
    await vi.runOnlyPendingTimersAsync()
    expect(answer(outcome).spectrum.high).toBe(-100)
  })

  it('touches nothing when a piece that stands at its end cannot be played', async () => {
    const made = await audioHost()
    const { host } = made
    await ok(host, 'set_loop', { enabled: false })
    host.seek(3)
    host.setTransport('paused')
    const state = host.state.bind(host)
    // It played through from 3 and paused at its end by itself.
    vi.spyOn(host, 'state').mockImplementation(() => ({ ...state(), playheadSec: LOOP_LENGTH_SEC }))
    const play = vi.spyOn(host, 'setTransport').mockImplementation(() => {})
    const seek = vi.spyOn(host, 'seek')
    expect(await refused(host, 'listen', { seconds: 1 })).toMatch(/^The piece stands at its end and the loop is off/)
    expect(play.mock.calls).toEqual([['playing']])
    expect(seek).not.toHaveBeenCalled()
    vi.mocked(host.state).mockRestore()
    play.mockRestore()
    expect(host.state()).toMatchObject({ transport: 'paused', startSec: 3 })
    // And the next listen is not held up by it.
    expect((await hear(made, { fromSec: 1 }, tone(440, -12))).heard).toBe('master')
  })

  it('puts the playhead back where it stood when the timeline does not start from the lead-in', async () => {
    const made = await audioHost()
    const { host } = made
    host.seek(3)
    const play = vi.spyOn(host, 'setTransport').mockImplementation(() => {})
    const seek = vi.spyOn(host, 'seek')
    expect(await refused(host, 'listen', { seconds: 1, fromSec: 6 })).toBe(
      'The timeline did not start playing, so there was nothing to listen to. Start it with set_transport and listen again.',
    )
    // Put a second before the place to play into it, and back where it stood when nothing played.
    expect(seek.mock.calls).toEqual([[5], [3]])
    play.mockRestore()
    expect(host.state()).toMatchObject({ transport: 'stopped', playheadSec: 3, startSec: 3 })
  })

  it('does not take a tempo that changed meanwhile for a hand on the playhead', async () => {
    const made = await audioHost()
    const { host } = made
    host.seek(3)
    const { outcome } = await listen(made, { seconds: 1, fromSec: 6 }, ([master]) => {
      // Twice as fast: every time on the timeline is half what it was, with the transport playing on.
      const playing = vi.spyOn(host, 'setTransport').mockImplementation(() => {})
      host.setTempo(240)
      playing.mockRestore()
      hand(master.ears.out, tone(440, -12), 1)
    })
    const heard = answer(outcome)
    expect(host.state()).toMatchObject({ transport: 'stopped', playheadSec: 1.5, startSec: 1.5 })
    expect(heard.notes).toEqual([
      'The tempo or the length of the piece was changed while this listened, so the stretch is not one stretch of it: listen again.',
      'The timeline was played for this and is stopped again where it stood.',
    ])
  })

  it('runs one listen at a time', async () => {
    const made = await audioHost()
    const { host } = made
    const { outcome } = await listen(made, { seconds: 1 }, async ([master]) => {
      expect(await refused(host, 'listen', { seconds: 1 })).toBe('Another listen is still running: wait for its answer, then listen again.')
      hand(master.ears.out, tone(440, -12), 1)
    })
    expect(outcome.ok).toBe(true)
    // And the next one runs.
    expect((await hear(made, {}, tone(440, -12))).heard).toBe('master')
  })

  it('lists the channels under the master, the loudest first', async () => {
    const made = await audioHost()
    const { host } = made
    await ok(host, 'add_strokes', { strokes: [{ soundId: RAIN.id, startSec: 0 }, { soundId: SEA.id, startSec: 0 }] })
    const { outcome, opened } = await listen(made, { seconds: 1 }, (ears) => {
      const of = (channel: EffectChannel, soundId: number | null = null) =>
        ears.find((each) => each.channel === channel && each.soundId === soundId)!.ears.out
      hand(of('sound', RAIN.id), tone(200, -30), 1)
      hand(of('sound', SEA.id), tone(3000, -18), 1)
      hand(of('instrument'), SILENCE, 1)
      hand(of('master'), tone(440, -12), 1)
    })
    expect(opened.map(({ channel, soundId }) => [channel, soundId])).toEqual([
      ['master', null],
      ['sound', RAIN.id],
      ['sound', SEA.id],
      ['instrument', null],
    ])
    expect(answer(outcome).channels).toEqual([
      { channel: 'sound', soundId: SEA.id, name: 'Sea', levelDb: -21, peakDb: -18, brightnessHz: expect.any(Number), mostIn: 'highMid', widthDb: null },
      { channel: 'sound', soundId: RAIN.id, name: 'Rain', levelDb: -33, peakDb: -30, brightnessHz: expect.any(Number), mostIn: 'bass', widthDb: null },
      { channel: 'instrument', name: 'Keys', silent: true },
    ])
  })

  it('hears one sound through its effects, with what each did and what its display read', async () => {
    const made = await audioHost()
    const { host, engine } = made
    await ok(host, 'add_strokes', { strokes: [{ soundId: RAIN.id, startSec: 0 }] })
    await ok(host, 'add_effect', { channel: 'sound', soundId: RAIN.id, deviceId: 'tape-echo' })
    await ok(host, 'add_effect', { channel: 'sound', soundId: RAIN.id, deviceId: 'tape-echo' })
    await ok(host, 'update_effect', { channel: 'sound', soundId: RAIN.id, index: 1, bypass: true })
    const { host: strip, pinned } = engine.effectHost('sound', RAIN.id)!
    const [first, second] = strip.inserts.slice(pinned)
    // The first effect has a display: a reading that moves, one that stands, and a picture.
    let watching = 0
    let reads = 0
    Object.assign(first, {
      meters: {
        reduction: { id: 0, name: 'Gain reduction', unit: 'dB' },
        lfo: { id: 1, name: 'LFO phase', unit: '', display: true },
        curve: { id: 2, name: 'Spectrum, points 0 to 31', unit: '', display: true },
      },
      meter: (name: string) => (name === 'reduction' ? [-2, -6, -4][reads++ % 3] : 0.25),
      watchMeters: () => {
        watching += 1
        return () => {
          watching -= 1
        }
      },
    } satisfies Pick<MeteredDevice, 'meters' | 'meter' | 'watchMeters'>)
    // The second is switched off, and is not asked what it reads.
    Object.assign(second, {
      meters: { reduction: { id: 0, name: 'Gain reduction', unit: 'dB' } },
      meter: () => -9,
      watchMeters: () => {
        throw new Error('A bypassed effect was watched.')
      },
    })

    const { outcome, opened } = await listen(made, { channel: 'sound', soundId: RAIN.id, seconds: 1 }, ([sound]) => {
      expect(watching).toBe(1)
      hand(sound.ears.into!, tone(300, -12), 1)
      hand(sound.ears.after[0].ear, tone(300, -18), 1)
      hand(sound.ears.after[1].ear, tone(300, -18), 1)
      // The display is read as the sound comes in.
      hand(sound.ears.out, tone(300, -20), 1)
    })
    expect(opened).toHaveLength(1)
    expect(watching).toBe(0)
    const heard = answer(outcome)
    expect(heard).toMatchObject({
      heard: 'sound',
      sound: { soundId: RAIN.id, name: 'Rain' },
      level: { peakDb: -20 },
      strip: { level: 1, pan: 0, mute: false, solo: false },
    })
    expect(heard.channels).toBeUndefined()
    expect(heard.chain.in).toEqual({ levelDb: -15, peakDb: -12, brightnessHz: expect.any(Number) })
    expect(heard.chain.effects).toHaveLength(2)
    expect(heard.chain.effects[0]).toMatchObject({ index: 0, deviceId: 'tape-echo', levelDb: -21, peakDb: -18, changeDb: -6 })
    expect(heard.chain.effects[0].bypassed).toBeUndefined()
    const { readings } = heard.chain.effects[0]
    expect(Object.keys(readings)).toEqual(['Gain reduction', 'LFO phase'])
    expect(readings['Gain reduction']).toEqual({ low: -6, high: -2, average: -4, unit: 'dB' })
    expect(readings['LFO phase']).toEqual({ value: 0.25 })
    expect(heard.chain.effects[1]).toMatchObject({ index: 1, bypassed: true, changeDb: 0 })
    expect(heard.chain.effects[1].readings).toBeUndefined()
  })

  it('counts the change of the effect behind the vibe from what the vibe handed it, on the master', async () => {
    const made = await platedHost()
    const { outcome, opened } = await listen(made, { seconds: 1 }, ([master]) => {
      const [plate, limiter] = master.ears.after
      hand(master.ears.into!, tone(300, -12), 1)
      hand(plate.ear, tone(300, -14), 1)
      // The medium took 4 dB off before the limiter had it, and the limiter 2 more.
      hand(limiter.before!, tone(300, -18), 1)
      hand(limiter.ear, tone(300, -20), 1)
      hand(master.ears.out, tone(300, -20), 1)
    })
    expect(opened[0].channel).toBe('master')
    const heard = answer(outcome)
    expect(heard.chain.in).toMatchObject({ levelDb: -15, peakDb: -12 })
    expect(heard.chain.effects).toHaveLength(2)
    expect(heard.chain.effects[0]).toMatchObject({ index: 0, deviceId: 'plate-reverb', levelDb: -17, changeDb: -2 })
    expect(heard.chain.effects[0].afterVibe).toBeUndefined()
    expect(heard.chain.effects[1]).toMatchObject({
      index: 1,
      deviceId: 'ambient-limiter',
      levelDb: -23,
      afterVibe: { levelDb: -21, peakDb: -18 },
      changeDb: -2,
    })
  })

  it('gives a numbered row of readings as one list, and each of a pair by itself', async () => {
    const made = await audioHost()
    const { host, engine } = made
    await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'tape-echo' })
    const { host: strip, pinned } = engine.effectHost('instrument')!
    const names = ['Level now, band 1', 'Level now, band 2', 'Level now, band 3', 'Level now, band 4', 'Voice 1 age', 'Voice 2 age', 'Level entering 120 to 240 Hz']
    Object.assign(strip.inserts[pinned], {
      meters: Object.fromEntries(names.map((name, id) => [`m${id}`, { id, name, unit: id < 4 ? 'dB' : '', display: true }])),
      meter: (name: string) => -10 * (Number(name.slice(1)) + 1),
      watchMeters: () => () => {},
    } satisfies Pick<MeteredDevice, 'meters' | 'meter' | 'watchMeters'>)
    const heard = await hear(made, { channel: 'instrument', play: false }, tone(440, -12))
    expect(heard.chain.effects[0].readings).toEqual({
      'Level now, band 1 to 4': { each: [-10, -20, -30, -40], unit: 'dB' },
      'Voice 1 age': { value: -50 },
      'Voice 2 age': { value: -60 },
      'Level entering 120 to 240 Hz': { value: -70 },
    })
  })

  it('takes an effect\'s readings over the stretch, not over the lead-in', async () => {
    const made = await audioHost()
    const { host, engine } = made
    await ok(host, 'add_effect', { channel: 'instrument', deviceId: 'tape-echo' })
    const { host: strip, pinned } = engine.effectHost('instrument')!
    let reading = -30
    Object.assign(strip.inserts[pinned], {
      meters: { reduction: { id: 0, name: 'Gain reduction', unit: 'dB' } },
      meter: () => reading,
      watchMeters: () => () => {},
    } satisfies Pick<MeteredDevice, 'meters' | 'meter' | 'watchMeters'>)
    pin(made, 5)
    const { outcome } = await listen(made, { channel: 'instrument', play: true, seconds: 1, fromSec: 6 }, ([keys]) => {
      // While the timeline plays into the place the display reads what it read at rest.
      hand(keys.ears.out, tone(440, -12), 1)
      reading = -4
      hand(keys.ears.out, tone(440, -12), 1, 1)
    })
    const heard = answer(outcome)
    expect(heard.timeline).toMatchObject({ fromSec: 6, leadInSec: 1 })
    expect(heard.chain.effects[0].readings).toEqual({ 'Gain reduction': { value: -4, unit: 'dB' } })
  })

  it('says what moved since the last listen to the same channel', async () => {
    const made = await audioHost()
    const first = await hear(made, {}, tone(440, -18))
    expect(first.change).toBeUndefined()
    const same = await hear(made, {}, tone(440, -18))
    expect(same.change).toMatchObject({ same: true })
    expect(same.change.note).toBeUndefined()
    // 6 dB louder and two octaves up.
    const louder = await hear(made, {}, tone(1760, -12))
    expect(louder.change).toMatchObject({ averageDb: 6, peakDb: 6, bands: { lowMid: expect.any(Number), mid: expect.any(Number) } })
    // Each tone begins at once out of a timeline that stood still, and that click is in every band, far under the tone.
    expect(louder.change.bands.mid).toBeGreaterThan(30)
    expect(louder.change.bands.lowMid).toBeLessThan(-30)
    expect(louder.change.brightnessHz).toBeGreaterThan(1200)
    expect(louder.change.same).toBeUndefined()
    // Another stretch of the piece is other music, and it says so.
    const elsewhere = await hear(made, { seconds: 2 }, tone(1760, -12), 2)
    expect(elsewhere.change.note).toMatch(/another stretch/)
  })

  it('says how much of a level that moved is the limiter finding the piece\'s level', async () => {
    const made = await platedHost()
    const { host, engine } = made
    const limiter = engine.engine.master.inserts.find((device) => device.id === MASTER_LIMITER)!
    let lift = 11.8
    Object.assign(limiter, {
      meters: { [LIMITER_LIFT_METER]: { id: 0, name: 'Auto gain', unit: 'dB' } },
      meter: () => lift,
      watchMeters: () => () => {},
    } satisfies Pick<MeteredDevice, 'meters' | 'meter' | 'watchMeters'>)
    // The first time a piece plays, the limiter still turns it up by more than once it has found its level.
    const first = await hear(made, {}, tone(440, -12))
    expect(first.chain.effects[1].readings['Auto gain']).toEqual({ value: 11.8, unit: 'dB' })
    expect(first.change).toBeUndefined()
    lift = 11.2
    const second = await hear(made, {}, tone(440, -12.6))
    expect(second.change).toMatchObject({ averageDb: -0.6, lufs: -0.6 })
    expect(second.change.limiter).toBe(
      'The limiter\'s Auto gain added 0.6 dB less than at the last listen: about that much of the level that moved is the limiter\'s own gain and not the mix going into it, which chain.in reads. It finds the piece\'s level as the piece plays, most of all the first time after something is painted, and gives way as the mix gets louder.',
    )
    // Found, it adds as much as before, and nothing is said of it.
    lift = 11.1
    const third = await hear(made, {}, tone(440, -12.6))
    expect(third.change).toEqual({ sinceSec: expect.any(Number), same: true })
    // Nor where the level reads the same: there is nothing it would explain.
    lift = 10.5
    expect((await hear(made, {}, tone(440, -12.6))).change).toEqual({ sinceSec: expect.any(Number), same: true })
    // Nor of a tenth of a decibel, beside a level that did move: it rides that much by itself.
    lift = 10.4
    const little = (await hear(made, {}, tone(440, -13.6))).change
    expect(little).toMatchObject({ averageDb: -1 })
    expect(little.limiter).toBeUndefined()
    // Nor where what moved is no level: the same two tones in the middle of one band, coming in gently,
    // the higher one now the louder.
    const pair = (low: number, high: number, lowHz = 340, highHz = 420): Signal => (frame) => {
      const fade = 0.5 - 0.5 * Math.cos(Math.PI * Math.min(1, frame / (RATE / 10)))
      const value = fade * (low * Math.sin((2 * Math.PI * lowHz * frame) / RATE) + high * Math.sin((2 * Math.PI * highHz * frame) / RATE))
      return [value, value]
    }
    await hear(made, {}, pair(0.2, 0.15))
    lift = 9.9
    const brighter = (await hear(made, {}, pair(0.15, 0.2))).change
    expect(Object.keys(brighter).sort()).toEqual(['brightnessHz', 'sinceSec'])
    // One band that moved is a level, where the whole reads the same: a quiet high tone under the loud one came up.
    await hear(made, {}, pair(0.25, 0.003, 340, 3000))
    lift = 9.3
    const band = (await hear(made, {}, pair(0.25, 0.01, 340, 3000))).change
    expect(Object.keys(band).sort()).toEqual(['bands', 'limiter', 'sinceSec'])
    expect(band.bands).toEqual({ highMid: 10.5 })
    expect(band.limiter).toMatch(/^The limiter's Auto gain added 0\.6 dB less/)
    // Turned up, it says so as well.
    await hear(made, {}, tone(440, -12.6))
    lift = 11.4
    expect((await hear(made, {}, tone(440, -11.1))).change.limiter).toMatch(/^The limiter's Auto gain added 2\.1 dB more than at the last listen/)
    // Set otherwise between two listens, what it adds is the change itself and not beside it.
    await ok(host, 'update_effect', { channel: 'master', index: 1, params: { autoGain: 6 } })
    await engine.whenRendered()
    lift = 6
    const set = (await hear(made, {}, tone(440, -17.1))).change
    expect(set).toMatchObject({ averageDb: -6 })
    expect(set.limiter).toBeUndefined()
    // And it is compared again from there.
    lift = 5
    expect((await hear(made, {}, tone(440, -18.1))).change.limiter).toMatch(/^The limiter's Auto gain added 1 dB less/)
    // With its Auto gain off it adds nothing, and there is nothing to say of it.
    await ok(host, 'update_effect', { channel: 'master', index: 1, params: { autoGain: 0 } })
    await engine.whenRendered()
    await hear(made, {}, tone(440, -18.1))
    lift = 0
    const off = await hear(made, {}, tone(440, -24.1))
    expect(off.change).toMatchObject({ averageDb: -6 })
    expect(off.change.limiter).toBeUndefined()
  })

  it('reads a piece that was not touched as the same, a few tenths apart as the master reads it', async () => {
    const made = await audioHost()
    // A tone that swells for a moment to a peak of its own: the peak moves, and little else of the level.
    const swell = (db: number, peakDb: number): Signal => {
      const boost = amplitude(peakDb) / amplitude(db) - 1
      // Around a crest of the wave, half a second in.
      const crest = RATE / 2 + 27
      const half = RATE / 20
      return (frame) => {
        const away = Math.abs(frame - crest)
        const gain = away < half ? 1 + boost * 0.5 * (1 + Math.cos((Math.PI * away) / half)) : 1
        const [value] = tone(440, db)(frame)
        return [value * gain, value * gain]
      }
    }
    expect((await hear(made, {}, swell(-12, -8))).level).toMatchObject({ peakDb: -8, averageDb: -14.7 })
    // A few tenths in level and most of a decibel in the peak is a reverb that moves and a limiter that rides.
    const untouched = await hear(made, {}, swell(-12.3, -8.9))
    expect(untouched.level).toMatchObject({ peakDb: -8.9, averageDb: -15.1 })
    expect(untouched.change).toEqual({ sinceSec: expect.any(Number), same: true })
    // More than half a decibel in level is said, and more than a decibel in the peak.
    const softer = (await hear(made, {}, swell(-13, -8.9))).change
    expect(softer).toMatchObject({ averageDb: -0.6 })
    expect(softer.peakDb).toBeUndefined()
    const peak = (await hear(made, {}, swell(-13, -10))).change
    expect(peak.peakDb).toBe(-1.1)
    expect(peak.averageDb).toBeUndefined()
    // One band is a slice of the mix and reads further apart by itself than the whole: a quiet high tone
    // under the loud one, most of a decibel up, is the same reading, and more than a decibel is said.
    const under = (highDb: number): Signal => (frame) => {
      const [low] = tone(440, -12)(frame)
      const [high] = tone(3000, highDb)(frame)
      return [low + high, low + high]
    }
    await hear(made, {}, under(-40))
    expect((await hear(made, {}, under(-39.2))).change).toEqual({ sinceSec: expect.any(Number), same: true })
    expect((await hear(made, {}, under(-38))).change.bands).toEqual({ highMid: 1.2 })
  })

  it('keeps what it heard of each channel apart', async () => {
    const made = await audioHost()
    await hear(made, {}, tone(440, -18))
    const keys = await hear(made, { channel: 'instrument', play: false }, tone(440, -12))
    expect(keys.change).toBeUndefined()
  })

  it('says a silence is one, and what may be why', async () => {
    const made = await audioHost()
    const { host } = made
    const empty = await hear(made, {}, SILENCE)
    expect(empty.silent).toBe(true)
    expect(empty.level).toBeUndefined()
    expect(empty.notes[0]).toMatch(/^Silent: nothing above -70 dBFS came out\. Nothing sounded in the stretch/)

    await ok(host, 'add_strokes', { strokes: [{ soundId: RAIN.id, startSec: 0 }] })
    await ok(host, 'set_sound_mix', { soundId: RAIN.id, mute: true })
    const muted = await hear(made, { channel: 'sound', soundId: RAIN.id }, SILENCE)
    expect(muted.notes[0]).toMatch(/This sound is muted \(set_sound_mix\)\.$/)
    expect(muted.strip.mute).toBe(true)

    const keys = await hear(made, { channel: 'instrument' }, SILENCE)
    expect(keys.notes[0]).toMatch(/Nothing played the keys while this listened/)
  })

  it('says when it clips and when the two sides cancel', async () => {
    const made = await audioHost()
    const hot: Signal = (frame) => {
      const value = Math.max(-1, Math.min(1, 2 * Math.sin((2 * Math.PI * 220 * frame) / RATE)))
      return [value, -value]
    }
    const heard = await hear(made, { play: false }, hot)
    expect(heard.level.peakDb).toBe(0)
    expect(heard.stereo.correlation).toBe(-1)
    expect(heard.notes).toEqual([
      expect.stringMatching(/samples stood at full scale: it clips\.$/),
      'The two sides work against each other (correlation under 0): on one speaker part of this cancels.',
    ])
    // A channel that is as hot does not clip by itself, and one side alone is said.
    const left: Signal = (frame) => [hot(frame)[0], 0]
    const keys = await hear(made, { channel: 'instrument', play: false }, left)
    expect(keys.stereo).toEqual({ widthDb: null, correlation: null, balanceDb: -60 })
    expect(keys.notes).toEqual([expect.stringMatching(/on this channel\. Nothing clips there/), 'Only the left side sounds.'])
  })

  it('plays a phrase on the keys and listens to it and its tail', async () => {
    const made = await audioHost()
    const { host } = made
    const press = vi.spyOn(host.noteRouter, 'press')
    const release = vi.spyOn(host.noteRouter, 'release')
    const notes = [
      { note: 60, durSec: 0.5 },
      { note: 67, atSec: 0.5, durSec: 0.5 },
    ]
    vi.useFakeTimers()
    const { outcome, opened } = await listen(made, { notes }, async ([keys]) => {
      hand(keys.ears.out, tone(261.63, -12), 3)
      // The moment the ears are given before the phrase, and the one the other ears are given for their last chunk.
      await vi.advanceTimersByTimeAsync(400)
    })
    await vi.runOnlyPendingTimersAsync()
    const heard = answer(outcome)
    expect(opened.map(({ channel }) => channel)).toEqual(['instrument'])
    expect(heard).toMatchObject({ heard: 'instrument', seconds: 3, timeline: { played: false }, phrase: { notes: 2, lengthSec: 1 } })
    expect(heard.spectrum.tones[0]).toMatchObject({ note: 'C4' })
    expect(host.state().transport).toBe('stopped')
    // Both notes were pressed and let go: the phrase ran to its end.
    expect(press.mock.calls.map((call) => call[1])).toEqual([60, 67])
    expect(release.mock.calls.map((call) => call[1])).toEqual([60, 67])
  })

  it('plays a phrase when the stretch begins, not before it', async () => {
    const made = await audioHost()
    const { host } = made
    const press = vi.spyOn(host.noteRouter, 'press')
    vi.useFakeTimers()
    // The timeline is pinned half a second ahead, as it is on a Link session's bar.
    const pinned = pin(made, 0, 0.5)
    const { outcome } = await listen(made, { notes: [{ note: 60, durSec: 0.2 }], play: true, seconds: 1 }, async ([keys]) => {
      expect(press).not.toHaveBeenCalled()
      await vi.advanceTimersByTimeAsync(500)
      expect(press).toHaveBeenCalledTimes(1)
      hand(keys.ears.out, tone(261.63, -12), 1.6)
      await vi.advanceTimersByTimeAsync(400)
    })
    await vi.runOnlyPendingTimersAsync()
    expect(answer(outcome)).toMatchObject({ heard: 'instrument', seconds: 1, timeline: { played: true, fromSec: 0, toSec: 1 } })
    // Played into its place, the phrase waits out the lead-in as well.
    press.mockClear()
    pinned.mockReturnValue({ contextTime: 0.5, positionSec: 5, iteration: 0 })
    const led = await listen(made, { notes: [{ note: 60, durSec: 0.2 }], play: true, seconds: 1, fromSec: 6 }, async ([keys]) => {
      await vi.advanceTimersByTimeAsync(1400)
      expect(press).not.toHaveBeenCalled()
      await vi.advanceTimersByTimeAsync(100)
      expect(press).toHaveBeenCalledTimes(1)
      hand(keys.ears.out, tone(261.63, -12), 2.6)
      await vi.advanceTimersByTimeAsync(400)
    })
    await vi.runOnlyPendingTimersAsync()
    expect(answer(led.outcome)).toMatchObject({ seconds: 1, timeline: { fromSec: 6, toSec: 7, leadInSec: 1 } })
  })

  it('is refused what it cannot listen to', async () => {
    const made = await audioHost()
    const { host } = made
    expect(await refused(host, 'listen', { channel: 'sound' })).toMatch(/needs a soundId/)
    expect(await refused(host, 'listen', { channel: 'master', soundId: RAIN.id })).toMatch(/soundId goes with channel "sound"/)
    expect(await refused(host, 'listen', { channel: 'sound', soundId: RAIN.id })).toMatch(
      /^"Rain" has no channel yet: nothing is painted with it, so nothing of it plays\./,
    )
    expect(await refused(host, 'listen', { fromSec: 9999 })).toMatch(/fromSec/)
    expect(await refused(host, 'listen', { fromSec: 2, play: false })).toMatch(/^fromSec is where the timeline is played from/)
    await ok(host, 'set_loop', { enabled: false })
    expect(await refused(host, 'listen', { fromSec: LOOP_LENGTH_SEC })).toMatch(/is the end of the piece and the loop is off/)
    await ok(host, 'set_loop', { enabled: true })
    expect(await refused(host, 'listen', { fromSec: 2, notes: [{ note: 60, durSec: 1 }] })).toMatch(/^fromSec is where the timeline is played from/)
    host.page.recording = { state: 'recording', error: null }
    expect(await refused(host, 'listen', { fromSec: 2 })).toMatch(/A take is being recorded/)
    // Nothing was started for any of them.
    expect(host.state().transport).toBe('stopped')
  })

  it('does not answer a take\'s Record: it listens to the take as it runs', async () => {
    const made = await audioHost()
    const { host } = made
    host.page.recording = { state: 'arming', error: null }
    const heard = await hear(made, {}, tone(440, -12))
    expect(heard.timeline).toEqual({ played: false })
    expect(host.state().transport).toBe('stopped')
  })

  it('gives up when the sound does not come, with the timeline back and the ears off', async () => {
    const made = await audioHost()
    const { host } = made
    vi.useFakeTimers()
    const { outcome, opened } = await listen(made, { seconds: 1 }, ([master]) => {
      hand(master.ears.out, tone(440, -12), 0.5)
      void vi.advanceTimersByTimeAsync(6000)
    })
    expect(outcome).toEqual({ ok: false, error: expect.stringMatching(/^Only 0\.5 of 1 seconds came through/) })
    expect(host.state().transport).toBe('stopped')
    expect(opened[0].ears.out.node.port.onmessage).toBeNull()
  })
})

describe('listen in the piece\'s tuning', () => {
  // Middle C, and a pure major third above it: the E of a C major triad held in Just.
  const C4 = 440 * 2 ** (-9 / 12)
  const PURE_THIRD = C4 * (5 / 4)

  it('reads a pure third under Just as in the key and in tune, where Equal reads it 14 cents flat', async () => {
    const made = await audioHost()
    const equal = await hear(made, {}, tone(PURE_THIRD, -12))
    expect(equal.spectrum.tones[0]).toMatchObject({ note: 'E4', inKey: true })
    expect(equal.spectrum.tones[0].cents).toBeGreaterThanOrEqual(-16)
    expect(equal.spectrum.tones[0].cents).toBeLessThanOrEqual(-12)

    await ok(made.host, 'set_play_tools', { tuning: 'just' })
    const just = await hear(made, {}, tone(PURE_THIRD, -12))
    expect(just.spectrum.tones[0]).toMatchObject({ note: 'E4', inKey: true })
    expect(Math.abs(just.spectrum.tones[0].cents)).toBeLessThanOrEqual(2)
  })

  it('reads a quarter tone of Rast as its own key', async () => {
    const made = await audioHost()
    await ok(made.host, 'set_play_tools', { tuning: 'rast' })
    const heard = await hear(made, {}, tone(C4 * 2 ** (350 / 1200), -12))
    expect(heard.spectrum.tones[0]).toMatchObject({ note: 'E4', inKey: true })
    expect(Math.abs(heard.spectrum.tones[0].cents)).toBeLessThanOrEqual(2)
  })
})

describe('openEars', () => {
  /** A node of the stand-in context, which knows what it feeds. */
  const feeds = (from: AudioNode, ear: TakeRecorder) =>
    (from as unknown as { isConnectedTo(node: unknown): boolean }).isConnectedTo(ear.node)

  it('taps the way into a channel\'s effects and out of each, and takes every ear off again', async () => {
    const { host, engine } = await audioHost()
    await ok(host, 'add_strokes', { strokes: [{ soundId: RAIN.id, startSec: 0 }] })
    await ok(host, 'add_effect', { channel: 'sound', soundId: RAIN.id, deviceId: 'tape-echo' })
    await ok(host, 'add_effect', { channel: 'sound', soundId: RAIN.id, deviceId: 'tape-echo' })
    const { host: strip, pinned } = engine.effectHost('sound', RAIN.id)!
    const devices = strip.inserts.slice(pinned)
    expect(devices).toHaveLength(2)

    const ears = (await engine.openEars('sound', RAIN.id, { chain: true }))!
    expect(ears.after.map((point) => point.device)).toEqual(devices)
    const before = pinned > 0 ? strip.inserts[pinned - 1].output : engine.channelStrip(RAIN.id)!.strip.input
    expect(feeds(before, ears.into!)).toBe(true)
    devices.forEach((device, index) => expect(feeds(device.output, ears.after[index].ear)).toBe(true))
    // Nothing is heard until an ear is started, and none of them feeds anything on.
    for (const ear of [ears.out, ears.into!, ...ears.after.map((point) => point.ear)]) expect(ear.recording).toBe(false)

    ears.close()
    ears.close()
    expect(feeds(before, ears.into!)).toBe(false)
    devices.forEach((device, index) => expect(feeds(device.output, ears.after[index].ear)).toBe(false))
    expect(ears.out.node.port.onmessage).toBeNull()
  })

  it('hears, on the master, what the vibe and Tone hand the effect behind them: they stand right behind its plate', async () => {
    const { engine } = await platedHost()
    const master = engine.engine.master
    const [plate, limiter] = engine.masterEffects.inserts
    expect(master.inserts).toEqual([plate, engine.vibeStage, engine.toneStage, limiter])

    const ears = (await engine.openEars('master', null, { chain: true }))!
    expect(ears.after.map((point) => point.device)).toEqual([plate, limiter])
    // The way in is what the fader sends, and the plate is the first to take it.
    expect(feeds(master.input, ears.into!)).toBe(true)
    expect(feeds(plate.output, ears.after[0].ear)).toBe(true)
    expect(ears.after[0].before).toBeUndefined()
    // The limiter is handed what the Tone filter puts out, not what the plate did.
    expect(feeds(limiter.output, ears.after[1].ear)).toBe(true)
    const handed = ears.after[1].before!
    expect(feeds(engine.toneStage.output, handed)).toBe(true)
    expect(feeds(plate.output, handed)).toBe(false)
    expect(handed.recording).toBe(false)

    ears.close()
    expect(feeds(engine.toneStage.output, handed)).toBe(false)
    expect(handed.node.port.onmessage).toBeNull()
  })

  it('takes the master\'s way in from behind the vibe and Tone where they stand first: a piece without its plate', async () => {
    const { host, engine } = await platedHost()
    await ok(host, 'remove_effect', { channel: 'master', index: 0 })
    const master = engine.engine.master
    const [limiter] = engine.masterEffects.inserts
    expect(master.inserts).toEqual([engine.vibeStage, engine.toneStage, limiter])

    const ears = (await engine.openEars('master', null, { chain: true }))!
    expect(ears.after.map((point) => point.device)).toEqual([limiter])
    expect(feeds(engine.toneStage.output, ears.into!)).toBe(true)
    expect(feeds(master.input, ears.into!)).toBe(false)
    expect(ears.after[0].before).toBeUndefined()
    ears.close()
  })

  it('opens one ear where the chain is not asked for, and none on a sound that has no channel', async () => {
    const { engine } = await audioHost()
    const master = (await engine.openEars('master'))!
    expect(master.into).toBeNull()
    expect(master.after).toEqual([])
    master.close()
    const keys = (await engine.openEars('instrument'))!
    expect(keys.after).toEqual([])
    keys.close()
    expect(await engine.openEars('sound', SEA.id, { chain: true })).toBeNull()
  })
})
