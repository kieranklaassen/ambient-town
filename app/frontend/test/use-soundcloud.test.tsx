// @vitest-environment jsdom
//
// The page's SoundCloud state: the one hook that owns the connection, the
// text, the cover and the upload. The Rails app is stood in for by a server
// in memory that keeps to the contract: one upload at a time, the audio in
// slices at their byte offset, and a job that publishes once the bytes are in.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, render } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { RenderedFile } from '@/pages/live/export-file'
import { ServerError } from '@/pages/live/saved-sessions'
import type { CoverPalette, CoverPiece } from '@/pages/live/soundcloud/cover-art'
import {
  WrongOffset,
  type NewUpload,
  type Sharing,
  type SoundcloudServer,
  type SoundcloudStatus,
  type SoundcloudUpload,
} from '@/pages/live/soundcloud/server'
import { pieceFacts, textFromFacts, type PieceFacts, type TextPiece, type TrackText } from '@/pages/live/soundcloud/track-text'
import { useSoundcloud, type Soundcloud } from '@/pages/live/soundcloud/use-soundcloud'

const MB = 1024 * 1024
const LINK = 'https://soundcloud.com/kieran/low-tide'
const CHANNEL = 'ambient-soundcloud'
const SIGN_IN = 'Sign in to upload to SoundCloud.'
const TRANSFER_STOPPED =
  'The transfer stopped before the server had the whole piece. Press Upload to send it again.'

const CONNECTED: SoundcloudStatus = {
  configured: true,
  setup: null,
  redirectUri: 'https://ambient.town/soundcloud/callback',
  draft: true,
  connection: { username: 'kieran', permalinkUrl: 'https://soundcloud.com/kieran', needsReconnect: false },
  upload: null,
}

/** What the model answers a draft with. */
const DRAFTED: TrackText = {
  title: 'Rain over a held D',
  description: 'Slow rain on glass, a tape that never quite settles.',
  tags: ['ambient', 'rain', 'tape'],
}

/** A piece in D dorian with two sounds on the field, saved as "Low tide". */
function piece(patch: Partial<TextPiece> = {}): TextPiece {
  return {
    sessionName: 'Low tide',
    key: { root: 2, scale: 'dorian' },
    chords: ['Dm', 'G', 'Am', 'C'],
    instrument: 'Glass Keys',
    preset: null,
    sounds: [
      { name: 'Rain on glass', strokes: 2 },
      { name: 'Tape hiss', strokes: 1 },
    ],
    loopLengthSec: 32,
    passes: 2,
    seed: 7,
    date: new Date(2026, 9, 2, 6, 36),
    ...patch,
  }
}

/** The text the facts alone give a piece. */
const written = (of: TextPiece): TrackText => textFromFacts(pieceFacts(of))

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

/** A render of `size` bytes, each byte saying where in the file it sits. */
function rendered(size: number, peak = 0.5): RenderedFile {
  const bytes = new Uint8Array(size)
  for (let index = 0; index < size; index += 1) bytes[index] = index % 251
  return { blob: new Blob([bytes], { type: 'audio/wav' }), name: 'ambient-town-2026-10-02-0636.wav', durationSec: 124.5, peak }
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
function fakeServer({ latest = null }: { latest?: SoundcloudUpload | null } = {}) {
  const state = {
    signedIn: true,
    /** The server cannot be reached. */
    down: false,
    status: CONNECTED,
    /** What the model answers with, or what the draft is refused with. */
    drafted: DRAFTED as TrackText | ServerError,
    /** A slice larger than this is lost on the way, as on a slow line. */
    sliceLimit: Number.POSITIVE_INFINITY,
    /** Each slice, and each draft, waits to be let through. */
    holding: false,
    /** What the job makes of the upload, one step for each time it is read. */
    job: [] as Partial<SoundcloudUpload>[],
  }
  const uploads = new Map<string, SoundcloudUpload>()
  const audio = new Map<string, Blob[]>()
  let latestUid = latest?.uid ?? null
  if (latest) uploads.set(latest.uid, latest)
  const calls: string[] = []
  const created: NewUpload[] = []
  const slices: { offset: number; size: number }[] = []
  const retried: { uid: string; text: TrackText; sharing: Sharing }[] = []
  const drafts: { facts: PieceFacts; text: TrackText }[] = []
  const waiting: (() => void)[] = []

  const reach = () => {
    if (state.down) throw new ServerError('The server could not be reached.', 0)
    if (!state.signedIn) throw new ServerError(SIGN_IN, 401)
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
      calls.push('status')
      reach()
      return status()
    },
    async disconnect() {
      calls.push('disconnect')
      reach()
      if ([...uploads.values()].some(isActive)) {
        throw new ServerError('An upload is running. Disconnect when it has finished.', 409)
      }
      state.status = { ...state.status, connection: null }
      return status()
    },
    async draft(facts, text) {
      calls.push('draft')
      drafts.push({ facts, text })
      await held()
      reach()
      if (state.drafted instanceof ServerError) throw state.drafted
      return state.drafted
    },
    async create(upload) {
      calls.push('create')
      reach()
      const existing = uploads.get(upload.uid)
      if (existing) return { ...existing }
      if ([...uploads.values()].some(isActive)) throw new ServerError('Another upload is still running.', 409)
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
      audio.set(upload.uid, [])
      latestUid = upload.uid
      return { ...find(upload.uid) }
    },
    async sendSlice(uid, offset, bytes) {
      calls.push('slice')
      slices.push({ offset, size: bytes.size })
      await held()
      reach()
      if (bytes.size > state.sliceLimit) throw new ServerError('The server answered 502.', 502)
      const upload = find(uid)
      if (offset !== upload.bytesReceived) {
        throw new WrongOffset(`The server has ${upload.bytesReceived} bytes of this upload.`, upload.bytesReceived)
      }
      audio.get(uid)?.push(bytes)
      upload.bytesReceived += bytes.size
      if (upload.bytesReceived === upload.byteSize) upload.status = 'queued'
      return { ...upload }
    },
    async read(uid) {
      calls.push('read')
      reach()
      const upload = find(uid)
      Object.assign(upload, state.job.shift() ?? {})
      return { ...upload }
    },
    async retry(uid, text, sharing) {
      calls.push('retry')
      reach()
      const upload = find(uid)
      if (!upload.canRetry) throw new ServerError('That upload cannot be sent again.', 409)
      retried.push({ uid, text, sharing })
      Object.assign(upload, text, { sharing, status: 'queued', error: null, canRetry: false })
      return { ...upload }
    },
  }

  return {
    server,
    state,
    uploads,
    audio,
    calls,
    created,
    slices,
    retried,
    drafts,
    /** How many times it has been asked for this. */
    asked: (call: string) => calls.filter((made) => made === call).length,
    /** Lets the request that has waited longest through. */
    release: () => waiting.shift()?.(),
  }
}

