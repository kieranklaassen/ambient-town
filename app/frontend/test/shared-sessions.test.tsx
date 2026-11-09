// @vitest-environment jsdom
//
// A piece that is someone else's, shared with the account, and what the saved
// sessions make of another account: the hook that keeps track of which saved
// session is on the field, beside the autosave that writes the field to the
// browser, with the Rails app stood in for by a server in memory that two
// people have an account on (`fake-session-server.ts`).
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, render } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it } from 'vitest'

import { encodeWav, parseScore, wavBlob } from '@kieranklaassen/live-mix'

import { memoryStorage } from '@/agent/testing'
import { takeSampleId, takeUrl } from '@/audio/takes'
import { Arrangement } from '@/pages/live/arrangement'
import { readStoredMark, storeArrangement } from '@/pages/live/arrangement-storage'
import { MadeLibrary } from '@/pages/live/made-library'
import { ServerError, SessionConflict, packSession, type Account, type TakeShelf } from '@/pages/live/saved-sessions'
import type { SessionsStation } from '@/pages/live/saved-sessions-contract'
import { soundFileUid } from '@/pages/live/session-audio-files'
import { readSessionFile } from '@/pages/live/session-file'
import type { SessionFiles } from '@/pages/live/session-files'
import { SESSION_LINK_KEY, readSessionLink, storeSessionLink } from '@/pages/live/session-link'
import { useArrangement } from '@/pages/live/use-arrangement'
import { useSavedSessions, type SavedSessions } from '@/pages/live/use-saved-sessions'
import { createValueStore } from '@/pages/live/value-store'

import { earlierStoreArrangement } from './earlier-build'
import { PASSWORD, fakeServer } from './fake-session-server'
import { NO_SOUND_FILES, PLACE, disk, draft, field, settle, sharedWithMe, stroke, strokesOf } from './session-fixtures'
import { memoryTakeShelf, tone } from './take-shelf'

afterEach(cleanup)

const TAKE = takeSampleId(1)
/** The uid the page gives a take of its own: a UUID. `MINE` is one, for a take recorded on the first person's page. */
const UUID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/
const MINE = '0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11'
/** The uid of an audio file: what a take kept from one goes by, and what anyone who has the file can tell. */
const FILE_UID = '9f86d081884c7d659a2feaa0c55ad015'
/** What the server says where a share ended, and what it says where it has no such piece. */
const NO_LONGER_SHARED = 'This piece is no longer shared with you.'
const GONE = 'That saved session is gone.'
const NAME_IT = 'Give the session a name to save it under.'

const ids = (arrangement: Arrangement) => arrangement.strokes.map((each) => each.id)

interface Setup {
  account: ReturnType<typeof fakeServer>
  /** Who the page is served to; the first of the two unless a test says. */
  as?: Account | null
  storage?: ReturnType<typeof memoryStorage>
  takes?: TakeShelf
  files?: SessionFiles | null
  station?: SessionsStation | null
}

/** The field and its saved sessions on a page of their own, wired the way the live page wires the two. */
function setup({
  account,
  as = account.people.me,
  storage = memoryStorage(),
  takes = memoryTakeShelf().shelf,
  files = null,
  station = null,
}: Setup) {
  const held: { sessions: SavedSessions | null; arrangement: Arrangement | null } = { sessions: null, arrangement: null }

  function Page({ served }: { served: Account | null }) {
    const { arrangement, setStoredMark } = useArrangement(storage)
    const [made] = useState(() => new MadeLibrary())
    held.arrangement = arrangement
    held.sessions = useSavedSessions({
      server: account.server,
      files,
      account: served,
      arrangement,
      made,
      takes,
      storage,
      swap: (score) => arrangement.replace(score ?? undefined),
      soundFiles: NO_SOUND_FILES,
      station,
      setStoredMark,
    })
    return null
  }

  const view = render(<Page served={as} />)
  return {
    storage,
    /** The hook's latest value. */
    get sessions(): SavedSessions {
      if (!held.sessions) throw new Error('the page has not rendered')
      return held.sessions
    },
    get arrangement(): Arrangement {
      if (!held.arrangement) throw new Error('the page has not rendered')
      return held.arrangement
    },
    unmount: view.unmount,
  }
}

/** What a request was refused with; the refusal is caught inside `act`, which a rejection would leave unfinished. */
async function refusal(doing: () => Promise<unknown>): Promise<Error> {
  let caught: unknown = null
  await act(async () => {
    caught = await doing().then(
      () => null,
      (error: unknown) => error,
    )
  })
  if (!(caught instanceof Error)) throw new Error('it was not refused')
  return caught
}

/** What the browser holds at this moment, in a storage of its own: what a page that starts now would find. */
function asKept(storage: ReturnType<typeof memoryStorage>) {
  const copy = memoryStorage()
  for (const [key, value] of storage.data) copy.setItem(key, value)
  return copy
}

/** The same with the first person's page open on it. */
async function onMyField(account: ReturnType<typeof fakeServer>, options: Omit<Setup, 'account'> = {}) {
  const theirs = await sharedWithMe(account)
  const page = setup({ account, ...options })
  await settle()
  await act(async () => void (await page.sessions.open(theirs.piece.id)))
  return { ...theirs, page }
}

/** The first person's own piece "Evening", shared with the second, with the first person's page open on it. */
async function mineSharedWithRobin(account: ReturnType<typeof fakeServer>, storage = memoryStorage()) {
  const piece = await account.as('me').save(draft('Evening', ['a']))
  await account.as('me').share(piece.id, account.people.other.email)
  const robin = account.as('other')
  await robin.open(piece.id)
  const page = setup({ account, storage })
  await settle()
  await act(async () => void (await page.sessions.open(piece.id)))
  return { robin, piece, page, storage }
}

/**
 * The second person's piece "Evening" whose one sound travels as an audio file, shared with the first and open on
 * a page of theirs: the sound is a take there, under the file's uid (`file`), on the shelf `mine`.
 */
async function carriedOnMyField(account: ReturnType<typeof fakeServer>, options: Pick<Setup, 'files'> = {}) {
  const robin = account.as('other')
  const wav = new Uint8Array(encodeWav(tone(0.25, -0.5, 0.125), { bitDepth: 32 }))
  const file = await soundFileUid(wav)
  await robin.uploadSoundFile(file, new Blob([wav]))
  const piece = await robin.save({
    ...draft('Evening', ['rain']),
    files: [{ sampleId: 7, uid: file, name: 'Rain', type: 'audio/x-wav', file: `audio/files/${file}.wav` }],
  })
  await robin.share(piece.id, account.people.me.email)
  const mine = memoryTakeShelf()
  const page = setup({ account, takes: mine.shelf, ...options })
  await settle()
  await act(async () => void (await page.sessions.open(piece.id)))
  return { robin, file, mine, page }
}

/** Another stroke of the first sound on the field: an edit that brings no new sound. */
function paintAgain(page: ReturnType<typeof setup>, id: string) {
  act(() => page.arrangement.commit([...page.arrangement.strokes, { ...page.arrangement.strokes[0], id }], 'Paint'))
}

/** One of the two leaves the page and the other comes to it. */
async function signInAs(page: ReturnType<typeof setup>, who: Account) {
  await act(async () => {
    await page.sessions.signOut()
    await page.sessions.signIn(who.email, PASSWORD)
  })
  await settle()
}

