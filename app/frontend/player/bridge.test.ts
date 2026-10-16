// The player's bridge: what it answers the page that holds it, what it does
// to the piece that is open, and what it tells of the music.
//
// The piece is a stand-in around a real rig with no sound on, so a move is
// there at once and a cue has nothing to play on. Where a test needs to see
// what reached the rig, the rig's own methods are spied on; where it needs a
// bar, a beat or a scene to be told of, the rig's `onEvent` is stood in for
// and the test emits the event by hand. The stand-in's audio clock stands at
// 12. The last block plays a piece as `playedPiece` hands it over, on the
// library's engine over its mocks.

import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  createEngine,
  emptyPerformSet,
  engineStrip,
  type PerformDial,
  type PerformEvent,
  type PerformSet,
  type TransportState,
} from '@kieranklaassen/live-mix'
import { MockAudioBuffer, asAudioContext, createMockContext } from '@kieranklaassen/live-mix/testing'

import { Arrangement } from '@/pages/live/arrangement'
import { PerformRig, followPiece, soundTrack } from '@/pages/live/perform'
import { createSampleRegion } from '@/pages/live/timeline-model'

import {
  DEFAULT_RESUME_MS,
  START_LEAD_SEC,
  startBridge,
  type BridgeOptions,
  type HeardMessage,
  type PlayedPiece,
} from './bridge'
import { playedPiece, type OpenedPiece } from './piece'
import {
  PLAYER_TAG,
  PLAYER_VERSION,
  eventMessage,
  readAnswer,
  readEvent,
  type PlayerAnswer,
  type PlayerCallName,
  type PlayerEventName,
  type PlayerEvents,
  type PlayerState,
} from './protocol'

const GAME = 'https://game.example'
const FILE = Uint8Array.from([1, 2, 3, 4]).buffer

// Three painted sounds, in the order they were first used.
const BED = soundTrack(7)
const BELL = soundTrack(8)
const WIND = soundTrack(9)
const TRACKS = [BED, BELL, WIND]
const SOUNDS = [
  { track: BED, name: 'Low hum' },
  { track: BELL, name: 'Bowl' },
  { track: WIND, name: 'Hill wind' },
]

/** A dial of the piece's own, beside the three every piece has. */
const GLOW: PerformDial = { id: 'glow', name: 'Glow', value: 0.2, targets: [{ kind: 'host', id: 'glow' }] }

/** Two scenes, a dial and a cue, each with a name that is not its id. */
function townSet(): PerformSet {
  return {
    ...emptyPerformSet(),
    scenes: [
      { id: 'scene-1', name: 'Dawn', rides: { [BED]: 1, [BELL]: 0 }, dials: {} },
      { id: 'scene-2', name: 'Night', rides: { [BED]: 0.5, [BELL]: 1 }, dials: { glow: 0.9 } },
    ],
    dials: [GLOW],
    cues: [{ id: 'cue-1', name: 'Bell', sample: '8' }],
  }
}

const CLOSED: PlayerState = {
  open: false,
  name: null,
  sound: false,
  playing: false,
  bpm: 0,
  scenes: [],
  cues: [],
  dials: [],
  sounds: [],
  scene: null,
  queued: null,
  following: false,
  performing: false,
  volume: 1,
  silent: [],
}

/** Lets everything that is waiting on a promise run. */
const settle = () => new Promise<void>((resolve) => setImmediate(resolve))

/** A promise the test settles when it chooses. */
function gate<T>() {
  let resolve!: (value: T) => void
  let reject!: (reason: Error) => void
  const promise = new Promise<T>((yes, no) => {
    resolve = yes
    reject = no
  })
  return { promise, resolve, reject }
}

/**
 * How the browser takes being asked for sound: it is on already, it comes on
 * when asked (as from a press), it never answers (no press yet), or it says no.
 */
type Sound = 'on' | 'press' | 'never' | 'refused'

interface TownInit {
  name?: string
  set?: PerformSet
  sound?: Sound
  silent?: { name: string; why: string }[]
}

/** A piece as the bridge knows one, around a real rig with no sound on, and what was done to it. */
function pieceOf(init: TownInit = {}) {
  const set = init.set ?? townSet()
  const mode = init.sound ?? 'press'
  const rig = new PerformRig(set, { bpm: () => 90, seed: () => 1 })
  rig.setPiece(set, TRACKS)
  // Events come from the test, by hand: there is no engine to tell of any.
  const hearing = new Set<(event: PerformEvent) => void>()
  vi.spyOn(rig, 'onEvent').mockImplementation((listener) => {
    hearing.add(listener)
    return () => void hearing.delete(listener)
  })

  let on = mode === 'on'
  let transport: TransportState = 'stopped'
  const soundListeners = new Set<() => void>()
  const transportListeners = new Set<() => void>()
  const tellAll = (listeners: Set<() => void>) => {
    for (const listener of [...listeners]) listener()
  }
  // `startedAt` is when on the audio clock each start was for.
  const log = { resumed: 0, started: 0, startedAt: [] as number[], stopped: 0, closed: 0, volumes: [] as number[] }
  const clock = { now: 12 }

  const piece: PlayedPiece = {
    name: init.name ?? 'Town',
    rig,
    silent: init.silent ?? [],
    bpm: () => 90,
    sounds: () => SOUNDS,
    now: () => clock.now,
    soundOn: () => on,
    resume() {
      log.resumed += 1
      if (mode === 'refused') return Promise.reject(new Error('The page has not been pressed.'))
      if (mode === 'never') return new Promise<void>(() => {})
      on = true
      tellAll(soundListeners)
      return Promise.resolve()
    },
    onSound(listener) {
      soundListeners.add(listener)
      return () => void soundListeners.delete(listener)
    },
    transport: {
      get state() {
        return transport
      },
      start(at) {
        log.started += 1
        log.startedAt.push(at)
        transport = 'playing'
        tellAll(transportListeners)
      },
      stop() {
        log.stopped += 1
        transport = 'stopped'
        tellAll(transportListeners)
      },
      onChange(listener) {
        transportListeners.add(listener)
        return () => void transportListeners.delete(listener)
      },
    },
    setVolume: (value) => void log.volumes.push(value),
    close: async () => {
      log.closed += 1
    },
  }

  return {
    piece,
    rig,
    log,
    clock,
    /** Tells whoever listens to the rig of something the engine would have told of. */
    emit: (event: PerformEvent) => {
      for (const listener of [...hearing]) listener(event)
    },
    /** How many listen to the piece: its rig's events, its transport and its sound. */
    listening: () => hearing.size + transportListeners.size + soundListeners.size,
    /** The transport says something happened, with nothing different to show for it. */
    stir: () => tellAll(transportListeners),
  }
}

type Town = ReturnType<typeof pieceOf>

interface Posted {
  message: unknown
  origin: string
}

/** The player's own window: it keeps who listens, so a test can speak to them. */
function fakeSelf() {
  const listeners = new Set<(message: HeardMessage) => void>()
  const self: BridgeOptions['self'] = {
    addEventListener: (_type, listener) => void listeners.add(listener),
    removeEventListener: (_type, listener) => void listeners.delete(listener),
  }
  return { self, listeners }
}

/** The window that holds the player: it keeps what it was sent, and to which origin. */
function fakeHost() {
  const posted: Posted[] = []
  const waiting = new Map<number, (reply: PlayerAnswer) => void>()
  return {
    posted,
    postMessage(message: unknown, targetOrigin: string) {
      posted.push({ message, origin: targetOrigin })
      const reply = readAnswer(message)
      if (!reply) return
      waiting.get(reply.id)?.(reply)
      waiting.delete(reply.id)
    },
    answerTo: (id: number) => new Promise<PlayerAnswer>((resolve) => waiting.set(id, resolve)),
    answers: () => posted.flatMap(({ message }) => readAnswer(message) ?? []),
    /** What was told of one kind of event, in order. */
    events<Name extends PlayerEventName>(name: Name): PlayerEvents[Name][] {
      return posted.flatMap(({ message }) => {
        const told = readEvent(message)
        return told && told.event === name ? [told.data as PlayerEvents[Name]] : []
      })
    },
    /** The origins one kind of event was sent to. */
    sentTo: (name: PlayerEventName) =>
      posted.filter(({ message }) => readEvent(message)?.event === name).map(({ origin }) => origin),
  }
}