type Fake = ReturnType<typeof fakeServer>

/** The channel the callback page speaks on, with the tabs that listen to it. */
class Channel {
  static open: Channel[] = []
  onmessage: ((event: MessageEvent) => void) | null = null
  private readonly listeners = new Set<(event: MessageEvent) => void>()
  private closed = false

  constructor(readonly name: string) {
    Channel.open.push(this)
  }

  addEventListener(_type: 'message', listener: (event: MessageEvent) => void) {
    this.listeners.add(listener)
  }

  removeEventListener(_type: 'message', listener: (event: MessageEvent) => void) {
    this.listeners.delete(listener)
  }

  close() {
    this.closed = true
  }

  /** What another tab posted on the channel called `name`. */
  static post(name: string, data: unknown) {
    const event = new MessageEvent('message', { data })
    for (const channel of Channel.open) {
      if (channel.closed || channel.name !== name) continue
      channel.onmessage?.(event)
      for (const listener of channel.listeners) listener(event)
    }
  }
}

beforeEach(() => {
  vi.useFakeTimers()
  Channel.open = []
  vi.stubGlobal('BroadcastChannel', Channel)
  // jsdom has no canvas: the cover cannot be made unless a test hands it one.
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
})

afterEach(() => {
  cleanup()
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

/** Starts something on the hook and lets it get as far as it can without the clock. */
async function doing(action: () => unknown) {
  await act(async () => {
    void action()
    await vi.advanceTimersByTimeAsync(0)
  })
}

interface Setup {
  fake?: Fake | null
  signedIn?: boolean
  of?: TextPiece
  canRender?: boolean
  /** What the page's render gives; a function is asked each time. */
  file?: RenderedFile | (() => Promise<RenderedFile>)
}

/** A page with the hook on it, wired the way the live page wires it. */
async function setup({ fake = fakeServer(), signedIn = true, of = piece(), canRender = true, file }: Setup = {}) {
  const held: {
    soundcloud: Soundcloud | null
    sign: (signedIn: boolean) => void
    change: (next: TextPiece) => void
  } = { soundcloud: null, sign: () => {}, change: () => {} }
  const renderPiece = vi.fn(async () => (typeof file === 'function' ? file() : (file ?? rendered(3 * MB))))
  const onSignedOut = vi.fn(() => held.sign(false))

  function Page() {
    const [account, setAccount] = useState(signedIn)
    const [current, setCurrent] = useState(of)
    held.sign = setAccount
    held.change = setCurrent
    held.soundcloud = useSoundcloud({
      server: fake?.server ?? null,
      signedIn: account,
      onSignedOut,
      render: renderPiece,
      canRender,
      piece: current,
      cover: COVER,
      palette: GRAPHITE,
    })
    return null
  }

  render(<Page />)
  await run()
  return {
    fake,
    renderPiece,
    onSignedOut,
    /** The hook's latest value. */
    get soundcloud(): Soundcloud {
      if (!held.soundcloud) throw new Error('the page has not rendered')
      return held.soundcloud
    },
    sign: (next: boolean) => doing(() => held.sign(next)),
    change: (next: TextPiece) => doing(() => held.change(next)),
    /** Lets one waiting request through and what follows from it happen. */
    release: () => doing(() => fake?.release()),
  }
}

/** Every byte the server has of an upload, in the order it took them. */
async function received(fake: Fake, uid: string): Promise<Buffer> {
  // Reading a blob takes real time.
  vi.useRealTimers()
  return Buffer.from(await new Blob(fake.audio.get(uid) ?? []).arrayBuffer())
}

/** Whether the page asks before it is left. */
function warnsOnLeaving(): boolean {
  const leaving = new Event('beforeunload', { cancelable: true })
  window.dispatchEvent(leaving)
  return leaving.defaultPrevented
}

/** A canvas that can be drawn on and saved, with the text that was drawn on it. */
function canvasThatDraws() {
  const drawn: string[] = []
  const context = new Proxy(
    {},
    {
      get: (_target, name) =>
        name === 'fillText' ? (line: string) => void drawn.push(line) : () => {},
      set: () => true,
    },
  ) as CanvasRenderingContext2D
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(context)
  vi.spyOn(HTMLCanvasElement.prototype, 'toBlob').mockImplementation((callback, type) =>
    callback(new Blob(['jpeg'], { type })),
  )
  return drawn
}

describe('with no server', () => {
  it('says uploading needs the hosted app, and the text and the cover still work', async () => {
    const page = await setup({ fake: null })
    expect(page.soundcloud.available).toBe(false)
    expect(page.soundcloud.unavailable).toBe(
      'Uploading needs the signed-in hosted app. The cover and the text work here.',
    )
    expect(page.soundcloud.connection).toBeNull()

    expect(page.soundcloud.text).toEqual(written(piece()))
    expect(page.soundcloud.text.title).toBe('Low tide')
    await doing(() => page.soundcloud.setText({ title: 'Lower tide' }))
    expect(page.soundcloud.text.title).toBe('Lower tide')
    expect(page.soundcloud.authors).toEqual({ title: 'owner', description: 'facts', tags: 'facts' })

    // The cover carries the title, and Another draws the next one.
    const first = page.soundcloud.scene
    expect(first.title.lines).toEqual(['Lower tide'])
    expect(first.bands).toHaveLength(2)
    expect(page.soundcloud.variation).toBe(0)
    await doing(() => page.soundcloud.another())
    expect(page.soundcloud.variation).toBe(1)
    expect(page.soundcloud.scene).not.toEqual(first)
    await doing(() => page.soundcloud.setVariation(0))
    expect(page.soundcloud.scene).toEqual(first)

    canvasThatDraws()
    const jpeg = await page.soundcloud.coverJpeg()
    expect(jpeg.type).toBe('image/jpeg')
  })

  it('uploads nothing and drafts nothing', async () => {
    const page = await setup({ fake: null })
    await doing(() => page.soundcloud.upload())
    await doing(() => page.soundcloud.draft())
    expect(page.soundcloud.stage).toEqual({ kind: 'idle' })
    expect(page.soundcloud.drafting).toBe(false)
    expect(page.renderPiece).not.toHaveBeenCalled()
  })
})

describe('the connection', () => {
  it('shows the account that is connected, and reads again when the callback page says so', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })
    expect(page.soundcloud.available).toBe(true)
    expect(page.soundcloud.unavailable).toBeNull()
    expect(page.soundcloud.connection?.username).toBe('kieran')
    expect(page.soundcloud.service).toEqual({
      configured: true,
      setup: null,
      redirectUri: 'https://ambient.town/soundcloud/callback',
      draft: true,
    })
    expect(fake.asked('status')).toBe(1)

    fake.state.status = {
      ...CONNECTED,
      connection: { username: 'marta', permalinkUrl: 'https://soundcloud.com/marta', needsReconnect: false },
    }
    await doing(() => Channel.post(CHANNEL, { outcome: 'connected' }))
    expect(fake.asked('status')).toBe(2)
    expect(page.soundcloud.connection?.username).toBe('marta')
  })

  it('reads again when the window has the focus back', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })
    fake.state.status = { ...CONNECTED, connection: null }
    await doing(() => window.dispatchEvent(new Event('focus')))
    expect(fake.asked('status')).toBe(2)
    expect(page.soundcloud.connection).toBeNull()
  })

  it('asks nothing while signed out, and reads once somebody signs in', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, signedIn: false })
    expect(page.soundcloud.signedIn).toBe(false)
    await doing(() => window.dispatchEvent(new Event('focus')))
    await doing(() => Channel.post(CHANNEL, { outcome: 'connected' }))
    expect(fake.calls).toEqual([])

    await page.sign(true)
    expect(page.soundcloud.signedIn).toBe(true)
    expect(fake.asked('status')).toBe(1)
    expect(page.soundcloud.connection?.username).toBe('kieran')
  })

  it('shows itself signed out when the sign-in has lapsed', async () => {
    const fake = fakeServer()
    fake.state.signedIn = false
    const page = await setup({ fake })
    expect(page.onSignedOut).toHaveBeenCalledTimes(1)
    expect(page.soundcloud.signedIn).toBe(false)
    expect(page.soundcloud.connection).toBeNull()
  })

  it('says why the status could not be read', async () => {
    const fake = fakeServer()
    fake.state.down = true
    const page = await setup({ fake })
    expect(page.soundcloud.service).toBeNull()
    expect(page.soundcloud.serviceError).toBe('The server could not be reached.')

    fake.state.down = false
    await doing(() => page.soundcloud.refresh())
    expect(page.soundcloud.serviceError).toBeNull()
    expect(page.soundcloud.connection?.username).toBe('kieran')
  })

  it('disconnects, and hands on the server’s sentence when it will not', async () => {
    const fake = fakeServer({ latest: kept({ status: 'sending' }) })
    const page = await setup({ fake })
    let refusal: unknown = null
    await doing(() => page.soundcloud.disconnect().catch((error: unknown) => (refusal = error)))
    expect(refusal).toMatchObject({ message: 'An upload is running. Disconnect when it has finished.' })
    expect(page.soundcloud.connection?.username).toBe('kieran')

    fake.state.job = [{ status: 'done', permalinkUrl: LINK }]
    await run(60_000)
    await doing(() => page.soundcloud.disconnect())
    expect(page.soundcloud.connection).toBeNull()
  })
})

