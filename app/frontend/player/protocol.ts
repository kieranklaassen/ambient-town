// The set player's protocol: what a page that holds the player in a frame (a
// game, a site, an installation) says to it and hears from it, as plain
// objects over `postMessage`.
//
// Three kinds of message, each tagged so anything else on the channel is
// left alone:
//
//   a call     { ambientTownPlayer: 1, id, call, args }     host page → player
//   an answer  { ambientTownPlayer: 1, id, ok, result | error }   player → host page
//   an event   { ambientTownPlayer: 1, event, data }        player → host page
//
// Scenes, dials, cues and sounds are named by their name or their id; a name
// is matched without regard to case. Times in events are seconds on the
// player's audio clock, with `now` beside them so a host can place them on
// its own: an event is sent a little before what it tells of is heard, and
// `time - now` is how long until it is.
//
// No React, no engine: the client (`client.ts`), which runs in the host
// page, and the bridge (`bridge.ts`), which runs in the player, both read
// this.

/** The tag every message carries, with the protocol's version as its value. */
export const PLAYER_TAG = 'ambientTownPlayer'
export const PLAYER_VERSION = 1

/** The line a move waits for: at once, the next beat, the next bar, or the next bar that many bars on. */
export type PlayerLine = 'now' | 'beat' | 'bar' | number

/** What can be asked of the player, with what each call takes. */
export interface PlayerCalls {
  /**
   * Opens a piece: the bytes of a `.ambient` file, or where to fetch one. The
   * piece that was open is closed first, so a file that cannot be opened
   * leaves none open.
   */
  open: { file?: ArrayBuffer; url?: string }
  /**
   * Starts the piece from its start, in `scene` when one is named. A browser
   * lets sound start only after a press. While the piece already plays nothing
   * starts again: a scene that is named is cut to at once.
   */
  play: { scene?: string }
  stop: Record<string, never>
  /** Goes to a scene on the next line, morphing over `over` bars. Both are the piece's own unless given. */
  go: { scene: string; on?: PlayerLine; over?: number }
  /** Turns a dial to `value` (0 to 1) over `seconds`. */
  dial: { dial: string; value: number; seconds?: number }
  /** Plays a cue once, on the next beat unless told. */
  cue: { cue: string; on?: PlayerLine }
  /** Brings a sound in or takes it out on the next line. */
  sound: { sound: string; in: boolean; on?: PlayerLine }
  /** Lets scenes hand over by their own rules, or holds each until told. */
  follow: { on: boolean }
  /** The piece as composed: every sound in, every dial at rest, no scene in play. */
  reset: { seconds?: number }
  /** How loud the player is in the host's mix, 0 to 1. Nothing of the piece changes. */
  volume: { value: number }
  /** Where the player stands. */
  state: Record<string, never>
}

export type PlayerCallName = keyof PlayerCalls

export const PLAYER_CALLS: readonly PlayerCallName[] = [
  'open',
  'play',
  'stop',
  'go',
  'dial',
  'cue',
  'sound',
  'follow',
  'reset',
  'volume',
  'state',
]

export interface PlayerNamed {
  id: string
  name: string
}

/** Where the player stands. Every call answers with it, and a `state` event carries it when it changes. */
export interface PlayerState {
  /** A piece is open. */
  open: boolean
  /** The piece's name; null with none open. */
  name: string | null
  /** The sound is on: a press has been given, and the engine runs. */
  sound: boolean
  playing: boolean
  bpm: number
  scenes: PlayerNamed[]
  cues: PlayerNamed[]
  dials: (PlayerNamed & { value: number; rest: number })[]
  sounds: (PlayerNamed & { in: boolean })[]
  /** The id of the scene the music is in; null for none. */
  scene: string | null
  /** The id of the scene that waits for its line. */
  queued: string | null
  following: boolean
  /** Something is not as composed. */
  performing: boolean
  volume: number
  /** The sounds of the piece that have no audio here, each with why. The rest plays without them. */
  silent: { name: string; why: string }[]
}

/** What the player tells its host without being asked. */
export interface PlayerEvents {
  /** The player's page is up and listens. */
  ready: { version: number }
  state: PlayerState
  /** The music came into a scene (`id` null: back to as composed). */
  scene: { id: string | null; name: string | null; time: number; now: number }
  /**
   * A scene waits for its line (`id` null: nothing waits any more). `beats` is
   * how many whole beats until it lands, null while the piece is not playing;
   * the `scene` event that follows says when to the sample.
   */
  queue: { id: string | null; name: string | null; beats: number | null; now: number }
  cue: { id: string; name: string; time: number; now: number }
  /** A bar begins: `bar` counts from 1 within the piece's loop, `pass` from 1 the times the loop has come round. */
  bar: { bar: number; pass: number; time: number; now: number }
  /** A beat begins: `beat` counts from 1 within its bar. */
  beat: { bar: number; beat: number; pass: number; time: number; now: number }
}

