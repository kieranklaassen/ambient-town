// Performing a piece: scenes, the sounds that are in, three dials and cues,
// played on top of what was composed (the library's `Performer`). The piece
// keeps the set (`meta.perform`): the scenes, the cues and how they are
// played. What is being performed right now (the scene in play, a dial where
// a hand left it) belongs to this visit, as the playhead does: it is not
// saved and it is no undo step.
//
// Nothing a performance does writes to the arrangement. A sound that is out
// is ridden down after its fader, so the mix view still shows the mix that
// was composed, and Reset gives the piece back exactly as it is written.
//
// The rig is the page's handle on all of it, and an agent's (`AgentHost`).
// Until the sound is on there is no engine to play on: the rig then keeps
// what was asked for and hands it to the engine when one comes.
//
// No React, no engine of the app's own: `perform-engine.ts` is what ties it
// to the `LiveEngine`.

import {
  MAX_RIDE,
  Macro,
  Performer,
  TempoMap,
  ladderTargets,
  shapeDial,
  type ChannelStrip,
  type Engine,
  type LaunchQuantize,
  type PerformDial,
  type PerformEvent,
  type PerformGlide,
  type PerformScene,
  type PerformSet,
  type StripDestination,
} from '@kieranklaassen/live-mix'

import type { RoutedTool } from '@/agent/station-routes'
import { SYNTH_TRACK, brushSampleId, brushTrackName } from '@/audio/arrangement-score'
import { BEATS_PER_BAR } from '@/audio/tempo'

import { createValueStore, type ReadableValue } from './value-store'

// The three dials every piece has ------------------------------------------------

/** Brings the painted sounds in one after another, the first never leaving. At rest (1) all of them are in. */
export const ENERGY_DIAL = 'energy'
/** How much of the master reverb the mix is given. At rest (0.5) it is as composed. */
export const SPACE_DIAL = 'space'
/** A filter over the whole mix: down from the middle it closes, up from it the low end goes. At rest (0.5) it is out of the way. */
export const TONE_DIAL = 'tone'

export const PERFORM_DIALS = [
  { id: ENERGY_DIAL, name: 'Energy', rest: 1 },
  { id: SPACE_DIAL, name: 'Space', rest: 0.5 },
  { id: TONE_DIAL, name: 'Tone', rest: 0.5 },
] as const

export type PerformDialId = (typeof PERFORM_DIALS)[number]['id']

/** The name the keys' channel has among the things a scene brings in and out. */
export const KEYS_TRACK = SYNTH_TRACK

/** How far each sound's stretch of the Energy dial reaches into the next one's. */
export const ENERGY_OVERLAP = 0.5

/** The track a painted sound plays through, as a scene names it. */
export function soundTrack(sampleId: number): string {
  return brushTrackName(sampleId)
}

/** The sample a track of the set is of; null for the keys or anything else. */
export function trackSound(track: string): number | null {
  return brushSampleId(track)
}

/**
 * The three dials as they move this piece: Energy climbs through `tracks` in
 * the order the sounds were first used, the bed first; Space and Tone are the
 * engine's to move (`perform-engine.ts`).
 */
export function standardDials(tracks: readonly string[]): PerformDial[] {
  return [
    {
      id: ENERGY_DIAL,
      name: 'Energy',
      value: 1,
      targets: ladderTargets(tracks, { overlap: ENERGY_OVERLAP, always: 1 }),
    },
    { id: SPACE_DIAL, name: 'Space', value: 0.5, targets: [{ kind: 'host', id: SPACE_DIAL }] },
    { id: TONE_DIAL, name: 'Tone', value: 0.5, targets: [{ kind: 'host', id: TONE_DIAL }] },
  ]
}

const STANDARD = new Set<string>(PERFORM_DIALS.map((dial) => dial.id))

/**
 * The set as it plays: what the piece keeps, with the three dials as they
 * move the sounds the piece has now. A dial of another name that the piece
 * keeps (one a game or an agent gave it) stays as it is.
 */
export function playableSet(stored: PerformSet, tracks: readonly string[]): PerformSet {
  return {
    ...stored,
    dials: [...standardDials(tracks), ...stored.dials.filter((dial) => !STANDARD.has(dial.id))],
  }
}

