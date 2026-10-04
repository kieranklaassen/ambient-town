// The player's side of the protocol (`protocol.ts`): it hears what the page
// that holds the player asks, does it to the piece that is open, and tells
// that page where the music stands and when its bars, beats, scenes and cues
// fall.
//
// It knows the piece only as far as `PlayedPiece` says, so it is the same
// whether a real engine plays (`piece.ts`) or a test stands in for one.
//
// Calls are done one after another, in the order they came: a `play` sent
// while a piece is still opening waits for it.

import type { LaunchQuantize, PerformEvent, TransportState } from '@kieranklaassen/live-mix'

import { isIn, type PerformRig } from '@/pages/live/perform'

import {
  PLAYER_CALLS,
  PLAYER_VERSION,
  answer,
  eventMessage,
  named,
  readLine,
  readRequest,
  readStranger,
  refusal,
  type PlayerCallName,
  type PlayerCalls,
  type PlayerEventName,
  type PlayerEvents,
  type PlayerLine,
  type PlayerNamed,
  type PlayerState,
} from './protocol'

/** A sound of the piece as a host names it: the track a scene rides, and what the sound is called. */
export interface PlayedSound {
  track: string
  name: string
}

/** What the bridge needs of an open piece. */
export interface PlayedPiece {
  readonly name: string
  readonly rig: PerformRig
  readonly silent: readonly { name: string; why: string }[]
  bpm(): number
  /** The sounds that are painted on the piece, in the order they were first used. */
  sounds(): readonly PlayedSound[]
  /** The audio clock, in seconds. */
  now(): number
  /** The sound is on: the browser lets the audio run. */
  soundOn(): boolean
  /** Asks the browser to let the sound run. It answers only after a press somewhere it accepts. */
  resume(): Promise<void>
  /** Told when the sound goes on or off. */
  onSound(listener: () => void): () => void
  readonly transport: {
    readonly state: TransportState
    /** Starts from the piece's start, at `at` on the audio clock. */
    start(at: number): void
    stop(): void
    onChange(listener: () => void): () => void
  }
  setVolume(value: number): void
  close(): Promise<void>
}

/** A message as it arrives: what was sent, from which page, by which window. */
export interface HeardMessage {
  data: unknown
  origin: string
  source: unknown
}

export interface BridgeOptions {
  /** The window calls arrive on: the player's own. */
  self: {
    addEventListener(type: 'message', listener: (message: HeardMessage) => void): void
    removeEventListener(type: 'message', listener: (message: HeardMessage) => void): void
  }
  /** The window that holds the player; null when the player's page was opened by itself. */
  host: { postMessage(message: unknown, targetOrigin: string): void } | null
  /** Opens the bytes of a `.ambient` file. */
  open: (bytes: Uint8Array) => Promise<PlayedPiece>
  /** Fetches a piece the host named by where it is. */
  fetch?: (url: string) => Promise<ArrayBuffer>
  /** How long the browser is given to let the sound start before `play` is refused, in milliseconds. */
  resumeMs?: number
}

export interface Bridge {
  /** Where the player stands. The same object until something in it changes. */
  readonly state: PlayerState
  readonly piece: PlayedPiece | null
  /** What a host would ask, asked by the player's own page: its Play button, a piece named in its address. */
  call<Name extends PlayerCallName>(name: Name, args: PlayerCalls[Name]): Promise<PlayerState>
  /** Told after every change of `state`. */
  subscribe(listener: () => void): () => void
  dispose(): Promise<void>
}

export const DEFAULT_RESUME_MS = 1500

/**
 * How far ahead of the clock the piece is started, in seconds: time for its
 * first sounds to be made ready, and for the host to hear of the first bar
 * line before it falls.
 */
export const START_LEAD_SEC = 0.2

const NO_PRESS =
  'The browser has not let the sound start. Call play from a press on the page: a click, a key or a touch. ' +
  'A browser that still refuses wants the press inside the player: show its frame and let its Play be pressed.'