describe('a piece someone else shares with the account', () => {
  it('opens with its takes and its audio files fetched through the piece, linked as shared with its owner’s name', async () => {
    const account = fakeServer({ shares: true })
    const robin = account.as('other')
    const wav = new Uint8Array(encodeWav(tone(0.25, -0.5, 0.125), { bitDepth: 32 }))
    const uid = await soundFileUid(wav)
    await robin.uploadTake('robin-take', wavBlob(tone(0.25, -0.5), { bitDepth: 32 }))
    await robin.uploadSoundFile(uid, new Blob([wav]))
    const theirs = new Arrangement()
    theirs.commit([stroke('take', TAKE, takeUrl(TAKE)), stroke('rain')], 'Paint')
    const take = { sampleId: TAKE, uid: 'robin-take', name: 'Take 1', durationSec: 1, channelCount: 1, sampleRate: 48_000, createdAt: 1_001 }
    const piece = await robin.save({
      name: 'Evening',
      ...packSession(theirs.serialize(), new MadeLibrary(), [take]),
      files: [{ sampleId: 7, uid, name: 'Rain', type: 'audio/x-wav', file: `audio/files/${uid}.wav` }],
    })
    await robin.share(piece.id, account.people.me.email)

    const mine = memoryTakeShelf()
    const page = setup({ account, takes: mine.shelf })
    await settle()
    account.calls.length = 0
    await act(async () => void (await page.sessions.open(piece.id)))

    // Its audio is kept with its owner, so each is asked for through the piece.
    expect(account.calls).toEqual(['open 1', 'piece 1: fetch robin-take', `piece 1: fetch file ${uid}`])
    expect([...mine.summaries.values()].map((kept) => kept.uid)).toEqual(['robin-take', uid])
    expect(page.sessions.current).toMatchObject({
      id: 1,
      file: null,
      name: 'Evening',
      edited: false,
      revision: 0,
      account: account.people.me.id,
      shared: { by: 'Robin' },
    })
    expect(page.sessions.current?.mark).toEqual(expect.any(String))
    expect(page.sessions.whose).toBe('Robin')
    expect(page.sessions.unsaved).toBe(false)
  })

  it('is saved through the piece: a new take goes to its owner’s account, and the save says the revision it started from', async () => {
    const account = fakeServer({ shares: true })
    const takes = memoryTakeShelf([{ number: 1, audio: tone(0.9), uid: MINE }]).shelf
    const { robin, page } = await onMyField(account, { takes })
    act(() => page.arrangement.commit([...page.arrangement.strokes, stroke('take', TAKE, takeUrl(TAKE))], 'Paint'))
    account.calls.length = 0
    await act(async () => void (await page.sessions.save()))

    expect(account.calls).toEqual(['piece 1: takes', `piece 1: upload ${MINE}`, 'piece 1: files', 'update 1'])
    expect([...account.held.other.audio.keys()]).toEqual([MINE])
    expect(account.held.me.audio.size).toBe(0)
    expect(account.kept.get(1)).toMatchObject({ name: 'Evening', revision: 1 })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'take'])
    expect(page.sessions.current).toMatchObject({ id: 1, revision: 1, edited: false, shared: { by: 'Robin' } })
    // It is no piece of this account's own.
    expect(page.sessions.sessions).toEqual([])

    // Its owner saves it meanwhile: a save that started from the one before is refused, and theirs stays.
    await robin.save({ ...draft('Evening', ['theirs']), id: 1, revision: 1 })
    act(() => page.arrangement.commit([stroke('mine')], 'Paint'))
    expect(await refusal(() => page.sessions.save())).toBeInstanceOf(SessionConflict)
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['theirs'])
  })

  it('keeps the name its owner gave it, and takes a new one from the answer to a save', async () => {
    const account = fakeServer({ shares: true })
    const { robin, page } = await onMyField(account)
    // Its owner renames it. The person it is shared with keeps theirs over that save.
    await robin.save({ ...draft('Dusk', ['a']), id: 1, revision: 0 })
    act(() => page.arrangement.commit([stroke('mine')], 'Paint'))
    expect(await refusal(() => page.sessions.save())).toBeInstanceOf(SessionConflict)
    await act(async () => void (await page.sessions.settle('mine')))

    expect(account.kept.get(1)).toMatchObject({ name: 'Dusk', revision: 2 })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['mine'])
    expect(page.sessions.current).toMatchObject({ id: 1, name: 'Dusk', revision: 2, shared: { by: 'Robin' } })
  })

  it('stops a save when the share ends while a take is uploaded: nothing is saved, the field stays unsaved, and the share is said to have ended', async () => {
    const account = fakeServer({ shares: true })
    const takes = memoryTakeShelf([{ number: 1, audio: tone(0.9), uid: MINE }]).shelf
    const { robin, page } = await onMyField(account, { takes })
    act(() => page.arrangement.commit([...page.arrangement.strokes, stroke('take', TAKE, takeUrl(TAKE))], 'Paint'))
    const [share] = await robin.shares(1)
    account.before(`piece 1: upload ${MINE}`, () => void robin.endShare(1, share.id))

    expect((await refusal(() => page.sessions.save())).message).toBe(NO_LONGER_SHARED)
    // Nothing was saved anywhere: not over the piece, and not as a piece of this account's own.
    expect([...account.kept.keys()]).toEqual([1])
    expect(account.kept.get(1)).toMatchObject({ revision: 0 })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a'])
    expect(account.held.other.audio.size).toBe(0)
    // The field is as it was, and what is on it is saved nowhere.
    expect(ids(page.arrangement)).toEqual(['a', 'take'])
    expect(page.sessions.unsaved).toBe(true)
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.whose).toBeNull()
    expect(page.sessions.ended).toEqual({ by: 'Robin', name: 'Evening' })
  })

  it('sends a sound that came as an audio file to its owner’s account as a take under a uid of its own, once, and its owner then has the audio', async () => {
    const account = fakeServer({ shares: true })
    const { file, mine, page } = await carriedOnMyField(account)
    expect([...mine.summaries.values()].map((kept) => kept.uid)).toEqual([file])

    account.calls.length = 0
    await act(async () => void (await page.sessions.save()))
    // Anyone who has the file can tell its uid, so the take goes by one nobody can.
    const [uid] = [...account.held.other.audio.keys()]
    expect(uid).toMatch(UUID)
    expect(account.calls).toEqual(['piece 1: takes', `piece 1: upload ${uid}`, 'update 1'])
    expect(account.kept.get(1)).toMatchObject({ revision: 1, takes: [{ uid, name: 'Rain' }], files: [] })
    expect([...mine.summaries.values()].map((kept) => kept.uid)).toEqual([uid])
    expect(account.held.me.audio.size).toBe(0)

    // The next save names the take and sends no audio.
    paintAgain(page, 'again')
    account.calls.length = 0
    await act(async () => void (await page.sessions.save()))
    expect(account.calls).toEqual(['piece 1: takes', 'update 1'])
    expect(account.kept.get(1)).toMatchObject({ revision: 2, takes: [{ uid }] })

    // Nor does one with every stroke of the sound deleted, or the one after the delete is undone: the piece keeps the sound.
    act(() => page.arrangement.commit([], 'Delete'))
    await act(async () => void (await page.sessions.save()))
    act(() => void page.arrangement.undo())
    await act(async () => void (await page.sessions.save()))
    expect(account.calls).toEqual(['piece 1: takes', 'update 1', 'piece 1: takes', 'update 1', 'piece 1: takes', 'update 1'])
    expect(account.kept.get(1)).toMatchObject({ revision: 4, takes: [{ uid }] })
    expect([...account.held.other.audio.keys()]).toEqual([uid])

    // Its owner opens the piece on a page of their own, and has the audio.
    page.unmount()
    account.answerAs('other')
    const theirs = memoryTakeShelf()
    const owner = setup({ account, as: account.people.other, takes: theirs.shelf })
    await settle()
    account.calls.length = 0
    await act(async () => void (await owner.sessions.open(1)))
    expect(account.calls).toEqual(['open 1', `fetch ${uid}`])
    expect([...theirs.summaries.values()].map((kept) => kept.uid)).toEqual([uid])
    expect([...theirs.audio.values()].map((audio) => [...audio.channels[0]])).toEqual([[0.25, -0.5, 0.125]])
    expect(ids(owner.arrangement)).toEqual(['rain', 'again'])
  })

  it('is kept by each of the two in turn after a refused save, with the sound under the uid it first went up by', async () => {
    const account = fakeServer({ shares: true })
    const { robin, page } = await carriedOnMyField(account)
    // Its owner saves it meanwhile, without the sound.
    await robin.save({ ...draft('Evening', ['theirs']), id: 1, revision: 0 })
    paintAgain(page, 'mine')

    // The audio is with its owner before the save is refused.
    expect(await refusal(() => page.sessions.save())).toBeInstanceOf(SessionConflict)
    const [uid] = [...account.held.other.audio.keys()]
    expect(uid).toMatch(UUID)
    expect(account.kept.get(1)).toMatchObject({ revision: 1, takes: [] })

    // Keep mine: no save names the take yet, so it is sent once more under the same uid, which changes nothing.
    account.calls.length = 0
    await act(async () => void (await page.sessions.settle('mine')))
    expect(account.calls).toEqual(['piece 1: takes', `piece 1: upload ${uid}`, 'update 1'])
    expect(account.kept.get(1)).toMatchObject({ revision: 2, takes: [{ uid }] })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['rain', 'mine'])

    // Its owner's page still holds the save before that: it is refused in turn, and keeps its own over this one.
    const stale = { ...draft('Evening', ['theirs', 'more']), id: 1 }
    await expect(robin.save({ ...stale, revision: 1 })).rejects.toBeInstanceOf(SessionConflict)
    await robin.save({ ...stale, revision: 2 })

    // And the first person keeps theirs once more.
    paintAgain(page, 'last')
    expect(await refusal(() => page.sessions.save())).toBeInstanceOf(SessionConflict)
    await act(async () => void (await page.sessions.settle('mine')))
    expect(account.kept.get(1)).toMatchObject({ revision: 4, takes: [{ uid }] })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['rain', 'mine', 'last'])
    expect([...account.held.other.audio.keys()]).toEqual([uid])
    expect(page.sessions.current).toMatchObject({ id: 1, revision: 4, edited: false, shared: { by: 'Robin' } })
  })

  it('leaves a take its owner keeps under an audio file’s uid as it is, and sends it under a uid of its own once the piece names it no longer', async () => {
    const account = fakeServer({ shares: true })
    const robin = account.as('other')
    // The owner's own page kept a carried file as a take, under the file's uid, and saved the piece with it.
    await robin.uploadTake(FILE_UID, wavBlob(tone(0.25, -0.5), { bitDepth: 32 }))
    const theirs = new Arrangement()
    theirs.commit([stroke('a'), stroke('take', TAKE, takeUrl(TAKE))], 'Paint')
    const take = { sampleId: TAKE, uid: FILE_UID, name: 'Rain', durationSec: 1, channelCount: 1, sampleRate: 48_000, createdAt: 1_001 }
    const piece = await robin.save({ name: 'Evening', ...packSession(theirs.serialize(), new MadeLibrary(), [take]) })
    await robin.share(piece.id, account.people.me.email)
    const page = setup({ account })
    await settle()
    await act(async () => void (await page.sessions.open(piece.id)))

    // Sent by this person under a file's uid, a take is refused the same whether or not the owner has one there.
    const through = account.as('me').forPiece(piece.id)
    for (const uid of [FILE_UID, `${FILE_UID}-2`]) {
      await expect(through.uploadTake(uid, wavBlob(tone(0.9), { bitDepth: 32 }))).rejects.toMatchObject({
        status: 422,
        message: 'A take sent to a piece that is shared with you goes by an id of its own.',
      })
    }
    expect([...account.held.other.audio.keys()]).toEqual([FILE_UID])

    // The piece lists the take: nothing is sent for it, and it keeps the uid its owner gave it.
    act(() => page.arrangement.commit([...page.arrangement.strokes, stroke('b')], 'Paint'))
    account.calls.length = 0
    await act(async () => void (await page.sessions.save()))
    expect(account.calls).toEqual(['piece 1: takes', 'piece 1: files', 'update 1'])
    expect(account.kept.get(1)).toMatchObject({ revision: 1, takes: [{ uid: FILE_UID }] })

    // Its owner saves the piece without the sound, and this person keeps theirs over that.
    await robin.save({ ...draft('Evening', ['theirs']), id: 1, revision: 1 })
    act(() => page.arrangement.commit([...page.arrangement.strokes, stroke('c')], 'Paint'))
    expect(await refusal(() => page.sessions.save())).toBeInstanceOf(SessionConflict)
    await act(async () => void (await page.sessions.settle('mine')))

    // The piece named the take no longer, so it was this person's to send, and went under a uid of its own.
    const sent = [...account.held.other.audio.keys()].filter((kept) => kept !== FILE_UID)
    expect(sent).toEqual([expect.stringMatching(UUID)])
    expect(account.kept.get(1)).toMatchObject({ revision: 3, takes: [{ uid: sent[0], name: 'Rain' }] })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'take', 'b', 'c'])
    // What its owner has under the file's uid is as it was.
    expect(new Float32Array(account.held.other.audio.get(FILE_UID)!.slice(-8))).toEqual(Float32Array.from([0.25, -0.5]))
  })

  it('sends a take that a piece of this person’s own also uses under a uid of its own, and their own piece then opens with its audio as before', async () => {
    const account = fakeServer({ shares: true })
    // Kept here from an audio file, and saved with a piece of this person's own under that file's uid.
    const mine = memoryTakeShelf([{ number: 1, audio: tone(0.9), uid: FILE_UID }])
    const page = setup({ account, takes: mine.shelf })
    await settle()
    act(() => page.arrangement.commit([stroke('take', TAKE, takeUrl(TAKE))], 'Paint'))
    await act(async () => void (await page.sessions.save('Mine')))
    expect([...account.held.me.audio.keys()]).toEqual([FILE_UID])

    // The same take, painted into the other person's piece and saved with it.
    const { piece } = await sharedWithMe(account)
    await act(async () => void (await page.sessions.open(piece.id)))
    act(() => page.arrangement.commit([...page.arrangement.strokes, stroke('take', TAKE, takeUrl(TAKE))], 'Paint'))
    await act(async () => void (await page.sessions.save()))
    const [uid] = [...account.held.other.audio.keys()]
    expect(uid).toMatch(UUID)
    expect(account.kept.get(piece.id)).toMatchObject({ revision: 1, takes: [{ uid }] })
    expect([...account.held.me.audio.keys()]).toEqual([FILE_UID])

    // Their own piece names it by the file's uid, which this browser knows it by no longer: its audio comes
    // from their account, and is a second take here.
    account.calls.length = 0
    await act(async () => void (await page.sessions.open(1)))
    expect(account.calls).toEqual(['open 1', `fetch ${FILE_UID}`])
    expect([...mine.summaries.values()].map((kept) => kept.uid)).toEqual([uid, FILE_UID])
    const [, again] = [...mine.summaries.keys()]
    expect(page.arrangement.strokes.map((each) => each.sampleId)).toEqual([again])
    expect([...mine.audio.get(again)!.channels[0]]).toEqual([...tone(0.9).channels[0]])

    // Saved again, it is named as it was and nothing is sent.
    paintAgain(page, 'again')
    account.calls.length = 0
    await act(async () => void (await page.sessions.save()))
    expect(account.calls).toEqual(['takes', 'update 1'])
    expect(account.kept.get(1)).toMatchObject({ revision: 1, takes: [{ uid: FILE_UID }] })
  })

  it('opens its file again in the desktop app after the take was given a uid of its own: the file’s audio is a second take here', async () => {
    const account = fakeServer({ shares: true })
    const files = disk()
    const { file, mine, page } = await carriedOnMyField(account, { files })
    // The file is written before the piece is saved, so it has the take under the uid it had until then.
    await act(async () => void (await page.sessions.saveFile({ as: true })))
    const [uid] = [...account.held.other.audio.keys()]
    expect(uid).toMatch(UUID)
    expect(account.kept.get(1)).toMatchObject({ revision: 1, takes: [{ uid }] })
    expect((await readSessionFile((await files.open())!.bytes)).takes).toMatchObject([{ uid: file }])

    await act(async () => void (await page.sessions.openFile(PLACE)))
    expect([...mine.summaries.values()].map((kept) => kept.uid)).toEqual([uid, file])
    const [, again] = [...mine.summaries.keys()]
    expect(page.arrangement.strokes.map((each) => each.sampleId)).toEqual([again])
    expect([...mine.audio.get(again)!.channels[0]]).toEqual([0.25, -0.5, 0.125])
    // The file alone is what the field is linked to, and its next save is written there.
    expect(page.sessions.current).toMatchObject({ id: null, file: PLACE, shared: null })
    paintAgain(page, 'again')
    await act(async () => void (await page.sessions.saveFile()))
    expect((await readSessionFile((await files.open())!.bytes)).takes).toMatchObject([{ uid: file }])
  })

  it('shows a refusal that is not about the share as it is, and keeps the link', async () => {
    const account = fakeServer({ shares: true })
    const { page } = await onMyField(account)
    act(() => page.arrangement.commit([stroke('mine')], 'Paint'))
    // The site was made its owner's alone: it answers in the share's place.
    account.state.gate = "This site is set to be its owner's alone, so no other account signs in here."

    expect((await refusal(() => page.sessions.save())).message).toBe(
      "This site is set to be its owner's alone, so no other account signs in here.",
    )
    expect(page.sessions.current).toMatchObject({ id: 1, shared: { by: 'Robin' }, edited: true })
    expect(page.sessions.ended).toBeNull()
  })

  it('shows the refusal of a row whose share has ended, and leaves the piece on the field linked as it was', async () => {
    const account = fakeServer({ shares: true })
    const { robin } = await sharedWithMe(account)
    await account.as('me').open(1)
    const page = setup({ account })
    await settle()
    act(() => page.arrangement.commit([stroke('mine')], 'Paint'))
    await act(async () => void (await page.sessions.save('Mine')))
    expect(page.sessions.shared?.map((row) => row.id)).toEqual([1])

    const [share] = await robin.shares(1)
    await robin.endShare(1, share.id)
    expect((await refusal(() => page.sessions.open(1))).message).toBe(NO_LONGER_SHARED)
    expect(page.sessions.current).toMatchObject({ id: 2, name: 'Mine', shared: null, edited: false })
    expect(page.sessions.ended).toBeNull()
    expect(ids(page.arrangement)).toEqual(['mine'])
  })

  it('is never saved afresh where the server no longer has it for the account', async () => {
    const account = fakeServer({ shares: true })
    const { robin, page } = await onMyField(account)
    act(() => page.arrangement.commit([stroke('mine')], 'Paint'))
    // The share ends without the server having it as one an account ever opened: to this account the piece is then gone.
    const [share] = account.sharesOf(1)
    Object.assign(share, { opened: false, stays: false })
    await robin.endShare(1, share.id)

    expect((await refusal(() => page.sessions.save())).message).toBe(GONE)
    expect([...account.kept.keys()]).toEqual([1])
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a'])
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.unsaved).toBe(true)
    expect(page.sessions.ended).toEqual({ by: 'Robin', name: 'Evening' })
  })

  it('makes the next Save a first save in the account’s own, once the share has ended', async () => {
    const account = fakeServer({ shares: true })
    const { robin, page } = await onMyField(account)
    const [share] = await robin.shares(1)
    await robin.endShare(1, share.id)
    // The next look at the account finds it gone from what is shared.
    await act(async () => void (await page.sessions.sync()))
    expect(page.sessions.ended).toEqual({ by: 'Robin', name: 'Evening' })
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.unsaved).toBe(true)

    await act(async () => void (await page.sessions.save('Evening')))
    expect((await account.as('me').list()).own.map((row) => [row.id, row.name])).toEqual([[2, 'Evening']])
    expect(account.kept.get(1)).toMatchObject({ revision: 0 })
    expect(page.sessions.current).toMatchObject({ id: 2, name: 'Evening', shared: null, account: account.people.me.id })
    expect(page.sessions.ended).toBeNull()
    expect(page.sessions.unsaved).toBe(false)
  })

  it('stays on its file in the desktop app after the share ended, and nothing of it is asked of the account at the next look', async () => {
    const account = fakeServer({ shares: true })
    const { robin, page } = await onMyField(account, { files: disk() })
    await act(async () => void (await page.sessions.saveFile({ as: true })))
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, shared: { by: 'Robin' }, behind: false })

    const [share] = await robin.shares(1)
    await robin.endShare(1, share.id)
    await act(async () => void (await page.sessions.sync()))
    expect(page.sessions.current).toMatchObject({ id: null, file: PLACE, revision: null, behind: false, shared: null, edited: true })
    expect(page.sessions.ended).toEqual({ by: 'Robin', name: 'Evening' })
    expect(ids(page.arrangement)).toEqual(['a'])

    account.calls.length = 0
    await act(async () => void (await page.sessions.sync()))
    expect(account.calls).toEqual(['list'])
  })

  it('says so with the file’s save in the desktop app where the share ended: the file is written, and the piece is on its file alone', async () => {
    const account = fakeServer({ shares: true })
    const { robin, page } = await onMyField(account, { files: disk() })
    await act(async () => void (await page.sessions.saveFile({ as: true })))
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    const [share] = await robin.shares(1)
    await robin.endShare(1, share.id)

    let written: Awaited<ReturnType<SavedSessions['saveFile']>> = null
    await act(async () => void (written = await page.sessions.saveFile()))
    expect(written).toEqual({ name: 'Evening', path: PLACE, bytes: expect.any(Number), note: NO_LONGER_SHARED })
    expect(page.sessions.current).toMatchObject({ id: null, file: PLACE, revision: null, behind: false, shared: null })
    expect(page.sessions.ended).toEqual({ by: 'Robin', name: 'Evening' })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a'])
    expect(ids(page.arrangement)).toEqual(['a', 'mine'])

    // Its file's next save is asked of no account.
    account.calls.length = 0
    await act(async () => void (written = await page.sessions.saveFile()))
    expect(written).toEqual({ name: 'Evening', path: PLACE, bytes: expect.any(Number) })
    expect(account.calls).toEqual([])
    expect(page.sessions.ended).toBeNull()
  })
})