describe('the text', () => {
  it('starts from the facts, takes the model’s draft, and keeps what the owner types when the facts change', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })
    expect(page.soundcloud.text).toEqual(written(piece()))
    expect(page.soundcloud.text.description).toContain('D dorian')
    expect(page.soundcloud.authors).toEqual({ title: 'facts', description: 'facts', tags: 'facts' })

    await doing(() => page.soundcloud.draft())
    expect(fake.drafts).toEqual([{ facts: pieceFacts(piece()), text: written(piece()) }])
    expect(page.soundcloud.text).toEqual(DRAFTED)
    expect(page.soundcloud.authors).toEqual({ title: 'model', description: 'model', tags: 'model' })
    expect(page.soundcloud.draftError).toBeNull()

    await doing(() => page.soundcloud.setText({ description: 'Mine.' }))
    expect(page.soundcloud.authors.description).toBe('owner')
    await page.change(piece({ key: { root: 4, scale: 'minor' } }))
    expect(page.soundcloud.text.description).toBe('Mine.')
  })

  it('keeps the text and says what the server said when it has no model key', async () => {
    const fake = fakeServer()
    fake.state.drafted = new ServerError('Set ANTHROPIC_API_KEY on the server to draft the text.', 503)
    const page = await setup({ fake })

    await doing(() => page.soundcloud.draft())
    expect(page.soundcloud.text).toEqual(written(piece()))
    expect(page.soundcloud.authors).toEqual({ title: 'facts', description: 'facts', tags: 'facts' })
    expect(page.soundcloud.draftError).toBe('Set ANTHROPIC_API_KEY on the server to draft the text.')
    expect(page.soundcloud.drafting).toBe(false)
  })

  it('says a draft is running, and leaves a field typed in meanwhile to the owner', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake })
    // Typed before Draft was pressed: pressing Draft is what may replace it.
    await doing(() => page.soundcloud.setText({ description: 'Typed before.' }))

    await doing(() => page.soundcloud.draft())
    expect(page.soundcloud.drafting).toBe(true)
    await doing(() => page.soundcloud.draft())
    expect(fake.asked('draft')).toBe(1)

    await doing(() => page.soundcloud.setText({ title: 'My own title' }))
    await page.release()
    expect(page.soundcloud.drafting).toBe(false)
    expect(page.soundcloud.text).toEqual({
      title: 'My own title',
      description: DRAFTED.description,
      tags: DRAFTED.tags,
    })
    expect(page.soundcloud.authors).toEqual({ title: 'owner', description: 'model', tags: 'model' })
  })

  it('rewrites the fields the owner has not typed in when the facts change', async () => {
    const page = await setup()
    await doing(() => page.soundcloud.setText({ title: 'My own title' }))

    const changed = piece({ key: { root: 4, scale: 'minor' }, sessionName: 'High tide' })
    await page.change(changed)
    expect(page.soundcloud.text).toEqual({
      title: 'My own title',
      description: written(changed).description,
      tags: written(changed).tags,
    })
    expect(page.soundcloud.text.description).toContain('E minor')
    expect(page.soundcloud.authors).toEqual({ title: 'owner', description: 'facts', tags: 'facts' })
  })

  it('goes back to the facts, from the model’s words too, when the piece changes', async () => {
    const page = await setup()
    await doing(() => page.soundcloud.draft())
    expect(page.soundcloud.text).toEqual(DRAFTED)

    const changed = piece({ sessionName: 'High tide' })
    await page.change(changed)
    expect(page.soundcloud.text).toEqual(written(changed))
    expect(page.soundcloud.authors).toEqual({ title: 'facts', description: 'facts', tags: 'facts' })
  })
})