const NO_PIECE = 'No piece is open. Call open first.'

async function fetchPiece(url: string): Promise<ArrayBuffer> {
  // Nothing of the person's sign-in goes with it: the player plays for whichever page holds it.
  const response = await fetch(url, { credentials: 'omit' })
  if (!response.ok) throw new Error(`The piece at ${url} could not be fetched (${response.status}).`)
  return response.arrayBuffer()
}

function gridOf(line: PlayerLine): LaunchQuantize {
  return line === 'now' ? 'none' : line
}

function finite(value: unknown, what: string): number {
  if (typeof value !== 'number' || !Number.isFinite(value)) throw new Error(`${what} is a number.`)
  return value
}

function listed(items: readonly PlayerNamed[]): string {
  return items.length === 0 ? 'none' : items.map((item) => item.name).join(', ')
}

const CLOSED: Omit<PlayerState, 'volume'> = {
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
  silent: [],
}

/** Starts listening on `self` and tells `host` the player is up. */
export function startBridge(options: BridgeOptions): Bridge {
  const { self, host, resumeMs = DEFAULT_RESUME_MS } = options
  let piece: PlayedPiece | null = null
  let leave: (() => void)[] = []
  let volume = 1
  let disposed = false
  // Where events go: the page that last asked something. Until one has, anyone holding the frame may hear `ready`.
  let hostOrigin = '*'
  let stateValue: PlayerState | null = null
  // Something stirred since the state was read: it is read again when next asked for.
  let stale = false
  // What the host was last told. It knows a player starts with nothing open: that is not news.
  let told = JSON.stringify({ ...CLOSED, volume })
  let telling = false
  let queue: Promise<unknown> = Promise.resolve()
  const listeners = new Set<() => void>()

  function tell<Name extends PlayerEventName>(event: Name, data: PlayerEvents[Name]) {
    host?.postMessage(eventMessage(event, data), hostOrigin)
  }

  function read(): PlayerState {
    if (!piece) return { ...CLOSED, volume }
    const { rig } = piece
    const snapshot = rig.snapshot
    return {
      open: true,
      name: piece.name,
      sound: piece.soundOn(),
      playing: piece.transport.state === 'playing',
      bpm: piece.bpm(),
      scenes: snapshot.set.scenes.map(({ id, name }) => ({ id, name })),
      cues: snapshot.set.cues.map(({ id, name }) => ({ id, name })),
      dials: snapshot.set.dials.map((dial) => ({
        id: dial.id,
        name: dial.name,
        value: snapshot.dials[dial.id] ?? dial.value,
        rest: dial.value,
      })),
      sounds: piece.sounds().map((sound) => ({ id: sound.track, name: sound.name, in: isIn(rig.headingOf(sound.track)) })),
      scene: snapshot.scene,
      queued: snapshot.queued,
      following: snapshot.following,
      performing: snapshot.performing,
      volume,
      silent: piece.silent.map(({ name, why }) => ({ name, why })),
    }
  }

  function state(): PlayerState {
    return stateValue === null || stale ? reread() : stateValue
  }

  /** The state read again, and the same object when it reads the same. */
  function reread(): PlayerState {
    stale = false
    const next = read()
    if (stateValue === null || JSON.stringify(next) !== JSON.stringify(stateValue)) stateValue = next
    return stateValue
  }

  // Many things change at once (a scene moves every sound): the host hears of them once, and only of a change.
  function changed() {
    stale = true
    if (telling) return
    telling = true
    queueMicrotask(() => {
      telling = false
      if (disposed) return
      const next = state()
      const said = JSON.stringify(next)
      if (said === told) return
      told = said
      tell('state', next)
      for (const listener of [...listeners]) listener()
    })
  }

  function nameOf(items: readonly PlayerNamed[], id: string | null): string | null {
    return id === null ? null : (items.find((item) => item.id === id)?.name ?? null)
  }

  // The line the piece starts on is told by `play` itself, ahead of time. The engine tells of it only when
  // it happens to look in time (it does not on a first start, busy making the sounds ready): never twice.
  function opening(event: Extract<PerformEvent, { type: 'bar' | 'beat' }>): boolean {
    return event.pass === 0 && event.bar === 0 && (event.type === 'bar' || event.beat === 0)
  }

  function relay(played: PlayedPiece, event: PerformEvent) {
    const now = played.now()
    const { set } = played.rig.snapshot
    switch (event.type) {
      case 'scene':
        tell('scene', { id: event.scene, name: nameOf(set.scenes, event.scene), time: event.at, now })
        break
      case 'queue':
        tell('queue', {
          id: event.scene,
          name: nameOf(set.scenes, event.scene),
          beats: event.scene === null ? null : played.rig.clock.get().queuedInBeats,
          now,
        })
        break
      case 'cue':
        tell('cue', { id: event.cue, name: nameOf(set.cues, event.cue) ?? event.cue, time: event.at, now })
        break
      case 'bar':
        if (opening(event)) break
        tell('bar', { bar: event.bar + 1, pass: event.pass + 1, time: event.at, now })
        break
      case 'beat':
        if (opening(event)) break
        tell('beat', { bar: event.bar + 1, beat: event.beat + 1, pass: event.pass + 1, time: event.at, now })
        break
      default:
        // Rides, dials and the set are in the state.
        break
    }
  }

  async function shut() {
    const was = piece
    for (const stop of leave.splice(0)) stop()
    piece = null
    changed()
    if (was) await was.close()
  }

  function need(): PlayedPiece {
    if (!piece) throw new Error(NO_PIECE)
    return piece
  }

  function found<Item extends PlayerNamed>(items: readonly Item[], key: unknown, kind: string): Item {
    if (typeof key !== 'string' || key.trim() === '') throw new Error(`Name the ${kind}: its name or its id.`)
    const item = named(items, key)
    if (!item) throw new Error(`The piece has no ${kind} called "${key}". It has: ${listed(items)}.`)
    return item
  }

  async function sound(played: PlayedPiece) {
    if (played.soundOn()) return
    let timer: ReturnType<typeof setTimeout> | undefined
    const late = new Promise<void>((resolve) => {
      timer = setTimeout(resolve, resumeMs)
    })
    // A browser that wants a press first never answers: the wait is what ends.
    await Promise.race([played.resume().catch(() => {}), late])
    clearTimeout(timer)
    if (!played.soundOn()) throw new Error(NO_PRESS)
  }

  const calls: { [Name in PlayerCallName]: (args: PlayerCalls[Name]) => Promise<void> | void } = {
    async open(args) {
      let bytes: ArrayBuffer
      if (args.file instanceof ArrayBuffer) bytes = args.file
      else if (typeof args.url === 'string' && args.url !== '') bytes = await (options.fetch ?? fetchPiece)(args.url)
      else throw new Error('Give the piece: "file", the bytes of a .ambient file, or "url", where to fetch one.')
      await shut()
      const opened = await options.open(new Uint8Array(bytes))
      if (disposed) {
        await opened.close()
        return
      }
      opened.setVolume(volume)
      piece = opened
      leave = [
        opened.rig.subscribe(changed),
        opened.rig.onEvent((event) => relay(opened, event)),
        opened.transport.onChange(changed),
        opened.onSound(changed),
      ]
      changed()
    },
    async play(args) {
      const played = need()
      const scene = args.scene === undefined ? null : found(state().scenes, args.scene, 'scene')
      await sound(played)
      // The piece opens in the scene: nothing of the one before is heard.
      if (scene) played.rig.go(scene.id, { quantize: 'none', morphBars: 0 })
      if (played.transport.state === 'playing') return
      const now = played.now()
      const time = now + START_LEAD_SEC
      tell('beat', { bar: 1, beat: 1, pass: 1, time, now })
      tell('bar', { bar: 1, pass: 1, time, now })
      played.transport.start(time)
    },
    stop() {
      need().transport.stop()
    },
    go(args) {
      const played = need()
      const scene = found(state().scenes, args.scene, 'scene')
      const on = readLine(args.on)
      const over = args.over === undefined ? undefined : finite(args.over, '"over"')
      if (over !== undefined && (over < 0 || over > 64)) throw new Error('"over" is a number of bars from 0 to 64.')
      played.rig.go(scene.id, {
        ...(on === undefined ? {} : { quantize: gridOf(on) }),
        ...(over === undefined ? {} : { morphBars: over }),
      })
    },
    dial(args) {
      const played = need()
      const dial = found(state().dials, args.dial, 'dial')
      const value = finite(args.value, '"value"')
      const seconds = args.seconds === undefined ? undefined : Math.max(0, finite(args.seconds, '"seconds"'))
      played.rig.dial(dial.id, value, seconds === undefined ? {} : { seconds })
    },
    cue(args) {
      const played = need()
      const cue = found(state().cues, args.cue, 'cue')
      const on = readLine(args.on)
      const time = played.rig.cue(cue.id, on === undefined ? {} : { quantize: gridOf(on) })
      if (time !== null) return
      throw new Error(
        played.soundOn()
          ? `"${cue.name}" could not be played: its sound is not with the piece.`
          : `"${cue.name}" could not be played: the sound is not on yet. Call play first.`,
      )
    },
    sound(args) {
      const played = need()
      const item = found(state().sounds, args.sound, 'sound')
      if (typeof args.in !== 'boolean') throw new Error('"in" is true to bring the sound in, false to take it out.')
      const on = readLine(args.on)
      played.rig.ride(item.id, args.in ? 1 : 0, on === undefined ? {} : { quantize: gridOf(on) })
    },
    follow(args) {
      if (typeof args.on !== 'boolean') throw new Error('"on" is true or false.')
      need().rig.follow(args.on)
    },
    reset(args) {
      const seconds = args.seconds === undefined ? undefined : Math.max(0, finite(args.seconds, '"seconds"'))
      need().rig.reset(seconds)
    },
    volume(args) {
      volume = Math.min(1, Math.max(0, finite(args.value, '"value"')))
      piece?.setVolume(volume)
      changed()
    },
    state() {},
  }

  function call<Name extends PlayerCallName>(name: Name, args: PlayerCalls[Name]): Promise<PlayerState> {
    const done = queue.then(async () => {
      if (disposed) throw new Error('The player is closed.')
      await calls[name](args)
      return reread()
    })
    queue = done.catch(() => {})
    return done
  }

  function hear(message: HeardMessage) {
    // Only the page that holds the player speaks to it.
    if (host === null || message.source !== host) return
    const origin = message.origin === '' || message.origin === 'null' ? '*' : message.origin
    const asked = readRequest(message.data)
    if (!asked) {
      // A call this player does not know (a newer client's) is refused, so nobody waits on it for ever. So is
      // one it knows that came with arguments it cannot read, and it is told which of the two it was.
      const stranger = readStranger(message.data)
      if (!stranger) return
      const known = (PLAYER_CALLS as readonly string[]).includes(stranger.call)
      const why = known
        ? `"${stranger.call}" takes its arguments as an object, like { }.`
        : `This player does not know "${stranger.call}".`
      host.postMessage(refusal(stranger.id, why), origin)
      return
    }
    hostOrigin = origin
    call(asked.call, asked.args).then(
      (result) => host.postMessage(answer(asked.id, result), origin),
      (failure: unknown) =>
        host.postMessage(refusal(asked.id, failure instanceof Error ? failure.message : String(failure)), origin),
    )
  }

  self.addEventListener('message', hear)
  tell('ready', { version: PLAYER_VERSION })

  return {
    get state() {
      return state()
    },
    get piece() {
      return piece
    },
    call,
    subscribe(listener) {
      listeners.add(listener)
      return () => void listeners.delete(listener)
    },
    async dispose() {
      if (disposed) return
      self.removeEventListener('message', hear)
      await queue
      await shut()
      disposed = true
      listeners.clear()
    },
  }
}
