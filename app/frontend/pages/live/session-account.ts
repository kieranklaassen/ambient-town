// The account, from the desktop app.
//
// The Rails app keeps saved sessions for whoever is signed in, and a page it
// serves asks it for them with `fetch` (saved-sessions.ts). The desktop app is
// no page of that site, so it asks through its shell (`desktop/account.mjs`):
// the shell signs in, keeps the sign-in, and makes each request. What comes
// back is the same server the page knows, so saving, opening and the takes of
// a session work as they do in a browser, and a session saved in one opens in
// the other. What the account publishes goes the same way (`desktopSend`):
// its pieces on the site's public place, and its SoundCloud, with the audio
// of either in slices.
//
// One thing the page does ask that server itself: its socket to the account's
// other stations (`station/cable.ts`). The shell says where the cable is
// (`cable`) and the page opens the socket there as a page of the site would,
// with no sign-in of its own to give: the shell adds it to the handshake as it
// leaves.

import { useCallback, useEffect, useRef, useState } from 'react'

import { ServerError, accountFrom, railsSessionServer, type Account, type SessionServer } from './saved-sessions'

/** What the shell says of the account: the server's name and address, whether it has ever answered, and who is signed in. */
export interface AccountStatus {
  server: string
  /** `https://ambient.town`: where a browser finds that server. */
  address?: string
  available: boolean
  account: Account | null
}

/** The shell's answer to one request: the status, the type of the body and its bytes. `status` 0 is no answer at all. */
interface ShellAnswer {
  status: number
  type: string
  body: Uint8Array
}

/** A file in a form, as the shell takes one: the field it is under, what it is called and is, and its bytes. */
interface ShellFile {
  field: string
  name: string
  type: string
  bytes: Uint8Array
}

interface ShellRequest {
  method: string
  path: string
  json?: string
  /** A form's fields, one given more than once as a list, and the files that go with them. */
  form?: { fields: Record<string, string | string[]>; files: ShellFile[] }
  /** A body sent as it is: a slice of a piece's audio. */
  bytes?: Uint8Array
}

/** `ambientLiveDesktop.account`, as the preload script exposes it. */
export interface DesktopAccount {
  status(): Promise<AccountStatus | null>
  look(): Promise<AccountStatus | null>
  signIn(email: string, password: string): Promise<{ account: Account } | { error: string; status: number } | null>
  signOut(): Promise<AccountStatus | null>
  request(request: ShellRequest): Promise<ShellAnswer | null>
  /**
   * Where the account's server takes a station's socket (`wss://…/cable`), or
   * null while nobody is signed in. It changes with who is signed in, so it is
   * asked again after signing in or out.
   */
  cable(): Promise<string | null>
}

/** The shell's account, in a desktop app that has a server to ask; null anywhere else. */
export function findDesktopAccount(): DesktopAccount | null {
  const candidate = (globalThis as { ambientLiveDesktop?: { account?: Partial<DesktopAccount> } }).ambientLiveDesktop
    ?.account
  return candidate &&
    typeof candidate.status === 'function' &&
    typeof candidate.look === 'function' &&
    typeof candidate.signIn === 'function' &&
    typeof candidate.signOut === 'function' &&
    typeof candidate.request === 'function' &&
    typeof candidate.cable === 'function'
    ? (candidate as DesktopAccount)
    : null
}

/**
 * What `fetch` was given to send, as the shell takes it: JSON as it is, a
 * form's fields and its files, or bytes as they are.
 */
async function shellRequest(path: string, init: RequestInit = {}): Promise<ShellRequest> {
  const request: ShellRequest = { method: init.method ?? 'GET', path }
  const { body } = init
  if (typeof body === 'string') return { ...request, json: body }
  if (typeof FormData !== 'undefined' && body instanceof FormData) {
    const fields: Record<string, string | string[]> = {}
    const files: ShellFile[] = []
    for (const [field, value] of body.entries()) {
      if (typeof value === 'string') {
        // A field given twice is a list: the tags of a piece.
        const before = fields[field]
        fields[field] = before === undefined ? value : [...(Array.isArray(before) ? before : [before]), value]
      } else {
        files.push({
          field,
          name: value.name,
          type: value.type || 'application/octet-stream',
          bytes: new Uint8Array(await value.arrayBuffer()),
        })
      }
    }
    return { ...request, form: { fields, files } }
  }
  if (typeof Blob !== 'undefined' && body instanceof Blob) {
    return { ...request, bytes: new Uint8Array(await body.arrayBuffer()) }
  }
  return request
}

