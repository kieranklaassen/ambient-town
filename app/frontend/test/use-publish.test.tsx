// @vitest-environment jsdom
//
// The page's side of publishing a piece: the one hook that owns the list of
// what the account has published, the limits, and a publish from the press
// to the piece's address. The Rails app is stood in for by a server in memory
// that keeps to the contract: a piece is announced, its audio comes in slices
// at their byte offset, the last byte publishes it, and an account holds only
// so much. The text and the cover are the SoundCloud hook's, and the file is
// the page's last export of the piece, wired here the way the live page wires
// them: an export with an MP3, an export of the WAV alone whose MP3 is written
// at the press, or no export yet. A playable piece is the piece on the field
// put together as its file, which the page hands the hook a way to do. A piece
// published as both is that file with the export's MP3 beside it: one piece
// to the server, whose two files go to an address each.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, render } from '@testing-library/react'
import { useMemo, useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { PLACE } from '@/lib/place'
import type { RenderedFile } from '@/pages/live/export-file'
import {
  NoRoom,
  type NewPiece,
  type PublishLimits,
  type PublishServer,
  type PublishUsed,
  type PublishedList,
  type PublishedPiece,
  type SliceOf,
} from '@/pages/live/publish/server'
import {
  EXPORT_FIRST,
  LEFT_BEFORE_PACKING,
  SIGNED_OUT,
  megabytes,
  usePublish,
  type Publish,
  type PublishKind,
  type PublishSource,
} from '@/pages/live/publish/use-publish'
import { ServerError } from '@/pages/live/saved-sessions'
import type { CoverPalette, CoverPiece } from '@/pages/live/soundcloud/cover-art'
import { WrongOffset } from '@/pages/live/soundcloud/server'
import { pieceFacts, textFromFacts, type TextPiece, type TrackText } from '@/pages/live/soundcloud/track-text'
import { useSoundcloud, type Soundcloud, type UploadSite } from '@/pages/live/soundcloud/use-soundcloud'

const MB = 1024 * 1024
const PLACE_ADDRESS = `https://ambient.town${PLACE.path}`

const LIMITS: PublishLimits = { pieces: 20, bytes: 250 * MB, pieceBytes: 60 * MB }

// What the server says when it refuses.
const SIGN_IN = 'Sign in to publish a piece.'
const NAMELESS = 'Give your account a name before you publish: listeners see it beside the piece.'
const FULL = 'This account holds 20 published pieces, which is the most it can. Take one down to make room.'
const NO_BYTES = 'This account has too little room left for the piece. Take a piece down to make room.'
const GONE = 'That piece is no longer being received. Press Publish to send it again.'
const NOT_YOURS = 'That piece is not one of yours.'
const NO_LENGTH = 'A slice is sent with its length, and is 8 MB at most.'
const AUDIO_ALONE = 'This piece was announced as audio, and has no file but its audio. Publish the piece again.'
const NOT_PLAYABLE = 'Audio byte size is for a playable piece: an audio piece is its own audio'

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
    bars: 16,
    bpm: 120,
    passes: 2,
    seed: 7,
    date: new Date(2026, 9, 7, 6, 36),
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

/** The wave an export measured: 120 heights. */
const WAVE = Array.from({ length: 120 }, (_, point) => (point * 7) % 101)

/** An MP3 of `size` bytes as an export leaves it, each byte saying where in the file it sits. */
function rendered(size: number, peak = 0.5): RenderedFile {
  const bytes = new Uint8Array(size)
  for (let index = 0; index < size; index += 1) bytes[index] = index % 251
  return {
    blob: new Blob([bytes], { type: 'audio/mpeg' }),
    name: 'ambient-town-2026-10-07-0636.mp3',
    durationSec: 361.2,
    peak,
    wave: WAVE,
  }
}

/** The page's last export of the piece, as far as a publish reads it. */
interface Exported {
  /** The MP3 it wrote; null when it wrote only the WAV. */
  mp3: RenderedFile | null
  /** How long the exported sound is, in seconds. */
  durationSec: number
}

/** An export that wrote this MP3. */
const withMp3 = (mp3: RenderedFile): Exported => ({ mp3, durationSec: mp3.durationSec })

/** An export of the WAV alone, of this many seconds. */
const wavOnly = (durationSec = 361.2): Exported => ({ mp3: null, durationSec })

const addressOf = (uid: string): string => `${PLACE_ADDRESS}/${uid}`

/** A piece the account published before: the higher the number, the later. */
function earlier(number: number, byteSize = 10 * MB): PublishedPiece {
  const uid = `earlier-${String(number).padStart(4, '0')}`
  return {
    uid,
    kind: 'audio',
    status: 'published',
    title: `Earlier ${number}`,
    durationSec: 250,
    byteSize,
    bytesReceived: byteSize,
    audioByteSize: null,
    audioBytesReceived: 0,
    publishedAt: '2026-10-01T08:00:00Z',
    publishedOn: '1 October 2026',
    address: addressOf(uid),
  }
}

/** A piece the account published before as both: a playable piece of `byteSize` with `audioByteSize` of audio beside it. */
function earlierBoth(number: number, byteSize: number, audioByteSize: number): PublishedPiece {
  return { ...earlier(number, byteSize), kind: 'playable', audioByteSize, audioBytesReceived: audioByteSize }
}

/** The account's side of the Rails app's published pieces, as the contract has it. */
function fakeServer({ published = 0, pieceBytes = 10 * MB }: { published?: number; pieceBytes?: number } = {}) {
  const state = {
    signedIn: true,
    /** The server cannot be reached. */
    down: false,
    /** The account's name as listeners see it. */
    name: 'Ada' as string | null,
    limits: LIMITS,
    /** A slice larger than this is lost on the way, as on a slow line. */
    sliceLimit: Number.POSITIVE_INFINITY,
    /** Each slice waits to be let through. */
    holding: false,
    /** The next piece is made, and the answer that says so is lost on the way. */
    losesAnswer: false,
    /** The server falls over when the list is asked for. */
    listFails: false,
    /** The next slice is refused outright and nothing of it is kept: the piece stays on the server as it was. */
    refusesSlice: false,
  }
  /**
   * Every piece of the account, with the bytes that were put at each of its two addresses, and the
   * published ones newest first. `audio` is what came to the audio's address: an audio piece's
   * file, the one file of a playable piece that has no audio, and the audio beside a playable
   * piece that has. `file` is what came to the piece's own address: the own file of such a piece.
   */
  const rows = new Map<string, { piece: PublishedPiece; audio: Blob[]; file: Blob[] }>()
  let newestFirst: string[] = []
  for (let number = 1; number <= published; number += 1) another(earlier(number, pieceBytes))
  const calls: string[] = []
  const announced: NewPiece[] = []
  /** Every slice that was sent, landed or not, with the address it was put at. */
  const slices: { uid: string; offset: number; size: number; of: SliceOf }[] = []
  const waiting: (() => void)[] = []

  /** A piece published from somewhere else: another tab, another browser. */
  function another(piece: PublishedPiece) {
    rows.set(piece.uid, { piece, audio: [], file: [] })
    newestFirst = [piece.uid, ...newestFirst]
  }

  const reach = () => {
    if (state.down) throw new ServerError('The server could not be reached.', 0)
    if (!state.signedIn) throw new ServerError(SIGN_IN, 401)
  }
  const held = async () => {
    if (state.holding) await new Promise<void>((resolve) => waiting.push(resolve))
  }
  const publishedPieces = (): PublishedPiece[] => newestFirst.map((uid) => ({ ...rows.get(uid)!.piece }))
  // The limits count published pieces: one that is still coming in takes its room when it is announced.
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
    limits: state.limits,
    used: used(),
    place: PLACE_ADDRESS,
    name: state.name,
  })

  const server: PublishServer = {
    async list() {
      calls.push('list')
      reach()
      if (state.listFails) throw new ServerError('The server answered 502.', 502)
      return list()
    },
    async announce(piece) {
      calls.push('announce')
      reach()
      const existing = rows.get(piece.uid)
      if (existing) return { ...existing.piece }
      if (state.name === null) throw new ServerError(NAMELESS, 422)
      // Only a playable piece has audio beside it: an audio piece is its own audio.
      if (piece.kind === 'audio' && piece.audioByteSize !== null) throw new ServerError(NOT_PLAYABLE, 422)
      // An account has one unfinished publish at most: a new one takes its place.
      for (const [uid, row] of rows) if (row.piece.status === 'receiving') rows.delete(uid)
      const holds = used()
      if (holds.pieces + 1 > state.limits.pieces) throw new NoRoom(FULL, state.limits, holds)
      // The two files of a piece count together.
      const size = piece.byteSize + (piece.audioByteSize ?? 0)
      if (holds.bytes + size > state.limits.bytes) throw new NoRoom(NO_BYTES, state.limits, holds)
      announced.push(piece)
      rows.set(piece.uid, {
        piece: {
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
        },
        audio: [],
        file: [],
      })
      if (state.losesAnswer) {
        state.losesAnswer = false
        throw new ServerError('The server could not be reached.', 0)
      }
      return { ...rows.get(piece.uid)!.piece }
    },
    async sendSlice(uid, offset, bytes, of = 'audio') {
      calls.push('slice')
      slices.push({ uid, offset, size: bytes.size, of })
      await held()
      reach()
      if (bytes.size > state.sliceLimit) throw new ServerError('The server answered 502.', 502)
      if (state.refusesSlice) {
        state.refusesSlice = false
        throw new ServerError(NO_LENGTH, 422)
      }
      const row = rows.get(uid)
      if (!row || row.piece.status !== 'receiving') throw new ServerError(GONE, 404)
      if (of === 'piece' && row.piece.kind !== 'playable') throw new ServerError(AUDIO_ALONE, 422)
      // The audio's address takes the audio beside a playable piece, and the one file of any other
      // piece. Each file is counted by itself.
      const beside = of === 'audio' && row.piece.audioByteSize !== null
      const has = beside ? row.piece.audioBytesReceived : row.piece.bytesReceived
      if (offset !== has) throw new WrongOffset(`The server has ${has} bytes of this file. Carry on from there.`, has)
      row[of === 'piece' ? 'file' : 'audio'].push(bytes)
      if (beside) row.piece.audioBytesReceived += bytes.size
      else row.piece.bytesReceived += bytes.size
      // The byte that leaves nothing of the piece to come publishes it, whichever file it is of.
      const whole =
        row.piece.bytesReceived === row.piece.byteSize && row.piece.audioBytesReceived === (row.piece.audioByteSize ?? 0)
      if (whole) {
        Object.assign(row.piece, { status: 'published', publishedAt: '2026-10-07T06:40:00Z', publishedOn: '7 October 2026' })
        newestFirst = [uid, ...newestFirst]
      }
      return { ...row.piece }
    },
    async takeDown(uid) {
      calls.push('take down')
      reach()
      if (rows.get(uid)?.piece.status !== 'published') throw new ServerError(NOT_YOURS, 404)
      rows.delete(uid)
      newestFirst = newestFirst.filter((each) => each !== uid)
      return list()
    },
  }

  return {
    server,
    state,
    rows,
    calls,
    announced,
    slices,
    another,
    /** Removes a piece behind the page's back, as a publish or a take-down from another tab does. */
    remove(uid: string) {
      rows.delete(uid)
      newestFirst = newestFirst.filter((each) => each !== uid)
    },
    /** How many times it has been asked for this. */
    asked: (call: string) => calls.filter((made) => made === call).length,
    /** Lets the request that has waited longest through. */
    release: () => waiting.shift()?.(),
  }
}

type Fake = ReturnType<typeof fakeServer>

beforeEach(() => {
  vi.useFakeTimers()
  // jsdom has no canvas: the covers cannot be made unless a test hands it one.
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
  vi.useRealTimers()
})

/** Lets what is under way carry on: requests are answered. */
async function run() {
  await act(async () => {
    await vi.advanceTimersByTimeAsync(0)
  })
}

/** Starts something on the page and lets it get as far as it can. */
async function doing(action: () => unknown) {
  await act(async () => {
    void action()
    await vi.advanceTimersByTimeAsync(0)
  })
}

interface Setup {
  fake?: Fake | null
  signedIn?: boolean
  /** The place's side of the Publish page is on screen. */
  shown?: boolean
  /** The page's last export: one with an MP3 of 3 MB unless a test says otherwise, and null while there is none. */
  exported?: Exported | null
  /** What writing the MP3 from the exported WAV gives; a function is asked each time. */
  encoded?: RenderedFile | (() => Promise<RenderedFile>)
  /** With no server: the site that publishes, as the desktop app's shell names it. */
  site?: UploadSite
  /** With no server: the page is the desktop app's. */
  desktop?: boolean
  /** The piece on the field put together as its file: 8 KB unless a test says otherwise; a function is asked each time. */
  packed?: Uint8Array | (() => Promise<Uint8Array>)
}

/** How long one pass of the piece's loop is, in seconds: 16 bars at 120. */
const PASS_SEC = 32

/** A piece's own file of `size` bytes, beginning as a zip does, each byte saying where in the file it sits. */
function pieceFile(size: number): Uint8Array {
  const bytes = new Uint8Array(size)
  for (let index = 0; index < size; index += 1) bytes[index] = index % 241
  bytes.set([0x50, 0x4b, 0x03, 0x04])
  return bytes
}

