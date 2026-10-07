import { afterEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import { PLACE } from '@/lib/place'
import type { PublishedPiece } from '@/pages/live/publish/server'
import { publishNote } from '@/pages/live/publish/use-publish'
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
const engine = { effectIds: () => [] } as unknown as LiveEngine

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

/** The same, with a stroke on the field: something to render. */
async function withPiece(): Promise<TestHost> {
  const host = signedIn()
  await call(host, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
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
    status: 'published',
    title,
    durationSec: 61.24,
    byteSize: 2_449_600,
    bytesReceived: 2_449_600,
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
    const host = await withPiece()
    // The place's side of the panel was never shown: the tool reads the list itself.
    expect(await call(host, 'get_published')).toEqual({
      available: true,
      place: PLACE_ADDRESS,
      signedIn: true,
      name: 'Sam',
      limits: { pieces: 20, bytes: 262_144_000, pieceBytes: 62_914_560 },
      used: { pieces: 0, bytes: 0 },
      pieces: [],
      willRender: true,
      publish: { stage: 'idle' },
    })

    host.publishRun.pieces = [earlier(3, 'Low tide')]
    await personPublishes(host, 'High water')
    const read = await call(host, 'get_published')
    expect(read.used).toEqual({ pieces: 2, bytes: 2_449_600 + 1_280_000 })
    expect(read.pieces).toEqual([
      {
        pieceId: 'made-up-uid-1',
        title: 'High water',
        address: `${PLACE_ADDRESS}/piece-1`,
        lengthSec: 32,
        bytes: 1_280_000,
        publishedOn: '7 October 2026',
        publishedAt: '2026-10-07T12:00:01.000Z',
      },
      {
        pieceId: 'earlier-uid-3',
        title: 'Low tide',
        address: `${PLACE_ADDRESS}/earlier-3`,
        lengthSec: 61.2,
        bytes: 2_449_600,
        publishedOn: '3 October 2026',
        publishedAt: '2026-10-03T09:00:00.000Z',
      },
    ])
    expectNothingPrivate(read)
  })

  it('says so when this call could not read the list, and answers with what the page last read', async () => {
    const host = await withPiece()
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
    const host = await withPiece()
    cutOff(host)
    const read = await call(host, 'get_published')
    expect(read.listError).toBe(UNREACHABLE)
    expect(read.needs).toMatch(/could not be read: The server could not be reached\. Call get_published again/)
    for (const key of ['name', 'limits', 'used', 'pieces']) expect(read[key], key).toBeUndefined()
  })

  it('waits for a running publish to end, and answers with the address', async () => {
    const host = await withPiece()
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
    const host = await withPiece()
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
    const host = await withPiece()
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

    const nameless = createTestHost({ engine, account: ACCOUNT, nameless: true })
    await call(nameless, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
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
    // Nothing is on the field to render, and no file is picked.
    const empty = signedIn()
    expect((await call(empty, 'get_published')).needs).toMatch(/nothing to publish yet.*Publish is the person's own press/)
    expect((await call(await withPiece(), 'get_published')).needs).toBeUndefined()
  })

  it('says an upload to SoundCloud holds Publish back while it runs, and how to wait for it', async () => {
    const host = createTestHost({ engine, account: ACCOUNT, soundcloud: 'kieran' })
    await call(host, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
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

describe('publishing, which no tool does', () => {
  it('is not on the host the tools are handed', async () => {
    const host = await withPiece()
    // The host's type leaves the press out, so a tool that reached for it would not compile; and here it is not there at all.
    expect('publish' in host.publish).toBe(false)
    expect(AGENT_TOOLS.filter((tool) => /publish/.test(tool.name)).map((tool) => tool.name)).toEqual([
      'get_published',
      'unpublish_piece',
    ])
  })

  it('is not done by reading, with everything ready for the press', async () => {
    const host = await withPiece()
    const read = await call(host, 'get_published', { waitSec: 5 })
    expect(read.needs).toBeUndefined()
    expect(read.publish).toEqual({ stage: 'idle' })
    expect(host.log.filter((entry) => entry.startsWith('publish'))).toEqual([])
    expect(host.publishRun.pieces).toEqual([])
  })

  it('shows in get_published and get_state once the person has pressed', async () => {
    const host = await withPiece()
    expect((await call(host, 'get_state')).published).toEqual({ publish: 'idle' })

    await personPublishes(host, 'Low tide')
    expect(host.log.filter((entry) => entry.startsWith('publish'))).toEqual(['publish'])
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
})

describe('publishing in get_state', () => {
  it('hints only while a publish runs or has failed, by the keys and never by a title', async () => {
    const host = await withPiece()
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
    // The sentence Take down asks with.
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
    const host = await withPiece()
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

  it('runs both tools on the station itself', () => {
    expect(toolRoute('get_published')).toEqual({ route: 'here' })
    expect(toolRoute('unpublish_piece')).toEqual({ route: 'here' })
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
  const side = `Upload panel turned to ${PLACE.label}`

  it('leaves publishing to the person, in one row that says whose press it is', () => {
    const publish = rows.filter((row) => row.where === `${side}, Publish`)
    expect(publish).toHaveLength(1)
    expect(publish[0].action).toBe(`Publish the piece on ${PLACE.name} for anyone to hear`)
    expect(publish[0].tools).toEqual([])
    expect(publish[0].note).toMatch(/person's own press/)
    expect(publish[0].note).toMatch(/no tool publishes/)
    // That row is the thirteenth only a person can do. Publish anyway is the person's as well, and its
    // row names the tool that reads by how much the file clips.
    expect(coverageCounts().personOnly).toBe(13)
    const anyway = rows.filter((row) => row.where === `${side}, Publish anyway`)
    expect(anyway).toHaveLength(1)
    expect(anyway[0].tools).toEqual(['get_published'])
    expect(anyway[0].note).toMatch(/person's own press/)
  })

  it('has a row for what each control of that side does, after the rows of the other side', () => {
    const group = COVERAGE.find((each) => each.title === 'Input, MIDI and export')!
    const ours = group.rows.filter((row) => row.tools.some((tool) => tool === 'get_published' || tool === 'unpublish_piece'))
    const last = group.rows.findIndex((row) => row.where === 'Upload panel, Send again')
    expect(last).toBeGreaterThan(0)
    expect(group.rows.slice(last + 1).filter((row) => row.tools.length > 0)).toEqual(ours)

    const wheres = group.rows.slice(last + 1).map((row) => row.where).join('\n')
    for (const control of [
      'the two cells at its top',
      `Open ${PLACE.name}`,
      'Open and Copy under the address',
      `${side}, Publish`,
      'Publish anyway',
      'Your published pieces',
      'Take down',
    ]) {
      expect(wheres, control).toContain(control)
    }
    const takeDown = rows.filter((row) => row.tools.includes('unpublish_piece'))
    expect(takeDown).toHaveLength(1)
    expect(takeDown[0].note).toMatch(/Cannot be undone; the agent is told to ask first/)
  })

  it('has the switch between the two destinations as a view, read by the two reading tools', () => {
    const turn = rows.filter((row) => row.where.includes('the two cells at its top'))
    expect(turn).toHaveLength(1)
    expect(turn[0].tools).toEqual(['get_soundcloud', 'get_published'])
    expect(turn[0].note).toMatch(/person's view/)
    // The text and the cover are the same for both destinations, and their rows are as they were.
    const text = rows.filter((row) => row.where === 'Upload panel, Title, Description and Tags')
    expect(text.map((row) => row.tools)).toEqual([['set_soundcloud']])
    expect(rows.filter((row) => row.where === 'Upload panel, Another').map((row) => row.tools)).toEqual([['set_soundcloud']])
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

  it('leaves the searches that other tools are found by as they were', async () => {
    const outcome = await runTool(createTestHost(), 'find_tools', { query: 'soundcloud' }, 'script')
    if (!outcome.ok) throw new Error(outcome.error)
    const answer = outcome.result as Row
    expect(answer.tools.map((tool: Row) => tool.name)).toEqual(['get_soundcloud', 'set_soundcloud', 'upload_to_soundcloud'])
    expect(answer.more).toBeUndefined()
    expect(found('upload to soundcloud')[0]).toBe('upload_to_soundcloud')

    expect(found('share this piece with alex')[0]).toBe('share_session')
    expect(found('stop sharing')[0]).toBe('share_session')
    expect(found('unshare')[0]).toBe('share_session')
    expect(found('collaborate')[0]).toBe('share_session')
    for (const query of ['soundcloud', 'share', 'sharing']) {
      expect(found(query), query).not.toContain('get_published')
      expect(found(query), query).not.toContain('unpublish_piece')
    }
  })

  it('is told of by the tools of the text, the cover and the file, and by the tool of the name', () => {
    for (const name of ['get_soundcloud', 'set_soundcloud']) {
      expect(agentTool(name)!.description, name).toContain(`go with a publish on ${PLACE.name}`)
    }
    expect(agentTool('set_account_name')!.description).toContain(`published on ${PLACE.name}`)
  })

  it('hands neither to the model outright', () => {
    for (const name of ['get_published', 'unpublish_piece']) {
      expect(agentTool(name)?.area, name).toBe('input')
      expect(DIRECT_TOOLS, name).not.toContain(name)
    }
  })
})