/**
 * The set as the piece keeps it: without the three dials every piece has,
 * which are worked out from its sounds each time it is played.
 */
export function storableSet(set: PerformSet): PerformSet {
  return { ...set, dials: set.dials.filter((dial) => !STANDARD.has(dial.id)) }
}

/** Whether a ride counts as in: anything a listener would call sounding. */
export function isIn(ride: number): boolean {
  return ride > 0.001
}

/** How far a track is let through by the Energy dial alone: 1 is all the way. */
export function energyOf(set: PerformSet, dials: Readonly<Record<string, number>>, track: string): number {
  const dial = set.dials.find((candidate) => candidate.id === ENERGY_DIAL)
  if (!dial) return 1
  const value = dials[ENERGY_DIAL] ?? dial.value
  let ride = 1
  for (const target of dial.targets) {
    if (target.kind === 'ride' && target.track === track) ride *= shapeDial(target, value)
  }
  return ride
}

/** The tracks the Energy dial climbs through: the painted sounds that have a stroke, first used first. */
export function ladderOf(sounds: readonly { sampleId: number; strokes: number }[]): string[] {
  return sounds.filter((sound) => sound.strokes > 0).map((sound) => soundTrack(sound.sampleId))
}

/** What of an arrangement a rig follows: the set it keeps and the sounds it has. */
export interface PerformedPiece {
  readonly snapshot: { perform: PerformSet; sounds: readonly { sampleId: number; strokes: number }[] }
  onChange(listener: () => void): () => void
}

/**
 * Keeps a rig on the piece an arrangement holds, as the arrangement changes
 * and not a render later: a scene that was just captured can be gone to in
 * the same turn. Returns the way to stop.
 */
export function followPiece(rig: PerformRig, piece: PerformedPiece): () => void {
  const follow = () => {
    const { perform, sounds } = piece.snapshot
    rig.setPiece(perform, ladderOf(sounds))
  }
  follow()
  return piece.onChange(follow)
}

/**
 * Plays something on the rig once its sound has been read: a cue of the set, or a sound of the hand.
 * `read` is the reading and `play` the move. The pad was pressed on the piece that was there
 * (`Arrangement.piece`): when another has taken the field by the time the sound is in, nothing is
 * played, since a cue of the same id there is another cue, and what sounded went with the piece that
 * left. Answers what `play` answers, or null when the sound could not be read or the piece has left.
 */
export async function playOnceRead(
  arrangement: { readonly piece: number },
  read: () => Promise<unknown>,
  play: () => number | null,
): Promise<number | null> {
  const { piece } = arrangement
  try {
    await read()
  } catch {
    // It could not be read: its row in the browser says why.
    return null
  }
  return arrangement.piece === piece ? play() : null
}

// The rig -----------------------------------------------------------------------

/** What the rig plays on once the sound is on. */
export interface RigEngine {
  engine: Engine
  /** The strip a track of the set rides; null while the graph has none for it. */
  strip: (track: string) => ChannelStrip | null
  /** Moves what Space and Tone move. */
  host: (id: string, value: number, glide: PerformGlide) => void
  /** Where cues sound. */
  cueDestination?: StripDestination
}

export interface PerformRigOptions {
  /** The field's tempo, read whenever a line is looked for. */
  bpm: () => number
  /** What follow rules are drawn from: the piece's seed. */
  seed: () => number
}

/** Where a performance stands. The same object until something in it changes. */
export interface PerformSnapshot {
  /** The set as it plays (`playableSet`). */
  set: PerformSet
  /** The scene the music is in, or coming into. */
  scene: string | null
  /** The scene waiting for its line. */
  queued: string | null
  /** Where every ridden track is heading; a track not listed is as composed. */
  rides: Readonly<Record<string, number>>
  /** Tracks waiting for their line, with where they will go. */
  queuedRides: Readonly<Record<string, number>>
  dials: Readonly<Record<string, number>>
  /** Scenes hand over by their rules. */
  following: boolean
  /** Something is not as the piece has it: a sound ridden, a dial off its rest, a scene in play. */
  performing: boolean
  /** The sound is on: moves land on the grid and are heard. */
  live: boolean
}

/** What changes with the beat: whole beats until what waits lands. */
export interface PerformClock {
  queuedInBeats: number | null
  followInBeats: number | null
}

