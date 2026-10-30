// The Publish page's other side: the piece published on the site's own
// public place, where anyone can listen to it. It stands under the page's
// switch, cover and text (`../soundcloud/soundcloud-panel.tsx`) where the
// SoundCloud side would: what the account holds there and may hold, the
// choice between an audio piece, a playable one and one that is both, what
// a press would send, Publish with where it has got to, the address once the piece is
// public, and the pieces the account has published, each with a way to open
// it and to delete it. Everything it shows and changes is
// the page's one publish state (`use-publish.ts`), so a publish carries on
// when the panel is shut and the header's note says where it is.

import { useEffect, useState } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

import { PLACE } from '@/lib/place'
import { formatDuration } from '../export-file'
import { PanelNote } from '../header-panel'
import { SignInForm, messageOf } from '../session-controls'
import { isRunning, type Soundcloud } from '../soundcloud/use-soundcloud'
import { COPIED_MS, EXPORT_FIRST_NOTE, LINK, clipsBy } from '../upload-destination'
import type { SavedSessions } from '../use-saved-sessions'
import { useSwitchedOff } from '../use-station-notes'
import type { PublishedPiece } from './server'
import { EXPORT_FIRST, megabytes, type Publish, type PublishKind, type PublishStage } from './use-publish'

const SIGN_IN_LEAD = `Sign in to publish on ${PLACE.name}.`
const ANYONE = 'Anyone can listen to this and save the file.'
/** The same line for a playable piece: what is given away is the piece itself. */
const ANYONE_PLAYS = 'Anyone can play this and save the piece itself, with its recordings.'
/** And for a piece published as both: the recording and the piece itself are given away. */
const ANYONE_BOTH = 'Anyone can play this or listen to it, and save the recording and the piece itself, with its recordings.'
const NO_NAME =
  'Listeners see your name beside a published piece, and your account has none yet. Give it one in Settings, Account, Your name.'
/** What Publish and Publish anyway say of themselves while an upload runs. */
const WAITS_FOR_UPLOAD =
  'An upload is running, and one transfer goes from this page at a time. This waits until it has ended.'

/** What each stage of a publish is called, wherever it is shown. */
const STAGE_WORDS: Record<PublishStage['kind'], string> = {
  idle: '',
  encoding: 'Writing the MP3',
  packing: 'Putting the piece together',
  clipped: 'Clips',
  sending: 'Sending',
  done: 'Published',
  failed: 'Failed',
}

/** What a stage is called, with how much has gone while the audio is on its way to the server. */
function stageWords(stage: PublishStage): string {
  if (stage.kind !== 'sending') return STAGE_WORDS[stage.kind]
  return `${STAGE_WORDS.sending} ${megabytes(stage.sentBytes)} of ${megabytes(stage.totalBytes)}`
}

/**
 * Where a link of this side opens and what stays: a new tab of the site's
 * own page, or, from the desktop app, which is no page of the site, the
 * person's browser.
 */
const opensIn = (publish: Pick<Publish, 'through'>): { where: string; stays: string } =>
  publish.through
    ? { where: 'in your browser', stays: 'This window stays as it is' }
    : { where: 'in a new tab', stays: 'This page stays as it is' }

/** What Open says of itself, on the piece just published and on each row of the list. */
const opensPage = (title: string, publish: Pick<Publish, 'through'>): string => {
  const { where, stays } = opensIn(publish)
  return `Opens the page of “${title}” on ${PLACE.name} ${where}, as anyone sees it. ${stays}, and what is playing carries on.`
}

/** What a published piece called "Playable" is, wherever the panel says it. */
const PLAYED_LIVE =
  'the piece itself, played live in the browser of whoever opens its page. It goes on by itself from scene to scene, and they can go to a scene, move Energy, Space and Tone, take sounds out and play cues, and change nothing of it'

/** A playable piece that was published with its audio beside it: published as both. */
const hasAudioBeside = (piece: PublishedPiece): boolean => piece.kind === 'playable' && piece.audioByteSize !== null

/** What goes with a published piece when it is deleted, before "and its covers". */
const filesOf = (piece: PublishedPiece): string =>
  piece.kind !== 'playable' ? 'audio' : hasAudioBeside(piece) ? 'file, its audio' : 'file'