/** A page with the two hooks on it and its last export, wired the way the live page wires them. */
async function setup({
  fake = fakeServer(),
  signedIn = true,
  shown = true,
  exported = withMp3(rendered(3 * MB)),
  encoded,
  site,
  desktop,
  packed,
}: Setup = {}) {
  const held: {
    publish: Publish | null
    soundcloud: Soundcloud | null
    /** The export as the page last drew it. */
    exported: Exported | null
    sign: (signedIn: boolean) => void
    name: (name: string | null) => void
    change: (next: TextPiece) => void
    show: (shown: boolean) => void
    export: (next: Exported | null) => void
    /** The piece's edit mark as the page last drew it, and the way to make an edit. */
    mark: number
    edit: () => void
    /** Which piece is on the field, and the way to have another take its place. */
    field: number
    another: () => void
  } = {
    publish: null,
    soundcloud: null,
    exported,
    sign: () => {},
    name: () => {},
    change: () => {},
    show: () => {},
    export: () => {},
    mark: 0,
    edit: () => {},
    field: 0,
    another: () => {},
  }
  // Putting the piece together reads it as it stands, and says at which edit mark that was. Which piece it
  // was of is read once the bytes are there: the page reads it after waits of its own, so a piece that
  // took the field while a test held the bytes back is the one it names.
  const pack = vi.fn(async (): Promise<{ bytes: Uint8Array; field: number; mark: number; passSec: number }> => {
    const mark = held.mark
    const bytes = await (typeof packed === 'function' ? packed() : (packed ?? pieceFile(8192)))
    return { bytes, field: held.field, mark, passSec: PASS_SEC }
  })
  // Writing the MP3 keeps it with the export's files, as the page's export does: while that export is
  // still the page's it has an MP3 from then on, the same bytes on a record of its own.
  const writeMp3 = vi.fn(async (): Promise<RenderedFile> => {
    const of = held.exported
    const file = await (typeof encoded === 'function' ? encoded() : (encoded ?? rendered(3 * MB)))
    if (of !== null && held.exported === of) held.export({ ...of, mp3: { ...file } })
    return file
  })
  const onSignedOut = vi.fn(() => held.sign(false))

  function Page() {
    const [account, setAccount] = useState(signedIn)
    // The account's name as the page knows it: the one the server has, until a test says otherwise.
    const [name, setName] = useState(fake?.state.name ?? null)
    const [current, setCurrent] = useState(() => piece())
    const [open, setOpen] = useState(shown)
    const [result, setResult] = useState(exported)
    const [mark, setMark] = useState(0)
    const [field, setField] = useState(0)
    held.mark = mark
    held.edit = () => setMark((before) => before + 1)
    held.field = field
    // Another piece has no edits yet: its mark starts over.
    held.another = () => {
      setField((before) => before + 1)
      setMark(0)
    }
    held.exported = result
    held.sign = setAccount
    held.name = setName
    held.change = setCurrent
    held.show = setOpen
    held.export = setResult
    // The text and the cover are one set for both destinations: this hook holds them.
    const soundcloud = useSoundcloud({
      server: null,
      signedIn: account,
      onSignedOut,
      file: result?.mp3 ?? null,
      piece: current,
      cover: COVER,
      palette: GRAPHITE,
    })
    held.soundcloud = soundcloud
    // What a publish takes of the export is made anew only when the export is another.
    const source = useMemo((): PublishSource | null => (result === null ? null : { ...result, writeMp3 }), [result])
    const playable = useMemo(() => ({ field, mark, passSec: PASS_SEC, pack }), [field, mark])
    held.publish = usePublish({
      server: fake?.server ?? null,
      site,
      desktop,
      signedIn: account,
      accountName: account ? name : null,
      onSignedOut,
      shown: open,
      exported: source,
      piece: playable,
      soundcloud,
    })
    return null
  }

  render(<Page />)
  await run()
  return {
    fake,
    writeMp3,
    pack,
    onSignedOut,
    /** The hook's latest value. */
    get publish(): Publish {
      if (!held.publish) throw new Error('the page has not rendered')
      return held.publish
    },
    get soundcloud(): Soundcloud {
      if (!held.soundcloud) throw new Error('the page has not rendered')
      return held.soundcloud
    },
    sign: (next: boolean) => doing(() => held.sign(next)),
    /** Gives the account a name the way Settings does: the server keeps it, and the page knows it without being left. */
    name: (next: string) =>
      doing(() => {
        if (fake) fake.state.name = next
        held.name(next)
      }),
    /** Another piece on the field, with the export left as it is. */
    change: (next: TextPiece) => doing(() => held.change(next)),
    show: (next: boolean) => doing(() => held.show(next)),
    /** The piece is exported again; with null the export is forgotten, as when another piece takes the field. */
    export: (next: Exported | null) => doing(() => held.export(next)),
    /** Lets one waiting request through and what follows from it happen. */
    release: () => doing(() => fake?.release()),
    /** The piece on the field is changed: a stroke moved, a sound added. */
    edit: () => doing(() => held.edit()),
    /** Another piece takes the field (New, or a session opened), with no edits of its own yet. */
    another: () => doing(() => held.another()),
    /** The switch between audio, playable and both, as the panel presses it. */
    as: (kind: PublishKind) => doing(() => held.publish?.setKind(kind)),
  }
}

/**
 * Every byte the server was sent of a piece at one of its two addresses, in the order it took
 * them: at the audio's, unless `of` says the piece's own.
 */
async function received(fake: Fake, uid: string, of: SliceOf = 'audio'): Promise<Buffer> {
  // Reading a blob takes real time.
  vi.useRealTimers()
  const row = fake.rows.get(uid)
  return Buffer.from(await new Blob((of === 'piece' ? row?.file : row?.audio) ?? []).arrayBuffer())
}

async function bytesOf(file: RenderedFile): Promise<Buffer> {
  vi.useRealTimers()
  return Buffer.from(await file.blob.arrayBuffer())
}

/** Whether the page asks before it is left. */
function warnsOnLeaving(): boolean {
  const leaving = new Event('beforeunload', { cancelable: true })
  window.dispatchEvent(leaving)
  return leaving.defaultPrevented
}

/** A canvas that can be drawn on and saved: each file says how many pixels a side it was drawn at. */
function canvasThatDraws() {
  const context = new Proxy({}, { get: () => () => {}, set: () => true }) as CanvasRenderingContext2D
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(context)
  vi.spyOn(HTMLCanvasElement.prototype, 'toBlob').mockImplementation(function (this: HTMLCanvasElement, callback, type) {
    callback(new Blob([`jpeg ${this.width} by ${this.height}`], { type }))
  })
}

describe('publishing a piece', () => {
  it('announces once with both covers, sends every byte in order, ends on the address and reads the list', async () => {
    canvasThatDraws()
    const fake = fakeServer({ published: 3 })
    fake.state.holding = true
    const page = await setup({ fake, exported: withMp3(rendered(20 * MB)) })
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    expect(page.publish.running).toBe(false)
    expect(page.publish.name).toBe('Ada')
    expect(page.publish.limits).toEqual({ pieces: 20, bytes: 250 * MB, pieceBytes: 60 * MB })
    expect(page.publish.used).toEqual({ pieces: 3, bytes: 30 * MB })
    expect(fake.asked('list')).toBe(1)

    await doing(() => page.publish.publish())
    // What goes up is the export's MP3 as it is: nothing is written for the publish.
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.announced).toHaveLength(1)
    // An audio piece is one file: it is announced as audio, with no audio beside it.
    expect(fake.announced[0]).toMatchObject({
      ...written(piece()),
      kind: 'audio',
      byteSize: 20 * MB,
      audioByteSize: null,
      durationSec: 361.2,
      wave: WAVE,
    })
    const { uid } = fake.announced[0]
    expect(uid).toMatch(/^[A-Za-z0-9_-]{8,64}$/)
    expect(page.publish.stage).toEqual({ kind: 'sending', sentBytes: 0, totalBytes: 20 * MB })
    expect(page.publish.running).toBe(true)

    await page.release()
    expect(page.publish.stage).toEqual({ kind: 'sending', sentBytes: 8 * MB, totalBytes: 20 * MB })
    await page.release()
    expect(page.publish.stage).toEqual({ kind: 'sending', sentBytes: 16 * MB, totalBytes: 20 * MB })
    // Nothing is public until the last byte is in.
    expect(fake.rows.get(uid)?.piece.status).toBe('receiving')
    await page.release()
    // Every slice goes to the audio's address.
    expect(fake.slices).toEqual([
      { uid, offset: 0, size: 8 * MB, of: 'audio' },
      { uid, offset: 8 * MB, size: 8 * MB, of: 'audio' },
      { uid, offset: 16 * MB, size: 4 * MB, of: 'audio' },
    ])

    expect(page.publish.stage).toEqual({
      kind: 'done',
      piece: {
        uid,
        kind: 'audio',
        status: 'published',
        title: 'Low tide',
        durationSec: 361.2,
        byteSize: 20 * MB,
        bytesReceived: 20 * MB,
        audioByteSize: null,
        audioBytesReceived: 0,
        publishedAt: '2026-10-07T06:40:00Z',
        publishedOn: '7 October 2026',
        address: addressOf(uid),
      },
    })
    expect(page.publish.running).toBe(false)
    // The list is read again: four of twenty, the new piece first.
    expect(fake.asked('list')).toBe(2)
    expect(page.publish.pieces.map((each) => each.uid)).toEqual([uid, 'earlier-0003', 'earlier-0002', 'earlier-0001'])
    expect(page.publish.used).toEqual({ pieces: 4, bytes: 50 * MB })
    expect(page.publish.place).toBe(PLACE_ADDRESS)
    expect(fake.asked('announce')).toBe(1)

    // Both covers are the one scene: the panel's at 1400 pixels, and a small one for the list.
    const { cover, coverSmall } = fake.announced[0]
    const audio = await received(fake, uid)
    expect(audio.equals(await bytesOf(rendered(20 * MB)))).toBe(true)
    expect(cover?.type).toBe('image/jpeg')
    expect(await cover?.text()).toBe('jpeg 1400 by 1400')
    expect(coverSmall?.type).toBe('image/jpeg')
    expect(await coverSmall?.text()).toBe('jpeg 320 by 320')
  })

  it('publishes the piece with no covers where the browser cannot draw one', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })

    await doing(() => page.publish.publish())
    expect(fake.announced).toHaveLength(1)
    expect(fake.announced[0].cover).toBeNull()
    expect(fake.announced[0].coverSmall).toBeNull()
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { uid: fake.announced[0].uid, status: 'published' } })
  })

  it('sends the text and the cover it had when Publish was pressed, whatever changes while the MP3 is written', async () => {
    const fake = fakeServer()
    let finish: (file: RenderedFile) => void = () => {}
    const page = await setup({
      fake,
      exported: wavOnly(),
      encoded: () => new Promise<RenderedFile>((resolve) => (finish = resolve)),
    })

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'encoding' })
    expect(page.publish.running).toBe(true)
    await doing(() => page.soundcloud.setText({ title: 'Changed while it was written', tags: ['late'] }))
    expect(fake.asked('announce')).toBe(0)

    await doing(() => finish(rendered(1 * MB)))
    expect(fake.announced).toHaveLength(1)
    expect(fake.announced[0]).toMatchObject(written(piece()))
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { title: 'Low tide' } })
  })

  it('starts no second publish when Publish is pressed again while one runs', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, exported: wavOnly(), encoded: rendered(10 * MB) })

    await doing(() => {
      void page.publish.publish()
      void page.publish.publish()
    })
    await doing(() => page.publish.publish())
    await page.release()
    await page.release()
    expect(page.publish.stage.kind).toBe('done')

    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(fake.asked('announce')).toBe(1)
    expect(fake.slices).toHaveLength(2)
  })

  it('asks before the page is left only while it writes the MP3 or sends', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    let finish: (file: RenderedFile) => void = () => {}
    const page = await setup({
      fake,
      exported: wavOnly(),
      encoded: () => new Promise<RenderedFile>((resolve) => (finish = resolve)),
    })
    expect(warnsOnLeaving()).toBe(false)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'encoding' })
    expect(page.publish.running).toBe(true)
    expect(warnsOnLeaving()).toBe(true)

    await doing(() => finish(rendered(1 * MB)))
    expect(page.publish.stage.kind).toBe('sending')
    expect(page.publish.running).toBe(true)
    expect(warnsOnLeaving()).toBe(true)

    await page.release()
    expect(page.publish.stage.kind).toBe('done')
    expect(page.publish.running).toBe(false)
    expect(warnsOnLeaving()).toBe(false)
  })

  it('says why the MP3 could not be written, and writes it on the next press', async () => {
    const fake = fakeServer()
    const answers: (() => Promise<RenderedFile>)[] = [
      () => Promise.reject(new Error('An export is running. Publish when it is done.')),
      () => Promise.resolve(rendered(1 * MB)),
    ]
    const page = await setup({ fake, exported: wavOnly(), encoded: () => answers.shift()!() })

    await doing(() => page.publish.publish())
    // Nothing is held, so there is nothing to carry on with: the sentence is the export's own.
    expect(page.publish.stage).toEqual({ kind: 'failed', error: 'An export is running. Publish when it is done.' })
    expect(page.publish.running).toBe(false)
    expect(warnsOnLeaving()).toBe(false)
    expect(page.publish.file).toBeNull()
    expect(page.publish.willEncode).toBe(true)
    expect(fake.asked('announce')).toBe(0)

    await doing(() => page.publish.publish())
    expect(page.writeMp3).toHaveBeenCalledTimes(2)
    expect(fake.announced).toHaveLength(1)
    expect(page.publish.stage.kind).toBe('done')
  })

  it('says to export the piece first while nothing is exported, and asks the server for nothing more', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: null })
    const exportFirst = 'Nothing is exported yet. Export the piece first: what is published is the exported file.'
    expect(page.publish.needs).toBe(exportFirst)
    expect(page.publish.file).toBeNull()
    // There is no WAV to write an MP3 from either.
    expect(page.publish.willEncode).toBe(false)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: exportFirst })
    expect(page.publish.running).toBe(false)
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.calls).toEqual(['list'])

    // Exported, the same press publishes.
    await page.export(withMp3(rendered(1 * MB)))
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('done')
  })
})

