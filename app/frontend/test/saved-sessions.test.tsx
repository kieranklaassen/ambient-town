// @vitest-environment jsdom
//
// Signing in and the sessions saved to the account: the hook that keeps track
// of which saved session is on the field, and the header's New, Open, Save
// and Sign in cells, with the Rails app stood in for by a server in memory.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { useEffect, useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { decodeWav, encodeWav, parseScore, type PlanarAudio, type Score } from '@kieranklaassen/live-mix'

import { memoryStorage } from '@/agent/testing'
import { createArrangementScore } from '@/audio/arrangement-score'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'
import { takeSampleId, takeUrl } from '@/audio/takes'
import { Arrangement } from '@/pages/live/arrangement'
import type { SaveState } from '@/pages/live/arrangement-storage'
import { MadeLibrary } from '@/pages/live/made-library'
import { ServerError, packSession, type Account, type SessionServer, type TakeShelf } from '@/pages/live/saved-sessions'
import { decodeSoundFile, soundFileUid, type SoundFileHost } from '@/pages/live/session-audio-files'
import SessionControls, {
  ShareEndedNote,
  SignInCell,
  SilentSoundsNote,
  sessionFailure,
  useShareEndedPanel,
  useSilentSoundsPanel,
  type SessionPanel,
} from '@/pages/live/session-controls'
import { readSessionFile } from '@/pages/live/session-file'
import type { SessionFiles } from '@/pages/live/session-files'
import { SESSION_LINK_KEY, readSessionLink } from '@/pages/live/session-link'
import { SharedNote, useSharedNote } from '@/pages/live/shared-note'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import {
  noAudioFor,
  noRecordingFor,
  useSavedSessions,
  type PieceFile,
  type SavedSessions,
} from '@/pages/live/use-saved-sessions'
import { unzip, zipFiles } from '@/pages/live/zip'

import { OWNER, PASSWORD, fakeServer } from './fake-session-server'
import { undescribedControls } from './info-coverage'
import { memoryTakeShelf, tone } from './take-shelf'

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

const MADE = MADE_SAMPLE_ID_BASE

function stroke(id: string, sampleId = 7, url = '/rain.wav'): SampleRegion {
  return {
    ...createSampleRegion({ sampleId, name: 'Rain', url, startSec: 3, sourceDurationSec: 10 }),
    id,
  }
}

function madeSound(sampleId: number, name: string): MadeSound {
  return {
    sampleId,
    name,
    kind: 'pad',
    description: 'A held sine.',
    patch: { id: 'sound', name, category: 'made', description: '', instrument: { deviceId: 'sine' }, effects: [] },
    notes: [{ note: 60, atSec: 0, durSec: 2, gain: 0.7 }],
    source: null,
    durationSec: 4,
    skipSec: 0,
    loopCrossfadeSec: 1,
    fadeOutSec: 0.05,
    peakDb: -6,
  }
}

/**
 * A disk and the system's dialogs, as the desktop app's shell gives them: the
 * next dialog answers with the path set by `pick` (none set: the person
 * cancels), and a file written before is written again without one.
 */
function fakeDisk({ keepsPaths = true }: { keepsPaths?: boolean } = {}) {
  const kept = new Map<string, Uint8Array>()
  const recent: string[] = []
  const state: { answer: string | null; dialogs: string[]; fails: string | null } = {
    answer: null,
    dialogs: [],
    fails: null,
  }
  const nameOf = (path: string) => path.split('/').pop()!.replace(/\.ambient$/, '')
  const used = (path: string) => {
    recent.splice(0, recent.length, path, ...recent.filter((other) => other !== path))
  }
  const answer = (dialog: string) => {
    state.dialogs.push(dialog)
    const picked = state.answer
    state.answer = null
    return picked
  }
  const files: SessionFiles = {
    keepsPaths,
    async save({ path, name, bytes }) {
      if (state.fails) throw new Error(state.fails)
      const place = path !== null && recent.includes(path) ? path : answer(`save ${name}`)
      if (place === null) return null
      kept.set(place, bytes)
      used(place)
      // A browser is not told where the file went.
      return { path: keepsPaths ? place : null, name: nameOf(place) }
    },
    async open(path) {
      const place = path ?? answer('open')
      if (place === null) return null
      const bytes = kept.get(place)
      if (!bytes) throw new Error(`“${place.split('/').pop()}” could not be read: it is no longer there.`)
      used(place)
      return { path: keepsPaths ? place : null, name: nameOf(place), bytes }
    },
    recent: async () => (keepsPaths ? recent.map((path) => ({ path, name: nameOf(path) })) : []),
  }
  return {
    files,
    kept,
    state,
    /** The place the person picks in the next dialog. */
    pick: (path: string) => {
      state.answer = path
    },
  }
}

/**
 * New, Open or Save. Where there is an account each is a cell of the top bar;
 * where there is none they are lines of the File cell, which is opened first.
 */
function line(testId: (typeof LINES)[number]): HTMLElement {
  if (!screen.queryByTestId(testId)) fireEvent.click(screen.getByTestId('session-menu'))
  return screen.getByTestId(testId)
}

const LINES = [
  'session-new',
  'session-open',
  'session-save',
  'session-save-as',
  'session-recent',
  'session-sign-in',
  'session-account-open',
  'session-account-save',
  'session-sign-out',
] as const

/** An element by its test id, with the File cell opened for one of its lines. */
function shown(testId: string): HTMLElement {
  return (LINES as readonly string[]).includes(testId) ? line(testId as (typeof LINES)[number]) : screen.getByTestId(testId)
}

/**
 * The audio files a browser can reach, by address: a Local sound's object URL
 * while its folder is open, a Library sound's address at the server. `listed`
 * is what the browser pane lists now, by sample id. A file is decoded as the
 * app does it where it can with no audio context (a plain WAV), and otherwise
 * to one sample for each of its bytes; `undecodable` bytes are refused.
 */
function fakeSoundFiles({
  at = {},
  listed = {},
  undecodable = [],
}: {
  at?: Record<string, { bytes: Uint8Array; type: string }>
  listed?: Record<number, { name: string; url: string }>
  undecodable?: readonly Uint8Array[]
} = {}) {
  const fetched: string[] = []
  const same = (a: Uint8Array, b: Uint8Array) => a.length === b.length && a.every((byte, at) => byte === b[at])
  const host: SoundFileHost = {
    listed: (sampleId) => listed[sampleId] ?? null,
    async fetch(url) {
      fetched.push(url)
      const file = at[url]
      if (!file) throw new Error('Sound fetch failed (404)')
      return { bytes: file.bytes.slice().buffer, type: file.type }
    },
    async decode(bytes): Promise<PlanarAudio> {
      if (undecodable.some((refused) => same(refused, new Uint8Array(bytes)))) {
        throw new Error('Unable to decode audio data')
      }
      try {
        return await decodeSoundFile(bytes)
      } catch {
        return tone(...Array.from(new Uint8Array(bytes), (byte) => byte / 256))
      }
    },
  }
  return { host, fetched }
}

interface Setup {
  server?: SessionServer | null
  /** Where session files go; none unless the test has a disk. */
  files?: SessionFiles | null
  account?: Account | null
  arrangement?: Arrangement
  made?: MadeLibrary
  /** This browser's recorded takes. */
  takes?: TakeShelf
  /** The audio files this browser can reach, and how it decodes one; none unless the test has some. */
  soundFiles?: SoundFileHost
  storage?: ReturnType<typeof memoryStorage>
  saveState?: SaveState
  /** What the page's swap refuses with, when it does. */
  refusal?: { message: string | null }
  /** The desktop app: New, Open and Save under one File cell even with an account, which it reaches through its shell. */
  menu?: boolean
  /** The page of the account's own server in a window with no room for a cell each: the three are lines under File there too. */
  hosted?: boolean
  /** Whether the account's server has answered yet (the desktop app before it has seen it: false). */
  reachable?: boolean
}

/** The header's session cells on a page of their own, wired the way the live page wires them. */
function setup({
  server = null,
  files = null,
  account = null,
  arrangement = new Arrangement(),
  made = new MadeLibrary(),
  takes = memoryTakeShelf().shelf,
  soundFiles = fakeSoundFiles().host,
  storage = memoryStorage(),
  saveState = 'saved',
  refusal = { message: null },
  hosted = false,
  menu = hosted ? true : undefined,
  reachable,
}: Setup = {}) {
  const held: { sessions: SavedSessions | null; pickFile: (path?: string) => void } = {
    sessions: null,
    pickFile: () => {},
  }
  const swap = vi.fn((score: Score | null) => {
    if (refusal.message) throw new Error(refusal.message)
    arrangement.replace(score ?? undefined)
  })
  const beforeSave = vi.fn(async () => {})
  const onAccountChange = vi.fn()
  const saveNow = vi.fn()

  function Page({ servedAccount }: { servedAccount: Account | null }) {
    const [panel, setPanelState] = useState<SessionPanel | null>(null)
    const [error, setError] = useState<string | null>(null)
    const [fileAsk, setFileAsk] = useState<{ path?: string } | null>(null)
    const setPanel = (next: SessionPanel | null) => {
      setPanelState(next)
      if (next !== 'open') setFileAsk(null)
    }
    const sessions = useSavedSessions({
      server,
      reachable,
      files,
      account: servedAccount,
      arrangement,
      made,
      takes,
      storage,
      swap,
      beforeSave,
      onAccountChange,
      soundFiles,
    })
    held.sessions = sessions
    const failed = (failure: unknown) => setError(sessionFailure(failure, sessions.current))
    // As the live page does each of these.
    const saveFile = (as: boolean, toAccount = false) => {
      setError(null)
      sessions
        .saveFile({ as, account: toAccount })
        .then((file) => file?.note && setError(file.note))
        .catch(failed)
    }
    const saveToAccount = () => {
      const { current } = sessions
      if (current && current.file !== null) return saveFile(false, true)
      if (current && current.id !== null) return void sessions.save().catch(failed)
      setPanel('save')
    }
    // The account has a newer save than the one on the field started from: the panel asks.
    const newerId = sessions.newer ? `${sessions.newer.theirs.id}:${sessions.newer.theirs.revision}` : null
    useEffect(() => {
      if (newerId !== null) setPanelState('newer')
      else setPanelState((open) => (open === 'newer' ? null : open))
    }, [newerId])
    // The session just opened carries sounds that could not be read: the panel says which and why.
    useSilentSoundsPanel(sessions.silent, setPanelState)
    // The piece on the field is no longer shared with the account: Save asks under what name it is kept.
    useShareEndedPanel(sessions.ended, setPanelState)
    const sharedNote = useSharedNote(sessions.unopened)
    const openFile = (path?: string) => {
      setPanel(null)
      setError(null)
      sessions.openFile(path).catch(failed)
    }
    const pickFile = (path?: string) => {
      if (!sessions.files) return
      if (sessions.unsaved) {
        setFileAsk(path === undefined ? {} : { path })
        setPanelState('open')
        return
      }
      openFile(path)
    }
    held.pickFile = pickFile
    return (
      <div data-lm-theme="graphite">
        <header className="al-bar">
          <SessionControls
            sessions={sessions}
            saveState={saveState}
            panel={panel}
            onPanelChange={setPanel}
            onSave={() => {
              saveNow()
              const { current } = sessions
              if (current && current.file !== null) return saveFile(false)
              if (sessions.available && sessions.account && current && current.id !== null) {
                sessions.save().catch(failed)
                return
              }
              if (sessions.files?.keepsPaths) return saveFile(true)
              if (sessions.available) return setPanel('save')
              if (sessions.files) saveFile(true)
            }}
            onSaveFile={() => saveFile(true)}
            onOpen={() => (sessions.available && (hosted || !menu) ? setPanel('open') : pickFile())}
            onPickFile={pickFile}
            onOpenFile={openFile}
            fileAsk={fileAsk}
            menu={menu}
            hosted={hosted}
            serverName={menu && !hosted ? 'ambient.town' : null}
            onSaveToAccount={saveToAccount}
          />
          <SharedNote
            showing={sharedNote.showing}
            waits={error !== null || sessions.ended !== null}
            onShow={() => setPanel(menu && !hosted ? 'account' : 'open')}
            onDismiss={sharedNote.dismiss}
          />
          {error && <span data-testid="session-error">{error}</span>}
          {!error &&
            (sessions.ended ? (
              <ShareEndedNote ended={sessions.ended} />
            ) : (
              <SilentSoundsNote sessions={sessions} onShow={() => setPanel('silent')} />
            ))}
          {(hosted || !menu) && <SignInCell sessions={sessions} panel={panel} onPanelChange={setPanel} />}
        </header>
        <button type="button" data-testid="elsewhere">
          Elsewhere
        </button>
      </div>
    )
  }

  const view = render(<Page servedAccount={account} />)
  return {
    arrangement,
    made,
    storage,
    swap,
    beforeSave,
    onAccountChange,
    saveNow,
    refusal,
    /** The hook's latest value. */
    get sessions(): SavedSessions {
      if (!held.sessions) throw new Error('the page has not rendered')
      return held.sessions
    },
    /** A file handed to the page to open: one picked under Open Recent, or opened with the app. */
    handOver: (path: string) => held.pickFile(path),
    /** The server hands the page its props again. */
    serve: (next: Account | null) => view.rerender(<Page servedAccount={next} />),
    unmount: view.unmount,
  }
}

/** Lets the requests a render started be answered. */
/** What the panel about silent sounds says, a sound to a line. */
function silentSounds(): (string | null)[] {
  return [...screen.getByTestId('session-silent-sounds').children].map((sound) => sound.textContent)
}

/** The few words the top bar says of them, beside Why. */
function silentLine(): string | null {
  return screen.getByTestId('session-note').firstElementChild?.textContent ?? null
}

/**
 * Whether something with this test id was put on the page while `run` went on, were it for one render only:
 * what a person would see flash by.
 */
async function everShown(testId: string, run: () => Promise<unknown>): Promise<boolean> {
  const selector = `[data-testid="${testId}"]`
  let shown = false
  const look = (records: MutationRecord[]) => {
    for (const record of records) {
      for (const node of record.addedNodes) {
        if (node instanceof Element && (node.matches(selector) || node.querySelector(selector))) shown = true
      }
    }
  }
  const observer = new MutationObserver(look)
  observer.observe(document.body, { childList: true, subtree: true })
  await run()
  look(observer.takeRecords())
  observer.disconnect()
  return shown
}

async function settle() {
  await act(async () => {
    await Promise.resolve()
    await Promise.resolve()
  })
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

/** The name on a row of the saved sessions, without when it was saved: a time today, a date on any other day. */
const savedName = (row: HTMLElement) => row.children[1]?.textContent

function type(testId: string, value: string) {
  fireEvent.change(screen.getByTestId(testId), { target: { value } })
}

describe('saved sessions, without a server', () => {
  it('offers New and nothing to sign in to', () => {
    const page = setup()
    expect(page.sessions.available).toBe(false)
    expect(line('session-new')).toBeTruthy()
    // With nowhere to save to, New is the File cell's one line.
    expect(screen.getByTestId('session-menu-lines').querySelectorAll('button')).toHaveLength(1)
    expect(screen.queryByTestId('sign-in')).toBeNull()
    // Nor is there anything of sharing: no list to share from, none of what is shared, and no note of it.
    expect(page.sessions.shared).toBeNull()
    for (const testId of ['saved-session-share', 'shared-sessions', 'shared-note', 'share-ended-note']) {
      expect(screen.queryByTestId(testId), testId).toBeNull()
    }
    expect(screen.getByTestId('save-state').textContent).toBe('Saved')
  })

  it('reads no saved-session link left by the Rails app at the same address', () => {
    const storage = memoryStorage()
    storage.setItem(SESSION_LINK_KEY, JSON.stringify({ id: 4, file: null, name: 'Rain study', edited: false }))
    const page = setup({ storage })
    expect(page.sessions.current).toBeNull()
    expect(screen.getByTestId('save-state').textContent).toBe('Saved')
  })

  it('says the browser would not store the session', () => {
    setup({ saveState: 'failed' })
    const state = screen.getByTestId('save-state')
    expect(state.textContent).toBe('Not saved')
    expect(state.getAttribute('data-save-state')).toBe('failed')
  })

  it('refuses to save, open or sign in, and says there is no server', async () => {
    const page = setup()
    const noServer = /no server to save on/
    expect((await refusal(() => page.sessions.save('Rain'))).message).toMatch(noServer)
    expect((await refusal(() => page.sessions.open(1))).message).toMatch(noServer)
    expect((await refusal(() => page.sessions.signIn('a@b.c', 'x'))).message).toMatch(noServer)
  })
})

describe('New', () => {
  it('asks first, and clears the field only on a yes', () => {
    const page = setup()
    page.arrangement.commit([stroke('a')], 'Paint')

    fireEvent.click(line('session-new'))
    const confirm = screen.getByTestId('new-session-confirm')
    expect(confirm.textContent).toContain('Start a new session?')
    expect(confirm.textContent).toContain('This cannot be undone.')
    // The confirm takes the focus, so Enter is the yes.
    expect(document.activeElement).toBe(screen.getByTestId('new-session-confirm-button'))

    fireEvent.click(screen.getByText('Cancel'))
    expect(screen.queryByTestId('new-session-confirm')).toBeNull()
    expect(page.arrangement.strokes).toHaveLength(1)
    expect(page.swap).not.toHaveBeenCalled()

    fireEvent.click(line('session-new'))
    fireEvent.click(screen.getByTestId('new-session-confirm-button'))
    expect(page.swap).toHaveBeenCalledExactlyOnceWith(null)
    expect(page.arrangement.strokes).toEqual([])
    expect(page.arrangement.snapshot.canUndo).toBe(false)
    expect(screen.queryByTestId('new-session-confirm')).toBeNull()
    expect(page.sessions.unsaved).toBe(false)
  })

  it('closes on Escape or a press elsewhere, with the field as it was', () => {
    const page = setup()
    page.arrangement.commit([stroke('a')], 'Paint')
    // With no account New is a line of the File cell, and the confirm hangs under that cell.
    const cell = screen.getByTestId('session-menu')

    fireEvent.click(line('session-new'))
    fireEvent.keyDown(screen.getByTestId('new-session-confirm-button'), { key: 'Escape' })
    expect(screen.queryByTestId('new-session-confirm')).toBeNull()
    expect(document.activeElement).toBe(cell)
    expect(cell.getAttribute('aria-expanded')).toBe('false')

    fireEvent.click(line('session-new'))
    expect(cell.getAttribute('aria-expanded')).toBe('true')
    fireEvent.pointerDown(screen.getByTestId('elsewhere'))
    expect(screen.queryByTestId('new-session-confirm')).toBeNull()
    expect(page.arrangement.strokes).toHaveLength(1)
  })

  it('says why, and stays open, when the page cannot start one right now', () => {
    const page = setup({ refusal: { message: 'A take is being recorded. Stop recording first.' } })
    page.arrangement.commit([stroke('a')], 'Paint')

    fireEvent.click(line('session-new'))
    fireEvent.click(screen.getByTestId('new-session-confirm-button'))
    expect(screen.getByTestId('new-session-error').textContent).toBe(
      'A take is being recorded. Stop recording first.',
    )
    expect(page.arrangement.strokes).toHaveLength(1)
  })

  it('says what becomes of a session saved to the account', async () => {
    const { server } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await page.sessions.save('Rain study')))

    fireEvent.click(line('session-new'))
    expect(screen.getByTestId('new-session-confirm').textContent).toContain(
      '“Rain study” stays saved in your account.',
    )
    fireEvent.click(screen.getByText('Cancel'))

    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    fireEvent.click(line('session-new'))
    expect(screen.getByTestId('new-session-confirm').textContent).toContain(
      '“Rain study” stays as it was last saved; the changes since are lost.',
    )
    fireEvent.click(screen.getByTestId('new-session-confirm-button'))

    // The field is a session of its own again; the saved one is where it was.
    expect(page.sessions.current).toBeNull()
    expect(readSessionLink(page.storage)).toBeNull()
    expect(screen.getByTestId('save-state').textContent).toBe('Untitled')
    expect(page.sessions.sessions.map((saved) => saved.name)).toEqual(['Rain study'])
  })
})

