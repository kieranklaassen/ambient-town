import { createContext, useCallback, useContext, useEffect, useRef, useState, useSyncExternalStore, type ReactNode } from 'react'

import { PLAYER } from './copy'
import { clock, type PublicPiece } from './piece'
import { createPlayback, type Playback, type Playing } from './playback'

/** Outside the layout no element is handed over, so nothing plays. */
const PlaybackContext = createContext<Playback>(createPlayback())

/**
 * The one audio element these pages play through, and what plays in it (playback.ts). It
 * stands in the layout, which stays while pages come and go, so the sound goes on from the
 * list to a piece's page and back. Nothing is asked of the server until a play is pressed.
 */
export function Player({ children }: { children: ReactNode }) {
  const [playback] = useState(createPlayback)
  // The element is handed over as it is put in the page, before any effect runs, so a page's
  // own effect can already play through it.
  const hold = useCallback((element: HTMLAudioElement | null) => (element ? playback.attach(element) : undefined), [playback])
  const { piece } = useSyncExternalStore(playback.subscribe, playback.playing, playback.playing)

  // What the browser shows of what plays outside the page: on a lock screen, beside its media keys.
  useEffect(() => {
    if (!piece || !('mediaSession' in navigator) || typeof MediaMetadata === 'undefined') return
    const artwork: MediaImage[] = []
    if (piece.coverSmall) artwork.push({ src: piece.coverSmall, sizes: '320x320', type: 'image/jpeg' })
    if (piece.cover) artwork.push({ src: piece.cover, sizes: '1400x1400', type: 'image/jpeg' })
    navigator.mediaSession.metadata = new MediaMetadata({ title: piece.title, artist: piece.by ?? '', artwork })
  }, [piece])

  return (
    <PlaybackContext.Provider value={playback}>
      {children}
      <audio ref={hold} preload="none" />
    </PlaybackContext.Provider>
  )
}

export function usePlayback(): Playback {
  return useContext(PlaybackContext)
}

/** The piece that is loaded and whether it plays. It changes with a press, never by the second. */
export function usePlaying(): Playing {
  const playback = usePlayback()
  return useSyncExternalStore(playback.subscribe, playback.playing, playback.playing)
}

/**
 * Calls `draw` now and on every frame while `on`, with where the loaded piece stands and how
 * long it is, both by the element's own clock. What changes by the frame, a playhead or the
 * elapsed time, is written to the page from here and never passes through React. `draw` is
 * to be the same function from one drawing of its component to the next.
 */
export function useFrames(on: boolean, draw: (seconds: number, length: number) => void) {
  const playback = usePlayback()
  useEffect(() => {
    if (!on) return
    let frame = 0
    const step = () => {
      draw(playback.seconds(), playback.length())
      frame = requestAnimationFrame(step)
    }
    step()
    return () => cancelAnimationFrame(frame)
  }, [on, draw, playback])
}

/**
 * Play, for one piece: it plays that piece, or pauses it if it is the one playing. `rows` is
 * the list the piece stands in, which goes on playing after it. From the press until the
 * element says it plays, the control is marked as loading.
 */
export function Play({ piece, rows }: { piece: PublicPiece; rows?: PublicPiece[] }) {
  const playback = usePlayback()
  const playing = usePlaying()
  const state = playing.piece?.slug === piece.slug ? playing.status : 'stopped'
  const busy = state !== 'stopped'
  return (
    <button
      className="piece-play"
      type="button"
      data-state={state}
      aria-busy={state === 'loading' || undefined}
      aria-label={`${busy ? PLAYER.pause : PLAYER.play} ${piece.title}`}
      onClick={() => playback.toggle(piece, rows)}
    >
      {/* In the hand of the instrument's own glyphs: a grid twelve wide and ten high. */}
      <svg className="icon" viewBox="0 0 12 10" width="17" height="14" aria-hidden="true" fill="currentColor">
        <path d={busy ? 'M3 1.5H5.2V8.5H3ZM6.8 1.5H9V8.5H6.8Z' : 'M3 1L10 5L3 9Z'} />
      </svg>
    </button>
  )
}

/** The elapsed time and the whole of the piece that is loaded: the element's own, once it has read the file. */
export function Times({ piece }: { piece: PublicPiece }) {
  const elapsed = useRef<HTMLSpanElement>(null)
  const whole = useRef<HTMLSpanElement>(null)
  const draw = useCallback((seconds: number, length: number) => {
    write(elapsed.current, clock(seconds))
    write(whole.current, clock(length))
  }, [])
  useFrames(true, draw)

  return (
    <p className="piece-times">
      <span ref={elapsed}>{clock(0)}</span> / <span ref={whole}>{clock(piece.durationSec)}</span>
    </p>
  )
}

function write(into: HTMLElement | null, text: string) {
  if (into && into.textContent !== text) into.textContent = text
}
