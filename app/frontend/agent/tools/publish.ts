// The other side of the Export panel's Publish page: the site's public
// place, where a published piece is listed for anyone to hear. The agent
// reads what the account has there, what it may hold and where a publish is,
// and takes a piece down. Publishing is the person's: a published piece is
// public under the account's name, so the host hands no tool the press
// (`AgentPublish`), and none here can make it. The title, the description,
// the tags and the cover are the same for both of the page's destinations,
// and are read and set by the SoundCloud side's tools. What is published is
// the agent's to choose as the panel's switch does: audio, the MP3 of the
// last export (export_audio), never a new render; playable, the piece
// itself, played live by whoever opens its page; or both, the piece itself
// with that MP3 beside it, as one published piece.

import { PLACE } from '@/lib/place'
import type { PublishedPiece } from '@/pages/live/publish/server'
import { EXPORT_FIRST } from '@/pages/live/publish/use-publish'
import { isRunning } from '@/pages/live/soundcloud/use-soundcloud'

import type { AgentHost, AgentPublish } from '../host'
import { mainStationNamed } from '../station-routes'
import { choice, fail, integer, object, round, string, type AgentTool } from '../tool'
import { absoluteUrl, remoteOf, waitUntil } from './shared'

/** The longest get_published waits, in seconds. */
export const PUBLISH_WAIT_MAX_SEC = 120

const SIGNED_OUT = `Nobody is signed in, so nothing can be published on ${PLACE.name}, and there is no account whose pieces could be read or taken down. Signing in is the person's: ask them to use Sign in at the top right, or under Publish in the Export panel.`
const NO_NAME =
  'The account has no name yet, and listeners see the name beside a published piece. set_account_name gives it one, at the person\'s word; then Publish is theirs to press.'
/** Said after whatever else stands in the way, as the panel says it to the person. */
const THEIR_PRESS = 'Publish is the person\'s own press, under Publish in the Export panel.'

/**
 * What stands between the page and a publish, with the next step and whose
 * it is; null when a press of Publish would start one. The press itself is
 * the person's in every case.
 */
function standsInTheWay(host: AgentHost): string | null {
  const publish = host.publish
  if (publish.unavailable !== null) {
    return `${publish.unavailable} publishesAt is that site's address and place is ${PLACE.name} on it: opening the site, signing in and pressing Publish there are the person's.`
  }
  if (!publish.signedIn) {
    // The desktop app is no page of the site: it signs in to the account there under File.
    return publish.through
      ? `Nobody is signed in, so nothing can be published on ${PLACE.name}, and there is no account whose pieces could be read or taken down. Signing in is the person's: ask them to sign in to ${publish.through.name} under File, or under Publish in the Export panel.`
      : SIGNED_OUT
  }
  const remote = remoteOf(host)
  if (remote) {
    return `This station is in control mode and shows the piece of ${mainStationNamed(remote.main)}: a piece is published from there, where it sounds, by the person's own press on Publish in its Export panel. Play here (set_station with mode "alone") brings this station's own piece back, which is then published from here. What the account has published is the account's: it is read and taken down on any station.`
  }
  // The panel holds its two buttons to one transfer from a page at a time, and says so where Publish is.
  if (isRunning(host.soundcloud.stage)) {
    return 'An upload to SoundCloud is running, and one transfer goes from the page at a time: the person can press Publish once it has ended. get_soundcloud with waitSec waits for it.'
  }
  if (publish.limits === null && publish.listError !== null) {
    return `What the account has on ${PLACE.name} could not be read: ${publish.listError} Call get_published again to read it.`
  }
  if (publish.limits !== null && publish.name === null) return NO_NAME
  if (publish.needs === EXPORT_FIRST) {
    return `${EXPORT_FIRST} export_audio exports it, as its format, shape, passes and fades are set there. A piece published as playable alone (set_published) waits for no export. ${THEIR_PRESS}`
  }
  return publish.needs === null ? null : `${publish.needs} ${THEIR_PRESS}`
}