interface StageInit {
  /** The pieces the player opens, in the order it is asked to. */
  pieces?: Town[]
  open?: BridgeOptions['open']
  fetch?: BridgeOptions['fetch']
  resumeMs?: number
  /** False for a player's page opened by itself, with no page around it. */
  held?: boolean
}

/** A player in a page: the bridge, its two windows, and ways to ask it things as that page would. */
function stage(init: StageInit = {}) {
  const { self, listeners } = fakeSelf()
  const host = fakeHost()
  const waitingPieces = [...(init.pieces ?? [])]
  const open = vi.fn<BridgeOptions['open']>(
    init.open ??
      (async () => {
        const next = waitingPieces.shift()
        if (!next) throw new Error('The test has no piece to open.')
        return next.piece
      }),
  )
  const bridge = startBridge({
    self,
    host: init.held === false ? null : host,
    open,
    ...(init.fetch ? { fetch: init.fetch } : {}),
    ...(init.resumeMs === undefined ? {} : { resumeMs: init.resumeMs }),
  })
  let nextId = 1

  /** Says something to the player, as a window would. */
  const send = (data: unknown, origin = GAME, source: unknown = host) => {
    for (const listener of [...listeners]) listener({ data, origin, source })
  }
  /** Asks the player something as the page that holds it would, and waits for what it answers. */
  const ask = (call: PlayerCallName, args: Record<string, unknown> = {}, origin = GAME): Promise<PlayerAnswer> => {
    const id = nextId
    nextId += 1
    const answered = host.answerTo(id)
    send({ [PLAYER_TAG]: PLAYER_VERSION, id, call, args }, origin)
    return answered
  }
  /** The state a call was answered with. */
  const done = async (call: PlayerCallName, args: Record<string, unknown> = {}): Promise<PlayerState> => {
    const reply = await ask(call, args)
    if (!reply.ok) throw new Error(`The call was refused: ${reply.error}`)
    return reply.result
  }
  /** Why a call was refused. */
  const refused = async (call: PlayerCallName, args: Record<string, unknown> = {}): Promise<string> => {
    const reply = await ask(call, args)
    if (reply.ok) throw new Error(`"${call}" was not refused.`)
    return reply.error
  }
  return { bridge, host, listeners, open, send, ask, done, refused }
}

/** A player with a piece open, and nothing yet said to its host since. */
async function opened(town: Town = pieceOf(), init: Omit<StageInit, 'pieces'> = {}) {
  const made = stage({ ...init, pieces: [town] })
  const state = await made.done('open', { file: FILE })
  await settle()
  made.host.posted.length = 0
  return { ...made, town, state }
}

afterEach(() => {
  vi.useRealTimers()
  vi.restoreAllMocks()
})

describe('a player that has just started', () => {
  it('tells the page that holds it that it is up, whichever page that is', () => {
    const { host, listeners } = stage()
    expect(host.posted).toEqual([{ message: eventMessage('ready', { version: PLAYER_VERSION }), origin: '*' }])
    expect(listeners.size).toBe(1)
  })

  it('stands closed, at full volume', async () => {
    const { bridge, done, host } = stage()
    expect(bridge.state).toEqual(CLOSED)
    expect(bridge.piece).toBeNull()
    expect(await done('state')).toEqual(CLOSED)
    // Nothing changed: there is no state to tell of.
    await settle()
    expect(host.events('state')).toEqual([])
  })

  it('refuses whatever needs a piece until one is open', async () => {
    const { refused, open } = stage()
    const asked: [PlayerCallName, Record<string, unknown>][] = [
      ['play', {}],
      ['stop', {}],
      ['go', { scene: 'Dawn' }],
      ['dial', { dial: 'Energy', value: 0.5 }],
      ['cue', { cue: 'Bell' }],
      ['sound', { sound: 'Bowl', in: false }],
      ['follow', { on: true }],
      ['reset', {}],
    ]
    for (const [call, args] of asked) expect(await refused(call, args)).toMatch(/No piece is open/)
    expect(open).not.toHaveBeenCalled()
  })

  it('answers how loud it is to be with no piece open', async () => {
    const { done, host } = stage()
    expect(await done('volume', { value: 0.4 })).toEqual({ ...CLOSED, volume: 0.4 })
    await settle()
    expect(host.events('state')).toEqual([{ ...CLOSED, volume: 0.4 }])
  })
})

describe('who the player listens to', () => {
  it('hears only the window that holds it', async () => {
    const { send, host, open } = stage()
    host.posted.length = 0
    const call = { [PLAYER_TAG]: PLAYER_VERSION, id: 1, call: 'open', args: { file: FILE } }
    send(call, GAME, { postMessage: () => {} })
    send(call, GAME, null)
    send({ [PLAYER_TAG]: PLAYER_VERSION, id: 2, call: 'dance' }, GAME, {})
    await settle()
    expect(host.posted).toEqual([])
    expect(open).not.toHaveBeenCalled()
  })

  it('leaves alone what is not a call', async () => {
    const { send, host } = stage()
    host.posted.length = 0
    send({ id: 1, call: 'state', args: {} })
    send('state')
    send(null)
    send({ [PLAYER_TAG]: PLAYER_VERSION, id: 1, ok: true, result: CLOSED })
    send(eventMessage('ready', { version: PLAYER_VERSION }))
    await settle()
    expect(host.posted).toEqual([])
  })

  it('refuses a call it does not know by the number it came with', async () => {
    const { send, host } = stage()
    host.posted.length = 0
    send({ [PLAYER_TAG]: 2, id: 41, call: 'dance', args: { fast: true } })
    await settle()
    expect(host.posted).toHaveLength(1)
    expect(host.posted[0].origin).toBe(GAME)
    expect(host.answers()).toEqual([
      { [PLAYER_TAG]: PLAYER_VERSION, id: 41, ok: false, error: expect.stringContaining('does not know "dance"') },
    ])
  })

  // A call this player knows, with something that is not an object where its arguments go: the reason
  // names the arguments, not the call.
  it('refuses a call it knows whose arguments it cannot read, and says that is why', async () => {
    const { send, host } = stage()
    host.posted.length = 0
    send({ [PLAYER_TAG]: PLAYER_VERSION, id: 42, call: 'state', args: null })
    send({ [PLAYER_TAG]: PLAYER_VERSION, id: 43, call: 'stop', args: ['now'] })
    await settle()
    const replies = host.answers()
    expect(replies.map((reply) => [reply.id, reply.ok])).toEqual([
      [42, false],
      [43, false],
    ])
    for (const reply of replies) {
      const error = reply.ok ? '' : reply.error
      expect(error).not.toContain('does not know')
      expect(error).toContain('arguments')
    }
  })

  it('answers nobody when no page holds it, and still does what its own page asks', async () => {
    const town = pieceOf()
    const { bridge, send, host, open } = stage({ held: false, pieces: [town] })
    send({ [PLAYER_TAG]: PLAYER_VERSION, id: 1, call: 'state', args: {} })
    send({ [PLAYER_TAG]: PLAYER_VERSION, id: 2, call: 'dance' })
    await settle()
    expect(host.posted).toEqual([])

    expect(await bridge.call('open', { file: FILE })).toMatchObject({ open: true, name: 'Town' })
    expect(open).toHaveBeenCalledTimes(1)
    expect(await bridge.call('go', { scene: 'Night' })).toMatchObject({ scene: 'scene-2' })
    await expect(bridge.call('go', { scene: 'Noon' })).rejects.toThrow(/no scene called "Noon"/)
    await settle()
    expect(host.posted).toEqual([])
  })
})