describe('a playable piece', () => {
  it('is the piece itself, put together at the press with nothing exported: its kind, one pass for its length, no wave', async () => {
    canvasThatDraws()
    const fake = fakeServer()
    const page = await setup({ fake, exported: null })
    // Audio until the other is chosen, and audio waits for an export.
    expect(page.publish.kind).toBe('audio')
    expect(page.publish.needs).toBe(EXPORT_FIRST)

    await page.as('playable')
    expect(page.publish.kind).toBe('playable')
    expect(page.publish.needs).toBeNull()
    expect(page.publish.willEncode).toBe(false)
    expect(page.pack).not.toHaveBeenCalled()

    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.announced).toHaveLength(1)
    expect(fake.announced[0]).toMatchObject({
      kind: 'playable',
      title: written(piece()).title,
      byteSize: 8192,
      audioByteSize: null,
      durationSec: PASS_SEC,
      wave: [],
    })
    // A playable piece with no audio beside it is one file, and goes where the one file of a piece always went.
    expect(fake.slices).toEqual([{ uid: fake.announced[0].uid, offset: 0, size: 8192, of: 'audio' }])
    expect(fake.announced[0].cover).not.toBeNull()
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { kind: 'playable', status: 'published' } })
    expect(page.publish.pieces.map((each) => each.kind)).toEqual(['playable'])
    const sent = await received(fake, fake.announced[0].uid)
    expect(sent.equals(Buffer.from(pieceFile(8192)))).toBe(true)
  })

  it('says it is putting the piece together while it does, and asks before the page is left', async () => {
    let done = (_bytes: Uint8Array) => {}
    const page = await setup({ packed: () => new Promise<Uint8Array>((resolve) => (done = resolve)) })
    await page.as('playable')

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'packing' })
    expect(page.publish.running).toBe(true)
    expect(warnsOnLeaving()).toBe(true)
    // The choice is held while a publish runs: it goes on as it was pressed.
    await page.as('audio')
    expect(page.publish.kind).toBe('playable')

    await doing(() => done(pieceFile(8192)))
    expect(page.publish.stage.kind).toBe('done')
    expect(warnsOnLeaving()).toBe(false)
  })

  it('goes up as the kind that was chosen at the press, and audio goes up as audio', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })
    await doing(() => page.publish.publish())
    await page.as('playable')
    await doing(() => page.publish.publish())

    expect(fake.announced.map((each) => each.kind)).toEqual(['audio', 'playable'])
    // Neither has audio beside it, and the one file of each goes to the audio's address.
    expect(fake.announced.map((each) => each.audioByteSize)).toEqual([null, null])
    expect(fake.slices.map((each) => each.of)).toEqual(['audio', 'audio'])
    expect(fake.announced[1].uid).not.toBe(fake.announced[0].uid)
    expect(page.publish.pieces.map((each) => each.kind)).toEqual(['playable', 'audio'])
  })

  it('says why the piece could not be put together, and announces nothing', async () => {
    const fake = fakeServer()
    const why = 'The piece’s file carries the audio of its sounds, and “Rain” has none here.'
    const page = await setup({ fake, packed: () => Promise.reject(new Error(why)) })
    await page.as('playable')

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: why })
    expect(fake.asked('announce')).toBe(0)
  })

  it('stops on a file larger than a piece may be, says so under Publish, and looks again once the piece is changed', async () => {
    const fake = fakeServer()
    fake.state.limits = { ...LIMITS, pieceBytes: 1 * MB }
    const page = await setup({ fake, packed: pieceFile(2 * MB), exported: withMp3(rendered(MB / 2)) })
    await page.as('playable')
    // Its size is not known until it is put together: nothing stands in the way of the press.
    expect(page.publish.needs).toBeNull()

    await doing(() => page.publish.publish())
    // Nothing failed and nothing was sent: the line under Publish says why.
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    expect(fake.asked('announce')).toBe(0)
    expect(page.publish.needs).toBe(
      `As a playable piece this is 2 MB, with the audio of its recordings and sounds, and a piece on ${PLACE.name} is 1 MB at most. Publish it as audio, or take recordings out of the piece.`,
    )
    // As audio the same piece is its export's MP3, which fits.
    await page.as('audio')
    expect(page.publish.needs).toBeNull()

    // Chosen again, it is put together again: the file that was held went with the choice.
    await page.as('playable')
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(2)
    expect(page.publish.needs).toMatch(/^As a playable piece this is 2 MB/)

    // A recording is taken out: the piece is another, and nothing is said of the file of the one before.
    await page.edit()
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(3)
    expect(fake.asked('announce')).toBe(0)
  })

  it('stops on a file larger than the room the account has left, until a piece is taken down', async () => {
    const fake = fakeServer({ published: 1, pieceBytes: 249 * MB })
    const page = await setup({ fake, packed: pieceFile(2 * MB) })
    await page.as('playable')

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    expect(page.publish.needs).toBe(
      `As a playable piece this is 2 MB, with the audio of its recordings and sounds, and this account has 1 MB left of its 250 MB on ${PLACE.name}. Take a piece down to make room.`,
    )

    await doing(() => page.publish.unpublish(page.publish.pieces[0].uid))
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    // The file that was put together is the one that goes up.
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(page.publish.stage.kind).toBe('done')
  })

  it('carries on with the same file after a transfer stopped, while the piece is as it was', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, packed: pieceFile(20 * MB) })
    await page.as('playable')
    await doing(() => page.publish.publish())
    await page.release()
    fake.state.down = true
    fake.state.holding = false
    await page.release()
    fake.state.down = false
    expect(page.publish.stage).toEqual({
      kind: 'failed',
      error: 'The server could not be reached. Press Publish to carry on.',
    })

    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(fake.asked('announce')).toBe(1)
    expect(fake.slices[5].offset).toBe(8 * MB)
    expect(page.publish.stage.kind).toBe('done')
    const sent = await received(fake, fake.announced[0].uid)
    expect(sent.equals(Buffer.from(pieceFile(20 * MB)))).toBe(true)
  })

  it('puts the piece together again when it was changed since the transfer stopped: what goes up is the piece as it stands', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, packed: pieceFile(20 * MB) })
    await page.as('playable')
    await doing(() => page.publish.publish())
    await page.release()
    fake.state.down = true
    fake.state.holding = false
    await page.release()
    fake.state.down = false

    await page.edit()
    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(2)
    // Another piece to the server: the unfinished one made way for it.
    expect(fake.announced).toHaveLength(2)
    expect(fake.announced[1].uid).not.toBe(fake.announced[0].uid)
    expect(page.publish.stage.kind).toBe('done')
    expect(page.publish.pieces).toHaveLength(1)
  })

  it('does not take the file of a piece that left for the piece that took its place, though their edit marks are the same', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    let size = 20 * MB
    const page = await setup({ fake, packed: async () => pieceFile(size) })
    await page.as('playable')
    await doing(() => page.publish.publish())
    await page.release()
    fake.state.down = true
    fake.state.holding = false
    await page.release()
    fake.state.down = false
    expect(page.publish.stage.kind).toBe('failed')

    // Another piece is opened: no edit has been made to it, as none had been to the one before.
    size = 3 * MB
    await page.another()
    await page.change(piece({ sessionName: 'High tide' }))
    await doing(() => page.publish.publish())
    // It is put together for itself, and what goes up under its title is its own file.
    expect(page.pack).toHaveBeenCalledTimes(2)
    expect(fake.announced).toHaveLength(2)
    expect(fake.announced[1].byteSize).toBe(3 * MB)
    expect(page.publish.stage.kind).toBe('done')
    const sent = await received(fake, fake.announced[1].uid)
    expect(sent.equals(Buffer.from(pieceFile(3 * MB)))).toBe(true)
  })

  it('says nothing of the size of a piece that left, once another has taken the field', async () => {
    const fake = fakeServer()
    fake.state.limits = { ...LIMITS, pieceBytes: 1 * MB }
    let size = 2 * MB
    const page = await setup({ fake, packed: async () => pieceFile(size) })
    await page.as('playable')
    await doing(() => page.publish.publish())
    expect(page.publish.needs).toMatch(/^As a playable piece this is 2 MB/)

    size = MB / 2
    await page.another()
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(2)
    expect(page.publish.stage.kind).toBe('done')
    expect(fake.announced[0].byteSize).toBe(MB / 2)
  })

  it('sends nothing when another piece takes the field while the one pressed for is put together', async () => {
    const fake = fakeServer()
    let finish: (bytes: Uint8Array) => void = () => {}
    const page = await setup({ fake, packed: () => new Promise<Uint8Array>((resolve) => (finish = resolve)) })
    await page.as('playable')
    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'packing' })

    // The text and the cover of the press are the piece's that is leaving.
    await page.another()
    await doing(() => finish(pieceFile(8192)))
    expect(page.publish.stage).toEqual({ kind: 'failed', error: LEFT_BEFORE_PACKING })
    expect(fake.asked('announce')).toBe(0)
    expect(page.publish.running).toBe(false)

    // The next press is for the piece that is there, and puts that one together.
    await doing(() => page.publish.publish())
    await doing(() => finish(pieceFile(8192)))
    expect(page.pack).toHaveBeenCalledTimes(2)
    expect(page.publish.stage.kind).toBe('done')
    expect(fake.announced).toHaveLength(1)
  })

  it('takes back what was asked or said of the other kind’s file when the kind is changed', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: withMp3(rendered(3 * MB, 1.26)) })
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('clipped')

    // The question was about the MP3. A playable piece is not that file.
    await page.as('playable')
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    await doing(() => page.publish.publish({ allowClipping: true }))
    expect(fake.announced.map((each) => each.kind)).toEqual(['playable'])

    // Back on audio the file is looked at again, and asked about again.
    await page.as('audio')
    expect(page.publish.stage.kind).toBe('done')
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('clipped')
  })
})

