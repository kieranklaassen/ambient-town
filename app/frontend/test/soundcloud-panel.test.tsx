// @vitest-environment jsdom
//
// The Publish page of the Export panel with SoundCloud chosen at its switch,
// and the note the header shows while the page is not on screen. The hook is
// the real one, and the Rails app is stood in for by a server in memory that
// keeps to the contract. The export is stood in for by the files it wrote:
// the page is handed one of them to send, or none while the piece is not
// exported.
//
// The page has two destinations, and every test here has SoundCloud chosen
// at the switch. `publish-panel.test.tsx` has the switch and the other side.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { act, cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { useMemo, useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { ExportResult, RenderedFile } from '@/pages/live/export-file'
import ExportPanel, { type ExportPage } from '@/pages/live/export-panel'
import { DEFAULT_EXPORT_SETTINGS } from '@/pages/live/export-settings'
import type { PublishServer } from '@/pages/live/publish/server'
import { usePublish, type PlayableSource, type PublishSource } from '@/pages/live/publish/use-publish'
import { ServerError, type Account } from '@/pages/live/saved-sessions'
import {
  COVER_GROUNDS,
  COVER_STYLES,
  COVER_TEXTURES,
  type CoverPalette,
  type CoverPiece,
} from '@/pages/live/soundcloud/cover-art'
import { recorder } from '@/pages/live/soundcloud/cover-testing'
import type {
  NewUpload,
  Sharing,
  SoundcloudServer,
  SoundcloudStatus,
  SoundcloudUpload,
} from '@/pages/live/soundcloud/server'
import PublishPage, { COVER_VIEW, SoundcloudNote } from '@/pages/live/soundcloud/soundcloud-panel'
import { pieceFacts, textFromFacts, type TextPiece, type TrackText } from '@/pages/live/soundcloud/track-text'
import {
  COVER_CHOICES_KEY,
  FIRST_COVER,
  useSoundcloud,
  type Soundcloud,
  type UploadSite,
} from '@/pages/live/soundcloud/use-soundcloud'
import { DESTINATION_KEY, useDestination } from '@/pages/live/upload-destination'
import type { SavedSessions } from '@/pages/live/use-saved-sessions'

import { undescribedControls } from './info-coverage'

const MB = 1024 * 1024
const LINK = 'https://soundcloud.com/kieran/low-tide'
const PROFILE = 'https://soundcloud.com/kieran'
const CALLBACK = 'https://ambient.town/soundcloud/callback'
const TOKEN = 'csrf-token-for-this-page'
const OWNER: Account = { email: 'kieran@example.com' }
const PASSWORD = 'ambient-town'
const SIGN_IN = 'Sign in to upload to SoundCloud.'
const NO_SERVER =
  'Uploading is done on ambient.town, signed in to your account. This copy of the app has no server to send it through. The cover and the text work here.'
const IN_THE_DESKTOP_APP =
  'Uploading is done on studio.example in a browser, signed in to your account. Save the piece here, open it there, export it and press Upload. The cover and the text work here.'
const SETUP = "Set SOUNDCLOUD_CLIENT_ID and SOUNDCLOUD_CLIENT_SECRET in the server's environment and restart it."
const RUNNING = 'An upload is running. Disconnect when it has finished.'
const CUT_OFF = 'The upload was cut off. Look on SoundCloud for the track before sending it again.'
const REFUSED = 'SoundCloud refused the track: the file is longer than your account has room for.'
/** What stands under Upload while the piece is not exported. */
const EXPORT_FIRST = 'Export the piece first.'
/** Where the header's notes say the rest is. */
const OPENS = 'Export, in the top bar, opens the panel, and Publish there shows it.'
/** What the files of an export are called, before what kind each is. */
const STEM = 'ambient-town-2026-10-02-0636'
/** The piece on the field, as a playable publish would take it. */
const NO_PIECE: PlayableSource = {
  field: 0,
  mark: 1,
  passSec: 32,
  pack: () => Promise.reject(new Error('Not in this test.')),
}

const CONNECTED: SoundcloudStatus = {
  configured: true,
  setup: null,
  redirectUri: CALLBACK,
  draft: true,
  connection: { username: 'kieran', permalinkUrl: PROFILE, needsReconnect: false },
  upload: null,
}

/** What the model answers a draft with. */
const DRAFTED: TrackText = {
  title: 'Rain over a held D',
  description: 'Slow rain on glass, a tape that never quite settles.',
  tags: ['ambient', 'rain', 'tape'],
}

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
  date: new Date(2026, 9, 2, 6, 36),
}

/** The text the facts alone give the piece. */
const WRITTEN = textFromFacts(pieceFacts(PIECE))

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

type Kind = 'wav' | 'mp3'

/** The WAV an export wrote: `size` bytes, its loudest sample `peak`. */
function wav(size: number, peak = 0.5): RenderedFile {
  return {
    blob: new Blob([new Uint8Array(size)], { type: 'audio/wav' }),
    name: `${STEM}.wav`,
    durationSec: 124.5,
    peak,
    wave: [],
  }
}

/** The MP3 an export wrote: the same sound in 400 KB. */
function mp3(peak = 0.5): RenderedFile {
  return {
    blob: new Blob([new Uint8Array(400_000)], { type: 'audio/mpeg' }),
    name: `${STEM}.mp3`,
    durationSec: 124.5,
    peak,
    wave: [],
  }
}

const kindOf = (file: RenderedFile): Kind => (file.name.endsWith('.mp3') ? 'mp3' : 'wav')

/** The files of an export as the Export panel has them, with what was measured of the sound; null for none. */
function resultOf(files: readonly RenderedFile[]): ExportResult | null {
  if (files.length === 0) return null
  const [{ durationSec, peak, wave }] = files
  return {
    files: files.map((file) => ({ format: kindOf(file), name: file.name, blob: file.blob })),
    settings: DEFAULT_EXPORT_SETTINGS,
    durationSec,
    fadeInLayers: 0,
    peak,
    truePeak: peak,
    integratedLufs: -16,
    wave,
    autoGainDb: null,
    tookMs: 1200,
    at: new Date(2026, 9, 2, 6, 36),
    silentNote: null,
    listenNote: null,
  }
}

/** An upload as Rails keeps it. */
function kept(patch: Partial<SoundcloudUpload> = {}): SoundcloudUpload {
  return {
    uid: 'earlier-0001',
    status: 'done',
    title: 'Low tide',
    description: 'An ambient piece.',
    tags: ['ambient'],
    sharing: 'private',
    byteSize: 20 * MB,
    bytesReceived: 20 * MB,
    durationSec: 124.5,
    permalinkUrl: null,
    cover: 'attached',
    error: null,
    canRetry: false,
    username: 'kieran',
    ...patch,
  }
}

const isActive = (upload: SoundcloudUpload): boolean => ['receiving', 'queued', 'sending'].includes(upload.status)

