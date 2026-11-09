// @vitest-environment jsdom
//
// Sharing a piece, in the header's session cells: the Share panel of a piece
// of the account's own, the pieces other people share with the account under
// Shared with you, and what Save, the name and the panel about a newer save
// say of a piece that is someone else's. The Rails app is stood in for by a
// server in memory that two people have an account on
// (`fake-session-server.ts`), and the cells are wired the way the live page
// wires them.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { useEffect, useState } from 'react'
import { afterEach, describe, expect, it } from 'vitest'

import { wavBlob } from '@kieranklaassen/live-mix'

import { memoryStorage } from '@/agent/testing'
import { takeSampleId, takeUrl } from '@/audio/takes'
import { Arrangement } from '@/pages/live/arrangement'
import { MadeLibrary } from '@/pages/live/made-library'
import { packSession, type Account } from '@/pages/live/saved-sessions'
import SessionControls, {
  ShareEndedNote,
  SignInCell,
  SilentSoundsNote,
  sessionFailure,
  useShareEndedPanel,
  useSilentSoundsPanel,
  type SessionPanel,
} from '@/pages/live/session-controls'
import { SharedNote, useSharedNote } from '@/pages/live/shared-note'
import type { SessionFiles } from '@/pages/live/session-files'
import { useArrangement } from '@/pages/live/use-arrangement'
import { useSavedSessions, type SavedSessions } from '@/pages/live/use-saved-sessions'

import { fakeServer } from './fake-session-server'
import { undescribedControls } from './info-coverage'
import { NO_SOUND_FILES, PLACE, disk, draft, settle, sharedWithMe, stroke, strokesOf } from './session-fixtures'
import { memoryTakeShelf, tone } from './take-shelf'

afterEach(cleanup)

/** What the server says once a piece is shared, whether or not the address has an account. */
const SHARED_WITH_THAT_ADDRESS =
  'This piece is shared with that address. An account that has it finds the piece under Shared with you. No mail is sent, so tell them yourself.'
/** What it says to an account with no name, and what the panel says in the address field's place. */
const NAMELESS =
  'Sharing shows other people your name, and your account has none yet. Give it one under Your name in Settings.'
/** What a save of someone else's piece is refused with on a server from before pieces were shared. */
const CANNOT_SAVE_THERE =
  'This server cannot save a piece that is shared with you. Save a copy keeps it in your own account.'

interface Setup {
  account: ReturnType<typeof fakeServer>
  /** Who the page is served to; the first of the two unless a test says. */
  as?: Account | null
  /** Where session files go; none unless the test has a disk. */
  files?: SessionFiles | null
  /** The desktop app: New, Open and Save under one File cell. */
  menu?: boolean
}

/** The header's session cells and the top bar's notes about a session, on a page of their own. */
function setup({ account, as = account.people.me, files = null, menu }: Setup) {
  const held: { sessions: SavedSessions | null; arrangement: Arrangement | null } = { sessions: null, arrangement: null }
  const storage = memoryStorage()
  const takes = memoryTakeShelf().shelf

  function Page({ served }: { served: Account | null }) {
    const { arrangement, setStoredMark } = useArrangement(storage)
    const [made] = useState(() => new MadeLibrary())
    const [panel, setPanel] = useState<SessionPanel | null>(null)
    const [error, setError] = useState<string | null>(null)
    const sessions = useSavedSessions({
      server: account.server,
      files,
      account: served,
      arrangement,
      made,
      takes,
      storage,
      swap: (score) => arrangement.replace(score ?? undefined),
      soundFiles: NO_SOUND_FILES,
      setStoredMark,
    })
    held.sessions = sessions
    held.arrangement = arrangement
    const failed = (failure: unknown) => setError(sessionFailure(failure, sessions.current))
    // The account has a newer save than the one on the field started from: the panel asks.
    const newerId = sessions.newer ? `${sessions.newer.theirs.id}:${sessions.newer.theirs.revision}` : null
    useEffect(() => {
      if (newerId !== null) setPanel('newer')
      else setPanel((open) => (open === 'newer' ? null : open))
    }, [newerId])
    useSilentSoundsPanel(sessions.silent, setPanel)
    // The piece on the field is no longer shared with the account: Save asks under what name it is kept.
    useShareEndedPanel(sessions.ended, setPanel)
    const sharedNote = useSharedNote(sessions.unopened)
    // As the live page does each of these.
    const saveFile = (as: boolean) => {
      setError(null)
      sessions
        .saveFile({ as })
        .then((file) => file?.note && setError(file.note))
        .catch(failed)
    }
    return (
      <div data-lm-theme="graphite">
        <header className="al-bar">
          <SessionControls
            sessions={sessions}
            saveState="saved"
            panel={panel}
            onPanelChange={setPanel}
            onSave={() => {
              const { current } = sessions
              if (current && current.file !== null) return saveFile(false)
              if (sessions.account && current && current.id !== null) {
                setError(null)
                sessions.save().catch(failed)
                return
              }
              if (sessions.files?.keepsPaths) return saveFile(true)
              setPanel('save')
            }}
            onSaveFile={() => saveFile(true)}
            onOpen={() => setPanel('open')}
            onPickFile={() => {}}
            onOpenFile={() => {}}
            fileAsk={null}
            menu={menu}
            serverName={menu ? 'ambient.town' : null}
          />
          <SharedNote
            showing={sharedNote.showing}
            waits={error !== null || sessions.ended !== null}
            onShow={() => setPanel('open')}
            onDismiss={sharedNote.dismiss}
          />
          {error && <span data-testid="session-error">{error}</span>}
          {!error &&
            (sessions.ended ? (
              <ShareEndedNote ended={sessions.ended} />
            ) : (
              <SilentSoundsNote sessions={sessions} onShow={() => setPanel('silent')} />
            ))}
          <SignInCell sessions={sessions} panel={panel} onPanelChange={setPanel} />
        </header>
      </div>
    )
  }

  render(<Page served={as} />)
  return {
    /** The hook's latest value. */
    get sessions(): SavedSessions {
      if (!held.sessions) throw new Error('the page has not rendered')
      return held.sessions
    },
    get arrangement(): Arrangement {
      if (!held.arrangement) throw new Error('the page has not rendered')
      return held.arrangement
    },
  }
}

function type(testId: string, value: string) {
  fireEvent.change(screen.getByTestId(testId), { target: { value } })
}

/** What the info view would say with the pointer on the element with this test id. */
const said = (testId: string) => screen.getByTestId(testId).getAttribute('data-lm-info') ?? ''

/** The first person's own piece "Evening", and their page with the Open list showing. */
async function withMyPiece(account: ReturnType<typeof fakeServer>, as?: Account) {
  const piece = await account.as('me').save(draft('Evening', ['a']))
  const page = setup({ account, as })
  await settle()
  fireEvent.click(screen.getByTestId('session-open'))
  await settle()
  return { piece, page }
}

