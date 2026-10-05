import { useCallback, useEffect, useState } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

import type { SharedSummary } from './saved-sessions'

interface Announced {
  /** The pieces that have been said in this page, by id: none is said twice. */
  readonly said: ReadonlySet<number>
  /** The ones the note is up for, the latest first. */
  readonly showing: readonly SharedSummary[]
}

const NOTHING_SAID: Announced = { said: new Set<number>(), showing: [] }

/**
 * What the note is up for now that `unopened` are the pieces shared with the
 * account that it has not opened. One that is new to the page comes onto the
 * note, and one that was opened, or is shared no longer, leaves it. The same
 * object comes back while nothing changed.
 */
function announce(before: Announced, unopened: readonly SharedSummary[]): Announced {
  const arrived = unopened.filter((row) => !before.said.has(row.id))
  const kept = before.showing.flatMap((shown) => unopened.find((row) => row.id === shown.id) ?? [])
  // Every read of the list makes its rows anew, so they are told apart by what the note says of them.
  const same =
    kept.length === before.showing.length &&
    kept.every((row, at) => row.name === before.showing[at].name && row.by === before.showing[at].by)
  if (arrived.length === 0 && same) return before
  return {
    said: arrived.length === 0 ? before.said : new Set([...before.said, ...arrived.map((row) => row.id)]),
    showing: [...arrived, ...kept],
  }
}

/**
 * The pieces the top bar's note is up for, kept as the account's list of
 * what is shared with it is read: at sign-in, and when the window comes back
 * to the front. A piece is said once in a page. The note put away, or shown,
 * does not come back for it; a piece shared after that is said by itself.
 */
export function useSharedNote(unopened: readonly SharedSummary[]) {
  const [announced, setAnnounced] = useState(NOTHING_SAID)
  useEffect(() => {
    setAnnounced((before) => announce(before, unopened))
  }, [unopened])
  const dismiss = useCallback(
    () => setAnnounced((before) => (before.showing.length === 0 ? before : { said: before.said, showing: [] })),
    [],
  )
  return { showing: announced.showing, dismiss }
}

interface SharedNoteProps {
  /** The pieces the note is up for, the latest first; nothing is drawn for none. */
  showing: readonly SharedSummary[]
  /**
   * The session's own line is up beside it, a refusal or a share that ended:
   * the top bar has room for one of the two, so the note is not drawn until
   * that line has gone. It is still up for the same pieces then.
   */
  waits?: boolean
  /** Opens the list of saved sessions, where Shared with you is. */
  onShow: () => void
  onDismiss: () => void
}

/**
 * One of the top bar's notes: someone has shared a piece with the account,
 * and it has not been opened from it yet. No mail says so, and the list it
 * is in is only seen by whoever opens it, so it is said here, with one press
 * that shows the list. It stays until it is shown or put away, or the piece
 * is opened.
 */
export function SharedNote({ showing, waits = false, onShow, onDismiss }: SharedNoteProps) {
  const [first] = showing
  if (!first || waits) return null
  const one = showing.length === 1
  const text = one ? `${first.by} shared “${first.name}” with you` : `${showing.length} pieces were shared with you`
  return (
    <div
      className="al-note-cells gap-1 pl-1.5 text-[10px] text-al-text"
      role="status"
      data-testid="shared-note"
      {...infoProps(
        'Shared with you',
        one
          ? `${first.by} shares the piece “${first.name}” with you, and your account has not opened it yet. Show opens the list it stands in, under Shared with you. The note stays until it is shown or put away, or the piece is opened.`
          : `${showing.length} pieces other people share with you have not been opened from your account yet. Show opens the list they stand in, under Shared with you. The note stays until it is shown or put away, or the pieces are opened.`,
      )}
    >
      <span className="truncate" title={text}>
        {text}
      </span>
      <button
        type="button"
        onClick={() => {
          onDismiss()
          onShow()
        }}
        className="al-cell border-l border-r-0 text-al-accent"
        data-testid="shared-note-show"
        {...infoProps(
          'Show',
          `Opens the list of saved sessions, where ${one ? 'the piece stands' : 'the pieces stand'} under Shared with you: to open ${one ? 'it' : 'one'}, to take a copy, or to take it off your list. This note goes.`,
        )}
      >
        Show
      </button>
      <button
        type="button"
        onClick={onDismiss}
        aria-label="Not now"
        className="al-cell w-5 border-l border-r-0 text-al-muted"
        data-testid="shared-note-dismiss"
        {...infoProps(
          'Not now',
          `Puts this note away. ${one ? 'The piece stays' : 'The pieces stay'} under Shared with you in the list of saved sessions, and ${one ? 'is' : 'are'} not said here again.`,
        )}
      >
        ×
      </button>
    </div>
  )
}