const KINDS: readonly { kind: PublishKind; label: string; title: string; info: string }[] = [
  {
    kind: 'audio',
    label: 'Audio',
    title: 'Audio',
    info: 'Publishes a recording: the exported MP3, which sounds the same every time it is played.',
  },
  {
    kind: 'playable',
    label: 'Playable',
    title: 'Playable',
    info: `Publishes ${PLAYED_LIVE}. It needs no export: what is published is the piece as it stands when Publish is pressed, with its recordings and audio files. That gives the piece away whole, since anyone can save it and open it in Ambient Town.`,
  },
  {
    kind: 'both',
    label: 'Both',
    title: 'Both',
    info: `Publishes one piece that is both: the piece itself, played live on its page, with the exported MP3 beside it for whoever would rather listen. ${PLACE.name}’s list and the radio play the recording. It needs the export, as Audio does, and gives the piece away whole, as Playable does.`,
  },
]

/**
 * The choice of what is published: a recording, the piece itself to be
 * played live, or the two as one piece. It is held while a publish runs,
 * which goes on as it was pressed.
 */
function KindSwitch({ publish }: { publish: Publish }) {
  return (
    <div className="al-bar flex h-5 border-b border-al-border" role="radiogroup" aria-label="What is published">
      {KINDS.map((entry) => {
        const chosen = publish.kind === entry.kind
        return (
          <button
            key={entry.kind}
            type="button"
            role="radio"
            aria-checked={chosen}
            onClick={() => publish.setKind(entry.kind)}
            disabled={publish.running}
            className={`al-cell flex-1 last:border-r-0 ${chosen ? 'al-cell--on' : ''}`}
            data-testid={`publish-kind-${entry.kind}`}
            {...infoProps(
              entry.title,
              `${entry.info}${chosen ? ' Chosen now.' : ''}${publish.running ? ' A publish is running, and goes on as it was pressed: this waits until it has ended.' : ''}`,
            )}
          >
            {entry.label}
          </button>
        )
      })}
    </div>
  )
}

/**
 * What a press of Publish sends. For audio: the export's MP3, or a line
 * saying that one is written from the exported WAV first, and nothing while
 * the piece is not exported. For a playable piece: a line saying that it is
 * the piece as it stands. For both: a line saying that the two go as one
 * piece, over what audio shows.
 */
function Source({ publish }: { publish: Publish }) {
  if (publish.kind === 'playable') {
    return (
      <PanelNote testId="publish-source">
        The piece as it stands is published, not a recording: its strokes, sounds and scenes, with its recordings
        and audio files. Whoever opens it plays it live. Nothing is exported for it.
      </PanelNote>
    )
  }
  return (
    <>
      {publish.kind === 'both' && (
        <PanelNote testId="publish-both">
          One piece is published that is both: the piece as it stands, with its recordings and audio files, for
          whoever opens it to play live, and the exported file beside it to listen to.
        </PanelNote>
      )}
      <ExportedFile publish={publish} />
    </>
  )
}

/** The export's MP3 as a publish sends it, or the line that says one is written first; nothing while nothing is exported. */
function ExportedFile({ publish }: { publish: Publish }) {
  const { file } = publish
  if (!file) {
    return publish.willEncode ? (
      <PanelNote testId="publish-source">
        The export is a WAV, and a published piece is an MP3. Publish writes the MP3 from it first: the same sound,
        its peaks kept a decibel under full scale as an exported MP3’s are.
      </PanelNote>
    ) : null
  }
  const facts = `${formatDuration(file.durationSec)} · ${megabytes(file.blob.size)}`
  return (
    <p
      className="flex h-5 min-w-0 items-center gap-1.5 border-b border-al-border px-1.5 text-[10px] text-al-muted"
      title={`${file.name} · ${facts}`}
      data-testid="publish-file"
      {...infoProps(
        'File to publish',
        'The exported MP3 that is published: exactly what was exported, measured and played back in this panel. To publish the piece another way, export it again.',
      )}
    >
      <span className="min-w-0 truncate text-al-text">{file.name}</span>
      <span className="shrink-0 font-mono tabular-nums">{facts}</span>
    </p>
  )
}