describe('opening a piece', () => {
  it('opens the bytes it is handed, and answers where the piece stands', async () => {
    const town = pieceOf({ silent: [{ name: 'Rain', why: 'Its audio is not with the piece.' }] })
    const { done, open, bridge } = stage({ pieces: [town] })
    const state = await done('open', { file: FILE })
    expect(open).toHaveBeenCalledTimes(1)
    const bytes = open.mock.calls[0][0]
    expect(bytes).toBeInstanceOf(Uint8Array)
    expect([...bytes]).toEqual([1, 2, 3, 4])
    expect(state).toEqual({
      open: true,
      name: 'Town',
      sound: false,
      playing: false,
      bpm: 90,
      scenes: [
        { id: 'scene-1', name: 'Dawn' },
        { id: 'scene-2', name: 'Night' },
      ],
      cues: [{ id: 'cue-1', name: 'Bell' }],
      dials: [
        { id: 'energy', name: 'Energy', value: 1, rest: 1 },
        { id: 'space', name: 'Space', value: 0.5, rest: 0.5 },
        { id: 'tone', name: 'Tone', value: 0.5, rest: 0.5 },
        { id: 'glow', name: 'Glow', value: 0.2, rest: 0.2 },
      ],
      sounds: [
        { id: BED, name: 'Low hum', in: true },
        { id: BELL, name: 'Bowl', in: true },
        { id: WIND, name: 'Hill wind', in: true },
      ],
      scene: null,
      queued: null,
      following: false,
      performing: false,
      volume: 1,
      silent: [{ name: 'Rain', why: 'Its audio is not with the piece.' }],
    })
    expect(bridge.piece).toBe(town.piece)
    expect(bridge.state).toEqual(state)
  })

  it('fetches a piece it is told the address of', async () => {
    const town = pieceOf()
    const fetched: string[] = []
    const { done, open } = stage({
      pieces: [town],
      fetch: async (url) => {
        fetched.push(url)
        return Uint8Array.from([9, 8]).buffer
      },
    })
    expect(await done('open', { url: 'https://game.example/town.ambient' })).toMatchObject({ open: true })
    expect(fetched).toEqual(['https://game.example/town.ambient'])
    expect([...open.mock.calls[0][0]]).toEqual([9, 8])
  })

  it('takes the bytes before the address when it is given both', async () => {
    const fetch = vi.fn(async () => new ArrayBuffer(1))
    const { done, open } = stage({ pieces: [pieceOf()], fetch })
    await done('open', { file: FILE, url: 'https://game.example/town.ambient' })
    expect(fetch).not.toHaveBeenCalled()
    expect([...open.mock.calls[0][0]]).toEqual([1, 2, 3, 4])
  })

  it('refuses to open nothing, and keeps the piece it has', async () => {
    const { refused, open, town, bridge } = await opened()
    open.mockClear()
    for (const args of [{}, { url: '' }, { file: 'town.ambient' }, { file: new Uint8Array(4) }, { url: 7 }]) {
      expect(await refused('open', args)).toMatch(/"file".*"url"/)
    }
    expect(open).not.toHaveBeenCalled()
    expect(town.log.closed).toBe(0)
    expect(bridge.piece).toBe(town.piece)
  })

  it('says why a piece could not be fetched, and keeps the piece it has', async () => {
    const { refused, town, bridge } = await opened(pieceOf(), {
      fetch: async () => {
        throw new Error('The piece at /gone.ambient could not be fetched (404).')
      },
    })
    expect(await refused('open', { url: '/gone.ambient' })).toMatch(/could not be fetched \(404\)/)
    expect(town.log.closed).toBe(0)
    expect(bridge.piece).toBe(town.piece)
  })

  it('closes the piece that was open when another is opened', async () => {
    const first = pieceOf()
    const second = pieceOf({ name: 'Harbour', set: emptyPerformSet() })
    const { done, bridge } = stage({ pieces: [first, second] })
    await done('open', { file: FILE })
    expect(first.listening()).toBe(3)
    const state = await done('open', { file: FILE })
    expect(first.log.closed).toBe(1)
    expect(first.listening()).toBe(0)
    expect(second.log.closed).toBe(0)
    expect(state).toMatchObject({ open: true, name: 'Harbour', scenes: [], cues: [] })
    expect(bridge.piece).toBe(second.piece)
  })

  it('says why a file could not be opened, and is left with no piece', async () => {
    const first = pieceOf()
    const { done, refused, ask, bridge } = stage({
      open: vi
        .fn<BridgeOptions['open']>()
        .mockResolvedValueOnce(first.piece)
        .mockRejectedValueOnce(new Error('This file is not a piece this player can read.')),
    })
    await done('open', { file: FILE })
    expect(await refused('open', { file: FILE })).toMatch(/not a piece this player can read/)
    // The one before was let go of to make room.
    expect(first.log.closed).toBe(1)
    expect(bridge.piece).toBeNull()
    expect(await done('state')).toEqual(CLOSED)
    expect(await ask('play')).toMatchObject({ ok: false })
  })
})

describe('playing', () => {
  it('asks the browser for sound, and starts the piece a little ahead of the clock once it is on', async () => {
    const { done, town } = await opened()
    const state = await done('play')
    expect(START_LEAD_SEC).toBe(0.2)
    expect(town.log).toMatchObject({ resumed: 1, started: 1, startedAt: [12 + START_LEAD_SEC] })
    expect(state).toMatchObject({ sound: true, playing: true, scene: null })
  })

  it('tells of the first beat and the first bar itself, before the piece starts, with when they fall', async () => {
    const { ask, host, town } = await opened()
    const start = town.piece.transport.start
    // What the host had been told of the music when the transport was started.
    let toldByThen: string[] = []
    vi.spyOn(town.piece.transport, 'start').mockImplementation((at) => {
      toldByThen = host.posted.flatMap(({ message }) => {
        const told = readEvent(message)
        return told && told.event !== 'state' ? [told.event] : []
      })
      start(at)
    })
    town.clock.now = 40
    expect(await ask('play', {}, 'https://other.example')).toMatchObject({ ok: true })
    const time = 40 + START_LEAD_SEC
    expect(toldByThen).toEqual(['beat', 'bar'])
    expect(host.events('beat')).toEqual([{ bar: 1, beat: 1, pass: 1, time, now: 40 }])
    expect(host.events('bar')).toEqual([{ bar: 1, pass: 1, time, now: 40 }])
    expect(town.log.startedAt).toEqual([time])
    expect(host.sentTo('beat')).toEqual(['https://other.example'])
    expect(host.sentTo('bar')).toEqual(['https://other.example'])
  })

  it('tells of no first line when the piece already plays', async () => {
    const { done, host, town } = await opened(pieceOf({ sound: 'on' }))
    await done('play')
    await done('play', { scene: 'Night' })
    expect(host.events('beat')).toHaveLength(1)
    expect(host.events('bar')).toHaveLength(1)
    expect(town.log.started).toBe(1)
  })

  it('tells of the first line again when the piece is started again after a stop', async () => {
    const { done, host, town } = await opened(pieceOf({ sound: 'on' }))
    await done('play')
    await done('stop')
    town.clock.now = 30
    await done('play')
    expect(host.events('bar')).toEqual([
      { bar: 1, pass: 1, time: 12 + START_LEAD_SEC, now: 12 },
      { bar: 1, pass: 1, time: 30 + START_LEAD_SEC, now: 30 },
    ])
    expect(host.events('beat').map((told) => told.time)).toEqual([12 + START_LEAD_SEC, 30 + START_LEAD_SEC])
  })

  it('asks for nothing when the sound is on, and starts nothing that plays', async () => {
    const { done, town } = await opened(pieceOf({ sound: 'on' }))
    expect(await done('play')).toMatchObject({ sound: true, playing: true })
    expect(await done('play')).toMatchObject({ playing: true })
    expect(town.log).toMatchObject({ resumed: 0, started: 1 })
  })

  it('opens in a scene when one is named: at once, before the piece starts', async () => {
    const { done, town } = await opened()
    const go = vi.spyOn(town.rig, 'go')
    const start = vi.spyOn(town.piece.transport, 'start')
    const state = await done('play', { scene: 'night' })
    expect(go.mock.calls).toEqual([['scene-2', { quantize: 'none', morphBars: 0 }]])
    expect(start).toHaveBeenCalledTimes(1)
    expect(go.mock.invocationCallOrder[0]).toBeLessThan(start.mock.invocationCallOrder[0])
    expect(state).toMatchObject({ playing: true, scene: 'scene-2', performing: true })
  })

  it('refuses a scene the piece does not have before it asks for sound', async () => {
    const { refused, town, host } = await opened()
    expect(await refused('play', { scene: 'Noon' })).toMatch(/no scene called "Noon"/)
    expect(town.log).toMatchObject({ resumed: 0, started: 0 })
    expect(host.events('beat')).toEqual([])
  })

  it('is refused when the browser says no, without waiting, and tells of no bar', async () => {
    const { refused, town, host } = await opened(pieceOf({ sound: 'refused' }), { resumeMs: 60_000 })
    expect(await refused('play')).toMatch(/has not let the sound start.*press/)
    expect(town.log).toMatchObject({ resumed: 1, started: 0 })
    expect(host.events('beat')).toEqual([])
    expect(host.events('bar')).toEqual([])
  })

  it('stops the piece', async () => {
    const { done, town } = await opened(pieceOf({ sound: 'on' }))
    await done('play')
    expect(await done('stop')).toMatchObject({ playing: false, sound: true })
    expect(town.log.stopped).toBe(1)
  })

  describe('where the browser wants a press first and never answers', () => {
    it('is refused once it has waited as long as it was told, and starts nothing', async () => {
      const { ask, town, host } = await opened(pieceOf({ sound: 'never' }), { resumeMs: 200 })
      const go = vi.spyOn(town.rig, 'go')
      vi.useFakeTimers()
      let reply: PlayerAnswer | null = null
      void ask('play', { scene: 'Night' }).then((answered) => {
        reply = answered
      })
      await vi.advanceTimersByTimeAsync(199)
      expect(reply).toBeNull()
      await vi.advanceTimersByTimeAsync(1)
      expect(reply).toMatchObject({ ok: false, error: expect.stringMatching(/has not let the sound start/) })
      expect(town.log).toMatchObject({ resumed: 1, started: 0 })
      expect(go).not.toHaveBeenCalled()
      expect(host.events('beat')).toEqual([])
      expect(host.events('bar')).toEqual([])
      expect(vi.getTimerCount()).toBe(0)
    })

    it('waits a second and a half unless told how long', async () => {
      expect(DEFAULT_RESUME_MS).toBe(1500)
      const { ask } = await opened(pieceOf({ sound: 'never' }))
      vi.useFakeTimers()
      let reply: PlayerAnswer | null = null
      void ask('play').then((answered) => {
        reply = answered
      })
      await vi.advanceTimersByTimeAsync(DEFAULT_RESUME_MS - 1)
      expect(reply).toBeNull()
      await vi.advanceTimersByTimeAsync(1)
      expect(reply).toMatchObject({ ok: false })
    })

    it('leaves no timer behind when the sound does come on', async () => {
      const { ask, town } = await opened(pieceOf({ sound: 'press' }), { resumeMs: 200 })
      vi.useFakeTimers()
      let reply: PlayerAnswer | null = null
      void ask('play').then((answered) => {
        reply = answered
      })
      await vi.advanceTimersByTimeAsync(0)
      expect(reply).toMatchObject({ ok: true })
      expect(town.log.started).toBe(1)
      expect(vi.getTimerCount()).toBe(0)
    })
  })
})

