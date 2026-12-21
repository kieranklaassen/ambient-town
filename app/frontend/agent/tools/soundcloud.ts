// The Export panel's Publish page: the text and the cover made from the
// piece, and the upload of the exported piece to the person's SoundCloud
// account. The agent reads and sets what the page shows, chooses which
// exported file goes up, and uploads privately. Nothing goes up that was not
// exported first (export_audio). Connecting and disconnecting the account,
// and publishing a track publicly, are the person's: no tool here does either.

import { PLACE } from '@/lib/place'
import {
  DESCRIPTION_LIMIT,
  TAG_COUNT_LIMIT,
  TAG_LIMIT,
  TITLE_LIMIT,
  type TrackText,
} from '@/pages/live/soundcloud/track-text'
import {
  COVER_GROUNDS,
  COVER_STYLES,
  COVER_TEXTURES,
  type CoverGround,
  type CoverStyle,
  type CoverTexture,
} from '@/pages/live/soundcloud/cover-art'
import type { Sharing } from '@/pages/live/soundcloud/server'
import { CARRY_ON, COVER_SKIPPED, isRunning, type TextAuthor } from '@/pages/live/soundcloud/use-soundcloud'

import type { AgentHost, AgentSoundcloud } from '../host'
import { boolean, choice, fail, integer, list, object, round, string, type AgentTool } from '../tool'
import { waitUntil } from './shared'

/** The longest get_soundcloud and upload_to_soundcloud wait, in seconds. */
export const SOUNDCLOUD_WAIT_MAX_SEC = 120

const WAIT_FOR_IT = 'get_soundcloud with waitSec waits for it.'
const BY_HAND =
  'set_soundcloud sets the text and saves the cover, and export_audio saves the piece, for the person to put on SoundCloud by hand.'
const NOT_PUBLICLY =
  'The panel is set to Public, and publishing a track publicly is the person\'s own press on Upload publicly. Set sharing to private (set_soundcloud) to upload a private track, or leave the press to them.'

/** Said where there is no exported file to send. */
const EXPORT_IT_FIRST =
  'Nothing is exported yet, and what goes up is the exported file. Export the piece first (export_audio: its format, shape, passes and fades are set there), then call again.'

const LOOK_FIRST =
  'The last upload was cut off, and the track may already be on SoundCloud: ask the person to look there before anything is sent again. Once they say it is not there, call again with notOnSoundcloud: true.'
/** What the agent does where the panel says to press Upload. */
const CALL_AGAIN = 'Call upload_to_soundcloud again to carry on with the same file.'

/** Why an upload stopped, with the panel's "press Upload" as the call it is for an agent. */
const forAgent = (error: string): string => error.replace(CARRY_ON, CALL_AGAIN)

/** Who wrote a field of the text, as the line under the fields says it. */
const WRITTEN_BY: Record<TextAuthor, string> = {
  facts: 'written from the piece',
  model: 'drafted by the model',
  owner: 'edited',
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
  // The desktop app is no page of the site: it signs in under File, and SoundCloud is connected in a browser on the site.
  const elsewhere = soundcloud.connectAt
  if (!soundcloud.signedIn) {
    return elsewhere
      ? `Nobody is signed in, so nothing can be uploaded to SoundCloud. Signing in is the person's: ask them to sign in to ${elsewhere.name} under File, or under Publish in the Export panel.`
      : 'Nobody is signed in, so nothing can be uploaded to SoundCloud. Signing in is the person\'s: ask them to use Sign in at the top right, or under Publish in the Export panel.'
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
    return elsewhere
      ? `No SoundCloud account is connected. Connecting is the person's, and is done on the site, not in this app: ask them to open ${elsewhere.url} in a browser, sign in, press Connect under Publish in the Export panel there and approve Ambient Town on SoundCloud. It shows here once they come back to the app. ${WAIT_FOR_IT}`
      : `No SoundCloud account is connected. Connecting is the person's: ask them to press Connect under Publish in the Export panel and approve Ambient Town on SoundCloud, in the tab that opens. ${WAIT_FOR_IT}`
  }
  if (connection.needsReconnect) {
    return elsewhere
      ? `SoundCloud no longer accepts the stored sign-in. Connecting again is the person's, and is done on the site, not in this app: ask them to open ${elsewhere.url} in a browser, sign in and press Connect again under Publish in the Export panel there. It shows here once they come back to the app. ${WAIT_FOR_IT}`
      : `SoundCloud no longer accepts the stored sign-in. Connecting again is the person's: ask them to press Connect again under Publish in the Export panel. ${WAIT_FOR_IT}`
  }
  return null
}