/** The address of the piece that was just published, with a way to open it and to copy it. */
function Address({ piece, publish }: { piece: PublishedPiece; publish: Pick<Publish, 'through'> }) {
  const [copied, setCopied] = useState(false)
  useEffect(() => {
    if (!copied) return
    const timer = setTimeout(() => setCopied(false), COPIED_MS)
    return () => clearTimeout(timer)
  }, [copied])

  function copy() {
    void navigator.clipboard?.writeText(piece.address).then(
      () => setCopied(true),
      // No clipboard here: the address is there to select.
      () => {},
    )
  }

  return (
    <>
      <PanelNote testId="publish-address">
        <span
          className="font-mono break-all text-al-text select-all"
          {...infoProps(
            'Address',
            `The page of “${piece.title}” on ${PLACE.name}, for anyone who has the address. It stays the same for as long as the piece is published. A click selects it, to copy.`,
          )}
        >
          {piece.address}
        </span>
      </PanelNote>
      <div className="al-bar flex h-5 border-b border-al-border">
        <a
          href={piece.address}
          target="_blank"
          rel="noopener noreferrer"
          className="al-cell flex-1"
          data-testid="publish-open"
          {...infoProps('Open', opensPage(piece.title, publish))}
        >
          Open
        </a>
        <button
          type="button"
          onClick={copy}
          className="al-cell flex-1 border-r-0"
          data-testid="publish-copy"
          {...infoProps('Copy', 'Copies the address of the piece, to send to someone or to post. Anyone who has it can listen.')}
        >
          {copied ? 'Copied' : 'Copy'}
        </button>
      </div>
    </>
  )
}

/**
 * What the account has published, newest first: each piece with its length
 * and the day it was published, a way to open its page, and Delete, which
 * asks first. A piece is deleted on its own page of the place as well, by the
 * account that is signed in there (`pages/public-pieces/delete.tsx`).
 */
function Published({ publish }: { publish: Publish }) {
  // The piece Delete is asking about, by its uid, and why the last one could not be deleted.
  const [asking, setAsking] = useState<string | null>(null)
  const [error, setError] = useState<string | null>(null)

  async function takeDown(piece: PublishedPiece) {
    setAsking(null)
    setError(null)
    try {
      await publish.unpublish(piece.uid)
    } catch (failure) {
      setError(messageOf(failure))
    }
  }

  if (publish.pieces.length === 0) return null
  return (
    <>
      <p className="al-heading flex h-5 items-center border-b border-al-border px-1.5 text-al-dim">Your published pieces</p>
      {error && (
        <PanelNote tone="error" testId="published-error">
          {error}
        </PanelNote>
      )}
      <ul aria-label="Your published pieces" data-testid="published-list">
        {publish.pieces.map((piece) =>
          asking === piece.uid ? (
            <li key={piece.uid} data-testid="published-ask">
              <PanelNote>
                “{piece.title}” comes off {PLACE.name}, and its address stops working. Delete it?
              </PanelNote>
              <div className="al-bar flex h-5 border-b border-al-border">
                <button
                  type="button"
                  onClick={() => void takeDown(piece)}
                  className="al-cell al-cell--on flex-1"
                  autoFocus
                  data-testid="published-yes"
                  {...infoProps(
                    'Delete',
                    `Removes “${piece.title}” from ${PLACE.name}, with its ${filesOf(piece)} and its covers. Its address stops working at once. This cannot be undone: published again, the piece has a new address.`,
                  )}
                >
                  Delete
                </button>
                <button
                  type="button"
                  onClick={() => setAsking(null)}
                  className="al-cell w-[60px] border-r-0"
                  data-testid="published-cancel"
                  {...infoProps('Cancel', `Leaves the piece on ${PLACE.name}, at the address it has.`)}
                >
                  Cancel
                </button>
              </div>
            </li>
          ) : (
            <li key={piece.uid} data-testid="published-piece">
              <div className="al-bar flex h-5">
                <span className="flex min-w-0 flex-1 items-center px-1.5 text-al-text" title={piece.title}>
                  <span className="truncate">{piece.title}</span>
                </span>
                <a
                  href={piece.address}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="al-cell w-10 border-l"
                  aria-label={`Open ${piece.title}`}
                  data-testid="published-open"
                  {...infoProps('Open', opensPage(piece.title, publish))}
                >
                  Open
                </a>
                <button
                  type="button"
                  onClick={() => setAsking(piece.uid)}
                  aria-label={`Delete ${piece.title}`}
                  className="al-cell w-[60px] border-r-0 hover:text-al-danger"
                  data-testid="published-take-down"
                  {...infoProps(
                    'Delete',
                    `Deletes “${piece.title}” from ${PLACE.name}, after asking: its page, its ${filesOf(piece)} and its covers are removed, and its address stops working. It cannot be undone.`,
                  )}
                >
                  Delete
                </button>
              </div>
              <p className="flex h-5 items-center border-b border-al-border px-1.5 font-mono text-[9px] text-al-dim tabular-nums">
                {/* A playable piece goes on for as long as it is listened to: it has a kind where a recording has a length, and both where it has a recording beside it. */}
                {piece.kind !== 'playable'
                  ? formatDuration(piece.durationSec)
                  : hasAudioBeside(piece)
                    ? `Playable · ${formatDuration(piece.durationSec)}`
                    : 'Playable'}
                {piece.publishedOn === null ? '' : ` · ${piece.publishedOn}`}
              </p>
            </li>
          ),
        )}
      </ul>
    </>
  )
}

