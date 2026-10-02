// What Keep keeps. Pure: no Web Audio calls.
//
// The keep buffer (keep-buffer.ts) always holds the last loop's length of a
// channel, and with it how loud each stretch got and what the transport was
// doing. Nothing is armed, so the choice of what was "just played" is made
// here, afterwards:
//
//   - While the loop runs, what was played lands where the playhead was as it
//     was played. Starting the transport or moving the playhead starts
//     afresh: what came before has no place under the new clock.
//   - Stopping does not. What rings on past a stop belongs to what was played
//     before it, until it has died away.
//   - With the loop stopped, what was played lands at the playhead, from its
//     first sound.
//   - The newest of these with anything in it is the phrase.
//
// A phrase is then cut into layers where a pass of the loop ends, the way a
// take is (take-session.ts), so it lands as strokes that play in time.

import { frameAt, takeLayers, type TakeClock, type TakeLayer } from './take-session'

/** A stretch never louder than this (−60 dB) has nothing in it. */
export const KEEP_SILENCE_PEAK = 0.001
/** Silence this long ends what was ringing: what sounds after it was played anew. */
export const KEEP_GAP_SEC = 0.3
/** How much is kept ahead of a phrase's first sound, so its attack is whole. */
export const KEEP_LEAD_SEC = 0.02
/** How much is kept after a phrase's last sound, where it is already below hearing. */
export const KEEP_TAIL_SEC = 0.05

/** How loud a run of captured frames got: its highest sample, either side. */
export interface LevelBlock {
  startFrame: number
  frames: number
  peak: number
}

/** A stretch of the capture through which the transport did one thing. */
export interface KeepSegment {
  /** The first capture frame of the stretch. */
  fromFrame: number
  /** The transport ran: sound lands where the playhead was. */
  running: boolean
  /**
   * Running, the transport's pin and its loop. Stopped, `positionSec` is
   * where the playhead stood and `contextTime` is not read.
   */
  clock: TakeClock
}

/** What Keep would lay down: a run of capture frames and the clock that places them. */
export interface KeepPhrase {
  fromFrame: number
  /** One past the phrase's last frame. */
  toFrame: number
  clock: TakeClock
  /** The phrase begins in the middle of a sound: the buffer, or the transport, starts there. */
  cutIn: boolean
  /** The phrase ends in the middle of a sound, because the playhead was moved there. */
  cutOut: boolean
  /** The phrase runs to the end of the window and had not died away there: more of it may come. */
  ringing: boolean
}

export interface KeepPlanOptions {
  sampleRate: number
  /** The round trip the capture is moved earlier by: 0 for sound made in the graph. */
  latencySec?: number
  silencePeak?: number
  gapSec?: number
  /**
   * The first frame in `from`…`to` that sounds, read off the audio itself, or
   * null when none does. With it a phrase begins on its first sound to the
   * frame; left out, where its first sounding block begins.
   */
  onset?: (from: number, to: number) => number | null
}

/**
 * The first and one past the last frame in `from`…`to` that sounds, as fine
 * as the blocks are, or null when none does. `firstEnd` is where the block
 * the first sound is in ends.
 */
export function soundingSpan(
  blocks: readonly LevelBlock[],
  from: number,
  to: number,
  silencePeak: number = KEEP_SILENCE_PEAK,
): { first: number; firstEnd: number; last: number } | null {
  let first = -1
  let firstEnd = -1
  let last = -1
  for (const block of blocks) {
    if (block.peak < silencePeak) continue
    const begin = Math.max(from, block.startFrame)
    const end = Math.min(to, block.startFrame + block.frames)
    if (end <= begin) continue
    if (first < 0) {
      first = begin
      firstEnd = end
    }
    last = end
  }
  return first < 0 ? null : { first, firstEnd, last }
}

/**
 * Where the sound that is ringing at `from` has died away: the start of the
 * first silence that lasts `gapFrames` or runs to `to`. `to` when it never
 * pauses that long.
 */
export function ringsUntil(
  blocks: readonly LevelBlock[],
  from: number,
  to: number,
  gapFrames: number,
  silencePeak: number = KEEP_SILENCE_PEAK,
): number {
  let quietFrom = from
  for (const block of blocks) {
    const begin = Math.max(from, block.startFrame)
    const end = Math.min(to, block.startFrame + block.frames)
    if (end <= begin) continue
    if (block.peak < silencePeak) continue
    if (begin - quietFrom >= gapFrames) return quietFrom
    quietFrom = end
  }
  return quietFrom
}

interface Span {
  segment: KeepSegment
  from: number
  to: number
}

