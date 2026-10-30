// The page's SoundCloud state, in one hook: who is connected, the text and
// who wrote each field of it, the cover, and the upload with where it has got
// to. The panel and the agent's tools read and change the same thing here.
//
// The text and the cover are made in the page from the piece, so they work
// with no server. Everything else asks the Rails app (`server.ts`), which
// holds the SoundCloud sign-in and sends the track: the page's own site, or
// in the desktop app the site its account is on, asked through the shell.
//
// What goes up is a file the piece was exported to, never a render made for
// the upload: the page hands the hook the exported file, and until there is
// one nothing is sent.

import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import { overFullScaleDb, type RenderedFile } from '../export-file'
import { ServerError } from '../saved-sessions'
import {
  coverJpeg,
  coverScene,
  isCoverGround,
  isCoverStyle,
  isCoverTexture,
  paintCover,
  withTitle,
  type CoverGround,
  type CoverLook,
  type CoverPalette,
  type CoverPiece,
  type CoverScene,
  type CoverStyle,
  type CoverTexture,
} from './cover-art'
import {
  WrongOffset,
  type Sharing,
  type SoundcloudConnection,
  type SoundcloudServer,
  type SoundcloudStatus,
  type SoundcloudUpload,
  type UploadStatus,
} from './server'
import {
  COVER_SIZE,
  MIN_SLICE_BYTES,
  SLICE_BYTES,
  pieceFacts,
  textFromFacts,
  type TextPiece,
  type TrackText,
} from './track-text'

export type TextField = keyof TrackText

/** Who wrote a field as it stands: the facts of the piece, the model's draft, or the owner. */
export type TextAuthor = 'facts' | 'model' | 'owner'

/** What the server has of SoundCloud, apart from the account and the upload. */
export type SoundcloudService = Omit<SoundcloudStatus, 'connection' | 'upload'>

/**
 * Where an upload is, as the panel and the header say it. `clipped` is the
 * page's own; `sending` is the audio on its way to Rails; `publishing` is
 * Rails sending it on to SoundCloud; the last three are how it ended.
 */
export type UploadStage =
  | { kind: 'idle' }
  /** The exported file is over full scale by `overDb`; nothing is sent until that is allowed. */
  | { kind: 'clipped'; overDb: number }
  /**
   * `elsewhere` when another tab is sending it, or this one was before a
   * reload: this page holds no file for it and sends nothing more of it.
   */
  | { kind: 'sending'; sentBytes: number; totalBytes: number; elsewhere?: true }
  | { kind: 'publishing' }
  | { kind: 'done' }
  | { kind: 'failed'; error: string }
  /** Cut off after bytes left for SoundCloud: the track may or may not be there. */
  | { kind: 'interrupted'; error: string }

/** What each stage is called, wherever it is shown. */
export const STAGE_WORDS: Record<UploadStage['kind'], string> = {
  idle: '',
  clipped: 'Clips',
  sending: 'Sending',
  publishing: 'Publishing on SoundCloud',
  done: 'Uploaded',
  failed: 'Failed',
  interrupted: 'Cut off',
}

/** The site that uploads, for a build with no server of its own: as a person names it, and its address. */
export interface UploadSite {
  name: string
  url: string
}

/** Where the app is hosted: what a build that was told of no other site sends the person to. */
export const HOSTED_SITE: UploadSite = { name: 'ambient.town', url: 'https://ambient.town' }

/**
 * What a build with no server says where Upload would be: where uploading
 * is done, and how the piece gets there. The desktop app shares the account
 * with the site, so a piece saved in it opens there; it says this only until
 * that site has answered it once, and uploads through the account after.
 */
export function noServerNote(site: UploadSite = HOSTED_SITE, desktop = false): string {
  return desktop
    ? `Uploading is done on ${site.name} in a browser, signed in to your account. Save the piece here, open it there, export it and press Upload. The cover and the text work here.`
    : `Uploading is done on ${site.name}, signed in to your account. This copy of the app has no server to send it through. The cover and the text work here.`
}
/** What a done upload says when SoundCloud has the track without its cover. */
export const COVER_SKIPPED = 'SoundCloud took the audio but not the cover.'

/**
 * An upload is on its way, so another cannot start: pressing Upload again
 * does nothing. Audio that is sent elsewhere does not count: the server lets
 * it make way for the next upload, and after a reload nothing sends it on.
 */
