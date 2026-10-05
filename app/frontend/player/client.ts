// The set player's client: the few lines a game or a site needs to play a
// piece made in Ambient Town. It puts the player's page in a frame, hands it
// a piece, and gives the host page verbs for it (go to a scene, turn a dial,
// play a cue) and the beat to listen to.
//
//   const player = await openPlayer({ src: 'https://…/player.html', piece: 'town.ambient' })
//   button.onclick = () => player.play()          // sound starts on a press
//   player.go('Dusk')                             // on the next bar, morphing in
//   player.dial('energy', 0.3)
//   player.cue('Bell')
//   player.on('bar', ({ bar }) => …)
//
// It is built as one file with nothing to install (`npm run player:client`),
// and knows nothing of the app: only the protocol (`protocol.ts`).

import {
  PLAYER_VERSION,
  readAnswer,
  readEvent,
  request,
  type PlayerCallName,
  type PlayerCalls,
  type PlayerEventName,
  type PlayerEvents,
  type PlayerLine,
  type PlayerState,
} from './protocol'

export type { PlayerEvents, PlayerLine, PlayerState } from './protocol'

export interface OpenPlayerOptions {
  /** The player's page: `player.html` of an Ambient Town build. */
  src: string
  /**
   * Where the frame goes. In an element it fills it and shows the piece's
   * field, playing. Left out, the frame is in the page and not seen.
   */
  into?: HTMLElement | null
  /** A piece to open once the player is up: the bytes of a `.ambient` file, or where the host page can fetch one. */
  piece?: PlayerPiece
  /** How long to wait for the player's page before giving up, in milliseconds; `Infinity` to wait without end. */
  timeoutMs?: number
}

export type PlayerPiece = ArrayBuffer | Blob | string

export interface PlayerMove {
  /** The line it waits for; the piece's own unless given. */
  on?: PlayerLine
}

export interface Player {
  /** The frame the player runs in. */
  readonly frame: HTMLIFrameElement
  /** Where the player stood when it last said; null until it has. */
  readonly state: PlayerState | null
  open(piece: PlayerPiece): Promise<PlayerState>
  /** Starts the piece. Call it from a press: a browser lets sound start only then. */
  play(scene?: string): Promise<PlayerState>
  stop(): Promise<PlayerState>
  go(scene: string, options?: PlayerMove & { over?: number }): Promise<PlayerState>
  dial(dial: string, value: number, options?: { seconds?: number }): Promise<PlayerState>
  cue(cue: string, options?: PlayerMove): Promise<PlayerState>
  sound(sound: string, isIn: boolean, options?: PlayerMove): Promise<PlayerState>
  follow(on: boolean): Promise<PlayerState>
  reset(seconds?: number): Promise<PlayerState>
  volume(value: number): Promise<PlayerState>
  refresh(): Promise<PlayerState>
  /** Hears an event until the function it returns is called. */
  on<Name extends PlayerEventName>(event: Name, listener: (data: PlayerEvents[Name]) => void): () => void
  /** Stops the piece and takes the frame away. */
  close(): void
}

export const DEFAULT_PLAYER_TIMEOUT_MS = 20_000
/** The longest a browser's timer counts, in milliseconds. One set for longer, or for a time without end, fires at once. */
const LONGEST_TIMER_MS = 2 ** 31 - 1

const HIDDEN_FRAME =
  'position:fixed;inset-inline-start:0;inset-block-end:0;inline-size:1px;block-size:1px;border:0;opacity:0;pointer-events:none'
const SHOWN_FRAME = 'display:block;inline-size:100%;block-size:100%;border:0'

