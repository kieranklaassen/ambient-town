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
//   - The newest of these with anything in it is what the buffer holds.
//
// What it holds is cut into sections where the playing paused: each is a
// phrase that can be kept by itself. A pause is silence, or, on a channel
// that is played with notes, a while with no key down: an ambient sound
// rings on long after the hands have left the keys, so its sections are told
// by the notes (`breaks`). Where one section's sound still rings as the next
// begins the two overlap a moment and fade across each other, so kept
// together they play what was played. Under a running loop every section of
// the pass has its place; with the loop stopped only the newest has one, at
// the playhead. What has been kept already is on the field and no longer in
// the buffer: it is left out, and what sounds on after it is a section of
// its own. A section is then cut into layers where a pass of the loop ends,
// the way a take is (take-session.ts), so it lands as strokes that play in
// time.

import { takeLayers, type TakeClock, type TakeLayer } from './take-session'

/** A stretch never louder than this (−60 dB) has nothing in it. */
export const KEEP_SILENCE_PEAK = 0.001
/** Silence this long ends what was ringing: what sounds after it was played anew. */
export const KEEP_GAP_SEC = 0.3
/** Silence, or no key down, for this long is a pause in the playing: what follows is the next section. */
export const KEEP_SECTION_GAP_SEC = 2
/**
 * How long a section that begins in the middle of a sound takes to fade in,
 * and how long two sections that meet in one overlap and fade across.
 */
export const KEEP_CROSS_SEC = 0.2
/** How much is kept ahead of a section's first sound, so its attack is whole. */
export const KEEP_LEAD_SEC = 0.02
/** How much is kept after a section's last sound, where it is already below hearing. */
export const KEEP_TAIL_SEC = 0.05

/** How loud a run of captured frames got: its highest sample, either side. */
export interface LevelBlock {
  startFrame: number
  frames: number
  peak: number
}

/**
 * Where a running transport was pinned to the audio clock, and how fast the
 * timeline ran from there.
 */
export interface KeepPin {
  /** The first capture frame played under this pin. */
  fromFrame: number
  /** Audio-clock time of the pin. */
  contextTime: number
  /** Timeline position at that moment. */
  positionSec: number
  /** Timeline seconds per second of the audio clock. */
  rate: number
  loop: TakeClock['loop']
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
  /**
   * Running, every pin of the stretch, the one it started on first: a change
   * of speed or of the loop pins the transport again where the playhead
   * already is, without starting or moving it. Left out when the stretch ran
   * at the clock's own speed from `clock` throughout.
   */
  pins?: readonly KeepPin[]
}

/**
 * The clock that places a section of a running stretch which begins on
 * capture frame `frame`: its first frame where the playhead was as it was
 * played, by the pin in force then, and the rest of it on from there at the
 * clock's own speed, which is how its stroke will play.
 */
export function sectionClock(
  segment: KeepSegment,
  frame: number,
  sampleRate: number,
  latencySec = 0,
): TakeClock {
  const pins = segment.pins
  if (!pins || pins.length === 0) return segment.clock
  let pin = pins[0]!
  for (const later of pins) {
    if (later.fromFrame > frame) break
    pin = later
  }
  const contextTime = frame / sampleRate - latencySec
  let positionSec = pin.positionSec + (contextTime - pin.contextTime) * pin.rate
  const { enabled, lengthSec } = pin.loop
  if (enabled && Number.isFinite(lengthSec) && lengthSec > 0) {
    positionSec = ((positionSec % lengthSec) + lengthSec) % lengthSec
  }
  // It lands on the timeline as it is now.
  return { contextTime, positionSec, loop: segment.clock.loop }
}

/** A section of what was played: a run of capture frames and the clock that places them. */
export interface KeepPhrase {
  fromFrame: number
  /** One past the section's last frame. */
  toFrame: number
  clock: TakeClock
  /** It begins in the middle of a sound: the buffer, the transport, or another section's sound runs into it. */
  cutIn: boolean
  /** It begins in the middle of the section before it, which fades across into it. */
  crossIn: boolean
  /** It ends in the middle of a sound, because the playhead was moved there. */
  cutOut: boolean
  /** It ends in the middle of a sound because the next section begins there: it fades across into that. */
  crossOut: boolean
  /** It runs to the end of the window and had not died away there: more of it may come. */
  ringing: boolean
}

/** A run of capture frames, `to` one past the last. */
export interface FrameRange {
  from: number
  to: number
}

export interface KeepPlanOptions {
  sampleRate: number
  /** The round trip the capture is moved earlier by: 0 for sound made in the graph. */
  latencySec?: number
  silencePeak?: number
  gapSec?: number
  sectionGapSec?: number
  /** What has been kept already: no section holds any of it. */
  taken?: readonly FrameRange[]
  /**
   * Frames where the playing began anew after a pause, in order: a note
   * struck when no key had been down for a while. A section ends on each
   * and the next begins a crossfade ahead of it.
   */
  breaks?: readonly number[]
  /**
   * The first frame in `from`…`to` that sounds, read off the audio itself, or
   * null when none does. With it a section begins on its first sound to the
   * frame; left out, where its first sounding block begins.
   */
  onset?: (from: number, to: number) => number | null
}

