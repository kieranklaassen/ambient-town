// @vitest-environment jsdom
//
// The Upload panel's two destinations: the switch at its top, and the side
// that publishes the piece on the site's public place, with the header's note
// about a publish while the panel is shut and Find's command for that side.
// The two hooks are the real ones, wired the way the live page wires them,
// and the Rails app is stood in for by servers in memory that keep to the
// contract. `soundcloud-panel.test.tsx` has the SoundCloud side.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { PLACE } from '@/lib/place'
import type { RenderedFile } from '@/pages/live/export-file'
import Live from '@/pages/live/index'
import type { PaletteCommand } from '@/pages/live/palette'
import { PublishNote } from '@/pages/live/publish/publish-panel'
import type {
  NewPiece,
  PublishLimits,
  PublishServer,
  PublishUsed,
  PublishedList,
  PublishedPiece,
} from '@/pages/live/publish/server'
import { usePublish } from '@/pages/live/publish/use-publish'
import { ServerError, type Account } from '@/pages/live/saved-sessions'
import type { CoverPalette, CoverPiece } from '@/pages/live/soundcloud/cover-art'
import type { SoundcloudServer, SoundcloudStatus } from '@/pages/live/soundcloud/server'
import SoundcloudPanel, { SoundcloudNote } from '@/pages/live/soundcloud/soundcloud-panel'
import type { TextPiece } from '@/pages/live/soundcloud/track-text'
import { useSoundcloud, type Soundcloud, type UploadSite } from '@/pages/live/soundcloud/use-soundcloud'
import { switchedOffLine } from '@/pages/live/station-words'
import { DESTINATION_KEY, useDestination, type Destination } from '@/pages/live/upload-destination'
import { usePaletteCommands } from '@/pages/live/use-palette-commands'
import type { SavedSessions } from '@/pages/live/use-saved-sessions'
import { SwitchedOffContext } from '@/pages/live/use-station-notes'

import { undescribedControls } from './info-coverage'

// What the whole page is built on that jsdom cannot load: the audio workers, the engine and Inertia.
vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/take-recorder-processor?worker&url', () => ({ default: '/take-recorder-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

const MB = 1024 * 1024
const PLACE_ADDRESS = `https://ambient.town${PLACE.path}`
const PROFILE = 'https://soundcloud.com/kieran'
const CALLBACK = 'https://ambient.town/soundcloud/callback'
const SETUP = "Set SOUNDCLOUD_CLIENT_ID and SOUNDCLOUD_CLIENT_SECRET in the server's environment and restart it."
const OWNER: Account = { email: 'ada@example.com' }
const PASSWORD = 'ambient-town'
const MAIN = 'Mac app'
/** How the export panel is set, as the page says it to each side of the panel. */
const RENDERS = 'WAV, one shot, 0:32 + tail'
const PUBLISH_RENDERS = 'one shot, 0:32 + tail'
const NO_SERVER =
  'Publishing is done on ambient.town, signed in to your account. This copy of the app has no server to send a piece through.'
const NOT_YOURS = 'That piece is not one of yours.'

const LIMITS: PublishLimits = { pieces: 20, bytes: 250 * MB, pieceBytes: 60 * MB }

/** A SoundCloud account connected. */
const CONNECTED: SoundcloudStatus = {
  configured: true,
  setup: null,
  redirectUri: CALLBACK,
  draft: true,
  connection: { username: 'kieran', permalinkUrl: PROFILE, needsReconnect: false },
  upload: null,
}
/** SoundCloud set up on the server, and no account connected. */
const NOT_CONNECTED: SoundcloudStatus = { ...CONNECTED, connection: null }
/** A server with no SoundCloud credentials. */
const NOT_CONFIGURED: SoundcloudStatus = { ...CONNECTED, configured: false, setup: SETUP, connection: null }

/** A piece in D dorian with two sounds on the field, saved as "Low tide". */
const PIECE: TextPiece = {
  sessionName: 'Low tide',
  key: { root: 2, scale: 'dorian' },
  chords: ['Dm', 'G', 'Am', 'C'],
  instrument: 'Glass Keys',
  preset: null,
  sounds: [
    { name: 'Rain on glass', strokes: 2 },
    { name: 'Tape hiss', strokes: 1 },
  ],
  bars: 16,
  bpm: 120,
  passes: 2,
  seed: 7,
  date: new Date(2026, 9, 7, 6, 36),
}

const COVER: CoverPiece = {
  strokes: [
    { startSec: 4, durationSec: 8, row: 6, rows: 2, gainDb: 0, muted: false, brush: 1 },
    { startSec: 12, durationSec: 16, row: 14, rows: 4, gainDb: 0, muted: false, brush: 2 },
  ],
  chords: ['Dm', 'G', 'Am', 'C'],
  seed: 7,
}

const GRAPHITE: CoverPalette = {
  background: '#232826',
  ink: '#e2e7e4',
  brushes: ['#5fb3a6', '#5a9ac0', '#a9b060', '#6fa070', '#d0b860', '#8f9994'],
}

const WAVE = Array.from({ length: 120 }, (_, point) => (point * 7) % 101)

