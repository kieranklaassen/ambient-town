// @vitest-environment jsdom
//
// The Publish page of the Export panel, and its two destinations: the switch
// at its top, and the side that publishes the exported piece on the site's
// public place, with the header's note about a publish while the page is not
// on screen and Find's command for that side. The two hooks are the real
// ones, wired the way the live page wires them. The page's export is stood in
// for by the files it left, and the Rails app by servers in memory that keep
// to the contract. `soundcloud-panel.test.tsx` has the SoundCloud side.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { useMemo, useRef, useState } from 'react'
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
import { usePublish, type PlayableSource, type PublishKind, type PublishSource } from '@/pages/live/publish/use-publish'
import { ServerError, type Account } from '@/pages/live/saved-sessions'
import type { CoverPalette, CoverPiece } from '@/pages/live/soundcloud/cover-art'
import type { SoundcloudServer, SoundcloudStatus } from '@/pages/live/soundcloud/server'
import PublishPage, { SoundcloudNote } from '@/pages/live/soundcloud/soundcloud-panel'
import type { TextPiece } from '@/pages/live/soundcloud/track-text'
import { useSoundcloud, type UploadSite } from '@/pages/live/soundcloud/use-soundcloud'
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
/** Where the header's note says the rest of a publish is. */
const OPENS = 'Export, in the top bar, opens the panel, and Publish there shows it.'
const NO_SERVER =
  'Publishing is done on ambient.town, signed in to your account. This copy of the app has no server to send a piece through.'
const NOT_YOURS = 'That piece is not one of yours.'

const LIMITS: PublishLimits = { pieces: 20, bytes: 250 * MB, pieceBytes: 60 * MB }
/** How long one pass of the piece's loop is: 16 bars at 120. */
const PASS_SEC = 32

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

/** A WAV of `size` bytes as an export leaves it: the same sound as the MP3, under the same name. */
function wav(size: number, peak = 0.5): RenderedFile {
  return {
    blob: new Blob([new Uint8Array(size)], { type: 'audio/wav' }),
    name: 'ambient-town-2026-10-07-0636.wav',
    durationSec: 361.2,
    peak,
    wave: WAVE,
  }
}

/** The kind of file an exported file is. */
const kindOf = (file: RenderedFile): 'wav' | 'mp3' => (file.blob.type === 'audio/mpeg' ? 'mp3' : 'wav')

const addressOf = (uid: string): string => `${PLACE_ADDRESS}/${uid}`

