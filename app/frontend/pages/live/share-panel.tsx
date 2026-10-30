import { useCallback, useEffect, useRef, useState, type FormEvent } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { PanelNote } from './header-panel'
import { keysLine } from './info-keys'
import { messageOf, savedWhen, type PieceShare, type SavedSummary } from './saved-sessions'
import type { SavedSessions } from './saved-sessions-contract'

/**
 * What the server answers an account with no name that shares a piece. The
 * panel says it in the address field's place, before anything is asked.
 */
const NAMELESS =
  'Sharing shows other people your name, and your account has none yet. Give it one under Your name in Settings.'

/** "1 person", "2 people": how many a session is shared with, as a sentence counts them. */
export function peopleCount(count: number): string {
  return count === 1 ? '1 person' : `${count} people`
}

/** Who a share is with, as its row says it: the person's name once they have opened the piece, a hint of the address until then. */
function sharedWith(share: PieceShare): string {
  return share.opened && share.name ? share.name : share.hint
}

interface SharePanelProps {
  sessions: Pick<SavedSessions, 'account' | 'shares' | 'share' | 'endShare'>
  /** The session of the account's own that is shared from here: its row in the list, with how many have it. */
  piece: Pick<SavedSummary, 'id' | 'name' | 'sharedWith'>
  /** Back to the list this panel stands in the place of. */
  onDone: () => void
}

/**
 * Sharing a session of the account's own, in the Open list's place: what the
 * other person can do with it, said before anything is shared, an address to
 * share it with, and who has it, each with End. An address that is typed
 * goes to the server once and is shown nowhere again: the list has the hint
 * of it the server gives, and the person's name once they have opened the
 * piece.
 */
