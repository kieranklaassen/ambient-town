import { OWN } from './copy'

/** Where the account's own side of the published pieces is (PublishedPiecesController). */
const PUBLISHED_PATH = '/published'

/** What the page draws of the visitor's own pieces. A new object whenever something changes, so React can hold it. */
export interface Owned {
  /** The slugs of the pieces that are the visitor's to delete: none for a stranger, and none until the server has said. */
  mine: ReadonlySet<string>
  /** The slugs of the pieces deleted from this page, which it stops showing before the server's list is read again. */
  gone: ReadonlySet<string>
  /** What the foot of the window says of the last delete, until the next visit. */
  said: string | null
}

const NOTHING: Owned = { mine: new Set(), gone: new Set(), said: null }

export type Own = ReturnType<typeof createOwn>

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

/**
 * Which of the published pieces are the visitor's own, and the way to delete one. The pages
 * are the same for everyone, rendered on the server and kept, so nothing in them says whose
 * a piece is: the page asks once it is drawn, with the visitor's sign-in, and a stranger is
 * answered with none. An account is also handed the token a delete is sent with, which
 * these pages are written without. The server is reached with `fetch`, so nothing
 * navigates and what plays carries on.
 */
export function createOwn(send: typeof fetch = (input, init) => fetch(input, init)) {
  let state = NOTHING
  /** The uid the account knows each of its pieces by, by the slug the page knows it by. */
  const uids = new Map<string, string>()
  let token: string | null = null
  let asked = false
  const listening = new Set<() => void>()

  const set = (change: Partial<Owned>) => {
    state = { ...state, ...change }
    for (const changed of listening) changed()
  }

  return {
    subscribe(changed: () => void): () => void {
      listening.add(changed)
      return () => {
        listening.delete(changed)
      }
    },

    /** The same object until something changes. */
    owned: (): Owned => state,

    /**
     * Asks the server which pieces are the visitor's, once for as long as the pages are open.
     * Whatever goes wrong leaves the pages as a stranger has them.
     */
    async ask(): Promise<void> {
      if (asked) return
      asked = true
      try {
        const response = await send(`${PUBLISHED_PATH}/mine`, { credentials: 'same-origin', headers: { Accept: 'application/json' } })
        if (!response.ok) return
        const answer = (await response.json()) as unknown
        if (!isRecord(answer) || !Array.isArray(answer.pieces) || typeof answer.token !== 'string') return
        for (const piece of answer.pieces) {
          if (isRecord(piece) && typeof piece.slug === 'string' && typeof piece.uid === 'string') uids.set(piece.slug, piece.uid)
        }
        token = answer.token
        if (uids.size > 0) set({ mine: new Set(uids.keys()) })
      } catch {
        // No answer, or one that is not JSON: nothing is marked as the visitor's.
      }
    },

    /**
     * Deletes one of the visitor's pieces: its row, its file and its covers go from the
     * server, and its address answers 404 from then on. A piece the server no longer has,
     * deleted in the instrument or in another tab, is deleted. Any other refusal is thrown
     * as a sentence to show, and the piece stays.
     */
    async remove(slug: string): Promise<void> {
      const uid = uids.get(slug)
      if (uid === undefined || token === null) throw new Error(OWN.notYours)
      let response: Response
      try {
        response = await send(`${PUBLISHED_PATH}/${encodeURIComponent(uid)}`, {
          method: 'DELETE',
          credentials: 'same-origin',
          headers: { Accept: 'application/json', 'X-CSRF-Token': token },
        })
      } catch {
        throw new Error(OWN.unreachable)
      }
      if (!response.ok && response.status !== 404) {
        // Signed out since the page was drawn: the server says so in the instrument's words, for its panel.
        if (response.status === 401) throw new Error(OWN.signedOut)
        let said: unknown = null
        try {
          said = await response.json()
        } catch {
          // No body, or not JSON: the status says what happened.
        }
        throw new Error(isRecord(said) && typeof said.error === 'string' ? said.error : OWN.answered(response.status))
      }
      uids.delete(slug)
      set({ mine: new Set(uids.keys()), gone: new Set([...state.gone, slug]) })
    },

    /** What the foot of the window says, or nothing. */
    say(said: string | null) {
      if (state.said !== said) set({ said })
    },
  }
}
