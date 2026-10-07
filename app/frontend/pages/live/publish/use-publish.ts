// The page's side of publishing a piece to the site's public place, in one
// hook: what the account has published there and how much it may hold, and a
// publish from the press to the piece's address. The panel and the agent's
// tools read the same thing here.
//
// The title, the description, the tags, the cover and the file picked in the
// export panel describe the piece and not where it goes, so they are the
// SoundCloud hook's, and this one reads them from it. What is here is the
// place's own: the list, the limits, the stage of a publish and the file
// held for it.
//
// A published piece is an MP3 as the export writes it. The page checks what
// it can before it renders (the account's name, the count, the size the
// export's length gives), then announces the piece and sends the audio in
// slices; the server publishes it when it has counted the last byte. The
// server refuses whatever the page let through, so nothing here is the last
// word on a limit.
//
// The file is kept through every refusal and every failure: the next press
// sends it without rendering again, and carries on from the bytes the server
// holds. It is let go when the piece is published, when the piece on the
// field has changed, and when another file is picked.

import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import { PLACE } from '@/lib/place'
import { EXPORT_MIME, formatDuration, overFullScaleDb, type RenderedFile } from '../export-file'
import { exportLengthSec } from '../export-settings'
import { ServerError, messageOf } from '../saved-sessions'
import type { CoverPiece } from '../soundcloud/cover-art'
import { WrongOffset } from '../soundcloud/server'
import { pieceFacts, type TextPiece, type TrackText } from '../soundcloud/track-text'
import { HOSTED_SITE, coverFile, lapsed, sameData, type Soundcloud, type UploadSite } from '../soundcloud/use-soundcloud'
import {
  MEGABYTE,
  MIN_SLICE_BYTES,
  MP3_BYTES_PER_SEC,
  NoRoom,
  SLICE_BYTES,
  SMALL_COVER_SIZE,
  type PublishLimits,
  type PublishServer,
  type PublishUsed,
  type PublishedList,
  type PublishedPiece,
} from './server'

/**
 * Where a publish is, as the panel says it. `rendering` and `clipped` are
 * the page's own; `sending` is the announcement and then the audio on its
 * way to Rails; the last two are how it ended.
 */
export type PublishStage =
  | { kind: 'idle' }
  | { kind: 'rendering' }
  /** The file is over full scale by `overDb`; nothing is sent until that is allowed. */
  | { kind: 'clipped'; overDb: number }
  | { kind: 'sending'; sentBytes: number; totalBytes: number }
  /** The piece is public: `piece.address` is its page. */
  | { kind: 'done'; piece: PublishedPiece }
  | { kind: 'failed'; error: string }

export interface PublishOptions {
  /**
   * Send the file that was held because it is over full scale: the panel's
   * Publish anyway. It allows that one file. When another is picked by then,
   * or the piece has changed and is rendered anew, the press is a plain one.
   */
  allowClipping?: boolean
}

interface UsePublishOptions {
  /** The Rails app's endpoints for published pieces; null in a build with no server. */
  server: PublishServer | null
  /** With no server: the site that publishes. The desktop app's is the one its account is on. */
  site?: UploadSite
  /** With no server: this is the desktop app, whose saved pieces open on that site. */
  desktop?: boolean
  /** Somebody is signed in to the Rails app. */
  signedIn: boolean
  /**
   * The account's name as the page knows it; null for an account that has
   * none, and while nobody is signed in. A name that is another than it was
   * has the list read again: the name the panel shows and the checks go by
   * is the one the server gives with the list, not this one.
   */
  accountName: string | null
  /** A request was refused for want of a sign-in: the page is to show itself signed out. */
  onSignedOut: () => void
  /**
   * The place's side of the Upload panel is on screen. The list is read the
   * first time it is, and from then on whenever the window comes back to the
   * front or the account's name changes: a page that never shows that side
   * asks the server nothing.
   */
  shown: boolean
  /**
   * The piece as an MP3, rendered as the export panel is set but for the
   * kind of file: one export, kept in that panel and not saved. Throws what
   * to tell the person when it cannot.
   */
  render: (format: 'mp3') => Promise<RenderedFile>
  /** There is something to render: what turns Export on. */
  canRender: boolean
  /** The piece as the text is written from it, and as the cover is drawn from it: what the SoundCloud hook is given. */
  piece: TextPiece
  cover: CoverPiece
  /** What the SoundCloud hook holds of the piece: the text, the cover's scene and the file picked to go up. */
  soundcloud: Pick<Soundcloud, 'text' | 'scene' | 'file' | 'pickFile'>
}

