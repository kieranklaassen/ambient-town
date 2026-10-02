// The playhead as it is drawn.
//
// The transport's position comes off the audio clock, and the audio clock
// moves on a block at a time, a few milliseconds each. Read once a frame it
// has run a little far on one frame and not far enough on the next. Drawn
// straight, the playhead steps unevenly, and a timeline zoomed far in that
// scrolls along with it judders. This position runs on the frame's own
// clock instead and is pulled gently towards the audio clock: it keeps the
// transport's time without its grain.

/** Where the drawn playhead was, and when on the frame clock. */
export interface DrawnPlayhead {
  positionSec: number
  atMs: number
}

/** The share of its distance from the transport that the drawn playhead closes each frame. */
const PULL = 0.1
/** Further from the transport than this is no grain but a jump: a seek, the loop coming round. */
const JUMP_SEC = 0.05

/**
 * The drawn playhead for this frame, given the transport's position now and
 * last frame's drawn one. `rate` is how fast the timeline runs against the
 * clock (the tape, pushed or pulled): the drawn playhead runs on at that speed.
 */
export function drawPlayhead(
  transportSec: number,
  nowMs: number,
  before: DrawnPlayhead | null,
  rate = 1,
): DrawnPlayhead {
  if (before === null) return { positionSec: transportSec, atMs: nowMs }
  const ran = before.positionSec + ((nowMs - before.atMs) / 1000) * rate
  const apart = transportSec - ran
  if (Math.abs(apart) > JUMP_SEC) return { positionSec: transportSec, atMs: nowMs }
  return { positionSec: ran + apart * PULL, atMs: nowMs }
}
