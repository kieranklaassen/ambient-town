// The Upload panel: the text and the cover made from the piece, and the
// upload of the piece to the person's SoundCloud account. The agent reads
// and sets what the panel shows and uploads privately. Connecting and
// disconnecting the account, and publishing a track publicly, are the
// person's: no tool here does either.

import {
  DESCRIPTION_LIMIT,
  TAG_COUNT_LIMIT,
  TAG_LIMIT,
  TITLE_LIMIT,
  type TrackText,
} from '@/pages/live/soundcloud/track-text'
import type { Sharing } from '@/pages/live/soundcloud/server'
import type { TextAuthor, UploadStage } from '@/pages/live/soundcloud/use-soundcloud'

import type { AgentHost, AgentSoundcloud } from '../host'
import { boolean, choice, fail, integer, list, object, round, string, type AgentTool } from '../tool'

/** The longest get_soundcloud and upload_to_soundcloud wait, in seconds. */
export const SOUNDCLOUD_WAIT_MAX_SEC = 120
/** How often a wait looks at the page again. */
const WAIT_POLL_MS = 100

const WAIT_FOR_IT = 'get_soundcloud with waitSec waits for it.'
const BY_HAND =
  'set_soundcloud sets the text and saves the cover, and export_wav saves the piece, for the person to put on SoundCloud by hand.'
const NOT_PUBLICLY =
  'The panel is set to Public, and publishing a track publicly is the person\'s own press on Upload publicly. Set sharing to private (set_soundcloud) to upload a private track, or leave the press to them.'

/** Who wrote a field of the text, as the line under the fields says it. */
const WRITTEN_BY: Record<TextAuthor, string> = {
  facts: 'written from the piece',
  model: 'drafted by the model',
  owner: 'edited',
}

function isRunning(stage: UploadStage): boolean {
  return stage.kind === 'rendering' || stage.kind === 'sending' || stage.kind === 'publishing'
}

/** No account is connected yet, or its sign-in has lapsed, where the person could connect one. */
function awaitsAccount(soundcloud: AgentSoundcloud): boolean {
  const { available, signedIn, service, connection } = soundcloud
  return available && signedIn && service?.configured === true && (connection === null || connection.needsReconnect)
}

/**
 * What stands between the piece and an upload on the account's side, as the
 * panel says it where Upload would be, with the next step; null when Upload
 * is there.
 */
function standsInTheWay(soundcloud: AgentSoundcloud): string | null {
  const { service, connection } = soundcloud
  if (soundcloud.unavailable !== null) return `${soundcloud.unavailable} ${BY_HAND}`
  if (!soundcloud.signedIn) {
    return 'Nobody is signed in, so nothing can be uploaded to SoundCloud. Signing in is the person\'s: ask them to use Sign in at the top right, or in the Upload panel.'
  }
  if (!service) {
    return soundcloud.serviceError === null
      ? 'The server has not said yet what it has of SoundCloud. Try again in a moment.'
      : `The server would not say what it has of SoundCloud: ${soundcloud.serviceError}`
  }
  if (!service.configured) {
    return `The server has no SoundCloud app set up, which is the owner's to do. ${service.setup ?? ''} Register this redirect address for the app on SoundCloud: ${service.redirectUri}`
  }
  if (!connection) {
    return `No SoundCloud account is connected. Connecting is the person's: ask them to press Connect in the Upload panel and approve Ambient Town on SoundCloud, in the tab that opens. ${WAIT_FOR_IT}`
  }
  if (connection.needsReconnect) {
    return `SoundCloud no longer accepts the stored sign-in. Connecting again is the person's: ask them to press Connect again in the Upload panel. ${WAIT_FOR_IT}`
  }
  return null
}

/** Why no draft can be asked for here, with what to do instead; null where the model can be asked. */
function cannotDraft(soundcloud: AgentSoundcloud): string | null {
  if (soundcloud.unavailable !== null) {
    return `A draft is written by the model on the server, and this build has none. ${soundcloud.unavailable} Write the title, description and tags yourself instead.`
  }
  if (!soundcloud.signedIn) {
    return 'A draft is written by the model on the server, which needs the person signed in. Signing in is theirs: ask them to use Sign in at the top right, or write the title, description and tags yourself.'
  }
  return null
}