/** Why no draft can be asked for here, with what to do instead; null where the model can be asked. */
function cannotDraft(soundcloud: AgentSoundcloud): string | null {
  if (soundcloud.unavailable !== null) {
    return `A draft is written by the model on the server, and this build has none. ${soundcloud.unavailable} Write the title, description and tags yourself instead.`
  }
  if (!soundcloud.signedIn) {
    // The desktop app is no page of the site: it signs in under File.
    const elsewhere = soundcloud.connectAt
    return elsewhere
      ? `A draft is written by the model on the server, which needs the person signed in. Signing in is theirs: ask them to sign in to ${elsewhere.name} under File, or write the title, description and tags yourself.`
      : 'A draft is written by the model on the server, which needs the person signed in. Signing in is theirs: ask them to use Sign in at the top right, or write the title, description and tags yourself.'
  }
  return null
}

/** Where the upload is, as the panel's stage line and what stands under it say. */
function describeUpload(soundcloud: AgentSoundcloud) {
  const { stage, latest } = soundcloud
  return {
    stage: stage.kind,
    ...(stage.kind === 'sending' ? { sentBytes: stage.sentBytes, totalBytes: stage.totalBytes } : {}),
    ...(stage.kind === 'sending' && stage.elsewhere ? { elsewhere: true } : {}),
    ...(stage.kind === 'clipped' ? { clipsByDb: round(stage.overDb, 1) } : {}),
    ...(stage.kind === 'failed' || stage.kind === 'interrupted' ? { error: forAgent(stage.error) } : {}),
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

/** The Publish page's SoundCloud side as it stands. The cover is its number: a result never holds the picture. */
function describeSoundcloud(host: AgentHost) {
  const soundcloud = host.soundcloud
  const { connection, text, authors } = soundcloud
  // With the account ready, what is left to stand in the way is the file: there is none until the piece is exported.
  const needs = standsInTheWay(soundcloud) ?? (soundcloud.canSend ? null : EXPORT_IT_FIRST)
  return {
    available: soundcloud.available,
    ...(soundcloud.site === null ? {} : { uploadsAt: soundcloud.site.url }),
    ...(soundcloud.connectAt === null ? {} : { connectsAt: soundcloud.connectAt.url }),
    signedIn: soundcloud.signedIn,
    account: connection ? { username: connection.username, profile: connection.permalinkUrl } : null,
    ...(needs === null ? {} : { needs }),
    text: { title: text.title, description: text.description, tags: [...text.tags] },
    writtenBy: {
      title: WRITTEN_BY[authors.title],
      description: WRITTEN_BY[authors.description],
      tags: WRITTEN_BY[authors.tags],
    },
    // A draft on its way, or why the last one gave no text.
    ...(soundcloud.drafting ? { drafting: true } : {}),
    ...(soundcloud.draftError !== null ? { draftError: soundcloud.draftError } : {}),
    cover: { variation: soundcloud.variation, ...soundcloud.look },
    // The exported file that goes up; null until the piece is exported.
    file: soundcloud.file
      ? {
          name: soundcloud.file.name,
          bytes: soundcloud.file.blob.size,
          lengthSec: round(soundcloud.file.durationSec, 1),
        }
      : null,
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
  if (stage.kind === 'failed' || stage.kind === 'interrupted') return `Upload to SoundCloud: ${forAgent(stage.error)}`
  return null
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
    description: `The Export panel's Publish page as it stands on its SoundCloud side: what would go up to the person's SoundCloud account, and where its upload is. The same text and cover go with a publish on ${PLACE.name}, which get_published reads. account is the SoundCloud account that is connected; SoundCloud may not have given its username or its profile link. text is the title, the description and the tags, and writtenBy says of each whether it was written from the piece, drafted by the model, or edited; drafting is there while the model writes a draft, and draftError says why the last one gave no text. cover is how the cover is drawn, in words: its variation number, its style (how the strokes are drawn), its ground (what is behind them) and its texture (what lies over the picture); no tool hands over the picture. file is the exported file that goes up, with its size and length: a file of the last export (export_audio writes them, and where it wrote a WAV and an MP3 set_soundcloud file chooses between them); null means the piece is not exported yet, and nothing can be uploaded until it is. sharing is what the panel is set to. upload is where the upload stands: its stage (idle, clipped, sending, publishing, done, failed, or interrupted, which the panel calls Cut off); sending with elsewhere is audio another tab sends, or this page did before a reload, and an upload from here takes its place; done, the track's link, sharing, length and what became of its cover; failed or interrupted, why; and canSendAgain while the server still has the file. needs is there when something on the account's side stands in the way of an upload, and says what it is and whose step it is: connecting and disconnecting the account are the person's alone. uploadsAt is there in a build that cannot upload (a copy with no server, or the desktop app before its account's site has answered): the address of the site where uploading is done, for the person to open in a browser and sign in. connectsAt is there in the desktop app, which uploads through the account but cannot connect it: the address of the site where the person connects their SoundCloud account, in a browser. This is also where you read the text the person would copy. With waitSec it first waits, up to ${SOUNDCLOUD_WAIT_MAX_SEC} seconds, for a running upload to end or, when no account is connected, for the person to connect one.`,
    area: 'input',
    input: object({
      waitSec: WAIT_SEC('Wait up to this many seconds for a running upload to end, or for the person to connect an account.'),
    }),
    readOnly: true,
    run: async (args: { waitSec?: number }, host) => {
      const waitSec = args.waitSec ?? 0
      let waited: string | null = null
      if (waitSec > 0 && isRunning(host.soundcloud.stage)) {
        const ended = await waitUntil(() => !isRunning(host.soundcloud.stage), waitSec)
        waited = ended ? 'the upload ended' : 'the wait ran out with the upload still running'
      } else if (waitSec > 0 && awaitsAccount(host.soundcloud)) {
        const there = await waitUntil(() => !awaitsAccount(host.soundcloud), waitSec)
        waited = there ? 'an account was connected' : 'the wait ran out with no account connected'
      }
      return { ...describeSoundcloud(host), ...(waited === null ? {} : { waited }) }
    },
  },
  {
    name: 'set_soundcloud',
    title: 'Set up the SoundCloud track',
    description: `Sets what the Export panel's Publish page holds for the track; give only what should change, and with nothing it only reports. The same text and cover go with a publish on ${PLACE.name} (get_published). title, description and tags are the text that goes up with the track. They start as text written from the piece (its key, chords, instrument, sounds, length and seed) and follow it; a field set here is edited, and stays as it was set. draft: true presses Draft: the model the agent window uses writes all three from the facts of the piece, in place of what is there. That needs the Rails app, the person signed in and a model key on the server; otherwise this says why and the text stays. Fields given with draft are set over the draft. coverVariation picks which cover of the piece is used: 0 is its first, and every other number is another drawing of the same strokes, which is what Another cover steps through. coverStyle is how the strokes are drawn: brush (one mark of a wide soft brush each, where they sit in time and in the room), grains (a cloud of grains each), haze (pools of colour with no edge), rings (the loop as a circle, time going round from the top and the back of the room in the middle), ridges (a line for each depth of the room, lifted where a sound plays there), stream (one band across with a layer for each sound, as thick as the piece is full), dots (a screen of dots, each as large as the piece is loud at its place) or threads (a bundle of fine lines each). coverGround is what is behind them: plain (the field's colour), fade (a gradient between the piece's two leading colours), mesh (pools of its leading colours where those sounds sit) or glow (lit from where the piece is heaviest). coverTexture is what lies over the picture: tape (hairlines and dust), film (grain), paper (fibres and tooth) or none. The three are the Style, Ground and Texture cells by the cover; the browser remembers them for the next piece, and the piece itself does not carry them. saveCover: true hands the cover to the person's browser as a JPEG file, as Download cover does. file chooses the audio that goes up, where the last export wrote both kinds: wav or mp3 is that file of it (export_audio writes them, get_state().export.last lists them), as the WAV and MP3 cells beside the file on the Publish page choose it. What was exported and measured is exactly what is sent, and the WAV goes unless the MP3 is chosen. sharing is who can hear the track the panel uploads next, private or public. You may set either for the person, but upload_to_soundcloud only uploads privately, and the panel goes back to private after each upload. The text and the cover work in the static build too. Returns the panel as get_soundcloud gives it.`,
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
      coverStyle: choice('How the strokes are drawn on the cover.', COVER_STYLES),
      coverGround: choice('What is behind them.', COVER_GROUNDS),
      coverTexture: choice('What lies over the picture.', COVER_TEXTURES),
      saveCover: boolean("Save the cover as a JPEG file to the person's downloads (true)."),
      file: choice('The audio that goes up: that file of the last export.', ['wav', 'mp3']),
      sharing: choice('Who can hear the track the panel uploads next.', ['private', 'public']),
    }),
    run: async (
      args: Partial<TrackText> & {
        draft?: boolean
        coverVariation?: number
        coverStyle?: CoverStyle
        coverGround?: CoverGround
        coverTexture?: CoverTexture
        saveCover?: boolean
        file?: 'wav' | 'mp3'
        sharing?: Sharing
      },
      host,
    ) => {
      if (args.draft) {
        const soundcloud = host.soundcloud
        const refused = cannotDraft(soundcloud)
        if (refused !== null) fail(refused)
        if (soundcloud.drafting) fail('A draft is being written already. Nothing was set: read the text once it is there (get_soundcloud).')
        await soundcloud.draft()
        await host.settle()
        const { draftError, signedIn } = host.soundcloud
        if (draftError !== null) {
          fail(`No draft was written: ${draftError} The text stays as it was and nothing else in this call was set; write the title, description and tags yourself instead.`)
        }
        if (!signedIn) fail('No draft was written: the sign-in has lapsed, and signing in again is the person\'s. Nothing in this call was set.')
      }
      if (args.file !== undefined && !host.pickUploadFile(args.file)) {
        fail(
          host.state().lastExport === null
            ? `Nothing is exported yet, so there is no file to choose. Export the piece first (export_audio; format ${args.file} or both writes that file). Nothing in this call was set.`
            : `The last export wrote no ${args.file} file, so there is none to choose. export_audio with format ${args.file} writes one, and get_state().export.last lists what is there. Nothing in this call was set.`,
        )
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
      const { coverStyle: style, coverGround: ground, coverTexture: texture } = args
      if (style !== undefined || ground !== undefined || texture !== undefined) {
        host.soundcloud.setLook({
          ...(style !== undefined ? { style } : {}),
          ...(ground !== undefined ? { ground } : {}),
          ...(texture !== undefined ? { texture } : {}),
        })
      }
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
    description: `Puts the exported piece on the person's SoundCloud account as a private track: the Upload button on the Export panel's Publish page. What goes up is a file of the last export (get_soundcloud file), never a new render: export the piece first with export_audio, which sets its format, shape, passes and fades, and until it is exported this refuses and says so. Where the export wrote a WAV and an MP3 the WAV goes, unless set_soundcloud file chose the MP3. It is sent with the title, description, tags and cover the panel shows; this takes no text of its own, so set those first (set_soundcloud). The track is always private and is never offered for download: while the panel is set to Public this refuses, because publishing publicly is the person's own press. It needs the Rails app, the person signed in and a SoundCloud account connected, which only the person can do; otherwise it says what is missing. A file that clips stops before anything is sent and answers with stage "clipped" and clipsByDb: lower the master (set_control master.gain), export again (export_audio) and call again, or call again with allowClipping: true, which sends that same file. It waits for the upload to end, up to waitSec seconds (${SOUNDCLOUD_WAIT_MAX_SEC} unless given): done, it answers with the track's link, its sharing, its length in seconds, clipsByDb (0 when the file does not clip) and what became of the cover (attached, none where the browser could not draw one, or skipped when SoundCloud took the audio but not the cover). When the wait runs out the upload carries on by itself, the panel shut or not: ${WAIT_FOR_IT} One upload runs at a time, and uploading a piece again makes a second track. A failed upload says why; when the server still has the file (a day), retry: true sends it again with the text as it is now: Send again. When an upload was cut off (stage "interrupted"), the app cannot tell whether SoundCloud made the track, so this sends nothing more until the person has looked on SoundCloud: once they say the track is not there, pass notOnSoundcloud: true, with retry: true to send the file the server kept.`,
    area: 'input',
    input: object({
      allowClipping: boolean('Send the file that was stopped for clipping as it is: Upload anyway. Only while the upload stands at "clipped".'),
      retry: boolean('Send the failed or cut-off upload again from the file the server kept: Send again.'),
      notOnSoundcloud: boolean('The person has looked on SoundCloud and the track of the upload that was cut off is not there (true). Needed for anything sent after a cut-off.'),
      waitSec: WAIT_SEC(`How long to wait for the upload to end, in seconds; ${SOUNDCLOUD_WAIT_MAX_SEC} unless given.`),
    }),
    consequential: true,
    run: async (
      args: { allowClipping?: boolean; retry?: boolean; notOnSoundcloud?: boolean; waitSec?: number },
      host,
    ) => {
      const soundcloud = host.soundcloud
      const missing = standsInTheWay(soundcloud)
      if (missing !== null) fail(missing)
      if (isRunning(soundcloud.stage)) fail(`An upload is running, and one runs at a time. ${WAIT_FOR_IT}`)
      // The panel holds its two buttons to one transfer from a page at a time, and so does this.
      if (host.publish.running) {
        fail(`A piece is being published on ${PLACE.name}, and one transfer runs at a time. get_published with waitSec waits for it.`)
      }
      if (soundcloud.sharing === 'public') fail(NOT_PUBLICLY)
      // After a cut-off nothing goes up again, by any path, until the person has looked for the track.
      if (soundcloud.stage.kind === 'interrupted' && !args.notOnSoundcloud) fail(LOOK_FIRST)

      let run: Promise<void>
      if (args.retry) {
        if (!soundcloud.canRetry) {
          fail('There is nothing to send again: that is only for an upload that failed or was cut off while the server still has its file. Call without retry to upload the exported file.')
        }
        // Send again sends the panel's sharing, so that is made private at the same moment.
        soundcloud.setSharing('private')
        run = soundcloud.retry()
      } else {
        // Upload anyway sends the file that is kept; a plain upload has to have an exported file to send.
        if (args.allowClipping && soundcloud.stage.kind !== 'clipped') {
          fail('No file is waiting that was stopped for clipping. Call without allowClipping: it stops again if the file clips.')
        }
        if (!args.allowClipping && !soundcloud.canSend) fail(EXPORT_IT_FIRST)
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
        // The file stays as it was exported: only another export is any quieter.
        return {
          ...upload,
          note: `The file clips by ${upload.clipsByDb} dB, so nothing was sent. Lower the master (set_control master.gain), export again (export_audio) and call again, or call again with allowClipping: true to send this file as it is.`,
        }
      }
      if (now.stage.kind === 'interrupted') {
        const then = now.canRetry
          ? 'notOnSoundcloud: true with retry: true sends the file the server kept'
          : 'notOnSoundcloud: true uploads it again'
        fail(
          `${now.stage.error} The track may already be on SoundCloud, so ask the person to look there before anything is sent again. If it is not there, ${then}.`,
        )
      }
      if (now.stage.kind === 'failed') {
        fail(
          now.canRetry
            ? `The upload failed: ${now.stage.error} The server kept the file: retry: true sends it again.`
            : `The upload failed: ${forAgent(now.stage.error)}`,
        )
      }
      if (now.stage.kind !== 'done') fail(`The upload did not finish. ${WAIT_FOR_IT}`)
      return {
        ...upload,
        // How far over full scale the file that went up is; one sent again was measured earlier.
        ...(!args.retry && now.rendered ? { clipsByDb: round(now.rendered.overDb, 1) } : {}),
        ...(now.latest?.cover === 'skipped' ? { note: COVER_SKIPPED } : {}),
      }
    },
  },
]
