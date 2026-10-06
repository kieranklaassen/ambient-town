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
  /** What a settled pitch becomes: a note of the key, or the nearest key of the keyboard. */
  snap: (midi: number) => number
  settleWindows?: number
  releaseWindows?: number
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
    if (note && Math.abs(midi - note.centre) <= SING_HOLD_SEMITONES) {
      // Vibrato and drift round where it is: still that note, followed slowly.
      this.run = []
      note.centre += (midi - note.centre) / SING_FOLLOW_WINDOWS
      if (Math.abs(note.centre - note.settled) <= SING_DRIFT_SEMITONES) return []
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
    while (Math.max(...run) - Math.min(...run) > SING_SPREAD_SEMITONES) run.shift()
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
