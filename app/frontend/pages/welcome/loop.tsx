/**
 * The idea, drawn: a small field with a few strokes on it and a playhead that comes round.
 * It is a drawing, not the instrument. It is made of markup and one animation, so it is
 * there in the first paint and takes the colours of whichever theme the page is in.
 */

/** The drawn loop is as long as a new piece is: 32 seconds, and the playhead keeps that time. */
const LOOP_SEC = 32
/** Rows drawn, top to bottom. The field has twice as many; the drawing halves them. */
const ROWS = 12

interface Drawn {
  name: string
  brush: 1 | 2 | 3 | 4 | 5 | 6
  startSec: number
  durationSec: number
  row: number
  rows: number
  /** How much of each end is a fade, of the stroke's length. */
  fade: number
  seed: number
}

const STROKES: Drawn[] = [
  { name: 'Felt piano', brush: 6, startSec: 8.5, durationSec: 7, row: 0.25, rows: 1, fade: 0.05, seed: 11 },
  { name: 'Warm pad', brush: 2, startSec: 2, durationSec: 12, row: 1.75, rows: 1.5, fade: 0.2, seed: 23 },
  { name: 'Soft pad', brush: 3, startSec: 13.5, durationSec: 12, row: 4, rows: 1.5, fade: 0.18, seed: 37 },
  { name: 'Rain on the window', brush: 5, startSec: 0, durationSec: 9, row: 5.75, rows: 0.75, fade: 0.02, seed: 41 },
  { name: 'Bell', brush: 5, startSec: 22.5, durationSec: 3.5, row: 6.5, rows: 0.75, fade: 0.02, seed: 53 },
  { name: 'Cello drone', brush: 1, startSec: 0, durationSec: 30, row: 7.5, rows: 2.25, fade: 0.12, seed: 67 },
  { name: 'Hill wind', brush: 4, startSec: 5, durationSec: 20, row: 10.25, rows: 1.25, fade: 0.22, seed: 79 },
]

/** The stroke the drawing measures, to say what its length and its height are. */
const MEASURED = STROKES[2]

const TICKS_SEC = [0, 8, 16, 24]
const DEPTH_DB = [0, -3, -6, -9, -12]

const percent = (part: number, whole: number) => `${Math.round((part / whole) * 10000) / 100}%`

/**
 * A waveform's outline for a stroke: how full the sound is from its start to its end, as an
 * SVG path in a 100 by 100 box. It is worked out in whole numbers from the seed, so the
 * server and every browser draw the same shape and the markup the server sent still fits.
 */
export function waveform(seed: number, fade: number): string {
  const steps = 40
  let state = seed
  const next = () => {
    state = (Math.imul(state, 1103515245) + 12345) & 0x7fffffff
    return (state >> 8) % 1000
  }
  const rough = Array.from({ length: steps + 1 }, next)
  const heights = rough.map((value, at) => {
    // Evened out over its neighbours: a held sound swells and settles, it does not jitter.
    const smooth = (value + rough[Math.max(0, at - 1)] + rough[Math.min(steps, at + 1)]) / 3
    const place = at / steps
    const edge = fade > 0 ? Math.min(1, place / fade, (1 - place) / fade) : 1
    return Math.round((16 + (smooth / 1000) * 30) * edge * 10) / 10
  })
  const tenth = (value: number) => Math.round(value * 10) / 10
  const over = heights.map((height, at) => `${(at * 100) / steps} ${tenth(50 - height)}`)
  const under = heights.map((height, at) => `${(at * 100) / steps} ${tenth(50 + height)}`).reverse()
  return `M${over.join('L')}L${under.join('L')}Z`
}

function timecode(seconds: number): string {
  return `0:${String(seconds).padStart(2, '0')}`
}

export function Loop() {
  return (
    <div className="loop" role="img" aria-label="A drawing of the field: seven strokes of sound on a loop of 32 seconds, with a playhead passing over them.">
      <div className="loop-ruler" aria-hidden="true">
        {TICKS_SEC.map((seconds) => (
          <span key={seconds} style={{ left: percent(seconds, LOOP_SEC) }}>
            {timecode(seconds)}
          </span>
        ))}
      </div>
      <div className="loop-depth" aria-hidden="true">
        {DEPTH_DB.map((decibels, at) => (
          <span key={decibels} style={{ top: percent(at * 23 + 4, 100) }}>
            {decibels}
          </span>
        ))}
      </div>
      <div className="loop-field" aria-hidden="true">
        {STROKES.map((stroke) => (
          <div
            key={stroke.name}
            className={`stroke brush-${stroke.brush}`}
            style={{
              left: percent(stroke.startSec, LOOP_SEC),
              width: percent(stroke.durationSec, LOOP_SEC),
              top: percent(stroke.row, ROWS),
              height: percent(stroke.rows, ROWS),
            }}
          >
            <svg viewBox="0 0 100 100" preserveAspectRatio="none">
              <path d={waveform(stroke.seed, stroke.fade)} />
            </svg>
            <b>{stroke.name}</b>
          </div>
        ))}
        <div
          className="dim dim-length"
          style={{
            left: percent(MEASURED.startSec, LOOP_SEC),
            width: percent(MEASURED.durationSec, LOOP_SEC),
            top: percent(MEASURED.row - 0.5, ROWS),
          }}
        >
          <i>length</i>
        </div>
        <div
          className="dim dim-height"
          style={{
            left: percent(MEASURED.startSec + MEASURED.durationSec + 0.5, LOOP_SEC),
            top: percent(MEASURED.row, ROWS),
            height: percent(MEASURED.rows, ROWS),
          }}
        >
          <i>height</i>
        </div>
        <div className="dim dim-row">
          <i>near</i>
          <i>far</i>
        </div>
        <div className="loop-head" />
      </div>
    </div>
  )
}