describe('signing in', () => {
  it('asks for it under Open and Save, and at the right of the header', async () => {
    const { server } = fakeServer({ signedIn: false })
    setup({ server })
    await settle()
    expect(screen.getByTestId('sign-in')).toBeTruthy()
    expect(screen.getByTestId('save-state').textContent).toBe('Saved')

    fireEvent.click(line('session-open'))
    expect(screen.getByTestId('session-open-panel').textContent).toContain(
      'Sign in to save sessions and open them again.',
    )
    expect(document.activeElement).toBe(screen.getByTestId('sign-in-email'))
    expect(screen.queryByTestId('saved-sessions')).toBeNull()

    // Save with nobody signed in asks the same.
    fireEvent.click(line('session-save'))
    expect(screen.queryByTestId('session-open-panel')).toBeNull()
    expect(screen.getByTestId('session-save-panel').textContent).toContain('Sign in to save sessions')
  })

  it('signs in where the page stands and tells the page who it is', async () => {
    const { server, calls } = fakeServer({ signedIn: false })
    const page = setup({ server })
    page.arrangement.commit([stroke('a')], 'Paint')

    fireEvent.click(screen.getByTestId('sign-in'))
    type('sign-in-email', OWNER.email)
    type('sign-in-password', PASSWORD)
    fireEvent.submit(screen.getByTestId('sign-in-form'))
    await waitFor(() => expect(page.sessions.account).toEqual(OWNER))

    expect(page.onAccountChange).toHaveBeenCalledTimes(1)
    // The cell and its panel are gone; what was painted is still there.
    expect(screen.queryByTestId('sign-in')).toBeNull()
    expect(screen.queryByTestId('sign-in-form')).toBeNull()
    expect(page.arrangement.strokes).toHaveLength(1)
    expect(screen.getByTestId('save-state').textContent).toBe('Untitled')
    await waitFor(() => expect(calls).toContain('list'))
  })

  it('goes on to the saved sessions when signing in from Open', async () => {
    const { server } = fakeServer({ signedIn: false })
    const page = setup({ server })
    fireEvent.click(line('session-open'))
    type('sign-in-email', OWNER.email)
    type('sign-in-password', PASSWORD)
    fireEvent.submit(screen.getByTestId('sign-in-form'))
    await waitFor(() => expect(screen.getByTestId('saved-sessions')).toBeTruthy())
    expect(screen.getByTestId('saved-sessions-empty')).toBeTruthy()
    expect(page.sessions.account).toEqual(OWNER)
  })

  it('says what the server said when it refuses, and stays signed out', async () => {
    const { server } = fakeServer({ signedIn: false })
    const page = setup({ server })
    fireEvent.click(screen.getByTestId('sign-in'))
    type('sign-in-email', OWNER.email)
    type('sign-in-password', 'wrong')
    fireEvent.submit(screen.getByTestId('sign-in-form'))

    await waitFor(() =>
      expect(screen.getByTestId('sign-in-error').textContent).toBe('Try another email address or password.'),
    )
    expect(page.sessions.account).toBeNull()
    expect(page.onAccountChange).not.toHaveBeenCalled()
    expect(screen.getByTestId('sign-in')).toBeTruthy()
  })

  it('signs out, and keeps what is on the field', async () => {
    const { server, state } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await page.sessions.save('Rain study')))

    await act(async () => void (await page.sessions.signOut()))
    expect(state.signedIn).toBe(false)
    expect(page.sessions.account).toBeNull()
    expect(page.sessions.sessions).toEqual([])
    expect(page.onAccountChange).toHaveBeenCalledTimes(1)
    expect(page.arrangement.strokes).toHaveLength(1)
    expect(screen.getByTestId('sign-in')).toBeTruthy()
  })

  it('follows the account the page is served with', async () => {
    const { server, state } = fakeServer({ signedIn: false })
    const page = setup({ server })
    expect(page.sessions.account).toBeNull()
    state.signedIn = true
    page.serve(OWNER)
    await settle()
    expect(page.sessions.account).toEqual(OWNER)
    page.serve(null)
    expect(page.sessions.account).toBeNull()
  })

  it('is signed in again when the server says so after a sign-out, as in development', async () => {
    const { server, state } = fakeServer()
    const page = setup({ server, account: OWNER })
    await act(async () => void (await page.sessions.signOut()))
    expect(page.sessions.account).toBeNull()

    // The page asks for its props again, and auto-login has signed the owner back in.
    state.signedIn = true
    page.serve({ ...OWNER })
    await settle()
    expect(page.sessions.account).toEqual(OWNER)
    expect(screen.queryByTestId('sign-in')).toBeNull()
  })

  it('treats a request refused for want of a sign-in as signed out', async () => {
    const { server, state } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await settle()

    // Signed out in another tab.
    state.signedIn = false
    expect(await refusal(() => page.sessions.save('Rain study'))).toMatchObject({ status: 401 })
    expect(page.sessions.account).toBeNull()
    expect(page.sessions.busy).toBeNull()
    expect(screen.getByTestId('sign-in')).toBeTruthy()
    expect(page.arrangement.strokes).toHaveLength(1)
  })
})

describe('Save', () => {
  it('asks a session that has never been saved for a name, then saves it to the account', async () => {
    const { server, kept } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await settle()
    expect(screen.getByTestId('save-state').textContent).toBe('Untitled')
    expect(page.sessions.unsaved).toBe(true)

    fireEvent.click(line('session-save'))
    expect(page.saveNow).toHaveBeenCalledTimes(1)
    const name = screen.getByTestId<HTMLInputElement>('save-session-name')
    expect(document.activeElement).toBe(name)
    expect(screen.getByTestId<HTMLButtonElement>('save-session-submit').disabled).toBe(true)
    expect(screen.queryByTestId('save-session-copy')).toBeNull()

    type('save-session-name', '  Rain   study ')
    fireEvent.submit(screen.getByTestId('save-session-form'))
    await waitFor(() => expect(screen.queryByTestId('save-session-form')).toBeNull())

    expect(page.beforeSave).toHaveBeenCalledTimes(1)
    expect([...kept.values()].map((saved) => saved.name)).toEqual(['Rain study'])
    expect(new Arrangement(parseScore(kept.get(1)!.score)).strokes).toEqual(page.arrangement.strokes)
    expect(page.sessions.current).toMatchObject({ id: 1, file: null, name: 'Rain study', edited: false })
    expect(readSessionLink(page.storage)).toMatchObject({ id: 1, file: null, name: 'Rain study', edited: false })
    expect(page.sessions.unsaved).toBe(false)
    const state = screen.getByTestId('save-state')
    expect(state.textContent).toBe('Rain study')
    expect(state.getAttribute('data-session-edited')).toBe('false')
  })

  it('marks a saved session edited as soon as it changes, and not once the change is undone', async () => {
    const { server } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await page.sessions.save('Rain study')))

    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    expect(screen.getByTestId('save-state').getAttribute('data-session-edited')).toBe('true')
    expect(screen.getByLabelText('edited')).toBeTruthy()
    expect(readSessionLink(page.storage)?.edited).toBe(true)
    expect(page.sessions.unsaved).toBe(true)

    act(() => void page.arrangement.undo())
    expect(screen.getByTestId('save-state').getAttribute('data-session-edited')).toBe('false')
    expect(readSessionLink(page.storage)?.edited).toBe(false)

    // What the app works out for itself is not an edit.
    act(() => page.arrangement.sourceLoaded(7, 12))
    expect(page.sessions.unsaved).toBe(false)
  })

  it('saves a named session over itself with one press', async () => {
    const { server, kept, calls } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await page.sessions.save('Rain study')))
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    fireEvent.click(line('session-save'))
    expect(screen.queryByTestId('save-session-form')).toBeNull()
    // The request going out is not the save having landed: the mark going is.
    await waitFor(() =>
      expect(screen.getByTestId('save-state').getAttribute('data-session-edited')).toBe('false'),
    )

    expect(calls).toContain('update 1')
    expect(kept.size).toBe(1)
    expect(new Arrangement(parseScore(kept.get(1)!.score)).strokes).toHaveLength(2)
  })

  it('renames it, or saves a copy under another name, from the name in the header', async () => {
    const { server, kept } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await page.sessions.save('Rain study')))

    fireEvent.click(screen.getByTestId('save-state'))
    const copy = () => screen.getByTestId<HTMLButtonElement>('save-session-copy')
    expect(screen.getByTestId<HTMLInputElement>('save-session-name').value).toBe('Rain study')
    expect(screen.getByTestId('save-session-submit').textContent).toBe('Save')
    // A copy needs a name of its own.
    expect(copy().disabled).toBe(true)

    type('save-session-name', 'Rain, longer')
    expect(screen.getByTestId('save-session-submit').textContent).toBe('Rename and save')
    expect(copy().disabled).toBe(false)
    fireEvent.click(copy())
    await waitFor(() => expect(screen.queryByTestId('save-session-form')).toBeNull())
    expect([...kept.values()].map((saved) => [saved.id, saved.name])).toEqual([
      [1, 'Rain study'],
      [2, 'Rain, longer'],
    ])
    // The copy is what is on the field now.
    expect(page.sessions.current).toMatchObject({ id: 2, file: null, name: 'Rain, longer' })
    expect(page.sessions.sessions.map((saved) => saved.id)).toEqual([2, 1])

    fireEvent.click(screen.getByTestId('save-state'))
    type('save-session-name', 'Rain, longest')
    fireEvent.submit(screen.getByTestId('save-session-form'))
    await waitFor(() => expect(page.sessions.current?.name).toBe('Rain, longest'))
    expect(kept.get(2)?.name).toBe('Rain, longest')
    expect(kept.size).toBe(2)
  })

  it('says what the server said when it will not save, and keeps the panel open', async () => {
    const { server } = fakeServer()
    const page = setup({ server, account: OWNER })
    await act(async () => void (await page.sessions.save('Rain study')))
    act(() => page.sessions.startNew())
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))

    fireEvent.click(line('session-save'))
    type('save-session-name', 'Rain study')
    fireEvent.submit(screen.getByTestId('save-session-form'))
    await waitFor(() =>
      expect(screen.getByTestId('save-session-error').textContent).toBe(
        'Name is already the name of a saved session',
      ),
    )
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.busy).toBeNull()
  })

  it('shows a save that fails without a panel beside the cells', async () => {
    const { server, state } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await page.sessions.save('Rain study')))
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    state.down = true
    fireEvent.click(line('session-save'))
    await waitFor(() =>
      expect(screen.getByTestId('session-error').textContent).toBe('The server could not be reached.'),
    )
    // Still to be saved.
    expect(page.sessions.current).toMatchObject({ id: 1, edited: true })
  })

  it('saves afresh a session deleted from the account in another browser', async () => {
    const { server, kept } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await page.sessions.save('Rain study')))

    kept.clear()
    await act(async () => void (await page.sessions.save()))
    expect([...kept.values()].map((saved) => [saved.id, saved.name])).toEqual([[2, 'Rain study']])
    expect(page.sessions.current).toMatchObject({ id: 2, file: null, name: 'Rain study', edited: false })
  })

  it('counts an edit made while the save was out as not yet saved', async () => {
    const { server } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    // The next stroke lands while the request is out.
    const save = server.save.bind(server)
    vi.spyOn(server, 'save').mockImplementationOnce(async (draft) => {
      page.arrangement.commit([stroke('a'), stroke('b')], 'Paint')
      return save(draft)
    })

    await act(async () => void (await page.sessions.save('Rain study')))
    expect(page.sessions.current).toMatchObject({ id: 1, file: null, name: 'Rain study', edited: true })
  })

  it('still knows after a reload that the session had changes the account lacks', async () => {
    const { server } = fakeServer()
    const storage = memoryStorage()
    const first = setup({ server, account: OWNER, storage })
    first.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await first.sessions.save('Rain study')))
    act(() => first.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    const stored = first.arrangement.serialize()
    first.unmount()

    // The browser kept the arrangement; the page starts again with nothing to undo.
    const second = setup({
      server,
      account: OWNER,
      storage,
      arrangement: new Arrangement(parseScore(stored)),
    })
    await settle()
    expect(second.sessions.current).toMatchObject({ id: 1, file: null, name: 'Rain study', edited: true })
    act(() => second.arrangement.commit([stroke('a'), stroke('b'), stroke('c')], 'Paint'))
    act(() => void second.arrangement.undo())
    expect(second.sessions.current?.edited).toBe(true)

    await act(async () => void (await second.sessions.save()))
    expect(second.sessions.current?.edited).toBe(false)
  })
})

describe('Open', () => {
  /** An account with two saved sessions, and a page with neither on its field. */
  async function withTwoSaved() {
    const account = fakeServer()
    const writer = setup({ server: account.server, account: OWNER })
    writer.arrangement.commit([stroke('one')], 'Paint')
    await act(async () => void (await writer.sessions.save('One')))
    writer.arrangement.commit([stroke('one'), stroke('two')], 'Paint')
    await act(async () => void (await writer.sessions.save('Two', { copy: true })))
    writer.unmount()
    cleanup()
    account.calls.length = 0
    const page = setup({ server: account.server, account: OWNER })
    await settle()
    return { ...account, page }
  }

  it('lists what the account holds, latest first, and opens one at a press when nothing would be lost', async () => {
    const { page, calls } = await withTwoSaved()
    fireEvent.click(line('session-open'))
    await settle()
    // Read when the page opened and again when the panel did.
    expect(calls.filter((call) => call === 'list')).toHaveLength(2)

    const rows = screen.getAllByTestId('saved-session-open')
    expect(rows.map(savedName)).toEqual(['Two', 'One'])

    fireEvent.click(rows[1])
    await waitFor(() => expect(screen.queryByTestId('saved-sessions')).toBeNull())
    expect(page.arrangement.strokes.map((entry) => entry.id)).toEqual(['one'])
    expect(page.arrangement.snapshot.canUndo).toBe(false)
    expect(page.sessions.current).toMatchObject({ id: 1, file: null, name: 'One', edited: false })
    expect(readSessionLink(page.storage)).toMatchObject({ id: 1, file: null, name: 'One', edited: false })
    expect(screen.getByTestId('save-state').textContent).toBe('One')
  })

  it('asks before dropping changes that are saved nowhere', async () => {
    const { page } = await withTwoSaved()
    act(() => page.arrangement.commit([stroke('mine')], 'Paint'))

    fireEvent.click(line('session-open'))
    await settle()
    fireEvent.click(screen.getAllByTestId('saved-session-open')[0])
    const ask = screen.getByTestId('saved-session-ask')
    expect(ask.textContent).toContain('Drop the unsaved changes?')
    expect(page.swap).not.toHaveBeenCalled()

    fireEvent.click(screen.getByText('Cancel'))
    expect(screen.queryByTestId('saved-session-ask')).toBeNull()
    expect(page.arrangement.strokes.map((entry) => entry.id)).toEqual(['mine'])

    fireEvent.click(screen.getAllByTestId('saved-session-open')[0])
    fireEvent.click(screen.getByTestId('saved-session-yes'))
    await waitFor(() => expect(page.sessions.current?.name).toBe('Two'))
    expect(page.arrangement.strokes.map((entry) => entry.id)).toEqual(['one', 'two'])
  })

  it('goes back to how the session on the field was saved when it is opened again', async () => {
    const { page } = await withTwoSaved()
    await act(async () => void (await page.sessions.open(2)))
    act(() => page.arrangement.commit([stroke('one')], 'Erase'))
    expect(page.sessions.current?.edited).toBe(true)

    await act(async () => void (await page.sessions.open(2)))
    expect(page.arrangement.strokes).toHaveLength(2)
    expect(page.sessions.current).toMatchObject({ id: 2, file: null, name: 'Two', edited: false })
  })

  it('leaves the field and its session alone when the one asked for cannot be opened', async () => {
    const { page, kept } = await withTwoSaved()
    await act(async () => void (await page.sessions.open(1)))

    // Gone from the account.
    kept.delete(2)
    expect((await refusal(() => page.sessions.open(2))).message).toBe('That saved session is gone.')
    // Not something this app saved.
    kept.set(3, { id: 3, name: 'Broken', updatedAt: '2026-10-02T05:00:00Z', score: { tracks: [] }, made: [], takes: [] })
    expect((await refusal(() => page.sessions.open(3))).message).toMatch(/cannot be read by this version/)
    // The page refuses it (a take is being recorded, or this browser cannot play it).
    page.refusal.message = 'This saved session cannot be played here. What was on the field is still there.'
    kept.set(4, { ...kept.get(1)!, id: 4, name: 'Unplayable' })
    expect((await refusal(() => page.sessions.open(4))).message).toMatch(/cannot be played here/)

    expect(page.arrangement.strokes.map((entry) => entry.id)).toEqual(['one'])
    expect(page.sessions.current).toMatchObject({ id: 1, file: null, name: 'One', edited: false })
    expect(page.sessions.busy).toBeNull()
  })

  it('shows why a session would not open, in the panel', async () => {
    const { kept } = await withTwoSaved()
    fireEvent.click(line('session-open'))
    await settle()
    kept.delete(2)
    fireEvent.click(screen.getAllByTestId('saved-session-open')[0])
    await waitFor(() =>
      expect(screen.getByTestId('saved-sessions-error').textContent).toBe('That saved session is gone.'),
    )
    expect(screen.getByTestId('saved-sessions')).toBeTruthy()
  })

  it('brings the made sounds a session uses into a browser that never made them', async () => {
    const account = fakeServer()
    const theirs = new MadeLibrary()
    theirs.saveSound(madeSound(MADE, 'Glass'))
    const writer = setup({ server: account.server, account: OWNER, made: theirs })
    writer.arrangement.commit([stroke('glass', MADE, madeSoundUrl(MADE))], 'Paint')
    await act(async () => void (await writer.sessions.save('Glass study')))
    writer.unmount()
    cleanup()

    // This browser made a different sound first, under the same id.
    const mine = new MadeLibrary()
    mine.saveSound(madeSound(MADE, 'Made here'))
    const page = setup({ server: account.server, account: OWNER, made: mine })
    await act(async () => void (await page.sessions.open(1)))

    expect(mine.sound(MADE)?.name).toBe('Made here')
    expect(mine.sound(MADE + 1)?.name).toBe('Glass')
    expect(page.arrangement.strokes.map((entry) => [entry.sampleId, entry.url])).toEqual([
      [MADE + 1, madeSoundUrl(MADE + 1)],
    ])
  })

  it('deletes a saved session after asking, and keeps the list open', async () => {
    const { page, kept } = await withTwoSaved()
    await act(async () => void (await page.sessions.open(2)))

    fireEvent.click(line('session-open'))
    await settle()
    fireEvent.click(screen.getAllByTestId('saved-session-delete')[0])
    expect(screen.getByTestId('saved-session-ask').textContent).toContain('Delete “Two”?')
    expect(kept.size).toBe(2)

    fireEvent.click(screen.getByTestId('saved-session-yes'))
    // The row that asks is not one of the list's rows, so the list is one row
    // long before the answer too: it is the asking row going that says it is done.
    await waitFor(() => expect(screen.queryByTestId('saved-session-ask')).toBeNull())
    expect(screen.getAllByTestId('saved-session-open').map(savedName)).toEqual([
      'One',
    ])
    expect([...kept.keys()]).toEqual([1])
    expect(screen.getByTestId('saved-sessions')).toBeTruthy()

    // It was the one on the field: the field stays, saved nowhere.
    expect(page.arrangement.strokes).toHaveLength(2)
    expect(page.sessions.current).toBeNull()
    expect(readSessionLink(page.storage)).toBeNull()
    expect(page.sessions.unsaved).toBe(true)
    expect(screen.getByTestId('save-state').textContent).toBe('Untitled')
  })

  it('takes one already deleted elsewhere off the list without complaint', async () => {
    const { page, kept } = await withTwoSaved()
    kept.delete(1)
    await act(async () => void (await page.sessions.remove(1)))
    expect(page.sessions.sessions.map((saved) => saved.id)).toEqual([2])
  })
})

