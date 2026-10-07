// The header's Upload cell and the panel under it: the cover and the text
// made from the piece, and, where there is a server and a SoundCloud account,
// the upload with where it has got to. Everything it shows and changes is the
// page's one SoundCloud state (`use-soundcloud.ts`), which the agent's tools
// use too, so an upload carries on when the panel is shut and the header's
// note says where it is.
//
// The piece goes to one of two places, and a switch at the top of the panel
// says which: the person's SoundCloud account, or the site's own public
// place (`../publish/publish-panel.tsx`). The cover and the text describe
// the piece and not where it goes, so they are the same on both sides.

import { useCallback, useEffect, useRef, useState } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

import { PLACE } from '@/lib/place'
import { formatDuration, formatFileSize, saveCover } from '../export-file'
import HeaderPanel, { PanelNote } from '../header-panel'
import PublishPanel from '../publish/publish-panel'
import type { Publish } from '../publish/use-publish'
import { csrfToken } from '../saved-sessions'
import { SignInForm, messageOf } from '../session-controls'
import type { SavedSessions } from '../use-saved-sessions'
import { useSwitchedOff } from '../use-station-notes'
import { paintCover, type CoverScene } from './cover-art'
import { CONNECTION_PATH, type Sharing, type SoundcloudConnection } from './server'
import {
  COVER_SIZE,
  DESCRIPTION_LIMIT,
  TAG_COUNT_LIMIT,
  TAG_LIMIT,
  TITLE_LIMIT,
  startOf,
  type TrackText,
} from './track-text'
import { COVER_SKIPPED, HOSTED_SITE, STAGE_WORDS, isRunning, type Soundcloud, type UploadStage } from './use-soundcloud'

/** The panel's width: fifteen cells. */
const PANEL_WIDTH = 300
/** The cover's side in the panel: seven cells, less the hairline under it. */
const COVER_VIEW = 139
/** How long Copy says Copied. */
const COPIED_MS = 1500
const MEGABYTE = 1024 * 1024

const SIGN_IN_LEAD = 'Sign in to upload to SoundCloud.'
const PUBLIC_NOTE = 'A public track cannot be made private again from here.'

const LINK = 'text-al-text underline decoration-al-hairline underline-offset-2 hover:text-al-accent'
const LABEL = 'flex h-5 w-[60px] shrink-0 items-center px-1.5 text-[10px] text-al-dim'

/** Where the Upload panel sends the piece: the person's SoundCloud account, or the site's public place. */
export type Destination = 'soundcloud' | 'place'

/** Where the side the person chose is remembered: in the browser, not in the piece. */
export const DESTINATION_KEY = 'ambient-live.upload-to'

const DESTINATIONS: readonly { destination: Destination; label: string; title: string; info: string }[] = [
  {
    destination: 'soundcloud',
    label: 'SoundCloud',
    title: 'SoundCloud',
    info: 'Turns the panel to your SoundCloud account: the piece goes up there as a track, private unless you say otherwise. The cover and the text are the same on both sides.',
  },
  {
    destination: 'place',
    label: PLACE.label,
    title: PLACE.title,
    info: `Turns the panel to ${PLACE.name}, the public place on this site: the piece is published there for anyone to listen to. The cover and the text are the same on both sides.`,
  },
]

/** What the cover and the text call where the piece goes, and what it is there. */
const WORDS: Record<Destination, { where: string; piece: string }> = {
  soundcloud: { where: 'SoundCloud', piece: 'track' },
  place: { where: PLACE.name, piece: 'piece' },
}

function readDestination(storage: Pick<Storage, 'getItem'> | null): Destination | null {
  try {
    const stored = storage?.getItem(DESTINATION_KEY)
    return stored === 'soundcloud' || stored === 'place' ? stored : null
  } catch {
    return null
  }
}

function storeDestination(storage: Pick<Storage, 'setItem'> | null, destination: Destination): void {
  try {
    storage?.setItem(DESTINATION_KEY, destination)
  } catch {
    // Full or blocked storage: the choice holds for this visit.
  }
}

/**
 * Which side the Upload panel is on, and the way to choose one. Until the
 * person has chosen, it is SoundCloud where an account is connected there
 * and the site's public place otherwise; a choice is kept in the browser and
 * holds from then on.
 */
export function useDestination(
  storage: Pick<Storage, 'getItem' | 'setItem'> | null,
  connected: boolean,
): [Destination, (destination: Destination) => void] {
  const [chosen, setChosen] = useState(() => readDestination(storage))
  const choose = useCallback(
    (destination: Destination) => {
      storeDestination(storage, destination)
      setChosen(destination)
    },
    [storage],
  )
  return [chosen ?? (connected ? 'soundcloud' : 'place'), choose]
}