/** A stretch that sounds: `firstEnd` is where the block its first sound is in ends. */
export interface SoundingRun {
  first: number
  firstEnd: number
  /** One past the last frame that sounds. */
  last: number
}

/**
 * The stretches of `from`…`to` that sound, as fine as the blocks are, split
 * wherever silence lasts `gapFrames` or more.
 */
export function soundingRuns(
  blocks: readonly LevelBlock[],
  from: number,
  to: number,
  gapFrames: number,
  silencePeak: number = KEEP_SILENCE_PEAK,
): SoundingRun[] {
  const runs: SoundingRun[] = []
  for (const block of blocks) {
    if (block.peak < silencePeak) continue
    const begin = Math.max(from, block.startFrame)
    const end = Math.min(to, block.startFrame + block.frames)
    if (end <= begin) continue
    const run = runs[runs.length - 1]
    if (run && begin - run.last < gapFrames) run.last = end
    else runs.push({ first: begin, firstEnd: end, last: end })
  }
  return runs
}

/** The first and one past the last frame in `from`…`to` that sounds, or null when none does. */
export function soundingSpan(
  blocks: readonly LevelBlock[],
  from: number,
  to: number,
  silencePeak: number = KEEP_SILENCE_PEAK,
): SoundingRun | null {
  return soundingRuns(blocks, from, to, Infinity, silencePeak)[0] ?? null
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

/** What is left of `from`…`to` with the `taken` ranges out of it, in order. */
export function untaken(from: number, to: number, taken: readonly FrameRange[]): FrameRange[] {
  const left: FrameRange[] = []
  let at = from
  for (const range of [...taken].sort((a, b) => a.from - b.from)) {
    if (range.to <= at) continue
    if (range.from >= to) break
    if (range.from > at) left.push({ from: at, to: range.from })
    at = range.to
  }
  if (at < to) left.push({ from: at, to })
  return left
}

/**
 * The sections in capture frames `fromFrame` up to `toFrame`, oldest first:
 * what was played in the newest stretch of the transport that has anything
 * in it, cut where the playing paused. Empty when the window is silent.
 * `blocks` say how loud the capture got, in any block size.
 */
export function planSections(
  blocks: readonly LevelBlock[],
  segments: readonly KeepSegment[],
  fromFrame: number,
  toFrame: number,
  options: KeepPlanOptions,
): KeepPhrase[] {
  const { sampleRate } = options
  const latencySec = options.latencySec ?? 0
  const silencePeak = options.silencePeak ?? KEEP_SILENCE_PEAK
  const taken = options.taken ?? []
  const gapFrames = Math.max(1, Math.round((options.gapSec ?? KEEP_GAP_SEC) * sampleRate))
  const sectionGap = Math.max(
    gapFrames,
    Math.round((options.sectionGapSec ?? KEEP_SECTION_GAP_SEC) * sampleRate),
  )
  const lead = Math.round(KEEP_LEAD_SEC * sampleRate)
  const tail = Math.round(KEEP_TAIL_SEC * sampleRate)
  const cross = Math.round(KEEP_CROSS_SEC * sampleRate)
  const breaks = options.breaks ?? []
  /**
   * The breaks that cut a section running from `from` to `to` in two: not
   * the note it begins with, and with room for the crossfade either side.
   */
  const breaksIn = (from: number, to: number) => {
    const inside: number[] = []
    for (const frame of breaks) {
      const after = inside[inside.length - 1] ?? from
      if (frame - cross > after + cross && frame < to) inside.push(frame)
    }
    return inside
  }

  /**
   * Whether sound still rang as the playing began anew at `frame`: null when
   * it did, else the frame the sound before it died on.
   */
  const ringsInto = (from: number, frame: number): number | null => {
    // The block the new note is struck in is loud with that note: only what came before it tells.
    let edge = frame
    for (const block of blocks) {
      if (block.startFrame < frame && block.startFrame + block.frames > frame) edge = Math.min(edge, block.startFrame)
    }
    const before = soundingRuns(blocks, from, edge, Infinity, silencePeak)[0]
    if (!before) return from
    return frame - before.last < gapFrames ? null : before.last
  }

  const spans: Span[] = []
  segments.forEach((segment, index) => {
    const from = Math.max(fromFrame, segment.fromFrame)
    const to = Math.min(toFrame, segments[index + 1]?.fromFrame ?? toFrame)
    if (to > from) spans.push({ segment, from, to })
  })

  const sounds = (from: number, to: number) => soundingSpan(blocks, from, to, silencePeak)
  /** Whether `span` was still sounding where it ends. */
  const ringingAt = (span: Span) => sounds(Math.max(span.from, span.to - gapFrames), span.to) !== null
  /** A section's first sound, to the frame where the audio can be asked. */
  const onsetOf = (run: SoundingRun) => options.onset?.(run.first, run.firstEnd) ?? run.first

  for (let index = spans.length - 1; index >= 0; index -= 1) {
    const span = spans[index]!
    const before = spans[index - 1]
    const after = spans[index + 1]

    if (span.segment.running) {
      if (!sounds(span.from, span.to)) continue
      // A start or a jump of the playhead ends it there. What rings on past
      // a stop is still this stretch's, until it has died away.
      const moved = after?.segment.running === true
      let end = span.to
      if (after && !moved && ringingAt(span)) {
        end = ringsUntil(blocks, after.from, after.to, gapFrames, silencePeak)
      }
      const runs = untaken(span.from, end, taken).flatMap((piece) =>
        soundingRuns(blocks, piece.from, piece.to, sectionGap, silencePeak).map((run) => ({ run, piece })),
      )
      // All of it has been kept: what came before it under another clock is not brought back.
      return runs.flatMap(({ run, piece }, at) => {
        const newest = at === runs.length - 1
        const first = onsetOf(run)
        const from = Math.max(piece.from, first - lead)
        const cutOut = newest && moved && span.to - run.last < gapFrames
        // A section does not run on into one that was kept.
        const limit = piece.to < end ? piece.to : toFrame
        const to = cutOut ? span.to : Math.min(limit, Math.max(run.last + tail, from + 1))
        // It sounds right up to a section that was kept: that one took it from there.
        const meets = !cutOut && piece.to < end && run.last >= piece.to
        const midSound = first - piece.from < lead
        // Where the playing began anew inside it, and whether the sound before still rang there.
        const joins = breaksIn(from, run.last).map((frame) => ({ frame, rings: ringsInto(from, frame) }))
        return [null, ...joins].map((join, part) => {
          const next = joins[part]
          // A crossfade ahead of the note it begins with, or a lead ahead when that came out of silence.
          const sectionFrom = !join ? from : join.rings === null ? join.frame - cross : join.frame - lead
          return {
            fromFrame: sectionFrom,
            // Up to the note the next one begins with, or to where its own sound died before that.
            toFrame: !next ? to : next.rings === null ? next.frame : next.rings + tail,
            clock: sectionClock(span.segment, sectionFrom, sampleRate, latencySec),
            // The buffer, the transport, a kept section or the one before starts in the middle of its sound.
            cutIn: join ? join.rings === null : midSound,
            crossIn: join ? join.rings === null : midSound && piece.from > span.from,
            cutOut: !next && cutOut,
            crossOut: next ? next.rings === null : meets,
            ringing: !next && newest && !moved && end === toFrame && toFrame - run.last < gapFrames,
          }
        })
      })
    }

    // Stopped: what a running transport left ringing is not this stretch's.
    let ownFrom = span.from
    let cut = ownFrom === fromFrame
    if (before?.segment.running && ringingAt(before)) {
      ownFrom = ringsUntil(blocks, span.from, span.to, gapFrames, silencePeak)
      cut = false
    }
    // Nor is what has been kept, or anything before it: that was laid at the playhead.
    let afterKept = false
    for (const range of taken) {
      if (range.from < span.to && range.to > ownFrom) {
        ownFrom = range.to
        afterKept = true
      }
    }
    // With no clock running only the newest section has a place: the playhead.
    const runs = soundingRuns(blocks, ownFrom, span.to, sectionGap, silencePeak)
    const run = runs[runs.length - 1]
    if (!run) {
      // Its newest was kept: an older stretch is not put under the playhead in its place.
      if (taken.some((range) => range.from < span.to && range.to > span.from)) return []
      continue
    }
    const first = onsetOf(run)
    // The playing that began last is the newest section, whatever still rang under it.
    const own = Math.max(ownFrom, first - lead)
    const anew = breaksIn(own, run.last).pop()
    const rang = anew !== undefined && ringsInto(own, anew) === null
    const from = anew === undefined ? own : rang ? anew - cross : anew - lead
    return [
      {
        fromFrame: from,
        toFrame: Math.min(toFrame, Math.max(run.last + tail, from + 1)),
        // Its first frame is played where the playhead stood.
        clock: {
          contextTime: from / sampleRate - latencySec,
          positionSec: span.segment.clock.positionSec,
          loop: span.segment.clock.loop,
        },
        cutIn: anew !== undefined ? rang : (cut || afterKept) && runs.length === 1 && first - ownFrom < lead,
        crossIn: anew !== undefined ? rang : afterKept && runs.length === 1 && first - ownFrom < lead,
        cutOut: false,
        crossOut: false,
        ringing: span.to === toFrame && toFrame - run.last < gapFrames,
      },
    ]
  }
  return []
}

/** The layers a section makes: one, or two where it runs past the end of the loop. */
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
