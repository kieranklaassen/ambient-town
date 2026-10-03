// Draws a `PushScreen` on Push's display: 960 × 160, eight columns of 120
// under the eight encoders, on the app's 20-pixel module. The top row labels
// the buttons above the display, the bottom row the ones below, and each
// column between them shows what its encoder turns. Everything is drawn with
// rectangles and text on a plain 2D context, so it runs on a canvas in the
// page and, in a test, on anything that records the calls.

import { PUSH_DISPLAY_HEIGHT, PUSH_DISPLAY_WIDTH } from '@kieranklaassen/live-mix'

import { PUSH_SCREEN_COLORS as C } from './colors'
import { PUSH_SCREEN_COLUMNS, type PushScreen, type PushScreenButton, type PushScreenCell } from './model'

/** The slice of `CanvasRenderingContext2D` the drawing uses. */
export type PushCanvas = Pick<
  CanvasRenderingContext2D,
  'fillStyle' | 'font' | 'textAlign' | 'textBaseline' | 'fillRect' | 'fillText' | 'measureText'
>

/** The app's face, as the page loads it; the system's where it has not arrived. */
export const PUSH_SCREEN_FONT = '"Jost Variable", "Jost", "Futura", system-ui, sans-serif'

const COLUMN = PUSH_DISPLAY_WIDTH / PUSH_SCREEN_COLUMNS
const ROW = 20
const PAD = 8
const TITLE_Y = 31
const CELLS_TOP = 42
const LABEL_Y = 55
const VALUE_Y = 80
const BAR_Y = 100
const BAR_HEIGHT = 6
const PROGRESS_Y = 126
const BOTTOM_TOP = PUSH_DISPLAY_HEIGHT - ROW

function font(size: number): string {
  return `${size}px ${PUSH_SCREEN_FONT}`
}

/** The text cut to a width, with an ellipsis where it was cut. */
export function fitText(context: Pick<PushCanvas, 'measureText'>, text: string, width: number): string {
  if (context.measureText(text).width <= width) return text
  let cut = text
  while (cut.length > 1 && context.measureText(`${cut}…`).width > width) cut = cut.slice(0, -1)
  return `${cut.trimEnd()}…`
}

function drawButton(context: PushCanvas, button: PushScreenButton | null, column: number, y: number): void {
  if (!button) return
  const x = column * COLUMN
  if (button.on) {
    context.fillStyle = button.color ?? C.accent
    context.fillRect(x + 1, y + 1, COLUMN - 2, ROW - 2)
  } else if (button.color) {
    // A sound's own colour, as a mark before its name.
    context.fillStyle = button.color
    context.fillRect(x + PAD, y + 7, 6, 6)
  }
  const inset = !button.on && button.color ? PAD + 10 : PAD
  context.font = font(12)
  context.textAlign = 'left'
  context.textBaseline = 'middle'
  context.fillStyle = button.on ? C.border : C.muted
  context.fillText(fitText(context, button.label, COLUMN - inset - PAD), x + inset, y + ROW / 2 + 1)
}

/** A name over as many lines as it needs, up to `most`, broken at spaces; the last line is cut where it runs out. */
export function wrapText(
  context: Pick<PushCanvas, 'measureText'>,
  text: string,
  width: number,
  most: number,
): string[] {
  const lines: string[] = []
  let line = ''
  const words = text.split(/\s+/).filter(Boolean)
  words.forEach((word, index) => {
    const tried = line === '' ? word : `${line} ${word}`
    if (line === '' || context.measureText(tried).width <= width) {
      line = tried
      return
    }
    if (lines.length === most - 1) {
      // No line left for the rest: it goes on this one, to be cut.
      line = [line, ...words.slice(index)].join(' ')
      return
    }
    lines.push(line)
    line = word
  })
  if (line !== '') lines.push(line)
  // Everything after the last line was folded into it above; only that line can be too long.
  return lines.slice(0, most).map((entry) => fitText(context, entry, width))
}

const ROW_LINE = 16
const ROW_TOP = 74

/** A row of a list: what it is in small letters, and its name over up to three lines. */
function drawRow(context: PushCanvas, cell: PushScreenCell, column: number): void {
  const x = column * COLUMN
  const width = COLUMN - PAD * 2
  if (cell.picked) {
    // The cursor: the whole cell lifted, and a mark down its left edge.
    context.fillStyle = C.panel
    context.fillRect(x + 1, CELLS_TOP, COLUMN - 1, PROGRESS_Y - CELLS_TOP - PAD)
    context.fillStyle = cell.color ?? C.accent
    context.fillRect(x + 1, CELLS_TOP, 3, PROGRESS_Y - CELLS_TOP - PAD)
  } else if (cell.color) {
    context.fillStyle = cell.color
    context.fillRect(x + PAD, LABEL_Y - 3, 6, 6)
  }
  context.textAlign = 'left'
  context.textBaseline = 'middle'
  context.font = font(11)
  context.fillStyle = cell.touched ? C.text : C.dim
  const inset = !cell.picked && cell.color ? 10 : 0
  context.fillText(fitText(context, cell.label, width - inset), x + PAD + inset, LABEL_Y)
  context.font = font(14)
  context.fillStyle = cell.picked ? C.text : C.muted
  wrapText(context, cell.value, width, 3).forEach((line, index) => {
    context.fillText(line, x + PAD, ROW_TOP + index * ROW_LINE)
  })
}

