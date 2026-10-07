import { useCallback, useId, useMemo, useRef, type KeyboardEvent, type PointerEvent } from 'react'

import { PLAYER } from './copy'
import { clock, type PublicPiece } from './piece'
import { useFrames, usePlayback, usePlaying } from './player'

/** What an arrow key moves the piece by. */
const STEP_SECONDS = 5

/**
 * A piece's wave, to see and to seek on. It is drawn as one shape, so it is in the page as
 * the server sends it, and the part that has played lies over it in the theme's colour.
 *
 * A press or a drag on the wave of the piece that is loaded moves that piece. On any other
 * wave it loads that piece and plays it from the point pressed. Only the loaded piece's wave
 * is a slider, to the keyboard and to a reader: the others would be a tab stop a row.
 */
export function Wave({ piece, rows }: { piece: PublicPiece; rows?: PublicPiece[] }) {
  const playback = usePlayback()
  const playing = usePlaying()
  const loaded = playing.piece?.slug === piece.slug && !playing.failed
  const shape = useId()
  const { d, across } = useMemo(() => drawn(piece.wave), [piece.wave])
  const self = useRef<HTMLDivElement>(null)
  const played = useRef<SVGSVGElement>(null)
  /** A pointer is down on the wave and has not been let go. */
  const held = useRef(false)

  // Where the piece stands, written by frame: how much of the wave has played, and what the slider says to a reader.
  const draw = useCallback((seconds: number, length: number) => {
    const part = length > 0 ? Math.min(seconds / length, 1) : 0
    if (played.current) played.current.style.clipPath = `inset(0 ${((1 - part) * 100).toFixed(2)}% 0 0)`
    if (!self.current) return
    say(self.current, 'aria-valuemax', String(Math.floor(length)))
    say(self.current, 'aria-valuenow', String(Math.floor(seconds)))
    say(self.current, 'aria-valuetext', `${clock(seconds)} ${PLAYER.of} ${clock(length)}`)
  }, [])
  useFrames(loaded, draw)

  const partAt = (event: PointerEvent<HTMLDivElement>) => {
    const box = event.currentTarget.getBoundingClientRect()
    return Math.min(Math.max(0, (event.clientX - box.left) / box.width), 1)
  }

  // A finger that lands on a wave may be about to scroll the page, and the browser says which
  // only afterwards (the wave's `touch-action` is `pan-y`). So a press counts when it is let
  // go, a drag across counts as it moves, and one the browser took for a scroll counts for nothing.
  const down = (event: PointerEvent<HTMLDivElement>) => {
    if (event.button !== 0) return
    held.current = true
    event.currentTarget.setPointerCapture(event.pointerId)
  }
  const move = (event: PointerEvent<HTMLDivElement>) => {
    if (held.current && loaded) playback.seek(piece, partAt(event))
  }
  const up = (event: PointerEvent<HTMLDivElement>) => {
    if (!held.current) return
    held.current = false
    playback.seek(piece, partAt(event), rows)
  }
  const cancel = () => {
    held.current = false
  }

  const key = (event: KeyboardEvent) => {
    if (event.key === 'ArrowRight' || event.key === 'ArrowUp') playback.move(STEP_SECONDS)
    else if (event.key === 'ArrowLeft' || event.key === 'ArrowDown') playback.move(-STEP_SECONDS)
    else if (event.key === 'Home') playback.seek(piece, 0)
    else if (event.key === 'End') playback.seek(piece, 1)
    else return
    event.preventDefault()
  }

  const slider = loaded
    ? ({
        role: 'slider',
        tabIndex: 0,
        'aria-label': `${PLAYER.seek} ${piece.title}`,
        'aria-valuemin': 0,
        'aria-valuemax': Math.floor(piece.durationSec),
        'aria-valuenow': 0,
        onKeyDown: key,
      } as const)
    : ({ 'aria-hidden': true } as const)

  return (
    <div ref={self} className="wave" {...slider} onPointerDown={down} onPointerMove={move} onPointerUp={up} onPointerCancel={cancel}>
      <svg viewBox={`0 0 ${across} 100`} preserveAspectRatio="none" aria-hidden="true">
        <path id={shape} d={d} />
      </svg>
      {loaded && (
        <svg ref={played} className="wave-played" viewBox={`0 0 ${across} 100`} preserveAspectRatio="none" aria-hidden="true" style={{ clipPath: 'inset(0 100% 0 0)' }}>
          <use href={`#${shape}`} />
        </svg>
      )}
    </div>
  )
}

/**
 * The wave's numbers as one shape: a bar a number, each standing about the middle, and none
 * so short that a quiet stretch shows nothing. A piece with no numbers has a line across,
 * so there is still something to press on.
 */
function drawn(wave: number[]): { d: string; across: number } {
  if (wave.length === 0) return { d: 'M0 49h1v2h-1z', across: 1 }
  const bars = wave.map((value, at) => {
    const tall = Math.max(2, value)
    return `M${at} ${(100 - tall) / 2}h.6v${tall}h-.6z`
  })
  return { d: bars.join(''), across: wave.length }
}

function say(on: HTMLElement, name: string, value: string) {
  if (on.getAttribute(name) !== value) on.setAttribute(name, value)
}