/** Puts the player in the page and answers once it listens (and has opened `piece`, when one is given). */
export function openPlayer(options: OpenPlayerOptions): Promise<Player> {
  const { into = null, piece, timeoutMs = DEFAULT_PLAYER_TIMEOUT_MS } = options
  const doc = into?.ownerDocument ?? document
  const view = doc.defaultView ?? window
  const src = new URL(options.src, doc.baseURI)
  const frame = doc.createElement('iframe')
  frame.title = 'Ambient Town player'
  // Sound in a frame from another site needs the host's leave to play.
  frame.allow = 'autoplay'
  frame.style.cssText = into ? SHOWN_FRAME : HIDDEN_FRAME
  if (!into) frame.setAttribute('aria-hidden', 'true')

  let state: PlayerState | null = null
  let closed = false
  let nextId = 1
  const waiting = new Map<number, { resolve: (state: PlayerState) => void; reject: (error: Error) => void }>()
  const listeners = new Map<PlayerEventName, Set<(data: never) => void>>()

  function emit<Name extends PlayerEventName>(event: Name, data: PlayerEvents[Name]) {
    for (const listener of listeners.get(event) ?? []) (listener as (data: PlayerEvents[Name]) => void)(data)
  }

  function call<Name extends PlayerCallName>(name: Name, args: PlayerCalls[Name]): Promise<PlayerState> {
    if (closed) return Promise.reject(new Error('The player is closed.'))
    const target = frame.contentWindow
    if (!target) return Promise.reject(new Error('The player has no page yet.'))
    const id = nextId
    nextId += 1
    return new Promise((resolve, reject) => {
      waiting.set(id, { resolve, reject })
      target.postMessage(request(id, name, args), src.origin === 'null' ? '*' : src.origin)
    })
  }

  async function bytesOf(given: PlayerPiece): Promise<ArrayBuffer> {
    if (typeof given !== 'string') return given instanceof ArrayBuffer ? given : given.arrayBuffer()
    // Fetched here, by the host page, which may read its own files; the player's page might not.
    const response = await view.fetch(new URL(given, doc.baseURI))
    if (!response.ok) throw new Error(`The piece at ${given} could not be fetched (${response.status}).`)
    return response.arrayBuffer()
  }

  // A piece's bytes are read before it can be sent. The player does its calls in the order they reach it, so
  // what is asked while a piece is still being read is sent after that piece: a `play` asked for right after
  // an `open` starts the piece that was opened, not the one before it.
  let reading: Promise<void> | null = null

  /** Sends a call at once, or after the pieces asked for before it that are still being read. */
  function ask<Name extends PlayerCallName>(name: Name, args: PlayerCalls[Name]): Promise<PlayerState> {
    return reading ? reading.then(() => call(name, args)) : call(name, args)
  }

  function open(given: PlayerPiece): Promise<PlayerState> {
    const before = reading
    const bytes = bytesOf(given)
    return new Promise((resolve, reject) => {
      const read = (async () => {
        const file = await bytes.catch((failure: unknown) => {
          reject(failure instanceof Error ? failure : new Error(String(failure)))
          return null
        })
        await before
        if (file) resolve(call('open', { file }))
      })()
      reading = read
      void read.then(() => {
        if (reading === read) reading = null
      })
    })
  }

  const player: Player = {
    frame,
    get state() {
      return state
    },
    open,
    play: (scene) => ask('play', scene === undefined ? {} : { scene }),
    stop: () => ask('stop', {}),
    go: (scene, moves = {}) => ask('go', { scene, ...moves }),
    dial: (dial, value, moves = {}) => ask('dial', { dial, value, ...moves }),
    cue: (cue, moves = {}) => ask('cue', { cue, ...moves }),
    sound: (sound, isIn, moves = {}) => ask('sound', { sound, in: isIn, ...moves }),
    follow: (on) => ask('follow', { on }),
    reset: (seconds) => ask('reset', seconds === undefined ? {} : { seconds }),
    volume: (value) => ask('volume', { value }),
    refresh: () => ask('state', {}),
    on(event, listener) {
      const set = listeners.get(event) ?? new Set()
      listeners.set(event, set)
      set.add(listener as (data: never) => void)
      return () => void set.delete(listener as (data: never) => void)
    },
    close() {
      if (closed) return
      closed = true
      view.removeEventListener('message', hear)
      frame.remove()
      for (const { reject } of waiting.values()) reject(new Error('The player was closed.'))
      waiting.clear()
      listeners.clear()
    },
  }

  let up: (() => void) | null = null

  function hear(message: MessageEvent) {
    // Only the frame this player made speaks for it, and only while the player's own page is in it.
    if (message.source !== frame.contentWindow) return
    if (src.origin !== 'null' && message.origin !== src.origin) return
    const reply = readAnswer(message.data)
    if (reply) {
      const asked = waiting.get(reply.id)
      if (!asked) return
      waiting.delete(reply.id)
      if (reply.ok) {
        state = reply.result
        asked.resolve(reply.result)
      } else {
        asked.reject(new Error(reply.error))
      }
      return
    }
    const told = readEvent(message.data)
    if (!told) return
    if (told.event === 'state') state = told.data as PlayerState
    if (told.event === 'ready') {
      if (up) up()
      else {
        // The player's page was loaded again: what was asked of the one before will never be answered.
        state = null
        for (const { reject } of waiting.values()) reject(new Error('The player was loaded again. Open the piece again.'))
        waiting.clear()
      }
    }
    emit(told.event, told.data)
  }

  return new Promise<Player>((resolve, reject) => {
    // A wait no timer can count is a wait without end: none is set for it, where the browser's would end it at once.
    const giveUp =
      timeoutMs > LONGEST_TIMER_MS
        ? null
        : view.setTimeout(() => {
            player.close()
            reject(new Error(`The player at ${src.href} did not answer within ${Math.round(timeoutMs / 1000)} seconds.`))
          }, timeoutMs)
    up = () => {
      up = null
      if (giveUp !== null) view.clearTimeout(giveUp)
      if (piece === undefined) {
        resolve(player)
        return
      }
      player.open(piece).then(
        () => resolve(player),
        (error: unknown) => {
          player.close()
          reject(error instanceof Error ? error : new Error(String(error)))
        },
      )
    }
    view.addEventListener('message', hear)
    frame.src = src.href
    ;(into ?? doc.body).append(frame)
  })
}

/** The protocol this client speaks. A player of another version still answers what it knows. */
export const PLAYER_CLIENT_VERSION = PLAYER_VERSION