describe('uploading', () => {
  it('sends 20 MB as three slices at their offsets, the progress rising, and then reads the upload to its end', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, file: rendered(20 * MB) })
    expect(page.soundcloud.stage).toEqual({ kind: 'idle' })

    await doing(() => page.soundcloud.upload())
    expect(fake.created).toHaveLength(1)
    expect(fake.created[0]).toMatchObject({
      ...written(piece()),
      sharing: 'private',
      byteSize: 20 * MB,
      contentType: 'audio/wav',
      durationSec: 124.5,
      cover: null,
    })
    expect(fake.created[0].uid).toMatch(/^[A-Za-z0-9_-]{8,64}$/)
    expect(page.soundcloud.stage).toEqual({ kind: 'sending', sentBytes: 0, totalBytes: 20 * MB })

    await page.release()
    expect(page.soundcloud.stage).toEqual({ kind: 'sending', sentBytes: 8 * MB, totalBytes: 20 * MB })
    await page.release()
    expect(page.soundcloud.stage).toEqual({ kind: 'sending', sentBytes: 16 * MB, totalBytes: 20 * MB })
    await page.release()
    expect(fake.slices).toEqual([
      { offset: 0, size: 8 * MB },
      { offset: 8 * MB, size: 8 * MB },
      { offset: 16 * MB, size: 4 * MB },
    ])
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
    expect(fake.asked('read')).toBe(0)

    fake.state.job = [{ status: 'sending' }, { status: 'done', permalinkUrl: LINK, cover: 'attached' }]
    await run(60_000)
    expect(fake.asked('read')).toBe(2)
    expect(page.soundcloud.stage).toEqual({ kind: 'done' })
    expect(page.soundcloud.latest).toMatchObject({ status: 'done', permalinkUrl: LINK, cover: 'attached' })
    expect(page.soundcloud.rendered).toEqual({ durationSec: 124.5, overDb: 0 })

    const audio = await received(fake, fake.created[0].uid)
    expect(audio.equals(Buffer.from(await rendered(20 * MB).blob.arrayBuffer()))).toBe(true)
  })

  it('carries on from the count the server gives when a slice lands at the wrong offset', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, file: rendered(20 * MB) })
    await doing(() => page.soundcloud.upload())
    await page.release()

    // The server kept only half of the first slice.
    const { uid } = fake.created[0]
    const [first] = fake.audio.get(uid) ?? []
    fake.audio.set(uid, [first.slice(0, 4 * MB)])
    fake.uploads.get(uid)!.bytesReceived = 4 * MB

    fake.state.holding = false
    await page.release()
    expect(fake.slices).toEqual([
      { offset: 0, size: 8 * MB },
      { offset: 8 * MB, size: 8 * MB },
      { offset: 4 * MB, size: 8 * MB },
      { offset: 12 * MB, size: 8 * MB },
    ])
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
    const audio = await received(fake, uid)
    expect(audio.equals(Buffer.from(await rendered(20 * MB).blob.arrayBuffer()))).toBe(true)
  })

  it('sends a slice that fails again from the same offset at half the size, and keeps the smaller size', async () => {
    const fake = fakeServer()
    fake.state.sliceLimit = 2 * MB
    const page = await setup({ fake, file: rendered(7 * MB) })

    await doing(() => page.soundcloud.upload())
    expect(fake.slices).toEqual([
      { offset: 0, size: 7 * MB },
      { offset: 0, size: 4 * MB },
      { offset: 0, size: 2 * MB },
      { offset: 2 * MB, size: 2 * MB },
      { offset: 4 * MB, size: 2 * MB },
      { offset: 6 * MB, size: 1 * MB },
    ])
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
    const audio = await received(fake, fake.created[0].uid)
    expect(audio.equals(Buffer.from(await rendered(7 * MB).blob.arrayBuffer()))).toBe(true)
  })

  it('sends the text and the sharing it had when Upload was pressed, whatever changes while it renders', async () => {
    const fake = fakeServer()
    let finish: (file: RenderedFile) => void = () => {}
    const file = () => new Promise<RenderedFile>((resolve) => (finish = resolve))
    const page = await setup({ fake, file })

    await doing(() => page.soundcloud.upload())
    expect(page.soundcloud.stage).toEqual({ kind: 'rendering' })
    await doing(() => page.soundcloud.setSharing('public'))
    await doing(() => page.soundcloud.setText({ title: 'Changed while it rendered', tags: ['late'] }))
    expect(fake.asked('create')).toBe(0)

    await doing(() => finish(rendered(1 * MB)))
    expect(fake.created).toHaveLength(1)
    expect(fake.created[0]).toMatchObject({ ...written(piece()), sharing: 'private' })
  })

  it('goes back to private once a public upload is created', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })
    await doing(() => page.soundcloud.setSharing('public'))
    expect(page.soundcloud.sharing).toBe('public')

    await doing(() => page.soundcloud.upload())
    expect(fake.created[0].sharing).toBe('public')
    expect(page.soundcloud.latest?.sharing).toBe('public')
    expect(page.soundcloud.sharing).toBe('private')
  })

  it('takes a sharing of its own over the one the panel shows', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })
    await doing(() => page.soundcloud.setSharing('public'))
    await doing(() => page.soundcloud.upload({ sharing: 'private' }))
    expect(fake.created[0].sharing).toBe('private')
  })

  it('stops on a render that clips, says by how much, and sends the same bytes once it is confirmed', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, file: rendered(3 * MB, 1.26) })

    await doing(() => page.soundcloud.upload())
    expect(page.soundcloud.stage.kind).toBe('clipped')
    expect(page.soundcloud.stage).toMatchObject({ overDb: expect.closeTo(2.0, 1) as number })
    expect(fake.asked('create')).toBe(0)
    expect(fake.asked('slice')).toBe(0)

    // The tab coming back to the front leaves the question standing.
    await doing(() => window.dispatchEvent(new Event('focus')))
    expect(page.soundcloud.stage.kind).toBe('clipped')

    await doing(() => page.soundcloud.upload({ allowClipping: true }))
    expect(page.renderPiece).toHaveBeenCalledTimes(1)
    expect(fake.created).toHaveLength(1)
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
    expect(page.soundcloud.rendered).toEqual({ durationSec: 124.5, overDb: expect.closeTo(2.0, 1) as number })
    const audio = await received(fake, fake.created[0].uid)
    expect(audio.equals(Buffer.from(await rendered(3 * MB).blob.arrayBuffer()))).toBe(true)
  })

  it('renders again when Upload is pressed on a render that clipped', async () => {
    const fake = fakeServer()
    const peaks = [1.26, 0.5]
    const page = await setup({ fake, file: async () => rendered(1 * MB, peaks.shift()) })

    await doing(() => page.soundcloud.upload())
    expect(page.soundcloud.stage.kind).toBe('clipped')
    await doing(() => page.soundcloud.upload())
    expect(page.renderPiece).toHaveBeenCalledTimes(2)
    expect(fake.created).toHaveLength(1)
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
  })

  it('sends a render that clips straight away when clipping is allowed from the start', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, file: rendered(1 * MB, 1.26) })
    await doing(() => page.soundcloud.upload({ allowClipping: true }))
    expect(fake.created).toHaveLength(1)
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
  })

  it('makes no second upload when Upload is pressed again while one runs', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, file: rendered(10 * MB) })

    await doing(() => {
      void page.soundcloud.upload()
      void page.soundcloud.upload()
    })
    await doing(() => page.soundcloud.upload())
    await page.release()
    await page.release()
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
    await doing(() => page.soundcloud.upload())

    expect(page.renderPiece).toHaveBeenCalledTimes(1)
    expect(fake.asked('create')).toBe(1)
    expect(fake.slices).toHaveLength(2)
  })

  it('says there is nothing to render, and asks the server for nothing', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, canRender: false })
    expect(page.soundcloud.canRender).toBe(false)

    await doing(() => page.soundcloud.upload())
    expect(page.soundcloud.stage.kind).toBe('failed')
    expect(page.renderPiece).not.toHaveBeenCalled()
    expect(fake.asked('create')).toBe(0)
  })

  it('says why the render failed', async () => {
    const fake = fakeServer()
    const page = await setup({
      fake,
      file: () => Promise.reject(new Error('The plug-in on the master did not answer.')),
    })
    await doing(() => page.soundcloud.upload())
    expect(page.soundcloud.stage).toEqual({ kind: 'failed', error: 'The plug-in on the master did not answer.' })
    expect(page.soundcloud.canRetry).toBe(false)
    expect(fake.asked('create')).toBe(0)
  })

  it('sends the cover as it was when Upload was pressed', async () => {
    const drawn = canvasThatDraws()
    const fake = fakeServer()
    let finish: (file: RenderedFile) => void = () => {}
    const page = await setup({ fake, file: () => new Promise<RenderedFile>((resolve) => (finish = resolve)) })

    await doing(() => page.soundcloud.upload())
    await doing(() => page.soundcloud.setText({ title: 'Changed while it rendered' }))
    await doing(() => finish(rendered(1 * MB)))

    expect(fake.created[0].cover?.type).toBe('image/jpeg')
    expect(drawn).toEqual(['Low tide'])
    expect(page.soundcloud.latest?.cover).toBe('pending')
  })

  it('asks before the page is left only while it renders or sends the audio', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    let finish: (file: RenderedFile) => void = () => {}
    const page = await setup({ fake, file: () => new Promise<RenderedFile>((resolve) => (finish = resolve)) })
    expect(warnsOnLeaving()).toBe(false)

    await doing(() => page.soundcloud.upload())
    expect(page.soundcloud.stage).toEqual({ kind: 'rendering' })
    expect(warnsOnLeaving()).toBe(true)

    await doing(() => finish(rendered(1 * MB)))
    expect(page.soundcloud.stage.kind).toBe('sending')
    expect(warnsOnLeaving()).toBe(true)

    await page.release()
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
    expect(warnsOnLeaving()).toBe(false)
  })
})