/** The SoundCloud side of the Rails app, as the contract has it. */
function fakeServer({
  status: first = CONNECTED,
  latest = null,
}: { status?: SoundcloudStatus; latest?: SoundcloudUpload | null } = {}) {
  const state = {
    /** The server cannot be reached. */
    down: false,
    status: first,
    /** What the status is refused with, when it is. */
    refusal: null as ServerError | null,
    /** Each slice, and each draft, waits to be let through. */
    holding: false,
    /** What the job makes of the upload, one step for each time it is read. */
    job: [] as Partial<SoundcloudUpload>[],
  }
  const uploads = new Map<string, SoundcloudUpload>()
  let latestUid = latest?.uid ?? null
  if (latest) uploads.set(latest.uid, latest)
  const created: NewUpload[] = []
  const retried: { uid: string; text: TrackText; sharing: Sharing }[] = []
  const waiting: (() => void)[] = []

  const reach = () => {
    if (state.down) throw new ServerError('The server could not be reached.', 0)
  }
  const held = async () => {
    if (state.holding) await new Promise<void>((resolve) => waiting.push(resolve))
  }
  const find = (uid: string): SoundcloudUpload => {
    const upload = uploads.get(uid)
    if (!upload) throw new ServerError('That upload is not in your account.', 404)
    return upload
  }
  const status = (): SoundcloudStatus => ({
    ...state.status,
    upload: latestUid === null ? null : { ...find(latestUid) },
  })

  const server: SoundcloudServer = {
    async status() {
      reach()
      if (state.refusal) throw state.refusal
      return status()
    },
    async disconnect() {
      reach()
      if ([...uploads.values()].some(isActive)) throw new ServerError(RUNNING, 409)
      state.status = { ...state.status, connection: null }
      return status()
    },
    async draft() {
      await held()
      reach()
      return DRAFTED
    },
    async create(upload) {
      reach()
      created.push(upload)
      const { cover, contentType: _contentType, ...fields } = upload
      uploads.set(upload.uid, {
        ...fields,
        status: 'receiving',
        bytesReceived: 0,
        permalinkUrl: null,
        cover: cover ? 'pending' : 'none',
        error: null,
        canRetry: false,
        username: state.status.connection?.username ?? null,
      })
      latestUid = upload.uid
      return { ...find(upload.uid) }
    },
    async sendSlice(uid, _offset, bytes) {
      await held()
      reach()
      const upload = find(uid)
      upload.bytesReceived += bytes.size
      if (upload.bytesReceived === upload.byteSize) upload.status = 'queued'
      return { ...upload }
    },
    async read(uid) {
      reach()
      const upload = find(uid)
      Object.assign(upload, state.job.shift() ?? {})
      return { ...upload }
    },
    async retry(uid, text, sharing) {
      reach()
      const upload = find(uid)
      retried.push({ uid, text, sharing })
      Object.assign(upload, text, { sharing, status: 'queued', error: null, canRetry: false })
      return { ...upload }
    },
  }

  return {
    server,
    state,
    created,
    retried,
    /** Lets the request that has waited longest through. */
    release: () => waiting.shift()?.(),
  }
}

type Fake = ReturnType<typeof fakeServer>

/** The published pieces' side of the Rails app. With SoundCloud chosen at the switch, nothing here asks it. */
const unasked = () => Promise.reject(new ServerError('Not in this test.', 500))
const PUBLISH_SERVER: PublishServer = { list: unasked, announce: unasked, sendSlice: unasked, takeDown: unasked }

/** The channel the callback page speaks on; nothing speaks on it here. */
class Channel {
  addEventListener() {}
  removeEventListener() {}
  close() {}
}

beforeEach(() => {
  vi.useFakeTimers()
  vi.stubGlobal('BroadcastChannel', Channel)
  // jsdom has no canvas: the cover cannot be painted unless a test hands it one.
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
  const meta = document.createElement('meta')
  meta.name = 'csrf-token'
  meta.content = TOKEN
  document.head.append(meta)
  // The person chose SoundCloud at the page's switch on an earlier visit.
  window.localStorage.setItem(DESTINATION_KEY, 'soundcloud')
})