export default function SharePanel({ sessions, piece, onDone }: SharePanelProps) {
  const [people, setPeople] = useState<PieceShare[] | null>(null)
  const [email, setEmail] = useState('')
  // What the server said of the last address shared with.
  const [said, setSaid] = useState<string | null>(null)
  const [error, setError] = useState<string | null>(null)
  // The share End was pressed on, while its question stands.
  const [asking, setAsking] = useState<number | null>(null)
  const [working, setWorking] = useState(false)
  const rootRef = useRef<HTMLDivElement>(null)
  const given = email.trim()
  const named = Boolean(sessions.account?.name)
  const { shares } = sessions
  const { id, name } = piece

  const list = useCallback(async () => setPeople(await shares(id)), [shares, id])
  useEffect(() => {
    void list().catch((failure: unknown) => setError(messageOf(failure)))
  }, [list])

  // The row counts who has the piece at every listing and ending of a share, whoever asked. Where that is not
  // the length of the list here, a share was made or ended from outside the panel (the agent, another window
  // once the page has looked), and the list is read again. Not while the panel asks: its own answer brings it.
  const counted = piece.sharedWith
  const listed = people?.length
  useEffect(() => {
    if (working || counted === undefined || listed === undefined || counted === listed) return
    void list().catch((failure: unknown) => setError(messageOf(failure)))
  }, [working, counted, listed, list])

  // It took the list's place, and the cell that was pressed went with the list: the focus comes here.
  useEffect(() => {
    rootRef.current?.querySelector<HTMLElement>('[data-autofocus]')?.focus()
  }, [])

  async function ask(doing: () => Promise<unknown>) {
    setWorking(true)
    setError(null)
    setSaid(null)
    try {
      await doing()
    } catch (failure) {
      setError(messageOf(failure))
    } finally {
      setAsking(null)
      setWorking(false)
    }
  }

  function submit(event: FormEvent) {
    event.preventDefault()
    if (!given || working) return
    void ask(async () => {
      const answer = await sessions.share(id, given)
      // Shown nowhere again: the list has a hint of it.
      setEmail('')
      setSaid(answer)
      await list()
    })
  }

  const end = (share: PieceShare) =>
    void ask(async () => {
      try {
        await sessions.endShare(id, share.id)
      } finally {
        // Refused too: a share that ended somewhere else meanwhile is off the list, and its End with it.
        await list()
      }
    })

  return (
    <div ref={rootRef} data-testid="piece-shares">
      <p className="flex h-5 items-center border-b border-al-border px-1.5 text-al-text">
        <span className="truncate">Share “{name}”</span>
      </p>
      <PanelNote>
        Whoever you share it with can open it, can save over it and can take recordings out of it. There is one copy
        for everyone, and no earlier version is kept. Their save stores its Library and Local sounds again as
        recordings in your account; a sound too long to store that way stops their save.
      </PanelNote>
      {named ? (
        <form
          className="al-bar flex h-5 border-b border-al-border"
          onSubmit={submit}
          data-testid="piece-share-form"
        >
          <input
            type="email"
            required
            autoComplete="off"
            autoCapitalize="off"
            spellCheck={false}
            placeholder="Their email address"
            aria-label="Email address to share with"
            value={email}
            onChange={(event) => setEmail(event.target.value)}
            className="al-field min-w-0 flex-1"
            data-autofocus
            data-testid="piece-share-email"
            {...infoProps(
              'Share with',
              infoText(
                `The email address of the account to share “${name}” with. No mail is sent, so tell them yourself. Once it is shared the address shows nowhere again: the list has a hint of it, and their name once they have opened the piece.`,
                keysLine('Enter'),
              ),
            )}
          />
          <button
            type="submit"
            disabled={!given || working}
            className={`al-cell w-[60px] border-l border-r-0 ${given && !working ? 'al-cell--on' : ''}`}
            data-testid="piece-share-submit"
            {...infoProps(
              'Share',
              working
                ? 'The server is being asked.'
                : given
                  ? `Shares “${name}” with this address. Its account finds the piece under Shared with you, and can open it, save over it and take a copy. The answer is the same whether or not the address has an account.`
                  : 'Type an email address first: a session is shared with the address of an account.',
            )}
          >
            {working ? '…' : 'Share'}
          </button>
        </form>
      ) : (
        <PanelNote testId="piece-share-nameless">{NAMELESS}</PanelNote>
      )}
      {said && <PanelNote testId="piece-share-said">{said}</PanelNote>}
      {error && (
        <PanelNote tone="error" testId="piece-share-error">
          {error}
        </PanelNote>
      )}
      <p className="al-heading flex h-5 items-center border-b border-al-border px-1.5 text-al-dim">Shared with</p>
      {people !== null &&
        (people.length === 0 ? (
          <PanelNote testId="piece-shares-empty">Nobody yet.</PanelNote>
        ) : (
          <ul className="max-h-[160px] overflow-y-auto bg-al-sunken">
            {people.map((share) => {
              const who = sharedWith(share)
              return asking === share.id ? (
                <li key={share.id} className="al-bar flex h-5 border-b border-al-border" data-testid="piece-share-ask">
                  <span className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-text">
                    Stop sharing with {who}?
                  </span>
                  <button
                    type="button"
                    onClick={() => end(share)}
                    disabled={working}
                    className="al-cell al-cell--on w-[60px] border-l"
                    data-testid="piece-share-yes"
                    {...infoProps(
                      'End share',
                      `Ends the share with ${who}: “${name}” leaves their list, and they can no longer open it or save it. What their browser holds stays theirs. You can share it with them again afterwards.`,
                    )}
                  >
                    End
                  </button>
                  <button
                    type="button"
                    onClick={() => setAsking(null)}
                    className="al-cell w-[60px] border-r-0"
                    {...infoProps('Cancel', 'Leaves the share as it is.')}
                  >
                    Cancel
                  </button>
                </li>
              ) : (
                <li
                  key={share.id}
                  className="al-bar flex h-5 items-center border-b border-al-border"
                  data-testid="piece-share"
                  {...infoProps(
                    'Shared with',
                    share.opened
                      ? `${who} has opened “${name}”: it is on their list under Shared with you, and they can open it, save over it and take a copy. End stops that.`
                      : `An address “${name}” is shared with, whose account has not opened it yet. Only a hint of the address shows; once they open the piece, their name stands here. End stops the share.`,
                  )}
                >
                  <span className="min-w-0 flex-1 truncate px-1.5 text-al-text" data-testid="piece-share-who">
                    {who}
                  </span>
                  <span className="shrink-0 px-1.5 font-mono text-[9px] text-al-dim">
                    {share.opened ? `since ${savedWhen(share.since)}` : 'not opened yet'}
                  </span>
                  <button
                    type="button"
                    onClick={() => setAsking(share.id)}
                    disabled={working}
                    aria-label={`End the share with ${who}`}
                    className="al-cell w-10 self-stretch border-l border-r-0 hover:text-al-danger"
                    data-testid="piece-share-end"
                    {...infoProps(
                      'End',
                      `Ends the share with ${who}, after asking: they can no longer open “${name}” or save it. What their browser holds stays theirs.`,
                    )}
                  >
                    End
                  </button>
                </li>
              )
            })}
          </ul>
        ))}
      <div className="al-bar flex h-5">
        <button
          type="button"
          onClick={onDone}
          className="al-cell flex-1 border-r-0"
          data-autofocus={named ? undefined : true}
          data-testid="piece-shares-done"
          {...infoProps('Done', 'Goes back to the list of saved sessions. The shares stay as they are.')}
        >
          Done
        </button>
      </div>
    </div>
  )
}