describe('another account signs in', () => {
  /** The first person's page with a piece of their own on the field, saved as "Mine". */
  async function withMine() {
    const account = fakeServer({ shares: true })
    const page = setup({ account })
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    await act(async () => void (await page.sessions.save('Mine')))
    expect(page.sessions.current).toMatchObject({ id: 1, account: account.people.me.id, shared: null })
    return { account, page }
  }

  /** Nothing of the second person's was made, and the first person's piece is as it was saved. */
  function untouched(account: ReturnType<typeof fakeServer>) {
    expect([...account.kept.keys()]).toEqual([1])
    expect(account.kept.get(1)).toMatchObject({ name: 'Mine', revision: 0 })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a'])
  }

  it('lets go of a piece of the account that was signed in before: unsaved, nothing said of a share, and nothing saved until a name is given', async () => {
    const { account, page } = await withMine()
    await signInAs(page, account.people.other)

    expect(page.sessions.account).toEqual(account.people.other)
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.unsaved).toBe(true)
    expect(page.sessions.ended).toBeNull()
    expect(ids(page.arrangement)).toEqual(['a'])
    expect((await refusal(() => page.sessions.save())).message).toBe(NAME_IT)
    untouched(account)
  })

  it('links a piece that was shared with the first account as its owner’s own, when its owner signs in', async () => {
    const account = fakeServer({ shares: true })
    const { page } = await onMyField(account)
    expect(page.sessions.whose).toBe('Robin')
    await signInAs(page, account.people.other)

    expect(page.sessions.current).toMatchObject({
      id: 1,
      name: 'Evening',
      revision: 0,
      edited: false,
      account: account.people.other.id,
      shared: null,
      mark: null,
    })
    expect(page.sessions.whose).toBeNull()
    expect(page.sessions.ended).toBeNull()
    expect(page.sessions.unsaved).toBe(false)
  })

  it('looks the piece up again when a list is answered by another account, and Save then asks for a name', async () => {
    const { account, page } = await withMine()
    // Another tab of this browser signed in as the second person.
    account.answerAs('other')
    await act(async () => void (await page.sessions.sync()))

    expect(page.sessions.current).toBeNull()
    expect(page.sessions.unsaved).toBe(true)
    expect(page.sessions.ended).toBeNull()
    expect((await refusal(() => page.sessions.save())).message).toBe(NAME_IT)
    untouched(account)
  })

  it('saves nothing afresh when a save is answered by another account: the piece is looked up there, and Save asks for a name', async () => {
    const { account, page } = await withMine()
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    account.answerAs('other')

    expect((await refusal(() => page.sessions.save())).message).toBe(NAME_IT)
    untouched(account)
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.unsaved).toBe(true)
    expect(ids(page.arrangement)).toEqual(['a', 'b'])
  })

  /** The same in the desktop app, with the piece on a file as well. */
  async function withMineOnFile() {
    const account = fakeServer({ shares: true })
    const page = setup({ account, files: disk() })
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    await act(async () => void (await page.sessions.save('Mine')))
    await act(async () => void (await page.sessions.saveFile({ as: true })))
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, account: account.people.me.id, behind: false })
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    account.answerAs('other')
    account.calls.length = 0
    return { account, page }
  }

  it('saves nothing under its file’s name either when a save is answered by another account: the piece stays on its file, and Save asks for a name', async () => {
    const { account, page } = await withMineOnFile()

    expect((await refusal(() => page.sessions.save())).message).toBe(NAME_IT)
    expect([...account.kept.keys()]).toEqual([1])
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a'])
    expect(account.calls).not.toContain('create')
    expect(page.sessions.current).toMatchObject({ id: null, file: PLACE, account: null, behind: false, edited: true })
    expect(page.sessions.ended).toBeNull()
  })

  it('writes the file and saves nothing afresh when the save that goes with it is answered by another account, and owes that account nothing from the next save on', async () => {
    const { account, page } = await withMineOnFile()

    let written: Awaited<ReturnType<SavedSessions['saveFile']>> = null
    await act(async () => void (written = await page.sessions.saveFile()))
    expect(written).toMatchObject({ path: PLACE, account: 'behind' })
    expect([...account.kept.keys()]).toEqual([1])
    expect(account.calls).not.toContain('create')

    // The next save looks the piece up in the account that answered: it is none of that account's.
    account.calls.length = 0
    await act(async () => void (written = await page.sessions.saveFile()))
    expect(written).toMatchObject({ path: PLACE })
    expect(account.calls).toEqual(['list'])
    expect([...account.kept.keys()]).toEqual([1])
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a'])
    expect(page.sessions.current).toMatchObject({ id: null, file: PLACE, account: null, behind: false, edited: false })
  })

  it('keeps the revision the link was stored with when someone else’s piece becomes the owner’s own: Save is refused and asks', async () => {
    const account = fakeServer({ shares: true })
    const { page } = await onMyField(account)
    // Saved since from the first account, somewhere else.
    await account.as('me').save({ ...draft('Evening', ['a', 'elsewhere']), id: 1, revision: 0 })
    await signInAs(page, account.people.other)

    // The owner's own now, and still at the save it was opened at: the list's revision is not taken for it.
    expect(page.sessions.current).toMatchObject({ id: 1, shared: null, account: account.people.other.id, revision: 0 })
    expect(ids(page.arrangement)).toEqual(['a'])
    expect(await refusal(() => page.sessions.save())).toBeInstanceOf(SessionConflict)
    expect(account.kept.get(1)).toMatchObject({ revision: 1 })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'elsewhere'])
    expect(page.sessions.newer).toMatchObject({ theirs: { id: 1, revision: 1 }, mine: true, savedBy: { name: 'Kieran' } })
  })

  it('asks too when a link that changes hands was stored with no revision', async () => {
    const account = fakeServer({ shares: true })
    await sharedWithMe(account)
    const storage = memoryStorage()
    // A link as a build stored it before links named an account, and before saves were counted.
    storage.setItem(
      SESSION_LINK_KEY,
      JSON.stringify({ id: 1, file: null, name: 'Evening', edited: false, revision: null, behind: false }),
    )
    storeArrangement(storage, field(['mine']))
    const page = setup({ account, storage })
    await settle()

    expect(page.sessions.current).toMatchObject({ id: 1, shared: { by: 'Robin' }, account: account.people.me.id })
    // Someone else's piece from here on: the piece the browser keeps says that it is this link's, for the next start.
    expect(page.sessions.current?.mark).toEqual(expect.any(String))
    expect(readStoredMark(storage)).toBe(page.sessions.current?.mark)
    expect(await refusal(() => page.sessions.save())).toBeInstanceOf(SessionConflict)
    expect(account.kept.get(1)).toMatchObject({ revision: 0 })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a'])
    expect(ids(page.arrangement)).toEqual(['mine'])
  })

  it('finds a link stored before links named an account in the account’s own list, and keeps its revision and its edited mark', async () => {
    const account = fakeServer({ shares: true })
    await account.as('me').save(draft('Mine', ['a']))
    await account.as('me').save({ ...draft('Mine', ['a', 'elsewhere']), id: 1, revision: 0 })
    const storage = memoryStorage()
    storage.setItem(
      SESSION_LINK_KEY,
      JSON.stringify({ id: 1, file: null, name: 'Mine', edited: true, revision: 0, behind: false }),
    )
    storeArrangement(storage, field(['a', 'here']))
    const page = setup({ account, storage })
    await settle()

    expect(page.sessions.current).toMatchObject({
      id: 1,
      account: account.people.me.id,
      shared: null,
      revision: 0,
      edited: true,
    })
    expect(readSessionLink(storage)).toMatchObject({ id: 1, account: account.people.me.id, revision: 0, edited: true })
    expect(ids(page.arrangement)).toEqual(['a', 'here'])
  })

  it('is not let go of by a list that was asked for before the piece was saved, where nothing said yet which account answers', async () => {
    const account = fakeServer({ shares: true })
    // The first list is answered late: after a save that was asked for later.
    const { list } = account.server
    let answer: (() => void) | null = null
    let held = false
    account.server.list = async () => {
      const lists = await list()
      if (!held) {
        held = true
        await new Promise<void>((resolve) => (answer = resolve))
      }
      return lists
    }
    // A shell that does not say which account it is signed in to.
    const page = setup({ account, as: { ...account.people.me, id: null } })
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    await act(async () => void (await page.sessions.save('Mine')))
    expect(page.sessions.current).toMatchObject({ id: 1, account: null })

    await act(async () => answer?.())
    await settle()
    expect(page.sessions.current).toMatchObject({ id: 1, name: 'Mine', revision: 0, edited: false })
    expect(page.sessions.unsaved).toBe(false)

    // The next list says whose it is.
    await act(async () => void (await page.sessions.sync()))
    expect(page.sessions.current).toMatchObject({ id: 1, account: account.people.me.id, shared: null, revision: 0 })
  })
})

