// Where one sung note ends and the next begins. A voice does not step from
// pitch to pitch: it slides, wobbles and breathes. This takes the pitch as it
// was read window by window (`pitch.ts`) and says which notes were meant:
// a note begins once the pitch has stayed put for a moment, lasts through
// vibrato and small drift, changes when the pitch has settled somewhere else,
// and ends when the voice stops.
//
// Forgiving, not a tuner: a note is whatever the snap makes of where the
// voice settled, and a slide between two notes is nobody's note.
//
// Pure: no Web Audio, no clock. Windows are counted, and the caller knows
// how long one is.

import { snapToScale, type ScaleLock } from './play-tools'

/** How many windows in a row the pitch has to stay put before it is a note. */
export const SING_SETTLE_WINDOWS = 5
/** How many windows with no pitch end a note: shorter gaps (a consonant, a wobble) are sung through. */
export const SING_RELEASE_WINDOWS = 5
/** How far the pitch may wander from where a note settled, in semitones, and still be that note. */
export const SING_HOLD_SEMITONES = 0.8
/** How close together the windows of a settling pitch have to be, in semitones, from the lowest to the highest. */
export const SING_SPREAD_SEMITONES = 0.5
/**
 * While a note is held, where it is taken to be follows the voice slowly:
 * over about this many windows, so the middle of a vibrato is found and not
 * the end of it the note happened to settle on.
 */
export const SING_FOLLOW_WINDOWS = 10
/** A held note that has drifted this far from where it settled, in semitones, is looked at again: a slow slide becomes the next note. */
export const SING_DRIFT_SEMITONES = 0.6
/** The notes a voice is taken to reach: C1 to C8. */
export const SING_LOWEST_NOTE = 24
export const SING_HIGHEST_NOTE = 108

/** A note beginning or ending, by the window it did so in. */
export type SingEvent =
  | { type: 'on'; pitch: number; /** Where the voice was, with fractions. */ sung: number; window: number }
  | { type: 'off'; window: number }

export interface NoteSettlerOptions {
  /** What a settled pitch becomes: a note of the key, the nearest key of the keyboard, or a pitch between two keys. */
  snap: (midi: number) => number
  settleWindows?: number
  releaseWindows?: number
  /** How far the pitch may wander from a note and still be that note, in semitones. */
  holdSemitones?: number
  /** How far a held note may drift from where it settled before it is looked at again, in semitones. */
  driftSemitones?: number
  /** How close together the windows of a settling pitch have to be, in semitones, from the lowest to the highest. */
  spreadSemitones?: number
}

/**
 * How readily Sing takes a turn of the voice for a new note. Quick finds a
 * note sooner and lets go of it sooner, so a short ornament is a note of its
 * own; Steady waits longer and holds on through a wide vibrato and an unsure
 * pitch, so a voice that wobbles does not flicker between two notes.
 */
export type SingFeel = 'quick' | 'even' | 'steady'

export const SING_FEELS: readonly SingFeel[] = ['quick', 'even', 'steady']

/**
 * What each feel waits for and holds through: seconds a pitch has to stay
 * put, seconds of no pitch that end a note, and semitones: how far a held
 * note may wander, how far it may drift, and how wide a pitch may wobble
 * while it settles.
 */
export interface SingFeelSpec {
  settleSec: number
  releaseSec: number
  holdSemitones: number
  driftSemitones: number
  spreadSemitones: number
}

export const SING_FEEL: Readonly<Record<SingFeel, SingFeelSpec>> = {
  // A pitch that settles sooner settles at the end of a vibrato sooner too: a little more room keeps one note of it.
  quick: {
    settleSec: 0.035,
    releaseSec: 0.04,
    holdSemitones: 0.9,
    driftSemitones: SING_DRIFT_SEMITONES,
    spreadSemitones: SING_SPREAD_SEMITONES,
  },
  even: {
    settleSec: 0.058,
    releaseSec: 0.058,
    holdSemitones: SING_HOLD_SEMITONES,
    driftSemitones: SING_DRIFT_SEMITONES,
    spreadSemitones: SING_SPREAD_SEMITONES,
  },
  // The drift stays as it is: a note held through a slow slide is looked at again before it is a key out.
  steady: { settleSec: 0.1, releaseSec: 0.09, holdSemitones: 1.3, driftSemitones: SING_DRIFT_SEMITONES, spreadSemitones: 1 },
}

/**
 * A sung pitch pulled towards the note it is taken for: all the way with
 * `amount` 1, not at all with 0, where it stays exactly where it was sung.
 * To the cent, so that a pitch is one number however it was reached.
 */
export function pulledNote(midi: number, target: number, amount: number): number {
  const pull = Math.max(0, Math.min(1, amount))
  if (pull === 1) return target
  const sung = Math.min(SING_HIGHEST_NOTE, Math.max(SING_LOWEST_NOTE, midi))
  return Math.round((sung + (target - sung) * pull) * 100) / 100
}