/** A piece the account published before: the higher the number, the later. Each is 10 MB and 4:10 long. */
function earlier(number: number): PublishedPiece {
  const uid = `earlier-${String(number).padStart(4, '0')}`
  return {
    uid,
    kind: 'audio',
    status: 'published',
    title: `Earlier ${number}`,
    durationSec: 250,
    byteSize: 10 * MB,
    bytesReceived: 10 * MB,
    audioByteSize: null,
    audioBytesReceived: 0,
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
  // A piece with audio beside it is the two files together.
  const used = (): PublishUsed => {
    const pieces = publishedPieces()
    return {
      pieces: pieces.length,
      bytes: pieces.reduce((sum, each) => sum + each.byteSize + (each.audioByteSize ?? 0), 0),
    }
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
        kind: piece.kind,
        status: 'receiving',
        title: piece.title,
        durationSec: piece.durationSec,
        byteSize: piece.byteSize,
        bytesReceived: 0,
        audioByteSize: piece.audioByteSize,
        audioBytesReceived: 0,
        publishedAt: null,
        publishedOn: null,
        address: addressOf(piece.uid),
      })
      return { ...rows.get(piece.uid)! }
    },
    async sendSlice(uid, _offset, bytes, of = 'audio') {
      if (state.holding) await new Promise<void>((resolve) => waiting.push(resolve))
      reach()
      const piece = rows.get(uid)
      if (!piece) throw new ServerError('That piece is no longer being received.', 404)
      // The audio's address takes the audio beside a playable piece, and the one file of any other piece.
      if (of === 'audio' && piece.audioByteSize !== null) piece.audioBytesReceived += bytes.size
      else piece.bytesReceived += bytes.size
      // The byte that leaves nothing of the piece to come publishes it, whichever file it is of.
      if (piece.bytesReceived === piece.byteSize && piece.audioBytesReceived === (piece.audioByteSize ?? 0)) {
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
 * it has, and letting go of the account. An upload here is asked for and
 * never answered: it runs for as long as the test does, and nothing of it is
 * sent.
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
    create: () => new Promise<never>(() => {}),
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

/** Everything the page says but for `apart`: what is read on it, and what the info view, a tooltip or a screen reader is given. */
function everyWord(apart: string): string {
  const panel = screen.getByTestId('publish-page').cloneNode(true) as HTMLElement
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
  /** The files the page's last export of the piece left; null while the piece is not exported. */
  exported?: RenderedFile[] | null
  /** What writing the MP3 from the exported WAV gives; a function is asked each time. */
  written?: RenderedFile | (() => Promise<RenderedFile>)
  /** How large the piece's own file is, put together for a publish as playable or as both. */
  pieceBytes?: number
  /** Putting the piece together, where a test holds it or has it fail; asked each time. */
  packs?: () => Promise<Uint8Array>
  /** The Publish page is shown once the servers have answered. */
  open?: boolean
  /** The page is a remote of this station. */
  remote?: string
  /** The site the account is on, as the desktop app's shell names it. */
  site?: UploadSite
  /** The page is the desktop app's: with a server, it publishes through the account on that site. */
  desktop?: boolean
}

/**
 * The Publish page, the header's notes and Find's commands on a page of
 * their own, wired the way the live page wires them. The Export panel that
 * holds the Publish page there is stood in for by what it gives it: whether
 * it is on screen, and the files of the last export.
 */
async function setup({
  soundcloud: status = NOT_CONNECTED,
  publish: fake = fakePublish(),
  signedIn = true,
  remembered,
  exported = [mp3(3 * MB)],
  written,
  pieceBytes = 2 * MB,
  packs,
  open = true,
  remote,
  site,
  desktop,
}: Setup = {}) {
  if (remembered) window.localStorage.setItem(DESTINATION_KEY, remembered)
  const nothing = () => {}
  const held: {
    commands: PaletteCommand[]
    show: (shown: boolean) => void
    exports: (files: RenderedFile[] | null) => void
    keep: (file: RenderedFile) => void
    progress: (fraction: number | null) => void
    name: (name: string) => void
    edit: () => void
  } = { commands: [], show: nothing, exports: nothing, keep: nothing, progress: nothing, name: nothing, edit: nothing }
  // The page's putting the piece together as its file, for a playable publish: the piece as it stands when asked.
  const marked = { current: 1 }
  const pack = vi.fn(async (): Promise<{ bytes: Uint8Array; field: number; mark: number; passSec: number }> => {
    const mark = marked.current
    return { bytes: packs ? await packs() : new Uint8Array(pieceBytes), field: 0, mark, passSec: PASS_SEC }
  })
  // The page's own writing of an MP3 from the exported WAV: the MP3 is kept with the export's files.
  const writeMp3 = vi.fn(async (): Promise<RenderedFile> => {
    const file = typeof written === 'function' ? await written() : (written ?? mp3(3 * MB))
    held.keep(file)
    return file
  })
  const hasServer = status !== null
  const soundcloudServer = hasServer ? fakeSoundcloud(status) : null

  function Page() {
    const [account, setAccount] = useState<Account | null>(signedIn ? OWNER : null)
    // The Export panel is open on its Publish page.
    const [shown, setShown] = useState(false)
    const [files, setFiles] = useState<RenderedFile[] | null>(exported)
    const [uploadKind, setUploadKind] = useState<'wav' | 'mp3'>('wav')
    const [progress, setProgress] = useState<number | null>(null)
    // The piece on the field: every edit of it changes its mark.
    const [mark, setMark] = useState(marked.current)
    const packRef = useRef(pack)
    held.edit = () => setMark((marked.current += 1))
    held.show = setShown
    held.exports = setFiles
    held.keep = (file) => setFiles((before) => before && [...before, file])
    held.progress = setProgress
    held.name = (name) => setAccount((before) => before && { ...before, name })
    const onSignedOut = () => setAccount(null)
    const fileOf = (kind: 'wav' | 'mp3') => files?.find((file) => kindOf(file) === kind) ?? null
    const soundcloud = useSoundcloud({
      server: soundcloudServer,
      site,
      desktop,
      signedIn: account !== null,
      onSignedOut,
      // The WAV goes up unless the MP3 was chosen; an export of one file sends that one.
      file: fileOf(uploadKind) ?? fileOf(uploadKind === 'wav' ? 'mp3' : 'wav'),
      piece: PIECE,
      cover: COVER,
      palette: GRAPHITE,
    })
    const [destination, chooseDestination] = useDestination(window.localStorage, soundcloud.connection !== null)
    // A published piece is an MP3: the export's own, or one written from its WAV at the press.
    const source = useMemo<PublishSource | null>(
      () =>
        files === null
          ? null
          : {
              mp3: files.find((file) => kindOf(file) === 'mp3') ?? null,
              durationSec: files[0].durationSec,
              writeMp3,
            },
      [files],
    )
    const piece = useMemo<PlayableSource>(
      () => ({ field: 0, mark, passSec: PASS_SEC, pack: () => packRef.current() }),
      [mark],
    )
    const publish = usePublish({
      server: hasServer ? fake.server : null,
      site,
      desktop,
      signedIn: account !== null,
      accountName: account?.name ?? null,
      onSignedOut,
      shown: shown && destination === 'place',
      exported: source,
      piece,
      soundcloud,
    })
    held.commands = usePaletteCommands({
      onShortcut: nothing,
      onScheme: nothing,
      onVibe: nothing,
      onAge: nothing,
      onRealign: nothing,
      onBrushRows: nothing,
      onReseed: nothing,
      onExportPanel: nothing,
      onUploadPanel: () => setShown(!shown),
      onPublishPanel: () => {
        chooseDestination('place')
        setShown(true)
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
      time: { by: 'time', signature: { beats: 4, unit: 4 }, grid: { step: '1/4', triplet: false, snap: true } },
      onTimeBase: nothing,
      onSignature: nothing,
      onGrid: nothing,
      loopEnabled: true,
      strokeSelected: false,
      agentBusy: false,
    })
    // The account's side of the page, as far as the page's sign-in form uses it.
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
      pieceFile: () => Promise.reject(new Error('not in this test')),
    }
    const drawn = (
      <div data-lm-theme="graphite">
        <header className="al-bar">
          <SoundcloudNote soundcloud={soundcloud} panelOpen={shown && destination === 'soundcloud'} />
          <PublishNote publish={publish} panelOpen={shown && destination === 'place'} />
        </header>
        {shown && (
          <section aria-label="Publish" data-testid="publish-page">
            <PublishPage
              soundcloud={soundcloud}
              publish={publish}
              destination={destination}
              onDestination={chooseDestination}
              sessions={sessions}
              kinds={files?.map(kindOf) ?? []}
              onKind={setUploadKind}
              encodeProgress={progress}
            />
          </section>
        )}
      </div>
    )
    return remote === undefined ? drawn : <SwitchedOffContext value={{ main: remote }}>{drawn}</SwitchedOffContext>
  }

  const view = render(<Page />)
  await run()
  if (open) await doing(() => held.show(true))
  return {
    fake,
    /** The page's writing of an MP3 from the exported WAV, with every time it was asked for one. */
    writeMp3,
    /** The page's putting the piece together as its file, with every time it was asked to. */
    pack,
    /** The piece on the field is changed. */
    edit: () => doing(() => held.edit()),
    container: view.container,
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
    /** Turns the Export panel to its Publish page, or opens it there. */
    show: () => doing(() => held.show(true)),
    /** Shuts the Export panel, or turns it away from its Publish page. */
    shut: () => doing(() => held.show(false)),
    /** The piece is exported again, to these files; null takes the export away. */
    exports: (files: RenderedFile[] | null) => doing(() => held.exports(files)),
    /** How far the MP3 that is being written says it is. */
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

describe('where the page opens', () => {
  it('opens on the place, with Publish, on a server that has no SoundCloud credentials', async () => {
    const page = await setup({ soundcloud: NOT_CONFIGURED })
    expect(chosen('place')).toBe(true)
    expect(chosen('soundcloud')).toBe(false)
    expect(words('destination-place')).toBe(PLACE.label)
    expect(words('destination-soundcloud')).toBe('SoundCloud')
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
    expect(words('soundcloud-setup')).toBe(SETUP)
    expect(words('soundcloud-redirect')).toBe(CALLBACK)
    expect(info('soundcloud-title')).toBe(
      'The name of the track on SoundCloud, also set on the cover. It starts as the name of the session, or as the key and the day. Up to 100 characters.',
    )
    expect(screen.queryByTestId('publish-piece')).toBeNull()
    expect(screen.queryByTestId('publish-room')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('names both destinations on the switch, and says of each that the exported piece goes there', async () => {
    const page = await setup()
    expect(screen.getByRole('radiogroup', { name: 'Where the piece goes' })).toBeTruthy()
    expect(info('destination-soundcloud')).toMatch(/^Turns the page to your SoundCloud account: the exported piece goes up there/)
    expect(info('destination-place')).toContain(`Turns the page to ${PLACE.name}`)
    expect(info('destination-place')).toMatch(/the exported piece is published there for anyone to listen to/)
    // The side the page is on says so of itself.
    expect(info('destination-place')).toMatch(/Chosen now\.$/)
    expect(info('destination-soundcloud')).not.toMatch(/Chosen now/)
    expect(undescribedControls(page.container)).toEqual([])
  })
})

describe("the place's side", () => {
  it('shows how many pieces and megabytes the account holds, of how many it may', async () => {
    await setup({ publish: fakePublish({ published: 3 }) })
    expect(words('publish-room')).toContain('3 of 20 pieces')
    expect(words('publish-room')).toContain('30 MB of 250 MB')
  })

  it('holds Publish back until the piece is exported, and says to export it first', async () => {
    const fake = fakePublish()
    const page = await setup({ publish: fake, exported: null })
    expect(button('publish-piece').disabled).toBe(true)
    expect(words('publish-piece-note')).toBe('Export the piece first.')
    expect(info('publish-piece')).toBe(
      'Nothing is exported yet, so there is no file to publish. Export the piece first, under Export in this panel: what is published is the exported file, as it was set and heard there.',
    )
    // There is no file to show, and no WAV to write an MP3 from.
    expect(screen.queryByTestId('publish-file')).toBeNull()
    expect(screen.queryByTestId('publish-source')).toBeNull()
    expect(words('publish-stage')).toBe('')
    expect(undescribedControls(page.container)).toEqual([])

    await press('publish-piece')
    expect(fake.announced).toHaveLength(0)
    expect(page.writeMp3).not.toHaveBeenCalled()

    // The piece is exported: Publish can be pressed, and says what it sends.
    await page.exports([mp3(5 * MB)])
    expect(button('publish-piece').disabled).toBe(false)
    expect(screen.queryByTestId('publish-piece-note')).toBeNull()
    expect(info('publish-piece')).toMatch(/^Puts ambient-town-2026-10-07-0636\.mp3 on /)

    // Another piece takes the field, and the export goes with it.
    await page.exports(null)
    expect(button('publish-piece').disabled).toBe(true)
    expect(words('publish-piece-note')).toBe('Export the piece first.')
  })

  it('says the MP3 is written from the exported WAV first, while the export has only a WAV', async () => {
    const page = await setup({ exported: [wav(20 * MB)] })
    expect(words('publish-source')).toBe(
      'The export is a WAV, and a published piece is an MP3. Publish writes the MP3 from it first: the same sound, its peaks kept a decibel under full scale as an exported MP3’s are.',
    )
    expect(screen.queryByTestId('publish-file')).toBeNull()
    expect(button('publish-piece').disabled).toBe(false)
    expect(screen.queryByTestId('publish-piece-note')).toBeNull()
    expect(info('publish-piece')).toMatch(new RegExp(`^Writes the MP3 from the exported WAV and puts it on ${PLACE.name}`))
    // Nothing is written until Publish is pressed.
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('shows the exported MP3 with its length and size, and sends it as it is', async () => {
    const fake = fakePublish()
    // The export wrote both files: the MP3 is the one that is published.
    const page = await setup({ publish: fake, exported: [wav(20 * MB), mp3(5 * MB)] })
    const row = screen.getByTestId('publish-file')
    expect(row.textContent).toBe('ambient-town-2026-10-07-0636.mp36:01 · 5 MB')
    expect(row.getAttribute('title')).toBe('ambient-town-2026-10-07-0636.mp3 · 6:01 · 5 MB')
    expect(info('publish-file')).toMatch(/^The exported MP3 that is published/)
    expect(info('publish-file')).toMatch(/export it again/)
    expect(screen.queryByTestId('publish-source')).toBeNull()
    // The file is the export's: nothing on this side picks another or lets it go.
    expect(screen.queryByTestId('publish-file-clear')).toBeNull()
    expect(row.compareDocumentPosition(screen.getByTestId('publish-piece')) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(button('publish-piece').disabled).toBe(false)
    expect(info('publish-piece')).toMatch(new RegExp(`^Puts ambient-town-2026-10-07-0636\\.mp3 on ${PLACE.name}`))
    expect(undescribedControls(page.container)).toEqual([])

    await press('publish-piece')
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.announced.map((piece) => piece.byteSize)).toEqual([5 * MB])
    expect(words('publish-stage')).toBe('Published')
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
    // The Export panel puts the focus in the field that is marked for it, as the page comes on screen.
    expect(screen.getByTestId('sign-in-email').hasAttribute('data-autofocus')).toBe(true)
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

  it('in the desktop app, asks for the sign-in to the account\'s site by its name, and publishes through it', async () => {
    const page = await setup({ signedIn: false, site: { name: 'studio.example', url: 'https://studio.example' }, desktop: true })
    expect(chosen('place')).toBe(true)
    // The account's server has answered: nothing sends the person to a browser to publish.
    expect(screen.queryByTestId('publish-unavailable')).toBeNull()
    expect(screen.queryByTestId('publish-site')).toBeNull()
    expect(screen.getByTestId('sign-in-form').textContent).toContain(`Sign in to studio.example to publish on ${PLACE.name}.`)
    expect(info('sign-in-submit')).toContain(`publishing on ${PLACE.name} through it`)
    expect(undescribedControls(page.container)).toEqual([])

    await type('sign-in-email', OWNER.email)
    await type('sign-in-password', PASSWORD)
    await doing(() => fireEvent.submit(screen.getByTestId('sign-in-form')))
    await run()
    expect(screen.queryByTestId('sign-in-form')).toBeNull()
    expect(button('publish-piece').disabled).toBe(false)
    // The app is no page of the site: what it opens, it opens in the person's browser.
    expect(info('publish-place')).toContain(`Opens ${PLACE.name} in your browser`)
    expect(info('publish-place')).toContain('on studio.example')
    expect(info('publish-place')).toContain('This window stays as it is')

    await press('publish-piece')
    await run()
    expect(words('publish-stage')).toBe('Published')
    expect(info('publish-open')).toMatch(/in your browser, as anyone sees it\. This window stays as it is/)
    expect(info('published-open')).toMatch(/in your browser/)
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('in a page of the site, opens its links in a new tab', async () => {
    await setup()
    expect(info('publish-place')).toContain(`Opens ${PLACE.name} in a new tab`)
    expect(info('publish-place')).toContain('on this site')
    expect(info('publish-place')).toContain('This page stays as it is')
  })

  it('says nothing of SoundCloud outside the switch: signed in, signed out, before the piece is exported, and while an upload there holds Publish back', async () => {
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
    await setup({ soundcloud: CONNECTED, remembered: 'place', exported: null })
    expect(words('publish-piece-note')).toBe('Export the piece first.')
    expect(everyWord('destination-soundcloud')).not.toMatch(/soundcloud/i)

    cleanup()
    await setup({ soundcloud: CONNECTED, remembered: 'place', exported: [wav(20 * MB)] })
    expect(screen.getByTestId('publish-source')).toBeTruthy()
    expect(everyWord('destination-soundcloud')).not.toMatch(/soundcloud/i)

    cleanup()
    const page = await setup({ soundcloud: CONNECTED, remembered: 'soundcloud' })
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
    fake.state.holding = true
    const page = await setup({ publish: fake, exported: [mp3(20 * MB)] })
    const stage = screen.getByTestId('publish-stage')
    expect(stage.getAttribute('role')).toBe('status')
    expect(stage.textContent).toBe('')

    // The export has its MP3: nothing is written, and the file is on its way at the press.
    await press('publish-piece')
    expect(stage.textContent).toBe('Sending 0 MB of 20 MB')
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(screen.queryByTestId('publish-encoded')).toBeNull()
    // One publish at a time: the button waits, and the line under it says for what.
    expect(words('publish-piece-note')).toBe('A publish is running.')
    expect(undescribedControls(page.container)).toEqual([])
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

  it('writes the MP3 from an exported WAV first, says how far that is, and then sends it', async () => {
    const fake = fakePublish()
    fake.state.holding = true
    let finish: (file: RenderedFile) => void = () => {}
    const page = await setup({
      publish: fake,
      exported: [wav(20 * MB)],
      written: () => new Promise<RenderedFile>((resolve) => (finish = resolve)),
    })
    // An MP3 an export is writing is no publish: this side shows no bar for it.
    await page.progress(0.5)
    expect(words('publish-stage')).toBe('')
    expect(screen.queryByTestId('publish-encoded')).toBeNull()
    await page.progress(null)

    await press('publish-piece')
    expect(words('publish-stage')).toBe('Writing the MP3')
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    // One publish at a time: the button waits.
    expect(button('publish-piece').disabled).toBe(true)
    expect(words('publish-piece-note')).toBe('A publish is running.')
    // The bar is there once the page says how far the writing is.
    expect(screen.queryByTestId('publish-encoded')).toBeNull()
    await page.progress(0.4)
    const encoded = screen.getByTestId('publish-encoded') as HTMLProgressElement
    expect(encoded.tagName).toBe('PROGRESS')
    expect(encoded.getAttribute('aria-label')).toBe('How much of the MP3 is written')
    expect(encoded.max).toBe(1)
    expect(encoded.value).toBeCloseTo(0.4)
    await page.progress(0.9)
    expect((screen.getByTestId('publish-encoded') as HTMLProgressElement).value).toBeCloseTo(0.9)
    // Nothing is sent, and nothing is asked of the server, until the MP3 is there.
    expect(screen.queryByTestId('publish-progress')).toBeNull()
    expect(fake.announced).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    await page.progress(null)
    await doing(() => finish(mp3(20 * MB)))
    expect(words('publish-stage')).toBe('Sending 0 MB of 20 MB')
    expect(screen.queryByTestId('publish-encoded')).toBeNull()
    expect((screen.getByTestId('publish-progress') as HTMLProgressElement).max).toBe(20 * MB)
    // The MP3 is kept with the export's files: it is the file this side shows from now on.
    expect(words('publish-file')).toBe('ambient-town-2026-10-07-0636.mp36:01 · 20 MB')
    expect(screen.queryByTestId('publish-source')).toBeNull()

    fake.state.holding = false
    await page.release()
    await run()
    expect(words('publish-stage')).toBe('Published')
    expect(fake.announced.map((piece) => piece.byteSize)).toEqual([20 * MB])
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('says why the MP3 could not be written, and lets Publish be pressed again', async () => {
    const fake = fakePublish()
    const busy = 'An export is running. Publish when it is done.'
    const page = await setup({
      publish: fake,
      exported: [wav(20 * MB)],
      written: () => Promise.reject(new Error(busy)),
    })
    await press('publish-piece')
    expect(words('publish-stage')).toBe('Failed')
    expect(words('publish-error')).toBe(busy)
    expect(fake.announced).toHaveLength(0)
    expect(button('publish-piece').disabled).toBe(false)
    // The export is the WAV it was: the next press writes the MP3.
    expect(screen.getByTestId('publish-source')).toBeTruthy()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('stops on an exported file that clips, says by how much, and sends the same file at Publish anyway', async () => {
    const fake = fakePublish()
    // A peak of 1.2 is 1.6 dB over full scale.
    const page = await setup({ publish: fake, exported: [mp3(3 * MB, 1.2)] })
    await press('publish-piece')
    expect(words('publish-stage')).toBe('Clips')
    expect(words('publish-clipped')).toBe(
      'ambient-town-2026-10-07-0636.mp3 clips by 1.6 dB. Export again with the master lower, or publish it as it is.',
    )
    expect(info('publish-anyway')).toMatch(/^Publishes the exported file as it is, clipping and all/)
    expect(info('publish-anyway')).toMatch(/lower the master and export again/)
    expect(fake.announced).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    await press('publish-anyway')
    expect(fake.announced.map((piece) => piece.byteSize)).toEqual([3 * MB])
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(words('publish-stage')).toBe('Published')
    expect(screen.queryByTestId('publish-clipped')).toBeNull()
    expect(screen.queryByTestId('publish-anyway')).toBeNull()
  })

  it('stops on an MP3 written from the WAV that clips, and sends that MP3 at Publish anyway without writing another', async () => {
    const fake = fakePublish()
    const page = await setup({ publish: fake, exported: [wav(20 * MB, 1.2)], written: mp3(3 * MB, 1.2) })
    await press('publish-piece')
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(words('publish-stage')).toBe('Clips')
    // The written MP3 is one of the export's files now, and is named as the one that clips.
    expect(words('publish-clipped')).toMatch(/^ambient-town-2026-10-07-0636\.mp3 clips by 1\.6 dB\./)
    expect(fake.announced).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    await press('publish-anyway')
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(fake.announced.map((piece) => piece.byteSize)).toEqual([3 * MB])
    expect(words('publish-stage')).toBe('Published')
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

describe('a playable piece', () => {
  const kind = (which: PublishKind) => screen.getByTestId(`publish-kind-${which}`) as HTMLButtonElement
  const isChosen = (which: PublishKind) => kind(which).getAttribute('aria-checked') === 'true'
  const AS_IT_STANDS =
    'The piece as it stands is published, not a recording: its strokes, sounds and scenes, with its recordings and audio files. Whoever opens it plays it live. Nothing is exported for it.'

  it('has Audio, Playable and Both over what a press sends, Audio at first, each saying what it publishes', async () => {
    const page = await setup()
    const group = kind('audio').parentElement!
    expect(group.getAttribute('role')).toBe('radiogroup')
    expect(group.getAttribute('aria-label')).toBe('What is published')
    expect([...group.children].map((each) => each.textContent)).toEqual(['Audio', 'Playable', 'Both'])
    expect([...group.children].map((each) => each.getAttribute('data-testid'))).toEqual([
      'publish-kind-audio',
      'publish-kind-playable',
      'publish-kind-both',
    ])
    for (const which of ['audio', 'playable', 'both'] as const) expect(kind(which).getAttribute('role'), which).toBe('radio')
    expect(isChosen('audio')).toBe(true)
    expect(isChosen('playable')).toBe(false)
    expect(isChosen('both')).toBe(false)
    expect(info('publish-kind-audio')).toBe(
      'Publishes a recording: the exported MP3, which sounds the same every time it is played. Chosen now.',
    )
    expect(info('publish-kind-playable')).toMatch(/^Publishes the piece itself, played live in the browser/)
    expect(info('publish-kind-playable')).toMatch(/It needs no export/)
    expect(info('publish-kind-playable')).toMatch(/gives the piece away whole/)
    expect(info('publish-kind-playable')).not.toMatch(/Chosen now/)
    expect(info('publish-kind-both')).toBe(
      `Publishes one piece that is both: the piece itself, played live on its page, with the exported MP3 beside it for whoever would rather listen. ${PLACE.name}’s list and the radio play the recording. It needs the export, as Audio does, and gives the piece away whole, as Playable does.`,
    )
    expect(kind('both').getAttribute('data-lm-info-title')).toBe('Both')
    // Nothing is said of Both until it is chosen: the exported file stands as it does for audio.
    expect(screen.queryByTestId('publish-both')).toBeNull()
    // The choice stands over the file it is a choice about.
    expect(
      group.compareDocumentPosition(screen.getByTestId('publish-file')) & Node.DOCUMENT_POSITION_FOLLOWING,
    ).toBeTruthy()
    expect(undescribedControls(page.container)).toEqual([])
    // Nothing is put together until Publish is pressed.
    expect(page.pack).not.toHaveBeenCalled()
  })

  it('says the piece as it stands is published, and that anyone can play it and save it whole', async () => {
    const page = await setup()
    await press('publish-kind-playable')
    expect(isChosen('playable')).toBe(true)
    expect(isChosen('audio')).toBe(false)
    expect(info('publish-kind-playable')).toMatch(/Chosen now\.$/)
    // The exported file is not what goes: the line under the switch says what does.
    expect(screen.queryByTestId('publish-file')).toBeNull()
    expect(words('publish-source')).toBe(AS_IT_STANDS)
    expect(words('publish-as')).toBe(
      'Anyone can play this and save the piece itself, with its recordings. It is shown as by Ada.',
    )
    expect(info('publish-piece')).toBe(
      `Puts the piece itself on ${PLACE.name}, as it stands at this press, with the cover and the text above. Anyone can play it there, and save it whole with its recordings. Delete, in the list under it, removes it again.`,
    )
    expect(undescribedControls(page.container)).toEqual([])
    expect(page.pack).not.toHaveBeenCalled()

    // Audio again: the exported file, as before.
    await press('publish-kind-audio')
    expect(isChosen('audio')).toBe(true)
    expect(screen.getByTestId('publish-file')).toBeTruthy()
    expect(words('publish-as')).toBe('Anyone can listen to this and save the file. It is shown as by Ada.')
  })

  it('needs no export: Publish can be pressed on a piece that was never exported', async () => {
    const fake = fakePublish()
    const page = await setup({ publish: fake, exported: null })
    expect(button('publish-piece').disabled).toBe(true)
    expect(words('publish-piece-note')).toBe('Export the piece first.')

    await press('publish-kind-playable')
    expect(button('publish-piece').disabled).toBe(false)
    expect(screen.queryByTestId('publish-piece-note')).toBeNull()
    expect(words('publish-source')).toBe(AS_IT_STANDS)

    await press('publish-piece')
    await run()
    expect(words('publish-stage')).toBe('Published')
    expect(fake.announced).toHaveLength(1)
    expect(fake.announced[0].kind).toBe('playable')
    expect(page.writeMp3).not.toHaveBeenCalled()

    // Audio still waits for its export.
    await press('publish-kind-audio')
    expect(button('publish-piece').disabled).toBe(true)
    expect(words('publish-piece-note')).toBe('Export the piece first.')
  })

  it('puts the piece together at the press, sends it, and ends on its address, with the piece in the list as Playable', async () => {
    const fake = fakePublish({ published: 1 })
    fake.state.holding = true
    const page = await setup({ publish: fake, pieceBytes: 20 * MB })
    await press('publish-kind-playable')
    await press('publish-piece')
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(words('publish-stage')).toBe('Sending 0 MB of 20 MB')
    expect(fake.announced[0]).toMatchObject({ kind: 'playable', durationSec: PASS_SEC, byteSize: 20 * MB, wave: [] })
    // The publish goes on as it was pressed: the choice waits for it.
    expect(kind('audio').disabled).toBe(true)
    expect(kind('playable').disabled).toBe(true)
    expect(info('publish-kind-audio')).toMatch(/A publish is running, and goes on as it was pressed/)
    expect(words('publish-piece-note')).toBe('A publish is running.')
    expect(undescribedControls(page.container)).toEqual([])

    await page.release()
    expect(words('publish-stage')).toBe('Sending 8 MB of 20 MB')
    fake.state.holding = false
    await page.release()
    await run()
    expect(words('publish-stage')).toBe('Published')
    expect(words('publish-address')).toBe(addressOf(fake.announced[0].uid))
    expect(kind('audio').disabled).toBe(false)
    expect(isChosen('playable')).toBe(true)

    // It heads the list, with its kind where the recording under it has its length.
    const rows = screen.getAllByTestId('published-piece')
    expect(rows).toHaveLength(2)
    expect(rows[0].textContent).toContain('Playable · 7 October 2026')
    expect(rows[0].textContent).not.toContain('0:32')
    expect(rows[1].textContent).toContain('4:10 · 1 October 2026')
    const takeDown = screen.getAllByTestId('published-take-down')
    expect(takeDown[0].getAttribute('data-lm-info')).toContain('its page, its file and its covers are removed')
    expect(takeDown[1].getAttribute('data-lm-info')).toContain('its page, its audio and its covers are removed')
    await doing(() => fireEvent.click(takeDown[0]))
    expect(info('published-yes')).toContain('with its file and its covers')
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('says it is putting the piece together while it does, in the header too with the page shut', async () => {
    let finish: (bytes: Uint8Array) => void = () => {}
    const page = await setup({ packs: () => new Promise<Uint8Array>((resolve) => (finish = resolve)) })
    await press('publish-kind-playable')
    await press('publish-piece')
    expect(words('publish-stage')).toBe('Putting the piece together')
    expect(button('publish-piece').disabled).toBe(true)
    expect(kind('audio').disabled).toBe(true)
    expect(screen.queryByTestId('publish-progress')).toBeNull()
    expect(screen.queryByTestId('publish-encoded')).toBeNull()

    await page.shut()
    expect(words('publish-note')).toBe('Publish: putting the piece together')
    expect(info('publish-note')).toBe(`Where the publish to ${PLACE.name} is. It carries on with the panel shut. ${OPENS}`)

    await doing(() => finish(new Uint8Array(2 * MB)))
    await run()
    expect(words('publish-note')).toBe('Published: the address is under Export, Publish')
    expect(info('publish-note')).toBe(`The piece is on ${PLACE.name}, for anyone to play. ${OPENS} Its address is there.`)
    expect(undescribedControls(page.container)).toEqual([])

    await page.show()
    expect(words('publish-stage')).toBe('Published')
    expect(words('publish-address')).toBe(addressOf(page.fake.announced[0].uid))
  })

  it('says in the top bar that a piece put together with the page shut was too large, where nothing else would', async () => {
    let finish: (bytes: Uint8Array) => void = () => {}
    const fake = fakePublish()
    const page = await setup({ publish: fake, packs: () => new Promise<Uint8Array>((resolve) => (finish = resolve)) })
    await press('publish-kind-playable')
    await press('publish-piece')
    await page.shut()
    expect(words('publish-note')).toBe('Publish: putting the piece together')

    await doing(() => finish(new Uint8Array(61 * MB)))
    expect(words('publish-note')).toMatch(/^As a playable piece this is 61 MB/)
    const note = screen.getByTestId('publish-note')
    expect(note.getAttribute('role')).toBe('status')
    expect(note.className).toContain('text-al-danger')
    expect(info('publish-note')).toBe(`Why nothing was sent to ${PLACE.name}. ${OPENS}`)
    expect(fake.announced).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    // Looked at, the line under Publish has it, and the top bar lets go of it.
    await page.show()
    expect(screen.queryByTestId('publish-note')).toBeNull()
    expect(words('publish-piece-note')).toMatch(/^As a playable piece this is 61 MB/)
    await page.shut()
    expect(screen.queryByTestId('publish-note')).toBeNull()
  })

  it('says why the piece could not be put together, and lets Publish be pressed again', async () => {
    const why =
      "The piece's file carries the audio of its sounds, and “Rain on glass” has none here. Open the folder it is in, or take it out of the piece, and try again."
    const fake = fakePublish()
    let fails = true
    const page = await setup({
      publish: fake,
      packs: async () => {
        if (fails) throw new Error(why)
        return new Uint8Array(2 * MB)
      },
    })
    await press('publish-kind-playable')
    await press('publish-piece')
    expect(words('publish-error')).toBe(why)
    expect(fake.announced).toHaveLength(0)
    expect(button('publish-piece').disabled).toBe(false)
    expect(kind('audio').disabled).toBe(false)

    fails = false
    await press('publish-piece')
    await run()
    expect(words('publish-stage')).toBe('Published')
    expect(page.pack).toHaveBeenCalledTimes(2)
  })

  it('stops on a piece too large to publish with the line under Publish, until Audio is chosen or the piece is changed', async () => {
    const fake = fakePublish()
    const page = await setup({ publish: fake, pieceBytes: 61 * MB })
    await press('publish-kind-playable')
    await press('publish-piece')
    const tooLarge = `As a playable piece this is 61 MB, with the audio of its recordings and sounds, and a piece on ${PLACE.name} is 60 MB at most. Publish it as audio, or take recordings out of the piece.`
    expect(words('publish-piece-note')).toBe(tooLarge)
    expect(info('publish-piece')).toBe(tooLarge)
    expect(button('publish-piece').disabled).toBe(true)
    expect(words('publish-stage')).toBe('')
    expect(fake.announced).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    // It was said on the page, with the page on screen: shut, the top bar has nothing to add.
    await page.shut()
    expect(screen.queryByTestId('publish-note')).toBeNull()
    await page.show()
    expect(words('publish-piece-note')).toBe(tooLarge)

    // Changed, the piece may be another size: Publish can be pressed, and looks again.
    await page.edit()
    expect(button('publish-piece').disabled).toBe(false)
    expect(screen.queryByTestId('publish-piece-note')).toBeNull()
    await press('publish-piece')
    expect(words('publish-piece-note')).toBe(tooLarge)
    expect(page.pack).toHaveBeenCalledTimes(2)

    // As audio the exported MP3 goes, which is small enough.
    await press('publish-kind-audio')
    expect(button('publish-piece').disabled).toBe(false)
    expect(screen.queryByTestId('publish-piece-note')).toBeNull()
    await press('publish-piece')
    await run()
    expect(words('publish-stage')).toBe('Published')
    expect(fake.announced[0].kind).toBe('audio')
  })
})

describe('a piece published as both', () => {
  const kind = (which: PublishKind) => screen.getByTestId(`publish-kind-${which}`) as HTMLButtonElement
  const isChosen = (which: PublishKind) => kind(which).getAttribute('aria-checked') === 'true'
  const before = (first: HTMLElement, second: HTMLElement): boolean =>
    Boolean(first.compareDocumentPosition(second) & Node.DOCUMENT_POSITION_FOLLOWING)
  const ONE_PIECE =
    'One piece is published that is both: the piece as it stands, with its recordings and audio files, for whoever opens it to play live, and the exported file beside it to listen to.'
  const ANYONE_BOTH = 'Anyone can play this or listen to it, and save the recording and the piece itself, with its recordings.'
  /** What the limits say of a piece that is too large as the two files together. */
  const tooLarge = (megabytes: number): string =>
    `As both this is ${megabytes} MB, the piece with the audio of its recordings and sounds and the exported MP3 beside it, and a piece on ${PLACE.name} is 60 MB at most. Publish it as audio, or take recordings out of the piece.`

  it('says that the two go as one piece, over the exported file, and that anyone can play it or listen to it and save both', async () => {
    const page = await setup()
    await press('publish-kind-both')
    expect(isChosen('both')).toBe(true)
    expect(isChosen('audio')).toBe(false)
    expect(isChosen('playable')).toBe(false)
    expect(info('publish-kind-both')).toMatch(/Chosen now\.$/)
    expect(info('publish-kind-audio')).not.toMatch(/Chosen now/)

    // The line that says what both is stands over the exported file, which is shown as it is for audio.
    expect(words('publish-both')).toBe(ONE_PIECE)
    const file = screen.getByTestId('publish-file')
    expect(file.textContent).toBe('ambient-town-2026-10-07-0636.mp36:01 · 3 MB')
    expect(before(kind('both').parentElement!, screen.getByTestId('publish-both'))).toBe(true)
    expect(before(screen.getByTestId('publish-both'), file)).toBe(true)
    expect(before(file, screen.getByTestId('publish-piece'))).toBe(true)
    expect(screen.queryByTestId('publish-source')).toBeNull()

    expect(words('publish-as')).toBe(`${ANYONE_BOTH} It is shown as by Ada.`)
    expect(before(screen.getByTestId('publish-as'), screen.getByTestId('publish-piece'))).toBe(true)
    expect(button('publish-piece').disabled).toBe(false)
    expect(screen.queryByTestId('publish-piece-note')).toBeNull()
    expect(info('publish-piece')).toBe(
      `Puts the piece itself on ${PLACE.name}, as it stands at this press, with ambient-town-2026-10-07-0636.mp3 beside it and the cover and the text above. Anyone can play it there or listen to it, and save both. Delete, in the list under it, removes it again.`,
    )
    expect(undescribedControls(page.container)).toEqual([])
    // Nothing is put together or written until Publish is pressed.
    expect(page.pack).not.toHaveBeenCalled()
    expect(page.writeMp3).not.toHaveBeenCalled()

    // Playable has its own line and no file, and audio the file alone.
    await press('publish-kind-playable')
    expect(screen.queryByTestId('publish-both')).toBeNull()
    expect(screen.queryByTestId('publish-file')).toBeNull()
    await press('publish-kind-audio')
    expect(screen.queryByTestId('publish-both')).toBeNull()
    expect(screen.getByTestId('publish-file')).toBeTruthy()
    expect(words('publish-as')).toBe('Anyone can listen to this and save the file. It is shown as by Ada.')
  })

  it('says under whose name it is shown only once the account has one, as the other two do', async () => {
    const page = await setup({ publish: fakePublish({ name: null }) })
    await press('publish-kind-both')
    expect(button('publish-piece').disabled).toBe(true)
    expect(words('publish-as')).toContain('Settings, Account')
    expect(words('publish-as')).not.toContain('Anyone can')

    await page.name('Ada')
    expect(button('publish-piece').disabled).toBe(false)
    expect(words('publish-as')).toBe(`${ANYONE_BOTH} It is shown as by Ada.`)
  })

  it('waits for the export as audio does: Publish is held back until the piece is exported, and says to export it first', async () => {
    const fake = fakePublish()
    const page = await setup({ publish: fake, exported: null })
    await press('publish-kind-both')
    expect(button('publish-piece').disabled).toBe(true)
    expect(words('publish-piece-note')).toBe('Export the piece first.')
    expect(info('publish-piece')).toBe(
      'Nothing is exported yet, so there is no file to publish. Export the piece first, under Export in this panel: what is published is the exported file, as it was set and heard there.',
    )
    // The line says what both is. There is no file to show under it, and no WAV to write an MP3 from.
    expect(words('publish-both')).toBe(ONE_PIECE)
    expect(screen.queryByTestId('publish-file')).toBeNull()
    expect(screen.queryByTestId('publish-source')).toBeNull()
    expect(words('publish-stage')).toBe('')
    expect(undescribedControls(page.container)).toEqual([])

    await press('publish-piece')
    expect(fake.announced).toHaveLength(0)
    expect(page.pack).not.toHaveBeenCalled()
    expect(page.writeMp3).not.toHaveBeenCalled()

    // Playable alone waits for no export, and both does.
    await press('publish-kind-playable')
    expect(button('publish-piece').disabled).toBe(false)
    await press('publish-kind-both')
    expect(button('publish-piece').disabled).toBe(true)

    // The piece is exported: Publish can be pressed, and says what goes beside the piece.
    await page.exports([mp3(5 * MB)])
    expect(button('publish-piece').disabled).toBe(false)
    expect(screen.queryByTestId('publish-piece-note')).toBeNull()
    expect(words('publish-file')).toBe('ambient-town-2026-10-07-0636.mp36:01 · 5 MB')
    expect(info('publish-piece')).toMatch(/with ambient-town-2026-10-07-0636\.mp3 beside it/)
  })

  it('says the MP3 is written from the exported WAV first, under the line that says the two go as one', async () => {
    const page = await setup({ exported: [wav(20 * MB)] })
    await press('publish-kind-both')
    expect(words('publish-both')).toBe(ONE_PIECE)
    expect(words('publish-source')).toBe(
      'The export is a WAV, and a published piece is an MP3. Publish writes the MP3 from it first: the same sound, its peaks kept a decibel under full scale as an exported MP3’s are.',
    )
    expect(before(screen.getByTestId('publish-both'), screen.getByTestId('publish-source'))).toBe(true)
    expect(screen.queryByTestId('publish-file')).toBeNull()
    expect(button('publish-piece').disabled).toBe(false)
    expect(info('publish-piece')).toBe(
      `Puts the piece itself on ${PLACE.name}, as it stands at this press, with the MP3 written from the exported WAV beside it and the cover and the text above. Anyone can play it there or listen to it, and save both. Delete, in the list under it, removes it again.`,
    )
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('puts the piece together, sends the two as one piece and ends on its address, with the piece in the list as Playable with its length', async () => {
    const fake = fakePublish({ published: 1 })
    fake.state.holding = true
    const page = await setup({ publish: fake, pieceBytes: 20 * MB })
    await press('publish-kind-both')
    await press('publish-piece')
    expect(page.pack).toHaveBeenCalledTimes(1)
    // The export has its MP3: nothing is written for the publish.
    expect(page.writeMp3).not.toHaveBeenCalled()
    // One piece, a playable one, as long as its recording: the two files are counted together.
    expect(fake.announced).toHaveLength(1)
    expect(fake.announced[0]).toMatchObject({
      kind: 'playable',
      byteSize: 20 * MB,
      audioByteSize: 3 * MB,
      durationSec: 361.2,
      wave: WAVE,
    })
    expect(words('publish-stage')).toBe('Sending 0 MB of 23 MB')
    const progress = screen.getByTestId('publish-progress') as HTMLProgressElement
    expect(progress.max).toBe(23 * MB)
    expect(progress.value).toBe(0)
    // The publish goes on as it was pressed: the choice waits for it.
    for (const which of ['audio', 'playable', 'both'] as const) expect(kind(which).disabled, which).toBe(true)
    expect(info('publish-kind-both')).toMatch(/Chosen now\. A publish is running, and goes on as it was pressed/)
    expect(words('publish-piece-note')).toBe('A publish is running.')
    expect(undescribedControls(page.container)).toEqual([])

    await page.release()
    expect(words('publish-stage')).toBe('Sending 8 MB of 23 MB')
    expect((screen.getByTestId('publish-progress') as HTMLProgressElement).value).toBe(8 * MB)
    fake.state.holding = false
    await page.release()
    await run()
    expect(words('publish-stage')).toBe('Published')
    const { uid } = fake.announced[0]
    expect(words('publish-address')).toBe(addressOf(uid))
    expect((screen.getByTestId('publish-open') as HTMLAnchorElement).getAttribute('href')).toBe(addressOf(uid))
    expect(kind('audio').disabled).toBe(false)
    expect(isChosen('both')).toBe(true)
    // It is one of the account's pieces, and holds the two files.
    expect(words('publish-room')).toContain('2 of 20 pieces')
    expect(words('publish-room')).toContain('33 MB of 250 MB')

    // It heads the list as a playable piece, with the length of its recording where one with none has no length.
    const rows = screen.getAllByTestId('published-piece')
    expect(rows).toHaveLength(2)
    expect(rows[0].textContent).toContain('Low tide')
    expect(rows[0].querySelector('.al-panel__note')!.textContent).toBe('Playable · 6:01 · 7 October 2026')
    expect(rows[1].querySelector('.al-panel__note')!.textContent).toBe('4:10 · 1 October 2026')
    const takeDown = screen.getAllByTestId('published-take-down')
    expect(takeDown[0].getAttribute('data-lm-info')).toBe(
      `Deletes “Low tide” from ${PLACE.name}, after asking: its page, its file, its audio and its covers are removed, and its address stops working. It cannot be undone.`,
    )
    expect(takeDown[1].getAttribute('data-lm-info')).toContain('its page, its audio and its covers are removed')
    expect(undescribedControls(page.container)).toEqual([])

    // Delete asks as it does of any piece, and says of this one that both files go.
    await doing(() => fireEvent.click(takeDown[0]))
    expect(words('published-ask')).toContain(`“Low tide” comes off ${PLACE.name}, and its address stops working. Delete it?`)
    expect(info('published-yes')).toBe(
      `Removes “Low tide” from ${PLACE.name}, with its file, its audio and its covers. Its address stops working at once. This cannot be undone: published again, the piece has a new address.`,
    )
    expect(fake.taken).toEqual([])
    expect(undescribedControls(page.container)).toEqual([])

    await press('published-yes')
    expect(fake.taken).toEqual([uid])
    expect(screen.getAllByTestId('published-piece')).toHaveLength(1)
    expect(words('publish-room')).toContain('1 of 20 pieces')
    expect(words('publish-room')).toContain('10 MB of 250 MB')
    // The address of a piece that is gone is not shown as where it is.
    expect(screen.queryByTestId('publish-address')).toBeNull()
  })

  it('says it is putting the piece together, then that it writes the MP3 from an exported WAV, then how much of the two is sent', async () => {
    const fake = fakePublish()
    fake.state.holding = true
    let together: (bytes: Uint8Array) => void = () => {}
    let finish: (file: RenderedFile) => void = () => {}
    const page = await setup({
      publish: fake,
      exported: [wav(20 * MB)],
      packs: () => new Promise<Uint8Array>((resolve) => (together = resolve)),
      written: () => new Promise<RenderedFile>((resolve) => (finish = resolve)),
    })
    await press('publish-kind-both')
    await press('publish-piece')
    expect(words('publish-stage')).toBe('Putting the piece together')
    expect(button('publish-piece').disabled).toBe(true)
    expect(page.writeMp3).not.toHaveBeenCalled()

    await doing(() => together(new Uint8Array(2 * MB)))
    expect(words('publish-stage')).toBe('Writing the MP3')
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    await page.progress(0.4)
    expect((screen.getByTestId('publish-encoded') as HTMLProgressElement).value).toBeCloseTo(0.4)
    expect(fake.announced).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    await page.progress(null)
    await doing(() => finish(mp3(20 * MB)))
    expect(words('publish-stage')).toBe('Sending 0 MB of 22 MB')
    expect(fake.announced[0]).toMatchObject({ kind: 'playable', byteSize: 2 * MB, audioByteSize: 20 * MB })
    // The MP3 is kept with the export's files: it is the file this side shows from now on, under the same line.
    expect(words('publish-both')).toBe(ONE_PIECE)
    expect(words('publish-file')).toBe('ambient-town-2026-10-07-0636.mp36:01 · 20 MB')
    expect(screen.queryByTestId('publish-source')).toBeNull()

    fake.state.holding = false
    await page.release()
    await run()
    expect(words('publish-stage')).toBe('Published')
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(screen.getAllByTestId('published-piece')[0].querySelector('.al-panel__note')!.textContent).toBe('Playable · 6:01 · 7 October 2026')
  })

  it('stops on an exported file that clips once the piece is put together, and sends the two at Publish anyway', async () => {
    const fake = fakePublish()
    // A peak of 1.2 is 1.6 dB over full scale.
    const page = await setup({ publish: fake, exported: [mp3(3 * MB, 1.2)] })
    await press('publish-kind-both')
    await press('publish-piece')
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(words('publish-stage')).toBe('Clips')
    expect(words('publish-clipped')).toBe(
      'ambient-town-2026-10-07-0636.mp3 clips by 1.6 dB. Export again with the master lower, or publish it as it is.',
    )
    expect(fake.announced).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    await press('publish-anyway')
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(fake.announced.map((piece) => [piece.kind, piece.byteSize, piece.audioByteSize])).toEqual([['playable', 2 * MB, 3 * MB]])
    expect(words('publish-stage')).toBe('Published')
    expect(screen.queryByTestId('publish-clipped')).toBeNull()
    expect(screen.queryByTestId('publish-anyway')).toBeNull()
  })

  it('stops on two files too large together with the line under Publish, until Audio is chosen or the piece is changed', async () => {
    const fake = fakePublish()
    // 58 MB of the piece and 3 MB of the MP3: each fits in a piece, and the two do not.
    const page = await setup({ publish: fake, pieceBytes: 58 * MB })
    await press('publish-kind-both')
    await press('publish-piece')
    expect(words('publish-piece-note')).toBe(tooLarge(61))
    expect(info('publish-piece')).toBe(tooLarge(61))
    expect(button('publish-piece').disabled).toBe(true)
    expect(words('publish-stage')).toBe('')
    expect(fake.announced).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    // It was said on the page, with the page on screen: shut, the top bar has nothing to add.
    await page.shut()
    expect(screen.queryByTestId('publish-note')).toBeNull()
    await page.show()
    expect(words('publish-piece-note')).toBe(tooLarge(61))

    // Changed, the piece may be another size: Publish can be pressed, and looks again.
    await page.edit()
    expect(button('publish-piece').disabled).toBe(false)
    expect(screen.queryByTestId('publish-piece-note')).toBeNull()
    await press('publish-piece')
    expect(words('publish-piece-note')).toBe(tooLarge(61))
    expect(page.pack).toHaveBeenCalledTimes(2)

    // As audio the exported MP3 goes alone, which is small enough.
    await press('publish-kind-audio')
    expect(button('publish-piece').disabled).toBe(false)
    expect(screen.queryByTestId('publish-piece-note')).toBeNull()
    await press('publish-piece')
    await run()
    expect(words('publish-stage')).toBe('Published')
    expect(fake.announced.map((piece) => [piece.kind, piece.audioByteSize])).toEqual([['audio', null]])
  })

  it('holds Publish back on an exported MP3 that is too large by itself, with the line audio has for it, and puts nothing together', async () => {
    const fake = fakePublish()
    const page = await setup({ publish: fake, exported: [mp3(61 * MB)] })
    const tooLargeAlone = `ambient-town-2026-10-07-0636.mp3 is 61 MB, and a piece on ${PLACE.name} is 60 MB at most. Export the piece with fewer passes and publish that.`
    await press('publish-kind-both')

    // It is said before any press: the piece's own file could only add to it.
    expect(words('publish-piece-note')).toBe(tooLargeAlone)
    expect(info('publish-piece')).toBe(tooLargeAlone)
    expect(button('publish-piece').disabled).toBe(true)
    expect(page.pack).not.toHaveBeenCalled()
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.announced).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])
    // Nothing was pressed and nothing put together: shut, the top bar has nothing to say of it.
    await page.shut()
    expect(screen.queryByTestId('publish-note')).toBeNull()
    await page.show()
    expect(words('publish-piece-note')).toBe(tooLargeAlone)

    // Audio says the same of the same file, and Playable alone waits for no MP3.
    await press('publish-kind-audio')
    expect(words('publish-piece-note')).toBe(tooLargeAlone)
    await press('publish-kind-playable')
    expect(screen.queryByTestId('publish-piece-note')).toBeNull()
    expect(button('publish-piece').disabled).toBe(false)

    // An export of a WAV alone that is too long for its MP3 to fit: said by its length, with no MP3 written to find out.
    await press('publish-kind-both')
    await page.exports([{ ...wav(1 * MB), durationSec: 41 * 60 }])
    const tooLong = `At 41:00 the MP3 would be about 94 MB, and a piece on ${PLACE.name} is 60 MB at most. Export the piece with fewer passes and publish that.`
    expect(words('publish-piece-note')).toBe(tooLong)
    expect(button('publish-piece').disabled).toBe(true)
    expect(page.pack).not.toHaveBeenCalled()
    expect(page.writeMp3).not.toHaveBeenCalled()
  })

  it('says in the top bar that the two were too large together, when they were put together with the page shut', async () => {
    let finish: (bytes: Uint8Array) => void = () => {}
    const fake = fakePublish()
    const page = await setup({ publish: fake, packs: () => new Promise<Uint8Array>((resolve) => (finish = resolve)) })
    await press('publish-kind-both')
    await press('publish-piece')
    await page.shut()
    expect(words('publish-note')).toBe('Publish: putting the piece together')

    await doing(() => finish(new Uint8Array(58 * MB)))
    expect(words('publish-note')).toBe(tooLarge(61))
    const note = screen.getByTestId('publish-note')
    expect(note.getAttribute('role')).toBe('status')
    expect(note.getAttribute('title')).toBe(tooLarge(61))
    expect(note.className).toContain('text-al-danger')
    expect(info('publish-note')).toBe(`Why nothing was sent to ${PLACE.name}. ${OPENS}`)
    expect(fake.announced).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    // Looked at, the line under Publish has it, and the top bar lets go of it.
    await page.show()
    expect(screen.queryByTestId('publish-note')).toBeNull()
    expect(words('publish-piece-note')).toBe(tooLarge(61))
    expect(isChosen('both')).toBe(true)
    await page.shut()
    expect(screen.queryByTestId('publish-note')).toBeNull()
  })

  it('says nothing in the top bar once the question about a file that clips is taken back with the export, as it says nothing for audio', async () => {
    for (const which of ['audio', 'both'] as const) {
      const page = await setup({ exported: [mp3(3 * MB, 1.2)] })
      await press(`publish-kind-${which}`)
      await press('publish-piece')
      await page.shut()
      expect(words('publish-note'), which).toBe('Clips by 1.6 dB: open Export, Publish to publish it anyway')

      // Another piece takes the field, and the export goes with it: there is no file left to ask about.
      await page.exports(null)
      expect(screen.queryByTestId('publish-note')?.textContent, which).toBeUndefined()
      cleanup()
    }
  })

  it('says in the top bar how much of the two is sent with the page shut, and at the end that anyone can play the piece or listen to it', async () => {
    const fake = fakePublish()
    fake.state.holding = true
    const page = await setup({ publish: fake })
    await press('publish-kind-both')
    await press('publish-piece')
    expect(screen.queryByTestId('publish-note')).toBeNull()

    await page.shut()
    // 2 MB of the piece and 3 MB of the MP3.
    expect(words('publish-note')).toBe('Publish: sending 0 MB of 5 MB')
    expect(info('publish-note')).toBe(`Where the publish to ${PLACE.name} is. It carries on with the panel shut. ${OPENS}`)
    await page.release()
    expect(words('publish-note')).toBe('Publish: sending 2 MB of 5 MB')

    fake.state.holding = false
    await page.release()
    await run()
    expect(words('publish-note')).toBe('Published: the address is under Export, Publish')
    expect(info('publish-note')).toBe(
      `The piece is on ${PLACE.name}, for anyone to play or listen to. ${OPENS} Its address is there.`,
    )
    expect(screen.getByTestId('publish-note').className).not.toContain('text-al-danger')
    expect(undescribedControls(page.container)).toEqual([])

    await page.show()
    expect(screen.queryByTestId('publish-note')).toBeNull()
    expect(words('publish-address')).toBe(addressOf(fake.announced[0].uid))
  })
})

describe('one transfer at a time', () => {
  it('holds Publish back while an upload to SoundCloud runs, and says why', async () => {
    const fake = fakePublish()
    const page = await setup({ soundcloud: CONNECTED, publish: fake })
    await press('soundcloud-upload')
    expect(words('soundcloud-stage')).toBe('Sending 0 of 3 MB')

    await press('destination-place')
    expect(button('publish-piece').disabled).toBe(true)
    expect(info('publish-piece')).toMatch(/upload is running/i)
    expect(words('publish-piece-note')).toMatch(/upload is running/i)
    await press('publish-piece')
    expect(fake.announced).toHaveLength(0)
    expect(page.writeMp3).not.toHaveBeenCalled()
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
  it('reads the stage while the page is not on screen, keeps the end, and goes when the page is shown on the place', async () => {
    const fake = fakePublish()
    fake.state.holding = true
    const page = await setup({ publish: fake })
    await press('publish-piece')
    // The page says it while it is on screen.
    expect(screen.queryByTestId('publish-note')).toBeNull()

    await page.shut()
    expect(screen.queryByTestId('publish-page')).toBeNull()
    const note = screen.getByTestId('publish-note')
    expect(note.getAttribute('role')).toBe('status')
    expect(note.textContent).toBe('Publish: sending 0 MB of 3 MB')
    expect(note.getAttribute('title')).toBe('Publish: sending 0 MB of 3 MB')
    // The way back is the Export cell and its Publish page: there is no cell of its own to send the person to.
    expect(info('publish-note')).toBe(`Where the publish to ${PLACE.name} is. It carries on with the panel shut. ${OPENS}`)
    expect(info('publish-note')).not.toMatch(/Upload|status bar/)
    expect(undescribedControls(page.container)).toEqual([])

    fake.state.holding = false
    await page.release()
    await run()
    expect(words('publish-note')).toBe('Published: the address is under Export, Publish')
    expect(info('publish-note')).toBe(
      `The piece is on ${PLACE.name}, for anyone to listen to. ${OPENS} Its address is there.`,
    )
    expect(screen.getByTestId('publish-note').className).not.toContain('text-al-danger')
    expect(undescribedControls(page.container)).toEqual([])

    await page.show()
    expect(screen.queryByTestId('publish-note')).toBeNull()
    expect(words('publish-address')).toBe(addressOf(fake.announced[0].uid))
  })

  it('says the MP3 is being written, then that the file clips and where it is published anyway', async () => {
    let finish: (file: RenderedFile) => void = () => {}
    const page = await setup({
      exported: [wav(20 * MB, 1.2)],
      written: () => new Promise<RenderedFile>((resolve) => (finish = resolve)),
    })
    await press('publish-piece')
    await page.shut()
    expect(words('publish-note')).toBe('Publish: writing the MP3')
    expect(info('publish-note')).toContain(OPENS)
    expect(undescribedControls(page.container)).toEqual([])

    // A peak of 1.2 is 1.6 dB over full scale.
    await doing(() => finish(mp3(3 * MB, 1.2)))
    const note = screen.getByTestId('publish-note')
    expect(note.textContent).toBe('Clips by 1.6 dB: open Export, Publish to publish it anyway')
    expect(info('publish-note')).toBe(
      `The exported file is over full scale, so nothing was sent. ${OPENS} Publish it as it is from there, or lower the master and export again.`,
    )
    expect(note.className).not.toContain('text-al-danger')
    expect(undescribedControls(page.container)).toEqual([])

    await page.show()
    expect(screen.queryByTestId('publish-note')).toBeNull()
    expect(button('publish-anyway').disabled).toBe(false)
  })

  it('keeps why a publish failed, in the danger tone', async () => {
    const fake = fakePublish()
    fake.state.holding = true
    const page = await setup({ publish: fake })
    await press('publish-piece')
    await page.shut()
    fake.state.holding = false
    fake.state.down = true
    await page.release()
    await run()
    const note = screen.getByTestId('publish-note')
    expect(note.textContent).toContain('The server could not be reached.')
    expect(note.className).toContain('text-al-danger')
    expect(info('publish-note')).toBe(`Why the publish to ${PLACE.name} stopped. ${OPENS} Try again from there.`)
    expect(undescribedControls(page.container)).toEqual([])
  })
})

describe("Find's command for the place", () => {
  it('shows the Publish page with the place chosen, whatever was chosen before', async () => {
    const page = await setup({ soundcloud: CONNECTED, remembered: 'soundcloud', open: false })
    const command = page.command('panel.publish')
    expect(command.title).toContain(PLACE.name)
    expect(command.group).toBe(page.command('panel.upload').group)
    // It is one more command: no other has its id or its name.
    expect(new Set(page.commands.map((each) => each.id)).size).toBe(page.commands.length)
    expect(new Set(page.commands.map((each) => each.title)).size).toBe(page.commands.length)
    expect(screen.queryByTestId('publish-page')).toBeNull()

    await doing(() => command.run())
    expect(screen.getByTestId('publish-page')).toBeTruthy()
    expect(chosen('place')).toBe(true)
    expect(button('publish-piece').disabled).toBe(false)

    // With the page on SoundCloud, it turns it to the place and leaves it on screen.
    await press('destination-soundcloud')
    await doing(() => page.command('panel.publish').run())
    expect(chosen('place')).toBe(true)
    expect(screen.getByTestId('publish-page')).toBeTruthy()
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

  it('has the switch on the Publish page of its Export panel, and the place behind the command in Find, in a build with no server', async () => {
    // SoundCloud was chosen on an earlier visit, in this browser.
    window.localStorage.setItem(DESTINATION_KEY, 'soundcloud')
    render(<Live samples={[]} />)

    // Find, opened with its key, and the command by its name.
    await act(async () => void fireEvent.keyDown(window, { key: 'k', ctrlKey: true }))
    const field = await waitFor(() => screen.getByTestId('command-palette-input'))
    await act(async () => void fireEvent.change(field, { target: { value: `show publish for ${PLACE.name}` } }))
    await act(async () => void fireEvent.keyDown(field, { key: 'Enter' }))

    // The Export panel opens, turned to its Publish page, and the page is turned to the place.
    const panel = await waitFor(() => screen.getByTestId('export-panel'))
    expect(panel.getAttribute('aria-label')).toBe('Export')
    expect(screen.getByTestId('export-page-publish').getAttribute('aria-checked')).toBe('true')
    expect(chosen('place')).toBe(true)
    // Nothing is exported on a page that was just opened, and the panel says so above the switch.
    const first = screen.getByTestId('publish-export-first')
    expect(
      first.compareDocumentPosition(screen.getByTestId('destination-place')) & Node.DOCUMENT_POSITION_FOLLOWING,
    ).toBeTruthy()
    expect(words('publish-unavailable')).toBe(NO_SERVER)
    expect(screen.getByTestId('publish-site').getAttribute('href')).toBe(PLACE_ADDRESS)

    // The other side is one press away, as it was before the switch.
    await act(async () => void fireEvent.click(screen.getByTestId('destination-soundcloud')))
    expect(chosen('soundcloud')).toBe(true)
    expect(screen.getByTestId('soundcloud-unavailable')).toBeTruthy()
    expect(screen.queryByTestId('publish-unavailable')).toBeNull()
  }, 60_000)
})