describe('a piece published as both', () => {
  /** What the limits say of a piece that is too large as the two files together. */
  const AS_BOTH = 'the piece with the audio of its recordings and sounds and the exported MP3 beside it'

  /**
   * A publish as both, of a piece's own file of 20 MB and an exported MP3 of 10 MB, that stopped
   * after so many slices had landed because the server could not be reached. The piece's file
   * goes in slices of 8, 8 and 4 MB, and the MP3 after it in slices of 8 and 2.
   */
  async function stopped(landed: number, options: Setup = {}) {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ packed: pieceFile(20 * MB), exported: withMp3(rendered(10 * MB)), ...options, fake })
    await page.as('both')
    await doing(() => page.publish.publish())
    for (let slice = 0; slice < landed; slice += 1) await page.release()
    fake.state.down = true
    fake.state.holding = false
    await page.release()
    fake.state.down = false
    return { fake, page }
  }

  it('waits for the export as audio does: with nothing exported a press puts nothing together and sends nothing', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: null })
    await page.as('both')
    expect(page.publish.kind).toBe('both')
    // It is said before the press, as it is for audio.
    expect(page.publish.needs).toBe(EXPORT_FIRST)
    expect(page.publish.file).toBeNull()
    // There is no WAV to write an MP3 from either.
    expect(page.publish.willEncode).toBe(false)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: EXPORT_FIRST })
    expect(page.publish.running).toBe(false)
    expect(page.pack).not.toHaveBeenCalled()
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.calls).toEqual(['list'])

    // Exported, the same press publishes the two as one piece.
    await page.export(withMp3(rendered(1 * MB)))
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(page.publish.stage.kind).toBe('done')
    expect(fake.announced).toHaveLength(1)
  })

  it('announces one playable piece with the MP3’s size beside its own, sends the piece’s file and then the MP3, and ends on the address', async () => {
    canvasThatDraws()
    const fake = fakeServer({ published: 3 })
    fake.state.holding = true
    const page = await setup({ fake, packed: pieceFile(12 * MB), exported: withMp3(rendered(10 * MB)) })
    await page.as('both')
    expect(page.publish.kind).toBe('both')
    // The export has its MP3, and the size of the two together is not known until the piece is put together.
    expect(page.publish.willEncode).toBe(false)
    expect(page.publish.needs).toBeNull()
    expect(page.pack).not.toHaveBeenCalled()

    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(1)
    // What goes beside the piece is the export's MP3 as it is: nothing is written for the publish.
    expect(page.writeMp3).not.toHaveBeenCalled()
    // One piece to the server: a playable one, as long as its recording, with the recording's wave.
    expect(fake.asked('announce')).toBe(1)
    expect(fake.announced).toHaveLength(1)
    expect(fake.announced[0]).toMatchObject({
      ...written(piece()),
      kind: 'playable',
      byteSize: 12 * MB,
      audioByteSize: 10 * MB,
      durationSec: 361.2,
      wave: WAVE,
    })
    const { uid, cover, coverSmall } = fake.announced[0]
    expect(uid).toMatch(/^[A-Za-z0-9_-]{8,64}$/)
    // The two files are counted together from the first byte to the last.
    expect(page.publish.stage).toEqual({ kind: 'sending', sentBytes: 0, totalBytes: 22 * MB })
    expect(page.publish.running).toBe(true)
    expect(warnsOnLeaving()).toBe(true)

    await page.release()
    expect(page.publish.stage).toEqual({ kind: 'sending', sentBytes: 8 * MB, totalBytes: 22 * MB })
    await page.release()
    // The piece's own file is whole, and nothing is public: its audio is still to come.
    expect(page.publish.stage).toEqual({ kind: 'sending', sentBytes: 12 * MB, totalBytes: 22 * MB })
    expect(fake.rows.get(uid)?.piece).toMatchObject({ status: 'receiving', bytesReceived: 12 * MB, audioBytesReceived: 0 })
    await page.release()
    expect(page.publish.stage).toEqual({ kind: 'sending', sentBytes: 20 * MB, totalBytes: 22 * MB })
    expect(fake.rows.get(uid)?.piece.status).toBe('receiving')
    await page.release()
    expect(fake.slices).toEqual([
      { uid, offset: 0, size: 8 * MB, of: 'piece' },
      { uid, offset: 8 * MB, size: 4 * MB, of: 'piece' },
      { uid, offset: 0, size: 8 * MB, of: 'audio' },
      { uid, offset: 8 * MB, size: 2 * MB, of: 'audio' },
    ])

    expect(page.publish.stage).toEqual({
      kind: 'done',
      piece: {
        uid,
        kind: 'playable',
        status: 'published',
        title: 'Low tide',
        durationSec: 361.2,
        byteSize: 12 * MB,
        bytesReceived: 12 * MB,
        audioByteSize: 10 * MB,
        audioBytesReceived: 10 * MB,
        publishedAt: '2026-10-07T06:40:00Z',
        publishedOn: '7 October 2026',
        address: addressOf(uid),
      },
    })
    expect(page.publish.running).toBe(false)
    expect(warnsOnLeaving()).toBe(false)
    // The list is read again: one more piece, the new one first, and the two files in what is used.
    expect(fake.asked('list')).toBe(2)
    expect(fake.asked('announce')).toBe(1)
    expect(page.publish.pieces.map((each) => each.uid)).toEqual([uid, 'earlier-0003', 'earlier-0002', 'earlier-0001'])
    expect(page.publish.pieces[0]).toMatchObject({ kind: 'playable', audioByteSize: 10 * MB })
    expect(page.publish.used).toEqual({ pieces: 4, bytes: 52 * MB })
    // The export is still the page's, and the choice is as it was.
    expect(page.publish.file?.blob.size).toBe(10 * MB)
    expect(page.publish.kind).toBe('both')

    // Each address has its own file, whole and in order, and the covers are the piece's two.
    const own = await received(fake, uid, 'piece')
    expect(own.equals(Buffer.from(pieceFile(12 * MB)))).toBe(true)
    const audio = await received(fake, uid, 'audio')
    expect(audio.equals(await bytesOf(rendered(10 * MB)))).toBe(true)
    expect(await cover?.text()).toBe('jpeg 1400 by 1400')
    expect(await coverSmall?.text()).toBe('jpeg 320 by 320')
  })

  it('puts the piece together, then writes the MP3 from a WAV that is all the export has, then sends the two', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    let together: (bytes: Uint8Array) => void = () => {}
    let finish: (file: RenderedFile) => void = () => {}
    const page = await setup({
      fake,
      exported: wavOnly(64),
      packed: () => new Promise<Uint8Array>((resolve) => (together = resolve)),
      encoded: () => new Promise<RenderedFile>((resolve) => (finish = resolve)),
    })
    await page.as('both')
    expect(page.publish.file).toBeNull()
    // A WAV alone is something to publish as both: the press writes the MP3.
    expect(page.publish.willEncode).toBe(true)
    expect(page.publish.needs).toBeNull()

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'packing' })
    expect(page.publish.running).toBe(true)
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(page.writeMp3).not.toHaveBeenCalled()

    await doing(() => together(pieceFile(8192)))
    expect(page.publish.stage).toEqual({ kind: 'encoding' })
    expect(page.publish.running).toBe(true)
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(fake.asked('announce')).toBe(0)

    const mp3 = { ...rendered(2 * MB), durationSec: 64, wave: [...WAVE].reverse() }
    await doing(() => finish(mp3))
    expect(page.publish.stage).toEqual({ kind: 'sending', sentBytes: 0, totalBytes: 8192 + 2 * MB })
    // The piece is announced with what was measured of the written MP3.
    expect(fake.announced).toHaveLength(1)
    expect(fake.announced[0]).toMatchObject({
      kind: 'playable',
      byteSize: 8192,
      audioByteSize: 2 * MB,
      durationSec: 64,
      wave: [...WAVE].reverse(),
    })

    await page.release()
    expect(page.publish.stage).toEqual({ kind: 'sending', sentBytes: 8192, totalBytes: 8192 + 2 * MB })
    await page.release()
    expect(page.publish.stage.kind).toBe('done')
    expect(page.publish.running).toBe(false)
    const { uid } = fake.announced[0]
    expect(fake.slices).toEqual([
      { uid, offset: 0, size: 8192, of: 'piece' },
      { uid, offset: 0, size: 2 * MB, of: 'audio' },
    ])
    // The export has the MP3 from now on: the next press writes none.
    expect(page.publish.file?.blob).toBe(mp3.blob)
    expect(page.publish.willEncode).toBe(false)
    const audio = await received(fake, uid)
    expect(audio.equals(await bytesOf(mp3))).toBe(true)
  })

  it('stops on an MP3 that clips once the piece is put together, before anything is announced, and Publish anyway sends the two without putting it together again', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: withMp3(rendered(3 * MB, 1.26)) })
    await page.as('both')

    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(page.publish.stage).toEqual({ kind: 'clipped', overDb: expect.closeTo(2.0, 1) as number })
    expect(page.publish.running).toBe(false)
    expect(fake.asked('announce')).toBe(0)
    expect(fake.asked('slice')).toBe(0)

    await doing(() => page.publish.publish({ allowClipping: true }))
    // The piece is as it was: the file that was put together for the first press is the one that goes.
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(fake.announced).toHaveLength(1)
    expect(fake.announced[0]).toMatchObject({ kind: 'playable', byteSize: 8192, audioByteSize: 3 * MB })
    expect(page.publish.stage.kind).toBe('done')
    const { uid } = fake.announced[0]
    const own = await received(fake, uid, 'piece')
    expect(own.equals(Buffer.from(pieceFile(8192)))).toBe(true)
    const audio = await received(fake, uid, 'audio')
    expect(audio.equals(await bytesOf(rendered(3 * MB)))).toBe(true)
  })

  it('is put together again by a plain press on an MP3 that clips, and stops on it again', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: withMp3(rendered(1 * MB, 1.26)) })
    await page.as('both')
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('clipped')

    // The same export clips as it did: a plain press is not Publish anyway.
    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(2)
    expect(page.publish.stage.kind).toBe('clipped')
    expect(fake.asked('announce')).toBe(0)

    // Exported again with the master lower, the two go up.
    await page.export(withMp3(rendered(2 * MB, 0.5)))
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    await doing(() => page.publish.publish())
    expect(fake.announced.map((each) => each.audioByteSize)).toEqual([2 * MB])
    expect(page.publish.stage.kind).toBe('done')
  })

  it('puts a piece that was changed since the question together again at Publish anyway, and sends it without asking twice: the same MP3 was allowed', async () => {
    const fake = fakeServer()
    let size = 8192
    const page = await setup({ fake, exported: withMp3(rendered(3 * MB, 1.26)), packed: async () => pieceFile(size) })
    await page.as('both')
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('clipped')

    // A stroke is moved while the question stands. The export, and so the MP3, is the one it was.
    size = 16384
    await page.edit()
    expect(page.publish.stage.kind).toBe('clipped')

    await doing(() => page.publish.publish({ allowClipping: true }))
    // What goes up is the piece as it stands, beside the MP3 that was allowed.
    expect(page.pack).toHaveBeenCalledTimes(2)
    expect(fake.announced).toHaveLength(1)
    expect(fake.announced[0]).toMatchObject({ kind: 'playable', byteSize: 16384, audioByteSize: 3 * MB })
    expect(page.publish.stage.kind).toBe('done')
    const own = await received(fake, fake.announced[0].uid, 'piece')
    expect(own.equals(Buffer.from(pieceFile(16384)))).toBe(true)
  })

  it('takes back what was asked of the MP3 when Audio is chosen, and asks it of that publish anew', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: withMp3(rendered(3 * MB, 1.26)) })
    await page.as('both')
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('clipped')

    await page.as('audio')
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    // Publish anyway was said of the piece as both: as audio the same file is asked about once more.
    await doing(() => page.publish.publish({ allowClipping: true }))
    expect(page.publish.stage.kind).toBe('clipped')
    expect(fake.asked('announce')).toBe(0)
    await doing(() => page.publish.publish({ allowClipping: true }))
    expect(fake.announced.map((each) => [each.kind, each.audioByteSize])).toEqual([['audio', null]])
    expect(page.publish.stage.kind).toBe('done')
  })

  it('stops on two files that are larger together than a piece may be, though each alone is not, and says so under Publish', async () => {
    const fake = fakeServer()
    fake.state.limits = { ...LIMITS, pieceBytes: 3 * MB }
    const page = await setup({ fake, packed: pieceFile(2 * MB), exported: withMp3(rendered(2 * MB)) })
    await page.as('both')
    // The size of the two is not known until the piece is put together: nothing stands in the way of the press.
    expect(page.publish.needs).toBeNull()

    await doing(() => page.publish.publish())
    // Nothing failed and nothing was sent: the stage is as it was, and the line under Publish says why.
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    expect(page.publish.running).toBe(false)
    expect(fake.asked('announce')).toBe(0)
    expect(fake.asked('slice')).toBe(0)
    expect(page.publish.needs).toBe(
      `As both this is 4 MB, ${AS_BOTH}, and a piece on ${PLACE.name} is 3 MB at most. Publish it as audio, or take recordings out of the piece.`,
    )

    // As audio the piece is its export's MP3, which fits by itself.
    await page.as('audio')
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('done')
    // And as playable it is its own file, which fits by itself too.
    await page.as('playable')
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('done')
    expect(fake.announced.map((each) => [each.kind, each.byteSize, each.audioByteSize])).toEqual([
      ['audio', 2 * MB, null],
      ['playable', 2 * MB, null],
    ])

    // Chosen again, the two are looked at again, and are as large together as they were.
    await page.as('both')
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    expect(page.publish.needs).toMatch(/^As both this is 4 MB/)
    expect(fake.announced).toHaveLength(2)
  })

  it('stops on two files that are larger together than the room the account has left, until a piece is taken down', async () => {
    const fake = fakeServer({ published: 1, pieceBytes: 247 * MB })
    const page = await setup({ fake, packed: pieceFile(2 * MB), exported: withMp3(rendered(2 * MB)) })
    await page.as('both')

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    expect(fake.asked('announce')).toBe(0)
    expect(page.publish.needs).toBe(
      `As both this is 4 MB, ${AS_BOTH}, and this account has 3 MB left of its 250 MB on ${PLACE.name}. Take a piece down to make room.`,
    )

    await doing(() => page.publish.unpublish(page.publish.pieces[0].uid))
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    // The file that was put together is the one that goes up.
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(page.publish.stage.kind).toBe('done')
    expect(page.publish.used).toEqual({ pieces: 1, bytes: 4 * MB })
  })

  it('refuses an exported MP3 that is too large for a piece by itself before the piece is put together, in the words audio has for it', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, packed: pieceFile(2 * MB), exported: withMp3(rendered(61 * MB)) })
    await page.as('both')
    const tooLarge = `ambient-town-2026-10-07-0636.mp3 is 61 MB, and a piece on ${PLACE.name} is 60 MB at most. Export the piece with fewer passes and publish that.`
    // The MP3 has its size already, and no piece's own file can make the two smaller: it is said before the press.
    expect(page.publish.needs).toBe(tooLarge)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: tooLarge })
    expect(page.pack).not.toHaveBeenCalled()
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.asked('announce')).toBe(0)
    expect(fake.asked('slice')).toBe(0)

    // It is the sentence audio has for the same file, and as playable alone the piece waits for no MP3.
    await page.as('audio')
    expect(page.publish.needs).toBe(tooLarge)
    await page.as('playable')
    expect(page.publish.needs).toBeNull()
    expect(page.pack).not.toHaveBeenCalled()
  })

  it('refuses an export too long for its MP3 to fit in a piece before the piece is put together or the MP3 is written', async () => {
    // A WAV of 41 minutes: 2,460 s at the MP3's 40,000 bytes a second is 98,400,000 bytes.
    const fake = fakeServer()
    const page = await setup({ fake, packed: pieceFile(2 * MB), exported: wavOnly(41 * 60) })
    await page.as('both')
    const tooLong = `At 41:00 the MP3 would be about 94 MB, and a piece on ${PLACE.name} is 60 MB at most. Export the piece with fewer passes and publish that.`
    expect(page.publish.needs).toBe(tooLong)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: tooLong })
    expect(page.pack).not.toHaveBeenCalled()
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.asked('announce')).toBe(0)

    // A shorter export may fit with the piece: nothing is said until the two are there to be counted.
    await page.export(wavOnly(64))
    expect(page.publish.needs).toBeNull()
  })

  it('refuses an MP3 larger than the room the account has left before the piece is put together, until a piece is taken down', async () => {
    // Four pieces of 60 MB leave 10 MB of the 250.
    const fake = fakeServer({ published: 4, pieceBytes: 60 * MB })
    const page = await setup({ fake, packed: pieceFile(2 * MB), exported: withMp3(rendered(12 * MB)) })
    await page.as('both')
    const noRoom = `ambient-town-2026-10-07-0636.mp3 is 12 MB, and this account has 10 MB left of its 250 MB on ${PLACE.name}. Take a piece down to make room.`
    expect(page.publish.needs).toBe(noRoom)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: noRoom })
    expect(page.pack).not.toHaveBeenCalled()
    expect(fake.asked('announce')).toBe(0)

    // An MP3 still to be written is counted by the export's length: 320 s gives 12,800,000 bytes, which is 12.2 MB.
    await page.export(wavOnly(320))
    const noRoomYet = `At 5:20 the MP3 would be about 12 MB, and this account has 10 MB left of its 250 MB on ${PLACE.name}. Take a piece down to make room.`
    expect(page.publish.needs).toBe(noRoomYet)
    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: noRoomYet })
    expect(page.pack).not.toHaveBeenCalled()
    expect(page.writeMp3).not.toHaveBeenCalled()

    // With a piece taken down the MP3 fits by itself, and the two fit together.
    await page.export(withMp3(rendered(12 * MB)))
    await doing(() => page.publish.unpublish('earlier-0001'))
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(page.publish.stage.kind).toBe('done')
    expect(fake.announced.map((each) => [each.kind, each.byteSize, each.audioByteSize])).toEqual([['playable', 2 * MB, 12 * MB]])
    expect(page.publish.used).toEqual({ pieces: 4, bytes: 194 * MB })
  })

  it('puts the piece together when the MP3 fits in a piece by itself to the last byte, and then holds the two to the limit together', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, packed: pieceFile(2 * MB), exported: withMp3(rendered(60 * MB)) })
    await page.as('both')
    // The MP3 is as large as a piece may be and no larger: by itself it is not refused.
    expect(page.publish.needs).toBeNull()

    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    expect(fake.asked('announce')).toBe(0)
    expect(fake.asked('slice')).toBe(0)
    expect(page.publish.needs).toBe(
      `As both this is 62 MB, ${AS_BOTH}, and a piece on ${PLACE.name} is 60 MB at most. Publish it as audio, or take recordings out of the piece.`,
    )

    // As audio the MP3 goes alone, and fits.
    await page.as('audio')
    expect(page.publish.needs).toBeNull()
  })

  it('says nothing more of the size of the two once the piece is changed, or exported again', async () => {
    const fake = fakeServer()
    fake.state.limits = { ...LIMITS, pieceBytes: 3 * MB }
    let size = 2 * MB
    const page = await setup({ fake, packed: async () => pieceFile(size), exported: withMp3(rendered(2 * MB)) })
    await page.as('both')
    await doing(() => page.publish.publish())
    expect(page.publish.needs).toMatch(/^As both this is 4 MB/)

    // A shorter export: the MP3 that was counted is not the one a press would send.
    await page.export(withMp3(rendered(1.5 * MB)))
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(2)
    expect(page.publish.needs).toMatch(/^As both this is 3\.5 MB/)

    // A recording is taken out: the piece is another, and nothing is said of the file of the one before.
    size = 1 * MB
    await page.edit()
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(3)
    expect(page.publish.stage.kind).toBe('done')
    expect(fake.announced.map((each) => [each.byteSize, each.audioByteSize])).toEqual([[1 * MB, 1.5 * MB]])
  })

  it('carries on from the bytes the server holds of the piece’s file when it was cut off there, and sends the MP3 after', async () => {
    const { fake, page } = await stopped(1)
    expect(page.publish.stage).toEqual({
      kind: 'failed',
      error: 'The server could not be reached. Press Publish to carry on.',
    })
    expect(page.publish.running).toBe(false)
    const { uid } = fake.announced[0]
    // Tried at 8, 4, 2 and 1 MB before giving up, each time at the piece's own address.
    expect(fake.slices.slice(1)).toEqual(
      [8 * MB, 4 * MB, 2 * MB, 1 * MB].map((size) => ({ uid, offset: 8 * MB, size, of: 'piece' })),
    )
    expect(fake.rows.get(uid)?.piece).toMatchObject({ bytesReceived: 8 * MB, audioBytesReceived: 0 })
    const tried = fake.slices.length

    fake.state.holding = true
    await doing(() => page.publish.publish())
    // The press starts where the two stand, counted together.
    expect(page.publish.stage).toEqual({ kind: 'sending', sentBytes: 8 * MB, totalBytes: 30 * MB })
    fake.state.holding = false
    await page.release()

    // Neither is put together or announced again.
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(fake.asked('announce')).toBe(1)
    // The slices stay the size the line took: the rest of the piece's file, and then all of the MP3.
    const after = fake.slices.slice(tried)
    expect(after[0]).toEqual({ uid, offset: 8 * MB, size: 1 * MB, of: 'piece' })
    expect(after.map((each) => each.of)).toEqual([...Array<SliceOf>(12).fill('piece'), ...Array<SliceOf>(10).fill('audio')])
    expect(after[12]).toEqual({ uid, offset: 0, size: 1 * MB, of: 'audio' })
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { uid, status: 'published' } })
    const own = await received(fake, uid, 'piece')
    expect(own.equals(Buffer.from(pieceFile(20 * MB)))).toBe(true)
    const audio = await received(fake, uid, 'audio')
    expect(audio.equals(await bytesOf(rendered(10 * MB)))).toBe(true)
  })

  it('does not send the piece’s file again when it was cut off while the MP3 was on its way: the MP3 carries on', async () => {
    // The three slices of the piece's file landed, and the first of the MP3.
    const { fake, page } = await stopped(4)
    expect(page.publish.stage).toEqual({
      kind: 'failed',
      error: 'The server could not be reached. Press Publish to carry on.',
    })
    const { uid } = fake.announced[0]
    expect(fake.rows.get(uid)?.piece).toMatchObject({ status: 'receiving', bytesReceived: 20 * MB, audioBytesReceived: 8 * MB })
    const tried = fake.slices.length

    fake.state.holding = true
    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'sending', sentBytes: 28 * MB, totalBytes: 30 * MB })
    fake.state.holding = false
    await page.release()

    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(fake.asked('announce')).toBe(1)
    expect(fake.slices.slice(tried)).toEqual([
      { uid, offset: 8 * MB, size: 1 * MB, of: 'audio' },
      { uid, offset: 9 * MB, size: 1 * MB, of: 'audio' },
    ])
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { uid, status: 'published' } })
    const own = await received(fake, uid, 'piece')
    expect(own.equals(Buffer.from(pieceFile(20 * MB)))).toBe(true)
    const audio = await received(fake, uid, 'audio')
    expect(audio.equals(await bytesOf(rendered(10 * MB)))).toBe(true)
  })

  it('asks the server how much it holds of each file after a slice was refused outright, and carries on from both counts', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, packed: pieceFile(20 * MB), exported: withMp3(rendered(10 * MB)) })
    await page.as('both')
    await doing(() => page.publish.publish())
    for (let slice = 0; slice < 4; slice += 1) await page.release()
    const { uid } = fake.announced[0]

    // The last slice of the MP3 is refused, and the piece stays on the server as it is.
    fake.state.refusesSlice = true
    fake.state.holding = false
    await page.release()
    expect(page.publish.stage).toEqual({ kind: 'failed', error: NO_LENGTH })
    expect(fake.rows.get(uid)?.piece).toMatchObject({ status: 'receiving', bytesReceived: 20 * MB, audioBytesReceived: 8 * MB })
    const tried = fake.slices.length

    await doing(() => page.publish.publish())
    // The same piece is asked for again, and answered with what the server has of its two files.
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(fake.asked('announce')).toBe(2)
    expect(fake.announced).toHaveLength(1)
    // Nothing more of the piece's own file is sent, and the MP3 goes on from its ninth megabyte.
    expect(fake.slices.slice(tried)).toEqual([{ uid, offset: 8 * MB, size: 2 * MB, of: 'audio' }])
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { uid, status: 'published' } })
    const own = await received(fake, uid, 'piece')
    expect(own.equals(Buffer.from(pieceFile(20 * MB)))).toBe(true)
    const audio = await received(fake, uid, 'audio')
    expect(audio.equals(await bytesOf(rendered(10 * MB)))).toBe(true)
  })

  it('carries on from the count the server gives of the file a slice was of, when one of either lands at the wrong offset', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, packed: pieceFile(20 * MB), exported: withMp3(rendered(10 * MB)) })
    await page.as('both')
    await doing(() => page.publish.publish())
    await page.release()
    const { uid } = fake.announced[0]
    const row = fake.rows.get(uid)!

    // The server kept only half of the first slice of the piece's file.
    row.file = [row.file[0].slice(0, 4 * MB)]
    row.piece.bytesReceived = 4 * MB
    await page.release()
    await page.release()
    await page.release()
    expect(row.piece).toMatchObject({ bytesReceived: 20 * MB, audioBytesReceived: 0 })
    await page.release()

    // And 3 MB of the first slice of the MP3: its count is its own, not the piece's file's.
    row.audio = [row.audio[0].slice(0, 3 * MB)]
    row.piece.audioBytesReceived = 3 * MB
    fake.state.holding = false
    await page.release()
    expect(fake.slices).toEqual([
      { uid, offset: 0, size: 8 * MB, of: 'piece' },
      { uid, offset: 8 * MB, size: 8 * MB, of: 'piece' },
      { uid, offset: 4 * MB, size: 8 * MB, of: 'piece' },
      { uid, offset: 12 * MB, size: 8 * MB, of: 'piece' },
      { uid, offset: 0, size: 8 * MB, of: 'audio' },
      { uid, offset: 8 * MB, size: 2 * MB, of: 'audio' },
      { uid, offset: 3 * MB, size: 7 * MB, of: 'audio' },
    ])
    expect(page.publish.stage.kind).toBe('done')
    const own = await received(fake, uid, 'piece')
    expect(own.equals(Buffer.from(pieceFile(20 * MB)))).toBe(true)
    const audio = await received(fake, uid, 'audio')
    expect(audio.equals(await bytesOf(rendered(10 * MB)))).toBe(true)
  })

  it('announces the same uid and sends both files from their first byte when the piece is gone from the server', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, packed: pieceFile(12 * MB), exported: withMp3(rendered(2 * MB)) })
    await page.as('both')
    await doing(() => page.publish.publish())
    await page.release()
    await page.release()
    const { uid } = fake.announced[0]

    // Another publish of the account took its place while the MP3 was on its way.
    fake.remove(uid)
    fake.state.holding = false
    await page.release()
    expect(page.publish.stage).toEqual({ kind: 'failed', error: GONE })

    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(fake.announced.map((each) => each.uid)).toEqual([uid, uid])
    expect(fake.slices).toEqual([
      { uid, offset: 0, size: 8 * MB, of: 'piece' },
      { uid, offset: 8 * MB, size: 4 * MB, of: 'piece' },
      { uid, offset: 0, size: 2 * MB, of: 'audio' },
      { uid, offset: 0, size: 8 * MB, of: 'piece' },
      { uid, offset: 8 * MB, size: 4 * MB, of: 'piece' },
      { uid, offset: 0, size: 2 * MB, of: 'audio' },
    ])
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { uid, status: 'published' } })
  })

  it('puts the piece together again when it was changed since the transfer stopped, and announces it as a new piece', async () => {
    let size = 20 * MB
    const { fake, page } = await stopped(1, { packed: async () => pieceFile(size) })
    expect(page.publish.stage.kind).toBe('failed')
    const tried = fake.slices.length

    size = 3 * MB
    await page.edit()
    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(2)
    // The export is the one it was: its MP3 is not written or measured again.
    expect(page.writeMp3).not.toHaveBeenCalled()
    // Another piece to the server, of the piece as it stands: the unfinished one made way for it.
    expect(fake.announced).toHaveLength(2)
    expect(fake.announced[1]).toMatchObject({ kind: 'playable', byteSize: 3 * MB, audioByteSize: 10 * MB })
    const [before, { uid }] = fake.announced
    expect(uid).not.toBe(before.uid)
    expect(fake.rows.has(before.uid)).toBe(false)
    // Both files go from their first byte.
    expect(fake.slices.slice(tried)).toEqual([
      { uid, offset: 0, size: 3 * MB, of: 'piece' },
      { uid, offset: 0, size: 8 * MB, of: 'audio' },
      { uid, offset: 8 * MB, size: 2 * MB, of: 'audio' },
    ])
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { uid } })
    expect(page.publish.pieces).toHaveLength(1)
    const own = await received(fake, uid, 'piece')
    expect(own.equals(Buffer.from(pieceFile(3 * MB)))).toBe(true)
  })

  it('lets what was held go when the piece is exported again after the transfer stopped: the piece is put together again and goes with that export’s MP3, as a new piece', async () => {
    // Cut off while the MP3 was on its way: the piece's own file was whole on the server.
    const { fake, page } = await stopped(4)
    const tried = fake.slices.length
    await page.export(withMp3({ ...rendered(2 * MB), name: 'ambient-town-2026-10-07-0931.mp3' }))
    expect(page.publish.needs).toBeNull()

    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(2)
    expect(fake.announced.map((each) => [each.byteSize, each.audioByteSize])).toEqual([
      [20 * MB, 10 * MB],
      [20 * MB, 2 * MB],
    ])
    const [before, { uid }] = fake.announced
    expect(uid).not.toBe(before.uid)
    expect(fake.rows.has(before.uid)).toBe(false)
    // The file the server had whole was the other piece's: this one's is sent from its first byte.
    expect(fake.slices.slice(tried)).toEqual([
      { uid, offset: 0, size: 8 * MB, of: 'piece' },
      { uid, offset: 8 * MB, size: 8 * MB, of: 'piece' },
      { uid, offset: 16 * MB, size: 4 * MB, of: 'piece' },
      { uid, offset: 0, size: 2 * MB, of: 'audio' },
    ])
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { uid } })
    const audio = await received(fake, uid, 'audio')
    expect(audio.equals(await bytesOf(rendered(2 * MB)))).toBe(true)
  })

  it('carries on when the page hands the same export over anew: the MP3 is the same bytes', async () => {
    const { fake, page } = await stopped(4)
    const tried = fake.slices.length
    const held = page.publish.file!
    await page.export(withMp3({ ...held }))
    expect(page.publish.file).not.toBe(held)

    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(fake.asked('announce')).toBe(1)
    expect(fake.slices[tried]).toMatchObject({ offset: 8 * MB, of: 'audio' })
    expect(page.publish.stage.kind).toBe('done')
  })

  it('says to export first when the export is forgotten after the transfer stopped, and sends nothing more of what was held', async () => {
    const { fake, page } = await stopped(1)
    const asked = fake.calls.length
    // Another piece takes the field: the export was the one's that left.
    await page.export(null)
    expect(page.publish.needs).toBe(EXPORT_FIRST)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: EXPORT_FIRST })
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(fake.calls).toHaveLength(asked)
  })

  it('sends nothing, and writes no MP3, when another piece takes the field while the one pressed for is put together', async () => {
    const fake = fakeServer()
    let finish: (bytes: Uint8Array) => void = () => {}
    const page = await setup({
      fake,
      exported: wavOnly(),
      packed: () => new Promise<Uint8Array>((resolve) => (finish = resolve)),
    })
    await page.as('both')
    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'packing' })

    // The text and the cover of the press are the piece's that is leaving.
    await page.another()
    await doing(() => finish(pieceFile(8192)))
    expect(page.publish.stage).toEqual({ kind: 'failed', error: LEFT_BEFORE_PACKING })
    expect(page.publish.running).toBe(false)
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.asked('announce')).toBe(0)
    expect(fake.asked('slice')).toBe(0)
  })

  it('lets go of what was held when Audio is chosen: the next press announces the MP3 anew, as an audio piece', async () => {
    const { fake, page } = await stopped(4)
    expect(page.publish.stage.kind).toBe('failed')
    const tried = fake.slices.length

    await page.as('audio')
    expect(page.publish.kind).toBe('audio')
    // What the stage said was of the piece as both.
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    expect(page.publish.needs).toBeNull()

    await doing(() => page.publish.publish())
    // Nothing is put together for audio, and nothing of the transfer that stopped is carried on with.
    expect(page.pack).toHaveBeenCalledTimes(1)
    expect(fake.announced).toHaveLength(2)
    expect(fake.announced[1]).toMatchObject({ kind: 'audio', byteSize: 10 * MB, audioByteSize: null })
    const [before, { uid }] = fake.announced
    expect(uid).not.toBe(before.uid)
    expect(fake.rows.has(before.uid)).toBe(false)
    expect(fake.slices.slice(tried)).toEqual([
      { uid, offset: 0, size: 8 * MB, of: 'audio' },
      { uid, offset: 8 * MB, size: 2 * MB, of: 'audio' },
    ])
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { uid, kind: 'audio', audioByteSize: null } })

    // Chosen again, both is put together again: the file that was held went with the choice.
    await page.as('both')
    await doing(() => page.publish.publish())
    expect(page.pack).toHaveBeenCalledTimes(2)
    expect(fake.announced[2]).toMatchObject({ kind: 'playable', byteSize: 20 * MB, audioByteSize: 10 * MB })
    expect(page.publish.stage.kind).toBe('done')
    const audio = await received(fake, uid)
    expect(audio.equals(await bytesOf(rendered(10 * MB)))).toBe(true)
  })

  it('holds the choice while a publish runs: it goes on as both, as it was pressed', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    let together: (bytes: Uint8Array) => void = () => {}
    const page = await setup({ fake, packed: () => new Promise<Uint8Array>((resolve) => (together = resolve)) })
    await page.as('both')

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'packing' })
    await page.as('audio')
    expect(page.publish.kind).toBe('both')

    await doing(() => together(pieceFile(8192)))
    expect(page.publish.stage.kind).toBe('sending')
    await page.as('playable')
    await page.as('audio')
    expect(page.publish.kind).toBe('both')

    await page.release()
    await page.release()
    expect(page.publish.stage.kind).toBe('done')
    expect(fake.announced.map((each) => [each.kind, each.audioByteSize])).toEqual([['playable', 3 * MB]])
    // Once it has ended the choice can be made.
    await page.as('audio')
    expect(page.publish.kind).toBe('audio')
  })
})

