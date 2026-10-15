// How far the picture is behind the sound, measured on this machine while the piece plays.
//
// Three things are put down on one clock as they happen (live-mix's `SyncScope`): the sound as it leaves the
// speakers, what the picture is handed of the strokes at the playhead, and how lit each picture that is shown
// really is after it was painted. Where the sound rises and where the others rise says how far apart they are.
// It is a debug view (the Sync cell of the Visuals tab, `visual-sync-strip.tsx`) and a tool of the agent's
// (`get_visual_sync`); while it is off nothing is listened to and nothing is read back from a picture.
//
// No React here: the page starts and stops it (`use-visuals.ts`).

import {
  hearTrace,
  type HeardTrace,
  lightOf,
  SYNC_SURE,
  SyncScope,
  type TappedMaster,
  type VisualSignals,
} from '@kieranklaassen/live-mix/visuals'

/** The pictures the page can show: in the Visuals tab, filling the window, and in a window of its own. */
export const SYNC_PICTURES = ['tab', 'full', 'screen'] as const
export type SyncPicture = (typeof SYNC_PICTURES)[number]

/** The traces that are no picture's: the sound, and what a picture is handed of the piece. */
export const SYNC_SOUND = 'sound'
export const SYNC_PIECE = 'piece'

/**
 * What a screen takes to show a frame after it is painted, in seconds. Taken as this much, not measured: nothing in
 * the page can see the screen.
 */
export const SCREEN_SEC = 0.025
/** How long a frame takes from being worked out to being seen, in seconds: half the time to the next paint, and the screen. */
export const PICTURE_SEC = 0.04

/** How lit a picture is is read back no more often than this, in seconds: reading a large one costs a little. */
const READ_EVERY_SEC = 0.025
/** A picture that was not painted for this long is not shown, in seconds. */
const SHOWN_WITHIN_SEC = 0.5
/** The newest tenth of a second is left out: the sound of it has not been handed over yet. */
const SETTLE_SEC = 0.1

export interface SyncLine {
  /**
   * How long after the sound it moves, in milliseconds; under nothing where it moves first. Null where it cannot
   * be told: no sound came in during the last seconds, or this did not move with it.
   */
  behindMs: number | null
  /** Whether the two clearly moved together. Where they did not, `behindMs` is a guess. */
  sure: boolean
}

export interface SyncPictureLine extends SyncLine {
  where: SyncPicture
  /**
   * How long after the strokes were handed to it the picture shows them: the picture's own delay, from the frame
   * being worked out to its being on the canvas. Both rise sharply, so this can be told where a sound that swells
   * in slowly leaves the line against the sound unsure.
   */
  afterPiece: SyncLine
  /**
   * How long after the sound the picture is seen: the strokes against the sound, the picture after the strokes,
   * and what the screen is taken to add (`screenMs`). Sure where both of the first two are.
   */
  seen: SyncLine
  /** How often it was painted a second, over the last seconds, and the longest it went unpainted, in milliseconds. */
  paintedPerSecond: number
  longestMs: number
}

export interface SyncReport {
  /** Whether the debug view is on. Off, nothing is measured and every line is empty. */
  on: boolean
  /** Whether the sound is listened to: the view is on and audio runs. */
  hearing: boolean
  /** How long the sound takes from the engine to the speakers, as far as the browser says, in milliseconds. */
  speakersMs: number
  /** What the screen is taken to add after a frame is painted, in milliseconds: not measured. */
  screenMs: number
  /** How many seconds are looked at. */
  spanSec: number
  /** What the picture is handed of the strokes at the playhead. */
  piece: SyncLine
  /** Each picture that is shown now. */
  pictures: SyncPictureLine[]
}

const NO_LINE: SyncLine = { behindMs: null, sure: false }

/** The trace that only says when a picture was painted. */
const paintsOf = (where: SyncPicture): string => `${where} painted`

export class VisualSync {
  readonly scope = new SyncScope()
  private trace: HeardTrace | null = null
  private wanted = false
  private readonly readAt = new Map<SyncPicture, number>()
  private readonly paintedAt = new Map<SyncPicture, number>()

  constructor(private readonly clock: () => number = () => performance.now() / 1000) {}