afterEach(() => {
  cleanup()
  document.head.querySelector('meta[name="csrf-token"]')?.remove()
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
/** What the info view says of a control. */
const info = (testId: string): string => screen.getByTestId(testId).getAttribute('data-lm-info') ?? ''
const field = (testId: string) => screen.getByTestId(testId) as HTMLInputElement | HTMLTextAreaElement
const button = (testId: string) => screen.getByTestId(testId) as HTMLButtonElement

interface Setup {
  fake?: Fake | null
  signedIn?: boolean
  /** The files the last export wrote, in the order it wrote them: a WAV unless a test says otherwise, none for a piece that is not exported. */
  exported?: readonly RenderedFile[]
  /** The Publish page is on screen from the start. */
  shown?: boolean
  /**
   * The page stands in the Export panel itself, which starts shut and opens
   * on its Export page. Without it the page is mounted on its own, as the
   * panel would show it.
   */
  panel?: boolean
  /** With no server: the site that uploads, as the desktop app's shell names it. */
  site?: UploadSite
  /** With no server: the page is the desktop app's. */
  desktop?: boolean
}

/** The Publish page and the header's note on a page of their own, wired the way the live page wires them. */
async function setup({
  fake = fakeServer(),
  signedIn = true,
  exported = [wav(3 * MB)],
  shown = true,
  panel = false,
  site,
  desktop,
}: Setup = {}) {
  const held: {
    soundcloud: Soundcloud | null
    show: (shown: boolean) => void
    exportAs: (files: readonly RenderedFile[]) => void
  } = { soundcloud: null, show: () => {}, exportAs: () => {} }
  /** Hears which kind of file was asked for at the page's two cells. */
  const chose = vi.fn<(kind: Kind) => void>()

  function Page() {
    const [account, setAccount] = useState<Account | null>(signedIn ? OWNER : null)
    // Where the Export panel is: shut or open, and which of its two pages it shows.
    const [open, setOpen] = useState(shown && !panel)
    const [at, setAt] = useState<ExportPage>(panel ? 'export' : 'publish')
    const [files, setFiles] = useState(exported)
    const [kind, setKind] = useState<Kind>('wav')
    held.show = setOpen
    held.exportAs = setFiles
    // What goes up is a file of the last export: the WAV unless the MP3 was chosen, or the one there is.
    const file = files.find((each) => kindOf(each) === kind) ?? files[0] ?? null
    const soundcloud = useSoundcloud({
      server: fake?.server ?? null,
      site,
      desktop,
      signedIn: account !== null,
      onSignedOut: () => setAccount(null),
      file,
      piece: PIECE,
      cover: COVER,
      palette: GRAPHITE,
      storage: window.localStorage,
    })
    held.soundcloud = soundcloud
    const publishShown = open && at === 'publish'
    // The page's other side, publishing on the site's own public place, wired as the live page wires it.
    const [destination, chooseDestination] = useDestination(window.localStorage, soundcloud.connection !== null)
    const source = useMemo<PublishSource | null>(
      () =>
        files.length === 0
          ? null
          : {
              mp3: files.find((each) => kindOf(each) === 'mp3') ?? null,
              durationSec: files[0].durationSec,
              writeMp3: () => Promise.reject(new Error('Not in this test.')),
            },
      [files],
    )
    const publish = usePublish({
      server: fake ? PUBLISH_SERVER : null,
      site,
      desktop,
      signedIn: account !== null,
      accountName: account?.name ?? null,
      onSignedOut: () => setAccount(null),
      shown: publishShown && destination === 'place',
      exported: source,
      // Nothing here publishes a playable piece: the piece is never put together.
      piece: NO_PIECE,
      soundcloud,
    })
    // The account's side of the page, as far as the page's sign-in form uses it.
    const sessions: SavedSessions = {
      available: fake !== null,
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
    const page = (
      <PublishPage
        soundcloud={soundcloud}
        publish={publish}
        destination={destination}
        onDestination={chooseDestination}
        sessions={sessions}
        kinds={files.map(kindOf)}
        onKind={(next) => {
          chose(next)
          setKind(next)
        }}
        encodeProgress={null}
      />
    )
    return (
      <div data-lm-theme="graphite">
        <header className="al-bar">
          <SoundcloudNote soundcloud={soundcloud} panelOpen={publishShown && destination === 'soundcloud'} />
          {panel && (
            <ExportPanel
              open={open}
              onOpenChange={setOpen}
              enabled
              settings={DEFAULT_EXPORT_SETTINGS}
              onSettingsChange={() => {}}
              progress={null}
              startedAt={null}
              result={resultOf(files)}
              error={null}
              onExport={() => {}}
              onSave={() => {}}
              sampleRate={48000}
              page={at}
              onPageChange={setAt}
              publish={page}
            />
          )}
        </header>
        {!panel && publishShown && page}
      </div>
    )
  }

  const view = render(<Page />)
  await run()
  return {
    fake,
    chose,
    container: view.container,
    /** The hook's latest value. */
    get soundcloud(): Soundcloud {
      if (!held.soundcloud) throw new Error('the page has not rendered')
      return held.soundcloud
    },
    /** Puts the Publish page on screen, or takes it off, as the Export panel does when it is opened and shut. */
    show: (shown: boolean) => doing(() => held.show(shown)),
    /** The piece is exported, to these files. */
    exportAs: (files: readonly RenderedFile[]) => doing(() => held.exportAs(files)),
    /** Lets one waiting request through and what follows from it happen. */
    release: () => doing(() => fake?.release()),
  }
}

/** A canvas that can be drawn on and saved. */
function canvasThatDraws() {
  const context = new Proxy({}, { get: () => () => {}, set: () => true }) as CanvasRenderingContext2D
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(context)
  vi.spyOn(HTMLCanvasElement.prototype, 'toBlob').mockImplementation((callback, type) =>
    callback(new Blob(['jpeg'], { type })),
  )
}

/** The cover and the words are there whatever the state: they need no SoundCloud. */
function expectCoverAndText() {
  expect(screen.getByTestId('soundcloud-cover').tagName).toBe('CANVAS')
  expect(field('soundcloud-title').value).toBe(WRITTEN.title)
  expect(field('soundcloud-description').value).toBe(WRITTEN.description)
  expect(field('soundcloud-tags').value).toBe(WRITTEN.tags.join(', '))
  expect(button('soundcloud-another').disabled).toBe(false)
  expect(button('soundcloud-download-cover').disabled).toBe(false)
  expect(button('soundcloud-copy').disabled).toBe(false)
}

describe('in the Export panel', () => {
  it('is the Publish page: shown by the cell at the top of the panel, and gone with it', async () => {
    const page = await setup({ panel: true, exported: [] })
    expect(screen.queryByTestId('export-panel')).toBeNull()
    expect(screen.queryByTestId('destination-soundcloud')).toBeNull()

    // The panel opens on the export, which comes first.
    await press('export')
    expect(screen.getByTestId('export-panel').getAttribute('role')).toBe('dialog')
    expect(button('export-page-export').getAttribute('aria-checked')).toBe('true')
    expect(screen.queryByTestId('destination-soundcloud')).toBeNull()
    expect(screen.queryByTestId('soundcloud-cover')).toBeNull()

    await press('export-page-publish')
    expect(button('export-page-publish').getAttribute('aria-checked')).toBe('true')
    // The page has no panel of its own: it stands in this one, under what the panel says of the export.
    const first = screen.getByTestId('publish-export-first')
    const pageSwitch = screen.getByTestId('destination-soundcloud')
    expect(screen.getByTestId('export-panel').contains(pageSwitch)).toBe(true)
    expect(first.compareDocumentPosition(pageSwitch) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(pageSwitch.getAttribute('aria-checked')).toBe('true')
    expectCoverAndText()
    expect(words('soundcloud-account')).toBe('Connected as kieran')
    // The panel says at the top of the page that nothing is exported, and the page says it under Upload.
    expect(words('soundcloud-upload-note')).toBe(EXPORT_FIRST)
    expect(undescribedControls(page.container)).toEqual([])

    await press('export-page-export')
    expect(screen.queryByTestId('destination-soundcloud')).toBeNull()
    expect(screen.queryByTestId('soundcloud-cover')).toBeNull()

    await press('export-page-publish')
    expect(screen.getByTestId('soundcloud-cover')).toBeTruthy()
    await press('export')
    expect(screen.queryByTestId('export-panel')).toBeNull()
    expect(screen.queryByTestId('soundcloud-cover')).toBeNull()
  })

  it('comes up from Publish under the exported files, names the one that goes up, and sends nothing yet', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, panel: true, exported: [wav(3 * MB), mp3()] })
    await press('export')
    expect(screen.getAllByTestId('export-file')).toHaveLength(2)
    expect(screen.queryByTestId('soundcloud-file')).toBeNull()

    await press('export-publish')
    expect(button('export-page-publish').getAttribute('aria-checked')).toBe('true')
    // The files the export wrote are there again, and under them the one of the two that goes up.
    expect(screen.getAllByTestId('export-file')).toHaveLength(2)
    expect(words('soundcloud-file')).toContain(`${STEM}.wav`)
    expect(button('soundcloud-upload').disabled).toBe(false)
    expect(fake.created).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    // One upload at a time: while it runs, the other file cannot be chosen over it.
    fake.state.holding = true
    await press('soundcloud-upload')
    expect(fake.created).toHaveLength(1)
    expect(button('soundcloud-file-wav').disabled).toBe(true)
    expect(button('soundcloud-file-mp3').disabled).toBe(true)
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('starts the focus in the sign-in while nobody is signed in', async () => {
    await setup({ panel: true, signedIn: false })
    await press('export')
    await press('export-page-publish')
    // The sign-in is what the page is waiting for, so the focus starts there.
    expect(document.activeElement).toBe(screen.getByTestId('sign-in-email'))
  })

  it('starts the focus in the title, and never on Disconnect or on the cell that turns the panel back', async () => {
    await setup({ panel: true })
    await press('export')
    await press('export-page-publish')
    // Enter on Disconnect would forget the account, and on Export would turn the page away again.
    expect(document.activeElement).toBe(screen.getByTestId('soundcloud-title'))
  })
})

describe('with no server', () => {
  it('says where uploading is done with a link there, and still gives the cover and the text', async () => {
    const page = await setup({ fake: null })
    expect(words('soundcloud-unavailable')).toBe(NO_SERVER)
    const link = screen.getByTestId('soundcloud-site') as HTMLAnchorElement
    expect(link.textContent).toBe('Open ambient.town')
    expect(link.getAttribute('href')).toBe('https://ambient.town')
    // A new tab in a browser, the person's own browser from the desktop app: the page stays.
    expect(link.target).toBe('_blank')
    expect(link.rel).toBe('noopener noreferrer')
    expect(info('soundcloud-site')).toContain('ambient.town')
    expectCoverAndText()
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
    expect(screen.queryByTestId('soundcloud-draft')).toBeNull()
    expect(screen.queryByTestId('soundcloud-connect')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('in the desktop app, sends the person to the site the account is on', async () => {
    const page = await setup({
      fake: null,
      site: { name: 'studio.example', url: 'https://studio.example' },
      desktop: true,
    })
    // The piece is exported there, where it is uploaded from.
    expect(words('soundcloud-unavailable')).toBe(IN_THE_DESKTOP_APP)
    const link = screen.getByTestId('soundcloud-site')
    expect(link.textContent).toBe('Open studio.example')
    expect(link.getAttribute('href')).toBe('https://studio.example')
    expect(info('soundcloud-site')).toContain('Opens studio.example in your browser')
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('offers no other site where the page can upload', async () => {
    await setup()
    expect(screen.queryByTestId('soundcloud-unavailable')).toBeNull()
    expect(screen.queryByTestId('soundcloud-site')).toBeNull()
  })
})

describe('signed out', () => {
  it('asks for the sign-in in place, with the cover and the text beside it', async () => {
    const page = await setup({ signedIn: false })
    expect(screen.getByTestId('sign-in-form').textContent).toContain(SIGN_IN)
    expectCoverAndText()
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
    expect(screen.queryByTestId('soundcloud-draft')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])

    await type('sign-in-email', OWNER.email)
    await type('sign-in-password', PASSWORD)
    await doing(() => fireEvent.submit(screen.getByTestId('sign-in-form')))
    await run()
    expect(screen.queryByTestId('sign-in-form')).toBeNull()
    expect(words('soundcloud-account')).toContain('kieran')
    expect(button('soundcloud-upload').disabled).toBe(false)
  })
})

describe('in the desktop app, which uploads through the account', () => {
  const STUDIO = { name: 'studio.example', url: 'https://studio.example' }

  it('asks for the sign-in to the site by its name', async () => {
    const page = await setup({ signedIn: false, site: STUDIO, desktop: true })
    expect(screen.getByTestId('sign-in-form').textContent).toContain('Sign in to studio.example to upload to SoundCloud.')
    expect(screen.queryByTestId('soundcloud-unavailable')).toBeNull()
    expect(screen.queryByTestId('soundcloud-site')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('sends the person to the site to connect, with no form of its own, and shows the account once it is there', async () => {
    const fake = fakeServer({ status: { ...CONNECTED, connection: null } })
    const page = await setup({ fake, site: STUDIO, desktop: true })
    expect(words('soundcloud-connect-elsewhere')).toBe(
      'No SoundCloud account is connected. Connect one on studio.example in a browser: sign in there, open Export, turn it to Publish and to SoundCloud, and press Connect. It shows here when you come back.',
    )
    // SoundCloud sends the person back to a browser on the site: nothing here starts that.
    expect(screen.queryByTestId('soundcloud-connect-form')).toBeNull()
    expect(screen.queryByTestId('soundcloud-connect')).toBeNull()
    const link = screen.getByTestId('soundcloud-site') as HTMLAnchorElement
    expect(link.textContent).toBe('Open studio.example')
    expect(link.getAttribute('href')).toBe('https://studio.example')
    expect(link.target).toBe('_blank')
    expect(info('soundcloud-site')).toContain('you connect your SoundCloud account')
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
    expectCoverAndText()
    expect(undescribedControls(page.container)).toEqual([])

    // Connected in the browser meanwhile: the window has the focus again, and the panel reads it.
    fake.state.status = CONNECTED
    await act(async () => {
      window.dispatchEvent(new Event('focus'))
      await run()
    })
    expect(words('soundcloud-account')).toContain('kieran')
    expect(screen.queryByTestId('soundcloud-site')).toBeNull()
    expect(button('soundcloud-upload').disabled).toBe(false)
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('sends the person to the site to connect again when SoundCloud no longer takes the sign-in', async () => {
    const status = { ...CONNECTED, connection: { username: 'kieran', permalinkUrl: PROFILE, needsReconnect: true } }
    const page = await setup({ fake: fakeServer({ status }), site: STUDIO, desktop: true })
    expect(words('soundcloud-account')).toBe(
      'SoundCloud no longer accepts the sign-in for kieran. Connect again on studio.example in a browser to go on uploading: Export, Publish, SoundCloud, then Connect again.',
    )
    expect(screen.queryByTestId('soundcloud-connect-form')).toBeNull()
    expect(screen.getByTestId('soundcloud-site').getAttribute('href')).toBe('https://studio.example')
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('uploads the exported file as the page of the site does once an account is connected', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, site: STUDIO, desktop: true })
    expect(words('soundcloud-account')).toContain('kieran')
    expect(screen.queryByTestId('soundcloud-site')).toBeNull()
    await press('soundcloud-upload')
    await run()
    expect(fake.created).toHaveLength(1)
    expect(undescribedControls(page.container)).toEqual([])
  })
})

describe('a server with no SoundCloud client', () => {
  it('says which settings to add and which address to register', async () => {
    const status = { ...CONNECTED, configured: false, setup: SETUP, connection: null }
    const page = await setup({ fake: fakeServer({ status }) })
    expect(words('soundcloud-setup')).toBe(SETUP)
    expect(words('soundcloud-redirect')).toBe(CALLBACK)
    expectCoverAndText()
    expect(screen.getByTestId('soundcloud-draft')).toBeTruthy()
    expect(screen.queryByTestId('soundcloud-connect')).toBeNull()
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('says why when the server would not say what it has', async () => {
    const fake = fakeServer()
    fake.state.refusal = new ServerError('SoundCloud is reached from localhost only while auto-login is on.', 403)
    await setup({ fake })
    expect(words('soundcloud-service-error')).toBe(
      'SoundCloud is reached from localhost only while auto-login is on.',
    )
    expectCoverAndText()
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
  })
})

describe('not connected', () => {
  it('offers Connect as a form that posts to the connection in a new tab', async () => {
    const page = await setup({ fake: fakeServer({ status: { ...CONNECTED, connection: null } }) })
    const form = screen.getByTestId('soundcloud-connect-form') as HTMLFormElement
    expect(form.getAttribute('action')).toBe('/soundcloud/connection')
    expect(form.getAttribute('method')).toBe('post')
    expect(form.getAttribute('target')).toBe('_blank')
    expect(new FormData(form).get('authenticity_token')).toBe(TOKEN)
    const connect = button('soundcloud-connect')
    expect(connect.textContent).toBe('Connect')
    expect(connect.type).toBe('submit')
    expect(form.contains(connect)).toBe(true)
    expectCoverAndText()
    expect(screen.getByTestId('soundcloud-draft')).toBeTruthy()
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
    expect(screen.queryByTestId('soundcloud-disconnect')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })
})

describe('a sign-in SoundCloud no longer takes', () => {
  it('names the account and offers Connect again', async () => {
    const status = { ...CONNECTED, connection: { username: 'kieran', permalinkUrl: PROFILE, needsReconnect: true } }
    const page = await setup({ fake: fakeServer({ status }) })
    expect(words('soundcloud-account')).toContain('kieran')
    const form = screen.getByTestId('soundcloud-connect-form') as HTMLFormElement
    expect(form.getAttribute('action')).toBe('/soundcloud/connection')
    expect(form.getAttribute('target')).toBe('_blank')
    expect(new FormData(form).get('authenticity_token')).toBe(TOKEN)
    expect(words('soundcloud-connect')).toBe('Connect again')
    expectCoverAndText()
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })
})

describe('connected', () => {
  it('shows the account, the text from the facts, Private, and Upload ready', async () => {
    const page = await setup()
    // The switch at the top of the page is turned to SoundCloud.
    expect(screen.getByTestId('destination-soundcloud').getAttribute('aria-checked')).toBe('true')
    expect(screen.getByTestId('destination-place').getAttribute('aria-checked')).toBe('false')
    expect(words('soundcloud-account')).toBe('Connected as kieran')
    const profile = screen.getByTestId('soundcloud-profile') as HTMLAnchorElement
    expect(profile.getAttribute('href')).toBe(PROFILE)
    expect(profile.getAttribute('target')).toBe('_blank')
    expectCoverAndText()
    expect(screen.getByTestId('soundcloud-private').getAttribute('aria-checked')).toBe('true')
    expect(screen.getByTestId('soundcloud-public').getAttribute('aria-checked')).toBe('false')
    const upload = button('soundcloud-upload')
    expect(upload.textContent).toBe('Upload')
    expect(upload.disabled).toBe(false)
    // Upload says which file it sends: the one that was exported.
    expect(info('soundcloud-upload')).toContain(`Puts ${STEM}.wav on SoundCloud as a private track`)
    expect(screen.queryByTestId('soundcloud-upload-note')).toBeNull()
    expect(screen.queryByTestId('soundcloud-retry')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('says it is connected without a name when SoundCloud did not say whose account it is', async () => {
    const status = { ...CONNECTED, connection: { username: null, permalinkUrl: null, needsReconnect: false } }
    await setup({ fake: fakeServer({ status }) })
    expect(words('soundcloud-account')).toBe('Connected to SoundCloud')
    expect(screen.queryByTestId('soundcloud-profile')).toBeNull()
    expect(button('soundcloud-upload').disabled).toBe(false)
  })

  it('holds Upload back while the piece is not exported, and says to export it first', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: [] })
    const upload = button('soundcloud-upload')
    expect(upload.textContent).toBe('Upload')
    expect(upload.disabled).toBe(true)
    expect(words('soundcloud-upload-note')).toBe(EXPORT_FIRST)
    // Pointed at, Upload says the same, and where the export is done.
    expect(info('soundcloud-upload')).toContain('Nothing is exported yet, so there is no file to upload.')
    expect(info('soundcloud-upload')).toContain('Export the piece first, under Export in this panel')
    // There is no file to name, and none to choose between.
    expect(screen.queryByTestId('soundcloud-file')).toBeNull()
    expect(screen.queryByTestId('soundcloud-file-wav')).toBeNull()
    expect(screen.queryByTestId('soundcloud-file-mp3')).toBeNull()
    // The rest of the page needs no export.
    expectCoverAndText()
    expect(button('soundcloud-private').disabled).toBe(false)
    expect(button('soundcloud-disconnect').disabled).toBe(false)
    expect(undescribedControls(page.container)).toEqual([])

    // With Public chosen it is held back all the same: what it waits for is the export.
    await press('soundcloud-public')
    expect(words('soundcloud-upload')).toBe('Upload publicly')
    expect(button('soundcloud-upload').disabled).toBe(true)
    expect(words('soundcloud-upload-note')).toBe(EXPORT_FIRST)
    expect(fake.created).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('lets Upload go once the piece is exported, and names the file it sends', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: [] })
    expect(button('soundcloud-upload').disabled).toBe(true)

    await page.exportAs([wav(3 * MB)])
    expect(button('soundcloud-upload').disabled).toBe(false)
    expect(screen.queryByTestId('soundcloud-upload-note')).toBeNull()
    expect(words('soundcloud-file')).toContain(`${STEM}.wav`)
    expect(info('soundcloud-upload')).toContain(`Puts ${STEM}.wav on SoundCloud`)
    expect(undescribedControls(page.container)).toEqual([])

    await press('soundcloud-upload')
    expect(fake.created).toHaveLength(1)
    expect(fake.created[0]).toMatchObject({ byteSize: 3 * MB, contentType: 'audio/wav' })
  })

  it('forgets the account on Disconnect', async () => {
    await setup()
    await press('soundcloud-disconnect')
    expect(screen.queryByTestId('soundcloud-disconnect')).toBeNull()
    expect(words('soundcloud-connect')).toBe('Connect')
  })

  it('shows what the server said when it would not disconnect', async () => {
    const fake = fakeServer()
    await setup({ fake })
    fake.state.down = true
    await press('soundcloud-disconnect')
    expect(words('soundcloud-disconnect-error')).toBe('The server could not be reached.')
    expect(words('soundcloud-account')).toBe('Connected as kieran')
  })
})

describe('the text', () => {
  it('keeps a typed title when another cover is drawn', async () => {
    const page = await setup()
    await type('soundcloud-title', 'Lower tide')
    expect(field('soundcloud-title').value).toBe('Lower tide')
    expect(page.soundcloud.variation).toBe(0)

    await press('soundcloud-another')
    expect(page.soundcloud.variation).toBe(1)
    expect(field('soundcloud-title').value).toBe('Lower tide')
    expect(field('soundcloud-description').value).toBe(WRITTEN.description)
  })

  it('takes the tags as they are typed, split at the commas', async () => {
    const page = await setup()
    await type('soundcloud-tags', 'ambient, tape loop,  rain ,')
    expect(page.soundcloud.text.tags).toEqual(['ambient', 'tape loop', 'rain'])
    // The field keeps what was typed until it is left, so a comma can be followed by the next tag.
    expect(field('soundcloud-tags').value).toBe('ambient, tape loop,  rain ,')
    await doing(() => fireEvent.blur(screen.getByTestId('soundcloud-tags')))
    expect(field('soundcloud-tags').value).toBe('ambient, tape loop, rain')
  })

  it('cuts a tag that is too long before an emoji, not through the middle of it', async () => {
    const page = await setup()
    // The thirtieth unit is the first half of the emoji: sent to the server, half of one is no character.
    await type('soundcloud-tags', `${'x'.repeat(29)}\u{1F327}\u{1F327}, rain`)
    expect(page.soundcloud.text.tags).toEqual(['x'.repeat(29), 'rain'])
  })

  it('says who wrote it: the piece, the model, or the owner', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })
    expect(words('soundcloud-author')).toBe('Written from the piece')

    fake.state.holding = true
    await press('soundcloud-draft')
    const draft = button('soundcloud-draft')
    expect(draft.textContent).toBe('Drafting')
    expect(draft.disabled).toBe(true)
    expect(undescribedControls(page.container)).toEqual([])

    await page.release()
    expect(button('soundcloud-draft').textContent).toBe('Draft')
    expect(button('soundcloud-draft').disabled).toBe(false)
    expect(field('soundcloud-title').value).toBe(DRAFTED.title)
    expect(field('soundcloud-description').value).toBe(DRAFTED.description)
    expect(field('soundcloud-tags').value).toBe('ambient, rain, tape')
    expect(words('soundcloud-author')).toBe('Drafted by the model')

    await type('soundcloud-description', 'Rain, and a tape that never settles.')
    expect(words('soundcloud-author')).toBe('Edited by you')
  })

  it('says why a draft gave no text', async () => {
    const fake = fakeServer()
    await setup({ fake })
    fake.state.down = true
    await press('soundcloud-draft')
    expect(words('soundcloud-draft-error')).toBe('The server could not be reached.')
    expect(field('soundcloud-title').value).toBe(WRITTEN.title)
  })

  it('copies the title, the description and the tags, and says so', async () => {
    const writeText = vi.fn(async (_text: string) => {})
    Object.defineProperty(navigator, 'clipboard', { value: { writeText }, configurable: true })
    await setup({ fake: null })
    await type('soundcloud-title', 'Lower tide')
    await press('soundcloud-copy')
    expect(writeText).toHaveBeenCalledExactlyOnceWith(
      `Lower tide\n\n${WRITTEN.description}\n\n${WRITTEN.tags.join(', ')}`,
    )
    expect(words('soundcloud-copy')).toBe('Copied')
    await run(2000)
    expect(words('soundcloud-copy')).toBe('Copy')
  })
})

describe('the cover', () => {
  it('is drawn at the side the panel shows it at', () => {
    const css = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/panels.css'), 'utf8')
    const at = css.indexOf('\n.workstation-shell.sg-grid .al-cover__picture {')
    expect(at).toBeGreaterThan(0)
    expect(css.slice(at, css.indexOf('}', at))).toContain(`inline-size: ${COVER_VIEW}px;`)
  })

  it('saves the cover as a JPEG on Download cover', async () => {
    canvasThatDraws()
    const saved: { name: string; type: string }[] = []
    let type = ''
    Object.assign(URL, {
      createObjectURL: (blob: Blob) => {
        type = blob.type
        return 'blob:cover'
      },
      revokeObjectURL: () => {},
    })
    vi.spyOn(HTMLAnchorElement.prototype, 'click').mockImplementation(function (this: HTMLAnchorElement) {
      saved.push({ name: this.download, type })
    })
    await setup({ fake: null })
    // Reading the image's bytes takes real time.
    vi.useRealTimers()
    fireEvent.click(screen.getByTestId('soundcloud-download-cover'))
    await waitFor(() => expect(saved).toHaveLength(1))
    expect(saved[0].type).toBe('image/jpeg')
    expect(saved[0].name).toMatch(/^ambient-town-.+\.jpg$/)
    expect(screen.queryByTestId('soundcloud-cover-error')).toBeNull()
  })

  it('says so when this browser cannot make the cover into a file', async () => {
    await setup({ fake: null })
    await press('soundcloud-download-cover')
    expect(words('soundcloud-cover-error')).toBe('This browser could not draw the cover.')
  })

  /** Which of a choice's cells is lit. */
  const chosen = (choice: 'style' | 'ground' | 'texture', values: readonly string[]) =>
    values.filter((value) => button(`cover-${choice}-${value}`).getAttribute('aria-checked') === 'true')

  it('offers eight styles, four grounds and four textures, with the cover it always drew chosen', async () => {
    const page = await setup({ fake: null })
    expect(COVER_STYLES.map((style) => words(`cover-style-${style}`))).toEqual([
      'Brush',
      'Grains',
      'Haze',
      'Rings',
      'Ridges',
      'Stream',
      'Dots',
      'Threads',
    ])
    expect(COVER_GROUNDS.map((ground) => words(`cover-ground-${ground}`))).toEqual(['Plain', 'Fade', 'Mesh', 'Glow'])
    expect(COVER_TEXTURES.map((texture) => words(`cover-texture-${texture}`))).toEqual(['Tape', 'Film', 'Paper', 'None'])
    expect(chosen('style', COVER_STYLES)).toEqual(['brush'])
    expect(chosen('ground', COVER_GROUNDS)).toEqual(['plain'])
    expect(chosen('texture', COVER_TEXTURES)).toEqual(['tape'])
    expect(button('cover-style-brush').className).toContain('al-panel__option--on')
    expect(button('cover-ground-plain').className).toContain('al-panel__option--on')
    expect(button('cover-style-rings').className).not.toContain('al-panel__option--on')
    // Each group is one choice, said so to a screen reader.
    for (const name of ['Cover style', 'Cover ground', 'Cover texture']) {
      expect(screen.getByRole('radiogroup', { name })).toBeTruthy()
    }
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('says what each draws when pointed at, and which is chosen', async () => {
    await setup({ fake: null })
    expect(screen.getByTestId('cover-style-rings').getAttribute('data-lm-info-title')).toBe('Style: Rings')
    expect(info('cover-style-rings')).toMatch(/loop/i)
    expect(info('cover-style-rings')).not.toContain('Chosen now.')
    expect(info('cover-style-brush')).toContain('Chosen now.')
    expect(screen.getByTestId('cover-ground-mesh').getAttribute('data-lm-info-title')).toBe('Ground: Mesh')
    expect(screen.getByTestId('cover-texture-film').getAttribute('data-lm-info-title')).toBe('Texture: Film')
    for (const id of ['cover-style-dots', 'cover-ground-glow', 'cover-texture-paper']) {
      expect(info(id)).toContain('The browser remembers the choice for the next piece.')
    }
    expect(info('soundcloud-cover')).toContain('Style, Ground and Texture choose how.')
  })

  it('draws the cover in the style, on the ground and under the texture pressed, each alone', async () => {
    const page = await setup({ fake: null })
    const first = page.soundcloud.scene
    await press('cover-style-ridges')
    expect(chosen('style', COVER_STYLES)).toEqual(['ridges'])
    expect(page.soundcloud.look).toEqual({ ...FIRST_COVER, style: 'ridges' })
    expect(page.soundcloud.scene.bands).toEqual([])
    expect(page.soundcloud.scene.marks.length).toBeGreaterThan(0)
    expect(info('cover-style-ridges')).toContain('Chosen now.')

    await press('cover-ground-fade')
    expect(chosen('ground', COVER_GROUNDS)).toEqual(['fade'])
    expect(chosen('style', COVER_STYLES)).toEqual(['ridges'])
    expect(page.soundcloud.scene.washes).toHaveLength(1)

    await press('cover-texture-none')
    expect(chosen('texture', COVER_TEXTURES)).toEqual(['none'])
    expect(page.soundcloud.scene.grain).toEqual([])
    expect(page.soundcloud.look).toEqual({ style: 'ridges', ground: 'fade', texture: 'none' })

    // Another draws the next one in the same style, and the title stays.
    await type('soundcloud-title', 'Lower tide')
    const before = page.soundcloud.scene
    await press('soundcloud-another')
    expect(chosen('style', COVER_STYLES)).toEqual(['ridges'])
    expect(page.soundcloud.scene.marks).not.toEqual(before.marks)
    expect(field('soundcloud-title').value).toBe('Lower tide')

    await press('cover-style-brush')
    await press('cover-ground-plain')
    await press('cover-texture-tape')
    await doing(() => page.soundcloud.setVariation(0))
    await type('soundcloud-title', WRITTEN.title)
    expect(page.soundcloud.scene).toEqual(first)
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('paints the cover on the page again in the style pressed', async () => {
    const { context, strokes, fills, rects } = recorder()
    vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(context as unknown as CanvasRenderingContext2D)
    await setup({ fake: null })
    // Brush: a fill for each of the piece's two strokes, and no line.
    expect(fills).toHaveLength(2)
    expect(strokes).toHaveLength(0)
    const painted = rects.length
    await press('cover-style-threads')
    expect(strokes.length).toBeGreaterThan(5)
    expect(fills).toHaveLength(2)
    expect(rects.length).toBeGreaterThan(painted)
  })

  it('keeps the panel when the cover cannot be painted, and says so where a developer looks', async () => {
    const { context } = recorder()
    context.fillRect = () => {
      throw new Error('this canvas takes no paint')
    }
    vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(context as unknown as CanvasRenderingContext2D)
    const said = vi.spyOn(console, 'error').mockImplementation(() => {})
    await setup({ fake: null })
    expect(said).toHaveBeenCalledWith('Ambient Town: the cover could not be painted', expect.any(Error))
    // The square is there, unpainted, and the rest of the panel works.
    expect(screen.getByTestId('soundcloud-cover').tagName).toBe('CANVAS')
    await press('cover-style-rings')
    expect(chosen('style', COVER_STYLES)).toEqual(['rings'])
  })

  it('remembers the choice in the browser and opens on it the next time', async () => {
    await setup({ fake: null })
    await press('cover-style-stream')
    await press('cover-texture-paper')
    expect(JSON.parse(window.localStorage.getItem(COVER_CHOICES_KEY)!)).toEqual({
      style: 'stream',
      ground: 'plain',
      texture: 'paper',
    })
    cleanup()

    await setup({ fake: null })
    expect(chosen('style', COVER_STYLES)).toEqual(['stream'])
    expect(chosen('ground', COVER_GROUNDS)).toEqual(['plain'])
    expect(chosen('texture', COVER_TEXTURES)).toEqual(['paper'])
  })

  it('offers the same choices for a piece published on the site as for a track on SoundCloud', async () => {
    window.localStorage.setItem(DESTINATION_KEY, 'place')
    const page = await setup({})
    expect(button('destination-place').getAttribute('aria-checked')).toBe('true')
    expect(info('soundcloud-cover')).toMatch(/^The cover of the piece/)
    await press('cover-style-haze')
    expect(chosen('style', COVER_STYLES)).toEqual(['haze'])
    expect(page.soundcloud.look.style).toBe('haze')
    expect(undescribedControls(page.container)).toEqual([])
  })
})

describe('uploading', () => {
  it('stops on an exported file that clips, says by how much, and goes on at Upload anyway', async () => {
    const fake = fakeServer()
    // A peak of 1.2 is 1.6 dB over full scale.
    const page = await setup({ fake, exported: [wav(3 * MB, 1.2)] })
    await press('soundcloud-upload')
    // The file is mended where it was made: in the export, with the master lower.
    expect(words('soundcloud-clipped')).toBe(
      `${STEM}.wav clips by 1.6 dB. Export again with the master lower, or send it as it is.`,
    )
    expect(info('soundcloud-upload-anyway')).toMatch(/Sends the exported file as it is.*export again/)
    expect(fake.created).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    await press('soundcloud-upload-anyway')
    // The exported file went up as it is.
    expect(fake.created).toHaveLength(1)
    expect(fake.created[0]).toMatchObject({ byteSize: 3 * MB, contentType: 'audio/wav', durationSec: 124.5 })
    expect(screen.queryByTestId('soundcloud-clipped')).toBeNull()
    expect(screen.queryByTestId('soundcloud-upload-anyway')).toBeNull()
  })

  it('says where the upload is at each stage, and ends on the link to the track', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: [wav(20 * MB)] })
    const stage = screen.getByTestId('soundcloud-stage')
    expect(stage.getAttribute('role')).toBe('status')
    expect(stage.textContent).toBe('')

    // Nothing is rendered for an upload: the exported file is on its way at the press.
    fake.state.holding = true
    await press('soundcloud-upload')
    expect(stage.textContent).toBe('Sending 0 of 20 MB')
    // One upload at a time: the button waits, and the account cannot be let go of.
    expect(button('soundcloud-upload').disabled).toBe(true)
    expect(words('soundcloud-upload-note')).toMatch(/upload is running/i)
    expect(button('soundcloud-disconnect').disabled).toBe(true)
    expect(undescribedControls(page.container)).toEqual([])
    const progress = screen.getByTestId('soundcloud-progress') as HTMLProgressElement
    expect(progress.tagName).toBe('PROGRESS')
    expect(progress.getAttribute('aria-label')).toBeTruthy()
    expect(progress.max).toBe(20 * MB)
    expect(progress.value).toBe(0)

    await page.release()
    expect(stage.textContent).toBe('Sending 8 of 20 MB')
    expect((screen.getByTestId('soundcloud-progress') as HTMLProgressElement).value).toBe(8 * MB)

    fake.state.holding = false
    fake.state.job = [{ status: 'sending' }, { status: 'done', permalinkUrl: LINK }]
    await page.release()
    await run()
    expect(stage.textContent).toBe('Publishing on SoundCloud')
    expect(screen.queryByTestId('soundcloud-progress')).toBeNull()
    expect(button('soundcloud-disconnect').disabled).toBe(true)

    await run(2000)
    expect(stage.textContent).toBe('Publishing on SoundCloud')
    expect(screen.queryByTestId('soundcloud-track')).toBeNull()

    await run(2000)
    expect(stage.textContent).toBe('Uploaded')
    const track = screen.getByTestId('soundcloud-track') as HTMLAnchorElement
    expect(track.getAttribute('href')).toBe(LINK)
    // Which track the link is to: the latest upload's, by its title.
    expect(track.textContent).toBe(`Open “${WRITTEN.title}” on SoundCloud`)
    expect(track.getAttribute('target')).toBe('_blank')
    expect(screen.queryByTestId('soundcloud-cover-skipped')).toBeNull()
    expect(button('soundcloud-upload').disabled).toBe(false)
    expect(button('soundcloud-disconnect').disabled).toBe(false)
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('reads "Upload publicly" with Public chosen, says it cannot be undone here, and sends it public', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })
    expect(screen.queryByTestId('soundcloud-public-note')).toBeNull()

    await press('soundcloud-public')
    expect(screen.getByTestId('soundcloud-public').getAttribute('aria-checked')).toBe('true')
    expect(words('soundcloud-upload')).toBe('Upload publicly')
    expect(words('soundcloud-public-note')).toMatch(/cannot be made private again from here/)
    expect(undescribedControls(page.container)).toEqual([])

    await press('soundcloud-upload')
    expect(fake.created.map((upload) => upload.sharing)).toEqual(['public'])

    await press('soundcloud-private')
    expect(words('soundcloud-upload')).toBe('Upload')
  })

  it('says the cover was left off when SoundCloud took the audio without it', async () => {
    const latest = kept({ status: 'done', permalinkUrl: LINK, cover: 'skipped' })
    await setup({ fake: fakeServer({ latest }) })
    expect(words('soundcloud-stage')).toBe('Uploaded')
    expect(screen.getByTestId('soundcloud-track').getAttribute('href')).toBe(LINK)
    expect(words('soundcloud-cover-skipped')).toMatch(/not the cover/)
  })

  it('says why an upload failed, and sends it again from the file Rails kept', async () => {
    const fake = fakeServer({ latest: kept({ status: 'failed', error: REFUSED, canRetry: true }) })
    const page = await setup({ fake })
    expect(words('soundcloud-stage')).toBe('Failed')
    expect(words('soundcloud-error')).toBe(REFUSED)
    expect(undescribedControls(page.container)).toEqual([])

    await type('soundcloud-title', 'Lower tide')
    await press('soundcloud-retry')
    expect(fake.retried).toHaveLength(1)
    expect(fake.retried[0].text.title).toBe('Lower tide')
    // The file Rails kept goes again: the exported file is not sent a second time.
    expect(fake.created).toHaveLength(0)
    expect(words('soundcloud-stage')).toBe('Publishing on SoundCloud')
    expect(screen.queryByTestId('soundcloud-retry')).toBeNull()
  })

  it('says an upload was cut off and to look on SoundCloud before sending it again', async () => {
    await setup({ fake: fakeServer({ latest: kept({ status: 'interrupted', error: CUT_OFF, canRetry: true }) }) })
    expect(words('soundcloud-stage')).toBe('Cut off')
    expect(words('soundcloud-error')).toBe(CUT_OFF)
    expect(words('soundcloud-retry')).toBe('Send again')
  })

  it('says a transfer is sent from elsewhere, and lets Upload start over in its place', async () => {
    const fake = fakeServer({ latest: kept({ status: 'receiving', bytesReceived: 8 * MB }) })
    const page = await setup({ fake })
    expect(words('soundcloud-stage')).toBe('Sending 8 of 20 MB')
    expect(words('soundcloud-elsewhere')).toMatch(/another tab.*reloaded.*Upload starts over/)
    expect(button('soundcloud-upload').disabled).toBe(false)
    expect(screen.queryByTestId('soundcloud-upload-note')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])

    await press('soundcloud-upload')
    expect(fake.created).toHaveLength(1)
    expect(screen.queryByTestId('soundcloud-elsewhere')).toBeNull()
  })

  it('offers no Send again when the server no longer has the file', async () => {
    await setup({ fake: fakeServer({ latest: kept({ status: 'failed', error: REFUSED, canRetry: false }) }) })
    expect(words('soundcloud-error')).toBe(REFUSED)
    expect(screen.queryByTestId('soundcloud-retry')).toBeNull()
    expect(button('soundcloud-upload').disabled).toBe(false)
  })
})

describe('what goes up', () => {
  it('shows the exported file with its length and size, and sends that file', async () => {
    const fake = fakeServer()
    // An export of the MP3 alone.
    const page = await setup({ fake, exported: [mp3()] })
    const row = screen.getByTestId('soundcloud-file')
    expect(row.textContent).toBe(`${STEM}.mp32:05 · 400 KB`)
    // A name too long for the row is there whole to read.
    expect(row.getAttribute('title')).toBe(`${STEM}.mp3 · 2:05 · 400 KB`)
    expect(info('soundcloud-file')).toMatch(/exported file that goes up.*export it again/)
    expect(button('soundcloud-upload').disabled).toBe(false)
    expect(screen.queryByTestId('soundcloud-upload-note')).toBeNull()
    expect(info('soundcloud-upload')).toContain(`Puts ${STEM}.mp3 on SoundCloud as a private track`)
    expect(undescribedControls(page.container)).toEqual([])

    await press('soundcloud-upload')
    expect(fake.created).toHaveLength(1)
    expect(fake.created[0]).toMatchObject({ byteSize: 400_000, contentType: 'audio/mpeg', durationSec: 124.5 })
    // The export is still the page's: its file stays in the row, for the next upload.
    expect(words('soundcloud-file')).toContain(`${STEM}.mp3`)
  })

  it('offers no choice of file where the export wrote one', async () => {
    const page = await setup()
    expect(words('soundcloud-file')).toBe(`${STEM}.wav2:05 · 3.1 MB`)
    expect(screen.queryByRole('radiogroup', { name: 'Which exported file goes up' })).toBeNull()
    expect(screen.queryByTestId('soundcloud-file-wav')).toBeNull()
    expect(screen.queryByTestId('soundcloud-file-mp3')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('offers the WAV and the MP3 where the export wrote both, marks the one that goes up, and sends the one chosen', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: [wav(3 * MB), mp3()] })
    const choice = screen.getByRole('radiogroup', { name: 'Which exported file goes up' })
    const wavCell = button('soundcloud-file-wav')
    const mp3Cell = button('soundcloud-file-mp3')
    expect(choice.contains(wavCell)).toBe(true)
    expect(choice.contains(mp3Cell)).toBe(true)
    expect(wavCell.textContent).toBe('WAV')
    expect(mp3Cell.textContent).toBe('MP3')
    // The WAV goes up until the MP3 is asked for.
    expect(wavCell.getAttribute('aria-checked')).toBe('true')
    expect(wavCell.className).toContain('al-panel__option--on')
    expect(mp3Cell.getAttribute('aria-checked')).toBe('false')
    expect(mp3Cell.className).not.toContain('al-panel__option--on')
    expect(info('soundcloud-file-wav')).toMatch(/^Sends the exported WAV.* Chosen now\.$/)
    expect(info('soundcloud-file-mp3')).toMatch(/^Sends the exported MP3/)
    expect(info('soundcloud-file-mp3')).not.toContain('Chosen now.')
    expect(words('soundcloud-file')).toBe(`${STEM}.wav2:05 · 3.1 MB`)
    expect(page.chose).not.toHaveBeenCalled()
    expect(undescribedControls(page.container)).toEqual([])

    await press('soundcloud-file-mp3')
    expect(page.chose).toHaveBeenCalledExactlyOnceWith('mp3')
    // The page hands the MP3 over, and the mark, the row and Upload follow the file.
    expect(button('soundcloud-file-mp3').getAttribute('aria-checked')).toBe('true')
    expect(button('soundcloud-file-wav').getAttribute('aria-checked')).toBe('false')
    expect(info('soundcloud-file-mp3')).toMatch(/ Chosen now\.$/)
    expect(info('soundcloud-file-wav')).not.toContain('Chosen now.')
    expect(words('soundcloud-file')).toBe(`${STEM}.mp32:05 · 400 KB`)
    expect(info('soundcloud-upload')).toContain(`Puts ${STEM}.mp3 on SoundCloud`)
    expect(undescribedControls(page.container)).toEqual([])

    await press('soundcloud-upload')
    expect(fake.created).toHaveLength(1)
    expect(fake.created[0]).toMatchObject({ byteSize: 400_000, contentType: 'audio/mpeg' })
  })
})

describe('the header note', () => {
  it('reads the stage while the page is out of sight, keeps the end, and goes when the page is shown', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake })
    expect(screen.queryByTestId('soundcloud-note')).toBeNull()

    await press('soundcloud-upload')
    // The page says it while it is on screen.
    expect(screen.queryByTestId('soundcloud-note')).toBeNull()

    await page.show(false)
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
    const note = screen.getByTestId('soundcloud-note')
    expect(note.getAttribute('role')).toBe('status')
    expect(note.textContent).toBe('Upload: sending 0 of 3 MB')
    // Pointed at, the note says where the rest is: Export, in the top bar, and its Publish page.
    expect(info('soundcloud-note')).toBe(
      `Where the upload to SoundCloud is. It carries on with the panel shut. ${OPENS}`,
    )
    expect(undescribedControls(page.container)).toEqual([])

    fake.state.holding = false
    fake.state.job = [{ status: 'done', permalinkUrl: LINK }]
    await page.release()
    await run()
    expect(words('soundcloud-note')).toBe('Upload: publishing on SoundCloud')

    await run(2000)
    expect(words('soundcloud-note')).toBe('Uploaded: the link is under Export, Publish')
    expect(info('soundcloud-note')).toBe(`The piece is on SoundCloud. ${OPENS} The link to the track is there.`)
    expect(screen.getByTestId('soundcloud-note').className).not.toContain('text-al-danger')
    await run(60_000)
    expect(words('soundcloud-note')).toBe('Uploaded: the link is under Export, Publish')

    await page.show(true)
    expect(screen.queryByTestId('soundcloud-note')).toBeNull()
    expect(screen.getByTestId('soundcloud-track').getAttribute('href')).toBe(LINK)

    // It was seen: taking the page off the screen does not bring the note back.
    await page.show(false)
    expect(screen.queryByTestId('soundcloud-note')).toBeNull()
  })

  it('keeps why an upload failed, in the danger tone, until another starts', async () => {
    const fake = fakeServer()
    fake.state.job = [{ status: 'failed', error: REFUSED }]
    const page = await setup({ fake, shown: false })
    // Started with the page out of sight, as the agent's tool does.
    await doing(() => page.soundcloud.upload())
    expect(words('soundcloud-note')).toBe('Upload: publishing on SoundCloud')

    await run(2000)
    const note = screen.getByTestId('soundcloud-note')
    expect(note.textContent).toBe(REFUSED)
    expect(note.className).toContain('text-al-danger')
    expect(info('soundcloud-note')).toBe(`Why the upload to SoundCloud stopped. ${OPENS} Try again from there.`)

    fake.state.holding = true
    await doing(() => page.soundcloud.upload())
    expect(words('soundcloud-note')).toBe('Upload: sending 0 of 3 MB')
    expect(screen.getByTestId('soundcloud-note').className).not.toContain('text-al-danger')
  })

  it('says to check SoundCloud when an upload was cut off', async () => {
    const fake = fakeServer()
    fake.state.job = [{ status: 'interrupted', error: CUT_OFF }]
    const page = await setup({ fake, shown: false })
    await doing(() => page.soundcloud.upload())
    await run(2000)
    expect(words('soundcloud-note')).toBe('Cut off: check SoundCloud before sending again')
    expect(info('soundcloud-note')).toMatch(
      /Look on SoundCloud first\. Export, in the top bar, .* Send it again from there\.$/,
    )
  })

  it('says an exported file that clips is waiting on the Publish page', async () => {
    const fake = fakeServer()
    fake.state.job = [{ status: 'failed', error: REFUSED }]
    const page = await setup({ fake, shown: false })
    // An upload ran with the page out of sight: the header has an end nobody has looked at yet.
    await doing(() => page.soundcloud.upload())
    await run(2000)
    expect(words('soundcloud-note')).toBe(REFUSED)

    // The piece is exported again, louder, and the next upload stops on the file.
    await page.exportAs([wav(3 * MB, 1.2)])
    await doing(() => page.soundcloud.upload())
    const note = screen.getByTestId('soundcloud-note')
    expect(note.textContent).toBe('Clips by 1.6 dB: open Export, Publish to send it anyway')
    expect(note.className).not.toContain('text-al-danger')
    expect(info('soundcloud-note')).toBe(
      `The exported file is over full scale, so nothing was sent. ${OPENS} Send it as it is from there, or lower the master and export again.`,
    )
    // Nothing more went to the server than the upload before it.
    expect(fake.created).toHaveLength(1)

    // On the page the file waits for Upload anyway, and the header has said its piece.
    await page.show(true)
    expect(screen.queryByTestId('soundcloud-note')).toBeNull()
    expect(words('soundcloud-clipped')).toContain('clips by 1.6 dB')
    expect(button('soundcloud-upload-anyway').disabled).toBe(false)
  })

  it('says so when the first upload started out of sight stops on a file that clips', async () => {
    const fake = fakeServer()
    // Nothing ran before it: the file stops the upload before anything is sent, as an agent's call finds it.
    const page = await setup({ fake, shown: false, exported: [wav(3 * MB, 1.2)] })
    await doing(() => page.soundcloud.upload())
    expect(words('soundcloud-note')).toBe('Clips by 1.6 dB: open Export, Publish to send it anyway')
    expect(fake.created).toHaveLength(0)
  })

  it('says nothing of an upload that ended before the page was opened', async () => {
    await setup({ fake: fakeServer({ latest: kept({ status: 'done', permalinkUrl: LINK }) }), shown: false })
    expect(screen.queryByTestId('soundcloud-note')).toBeNull()
  })
})