describe('the end of an upload', () => {
  /** An upload whose bytes are all in, with the job still to run. */
  async function published(job: Partial<SoundcloudUpload>[]) {
    const fake = fakeServer()
    const page = await setup({ fake })
    await doing(() => page.soundcloud.upload())
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
    fake.state.job = job
    await run(60_000)
    const reads = fake.asked('read')
    // Nothing more is read once it has ended.
    await run(60_000)
    expect(fake.asked('read')).toBe(reads)
    return { fake, page, reads }
  }

  it('is done, with the link and what became of the cover', async () => {
    const { page, reads } = await published([
      { status: 'sending' },
      { status: 'sending' },
      { status: 'done', permalinkUrl: LINK, cover: 'skipped' },
    ])
    expect(reads).toBe(3)
    expect(page.soundcloud.stage).toEqual({ kind: 'done' })
    expect(page.soundcloud.latest?.permalinkUrl).toBe(LINK)
    expect(page.soundcloud.latest?.cover).toBe('skipped')
    expect(page.soundcloud.canRetry).toBe(false)
  })

  it('is failed, with the reason, and can be sent again when the server says so', async () => {
    const error = 'SoundCloud refused the track: the account has no upload time left.'
    const { page, reads } = await published([{ status: 'failed', error, canRetry: true }])
    expect(reads).toBe(1)
    expect(page.soundcloud.stage).toEqual({ kind: 'failed', error })
    expect(page.soundcloud.canRetry).toBe(true)
  })

  it('is interrupted, with what to do about it', async () => {
    const error = 'The upload was cut off. Look on SoundCloud for the track before sending it again.'
    const { page } = await published([{ status: 'sending' }, { status: 'interrupted', error, canRetry: true }])
    expect(page.soundcloud.stage).toEqual({ kind: 'interrupted', error })
    expect(page.soundcloud.canRetry).toBe(true)
  })

  it('keeps reading while the server is away for a moment', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })
    await doing(() => page.soundcloud.upload())
    fake.state.down = true
    await run(10_000)
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })

    fake.state.down = false
    fake.state.job = [{ status: 'done', permalinkUrl: LINK }]
    await run(10_000)
    expect(page.soundcloud.stage).toEqual({ kind: 'done' })
  })
})