describe('the exported file', () => {
  it('goes up as it is when the export wrote an MP3, with nothing written, and is still the export’s after', async () => {
    const fake = fakeServer()
    const mp3 = { ...rendered(10 * MB), name: 'ambient-town-2026-10-07-0930.mp3', durationSec: 64, wave: [...WAVE].reverse() }
    const page = await setup({ fake, exported: withMp3(mp3) })
    expect(page.publish.file).toBe(mp3)
    expect(page.publish.willEncode).toBe(false)
    expect(page.publish.needs).toBeNull()

    await doing(() => page.publish.publish())
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.announced[0]).toMatchObject({ byteSize: 10 * MB, durationSec: 64, wave: [...WAVE].reverse() })
    expect(page.publish.stage.kind).toBe('done')
    // A publish does not use the export up: its file stays in the panel.
    expect(page.publish.file).toBe(mp3)
    const audio = await received(fake, fake.announced[0].uid)
    expect(audio.equals(await bytesOf(mp3))).toBe(true)
  })

  it('is an MP3 written from the WAV at the press when the export wrote only that, and kept with the export', async () => {
    const fake = fakeServer()
    let finish: (file: RenderedFile) => void = () => {}
    const page = await setup({
      fake,
      exported: wavOnly(64),
      encoded: () => new Promise<RenderedFile>((resolve) => (finish = resolve)),
    })
    expect(page.publish.file).toBeNull()
    expect(page.publish.willEncode).toBe(true)
    // A WAV alone is something to publish: the press writes the MP3.
    expect(page.publish.needs).toBeNull()

    await doing(() => page.publish.publish())
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(page.publish.stage).toEqual({ kind: 'encoding' })
    expect(page.publish.running).toBe(true)
    expect(fake.asked('announce')).toBe(0)

    const mp3 = { ...rendered(2 * MB), durationSec: 64, wave: [...WAVE].reverse() }
    await doing(() => finish(mp3))
    // The piece is announced with what was measured of the written file.
    expect(fake.announced[0]).toMatchObject({ byteSize: 2 * MB, durationSec: 64, wave: [...WAVE].reverse() })
    expect(page.publish.stage.kind).toBe('done')
    expect(page.publish.running).toBe(false)
    // The export has the MP3 from now on: the next press writes none.
    expect(page.publish.file?.blob).toBe(mp3.blob)
    expect(page.publish.willEncode).toBe(false)
    const audio = await received(fake, fake.announced[0].uid)
    expect(audio.equals(await bytesOf(mp3))).toBe(true)
  })

  it('says which file a press sends, and whether it writes one first', async () => {
    const page = await setup({ exported: null })
    expect(page.publish.file).toBeNull()
    expect(page.publish.willEncode).toBe(false)

    await page.export(wavOnly())
    expect(page.publish.file).toBeNull()
    expect(page.publish.willEncode).toBe(true)

    const mp3 = rendered(1 * MB)
    await page.export(withMp3(mp3))
    expect(page.publish.file).toBe(mp3)
    expect(page.publish.willEncode).toBe(false)

    // Another piece takes the field: the export was the one's that left.
    await page.export(null)
    expect(page.publish.file).toBeNull()
    expect(page.publish.willEncode).toBe(false)
  })

  it('goes on to its last byte when the piece is exported again while it is on its way: the press was of that file', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, exported: withMp3(rendered(10 * MB)) })
    await doing(() => page.publish.publish())

    const again = { ...rendered(2 * MB), name: 'ambient-town-2026-10-07-0931.mp3' }
    await page.export(withMp3(again))
    expect(page.publish.file).toBe(again)
    expect(page.publish.stage).toEqual({ kind: 'sending', sentBytes: 0, totalBytes: 10 * MB })

    await page.release()
    await page.release()
    expect(page.publish.stage.kind).toBe('done')
    expect(fake.announced.map((each) => each.byteSize)).toEqual([10 * MB])
    const audio = await received(fake, fake.announced[0].uid)
    expect(audio.equals(await bytesOf(rendered(10 * MB)))).toBe(true)
  })
})

