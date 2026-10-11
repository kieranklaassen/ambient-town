// The click: a short tick on every count of the bar while the piece plays,
// the first of each bar higher and a little louder, for playing or recording
// in time with a piece read by tempo.
//
// It is heard and is nowhere else. It goes straight to the output, after the
// master, so it is not in an export (which is rendered apart from what
// sounds), not in what Keep or the tape reel hold of the mix, and not in the
// master a Link session is sent. It is not saved with the piece either: it is
// a way of working, like the grid, and is this browser's own.
//
// Each tick is put on the audio clock ahead of time, at the moment the
// transport says its beat is reached (`contextTimeAt`) and the mix has come
// through the master (its latency), so it is on the beat as it is heard, to
// the sample, however late this page's own timer runs. The timer only looks
// a little ahead and puts down the ticks that fall in that stretch; whatever
// moves the transport (a seek, a pause, a tempo, the tape) takes back the
// ticks not yet heard, and they are put down again from where it now is.
//
// A tick is known by the pass and the count it is of, and is put down once:
// each look is from now on, not from where the last one ended, so a transport
// eased a few milliseconds along with no word of it (Link, keeping in step)
// neither drops the tick it was eased past nor plays one twice. A tick put
// down and not yet sounding is moved with its beat at the next look.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import { BEAT_SEC, LOOP_LENGTH_SEC, SIGNATURE, unitBeatsOf } from './tempo'

/** How often the timer looks ahead, and how far: the second is many of the first, so a page held up for a quarter of a second loses nothing. */
export const CLICK_TIMER_MS = 25
export const CLICK_AHEAD_SEC = 0.3
/** In a tab that is not looked at a timer runs once a second at best: the look ahead is longer than that. */
export const CLICK_AHEAD_HIDDEN_SEC = 1.5
/** How long a tick lasts, how high it is on a count and on the first of a bar, and how loud each is, as a gain. */
export const CLICK_SEC = 0.04
export const CLICK_HZ = 1100
export const CLICK_BAR_HZ = 1650
export const CLICK_GAIN = 0.2
export const CLICK_BAR_GAIN = 0.32
/** How far a beat has to have moved under a tick put down for the tick to be put down again: a millisecond is not heard. */
const CLICK_MOVED_SEC = 0.001

/** What the click reads of the transport: `Transport` of the engine is one. */
export interface ClickTransport {
  readonly state: string
  readonly loop: { enabled: boolean; lengthSec: number }
  position(contextTime?: number): { positionSec: number; iteration: number; finished: boolean }
  contextTimeAt(positionSec: number, iteration?: number): number
  onChange(listener: (change: unknown) => void): () => void
}

/** What a bar is made of as the click counts it: how long a count is, how many make a bar, and where the piece ends. */
export interface ClickGrid {
  /** One count, in seconds: the signature's unit at the tempo. */
  stepSec: number
  /** Counts in a bar: the first of each is the higher tick. */
  barSteps: number
  /** Where the piece ends, in seconds: with the loop off nothing ticks from there on. */
  endSec: number
}

/** A tick: when it sounds on the audio clock, whether it is the first of a bar, and the pass and the count of it that it is. */
export interface ClickTime {
  time: number
  bar: boolean
  iteration: number
  step: number
}

/** The count the click keeps now, from the field's live tempo and signature. */
export function fieldClickGrid(): ClickGrid {
  return { stepSec: unitBeatsOf(SIGNATURE) * BEAT_SEC, barSteps: SIGNATURE.beats, endSec: LOOP_LENGTH_SEC }
}

/** No more ticks than this are worked out in one look: a stretch of a second and a half holds far fewer. */
const MOST_DUE = 256

/**
 * The ticks that fall from `from` up to (not at) `until` on the audio clock,
 * as the transport now runs. None while it does not play. Over the end of the
 * loop they go on into the next pass; with the loop off they stop at the end.
 */
export function clicksDue(transport: ClickTransport, from: number, until: number, grid: ClickGrid): ClickTime[] {
  const { stepSec, barSteps, endSec } = grid
  if (transport.state !== 'playing' || !(stepSec > 0) || !(until > from)) return []
  const at = transport.position(from)
  if (at.finished) return []
  const { enabled, lengthSec } = transport.loop
  const looping = enabled && Number.isFinite(lengthSec) && lengthSec > 0
  // A pass is whole counts: the piece is whole bars, and a bar is whole counts.
  const passSteps = looping ? Math.max(1, Math.round(lengthSec / stepSec)) : Number.POSITIVE_INFINITY
  // The count the playhead is on or comes to next; one a hair behind it is this one.
  let step = Math.ceil(at.positionSec / stepSec - 1e-6)
  let iteration = at.iteration
  const due: ClickTime[] = []
  for (let looked = 0; looked < MOST_DUE; looked += 1) {
    if (step >= passSteps) {
      step = 0
      iteration += 1
    }
    const positionSec = step * stepSec
    if (!looping && positionSec >= endSec - 1e-6) break
    const time = transport.contextTimeAt(positionSec, iteration)
    if (!(time < until)) break
    // One whose moment has gone by is not played late.
    if (time >= from) due.push({ time, bar: step % Math.max(1, barSteps) === 0, iteration, step })
    step += 1
  }
  return due
}