export function isRunning(stage: UploadStage): boolean {
  if (stage.kind === 'sending') return !stage.elsewhere
  return stage.kind === 'publishing'
}

/** What an upload says when the piece has not been exported: there is no file to send. */
export const EXPORT_FIRST = 'Nothing is exported yet. Export the piece first: what goes up is the exported file.'
/** Added to why a transfer stopped, when the file is held and the next press sends the rest. */
export const CARRY_ON = 'Press Upload to carry on.'

/** The channel the callback page says on that the account was connected, or was not. */
const CHANNEL = 'ambient-soundcloud'
/** How often an upload that is on its way to SoundCloud is read. */
const POLL_MS = 2000

const FIELDS: readonly TextField[] = ['title', 'description', 'tags']
const IDLE: UploadStage = { kind: 'idle' }
const NO_TEXT: Partial<TrackText> = {}

export interface UploadOptions {
  /** In place of the panel's: the agent's tool passes `private` itself. */
  sharing?: Sharing
  /** Send a file that is over full scale: the panel's Upload anyway. */
  allowClipping?: boolean
}

interface UseSoundcloudOptions {
  /**
   * The Rails app's SoundCloud endpoints: the page's own site, or in the
   * desktop app the account's server through the shell. Null in the static
   * build, and in the desktop app until that server has answered.
   */
  server: SoundcloudServer | null
  /** The site the account is on, where this page is not that site's: the desktop app's server, or the app's own. */
  site?: UploadSite
  /** This is the desktop app: it uploads through the account, and SoundCloud is connected on the site. */
  desktop?: boolean
  /** Somebody is signed in to the Rails app. */
  signedIn: boolean
  /** A request was refused for want of a sign-in: the page is to show itself signed out. */
  onSignedOut: () => void
  /**
   * The exported file that goes up: one of the files of the page's last
   * export of the piece, with what was measured of its sound. Null until the
   * piece is exported.
   */
  file: RenderedFile | null
  /** The piece as the text is written from it. */
  piece: TextPiece
  /** The piece as the cover is drawn from it. */
  cover: CoverPiece
  /** The theme's colours, for the cover. */
  palette: CoverPalette
  /** Where the cover's style, ground and texture are remembered: the browser. Left out, they hold for this visit. */
  storage?: Pick<Storage, 'getItem' | 'setItem'> | null
}

/** The three choices about the cover that are not the piece's: how it is drawn, on what, and under what. */
export interface CoverChoices {
  style: CoverStyle
  ground: CoverGround
  texture: CoverTexture
}

/** The cover every piece had before there was a choice, and the one a browser that has chosen nothing shows. */
export const FIRST_COVER: CoverChoices = { style: 'brush', ground: 'plain', texture: 'tape' }

/** Where the choices are remembered: in the browser, not in the piece. */
export const COVER_CHOICES_KEY = 'ambient-live.cover'

/** What the browser remembers of the choices; anything it does not know is the first cover's. */
function readChoices(storage: Pick<Storage, 'getItem'> | null): CoverChoices {
  try {
    const stored: unknown = JSON.parse(storage?.getItem(COVER_CHOICES_KEY) ?? 'null')
    if (typeof stored !== 'object' || stored === null) return FIRST_COVER
    const { style, ground, texture } = stored as Record<string, unknown>
    return {
      style: isCoverStyle(style) ? style : FIRST_COVER.style,
      ground: isCoverGround(ground) ? ground : FIRST_COVER.ground,
      texture: isCoverTexture(texture) ? texture : FIRST_COVER.texture,
    }
  } catch {
    return FIRST_COVER
  }
}

function storeChoices(storage: Pick<Storage, 'setItem'> | null, choices: CoverChoices): void {
  try {
    storage?.setItem(COVER_CHOICES_KEY, JSON.stringify(choices))
  } catch {
    // Full or blocked storage: the choices hold for this visit.
  }
}