export interface Publish {
  /** There is a server to publish through. */
  available: boolean
  /** Why nothing can be published from this build, and where it can; null where there is a server. */
  unavailable: string | null
  /** The site that publishes in this build's place; null where there is a server. */
  site: UploadSite | null
  signedIn: boolean
  /** The account's name as listeners see it; null when it has none, and until the list is read. */
  name: string | null
  /** How much the account may hold, and how much it holds; null until the list is read, and while signed out. */
  limits: PublishLimits | null
  used: PublishUsed | null
  /** What the account has published, newest first. */
  pieces: PublishedPiece[]
  /** Where the place is: its address as the server gives it, or on the site that publishes in this build's place. */
  place: string
  /** Why the list could not be read. */
  listError: string | null
  /** Reads the list again. */
  refresh: () => Promise<void>

  stage: PublishStage
  /** A publish is rendering or sending: no other transfer is to start from this page meanwhile. */
  running: boolean
  /**
   * A plain press of Publish renders the piece first: no MP3 is picked, and
   * no render of the piece as it is now is held from a press that stopped.
   */
  willRender: boolean
  /**
   * What stands between this page and a publish, in a sentence that says
   * what to do about it; null when a press of Publish would start one. The
   * limits are part of it once the list has been read.
   */
  needs: string | null
  /**
   * Publishes the picked MP3, or the piece as an MP3 rendered for it, with
   * the text and the cover as they are at the call. Resolves when the piece
   * is published, when the publish has failed, or when it stopped on a file
   * that clips. Does nothing while one is running.
   */
  publish: (options?: PublishOptions) => Promise<void>
  /**
   * Takes a published piece down, by its uid. A piece that was already gone
   * counts as taken down. Throws the server's sentence when it could not.
   */
  unpublish: (uid: string) => Promise<void>
}

/** A file waiting to be published, and how far it has got. */
interface HeldRender {
  bytes: Blob
  durationSec: number
  wave: number[]
  /** The exported file it is, when one was picked; null for a render of the piece. */
  picked: RenderedFile | null
  /** The piece it was rendered from, as the text and the cover have it. */
  piece: string
  /** It is over full scale and waits for Publish anyway. */
  clipped: boolean
  /**
   * The piece Rails was asked to make for it, and with what. Asked again
   * with the same text and cover, Rails answers with the piece it made the
   * first time: an answer that was lost on the way does not leave a second.
   */
  asked: { uid: string; form: string } | null
  /** The piece Rails made for it; null until it has, and when Rails has said it is gone. */
  transfer: Transfer | null
}

interface Transfer {
  uid: string
  /** How many bytes Rails has. */
  offset: number
  /** The size of a slice: halved when one fails, and kept at that. */
  sliceBytes: number
}

/** What a press would send: a file there is, or a render still to be made. */
interface Sends {
  /** The file's size; null when the piece is still to be rendered. */
  bytes: number | null
  /** The picked export's name, when that is the file. */
  picked: string | null
  /** Rails has taken the piece in already, so its room was counted then. */
  announced: boolean
}

/** What a press sends: the file `held` for it, else the picked `file`, else a render still to be made. */
function sendsOf(held: HeldRender | null, file: RenderedFile | null): Sends {
  return {
    bytes: held?.bytes.size ?? file?.blob.size ?? null,
    picked: file?.name ?? null,
    announced: held?.transfer != null,
  }
}

const IDLE: PublishStage = { kind: 'idle' }
const NO_PIECES: PublishedPiece[] = []

export const SIGNED_OUT = `Sign in to your account to publish on ${PLACE.name}.`
export const NO_NAME =
  'Listeners see your name beside a published piece, and your account has none yet. Give it one under Your name in Settings, then press Publish.'
export const NOTHING_TO_RENDER =
  'There is nothing to publish yet: start the sound, then paint a stroke, hold a note or play the chords.'
const NOT_PUBLISHED = 'The server has the whole file and did not publish it. Press Publish to try again.'
/** Added to why a transfer stopped, when the server was not reached and the next press sends the rest. */
const CARRY_ON = 'Press Publish to carry on.'

