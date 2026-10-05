// @vitest-environment jsdom
//
// The header's Upload cell, the panel under it and the note the header shows
// while the panel is shut. The hook is the real one, and the Rails app is
// stood in for by a server in memory that keeps to the contract.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { RenderedFile } from '@/pages/live/export-file'
import { ServerError, type Account } from '@/pages/live/saved-sessions'
import type { CoverPalette, CoverPiece } from '@/pages/live/soundcloud/cover-art'
import type {
  NewUpload,
  Sharing,
  SoundcloudServer,
  SoundcloudStatus,
  SoundcloudUpload,
} from '@/pages/live/soundcloud/server'
import SoundcloudPanel, { ExportUpload, SoundcloudNote } from '@/pages/live/soundcloud/soundcloud-panel'
import { pieceFacts, textFromFacts, type TextPiece, type TrackText } from '@/pages/live/soundcloud/track-text'
import { useSoundcloud, type Soundcloud, type UploadSite } from '@/pages/live/soundcloud/use-soundcloud'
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
  'Uploading is done on studio.example in a browser, signed in to your account. Save the piece here, open it there and press Upload. The cover and the text work here.'
const SETUP = "Set SOUNDCLOUD_CLIENT_ID and SOUNDCLOUD_CLIENT_SECRET in the server's environment and restart it."
const RUNNING = 'An upload is running. Disconnect when it has finished.'
const CUT_OFF = 'The upload was cut off. Look on SoundCloud for the track before sending it again.'
const REFUSED = 'SoundCloud refused the track: the file is longer than your account has room for.'
/** How the export panel is set, as the page says it to the Upload panel. */
const RENDERS = 'WAV, one shot, 0:32 + tail'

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

/** A render of `size` bytes whose loudest sample is `peak`. */
function rendered(size: number, peak = 0.5): RenderedFile {
  return {
    blob: new Blob([new Uint8Array(size)], { type: 'audio/wav' }),
    name: 'ambient-town-2026-10-02-0636.wav',
    durationSec: 124.5,
    peak,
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
})