/** An MP3 of `size` bytes as an export leaves it, whose loudest sample is `peak`. */
function mp3(size: number, peak = 0.5): RenderedFile {
  return {
    blob: new Blob([new Uint8Array(size)], { type: 'audio/mpeg' }),
    name: 'ambient-town-2026-10-07-0636.mp3',
    durationSec: 361.2,
    peak,
    wave: WAVE,
  }
}

/** A WAV as an export leaves it. */
function wav(size: number): RenderedFile {
  return {
    blob: new Blob([new Uint8Array(size)], { type: 'audio/wav' }),
    name: 'ambient-town-2026-10-07-0630.wav',
    durationSec: 64,
    peak: 0.5,
    wave: WAVE,
  }
}

const addressOf = (uid: string): string => `${PLACE_ADDRESS}/${uid}`

/** A piece the account published before: the higher the number, the later. Each is 10 MB and 4:10 long. */
function earlier(number: number): PublishedPiece {
  const uid = `earlier-${String(number).padStart(4, '0')}`
  return {
    uid,
    status: 'published',
    title: `Earlier ${number}`,
    durationSec: 250,
    byteSize: 10 * MB,
    bytesReceived: 10 * MB,
    publishedAt: '2026-10-01T08:00:00Z',
    publishedOn: '1 October 2026',
    address: addressOf(uid),
  }
}

/** The account's side of the Rails app's published pieces, as the contract has it. */
function fakePublish({ published = 0, name = 'Ada' as string | null } = {}) {
  const state = {
    /** The account's name as listeners see it. */
    name,
    /** Each slice waits to be let through. */
    holding: false,
    /** The server cannot be reached. */
    down: false,
  }
  const rows = new Map<string, PublishedPiece>()
  let newestFirst: string[] = []
  for (let number = 1; number <= published; number += 1) {
    const piece = earlier(number)
    rows.set(piece.uid, piece)
    newestFirst = [piece.uid, ...newestFirst]
  }
  const announced: NewPiece[] = []
  const taken: string[] = []
  const waiting: (() => void)[] = []

  const reach = () => {
    if (state.down) throw new ServerError('The server could not be reached.', 0)
  }
  const publishedPieces = (): PublishedPiece[] => newestFirst.map((uid) => ({ ...rows.get(uid)! }))
  const used = (): PublishUsed => {
    const pieces = publishedPieces()
    return { pieces: pieces.length, bytes: pieces.reduce((sum, each) => sum + each.byteSize, 0) }
  }
  const list = (): PublishedList => ({
    pieces: publishedPieces(),
    limits: LIMITS,
    used: used(),
    place: PLACE_ADDRESS,
    name: state.name,
  })

  const server: PublishServer = {
    async list() {
      reach()
      return list()
    },
    async announce(piece) {
      reach()
      const existing = rows.get(piece.uid)
      if (existing) return { ...existing }
      announced.push(piece)
      rows.set(piece.uid, {
        uid: piece.uid,
        status: 'receiving',
        title: piece.title,
        durationSec: piece.durationSec,
        byteSize: piece.byteSize,
        bytesReceived: 0,
        publishedAt: null,
        publishedOn: null,
        address: addressOf(piece.uid),
      })
      return { ...rows.get(piece.uid)! }
    },
    async sendSlice(uid, _offset, bytes) {
      if (state.holding) await new Promise<void>((resolve) => waiting.push(resolve))
      reach()
      const piece = rows.get(uid)
      if (!piece) throw new ServerError('That piece is no longer being received.', 404)
      piece.bytesReceived += bytes.size
      if (piece.bytesReceived === piece.byteSize) {
        Object.assign(piece, { status: 'published', publishedAt: '2026-10-07T06:40:00Z', publishedOn: '7 October 2026' })
        newestFirst = [uid, ...newestFirst]
      }
      return { ...piece }
    },
    async takeDown(uid) {
      reach()
      if (rows.get(uid)?.status !== 'published') throw new ServerError(NOT_YOURS, 404)
      taken.push(uid)
      rows.delete(uid)
      newestFirst = newestFirst.filter((each) => each !== uid)
      return list()
    },
  }

  return {
    server,
    state,
    announced,
    /** The pieces the server was asked to take down, in order. */
    taken,
    /** Lets the request that has waited longest through. */
    release: () => waiting.shift()?.(),
  }
}

type FakePublish = ReturnType<typeof fakePublish>

/**
 * The SoundCloud side of the Rails app, as far as these tests ask it: what
 * it has, and letting go of the account. An upload here never gets past its
 * render, so nothing else is asked.
 */
function fakeSoundcloud(first: SoundcloudStatus): SoundcloudServer {
  let status = first
  const unasked = () => Promise.reject(new ServerError('Not in this test.', 500))
  return {
    status: async () => status,
    async disconnect() {
      status = { ...status, connection: null }
      return status
    },
    draft: unasked,
    create: unasked,
    sendSlice: unasked,
    read: unasked,
    retry: unasked,
  }
}

/** The channel the SoundCloud callback page speaks on; nothing speaks on it here. */
class Channel {
  addEventListener() {}
  removeEventListener() {}
  close() {}
}

beforeEach(() => {
  vi.useFakeTimers()
  vi.stubGlobal('BroadcastChannel', Channel)
  // jsdom has no canvas: the covers cannot be made unless a test hands it one.
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
})

