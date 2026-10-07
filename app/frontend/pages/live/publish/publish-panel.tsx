// The Upload panel's other side: the piece published on the site's own
// public place, where anyone can listen to it. It stands under the panel's
// switch, cover and text (`../soundcloud/soundcloud-panel.tsx`) where the
// SoundCloud side would: what the account holds there and may hold, what a
// press would send, Publish with where it has got to, the address once the
// piece is public, and the pieces the account has published, each with a
// way to open it and to take it down. Everything it shows and changes is
// the page's one publish state (`use-publish.ts`), so a publish carries on
// when the panel is shut and the header's note says where it is.

import { useEffect, useState } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

import { PLACE } from '@/lib/place'
import { formatDuration } from '../export-file'
import { PanelNote } from '../header-panel'
import { SignInForm, messageOf } from '../session-controls'
import { isRunning, type Soundcloud } from '../soundcloud/use-soundcloud'
import type { SavedSessions } from '../use-saved-sessions'
import { useSwitchedOff } from '../use-station-notes'
import type { PublishedPiece } from './server'
import { megabytes, pickedMp3, type Publish, type PublishStage } from './use-publish'

/** How long Copy says Copied. */
const COPIED_MS = 1500

const LINK = 'text-al-text underline decoration-al-hairline underline-offset-2 hover:text-al-accent'

const SIGN_IN_LEAD = `Sign in to publish on ${PLACE.name}.`
const ANYONE = 'Anyone can listen to this and save the file.'
const NO_NAME =
  'Listeners see your name beside a published piece, and your account has none yet. Give it one in Settings, Account, Your name.'
/** What Publish and Publish anyway say of themselves while an upload runs. */
const WAITS_FOR_UPLOAD =
  'An upload is running, and one transfer goes from this page at a time. This waits until it has ended.'