/**
 * Why Publish cannot be pressed, or null when it can: the line shown under
 * the button, where there is one, and what the button says of itself. The
 * name is said in the line above the button.
 */
function heldBack({
  off,
  uploading,
  running,
  nameless,
  needs,
}: {
  /** The line and the info text of Publish switched off on a remote; null on a station that plays. */
  off: { text: string; info: string } | null
  /** An upload to SoundCloud runs. */
  uploading: boolean
  /** A publish runs. */
  running: boolean
  /** The account has no name for listeners to see. */
  nameless: boolean
  /** What else stands between the page and a publish, as the page's publish state says it. */
  needs: string | null
}): { note: string | null; info: string } | null {
  if (off) return { note: off.text, info: off.info }
  if (uploading) return { note: 'An upload is running.', info: WAITS_FOR_UPLOAD }
  if (running) return { note: 'A publish is running.', info: 'A publish is running. This waits until it has ended.' }
  if (nameless) return { note: null, info: NO_NAME }
  if (needs === EXPORT_FIRST) {
    return {
      note: EXPORT_FIRST_NOTE,
      info: 'Nothing is exported yet, so there is no file to publish. Export the piece first, under Export in this panel: what is published is the exported file, as it was set and heard there.',
    }
  }
  if (needs !== null) return { note: needs, info: needs }
  return null
}

interface PublishPanelProps {
  /** The page's publish state: everything this side shows and changes. */
  publish: Publish
  /** The page's SoundCloud state: an upload that runs holds a publish back. */
  soundcloud: Pick<Soundcloud, 'stage'>
  /** The account's side of the page: this side asks for the sign-in with the form Save uses. */
  sessions: SavedSessions
  /** How far the MP3 that is being written for a publish has got, 0 to 1; null while none is. */
  encodeProgress: number | null
}

/**
 * What stands under the cover and the text while the panel is turned to the
 * site's public place, by where things are: no server, nobody signed in, or
 * the publish itself with the account's pieces under it.
 */