describe('sending an upload again', () => {
  it('posts the text and the sharing the panel has now, and reads to the end without rendering', async () => {
    const error = 'SoundCloud could not be reached.'
    const fake = fakeServer({ latest: kept({ status: 'failed', error, canRetry: true }) })
    const page = await setup({ fake })
    expect(page.soundcloud.stage).toEqual({ kind: 'failed', error })
    expect(page.soundcloud.canRetry).toBe(true)

    await doing(() => page.soundcloud.setText({ title: 'Low tide, again' }))
    await doing(() => page.soundcloud.setSharing('public'))
    await doing(() => page.soundcloud.retry())
    expect(fake.retried).toEqual([
      { uid: 'earlier-0001', text: { ...written(piece()), title: 'Low tide, again' }, sharing: 'public' },
    ])
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
    // A public track is a fresh choice each time.
    expect(page.soundcloud.sharing).toBe('private')

    fake.state.job = [{ status: 'sending' }, { status: 'done', permalinkUrl: LINK }]
    await run(60_000)
    expect(page.soundcloud.stage).toEqual({ kind: 'done' })
    expect(page.soundcloud.latest?.permalinkUrl).toBe(LINK)
    expect(page.renderPiece).not.toHaveBeenCalled()
    expect(fake.asked('create')).toBe(0)
  })

  it('says why when the server will not send it again', async () => {
    const fake = fakeServer({ latest: kept({ status: 'failed', error: 'SoundCloud could not be reached.', canRetry: true }) })
    const page = await setup({ fake })
    fake.uploads.get('earlier-0001')!.canRetry = false

    await doing(() => page.soundcloud.retry())
    expect(page.soundcloud.stage).toEqual({ kind: 'failed', error: 'That upload cannot be sent again.' })
  })
})