describe('the info view', () => {
  /** What the info view would say with the pointer on the element with this test id. */
  const said = (testId: string) => shown(testId).getAttribute('data-lm-info') ?? ''
  // The page's other button is this file's own, there to be pressed outside a panel.
  const missing = () =>
    undescribedControls(document.body).filter((name) => name !== '[data-testid="elsewhere"]')

  it('says what New and the saved mark do where there is no server', () => {
    setup()
    expect(missing()).toEqual([])
    expect(said('session-new')).toMatch(/^Starts a new session/)
    expect(said('save-state')).toMatch(/^The session is kept in this browser/)
    fireEvent.click(line('session-new'))
    expect(missing()).toEqual([])
    expect(said('new-session-confirm-button')).toMatch(/This cannot be undone\.$/)
    cleanup()

    setup({ saveState: 'failed' })
    expect(missing()).toEqual([])
    expect(said('save-state')).toMatch(/^The browser would not store the session/)
  })

  it('says, signed out, that Open and Save ask for a sign-in, and what each field of it is', () => {
    const { server } = fakeServer({ signedIn: false })
    setup({ server })
    expect(missing()).toEqual([])
    expect(said('session-open')).toMatch(/asks you to sign in first/)
    expect(said('session-save')).toMatch(/asks you to sign in first/)
    for (const cell of ['session-open', 'session-save', 'sign-in']) {
      fireEvent.click(screen.getByTestId(cell))
      expect(screen.getByTestId('sign-in-form')).toBeTruthy()
      expect(missing(), cell).toEqual([])
    }
  })

  it('says, signed in, what Save, the name, a copy and each row of Open do, and what they ask', async () => {
    const { server } = fakeServer()
    const page = setup({ server, account: OWNER })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    expect(missing()).toEqual([])
    expect(said('session-save')).toMatch(/^Asks for a name/)
    expect(said('save-state')).toMatch(/is not in your account yet/)

    // Never saved: Save asks for a name.
    fireEvent.click(line('session-save'))
    expect(missing()).toEqual([])
    expect(said('save-session-submit')).toMatch(/^Type a name first/)
    type('save-session-name', 'Rain study')
    expect(said('save-session-submit')).toMatch(/^Saves what is on the field to your account/)
    fireEvent.click(screen.getByTestId('save-session-submit'))
    await waitFor(() => expect(page.sessions.current?.name).toBe('Rain study'))

    // Saved under a name: the cell saves over it, and the name opens the panel to rename or copy.
    expect(missing()).toEqual([])
    expect(said('session-save')).toMatch(/^Saves what is on the field over “Rain study”/)
    expect(said('save-state')).toMatch(/^“Rain study” is saved to your account/)
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    expect(said('save-state')).toMatch(/^“Rain study” has changed since it was saved/)
    fireEvent.click(screen.getByTestId('save-state'))
    expect(missing()).toEqual([])
    expect(said('save-session-copy')).toMatch(/^A copy needs a name of its own/)
    type('save-session-name', 'Rain, longer')
    expect(said('save-session-copy')).toMatch(/^Leaves “Rain study” as it was last saved/)
    expect(said('save-session-submit')).toMatch(/^Renames “Rain study” to this name/)
    fireEvent.click(screen.getByText('Cancel'))

    // Open: the rows, and what each asks before something is lost.
    fireEvent.click(line('session-open'))
    await settle()
    expect(missing()).toEqual([])
    expect(said('saved-session-open')).toMatch(/^The session on the field/)
    fireEvent.click(screen.getByTestId('saved-session-open'))
    expect(missing()).toEqual([])
    expect(said('saved-session-yes')).toMatch(/^Opens “Rain study” in place of what is on the field/)
    fireEvent.click(screen.getByText('Cancel'))
    fireEvent.click(screen.getByTestId('saved-session-delete'))
    expect(missing()).toEqual([])
    expect(said('saved-session-yes')).toMatch(/^Deletes “Rain study” from your account/)
  })
})

describe('recorded takes', () => {
  const TAKE = takeSampleId(1)

  /** One browser records a take, paints with it and saves the session. */
  async function savedWithATake() {
    const account = fakeServer()
    const theirs = memoryTakeShelf([{ number: 1, audio: tone(0.25, -0.5) }], 'theirs')
    const writer = setup({ server: account.server, account: OWNER, takes: theirs.shelf })
    writer.arrangement.commit([stroke('take', TAKE, takeUrl(TAKE))], 'Paint')
    await act(async () => void (await writer.sessions.save('With a take')))
    return { ...account, theirs, writer }
  }

  it('go to the account with the session that uses them, once', async () => {
    const { audio, kept, calls, writer } = await savedWithATake()

    expect(calls.filter((call) => call.startsWith('upload'))).toEqual(['upload theirs-1'])
    expect(decodeWav(audio.get('theirs-1')!).channels[0]).toEqual(Float32Array.from([0.25, -0.5]))
    expect(kept.get(1)?.takes).toEqual([
      { sampleId: TAKE, uid: 'theirs-1', name: 'Take 1', durationSec: 1, channelCount: 1, sampleRate: 48_000, createdAt: 1_001 },
    ])
    // The audio was there before the session that names it.
    expect(calls.indexOf('upload theirs-1')).toBeLessThan(calls.indexOf('create'))

    calls.length = 0
    act(() => writer.arrangement.commit([stroke('take', TAKE, takeUrl(TAKE)), stroke('rain')], 'Paint'))
    await act(async () => void (await writer.sessions.save()))
    // The Library sound's file cannot be had here, and the account has none to keep for it.
    expect(calls).toEqual(['takes', 'files', 'update 1'])
  })

  it('come with the session into a browser that never recorded them', async () => {
    const { server, calls, writer } = await savedWithATake()
    writer.unmount()
    cleanup()

    // This browser has a Take 1 of its own: another recording.
    const mine = memoryTakeShelf([{ number: 1, audio: tone(0.9) }], 'mine')
    const page = setup({ server, account: OWNER, takes: mine.shelf })
    await settle()
    calls.length = 0
    await act(async () => void (await page.sessions.open(1)))

    const theirTake = takeSampleId(2)
    expect(calls).toEqual(['open 1', 'fetch theirs-1'])
    expect(mine.audio.get(theirTake)?.channels[0]).toEqual(Float32Array.from([0.25, -0.5]))
    expect(mine.summaries.get(theirTake)).toMatchObject({ name: 'Take 1', uid: 'theirs-1' })
    expect(mine.audio.get(TAKE)?.channels[0]).toEqual(Float32Array.from([0.9]))
    expect(page.arrangement.strokes.map((entry) => [entry.sampleId, entry.url])).toEqual([
      [theirTake, takeUrl(theirTake)],
    ])

    // Saved from here, the take is named by the uid it came with: nothing is uploaded twice.
    calls.length = 0
    act(() => page.arrangement.commit([...page.arrangement.strokes, stroke('rain')], 'Paint'))
    await act(async () => void (await page.sessions.save()))
    expect(calls).toEqual(['takes', 'files', 'update 1'])
  })

  it('leave the session unsaved, and say why, when the audio cannot be uploaded', async () => {
    const { server, kept } = fakeServer()
    vi.spyOn(server, 'uploadTake').mockRejectedValue(new ServerError('Audio must be smaller than 96MB', 422))
    const page = setup({
      server,
      account: OWNER,
      takes: memoryTakeShelf([{ number: 1, audio: tone(0.25) }]).shelf,
    })
    page.arrangement.commit([stroke('take', TAKE, takeUrl(TAKE))], 'Paint')
    await settle()

    fireEvent.click(line('session-save'))
    type('save-session-name', 'With a take')
    fireEvent.submit(screen.getByTestId('save-session-form'))
    await waitFor(() =>
      expect(screen.getByTestId('save-session-error').textContent).toBe(
        '“Take 1” could not be stored. Audio must be smaller than 96MB',
      ),
    )
    expect(kept.size).toBe(0)
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.busy).toBeNull()
  })

  it('leave the field as it was when a take cannot be fetched for the session being opened', async () => {
    const { server, state, writer } = await savedWithATake()
    writer.unmount()
    cleanup()

    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('mine')], 'Paint')
    await settle()
    vi.spyOn(server, 'takeAudio').mockImplementation(async () => {
      if (state.down) throw new ServerError('The server could not be reached.', 0)
      throw new ServerError('The audio of that take is not in your account.', 404)
    })

    state.down = true
    vi.spyOn(server, 'open').mockImplementationOnce(async () => {
      state.down = false
      const saved = await server.open(1)
      state.down = true
      return saved
    })
    expect((await refusal(() => page.sessions.open(1))).message).toBe('The server could not be reached.')
    expect(page.arrangement.strokes.map((entry) => entry.id)).toEqual(['mine'])
    expect(page.swap).not.toHaveBeenCalled()

    // Gone from the account altogether: the session opens, and its strokes name a take with nothing behind it.
    state.down = false
    await act(async () => void (await page.sessions.open(1)))
    expect(page.arrangement.strokes.map((entry) => entry.id)).toEqual(['take'])
    expect(page.arrangement.strokes[0].sampleId).toBe(TAKE)
  })
})