/** Where the upload is, as the panel's stage line and what stands under it say. */
function describeUpload(soundcloud: AgentSoundcloud) {
  const { stage, latest } = soundcloud
  return {
    stage: stage.kind,
    ...(stage.kind === 'sending' ? { sentBytes: stage.sentBytes, totalBytes: stage.totalBytes } : {}),
    ...(stage.kind === 'clipped' ? { clipsByDb: round(stage.overDb, 1) } : {}),
    ...(stage.kind === 'failed' || stage.kind === 'interrupted' ? { error: stage.error } : {}),
    // Done, the latest upload is the one that ended: the track as SoundCloud has it.
    ...(stage.kind === 'done' && latest
      ? {
          link: latest.permalinkUrl,
          title: latest.title,
          sharing: latest.sharing,
          durationSec: round(latest.durationSec, 2),
          cover: latest.cover,
        }
      : {}),
    ...(soundcloud.canRetry ? { canSendAgain: true } : {}),
  }
}

/** The Upload panel as it stands. The cover is its number: a result never holds the picture. */
function describeSoundcloud(host: AgentHost) {
  const soundcloud = host.soundcloud
  const { connection, text, authors } = soundcloud
  const needs = standsInTheWay(soundcloud)
  return {
    available: soundcloud.available,
    signedIn: soundcloud.signedIn,
    account: connection ? { username: connection.username, profile: connection.permalinkUrl } : null,
    ...(needs === null ? {} : { needs }),
    text: { title: text.title, description: text.description, tags: [...text.tags] },
    writtenBy: {
      title: WRITTEN_BY[authors.title],
      description: WRITTEN_BY[authors.description],
      tags: WRITTEN_BY[authors.tags],
    },
    cover: { variation: soundcloud.variation },
    sharing: soundcloud.sharing,
    upload: describeUpload(soundcloud),
  }
}

/** SoundCloud in get_state: whether an account is connected, and where the upload is. */
export function describeSoundcloudBriefly(host: AgentHost) {
  const { connection, stage, latest } = host.soundcloud
  return {
    connected: connection !== null && !connection.needsReconnect,
    account: connection?.username ?? null,
    upload: stage.kind,
    ...(stage.kind === 'done' && latest?.permalinkUrl ? { link: latest.permalinkUrl } : {}),
  }
}

/** What get_state says of an upload that runs, failed or was cut off; null otherwise. */
export function soundcloudHint(host: AgentHost): string | null {
  const { stage } = host.soundcloud
  if (isRunning(stage)) return 'An upload to SoundCloud is running: get_soundcloud with waitSec waits for it to end.'
  if (stage.kind === 'failed' || stage.kind === 'interrupted') return `Upload to SoundCloud: ${stage.error}`
  return null
}

/** Looks at the page until `done` says so or the time is up; true when it was done. */
async function waitUntil(host: AgentHost, done: (soundcloud: AgentSoundcloud) => boolean, sec: number): Promise<boolean> {
  const deadline = Date.now() + sec * 1000
  while (!done(host.soundcloud)) {
    if (Date.now() >= deadline) return false
    await new Promise((resolve) => setTimeout(resolve, WAIT_POLL_MS))
  }
  return true
}

/** Waits for a run to end, but no longer than `sec`; true when it ended. The run carries on either way. */
function endedWithin(run: Promise<void>, sec: number): Promise<boolean> {
  return new Promise((resolve) => {
    const timer = setTimeout(() => resolve(false), sec * 1000)
    void run.then(() => {
      clearTimeout(timer)
      resolve(true)
    })
  })
}

const WAIT_SEC = (description: string) =>
  integer(description, { minimum: 0, maximum: SOUNDCLOUD_WAIT_MAX_SEC })