describe('going to a scene', () => {
  it('finds it by its name, by its id, and by its name in another case', async () => {
    const { done, town } = await opened()
    const go = vi.spyOn(town.rig, 'go')
    await done('go', { scene: 'Night' })
    await done('go', { scene: 'scene-1' })
    await done('go', { scene: 'NIGHT' })
    // With nothing said of the line or the morph, both are the piece's own.
    expect(go.mock.calls).toEqual([
      ['scene-2', {}],
      ['scene-1', {}],
      ['scene-2', {}],
    ])
  })

  it('answers with the piece in that scene', async () => {
    const { done } = await opened()
    expect(await done('go', { scene: 'Dawn' })).toMatchObject({
      scene: 'scene-1',
      performing: true,
      sounds: [
        { id: BED, in: true },
        { id: BELL, in: false },
        { id: WIND, in: true },
      ],
    })
    const night = await done('go', { scene: 'Night' })
    expect(night.sounds.map((sound) => sound.in)).toEqual([true, true, true])
    expect(night.dials.find((dial) => dial.id === 'glow')).toEqual({ id: 'glow', name: 'Glow', value: 0.9, rest: 0.2 })
  })

  it('goes on the line it is told: now is no line at all, and the rest are the rig’s own words', async () => {
    const { done, town } = await opened()
    const go = vi.spyOn(town.rig, 'go')
    for (const on of ['now', 'beat', 'bar', 4]) await done('go', { scene: 'Night', on })
    expect(go.mock.calls.map(([, options]) => options)).toEqual([
      { quantize: 'none' },
      { quantize: 'beat' },
      { quantize: 'bar' },
      { quantize: 4 },
    ])
  })

  it('morphs over the bars it is told, from none to 64', async () => {
    const { done, town } = await opened()
    const go = vi.spyOn(town.rig, 'go')
    await done('go', { scene: 'Night', over: 0 })
    await done('go', { scene: 'Night', over: 2.5, on: 'beat' })
    await done('go', { scene: 'Night', over: 64 })
    expect(go.mock.calls.map(([, options]) => options)).toEqual([
      { morphBars: 0 },
      { quantize: 'beat', morphBars: 2.5 },
      { morphBars: 64 },
    ])
  })

  it('refuses a scene the piece does not have, and names the ones it has', async () => {
    const { refused, town } = await opened()
    const go = vi.spyOn(town.rig, 'go')
    const why = await refused('go', { scene: 'Noon' })
    expect(why).toMatch(/no scene called "Noon"/)
    expect(why).toMatch(/Dawn, Night/)
    expect(go).not.toHaveBeenCalled()
  })

  it('says a piece with no scenes has none', async () => {
    const { refused } = await opened(pieceOf({ set: emptyPerformSet() }))
    expect(await refused('go', { scene: 'Dawn' })).toMatch(/It has: none/)
  })

  it('refuses a scene that is not named', async () => {
    const { refused } = await opened()
    for (const args of [{}, { scene: '' }, { scene: '  ' }, { scene: 2 }]) {
      expect(await refused('go', args)).toMatch(/Name the scene/)
    }
  })

  it('refuses a line or a morph it cannot read, and goes nowhere', async () => {
    const { refused, town } = await opened()
    const go = vi.spyOn(town.rig, 'go')
    for (const on of ['soon', 0, 65, 1.5, true]) {
      expect(await refused('go', { scene: 'Night', on })).toMatch(/"on" is "now", "beat", "bar" or a whole number/)
    }
    for (const over of [-1, 65]) {
      expect(await refused('go', { scene: 'Night', over })).toMatch(/"over" is a number of bars from 0 to 64/)
    }
    for (const over of ['two', Number.NaN, null]) {
      expect(await refused('go', { scene: 'Night', over })).toMatch(/"over" is a number/)
    }
    expect(go).not.toHaveBeenCalled()
  })
})