/**
 * What a build with no server says where Publish would be: where publishing
 * is done, and how the piece gets there. The desktop app shares the account
 * with the site, so a piece saved in it opens there.
 */
export function publishNote(site: UploadSite = HOSTED_SITE, desktop = false): string {
  return desktop
    ? `Publishing is done on ${site.name} in a browser, signed in to your account. Save the piece here, open it there and press Publish.`
    : `Publishing is done on ${site.name}, signed in to your account. This copy of the app has no server to send a piece through.`
}

/**
 * A size in megabytes of 1,048,576 bytes, which is how the limits count
 * them: `94 MB`, `3.4 MB`. The export panel's sizes count 1,000,000, as a
 * file browser does, and would not agree with a limit said here.
 */
export function megabytes(bytes: number): string {
  const mb = Math.max(0, bytes) / MEGABYTE
  // Under ten a tenth tells two sizes apart, and a whole number has no `.0`.
  return `${mb < 9.95 ? Number(mb.toFixed(1)) : Math.round(mb)} MB`
}

/**
 * The server was not reached, or fell over: nothing is wrong with what was
 * sent, and it can be sent again. A disk that refused the write (507) is not
 * that: the server has removed the piece, and says so.
 */
const passing = (error: unknown): boolean =>
  error instanceof ServerError && (error.status === 0 || (error.status >= 500 && error.status !== 507))

/** The picked file when it is what a publish sends: an MP3 goes up as it is, and a WAV is not used. */
export const pickedMp3 = (file: RenderedFile | null): RenderedFile | null =>
  file !== null && file.blob.type === EXPORT_MIME.mp3 ? file : null

/**
 * The held file, when a press carries on with it. A file that clips waits
 * for Publish anyway, and a plain press looks again: the fix is the master
 * fader. What is held is one file: another one picked, or the piece changed
 * since it was rendered, is another publish. A file is its bytes: a press on
 * its Upload in the export panel picks the same ones anew, and that is no
 * other file.
 */
function carriedOn(
  held: HeldRender | null,
  file: RenderedFile | null,
  pieceNow: string,
  allowClipping: boolean,
): HeldRender | null {
  if (held === null || (held.clipped && !allowClipping)) return null
  const same = file === null ? held.picked === null && held.piece === pieceNow : held.bytes === file.blob
  return same ? held : null
}

/**
 * What stands between the account and a publish before anything is rendered
 * or sent, in a sentence; null when nothing does. The count and the room go
 * by the list as it was last read, and are left to the server until it has
 * been. A render is sized by the export's length at the MP3's bytes a second.
 */
function standsInTheWay(account: PublishedList | null, sends: Sends, canRender: boolean, passes: number): string | null {
  if (account !== null && account.name === null) return NO_NAME
  const counted = account !== null && !sends.announced ? account : null
  if (counted !== null && counted.used.pieces >= counted.limits.pieces) {
    return `This account holds ${counted.used.pieces} pieces on ${PLACE.name}, which is the most it can. Take one down to make room for this one.`
  }
  if (sends.bytes === null && !canRender) return NOTHING_TO_RENDER
  if (counted === null) return null

  const { limits, used } = counted
  const lengthSec = exportLengthSec(passes)
  const bytes = sends.bytes ?? Math.ceil(lengthSec * MP3_BYTES_PER_SEC)
  const left = Math.max(0, limits.bytes - used.bytes)
  if (bytes <= limits.pieceBytes && bytes <= left) return null

  const most = `a piece on ${PLACE.name} is ${megabytes(limits.pieceBytes)} at most`
  const room = `this account has ${megabytes(left)} left of its ${megabytes(limits.bytes)} on ${PLACE.name}`
  if (sends.bytes === null) {
    return bytes > limits.pieceBytes
      ? `At ${formatDuration(lengthSec)} the piece would be about ${megabytes(bytes)}, and ${most}. Set fewer passes in the export panel, then press Publish.`
      : `The piece would be about ${megabytes(bytes)}, and ${room}. Take a piece down to make room, or set fewer passes in the export panel.`
  }
  if (sends.picked !== null) {
    return bytes > limits.pieceBytes
      ? `${sends.picked} is ${megabytes(bytes)}, and ${most}. Export the piece with fewer passes and publish that.`
      : `${sends.picked} is ${megabytes(bytes)}, and ${room}. Take a piece down to make room.`
  }
  return bytes > limits.pieceBytes
    ? `The render is ${megabytes(bytes)}, and ${most}. Set fewer passes in the export panel, then press Publish.`
    : `The render is ${megabytes(bytes)}, and ${room}. Take a piece down to make room, then press Publish.`
}

