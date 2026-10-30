// The account behind the tools' test page (`testing.ts`): the person the page
// is signed in as, and a second person, each answered as the Rails app answers
// them. The tools' tests lean on it, so what it does is held here.

import { describe, expect, it } from 'vitest'

import { ServerError, SessionConflict, ShareEnded } from '@/pages/live/saved-sessions'
import { testStroke } from '@/station/piece-testing'

import { createTestHost, type TestHost } from './testing'

const signedIn = () => createTestHost({ account: 'sam@example.com' })
const paint = (host: TestHost, id: string, startSec = 2) =>
  void host.arrangement.commit([...host.arrangement.strokes, testStroke(id, startSec)], 'Paint')
const strokes = (host: TestHost) => host.arrangement.strokes.map((stroke) => stroke.id)
const refused = (asked: Promise<unknown>) => asked.then(() => null, (error: unknown) => error)

describe('the second person of the tests\' account', () => {
  it('has an account of their own, and a piece of theirs is listed apart and opens once they share it', async () => {
    const host = signedIn()
    const { people } = host.account
    expect(people.me).toMatchObject({ email: 'sam@example.com', name: 'Sam' })
    expect(people.other).toMatchObject({ email: 'robin@example.com', name: 'Robin' })
    expect(people.other.id).not.toBe(people.me.id)

    const robin = host.account.as('other')
    paint(host, 'theirs')
    const piece = await robin.save(host.account.draft('Evening'))
    host.newSession()
    // Theirs alone so far: to the person signed in there is no such piece.
    const gone = await refused(host.openSession(piece.id))
    expect(gone).toBeInstanceOf(ServerError)
    expect(gone).toMatchObject({ status: 404, message: 'That saved session is gone.', account: people.me.id })

    expect(await robin.share(piece.id, people.me.email)).toMatch(/^This piece is shared with that address\./)
    expect(await host.account.as('me').list()).toEqual({
      own: [],
      shared: [{ ...piece, by: 'Robin', savedBy: { name: 'Robin', you: false }, opened: false }],
      account: people.me.id,
    })
    // It is not among the person's own.
    expect(await host.listSessions()).toEqual([])

    expect(await host.openSession(piece.id)).toMatchObject({ id: piece.id, name: 'Evening', revision: 0 })
    expect(strokes(host)).toEqual(['theirs'])
    // Its owner is shown who opened it, by name.
    expect(await robin.shares(piece.id)).toMatchObject([{ hint: 's…@example.com', opened: true, name: 'Sam' }])
    expect((await host.account.as('me').list()).shared).toMatchObject([{ id: piece.id, opened: true }])
  })

  it('ends a share between two things the page asks, and the second is refused as an ended share', async () => {
    const host = signedIn()
    const { people } = host.account
    const robin = host.account.as('other')
    const piece = await robin.save(host.account.draft('Evening'))
    await robin.share(piece.id, people.me.email)
    await host.openSession(piece.id)

    const [share] = await robin.shares(piece.id)
    await robin.endShare(piece.id, share.id)

    // The save comes first: the page lets go of the piece at the first refusal, and has none to save over after it.
    for (const ended of [
      await refused(host.saveSession()),
      await refused(host.openSession(piece.id)),
      await refused(host.account.as('me').copy(piece.id)),
    ]) {
      expect(ended).toBeInstanceOf(ShareEnded)
      expect(ended).toMatchObject({ id: piece.id, status: 403, message: 'This piece is no longer shared with you.' })
    }
    expect(host.page.session).toMatchObject({ current: null, whose: null, ended: { by: 'Robin', name: 'Evening' } })
    expect((await host.account.as('me').list()).shared).toEqual([])
    // The piece on the field stays as it was, and was saved nowhere else meanwhile.
    expect(await host.listSessions()).toEqual([])
  })

  it('saves a piece the person shared with their address, and the person\'s own save from before it is refused', async () => {
    const host = signedIn()
    const { people } = host.account
    const me = host.account.as('me')
    const robin = host.account.as('other')
    paint(host, 'mine')
    const saved = await host.saveSession('Rain study')

    // The answer is the same for an address that has an account and for one that has none.
    const said = await me.share(saved.id, people.other.email)
    expect(await me.share(saved.id, 'nobody@example.com')).toBe(said)
    const opened = await robin.open(saved.id)
    expect(await me.shares(saved.id)).toMatchObject([
      { hint: 'r…@example.com', opened: true, name: 'Robin' },
      { hint: 'n…@example.com', opened: false, name: null },
    ])

    // Robin saves it from the save they opened. The name stays the one its owner gave it.
    const theirs = await robin.save({ ...host.account.draft('Robin\'s name for it'), id: saved.id, revision: opened.revision! })
    expect(theirs).toMatchObject({ id: saved.id, name: 'Rain study', revision: 1 })
    expect((await me.list()).own).toEqual([{ ...theirs, savedBy: { name: 'Robin', you: false }, sharedWith: 2 }])

    // The person's next save started from the one before theirs: it is refused, and says who saved.
    paint(host, 'more')
    const conflict = await refused(host.saveSession())
    expect(conflict).toBeInstanceOf(SessionConflict)
    expect((conflict as SessionConflict).theirs).toEqual({ ...theirs, savedBy: { name: 'Robin', you: false } })
    expect(host.page.session.newer).toEqual({
      theirs: (conflict as SessionConflict).theirs,
      mine: true,
      savedBy: { name: 'Robin' },
    })
    expect(host.page.session.unsaved).toBe(true)
  })

  it('settles a save of theirs as the page does: mine goes over it, theirs takes the field', async () => {
    const host = signedIn()
    const me = host.account.as('me')
    const robin = host.account.as('other')
    paint(host, 'mine')
    const saved = await host.saveSession('Rain study')
    await me.share(saved.id, host.account.people.other.email)
    /** Robin saves the piece as the field has it now, from the save the account has. */
    const savesIt = async () => {
      const { revision } = await robin.open(saved.id)
      return robin.save({ ...host.account.draft('Rain study'), id: saved.id, revision: revision! })
    }

    await savesIt()
    paint(host, 'more')
    expect(await refused(host.saveSession())).toBeInstanceOf(SessionConflict)
    await host.settleNewerSave('mine')
    expect(host.page.session.newer).toBeNull()
    expect(host.page.session.current).toMatchObject({ id: saved.id, revision: 2, edited: false })
    expect((await me.list()).own).toMatchObject([{ revision: 2, savedBy: { name: 'Sam', you: true } }])

    await savesIt()
    paint(host, 'extra')
    expect(await refused(host.saveSession())).toBeInstanceOf(SessionConflict)
    await host.settleNewerSave('theirs')
    expect(strokes(host)).toEqual(['mine', 'more'])
    expect(host.page.session.newer).toBeNull()
    expect(host.page.session.current).toMatchObject({ id: saved.id, revision: 3, edited: false })
  })

  it('says on the link whose piece is on the field, and never saves someone else\'s afresh', async () => {
    const host = signedIn()
    const { people } = host.account
    const robin = host.account.as('other')
    paint(host, 'theirs')
    const piece = await robin.save(host.account.draft('Evening'))
    await robin.share(piece.id, people.me.email)

    await host.openSession(piece.id)
    expect(host.page.session.current).toMatchObject({ id: piece.id, revision: 0, account: people.me.id, shared: { by: 'Robin' } })
    paint(host, 'more')
    await host.saveSession()
    expect(host.page.session.current).toMatchObject({ id: piece.id, revision: 1, shared: { by: 'Robin' } })

    // A copy of it is the person's own, and so is a piece they saved themself.
    const copy = await host.saveSession('Evening, mine', true)
    expect(host.page.session.current).toMatchObject({ id: copy.id, account: people.me.id, shared: null })

    // Its owner deletes it: the person is told the share ended, and it is not given to their account as a new piece.
    await host.openSession(piece.id)
    await robin.remove(piece.id)
    expect(await refused(host.saveSession())).toBeInstanceOf(ShareEnded)
    expect((await host.listSessions()).map((own) => own.name)).toEqual(['Evening, mine'])
  })

  it('keeps what only a piece\'s owner does from the person it is shared with', async () => {
    const host = signedIn()
    const { people } = host.account
    const me = host.account.as('me')
    const robin = host.account.as('other')
    const piece = await robin.save(host.account.draft('Evening'))
    await robin.share(piece.id, people.me.email)

    const owners = { status: 403, message: 'Only the person whose piece this is can do that.' }
    for (const asked of [me.remove(piece.id), me.shares(piece.id), me.share(piece.id, 'nobody@example.com')]) {
      const no = await refused(asked)
      expect(no).toMatchObject(owners)
      expect(no).not.toBeInstanceOf(ShareEnded)
    }
    // A copy is the person's own, under a name of its own where they have one of that name.
    expect(await me.copy(piece.id)).toMatchObject({ name: 'Evening', revision: 0, leftOut: [] })
    expect(await me.copy(piece.id)).toMatchObject({ name: 'Evening 2' })
    // Taking it off their list ends the share, for them as for its owner.
    await me.leave(piece.id)
    expect((await me.list()).shared).toEqual([])
    expect(await robin.shares(piece.id)).toEqual([])
    expect((await me.list()).own.map((own) => own.name)).toEqual(['Evening 2', 'Evening'])
  })
})