/** A published piece as the panel lists it. Its id is the one its account knows it by, never its title. */
function describePiece(piece: PublishedPiece) {
  return {
    pieceId: piece.uid,
    kind: piece.kind,
    title: piece.title,
    address: piece.address,
    // A playable piece with audio beside it is the two files together.
    audio: piece.kind === 'audio' || piece.audioByteSize !== null,
    lengthSec: round(piece.durationSec, 1),
    bytes: piece.byteSize + (piece.audioByteSize ?? 0),
    publishedOn: piece.publishedOn,
    publishedAt: piece.publishedAt,
  }
}

/**
 * What the account has on the place and may hold there, once the list has
 * been read; nothing until then. With listError the last read failed, and
 * the rest is as the page read it before.
 */
function describeAccount(publish: AgentPublish) {
  const { limits, used, listError } = publish
  const failed = listError === null ? {} : { listError }
  if (limits === null || used === null) return failed
  return {
    ...failed,
    name: publish.name,
    limits: { pieces: limits.pieces, bytes: limits.bytes, pieceBytes: limits.pieceBytes },
    used: { pieces: used.pieces, bytes: used.bytes },
    pieces: publish.pieces.map(describePiece),
  }
}

/** Where a publish is, as the panel's stage line and what stands under it say. */
function describeStage({ stage }: AgentPublish) {
  return {
    stage: stage.kind,
    ...(stage.kind === 'sending' ? { sentBytes: stage.sentBytes, totalBytes: stage.totalBytes } : {}),
    ...(stage.kind === 'clipped' ? { clipsByDb: round(stage.overDb, 1) } : {}),
    ...(stage.kind === 'failed' ? { error: stage.error } : {}),
    ...(stage.kind === 'done'
      ? { pieceId: stage.piece.uid, title: stage.piece.title, address: stage.piece.address }
      : {}),
  }
}

/** The place's side of the Publish page as it stands. */
function describePublished(host: AgentHost) {
  const publish = host.publish
  const needs = standsInTheWay(host)
  return {
    available: publish.available,
    ...(publish.site === null ? {} : { publishesAt: publish.site.url }),
    place: absoluteUrl(publish.place),
    signedIn: publish.signedIn,
    ...(needs === null ? {} : { needs }),
    ...describeAccount(publish),
    // What a press of Publish would send, where there is a server to send it through.
    ...(publish.available ? { kind: publish.kind, writesMp3: publish.willEncode } : {}),
    publish: describeStage(publish),
  }
}

/** Publishing in get_state: where a publish is, and how many pieces the account has out once the list was read. */
export function describePublishedBriefly(host: AgentHost) {
  const { stage, used, limits } = host.publish
  return {
    publish: stage.kind,
    ...(stage.kind === 'done' ? { address: stage.piece.address } : {}),
    ...(used && limits ? { pieces: used.pieces, limit: limits.pieces } : {}),
  }
}

/**
 * What get_state says of a publish that runs or has failed; null otherwise.
 * A title is the person's own words for a piece: the hint points at the key
 * and the tool that have it, and never repeats it.
 */
export function publishHint(host: AgentHost): string | null {
  const { stage, running } = host.publish
  if (running) {
    return `A piece is being published on ${PLACE.name} (published.publish): get_published with waitSec waits for it to end, and then has its address.`
  }
  if (stage.kind === 'failed') {
    return `The last publish on ${PLACE.name} failed (published.publish): get_published says why. Pressing Publish again is the person's.`
  }
  return null
}

/** Looks at the page until no publish is running or the time is up; true when none is. */
const endedWithin = (host: AgentHost, sec: number): Promise<boolean> => waitUntil(() => !host.publish.running, sec)

/** The list as the server has it now: the page reads it only once the place's side of the panel was shown. */
async function readList(host: AgentHost): Promise<void> {
  await host.publish.refresh()
  await host.settle()
}