/**
 * Puts the bytes Rails does not have yet, a slice at a time, and answers
 * with what Rails last said of the piece: published, once the last byte is
 * in. Rails says how many bytes it has when a slice lands somewhere else,
 * and the next one starts there. A slice that does not get through is sent
 * again from the same offset at half the size: a slow line needs smaller
 * ones. `sent` hears of every slice that landed.
 */
async function sendSlices(
  put: (uid: string, offset: number, bytes: Blob) => Promise<PublishedPiece>,
  bytes: Blob,
  transfer: Transfer,
  sent: () => void,
): Promise<PublishedPiece | null> {
  let said: PublishedPiece | null = null
  while (transfer.offset < bytes.size) {
    const end = Math.min(bytes.size, transfer.offset + transfer.sliceBytes)
    try {
      said = await put(transfer.uid, transfer.offset, bytes.slice(transfer.offset, end))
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
    sent()
  }
  return said
}

/**
 * What the account has published and may hold, and the publish of the piece
 * on the field. A publish carries on when the panel is closed: it belongs to
 * the page, not to the panel.
 */
export function usePublish({
  server,
  site = HOSTED_SITE,
  desktop = false,
  signedIn,
  accountName,
  onSignedOut,
  shown,
  render,
  canRender,
  piece,
  cover,
  soundcloud,
}: UsePublishOptions): Publish {
  const [list, setList] = useState<PublishedList | null>(null)
  const [listError, setListError] = useState<string | null>(null)
  const [stage, setStage] = useState<PublishStage>(IDLE)
  // The held file as the page last drew it: what the next press would do is said from this.
  const [kept, setKept] = useState<HeldRender | null>(null)
  // The place's side has been on screen: from then on the list is this page's to keep up.
  const [seen, setSeen] = useState(shown)
  if (shown && !seen) setSeen(true)

  const onSignedOutRef = useRef(onSignedOut)
  onSignedOutRef.current = onSignedOut
  const renderRef = useRef(render)
  renderRef.current = render
  const canRenderRef = useRef(canRender)
  canRenderRef.current = canRender
  const signedInRef = useRef(signedIn)
  signedInRef.current = signedIn
  const textRef = useRef(soundcloud.text)
  textRef.current = soundcloud.text
  const sceneRef = useRef(soundcloud.scene)
  sceneRef.current = soundcloud.scene
  const pickedRef = useRef(soundcloud.file)
  pickedRef.current = soundcloud.file
  const pickFileRef = useRef(soundcloud.pickFile)
  pickFileRef.current = soundcloud.pickFile
  const passesRef = useRef(piece.passes)
  passesRef.current = piece.passes
  const listRef = useRef(list)
  const stageRef = useRef(stage)
  // The file the next press of Publish carries on with; null once the piece is published.
  const heldRef = useRef<HeldRender | null>(null)
  // Set as a press begins, before anything is waited for: the stage is a draw behind.
  const pressingRef = useRef(false)
  // Counts the reads of the list, so an answer that was overtaken is dropped.
  const readsRef = useRef(0)

  // The piece as the text and the cover have it: what a render of it stands for.
  // The facts are plain data: the same piece on another render is the same facts.
  const factsKey = JSON.stringify(pieceFacts(piece))
  const pieceKey = useMemo(() => JSON.stringify([factsKey, cover]), [factsKey, cover])
  const pieceKeyRef = useRef(pieceKey)
  pieceKeyRef.current = pieceKey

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
  const show = useCallback((next: PublishStage) => {
    if (sameData(stageRef.current, next)) return
    stageRef.current = next
    setStage(next)
  }, [])

  /** The one place the held file changes: the ref a press reads at once, and a copy for the page to draw from. */
  const keep = useCallback((held: HeldRender | null) => {
    heldRef.current = held
    setKept(held === null ? null : { ...held })
  }, [])

  /** Takes in the list as the server gave it; null when it is nobody's. */
  const takeIn = useCallback((answer: PublishedList | null) => {
    listRef.current = answer
    setList((before) => (sameData(before, answer) ? before : answer))
    if (answer !== null) setListError(null)
  }, [])

  // The list ------------------------------------------------------------------------

  const refresh = useCallback(async () => {
    if (!server || !signedInRef.current) return
    const turn = ++readsRef.current
    try {
      const answer = await asking(() => server.list())
      if (turn === readsRef.current) takeIn(answer)
    } catch (error) {
      if (turn === readsRef.current && !lapsed(error)) setListError(messageOf(error))
    }
  }, [server, asking, takeIn])

  // The list is read when the place's side is first on screen and there is
  // somebody to read it for, and again when it may have changed. The window
  // has the focus back, after a publish or a take-down in another tab. Or the
  // page knows another name for the account: one given in Settings, which is
  // a panel of this page, so no focus comes back to tell of it. The name is
  // not read here: that it changed is what runs this again.
  useEffect(() => {
    if (!server || !signedIn) {
      // An answer still on its way is for nobody now, and the list was the account's that has gone.
      readsRef.current += 1
      takeIn(null)
      setListError(null)
      return
    }
    if (!seen) return
    const read = () => void refresh()
    read()
    window.addEventListener('focus', read)
    return () => window.removeEventListener('focus', read)
  }, [server, signedIn, accountName, seen, refresh, takeIn])

  // Publishing ----------------------------------------------------------------------

  const publish = useCallback(
    async (options: PublishOptions = {}) => {
      if (!server || pressingRef.current) return
      pressingRef.current = true
      const allowClipping = options.allowClipping === true
      // What is published is what the panel shows at this press, whatever it shows by the time the render is done.
      const words: TrackText = { ...textRef.current, tags: [...textRef.current.tags] }
      const picture = sceneRef.current
      const file = pickedMp3(pickedRef.current)
      const pieceNow = pieceKeyRef.current

      let held = carriedOn(heldRef.current, file, pieceNow, allowClipping)
      // The pick it carries on under is the one that is let go once the piece is published.
      if (held) held.picked = file
      keep(held)

      try {
        if (!signedInRef.current) throw new Error(SIGNED_OUT)
        // The checks go by the list as it was last read. A press that comes before any read reads it first.
        let account = listRef.current
        if (account === null) {
          account = await asking(() => server.list())
          // A read still on its way was asked before this one.
          readsRef.current += 1
          takeIn(account)
        }
        const refusal = standsInTheWay(account, sendsOf(held, file), canRenderRef.current, passesRef.current)
        if (refusal !== null) throw new Error(refusal)

        if (!held) {
          let source = file
          if (!source) {
            show({ kind: 'rendering' })
            source = await renderRef.current('mp3')
          }
          const overDb = overFullScaleDb(source.peak)
          // A file that is new at this press has not been shown to clip: Publish anyway was said
          // of the one before it, so this one is measured and stops here when it is over.
          held = {
            bytes: source.blob,
            durationSec: source.durationSec,
            wave: source.wave,
            picked: file,
            piece: pieceNow,
            clipped: overDb > 0,
            asked: null,
            transfer: null,
          }
          keep(held)
          if (held.clipped) {
            show({ kind: 'clipped', overDb })
            return
          }
        }
        const { bytes, durationSec, wave } = held
        held.clipped = false
        show({ kind: 'sending', sentBytes: held.transfer?.offset ?? 0, totalBytes: bytes.size })

        // An announcement stands for the text and the cover it was made with. With others it is
        // another piece: Rails is asked anew, and the unfinished one makes way for it there.
        const form = JSON.stringify([words, picture])
        const asked = held.asked?.form === form ? held.asked : { uid: crypto.randomUUID(), form }
        if (asked !== held.asked) {
          held.asked = asked
          held.transfer = null
        }

        let said: PublishedPiece | null = null
        if (!held.transfer) {
          // The piece is published without covers where this browser cannot draw them.
          const covers = await Promise.all([coverFile(picture), coverFile(picture, SMALL_COVER_SIZE)]).catch(() => null)
          said = await asking(() =>
            server.announce({
              uid: asked.uid,
              ...words,
              byteSize: bytes.size,
              durationSec,
              wave,
              cover: covers?.[0] ?? null,
              coverSmall: covers?.[1] ?? null,
            }),
          )
          // Rails answers a uid it knows with the piece it has, and with how much of the audio it holds.
          held.transfer = { uid: said.uid, offset: said.bytesReceived, sliceBytes: SLICE_BYTES }
          show({ kind: 'sending', sentBytes: held.transfer.offset, totalBytes: bytes.size })
        }
        keep(held)
        const { transfer } = held

        const last = await sendSlices(
          (uid, offset, slice) => asking(() => server.sendSlice(uid, offset, slice)),
          bytes,
          transfer,
          () => show({ kind: 'sending', sentBytes: transfer.offset, totalBytes: bytes.size }),
        )
        said = last ?? said
        if (said?.status !== 'published') {
          // Where the piece stands is for Rails to say: the next press asks it again.
          held.transfer = null
          throw new Error(NOT_PUBLISHED)
        }

        // The piece is public: the file is let go, and a pick was for this one publish.
        keep(null)
        if (held.picked !== null && pickedRef.current === held.picked) pickFileRef.current(null)
        show({ kind: 'done', piece: said })
        await refresh()
      } catch (error) {
        const stopped = heldRef.current
        // A slice Rails refused outright means the piece is not there as this page has it: gone, or
        // removed for what the bytes were. The file stays, and the next press announces it again.
        if (stopped?.transfer && error instanceof ServerError && !lapsed(error) && !passing(error)) {
          stopped.transfer = null
        }
        if (stopped) keep(stopped)
        // A refusal for want of room says what the account holds now.
        if (error instanceof NoRoom && listRef.current) {
          readsRef.current += 1
          takeIn({ ...listRef.current, limits: error.limits, used: error.used })
        }
        const carriesOn = stopped !== null && passing(error)
        show({ kind: 'failed', error: carriesOn ? `${messageOf(error)} ${CARRY_ON}` : messageOf(error) })
      } finally {
        pressingRef.current = false
      }
    },
    [server, asking, keep, refresh, show, takeIn],
  )

  const unpublish = useCallback(
    async (uid: string) => {
      if (!server) throw new Error(publishNote(site, desktop))
      try {
        const answer = await asking(() => server.takeDown(uid))
        // A read still on its way is older than this.
        readsRef.current += 1
        takeIn(answer)
      } catch (error) {
        if (!(error instanceof ServerError && error.status === 404)) throw error
        // It was gone already, which is what was asked for. Its row goes now, whether or not the list can be read.
        const before = listRef.current
        const gone = before?.pieces.find((each) => each.uid === uid)
        if (before && gone) {
          takeIn({
            ...before,
            pieces: before.pieces.filter((each) => each !== gone),
            used: {
              pieces: Math.max(0, before.used.pieces - 1),
              bytes: Math.max(0, before.used.bytes - gone.byteSize),
            },
          })
        }
        await refresh()
      }
      // The address of a piece that is gone is not shown as where it is.
      const ended = stageRef.current
      if (ended.kind === 'done' && ended.piece.uid === uid) show(IDLE)
    },
    [server, site, desktop, asking, refresh, show, takeIn],
  )

  // Leaving the page while the audio is rendered or on its way to Rails loses it.
  const running = stage.kind === 'rendering' || stage.kind === 'sending'
  useEffect(() => {
    if (!running) return
    const warn = (event: BeforeUnloadEvent) => {
      event.preventDefault()
      // Older browsers ask only when this is set.
      event.returnValue = true
    }
    window.addEventListener('beforeunload', warn)
    return () => window.removeEventListener('beforeunload', warn)
  }, [running])

  // What a plain press would do, as things stand.
  const file = pickedMp3(soundcloud.file)
  const carried = carriedOn(kept, file, pieceKey, false)
  const unavailable = server === null ? publishNote(site, desktop) : null
  const needs =
    unavailable ?? (!signedIn ? SIGNED_OUT : standsInTheWay(list, sendsOf(carried, file), canRender, piece.passes))

  return {
    available: server !== null,
    unavailable,
    site: server === null ? site : null,
    signedIn,
    name: list?.name ?? null,
    limits: list?.limits ?? null,
    used: list?.used ?? null,
    pieces: list?.pieces ?? NO_PIECES,
    place: server === null ? `${site.url}${PLACE.path}` : list?.place || PLACE.path,
    listError,
    refresh,
    stage,
    running,
    willRender: file === null && carried === null,
    needs,
    publish,
    unpublish,
  }
}
