// The Publish page of the Export panel (`../export-panel.tsx`): the cover
// and the text made from the piece, and, where there is a server and a
// SoundCloud account, the upload with where it has got to. Everything it
// shows and changes is the page's one SoundCloud state (`use-soundcloud.ts`),
// which the agent's tools use too, so an upload carries on when the panel is
// shut and the header's note says where it is.
//
// The piece goes to one of two places, and a switch at the top of the page
// says which (`../upload-destination.tsx`): the person's SoundCloud account,
// or the site's own public place (`../publish/publish-panel.tsx`). The cover
// and the text describe the piece and not where it goes, so they are the same
// on both sides.
//
// What goes to either is a file the piece was exported to, so the page
// stands in the Export panel, after the export: until the piece is exported
// there is nothing to send, and the panel says so.

import { useEffect, useRef, useState } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

import { PLACE } from '@/lib/place'
import { formatDuration, formatFileSize, saveCover } from '../export-file'
import { PanelNote } from '../header-panel'
import PublishPanel from '../publish/publish-panel'
import type { Publish } from '../publish/use-publish'
import { csrfToken } from '../saved-sessions'
import { SignInForm, messageOf } from '../session-controls'
import {
  COPIED_MS,
  DestinationSwitch,
  EXPORT_FIRST_NOTE,
  LINK,
  clipsBy,
  type Destination,
} from '../upload-destination'
import type { SavedSessions } from '../use-saved-sessions'
import { useSwitchedOff } from '../use-station-notes'
import {
  COVER_GROUNDS,
  COVER_GROUND_WORDS,
  COVER_STYLES,
  COVER_STYLE_WORDS,
  COVER_TEXTURES,
  COVER_TEXTURE_WORDS,
  paintCover,
  type CoverScene,
} from './cover-art'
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
import {
  COVER_SKIPPED,
  STAGE_WORDS,
  isRunning,
  type Soundcloud,
  type UploadSite,
  type UploadStage,
} from './use-soundcloud'

/** The cover's side in the panel: seven cells, less the hairline under it. */
const COVER_VIEW = 139
const MEGABYTE = 1024 * 1024

const SIGN_IN_LEAD = 'Sign in to upload to SoundCloud.'
const PUBLIC_NOTE = 'A public track cannot be made private again from here.'

const LABEL = 'flex h-5 w-[60px] shrink-0 items-center px-1.5 text-[10px] text-al-dim'

/** What the cover and the text call where the piece goes, and what it is there. */
const WORDS: Record<Destination, { where: string; piece: string }> = {
  soundcloud: { where: 'SoundCloud', piece: 'track' },
  place: { where: PLACE.name, piece: 'piece' },
}

const megabytes = (bytes: number): number => Math.round(bytes / MEGABYTE)

/** What a stage is called, with how much has gone while the audio is on its way to the server. */
function stageWords(stage: UploadStage): string {
  if (stage.kind !== 'sending') return STAGE_WORDS[stage.kind]
  return `${STAGE_WORDS.sending} ${megabytes(stage.sentBytes)} of ${megabytes(stage.totalBytes)} MB`
}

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
    if (!context) return
    try {
      paintCover(context, scene, side)
    } catch (error) {
      // A cover that cannot be painted leaves its square as far as it got; the page stays.
      console.error('Ambient Town: the cover could not be painted', error)
    }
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
        `The cover of the ${WORDS[destination].piece}, drawn from the strokes on the field where they sit in time and in the room, in the colours of the theme, with the title on it. Style, Ground and Texture choose how. The same piece gives the same cover.`,
      )}
    />
  )
}

/**
 * One of the cover's two choices that stand under it, as a row of cells: the
 * name of the choice, then what can be chosen, the chosen one lit.
 */
function CoverChoice<Value extends string>({
  name,
  values,
  words,
  chosen,
  onChoose,
}: {
  name: 'Ground' | 'Texture'
  values: readonly Value[]
  words: Record<Value, { label: string; info: string }>
  chosen: Value
  onChoose: (value: Value) => void
}) {
  return (
    <div className="flex h-5 border-b border-al-border">
      <span className={LABEL}>{name}</span>
      <div className="al-bar flex min-w-0 flex-1" role="radiogroup" aria-label={`Cover ${name.toLowerCase()}`}>
        {values.map((value) => (
          <button
            key={value}
            type="button"
            role="radio"
            aria-checked={chosen === value}
            onClick={() => onChoose(value)}
            className={`al-cell flex-1 first:border-l last:border-r-0 ${chosen === value ? 'al-cell--on' : ''}`}
            data-testid={`cover-${name.toLowerCase()}-${value}`}
            {...infoProps(
              `${name}: ${words[value].label}`,
              `${words[value].info}${chosen === value ? ' Chosen now.' : ''} The browser remembers the choice for the next piece.`,
            )}
          >
            {words[value].label}
          </button>
        ))}
      </div>
    </div>
  )
}