export default function PublishPanel({ publish, soundcloud, sessions, encodeProgress }: PublishPanelProps) {
  // On a remote nothing is sent from here: the line under Publish says where a piece is.
  const off = useSwitchedOff('upload')

  if (publish.unavailable !== null) {
    const site = publish.site
    return (
      <>
        <PanelNote testId="publish-unavailable">{publish.unavailable}</PanelNote>
        {site && (
          <a
            href={publish.place}
            target="_blank"
            rel="noopener noreferrer"
            className={`al-tab truncate ${LINK}`}
            data-testid="publish-site"
            {...infoProps(
              `Open ${PLACE.name}`,
              `Opens ${PLACE.name} on ${site.name} in your browser: the pieces people have published, for anyone to listen to. Publishing is done there, signed in to your account. This window stays as it is, and what is playing carries on.`,
            )}
          >
            Open {PLACE.name} on {site.name}
          </a>
        )}
      </>
    )
  }
  // The desktop app is no page of the site: it signs in to the account there, and publishes through it.
  const { through } = publish
  if (!publish.signedIn) {
    return through ? (
      <SignInForm
        sessions={sessions}
        lead={`Sign in to ${through.name} to publish on ${PLACE.name}.`}
        comes={`The sessions saved to your account come with it, and publishing on ${PLACE.name} through it.`}
      />
    ) : (
      <SignInForm sessions={sessions} lead={SIGN_IN_LEAD} />
    )
  }
  const opens = opensIn(publish)

  const { stage, limits, used, file } = publish
  // One transfer goes from a page at a time: while an upload runs, nothing is published.
  const uploading = isRunning(soundcloud.stage)
  // The list has been read, and the account it is of has no name for listeners to see.
  const nameless = limits !== null && publish.name === null
  const what = file ? `Puts ${file.name}` : 'Writes the MP3 from the exported WAV and puts it'
  const anyone = publish.kind === 'playable' ? ANYONE_PLAYS : publish.kind === 'both' ? ANYONE_BOTH : ANYONE
  const takeDown = 'Delete, in the list under it, removes it again.'
  const presses: Record<PublishKind, string> = {
    audio: `${what} on ${PLACE.name}, with the cover and the text above. Anyone can listen to it there and save the file. ${takeDown}`,
    playable: `Puts the piece itself on ${PLACE.name}, as it stands at this press, with the cover and the text above. Anyone can play it there, and save it whole with its recordings. ${takeDown}`,
    both: `Puts the piece itself on ${PLACE.name}, as it stands at this press, with ${file ? file.name : 'the MP3 written from the exported WAV'} beside it and the cover and the text above. Anyone can play it there or listen to it, and save both. ${takeDown}`,
  }
  const held = heldBack({ off, uploading, running: publish.running, nameless, needs: publish.needs })

  return (
    <>
      {limits && used && (
        <PanelNote testId="publish-room">
          {used.pieces} of {limits.pieces} pieces · {megabytes(used.bytes)} of {megabytes(limits.bytes)}
        </PanelNote>
      )}
      {publish.listError && (
        <PanelNote tone="error" testId="publish-list-error">
          {publish.listError}
        </PanelNote>
      )}
      <KindSwitch publish={publish} />
      <Source publish={publish} />
      <PanelNote testId="publish-as">
        {nameless ? NO_NAME : publish.name === null ? anyone : `${anyone} It is shown as by ${publish.name}.`}
      </PanelNote>
      <div className="al-bar flex h-5 border-b border-al-border">
        <button
          type="button"
          onClick={() => void publish.publish()}
          disabled={held !== null}
          className="al-cell al-cell--on flex-1 border-r-0"
          data-testid="publish-piece"
          {...infoProps('Publish', held?.info ?? presses[publish.kind])}
        >
          Publish
        </button>
      </div>
      {held?.note && <PanelNote testId="publish-piece-note">{held.note}</PanelNote>}

      <div
        className={`flex items-center gap-1.5 px-1.5 text-al-text ${
          stage.kind === 'idle' ? '' : 'h-5 border-b border-al-border'
        }`}
      >
        <span role="status" className="shrink-0" data-testid="publish-stage">
          {stageWords(stage)}
        </span>
        {stage.kind === 'encoding' && encodeProgress !== null && (
          <progress
            aria-label="How much of the MP3 is written"
            value={encodeProgress}
            max={1}
            className="al-sent min-w-0 flex-1"
            data-testid="publish-encoded"
          />
        )}
        {stage.kind === 'sending' && (
          <progress
            aria-label="How much of the piece the server has"
            value={stage.sentBytes}
            max={stage.totalBytes}
            className="al-sent min-w-0 flex-1"
            data-testid="publish-progress"
          />
        )}
      </div>

      {stage.kind === 'clipped' && (
        <>
          <PanelNote testId="publish-clipped">
            {file?.name ?? 'The exported file'} clips by {clipsBy(stage.overDb)}. Export again with the master
            lower, or publish it as it is.
          </PanelNote>
          <div className="al-bar flex h-5 border-b border-al-border">
            <button
              type="button"
              onClick={() => void publish.publish({ allowClipping: true })}
              disabled={uploading}
              className="al-cell flex-1 border-r-0"
              data-testid="publish-anyway"
              {...infoProps(
                'Publish anyway',
                uploading
                  ? WAITS_FOR_UPLOAD
                  : `Publishes the exported file as it is, clipping and all: anyone can then listen to it on ${PLACE.name} and save it. To mend it instead, lower the master and export again.`,
              )}
            >
              Publish anyway
            </button>
          </div>
        </>
      )}

      {stage.kind === 'done' && <Address piece={stage.piece} publish={publish} />}
      {stage.kind === 'failed' && (
        <PanelNote tone="error" testId="publish-error">
          {stage.error}
        </PanelNote>
      )}

      <a
        href={publish.place}
        target="_blank"
        rel="noopener noreferrer"
        className={`al-tab truncate ${LINK}`}
        data-testid="publish-place"
        {...infoProps(
          `Open ${PLACE.name}`,
          `Opens ${PLACE.name} ${opens.where}: the pieces people have published on ${through ? through.name : 'this site'}, newest first, for anyone to listen to. ${opens.stays}, and what is playing carries on.`,
        )}
      >
        Open {PLACE.name}
      </a>
      <Published publish={publish} />
    </>
  )
}

