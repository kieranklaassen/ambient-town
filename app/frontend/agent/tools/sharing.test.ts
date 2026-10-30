// Sharing a piece, as an agent does it: the account's name, the site's
// invitations, who a session is shared with, and a copy of one that is shared
// with the account. The host's account knows two people (`testing.ts`): the
// one the page is signed in as, Sam, and a second, Robin.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import { switchedOffInfo } from '@/pages/live/station-words'
import type { Invitation } from '@/pages/live/use-invitations'
import { CLAIM_KEPT_MS, ROSTER_WAIT_MS } from '@/station/roster'

import { COVERAGE } from '../coverage'
import { runTool } from '../run'
import { refusalSentence, toolRoute } from '../station-routes'
import { createTestStations, type TestStation, type TestStations } from '../station-testing'
import { createTestHost, type TestHost } from '../testing'
import type { ToolOutcome } from '../tool'
import { DIRECT_TOOLS } from '../window-tools'
import { FOUND_IN_FULL, searchTools } from './finding'
import { AGENT_TOOLS, agentTool } from './index'

const SAM = 'sam@example.com'
const ROBIN = 'robin@example.com'
const [SOUND] = FACTORY_SAMPLES

/** What the server says of a share, whoever the address is. */
const SHARED_SAID =
  'This piece is shared with that address. An account that has it finds the piece under Shared with you. No mail is sent, so tell them yourself.'

const NO_ACCOUNT = /^There is no account here/
const SIGNED_OUT = /^Nobody is signed in/

const signedIn = () => createTestHost({ account: SAM })

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Record<string, any>
}