function drawCell(context: PushCanvas, cell: PushScreenCell | null, column: number): void {
  if (!cell) return
  if (cell.row) {
    drawRow(context, cell, column)
    return
  }
  const x = column * COLUMN
  const width = COLUMN - PAD * 2
  context.textAlign = 'left'
  context.textBaseline = 'middle'
  context.font = font(12)
  context.fillStyle = cell.touched ? C.text : C.muted
  context.fillText(fitText(context, cell.label, width), x + PAD, LABEL_Y)
  context.font = font(22)
  context.fillStyle = cell.touched ? C.accent : C.text
  context.fillText(fitText(context, cell.value, width), x + PAD, VALUE_Y)
  if (cell.bar === null) return
  context.fillStyle = C.hairline
  context.fillRect(x + PAD, BAR_Y, width, BAR_HEIGHT)
  const from = Math.round((cell.from ?? 0) * width)
  const to = Math.round(cell.bar * width)
  context.fillStyle = cell.color ?? C.accent
  // A value at its resting point still shows where it is.
  context.fillRect(x + PAD + Math.min(from, to), BAR_Y, Math.max(2, Math.abs(to - from)), BAR_HEIGHT)
}

/** Draws the whole display. */
export function drawPushScreen(context: PushCanvas, screen: PushScreen): void {
  context.fillStyle = C.bg
  context.fillRect(0, 0, PUSH_DISPLAY_WIDTH, PUSH_DISPLAY_HEIGHT)
  // The two rows of labels sit on the panel colour, ruled off from the columns.
  context.fillStyle = C.panel
  context.fillRect(0, 0, PUSH_DISPLAY_WIDTH, ROW)
  context.fillRect(0, BOTTOM_TOP, PUSH_DISPLAY_WIDTH, ROW)
  context.fillStyle = C.border
  context.fillRect(0, ROW, PUSH_DISPLAY_WIDTH, 1)
  context.fillRect(0, BOTTOM_TOP - 1, PUSH_DISPLAY_WIDTH, 1)
  for (let column = 1; column < PUSH_SCREEN_COLUMNS; column += 1) {
    context.fillRect(column * COLUMN, 0, 1, ROW)
    context.fillRect(column * COLUMN, CELLS_TOP, 1, PROGRESS_Y - CELLS_TOP - PAD)
    context.fillRect(column * COLUMN, BOTTOM_TOP, 1, ROW)
  }

  screen.top.forEach((button, column) => drawButton(context, button, column, 0))
  screen.bottom.forEach((button, column) => drawButton(context, button, column, BOTTOM_TOP))

  context.textBaseline = 'middle'
  context.font = font(12)
  if (screen.message) {
    // What a press came to, or what one would do: the whole line, in the accent, for as long as it is said.
    context.textAlign = 'left'
    context.fillStyle = C.accent
    context.fillText(fitText(context, screen.message, PUSH_DISPLAY_WIDTH - PAD * 2), PAD, TITLE_Y)
  } else {
    context.textAlign = 'right'
    context.fillStyle = C.dim
    const status = fitText(context, screen.status, PUSH_DISPLAY_WIDTH / 2 - PAD)
    context.fillText(status, PUSH_DISPLAY_WIDTH - PAD, TITLE_Y)
    context.textAlign = 'left'
    context.fillStyle = C.text
    context.fillText(fitText(context, screen.title, PUSH_DISPLAY_WIDTH / 2 - PAD * 2), PAD, TITLE_Y)
  }

  screen.cells.forEach((cell, column) => drawCell(context, cell, column))

  if (screen.note) {
    context.font = font(14)
    context.textAlign = 'center'
    context.fillStyle = C.dim
    context.fillText(screen.note, PUSH_DISPLAY_WIDTH / 2, VALUE_Y)
  }

  // Where the playhead is in the loop: a line across the whole display.
  context.fillStyle = C.hairline
  context.fillRect(0, PROGRESS_Y, PUSH_DISPLAY_WIDTH, 1)
  if (screen.progress !== null) {
    context.fillStyle = C.accent
    context.fillRect(0, PROGRESS_Y - 1, Math.round(screen.progress * PUSH_DISPLAY_WIDTH), 3)
  }
}
