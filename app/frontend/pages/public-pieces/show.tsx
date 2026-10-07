import { useEffect, useRef, useState, useSyncExternalStore } from 'react'

import { PIECE } from './copy'
import { Layout } from './layout'
import { clock, type PublicPiece } from './piece'
import { Play, usePlayback } from './player'
import { Wave } from './wave'

/** How long Copy link says that it copied. */
const COPIED_MS = 2000

interface ShowProps {
  /** The document's title, as the server wrote it in the head. */
  title: string
  piece: PublicPiece
}

/**
 * A piece's own page: its cover, its title, its maker, what was written about it and a
 * link to copy. It is rendered on the server (ssr/render.tsx) with the browser's own audio
 * control, so the piece plays without the page's script and in a browser the script does
 * not run in. Once the script has the page the control is hidden and the page's own player
 * takes its place: one sound, with one set of controls.
 */
export default function Show({ title, piece }: ShowProps) {
  const playback = usePlayback()
  const scripted = useScripted()
  const own = useRef<HTMLAudioElement>(null)
  const [copied, setCopied] = useState(false)
  // Played from its own page a piece is alone: nothing follows it.
  const alone = [piece]

  // A visit inside these pages does not write the head again, so the title is set from here.
  useEffect(() => {
    document.title = title
  }, [title])

  // A control that was started before the script arrived is taken over: the player carries
  // on from its second, playing if it was playing, and the control is paused. On a page that
  // a visit brought the control was never shown, so there is nothing to take.
  useEffect(() => {
    const control = own.current
    if (!control || (control.paused && control.currentTime === 0)) return
    playback.adopt(piece, control.currentTime, !control.paused)
    control.pause()
  }, [playback, piece])

  useEffect(() => {
    if (!copied) return
    const timer = setTimeout(() => setCopied(false), COPIED_MS)
    return () => clearTimeout(timer)
  }, [copied])

  const copy = () =>
    void navigator.clipboard?.writeText(`${window.location.origin}${piece.path}`).then(
      () => setCopied(true),
      // No clipboard here: the address is in the browser's own bar to read off.
      () => {},
    )

  return (
    <main className="wrap pieces-page">
      <article className="piece">
        {piece.cover ? (
          <img className="piece-cover" src={piece.cover} width={1400} height={1400} alt={`${PIECE.cover} ${piece.title}`} decoding="async" />
        ) : (
          <div className="piece-cover" />
        )}
        <div className="piece-about">
          <h1>{piece.title}</h1>
          {piece.by && (
            <p className="piece-by">
              {PIECE.by} {piece.by}
            </p>
          )}
          <div className="piece-sound">
            <Play piece={piece} rows={alone} />
            <Wave piece={piece} rows={alone} />
            <span className="piece-length">{clock(piece.durationSec)}</span>
          </div>
          <audio ref={own} className="piece-own" controls preload="none" src={piece.audio} hidden={scripted} />
          <p className="piece-date">
            {PIECE.published} {piece.publishedOn}
          </p>
          {/* A piece's words are shown as the text they are: nothing in them is markup or a link. */}
          {piece.description && <p className="piece-description">{piece.description}</p>}
          {piece.tags.length > 0 && (
            <ul className="piece-tags">
              {piece.tags.map((tag, at) => (
                <li key={at}>{tag}</li>
              ))}
            </ul>
          )}
          <button className="cell" type="button" onClick={copy}>
            {copied ? PIECE.copied : PIECE.copy}
          </button>
        </div>
      </article>
    </main>
  )
}

Show.layout = Layout

const never = () => () => {}

/**
 * False on the server and while the server's markup is being taken over, true from then on.
 * A page that a visit inside these pages brought is true from its first drawing.
 */
function useScripted(): boolean {
  return useSyncExternalStore(
    never,
    () => true,
    () => false,
  )
}
