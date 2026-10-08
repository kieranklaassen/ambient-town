import { router } from '@inertiajs/react'
import { useEffect, useRef, useState, useSyncExternalStore } from 'react'

import { PLACE } from '@/lib/place'

import { PIECE, STAGE } from './copy'
import { DeleteAsk, DeleteButton, useDelete } from './delete'
import { Layout, useTitle } from './layout'
import { clock, type PublicPiece } from './piece'
import { Play, usePlayback } from './player'
import { Stage } from './stage'
import { Wave } from './wave'

/** How long Copy link says that it copied. */
const COPIED_MS = 2000

interface ShowProps {
  /** The document's title, as the server wrote it in the head. */
  title: string
  piece: PublicPiece
  /** Where the script that plays a playable piece is (entrypoints/playable.ts). Only such a piece's page is given it. */
  engine?: string | null
}

/**
 * A piece's own page: its cover, its title, its maker, what was written about it and a
 * link to copy. It is rendered on the server (ssr/render.tsx) with the browser's own audio
 * control, so the piece plays without the page's script and in a browser the script does
 * not run in. Once the script has the page the control is hidden and the page's own player
 * takes its place: one sound, with one set of controls.
 *
 * A playable piece has no file to hand that control. Its page is its stage (stage.tsx): the
 * piece itself, played live once Play is pressed, across the page under its title. One that
 * was published with audio beside it has that under the stage as an audio piece has its own,
 * the browser's control included.
 *
 * On a piece of the visitor's own, Delete stands beside Copy link (delete.tsx). The page of
 * a piece that was deleted has nothing left to show, so it leads to the list.
 */
export default function Show({ title, piece, engine }: ShowProps) {
  return piece.kind === 'playable' ? <Playable title={title} piece={piece} engine={engine} /> : <Audio title={title} piece={piece} />
}

Show.layout = Layout

function Audio({ title, piece }: ShowProps) {
  const [copied, copy] = useCopy(piece)
  const deleting = useDelete(piece, toTheList)

  useTitle(title)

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
          <Sound piece={piece} />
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
          <DeleteButton piece={piece} deleting={deleting} className="cell" />
          <DeleteAsk piece={piece} deleting={deleting} />
        </div>
      </article>
    </main>
  )
}

/**
 * A piece's audio on its own page: play, the wave and the length, and the browser's own
 * control for a page whose script has not arrived or does not run. Once the script has the
 * page that control is hidden and the page's player takes its place.
 */
function Sound({ piece }: { piece: PublicPiece }) {
  const playback = usePlayback()
  const scripted = useScripted()
  const own = useRef<HTMLAudioElement>(null)
  // Played from its own page a piece is alone: nothing follows it.
  const alone = [piece]

  // A control that was started before the script arrived is taken over: the player carries
  // on from its second, playing if it was playing, and the control is paused. On a page that
  // a visit brought the control was never shown, so there is nothing to take.
  useEffect(() => {
    const control = own.current
    if (!control || (control.paused && control.currentTime === 0)) return
    playback.adopt(piece, control.currentTime, !control.paused)
    control.pause()
  }, [playback, piece])

  return (
    <>
      <div className="piece-sound">
        <Play piece={piece} rows={alone} />
        <Wave piece={piece} rows={alone} />
        <span className="piece-length">{clock(piece.durationSec)}</span>
      </div>
      {piece.audio && <audio ref={own} className="piece-own" controls preload="none" src={piece.audio} hidden={scripted} />}
    </>
  )
}

/**
 * A playable piece's page: its title, its stage across the page, then its cover, where it
 * has one, beside what was written about it. A piece that was published with audio beside
 * it has that first among what is written: the stage and the audio are one sound at a time,
 * and the last press has it (stage.tsx).
 */
function Playable({ title, piece, engine }: ShowProps) {
  const [copied, copy] = useCopy(piece)
  const deleting = useDelete(piece, toTheList)

  useTitle(title)

  return (
    <main className="wrap pieces-page">
      <article className={`piece piece-playable${piece.cover ? '' : ' piece-coverless'}`}>
        <div className="piece-head">
          <h1>{piece.title}</h1>
          {piece.by && (
            <p className="piece-by">
              {PIECE.by} {piece.by}
            </p>
          )}
        </div>
        {/* Another piece's page is another stage: the one before it is let go of, not handed the new piece. */}
        {engine && <Stage key={piece.slug} piece={piece} engine={engine} />}
        {/* The field is the piece's picture: with no cover there is no block standing in for one. */}
        {piece.cover && (
          <img className="piece-cover" src={piece.cover} width={1400} height={1400} alt={`${PIECE.cover} ${piece.title}`} decoding="async" />
        )}
        <div className="piece-about">
          {piece.audio && (
            // Its play is named as the stage's is: the group's line of words tells the two apart.
            <div className="piece-recording" role="group" aria-labelledby="piece-recording-label">
              <p className="label" id="piece-recording-label">
                {STAGE.recording}
              </p>
              <Sound piece={piece} />
            </div>
          )}
          <p className="piece-date">
            {STAGE.kind} · {PIECE.published} {piece.publishedOn}
          </p>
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
          <DeleteButton piece={piece} deleting={deleting} className="cell" />
          <DeleteAsk piece={piece} deleting={deleting} />
        </div>
      </article>
    </main>
  )
}

/** Where a piece's page goes once the piece was deleted from it: the list, by a visit, so what else plays goes on. */
const toTheList = (visit: { onFinish: () => void }) => router.visit(PLACE.path, visit)

/** Copy link: whether it has just copied, and the press that copies the piece's address. */
function useCopy(piece: PublicPiece): [boolean, () => void] {
  const [copied, setCopied] = useState(false)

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

  return [copied, copy]
}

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