afterEach(() => {
  cleanup()
  window.localStorage.clear()
  // jsdom has no clipboard; a test that hands it one takes it back here.
  Reflect.deleteProperty(navigator, 'clipboard')
  vi.restoreAllMocks()
  vi.unstubAllGlobals()
  vi.useRealTimers()
})

/** Lets what is under way carry on: requests are answered, and `ms` go by on the clock. */
async function run(ms = 0) {
  await act(async () => {
    await vi.advanceTimersByTimeAsync(ms)
  })
}

/** Does something on the page and lets it get as far as it can without the clock. */
async function doing(action: () => unknown) {
  await act(async () => {
    void action()
    await vi.advanceTimersByTimeAsync(0)
  })
}

const press = (testId: string) => doing(() => fireEvent.click(screen.getByTestId(testId)))
const type = (testId: string, value: string) =>
  doing(() => fireEvent.change(screen.getByTestId(testId), { target: { value } }))
const words = (testId: string): string => screen.getByTestId(testId).textContent ?? ''
const button = (testId: string) => screen.getByTestId(testId) as HTMLButtonElement
const info = (testId: string): string => screen.getByTestId(testId).getAttribute('data-lm-info') ?? ''
const chosen = (destination: Destination): boolean =>
  screen.getByTestId(`destination-${destination}`).getAttribute('aria-checked') === 'true'

/** Everything the panel says but for `apart`: what is read on it, and what the info view, a tooltip or a screen reader is given. */
function everyWord(apart: string): string {
  const panel = screen.getByTestId('soundcloud-panel').cloneNode(true) as HTMLElement
  panel.querySelector(`[data-testid="${apart}"]`)?.remove()
  const said = [panel.textContent ?? '', panel.getAttribute('aria-label') ?? '']
  for (const element of panel.querySelectorAll('*')) {
    for (const name of ['data-lm-info', 'data-lm-info-title', 'title', 'aria-label', 'placeholder']) {
      said.push(element.getAttribute(name) ?? '')
    }
  }
  return said.join('\n')
}

interface Setup {
  /** What the server has of SoundCloud; null for a build with no server at all. */
  soundcloud?: SoundcloudStatus | null
  publish?: FakePublish
  signedIn?: boolean
  /** The side the person chose on an earlier visit. */
  remembered?: Destination
  canRender?: boolean
  /** What the page's render gives; a function is asked each time. */
  file?: RenderedFile | (() => Promise<RenderedFile>)
  /** The panel is opened once the servers have answered. */
  open?: boolean
  /** The page is a remote of this station. */
  remote?: string
  /** With no server: the site that publishes, as the desktop app's shell names it. */
  site?: UploadSite
}

