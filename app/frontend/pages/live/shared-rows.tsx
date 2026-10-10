import { useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { PanelNote } from './header-panel'
import { savedWhen, type PieceCopy, type SharedSummary } from './saved-sessions'
import type { SavedSessions } from './saved-sessions-contract'

/** Whose a shared piece is and how it stands, in the line under its name. */
function aboutLine(row: SharedSummary): string {
  const when = savedWhen(row.updatedAt)
  const saver = row.savedBy?.you ? ' by you' : row.savedBy?.name ? ` by ${row.savedBy.name}` : ''
  return `From ${row.by} · saved${when ? ` ${when}` : ''}${saver}${row.opened ? '' : ' · not opened yet'}`
}

/** What the panel notes of a copy: the name it was given, and the sounds it was made without. */
function copiedNote(copy: PieceCopy): string {
  const made = `Copied as “${copy.name}”, a session of your own.`
  if (copy.leftOut.length === 0) return made
  const names = copy.leftOut.map((name) => (name === '' ? 'one with no name' : `“${name}”`))
  const count = names.length === 1 ? 'One sound was' : `${names.length} sounds were`
  return `${made} ${count} left out, which the owner’s account no longer has: ${names.join(', ')}.`
}

interface SharedRowsProps {
  sessions: Pick<SavedSessions, 'shared' | 'current' | 'unsaved' | 'busy' | 'open' | 'copyShared' | 'leaveShared'>
  /**
   * Does what a row was pressed for, as the list of the account's own
   * sessions does it: what goes wrong is said in the panel's line, and
   * `close` shuts the panel once it is done. Answers what was done, or null
   * when it was refused.
   */
  run: <T>(action: () => Promise<T>, close: boolean) => Promise<T | null>
}

/**
 * Shared with you, under the account's own sessions in the Open list: the
 * pieces other people share with the account, each with whose it is and who
 * saved it last. One is opened, copied as a session of the account's own, or
 * taken off the list, which ends that share. Its name and the deleting of it
 * are its owner's, so neither is here. Nothing is drawn while nothing is
 * shared with the account.
 */
export default function SharedRows({ sessions, run }: SharedRowsProps) {
  const [asking, setAsking] = useState<{ id: number; what: 'open' | 'remove' } | null>(null)
  const [copied, setCopied] = useState<PieceCopy | null>(null)
  const { shared, current } = sessions
  if (!shared || shared.length === 0) return null
  const disabled = sessions.busy !== null

  async function answer<T>(action: () => Promise<T>, close: boolean): Promise<T | null> {
    const done = await run(action, close)
    setAsking(null)
    return done
  }

  function open(row: SharedSummary) {
    // Nothing to lose: it opens at once.
    if (!sessions.unsaved) return void answer(() => sessions.open(row.id), true)
    setAsking({ id: row.id, what: 'open' })
  }

  async function copy(row: SharedSummary) {
    setCopied(null)
    const made = await answer(() => sessions.copyShared(row.id), false)
    if (made) setCopied(made)
  }

  return (
    <div data-testid="shared-sessions">
      <p className="al-heading flex h-5 items-center border-b border-al-border px-1.5 text-al-dim">Shared with you</p>
      {copied && <PanelNote testId="shared-session-copied">{copiedNote(copied)}</PanelNote>}
      <ul className="max-h-[200px] overflow-y-auto bg-al-sunken">
        {shared.map((row) => {
          const onField = current?.id === row.id
          const what = asking?.id === row.id ? asking.what : null
          const about = aboutLine(row)
          return (
            <li key={row.id} className="border-b border-al-border" data-testid="shared-session">
              {what ? (
                <div className="al-bar flex h-5" data-testid="shared-session-ask">
                  <span className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-text">
                    {what === 'open' ? 'Drop the unsaved changes?' : `Remove it? It stays with ${row.by}.`}
                  </span>
                  <button
                    type="button"
                    onClick={() =>
                      void answer<unknown>(
                        () => (what === 'open' ? sessions.open(row.id) : sessions.leaveShared(row.id)),
                        what === 'open',
                      )
                    }
                    disabled={disabled}
                    className="al-cell al-cell--on w-[60px] border-l"
                    data-testid="shared-session-yes"
                    {...(what === 'open'
                      ? infoProps(
                          'Open',
                          `Opens “${row.name}” in place of what is on the field. The changes on the field that were not saved are lost.`,
                        )
                      : infoProps(
                          'Remove',
                          `Takes “${row.name}” off your list and ends the share: you can no longer open it or save it. The piece stays with ${row.by}, who can share it again.${
                            onField ? ' What is on the field stays, saved nowhere in your account.' : ''
                          }`,
                        ))}
                  >
                    {what === 'open' ? 'Open' : 'Remove'}
                  </button>
                  <button
                    type="button"
                    onClick={() => setAsking(null)}
                    className="al-cell w-[60px] border-r-0"
                    {...infoProps(
                      'Cancel',
                      what === 'open' ? 'Leaves the field as it is and opens nothing.' : 'Leaves the piece on your list.',
                    )}
                  >
                    Cancel
                  </button>
                </div>
              ) : (
                <div className="al-bar flex h-5">
                  <button
                    type="button"
                    onClick={() => open(row)}
                    disabled={disabled}
                    title={
                      onField
                        ? 'This is the piece on the field. Open it again to go back to how it was saved.'
                        : `Open “${row.name}”`
                    }
                    className={`al-tab min-w-0 flex-1 gap-1.5 border-b-0 ${onField ? 'text-al-text' : ''}`}
                    data-testid="shared-session-open"
                    {...infoProps(
                      'Shared session',
                      infoText(
                        onField
                          ? `The piece on the field, which ${row.by} shares with you. A press goes back to how it was last saved.`
                          : `A piece ${row.by} shares with you. A press opens it in place of what is on the field, with its sounds; a save from here then replaces the one copy for everyone.`,
                        'It asks first when the field has changes that were not saved.',
                      ),
                    )}
                  >
                    <span
                      className={`size-1.5 shrink-0 ${onField ? 'bg-al-accent' : 'bg-transparent'}`}
                      aria-hidden="true"
                    />
                    <span className="min-w-0 flex-1 truncate">{row.name}</span>
                  </button>
                  <button
                    type="button"
                    onClick={() => void copy(row)}
                    disabled={disabled}
                    aria-label={`Copy ${row.name}`}
                    className="al-cell w-10 border-l border-r-0"
                    data-testid="shared-session-copy"
                    {...infoProps(
                      'Copy',
                      `Makes a session of your own from “${row.name}” as it was last saved, under its name or the next one that is free. The piece stays ${row.by}’s, and the field stays as it is. A sound the owner’s account no longer has is left out, and named here.`,
                    )}
                  >
                    Copy
                  </button>
                  <button
                    type="button"
                    onClick={() => setAsking({ id: row.id, what: 'remove' })}
                    disabled={disabled}
                    aria-label={`Remove ${row.name} from your list`}
                    className="al-cell w-[50px] border-l border-r-0 hover:text-al-danger"
                    data-testid="shared-session-remove"
                    {...infoProps(
                      'Remove',
                      `Takes “${row.name}” off your list, after asking, which ends the share: you can no longer open it or save it. The piece stays with ${row.by}.`,
                    )}
                  >
                    Remove
                  </button>
                </div>
              )}
              <p className="truncate pr-1.5 pl-[18px] text-[10px] leading-5 text-al-dim" title={about}>
                {about}
              </p>
            </li>
          )
        })}
      </ul>
    </div>
  )
}