describe('a link to someone else’s piece, when the page starts', () => {
  it.each([
    ['no mark, as a build from before pieces were shared writes it', null],
    ['another mark than the link’s', 'another-mark'],
  ])('is dropped where the piece the browser kept carries %s: the field is intact and unsaved, and the piece is not asked for', async (_, mark) => {
    const account = fakeServer({ shares: true })
    const { robin } = await sharedWithMe(account)
    await account.as('me').open(1)
    // Its owner saved it meanwhile.
    await robin.save({ ...draft('Evening', ['theirs']), id: 1, revision: 0 })
    const storage = memoryStorage()
    storeSessionLink(storage, {
      id: 1,
      file: null,
      name: 'Evening',
      edited: false,
      revision: 0,
      behind: false,
      account: account.people.me.id,
      shared: { by: 'Robin' },
      mark: 'the-links-mark',
    })
    if (mark === null) earlierStoreArrangement(storage, field(['a', 'meanwhile']))
    else storeArrangement(storage, field(['a', 'meanwhile']), undefined, mark)

    const page = setup({ account, storage })
    await settle()
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.unsaved).toBe(true)
    expect(page.sessions.whose).toBeNull()
    expect(page.sessions.ended).toBeNull()
    expect(page.sessions.newer).toBeNull()
    expect(ids(page.arrangement)).toEqual(['a', 'meanwhile'])
    // The lists are read as at every sign-in; nothing is asked of the piece.
    expect(account.calls).toEqual(['list'])
    expect(readSessionLink(storage)).toBeNull()
  })

  it('is still that link after a restart straight after the piece was opened', async () => {
    const account = fakeServer({ shares: true })
    const { page: first } = await onMyField(account)
    const link = first.sessions.current
    expect(link).toMatchObject({ id: 1, shared: { by: 'Robin' }, edited: false })
    // As the browser has it at this moment: the piece was written as it was linked, with the link's mark.
    const kept = asKept(first.storage)
    expect(readStoredMark(kept)).toBe(link?.mark)
    first.unmount()

    const second = setup({ account, storage: kept })
    await settle()
    expect(second.sessions.current).toEqual(link)
    expect(ids(second.arrangement)).toEqual(['a'])
    expect(second.sessions.unsaved).toBe(false)
  })

  it('is still that link after one of the app’s own amendments to the piece was stored', async () => {
    const account = fakeServer({ shares: true })
    const { page: first } = await onMyField(account)
    const link = first.sessions.current
    expect(link).toMatchObject({ id: 1, shared: { by: 'Robin' } })
    // A sound finished decoding: the piece learns its length, which is no edit, and the autosave writes it.
    act(() => first.arrangement.sourceLoaded(7, 12))
    first.unmount()

    const second = setup({ account, storage: first.storage })
    await settle()
    expect(second.sessions.current).toEqual(link)
    expect(second.sessions.unsaved).toBe(false)
  })

  it('is still that link with edits that were not saved, which read as edited', async () => {
    const account = fakeServer({ shares: true })
    const { page: first } = await onMyField(account)
    const link = first.sessions.current
    expect(link).toMatchObject({ id: 1, shared: { by: 'Robin' } })
    act(() => first.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    first.unmount()

    const second = setup({ account, storage: first.storage })
    await settle()
    expect(second.sessions.current).toEqual({ ...link, edited: true })
    expect(second.sessions.unsaved).toBe(true)
    expect(ids(second.arrangement)).toEqual(['a', 'b'])
  })
})

