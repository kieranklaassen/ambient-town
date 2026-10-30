// The account's library of sounds: the Library tab of the sound browser.
//
// The library is the account's, kept on the server, so it is the same list
// wherever the person is signed in: a sound added on the website is in the
// desktop app, and one added there is on the website. A page of the site is
// served with the list and asks the Rails app itself; the desktop app asks
// through its shell (`desktopSend` in session-account.ts). Either reads the
// list again when its window comes back to the front, which is how a sound
// added on one machine turns up on the other.
//
// A sound's audio is fetched from the address the server lists it with
// (`/library/12/audio`), the same in both: the desktop app's shell fetches
// that one from the account's server with the sign-in (`desktop/main.mjs`).

import { useCallback, useEffect, useRef, useState } from 'react'

import { ServerError, csrfToken, isRecord } from './saved-sessions'
import type { SampleItem } from './sample-library'

/** What the page asks the account's server about its library. Each answer but `list` is the list as it then stands. */
export interface LibraryServer {
  list(): Promise<SampleItem[]>
  /** Adds an audio file under `name`; with no name the server takes the file's. */
  add(name: string, file: File): Promise<SampleItem[]>
  remove(id: number): Promise<SampleItem[]>
}

const LIBRARY_PATH = '/library'

/** Whether the library can be added to now: it can, nobody is signed in, or the page has no server to ask. */
export type LibraryState = 'ready' | 'signed-out' | 'no-server'

/** Why nothing can be added or deleted, in a sentence, for each state but `ready`. */
export const LIBRARY_UNAVAILABLE: Record<Exclude<LibraryState, 'ready'>, string> = {
  'signed-out': 'Sign in to use your library.',
  'no-server': 'This needs an account. Choose Local under From to load your own files.',
}

function sampleFrom(value: unknown): SampleItem {
  if (!isRecord(value) || typeof value.id !== 'number' || typeof value.name !== 'string' || typeof value.url !== 'string') {
    throw new ServerError('The server answered with something that is not a sound of the library.', 200)
  }
  return { id: value.id, name: value.name, url: value.url }
}

function listFrom(value: unknown): SampleItem[] {
  if (!isRecord(value) || !Array.isArray(value.samples)) {
    throw new ServerError('The server answered with something that is not the library.', 200)
  }
  return value.samples.map(sampleFrom)
}

/** The account's library on the Rails app, reached with `fetch`, or with the desktop app's way to the same server. */
export function railsLibraryServer(send: typeof fetch = (input, init) => fetch(input, init)): LibraryServer {
  async function request(method: string, path: string, body?: FormData): Promise<SampleItem[]> {
    let response: Response
    try {
      response = await send(path, {
        method,
        credentials: 'same-origin',
        headers: { Accept: 'application/json', 'X-CSRF-Token': csrfToken() },
        ...(body === undefined ? {} : { body }),
      })
    } catch {
      throw new ServerError('The server could not be reached.', 0)
    }
    let answer: unknown = null
    try {
      answer = await response.json()
    } catch {
      // No body, or not JSON: the status says what happened.
    }
    if (response.ok) return listFrom(answer)
    const said = isRecord(answer) && typeof answer.error === 'string' ? answer.error : null
    throw new ServerError(said ?? `The server answered ${response.status}.`, response.status)
  }

  return {
    list: () => request('GET', LIBRARY_PATH),
    add(name, file) {
      const form = new FormData()
      form.set('name', name)
      form.set('audio', file, file.name)
      return request('POST', LIBRARY_PATH, form)
    },
    remove: (id) => request('DELETE', `${LIBRARY_PATH}/${id}`),
  }
}

/** The library as the page has it, and what the Library tab does to it. */
export interface AccountLibrary {
  samples: SampleItem[]
  state: LibraryState
  /** A sound is on its way to the library, or on its way out. */
  busy: boolean
  /** Why the last add or delete came to nothing; cleared by the next one. */
  error: string | null
  /** Adds a file; rejects with the server's sentence when it is refused. */
  add(name: string, file: File): Promise<void>
  /** Deletes a sound for good; rejects with the server's sentence when it is refused. */
  remove(id: number): Promise<void>
  /** Reads the list again: another machine may have added to it. */
  refresh(): void
}

