import type { Ear } from './mix'

/**
 * The radio's field: what is heard, painted as the instrument paints. The field moves under
 * a playhead that stands still. At the playhead the sound lays down a stroke for each part
 * of its spectrum that sounds, low at the foot and high at the top, as thick as that part is
 * loud, and the stroke is carried off to the left with the seconds: a held tone is a long
 * stroke, a swell is one that thickens and thins. Where one piece gave way to the next a
 * line stands with the piece's title, as a marker does on the instrument's own field.
 *
 * It is drawn on a canvas by frame, outside React. The strokes are kept on a tape, a canvas
 * of its own that is moved along a pixel at a time and painted one new column a time, so a
 * frame costs one picture drawn and a few lines.
 */

/** How many parts the spectrum is painted in: the rows of the field. */
export const ROWS = 16
const LOWEST_HZ = 40
const HIGHEST_HZ = 12_000
/** How fast the field moves. Its lines stand this many seconds apart. */
export const PX_PER_SECOND = 10
const GRID_SECONDS = 8
/** Where the playhead stands, as a part of the field's width. */
const HEAD_AT = 0.72
/** Sound has less in it the higher it goes. Each octave is lifted by this much, so the high rows are painted too. */
const TILT_DB = 4
/** A row is painted from this far under the loudest row, and is at its thickest level with it. */
const RANGE_DB = 36
/** The loudest row is taken to be no quieter than this, so that near silence paints next to nothing. */
const QUIETEST_TOP_DB = -45
/** How fast the measure of the loudest row comes down once the sound does, in decibels a second. */
const TOP_FALL_DB = 1.5
/** How long a row takes to follow its level, in seconds: strokes swell, they do not flicker. */
const FOLLOW_SECONDS = 0.5
/** Under this level a row lays down nothing. */
const INK_FROM = 0.3
/** A stroke's height as a part of its row's: at its thinnest and at its thickest. */
const THIN = 0.14
const THICK = 0.74
/** A frame that comes this late was not drawn for a while: the tab was away. What it missed is left unpainted. */
const AWAY_SECONDS = 1
/** How many columns of ink are remembered, to paint the tape anew when the field changes size. */
const REMEMBERED = 4096
/** A screen with more pixels than this to a point is painted as if it had this many. */
const SHARPEST = 2
/** The theme's brushes, from the lowest rows to the highest. */
const BRUSHES = [1, 2, 4, 3, 5]
/** How wide the wet tip of a stroke is under the playhead, in points. */
const TIP = 3
/** The room over the rows, for the markers' words, and under them, in points. */
const OVER = 28
const UNDER = 12

/** A row's part of the spectrum: its bins, from the first up to and not including the last. */
export type Row = [from: number, to: number]

/** The rows, lowest first: equal steps of pitch from the lowest frequency painted to the highest, a bin each at least. */
export function rowsOf(bins: number, nyquist: number, rows = ROWS): Row[] {
  const bin = (hz: number) => (hz / nyquist) * bins
  const step = Math.log(HIGHEST_HZ / LOWEST_HZ) / rows
  let from = Math.max(1, Math.floor(bin(LOWEST_HZ)))
  return Array.from({ length: rows }, (_, row) => {
    const to = Math.min(bins, Math.max(from + 1, Math.round(bin(LOWEST_HZ * Math.exp(step * (row + 1))))))
    const part: Row = [Math.min(from, bins - 1), to]
    from = to
    return part
  })
}

/** What is kept from one reading of the sound to the next. */
export interface Hearing {
  /** The loudest row of late, in decibels. */
  top: number
  /** Each row's level, 0 to 1, as it follows the sound. */
  levels: Float32Array
}

export function hearing(rows = ROWS): Hearing {
  return { top: QUIETEST_TOP_DB, levels: new Float32Array(rows) }
}

/**
 * Reads the spectrum into each row's level, `seconds` after the reading before it. A row is
 * as loud as its loudest bin, lifted by the tilt, and its level is where that stands between
 * the loudest row of late and the range under it: the field follows how loud a piece is
 * overall, so a quiet piece is painted as fully as a loud one once it has played a while.
 */
export function listen(spectrum: Uint8Array, ear: Pick<Ear, 'floorDb' | 'ceilingDb'>, rows: Row[], heard: Hearing, seconds: number) {
  const span = ear.ceilingDb - ear.floorDb
  let loudest = -Infinity
  const loud = rows.map(([from, to], row) => {
    let most = 0
    for (let bin = from; bin < to; bin += 1) most = Math.max(most, spectrum[bin])
    if (most === 0) return -Infinity
    const db = ear.floorDb + (most / 255) * span + TILT_DB * ((row * Math.log2(HIGHEST_HZ / LOWEST_HZ)) / rows.length)
    loudest = Math.max(loudest, db)
    return db
  })

  heard.top = Math.max(QUIETEST_TOP_DB, loudest, heard.top - TOP_FALL_DB * seconds)
  const follow = 1 - Math.exp(-seconds / FOLLOW_SECONDS)
  loud.forEach((db, row) => {
    const level = Math.min(Math.max((db - (heard.top - RANGE_DB)) / RANGE_DB, 0), 1)
    heard.levels[row] += (level - heard.levels[row]) * follow
  })
}