export interface MoveOptions {
  quantize?: LaunchQuantize
  morphBars?: number
}

/** Where the main station's performance stands, as it says it to its remotes (`PerformPart` in `station/status.ts`): the set itself is in the piece. */
export type MainPerformance = Omit<PerformSnapshot, 'set'> & { clock: PerformClock }

/**
 * The main station, to the rig of a station in control mode. A remote makes
 * no sound, so the performance is the one on the main station: the rig shows
 * what that station says of it and sends its moves there, each as the call of
 * its tool (`agent/tools/perform.ts`).
 */
export interface RigMain {
  /** Where the performance stands on the main station; null until it has said. */
  part: ReadableValue<MainPerformance | null>
  /**
   * Sends a move. False when the move is not the main station's to make (the
   * page stops what sounds as another piece takes its field): the rig then
   * makes it on itself. `latest` names a run of calls of which only the last
   * has to arrive: a dial being turned.
   */
  send: (tool: RoutedTool, args: Record<string, unknown>, latest?: string) => boolean
}

const NO_CLOCK: PerformClock = { queuedInBeats: null, followInBeats: null }

function clamp(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, Number.isFinite(value) ? value : min))
}

export function sameRecord(a: Readonly<Record<string, number>>, b: Readonly<Record<string, number>>): boolean {
  const keys = Object.keys(a)
  return keys.length === Object.keys(b).length && keys.every((key) => a[key] === b[key])
}

/** What a move asks of its line and its morph, as the arguments of the tool that makes it on the main station. */
function movedBy(options: MoveOptions): Record<string, unknown> {
  return {
    ...(options.quantize === 'none' ? { now: true } : {}),
    ...(options.morphBars === undefined ? {} : { morphBars: options.morphBars }),
  }
}

export class PerformRig {
  private readonly options: PerformRigOptions
  private stored: PerformSet
  private tracks: readonly string[] = []
  private playable: PerformSet
  private performer: Performer | null = null
  private stopPerformer: (() => void)[] = []
  // What stands while there is no engine, and what the next one is handed.
  private idleScene: string | null = null
  private idleRides: Record<string, number> = {}
  private idleDials: Record<string, number> = {}
  private idleFollowing = false
  private snapshotValue: PerformSnapshot | null = null
  private readonly listeners = new Set<() => void>()
  private readonly eventListeners = new Set<(event: PerformEvent) => void>()
  private readonly clockStore = createValueStore<PerformClock>(NO_CLOCK)
  private tempoCache: { bpm: number; barBeats: number; map: TempoMap } | null = null
  // The main station, while this rig is a remote's.
  private main: RigMain | null = null
  private stopMain: (() => void) | null = null

  constructor(set: PerformSet, options: PerformRigOptions) {
    this.options = options
    this.stored = set
    this.playable = playableSet(set, this.tracks)
    this.idleFollowing = set.follow
    for (const dial of this.playable.dials) this.idleDials[dial.id] = dial.value
  }

  /** Whole beats until the queued scene and the follow rule land; changes once a beat at most. */
  get clock(): ReadableValue<PerformClock> {
    return this.clockStore
  }

  // The piece ---------------------------------------------------------------------

  /**
   * The set the piece keeps and the tracks its sounds play through, in the
   * order the sounds were first used. Called whenever either may have
   * changed; the same again changes nothing.
   */
  setPiece(stored: PerformSet, tracks: readonly string[]): void {
    const sameTracks =
      tracks.length === this.tracks.length && tracks.every((track, index) => track === this.tracks[index])
    if (stored === this.stored && sameTracks) return
    const followWas = this.stored.follow
    this.stored = stored
    if (!sameTracks) this.tracks = [...tracks]
    this.playable = playableSet(stored, this.tracks)
    if (this.performer) {
      // `load` arms the rules again when the scene in play has a new one, and
      // takes the set's switch with it: a hand's choice stands unless the
      // switch itself moved, as it does with no engine.
      const chosen = this.performer.state.following
      this.performer.load(this.playable)
      this.performer.follow(stored.follow === followWas ? chosen : stored.follow)
    } else {
      if (this.idleScene && !this.playable.scenes.some((scene) => scene.id === this.idleScene)) {
        this.idleScene = null
      }
      const dials: Record<string, number> = {}
      for (const dial of this.playable.dials) dials[dial.id] = this.idleDials[dial.id] ?? dial.value
      this.idleDials = dials
      if (stored.follow !== followWas) this.idleFollowing = stored.follow
      this.changed()
    }
  }