/** The Upload cell, the header's notes and Find's commands on a page of their own, wired the way the live page wires them. */
async function setup({
  soundcloud: status = NOT_CONNECTED,
  publish: fake = fakePublish(),
  signedIn = true,
  remembered,
  canRender = true,
  file,
  open = true,
  remote,
  site,
}: Setup = {}) {
  if (remembered) window.localStorage.setItem(DESTINATION_KEY, remembered)
  const held: {
    soundcloud: Soundcloud | null
    commands: PaletteCommand[]
    progress: (fraction: number | null) => void
    name: (name: string) => void
  } = { soundcloud: null, commands: [], progress: () => {}, name: () => {} }
  const renderPiece = vi.fn(async (_format?: 'wav' | 'mp3') =>
    typeof file === 'function' ? file() : (file ?? mp3(3 * MB)),
  )
  const hasServer = status !== null
  const soundcloudServer = hasServer ? fakeSoundcloud(status) : null
  const nothing = () => {}

  function Page() {
    const [account, setAccount] = useState<Account | null>(signedIn ? OWNER : null)
    const [panelOpen, setPanelOpen] = useState(false)
    const [progress, setProgress] = useState<number | null>(null)
    held.progress = setProgress
    held.name = (name) => setAccount((before) => before && { ...before, name })
    const onSignedOut = () => setAccount(null)
    const soundcloud = useSoundcloud({
      server: soundcloudServer,
      site,
      signedIn: account !== null,
      onSignedOut,
      render: renderPiece,
      canRender,
      piece: PIECE,
      cover: COVER,
      palette: GRAPHITE,
    })
    const [destination, chooseDestination] = useDestination(window.localStorage, soundcloud.connection !== null)
    const publish = usePublish({
      server: hasServer ? fake.server : null,
      site,
      signedIn: account !== null,
      accountName: account?.name ?? null,
      onSignedOut,
      shown: panelOpen && destination === 'place',
      render: renderPiece,
      canRender,
      piece: PIECE,
      cover: COVER,
      soundcloud,
    })
    held.soundcloud = soundcloud
    held.commands = usePaletteCommands({
      onShortcut: nothing,
      onScheme: nothing,
      onVibe: nothing,
      onAge: nothing,
      onRealign: nothing,
      onBrushRows: nothing,
      onReseed: nothing,
      onExportPanel: nothing,
      onUploadPanel: () => setPanelOpen(!panelOpen),
      onPublishPanel: () => {
        chooseDestination('place')
        setPanelOpen(true)
      },
      onAgent: nothing,
      onStopAgent: nothing,
      onStripView: nothing,
      onFocus: nothing,
      onDeal: nothing,
      onScatter: nothing,
      onNewInHand: nothing,
      bpm: 120,
      onTempo: nothing,
      loopEnabled: true,
      strokeSelected: false,
      agentBusy: false,
    })
    // The account's side of the page, as far as the panel's sign-in form uses it.
    const sessions: SavedSessions = {
      available: hasServer,
      account,
      sessions: [],
      current: null,
      unsaved: false,
      busy: null,
      async signIn(email, password) {
        if (email !== OWNER.email || password !== PASSWORD) {
          throw new ServerError('Try another email address or password.', 401)
        }
        setAccount(OWNER)
        return OWNER
      },
      signOut: async () => setAccount(null),
      refresh: async () => [],
      save: () => Promise.reject(new Error('not in this test')),
      open: () => Promise.reject(new Error('not in this test')),
      remove: () => Promise.reject(new Error('not in this test')),
      startNew: () => {},
    }
    const drawn = (
      <div data-lm-theme="graphite">
        <header className="al-bar">
          <SoundcloudNote soundcloud={soundcloud} panelOpen={panelOpen && destination === 'soundcloud'} />
          <PublishNote publish={publish} panelOpen={panelOpen && destination === 'place'} />
          <SoundcloudPanel
            soundcloud={soundcloud}
            publish={publish}
            destination={destination}
            onDestination={chooseDestination}
            sessions={sessions}
            open={panelOpen}
            onOpenChange={setPanelOpen}
            soundOn
            renders={RENDERS}
            publishRenders={PUBLISH_RENDERS}
            renderProgress={progress}
          />
        </header>
      </div>
    )
    return remote === undefined ? drawn : <SwitchedOffContext value={{ main: remote }}>{drawn}</SwitchedOffContext>
  }

  const view = render(<Page />)
  await run()
  if (open) await press('soundcloud')
  return {
    fake,
    renderPiece,
    container: view.container,
    /** The SoundCloud hook's latest value: it holds the file picked to go up. */
    get soundcloud(): Soundcloud {
      if (!held.soundcloud) throw new Error('the page has not rendered')
      return held.soundcloud
    },
    /** Every command Find lists on this page. */
    get commands(): PaletteCommand[] {
      return held.commands
    },
    /** Find's command with this id. */
    command(id: string): PaletteCommand {
      const found = held.commands.find((command) => command.id === id)
      if (!found) throw new Error(`Find has no command ${id}`)
      return found
    },
    /** How far the export that is running says it is. */
    progress: (fraction: number | null) => doing(() => held.progress(fraction)),
    /** Gives the account a name the way Settings does: the server keeps it, and the page knows it without being left. */
    name: (next: string) =>
      doing(() => {
        fake.state.name = next
        held.name(next)
      }),
    /** Lets one waiting request through and what follows from it happen. */
    release: () => doing(() => fake.release()),
  }
}

