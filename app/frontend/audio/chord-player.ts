// Plays generated chords on the instrument, in time with the timeline while it
// runs and on the audio clock alone while it does not. The instrument takes
// notes as they come, with no timestamp, so this is a short timer that hands
// over what has fallen due: a note can start a few milliseconds late, never
// early, and a tab in the background (where browsers slow timers down) plays
// its chord changes late. Pure but for the timer, which a test can replace.

import { ChordEngine, type ChordEmit, type ChordParameters } from './chord-engine'
import { CHORD_BEATS_PER_BAR, CHORD_BEAT_SEC } from './chords'

export interface ChordTimer {
  set(callback: () => void, ms: number): unknown
  clear(handle: unknown): void
}

export interface ChordPlayerOptions {
  /** The audio clock, in seconds. */
  now: () => number
  /**
   * Where the timeline is at `clock`, in seconds since it began, loop passes
   * included; null while it is not playing.
   */
  timeline: (clock: number) => number | null
  /**
   * How fast the timeline runs against the clock while it plays (1 when left
   * out): so a timeline that is a little fast or slow, or on its way from one
   * speed to another, is not taken for one that jumped.
   */
  speed?: () => number
  noteOn: (note: number, velocity: number) => void
  noteOff: (note: number) => void
  /** Which of the four chords plays; -1 when none does. */
  onStep?: (step: number) => void
  /**
   * The four chords were played through and came round to the first. Not
   * called when the first chord is reached any other way, nor on the first
   * time round after a start, a move of the timeline, a change of the
   * chords' length or a page that slept, where the four were not all heard.
   */
  onWrap?: () => void
  tickMs?: number
  timer?: ChordTimer
}

/** Short enough for a strum to keep its shape; browsers hold repeating timers to 4 ms. */
const TICK_MS = 5

/** So that what is due exactly now goes out now and not a tick later. */
const NOW_BEATS = 1e-6

/** Further than this from where the clock puts it, the timeline was moved. */
const JUMP_BEATS = 1e-3

/** A window this long means the page was asleep; catching up would fire a burst of stale notes. */
const STALL_BEATS = 16

/**
 * The four chords count as played through when no more than this of the
 * first was missed: a timer tick finds a timeline that just started a few
 * milliseconds in.
 */
const THROUGH_SLACK_BEATS = 1

/** The part of the library's transport the chords read. */
export interface TimelineTransport {
  readonly state: string
  readonly loop: { readonly enabled: boolean; readonly lengthSec: number }
  readonly anchor: { readonly iteration: number } | null
  position(contextTime?: number): { positionSec: number; iteration: number; finished: boolean }
}

/**
 * Where a playing timeline is at `clock`, in seconds, counting the loop
 * passes since it last started or was moved. So the chords begin again with
 * the timeline, and four chords longer than its loop carry over the loop's end.
 *
 * `since` is the pass it started or was moved on. Left out, that is the
 * anchor's, which holds until the transport's speed changes: a change of
 * speed pins the anchor again on the pass the timeline is in, though nothing
 * has moved (`LiveEngine.runPass` keeps the pass through that).
 */
export function timelineSeconds(transport: TimelineTransport, clock: number, since?: number): number | null {
  const anchor = transport.anchor
  if (transport.state !== 'playing' || anchor === null) return null
  const position = transport.position(clock)
  if (position.finished) return null
  const passes = transport.loop.enabled ? position.iteration - (since ?? anchor.iteration) : 0
  return (passes > 0 ? passes * transport.loop.lengthSec : 0) + position.positionSec
}

const BROWSER_TIMER: ChordTimer = {
  set: (callback, ms) => setInterval(callback, ms),
  clear: (handle) => clearInterval(handle as ReturnType<typeof setInterval>),
}

/** The chord engine as the app runs it: one beat is the timeline's half second. A bounce makes its own. */
export function createChordEngine(): ChordEngine {
  return new ChordEngine({
    beatsPerMinute: 60 / CHORD_BEAT_SEC,
    beatsPerBar: CHORD_BEATS_PER_BAR,
    join: true,
  })
}