/** Where the header's notes say the rest is. */
const OPENS = 'Export, in the top bar, opens the panel, and Publish there shows it.'

/** What the top bar says of a stage while the panel is shut. */
function noteOf(stage: PublishStage): { text: string; info: string; error?: boolean } | null {
  switch (stage.kind) {
    case 'idle':
      return null
    case 'encoding':
    case 'packing':
    case 'sending': {
      const words = stageWords(stage)
      return {
        text: `Publish: ${words.charAt(0).toLowerCase()}${words.slice(1)}`,
        info: `Where the publish to ${PLACE.name} is. It carries on with the panel shut. ${OPENS}`,
      }
    }
    case 'clipped':
      return {
        text: `Clips by ${clipsBy(stage.overDb)}: open Export, Publish to publish it anyway`,
        info: `The exported file is over full scale, so nothing was sent. ${OPENS} Publish it as it is from there, or lower the master and export again.`,
      }
    case 'done':
      return {
        text: 'Published: the address is under Export, Publish',
        info: `The piece is on ${PLACE.name}, for anyone to ${stage.piece.kind !== 'playable' ? 'listen to' : hasAudioBeside(stage.piece) ? 'play or listen to' : 'play'}. ${OPENS} Its address is there.`,
      }
    case 'failed':
      return {
        text: stage.error,
        info: `Why the publish to ${PLACE.name} stopped. ${OPENS} Try again from there.`,
        error: true,
      }
  }
}

/**
 * The header's line about a publish while the panel does not show it: its
 * stage as it runs, and how it ended, until the panel is opened on the
 * place's side or another publish starts.
 */
export function PublishNote({ publish, panelOpen }: { publish: Publish; panelOpen: boolean }) {
  const { stage, running } = publish
  // A publish that ran while the panel was shut has an end nobody has looked at yet. A file
  // that clips stops a publish before it runs, and is this page's question for as long as it stands.
  const asks = stage.kind === 'clipped'
  const [unseen, setUnseen] = useState(false)
  useEffect(() => {
    if (panelOpen) setUnseen(false)
    else if (running || asks) setUnseen(true)
  }, [panelOpen, running, asks])

  // A piece too large to send with its own file stops with no stage of its own: the line under Publish
  // says why, and so does this one while nobody has looked.
  const refused = unseen && stage.kind === 'idle' ? publish.stopped : null
  const note =
    panelOpen || !(running || unseen)
      ? null
      : refused !== null
        ? { text: refused, info: `Why nothing was sent to ${PLACE.name}. ${OPENS}`, error: true }
        : noteOf(stage)
  if (!note) return null
  return (
    <p
      className={`truncate px-1.5 text-[10px] ${note.error ? 'text-al-danger' : 'text-al-muted'}`}
      title={note.text}
      role="status"
      data-testid="publish-note"
      {...infoProps('Publish', note.info)}
    >
      {note.text}
    </p>
  )
}