describe('which account answers the page', () => {
  it('is the second person\'s once a test says so: their lists, and none of the first person\'s pieces', async () => {
    const host = signedIn()
    const { people } = host.account
    paint(host, 'mine')
    const mine = await host.saveSession('Rain study')
    const theirs = await host.account.as('other').save(host.account.draft('Evening'))

    // Another tab of the browser signed in as Robin. This page still says Sam.
    host.account.answerAs('other')
    expect(host.page.session.account).toBe('sam@example.com')
    expect(await host.listSessions()).toMatchObject([{ id: theirs.id, name: 'Evening' }])
    expect(await refused(host.openSession(mine.id))).toMatchObject({ status: 404, account: people.other.id })
    // Sam's piece on the field is not given to Robin's account as a new one.
    paint(host, 'more')
    expect(await refused(host.saveSession())).toMatchObject({ status: 404, account: people.other.id })
    expect((await host.account.as('other').list()).own).toHaveLength(1)

    // Whoever the page is answered as, each of the two is answered as themself when a test asks as them.
    expect(await host.account.as('me').list()).toMatchObject({ own: [{ id: mine.id }], account: people.me.id })
    host.account.answerAs('me')
    expect(await host.openSession(mine.id)).toMatchObject({ name: 'Rain study' })
  })

  it('saves afresh a piece that went from the person\'s own account, as the page does', async () => {
    const host = signedIn()
    paint(host, 'mine')
    const saved = await host.saveSession('Rain study')
    // Deleted from the account in another browser.
    await host.account.as('me').remove(saved.id)

    paint(host, 'more')
    const again = await host.saveSession()
    expect(again).toMatchObject({ name: 'Rain study', revision: 0 })
    expect(again.id).not.toBe(saved.id)
    expect(host.page.session.current).toMatchObject({ id: again.id, edited: false })
  })
})
