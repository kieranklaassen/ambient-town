// The page's side of publishing a piece to the site's public place, in one
// hook: what the account has published there and how much it may hold, and a
// publish from the press to the piece's address. The panel and the agent's
// tools read the same thing here.
//
// The title, the description, the tags and the cover describe the piece and
// not where it goes, so they are the SoundCloud hook's, and this one reads
// them from it. What is here is the place's own: the list, the limits, the
// stage of a publish and the file held for it.
//
// A published piece is an MP3 of the piece as it was exported, never a
// render made for the publish: the export's own MP3, or, where the export
// wrote only the WAV, one written from that WAV at the press. Until the
// piece is exported nothing is sent. The page checks what it can before it
// writes an MP3 (the account's name, the count, the size the export's length
// gives), then announces the piece and sends the audio in slices; the server
// publishes it when it has counted the last byte. The server refuses
// whatever the page let through, so nothing here is the last word on a limit.
//
// A piece is published as one of two kinds (`kind`). The other is playable:
// the piece itself, as a save to a file writes it, which the browser of
// whoever opens its page plays live. It needs no export. The file is put
// together at the press from the piece as it stands, checked against the
// limits once its size is known, and sent the same way.
//
// The file is kept through every refusal and every failure: the next press
// carries on from the bytes the server holds. It is let go when the piece is
// published, and when the export it is of is no longer the page's, or the
// piece it was put together from has been changed.

import { useCallback, useEffect, useRef, useState } from 'react'

import { PLACE } from '@/lib/place'
import { formatDuration, overFullScaleDb, type RenderedFile } from '../export-file'
import { ServerError, messageOf } from '../saved-sessions'
import { WrongOffset } from '../soundcloud/server'
import type { TrackText } from '../soundcloud/track-text'
import { HOSTED_SITE, coverFile, lapsed, sameData, type Soundcloud, type UploadSite } from '../soundcloud/use-soundcloud'
import {
  MEGABYTE,
  MIN_SLICE_BYTES,
  MP3_BYTES_PER_SEC,
  NoRoom,
  SLICE_BYTES,
  SMALL_COVER_SIZE,
  type PieceKind,
  type PublishLimits,
  type PublishServer,
  type PublishUsed,
  type PublishedList,
  type PublishedPiece,
} from './server'

/**
 * Where a publish is, as the panel says it. `encoding` and `clipped` are
 * the page's own; `sending` is the announcement and then the audio on its
 * way to Rails; the last two are how it ended.
 */
export type PublishStage =
  | { kind: 'idle' }
  /** The MP3 is being written from the exported WAV. */
  | { kind: 'encoding' }
  /** The piece is being put together as its file, to be published as playable. */
  | { kind: 'packing' }
  /** The file is over full scale by `overDb`; nothing is sent until that is allowed. */
  | { kind: 'clipped'; overDb: number }
  | { kind: 'sending'; sentBytes: number; totalBytes: number }
  /** The piece is public: `piece.address` is its page. */
  | { kind: 'done'; piece: PublishedPiece }
  | { kind: 'failed'; error: string }

export interface PublishOptions {
  /**
   * Send the file that was held because it is over full scale: the panel's
   * Publish anyway. It allows that one file. When the piece has been
   * exported again by then, the press is a plain one.
   */
  allowClipping?: boolean
}

/** The page's last export of the piece, as a publish takes it. */
export interface PublishSource {
  /** The export's MP3, with what was measured of its sound; null while the export has only a WAV. */
  mp3: RenderedFile | null
  /** How long the exported sound is, in seconds: an MP3 still to be written is sized by it. */
  durationSec: number
  /**
   * Writes the MP3 from the exported WAV, the same sound, and keeps it with
   * the export's files. Throws what to tell the person when it cannot.
   */
  writeMp3: () => Promise<RenderedFile>
}