describe('turning a dial', () => {
  it('finds the dial by its name or its id, and answers with where it is and where it rests', async () => {
    const { done, town } = await opened()
    const dial = vi.spyOn(town.rig, 'dial')
    const state = await done('dial', { dial: 'glow', value: 0.7 })
    expect(state.dials.find((entry) => entry.id === 'glow')).toEqual({ id: 'glow', name: 'Glow', value: 0.7, rest: 0.2 })
    expect(state.performing).toBe(true)
    const energy = await done('dial', { dial: 'ENERGY', value: 0.25 })
    expect(energy.dials[0]).toEqual({ id: 'energy', name: 'Energy', value: 0.25, rest: 1 })
    expect(dial.mock.calls).toEqual([
      ['glow', 0.7, {}],
      ['energy', 0.25, {}],
    ])
  })

  it('takes as long over it as it is told, and never less than no time', async () => {
    const { done, town } = await opened()
    const dial = vi.spyOn(town.rig, 'dial')
    await done('dial', { dial: 'Glow', value: 0.5, seconds: 2 })
    await done('dial', { dial: 'Glow', value: 0.6, seconds: -3 })
    expect(dial.mock.calls).toEqual([
      ['glow', 0.5, { seconds: 2 }],
      ['glow', 0.6, { seconds: 0 }],
    ])
  })

  it('refuses a dial the piece does not have, and names the ones it has', async () => {
    const { refused } = await opened()
    const why = await refused('dial', { dial: 'Warmth', value: 0.5 })
    expect(why).toMatch(/no dial called "Warmth"/)
    expect(why).toMatch(/Energy, Space, Tone, Glow/)
    expect(await refused('dial', { value: 0.5 })).toMatch(/Name the dial/)
  })

  it('refuses a value or a time that is no number, and turns nothing', async () => {
    const { refused, town } = await opened()
    const dial = vi.spyOn(town.rig, 'dial')
    for (const value of ['half', undefined, null, Number.POSITIVE_INFINITY]) {
      expect(await refused('dial', { dial: 'Glow', value })).toMatch(/"value" is a number/)
    }
    expect(await refused('dial', { dial: 'Glow', value: 0.5, seconds: 'slowly' })).toMatch(/"seconds" is a number/)
    expect(dial).not.toHaveBeenCalled()
  })
})

describe('playing a cue', () => {
  it('plays it on the cue’s own line, or on the one it is told', async () => {
    const { done, town } = await opened(pieceOf({ sound: 'on' }))
    const cue = vi.spyOn(town.rig, 'cue').mockReturnValue(12.5)
    await done('cue', { cue: 'Bell' })
    await done('cue', { cue: 'cue-1', on: 'bar' })
    await done('cue', { cue: 'bell', on: 'now' })
    expect(cue.mock.calls).toEqual([
      ['cue-1', {}],
      ['cue-1', { quantize: 'bar' }],
      ['cue-1', { quantize: 'none' }],
    ])
  })

  it('is refused while the sound is not on, and says to play first', async () => {
    const { refused } = await opened()
    const why = await refused('cue', { cue: 'Bell' })
    expect(why).toMatch(/"Bell" could not be played/)
    expect(why).toMatch(/the sound is not on yet/)
  })

  it('is refused with the sound on when the cue’s sound is not there to play', async () => {
    const { refused } = await opened(pieceOf({ sound: 'on' }))
    const why = await refused('cue', { cue: 'cue-1' })
    expect(why).toMatch(/"Bell" could not be played/)
    expect(why).toMatch(/its sound is not with the piece/)
  })

  it('refuses a cue the piece does not have, and a line it cannot read', async () => {
    const { refused, town } = await opened(pieceOf({ sound: 'on' }))
    const cue = vi.spyOn(town.rig, 'cue').mockReturnValue(12.5)
    const why = await refused('cue', { cue: 'Gong' })
    expect(why).toMatch(/no cue called "Gong"/)
    expect(why).toMatch(/It has: Bell/)
    expect(await refused('cue', { cue: 'Bell', on: 'soon' })).toMatch(/"on" is/)
    expect(cue).not.toHaveBeenCalled()
  })
})

describe('bringing a sound in or out', () => {
  it('finds the sound by its name or its track, and rides it out or in', async () => {
    const { done, town } = await opened()
    const ride = vi.spyOn(town.rig, 'ride')
    const out = await done('sound', { sound: 'bowl', in: false })
    expect(out.sounds).toEqual([
      { id: BED, name: 'Low hum', in: true },
      { id: BELL, name: 'Bowl', in: false },
      { id: WIND, name: 'Hill wind', in: true },
    ])
    expect(out.performing).toBe(true)
    const back = await done('sound', { sound: BELL, in: true, on: 'now' })
    expect(back.sounds[1].in).toBe(true)
    await done('sound', { sound: 'Hill wind', in: false, on: 2 })
    expect(ride.mock.calls).toEqual([
      [BELL, 0, {}],
      [BELL, 1, { quantize: 'none' }],
      [WIND, 0, { quantize: 2 }],
    ])
  })

  it('refuses a sound the piece does not have, and names the ones it has', async () => {
    const { refused } = await opened()
    const why = await refused('sound', { sound: 'Rain', in: false })
    expect(why).toMatch(/no sound called "Rain"/)
    expect(why).toMatch(/Low hum, Bowl, Hill wind/)
  })

  it('refuses when it is not told whether in or out, or on a line it cannot read', async () => {
    const { refused, town } = await opened()
    const ride = vi.spyOn(town.rig, 'ride')
    for (const value of [undefined, 1, 'out']) {
      expect(await refused('sound', { sound: 'Bowl', in: value })).toMatch(/"in" is true .* false/)
    }
    expect(await refused('sound', { sound: 'Bowl', in: false, on: 'later' })).toMatch(/"on" is/)
    expect(ride).not.toHaveBeenCalled()
  })
})

describe('following, and giving the piece back as composed', () => {
  it('lets the scenes hand over by their rules, or holds each', async () => {
    const { done, refused, town } = await opened()
    const follow = vi.spyOn(town.rig, 'follow')
    expect(await done('follow', { on: true })).toMatchObject({ following: true })
    expect(await done('follow', { on: false })).toMatchObject({ following: false })
    expect(follow.mock.calls).toEqual([[true], [false]])
    for (const on of [undefined, 1, 'yes']) expect(await refused('follow', { on })).toMatch(/"on" is true or false/)
    expect(follow).toHaveBeenCalledTimes(2)
  })

  it('resets every sound, dial and scene', async () => {
    const { done } = await opened()
    await done('go', { scene: 'Dawn' })
    await done('dial', { dial: 'Tone', value: 0.1 })
    expect(await done('reset')).toMatchObject({
      scene: null,
      performing: false,
      sounds: [{ in: true }, { in: true }, { in: true }],
      dials: [{ value: 1 }, { value: 0.5 }, { value: 0.5 }, { value: 0.2 }],
    })
  })

  it('resets over the time it is told, or the rig’s own', async () => {
    const { done, refused, town } = await opened()
    const reset = vi.spyOn(town.rig, 'reset')
    await done('reset')
    await done('reset', { seconds: 3 })
    await done('reset', { seconds: -1 })
    expect(reset.mock.calls).toEqual([[undefined], [3], [0]])
    expect(await refused('reset', { seconds: 'slowly' })).toMatch(/"seconds" is a number/)
    expect(reset).toHaveBeenCalledTimes(3)
  })
})

describe('how loud the player is', () => {
  it('is put on the piece, between nothing and all of it', async () => {
    const { done, town } = await opened()
    expect(town.log.volumes).toEqual([1])
    expect(await done('volume', { value: 0.4 })).toMatchObject({ volume: 0.4, performing: false })
    expect(await done('volume', { value: 1.5 })).toMatchObject({ volume: 1 })
    expect(await done('volume', { value: -2 })).toMatchObject({ volume: 0 })
    expect(town.log.volumes).toEqual([1, 0.4, 1, 0])
  })

  it('is remembered for a piece that is opened later', async () => {
    const first = pieceOf()
    const second = pieceOf()
    const { done } = stage({ pieces: [first, second] })
    await done('volume', { value: 0.3 })
    expect(await done('open', { file: FILE })).toMatchObject({ volume: 0.3 })
    expect(first.log.volumes).toEqual([0.3])
    await done('volume', { value: 0.6 })
    await done('open', { file: FILE })
    expect(second.log.volumes).toEqual([0.6])
  })

  it('stays where it was when it is told something that is no number', async () => {
    const { done, refused, town } = await opened()
    await done('volume', { value: 0.4 })
    for (const value of ['loud', undefined, Number.NaN]) {
      expect(await refused('volume', { value })).toMatch(/"value" is a number/)
    }
    expect(await done('state')).toMatchObject({ volume: 0.4 })
    expect(town.log.volumes).toEqual([1, 0.4])
  })
})

