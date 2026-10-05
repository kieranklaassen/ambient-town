import { csrfToken } from './saved-sessions'

/** One request of the account's server and what it answered, read as JSON; null where it answered with no body. */
type AccountAsk = (method: 'GET' | 'POST' | 'PATCH' | 'DELETE', path: string, body?: unknown) => Promise<unknown>

/** Why a request of the account's server came to nothing, as the page says it. */
export const whyNot = (error: unknown): string =>
  error instanceof Error ? error.message : 'The server did not answer. Try again.'

/**
 * What Settings asks the Rails app of the account itself, its name and the
 * invitations it makes, as the signed-in person. A refusal is thrown with
 * what the server said. `send` is `fetch` in a page of the site; the desktop
 * app hands in its shell's request, which adds the sign-in.
 */
export function accountAsk(send: typeof fetch = (input, init) => fetch(input, init)): AccountAsk {
  return async (method, path, body) => {
    let response: Response
    try {
      response = await send(path, {
        method,
        credentials: 'same-origin',
        headers: { Accept: 'application/json', 'Content-Type': 'application/json', 'X-CSRF-Token': csrfToken() },
        ...(body === undefined ? {} : { body: JSON.stringify(body) }),
      })
    } catch {
      throw new Error('The server could not be reached. Nothing was changed.')
    }
    const answer = (await response.json().catch(() => null)) as unknown
    if (response.ok) return answer
    const said = (answer as { error?: unknown } | null)?.error
    throw new Error(typeof said === 'string' ? said : `The server answered ${response.status}.`)
  }
}
