// The level the Master limiter's Auto gain finds is the piece's. The limiter
// cannot tell whose sound it hears: a piece that takes the field keeps the
// device the last one had (every piece's limiter has the same id, and the
// engine keeps a device whose id and kind stay), and an audition or a preview
// plays into the master like anything else. So the app tells it. When another
// piece comes, and when something auditioned while the piece stood still has
// moved the level, the limiter listens again, as on a page just opened.
//
// The device finds its level again when its Auto gain is turned, and only
// then. So listening again is that setting turned off and on in the graph
// alone: the document, and what is saved, never see it. Asleep, the device
// then stands at its setting with all of its listening before it. While
// something still rings (the last piece's reverb, the end of an audition) it
// would rise under that sound, which is heard as a tail that swells, and spend
// its listening on it. So it is told when the output has gone quiet, and when
// the piece starts to play; a sound that will not end is waited out for a few
// seconds and no longer. One told over a sound stays owed the telling, and
// gets it when the piece stands still and everything has rung out.

import { LIMITER_AUTO_GAIN } from './arrangement-score'
import { LIMITER_LIFT_METER } from './strip-tools'

/** A limiter whose Auto gain is on, as the graph has it. */
export interface ListeningLimiter {
  getParam(name: string): number
  setParam(name: string, value: number): void
  /** The latest reading of a meter; 0 until one has arrived, and none arrives unless the meters are watched. */
  meter(name: string): number
  watchMeters(): () => void
}

export interface FoundLevelOptions {
  /** The limiters at the end of the mix whose Auto gain is on, as the graph has them now. */
  limiters: () => readonly ListeningLimiter[]
  /** The output's peak right now, 0 to 1. */
  outputLevel: () => number
  /** Whether the piece is playing. */
  playing: () => boolean
}

/** Under this the output is quiet: the limiter hears nothing it would take for the piece (it listens above -45 dBFS, before its gain). */
export const QUIET_OUTPUT = 0.005
/** How often the output is asked whether it has gone quiet, ms. */
export const QUIET_POLL_MS = 100
/** A sound that has not ended by now is waited out no longer: the limiter is told over it, ms. */
export const RINGING_MS = 6000
/** And after this nobody waits for quiet any more, ms. */
export const GIVE_UP_MS = 30000
/**
 * When an audition's first readings are taken, ms after it began. The first
 * report of a meter just watched is a few ms away; the later ones are for an
 * audio thread that was slow to send it.
 */
export const FIRST_READINGS_MS = [25, 60, 150, 400] as const
/** Closer than this two readings of the gain are the same, dB. */
const SAME_DB = 0.1

interface Watched {
  limiter: ListeningLimiter
  stop: () => void
  /** What its Auto gain stood at as the audition began, dB. */
  before: number
}

interface Audition {
  watched: Watched[]
  timers: ReturnType<typeof setTimeout>[]
}

export class FoundLevel {
  private readonly options: FoundLevelOptions
  private audition: Audition | null = null
  // The limiter is still to be told with nothing sounding: until then it has not started as on a page just opened.
  private owed = false
  // While that is waited for and the piece stands still: the next look at the output.
  private waiting: ReturnType<typeof setTimeout> | null = null

  constructor(options: FoundLevelOptions) {
    this.options = options
  }

  /** Whether the limiter is still to be told to listen again, once it is quiet. */
  get owing(): boolean {
    return this.owed
  }

  /** Another piece took the field: what the limiter found was the last one's. */
  anotherPiece(): void {
    this.endAudition()
    this.listenAgainWhenQuiet()
  }

  /**
   * The piece starts to play. A limiter still to be told is told now: this is
   * the sound it is to find its level by. Under a last piece that still rings
   * loud it cannot rise, though, so it stays owed, and nothing more is done
   * while the piece plays: told in the middle of a passage, it would swell.
   */
  played(): void {
    this.auditionOver()
    if (!this.owed) return
    this.stopWaiting()
    this.listenAgain()
  }

  /** The piece stopped or was paused: a limiter still owed is told when everything has rung out. */
  stopped(): void {
    if (this.owed && this.waiting === null) this.listenAgainWhenQuiet()
  }

  /**
   * Something is auditioned: a sound, a preset, a chain, the brush as it
   * paints. While the piece plays it is heard beside it and nothing is kept
   * of this; while it stands still the gain is read, to tell at the end
   * whether the audition moved it. One still sounding when the piece stops
   * is begun again then, by whoever knows it sounds: from there it is heard
   * alone.
   */
  auditionBegan(): void {
    if (this.audition || this.options.playing()) return
    const owed = this.owed
    this.stopWaiting()
    const watched = this.options.limiters().map((limiter) => ({
      limiter,
      stop: limiter.watchMeters(),
      // A limiter still to be told stands for one that has been, at its setting: whatever it reads when this ends, it is told.
      before: owed ? limiter.getParam(LIMITER_AUTO_GAIN) : limiter.meter(LIMITER_LIFT_METER),
    }))
    // The gain only comes down while one thing sounds, so the highest of the first readings is where it stood.
    const read = () => {
      for (const item of watched) item.before = Math.max(item.before, item.limiter.meter(LIMITER_LIFT_METER))
    }
    this.audition = { watched, timers: FIRST_READINGS_MS.map((ms) => setTimeout(read, ms)) }
  }

  /**
   * The audition ended or was stopped. A level the piece had found, under the
   * setting, that the audition left alone, stays: the piece plays on at it.
   * Anything else is the audition's doing, or a limiter that has not found
   * its level and spent its listening on the audition, and it listens again.
   */
  auditionOver(): void {
    const audition = this.audition
    if (!audition) return
    const kept = audition.watched.every(({ limiter, before }) => {
      const now = limiter.meter(LIMITER_LIFT_METER)
      return now < limiter.getParam(LIMITER_AUTO_GAIN) - SAME_DB && now >= before - SAME_DB
    })
    this.endAudition()
    if (!kept) this.listenAgainWhenQuiet()
  }

  dispose(): void {
    this.endAudition()
    this.stopWaiting()
    this.owed = false
  }

  private endAudition(): void {
    const audition = this.audition
    if (!audition) return
    this.audition = null
    for (const timer of audition.timers) clearTimeout(timer)
    for (const { stop } of audition.watched) stop()
  }

  private stopWaiting(): void {
    if (this.waiting !== null) clearTimeout(this.waiting)
    this.waiting = null
  }

  private listenAgainWhenQuiet(): void {
    this.stopWaiting()
    this.owed = true
    let waitedMs = 0
    const look = () => {
      this.waiting = null
      // A piece that plays is left alone; `stopped` takes the wait up again.
      if (this.options.playing()) return
      if (this.options.outputLevel() < QUIET_OUTPUT) {
        this.owed = false
        this.listenAgain()
        return
      }
      // Told over a sound that will not end, so the piece on the field is not held to the last one's level,
      // and once more when it is quiet at last.
      if (waitedMs === RINGING_MS) this.listenAgain()
      if (waitedMs >= GIVE_UP_MS) {
        this.owed = false
        return
      }
      waitedMs += QUIET_POLL_MS
      this.waiting = setTimeout(look, QUIET_POLL_MS)
    }
    look()
  }

  /** Auto gain off and on: the one thing that has the device find its level again. */
  private listenAgain(): void {
    for (const limiter of this.options.limiters()) {
      const setting = limiter.getParam(LIMITER_AUTO_GAIN)
      limiter.setParam(LIMITER_AUTO_GAIN, 0)
      limiter.setParam(LIMITER_AUTO_GAIN, setting)
    }
  }
}