interface Tick {
  source: OscillatorNode
  gain: GainNode
  time: number
  /** The pass and the count it is of: one of those is put down once. */
  key: string
}

/**
 * The click of one audio context. `start` and `stop` switch it; it follows
 * the transport by itself in between, and sounds only while that plays.
 */
export class Metronome {
  private timer: ReturnType<typeof setInterval> | null = null
  private stopFollowing: (() => void) | null = null
  /** The ticks put down and not yet over. */
  private readonly ticks = new Set<Tick>()
  /** The ticks put down, by pass and count, and when each sounds: none of them is put down again. */
  private readonly put = new Map<string, number>()
  /** A tab that stops being looked at is looked ahead for at once: its timer is about to run seldom. */
  private readonly onVisibility = () => this.look()

  constructor(
    private readonly context: BaseAudioContext,
    private readonly transport: ClickTransport,
    private readonly grid: () => ClickGrid = fieldClickGrid,
    private readonly hidden: () => boolean = () => typeof document !== 'undefined' && document.hidden,
    /** How long the mix takes through the master, in seconds: a tick is that much after its beat on the clock, as the beat is heard. */
    private readonly latency: () => number = () => 0,
  ) {}

  get running(): boolean {
    return this.timer !== null
  }

  start(): void {
    if (this.timer !== null) return
    // Whatever moves the transport moves every tick still to come.
    this.stopFollowing = this.transport.onChange(() => this.again())
    this.timer = setInterval(() => this.look(), CLICK_TIMER_MS)
    if (typeof document !== 'undefined') document.addEventListener('visibilitychange', this.onVisibility)
    this.look()
  }

  stop(): void {
    if (this.timer === null) return
    clearInterval(this.timer)
    this.timer = null
    this.stopFollowing?.()
    this.stopFollowing = null
    if (typeof document !== 'undefined') document.removeEventListener('visibilitychange', this.onVisibility)
    this.takeBack()
    this.put.clear()
  }

  /**
   * The count changed under it (a tempo, a signature): the ticks to come are
   * taken back and put down again. The transport's own changes do this by
   * themselves.
   */
  again(): void {
    if (this.timer === null) return
    this.takeBack()
    // The counts are counted afresh from where the transport now is: only a tick that is sounding this
    // moment is still known, so a change that comes twice in an instant does not sound its count twice.
    this.put.clear()
    const now = this.context.currentTime
    for (const tick of this.ticks) if (tick.time + CLICK_SEC > now) this.put.set(tick.key, tick.time)
    this.look()
  }

  /** Puts down the ticks of the stretch ahead that are not put down yet. */
  private look(): void {
    if (this.timer === null) return
    const now = this.context.currentTime
    // Nothing ticks while the piece does not play, and nothing is asked of the engine for it.
    const late = this.transport.state === 'playing' ? Math.max(0, this.latency()) : 0
    const ahead = this.hidden() ? CLICK_AHEAD_HIDDEN_SEC : CLICK_AHEAD_SEC
    // A beat reached on the clock at `t` is heard once the mix is through the master.
    for (const due of clicksDue(this.transport, now - late, now - late + ahead, this.grid())) {
      const key = `${due.iteration}:${due.step}`
      const time = due.time + late
      const was = this.put.get(key)
      if (was !== undefined) {
        // Put down already. Eased since with no word of it, one not yet sounding goes with its beat.
        if (was <= now || Math.abs(was - time) < CLICK_MOVED_SEC) continue
        this.takeBack(now, key)
      }
      this.tick({ ...due, time }, key)
    }
    // Those long over are forgotten: the pass comes round to the same count under another number.
    for (const [key, time] of this.put) if (time < now - 1) this.put.delete(key)
  }

  private tick({ time, bar }: ClickTime, key: string): void {
    const source = this.context.createOscillator()
    const gain = this.context.createGain()
    const level = bar ? CLICK_BAR_GAIN : CLICK_GAIN
    source.type = 'sine'
    source.frequency.value = bar ? CLICK_BAR_HZ : CLICK_HZ
    // Up in a millisecond and away by the end: no step at either edge to hear as a second click.
    gain.gain.setValueAtTime(0, time)
    gain.gain.linearRampToValueAtTime(level, time + 0.001)
    gain.gain.exponentialRampToValueAtTime(0.0001, time + CLICK_SEC)
    source.connect(gain)
    gain.connect(this.context.destination)
    const tick: Tick = { source, gain, time, key }
    this.ticks.add(tick)
    this.put.set(key, time)
    source.onended = () => {
      this.ticks.delete(tick)
      gain.disconnect()
    }
    source.start(time)
    source.stop(time + CLICK_SEC + 0.005)
  }

  /**
   * Takes back the ticks not yet heard at `now`, or the one of `key`; one that is sounding is let finish, which
   * is a few hundredths of a second. `now` is the caller's where it has judged by it: the clock goes on meanwhile.
   */
  private takeBack(now: number = this.context.currentTime, key?: string): void {
    for (const tick of this.ticks) {
      if (tick.time <= now || (key !== undefined && tick.key !== key)) continue
      this.ticks.delete(tick)
      this.put.delete(tick.key)
      tick.source.onended = null
      try {
        tick.source.stop()
      } catch {
        // Stopped already.
      }
      tick.source.disconnect()
      tick.gain.disconnect()
    }
  }
}