interface Options {
  /** The list the page was served with: a page of the site has it at once, the desktop app has none. */
  served: SampleItem[]
  /** The account's server, or null where the page has none. */
  server: LibraryServer | null
  signedIn: boolean
  /** The page was served by the server it asks, which lists the library with the page: nothing is asked at first. */
  hosted: boolean
}

const NONE: SampleItem[] = []

export function useAccountLibrary({ served, server, signedIn, hosted }: Options): AccountLibrary {
  // What the server last said, beside the served list it replaced: a page served afresh has the newer word.
  const [listed, setListed] = useState<{ over: SampleItem[]; samples: SampleItem[] } | null>(null)
  const [busy, setBusy] = useState(0)
  const [error, setError] = useState<string | null>(null)
  // Answers come back in any order: only the one asked for last is the list.
  const asked = useRef(0)
  // The last add or delete asked: its answer is the list after it, whatever list was read meanwhile.
  const changed = useRef(0)
  const alive = useRef(true)
  useEffect(() => {
    alive.current = true
    return () => {
      alive.current = false
    }
  }, [])

  const take = useCallback(
    (turn: number, samples: SampleItem[], change = false) => {
      if (!alive.current || turn !== (change ? changed.current : asked.current)) return
      // A list read before this answer came is older than it.
      asked.current += 1
      setListed({ over: served, samples })
    },
    [served],
  )

  const refresh = useCallback(() => {
    if (!server || !signedIn) return
    const turn = ++asked.current
    // A list that could not be read leaves the one on the page: it is asked again at the next look.
    void server.list().then(
      (samples) => take(turn, samples),
      () => {},
    )
  }, [server, signedIn, take])

  // The desktop app is served no list: it asks once someone is signed in. Signed out, there is none to show.
  // A page of the site was served the list for who was signed in then: it asks only when that changes.
  const listedFor = useRef<boolean | null>(hosted ? signedIn : null)
  // The served list as it was at the last sign-out here: it was whoever signed out's, so the next to sign in is
  // shown none of it. A page served again has another list, which is for whoever the server then knew.
  const [left, setLeft] = useState<SampleItem[] | null>(null)
  useEffect(() => {
    if (hosted && listedFor.current === signedIn) return
    listedFor.current = signedIn
    if (signedIn) refresh()
    else {
      asked.current += 1
      changed.current = asked.current
      setListed(null)
      setLeft(served)
    }
  }, [hosted, signedIn, refresh, served])

  const change = useCallback(
    async (ask: (server: LibraryServer) => Promise<SampleItem[]>) => {
      if (!server) {
        // Kept for the tab as a refusal of the server's is: a page with no server has this library all the same.
        setError(LIBRARY_UNAVAILABLE['no-server'])
        throw new ServerError(LIBRARY_UNAVAILABLE['no-server'], 0)
      }
      const turn = ++asked.current
      changed.current = turn
      setBusy((count) => count + 1)
      setError(null)
      try {
        take(turn, await ask(server), true)
      } catch (failure) {
        const message = failure instanceof Error ? failure.message : 'The library could not be changed.'
        if (alive.current) setError(message)
        throw failure
      } finally {
        if (alive.current) setBusy((count) => count - 1)
      }
    },
    [server, take],
  )

  const add = useCallback((name: string, file: File) => change((library) => library.add(name, file)), [change])
  const remove = useCallback((id: number) => change((library) => library.remove(id)), [change])

  const samples = listed && listed.over === served ? listed.samples : signedIn && served !== left ? served : NONE
  return {
    samples,
    state: server === null ? 'no-server' : signedIn ? 'ready' : 'signed-out',
    busy: busy > 0,
    error,
    add,
    remove,
    refresh,
  }
}