const megabytes = (bytes: number): number => Math.round(bytes / MEGABYTE)

/** What a stage is called, with how much has gone while the audio is on its way to the server. */
function stageWords(stage: UploadStage): string {
  if (stage.kind !== 'sending') return STAGE_WORDS[stage.kind]
  return `${STAGE_WORDS.sending} ${megabytes(stage.sentBytes)} of ${megabytes(stage.totalBytes)} MB`
}

/** How far over full scale a file is, as Export says it. */
const clipsBy = (overDb: number): string => `${overDb.toFixed(1)} dB`

/** The tags as typed on one line, split at the commas, within what SoundCloud takes. */
function tagsFrom(line: string): string[] {
  return line
    .split(',')
    .map((tag) => startOf(tag.trim(), TAG_LIMIT).trim())
    .filter((tag) => tag.length > 0)
    .slice(0, TAG_COUNT_LIMIT)
}

/** The title, the description and the tags as plain text, a blank line between them. */
function plainText({ title, description, tags }: TrackText): string {
  return [title, description, tags.join(', ')].join('\n\n')
}

/** The cover as the panel shows it, painted again whenever the scene changes. */
function CoverCanvas({ scene, destination }: { scene: CoverScene; destination: Destination }) {
  const canvasRef = useRef<HTMLCanvasElement>(null)

  useEffect(() => {
    const canvas = canvasRef.current
    if (!canvas) return
    // The canvas has the screen's own pixels and the painter is told how
    // many: its shadows are measured in canvas pixels, so the context is
    // never scaled.
    const side = Math.round(COVER_VIEW * (window.devicePixelRatio || 1))
    canvas.width = side
    canvas.height = side
    // Where no canvas can be drawn on, the square stays empty and the rest of the panel works.
    const context = canvas.getContext('2d')
    if (context) paintCover(context, scene, side)
  }, [scene])

  return (
    <canvas
      ref={canvasRef}
      role="img"
      aria-label="Cover"
      className="block shrink-0 border-r border-al-border bg-al-sunken"
      style={{ width: COVER_VIEW, height: COVER_VIEW, boxSizing: 'content-box' }}
      data-testid="soundcloud-cover"
      {...infoProps(
        'Cover',
        `The cover of the ${WORDS[destination].piece}, drawn from the strokes on the field where they sit in time and in the room, in the colours of the theme, with the title on it. The same piece gives the same cover.`,
      )}
    />
  )
}

/** The cover beside what can be done with it: another one, and the file. */
function Cover({ soundcloud, destination }: { soundcloud: Soundcloud; destination: Destination }) {
  const [error, setError] = useState<string | null>(null)

  async function download() {
    setError(null)
    try {
      await saveCover(soundcloud.coverJpeg)
    } catch (failure) {
      setError(messageOf(failure))
    }
  }

  return (
    <div className="flex h-[140px] border-b border-al-border">
      <CoverCanvas scene={soundcloud.scene} destination={destination} />
      <div className="flex min-w-0 flex-1 flex-col">
        <button
          type="button"
          onClick={soundcloud.another}
          className="al-tab"
          data-testid="soundcloud-another"
          {...infoProps(
            'Another',
            'Draws a different cover from the same piece. The title and the rest of the text stay as they are.',
          )}
        >
          Another
        </button>
        <button
          type="button"
          onClick={() => void download()}
          className="al-tab"
          data-testid="soundcloud-download-cover"
          {...infoProps(
            'Download cover',
            `Saves the cover as a JPEG file, ${COVER_SIZE} pixels square, as it would go up to ${WORDS[destination].where}. Nothing is uploaded.`,
          )}
        >
          Download cover
        </button>
        {error && (
          <PanelNote tone="error" testId="soundcloud-cover-error">
            {error}
          </PanelNote>
        )}
      </div>
    </div>
  )
}

/** The tags on one line, split at the commas. */
function TagsField({
  tags,
  onChange,
  destination,
}: {
  tags: readonly string[]
  onChange: (tags: string[]) => void
  destination: Destination
}) {
  const { where, piece } = WORDS[destination]
  // What is being typed, until the field is left: a comma at the end is the start of the next tag.
  const [typing, setTyping] = useState<string | null>(null)
  return (
    <input
      type="text"
      aria-label="Tags"
      value={typing ?? tags.join(', ')}
      onChange={(event) => {
        setTyping(event.target.value)
        onChange(tagsFrom(event.target.value))
      }}
      onBlur={() => setTyping(null)}
      className="al-field"
      data-testid="soundcloud-tags"
      {...infoProps(
        'Tags',
        `The tags of the ${piece} on ${where}, separated by commas. A tag may be several words. Up to ${TAG_COUNT_LIMIT} tags of ${TAG_LIMIT} characters each.`,
      )}
    />
  )
}

