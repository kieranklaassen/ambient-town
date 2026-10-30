import { useEffect, useState, type FormEvent } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keysLine } from './info-keys'
import { savedWhen } from './saved-sessions'
import type { Invitation, Invitations } from './use-invitations'

/** Where an invitation stands, in a few words under its address. */
function invitationLine(invitation: Pick<Invitation, 'state' | 'expiresAt' | 'name'>): string {
  if (invitation.state === 'accepted') return invitation.name ? `Accepted · ${invitation.name}` : 'Accepted'
  if (invitation.state === 'expired') return 'Expired'
  const until = savedWhen(invitation.expiresAt)
  return until ? `Waiting · until ${until}` : 'Waiting'
}

/** The same at more length, for the info view. */
function invitationInfo({ email, state, name }: Invitation): string {
  if (state === 'accepted') {
    return `${email} accepted this invitation${name ? ` and goes by ${name} here` : ''}. The row stays as the record of how the account was made.`
  }
  if (state === 'expired') {
    return `The invitation for ${email} ran out before anyone accepted it, and its address opens nothing now. It goes from this list when the next invitation is made.`
  }
  return `An invitation for ${email} that nobody has accepted yet. Its address was shown once, when it was made: if it is lost, invite the same address again, which takes this one’s place.`
}

/** The line under the field: why the last press changed nothing, or that there is nothing to list yet. */
function listLine({ note, rows }: Pick<Invitations, 'note' | 'rows'>): { text: string; info: string } | null {
  if (note) return { text: note, info: 'What the server said to the last press, or to being asked for the list. Nothing was changed.' }
  if (rows === null) return { text: 'Asking the server…', info: 'The server is being asked which invitations there are.' }
  if (rows.length === 0) {
    return {
      text: 'No invitation has been made yet.',
      info: 'Nobody has been invited to this site yet. Type an email address in the field above and press Invite.',
    }
  }
  return null
}

/**
 * One row: the email address of the person to invite, and Invite. The field
 * is emptied once the server has made the invitation.
 */
function InvitationField({ invitations }: { invitations: Invitations }) {
  const [draft, setDraft] = useState('')
  const given = draft.trim()

  async function submit(event: FormEvent) {
    event.preventDefault()
    if (!given || invitations.busy) return
    if ((await invitations.make(given)) === null) setDraft('')
  }

  return (
    <form className="al-bar flex h-5 border-b border-al-border" onSubmit={(event) => void submit(event)}>
      <input
        // Text, and not an email field: what is no address is said in the server's sentence, in the panel.
        type="text"
        inputMode="email"
        autoComplete="off"
        autoCapitalize="off"
        autoCorrect="off"
        spellCheck={false}
        placeholder="Email address"
        aria-label="Email address to invite"
        value={draft}
        onChange={(event) => setDraft(event.target.value)}
        className="al-field min-w-0 flex-1"
        data-testid="invitation-email"
        {...infoProps(
          'Email address to invite',
          infoText(
            'The email address of the person to invite. An address that has an account here gets no invitation. The site sends no mail: the invitation’s address shows once, in a note at the top of the page, for you to send on.',
            keysLine('Enter'),
          ),
        )}
      />
      <button
        type="submit"
        disabled={!given || invitations.busy}
        className={`al-cell w-[60px] border-l border-r-0 ${given && !invitations.busy ? 'al-cell--on' : ''}`}
        data-testid="invitation-make"
        {...infoProps(
          'Invite',
          invitations.busy
            ? 'The server is being asked.'
            : given
              ? 'Makes an invitation for the address in the field, good once and for a week, in place of one that waited for it. Its address then shows once, in a note at the top of the page, to copy and send.'
              : 'Nothing is typed yet, so there is nobody to invite.',
        )}
      >
        {invitations.busy ? '…' : 'Invite'}
      </button>
    </form>
  )
}

/**
 * The invitations accounts are made by, for the site's owner: what an
 * account costs the server, a field to invite an address, and a row for each
 * invitation with where it stands and Cancel on one that waits. An
 * invitation's own address is never here: it shows once, in the page's note.
 */
export default function InvitationRows({ invitations }: { invitations: Invitations }) {
  const { look, rows } = invitations
  // Asked each time the panel opens: an invitation is accepted, or runs out, with nothing pressed here.
  useEffect(() => {
    void look()
  }, [look])

  const line = listLine(invitations)
  return (
    <>
      <p
        className="al-heading flex h-5 items-center border-b border-al-border px-1.5 text-al-dim"
        {...infoProps(
          'Invitations',
          'An account on this site is made by an invitation, and only you make them: one for an email address, good once and for a week. No mail is sent: you send the invitation’s address on yourself.',
        )}
      >
        Invitations
      </p>
      <p
        className="flex min-h-5 items-center border-b border-al-border px-1.5 py-0.5 text-[10px] text-al-muted"
        data-testid="invitation-cost"
        {...infoProps(
          'What an account costs',
          'An account keeps its pieces and their audio on this server’s disk, with no allowance of its own: one account can fill the disk, and removing that account is the remedy. The server’s API key stays yours alone: an invited account’s agent runs on a key of its own.',
        )}
      >
        Each account keeps its pieces and audio on this server, and nothing limits how much.
      </p>
      <InvitationField invitations={invitations} />
      {line && (
        <p
          className={`flex min-h-5 items-center border-b border-al-border px-1.5 py-0.5 text-[10px] ${invitations.note ? 'text-al-danger' : 'text-al-muted'}`}
          role="status"
          data-testid="invitation-status"
          {...infoProps('Invitations', line.info)}
        >
          {line.text}
        </p>
      )}
      {rows?.map((invitation) => (
        <div
          key={invitation.id}
          className="flex h-10 border-b border-al-border"
          data-testid="invitation"
          data-state={invitation.state}
          {...infoProps('Invitation', invitationInfo(invitation))}
        >
          <div className="flex min-w-0 flex-1 flex-col px-1.5" title={invitation.email}>
            <span className="flex h-5 items-center">
              <span className="min-w-0 truncate text-al-text" data-testid="invitation-for">
                {invitation.email}
              </span>
            </span>
            <span className="flex h-5 items-center">
              <span className="min-w-0 truncate text-[10px] text-al-muted" data-testid="invitation-state">
                {invitationLine(invitation)}
              </span>
            </span>
          </div>
          {invitation.state === 'waiting' && (
            <button
              type="button"
              onClick={() => void invitations.cancel(invitation.id)}
              disabled={invitations.busy}
              className="al-cell w-[60px] border-l border-r-0"
              data-testid="invitation-cancel"
              {...infoProps(
                'Cancel invitation',
                `Cancels the invitation for ${invitation.email}: its address opens nothing from then on. Nothing is sent to them.`,
              )}
            >
              Cancel
            </button>
          )}
        </div>
      ))}
    </>
  )
}