describe('calls, one after another', () => {
  it('holds a play that was sent while the piece was still opening until it is open', async () => {
    const town = pieceOf()
    const opening = gate<PlayedPiece>()
    const { ask, host } = stage({ open: () => opening.promise })
    const first = ask('open', { file: FILE })
    const second = ask('play', { scene: 'Night' })
    await settle()
    expect(host.answers()).toEqual([])
    expect(town.log.started).toBe(0)

    opening.resolve(town.piece)
    expect(await first).toMatchObject({ id: 1, ok: true, result: { open: true, playing: false } })
    expect(await second).toMatchObject({ id: 2, ok: true, result: { playing: true, scene: 'scene-2' } })
    expect(host.answers().map((reply) => reply.id)).toEqual([1, 2])
  })

  it('goes on to the next after one that was refused', async () => {
    const { ask, host } = await opened()
    const asked = [ask('go', { scene: 'Noon' }), ask('go', { scene: 'Night' }), ask('dial', { dial: 'Glow', value: 2 })]
    const replies = await Promise.all(asked)
    expect(replies.map((reply) => reply.ok)).toEqual([false, true, true])
    expect(host.answers().map((reply) => reply.id)).toEqual(replies.map((reply) => reply.id))
    // Each answer is the state as that call left it.
    expect(replies[1]).toMatchObject({ result: { scene: 'scene-2', dials: [{}, {}, {}, { value: 0.9 }] } })
    expect(replies[2]).toMatchObject({ result: { dials: [{}, {}, {}, { value: 1 }] } })
  })

  it('does what its own page asks in the same line as what its host asks', async () => {
    const town = pieceOf()
    const opening = gate<PlayedPiece>()
    const { ask, bridge } = stage({ open: () => opening.promise })
    const first = ask('open', { file: FILE })
    const own = bridge.call('go', { scene: 'Dawn' })
    opening.resolve(town.piece)
    await first
    expect(await own).toMatchObject({ scene: 'scene-1' })
  })
})

describe('where answers and events go', () => {
  it('answers the page a call came from, and anyone when that page has no origin', async () => {
    const { ask, host } = await opened()
    await ask('state', {}, 'https://game.example')
    await ask('state', {}, 'https://other.example')
    await ask('state', {}, 'null')
    await ask('state', {}, '')
    await ask('go', { scene: 'Noon' }, 'https://refused.example')
    expect(host.posted.filter(({ message }) => readAnswer(message)).map(({ origin }) => origin)).toEqual([
      'https://game.example',
      'https://other.example',
      '*',
      '*',
      'https://refused.example',
    ])
  })

  it('tells of what happens to the page that asked last', async () => {
    const { ask, host, town } = await opened()
    await ask('go', { scene: 'Night' }, 'https://game.example')
    await settle()
    town.emit({ type: 'bar', bar: 1, pass: 0, at: 12.1 })
    expect(host.sentTo('state')).toEqual(['https://game.example'])
    expect(host.sentTo('bar')).toEqual(['https://game.example'])

    await ask('go', { scene: 'Dawn' }, 'null')
    await settle()
    town.emit({ type: 'bar', bar: 2, pass: 0, at: 14.1 })
    expect(host.sentTo('state')).toEqual(['https://game.example', '*'])
    expect(host.sentTo('bar')).toEqual(['https://game.example', '*'])
  })
})

describe('telling where the player stands', () => {
  it('tells of a first piece being open once, and not of the player standing closed before it', async () => {
    const town = pieceOf()
    const { done, host } = stage({ pieces: [town] })
    const state = await done('open', { file: FILE })
    await settle()
    expect(host.events('state')).toEqual([state])
    expect(state.open).toBe(true)
  })

  it('tells of the player standing closed between one piece and the next', async () => {
    const opening = gate<PlayedPiece>()
    const first = pieceOf()
    const second = pieceOf({ name: 'Harbour' })
    const open = vi.fn<BridgeOptions['open']>().mockResolvedValueOnce(first.piece).mockReturnValueOnce(opening.promise)
    const { done, ask, host } = stage({ open })
    await done('open', { file: FILE })
    await settle()
    host.posted.length = 0

    const asked = ask('open', { file: FILE })
    await settle()
    expect(host.events('state')).toEqual([CLOSED])
    opening.resolve(second.piece)
    await asked
    await settle()
    expect(host.events('state').map((state) => state.name)).toEqual([null, 'Harbour'])
  })

  it('tells of being closed when a file could not be opened, having had a piece', async () => {
    const first = pieceOf()
    const open = vi
      .fn<BridgeOptions['open']>()
      .mockResolvedValueOnce(first.piece)
      .mockRejectedValueOnce(new Error('This file is not a piece this player can read.'))
    const { done, refused, host } = stage({ open })
    await done('open', { file: FILE })
    await refused('open', { file: FILE })
    await settle()
    expect(host.events('state').map((state) => state.open)).toEqual([true, false])
  })

  it('says nothing of the state when a first file could not be opened', async () => {
    const { refused, host } = stage({
      open: async () => {
        throw new Error('This file is not a piece this player can read.')
      },
    })
    await refused('open', { file: FILE })
    await settle()
    expect(host.events('state')).toEqual([])
  })

  it('tells its host after a call that changed something, with the state as it is now', async () => {
    const { done, host } = await opened()
    const state = await done('go', { scene: 'Night' })
    await settle()
    expect(host.events('state')).toEqual([state])
  })

  it('tells once of many changes made together', async () => {
    const { host, town } = await opened()
    town.rig.ride(BELL, 0)
    town.rig.ride(WIND, 0)
    town.rig.dial('glow', 0.7)
    town.piece.transport.start(12)
    expect(host.events('state')).toEqual([])
    await settle()
    const told = host.events('state')
    expect(told).toHaveLength(1)
    expect(told[0]).toMatchObject({
      playing: true,
      performing: true,
      sounds: [{ in: true }, { in: false }, { in: false }],
      dials: [{}, {}, {}, { value: 0.7 }],
    })
  })

  it('says nothing again when nothing is different', async () => {
    const { done, host, town } = await opened()
    await done('go', { scene: 'Night' })
    await settle()
    expect(host.events('state')).toHaveLength(1)
    // Asked where it stands, told to go where it already is, and a transport that only stirs.
    await done('state')
    await done('go', { scene: 'Night' })
    town.stir()
    await settle()
    expect(host.events('state')).toHaveLength(1)
  })

  it('tells of the sound coming on and the piece starting', async () => {
    const { done, host } = await opened()
    await done('play')
    await settle()
    expect(host.events('state').at(-1)).toMatchObject({ sound: true, playing: true })
  })

  it('tells its own page after every change, until that page stops listening', async () => {
    const { bridge, done, town } = await opened()
    const heard: PlayerState[] = []
    const stop = bridge.subscribe(() => heard.push(bridge.state))
    await done('go', { scene: 'Night' })
    await settle()
    expect(heard.map((state) => state.scene)).toEqual(['scene-2'])
    town.stir()
    await settle()
    expect(heard).toHaveLength(1)
    stop()
    await done('go', { scene: 'Dawn' })
    await settle()
    expect(heard).toHaveLength(1)
  })

  it('hands out the same state while nothing changes, and another once something has', async () => {
    const { bridge, town } = await opened()
    const before = bridge.state
    expect(bridge.state).toBe(before)
    town.rig.dial('glow', 0.7)
    expect(bridge.state).not.toBe(before)
    expect(bridge.state.dials[3].value).toBe(0.7)
  })

  it('hands out the same state after a call that changed nothing, and answers with it', async () => {
    const { bridge, done, refused } = await opened()
    const before = bridge.state
    await done('state')
    expect(bridge.state).toBe(before)
    await refused('go', { scene: 'Noon' })
    expect(bridge.state).toBe(before)
    // Its own page is handed the very object.
    expect(await bridge.call('state', {})).toBe(before)

    const moved = await bridge.call('go', { scene: 'Night' })
    expect(moved).not.toBe(before)
    expect(bridge.state).toBe(moved)
  })

  it('hands out the same state after the piece stirred with nothing different to show for it', async () => {
    const { bridge, town } = await opened()
    const before = bridge.state
    town.stir()
    expect(bridge.state).toEqual(before)
    expect(bridge.state).toBe(before)
  })

  it('hands out the same closed state with no piece open', async () => {
    const { bridge } = stage()
    const before = bridge.state
    expect(await bridge.call('state', {})).toBe(before)
    expect(bridge.state).toBe(before)
  })
})

