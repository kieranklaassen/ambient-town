// The strokes of a piece as the visuals follow them.
//
// Pure: no React, no DOM, no audio.

import type { KindSlot } from './frame'
import type { FollowedStroke, Rgb } from './follow'

/** A stroke as the piece keeps it, as far as the visuals need it. */
export interface PieceStroke {
  id: string
  sampleId: number
  startSec: number
  durationSec: number
  fadeInSec: number
  fadeOutSec: number
  row: number
  rows: number
  muted: boolean
}

export interface PieceRead<Stroke extends PieceStroke = PieceStroke> {
  /** The rows of the room, front to back. */
  roomRows: number
  /** What kind of sound it is, as its analysis says; null where that is not known. */
  kindOf(sampleId: number): string | null
  colourOf(sampleId: number): Rgb
  /** How loud the stroke is painted, in dB: its size and its own level together. */
  levelDbOf(stroke: Stroke): number
  /** Where the sound's hits fall, in seconds from its start. */
  onsetsOf?(sampleId: number): readonly number[] | undefined
  /** A sound nothing is heard of now: muted on its channel, or left out of the scene. */
  silent?(sampleId: number): boolean
}

const clamp01 = (value: number): number => (value > 0 ? (value < 1 ? value : 1) : 0)

/** The slot a kind of sound is followed in. One shots and beats are hits; a sound of no known kind counts as a pad. */
export function slotOfKind(kind: string | null): KindSlot {
  switch (kind) {
    case 'drone':
    case 'pad':
    case 'texture':
    case 'melodic':
      return kind
    case 'oneshot':
    case 'beat':
      return 'hits'
    default:
      return 'pad'
  }
}

/** A colour written as #rgb or #rrggbb; a soft grey for anything else. */
export function rgbOfHex(hex: string): Rgb {
  const text = hex.trim().replace(/^#/, '')
  const full = text.length === 3 ? text.replace(/./g, (digit) => digit + digit) : text
  if (!/^[0-9a-fA-F]{6}$/.test(full)) return [0.6, 0.6, 0.6]
  return [parseInt(full.slice(0, 2), 16) / 255, parseInt(full.slice(2, 4), 16) / 255, parseInt(full.slice(4, 6), 16) / 255]
}

export function followedStrokes<Stroke extends PieceStroke>(strokes: readonly Stroke[], piece: PieceRead<Stroke>): FollowedStroke[] {
  return strokes.map((stroke) => {
    const slot = slotOfKind(piece.kindOf(stroke.sampleId))
    const quiet = stroke.muted || (piece.silent?.(stroke.sampleId) ?? false)
    return {
      id: stroke.id,
      startSec: stroke.startSec,
      durationSec: stroke.durationSec,
      fadeInSec: stroke.fadeInSec,
      fadeOutSec: stroke.fadeOutSec,
      // Row 0 is the front of the room.
      depth: clamp01(1 - (stroke.row + stroke.rows / 2) / piece.roomRows),
      thickness: clamp01(stroke.rows / piece.roomRows),
      // A stroke of the usual size and level reads as most of the way up.
      gain: quiet ? 0 : clamp01(0.8 * Math.pow(10, piece.levelDbOf(stroke) / 20)),
      slot,
      colour: piece.colourOf(stroke.sampleId),
      onsets: slot === 'hits' ? piece.onsetsOf?.(stroke.sampleId) : undefined,
    }
  })
}