describe('the latest upload, on a page that did not send it', () => {
  it('is read to its end when it is still on its way to SoundCloud', async () => {
    const fake = fakeServer({ latest: kept({ status: 'sending' }) })
    const page = await setup({ fake })
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
    expect(page.soundcloud.latest?.uid).toBe('earlier-0001')

    // Pressing Upload meanwhile makes no second track.
    await doing(() => page.soundcloud.upload())
    expect(page.renderPiece).not.toHaveBeenCalled()

    fake.state.job = [{ status: 'sending' }, { status: 'done', permalinkUrl: LINK }]
    await run(60_000)
    expect(page.soundcloud.stage).toEqual({ kind: 'done' })
    expect(page.soundcloud.latest?.permalinkUrl).toBe(LINK)
  })

  it('shows how much another tab has sent', async () => {
    const fake = fakeServer({ latest: kept({ status: 'receiving', bytesReceived: 8 * MB }) })
    const page = await setup({ fake })
    expect(page.soundcloud.stage).toEqual({ kind: 'sending', sentBytes: 8 * MB, totalBytes: 20 * MB })
    // This page is not the one sending it.
    expect(warnsOnLeaving()).toBe(false)
  })

  it('says the transfer stopped, and offers Upload and not Send again', async () => {
    const fake = fakeServer({
      latest: kept({ status: 'failed', bytesReceived: 8 * MB, error: TRANSFER_STOPPED, canRetry: false }),
    })
    const page = await setup({ fake })
    expect(page.soundcloud.stage).toEqual({ kind: 'failed', error: TRANSFER_STOPPED })
    expect(page.soundcloud.canRetry).toBe(false)
    await run(60_000)
    expect(fake.asked('read')).toBe(0)

    await doing(() => page.soundcloud.upload())
    expect(page.renderPiece).toHaveBeenCalledTimes(1)
    expect(fake.created).toHaveLength(1)
    expect(fake.created[0].uid).not.toBe('earlier-0001')
  })

  it('shows the link of one that is done', async () => {
    const fake = fakeServer({ latest: kept({ permalinkUrl: LINK }) })
    const page = await setup({ fake })
    expect(page.soundcloud.stage).toEqual({ kind: 'done' })
    expect(page.soundcloud.latest?.permalinkUrl).toBe(LINK)
    await run(60_000)
    expect(fake.asked('read')).toBe(0)
  })
})