export const publishTools: AgentTool[] = [
  {
    name: 'get_published',
    title: `Read what is published on ${PLACE.name}`,
    description: `What the account has on ${PLACE.name}, the public place on this site where anyone can listen to published pieces, and where a publish is: the side of the Export panel's Publish page that is turned to ${PLACE.label}. place is the address of ${PLACE.name}, for the person to open. The rest of the account's is read from the server at each call, signed in: name is the account's name as listeners see it beside a piece (null is an account that has none, and nothing is published under it until set_account_name gives it one); limits is how many pieces the account may hold there, how many bytes in all and how many in one piece, and used is how much of that it holds (the panel says megabytes of 1,048,576 bytes); pieces is what it has published, the newest first, each with its pieceId, its kind (audio or playable), audio (whether there is a recording of it to listen to: true for an audio piece, and for a playable piece that was published as both), its title, its address (the piece's own page, which anyone who has it can open), lengthSec (of its audio; of a playable piece with none, one pass of its loop: it goes on for as long as it is listened to), bytes (all of it, the audio beside a playable piece included), and when it was published (publishedOn in words, publishedAt as a time). listError is there when this call could not read the list, and says why: name, limits, used and pieces are then as the page last read them, and are left out when it never has. publish is where a publish stands: its stage (idle, encoding, packing, clipped, sending, done or failed); encoding, the MP3 is being written from the exported WAV; packing, the piece is being put together as its file, to go up as playable; sending, sentBytes of totalBytes; clipped, clipsByDb, and nothing was sent; done, the piece's pieceId, title and address; failed, why. kind is what a press of Publish would publish, audio, playable or both, as the switch on that side is set (set_published sets it). As audio, what is published is the MP3 of the last export, never a new render, so the piece is exported first (export_audio): writesMp3 is true when that export has only a WAV and a press of Publish writes the MP3 from it first, the same sound, and false when the export's own MP3 goes up or nothing is exported yet. As playable, what is published is the piece itself as it stands at the press, with its recordings and audio files, and nothing is exported for it: the browser of whoever opens its page plays it live, by itself or by their hand, and anyone can save the piece whole. As both, one piece is published that is playable and has the MP3 of the last export beside it: whoever opens its page plays it live or listens to the recording, the list and the radio play the recording, and it takes one of the account's places, with the two files counted together against its limits. It needs the export as audio does, and writesMp3 says the same of it. needs is there when something stands between the page and a publish, and says what it is and whose step it is; without it everything is ready for the press. Publishing is never yours: no tool publishes, because a published piece is public under the account's name and takes room under its limits. The person presses Publish under Publish in the Export panel (Publish anyway for a file that clips), and you say what is ready and read the address back. A piece goes up under the title, description, tags and cover the Publish page shows, the same for both of its destinations: get_soundcloud and set_soundcloud read and set them, whichever side is shown. In a build that cannot publish (a copy with no server, or the desktop app before its account's site has answered) publishesAt is the address of the site where it is done. The desktop app publishes through the account once it is signed in to that site, and place and every address are then on that site. With waitSec it first waits, up to ${PUBLISH_WAIT_MAX_SEC} seconds, for a publish that is running to end; with none running it answers at once.`,
    area: 'input',
    input: object({
      waitSec: integer('Wait up to this many seconds for a running publish to end.', {
        minimum: 0,
        maximum: PUBLISH_WAIT_MAX_SEC,
      }),
    }),
    readOnly: true,
    run: async (args: { waitSec?: number }, host) => {
      const waitSec = args.waitSec ?? 0
      let waited: string | null = null
      if (waitSec > 0 && host.publish.running) {
        const ended = await endedWithin(host, waitSec)
        waited = ended ? 'the publish ended' : 'the wait ran out with the publish still running'
      }
      await readList(host)
      return { ...describePublished(host), ...(waited === null ? {} : { waited }) }
    },
  },
  {
    name: 'set_published',
    title: `Choose what is published on ${PLACE.name}`,
    description: `Chooses what a press of Publish puts on ${PLACE.name}: Audio, Playable or Both, the switch over the file on the ${PLACE.label} side of the Export panel's Publish page. audio is a recording, the MP3 of the last export, which sounds the same every time; the piece is exported first (export_audio). playable is the piece itself: the browser of whoever opens its page plays it live with the instrument's engine, it goes on by itself from scene to scene for as long as the page is open, and the listener can go to a scene, move Energy, Space and Tone, take sounds out and play cues, and can change nothing of it. It waits for no export: what goes up is the piece as it stands at the press, with its recordings and audio files, so anyone can save the piece whole and open it in Ambient Town. Say so to the person when you choose it for them: it gives the piece away. both is one piece that is the two together: the piece itself, played live as a playable piece is, with the MP3 of the last export beside it for whoever would rather listen. Its page has both, the list and the radio play the recording, and it takes one of the account's places. It needs the export as audio does, and gives the piece away as playable does. Scenes are what a playable piece goes through by itself (the perform tools make them); one without scenes plays as composed, with its dials drifting. The choice is the page's and is kept nowhere: it starts as audio. It is not changed while a publish runs, which goes on as it was pressed. This publishes nothing: the press is the person's. With nothing it only reports. Returns the side as get_published gives it, without reading the list again.`,
    area: 'input',
    input: object({ kind: choice('What a press of Publish publishes.', ['audio', 'playable', 'both']) }),
    run: async (args: { kind?: 'audio' | 'playable' | 'both' }, host) => {
      const publish = host.publish
      if (args.kind !== undefined && args.kind !== publish.kind) {
        if (publish.unavailable !== null) fail(`${publish.unavailable} What is published is chosen there. Nothing was changed.`)
        if (publish.running) {
          fail('A publish is running, and goes on as it was pressed. get_published with waitSec waits for it to end; the kind can be chosen then. Nothing was changed.')
        }
        publish.setKind(args.kind)
        await host.settle()
        // A press of Publish that has not yet shown a stage holds the choice too.
        if (host.publish.kind !== args.kind) {
          fail('A publish was just pressed, and goes on as it was pressed. get_published with waitSec waits for it to end; the kind can be chosen then. Nothing was changed.')
        }
      }
      return describePublished(host)
    },
  },
  {
    name: 'unpublish_piece',
    title: `Delete a published piece from ${PLACE.name}`,
    description: `Deletes a piece the account has published from ${PLACE.name}, which takes it down for everyone: Delete, on its row under Your published pieces on the Export panel's Publish page, and on the piece itself on ${PLACE.name} while the person is signed in there. pieceId is the piece's id as get_published lists it, never its title. Ask the person first, as the panel asks them: the piece comes off ${PLACE.name}, and its address stops working. Its page, its audio or its file, and its covers are gone from the server at once, for everyone who has the address. It cannot be undone: published again, which is the person's own press, the piece has a new address. A piece that was already gone counts as taken down. It makes room under the account's limits. Returns what was taken down, and name, limits, used and pieces as get_published gives them, as they then stand, with listError when the list could not be read after it. Needs the Rails app and the person signed in; it works on a station in control mode too, since the list is the account's.`,
    area: 'input',
    input: object(
      { pieceId: string('The published piece, as get_published gives it under pieces.', { minLength: 1, maxLength: 64 }) },
      ['pieceId'],
    ),
    consequential: true,
    run: async (args: { pieceId: string }, host) => {
      const { unavailable, signedIn } = host.publish
      if (unavailable !== null) {
        fail(`${unavailable} A published piece is taken down there, by the person, from the Export panel's Publish page. Nothing was taken down.`)
      }
      if (!signedIn) fail(SIGNED_OUT)
      const listed = () => host.publish.pieces.find((piece) => piece.uid === args.pieceId)
      // The list is as the page last read it, which may be never: a piece that is not on it is looked for on the server's.
      let piece = listed()
      if (!piece) {
        await readList(host)
        piece = listed()
      }
      if (!piece) {
        const { limits, listError } = host.publish
        // A list that could not be read now is no word on whether the piece is there.
        if (limits === null || listError !== null) {
          fail(
            `What the account has on ${PLACE.name} could not be read${listError === null ? '.' : `: ${listError}`} Nothing was taken down: call again in a moment.`,
          )
        }
        fail(
          `This account has no published piece "${args.pieceId}". get_published lists the pieces there are, each with its pieceId: a title is not one. Nothing was taken down.`,
        )
      }
      try {
        await host.publish.unpublish(piece.uid)
      } catch (error) {
        fail(
          `"${piece.title}" was not taken down: ${error instanceof Error ? error.message : String(error)} get_published reads the list as it now stands.`,
        )
      }
      await host.settle()
      return {
        takenDown: { pieceId: piece.uid, title: piece.title, address: piece.address },
        note: `The piece is off ${PLACE.name}, and its address no longer works.`,
        ...describeAccount(host.publish),
      }
    },
  },
]
