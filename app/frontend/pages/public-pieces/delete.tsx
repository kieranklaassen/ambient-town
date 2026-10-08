import { router } from '@inertiajs/react'
import { createContext, useContext, useEffect, useRef, useState, useSyncExternalStore, type ReactNode, type RefObject } from 'react'

import { OWN } from './copy'
import { createOwn, type Own, type Owned } from './own'
import type { PublicPiece } from './piece'
import { usePlayback } from './player'

/** Outside the layout nobody was asked, so no piece is anyone's. */
const OwnContext = createContext<Own>(createOwn())

/**
 * Which pieces are the visitor's own (own.ts), for every page under it. It stands in the
 * layout, which stays while pages come and go, so the server is asked once, after the
 * pages are drawn: what the server rendered is the same for everyone, and stays so until
 * the answer comes. What was said of a delete is taken away by the next visit.
 */
export function OwnPieces({ children }: { children: ReactNode }) {
  const [own] = useState(() => createOwn())

  useEffect(() => {
    void own.ask()
    return router.on('start', () => own.say(null))
  }, [own])

  return <OwnContext.Provider value={own}>{children}</OwnContext.Provider>
}

/** Which pieces are the visitor's, which were deleted from here, and what is said of the last delete. */
export function useOwned(): Owned {
  const own = useContext(OwnContext)
  return useSyncExternalStore(own.subscribe, own.owned, own.owned)
}

/** What the page does once a piece is gone: a visit, which is told what to do when it has ended. */
type Deleted = (visit: { onFinish: () => void }) => void

/** Delete, for one piece: whether it is offered, the question it asks first, and how the delete went. */
export interface Deleting {
  /** The piece is the visitor's own, so Delete is shown. */
  mine: boolean
  /** The question is on the page. */
  asking: boolean
  /** The delete is on its way to the server. */
  busy: boolean
  /** Why the piece was not deleted, as a sentence. */
  error: string | null
  ask: () => void
  keep: () => void
  confirm: () => void
  /** Keep was pressed: Delete, which comes back in the question's place, takes the focus again. */
  back: RefObject<boolean>
}

/**
 * Delete, on a piece of the visitor's own. It asks first, in place. Once the server has
 * removed the piece it stops if it was playing, and `deleted` says where the page goes
 * from there; the foot of the window then says that the piece is gone.
 */
export function useDelete(piece: PublicPiece, deleted: Deleted): Deleting {
  const own = useContext(OwnContext)
  const playback = usePlayback()
  const { mine } = useOwned()
  const [asking, setAsking] = useState(false)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const back = useRef(false)

  async function confirm() {
    if (busy) return
    setBusy(true)
    setError(null)
    try {
      await own.remove(piece.slug)
    } catch (refusal) {
      setError(OWN.failed(piece.title, refusal instanceof Error ? refusal.message : String(refusal)))
      setBusy(false)
      return
    }
    playback.drop(piece)
    deleted({ onFinish: () => own.say(OWN.deleted(piece.title)) })
  }

  return {
    mine: mine.has(piece.slug),
    asking,
    busy,
    error,
    ask: () => setAsking(true),
    keep: () => {
      back.current = true
      setAsking(false)
      setError(null)
    },
    confirm: () => void confirm(),
    back,
  }
}

/** Delete, where the piece is the visitor's own and the question is not on the page. Nobody else is shown it. */
export function DeleteButton({ piece, deleting, className }: { piece: PublicPiece; deleting: Deleting; className: string }) {
  const { mine, asking, back } = deleting
  const button = useRef<HTMLButtonElement>(null)
  const shown = mine && !asking

  useEffect(() => {
    if (!shown || !back.current) return
    back.current = false
    button.current?.focus()
  }, [shown, back])

  if (!shown) return null
  return (
    <button ref={button} className={className} type="button" aria-label={`${OWN.delete} ${piece.title}`} onClick={deleting.ask}>
      {OWN.delete}
    </button>
  )
}

/**
 * The question Delete asks, with its two answers. Keep has the focus when it appears, so a
 * second press of the same key deletes nothing.
 */
export function DeleteAsk({ piece, deleting }: { piece: PublicPiece; deleting: Deleting }) {
  const { asking, busy, error } = deleting
  if (!asking) return null
  return (
    <div className="piece-ask" role="group" aria-label={`${OWN.delete} ${piece.title}`}>
      <p>{OWN.ask(piece.title, piece.kind === 'playable', piece.audio !== null)}</p>
      {error && <p role="alert">{error}</p>}
      <button className="cell cell-danger" type="button" disabled={busy} onClick={deleting.confirm}>
        {busy ? OWN.deleting : OWN.yes}
      </button>
      <button className="cell" type="button" autoFocus disabled={busy} onClick={deleting.keep}>
        {OWN.keep}
      </button>
    </div>
  )
}
