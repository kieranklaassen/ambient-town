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
   * Where the timeline is at `clock`, in seconds since the piece began, the
   * passes gone by included; null while it is not playing.
   */
  timeline: (clock: number) => number | null
  /**
   * What to play on a round of the four chords (0 is the first time
   * through): chords that move on from round to round are a function of the
   * round, so the same round always plays the same. Left out, every round
   * plays `parameters`.
   */
  parametersAt?: (round: number) => ChordParameters
  /** Which round of the four chords is playing; -1 when none is. */
  onRound?: (round: number) => void
  /**
   * How fast the timeline runs against the clock while it plays (1 when left
   * out): so a timeline that is a little fast or slow, or on its way from one
   * speed to another, is not taken for one that jumped.
   */
  speed?: () => number
  /** `again`: the note was sounding a moment ago and the change of chord strikes it again (`ChordEmit`). */
  noteOn: (note: number, velocity: number, again: boolean) => void
  noteOff: (note: number) => void
  /** Which of the four chords plays; -1 when none does. */
  onStep?: (step: number) => void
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

/** The part of the library's transport the chords read. */
export interface TimelineTransport {
  readonly state: string
  readonly loop: { readonly enabled: boolean; readonly lengthSec: number }
  readonly anchor: { readonly iteration: number } | null
  position(contextTime?: number): { positionSec: number; iteration: number; finished: boolean }
  /** The counted pass at `contextTime`: 0 the first time through. */
  pass(contextTime?: number): number
}

/**
 * Where a playing timeline is at `clock`, in seconds since the piece began:
 * the counted passes gone by, and where the playhead is in this one. So the
 * chords are a function of where the piece is, not of when Play was pressed:
 * a click on the timeline stays in the pass, Stop goes back to the first, and
 * four chords longer than the loop carry over its end. The count holds
 * through a change of the transport's speed, which pins its anchor again on
 * the pass the timeline is in.
 */
export function timelineSeconds(transport: TimelineTransport, clock: number): number | null {
  if (transport.state !== 'playing' || transport.anchor === null) return null
  const position = transport.position(clock)
  if (position.finished) return null
  const length = transport.loop.lengthSec
  const passes = Number.isFinite(length) ? transport.pass(clock) : 0
  return (passes > 0 ? passes * length : 0) + position.positionSec
}

const BROWSER_TIMER: ChordTimer = {
  set: (callback, ms) => setInterval(callback, ms),
  clear: (handle) => clearInterval(handle as ReturnType<typeof setInterval>),
}

/** The chord engine as the app runs it: one beat is the field's beat, at the tempo it has now. A bounce makes its own. */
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
  /** How long a beat was when `origin` was worked out. */
  private originBeatSec = CHORD_BEAT_SEC
  private reported = -1
  private reportedRound = -1
  /** The round of the four chords the last tick ended in. */
  private round = 0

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

  /**
   * Which round of the four chords is playing if they were as long as
   * `parameters` has them; 0 while stopped. A change of the chords' length
   * moves the round, since it is counted from the piece's start.
   */
  roundWith(parameters: ChordParameters): number {
    if (!this.playing || this.last === null) return 0
    return roundOf(this.last.beat, this.engine.loopBeats(parameters))
  }

  /** The pitch class of the chord that sounds now, read at the moment its notes start; null while none does. */
  get chordRoot(): number | null {
    return this.playing ? this.engine.chordRoot : null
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
    // The field's tempo may have moved since the last tick.
    this.engine.tempo = 60 / CHORD_BEAT_SEC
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
    const loop = this.engine.loopBeats(this.parameters)
    // Round by round: a window over the end of the four chords plays each
    // side of it as that round has it.
    for (let cursor = from; ; ) {
      const round = roundOf(cursor, loop)
      const end = Math.min(to, (round + 1) * loop)
      this.engine.process(this.at(round), cursor, end, this.emit)
      if (end >= to) break
      cursor = end
    }
    this.last = { beat: to, clock, speed }
    this.round = roundOf(beat, loop)
    this.report()
  }

  /**
   * The beat at `clock`: the timeline's while it plays. When it stops, the
   * chords carry on from where they are on the clock alone, so pausing the
   * timeline does not restart them. A change of tempo leaves them on their
   * beat there too, as it leaves the playhead on its own.
   */
  private beatAt(clock: number, expected: number): number {
    const timeline = this.options.timeline(clock)
    if (timeline !== null) {
      this.origin = null
      return timeline / CHORD_BEAT_SEC
    }
    if (this.origin === null || this.originBeatSec !== CHORD_BEAT_SEC) {
      this.origin = clock - expected * CHORD_BEAT_SEC
      this.originBeatSec = CHORD_BEAT_SEC
    }
    return (clock - this.origin) / CHORD_BEAT_SEC
  }

  private at(round: number): ChordParameters {
    return this.options.parametersAt?.(round) ?? this.parameters
  }

  private readonly emit: ChordEmit = (_beat, note, velocity, on, again = false) => {
    if (on) this.options.noteOn(note, velocity, again)
    else this.options.noteOff(note)
  }

  private report(): void {
    const round = this.playing ? this.round : -1
    if (round !== this.reportedRound) {
      this.reportedRound = round
      this.options.onRound?.(round)
    }
    const step = this.playing ? this.engine.step : -1
    if (step === this.reported) return
    this.reported = step
    this.options.onStep?.(step)
  }
}

/** Which round of the four chords a beat is in, when they take `loop` beats to come round. */
export function roundOf(beat: number, loop: number): number {
  return loop > 0 && Number.isFinite(beat) ? Math.max(0, Math.floor(beat / loop)) : 0
}