describe('where the panel opens', () => {
  it('opens on the place, with Publish, on a server that has no SoundCloud credentials', async () => {
    const page = await setup({ soundcloud: NOT_CONFIGURED })
    expect(chosen('place')).toBe(true)
    expect(chosen('soundcloud')).toBe(false)
    expect(words('destination-place')).toBe(PLACE.label)
    expect(words('destination-soundcloud')).toBe('SoundCloud')
    expect(screen.getByTestId('soundcloud-panel').getAttribute('aria-label')).toBe(`Publish on ${PLACE.name}`)
    expect(screen.getByTestId('soundcloud-panel').firstElementChild?.textContent).toBe(`Publish on ${PLACE.name}`)
    expect(button('publish-piece').textContent).toBe('Publish')
    expect(button('publish-piece').disabled).toBe(false)
    // SoundCloud's own states are its side's alone.
    expect(screen.queryByTestId('soundcloud-setup')).toBeNull()
    // The cover and the text are the same on both sides.
    expect(screen.getByTestId('soundcloud-cover').tagName).toBe('CANVAS')
    expect((screen.getByTestId('soundcloud-title') as HTMLInputElement).value).toBe('Low tide')
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('opens on the place, with Publish, while no SoundCloud account is connected', async () => {
    await setup({ soundcloud: NOT_CONNECTED })
    expect(chosen('place')).toBe(true)
    expect(button('publish-piece').disabled).toBe(false)
    expect(screen.queryByTestId('soundcloud-connect')).toBeNull()
  })

  it('opens on SoundCloud where an account is connected, and remembers the place once it is chosen', async () => {
    const first = await setup({ soundcloud: CONNECTED })
    expect(chosen('soundcloud')).toBe(true)
    expect(button('soundcloud-upload').disabled).toBe(false)
    expect(screen.queryByTestId('publish-piece')).toBeNull()
    expect(undescribedControls(first.container)).toEqual([])

    await press('destination-place')
    expect(chosen('place')).toBe(true)
    expect(button('publish-piece').disabled).toBe(false)
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
    expect(screen.queryByTestId('soundcloud-account')).toBeNull()

    // The page is opened again: the choice was kept in the browser.
    cleanup()
    await setup({ soundcloud: CONNECTED })
    expect(chosen('place')).toBe(true)
    expect(button('publish-piece').disabled).toBe(false)
  })

  it('shows SoundCloud as it was before there was a switch, once SoundCloud is chosen', async () => {
    const page = await setup({ soundcloud: NOT_CONFIGURED, remembered: 'soundcloud' })
    expect(chosen('soundcloud')).toBe(true)
    expect(screen.getByTestId('soundcloud-panel').getAttribute('aria-label')).toBe('Upload to SoundCloud')
    expect(screen.getByTestId('soundcloud-panel').firstElementChild?.textContent).toBe('Upload to SoundCloud')
    expect(words('soundcloud-setup')).toBe(SETUP)
    expect(words('soundcloud-redirect')).toBe(CALLBACK)
    expect(info('soundcloud-title')).toBe(
      'The name of the track on SoundCloud, also set on the cover. It starts as the name of the session, or as the key and the day. Up to 100 characters.',
    )
    expect(screen.queryByTestId('publish-piece')).toBeNull()
    expect(screen.queryByTestId('publish-room')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('names both destinations on the cell that opens it', async () => {
    await setup({ open: false })
    const cell = screen.getByTestId('soundcloud')
    expect(cell.textContent).toBe('Upload')
    for (const said of [cell.getAttribute('title') ?? '', info('soundcloud')]) {
      expect(said).toContain('SoundCloud')
      expect(said).toContain(PLACE.name)
    }
  })
})

describe("the place's side", () => {
  it('shows how many pieces and megabytes the account holds, of how many it may', async () => {
    await setup({ publish: fakePublish({ published: 3 }) })
    expect(words('publish-room')).toContain('3 of 20 pieces')
    expect(words('publish-room')).toContain('30 MB of 250 MB')
  })

  it('says an MP3 will be rendered while nothing is picked, and while a WAV is', async () => {
    const page = await setup()
    expect(words('publish-source')).toMatch(/renders the piece as an MP3/)
    expect(words('publish-source')).toContain(PUBLISH_RENDERS)
    expect(screen.queryByTestId('publish-file')).toBeNull()

    await doing(() => page.soundcloud.pickFile(wav(2 * MB)))
    expect(words('publish-source')).toContain('ambient-town-2026-10-07-0630.wav')
    expect(words('publish-source')).toMatch(/renders the piece as an MP3/)
    expect(screen.queryByTestId('publish-file')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('shows a picked MP3 with its length and size, sends it as it is, and lets it go on Render', async () => {
    const fake = fakePublish()
    const page = await setup({ publish: fake, canRender: false })
    expect(button('publish-piece').disabled).toBe(true)

    await doing(() => page.soundcloud.pickFile(mp3(5 * MB)))
    expect(words('publish-file')).toBe('ambient-town-2026-10-07-0636.mp36:01 · 5 MB')
    expect(screen.queryByTestId('publish-source')).toBeNull()
    expect(button('publish-piece').disabled).toBe(false)
    expect(undescribedControls(page.container)).toEqual([])

    await press('publish-file-clear')
    expect(page.soundcloud.file).toBeNull()
    expect(screen.queryByTestId('publish-file')).toBeNull()

    await doing(() => page.soundcloud.pickFile(mp3(5 * MB)))
    await press('publish-piece')
    expect(page.renderPiece).not.toHaveBeenCalled()
    expect(fake.announced.map((piece) => piece.byteSize)).toEqual([5 * MB])
  })

  it('says above Publish that anyone can listen and save the file, and under whose name', async () => {
    await setup()
    const line = screen.getByTestId('publish-as')
    expect(line.textContent).toBe('Anyone can listen to this and save the file. It is shown as by Ada.')
    const publish = screen.getByTestId('publish-piece')
    expect(line.compareDocumentPosition(publish) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(info('publish-piece')).toMatch(/[Aa]nyone can listen/)
    expect(info('publish-piece')).toMatch(/save the file/)
  })

  it('holds Publish back while the account has no name, and says where the name is set', async () => {
    const page = await setup({ publish: fakePublish({ name: null }) })
    expect(button('publish-piece').disabled).toBe(true)
    expect(words('publish-as')).toContain('Settings, Account')
    expect(words('publish-as')).toMatch(/name/)
    expect(info('publish-piece')).toMatch(/name/)
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('lets Publish be pressed once the account is named in Settings, with no window coming back to the front', async () => {
    const page = await setup({ publish: fakePublish({ name: null }) })
    expect(button('publish-piece').disabled).toBe(true)

    // Settings is a panel of this page: the name is kept there, and nothing gives the window the focus back.
    await page.name('Ada')
    expect(button('publish-piece').disabled).toBe(false)
    expect(words('publish-as')).toBe('Anyone can listen to this and save the file. It is shown as by Ada.')
  })

  it('asks for the sign-in in place when nobody is signed in, and shows Publish once somebody is', async () => {
    const page = await setup({ signedIn: false })
    expect(chosen('place')).toBe(true)
    expect(screen.getByTestId('sign-in-form').textContent).toContain(`Sign in to publish on ${PLACE.name}.`)
    expect(document.activeElement).toBe(screen.getByTestId('sign-in-email'))
    expect(screen.queryByTestId('publish-piece')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])

    await type('sign-in-email', OWNER.email)
    await type('sign-in-password', PASSWORD)
    await doing(() => fireEvent.submit(screen.getByTestId('sign-in-form')))
    await run()
    expect(screen.queryByTestId('sign-in-form')).toBeNull()
    expect(button('publish-piece').disabled).toBe(false)
  })

  it('says where publishing is done in a build with no server, with a link to the place on that site', async () => {
    const page = await setup({ soundcloud: null })
    expect(chosen('place')).toBe(true)
    expect(words('publish-unavailable')).toBe(NO_SERVER)
    const link = screen.getByTestId('publish-site') as HTMLAnchorElement
    expect(link.getAttribute('href')).toBe(PLACE_ADDRESS)
    expect(link.textContent).toContain(PLACE.name)
    expect(link.target).toBe('_blank')
    expect(link.rel).toBe('noopener noreferrer')
    expect(screen.queryByTestId('publish-piece')).toBeNull()
    expect(screen.queryByTestId('sign-in-form')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('sends the person to the place on the site the desktop app names', async () => {
    await setup({ soundcloud: null, site: { name: 'studio.example', url: 'https://studio.example' } })
    expect(screen.getByTestId('publish-site').getAttribute('href')).toBe(`https://studio.example${PLACE.path}`)
    expect(words('publish-site')).toContain('studio.example')
  })

  it('says nothing of SoundCloud outside the switch: signed in, signed out, and while an upload there holds Publish back', async () => {
    await setup({ soundcloud: CONNECTED, remembered: 'place', publish: fakePublish({ published: 2 }) })
    expect(button('publish-piece').disabled).toBe(false)
    expect(everyWord('destination-soundcloud')).not.toMatch(/soundcloud/i)
    // The switch itself is where it is named.
    expect(words('destination-soundcloud')).toBe('SoundCloud')

    cleanup()
    await setup({ soundcloud: CONNECTED, remembered: 'place', signedIn: false })
    expect(screen.getByTestId('sign-in-form')).toBeTruthy()
    expect(everyWord('destination-soundcloud')).not.toMatch(/soundcloud/i)

    cleanup()
    const page = await setup({
      soundcloud: CONNECTED,
      remembered: 'soundcloud',
      file: () => new Promise<RenderedFile>(() => {}),
    })
    await press('soundcloud-upload')
    await press('destination-place')
    expect(button('publish-piece').disabled).toBe(true)
    expect(everyWord('destination-soundcloud')).not.toMatch(/soundcloud/i)
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('is switched off on a remote, with the line that says where a piece is sent from', async () => {
    await setup({ remote: MAIN })
    expect(button('publish-piece').disabled).toBe(true)
    expect(words('publish-piece-note')).toBe(switchedOffLine('upload', MAIN))
  })
})

describe('publishing', () => {
  it('says where the publish is at each stage, and ends on the address with Open and Copy', async () => {
    const writeText = vi.fn(async (_text: string) => {})
    Object.defineProperty(navigator, 'clipboard', { value: { writeText }, configurable: true })
    const fake = fakePublish()
    let finish: (file: RenderedFile) => void = () => {}
    const page = await setup({
      publish: fake,
      file: () => new Promise<RenderedFile>((resolve) => (finish = resolve)),
    })
    const stage = screen.getByTestId('publish-stage')
    expect(stage.getAttribute('role')).toBe('status')
    expect(stage.textContent).toBe('')

    await press('publish-piece')
    expect(stage.textContent).toBe('Rendering')
    // One publish at a time: the button waits.
    expect(button('publish-piece').disabled).toBe(true)
    expect(page.renderPiece).toHaveBeenCalledExactlyOnceWith('mp3')
    await page.progress(0.4)
    const rendered = screen.getByTestId('publish-rendered') as HTMLProgressElement
    expect(rendered.tagName).toBe('PROGRESS')
    expect(rendered.getAttribute('aria-label')).toBeTruthy()
    expect(rendered.value).toBeCloseTo(0.4)
    expect(undescribedControls(page.container)).toEqual([])

    fake.state.holding = true
    await page.progress(null)
    await doing(() => finish(mp3(20 * MB)))
    expect(stage.textContent).toBe('Sending 0 MB of 20 MB')
    expect(screen.queryByTestId('publish-rendered')).toBeNull()
    const progress = screen.getByTestId('publish-progress') as HTMLProgressElement
    expect(progress.tagName).toBe('PROGRESS')
    expect(progress.getAttribute('aria-label')).toBeTruthy()
    expect(progress.max).toBe(20 * MB)
    expect(progress.value).toBe(0)
    expect(button('publish-piece').disabled).toBe(true)
    expect(screen.queryByTestId('publish-address')).toBeNull()

    await page.release()
    expect(stage.textContent).toBe('Sending 8 MB of 20 MB')
    expect((screen.getByTestId('publish-progress') as HTMLProgressElement).value).toBe(8 * MB)

    fake.state.holding = false
    await page.release()
    await run()
    expect(stage.textContent).toBe('Published')
    expect(screen.queryByTestId('publish-progress')).toBeNull()
    const address = addressOf(fake.announced[0].uid)
    expect(words('publish-address')).toBe(address)
    const open = screen.getByTestId('publish-open') as HTMLAnchorElement
    expect(open.textContent).toBe('Open')
    expect(open.getAttribute('href')).toBe(address)
    expect(open.target).toBe('_blank')
    expect(open.rel).toBe('noopener noreferrer')
    expect(button('publish-piece').disabled).toBe(false)
    // The new piece heads the account's list, and counts.
    expect(words('publish-room')).toContain('1 of 20 pieces')
    expect(screen.getAllByTestId('published-piece')).toHaveLength(1)
    expect(undescribedControls(page.container)).toEqual([])

    await press('publish-copy')
    expect(writeText).toHaveBeenCalledExactlyOnceWith(address)
    expect(words('publish-copy')).toBe('Copied')
    await run(2000)
    expect(words('publish-copy')).toBe('Copy')
  })

  it('stops on a render that clips, says by how much, and sends the same render at Publish anyway', async () => {
    const fake = fakePublish()
    // A peak of 1.2 is 1.6 dB over full scale.
    const page = await setup({ publish: fake, file: mp3(3 * MB, 1.2) })
    await press('publish-piece')
    expect(words('publish-clipped')).toContain('clips by 1.6 dB')
    expect(fake.announced).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    await press('publish-anyway')
    expect(fake.announced).toHaveLength(1)
    expect(page.renderPiece).toHaveBeenCalledTimes(1)
    expect(words('publish-stage')).toBe('Published')
    expect(screen.queryByTestId('publish-clipped')).toBeNull()
    expect(screen.queryByTestId('publish-anyway')).toBeNull()
  })

  it('says why a publish stopped', async () => {
    const fake = fakePublish()
    await setup({ publish: fake })
    fake.state.down = true
    await press('publish-piece')
    expect(words('publish-stage')).toBe('Failed')
    expect(words('publish-error')).toContain('The server could not be reached.')
    expect(button('publish-piece').disabled).toBe(false)
  })
})

describe('one transfer at a time', () => {
  it('holds Publish back while an upload to SoundCloud runs, and says why', async () => {
    const page = await setup({
      soundcloud: CONNECTED,
      file: () => new Promise<RenderedFile>(() => {}),
    })
    await press('soundcloud-upload')
    expect(words('soundcloud-stage')).toBe('Rendering')

    await press('destination-place')
    expect(button('publish-piece').disabled).toBe(true)
    expect(info('publish-piece')).toMatch(/upload is running/i)
    expect(words('publish-piece-note')).toMatch(/upload is running/i)
    expect(page.renderPiece).toHaveBeenCalledTimes(1)
  })

  it('holds Upload back while a publish runs, and says why', async () => {
    const fake = fakePublish()
    fake.state.holding = true
    const page = await setup({ soundcloud: CONNECTED, remembered: 'place', publish: fake })
    await press('publish-piece')
    expect(words('publish-stage')).toBe('Sending 0 MB of 3 MB')

    await press('destination-soundcloud')
    expect(button('soundcloud-upload').disabled).toBe(true)
    expect(info('soundcloud-upload')).toMatch(/publish/i)
    expect(words('soundcloud-upload-note')).toMatch(/publish/i)
    expect(undescribedControls(page.container)).toEqual([])

    // The publish ends: Upload can be pressed again.
    fake.state.holding = false
    await page.release()
    await run()
    expect(button('soundcloud-upload').disabled).toBe(false)
    expect(screen.queryByTestId('soundcloud-upload-note')).toBeNull()
  })
})

describe('the published pieces', () => {
  it('lists them newest first with title, length and date, each with Open on its own address in a new tab', async () => {
    const page = await setup({ publish: fakePublish({ published: 2 }) })
    const rows = screen.getAllByTestId('published-piece')
    expect(rows).toHaveLength(2)
    expect(rows[0].textContent).toContain('Earlier 2')
    expect(rows[0].textContent).toContain('4:10')
    expect(rows[0].textContent).toContain('1 October 2026')
    expect(rows[1].textContent).toContain('Earlier 1')
    const open = rows[0].querySelector('[data-testid="published-open"]') as HTMLAnchorElement
    expect(open.textContent).toBe('Open')
    expect(open.getAttribute('href')).toBe(addressOf('earlier-0002'))
    expect(open.target).toBe('_blank')
    expect(open.rel).toBe('noopener noreferrer')
    const place = screen.getByTestId('publish-place') as HTMLAnchorElement
    expect(place.getAttribute('href')).toBe(PLACE_ADDRESS)
    expect(place.textContent).toContain(PLACE.name)
    expect(place.target).toBe('_blank')
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('asks before it takes a piece down, says the address stops working, and removes the row only after the yes', async () => {
    const fake = fakePublish({ published: 2 })
    const page = await setup({ publish: fake })
    const takeDown = () => screen.getAllByTestId('published-take-down')

    await doing(() => fireEvent.click(takeDown()[0]))
    expect(words('published-ask')).toContain('Earlier 2')
    expect(words('published-ask')).toMatch(/address stops working/)
    expect(fake.taken).toEqual([])
    expect(undescribedControls(page.container)).toEqual([])

    await press('published-cancel')
    expect(screen.queryByTestId('published-ask')).toBeNull()
    expect(fake.taken).toEqual([])
    expect(screen.getAllByTestId('published-piece')).toHaveLength(2)

    await doing(() => fireEvent.click(takeDown()[0]))
    await press('published-yes')
    expect(fake.taken).toEqual(['earlier-0002'])
    expect(screen.queryByTestId('published-ask')).toBeNull()
    const rows = screen.getAllByTestId('published-piece')
    expect(rows).toHaveLength(1)
    expect(rows[0].textContent).toContain('Earlier 1')
    expect(words('publish-room')).toContain('1 of 20 pieces')
  })

  it('says why a piece could not be taken down, and leaves it in the list', async () => {
    const fake = fakePublish({ published: 1 })
    await setup({ publish: fake })
    fake.state.down = true
    await press('published-take-down')
    await press('published-yes')
    expect(words('published-error')).toBe('The server could not be reached.')
    expect(screen.getAllByTestId('published-piece')).toHaveLength(1)
  })
})

describe('the header note about a publish', () => {
  it('reads the stage while the panel is shut, keeps the end, and goes when the panel is opened on the place', async () => {
    const fake = fakePublish()
    fake.state.holding = true
    const page = await setup({ publish: fake })
    await press('publish-piece')
    // The panel says it while it is open.
    expect(screen.queryByTestId('publish-note')).toBeNull()

    await press('soundcloud')
    expect(screen.queryByTestId('soundcloud-panel')).toBeNull()
    const note = screen.getByTestId('publish-note')
    expect(note.getAttribute('role')).toBe('status')
    expect(note.textContent).toBe('Publish: sending 0 MB of 3 MB')
    expect(undescribedControls(page.container)).toEqual([])

    fake.state.holding = false
    await page.release()
    await run()
    expect(words('publish-note')).toBe('Published: open Upload for the address')
    expect(screen.getByTestId('publish-note').className).not.toContain('text-al-danger')

    await press('soundcloud')
    expect(screen.queryByTestId('publish-note')).toBeNull()
    expect(words('publish-address')).toBe(addressOf(fake.announced[0].uid))
  })

  it('keeps why a publish failed, in the danger tone', async () => {
    const fake = fakePublish()
    fake.state.holding = true
    const page = await setup({ publish: fake })
    await press('publish-piece')
    await press('soundcloud')
    fake.state.holding = false
    fake.state.down = true
    await page.release()
    await run()
    const note = screen.getByTestId('publish-note')
    expect(note.textContent).toContain('The server could not be reached.')
    expect(note.className).toContain('text-al-danger')
  })
})

describe("Find's command for the place", () => {
  it('opens the panel with the place chosen, whatever was chosen before', async () => {
    const page = await setup({ soundcloud: CONNECTED, remembered: 'soundcloud', open: false })
    const command = page.command('panel.publish')
    expect(command.title).toContain(PLACE.name)
    expect(command.group).toBe(page.command('panel.upload').group)
    // It is one more command: no other has its id or its name.
    expect(new Set(page.commands.map((each) => each.id)).size).toBe(page.commands.length)
    expect(new Set(page.commands.map((each) => each.title)).size).toBe(page.commands.length)
    expect(screen.queryByTestId('soundcloud-panel')).toBeNull()

    await doing(() => command.run())
    expect(screen.getByTestId('soundcloud-panel').getAttribute('aria-label')).toBe(`Publish on ${PLACE.name}`)
    expect(chosen('place')).toBe(true)
    expect(button('publish-piece').disabled).toBe(false)

    // With the panel open on SoundCloud, it turns it to the place and leaves it open.
    await press('destination-soundcloud')
    await doing(() => page.command('panel.publish').run())
    expect(chosen('place')).toBe(true)
    expect(screen.getByTestId('soundcloud-panel')).toBeTruthy()
  })
})

describe('on the live page', () => {
  /** What the page reads of its surroundings that jsdom does not have. */
  class NothingToObserve {
    observe() {}
    unobserve() {}
    disconnect() {}
  }

  beforeEach(() => {
    // The page keeps time of its own: it is waited for on the real clock.
    vi.useRealTimers()
    vi.stubGlobal('ResizeObserver', NothingToObserve)
    vi.stubGlobal('CompressionStream', undefined)
  })

  afterEach(() => {
    window.sessionStorage.clear()
  })

  it('has the switch in its Upload panel, and the place behind the command in Find, in a build with no server', async () => {
    // SoundCloud was chosen on an earlier visit, in this browser.
    window.localStorage.setItem(DESTINATION_KEY, 'soundcloud')
    render(<Live samples={[]} />)

    // Find, opened with its key, and the command by its name.
    await act(async () => void fireEvent.keyDown(window, { key: 'k', ctrlKey: true }))
    const field = await waitFor(() => screen.getByTestId('command-palette-input'))
    await act(async () => void fireEvent.change(field, { target: { value: `upload panel for ${PLACE.name}` } }))
    await act(async () => void fireEvent.keyDown(field, { key: 'Enter' }))

    const panel = await waitFor(() => screen.getByTestId('soundcloud-panel'))
    expect(panel.getAttribute('aria-label')).toBe(`Publish on ${PLACE.name}`)
    expect(chosen('place')).toBe(true)
    expect(words('publish-unavailable')).toBe(NO_SERVER)
    expect(screen.getByTestId('publish-site').getAttribute('href')).toBe(PLACE_ADDRESS)

    // The other side is one press away, as it was before the switch.
    await act(async () => void fireEvent.click(screen.getByTestId('destination-soundcloud')))
    expect(screen.getByTestId('soundcloud-panel').getAttribute('aria-label')).toBe('Upload to SoundCloud')
    expect(screen.getByTestId('soundcloud-unavailable')).toBeTruthy()
  }, 60_000)
})