export const soundcloudTools: AgentTool[] = [
  {
    name: 'get_soundcloud',
    title: 'Read SoundCloud',
    description: `The Upload panel as it stands: what would go up to the person's SoundCloud account with the piece, and where its upload is. account is the SoundCloud account that is connected; SoundCloud may not have given its username or its profile link. text is the title, the description and the tags, and writtenBy says of each whether it was written from the piece, drafted by the model, or edited. cover is the cover's variation number: no tool hands over the picture. sharing is what the panel is set to. upload is where the upload stands: its stage (idle, rendering, clipped, sending, publishing, done, failed, or interrupted, which the panel calls Cut off); done, the track's link, sharing, length and what became of its cover; failed or interrupted, why; and canSendAgain while the server still has the file. needs is there when something stands in the way of an upload, and says what it is and whose step it is: connecting and disconnecting the account are the person's alone. This is also where you read the text the person would copy. With waitSec it first waits, up to ${SOUNDCLOUD_WAIT_MAX_SEC} seconds, for a running upload to end or, when no account is connected, for the person to connect one.`,
    area: 'input',
    input: object({
      waitSec: WAIT_SEC('Wait up to this many seconds for a running upload to end, or for the person to connect an account.'),
    }),
    readOnly: true,
    run: async (args: { waitSec?: number }, host) => {
      const waitSec = args.waitSec ?? 0
      let waited: string | null = null
      if (waitSec > 0 && isRunning(host.soundcloud.stage)) {
        const ended = await waitUntil(host, (soundcloud) => !isRunning(soundcloud.stage), waitSec)
        waited = ended ? 'the upload ended' : 'the wait ran out with the upload still running'
      } else if (waitSec > 0 && awaitsAccount(host.soundcloud)) {
        const there = await waitUntil(host, (soundcloud) => !awaitsAccount(soundcloud), waitSec)
        waited = there ? 'an account was connected' : 'the wait ran out with no account connected'
      }
      return { ...describeSoundcloud(host), ...(waited === null ? {} : { waited }) }
    },
  },
  {
    name: 'set_soundcloud',
    title: 'Set up the SoundCloud track',
    description: `Sets what the Upload panel holds for the track; give only what should change, and with nothing it only reports. title, description and tags are the text that goes up with the track. They start as text written from the piece (its key, chords, instrument, sounds, length and seed) and follow it; a field set here is edited, and stays as it was set. draft: true presses Draft: the model the agent window uses writes all three from the facts of the piece, in place of what is there. That needs the Rails app, the person signed in and a model key on the server; otherwise this says why and the text stays. Fields given with draft are set over the draft. coverVariation picks which cover of the piece is used: 0 is its first, and every other number is another drawing of the same strokes, which is what Another steps through. saveCover: true hands the cover to the person's browser as a JPEG file, as Download cover does. sharing is who can hear the track the panel uploads next, private or public. You may set either for the person, but upload_to_soundcloud only uploads privately, and the panel goes back to private after each upload. The text and the cover work in the static build too. Returns the panel as get_soundcloud gives it.`,
    area: 'input',
    input: object({
      title: string(`The name of the track, also set on the cover. Up to ${TITLE_LIMIT} characters.`, {
        maxLength: TITLE_LIMIT,
      }),
      description: string(`The text under the track. Up to ${DESCRIPTION_LIMIT} characters.`, {
        maxLength: DESCRIPTION_LIMIT,
      }),
      tags: list(
        `The tags, each one or several plain words. Up to ${TAG_COUNT_LIMIT} tags of ${TAG_LIMIT} characters.`,
        string('One tag.', { minLength: 1, maxLength: TAG_LIMIT }),
        { maxItems: TAG_COUNT_LIMIT },
      ),
      draft: boolean('Ask the model for the title, the description and the tags (true).'),
      coverVariation: integer('Which cover of the piece: 0 is its first.', { minimum: 0 }),
      saveCover: boolean("Save the cover as a JPEG file to the person's downloads (true)."),
      sharing: choice('Who can hear the track the panel uploads next.', ['private', 'public']),
    }),
    run: async (
      args: Partial<TrackText> & { draft?: boolean; coverVariation?: number; saveCover?: boolean; sharing?: Sharing },
      host,
    ) => {
      if (args.draft) {
        const soundcloud = host.soundcloud
        const refused = cannotDraft(soundcloud)
        if (refused !== null) fail(refused)
        await soundcloud.draft()
        await host.settle()
        const { draftError } = host.soundcloud
        if (draftError !== null) {
          fail(`No draft was written: ${draftError} The text stays as it was; write the title, description and tags yourself instead.`)
        }
      }
      const { title, description, tags } = args
      if (title !== undefined || description !== undefined || tags !== undefined) {
        host.soundcloud.setText({
          ...(title !== undefined ? { title } : {}),
          ...(description !== undefined ? { description } : {}),
          ...(tags !== undefined ? { tags } : {}),
        })
      }
      if (args.coverVariation !== undefined) host.soundcloud.setVariation(args.coverVariation)
      if (args.sharing !== undefined) host.soundcloud.setSharing(args.sharing)
      // The cover that is saved is the one just set, with the title just set on it.
      await host.settle()
      const saved = args.saveCover ? await host.saveCover() : null
      return {
        ...describeSoundcloud(host),
        ...(saved === null ? {} : { saved, where: "The person's downloads" }),
      }
    },
  },
  {
    name: 'upload_to_soundcloud',
    title: 'Upload to SoundCloud',
    description: `Puts the piece on the person's SoundCloud account as a private track: the Upload button of the Upload panel. It renders the piece exactly as export_wav does (the Passes field, held notes and playing chords included) and sends that file with the title, description, tags and cover the panel shows; it takes no text of its own, so set those first (set_soundcloud). The track is always private and is never offered for download: while the panel is set to Public this refuses, because publishing publicly is the person's own press. It needs the Rails app, the person signed in and a SoundCloud account connected, which only the person can do; otherwise it says what is missing. A render that clips stops before anything is sent and answers with stage "clipped" and clipsByDb: lower the master (set_control master.gain) and call again, or call again with allowClipping: true, which sends that same render without rendering again. It waits for the upload to end, up to waitSec seconds (${SOUNDCLOUD_WAIT_MAX_SEC} unless given): done, it answers with the track's link, its sharing, its length in seconds, clipsByDb (0 when the render does not clip) and what became of the cover (attached, or skipped when SoundCloud took the audio but not the cover). When the wait runs out the upload carries on by itself, the panel shut or not: ${WAIT_FOR_IT} One upload runs at a time, and uploading a piece again makes a second track. A failed upload says why; when the server still has the file (a day), retry: true sends it again with the text as it is now, without rendering: Send again. When an upload was cut off (stage "interrupted"), the app cannot tell whether SoundCloud made the track, and nothing is sent again by itself: the track may already be there, so ask the person to look on SoundCloud first, and pass retry: true only once they say it is not.`,
    area: 'input',
    input: object({
      allowClipping: boolean('Send the render that was stopped for clipping as it is: Upload anyway. Only while the upload stands at "clipped".'),
      retry: boolean('Send the failed or cut-off upload again from the file the server kept: Send again. After a cut-off, only once the person has looked on SoundCloud for the track.'),
      waitSec: WAIT_SEC(`How long to wait for the upload to end, in seconds; ${SOUNDCLOUD_WAIT_MAX_SEC} unless given.`),
    }),
    needsAudio: true,
    consequential: true,
    run: async (args: { allowClipping?: boolean; retry?: boolean; waitSec?: number }, host) => {
      const soundcloud = host.soundcloud
      const missing = standsInTheWay(soundcloud)
      if (missing !== null) fail(missing)
      if (isRunning(soundcloud.stage)) fail(`An upload is running, and one runs at a time. ${WAIT_FOR_IT}`)
      if (soundcloud.sharing === 'public') fail(NOT_PUBLICLY)

      let run: Promise<void>
      if (args.retry) {
        if (!soundcloud.canRetry) {
          fail('There is nothing to send again: that is only for an upload that failed or was cut off while the server still has its file. Call without retry to render the piece and upload it.')
        }
        // Send again sends the panel's sharing, so that is made private at the same moment.
        soundcloud.setSharing('private')
        run = soundcloud.retry()
      } else {
        // Upload anyway sends the render that is kept; a plain upload has to have something to render.
        if (args.allowClipping && soundcloud.stage.kind !== 'clipped') {
          fail('No render is waiting that was stopped for clipping. Call without allowClipping: it renders the piece and stops if it clips.')
        }
        if (!args.allowClipping && !soundcloud.canRender) {
          fail('There is nothing to upload yet: paint a stroke, hold a note with the latch on, or play the chords.')
        }
        // Private whatever the panel is switched to from here on: the upload is made as it is asked for now.
        run = soundcloud.upload({ sharing: 'private', allowClipping: args.allowClipping === true })
      }

      const ended = await endedWithin(run, args.waitSec ?? SOUNDCLOUD_WAIT_MAX_SEC)
      await host.settle()
      const now = host.soundcloud
      const upload = describeUpload(now)
      if (!ended) {
        return { ...upload, note: `The wait ran out and the upload carries on by itself. ${WAIT_FOR_IT}` }
      }
      if (now.stage.kind === 'clipped') {
        return {
          ...upload,
          note: `The render clips by ${upload.clipsByDb} dB, so nothing was sent. Lower the master (set_control master.gain) and call again, or call again with allowClipping: true to send this render as it is.`,
        }
      }
      if (now.stage.kind === 'interrupted') {
        const then = now.canRetry
          ? 'retry: true sends the file the server kept'
          : 'call again to render the piece and upload it'
        fail(
          `${now.stage.error} The track may already be on SoundCloud, so ask the person to look there before anything is sent again. If it is not there, ${then}.`,
        )
      }
      if (now.stage.kind === 'failed') {
        fail(
          now.canRetry
            ? `The upload failed: ${now.stage.error} The server kept the file: retry: true sends it again without rendering.`
            : `The upload failed: ${now.stage.error}`,
        )
      }
      if (now.stage.kind !== 'done') fail(`The upload did not finish. ${WAIT_FOR_IT}`)
      return {
        ...upload,
        // How far over full scale the render that went up is; a file sent again was rendered earlier.
        ...(!args.retry && now.rendered ? { clipsByDb: round(now.rendered.overDb, 1) } : {}),
        ...(now.latest?.cover === 'skipped' ? { note: 'SoundCloud took the audio but not the cover.' } : {}),
      }
    },
  },
]