export type PlayerEventName = keyof PlayerEvents

export const PLAYER_EVENTS: readonly PlayerEventName[] = ['ready', 'state', 'scene', 'queue', 'cue', 'bar', 'beat']

export interface PlayerRequest<Name extends PlayerCallName = PlayerCallName> {
  [PLAYER_TAG]: number
  id: number
  call: Name
  args: PlayerCalls[Name]
}

export type PlayerAnswer =
  | { [PLAYER_TAG]: number; id: number; ok: true; result: PlayerState }
  | { [PLAYER_TAG]: number; id: number; ok: false; error: string }

export interface PlayerEventMessage<Name extends PlayerEventName = PlayerEventName> {
  [PLAYER_TAG]: number
  event: Name
  data: PlayerEvents[Name]
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

function tagged(value: unknown): value is Record<string, unknown> {
  return isRecord(value) && typeof value[PLAYER_TAG] === 'number'
}

/** A call as the player reads it off the channel; null for anything that is not one. */
export function readRequest(value: unknown): PlayerRequest | null {
  if (!tagged(value)) return null
  const { id, call, args } = value
  if (typeof id !== 'number' || !Number.isFinite(id)) return null
  if (typeof call !== 'string' || !(PLAYER_CALLS as readonly string[]).includes(call)) return null
  if (args !== undefined && !isRecord(args)) return null
  return { [PLAYER_TAG]: value[PLAYER_TAG] as number, id, call: call as PlayerCallName, args: (args ?? {}) as never }
}

/** A call by a name this build does not know, so the player can refuse it; null for anything else. */
export function readStranger(value: unknown): { id: number; call: string } | null {
  if (!tagged(value) || readRequest(value)) return null
  const { id, call } = value
  if (typeof id !== 'number' || !Number.isFinite(id) || typeof call !== 'string') return null
  return { id, call }
}

/** An answer as the client reads it off the channel; null for anything that is not one. */
export function readAnswer(value: unknown): PlayerAnswer | null {
  if (!tagged(value)) return null
  const { id, ok } = value
  if (typeof id !== 'number' || !Number.isFinite(id) || typeof ok !== 'boolean') return null
  const tag = value[PLAYER_TAG] as number
  if (ok) return isRecord(value.result) ? { [PLAYER_TAG]: tag, id, ok, result: value.result as unknown as PlayerState } : null
  return { [PLAYER_TAG]: tag, id, ok, error: typeof value.error === 'string' ? value.error : 'The player gave no reason.' }
}

/** An event as the client reads it off the channel; null for anything that is not one. */
export function readEvent(value: unknown): PlayerEventMessage | null {
  if (!tagged(value)) return null
  const { event, data } = value
  if (typeof event !== 'string' || !(PLAYER_EVENTS as readonly string[]).includes(event)) return null
  if (!isRecord(data)) return null
  return { [PLAYER_TAG]: value[PLAYER_TAG] as number, event: event as PlayerEventName, data: data as never }
}

export function request<Name extends PlayerCallName>(id: number, call: Name, args: PlayerCalls[Name]): PlayerRequest<Name> {
  return { [PLAYER_TAG]: PLAYER_VERSION, id, call, args }
}

export function answer(id: number, result: PlayerState): PlayerAnswer {
  return { [PLAYER_TAG]: PLAYER_VERSION, id, ok: true, result }
}

export function refusal(id: number, error: string): PlayerAnswer {
  return { [PLAYER_TAG]: PLAYER_VERSION, id, ok: false, error }
}

export function eventMessage<Name extends PlayerEventName>(event: Name, data: PlayerEvents[Name]): PlayerEventMessage<Name> {
  return { [PLAYER_TAG]: PLAYER_VERSION, event, data }
}

/** The one of `items` a host means by `key`: its id, or its name without regard to case. Null for none. */
export function named<Item extends PlayerNamed>(items: readonly Item[], key: string): Item | null {
  const wanted = key.trim()
  const lower = wanted.toLowerCase()
  return (
    items.find((item) => item.id === wanted) ??
    items.find((item) => item.name === wanted) ??
    items.find((item) => item.name.toLowerCase() === lower) ??
    null
  )
}

/** A line as the host said it, or undefined for one it left to the piece. Throws on anything else. */
export function readLine(value: unknown): PlayerLine | undefined {
  if (value === undefined || value === null) return undefined
  if (value === 'now' || value === 'beat' || value === 'bar') return value
  if (typeof value === 'number' && Number.isInteger(value) && value >= 1 && value <= 64) return value
  throw new Error('"on" is "now", "beat", "bar" or a whole number of bars from 1 to 64.')
}
