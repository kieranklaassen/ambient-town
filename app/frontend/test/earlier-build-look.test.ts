// A page of the build from before a piece could be shared, looking at the
// account's list where another person saved the owner's piece last. That
// build knows nothing of a save by anyone else: it goes by the `revision` of
// the piece's row, and opens a higher one than it holds by itself. So the row
// says the owner's last save there, and the piece's own count beside it as
// `latest`, which that build does not read. These tests hold that build's
// look (`earlier-build.ts`) against such a row: what it does there is known
// and accepted, and a change to what the list says as `revision` shows here.

import { describe, expect, it } from 'vitest'

import { SessionConflict } from '@/pages/live/saved-sessions'

import { earlierLook, type EarlierSessionLink } from './earlier-build'
import { fakeServer } from './fake-session-server'

const PIECE = { name: 'Dusk', score: {}, made: [], takes: [] }

/**
 * The owner's piece, saved by the owner twice and then by the person it is
 * shared with, and its row as the Rails app lists it for the owner (`own_rows`
 * of `arrangements_controller.rb`): `revision` is the owner's last save,
 * `latest` the piece's. The server of these tests lists a row as this build
 * has read it, with the piece's own count for its revision and no word of the
 * owner's last save, so the row is put together here: the count from that
 * list, the owner's last save from what their save was answered.
 */
async function savedByAnotherLast() {
  const account = fakeServer({ shares: true })
  const { id } = await account.server.save(PIECE)
  const own = await account.server.save({ ...PIECE, id })
  await account.server.share(id, account.people.other.email)
  await account.as('other').save({ ...PIECE, id, revision: own.revision! })

  const [listed] = (await account.server.list()).own
  const row = {
    id,
    name: listed.name,
    updated_at: listed.updatedAt,
    revision: own.revision,
    latest: listed.revision,
    shared_with: listed.sharedWith,
    saved_by: listed.savedBy,
  }

  /** The link an earlier build's page holds to the piece: at the owner's last save, which that page made or opened. */
  const link = (held: Partial<EarlierSessionLink> = {}): EarlierSessionLink => ({
    id,
    file: null,
    name: listed.name,
    edited: false,
    revision: own.revision,
    behind: false,
    ...held,
  })
  /** That page's save, from the revision it holds, as the server answers it. */
  const save = () => account.server.save({ ...PIECE, id, revision: own.revision! })
  return { row, link, save }
}

describe('an earlier build looks at a piece another person saved last', () => {
  it('is listed the owner’s last save as the revision, and the piece’s own beside it', async () => {
    const { row } = await savedByAnotherLast()
    expect(row).toMatchObject({ revision: 1, latest: 2, shared_with: 1, saved_by: { name: 'Robin', you: false } })
  })

  it('takes a refused save as settled when its window is back at the front: the panel goes, and is back at the next Save', async () => {
    const { row, link, save } = await savedByAnotherLast()
    // Its Save is refused, which is what its panel asks about: the changes are still its own.
    const refused = await save().catch((error: unknown) => error)
    expect(refused).toBeInstanceOf(SessionConflict)
    expect((refused as SessionConflict).theirs.revision).toBe(row.latest)

    // The list says no more than the page holds.
    expect(earlierLook(link({ edited: true }), row)).toBe('settled')
    // Nothing went to the account meanwhile: the same Save is refused again, and asks again.
    await expect(save()).rejects.toBeInstanceOf(SessionConflict)
  })

  it('sends the save its file has again in the desktop app, where the account refuses it as before', async () => {
    const { row, link, save } = await savedByAnotherLast()
    // The file was written, and the account refused the save that went with it.
    expect(earlierLook(link({ file: '/music/Dusk.ambient', behind: true }), row)).toBe('push again')
    await expect(save()).rejects.toBeInstanceOf(SessionConflict)
  })

  it('does not open the other person’s save by itself when it starts', async () => {
    const { row, link } = await savedByAnotherLast()
    // The look at the start is the one that may open a newer save by itself.
    expect(earlierLook(link(), row, true)).toBe('settled')
    // Listed at the piece’s own count, the row would be a newer save of the owner’s to that build.
    expect(earlierLook(link(), { ...row, revision: row.latest }, true)).toBe('pull')
  })
})