  // The engine --------------------------------------------------------------------

  /** The sound is on: what stood until now is played on this engine from here. */
  attach(host: RigEngine): void {
    this.detach()
    const performer = new Performer({
      engine: host.engine,
      set: this.playable,
      tempo: () => this.tempo(),
      seed: () => this.options.seed(),
      strip: host.strip,
      host: host.host,
      ...(host.cueDestination ? { cueDestination: host.cueDestination } : {}),
    })
    performer.follow(this.idleFollowing)
    performer.restore({ scene: this.idleScene, rides: this.idleRides, dials: this.idleDials })
    this.performer = performer
    this.stopPerformer = [
      performer.onChange(() => this.changed()),
      performer.onEvent((event) => {
        if (event.type === 'beat' || event.type === 'scene' || event.type === 'queue') this.tick()
        for (const listener of [...this.eventListeners]) listener(event)
      }),
    ]
    this.changed()
  }

  /** The engine is going: the performance is kept for the next one. */
  detach(): void {
    const performer = this.performer
    if (!performer) return
    const state = performer.state
    this.idleScene = state.scene
    this.idleRides = { ...state.rides }
    this.idleDials = { ...state.dials }
    this.idleFollowing = state.following
    for (const stop of this.stopPerformer.splice(0)) stop()
    performer.dispose()
    this.performer = null
    this.clockStore.set(NO_CLOCK)
    this.changed()
  }

  /** The graph was rendered again: a track that was made anew is ridden as it was. */
  refresh(): void {
    this.performer?.refresh()
  }

  // The main station ----------------------------------------------------------------

  /**
   * The station is a remote of this main station, or with null plays again.
   * While it has one the rig shows that station's performance and sends its
   * moves there; what stood here before stands again after.
   */
  setMain(main: RigMain | null): void {
    if (main === this.main) return
    this.stopMain?.()
    this.main = main
    this.stopMain = main ? main.part.subscribe(() => this.changed()) : null
    this.changed()
  }

  // Reading it --------------------------------------------------------------------

  get snapshot(): PerformSnapshot {
    if (this.snapshotValue) return this.snapshotValue
    const previous = this.lastSnapshot
    // On a remote: what the main station says, and the piece as composed until it has.
    const said = this.main ? (this.main.part.get() ?? this.composed()) : null
    const state = said ?? this.performer?.state
    const rides = state ? state.rides : this.idleRides
    const queuedRides = state ? state.queuedRides : {}
    const dials = state ? state.dials : this.idleDials
    const scene = state ? state.scene : this.idleScene
    const next: PerformSnapshot = {
      set: this.playable,
      scene,
      queued: state?.queued ?? null,
      rides: previous && sameRecord(previous.rides, rides) ? previous.rides : { ...rides },
      queuedRides:
        previous && sameRecord(previous.queuedRides, queuedRides) ? previous.queuedRides : { ...queuedRides },
      dials: previous && sameRecord(previous.dials, dials) ? previous.dials : { ...dials },
      following: state ? state.following : this.idleFollowing,
      performing: said
        ? said.performing
        : scene !== null ||
          Object.values(rides).some((ride) => ride !== 1) ||
          this.playable.dials.some((dial) => (dials[dial.id] ?? dial.value) !== dial.value),
      live: said ? said.live : this.performer !== null,
    }
    this.snapshotValue = next
    this.lastSnapshot = next
    return next
  }

  private lastSnapshot: PerformSnapshot | null = null

  /** Told after every change of `snapshot`. Returns the way to stop listening. */
  subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  /** Bars, beats, scenes and cues as the engine reports them, each with its time on the audio clock. */
  onEvent(listener: (event: PerformEvent) => void): () => void {
    this.eventListeners.add(listener)
    return () => {
      this.eventListeners.delete(listener)
    }
  }

  /** Where one track stands: 1 as composed, 0 out. */
  rideOf(track: string): number {
    return this.snapshot.rides[track] ?? 1
  }