describe('a session in a file, in the desktop app', () => {
  const PLACE = '/music/Rain study.ambient'
  const OTHER = '/music/Rain, longer.ambient'

  it('has New, Open, Save and Save As under one File cell, each with its key, and calls a session in no file Untitled', () => {
    const disk = fakeDisk()
    setup({ files: disk.files })
    // The top bar is full: one cell, and nothing of its lines in the bar.
    for (const testId of LINES) expect(screen.queryByTestId(testId)).toBeNull()
    expect(screen.queryByTestId('sign-in')).toBeNull()
    expect(screen.getByTestId('save-state').textContent).toBe('Untitled')

    const cell = screen.getByTestId('session-menu')
    expect(cell.textContent).toBe('File')
    fireEvent.click(cell)
    const lines = [...screen.getByTestId('session-menu-lines').querySelectorAll('button')]
    expect(lines.map((each) => each.textContent)).toEqual([
      'New sessionCtrl+N',
      'Open…Ctrl+O',
      'SaveCtrl+S',
      'Save As…Ctrl+Shift+S',
    ])
    // A second press shuts it, as Escape does.
    fireEvent.click(cell)
    expect(screen.queryByTestId('session-menu-lines')).toBeNull()
  })

  it('has the name of a file in the one cell the bar has for it, cut to it and whole in the tooltip', async () => {
    const disk = fakeDisk()
    const page = setup({ files: disk.files })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick('/music/A name that is far too long for sixty pixels.ambient')
    await act(async () => void (await page.sessions.saveFile()))
    const state = screen.getByTestId('save-state')
    // The sheet holds the cell to its most (`top-look.test.ts`): the name is cut to the cell, never the cell grown to the name.
    expect(state.classList.contains('al-session__name')).toBe(true)
    expect(screen.getByText('A name that is far too long for sixty pixels').classList.contains('truncate')).toBe(true)
    expect(state.getAttribute('data-session-name')).toBe('A name that is far too long for sixty pixels')
    expect(state.getAttribute('title')).toMatch(/^A name that is far too long for sixty pixels\. /)
  })

  it('lists the files opened lately under File, and opens one at a press', async () => {
    const disk = fakeDisk()
    const page = setup({ files: disk.files })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile()))
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    disk.pick(OTHER)
    await act(async () => void (await page.sessions.saveFile({ as: true })))

    fireEvent.click(screen.getByTestId('session-menu'))
    const recent = screen.getAllByTestId('session-recent')
    expect(recent.map((each) => each.textContent)).toEqual(['Rain, longer', 'Rain study'])
    expect(recent[1].getAttribute('data-lm-info')).toMatch(/^Opens “Rain study” again/)
    expect(undescribedControls(document.body).filter((name) => name !== '[data-testid="elsewhere"]')).toEqual([])

    fireEvent.click(recent[1])
    await waitFor(() => expect(page.sessions.current?.file).toBe(PLACE))
    expect(page.arrangement.strokes).toHaveLength(1)
    // The menu shut, and no dialog was shown for a file already picked.
    expect(screen.queryByTestId('session-menu-lines')).toBeNull()
    expect(disk.state.dialogs).toEqual(['save Untitled', 'save Rain study'])
  })

  it('saves as another file from the Save As line', async () => {
    const disk = fakeDisk()
    const page = setup({ files: disk.files })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile()))
    disk.pick(OTHER)
    fireEvent.click(line('session-save-as'))
    await waitFor(() => expect(page.sessions.current?.file).toBe(OTHER))
    expect(screen.queryByTestId('session-menu-lines')).toBeNull()
  })

  it('asks where the first time, and saves over that file with one press from then on', async () => {
    const disk = fakeDisk()
    const page = setup({ files: disk.files })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    expect(page.sessions.unsaved).toBe(true)

    disk.pick(PLACE)
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(page.sessions.current?.file).toBe(PLACE))
    expect(disk.state.dialogs).toEqual(['save Untitled'])
    expect(page.beforeSave).toHaveBeenCalledTimes(1)
    expect(page.sessions.current).toMatchObject({ id: null, file: PLACE, name: 'Rain study', edited: false })
    expect(readSessionLink(page.storage)).toMatchObject({ id: null, file: PLACE, name: 'Rain study', edited: false })
    expect(page.sessions.unsaved).toBe(false)
    const state = screen.getByTestId('save-state')
    expect(state.textContent).toBe('Rain study')
    expect(state.getAttribute('data-session-file')).toBe(PLACE)
    // What is in the file is the arrangement as it stood.
    const first = await readSessionFile(disk.kept.get(PLACE)!)
    expect(parseScore(first.score as string | object)).toEqual(parseScore(page.arrangement.serialize()))

    // A change marks it, and one press writes it over the same file, with no dialog.
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    expect(screen.getByLabelText('edited')).toBeTruthy()
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(page.sessions.current?.edited).toBe(false))
    expect(disk.state.dialogs).toEqual(['save Untitled'])
    const second = await readSessionFile(disk.kept.get(PLACE)!)
    expect(parseScore(second.score as string | object)).toEqual(parseScore(page.arrangement.serialize()))
    expect(page.sessions.recentFiles).toEqual([{ path: PLACE, name: 'Rain study' }])
  })

  it('changes nothing when the person closes the dialog', async () => {
    const disk = fakeDisk()
    const page = setup({ files: disk.files })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    let written: unknown = 'not asked'
    await act(async () => void (written = await page.sessions.saveFile()))
    expect(written).toBeNull()
    expect(page.sessions.current).toBeNull()
    expect(disk.kept.size).toBe(0)
    expect(page.sessions.busy).toBeNull()
  })

  it('saves as another file from the name in the header, and saves over it from there once it has changed', async () => {
    const disk = fakeDisk()
    const page = setup({ files: disk.files })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile()))

    // Saved, with nothing changed since: a press on the name asks where, for another file.
    disk.pick(OTHER)
    fireEvent.click(screen.getByTestId('save-state'))
    await waitFor(() => expect(page.sessions.current?.file).toBe(OTHER))
    // The dialog started on the session's own name.
    expect(disk.state.dialogs).toEqual(['save Untitled', 'save Rain study'])
    expect(page.sessions.current).toMatchObject({ id: null, file: OTHER, name: 'Rain, longer', edited: false })
    // Changed since: the same press saves it over the file it is on, with no dialog.
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    expect(screen.getByTestId('save-state').getAttribute('data-lm-info')).toMatch(/A press saves it to its file\./)
    fireEvent.click(screen.getByTestId('save-state'))
    await waitFor(() => expect(page.sessions.current?.edited).toBe(false))
    expect(disk.state.dialogs).toEqual(['save Untitled', 'save Rain study'])
    expect(page.sessions.current?.file).toBe(OTHER)
    // The first file is as it was last saved: one stroke.
    const first = new Arrangement(parseScore((await readSessionFile(disk.kept.get(PLACE)!)).score as object))
    expect(first.strokes).toHaveLength(1)
    const second = new Arrangement(parseScore((await readSessionFile(disk.kept.get(OTHER)!)).score as object))
    expect(second.strokes).toHaveLength(2)
  })

  it('shows beside the cells why a file could not be written, and leaves the session as it was', async () => {
    const disk = fakeDisk()
    const page = setup({ files: disk.files })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.state.fails = '“Rain study.ambient” could not be written: the disk is full.'
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(screen.getByTestId('session-error').textContent).toMatch(/the disk is full/))
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.busy).toBeNull()
  })

  it('opens a file at a press when nothing would be lost, and is on that file', async () => {
    const disk = fakeDisk()
    const writer = setup({ files: disk.files })
    act(() => writer.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await writer.sessions.saveFile()))
    writer.unmount()
    cleanup()

    // The app, opened again on an empty field.
    const page = setup({ files: disk.files })
    disk.pick(PLACE)
    fireEvent.click(line('session-open'))
    await waitFor(() => expect(page.arrangement.strokes).toHaveLength(2))
    expect(screen.queryByTestId('open-file-ask')).toBeNull()
    expect(page.swap).toHaveBeenCalledTimes(1)
    expect(page.sessions.current).toMatchObject({ id: null, file: PLACE, name: 'Rain study', edited: false })
    expect(page.sessions.unsaved).toBe(false)
    expect(screen.getByTestId('save-state').textContent).toBe('Rain study')
  })

  it('asks before a file takes the place of changes that are saved nowhere', async () => {
    const disk = fakeDisk()
    const writer = setup({ files: disk.files })
    act(() => writer.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await writer.sessions.saveFile()))
    writer.unmount()
    cleanup()

    const page = setup({ files: disk.files })
    act(() => page.arrangement.commit([stroke('mine')], 'Paint'))
    fireEvent.click(line('session-open'))
    expect(screen.getByTestId('open-file-ask').textContent).toMatch(/Open a session file\?/)
    expect(disk.state.dialogs).toEqual(['save Untitled'])

    // Cancel leaves the field alone and shows no dialog.
    fireEvent.click(screen.getByText('Cancel'))
    expect(screen.queryByTestId('open-file-ask')).toBeNull()
    expect(page.arrangement.strokes.map((entry) => entry.id)).toEqual(['mine'])

    disk.pick(PLACE)
    fireEvent.click(line('session-open'))
    fireEvent.click(screen.getByTestId('open-file-confirm'))
    await waitFor(() => expect(page.arrangement.strokes).toHaveLength(2))
    expect(screen.queryByTestId('open-file-ask')).toBeNull()
    expect(page.sessions.current?.file).toBe(PLACE)
  })

  it('opens a file handed to the app by its path, naming it when it asks first', async () => {
    const disk = fakeDisk()
    const writer = setup({ files: disk.files })
    act(() => writer.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await writer.sessions.saveFile()))
    writer.unmount()
    cleanup()

    const page = setup({ files: disk.files })
    act(() => page.arrangement.commit([stroke('mine'), stroke('more')], 'Paint'))
    act(() => page.handOver(PLACE))
    expect(screen.getByTestId('open-file-ask').textContent).toMatch(/Open “Rain study”\?/)
    fireEvent.click(screen.getByTestId('open-file-confirm'))
    await waitFor(() => expect(page.arrangement.strokes).toHaveLength(1))
    // No dialog: the file was already picked.
    expect(disk.state.dialogs).toEqual(['save Untitled'])
  })

  it('leaves the field and its file alone when the file picked is not a session', async () => {
    const disk = fakeDisk()
    const page = setup({ files: disk.files })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile()))
    disk.kept.set('/music/notes.ambient', new TextEncoder().encode('just some notes, not a session at all'))

    disk.pick('/music/notes.ambient')
    fireEvent.click(line('session-open'))
    await waitFor(() =>
      expect(screen.getByTestId('session-error').textContent).toMatch(/^This file is not an Ambient Town session/),
    )
    expect(page.swap).not.toHaveBeenCalled()
    expect(page.sessions.current?.file).toBe(PLACE)
    expect(page.arrangement.strokes).toHaveLength(1)
    expect(page.sessions.busy).toBeNull()
  })

  it('is still on its file after the app is opened again, with the changes it had', async () => {
    const disk = fakeDisk()
    const storage = memoryStorage()
    const first = setup({ files: disk.files, storage })
    act(() => first.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await first.sessions.saveFile()))
    act(() => first.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    first.unmount()
    cleanup()

    const second = setup({ files: disk.files, storage, arrangement: first.arrangement })
    expect(second.sessions.current).toMatchObject({ id: null, file: PLACE, name: 'Rain study', edited: true })
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(second.sessions.current?.edited).toBe(false))
    // Straight over its file: nothing was asked.
    expect(disk.state.dialogs).toEqual(['save Untitled'])
  })

  it('says what becomes of the file when a new session is started', async () => {
    const disk = fakeDisk()
    const page = setup({ files: disk.files })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile()))
    fireEvent.click(line('session-new'))
    expect(screen.getByTestId('new-session-confirm').textContent).toMatch(/“Rain study” stays saved in its file\./)
    fireEvent.click(screen.getByTestId('new-session-confirm-button'))
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.unsaved).toBe(false)
    expect(screen.getByTestId('save-state').textContent).toBe('Untitled')
    expect(disk.kept.has(PLACE)).toBe(true)
  })

  it('carries a recorded take in the file, and brings it into an app that never recorded it', async () => {
    const TAKE = takeSampleId(1)
    const disk = fakeDisk()
    const theirs = memoryTakeShelf([{ number: 1, audio: tone(0.25, -0.5) }], 'theirs')
    const writer = setup({ files: disk.files, takes: theirs.shelf })
    act(() => writer.arrangement.commit([stroke('take', TAKE, takeUrl(TAKE))], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await writer.sessions.saveFile()))
    const file = await readSessionFile(disk.kept.get(PLACE)!)
    expect(decodeWav(file.audio('theirs-1')!).channels[0]).toEqual(Float32Array.from([0.25, -0.5]))
    writer.unmount()
    cleanup()

    const mine = memoryTakeShelf([{ number: 1, audio: tone(0.9) }], 'mine')
    const page = setup({ files: disk.files, takes: mine.shelf })
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.openFile()))
    const theirTake = takeSampleId(2)
    expect(mine.audio.get(theirTake)?.channels[0]).toEqual(Float32Array.from([0.25, -0.5]))
    expect(page.arrangement.strokes.map((entry) => [entry.sampleId, entry.url])).toEqual([
      [theirTake, takeUrl(theirTake)],
    ])
  })

  it('brings the made sounds a session uses into an app that never made them', async () => {
    const disk = fakeDisk()
    const theirs = new MadeLibrary()
    theirs.saveSound(madeSound(MADE, 'Glass pad'))
    const writer = setup({ files: disk.files, made: theirs })
    act(() => writer.arrangement.commit([stroke('pad', MADE, madeSoundUrl(MADE))], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await writer.sessions.saveFile()))
    writer.unmount()
    cleanup()

    const page = setup({ files: disk.files })
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.openFile()))
    expect(page.made.snapshot.sounds.map((sound) => sound.name)).toEqual(['Glass pad'])
    expect(page.arrangement.strokes.map((entry) => entry.sampleId)).toEqual([MADE])
  })

  describe('with sounds that are audio files', () => {
    const LOCAL = -1
    const LIBRARY = 7
    // An MP3 as far as these tests go: bytes that are not a WAV, which the test's decoder reads a sample a byte.
    const MP3 = Uint8Array.from([0x49, 0x44, 0x33, 64, 128, 32])
    const WAV = new Uint8Array(encodeWav(tone(0.25, -0.5, 0.125), { bitDepth: 32 }))
    const mp3Audio = Float32Array.from([0x49, 0x44, 0x33, 64, 128, 32].map((byte) => byte / 256))
    const kick = (): SampleRegion => ({
      ...createSampleRegion({ sampleId: LOCAL, name: 'drums/kick.mp3', url: 'blob:kick', startSec: 1, sourceDurationSec: 2 }),
      id: 'kick',
    })
    /** A browser with the folder open and the account's library at hand: a Local MP3 and a Library WAV. */
    const withBoth = () =>
      fakeSoundFiles({
        at: { 'blob:kick': { bytes: MP3, type: 'audio/mpeg' }, '/rain.wav': { bytes: WAV, type: 'audio/x-wav' } },
        listed: { [LOCAL]: { name: 'drums/kick.mp3', url: 'blob:kick' } },
      })

    /** One app paints with a Local and a Library sound and saves the session to a file. */
    async function savedWithBoth() {
      const disk = fakeDisk()
      const theirs = withBoth()
      const writer = setup({ files: disk.files, soundFiles: theirs.host })
      act(() => writer.arrangement.commit([kick(), stroke('rain'), stroke('rain-2')], 'Paint'))
      disk.pick(PLACE)
      await act(async () => void (await writer.sessions.saveFile()))
      writer.unmount()
      cleanup()
      return { disk, theirs, uids: { kick: await soundFileUid(MP3), rain: await soundFileUid(WAV) } }
    }

    it('carries each file as it is, and brings it into an app that has neither the folder nor the account', async () => {
      const { disk, theirs, uids } = await savedWithBoth()
      // The Local sound from where the browser lists it, the Library sound from where the score says it is.
      expect(theirs.fetched).toEqual(['blob:kick', '/rain.wav'])
      const entries = await unzip(disk.kept.get(PLACE)!)
      expect([...entries.keys()]).toEqual([
        'session.json',
        `audio/files/${uids.kick}.mp3`,
        `audio/files/${uids.rain}.wav`,
      ])
      // The bytes that were fetched: the MP3 is still an MP3.
      expect(entries.get(`audio/files/${uids.kick}.mp3`)).toEqual(MP3)
      expect(entries.get(`audio/files/${uids.rain}.wav`)).toEqual(WAV)
      const saved = await readSessionFile(disk.kept.get(PLACE)!)
      expect(saved.files).toEqual([
        { sampleId: LOCAL, uid: uids.kick, name: 'drums/kick.mp3', type: 'audio/mpeg', file: `audio/files/${uids.kick}.mp3` },
        { sampleId: LIBRARY, uid: uids.rain, name: 'Rain', type: 'audio/x-wav', file: `audio/files/${uids.rain}.wav` },
      ])

      // Another machine: nothing to fetch a sound from, and a Take 1 of its own.
      const mine = memoryTakeShelf([{ number: 1, audio: tone(0.9) }], 'mine')
      const elsewhere = fakeSoundFiles()
      const page = setup({ files: disk.files, takes: mine.shelf, soundFiles: elsewhere.host })
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.openFile()))
      expect(elsewhere.fetched).toEqual([])
      const [kickTake, rainTake] = [takeSampleId(2), takeSampleId(3)]
      // They are kept here as takes, so they are still here after a reload.
      expect(mine.summaries.get(kickTake)).toMatchObject({ name: 'drums/kick.mp3', uid: uids.kick, channelCount: 1 })
      expect(mine.summaries.get(rainTake)).toMatchObject({ name: 'Rain', uid: uids.rain, sampleRate: 48_000 })
      expect(mine.audio.get(kickTake)?.channels[0]).toEqual(mp3Audio)
      expect(mine.audio.get(rainTake)?.channels[0]).toEqual(Float32Array.from([0.25, -0.5, 0.125]))
      expect(mine.audio.get(takeSampleId(1))?.channels[0]).toEqual(Float32Array.from([0.9]))
      // The strokes play the takes, and nothing says the Local sound is a file of a folder any more.
      expect(page.arrangement.strokes.map((entry) => [entry.id, entry.sampleId, entry.url])).toEqual([
        ['kick', kickTake, takeUrl(kickTake)],
        ['rain', rainTake, takeUrl(rainTake)],
        ['rain-2', rainTake, takeUrl(rainTake)],
      ])
      expect(page.arrangement.snapshot.sounds.map((sound) => [sound.name, sound.local, sound.url])).toEqual([
        ['drums/kick.mp3', false, takeUrl(kickTake)],
        ['Rain', false, takeUrl(rainTake)],
      ])
      expect(page.sessions.current).toMatchObject({ id: null, file: PLACE, name: 'Rain study', edited: false })
      expect(page.sessions.unsaved).toBe(false)
    })

    it('keeps one take of each when the same file is opened twice', async () => {
      const { disk } = await savedWithBoth()
      const mine = memoryTakeShelf([], 'mine')
      const page = setup({ files: disk.files, takes: mine.shelf })
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.openFile()))
      const first = page.arrangement.strokes.map((entry) => entry.sampleId)
      expect(first).toEqual([takeSampleId(1), takeSampleId(2), takeSampleId(2)])

      await act(async () => void (await page.sessions.openFile(PLACE)))
      expect([...mine.summaries.keys()]).toEqual([takeSampleId(1), takeSampleId(2)])
      expect(page.arrangement.strokes.map((entry) => entry.sampleId)).toEqual(first)
      expect(page.swap).toHaveBeenCalledTimes(2)
    })

    it('saves all the same when a file cannot be fetched, without that one', async () => {
      const disk = fakeDisk()
      // After a reload the folder is not open: the Local sound is listed nowhere. The Library sound's address answers 404.
      const theirs = fakeSoundFiles({ at: { '/wind.wav': { bytes: WAV, type: 'audio/wav' } } })
      const writer = setup({ files: disk.files, soundFiles: theirs.host })
      act(() => writer.arrangement.commit([kick(), stroke('rain'), stroke('wind', 9, '/wind.wav')], 'Paint'))
      disk.pick(PLACE)
      fireEvent.click(line('session-save'))
      await waitFor(() => expect(writer.sessions.current?.file).toBe(PLACE))
      expect(screen.queryByTestId('session-error')).toBeNull()
      expect(writer.sessions.busy).toBeNull()
      expect(theirs.fetched).toEqual(['/rain.wav', '/wind.wav'])
      const saved = await readSessionFile(disk.kept.get(PLACE)!)
      expect(saved.files).toMatchObject([{ sampleId: 9, uid: await soundFileUid(WAV) }])
      expect(new Arrangement(parseScore(saved.score as object)).strokes).toHaveLength(3)
      writer.unmount()
      cleanup()

      // Opened elsewhere, the two that were left out are as they were saved: named, with nothing to play them.
      const mine = memoryTakeShelf([], 'mine')
      const page = setup({ files: disk.files, takes: mine.shelf })
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.openFile()))
      const windTake = takeSampleId(1)
      expect(page.arrangement.strokes.map((entry) => [entry.id, entry.sampleId, entry.url])).toEqual([
        ['kick', LOCAL, ''],
        ['rain', LIBRARY, '/rain.wav'],
        ['wind', windTake, takeUrl(windTake)],
      ])
      expect(mine.summaries.size).toBe(1)
    })

    it('puts the piece together as its file for a publish, with its audio files, and saves nothing', async () => {
      const disk = fakeDisk()
      const theirs = withBoth()
      const page = setup({ files: disk.files, soundFiles: theirs.host })
      act(() => page.arrangement.commit([kick(), stroke('rain')], 'Paint'))
      const mark = page.arrangement.changeMark
      let file: PieceFile | null = null
      await act(async () => void (file = await page.sessions.pieceFile()))
      // The piece as it stood when it was asked for, and which piece it was.
      expect(file!.mark).toBe(mark)
      expect(file!.field).toBe(page.arrangement.piece)
      const entries = await unzip(file!.bytes)
      expect([...entries.keys()]).toEqual([
        'session.json',
        `audio/files/${await soundFileUid(MP3)}.mp3`,
        `audio/files/${await soundFileUid(WAV)}.wav`,
      ])
      const read = await readSessionFile(file!.bytes)
      expect(read.name).toBe('Untitled')
      expect(strokesOf(read.score)).toEqual(['kick', 'rain'])
      // No dialog, no file on the disk, and the session is as unsaved as it was.
      expect(disk.state.dialogs).toEqual([])
      expect(disk.kept.size).toBe(0)
      expect(page.sessions.current).toBeNull()
      expect(page.sessions.unsaved).toBe(true)
      expect(page.sessions.busy).toBeNull()

      // Changed, the piece has another mark: a file put together before is not the piece any more.
      act(() => page.arrangement.commit([kick()], 'Paint'))
      let next: PieceFile | null = null
      await act(async () => void (next = await page.sessions.pieceFile()))
      expect(next!.mark).not.toBe(mark)
      expect([...(await unzip(next!.bytes)).keys()]).toEqual(['session.json', `audio/files/${await soundFileUid(MP3)}.mp3`])
    })

    it('does not put a piece together whose sounds have no audio here, and names them', async () => {
      // After a reload the folder is not open: the Local sound is listed nowhere. The Library sound's address answers 404.
      const theirs = fakeSoundFiles({ at: { '/wind.wav': { bytes: WAV, type: 'audio/wav' } } })
      const page = setup({ soundFiles: theirs.host })
      act(() => page.arrangement.commit([kick(), stroke('rain'), stroke('wind', 9, '/wind.wav')], 'Paint'))
      const refused = await refusal(() => page.sessions.pieceFile())
      expect(refused.message).toBe(noAudioFor(['drums/kick.mp3', 'Rain']))
      expect(refused.message).toBe(
        "The piece's file carries the audio of its sounds, and “drums/kick.mp3” and “Rain” have none here. Open the folder they are in, or take them out of the piece, and try again.",
      )
      expect(noAudioFor(['a', 'b', 'c', 'd', 'e'])).toContain('and “a”, “b”, “c” and 2 more have none here.')
      expect(noAudioFor(['a', 'b', 'c'])).toContain('and “a”, “b” and “c” have none here.')
      expect(noAudioFor(['Rain'])).toBe(
        "The piece's file carries the audio of its sounds, and “Rain” has none here. Open the folder it is in, or take it out of the piece, and try again.",
      )
    })

    it('does not put a piece together whose recording is not in this browser any more, where a save leaves it out', async () => {
      const disk = fakeDisk()
      // A take the piece plays that this browser's shelf does not have: opened from an account whose audio could not be fetched.
      const lost = takeSampleId(5)
      const page = setup({ files: disk.files, takes: memoryTakeShelf([], 'mine').shelf })
      act(() =>
        page.arrangement.commit(
          [{ ...createSampleRegion({ sampleId: lost, name: 'Keys 5', url: takeUrl(lost), startSec: 0, sourceDurationSec: 2 }), id: 'keys' }],
          'Paint',
        ),
      )
      const refused = await refusal(() => page.sessions.pieceFile())
      expect(refused.message).toBe(noRecordingFor(['Keys 5']))
      expect(refused.message).toBe(
        "The piece's file carries its recordings, and “Keys 5” is not in this browser any more. Take it out of the piece and try again.",
      )
      expect(noRecordingFor(['a', 'b'])).toContain('and “a” and “b” are not in this browser any more. Take them out of the piece')

      // A save to a file writes the piece all the same, without that take.
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.saveFile()))
      expect((await readSessionFile(disk.kept.get(PLACE)!)).takes).toEqual([])
    })

    it('opens all the same when a file it carries cannot be decoded, with those strokes as they were', async () => {
      const { disk, uids } = await savedWithBoth()
      const mine = memoryTakeShelf([], 'mine')
      const page = setup({ files: disk.files, takes: mine.shelf, soundFiles: fakeSoundFiles({ undecodable: [MP3] }).host })
      disk.pick(PLACE)
      fireEvent.click(line('session-open'))
      await waitFor(() => expect(page.arrangement.strokes).toHaveLength(3))
      expect(screen.queryByTestId('session-error')).toBeNull()
      expect(page.swap).toHaveBeenCalledTimes(1)
      expect(page.sessions.current?.file).toBe(PLACE)
      expect(page.sessions.busy).toBeNull()
      const rainTake = takeSampleId(1)
      expect(page.arrangement.strokes.map((entry) => [entry.id, entry.sampleId, entry.url])).toEqual([
        ['kick', LOCAL, ''],
        ['rain', rainTake, takeUrl(rainTake)],
        ['rain-2', rainTake, takeUrl(rainTake)],
      ])
      expect(page.arrangement.snapshot.sounds[0]).toMatchObject({ sampleId: LOCAL, local: true })
      expect([...mine.summaries.values()].map((take) => take.uid)).toEqual([uids.rain])
      // It says which sound is silent, and why, in the decoder's own words: whole, in a panel that opens by
      // itself, with the few words the top bar has room for beside it.
      await waitFor(() => expect(silentSounds()).toEqual(['“drums/kick.mp3” Unable to decode audio data.']))
      expect(screen.getByTestId('session-silent').textContent).toContain('One sound is silent here')
      expect(silentLine()).toBe('Silent here: “drums/kick.mp3”')
      expect(page.sessions.note).toBe('“drums/kick.mp3” is silent here: Unable to decode audio data.')
    })

    it('shows the panel about silent sounds again from the top bar, and once more for each open', async () => {
      const { disk } = await savedWithBoth()
      const page = setup({ files: disk.files, soundFiles: fakeSoundFiles({ undecodable: [MP3] }).host })
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.openFile()))
      expect(silentSounds()).toHaveLength(1)

      // Read: OK shuts it, and the line stays in the bar.
      fireEvent.click(screen.getByTestId('session-silent-close'))
      expect(screen.queryByTestId('session-silent')).toBeNull()
      expect(silentLine()).toBe('Silent here: “drums/kick.mp3”')
      // Why brings it back, under File, where the lines of the menu would be.
      fireEvent.click(screen.getByTestId('session-silent-show'))
      expect(silentSounds()).toEqual(['“drums/kick.mp3” Unable to decode audio data.'])
      expect(screen.queryByTestId('session-menu-lines')).toBeNull()
      // A press elsewhere shuts it, as it does any panel.
      fireEvent.pointerDown(screen.getByTestId('elsewhere'))
      expect(screen.queryByTestId('session-silent')).toBeNull()

      // The same file opened again says it again: it is a new open.
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.openFile(PLACE)))
      expect(silentSounds()).toHaveLength(1)

      // Saved, nothing is silent that the person was not told of: the panel and the line go together, and
      // the lines of the File menu do not show in the panel's place on the way.
      const menuFlashed = await everShown('session-menu-lines', () => act(async () => void (await page.sessions.saveFile())))
      expect(screen.queryByTestId('session-silent')).toBeNull()
      expect(screen.queryByTestId('session-note')).toBeNull()
      expect(menuFlashed).toBe(false)
    })

    it('gives every silent sound a line of its own, and the top bar how many', async () => {
      const { disk } = await savedWithBoth()
      const page = setup({ files: disk.files, soundFiles: fakeSoundFiles({ undecodable: [MP3, WAV] }).host })
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.openFile()))
      expect(silentSounds()).toEqual([
        '“drums/kick.mp3” Unable to decode audio data.',
        '“Rain” Unable to decode audio data.',
      ])
      expect(screen.getByTestId('session-silent').textContent).toContain('2 sounds are silent here')
      expect(silentLine()).toBe('Silent here: 2 sounds')
      expect(page.sessions.silent).toEqual([
        { name: 'drums/kick.mp3', why: 'Unable to decode audio data' },
        { name: 'Rain', why: 'Unable to decode audio data' },
      ])
    })

    it('says nothing when every file it carries could be read, and no longer once another session is on the field', async () => {
      const { disk } = await savedWithBoth()
      const page = setup({ files: disk.files, soundFiles: fakeSoundFiles({ undecodable: [MP3] }).host })
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.openFile()))
      expect(page.sessions.note).toMatch(/^“drums\/kick.mp3” is silent here/)
      act(() => page.sessions.startNew())
      expect(page.sessions.note).toBeNull()
      cleanup()

      const whole = setup({ files: disk.files })
      disk.pick(PLACE)
      await act(async () => void (await whole.sessions.openFile()))
      expect(whole.sessions.note).toBeNull()
      expect(screen.queryByTestId('session-note')).toBeNull()
    })

    it('keeps the line about a silent sound until a save goes through', async () => {
      const { disk } = await savedWithBoth()
      const page = setup({ files: disk.files, soundFiles: fakeSoundFiles({ undecodable: [MP3] }).host })
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.openFile()))
      expect(page.sessions.note).not.toBeNull()

      // Save As, and the dialog closed: nothing was saved, and the strokes are as silent as they were.
      await act(async () => void (await page.sessions.saveFile({ as: true })))
      expect(page.sessions.note).not.toBeNull()
      // A write that fails leaves it too.
      disk.state.fails = 'The disk is full.'
      await refusal(() => page.sessions.saveFile())
      expect(page.sessions.note).not.toBeNull()

      disk.state.fails = null
      await act(async () => void (await page.sessions.saveFile()))
      expect(page.sessions.note).toBeNull()
    })

    it('keeps in the file the audio of a sound that cannot be read, when the session is saved over it', async () => {
      const { disk, uids } = await savedWithBoth()
      // An app that cannot decode the MP3 and has no folder to read it from: the sound stays a Local one, silent.
      const page = setup({ files: disk.files, soundFiles: fakeSoundFiles({ undecodable: [MP3] }).host })
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.openFile()))
      act(() => page.arrangement.commit([...page.arrangement.strokes, stroke('later', takeSampleId(1), takeUrl(takeSampleId(1)))], 'Paint'))
      await act(async () => void (await page.sessions.saveFile()))

      // Only the file still had it, and it has it yet: an app that can read it plays it.
      const entries = await unzip(disk.kept.get(PLACE)!)
      expect(entries.get(`audio/files/${uids.kick}.mp3`)).toEqual(MP3)
      const again = await readSessionFile(disk.kept.get(PLACE)!)
      expect(again.files).toEqual([
        { sampleId: LOCAL, uid: uids.kick, name: 'drums/kick.mp3', type: 'audio/mpeg', file: `audio/files/${uids.kick}.mp3` },
      ])
      expect(strokesOf(again.score)).toEqual(['kick', 'rain', 'rain-2', 'later'])
    })

    it('carries them as the takes they have become when the session is saved to a file again from there', async () => {
      const { disk, uids } = await savedWithBoth()
      const mine = memoryTakeShelf([], 'mine')
      const page = setup({ files: disk.files, takes: mine.shelf })
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.openFile()))
      disk.pick(OTHER)
      await act(async () => void (await page.sessions.saveFile({ as: true })))

      const entries = await unzip(disk.kept.get(OTHER)!)
      // As WAV, 32-bit float, which is larger than the MP3 was: the file as it was is not kept with a take.
      expect([...entries.keys()]).toEqual(['session.json', `audio/${uids.kick}.wav`, `audio/${uids.rain}.wav`])
      const again = await readSessionFile(disk.kept.get(OTHER)!)
      expect(again.files).toEqual([])
      expect(again.takes).toMatchObject([
        { sampleId: takeSampleId(1), uid: uids.kick, name: 'drums/kick.mp3' },
        { sampleId: takeSampleId(2), uid: uids.rain, name: 'Rain' },
      ])
      expect(decodeWav(again.audio(uids.kick)!).channels[0]).toEqual(mp3Audio)
      expect(decodeWav(again.audio(uids.rain)!).channels[0]).toEqual(Float32Array.from([0.25, -0.5, 0.125]))
    })
  })
})

