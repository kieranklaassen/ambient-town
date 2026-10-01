// Where recorded audio belongs on the timeline. Pure: no Web Audio calls.
//
// The recorder hands over frames numbered on the audio clock. What was played
// into a frame was played a little earlier than the frame arrived, and in time
// with sound that had left the graph a little before it was heard: together,
// the round trip. So a frame captured at clock time `c` belongs at the
// timeline position the transport had at `c − latency`.
//
// A recording that runs past the end of the loop is cut there: every pass of
// the loop is its own layer, starting where the pass did, so each can be laid
// on the field as a stroke of its own and the next pass is played over it.

/** The transport as it stood when the recording began: one pin on the audio clock, and the loop. */
export interface TakeClock {
  /** Audio-clock time of the pin. */
  contextTime: number
  /** Timeline position at that moment. */
  positionSec: number
  loop: { enabled: boolean; lengthSec: number }
}

function loops(clock: TakeClock): boolean {
  return clock.loop.enabled && Number.isFinite(clock.loop.lengthSec) && clock.loop.lengthSec > 0
}

/**
 * Timeline seconds, counted on from the pin without wrapping, of what was
 * played into capture frame `frame`.
 */
export function performedSec(
  frame: number,
  sampleRate: number,
  clock: TakeClock,
  latencySec: number,
): number {
  return clock.positionSec + (frame / sampleRate - latencySec - clock.contextTime)
}

/** The capture frame that holds what is played at unwrapped timeline second `sec`. */
export function frameAt(
  sec: number,
  sampleRate: number,
  clock: TakeClock,
  latencySec: number,
): number {
  return Math.round(
    (clock.contextTime + (sec - clock.positionSec) + latencySec) * sampleRate,
  )
}

/** One pass of the loop's worth of a recording. */
export interface TakeLayer {
  /** Which pass of the loop since the pin, from 0. */
  pass: number
  fromFrame: number
  /** One past the layer's last frame. */
  toFrame: number
  /** Where on the timeline the layer starts. */
  startSec: number
  durationSec: number
  /** The layer runs to the end of the loop: the recording went on into the next pass. */
  wrapped: boolean
}

/** The frame the pass after `pass` begins on, or Infinity when the timeline does not loop. */
export function passEndFrame(
  pass: number,
  sampleRate: number,
  clock: TakeClock,
  latencySec: number,
): number {
  if (!loops(clock)) return Infinity
  return frameAt((pass + 1) * clock.loop.lengthSec, sampleRate, clock, latencySec)
}

/** The frame a loop that is off ends on: nothing is played past it. */
function timelineEndFrame(sampleRate: number, clock: TakeClock, latencySec: number): number {
  if (loops(clock) || !Number.isFinite(clock.loop.lengthSec)) return Infinity
  return frameAt(clock.loop.lengthSec, sampleRate, clock, latencySec)
}

/**
 * The first frame of a recording that belongs on the timeline: frames from
 * before the pin were played before the transport ran (it was started by the
 * record button) and have nowhere to go.
 */
export function firstTakeFrame(
  fromFrame: number,
  sampleRate: number,
  clock: TakeClock,
  latencySec: number,
): number {
  return Math.max(fromFrame, frameAt(clock.positionSec, sampleRate, clock, latencySec))
}

/** The pass of the loop capture frame `frame` belongs to: the last one that begins at or before it. */
export function passOf(
  frame: number,
  sampleRate: number,
  clock: TakeClock,
  latencySec: number,
): number {
  if (!loops(clock)) return 0
  const lengthSec = clock.loop.lengthSec
  const startFrame = (pass: number) => frameAt(pass * lengthSec, sampleRate, clock, latencySec)
  let pass = Math.max(
    0,
    Math.floor(performedSec(frame, sampleRate, clock, latencySec) / lengthSec),
  )
  // The estimate can sit one off where a pass begins between two frames.
  while (startFrame(pass + 1) <= frame) pass += 1
  while (pass > 0 && startFrame(pass) > frame) pass -= 1
  return pass
}

/**
 * The layers frames `fromFrame` up to `toFrame` make, in order. Layers end
 * where a pass of the loop does; with the loop off there is one, ending where
 * the timeline does at the latest.
 */
export function takeLayers(
  fromFrame: number,
  toFrame: number,
  sampleRate: number,
  clock: TakeClock,
  latencySec: number,
): TakeLayer[] {
  const last = Math.min(toFrame, timelineEndFrame(sampleRate, clock, latencySec))
  const lengthSec = loops(clock) ? clock.loop.lengthSec : 0
  const layers: TakeLayer[] = []
  let from = firstTakeFrame(fromFrame, sampleRate, clock, latencySec)
  while (from < last) {
    const pass = passOf(from, sampleRate, clock, latencySec)
    const passEnd = passEndFrame(pass, sampleRate, clock, latencySec)
    const to = Math.min(last, passEnd)
    const startSec = performedSec(from, sampleRate, clock, latencySec) - pass * lengthSec
    layers.push({
      pass,
      fromFrame: from,
      toFrame: to,
      // The frame nearest the start of a pass is that start, to the sample.
      startSec: Math.abs(startSec) < 1 / sampleRate ? 0 : Math.max(0, startSec),
      durationSec: (to - from) / sampleRate,
      wrapped: to === passEnd,
    })
    from = to
  }
  return layers
}