/**
 * How long a sung note waits before it sounds, in seconds, so that it lands
 * on a step of the grid: a note sung ahead of the step nearest to it waits
 * for that step, all the way with `amount` 1 and less far with less. A note
 * sung after its step plays at once: what has been sung cannot be moved back.
 *
 * `sungSec` is where on the timeline the note was sung and `nowSec` where the
 * playhead is as it is found; `earlierSec` is how much earlier than it
 * sounds a kept note lands (the time a pitch takes to settle), so the step is
 * where it lands, not where it is heard.
 */
export function stepWait({
  sungSec,
  nowSec,
  earlierSec,
  gridSec,
  amount,
}: {
  sungSec: number
  nowSec: number
  earlierSec: number
  gridSec: number
  amount: number
}): number {
  const pull = Math.max(0, Math.min(1, amount))
  if (!(gridSec > 0) || pull === 0 || !Number.isFinite(sungSec) || !Number.isFinite(nowSec)) return 0
  const step = Math.round(sungSec / gridSec) * gridSec
  if (step <= sungSec) return 0
  const wait = sungSec + (step - sungSec) * pull + Math.max(0, earlierSec) - nowSec
  // Never longer than the step itself, whatever the clocks say.
  return Math.max(0, Math.min(gridSec, wait))
}

/**
 * The note a sung pitch is taken for: the nearest key, and with a lock the
 * nearest note of that key and scale.
 */
export function sungNote(midi: number, lock: ScaleLock | null): number {
  const key = Math.min(SING_HIGHEST_NOTE, Math.max(SING_LOWEST_NOTE, Math.round(midi)))
  return snapToScale(key, lock)
}

function median(values: readonly number[]): number {
  const sorted = [...values].sort((a, b) => a - b)
  const middle = sorted.length >> 1
  return sorted.length % 2 === 1 ? sorted[middle]! : (sorted[middle - 1]! + sorted[middle]!) / 2
}

/** Follows one voice, a window at a time. */
export class NoteSettler {
  private readonly snap: (midi: number) => number
  private readonly settleWindows: number
  private readonly releaseWindows: number
  private readonly holdSemitones: number
  private readonly driftSemitones: number
  private readonly spreadSemitones: number
  /** The note that sounds: what it was snapped to, where the voice is taken to be now, and where it settled. */
  private note: { pitch: number; centre: number; settled: number } | null = null
  /** The last windows of a pitch that may be settling: as many as lie close together. */
  private run: number[] = []
  /** Windows with no pitch since the last one that had one. */
  private gap = 0

  constructor(options: NoteSettlerOptions) {
    this.snap = options.snap
    this.settleWindows = options.settleWindows ?? SING_SETTLE_WINDOWS
    this.releaseWindows = options.releaseWindows ?? SING_RELEASE_WINDOWS
    this.holdSemitones = options.holdSemitones ?? SING_HOLD_SEMITONES
    this.driftSemitones = options.driftSemitones ?? SING_DRIFT_SEMITONES
    this.spreadSemitones = options.spreadSemitones ?? SING_SPREAD_SEMITONES
  }

  /** True while a note sounds. */
  get sounding(): boolean {
    return this.note !== null
  }

  /**
   * The next window: its pitch as a MIDI number with fractions, or null where
   * there was none. Answers with what began or ended because of it; a note
   * that began did so at the first window of the stretch it settled over.
   */
  push(midi: number | null, window: number): SingEvent[] {
    if (midi === null || !Number.isFinite(midi)) {
      this.run = []
      if (!this.note) return []
      this.gap += 1
      if (this.gap < this.releaseWindows) return []
      this.note = null
      return [{ type: 'off', window: window - this.gap + 1 }]
    }
    this.gap = 0
    const note = this.note
    if (note && Math.abs(midi - note.centre) <= this.holdSemitones) {
      // Vibrato and drift round where it is: still that note, followed slowly.
      this.run = []
      note.centre += (midi - note.centre) / SING_FOLLOW_WINDOWS
      if (Math.abs(note.centre - note.settled) <= this.driftSemitones) return []
      // It has slid a long way without ever leaving: where it is now may be the next note.
      note.settled = note.centre
      const pitch = this.snap(note.centre)
      if (pitch === note.pitch) return []
      this.note = { pitch, centre: note.centre, settled: note.centre }
      return [
        { type: 'off', window },
        { type: 'on', pitch, sung: note.centre, window },
      ]
    }
    // Somewhere else, or nowhere yet: it has to stay put before it counts. A slide is let go of from its start.
    const run = this.run
    run.push(midi)
    while (Math.max(...run) - Math.min(...run) > this.spreadSemitones) run.shift()
    if (run.length < this.settleWindows) return []
    const centre = median(run)
    const pitch = this.snap(centre)
    const from = window - run.length + 1
    this.run = []
    if (note && note.pitch === pitch) {
      // The same note from a little further off: it is held from there now.
      note.centre = centre
      note.settled = centre
      return []
    }
    this.note = { pitch, centre, settled: centre }
    const on: SingEvent = { type: 'on', pitch, sung: centre, window: from }
    return note ? [{ type: 'off', window: from }, on] : [on]
  }

  /** The voice is no longer listened to: what sounds ends at `window`. */
  end(window: number): SingEvent[] {
    this.run = []
    this.gap = 0
    if (!this.note) return []
    this.note = null
    return [{ type: 'off', window }]
  }
}