describe('a session in a file, in a browser', () => {
  const COPY = 'Untitled.ambient'

  it('hands over a copy and leaves the session where it was', async () => {
    const disk = fakeDisk({ keepsPaths: false })
    const page = setup({ files: disk.files })
    expect(screen.getByTestId('save-state').textContent).toBe('Saved')
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(COPY)
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(disk.kept.has(COPY)).toBe(true))
    await settle()
    // No file of its own: the browser cannot find one again, so every save asks.
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.unsaved).toBe(true)
    disk.pick(COPY)
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(disk.state.dialogs).toEqual(['save Untitled', 'save Untitled']))
    await settle()
  })

  it('opens a file onto the field, with nothing to lose until it is changed', async () => {
    const disk = fakeDisk({ keepsPaths: false })
    const writer = setup({ files: disk.files })
    act(() => writer.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    disk.pick(COPY)
    await act(async () => void (await writer.sessions.saveFile()))
    writer.unmount()
    cleanup()

    const page = setup({ files: disk.files })
    disk.pick(COPY)
    fireEvent.click(line('session-open'))
    await waitFor(() => expect(page.arrangement.strokes).toHaveLength(2))
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.unsaved).toBe(false)
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    expect(page.sessions.unsaved).toBe(true)
  })

  it('has New, Open and Save under File, and no Save As: every save there asks', () => {
    const disk = fakeDisk({ keepsPaths: false })
    setup({ files: disk.files })
    fireEvent.click(screen.getByTestId('session-menu'))
    const lines = [...screen.getByTestId('session-menu-lines').querySelectorAll('button')]
    expect(lines.map((each) => each.textContent)).toEqual(['New sessionCtrl+N', 'Open…Ctrl+O', 'SaveCtrl+S'])
  })

  it('opens a file that came wrapped in a zip, as the page inside another page hands it over', async () => {
    const disk = fakeDisk({ keepsPaths: false })
    const writer = setup({ files: disk.files })
    act(() => writer.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    disk.pick(COPY)
    await act(async () => void (await writer.sessions.saveFile()))
    const wrapped = await zipFiles([{ name: COPY, bytes: disk.kept.get(COPY)! }]).arrayBuffer()
    disk.kept.set('Untitled.zip', new Uint8Array(wrapped))
    writer.unmount()
    cleanup()

    const page = setup({ files: disk.files })
    disk.pick('Untitled.zip')
    fireEvent.click(line('session-open'))
    await waitFor(() => expect(page.arrangement.strokes).toHaveLength(2))
    expect(screen.queryByTestId('session-error')).toBeNull()
  })

  it('saves to the account as before, and to a file from the same panel', async () => {
    const { server } = fakeServer()
    const disk = fakeDisk({ keepsPaths: false })
    const page = setup({ server, account: OWNER, files: disk.files })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    // Never saved: Save asks for a name, with the file a row below it.
    fireEvent.click(line('session-save'))
    expect(screen.getByTestId('save-session-form')).toBeTruthy()
    disk.pick('Rain.ambient')
    fireEvent.click(screen.getByTestId('save-session-file'))
    await waitFor(() => expect(disk.kept.has('Rain.ambient')).toBe(true))
    await settle()
    expect(screen.queryByTestId('save-session-form')).toBeNull()
    expect(page.sessions.current).toBeNull()

    // In the account under a name, the file is still a copy of it.
    await act(async () => void (await page.sessions.save('Rain study')))
    expect(page.sessions.current).toMatchObject({ id: 1, file: null, name: 'Rain study', edited: false })

    // Open lists the account's sessions, with a file a row below them.
    fireEvent.click(line('session-open'))
    await settle()
    expect(screen.getByTestId('saved-session')).toBeTruthy()
    disk.pick('Rain.ambient')
    fireEvent.click(screen.getByTestId('open-session-file'))
    await waitFor(() => expect(page.swap).toHaveBeenCalledTimes(1))
    await settle()
    // The field is a session of its own now: the account's is as it was saved.
    expect(page.sessions.current).toBeNull()
  })
})

describe('New, Open and Save as lines under File beside an account, where the window has no room for a cell each', () => {
  /** What one says to the info view and does is the same as in a cell of its own: here it is where it stands. */
  const lines = () => within(screen.getByTestId('session-menu-lines')).getAllByRole('button').map((each) => each.dataset.testid)
  const file = () => fireEvent.click(screen.getByTestId('session-menu'))

  it('has the three and no line of the account: signing in has its cell, and Open and Save are the account’s', async () => {
    const { server } = fakeServer()
    setup({ server, account: OWNER, files: fakeDisk({ keepsPaths: false }).files, hosted: true })
    await settle()
    file()
    expect(lines()).toEqual(['session-new', 'session-open', 'session-save'])
    expect(screen.getByTestId('session-menu').getAttribute('data-lm-info')).toContain('Open lists the sessions saved to your account')
    expect(screen.getByTestId('session-open').getAttribute('data-lm-info')).toContain('account')
    expect(undescribedControls(document.body).filter((name) => name !== '[data-testid="elsewhere"]')).toEqual([])
  })

  it('saves to the account under a name and opens it again, each in File’s own panel', async () => {
    const { server } = fakeServer()
    const page = setup({ server, account: OWNER, files: fakeDisk({ keepsPaths: false }).files, hosted: true })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    file()
    fireEvent.click(screen.getByTestId('session-save'))
    const panel = () => screen.getByTestId('session-menu-panel')
    expect(panel().contains(screen.getByTestId('save-session-form'))).toBe(true)
    // A file is a row below the account's, as under a cell of its own.
    expect(panel().contains(screen.getByTestId('save-session-file'))).toBe(true)
    expect(undescribedControls(document.body).filter((name) => name !== '[data-testid="elsewhere"]')).toEqual([])
    type('save-session-name', 'Rain study')
    fireEvent.submit(screen.getByTestId('save-session-form'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ id: 1, name: 'Rain study' }))
    await waitFor(() => expect(screen.queryByTestId('session-menu-panel')).toBeNull())

    file()
    fireEvent.click(screen.getByTestId('session-open'))
    await waitFor(() => expect(screen.getByTestId('saved-session')).toBeTruthy())
    expect(panel().contains(screen.getByTestId('saved-sessions'))).toBe(true)
    expect(panel().contains(screen.getByTestId('open-session-file'))).toBe(true)
    expect(undescribedControls(document.body).filter((name) => name !== '[data-testid="elsewhere"]')).toEqual([])
  })

  it('asks for the sign-in under Open and Save, and shows it under Sign in alone when that is what was pressed', async () => {
    const { server } = fakeServer({ signedIn: false })
    const page = setup({ server, files: fakeDisk({ keepsPaths: false }).files, hosted: true })
    await settle()
    fireEvent.click(screen.getByTestId('sign-in'))
    expect(screen.getAllByTestId('sign-in-form')).toHaveLength(1)
    expect(screen.queryByTestId('session-menu-panel')).toBeNull()
    expect(screen.getByTestId('session-menu').getAttribute('aria-expanded')).toBe('false')
    fireEvent.click(screen.getByTestId('sign-in'))

    file()
    fireEvent.click(screen.getByTestId('session-open'))
    expect(screen.getByTestId('session-menu-panel').textContent).toContain('Sign in to save sessions and open them again.')
    type('sign-in-email', OWNER.email)
    type('sign-in-password', PASSWORD)
    fireEvent.submit(screen.getByTestId('sign-in-form'))
    // Signed in from Open, it goes on to what is in the account.
    await waitFor(() => expect(screen.getByTestId('saved-sessions')).toBeTruthy())
    expect(page.sessions.account).toEqual(OWNER)
    expect(screen.queryByTestId('sign-in')).toBeNull()
  })
})

/** The ids of the strokes in a saved score. */
function strokesOf(score: unknown): string[] {
  const arrangement = new Arrangement()
  arrangement.replace(parseScore(score as string | object))
  return arrangement.strokes.map((each) => each.id)
}

