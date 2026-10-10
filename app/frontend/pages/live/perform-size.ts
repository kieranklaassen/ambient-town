// The perform deck was drawn for a bar ten rows tall: a scene pad three
// cells, a sound's cell and a cue two, the pad for Energy and Tone a square
// of eight. A taller bar is room to play in, so there the deck's pads grow
// with the rows the bar has, by whole cells of the module, and more of them
// show before a list scrolls. This is how tall each is, from the rows alone:
// nothing here is measured from the page.

/** A cell of the module, in px. */
export const DECK_CELL_PX = 20

/** The rows the deck was drawn for. Up to here it is as it always was. */
export const PLAIN_DECK_ROWS = 10

/** Under this many cells of bar the deck's head is two rows (the stylesheet's 900px). */
const ONE_ROW_HEAD_COLS = 45

/** Under this many the blocks stand one under another (the stylesheet's 720px): there the deck keeps its sizes. */
const SIDE_BY_SIDE_COLS = 36

/**
 * The cells the scenes, the sounds and the cues ask for between them before
 * the dials have more than their least: the scenes in three columns with a
 * name on one line, the sounds in two, the cues in two, and the gaps between
 * the blocks.
 */
const OTHER_BLOCKS_COLS = 44

/** The fewest cells the dials are let have: what they have in a bar of ten rows. */
const LEAST_DIALS_COLS = 12

/** The column the knobs stand in beside the pad, in cells. */
const KNOB_COLUMN_COLS = 4

/** The row the knobs stand in under the pad, in cells. */
const KNOB_ROW_ROWS = 4

/** The most the pad is, in cells: a square of 384px is a hand's reach, and more of it is only further to go. */
const MOST_PAD = 20

/** What a knob takes over its own size, in px: its name and the air under it. */
const KNOB_LABEL_PX = 22

/** What a knob takes beside its own size, in px: the kit draws it that much wider than its dial. */
const KNOB_SIDE_PX = 12

/** The air between two knobs, in px, where they have the room: one over another, and side by side. */
const KNOB_GAP_PX = 12
const KNOB_ROW_GAP_PX = 16

/** How the deck is drawn in a bar taller than the one it was drawn for. Heights and widths in cells unless they say px. */
export interface DeckSize {
  /** The cells under the head and a block's label: what a list has before it scrolls. */
  bodyRows: number
  /** A scene pad's height. */
  scene: number
  /** The least a scene pad is wide, in px. */
  sceneColPx: number
  /** The height of a sound's cell. */
  sound: number
  /** A cue pad's height. */
  cue: number
  /** The least a cue pad is wide, in px. */
  cueColPx: number
  /** Where the three knobs stand: in a column beside the pad, or in a row under it. */
  knobs: 'beside' | 'under'
  /** The side of the square pad for Energy and Tone, with its margin, in cells. */
  pad: number
  /** The same without the margin, in px: the square itself. */
  padPx: number
  /** A knob's size in px. */
  knobPx: number
  /** The air between two knobs, in px: less where three of them are as tall, or as wide, as the pad. */
  knobGapPx: number
  /** How far in from the pad's edges the ends of its two dials are, in px: half the puck and a little air. */
  puckInsetPx: number
}

function clamp(value: number, least: number, most: number): number {
  return Math.min(most, Math.max(least, value))
}

/**
 * The deck's sizes in a bar `rows` tall and `cols` wide, both in cells, or
 * null where it is drawn as it always was: in a bar of ten rows or fewer, in
 * one too narrow for its blocks to stand side by side, and under a finger,
 * where its cells are already 40px.
 *
 * A scene pad is a quarter of the rows a list has, from three cells to six,
 * so at least four rows of scenes show; a sound's cell and a cue are a sixth
 * of them, the cell up to three cells and the cue up to four, so six rows
 * show. The pad for Energy and Tone is a square as tall as the block where
 * the bar is wide enough for that with the knobs in a column beside it;
 * where it is not, the knobs go in a row under the pad when that leaves the
 * larger square.
 */
export function deckSize(rows: number, cols: number, finger = false): DeckSize | null {
  if (finger || !(rows > PLAIN_DECK_ROWS) || !(cols >= SIDE_BY_SIDE_COLS)) return null
  const headRows = cols < ONE_ROW_HEAD_COLS ? 2 : 1
  const bodyRows = Math.floor(rows) - headRows - 1
  const scene = clamp(Math.floor(bodyRows / 4), 3, 6)
  const sound = clamp(Math.floor(bodyRows / 6), 2, 3)
  const cue = clamp(Math.floor(bodyRows / 6), 2, 4)

  const most = Math.max(LEAST_DIALS_COLS, Math.floor(cols) - OTHER_BLOCKS_COLS)
  const beside = Math.min(bodyRows, most - KNOB_COLUMN_COLS, MOST_PAD)
  const under = Math.min(bodyRows - KNOB_ROW_ROWS, most, MOST_PAD)
  const knobs = under >= beside ? 'under' : 'beside'
  const pad = knobs === 'under' ? under : beside
  // The margin around the square is 8px a side, as it is in the plain deck.
  const padPx = pad * DECK_CELL_PX - 16
  // A knob is as large as three of them have the room for: across the pad's width under it, down its height beside it.
  const knobPx = knobs === 'under' ? (pad >= 10 ? 44 : pad >= 9 ? 36 : 28) : pad >= 13 ? 44 : pad >= 10 ? 36 : 28
  return {
    bodyRows,
    scene,
    sceneColPx: scene >= 4 ? 104 : 96,
    sound,
    cue,
    cueColPx: cue >= 3 ? 90 : 80,
    knobs,
    pad,
    padPx,
    knobPx,
    knobGapPx:
      knobs === 'under'
        ? clamp(Math.floor((padPx - 3 * (knobPx + KNOB_SIDE_PX)) / 2), 0, KNOB_ROW_GAP_PX)
        : clamp(Math.floor((pad * DECK_CELL_PX - 3 * (knobPx + KNOB_LABEL_PX)) / 2), 0, KNOB_GAP_PX),
    puckInsetPx: 10,
  }
}