/** The cover beside what can be done with it (another one, the file, its style), and its ground and texture under it. */
function Cover({ soundcloud, destination }: { soundcloud: Soundcloud; destination: Destination }) {
  const [error, setError] = useState<string | null>(null)
  const { look, setLook } = soundcloud

  async function download() {
    setError(null)
    try {
      await saveCover(soundcloud.coverJpeg)
    } catch (failure) {
      setError(messageOf(failure))
    }
  }

  return (
    <>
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
              'Draws a different cover from the same piece, in the same style on the same ground. The title and the rest of the text stay as they are.',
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
          <p className="al-heading flex h-5 shrink-0 items-center border-b border-al-border px-1.5 text-al-dim">Style</p>
          <div className="grid grid-cols-2" role="radiogroup" aria-label="Cover style">
            {COVER_STYLES.map((style, index) => (
              <button
                key={style}
                type="button"
                role="radio"
                aria-checked={look.style === style}
                onClick={() => setLook({ style })}
                className={`al-tab ${index % 2 === 0 ? 'border-r border-al-border' : ''} ${
                  look.style === style ? 'al-tab--on' : ''
                }`}
                data-testid={`cover-style-${style}`}
                {...infoProps(
                  `Style: ${COVER_STYLE_WORDS[style].label}`,
                  `${COVER_STYLE_WORDS[style].info}${look.style === style ? ' Chosen now.' : ''} The browser remembers the choice for the next piece.`,
                )}
              >
                {COVER_STYLE_WORDS[style].label}
              </button>
            ))}
          </div>
        </div>
      </div>
      <CoverChoice
        name="Ground"
        values={COVER_GROUNDS}
        words={COVER_GROUND_WORDS}
        chosen={look.ground}
        onChoose={(ground) => setLook({ ground })}
      />
      <CoverChoice
        name="Texture"
        values={COVER_TEXTURES}
        words={COVER_TEXTURE_WORDS}
        chosen={look.texture}
        onChoose={(texture) => setLook({ texture })}
      />
      {error && (
        <PanelNote tone="error" testId="soundcloud-cover-error">
          {error}
        </PanelNote>
      )}
    </>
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

/**
 * The way to the site, for what is only done there: a new tab in a browser,
 * and from the desktop app the person's own browser. The page stays.
 */
function SiteLink({ site, does }: { site: UploadSite; does: string }) {
  return (
    <a
      href={site.url}
      target="_blank"
      rel="noopener noreferrer"
      className={`al-tab truncate ${LINK}`}
      data-testid="soundcloud-site"
      {...infoProps(
        `Open ${site.name}`,
        `Opens ${site.name} in your browser, where ${does}. This window stays as it is, and what is playing carries on.`,
      )}
    >
      Open {site.name}
    </a>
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
function heldBack(soundcloud: Soundcloud, publishing: boolean): { note: string; info: string } | null {
  if (isRunning(soundcloud.stage)) {
    return { note: 'An upload is running.', info: 'An upload is running. This waits until it has ended.' }
  }
  if (publishing) return PUBLISHING
  if (soundcloud.file === null) {
    return {
      note: EXPORT_FIRST_NOTE,
      info: 'Nothing is exported yet, so there is no file to upload. Export the piece first, under Export in this panel: what goes up is the exported file, as it was set and heard there.',
    }
  }
  return null
}

/** The kinds of file an export writes, as the choice between them names them. */
const KIND_LABEL = { wav: 'WAV', mp3: 'MP3' } as const

/**
 * What goes up: the exported file, and, where the export wrote both kinds,
 * the choice between them. Nothing while the piece is not exported.
 */
function Source({
  soundcloud,
  kinds,
  onKind,
}: {
  soundcloud: Soundcloud
  kinds: readonly ('wav' | 'mp3')[]
  onKind: (kind: 'wav' | 'mp3') => void
}) {
  const { file } = soundcloud
  if (!file) return null
  const facts = `${formatDuration(file.durationSec)} · ${formatFileSize(file.blob.size)}`
  const running = isRunning(soundcloud.stage)
  return (
    <div className="al-bar flex h-5 border-b border-al-border">
      <p
        className="flex min-w-0 flex-1 items-center gap-1.5 px-1.5 text-[10px] text-al-muted"
        title={`${file.name} · ${facts}`}
        data-testid="soundcloud-file"
        {...infoProps(
          'File to upload',
          'The exported file that goes up: exactly what was exported, measured and played back in this panel. To send the piece another way, export it again.',
        )}
      >
        <span className="min-w-0 truncate text-al-text">{file.name}</span>
        <span className="shrink-0 font-mono tabular-nums">{facts}</span>
      </p>
      {kinds.length > 1 && (
        <div className="flex border-l border-al-border" role="radiogroup" aria-label="Which exported file goes up">
          {kinds.map((kind) => {
            const chosen = file.name.endsWith(`.${kind}`)
            return (
              <button
                key={kind}
                type="button"
                role="radio"
                aria-checked={chosen}
                onClick={() => onKind(kind)}
                disabled={running}
                className={`al-cell w-10 last:border-r-0 ${chosen ? 'al-cell--on' : ''}`}
                data-testid={`soundcloud-file-${kind}`}
                {...infoProps(
                  `Upload the ${KIND_LABEL[kind]}`,
                  `${
                    kind === 'wav'
                      ? 'Sends the exported WAV: every sample of the render. SoundCloud makes its own smaller copies from it.'
                      : 'Sends the exported MP3: a tenth of the size, for a slow line. It is the same sound.'
                  }${chosen ? ' Chosen now.' : ''}${running ? ' It is held while an upload is on its way.' : ''}`,
                )}
              >
                {KIND_LABEL[kind]}
              </button>
            )
          })}
        </div>
      )}
    </div>
  )
}

/** What goes up, Private or Public, Upload, and where the upload is: its stage, how much has gone, and how it ended. */
function UploadControls({
  soundcloud,
  kinds,
  onKind,
  publishing,
}: {
  soundcloud: Soundcloud
  kinds: readonly ('wav' | 'mp3')[]
  onKind: (kind: 'wav' | 'mp3') => void
  /** A publish to the site's public place is running: nothing else is sent from the page meanwhile. */
  publishing: boolean
}) {
  const { stage, sharing, latest, file } = soundcloud
  const isPublic = sharing === 'public'
  // On a remote nothing is uploaded from here: the line under Upload says where a track is.
  const off = useSwitchedOff('upload')
  const held = off ? { note: off.text, info: off.info } : heldBack(soundcloud, publishing)
  const what = `Puts ${file?.name ?? 'the exported file'}`
  const elsewhere = stage.kind === 'sending' && stage.elsewhere === true
  const after = `It is never offered for download there.${elsewhere ? ' The transfer shown below makes way for it.' : ''}`

  return (
    <>
      <Source soundcloud={soundcloud} kinds={kinds} onKind={onKind} />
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
            {file?.name ?? 'The exported file'} clips by {clipsBy(stage.overDb)}. Export again with the master
            lower, or send it as it is.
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
                  : 'Sends the exported file as it is, clipping and all. To mend it instead, lower the master and export again.',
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
                ? 'The track may already be on SoundCloud: look there first. Sends the file the server kept again, with the text and the sharing as they are now.'
                : 'Sends the file the server kept again, with the text and the sharing as they are now. The server keeps the file for a day.',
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
  kinds,
  onKind,
  publishing,
}: {
  soundcloud: Soundcloud
  sessions: SavedSessions
  kinds: readonly ('wav' | 'mp3')[]
  onKind: (kind: 'wav' | 'mp3') => void
  publishing: boolean
}) {
  const { service, connection } = soundcloud
  if (soundcloud.unavailable !== null) {
    const site = soundcloud.site
    return (
      <>
        <PanelNote testId="soundcloud-unavailable">{soundcloud.unavailable}</PanelNote>
        {site && (
          <SiteLink site={site} does="uploading to SoundCloud is done once you are signed in to your account" />
        )}
      </>
    )
  }
  // The desktop app is no page of the site: SoundCloud sends the person back to a browser there, so connecting is done there.
  const elsewhere = soundcloud.connectAt
  if (!soundcloud.signedIn) {
    return elsewhere ? (
      <SignInForm
        sessions={sessions}
        lead={`Sign in to ${elsewhere.name} to upload to SoundCloud.`}
        comes="The sessions saved to your account come with it, and uploading through the SoundCloud account connected there."
      />
    ) : (
      <SignInForm sessions={sessions} lead={SIGN_IN_LEAD} />
    )
  }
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
    return elsewhere ? (
      <>
        <PanelNote testId="soundcloud-connect-elsewhere">
          No SoundCloud account is connected. Connect one on {elsewhere.name} in a browser: sign in there, open
          Export, turn it to Publish and to SoundCloud, and press Connect. It shows here when you come back.
        </PanelNote>
        <SiteLink
          site={elsewhere}
          does="you connect your SoundCloud account, signed in: Export, Publish, SoundCloud, then Connect"
        />
      </>
    ) : (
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
          {elsewhere
            ? `Connect again on ${elsewhere.name} in a browser to go on uploading: Export, Publish, SoundCloud, then Connect again.`
            : 'Connect again to go on uploading.'}
        </PanelNote>
        {elsewhere ? (
          <SiteLink
            site={elsewhere}
            does="you connect your SoundCloud account again, signed in: Export, Publish, SoundCloud, then Connect again"
          />
        ) : (
          <ConnectForm again />
        )}
      </>
    )
  }
  return (
    <>
      <AccountRow soundcloud={soundcloud} connection={connection} />
      <UploadControls soundcloud={soundcloud} kinds={kinds} onKind={onKind} publishing={publishing} />
    </>
  )
}

interface PublishPageProps {
  /** The page's SoundCloud state: everything the SoundCloud side shows and changes. */
  soundcloud: Soundcloud
  /** The page's publishing to the site's public place: what the other side shows and changes. */
  publish: Publish
  /** Which of the two the page is on, and what the switch at its top calls (`useDestination`). */
  destination: Destination
  onDestination: (destination: Destination) => void
  /** The account's side of the page: the sign-in is asked for with the form Save uses. */
  sessions: SavedSessions
  /** The kinds of file the export wrote, in the order it wrote them: none while the piece is not exported. */
  kinds: readonly ('wav' | 'mp3')[]
  /** Chooses which of them goes to SoundCloud, where there are two. */
  onKind: (kind: 'wav' | 'mp3') => void
  /** How far the MP3 that is being written for a publish has got, 0 to 1; null while none is. */
  encodeProgress: number | null
}

/**
 * The Publish page of the Export panel, under the exported files. The
 * switch, the cover and the text are there in every state, since they need
 * no SoundCloud, no account and no export; what stands under them is the
 * chosen destination's, decided by where the server, the account and the
 * export are.
 */
export default function PublishPage({
  soundcloud,
  publish,
  destination,
  onDestination,
  sessions,
  kinds,
  onKind,
  encodeProgress,
}: PublishPageProps) {
  return (
    <>
      <DestinationSwitch destination={destination} onDestination={onDestination} />
      <Cover soundcloud={soundcloud} destination={destination} />
      {/* Where the page asks for a sign-in, the focus starts there; otherwise in the title, the first thing to look over. */}
      <TextFields
        soundcloud={soundcloud}
        focusTitle={soundcloud.unavailable !== null || soundcloud.signedIn}
        destination={destination}
      />
      <TextActions soundcloud={soundcloud} destination={destination} />
      {destination === 'place' ? (
        <PublishPanel publish={publish} soundcloud={soundcloud} sessions={sessions} encodeProgress={encodeProgress} />
      ) : (
        <Service
          soundcloud={soundcloud}
          sessions={sessions}
          kinds={kinds}
          onKind={onKind}
          publishing={publish.running}
        />
      )}
    </>
  )
}

/** Where the header's notes say the rest is. */
const OPENS = 'Export, in the top bar, opens the panel, and Publish there shows it.'

/** What the top bar says of a stage while the panel is shut. */
function noteOf(stage: UploadStage): { text: string; info: string; error?: boolean } | null {
  switch (stage.kind) {
    case 'idle':
      return null
    case 'sending':
    case 'publishing': {
      const words = stageWords(stage)
      return {
        text: `Upload: ${words.charAt(0).toLowerCase()}${words.slice(1)}`,
        info: `Where the upload to SoundCloud is. It carries on with the panel shut. ${OPENS}`,
      }
    }
    case 'clipped':
      return {
        text: `Clips by ${clipsBy(stage.overDb)}: open Export, Publish to send it anyway`,
        info: `The exported file is over full scale, so nothing was sent. ${OPENS} Send it as it is from there, or lower the master and export again.`,
      }
    case 'done':
      return {
        text: 'Uploaded: the link is under Export, Publish',
        info: `The piece is on SoundCloud. ${OPENS} The link to the track is there.`,
      }
    case 'failed':
      return {
        text: stage.error,
        info: `Why the upload to SoundCloud stopped. ${OPENS} Try again from there.`,
        error: true,
      }
    case 'interrupted':
      return {
        text: 'Cut off: check SoundCloud before sending again',
        info: `The upload was cut off after the audio had left for SoundCloud, so the track may or may not be there. Look on SoundCloud first. ${OPENS} Send it again from there.`,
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
  // at yet. One that had ended before the page was opened is old news. A file
  // that clips stops an upload before it runs, and is this page's question
  // for as long as it stands.
  const asks = stage.kind === 'clipped'
  const [unseen, setUnseen] = useState(false)
  useEffect(() => {
    if (panelOpen) setUnseen(false)
    else if (running || asks) setUnseen(true)
  }, [panelOpen, running, asks])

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
