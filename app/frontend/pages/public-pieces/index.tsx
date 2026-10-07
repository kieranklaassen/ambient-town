import { Link } from '@inertiajs/react'
import { useEffect } from 'react'

import { PLACE } from '@/lib/place'

import { HOME, LIST, PAGER } from './copy'
import { Layout } from './layout'
import { clock, pagePath, type PublicPiece } from './piece'
import { Play } from './player'
import { Wave } from './wave'

interface IndexProps {
  /** The document's title, as the server wrote it in the head. */
  title: string
  /** A page of the list: 24 at most, newest first. */
  pieces: PublicPiece[]
  page: number
  /** There is a page of older pieces after this one, and one of newer pieces before it. */
  older: boolean
  newer: boolean
}

/**
 * The list of published pieces, newest first, for anyone. It is rendered on the server
 * (ssr/render.tsx) and can be read without the page's script: each title is a link to the
 * piece's own page, where the browser's own audio control plays it.
 */
export default function Index({ title, pieces, page, older, newer }: IndexProps) {
  // A visit inside these pages does not write the head again, so the title is set from here.
  useEffect(() => {
    document.title = title
  }, [title])

  return (
    <main className="wrap pieces-page">
      <div className="pieces-head">
        <h1>{PLACE.title}</h1>
        <p className="lead">{LIST.lead}</p>
      </div>
      {pieces.length > 0 ? (
        <ol className="pieces-list">
          {pieces.map((piece) => (
            <Row key={piece.slug} piece={piece} rows={pieces} />
          ))}
        </ol>
      ) : (
        <div className="pieces-none">
          <p>{LIST.empty}</p>
          <p>
            {LIST.where} <a href={HOME.path}>{HOME.name}</a>.
          </p>
        </div>
      )}
      {(older || newer) && (
        <nav className="pieces-pager" aria-label={PAGER.label}>
          {/* From the second page Newer is the newest already. */}
          {newer && page > 2 && (
            <Link className="cell" href={pagePath(1)}>
              {PAGER.newest}
            </Link>
          )}
          {newer && (
            <Link className="cell" href={pagePath(page - 1)}>
              {PAGER.newer}
            </Link>
          )}
          <span className="label">
            {PAGER.page} {page}
          </span>
          {older && (
            <Link className="cell" href={pagePath(page + 1)}>
              {PAGER.older}
            </Link>
          )}
        </nav>
      )}
    </main>
  )
}

Index.layout = Layout

/** One piece of the list. `rows` is the page of the list it stands in: what plays on after it. */
function Row({ piece, rows }: { piece: PublicPiece; rows: PublicPiece[] }) {
  return (
    <li className="piece-row">
      {piece.coverSmall ? (
        <img className="piece-cover" src={piece.coverSmall} width={56} height={56} alt="" loading="lazy" decoding="async" />
      ) : (
        <span className="piece-cover" />
      )}
      <div className="piece-names">
        <Link className="piece-title" href={piece.path}>
          {piece.title}
        </Link>
        {piece.by && <span className="piece-by">{piece.by}</span>}
      </div>
      <Play piece={piece} rows={rows} />
      <Wave piece={piece} rows={rows} />
      <span className="piece-length">{clock(piece.durationSec)}</span>
      <span className="piece-date">{piece.publishedOn}</span>
    </li>
  )
}