describe('a session in a file and in the account, in the desktop app', () => {
  const PLACE = '/music/Rain study.ambient'
  const OTHER = '/music/Rain, longer.ambient'

  /** The desktop app, signed in: a disk, and the account reached through its shell. */
  function desktop(options: Setup = {}) {
    const account = fakeServer()
    const disk = fakeDisk()
    const page = setup({ server: account.server, files: disk.files, account: OWNER, menu: true, ...options })
    return { account, disk, page }
  }

  /** On a file and in the account, with one stroke: where most of these start. */
  async function kept(options: Setup = {}) {
    const all = desktop(options)
    await settle()
    act(() => all.page.arrangement.commit([stroke('a')], 'Paint'))
    all.disk.pick(PLACE)
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(all.page.sessions.current?.file).toBe(PLACE))
    fireEvent.click(line('session-account-save'))
    await waitFor(() => expect(all.page.sessions.current?.id).toBe(1))
    return all
  }

  /** The same session saved from another machine: the account's copy moves on, with one more stroke. */
  async function savedElsewhere(account: ReturnType<typeof fakeServer>, ids: string[] = ['a', 'elsewhere']) {
    const other = new Arrangement()
    other.commit(ids.map((id) => stroke(id)), 'Paint')
    const theirs = account.kept.get(1)!
    return account.server.save({
      id: 1,
      revision: theirs.revision ?? undefined,
      name: theirs.name,
      ...packSession(other.serialize(), new MadeLibrary()),
    })
  }

  const strokeIds = (arrangement: Arrangement) => arrangement.strokes.map((each) => each.id)
  /** The strokes of what the file holds, and of what the account holds, by id. */
  const inFile = async (disk: ReturnType<typeof fakeDisk>, place = PLACE) =>
    strokesOf((await readSessionFile(disk.kept.get(place)!)).score)
  const inAccount = (account: ReturnType<typeof fakeServer>, id = 1) => strokesOf(account.kept.get(id)!.score)

  it('says nothing of an account until its server has answered, and keeps what it knew of one', async () => {
    const storage = memoryStorage()
    storage.setItem(
      SESSION_LINK_KEY,
      JSON.stringify({ id: 4, file: PLACE, name: 'Rain study', edited: false, revision: 2, behind: false }),
    )
    const { page } = desktop({ account: null, reachable: false, storage })
    await settle()
    expect(page.sessions.available).toBe(false)
    fireEvent.click(screen.getByTestId('session-menu'))
    expect(screen.queryByTestId('session-sign-in')).toBeNull()
    expect(screen.queryByTestId('session-account-open')).toBeNull()
    // The session is still the account's when the server is there again.
    expect(page.sessions.current).toMatchObject({ id: 4, file: PLACE, revision: 2 })
  })

  it('signs in under File, and has the account there from then on, with no cell of its own in the bar', async () => {
    const account = fakeServer({ signedIn: false })
    const disk = fakeDisk()
    const page = setup({ server: account.server, files: disk.files, menu: true })
    await settle()
    expect(screen.queryByTestId('sign-in')).toBeNull()
    const signIn = line('session-sign-in')
    expect(signIn.textContent).toBe('Sign in to ambient.town…')
    expect(screen.queryByTestId('session-account-open')).toBeNull()

    fireEvent.click(signIn)
    expect(screen.getByTestId('session-menu-panel').textContent).toContain('Sign in to ambient.town')
    expect(document.activeElement).toBe(screen.getByTestId('sign-in-email'))
    type('sign-in-email', OWNER.email)
    type('sign-in-password', PASSWORD)
    fireEvent.submit(screen.getByTestId('sign-in-form'))
    await waitFor(() => expect(page.sessions.account).toEqual(OWNER))
    expect(page.onAccountChange).toHaveBeenCalledTimes(1)

    // Back at the lines, which now have the account's.
    const lines = [...screen.getByTestId('session-menu-lines').querySelectorAll('button')].map((each) => each.textContent)
    expect(lines.slice(-3)).toEqual(['Open from account…', 'Save to account', `Sign out${OWNER.email}`])
    expect(screen.queryByTestId('session-sign-in')).toBeNull()

    fireEvent.click(screen.getByTestId('session-sign-out'))
    await waitFor(() => expect(page.sessions.account).toBeNull())
    expect(line('session-sign-in')).toBeTruthy()
  })

  it('keeps a session in the account as well as in its file, and saves both at one press from then on', async () => {
    const { account, disk, page } = await kept()
    expect(page.sessions.current).toEqual({
      id: 1,
      file: PLACE,
      name: 'Rain study',
      edited: false,
      revision: 0,
      behind: false,
      account: null,
      shared: null,
      mark: null,
    })
    // It is in the account under the file's name, with what the file has.
    expect(account.kept.get(1)?.name).toBe('Rain study')
    expect(inAccount(account)).toEqual(['a'])
    expect(await inFile(disk)).toEqual(['a'])
    const row = line('session-account-save')
    expect(row.textContent).toBe('In your accountin step')

    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    expect(screen.getByTestId('session-account-save').textContent).toBe('In your accountchanged here')
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ edited: false, revision: 1, behind: false }))
    expect(disk.state.dialogs).toEqual(['save Untitled'])
    expect(inAccount(account)).toEqual(['a', 'b'])
    expect(await inFile(disk)).toEqual(['a', 'b'])
    expect(screen.queryByTestId('session-error')).toBeNull()
  })

  it('asks a session with no file for a name, and keeps it in the account when it is saved to a file later', async () => {
    const { account, disk, page } = desktop()
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    fireEvent.click(line('session-account-save'))
    type('save-session-name', 'Rain study')
    fireEvent.submit(screen.getByTestId('save-session-form'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ id: 1, file: null, revision: 0 }))
    expect(account.kept.get(1)?.name).toBe('Rain study')

    // Saved to a file for the first time, it is the same session of the account, now on a file too.
    disk.pick(PLACE)
    fireEvent.click(line('session-save-as'))
    await waitFor(() => expect(page.sessions.current?.file).toBe(PLACE))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ id: 1, behind: false }))

    // Saved as another file from there, it leaves the account's copy with the first.
    disk.pick(OTHER)
    fireEvent.click(line('session-save-as'))
    await waitFor(() => expect(page.sessions.current?.file).toBe(OTHER))
    expect(page.sessions.current).toMatchObject({ id: null, revision: null, behind: false })
    expect(account.kept.size).toBe(1)
    expect(line('session-account-save').textContent).toBe('Save to account')
  })

  it('opens a session saved on another machine from the account', async () => {
    const { account, page } = desktop()
    const other = new Arrangement()
    other.commit([stroke('theirs')], 'Paint')
    await account.server.save({ name: 'From the laptop', ...packSession(other.serialize(), new MadeLibrary()) })
    await settle()

    fireEvent.click(line('session-account-open'))
    await waitFor(() => expect(screen.getByTestId('saved-session-open').textContent).toContain('From the laptop'))
    fireEvent.click(screen.getByTestId('saved-session-open'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ id: 1, file: null, name: 'From the laptop' }))
    expect(strokeIds(page.arrangement)).toEqual(['theirs'])
    expect(screen.getByTestId('save-state').textContent).toBe('From the laptop')
  })

  it('picks up a newer save by itself when nothing here would be lost, into the file as well', async () => {
    const { account, disk, page } = await kept()
    await savedElsewhere(account)

    let did: unknown
    await act(async () => void (did = await page.sessions.sync({ pull: true })))
    expect(did).toBe('pulled')
    expect(strokeIds(page.arrangement)).toEqual(['a', 'elsewhere'])
    expect(page.sessions.current).toEqual({
      id: 1,
      file: PLACE,
      name: 'Rain study',
      edited: false,
      revision: 1,
      behind: false,
      account: null,
      shared: null,
      mark: null,
    })
    expect(page.sessions.newer).toBeNull()
    expect(await inFile(disk)).toHaveLength(2)
    // In step now: another look finds nothing to do.
    await act(async () => void (did = await page.sessions.sync({ pull: true })))
    expect(did).toBeNull()
  })

  it('stays on its file when the file cannot be given the newer save, and Save writes it then', async () => {
    const { account, disk, page } = await kept()
    await savedElsewhere(account)
    disk.state.fails = 'The disk is full.'

    let did: unknown
    await act(async () => void (did = await page.sessions.sync({ pull: true })))
    expect(did).toBe('pulled')
    // The field has the newer save; its file does not yet, and the session says so. Nothing is asked.
    expect(page.sessions.newer).toBeNull()
    expect(strokeIds(page.arrangement)).toEqual(['a', 'elsewhere'])
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, edited: true, revision: 1 })
    expect(await inFile(disk)).toHaveLength(1)

    disk.state.fails = null
    await act(async () => void (await page.sessions.saveFile()))
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, edited: false, behind: false })
    expect(await inFile(disk)).toHaveLength(2)
    expect(inAccount(account)).toHaveLength(2)
    expect(page.sessions.newer).toBeNull()
  })

  it('asks, and opens nothing, when the session here is changed while the newer save is on its way', async () => {
    const { account, disk, page } = await kept()
    await savedElsewhere(account)
    // The person paints while the account's copy is being fetched.
    const open = account.server.open.bind(account.server)
    vi.spyOn(account.server, 'open').mockImplementationOnce(async (id) => {
      page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint')
      return open(id)
    })

    let did: unknown
    await act(async () => void (did = await page.sessions.sync({ pull: true })))
    // What was painted meanwhile is still there, and which of the two stays is the person's to say.
    expect(strokeIds(page.arrangement)).toEqual(['a', 'mine'])
    expect(did).toBe('newer')
    expect(page.sessions.newer).toMatchObject({ mine: true, theirs: { id: 1, revision: 1 } })
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, edited: true, revision: 0 })
    expect(await inFile(disk)).toEqual(['a'])
  })

  it('keeps none of the newer save’s made sounds while it asks which of the two stays', async () => {
    const { account, page } = await kept()
    // Saved from another machine, with a sound that was made there.
    const theirs = new MadeLibrary()
    theirs.saveSound(madeSound(MADE, 'Glass'))
    const other = new Arrangement()
    other.commit([stroke('a'), stroke('glass', MADE, madeSoundUrl(MADE))], 'Paint')
    await account.server.save({ id: 1, revision: 0, name: 'Rain study', ...packSession(other.serialize(), theirs) })
    const open = account.server.open.bind(account.server)
    vi.spyOn(account.server, 'open').mockImplementationOnce(async (id) => {
      page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint')
      return open(id)
    })

    let did: unknown
    await act(async () => void (did = await page.sessions.sync({ pull: true })))
    expect(did).toBe('newer')
    // Nothing of the newer save is here until the person says it stays.
    expect(page.made.snapshot.sounds).toEqual([])
  })

  it('leaves a new session started while the newer save is on its way, and asks nothing of it', async () => {
    const { account, page } = await kept()
    await savedElsewhere(account)
    const open = account.server.open.bind(account.server)
    vi.spyOn(account.server, 'open').mockImplementationOnce(async (id) => {
      page.sessions.startNew()
      page.arrangement.commit([stroke('new')], 'Paint')
      return open(id)
    })

    let did: unknown
    await act(async () => void (did = await page.sessions.sync({ pull: true })))
    expect(strokeIds(page.arrangement)).toEqual(['new'])
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.newer).toBeNull()
    expect(did).toBeNull()
  })

  describe('when the account already has a session of the file’s name', () => {
    /** A file here that was never in the account, and one of its name saved to the account from another machine. */
    async function sameName() {
      const all = desktop()
      const other = new Arrangement()
      other.commit([stroke('theirs')], 'Paint')
      await all.account.server.save({ name: 'Rain study', ...packSession(other.serialize(), new MadeLibrary()) })
      await settle()
      act(() => all.page.arrangement.commit([stroke('mine')], 'Paint'))
      all.disk.pick(PLACE)
      fireEvent.click(line('session-save'))
      await waitFor(() => expect(all.page.sessions.current?.file).toBe(PLACE))
      fireEvent.click(line('session-account-save'))
      await waitFor(() => expect(screen.getByTestId('session-newer')).toBeTruthy())
      return all
    }

    it('asks which of the two stays, and neither goes over the other before the answer', async () => {
      const { account, disk, page } = await sameName()
      expect(screen.getByTestId('session-newer').textContent).toContain('Your account has one of this name')
      expect(page.sessions.newer).toMatchObject({ mine: true, named: true, theirs: { id: 1, name: 'Rain study' } })
      // Still not the account's, and the account's is as it was.
      expect(page.sessions.current).toMatchObject({ id: null, file: PLACE, behind: false })
      expect(inAccount(account)).toEqual(['theirs'])
      expect(await inFile(disk)).toEqual(['mine'])
      expect(account.calls.filter((call) => call === 'create')).toHaveLength(1)

      // Left unanswered, a look at the account and a plain Save change nothing there.
      fireEvent.click(screen.getByText('Cancel'))
      await act(async () => void (await page.sessions.sync({ pull: true })))
      await act(async () => void (await page.sessions.saveFile()))
      expect(inAccount(account)).toEqual(['theirs'])
      expect(page.sessions.current).toMatchObject({ id: null, file: PLACE })
    })

    it('saves this one over the account’s when told to keep it, and is that session from then on', async () => {
      const { account, page } = await sameName()
      fireEvent.click(screen.getByTestId('session-newer-keep'))
      await waitFor(() => expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, revision: 1, behind: false }))
      expect(inAccount(account)).toEqual(['mine'])
      expect(account.kept.size).toBe(1)
      expect(page.sessions.newer).toBeNull()
    })

    it('opens the account’s into the field and the file when told to, and is that session from then on', async () => {
      const { account, disk, page } = await sameName()
      fireEvent.click(screen.getByTestId('session-newer-open'))
      await waitFor(() => expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, revision: 0, edited: false }))
      expect(strokeIds(page.arrangement)).toEqual(['theirs'])
      expect(await inFile(disk)).toEqual(['theirs'])
      expect(inAccount(account)).toEqual(['theirs'])
      expect(page.sessions.newer).toBeNull()
    })

    it('keeps both when the file is saved as another name first', async () => {
      const { account, disk, page } = await sameName()
      fireEvent.click(screen.getByText('Cancel'))
      disk.pick(OTHER)
      await act(async () => void (await page.sessions.saveFile({ as: true })))
      expect(page.sessions.newer).toBeNull()
      await act(async () => void (await page.sessions.saveFile({ account: true })))
      expect(page.sessions.current).toMatchObject({ id: 2, file: OTHER, name: 'Rain, longer', revision: 0 })
      expect(inAccount(account, 1)).toEqual(['theirs'])
      expect(inAccount(account, 2)).toEqual(['mine'])
    })
  })

  it('does that at the start and at sign-in, and asks instead while the app is in use', async () => {
    const first = await kept()
    await savedElsewhere(first.account)
    const storage = first.page.storage
    first.page.unmount()
    cleanup()

    // The app is opened again: the field has what was there, and the account's newer save comes by itself.
    const arrangement = new Arrangement()
    arrangement.replace(parseScore(first.page.arrangement.serialize()))
    const again = setup({
      server: first.account.server,
      files: first.disk.files,
      account: OWNER,
      menu: true,
      storage,
      arrangement,
    })
    await waitFor(() => expect(again.sessions.current?.revision).toBe(1))
    expect(strokeIds(arrangement)).toEqual(['a', 'elsewhere'])
    expect(screen.queryByTestId('session-newer')).toBeNull()

    // Saved elsewhere once more while the app is open: a look asks, and opens nothing.
    await savedElsewhere(first.account, ['a', 'elsewhere', 'later'])
    let did: unknown
    await act(async () => void (did = await again.sessions.sync()))
    expect(did).toBe('newer')
    expect(strokeIds(arrangement)).toEqual(['a', 'elsewhere'])
    expect(again.sessions.newer).toMatchObject({ mine: false, theirs: { id: 1, revision: 2 } })
    const panel = screen.getByTestId('session-newer')
    expect(panel.textContent).toContain('A newer save is in your account')
    expect(panel.textContent).toContain('Nothing here has changed since')
    expect(screen.queryByTestId('session-newer-keep')).toBeNull()

    fireEvent.click(screen.getByTestId('session-newer-open'))
    await waitFor(() => expect(strokeIds(arrangement)).toEqual(['a', 'elsewhere', 'later']))
    await waitFor(() => expect(again.sessions.current).toMatchObject({ revision: 2, edited: false, file: PLACE }))
    expect(screen.queryByTestId('session-newer')).toBeNull()
  })

  it('asks which stays when both have changed, and Keep mine saves this one over the other', async () => {
    const { account, disk, page } = await kept()
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    await savedElsewhere(account)

    let did: unknown
    await act(async () => void (did = await page.sessions.sync({ pull: true })))
    expect(did).toBe('newer')
    // Nothing was opened: the changes here are still here.
    expect(strokeIds(page.arrangement)).toEqual(['a', 'mine'])
    expect(page.sessions.newer).toMatchObject({ mine: true })
    expect(screen.getByTestId('session-newer').textContent).toContain('The one here has changes that save does not have')

    fireEvent.click(screen.getByTestId('session-newer-keep'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ revision: 2, edited: false, behind: false }))
    expect(page.sessions.newer).toBeNull()
    expect(screen.queryByTestId('session-newer')).toBeNull()
    expect(inAccount(account)).toEqual(['a', 'mine'])
    expect(await inFile(disk)).toEqual(['a', 'mine'])
  })

  it('opens theirs over the changes here when that is what is picked', async () => {
    const { account, disk, page } = await kept()
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    await savedElsewhere(account)
    await act(async () => void (await page.sessions.sync()))

    fireEvent.click(screen.getByTestId('session-newer-open'))
    await waitFor(() => expect(strokeIds(page.arrangement)).toEqual(['a', 'elsewhere']))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ revision: 1, edited: false, file: PLACE }))
    expect(await inFile(disk)).toEqual(['a', 'elsewhere'])
    // The account's copy is as the other machine left it.
    expect(account.kept.get(1)?.revision).toBe(1)
  })

  it('writes the file and asks, when Save meets a newer save it had not heard of', async () => {
    const { account, disk, page } = await kept()
    await savedElsewhere(account)
    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))

    fireEvent.click(line('session-save'))
    await waitFor(() => expect(screen.getByTestId('session-newer')).toBeTruthy())
    // The file has the save; the account still has the other machine's, and is marked as behind.
    expect(await inFile(disk)).toEqual(['a', 'mine'])
    expect(inAccount(account)).toEqual(['a', 'elsewhere'])
    expect(page.sessions.current).toMatchObject({ edited: false, revision: 0, behind: true })
    expect(page.sessions.newer).toMatchObject({ mine: true, theirs: { revision: 1 } })
    expect(screen.queryByTestId('session-error')).toBeNull()
  })

  it('saves to the file when the account cannot be reached, says so, and gives the account the save later', async () => {
    const { account, disk, page } = await kept()
    account.state.down = true
    act(() => page.arrangement.commit([stroke('a'), stroke('offline')], 'Paint'))

    fireEvent.click(line('session-save'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ edited: false, behind: true }))
    expect(await inFile(disk)).toHaveLength(2)
    expect(inAccount(account)).toHaveLength(1)
    expect(screen.getByTestId('session-error').textContent).toBe(
      'Saved to its file. The account could not be reached: your account gets it at the next save.',
    )
    expect(line('session-account-save').textContent).toBe('In your accountwaiting')
    expect(screen.getByTestId('save-state').getAttribute('title')).toContain('Your account does not have the last save yet')

    // Still down: a look changes nothing. Up again: the account is given what the file has.
    let did: unknown
    await act(async () => void (did = await page.sessions.sync()))
    expect(did).toBeNull()
    account.state.down = false
    await act(async () => void (did = await page.sessions.sync()))
    expect(did).toBe('pushed')
    expect(page.sessions.current).toMatchObject({ revision: 1, behind: false, edited: false })
    expect(inAccount(account)).toHaveLength(2)
  })

  it('saves to the file when the sign-in was ended somewhere else, and says to sign in again', async () => {
    const { account, disk, page } = await kept()
    account.state.signedIn = false
    act(() => page.arrangement.commit([stroke('a'), stroke('ended')], 'Paint'))

    fireEvent.click(line('session-save'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ edited: false, behind: true }))
    expect(await inFile(disk)).toHaveLength(2)
    expect(inAccount(account)).toHaveLength(1)
    expect(screen.getByTestId('session-error').textContent).toBe(
      'Saved to its file. Sign in again to save it to your account too.',
    )
    // Signed out here, as the server has it: the cell offers the sign-in, not the account's lines.
    expect(page.sessions.account).toBeNull()
    expect(line('session-sign-in')).toBeTruthy()
    expect(screen.queryByTestId('session-account-save')).toBeNull()

    // Signed in again, the account is given what the file has, without another Save.
    await act(async () => void (await page.sessions.signIn(OWNER.email, PASSWORD)))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ revision: 1, behind: false }))
    expect(inAccount(account)).toHaveLength(2)
  })

  it('gives the account at the next Save a first save it could not be given', async () => {
    const { account, disk, page } = desktop()
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(page.sessions.current?.file).toBe(PLACE))

    // Save to account, with the account out of reach: the file has it, and the account is owed it.
    account.state.down = true
    fireEvent.click(line('session-account-save'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ id: null, behind: true }))
    expect(screen.getByTestId('session-error').textContent).toBe(
      'Saved to its file. The account could not be reached: your account gets it at the next save.',
    )
    expect(account.kept.size).toBe(0)

    // As the line said: the next Save, of the file, goes to the account too.
    account.state.down = false
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ id: 1, behind: false, edited: false }))
    expect(inAccount(account)).toEqual(['a', 'b'])
    expect(await inFile(disk)).toEqual(['a', 'b'])
  })

  it('does not owe the account a save once the session is saved as another file', async () => {
    const { account, disk, page } = desktop()
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(page.sessions.current?.file).toBe(PLACE))
    account.state.down = true
    fireEvent.click(line('session-account-save'))
    await waitFor(() => expect(page.sessions.current?.behind).toBe(true))

    account.state.down = false
    disk.pick(OTHER)
    await act(async () => void (await page.sessions.saveFile({ as: true })))
    expect(page.sessions.current).toMatchObject({ id: null, file: OTHER, behind: false })
    expect(account.kept.size).toBe(0)
  })

  it('drops the question about a newer save when the app is signed out', async () => {
    const { account, page } = await kept()
    await savedElsewhere(account)
    act(() => page.arrangement.commit([stroke('a'), stroke('here')], 'Paint'))
    await act(async () => void (await page.sessions.sync()))
    expect(page.sessions.newer).not.toBeNull()

    // Signed out while the panel asks: by the person, or by a sign-in the server has ended.
    await act(async () => void (await page.sessions.signOut()))
    await waitFor(() => expect(page.sessions.account).toBeNull())
    expect(page.sessions.newer).toBeNull()
    expect(screen.queryByTestId('session-newer')).toBeNull()
  })

  it('saves to the file alone once signed out, and to both again after signing in', async () => {
    const { account, disk, page } = await kept()
    fireEvent.click(line('session-sign-out'))
    await waitFor(() => expect(page.sessions.account).toBeNull())
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ edited: false, id: 1 }))
    expect(await inFile(disk)).toHaveLength(2)
    expect(inAccount(account)).toHaveLength(1)
    // The account lacks that save: the link says so, and signing in again gives it.
    expect(page.sessions.current?.behind).toBe(true)

    await act(async () => void (await page.sessions.signIn(OWNER.email, PASSWORD)))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ behind: false, revision: 1 }))
    expect(inAccount(account)).toHaveLength(2)
  })

  it('says what each line of the account does, and leaves no control without a text', async () => {
    const said = (testId: string) => shown(testId).getAttribute('data-lm-info') ?? ''
    const missing = () => undescribedControls(document.body).filter((name) => name !== '[data-testid="elsewhere"]')
    const { account, page } = await kept()
    expect(said('session-account-open')).toMatch(/^Lists the sessions saved to your account/)
    expect(said('session-account-save')).toContain('Save writes its file and the account together')
    expect(said('session-sign-out')).toContain(`Signs ${OWNER.email} out of ambient.town`)
    expect(said('session-save')).toContain('and saves it to your account with the same press')
    expect(said('save-state')).toContain('Your account has the same save.')
    expect(missing()).toEqual([])

    act(() => page.arrangement.commit([stroke('a'), stroke('mine')], 'Paint'))
    await savedElsewhere(account)
    await act(async () => void (await page.sessions.sync()))
    expect(screen.getByTestId('session-newer')).toBeTruthy()
    expect(screen.getByTestId('session-newer-open').getAttribute('data-lm-info')).toContain('are lost')
    expect(screen.getByTestId('session-newer-keep').getAttribute('data-lm-info')).toContain('over the account')
    expect(missing()).toEqual([])
  })
})