describe('telling of the music', () => {
  it('counts bars, beats and passes from 1, with when each falls and what time it is now', async () => {
    const { host, town } = await opened()
    town.clock.now = 19.9
    town.emit({ type: 'bar', bar: 1, pass: 0, at: 20 })
    town.emit({ type: 'beat', bar: 1, beat: 0, pass: 0, at: 20 })
    town.clock.now = 30.4
    town.emit({ type: 'beat', bar: 3, beat: 2, pass: 1, at: 30.5 })
    town.emit({ type: 'bar', bar: 7, pass: 4, at: 36 })
    expect(host.events('bar')).toEqual([
      { bar: 2, pass: 1, time: 20, now: 19.9 },
      { bar: 8, pass: 5, time: 36, now: 30.4 },
    ])
    expect(host.events('beat')).toEqual([
      { bar: 2, beat: 1, pass: 1, time: 20, now: 19.9 },
      { bar: 4, beat: 3, pass: 2, time: 30.5, now: 30.4 },
    ])
  })

  it('does not tell again of the line the piece starts on, which play told of itself', async () => {
    const { host, town } = await opened()
    town.emit({ type: 'beat', bar: 0, beat: 0, pass: 0, at: 12.2 })
    town.emit({ type: 'bar', bar: 0, pass: 0, at: 12.2 })
    expect(host.posted).toEqual([])
    // The rest of the first bar is told of, and the first line again each time the loop comes round.
    town.emit({ type: 'beat', bar: 0, beat: 1, pass: 0, at: 12.7 })
    town.emit({ type: 'beat', bar: 0, beat: 0, pass: 1, at: 28.2 })
    town.emit({ type: 'bar', bar: 0, pass: 1, at: 28.2 })
    expect(host.events('beat')).toEqual([
      { bar: 1, beat: 2, pass: 1, time: 12.7, now: 12 },
      { bar: 1, beat: 1, pass: 2, time: 28.2, now: 12 },
    ])
    expect(host.events('bar')).toEqual([{ bar: 1, pass: 2, time: 28.2, now: 12 }])
  })

  it('tells of the scene the music comes into, by its id and its name', async () => {
    const { host, town } = await opened()
    town.emit({ type: 'scene', scene: 'scene-2', at: 14, seconds: 0 })
    town.emit({ type: 'scene', scene: null, at: 16, seconds: 0 })
    town.emit({ type: 'scene', scene: 'gone', at: 18, seconds: 0 })
    expect(host.events('scene')).toEqual([
      { id: 'scene-2', name: 'Night', time: 14, now: 12 },
      { id: null, name: null, time: 16, now: 12 },
      { id: 'gone', name: null, time: 18, now: 12 },
    ])
  })

  it('tells of the scene that waits with the beats until it lands, and of none waiting with no count', async () => {
    const { host, town } = await opened()
    const beats = { queuedInBeats: 3 as number | null, followInBeats: null }
    vi.spyOn(town.rig, 'clock', 'get').mockReturnValue({ get: () => beats, subscribe: () => () => {} })
    town.emit({ type: 'queue', scene: 'scene-2' })
    town.emit({ type: 'queue', scene: null })
    // With the piece standing still there is no count.
    beats.queuedInBeats = null
    town.emit({ type: 'queue', scene: 'scene-1' })
    expect(host.events('queue')).toEqual([
      { id: 'scene-2', name: 'Night', beats: 3, now: 12 },
      { id: null, name: null, beats: null, now: 12 },
      { id: 'scene-1', name: 'Dawn', beats: null, now: 12 },
    ])
  })

  it('tells of a cue by its name, or by what it was played as when the set has none of it', async () => {
    const { host, town } = await opened()
    town.emit({ type: 'cue', cue: 'cue-1', at: 12.5 })
    town.emit({ type: 'cue', cue: 'sound-8', at: 13 })
    expect(host.events('cue')).toEqual([
      { id: 'cue-1', name: 'Bell', time: 12.5, now: 12 },
      { id: 'sound-8', name: 'sound-8', time: 13, now: 12 },
    ])
  })

  it('leaves rides, dials and the set to the state', async () => {
    const { host, town } = await opened()
    town.emit({ type: 'ride', track: BELL, value: 0, at: 12, seconds: 0 })
    town.emit({ type: 'dial', dial: 'glow', value: 0.5, at: 12, seconds: 0 })
    town.emit({ type: 'set' })
    await settle()
    expect(host.posted).toEqual([])
  })

  it('tells nothing more of a piece that was closed for another', async () => {
    const first = pieceOf()
    const second = pieceOf({ name: 'Harbour' })
    const { done, host } = stage({ pieces: [first, second] })
    await done('open', { file: FILE })
    await done('open', { file: FILE })
    await settle()
    host.posted.length = 0
    first.emit({ type: 'bar', bar: 1, pass: 0, at: 12 })
    first.rig.dial('glow', 0.7)
    first.piece.transport.start(12)
    await settle()
    expect(host.posted).toEqual([])
    second.emit({ type: 'bar', bar: 1, pass: 0, at: 12 })
    expect(host.events('bar')).toHaveLength(1)
  })
})

describe('a player that is done with', () => {
  it('stops listening and closes the piece', async () => {
    const { bridge, listeners, town, host, send } = await opened()
    await bridge.dispose()
    expect(listeners.size).toBe(0)
    expect(town.log.closed).toBe(1)
    expect(town.listening()).toBe(0)
    expect(bridge.piece).toBeNull()

    host.posted.length = 0
    send({ [PLAYER_TAG]: PLAYER_VERSION, id: 99, call: 'state', args: {} })
    town.emit({ type: 'bar', bar: 1, pass: 0, at: 12 })
    town.rig.dial('glow', 0.7)
    await settle()
    expect(host.posted).toEqual([])
  })

  it('refuses what its own page asks afterwards, and closes the piece once', async () => {
    const { bridge, town } = await opened()
    await bridge.dispose()
    await bridge.dispose()
    expect(town.log.closed).toBe(1)
    await expect(bridge.call('state', {})).rejects.toThrow(/The player is closed/)
    await expect(bridge.call('open', { file: FILE })).rejects.toThrow(/The player is closed/)
  })

  it('waits for a piece that is still opening, and closes that', async () => {
    const town = pieceOf()
    const opening = gate<PlayedPiece>()
    const { ask, bridge } = stage({ open: () => opening.promise })
    const asked = ask('open', { file: FILE })
    let disposed = false
    const closing = bridge.dispose().then(() => {
      disposed = true
    })
    await settle()
    expect(disposed).toBe(false)
    opening.resolve(town.piece)
    await asked
    await closing
    expect(town.log.closed).toBe(1)
    expect(bridge.piece).toBeNull()
  })

  it('leaves nothing open when a piece was asked for as it was going', async () => {
    const town = pieceOf()
    const opening = gate<PlayedPiece>()
    const { bridge, open } = stage({ open: () => opening.promise })
    const closing = bridge.dispose()
    const late = bridge.call('open', { file: FILE }).catch(() => null)
    await closing
    opening.resolve(town.piece)
    await late
    expect(bridge.piece).toBeNull()
    expect(town.log.closed).toBe(open.mock.calls.length)
  })
})