export interface Soundcloud {
  /** There is a server to upload through. */
  available: boolean
  /** Why nothing can be uploaded from this build, and where it can; null where there is a server. */
  unavailable: string | null
  /** The site that uploads in this build's place; null where there is a server. */
  site: UploadSite | null
  /**
   * Where the account is connected to SoundCloud when this page cannot do
   * it: the site, for the desktop app, since SoundCloud sends the person
   * back to a browser there. Null where Connect is the page's own.
   */
  connectAt: UploadSite | null
  signedIn: boolean
  /** What the server said it has of SoundCloud; null until it has, and while signed out. */
  service: SoundcloudService | null
  /** The SoundCloud account the app is connected to. */
  connection: SoundcloudConnection | null
  /** Why the server's status could not be read. */
  serviceError: string | null
  /** Reads the status again. */
  refresh: () => Promise<void>
  /** Forgets the SoundCloud sign-in. Throws the server's sentence when it will not (an upload is running). */
  disconnect: () => Promise<void>

  /** The title, description and tags as they stand. */
  text: TrackText
  authors: Record<TextField, TextAuthor>
  /** The owner's edit: each field given is theirs from now on, and a change of the piece leaves it alone. */
  setText: (patch: Partial<TrackText>) => void
  drafting: boolean
  /** Why the last draft gave no text. */
  draftError: string | null
  /** Asks the model for the text. It replaces every field not typed in since this was called. */
  draft: () => Promise<void>

  /** Which cover of the piece this is: 0 is its first. */
  variation: number
  setVariation: (variation: number) => void
  /** The next cover. */
  another: () => void
  /** How the cover is drawn, what is behind it and what lies over it. The browser remembers them; the piece does not. */
  look: CoverChoices
  /** Sets the choices given and leaves the others. */
  setLook: (patch: Partial<CoverChoices>) => void
  /** The cover as it stands, with the Title on it, for a canvas to paint. It is built when it is first read. */
  scene: CoverScene
  /** The cover as the file that goes up. Throws when this browser cannot draw it. */
  coverJpeg: () => Promise<Blob>

  /** The exported file that goes up, as the page handed it over; null until the piece is exported. */
  file: RenderedFile | null
  /** What the next upload is sent as. It goes back to private once the upload it was chosen for is over. */
  sharing: Sharing
  setSharing: (sharing: Sharing) => void
  /** There is something to send: the piece has been exported. */
  canSend: boolean
  stage: UploadStage
  /** The account's latest upload, as Rails has it: its link once it is done, and what became of its cover. */
  latest: SoundcloudUpload | null
  /** The last file this page took to upload: its length, and how far over full scale it is (0 when it is not). */
  rendered: { durationSec: number; overDb: number } | null
  /** The upload that failed or was cut off can be sent again from the file Rails kept. */
  canRetry: boolean
  /**
   * Sends the exported file with the text, the sharing and the cover as they
   * are at the call. Resolves when the upload has ended, or stopped on a
   * file that clips or on there being none. Does nothing while one is
   * running.
   */
  upload: (options?: UploadOptions) => Promise<void>
  /** Sends the failed upload again with the text and the sharing as they are now, from the file Rails kept. */
  retry: () => Promise<void>
}

/** An exported file waiting to go up, and how far it has got. */
interface HeldFile {
  bytes: Blob
  type: string
  durationSec: number
  /** It is over full scale and waits for Upload anyway. */
  clipped: boolean
  /**
   * The upload Rails was asked to make for it, and with what. Asked again
   * with the same form, Rails answers with the upload it made the first
   * time: an answer that was lost on the way does not leave a second one.
   */
  asked: { uid: string; form: string } | null
  /** The upload Rails made for it. */
  transfer: Transfer | null
}

interface Transfer {
  uid: string
  /** What the upload was made as. */
  sharing: Sharing
  /** How many bytes Rails has. */
  offset: number
  /** The size of a slice: halved when one fails, and kept at that. */
  sliceBytes: number
}

interface Poll {
  uid: string
  stopped: boolean
  done: Promise<void>
}

const isActive = (status: UploadStatus): boolean =>
  status === 'receiving' || status === 'queued' || status === 'sending'

/** The sign-in has gone. */
export const lapsed = (error: unknown): boolean => error instanceof ServerError && error.status === 401

/** The server was not reached, or fell over: nothing is wrong with what was sent, and it can be sent again. */
const passing = (error: unknown): boolean =>
  error instanceof ServerError && (error.status === 0 || error.status >= 500)

const sentence = (error: unknown): string => (error instanceof Error ? error.message : String(error))

const wait = (ms: number): Promise<void> => new Promise((resolve) => setTimeout(resolve, ms))

