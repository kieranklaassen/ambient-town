// The account's server in memory, for tests of signing in and of the sessions
// saved to an account: what the Rails app keeps and answers, its refusals
// included (`saved-sessions.ts` is what asks it).
//
// Two people have an account on it. The page is answered as one of them, and
// a test has the other do what they would on a page of their own through
// `as`: save a piece, share it, save it again, end the share. As it is made
// it answers the way a server from before pieces were shared does, which is
// what most tests of saved sessions stand on; `shares: true` is the server
// that shares.

import {
  ServerError,
  SessionConflict,
  ShareEnded,
  type Account,
  type PieceCopy,
  type PieceShare,
  type SavedBy,
  type SavedLists,
  type SavedSession,
  type SavedSummary,
  type SessionDraft,
  type SessionServer,
} from '@/pages/live/saved-sessions'

/** One of the two people the server knows: the one most tests sign in as, and a second. */
export type FakePerson = 'me' | 'other'

/** The first person as a server from before accounts had a name says who is signed in. */
export const OWNER: Account = { email: 'kieran@example.com', name: null, id: null, invites: false }
/** What either of the two signs in with. */
export const PASSWORD = 'ambient-live'

/** A share as the server keeps it: against an address, and kept once it was opened, so that its ending can be told. */
export interface FakeShare {
  id: number
  piece: number
  email: string
  since: string
  /** Opened or saved by the person since it was last made. */
  opened: boolean
  /** An account opened it at some time: it stays with that account when it is ended and made again. */
  stays: boolean
  ended: boolean
}

/** What each person's account holds of audio, by uid, as it was uploaded: of takes, and of Local and Library sounds. */
interface HeldAudio {
  audio: Map<string, ArrayBuffer>
  soundFiles: Map<string, Uint8Array>
}

const OWNERS_ALONE = 'Only the person whose piece this is can do that.'
const NO_ID_OF_ITS_OWN = 'A take sent to a piece that is shared with you goes by an id of its own.'
/** A UUID: the one form of uid a take is kept under from anyone but the piece's owner. */
const UUID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/

/**
 * The account as the Rails app keeps it: sessions by id, a name used once, a
 * sign-in that can lapse. With `shares` it is the server that shares pieces:
 * it names the account that answers, says who saved a piece last, lists what
 * is shared with whom, and keeps a shared piece's audio with its owner.
 */