// 120 BPM in four: a beat is 0.5 s and a bar 2 s. The engine's audio clock starts at 100.
describe('a piece as it is opened, played through the bridge', () => {
  const START = 100

  /** What `openPiece` answers with, hand-made: an arrangement of two sounds, the library's engine over its mocks, and a rig on it. */
  function openedPiece(init: { loop?: boolean } = {}) {
    const arrangement = new Arrangement()
    arrangement.commit(
      [
        createSampleRegion({ sampleId: 7, name: 'Low hum', url: '/hum.wav', startSec: 0, sourceDurationSec: 4, id: 'a' }),
        createSampleRegion({ sampleId: 8, name: 'Bowl', url: '/bowl.wav', startSec: 4, sourceDurationSec: 4, id: 'b' }),
      ],
      'Paint',
    )
    arrangement.setPerform(townSet(), 'Add scenes')

    const ctx = createMockContext({ sampleRate: 48_000, currentTime: START })
    const engine = createEngine({
      context: asAudioContext(ctx),
      loop: { enabled: init.loop ?? true, lengthSec: 16 },
      setIntervalFn: () => 0 as unknown as ReturnType<typeof setInterval>,
      clearIntervalFn: () => {},
    })
    for (const track of [BED, BELL]) engine.addAudioTrack(track)
    const rig = new PerformRig(arrangement.snapshot.perform, { bpm: () => arrangement.bpm, seed: () => 1 })
    const unfollow = followPiece(rig, arrangement)
    rig.attach({ engine, strip: (track) => engineStrip(engine, track), host: () => {} })

    // The audio context as a page has it: suspended until it is asked from a press.
    let running = false
    const watching = new Set<() => void>()
    const context = {
      get currentTime() {
        return ctx.currentTime
      },
      get state() {
        return running ? 'running' : 'suspended'
      },
      resume: async () => {
        running = true
        for (const listener of [...watching]) listener()
      },
      addEventListener: (_type: 'statechange', listener: () => void) => void watching.add(listener),
      removeEventListener: (_type: 'statechange', listener: () => void) => void watching.delete(listener),
    }
    const log = { volumes: [] as number[], closed: 0 }
    const piece = {
      name: 'Town',
      arrangement,
      live: { context, engine },
      rig,
      silent: [{ name: 'Rain', why: 'Its audio is not with the piece.' }],
      setVolume: (value: number) => void log.volumes.push(value),
      close: async () => {
        log.closed += 1
        unfollow()
        rig.dispose()
      },
    } as unknown as OpenedPiece
    return {
      piece,
      engine,
      log,
      watching,
      /** Move the audio clock and run one scheduler pass, which is what tells the rig of the time. */
      advance: (sec: number) => {
        ctx.advanceClock(sec)
        engine.scheduler.tick('timer')
      },
    }
  }

  it('is known by its name, its tempo and the sounds that have a stroke', async () => {
    const { piece } = openedPiece()
    const { done } = stage({ open: async () => playedPiece(piece) })
    expect(await done('open', { file: FILE })).toMatchObject({
      open: true,
      name: 'Town',
      sound: false,
      playing: false,
      bpm: 120,
      scenes: [
        { id: 'scene-1', name: 'Dawn' },
        { id: 'scene-2', name: 'Night' },
      ],
      cues: [{ id: 'cue-1', name: 'Bell' }],
      sounds: [
        { id: BED, name: 'Low hum', in: true },
        { id: BELL, name: 'Bowl', in: true },
      ],
      silent: [{ name: 'Rain', why: 'Its audio is not with the piece.' }],
    })
  })

  it('starts on a press, goes to a scene on the bar and tells of every beat on the way, each once', async () => {
    const { piece, advance, engine } = openedPiece()
    const { done, host } = stage({ open: async () => playedPiece(piece) })
    await done('open', { file: FILE })
    expect(await done('play')).toMatchObject({ sound: true, playing: true })
    expect(engine.transport.state).toBe('playing')
    // The piece starts a little ahead of the clock: its bars fall from there.
    const first = START + START_LEAD_SEC

    advance(START_LEAD_SEC + 0.05)
    expect(await done('go', { scene: 'Night' })).toMatchObject({ scene: null, queued: 'scene-2' })
    // Asked just after a bar line: the next is four beats away.
    expect(host.events('queue')).toEqual([
      { id: 'scene-2', name: 'Night', beats: 4, now: expect.closeTo(first + 0.05) },
    ])
    for (let pass = 0; pass < 40; pass += 1) advance(0.05)
    await settle()

    expect(host.events('scene')).toEqual([
      { id: 'scene-2', name: 'Night', time: expect.closeTo(first + 2), now: expect.any(Number) },
    ])
    // The line the piece starts on is told of by play, and not again when the engine comes to it.
    expect(host.events('bar').map((told) => [told.bar, told.pass, told.time])).toEqual([
      [1, 1, expect.closeTo(first)],
      [2, 1, expect.closeTo(first + 2)],
    ])
    expect(host.events('beat').map((told) => [told.bar, told.beat, told.pass, told.time])).toEqual([
      [1, 1, 1, expect.closeTo(first)],
      [1, 2, 1, expect.closeTo(first + 0.5)],
      [1, 3, 1, expect.closeTo(first + 1)],
      [1, 4, 1, expect.closeTo(first + 1.5)],
      [2, 1, 1, expect.closeTo(first + 2)],
    ])
    // Each is told of a little before it falls.
    for (const told of host.events('beat')) {
      expect(told.time - told.now).toBeGreaterThan(0)
      expect(told.time - told.now).toBeLessThan(0.25)
    }
    expect(host.events('state').at(-1)).toMatchObject({ playing: true, scene: 'scene-2', queued: null, performing: true })
  })

  it('tells of the line the piece starts on once more, and once, when it is stopped and started again', async () => {
    const { piece, advance } = openedPiece()
    const { done, host } = stage({ open: async () => playedPiece(piece) })
    await done('open', { file: FILE })
    await done('play')
    for (let pass = 0; pass < 20; pass += 1) advance(0.05)
    await done('stop')
    host.posted.length = 0

    // A second later on the audio clock: the piece starts from its start again.
    await done('play')
    const first = START + 1 + START_LEAD_SEC
    for (let pass = 0; pass < 20; pass += 1) advance(0.05)
    expect(host.events('bar').map((told) => [told.bar, told.pass, told.time])).toEqual([[1, 1, expect.closeTo(first)]])
    expect(host.events('beat').map((told) => [told.bar, told.beat, told.pass, told.time])).toEqual([
      [1, 1, 1, expect.closeTo(first)],
      [1, 2, 1, expect.closeTo(first + 0.5)],
    ])
  })

  it('starts a piece that does not loop from its start again once it has played through', async () => {
    const { piece, advance, engine } = openedPiece({ loop: false })
    const { done, host } = stage({ open: async () => playedPiece(piece) })
    await done('open', { file: FILE })
    await done('play')
    // Sixteen seconds and a little: the piece is through, and stands at its end.
    for (let pass = 0; pass < 33; pass += 1) advance(0.5)
    await settle()
    expect(engine.transport.state).toBe('paused')
    expect(host.events('state').at(-1)).toMatchObject({ playing: false })
    host.posted.length = 0

    expect(await done('play')).toMatchObject({ playing: true })
    advance(START_LEAD_SEC + 0.5)
    expect(engine.transport.state).toBe('playing')
    expect(engine.transport.position().positionSec).toBeCloseTo(0.5)
  })

  it('plays a cue whose sound is loaded, and refuses one whose sound is not', async () => {
    const { piece, advance, engine } = openedPiece()
    const { done, refused, host } = stage({ open: async () => playedPiece(piece) })
    await done('open', { file: FILE })
    await done('play')
    advance(START_LEAD_SEC + 0.3)
    expect(await refused('cue', { cue: 'Bell' })).toMatch(/its sound is not with the piece/)
    expect(host.events('cue')).toEqual([])

    await engine.samples.load('8', new MockAudioBuffer(1, 48_000, 48_000) as unknown as AudioBuffer)
    await done('cue', { cue: 'Bell' })
    // On the next beat, a fifth of a second on.
    const first = START + START_LEAD_SEC
    expect(host.events('cue')).toEqual([
      { id: 'cue-1', name: 'Bell', time: expect.closeTo(first + 0.5), now: expect.closeTo(first + 0.3) },
    ])
  })

  it('stops, takes its volume from the host, and lets go of the audio context when closed', async () => {
    const { piece, log, watching, engine } = openedPiece()
    const { done, bridge } = stage({ open: async () => playedPiece(piece) })
    await done('open', { file: FILE })
    expect(watching.size).toBe(1)
    await done('play')
    expect(await done('stop')).toMatchObject({ playing: false, sound: true })
    expect(engine.transport.state).toBe('stopped')
    await done('volume', { value: 0.5 })
    expect(log.volumes).toEqual([1, 0.5])
    await bridge.dispose()
    expect(log.closed).toBe(1)
    expect(watching.size).toBe(0)
  })
})
