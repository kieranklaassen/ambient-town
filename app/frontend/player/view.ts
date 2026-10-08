// What the player shows when its frame is given room: the piece's field, as
// the app draws it (time from left to right, the room from front to back),
// with the playhead going over it and the sounds that are out drawn faint.
//
// No React and none of the app's styles: one canvas, drawn from plain marks,
// so the page a game puts in a frame stays small in what it shows.

import { loopLengthAt } from '@/audio/tempo'
import { soundTrack } from '@/pages/live/perform'
import { ROOM_ROWS } from '@/pages/live/timeline-model'

/** A stroke as the view draws it: where it is in the field, each 0 to 1. */
export interface FieldMark {
  x: number
  y: number
  w: number
  h: number
  /** Its sound's colour, 1 … 6; null where it has none. */
  colour: number | null
  /** The track a scene rides it by. */
  track: string
}

interface DrawnStroke {
  sampleId: number
  startSec: number
  durationSec: number
  row: number
  rows: number
  muted: boolean
}

export interface DrawnPiece {
  strokes: readonly DrawnStroke[]
  sounds: readonly { sampleId: number; colour: number | null }[]
  bars: number
  bpm: number
}

/** How long the field is, in seconds. */
export function fieldSeconds(piece: Pick<DrawnPiece, 'bars' | 'bpm'>): number {
  return loopLengthAt(piece.bpm, piece.bars)
}

/** Every stroke that sounds, as a mark. */
export function fieldMarks(piece: DrawnPiece): FieldMark[] {
  const seconds = fieldSeconds(piece)
  if (!(seconds > 0)) return []
  const colours = new Map(piece.sounds.map((sound) => [sound.sampleId, sound.colour]))
  const marks: FieldMark[] = []
  for (const stroke of piece.strokes) {
    if (stroke.muted) continue
    // What of it is inside the field: a stroke that begins before it or runs past its end is cut there.
    const x = Math.min(1, Math.max(0, stroke.startSec / seconds))
    const w = Math.min(1, (stroke.startSec + stroke.durationSec) / seconds) - x
    if (!(w > 0)) continue
    const y = Math.min(1, Math.max(0, stroke.row / ROOM_ROWS))
    marks.push({
      x,
      y,
      w,
      h: Math.min(1 - y, Math.max(1, stroke.rows) / ROOM_ROWS),
      colour: colours.get(stroke.sampleId) ?? null,
      track: soundTrack(stroke.sampleId),
    })
  }
  return marks
}

export interface FieldPalette {
  ground: string
  line: string
  playhead: string
  /** The six stroke colours, then the one for a sound with none. */
  strokes: readonly string[]
}

export const PLAYER_PALETTE: FieldPalette = {
  ground: '#232826',
  line: '#2e3432',
  playhead: '#e2e7e4',
  strokes: ['#5fb3a6', '#5a9ac0', '#a9b060', '#6fa070', '#d0b860', '#8f9994', '#8f9994'],
}

/** How strongly a stroke is drawn: all of it for a sound that is in, a trace of it for one that is out. */
export const OUT_ALPHA = 0.18

export interface FieldFrame {
  width: number
  height: number
  /** Where the playhead is, 0 to 1; null while the piece is not playing. */
  playhead: number | null
  /** The tracks that are out. */
  out: ReadonlySet<string>
  bars: number
}

type Surface = Pick<
  CanvasRenderingContext2D,
  'fillStyle' | 'globalAlpha' | 'fillRect' | 'clearRect' | 'beginPath' | 'roundRect' | 'fill'
>

/** Draws the field into a canvas of `width` by `height`. */
export function paintField(
  surface: Surface,
  marks: readonly FieldMark[],
  frame: FieldFrame,
  palette: FieldPalette = PLAYER_PALETTE,
): void {
  const { width, height } = frame
  surface.globalAlpha = 1
  surface.clearRect(0, 0, width, height)
  surface.fillStyle = palette.ground
  surface.fillRect(0, 0, width, height)
  // A line at every bar, as the field has.
  surface.fillStyle = palette.line
  for (let bar = 1; bar < frame.bars; bar += 1) {
    surface.fillRect(Math.round((bar / frame.bars) * width), 0, 1, height)
  }
  for (const mark of marks) {
    const colour = mark.colour === null ? palette.strokes.length - 1 : (mark.colour - 1) % 6
    surface.fillStyle = palette.strokes[colour] ?? palette.strokes[palette.strokes.length - 1]!
    surface.globalAlpha = frame.out.has(mark.track) ? OUT_ALPHA : 0.9
    const w = Math.max(2, mark.w * width - 1)
    const h = Math.max(2, mark.h * height - 1)
    // An older browser has no rounded rectangle: the stroke is drawn square there.
    if (typeof surface.roundRect === 'function') {
      surface.beginPath()
      surface.roundRect(mark.x * width, mark.y * height, w, h, Math.min(3, h / 2, w / 2))
      surface.fill()
    } else {
      surface.fillRect(mark.x * width, mark.y * height, w, h)
    }
  }
  surface.globalAlpha = 1
  if (frame.playhead !== null) {
    surface.fillStyle = palette.playhead
    surface.fillRect(Math.round(frame.playhead * (width - 1)), 0, 1, height)
  }
}