describe('before an MP3 is written or anything is sent', () => {
  it('refuses when the account holds all the pieces it can, and says the number', async () => {
    const fake = fakeServer({ published: 20, pieceBytes: 2 * MB })
    const page = await setup({ fake, exported: wavOnly() })
    const full = `This account holds 20 pieces on ${PLACE.name}, which is the most it can. Take one down to make room for this one.`
    expect(page.publish.needs).toBe(full)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: full })
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.asked('announce')).toBe(0)
  })

  it('refuses an export too long for a piece before its MP3 is written, and says the length, the size and the limit', async () => {
    // A WAV of 41 minutes: 2,460 s at the MP3's 40,000 bytes a second is 98,400,000 bytes.
    const fake = fakeServer()
    const page = await setup({ fake, exported: wavOnly(41 * 60) })
    const tooLong = `At 41:00 the MP3 would be about 94 MB, and a piece on ${PLACE.name} is 60 MB at most. Export the piece with fewer passes and publish that.`
    expect(page.publish.needs).toBe(tooLong)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: tooLong })
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.asked('announce')).toBe(0)
  })

  it('refuses an export whose MP3 would not fit in the room the account has left', async () => {
    // Four pieces of 60 MB leave 10 MB of the 250. A WAV of 320 s gives 12,800,000 bytes, which is 12.2 MB.
    const fake = fakeServer({ published: 4, pieceBytes: 60 * MB })
    const page = await setup({ fake, exported: wavOnly(320) })
    const noRoom = `At 5:20 the MP3 would be about 12 MB, and this account has 10 MB left of its 250 MB on ${PLACE.name}. Take a piece down to make room.`
    expect(page.publish.needs).toBe(noRoom)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: noRoom })
    expect(page.writeMp3).not.toHaveBeenCalled()

    // A shorter export fits.
    await page.export(wavOnly(64))
    expect(page.publish.needs).toBeNull()
  })

  it('refuses an exported MP3 too large for a piece by its real size, and names the file', async () => {
    // By its length the file would be 14 MB: it is the bytes that are counted once there is a file.
    const fake = fakeServer()
    const page = await setup({ fake, exported: withMp3(rendered(61 * MB)) })
    const tooLarge = `ambient-town-2026-10-07-0636.mp3 is 61 MB, and a piece on ${PLACE.name} is 60 MB at most. Export the piece with fewer passes and publish that.`
    expect(page.publish.needs).toBe(tooLarge)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: tooLarge })
    expect(fake.asked('announce')).toBe(0)
  })

  it('refuses an exported MP3 larger than the room the account has left, until a piece is taken down', async () => {
    // Four pieces of 60 MB leave 10 MB of the 250.
    const fake = fakeServer({ published: 4, pieceBytes: 60 * MB })
    const page = await setup({ fake, exported: withMp3(rendered(12 * MB)) })
    const noRoom = `ambient-town-2026-10-07-0636.mp3 is 12 MB, and this account has 10 MB left of its 250 MB on ${PLACE.name}. Take a piece down to make room.`
    expect(page.publish.needs).toBe(noRoom)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: noRoom })
    expect(fake.asked('announce')).toBe(0)

    await doing(() => page.publish.unpublish('earlier-0001'))
    expect(page.publish.needs).toBeNull()
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('done')
    expect(page.publish.used).toEqual({ pieces: 4, bytes: 192 * MB })
  })

  it('refuses an account with no name, and says where the name is set', async () => {
    const fake = fakeServer()
    fake.state.name = null
    const page = await setup({ fake, exported: wavOnly() })
    const nameless = 'Listeners see your name beside a published piece, and your account has none yet. Give it one under Your name in Settings, then press Publish.'
    expect(page.publish.name).toBeNull()
    expect(page.publish.needs).toBe(nameless)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: nameless })
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.asked('announce')).toBe(0)

    // Named since, in another tab: this page has not heard, and the window coming back to the front reads it.
    fake.state.name = 'Ada'
    await doing(() => window.dispatchEvent(new Event('focus')))
    expect(page.publish.name).toBe('Ada')
    expect(page.publish.needs).toBeNull()
  })

  it('reads the list again when the account is named in Settings, with no window coming back to the front', async () => {
    const fake = fakeServer()
    fake.state.name = null
    const page = await setup({ fake })
    expect(page.publish.name).toBeNull()
    expect(page.publish.needs).toContain('your account has none yet')
    expect(fake.asked('list')).toBe(1)

    // Settings is a panel of this page: the name is kept there, and nothing gives the window the focus back.
    await page.name('Ada')
    expect(fake.asked('list')).toBe(2)
    expect(page.publish.name).toBe('Ada')
    expect(page.publish.needs).toBeNull()

    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('done')
  })

  it('refuses while nobody is signed in, and asks the server nothing', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, signedIn: false, exported: wavOnly() })
    const signIn = `Sign in to your account to publish on ${PLACE.name}.`
    expect(page.publish.signedIn).toBe(false)
    expect(page.publish.needs).toBe(signIn)

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: signIn })
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.calls).toEqual([])
  })

  it('reads the list first when it has not been read, so the checks have something to go by', async () => {
    const fake = fakeServer({ published: 20, pieceBytes: 2 * MB })
    const page = await setup({ fake, shown: false, exported: wavOnly() })
    expect(fake.calls).toEqual([])

    await doing(() => page.publish.publish())
    expect(fake.calls).toEqual(['list'])
    expect(page.publish.stage).toMatchObject({ kind: 'failed', error: expect.stringContaining('20 pieces') as string })
    expect(page.writeMp3).not.toHaveBeenCalled()
  })

  it('says to export first only when the sign-in, the name and the count leave nothing else to say', async () => {
    const fake = fakeServer({ published: 20, pieceBytes: 2 * MB })
    fake.state.name = null
    const page = await setup({ fake, exported: null })
    expect(page.publish.needs).toContain('your account has none yet')

    await page.name('Ada')
    expect(page.publish.needs).toContain('holds 20 pieces')

    await doing(() => page.publish.unpublish('earlier-0001'))
    expect(page.publish.needs).toBe('Nothing is exported yet. Export the piece first: what is published is the exported file.')

    await page.sign(false)
    expect(page.publish.needs).toBe(`Sign in to your account to publish on ${PLACE.name}.`)
  })

  it('says to export first before the list has been read', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, shown: false, exported: null })
    expect(fake.calls).toEqual([])
    expect(page.publish.needs).toBe('Nothing is exported yet. Export the piece first: what is published is the exported file.')
  })

  it('counts megabytes of 1,048,576 bytes', () => {
    expect(megabytes(62_914_560)).toBe('60 MB')
    expect(megabytes(262_144_000)).toBe('250 MB')
    expect(megabytes(43_000_000)).toBe('41 MB')
    expect(megabytes(3_565_158)).toBe('3.4 MB')
    expect(megabytes(0)).toBe('0 MB')
  })
})