export class ChordPlayer {
  /** What to play; a change is heard on the next hit, or at once on a held chord. */
  parameters: ChordParameters
  private readonly engine = createChordEngine()
  private readonly timer: ChordTimer
  private handle: unknown = null
  /** Where the last window ended, when on the clock, and how fast the timeline ran then; null before the first. */
  private last: { beat: number; clock: number; speed: number } | null = null
  /** Off the timeline: the clock time of beat zero. */
  private origin: number | null = null
  private reported = -1
  /** The beat since which the chords have played on without a jump, at the loop length they have. */
  private since = 0
  private loop = 0

  constructor(
    parameters: ChordParameters,
    private readonly options: ChordPlayerOptions,
  ) {
    this.parameters = parameters
    this.timer = options.timer ?? BROWSER_TIMER
  }

  get playing(): boolean {
    return this.handle !== null
  }

  /** How far the chord that sounds is through its length, 0 to 1 as of the last tick; 0 while stopped. */
  get progress(): number {
    if (!this.playing || this.last === null) return 0
    const length = this.engine.loopBeats(this.parameters) / 4
    return (((this.last.beat % length) + length) % length) / length
  }

  /** Starts with the first chord, or where the timeline is if it is playing. */
  start(): void {
    if (this.playing) return
    this.last = null
    this.origin = null
    this.handle = this.timer.set(() => this.tick(), this.options.tickMs ?? TICK_MS)
    this.tick()
  }

  stop(): void {
    if (!this.playing) return
    this.timer.clear(this.handle)
    this.handle = null
    this.engine.stop(this.emit, this.last?.beat ?? 0)
    this.report()
  }

  /** Hands over what has fallen due since the last tick. The timer calls it; so may a test. */
  tick(): void {
    if (!this.playing) return
    const clock = this.options.now()
    // Off the timeline the chords run on the clock alone.
    const speed = this.origin === null ? (this.options.speed?.() ?? 1) : 1
    const elapsed = this.last ? (clock - this.last.clock) / CHORD_BEAT_SEC : 0
    const expected = this.last ? this.last.beat + elapsed * speed : 0
    const beat = this.beatAt(clock, expected)
    const stalled = this.last !== null && beat - this.last.beat > STALL_BEATS
    // The timeline and the clock agree to the sample while nothing jumps. A
    // timeline that changed speed since the last tick has come somewhere
    // between what the two speeds make of the time.
    const before = this.last?.speed ?? speed
    const least = this.last ? this.last.beat + elapsed * Math.min(before, speed) : 0
    const most = this.last ? this.last.beat + elapsed * Math.max(before, speed) : 0
    const follows =
      this.last !== null && !stalled && beat > least - JUMP_BEATS && beat < most + JUMP_BEATS
    const from = this.last && follows ? this.last.beat : beat
    const to = beat + NOW_BEATS
    this.engine.process(this.parameters, from, to, this.emit)
    this.last = { beat: to, clock, speed }
    this.report()
    const loop = this.engine.loopBeats(this.parameters)
    if (!follows || loop !== this.loop) {
      this.since = from
      this.loop = loop
    }
    const ended = Math.floor(to / loop) > Math.floor(from / loop)
    if (ended && to - this.since >= loop - THROUGH_SLACK_BEATS) this.options.onWrap?.()
  }

  /**
   * The beat at `clock`: the timeline's while it plays. When it stops, the
   * chords carry on from where they are on the clock alone, so pausing the
   * timeline does not restart them.
   */
  private beatAt(clock: number, expected: number): number {
    const timeline = this.options.timeline(clock)
    if (timeline !== null) {
      this.origin = null
      return timeline / CHORD_BEAT_SEC
    }
    if (this.origin === null) this.origin = clock - expected * CHORD_BEAT_SEC
    return (clock - this.origin) / CHORD_BEAT_SEC
  }

  private readonly emit: ChordEmit = (_beat, note, velocity, on) => {
    if (on) this.options.noteOn(note, velocity)
    else this.options.noteOff(note)
  }

  private report(): void {
    const step = this.playing ? this.engine.step : -1
    if (step === this.reported) return
    this.reported = step
    this.options.onStep?.(step)
  }
}