/** What each stage of a publish is called, wherever it is shown. */
const STAGE_WORDS: Record<PublishStage['kind'], string> = {
  idle: '',
  rendering: 'Rendering',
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

/** How far over full scale a file is, as Export says it. */
const clipsBy = (overDb: number): string => `${overDb.toFixed(1)} dB`

/** What Open says of itself, on the piece just published and on each row of the list. */
const opensPage = (title: string): string =>
  `Opens the page of “${title}” on ${PLACE.name} in a new tab, as anyone sees it. This page stays as it is, and what is playing carries on.`

/**
 * What a press of Publish sends: the MP3 picked for it in the export panel,
 * with a way back to rendering, or a line saying that the piece is rendered
 * as an MP3 first. A render kept from a press that stopped is sent as it is.
 */
function Source({
  publish,
  soundcloud,
  renders,
  busy,
}: {
  publish: Publish
  soundcloud: Soundcloud
  renders: string
  busy: boolean
}) {
  const file = pickedMp3(soundcloud.file)
  if (!file) {
    const picked = soundcloud.file
    return (
      <PanelNote testId="publish-source">
        {!publish.willRender
          ? 'The MP3 rendered for this piece is kept: Publish sends it without rendering again.'
          : picked
            ? `${picked.name} is a WAV, and a published piece is an MP3. Publish renders the piece as an MP3, otherwise as Export is set: ${renders}.`
            : `Publish renders the piece as an MP3, otherwise as Export is set: ${renders}. To publish an MP3 you exported, press Upload on it in the Export panel.`}
      </PanelNote>
    )
  }
  const facts = `${formatDuration(file.durationSec)} · ${megabytes(file.blob.size)}`
  return (
    <div className="al-bar flex h-5 border-b border-al-border">
      <p
        className="flex min-w-0 flex-1 items-center gap-1.5 px-1.5 text-[10px] text-al-muted"
        title={`${file.name} · ${facts}`}
        data-testid="publish-file"
        {...infoProps(
          'File to publish',
          'The exported MP3 that is published, picked with its Upload in the Export panel: exactly what was exported and measured there. It is for one publish.',
        )}
      >
        <span className="min-w-0 truncate text-al-text">{file.name}</span>
        <span className="shrink-0 font-mono tabular-nums">{facts}</span>
      </p>
      <button
        type="button"
        onClick={() => soundcloud.pickFile(null)}
        disabled={busy}
        className="al-cell w-20 border-l border-r-0"
        data-testid="publish-file-clear"
        {...infoProps(
          'Render instead',
          `Lets the picked file go. Publish then renders the piece as an MP3, otherwise as Export is set: ${renders}.`,
        )}
      >
        Render
      </button>
    </div>
  )
}

/** The address of the piece that was just published, with a way to open it and to copy it. */
function Address({ piece }: { piece: PublishedPiece }) {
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
          {...infoProps('Open', opensPage(piece.title))}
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
 * and the day it was published, a way to open its page, and Take down, which
 * asks first.
 */
function Published({ publish }: { publish: Publish }) {
  // The piece Take down is asking about, by its uid, and why the last one could not be taken down.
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
      <p className="flex h-5 items-center border-b border-al-border px-1.5 text-al-dim">Your published pieces</p>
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
                “{piece.title}” comes off {PLACE.name}, and its address stops working. Take it down?
              </PanelNote>
              <div className="al-bar flex h-5 border-b border-al-border">
                <button
                  type="button"
                  onClick={() => void takeDown(piece)}
                  className="al-cell al-cell--on flex-1"
                  autoFocus
                  data-testid="published-yes"
                  {...infoProps(
                    'Take down',
                    `Removes “${piece.title}” from ${PLACE.name}, with its audio and its covers. Its address stops working at once. This cannot be undone: published again, the piece has a new address.`,
                  )}
                >
                  Take down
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
                  {...infoProps('Open', opensPage(piece.title))}
                >
                  Open
                </a>
                <button
                  type="button"
                  onClick={() => setAsking(piece.uid)}
                  aria-label={`Take down ${piece.title}`}
                  className="al-cell w-[60px] border-r-0 hover:text-al-danger"
                  data-testid="published-take-down"
                  {...infoProps(
                    'Take down',
                    `Takes “${piece.title}” off ${PLACE.name}, after asking: its page, its audio and its covers are removed, and its address stops working. It cannot be undone.`,
                  )}
                >
                  Take down
                </button>
              </div>
              <p className="flex h-5 items-center border-b border-al-border px-1.5 font-mono text-[9px] text-al-dim tabular-nums">
                {formatDuration(piece.durationSec)}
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
  if (needs !== null) return { note: needs, info: needs }
  return null
}

interface PublishPanelProps {
  /** The page's publish state: everything this side shows and changes. */
  publish: Publish
  /** The page's SoundCloud state, which holds what describes the piece: the file picked to go up, and an upload that runs. */
  soundcloud: Soundcloud
  /** The account's side of the page: this side asks for the sign-in with the form Save uses. */
  sessions: SavedSessions
  /** How Export is set but for the kind of file, in a few words: what a render for a publish will be, as an MP3. */
  renders: string
  /** How far the export that is running has got, 0 to 1; null while none is. */
  renderProgress: number | null
}

/**
 * What stands under the cover and the text while the panel is turned to the
 * site's public place, by where things are: no server, nobody signed in, or
 * the publish itself with the account's pieces under it.
 */
export default function PublishPanel({ publish, soundcloud, sessions, renders, renderProgress }: PublishPanelProps) {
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
  if (!publish.signedIn) return <SignInForm sessions={sessions} lead={SIGN_IN_LEAD} />

  const { stage, limits, used } = publish
  const file = pickedMp3(soundcloud.file)
  // One transfer goes from a page at a time: while an upload runs, nothing is published.
  const uploading = isRunning(soundcloud.stage)
  // The list has been read, and the account it is of has no name for listeners to see.
  const nameless = limits !== null && publish.name === null
  const what = file
    ? `Puts ${file.name}`
    : publish.willRender
      ? 'Renders the piece as an MP3 and puts it'
      : 'Puts the MP3 rendered for this piece'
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
      <Source publish={publish} soundcloud={soundcloud} renders={renders} busy={publish.running || uploading} />
      <PanelNote testId="publish-as">
        {nameless ? NO_NAME : publish.name === null ? ANYONE : `${ANYONE} It is shown as by ${publish.name}.`}
      </PanelNote>
      <div className="al-bar flex h-5 border-b border-al-border">
        <button
          type="button"
          onClick={() => void publish.publish()}
          disabled={held !== null}
          className="al-cell al-cell--on flex-1 border-r-0"
          data-testid="publish-piece"
          {...infoProps(
            'Publish',
            held?.info ??
              `${what} on ${PLACE.name}, with the cover and the text above. Anyone can listen to it there and save the file. Take down, in the list under it, removes it again.`,
          )}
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
        {stage.kind === 'rendering' && renderProgress !== null && (
          <progress
            aria-label="How much of the piece is rendered"
            value={renderProgress}
            max={1}
            className="al-sent min-w-0 flex-1"
            data-testid="publish-rendered"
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
            {file
              ? `${file.name} clips by ${clipsBy(stage.overDb)}. Export again with the master lower, or publish it as it is.`
              : `The render clips by ${clipsBy(stage.overDb)}. Lower the master and press Publish, or publish it as it is.`}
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
                  : `Publishes the file as it is, clipping and all, without rendering again: anyone can then listen to it on ${PLACE.name} and save it. To mend it instead, lower the master and press Publish.`,
              )}
            >
              Publish anyway
            </button>
          </div>
        </>
      )}

      {stage.kind === 'done' && <Address piece={stage.piece} />}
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
          `Opens ${PLACE.name} in a new tab: the pieces people have published on this site, newest first, for anyone to listen to. This page stays as it is, and what is playing carries on.`,
        )}
      >
        Open {PLACE.name}
      </a>
      <Published publish={publish} />
    </>
  )
}

/** What the top bar says of a stage while the panel is shut. */
function noteOf(stage: PublishStage): { text: string; info: string; error?: boolean } | null {
  switch (stage.kind) {
    case 'idle':
      return null
    case 'rendering':
    case 'sending': {
      const words = stageWords(stage)
      return {
        text: `Publish: ${words.charAt(0).toLowerCase()}${words.slice(1)}`,
        info: `Where the publish to ${PLACE.name} is. It carries on with the panel shut; Upload, in the status bar or in the menu on a small screen, opens it.`,
      }
    }
    case 'clipped':
      return {
        text: `Clips by ${clipsBy(stage.overDb)}: open Upload to publish it anyway`,
        info: 'The file for the publish is over full scale, so nothing was sent. Upload, in the status bar or in the menu on a small screen, opens the panel, to publish it as it is; or lower the master and publish again.',
      }
    case 'done':
      return {
        text: 'Published: open Upload for the address',
        info: `The piece is on ${PLACE.name}, for anyone to listen to. Upload, in the status bar or in the menu on a small screen, opens the panel, with its address.`,
      }
    case 'failed':
      return {
        text: stage.error,
        info: `Why the publish to ${PLACE.name} stopped. Upload, in the status bar or in the menu on a small screen, opens the panel, to try again.`,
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
  // A publish that ran while the panel was shut has an end nobody has looked at yet.
  const [unseen, setUnseen] = useState(false)
  useEffect(() => {
    if (panelOpen) setUnseen(false)
    else if (running) setUnseen(true)
  }, [panelOpen, running])

  const note = panelOpen || !(running || unseen) ? null : noteOf(stage)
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
