import { useMemo, useRef, useState } from 'react'

import { accountAsk } from './account-ask'
import { isRecord, type Account } from './saved-sessions'

/** An invitation to make an account, as the site's owner is shown it. Its address is not in it. */
export interface Invitation {
  id: number
  /** The address it was made for. */
  email: string
  /** It waits to be accepted, made an account, or ran out before anyone accepted it. */
  state: 'waiting' | 'accepted' | 'expired'
  /** When it runs out, as the server wrote it. */
  expiresAt: string
  /** The name of the account it made, once accepted and while that account has one. */
  name: string | null
}

/**
 * An invitation as the server answers it when it is made, the one time its
 * address is said. The address ends in the token that opens the invitation:
 * it is held in memory, shown once, and written nowhere.
 */
export interface MadeInvitation extends Invitation {
  address: string
}

/** The invitations of the site, for its owner: what is shown of them in Settings and can be done. */
export interface Invitations {
  /** The invitations there are, the newest first; null until the server has said. */
  rows: readonly Invitation[] | null
  /** The server is being asked to make or cancel one. */
  busy: boolean
  /** What came of the last press when it changed nothing: why the server made, cancelled or listed none. */
  note: string | null
  /** The invitation just made, with its address, until it is put away, cancelled or the page goes. */
  made: MadeInvitation | null
  /** Asks the server which invitations there are. Resolves with them, or null where it would not say. */
  look: () => Promise<readonly Invitation[] | null>
  /** Invites an address, in place of an invitation that waited for it. Resolves null once made, or with why not. */
  make: (email: string) => Promise<string | null>
  /** Cancels an invitation that waits. Resolves null once cancelled, or with why not. */
  cancel: (id: number) => Promise<string | null>
  /** Puts the made invitation's address away. Nothing gives it again. */
  dismiss: () => void
}

/** The Rails endpoints the invitations are asked of. Only the answer to making one carries an address. */
export interface InvitationServer {
  list: () => Promise<Invitation[]>
  make: (email: string) => Promise<MadeInvitation>
  cancel: (id: number) => Promise<void>
}

const INVITATIONS_PATH = '/invitations'

function invitationFrom(value: unknown): Invitation | null {
  if (!isRecord(value)) return null
  const { id, email_address: email, state, expires_at: expiresAt, name } = value
  if (typeof id !== 'number' || typeof email !== 'string') return null
  if (state !== 'waiting' && state !== 'accepted' && state !== 'expired') return null
  return {
    id,
    email,
    state,
    expiresAt: typeof expiresAt === 'string' ? expiresAt : '',
    name: typeof name === 'string' ? name : null,
  }
}

/** The Rails app's own endpoints, asked as the signed-in person. A refusal is thrown with what the server said. */
export function railsInvitationServer(send?: typeof fetch): InvitationServer {
  const ask = accountAsk(send)
  return {
    async list() {
      const answer = await ask('GET', INVITATIONS_PATH)
      const listed = isRecord(answer) && Array.isArray(answer.invitations) ? answer.invitations : []
      return listed.flatMap((each) => invitationFrom(each) ?? [])
    },
    async make(email) {
      const answer = await ask('POST', INVITATIONS_PATH, { email_address: email })
      const invitation = invitationFrom(answer)
      const address = isRecord(answer) ? answer.address : null
      if (!invitation || typeof address !== 'string') {
        throw new Error('The server did not give the invitation’s address.')
      }
      return { ...invitation, address }
    },
    async cancel(id) {
      await ask('DELETE', `${INVITATIONS_PATH}/${id}`)
    },
  }
}

interface UseInvitationsOptions {
  /** Who is signed in, as the page knows it; null when nobody is. */
  account: Account | null
  /** Null where there is no account's server behind the page: the static build. */
  server: InvitationServer | null
}

const whyNot = (error: unknown) => (error instanceof Error ? error.message : 'The server did not answer. Try again.')

/**
 * The invitations accounts are made by, for the one account that makes them:
 * the site's owner. No mail goes out, so the address of an invitation just
 * made is held here for the page to show once, in a note of its own, and is
 * gone with the page. Null for every other account, and where nobody is
 * signed in or there is no server.
 */
export function useInvitations({ account, server }: UseInvitationsOptions): Invitations | null {
  const [rows, setRows] = useState<readonly Invitation[] | null>(null)
  const [made, setMade] = useState<MadeInvitation | null>(null)
  const [busy, setBusy] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // Counts who has been signed in: an answer that comes back after the owner signed out is nobody's.
  const era = useRef(0)

  // Signed out, or someone else signed in: nothing that was held is theirs, the address least
  // of all. Taken in while rendering, not after, so that none of it reaches the screen.
  const who = account?.invites ? account.email : null
  const [seen, setSeen] = useState(who)
  if (seen !== who) {
    era.current += 1
    setSeen(who)
    setRows(null)
    setMade(null)
    setBusy(false)
    setNote(null)
  }

  const asked = useMemo(() => {
    if (!server) return null

    /** Makes or cancels: the buttons wait meanwhile, and a refusal is said in the server's words. */
    function change<T>(request: () => Promise<T>, took: (answer: T) => void): Promise<string | null> {
      const mine = era.current
      setBusy(true)
      setNote(null)
      return request()
        .then(
          (answer) => {
            if (mine === era.current) took(answer)
            return null
          },
          (error: unknown) => {
            if (mine === era.current) setNote(whyNot(error))
            return whyNot(error)
          },
        )
        .finally(() => {
          if (mine === era.current) setBusy(false)
        })
    }

    return {
      // Reading the list holds nothing up.
      look: (): Promise<readonly Invitation[] | null> => {
        const mine = era.current
        setNote(null)
        return server.list().then(
          (listed) => {
            if (mine === era.current) setRows(listed)
            return listed
          },
          (error: unknown) => {
            if (mine === era.current) setNote(whyNot(error))
            return null
          },
        )
      },
      make: (given: string) =>
        change(
          () => server.make(given),
          (invitation) => {
            setMade(invitation)
            // Its row is the invitation without its address, and the server put it in place of
            // one that waited for the same address.
            const { id, email, state, expiresAt, name } = invitation
            setRows((before) => [
              { id, email, state, expiresAt, name },
              ...(before ?? []).filter((row) => row.id !== id && (row.email !== email || row.state === 'accepted')),
            ])
          },
        ),
      cancel: (id: number) =>
        change(
          () => server.cancel(id),
          () => {
            setRows((before) => before?.filter((row) => row.id !== id) ?? null)
            // The address on the screen opens nothing once its invitation is cancelled.
            setMade((shown) => (shown?.id === id ? null : shown))
          },
        ),
      dismiss: () => setMade(null),
    }
  }, [server])

  return useMemo<Invitations | null>(
    () => (asked && who !== null ? { rows, busy, note, made, ...asked } : null),
    [asked, busy, made, note, rows, who],
  )
}