describe('a sign-in that lapses while the audio goes up', () => {
  it('shows the page signed out and keeps the render: signed in again, Upload carries on without rendering', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, file: rendered(20 * MB) })
    await doing(() => page.soundcloud.upload())
    await page.release()

    fake.state.signedIn = false
    await page.release()
    expect(page.onSignedOut).toHaveBeenCalled()
    expect(page.soundcloud.signedIn).toBe(false)
    expect(page.soundcloud.stage).toEqual({ kind: 'failed', error: SIGN_IN })
    expect(page.soundcloud.canRetry).toBe(false)
    expect(warnsOnLeaving()).toBe(false)

    fake.state.signedIn = true
    fake.state.holding = false
    await page.sign(true)
    // What the server says of the upload does not take the page's own render from it.
    expect(page.soundcloud.stage).toEqual({ kind: 'failed', error: SIGN_IN })

    await doing(() => page.soundcloud.upload())
    expect(page.renderPiece).toHaveBeenCalledTimes(1)
    expect(fake.created).toHaveLength(1)
    expect(fake.slices).toEqual([
      { offset: 0, size: 8 * MB },
      { offset: 8 * MB, size: 8 * MB },
      { offset: 8 * MB, size: 8 * MB },
      { offset: 16 * MB, size: 4 * MB },
    ])
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
    const audio = await received(fake, fake.created[0].uid)
    expect(audio.equals(Buffer.from(await rendered(20 * MB).blob.arrayBuffer()))).toBe(true)
  })

  it('keeps the render when the sign-in is found lapsed before the upload is made', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })
    fake.state.signedIn = false
    await doing(() => page.soundcloud.upload())
    expect(page.soundcloud.signedIn).toBe(false)
    expect(page.soundcloud.stage).toEqual({ kind: 'failed', error: SIGN_IN })
    expect(fake.created).toHaveLength(0)

    fake.state.signedIn = true
    await page.sign(true)
    await doing(() => page.soundcloud.upload())
    expect(page.renderPiece).toHaveBeenCalledTimes(1)
    expect(fake.created).toHaveLength(1)
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
  })
})

describe('a transfer the server cannot be reached for', () => {
  it('stops with the render kept, and carries on from where it was on the next Upload', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, file: rendered(20 * MB) })
    await doing(() => page.soundcloud.upload())
    await page.release()

    fake.state.down = true
    fake.state.holding = false
    await page.release()
    expect(page.soundcloud.stage.kind).toBe('failed')
    expect(page.soundcloud.stage).toMatchObject({ error: expect.stringContaining('could not be reached') as string })
    // Tried at 8, 4, 2 and 1 MB before giving up.
    expect(fake.slices.slice(1).map((slice) => slice.size)).toEqual([8 * MB, 4 * MB, 2 * MB, 1 * MB])

    fake.state.down = false
    await doing(() => page.soundcloud.upload())
    expect(page.renderPiece).toHaveBeenCalledTimes(1)
    expect(fake.created).toHaveLength(1)
    expect(page.soundcloud.stage).toEqual({ kind: 'publishing' })
    const audio = await received(fake, fake.created[0].uid)
    expect(audio.equals(Buffer.from(await rendered(20 * MB).blob.arrayBuffer()))).toBe(true)
  })

  it('does not finish a public upload under a press that says private', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, file: rendered(20 * MB) })
    await doing(() => page.soundcloud.setSharing('public'))
    await doing(() => page.soundcloud.upload())
    await page.release()
    fake.state.down = true
    fake.state.holding = false
    await page.release()
    expect(page.soundcloud.stage.kind).toBe('failed')
    expect(page.soundcloud.sharing).toBe('private')
    const sent = fake.slices.length

    // The panel reads private again, so this press is another upload: it is
    // rendered afresh, and the server, which still holds the first, has the last word.
    fake.state.down = false
    await doing(() => page.soundcloud.upload())
    expect(fake.slices).toHaveLength(sent)
    expect(page.renderPiece).toHaveBeenCalledTimes(2)
    expect(page.soundcloud.stage).toEqual({ kind: 'failed', error: 'Another upload is still running.' })
  })
})