/**
 * The same plain data. What the server says is read every two seconds while
 * an upload is on its way, and mostly says what it said before: taking that
 * in as new would draw the whole page again for nothing.
 */
export const sameData = (a: unknown, b: unknown): boolean => JSON.stringify(a) === JSON.stringify(b)

/**
 * The stage an upload is in, from what Rails says of it. A page that sends
 * the audio shows its own count: one Rails says is still coming in is sent
 * from somewhere else.
 */
function stageOf(upload: SoundcloudUpload): UploadStage {
  switch (upload.status) {
    case 'receiving':
      return { kind: 'sending', sentBytes: upload.bytesReceived, totalBytes: upload.byteSize, elsewhere: true }
    case 'queued':
    case 'sending':
      return { kind: 'publishing' }
    case 'done':
      return { kind: 'done' }
    case 'failed':
      return { kind: 'failed', error: upload.error ?? 'The upload failed.' }
    case 'interrupted':
      return { kind: 'interrupted', error: upload.error ?? 'The upload was cut off.' }
  }
}

/** The fields of `text` that are set and that `wanted` says yes to. */
function fieldsOf(text: Partial<TrackText>, wanted: (field: TextField) => boolean): Partial<TrackText> {
  return {
    ...(text.title !== undefined && wanted('title') ? { title: text.title } : {}),
    ...(text.description !== undefined && wanted('description') ? { description: text.description } : {}),
    ...(text.tags !== undefined && wanted('tags') ? { tags: [...text.tags] } : {}),
  }
}

/** A value made the first time it is asked for, and kept. */
function once<T>(make: () => T): () => T {
  let made: { value: T } | null = null
  return () => (made ??= { value: make() }).value
}

/**
 * The cover's scene as chosen. The browser remembers the choices, so a
 * style, a ground or a texture that cannot draw this piece would fail the
 * page again every time it is opened: the piece is then given its first
 * cover, the one drawn with nothing chosen.
 */
function sceneAsChosen(cover: CoverPiece, look: CoverLook): CoverScene {
  try {
    return coverScene(cover, look)
  } catch (error) {
    console.error('Ambient Town: the cover could not be drawn as chosen', error)
    return coverScene(cover, { title: look.title, variation: look.variation, palette: look.palette })
  }
}

/**
 * The scene as the file that goes up and is saved: painted off screen at
 * full size. A published piece has the same scene a second time, `size`
 * pixels a side, for the list it is shown in.
 */
export async function coverFile(scene: CoverScene, size: number = COVER_SIZE): Promise<Blob> {
  const canvas = document.createElement('canvas')
  canvas.width = size
  canvas.height = size
  const context = canvas.getContext('2d')
  if (!context) throw new Error('This browser could not draw the cover.')
  paintCover(context, scene, size)
  return coverJpeg(canvas)
}

/**
 * Puts the bytes Rails does not have yet, a slice at a time. Rails says how
 * many it has when a slice lands somewhere else, and the next one starts
 * there. A slice that does not get through is sent again from the same
 * offset at half the size: one request has thirty seconds, and a slow line
 * needs smaller ones. `sent` hears of every slice that landed.
 */
async function sendSlices(
  put: (uid: string, offset: number, bytes: Blob) => Promise<SoundcloudUpload>,
  bytes: Blob,
  transfer: Transfer,
  sent: (upload: SoundcloudUpload | null) => void,
): Promise<void> {
  while (transfer.offset < bytes.size) {
    const end = Math.min(bytes.size, transfer.offset + transfer.sliceBytes)
    let landed: SoundcloudUpload | null = null
    try {
      landed = await put(transfer.uid, transfer.offset, bytes.slice(transfer.offset, end))
      transfer.offset = end
    } catch (error) {
      if (error instanceof WrongOffset && error.bytesReceived !== transfer.offset) {
        transfer.offset = error.bytesReceived
      } else if (passing(error) && transfer.sliceBytes > MIN_SLICE_BYTES) {
        transfer.sliceBytes = Math.max(MIN_SLICE_BYTES, Math.floor(transfer.sliceBytes / 2))
      } else {
        throw error
      }
    }
    sent(landed)
  }
}

/**
 * The connection to SoundCloud, the text and the cover of the piece on the
 * field, and its upload. The upload carries on when the panel is closed: it
 * belongs to the page, not to the panel.
 */
