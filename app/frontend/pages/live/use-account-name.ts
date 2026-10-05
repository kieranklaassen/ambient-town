import { useCallback, useMemo, useRef, useState } from 'react'

import { accountAsk } from './account-ask'
import { accountFrom, isRecord, type Account } from './saved-sessions'

/** The name of the signed-in account: what a person sees of it in Settings and can do. */
export interface AccountName {
  /** The name as the server has it; null for an account that has given none. */
  name: string | null
  /** The server is being asked to keep a name. */
  busy: boolean
  /** What came of the last press when it changed nothing: why the server did not take the name. */
  note: string | null
  /** Gives the account this name. Resolves null once the server has kept it, or with why it did not. */
  save: (name: string) => Promise<string | null>
}

/** The Rails endpoint the name goes to. It answers with the account as the server has it now. */
export interface AccountNameServer {
  rename: (name: string) => Promise<Account>
}

const ACCOUNT_PATH = '/account'

/** The Rails app's own endpoint, asked as the signed-in person. A refusal is thrown with what the server said. */
export function railsAccountNameServer(send?: typeof fetch): AccountNameServer {
  const ask = accountAsk(send)
  return {
    async rename(name) {
      const answer = await ask('PATCH', ACCOUNT_PATH, { name })
      const account = accountFrom(isRecord(answer) ? answer.account : null)
      if (!account) throw new Error('The server did not say what the name is now.')
      return account
    },
  }
}

interface UseAccountNameOptions {
  /** Who is signed in, as the page knows it; null when nobody is. */
  account: Account | null
  /** Null where there is no account's server behind the page: the static build. */
  server: AccountNameServer | null
  /**
   * Told the account as the server answered it once a name is kept. Whatever
   * else holds who is signed in asks again here: the page its props, the
   * desktop app its shell, which knows the earlier name until it has looked.
   */
  onSaved?: (account: Account) => void
}

/**
 * The account's name, which other people are shown in place of its address.
 * It is set where an invitation is accepted and changed here. Null where
 * there is no account to name: no server, or nobody signed in.
 */
export function useAccountName({ account, server, onSaved }: UseAccountNameOptions): AccountName | null {
  // The name the server answered since the page was last told the account's name, which the page does not know yet.
  const [answered, setAnswered] = useState<{ name: string | null } | null>(null)
  const [busy, setBusy] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // Counts the asks: an answer that comes back after someone else has signed in is not theirs.
  const asks = useRef(0)
  const onSavedRef = useRef(onSaved)
  onSavedRef.current = onSaved

  // Who is signed in and the name the page knows for them, as last seen here. Another name for
  // the same person is the newer word. Another person has nothing of the one before: taken in
  // while rendering, not after, so that nothing of theirs reaches the screen.
  const who = account?.email ?? null
  const known = account?.name ?? null
  const [seen, setSeen] = useState({ who, known })
  if (seen.who !== who || seen.known !== known) {
    setSeen({ who, known })
    setAnswered(null)
    if (seen.who !== who) {
      asks.current += 1
      setBusy(false)
      setNote(null)
    }
  }

  const ask = useCallback((request: () => Promise<Account>): Promise<string | null> => {
    const mine = ++asks.current
    setBusy(true)
    setNote(null)
    return request()
      .then(
        (kept) => {
          if (mine === asks.current) {
            setAnswered({ name: kept.name })
            onSavedRef.current?.(kept)
          }
          return null
        },
        (error: unknown) => {
          const why = error instanceof Error ? error.message : 'The server did not answer. Try again.'
          if (mine === asks.current) setNote(why)
          return why
        },
      )
      .finally(() => {
        if (mine === asks.current) setBusy(false)
      })
  }, [])

  const name = answered ? answered.name : known
  return useMemo<AccountName | null>(
    () => (server && who !== null ? { name, busy, note, save: (given) => ask(() => server.rename(given)) } : null),
    [ask, busy, name, note, server, who],
  )
}