/** Who a row of the Share panel names: a hint of the address, or the person's name. */
const sharedWith = () => screen.queryAllByTestId('piece-share-who').map((who) => who.textContent)

describe('Share, on a session of the account’s own', () => {
  it('says what sharing gives away, shares with an address in the server’s words, and lists a hint of it', async () => {
    const account = fakeServer({ shares: true })
    const { piece } = await withMyPiece(account)

    fireEvent.click(screen.getByTestId('saved-session-share'))
    await settle()
    const panel = screen.getByTestId('piece-shares')
    // In the list's place.
    expect(screen.queryByTestId('saved-session')).toBeNull()
    expect(panel.textContent).toContain('Share “Evening”')
    expect(panel.textContent).toMatch(/can save over it/)
    expect(panel.textContent).toMatch(/take recordings out of it/)
    expect(panel.textContent).toMatch(/no earlier version is kept/)
    expect(panel.textContent).toMatch(/Library and Local sounds again as recordings in your account/)
    expect(panel.textContent).toMatch(/too long to store that way stops their save/)
    expect(sharedWith()).toEqual([])
    expect(screen.getByTestId('piece-shares-empty')).toBeTruthy()
    expect(document.activeElement).toBe(screen.getByTestId('piece-share-email'))
    expect(undescribedControls(document.body)).toEqual([])
    expect(said('piece-share-submit')).toMatch(/^Type an email address first/)

    type('piece-share-email', 'Robin@Example.com')
    expect(said('piece-share-submit')).toMatch(/^Shares “Evening” with this address/)
    fireEvent.submit(screen.getByTestId('piece-share-form'))
    await waitFor(() => expect(screen.getByTestId('piece-share-said').textContent).toBe(SHARED_WITH_THAT_ADDRESS))

    expect(account.sharesOf(piece.id).map((share) => share.email)).toEqual(['robin@example.com'])
    expect(sharedWith()).toEqual(['r…@example.com'])
    // The address that was typed shows nowhere from here on.
    expect(screen.getByTestId<HTMLInputElement>('piece-share-email').value).toBe('')
    expect(document.body.textContent?.toLowerCase()).not.toContain('robin@example.com')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('ends a share after asking, and the row goes', async () => {
    const account = fakeServer({ shares: true })
    const { piece } = await withMyPiece(account)
    await account.as('me').share(piece.id, account.people.other.email)

    fireEvent.click(screen.getByTestId('saved-session-share'))
    await waitFor(() => expect(sharedWith()).toEqual(['r…@example.com']))

    fireEvent.click(screen.getByTestId('piece-share-end'))
    expect(screen.getByTestId('piece-share-ask').textContent).toContain('Stop sharing with r…@example.com?')
    expect(undescribedControls(document.body)).toEqual([])
    // Asked, and not done yet.
    expect(account.sharesOf(piece.id)).toHaveLength(1)
    fireEvent.click(screen.getByText('Cancel'))
    expect(screen.queryByTestId('piece-share-ask')).toBeNull()
    expect(account.sharesOf(piece.id)).toHaveLength(1)

    fireEvent.click(screen.getByTestId('piece-share-end'))
    fireEvent.click(screen.getByTestId('piece-share-yes'))
    await waitFor(() => expect(sharedWith()).toEqual([]))
    expect(account.sharesOf(piece.id)).toEqual([])
    expect(screen.getByTestId('piece-shares-empty')).toBeTruthy()

    // Back at the list, the row says nobody has it.
    fireEvent.click(screen.getByTestId('piece-shares-done'))
    expect(screen.queryByTestId('piece-shares')).toBeNull()
    expect(said('saved-session-share')).toMatch(/^Shares “Evening” with another person/)
  })

  it('takes a share that ended elsewhere off the list when End is refused, and says the refusal', async () => {
    const account = fakeServer({ shares: true })
    const { piece } = await withMyPiece(account)
    await account.as('me').share(piece.id, account.people.other.email)

    fireEvent.click(screen.getByTestId('saved-session-share'))
    await waitFor(() => expect(sharedWith()).toEqual(['r…@example.com']))

    // The other person took the piece off their list since the panel read who has it.
    await account.as('other').leave(piece.id)
    fireEvent.click(screen.getByTestId('piece-share-end'))
    fireEvent.click(screen.getByTestId('piece-share-yes'))
    await waitFor(() => expect(screen.getByTestId('piece-share-error').textContent).toBe('That share has ended already.'))
    // An End on that row would be refused the same way again: the row is gone.
    await waitFor(() => expect(sharedWith()).toEqual([]))
    expect(screen.getByTestId('piece-shares-empty')).toBeTruthy()
    expect(screen.getByTestId('piece-share-error').textContent).toBe('That share has ended already.')

    // Back at the list, the row says nobody has it.
    fireEvent.click(screen.getByTestId('piece-shares-done'))
    expect(said('saved-session-share')).toMatch(/^Shares “Evening” with another person/)
  })

  it('takes up a share that is made from outside the panel while it is open, and one that is ended there', async () => {
    const account = fakeServer({ shares: true })
    const { piece, page } = await withMyPiece(account)
    fireEvent.click(screen.getByTestId('saved-session-share'))
    await settle()
    expect(sharedWith()).toEqual([])

    // As the agent's tool does it: it shares the piece and lists who has it, which is what counts them on its row.
    account.calls.length = 0
    await act(async () => {
      await page.sessions.share(piece.id, account.people.other.email)
      await page.sessions.shares(piece.id)
    })
    await waitFor(() => expect(sharedWith()).toEqual(['r…@example.com']))
    await settle()
    // The panel read its list for that once, and not again.
    expect(account.calls).toEqual([`share ${piece.id}`, `shares ${piece.id}`, `shares ${piece.id}`])
    // The address shows nowhere, and nothing the panel was saying is taken for the server's answer to it.
    expect(document.body.textContent?.toLowerCase()).not.toContain('robin@example.com')
    expect(screen.queryByTestId('piece-share-said')).toBeNull()

    account.calls.length = 0
    const [share] = account.sharesOf(piece.id)
    await act(async () => void (await page.sessions.endShare(piece.id, share.id)))
    await waitFor(() => expect(sharedWith()).toEqual([]))
    await settle()
    expect(account.calls).toEqual([`end share ${piece.id}`, `shares ${piece.id}`])
    expect(screen.getByTestId('piece-shares-empty')).toBeTruthy()

    // One made in another window is taken up when the page looks at the account again, as it does when the window comes back to the front.
    await account.as('me').share(piece.id, 'ada@example.com')
    await act(async () => void (await page.sessions.sync()))
    await waitFor(() => expect(sharedWith()).toEqual(['a…@example.com']))
  })

  it('reads its list once for a share it makes itself, and once for one it ends', async () => {
    const account = fakeServer({ shares: true })
    const { piece } = await withMyPiece(account)
    fireEvent.click(screen.getByTestId('saved-session-share'))
    await settle()

    account.calls.length = 0
    type('piece-share-email', account.people.other.email)
    fireEvent.submit(screen.getByTestId('piece-share-form'))
    await waitFor(() => expect(sharedWith()).toEqual(['r…@example.com']))
    await settle()
    expect(account.calls).toEqual([`share ${piece.id}`, `shares ${piece.id}`])

    account.calls.length = 0
    fireEvent.click(screen.getByTestId('piece-share-end'))
    fireEvent.click(screen.getByTestId('piece-share-yes'))
    await waitFor(() => expect(sharedWith()).toEqual([]))
    await settle()
    expect(account.calls).toEqual([`end share ${piece.id}`, `shares ${piece.id}`])
  })

  it('names a person once they have opened the piece, and shows no hint of their address then', async () => {
    const account = fakeServer({ shares: true })
    const { piece } = await withMyPiece(account)
    await account.as('me').share(piece.id, account.people.other.email)
    await account.as('me').share(piece.id, 'ada@example.com')
    await account.as('other').open(piece.id)

    fireEvent.click(screen.getByTestId('saved-session-share'))
    await waitFor(() => expect(sharedWith()).toEqual(['Robin', 'a…@example.com']))
    expect(screen.getByTestId('piece-shares').textContent).not.toContain('r…@example.com')
    // Each row says whether its person has opened the piece.
    const [robin, ada] = screen.getAllByTestId('piece-share')
    expect(robin.textContent).toMatch(/^Robinsince /)
    expect(ada.textContent).toBe('a…@example.comnot opened yetEnd')
  })

  it('says the server’s sentence when it will not share, and keeps what was typed to be put right', async () => {
    const account = fakeServer({ shares: true })
    await withMyPiece(account)
    fireEvent.click(screen.getByTestId('saved-session-share'))
    await settle()

    account.state.gate = 'That does not look like an email address.'
    type('piece-share-email', 'robin@example')
    fireEvent.submit(screen.getByTestId('piece-share-form'))
    await waitFor(() =>
      expect(screen.getByTestId('piece-share-error').textContent).toBe('That does not look like an email address.'),
    )
    expect(screen.getByTestId<HTMLInputElement>('piece-share-email').value).toBe('robin@example')
    expect(screen.queryByTestId('piece-share-said')).toBeNull()
  })

  it('shows an account without a name where to set one, and no address field', async () => {
    const account = fakeServer({ shares: true })
    await withMyPiece(account, { ...account.people.me, name: null })

    fireEvent.click(screen.getByTestId('saved-session-share'))
    await settle()
    expect(screen.getByTestId('piece-share-nameless').textContent).toBe(NAMELESS)
    expect(screen.queryByTestId('piece-share-email')).toBeNull()
    expect(screen.queryByTestId('piece-share-form')).toBeNull()
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('asks before deleting a piece that is shared with how many people lose it', async () => {
    const account = fakeServer({ shares: true })
    const piece = await account.as('me').save(draft('Evening', ['a']))
    await account.as('me').share(piece.id, account.people.other.email)
    await account.as('me').share(piece.id, 'ada@example.com')
    await account.as('me').save(draft('Morning', ['b']))
    setup({ account })
    await settle()
    fireEvent.click(screen.getByTestId('session-open'))
    await settle()

    // Latest first: "Morning", which nobody has, then "Evening". The row says how many have it before it is pressed.
    const [morning, evening] = screen.getAllByTestId('saved-session-delete')
    const [shareMorning, shareEvening] = screen.getAllByTestId('saved-session-share')
    expect(shareEvening.getAttribute('data-lm-info')).toMatch(/^“Evening” is shared with 2 people/)
    expect(shareMorning.getAttribute('data-lm-info')).toMatch(/^Shares “Morning” with another person/)
    expect(evening.getAttribute('data-lm-info')).toMatch(/The 2 people it is shared with lose it too\.$/)
    expect(morning.getAttribute('data-lm-info')).not.toMatch(/people|person/)
    fireEvent.click(evening)
    expect(screen.getByTestId('saved-session-ask').textContent).toContain('2 people')
    expect(screen.getByTestId('saved-session-ask').textContent).toContain('Delete')
    expect(said('saved-session-yes')).toMatch(/2 people/)
    fireEvent.click(screen.getByText('Cancel'))

    fireEvent.click(morning)
    expect(screen.getByTestId('saved-session-ask').textContent).toContain('Delete “Morning”?')
    expect(screen.getByTestId('saved-session-ask').textContent).not.toMatch(/people|person/)
  })

  it('is on no row where the server shares no pieces', async () => {
    const account = fakeServer()
    await withMyPiece(account)
    expect(screen.getAllByTestId('saved-session')).toHaveLength(1)
    expect(screen.queryByTestId('saved-session-share')).toBeNull()
    expect(screen.queryByTestId('shared-sessions')).toBeNull()
    expect(said('session-open')).not.toMatch(/share/)
  })

  it('is named by the Open cell where the server shares pieces', async () => {
    const account = fakeServer({ shares: true })
    await withMyPiece(account)
    expect(said('session-open')).toMatch(/to share one or to delete one/)
    expect(said('session-open')).toMatch(/the pieces other people share with you/)
  })

  it('is not there signed out: the panel asks for a sign-in, and lists nothing', async () => {
    const account = fakeServer({ shares: true, signedIn: false })
    await account.as('me').save(draft('Evening', ['a']))
    setup({ account, as: null })
    await settle()
    fireEvent.click(screen.getByTestId('session-open'))
    await settle()
    expect(screen.getByTestId('sign-in-form')).toBeTruthy()
    expect(screen.queryByTestId('saved-session-share')).toBeNull()
    expect(screen.queryByTestId('shared-sessions')).toBeNull()
  })
})

/** The first person's page with the Open list showing. */
async function withOpenList(account: ReturnType<typeof fakeServer>) {
  const page = setup({ account })
  await settle()
  fireEvent.click(screen.getByTestId('session-open'))
  await settle()
  return page
}

/** The names on the rows of the account's own sessions. */
const ownNames = () => screen.queryAllByTestId('saved-session-open').map((row) => row.children[1]?.textContent)

describe('Shared with you', () => {
  it('lists what other people share apart from the account’s own, with whose each is, and opens one at a press', async () => {
    const account = fakeServer({ shares: true })
    await account.as('me').save(draft('Morning', ['m']))
    const { piece } = await sharedWithMe(account)
    const page = await withOpenList(account)

    expect(ownNames()).toEqual(['Morning'])
    const list = screen.getByTestId('shared-sessions')
    expect(list.textContent).toContain('Shared with you')
    const rows = within(list).getAllByTestId('shared-session')
    expect(rows).toHaveLength(1)
    expect(within(rows[0]).getByTestId('shared-session-open').textContent).toContain('Evening')
    expect(rows[0].textContent).toContain('From Robin')
    expect(rows[0].textContent).toMatch(/saved .+ by Robin · not opened yet$/)
    // Open, Copy and Remove: the name and the deleting of it are its owner's.
    expect(within(rows[0]).getByTestId('shared-session-copy').textContent).toBe('Copy')
    expect(within(rows[0]).getByTestId('shared-session-remove').textContent).toBe('Remove')
    expect(within(list).queryByTestId('saved-session-delete')).toBeNull()
    expect(within(list).queryByTestId('saved-session-share')).toBeNull()
    expect(list.textContent).not.toMatch(/Delete|Rename/)
    expect(undescribedControls(document.body)).toEqual([])

    fireEvent.click(screen.getByTestId('shared-session-open'))
    await waitFor(() =>
      expect(page.sessions.current).toMatchObject({ id: piece.id, name: 'Evening', shared: { by: 'Robin' } }),
    )
    // The panel shuts a render after the piece is the one on the field.
    await waitFor(() => expect(screen.queryByTestId('saved-sessions')).toBeNull())
  })

  it('says of a piece the account saved last that it was saved by you', async () => {
    const account = fakeServer({ shares: true })
    const { piece } = await sharedWithMe(account)
    const page = setup({ account })
    await settle()
    await act(async () => void (await page.sessions.open(piece.id)))
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    await act(async () => void (await page.sessions.save()))

    fireEvent.click(screen.getByTestId('session-open'))
    await settle()
    expect(screen.getByTestId('shared-session').textContent).toMatch(/saved .+ by you$/)
    expect(said('shared-session-open')).toMatch(/^The piece on the field, which Robin shares with you/)
  })

  it('asks before the changes on the field are dropped for a shared piece', async () => {
    const account = fakeServer({ shares: true })
    const { piece } = await sharedWithMe(account)
    const page = await withOpenList(account)
    act(() => page.arrangement.commit([stroke('mine')], 'Paint'))

    fireEvent.click(screen.getByTestId('shared-session-open'))
    expect(screen.getByTestId('shared-session-ask').textContent).toContain('Drop the unsaved changes?')
    expect(page.sessions.current).toBeNull()
    expect(undescribedControls(document.body)).toEqual([])

    fireEvent.click(screen.getByTestId('shared-session-yes'))
    await waitFor(() => expect(page.sessions.current?.id).toBe(piece.id))
  })

  it('takes a piece off the list after asking, and says that it stays with its owner', async () => {
    const account = fakeServer({ shares: true })
    const { piece } = await sharedWithMe(account)
    await withOpenList(account)

    fireEvent.click(screen.getByTestId('shared-session-remove'))
    expect(screen.getByTestId('shared-session-ask').textContent).toContain('It stays with Robin')
    expect(undescribedControls(document.body)).toEqual([])
    // Asked, and not done yet.
    expect(account.sharesOf(piece.id)).toHaveLength(1)

    fireEvent.click(screen.getByTestId('shared-session-yes'))
    await waitFor(() => expect(screen.queryByTestId('shared-session')).toBeNull())
    expect(screen.queryByTestId('shared-session-ask')).toBeNull()
    expect(account.sharesOf(piece.id)).toEqual([])
    // The piece is its owner's still, and the list stays open.
    expect(account.kept.get(piece.id)?.name).toBe('Evening')
    expect(screen.getByTestId('saved-sessions')).toBeTruthy()
  })

  it('takes a copy as a session of the account’s own, and notes its name and a sound that was left out', async () => {
    const account = fakeServer({ shares: true })
    // The account has an "Evening" of its own, so the copy is given the next name.
    await account.as('me').save(draft('Evening', ['mine']))
    const robin = account.as('other')
    const TAKE = takeSampleId(1)
    await robin.uploadTake('robin-take', wavBlob(tone(0.25, -0.5), { bitDepth: 32 }))
    const theirs = new Arrangement()
    theirs.commit([stroke('take', TAKE, takeUrl(TAKE)), stroke('rain')], 'Paint')
    const take = { sampleId: TAKE, uid: 'robin-take', name: 'Take 1', durationSec: 1, channelCount: 1, sampleRate: 48_000, createdAt: 1_001 }
    const piece = await robin.save({ name: 'Evening', ...packSession(theirs.serialize(), new MadeLibrary(), [take]) })
    await robin.share(piece.id, account.people.me.email)
    // Robin's account has let go of the take's audio since.
    account.held.other.audio.delete('robin-take')
    const page = await withOpenList(account)

    fireEvent.click(screen.getByTestId('shared-session-copy'))
    await waitFor(() => expect(screen.getByTestId('shared-session-copied')).toBeTruthy())
    const note = screen.getByTestId('shared-session-copied').textContent
    expect(note).toContain('“Evening 2”')
    expect(note).toContain('“Take 1”')
    expect(note).toMatch(/left out/)
    expect(ownNames()).toEqual(['Evening 2', 'Evening'])
    expect(account.calls).toContain(`copy ${piece.id}`)
    // The field is as it was, and the piece is on the list still.
    expect(page.sessions.current).toBeNull()
    expect(screen.getAllByTestId('shared-session')).toHaveLength(1)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('notes a copy that has every sound without a word of any left out', async () => {
    const account = fakeServer({ shares: true })
    await sharedWithMe(account)
    await withOpenList(account)

    fireEvent.click(screen.getByTestId('shared-session-copy'))
    await waitFor(() => expect(screen.getByTestId('shared-session-copied').textContent).toContain('“Evening”'))
    expect(screen.getByTestId('shared-session-copied').textContent).not.toMatch(/left out/)
    expect(ownNames()).toEqual(['Evening'])
  })

  it('shows why a shared piece would not open, in the panel, and leaves the field its session', async () => {
    const account = fakeServer({ shares: true })
    const mine = await account.as('me').save(draft('Morning', ['m']))
    const { robin, piece } = await sharedWithMe(account)
    const page = setup({ account })
    await settle()
    await act(async () => void (await page.sessions.open(mine.id)))
    fireEvent.click(screen.getByTestId('session-open'))
    await settle()

    // The share ended since the list was read.
    const [share] = await robin.shares(piece.id)
    await robin.endShare(piece.id, share.id)
    fireEvent.click(screen.getByTestId('shared-session-open'))
    await waitFor(() => expect(screen.getByTestId('saved-sessions-error').textContent).toBe('That saved session is gone.'))
    expect(page.sessions.current).toMatchObject({ id: mine.id, name: 'Morning' })
  })

  it('is not there while nothing is shared with the account', async () => {
    const account = fakeServer({ shares: true })
    await account.as('me').save(draft('Morning', ['m']))
    await withOpenList(account)
    expect(ownNames()).toEqual(['Morning'])
    expect(screen.queryByTestId('shared-sessions')).toBeNull()
  })
})

/** The second person's piece "Evening" on the first person's field, opened from Shared with you. */
async function onMyField(account: ReturnType<typeof fakeServer>, name = 'Evening') {
  const robin = account.as('other')
  const piece = await robin.save(draft(name, ['a']))
  await robin.share(piece.id, account.people.me.email)
  const page = setup({ account })
  await settle()
  await act(async () => void (await page.sessions.open(piece.id)))
  return { robin, piece, page }
}

describe('Save, with someone else’s piece on the field', () => {
  it('shows the name its owner gave it, with Save and Save a copy and nothing that renames', async () => {
    const account = fakeServer({ shares: true })
    const { page, piece } = await onMyField(account)

    fireEvent.click(screen.getByTestId('save-state'))
    const form = screen.getByTestId('save-session-form')
    expect(screen.queryByTestId('save-session-name')).toBeNull()
    expect(form.querySelector('input')).toBeNull()
    expect(screen.getByTestId('save-session-name-text').textContent).toBe('Evening')
    expect(form.textContent).toContain('Robin')
    expect(form.textContent).not.toContain('Rename')
    expect(screen.getByTestId('save-session-submit').textContent).toBe('Save')
    expect(screen.getByTestId<HTMLButtonElement>('save-session-copy').disabled).toBe(false)
    expect(said('save-session-submit')).toMatch(/one copy for everyone/)
    expect(said('save-session-submit')).not.toMatch(/your account/)
    expect(undescribedControls(document.body)).toEqual([])

    // Save goes over the one copy, under the name it has.
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    fireEvent.submit(form)
    await waitFor(() => expect(screen.queryByTestId('save-session-form')).toBeNull())
    expect(account.kept.get(piece.id)).toMatchObject({ name: 'Evening', revision: 1 })
    expect(strokesOf(account.kept.get(piece.id)!.score)).toEqual(['a', 'mine'])
    expect(page.sessions.current).toMatchObject({ id: piece.id, shared: { by: 'Robin' }, edited: false })
  })

  it('saves a copy with no name typed, as a session of the account’s own', async () => {
    const account = fakeServer({ shares: true })
    const { page, piece } = await onMyField(account)
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))

    fireEvent.click(screen.getByTestId('save-state'))
    fireEvent.click(screen.getByTestId('save-session-copy'))
    await waitFor(() => expect(screen.queryByTestId('save-session-form')).toBeNull())
    expect(page.sessions.current).toMatchObject({ id: 2, name: 'Evening', shared: null, edited: false })
    expect(strokesOf(account.kept.get(2)!.score)).toEqual(['a', 'mine'])
    // The one copy is as its owner saved it.
    expect(account.kept.get(piece.id)).toMatchObject({ revision: 0 })
    expect(strokesOf(account.kept.get(piece.id)!.score)).toEqual(['a'])
  })

  it('says on a server from before pieces were shared that it cannot be saved there, and still saves a copy', async () => {
    const account = fakeServer({ shares: true })
    const { page } = await onMyField(account)
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    // The site's code is rolled back, and the page looks at the account again.
    account.state.shares = false
    await act(async () => void (await page.sessions.sync()))
    expect(page.sessions.cannotSave).toBe(true)

    expect(said('session-save')).toContain(CANNOT_SAVE_THERE)
    // The cell asks nothing of that server: it shows the panel, which says so and has the copy.
    account.calls.length = 0
    fireEvent.click(screen.getByTestId('session-save'))
    expect(screen.getByTestId('save-session-cannot').textContent).toBe(CANNOT_SAVE_THERE)
    expect(account.calls).toEqual([])
    expect(screen.getByTestId<HTMLButtonElement>('save-session-submit').disabled).toBe(true)
    expect(said('save-session-submit')).toContain(CANNOT_SAVE_THERE)
    expect(undescribedControls(document.body)).toEqual([])

    fireEvent.click(screen.getByTestId('save-session-copy'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ id: 2, name: 'Evening', shared: null }))
    expect(strokesOf(account.kept.get(2)!.score)).toEqual(['a', 'mine'])
  })
})

describe('a newer save, of a piece that is shared', () => {
  it('names the person who saved, says there is one copy for everyone, and offers three answers', async () => {
    const account = fakeServer({ shares: true })
    const { page, robin, piece } = await onMyField(account)
    await robin.save({ ...draft('Evening', ['a', 'robin']), id: piece.id, revision: 0 })
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))

    fireEvent.click(screen.getByTestId('session-save'))
    await waitFor(() => expect(screen.getByTestId('session-newer')).toBeTruthy())
    const panel = screen.getByTestId('session-newer')
    expect(panel.textContent).toContain('Robin saved')
    expect(panel.textContent).toMatch(/one copy for everyone/)
    expect(panel.textContent).not.toMatch(/your account|loses nothing/)
    const answers = ['session-newer-open', 'session-newer-keep', 'session-newer-copy']
    expect(answers.map((id) => screen.getByTestId(id).textContent)).toEqual(['Open it', 'Keep mine', 'Save a copy'])
    for (const id of answers) expect(said(id), id).not.toMatch(/account’s save|account's save/)
    expect(said('session-newer-keep')).toContain('Robin')
    expect(undescribedControls(document.body)).toEqual([])

    // A copy keeps both: theirs as the one copy, this one as a session of the account's own.
    fireEvent.click(screen.getByTestId('session-newer-copy'))
    await waitFor(() => expect(screen.queryByTestId('session-newer')).toBeNull())
    expect(page.sessions.current).toMatchObject({ id: 2, name: 'Evening', shared: null })
    expect(strokesOf(account.kept.get(2)!.score)).toEqual(['a', 'mine'])
    expect(strokesOf(account.kept.get(piece.id)!.score)).toEqual(['a', 'robin'])
  })

  it('says someone else where the server cannot say who saved', async () => {
    const account = fakeServer({ shares: true })
    const { page, robin, piece } = await onMyField(account)
    // Saved while the site ran a build from before pieces were shared, which keeps no record of who saved.
    account.state.shares = false
    await robin.save({ ...draft('Evening', ['a', 'robin']), id: piece.id, revision: 0 })
    account.state.shares = true
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))

    fireEvent.click(screen.getByTestId('session-save'))
    await waitFor(() => expect(screen.getByTestId('session-newer')).toBeTruthy())
    const panel = screen.getByTestId('session-newer')
    expect(panel.textContent).toContain('Someone else saved')
    expect(panel.textContent).toMatch(/saved by someone else/)
    expect(panel.textContent).not.toContain('Robin saved')
    expect(screen.getByTestId('session-newer-copy')).toBeTruthy()
    expect(said('session-newer-keep')).toMatch(/someone else/i)
  })

  it('calls a newer save of the person’s own, of someone else’s piece, by its owner’s name and not the account’s', async () => {
    const account = fakeServer({ shares: true })
    const { page, piece } = await onMyField(account)
    // Saved by the same person from another machine of theirs.
    await account.as('me').save({ ...draft('Evening', ['a', 'elsewhere']), id: piece.id, revision: 0 })
    act(() => page.arrangement.commit([stroke('a'), stroke('here')], 'Paint'))

    fireEvent.click(screen.getByTestId('session-save'))
    await waitFor(() => expect(screen.getByTestId('session-newer')).toBeTruthy())
    const panel = screen.getByTestId('session-newer')
    expect(panel.textContent).toContain('A newer save is in Robin’s piece')
    expect(panel.textContent).toContain('“Evening” was saved from somewhere else')
    expect(panel.textContent).not.toMatch(/your account/)
    expect(said('session-newer-open')).toMatch(/^Opens the newer save of “Evening”/)
    expect(said('session-newer-keep')).toMatch(/over the newer save of “Evening”/)
    expect(screen.queryByTestId('session-newer-copy')).toBeNull()
  })

  it('reads as it did for a save of the person’s own from somewhere else', async () => {
    const account = fakeServer({ shares: true })
    const mine = await account.as('me').save(draft('Morning', ['a']))
    await account.as('me').share(mine.id, account.people.other.email)
    const page = setup({ account })
    await settle()
    await act(async () => void (await page.sessions.open(mine.id)))
    await account.as('me').save({ ...draft('Morning', ['a', 'elsewhere']), id: mine.id, revision: 0 })
    act(() => page.arrangement.commit([stroke('a'), stroke('here')], 'Paint'))

    fireEvent.click(screen.getByTestId('session-save'))
    await waitFor(() => expect(screen.getByTestId('session-newer')).toBeTruthy())
    const panel = screen.getByTestId('session-newer')
    expect(panel.textContent).toContain('A newer save is in your account')
    expect(panel.textContent).toContain('“Morning” was saved from somewhere else')
    expect(panel.textContent).not.toMatch(/one copy for everyone/)
    expect(said('session-newer-open')).toMatch(/^Opens the account's save of “Morning”/)
    expect(said('session-newer-keep')).toMatch(/over the account's save of “Morning”/)
    expect(screen.queryByTestId('session-newer-copy')).toBeNull()
  })
})

describe('the name in the top bar, of a piece that is shared', () => {
  it('marks someone else’s piece, and its title, its info text and Save’s say whose it is', async () => {
    const account = fakeServer({ shares: true })
    const { page } = await onMyField(account)

    const cell = screen.getByTestId('save-state')
    // The label is the piece's name still: the mark is no word.
    expect(cell.textContent).toBe('Evening')
    expect(within(cell).getByTestId('session-shared-mark').getAttribute('aria-label')).toBe('shared by Robin')
    expect(cell.getAttribute('title')).toContain('Robin’s piece')
    expect(cell.getAttribute('title')).not.toMatch(/your account|rename/)
    expect(said('save-state')).toContain('Robin’s piece')
    expect(said('save-state')).not.toMatch(/your account|rename/)
    expect(said('session-save')).toContain('Robin’s piece')
    expect(said('session-save')).toMatch(/one copy for everyone/)
    expect(said('session-save')).not.toMatch(/your account/)

    // Changed since: the dot comes beside the mark, and the words still name its owner.
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    expect(within(cell).getByLabelText('edited')).toBeTruthy()
    expect(within(cell).getByTestId('session-shared-mark')).toBeTruthy()
    expect(cell.getAttribute('title')).toContain('Robin’s piece')
    expect(cell.getAttribute('title')).not.toMatch(/your account/)
    expect(said('save-state')).toContain('Robin’s piece')
    expect(said('save-state')).not.toMatch(/your account/)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('keeps the mark beside a name longer than the cell holds', async () => {
    const account = fakeServer({ shares: true })
    const long = 'An evening of rain on a tin roof, heard from the far end of the house'
    await onMyField(account, long)

    const cell = screen.getByTestId('save-state')
    const mark = within(cell).getByTestId('session-shared-mark')
    // The name is cut short in an element of its own, which the mark stands beside and not in.
    const label = [...cell.children].find((child) => child.textContent === long)
    expect(label).toBeTruthy()
    expect(label?.contains(mark)).toBe(false)
    expect(mark.parentElement).toBe(cell)
  })

  it('marks a piece of the account’s own that is shared, and says with how many people', async () => {
    const account = fakeServer({ shares: true })
    const mine = await account.as('me').save(draft('Morning', ['a']))
    await account.as('me').share(mine.id, account.people.other.email)
    await account.as('me').share(mine.id, 'ada@example.com')
    const page = setup({ account })
    await settle()
    await act(async () => void (await page.sessions.open(mine.id)))

    const cell = screen.getByTestId('save-state')
    expect(cell.textContent).toBe('Morning')
    expect(within(cell).getByTestId('session-shared-mark').getAttribute('aria-label')).toBe('shared with 2 people')
    expect(cell.getAttribute('title')).toMatch(/shared with 2 people/i)
    expect(said('save-state')).toMatch(/shared with 2 people/i)
    expect(said('session-save')).toMatch(/one copy for everyone/)
  })

  it('has no mark for a piece nobody else has', async () => {
    const account = fakeServer({ shares: true })
    const mine = await account.as('me').save(draft('Morning', ['a']))
    const page = setup({ account })
    await settle()
    await act(async () => void (await page.sessions.open(mine.id)))
    expect(screen.getByTestId('save-state').textContent).toBe('Morning')
    expect(screen.queryByTestId('session-shared-mark')).toBeNull()
    expect(said('session-save')).not.toMatch(/one copy for everyone/)
  })
})

describe('New, with someone else’s piece on the field', () => {
  it('says the piece stays saved as its owner’s, and nothing of the account', async () => {
    const account = fakeServer({ shares: true })
    await onMyField(account)

    fireEvent.click(screen.getByTestId('session-new'))
    const confirm = screen.getByTestId('new-session-confirm')
    expect(confirm.textContent).toContain('“Evening” stays saved, as Robin’s piece.')
    expect(confirm.textContent).not.toMatch(/your account/)
    expect(said('new-session-confirm-button')).toContain('Robin’s piece')
    expect(said('new-session-confirm-button')).not.toMatch(/your account/)
  })
})

/** What the line says once a share has ended with the piece on the field. */
const ROBIN_NO_LONGER_SHARES = 'Robin no longer shares “Evening” with you. Save keeps it in your own account.'

describe('a share that ended, with the piece on the field', () => {
  it('says who no longer shares it in the line, and opens Save with the piece’s name filled in', async () => {
    const account = fakeServer({ shares: true })
    const { page, robin, piece } = await onMyField(account)
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    const [share] = await robin.shares(piece.id)
    await robin.endShare(piece.id, share.id)

    fireEvent.click(screen.getByTestId('session-save'))
    await waitFor(() => expect(screen.getByTestId('share-ended-note').textContent).toBe(ROBIN_NO_LONGER_SHARES))
    // The server's own words for it are not said beside that.
    expect(screen.queryByTestId('session-error')).toBeNull()
    // What is on the field stays, saved nowhere.
    expect(page.arrangement.strokes.map((each) => each.id)).toEqual(['a', 'mine'])
    expect(page.sessions.current).toBeNull()
    // Save is open, to keep it under the name it had.
    const form = await screen.findByTestId('save-session-form')
    expect(screen.getByTestId<HTMLInputElement>('save-session-name').value).toBe('Evening')
    expect(screen.getByTestId('save-session-ended').textContent).toContain('Robin no longer shares “Evening” with you')
    expect(screen.queryByTestId('save-session-copy')).toBeNull()
    expect(said('share-ended-note')).toMatch(/Save keeps it/)
    expect(undescribedControls(document.body)).toEqual([])

    // The next save is a first save, of a session of the account's own.
    fireEvent.submit(form)
    await waitFor(() => expect(page.sessions.current).toMatchObject({ id: 2, name: 'Evening', shared: null }))
    expect(strokesOf(account.kept.get(2)!.score)).toEqual(['a', 'mine'])
    expect(screen.queryByTestId('share-ended-note')).toBeNull()
    expect(screen.queryByTestId('save-session-form')).toBeNull()
  })

  it('says so when a look at the account finds the share ended, with nothing pressed', async () => {
    const account = fakeServer({ shares: true })
    const { page, robin, piece } = await onMyField(account)
    const [share] = await robin.shares(piece.id)
    await robin.endShare(piece.id, share.id)
    expect(screen.queryByTestId('share-ended-note')).toBeNull()

    // As the page looks when the window comes back to the front.
    await act(async () => void (await page.sessions.sync()))
    expect(screen.getByTestId('share-ended-note').textContent).toBe(ROBIN_NO_LONGER_SHARES)
    expect(screen.getByTestId<HTMLInputElement>('save-session-name').value).toBe('Evening')
  })

  it('turns the Save panel that was open on the piece into the one that asks for a name', async () => {
    const account = fakeServer({ shares: true })
    const { robin, piece } = await onMyField(account)
    fireEvent.click(screen.getByTestId('save-state'))
    expect(screen.getByTestId('save-session-name-text').textContent).toBe('Evening')
    const [share] = await robin.shares(piece.id)
    await robin.endShare(piece.id, share.id)

    fireEvent.submit(screen.getByTestId('save-session-form'))
    await waitFor(() => expect(screen.getByTestId('save-session-ended')).toBeTruthy())
    expect(screen.getByTestId<HTMLInputElement>('save-session-name').value).toBe('Evening')
    // Said once, with whose it was: the server's sentence is not beside it.
    expect(screen.queryByTestId('save-session-error')).toBeNull()
    expect(screen.getByTestId('share-ended-note').textContent).toBe(ROBIN_NO_LONGER_SHARES)
  })

  it('says a refusal that is no share’s ending in the line, as the server said it', async () => {
    const account = fakeServer({ shares: true })
    const { page } = await onMyField(account)
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    account.state.gate = "This site is set to be its owner's alone, so no other account signs in here."

    fireEvent.click(screen.getByTestId('session-save'))
    await waitFor(() =>
      expect(screen.getByTestId('session-error').textContent).toBe(
        "This site is set to be its owner's alone, so no other account signs in here.",
      ),
    )
    expect(screen.queryByTestId('share-ended-note')).toBeNull()
    expect(page.sessions.current).toMatchObject({ shared: { by: 'Robin' }, edited: true })
  })
})

describe('the note that a piece was shared with the account', () => {
  /** What the note says, beside its cells. */
  const noteLine = () => screen.queryByTestId('shared-note')?.firstElementChild?.textContent ?? null

  it('names the piece and whose it is, and Show opens the list and puts the note away', async () => {
    const account = fakeServer({ shares: true })
    await sharedWithMe(account)
    setup({ account })
    await settle()

    expect(noteLine()).toBe('Robin shared “Evening” with you')
    expect(undescribedControls(document.body)).toEqual([])

    fireEvent.click(screen.getByTestId('shared-note-show'))
    await settle()
    expect(screen.getByTestId('shared-sessions')).toBeTruthy()
    expect(screen.queryByTestId('shared-note')).toBeNull()
  })

  it('counts the pieces where there are two', async () => {
    const account = fakeServer({ shares: true })
    const robin = account.as('other')
    for (const name of ['Evening', 'Morning']) {
      const piece = await robin.save(draft(name, ['a']))
      await robin.share(piece.id, account.people.me.email)
    }
    setup({ account })
    await settle()
    expect(noteLine()).toBe('2 pieces were shared with you')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('goes when it is put away, and is not shown again for the same piece', async () => {
    const account = fakeServer({ shares: true })
    const { robin } = await sharedWithMe(account)
    const page = setup({ account })
    await settle()
    expect(noteLine()).toBe('Robin shared “Evening” with you')

    fireEvent.click(screen.getByTestId('shared-note-dismiss'))
    expect(screen.queryByTestId('shared-note')).toBeNull()
    // The page looks at the account again, as it does when the window comes back to the front.
    await act(async () => void (await page.sessions.sync()))
    expect(page.sessions.unopened.map((row) => row.name)).toEqual(['Evening'])
    expect(screen.queryByTestId('shared-note')).toBeNull()

    // One shared since is said, and alone.
    const morning = await robin.save(draft('Morning', ['b']))
    await robin.share(morning.id, account.people.me.email)
    await act(async () => void (await page.sessions.sync()))
    expect(noteLine()).toBe('Robin shared “Morning” with you')
  })

  it('goes once the piece is opened', async () => {
    const account = fakeServer({ shares: true })
    const { piece } = await sharedWithMe(account)
    const page = setup({ account })
    await settle()
    expect(noteLine()).toBe('Robin shared “Evening” with you')

    await act(async () => void (await page.sessions.open(piece.id)))
    expect(screen.queryByTestId('shared-note')).toBeNull()
  })

  it('gives its room to the line that says a share ended, and is back once the piece is kept', async () => {
    const account = fakeServer({ shares: true })
    const { page, robin, piece } = await onMyField(account)
    // Another piece of Robin's, shared since and not opened: the note is up for it.
    const morning = await robin.save(draft('Morning', ['b']))
    await robin.share(morning.id, account.people.me.email)
    await act(async () => void (await page.sessions.sync()))
    expect(noteLine()).toBe('Robin shared “Morning” with you')

    const [share] = await robin.shares(piece.id)
    await robin.endShare(piece.id, share.id)
    fireEvent.click(screen.getByTestId('session-save'))
    await waitFor(() => expect(screen.getByTestId('share-ended-note')).toBeTruthy())
    // Two notes side by side have no room in the top bar: the session's own line is the one said.
    expect(screen.queryByTestId('shared-note')).toBeNull()

    fireEvent.submit(await screen.findByTestId('save-session-form'))
    await waitFor(() => expect(screen.queryByTestId('share-ended-note')).toBeNull())
    expect(noteLine()).toBe('Robin shared “Morning” with you')
  })

  it('is not there for a piece that was opened before, nor on a server that shares no pieces', async () => {
    const account = fakeServer({ shares: true })
    const { piece } = await sharedWithMe(account)
    await account.as('me').open(piece.id)
    setup({ account })
    await settle()
    expect(screen.queryByTestId('shared-note')).toBeNull()
    cleanup()

    const before = fakeServer()
    setup({ account: before })
    await settle()
    expect(screen.queryByTestId('shared-note')).toBeNull()
  })
})

describe('someone else’s piece, in the desktop app', () => {
  /** The second person's piece on the first person's field in the app, whose File cell holds New, Open and Save. */
  async function inTheApp(account: ReturnType<typeof fakeServer>) {
    const { robin, piece } = await sharedWithMe(account)
    const page = setup({ account, files: disk(), menu: true })
    await settle()
    await act(async () => void (await page.sessions.open(piece.id)))
    return { robin, piece, page }
  }

  it('names its owner on the lines of File, which say your account of a session of one’s own', async () => {
    const account = fakeServer({ shares: true })
    await inTheApp(account)

    fireEvent.click(screen.getByTestId('session-menu'))
    expect(screen.getByTestId('session-account-save').textContent).toContain('Shared by Robin')
    expect(said('session-account-save')).toMatch(/^“Evening” is Robin’s piece, shared with you/)
    expect(said('session-account-save')).toMatch(/one copy for everyone/)
    expect(said('session-account-save')).not.toMatch(/your account/)
    expect(said('session-save')).toContain('Robin’s piece')
    expect(said('session-save')).not.toMatch(/your account/)
    expect(said('session-account-open')).toMatch(/the pieces other people share with you/)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('says of a piece that is on a file too that the same press saves over its owner’s piece', async () => {
    const account = fakeServer({ shares: true })
    const { page } = await inTheApp(account)
    await act(async () => void (await page.sessions.saveFile({ as: true })))
    expect(page.sessions.current).toMatchObject({ file: PLACE, shared: { by: 'Robin' } })

    const cell = screen.getByTestId('save-state')
    expect(cell.getAttribute('title')).toContain(`Saved to ${PLACE} and to Robin’s piece`)
    expect(said('save-state')).toContain('Robin’s piece has the same save.')
    expect(said('save-state')).toContain('Robin shares it with you.')
    expect(within(cell).getByTestId('session-shared-mark')).toBeTruthy()
    fireEvent.click(screen.getByTestId('session-menu'))
    expect(said('session-save')).toContain('and saves it over Robin’s piece with the same press')
    expect(said('session-save')).toMatch(/one copy for everyone/)
    expect(said('session-save-as')).toContain('and Robin’s piece stays as it was last saved')
    for (const id of ['save-state', 'session-save', 'session-save-as', 'session-account-save']) {
      expect(said(id), id).not.toMatch(/your account|the account keeps|The account/)
    }
  })

  it('opens Save from its line where the server takes no save of the piece, and asks that server nothing', async () => {
    const account = fakeServer({ shares: true })
    const { page } = await inTheApp(account)
    account.state.shares = false
    await act(async () => void (await page.sessions.sync()))
    expect(page.sessions.cannotSave).toBe(true)

    account.calls.length = 0
    fireEvent.click(screen.getByTestId('session-menu'))
    fireEvent.click(screen.getByTestId('session-save'))
    expect(screen.getByTestId('save-session-cannot').textContent).toBe(CANNOT_SAVE_THERE)
    expect(account.calls).toEqual([])
    expect(screen.queryByTestId('session-error')).toBeNull()
  })

  it('keeps the piece on its file when the share ends, and Save keeps it in the account under its name', async () => {
    const account = fakeServer({ shares: true })
    const { page, robin, piece } = await inTheApp(account)
    await act(async () => void (await page.sessions.saveFile({ as: true })))
    const [share] = await robin.shares(piece.id)
    await robin.endShare(piece.id, share.id)
    await act(async () => void (await page.sessions.sync()))

    expect(page.sessions.current).toMatchObject({ id: null, file: PLACE })
    expect(screen.getByTestId('share-ended-note').textContent).toBe(ROBIN_NO_LONGER_SHARES)
    // Save is open under File, as for a session the account has never had.
    expect(screen.getByTestId<HTMLInputElement>('save-session-name').value).toBe('Evening')
    expect(screen.getByTestId('save-session-form').textContent).toContain('Save session as')
    expect(screen.getByTestId('save-session-submit').textContent).toBe('Save')
    expect(screen.queryByTestId('save-session-copy')).toBeNull()
    expect(said('save-session-submit')).toMatch(/^Saves what is on the field to your account under this name/)

    fireEvent.submit(screen.getByTestId('save-session-form'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ id: 2, file: PLACE, shared: null }))
    expect(account.kept.get(2)?.name).toBe('Evening')
    expect(screen.queryByTestId('share-ended-note')).toBeNull()
  })

  it('names who saved on the account’s line while their save waits for an answer', async () => {
    const account = fakeServer({ shares: true })
    const { page, robin, piece } = await inTheApp(account)
    await robin.save({ ...draft('Evening', ['a', 'robin']), id: piece.id, revision: 0 })
    await act(async () => void (await page.sessions.sync()))
    // The question opened by itself; put away, the line of File still says it.
    fireEvent.click(screen.getByText('Cancel'))
    fireEvent.click(screen.getByTestId('session-menu'))
    expect(said('session-account-save')).toMatch(/^Robin saved this session since it was opened here/)
  })
})