  /** Where one track is going: what waits for its line if anything does, else where it stands. */
  headingOf(track: string): number {
    const { queuedRides, rides } = this.snapshot
    return queuedRides[track] ?? rides[track] ?? 1
  }

  // Moves -------------------------------------------------------------------------

  /** Go to a scene on the next line. False for a scene the set does not have. */
  go(scene: string, options: MoveOptions = {}): boolean {
    if (this.main) {
      if (!this.playable.scenes.some((candidate) => candidate.id === scene)) return false
      if (this.main.send('go_to_scene', { scene, ...movedBy(options) })) return true
    }
    if (this.performer) return this.performer.go(scene, options)
    const found = this.playable.scenes.find((candidate) => candidate.id === scene)
    if (!found) return false
    this.idleScene = found.id
    this.idleRides = { ...this.idleRides, ...found.rides }
    const dials = { ...this.idleDials }
    for (const dial of this.playable.dials) {
      const value = found.dials[dial.id]
      if (value !== undefined) dials[dial.id] = value
    }
    this.idleDials = dials
    this.changed()
    return true
  }

  /** Calls off the scene that waits. */
  cancel(): void {
    if (this.main?.send('go_to_scene', { cancel: true })) return
    this.performer?.cancel()
  }

  /** One track in, out or between, on the next line. */
  ride(track: string, value: number, options: MoveOptions = {}): void {
    if (this.main) {
      const sampleId = trackSound(track)
      // The tool names a painted sound by its id, and the keys' channel by a word of its own.
      const sound = track === KEYS_TRACK ? { keys: true } : sampleId === null ? null : { soundId: sampleId }
      const level = clamp(value, 0, MAX_RIDE) * 100
      if (sound && this.main.send('set_sound_in', { ...sound, level, ...(options.quantize === 'none' ? { now: true } : {}) })) return
    }
    if (this.performer) {
      this.performer.ride(track, value, options)
      return
    }
    this.idleRides = { ...this.idleRides, [track]: clamp(value, 0, MAX_RIDE) }
    this.changed()
  }

  /** A track that is in goes out and one that is out comes in, on the next line. Answers where it is going. */
  toggle(track: string, options: MoveOptions = {}): number {
    const next = isIn(this.headingOf(track)) ? 0 : 1
    this.ride(track, next, options)
    return next
  }

  /** Put a dial somewhere between 0 and 1. False for a dial the set does not have. */
  dial(id: string, value: number, options: { seconds?: number } = {}): boolean {
    if (this.main) {
      if (!this.playable.dials.some((dial) => dial.id === id)) return false
      if (this.main.send('set_dial', { dial: id, value: clamp(value, 0, 1) * 100 }, `dial ${id}`)) return true
    }
    if (this.performer) return this.performer.dial(id, value, options)
    if (!this.playable.dials.some((dial) => dial.id === id)) return false
    const next = clamp(value, 0, 1)
    if (this.idleDials[id] === next) return true
    this.idleDials = { ...this.idleDials, [id]: next }
    this.changed()
    return true
  }

  /**
   * Play a cue once on the next line of its grid. Answers the time on the
   * audio clock it starts, or null when it could not: the sound is off, the
   * set has no such cue, or its sample is not loaded.
   */
  cue(id: string, options: { quantize?: LaunchQuantize } = {}): number | null {
    // On a remote it sounds on the main station, whose clock the time would be on: there is none to answer here.
    if (this.main?.send('play_cue', { cue: id })) return null
    return this.performer?.cue(id, options) ?? null
  }

  /**
   * Play any sample that is loaded once, as a cue of the moment: a sound of
   * the hand in focus mode. It lands on the cue grid as the set's cues do.
   */
  fire(sampleId: number, options: { quantize?: LaunchQuantize } = {}): number | null {
    if (this.main?.send('play_cue', { soundId: sampleId })) return null
    return (
      this.performer?.play({ id: `sound-${sampleId}`, name: '', sample: String(sampleId) }, options) ?? null
    )
  }