async function refusal(host: TestHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused: ${JSON.stringify(outcome.result)}`)
  return outcome.error
}

/** A stroke on the field, so that a session has something in it. */
const paint = (host: TestHost, startSec = 0) => call(host, 'add_strokes', { strokes: [{ soundId: SOUND.id, startSec }] })

/** Sam saves what is on the field under `name`. */
async function saved(host: TestHost, name = 'Rain study'): Promise<number> {
  await paint(host)
  return (await call(host, 'save_session', { name })).sessionId as number
}

/** Robin has a piece of their own with one stroke in it, shared with Sam; the field is empty again. */
async function sharedWithSam(host: TestHost, name = 'Evening'): Promise<number> {
  const robin = host.account.as('other')
  await paint(host, 4)
  const piece = await robin.save(host.account.draft(name))
  await call(host, 'new_session')
  await robin.share(piece.id, SAM)
  return piece.id
}

describe('set_account_name', () => {
  it('reports the name other people see, and gives the account another', async () => {
    const host = signedIn()
    expect(await call(host, 'set_account_name')).toEqual({ name: 'Sam' })
    expect(await call(host, 'set_account_name', { name: 'Sam K' })).toEqual({ name: 'Sam K', was: 'Sam' })
    expect(await call(host, 'set_account_name')).toEqual({ name: 'Sam K' })

    // It is the name the other person is shown as whose piece it is.
    const piece = await saved(host)
    await call(host, 'share_session', { sessionId: piece, email: ROBIN })
    expect((await host.account.as('other').list()).shared).toMatchObject([{ id: piece, by: 'Sam K' }])
  })

  it('passes on why the server did not take a name, and leaves the name as it was', async () => {
    const host = signedIn()
    expect(await refusal(host, 'set_account_name', { name: 'x'.repeat(41) })).toBe('A name is 1 to 40 characters.')
    expect(await call(host, 'set_account_name')).toEqual({ name: 'Sam' })
  })

  it('says so where there is no account to name, in words about the account', async () => {
    expect(await refusal(createTestHost(), 'set_account_name', { name: 'Sam' })).toMatch(NO_ACCOUNT)
    expect(await refusal(createTestHost({ server: true }), 'set_account_name')).toMatch(SIGNED_OUT)
  })
})

describe('invite_person', () => {
  it('makes an invitation and says its address is on the screen: no answer, state or hint holds the address or what it ends in', async () => {
    const host = signedIn()
    const said: unknown[] = []
    const asked = async (name: string, args: unknown = {}) => {
      const answer = await call(host, name, args)
      said.push(answer)
      return answer
    }
    expect(await asked('invite_person')).toEqual({ invitations: [] })

    const made = await asked('invite_person', { email: ' Pat@Example.com ' })
    expect(made.invited).toBe('p…@example.com')
    expect(made.note).toMatch(/on the screen/)
    expect(made.note).toMatch(/never in a tool's answer/)
    expect(made.invitations).toEqual([{ invitationId: 1, hint: 'p…@example.com', state: 'waiting', expiresAt: expect.any(String) }])
    expect(await asked('invite_person')).toEqual({ invitations: made.invitations })
    await asked('get_state')

    // The page shows the address, which ends in the token that opens the invitation.
    const address = host.invitationNote
    expect(address).toMatch(/\/join#.{8,}$/)
    const token = address!.slice(address!.indexOf('#') + 1)
    const everything = JSON.stringify(said).toLowerCase()
    expect(everything).not.toContain(token.toLowerCase())
    expect(everything).not.toContain('/join')
    expect(everything).not.toContain('pat@example.com')
  })

  it('cancels an invitation that waits, and passes on what the server says of one that does not', async () => {
    const host = signedIn()
    await call(host, 'invite_person', { email: 'pat@example.com' })
    // The person has sent Pat's address on, and put its note away.
    host.dismissInvitationNote()
    await call(host, 'invite_person', { email: 'lee@example.com' })
    expect(await call(host, 'invite_person', { cancel: 1 })).toEqual({
      cancelled: 1,
      invitations: [{ invitationId: 2, hint: 'l…@example.com', state: 'waiting', expiresAt: expect.any(String) }],
    })
    expect(await refusal(host, 'invite_person', { cancel: 1 })).toBe('No invitation waits there any more.')
    // With Lee's note put away too, the next address goes to the server.
    host.dismissInvitationNote()
    // What is no address, and an address that has an account, are refused in the server's words, with no address in them.
    expect(await refusal(host, 'invite_person', { email: 'kim' })).toBe('That does not look like an email address.')
    expect(await refusal(host, 'invite_person', { email: ROBIN })).toBe(
      'That address has an account already, so it gets no invitation.',
    )
    // One thing a call: an address to invite, or an invitation to cancel.
    expect(await refusal(host, 'invite_person', { email: 'kim@example.com', cancel: 2 })).toMatch(/not both/)
    expect((await call(host, 'invite_person')).invitations).toHaveLength(1)
  })

  it('makes no invitation for another address while the note of one is up, and none of it holds an address', async () => {
    const host = signedIn()
    const said: unknown[] = []
    const waiting = async () => {
      const { invitations } = await call(host, 'invite_person')
      said.push(invitations)
      return invitations.map((row: { invitationId: number }) => row.invitationId)
    }
    said.push(await call(host, 'invite_person', { email: 'pat@example.com' }))
    const pats = host.invitationNote

    // Pat's address is still on the screen: Lee's would take its place before the person has sent it on.
    const refused = await refusal(host, 'invite_person', { email: 'lee@example.com' })
    said.push(refused)
    expect(refused).toMatch(/invitation for p…@example\.com is still on the screen/)
    expect(refused).toMatch(/shown once/)
    expect(refused).toMatch(/take its place/)
    expect(refused).toMatch(/is the person's/)
    expect(refused).toMatch(/Nothing was made\.$/)
    expect(host.invitationNote).toBe(pats)
    expect(await waiting()).toEqual([1])

    // The person puts the note away, as its × does: Lee is invited.
    host.dismissInvitationNote()
    const lees = await call(host, 'invite_person', { email: 'lee@example.com' })
    said.push(lees)
    expect(lees.invited).toBe('l…@example.com')
    expect(await waiting()).toEqual([2, 1])

    // The same address again goes through: the invitation and its note take the place of the ones before.
    said.push(await call(host, 'invite_person', { email: ' Lee@Example.com ' }))
    expect(await waiting()).toEqual([3, 1])
    expect(host.invitationNote).toMatch(/\/join#/)
    expect(host.invitationNote).not.toBe(pats)

    // Once the invitation in the note is cancelled there is no note to keep.
    said.push(await call(host, 'invite_person', { cancel: 3 }))
    said.push(await call(host, 'invite_person', { email: 'kim@example.com' }))
    expect(await waiting()).toEqual([4, 1])

    said.push(await call(host, 'get_state'))
    const everything = JSON.stringify(said).toLowerCase()
    for (const held of ['pat@', 'lee@', 'kim@', '/join', 'made-up-token']) expect(everything, held).not.toContain(held)
    expect(agentTool('invite_person')!.description).toMatch(/one invitation's address at a time/)
  })

  it('says until when an invitation waits and whose account one made, and no address', async () => {
    const host = signedIn()
    // As the server lists them: one that waits, two that made an account, the second with no name yet, and one that ran out.
    const rows: Invitation[] = [
      { id: 4, email: 'pat@example.com', state: 'waiting', expiresAt: '2026-10-12T09:00:00.000Z', name: null },
      { id: 3, email: 'lee@example.com', state: 'accepted', expiresAt: '2026-10-09T09:00:00.000Z', name: 'Lee' },
      { id: 2, email: 'kim@example.com', state: 'accepted', expiresAt: '2026-10-08T09:00:00.000Z', name: null },
      { id: 1, email: 'ash@example.com', state: 'expired', expiresAt: '2026-09-01T09:00:00.000Z', name: null },
    ]
    host.invitations!.look = async () => rows
    const listed = await call(host, 'invite_person')
    expect(listed).toEqual({
      invitations: [
        { invitationId: 4, hint: 'p…@example.com', state: 'waiting', expiresAt: '2026-10-12T09:00:00.000Z' },
        { invitationId: 3, hint: 'l…@example.com', state: 'accepted', name: 'Lee' },
        { invitationId: 2, hint: 'k…@example.com', state: 'accepted' },
        { invitationId: 1, hint: 'a…@example.com', state: 'expired' },
      ],
    })
    expect(JSON.stringify(listed)).not.toMatch(/(pat|lee|kim|ash)@/)
    const { description } = agentTool('invite_person')!
    expect(description).toMatch(/expiresAt/)
    expect(description).toMatch(/the name of the account it made/)
  })

  it('answers that an invitation was made or cancelled where the list cannot be read after it, and fails where only the list was asked for', async () => {
    const host = signedIn()
    const invitations = host.invitations!
    const { look } = invitations
    // The server is not reached for the list: the page resolves null and leaves why in its note.
    const down = 'The server could not be reached. Nothing was changed.'
    const unread = async () => {
      invitations.note = down
      return null
    }

    invitations.look = unread
    const made = await call(host, 'invite_person', { email: 'pat@example.com' })
    expect(made).toEqual({
      invited: 'p…@example.com',
      note: expect.stringMatching(/on the screen/),
      notListed: expect.stringMatching(/^The change was made\./),
    })
    expect(made.notListed).toMatch(/could not be listed just now/)
    expect(made.notListed).toMatch(/invite_person with no argument/)
    // A call that only lists has nothing else to answer with.
    expect(await refusal(host, 'invite_person')).toBe(down)
    // Made once: the address is on the screen, and the list has the one invitation.
    expect(host.invitationNote).toMatch(/\/join#/)
    invitations.look = look
    expect((await call(host, 'invite_person')).invitations).toMatchObject([{ invitationId: 1, state: 'waiting' }])

    invitations.look = unread
    expect(await call(host, 'invite_person', { cancel: 1 })).toEqual({ cancelled: 1, notListed: made.notListed })
    invitations.look = look
    expect(await call(host, 'invite_person')).toEqual({ invitations: [] })
  })

  it('is the site owner\'s alone: another account is told so, and nothing is listed for it', async () => {
    const host = signedIn()
    // An account an invitation made: the page has no invitations for it.
    host.invitations = null
    for (const args of [{}, { email: 'pat@example.com' }, { cancel: 1 }]) {
      expect(await refusal(host, 'invite_person', args)).toMatch(/^Only the site's owner makes invitations/)
    }
    // And where the server will not list them, what it said is the answer, not an empty list.
    const owner = signedIn()
    owner.account.answerAs('other')
    expect(await refusal(owner, 'invite_person')).toBe("Only the site's owner makes invitations.")
  })

  it('says so where there is no account, and is the person\'s to allow', async () => {
    expect(await refusal(createTestHost(), 'invite_person')).toMatch(NO_ACCOUNT)
    expect(await refusal(createTestHost({ server: true }), 'invite_person', { email: 'pat@example.com' })).toMatch(SIGNED_OUT)
    const tool = agentTool('invite_person')!
    expect(tool.consequential).toBe(true)
    expect(tool.description).toMatch(/ask the person first/i)
  })
})

describe('share_session', () => {
  it('shares a session with an address and answers with no address: a hint, and a name once the other person opened it', async () => {
    const host = signedIn()
    const robin = host.account.as('other')
    await call(host, 'set_account_name', { name: 'Sam K' })
    const piece = await saved(host)
    expect(await call(host, 'share_session', { sessionId: piece })).toEqual({ sessionId: piece, name: 'Rain study', sharedWith: [] })

    const shared = await call(host, 'share_session', { sessionId: piece, email: ' Robin@Example.com ' })
    expect(shared).toEqual({
      sessionId: piece,
      name: 'Rain study',
      note: SHARED_SAID,
      sharedWith: [{ shareId: 1, name: null, hint: 'r…@example.com', since: expect.any(String), opened: false }],
    })
    // When it was shared, as the server wrote it.
    expect(new Date(shared.sharedWith[0].since).toISOString()).toBe(shared.sharedWith[0].since)
    expect(JSON.stringify(shared).toLowerCase()).not.toContain(ROBIN)

    // The same words for an address nobody has an account with.
    const unknown = await call(host, 'share_session', { sessionId: piece, email: 'nobody@example.com' })
    expect(unknown.note).toBe(SHARED_SAID)

    // Robin opens it, and is a name from then on.
    await robin.open(piece)
    const who = await call(host, 'share_session', { sessionId: piece })
    expect(who).toEqual({
      sessionId: piece,
      name: 'Rain study',
      sharedWith: [
        { shareId: 1, name: 'Robin', hint: 'r…@example.com', since: shared.sharedWith[0].since, opened: true },
        { shareId: 2, name: null, hint: 'n…@example.com', since: expect.any(String), opened: false },
      ],
    })
    expect(agentTool('share_session')!.description).toMatch(/since when \(since\)/)
    expect(JSON.stringify([unknown, who]).toLowerCase()).not.toMatch(/robin@|nobody@/)
  })

  it('ends a share by its shareId, and asks which when none is named', async () => {
    const host = signedIn()
    const robin = host.account.as('other')
    const piece = await saved(host)
    await call(host, 'share_session', { sessionId: piece, email: ROBIN })
    await robin.open(piece)

    expect(await refusal(host, 'share_session', { sessionId: piece, shared: false })).toMatch(/shareId/)
    // One thing a call: an address to share with, or a share to end.
    expect(await refusal(host, 'share_session', { sessionId: piece, shared: false, shareId: 1, email: 'pat@example.com' })).toMatch(/not both/)
    // A shareId is for ending: with nothing said of ending, nothing is ended.
    expect(await refusal(host, 'share_session', { sessionId: piece, shareId: 1 })).toMatch(/shared false/)
    expect((await robin.list()).shared).toHaveLength(1)

    expect(await call(host, 'share_session', { sessionId: piece, shared: false, shareId: 1 })).toEqual({
      sessionId: piece,
      name: 'Rain study',
      ended: 1,
      sharedWith: [],
    })
    expect((await robin.list()).shared).toEqual([])
    expect(await refusal(host, 'share_session', { sessionId: piece, shared: false, shareId: 1 })).toBe('That share has ended already.')
  })

  it('answers that a session was shared or a share ended where the list cannot be read after it, and fails where only the list was asked for', async () => {
    const host = signedIn()
    const robin = host.account.as('other')
    const piece = await saved(host)
    const { sessionShares } = host
    const down = 'The server could not be reached.'
    host.sessionShares = () => Promise.reject(new Error(down))

    const shared = await call(host, 'share_session', { sessionId: piece, email: ROBIN })
    expect(shared).toEqual({
      sessionId: piece,
      name: 'Rain study',
      note: SHARED_SAID,
      notListed: expect.stringMatching(/^The change was made\./),
    })
    expect(shared.notListed).toMatch(/could not be listed just now/)
    expect(shared.notListed).toMatch(/share_session with the sessionId alone/)
    expect((await robin.list()).shared).toMatchObject([{ id: piece }])
    // A call that only lists has nothing else to answer with.
    expect(await refusal(host, 'share_session', { sessionId: piece })).toBe(down)

    expect(await call(host, 'share_session', { sessionId: piece, shared: false, shareId: 1 })).toEqual({
      sessionId: piece,
      name: 'Rain study',
      ended: 1,
      notListed: shared.notListed,
    })
    expect((await robin.list()).shared).toEqual([])
    host.sessionShares = sessionShares
    expect(await call(host, 'share_session', { sessionId: piece })).toEqual({ sessionId: piece, name: 'Rain study', sharedWith: [] })
  })

  it('takes a piece that is shared with the account off its list, and leaves sharing it to whose it is', async () => {
    const host = signedIn()
    const robin = host.account.as('other')
    const piece = await sharedWithSam(host)

    // Sharing it onward, and reading who else has it, are its owner's alone.
    for (const args of [{ email: 'pat@example.com' }, {}]) {
      const said = await refusal(host, 'share_session', { sessionId: piece, ...args })
      expect(said).toMatch(/Robin's piece/)
      expect(said).toMatch(/only Robin/)
      expect(said).toMatch(/shared false/)
    }
    expect(await robin.shares(piece)).toHaveLength(1)

    // On the field when it is taken off the list: the field stays, saved nowhere in the account.
    await call(host, 'open_session', { sessionId: piece })
    const left = await call(host, 'share_session', { sessionId: piece, shared: false })
    expect(left).toMatchObject({ sessionId: piece, left: true })
    expect(left.note).toMatch(/off this account's list/)
    expect(left.note).toMatch(/stays with Robin/)
    expect(left.note).toMatch(/save_session with copy and a name keeps it/)
    expect((await call(host, 'list_saved_sessions')).sharedWithYou).toEqual([])
    expect(await robin.shares(piece)).toEqual([])
    expect(host.arrangement.strokes).toHaveLength(1)
    const { session } = await call(host, 'get_state')
    expect(session).toEqual({ account: SAM, saved: null, unsavedChanges: true })

    // Not on the field: nothing is said of the field, which has another session.
    const other = signedIn()
    const second = await sharedWithSam(other)
    await saved(other, 'Rain study')
    const off = await call(other, 'share_session', { sessionId: second, shared: false })
    expect(off).toEqual({ sessionId: second, left: true, note: expect.stringMatching(/stays with Robin/) })
    expect(off.note).not.toMatch(/field/)
    expect((await call(other, 'get_state')).session).toMatchObject({ saved: { name: 'Rain study' }, unsavedChanges: false })
  })

  it('says so where there is no account or no such session, and is the person\'s to allow', async () => {
    for (const name of ['share_session', 'copy_shared_session']) {
      expect(await refusal(createTestHost(), name, { sessionId: 1 }), name).toMatch(NO_ACCOUNT)
      expect(await refusal(createTestHost({ server: true }), name, { sessionId: 1 }), name).toMatch(SIGNED_OUT)
      expect(await refusal(signedIn(), name, { sessionId: 99 }), name).toMatch(/has no saved session 99/)
    }
    const tool = agentTool('share_session')!
    expect(tool.consequential).toBe(true)
    expect(tool.description).toMatch(/ask the person first/i)
  })
})

describe('copy_shared_session', () => {
  it('takes a copy of a piece that is shared with the account as a session of its own, and leaves the field alone', async () => {
    const host = signedIn()
    const piece = await sharedWithSam(host)
    await paint(host, 8)
    await paint(host, 12)

    const copy = await call(host, 'copy_shared_session', { sessionId: piece })
    expect(copy).toEqual({
      sessionId: expect.any(Number),
      name: 'Evening',
      savedAt: expect.any(String),
      copiedFrom: piece,
      note: expect.stringMatching(/as it was last saved/),
    })
    expect(copy.sessionId).not.toBe(piece)
    expect(copy.note).toMatch(/open_session/)
    // The field is what it was: two strokes, saved nowhere.
    expect(host.arrangement.strokes).toHaveLength(2)
    expect((await call(host, 'get_state')).session.saved).toBeNull()

    const listed = await call(host, 'list_saved_sessions')
    expect(listed.sessions).toEqual([{ sessionId: copy.sessionId, name: 'Evening', savedAt: copy.savedAt, onTheField: false }])
    // Robin's piece is as it was, and still shared.
    expect(listed.sharedWithYou).toMatchObject([{ sessionId: piece, by: 'Robin' }])
    // Opened, the copy is the piece as Robin last saved it.
    expect(await call(host, 'open_session', { sessionId: copy.sessionId })).toMatchObject({ name: 'Evening', strokes: 1 })
    // A second copy is under a name counted on.
    expect(await call(host, 'copy_shared_session', { sessionId: piece })).toMatchObject({ name: 'Evening 2', copiedFrom: piece })
  })

  it('cuts a name that is as long as a name may be to make room for the count', async () => {
    const host = signedIn()
    // Eighty characters, with a space where the cut for " 2" falls: the cut leaves no space behind it.
    const long = `${'n'.repeat(77)} nn`
    const piece = await sharedWithSam(host, long)
    expect(await call(host, 'copy_shared_session', { sessionId: piece })).toMatchObject({ name: long })
    const second = await call(host, 'copy_shared_session', { sessionId: piece })
    expect(second.name).toBe(`${'n'.repeat(77)} 2`)
    const names = (await call(host, 'list_saved_sessions')).sessions.map((row: { name: string }) => row.name)
    expect(names).toEqual([second.name, long])
  })

  it('names the sounds a copy was made without', async () => {
    const host = signedIn()
    const piece = await sharedWithSam(host)
    // The owner's account no longer has the audio of two of its sounds, one of them with no name.
    const copied = host.copySharedSession
    host.copySharedSession = async (id) => ({ ...(await copied(id)), leftOut: ['Rain on tin', ''] })
    expect((await call(host, 'copy_shared_session', { sessionId: piece })).leftOut).toEqual(['Rain on tin', 'one with no name'])
  })

  it('refuses a session of the account\'s own, which is copied by saving it', async () => {
    const host = signedIn()
    const piece = await saved(host)
    const said = await refusal(host, 'copy_shared_session', { sessionId: piece })
    expect(said).toMatch(/of this account's own/)
    expect(said).toMatch(/save_session/)
    expect((await call(host, 'list_saved_sessions')).sessions).toHaveLength(1)
  })
})

describe('the sharing tools on a station in control mode', () => {
  const MAIN = 'Chrome on Mac'
  let stations: TestStations

  /** Lets the line deliver and the tools run. */
  const settle = (ms = 600) => vi.advanceTimersByTimeAsync(ms)

  async function asked(on: TestStation, name: string, args: unknown = {}): Promise<ToolOutcome> {
    let outcome: ToolOutcome | undefined
    void runTool(on.host, name, args, 'script').then((value) => {
      outcome = value
    })
    await settle()
    if (!outcome) throw new Error(`${name} was not answered`)
    return outcome
  }

  beforeEach(() => {
    vi.useFakeTimers()
    // Packed as it is: what is packed is then ready within the turn, with no thread to wait for.
    vi.stubGlobal('CompressionStream', undefined)
    stations = createTestStations()
    stations.line.set({ delayMs: 5 })
  })

  afterEach(() => {
    stations.close()
    vi.restoreAllMocks()
    vi.useRealTimers()
    vi.unstubAllGlobals()
    setFieldTempo(DEFAULT_BPM)
    setFieldBars(DEFAULT_BARS)
  })

  it('refuses the two that work on saved sessions in the session sentence, main station there or gone, and runs the two of the account here', async () => {
    stations.open('mac', { name: MAIN })
    await settle(ROSTER_WAIT_MS + 600)
    const remote = stations.open('phone', { name: 'iPhone' })
    await settle(ROSTER_WAIT_MS + 600)
    expect(remote.station.choose('control')).toEqual({ ok: true })
    await settle()
    expect(remote.station.snapshot).toMatchObject({ role: 'remote', follows: true })

    const refused = { share_session: { sessionId: 1, email: 'pat@example.com' }, copy_shared_session: { sessionId: 1 } }
    for (const [name, args] of Object.entries(refused)) {
      expect(await asked(remote, name, args), name).toEqual({ ok: false, error: refusalSentence('session', MAIN) })
    }
    expect(await asked(remote, 'set_account_name', { name: 'Sam K' })).toEqual({ ok: true, result: { name: 'Sam K', was: 'Sam' } })
    expect(await asked(remote, 'invite_person')).toEqual({ ok: true, result: { invitations: [] } })

    // The main station goes for good, and none takes its place: the sentence has no station to name.
    stations.line.cut('mac')
    stations.line.gone('mac')
    await settle(CLAIM_KEPT_MS + 5000)
    expect(remote.station.snapshot).toMatchObject({ role: 'waiting', main: null })
    for (const [name, args] of Object.entries(refused)) {
      expect(await asked(remote, name, args), name).toEqual({ ok: false, error: refusalSentence('session', null) })
    }
    expect(await asked(remote, 'set_account_name')).toEqual({ ok: true, result: { name: 'Sam K' } })
  })

  it('has a route for each, and says "shared" where a remote is told what the main station does with sessions', () => {
    expect(toolRoute('set_account_name')).toEqual({ route: 'here' })
    expect(toolRoute('invite_person')).toEqual({ route: 'here' })
    expect(toolRoute('share_session')).toEqual({ route: 'refuse', reason: 'session' })
    expect(toolRoute('copy_shared_session')).toEqual({ route: 'refuse', reason: 'session' })
    expect(refusalSentence('session', MAIN)).toContain(`Sessions are opened, saved, shared and started new on the main station, ${MAIN}.`)
    expect(switchedOffInfo('session', MAIN)).toContain('Sessions are opened, saved, shared and started new there')
  })
})

describe('finding the sharing tools', () => {
  const found = (query: string) => searchTools(query, AGENT_TOOLS).map((tool) => tool.name)

  it('finds them by the words a person has for sharing', () => {
    expect(found('share this piece with alex')[0]).toBe('share_session')
    expect(found('stop sharing')[0]).toBe('share_session')
    expect(found('unshare')[0]).toBe('share_session')
    expect(found('collaborate')[0]).toBe('share_session')
    expect(found('invite a friend')[0]).toBe('invite_person')
    expect(found('change my name')[0]).toBe('set_account_name')
    expect(found('take a copy').slice(0, FOUND_IN_FULL)).toContain('copy_shared_session')
    expect(found('pieces shared with me').slice(0, FOUND_IN_FULL)).toContain('list_saved_sessions')
  })

  it('hands none of them to the model outright', () => {
    for (const name of ['set_account_name', 'invite_person', 'share_session', 'copy_shared_session']) {
      expect(agentTool(name)?.area, name).toBe('session')
      expect(DIRECT_TOOLS, name).not.toContain(name)
    }
  })
})

describe('sharing in the parity matrix', () => {
  const rows = COVERAGE.flatMap((group) => group.rows)
  const toolsAt = (where: RegExp) => rows.filter((row) => where.test(row.where)).flatMap((row) => row.tools)

  it('has a row for what each sharing control does', () => {
    expect(toolsAt(/Settings, Account, Your name/)).toEqual(['set_account_name'])
    expect(new Set(toolsAt(/Settings, Account, Invitations/))).toEqual(new Set(['invite_person']))
    expect(new Set(toolsAt(/Share on a row/))).toEqual(new Set(['share_session']))
    expect(toolsAt(/Shared with you, Copy/)).toEqual(['copy_shared_session'])
    expect(toolsAt(/Shared with you, Remove/)).toEqual(['share_session'])
    expect(toolsAt(/Shared with you, a row/)).toEqual(['open_session'])
    expect(toolsAt(/the note that says a piece was shared with you/)).toEqual(['list_saved_sessions'])
    expect(toolsAt(/Open it, Keep mine, Save a copy/)).toEqual(['sync_session', 'settle_newer_save', 'get_state'])
    expect(toolsAt(/The line under the top bar that says a share ended/)).toEqual(['get_state', 'save_session'])
  })

  it('leaves copying an invitation\'s address, sending it on and putting its note away to the person', () => {
    const note = rows.filter((row) => /^Copy an invitation's address/.test(row.action))
    expect(note).toHaveLength(1)
    expect(note[0].tools).toEqual([])
    expect(note[0].action).toMatch(/put the note that shows it away/)
    expect(note[0].where).toMatch(/Copy, and ×/)
    expect(note[0].note).toMatch(/token/)
    // An agent that looks for it finds the tool that says so.
    const found = (query: string) => searchTools(query, AGENT_TOOLS).map((tool) => tool.name)
    expect(found('copy the invitation address')[0]).toBe('invite_person')
    expect(found('send the address of an invitation on')[0]).toBe('invite_person')
  })

  it('leaves accepting an invitation to the person', () => {
    const accept = rows.filter((row) => /^Accept an invitation/.test(row.action))
    expect(accept).toHaveLength(1)
    expect(accept[0].tools).toEqual([])
    expect(accept[0].note).toMatch(/login/)
  })
})
