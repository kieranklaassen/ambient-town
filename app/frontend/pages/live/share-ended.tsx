// A share that ended with its piece on the field: the sentence that says who
// no longer shares it, the top bar's note and the Save panel that opens for
// it, and which refusals leave the saying of it to those.

import { useEffect, type Dispatch, type SetStateAction } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

import { SessionConflict, ShareEnded, messageOf } from './saved-sessions'
import type { SavedSessions } from './saved-sessions-contract'
import type { SessionPanel } from './session-panel-parts'

/**
 * The share of the piece on the field has ended: who no longer shares it,
 * and what keeps the piece now. `more` is what a panel has room to add.
 */
export function shareEndedLine({ by, name }: NonNullable<SavedSessions['ended']>, more = ''): string {
  return `${by} no longer shares “${name}” with you. ${more}Save keeps it in your own account.`
}

/**
 * What a save or an open that was refused says in the line under the top
 * bar: the refusal's sentence. Null where the refusal is the share of the
 * piece on the field having ended, which the saved sessions have seen to by
 * then: `ShareEndedNote` says in that line who no longer shares it. Null too
 * where the piece on the field was saved from somewhere else meanwhile: the
 * panel that opens asks which of the two stays, and a line beside it would
 * still say so once that is answered.
 * `current` is the link as it stood when the press was made.
 */
export function sessionFailure(error: unknown, current: SavedSessions['current']): string | null {
  if (error instanceof ShareEnded && current?.shared && error.id === current.id) return null
  if (error instanceof SessionConflict && current !== null && error.theirs.id === current.id) return null
  return messageOf(error)
}

/**
 * The piece on the field was someone else's and is no longer shared with the
 * account: Save opens by itself, once for each share that ends, with the
 * piece's name in it. A press of Save is what keeps the piece from here.
 */
export function useShareEndedPanel(
  ended: SavedSessions['ended'],
  setPanel: Dispatch<SetStateAction<SessionPanel | null>>,
) {
  useEffect(() => {
    if (ended) setPanel('save')
  }, [ended, setPanel])
}

/**
 * One of the top bar's notes: who no longer shares the piece on the field,
 * and that Save keeps it. It stands until the piece is saved, or another has
 * the field.
 */
export function ShareEndedNote({ ended }: { ended: SavedSessions['ended'] }) {
  if (!ended) return null
  const line = shareEndedLine(ended)
  return (
    <p
      className="truncate px-1.5 text-[10px] text-al-text"
      title={line}
      role="status"
      data-testid="share-ended-note"
      {...infoProps(
        'Share ended',
        `“${ended.name}” was ${ended.by}’s piece and is no longer shared with you, so it cannot be saved there. What is on the field stays, saved nowhere in your account. Save keeps it there under a name, as a session of your own. The line goes once it is saved, or another session is opened.`,
      )}
    >
      {line}
    </p>
  )
}
