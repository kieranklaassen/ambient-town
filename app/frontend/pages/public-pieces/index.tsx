import { Link, router } from '@inertiajs/react'

import { PLACE } from '@/lib/place'

import { HOME, LIST, PAGER, STAGE } from './copy'
import { DeleteAsk, DeleteButton, useDelete, useOwned } from './delete'
import { Layout, useTitle } from './layout'
import { clock, pagePath, type PublicPiece } from './piece'
import { Play } from './player'
import { askToPlay } from './stage-engine'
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
 *
 * A visitor who is signed in has Delete on each piece of their own (delete.tsx). A piece
 * deleted from here leaves the list at once, and the list is then read again, so that a row
 * of the next page takes its place. A later page that is left with nothing leads back to the
 * page before it.
 */
export default function Index({ title, pieces, page, older, newer }: IndexProps) {
  const { gone } = useOwned()
  const shown = pieces.filter((piece) => !gone.has(piece.slug))
  const deleted = (piece: PublicPiece, visit: { onFinish: () => void }) => {
    const left = shown.filter((row) => row.slug !== piece.slug)
    if (page === 1) return router.reload(visit)
    const before = () => router.visit(pagePath(page - 1), visit)
    if (left.length === 0) return before()
    router.reload({
      ...visit,
      // Pieces taken down elsewhere can leave this page past the end, which the server answers with 404.
      onHttpException: (response) => {
        if (response.status !== 404) return
        before()
        return false
      },
    })
  }

  useTitle(title)

  return (
    <main className="wrap pieces-page">
      <div className="pieces-head">
        <h1>{PLACE.title}</h1>
        <p className="lead">{LIST.lead}</p>
      </div>
      {shown.length > 0 ? (
        <ol className="pieces-list">
          {shown.map((piece) => (
            <Row key={piece.slug} piece={piece} rows={shown} deleted={deleted} />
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

interface RowProps {
  piece: PublicPiece
  /** The page of the list it stands in: what plays on after it. */
  rows: PublicPiece[]
  /** What the list does once this piece was deleted from it. */
  deleted: (piece: PublicPiece, visit: { onFinish: () => void }) => void
}

/** One piece of the list. On a piece of the visitor's own, Delete stands under the date, and its question under the row. */
function Row({ piece, rows, deleted }: RowProps) {
  const deleting = useDelete(piece, (visit) => deleted(piece, visit))

  return (
    <li className="piece-row" data-own={deleting.mine || undefined}>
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
      {piece.kind === 'playable' ? (
        <>
          {/* A playable piece is played on its own page: play here leads there, and the page starts it. */}
          <Link className="piece-play" href={piece.path} aria-label={`${STAGE.open} ${piece.title}`} onClick={() => askToPlay(piece.slug)}>
            <svg className="icon" viewBox="0 0 12 10" width="17" height="14" aria-hidden="true" fill="currentColor">
              <path d="M3 1L10 5L3 9Z" />
            </svg>
          </Link>
          <span className="piece-live label">{STAGE.row}</span>
          <span className="piece-length">{STAGE.kind}</span>
        </>
      ) : (
        <>
          <Play piece={piece} rows={rows} />
          <Wave piece={piece} rows={rows} />
          <span className="piece-length">{clock(piece.durationSec)}</span>
        </>
      )}
      <span className="piece-date">{piece.publishedOn}</span>
      <DeleteButton piece={piece} deleting={deleting} className="piece-delete" />
      <DeleteAsk piece={piece} deleting={deleting} />
    </li>
  )
}