describe('sounds that are audio files, in the account', () => {
  const PLACE = '/music/Rain study.ambient'
  const LOCAL = -1
  const LIBRARY = 7
  const MP3 = Uint8Array.from([0x49, 0x44, 0x33, 64, 128, 32])
  const WAV = new Uint8Array(encodeWav(tone(0.25, -0.5, 0.125), { bitDepth: 32 }))
  const mp3Audio = Float32Array.from([0x49, 0x44, 0x33, 64, 128, 32].map((byte) => byte / 256))
  const kick = (): SampleRegion => ({
    ...createSampleRegion({ sampleId: LOCAL, name: 'drums/kick.mp3', url: 'blob:kick', startSec: 1, sourceDurationSec: 2 }),
    id: 'kick',
  })
  const at = { 'blob:kick': { bytes: MP3, type: 'audio/mpeg' }, '/rain.wav': { bytes: WAV, type: 'audio/x-wav' } }
  /** A browser with the folder open and the server's library at hand. */
  const withBoth = () => fakeSoundFiles({ at, listed: { [LOCAL]: { name: 'drums/kick.mp3', url: 'blob:kick' } } })

  /** One machine paints with a Local and a Library sound and saves the session to the account. */
  async function savedWithBoth(account = fakeServer()) {
    const writer = setup({ server: account.server, account: OWNER, soundFiles: withBoth().host })
    act(() => writer.arrangement.commit([kick(), stroke('rain'), stroke('rain-2')], 'Paint'))
    await act(async () => void (await writer.sessions.save('Rain study')))
    return { account, writer, uids: { kick: await soundFileUid(MP3), rain: await soundFileUid(WAV) } }
  }

  it('go to the account as they are with the session that uses them, once', async () => {
    const { account, writer, uids } = await savedWithBoth()

    expect(account.calls.filter((call) => call.startsWith('upload'))).toEqual([
      `upload file ${uids.kick}`,
      `upload file ${uids.rain}`,
    ])
    // The bytes that were read: the MP3 is still an MP3 there.
    expect(account.soundFiles.get(uids.kick)).toEqual(MP3)
    expect(account.soundFiles.get(uids.rain)).toEqual(WAV)
    // What a session file says of them, the saved session says too.
    expect(account.kept.get(1)?.files).toEqual([
      { sampleId: LOCAL, uid: uids.kick, name: 'drums/kick.mp3', type: 'audio/mpeg', file: `audio/files/${uids.kick}.mp3` },
      { sampleId: LIBRARY, uid: uids.rain, name: 'Rain', type: 'audio/x-wav', file: `audio/files/${uids.rain}.wav` },
    ])
    // The audio was there before the session that names it.
    expect(account.calls.indexOf(`upload file ${uids.rain}`)).toBeLessThan(account.calls.indexOf('create'))

    account.calls.length = 0
    act(() => writer.arrangement.commit([...writer.arrangement.strokes, stroke('rain-3')], 'Paint'))
    await act(async () => void (await writer.sessions.save()))
    expect(account.calls).toEqual(['files', 'update 1'])
    expect(account.kept.get(1)?.files).toHaveLength(2)
  })

  it('come with the session into an app that has neither the folder nor the library', async () => {
    const { account, writer, uids } = await savedWithBoth()
    writer.unmount()
    cleanup()

    const mine = memoryTakeShelf([{ number: 1, audio: tone(0.9) }], 'mine')
    const elsewhere = fakeSoundFiles()
    const page = setup({ server: account.server, account: OWNER, takes: mine.shelf, soundFiles: elsewhere.host, menu: true })
    await settle()
    account.calls.length = 0
    const opened = await act(async () => page.sessions.open(1))

    expect(account.calls).toEqual(['open 1', `fetch file ${uids.kick}`, `fetch file ${uids.rain}`])
    expect(elsewhere.fetched).toEqual([])
    // Kept here as takes, as the files of a session file are.
    const [kickTake, rainTake] = [takeSampleId(2), takeSampleId(3)]
    expect(mine.summaries.get(kickTake)).toMatchObject({ name: 'drums/kick.mp3', uid: uids.kick })
    expect(mine.audio.get(kickTake)?.channels[0]).toEqual(mp3Audio)
    expect(mine.audio.get(rainTake)?.channels[0]).toEqual(Float32Array.from([0.25, -0.5, 0.125]))
    expect(page.arrangement.strokes.map((entry) => [entry.id, entry.sampleId, entry.url])).toEqual([
      ['kick', kickTake, takeUrl(kickTake)],
      ['rain', rainTake, takeUrl(rainTake)],
      ['rain-2', rainTake, takeUrl(rainTake)],
    ])
    expect(opened).not.toHaveProperty('note')
    expect(page.sessions.note).toBeNull()
    expect(page.sessions.unsaved).toBe(false)

    // Saved from here they go as the takes they have become, under the uids they came with.
    account.calls.length = 0
    act(() => page.arrangement.commit([...page.arrangement.strokes, stroke('later', kickTake, takeUrl(kickTake))], 'Paint'))
    await act(async () => void (await page.sessions.save()))
    expect(account.calls).toEqual(['takes', `upload ${uids.kick}`, `upload ${uids.rain}`, 'update 1'])
    expect(account.kept.get(1)?.files).toEqual([])
    expect(account.kept.get(1)?.takes).toMatchObject([{ uid: uids.kick }, { uid: uids.rain }])
  })

  it('leave a Library sound the page itself lists as the Library sound it is', async () => {
    const { account, writer, uids } = await savedWithBoth()
    writer.unmount()
    cleanup()

    // The Rails app in another browser: the same library, and no folder open.
    const mine = memoryTakeShelf([], 'mine')
    const hosted = fakeSoundFiles({ at, listed: { [LIBRARY]: { name: 'Rain', url: '/rain.wav' } } })
    const page = setup({ server: account.server, account: OWNER, takes: mine.shelf, soundFiles: hosted.host })
    await settle()
    account.calls.length = 0
    await act(async () => void (await page.sessions.open(1)))

    expect(account.calls).toEqual(['open 1', `fetch file ${uids.kick}`])
    const kickTake = takeSampleId(1)
    expect(page.arrangement.strokes.map((entry) => [entry.id, entry.sampleId, entry.url])).toEqual([
      ['kick', kickTake, takeUrl(kickTake)],
      ['rain', LIBRARY, '/rain.wav'],
      ['rain-2', LIBRARY, '/rain.wav'],
    ])
    expect(mine.summaries.size).toBe(1)
  })

  it('say which of them is silent where the session is opened, and why, and stay in the account at the next save', async () => {
    const { account, writer, uids } = await savedWithBoth()
    writer.unmount()
    cleanup()

    const page = setup({
      server: account.server,
      account: OWNER,
      soundFiles: fakeSoundFiles({ undecodable: [MP3] }).host,
    })
    await settle()
    const opened = await act(async () => page.sessions.open(1))
    const said = '“drums/kick.mp3” is silent here: Unable to decode audio data.'
    expect(opened.note).toBe(said)
    // Where New, Open and Save are cells of their own, the panel hangs under Open.
    expect(silentSounds()).toEqual(['“drums/kick.mp3” Unable to decode audio data.'])
    expect(silentLine()).toBe('Silent here: “drums/kick.mp3”')
    // The sound is still the session's, with nothing here to play it.
    expect(page.arrangement.strokes.map((entry) => [entry.id, entry.sampleId])).toEqual([
      ['kick', LOCAL],
      ['rain', takeSampleId(1)],
      ['rain-2', takeSampleId(1)],
    ])

    // A save the account refuses leaves the line where it is.
    act(() => page.arrangement.commit([...page.arrangement.strokes, stroke('later', takeSampleId(1), takeUrl(takeSampleId(1)))], 'Paint'))
    account.state.down = true
    await refusal(() => page.sessions.save())
    expect(page.sessions.note).toBe(said)
    account.state.down = false

    // Saved from here, the account keeps the file it has for it: a machine that can read it plays it. The
    // panel shuts with the save, and the list of the account's sessions does not show under Open on the way.
    expect(screen.getByTestId('session-silent')).toBeTruthy()
    const listFlashed = await everShown('saved-sessions', () => act(async () => void (await page.sessions.save())))
    expect(page.sessions.note).toBeNull()
    expect(screen.queryByTestId('session-silent')).toBeNull()
    expect(listFlashed).toBe(false)
    expect(account.kept.get(1)?.files).toEqual([
      { sampleId: LOCAL, uid: uids.kick, name: 'drums/kick.mp3', type: 'audio/mpeg', file: `audio/files/${uids.kick}.mp3` },
    ])
    expect(account.soundFiles.get(uids.kick)).toEqual(MP3)
  })

  it('say so in the panel when the session is opened from the list of the account’s, in that list’s place', async () => {
    const { account, writer } = await savedWithBoth()
    writer.unmount()
    cleanup()

    setup({ server: account.server, account: OWNER, soundFiles: fakeSoundFiles({ undecodable: [MP3] }).host })
    await settle()
    fireEvent.click(screen.getByTestId('session-open'))
    await waitFor(() => expect(screen.getByTestId('saved-session-open').textContent).toContain('Rain study'))
    fireEvent.click(screen.getByTestId('saved-session-open'))
    await waitFor(() => expect(silentSounds()).toEqual(['“drums/kick.mp3” Unable to decode audio data.']))
    await settle()
    // The list has gone and the panel has not gone with it.
    expect(screen.queryByTestId('saved-sessions')).toBeNull()
    expect(screen.getByTestId('session-silent')).toBeTruthy()
    // A press on Open, which it hangs under, shuts it; the next one is Open again.
    fireEvent.click(screen.getByTestId('session-open'))
    expect(screen.queryByTestId('session-silent')).toBeNull()
    expect(silentLine()).toBe('Silent here: “drums/kick.mp3”')
    fireEvent.click(screen.getByTestId('session-open'))
    await waitFor(() => expect(screen.getByTestId('saved-sessions')).toBeTruthy())
  })

  it('say that a file the account no longer has is not with the session', async () => {
    const { account, writer, uids } = await savedWithBoth()
    writer.unmount()
    cleanup()
    account.soundFiles.delete(uids.kick)

    const page = setup({ server: account.server, account: OWNER })
    await settle()
    const opened = await act(async () => page.sessions.open(1))
    expect(opened.note).toBe('“drums/kick.mp3” is silent here: Its audio is not with the session.')
    expect(page.arrangement.strokes).toHaveLength(3)
  })

  it('are left out, and the session saved all the same, on a server that keeps no audio files', async () => {
    const account = fakeServer()
    account.state.keepsSoundFiles = false
    await savedWithBoth(account)

    expect(account.calls.filter((call) => call.startsWith('upload'))).toEqual([])
    expect(account.kept.get(1)?.files).toEqual([])
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['kick', 'rain', 'rain-2'])
    expect(screen.queryByTestId('session-error')).toBeNull()
  })

  it('leave the session unsaved, and say why, when a file cannot be uploaded', async () => {
    const account = fakeServer()
    const upload = vi.spyOn(account.server, 'uploadSoundFile').mockRejectedValue(new ServerError('Audio must be smaller than 200MB', 422))
    const page = setup({ server: account.server, account: OWNER, soundFiles: withBoth().host })
    act(() => page.arrangement.commit([kick()], 'Paint'))

    const failure = await refusal(() => page.sessions.save('Rain study'))
    expect(failure.message).toBe('Audio must be smaller than 200MB')
    expect(upload).toHaveBeenCalledTimes(1)
    expect(account.kept.size).toBe(0)
    expect(page.sessions.current).toBeNull()
  })

  describe('in the desktop app, on a file as well', () => {
    it('go to the file and to the account at one Save, each read once', async () => {
      const account = fakeServer()
      const disk = fakeDisk()
      const sounds = withBoth()
      const page = setup({ server: account.server, files: disk.files, account: OWNER, menu: true, soundFiles: sounds.host })
      await settle()
      act(() => page.arrangement.commit([kick(), stroke('rain')], 'Paint'))
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.saveFile({ account: true })))

      const uids = { kick: await soundFileUid(MP3), rain: await soundFileUid(WAV) }
      expect(sounds.fetched).toEqual(['blob:kick', '/rain.wav'])
      expect((await readSessionFile(disk.kept.get(PLACE)!)).files).toMatchObject([{ uid: uids.kick }, { uid: uids.rain }])
      expect(account.kept.get(1)?.files).toMatchObject([{ uid: uids.kick }, { uid: uids.rain }])
      expect(account.soundFiles.get(uids.kick)).toEqual(MP3)
    })

    /** On a file and in the account, then a Local MP3 painted and saved while the account is out of reach. */
    async function savedWhileAway() {
      const account = fakeServer()
      const disk = fakeDisk()
      const storage = memoryStorage()
      const first = setup({
        server: account.server,
        files: disk.files,
        account: OWNER,
        menu: true,
        storage,
        soundFiles: withBoth().host,
      })
      await settle()
      act(() => first.arrangement.commit([stroke('a', takeSampleId(9), takeUrl(takeSampleId(9)))], 'Paint'))
      disk.pick(PLACE)
      await act(async () => void (await first.sessions.saveFile({ account: true })))
      account.state.down = true
      act(() => first.arrangement.commit([...first.arrangement.strokes, kick()], 'Paint'))
      await act(async () => void (await first.sessions.saveFile()))
      expect(first.sessions.current).toMatchObject({ id: 1, file: PLACE, behind: true, edited: false })
      expect(account.soundFiles.size).toBe(0)
      first.unmount()
      cleanup()
      account.state.down = false
      // The app as it is opened again: the same session, and the folder not open.
      const again = (options: Setup = {}) =>
        setup({
          server: account.server,
          files: disk.files,
          account: OWNER,
          menu: true,
          storage,
          arrangement: first.arrangement,
          soundFiles: fakeSoundFiles().host,
          ...options,
        })
      const entry = async () => {
        const uid = await soundFileUid(MP3)
        return { sampleId: LOCAL, uid, name: 'drums/kick.mp3', type: 'audio/mpeg', file: `audio/files/${uid}.mp3` }
      }
      return { account, disk, again, entry }
    }

    it('reach the account from the session’s file when the save it missed is given after a restart, the folder closed', async () => {
      const { account, again, entry } = await savedWhileAway()
      const page = again()
      // At the start the app looks at the account and gives it the save the file has.
      await waitFor(() => expect(page.sessions.current).toMatchObject({ behind: false, revision: 1 }))
      expect(account.kept.get(1)?.files).toEqual([await entry()])
      expect(account.soundFiles.get((await entry()).uid)).toEqual(MP3)
      expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'kick'])
    })

    it('reach the account from the session’s file when it is saved to the account alone, the folder closed', async () => {
      const { account, again, entry } = await savedWhileAway()
      account.state.down = true
      const page = again()
      await settle()
      account.state.down = false
      // As an agent's save_session does it: to the account, with the file left as it is.
      await act(async () => void (await page.sessions.save()))
      expect(account.kept.get(1)?.files).toEqual([await entry()])
      expect(account.soundFiles.get((await entry()).uid)).toEqual(MP3)
    })

    it('write the file with the audio the account sent for a sound that cannot be read here, when a newer save is picked up', async () => {
      const account = fakeServer()
      const disk = fakeDisk()
      // This machine cannot decode the MP3.
      const page = setup({
        server: account.server,
        files: disk.files,
        account: OWNER,
        menu: true,
        soundFiles: fakeSoundFiles({ undecodable: [MP3] }).host,
      })
      await settle()
      act(() => page.arrangement.commit([stroke('a', takeSampleId(9), takeUrl(takeSampleId(9)))], 'Paint'))
      disk.pick(PLACE)
      await act(async () => void (await page.sessions.saveFile({ account: true })))
      expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE })

      // Saved from another machine with a Local MP3 in it.
      const other = new Arrangement()
      other.commit([kick()], 'Paint')
      const uid = await soundFileUid(MP3)
      await account.server.uploadSoundFile(uid, new Blob([MP3], { type: 'audio/mpeg' }))
      await account.server.save({
        id: 1,
        revision: account.kept.get(1)!.revision ?? undefined,
        name: 'Rain study',
        ...packSession(other.serialize(), new MadeLibrary()),
        files: [{ sampleId: LOCAL, uid, name: 'drums/kick.mp3', type: 'audio/mpeg', file: `audio/files/${uid}.mp3` }],
      })

      expect(await act(async () => page.sessions.sync({ pull: true }))).toBe('pulled')
      await waitFor(() => expect(page.sessions.current?.edited).toBe(false))
      expect(page.sessions.note).toBe('“drums/kick.mp3” is silent here: Unable to decode audio data.')
      const entries = await unzip(disk.kept.get(PLACE)!)
      expect(entries.get(`audio/files/${uid}.mp3`)).toEqual(MP3)
    })
  })
})

describe('a newer save, in the Rails app', () => {
  it('asks under Save when a save is refused, and Keep mine saves over the other', async () => {
    const account = fakeServer()
    const page = setup({ server: account.server, account: OWNER })
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    fireEvent.click(line('session-save'))
    type('save-session-name', 'Rain study')
    fireEvent.submit(screen.getByTestId('save-session-form'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ id: 1, revision: 0 }))

    // Saved from the desktop app meanwhile.
    const other = new Arrangement()
    other.commit([stroke('a'), stroke('desktop')], 'Paint')
    await account.server.save({ id: 1, revision: 0, name: 'Rain study', ...packSession(other.serialize(), new MadeLibrary()) })

    act(() => page.arrangement.commit([stroke('a'), stroke('browser')], 'Paint'))
    fireEvent.click(line('session-save'))
    await waitFor(() => expect(screen.getByTestId('session-newer')).toBeTruthy())
    expect(screen.getByTestId('session-save-panel').contains(screen.getByTestId('session-newer'))).toBe(true)
    expect(page.sessions.current).toMatchObject({ edited: true, revision: 0 })
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'desktop'])
    // The panel is where it is asked: no line beside it says the same and stays once it is answered.
    expect(screen.queryByTestId('session-error')).toBeNull()

    fireEvent.click(screen.getByTestId('session-newer-keep'))
    await waitFor(() => expect(page.sessions.current).toMatchObject({ edited: false, revision: 2 }))
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'browser'])
    expect(screen.queryByTestId('session-newer')).toBeNull()
    expect(screen.queryByTestId('session-error')).toBeNull()
  })
})

describe('the info view, with files', () => {
  const said = (testId: string) => shown(testId).getAttribute('data-lm-info') ?? ''
  const missing = () =>
    undescribedControls(document.body).filter((name) => name !== '[data-testid="elsewhere"]')

  it('says in the desktop app what Open, Save and the name do, before and after the session has a file', async () => {
    const disk = fakeDisk()
    const page = setup({ files: disk.files })
    expect(missing()).toEqual([])
    expect(said('session-open')).toMatch(/^Opens a session from a file/)
    expect(said('session-save')).toMatch(/^Asks where, and writes the session to a file there/)
    expect(said('save-state')).toMatch(/It is in no file yet/)

    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick('/music/Rain study.ambient')
    await act(async () => void (await page.sessions.saveFile()))
    expect(missing()).toEqual([])
    expect(said('session-save')).toMatch(/^Writes what is on the field over “Rain study” on disk/)
    expect(said('save-state')).toMatch(/^“Rain study” is saved to its file/)
    expect(said('save-state')).toMatch(/saves it as another file/)
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    expect(said('save-state')).toMatch(/^“Rain study” has changed since it was saved to its file/)

    fireEvent.click(line('session-open'))
    expect(missing()).toEqual([])
    expect(said('open-file-confirm')).toMatch(/^Shows the files to pick from/)
  })

  it('says in a browser that a file is a copy to keep, and that the account has file rows of its own', async () => {
    const disk = fakeDisk({ keepsPaths: false })
    setup({ files: disk.files })
    expect(missing()).toEqual([])
    expect(said('session-save')).toMatch(/^Writes the session to a file for you to keep/)
    cleanup()

    const { server } = fakeServer()
    setup({ server, account: OWNER, files: disk.files })
    fireEvent.click(line('session-save'))
    expect(missing()).toEqual([])
    expect(said('save-session-file')).toMatch(/It is a copy: the session stays where it is\.$/)
    fireEvent.click(screen.getByText('Cancel'))
    fireEvent.click(line('session-open'))
    await settle()
    expect(missing()).toEqual([])
    expect(said('open-session-file')).toMatch(/^Opens a session from a \.ambient file/)
  })
})

describe('another session takes the field while a save is out', () => {
  const PLACE = '/music/Rain study.ambient'
  const OTHER = '/music/Dusk.ambient'

  it('leaves a new session started meanwhile saved nowhere, and the saved one as it was saved', async () => {
    const { server, kept } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    // The person starts a new session while the request is out.
    const save = server.save.bind(server)
    vi.spyOn(server, 'save').mockImplementationOnce(async (draft) => {
      page.sessions.startNew()
      return save(draft)
    })

    await act(async () => void (await page.sessions.save('Rain study')))
    expect(strokesOf(kept.get(1)!.score)).toEqual(['a'])
    // The field is the new session: it is not the one that was just saved.
    expect(page.sessions.current).toBeNull()
    expect(readSessionLink(page.storage)).toBeNull()

    // What is painted on it does not go over the saved session at the next Save.
    act(() => page.arrangement.commit([stroke('new')], 'Paint'))
    expect((await refusal(() => page.sessions.save())).message).toBe('Give the session a name to save it under.')
    expect(strokesOf(kept.get(1)!.score)).toEqual(['a'])
  })

  it('leaves a session opened meanwhile as the one it is', async () => {
    const { server, kept } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('one')], 'Paint')
    await act(async () => void (await page.sessions.save('One')))
    page.arrangement.commit([stroke('one'), stroke('two')], 'Paint')
    await act(async () => void (await page.sessions.save('Two', { copy: true })))
    act(() => page.arrangement.commit([stroke('one'), stroke('two'), stroke('three')], 'Paint'))

    // An agent opens the other session while the save of this one is out.
    const save = server.save.bind(server)
    vi.spyOn(server, 'save').mockImplementationOnce(async (draft) => {
      await page.sessions.open(1)
      return save(draft)
    })
    await act(async () => void (await page.sessions.save()))
    expect(strokesOf(kept.get(2)!.score)).toEqual(['one', 'two', 'three'])
    expect(page.arrangement.strokes.map((each) => each.id)).toEqual(['one'])
    expect(page.sessions.current).toMatchObject({ id: 1, name: 'One', edited: false })
  })

  it('leaves a file opened meanwhile on its own file, and out of the account', async () => {
    const account = fakeServer()
    const disk = fakeDisk()
    const page = setup({ server: account.server, files: disk.files, account: OWNER, menu: true })
    await settle()
    // Another session, in a file of its own.
    act(() => page.arrangement.commit([stroke('dusk')], 'Paint'))
    disk.pick(OTHER)
    await act(async () => void (await page.sessions.saveFile()))
    // The one this is about: on a file and in the account.
    act(() => page.sessions.startNew())
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile({ account: true })))
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE })
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    // The other file is opened while the account is being given this save.
    const save = account.server.save.bind(account.server)
    vi.spyOn(account.server, 'save').mockImplementationOnce(async (draft) => {
      await page.sessions.openFile(OTHER)
      return save(draft)
    })
    await act(async () => void (await page.sessions.saveFile()))
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'b'])
    expect(page.arrangement.strokes.map((each) => each.id)).toEqual(['dusk'])
    expect(page.sessions.current).toMatchObject({ id: null, file: OTHER, name: 'Dusk', edited: false })
  })

  it('leaves a new session started while a newer save is written to the file on no file', async () => {
    const account = fakeServer()
    const disk = fakeDisk()
    const page = setup({ server: account.server, files: disk.files, account: OWNER, menu: true })
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile({ account: true })))
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, edited: false })
    // Saved from another machine meanwhile.
    const other = new Arrangement()
    other.commit([stroke('a'), stroke('elsewhere')], 'Paint')
    await account.server.save({ id: 1, revision: 0, name: 'Rain study', ...packSession(other.serialize(), new MadeLibrary()) })

    // The newer save is opened by itself, and a new session is started while its file is being written.
    const write = disk.files.save.bind(disk.files)
    vi.spyOn(disk.files, 'save').mockImplementationOnce(async (request) => {
      page.sessions.startNew()
      return write(request)
    })
    await act(async () => void (await page.sessions.sync({ pull: true })))
    expect(strokesOf((await readSessionFile(disk.kept.get(PLACE)!)).score)).toEqual(['a', 'elsewhere'])
    expect(page.arrangement.strokes).toEqual([])
    expect(page.sessions.current).toBeNull()
  })

  it('writes nothing over the saved session when a new one is started before the save has read the field', async () => {
    const { server, kept } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await page.sessions.save('Rain study')))
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    // The person starts a new session while a plug-in is still handing over what it holds.
    page.beforeSave.mockImplementationOnce(async () => page.sessions.startNew())
    let said: unknown = null
    await act(async () => void (await page.sessions.save().catch((error: unknown) => (said = error))))
    // The new session, which is empty, did not go over the saved one.
    expect(strokesOf(kept.get(1)!.score)).toEqual(['a'])
    expect(page.sessions.current).toBeNull()
    expect(said).toMatchObject({ message: 'The session was not saved: another took its place on the field first.' })
  })

  it('writes nothing over a session’s file when a new one is started before the save has read the field', async () => {
    const disk = fakeDisk()
    const page = setup({ files: disk.files, menu: true })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile()))
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    page.beforeSave.mockImplementationOnce(async () => page.sessions.startNew())
    let said: unknown = null
    await act(async () => void (await page.sessions.saveFile().catch((error: unknown) => (said = error))))
    expect(strokesOf((await readSessionFile(disk.kept.get(PLACE)!)).score)).toEqual(['a'])
    // The new session is on no file: the next Save does not go over that one either.
    expect(page.sessions.current).toBeNull()
    expect(said).toMatchObject({ message: 'The session was not saved: another took its place on the field first.' })
  })
})

describe('another session takes the field while one is being opened', () => {
  const PLACE = '/music/Rain study.ambient'
  const NOT_OPENED = 'The session was not opened: another took its place on the field first.'

  it('leaves a new session started meanwhile on the field, when the one from the account arrives', async () => {
    const { server } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('one')], 'Paint')
    await act(async () => void (await page.sessions.save('One')))

    // The person gives up waiting, starts a new session and paints on it; then the answer comes.
    const open = server.open.bind(server)
    vi.spyOn(server, 'open').mockImplementationOnce(async (id) => {
      page.sessions.startNew()
      page.arrangement.commit([stroke('new')], 'Paint')
      return open(id)
    })
    let said: unknown = null
    await act(async () => void (await page.sessions.open(1).catch((error: unknown) => (said = error))))
    expect(page.arrangement.strokes.map((each) => each.id)).toEqual(['new'])
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.unsaved).toBe(true)
    expect(said).toMatchObject({ message: NOT_OPENED })
  })

  it('leaves a new session started meanwhile on the field, when the one from a file has been read', async () => {
    const TAKE = takeSampleId(1)
    const disk = fakeDisk()
    const theirs = memoryTakeShelf([{ number: 1, audio: tone(0.25, -0.5) }], 'theirs')
    const writer = setup({ files: disk.files, takes: theirs.shelf })
    act(() => writer.arrangement.commit([stroke('take', TAKE, takeUrl(TAKE))], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await writer.sessions.saveFile()))
    writer.unmount()
    cleanup()

    // Another app, where the file's take is taken in while the person starts a new session.
    const mine = memoryTakeShelf()
    const page = setup({ files: disk.files, takes: mine.shelf })
    const adopt = mine.shelf.adopt.bind(mine.shelf)
    vi.spyOn(mine.shelf, 'adopt').mockImplementationOnce(async (take, audio) => {
      page.sessions.startNew()
      page.arrangement.commit([stroke('new')], 'Paint')
      return adopt(take, audio)
    })
    let said: unknown = null
    await act(async () => void (await page.sessions.openFile(PLACE).catch((error: unknown) => (said = error))))
    expect(page.arrangement.strokes.map((each) => each.id)).toEqual(['new'])
    expect(page.sessions.current).toBeNull()
    expect(said).toMatchObject({ message: NOT_OPENED })
  })

  it('keeps none of the made sounds of a session from the account that is not opened', async () => {
    const account = fakeServer()
    const theirs = new MadeLibrary()
    theirs.saveSound(madeSound(MADE, 'Glass'))
    const writer = setup({ server: account.server, account: OWNER, made: theirs })
    writer.arrangement.commit([stroke('glass', MADE, madeSoundUrl(MADE))], 'Paint')
    await act(async () => void (await writer.sessions.save('Glass study')))
    writer.unmount()
    cleanup()

    // A browser that never made it, where a new session is started while this one is fetched.
    const page = setup({ server: account.server, account: OWNER })
    const open = account.server.open.bind(account.server)
    vi.spyOn(account.server, 'open').mockImplementationOnce(async (id) => {
      page.sessions.startNew()
      return open(id)
    })
    expect((await refusal(() => page.sessions.open(1))).message).toBe(NOT_OPENED)
    // Nothing on the field names its sound: the list of made sounds has no row for it.
    expect(page.made.snapshot.sounds).toEqual([])
  })

  it('keeps none of the made sounds of a session from a file that is not opened', async () => {
    const TAKE = takeSampleId(1)
    const disk = fakeDisk()
    const theirs = memoryTakeShelf([{ number: 1, audio: tone(0.25, -0.5) }], 'theirs')
    const made = new MadeLibrary()
    made.saveSound(madeSound(MADE, 'Glass'))
    const writer = setup({ files: disk.files, takes: theirs.shelf, made })
    act(() =>
      writer.arrangement.commit([stroke('take', TAKE, takeUrl(TAKE)), stroke('glass', MADE, madeSoundUrl(MADE))], 'Paint'),
    )
    disk.pick(PLACE)
    await act(async () => void (await writer.sessions.saveFile()))
    writer.unmount()
    cleanup()

    const mine = memoryTakeShelf()
    const page = setup({ files: disk.files, takes: mine.shelf })
    const adopt = mine.shelf.adopt.bind(mine.shelf)
    vi.spyOn(mine.shelf, 'adopt').mockImplementationOnce(async (take, audio) => {
      page.sessions.startNew()
      return adopt(take, audio)
    })
    expect((await refusal(() => page.sessions.openFile(PLACE))).message).toBe(NOT_OPENED)
    expect(page.made.snapshot.sounds).toEqual([])
  })
})