afterEach(() => {
  cleanup()
  document.head.querySelector('meta[name="csrf-token"]')?.remove()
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
const field = (testId: string) => screen.getByTestId(testId) as HTMLInputElement | HTMLTextAreaElement
const button = (testId: string) => screen.getByTestId(testId) as HTMLButtonElement

interface Setup {
  fake?: Fake | null
  signedIn?: boolean
  canRender?: boolean
  soundOn?: boolean
  /** What the page's render gives; a function is asked each time. */
  file?: RenderedFile | (() => Promise<RenderedFile>)
  /** The panel is opened once the status is read. */
  open?: boolean
  /** A file the export panel has, with its Upload cell beside the panel's. */
  exported?: RenderedFile
  /** With no server: the site that uploads, as the desktop app's shell names it. */
  site?: UploadSite
  /** With no server: the page is the desktop app's. */
  desktop?: boolean
}

/** The Upload cell and the header's note on a page of their own, wired the way the live page wires them. */
async function setup({
  fake = fakeServer(),
  signedIn = true,
  canRender = true,
  soundOn = true,
  file,
  open = true,
  exported,
  site,
  desktop,
}: Setup = {}) {
  const held: { soundcloud: Soundcloud | null } = { soundcloud: null }
  const renderPiece = vi.fn(async () => (typeof file === 'function' ? file() : (file ?? rendered(3 * MB))))

  function Page() {
    const [account, setAccount] = useState<Account | null>(signedIn ? OWNER : null)
    const [panelOpen, setPanelOpen] = useState(false)
    const soundcloud = useSoundcloud({
      server: fake?.server ?? null,
      site,
      desktop,
      signedIn: account !== null,
      onSignedOut: () => setAccount(null),
      render: renderPiece,
      canRender,
      piece: PIECE,
      cover: COVER,
      palette: GRAPHITE,
    })
    held.soundcloud = soundcloud
    // The account's side of the page, as far as the panel's sign-in form uses it.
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
    }
    return (
      <div data-lm-theme="graphite">
        <header className="al-bar">
          <SoundcloudNote soundcloud={soundcloud} panelOpen={panelOpen} />
          {exported && (
            <ExportUpload
              soundcloud={soundcloud}
              format="mp3"
              onPick={() => {
                soundcloud.pickFile(exported)
                setPanelOpen(true)
              }}
            />
          )}
          <SoundcloudPanel
            soundcloud={soundcloud}
            sessions={sessions}
            open={panelOpen}
            onOpenChange={setPanelOpen}
            soundOn={soundOn}
            renders={RENDERS}
          />
        </header>
      </div>
    )
  }

  const view = render(<Page />)
  await run()
  if (open) await press('soundcloud')
  return {
    fake,
    renderPiece,
    container: view.container,
    /** The hook's latest value. */
    get soundcloud(): Soundcloud {
      if (!held.soundcloud) throw new Error('the page has not rendered')
      return held.soundcloud
    },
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

describe('the Upload cell', () => {
  it('opens the panel under it, and shuts it again', async () => {
    await setup({ open: false })
    const cell = screen.getByTestId('soundcloud')
    expect(cell.textContent).toBe('Upload')
    expect(screen.queryByTestId('soundcloud-panel')).toBeNull()

    await press('soundcloud')
    expect(screen.getByTestId('soundcloud-panel').getAttribute('role')).toBe('dialog')
    expect(cell.getAttribute('aria-expanded')).toBe('true')

    await press('soundcloud')
    expect(screen.queryByTestId('soundcloud-panel')).toBeNull()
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
    expect(link.getAttribute('data-lm-info')).toContain('ambient.town')
    expectCoverAndText()
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
    expect(screen.queryByTestId('soundcloud-draft')).toBeNull()
    expect(screen.queryByTestId('soundcloud-connect')).toBeNull()
    expect(document.activeElement).toBe(screen.getByTestId('soundcloud-title'))
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('in the desktop app, sends the person to the site the account is on', async () => {
    const page = await setup({
      fake: null,
      site: { name: 'studio.example', url: 'https://studio.example' },
      desktop: true,
    })
    expect(words('soundcloud-unavailable')).toBe(IN_THE_DESKTOP_APP)
    const link = screen.getByTestId('soundcloud-site')
    expect(link.textContent).toBe('Open studio.example')
    expect(link.getAttribute('href')).toBe('https://studio.example')
    expect(screen.getByTestId('soundcloud').getAttribute('data-lm-info')).toContain('is done on studio.example')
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
    // The sign-in is what the panel is waiting for, so the focus starts there.
    expect(document.activeElement).toBe(screen.getByTestId('sign-in-email'))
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
      'No SoundCloud account is connected. Connect one on studio.example in a browser: sign in there, open Upload and press Connect. It shows here when you come back.',
    )
    // SoundCloud sends the person back to a browser on the site: nothing here starts that.
    expect(screen.queryByTestId('soundcloud-connect-form')).toBeNull()
    expect(screen.queryByTestId('soundcloud-connect')).toBeNull()
    const link = screen.getByTestId('soundcloud-site') as HTMLAnchorElement
    expect(link.textContent).toBe('Open studio.example')
    expect(link.getAttribute('href')).toBe('https://studio.example')
    expect(link.target).toBe('_blank')
    expect(link.getAttribute('data-lm-info')).toContain('you connect your SoundCloud account')
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
    expectCoverAndText()
    expect(undescribedControls(page.container)).toEqual([])

    // Connected in the browser meanwhile: the window has the focus again, and the panel reads it.
    fake.state.status = CONNECTED
    await act(async () => {
      window.dispatchEvent(new Event('focus'))
      await run()
    })
    expect(words('soundcloud-account')).toBe('Connected as kieran')
    expect(screen.queryByTestId('soundcloud-site')).toBeNull()
    expect(button('soundcloud-upload').disabled).toBe(false)
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('sends the person to the site to connect again when SoundCloud no longer takes the sign-in', async () => {
    const status = { ...CONNECTED, connection: { username: 'kieran', permalinkUrl: PROFILE, needsReconnect: true } }
    const page = await setup({ fake: fakeServer({ status }), site: STUDIO, desktop: true })
    expect(words('soundcloud-account')).toBe(
      'SoundCloud no longer accepts the sign-in for kieran. Connect again on studio.example in a browser to go on uploading: Upload, then Connect again.',
    )
    expect(screen.queryByTestId('soundcloud-connect-form')).toBeNull()
    expect(screen.getByTestId('soundcloud-site').getAttribute('href')).toBe('https://studio.example')
    expect(screen.queryByTestId('soundcloud-upload')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('uploads as the page of the site does once an account is connected', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, site: STUDIO, desktop: true })
    expect(words('soundcloud-account')).toBe('Connected as kieran')
    expect(screen.queryByTestId('soundcloud-site')).toBeNull()
    await press('soundcloud-upload')
    expect(fake.created).toHaveLength(1)
    expect(page.renderPiece).toHaveBeenCalledTimes(1)
    expect(undescribedControls(page.container)).toEqual([])
  })
})

describe('connected', () => {
  it('shows the account, the text from the facts, Private, and Upload ready', async () => {
    const page = await setup()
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
    expect(screen.queryByTestId('soundcloud-upload-note')).toBeNull()
    expect(screen.queryByTestId('soundcloud-retry')).toBeNull()
    // Never on Disconnect: Enter there would forget the account.
    expect(document.activeElement).toBe(screen.getByTestId('soundcloud-title'))
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('says it is connected without a name when SoundCloud did not say whose account it is', async () => {
    const status = { ...CONNECTED, connection: { username: null, permalinkUrl: null, needsReconnect: false } }
    await setup({ fake: fakeServer({ status }) })
    expect(words('soundcloud-account')).toBe('Connected to SoundCloud')
    expect(screen.queryByTestId('soundcloud-profile')).toBeNull()
    expect(button('soundcloud-upload').disabled).toBe(false)
  })

  it('holds Upload back while the sound is off, and says so', async () => {
    const page = await setup({ canRender: false, soundOn: false })
    expect(button('soundcloud-upload').disabled).toBe(true)
    expect(words('soundcloud-upload-note')).toMatch(/sound is off/i)
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('holds Upload back while there is nothing on the field to render, and says so', async () => {
    await setup({ canRender: false, soundOn: true })
    expect(button('soundcloud-upload').disabled).toBe(true)
    expect(words('soundcloud-upload-note')).toMatch(/nothing to render/i)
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
})

describe('uploading', () => {
  it('stops on a render that clips, says by how much, and goes on at Upload anyway', async () => {
    const fake = fakeServer()
    // A peak of 1.2 is 1.6 dB over full scale.
    const page = await setup({ fake, file: rendered(3 * MB, 1.2) })
    await press('soundcloud-upload')
    expect(words('soundcloud-clipped')).toContain('clips by 1.6 dB')
    expect(fake.created).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    await press('soundcloud-upload-anyway')
    expect(fake.created).toHaveLength(1)
    expect(page.renderPiece).toHaveBeenCalledTimes(1)
    expect(screen.queryByTestId('soundcloud-clipped')).toBeNull()
    expect(screen.queryByTestId('soundcloud-upload-anyway')).toBeNull()
  })

  it('says where the upload is at each stage, and ends on the link to the track', async () => {
    const fake = fakeServer()
    let finish: (file: RenderedFile) => void = () => {}
    const page = await setup({
      fake,
      file: () => new Promise<RenderedFile>((resolve) => (finish = resolve)),
    })
    const stage = screen.getByTestId('soundcloud-stage')
    expect(stage.getAttribute('role')).toBe('status')
    expect(stage.textContent).toBe('')

    await press('soundcloud-upload')
    expect(stage.textContent).toBe('Rendering')
    // One upload at a time: the button waits, and the account cannot be let go of.
    expect(button('soundcloud-upload').disabled).toBe(true)
    expect(words('soundcloud-upload-note')).toMatch(/upload is running/i)
    expect(button('soundcloud-disconnect').disabled).toBe(true)
    expect(undescribedControls(page.container)).toEqual([])

    fake.state.holding = true
    await doing(() => finish(rendered(20 * MB)))
    expect(stage.textContent).toBe('Sending 0 of 20 MB')
    const progress = screen.getByTestId('soundcloud-progress') as HTMLProgressElement
    expect(progress.tagName).toBe('PROGRESS')
    expect(progress.getAttribute('aria-label')).toBeTruthy()
    expect(progress.max).toBe(20 * MB)
    expect(progress.value).toBe(0)
    expect(button('soundcloud-disconnect').disabled).toBe(true)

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
    expect(page.renderPiece).not.toHaveBeenCalled()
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
  /** An MP3 as the export panel hands one over: 0:34 long, 400 KB. */
  const exported = (peak = 0.5): RenderedFile => ({
    blob: new Blob([new Uint8Array(400_000)], { type: 'audio/mpeg' }),
    name: 'ambient-town-2026-10-02-0930.mp3',
    durationSec: 34.4,
    peak,
  })

  it('says a render is made as Export is set, and where a file that was exported is sent from', async () => {
    const page = await setup()
    expect(words('soundcloud-source')).toContain(`renders the piece as Export is set: ${RENDERS}`)
    expect(words('soundcloud-source')).toMatch(/press Upload on it in the Export panel/)
    expect(screen.queryByTestId('soundcloud-file')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('shows the picked file with its length and size, and sends it without a render', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, canRender: false, soundOn: false })
    expect(button('soundcloud-upload').disabled).toBe(true)

    await doing(() => page.soundcloud.pickFile(exported()))
    expect(words('soundcloud-file')).toBe('ambient-town-2026-10-02-0930.mp30:34 · 400 KB')
    expect(screen.queryByTestId('soundcloud-source')).toBeNull()
    // A file is there to send, with the sound off and nothing on the field.
    expect(button('soundcloud-upload').disabled).toBe(false)
    expect(screen.queryByTestId('soundcloud-upload-note')).toBeNull()
    expect(undescribedControls(page.container)).toEqual([])

    await press('soundcloud-upload')
    expect(page.renderPiece).not.toHaveBeenCalled()
    expect(fake.created).toHaveLength(1)
    expect(fake.created[0]).toMatchObject({ byteSize: 400_000, contentType: 'audio/mpeg', durationSec: 34.4 })
    // The pick was for this upload: the next one renders again.
    expect(screen.queryByTestId('soundcloud-file')).toBeNull()
    expect(words('soundcloud-source')).toContain(RENDERS)
  })

  it('picks a file from its Upload in the export panel, opens on it, and sends nothing yet', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, open: false, exported: exported() })
    expect(screen.queryByTestId('soundcloud-file')).toBeNull()

    await press('export-upload-mp3')
    expect(words('soundcloud-file')).toContain('ambient-town-2026-10-02-0930.mp3')
    expect(fake.created).toHaveLength(0)
    expect(undescribedControls(page.container)).toEqual([])

    // One upload at a time: while it runs, another file cannot be picked over it.
    fake.state.holding = true
    await press('soundcloud-upload')
    expect(button('export-upload-mp3').disabled).toBe(true)
    expect(button('soundcloud-file-clear').disabled).toBe(true)
    expect(undescribedControls(page.container)).toEqual([])
  })

  it('goes back to rendering on Render', async () => {
    const page = await setup()
    await doing(() => page.soundcloud.pickFile(exported()))
    await press('soundcloud-file-clear')
    expect(page.soundcloud.file).toBeNull()
    expect(screen.queryByTestId('soundcloud-file')).toBeNull()
    expect(words('soundcloud-source')).toContain(RENDERS)

    await press('soundcloud-upload')
    expect(page.renderPiece).toHaveBeenCalledTimes(1)
  })

  it('says a picked file that clips is mended by exporting again', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })
    await doing(() => page.soundcloud.pickFile(exported(1.2)))
    await press('soundcloud-upload')
    expect(words('soundcloud-clipped')).toBe(
      'ambient-town-2026-10-02-0930.mp3 clips by 1.6 dB. Export again with the master lower, or send it as it is.',
    )
    expect(fake.created).toHaveLength(0)

    await press('soundcloud-upload-anyway')
    expect(fake.created).toHaveLength(1)
    expect(page.renderPiece).not.toHaveBeenCalled()
  })
})

describe('the header note', () => {
  it('reads the stage while the panel is shut, keeps the end, and goes when the panel is opened', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake })
    expect(screen.queryByTestId('soundcloud-note')).toBeNull()

    await press('soundcloud-upload')
    // The panel says it while it is open.
    expect(screen.queryByTestId('soundcloud-note')).toBeNull()

    await press('soundcloud')
    expect(screen.queryByTestId('soundcloud-panel')).toBeNull()
    const note = screen.getByTestId('soundcloud-note')
    expect(note.getAttribute('role')).toBe('status')
    expect(note.textContent).toBe('Upload: sending 0 of 3 MB')
    expect(undescribedControls(page.container)).toEqual([])

    fake.state.holding = false
    fake.state.job = [{ status: 'done', permalinkUrl: LINK }]
    await page.release()
    await run()
    expect(words('soundcloud-note')).toBe('Upload: publishing on SoundCloud')

    await run(2000)
    expect(words('soundcloud-note')).toBe('Uploaded: open Upload for the link')
    expect(screen.getByTestId('soundcloud-note').className).not.toContain('text-al-danger')
    await run(60_000)
    expect(words('soundcloud-note')).toBe('Uploaded: open Upload for the link')

    await press('soundcloud')
    expect(screen.queryByTestId('soundcloud-note')).toBeNull()
    expect(screen.getByTestId('soundcloud-track').getAttribute('href')).toBe(LINK)

    // It was seen: shutting the panel does not bring the note back.
    await press('soundcloud')
    expect(screen.queryByTestId('soundcloud-note')).toBeNull()
  })

  it('keeps why an upload failed, in the danger tone, until another starts', async () => {
    const fake = fakeServer()
    fake.state.job = [{ status: 'failed', error: REFUSED }]
    const page = await setup({ fake, open: false })
    // Started with the panel shut, as the agent's tool does.
    await doing(() => page.soundcloud.upload())
    expect(words('soundcloud-note')).toBe('Upload: publishing on SoundCloud')

    await run(2000)
    const note = screen.getByTestId('soundcloud-note')
    expect(note.textContent).toBe(REFUSED)
    expect(note.className).toContain('text-al-danger')

    fake.state.holding = true
    await doing(() => page.soundcloud.upload())
    expect(words('soundcloud-note')).toBe('Upload: sending 0 of 3 MB')
    expect(screen.getByTestId('soundcloud-note').className).not.toContain('text-al-danger')
  })

  it('says to check SoundCloud when an upload was cut off', async () => {
    const fake = fakeServer()
    fake.state.job = [{ status: 'interrupted', error: CUT_OFF }]
    const page = await setup({ fake, open: false })
    await doing(() => page.soundcloud.upload())
    await run(2000)
    expect(words('soundcloud-note')).toBe('Cut off: check SoundCloud before sending again')
  })

  it('says a render that clips is waiting in the panel', async () => {
    let finish: (file: RenderedFile) => void = () => {}
    const page = await setup({
      open: false,
      file: () => new Promise<RenderedFile>((resolve) => (finish = resolve)),
    })
    await doing(() => page.soundcloud.upload())
    expect(words('soundcloud-note')).toBe('Upload: rendering')

    await doing(() => finish(rendered(3 * MB, 1.2)))
    expect(words('soundcloud-note')).toBe('Clips by 1.6 dB: open Upload to send it anyway')
  })

  it('says nothing of an upload that ended before the page was opened', async () => {
    await setup({ fake: fakeServer({ latest: kept({ status: 'done', permalinkUrl: LINK }) }), open: false })
    expect(screen.queryByTestId('soundcloud-note')).toBeNull()
  })
})