/** The title, the description and the tags: the owner's to edit, each of them. */
function TextFields({
  soundcloud,
  focusTitle,
  destination,
}: {
  soundcloud: Soundcloud
  focusTitle: boolean
  destination: Destination
}) {
  const { text, setText } = soundcloud
  const { where, piece } = WORDS[destination]
  return (
    <>
      <div className="flex h-5 border-b border-al-border">
        <span className={LABEL}>Title</span>
        <input
          type="text"
          aria-label="Title"
          maxLength={TITLE_LIMIT}
          value={text.title}
          onChange={(event) => setText({ title: event.target.value })}
          className="al-field"
          data-autofocus={focusTitle ? '' : undefined}
          data-testid="soundcloud-title"
          {...infoProps(
            'Title',
            `The name of the ${piece} on ${where}, also set on the cover. It starts as the name of the session, or as the key and the day. Up to ${TITLE_LIMIT} characters.`,
          )}
        />
      </div>
      <div className="flex h-20 border-b border-al-border">
        <span className={LABEL}>Description</span>
        <textarea
          aria-label="Description"
          maxLength={DESCRIPTION_LIMIT}
          value={text.description}
          onChange={(event) => setText({ description: event.target.value })}
          className="al-field al-field--lines"
          data-testid="soundcloud-description"
          {...infoProps(
            'Description',
            `The text under the ${piece} on ${where}. It starts as the facts of the piece: its key, chords, instrument, sounds, length and seed. Up to ${DESCRIPTION_LIMIT} characters.`,
          )}
        />
      </div>
      <div className="flex h-5 border-b border-al-border">
        <span className={LABEL}>Tags</span>
        <TagsField tags={text.tags} onChange={(tags) => setText({ tags })} destination={destination} />
      </div>
    </>
  )
}

/** Who wrote the text as it stands. The model is named only when all of it is the model's. */
function authorOf({ authors }: Soundcloud): string {
  const all = [authors.title, authors.description, authors.tags]
  if (all.includes('owner')) return 'Edited by you'
  if (all.every((author) => author === 'model')) return 'Drafted by the model'
  return 'Written from the piece'
}

/** Who wrote the text, with Draft where there is a server to ask, and Copy. */
function TextActions({ soundcloud, destination }: { soundcloud: Soundcloud; destination: Destination }) {
  const { drafting, service } = soundcloud
  const [copied, setCopied] = useState(false)
  useEffect(() => {
    if (!copied) return
    const timer = setTimeout(() => setCopied(false), COPIED_MS)
    return () => clearTimeout(timer)
  }, [copied])

  function copy() {
    void navigator.clipboard?.writeText(plainText(soundcloud.text)).then(
      () => setCopied(true),
      // No clipboard here: the fields are there to select from.
      () => {},
    )
  }

  return (
    <>
      <div className="al-bar flex h-5 border-b border-al-border">
        <span
          className="flex min-w-0 flex-1 items-center px-1.5 text-[10px] text-al-muted"
          data-testid="soundcloud-author"
        >
          <span className="truncate">{authorOf(soundcloud)}</span>
        </span>
        {soundcloud.available && soundcloud.signedIn && (
          <button
            type="button"
            onClick={() => void soundcloud.draft()}
            disabled={drafting}
            className="al-cell w-[60px] border-l border-r-0"
            data-testid="soundcloud-draft"
            {...infoProps(
              'Draft',
              drafting
                ? 'Asking the model for a title, a description and tags. The text stays as it is until the answer is here.'
                : service && !service.draft
                  ? 'The server has no model key, so no draft can be written. The text written from the piece stays.'
                  : 'Asks the model the agent uses for a title, a description and tags written from the facts of the piece. They replace what is in the three fields, your own typing included.',
            )}
          >
            {drafting ? 'Drafting' : 'Draft'}
          </button>
        )}
        <button
          type="button"
          onClick={copy}
          className="al-cell w-[60px] border-l border-r-0"
          data-testid="soundcloud-copy"
          {...infoProps(
            'Copy',
            destination === 'place'
              ? 'Copies the title, the description and the tags as plain text, to paste anywhere. Nothing is uploaded.'
              : 'Copies the title, the description and the tags as plain text, to paste on SoundCloud or anywhere else. Nothing is uploaded.',
          )}
        >
          {copied ? 'Copied' : 'Copy'}
        </button>
      </div>
      {soundcloud.draftError && (
        <PanelNote tone="error" testId="soundcloud-draft-error">
          {soundcloud.draftError}
        </PanelNote>
      )}
    </>
  )
}

