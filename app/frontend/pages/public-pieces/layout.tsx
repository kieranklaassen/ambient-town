import { Link, router } from '@inertiajs/react'
import { useEffect, useState, type ReactNode } from 'react'

import { PLACE } from '@/lib/place'
import { RADIO } from '@/lib/radio'

import { GONE, HOME, PLAYER } from './copy'
import { OwnPieces, useOwned } from './delete'
import { Play, Player, Times, usePlaying } from './player'
import { Wave } from './wave'

/**
 * What stands around every page of the public place for published pieces: the bar at the
 * top, the page, and at the foot of the window the bar that shows what plays. Each page
 * names it as its layout (index.tsx, show.tsx), so Inertia keeps it, and the audio element
 * in it, while the page under it changes: that is what keeps a piece playing from the list
 * to its own page and back. It also holds which pieces are the visitor's own (delete.tsx).
 */
export function Layout({ children }: { children: ReactNode }) {
  return (
    <Player>
      <OwnPieces>
        <header className="bar pieces-bar">
          <div className="wrap bar-in">
            {/* A visit inside these pages, so what plays goes on. */}
            <Link className="name" href={PLACE.path}>
              {PLACE.title}
            </Link>
            {/* Plain links: the radio, and the landing page and the instrument, each have an entry of their own. */}
            <a className="pieces-radio" href={RADIO.path}>
              {RADIO.title}
            </a>
            <a className="pieces-home" href={HOME.path}>
              {/* The app's own mark: a lower-case a whose bowl is a loop and whose stem is the playhead. */}
              <svg viewBox="0 0 24 24" width="20" height="20" aria-hidden="true">
                <circle cx="10.5" cy="12" r="6.5" fill="none" stroke="currentColor" strokeWidth="2.2" />
                <rect x="17" y="4.5" width="2.2" height="15" fill="var(--lm-accent)" />
              </svg>
              {HOME.name}
            </a>
          </div>
        </header>
        {children}
        <div className="pieces-foot">
          <Said />
          <Playing />
        </div>
      </OwnPieces>
    </Player>
  )
}

/**
 * The sentence at the foot: that a piece a title led to is gone, or that one was deleted
 * from here. Always in the page, and empty until there is something to say, so a reader
 * hears it when it comes.
 */
function Said() {
  const gone = useGone()
  const { said } = useOwned()

  return (
    <p className="pieces-said" role="status">
      {gone ? GONE : (said ?? '')}
    </p>
  )
}

/** A visit inside these pages does not write the head again, so each page sets its title from here. */
export function useTitle(title: string) {
  useEffect(() => {
    document.title = title
  }, [title])
}

/**
 * True after a visit inside these pages came back 404: the piece was taken down while its
 * title was still on the page. The visit is taken here, so Inertia does not put the server's
 * own 404 page over this one, and the page and what plays stay as they were. The next visit
 * takes the sentence away.
 */
function useGone(): boolean {
  const [gone, setGone] = useState(false)
  useEffect(() => {
    const started = router.on('start', () => setGone(false))
    const refused = router.on('httpException', (event) => {
      if (event.detail.response.status !== 404) return
      event.preventDefault()
      setGone(true)
    })
    return () => {
      started()
      refused()
    }
  }, [])
  return gone
}

/**
 * The bar at the foot of the window: what plays, with play and pause, the piece's title as
 * the way to its page, its maker, the elapsed and the whole time and its wave to seek on.
 * It appears with the first play and stays. A piece that cannot be played says so here.
 */
function Playing() {
  const { piece, failed } = usePlaying()
  if (!piece) return null

  return (
    <section className="pieces-playing" aria-label={PLAYER.bar}>
      <div className="wrap pieces-playing-in">
        <Play piece={piece} />
        <div className="piece-names">
          <Link className="piece-title" href={piece.path}>
            {piece.title}
          </Link>
          {piece.by && <span className="piece-by">{piece.by}</span>}
        </div>
        <p className="pieces-said" role="status">
          {failed ? PLAYER.cannot : ''}
        </p>
        {!failed && (
          <>
            <Times piece={piece} />
            <Wave piece={piece} />
          </>
        )}
      </div>
    </section>
  )
}
