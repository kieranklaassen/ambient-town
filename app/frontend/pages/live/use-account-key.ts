import { useCallback, useMemo, useRef, useState } from 'react'

import { csrfToken } from './saved-sessions'

/** Whose key the agent on the server asks its model with, as the Rails app says it. Never the key. */
export interface AccountKeyStatus {
  /** `account` the account's own key, `server` the server's, null when there is none. */
  source: 'account' | 'server' | null
  /** How the account's own key ends, when it keeps one. */
  hint: string | null
  /** The account keeps a key the server can no longer read: it has to be put in again. */
  unreadable?: boolean
}

/**
 * The agent's model as the Rails app serves it to the page. `key` is null
 * where the model is not Anthropic's, so the account can keep no key for it.
 */
export interface ServedAgent {
  available: boolean
  model: string
  key?: AccountKeyStatus | null
}

/** The account's own API key for the agent, in the Rails app: what a signed-in person sees of it and can do. */
export interface AccountKey {
  status: AccountKeyStatus
  /** The server is being asked to keep or forget a key. */
  busy: boolean
  /** What came of the last press when it changed nothing: why the server did not keep what was given. */
  note: string | null
  /** Gives the account this key, in place of any it had. Resolves true once the server has kept it. */
  keep: (apiKey: string) => Promise<boolean>
  /** Has the account forget its key; the agent is back on the server's, if the server has one. */
  forget: () => Promise<void>
}

/** The Rails endpoint the key goes to. It answers with the agent as the page is served it, never with the key. */
export interface AccountKeyServer {
  keep: (apiKey: string) => Promise<ServedAgent>
  forget: () => Promise<ServedAgent>
}

export const AGENT_KEY_PATH = '/agent/key'

function servedAgentFrom(answer: unknown): ServedAgent | null {
  if (typeof answer !== 'object' || answer === null) return null
  const { available, model, key } = answer as Record<string, unknown>
  if (typeof available !== 'boolean' || typeof model !== 'string') return null
  if (typeof key !== 'object' || key === null) return { available, model, key: null }
  const { source, hint, unreadable } = key as Record<string, unknown>
  return {
    available,
    model,
    key: {
      source: source === 'account' || source === 'server' ? source : null,
      hint: typeof hint === 'string' ? hint : null,
      ...(unreadable === true ? { unreadable: true } : {}),
    },
  }
}

/** The Rails app's own endpoint, asked as the signed-in person. A refusal is thrown with what the server said. */
export function railsAccountKeyServer(send: typeof fetch = (input, init) => fetch(input, init)): AccountKeyServer {
  async function ask(method: 'POST' | 'DELETE', body?: unknown): Promise<ServedAgent> {
    let response: Response
    try {
      response = await send(AGENT_KEY_PATH, {
        method,
        credentials: 'same-origin',
        headers: { Accept: 'application/json', 'Content-Type': 'application/json', 'X-CSRF-Token': csrfToken() },
        ...(body === undefined ? {} : { body: JSON.stringify(body) }),
      })
    } catch {
      throw new Error('The server could not be reached. Nothing was changed.')
    }
    const answer = (await response.json().catch(() => null)) as unknown
    const served = response.ok ? servedAgentFrom(answer) : null
    if (served) return served
    const said = (answer as { error?: unknown } | null)?.error
    throw new Error(typeof said === 'string' ? said : `The server answered ${response.status}.`)
  }
  return {
    keep: (apiKey) => ask('POST', { api_key: apiKey }),
    forget: () => ask('DELETE'),
  }
}

/**
 * What the page was served, less what was one person's: whose key the agent
 * asks with when it is an account's own, how that key ends, and the agent it
 * made available. The server's own key is nobody's and stays.
 */
function ofNobody(served: ServedAgent): ServedAgent {
  const { key } = served
  if (!key || (key.source !== 'account' && key.hint === null && !key.unreadable)) return served
  return {
    ...served,
    available: served.available && key.source !== 'account',
    key: { source: key.source === 'server' ? 'server' : null, hint: null },
  }
}

interface UseAccountKeyOptions {
  /** The agent as the page was served it; undefined in the static build and the desktop app, which have no server. */
  served: ServedAgent | undefined
  /** Null where there is no Rails app behind the page. */
  server: AccountKeyServer | null
  signedIn: boolean
}

interface UseAccountKey {
  /** The agent as the server has it now: as served, or as its last answer to a key given or forgotten. */
  agent: ServedAgent | undefined
  /** Null where there is no account to keep a key with: no server, nobody signed in, or a model that takes none. */
  key: AccountKey | null
}

/**
 * The account's own key for the agent, in the Rails app. A signed-in person
 * pastes an Anthropic API key; it goes to the server once, is kept there
 * encrypted with their account, and never comes back: what the page holds is
 * whose key the agent asks with and how the account's own ends.
 */
export function useAccountKey({ served, server, signedIn }: UseAccountKeyOptions): UseAccountKey {
  // What the server answered since the page was last served, which the page's props do not know yet.
  const [answered, setAnswered] = useState<ServedAgent | null>(null)
  const [busy, setBusy] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // Counts the asks: an answer that comes back after a later one was asked is stale.
  const asks = useRef(0)

  // What the page was served and who was signed in, as last seen here. Served again (a sign-in,
  // a sign-out): the props are the newer word. And what the server answered one person is not the
  // next one's, should the page not be served again in between. Taken in while rendering, not
  // after: nothing of the person before reaches the screen, not for one frame.
  const [seen, setSeen] = useState({ served, signedIn })
  // The served word that is still about the person before: the page signed out after it was
  // served, quicker than it could be served again, and holds what was that person's.
  const [before, setBefore] = useState<ServedAgent | null>(null)
  if (seen.served !== served || seen.signedIn !== signedIn) {
    asks.current += 1
    setSeen({ served, signedIn })
    // Served again: the word is about whoever is signed in now, and nobody's before it. A
    // sign-out makes what is held the person before's, and it stays theirs through the next
    // sign-in; a sign-in the served word has not been through says nothing of a person's key.
    if (seen.served !== served) setBefore(null)
    else if (!signedIn) setBefore(served ?? null)
    setAnswered(null)
    setBusy(false)
    setNote(null)
  }

  const ask = useCallback((request: () => Promise<ServedAgent>): Promise<boolean> => {
    const mine = ++asks.current
    setBusy(true)
    setNote(null)
    return request()
      .then(
        (agent) => {
          if (mine === asks.current) setAnswered(agent)
          return true
        },
        (error: unknown) => {
          if (mine === asks.current) setNote(error instanceof Error ? error.message : 'The server did not answer. Try again.')
          return false
        },
      )
      .finally(() => {
        if (mine === asks.current) setBusy(false)
      })
  }, [])

  const agent = useMemo(
    () => answered ?? (served && served === before ? ofNobody(served) : served),
    [answered, before, served],
  )
  const status = signedIn ? (agent?.key ?? null) : null
  const key = useMemo<AccountKey | null>(
    () =>
      server && status
        ? {
            status,
            busy,
            note,
            keep: (apiKey) => ask(() => server.keep(apiKey)),
            forget: () => ask(() => server.forget()).then(() => {}),
          }
        : null,
    [ask, busy, note, server, status],
  )

  return { agent, key }
}