describe('another session takes the field while a save meets a question', () => {
  const PLACE = '/music/Rain study.ambient'
  const OTHER = '/music/Dusk.ambient'

  it('asks nothing of a new session started meanwhile, when the save meets a newer save in the account', async () => {
    const { server, kept } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await page.sessions.save('Rain study')))
    // Saved from another machine meanwhile.
    const other = new Arrangement()
    other.commit([stroke('a'), stroke('elsewhere')], 'Paint')
    await server.save({ id: 1, revision: 0, name: 'Rain study', ...packSession(other.serialize(), new MadeLibrary()) })
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    // The person starts a new session while the request is out.
    const save = server.save.bind(server)
    vi.spyOn(server, 'save').mockImplementationOnce(async (draft) => {
      page.sessions.startNew()
      return save(draft)
    })
    await refusal(() => page.sessions.save())
    expect(strokesOf(kept.get(1)!.score)).toEqual(['a', 'elsewhere'])
    // Which of the two stays is a question about a session that is not on the field: it is not asked of the new one.
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.newer).toBeNull()
  })

  it('asks nothing of a file opened meanwhile, when the account has a session of the saved file’s name', async () => {
    const account = fakeServer()
    const disk = fakeDisk()
    const page = setup({ server: account.server, files: disk.files, account: OWNER, menu: true })
    await settle()
    // One of this name is in the account already, saved from another machine.
    const other = new Arrangement()
    other.commit([stroke('theirs')], 'Paint')
    await account.server.save({ name: 'Rain study', ...packSession(other.serialize(), new MadeLibrary()) })
    // Another session, in a file of its own and in no account.
    act(() => page.arrangement.commit([stroke('dusk')], 'Paint'))
    disk.pick(OTHER)
    await act(async () => void (await page.sessions.saveFile()))
    // The one this is about: on a file, and going to the account for the first time.
    act(() => page.sessions.startNew())
    act(() => page.arrangement.commit([stroke('mine')], 'Paint'))
    disk.pick(PLACE)

    // The other file is opened while the account is asked what it has.
    const list = account.server.list.bind(account.server)
    vi.spyOn(account.server, 'list').mockImplementationOnce(async () => {
      await page.sessions.openFile(OTHER)
      return list()
    })
    await act(async () => void (await page.sessions.saveFile({ account: true })))
    expect(page.sessions.current).toMatchObject({ id: null, file: OTHER, name: 'Dusk' })
    // The account's session of that name is not this file's: nothing is asked, and "keep mine" has nothing to go over.
    expect(page.sessions.newer).toBeNull()
    await act(async () => void (await page.sessions.settle('mine')))
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['theirs'])
    expect(page.sessions.current).toMatchObject({ id: null, file: OTHER, name: 'Dusk' })
  })
})

describe('Save, pressed again before the first save has landed', () => {
  it('saves over the first save, and asks nothing about a newer save', async () => {
    const { server, kept } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await page.sessions.save('Rain study')))
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    let second: Promise<unknown> = Promise.resolve()
    const save = server.save.bind(server)
    vi.spyOn(server, 'save').mockImplementationOnce(async (draft) => {
      // Mod+S again while the request is out.
      second = page.sessions.save()
      // What the server answers with after the second press has had its turn.
      await new Promise((resolve) => setTimeout(resolve, 5))
      return save(draft)
    })
    await act(async () => {
      await page.sessions.save()
      await second
    })
    expect(page.sessions.newer).toBeNull()
    expect(screen.queryByTestId('session-newer')).toBeNull()
    expect(strokesOf(kept.get(1)!.score)).toEqual(['a', 'b'])
    expect(page.sessions.current).toMatchObject({ id: 1, edited: false })
  })

  it('saves in turn where it is pressed twice more: each save starts from what the one before left', async () => {
    const { server, kept } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await page.sessions.save('Rain study')))
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    // The revision each save says it started from, in the order the server was asked.
    const from: (number | undefined)[] = []
    const more: Promise<unknown>[] = []
    const save = server.save.bind(server)
    vi.spyOn(server, 'save').mockImplementation(async (draft) => {
      from.push(draft.revision)
      if (from.length > 1) return save(draft)
      // Mod+S twice more while the request is out.
      more.push(page.sessions.save(), page.sessions.save())
      // What the server answers with after both presses have had their turn.
      await new Promise((resolve) => setTimeout(resolve, 5))
      return save(draft)
    })
    await act(async () => {
      await page.sessions.save()
      await Promise.all(more)
    })
    expect(from).toEqual([0, 1, 2])
    expect(page.sessions.newer).toBeNull()
    expect(screen.queryByTestId('session-newer')).toBeNull()
    expect(kept.get(1)).toMatchObject({ revision: 3 })
    expect(page.sessions.current).toMatchObject({ id: 1, edited: false, revision: 3 })
  })

  it('saves nothing of a session that took the field while the second save waited its turn', async () => {
    const { server, kept } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('one')], 'Paint')
    await act(async () => void (await page.sessions.save('One')))
    page.arrangement.commit([stroke('one'), stroke('two')], 'Paint')
    await act(async () => void (await page.sessions.save('Two', { copy: true })))
    act(() => page.arrangement.commit([stroke('one'), stroke('two'), stroke('three')], 'Paint'))

    let second: Promise<unknown> = Promise.resolve()
    const save = server.save.bind(server)
    vi.spyOn(server, 'save').mockImplementationOnce(async (draft) => {
      // An agent asks for a copy of this session while the person's Save is out, and the other session is opened.
      second = page.sessions.save('Evening', { copy: true }).then(
        () => null,
        (error: unknown) => error,
      )
      await page.sessions.open(1)
      return save(draft)
    })
    let said: unknown = null
    await act(async () => {
      await page.sessions.save()
      said = await second
    })
    // The copy was asked of the session that has left: the one opened meanwhile is not saved under its name.
    expect(said).toMatchObject({ message: 'The session was not saved: another took its place on the field first.' })
    expect([...kept.values()].map((saved) => saved.name).sort()).toEqual(['One', 'Two'])
    expect(strokesOf(kept.get(2)!.score)).toEqual(['one', 'two', 'three'])
    // And it stays the session it is: its next Save goes over itself.
    expect(page.arrangement.strokes.map((each) => each.id)).toEqual(['one'])
    expect(page.sessions.current).toMatchObject({ id: 1, name: 'One', edited: false })
  })
})

describe('another session takes the field while the account is given a save it was owed', () => {
  const PLACE = '/music/Rain study.ambient'

  it('asks nothing of a new session started meanwhile, when that save meets a newer one', async () => {
    const account = fakeServer()
    const disk = fakeDisk()
    const sounds = fakeSoundFiles()
    const page = setup({ server: account.server, files: disk.files, account: OWNER, menu: true, soundFiles: sounds.host })
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile({ account: true })))
    // A save the file has and the account could not be given.
    account.state.down = true
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    await act(async () => void (await page.sessions.saveFile()))
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, edited: false, behind: true })
    account.state.down = false

    // While its sounds are read for the account, the person starts a new session and another machine saves this one.
    const fetch = sounds.host.fetch.bind(sounds.host)
    vi.spyOn(sounds.host, 'fetch').mockImplementationOnce(async (url) => {
      page.sessions.startNew()
      const other = new Arrangement()
      other.commit([stroke('a'), stroke('elsewhere')], 'Paint')
      await account.server.save({ id: 1, revision: 0, name: 'Rain study', ...packSession(other.serialize(), new MadeLibrary()) })
      return fetch(url)
    })
    await act(async () => void (await page.sessions.sync()))
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'elsewhere'])
    // Which of the two stays is a question about a session that is not on the field.
    expect(page.sessions.current).toBeNull()
    expect(page.sessions.newer).toBeNull()
    expect(screen.queryByTestId('session-newer')).toBeNull()
  })
})

describe('Save to the file, asked for again before the first save has landed', () => {
  const PLACE = '/music/Rain study.ambient'

  it('gives the account the second save over the first, and asks nothing about a newer save', async () => {
    const account = fakeServer()
    const disk = fakeDisk()
    const page = setup({ server: account.server, files: disk.files, account: OWNER, menu: true })
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile({ account: true })))
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, revision: 0 })
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    let second: Promise<unknown> = Promise.resolve()
    const save = account.server.save.bind(account.server)
    vi.spyOn(account.server, 'save').mockImplementationOnce(async (draft) => {
      // An agent's save_session_file while the person's Save is giving the account its own.
      second = page.sessions.saveFile()
      // What the server answers with after the second save has had its turn.
      await new Promise((resolve) => setTimeout(resolve, 5))
      return save(draft)
    })
    await act(async () => {
      await page.sessions.saveFile()
      await second
    })
    expect(page.sessions.newer).toBeNull()
    expect(screen.queryByTestId('session-newer')).toBeNull()
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'b'])
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, edited: false, revision: 2, behind: false })
  })

  it('gives the account each save in turn where it is asked for twice more', async () => {
    const account = fakeServer()
    const disk = fakeDisk()
    const page = setup({ server: account.server, files: disk.files, account: OWNER, menu: true })
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile({ account: true })))
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    // The revision each save says it started from, in the order the server was asked.
    const from: (number | undefined)[] = []
    const more: Promise<unknown>[] = []
    const save = account.server.save.bind(account.server)
    vi.spyOn(account.server, 'save').mockImplementation(async (draft) => {
      from.push(draft.revision)
      if (from.length > 1) return save(draft)
      // An agent's save_session_file twice while the person's Save is giving the account its own.
      more.push(page.sessions.saveFile(), page.sessions.saveFile())
      // What the server answers with after both have had their turn.
      await new Promise((resolve) => setTimeout(resolve, 5))
      return save(draft)
    })
    await act(async () => {
      await page.sessions.saveFile()
      await Promise.all(more)
    })
    expect(from).toEqual([0, 1, 2])
    expect(page.sessions.newer).toBeNull()
    expect(screen.queryByTestId('session-newer')).toBeNull()
    expect(account.kept.get(1)).toMatchObject({ revision: 3 })
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, edited: false, revision: 3, behind: false })
  })

  it('writes nothing of a session that took the field while the second save waited its turn', async () => {
    const OTHER = '/music/Dusk.ambient'
    const COPY = '/music/Rain study 2.ambient'
    const disk = fakeDisk()
    const page = setup({ files: disk.files, menu: true })
    // Another session, in a file of its own.
    act(() => page.arrangement.commit([stroke('dusk')], 'Paint'))
    disk.pick(OTHER)
    await act(async () => void (await page.sessions.saveFile()))
    // The one this is about.
    act(() => page.sessions.startNew())
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile()))
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))

    let second: Promise<unknown> = Promise.resolve()
    const write = disk.files.save.bind(disk.files)
    vi.spyOn(disk.files, 'save').mockImplementationOnce(async (request) => {
      // An agent asks for this session under another name while the person's Save is out, and the other file is opened.
      second = page.sessions.saveFile({ as: true }).then(
        () => null,
        (error: unknown) => error,
      )
      await page.sessions.openFile(OTHER)
      return write(request)
    })
    disk.pick(COPY)
    let said: unknown = null
    await act(async () => {
      await page.sessions.saveFile()
      said = await second
    })
    // Save As was asked of the session that has left: the one opened meanwhile is not written under that name.
    expect(said).toMatchObject({ message: 'The session was not saved: another took its place on the field first.' })
    expect(disk.kept.has(COPY)).toBe(false)
    expect(strokesOf((await readSessionFile(disk.kept.get(PLACE)!)).score)).toEqual(['a', 'b'])
    // And it stays on its own file.
    expect(page.sessions.current).toMatchObject({ file: OTHER, name: 'Dusk', edited: false })
  })
})

describe('Save to the file, asked for while the account is given a save it was owed', () => {
  const PLACE = '/music/Rain study.ambient'

  it('gives the account that save over the owed one, and asks nothing about a newer save', async () => {
    const account = fakeServer()
    const disk = fakeDisk()
    const page = setup({ server: account.server, files: disk.files, account: OWNER, menu: true })
    await settle()
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile({ account: true })))
    // A save the file has and the account could not be given.
    account.state.down = true
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    await act(async () => void (await page.sessions.saveFile()))
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, revision: 0, edited: false, behind: true })
    account.state.down = false

    let second: Promise<unknown> = Promise.resolve()
    const save = account.server.save.bind(account.server)
    vi.spyOn(account.server, 'save').mockImplementationOnce(async (draft) => {
      // An agent's save_session_file while a look at the account is giving it the save it was owed.
      second = page.sessions.saveFile()
      // What the server answers with after that save has had its turn.
      await new Promise((resolve) => setTimeout(resolve, 5))
      return save(draft)
    })
    let did: unknown
    await act(async () => {
      did = await page.sessions.sync()
      await second
    })
    expect(page.sessions.newer).toBeNull()
    expect(screen.queryByTestId('session-newer')).toBeNull()
    expect(did).toBe('pushed')
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'b'])
    expect(page.sessions.current).toMatchObject({ id: 1, file: PLACE, edited: false, revision: 2, behind: false })
  })
})

describe('a session the account has under one name and a file under another', () => {
  it('keeps its name in the account when its file is saved before the list of sessions was read', async () => {
    const account = fakeServer()
    const disk = fakeDisk()
    const storage = memoryStorage()
    const first = setup({ server: account.server, files: disk.files, account: OWNER, storage, menu: true })
    await settle()
    act(() => first.arrangement.commit([stroke('a')], 'Paint'))
    await act(async () => void (await first.sessions.save('Morning')))
    disk.pick('/music/Dawn.ambient')
    await act(async () => void (await first.sessions.saveFile()))
    expect(first.sessions.current).toMatchObject({ id: 1, file: '/music/Dawn.ambient', name: 'Dawn' })
    expect(account.kept.get(1)!.name).toBe('Morning')
    first.unmount()
    cleanup()

    // The app is opened again while the account cannot be reached: the list of its sessions is not read.
    account.state.down = true
    const page = setup({
      server: account.server,
      files: disk.files,
      account: OWNER,
      storage,
      arrangement: first.arrangement,
      menu: true,
    })
    await settle()
    account.state.down = false
    act(() => page.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    await act(async () => void (await page.sessions.saveFile()))
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a', 'b'])
    // The account keeps the name it has for it.
    expect(account.kept.get(1)!.name).toBe('Morning')
  })
})

describe('a piece the engine cannot play, on a saved session', () => {
  const PLACE = '/music/Rain study.ambient'

  /**
   * What the engine does with a document it cannot render, as it is built (`makePlayable` in
   * `audio/live-engine.ts`): an empty arrangement is loaded in its place, and the piece is kept as text.
   */
  const setAside = (arrangement: Arrangement) => act(() => arrangement.document.load(createArrangementScore()))

  it('lets go of the session in the account: Save does not write the empty piece over it', async () => {
    const { server, kept } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    await act(async () => void (await page.sessions.save('Rain study')))
    expect(page.sessions.current).toMatchObject({ id: 1, edited: false })

    setAside(page.arrangement)
    expect(page.arrangement.strokes).toEqual([])
    // Mod+S, as the page does it for a session of the account.
    if (page.sessions.current?.id != null) await act(async () => void (await page.sessions.save()))
    expect(strokesOf(kept.get(1)!.score)).toEqual(['a'])
    // The field is a piece that is saved nowhere, and Save asks for a name as for any such.
    expect(page.sessions.current).toBeNull()
    expect(readSessionLink(page.storage)).toBeNull()
    expect(page.sessions.unsaved).toBe(false)
    expect((await refusal(() => page.sessions.save())).message).toBe('Give the session a name to save it under.')
    expect(strokesOf(kept.get(1)!.score)).toEqual(['a'])
  })

  it('lets go of the session’s file: Save asks where, and the file stays as it was saved', async () => {
    const disk = fakeDisk()
    const page = setup({ files: disk.files })
    act(() => page.arrangement.commit([stroke('a')], 'Paint'))
    disk.pick(PLACE)
    await act(async () => void (await page.sessions.saveFile()))
    expect(page.sessions.current).toMatchObject({ file: PLACE, edited: false })

    setAside(page.arrangement)
    // Mod+S: the person shuts the dialog, if there is one.
    await act(async () => void (await page.sessions.saveFile()))
    expect(strokesOf((await readSessionFile(disk.kept.get(PLACE)!)).score)).toEqual(['a'])
    expect(disk.state.dialogs).toEqual(['save Untitled', 'save Untitled'])
    expect(page.sessions.current).toBeNull()
  })

  it('is not given to the account by itself, where the file has a save the account is owed', async () => {
    const account = fakeServer()
    const disk = fakeDisk()
    const storage = memoryStorage()
    const first = setup({ server: account.server, files: disk.files, account: OWNER, storage, menu: true })
    await settle()
    act(() => first.arrangement.commit([stroke('a')], 'Paint'))
    await act(async () => void (await first.sessions.save('Rain study')))
    disk.pick(PLACE)
    await act(async () => void (await first.sessions.saveFile()))
    // The next save reaches the file and not the account.
    act(() => first.arrangement.commit([stroke('a'), stroke('b')], 'Paint'))
    account.state.down = true
    await act(async () => void (await first.sessions.saveFile()))
    expect(first.sessions.current).toMatchObject({ id: 1, file: PLACE, behind: true, edited: false })
    first.unmount()
    cleanup()

    // The app is opened again, on the piece as the browser kept it, and its engine cannot play that piece.
    const page = setup({
      server: account.server,
      files: disk.files,
      account: OWNER,
      storage,
      arrangement: new Arrangement(parseScore(first.arrangement.serialize())),
      menu: true,
    })
    await settle()
    setAside(page.arrangement)
    // The account is back: what it is owed is given to it with nobody pressing.
    account.state.down = false
    await act(async () => void (await page.sessions.sync({ pull: true })))
    expect(strokesOf(account.kept.get(1)!.score)).toEqual(['a'])
    expect(strokesOf((await readSessionFile(disk.kept.get(PLACE)!)).score)).toEqual(['a', 'b'])
  })

  it('leaves a save that was out when it happened off the field: the session is not linked again', async () => {
    const { server, kept } = fakeServer()
    const page = setup({ server, account: OWNER })
    page.arrangement.commit([stroke('a')], 'Paint')
    // The engine is built, and sets the piece aside, while the first save is on its way.
    const save = server.save.bind(server)
    vi.spyOn(server, 'save').mockImplementationOnce(async (draft) => {
      page.arrangement.document.load(createArrangementScore())
      return save(draft)
    })
    await act(async () => void (await page.sessions.save('Rain study')))
    expect(strokesOf(kept.get(1)!.score)).toEqual(['a'])
    expect(page.sessions.current).toBeNull()
  })
})
