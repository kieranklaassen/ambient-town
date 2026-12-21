import { afterEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import { PLACE } from '@/lib/place'
import type { PublishedPiece } from '@/pages/live/publish/server'
import { EXPORT_FIRST, publishNote } from '@/pages/live/publish/use-publish'
import { HOSTED_SITE } from '@/pages/live/soundcloud/use-soundcloud'
import { ROSTER_WAIT_MS } from '@/station/roster'

import { COVERAGE, coverageCounts } from '../coverage'
import { runTool } from '../run'
import { findRoute, toolRoute } from '../station-routes'
import { createTestStations, type TestStation, type TestStations } from '../station-testing'
import { createTestHost, type TestHost } from '../testing'
import type { ToolOutcome } from '../tool'
import { DIRECT_TOOLS } from '../window-tools'
import { searchTools } from './finding'
import { AGENT_TOOLS, agentTool } from './index'
import { publishHint } from './publish'

type Row = Record<string, any>

// These tools only ask that audio has started: what they do goes through the host.
// get_state also reads which effects each channel has.
// As much of an engine as get_state reads: no effects, and a registry that has every device asked of it.
const engine = {
  effectIds: () => [],
  engine: { devices: { get: (id: string) => ({ id, name: id, kind: 'test' }) } },
} as unknown as LiveEngine

const SOUND = FACTORY_SAMPLES[0].id
const ACCOUNT = 'kieran@example.com'
/** Where the stand-in for Rails says the place is, and where a piece is under it. */
const PLACE_ADDRESS = `https://ambient.test${PLACE.path}`

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function refusal(host: TestHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused`)
  return outcome.error
}

/** The Rails app with audio running and the owner signed in. */
function signedIn(): TestHost {
  return createTestHost({ engine, account: ACCOUNT })
}

/** The same, with a stroke on the field: a piece to export. */
async function withPiece(): Promise<TestHost> {
  const host = signedIn()
  await call(host, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
  return host
}

/** The two files an export writes, as it names them. */
const WAV = 'ambient-town-2026-10-02-0930.wav'
const MP3 = 'ambient-town-2026-10-02-0930.mp3'

/** What an export leaves on a page, 32 s long: its WAV and its MP3, or only one of the two. */
function exportOn(host: TestHost, kinds: readonly ('wav' | 'mp3')[] = ['wav', 'mp3']): void {
  const files = { wav: { name: WAV, bytes: 6_144_044 }, mp3: { name: MP3, bytes: 1_280_000 } }
  host.page.lastExport = {
    files: kinds.map((kind) => files[kind]),
    lengthSec: 32,
    loudnessLufs: -18.2,
    truePeakDb: -3,
    warning: null,
    tookSec: 1.2,
  }
}

/** The same, after an export that wrote both files: its MP3 is what a press of Publish sends. */
async function withExport(): Promise<TestHost> {
  const host = await withPiece()
  exportOn(host)
  return host
}

/** The person names the piece in the panel and presses Publish, which no tool does. */
async function personPublishes(host: TestHost, title: string): Promise<void> {
  await call(host, 'set_soundcloud', { title })
  await host.pressPublish()
}

/** A publish whose audio stays on its way to Rails until the test lets it land. */
function holdSend(host: TestHost): () => void {
  let release = () => {}
  host.publishRun.send = () =>
    new Promise<void>((resolve) => {
      release = resolve
    })
  return () => release()
}

/** What the page says of a read of the list that did not reach Rails. */
const UNREACHABLE = 'The server could not be reached.'

/** Rails cannot be reached for the list, until the test mends the line. */
function cutOff(host: TestHost): () => void {
  const read = host.publishRun.read
  host.publishRun.read = async () => {
    throw new Error(UNREACHABLE)
  }
  return () => {
    host.publishRun.read = read
  }
}

/** A piece as Rails lists it for its account, published before the page was opened. */
function earlier(count: number, title: string): PublishedPiece {
  return {
    uid: `earlier-uid-${count}`,
    kind: 'audio',
    status: 'published',
    title,
    durationSec: 61.24,
    byteSize: 2_449_600,
    bytesReceived: 2_449_600,
    audioByteSize: null,
    audioBytesReceived: 0,
    publishedAt: `2026-10-0${count}T09:00:00.000Z`,
    publishedOn: `${count} October 2026`,
    address: `${PLACE_ADDRESS}/earlier-${count}`,
  }
}

/** Nothing that could be a picture, and no email address. */
function expectNothingPrivate(result: unknown): void {
  const written = JSON.stringify(result)
  expect(written).not.toMatch(/data:|base64|image\/|jpeg/i)
  expect(written).not.toContain('@')
}

describe('get_published', () => {
  it('answers the address of the place and what is needed in the static build, and no list', async () => {
    const host = createTestHost({ server: false })
    const read = await call(host, 'get_published')
    expect(read).toEqual({
      available: false,
      publishesAt: HOSTED_SITE.url,
      place: `${HOSTED_SITE.url}${PLACE.path}`,
      signedIn: false,
      needs: expect.stringContaining(publishNote()),
      publish: { stage: 'idle' },
    })
    // The next step, and whose it is.
    expect(read.needs).toMatch(/signing in and pressing Publish there are the person's/)
    expect(host.log).toEqual([])
  })

  it('reads the limits, what is used and each piece with its id and its address, signed in', async () => {
    const host = await withExport()
    // The place's side of the panel was never shown: the tool reads the list itself.
    expect(await call(host, 'get_published')).toEqual({
      available: true,
      place: PLACE_ADDRESS,
      signedIn: true,
      name: 'Sam',
      limits: { pieces: 20, bytes: 262_144_000, pieceBytes: 62_914_560 },
      used: { pieces: 0, bytes: 0 },
      pieces: [],
      kind: 'audio',
      writesMp3: false,
      publish: { stage: 'idle' },
    })

    host.publishRun.pieces = [earlier(3, 'Low tide')]
    await personPublishes(host, 'High water')
    const read = await call(host, 'get_published')
    expect(read.used).toEqual({ pieces: 2, bytes: 2_449_600 + 1_280_000 })
    expect(read.pieces).toEqual([
      {
        pieceId: 'made-up-uid-1',
        kind: 'audio',
        title: 'High water',
        address: `${PLACE_ADDRESS}/piece-1`,
        audio: true,
        lengthSec: 32,
        bytes: 1_280_000,
        publishedOn: '7 October 2026',
        publishedAt: '2026-10-07T12:00:01.000Z',
      },
      {
        pieceId: 'earlier-uid-3',
        kind: 'audio',
        title: 'Low tide',
        address: `${PLACE_ADDRESS}/earlier-3`,
        audio: true,
        lengthSec: 61.2,
        bytes: 2_449_600,
        publishedOn: '3 October 2026',
        publishedAt: '2026-10-03T09:00:00.000Z',
      },
    ])
    expectNothingPrivate(read)
  })

  it('says so when this call could not read the list, and answers with what the page last read', async () => {
    const host = await withExport()
    host.publishRun.pieces = [earlier(1, 'Low tide')]
    const read = await call(host, 'get_published')
    expect(read.listError).toBeUndefined()
    expect(read.pieces.map((piece: Row) => piece.pieceId)).toEqual(['earlier-uid-1'])

    // Another piece is published from another tab, and Rails cannot be reached for the list.
    host.publishRun.pieces = [earlier(2, 'High water'), earlier(1, 'Low tide')]
    const mend = cutOff(host)
    // Everything else is as it was read before, and nothing new stands in the way of a press.
    expect(await call(host, 'get_published')).toEqual({ ...read, listError: UNREACHABLE })

    // The next read that goes through has the list as it is, and no more of the failure.
    mend()
    const again = await call(host, 'get_published')
    expect(again.listError).toBeUndefined()
    expect(again.pieces.map((piece: Row) => piece.pieceId)).toEqual(['earlier-uid-2', 'earlier-uid-1'])
    expect(again.used.pieces).toBe(2)
  })

  it('says so with nothing of the account, when the list was never read', async () => {
    const host = await withExport()
    cutOff(host)
    const read = await call(host, 'get_published')
    expect(read.listError).toBe(UNREACHABLE)
    expect(read.needs).toMatch(/could not be read: The server could not be reached\. Call get_published again/)
    for (const key of ['name', 'limits', 'used', 'pieces']) expect(read[key], key).toBeUndefined()
  })

  it('waits for a running publish to end, and answers with the address', async () => {
    const host = await withExport()
    const release = holdSend(host)
    const publishing = personPublishes(host, 'Low tide')
    await new Promise((resolve) => setTimeout(resolve, 5))
    expect((await call(host, 'get_published')).publish).toEqual({ stage: 'sending', sentBytes: 0, totalBytes: 1_280_000 })

    const reading = call(host, 'get_published', { waitSec: 30 })
    setTimeout(release, 5)
    const read = await reading
    await publishing
    expect(read.waited).toBe('the publish ended')
    expect(read.publish).toEqual({
      stage: 'done',
      pieceId: 'made-up-uid-1',
      title: 'Low tide',
      address: `${PLACE_ADDRESS}/piece-1`,
    })
    expect(read.pieces.map((piece: Row) => piece.address)).toEqual([`${PLACE_ADDRESS}/piece-1`])
  })

  it('comes back when the wait runs out, with the publish still running', async () => {
    const host = await withExport()
    const release = holdSend(host)
    const publishing = personPublishes(host, 'Low tide')
    await new Promise((resolve) => setTimeout(resolve, 5))
    const read = await call(host, 'get_published', { waitSec: 1 })
    expect(read.waited).toBe('the wait ran out with the publish still running')
    expect(read.publish.stage).toBe('sending')
    release()
    await publishing
  })

  it('does not wait with nothing running, and refuses a wait past its limit', async () => {
    const host = await withPiece()
    const started = Date.now()
    expect((await call(host, 'get_published', { waitSec: 60 })).waited).toBeUndefined()
    expect(Date.now() - started).toBeLessThan(500)
    expect(await refusal(host, 'get_published', { waitSec: 121 })).toMatch(/do not fit get_published/)
  })

  it('says where a publish stopped: by how much a file clips, and why one failed', async () => {
    const host = await withExport()
    host.publish.stage = { kind: 'clipped', overDb: 1.26 }
    expect((await call(host, 'get_published')).publish).toEqual({ stage: 'clipped', clipsByDb: 1.3 })

    host.publishRun.send = async () => {
      throw new Error('The server could not be reached.')
    }
    await personPublishes(host, 'Low tide')
    const read = await call(host, 'get_published')
    expect(read.publish).toEqual({ stage: 'failed', error: 'The server could not be reached.' })
    expect(read.pieces).toEqual([])
  })

  it('names the next step and whose it is, signed out and with no account name', async () => {
    const signedOut = createTestHost({ engine, server: true })
    const out = await call(signedOut, 'get_published')
    expect(out.signedIn).toBe(false)
    expect(out.needs).toMatch(/Nobody is signed in.*Signing in is the person's: ask them to use Sign in/)
    expect(out.place).toBe(PLACE.path)
    expect(out.pieces).toBeUndefined()
    expect(out.limits).toBeUndefined()

    // The desktop app is no page of the site: it signs in to the account there under File, and publishes through it.
    const inTheApp = await call(createTestHost({ engine, server: true, fromDesktop: true }), 'get_published')
    expect(inTheApp.available).toBe(true)
    expect(inTheApp.publishesAt).toBeUndefined()
    expect(inTheApp.needs).toMatch(/Nobody is signed in.*ask them to sign in to ambient\.town under File, or under Publish in the Export panel/)
    expect(inTheApp.needs).not.toMatch(/top right/)

    const nameless = createTestHost({ engine, account: ACCOUNT, nameless: true })
    await call(nameless, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
    exportOn(nameless)
    const read = await call(nameless, 'get_published')
    expect(read.name).toBeNull()
    expect(read.needs).toMatch(/has no name yet.*set_account_name gives it one.*Publish is theirs to press/)
    // The agent can do that step, and the rest is then the person's press alone.
    await call(nameless, 'set_account_name', { name: 'Kieran' })
    const named = await call(nameless, 'get_published')
    expect(named.name).toBe('Kieran')
    expect(named.needs).toBeUndefined()
  })

  it('passes on what else stands in the way as the panel says it, and says whose the press is', async () => {
    const host = await withExport()
    // The account is full, which the page says where Publish would be pressed.
    const full = `This account holds 20 pieces on ${PLACE.name}, which is the most it can. Take one down to make room for this one.`
    Object.defineProperty(host.publish, 'needs', { get: () => full })
    expect((await call(host, 'get_published')).needs).toBe(
      `${full} Publish is the person's own press, under Publish in the Export panel.`,
    )
  })

  it('says the piece is to be exported first, by which tool, and whose the press then is', async () => {
    // A piece is on the field and nothing of it is exported: there is no file to publish.
    const host = await withPiece()
    const { needs } = await call(host, 'get_published')
    expect(needs).toContain(EXPORT_FIRST)
    expect(needs).toMatch(/Export the piece first.*export_audio exports it.*Publish is the person's own press/)
    // An empty field has nothing exported either.
    expect((await call(signedIn(), 'get_published')).needs).toBe(needs)

    // Once export_audio has written the files, nothing stands in the way of the press.
    exportOn(host)
    expect((await call(host, 'get_published')).needs).toBeUndefined()
  })

  it('says whether a press writes the MP3 first: only for an export that has a WAV and no MP3', async () => {
    const host = await withPiece()
    // Nothing is exported, so nothing is written either.
    expect((await call(host, 'get_published')).writesMp3).toBe(false)
    exportOn(host, ['wav'])
    expect((await call(host, 'get_published')).writesMp3).toBe(true)
    exportOn(host, ['wav', 'mp3'])
    expect((await call(host, 'get_published')).writesMp3).toBe(false)
    exportOn(host, ['mp3'])
    expect((await call(host, 'get_published')).writesMp3).toBe(false)
    // Reading wrote nothing.
    expect(host.log).toEqual([])
  })

  it('says the MP3 is being written while a publish is at that, which counts as running', async () => {
    const host = createTestHost({ engine, account: ACCOUNT, soundcloud: 'kieran' })
    exportOn(host, ['wav'])
    host.publish.stage = { kind: 'encoding' }
    expect((await call(host, 'get_published')).publish).toEqual({ stage: 'encoding' })
    const state = await call(host, 'get_state')
    expect(state.published.publish).toBe('encoding')
    expect(state.hints).toContain(publishHint(host))
    expect(publishHint(host)).toMatch(/is being published.*get_published with waitSec waits for it to end/)
    // One transfer goes from the page at a time, and writing the MP3 is the start of one.
    expect(await refusal(host, 'upload_to_soundcloud')).toMatch(/is being published.*get_published with waitSec/)

    const reading = call(host, 'get_published', { waitSec: 30 })
    setTimeout(() => {
      host.publish.stage = { kind: 'idle' }
    }, 5)
    expect((await reading).waited).toBe('the publish ended')
  })

  it('says an upload to SoundCloud holds Publish back while it runs, and how to wait for it', async () => {
    const host = createTestHost({ engine, account: ACCOUNT, soundcloud: 'kieran' })
    await call(host, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
    exportOn(host)
    expect((await call(host, 'get_published')).needs).toBeUndefined()

    // An upload that stays with SoundCloud until the test lets it end.
    let release = () => {}
    const answer = host.soundcloudRun.answer
    host.soundcloudRun.answer = async (upload) => {
      await new Promise<void>((resolve) => {
        release = resolve
      })
      return answer(upload)
    }
    await call(host, 'upload_to_soundcloud', { waitSec: 0 })
    const read = await call(host, 'get_published')
    expect(read.needs).toMatch(
      /An upload to SoundCloud is running.*one transfer goes from the page at a time.*get_soundcloud with waitSec waits for it/,
    )
    // The press is the person's still, and the rest is read as ever.
    expect(read.needs).toMatch(/the person can press Publish once it has ended/)
    expect(read.pieces).toEqual([])
    expect(read.publish).toEqual({ stage: 'idle' })

    release()
    expect((await call(host, 'get_soundcloud', { waitSec: 5 })).waited).toBe('the upload ended')
    expect((await call(host, 'get_published')).needs).toBeUndefined()
  })

  it('says a running upload before the account\'s missing name, in the order the panel has', async () => {
    const nameless = createTestHost({ engine, account: ACCOUNT, nameless: true })
    await call(nameless, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
    nameless.soundcloud.stage = { kind: 'publishing' }
    expect((await call(nameless, 'get_published')).needs).toMatch(/An upload to SoundCloud is running/)
    // Audio another tab sends holds nothing back on this page, there or here.
    nameless.soundcloud.stage = { kind: 'sending', sentBytes: 8, totalBytes: 20, elsewhere: true }
    expect((await call(nameless, 'get_published')).needs).toMatch(/has no name yet/)
  })
})

describe('set_published', () => {
  it('chooses a playable piece as the panel\'s switch does, and publishes nothing', async () => {
    const host = await withPiece()
    // Nothing is exported: as audio there is no file to send.
    expect((await call(host, 'get_published')).needs).toContain(EXPORT_FIRST)
    expect((await call(host, 'get_published')).needs).toMatch(
      /A piece published as playable alone \(set_published\) waits for no export/,
    )

    const set = await call(host, 'set_published', { kind: 'playable' })
    expect(set.kind).toBe('playable')
    // A playable piece is the piece as it stands: it waits for no export.
    expect(set.needs).toBeUndefined()
    expect(set.writesMp3).toBe(false)
    expect(host.log).toEqual(['publish as playable'])
    expect(host.publishRun.pieces).toEqual([])

    // The same again changes nothing, and with nothing it only reports.
    await call(host, 'set_published', { kind: 'playable' })
    expect((await call(host, 'set_published')).kind).toBe('playable')
    expect(host.log).toEqual(['publish as playable'])

    expect((await call(host, 'set_published', { kind: 'audio' })).needs).toContain(EXPORT_FIRST)
  })

  it('is shown in get_published once the person has pressed: the piece itself went up, with nothing exported', async () => {
    const host = await withPiece()
    await call(host, 'set_published', { kind: 'playable' })
    await personPublishes(host, 'A small town')

    expect(host.log).toEqual(['publish as playable', 'publish', 'put the piece together', 'send the piece'])
    const read = await call(host, 'get_published')
    expect(read.publish).toMatchObject({ stage: 'done', title: 'A small town' })
    expect(read.pieces).toEqual([expect.objectContaining({ pieceId: 'made-up-uid-1', kind: 'playable', title: 'A small town' })])
    expectNothingPrivate(read)
  })

  it('chooses both as the panel\'s switch does, says that it waits for the export, and publishes nothing', async () => {
    const host = await withPiece()
    const set = await call(host, 'set_published', { kind: 'both' })
    expect(set.kind).toBe('both')
    // Both is the piece with its recording beside it, and the recording is the export's: there is none yet.
    expect(set.needs).toContain(EXPORT_FIRST)
    expect(set.needs).toMatch(/Export the piece first.*export_audio exports it.*Publish is the person's own press/)
    expect(set.writesMp3).toBe(false)
    expect(set.publish).toEqual({ stage: 'idle' })
    expect(host.log).toEqual(['publish as both'])
    expect(host.publishRun.pieces).toEqual([])

    // get_published says the same of the choice, and of what stands in the way of the press.
    const read = await call(host, 'get_published')
    expect(read.kind).toBe('both')
    expect(read.needs).toBe(set.needs)
    expect(read.pieces).toEqual([])
    expect(read.publish).toEqual({ stage: 'idle' })

    // The same again changes nothing, and with nothing it only reports.
    await call(host, 'set_published', { kind: 'both' })
    expect((await call(host, 'set_published')).kind).toBe('both')
    expect(host.log).toEqual(['publish as both'])

    // Exported as a WAV alone, nothing stands in the way, and a press writes the MP3 first as it does for audio.
    exportOn(host, ['wav'])
    const ready = await call(host, 'get_published')
    expect(ready.needs).toBeUndefined()
    expect(ready.writesMp3).toBe(true)
    exportOn(host)
    expect((await call(host, 'get_published')).writesMp3).toBe(false)
    // Playable alone writes none, whatever the export has.
    exportOn(host, ['wav'])
    expect((await call(host, 'set_published', { kind: 'playable' })).writesMp3).toBe(false)
    expect((await call(host, 'set_published', { kind: 'both' })).writesMp3).toBe(true)
    expect(host.log).toEqual(['publish as both', 'publish as playable', 'publish as both'])
    expect(host.publishRun.pieces).toEqual([])
  })

  it('leaves a press with nothing exported failed on the line that says to export first, with nothing put together', async () => {
    const host = await withPiece()
    await call(host, 'set_published', { kind: 'both' })
    await personPublishes(host, 'Low tide')

    expect(host.log).toEqual(['publish as both', 'publish'])
    const read = await call(host, 'get_published')
    expect(read.publish).toEqual({ stage: 'failed', error: EXPORT_FIRST })
    expect(read.pieces).toEqual([])
  })

  it('is one playable piece with audio in get_published once the person has pressed: the piece itself went up with the export\'s MP3 beside it', async () => {
    const host = await withExport()
    await call(host, 'set_published', { kind: 'both' })
    const land = holdSend(host)
    const pressed = personPublishes(host, 'Low tide')
    await vi.waitFor(() => expect(host.publish.stage.kind).toBe('sending'))
    // The two files are sent as one piece, and counted together.
    expect((await call(host, 'get_published')).publish).toEqual({ stage: 'sending', sentBytes: 0, totalBytes: 8192 + 1_280_000 })
    land()
    await pressed

    // The export's own MP3 went up beside the piece: nothing was rendered or written for it.
    expect(host.log).toEqual(['publish as both', 'publish', 'put the piece together', 'send the piece', `send ${MP3}`])
    const read = await call(host, 'get_published')
    expect(read.publish).toEqual({
      stage: 'done',
      pieceId: 'made-up-uid-1',
      title: 'Low tide',
      address: `${PLACE_ADDRESS}/piece-1`,
    })
    // One piece of the account's, as long as its recording, and its bytes are the two files'.
    expect(read.used).toEqual({ pieces: 1, bytes: 8192 + 1_280_000 })
    expect(read.pieces).toEqual([
      {
        pieceId: 'made-up-uid-1',
        kind: 'playable',
        title: 'Low tide',
        address: `${PLACE_ADDRESS}/piece-1`,
        audio: true,
        lengthSec: 32,
        bytes: 8192 + 1_280_000,
        publishedOn: '7 October 2026',
        publishedAt: '2026-10-07T12:00:01.000Z',
      },
    ])
    // The choice stays as it was set.
    expect(read.kind).toBe('both')
    expect(host.publishRun.pieces[0]).toMatchObject({ kind: 'playable', byteSize: 8192, audioByteSize: 1_280_000 })
    expect((await call(host, 'get_state')).published).toEqual({
      publish: 'done',
      address: `${PLACE_ADDRESS}/piece-1`,
      pieces: 1,
      limit: 20,
    })
    expectNothingPrivate(read)

    // Taken down, both files are the account's room again.
    const down = await call(host, 'unpublish_piece', { pieceId: 'made-up-uid-1' })
    expect(down.used).toEqual({ pieces: 0, bytes: 0 })
    expect(down.pieces).toEqual([])
  })

  it('has the MP3 written at the press for an export that is only a WAV, once the piece is put together, and sends the two', async () => {
    const host = await withPiece()
    exportOn(host, ['wav'])
    await call(host, 'set_published', { kind: 'both' })

    await personPublishes(host, 'Low tide')
    expect(host.log).toEqual([
      'publish as both',
      'publish',
      'put the piece together',
      'write mp3',
      'send the piece',
      `send ${MP3}`,
    ])
    const read = await call(host, 'get_published')
    expect(read.publish).toMatchObject({ stage: 'done', title: 'Low tide' })
    // The piece is as long as the export, and its bytes are its own file's and the written MP3's.
    expect(read.pieces).toEqual([
      expect.objectContaining({ kind: 'playable', title: 'Low tide', audio: true, lengthSec: 32, bytes: 8192 + 1_280_000 }),
    ])
    // The MP3 stays with the export's files: the next press writes none.
    expect(read.writesMp3).toBe(false)
    await host.pressPublish()
    expect(host.log.filter((entry) => entry === 'write mp3')).toHaveLength(1)
  })

  it('says of each piece whether there is audio of it: of an audio piece and of one published as both, and not of one that is only playable', async () => {
    const host = await withExport()
    await personPublishes(host, 'As audio')
    await call(host, 'set_published', { kind: 'playable' })
    await personPublishes(host, 'As playable')
    await call(host, 'set_published', { kind: 'both' })
    await personPublishes(host, 'As both')

    const read = await call(host, 'get_published')
    expect(read.pieces.map((piece: Row) => [piece.title, piece.kind, piece.audio, piece.bytes])).toEqual([
      ['As both', 'playable', true, 8192 + 1_280_000],
      ['As playable', 'playable', false, 8192],
      ['As audio', 'audio', true, 1_280_000],
    ])
    expect(read.used).toEqual({ pieces: 3, bytes: 8192 + 1_280_000 + 8192 + 1_280_000 })
    // A piece Rails lists from before a playable piece could have audio beside it is as it says its kind.
    host.publishRun.pieces = [earlier(1, 'Low tide'), { ...earlier(2, 'A small town'), kind: 'playable' }]
    expect((await call(host, 'get_published')).pieces.map((piece: Row) => [piece.kind, piece.audio])).toEqual([
      ['audio', true],
      ['playable', false],
    ])
  })

  it('is refused while a publish runs, which goes on as it was pressed', async () => {
    const host = await withExport()
    const land = holdSend(host)
    const pressed = personPublishes(host, 'Low tide')
    await vi.waitFor(() => expect(host.publish.stage.kind).toBe('sending'))

    expect(await refusal(host, 'set_published', { kind: 'playable' })).toMatch(/A publish is running.*Nothing was changed/)
    expect(host.publish.kind).toBe('audio')
    land()
    await pressed
    expect((await call(host, 'get_published')).pieces[0].kind).toBe('audio')
  })

  it('says so when a press that shows no stage yet holds the choice, and does not answer as if it had chosen', async () => {
    const host = await withPiece()
    // The person has just pressed: the page reads the list first, and holds the choice from the press on.
    const chooses = host.publish.setKind
    host.publish.setKind = () => {}
    expect(host.publish.running).toBe(false)
    expect(await refusal(host, 'set_published', { kind: 'playable' })).toMatch(/A publish was just pressed.*Nothing was changed/)
    expect(host.publish.kind).toBe('audio')
    host.publish.setKind = chooses
    expect((await call(host, 'set_published', { kind: 'playable' })).kind).toBe('playable')
  })

  it('says where it is chosen in a build that cannot publish, and refuses an unknown kind', async () => {
    const host = createTestHost({ server: false })
    expect(await refusal(host, 'set_published', { kind: 'playable' })).toContain(publishNote())
    expect(await refusal(await withPiece(), 'set_published', { kind: 'video' })).toMatch(/kind/)
  })

  it('says in its description what a playable piece gives away, and that the press stays the person\'s', () => {
    const { description } = agentTool('set_published')!
    expect(description).toMatch(/anyone can save the piece whole/)
    expect(description).toMatch(/This publishes nothing: the press is the person's/)
  })

  it('says in its description what both is: one piece, which needs the export and gives the piece away', () => {
    const { description, input } = agentTool('set_published')!
    expect(input.properties!.kind.enum).toEqual(['audio', 'playable', 'both'])
    expect(description).toMatch(/Audio, Playable or Both, the switch over the file/)
    expect(description).toMatch(/both is one piece that is the two together/)
    expect(description).toMatch(/It needs the export as audio does, and gives the piece away as playable does/)
    // And the reading tool says what each piece's audio and bytes are, and what kind a press would publish.
    const reads = agentTool('get_published')!.description
    expect(reads).toMatch(/audio \(whether there is a recording of it to listen to: true for an audio piece, and for a playable piece that was published as both\)/)
    expect(reads).toMatch(/bytes \(all of it, the audio beside a playable piece included\)/)
    expect(reads).toMatch(/kind is what a press of Publish would publish, audio, playable or both/)
  })
})

describe('publishing, which no tool does', () => {
  it('is not on the host the tools are handed', async () => {
    const host = await withPiece()
    // The host's type leaves the press out, so a tool that reached for it would not compile; and here it is not there at all.
    expect('publish' in host.publish).toBe(false)
    // One of the three chooses what a press would publish. None of them presses.
    expect(AGENT_TOOLS.filter((tool) => /publish/.test(tool.name)).map((tool) => tool.name)).toEqual([
      'get_published',
      'set_published',
      'unpublish_piece',
    ])
  })

  it('is not done by reading, with everything ready for the press', async () => {
    const host = await withExport()
    const read = await call(host, 'get_published', { waitSec: 5 })
    expect(read.needs).toBeUndefined()
    expect(read.publish).toEqual({ stage: 'idle' })
    expect(host.log.filter((entry) => entry.startsWith('publish'))).toEqual([])
    expect(host.publishRun.pieces).toEqual([])
  })

  it('shows in get_published and get_state once the person has pressed', async () => {
    const host = await withExport()
    expect((await call(host, 'get_state')).published).toEqual({ publish: 'idle' })

    await personPublishes(host, 'Low tide')
    // The export's own MP3 went up: nothing was rendered or written for it.
    expect(host.log).toEqual(['publish', `send ${MP3}`])
    const read = await call(host, 'get_published')
    expect(read.publish).toMatchObject({ stage: 'done', title: 'Low tide', address: `${PLACE_ADDRESS}/piece-1` })
    expect(read.pieces).toHaveLength(1)
    expect((await call(host, 'get_state')).published).toEqual({
      publish: 'done',
      address: `${PLACE_ADDRESS}/piece-1`,
      pieces: 1,
      limit: 20,
    })
    expectNothingPrivate((await call(host, 'get_state')).published)
  })

  it('sends the MP3 written at the press, for an export that is only a WAV', async () => {
    const host = await withPiece()
    exportOn(host, ['wav'])
    expect((await call(host, 'get_published')).writesMp3).toBe(true)

    await personPublishes(host, 'Low tide')
    expect(host.log).toEqual(['publish', 'write mp3', `send ${MP3}`])
    const read = await call(host, 'get_published')
    expect(read.publish).toMatchObject({ stage: 'done', title: 'Low tide' })
    // The piece is as long as the export, and its bytes are the MP3's.
    expect(read.pieces).toEqual([expect.objectContaining({ title: 'Low tide', lengthSec: 32, bytes: 1_280_000 })])

    // The MP3 stays with the export's files: the next press writes none, and SoundCloud can be sent it.
    expect(read.writesMp3).toBe(false)
    expect((await call(host, 'get_state')).export.last.files).toEqual([
      { name: WAV, bytes: 6_144_044 },
      { name: MP3, bytes: 1_280_000 },
    ])
    await host.pressPublish()
    expect(host.log.filter((entry) => entry === 'write mp3')).toHaveLength(1)
    // The WAV is still what goes to SoundCloud, until the MP3 is chosen.
    expect((await call(host, 'get_soundcloud')).file.name).toBe(WAV)
    expect((await call(host, 'set_soundcloud', { file: 'mp3' })).file).toEqual({ name: MP3, bytes: 1_280_000, lengthSec: 32 })
  })
})

describe('publishing in get_state', () => {
  it('hints only while a publish runs or has failed, by the keys and never by a title', async () => {
    const host = await withExport()
    const mentions = async () =>
      ((await call(host, 'get_state')).hints as string[]).filter((hint) => hint.includes('get_published'))
    expect(await mentions()).toEqual([])

    const release = holdSend(host)
    const publishing = personPublishes(host, 'Low tide')
    await new Promise((resolve) => setTimeout(resolve, 5))
    expect(await mentions()).toEqual([
      `A piece is being published on ${PLACE.name} (published.publish): get_published with waitSec waits for it to end, and then has its address.`,
    ])
    release()
    await publishing
    expect(await mentions()).toEqual([])

    host.publishRun.send = async () => {
      throw new Error('"Low tide" was refused.')
    }
    await host.pressPublish()
    expect(await mentions()).toEqual([
      `The last publish on ${PLACE.name} failed (published.publish): get_published says why. Pressing Publish again is the person's.`,
    ])
    expect(publishHint(host)).not.toContain('Low tide')
  })
})

describe('unpublish_piece', () => {
  /** A signed-in page whose account has two pieces out, the list read. */
  async function withTwoOut(): Promise<TestHost> {
    const host = signedIn()
    host.publishRun.pieces = [earlier(2, 'High water'), earlier(1, 'Low tide')]
    await call(host, 'get_published')
    return host
  }

  it('cannot be undone, and tells the agent to ask the person first, as the panel asks', () => {
    const tool = agentTool('unpublish_piece')!
    expect(tool.consequential).toBe(true)
    expect(tool.description).toMatch(/ask the person first/i)
    // The sentence Delete asks with.
    expect(tool.description).toContain(`comes off ${PLACE.name}, and its address stops working`)
    expect(tool.input.required).toEqual(['pieceId'])
    expect(agentTool('get_published')!.readOnly).toBe(true)
  })

  it('refuses an id that is no piece of the account, and changes nothing', async () => {
    const host = await withTwoOut()
    const said = await refusal(host, 'unpublish_piece', { pieceId: 'no-such-piece' })
    expect(said).toMatch(/no published piece "no-such-piece".*get_published lists.*Nothing was taken down/)
    // A title is not an id.
    expect(await refusal(host, 'unpublish_piece', { pieceId: 'Low tide' })).toMatch(/get_published lists/)
    expect(host.publishRun.pieces.map((piece) => piece.title)).toEqual(['High water', 'Low tide'])
    expect(host.log).toEqual([])
    expect(await refusal(host, 'unpublish_piece')).toMatch(/do not fit unpublish_piece/)
  })

  it('takes a piece down by its id, and returns the list as it then stands', async () => {
    const host = await withTwoOut()
    expect(await call(host, 'unpublish_piece', { pieceId: 'earlier-uid-1' })).toEqual({
      takenDown: { pieceId: 'earlier-uid-1', title: 'Low tide', address: `${PLACE_ADDRESS}/earlier-1` },
      note: expect.stringMatching(/its address no longer works/),
      name: 'Sam',
      limits: { pieces: 20, bytes: 262_144_000, pieceBytes: 62_914_560 },
      used: { pieces: 1, bytes: 2_449_600 },
      pieces: [expect.objectContaining({ pieceId: 'earlier-uid-2', title: 'High water' })],
    })
    expect(host.publishRun.pieces.map((piece) => piece.uid)).toEqual(['earlier-uid-2'])
    expect((await call(host, 'get_published')).pieces).toHaveLength(1)
  })

  it('finds a piece the page has not listed yet', async () => {
    const host = signedIn()
    host.publishRun.pieces = [earlier(1, 'Low tide')]
    // Nothing has read the list: the place's side was never shown.
    expect(host.publish.pieces).toEqual([])
    expect((await call(host, 'unpublish_piece', { pieceId: 'earlier-uid-1' })).pieces).toEqual([])
    expect(host.publishRun.pieces).toEqual([])
  })

  it('reports a piece that was already gone as taken down', async () => {
    const host = await withTwoOut()
    // Taken down from another tab since this page read the list.
    host.publishRun.pieces = [earlier(2, 'High water')]
    const answer = await call(host, 'unpublish_piece', { pieceId: 'earlier-uid-1' })
    expect(answer.takenDown).toMatchObject({ pieceId: 'earlier-uid-1', title: 'Low tide' })
    expect(answer.pieces.map((piece: Row) => piece.pieceId)).toEqual(['earlier-uid-2'])
    expect(answer.used.pieces).toBe(1)
  })

  it('puts the address of the piece that was just published away with it', async () => {
    const host = await withExport()
    await personPublishes(host, 'Low tide')
    await call(host, 'unpublish_piece', { pieceId: 'made-up-uid-1' })
    expect((await call(host, 'get_published')).publish).toEqual({ stage: 'idle' })
    expect((await call(host, 'get_state')).published).toEqual({ publish: 'idle', pieces: 0, limit: 20 })
  })

  it('does not say a piece is not there when the list could not be read', async () => {
    const host = await withTwoOut()
    // Published from another tab since this page read the list, and Rails cannot be reached for it now.
    host.publishRun.pieces = [earlier(3, 'Slack water'), ...host.publishRun.pieces]
    const mend = cutOff(host)
    const said = await refusal(host, 'unpublish_piece', { pieceId: 'earlier-uid-3' })
    expect(said).toMatch(/could not be read: The server could not be reached\. Nothing was taken down: call again in a moment/)
    expect(said).not.toMatch(/no published piece/)
    expect(host.log).toEqual([])

    mend()
    expect((await call(host, 'unpublish_piece', { pieceId: 'earlier-uid-3' })).takenDown.title).toBe('Slack water')
  })

  it('says so when the list could not be read after a piece that was already gone', async () => {
    const host = await withTwoOut()
    cutOff(host)
    // As the page does for a piece Rails no longer has: its row goes, and the list is read again.
    host.publish.unpublish = async (uid) => {
      host.publish.pieces = host.publish.pieces.filter((piece) => piece.uid !== uid)
      await host.publish.refresh()
    }
    const answer = await call(host, 'unpublish_piece', { pieceId: 'earlier-uid-1' })
    expect(answer.takenDown.pieceId).toBe('earlier-uid-1')
    expect(answer.listError).toBe(UNREACHABLE)
    expect(answer.pieces.map((piece: Row) => piece.pieceId)).toEqual(['earlier-uid-2'])
  })

  it('passes on why a piece could not be taken down', async () => {
    const host = await withTwoOut()
    host.publish.unpublish = async () => {
      throw new Error('The server could not be reached.')
    }
    const said = await refusal(host, 'unpublish_piece', { pieceId: 'earlier-uid-1' })
    expect(said).toMatch(/was not taken down: The server could not be reached\..*get_published/)
    expect(said).not.toMatch(/unpublish_piece failed/)
  })

  it('says whose step is next where there is no account to take a piece down from', async () => {
    const staticBuild = createTestHost({ server: false })
    const noServer = await refusal(staticBuild, 'unpublish_piece', { pieceId: 'earlier-uid-1' })
    expect(noServer).toContain(publishNote())
    expect(noServer).toMatch(/taken down there, by the person/)

    const signedOut = createTestHost({ engine, server: true })
    expect(await refusal(signedOut, 'unpublish_piece', { pieceId: 'earlier-uid-1' })).toMatch(
      /Nobody is signed in.*Signing in is the person's: ask them to use Sign in/,
    )
    for (const host of [staticBuild, signedOut]) expect(host.log).toEqual([])
  })
})

// A remote has no engine and its piece is the main station's. The two tools run on the remote
// itself: the list is the account's, whichever station asks, and the press is the main station's.
describe('on a station in control mode', () => {
  const MAIN = 'Chrome on Mac'
  let stations: TestStations | null = null

  const settle = (ms = 600) => vi.advanceTimersByTimeAsync(ms)

  afterEach(() => {
    stations?.close()
    stations = null
    vi.useRealTimers()
    vi.unstubAllGlobals()
  })

  /** A remote of a main station, both signed in to the one account. */
  async function remote(): Promise<TestStation> {
    vi.useFakeTimers()
    vi.stubGlobal('CompressionStream', undefined)
    stations = createTestStations()
    stations.open('mac', { name: MAIN })
    await settle(ROSTER_WAIT_MS + 600)
    const phone = stations.open('phone', { name: 'iPhone' })
    await settle(ROSTER_WAIT_MS + 600)
    expect(phone.station.choose('control')).toEqual({ ok: true })
    await settle()
    expect(phone.station.snapshot).toMatchObject({ role: 'remote', follows: true })
    return phone
  }

  /** Runs a tool on the station as a script in its page does, and gives the line time to carry what comes of it. */
  async function callOn(on: TestStation, name: string, args: unknown = {}): Promise<Row> {
    let outcome: ToolOutcome | undefined
    void runTool(on.host, name, args, 'script').then((value) => {
      outcome = value
    })
    await settle()
    if (!outcome) throw new Error(`${name} was not answered`)
    if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
    return outcome.result as Row
  }

  it('runs both tools on the station itself, and refuses the choice of kind as it does the rest of the panel', () => {
    expect(toolRoute('get_published')).toEqual({ route: 'here' })
    expect(toolRoute('unpublish_piece')).toEqual({ route: 'here' })
    // What is published is the piece on the field, which on a remote is the main station's.
    expect(toolRoute('set_published')).toEqual(toolRoute('set_soundcloud'))
    // Find's command opens the side the list is read on, which a remote reads too.
    expect(findRoute('panel.publish')).toEqual({ route: 'here' })
  })

  it('says a piece is published from the main station, by the person, and reads the account\'s list', async () => {
    const phone = await remote()
    phone.host.publishRun.pieces = [earlier(1, 'Low tide')]
    const read = await callOn(phone, 'get_published')
    expect(read.needs).toContain(`the main station, ${MAIN}`)
    expect(read.needs).toMatch(/control mode.*the person's own press on Publish/)
    expect(read.needs).toMatch(/Play here/)
    expect(read.needs).not.toContain('start_audio')
    expect(read.pieces.map((piece: Row) => piece.pieceId)).toEqual(['earlier-uid-1'])
  })

  it('takes a piece down from there: the list is the account\'s', async () => {
    const phone = await remote()
    phone.host.publishRun.pieces = [earlier(1, 'Low tide')]
    const answer = await callOn(phone, 'unpublish_piece', { pieceId: 'earlier-uid-1' })
    expect(answer.takenDown.pieceId).toBe('earlier-uid-1')
    expect(phone.host.publishRun.pieces).toEqual([])
  })
})

describe('publishing in the parity matrix', () => {
  const rows = COVERAGE.flatMap((group) => group.rows)
  const page = 'Export panel, Publish'
  const side = `${page}, turned to ${PLACE.label}`

  it('leaves publishing to the person, in one row that says whose press it is', () => {
    const publish = rows.filter((row) => row.where === `${side}, Publish`)
    expect(publish).toHaveLength(1)
    expect(publish[0].action).toBe(`Publish the piece on ${PLACE.name} for anyone to hear, or to play`)
    expect(publish[0].tools).toEqual([])
    expect(publish[0].note).toMatch(/person's own press/)
    expect(publish[0].note).toMatch(/no tool publishes/)
    // What is published is the export's MP3: the export is the agent's to make, and a WAV's MP3 is written at the press.
    expect(publish[0].note).toMatch(/an export that is still to be made is export_audio's/)
    expect(publish[0].note).toMatch(/An export that is only a WAV has its MP3 written at the press/)
    expect(publish[0].note).toMatch(/a playable piece is put together as its file at the press/)
    expect(publish[0].note).toMatch(/published as both, the two go up as one piece/)
    // The choice between audio, playable and both is the agent's too, in a row of its own.
    const kind = rows.filter((row) => row.where === `${side}, Audio, Playable and Both over the file`)
    expect(kind.map((row) => row.tools)).toEqual([['set_published', 'get_published']])
    expect(kind[0].action).toBe('Choose whether the piece is published as audio, as a playable piece or as both')
    expect(kind[0].note).toMatch(/gives the piece away whole, which the agent says/)
    expect(kind[0].note).toMatch(/Both is one piece that is playable and has the recording beside it/)
    // No row is left that names the switch as it was with two cells.
    expect(rows.filter((row) => row.where.includes('Audio and Playable'))).toEqual([])
    // That row is the thirteenth only a person can do. Publish anyway is the person's as well, and its
    // row names the tool that reads by how much the file clips.
    expect(coverageCounts().personOnly).toBe(13)
    const anyway = rows.filter((row) => row.where === `${side}, Publish anyway`)
    expect(anyway).toHaveLength(1)
    expect(anyway[0].tools).toEqual(['get_published'])
    expect(anyway[0].note).toMatch(/person's own press/)
    expect(anyway[0].note).toMatch(/exports again \(export_audio\)/)
  })

  it('has a row for what each control of that side does, after the rows of the other side', () => {
    const group = COVERAGE.find((each) => each.title === 'Input, MIDI and export')!
    const ours = group.rows.filter((row) => row.tools.some((tool) => tool === 'get_published' || tool === 'unpublish_piece'))
    const last = group.rows.findIndex((row) => row.where === `${page}, Send again`)
    expect(last).toBeGreaterThan(0)
    // The exported files stand at the top of the page, over both sides: their row is among the other side's.
    const [exported, ...after] = ours
    expect(exported.where).toContain('the exported files at its top')
    expect(exported.tools).toEqual(['get_soundcloud', 'get_published', 'export_audio'])
    expect(group.rows.indexOf(exported)).toBeLessThan(last)
    expect(group.rows.slice(last + 1).filter((row) => row.tools.length > 0)).toEqual(after)

    const wheres = group.rows.slice(last + 1).map((row) => row.where).join('\n')
    for (const control of [
      'Export and Publish at its top',
      `SoundCloud and ${PLACE.label} over the cover`,
      `Open ${PLACE.name}`,
      'Open and Copy under the address',
      `${side}, Publish`,
      'Publish anyway',
      'Your published pieces',
      'Delete on a row of Your published pieces',
      'Delete under the date of a piece of your own',
    ]) {
      expect(wheres, control).toContain(control)
    }
    const takeDown = rows.filter((row) => row.tools.includes('unpublish_piece'))
    expect(takeDown).toHaveLength(1)
    expect(takeDown[0].note).toMatch(/Cannot be undone; the agent is told to ask first/)
    // The row of the list says what the tool gives of each piece, whether there is audio of it among it.
    const listed = rows.filter((row) => row.where === `${side}, Your published pieces`)
    expect(listed.map((row) => row.tools)).toEqual([['get_published']])
    expect(listed[0].note).toBe(
      'Each with its pieceId, kind, whether there is audio of it, title, address, length, size and date, the newest first.',
    )
  })

  it('has the switch between the two destinations as a view, read by the two reading tools', () => {
    const turn = rows.filter((row) => row.where.includes(`SoundCloud and ${PLACE.label} over the cover`))
    expect(turn).toHaveLength(1)
    expect(turn[0].where).toContain(`Find, Show Publish for ${PLACE.name}`)
    expect(turn[0].tools).toEqual(['get_soundcloud', 'get_published'])
    expect(turn[0].note).toMatch(/person's view/)
    // The text and the cover are the same for both destinations, and their rows are as they were.
    const text = rows.filter((row) => row.where === `${page}, Title, Description and Tags`)
    expect(text.map((row) => row.tools)).toEqual([['set_soundcloud']])
    expect(rows.filter((row) => row.where === `${page}, Another cover`).map((row) => row.tools)).toEqual([['set_soundcloud']])
  })

  it('has the switch between the panel\'s two pages as a view too, read by the tools of both', () => {
    const turn = rows.filter((row) => row.where.includes('Export and Publish at its top'))
    expect(turn).toHaveLength(1)
    expect(turn[0].action).toBe('Turn the Export panel from Export to Publish and back')
    expect(turn[0].where).toContain('Find, Show or hide Publish in the export panel, where a piece is uploaded')
    expect(turn[0].tools).toEqual(['get_soundcloud', 'get_published', 'export_audio'])
    expect(turn[0].note).toMatch(/person's view/)
  })
})

describe('finding the publishing tools', () => {
  const found = (query: string) => searchTools(query, AGENT_TOOLS).map((tool) => tool.name)

  it('finds them by the words a person has for them', () => {
    expect(found(PLACE.name)[0]).toBe('get_published')
    expect(found('what have I published')[0]).toBe('get_published')
    expect(found('publish the piece')[0]).toBe('get_published')
    expect(found('take a piece down')[0]).toBe('unpublish_piece')
    expect(found('unpublish')[0]).toBe('unpublish_piece')
  })

  it('comes after the SoundCloud tools where SoundCloud is asked for, and leaves the other searches as they were', async () => {
    const outcome = await runTool(createTestHost(), 'find_tools', { query: 'soundcloud' }, 'script')
    if (!outcome.ok) throw new Error(outcome.error)
    const answer = outcome.result as Row
    // The two destinations share a page, and the reading tool of this side names the tools of the other:
    // it is found by their word too, last, and the tool that takes a piece down is not.
    expect(answer.tools.map((tool: Row) => tool.name)).toEqual([
      'get_soundcloud',
      'set_soundcloud',
      'upload_to_soundcloud',
      'get_published',
    ])
    expect(answer.more).toBeUndefined()
    expect(found('soundcloud')).not.toContain('unpublish_piece')
    expect(found('upload to soundcloud')[0]).toBe('upload_to_soundcloud')

    expect(found('share this piece with alex')[0]).toBe('share_session')
    expect(found('stop sharing')[0]).toBe('share_session')
    expect(found('unshare')[0]).toBe('share_session')
    expect(found('collaborate')[0]).toBe('share_session')
    for (const query of ['share', 'sharing']) {
      expect(found(query), query).not.toContain('get_published')
      expect(found(query), query).not.toContain('unpublish_piece')
    }
  })

  it('is told of by the tools of the text and the cover, and by the tool of the name, and tells of them', () => {
    for (const name of ['get_soundcloud', 'set_soundcloud']) {
      expect(agentTool(name)!.description, name).toContain(`The same text and cover go with a publish on ${PLACE.name}`)
    }
    expect(agentTool('set_account_name')!.description).toContain(`published on ${PLACE.name}`)
    // And the other way: where the text and the cover are set, and what makes the file that is published.
    const { description } = agentTool('get_published')!
    expect(description).toContain('get_soundcloud and set_soundcloud read and set them')
    expect(description).toMatch(/the MP3 of the last export, never a new render.*export_audio/)
  })

  it('hands neither to the model outright', () => {
    for (const name of ['get_published', 'unpublish_piece']) {
      expect(agentTool(name)?.area, name).toBe('input')
      expect(DIRECT_TOOLS, name).not.toContain(name)
    }
  })
})