describe('a file the server refused for want of room', () => {
  it('is kept: after a take-down, Publish sends the same bytes and writes no second MP3', async () => {
    const fake = fakeServer({ published: 19, pieceBytes: 2 * MB })
    const page = await setup({ fake, exported: wavOnly(), encoded: rendered(3 * MB) })
    expect(page.publish.used).toEqual({ pieces: 19, bytes: 38 * MB })
    // Another tab publishes the twentieth: this page has not heard.
    fake.another(earlier(20, 2 * MB))

    await doing(() => page.publish.publish())
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(page.publish.stage).toEqual({ kind: 'failed', error: FULL })
    expect(fake.announced).toHaveLength(0)
    // The refusal said what the account holds.
    expect(page.publish.used).toEqual({ pieces: 20, bytes: 40 * MB })
    // The MP3 that was written is the export's now.
    expect(page.publish.willEncode).toBe(false)

    await doing(() => page.publish.unpublish('earlier-0001'))
    expect(page.publish.used).toEqual({ pieces: 19, bytes: 38 * MB })

    await doing(() => page.publish.publish())
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(fake.announced).toHaveLength(1)
    expect(page.publish.stage.kind).toBe('done')
    expect(page.publish.used).toEqual({ pieces: 20, bytes: 41 * MB })
    const audio = await received(fake, fake.announced[0].uid)
    expect(audio.equals(await bytesOf(rendered(3 * MB)))).toBe(true)
  })
})

describe('an exported file that clips', () => {
  it('stops before anything is sent, and Publish anyway sends the same bytes', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: withMp3(rendered(3 * MB, 1.26)) })

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'clipped', overDb: expect.closeTo(2.0, 1) as number })
    expect(page.publish.running).toBe(false)
    expect(fake.asked('announce')).toBe(0)
    expect(fake.asked('slice')).toBe(0)

    // The window coming back to the front leaves the question standing.
    await doing(() => window.dispatchEvent(new Event('focus')))
    expect(page.publish.stage.kind).toBe('clipped')

    await doing(() => page.publish.publish({ allowClipping: true }))
    expect(fake.announced).toHaveLength(1)
    expect(page.publish.stage.kind).toBe('done')
    const audio = await received(fake, fake.announced[0].uid)
    expect(audio.equals(await bytesOf(rendered(3 * MB)))).toBe(true)
  })

  it('is looked at again by a plain press: the fix is the master fader, and another export', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: withMp3(rendered(1 * MB, 1.26)) })

    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('clipped')
    // The same export clips as it did: a plain press is not Publish anyway.
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('clipped')
    expect(fake.asked('announce')).toBe(0)

    // Exported again with the master lower, it goes up.
    await page.export(withMp3(rendered(2 * MB, 0.5)))
    await doing(() => page.publish.publish())
    expect(fake.announced.map((each) => each.byteSize)).toEqual([2 * MB])
    expect(page.publish.stage.kind).toBe('done')
  })

  it('takes the question back when the piece is exported again, and asks it anew of that export', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: withMp3(rendered(1 * MB, 1.26)) })

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'clipped', overDb: expect.closeTo(2.0, 1) as number })
    // The file the question was asked about is no longer the export: the page does not go on asking it.
    await page.export(withMp3(rendered(1 * MB, 1.5)))
    expect(page.publish.stage).toEqual({ kind: 'idle' })

    // Publish anyway, said of the export before it, is no word on this one: it is measured, and asked about.
    await doing(() => page.publish.publish({ allowClipping: true }))
    expect(page.publish.stage).toEqual({ kind: 'clipped', overDb: expect.closeTo(3.5, 1) as number })
    expect(page.publish.running).toBe(false)
    expect(fake.asked('announce')).toBe(0)
    expect(fake.asked('slice')).toBe(0)

    // Said of this export, it sends it.
    await doing(() => page.publish.publish({ allowClipping: true }))
    expect(fake.announced).toHaveLength(1)
    expect(page.publish.stage.kind).toBe('done')
  })

  it('takes the question back when the export is forgotten, and when the next one does not clip', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: withMp3(rendered(1 * MB, 1.26)) })
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('clipped')

    // Another piece took the field: there is no file left to ask about.
    await page.export(null)
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    expect(page.publish.needs).toBe(
      'Nothing is exported yet. Export the piece first: what is published is the exported file.',
    )

    // The master was lowered and the piece exported again: a plain press sends it.
    await page.export(withMp3(rendered(1 * MB, 0.5)))
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('done')
    expect(fake.announced).toHaveLength(1)
  })

  it('goes on being held once it was sent anyway: a refusal after that does not ask again', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: withMp3(rendered(1 * MB, 1.26)) })
    await doing(() => page.publish.publish())
    fake.state.down = true
    await doing(() => page.publish.publish({ allowClipping: true }))
    expect(page.publish.stage.kind).toBe('failed')

    fake.state.down = false
    await doing(() => page.publish.publish())
    expect(fake.announced).toHaveLength(1)
    expect(page.publish.stage.kind).toBe('done')
  })

  it('stops the same way when it is the MP3 the press wrote: Publish anyway sends that one and writes no other', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, exported: wavOnly(), encoded: rendered(3 * MB, 1.26) })

    await doing(() => page.publish.publish())
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(page.publish.stage).toEqual({ kind: 'clipped', overDb: expect.closeTo(2.0, 1) as number })
    expect(page.publish.running).toBe(false)
    expect(fake.asked('announce')).toBe(0)

    // A plain press looks at the MP3 the export has now, and finds it as loud.
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('clipped')
    expect(fake.asked('announce')).toBe(0)

    await doing(() => page.publish.publish({ allowClipping: true }))
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(fake.announced).toHaveLength(1)
    expect(page.publish.stage.kind).toBe('done')
    const audio = await received(fake, fake.announced[0].uid)
    expect(audio.equals(await bytesOf(rendered(3 * MB)))).toBe(true)
  })
})

describe('the slices', () => {
  it('are sent again from the same offset at half the size when one fails, and stay the smaller size', async () => {
    const fake = fakeServer()
    fake.state.sliceLimit = 2 * MB
    const page = await setup({ fake, exported: withMp3(rendered(7 * MB)) })

    await doing(() => page.publish.publish())
    expect(fake.slices.map(({ offset, size }) => ({ offset, size }))).toEqual([
      { offset: 0, size: 7 * MB },
      { offset: 0, size: 4 * MB },
      { offset: 0, size: 2 * MB },
      { offset: 2 * MB, size: 2 * MB },
      { offset: 4 * MB, size: 2 * MB },
      { offset: 6 * MB, size: 1 * MB },
    ])
    expect(page.publish.stage.kind).toBe('done')
    const audio = await received(fake, fake.announced[0].uid)
    expect(audio.equals(await bytesOf(rendered(7 * MB)))).toBe(true)
  })

  it('carry on from the count the server gives when one lands at the wrong offset', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, exported: withMp3(rendered(20 * MB)) })
    await doing(() => page.publish.publish())
    await page.release()

    // The server kept only half of the first slice.
    const { uid } = fake.announced[0]
    const row = fake.rows.get(uid)!
    row.audio = [row.audio[0].slice(0, 4 * MB)]
    row.piece.bytesReceived = 4 * MB

    fake.state.holding = false
    await page.release()
    expect(fake.slices.map(({ offset, size }) => ({ offset, size }))).toEqual([
      { offset: 0, size: 8 * MB },
      { offset: 8 * MB, size: 8 * MB },
      { offset: 4 * MB, size: 8 * MB },
      { offset: 12 * MB, size: 8 * MB },
    ])
    expect(page.publish.stage.kind).toBe('done')
    const audio = await received(fake, uid)
    expect(audio.equals(await bytesOf(rendered(20 * MB)))).toBe(true)
  })
})

describe('a piece that is gone from the server while its audio goes up', () => {
  it('ends on the server’s sentence with the file kept: the next press announces the same uid and sends from 0', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, exported: withMp3(rendered(20 * MB)) })
    await doing(() => page.publish.publish())
    await page.release()
    const { uid } = fake.announced[0]

    // Another publish of the account took its place.
    fake.remove(uid)
    fake.state.holding = false
    await page.release()
    expect(page.publish.stage).toEqual({ kind: 'failed', error: GONE })
    expect(page.publish.running).toBe(false)

    await doing(() => page.publish.publish())
    expect(fake.announced.map((each) => each.uid)).toEqual([uid, uid])
    expect(fake.slices.map(({ offset, size }) => ({ offset, size }))).toEqual([
      { offset: 0, size: 8 * MB },
      { offset: 8 * MB, size: 8 * MB },
      { offset: 0, size: 8 * MB },
      { offset: 8 * MB, size: 8 * MB },
      { offset: 16 * MB, size: 4 * MB },
    ])
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { uid, status: 'published' } })
    const audio = await received(fake, uid)
    expect(audio.equals(await bytesOf(rendered(20 * MB)))).toBe(true)
  })
})

describe('a transfer that stops', () => {
  /**
   * A publish of 20 MB that stopped after its first 8 MB because the server
   * could not be reached: of an export's MP3, unless `options` say otherwise.
   */
  async function stopped(fake: Fake = fakeServer(), options: Setup = {}) {
    fake.state.holding = true
    const page = await setup({ exported: withMp3(rendered(20 * MB)), ...options, fake })
    await doing(() => page.publish.publish())
    await page.release()
    fake.state.down = true
    fake.state.holding = false
    await page.release()
    fake.state.down = false
    return { fake, page }
  }

  it('keeps the file, and carries on from the bytes the server holds on the next press', async () => {
    const { fake, page } = await stopped()
    expect(page.publish.stage).toEqual({
      kind: 'failed',
      error: 'The server could not be reached. Press Publish to carry on.',
    })
    // Tried at 8, 4, 2 and 1 MB before giving up.
    expect(fake.slices.slice(1).map((slice) => slice.size)).toEqual([8 * MB, 4 * MB, 2 * MB, 1 * MB])
    expect(page.publish.running).toBe(false)
    expect(warnsOnLeaving()).toBe(false)

    await doing(() => page.publish.publish())
    expect(fake.asked('announce')).toBe(1)
    expect(fake.slices[5].offset).toBe(8 * MB)
    expect(page.publish.stage.kind).toBe('done')
    const audio = await received(fake, fake.announced[0].uid)
    expect(audio.equals(await bytesOf(rendered(20 * MB)))).toBe(true)
  })

  it('carries on with the MP3 the press wrote, and writes no second one: the export has it', async () => {
    const { fake, page } = await stopped(fakeServer(), { exported: wavOnly(), encoded: rendered(20 * MB) })
    expect(page.publish.stage).toEqual({
      kind: 'failed',
      error: 'The server could not be reached. Press Publish to carry on.',
    })
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(page.publish.willEncode).toBe(false)

    await doing(() => page.publish.publish())
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(fake.asked('announce')).toBe(1)
    expect(fake.slices[5].offset).toBe(8 * MB)
    expect(page.publish.stage.kind).toBe('done')
    const audio = await received(fake, fake.announced[0].uid)
    expect(audio.equals(await bytesOf(rendered(20 * MB)))).toBe(true)
  })

  it('sends the same file when the piece on the field has changed and its export has not: only the text is as it is now', async () => {
    const { fake, page } = await stopped()
    const changed = piece({ key: { root: 4, scale: 'minor' } })
    await page.change(changed)

    await doing(() => page.publish.publish())
    // What is published is the exported file, under the text the panel shows: nothing is written for it.
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(fake.announced).toHaveLength(2)
    expect(fake.announced[1]).toMatchObject({ ...written(changed), byteSize: 20 * MB })
    expect(fake.announced[1].uid).not.toBe(fake.announced[0].uid)
    // The one that stopped halfway made way: nothing of it is left.
    expect(fake.rows.has(fake.announced[0].uid)).toBe(false)
    expect(page.publish.stage.kind).toBe('done')
    expect(page.publish.pieces).toHaveLength(1)
    const audio = await received(fake, fake.announced[1].uid)
    expect(audio.equals(await bytesOf(rendered(20 * MB)))).toBe(true)
  })

  it('lets the held file go when the piece is exported again: that export’s MP3 is what goes up', async () => {
    const { fake, page } = await stopped()
    await page.export(withMp3({ ...rendered(2 * MB), name: 'ambient-town-2026-10-07-0931.mp3' }))
    expect(page.publish.needs).toBeNull()

    await doing(() => page.publish.publish())
    expect(fake.announced.map((each) => each.byteSize)).toEqual([20 * MB, 2 * MB])
    expect(fake.announced[1].uid).not.toBe(fake.announced[0].uid)
    // The one that stopped halfway made way: nothing of it is left.
    expect(fake.rows.has(fake.announced[0].uid)).toBe(false)
    expect(page.publish.stage.kind).toBe('done')
    const audio = await received(fake, fake.announced[1].uid)
    expect(audio.equals(await bytesOf(rendered(2 * MB)))).toBe(true)
  })

  it('carries on when the page hands the same export over anew: it is the same bytes', async () => {
    const { fake, page } = await stopped()
    // The export is the one it was, on another record: a file is its bytes.
    const held = page.publish.file!
    await page.export(withMp3({ ...held }))
    expect(page.publish.file).not.toBe(held)

    await doing(() => page.publish.publish())
    expect(fake.asked('announce')).toBe(1)
    expect(fake.slices[5].offset).toBe(8 * MB)
    expect(page.publish.stage.kind).toBe('done')
  })

  it('says to export first when the export is forgotten, and sends nothing more of the file that was held', async () => {
    const { fake, page } = await stopped()
    const asked = fake.calls.length
    // Another piece takes the field: the export was the one's that left.
    await page.export(null)
    const exportFirst = 'Nothing is exported yet. Export the piece first: what is published is the exported file.'
    expect(page.publish.needs).toBe(exportFirst)
    expect(page.publish.file).toBeNull()

    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({ kind: 'failed', error: exportFirst })
    expect(page.publish.running).toBe(false)
    expect(fake.calls).toHaveLength(asked)
  })

  it('announces the piece anew when its text was changed since: what is published is what the panel shows', async () => {
    const { fake, page } = await stopped()
    await doing(() => page.soundcloud.setText({ title: 'Lower tide' }))

    await doing(() => page.publish.publish())
    expect(fake.announced.map((each) => each.title)).toEqual(['Low tide', 'Lower tide'])
    expect(fake.announced[1].uid).not.toBe(fake.announced[0].uid)
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { title: 'Lower tide' } })
    expect(page.publish.pieces.map((each) => each.title)).toEqual(['Lower tide'])
    const audio = await received(fake, fake.announced[1].uid)
    expect(audio.equals(await bytesOf(rendered(20 * MB)))).toBe(true)
  })

  it('asks for the same piece again when the answer that it was made got lost', async () => {
    const fake = fakeServer()
    fake.state.losesAnswer = true
    const page = await setup({ fake })
    await doing(() => page.publish.publish())
    expect(page.publish.stage).toEqual({
      kind: 'failed',
      error: 'The server could not be reached. Press Publish to carry on.',
    })
    expect(fake.announced).toHaveLength(1)

    await doing(() => page.publish.publish())
    expect(fake.asked('announce')).toBe(2)
    // One piece on the server, under the uid the first press gave it.
    expect(fake.announced).toHaveLength(1)
    expect(fake.rows.size).toBe(1)
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { uid: fake.announced[0].uid } })
  })
})