/** The piece on the field, as a playable publish takes it. */
export interface PlayableSource {
  /**
   * Which piece is on the field (`Arrangement.piece`): it goes up when
   * another takes its place. Edit marks start over with every piece, so a
   * file is a piece's only together with this.
   */
  field: number
  /**
   * The piece's edit mark (`Arrangement.editMark`). A file put together for
   * a publish is carried on with while the piece is the one it was put
   * together from and this is what it was put together at.
   */
  mark: number
  /** How long one pass of the piece's loop is, in seconds: what a playable piece gives as its length. */
  passSec: number
  /**
   * Puts the piece together as its file, with the audio of its recordings
   * and sounds, and says of which piece and at which edit mark it was read.
   * Throws what to tell the person when it cannot.
   */
  pack: () => Promise<{ bytes: Uint8Array; field: number; mark: number }>
}

interface UsePublishOptions {
  /**
   * The Rails app's endpoints for published pieces: the page's own site, or
   * in the desktop app the account's server through the shell. Null in a
   * build with no server, and in the desktop app until that server has answered.
   */
  server: PublishServer | null
  /** The site the account is on, where this page is not that site's: the desktop app's server, or the app's own. */
  site?: UploadSite
  /** This is the desktop app: it publishes through the account on that site. */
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
   * The place's side of the Publish page is on screen. The list is read the
   * first time it is, and from then on whenever the window comes back to the
   * front or the account's name changes: a page that never shows that side
   * asks the server nothing.
   */
  shown: boolean
  /** The page's last export of the piece: what is published as audio. Null until the piece is exported. */
  exported: PublishSource | null
  /** The piece on the field: what is published as playable. */
  piece: PlayableSource
  /** What the SoundCloud hook holds of the piece: the text and the cover's scene. */
  soundcloud: Pick<Soundcloud, 'text' | 'scene'>
}

export interface Publish {
  /** There is a server to publish through. */
  available: boolean
  /** Why nothing can be published from this build, and where it can; null where there is a server. */
  unavailable: string | null
  /** The site that publishes in this build's place; null where there is a server. */
  site: UploadSite | null
  /**
   * The site this page publishes through when it is no page of it: the one
   * the desktop app's account is on, where the piece then is. Null in a page
   * of the site itself, and where nothing publishes.
   */
  through: UploadSite | null
  signedIn: boolean
  /** The account's name as listeners see it; null when it has none, and until the list is read. */
  name: string | null
  /** How much the account may hold, and how much it holds; null until the list is read, and while signed out. */
  limits: PublishLimits | null
  used: PublishUsed | null
  /** What the account has published, newest first. */
  pieces: PublishedPiece[]
  /** Where the place is: its address as the server gives it, or on the site that publishes in or through this build's place. */
  place: string
  /** Why the list could not be read. */
  listError: string | null
  /** Reads the list again. */
  refresh: () => Promise<void>

  /**
   * Which kind a press of Publish publishes: the exported audio, or the
   * piece itself, to be played live. Audio until the other is chosen; the
   * choice is the page's, and is kept nowhere.
   */
  kind: PieceKind
  /**
   * Chooses the kind. Not while a publish runs: that one goes on as it was
   * pressed. A file held for the other kind is let go, and with it a
   * question about clipping and a failure, which were that file's.
   */
  setKind: (kind: PieceKind) => void

  stage: PublishStage
  /** A publish is putting its file together or sending: no other transfer is to start from this page meanwhile. */
  running: boolean
  /** The MP3 an audio publish sends; null while the piece is not exported, and while its export has only a WAV. */
  file: RenderedFile | null
  /**
   * A plain press of Publish writes the MP3 first: the kind is audio, the
   * piece is exported, and the export has only a WAV.
   */
  willEncode: boolean
  /**
   * What stands between this page and a publish, in a sentence that says
   * what to do about it; null when a press of Publish would start one. The
   * limits are part of it once the list has been read.
   */
  needs: string | null
  /**
   * Publishes the piece as the chosen kind, with the text and the cover as
   * they are at the call: the export's MP3, written first where the export
   * has none, or the piece's own file, put together first. Resolves when the
   * piece is published, when the publish has failed, or when it stopped on a
   * file that clips or one that is larger than the account can take. Does
   * nothing while one is running.
   */
  publish: (options?: PublishOptions) => Promise<void>
  /**
   * Takes a published piece down, by its uid. A piece that was already gone
   * counts as taken down. Throws the server's sentence when it could not.
   */
  unpublish: (uid: string) => Promise<void>
}