describe('a link to a piece of the account’s own that was someone else’s piece just before, when the page starts', () => {
  /** A page that starts on what the browser holds at this moment, and the link the first page had. */
  async function startedAgain(account: ReturnType<typeof fakeServer>, first: ReturnType<typeof setup>) {
    const link = first.sessions.current
    const kept = asKept(first.storage)
    first.unmount()
    const second = setup({ account, storage: kept })
    await settle()
    return { link, kept, second }
  }

  it('is still that link straight after it was opened in place of someone else’s piece: the browser keeps that piece, and not the other', async () => {
    const account = fakeServer({ shares: true })
    const mine = await account.as('me').save(draft('Mine', ['mine']))
    const { page: first } = await onMyField(account)
    await act(async () => void (await first.sessions.open(mine.id)))
    expect(first.sessions.current).toMatchObject({ id: mine.id, name: 'Mine', shared: null, mark: null })

    const { link, kept, second } = await startedAgain(account, first)
    expect(readStoredMark(kept)).toBeNull()
    expect(second.sessions.current).toEqual(link)
    expect(ids(second.arrangement)).toEqual(['mine'])
    expect(second.sessions.unsaved).toBe(false)
  })

  it('is still that link straight after Save a copy: the piece the browser keeps carries the other piece’s mark no longer', async () => {
    const account = fakeServer({ shares: true })
    const { page: first } = await onMyField(account)
    await act(async () => void (await first.sessions.save(undefined, { copy: true })))
    expect(first.sessions.current).toMatchObject({ id: 2, name: 'Evening', shared: null, mark: null })

    const { link, kept, second } = await startedAgain(account, first)
    expect(readStoredMark(kept)).toBeNull()
    expect(second.sessions.current).toEqual(link)
    expect(second.sessions.unsaved).toBe(false)
    expect(ids(second.arrangement)).toEqual(['a'])
  })

  it('is still that link straight after the first save under a name, once the share had ended', async () => {
    const account = fakeServer({ shares: true })
    const { robin, page: first } = await onMyField(account)
    const [share] = await robin.shares(1)
    await robin.endShare(1, share.id)
    await act(async () => void (await first.sessions.sync()))
    await act(async () => void (await first.sessions.save('Evening')))
    expect(first.sessions.current).toMatchObject({ id: 2, name: 'Evening', shared: null, mark: null })

    const { link, second } = await startedAgain(account, first)
    expect(second.sessions.current).toEqual(link)
    expect(second.sessions.unsaved).toBe(false)
  })

  it('is still that link straight after its owner signed in on the page', async () => {
    const account = fakeServer({ shares: true })
    const { page: first } = await onMyField(account)
    await signInAs(first, account.people.other)
    expect(first.sessions.current).toMatchObject({ id: 1, shared: null, mark: null, account: account.people.other.id })

    const link = first.sessions.current
    const kept = asKept(first.storage)
    first.unmount()
    const second = setup({ account, as: account.people.other, storage: kept })
    await settle()
    expect(second.sessions.current).toEqual(link)
    expect(second.sessions.unsaved).toBe(false)
  })
})