export function useSoundcloud({
  server,
  site = HOSTED_SITE,
  desktop = false,
  signedIn,
  onSignedOut,
  file,
  piece,
  cover,
  palette,
  storage = null,
}: UseSoundcloudOptions): Soundcloud {
  const [status, setStatus] = useState<SoundcloudStatus | null>(null)
  const [serviceError, setServiceError] = useState<string | null>(null)
  // What the owner typed, field by field, and the model's last draft with the facts it stands for.
  const [typed, setTyped] = useState<Partial<TrackText>>(NO_TEXT)
  const [drafted, setDrafted] = useState<{ facts: string; text: Partial<TrackText> } | null>(null)
  const [drafting, setDrafting] = useState(false)
  const [draftError, setDraftError] = useState<string | null>(null)
  const [variation, setVariation] = useState(0)
  const [look, setLookState] = useState(() => readChoices(storage))
  const [sharing, setSharingState] = useState<Sharing>('private')
  // The stage, and whether it is this page's own doing (a question, a
  // transfer) or what Rails says of the latest upload.
  const [shown, setShown] = useState<{ stage: UploadStage; own: boolean }>({ stage: IDLE, own: false })
  const [latest, setLatest] = useState<SoundcloudUpload | null>(null)
  const [rendered, setRendered] = useState<{ durationSec: number; overDb: number } | null>(null)

  const onSignedOutRef = useRef(onSignedOut)
  onSignedOutRef.current = onSignedOut
  const fileRef = useRef(file)
  fileRef.current = file
  const sharingRef = useRef(sharing)
  const shownRef = useRef(shown)
  const latestRef = useRef(latest)
  // The file the next press of Upload carries on with; null once Rails has all of it.
  const heldRef = useRef<HeldFile | null>(null)
  const pollRef = useRef<Poll | null>(null)
  // Counts the status reads, so an answer that was overtaken is dropped.
  const readsRef = useRef(0)
  const draftingRef = useRef(false)
  // The fields typed in since Draft was last pressed.
  const typedSinceRef = useRef(new Set<TextField>())

  // The text ------------------------------------------------------------------------

  // The facts are plain data: the same piece on another render is the same facts.
  const facts = pieceFacts(piece)
  const factsKey = JSON.stringify(facts)
  const factsRef = useRef({ key: factsKey, facts })
  if (factsRef.current.key !== factsKey) factsRef.current = { key: factsKey, facts }
  const fromFacts = useMemo(() => textFromFacts(factsRef.current.facts), [factsKey])
  // The model's words stand for the piece they were drafted for: once the
  // piece changes, the fields the owner has not typed in follow the facts again.
  const fromModel = drafted !== null && drafted.facts === factsKey ? drafted.text : NO_TEXT
  const text: TrackText = useMemo(
    () => ({
      title: typed.title ?? fromModel.title ?? fromFacts.title,
      description: typed.description ?? fromModel.description ?? fromFacts.description,
      tags: typed.tags ?? fromModel.tags ?? fromFacts.tags,
    }),
    [typed, fromModel, fromFacts],
  )
  const authors = useMemo(() => {
    const author = (field: TextField): TextAuthor =>
      typed[field] !== undefined ? 'owner' : fromModel[field] !== undefined ? 'model' : 'facts'
    return { title: author('title'), description: author('description'), tags: author('tags') }
  }, [typed, fromModel])
  const textRef = useRef(text)
  textRef.current = text

  const setText = useCallback((patch: Partial<TrackText>) => {
    const edit = fieldsOf(patch, () => true)
    for (const field of FIELDS) if (edit[field] !== undefined) typedSinceRef.current.add(field)
    setTyped((before) => ({ ...before, ...edit }))
  }, [])

  // The cover -----------------------------------------------------------------------

  // The cover is built when it is asked for and no sooner: by the panel while it is open, and for a file at a press.
  // A stroke dragged on the field while the panel is shut builds none.
  // The bands and the grain are the piece's: a letter typed in the Title sets the title on them again, no more.
  const untitled = useMemo(
    () => once(() => sceneAsChosen(cover, { title: '', variation, palette, ...look })),
    [cover, variation, palette, look],
  )
  const scene = useMemo(() => once(() => withTitle(untitled(), text.title)), [untitled, text.title])
  const sceneRef = useRef(scene)
  sceneRef.current = scene
  const another = useCallback(() => setVariation((current) => current + 1), [])
  const lookRef = useRef(look)
  lookRef.current = look
  const setLook = useCallback(
    (patch: Partial<CoverChoices>) => {
      const next = { ...lookRef.current, ...patch }
      // Set from what stands now, not from what this render saw: two choices set in one go are both kept.
      lookRef.current = next
      storeChoices(storage, next)
      setLookState(next)
    },
    [storage],
  )
  const coverJpegNow = useCallback(() => coverFile(sceneRef.current()), [])

  // What the server is asked ----------------------------------------------------------

  /** A request the server refused for want of a sign-in means the sign-in has lapsed. */
  const asking = useCallback(async <T>(ask: () => Promise<T>): Promise<T> => {
    try {
      return await ask()
    } catch (error) {
      if (lapsed(error)) onSignedOutRef.current()
      throw error
    }
  }, [])

  /** The one place the stage changes: state, and the ref the callbacks read at once. */
  const show = useCallback((stage: UploadStage, own: boolean) => {
    if (shownRef.current.own === own && sameData(shownRef.current.stage, stage)) return
    shownRef.current = { stage, own }
    setShown(shownRef.current)
  }, [])

  // The question about a file that clips is about that file. Once the export is another, or
  // there is none, it is taken back: the next press looks at what is exported then.
  const exportedBytes = file?.blob ?? null
  useEffect(() => {
    const held = heldRef.current
    if (!held?.clipped || held.bytes === exportedBytes) return
    heldRef.current = null
    if (shownRef.current.own && shownRef.current.stage.kind === 'clipped') show(IDLE, false)
  }, [exportedBytes, show])

  const remember = useCallback((upload: SoundcloudUpload | null) => {
    if (sameData(latestRef.current, upload)) return
    latestRef.current = upload
    setLatest(upload)
  }, [])

  const setSharing = useCallback((next: Sharing) => {
    sharingRef.current = next
    setSharingState(next)
  }, [])

  const stopReading = useCallback(() => {
    if (pollRef.current) pollRef.current.stopped = true
  }, [])
  useEffect(() => stopReading, [stopReading])

  /** Reads an upload every so often until it is done, has failed or was cut off. */
  const follow = useCallback(
    (target: SoundcloudServer, uid: string): Promise<void> => {
      const current = pollRef.current
      if (current && !current.stopped && current.uid === uid) return current.done
      stopReading()
      const poll: Poll = { uid, stopped: false, done: Promise.resolve() }
      pollRef.current = poll
      poll.done = (async () => {
        while (!poll.stopped) {
          await wait(POLL_MS)
          if (poll.stopped) return
          try {
            const upload = await asking(() => target.read(uid))
            if (poll.stopped) return
            remember(upload)
            show(stageOf(upload), false)
            if (!isActive(upload.status)) poll.stopped = true
          } catch (error) {
            // The server is away for a moment: the next look says how it went.
            if (poll.stopped || passing(error)) continue
            poll.stopped = true
            show({ kind: 'failed', error: sentence(error) }, false)
          }
        }
      })()
      return poll.done
    },
    [asking, remember, show, stopReading],
  )

  /** Takes in what the server says. The latest upload is shown unless this page has one of its own in hand. */
  const adopt = useCallback(
    (answer: SoundcloudStatus, target: SoundcloudServer) => {
      setStatus((before) => (sameData(before, answer) ? before : answer))
      setServiceError(null)
      if (shownRef.current.own) return
      remember(answer.upload)
      show(answer.upload ? stageOf(answer.upload) : IDLE, false)
      // One that is still on its way, sent from another tab or before a reload, is read to its end.
      if (answer.upload && isActive(answer.upload.status)) void follow(target, answer.upload.uid)
      else stopReading()
    },
    [follow, remember, show, stopReading],
  )

  const refresh = useCallback(async () => {
    if (!server || !signedIn) return
    const turn = ++readsRef.current
    try {
      const answer = await asking(() => server.status())
      if (turn === readsRef.current) adopt(answer, server)
    } catch (error) {
      if (turn === readsRef.current && !lapsed(error)) setServiceError(sentence(error))
    }
  }, [server, signedIn, asking, adopt])

  // The status is read when there is somebody to read it for, and again when
  // it may have changed: the tab has the focus back, or the callback page, in
  // the tab SoundCloud's consent opened, says the account was connected.
  useEffect(() => {
    if (!server || !signedIn) {
      // An answer still on its way is for nobody now.
      readsRef.current += 1
      setStatus(null)
      setServiceError(null)
      if (!shownRef.current.own && (shownRef.current.stage !== IDLE || latestRef.current)) {
        stopReading()
        remember(null)
        show(IDLE, false)
      }
      return
    }
    const read = () => void refresh()
    read()
    window.addEventListener('focus', read)
    const channel = typeof BroadcastChannel === 'undefined' ? null : new BroadcastChannel(CHANNEL)
    channel?.addEventListener('message', read)
    return () => {
      window.removeEventListener('focus', read)
      channel?.close()
    }
  }, [server, signedIn, refresh, remember, show, stopReading])

  const disconnect = useCallback(async () => {
    if (!server) throw new Error(noServerNote(site, desktop))
    const answer = await asking(() => server.disconnect())
    // A status read still on its way is older than this.
    readsRef.current += 1
    adopt(answer, server)
  }, [server, site, desktop, asking, adopt])

  const draft = useCallback(async () => {
    if (!server || draftingRef.current) return
    draftingRef.current = true
    const typedSince = new Set<TextField>()
    typedSinceRef.current = typedSince
    setDrafting(true)
    setDraftError(null)
    // The draft stands for the piece it was asked about, whatever the piece is by the time it is back.
    const asked = factsRef.current
    try {
      const answer = await asking(() => server.draft(asked.facts, textRef.current))
      // A draft for a piece that has changed since is not shown, so nothing typed gives way to it.
      if (asked.key !== factsRef.current.key) return
      // Pressing Draft is what may replace typed text: only what was typed after the press stays.
      setTyped((before) => fieldsOf(before, (field) => typedSince.has(field)))
      setDrafted({ facts: asked.key, text: fieldsOf(answer, (field) => !typedSince.has(field)) })
    } catch (error) {
      if (!lapsed(error)) setDraftError(sentence(error))
    } finally {
      draftingRef.current = false
      setDrafting(false)
    }
  }, [server, asking])

  // Uploading -------------------------------------------------------------------------

  const upload = useCallback(
    async (options: UploadOptions = {}) => {
      if (!server || isRunning(shownRef.current.stage)) return
      // What goes up is what the panel shows at this press, whatever it shows by the time the cover is drawn.
      const chosen = options.sharing ?? sharingRef.current
      const words: TrackText = { ...textRef.current, tags: [...textRef.current.tags] }
      const picture = sceneRef.current()
      const source = fileRef.current

      let held = heldRef.current
      // A file that clips waits for Upload anyway. A plain press looks again: the fix is the master fader, and another export.
      if (held?.clipped && !options.allowClipping) held = null
      // An upload Rails has keeps the sharing it was made with, so a press that says otherwise is another upload.
      if (held?.transfer && held.transfer.sharing !== chosen) held = null
      // What is held is one file, and a file is its bytes: another export, or the other file of this one, is another upload.
      if (held && held.bytes !== source?.blob) held = null
      heldRef.current = held

      stopReading()
      try {
        if (held) {
          show({ kind: 'sending', sentBytes: held.transfer?.offset ?? 0, totalBytes: held.bytes.size }, true)
        } else {
          if (!source) throw new Error(EXPORT_FIRST)
          const overDb = overFullScaleDb(source.peak)
          held = {
            bytes: source.blob,
            type: source.blob.type,
            durationSec: source.durationSec,
            clipped: overDb > 0 && !options.allowClipping,
            asked: null,
            transfer: null,
          }
          heldRef.current = held
          setRendered({ durationSec: source.durationSec, overDb })
          if (held.clipped) {
            show({ kind: 'clipped', overDb }, true)
            return
          }
          show({ kind: 'sending', sentBytes: 0, totalBytes: held.bytes.size }, true)
        }
        const { bytes, type, durationSec } = held
        held.clipped = false

        if (!held.transfer) {
          // The piece goes up without a cover where this browser cannot make one.
          const jpeg = await coverFile(picture).catch(() => null)
          const form = JSON.stringify([words, chosen, picture])
          if (held.asked?.form !== form) held.asked = { uid: crypto.randomUUID(), form }
          const { uid } = held.asked
          const made = await asking(() =>
            server.create({
              uid,
              ...words,
              sharing: chosen,
              byteSize: bytes.size,
              contentType: type,
              durationSec,
              cover: jpeg,
            }),
          )
          // Rails answers a uid it knows with the upload it has: that must be the one this press asked for.
          if (made.sharing !== chosen) throw new Error('The server holds this upload with another sharing. Nothing was sent.')
          held.transfer = { uid: made.uid, sharing: chosen, offset: made.bytesReceived, sliceBytes: SLICE_BYTES }
          remember(made)
        }
        const { transfer } = held

        await sendSlices(
          (uid, offset, slice) => asking(() => server.sendSlice(uid, offset, slice)),
          bytes,
          transfer,
          (landed) => {
            if (landed) remember(landed)
            show({ kind: 'sending', sentBytes: transfer.offset, totalBytes: bytes.size }, true)
          },
        )

        // Rails has all of it: the file is let go, and what happens next is Rails' to say.
        // The upload a choice was made for is with Rails: each public upload is a fresh choice.
        heldRef.current = null
        setSharing('private')
        // A status read still on its way was asked before Rails had it all: it knows the upload before this one, or less of this one.
        readsRef.current += 1
        show({ kind: 'publishing' }, false)
        await follow(server, transfer.uid)
      } catch (error) {
        // A sign-in that lapsed or a server that was not reached says nothing against the file: it is held.
        const carriesOn = heldRef.current !== null && (lapsed(error) || passing(error))
        if (!carriesOn) {
          const made = heldRef.current?.transfer != null
          heldRef.current = null
          // An upload that was made and is given up takes its sharing with it.
          if (made) setSharing('private')
        }
        const why = carriesOn && passing(error) ? `${sentence(error)} ${CARRY_ON}` : sentence(error)
        show({ kind: 'failed', error: why }, true)
      }
    },
    [server, asking, follow, remember, setSharing, show, stopReading],
  )

  const canRetry =
    !shown.own &&
    latest !== null &&
    latest.canRetry &&
    (shown.stage.kind === 'failed' || shown.stage.kind === 'interrupted')
  const canRetryRef = useRef(canRetry)
  canRetryRef.current = canRetry

  const retry = useCallback(async () => {
    const failed = latestRef.current
    if (!server || !failed || !canRetryRef.current || isRunning(shownRef.current.stage)) return
    stopReading()
    show({ kind: 'publishing' }, true)
    try {
      const again = await asking(() => server.retry(failed.uid, textRef.current, sharingRef.current))
      // A status read still on its way is older than this: it has the upload as failed.
      readsRef.current += 1
      remember(again)
      setSharing('private')
      show(stageOf(again), false)
      if (isActive(again.status)) await follow(server, again.uid)
    } catch (error) {
      show({ kind: 'failed', error: sentence(error) }, false)
    }
  }, [server, asking, follow, remember, setSharing, show, stopReading])

  // Leaving the page while the audio is on its way to Rails stops it there.
  // Once Rails has it, the upload goes on without the page.
  const transferring = shown.own && shown.stage.kind === 'sending'
  useEffect(() => {
    if (!transferring) return
    const warn = (event: BeforeUnloadEvent) => {
      event.preventDefault()
      // Older browsers ask only when this is set.
      event.returnValue = true
    }
    window.addEventListener('beforeunload', warn)
    return () => window.removeEventListener('beforeunload', warn)
  }, [transferring])

  const service = useMemo(() => {
    if (!status) return null
    const { connection: _connection, upload: _upload, ...rest } = status
    return rest
  }, [status])

  return {
    available: server !== null,
    unavailable: server === null ? noServerNote(site, desktop) : null,
    site: server === null ? site : null,
    connectAt: server !== null && desktop ? site : null,
    signedIn,
    service,
    connection: status?.connection ?? null,
    serviceError,
    refresh,
    disconnect,
    text,
    authors,
    setText,
    drafting,
    draftError,
    draft,
    variation,
    setVariation,
    another,
    look,
    setLook,
    get scene() {
      return scene()
    },
    coverJpeg: coverJpegNow,
    file,
    sharing,
    setSharing,
    canSend: file !== null,
    stage: shown.stage,
    latest,
    rendered,
    canRetry,
    upload,
    retry,
  }
}