  /** Whether the debug view is on, whether or not audio runs yet. */
  get on(): boolean {
    return this.wanted
  }

  /** The time now, in seconds, on the clock everything is put down on. */
  now(): number {
    return this.clock()
  }

  /** The view is switched on or off. Off, everything measured is forgotten. */
  want(on: boolean): void {
    this.wanted = on
    if (!on) this.unhear()
  }

  /** Starts listening to the master. What was measured before is forgotten. */
  hear(context: BaseAudioContext, master: TappedMaster): void {
    this.unhear()
    this.trace = hearTrace(context, master, this.clock)
  }

  unhear(): void {
    this.trace?.close()
    this.trace = null
    this.scope.clear()
    this.readAt.clear()
    this.paintedAt.clear()
  }

  /** Puts down the sound since the last ask. Asked a few times a second or more, on a timer a covered page keeps. */
  listen(): void {
    this.trace?.read((atSec, level) => this.scope.put(SYNC_SOUND, atSec, level))
  }

  /** A frame was worked out with these signals: the loudest kind of sound among the strokes is what it was handed of the piece. */
  told(signals: VisualSignals): void {
    if (!this.trace) return
    this.scope.put(
      SYNC_PIECE,
      this.clock(),
      Math.max(signals.drone, signals.pad, signals.texture, signals.melodic, signals.hits),
    )
  }

  /**
   * A picture was painted: that it was is put down, and how lit it is now, which is read a little less often
   * than a screen paints. For the window on a second screen this is told on that window's own frames, which is
   * as often as it can paint.
   */
  painted(where: SyncPicture, canvas: HTMLCanvasElement): void {
    if (!this.trace) return
    const now = this.clock()
    this.paintedAt.set(where, now)
    this.scope.put(paintsOf(where), now, 0)
    if (now - (this.readAt.get(where) ?? -Infinity) < READ_EVERY_SEC) return
    this.readAt.set(where, now)
    const light = lightOf(canvas)
    if (light !== null) this.scope.put(where, now, light)
  }

  /** The pictures painted within the last half second. */
  shown(): SyncPicture[] {
    const now = this.clock()
    return SYNC_PICTURES.filter((where) => now - (this.paintedAt.get(where) ?? -Infinity) < SHOWN_WITHIN_SEC)
  }

  report(): SyncReport {
    const hearing = this.trace !== null
    const at = this.clock() - SETTLE_SEC
    const line = (trace: string, against = SYNC_SOUND): SyncLine => {
      const reading = hearing ? this.scope.behind(trace, against, at) : null
      return reading ? { behindMs: Math.round(reading.behindSec * 1000), sure: reading.alike >= SYNC_SURE } : NO_LINE
    }
    const screenMs = Math.round(SCREEN_SEC * 1000)
    const piece = line(SYNC_PIECE)
    return {
      on: this.wanted,
      hearing,
      speakersMs: Math.round((this.trace?.latencySec() ?? 0) * 1000),
      screenMs,
      spanSec: this.scope.spanSec,
      piece,
      pictures: this.shown().map((where) => {
        const afterPiece = line(where, SYNC_PIECE)
        return {
          where,
          ...line(where),
          afterPiece,
          seen:
            piece.behindMs === null || afterPiece.behindMs === null
              ? NO_LINE
              : { behindMs: piece.behindMs + afterPiece.behindMs + screenMs, sure: piece.sure && afterPiece.sure },
          paintedPerSecond: Math.round(this.scope.rate(paintsOf(where), at)),
          longestMs: Math.round(this.scope.longest(paintsOf(where), at) * 1000),
        }
      }),
    }
  }
}

/** A line's timing in words: "40 ms after the sound", "with the sound", or why there is none. `what` is what it is held against. */
export function syncWords(line: SyncLine, hearing: boolean, what = 'the sound'): string {
  if (!hearing) return 'not measured'
  if (line.behindMs === null) return 'nothing came in yet'
  const ms = Math.abs(line.behindMs)
  const words = ms < 15 ? `with ${what}` : `${ms} ms ${line.behindMs > 0 ? 'after' : 'before'} ${what}`
  return line.sure ? words : `${words}, not sure`
}