export function fakeServer({ signedIn = true, shares = false }: { signedIn?: boolean; shares?: boolean } = {}) {
  const people: Record<FakePerson, Account> = {
    me: { email: OWNER.email, name: 'Kieran', id: '2f6b1c9a4e7d3058', invites: true },
    other: { email: 'robin@example.com', name: 'Robin', id: '9d04e7a1c35b628f', invites: false },
  }
  // Every piece, whoever's it is. One a test puts here itself is the first person's.
  const kept = new Map<number, SavedSession>()
  const about = new Map<number, { owner: FakePerson; saver: FakePerson | null }>()
  const held: Record<FakePerson, HeldAudio> = {
    me: { audio: new Map(), soundFiles: new Map() },
    other: { audio: new Map(), soundFiles: new Map() },
  }
  let standing: FakeShare[] = []
  let lastId = 0
  let lastShare = 0
  let clock = 0
  const state = {
    signedIn,
    down: false,
    // False is a server from before it kept audio files.
    keepsSoundFiles: true,
    // False is a server from before pieces were shared: set while a test runs, the site was rolled back.
    shares,
    /** Who the page is answered as. */
    who: 'me' as FakePerson,
    /** Set, every request of the page is refused with it, as the early-access gate refuses a browser without its pass. */
    gate: null as string | null,
  }
  const calls: string[] = []
  // What a test wants done just before the server takes a call of the page's.
  const first = new Map<string, () => void>()

  const when = () => new Date(Date.UTC(2026, 9, 2, 4, 0, ++clock)).toISOString()
  const copyOf = <T,>(value: T): T => JSON.parse(JSON.stringify(value)) as T
  const ownerOf = (id: number): FakePerson => about.get(id)?.owner ?? 'me'
  const row = ({ id, name, updatedAt, revision }: SavedSession): SavedSummary => ({ id, name, updatedAt, revision })
  const latestFirst = (pieces: SavedSession[]) => pieces.sort((a, b) => b.updatedAt.localeCompare(a.updatedAt))
  const savedBy = (id: number, asking: FakePerson): SavedBy | null => {
    const saver = about.get(id)?.saver ?? null
    return saver === null ? null : { name: people[saver].name, you: saver === asking }
  }
  const sharesOf = (id: number) => standing.filter((share) => share.piece === id)
  /** One no account ever opened goes altogether; one that stays with an account is kept, so that the person is told it ended. */
  const end = (share: FakeShare) => {
    if (share.stays) share.ended = true
    else standing = standing.filter((entry) => entry !== share)
  }
  /** Its owner is shown the person's name from here on. */
  const opening = (share: FakeShare | null | undefined) => {
    if (share) Object.assign(share, { opened: true, stays: true })
  }
  const gone = (who: FakePerson) =>
    new ServerError('That saved session is gone.', 404, state.shares ? people[who].id : null)
  /** What a server from before pieces were shared answers where it has no such place. */
  const noSuchPlace = () => new ServerError('The server answered 404.', 404)

  /** The piece for its owner and for a person it is shared with (`share` is theirs); refused for everyone else. */
  const reach = (id: number, who: FakePerson) => {
    const piece = kept.get(id)
    if (piece && ownerOf(id) === who) return { piece, share: null }
    if (state.shares) {
      const theirs = sharesOf(id).filter((share) => share.email === people[who].email)
      const share = theirs.find((entry) => !entry.ended)
      if (piece && share) return { piece, share }
      // Shared with them once, and no longer: whether the share was ended or the piece is gone.
      if (theirs.length > 0) throw new ShareEnded('This piece is no longer shared with you.', id)
    }
    throw gone(who)
  }
  /** The same, for what only its owner does. */
  const owned = (id: number, who: FakePerson) => {
    if (!state.shares) throw noSuchPlace()
    const found = reach(id, who)
    if (found.share) throw new ServerError(OWNERS_ALONE, 403)
    return found
  }

  /**
   * The server as it answers `person`. `enter` is run as each call arrives,
   * and `signs` is what signing in and out go through. With `piece`, audio is
   * asked for through that piece and kept with its owner.
   */
  function serverAs(
    person: () => FakePerson,
    enter: (call: string) => void,
    signs: Pick<SessionServer, 'signIn' | 'signOut'>,
  ): SessionServer {
    const pieces = new Map<number, SessionServer>()
    const at = (through: number | null): SessionServer => {
      const said = (call: string) => (through === null ? call : `piece ${through}: ${call}`)
      /** Where the audio asked for here is kept, and what of it the saved piece names. */
      const audio = (kind: 'takes' | 'files') => {
        if (through === null) return { store: held[person()], named: null }
        if (!state.shares) throw noSuchPlace()
        const { piece } = reach(through, person())
        const named = new Set(piece[kind].map((entry) => (entry as { uid?: unknown }).uid))
        return { store: held[ownerOf(through)], named }
      }
      return {
        ...signs,
        async list(): Promise<SavedLists> {
          enter('list')
          const who = person()
          const mine = latestFirst([...kept.values()].filter((piece) => ownerOf(piece.id) === who))
          // From before pieces were shared: nothing is shared, and it does not say which account it is.
          if (!state.shares) return { own: mine.map(row), shared: null, account: null }
          const live = (id: number) => sharesOf(id).filter((share) => !share.ended)
          const theirs = latestFirst([...kept.values()].filter((piece) => ownerOf(piece.id) !== who))
          return {
            own: mine.map((piece) => ({ ...row(piece), savedBy: savedBy(piece.id, who), sharedWith: live(piece.id).length })),
            shared: theirs.flatMap((piece) => {
              const share = live(piece.id).find((entry) => entry.email === people[who].email)
              if (!share) return []
              const by = people[ownerOf(piece.id)].name ?? ''
              return [{ ...row(piece), by, savedBy: savedBy(piece.id, who), opened: share.opened }]
            }),
            account: people[who].id,
          }
        },
        async open(id) {
          enter(`open ${id}`)
          const { piece, share } = reach(id, person())
          opening(share)
          return copyOf(piece)
        },
        async save({ id, revision, name, score, made, takes, files = [] }: SessionDraft) {
          enter(id === undefined ? 'create' : `update ${id}`)
          const who = person()
          const found = id === undefined ? null : reach(id, who)
          const before = found?.piece
          const owner = before ? ownerOf(before.id) : who
          if (found?.share && revision === undefined) {
            throw new ServerError('A save of a piece that is shared with you says which save it started from.', 422)
          }
          // Whoever saves it has it open, whatever becomes of the save.
          opening(found?.share)
          // Saved from somewhere else since the revision this save started from: refused, as the Rails app does.
          if (before && revision !== undefined && revision !== before.revision) {
            throw new SessionConflict('This session was saved from somewhere else since it was opened here.', {
              ...row(before),
              ...(state.shares ? { savedBy: savedBy(before.id, who) } : {}),
            })
          }
          const missing = takes.filter((take) => !held[owner].audio.has(take.uid)).length
          if (missing > 0) throw new ServerError(`The audio of ${missing} recorded take was not uploaded`, 422)
          const lacking = files.filter((file) => !held[owner].soundFiles.has(file.uid)).length
          if (lacking > 0) throw new ServerError(`${lacking} audio file was not uploaded`, 422)
          // The name is its owner's to give.
          const called = found?.share && before ? before.name : name
          if ([...kept.values()].some((other) => ownerOf(other.id) === owner && other.name === called && other.id !== id)) {
            throw new ServerError('Name is already the name of a saved session', 422)
          }
          const saved: SavedSession = {
            id: id ?? ++lastId,
            name: called,
            updatedAt: when(),
            revision: before ? (before.revision ?? 0) + 1 : 0,
            score: copyOf(score),
            made: copyOf(made) as unknown[],
            takes: copyOf(takes) as unknown[],
            // A save that says nothing of audio files leaves none behind.
            files: copyOf(files) as unknown[],
          }
          kept.set(saved.id, saved)
          // A server from before pieces were shared does not keep who saved.
          about.set(saved.id, { owner, saver: state.shares ? who : null })
          return row(saved)
        },
        async remove(id) {
          enter(`remove ${id}`)
          if (reach(id, person()).share) throw new ServerError(OWNERS_ALONE, 403)
          kept.delete(id)
          for (const share of sharesOf(id)) end(share)
        },
        forPiece(id) {
          const there = pieces.get(id) ?? at(id)
          pieces.set(id, there)
          return there
        },
        async shares(id): Promise<PieceShare[]> {
          enter(`shares ${id}`)
          owned(id, person())
          return sharesOf(id)
            .filter((share) => !share.ended)
            .map(({ id: share, email, since, opened }) => ({
              id: share,
              hint: email.replace(/^(.)[^@]*/, '$1…'),
              since,
              opened,
              name: opened ? (Object.values(people).find((one) => one.email === email)?.name ?? null) : null,
            }))
        },
        async share(id, email) {
          enter(`share ${id}`)
          owned(id, person())
          const to = email.trim().toLowerCase()
          if (!sharesOf(id).some((share) => share.email === to && !share.ended)) {
            // One that ended is taken up again as one not opened yet, which stays with the account that opened it before.
            const before = standing.find((share) => share.piece === id && share.email === to)
            const others = standing.filter((share) => share !== before)
            standing = [...others, { id: ++lastShare, piece: id, email: to, since: when(), opened: false, stays: before?.stays ?? false, ended: false }]
          }
          return 'This piece is shared with that address. An account that has it finds the piece under Shared with you. No mail is sent, so tell them yourself.'
        },
        async endShare(id, share) {
          enter(`end share ${id}`)
          owned(id, person())
          const found = sharesOf(id).find((entry) => entry.id === share && !entry.ended)
          if (!found) throw new ServerError('That share has ended already.', 404)
          end(found)
        },
        async leave(id) {
          enter(`leave ${id}`)
          if (!state.shares) throw noSuchPlace()
          const who = person()
          const { share } = reach(id, who)
          // Its owner has no share of it to end.
          if (!share) throw gone(who)
          end(share)
        },
        async copy(id): Promise<PieceCopy> {
          enter(`copy ${id}`)
          if (!state.shares) throw noSuchPlace()
          const who = person()
          const { piece } = reach(id, who)
          const from = held[ownerOf(id)]
          const taken = [...kept.values()].filter((other) => ownerOf(other.id) === who).map((other) => other.name)
          let name = piece.name
          for (let count = 2; taken.includes(name); count += 1) {
            name = `${piece.name.slice(0, 80 - ` ${count}`.length).trimEnd()} ${count}`
          }
          // What the owner's account no longer has is left out, and the copy says so by name.
          const leftOut: string[] = []
          const handedOn = (kind: 'audio' | 'soundFiles', entries: readonly unknown[]) =>
            entries.filter((entry) => {
              const { uid, name: called } = entry as { uid: string; name?: string }
              const bytes = from[kind].get(uid)
              if (bytes === undefined) return leftOut.push(called ?? '') < 0
              ;(held[who][kind] as Map<string, unknown>).set(uid, bytes)
              return true
            })
          const copied: SavedSession = {
            ...copyOf(piece),
            id: ++lastId,
            name,
            updatedAt: when(),
            revision: 0,
            takes: handedOn('audio', piece.takes),
            files: handedOn('soundFiles', piece.files),
          }
          kept.set(copied.id, copied)
          about.set(copied.id, { owner: who, saver: who })
          return { ...row(copied), leftOut }
        },
        async takes() {
          enter(said('takes'))
          const { store, named } = audio('takes')
          return [...store.audio.keys()].filter((uid) => named === null || named.has(uid))
        },
        async uploadTake(uid, wav) {
          enter(said(`upload ${uid}`))
          const { store } = audio('takes')
          // Refused whether or not the owner has a take there, as the Rails app does.
          if (through !== null && ownerOf(through) !== person() && !UUID.test(uid)) {
            throw new ServerError(NO_ID_OF_ITS_OWN, 422)
          }
          if (!store.audio.has(uid)) store.audio.set(uid, await wav.arrayBuffer())
        },
        async takeAudio(uid) {
          enter(said(`fetch ${uid}`))
          const { store, named } = audio('takes')
          const wav = named === null || named.has(uid) ? store.audio.get(uid) : undefined
          if (!wav) {
            throw new ServerError(
              through === null ? 'The audio of that take is not in your account.' : 'The audio of that take is not with this piece.',
              404,
            )
          }
          return wav
        },
        async soundFiles() {
          enter(said('files'))
          // No such place is how the page knows a server that keeps no audio files (`soundFiles` in `saved-sessions.ts`).
          if (!state.keepsSoundFiles || (through !== null && !state.shares)) return null
          const { store, named } = audio('files')
          return [...store.soundFiles.keys()].filter((uid) => named === null || named.has(uid))
        },
        async uploadSoundFile(uid, file) {
          enter(said(`upload file ${uid}`))
          const { store } = audio('files')
          if (!store.soundFiles.has(uid)) store.soundFiles.set(uid, new Uint8Array(await file.arrayBuffer()))
        },
        async soundFile(uid) {
          enter(said(`fetch file ${uid}`))
          const { store, named } = audio('files')
          const file = named === null || named.has(uid) ? store.soundFiles.get(uid) : undefined
          if (!file) {
            throw new ServerError(
              through === null ? "That sound's file is not in your account." : "That sound's file is not with this piece.",
              404,
            )
          }
          return file.slice().buffer
        },
      }
    }
    return at(null)
  }

  const reached = (call: string) => {
    calls.push(call)
    const run = first.get(call)
    first.delete(call)
    run?.()
    if (state.down) throw new ServerError('The server could not be reached.', 0)
    if (state.gate !== null) throw new ServerError(state.gate, 403)
  }
  const server = serverAs(
    () => state.who,
    (call) => {
      reached(call)
      if (!state.signedIn) throw new ServerError('Sign in to save sessions and open them again.', 401)
    },
    {
      async signIn(email, password) {
        reached('signIn')
        const who = (Object.keys(people) as FakePerson[]).find((one) => people[one].email === email)
        if (!who || password !== PASSWORD) throw new ServerError('Try another email address or password.', 401)
        state.signedIn = true
        state.who = who
        return state.shares ? people[who] : { ...OWNER, email }
      },
      async signOut() {
        reached('signOut')
        state.signedIn = false
      },
    },
  )

  return {
    server,
    kept,
    /** The first person's audio of takes, and of Local and Library sounds, by uid. */
    audio: held.me.audio,
    soundFiles: held.me.soundFiles,
    /** The same for each of the two. */
    held,
    state,
    /** Every call of the page's, in the order they came; one that went through a piece says so ("piece 1: takes"). */
    calls,
    /** The two people as the server that shares says who they are. */
    people,
    /**
     * The server as it answers one of the two, whoever the page is answered
     * as, signed in and reachable whatever `state` says, and with none of its
     * calls in `calls`: what the other person does on a page of their own.
     */
    as: (who: FakePerson): SessionServer =>
      serverAs(
        () => who,
        () => {},
        { signIn: async () => people[who], signOut: async () => {} },
      ),
    /** Answers the page as this person from here on, as the server does once another tab of the browser has signed in as them. */
    answerAs: (who: FakePerson) => {
      state.who = who
    },
    /** Runs `run` once, just before the server takes the page's next call that `calls` would list as `call`. */
    before: (call: string, run: () => void) => void first.set(call, run),
    /** The shares of a piece as the server keeps them, ended ones that were opened among them. */
    sharesOf,
  }
}