/**
 * `fetch`, as the desktop app asks the account's server: every request goes
 * to the shell, which adds the sign-in. A request the shell could not get an
 * answer to fails as a `fetch` does when the network is down.
 */
export function desktopSend(shell: DesktopAccount): typeof fetch {
  return (async (input: RequestInfo | URL, init?: RequestInit) => {
    const answer = await shell.request(await shellRequest(String(input), init))
    if (!answer || answer.status === 0) throw new TypeError('The server could not be reached.')
    // A status that says there is no body takes none.
    const empty = answer.status === 204 || answer.status === 205 || answer.status === 304
    return new Response(empty ? null : (answer.body as Uint8Array<ArrayBuffer>), {
      status: answer.status,
      headers: answer.type ? { 'Content-Type': answer.type } : {},
    })
  }) as typeof fetch
}

/** The account's server as the desktop app reaches it, through the shell (`desktopSend`). */
export function desktopSessionServer(shell: DesktopAccount): SessionServer {
  const send = desktopSend(shell)

  /** The server with the sign-in left to the shell, and so the one it hands out for a piece. */
  const signedInByShell = (server: SessionServer): SessionServer => ({
    ...server,
    async signIn(email, password) {
      const answer = await shell.signIn(email, password)
      if (!answer) throw new ServerError('The app has no account to sign in to.', 0)
      if ('error' in answer) throw new ServerError(answer.error, answer.status)
      const account = accountFrom(answer.account)
      if (!account) throw new ServerError('The server did not say who signed in.', 200)
      return account
    },
    async signOut() {
      await shell.signOut()
    },
    forPiece: (id) => signedInByShell(server.forPiece(id)),
  })

  return signedInByShell(railsSessionServer(send))
}

export interface DesktopAccountState {
  /** The account's server through the shell; null in a browser. */
  server: SessionServer | null
  /** The server has answered at some time, or someone is signed in: there is an account to offer. */
  reachable: boolean
  /** Who the shell is signed in as. */
  account: Account | null
  /** The server as a person would name it: "ambient.town". */
  serverName: string | null
  /** Where a browser finds that server: "https://ambient.town". */
  serverAddress: string | null
  /** Asks the shell again: after signing in or out, and when the window comes back to the front. */
  look: () => void
}

/**
 * The desktop app's account: what the shell knows at once (who signed in at
 * an earlier launch), then what the server says when asked. Until the server
 * has answered once, on this launch or an earlier one, there is no account to
 * offer and nothing in the app says there might be.
 */
export function useDesktopAccount(shell: DesktopAccount | null): DesktopAccountState {
  const [server] = useState(() => (shell ? desktopSessionServer(shell) : null))
  const [status, setStatus] = useState<AccountStatus | null>(null)
  const alive = useRef(true)
  useEffect(() => {
    alive.current = true
    return () => {
      alive.current = false
    }
  }, [])

  const take = useCallback((next: AccountStatus | null) => {
    // Read once, as it is told: a shell from before accounts had more than an address says the address alone.
    if (alive.current && next) setStatus({ ...next, account: accountFrom(next.account) })
  }, [])

  const look = useCallback(() => {
    void shell?.look().then(take, () => {})
  }, [shell, take])

  useEffect(() => {
    if (!shell) return
    // What it has on file first, which costs nothing; then the server's word.
    void shell
      .status()
      .then(take, () => {})
      .then(look)
  }, [shell, take, look])

  return {
    server,
    reachable: status !== null && (status.available || status.account !== null),
    account: status?.account ?? null,
    serverName: status?.server ?? null,
    serverAddress: status?.address ?? null,
    look,
  }
}