/**
 * The phrase in capture frames `fromFrame` up to `toFrame`: the newest
 * stretch of the transport with something played in it, or null when the
 * window is silent. `blocks` say how loud the capture got, in any block size;
 * the phrase's ends are as fine as the blocks are.
 */
export function planPhrase(
  blocks: readonly LevelBlock[],
  segments: readonly KeepSegment[],
  fromFrame: number,
  toFrame: number,
  options: KeepPlanOptions,
): KeepPhrase | null {
  const { sampleRate } = options
  const latencySec = options.latencySec ?? 0
  const silencePeak = options.silencePeak ?? KEEP_SILENCE_PEAK
  const gapFrames = Math.max(1, Math.round((options.gapSec ?? KEEP_GAP_SEC) * sampleRate))
  const lead = Math.round(KEEP_LEAD_SEC * sampleRate)
  const tail = Math.round(KEEP_TAIL_SEC * sampleRate)

  const spans: Span[] = []
  segments.forEach((segment, index) => {
    const from = Math.max(fromFrame, segment.fromFrame)
    const to = Math.min(toFrame, segments[index + 1]?.fromFrame ?? toFrame)
    if (to > from) spans.push({ segment, from, to })
  })

  const sounds = (from: number, to: number) => soundingSpan(blocks, from, to, silencePeak)
  /** A phrase's first sound, to the frame where the audio can be asked. */
  const onsetOf = (own: { first: number; firstEnd: number }) =>
    options.onset?.(own.first, own.firstEnd) ?? own.first
  /** Whether `span` was still sounding where it ends. */
  const ringingAt = (span: Span) => sounds(Math.max(span.from, span.to - gapFrames), span.to) !== null

  for (let index = spans.length - 1; index >= 0; index -= 1) {
    const span = spans[index]!
    const before = spans[index - 1]
    const after = spans[index + 1]

    if (span.segment.running) {
      const own = sounds(span.from, span.to)
      if (!own) continue
      // A start or a jump of the playhead ends it there. What rings on past
      // a stop is still this phrase, until it has died away.
      const moved = after?.segment.running === true
      let end = span.to
      if (after && !moved && ringingAt(span)) {
        end = ringsUntil(blocks, after.from, after.to, gapFrames, silencePeak)
      }
      const last = sounds(span.from, end)!.last
      const first = onsetOf(own)
      const from = Math.max(span.from, first - lead)
      const cutOut = moved && ringingAt(span)
      return {
        fromFrame: from,
        toFrame: cutOut ? span.to : Math.min(toFrame, Math.max(last + tail, from + 1)),
        clock: span.segment.clock,
        cutIn: first - span.from < lead,
        cutOut,
        ringing: !moved && end === toFrame && toFrame - last < gapFrames,
      }
    }

    // Stopped: what a running transport left ringing is not this stretch's.
    let ownFrom = span.from
    if (before?.segment.running && ringingAt(before)) {
      ownFrom = ringsUntil(blocks, span.from, span.to, gapFrames, silencePeak)
    }
    const own = sounds(ownFrom, span.to)
    if (!own) continue
    const first = onsetOf(own)
    const from = Math.max(ownFrom, first - lead)
    return {
      fromFrame: from,
      toFrame: Math.min(toFrame, Math.max(own.last + tail, from + 1)),
      // The phrase's first frame is played where the playhead stood.
      clock: {
        contextTime: from / sampleRate - latencySec,
        positionSec: span.segment.clock.positionSec,
        loop: span.segment.clock.loop,
      },
      cutIn: first - ownFrom < lead && ownFrom === fromFrame,
      cutOut: false,
      ringing: span.to === toFrame && toFrame - own.last < gapFrames,
    }
  }
  return null
}

/** The layers a phrase makes: one, or two where it runs past the end of the loop. */
export function phraseLayers(phrase: KeepPhrase, options: KeepPlanOptions): TakeLayer[] {
  return takeLayers(
    phrase.fromFrame,
    phrase.toFrame,
    options.sampleRate,
    phrase.clock,
    options.latencySec ?? 0,
  )
}

/** The capture frame that holds what is played at audio-clock time `time`. */
export function captureFrame(time: number, sampleRate: number, latencySec = 0): number {
  return Math.round((time + latencySec) * sampleRate)
}

/** The capture frame a running transport's pin falls on: nothing before it has a place. */
export function pinFrame(clock: TakeClock, sampleRate: number, latencySec = 0): number {
  return frameAt(clock.positionSec, sampleRate, clock, latencySec)
}