describe('a newer save by someone else', () => {
  it('is asked about before it is opened, with nothing changed here', async () => {
    const account = fakeServer({ shares: true })
    const { robin, page: first, storage } = await mineSharedWithRobin(account)
    first.unmount()
    await robin.save({ ...draft('Evening', ['a', 'robin']), id: 1, revision: 0 })

    account.calls.length = 0
    const page = setup({ account, storage })
    await settle()
    expect(page.sessions.newer).toMatchObject({ theirs: { id: 1, revision: 1 }, mine: true, savedBy: { name: 'Robin' } })
    expect(ids(page.arrangement)).toEqual(['a'])
    expect(page.sessions.current).toMatchObject({ id: 1, revision: 0, shared: null })
    expect(account.calls).not.toContain('open 1')
  })

  it('is asked about too on someone else’s piece where the server cannot say who saved it', async () => {
    const account = fakeServer({ shares: true })
    const { robin, page: first } = await onMyField(account)
    first.unmount()
    // Saved by its owner while the site ran a build from before pieces were shared, which keeps no record of who saved.
    account.state.shares = false
    await robin.save({ ...draft('Evening', ['a', 'robin']), id: 1, revision: 0 })
    account.state.shares = true

    const page = setup({ account, storage: first.storage })
    await settle()
    expect(page.sessions.newer).toMatchObject({ theirs: { id: 1, revision: 1 }, mine: true, savedBy: { name: null } })
    expect(ids(page.arrangement)).toEqual(['a'])
    expect(page.sessions.current).toMatchObject({ id: 1, revision: 0, shared: { by: 'Robin' } })
  })

  it('still comes by itself where it is the person’s own save of someone else’s piece', async () => {
    const account = fakeServer({ shares: true })
    const { page: first } = await onMyField(account)
    const opened = first.sessions.current?.mark
    first.unmount()
    await account.as('me').save({ ...draft('Evening', ['a', 'elsewhere']), id: 1, revision: 0 })

    const page = setup({ account, storage: first.storage })
    await settle()
    expect(ids(page.arrangement)).toEqual(['a', 'elsewhere'])
    expect(page.sessions.newer).toBeNull()
    expect(page.sessions.current).toMatchObject({ id: 1, revision: 1, shared: { by: 'Robin' }, edited: false })
    // Other content took the field: the link has another mark, and the piece the browser keeps carries it.
    expect(page.sessions.current?.mark).not.toBe(opened)
    expect(readStoredMark(page.storage)).toBe(page.sessions.current?.mark)
  })

  it('still comes by itself where it is the person’s own save of their own piece', async () => {
    const account = fakeServer({ shares: true })
    const { page: first, storage } = await mineSharedWithRobin(account)
    first.unmount()
    await account.as('me').save({ ...draft('Evening', ['a', 'elsewhere']), id: 1, revision: 0 })

    const page = setup({ account, storage })
    await settle()
    expect(ids(page.arrangement)).toEqual(['a', 'elsewhere'])
    expect(page.sessions.newer).toBeNull()
    expect(page.sessions.current).toMatchObject({ id: 1, revision: 1, shared: null })
  })

  it('names the other person after their save went over this one, and does not say that opening it loses nothing', async () => {
    const account = fakeServer({ shares: true })
    const { robin, page } = await mineSharedWithRobin(account)
    await robin.save({ ...draft('Evening', ['robin']), id: 1, revision: 0 })
    // Each keeps theirs in turn: this page first, then the other person.
    act(() => page.arrangement.commit([stroke('mine')], 'Paint'))
    expect(await refusal(() => page.sessions.save())).toBeInstanceOf(SessionConflict)
    await act(async () => void (await page.sessions.settle('mine')))
    expect(page.sessions.current).toMatchObject({ revision: 2, edited: false })
    await robin.save({ ...draft('Evening', ['robin', 'again']), id: 1, revision: 2 })

    let did: unknown
    await act(async () => void (did = await page.sessions.sync()))
    expect(did).toBe('newer')
    expect(page.sessions.newer).toMatchObject({ theirs: { id: 1, revision: 3 }, mine: true, savedBy: { name: 'Robin' } })
    expect(ids(page.arrangement)).toEqual(['mine'])
  })

  it('leaves the owner a piece under the next counted name with Save a copy', async () => {
    const account = fakeServer({ shares: true })
    const { robin, page } = await mineSharedWithRobin(account)
    await robin.save({ ...draft('Evening', ['a', 'robin']), id: 1, revision: 0 })
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    expect(await refusal(() => page.sessions.save())).toBeInstanceOf(SessionConflict)

    await act(async () => void (await page.sessions.save(undefined, { copy: true })))
    expect(account.kept.get(2)).toMatchObject({ name: 'Evening 2', revision: 0 })
    expect(strokesOf(account.kept.get(2)!.score)).toEqual(['a', 'mine'])
    // The other person's save is as it was.
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'robin'])
    expect(page.sessions.current).toMatchObject({ id: 2, name: 'Evening 2', shared: null, edited: false })
    expect(page.sessions.newer).toBeNull()
  })
})