/** How much a row lays down at a level, 0 to 1: nothing under the threshold, and from there eased in and out. */
export function ink(level: number): number {
  const part = Math.min(Math.max((level - INK_FROM) / (1 - INK_FROM), 0), 1)
  return part * part * (3 - 2 * part)
}

/** A line across the field's time with words at its head: where a piece began, or where the next one will. */
export interface Mark {
  text: string
  /** Seconds from now: behind the playhead where it is less than nothing, ahead of it otherwise. */
  inSeconds: number
}

export type Field = ReturnType<typeof createField>

export function createField(canvas: HTMLCanvasElement, ear: Ear) {
  const context = canvas.getContext('2d')
  const tape = document.createElement('canvas')
  const strokes = tape.getContext('2d')
  /** Every column's ink, a number a row, by the column's count from the start. */
  const remembered = new Float32Array(REMEMBERED * ROWS)
  const heard = hearing()
  const spectrum = new Uint8Array(ear.bins)
  let rows = rowsOf(ear.bins, ear.nyquist)
  let nyquist = ear.nyquist

  /** How many of the canvas's pixels a point is, and the field's size in them. */
  let scale = 1
  let width = 0
  let height = 0
  /** The seconds the field has moved: it moves while the radio sounds. */
  let moved = 0
  /** How many columns have been painted. */
  let painted = 0
  /** When the last frame was, by the clock a frame is handed. */
  let last: number | null = null
  /** Where each piece began, in the field's own seconds. */
  const began: { at: number; text: string }[] = []
  let colours = palette()

  function palette() {
    const read = getComputedStyle(canvas)
    const colour = (name: string, or: string) => read.getPropertyValue(name).trim() || or
    return {
      ground: colour('--lm-sunken', '#1e2220'),
      line: colour('--lm-grid-line-strong', '#3a423e'),
      head: colour('--lm-playhead', '#f0f4f2'),
      mark: colour('--lm-hairline', '#4a524e'),
      words: colour('--lm-muted', '#a2aca7'),
      dim: colour('--lm-dim', '#7d8782'),
      // A brush a region of pitch, as the instrument has a brush a sound, and each brush's own ink for its tip.
      brushes: BRUSHES.map((brush) => colour(`--lm-brush-${brush}`, '#5fb3a6')),
      inks: BRUSHES.map((brush) => colour(`--lm-brush-ink-${brush}`, '#b4ece2')),
      face: read.fontFamily || 'sans-serif',
    }
  }

  const columnsASecond = () => PX_PER_SECOND * scale
  const head = () => Math.round(width * HEAD_AT)
  const rowHeight = () => (height - (OVER + UNDER) * scale) / ROWS
  /** The middle of a row, counted from the lowest. */
  const middle = (row: number) => OVER * scale + (ROWS - row - 0.5) * rowHeight()

  const brush = (row: number) => Math.floor((row * BRUSHES.length) / ROWS)
  /** How tall a stroke is where its row lays down this much. */
  const thick = (wet: number) => rowHeight() * (THIN + (THICK - THIN) * wet)

  /** Paints one column of the tape from its ink. */
  function lay(x: number, column: number) {
    if (!strokes) return
    for (let row = 0; row < ROWS; row += 1) {
      const wet = remembered[(column % REMEMBERED) * ROWS + row]
      if (wet <= 0) continue
      strokes.globalAlpha = 0.7 + 0.3 * wet
      strokes.fillStyle = colours.brushes[brush(row)]
      strokes.fillRect(x, middle(row) - thick(wet) / 2, 1, thick(wet))
    }
    strokes.globalAlpha = 1
  }

  /** The wet tip of each stroke that is being laid down, under the playhead: what the sound is doing this frame. */
  function tips() {
    if (!context) return
    for (let row = 0; row < ROWS; row += 1) {
      const wet = ink(heard.levels[row])
      if (wet <= 0) continue
      context.fillStyle = colours.inks[brush(row)]
      context.fillRect(head() - (TIP - 1) * scale, middle(row) - thick(wet) / 2, TIP * scale, thick(wet))
    }
  }

  /** The tape as wide as the field is from its left edge to the playhead, painted anew from what is remembered. */
  function retape() {
    tape.width = Math.max(1, head() + 2)
    tape.height = Math.max(1, height)
    const from = Math.max(0, painted - Math.min(tape.width, REMEMBERED))
    for (let column = from; column < painted; column += 1) lay(tape.width - (painted - column), column)
  }

  /** Moves the tape along by the columns that have gone by, and paints each. `wet` is false for ones nobody heard. */
  function advance(wet: boolean) {
    if (!strokes) return
    const due = Math.floor(moved * columnsASecond())
    if (due - painted > tape.width) {
      strokes.clearRect(0, 0, tape.width, tape.height)
      for (let column = Math.max(painted, due - REMEMBERED); column < due - tape.width; column += 1) forget(column)
      painted = due - tape.width
    }
    const by = due - painted
    if (by <= 0) return
    strokes.globalCompositeOperation = 'copy'
    strokes.drawImage(tape, -by, 0)
    strokes.globalCompositeOperation = 'source-over'
    for (let column = painted; column < due; column += 1) {
      forget(column)
      if (wet) for (let row = 0; row < ROWS; row += 1) remembered[(column % REMEMBERED) * ROWS + row] = ink(heard.levels[row])
      lay(tape.width - (due - column), column)
    }
    painted = due
  }

  function forget(column: number) {
    remembered.fill(0, (column % REMEMBERED) * ROWS, (column % REMEMBERED) * ROWS + ROWS)
  }

  function line(x: number, colour: string, wide: number, dashed = false) {
    if (!context || x < -wide || x > width + wide) return
    context.strokeStyle = colour
    context.lineWidth = wide
    context.setLineDash(dashed ? [3 * scale, 4 * scale] : [])
    context.beginPath()
    context.moveTo(x, 0)
    context.lineTo(x, height)
    context.stroke()
  }

  function words(text: string, x: number, colour: string) {
    if (!context || x > width) return
    context.font = `${10.5 * scale}px ${colours.face}`
    context.fillStyle = colour
    context.textBaseline = 'middle'
    if ('letterSpacing' in context) context.letterSpacing = `${1.3 * scale}px`
    context.fillText(text.toUpperCase(), x + 7 * scale, (OVER * scale) / 2)
  }

  function draw(coming: Mark | null, sounding = false) {
    if (!context || width === 0 || height === 0) return
    const columns = moved * columnsASecond()
    const at = (seconds: number) => head() + seconds * columnsASecond()

    context.fillStyle = colours.ground
    context.fillRect(0, 0, width, height)

    // The field's lines, which move with it, behind the playhead and ahead of it.
    const first = Math.ceil((moved - head() / columnsASecond()) / GRID_SECONDS)
    for (let count = first; at(count * GRID_SECONDS - moved) <= width; count += 1) {
      line(Math.round(at(count * GRID_SECONDS - moved)) + 0.5, colours.line, 1)
    }

    // The newest column ends where the playhead is, less the part of a column that has gone by since.
    context.drawImage(tape, head() - (columns - painted) - tape.width, 0)

    began.forEach((mark, nth) => {
      const x = Math.round(at(mark.at - moved)) + 0.5
      line(x, colours.mark, scale)
      words(mark.text, x, nth === began.length - 1 ? colours.words : colours.dim)
    })
    if (coming && coming.inSeconds > 0) {
      const x = Math.round(at(coming.inSeconds)) + 0.5
      line(x, colours.mark, scale, true)
      words(coming.text, x, colours.dim)
    }

    // The playhead comes with the first sound: before it there are only the field's lines.
    if (moved > 0) line(head() + 0.5 * scale, colours.head, 1.5 * scale)
    if (sounding) tips()
  }

  return {
    /** Takes the canvas's size as the page laid it out. Called when that changes. */
    resize() {
      scale = Math.min(window.devicePixelRatio || 1, SHARPEST)
      width = Math.round(canvas.clientWidth * scale)
      height = Math.round(canvas.clientHeight * scale)
      canvas.width = width
      canvas.height = height
      colours = palette()
      retape()
      draw(null)
    },

    /** A piece began to sound now: a line is put down under the playhead with these words. */
    mark(text: string) {
      began.push({ at: moved, text })
      // Enough to fill the widest field many times over.
      if (began.length > 24) began.shift()
    },

    /**
     * Draws a frame. `clock` is the time in milliseconds a frame is given. While `sounding`
     * the field moves and is painted from what the ear hears. `coming` is the next piece on
     * its way to the playhead.
     */
    frame(clock: number, sounding: boolean, coming: Mark | null) {
      const seconds = last === null ? 0 : Math.max(0, (clock - last) / 1000)
      last = clock
      if (sounding && seconds > 0) {
        // The audio context names its rate once it runs, which it does not before a press.
        if (ear.nyquist !== nyquist) {
          nyquist = ear.nyquist
          rows = rowsOf(ear.bins, nyquist)
        }
        const here = seconds < AWAY_SECONDS && ear.spectrum(spectrum)
        if (here) listen(spectrum, ear, rows, heard, seconds)
        moved += seconds
        advance(here)
      }
      draw(coming, sounding)
    },
  }
}