/** A file waiting to be published, an exported MP3 or the piece's own, and how far it has got. */
interface HeldFile {
  kind: PieceKind
  bytes: Blob
  durationSec: number
  wave: number[]
  /** The piece on the field and its edit mark a playable piece's file was put together at; null for an MP3. */
  of: { field: number; mark: number } | null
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

/** What a press would send: the export's MP3, one still to be written from its WAV, or the piece's own file. */
interface Sends {
  kind: PieceKind
  /** Audio, and nothing is exported: there is no file, and none can be written. */
  nothing: boolean
  /** The file's size; null while it is still to be written or put together. */
  bytes: number | null
  /** The MP3's name, when there is one. */
  name: string | null
  /** How long the exported sound is, in seconds: what an MP3 still to be written is sized by. */
  durationSec: number
  /** Rails has taken the piece in already, so its room was counted then. */
  announced: boolean
}

/**
 * What a press sends: the file `held` for it, else the export's MP3, else
 * one still to be written. A playable piece's file is known only once it
 * has been put together, which is at the press.
 */
function sendsOf(kind: PieceKind, held: HeldFile | null, exported: PublishSource | null, piece: PlayableSource): Sends {
  const announced = held?.transfer != null
  if (kind === 'playable') {
    return { kind, nothing: false, bytes: held?.bytes.size ?? null, name: null, durationSec: piece.passSec, announced }
  }
  const file = exported?.mp3 ?? null
  return {
    kind,
    nothing: exported === null,
    bytes: held?.bytes.size ?? file?.blob.size ?? null,
    name: file?.name ?? null,
    durationSec: exported?.durationSec ?? 0,
    announced,
  }
}

const IDLE: PublishStage = { kind: 'idle' }
const NO_PIECES: PublishedPiece[] = []

export const SIGNED_OUT = `Sign in to your account to publish on ${PLACE.name}.`
export const NO_NAME =
  'Listeners see your name beside a published piece, and your account has none yet. Give it one under Your name in Settings, then press Publish.'
/** What a playable publish says when another piece took the field before the one pressed for was put together. */
export const LEFT_BEFORE_PACKING =
  'Another piece took the field before this one was put together, so nothing was sent. Press Publish to publish the piece that is there now.'
/** What a publish says when the piece has not been exported: there is no file to send. */
export const EXPORT_FIRST = 'Nothing is exported yet. Export the piece first: what is published is the exported file.'
const NOT_PUBLISHED = 'The server has the whole file and did not publish it. Press Publish to try again.'
/** Added to why a transfer stopped, when the server was not reached and the next press sends the rest. */
const CARRY_ON = 'Press Publish to carry on.'

/**
 * What a build with no server says where Publish would be: where publishing
 * is done, and how the piece gets there. The desktop app shares the account
 * with the site, so a piece saved in it opens there; it says this only until
 * that site has answered it once, and publishes through the account after.
 */
export function publishNote(site: UploadSite = HOSTED_SITE, desktop = false): string {
  return desktop
    ? `Publishing is done on ${site.name} in a browser, signed in to your account. Save the piece here, open it there, export it and press Publish.`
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

/**
 * The held file, when a press carries on with it. A file that clips waits
 * for Publish anyway, and a plain press looks again: the fix is the master
 * fader, and another export. What is held is one file, and a file is its
 * bytes: it is carried on with while the export's MP3 is that file, and an
 * export made since is another publish. A playable piece's file is carried
 * on with while the piece is as it was when the file was put together: a
 * piece changed since is put together again. A file of the other kind than
 * the one chosen is not this press's.
 */
function carriedOn(
  kind: PieceKind,
  held: HeldFile | null,
  exported: PublishSource | null,
  piece: PlayableSource,
  allowClipping: boolean,
): HeldFile | null {
  if (held === null || held.kind !== kind) return null
  if (kind === 'playable') return held.of?.field === piece.field && held.of.mark === piece.mark ? held : null
  if (held.clipped && !allowClipping) return null
  return exported?.mp3?.blob === held.bytes ? held : null
}

/**
 * What stands between the account and a publish before an MP3 is written
 * or anything is sent, in a sentence; null when nothing does. The count and
 * the room go by the list as it was last read, and are left to the server
 * until it has been. An MP3 still to be written is sized by the export's
 * length at the MP3's bytes a second. A playable piece's file has no size
 * until it is put together, so its size is looked at then.
 */
function standsInTheWay(account: PublishedList | null, sends: Sends): string | null {
  if (account !== null && account.name === null) return NO_NAME
  const counted = account !== null && !sends.announced ? account : null
  if (counted !== null && counted.used.pieces >= counted.limits.pieces) {
    return `This account holds ${counted.used.pieces} pieces on ${PLACE.name}, which is the most it can. Take one down to make room for this one.`
  }
  if (sends.nothing) return EXPORT_FIRST
  if (counted === null) return null
  if (sends.kind === 'playable' && sends.bytes === null) return null

  const { limits, used } = counted
  const bytes = sends.bytes ?? Math.ceil(sends.durationSec * MP3_BYTES_PER_SEC)
  const left = Math.max(0, limits.bytes - used.bytes)
  if (bytes <= limits.pieceBytes && bytes <= left) return null

  const most = `a piece on ${PLACE.name} is ${megabytes(limits.pieceBytes)} at most`
  const room = `this account has ${megabytes(left)} left of its ${megabytes(limits.bytes)} on ${PLACE.name}`
  if (sends.kind === 'playable') {
    // The file is the piece with the audio of its recordings and sounds, which is what makes one large.
    const whole = `As a playable piece this is ${megabytes(bytes)}, with the audio of its recordings and sounds`
    return bytes > limits.pieceBytes
      ? `${whole}, and ${most}. Publish it as audio, or take recordings out of the piece.`
      : `${whole}, and ${room}. Take a piece down to make room.`
  }
  const what =
    sends.name !== null
      ? `${sends.name} is ${megabytes(bytes)}`
      : `At ${formatDuration(sends.durationSec)} the MP3 would be about ${megabytes(bytes)}`
  return bytes > limits.pieceBytes
    ? `${what}, and ${most}. Export the piece with fewer passes and publish that.`
    : `${what}, and ${room}. Take a piece down to make room.`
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
  exported,
  piece,
  soundcloud,
}: UsePublishOptions): Publish {
  const [list, setList] = useState<PublishedList | null>(null)
  const [listError, setListError] = useState<string | null>(null)
  const [kind, setKindState] = useState<PieceKind>('audio')
  const [stage, setStage] = useState<PublishStage>(IDLE)
  // The held file as the page last drew it: what the next press would do is said from this.
  const [kept, setKept] = useState<HeldFile | null>(null)
  // The place's side has been on screen: from then on the list is this page's to keep up.
  const [seen, setSeen] = useState(shown)
  if (shown && !seen) setSeen(true)

  const onSignedOutRef = useRef(onSignedOut)
  onSignedOutRef.current = onSignedOut
  const exportedRef = useRef(exported)
  exportedRef.current = exported
  const pieceRef = useRef(piece)
  pieceRef.current = piece
  // The kind as it was last chosen: a press reads it at once.
  const kindRef = useRef(kind)
  const signedInRef = useRef(signedIn)
  signedInRef.current = signedIn
  const textRef = useRef(soundcloud.text)
  textRef.current = soundcloud.text
  const sceneRef = useRef(soundcloud.scene)
  sceneRef.current = soundcloud.scene
  const listRef = useRef(list)
  const stageRef = useRef(stage)
  // The file the next press of Publish carries on with; null once the piece is published.
  const heldRef = useRef<HeldFile | null>(null)
  // Set as a press begins, before anything is waited for: the stage is a draw behind.
  const pressingRef = useRef(false)
  // Counts the reads of the list, so an answer that was overtaken is dropped.
  const readsRef = useRef(0)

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
  const keep = useCallback((held: HeldFile | null) => {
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
      // What is published is what the panel shows at this press, whatever it shows by the time the MP3 is written.
      const words: TrackText = { ...textRef.current, tags: [...textRef.current.tags] }
      const picture = sceneRef.current
      const source = exportedRef.current
      const playable = pieceRef.current
      // The kind is the one chosen at this press, whatever is chosen by the time the file is ready.
      const as = kindRef.current

      let held = carriedOn(as, heldRef.current, source, playable, allowClipping)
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
        const refusal = standsInTheWay(account, sendsOf(as, held, source, playable))
        if (refusal !== null) throw new Error(refusal)

        if (!held && as === 'playable') {
          show({ kind: 'packing' })
          const packed = await playable.pack()
          // Another piece took the field while this was read: the text and the cover of this press are
          // the piece's that left, and the file is of whichever was there when it was put together.
          if (packed.field !== playable.field) throw new Error(LEFT_BEFORE_PACKING)
          held = {
            kind: 'playable',
            bytes: new Blob([packed.bytes as BlobPart], { type: 'application/zip' }),
            durationSec: playable.passSec,
            // A piece that is played live has no one sound to draw.
            wave: [],
            of: { field: packed.field, mark: packed.mark },
            clipped: false,
            asked: null,
            transfer: null,
          }
          keep(held)
          // Its size is known only now. A file the account cannot take is kept, and the line under
          // Publish says why from it for as long as the piece is as it was: nothing has failed.
          if (standsInTheWay(listRef.current ?? account, sendsOf(as, held, source, playable)) !== null) {
            show(IDLE)
            return
          }
        }
        if (!held) {
          // The checks have passed, so there is an export: its MP3, or one written now from its WAV.
          let file = source?.mp3 ?? null
          if (!file) {
            show({ kind: 'encoding' })
            file = await source!.writeMp3()
          }
          const overDb = overFullScaleDb(file.peak)
          // A file that is new at this press has not been shown to clip: Publish anyway was said
          // of the one before it, so this one is measured and stops here when it is over.
          held = {
            kind: 'audio',
            bytes: file.blob,
            durationSec: file.durationSec,
            wave: file.wave,
            of: null,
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

        // An announcement stands for the kind, the text and the cover it was made with. With others
        // it is another piece: Rails is asked anew, and the unfinished one makes way for it there.
        const form = JSON.stringify([as, words, picture])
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
              kind: as,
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

        // The piece is public: the file is let go.
        keep(null)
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

  const setKind = useCallback(
    (next: PieceKind) => {
      if (pressingRef.current || kindRef.current === next) return
      kindRef.current = next
      setKindState(next)
      // What is held is a file of the other kind, and what the stage asks or says was of that file.
      if (heldRef.current) keep(null)
      const ended = stageRef.current.kind
      if (ended === 'clipped' || ended === 'failed') show(IDLE)
    },
    [keep, show],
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

  // The question about a file that clips is about that file. Once the export's MP3 is another, or
  // there is none, it is taken back: the next press looks at what is exported then.
  const exportedBytes = exported?.mp3?.blob ?? null
  useEffect(() => {
    const held = heldRef.current
    if (!held?.clipped || held.bytes === exportedBytes) return
    keep(null)
    if (stageRef.current.kind === 'clipped') show(IDLE)
  }, [exportedBytes, keep, show])

  // Leaving the page while the file is written or put together, or is on its way to Rails, stops it there.
  const running = stage.kind === 'encoding' || stage.kind === 'packing' || stage.kind === 'sending'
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
  const carried = carriedOn(kind, kept, exported, piece, false)
  const unavailable = server === null ? publishNote(site, desktop) : null
  const through = server !== null && desktop ? site : null
  const needs = unavailable ?? (!signedIn ? SIGNED_OUT : standsInTheWay(list, sendsOf(kind, carried, exported, piece)))

  return {
    available: server !== null,
    unavailable,
    site: server === null ? site : null,
    through,
    signedIn,
    name: list?.name ?? null,
    limits: list?.limits ?? null,
    used: list?.used ?? null,
    pieces: list?.pieces ?? NO_PIECES,
    // The server gives the place's whole address. Until it has, a page of the site names its own path,
    // and the desktop app, which is at no address of that site, the site's.
    place: list?.place || (server === null || through ? `${site.url}${PLACE.path}` : PLACE.path),
    listError,
    refresh,
    kind,
    setKind,
    stage,
    running,
    file: exported?.mp3 ?? null,
    willEncode: kind === 'audio' && exported !== null && exported.mp3 === null,
    needs,
    publish,
    unpublish,
  }
}
