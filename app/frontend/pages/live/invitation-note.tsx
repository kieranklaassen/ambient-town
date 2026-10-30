import { useEffect, useState } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

import type { Invitations } from './use-invitations'

/** How long Copy says Copied. */
const COPIED_MS = 1500

interface InvitationNoteProps {
  /** The owner's invitations; null for every other account, for which nothing is drawn. */
  invitations: Pick<Invitations, 'made' | 'dismiss'> | null
}

/**
 * One of the top bar's notes: an invitation was just made, and this is its
 * address, to copy and send on, since no mail goes out. It is the one place
 * the address shows, wherever the invitation was made from, and it stays
 * until it is put away, its invitation is cancelled or the page goes: the
 * address is held in memory alone, and nothing gives it again.
 */
export function InvitationNote({ invitations }: InvitationNoteProps) {
  const made = invitations?.made ?? null
  // The address Copy last put on the clipboard, for as long as it says so.
  const [copied, setCopied] = useState<string | null>(null)
  useEffect(() => {
    if (copied === null) return
    const timer = setTimeout(() => setCopied(null), COPIED_MS)
    return () => clearTimeout(timer)
  }, [copied])

  if (!invitations || !made) return null
  const { email, address } = made
  return (
    <div
      className="al-note-cells gap-1 pl-1.5 text-[10px] text-al-text"
      role="status"
      data-testid="invitation-note"
      {...infoProps(
        'Invitation made',
        `The address of the invitation for ${email}. Opened, it asks them for a name and a password; it works once, for a week. It shows only here and only now: copy it and send it on yourself, since the site sends no mail.`,
      )}
    >
      <span className="truncate" title={address}>
        Invitation for {email}: <span data-testid="invitation-address">{address}</span>
      </span>
      <button
        type="button"
        onClick={() =>
          void navigator.clipboard?.writeText(address).then(
            () => setCopied(address),
            // No clipboard here: the address is in the note's title to read off.
            () => {},
          )
        }
        className="al-cell border-l border-r-0 text-al-accent"
        data-testid="invitation-copy"
        {...infoProps(
          'Copy invitation',
          `Copies the invitation’s address, to send to ${email} by your own means. Whoever opens it first makes the account, so send it to them alone.`,
        )}
      >
        {copied === address ? 'Copied' : 'Copy'}
      </button>
      <button
        type="button"
        onClick={invitations.dismiss}
        aria-label="Close"
        className="al-cell w-5 border-l border-r-0 text-al-muted"
        data-testid="invitation-dismiss"
        {...infoProps(
          'Close',
          'Puts the address away for good. The invitation still waits. If the address was not copied, invite the same address again in Settings, which makes a new one in its place.',
        )}
      >
        ×
      </button>
    </div>
  )
}