  /**
   * What is sounding now as a scene: every track of the piece with where it
   * stands, and the dials. It is not kept until the caller writes it into
   * the set.
   */
  capture(init: { id: string; name: string }): PerformScene {
    // On a remote: what sounds on the main station, as far as that station has said it.
    const said = this.main ? (this.main.part.get() ?? this.composed()) : null
    if (!said && this.performer) return this.performer.capture({ ...init, tracks: this.tracks })
    const standing = said ? said.rides : this.idleRides
    const rides: Record<string, number> = {}
    for (const track of [...new Set([...this.tracks, ...Object.keys(standing)])].sort()) {
      rides[track] = standing[track] ?? 1
    }
    return { id: init.id, name: init.name, rides, dials: { ...(said ? said.dials : this.idleDials) } }
  }

  /** The piece as composed: every sound as the mix has it, every dial at rest, no scene in play. */
  reset(seconds?: number): void {
    if (this.main?.send('reset_performance', {})) return
    if (this.performer) {
      this.performer.reset(seconds)
      return
    }
    this.idleScene = null
    this.idleRides = {}
    const dials: Record<string, number> = {}
    for (const dial of this.playable.dials) dials[dial.id] = dial.value
    this.idleDials = dials
    this.changed()
  }

  /** Follow rules on or off for this performance, whatever the set says. */
  follow(on: boolean): void {
    if (this.performer) {
      this.performer.follow(on)
      return
    }
    if (this.idleFollowing === on) return
    this.idleFollowing = on
    this.changed()
  }

  dispose(): void {
    this.setMain(null)
    this.detach()
    this.listeners.clear()
    this.eventListeners.clear()
  }

  // Internals ---------------------------------------------------------------------

  private tempo(): TempoMap {
    const bpm = this.options.bpm()
    // The bar is the piece's own: three beats in three four, and a launch on the bar waits for that one.
    const barBeats = BEATS_PER_BAR
    if (this.tempoCache?.bpm !== bpm || this.tempoCache.barBeats !== barBeats) {
      this.tempoCache = { bpm, barBeats, map: TempoMap.constant(bpm, barBeats) }
    }
    return this.tempoCache.map
  }

  /** The performance of a piece as composed: what a remote shows until the main station has said where its own stands. */
  private composed(): MainPerformance {
    const dials: Record<string, number> = {}
    for (const dial of this.playable.dials) dials[dial.id] = dial.value
    return {
      scene: null,
      queued: null,
      rides: {},
      queuedRides: {},
      dials,
      following: this.stored.follow,
      performing: false,
      live: false,
      clock: NO_CLOCK,
    }
  }

  private tick(): void {
    if (this.main) {
      // The beats until what waits lands are counted where it sounds.
      const said = this.main.part.get()?.clock ?? NO_CLOCK
      const now = this.clockStore.get()
      if (now.queuedInBeats !== said.queuedInBeats || now.followInBeats !== said.followInBeats) this.clockStore.set(said)
      return
    }
    const performer = this.performer
    if (!performer) return
    const state = performer.state
    // A beat is told of up to the performer's lookahead before it falls: the count is the one that beat brings,
    // and never under one while something still waits.
    const ahead = (performer.lookaheadSec * performer.engine.transport.rate * this.options.bpm()) / 60
    const whole = (beats: number | null) =>
      beats === null ? null : Math.max(1, Math.ceil(beats - ahead - 1e-6))
    const next: PerformClock = {
      queuedInBeats: whole(state.queuedInBeats),
      followInBeats: whole(state.followInBeats),
    }
    const now = this.clockStore.get()
    if (now.queuedInBeats === next.queuedInBeats && now.followInBeats === next.followInBeats) return
    this.clockStore.set(next)
  }

  private changed(): void {
    this.snapshotValue = null
    this.tick()
    for (const listener of [...this.listeners]) if (this.listeners.has(listener)) listener()
  }
}

/**
 * A dial of the performance as the control surface knows a macro: a
 * controller's knob mapped to it turns the dial, and the surface reads back
 * where it stands.
 */
export class DialMacro extends Macro {
  constructor(
    private readonly rig: PerformRig,
    private readonly dial: string,
    private readonly rest: number,
  ) {
    super(rest)
  }

  override get value(): number {
    return this.rig.snapshot.dials[this.dial] ?? this.rest
  }

  override set(value: number): void {
    this.rig.dial(this.dial, value)
  }

  override valueAtTime(): number {
    return this.value
  }
}