describe('a sign-in that lapses while the audio goes up', () => {
  it('shows the page signed out and keeps the file: signed in again, Publish carries on and writes no second MP3', async () => {
    const fake = fakeServer()
    fake.state.holding = true
    const page = await setup({ fake, exported: wavOnly(), encoded: rendered(20 * MB) })
    await doing(() => page.publish.publish())
    await page.release()

    fake.state.signedIn = false
    await page.release()
    expect(page.onSignedOut).toHaveBeenCalled()
    expect(page.publish.signedIn).toBe(false)
    expect(page.publish.stage).toEqual({ kind: 'failed', error: SIGN_IN })
    // The list was the account's that is signed out now.
    expect(page.publish.limits).toBeNull()
    expect(page.publish.pieces).toEqual([])

    fake.state.signedIn = true
    fake.state.holding = false
    await page.sign(true)
    await doing(() => page.publish.publish())
    expect(page.writeMp3).toHaveBeenCalledTimes(1)
    expect(fake.asked('announce')).toBe(1)
    expect(fake.slices.map(({ offset, size }) => ({ offset, size }))).toEqual([
      { offset: 0, size: 8 * MB },
      { offset: 8 * MB, size: 8 * MB },
      { offset: 8 * MB, size: 8 * MB },
      { offset: 16 * MB, size: 4 * MB },
    ])
    expect(page.publish.stage.kind).toBe('done')
  })
})

describe('the list', () => {
  it('is read when the place’s side is first shown, and when the window comes back to the front', async () => {
    const fake = fakeServer({ published: 2 })
    const page = await setup({ fake, shown: false })
    // Nothing is asked for a side nobody has looked at.
    await doing(() => window.dispatchEvent(new Event('focus')))
    expect(fake.calls).toEqual([])
    expect(page.publish.limits).toBeNull()
    expect(page.publish.used).toBeNull()
    expect(page.publish.pieces).toEqual([])
    // Until the server has said where the place is, it is at its path on this site.
    expect(page.publish.place).toBe(PLACE.path)

    await page.show(true)
    expect(fake.asked('list')).toBe(1)
    expect(page.publish.pieces.map((each) => each.uid)).toEqual(['earlier-0002', 'earlier-0001'])
    expect(page.publish.used).toEqual({ pieces: 2, bytes: 20 * MB })
    expect(page.publish.place).toBe(PLACE_ADDRESS)

    // Shown again, it is not read again; the window coming back is what reads it.
    await page.show(false)
    await page.show(true)
    expect(fake.asked('list')).toBe(1)

    fake.another(earlier(3))
    await doing(() => window.dispatchEvent(new Event('focus')))
    expect(fake.asked('list')).toBe(2)
    expect(page.publish.pieces.map((each) => each.uid)).toEqual(['earlier-0003', 'earlier-0002', 'earlier-0001'])
  })

  it('is not read for a name that changes while its side has not been shown, and says no name of its own', async () => {
    const fake = fakeServer()
    const page = await setup({ fake, shown: false })
    await page.name('Grace')
    expect(fake.calls).toEqual([])
    // The name it says is the one the server gives with the list.
    expect(page.publish.name).toBeNull()

    await page.show(true)
    expect(fake.asked('list')).toBe(1)
    expect(page.publish.name).toBe('Grace')
  })

  it('says why it could not be read, and reads again when asked', async () => {
    const fake = fakeServer({ published: 1 })
    fake.state.down = true
    const page = await setup({ fake })
    expect(page.publish.limits).toBeNull()
    expect(page.publish.listError).toBe('The server could not be reached.')

    fake.state.down = false
    await doing(() => page.publish.refresh())
    expect(page.publish.listError).toBeNull()
    expect(page.publish.pieces).toHaveLength(1)
  })

  it('shows the page signed out when the sign-in has lapsed, and reads once somebody signs in', async () => {
    const fake = fakeServer({ published: 1 })
    fake.state.signedIn = false
    const page = await setup({ fake })
    expect(page.onSignedOut).toHaveBeenCalledTimes(1)
    expect(page.publish.signedIn).toBe(false)
    expect(page.publish.pieces).toEqual([])

    fake.state.signedIn = true
    await page.sign(true)
    expect(page.publish.pieces).toHaveLength(1)
  })
})

describe('taking a piece down', () => {
  it('removes it from the list the page holds and from what is used', async () => {
    const fake = fakeServer({ published: 3 })
    const page = await setup({ fake })

    await doing(() => page.publish.unpublish('earlier-0002'))
    expect(fake.calls).toEqual(['list', 'take down'])
    expect(fake.rows.has('earlier-0002')).toBe(false)
    expect(page.publish.pieces.map((each) => each.uid)).toEqual(['earlier-0003', 'earlier-0001'])
    expect(page.publish.used).toEqual({ pieces: 2, bytes: 20 * MB })
  })

  it('counts a piece that was already gone as taken down: the row is dropped and the list is read', async () => {
    const fake = fakeServer({ published: 3 })
    const page = await setup({ fake })
    // Taken down in another tab.
    fake.remove('earlier-0002')

    let failed: unknown = null
    await doing(() => page.publish.unpublish('earlier-0002').catch((error: unknown) => (failed = error)))
    expect(failed).toBeNull()
    expect(fake.calls).toEqual(['list', 'take down', 'list'])
    expect(page.publish.pieces.map((each) => each.uid)).toEqual(['earlier-0003', 'earlier-0001'])
    expect(page.publish.used).toEqual({ pieces: 2, bytes: 20 * MB })
  })

  it('drops the row of a piece that was already gone even when the list cannot be read after', async () => {
    const fake = fakeServer({ published: 3 })
    const page = await setup({ fake })
    fake.remove('earlier-0002')
    fake.state.listFails = true

    await doing(() => page.publish.unpublish('earlier-0002'))
    expect(page.publish.pieces.map((each) => each.uid)).toEqual(['earlier-0003', 'earlier-0001'])
    expect(page.publish.used).toEqual({ pieces: 2, bytes: 20 * MB })
  })

  it('takes both files of a piece that was published as both off what is used', async () => {
    const fake = fakeServer({ published: 2 })
    fake.another(earlierBoth(3, 12 * MB, 10 * MB))
    const page = await setup({ fake })
    expect(page.publish.used).toEqual({ pieces: 3, bytes: 42 * MB })

    await doing(() => page.publish.unpublish('earlier-0003'))
    expect(page.publish.pieces.map((each) => each.uid)).toEqual(['earlier-0002', 'earlier-0001'])
    expect(page.publish.used).toEqual({ pieces: 2, bytes: 20 * MB })
  })

  it('takes both files of a piece that was published as both off what is used when it was already gone and the list cannot be read after', async () => {
    const fake = fakeServer({ published: 2 })
    fake.another(earlierBoth(3, 12 * MB, 10 * MB))
    const page = await setup({ fake })
    expect(page.publish.used).toEqual({ pieces: 3, bytes: 42 * MB })
    // Taken down in another tab, and the server falls over when the list is asked for.
    fake.remove('earlier-0003')
    fake.state.listFails = true

    await doing(() => page.publish.unpublish('earlier-0003'))
    expect(page.publish.pieces.map((each) => each.uid)).toEqual(['earlier-0002', 'earlier-0001'])
    // The piece held 12 MB of its own file and 10 MB of audio: all 22 are the account's again.
    expect(page.publish.used).toEqual({ pieces: 2, bytes: 20 * MB })
  })

  it('hands on the server’s sentence when it will not, and leaves the list as it was', async () => {
    const fake = fakeServer({ published: 2 })
    const page = await setup({ fake })
    fake.state.down = true

    let failed: unknown = null
    await doing(() => page.publish.unpublish('earlier-0001').catch((error: unknown) => (failed = error)))
    expect(failed).toMatchObject({ message: 'The server could not be reached.' })
    expect(page.publish.pieces).toHaveLength(2)
  })

  it('takes the address of the piece just published off the page with it', async () => {
    const fake = fakeServer()
    const page = await setup({ fake })
    await doing(() => page.publish.publish())
    const { uid } = fake.announced[0]
    expect(page.publish.stage).toMatchObject({ kind: 'done', piece: { uid } })

    await doing(() => page.publish.unpublish(uid))
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    expect(page.publish.pieces).toEqual([])
  })
})

describe('with no server', () => {
  it('says where publishing is done, names the site, and does nothing else', async () => {
    const page = await setup({ fake: null, exported: wavOnly() })
    const note =
      'Publishing is done on ambient.town, signed in to your account. This copy of the app has no server to send a piece through.'
    expect(page.publish.available).toBe(false)
    expect(page.publish.unavailable).toBe(note)
    expect(page.publish.needs).toBe(note)
    expect(page.publish.site).toEqual({ name: 'ambient.town', url: 'https://ambient.town' })
    expect(page.publish.place).toBe(PLACE_ADDRESS)

    await doing(() => page.publish.publish())
    await doing(() => page.publish.refresh())
    await doing(() => window.dispatchEvent(new Event('focus')))
    expect(page.publish.stage).toEqual({ kind: 'idle' })
    expect(page.publish.running).toBe(false)
    expect(page.writeMp3).not.toHaveBeenCalled()
    expect(page.publish.pieces).toEqual([])
    await expect(page.publish.unpublish('earlier-0001')).rejects.toThrow(note)
  })

  it('in the desktop app, names the site its account is on and how the piece gets there', async () => {
    const site = { name: 'studio.example', url: 'https://studio.example' }
    const page = await setup({ fake: null, site, desktop: true })
    expect(page.publish.unavailable).toBe(
      'Publishing is done on studio.example in a browser, signed in to your account. Save the piece here, open it there, export it and press Publish.',
    )
    expect(page.publish.site).toEqual(site)
    expect(page.publish.place).toBe(`https://studio.example${PLACE.path}`)
  })

})

describe('in the desktop app, through the account', () => {
  it('publishes there and names the site it goes through', async () => {
    const site = { name: 'studio.example', url: 'https://studio.example' }
    const page = await setup({ site, desktop: true })
    expect(page.publish.available).toBe(true)
    expect(page.publish.unavailable).toBeNull()
    expect(page.publish.site).toBeNull()
    expect(page.publish.through).toEqual(site)
    // The place's address is the server's word once the list is read.
    expect(page.publish.place).toBe(PLACE_ADDRESS)
    await doing(() => page.publish.publish())
    expect(page.publish.stage.kind).toBe('done')
  })

  it('names the place on the account\'s site until the server has said where it is', async () => {
    const site = { name: 'studio.example', url: 'https://studio.example' }
    // Signed out, the list is not read: a path alone would lead nowhere from a page that is not the site's.
    const page = await setup({ site, desktop: true, signedIn: false })
    expect(page.publish.through).toEqual(site)
    expect(page.publish.place).toBe(`https://studio.example${PLACE.path}`)
    expect(page.publish.needs).toBe(SIGNED_OUT)
  })

  it('goes through no other site in a page of the site itself, or where nothing publishes', async () => {
    const own = await setup()
    expect(own.publish.through).toBeNull()
    cleanup()
    const signedOut = await setup({ signedIn: false })
    // A page of the site names its own path until the list is read.
    expect(signedOut.publish.place).toBe(PLACE.path)
    cleanup()
    expect((await setup({ fake: null, desktop: true })).publish.through).toBeNull()
  })
})