/**
 * Connect, as a form the browser posts in a new tab: SoundCloud's own page
 * asks for the approval there, and this page neither navigates nor reloads,
 * so what is playing carries on.
 */
function ConnectForm({ again }: { again: boolean }) {
  return (
    <form action={CONNECTION_PATH} method="post" target="_blank" data-testid="soundcloud-connect-form">
      {/* `hidden` as well as its type: it is nothing a person works. */}
      <input type="hidden" hidden name="authenticity_token" value={csrfToken()} />
      <div className="al-bar flex h-5 border-b border-al-border">
        <button
          type="submit"
          className="al-cell al-cell--on flex-1 border-r-0"
          data-testid="soundcloud-connect"
          {...infoProps(
            again ? 'Connect again' : 'Connect',
            again
              ? 'Opens SoundCloud in a new tab, where you approve Ambient Town for your account again. This page stays as it is, and what is playing carries on.'
              : 'Opens SoundCloud in a new tab, where you approve Ambient Town for your account. This page stays as it is, and what is playing carries on. The panel shows the account once it is connected.',
          )}
        >
          {again ? 'Connect again' : 'Connect'}
        </button>
      </div>
    </form>
  )
}

/** Which account is connected, and the way to let go of it. */
function AccountRow({ soundcloud, connection }: { soundcloud: Soundcloud; connection: SoundcloudConnection }) {
  const [error, setError] = useState<string | null>(null)
  const running = isRunning(soundcloud.stage)
  const { username, permalinkUrl } = connection

  async function disconnect() {
    setError(null)
    try {
      await soundcloud.disconnect()
    } catch (failure) {
      setError(messageOf(failure))
    }
  }

  return (
    <>
      <div className="al-bar flex h-5 border-b border-al-border">
        <p
          className="flex min-w-0 flex-1 items-center px-1.5 text-[10px] text-al-muted"
          data-testid="soundcloud-account"
        >
          {username === null ? (
            'Connected to SoundCloud'
          ) : (
            <span className="truncate">
              Connected as{' '}
              {permalinkUrl === null ? (
                username
              ) : (
                <a
                  href={permalinkUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  className={LINK}
                  data-testid="soundcloud-profile"
                  {...infoProps(username, 'Opens the profile of the connected SoundCloud account in a new tab.')}
                >
                  {username}
                </a>
              )}
            </span>
          )}
        </p>
        <button
          type="button"
          onClick={() => void disconnect()}
          disabled={running}
          className="al-cell w-20 border-l border-r-0"
          data-testid="soundcloud-disconnect"
          {...infoProps(
            'Disconnect',
            running
              ? 'An upload is running, so the account stays connected until it has ended.'
              : 'Forgets the SoundCloud sign-in the app holds for this account. Tracks already uploaded stay on SoundCloud, and Connect brings the account back.',
          )}
        >
          Disconnect
        </button>
      </div>
      {error && (
        <PanelNote tone="error" testId="soundcloud-disconnect-error">
          {error}
        </PanelNote>
      )}
    </>
  )
}

const SHARINGS: readonly { sharing: Sharing; label: string; info: string }[] = [
  {
    sharing: 'private',
    label: 'Private',
    info: 'Uploads the track so that only you can hear it. On SoundCloud you can share it or make it public later.',
  },
  {
    sharing: 'public',
    label: 'Public',
    info: 'Uploads the track for anyone to hear. It cannot be made private again from here, only on SoundCloud. The choice goes back to Private after each upload.',
  },
]

/** Under a transfer this page is not the one sending. */
const SENT_ELSEWHERE =
  'Sent from another tab, or from this one before it was reloaded. Nothing more goes from here: Upload starts over and takes its place.'

/** What holds a press back while a piece is on its way to the site's public place: one transfer goes from a page at a time. */
const PUBLISHING = {
  note: `A publish to ${PLACE.name} is running.`,
  info: `A publish to ${PLACE.name} is running, and one transfer goes from this page at a time. This waits until it has ended.`,
}

/** Why Upload cannot be pressed, or null when it can. */
function heldBack(soundcloud: Soundcloud, soundOn: boolean, publishing: boolean): { note: string; info: string } | null {
  if (isRunning(soundcloud.stage)) {
    return { note: 'An upload is running.', info: 'An upload is running. This waits until it has ended.' }
  }
  if (publishing) return PUBLISHING
  // A file that was exported is there to send, with the sound on or off.
  if (soundcloud.file !== null) return null
  if (!soundOn) {
    return {
      note: 'The sound is off. Start it to render the piece.',
      info: 'The sound is off, so the piece cannot be rendered. A click or a key anywhere on the page starts it.',
    }
  }
  if (!soundcloud.canRender) {
    return {
      note: 'There is nothing to render yet. Paint a stroke, hold a note or play the chords.',
      info: 'Nothing to upload yet. It needs something to render: a stroke that is not muted, a held note or the chords playing.',
    }
  }
  return null
}

/**
 * What goes up: the exported file picked for it in the export panel, with a
 * way back to rendering, or a line saying how the piece will be rendered.
 */
function Source({ soundcloud, renders }: { soundcloud: Soundcloud; renders: string }) {
  const { file } = soundcloud
  if (!file) {
    return (
      <PanelNote testId="soundcloud-source">
        Upload renders the piece as Export is set: {renders}. To send a file you exported, press Upload on it in the
        Export panel.
      </PanelNote>
    )
  }
  const facts = `${formatDuration(file.durationSec)} · ${formatFileSize(file.blob.size)}`
  return (
    <div className="al-bar flex h-5 border-b border-al-border">
      <p
        className="flex min-w-0 flex-1 items-center gap-1.5 px-1.5 text-[10px] text-al-muted"
        title={`${file.name} · ${facts}`}
        data-testid="soundcloud-file"
        {...infoProps(
          'File to upload',
          'The exported file that goes up, picked with its Upload in the Export panel: exactly what was exported and measured there. It is for one upload.',
        )}
      >
        <span className="min-w-0 truncate text-al-text">{file.name}</span>
        <span className="shrink-0 font-mono tabular-nums">{facts}</span>
      </p>
      <button
        type="button"
        onClick={() => soundcloud.pickFile(null)}
        disabled={isRunning(soundcloud.stage)}
        className="al-cell w-20 border-l border-r-0"
        data-testid="soundcloud-file-clear"
        {...infoProps(
          'Render instead',
          `Lets the picked file go. Upload then renders the piece as Export is set: ${renders}.`,
        )}
      >
        Render
      </button>
    </div>
  )
}

/** What goes up, Private or Public, Upload, and where the upload is: its stage, how much has gone, and how it ended. */
function UploadControls({
  soundcloud,
  soundOn,
  renders,
  publishing,
}: {
  soundcloud: Soundcloud
  soundOn: boolean
  renders: string
  /** A publish to the site's public place is running: nothing else is sent from the page meanwhile. */
  publishing: boolean
}) {
  const { stage, sharing, latest, file } = soundcloud
  const isPublic = sharing === 'public'
  // On a remote nothing is uploaded from here: the line under Upload says where a track is.
  const off = useSwitchedOff('upload')
  const held = off ? { note: off.text, info: off.info } : heldBack(soundcloud, soundOn, publishing)
  const what = file ? `Puts ${file.name}` : 'Renders the piece as Export is set and puts it'
  const elsewhere = stage.kind === 'sending' && stage.elsewhere === true
  const after = `It is never offered for download there.${elsewhere ? ' The transfer shown below makes way for it.' : ''}`

  return (
    <>
      <Source soundcloud={soundcloud} renders={renders} />
      <div className="al-bar flex h-5 border-b border-al-border" role="radiogroup" aria-label="Who can hear the track">
        {SHARINGS.map((entry) => (
          <button
            key={entry.sharing}
            type="button"
            role="radio"
            aria-checked={sharing === entry.sharing}
            onClick={() => soundcloud.setSharing(entry.sharing)}
            className={`al-cell flex-1 last:border-r-0 ${sharing === entry.sharing ? 'al-cell--on' : ''}`}
            data-testid={`soundcloud-${entry.sharing}`}
            {...infoProps(entry.label, `${entry.info}${sharing === entry.sharing ? ' Chosen now.' : ''}`)}
          >
            {entry.label}
          </button>
        ))}
      </div>
      {isPublic && <PanelNote testId="soundcloud-public-note">{PUBLIC_NOTE}</PanelNote>}
      <div className="al-bar flex h-5 border-b border-al-border">
        <button
          type="button"
          onClick={() => void soundcloud.upload()}
          disabled={held !== null}
          className="al-cell al-cell--on flex-1 border-r-0"
          data-testid="soundcloud-upload"
          {...infoProps(
            isPublic ? 'Upload publicly' : 'Upload',
            held?.info ??
              (isPublic
                ? `${what} on SoundCloud for anyone to hear, with the cover and the text above. ${after}`
                : `${what} on SoundCloud as a private track, with the cover and the text above. ${after}`),
          )}
        >
          {isPublic ? 'Upload publicly' : 'Upload'}
        </button>
      </div>
      {held && <PanelNote testId="soundcloud-upload-note">{held.note}</PanelNote>}

      <div
        className={`flex items-center gap-1.5 px-1.5 text-al-text ${
          stage.kind === 'idle' ? '' : 'h-5 border-b border-al-border'
        }`}
      >
        <span role="status" className="shrink-0" data-testid="soundcloud-stage">
          {stageWords(stage)}
        </span>
        {stage.kind === 'sending' && (
          <progress
            aria-label="How much of the piece the server has"
            value={stage.sentBytes}
            max={stage.totalBytes}
            className="al-sent min-w-0 flex-1"
            data-testid="soundcloud-progress"
          />
        )}
      </div>
      {elsewhere && <PanelNote testId="soundcloud-elsewhere">{SENT_ELSEWHERE}</PanelNote>}

      {stage.kind === 'clipped' && (
        <>
          <PanelNote testId="soundcloud-clipped">
            {file
              ? `${file.name} clips by ${clipsBy(stage.overDb)}. Export again with the master lower, or send it as it is.`
              : `The render clips by ${clipsBy(stage.overDb)}. Lower the master and press Upload, or send it as it is.`}
          </PanelNote>
          <div className="al-bar flex h-5 border-b border-al-border">
            <button
              type="button"
              onClick={() => void soundcloud.upload({ allowClipping: true })}
              disabled={publishing}
              className="al-cell flex-1 border-r-0"
              data-testid="soundcloud-upload-anyway"
              {...infoProps(
                'Upload anyway',
                publishing
                  ? PUBLISHING.info
                  : 'Sends the file as it is, clipping and all, without rendering again. To mend it instead, lower the master and render again.',
              )}
            >
              Upload anyway
            </button>
          </div>
        </>
      )}

      {stage.kind === 'done' && latest?.permalinkUrl && (
        <a
          href={latest.permalinkUrl}
          target="_blank"
          rel="noopener noreferrer"
          className={`al-tab truncate ${LINK}`}
          title={latest.title}
          data-testid="soundcloud-track"
          {...infoProps(
            'Track on SoundCloud',
            'Opens the track on SoundCloud in a new tab: the account\'s latest upload, by its title. Sharing it, editing it and deleting it are done there.',
          )}
        >
          Open “{latest.title}” on SoundCloud
        </a>
      )}
      {stage.kind === 'done' && latest?.cover === 'skipped' && (
        <PanelNote testId="soundcloud-cover-skipped">{COVER_SKIPPED}</PanelNote>
      )}

      {(stage.kind === 'failed' || stage.kind === 'interrupted') && (
        <PanelNote tone="error" testId="soundcloud-error">
          {stage.error}
        </PanelNote>
      )}
      {soundcloud.canRetry && (
        <div className="al-bar flex h-5 border-b border-al-border">
          <button
            type="button"
            onClick={() => void soundcloud.retry()}
            className="al-cell flex-1 border-r-0"
            data-testid="soundcloud-retry"
            {...infoProps(
              'Send again',
              stage.kind === 'interrupted'
                ? 'The track may already be on SoundCloud: look there first. Sends the file the server kept again, without rendering, with the text and the sharing as they are now.'
                : 'Sends the file the server kept again, without rendering, with the text and the sharing as they are now. The server keeps the file for a day.',
            )}
          >
            Send again
          </button>
        </div>
      )}
    </>
  )
}

/**
 * What stands where Upload would, by where things are: no server, nobody
 * signed in, no SoundCloud client on the server, no account connected, a
 * sign-in SoundCloud no longer takes, or the upload itself.
 */
function Service({
  soundcloud,
  sessions,
  soundOn,
  renders,
  publishing,
}: {
  soundcloud: Soundcloud
  sessions: SavedSessions
  soundOn: boolean
  renders: string
  publishing: boolean
}) {
  const { service, connection } = soundcloud
  if (soundcloud.unavailable !== null) {
    const site = soundcloud.site
    return (
      <>
        <PanelNote testId="soundcloud-unavailable">{soundcloud.unavailable}</PanelNote>
        {site && (
          <a
            href={site.url}
            target="_blank"
            rel="noopener noreferrer"
            className={`al-tab truncate ${LINK}`}
            data-testid="soundcloud-site"
            {...infoProps(
              `Open ${site.name}`,
              `Opens ${site.name} in your browser, where uploading to SoundCloud is done once you are signed in to your account. This window stays as it is, and what is playing carries on.`,
            )}
          >
            Open {site.name}
          </a>
        )}
      </>
    )
  }
  if (!soundcloud.signedIn) return <SignInForm sessions={sessions} lead={SIGN_IN_LEAD} />
  if (!service) {
    // The server has not said what it has: it is still being asked, or it would not say.
    return soundcloud.serviceError === null ? null : (
      <PanelNote tone="error" testId="soundcloud-service-error">
        {soundcloud.serviceError}
      </PanelNote>
    )
  }
  if (!service.configured) {
    return (
      <>
        <PanelNote testId="soundcloud-setup">{service.setup}</PanelNote>
        <PanelNote>Register this redirect address for the app on SoundCloud:</PanelNote>
        <PanelNote testId="soundcloud-redirect">
          <span
            className="font-mono break-all text-al-text select-all"
            {...infoProps(
              'Redirect address',
              'The address SoundCloud sends you back to after you approve the app. Register exactly this one for the app on SoundCloud. A click selects it, to copy.',
            )}
          >
            {service.redirectUri}
          </span>
        </PanelNote>
      </>
    )
  }
  if (!connection) {
    return (
      <>
        <PanelNote>Connect opens SoundCloud in a new tab to approve the app. This page stays as it is.</PanelNote>
        <ConnectForm again={false} />
      </>
    )
  }
  if (connection.needsReconnect) {
    return (
      <>
        <PanelNote testId="soundcloud-account">
          {connection.username === null
            ? 'SoundCloud no longer accepts the stored sign-in.'
            : `SoundCloud no longer accepts the sign-in for ${connection.username}.`}{' '}
          Connect again to go on uploading.
        </PanelNote>
        <ConnectForm again />
      </>
    )
  }
  return (
    <>
      <AccountRow soundcloud={soundcloud} connection={connection} />
      <UploadControls soundcloud={soundcloud} soundOn={soundOn} renders={renders} publishing={publishing} />
    </>
  )
}

/**
 * Upload beside a file in the export panel: that file is picked to go up,
 * and the page opens the Upload panel on it. Nothing is sent by this press.
 */
export function ExportUpload({
  soundcloud,
  format,
  onPick,
}: {
  soundcloud: Soundcloud
  format: 'wav' | 'mp3'
  onPick: () => void
}) {
  const running = isRunning(soundcloud.stage)
  return (
    <button
      type="button"
      onClick={onPick}
      disabled={running}
      className="al-cell w-10 border-r-0 px-0"
      data-testid={`export-upload-${format}`}
      {...infoProps(
        'Upload the file',
        running
          ? 'An upload to SoundCloud is running. This waits until it has ended.'
          : `Opens the Upload panel with this file picked to go up, to SoundCloud or to ${PLACE.name}: exactly what was exported and measured here, with the cover and the text of the piece. Nothing is sent until you press Upload or Publish there.`,
      )}
    >
      Upload
    </button>
  )
}

/** The switch at the top of the panel: which of its two destinations the piece goes to. */
function DestinationSwitch({
  destination,
  onDestination,
}: {
  destination: Destination
  onDestination: (destination: Destination) => void
}) {
  return (
    <div className="al-bar flex h-5 border-b border-al-border" role="radiogroup" aria-label="Where the piece goes">
      {DESTINATIONS.map((entry) => (
        <button
          key={entry.destination}
          type="button"
          role="radio"
          aria-checked={destination === entry.destination}
          onClick={() => onDestination(entry.destination)}
          className={`al-cell flex-1 last:border-r-0 ${destination === entry.destination ? 'al-cell--on' : ''}`}
          data-testid={`destination-${entry.destination}`}
          {...infoProps(entry.title, `${entry.info}${destination === entry.destination ? ' Chosen now.' : ''}`)}
        >
          {entry.label}
        </button>
      ))}
    </div>
  )
}

interface SoundcloudPanelProps {
  /** The page's SoundCloud state: everything the panel shows and changes. */
  soundcloud: Soundcloud
  /** The page's publishing to the site's public place: what the panel's other side shows and changes. */
  publish: Publish
  /** Which of the two the panel is on, and what the switch at its top calls (`useDestination`). */
  destination: Destination
  onDestination: (destination: Destination) => void
  /** The account's side of the page: the panel asks for the sign-in with the form Save uses. */
  sessions: SavedSessions
  open: boolean
  onOpenChange: (open: boolean) => void
  /** The audio is running: without it nothing can be rendered. */
  soundOn: boolean
  /** How Export is set, in a few words: what a render for an upload will be. */
  renders: string
  /** The same without the kind of file: a publish is an MP3 whatever Export is set to. */
  publishRenders: string
  /** How far the export that is running has got, 0 to 1; null while none is. */
  renderProgress: number | null
}

/**
 * The header's Upload cell and its panel. The switch, the cover and the text
 * are there in every state, since they need no SoundCloud and no account;
 * what stands under them is the chosen destination's, decided by where the
 * server and the account are.
 */
export default function SoundcloudPanel({
  soundcloud,
  publish,
  destination,
  onDestination,
  sessions,
  open,
  onOpenChange,
  soundOn,
  renders,
  publishRenders,
  renderProgress,
}: SoundcloudPanelProps) {
  const running = isRunning(soundcloud.stage)
  const name = destination === 'place' ? `Publish on ${PLACE.name}` : 'Upload to SoundCloud'
  return (
    <HeaderPanel
      open={open}
      onOpenChange={onOpenChange}
      label="Upload"
      title={`Upload the piece to SoundCloud or publish it on ${PLACE.name}, with a cover and text made from it`}
      cellClassName="w-10 border-l border-r-0 px-0 in-[.al-statusbar]:border-l-0"
      name={name}
      width={PANEL_WIDTH}
      align="right"
      testId="soundcloud"
      info={infoProps(
        'Upload',
        soundcloud.unavailable !== null
          ? `Opens the cover and the text made from the piece, to save and to copy. Uploading to SoundCloud is done on ${(soundcloud.site ?? HOSTED_SITE).name}, signed in to your account, and so is publishing on ${PLACE.name}.`
          : running
            ? 'An upload to SoundCloud is on its way. Opens the panel, which says where it is.'
            : publish.running
              ? `A piece is on its way to ${PLACE.name}. Opens the panel, which says where it is.`
              : `Opens the panel that puts the piece on your SoundCloud account or on ${PLACE.name}, the public place on this site: a cover drawn from the strokes, a title, a description and tags, then the upload and the link to it.`,
      )}
    >
      <p className="flex h-5 items-center border-b border-al-border px-1.5 text-al-dim">{name}</p>
      <DestinationSwitch destination={destination} onDestination={onDestination} />
      <Cover soundcloud={soundcloud} destination={destination} />
      {/* The sign-in is what a signed-out panel waits for, so the focus starts there and not in Title. */}
      <TextFields
        soundcloud={soundcloud}
        focusTitle={soundcloud.unavailable !== null || soundcloud.signedIn}
        destination={destination}
      />
      <TextActions soundcloud={soundcloud} destination={destination} />
      {destination === 'place' ? (
        <PublishPanel
          publish={publish}
          soundcloud={soundcloud}
          sessions={sessions}
          renders={publishRenders}
          renderProgress={renderProgress}
        />
      ) : (
        <Service
          soundcloud={soundcloud}
          sessions={sessions}
          soundOn={soundOn}
          renders={renders}
          publishing={publish.running}
        />
      )}
    </HeaderPanel>
  )
}

/** What the top bar says of a stage while the panel is shut. */
function noteOf(stage: UploadStage): { text: string; info: string; error?: boolean } | null {
  switch (stage.kind) {
    case 'idle':
      return null
    case 'rendering':
    case 'sending':
    case 'publishing': {
      const words = stageWords(stage)
      return {
        text: `Upload: ${words.charAt(0).toLowerCase()}${words.slice(1)}`,
        info: 'Where the upload to SoundCloud is. It carries on with the panel shut; Upload, in the status bar or in the menu on a small screen, opens it.',
      }
    }
    case 'clipped':
      return {
        text: `Clips by ${clipsBy(stage.overDb)}: open Upload to send it anyway`,
        info: 'The file for the upload is over full scale, so nothing was sent. Upload, in the status bar or in the menu on a small screen, opens the panel, to send it as it is; or lower the master and upload again.',
      }
    case 'done':
      return {
        text: 'Uploaded: open Upload for the link',
        info: 'The piece is on SoundCloud. Upload, in the status bar or in the menu on a small screen, opens the panel, with the link to the track.',
      }
    case 'failed':
      return {
        text: stage.error,
        info: 'Why the upload to SoundCloud stopped. Upload, in the status bar or in the menu on a small screen, opens the panel, to try again.',
        error: true,
      }
    case 'interrupted':
      return {
        text: 'Cut off: check SoundCloud before sending again',
        info: 'The upload was cut off after the audio had left for SoundCloud, so the track may or may not be there. Look on SoundCloud first; Upload, in the status bar or in the menu on a small screen, opens the panel, to send it again.',
      }
  }
}

/**
 * The header's line about an upload while the panel is shut: its stage as it
 * runs, and how it ended, until the panel is opened or another upload starts.
 */
export function SoundcloudNote({ soundcloud, panelOpen }: { soundcloud: Soundcloud; panelOpen: boolean }) {
  const { stage } = soundcloud
  const running = isRunning(stage)
  // An upload that ran while the panel was shut has an end nobody has looked
  // at yet. One that had ended before the page was opened is old news.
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
      data-testid="soundcloud-note"
      {...infoProps('Upload', note.info)}
    >
      {note.text}
    </p>
  )
}