describe('Save a copy of someone else’s piece', () => {
  const ownNames = async (account: ReturnType<typeof fakeServer>) =>
    (await account.as('me').list()).own.map((row) => row.name)

  it('takes the next counted name where the account has a piece of that name', async () => {
    const account = fakeServer({ shares: true })
    await account.as('me').save(draft('Evening', ['own']))
    const robin = account.as('other')
    const piece = await robin.save(draft('Evening', ['a']))
    await robin.share(piece.id, account.people.me.email)
    const page = setup({ account })
    await settle()
    await act(async () => void (await page.sessions.open(piece.id)))

    await act(async () => void (await page.sessions.save(undefined, { copy: true })))
    expect(await ownNames(account)).toEqual(['Evening 2', 'Evening'])
    expect(page.sessions.current).toMatchObject({
      id: 3,
      name: 'Evening 2',
      shared: null,
      account: account.people.me.id,
      mark: null,
    })
    expect(page.sessions.whose).toBeNull()
    // The piece itself is as its owner saved it.
    expect(account.kept.get(piece.id)).toMatchObject({ revision: 0 })
  })

  it('counts the name on once more when the server answers that it is taken', async () => {
    const account = fakeServer({ shares: true })
    const { page } = await onMyField(account)
    // Saved from another browser since the list was read here.
    await account.as('me').save(draft('Evening', ['own']))

    await act(async () => void (await page.sessions.save(undefined, { copy: true })))
    expect(await ownNames(account)).toEqual(['Evening 2', 'Evening'])
    expect(page.sessions.current).toMatchObject({ id: 3, name: 'Evening 2', shared: null })
  })
})

describe('a server from before pieces were shared', () => {
  it('keeps the link of someone else’s piece and says that it cannot be saved there; a copy can', async () => {
    const account = fakeServer({ shares: true })
    const { page } = await onMyField(account)
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    expect(page.sessions.cannotSave).toBe(false)
    // The site's code is rolled back.
    account.state.shares = false

    const said = 'This server cannot save a piece that is shared with you. Save a copy keeps it in your own account.'
    expect((await refusal(() => page.sessions.save())).message).toBe(said)
    expect(page.sessions.cannotSave).toBe(true)
    await act(async () => void (await page.sessions.sync()))
    expect(page.sessions.shared).toBeNull()
    expect(page.sessions.cannotSave).toBe(true)
    expect(page.sessions.current).toMatchObject({ id: 1, shared: { by: 'Robin' }, edited: true })
    expect(page.sessions.ended).toBeNull()
    expect(account.kept.get(1)).toMatchObject({ revision: 0 })

    await act(async () => void (await page.sessions.save(undefined, { copy: true })))
    expect(account.kept.get(2)).toMatchObject({ name: 'Evening' })
    expect(strokesOf(account.kept.get(2)!.score)).toEqual(['a', 'mine'])
    expect(page.sessions.current).toMatchObject({ id: 2, name: 'Evening', shared: null, edited: false })
    expect(page.sessions.cannotSave).toBe(false)
  })

  it('writes the file of someone else’s piece in the desktop app, and says with it that this server cannot save the piece', async () => {
    const account = fakeServer({ shares: true })
    const { page } = await onMyField(account, { files: disk() })
    await act(async () => void (await page.sessions.saveFile({ as: true })))
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    account.state.shares = false

    let written: Awaited<ReturnType<SavedSessions['saveFile']>> = null
    await act(async () => void (written = await page.sessions.saveFile()))
    expect(written).toMatchObject({
      path: PLACE,
      account: 'behind',
      note: 'Saved to its file. This server cannot save a piece that is shared with you. Save a copy keeps it in your own account.',
    })
    expect(page.sessions.cannotSave).toBe(true)
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, shared: { by: 'Robin' }, behind: true, edited: false })
    // As the first save of its file left it.
    expect(account.kept.get(1)).toMatchObject({ revision: 1 })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a'])

    // Nothing of it is asked of that server at a look, and the save it is owed goes once the site shares pieces again.
    account.calls.length = 0
    await act(async () => void (await page.sessions.sync()))
    expect(account.calls).toEqual(['list'])
    account.state.shares = true
    await act(async () => void (await page.sessions.sync()))
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'mine'])
    expect(page.sessions.current).toMatchObject({ id: 1, revision: 2, behind: false, shared: { by: 'Robin' } })
    expect(page.sessions.cannotSave).toBe(false)
  })
})

describe('the pieces shared with the account', () => {
  it('are listed apart from its own, and as not opened until each has been opened once', async () => {
    const account = fakeServer({ shares: true })
    const robin = account.as('other')
    for (const name of ['Evening', 'Morning']) {
      const piece = await robin.save(draft(name, ['a']))
      await robin.share(piece.id, account.people.me.email)
    }
    const page = setup({ account })
    await settle()
    expect(page.sessions.shared?.map((row) => [row.id, row.name, row.by, row.opened])).toEqual([
      [2, 'Morning', 'Robin', false],
      [1, 'Evening', 'Robin', false],
    ])
    expect(page.sessions.unopened.map((row) => row.id)).toEqual([2, 1])
    expect(page.sessions.sessions).toEqual([])

    await act(async () => void (await page.sessions.open(1)))
    expect(page.sessions.unopened.map((row) => row.id)).toEqual([2])
    await act(async () => void (await page.sessions.refresh()))
    expect(page.sessions.unopened.map((row) => row.id)).toEqual([2])
    expect(page.sessions.shared?.map((row) => row.id)).toEqual([2, 1])
  })

  it('lose a row when the person takes it off their list', async () => {
    const account = fakeServer({ shares: true })
    await sharedWithMe(account)
    const page = setup({ account })
    await settle()
    act(() => page.arrangement.commit([stroke('mine')], 'Paint'))

    await act(async () => void (await page.sessions.leaveShared(1)))
    expect(page.sessions.shared).toEqual([])
    expect((await account.as('me').list()).shared).toEqual([])
    // Its owner still has it.
    expect((await account.as('other').list()).own.map((row) => row.id)).toEqual([1])
    expect(ids(page.arrangement)).toEqual(['mine'])
  })

  it('leave the field as a piece saved nowhere when the one taken off the list is on it, with nothing said of a share that ended', async () => {
    const account = fakeServer({ shares: true })
    const { page } = await onMyField(account)

    await act(async () => void (await page.sessions.leaveShared(1)))
    expect(page.sessions.shared).toEqual([])
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.whose).toBeNull()
    expect(page.sessions.unsaved).toBe(true)
    expect(page.sessions.ended).toBeNull()
    expect(ids(page.arrangement)).toEqual(['a'])
  })

  it('are copied into the account’s own on the server, with the field left as it is', async () => {
    const account = fakeServer({ shares: true })
    await sharedWithMe(account)
    const page = setup({ account })
    await settle()
    act(() => page.arrangement.commit([stroke('mine')], 'Paint'))

    let copy: unknown
    await act(async () => void (copy = await page.sessions.copyShared(1)))
    expect(copy).toMatchObject({ id: 2, name: 'Evening', revision: 0, leftOut: [] })
    expect(page.sessions.sessions.map((row) => [row.id, row.name])).toEqual([[2, 'Evening']])
    expect(page.sessions.shared?.map((row) => row.id)).toEqual([1])
    expect(page.sessions.current).toBeNull()
    expect(ids(page.arrangement)).toEqual(['mine'])
  })
})

describe('a list that is answered after the person signed out', () => {
  it('is the list of nobody: nothing of it is listed', async () => {
    const account = fakeServer({ shares: true })
    await sharedWithMe(account)
    await account.as('me').save(draft('Mine', ['mine']))
    const page = setup({ account })
    await settle()
    expect(page.sessions.sessions.map((row) => row.name)).toEqual(['Mine'])
    expect(page.sessions.shared?.map((row) => row.name)).toEqual(['Evening'])

    // The next list is answered late: after the person has signed out.
    const { list } = account.server
    let answer: (() => void) | null = null
    account.server.list = async () => {
      account.server.list = list
      const lists = await list()
      await new Promise<void>((resolve) => (answer = resolve))
      return lists
    }
    let listed: unknown
    const asked = page.sessions.refresh().then((rows) => void (listed = rows))
    await act(async () => void (await page.sessions.signOut()))
    expect(page.sessions.sessions).toEqual([])
    expect(page.sessions.shared).toBeNull()

    await act(async () => {
      answer?.()
      await asked
    })
    // Whoever asked is still answered.
    expect(listed).toMatchObject([{ name: 'Mine' }])
    expect(page.sessions.account).toBeNull()
    expect(page.sessions.sessions).toEqual([])
    expect(page.sessions.shared).toBeNull()
    expect(page.sessions.unopened).toEqual([])
  })
})

describe('sharing a piece of the account’s own', () => {
  it('shares it with an address, says who it is shared with, and ends a share', async () => {
    const account = fakeServer({ shares: true })
    const page = setup({ account })
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    await act(async () => void (await page.sessions.save('Evening')))

    let said: unknown
    await act(async () => void (said = await page.sessions.share(1, account.people.other.email)))
    expect(said).toBe(
      'This piece is shared with that address. An account that has it finds the piece under Shared with you. No mail is sent, so tell them yourself.',
    )
    let listed: Awaited<ReturnType<SavedSessions['shares']>> = []
    await act(async () => void (listed = await page.sessions.shares(1)))
    expect(listed).toEqual([{ id: 1, hint: 'r…@example.com', since: expect.any(String), opened: false, name: null }])
    expect(page.sessions.sessions.map((row) => [row.id, row.sharedWith])).toEqual([[1, 1]])
    expect((await account.as('other').list()).shared?.map((row) => row.id)).toEqual([1])

    await act(async () => void (await page.sessions.endShare(1, listed[0].id)))
    expect(page.sessions.sessions.map((row) => [row.id, row.sharedWith])).toEqual([[1, 0]])
    expect((await account.as('other').list()).shared).toEqual([])
  })
})

describe('on a remote', () => {
  it('refuses to share, copy, take off the list or open a shared piece, with the line about sessions', async () => {
    const account = fakeServer({ shares: true })
    await sharedWithMe(account)
    const follows = createValueStore(false)
    const page = setup({ account, station: { follows, main: () => 'Studio', own: null } })
    await settle()
    act(() => follows.set(true))
    account.calls.length = 0

    const { sessions } = page
    const asked = [
      () => sessions.share(1, account.people.other.email),
      () => sessions.shares(1),
      () => sessions.endShare(1, 1),
      () => sessions.copyShared(1),
      () => sessions.leaveShared(1),
      () => sessions.open(1),
    ]
    for (const ask of asked) {
      expect((await refusal(async () => ask())).message).toBe(
        'Sessions are opened and saved on the main station, Studio. Or press Play here.',
      )
    }
    expect(account.calls).toEqual([])
  })

  /** The station goes into control mode: the main station's piece takes the field. */
  const enter = (page: ReturnType<typeof setup>, follows: { set(value: boolean): void }) => {
    follows.set(true)
    page.arrangement.adopt(parseScore(field(['theirs'])))
  }
  const SWITCHED_OFF = 'Sessions are opened and saved on the main station, Studio. Or press Play here.'

  it('refuses a save that waited behind another while the station became one: the main station’s piece goes over nothing in the account', async () => {
    const account = fakeServer({ shares: true })
    const follows = createValueStore(false)
    const page = setup({ account, station: { follows, main: () => 'Studio', own: null } })
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    await act(async () => void (await page.sessions.save('Mine')))
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    // Save is pressed again while a save is out, the station becomes a remote, and the save that was out does not land.
    // What the second press comes to is kept: nothing waits for it until the first has been refused.
    let second: Promise<unknown> = Promise.resolve()
    const { save } = account.server
    account.server.save = async () => {
      account.server.save = save
      second = page.sessions.save().catch((error: unknown) => error)
      enter(page, follows)
      throw new ServerError('The server could not be reached.', 0)
    }
    expect(await refusal(() => page.sessions.save())).toBeInstanceOf(ServerError)
    await settle()
    expect(await second).toEqual(new Error(SWITCHED_OFF))
    expect(account.kept.get(1)).toMatchObject({ revision: 0 })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a'])
    expect(page.sessions.current).toMatchObject({ id: 1, name: 'Mine', revision: 0 })
  })

  it('refuses a save to the file that waited behind another while the station became one: the file keeps this station’s piece', async () => {
    const account = fakeServer({ shares: true })
    const files = disk()
    const follows = createValueStore(false)
    const page = setup({ account, files, station: { follows, main: () => 'Studio', own: null } })
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    await act(async () => void (await page.sessions.saveFile({ as: true })))
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    // The file is asked to be saved again while it is being written, and the station becomes a remote meanwhile.
    let second: Promise<unknown> = Promise.resolve()
    const { save } = files
    files.save = async (file) => {
      files.save = save
      second = page.sessions.saveFile().catch((error: unknown) => error)
      enter(page, follows)
      return save(file)
    }
    await act(async () => void (await page.sessions.saveFile()))
    await settle()
    expect(await second).toEqual(new Error(SWITCHED_OFF))
    expect(strokesOf((await readSessionFile((await files.open(PLACE))!.bytes)).score)).toEqual(['a', 'b'])
    expect(page.sessions.current).toMatchObject({ file: PLACE, name: 'Evening' })
  })
})
